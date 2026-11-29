-- HavenPolish (Claude, Blade-Forest issue #1, M1-B). Client-only presentation polish.
-- Active only when Workspace.BladeHavenPolish == "m1b"; clear the attribute and rejoin to disable.
-- 1. Panel layout guard: open panels stay between the top HUD (currency, Souls, status rail)
--    and the RollBar, and between the side docks when there is room; a list page that no longer fits
--    scrolls. Size/position/parent only: no bindings, contents or remotes are touched.
-- 2. Your own overhead nameplate is hidden on your screen (it sat in the middle of the view behind
--    the camera). Other players still see it; other players' plates fade at 60 studs.
-- 3. Rainbow-mutated trees show five hue lobes (smaller crown copies) that drift through the spectrum.
if workspace:GetAttribute("BladeHavenPolish") ~= "m1b" then return end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local CollectionService = game:GetService("CollectionService")
local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera

-- 1. Layout guard ---------------------------------------------------------------------------------
local MARGIN = 10
local original = setmetatable({}, { __mode = "k" })

local function screenRect(o)
	-- AbsolutePosition is relative to the ScreenGui; add the top inset when the gui respects it.
	local sg = o:FindFirstAncestorWhichIsA("ScreenGui")
	local inset = (sg and not sg.IgnoreGuiInset) and GuiService:GetGuiInset() or Vector2.zero
	local p = o.AbsolutePosition + inset
	return p.X, p.Y, p.X + o.AbsoluteSize.X, p.Y + o.AbsoluteSize.Y, inset
end

local function find(path)
	local o = pg
	for _, name in ipairs(path) do
		o = o and o:FindFirstChild(name)
	end
	return o
end

local function topLimit()
	local y = 0
	for _, path in ipairs({ { "GameUI", "CoinsLabel" }, { "PvPSoulUI", "SoulsButton" }, { "GameUI", "StatusRail" } }) do
		local o = find(path)
		if o and o.Visible and o.AbsoluteSize.Y > 0 then
			local _, _, _, y1 = screenRect(o)
			y = math.max(y, y1)
		end
	end
	return y + MARGIN
end

local function bottomLimit()
	local bar = find({ "RollUI", "RollBar" })
	local vp = camera.ViewportSize
	if bar and bar.Visible and bar.AbsoluteSize.Y > 0 then
		local _, y0 = screenRect(bar)
		return math.min(y0, vp.Y) - MARGIN
	end
	return vp.Y - MARGIN
end

local function sideLimits()
	local vp = camera.ViewportSize
	local l, r = MARGIN, vp.X - MARGIN
	local left, right = find({ "HUDDock", "LeftDock" }), find({ "HUDDock", "RightDock" })
	local l2 = left and left.Visible and select(3, screenRect(left)) or nil
	local r2 = right and right.Visible and select(1, screenRect(right)) or nil
	return l, r, l2 and (l2 + MARGIN), r2 and (r2 - MARGIN)
end

local function fit(panel)
	if not panel.Visible then return end
	if not original[panel] then original[panel] = { Size = panel.Size, Position = panel.Position, Anchor = panel.AnchorPoint } end
	local o = original[panel]
	local parent = panel.Parent
	if not (parent and parent:IsA("GuiBase2d")) then return end
	-- measure the panel at its authored size
	panel.Size, panel.Position, panel.AnchorPoint = o.Size, o.Position, o.Anchor
	local px, py = parent.AbsoluteSize.X, parent.AbsoluteSize.Y
	local w = o.Size.X.Scale * px + o.Size.X.Offset
	local h = o.Size.Y.Scale * py + o.Size.Y.Offset
	local _, _, _, _, inset = screenRect(panel)
	local top, bottom = topLimit(), bottomLimit()
	local l, r, dl, dr = sideLimits()
	if dl and dr and dr - dl >= math.min(w, 420) then l, r = dl, dr end
	local availH, availW = math.max(bottom - top, 150), math.max(r - l, 260)
	local nw, nh = math.min(w, availW), math.min(h, availH)
	if nw == w and nh == h then
		-- still recentre vertically into the free band if it currently overlaps
		local _, y0, _, y1 = screenRect(panel)
		if y0 >= top and y1 <= bottom then return end
	end
	local parentOrigin = parent.AbsolutePosition + inset
	local cx = math.clamp((l + r) / 2, l + nw / 2, r - nw / 2) - parentOrigin.X
	local cy = (top + bottom) / 2 - parentOrigin.Y
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Size = UDim2.fromOffset(nw, nh)
	panel.Position = UDim2.fromOffset(cx, cy)
	-- Phones: the docks are collapsible drawers there. One left open (the player just used it to open
	-- this panel) would sit over the panel's buttons, so it folds away; its tab reopens it as usual.
	if camera.ViewportSize.Y < 500 then
		local px0, py0, px1, py1 = screenRect(panel)
		for _, name in ipairs({ "LeftDock", "RightDock" }) do
			local dock = find({ "HUDDock", name })
			if dock and dock.Visible then
				local x0, y0, x1, y1 = screenRect(dock)
				if x0 < px1 and x1 > px0 and y0 < py1 and y1 > py0 then dock.Visible = false end
			end
		end
	end
end

-- Pages that are plain Frames with a list layout cannot scroll, so a long list (Upgrades has 7 cards)
-- ran out of the panel and over the RollBar. Each such page is placed inside a transparent
-- ScrollingFrame that takes the page's slot; the page instance, its cards and their connections are
-- unchanged (UIController holds the page by reference), and the scroller follows the page's Visible.
local scrolled = setmetatable({}, { __mode = "k" })
local function scrollify(panel)
	for _, page in ipairs(panel:GetChildren()) do
		if page.ClassName == "Frame" and not scrolled[page] and page:FindFirstChildWhichIsA("UIListLayout") then
			scrolled[page] = true
			local sf = Instance.new("ScrollingFrame")
			sf.Name = "HavenScroll_" .. page.Name
			sf.Size, sf.Position, sf.AnchorPoint = page.Size, page.Position, page.AnchorPoint
			sf.ZIndex, sf.LayoutOrder = page.ZIndex, page.LayoutOrder
			sf.BackgroundTransparency, sf.BorderSizePixel = 1, 0
			sf.ScrollBarThickness = 6
			sf.ScrollBarImageColor3 = Color3.fromRGB(214, 170, 82)
			sf.ScrollingDirection = Enum.ScrollingDirection.Y
			sf.CanvasSize = UDim2.new()
			sf.AutomaticCanvasSize = Enum.AutomaticSize.Y
			sf.Selectable = false
			sf.Visible = page.Visible
			sf.Parent = panel
			page.Position = UDim2.new()
			page.AnchorPoint = Vector2.zero
			page.Size = UDim2.new(1, -10, 0, 0)
			page.AutomaticSize = Enum.AutomaticSize.Y
			page.Parent = sf
			page:GetPropertyChangedSignal("Visible"):Connect(function()
				sf.Visible = page.Visible
				if page.Visible then sf.CanvasPosition = Vector2.zero end
			end)
		end
	end
end

local watched = setmetatable({}, { __mode = "k" })
local function watch(panel)
	if watched[panel] then return end
	watched[panel] = true
	if panel.Name == "Panel" then pcall(scrollify, panel) end
	panel:GetPropertyChangedSignal("Visible"):Connect(function()
		if panel.Visible then task.defer(fit, panel) end
	end)
	if panel.Visible then task.defer(fit, panel) end
end

local function scan()
	local main = find({ "GameUI", "Panel" })
	if main then watch(main) end
	for _, d in ipairs(pg:GetDescendants()) do
		if d:IsA("Frame") and d:GetAttribute("ThemePanel") then watch(d) end
	end
end
pg.DescendantAdded:Connect(function(d)
	if d:IsA("Frame") and (d:GetAttribute("ThemePanel") or (d.Name == "Panel" and d.Parent and d.Parent.Name == "GameUI")) then
		task.defer(watch, d)
	end
end)
camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
	for panel in pairs(watched) do task.defer(fit, panel) end
end)
task.delay(2, scan)

