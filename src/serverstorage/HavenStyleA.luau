-- HavenStyleA (Claude, Blade-Forest issue #1, M1-A). Timber Haven in the approved Style A (KayKit, CC0).
-- Startup-only and reversible: clear Workspace attribute BladeStyleA and restart the server.
-- Visual only. Tree hitboxes, trunks, IDs, rarity, health, rewards, mutation rolls, regrowth rules,
-- station foundations, counters, prompts and travel are not changed.
-- Assets: ServerStorage.StyleAAssets (built in Edit from uploads 73726476288726 / 119167768377579 /
-- 113951786971731, see docs/makeover/M1_A_ASSET_IMPORT.md).
-- M1-B polish (Workspace.BladeHavenPolish = "m1b"): station orientation, legacy scenery, horizon grade,
-- rim rocks, station keepers. Clear BladeHavenPolish to return to the M1-A look.
local ServerStorage=game:GetService("ServerStorage")
local M={}
local V,CF=Vector3.new,CFrame.new

local function bank()
	local b=ServerStorage:FindFirstChild("StyleAAssets")
	assert(b and b:GetAttribute("Verified")==true,"StyleAAssets missing or unverified")
	return b
end

-- 1. Trees: swap the Timber (Grove_*, Pine_*) crown templates used by ProfessionalForest.Apply.
-- The same table feeds placement, M4Construction regrowth and ReplicatedStorage.TreeModels (falling trees).
function M.Trees(professional)
	local trees=bank().Trees
	local n=0
	for _,tpl in ipairs(trees:GetChildren()) do
		local id=tpl:GetAttribute("TreeTypeFor")
		if id and (id:sub(1,6)=="Grove_" or id:sub(1,5)=="Pine_") and professional.Templates[id] then
			local t=tpl:Clone()
			if workspace:GetAttribute("BladeHavenPolish")=="m1b" then M.Aura(t,id:match("_(%a+)$")) end
			professional.Templates[id]=t
			n+=1
		end
	end
	return n
end

-- M1-B rarity accents. The crown is one textured mesh, so a tint can only shift its greens; Epic and
-- above also carry slow motes in the rarity colour so a high-tier tree reads at a glance. Low rates keep
-- the whole forest (110 such trees) to a few hundred live particles. Mutation looks keep the motes.
local AURA={
	Epic={Color3.fromRGB(196,120,255),1.2}, Legendary={Color3.fromRGB(255,206,72),1.8},
	Mythic={Color3.fromRGB(255,96,80),2.2}, Secret={Color3.fromRGB(150,110,255),2},
}
function M.Aura(template,rarity)
	local a=AURA[rarity or ""]
	local crown=template:FindFirstChildWhichIsA("MeshPart",true)
	if not (a and crown) then return end
	local e=Instance.new("ParticleEmitter")
	e.Name="RarityMotes" e.Color=ColorSequence.new(a[1]) e.LightEmission=.7 e.Rate=a[2]
	e.Lifetime=NumberRange.new(2,3) e.Speed=NumberRange.new(.3,.9) e.SpreadAngle=Vector2.new(180,180)
	e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.55),NumberSequenceKeypoint.new(1,0)})
	e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.2),NumberSequenceKeypoint.new(1,1)})
	e.Shape=Enum.ParticleEmitterShape.Box e.ShapeStyle=Enum.ParticleEmitterShapeStyle.Volume
	e.Parent=crown
end

-- Place a bank model so its bounding-box bottom-centre sits at `at` (CFrame, front = -Z), scaled uniformly.
local function put(parent,src,at,scale,collide,name)
	local m=src:Clone()
	if scale~=1 then m:ScaleTo(scale) end
	local box,size=m:GetBoundingBox()
	local pivotFromBase=m:GetPivot().Position-(box.Position-V(0,size.Y/2,0))
	m:PivotTo(at*CF(pivotFromBase))
	for _,p in ipairs(m:GetDescendants()) do
		if p:IsA("BasePart") then
			p.Anchored=true p.CanCollide=collide==true p.CanTouch=false p.CanQuery=false
		end
	end
	if name then m.Name=name end
	m.Parent=parent
	return m,size
