-- Tower removal, in place (world chat, 2026-12-19). Max, through the master chat: "Also remove the big tower that shows
-- the different biomes." Run in Edit, after 01_module_patches.luau. It changes only what a hub rebuilt with
-- Config.Hub.tower.use off would differ in (measured in the world place: see HANDOVER.md):
--   1. Surface.DigTower goes (95 parts: legs, braces, head, wheel, beacon, ladder, cage, cables and the 30-row biome
--      map). Its CageFloor stays as Surface.PitRim.LiftPlate: the surface's ElevatorStop and BiomeLanding (tags,
--      Biome 0) over the notch, walkable (LF_Ground), same size and place.
--   2. Surface.Decor.TowerPark: two trees, a bench facing the pit and a lamp where the legs stood (Config.Hub.towerSpot),
--      copies of the hub's own decor models at scale 1.
--   3. Shared.ElevatorRail: its two rails and rack end just under the LiftPlate (Config.Shared.railTopNoTower) instead
--      of 8 studs above the rim, where the cage was.
--   4. The Christmas set's snow on the tower (Roofs.Snow_DigTower), if the set is in the place.
--   5. The Gear and Codes stalls lose the crate and barrel on their pit side (FootCrateSmall, FootBarrel), as
--      Config.Hub.stationFoot now lists for them: with the tower gone, three walk-test routes pass in front of these
--      stalls and stuck on those two props (15 of 18 walks; 18 of 18 without them).
--   6. SolidPass.apply again, so the new park props get their unseen collision boxes (and the removed props lose
--      theirs).
-- A second run finds no DigTower and a TowerPark and changes nothing. To undo: revert the file from the backup.
local CollectionService = game:GetService("CollectionService")
local SS = game:GetService("ServerStorage")

local world = workspace:FindFirstChild("World")
assert(world, "no Workspace.World: wrong place?")
local surface = world:FindFirstChild("Surface")
assert(surface, "no Workspace.World.Surface")
local shared = world:FindFirstChild("Shared")
assert(shared, "no Workspace.World.Shared")
local decor = surface:FindFirstChild("Decor")
local rimFolder = surface:FindFirstChild("PitRim")
assert(decor and rimFolder, "no Surface.Decor or Surface.PitRim")

local tower = surface:FindFirstChild("DigTower")
if not tower and decor:FindFirstChild("TowerPark") and rimFolder:FindFirstChild("LiftPlate") then
	return "TOWER ALREADY REMOVED: no DigTower; Decor.TowerPark and PitRim.LiftPlate are there. Nothing changed."
end
assert(tower and tower:IsA("Model"), "no Surface.DigTower model, and no TowerPark either: stop and ask the world chat")
assert(not decor:FindFirstChild("TowerPark"), "Decor.TowerPark is there already but so is the DigTower: stop and ask")

-- fresh copies of the generators (require() caches a module per instance), from the patched WorldGen
local gen = SS:FindFirstChild("WorldGen")
assert(gen, "no ServerStorage.WorldGen")
local run = gen:Clone()
run.Name = "WorldGen_towerRun"
run.Parent = SS
local ok, cfg = pcall(require, run:FindFirstChild("WorldConfig"))
local Kit = ok and require(run:FindFirstChild("Kit")) :: any
local SolidPass = ok and require(run:FindFirstChild("SolidPass")) :: any
local XmasRoofs = ok and run:FindFirstChild("XmasRoofs") and require(run:FindFirstChild("XmasRoofs")) :: any
if not ok then
	run:Destroy()
	error("require WorldConfig failed: " .. tostring(cfg))
end
local H, Sh = cfg.Hub, cfg.Shared
if H.tower.use ~= false or H.towerSpot == nil or Sh.railTopNoTower == nil or H.stationFoot.Gear == nil then
	run:Destroy()
	error("WorldGen.WorldConfig has no tower switch: run 01_module_patches.luau first")
end

local lines: { string } = {}
local function countParts(root: Instance): number
	local n = 0
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then
			n += 1
		end
	end
	return n
end
local function tagged(root: Instance, tag: string): number
	local n = 0
	for _, d in root:GetDescendants() do
		if CollectionService:HasTag(d, tag) then
			n += 1
		end
	end
	return n
end
local worldBefore = countParts(world)
local mapRowsBefore = tagged(surface, "BiomeMapRow")

-- 1. the plate stays, the tower goes
local floor = tower:FindFirstChild("CageFloor")
assert(floor and floor:IsA("BasePart"), "the DigTower has no CageFloor")
assert(CollectionService:HasTag(floor, "ElevatorStop") and CollectionService:HasTag(floor, "BiomeLanding"), "the CageFloor lacks its ElevatorStop/BiomeLanding tags")
local towerParts = countParts(tower)
floor.Name = "LiftPlate"
floor.Parent = rimFolder
CollectionService:AddTag(floor, "LF_Ground") -- a rebuilt hub tags every loose part of the rim walkable
tower:Destroy()
table.insert(lines, string.format("DigTower removed: %d parts (its CageFloor kept as PitRim.LiftPlate)", towerParts))

-- 2. the park where the legs stood
local function source(name: string): Model
	local best: Model?, gap = nil, math.huge
	for _, m in decor:GetDescendants() do
		if m:IsA("Model") and m.Name == name and m.Parent and m.Parent:IsA("Folder") then
			local g = math.abs(m:GetScale() - 1)
			if g < gap then
				best, gap = m, g
			end
		end
	end
	assert(best, "no " .. name .. " in Surface.Decor to copy")
	return best :: Model
