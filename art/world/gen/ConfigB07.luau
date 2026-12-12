--!strict
-- Config.B07, Upside Outback: biome 7's part of WorldConfig (WorldConfig requires this module as Config.B07; its banner
-- comment sits in WorldConfig.luau). The design is research/phase3/b07_upside_outback_spec_v002.md; every stud and
-- colour of Biome07 comes from here, the shell's from WorldConfig.Shared, the palette from BiomePalette[7].
-- Units: heights are band studs above the band's bottom (world y = band bottom + height) unless a key says otherwise;
-- rings are studs from the pit's axis; angles as everywhere (0 = north, clockwise). In a frame (Kit.frame, a wall face
-- from Biome.onWall, the lead's or a hero's frame) "along" is studs clockwise (+X), "in" is studs toward the pit (+Z),
-- "up" is +Y. At the south (the lead at 180) clockwise is WEST: along < 0 is east, left in the stop frames.
-- Round rows (kit): { name, shape, a, b, c, x, y, z, colour key, options } as ConfigB06: shape "box" a x b x c with
-- (x, z) its centre and y its bottom.
-- The views are the Shovel Drop's: the stop pose (tilt 15, side 5) and the fall. Stops: level I +100 to +86.3, level
-- II +75.3 to +43.7, level III +32.7 to +1. The cut rule and the edge rule as biome 6 (spec v002 section 3), with the
-- world session's ruling of 2026-12-08: a part marked Round has no horizontal edge when none of its faces lies within
-- drop.roundTilt degrees of level (the windmill's wheel). B7.cutRisks checks both.
-- Status: written 2026-12-08 from spec v002; reviewed, not run (no Luau compiler on this PC, Studio not opened).

return {
	index = 7,
	key = "UpsideOutback",
	name = "Upside Outback",
	folder = "B07_UpsideOutback",
	seed = 707, -- the cloud wall's billows (everything else is listed)
	strongTile = false, -- the soft tile, for a bright wall (BiomePalette[7].tile = "soft")
	ceilingTile = true, -- the land overhead carries our tile
	-- Two terraces on the level lines: the cloud deck (floor I, +0.4) and the cloud bank (+42.667); no third: above the
	-- cloud bank the backdrop on ring 160 is open sky up to the land (+120). Terrace 2's cliff (ring 112) is wall III,
	-- the cloud wall.
	terraces = {
		{ floor = 0.4, inner = 64, outer = 112 }, -- the cloud deck, level III's floor
		{ floor = 128 / 3, inner = 112, outer = 160 }, -- the cloud bank, on line II/III; its cliff is the cloud wall
	},
	capTop = "cloud", -- calm white tops, no tile (no capTopTile: no checker on the clouds)
	capLip = 2,
	capLipColor = "sunEdge",
	capLipNeon = true, -- the lips glow: the cloud bank's sunlit edge (the world session accepted both lips, 2026-12-08)
	cliffColors = { [2] = "skyWall" }, -- fix round 1 (2026-12-08): the cloud wall as sky with white clouds (was "cloud": the
	-- council read the white wall as empty at every level III stop)
	untiledCliffs = { [2] = true }, -- BiomeBuild's optional key (2026-12-08): the cloud wall without our tile
	-- The sky on ring 160, top first: back1, the Neon horizon band (+110 to +118, right under the land), back1, then the
	-- blues down to the cloud bank. 2 + 8 + 12 + 14 + 16 + 14 + 34 / 3 = 120 - 128 / 3.
	backdrop = {
		ring = 160,
		bands = { { 2, "back1" }, { 8, "horizonGlow", neon = true }, { 12, "back1" }, { 14, "back2" }, { 16, "back3" }, { 14, "back4" }, { 34 / 3, "back5" } },
	},
	trim = { { 2, "ceiling" }, { 4, "cliff", tile = true }, { 2, "track" } }, -- under the client's crust in every drop
	nameSides = { 6, 12, 18 },
	wallMargin = 0.5, -- every wall piece ends this far inside its flat side's corner (fits())
	-- The Shovel Drop's numbers this biome is designed for. Read by B7.cutRisks and the build's asserts.
	--   stops     the stop heights per level (III, II, I), exact
	--   reach     the dirt's reach per level: the cloud wall (112), then the sky (160)
	--   walls     where each level's wall stands { ring, from, to } (the wall-mounted test)
	--   capFace   the face the dirt meets within the cap's 4 studs, per level (only level III's wall has a cap)
	--   edges     FloorEdges' rounded LEVELS for the edge rule
	--   roundTilt a Round part passes the edge rule when none of its faces lies within this many degrees of level
	drop = {
		stops = { { 1, 128 / 3 - 10 }, { 128 / 3 + 1, 256 / 3 - 10 }, { 256 / 3 + 1, 100 } },
		reach = { 112, 160, 160 },
		thin = 6,
		wallGap = 3,
		walls = { { 112, 0, 128 / 3 }, { 160, 128 / 3, 120 }, { 160, 128 / 3, 120 } },
		capFace = { [1] = 111 },
		edges = { { 1, 32.7 }, { 43.7, 75.3 }, { 86.3, 100 } },
		flat = 0.6,
		minStep = 0.3,
		wallStuds = 8,
		roundTilt = 20, -- the world session's ruling, 2026-12-08
	},
	hangFloor = 101, -- hung pieces end at +101 or higher (ruling R3)
	hangThin = 110, -- under it a hung part is 6 or more across, a ball or CutOK
	clear = 2,
	smokeClear = 4, -- rising particles end this far or more under the ceiling
	colors = {
		-- BiomeBuild's keys
		ceiling = Color3.fromRGB(158, 78, 52), -- the land's underside, tiled. Last pass (Max, 2026-12-08: "One last pass"): the
		-- outback's red earth, a value step darker than the props hung on it (was mid sand (196, 169, 136): beige on beige)
		plate = Color3.fromRGB(248, 227, 196), -- the name plates (the cap's cream; under the crust in every drop)
		plateText = Color3.fromRGB(26, 128, 46), -- the names: the accent darkened
		recess = Color3.fromRGB(196, 208, 222), -- Biome.alcove's recess: cloudDeep (critique v001 minor 8)
		skyWall = Color3.fromRGB(122, 196, 240), -- fix round 1: the cloud wall's face, a mid sky blue under the white cloud bank
		skyDeep = Color3.fromRGB(60, 150, 220), -- fix round 1: the backing behind each sun shaft, so the gold shaft stands on deep blue
		cloud = Color3.fromRGB(248, 253, 255), -- capTop, cliffColors[2], puffs; the bible's cloud white
		sunEdge = Color3.fromRGB(240, 228, 200), -- capLipColor (Neon): the cloud bank's lit edge, renders white
		track = Color3.fromRGB(197, 145, 116), -- red earth: the track, the trim's lowest stripe, the mesa's runnels
		horizonGlow = Color3.fromRGB(204, 112, 26), -- backdrop band 2, Neon. First build (2026-12-08): (200, 136, 40) rendered lemon yellow;
		-- this renders warm gold (measured at the +100 stop)
		-- (biome 6's pale back5 rendered lemon; its deeper emberLine rendered right: brief v4 lesson 6). Measure first.
		-- The clouds
		cloudShade = Color3.fromRGB(218, 226, 236), -- billows, puff shadows, the alcove's arch; L 0.91, 0.08 under cloud
		cloudDeep = Color3.fromRGB(196, 208, 222), -- the billows' bases and the backing behind each sun shaft; L 0.853
		-- The windmill
		tower = Color3.fromRGB(150, 136, 118), -- the cap darkened to 0.6: legs, braces, post, head, deck, fences, stumps
		wheel = Color3.fromRGB(34, 179, 58), -- the blades: the accent
		rim = Color3.fromRGB(22, 120, 44), -- the wheel's rim: the accent x 0.65, the wheel's dark outline
		tip = Color3.fromRGB(250, 250, 246), -- blade tips, the ladder, the ute's stripe
		hubWhite = Color3.fromRGB(250, 248, 240), -- the hub, the homestead's walls and posts, the mailbox
		tank = Color3.fromRGB(176, 182, 186), -- the stock tank and the rainwater tank (the bible's silver x 0.82)
		tankLid = Color3.fromRGB(213, 219, 227), -- lids and corrugation (the bible's silver)
		tankBand = Color3.fromRGB(26, 140, 50), -- the stock tank's band
		-- The homestead
		roof = Color3.fromRGB(197, 145, 116), -- the bible's faded red-earth roof
		veranda = Color3.fromRGB(214, 196, 168), -- the deck
		trimGreen = Color3.fromRGB(34, 179, 58), -- window frames, the door, the rail (the accent; critique v001 B4)
		-- The Bottle Tree
		bark = Color3.fromRGB(176, 160, 146), -- the bible's pale grey x 0.83 (it merged with the pale sky)
		crown = Color3.fromRGB(72, 168, 94), -- the crown's balls, darker than the bible's so they part from the mid blue
		crownLight = Color3.fromRGB(120, 200, 130), -- three lit balls (the crown's underside, toward the sun below)
		-- The mesa (its body is the palette's sandstone, "cliff")
		mesaRim = Color3.fromRGB(232, 208, 172), -- the pale sand rim at its bottom
		-- The land's dressing
		gumTrunk = Color3.fromRGB(240, 236, 226), -- white gum trunks and branches
		gumLeaf = Color3.fromRGB(118, 148, 110), -- gum crowns: the bible's sage darkened (its lit undersides merged with the land)
		saltbush = Color3.fromRGB(150, 162, 140),
		grass = Color3.fromRGB(214, 190, 136),
		ute = Color3.fromRGB(236, 232, 220), -- the ute: last pass, cream (light on the red earth; was rust red, then the accent green)
		uteGlass = Color3.fromRGB(120, 128, 132),
		tyre = Color3.fromRGB(84, 80, 76), -- luminance 0.081, over the 0.07 floor
		-- The sun and the shafts (Neon a step deeper and more saturated than the render wanted: brief v4 lesson 6)
		sunRing = Color3.fromRGB(250, 214, 140), -- plain: the sun's halo, warm against the pale blue (critique v001 minor 5)
		sunNeon = Color3.fromRGB(224, 168, 60), -- the sun's disc, Neon: about (255, 250, 90) yellow
		sunCore = Color3.fromRGB(204, 112, 26), -- first build: was (210, 140, 30), as the horizon (lemon risk); -- the shafts' opaque cores and the sun gaps, Neon: about (255, 210, 45) gold
		shaftGlow = Color3.fromRGB(230, 176, 80), -- the shafts' see-through sleeves (transparency shaft.transparency)
		-- the lights' colours (never a part)
		lightSun = Color3.fromRGB(255, 226, 170),
		lightWarm = Color3.fromRGB(255, 200, 140),
		lightSoft = Color3.fromRGB(255, 236, 200),
	},
	-- The lead and the two big heroes stream in whole (a set, read by name)
	atomic = { TopsyWindmill = true, BottleTree = true, RoofDownHomestead = true },
	heroesOnly = false, -- true builds the shell, the landing, the lead and the heroes only (a greybox for the views)
	limits = { lights = 12, emitters = 30 }, -- ruling R5; B7.build asserts both

	-- The lead, the Topsy Windmill, at 180. Its frame is Kit.frame(cfg, 180, 88, band bottom): along clockwise (WEST at
	-- the south), up band studs, in toward the pit. One Model, three sections (Section "high" | "mid" | "low").
	lead = {
		angle = 180, -- BiomeReveal reads lead.angle
		ring = 88,
		tower = {
			deck = { along = 11, inn = 10, bottom = 256 / 3 - 2, top = 256 / 3 - 1 }, -- the platform, 22 x 20, +83.333 to +84.333
			footPlate = { size = 7, bottom = 256 / 3 - 1, top = 256 / 3 + 1 }, -- under each leg, +84.333 to +86.333 (critique minor 3)
			-- the legs: square 6 x 6, their end centres at (+-foot, +-foot) at footY (inside the foot plates) and (+-root,
			-- +-root) at rootY (inside the footing plates under the slab)
			legs = { width = 6, foot = 6, footY = 256 / 3 + 0.4, root = 14, rootY = 119.5 },
			plates = { size = Vector3.new(10, 1, 10) }, -- the footing plates, +119 to +120
			braceRing = { bottom = 108, top = 110, size = 2 }, -- four bars between the legs
			xBraces = { bottom = 110, top = 118, size = 2 }, -- two diagonals on each side
			rails = { post = 1, along = 10.5, inn = 9.5, top = 256 / 3 + 1, bar = 1 }, -- posts at the corners and mid-sides
			lamp = { size = 2, at = { 0, 8 } }, -- on the deck's front edge against the front bar (critique M6)
			post = { size = 6, inn = 2, bottom = 62, top = 256 / 3 - 2 }, -- the head post, its foot inside the head
			ladder = { rail = 0.6, railAlong = 2, rung = 4, rungHeight = 0.4, every = 2, proud = 0.4, bottom = 67.25 },
			head = { length = 12, across = 8, inFrom = -2, inTo = 10 }, -- a cylinder along the axle
		},
		-- High: the stock tank between the legs (critique M5), the lamp globe under it; both Hung
		tank = {
			across = 20,
			bottom = 106,
			top = 120,
			lid = { across = 21, bottom = 105 },
			band = { across = 20.8, bottom = 111.5, top = 113.5 },
			strip = { width = 1, proud = 0.2 }, -- corrugation on the eight flats (CutOK)
			lamp = { width = 3, bottom = 107, top = 109, proud = 0.4 }, -- on the pit-facing flat (CutOK)
		},
		globe = { size = 9, centre = 105.5 }, -- design pass (2026-12-08): 9 across, +101 to +110, its top in the tank: level I's one focal
		-- point (was 6 at +104; the council found no focal point in the hung band)
		-- Middle: the wheel (spec v002 6.3). Its frame: the lead's frame moved to (0, hub, centreIn). 8 blades at
		-- bladeStart + 45k degrees (every face 22.5 degrees or more off level), white tips, a 12-piece rim: 6 thick, but
		-- the level top piece 2.4 (so both its faces sit in the +83.3 to +86.6 window) and the level bottom piece 3.
		wheel = {
			hub = 63.25,
			centreIn = 13,
			depth = 6,
			outer = 22.5,
			rim = 6,
			rimTop = 2.4,
			rimBottom = 3,
			rimPieces = 12,
			blades = 8,
			bladeStart = 22.5,
			bladeFrom = 4,
			tipFrom = 10.8,
			tipTo = 16.8, -- 0.3 into the rim
			bladeWidth = 6,
			hubSize = 10,
		},
		-- Low: the sun shaft from the cloud deck to the wheel's bottom rim (+40.75): an opaque warm core, a see-through
		-- sleeve round it, a glowing gap at its foot (critique M4)
		shaft = { core = 1.5, sleeve = { 12, 10 }, transparency = 0.7, inn = 13, bottom = 0.4 }, -- design pass: light, not a bar: a thin
		-- core (was 6, opaque) in a fainter sleeve (was 0.55), motes rising; the glowing gap stays the opaque anchor
		gap = { along = 16, inn = 12, height = 0.2 },
		deckSpot = { 0, -6 }, -- AnimalSpot_WindmillDeck on the platform, clear of the legs and the post (critique M6)
		lights = { -- { along, up, in } in the lead's frame; every bulb unseen
			{ name = "GlobeLight", at = { 0, 104, 0 }, range = 34, brightness = 2.2, color = "lightSun" }, -- design pass: brighter (was 28, 1.2)
			{ name = "TankLight", at = { 0, 108, 12 }, range = 16, brightness = 0.8, color = "lightWarm" },
			{ name = "PlatformLight", at = { 0, 85.333, 8 }, range = 24, brightness = 1.0, color = "lightSun" },
			{ name = "HubLight", at = { 0, 63.25, 16 }, range = 30, brightness = 1.2, color = "lightSun" },
			{ name = "ShaftLight", at = { 0, 20, 13 }, range = 30, brightness = 1.4, color = "lightSun" },
		},
	},

	-- The Bottle Tree at 226, ring 104: hangs from the land through all three levels; not hung (cut and edge-checked).
	tree = {
		angle = 226,
		ring = 104,
		-- octagons from the ground down: { across, bottom, top, edgeOK }; the neck's bottom is inside the big crown ball
		trunk = {
			{ 18, 116, 120 },
			{ 20, 108, 116 },
			{ 16, 256 / 3 + 1, 108 },
			{ 12, 256 / 3 - 2, 256 / 3 + 1 },
			{ 8, 65, 256 / 3 - 2, true },
		},
		-- crown balls { diameter, along, up, in, colour key }: +50 to +72
		crownStuds = true, -- last pass: each crown piece a studded Plastic box, level (the turned cubes read as faceted low-poly);
		-- marked Foliage: the world session's ruling of 2026-12-08 exempts foliage hanging in open air from rule 2
		crown = {
			{ 12, 0, 62, 0, "crown" },
			{ 10, 7, 56, 0, "crown" },
			{ 10, 3.5, 60, 6.06, "crown" },
			{ 10, -3.5, 56, 6.06, "crownLight" },
			{ 10, -7, 60, 0, "crown" },
			{ 10, -3.5, 56, -6.06, "crown" },
			{ 10, 3.5, 60, -6.06, "crown" },
			{ 8, -3, 54, 0, "crownLight" },
			{ 8, 3, 54, 0, "crownLight" },
			{ 8, -4, 68, 0, "crown" },
			{ 8, 4, 68, 0, "crown" },
		},
		-- the tree's sun shaft: the core ends inside the two low balls (EdgeOK); the sleeve ends in the +40.7 to +44 window
		shaft = { core = 1.5, coreTop = 54, sleeve = 10, sleeveTop = 44, transparency = 0.7, bottom = 0.4, gap = 12, gapHeight = 0.2 }, -- design pass: as the lead's
		lights = {
			{ name = "CrownLight", at = { 0, 62, 0 }, range = 24, brightness = 1.0, color = "lightSoft" },
			{ name = "Shaft2Light", at = { 0, 24, 0 }, range = 26, brightness = 1.2, color = "lightSun" },
		},
	},

	-- The Roof-Down Homestead at 152, ring 86 (critique M5): hung, every part Hung; its stumps go up into the ground.
	homestead = {
		angle = 152,
		ring = 86,
		stumps = { size = 2, bottom = 118, at = { { -9, -8 }, { 0, -8 }, { 9, -8 }, { -9, 8 }, { 0, 8 }, { 9, 8 } } },
		deck = { along = 11, inn = 10, bottom = 117, top = 118 },
		walls = { along = 8, inn = 6, bottom = 110, top = 117 },
		windows = { width = 4, bottom = 112, top = 115, proud = 0.2, front = { -4.5, 4.5 }, side = 0 },
		door = { width = 3, bottom = 110, top = 115 },
		posts = { size = 1, bottom = 110, at = { { -10.5, -9.5 }, { 10.5, -9.5 }, { -10.5, 9.5 }, { -3.5, 9.5 }, { 3.5, 9.5 }, { 10.5, 9.5 }, { -10.5, 0 }, { 10.5, 0 } } },
		rail = { size = 0.6, y = 115 }, -- the front (between the posts, leaving the door) and the two sides
		verandaRoof = { along = 11, inn = 10, bottom = 109, top = 110 },
		roof = { { 18, 14, 107, 109 }, { 14, 10, 105, 107 }, { 10, 6, 103, 105 } }, -- { along, in, bottom, top }, stepped down
		chimney = { size = 6, along = 5, inn = -3, bottom = 102, top = 110 },
		rainTank = { across = 8, bottom = 106, top = 118, inn = -14, cone = 6, coneBottom = 104 }, -- on the out side
		lamps = { size = 1.5, y = 110.75, at = { { -9, 8.5 }, { 9, 8.5 } } },
		budgies = { -8, -5.5, 7 }, -- along the front rail (the door's gap is -3.5 to 3.5)
		light = { name = "VerandaLight", at = { 0, 112, 6 }, range = 22, brightness = 1.0, color = "lightWarm" },
	},

	-- The Hanging Mesa at 146, ring 138: sandstone (the palette's cliff, tiled), its pale rim on the I/II line.
	mesa = {
		enabled = false, -- design pass (2026-12-08): out, to thin level I's hung band (its spot and light go with it)
		angle = 146,
		ring = 138,
		rim = { along = 12, inn = 11, bottom = 256 / 3 - 2, top = 256 / 3 - 1 },
		body = { along = 11, inn = 10, top = 112 }, -- from the rim's top
		shoulder = { along = 13, inn = 12, top = 120 },
		runnels = { width = 1.5, proud = 0.4, front = { -6, 0, 6 }, side = { -5, 5 } }, -- red earth, CutOK
		lamp = 2, -- a ball half in the rim's underside
		light = { name = "MesaLight", at = { 0, 81.5, 0 }, range = 22, brightness = 0.8, color = "lightSoft" },
	},

	-- The upside-down ute at 240, ring 84, its nose toward the pit: hung, every part Hung.
	ute = {
		angle = 240,
		ring = 84,
		tyres = { size = Vector3.new(2, 4, 4), bottom = 116, at = { { -6, -8 }, { 6, -8 }, { -6, 8 }, { 6, 8 } } },
		body = { along = 6, inFrom = -13, inTo = 13, bottom = 112, top = 116 },
		stripe = { bottom = 113.5, top = 114.5, proud = 0.2 },
		cab = { inFrom = 1, inTo = 9, bottom = 107, top = 112 },
		glass = { bottom = 108.5, top = 111, proud = 0.2, front = 5, sideFrom = 2, sideTo = 8 }, -- CutOK (critique B3)
		tray = { bottom = 110, top = 112, bar = 1 },
		headlights = { width = 2, bottom = 113, top = 114, at = { -4, 4 }, proud = 0.2 },
	},

	-- The sun on the backdrop: side 210, centre +104, a 20 disc in a 30 ring (critique M2: clear of the animal at +60
	-- and +43.7). Flat paint, 0.4 and 0.2 proud of ring 160.
	sun = { side = 210, centre = 104, disc = 20, ring = 30, discProud = 0.4, ringProud = 0.2, glitter = { ring = 156, along = 8 } },
	-- Flat cloud banks on the backdrop: three stacked blocks over a shade strip, at the middle of their sides (critique
	-- minor 5: none behind the wheel's white tips). { side angle, bottom of the blocks }
	skyClouds = {
		blocks = { { 30, 4 }, { 20, 3 }, { 10, 3 } },
		shade = 1,
		proud = 0.4,
		list = { { 135, 80 }, { 150, 60 }, { 165, 92 }, { 195, 90 }, { 225, 64 }, { 240, 92 }, { 255, 70 } },
	},

	-- The cloud wall (terrace 2's cliff, ring 112): flat paint only (0.4 or 0.6 proud). Billows: two stepped humps per
	-- side at one of the height pairs; on an alcove's side the pair over it; on the backing sides a darker column behind
	-- each sun shaft instead (critique M4).
	cloudWall = {
		proud = 0.4,
		base = { 12, 2 }, -- { width, height } in cloudDeep
		steps = { { 12, 3 }, { 8, 2 }, { 4, 2 } }, -- in cloudShade, stacked on the base
		along = 8, -- the humps' middles, seeded in -along to along
		heights = { { 4, 20 }, { 12, 28 } },
		alcoveHeights = { 12, 28 },
		backing = { sides = { 180, 225 }, width = 14, proud = 0.6, color = "skyDeep" },
		baseColor = "cloudShade", color = "cloud", -- fix round 1: white billows on the blue wall (were cloudDeep and cloudShade)
	},
	-- The alcove (Biome.alcove: a recess, a ledge, an arch, its animal spot). alcoves = { { terrace, angle } }: the
	-- terrace whose cliff carries it (2: the cloud wall). Ledge top +1.0 (rule 1); recess 0.4 and arch 0.6 proud: flat.
	alcove = {
		recess = Vector3.new(8, 7, 0.4),
		ledge = Vector3.new(9.4, 1, 3.2),
		arch = Vector3.new(9.4, 1.4, 0.6),
		spot = Vector3.new(3, 0.3, 3),
		archColor = "cloudShade",
		spotColor = "pop",
	},
	alcoves = { { 2, 150 } },
	alcoveLedge = 1,
	-- The other animal spots (9 in all with the alcove and the windmill's deck): pads on the cloud deck (floor 1) and
	-- the cloud bank (floor 2)
	spots = {
		{ name = "CloudEast", angle = 160, ring = 96, floor = 1 },
		{ name = "CloudWest", angle = 250, ring = 96, floor = 1 },
		{ name = "CloudNorth", angle = 330, ring = 94, floor = 1 },
		{ name = "BankEast", angle = 140, ring = 136, floor = 2 },
		{ name = "BankSouth", angle = 200, ring = 140, floor = 2 },
		{ name = "BankWest", angle = 262, ring = 136, floor = 2 },
		{ name = "BankNorth", angle = 40, ring = 136, floor = 2 },
	},

	-- The floor kit (ReplicatedStorage.WorldKit.UpsideOutback) and its groups: puffs on the cloud bank, 1 high so their
	-- tops sit flush with the deepest level II stop (+43.667: no stop cuts them, rule 1) and every block 6 or more
	-- across; flat shadows on the cloud deck (0.2 thick). Seen from the fall and the pass.
	kit = {
		BankPuff = {
			{ "Puff", "box", 8, 1, 6, 0, 0, 0, "cloud" },
			{ "Puff", "box", 6, 1, 6, 6, 0, 2.5, "cloud" },
			{ "PuffShade", "box", 6, 1, 6, -7, 0, -1, "cloudShade" },
		},
		DeckShadow = {
			{ "Shadow", "box", 14, 0.2, 8, 0, 0, 0, "cloudShade" },
			{ "Shadow", "box", 8, 0.2, 6, 7, 0, 5, "cloudShade" },
		},
	},
	groups = {
		BankPuffs = { { "BankPuff", 0, 0, 0, 1 } },
		DeckShadows = { { "DeckShadow", 0, 0, 0, 1 } },
	},
	placements = {
		{ "BankPuffs", 0, 117, 2 }, { "BankPuffs", 30, 117, 2 }, { "BankPuffs", 60, 117, 2 }, { "BankPuffs", 90, 117, 2 },
		{ "BankPuffs", 120, 117, 2 }, { "BankPuffs", 150, 117, 2 }, { "BankPuffs", 180, 117, 2 }, { "BankPuffs", 210, 117, 2 },
		{ "BankPuffs", 240, 117, 2 }, { "BankPuffs", 270, 117, 2 }, { "BankPuffs", 300, 117, 2 }, { "BankPuffs", 330, 117, 2 },
		{ "DeckShadows", 130, 90, 1 }, { "DeckShadows", 195, 98, 1 }, { "DeckShadows", 212, 80, 1 }, { "DeckShadows", 270, 90, 1 },
		{ "DeckShadows", 300, 100, 1 }, { "DeckShadows", 20, 90, 1 }, { "DeckShadows", 60, 96, 1 }, { "DeckShadows", 100, 90, 1 },
	},

	-- The land overhead (the Floating folder; every part at +101 or higher, chunky under +110). Footprints checked
	-- against each other and the heroes (spec v002 4, calculated).
	ceiling = {
		gums = {
			clumps = { { 160, 118 }, { 207, 140 }, { 236, 128 } }, -- design pass: thinned (174, 184, 196, 216 out) so the windmill's globe holds level I
			gums = { { 0, 0, 0, 0 }, { 6, 2, 40, 1 }, { -4, 5, -25, 2 } }, -- { along, in, yaw, drop }: the crown hangs `drop` lower
			trunk = { size = 2, bottom = 112 }, -- to the ceiling; its foot is the crown's top
			branch = { width = 1.5, length = 5, tilt = 30, low = 110, into = 0.7 }, -- the lowest corner at `low` (asserted)
			crown = { { 10, 4, 8, 0, 0 }, { 8, 3, 6, 1, 0.5 }, { 6, 2, 6, -1, -0.5 } }, -- { along size, height, in size, along, in }, stacked down
			tufts = { { "saltbush", 3, 2, 3, 3, -4 }, { "grass", 2, 3, 2, -4, -3 } }, -- { colour, x, y, z, along, in } at the ceiling
			puffs = { on = { [2] = true, [5] = true, [7] = true }, size = Vector3.new(6, 4, 6), at = { 6, 3 }, drop = 4 }, -- snagged on gum 1's crown
		},
		fences = {
			runs = { { 191, 202, 108 }, { 158, 166, 104 }, { 244, 252, 112 } }, -- { from angle, to angle, ring }; first build (2026-12-08): runs 1 and 2
			-- moved off the windmill's footing plates (posts at 188 and 170 touched them; was 188-202 and 162-170)
			posts = 6,
			post = { size = 1, bottom = 115 },
			rails = { size = 0.6, y = { 116.5, 118.5 } },
			budgies = { 1.5, 2.5, 3.5 }, -- under the lower rail, in post spacings from the first post
		},
		budgie = { body = Vector3.new(1, 1.6, 1), head = 1 },
		mailbox = { angle = 238, ring = 104, post = { size = 1, bottom = 113 }, drum = Vector3.new(3, 3, 4), drumBottom = 110, flap = 1, flapProud = 0.2 },
		track = { width = 4, thick = 0.2, points = { { 246, 92 }, { 232, 118 }, { 204, 120 }, { 186, 112 }, { 164, 108 }, { 152, 102 } } },
		pipe = { size = 2, y = 119, points = { { 180, 88 }, { 166, 100 }, { 152, 100 } } }, -- LF_AllowOverlap: it ends in two models
		tufts = { { 148, 104, "grass" }, { 158, 70, "saltbush" } }, -- { angle, ring, colour } beside the homestead
	},

	-- Particles (Biome.emitter; built-in sprites only): 20 emitters (cap 30). colors = { at birth, at death }. Every
	-- end size 0.8 or more. Rising particles are asserted to end smokeClear under the ceiling.
	texture = { smoke = "rbxasset://textures/particles/smoke_main.dds", sparkle = "rbxasset://textures/particles/sparkles_main.dds" },
	host = 1, -- the unseen host cube of an emitter that has no part of its own
	effects = {
		shaftMotes = { up = 2, out = 1 }, -- in front of each shaft's sleeve (critique M4)
		shaftGlints = { up = 22, out = 1 },
		hubGlint = { out = 1 },
		leaves = { up = 90, list = { { 165, 112 }, { 196, 130 }, { 222, 130 }, { 245, 112 } } },
		wisps = { up = 44.5, ring = 115, list = { 140, 165, 190, 215, 240, 265 } },
		deckWisps = { up = 1.5, ring = 90, list = { 150, 165, 230 } }, -- none in the animal's patch (critique minor 9)
	},
	particles = {
		shaftMotes = { rate = 5, lifetime = { 3.5, 4.5 }, speed = { 6, 8.5 }, size = { 1, 0.8 }, transparency = { 0.1, 0.5 }, fade = 0.15, spread = 10, emission = 1, sizeJitter = 0.2, colors = { "sunCore", "tip" } },
		shaftGlints = { rate = 2, lifetime = { 1.5, 2.5 }, speed = { 0.5, 1 }, size = { 0.9, 0.8 }, transparency = { 0.1, 0.6 }, fade = 0.2, spread = 180, emission = 1, colors = { "sunNeon", "tip" } },
		hubGlint = { rate = 1, lifetime = { 1, 1.5 }, speed = { 0.2, 0.4 }, size = { 1.2, 0.8 }, transparency = { 0.1, 0.5 }, fade = 0.2, spread = 180, emission = 1, colors = { "tip", "sunNeon" } },
		leaves = { rate = 3, lifetime = { 6, 7 }, speed = { 2, 3 }, size = { 0.9, 0.8 }, transparency = { 0, 0.4 }, fade = 0.15, spread = 30, spin = 90, sizeJitter = 0.2, colors = { "gumLeaf", "grass" } },
		wisps = { rate = 1, lifetime = { 4, 5 }, speed = { 0.3, 0.6 }, size = { 6, 9 }, transparency = { 0.55, 0.85 }, fade = 0.3, spread = 60, colors = { "cloud", "cloud" } },
		sunGlitter = { rate = 2, lifetime = { 1.5, 2.5 }, speed = { 0.3, 0.6 }, size = { 1, 0.8 }, transparency = { 0.1, 0.5 }, fade = 0.2, spread = 180, emission = 1, colors = { "sunNeon", "tip" } },
	},
	-- Lights: lead.lights (5), tree.lights (2), homestead.light and mesa.light: 9, all on the lead and the heroes, and the
	-- landing's: 10 of 12.
}