end

local function sizeOf(src)
	local _,s=src:GetBoundingBox() return s
end

-- 2. Stations: one KayKit building per role, behind the existing open counter.
local STATIONS={
	["Log Market"]="building_market_blue", ["Upgrade Hall"]="building_lumbermill_blue",
	["Forge Workshop"]="building_blacksmith_blue", ["Village Records"]="building_tavern_blue",
	["Trail Guide"]="building_tower_A_blue", ["Haven Lodge"]="building_home_B_blue",
	["Weapon Gallery"]="building_tower_B_blue", ["Pet Sanctuary"]="building_home_A_blue",
	["Trait Shrine"]="building_watermill_blue", ["Timber Altar"]="building_windmill_blue",
	["Rogue Camp 1"]="building_home_A_blue", ["Rogue Camp 2"]="building_home_B_blue",
	["Rogue Camp 3"]="building_home_A_blue", ["Rogue Camp 4"]="building_home_B_blue",
}
-- Props beside each station front ({bank folder, name, scale, local x sign, local z}).
local DRESS={
	["Log Market"]={{"Props","crate_A_big",11,-1,-6},{"Props","barrel",11,-1,-3},{"Props","sack",11,1,-6},{"Props","crate_open",11,1,-3}},
	["Upgrade Hall"]={{"Resources","Wood_Log_Stack",3,-1,-5},{"Resources","Wood_Planks_Stack_Large",3,1,-5},{"Props","wheelbarrow",9,1,-1}},
	["Forge Workshop"]={{"Props","weaponrack",11,-1,-5},{"Props","barrel",11,1,-5},{"Props","crate_long_A",9,1,-2}},
	["Village Records"]={{"Props","barrel",11,-1,-5},{"Props","crate_B_big",11,1,-5}},
	["Trail Guide"]={{"Props","ladder",7,-1,-4},{"Props","flag_blue",11,1,-5}},
	["Haven Lodge"]={{"Props","bucket_water",11,-1,-7},{"Resources","Wood_Planks_Stack_Small",3,1,-7}},
	["Weapon Gallery"]={{"Props","weaponrack",11,-1,-5},{"Props","crate_long_C",9,1,-4}},
	["Pet Sanctuary"]={{"Props","bucket_water",11,-1,-5},{"Props","bucket_empty",11,1,-5}},
	["Trait Shrine"]={{"Props","flag_blue",11,-1,-5},{"Props","crate_open",11,1,-5}},
	["Timber Altar"]={{"Resources","Gold_Nuggets",3,-1,-5},{"Props","crate_A_small",11,1,-5}},
	["Rogue Camp 1"]={{"Props","tent",9,1,-6},{"Props","trees_A_cut",7,-1,-6}},
	["Rogue Camp 2"]={{"Props","tent",9,-1,-6},{"Props","crate_A_big",11,1,-5}},
	["Rogue Camp 3"]={{"Props","tent",9,1,-6},{"Props","pallet",11,-1,-5}},
	["Rogue Camp 4"]={{"Props","tent",9,-1,-6},{"Props","trees_B_cut",7,1,-6}},
}

