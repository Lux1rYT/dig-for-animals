--!strict
-- Dig for Animals: concept greybox builder, v004 (art brief, Phase 2)
-- v004 (2026-11-27): plot borders are 0.8 studs high (a character steps over up to 1 stud). At 1.2 studs they
-- fenced each plot off from the hub side in concepts A and E, and the timed walk got stuck.
-- v003 (2026-11-27): the hub floors that are meant to be glass really are see-through now (v002 had a solid slab
-- under them, so nothing below could be seen), and the viewing spots of D and E are glass overlooks that reach out
-- past the edge. Measured in Studio with v002: the ground you stand on hides everything below the first layer
-- unless you are at the very edge or on glass.
-- Lives in the separate place DigForAnimals_World as Workspace.ReferenceWorld._Tools.GreyboxBuilder (a ModuleScript
-- that nothing runs by itself). Claude calls it in Edit mode through the Studio MCP:
--   local B = require(workspace.ReferenceWorld._Tools.GreyboxBuilder:Clone())   -- a clone, so edits are not cached
--   B.build("C_HexWell")
-- It builds only under Workspace.ReferenceWorld.Concepts.<Name> and replaces only folders it made itself
-- (attribute CreatedBy = "Claude").
--
-- Real game scale (src/Shared/GameConfig.luau, Map): 7 layers x 64 studs = 448 studs deep, 12-stud square shafts
-- set 1 stud behind the face, surface at y = 500, 6 plots. Each concept stands at its own origin, far from the
-- others. Every Part has a Kit attribute naming the kit piece it will become. Labels are BillboardGuis with
-- AlwaysOnTop off, because Studio MCP screenshots skip AlwaysOnTop billboards.
--
-- A "rim" CFrame sits on the top edge of a cliff face, above the middle of a plot's shaft. Its LookVector points
-- out of the face into the open air; local +Z runs back into the ground; local +X is to the right of that look.
-- Status: run in Studio 2026-11-27. v003: all five built, views measured, walks timed in B and C. v004: all five
-- rebuilt, walks timed in A, D and E. (The copy inside the place still carries the older status comment.)

local B = {}

B.SURFACE = 500
B.LAYER = 64
B.LAYERS = 7
B.DEPTH = B.LAYER * B.LAYERS
B.SHAFT = 12
B.SHAFT_BACK = 7 -- the shaft's centre line, this far behind the face (1 + shaft / 2, as in the game)
B.PLOT_W = 40
B.PLOT_D = 36
B.SMASH_BACK = 20 -- GameConfig.Map.smashOffset
B.LANDING = 16 -- a bridge meets the rim this far to the left of the dig site, clear of the shaft and the burrow

B.ORIGINS = {
	A_AntFarmCliff = Vector3.new(0, B.SURFACE, 0),
	B_TwinCanyon = Vector3.new(3000, B.SURFACE, 0),
	C_HexWell = Vector3.new(6000, B.SURFACE, 0),
	D_Amphitheatre = Vector3.new(9000, B.SURFACE, 0),
	E_FacingGallery = Vector3.new(12000, B.SURFACE, 0),
}

-- Signature layer colours (ArtConfig "Candy" look, first shade of each layer).
B.STRATA = {
	{ 156, 104, 60 }, -- 1 Grass Roots
	{ 242, 142, 62 }, -- 2 Clay Burrows
	{ 150, 160, 180 }, -- 3 Stone Caves
	{ 44, 130, 228 }, -- 4 Hidden Lake
	{ 152, 88, 232 }, -- 5 Crystal Caverns
	{ 56, 178, 88 }, -- 6 Dino Valley
	{ 216, 56, 42 }, -- 7 Magma Core
}
B.LAYER_NAMES = { "Grass Roots", "Clay Burrows", "Stone Caves", "Hidden Lake", "Crystal Caverns", "Dino Valley", "Magma Core" }
B.PLAYER = { { 255, 80, 80 }, { 255, 170, 40 }, { 250, 230, 60 }, { 80, 210, 110 }, { 70, 160, 255 }, { 200, 110, 255 } }
B.DEMO_DEPTH = { 40, 110, 180, 250, 330, 420 } -- a stand-in diver per plot, to judge how well progress reads
B.COLOURS = {
	grass = { 98, 212, 64 },
	path = { 226, 204, 150 },
	plot = { 120, 196, 86 },
	wood = { 150, 104, 66 },
	dig = { 255, 214, 74 },
	shaft = { 34, 26, 44 },
	burrow = { 214, 160, 104 },
	smash = { 130, 130, 140 },
	boulder = { 96, 92, 100 },
	hub = { 236, 222, 190 },
	glass = { 170, 220, 255 },
	station = { 240, 120, 80 },
	bridge = { 176, 128, 82 },
	lava = { 255, 110, 30 },
	landmark = { 255, 196, 64 },
	rock = { 120, 110, 110 },
	spawn = { 90, 170, 255 },
	marker = { 255, 0, 255 },
}

