--!strict
-- Config.B10, Void Isles: biome 10's part of WorldConfig (WorldConfig requires this module as Config.B10; its banner
-- comment sits in WorldConfig.luau). The design is research/phase3/b10_void_isles_spec_v002.md; every stud and colour
-- of Biome10 comes from here, the shell's from WorldConfig.Shared, the palette from BiomePalette[10].
-- Units: heights are band studs above the band's bottom (world y = band bottom + height) unless a key says otherwise;
-- rings are studs from the pit's axis; angles as everywhere (0 = north, clockwise). In a frame (Kit.frame, a wall face
-- from Biome.onWall, the lead's or a hero's frame) "along" is studs clockwise (+X), "in" is studs toward the pit (+Z),
-- "up" is +Y. At the south (the lead at 180) clockwise is WEST: along < 0 is east, left in the stop frames.
-- Tier rows { width along, depth in, bottom, top, colour key }: a stepped voxel round lying flat (ConfigB10.round),
-- centred on its piece's (along, in). theta (the lead's spiral) is measured from +Z (toward the pit) toward +X.
-- The views are the Shovel Drop's: the stop pose (tilt 15, side 5) and the fall. Stops: level I +100 to +86.3, level
-- II +75.3 to +43.7, level III +32.7 to +1. The cut rule as biomes 6 to 9; the world session's ruling 1 of 2026-12-11:
-- rule 1's top windows are for floor-standing tops, and bodies floating in open air (Afloat) follow the cut rule only.
-- B10.cutRisks checks the cut rule and the hung rule; B10.build asserts both.
-- The world session's rulings of 2026-12-11: Afloat as above; the light pillars are Beams; the newel stays (its treads
-- run into it); the rind only on seen sides; the Root Arch only with a value step of 0.2 or more and a lighter rim;
-- the fourth sky band. nextMarker.neon[10] = glowPart (measured #9C00F2).
-- Status: written 2026-12-11 from spec v002 (after the critique of v001). Reviewed, not run (no Luau compiler on this
-- PC; Studio not opened): the first Dev.run("biome", 10) is the compile check.
-- Fix round 1 (2026-12-11, research/phase3/b10_fix1_changes_v001.md, after the first council): level III's spiral
-- turned 60 degrees east so the newel, the treads, the Foot Isle and the warm lantern sit at x 0.42 or less at the
-- level III stops; the Summit Isle 13.5 studs tall (+103 to +116.5) with the moon lantern hung under its belly (no
-- loose slabs, no hangers); the nebula studded on a 2-stud voxel step; the star cubes three-bar voxel stars and the
-- tiles flat crosses; eight moonstone rubble pieces near the pit (Props). Soils are the world session's: floor Slate
-- (158,144,200), crust Slate (104,100,112).
-- Fix round 2 (2026-12-11, research/phase3/b10_fix2_changes_v001.md, after the second council): level I's landmark,
-- the Moon Lighthouse (a white tower with beacon-red bands, a warm lamp room and a red roof) at 151.5, ring 72, in
-- the left third, its top at +118 (x 0.08 to 0.19, rows 0.32 to 0.52 at +100); the Summit 32 wide (along -12) so the
-- lighthouse stands on open sky; the moon lantern big and warm under the Summit's lip; a second warm lantern under
-- the I/II landing (level II's warm accent); both landings 36 wide at along -3 (x 0.43 or less, clear of the box);
-- every third star cyan (coolNeon); the rubble piece at +75.3 gone (the lighthouse's isle crosses that stop).

local TOP = 256 / 3 -- line I/II
local MID = 128 / 3 -- line II/III
local RISE = 16 / 3 -- one slab of the spiral

return {
	index = 10,
	key = "VoidIsles",
	name = "Void Isles",
	folder = "B10_VoidIsles",
	seed = 1010, -- the sky's and the ceiling's stars (everything else is listed)
	strongTile = true, -- BiomePalette[10].tile = "strong"
	ceilingTile = false, -- the ceiling is the starfield's ground: no tile
	-- One floor at the band's bottom, out to the sky on ring 160: no cliff (its top would be under the band's bottom), so
	-- there is no wall at ring 128, only open void with isles in it (spec v002 section 2; biome 8's shell).
	terraces = {
		{ floor = 0.4, inner = 64, outer = 160 },
	},
	capTop = "cap", -- critique minor 8: a step of 0.14 over the fourth sky band (back4) in the pass
	capLip = 2,
	capLipColor = "glowNeon", -- the floor's glowing lip at the pit edge (the pass)
	capLipNeon = true,
	-- The sky on ring 160, top first: back1 for level I, back2 for level II, back3 from +20 to the II/III line and back4
	-- under +20 (ruling 6, the bible's violet glow at the bottom). 104/3 + 128/3 + 68/3 + 19.6 = 119.6
	backdrop = {
		ring = 160,
		bands = { { 104 / 3, "back1" }, { 128 / 3, "back2" }, { 68 / 3, "back3" }, { 19.6, "back4" } },
	},
	trim = { { 2, "ceiling" }, { 4, "cliff", tile = true }, { 2, "second" } }, -- sums to 8 (the transition)
	nameSides = { 6, 12, 18 },
	wallMargin = 0.5, -- every sky piece ends this far inside its flat side's corner (fitsSpan)
	-- The Shovel Drop's numbers this biome is designed for. Read by B10.cutRisks and the build's asserts.
	--   stops     the stop heights per level (III, II, I), exact
	--   reach     the dirt's reach per level: the sky (160) at every level (every dressing part has CanQuery off)
	--   walls     where each level's wall stands { ring, from, to } (the wall-mounted test)
	--   edges     FloorEdges' rounded LEVELS for the edge rule
	--   afloat    true: a part marked Afloat skips the edge rule (ruling 1), never the cut rule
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
	clear = 2, -- every top ends this far or more under the ceiling (+118)
	apart = 4, -- B10.clearances lists models whose world boxes come closer than this (a dev report, not asserted)
	smokeClear = 4, -- rising particles end this far or more under the ceiling
	bulbClear = 64.2, -- every light bulb's nearest point is this far or more from the axis
	pitClear = 64.5, -- every lead part's nearest corner is this far or more from the axis (the dig cylinder is 64)
	assertCut = true, -- B10.build runs the cut rule and the hung rule of B10.cutRisks and asserts both empty
	windows = { -- rule 1: a floor-standing top is safe at these heights (band studs); floating tops need only the cut rule
		{ -10, 1.3 },
		{ 40.7, 44 },
		{ 83.3, 86.6 },
		{ 108, 120 },
	},
	colors = {
		-- Rendered Oklab L of a vertical face (top lit, face down) under the VoidIsles preset by the b04 critic's linear
		-- model (spec v002 V and 5.3). Mid-ground masses stay at 0.55 or under, 0.2 under the focal pieces' 0.75; only
		-- rim lines and points go over.
		-- BiomeBuild's keys
		ceiling = Color3.fromRGB(42, 18, 80), -- = back2: the starfield's ground, 0.235 from below
		plate = Color3.fromRGB(232, 226, 252), -- the name plates, pale moonstone
		plateText = Color3.fromRGB(110, 50, 170), -- deep violet (luminance 0.085, L 0.39 on 0.74)
		recess = Color3.fromRGB(58, 34, 92), -- = second; Biome.alcove only (not used), given so no shell path asserts
		-- Moonstone, three steps: the lead's slabs per level (M3), the Summit's tiers, the newel
		stone = Color3.fromRGB(236, 232, 252), -- 0.75 (0.87 top, 0.78 from below): level II's slabs, the newel, the
		-- landings' and the Summit's top tiers: the focal pieces
		stoneShade = Color3.fromRGB(184, 174, 226), -- 0.62: level III's treads, the second tiers
		stoneDark = Color3.fromRGB(124, 108, 176), -- 0.47: island bodies, level I's slab undersides, the obelisk shafts
		rim = Color3.fromRGB(158, 138, 214), -- 0.55: secondary isles' top tiers, level I's slabs, the loose slabs
		grass = Color3.fromRGB(124, 78, 186), -- 0.44: flat violet grass patches (the pass only)
		crystal = Color3.fromRGB(176, 112, 236), -- 0.55: amethyst; level II's slab undersides
		crystalLit = Color3.fromRGB(214, 170, 252), -- 0.65: amethyst tips (a lighter rim), the obelisks' blocks
		crystalDeep = Color3.fromRGB(110, 54, 170), -- 0.39: the Heart's back prisms only (critique M4)
		obeliskEdge = Color3.fromRGB(172, 154, 226), -- 0.59: the obelisks' corner strips, collars and caps
		root = Color3.fromRGB(166, 128, 186), -- 0.53: root blocks (critique M4: 0.21 over back3)
		rootRim = Color3.fromRGB(196, 166, 220), -- 0.62: the roots' lighter top band
		rindDust = Color3.fromRGB(132, 108, 100), -- 0.44: the moon's rind (hue 39, grey-brown)
		nebula = Color3.fromRGB(112, 52, 150), -- 0.38
		nebulaLit = Color3.fromRGB(150, 82, 184), -- 0.46
		nebulaGlow = Color3.fromRGB(186, 120, 214), -- 0.55
		lanternFrame = Color3.fromRGB(58, 34, 92), -- = second: both lanterns' frames and chains
		beacon = Color3.fromRGB(230, 92, 62), -- 0.52 (0.60 top), hue 27: the lighthouse's bands and roof, the warm
		-- break in the violet (fix round 2): 0.23 under the stone, 0.28 over the ceiling band, 0.37 over back1
		-- Neon (look() makes these Neon)
		paleNeon = Color3.fromRGB(232, 222, 255), -- stars and the lighthouse's tip: renders white
		warmNeon = Color3.fromRGB(204, 112, 26), -- the lanterns' panes, the lighthouse's lamp, the rind's two holes:
		-- renders warm gold (biome 9's measured value)
		coolNeon = Color3.fromRGB(120, 224, 255), -- every third star, cube and tile (fix round 2): the cool break
		-- Never a part: the beams' core and the lights
		beamCore = Color3.fromRGB(236, 220, 255),
		lightMoon = Color3.fromRGB(226, 220, 255), -- unused since fix round 2 (SummitLight is warm now)
		lightViolet = Color3.fromRGB(190, 140, 255),
		lightMagenta = Color3.fromRGB(240, 130, 255),
		lightWarm = Color3.fromRGB(255, 200, 140),
	},
	-- The lead and the two big heroes stream in whole (a set, read by name)
	atomic = { TumbledownSteps = true, ObeliskRow = true, AmethystHeart = true, MoonLighthouse = true },
	heroesOnly = false, -- true builds the shell, the landing and the heroes only (a greybox for the views)
	limits = { lights = 12, emitters = 30 }, -- ruling R5; B10.build asserts both

	-- A stepped voxel round (biome 9's ruling 3): centred boxes whose corners step round the ellipse, as shares of the
	-- round's { width, height }. Without a named outline it takes two boxes under `mid` across, three under `big`, else
	-- four. Sizes snap to `snap` studs. Every box carries Across = the round's smaller size (critique B1).
	round = {
		mid = 10,
		big = 20,
		shapes = {
			two = { { 1, 0.5 }, { 0.5, 1 } },
			three = { { 1, 0.43 }, { 0.71, 0.71 }, { 0.43, 1 } },
			four = { { 1, 0.33 }, { 0.87, 0.6 }, { 0.6, 0.87 }, { 0.33, 1 } },
		},
		snap = 0.5,
	},
	-- Flat violet grass patches (critique B1: 0.6 tall, CutOK and Foliage, seen only in the pass) { along, in, width,
	-- depth } on a top, each inside its top tier's outline (asserted)
	tuft = { height = 0.6, key = "grass" },
	spot = { size = Vector3.new(3, 0.3, 3), color = "pop" },
	-- A lantern, from the bottom up: an optional stand or finial, a plate, four corner posts round a Neon pane, a plate,
	-- a cap and an optional chain. { width, thick } pairs; `post` across; `pane` { across, height }; `frameKey` the
	-- frame's colour (lanternFrame without one).
	moonLantern = { -- fix round 2 (fix 2): big and warm, hung under the Summit's lip in front of its set-back belly
		along = -12, -- the Summit's middle: x 0.28 to 0.32 at +100 (the stand-in starts at 0.445)
		inn = 20, -- ring 68.0; a stud in front of the belly's tiers 4 and 5 at their heights, 65 or more from the axis
		from = 3, -- hung from the Summit's tier 3 (+109), its chain ends inside that tier
		bottom = 101, -- over level I's stops (+100); the pane +102.1 to +106.7, the cap's top +107.9
		finial = { 1.5, 0.6 },
		plate = { 7, 0.5 },
		post = 0.7,
		pane = { 5.6, 4.6 }, -- 3.4 times the round 1 pane's face (3.2 by 2.4)
		cap = { 5, 0.7 },
		chainTo = 109.6,
		chain = 0.6,
		paneKey = "warmNeon",
	},
	warmLantern = { -- level III's light (M3): hung from the II/III landing's front edge, in the no-stop window
		along = 2, -- fix round 1: x 0.37 to 0.39 at the level III stops (the stand-in starts at 0.445)
		inn = 17, -- ring 71.0; right of tread -30 (asserted clear), in front of the newel
		bottom = 33,
		finial = { 1.2, 0.6 },
		plate = { 5, 0.4 },
		post = 0.6,
		pane = { 3.6, 2.6 },
		cap = { 4, 0.6 },
		chainTo = MID - 1.5 + 0.5, -- into the landing's stone tier (+41.167), the only tier over (along 2, in 17)
		chain = 0.6,
		paneKey = "warmNeon",
	},
	warmLanternII = { -- fix round 2 (fixes 2 and 3): level II's warm accent, the same lantern under the I/II landing, in the
		-- no-stop window between +75.3 and +86.3: x 0.37 to 0.39, rows 0.48 to 0.51 at +75.3, 0.34 to 0.37 at +60
		along = 2,
		inn = 17,
		bottom = 76,
		finial = { 1.2, 0.6 },
		plate = { 5, 0.4 },
		post = 0.6,
		pane = { 3.6, 2.6 },
		cap = { 4, 0.6 },
		chainTo = TOP - 1.5 + 0.5, -- into the I/II landing's stone tier (+84.33)
		chain = 0.6,
		paneKey = "warmNeon",
	},

	-- The lead, the Tumbledown Steps, at 180: Kit.frame(cfg, 180, 88, band bottom); the spiral's axis is the frame's
	-- origin. One section per level, each its own form and value (critique M3):
	--   III  a built stair: five solid treads (stoneShade, 0.62) that run into a pale newel (stone) and stack with no gap,
	--        the warm lantern under the II/III landing
	--   II   a floating flight: seven pale slabs (stone, 0.75) with violet undersides (crystal) and amethyst prisms
	--        hung under five of them, round the cool light pillar (pillar B); fix round 2: a warm lantern under the
	--        I/II landing
	--   I    the Summit Isle, lifted so sky shows under its wide tiers at +100 (critique M1), reached by five
	--        rim-coloured slabs (0.55); fix round 1: 13.5 studs tall; fix round 2: 32 wide (x 0.21 to 0.38 at +100),
	--        the big warm moon lantern under its lip, the Moon Lighthouse (its own model) on open sky west of it
	-- Fix round 1: level III's treads run from theta -150 to -30 (turned 60 degrees east, left in the frames) and the
	-- Foot Isle sits under the newel and the first tread, so level III's stair sits at x 0.42 or less at +32.7, +17
	-- and +1 (b10_fix1_changes_v001.md 1).
	lead = {
		angle = 180, -- BiomeReveal reads lead.angle
		ring = 88,
		foot = { -- the Foot Isle, the spiral's start, centred (along, in): under the newel and the first tread
			along = -5,
			inn = -5,
			tiers = {
				{ 34, 34, 32 / 3 - 1.5, 32 / 3, "stone" },
				{ 30, 30, 7, 32 / 3 - 1.5, "stoneShade" },
				{ 24, 24, 5, 7, "stoneDark" },
				{ 16, 16, 3, 5, "cliff" },
			},
			tufts = { { -9, 7, 4, 3 }, { 7.5, -6, 4, 3 } }, -- clear of the first tread (theta -150) and the newel
			spot = { "FootIsle", 3, 7 }, -- in front of the newel
		},
		newel = { size = 8, bottom = 32 / 3, top = MID - 4, key = "stone", ends = { size = 10, height = 2, key = "stoneShade" } },
		-- Level III's treads { theta, top }: r0 to r1 from the axis (r0 inside the newel: no gap), width across, one
		-- RISE tall, so each tread's bottom is the last one's top
		treads = {
			r0 = 2,
			r1 = 21,
			width = 12,
			height = RISE,
			key = "stoneShade",
			list = { { -150, 16 }, { -120, 16 + RISE }, { -90, 16 + 2 * RISE }, { -60, 32 }, { -30, 32 + RISE } },
		},
		-- Levels II and I's slabs { theta, top, level }: a top box r0 to r1 by width by `top` tall, over an underside box
		-- `inset` smaller all round and `under` tall; the gap to the next slab is 4/3
		slab = { r0 = 5, r1 = 23, width = 12, top = 2.8, under = 1.2, inset = 1 },
		slabLooks = { II = { "stone", "crystal" }, I = { "rim", "stoneDark" } },
		slabs = {
			{ 90, 48, "II" },
			{ 120, 48 + RISE, "II" },
			{ 150, 48 + 2 * RISE, "II" },
			{ 180, 64, "II" },
			{ 210, 64 + RISE, "II" },
			{ 240, 64 + 2 * RISE, "II" },
			{ 270, 80, "II" },
			{ 330, TOP + RISE, "I" },
			{ 360, 96, "I" },
			{ 390, 96 + RISE, "I" },
			{ 420, 96 + 2 * RISE, "I" },
			{ 450, 112, "I" }, -- the arrival: 4.5 under the Summit's top, 1 stud west of its rim (asserted clear)
		},
		-- Level II's amethyst prisms hung under the slabs { theta, length, colour }: size across, its top centre `r` from
		-- the axis and `embed` into the slab's body, tilted `tilt` degrees so the bottom swings outward (6 or more across:
		-- the cut rule). None under slab 90 (1.33 over the landing); a short one under slab 120. Each sits `side` studs
		-- toward the next slab up (+theta), so it clears the slab 30 degrees below (sampled clear at 1.5; 2 kept).
		prisms = {
			across = 6,
			r = 19,
			side = 2,
			embed = 1.3,
			tilt = 25,
			list = { { 120, 5, "crystalLit" }, { 150, 8, "crystal" }, { 180, 8, "crystalLit" }, { 210, 8, "crystal" }, { 240, 8, "crystalLit" }, { 270, 8, "crystal" } },
		},
		-- The landings on the level lines: tiers relative to `top`, centred (along, in); tufts and spots in the frame
		-- (each inside the top tier, asserted). Fix round 2 (fix 4): 36 wide (was 40), centred 3 studs east, so each
		-- ends at x 0.423 at its stops (it reached 0.447, behind the stand-in's edge at 0.445); the axis (pillar B,
		-- the newel, the pool) stays inside every tier, the slabs do not move.
		landings = {
			{
				name = "LandingIII",
				top = MID,
				along = -3,
				inn = 0,
				tiers = { { 36, 36, -1.5, 0, "stone" }, { 30, 30, -3, -1.5, "stoneShade" }, { 20, 20, -4, -3, "stoneDark" } },
				tufts = { { -10, -12, 4, 3 }, { 10, -9, 3, 3 } },
				spot = { "LandingIII", 0, 14 },
				pool = true, -- pillar B's foot (critique minor 11: it reads in the pass)
			},
			{
				name = "LandingII",
				top = TOP,
				along = -3,
				inn = 0,
				tiers = { { 36, 36, -1.5, 0, "stone" }, { 30, 30, -3, -1.5, "stoneShade" }, { 20, 20, -4, -3, "stoneDark" } },
				tufts = { { 5, 12, 4, 3 } },
				spot = { "LandingII", -12, -7 }, -- critique minor 9: no slab over it (slab 330 hung 1.33 over the old place)
				pool = false,
			},
		},
		-- The Summit Isle, centred (along, in); tiers top down. Fix round 1 (level I must read big at +100 and +93): a
		-- thick stepped mass from +103 to +116.5, its top 1.5 under the ceiling's margin (+118). The lit rim (stone,
		-- 0.75 vertical) sits on the dark ceiling band (0.24 from below), a step of 0.51. Every tier at slab 420's or
		-- slab 450's heights ends 1.3 or more studs west of that slab (asserted: no slab corner inside a tier); the
		-- rim's east end is 1 stud west of slab 450, over it.
		-- Fix round 2 (fix 1 and 2): 32 wide (was 50), its east end kept (along 4), so its west end (x 0.206 at +100)
		-- leaves open sky round the Moon Lighthouse (x 0.08 to 0.19); x 0.21 to 0.38, rows 0.36 to 0.49 at +100. A
		-- three-tier lip (+109 to +116.5) over a belly set back to 13 deep or less, so the big warm moon lantern hangs
		-- under the lip in front of the belly; fewer colour bands (critique: "a stripey blob").
		summit = {
			along = -12,
			inn = 10,
			lowest = 103, -- every tier ends here or higher: at +100 the wide tiers (to +106) leave sky under them
			tiers = {
				{ 32, 24, 113.5, 116.5, "stone" }, -- the lit rim
				{ 30, 23, 111, 113.5, "stoneShade" },
				{ 28, 22, 109, 111, "stoneDark" }, -- the moon lantern hangs from this tier's front
				{ 24, 13, 107.5, 109, "stoneDark" },
				{ 18, 11, 106, 107.5, "cliff" },
				{ 12, 9, 104.5, 106, "cliff" },
				{ 8, 6, 103, 104.5, "second" },
			},
			embed = 0.5, -- a hanger's top goes this far into the tier it hangs from
			-- Hangers { kind, along, in, across, bottom, colour }: each hangs from the lowest tier over its centre
			-- (asserted), clear of the lower tiers and the slabs (asserted). Fix round 1: none (the thick belly and the
			-- moon lantern take their place); the code stays for a later round.
			hangers = {},
			drip = 1.5, -- a drip's last `drip` studs are one stud thinner
		},
		-- Pillar B (Beams, the cool light of level II) on the axis from the I/II landing's underside to the II/III
		-- landing's top; its hosts sit `inside` studs inside each landing
		pillar = { top = TOP - 4, bottom = MID, inside = 0.5 },
		lights = {
			{ name = "SummitLight", at = "moon", range = 20, brightness = 1.0, color = "lightWarm" }, -- ring 69.1, +104.4
			{ name = "PillarLight", at = { 0, TOP - 4.5, 0 }, range = 28, brightness = 0.9, color = "lightViolet" }, -- ring 88
			{ name = "LanternLight", at = "warm", range = 22, brightness = 1.0, color = "lightWarm" }, -- ring 71.0
			{ name = "LanternLightII", at = "warmII", range = 20, brightness = 0.9, color = "lightWarm" }, -- ring 71.0
		},
	},

	-- Obelisk Row at 226: Kit.frame(cfg, 226, 124, band bottom). An island with its top on the I/II line, three obelisks
	-- rising to the right (tips in rule 1's top window), a crystal block floating over each tip. Critique M4: stoneDark
	-- shafts (0.47, 0.23 over the starfield, 0.33 over back1) with 1.5-wide obeliskEdge corner strips; minor 4: the cap
	-- is the tip's top 2 studs, so the blocks end at +117.5.
	obelisks = {
		angle = 226,
		ring = 124,
		island = {
			{ 32, 20, TOP - 1.5, TOP, "rim" },
			{ 28, 17, 80.5, TOP - 1.5, "stoneDark" },
			{ 22, 13, 77, 80.5, "cliff" },
			{ 14, 8, 73.5, 77, "second" },
			{ 8, 6, 71, 73.5, "second" },
		},
		inn = -2,
		list = { { -10, 108 }, { 0, 111 }, { 10, 114 } }, -- { along, tip }
		base = { size = 8, height = 2, key = "stoneDark" },
		collar = { proud = 0.4, from = 0.8, to = 0.2, key = "obeliskEdge" }, -- under the base's top, from/to studs down
		shaft = { size = 6, key = "stoneDark" },
		cap = { height = 2, key = "obeliskEdge" },
		strip = { width = 1.5, proud = 0.4, key = "obeliskEdge" },
		-- oreNeon specks on each obelisk's pit face { up, along offset, size } (CutOK, mixed sizes); the last one hosts
		-- the glint
		specks = {
			{ { 93, 0, 1.5 }, { 99, -0.5, 1 }, { 104, 0.2, 2 } },
			{ { 95, 0.3, 1 }, { 101, -0.2, 2 }, { 107, 0, 1.5 } },
			{ { 97, -0.3, 2 }, { 104, 0.4, 1 }, { 110, 0, 1.5 } },
		},
		speckProud = 0.2,
		block = { size = 2.5, gap = 1, yaw = 45, key = "crystalLit" },
		tufts = { { 6, 6, 4, 3 } },
		spot = { "ObeliskIsland", -8, 6 },
		light = { name = "ObeliskLight", at = { 0, 88, 6 }, range = 24, brightness = 0.8, color = "lightViolet" },
		pillar = { top = 71, bottom = 0.4, inside = 0.5 }, -- pillar 2: the tip's underside to a floor host in the model
	},

	-- The Amethyst Heart at 154: Kit.frame(cfg, 154, 118, band bottom). Seven prisms { direction (degrees from +Z, the
	-- pit, toward +X), out (studs from the axis), foot (up), length, across, tilt (outward), colour, tip colour or
	-- false }: crystal and crystalLit facing the camera (directions -90 to 90), crystalDeep only on the back
	-- (critique M4), each front prism with a crystalLit tip `tip` studs long (its lighter rim). Round when tilted 20 or
	-- more. The core, six shards in the no-stop window between the prisms, HeartLight at the core.
	heart = {
		angle = 154,
		ring = 118,
		prisms = {
			{ 0, 0, 16, 32, 8, 10, "crystal", "crystalLit" },
			{ -50, 6, 18, 20, 6, 28, "crystal", "crystalLit" },
			{ 10, 7, 14, 18, 6, 34, "crystal", "crystalLit" },
			{ 70, 6, 20, 16, 6, 26, "crystal", "crystalLit" },
			{ 130, 6, 18, 22, 6, 30, "crystalDeep", false },
			{ 190, 7, 22, 14, 6, 36, "crystalDeep", false },
			{ 250, 6, 16, 18, 6, 24, "crystalDeep", false },
		},
		tip = 3,
		core = { size = 6, up = 32, turn = { 30, 30 } },
		shards = { size = Vector3.new(2, 4, 2), radius = 14, tilt = 25, list = { { -20, 36.5 }, { 40, 38 }, { 100, 36.5 }, { 160, 38 }, { 220, 36.5 }, { 280, 38 } } },
		light = { name = "HeartLight", at = { 0, 32, 0 }, range = 26, brightness = 1.0, color = "lightMagenta" },
		pillar = { top = 16, bottom = 0.4, inside = 0.5 }, -- pillar 3: the centre prism's foot to a floor host in the model
		sparkles = { 30, 44 },
	},

	-- The Root Arch (ruling 5: kept with the value step): two isles with tops on the II/III line and a sagging arch of
	-- root blocks between them, each block root (0.53, 0.21 over back3) with a rootRim band on top (0.62, its lighter
	-- rim). Blocks `count`, from `ends` (centre height) at each isle down to `low` in the middle, their end points
	-- `inset` studs inside each isle's centre toward the other.
	rootArch = {
		isles = { { name = "ArchLeft", angle = 218, ring = 108 }, { name = "ArchRight", angle = 238, ring = 114 } },
		tiers = { { 16, 12, MID - 1.5, MID, "rim" }, { 13, 10, 38, MID - 1.5, "stoneDark" }, { 10, 8, 35, 38, "cliff" }, { 8, 6, 33, 35, "second" } },
		tufts = { { -3, -1.5, 3, 3 } },
		spot = { 2.5, 1 },
		roots = { count = 6, size = Vector3.new(6, 4, 6), rim = 1.2, ends = 37, low = 24, inset = 5, yaw = { 0, 12, -8, 15, -14, 6 } }, -- 5.8 apart: they touch (asserted)
		light = { name = "ArchLight", under = 2, range = 22, brightness = 0.7, color = "lightMagenta" }, -- under the low blocks
	},

	-- The Moon Lighthouse (fix round 2, fix 1): level I's landmark, a shape a kid names, in the left third close to the
	-- pit: Kit.frame(cfg, 151.5, 72, band bottom), the tower's axis on the frame's origin. From the bottom up: a floating
	-- isle (tiers as the lead's, centred `isle.along`, `isle.inn`, outward so it keeps B.pitClear), the tower (stacked
	-- stepped rounds { width, bottom, top, colour } in the `shape` outline, studded: moonstone with beacon-red bands,
	-- tapering 10, 9, 8), the gallery, the lamp room (the lantern helper: a warm Neon pane in a pale frame), the roof
	-- (stepped rounds { width, height, colour } stacked on the lamp) and a pale Neon tip ending at +118 (asserted). At
	-- +100 it stands x 0.08 to 0.19, rows 0.32 to 0.52 (the dirt line), on open sky (the ceiling band 0.24, back1 0.14:
	-- every outline colour 0.27 or more over them); at +93 rows 0.24 to 0.52; at +75.3 x 0.04 to 0.21 from the floor
	-- line up. Every part B.pitClear or more from the axis; every part over a stop range 6 or more across (asserted).
	lighthouse = {
		angle = 151.5,
		ring = 72,
		shape = "three",
		isle = {
			along = 0,
			inn = -3,
			tiers = {
				{ 20, 18, 82, 84.5, "rim" },
				{ 16, 14, 79, 82, "stoneDark" },
				{ 11, 10, 76, 79, "cliff" },
				{ 7, 6, 73.5, 76, "second" }, -- crosses +75.3: 6 across or more
			},
		},
		tower = {
			{ 10, 84.5, 90, "stone" },
			{ 10, 90, 93.5, "beacon" },
			{ 9, 93.5, 97, "stone" },
			{ 9, 97, 100, "beacon" },
			{ 8, 100, 103.5, "stone" },
			{ 8, 103.5, 107, "beacon" },
		},
		gallery = { 12, 107, 108, "stoneShade" },
		lamp = { -- the lantern helper's spec on the axis, standing on the gallery
			along = 0,
			inn = 0,
			bottom = 108,
			plate = { 9.5, 0.6 },
			post = 0.8,
			pane = { 7, 4.5 }, -- +108.6 to +113.1: x 0.11 to 0.17, rows 0.37 to 0.42 at +100
			cap = { 8.5, 0.6 },
			paneKey = "warmNeon",
			frameKey = "stoneShade",
		},
		roof = { { 8, 1.2, "beacon" }, { 5.5, 1.2, "beacon" }, { 3, 0.8, "beacon" } },
		tip = { 1, 0.5, "paleNeon" },
		light = { name = "LighthouseLight", range = 24, brightness = 1.2, color = "lightWarm" }, -- at the pane's middle
		starClear = 9, -- no ceiling star cube within this (plus its half) of the axis (plan): the roof is at +114.3 up
	},

	-- Small isles (Props): tiers top down { width, depth, height, colour }, every one 6 or more across (critique B1,
	-- asserted); a spot { along, in } and tufts as the lead's
	isles = {
		{ name = "Isle_1", angle = 164, ring = 138, top = 70, tiers = { { 16, 12, 1.5, "rim" }, { 13, 10, 2.5, "stoneDark" }, { 10, 8, 2, "cliff" }, { 7, 6, 2, "second" } }, spot = { 2.5, 1 }, tufts = { { -3, -1.5, 3, 3 } } },
		{ name = "Isle_2", angle = 238, ring = 142, top = 56, tiers = { { 10, 8, 1.5, "rim" }, { 8, 6.5, 2.5, "stoneDark" }, { 6, 6, 2, "cliff" } }, spot = { 0, 0 }, tufts = {} },
		{ name = "Isle_3", angle = 200, ring = 150, top = 102, tiers = { { 14, 10, 1.5, "rim" }, { 11, 8, 2.5, "stoneDark" }, { 8, 6, 2, "cliff" }, { 6, 6, 2, "second" } }, spot = { 0, 0 }, tufts = {} },
	},
	-- Drifting cubes { angle, ring, centre up, size, colour, yaw, tilt }, each wholly in a no-stop window (asserted):
	-- rim or crystal (critique minor 12: no stone mass at level I); (222, 140) moved to ring 144 (minor 10)
	cubes = {
		{ 188, 112, 104, 3, "crystal", 20, 15 },
		{ 216, 124, 106, 3, "rim", 35, 25 },
		{ 230, 140, 110, 2.5, "crystal", 10, 30 },
		{ 190, 112, 80, 3, "rim", 40, 20 },
		{ 214, 126, 78, 2.5, "crystal", 15, 25 },
		{ 222, 144, 83, 3, "rim", 30, 15 },
		{ 186, 116, 36, 3, "crystal", 25, 20 },
		{ 212, 128, 40, 2.5, "rim", 5, 30 },
		{ 162, 140, 39, 2.5, "crystal", 35, 20 },
		{ 234, 132, 38, 2.5, "rim", 20, 25 },
	},
	-- Fix round 1, fix 4 (optional, the Skeptic's near props): moonstone rubble just outside the dig cylinder, one model
	-- per piece in Props, Afloat. Each piece { angle, ring, centre up, width, height, depth, colour, yaw, tilt }: a
	-- stepped voxel round (Across = its smaller size) `depth` thick, studded, facing the pit, turned `yaw` then
	-- `tilt` degrees; 6 or more across every way (asserted) and wholly B.pitClear or more from the axis (asserted).
	-- Each crosses one council stop (the dirt cuts it there, so it sits on the floor line, rows 0.44 to 0.52) and
	-- floats higher in the stops under it: left third (angles 159 to 161, x 0.17 to 0.26) and right third (233 to
	-- 239, x 0.66 to 0.77). None left at level I (the lighthouse's side). An empty list builds none. Fix round 2: the
	-- piece at (160, 74, +77) is gone; the lighthouse's isle (+73.5 to +84.5, x 0.04 to 0.21) crosses +75.3 there.
	rubble = {
		{ 236, 72, 5.5, 9, 8, 7, "stone", 15, 10 }, -- crosses +1
		{ 161, 72, 18, 10, 8, 7, "crystalLit", -20, 12 }, -- +17
		{ 233, 74, 31, 9, 8, 7, "stoneShade", 25, -10 }, -- +32.7
		{ 159, 72, 46, 10, 9, 7, "stone", -10, 15 }, -- +43.7
		{ 237, 72, 62, 9, 8, 7, "crystal", 10, 10 }, -- +60
		{ 234, 72, 94, 10, 8, 7, "stone", 20, 12 }, -- +93
		{ 239, 76, 101, 9, 8, 7, "stoneShade", -10, -10 }, -- +100
	},

	-- The sky's paint on ring 160 (Props, one model Sky_<side> per side, wall-mounted, 0.6 proud or less). Depths: stars
	-- 0.15 < nebula 0.2 / 0.3 / 0.4 < far isles 0.35 (their rims 0.45) < the tower 0.5 (rim and windows 0.6): a star
	-- under anything is hidden. Critique M2: no 1 x 1 star (2 x 2, 3 x 3 and crosses).
	sky = {
		sides = { 150, 165, 180, 195, 210, 225, 240 },
		-- fix round 2: every `cool`-th star of a side is coolNeon (cyan), the rest paleNeon
		stars = { per = 14, high = 0.5, highFrom = TOP, proud = 0.15, sizes = { 2, 2, 3 }, cross = { 5, 1.5 }, crosses = 0.2, margin = 0.5, floor = 1, cool = 3 },
		-- far isles { side, along, up (top), width }: stepped boxes (`steps`: share of the width, height), widest on top,
		-- a rim line on top
		farIsles = {
			list = {
				{ 150, -8, 30, 14 },
				{ 150, 7, 64, 10 },
				{ 165, 5, 22, 18 },
				{ 165, -9, 72, 8 },
				{ 180, -6, 36, 12 },
				{ 180, 8, 106, 9 },
				{ 195, 4, 28, 16 },
				{ 195, -10, 58, 10 },
				{ 210, -8, 16, 12 },
				{ 225, 6, 30, 20 },
				{ 225, -12, 46, 8 },
				{ 240, 12, 20, 9 },
			},
			proud = 0.35,
			steps = { { 1, 2 }, { 0.7, 2 }, { 0.4, 1.5 } },
			rim = { height = 0.6, proud = 0.45, key = "rim" },
			key = "second",
		},
		-- nebula blobs { side, along, up (centre), width, height }: three stepped rounds, nebula outside, nebulaLit at
		-- `lit` of the size, nebulaGlow at `glow`. Fix round 1 (the Skeptic, W3: "flat smooth discs"): every box
		-- studded (Plastic, as the isles) and its outline snapped to `step` studs, so each round is a stepped voxel
		-- tier; the colours (the glow) stay. Still paint: 0.4 proud or less, behind the far tower (0.5).
		nebula = {
			step = 2,
			list = {
				{ 210, -2, 104, 28, 18 },
				{ 225, 2, 108, 30, 16 },
				{ 240, -6, 100, 22, 14 },
				{ 210, 6, 72, 18, 12 },
				{ 225, -4, 66, 26, 14 },
				{ 240, 8, 78, 16, 12 },
			},
			lit = 0.65,
			glow = 0.3,
			proud = { 0.2, 0.3, 0.4 },
		},
		-- the far tower on side 240: { width, bottom, top } rows; a rim line on the crown, a rim strip on the body's left
		-- edge, windows { along, up } of `window` { width, height }
		tower = {
			side = 240,
			along = -2,
			rows = { { 8, 38, 96 }, { 12, 96, 104 }, { 4, 104, 116 }, { 2, 116, 118 } },
			proud = 0.5,
			rim = { line = 0.6, strip = 1, proud = 0.6, key = "rim" },
			windows = { { -1.5, 52, "warmNeon" }, { 1.5, 66, "oreNeon" }, { -1.5, 76, "warmNeon" }, { 1.5, 90, "oreNeon" } }, -- no warm one over +86
			window = { 1.5, 2 },
			key = "second",
		},
	},

	-- The ceiling (Floating): the moon's rind and two warm holes only right of the animal (ruling 4, minor 7: sides 195
	-- to 255, via Art.band), so a dark starfield band stays between the crust's edge and the Summit (B2); the stars as
	-- hanging cubes where the level I frames see the ceiling (M2: rings 68 to 110) and flat tiles further out.
	-- Fix round 1 (the Skeptic, W3: "plain white star cubes"): each star cube is a voxel star, three Neon bars `size`
	-- long and `bar` of it thick (snapped to 0.5) crossing at its centre, a stepped plus from every side; each tile a
	-- flat cross of two bars. Both keep paleNeon (the glow). No star cube over the Summit's top tier (now +116.5: a
	-- cube hangs to +116.7) or within `summitClear` of it. Fix round 2: none near the lighthouse's roof (its
	-- starClear); every third cube and tile cyan (`cool`).
	ceiling = {
		rind = { inner = 66, outer = 76, thick = 0.6, from = 195, to = 255, key = "rindDust" },
		-- holes { angle, ring, across }: warmNeon rounds `drop` under the rind; at +100 they sit in rows 0.31 to 0.33
		holes = { list = { { 241, 71, 4 }, { 245.5, 70.5, 4 } }, drop = 0.3 },
		cubes = { count = 34, sizes = { 1.5, 2, 2.5, 3 }, bar = 0.4, top = 119.7, near = 68, far = 110, from = 150, to = 250, apart = 3, tries = 400 },
		tiles = { count = 22, sizes = { 3, 4 }, bar = 0.4, thick = 0.3, near = 112, far = 156, from = 150, to = 250, apart = 3, tries = 400 },
		cool = 3, -- fix round 2: every third cube and every third tile is coolNeon (cyan), the rest paleNeon
		keepOut = 4, -- no star within this of a chain's anchor
		summitClear = 2, -- no star cube within this of the Summit's top tier (plan); the lighthouse: its starClear
	},
	-- Root chains hung from the ceiling (Floating, hung): a strand, then blocks stacked with no gap down to `bottom`
	-- (critique M1: +106; minor 6: the only thin part is the strand, above +116)
	chains = {
		list = { { 189, 150 }, { 217, 140 } },
		strand = { across = 1, from = 116 },
		blocks = { size = 6, keys = { "root", "rootRim", "root" }, yaw = { 0, 20, 0 } },
		bottom = 106,
	},

	-- Glowing pools at the pillars' feet (critique minor 11: a FaceCamera beam thins seen from above; the pools carry
	-- the pillars in the pass): glowNeon rounds `across` wide, `thick` tall, CutOK
	pools = { across = 6, thick = 0.2 },
	-- The light pillars (Beams, ruling 2), each a sleeve and a core between two attachments (top, bottom)
	beams = {
		sleeve = { width = 5, color = "glow", transparency = { 0.55, 0.8 }, emission = 1 },
		core = { width = 1.2, color = "beamCore", transparency = { 0.15, 0.5 }, emission = 1 },
	},
	texture = {
		smoke = "rbxasset://textures/particles/smoke_main.dds",
		sparkle = "rbxasset://textures/particles/sparkles_main.dds",
	},
	host = 1, -- an unseen emitter host's size
	effects = {
		motes = 1.3, -- each pillar's motes host, under the pillar's top
		dust = { list = { { 164, 150 }, { 232, 152 } }, ups = { 118, 78, 38 } }, -- the star-dust falls
		twinkles = { ring = 157, list = { { 165, 104 }, { 212, 110 }, { 228, 64 }, { 196, 30 } } },
		haze = { up = 119, list = { { 176, 100 }, { 222, 120 } } }, -- slow motes off the ceiling
		glint = { out = 0.6 }, -- a glint host's distance in front of a pane
	},
	-- Particle specs (Biome.emitter)
	particles = {
		motes = { rate = 3, lifetime = { 6, 8 }, speed = { 1, 2 }, size = { 0.4, 0.2 }, transparency = { 0.2, 0.6 }, fade = 0.15, spread = 10, emission = 1, colors = { "glow", "paleNeon" } },
		dust = { rate = 4, lifetime = { 12, 14 }, speed = { 2, 3 }, size = { 0.5, 0.3 }, transparency = { 0.3, 0.7 }, fade = 0.15, spread = 15, emission = 0.5, colors = { "crystalLit", "crystal" } },
		specks = { rate = 1.5, lifetime = { 1, 2 }, speed = { 0, 0 }, size = { 0.8, 1.6 }, transparency = { 0.2, 1 }, fade = 0.2, spread = 60, emission = 1, colors = { "oreNeon", "crystalLit" } },
		sparkles = { rate = 3, lifetime = { 2, 2 }, speed = { 0.5, 0.5 }, size = { 0.6, 0.2 }, transparency = { 0.1, 0.6 }, fade = 0.2, spread = 180, emission = 1, colors = { "crystalLit", "glow" } },
		twinkle = { rate = 1, lifetime = { 1.5, 2.5 }, speed = { 0, 0 }, size = { 1.2, 2.4 }, transparency = { 0.2, 1 }, fade = 0.3, spread = 180, emission = 1, colors = { "paleNeon", "crystalLit" } },
		haze = { rate = 1, lifetime = { 8, 10 }, speed = { 0.5, 1 }, size = { 3, 6 }, transparency = { 0.7, 0.95 }, fade = 0.2, spread = 60, emission = 0.3, colors = { "nebulaGlow", "back4" } },
		-- glint (pale): unused since fix round 2 (every pane is warm now); kept for a pale pane
		glint = { rate = 1.5, lifetime = { 0.8, 1.2 }, speed = { 0, 0 }, size = { 1.5, 0.5 }, transparency = { 0, 1 }, fade = 0.2, spread = 60, emission = 1, colors = { "paleNeon", "paleNeon" } },
		glintWarm = { rate = 1.5, lifetime = { 0.8, 1.2 }, speed = { 0, 0 }, size = { 1.5, 0.5 }, transparency = { 0, 1 }, fade = 0.2, spread = 60, emission = 1, colors = { "warmNeon", "paleNeon" } },
	},
}
