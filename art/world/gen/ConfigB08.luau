--!strict
-- Config.B08, Star Side: biome 8's part of WorldConfig (WorldConfig requires this module as Config.B08; its banner
-- comment sits in WorldConfig.luau). The design is research/phase3/b08_star_side_spec_v002.md; every stud and colour of
-- Biome08 comes from here, the shell's from WorldConfig.Shared, the palette from BiomePalette[8].
-- Units: heights are band studs above the band's bottom (world y = band bottom + height) unless a key says otherwise;
-- rings are studs from the pit's axis; angles as everywhere (0 = north, clockwise). In a frame (Kit.frame, a wall face
-- from Biome.onWall, a hero's frame) "along" is studs clockwise (+X), "in" is studs toward the pit (+Z), "up" is +Y. At
-- the south (the lead at 180) clockwise is WEST: along < 0 is east, left in the stop frames.
-- Kit rows: { name, shape, a, b, c, x, y, z, colour key } as ConfigB07: shape "box" a x b x c with (x, z) its centre and
-- y its bottom. Box rows elsewhere: { along, in, size along, size in, bottom, top, colour key }.
-- The views are the Shovel Drop's: the stop pose (tilt 15, side 5) and the fall. Stops: level I +100 to +86.3, level
-- II +75.3 to +43.7, level III +32.7 to +1. The cut rule and the edge rule as biomes 6 and 7, with the world session's
-- rulings: Round (biome 7), Foliage (biome 7), and of 2026-12-08 for biome 8: Afloat (a body floating in open air skips
-- the edge rule, the cut rule holds) and the nose as Hung (lowest point +101, every tier under +110 6 or more across).
-- Status: written 2026-12-08 from spec v002; reviewed, not run (no Luau compiler on this PC, Studio not opened).

local TOP = 256 / 3 -- line I/II
local MID = 128 / 3 -- line II/III

