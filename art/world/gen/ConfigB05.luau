--!strict
-- Config.B05, Sudsy Springs: biome 5's part of WorldConfig (WorldConfig requires this module as Config.B05; its banner
-- comment sits in WorldConfig.luau). The design is research/phase3/b05_sudsy_springs_spec_v002.md; every stud and colour
-- of Biome05 comes from here, the shell's from WorldConfig.Shared, the palette from BiomePalette[5].
-- Units: heights are band studs above the band's bottom (world y = band bottom + height) unless a key says otherwise;
-- rings are studs from the pit's axis; angles as everywhere (0 = north, clockwise). In a frame on a wall or in the lead's
-- frame, "along" is studs clockwise (+X of Kit.frame), "out" or "in" is studs toward the pit (+Z), "up" is +Y.
-- Round rows (kit, wall sets): { name, shape, a, b, c, x, y, z, colour key, options }. shape "box": a x b x c, (x, z) its
-- centre, y its bottom; "ball": diameter a, (x, z) its centre, y its bottom; "cyl": length a along its axis, diameter b,
-- options.axis "y" (upright, the default), "x" or "z", (x, z) its centre, y its bottom. options: neon = true; cutOK = true
-- (a flat or attached detail that B5.cutRisks skips: roll ends, soap ends).
-- The views this biome is built for are the Shovel Drop's (src/Client/Controllers/DropController.luau, read only): the
-- fall 10 above the shovel, 14 north of the axis, 37.6 degrees down; the stop pose looking south at the animal 3.2 north
-- of the axis. The client draws dirt at the stop height out to the first wall (Shared/GroundFill), so the seen arc is
-- about 110 to 230 degrees and the lead is built in three sections, one per level.
-- Status: reviewed, not run (2026-12-02): CP3b. Built and checked 2026-12-05 (the sample, council 5.8).
-- Fix round 1 (2026-12-05, Max: "Yes, tilt and fix"; research/phase3/b05_sample_council_v001.md): the crown comes
-- forward and the foam reaches the ceiling (lead.front, lead.ceilingFoam), so the lead fills the level I stops' slot;
-- the bath bombs are plain violet with a white glint (Neon violet rendered hot pink); the drain's light is golden and
-- shorter, and the soap bars behind it are white and mint (lilac under it read pink); wall III is a darker mint
-- (cliffColors), a warm light under the tub, thicker steam; two higher wall II groups and two more gallery towel
-- stacks for the level II stops. The old values are in versions/ConfigB05_pre_fix1_2026-12-05.luau.