local function rgb(c: { number }): Color3
	return Color3.fromRGB(c[1], c[2], c[3])
end

---------------------------------------------------------------------------
-- Small builders
---------------------------------------------------------------------------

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

-- A vertical cylinder (Roblox cylinders run along X, so it is turned 90 degrees about Z).
function B.disc(parent: Instance, name: string, kit: string, radius: number, height: number, centre: CFrame, colour: { number }, material: Enum.Material?): Part
	local p = B.part(parent, name, kit, Vector3.new(height, radius * 2, radius * 2), centre * CFrame.Angles(0, 0, math.rad(90)), colour, material)
	p.Shape = Enum.PartType.Cylinder
	return p
end

-- A flat deck from a to b (both at deck-top height).
function B.span(parent: Instance, name: string, kit: string, a: Vector3, b: Vector3, width: number, thick: number, colour: { number }, material: Enum.Material?): Part
	local mid = (a + b) / 2 - Vector3.new(0, thick / 2, 0)
	local flat = Vector3.new(b.X, mid.Y, b.Z)
	return B.part(parent, name, kit, Vector3.new(width, thick, (b - a).Magnitude + 2), CFrame.lookAt(mid, flat), colour, material)
end

-- A glass floor: you can stand on it and see through it. Rays (the visibility measurement) pass through it.
function B.glass(parent: Instance, name: string, kit: string, size: Vector3, cf: CFrame): Part
	local p = B.part(parent, name, kit, size, cf, B.COLOURS.glass, Enum.Material.Glass)
	p.Transparency = 0.65
	p.CanQuery = false
	p.CastShadow = false
	return p
end

-- A flat ring made of `n` blocks (the solid edge round a glass floor).
function B.ring(parent: Instance, name: string, kit: string, centre: CFrame, inner: number, outer: number, n: number, thick: number, colour: { number })
	local mid = (inner + outer) / 2
	local width = 2 * outer * math.tan(math.pi / n) + 0.4
	for k = 1, n do
		local a = (k - 0.5) * 2 * math.pi / n
		B.part(parent, name, kit, Vector3.new(width, thick, outer - inner), centre * CFrame.Angles(0, a, 0) * CFrame.new(0, -thick / 2, mid), colour)
	end
end

function B.label(adornee: BasePart, text: string, up: number?, size: number?)
	local gui = Instance.new("BillboardGui")
	gui.Name = "Label"
	gui.Size = UDim2.fromOffset(size or 200, 34)
	gui.StudsOffsetWorldSpace = Vector3.new(0, up or (adornee.Size.Y / 2 + 3), 0)
	gui.MaxDistance = 900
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

-- A named point for walks and views: invisible, no collision, never hit by rays.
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

function B.rimAt(pos: Vector3, toward: Vector3): CFrame
	return CFrame.lookAt(pos, Vector3.new(toward.X, pos.Y, toward.Z))
end

---------------------------------------------------------------------------
-- Shared pieces
---------------------------------------------------------------------------

-- One straight stretch of cliff face: 7 bands, one per layer, `thick` studs back into the ground.
function B.strata(parent: Instance, name: string, rim: CFrame, width: number, thick: number)
	for i = 1, B.LAYERS do
		local y = -(i - 0.5) * B.LAYER
		B.part(parent, `{name}_L{i}`, `strata_l{i}_wall`, Vector3.new(width, B.LAYER, thick), rim * CFrame.new(0, y, thick / 2), B.STRATA[i], Enum.Material.Slate)
	end
end

