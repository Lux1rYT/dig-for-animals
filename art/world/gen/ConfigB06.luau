--!strict
-- Config.B06, Ember Core: biome 6's part of WorldConfig (WorldConfig requires this module as Config.B06; its banner
-- comment sits in WorldConfig.luau). The design is research/phase3/b06_ember_core_spec_v003.md; every stud and colour
-- of Biome06 comes from here, the shell's from WorldConfig.Shared, the palette from BiomePalette[6].
-- Units: heights are band studs above the band's bottom (world y = band bottom + height) unless a key says otherwise;
-- rings are studs from the pit's axis; angles as everywhere (0 = north, clockwise). In a frame (Kit.frame, a wall face
-- from Biome.onWall, the lead's or a hero's frame) "along" is studs clockwise (+X), "in" or "out" is studs toward the
-- pit (+Z), "up" is +Y. At the south (the lead at 180) clockwise is WEST: along < 0 is east.
-- Round rows (kit): { name, shape, a, b, c, x, y, z, colour key, options } as ConfigB05: shape "box" a x b x c with (x, z)
-- its centre and y its bottom; "ball" diameter a. options: neon = true, cutOK = true.
-- The views are the Shovel Drop's: the stop pose (tilt 15, side 5) and the fall. The stop rule is final (the world
-- session, 2026-12-07): level I +100 to +86.3, level II +75.3 to +43.7, level III +32.7 to +1. Two rules come with it:
-- the cut rule (a part the dirt cuts at a stop is 6 or more across, a ball, wall-mounted or a CutOK strip) and the edge
-- rule (no horizontal edge 0.3 to 8 studs over any stop of the level whose dirt reaches the part, unless the part is a
-- flat strip 0.6 or less proud of the wall). B6.cutRisks checks both; spec v003 sections 3.2 and 3.3.
-- Status: written 2026-12-07 from spec v003; reviewed, not run (no Luau compiler on this PC, Studio not opened).

