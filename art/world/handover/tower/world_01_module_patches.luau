-- Tower removal, WORLD PLACE copy (run there 2026-12-19): WorldConfig, HubBuild, SharedBuild, XmasRoofs, WorldChecks.
local gen = game:GetService("ServerStorage").WorldGen
local function ck(s) local k = 0 for i = 1, #s do k = (k * 31 + string.byte(s, i)) % 2147483647 end return #s, k end
local plan = {}
local report = {}
do
	local m = gen:FindFirstChild("WorldConfig")
	assert(m and m:IsA("ModuleScript"), "no WorldGen.WorldConfig")
	local src = (m.Source :: string):gsub("\r\n", "\n")
	local l0, k0 = ck(src)
	if l0 == 100004 and k0 == 273672164 then
		table.insert(report, "WorldConfig already 100004/273672164")
	else
		assert(l0 == 98183 and k0 == 394984118, string.format("WorldConfig is not the text this patch expects: %d/%d (want 98183/394984118)", l0, k0))
		do
			local o, n = [==[
	-- The Dig Tower's art (its sizes are Config.Surface.tower*).
	tower = {
		hazardBands = { 1, 5 }, -- heights of the two striped bands on every leg
		hazardBand = 2, -- band height
]==], [==[
	-- The Dig Tower's art (its sizes are Config.Surface.tower*).
	tower = {
		-- Max, 2026-12-19, through the master chat: "remove the big tower that shows the different biomes". false builds
		-- no Dig Tower and no biome map: only the parked cage's floor stays in the notch, as PitRim.LiftPlate (the
		-- surface's ElevatorStop and BiomeLanding), the elevator rail ends under it (Shared.railTopNoTower) and a small
		-- park stands where the legs stood (Hub.towerSpot). true builds the tower as before.
		use = false,
		hazardBands = { 1, 5 }, -- heights of the two striped bands on every leg
		hazardBand = 2, -- band height
]==]
			local at = string.find(src, o, 1, true)
			assert(at and not string.find(src, o, at + 1, true), "WorldConfig: a hunk's old text is not there exactly once")
			src = string.sub(src, 1, at - 1) .. n .. string.sub(src, at + #o)
		end
		do
			local o, n = [==[
		Leaderboards = { { "DirtBones", -6.3, -10.9, 15, 1 }, { "PodiumSet", 6.3, -10.4, 0, 1 }, { "CrateSmall", -6.2, 10, -8, 1 }, { "Barrel", 6.2, 10, 0, 1 } },
		Spare = { { "Planks", -6.2, -10.6, 80, 0.8 }, { "Sawhorse", 6.2, -10.4, 10, 1 }, { "CrateSmall", -6.2, 10, -8, 1 }, { "DirtBones", 6.2, 10.2, 40, 1 } },
	},
	-- Modelled stands in place of the generated stall: the Blender stands of art/world/kit (IMPORT.md there, "The hub
]==], [==[
		Leaderboards = { { "DirtBones", -6.3, -10.9, 15, 1 }, { "PodiumSet", 6.3, -10.4, 0, 1 }, { "CrateSmall", -6.2, 10, -8, 1 }, { "Barrel", 6.2, 10, 0, 1 } },
		Spare = { { "Planks", -6.2, -10.6, 80, 0.8 }, { "Sawhorse", 6.2, -10.4, 10, 1 }, { "CrateSmall", -6.2, 10, -8, 1 }, { "DirtBones", 6.2, 10.2, 40, 1 } },
		-- Gear and Codes: Default's path-side props only (2026-12-19, with the Dig Tower removed). The walking routes now
		-- pass in front of these two stalls, and the walk test's planner (PlayTests) cut straight through the crate and
		-- the barrel on their pit side (its navigation mesh does not see their small collision boxes) and stuck there:
		-- 3 of 18 walks. Without those two props all 18 pass (measured on a copy of the dev place, 2026-12-19).
		Gear = { { "DirtBones", -6.3, -10.9, 15, 1 }, { "ToolLean", -7.1, -8.9, 0, 1 }, { "Wheelbarrow", 6.3, -11.2, 82, 0.78 } },
		Codes = { { "DirtBones", -6.3, -10.9, 15, 1 }, { "ToolLean", -7.1, -8.9, 0, 1 }, { "Wheelbarrow", 6.3, -11.2, 82, 0.78 } },
	},
	-- Modelled stands in place of the generated stall: the Blender stands of art/world/kit (IMPORT.md there, "The hub
]==]
			local at = string.find(src, o, 1, true)
			assert(at and not string.find(src, o, at + 1, true), "WorldConfig: a hunk's old text is not there exactly once")
			src = string.sub(src, 1, at - 1) .. n .. string.sub(src, at + #o)
		end
		do
			local o, n = [==[
	},
	northAnchor = 140, -- the north park's cluster anchor, studs from the pit centre (behind the Dig Tower)
}

]==], [==[
	},
	northAnchor = 140, -- the north park's cluster anchor, studs from the pit centre (behind the Dig Tower)
	-- Where the Dig Tower stood, with tower.use off (2026-12-19): two trees, a bench facing the pit and a lamp, in the
	-- grass between the rim (80) and the ring path (108), clear of the Rebirth and Index stands (their boxes start 17
	-- and 15 studs either side of north). Same rows as clusters (kit model, studs clockwise, studs outward, yaw, scale).
	towerSpot = { { "TreeS", -8.5, 19, 10, 1 }, { "TreeS", 7, 21, 200, 1 }, { "Bench", -2, 8, 180, 1 }, { "Lamp", 4, 8, 0, 1 } },
	towerSpotAnchor = 80, -- studs from the pit centre: the rim's outer edge
}

]==]
			local at = string.find(src, o, 1, true)
			assert(at and not string.find(src, o, at + 1, true), "WorldConfig: a hunk's old text is not there exactly once")
			src = string.sub(src, 1, at - 1) .. n .. string.sub(src, at + #o)
		end
		do
			local o, n = [==[
	rack = Vector3.new(1.2, 0, 0.5), -- the toothed strip between the rails: width and depth (it is as long as the rail)
	railTop = 8, -- the rail reaches this far above the rim (into the parked cage)
	rulerSide = 3.5, -- the depth ruler: a mast inside the notch, this far clockwise of its middle ...
	rulerOut = 0.6, -- ... its middle this far behind the pit wall's line
]==], [==[
	rack = Vector3.new(1.2, 0, 0.5), -- the toothed strip between the rails: width and depth (it is as long as the rail)
	railTop = 8, -- the rail reaches this far above the rim (into the parked cage)
	railTopNoTower = -0.7, -- with Hub.tower.use off: the rail's top this far from the rim's top, just under the LiftPlate
	rulerSide = 3.5, -- the depth ruler: a mast inside the notch, this far clockwise of its middle ...
	rulerOut = 0.6, -- ... its middle this far behind the pit wall's line
]==]
			local at = string.find(src, o, 1, true)
			assert(at and not string.find(src, o, at + 1, true), "WorldConfig: a hunk's old text is not there exactly once")
			src = string.sub(src, 1, at - 1) .. n .. string.sub(src, at + #o)
		end
		local l1, k1 = ck(src)
		assert(l1 == 100004 and k1 == 273672164, string.format("WorldConfig after the hunks is %d/%d, want 100004/273672164", l1, k1))
		table.insert(plan, { m = m, src = src })
		table.insert(report, "WorldConfig 98183/394984118 -> 100004/273672164 (4 hunks)")
	end
end
do
	local m = gen:FindFirstChild("HubBuild")
	assert(m and m:IsA("ModuleScript"), "no WorldGen.HubBuild")
	local src = (m.Source :: string):gsub("\r\n", "\n")
	local l0, k0 = ck(src)
	if l0 == 59262 and k0 == 660352496 then
		table.insert(report, "HubBuild already 59262/660352496")
	else
		assert(l0 == 58178 and k0 == 1846930091, string.format("HubBuild is not the text this patch expects: %d/%d (want 58178/1846930091)", l0, k0))
		do
			local o, n = [==[
-- Every stud and colour comes from WorldConfig (Surface, HubParts, Hub, Shared, StationGroups, Stations).
-- Folders: Ground, PitRim, PlotPaths, Plots, Stations, DigTower, Boundary, Decor.
-- Placement fractions of a part's own size (halves, quarters) stay in code; every other stud comes from the config.
-- Status: run in Studio 2026-11-30 (Phase 2, with the CP2 review fixes). The modelled stands (Config.Hub.stands,
]==], [==[
-- Every stud and colour comes from WorldConfig (Surface, HubParts, Hub, Shared, StationGroups, Stations).
-- Folders: Ground, PitRim, PlotPaths, Plots, Stations, DigTower, Boundary, Decor.
-- 2026-12-19 (Max): Config.Hub.tower.use false (the default now) builds no DigTower: the cage floor stays as
-- PitRim.LiftPlate and Decor.TowerPark (Config.Hub.towerSpot) stands in its place; HubTests.mapSight needs the tower.
-- Placement fractions of a part's own size (halves, quarters) stay in code; every other stud comes from the config.
-- Status: run in Studio 2026-11-30 (Phase 2, with the CP2 review fixes). The modelled stands (Config.Hub.stands,
]==]
			local at = string.find(src, o, 1, true)
			assert(at and not string.find(src, o, at + 1, true), "HubBuild: a hunk's old text is not there exactly once")
			src = string.sub(src, 1, at - 1) .. n .. string.sub(src, at + #o)
		end
		do
			local o, n = [==[
	local S, HP, H, C, T, Sh = cfg.Surface, cfg.HubParts, cfg.Hub, cfg.Hub.colors, cfg.Hub.tower, cfg.Shared
	local R = cfg.PIT_RADIUS
	local model = Art.model("DigTower", "dig_tower")
	local inner, outer = R + S.rimLipWidth + S.towerLeg / 2, R + S.rimLipWidth + S.towerDepth - S.towerLeg / 2
]==], [==[
	local S, HP, H, C, T, Sh = cfg.Surface, cfg.HubParts, cfg.Hub, cfg.Hub.colors, cfg.Hub.tower, cfg.Shared
	local R = cfg.PIT_RADIUS
	if not T.use then
		-- no tower (Max, 2026-12-19): the parked cage's floor stays over the notch as a walkable plate in PitRim, with
		-- the same size, place, colour, attribute and tags as the cage floor below
		local cage = T.cage
		local cageOut = R + (Sh.notchDepth - cage.Z) / 2 + cage.Z / 2
		local cageBase = Kit.frame(cfg, 0, cageOut, H.rimRise)
		local plate = Kit.box(root:FindFirstChild("PitRim"), "LiftPlate", Vector3.new(cage.X, T.cageFloor, cage.Z), cageBase * CFrame.new(0, -T.cageFloor / 2, 0), { color = C.metalDark, collide = true })
		plate:SetAttribute("Biome", 0)
		Art.tag(plate, "ElevatorStop")
		Art.tag(plate, "BiomeLanding")
		return
	end
	local model = Art.model("DigTower", "dig_tower")
	local inner, outer = R + S.rimLipWidth + S.towerLeg / 2, R + S.rimLipWidth + S.towerDepth - S.towerLeg / 2
]==]
			local at = string.find(src, o, 1, true)
			assert(at and not string.find(src, o, at + 1, true), "HubBuild: a hunk's old text is not there exactly once")
			src = string.sub(src, 1, at - 1) .. n .. string.sub(src, at + #o)
		end
		do
			local o, n = [==[
		-- the park behind the Dig Tower
		cluster(cfg, kit, Kit.folder(folder, "NorthPark"), H.clusters.North, 0, H.northAnchor)
	end
	-- trees on the park ring between the expansions and the boundary cliff
]==], [==[
		-- the park behind the Dig Tower
		cluster(cfg, kit, Kit.folder(folder, "NorthPark"), H.clusters.North, 0, H.northAnchor)
		-- where the Dig Tower stood, with the tower off (Max, 2026-12-19)
		if not H.tower.use then
			cluster(cfg, kit, Kit.folder(folder, "TowerPark"), H.towerSpot, 0, H.towerSpotAnchor)
		end
	end
	-- trees on the park ring between the expansions and the boundary cliff
]==]
			local at = string.find(src, o, 1, true)
			assert(at and not string.find(src, o, at + 1, true), "HubBuild: a hunk's old text is not there exactly once")
			src = string.sub(src, 1, at - 1) .. n .. string.sub(src, at + #o)
		end
		local l1, k1 = ck(src)
		assert(l1 == 59262 and k1 == 660352496, string.format("HubBuild after the hunks is %d/%d, want 59262/660352496", l1, k1))
		table.insert(plan, { m = m, src = src })
		table.insert(report, "HubBuild 58178/1846930091 -> 59262/660352496 (3 hunks)")
	end
end
do
	local m = gen:FindFirstChild("SharedBuild")
	assert(m and m:IsA("ModuleScript"), "no WorldGen.SharedBuild")
	local src = (m.Source :: string):gsub("\r\n", "\n")
	local l0, k0 = ck(src)
	if l0 == 10323 and k0 == 533583963 then
		table.insert(report, "SharedBuild already 10323/533583963")
	else
		assert(l0 == 10171 and k0 == 241828908, string.format("SharedBuild is not the text this patch expects: %d/%d (want 10171/241828908)", l0, k0))
		do
			local o, n = [==[
	local R = cfg.PIT_RADIUS
	local root = Kit.folder(nil, "Shared")
	local top = H.rimRise + Sh.railTop
	local bottom = -cfg.SURFACE_THICKNESS - cfg.BuiltBiomes * cfg.BIOME_HEIGHT
	local length = top - bottom
]==], [==[
	local R = cfg.PIT_RADIUS
	local root = Kit.folder(nil, "Shared")
	-- with the Dig Tower gone (Hub.tower.use off, 2026-12-19) the rail ends just under the notch's LiftPlate
	local top = H.rimRise + (if H.tower.use then Sh.railTop else Sh.railTopNoTower)
	local bottom = -cfg.SURFACE_THICKNESS - cfg.BuiltBiomes * cfg.BIOME_HEIGHT
	local length = top - bottom
]==]
			local at = string.find(src, o, 1, true)
			assert(at and not string.find(src, o, at + 1, true), "SharedBuild: a hunk's old text is not there exactly once")
			src = string.sub(src, 1, at - 1) .. n .. string.sub(src, at + #o)
		end
		local l1, k1 = ck(src)
		assert(l1 == 10323 and k1 == 533583963, string.format("SharedBuild after the hunks is %d/%d, want 10323/533583963", l1, k1))
		table.insert(plan, { m = m, src = src })
		table.insert(report, "SharedBuild 10171/241828908 -> 10323/533583963 (1 hunks)")
	end
end
do
	local m = gen:FindFirstChild("XmasRoofs")
	assert(m and m:IsA("ModuleScript"), "no WorldGen.XmasRoofs")
	local src = (m.Source :: string):gsub("\r\n", "\n")
	local l0, k0 = ck(src)
	if l0 == 17467 and k0 == 2096155437 then
		table.insert(report, "XmasRoofs already 17467/2096155437")
	else
		assert(l0 == 17087 and k0 == 22277851, string.format("XmasRoofs is not the text this patch expects: %d/%d (want 17087/22277851)", l0, k0))
		do
			local o, n = [==[
--                             MeshPart's own axes: the importer turns a GLB half a turn about Y, so the GLB's x and z
--                             change sign.
--   the Dig Tower             a slab on the head, lumps on all four edges, and two low drifts on top
-- The look follows the props chat's snow caps: colour `cloud` (250, 252, 255), SmoothPlastic, the kit's stud overlay
-- (one "L" per stud, 128 px = one stud) on the tops, no shadows, and nothing collides, touches or answers raycasts.
]==], [==[
--                             MeshPart's own axes: the importer turns a GLB half a turn about Y, so the GLB's x and z
--                             change sign.
--   the Dig Tower             a slab on the head, lumps on all four edges, and two low drifts on top (only while the
--                             hub has one: Config.Hub.tower.use is off since 2026-12-19)
-- The look follows the props chat's snow caps: colour `cloud` (250, 252, 255), SmoothPlastic, the kit's stud overlay
-- (one "L" per stud, 128 px = one stud) on the tops, no shadows, and nothing collides, touches or answers raycasts.
]==]
			local at = string.find(src, o, 1, true)
			assert(at and not string.find(src, o, at + 1, true), "XmasRoofs: a hunk's old text is not there exactly once")
			src = string.sub(src, 1, at - 1) .. n .. string.sub(src, at + #o)
		end
		do
			local o, n = [==[
		out.Parent = folder
		roofs += 1
	else
		table.insert(faults, "the hub has no DigTower")
	end
	local parts = 0
	for _, d in folder:GetDescendants() do
]==], [==[
		out.Parent = folder
		roofs += 1
	end -- no DigTower since 2026-12-19 (Config.Hub.tower.use off): no tower snow, and no fault
	local parts = 0
	for _, d in folder:GetDescendants() do
]==]
			local at = string.find(src, o, 1, true)
			assert(at and not string.find(src, o, at + 1, true), "XmasRoofs: a hunk's old text is not there exactly once")
			src = string.sub(src, 1, at - 1) .. n .. string.sub(src, at + #o)
		end
		do
			local o, n = [==[
		end
	end
	if not folder:FindFirstChild("Snow_DigTower") then
		table.insert(faults, "the Dig Tower has no snow")
	end
	if folder:GetAttribute("Parts") ~= parts or dressing:GetAttribute("Roofs") ~= parts then
]==], [==[
		end
	end
	local hasTower = surface:FindFirstChild("DigTower") ~= nil
	if hasTower and not folder:FindFirstChild("Snow_DigTower") then
		table.insert(faults, "the Dig Tower has no snow")
	elseif not hasTower and folder:FindFirstChild("Snow_DigTower") then
		table.insert(faults, "snow for a Dig Tower the hub no longer has")
	end
	if folder:GetAttribute("Parts") ~= parts or dressing:GetAttribute("Roofs") ~= parts then
]==]
			local at = string.find(src, o, 1, true)
			assert(at and not string.find(src, o, at + 1, true), "XmasRoofs: a hunk's old text is not there exactly once")
			src = string.sub(src, 1, at - 1) .. n .. string.sub(src, at + #o)
		end
		do
			local o, n = [==[
		return "ROOF SNOW FAULTS: " .. table.concat(faults, "; ")
	end
	return string.format("ROOF SNOW OK: %d stations and the tower, %d parts, %d stud textures", want, parts, textures)
end

]==], [==[
		return "ROOF SNOW FAULTS: " .. table.concat(faults, "; ")
	end
	return string.format("ROOF SNOW OK: %d stations%s, %d parts, %d stud textures", want, if hasTower then " and the tower" else "", parts, textures)
end

]==]
			local at = string.find(src, o, 1, true)
			assert(at and not string.find(src, o, at + 1, true), "XmasRoofs: a hunk's old text is not there exactly once")
			src = string.sub(src, 1, at - 1) .. n .. string.sub(src, at + #o)
		end
		local l1, k1 = ck(src)
		assert(l1 == 17467 and k1 == 2096155437, string.format("XmasRoofs after the hunks is %d/%d, want 17467/2096155437", l1, k1))
		table.insert(plan, { m = m, src = src })
		table.insert(report, "XmasRoofs 17087/22277851 -> 17467/2096155437 (4 hunks)")
	end
end
do
	local m = gen:FindFirstChild("WorldChecks")
	assert(m and m:IsA("ModuleScript"), "no WorldGen.WorldChecks")
	local src = (m.Source :: string):gsub("\r\n", "\n")
	local l0, k0 = ck(src)
	if l0 == 22325 and k0 == 591336678 then
		table.insert(report, "WorldChecks already 22325/591336678")
	else
		assert(l0 == 22280 and k0 == 155093611, string.format("WorldChecks is not the text this patch expects: %d/%d (want 22280/155093611)", l0, k0))
		do
			local o, n = [==[
	if stops ~= 1 then
		ok = false
		table.insert(bad, `ElevatorStop at the Dig Tower {stops} of 1`)
	end
	return ok, string.format("%d plots and %d stalls with full marker sets%s", plotCount, stationCount, short(bad, 500))
]==], [==[
	if stops ~= 1 then
		ok = false
		table.insert(bad, `surface ElevatorStop (the cage floor, or the LiftPlate with the tower off) {stops} of 1`)
	end
	return ok, string.format("%d plots and %d stalls with full marker sets%s", plotCount, stationCount, short(bad, 500))
]==]
			local at = string.find(src, o, 1, true)
			assert(at and not string.find(src, o, at + 1, true), "WorldChecks: a hunk's old text is not there exactly once")
			src = string.sub(src, 1, at - 1) .. n .. string.sub(src, at + #o)
		end
		local l1, k1 = ck(src)
		assert(l1 == 22325 and k1 == 591336678, string.format("WorldChecks after the hunks is %d/%d, want 22325/591336678", l1, k1))
		table.insert(plan, { m = m, src = src })
		table.insert(report, "WorldChecks 22280/155093611 -> 22325/591336678 (1 hunks)")
	end
end
-- every module checked: write them all, each as a fresh ModuleScript in the old one's place (require() caches a
-- module per instance, so a new Source in the old instance would not run in this Studio session)
for _, p in plan do
	local parent = p.m.Parent
	local fresh = p.m:Clone()
	fresh.Source = p.src
	p.m:Destroy()
	fresh.Parent = parent
end
return "MODULE PATCHES OK: " .. table.concat(report, "; ")