end
local park = Kit.folder(nil, "TowerPark")
local placed = {}
for _, row in H.towerSpot do
	local name: string, lateral: number, outward: number, yaw: number, scale: number = row[1], row[2], row[3], row[4], row[5]
	local m = source(name):Clone()
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") and d.Name == SolidPass.PARAMS.boxName and d:GetAttribute("SolidPass") ~= nil then
			d:Destroy() -- the copy's own boxes come from SolidPass.apply below
		end
	end
	if math.abs(m:GetScale() - scale) > 1e-6 then
		m:ScaleTo(scale)
	end
	m:PivotTo(Kit.frame(cfg, 0, H.towerSpotAnchor + outward, 0, lateral) * CFrame.Angles(0, math.rad(yaw), 0))
	m.Parent = park
	table.insert(placed, name)
end
park.Parent = decor
table.insert(lines, "Decor.TowerPark: " .. table.concat(placed, ", "))

-- 3. the rail ends under the plate
local rail = shared:FindFirstChild("ElevatorRail")
assert(rail, "no Shared.ElevatorRail")
local oldTop = H.rimRise + Sh.railTop
local newTop = H.rimRise + Sh.railTopNoTower
local bottom = -cfg.SURFACE_THICKNESS - cfg.BuiltBiomes * cfg.BIOME_HEIGHT
local trimmed = 0
for _, p in rail:GetChildren() do
	if p:IsA("BasePart") and (p.Name == "Rail" or p.Name == "Rack") then
		local top = p.Position.Y + p.Size.Y / 2
		local low = p.Position.Y - p.Size.Y / 2
		assert(math.abs(top - oldTop) < 0.01 and math.abs(low - bottom) < 0.01, string.format("Shared.ElevatorRail.%s runs %.2f to %.2f, not %.2f to %.2f", p.Name, low, top, bottom, oldTop))
		p.Size = Vector3.new(p.Size.X, newTop - bottom, p.Size.Z)
		p.CFrame = CFrame.new(p.Position.X, (newTop + bottom) / 2, p.Position.Z) * p.CFrame.Rotation
		trimmed += 1
	end
end
assert(trimmed == 3, "Shared.ElevatorRail: " .. trimmed .. " rails and racks, want 3")
rail:SetAttribute("Top", newTop)
table.insert(lines, string.format("Shared.ElevatorRail: 3 parts now end at y %.2f (was %.2f)", newTop, oldTop))

-- 4. the tower's snow in the Christmas set (parked in ServerStorage while off, in the workspace while on)
local snows = {}
for _, root in { SS, workspace } do
	for _, d in root:GetDescendants() do
		if d.Name == "Snow_DigTower" and d:IsA("Model") and not d:IsDescendantOf(run) then
			table.insert(snows, d)
		end
	end
end
local snowNote = "no tower snow in the place"
for _, d in snows do
	local roofs = d.Parent :: Instance
	local dressing = roofs.Parent :: Instance
	local n = countParts(d)
	d:Destroy()
	if typeof(roofs:GetAttribute("Parts")) == "number" then
		roofs:SetAttribute("Parts", roofs:GetAttribute("Parts") - n)
	end
	if dressing and typeof(dressing:GetAttribute("Roofs")) == "number" then
		dressing:SetAttribute("Roofs", dressing:GetAttribute("Roofs") - n)
	end
	snowNote = string.format("Snow_DigTower removed from %s (%d parts)", roofs:GetFullName(), n)
	if XmasRoofs and dressing then
		snowNote ..= "; " .. XmasRoofs.check(dressing, surface)
	end
end
table.insert(lines, snowNote)

-- 5. the stalls' foot props as Config.Hub.stationFoot lists them now (Gear and Codes: no crate or barrel on the pit
-- side); a stall with more Foot props of a name than its list has loses the extra ones
local stations = surface:FindFirstChild("Stations")
assert(stations, "no Surface.Stations")
local footGone = {}
for _, st in stations:GetChildren() do
	local kind = string.match(st.Name, "^Station%d+_(%a+)")
	local list = kind and H.stationFoot[kind] or H.stationFoot.Default
	local want: { [string]: number } = {}
	for _, item in list do
		want["Foot" .. item[1]] = (want["Foot" .. item[1]] or 0) + 1
	end
	for _, m in st:GetChildren() do
		if m:IsA("Model") and string.match(m.Name, "^Foot") then
			if (want[m.Name] or 0) > 0 then
				want[m.Name] -= 1
			else
				table.insert(footGone, st.Name .. "." .. m.Name)
				m:Destroy()
			end
		end
	end
end
table.sort(footGone)
table.insert(lines, "foot props removed: " .. (if #footGone > 0 then table.concat(footGone, ", ") else "none"))

-- 6. the unseen collision boxes, with the park's
local solid = SolidPass.apply(surface)
local faults, solidLines = SolidPass.check(surface)
table.insert(lines, solid)
table.insert(lines, solidLines[1])
run:Destroy()

local stops, landings, mapRows = tagged(surface, "ElevatorStop"), tagged(surface, "BiomeLanding"), tagged(surface, "BiomeMapRow")
table.insert(lines, string.format("tags on the surface: BiomeMapRow %d (was %d), ElevatorStop %d, BiomeLanding %d", mapRows, mapRowsBefore, stops, landings))
table.insert(lines, string.format("parts in World %d (was %d)", countParts(world), worldBefore))
local good = faults == 0 and stops == 1 and landings == 1 and mapRows == 0 and not surface:FindFirstChild("DigTower")
table.insert(lines, if good then "TOWER REMOVED OK" else "TOWER REMOVAL FAULTS: see the lines above")
return table.concat(lines, "\n")