-- One plot on a rim. The shaft is a dark strip on the face; a bright block on it stands in for a diver.
function B.plot(parent: Instance, index: number, rim: CFrame)
	local f = B.folder(parent, `Plot{index}`)
	local C = B.COLOURS
	local back = B.SHAFT_BACK
	B.part(f, `Plot{index}_Pad`, "plot_pad", Vector3.new(B.PLOT_W, 0.6, B.PLOT_D), rim * CFrame.new(0, 0.3, B.PLOT_D / 2 + 1), C.plot)
	local dig = B.part(f, `Plot{index}_DigSite`, "plot_digsite", Vector3.new(B.SHAFT, 0.8, B.SHAFT), rim * CFrame.new(0, 0.4, back), C.dig)
	dig.CanCollide = true
	-- The dig rig: two posts and a crossbar, so a plot has a shape against the sky.
	B.part(f, `Plot{index}_DigRig_PostL`, "plot_digrig", Vector3.new(1.2, 11, 1.2), rim * CFrame.new(-7.5, 5.5, back), C.wood, Enum.Material.Wood)
	B.part(f, `Plot{index}_DigRig_PostR`, "plot_digrig", Vector3.new(1.2, 11, 1.2), rim * CFrame.new(7.5, 5.5, back), C.wood, Enum.Material.Wood)
	local bar = B.part(f, `Plot{index}_DigRig_Bar`, "plot_digrig", Vector3.new(17, 1.2, 1.2), rim * CFrame.new(0, 11.4, back), B.PLAYER[index], Enum.Material.Wood)
	B.label(bar, `Plot {index}`, 3)
	B.part(f, `Plot{index}_Shaft`, "strata_shaft_entrance", Vector3.new(B.SHAFT, B.DEPTH, 0.6), rim * CFrame.new(0, -B.DEPTH / 2, -0.3), C.shaft)
	local diver = B.part(f, `Plot{index}_Diver`, "marker_diver", Vector3.new(B.SHAFT, 6, 1), rim * CFrame.new(0, -B.DEMO_DEPTH[index], -0.6), B.PLAYER[index], Enum.Material.Neon)
	diver.CanCollide = false
	B.part(f, `Plot{index}_Burrow`, "strata_burrow_cutaway", Vector3.new(24, 70, 0.6), rim * CFrame.new(B.SHAFT / 2 + 15, -45, -0.4), C.burrow)
	B.part(f, `Plot{index}_SmashSpot`, "plot_smash_station", Vector3.new(8, 0.8, 8), rim * CFrame.new(0, 0.4, back + B.SMASH_BACK), C.smash)
	local boulder = B.part(f, `Plot{index}_Boulder`, "plot_boulder", Vector3.new(5, 5, 5), rim * CFrame.new(0, 3.3, back + B.SMASH_BACK), C.boulder, Enum.Material.Slate)
	boulder.Shape = Enum.PartType.Ball
	local sign = B.part(f, `Plot{index}_Nameplate`, "plot_nameplate", Vector3.new(6, 9, 1), rim * CFrame.new(B.PLOT_W / 2 - 4, 4.5, B.PLOT_D - 1), B.PLAYER[index])
	sign.CanCollide = false
	local h = 0.8 -- low enough to step over (Roblox auto-climbs 1 stud)
	B.part(f, `Plot{index}_Border_Back`, "plot_border", Vector3.new(B.PLOT_W, h, 1), rim * CFrame.new(0, h / 2, B.PLOT_D + 0.5), C.wood)
	B.part(f, `Plot{index}_Border_L`, "plot_border", Vector3.new(1, h, B.PLOT_D - 8), rim * CFrame.new(-B.PLOT_W / 2 - 0.5, h / 2, B.PLOT_D / 2 + 5), C.wood)
	B.part(f, `Plot{index}_Border_R`, "plot_border", Vector3.new(1, h, B.PLOT_D - 8), rim * CFrame.new(B.PLOT_W / 2 + 0.5, h / 2, B.PLOT_D / 2 + 5), C.wood)
	B.marker(f, `Route_Plot{index}`, rim * CFrame.new(0, 3, back))
	B.marker(f, `Route_Landing{index}`, rim * CFrame.new(-B.LANDING, 3, 3))
	B.marker(f, `Route_PlotSpawn{index}`, rim * CFrame.new(0, 3, back + 10))
end

B.STATIONS = {
	{ "Hub_GearShop", "hub_gearshop", "Gear Shop" },
	{ "Hub_SnackStand", "hub_snackstand", "Snack Stand" },
	{ "Hub_RebirthShrine", "hub_rebirthshrine", "Rebirth Shrine" },
	{ "Hub_Leaderboard", "hub_leaderboard", "Leaderboards" },
	{ "Hub_CodesBoard", "hub_codesboard", "Codes" },
	{ "Hub_EventSign", "hub_eventsign", "Event" },
}
function B.stations(parent: Instance, spots: { CFrame })
	for i, s in B.STATIONS do
		local cf = spots[i]
		if cf then
			local p = B.part(parent, s[1], s[2], Vector3.new(8, 8, 5), cf * CFrame.new(0, 4, 0), B.COLOURS.station)
			B.label(p, s[3])
		end
	end
end

