--!strict
-- Dig for Animals: concept greybox builder, v001 (art brief, Phase 2)
-- Run in Edit mode of the separate place DigForAnimals_World (Claude runs it through the Studio MCP's
-- execute_luau). It builds only under Workspace.ReferenceWorld.Concepts.<Name> and refuses to replace a concept
-- folder it did not create (attribute CreatedBy = "Claude").
--
-- Real game scale (src/Shared/GameConfig.luau, Map): 7 layers x 64 studs = 448 studs deep, 12-stud square shafts,
-- surface at y = 500 (so the bottom sits at y = 52, above the y = -500 part floor), 6 plots. Every Part gets a
-- Kit attribute naming the kit piece it will become. Labels are BillboardGuis with AlwaysOnTop = false, because
-- Studio MCP screenshots skip AlwaysOnTop billboards.
-- Status: never run. Replaced by v002 before the place existed; kept as a record.

local B = {}

B.SURFACE = 500
B.LAYER = 64
B.LAYERS = 7
B.DEPTH = B.LAYER * B.LAYERS
B.SHAFT = 12
B.PLOT_W = 40 -- along the rim
B.PLOT_D = 36 -- from the rim back into the plateau
B.SMASH_BACK = 20 -- the Boulder Smash spot, this far behind the dig site (GameConfig.Map.smashOffset)

-- Signature layer colours (ArtConfig "Candy" look, shades[1]).
B.STRATA = {
	{ 156, 104, 60 }, -- 1 Grass Roots
	{ 242, 142, 62 }, -- 2 Clay Burrows
	{ 150, 160, 180 }, -- 3 Stone Caves
	{ 44, 130, 228 }, -- 4 Hidden Lake
	{ 152, 88, 232 }, -- 5 Crystal Caverns
	{ 56, 178, 88 }, -- 6 Dino Valley
	{ 216, 56, 42 }, -- 7 Magma Core
}
B.LAYER_IDS = { "l1", "l2", "l3", "l4", "l5", "l6", "l7" }
B.COLOURS = {
	grass = { 98, 212, 64 },
	path = { 226, 204, 150 },
	plot = { 120, 196, 86 },
	border = { 150, 104, 66 },
	dig = { 255, 214, 74 },
	shaft = { 34, 26, 44 },
	burrow = { 214, 160, 104 },
	smash = { 130, 130, 140 },
	boulder = { 96, 92, 100 },
	hub = { 236, 222, 190 },
	station = { 240, 120, 80 },
	bridge = { 176, 128, 82 },
	lava = { 255, 110, 30 },
	landmark = { 255, 196, 64 },
	spawn = { 90, 170, 255 },
	marker = { 255, 0, 255 },
}

local function rgb(c: { number }): Color3
	return Color3.fromRGB(c[1], c[2], c[3])
end