local function station(root,b,model,stats)
	local foot=model:FindFirstChild("Foundation")
	local key=STATIONS[model.Name]
	if not (foot and key) then return end
	local src=b.Buildings:FindFirstChild(key)
	if not src then return end
	local counter=model:FindFirstChild("Service counter")
	local top=foot.CFrame*CF(0,foot.Size.Y/2,0)
	local raw=sizeOf(src)
	local W,D=foot.Size.X,foot.Size.Z
	local scale,frontZ
	if counter then
		-- Building stands behind the counter so the counter, its prompt and card stay in the open.
		local back=foot.CFrame:PointToObjectSpace(counter.Position).Z+counter.Size.Z/2+.6
		scale=math.min((W-4)/raw.X,14/raw.Z,22/raw.Y)
		frontZ=back
	else
		scale=math.min((W-2)/raw.X,(D-2)/raw.Z,20/raw.Y)
		frontZ=-raw.Z*scale/2
	end
	local depth=raw.Z*scale
	local at=top*CF(0,0,frontZ+depth/2)
	local building=put(root,src,at,scale,true,model.Name.." · Style A")
	-- Retire the Kenney shell that ProfessionalForest placed on this foundation (visual only).
	local shell=model:FindFirstChild("Authored building shell")
	if shell then shell.Transparency=1 end
	for _,d in ipairs(DRESS[model.Name] or {}) do
		local s=b[d[1]]:FindFirstChild(d[2])
		if s then
			local x=d[4]*(W/2+2)
			put(root,s,top*CF(x,0,d[5])*CFrame.Angles(0,d[4]*.35,0),d[3],false)
			stats.Props+=1
		end
	end
	stats.Buildings+=1
	return building
end

-- 3. Replace Kenney decoration in the Timber scenery with Style A equivalents, at the same spots
-- (those spots were surveyed clear of trails and tree plots in v98).
local SWAP={
	GoldenOak={"Trees","StyleA_Grove_Legendary",.8}, Blossom={"Trees","StyleA_Grove_Uncommon",.75},
	GiantMushroom={"Trees","StyleA_Pine_Mythic",.35},
	Boulder={"Nature","Rock_1_J",nil}, Fern={"Nature","Bush_1_E",nil}, Foxglove={"Nature","Bush_3_A",nil},
	Cart={"Props","wheelbarrow",nil}, Fence={"Props","fence_wood_straight",nil},
	NurseLog={"Resources","Wood_Log_A",nil}, MarketStall={"Props","crate_long_A",nil},
}
local function swapDecor(root,b,scenery,stats)
	if not scenery then return end
	for _,p in ipairs(scenery:GetChildren()) do
		local s=p:IsA("BasePart") and SWAP[p.Name]
		if s then
			local src=b[s[1]]:FindFirstChild(s[2])
			if src then
				local raw=sizeOf(src)
				-- Fit the original footprint (largest horizontal extent) unless a fixed scale is given.
				local scale=s[3] or math.max(p.Size.X,p.Size.Z)/math.max(raw.X,raw.Z)
				local base=p.CFrame*CF(0,-p.Size.Y/2,0)
				put(root,src,CF(base.Position)*(p.CFrame-p.CFrame.Position),scale,false,"StyleA "..p.Name)
				p.Transparency=1
				stats.Swapped+=1
			end
		end
	end
end

-- 4. Logging vignettes at the forest trailheads, and a well in Crafters' Plaza.
local VIGNETTES={
	{V(128,0,-2982),.4,{{"Resources","Wood_Log_Stack",3,V(0,0,0)},{"Props","trees_A_cut",7,V(7,0,3)},{"Resources","Wood_Log_B",3,V(-4,0,4)}}},
	{V(30,0,-2866),1.1,{{"Resources","Wood_Planks_Stack_Medium",3,V(0,0,0)},{"Props","tree_single_A_cut",9,V(5,0,-2)},{"Props","pallet",11,V(-4,0,2)}}},
	{V(-300,0,-2920),.2,{{"Resources","Wood_Log_Stack",3,V(0,0,0)},{"Props","trees_B_cut",7,V(-7,0,2)},{"Props","wheelbarrow",9,V(5,0,-3)}}},
}


local function polishOn() return workspace:GetAttribute("BladeHavenPolish")=="m1b" end
local R=Color3.fromRGB

-- M1-B 1. Orientation: these stations open toward the trail players actually arrive on. The whole
-- station model (foundation, invisible walls, counter, prompt, labels) turns 180° about its foundation,
-- so prompts, cards and service bindings are the same instances. Runs before HavenMakeover/Dress.
local FACE_NORTH={["Trail Guide"]=true,["Village Records"]=true,["Log Market"]=true,["Upgrade Hall"]=true,
	["Forge Workshop"]=true,["Weapon Gallery"]=true,["Pet Sanctuary"]=true}