return {
	index = 8,
	key = "StarSide",
	name = "Star Side",
	folder = "B08_StarSide",
	seed = 808, -- the backdrop's paint, the ceiling's stars, the asteroids' yaw (everything else is listed)
	strongTile = true, -- the strong tile, for a dark wall (BiomePalette[8].tile = "strong")
	ceilingTile = false, -- no checker on the sky
	-- One floor, the Launch Rock (the biggest asteroid's top), at the band's bottom: no cliff (its cliff top, -3.6, is
	-- under the band's bottom), the backdrop from the ceiling down to it on ring 160.
	terraces = {
		{ floor = 0.4, inner = 64, outer = 160 },
	},
	capTop = "cliff", -- dark blue rock
	capTopTile = { 1 }, -- with the strong tile
	capLip = 2,
	capLipColor = "aquaNeon",
	capLipNeon = true, -- the pit edge glows aqua (the pass's level mark)
	-- Space on ring 160, top first, one band per level: 104 / 3 + 128 / 3 + (128 / 3 - 0.4) = 119.6
	backdrop = {
		ring = 160,
		bands = { { 104 / 3, "back1" }, { 128 / 3, "back2" }, { 128 / 3 - 0.4, "back3" } },
	},
	trim = { { 2, "ceiling" }, { 4, "cliff", tile = true }, { 2, "second" } }, -- under the client's crust in every drop
	nameSides = { 6, 12, 18 },
	wallMargin = 0.5, -- every wall piece ends this far inside its flat side's corner (fits())
	-- The Shovel Drop's numbers this biome is designed for. Read by B8.cutRisks and the build's asserts.
	--   stops     the stop heights per level (III, II, I), exact
	--   reach     the dirt's reach per level: the backdrop (160) at every level
	--   walls     where each level's wall stands { ring, from, to } (the wall-mounted test)
	--   edges     FloorEdges' rounded LEVELS for the edge rule
	--   roundTilt a Round part passes the edge rule when none of its faces lies within this many degrees of level
	--   afloat    the world session's ruling of 2026-12-08: parts marked Afloat skip the edge rule
	drop = {
		stops = { { 1, MID - 10 }, { MID + 1, TOP - 10 }, { TOP + 1, 100 } },
		reach = { 160, 160, 160 },
		thin = 6,
		wallGap = 3,
		walls = { { 160, 0.4, MID }, { 160, MID, TOP }, { 160, TOP, 120 } },
		capFace = {},
		edges = { { 1, 32.7 }, { 43.7, 75.3 }, { 86.3, 100 } },
		flat = 0.6,
		minStep = 0.3,
		wallStuds = 8,
		roundTilt = 20,
		afloat = true,
	},
	hangFloor = 101, -- hung pieces end at +101 or higher (ruling R3)
	hangThin = 110, -- under it a hung part is 6 or more across, a ball or CutOK
	clear = 2, -- every standing top ends this far or more under the ceiling (+118): the rocket's tip (critique M3)
	smokeClear = 4, -- rising particles end this far or more under the ceiling
	bulbClear = 64.2, -- every light bulb's nearest point is this far or more from the axis (critique B2)
	finReach = 38, -- every asteroid stays this far plus its half-diagonal from the rocket's axis (the fins reach 37.1)
	assertCut = true, -- B8.build runs the cut rule and the hung rule of B8.cutRisks and asserts both empty
	colors = {
		-- BiomeBuild's keys
		ceiling = Color3.fromRGB(31, 42, 110), -- the palette's back4: deep navy, not near-black (ruling 3); renders 0.28 from below
		plate = Color3.fromRGB(214, 218, 236), -- the name plates: the cap
		plateText = Color3.fromRGB(0, 112, 104), -- the names: the accent darkened (L 0.49 on 0.89)
		recess = Color3.fromRGB(63, 76, 143), -- not used (no alcove); given so no shell path can assert
		aquaNeon = Color3.fromRGB(0, 176, 150), -- every aqua glow, Neon: a step deeper and greener than the accent (renders
		-- about (0, 246, 210) at x 1.4; the accent itself clips to cyan). Measure first (spec v002 5.6)
		starNeon = Color3.fromRGB(210, 226, 255), -- stars and comet heads, Neon: renders white
		-- The rocket: the only white
		hull = Color3.fromRGB(242, 244, 250),
		fin = Color3.fromRGB(0, 196, 184), -- the fins and the cone's top steps: the accent x 0.8, plain
		-- The heroes, a step under the hull
		station = Color3.fromRGB(170, 178, 208), -- the Wheel Station's modules, the satellite's body, the necklace
		panel = Color3.fromRGB(50, 74, 152), -- solar paint (luminance 0.078)
		metal = Color3.fromRGB(110, 118, 150), -- spokes, tubes, masts, dish stands, cables, the tether
		dome = Color3.fromRGB(146, 156, 198), -- the base's stepped domes (0.107 from Cheddar Moon's accent)
		dish = Color3.fromRGB(150, 158, 192), -- the dishes
		dishShade = Color3.fromRGB(108, 116, 156), -- the dishes' inner discs
		rockLit = Color3.fromRGB(96, 112, 176), -- rock tops (rock bodies are the palette's cliff, undersides its second)
		-- The ceiling's clouds (the far side's sky seen from below)
		cloud = Color3.fromRGB(176, 182, 214),
		cloudShade = Color3.fromRGB(140, 148, 186),
		-- The backdrop's paint
		planet = Color3.fromRGB(104, 118, 190),
		planetBand = Color3.fromRGB(146, 150, 204), -- 0.105 from Cheddar Moon's accent
		planetRing = Color3.fromRGB(176, 184, 214),
		planetShade = Color3.fromRGB(66, 76, 140),
		nebula = Color3.fromRGB(30, 86, 120), -- teal, hue 239: no violet (Sudsy Springs' accent, Void Isles' sky)
		nebulaLit = Color3.fromRGB(38, 110, 142),
		nebulaGlow = Color3.fromRGB(62, 146, 170), -- the level I nebula's cores (renders 0.50)
		comet = Color3.fromRGB(184, 190, 222),
		cometFade = Color3.fromRGB(86, 100, 160),
		-- the lights' colours (never a part; the vapour's particles start in lightAqua)
		lightAqua = Color3.fromRGB(150, 255, 236),
		lightCool = Color3.fromRGB(220, 234, 255),
	},
	-- The lead and the two big heroes stream in whole (a set, read by name)
	atomic = { LaunchRocket = true, WheelStation = true, AsteroidBase = true },
	heroesOnly = false, -- true builds the shell, the landing, the lead and the heroes only (a greybox for the views)
	limits = { lights = 12, emitters = 30 }, -- ruling R5; B8.build asserts both

	-- The lead, the Launch Rocket, at 180, ring 82: Kit.frame(cfg, 180, 82, band bottom). Three stages with their joints
	-- on the level lines. Octagons are { across, bottom, top }. Flats: 2 faces the pit, 1 and 3 the flats at +-45.
	lead = {
		angle = 180, -- BiomeReveal reads lead.angle
		ring = 82,
		-- Low (level III)
		lower = { 32, 0, 41.5 }, -- its bottom in the floor's cap, its top in the II/III collar (EdgeOK)
		bands = { { 6, 8 }, { 50, 52 }, { 79, 81 } }, -- dark bands 0.4 proud on the 32 octagons (CutOK)
		bandAcross = 32.8,
		hatch = { width = 8, bottom = 10, top = 20, proud = 0.4, panel = { width = 6, bottom = 11, top = 19, proud = 0.2 } },
		portRing = { across = 6, centre = 37, proud = 0.4 }, -- on flats 1, 2, 3 of the lower stage, under the collar
		-- the fins: plates 6 thick (toward the pit) and 12 wide, from (along +-10, +38) inside the stage to (along +-32,
		-- +2): 42.19 long, 31.4 degrees off vertical (Round). The back fin the same in the in-up plane.
		fins = { thick = 6, wide = 12, top = { 10, 38 }, foot = { 32, 2 } },
		finEdge = { width = 1.5, proud = 0.4 }, -- on each side fin's pit face along its outer edge (CutOK)
		-- Mid (level II)
		collars = { { 41, MID + 1 }, { TOP - 2, TOP + 1 } }, -- +41 to +43.667 and +83.333 to +86.333: the II/III and I/II windows
		collarAcross = 34, -- front at ring 65
		collarStrip = { across = 34.4, height = 0.8 }, -- aqua, round each collar's middle (CutOK)
		main = { 32, 43, 83.5 }, -- its ends inside the collars (EdgeOK)
		window = { frame = 14, across = 12, centre = 70, frameProud = 0.2, proud = 0.4 }, -- on the pit flat (CutOK)
		-- High (level I)
		capsule = { 24, 86, 101.5 }, -- its ends inside the I/II collar and the window collar (EdgeOK)
		portholes = { across = 4, centre = 98, proud = 0.4 }, -- on the capsule's flats 1, 2, 3
		-- the nose, Hung (ruling 2): the window collar with three portholes and a dark band, the cone, the tip
		noseCollar = { 24, 101, 107 },
		nosePorts = { across = 3.6, centre = 103.4, proud = 0.4 },
		noseBand = { across = 24.8, bottom = 105.8, top = 107 },
		cone = { { 20, 107, 109.5, "hull" }, { 16, 109.5, 112, "hull" }, { 12, 112, 114.5, "fin" }, { 8, 114.5, 116.5, "fin" }, { 4, 116.5, 117.4, "aquaNeon" }, { 2, 117.4, 118, "aquaNeon" } },
		-- lights: { along, up, in } in the lead's frame; every bulb unseen, its nearest point at bulbClear or more
		lights = {
			{ name = "NoseLight", at = { 0, 110, 13 }, range = 30, brightness = 1.2, color = "lightCool" }, -- was 1.6 (critique minor 3)
			{ name = "CapsuleLight", at = { 0, 98, 14 }, range = 22, brightness = 1.0, color = "lightAqua" },
			{ name = "WindowLight", at = { 0, 70, 17 }, range = 30, brightness = 1.2, color = "lightAqua" },
			{ name = "RingLight", at = { 0, 37, 17 }, range = 24, brightness = 1.0, color = "lightAqua" },
			{ name = "VentLight", at = { 0, 5, 17 }, range = 32, brightness = 1.4, color = "lightCool" }, -- ring 65 (critique B2)
		},
	},

	-- The Wheel Station at 158, ring 118: a still wheel of 8 modules facing the pit, its centre +66; every part Round
	-- (turned 22.5 + 45k degrees) and Afloat. Box sizes { radial, tangential, deep }.
	wheel = {
		angle = 158,
		ring = 118,
		centre = 66,
		start = 22.5,
		modules = { count = 8, radius = 13.5, size = Vector3.new(7, 11, 6) },
		panel = { radial = 4.5, tangential = 9, proud = 0.2 }, -- solar paint on each module's pit face (CutOK)
		windows = { every = 2, size = 2, radius = 16, proud = 0.3 }, -- aqua dots on every other module (CutOK)
		spokes = { count = 4, from = 4, to = 10.5, size = 6 }, -- 6.5 long, both ends buried (critique B3.1)
		hub = { across = 10, deep = 8 },
		hubRing = { across = 11, proud = 0.4 },
		light = { name = "HubLight", at = { 0, 66, 6 }, range = 26, brightness = 1.0, color = "lightAqua" },
	},

	-- The Asteroid Base at 232, ring 106 (Afloat): a studded rock, three stepped domes (no step under 6: critique B3.2),
	-- two tubes, a mast whose thin tip stays in +76 to +85 (no stop there).
	base = {
		angle = 232,
		ring = 106,
		rock = { { 0, 0, 16, 14, 56, 60, "second" }, { 0, 0, 24, 20, 60, 64, "cliff" }, { 0, 0, 28, 24, 64, 66, "rockLit" } },
		domes = {
			{ -5, 2, 12, 12, 66, 69, "dome" }, { -5, 2, 8, 8, 69, 72, "dome" }, { -5, 2, 6, 6, 72, 74, "dome" },
			{ 7, 4, 8, 8, 66, 69, "dome" }, { 7, 4, 6, 6, 69, 71, "dome" },
			{ -3, -9, 6, 6, 66, 69, "dome" },
		},
		windows = { { -5, 8, 67, 68 }, { 7, 8, 67, 68 }, { -3, -6, 67, 68 } }, -- { along, in (the dome's pit face), bottom, top }
		windowSize = { width = 2, proud = 0.2 },
		tubes = { { 2, 4, 8, 6, 66, 70 }, { -3, -5, 6, 8, 66, 70 } }, -- { along, in, size along, size in, bottom, top }: 6 or more each way
		mast = { at = { -5, 2 }, chunky = { 6, 74, 76 }, thin = { 2, 76, 84 }, lamp = { 2, 84, 85 } },
		spot = { 9, -7 },
		light = { name = "BaseLight", at = { -5, 70, 9 }, range = 22, brightness = 0.9, color = "lightAqua" },
	},

	-- The Dish Field at 228, ring 98 (Afloat): a studded rock and five dishes facing the pit, tilted 15 degrees up; every
	-- dish part in +33 to +43.5 (no stop reaches it).
	dishField = {
		angle = 228,
		ring = 98,
		rock = { { 0, 0, 16, 12, 23, 26, "second" }, { 0, 0, 24, 18, 26, 30, "cliff" }, { 0, 0, 30, 20, 30, 33, "rockLit" } },
		dishes = { { 10, 0, 38.4, 2 }, { 8, -8, 38, 1 }, { 8, 8, 38, 1 }, { 6, -14, 38, 0 }, { 6, 14, 38, 0 } }, -- { across, along, centre, in }: a row, the big one in the middle
		tilt = 15,
		deep = 2,
		inner = { share = 0.6, from = 1, to = 1.6 },
		feed = { size = 1.5, from = 1, to = 4, tip = 1 },
		stand = { size = 3, bottom = 33, below = 1, back = 2.5 }, -- from the rock's top to 1 under the dish's centre, behind it
		spot = { -9, 6 },
		light = { name = "DishLight", at = { 0, 37, 9 }, range = 20, brightness = 0.8, color = "lightCool" },
	},

	-- The satellite at 156, ring 108 (Floating, hung): its thin wings and dish at +110 or higher.
	satellite = {
		angle = 156,
		ring = 108,
		body = { 6, 6, 103, 116 },
		wings = { from = 3, to = 17, bottom = 110, top = 116, thick = 1, cellProud = 0.2 },
		cells = { { 111.2, 111.6 }, { 112.8, 113.2 }, { 114.4, 114.8 } }, -- aqua lines 0.2 proud of each wing's pit face
		dish = { across = 4, centre = 114, from = 3, to = 4 },
		blinker = { size = 1.5, bottom = 116, top = 117.5 },
		light = { name = "SatLight", at = { 0, 109, 4 }, range = 16, brightness = 0.8, color = "lightAqua" },
	},

	-- The far side's clouds near the pit edge (Floating, hung), studded, Foliage on every part (critique B4). None from
	-- 160 to 200, where the nose points. Tiers { along, in, bottom, top } round the bank's centre on ring 76.
	clouds = {
		angles = { 142, 154, 206, 218, 230, 244 },
		ring = 76,
		upper = { 20, 20, 118, 120 },
		lower = { 14, 14, 116, 118 },
		edge = { height = 1.4, proud = 0.4 }, -- aqua, on the lower tier's pit face (critique minor 9)
	},
	ceilingStars = { -- Neon tiles under the ceiling (Floating): half 3 x 3, half 4 x 4 (critique M1)
		groups = { { count = 90, from = 66, to = 110 }, { count = 30, from = 110, to = 150 } },
		angles = { 138, 252 },
		sizes = { 3, 4 },
		thick = 0.3,
	},

	-- The ringed planet, flat paint on ring 160 at side 225: a stepped disc of studded strips { bottom, top, width }
	planet = {
		side = 225,
		strips = { { 90, 94, 14 }, { 94, 98, 24 }, { 98, 102, 28 }, { 102, 106, 28 }, { 106, 110, 28 }, { 110, 114, 24 }, { 114, 118, 14 } },
		bands = { { 99, 100.5 }, { 108.5, 109.5 } }, -- across the disc, 2 narrower than its strip
		bandInset = 1,
		shade = { width = 4, from = 2, to = 6 }, -- on the left of strips 2 to 6
		ring = { length = 40, height = 2.5, turn = 12, centre = 104 },
		proud = { disc = 0.45, band = 0.5, shade = 0.55, ring = 0.6 },
	},
	-- Space: flat paint on ring 160, one model per side, every seeded piece drawn inside its side (critique B5).
	-- Depth order (front planes never shared): dust 0.15, bases 0.2, stars 0.3, bumps 0.35, cores 0.4.
	space = {
		sides = { 135, 150, 165, 180, 195, 210, 225, 240, 255 },
		stars = {
			bands = { { TOP, 120, 8 }, { MID, TOP, 7 }, { 0.4, MID, 6 } }, -- { from, to, count } per side (critique M6)
			small = 0.4, -- shares: under it 2 x 2, under `mid` 3 x 3, else a cross
			mid = 0.8,
			sizes = { 2, 3 },
			cross = { 5, 1.2 },
			aquaEvery = 5, -- one star in five aqua
			proud = 0.3,
			aquaProud = 0.32, -- the aqua stars a hair in front, so two overlapping stars never share a plane
		},
		nebulaI = { -- the level I nebula (ruling 3, critique M1): { side = { along from, along to } }
			sides = { [135] = { -20, 20 }, [150] = { -20, 20 }, [165] = { -20.5, -4 }, [210] = { -20, 20 }, [225] = { -20, 20 }, [240] = { -20, 20 }, [255] = { -20, 20 } },
			base = { 96, 110 },
			above = { 3, 6 }, -- bump heights over the base
			below = { 2, 4 }, -- bump heights under it (down to +92)
			bumpWidth = { 8, 14 },
			bumpsAbove = 2,
			bumpsBelow = 1,
			cores = 2,
			coreWidth = { 6, 12 },
			coreHeight = { 2, 3 },
			proud = { 0.2, 0.35, 0.4 },
		},
		nebulaII = { -- the level II band, +75.333 to +85.333
			base = { TOP - 10, TOP - 4 },
			top = TOP,
			bumps = 3,
			bumpWidth = { 8, 14 },
			bumpHeight = { 2, 4 },
			proud = { 0.2, 0.35 },
		},
		dust = { bands = { { 5, 30 }, { 48, 72 } }, perBand = 3, length = { 20, 30 }, thick = 1.5, turn = { 8, 14 }, proud = 0.15, colors = { "back4", "back5" } },
		farBelt = { rocks = 5, width = { 4, 10 }, base = { 2, 4 }, bottom = { 33, 36 }, topHeight = 2, inset = 1, top = MID, proud = { 0.2, 0.35 } },
	},
	comets = {
		list = { { side = 150, head = { -12, 34 }, tail = { 12, 20 } }, { side = 195, head = { -14, 98 }, tail = { 10, 86 } } },
		head = 3,
		blocks = { { 4, 3, "comet" }, { 4, 2.6, "comet" }, { 4, 2.2, "comet" }, { 4, 1.8, "cometFade" }, { 4, 1.4, "cometFade" }, { 4, 1, "cometFade" } },
		proud = { head = 0.5, near = 0.4, far = 0.3 },
	},
	tether = { side = 120, width = 1.5, proud = 0.4, bead = 2, every = 12, beadProud = 0.6, top = 118 }, -- in the fall's arc only

	-- The Ring Station necklace on the II/III line (Flow): modules in +40.7 to +43.667 (no stop there; rule 1's window)
	ringStation = {
		ring = 136,
		angles = { 15, 45, 75, 105, 135, 165, 225, 255, 315, 345 }, -- gaps at 195 and 285: a broken necklace
		size = { 14, 8 },
		bottom = 40.7,
		top = MID + 0.8, -- +43.467; the panel on top ends at +43.667, the deepest level II stop
		panel = 0.2, -- solar paint on top, to +43.667
		panelInset = 1,
		window = { width = 10, bottom = 41.6, top = 42.6, proud = 0.2 },
		cable = { size = 1, y = 42.2, step = 30 },
	},

	-- The floor: craters (flat paint) and three spots
	craters = { list = { { 150, 116 }, { 215, 112 }, { 140, 130 }, { 240, 100 }, { 300, 110 }, { 40, 100 }, { 95, 110 }, { 260, 140 } }, outer = 12, inner = 8, thick = 0.2 },
	floorSpots = { { "FloorEast", 140, 96 }, { "FloorWest", 250, 96 }, { "FloorNorth", 330, 94 } },
	spot = { size = Vector3.new(3, 0.3, 3), color = "pop" }, -- every AnimalSpot pad (critique minor 1)

	-- The asteroids (Props, Afloat): kit models placed at { name, angle, ring, bottom, kit, spot }
	kit = {
		RockSmall = {
			{ "Rock", "box", 8, 2, 8, 0, 0, 0, "second" },
			{ "Rock", "box", 12, 4, 10, 0, 2, 0, "cliff" },
			{ "Rock", "box", 10, 2, 10, 0, 6, 0, "rockLit" },
		},
		RockMid = {
			{ "Rock", "box", 10, 3, 10, 0, 0, 0, "second" },
			{ "Rock", "box", 16, 4, 14, 0, 3, 0, "cliff" },
			{ "Rock", "box", 14, 2, 12, 0, 7, 0, "rockLit" },
		},
	},
	asteroids = {
		list = {
			{ "L1", 150, 96, 8, "RockSmall", true },
			{ "L2", 160, 132, 22, "RockSmall", false },
			{ "R1", 242, 118, 10, "RockSmall", true },
			{ "R3", 217, 138, 64, "RockSmall", false },
			{ "N1", 20, 100, 28, "RockMid", true },
			{ "S1", 130, 100, 62, "RockMid", true },
			{ "S2", 255, 112, 48, "RockSmall", false },
			{ "S3", 115, 130, 20, "RockSmall", false },
			{ "S4", 270, 100, 70, "RockSmall", false },
		},
		height = { RockSmall = 8, RockMid = 9 },
		halfDiagonal = { RockSmall = 7.9, RockMid = 10.7 },
	},

	-- Particles (Biome.emitter; built-in sprites only): 23 emitters (cap 30). colors = { at birth, at death }. Every end
	-- size 0.8 or more. emit() checks the rise of every emitter whose direction is Top or whose spread is over 90 (it
	-- must end smokeClear under the ceiling): every host over +100 emits Front or Bottom with spread 60 or less (critique B1).
	texture = { smoke = "rbxasset://textures/particles/smoke_main.dds", sparkle = "rbxasset://textures/particles/sparkles_main.dds" },
	host = 1, -- the unseen host cube of an emitter that has no part of its own
	effects = {
		twinkle = { ring = 157, list = { { 150, 20 }, { 165, 60 }, { 195, 96 }, { 225, 20 }, { 240, 60 }, { 255, 96 } } }, -- { angle, up }
		vapour = { feet = { { -26, 4, 8 }, { 26, 4, 8 } }, flat = 3, up = 16, out = 1 }, -- { along, up, in }; the -45 flat (critique minor 2)
		cloudSparkle = { angles = { 154, 218, 244 }, ring = 70, up = 115 },
		noseGlint = { up = 113, inn = 7 },
		windowGlint = { inn = 17 },
		hubGlint = { inn = 5.5 },
		signal = { up = 39.5, inn = 8 },
		satBlink = { inn = 1.5 },
		mastBlink = { up = 85.5, inn = 1.5 },
		cometDust = { out = 1 },
		rockDust = { { 160, 140, 26 }, { 217, 146, 68 }, { 228, 110, 36 } }, -- { angle, ring, up }
	},
	particles = {
		twinkle = { rate = 2, lifetime = { 1, 2 }, speed = { 0, 0 }, size = { 1.2, 0.8 }, transparency = { 0, 0.4 }, fade = 0.25, spread = 180, emission = 1, colors = { "starNeon", "aquaNeon" } },
		vapour = { rate = 3, lifetime = { 3, 4 }, speed = { 1.5, 2.5 }, size = { 4, 7 }, transparency = { 0.5, 0.9 }, fade = 0.3, spread = 20, emission = 0.3, sizeJitter = 0.2, colors = { "lightAqua", "cloud" } },
		cloudSparkle = { rate = 2, lifetime = { 2, 3 }, speed = { 1, 2 }, size = { 1, 0.8 }, transparency = { 0.1, 0.6 }, fade = 0.2, spread = 60, emission = 1, colors = { "aquaNeon", "starNeon" } },
		glint = { rate = 1, lifetime = { 1, 1.5 }, speed = { 0.2, 0.4 }, size = { 1.2, 0.8 }, transparency = { 0.1, 0.5 }, fade = 0.2, spread = 60, emission = 1, colors = { "starNeon", "aquaNeon" } },
		signal = { rate = 2, lifetime = { 1.5, 2 }, speed = { 2, 3 }, size = { 0.9, 0.8 }, transparency = { 0.1, 0.6 }, fade = 0.2, spread = 20, emission = 1, colors = { "aquaNeon", "starNeon" } },
		blink = { rate = 0.5, lifetime = { 0.6, 0.9 }, speed = { 0, 0.1 }, size = { 1.6, 0.8 }, transparency = { 0, 0.4 }, fade = 0.15, spread = 60, emission = 1, colors = { "aquaNeon", "aquaNeon" } },
		cometDust = { rate = 2, lifetime = { 2, 2.5 }, speed = { 0.3, 0.6 }, size = { 1, 0.8 }, transparency = { 0.1, 0.6 }, fade = 0.2, spread = 180, emission = 1, colors = { "starNeon", "comet" } },
		rockDust = { rate = 1, lifetime = { 3, 4 }, speed = { 0.2, 0.4 }, size = { 0.9, 0.8 }, transparency = { 0.2, 0.7 }, fade = 0.2, spread = 180, colors = { "rockLit", "station" } },
	},
	-- Lights: lead.lights (5), wheel, base, dishField and satellite lights: 9, all on the lead and the heroes, and the
	-- landing's: 10 of 12.
}