function B.part(parent: Instance, name: string, kit: string, size: Vector3, cf: CFrame, colour: { number }, material: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = cf
	p.Color = rgb(colour)
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p:SetAttribute("Kit", kit)
	p.Parent = parent
	return p
end

-- A vertical cylinder (Roblox cylinders run along X, so the part is turned 90 degrees about Z).
function B.disc(parent: Instance, name: string, kit: string, radius: number, height: number, centre: CFrame, colour: { number }, material: Enum.Material?): Part
	local p = B.part(parent, name, kit, Vector3.new(height, radius * 2, radius * 2), centre * CFrame.Angles(0, 0, math.rad(90)), colour, material)
	p.Shape = Enum.PartType.Cylinder
	return p
end

function B.label(adornee: BasePart, text: string, up: number?)
	local gui = Instance.new("BillboardGui")
	gui.Name = "Label"
	gui.Size = UDim2.fromOffset(220, 36)
	gui.StudsOffset = Vector3.new(0, up or (adornee.Size.Y / 2 + 3), 0)
	gui.MaxDistance = 700
	gui.AlwaysOnTop = false
	gui.LightInfluence = 0
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.FredokaOne
	t.TextScaled = true
	t.TextColor3 = Color3.new(1, 1, 1)
	t.TextStrokeTransparency = 0.2
	t.Text = text
	t.Parent = gui
	gui.Parent = adornee
end

-- A route point for the walking tests: invisible, no collision.
function B.marker(parent: Instance, name: string, cf: CFrame): Part
	local p = B.part(parent, name, "marker", Vector3.new(2, 2, 2), cf, B.COLOURS.marker)
	p.Transparency = 1
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	return p
end

function B.folder(parent: Instance, name: string): Folder
	local f = parent:FindFirstChild(name)
	if f and f:IsA("Folder") then
		return f
	end
	local n = Instance.new("Folder")
	n.Name = name
	n.Parent = parent
	return n
end

-- Workspace.ReferenceWorld.Concepts.<name>, new and empty. Replaces only a folder Claude made.
function B.root(name: string): Folder
	local world = B.folder(workspace, "ReferenceWorld")
	world:SetAttribute("CreatedBy", "Claude")
	local concepts = B.folder(world, "Concepts")
	local old = concepts:FindFirstChild(name)
	if old then
		assert(old:GetAttribute("CreatedBy") == "Claude", `{name} exists and was not made by Claude: refusing to replace it`)
		old:Destroy()
	end
	local f = Instance.new("Folder")
	f.Name = name
	f:SetAttribute("CreatedBy", "Claude")
	f.Parent = concepts
	return f
end

-- One straight stretch of cliff face: 7 bands, one per layer. `rim` sits on the top edge of the face, its
-- LookVector points out of the face (into the open air); the bands go back `thick` studs into the ground.
function B.strata(parent: Instance, name: string, rim: CFrame, width: number, thick: number)
	for i = 1, B.LAYERS do
		local y = -(i - 0.5) * B.LAYER
		B.part(parent, `{name}_L{i}`, `strata_{B.LAYER_IDS[i]}_wall`, Vector3.new(width, B.LAYER, thick), rim * CFrame.new(0, y, thick / 2), B.STRATA[i], Enum.Material.Slate)
	end
end

-- One plot. `rim` = the rim point above the plot's shaft, LookVector out of the face. The shaft is a dark strip
-- on the face (the open shaft), the dig site sits on the rim above it, the plot runs back into the plateau.
function B.plot(parent: Instance, index: number, rim: CFrame, shaftOffset: number?)
	local f = B.folder(parent, `Plot{index}`)
	local sx = shaftOffset or 0
	local C = B.COLOURS
	B.part(f, `Plot{index}_Pad`, "plot_pad", Vector3.new(B.PLOT_W, 0.6, B.PLOT_D), rim * CFrame.new(0, 0.3, B.PLOT_D / 2 + 1), C.plot)
	local dig = B.part(f, `Plot{index}_DigSite`, "plot_digrig", Vector3.new(B.SHAFT, 0.8, B.SHAFT), rim * CFrame.new(sx, 0.4, B.SHAFT / 2 + 1), C.dig)
	B.label(dig, `Plot {index}`, 6)
	B.part(f, `Plot{index}_Shaft`, "strata_shaft_entrance", Vector3.new(B.SHAFT, B.DEPTH, 0.6), rim * CFrame.new(sx, -B.DEPTH / 2, -0.3), C.shaft)
	B.part(f, `Plot{index}_Burrow`, "strata_burrow_cutaway", Vector3.new(22, 70, 0.6), rim * CFrame.new(sx + B.SHAFT / 2 + 15, -45, -0.4), C.burrow)
	B.part(f, `Plot{index}_SmashSpot`, "plot_smash_station", Vector3.new(8, 0.8, 8), rim * CFrame.new(sx, 0.4, B.SHAFT / 2 + 1 + B.SMASH_BACK), C.smash)
	local boulder = B.part(f, `Plot{index}_Boulder`, "plot_boulder", Vector3.new(5, 5, 5), rim * CFrame.new(sx, 3.3, B.SHAFT / 2 + 1 + B.SMASH_BACK), C.boulder, Enum.Material.Slate)
	boulder.Shape = Enum.PartType.Ball
	local sign = B.part(f, `Plot{index}_Nameplate`, "plot_nameplate", Vector3.new(4, 5, 0.6), rim * CFrame.new(-B.PLOT_W / 2 + 3, 2.5, B.PLOT_D - 2), C.border)
	sign.CanCollide = false
	-- Border: a low kerb on the three plateau sides (the rim side stays open).
	local h = 1.2
	B.part(f, `Plot{index}_Border_Back`, "plot_border", Vector3.new(B.PLOT_W, h, 1), rim * CFrame.new(0, h / 2, B.PLOT_D + 0.5), C.border)
	B.part(f, `Plot{index}_Border_L`, "plot_border", Vector3.new(1, h, B.PLOT_D), rim * CFrame.new(-B.PLOT_W / 2 - 0.5, h / 2, B.PLOT_D / 2 + 1), C.border)
	B.part(f, `Plot{index}_Border_R`, "plot_border", Vector3.new(1, h, B.PLOT_D), rim * CFrame.new(B.PLOT_W / 2 + 0.5, h / 2, B.PLOT_D / 2 + 1), C.border)
	B.marker(f, `Route_Plot{index}`, rim * CFrame.new(sx, 3, B.SHAFT / 2 + 1))
end

-- The hub's stations, placed on given CFrames (each a box with a label).
B.STATIONS = {
	{ "Hub_GearShop", "hub_gearshop", "Gear Shop" },
	{ "Hub_SnackStand", "hub_snackstand", "Snack Stand" },
	{ "Hub_RebirthShrine", "hub_rebirthshrine", "Rebirth Shrine" },
	{ "Hub_Leaderboard_1", "hub_leaderboard", "Leaderboard" },
	{ "Hub_Leaderboard_2", "hub_leaderboard", "Leaderboard" },
	{ "Hub_CodesBoard", "hub_codesboard", "Codes" },
	{ "Hub_EventSign", "hub_eventsign", "Event" },
}
function B.stations(parent: Instance, spots: { CFrame })
	for i, s in B.STATIONS do
		local cf = spots[i]
		if cf then
			local p = B.part(parent, s[1], s[2], Vector3.new(8, 8, 6), cf * CFrame.new(0, 4, 0), B.COLOURS.station)
			B.label(p, s[3])
		end
	end
end

function B.spawn(parent: Instance, cf: CFrame, enabled: boolean): SpawnLocation
	local s = Instance.new("SpawnLocation")
	s.Name = "Spawn"
	s.Anchored = true
	s.Size = Vector3.new(12, 1, 12)
	s.CFrame = cf * CFrame.new(0, 0.5, 0)
	s.Color = rgb(B.COLOURS.spawn)
	s.Neutral = true
	s.Duration = 0
	s.Enabled = enabled
	s.TopSurface = Enum.SurfaceType.Smooth
	s:SetAttribute("Kit", "hub_spawn")
	s.Parent = parent
	B.marker(parent, "Route_Spawn", cf * CFrame.new(0, 3, 0))
	return s
end

---------------------------------------------------------------------------
-- Concept A: Ant Farm Cliff (the current map, as a baseline)
---------------------------------------------------------------------------
function B.antFarm(origin: CFrame, spawnOn: boolean): Folder
	local f = B.root("A_AntFarmCliff")
	local C = B.COLOURS
	-- The face runs along x at z = 0 and looks toward -z (origin's own LookVector); the plateau is at +z.
	local ground = B.folder(f, "Ground")
	B.part(ground, "Plateau", "surface_plateau", Vector3.new(420, 4, 160), origin * CFrame.new(0, -2, 80), C.grass, Enum.Material.Grass)
	-- The side ridge out to the viewing deck (the current game reaches its deck over the left canyon wall).
	B.part(ground, "Ridge_Left", "surface_plateau", Vector3.new(40, 4, 230), origin * CFrame.new(-190, -2, -115), C.grass, Enum.Material.Grass)
	B.part(ground, "Deck", "hub_viewing_spot", Vector3.new(140, 2, 24), origin * CFrame.new(-100, -1, -200), C.bridge, Enum.Material.WoodPlanks)
	B.part(ground, "CanyonFloor", "surface_canyon_floor", Vector3.new(340, 4, 210), origin * CFrame.new(0, -B.DEPTH - 2, -105), C.path)
	local strata = B.folder(f, "Strata")
	B.strata(strata, "Face", origin, 340, 20)
	local plots = B.folder(f, "Plots")
	for i = 1, 6 do
		B.plot(plots, i, origin * CFrame.new(-100 + (i - 1) * 40, 0, 0))
	end
	local hub = B.folder(f, "Hub")
	local centre = origin * CFrame.new(0, 0, 90)
	B.disc(hub, "Hub_Plaza", "hub_plaza", 34, 0.6, centre * CFrame.new(0, 0.3, 0), C.hub)
	local spots = {}
	for i = 1, #B.STATIONS do
		local a = math.rad(-150 + (i - 1) * 50)
		table.insert(spots, centre * CFrame.new(math.sin(a) * 30, 0, math.cos(a) * 30))
	end
	B.stations(hub, spots)
	B.spawn(hub, centre, spawnOn)
	B.marker(hub, "Route_Hub", centre * CFrame.new(0, 3, 0))
	B.marker(f, "Route_ViewingSpot", origin * CFrame.new(-100, 3, -200))
	return f
end

---------------------------------------------------------------------------
-- Concept B: Twin Canyon (two faces across a canyon, the hub on a bridge)
---------------------------------------------------------------------------
B.CANYON_W = 100 -- rim to rim
B.CANYON_L = 260
function B.twinCanyon(origin: CFrame, spawnOn: boolean): Folder
	local f = B.root("B_TwinCanyon")
	local C = B.COLOURS
	local half = B.CANYON_W / 2
	local ground = B.folder(f, "Ground")
	B.part(ground, "Plateau_North", "surface_plateau", Vector3.new(B.CANYON_L, 4, 120), origin * CFrame.new(0, -2, half + 60), C.grass, Enum.Material.Grass)
	B.part(ground, "Plateau_South", "surface_plateau", Vector3.new(B.CANYON_L, 4, 120), origin * CFrame.new(0, -2, -half - 60), C.grass, Enum.Material.Grass)
	B.part(ground, "LavaRiver", "fluid_lava", Vector3.new(B.CANYON_L, 4, B.CANYON_W), origin * CFrame.new(0, -B.DEPTH - 2, 0), C.lava, Enum.Material.Neon)
	local strata = B.folder(f, "Strata")
	B.strata(strata, "Wall_North", origin * CFrame.new(0, 0, half), B.CANYON_L, 20) -- faces -Z (into the canyon)
	B.strata(strata, "Wall_South", origin * CFrame.new(0, 0, -half) * CFrame.Angles(0, math.rad(180), 0), B.CANYON_L, 20)
	-- CFrame.Angles(0, 90 deg, 0) turns the default -z look to -x: the east end wall looks back into the canyon.
	B.strata(strata, "Wall_EndEast", origin * CFrame.new(B.CANYON_L / 2, 0, 0) * CFrame.Angles(0, math.rad(90), 0), B.CANYON_W, 20)
	B.strata(strata, "Wall_EndWest", origin * CFrame.new(-B.CANYON_L / 2, 0, 0) * CFrame.Angles(0, math.rad(-90), 0), B.CANYON_W, 20)
	B.part(ground, "Plateau_East", "surface_plateau", Vector3.new(60, 4, B.CANYON_W + 240), origin * CFrame.new(B.CANYON_L / 2 + 30, -2, 0), C.grass, Enum.Material.Grass)
	B.part(ground, "Plateau_West", "surface_plateau", Vector3.new(60, 4, B.CANYON_W + 240), origin * CFrame.new(-B.CANYON_L / 2 - 30, -2, 0), C.grass, Enum.Material.Grass)
	local plots = B.folder(f, "Plots")
	local xs = { -50, 0, 50 }
	for k, x in xs do
		-- The middle plots' shafts move sideways, out from under the hub bridge.
		local offset = if x == 0 then 26 else 0
		B.plot(plots, k, origin * CFrame.new(x, 0, half), offset)
		B.plot(plots, k + 3, origin * CFrame.new(-x, 0, -half) * CFrame.Angles(0, math.rad(180), 0), offset)
	end
	local hub = B.folder(f, "Hub")
	local bridgeW = 40
	B.part(hub, "Hub_Bridge", "hub_bridge", Vector3.new(bridgeW, 4, B.CANYON_W + 4), origin * CFrame.new(0, -2, 0), C.bridge, Enum.Material.WoodPlanks)
	local spots = {}
	for i = 1, #B.STATIONS do
		local side = if i % 2 == 1 then -1 else 1
		local z = -36 + (i - 1) * 12
		table.insert(spots, origin * CFrame.new(side * 13, 0, z) * CFrame.Angles(0, math.rad(side * -90), 0))
	end
	B.stations(hub, spots)
	B.spawn(hub, origin * CFrame.new(0, 0, 0), spawnOn)
	B.marker(hub, "Route_Hub", origin * CFrame.new(0, 3, 0))
	return f
end

---------------------------------------------------------------------------
-- Concept C: Sinkhole Ring (a round pit, plots around the rim, the hub on a central disc with spokes)
---------------------------------------------------------------------------
B.PIT_R = 70
B.PIT_SEGMENTS = 24
B.HUB_R = 26
function B.sinkhole(origin: CFrame, spawnOn: boolean): Folder
	local f = B.root("C_SinkholeRing")
	local C = B.COLOURS
	local R, N = B.PIT_R, B.PIT_SEGMENTS
	local ground = B.folder(f, "Ground")
	local outer = 112
	-- Square plateau with a square hole of half-width `outer`; rim caps fill the ring from the pit edge to it.
	local field = 360
	local side = (field - 2 * outer) / 2
	B.part(ground, "Plateau_N", "surface_plateau", Vector3.new(field, 4, side), origin * CFrame.new(0, -2, outer + side / 2), C.grass, Enum.Material.Grass)
	B.part(ground, "Plateau_S", "surface_plateau", Vector3.new(field, 4, side), origin * CFrame.new(0, -2, -outer - side / 2), C.grass, Enum.Material.Grass)
	B.part(ground, "Plateau_E", "surface_plateau", Vector3.new(side, 4, 2 * outer), origin * CFrame.new(outer + side / 2, -2, 0), C.grass, Enum.Material.Grass)
	B.part(ground, "Plateau_W", "surface_plateau", Vector3.new(side, 4, 2 * outer), origin * CFrame.new(-outer - side / 2, -2, 0), C.grass, Enum.Material.Grass)
	local strata = B.folder(f, "Strata")
	local segW = 2 * R * math.tan(math.pi / N) + 0.6
	for s = 0, N - 1 do
		local a = (s + 0.5) * 2 * math.pi / N
		local rimPos = origin * CFrame.new(math.sin(a) * R, 0, math.cos(a) * R)
		local rim = CFrame.lookAt(rimPos.Position, origin.Position + Vector3.new(0, 0, 0)) -- LookVector into the pit
		B.strata(strata, `Wall_{s + 1}`, CFrame.new(rimPos.Position) * rim.Rotation, segW, 20)
		-- Rim cap: ground from the pit edge out to the square hole (overlapping boxes, greybox only).
		local capLen = outer * 1.42 - R
		B.part(ground, `RimCap_{s + 1}`, "surface_rim", Vector3.new(2 * (R + capLen) * math.tan(math.pi / N) + 1, 4, capLen), CFrame.new(rimPos.Position) * rim.Rotation * CFrame.new(0, -2, capLen / 2), C.grass, Enum.Material.Grass)
	end
	B.disc(ground, "LavaPool", "fluid_lava", R, 4, origin * CFrame.new(0, -B.DEPTH - 2, 0), C.lava, Enum.Material.Neon)
	local plots = B.folder(f, "Plots")
	for k = 0, 5 do
		local a = math.rad(k * 60)
		local pos = (origin * CFrame.new(math.sin(a) * R, 0, math.cos(a) * R)).Position
		local rim = CFrame.lookAt(pos, Vector3.new(origin.Position.X, pos.Y, origin.Position.Z))
		B.plot(plots, k + 1, rim)
	end
	local hub = B.folder(f, "Hub")
	B.disc(hub, "Hub_Disc", "hub_plaza", B.HUB_R, 6, origin * CFrame.new(0, -3, 0), C.hub)
	local column = B.disc(hub, "Landmark_DrillColumn", "landmark_drill", 6, B.DEPTH, origin * CFrame.new(0, -B.DEPTH / 2 - 3, 0), C.landmark, Enum.Material.Metal)
	column.CanCollide = true
	B.label(column, "Drill landmark", B.DEPTH / 2 + 30)
	for k = 0, 5 do
		local a = math.rad(k * 60 + 30) -- spokes run between plots, so they never sit over a shaft
		local mid = (B.HUB_R + R) / 2
		local len = R - B.HUB_R + 6
		B.part(hub, `Hub_Spoke_{k + 1}`, "hub_bridge", Vector3.new(12, 4, len), origin * CFrame.Angles(0, a, 0) * CFrame.new(0, -2, mid), C.bridge, Enum.Material.WoodPlanks)
	end
	local spots = {}
	for i = 1, #B.STATIONS do
		local a = math.rad((i - 1) * (360 / #B.STATIONS) + 15)
		table.insert(spots, origin * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, B.HUB_R - 6) * CFrame.Angles(0, math.rad(180), 0))
	end
	B.stations(hub, spots)
	B.spawn(hub, origin * CFrame.new(0, 0, -10), spawnOn)
	B.marker(hub, "Route_Hub", origin * CFrame.new(0, 3, 0))
	return f
end

return B