function M.Orient(active)
	if not polishOn() then return 0 end
	local timber=active.TimberHaven.TimberHaven
	local n=0
	for _,m in ipairs(timber:GetDescendants()) do
		if m:IsA("Model") and FACE_NORTH[m.Name] then
			local f=m:FindFirstChild("Foundation")
			if f and f.CFrame.LookVector.Z<0 then
				local turn=f.CFrame*CFrame.Angles(0,math.pi,0)*f.CFrame:Inverse()
				m:PivotTo(turn*m:GetPivot())
				m:SetAttribute("StyleAOriented",true)
				n+=1
			end
		end
	end
	-- The Crafters' Plaza signboard moves to the plaza side the stations now face.
	local sign=timber:FindFirstChild("Crafters' Plaza sign",true)
	if sign then
		local p=sign:GetPivot()
		sign:PivotTo(CFrame.new(-24,p.Position.Y,-3086)*CFrame.Angles(0,math.pi,0)*(p-p.Position))
	end
	return n
end

-- M1-B 2. Legacy Kenney scenery: Records Hall becomes a Style A lodge row; the remaining Kenney
-- landmarks take flat colours from the Style A palette (their texture atlas is cleared).
local RECOLOR={
	GateArch={R(176,160,140),Enum.Material.Slate}, Cliff={R(150,148,150),Enum.Material.Slate},
	Bridge={R(150,98,60),Enum.Material.Wood}, River={R(86,166,190),Enum.Material.SmoothPlastic},
	Waterfall={R(128,194,226),Enum.Material.SmoothPlastic}, RuinedWall={R(160,150,138),Enum.Material.Slate},
}
-- Portal Cliffs gateways: low KayKit stone walls flank each threshold so the plain piers read as part of a
-- built gateway. Visual only; the Threshold, piers, inlays and the Interaction part are not touched.
local function gateways(root,b,timber,stats)
	local cliffs=timber:FindFirstChild("Portal Cliffs")
	local wall=b.Props:FindFirstChild("fence_stone_straight")
	if not (cliffs and wall) then return end
	local raw=sizeOf(wall)
	for _,g in ipairs(cliffs:GetChildren()) do
		local th=g:IsA("Model") and g:FindFirstChild("Threshold")
		if th then
			local base=th.CFrame*CF(0,th.Size.Y/2,0)
			for _,side in ipairs({-1,1}) do
				put(root,wall,base*CF(side*(th.Size.X/2+raw.X*(3.2/raw.Y)/2+.4),0,0),3.2/raw.Y,false,"Gateway wall")
			end
			stats.Gateways+=1
		end
	end
end
-- Dark slate primitives (arena standing stones, portal piers) take the weathered stone of the rim rocks.
local STONE_PARTS={["Standing stone"]=true,["Portal pier"]=true}
local function stones(timber,stats)
	for _,p in ipairs(timber:GetDescendants()) do
		if p:IsA("BasePart") and STONE_PARTS[p.Name] and p.Transparency<1 then
			p.Color=R(160,154,142) p.Material=Enum.Material.Slate
			stats.Recolored+=1
		end
	end