function B.spawn(parent: Instance, cf: CFrame): SpawnLocation
	local s = Instance.new("SpawnLocation")
	s.Name = "Spawn"
	s.Anchored = true
	s.Size = Vector3.new(8, 1, 8)
	s.CFrame = cf * CFrame.new(0, 0.5, 0)
	s.Color = rgb(B.COLOURS.spawn)
	s.Neutral = true
	s.Duration = 0
	s.Enabled = false -- B.activate switches one concept's spawn on
	s.TopSurface = Enum.SurfaceType.Smooth
	s:SetAttribute("Kit", "plot_spawn")
	s.Parent = parent
	return s
end

-- The "mirror mountain": the seven layers again, as seven tiers going UP in the same colours, with a flag per
-- player on the tier of their deepest open layer. `base` is the front-bottom centre at rim height; its LookVector
-- points at the viewer. Depth cannot be seen from a cliff top; height can be seen from anywhere.
function B.mountain(parent: Instance, base: CFrame, width: number, depth: number)
	local f = B.folder(parent, "Landmark_MirrorMountain")
	local tierH, setBack, shrink = 30, 22, 14
	for i = 1, B.LAYERS do
		local d = depth - (i - 1) * setBack
		local w = width - (i - 1) * 2 * shrink
		local tier = B.part(f, `Mountain_Tier{i}`, `landmark_mountain_l{i}`, Vector3.new(w, tierH, d), base * CFrame.new(0, (i - 0.5) * tierH, (i - 1) * setBack + d / 2), B.STRATA[i], if i == B.LAYERS then Enum.Material.Neon else Enum.Material.Slate)
		if i == B.LAYERS then
			B.label(tier, "Mirror mountain: Magma Core on top", tierH / 2 + 26, 320)
			B.part(f, "Mountain_Plume", "landmark_mountain_plume", Vector3.new(10, 50, 10), base * CFrame.new(0, i * tierH + 25, (i - 1) * setBack + d / 2), B.COLOURS.lava, Enum.Material.Neon)
		end
	end
	-- A demo flag per player, on the tier of the layer their stand-in diver is in.
	for p = 1, 6 do
		local tierIndex = math.clamp(math.ceil(B.DEMO_DEPTH[p] / B.LAYER), 1, B.LAYERS)
		local at = base * CFrame.new((p - 3.5) * 11, (tierIndex - 1) * tierH, (tierIndex - 1) * setBack - 3)
		if tierIndex > 1 then
			at = base * CFrame.new((p - 3.5) * 11, (tierIndex - 1) * tierH, (tierIndex - 2) * setBack + setBack / 2)
		end
		B.part(f, `Mountain_FlagPole{p}`, "landmark_mountain_flag", Vector3.new(1, 16, 1), at * CFrame.new(0, 8, 0), B.COLOURS.wood)
		B.part(f, `Mountain_Flag{p}`, "landmark_mountain_flag", Vector3.new(7, 5, 0.4), at * CFrame.new(4, 13, 0), B.PLAYER[p], Enum.Material.Neon)
	end
end

---------------------------------------------------------------------------
-- A. Ant Farm Cliff: the map the game has today (baseline)
---------------------------------------------------------------------------
function B.antFarm(): Folder
	local f = B.root("A_AntFarmCliff")
	local origin = CFrame.new(B.ORIGINS.A_AntFarmCliff)
	local C = B.COLOURS
	-- The face runs along x at z = 0 and looks toward -z; the plateau is at +z.
	local ground = B.folder(f, "Ground")
	B.part(ground, "Plateau", "surface_plateau", Vector3.new(420, 4, 160), origin * CFrame.new(0, -2, 80), C.grass, Enum.Material.Grass)
	B.part(ground, "Ridge_Left", "surface_plateau", Vector3.new(40, 4, 230), origin * CFrame.new(-190, -2, -115), C.grass, Enum.Material.Grass)
	B.part(ground, "Deck", "hub_viewing_spot", Vector3.new(140, 2, 24), origin * CFrame.new(-100, -1, -200), C.bridge, Enum.Material.WoodPlanks)
	B.part(ground, "CanyonFloor", "surface_canyon_floor", Vector3.new(420, 4, 260), origin * CFrame.new(0, -B.DEPTH - 2, -130), C.path)
	B.strata(B.folder(f, "Strata"), "Face", origin, 340, 20)
	local plots = B.folder(f, "Plots")
	for i = 1, 6 do
		B.plot(plots, i, origin * CFrame.new(-100 + (i - 1) * 40, 0, 0))
	end
	local hub = B.folder(f, "Hub")
	local centre = origin * CFrame.new(0, 0, 80)
	B.disc(hub, "Hub_Plaza", "hub_plaza", 34, 0.6, centre * CFrame.new(0, 0.3, 0), C.hub)
	local spots = {}
	for i = 1, #B.STATIONS do
		local a = math.rad(100 + (i - 1) * 32)
		table.insert(spots, centre * CFrame.new(math.sin(a) * 30, 0, -math.cos(a) * 30 + 8))
	end
	B.stations(hub, spots)
	B.spawn(hub, origin * CFrame.new(-20, 0, B.SHAFT_BACK + 10))
	B.marker(f, "Route_Hub", centre * CFrame.new(0, 3, 0))
	B.marker(f, "Route_Viewing", origin * CFrame.new(-100, 3, -200))
	B.marker(f, "Route_RidgeA", origin * CFrame.new(-190, 3, 40))
	B.marker(f, "Route_RidgeB", origin * CFrame.new(-190, 3, -200))
	return f