return {
	index = 5,
	key = "SudsySprings",
	name = "Sudsy Springs",
	folder = "B05_SudsySprings",
	seed = 505, -- picks nothing yet (every placement is listed); kept for the framework's Seed attribute
	strongTile = false, -- the soft tile, for a bright wall (BiomePalette[5].tile = "soft")
	ceilingTile = true, -- the slab's underside carries our tile
	-- The three floors on the level lines (Max: terraces at +0, +42.667 and +85.333). The deck is +0.4, not 0: BiomeBuild
	-- hangs each cap under its floor, and at 0 the deck's top would share the bottom cap's top plane (world -656) and
	-- z-fight; 0.4 is always under the stop's dirt (the deepest stop's dirt is at +0.97). Its cap reaches 3.6 studs into
	-- the band below, unseen (inside the bottom cap now, biome 6's trim and slab later).
	terraces = {
		{ floor = 0.4, inner = 64, outer = 128 }, -- the pool deck, level III's floor
		{ floor = 128 / 3, inner = 128, outer = 144 }, -- the bath shelf, on line II/III; its cliff is wall III, the soap steps
		{ floor = 256 / 3, inner = 144, outer = 160 }, -- the tile gallery, on line I/II; its cliff is wall II, the tile wall
	},
	-- Calm deck-mint tops with our tile, a soft white lip on every pit edge (the level marks), and a 1-stud ledge shade
	-- under each, so every ledge reads as a step. The lip is softWhite, not the cap: under the preset its top stays under
	-- the bloom line (spec v002 5.6), so only the foam's tops bloom.
	capTop = "back3",
	capLip = 2,
	capTopTile = { 1, 2, 3 },
	capLipColor = "softWhite",
	ledgeShade = { height = 1, color = "ledgeShade" },
	-- fix round 1: wall III (terrace 2's cliff, the soap steps) a darker mint than walls II and I, so the lowest level has
	-- its own look (council: "a darker mint low down"); BiomeBuild reads cliffColors[terrace]
	cliffColors = { [2] = "cliffLow" },
	landingColors = { deck = "back3", trim = "softWhite", post = "teal", rail = "softWhite" },
	-- the backdrop on ring 160: one tiled mint band from the ceiling down to the gallery (104 / 3 = 120 - 256 / 3); the
	-- arcade is its relief
	backdrop = { ring = 160, bands = { { 104 / 3, "cliff", tile = true } } },
	trim = { { 2, "softWhite" }, { 4, "cliff", tile = true }, { 2, "back3" } }, -- under the client's crust in every drop
	nameSides = { 6, 12, 18 },
	wallMargin = 0.5, -- every wall piece ends this far inside its flat side's corner (fits(), as Biome04)
	-- The Shovel Drop's numbers this biome is designed for (GameConfig.Drop.reach intoStuds 10, Dive.denMargin 1, the
	-- level lines; Shared/GroundFill thin parts under 6): the stop heights per level, the dirt's reach (the first wall at
	-- that height), and where each cliff stands { ring, from, to }. Read by B5.cutRisks only.
	drop = {
		stops = { { 1, 128 / 3 - 10 }, { 128 / 3 + 1, 256 / 3 - 10 }, { 256 / 3 + 1, 110 } }, -- exact: the floors are 128 / 3 and 256 / 3
		reach = { 128, 144, 160 },
		thin = 6,
		wallGap = 3,
		walls = { { 128, 0, 128 / 3 }, { 144, 128 / 3, 256 / 3 }, { 160, 256 / 3, 120 } },
	},
	hangFloor = 111, -- the lowest point of anything hung from the ceiling: the highest stop is +110
	colors = {
		ceiling = Color3.fromRGB(134, 227, 184), -- the wall's mint (the palette's cliff), tiled
		plate = Color3.fromRGB(224, 236, 231), -- the name plates: softWhite (under the crust in the drop)
		plateText = Color3.fromRGB(63, 146, 120), -- teal
		-- every white that is not foam: lips, rims, bottles, the tap, the arches' piers and mouldings, ledges, shower heads.
		-- Oklab L 0.94, luminance 0.82: its top face renders about 1.45 under the preset, under the bloom line (1.5); the
		-- foam (the palette's cap, 1.67) is the only light top that blooms
		softWhite = Color3.fromRGB(224, 236, 231),
		paleLilac = Color3.fromRGB(229, 214, 249), -- the bible's pale lilac, the accent's hue: L 0.899, C 0.050; 0.135 from Crystal Falls' accent
		foamShade = Color3.fromRGB(210, 204, 232), -- replaces the bible's lilac #D0AAFC (it is Crystal Falls' accent #C9A6FF, 0.017 apart): L 0.859, C 0.039, 0.114 from it
		water = Color3.fromRGB(212, 245, 231), -- the falls and the stream (vertical faces: no bloom): L 0.943
		poolWater = Color3.fromRGB(200, 240, 224), -- the pools' water tops: L 0.92, top 1.43 under the bloom line
		ledgeShade = Color3.fromRGB(93, 181, 146), -- the 1-stud band under every lip, the portholes' recesses: L 0.708
		teal = Color3.fromRGB(63, 146, 120), -- the bible's deep teal, the wall's hue: L 0.601 (the big shower head, the drain's grate)
		glowPlain = Color3.fromRGB(230, 255, 245), -- the glow as a plain part (the falls' cores, the shower holes): vertical or under faces, no bloom
		-- the drain's and the tub's light only: never a part. Fix round 1: golden, was (255, 170, 110), which turned the
		-- lilac soap bar behind the drain pink (Blossom Valley's colour)
		warmLight = Color3.fromRGB(255, 190, 115),
		cliffLow = Color3.fromRGB(110, 206, 166), -- fix round 1: wall III's darker mint, between the cliff (134, 227, 184) and ledgeShade
		steamWarm = Color3.fromRGB(255, 214, 180), -- was the drain's steam at birth; unused since fix round 1 (it read as a beige stain), kept for the record
	},
	-- The streaming of the drop (the world session, 2026-12-02): the lead and the three heroes only are Atomic models.
	atomic = { OverflowingTub = true, BottleHuddle = true, BigTap = true, GreatPlug = true },

	-- The lead, the Overflowing Tub, at 180 on ring 110. Its frame is Kit.frame(cfg, angle, ring, band bottom): along
	-- clockwise (west at the south), up band studs, in toward the pit. Every part carries Element = "lead" and Section =
	-- "low" | "mid" | "high" (one section per level).
	lead = {
		angle = 180, -- BiomeReveal reads lead.angle
		ring = 110,
		feet = { { -20, 5, -9 }, { 20, 5, -9 }, { -20, 5, 9 }, { 20, 5, 9 } }, -- ball feet, d `foot`, sunk 0.4 into the deck
		foot = 10,
		body = { bottom = 8, top = 34, length = 32, width = 24 }, -- a box 32 x 26 x 24 between two upright cylinders d 24 at along +-16: 56 x 24
		rim = { bottom = 32, top = 38, width = 26, roll = 6, rollRadius = 13, endSegments = 4 }, -- a flat white top and rolled edges
		-- the heap: { along, up, in, diameter }, all in the palette's cap white (the lightest mass in the hall)
		low = { { 0, 44, -1, 34 }, { 19, 41, 2, 26 }, { -19, 42, -2, 26 }, { 30, 30, 6, 14 }, { -30, 31, -4, 14 }, { 6, 33, 14, 16 }, { -11, 31, 15, 12 } },
		drips = { { 6, 24, 12.5, 10 }, { 7, 16, 11.5, 8 }, { -11, 23, 12.5, 8 }, { -24, 26, 11.5, 6 }, { 24, 22, 11, 8 } }, -- half sunk in the tub's front
		spill = { { 32, 3, 12, 12 }, { -20, 3, 18, 12 }, { -4, 3, 22, 12 }, { 14, 2, 20, 10 } }, -- domes on the deck, lowest point above -3.6 (the deck cap's bottom)
		mid = { { 0, 66, -9, 38 }, { 19, 60, -6, 28 }, { -19, 61, -10, 28 }, { 11, 78, -14, 26 }, { -13, 79, -16, 24 }, { 25, 51, -12, 18 }, { -25, 50, -14, 16 } },
		high = { { 0, 93, -18, 28 }, { 10, 100, -20, 20 }, { -9, 102, -19, 20 }, { 0, 106, -18, 20 } }, -- the crown's top at +116
		-- foamShade crease balls on the pit side where two lobes meet (critique 5): { along, up, in, diameter, section }
		crease = { { 0, 58, 6, 14, "mid" }, { -14, 50, 8, 12, "low" }, { 14, 50, 7, 12, "low" }, { 0, 86, -6, 12, "high" } },
		-- fix round 1: the high bubble moved from { -6, 98, -5.5 } (inside the new front ball) to its pit-side face
		bubbles = { { 6, 70, 9.5, 4, "mid" }, { 25, 64, 6, 4, "mid" }, { -24, 66, 2, 6, "mid" }, { -8, 104, 8.5, 4, "high" }, { 8, 52, 13, 4, "low" }, { -12, 40, 12, 4, "low" } },
		-- Fix round 1: the crown's front, 16 studs nearer the pit than the crown, so at a level I stop (+86.3 to +110) the
		-- lead is the biggest white mass in the slot between the dirt and the ceiling: { along, up, in, diameter }, all
		-- "high". The middle ball sits on the mid lobes (its bottom +87, their tops +85 to +91).
		front = { { 0, 100, -2, 26 }, { 16, 96, -1, 20 }, { -16, 97, 0, 20 }, { 27, 92, -3, 14 }, { -27, 93, -4, 14 } },
		-- Fix round 1: the foam reaches the ceiling (the bible: "a heap of white foam balls that reaches the ceiling"),
		-- spreading along it: { along, in, diameter }, each ball's top `ceilingSink` into the slab (as the foam puffs'), so
		-- the centre is ceiling + ceilingSink - diameter / 2. Behind the front (in -12 to -18), over the crown. Its spread
		-- (along +-37, about 163 to 197 degrees) stays clear of the skylights at 160 and 200 (ring 146) and the shower heads
		-- at 162 and 198 (ring 86).
		ceilingFoam = { { 0, -14, 22 }, { 16, -12, 16 }, { -16, -14, 16 }, { 28, -16, 12 }, { -28, -15, 12 }, { 37, -18, 8 }, { -37, -18, 8 } },
		ceilingSink = 0.2,
		-- the three bath bombs, plain violet since fix round 1 (as Neon they rendered hot pink, Blossom Valley's colour; every
		-- council seat flagged it), each with a white glint ball (bombGlint) on its upper pit-side face, which blooms: the
		-- crown's on the front ball's pit face (+104 to +114, level I; it was { 0, 113, -18 }, now inside the ceiling foam),
		-- the middle one (+78, level II), and the low one on the east low lobe (+49.5 to +53.5)
		bombs = { { 0, 109, 9, 10, "high" }, { 11, 78, -1.5, 8, "mid" }, { -25.2, 49.5, 5.5, 8, "low" } },
		-- the glint: diameter `size` x the bomb's, its centre `out` x the bomb's radius from the bomb's centre along `dir`
		-- (lead frame: along, up, in), so about a third of it stands proud
		bombGlint = { size = 0.3, out = 0.9, dir = Vector3.new(-0.3, 0.6, 0.75), color = "cap" },
		lights = { { bomb = 1, range = 16, brightness = 1, color = "pop" }, { bomb = 3, range = 24, brightness = 0.6, color = "glow" } },
		-- fix round 1: a warm light under the tub (council: "a warm light under the tub"), its bulb inside the body's
		-- bottom; it washes the deck, the feet, the spill domes and the low lobes' undersides. Uncalibrated.
		underLight = { up = 9, range = 26, brightness = 1.2 },
		-- unseen emitter hosts on the heap's pit-side faces (low, mid, crown), each 1 to 2 studs outside the nearest ball,
		-- so the bubbles rise up the faces the cameras see; and the foam steam's host over the front ball (fix round 1:
		-- the crown host moved from { 4, 100, -5 } and the steam host from { -9, 112.5, -19 }, both inside new foam)
		bubbleHosts = { { 0, 50, 16 }, { -8, 72, 8 }, { 4, 104, 12 } },
		steamHost = { -6, 114, 2 },
		-- fix round 1: steam off the tub's rim in front of the heap (poolSteam), seen in the fall and the level III stops
		tubSteamHost = { -2, 39, 16 }, -- just outside the rim's front roll, clear of the low lobes
	},

	-- The Bottle Huddle (left of the lead, on the shelf). A standing bottle: a body cylinder from the shelf to
	-- height - capRise, a shoulder ball on it, a neck, a dome cap or a pump head, a mint label on its front.
	huddle = {
		ring = 136,
		body = 14,
		capRise = 17, -- from the shoulder's centre to the bottle's top
		neck = { d = 6, from = 5, height = 6 }, -- above the shoulder's centre
		dome = { d = 8, at = 13 }, -- the dome cap's centre above the shoulder's centre
		-- the pump head 6 wide (B1's spans the level I stops +94.7 to +98.7, B5's the level II stop +75.3: 6 across, so the
		-- dirt cuts it as a block, not a sliver) and a ball nozzle d `nozzle` on its front
		pump = { size = Vector3.new(6, 4, 6), at = 11, nozzle = 4 },
		label = { d = 10, proud = 0.6, at = 0.45 }, -- on the body's front, `at` of the body's height
		bottles = {
			{ angle = 134, height = 58, color = "softWhite", cap = "pump", capColor = "pop" }, -- the one white bottle, the farthest from the heap
			{ angle = 140, height = 46, color = "pop", cap = "dome", capColor = "softWhite" },
			{ angle = 152, height = 52, color = "paleLilac", cap = "dome", capColor = "softWhite" },
			{ angle = 158, height = 38, color = "paleLilac", cap = "pump", capColor = "pop" },
		},
		-- the tipped bottle, lying radially: its base against wall II, its shoulder at the shelf's lip, its neck over it
		tipped = { angle = 146, base = 143, shoulder = 133, neckFrom = 129, mouth = 123, neck = 6, color = "pop" },
		soapFall = { width = 10, thickness = 2, out = 4, top = 46.6 }, -- on wall III's face, its middle `out` from the face (ring 124)
		puddle = { ring = 118, d = 16, thickness = 1 },
		soapBubbles = { { -4, 6 }, { 3, 4 } }, -- { along, diameter } on the puddle
		light = { range = 24, brightness = 0.5 }, -- its bulb inside the violet bottle's dome cap
	},

	-- The Big Tap in the arch on side 210, at 206 (left of the phone's luck card, which begins at about 212 degrees),
	-- and its cascade down all three levels. Frames are Biome.onWall frames on each wall at `angle`; "out" is studs from
	-- that wall's face.
	tap = {
		angle = 206,
		y = 105, -- the body's axis: the handle stems then run +110 to +112, over the highest stop (+110); handle tops +118
		flange = { d = 14, from = 2.8, to = 3.2 }, -- in front of the arch's piers (2.8 proud) and opening (2.6)
		body = { d = 10, to = 10.2 }, -- from the flange's face to 10.2 out (ring 149.8), inside the spout's elbow ball
		-- the west ball's edge at 208.6 degrees. On a phone with a 4-stud animal its middle sits on the luck card's left
		-- edge (x 0.69 to 0.70) at the stops +86.3 to +59.5, so the violet ball is the east one (colors[1] is along -4)
		handles = { along = 4, out = 6, stem = { d = 2, height = 2 }, ball = 6, colors = { "pop", "cliff" } },
		spout = { out = 11, elbow = 8, d = 8, mouth = 97 }, -- over the basin's middle, so the stream and its core land in the water
		stream = { width = 6, depth = 4, core = 2, coreProud = 0.4 }, -- the core strip coreProud in front of the stream
		-- A pool is a white rim cylinder `rim` tall and a water cylinder (d - rim) `water` tall inside it: the water stands
		-- 0.2 over the rim, so its top shows inside a white ring (a solid rim would hide a lower water disc).
		-- on the gallery, ring 149: its front at the gallery cap's front edge (ring 143), its back 2.4 clear of the arch's opening
		basin = { out = 11, d = 12, rim = 2, water = 2.2, foam = { { -3, 6 }, { 2, 6 }, { 0, 6 } } },
		-- Each fall runs from its floor (behind its pool's rim) to lipGap under its lip's top (no shared plane); its core
		-- strip stands coreProud in front of it.
		fall = { width = 12, thickness = 2, core = 4, coreProud = 0.4, lipGap = 0.2 },
		fallFoam = { up = 0.2, out = 2 }, -- the foam balls' centres over each fall's top (level with the lip) and out from the wall
		shelfPool = { out = 7, d = 14, rim = 2, water = 2.2 }, -- ring 137: its back touches wall II, so the fall drops into it
		deckPool = { out = 9, d = 18, rim = 2, water = 2.2 }, -- ring 119: its back touches wall III; 6.9 clear of the tub's west spill
		foam = 8, -- the foam balls at each fall's top and in the shelf pool
		foamAlong = { -4, 0, 4 },
		domes = { { -4, 10 }, { 4, 8 }, { 0, 12 } }, -- the deck pool's bubble domes { along, diameter }
		domeUp = 2.4, -- the domes' centres over the deck's top: the d 12 dome's lowest point stays above -3.6 (the deck cap's bottom)
		hostUp = 1, -- the steam and splash hosts' height over the water
		lights = { shelfPool = { range = 22, brightness = 0.7 }, basin = { range = 18, brightness = 0.6 } },
	},

	-- The Great Plug (left of the lead, low), tilted beside its drain, and the drain with the biome's one warm note.
	plug = {
		angle = 156,
		ring = 104,
		tilt = 15, -- degrees, leaning outward; its lowest rim edge on the deck
		lower = { d = 24, height = 10 },
		upper = { d = 20, height = 8 },
		-- a chunky handle: two balls d `ball`, `gap` apart, on the top, and a bar d 6 through their tops (6 across, so a
		-- level III stop's dirt cuts it as a block, not a sliver)
		handle = { ball = 6, gap = 8, bar = { d = 6, length = 14 } },
		chain = { d = 2, step = 2.4, sag = 4 }, -- balls on the deck from the plug's foot to the drain's rim, in a slack curve
	},
	drain = {
		angle = 134,
		ring = 106, -- out from the soap fall, 5 clear of the soap bars and the puddle (critique 6)
		rim = { d = 26, height = 1.2 },
		grate = { d = 20, height = 1.6 }, -- taller than the rim, so the teal grate shows inside the white ring
		holes = { d = 2, radius = 6, count = 6, height = 0.2 }, -- six round holes round one in the middle, 0.2 proud of the grate
		-- its bulb inside the grate. Range 40 (critique 6 asked 30): the soap steps behind the steam are 22 studs out, and at
		-- range 40 the warm wash reaches their face up to about +34, over the dirt of every level III stop. Uncalibrated.
		-- fix round 1: range 32, was 40: the soap fall (30 studs off) no longer takes the warm wash, which turned its violet
		-- magenta; the soap steps behind the drain (22 off) still do. Uncalibrated.
		light = { up = 0.6, range = 32, brightness = 1.8 },
	},

	-- Wall III, the soap steps: two courses of giant rounded soap bars on the seen sides (Biome.onWall at each side's
	-- middle, `stagger` along), and short bars right of the two falls.
	soapWall = {
		sides = { 105, 135, 225, 255 },
		short = { { 150, 6 }, { 210, 10 } }, -- { side, along }
		courses = { 16, 28 }, -- the bars' bottoms
		bar = Vector3.new(14, 10, 4), -- the box between the rounded ends (end cylinders d = bar.Y, bar.Z deep): 24 long in all
		shortBar = 2, -- the short bars' box: 12 long in all
		stagger = 4,
		colors = { "paleLilac", "back3" },
		-- fix round 1: the side behind the drain (its warm light) has no lilac: under the light lilac read pink
		colorsBySide = { [135] = { "softWhite", "back3" } },
	},

	-- Wall I, the arcade: one arch at the middle of every side of the backdrop. { diameter or width, proud, along }.
	arcade = {
		spring = 101, -- the heads' centre
		moulding = { d = 30, proud = 1.5 },
		sky = { d = 26, proud = 2 },
		dome = { d = 14, proud = 2.3 },
		smallDome = { d = 6, proud = 2.2, along = 7.5 }, -- behind the far dome (no shared plane)
		opening = { width = 24, proud = 2.6 }, -- prouder than every disc: their lower halves hide behind it
		pier = { width = 4, proud = 2.8, along = 14 }, -- they hide the moulding's lower ends
		colors = { pier = "softWhite", moulding = "softWhite", sky = "back3", dome = "back4", smallDome = "back5", opening = "back5" },
	},

	-- The heated towel rail on the arch at 135: a rail in front of the arch's piers, holders on their faces, a violet towel.
	towelRail = {
		angle = 135,
		y = 114, -- the rail's axis; the towel hangs +106 to +114, its fold +110 to +114
		rail = { d = 2, length = 34, out = 4 },
		-- wall brackets from the backdrop's face to the rail at along +-holderAlong, just outside the moulding (d 30); the
		-- piers end at +101, under the rail
		holder = Vector3.new(2, 2, 4),
		holderAlong = 16,
		towel = Vector3.new(24, 16, 2), -- hanging from the rail, its back 3 proud (in front of the piers and the opening)
		fold = Vector3.new(24, 4, 1), -- the towel's front fold over the rail, +110 to +114: over the highest stop
		color = "pop",
		-- fix round 1: two softWhite stripes across the towel, `at` studs under the rail's axis (+107 and +104), so it reads
		-- as a towel: every council seat read the plain violet panel as a flat slab at the level I stops
		stripes = { height = 1.4, at = { 7, 10 }, proud = 0.1, color = "softWhite" },
	},

	-- Wall II's story groups (FIX3 Rule 2: one big, two middle, a few small, on a round-edged ledge). { set, angle }: each
	-- on one flat side of wall II (fits()), its ledge's top at `ledgeY`.
	-- An optional third value is the group's own ledge top (default ledgeY). Fix round 1 added the two higher groups at 199.5
	-- (over the +56 towel shelf) and 115.5 (council: detail just above each level's possible dirt heights; at 150, 165 and
	-- 229.5 they met the huddle, met the heap's boxes or sat under the phone's luck card): their tops stay under the gallery cap's
	-- underside (+81.33), and at the level II stops (+43.7 to +75.3) they show above the dirt longer than the +56 row.
	wallGroups = { { "TowelShelf", 199.5 }, { "BottleRacks", 124 }, { "SoapDishLedge", 214.5 }, { "TowelShelf", 60 }, { "SoapDishLedge", 300 }, { "SoapDishLedge", 199.5, 74 }, { "TowelShelf", 115.5, 70 } },
	ledgeY = 56,
	wallSets = {
		TowelShelf = { width = 12, rows = {
			{ "Ledge", "box", 4, 2, 8, 0, -2, 4, "softWhite" },
			{ "LedgeEnd", "cyl", 2, 8, 0, -2, -2, 4, "softWhite" }, { "LedgeEnd", "cyl", 2, 8, 0, 2, -2, 4, "softWhite" },
			-- the three towels' front discs 0.2 apart (no shared plane), the top one set back; the small rolls' backs 3 from
			-- the wall (wall-mounted for the cut rule)
			{ "Towel", "cyl", 6, 6, 0, -2.5, 0, 2.5, "pop", { axis = "z" } }, { "Towel", "cyl", 6, 6, 0, 2.5, 0, 2.7, "paleLilac", { axis = "z" } },
			{ "Towel", "cyl", 6, 6, 0, 0, 5, 2.3, "softWhite", { axis = "z" } },
			{ "Roll", "cyl", 4, 4, 0, -4, 0, 5, "paleLilac", { axis = "z" } }, { "Roll", "cyl", 4, 4, 0, 4, 0, 5, "pop", { axis = "z" } },
		} },
		BottleRacks = { width = 16, rows = {
			{ "Ledge", "box", 8, 2, 8, 0, -2, 4, "softWhite" },
			{ "LedgeEnd", "cyl", 2, 8, 0, -4, -2, 4, "softWhite" }, { "LedgeEnd", "cyl", 2, 8, 0, 4, -2, 4, "softWhite" },
			{ "Big", "cyl", 12, 8, 0, -4, 0, 4, "pop" }, { "BigShoulder", "ball", 8, 0, 0, -4, 8, 4, "pop" }, { "BigCap", "ball", 4, 0, 0, -4, 15, 4, "softWhite" },
			{ "Middle", "cyl", 8, 6, 0, 2, 0, 3, "softWhite" }, { "MiddleTop", "ball", 6, 0, 0, 2, 5, 3, "softWhite" },
			{ "Middle", "cyl", 6, 6, 0, 5, 0, 6, "paleLilac" }, { "MiddleTop", "ball", 6, 0, 0, 5, 3, 6, "paleLilac" },
			{ "Bubble", "ball", 4, 0, 0, -1, 0, 7, "softWhite" }, -- the small piece: a soap bubble (a ball: the cut makes a dome)
		} },
		SoapDishLedge = { width = 14, rows = {
			{ "Ledge", "box", 6, 2, 8, 0, -2, 4, "softWhite" },
			{ "LedgeEnd", "cyl", 2, 8, 0, -3, -2, 4, "softWhite" }, { "LedgeEnd", "cyl", 2, 8, 0, 3, -2, 4, "softWhite" },
			{ "Dish", "cyl", 2, 12, 0, -1, 0, 4, "softWhite" }, { "Soap", "box", 6, 4, 6, -1, 2, 4, "paleLilac" },
			{ "SoapEnd", "cyl", 6, 4, 0, -4, 2, 4, "paleLilac", { axis = "z", cutOK = true } }, { "SoapEnd", "cyl", 6, 4, 0, 2, 2, 4, "paleLilac", { axis = "z", cutOK = true } },
			-- the small dish at x 4, so the set spans +-7 (its width for fits())
			{ "SmallDish", "cyl", 2, 6, 0, 4, 0, 5, "softWhite" }, { "Bubble", "ball", 4, 0, 0, 4, 2, 5, "softWhite" },
		} },
	},

	-- Animal spots (12): round portholes on wall III (`alcoveLedge[1]`) and wall II (`[2]`) at the sides' middles, and
	-- round bath mats on the gallery (the arcade has no wall between its arches). All in the quiet arc.
	alcoves = { { 3, 45 }, { 3, 75 }, { 3, 285 }, { 3, 315 }, { 2, 30 }, { 2, 90 }, { 2, 270 }, { 2, 330 } }, -- { wall: 3 = III, 2 = II; angle }
	alcoveLedge = { 12, 56 }, -- the ledges' tops on wall III and wall II
	porthole = { ring = 14, ringProud = 0.6, recess = 10, recessProud = 0.8, above = 8, ledge = Vector3.new(10, 2, 4) },
	mats = { 75, 105, 255, 285 },
	matRing = 150,
	mat = { d = 8, height = 0.4 },
	spot = Vector3.new(4, 0.4, 4),
	spotColor = "pop",

	-- Two warm pipes up all three walls, at the sides' middles; on the gallery each jogs `jog` along to run up the backdrop
	-- between two arches (critique 7). Distances out from each wall's face; heights of the runs over the floors.
	-- jog 18.5: the top joint ball's world-aligned box (2.73 along the wall on these sides) stays within 0.3 of the pier
	pipes = { { angle = 120, jog = -18.5 }, { angle = 240, jog = 18.5 } },
	-- d and joint ball; the legs' distances out from wall III, wall II and the backdrop (rings 126, 142, 159); the runs
	-- over the shelf and the gallery lie `runUp` over the floor; the gallery's tangential jog runs `jogOut` out from the
	-- backdrop's face (ring 154), in front of the arches' piers (2.8 proud)
	-- The gallery's runs lie half sunk in its floor (galleryUp 0): 6 to 18 out from the backdrop they are not wall-mounted,
	-- and over the floor they would cross the level I stops' dirt as a 2-stud sliver.
	pipe = { d = 2, joint = 4, outIII = 2, outII = 2, outI = 1, runUp = 1, galleryUp = 0, jogOut = 6 },

	-- The ceiling (seen from level I stops, at grazing angles): skylights flush under the slab, shower heads and foam puffs
	-- hung from it with their lowest points at hangFloor or higher. Nothing hangs within 12 degrees of 180 beyond ring 100
	-- (the crown's sky); the near heads and puffs at rings 84 to 92 flank the crown at the shallowest level I stops.
	skylights = { { 140, 144 }, { 160, 146 }, { 200, 146 }, { 236, 104 }, { 30, 120 }, { 90, 140 }, { 270, 140 }, { 315, 110 } },
	skylight = { rim = { d = 14, height = 0.6 }, glow = { d = 10, height = 0.4 } },
	showerHeads = { { 148, 122, "teal" }, { 132, 100, "white" }, { 162, 86, "white" }, { 198, 86, "white" }, { 222, 112, "white" }, { 60, 110, "white" }, { 300, 110, "white" } },
	-- white heads d 14 at 15 degrees (6.5 studs tall), the teal head d 18 at 10 degrees (6.1) with six holes round one in
	-- the middle, holeDepth proud of its face (glowPlain: under faces, no bloom); the pipe d 2 from the head's middle up
	showerHead = { white = { d = 14, tilt = 15 }, teal = { d = 18, tilt = 10, holes = 6, holeRadius = 5, hole = 2 }, thickness = 3, pipe = 2, joint = 3, holeDepth = 0.2 },
	-- { angle, ring, bath bomb }; the near pair at 151 and 209 and the quiet one at 300 / r124 clear the shower heads
	foamPuffs = { { 124, 126 }, { 151, 90 }, { 209, 90, true }, { 240, 120 }, { 45, 120 }, { 300, 124 }, { 330, 110 } },
	foamPuff = { ball = 8, count = 3, spread = 5, sink = 0.2, bomb = 4 },

	-- The prop kit (ReplicatedStorage.WorldKit.SudsySprings, built by Biome05 with round rows) and its groups
	-- (Biome.groups: { kit model, along, out, yaw, scale }; placements { group, angle, ring, terrace }).
	kit = {
		RolledTowelWhite = { { "Roll", "cyl", 8, 6, 0, 0, 0, 0, "softWhite", { axis = "x" } }, { "RollEnd", "cyl", 0.4, 4, 0, 4.2, 1, 0, "paleLilac", { axis = "x", cutOK = true } } },
		RolledTowelLilac = { { "Roll", "cyl", 8, 6, 0, 0, 0, 0, "paleLilac", { axis = "x" } }, { "RollEnd", "cyl", 0.4, 4, 0, 4.2, 1, 0, "softWhite", { axis = "x", cutOK = true } } },
		TowelStack = {
			{ "Roll", "cyl", 8, 6, 0, 0, 0, -3, "pop", { axis = "x" } }, { "Roll", "cyl", 8, 6, 0, 0, 0, 3, "paleLilac", { axis = "x" } },
			{ "Roll", "cyl", 8.4, 6, 0, 0, 5, 0, "softWhite", { axis = "x" } }, -- 8.4 long: its end discs clear the lower rolls' planes
		},
		SoapDish = {
			{ "Dish", "cyl", 2, 12, 0, 0, 0, 0, "softWhite" }, { "Soap", "box", 6, 4, 6, 0, 2, 0, "paleLilac" },
			{ "SoapEnd", "cyl", 6, 4, 0, -3, 2, 0, "paleLilac", { axis = "z", cutOK = true } }, { "SoapEnd", "cyl", 6, 4, 0, 3, 2, 0, "paleLilac", { axis = "z", cutOK = true } },
		},
		BathStool = { { "Leg", "cyl", 6, 6, 0, 0, 0, 0, "paleLilac" }, { "Seat", "cyl", 2, 8, 0, 0, 6, 0, "paleLilac" } },
		BathStoolViolet = { { "Leg", "cyl", 6, 6, 0, 0, 0, 0, "pop" }, { "Seat", "cyl", 2, 8, 0, 0, 6, 0, "pop" } },
		WashBucket = { { "Bucket", "cyl", 10, 12, 0, 0, 0, 0, "softWhite" }, { "Band", "cyl", 2, 12.4, 0, 0, 6, 0, "cliff" } },
		PoolSmall = {
			-- the water 0.2 over the rim and the white middle 0.2 over the water, so both show (a solid rim hides anything lower)
			{ "Rim", "cyl", 2, 16, 0, 0, 0, 0, "softWhite" }, { "Water", "cyl", 2.2, 14, 0, 0, 0, 0, "poolWater" },
			{ "Middle", "cyl", 2.4, 6, 0, 0, 0, 0, "softWhite" }, { "Dome", "ball", 6, 0, 0, 4, 0, 2, "softWhite" }, -- its bottom on the base plane, so the pool stands on the deck
		},
	},
	groups = {
		-- every kit item is its own model and propOverlaps tests them as boxes: the violet stool at -11 clears the pool's
		-- box, and the bucket's stool on its east side clears the pool corner at 234
		PoolCorner = { { "PoolSmall", 0, 0, 0, 1 }, { "BathStool", -14, -2, 0, 1 }, { "BathStoolViolet", -11, 9, 0, 1 }, { "RolledTowelWhite", 12, -3, 90, 1 } },
		BucketCorner = { { "WashBucket", 0, 0, 0, 1 }, { "BathStool", -11, 3, 0, 1 } },
		Stool = { { "BathStoolViolet", 0, 0, 0, 1 } },
		ShelfSoap = { { "SoapDish", 0, 0, 0, 1 } },
		GalleryTowels = { { "TowelStack", 0, 0, 0, 1 } },
	},
	placements = {
		{ "PoolCorner", 116, 94, 1 }, { "PoolCorner", 234, 86, 1 }, { "BucketCorner", 218, 98, 1 }, { "Stool", 198, 88, 1 },
		{ "PoolCorner", 90, 96, 1 }, { "PoolCorner", 270, 96, 1 },
		{ "ShelfSoap", 198, 137, 2 },
		{ "GalleryTowels", 165, 150, 3 }, { "GalleryTowels", 195, 150, 3 },
		{ "GalleryTowels", 128, 150, 3 }, { "GalleryTowels", 212, 150, 3 }, -- fix round 1: seen over wall II's top from the level II stops
	},

	-- Particles (Biome.emitter; built-in sprites only, no new asset ids): 29 emitters (fix round 1 added the tub's steam). colors = { at birth, at death }.
	texture = { smoke = "rbxasset://textures/particles/smoke_main.dds", sparkle = "rbxasset://textures/particles/sparkles_main.dds" },
	host = 1, -- the unseen host cube of an emitter that has no part of its own
	particles = {
		heapBubbles = { rate = 5, lifetime = { 2, 3 }, speed = { 3, 6 }, size = { 0.6, 1.2 }, transparency = { 0.2, 0.6 }, fade = 0.2, spread = 25, accel = Vector3.new(0, 2, 0), sizeJitter = 0.3, colors = { "cap", "glow" } },
		fizz = { rate = 14, lifetime = { 0.5, 1 }, speed = { 2, 5 }, size = { 0.5, 0.9 }, transparency = { 0.1, 0.5 }, fade = 0.15, spread = 180, emission = 0.4, colors = { "paleLilac", "cap" } },
		-- fix round 1: the drain's steam thicker (plume transparency was { 0.45, 0.85 } at rate 7, plumeLow { 0.4, 0.8 }):
		-- no council seat saw steam in the sample's frames; both white at birth now (steamWarm read as a beige stain)
		plume = { rate = 9, lifetime = { 3, 4 }, speed = { 22, 30 }, size = { 6, 14 }, transparency = { 0.3, 0.8 }, fade = 0.2, spread = 8, colors = { "cap", "cap" } },
		plumeLow = { rate = 10, lifetime = { 1.5, 2.5 }, speed = { 4, 8 }, size = { 6, 10 }, transparency = { 0.3, 0.75 }, fade = 0.2, spread = 30, colors = { "cap", "cap" } }, -- fix round 1: white at birth (steamWarm read as a beige stain once the steam was thicker)
		poolSteam = { rate = 3, lifetime = { 2, 3 }, speed = { 2, 4 }, size = { 3, 6 }, transparency = { 0.55, 0.9 }, fade = 0.25, spread = 25, colors = { "cap", "cap" } },
		pipeSteam = { rate = 2, lifetime = { 1.5, 2.5 }, speed = { 3, 5 }, size = { 2, 4 }, transparency = { 0.55, 0.9 }, fade = 0.25, spread = 20, colors = { "cap", "cap" } },
		foamSteam = { rate = 2, lifetime = { 2.5, 3.5 }, speed = { 2, 4 }, size = { 4, 8 }, transparency = { 0.6, 0.9 }, fade = 0.3, spread = 30, colors = { "cap", "cap" } },
		droplets = { rate = 10, lifetime = { 0.6, 1 }, speed = { 14, 20 }, size = { 0.3, 0.5 }, transparency = { 0.1, 0.4 }, fade = 0.1, spread = 12, accel = Vector3.new(0, -30, 0), colors = { "water", "cap" } },
		splash = { rate = 8, lifetime = { 0.4, 0.8 }, speed = { 4, 8 }, size = { 0.6, 1.2 }, transparency = { 0.2, 0.6 }, fade = 0.15, spread = 60, accel = Vector3.new(0, -20, 0), colors = { "cap", "water" } },
		poolBubbles = { rate = 3, lifetime = { 1, 2 }, speed = { 1, 3 }, size = { 0.6, 1 }, transparency = { 0.2, 0.6 }, fade = 0.2, spread = 30, colors = { "cap", "cap" } },
	},
	-- Lights: lead.lights (2), lead.underLight (fix round 1), huddle.light, tap.lights (2) and drain.light: 7, and the landing's (shadows off; every bulb
	-- hidden inside a part, so no bulb blooms).
}