end
local function legacy(root,b,active,stats)
	local sceneryRoot=active:FindFirstChild("ProfessionalForestScenery")
	local scenery=sceneryRoot and sceneryRoot:FindFirstChild("Timber Haven")
	if not scenery then return end
	for _,p in ipairs(scenery:GetChildren()) do
		local rc=p:IsA("MeshPart") and p.Transparency<1 and RECOLOR[p.Name]
		if rc then
			p.TextureID="" p.Color=rc[1] p.Material=rc[2]
			stats.Recolored+=1
		elseif p.Name=="RecordsHall" and p:IsA("BasePart") and p.Transparency<1 then
			-- Face the leaderboards (the hall is their backdrop).
			local boards=workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Leaderboards")
			local look=-p.CFrame.LookVector
			if boards then
				local sum,c=Vector3.zero,0
				for _,bd in ipairs(boards:GetChildren()) do if bd:IsA("Model") then sum+=bd:GetPivot().Position c+=1 end end
				if c>0 then local d=(sum/c-p.Position)*Vector3.new(1,0,1) if d.Magnitude>1 then look=d.Unit end end
			end
			-- Stand the row well behind the boards and tall enough that the roofs rise above them.
			local base=p.CFrame*CF(0,-p.Size.Y/2,0)-look*14
			-- KayKit fronts face -Z, so build a frame whose -Z points at the boards.
			local frame=CFrame.lookAt(base.Position,base.Position+look)
			local right=frame.RightVector
			local row={{"building_tavern_blue",0,25},{"building_home_B_blue",-29,19},{"building_home_A_blue",29,18}}
			for _,r in ipairs(row) do
				local src=b.Buildings:FindFirstChild(r[1])
				if src then
					local raw=sizeOf(src)
					put(root,src,frame+right*r[2],r[3]/raw.Y,true,"Records Lodge · "..r[1])
				end
			end
			local fence=b.Props:FindFirstChild("fence_wood_straight")
			for _,x in ipairs({-42,-16,16,42}) do
				if fence then put(root,fence,(frame+right*x+frame.LookVector*5)*CFrame.Angles(0,math.pi/2,0),6,false) end
			end
			p.Transparency=1
			stats.Recolored+=1
		end
	end
end

-- M1-B 3. Horizon grade: the Woodland Valley meshes keep their shapes; colours shift toward the Style A
-- greens and fade into the haze with distance, so forest, hillside and ridges read as one landscape.
local HORIZON={["Near escarpment"]=R(98,138,76),["Lower watershed slope"]=R(108,146,88),
	["Pine silhouette"]=R(74,116,72),["Distant ridge"]=R(146,170,164)}
local HAZE=R(186,204,206)
local function horizon(active,stats)
	local h=active:FindFirstChild("WorldHorizons")
	local valley=h and h:FindFirstChild("Woodland Valley")
	if not valley then return end
	for _,p in ipairs(valley:GetDescendants()) do
		local base=p:IsA("BasePart") and HORIZON[p.Name]
		if base then
			local d=(p.Position-V(0,0,-3000))*V(1,0,1)
			local fade=math.clamp((d.Magnitude-420)/700,0,.55)
			p.Color=base:Lerp(HAZE,fade)
			p.Material=Enum.Material.SmoothPlastic
			p.CastShadow=false
			stats.Horizon+=1
		end
	end
end

