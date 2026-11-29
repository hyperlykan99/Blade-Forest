-- HavenStyleA (Claude, Blade-Forest issue #1, M1-A). Timber Haven in the approved Style A (KayKit, CC0).
-- Startup-only and reversible: clear Workspace attribute BladeStyleA and restart the server.
-- Visual only. Tree hitboxes, trunks, IDs, rarity, health, rewards, mutation rolls, regrowth rules,
-- station foundations, counters, prompts and travel are not changed.
-- Assets: ServerStorage.StyleAAssets (built in Edit from uploads 73726476288726 / 119167768377579 /
-- 113951786971731, see docs/makeover/M1_A_ASSET_IMPORT.md).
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
			professional.Templates[id]=tpl:Clone()
			n+=1
		end
	end
	return n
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

function M.Dress(active)
	local b=bank()
	local stats={Buildings=0,Props=0,Swapped=0,Vignettes=0}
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
	for k,v in pairs(stats) do root:SetAttribute(k,v) end
	root.Parent=active
	return stats
end

return M