-- 2. Overhead nameplates ---------------------------------------------------------------------------
local function overhead(char, mine)
	local head = char:WaitForChild("Head", 10)
	local bb = head and head:WaitForChild("Overhead", 10)
	if not bb then return end
	if mine then
		bb.Enabled = false
		bb:GetPropertyChangedSignal("Enabled"):Connect(function() if bb.Enabled then bb.Enabled = false end end)
	else
		bb.MaxDistance = math.min(bb.MaxDistance, 60)
	end
end
local function hook(pl)
	pl.CharacterAdded:Connect(function(c) overhead(c, pl == player) end)
	if pl.Character then task.spawn(overhead, pl.Character, pl == player) end
end
for _, pl in ipairs(Players:GetPlayers()) do hook(pl) end
Players.PlayerAdded:Connect(hook)

-- 3. Rainbow crowns ---------------------------------------------------------------------------------
-- A Style A crown is one mesh, so one colour. For Rainbow trees the client adds four smaller copies of the
-- crown as lobes around its top, so the tree reads as five distinct hues that drift around the spectrum,
-- plus rainbow motes.
-- Visual only: the copies are client-side, anchored, and do not collide, query or touch.
local reduced = function() return player:GetAttribute("Pref_ReducedMotion") == true end
local rainbow = {}
local MOTES = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromHSV(0, .7, 1)), ColorSequenceKeypoint.new(.2, Color3.fromHSV(.12, .7, 1)),
	ColorSequenceKeypoint.new(.4, Color3.fromHSV(.3, .7, 1)), ColorSequenceKeypoint.new(.6, Color3.fromHSV(.52, .7, 1)),
	ColorSequenceKeypoint.new(.8, Color3.fromHSV(.72, .7, 1)), ColorSequenceKeypoint.new(1, Color3.fromHSV(.9, .7, 1)),
})
local function clear(entry)
	for _, x in ipairs(entry.Extra) do x:Destroy() end