-- M1-B 4. Rim: the plateau edge was lined with "Stratified cliff" blocks (plain dark Parts, no collision,
-- no query). Each block is retired and a Style A rock of the same height stands in its place, sometimes with
-- a low companion, so the edge reads as weathered stone instead of a row of boxes. Visual only.
local RIM_ROCKS={"Rock_1_J","Rock_1_K","Rock_1_M","Rock_1_N","Rock_1_P","Rock_2_E","Rock_2_G","Rock_3_M","Rock_3_Q"}
local function rim(root,b,timber,stats)
	local rng=Random.new(4242)
	local folder=Instance.new("Folder") folder.Name="Rim rocks" folder.Parent=root
	-- Weathered stone tones (flat colour + Slate; the atlas made these read as dark blocks at distance).
	local STONE={R(168,162,150),R(152,150,144),R(178,170,156),R(140,140,136)}
	local function rock(at,h)
		local src=b.Nature:FindFirstChild(RIM_ROCKS[rng:NextInteger(1,#RIM_ROCKS)])
		if not src then return end
		local raw=sizeOf(src)
		local m=put(folder,src,at,h/raw.Y,false)
		local tone=STONE[rng:NextInteger(1,#STONE)]
		for _,q in ipairs(m:GetDescendants()) do
			if q:IsA("MeshPart") then q.TextureID="" q.Color=tone q.Material=Enum.Material.Slate end
			if q:IsA("BasePart") then q.CastShadow=false end
		end
		stats.RimRocks+=1
	end
	for _,p in ipairs(timber:GetChildren()) do
		if p:IsA("BasePart") and p.Name=="Stratified cliff" and p.Transparency<1 and not p.CanCollide then
			local base=p.Position-V(0,p.Size.Y/2,0)
			local yaw=rng:NextNumber(0,6.28)
			rock(CF(base)*CFrame.Angles(0,yaw,0),p.Size.Y*rng:NextNumber(.85,1.05))
			if rng:NextNumber()<.5 then
				local side=CFrame.Angles(0,yaw,0)*V(math.max(p.Size.X,p.Size.Z)*.6,0,rng:NextNumber(-3,3))
				rock(CF(base+side)*CFrame.Angles(0,rng:NextNumber(0,6.28),0),p.Size.Y*rng:NextNumber(.3,.45))
			end
			p.Transparency=1
			stats.CliffsRetired+=1
		end
	end
end

-- M1-B 5. Station keepers (Ranger Wren pattern): script-free R15 rig, role outfit, nameplate, idle,
-- turn-to-face and wave. No collision, query or touch; anchored root, so no physics.
local KEEPERS={
	["Trail Guide"]={"Ranger Wren","Trail Guide",R(58,98,66),R(188,164,120),true},
	["Log Market"]={"Merchant Bram","Log Market",R(176,124,52),R(96,64,40)},
	["Upgrade Hall"]={"Sawyer Elm","Upgrade Hall",R(70,120,72),R(120,82,50)},
	["Forge Workshop"]={"Smith Ironbark","Forge Workshop",R(70,66,70),R(150,60,44)},
	["Weapon Gallery"]={"Curator Ash","Weapon Gallery",R(60,96,160),R(52,52,70)},
	["Pet Sanctuary"]={"Keeper Fern","Pet Sanctuary",R(48,150,150),R(200,176,128)},
	["Trait Shrine"]={"Mystic Sage","Trait Shrine",R(118,80,170),R(70,52,96)},
	["Timber Altar"]={"Oracle Willow","Timber Altar",R(232,214,170),R(176,140,60)},
}
local ANIM={Idle="rbxassetid://507766388",Wave="rbxassetid://507770239"}
local function plate(head,title,role)
	local bb=Instance.new("BillboardGui")
	bb.Name="HavenNameplate" bb.Size=UDim2.fromOffset(170,46) bb.StudsOffsetWorldSpace=V(0,2.35,0)
	bb.MaxDistance=40 bb.LightInfluence=0 bb.Adornee=head bb.Parent=head
	local t=Instance.new("TextLabel")
	t.BackgroundTransparency=1 t.Size=UDim2.new(1,0,.58,0) t.Text=title
	t.FontFace=Font.fromEnum(Enum.Font.FredokaOne) t.TextScaled=true t.TextColor3=R(255,232,168) t.Parent=bb
	local s=Instance.new("UIStroke") s.Color=R(36,24,16) s.Thickness=2 s.Parent=t
	local r=Instance.new("TextLabel")
	r.BackgroundTransparency=1 r.Position=UDim2.fromScale(0,.58) r.Size=UDim2.new(1,0,.42,0) r.Text=role
	r.FontFace=Font.fromEnum(Enum.Font.GothamBold) r.TextScaled=true r.TextColor3=R(214,236,196) r.Parent=bb
	local s2=Instance.new("UIStroke") s2.Color=R(26,40,28) s2.Thickness=1.5 s2.Parent=r
end
local function keepers(root,timber,stats)
	local src=ServerStorage:FindFirstChild("NPCModels") and ServerStorage.NPCModels:FindFirstChild("RogueLumberjack")
	if not src then return end
	local folder=Instance.new("Folder") folder.Name="Station keepers" folder.Parent=root
	local list={}
	for _,m in ipairs(timber:GetDescendants()) do
		local k=m:IsA("Model") and KEEPERS[m.Name]
		local f=k and m:FindFirstChild("Foundation")
		local counter=f and m:FindFirstChild("Service counter")
		if counter then
			local npc=src:Clone()
			for _,d in ipairs(npc:GetDescendants()) do if d:IsA("LuaSourceContainer") then d:Destroy() end end
			for _,d in ipairs(npc:GetChildren()) do
				if d:IsA("Shirt") or d:IsA("Pants") or d:IsA("BodyColors") or d:IsA("ShirtGraphic") then d:Destroy() end
			end
			npc.Name=k[1]
			for _,p in ipairs(npc:GetChildren()) do
				if p:IsA("BasePart") then
					if p.Name:find("Torso") or p.Name:find("Arm") then p.Color=k[3]
					elseif p.Name:find("Leg") or p.Name:find("Foot") then p.Color=k[4] end
				end
			end
			local hum=npc:FindFirstChildOfClass("Humanoid")
			hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
			hum.HealthDisplayType=Enum.HumanoidHealthDisplayType.AlwaysOff
			hum.BreakJointsOnDeath=false
			hum:SetStateEnabled(Enum.HumanoidStateType.Dead,false)
			for _,p in ipairs(npc:GetDescendants()) do
				if p:IsA("BasePart") then p.CanCollide=false p.CanTouch=false p.CanQuery=false p.Massless=true p.Anchored=false p.CastShadow=true end
			end
			local rootPart=npc:FindFirstChild("HumanoidRootPart")
			rootPart.Anchored=true
			if k[5] then
				local lantern=ServerStorage:FindFirstChild("ProfessionalArtAssets") and ServerStorage.ProfessionalArtAssets:FindFirstChild("Lantern")
				local hand=npc:FindFirstChild("LeftHand")
				if lantern and hand then
					local l=lantern:Clone()
					l.Size=V(.8,1.5,.8) l.Anchored=false l.CanCollide=false l.CanQuery=false l.CanTouch=false l.Massless=true
					l.CFrame=hand.CFrame*CF(0,-.95,0)
					local w=Instance.new("WeldConstraint") w.Part0=hand w.Part1=l w.Parent=l
					l.Name="Lantern" l.Parent=npc
				end
			end
			-- Beside the counter, level with it, facing the customer side (local -Z of the foundation).
			local top=f.CFrame*CF(0,f.Size.Y/2,0)
			local co=f.CFrame:PointToObjectSpace(counter.Position)
			local at=(top*CF(counter.Size.X/2+2.2,0,co.Z)).Position
			local facing=f.CFrame.LookVector
			npc:PivotTo(CFrame.lookAt(at,at+facing))
			local box,size=npc:GetBoundingBox()
			npc:PivotTo(npc:GetPivot()+V(0,at.Y-(box.Position.Y-size.Y/2),0))
			npc:SetAttribute("HavenNPC",m.Name)
			npc.Parent=folder
			plate(npc:FindFirstChild("Head"),k[1],k[2])
			local animator=hum:FindFirstChildOfClass("Animator") or Instance.new("Animator",hum)
			local tracks={}
			for name,id in pairs(ANIM) do
				local a=Instance.new("Animation") a.AnimationId=id
				local ok,track=pcall(function() return animator:LoadAnimation(a) end)
				if ok then tracks[name]=track end
			end
			if tracks.Idle then tracks.Idle.Looped=true tracks.Idle:Play(.3) end
			table.insert(list,{Root=rootPart,At=rootPart.Position,Home=rootPart.CFrame,Tracks=tracks,Last=0,Greeted={}})
			stats.Keepers+=1
		end
	end
	-- One shared 4 Hz loop for every keeper: turn toward the nearest player within 18 studs, wave now and then.
	local Players=game:GetService("Players")
	task.spawn(function()
		while folder.Parent do
			task.wait(.25)
			local now=os.clock()
			for _,k in ipairs(list) do
				local best,dist=nil,18
				for _,pl in ipairs(Players:GetPlayers()) do
					local r=pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
					if r then local d=(r.Position-k.At).Magnitude if d<dist then best,dist=pl,d end end
				end
				local target=k.Home
				if best then
					local p=best.Character.HumanoidRootPart.Position
					local flat=V(p.X,k.At.Y,p.Z)
					if (flat-k.At).Magnitude>1 then target=CFrame.lookAt(k.At,flat) end
					if dist<14 and k.Tracks.Wave and now-k.Last>9 and (k.Greeted[best] or 0)<now-25 then
						k.Last=now k.Greeted[best]=now k.Tracks.Wave:Play(.2)
					end
				end
				k.Root.CFrame=k.Root.CFrame:Lerp(target,.35)
			end
		end
	end)
end

-- M1-B 6. Old counter labels: the Haven Guild card replaces "Interact"; "Reserved" counters say nothing.
local function counterLabels(timber,stats)
	for _,m in ipairs(timber:GetDescendants()) do
		if m:IsA("BillboardGui") and m.Name=="Navigation" and m.Parent and m.Parent.Name=="Service counter" then
			m.Enabled=false
			stats.LabelsRetired+=1
		end
	end
end

-- M1-B 7. Signboards: Timber signs were one-sided, so players arriving from the other side saw a dark
-- slab. The face is mirrored onto the back. Two signs that stood in front of a station counter move aside.
local SIGN_MOVES={["Collectors' Row sign"]=V(-186,0,-3028),["Improve your blade sign"]=V(10,0,-3020)}
local function signs(active,stats)
	local pkg=active:FindFirstChild("TimberHaven")
	if not pkg then return end
	for _,g in ipairs(pkg:GetDescendants()) do
		if g:IsA("SurfaceGui") and g.Face==Enum.NormalId.Front and g.Parent and g.Parent.Name=="Signboard"
			and not g.Parent:FindFirstChild(g.Name.."_Back") then
			local back=g:Clone()
			back.Name=g.Name.."_Back" back.Face=Enum.NormalId.Back back.Parent=g.Parent
			stats.SignsTwoSided+=1
		end
	end
	for name,to in pairs(SIGN_MOVES) do
		local s=pkg:FindFirstChild(name,true)
		if s and s:IsA("Model") then
			local p=s:GetPivot()
			s:PivotTo(CF(to.X,p.Position.Y,to.Z)*(p-p.Position))
			stats.SignsMoved+=1
		end
	end
end

function M.Dress(active)
	local b=bank()
	local stats={Buildings=0,Props=0,Swapped=0,Vignettes=0,Recolored=0,Horizon=0,RimRocks=0,Keepers=0,LabelsRetired=0,SignsTwoSided=0,SignsMoved=0,Gateways=0,CliffsRetired=0}
	local pkg=active:FindFirstChild("TimberHaven")
	local timber=pkg and pkg:FindFirstChild("TimberHaven")
	assert(timber,"Timber Haven package not active")
	local root=Instance.new("Folder") root.Name="HavenStyleA"
	for _,m in ipairs(timber:GetDescendants()) do
		if m:IsA("Model") and STATIONS[m.Name] then station(root,b,m,stats) end
	end
	local sceneryRoot=active:FindFirstChild("ProfessionalForestScenery")
	swapDecor(root,b,sceneryRoot and sceneryRoot:FindFirstChild("Timber Haven"),stats)
	for _,v in ipairs(VIGNETTES) do
		local at=CF(v[1])*CFrame.Angles(0,v[2],0)
		for _,item in ipairs(v[3]) do
			local s=b[item[1]]:FindFirstChild(item[2])
			if s then put(root,s,at*CF(item[4]),item[3],false) end
		end
		stats.Vignettes+=1
	end
	local well=b.Buildings:FindFirstChild("building_well_blue")
	if well then put(root,well,CF(0,.4,-3088),7,true,"Crafters' Well") end
	if polishOn() then
		legacy(root,b,active,stats)
		gateways(root,b,timber,stats)
		stones(timber,stats)
		horizon(active,stats)
		rim(root,b,timber,stats)
		keepers(root,timber,stats)
		counterLabels(timber,stats)
		signs(active,stats)
	end
	for k,v in pairs(stats) do root:SetAttribute(k,v) end
	root.Parent=active
	return stats
end

return M