end

---------------------------------------------------------------------------
-- E. Facing Gallery: today's row of six, plus a wall, a terrace and the mirror mountain across a narrow canyon
---------------------------------------------------------------------------
B.GALLERY_W = 100
function B.facingGallery(): Folder
	local f = B.root("E_FacingGallery")
	local origin = CFrame.new(B.ORIGINS.E_FacingGallery)
	local C = B.COLOURS
	local W = B.GALLERY_W
	local ground = B.folder(f, "Ground")
	B.part(ground, "Plateau", "surface_plateau", Vector3.new(420, 4, 160), origin * CFrame.new(0, -2, 80), C.grass, Enum.Material.Grass)
	B.part(ground, "LavaRiver", "fluid_lava", Vector3.new(420, 4, W), origin * CFrame.new(0, -B.DEPTH - 2, -W / 2), C.lava, Enum.Material.Neon)
	B.part(ground, "Gallery_Terrace", "hub_viewing_spot", Vector3.new(340, 4, 60), origin * CFrame.new(0, -2, -W - 30), C.hub)
	local strata = B.folder(f, "Strata")
	B.strata(strata, "Face", origin, 340, 20)
	B.strata(strata, "GalleryWall", origin * CFrame.new(0, 0, -W) * CFrame.Angles(0, math.rad(180), 0), 340, 20)
	local plots = B.folder(f, "Plots")
	for i = 1, 6 do
		B.plot(plots, i, origin * CFrame.new(-100 + (i - 1) * 40, 0, 0))
	end
	local hub = B.folder(f, "Hub")
	local centre = origin * CFrame.new(0, 0, 80)
	B.disc(hub, "Hub_Plaza", "hub_plaza", 30, 0.6, centre * CFrame.new(0, 0.3, 0), C.hub)
	-- Spend stations stay by the plots; boards move to the gallery (beside the viewing spot, off the spawn line).
	local o = origin
	B.stations(hub, {
		centre * CFrame.new(-22, 0, 14),
		centre * CFrame.new(22, 0, 14),
		centre * CFrame.new(0, 0, 26),
		o * CFrame.new(-60, 0, -W - 44) * CFrame.Angles(0, math.rad(180), 0),
		o * CFrame.new(60, 0, -W - 44) * CFrame.Angles(0, math.rad(180), 0),
		o * CFrame.new(110, 0, -W - 44) * CFrame.Angles(0, math.rad(180), 0),
	})
	for k, x in { -80, 0, 80 } do
		B.span(hub, `Hub_Bridge_{k}`, "hub_bridge", (o * CFrame.new(x, 0, 2)).Position, (o * CFrame.new(x, 0, -W - 2)).Position, 12, 3, C.bridge, Enum.Material.WoodPlanks)
		B.marker(f, `Route_BridgeNear{k}`, o * CFrame.new(x, 3, 4))
		B.marker(f, `Route_BridgeFar{k}`, o * CFrame.new(x, 3, -W - 4))
	end
	B.mountain(f, o * CFrame.new(0, 0, -W - 60) * CFrame.Angles(0, math.rad(180), 0), 260, 220)
	-- The viewing spot: a glass overlook reaching 20 studs out over the canyon from the gallery's edge.
	B.glass(hub, "Hub_Overlook", "hub_viewing_spot", Vector3.new(60, 3, 24), o * CFrame.new(0, -1.5, -W + 10))
	B.spawn(hub, origin * CFrame.new(-20, 0, B.SHAFT_BACK + 10))
	B.marker(f, "Route_Hub", centre * CFrame.new(0, 3, 0))
	B.marker(f, "Route_Viewing", o * CFrame.new(0, 3, -W + 12))
	return f
end