end
local function consider(tree)
	if rainbow[tree] then clear(rainbow[tree]) rainbow[tree] = nil end
	if tree:GetAttribute("Mutation") ~= "Rainbow" or not tree.Parent then return end
	local parts, crown = {}, nil
	for _, d in ipairs(tree:GetDescendants()) do
		if d:IsA("BasePart") and d.Name ~= "Hitbox" and d.Name ~= "Trunk" and d.Transparency < 1 and not d:GetAttribute("RainbowLayer") then
			table.insert(parts, d)
			if d:IsA("MeshPart") and (not crown or d.Size.Magnitude > crown.Size.Magnitude) then crown = d end
		end
	end
	if #parts == 0 then return end
	local entry = { Parts = parts, Extra = {}, Root = crown or parts[1] }
	if crown and #parts <= 2 then
		-- Four smaller copies sit as lobes around the top of the crown, each its own hue.
		local W, H, D = crown.Size.X, crown.Size.Y, crown.Size.Z
		local rot = crown.CFrame - crown.Position
		for k, o in ipairs({ { .3, 0 }, { -.3, 0 }, { 0, .3 }, { 0, -.3 } }) do
			local c = crown:Clone()
			for _, ch in ipairs(c:GetChildren()) do ch:Destroy() end
			c.Size = crown.Size * 0.6
			c.CFrame = CFrame.new(crown.Position + Vector3.new(o[1] * W, 0.2 * H, o[2] * D)) * CFrame.Angles(0, k * 1.3, 0) * rot
			c.Anchored = true c.CanCollide = false c.CanQuery = false c.CanTouch = false c.CastShadow = false
			c:SetAttribute("RainbowLayer", true)
			c.Parent = crown
			table.insert(parts, c)
			table.insert(entry.Extra, c)
		end
	end
	local motes = Instance.new("ParticleEmitter")
	motes.Name = "RainbowMotes" motes.Color = MOTES motes.LightEmission = .6 motes.Rate = reduced() and 3 or 8
	motes.Lifetime = NumberRange.new(1.6, 2.6) motes.Speed = NumberRange.new(.4, 1.2) motes.SpreadAngle = Vector2.new(180, 180)
	motes.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, .5), NumberSequenceKeypoint.new(1, 0) })
	motes.Shape = Enum.ParticleEmitterShape.Box motes.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	motes.Parent = entry.Root
	table.insert(entry.Extra, motes)
	rainbow[tree] = entry
end
local function watch(t)
	task.defer(consider, t)
	t:GetAttributeChangedSignal("Mutation"):Connect(function() task.defer(consider, t) end)
end
CollectionService:GetInstanceAddedSignal("ForestMutation"):Connect(watch)
CollectionService:GetInstanceRemovedSignal("ForestMutation"):Connect(function(t)
	if rainbow[t] then clear(rainbow[t]) rainbow[t] = nil end
end)
for _, t in ipairs(CollectionService:GetTagged("ForestMutation")) do watch(t) end
local acc = 0
RunService.Heartbeat:Connect(function(dt)
	acc += dt
	if acc < 0.1 then return end
	acc = 0
	local pos = camera.CFrame.Position
	local speed = reduced() and 0.02 or 0.1
	local now = os.clock()
	for tree, entry in pairs(rainbow) do
		if not tree.Parent or not entry.Root.Parent then
			-- Felled or restyled (regrowth swaps the crown): rebuild on the new crown if still Rainbow.
			clear(entry) rainbow[tree] = nil
			if tree.Parent then task.defer(consider, tree) end
		elseif (entry.Root.Position - pos).Magnitude < 180 then
			local n = #entry.Parts
			for i, p in ipairs(entry.Parts) do
				-- Spread the hues evenly so neighbouring patches are always clearly different colours.
				p.Color = Color3.fromHSV((now * speed + (i - 1) / math.max(n, 5)) % 1, 0.72, 1)
			end
		end
	end
end)