return {
	index = 6,
	key = "EmberCore",
	name = "Ember Core",
	folder = "B06_EmberCore",
	seed = 606, -- the cracks' step heights, the lava ring's veins, plates and bubbles (everything else is listed)
	strongTile = true, -- the strong tile, for a dark wall (BiomePalette[6].tile = "strong")
	ceilingTile = true, -- the slab's underside carries our tile: the darkest plane, the crucible's iron 0.11 over it
	-- The three floors on the level lines, as biome 5: the cinder floor at +0.4 (BiomeBuild hangs each cap under its floor;
	-- at 0 the floor would share the bottom cap's top plane), the lava ring at +42.667, the spire field at +85.333.
	-- Terrace 2's cliff is the black wall (ring 96, level III), terrace 3's the foundry wall (ring 128, level II).
	terraces = {
		{ floor = 0.4, inner = 64, outer = 96 }, -- the cinder floor, level III's floor
		{ floor = 128 / 3, inner = 96, outer = 128 }, -- the lava ring, on line II/III; its cliff is wall III, the black wall
		{ floor = 256 / 3, inner = 128, outer = 160 }, -- the spire field, on line I/II; its cliff is wall II, the foundry wall
	},
	-- Calm cap tops with our tile on floors I and III, an ash lip 2 wide on every pit edge (the level marks), no ledge
	-- shade (critique v001 item 2: a dark band read as a hole on the dark wall)
	capTop = "cap",
	capLip = 2,
	capTopTile = { 1, 3 },
	capLipColor = "ash",
	cliffColors = { [3] = "ashRock" }, -- wall II, the foundry wall: lifted ash rock, a value step of +0.13 over wall III
	-- The backdrop on ring 160, top first: back3 (tiled), the Ember Line (back5, +110 to +118, behind the spire points;
	-- critique v002 item 19), back4, back3 (tiled) down to the spire field. 2 + 8 + 8 + (104 / 3 - 18) = 104 / 3.
	backdrop = { ring = 160, bands = { { 2, "back3", tile = true }, { 8, "emberLine", neon = true }, { 8, "back4" }, { 104 / 3 - 18, "back3", tile = true } } },
	trim = { { 2, "ash" }, { 4, "cliff", tile = true }, { 2, "back3" } }, -- under the client's crust in every drop
	nameSides = { 6, 12, 18 },
	wallMargin = 0.5, -- every wall piece ends this far inside its flat side's corner (fits(), as Biome04 and Biome05)
	-- The Shovel Drop's numbers this biome is designed for. Read by B6.cutRisks only.
	--   stops     the stop heights per level (III, II, I), exact: the floors are 128 / 3 and 256 / 3; level I ends at +100
	--   reach     the dirt's reach at that level (the first wall: GroundFill stops at the shell, dressing has CanQuery off)
	--   walls     where each cliff stands { ring, from, to } (the wall-mounted test)
	--   edges     FloorEdges' rounded LEVELS for the edge rule, deepest first; a horizontal edge at e is flagged when
	--             stop + minStep < e < top stop + wallStuds inside that level's reach, unless its part stands `flat` or
	--             less proud of the face the dirt meets (the wall, or the cap's face in the cap's 4 studs)
	drop = {
		stops = { { 1, 128 / 3 - 10 }, { 128 / 3 + 1, 256 / 3 - 10 }, { 256 / 3 + 1, 100 } },
		reach = { 96, 128, 160 },
		thin = 6,
		wallGap = 3,
		walls = { { 96, 0, 128 / 3 }, { 128, 128 / 3, 256 / 3 }, { 160, 256 / 3, 120 } },
		edges = { { 1, 32.7 }, { 43.7, 75.3 }, { 86.3, 100 } },
		flat = 0.6, -- Max accepted 0.6-deep cake-wall layers in biome 3 (2026-12-07): a strip this proud or less is paint
		minStep = 0.3, -- FloorEdges' P.minStep
		wallStuds = 8, -- FloorEdges' P.wallStuds
	},
	-- Hung pieces (the Floating folder and every part with the Hung attribute): the lowest point at hangFloor or higher
	-- (1 over the highest stop, +100), and under hangThin a body 6 or more across, a ball or a CutOK strip. hangThin is
	-- +110 (v002: +110.5), on the ceiling's 2-stud grid; with level I ending at +100 nothing cuts there, it keeps them chunky.
	hangFloor = 101,
	hangThin = 110,
	clear = 2, -- every standing top ends this far or more under the ceiling (+118; biomes 2 and 3 assert the same)
	smokeClear = 4, -- rising smoke ends this far or more under the ceiling (host + lifetime x speed + size / 2)
	colors = {
		-- BiomeBuild's keys (critique v002 item 1: without them the shell stops with an error)
		ceiling = Color3.fromRGB(94, 70, 72), -- the slab's underside: the palette's wall, tiled (the darkest plane)
		plate = Color3.fromRGB(206, 192, 182), -- the name plates and their corners: ash (under the crust in every drop)
		plateText = Color3.fromRGB(255, 188, 120), -- the names on the plates
		recess = Color3.fromRGB(132, 104, 96), -- Biome.alcove's recess: slag's value, +0.11 over the black wall (a flat panel)
		-- Spec 5.3, re-based on the #5E4648 wall: each steps 0.08 or more in Oklab L from what it stands against
		ashRock = Color3.fromRGB(150, 106, 90), -- wall II: fix round 1 (2026-12-07) warmed it from (132, 112, 108), which the council read as
		-- unlit concrete; about the same value, still well over the black wall below it
		ash = Color3.fromRGB(206, 192, 182), -- cap lips, stack caps, colonnade tops, gauges, fissure crusts, ash flakes; L 0.747
		iron = Color3.fromRGB(120, 106, 106), -- the crucible, pour heads, gates, straps, pipes, chains; L 0.492 (bottoms 0.520)
		ironLight = Color3.fromRGB(156, 138, 132), -- the rim, merlons, rivets, the ladle's rim, wheels, arches; L 0.593
		hot = Color3.fromRGB(232, 120, 52), -- the belly's band, the dam's crest band, splash steps, bubbles (plain); L 0.639
		lava = Color3.fromRGB(255, 118, 36), -- fix round 1: was (238, 110, 40); -- the lava ring's panels and the pools (plain, no bloom wall); L 0.660 (top)
		damStone = Color3.fromRGB(156, 118, 100), -- the Lavafall Dam; L 0.549, +0.16 over the black wall
		obsidian = Color3.fromRGB(90, 80, 98), -- the crown; L 0.409, 0.11 under the ash-rock wall behind it
		sheen = Color3.fromRGB(176, 168, 182), -- the crown's glass facets; L 0.678
		bridgeStone = Color3.fromRGB(176, 150, 134), -- the bridge's deck and parapets; L 0.634, +0.12 over the ash rock
		slag = Color3.fromRGB(132, 104, 96), -- colonnade columns, the lava isle, floor I's cinder patches; L 0.497
		emberLine = Color3.fromRGB(226, 96, 24), -- fix round 2: the Ember Line in Neon; the palette's back5 (242, 154, 58) rendered lemon yellow as Neon
		spire = Color3.fromRGB(132, 94, 82), -- fix round 2: the spires' bodies, lighter than the wall (94, 70, 72) so they stop merging into one mass
		basalt = Color3.fromRGB(92, 70, 66), -- fix round 1: every second colonnade column, so the columns read apart (they read as one slab)
		crucible = Color3.fromRGB(84, 64, 62), -- fix round 1: the crucible's belly, dark so its Neon foot, band and cracks carry it (it read as a pale blob)
		emberRock = Color3.fromRGB(150, 84, 62), -- cooled drapes on both walls; L 0.478 (on wall II it carries a crack)
		smoke = Color3.fromRGB(120, 108, 112), -- particles only
		cream = Color3.fromRGB(255, 236, 210), -- the near-white Neon: the falls' and sluices' cores, mouths' cores, the molten
		-- top, the lantern's bulb, the dam's sill, hot spots. Fit-predicted to render white (every channel over 133 clips);
		-- measure it at the first capture (spec 5.5)
		-- the lights' colours (never a part)
		lightHot = Color3.fromRGB(255, 200, 140), -- level III: yellow-white
		lightWarm = Color3.fromRGB(255, 150, 75), -- level II and the molten top: orange
		lightEmber = Color3.fromRGB(255, 128, 64), -- level I: ember red
		lightLantern = Color3.fromRGB(255, 176, 110),
	},
	-- The streaming of the drop: the lead and the two heroes only are Atomic models (a set, read by name; critique v002 10)
	atomic = { GreatCrucible = true, ObsidianCrown = true, EmberBridge = true },
	heroesOnly = false, -- true builds the shell, the landing, the lead and the heroes only (a greybox for the views)
	limits = { lights = 12, emitters = 30 }, -- the world session's ruling R6 (2026-12-07); B6.build asserts both

	-- The lead, the Great Crucible, at 180. Its frame is Kit.frame(cfg, 180, 98, band bottom): along clockwise (WEST at
	-- the south; along < 0 is east), up band studs, in toward the pit (north). One Model, three sections (Section
	-- "high" | "mid" | "low"), every part Element = "lead". Octagons are the union of four boxes turned 0, 45, 90 and 135
	-- degrees, D long and D x tan 22.5 wide: exactly a regular octagon D across the flats (critique v002 7).
	lead = {
		angle = 180, -- BiomeReveal reads lead.angle
		ring = 98, -- the crucible's axis; the frame's origin
		-- High, level I's focal point: hung from the ceiling, every part at +101 or higher and Hung = true.
		high = {
			tiers = { -- { name, across, bottom, top, colour key }, octagons on the crucible's axis
				-- fix round 2 (2026-12-07, level I): every tier about 1.2 times wider, so the crucible holds the top-level stops
				-- (was 12 / 22 / 28 / 30); the heights stay in the +101 to +113 slot
				{ "Foot", 14, 101, 103, "glowNeon" }, -- fix round 1: the glowing pour lip seen from every stop below (was iron)
				{ "LowerBelly", 26, 103, 105, "crucible" },
				{ "Belly", 34, 105, 110, "crucible" },
				{ "Rim", 36, 110, 113, "ironLight" },
			},
			hotBand = { across = 34.8, bottom = 107, top = 108.2, color = "glowNeon" }, -- fix round 1: Neon (was plain "hot"); -- 0.4 proud of the belly, a strip
			-- belly cracks on the 8 flats, 0.6 proud (the band is 0.4: no shared plane; critique v002 8), broken at the band:
			-- a lower run and an upper run, `step` along the flat apart
			cracks = { width = 1.2, proud = 0.6, lower = { 105, 107 }, upper = { 108.2, 110 }, step = 1.5 },
			rivets = { size = 1, y = 111.5, along = { -3, 3 } }, -- 2 per rim flat, half sunk (0.5 proud)
			moltenTop = { across = 30, bottom = 113, top = 113.4 }, -- cream Neon on the rim's top
			merlons = { size = Vector3.new(4, 2, 2), flats = { 1, 3, 5, 7 } }, -- on the rim's diagonal flats, outer face flush
			spout = { from = 17, to = 23, inFrom = -5, inTo = 1, bottom = 110, top = 112, strip = 2, stripProud = 0.2 },
			head = { from = 23, to = 29, inFrom = -5, inTo = 1, bottom = 104, top = 113 }, -- the pour heads, 6 x 9 x 6
			mouth = { width = 4, bottom = 106, top = 111, proud = 0.2, core = 2, coreBottom = 107, coreTop = 110, coreProud = 0.2 },
			chain = { link = 2, width = 1.2, thick = 0.4 }, -- links alternate 90 degrees; length computed and asserted
			plate = Vector3.new(6, 1, 6), -- the ceiling plates the chains hang from (+119 to +120)
		},
		-- Middle, levels II and I: the twin falls from the pour heads to the lava ring, and their splashes.
		mid = {
			-- the falls: 6 x 6 (critique v002 5), along +-23 to +-29, in -5 to 1 (ring 97 to 103 at the middle), from floor II
			-- into the pour head (their tops are inside the heads: EdgeOK)
			fall = { from = 23, to = 29, inFrom = -5, inTo = 1, bottom = 128 / 3, top = 105 },
			core = { width = 2, proud = 0.2, top = 104 }, -- cream, on the pit face (CutOK)
			bands = { at = { 54, 66, 78, 90 }, height = 1, proud = 0.4, color = "cliff" }, -- crust bands round each fall (CutOK)
			-- the splash at each foot: a lava octagon and a hot octagon (top +44: rule 1) and three ember balls on the lava
			-- (the hot octagon 8 across: 6 would hide inside the 6 x 6 fall); the ember balls half sunk in the lava's top, clear of
			-- the fall by 0.75, { along (mirrored for the east fall), in } from the fall's middle
			splash = { lava = 10, lavaTop = 128 / 3 + 0.8, hot = 8, hotTop = 44, ember = 1.5, embers = { { -4.5, 0 }, { 4.3, 1.3 }, { 0.6, 4.5 } } },
			-- fix round 1: the pour stream from the crucible's foot down to the dam's crest, on the crucible's axis: a Neon column
			-- with a cream core on its pit face (CutOK: the dirt cuts it at level I and II stops; vertical, so the edge rule passes)
			stream = { width = 2, bottom = 128 / 3 + 0.4, top = 101, core = 1, coreProud = 0.2 },
			splashHost = { up = 44.6, out = 4 }, -- the splash emitter's host: `out` in front of the fall's centre
		},
		-- Low, level III's focal point: the Lavafall Dam on the black wall. One straight block (no footing step, no towers;
		-- critique v002 23), its back 2 studs into the shell so no gap shows where the wall turns at the corners; its face
		-- at in = 9 (ring 89 at the middle). Everything on the face is a flat inset 0.2 proud (CutOK).
		low = {
			dam = { from = -20, to = 20, inFrom = 0, inTo = 9, bottom = 0.4, top = 44, color = "damStone" },
			sluices = { at = { -12, 0, 12 }, width = 6, bottom = 0.4, top = 32, proud = 0.2, core = 2, coreProud = 0.2 },
			gates = { width = 8, bottom = 32, top = 40, proud = 0.2, color = "iron" }, -- frames round the mouths
			mouths = { width = 4, bottom = 33, top = 39, proud = 0.2, core = 2, coreBottom = 34, coreTop = 38, coreProud = 0.2 },
			sill = { bottom = 40, top = 41, proud = 0.2, color = "cream" }, -- the bright line across the dam (critique v002 25)
			crest = { bottom = 42, top = 44, proud = 0.2, color = "hot" }, -- the crest's face as a lit band
			wheels = { at = { -18, 18 }, plate = 4, bottom = 34, top = 38, hub = 2, proud = 0.2 },
			-- a pool in front of each sluice on floor I: octagons, tops +0.8 and +1.0 (rule 1: 1.3 or less)
			pools = { out = 5, lava = 10, lavaTop = 0.8, hot = 6, hotTop = 1.0 },
			poolHost = { up = 1.6, out = 5 },
		},
		-- Lights 1 to 4 and 9 (spec 13), { along, up, in } in the lead's frame; every bulb is unseen (Transparency 1)
		lights = {
			{ name = "MoltenTopLight", at = { 0, 115, 0 }, range = 26, brightness = 1.0, color = "lightWarm" },
			{ name = "UnderFootLight", at = { 0, 98, 0 }, range = 28, brightness = 2.0, color = "lightWarm" }, -- level II's look up
			{ name = "PourHeadLightE", at = { -26, 108.5, 2.5 }, range = 20, brightness = 1.2, color = "lightEmber" },
			{ name = "PourHeadLightW", at = { 26, 108.5, 2.5 }, range = 20, brightness = 1.2, color = "lightEmber" },
			{ name = "DamLight", at = { 0, 36, 12 }, range = 30, brightness = 1.8, color = "lightHot" }, -- ring 86, before the mouths
			{ name = "StreamLight", at = { 0, 70, 3 }, range = 24, brightness = 1.2, color = "lightWarm" }, -- fix round 1: lights the stream's middle (light 11 of 12)
		},
		pourHost = { up = 105.4, out = 0.6 }, -- the spark showers' hosts under the mouths, `out` in front of the heads' pit face (emit down)
		moltenHost = { up = 113.6 }, -- the molten top's heat smoke
	},

	-- The Obsidian Crown at 218, ring 111, on the lava ring: levels II and III, right of the animal. Frame Kit.frame(cfg,
	-- 218, 111, band bottom). Seven spikes on a radius of 10, radial (each square turned to face the centre), 0.6 apart at
	-- the inner corners; three tall at the back, four short at the front, a gap at the front for the animal spot.
	crown = {
		angle = 218,
		ring = 111,
		island = { across = 28, bottom = 128 / 3, top = 128 / 3 + 1, color = "obsidian" }, -- ring 97 to 125, top +43.667
		pool = { across = 12, bottom = 128 / 3 + 0.8, top = 128 / 3 + 1.2, color = "lava" }, -- top +43.867
		hotSpot = { across = 4, bottom = 128 / 3 + 1, top = 128 / 3 + 1.3, color = "cream" }, -- top +43.967, CutOK on the pool
		spikes = {
			count = 7,
			radius = 10,
			start = 360 / 14, -- degrees from the frame's +Z (the pit) toward +X; spike k at start + 360 k / count
			size = 6,
			bottom = 128 / 3 + 1,
			tall = { [3] = true, [4] = true, [5] = true }, -- by spike number (1 = start): the three at the back
			-- short: body to +83.667, tip 4 x 4 to +85.667 (both edges in the +83.3 to +86.6 window)
			short = { body = 256 / 3 - 5 / 3, tip = 4, tipTop = 256 / 3 + 1 / 3 },
			-- tall: body to +109.667, tip 4 x 4 to +111.667, point 2 x 2 to +113.667 (every edge at +108 or higher)
			tallSteps = { body = 109 + 2 / 3, tip = 4, tipTop = 111 + 2 / 3, point = 2, pointTop = 113 + 2 / 3 },
			sheen = { width = 2, proud = 0.2, color = "sheen" }, -- on each body's face nearest the pit (CutOK)
		},
		light = { name = "CrownLight", at = { 0, 46, 0 }, range = 26, brightness = 1.4, color = "lightWarm" }, -- light 7
		host = { up = 44.4 },
		spot = { along = 0, out = 12.5 }, -- CrownRim: on the island's top, in the front gap
	},

	-- The Ember Bridge, 146 to 160 on ring 112, over the lava ring: level II's left hero. Its deck is in the +83.3 to
	-- +86.3 window (the world session's ruling R4): two 10 x 10 piers from floor II to +83.333, a deck 8 wide from +83.333
	-- to +85.333 along the chord between the piers' centres and `over` past each, broken in the middle, parapets to
	-- +86.333. Calculated: the deck reads at +75.3 (3.7 degrees up, rows 0.43 to 0.44), +60 (10.7, 0.29 to 0.35) and
	-- +43.7 (17.8, 0.14 to 0.23), at x 0.02 to 0.19. Its frame: origin the chord's middle at the band's bottom, +X from
	-- the pier at 146 to the pier at 160, +Z toward the pit.
	bridge = {
		piers = { 146, 160 },
		ring = 112,
		pier = { size = 10, bottom = 128 / 3, top = 256 / 3 - 2, color = "cliff" },
		deck = { width = 8, bottom = 256 / 3 - 2, top = 256 / 3, over = 4, gap = 6, jag = 2, jagWidth = 5, color = "bridgeStone" },
		parapet = { width = 1, top = 256 / 3 + 1, color = "bridgeStone" }, -- on the deck's main pieces only
		-- ember drips under each broken end: { along from the gap's middle (mirrored for the east end), in }, balls
		-- touching the deck's underside
		drips = { d = 1.5, list = { { 4, -0.5 }, { 4, -2.5 }, { 6, 2.5 } } }, -- for the +X end; the -X end's mirrored through the middle
		light = { name = "BridgeLight", at = { 0, 81, 0 }, range = 22, brightness = 1.3, color = "lightWarm" }, -- light 8
		spot = { along = 11, out = 0 }, -- BridgeDeck: on the east half's deck
	},

	-- Level I's flanks, hung (the Floating folder): the Spare Ladle (228, ring 118) and the cage lantern (152, ring 124).
	ladle = {
		angle = 228,
		ring = 118,
		body = { across = 10, bottom = 102, top = 108, color = "iron" },
		rim = { across = 12, bottom = 108, top = 110, color = "ironLight" },
		lip = { size = Vector3.new(6, 2, 6), from = 4, color = "iron" }, -- the pour lip toward the pit, in 4 to 10, on the rim's level
		ember = 2, -- a ball on the lip's tip
		lugs = { size = 2, top = 113, along = 5 }, -- on the rim's top, +110 to +113
		plate = Vector3.new(4, 1, 4),
		light = { name = "LadleLight", at = { 0, 107, 0 }, range = 18, brightness = 1.0, color = "lightEmber" }, -- light 5
		host = { up = 110.6 },
	},
	lantern = {
		angle = 152,
		ring = 124,
		floor = { size = 6, bottom = 111, height = 1 },
		bars = { size = 1, inset = 2.5, top = 116 }, -- four corner bars on the floor
		bulb = { size = 2, centre = 114 }, -- cream Neon
		cap = { size = 6, bottom = 116, top = 117 },
		plate = Vector3.new(4, 1, 4),
		light = { name = "LanternLight", at = { 0, 114, 0 }, range = 18, brightness = 0.9, color = "lightLantern" }, -- light 6
	},

	-- Wall III, the black wall (ring 96, level III). Flat paint only below the +40.7 window (rule 2): glowNeon cracks 0.4
	-- proud rising from the floor, emberRock drapes 0.4 proud with a crack 0.2 in front, ember studs (balls), six spills
	-- from the lava ring over the lip down to the floor; two basalt colonnades whose tops end in the window; the dam takes
	-- 180 and the 180-ward ends of sides 165 and 195. Cracks: { side angle, x0 (along), top }; drapes: { side angle, along,
	-- width, height } hanging from under the cap.
	wallThree = {
		crack = { width = 1.2, proud = 0.4, jog = 2, steps = { 4, 6, 8 } },
		cracks = {
			{ 0, -2, 38 }, { 15, 3, 30 }, { 30, 2, 38 }, { 45, -5, 30 }, { 60, -6, 34 }, { 75, 3, 30 }, { 90, -1, 38 },
			{ 105, -5, 30 }, { 120, 8, 34 }, { 135, -7, 38 }, { 165, -6, 38 }, { 195, 4, 38 }, { 210, 3, 38 },
			{ 225, -6, 38 }, { 255, 3, 38 }, { 270, 2, 34 }, { 285, -5, 30 }, { 300, -2, 38 }, { 315, -6, 34 },
			{ 330, 3, 30 }, { 345, 0, 38 },
		},
		drape = { proud = 0.4, step = 2, stepIn = 1, crack = 1.2, crackProud = 0.2, stud = 1.5, studIn = 0.5, color = "emberRock" },
		drapes = { { 15, -6, 5, 14 }, { 45, 6, 5, 12 }, { 75, -6, 5, 16 }, { 105, 6, 5, 12 }, { 255, -6, 5, 16 }, { 285, 6, 5, 12 }, { 330, -6, 5, 14 },
			{ 135, 8.5, 5, 14 }, { 210, 9, 5, 12 }, { 225, 0, 5, 16 } }, -- fix round 2: three more in the stop frames' arc (125 to 235), to break the tile
		-- spills: 3 wide, 0.4 proud, a cream core 1 wide 0.2 in front; three pieces each: on the lip's top (ring 94.6 to 98,
		-- +42.667 to +43.067), on the cap's face (ring 95), on the cliff (ring 96) down to the floor
		spill = { width = 3, proud = 0.4, core = 1, coreProud = 0.2, back = 97.5 }, -- back: the lip piece ends on the lava ring's inner edge
		spills = { 63.6, 136.6, 207, 228.6, 266.6, 318.6 },
		-- basalt colonnades on floor I against the wall: { along, width, proud, top }, two rows (proud 4 and 6), 24 wide,
		-- tops in the +40.7 to +43.667 window (rule 2; 43.667 so no level II stop cuts a 4-wide column)
		colonnade = { color = "slag", alt = "basalt", top = "ash", topHeight = 1, seam = { width = 0.8, proud = 0.2, foot = 2, gap = 3 } }, -- fix round 1:
		-- every second column in basalt and a Neon seam up each column's face (flat, 0.2 proud; the two colonnades read as slabs)
		colonnades = {
			{ angle = 150, columns = { { -10, 4, 4, 41 }, { -5, 6, 6, 128 / 3 + 1 }, { 0, 4, 4, 42 }, { 4, 4, 6, 43 }, { 9, 6, 4, 41.5 } } },
			{ angle = 240, columns = { { -9, 6, 4, 41.5 }, { -4, 4, 6, 43 }, { 0, 4, 4, 42 }, { 5, 6, 6, 128 / 3 + 1 }, { 10, 4, 4, 41 } } },
		},
	},

	-- Wall II, the foundry wall (ring 128, level II). Flat straps (0.6 proud) with rivet balls across the seen arc; valve
	-- bays (two iron pipes into the cap, a flat plaque with a wheel and a gauge); vent bays (a plate 0.4 proud with glowing
	-- slots); cracks and drapes elsewhere. Nothing proud ends between +44 and +83.3 (rule 2).
	wallTwo = {
		crack = { width = 1.2, proud = 0.4, jog = 2, steps = { 4, 6, 8 } },
		cracks = {
			{ 0, 6, 80 }, { 15, -4, 74 }, { 30, -6, 80 }, { 45, 3, 74 }, { 60, 6, 80 }, { 75, -3, 74 }, { 90, -6, 80 },
			{ 105, 4, 74 }, { 120, 6, 80 }, { 150, -8, 80 }, { 180, 9, 80 }, { 195, -6, 80 }, { 210, 5, 80 },
			{ 270, -5, 74 }, { 285, 6, 80 }, { 300, -2, 74 }, { 315, -6, 80 }, { 330, 4, 74 },
		},
		drape = { proud = 0.4, step = 2, stepIn = 1, crack = 1.2, crackProud = 0.2, stud = 1.5, studIn = 0.5, color = "emberRock" },
		drapes = { { 0, -8, 6, 16 }, { 30, 8, 6, 14 }, { 60, -7, 6, 18 }, { 90, 7, 6, 14 }, { 120, -7, 6, 16 }, { 285, -7, 6, 16 }, { 315, 8, 6, 14 } },
		straps = { at = { 54, 72 }, height = 1.2, proud = 0.6, width = 32, rivet = 1, rivets = { -10, 0, 10 }, color = "iron", sides = { 150, 165, 180, 195, 210, 225, 255 } },
		valveBays = {
			at = { 135, 237, 345 },
			pipe = { size = 4, along = 5, bottom = 128 / 3, top = 256 / 3 }, -- into the cap; tops flush with floor III
			bands = { at = { 56, 70 }, height = 1, proud = 0.2, color = "ironLight" }, -- round each pipe (CutOK)
			plaque = { width = 6, bottom = 60, top = 68, proud = 0.4, color = "iron" },
			wheel = { size = 4, bottom = 61, top = 65, proud = 0.2, color = "ironLight" },
			gauge = { size = 2, bottom = 65.5, top = 67.5, proud = 0.2, color = "ash" },
			width = 14, -- for fits()
		},
		ventBays = {
			at = { 168, 225 },
			plate = { width = 8, bottom = 57, top = 67, proud = 0.4, color = "iron" },
			slots = { width = 6, height = 1, at = { 59, 61.5, 64 }, proud = 0.2 },
		},
	},

	-- Alcoves (Biome.alcove: a recess, a ledge, an arch, and its animal spot). Two only (critique v002 3 and 22): wall III
	-- at 120 (ledge top +1.0: rule 1) and wall II at 255 (ledge top +43.667). Recess 0.4 and arch 0.6 proud: flat.
	alcove = {
		recess = Vector3.new(8, 7, 0.4),
		ledge = Vector3.new(9.4, 1, 3.2),
		arch = Vector3.new(9.4, 1.4, 0.6),
		spot = Vector3.new(3, 0.3, 3),
		archColor = "ironLight",
		spotColor = "pop",
	},
	alcoves = { { 3, 120 }, { 2, 255 } }, -- { wall: 3 = III, 2 = II; angle }
	alcoveLedge = { 1, 128 / 3 + 1 }, -- the ledges' tops on wall III and wall II
	-- The other nine animal spots (11 in all; WorldChecks wants 8 to 12): pads of alcove.spot in alcove.spotColor.
	-- Cinder (floor I), each 8 or more studs off the yards and the dam's pools; the spire field (floor III), between
	-- spires; LavaIsle on its island; CrownRim and BridgeDeck are placed with their heroes.
	spots = {
		{ name = "CinderEast", angle = 160, ring = 78, floor = 1 },
		{ name = "CinderWest", angle = 205, ring = 76, floor = 1 },
		{ name = "CinderNorth", angle = 330, ring = 80, floor = 1 },
		{ name = "SpireEast", angle = 165, ring = 144, floor = 3 },
		{ name = "SpireWest", angle = 240, ring = 144, floor = 3 },
		{ name = "SpireNorth", angle = 20, ring = 144, floor = 3 },
	},
	isle = { angle = 250, ring = 112, across = 10, top = 44, color = "slag" }, -- LavaIsle: top +44 (rule 1)

	-- The spire field on floor III. One 8 x 8 body from the floor to +109.333 (no step ledge in +86.6 to +108: rule 1),
	-- then 6 x 6 to +111.333, 4 x 4 to +113.333 and a 2 x 2 point to +115.333 ("low", "ball": with an ember ball to
	-- +116.833) or +117.333 ("tall"). Each turned to face the axis. 26 in all, 14 in 140 to 250; at least 14 apart (centre
	-- to centre), 9 from the spots, 13 from the stacks (calculated). { angle, ring, kind }.
	spireField = {
		color = "spire", -- fix round 2 (was the palette's cliff)
		body = 8,
		bodyTop = 109 + 1 / 3,
		steps = { { 6, 111 + 1 / 3 }, { 4, 113 + 1 / 3 } }, -- { size, top }
		point = 2,
		pointTop = { low = 115 + 1 / 3, ball = 115 + 1 / 3, tall = 117 + 1 / 3 },
		ball = 1.5,
		glowTip = { low = true, tall = true }, -- fix round 1: these kinds' points are oreNeon (the council read the spires as plain slabs)
		spires = {
			{ 23, 138, "ball" }, { 39, 150, "tall" }, { 56, 142, "low" }, { 66, 146, "ball" }, { 77, 154, "tall" }, { 89, 134, "low" },
			{ 103, 150, "ball" }, { 114, 146, "tall" }, { 142, 134, "low" }, { 158, 138, "ball" }, { 164, 154, "tall" }, { 180, 146, "low" },
			{ 185, 134, "ball" }, { 197, 142, "tall" }, { 203, 134, "low" }, { 210, 154, "ball" }, { 213, 138, "tall" }, { 221, 134, "low" },
			{ 225, 150, "ball" }, { 228, 134, "tall" }, { 237, 134, "low" }, { 249, 142, "ball" }, { 255, 142, "tall" }, { 268, 134, "low" },
			{ 274, 150, "ball" }, { 307, 150, "tall" },
		},
		-- smoke stacks: 6 x 6 to +109.333 under an 8 x 8 ash cap to +111.333; a smoke emitter on each cap
		stacks = { { 150, 146 }, { 190, 144 }, { 232, 146 }, { 300, 144 } },
		stack = { body = 6, top = 109 + 1 / 3, cap = 8, capTop = 111 + 1 / 3, host = 112 },
	},

	-- The lava ring on floor II: plain lava panels from ring 97.5 to 127 (0.4 thick, under the deepest level II stop),
	-- glowNeon veins 0.2 proud, cliff-coloured crust plates 0.3 proud (under the splash's lava top: no shared plane), lava
	-- bubbles (balls, half sunk). Veins: per side a zigzag radial, along, radial; plates and bubbles placed by the seed.
	lava = {
		inner = 97.5,
		outer = 127,
		rise = 0.4,
		vein = { width = 2, proud = 0.2, rings = { 100, 108, 118 }, jog = 5, from = -8, to = 3 },
		plates = { count = 30, proud = 0.3, size = { 4, 8 }, rings = { 104, 120 }, color = "cliff" }, -- centres: a plate stays on the lava
		bubbles = { count = 20, d = { 1.2, 2.4 }, rings = { 99, 125 }, color = "hot" },
		hosts = { { 153, 104 }, { 205, 104 }, { 235, 104 }, { 262, 104 } }, -- lava embers (emit up), at +43.6
		hostUp = 43.6,
	},

	-- The ceiling (the Floating folder). Nothing in 165 to 195 inside ring 115 (the crucible's column). Calculated:
	-- every piece clears every other high piece (the crucible, the pour heads, the ladle, the lantern, the crown's tall
	-- spikes, the spires, the stacks, the landing) by 4.8 studs or more.
	ceiling = {
		-- fissures: glowNeon 1.2 wide, 0.4 thick under the slab, ash crust plates 0.6 thick along both sides (shorter than
		-- their run, so the corners stay lit), ember drips (balls) touching the fissure; points { along, in } in the frame
		-- Kit.frame(cfg, angle, ring, ceiling), the runs between them
		fissure = { width = 1.2, thick = 0.4, plate = 2, plateThick = 0.6, plateTrim = 2.6, drip = 1.5, drips = 3 },
		fissures = {
			{ angle = 150, ring = 142, points = { { -9, 2 }, { -2, 2 }, { -2, -2 }, { 5, -2 }, { 5, 1 }, { 10, 1 } } },
			{ angle = 175, ring = 140, points = { { -8, -2 }, { 0, -2 }, { 0, 2 }, { 9, 2 } } },
			{ angle = 215, ring = 142, points = { { -10, 1 }, { -3, 1 }, { -3, -3 }, { 4, -3 }, { 4, 0 }, { 9, 0 } } },
			{ angle = 245, ring = 140, points = { { -9, -1 }, { 0, -1 }, { 0, 3 }, { 8, 3 } } },
			{ angle = 110, ring = 140, points = { { -8, 2 }, { 1, 2 }, { 1, -2 }, { 9, -2 } } },
			{ angle = 290, ring = 140, points = { { -9, 0 }, { -1, 0 }, { -1, 3 }, { 8, 3 } } },
		},
		-- stalactites: 10 x 10 (+120 to +116), 8 x 8 (to +112), 6 x 6 to the tip, a glowNeon plate under the tip and an
		-- oreNeon ball under the plate (the hung chunks of v002 became these; critique v002 14). { angle, ring, tip }
		stalactite = { steps = { { 10, 116 }, { 8, 112 } }, last = 6, glow = 0.4, ball = 3 },
		stalactites = {
			{ 128, 106, 108 }, { 140, 112, 106 }, { 150, 100, 108 }, { 205, 110, 106 }, { 240, 104, 108 }, { 255, 112, 106 },
			{ 60, 108, 106 }, { 100, 110, 108 }, { 310, 104, 106 }, { 330, 110, 108 },
		},
		-- heavy chains from ceiling plates to iron counterweights at +107 to +111 (no hooks): { angle, ring }
		weight = { size = Vector3.new(6, 4, 6), bottom = 107 },
		chains = { { 145, 122 }, { 200, 122 }, { 248, 120 }, { 300, 118 } },
		plate = Vector3.new(6, 1, 6),
		smoke = { up = 110, list = { { 160, 128 }, { 235, 130 }, { 290, 128 } } }, -- slow dark sheets (the bible's ash clouds)
		ash = { up = 116, list = { { 175, 128 }, { 225, 128 } } }, -- pale flakes falling over the seen arc
	},

	-- The floor I kit (ReplicatedStorage.WorldKit.EmberCore, round rows as Biome05's) and its groups. Everything flat: tops
	-- at most 0.6 over the floor (+1.0; rule 1). Every part is 0.6 or less thick, so propOverlaps leaves the groups alone.
	kit = {
		VentPlate = {
			{ "Plate", "box", 8, 0.4, 8, 0, 0, 0, "iron" },
			{ "Slot", "box", 5, 0.2, 1.2, 0, 0.4, -2, "glowNeon", { neon = true } },
			{ "Slot", "box", 5, 0.2, 1.2, 0, 0.4, 0, "glowNeon", { neon = true } },
			{ "Slot", "box", 5, 0.2, 1.2, 0, 0.4, 2, "glowNeon", { neon = true } },
		},
		CinderPatch = {
			{ "Patch", "box", 12, 0.2, 8, 0, 0, 0, "slag" },
			{ "Crack", "box", 1.2, 0.2, 6, -2, 0.2, 0, "glowNeon", { neon = true } },
			{ "Crack", "box", 4, 0.2, 1.2, 0.6, 0.2, 2.4, "glowNeon", { neon = true } },
		},
		SlagPool = {
			{ "Rim", "box", 12, 0.2, 12, 0, 0, 0, "slag" },
			{ "Lava", "box", 9, 0.2, 9, 0, 0.2, 0, "lava" },
			{ "Hot", "box", 4, 0.2, 4, 0, 0.4, 0, "glowNeon", { neon = true } },
		},
	},
	groups = {
		VentYard = { { "VentPlate", 0, 0, 0, 1 }, { "CinderPatch", 11, 2, 15, 1 } },
		PoolCorner = { { "SlagPool", 0, 0, 0, 1 }, { "CinderPatch", -13, -1, -20, 1 } },
	},
	placements = {
		{ "VentYard", 140, 80, 1 }, { "VentYard", 228, 80, 1 }, { "VentYard", 300, 80, 1 }, { "VentYard", 45, 80, 1 },
		{ "PoolCorner", 110, 82, 1 }, { "PoolCorner", 255, 82, 1 },
	},
	vents = { { 140, 80 }, { 228, 80 } }, -- spark emitters over two of the vent plates, at +1.4
	ventUp = 1.4,

	-- Particles (Biome.emitter; built-in sprites only): 25 emitters (critique v002 18; the cap is 40). colors = { at birth,
	-- at death }. Every end size 0.8 or more. Rising smoke is asserted to end smokeClear under the ceiling.
	texture = { smoke = "rbxasset://textures/particles/smoke_main.dds", sparkle = "rbxasset://textures/particles/sparkles_main.dds" },
	host = 1, -- the unseen host cube of an emitter that has no part of its own
	particles = {
		lavaEmbers = { rate = 6, lifetime = { 1.5, 2.5 }, speed = { 8, 12 }, size = { 1.2, 0.8 }, transparency = { 0.1, 0.5 }, fade = 0.15, spread = 20, accel = Vector3.new(0, 2, 0), emission = 1, sizeJitter = 0.2, colors = { "glow", "pop" } },
		crownEmbers = { rate = 4, lifetime = { 1.5, 2.5 }, speed = { 6, 10 }, size = { 1.2, 0.8 }, transparency = { 0.1, 0.5 }, fade = 0.15, spread = 25, emission = 1, sizeJitter = 0.2, colors = { "glow", "pop" } },
		splash = { rate = 10, lifetime = { 0.5, 1 }, speed = { 6, 10 }, size = { 1, 0.8 }, transparency = { 0.1, 0.5 }, fade = 0.15, spread = 60, accel = Vector3.new(0, -20, 0), emission = 0.6, colors = { "cream", "glow" } },
		pourSparks = { rate = 12, lifetime = { 0.4, 0.8 }, speed = { 4, 8 }, size = { 0.9, 0.8 }, transparency = { 0.1, 0.4 }, fade = 0.1, spread = 30, accel = Vector3.new(0, -30, 0), emission = 0.8, colors = { "cream", "glow" } },
		moltenSmoke = { rate = 2, lifetime = { 1, 1.4 }, speed = { 0.5, 1 }, size = { 1, 1.6 }, transparency = { 0.6, 0.9 }, fade = 0.3, spread = 30, colors = { "smoke", "smoke" } },
		stackSmoke = { rate = 3, lifetime = { 2, 2.5 }, speed = { 0.8, 1 }, size = { 2, 3 }, transparency = { 0.4, 0.85 }, fade = 0.25, spread = 25, colors = { "smoke", "smoke" } },
		ceilingSmoke = { rate = 1.5, lifetime = { 3, 4 }, speed = { 0.3, 0.5 }, size = { 6, 8 }, transparency = { 0.55, 0.85 }, fade = 0.3, spread = 180, colors = { "smoke", "smoke" } },
		ashFall = { rate = 4, lifetime = { 5, 7 }, speed = { 2, 3 }, size = { 0.8, 0.8 }, transparency = { 0.2, 0.6 }, fade = 0.2, spread = 60, colors = { "ash", "ash" } },
		ventSparks = { rate = 6, lifetime = { 1, 1.5 }, speed = { 6, 10 }, size = { 1, 0.8 }, transparency = { 0.1, 0.5 }, fade = 0.15, spread = 25, emission = 1, colors = { "glow", "pop" } },
		ladleSmoke = { rate = 2, lifetime = { 1.5, 2 }, speed = { 1, 1.5 }, size = { 1.5, 2.5 }, transparency = { 0.55, 0.9 }, fade = 0.25, spread = 25, colors = { "smoke", "smoke" } },
	},
	-- Lights: lead.lights (5), crown.light, bridge.light, ladle.light and lantern.light: 9, all on the lead and the heroes
	-- (rule 7), and the landing's: 10 of the brief's 12, two spare for the council's fix round (critique v002 9).
}