---------------------------------------------------------------------------
-- B. Twin Canyon: two faces across a canyon, three plots a rim, the hub on a platform held by six bridges
---------------------------------------------------------------------------
B.CANYON_W = 140
B.CANYON_L = 240
B.CANYON_PITCH = 60
function B.twinCanyon(): Folder
	local f = B.root("B_TwinCanyon")
	local origin = CFrame.new(B.ORIGINS.B_TwinCanyon)
	local C = B.COLOURS
	local half, L = B.CANYON_W / 2, B.CANYON_L
	local ground = B.folder(f, "Ground")
	B.part(ground, "Plateau_North", "surface_plateau", Vector3.new(L + 160, 4, 120), origin * CFrame.new(40, -2, half + 60), C.grass, Enum.Material.Grass)
	B.part(ground, "Plateau_South", "surface_plateau", Vector3.new(L + 160, 4, 120), origin * CFrame.new(40, -2, -half - 60), C.grass, Enum.Material.Grass)
	B.part(ground, "LavaRiver", "fluid_lava", Vector3.new(L + 400, 4, B.CANYON_W), origin * CFrame.new(-200, -B.DEPTH - 2, 0), C.lava, Enum.Material.Neon)
	local strata = B.folder(f, "Strata")
	B.strata(strata, "Wall_North", origin * CFrame.new(0, 0, half), L, 20) -- looks toward -z, into the canyon
	B.strata(strata, "Wall_South", origin * CFrame.new(0, 0, -half) * CFrame.Angles(0, math.rad(180), 0), L, 20)
	-- The east end is closed (CFrame.Angles(0, 90 deg, 0) turns the -z look to -x); the west end is open to the view.
	B.strata(strata, "Wall_EndEast", origin * CFrame.new(L / 2, 0, 0) * CFrame.Angles(0, math.rad(90), 0), B.CANYON_W, 20)
	local plots = B.folder(f, "Plots")
	local rims: { CFrame } = {}
	for k = 1, 3 do
		local x = (k - 2) * B.CANYON_PITCH
		rims[k] = origin * CFrame.new(x, 0, half)
		rims[k + 3] = origin * CFrame.new(-x, 0, -half) * CFrame.Angles(0, math.rad(180), 0)
	end
	for i, rim in rims do
		B.plot(plots, i, rim)
	end
	local hub = B.folder(f, "Hub")
	-- A glass floor 44 x 44 with a solid 6-stud frame round it: 56 x 56 in all.
	B.glass(hub, "Hub_GlassFloor", "hub_glassfloor", Vector3.new(44, 3, 44), origin * CFrame.new(0, -1.5, 0))
	for _, s in { -1, 1 } do
		B.part(hub, "Hub_Frame", "hub_plaza", Vector3.new(56, 4, 6), origin * CFrame.new(0, -2, s * 25), C.hub)
		B.part(hub, "Hub_Frame", "hub_plaza", Vector3.new(6, 4, 44), origin * CFrame.new(s * 25, -2, 0), C.hub)
	end
	for i, rim in rims do
		local landing = (rim * CFrame.new(-B.LANDING, 0, 2)).Position
		local from = origin.Position + (Vector3.new(landing.X, origin.Position.Y, landing.Z) - origin.Position).Unit * 26
		B.span(hub, `Hub_Bridge_{i}`, "hub_bridge", from, landing, 10, 3, C.bridge, Enum.Material.WoodPlanks)
	end
	B.stations(hub, {
		origin * CFrame.new(-24, 0, -8) * CFrame.Angles(0, math.rad(90), 0),
		origin * CFrame.new(-24, 0, 8) * CFrame.Angles(0, math.rad(90), 0),
		origin * CFrame.new(24, 0, 0) * CFrame.Angles(0, math.rad(-90), 0),
		origin * CFrame.new(L / 2 + 16, 0, half + 30),
		origin * CFrame.new(L / 2 + 16, 0, -half - 30),
		origin * CFrame.new(-L / 2 - 16, 0, half + 30),
	})
	B.mountain(f, CFrame.lookAt((origin * CFrame.new(L / 2 + 24, 0, 0)).Position, (origin * CFrame.new(0, 0, 0)).Position), 220, 220)
	B.spawn(hub, rims[2] * CFrame.new(0, 0, B.SHAFT_BACK + 10))
	B.marker(f, "Route_Hub", origin * CFrame.new(0, 3, 0))
	B.marker(f, "Route_Viewing", origin * CFrame.new(-L / 2 - 30, 3, half + 8))
	return f
end

---------------------------------------------------------------------------
-- C. Hex Well: a six-sided pit, one face a plot, a glass hub in the middle held by six bridges
---------------------------------------------------------------------------
B.HEX_R = 96 -- corner radius; each face is this wide
function B.hexWell(): Folder
	local f = B.root("C_HexWell")
	local origin = CFrame.new(B.ORIGINS.C_HexWell)
	local centre = origin.Position
	local C = B.COLOURS
	local R = B.HEX_R
	local ap = R * math.cos(math.pi / 6)
	local ground = B.folder(f, "Ground")
	local strata = B.folder(f, "Strata")
	local plots = B.folder(f, "Plots")
	local rims: { CFrame } = {}
	for k = 1, 6 do
		local a = math.rad((k - 1) * 60)
		local pos = centre + Vector3.new(math.sin(a) * ap, 0, math.cos(a) * ap)
		local rim = B.rimAt(pos, centre)
		rims[k] = rim
		B.strata(strata, `Face_{k}`, rim, R + 0.5, 20)
		-- The ground behind a face: a slab on the far side of the face's line never reaches into the pit.
		B.part(ground, `Rim_{k}`, "surface_plateau", Vector3.new(2 * (ap + 120) * math.tan(math.pi / 6) + 2, 4, 120), rim * CFrame.new(0, -2, 60), C.grass, Enum.Material.Grass)
		B.plot(plots, k, rim)
	end
	B.disc(ground, "LavaPool", "fluid_lava", R + 10, 4, origin * CFrame.new(0, -B.DEPTH - 2, 0), C.lava, Enum.Material.Neon)
	local hub = B.folder(f, "Hub")
	local hubR = 30
	-- A round glass floor (radius 24) inside a solid ring 6 studs wide.
	local glass = B.disc(hub, "Hub_GlassFloor", "hub_glassfloor", hubR - 6, 3, origin * CFrame.new(0, -1.5, 0), C.glass, Enum.Material.Glass)
	glass.Transparency = 0.65
	glass.CanQuery = false
	glass.CastShadow = false
	B.ring(hub, "Hub_Ring", "hub_plaza", origin, hubR - 6, hubR, 18, 4, C.hub)
	for k, rim in rims do
		local landing = (rim * CFrame.new(-B.LANDING, 0, 2)).Position
		local from = centre + (Vector3.new(landing.X, centre.Y, landing.Z) - centre).Unit * (hubR - 4)
		B.span(hub, `Hub_Bridge_{k}`, "hub_bridge", from, landing, 10, 3, C.bridge, Enum.Material.WoodPlanks)
	end
	local spots = {}
	for i = 1, #B.STATIONS do
		local a = math.rad((i - 1) * 60 + 38)
		table.insert(spots, CFrame.lookAt(centre + Vector3.new(math.sin(a) * (hubR - 5), 0, math.cos(a) * (hubR - 5)), centre))
	end
	B.stations(hub, spots)
	-- The landmark: a giant headframe (a mine's winch tower) over the hub, its wheel high above the plateau.
	local lm = B.folder(f, "Landmark_Headframe")
	for _, s in { -1, 1 } do
		B.part(lm, "Headframe_Leg", "landmark_headframe", Vector3.new(4, 96, 4), origin * CFrame.new(s * 24, 46, 0) * CFrame.Angles(0, 0, math.rad(s * 14)), C.wood, Enum.Material.Wood)
		B.part(lm, "Headframe_Leg", "landmark_headframe", Vector3.new(4, 96, 4), origin * CFrame.new(0, 46, s * 24) * CFrame.Angles(math.rad(-s * 14), 0, 0), C.wood, Enum.Material.Wood)
	end
	local wheel = B.part(lm, "Headframe_Wheel", "landmark_headframe", Vector3.new(4, 30, 30), origin * CFrame.new(0, 96, 0), C.landmark, Enum.Material.Metal)
	wheel.Shape = Enum.PartType.Cylinder
	B.label(wheel, "Landmark: the Great Winch", 22, 300)
	B.mountain(f, CFrame.lookAt(centre + Vector3.new(0, 0, ap + 150), centre), 240, 200)
	B.spawn(hub, rims[4] * CFrame.new(0, 0, B.SHAFT_BACK + 10))
	B.marker(f, "Route_Hub", origin * CFrame.new(0, 3, 0))
	B.marker(f, "Route_Viewing", origin * CFrame.new(0, 3, 0))
	return f
end

---------------------------------------------------------------------------
-- D. Amphitheatre: one curved face, six plots on the arc, the hub on a rock spire at the arc's centre point
---------------------------------------------------------------------------
B.ARC_R = 112
B.ARC_PITCH = 38
function B.amphitheatre(): Folder
	local f = B.root("D_Amphitheatre")
	local origin = CFrame.new(B.ORIGINS.D_Amphitheatre)
	local centre = origin.Position
	local C = B.COLOURS
	local r = B.ARC_R
	local step = B.ARC_PITCH / r
	local facet = 2 * r * math.tan(step / 2) + 0.5
	local ground = B.folder(f, "Ground")
	local strata = B.folder(f, "Strata")
	local plots = B.folder(f, "Plots")
	local rims: { CFrame } = {}
	-- Facets -1..8: six with plots (1..6) and two plain wing facets each side. The arc faces -z (toward the focus).
	for i = -1, 8 do
		local a = (i - 3.5) * step
		local pos = centre + Vector3.new(math.sin(a) * r, 0, math.cos(a) * r)
		local rim = B.rimAt(pos, centre)
		B.strata(strata, `Facet_{i}`, rim, facet, 20)
		B.part(ground, `Rim_{i}`, "surface_plateau", Vector3.new(facet + 2 * 130 * math.tan(step / 2) + 2, 4, 130), rim * CFrame.new(0, -2, 65), C.grass, Enum.Material.Grass)
		if i >= 1 and i <= 6 then
			rims[i] = rim
			B.plot(plots, i, rim)
		end
	end
	B.disc(ground, "LavaLake", "fluid_lava", 260, 4, origin * CFrame.new(0, -B.DEPTH - 2, -40), C.lava, Enum.Material.Neon)
	local hub = B.folder(f, "Hub")
	local hubR = 34
	B.disc(hub, "Hub_Lookout", "hub_plaza", hubR, 6, origin * CFrame.new(0, -3, 0), C.hub)
	B.disc(hub, "Hub_Spire", "landmark_spire", 18, B.DEPTH - 6, origin * CFrame.new(0, -6 - (B.DEPTH - 6) / 2, 0), C.rock, Enum.Material.Slate)
	for i, rim in rims do
		local landing = (rim * CFrame.new(-12, 0, 2)).Position
		local from = centre + (Vector3.new(landing.X, centre.Y, landing.Z) - centre).Unit * (hubR - 4)
		B.span(hub, `Hub_Bridge_{i}`, "hub_bridge", from, landing, 9, 3, C.bridge, Enum.Material.WoodPlanks)
		-- This concept's bridges land 12 studs beside the dig site (the facets are only 38 wide).
		local plotFolder = plots:FindFirstChild(`Plot{i}`)
		local m = plotFolder and plotFolder:FindFirstChild(`Route_Landing{i}`)
		if m and m:IsA("BasePart") then
			m.CFrame = rim * CFrame.new(-12, 3, 3)
		end
	end
	local spots = {}
	for i = 1, #B.STATIONS do
		local a = math.rad(180 + (i - 3.5) * 34)
		table.insert(spots, CFrame.lookAt(centre + Vector3.new(math.sin(a) * (hubR - 5), 0, math.cos(a) * (hubR - 5)), centre))
	end
	B.stations(hub, spots)
	-- The mirror mountain rises behind the plots: the real layers go down the face, their mirror goes up behind it.
	B.mountain(f, CFrame.lookAt(centre + Vector3.new(0, 0, r + 110), centre), 260, 200)
	-- The viewing spot: a glass overlook reaching 20 studs past the Lookout's front edge, toward the face.
	B.glass(hub, "Hub_Overlook", "hub_viewing_spot", Vector3.new(26, 3, 24), origin * CFrame.new(0, -1.5, hubR + 8))
	B.spawn(hub, rims[3] * CFrame.new(0, 0, B.SHAFT_BACK + 10))
	B.marker(f, "Route_Hub", origin * CFrame.new(0, 3, 0))
	B.marker(f, "Route_Viewing", origin * CFrame.new(0, 3, hubR + 10))
	return f
end

B.BUILDERS = {
	A_AntFarmCliff = B.antFarm,
	B_TwinCanyon = B.twinCanyon,
	C_HexWell = B.hexWell,
	D_Amphitheatre = B.amphitheatre,
	E_FacingGallery = B.facingGallery,
}

function B.build(name: string): string
	local make = B.BUILDERS[name]
	assert(make, `unknown concept {name}`)
	local f = make()
	local parts = 0
	for _, d in f:GetDescendants() do
		if d:IsA("BasePart") then
			parts += 1
		end
	end
	f:SetAttribute("Parts", parts)
	return `{name}: {parts} parts`
end

-- Switches one concept's SpawnLocation on and all others off (for play tests).
function B.activate(name: string): string
	local concepts = workspace.ReferenceWorld.Concepts
	local on = 0
	for _, c in concepts:GetChildren() do
		for _, d in c:GetDescendants() do
			if d:IsA("SpawnLocation") then
				d.Enabled = c.Name == name
				if d.Enabled then
					on += 1
				end
			end
		end
	end
	return `{name}: {on} spawn on`
end

return B
