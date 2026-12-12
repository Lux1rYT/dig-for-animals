--!strict
-- Config.B09, Cheddar Moon: biome 9's part of WorldConfig (WorldConfig requires this module as Config.B09; its banner
-- comment sits in WorldConfig.luau). The design is research/phase3/b09_cheddar_moon_spec_v002.md; every stud and colour
-- of Biome09 comes from here, the shell's from WorldConfig.Shared, the palette from BiomePalette[9].
-- Units: heights are band studs above the band's bottom (world y = band bottom + height) unless a key says otherwise;
-- rings are studs from the pit's axis; angles as everywhere (0 = north, clockwise). In a frame (Kit.frame, a wall face
-- from Biome.onWall, the lead's or the hero's frame) "along" is studs clockwise (+X), "in" is studs toward the pit (+Z),
-- "up" is +Y. At the south (the lead at 180) clockwise is WEST: along < 0 is east, left in the stop frames.
-- Box rows: { along from, along to, up from, up to, in from, in to }. Holes: { along, up, across, house }.
-- The views are the Shovel Drop's: the stop pose (tilt 15, side 5) and the fall. Stops: level I +100 to +86.3, level
-- II +75.3 to +43.7, level III +32.7 to +1. The cut rule and the edge rule as biomes 6 to 8 with the rulings in force
-- (Round for the Hole Hotel's top block); no new ruling. B9.cutRisks checks both.
-- The world session's rulings of 2026-12-09: the wall is BiomeBuild's (the backdrop on ring 128, cheese), the moon's
-- broken side is paint on it; every round is a stepped voxel round; one sky body (the far moon, seen at level II); no
-- AnimalSpot on the wedge's top; nextMarker.neon[9] = glowPart.
-- Status: written 2026-12-09 from spec v002; reviewed, not run (no Luau compiler on this PC, Studio not opened).

local TOP = 256 / 3 -- line I/II
local MID = 128 / 3 -- line II/III

return {
	index = 9,
	key = "CheddarMoon",
	name = "Cheddar Moon",
	folder = "B09_CheddarMoon",
	seed = 909, -- the stars and the wall's holes (everything else is listed)
	strongTile = false, -- the soft tile, for a bright wall (BiomePalette[9].tile = "soft")
	ceilingTile = true, -- the crust overhead carries our tile
	-- One floor, the hole floor, at the band's bottom; the hole's cheese wall is the backdrop on ring 128 (the world
	-- session's ruling 1: BiomeBuild's shell, so GroundFill and FloorEdges meet it at every level).
	terraces = {
		{ floor = 0.4, inner = 64, outer = 128 },
	},
	capTop = "floorTop", -- calm cream
	capTopTile = { 1 }, -- with the soft tile
	capLip = 2,
	capLipColor = "rind", -- a plain golden lip at the pit edge (the pass's level mark)
	-- The cheese wall on ring 128, top first: levels I and II in the palette's yellow, level III a step darker (the cream
	-- wedge's foot steps 0.14 against it; the seam at +42.667 is a level mark). 104 / 3 + 128 / 3 + (128 / 3 - 0.4) = 119.6
	backdrop = {
		ring = 128,
		bands = { { 104 / 3, "cliff", tile = true }, { 128 / 3, "cliff", tile = true }, { 128 / 3 - 0.4, "wallLow", tile = true } },
	},
	trim = { { 2, "ceiling" }, { 4, "cliff", tile = true }, { 2, "rind" } }, -- under the client's crust in every drop
	nameSides = { 6, 12, 18 },
	wallMargin = 0.5, -- every wall piece ends this far inside its flat side's corner (fits()); the break reaches the corners
	-- The Shovel Drop's numbers this biome is designed for. Read by B9.cutRisks and the build's asserts.
	--   stops     the stop heights per level (III, II, I), exact
	--   reach     the dirt's reach per level: the cheese wall (128) at every level
	--   walls     where each level's wall stands { ring, from, to } (the wall-mounted test, and the face the edge test
	--             measures from)
	--   edges     FloorEdges' rounded LEVELS for the edge rule
	--   roundTilt a Round part passes the edge rule when none of its faces lies within this many degrees of level
	drop = {
		stops = { { 1, MID - 10 }, { MID + 1, TOP - 10 }, { TOP + 1, 100 } },
		reach = { 128, 128, 128 },
		thin = 6,
		wallGap = 3,
		walls = { { 128, 0.4, MID }, { 128, MID, TOP }, { 128, TOP, 120 } },
		capFace = {},
		edges = { { 1, 32.7 }, { 43.7, 75.3 }, { 86.3, 100 } },
		flat = 0.6,
		minStep = 0.3,
		wallStuds = 8,
		roundTilt = 20,
		afloat = false,
	},
	hangFloor = 101, -- hung pieces end at +101 or higher (ruling R3)
	hangThin = 110, -- under it a hung part is 6 or more across, a ball or CutOK
	clear = 2, -- every standing top ends this far or more under the ceiling (+118)
	smokeClear = 4, -- rising particles end this far or more under the ceiling
	bulbClear = 64.2, -- every light bulb's nearest point is this far or more from the axis
	assertCut = true, -- B9.build runs the cut rule and the hung rule of B9.cutRisks and asserts both empty
	windows = { -- rule 1: a floor-standing top or a ledge is safe at these heights (band studs)
		{ -10, 1.3 },
		{ 40.7, 44 },
		{ 83.3, 86.6 },
		{ 108, 120 },
	},
	colors = {
		-- BiomeBuild's keys
		ceiling = Color3.fromRGB(240, 186, 52), -- the crust from inside: renders 0.75 from below; trim stripe 1
		plate = Color3.fromRGB(255, 240, 179), -- the name plates: the cap's cream
		plateText = Color3.fromRGB(24, 100, 180), -- the names: the accent darkened (L 0.50 on 0.95)
		recess = Color3.fromRGB(112, 70, 24), -- Biome.alcove only (not used); given so no shell path can assert
		floorTop = Color3.fromRGB(246, 222, 140), -- capTop: the hole floor, calm cream
		rind = Color3.fromRGB(206, 138, 40), -- capLipColor, trim stripe 3, the wedge's outline, porches, masts
		wallLow = Color3.fromRGB(236, 184, 48), -- the wall at level III, a step under the palette's cliff (renders 0.72)
		-- The Great Wedge: the only cream mass
		wedge = Color3.fromRGB(255, 244, 204), -- renders 0.86
		wedgeHoleRim = Color3.fromRGB(236, 206, 128), -- a hole's outer round on the wedge
		-- Holes everywhere
		holeRim = Color3.fromRGB(224, 160, 34), -- a hole's outer round on the wall and the Hotel; the ceiling holes' rims
		holeDeep = Color3.fromRGB(112, 70, 24), -- every hole's deep shadow (luminance 0.079)
		-- The Hole Hotel
		hotel = Color3.fromRGB(232, 160, 40), -- renders 0.67: a step under the wall
		hotelRim = Color3.fromRGB(255, 236, 170), -- the lighter rim (brief v5 point 9)
		-- Sky and space (the moon's broken side, painted; the palette's back1 to back3 are the bands of it)
		skyHole = Color3.fromRGB(62, 70, 134), -- the ceiling's sky patch and holes: the palette's back1
		moonFar = Color3.fromRGB(236, 204, 104), -- the far cheese moon
		moonFarShade = Color3.fromRGB(196, 156, 64), -- its craters
		-- Mice, ropes, lanterns, strings
		ropeBlue = Color3.fromRGB(36, 112, 196), -- rope ladders
		lanternFrame = Color3.fromRGB(40, 124, 214), -- moonglow lantern frames, the wedge's lantern arm
		string = Color3.fromRGB(255, 226, 120), -- melted cheese strings and the Big Stretch's ropes
		mouse = Color3.fromRGB(176, 168, 190), -- grey-lilac (chroma 0.032: not pink), never yellow
		mouseEar = Color3.fromRGB(150, 140, 168),
		dimple = Color3.fromRGB(226, 190, 90), -- floor dimples
		-- Neon
		windowNeon = Color3.fromRGB(204, 112, 26), -- lit windows: biome 7's measured warm gold. Measure first (spec v002 5.6)
		starNeon = Color3.fromRGB(220, 230, 255), -- stars: renders white
		-- the lights' colours (never a part)
		lightWarm = Color3.fromRGB(255, 214, 150),
		lightCool = Color3.fromRGB(226, 236, 255),
	},
	-- The lead and the hero stream in whole (a set, read by name)
	atomic = { GreatWedge = true, HoleHotel = true },
	heroesOnly = false, -- true builds the shell, the landing, the lead and the hero only (a greybox for the views)
	limits = { lights = 12, emitters = 30 }, -- ruling R5; B9.build asserts both

	-- A stepped voxel round (the world session's ruling 3): centred boxes whose corners step round the circle, as shares
	-- of the round's across { width, height }: two boxes under `mid` across, three under `big`, else four. Sizes snap to
	-- `snap` studs. `reach` is how far a round's corner stands from its centre, as a share of its across (asserts).
	round = {
		mid = 10,
		big = 20,
		two = { { 1, 0.5 }, { 0.5, 1 } },
		three = { { 1, 0.43 }, { 0.71, 0.71 }, { 0.43, 1 } },
		four = { { 1, 0.33 }, { 0.87, 0.6 }, { 0.6, 0.87 }, { 0.33, 1 } },
		snap = 0.5,
		reach = 0.56, -- the two-box round's corner is 0.559 of its across
	},
	-- A hole: the outer round (`rim` proud) and a deep round `deep` of its across, set `lift` of it higher (`deepProud`), so
	-- a lit crescent shows at the bottom; a house adds a door on the deep round's foot and a lit window over it.
	hole = {
		rim = 0.2,
		deep = 0.7,
		lift = 0.15,
		deepProud = 0.35,
		door = { 0.2, 0.34 }, -- width, height (shares of the hole's across)
		window = { size = 0.16, along = 0.15, up = 0.12 }, -- from the deep round's centre
		houseProud = 0.45,
	},
	ladder = { rail = 0.6, apart = 2.4, rung = { 3, 0.5 }, every = 3.5 }, -- two rails, rungs (rope ladders, paint)
	mouse = { body = { 2, 1.2, 2.4 }, head = { 1.2, 0.6 }, ear = { 0.8, 0.6, 0.2 }, tail = { 0.3, 2 } }, -- head: size, lift
	lantern = { base = { 4, 0.6 }, body = { 3.4, 3.8 }, pane = { 3.8, 2.4, 3 }, cap = { 4.4, 0.8 }, hook = 0.6, paneLift = 0.4 },

	-- The lead, the Great Wedge, at 180: Kit.frame(cfg, 180, 74, band bottom). The triangle face is the plane in = 0 (ring
	-- 74), the body runs to in = -depth. The tall end at along -46 (148 degrees), the flat top to along -14 at +116, the
	-- slope at 55 degrees down to the floor at along +66.9 (222 degrees): one WedgePart from -1 (in the floor's cap).
	lead = {
		angle = 180, -- BiomeReveal reads lead.angle
		ring = 74,
		depth = 20,
		tallEnd = -46,
		topRight = -14,
		top = 116,
		slope = 55,
		bury = 1,
		rind = { width = 2.5, proud = 0.3, top = 113.5, tallTo = -43.5, base = { 0.4, 2.4, 64 }, slopeFrom = 113.5, slopeTo = 3, inset = 1.45 },
		margin = { left = -42.5, top = 112.5, bottom = 3.4, slope = 3.5 }, -- every hole inside the rind bands (critique minor 1); slope: along, clear of the slope's strip
		holes = {
			-- high (level I): the summit house and an 8
			{ -31, 104.5, 14, true, "high" },
			{ -18, 101, 8, false, "high" }, -- under the lantern, clear of the house
			-- mid (level II): the row of three houses and three 8s
			{ -35, 70, 14, true, "mid" },
			{ -18, 70, 14, true, "mid" },
			{ -1, 70, 14, true, "mid" },
			{ -37, 55, 8, false, "mid" },
			{ -10, 54, 8, false, "mid" },
			{ 12, 58, 8, false, "mid" },
			-- low (level III): three 14s and two 8s round the Big Hole
			{ 14, 16, 14, false, "low" },
			{ -4, 11, 14, false, "low" },
			{ 30, 11, 14, false, "low" },
			{ 4, 34, 8, false, "low" },
			{ 42, 9, 8, false, "low" },
		},
		bigHole = { along = -24, up = 28, across = 24, door = { 4.4, 8.4 }, windows = { size = 3, apart = 7, up = 3.4 } }, -- windows: up from the deep round's centre
		porches = { { -32, -16, MID - 1, MID, "low" }, { -40, -24, TOP - 1, TOP, "high" } }, -- rind slabs on the level lines
		porchOut = 4, -- a 4-stud animal (3.6 deep) fits (critique minor 4)
		lantern = { along = -18, inn = 4, bottom = 109.6, arm = { 115, 116, 0.5 } }, -- the arm: bottom, top, half its width
		mice = { -40, -26 }, -- sitting on the top edge, along; their heads toward the pit
		mouseIn = 0,
		ladders = { { -24, 2.4, 0 }, { -18, MID, 4 } }, -- { along, from, up to the door of hole n (0: the Big Hole) } (critique minor 6)
		ladderProud = 0.4, -- in front of the deep rounds (0.35) and the rind (0.3)
		lights = {
			{ name = "SummitLight", at = { -30, 106, 8 }, range = 26, brightness = 0.8, color = "lightCool" },
			{ name = "LanternLight", at = { -18, 112, 4 }, range = 16, brightness = 0.9, color = "lightCool" },
			{ name = "RowLight", at = { -20, 70, 8 }, range = 28, brightness = 0.9, color = "lightWarm" },
			{ name = "BigHoleLight", at = { -24, 28, 8 }, range = 24, brightness = 1.0, color = "lightWarm" },
		},
	},

	-- The Hole Hotel at 234: Kit.frame(cfg, 234, 110, band bottom). Three studded blocks, tops on the level lines; the top
	-- block turned `tilt` degrees about the in-axis (Round), its bottom face's centre at (0, TOP, top.inn).
	hotel = {
		angle = 234,
		ring = 110,
		low = { -12, 12, -1, MID, -8, 8 },
		mid = { -10, 10, MID, TOP, -8, 4 },
		top = { size = Vector3.new(20, 26, 8), inn = -4, tilt = 22 },
		rim = { width = 1.5, lip = 1.2, proud = 0.3 },
		holes = {
			low = { { -3.5, 24, 14, true }, { 6.5, 36, 8, false }, { 6, 12, 8, false } },
			mid = { { -1.5, 54, 14, true }, { -1.5, 73, 14, true } },
			top = { { 0, 12, 14, true } }, -- in the top block's own face frame: up from its bottom face
		},
		mast = { along = 2, inn = -4, size = 1, bottom = 110, top = 116, tip = { 2, 1 } },
		spots = { { "HotelLedge", 6, MID, 6 }, { "HotelBalcony", -5, TOP, 2 } }, -- { name, along, top, in }
		lights = {
			{ name = "HotelTopLight", at = { 0, 100, 12 }, range = 18, brightness = 0.7, color = "lightWarm" },
			{ name = "HotelLight", at = { 0, 64, 12 }, range = 20, brightness = 0.7, color = "lightWarm" },
			{ name = "HotelLowLight", at = { 0, 22, 14 }, range = 20, brightness = 0.7, color = "lightWarm" },
		},
	},

	-- The moon's broken side, painted on the wall (ring 128): strips { bottom, top, from angle, to angle, colour key }; each
	-- strip is split at the side corners into one box per side. Stepped wider going up and to the left (behind the
	-- summit at level I, right of the slope at level II and above the animal at level III: critique M1).
	breakSide = {
		proud = 0.2,
		strips = {
			{ MID, 50, 196, 214, "back3" },
			{ 50, 58, 190, 217.5, "back3" },
			{ 58, 66, 186, 217.5, "back2" },
			{ 66, 74, 182, 217.5, "back2" },
			{ 74, 80, 176, 217.5, "back1" },
			{ 80, TOP, 168, 217.5, "back1" },
			{ TOP, 94, 158, 217.5, "back1" },
			{ 94, 104, 150, 216, "back1" },
			{ 104, 114, 145, 214, "back1" },
			{ 114, 120, 142.5, 210, "back1" },
		},
		lip = { from = 196, to = 214, height = 1.5, proud = 0.25 }, -- the broken crust's rind under the lowest strip (+II/III)
		stars = { per = 140, proud = 0.25, small = 0.4, mid = 0.8, sizes = { 2, 3 }, cross = { 5, 1.2 }, minWidth = 6 },
		-- the one sky body (ruling 5): the far cheese moon, over the animal's head at level II, behind it at level I. Craters
		-- { along, up, across } from its centre. Depths: stars 0.25 < moon 0.35 < craters 0.45 (critique B1: a star under
		-- the moon is hidden, no assert)
		moon = { angle = 197, up = 102, across = 12, proud = 0.35, craters = { { 2, 2, 4 }, { -2.5, -1.5, 3 }, { 1.5, -3.5, 2.4 } }, craterProud = 0.45 },
	},

	-- Wall paint (Props, one model per side): holes, mouse houses, ladders, masts, only where a camera looks (critique M3).
	-- Zones per level { bottom, top }: 1 = III, 2 = II, 3 = I. Slots per zone (fixed rectangles, asserted disjoint at build
	-- start; critique B2): M (a 14, or a 24 on the big zones), S1 and S2 (8s); the big zones have no S1 or S2.
	wallPaint = {
		zones = { { 0.4, MID }, { MID, TOP }, { TOP, 120 } },
		sides = { [135] = { 1, 2, 3 }, [150] = { 1, 2 }, [210] = { 1 }, [225] = { 1, 2, 3 }, [240] = { 1, 2, 3 } },
		big = { [225] = { [1] = true, [2] = true }, [240] = { [1] = true } },
		sizes = { M = 14, big = 24, S = 8 },
		M = { along = { -9.35, -3 }, up = { 12, -12 }, upI = { 20, 21 } }, -- up: from the zone's bottom, from its top (zone I: from its bottom)
		big = { along = -4.35, up = { 14, 18 } },
		S1 = { along = { 8.5, 12.35 }, up = { 24, -7 } },
		S2 = { along = { 8.5, 12.35 }, up = { 5, 14 } },
		ladder = 6, -- under a house's door, zones III and II
		ladderProud = 0.3,
		mast = { width = 1, height = 3.5, tip = { 2, 1.5 }, gap = 0.5, proud = 0.3, tipProud = 0.5 }, -- zone I, over the house
	},

	-- The ceiling: the sky patch (strips across the frame at `angle`, { out from, out to, half width }), its stars, the
	-- round holes (each { angle, ring, across }; every corner kept in rings `near` to `far`: critique M2), two strings.
	skyPatch = {
		angle = 178,
		thick = 0.2,
		strips = { { 68, 76, 24 }, { 76, 84, 34 }, { 84, 92, 42 }, { 92, 100, 50 }, { 100, 108, 56 }, { 108, 116, 52 }, { 116, 124, 28 } },
		stars = { count = 16, sizes = { 2, 3 }, thick = 0.2, inset = 2 },
	},
	ceilingHoles = {
		list = { { 214, 94, 14 }, { 222, 80, 8 }, { 226, 104, 24 }, { 238, 86, 14 }, { 216, 116, 8 }, { 244, 108, 8 } },
		rimExtra = 4, -- the rim round is this much wider than the sky round
		rim = 0.2,
		sky = 0.4,
		near = 66.5, -- under the slab, clear of the trim
		far = 127.5, -- in front of the wall
	},
	strings = {
		list = { { 218, 84 }, { 138, 80 } }, -- { angle, ring }
		points = { { -8, 120.5 }, { -2.5, 111.2 }, { 2.5, 111.2 }, { 8, 120.5 } }, -- { along, up }: three bars
		thick = 1.2,
		lanternBottom = 110.2,
		climber = { list = 1, along = -5, bottom = 116 }, -- one mouse on the first string
	},

	-- The Big Stretch at 128, ring 100 (Flow): a studded puddle, three ropes of melted cheese to an hourglass waist and up
	-- into a studded ceiling lump; every rope end inside the puddle, the other ropes or the slab (EdgeOK).
	bigStretch = {
		angle = 128,
		ring = 100,
		puddle = { -9, 9, 0.4, 1.2, -9, 9 },
		ropes = {
			{ { -6, -1, 4 }, { -2.5, 56, 0 }, { -8, 121, 5 } }, -- { along, up, in }: foot, waist, top
			{ { 6, -1, 4 }, { 2.5, 56, 0 }, { 8, 121, 5 } },
			{ { 0, -1, -6 }, { 0, 56, -2.5 }, { 0, 121, -8 } },
		},
		rope = 6,
		overlap = 3, -- each segment runs this far past the waist into the other
		lump = { { -9, 9, 112, 116, -9, 9, "cliff" }, { -14, 14, 116, 120, -14, 14, "ceiling" } },
	},

	-- The floor: dimples (stepped rounds, flat paint) and five spots
	dimples = { list = { { 160, 118, 8 }, { 205, 120, 8 }, { 250, 112, 12 }, { 300, 100, 12 }, { 40, 110, 8 }, { 95, 112, 12 } }, thick = 0.2 },
	floorSpots = { { "FloorEast", 100, 96 }, { "FloorNorthEast", 40, 96 }, { "FloorWest", 262, 96 }, { "FloorNorthWest", 310, 96 }, { "FloorNorth", 330, 96 } },
	spot = { size = Vector3.new(3, 0.3, 3), color = "pop" }, -- every AnimalSpot pad

	-- Particles (Biome.emitter; built-in sprites only): 21 emitters (cap 30). colors = { at birth, at death }. Every end size
	-- 0.8 or more. emit() checks the rise of every emitter whose direction is Top or whose spread is over 90.
	texture = { smoke = "rbxasset://textures/particles/smoke_main.dds", sparkle = "rbxasset://textures/particles/sparkles_main.dds" },
	host = 1, -- the unseen host cube of an emitter that has no part of its own
	effects = {
		crumbs = { ring = 96, list = { { 140, 20 }, { 165, 60 }, { 212, 98 }, { 222, 20 }, { 246, 60 } } }, -- { angle, up }
		breakTwinkle = { ring = 126, list = { { 186, 100 }, { 200, 108 }, { 206, 64 }, { 210, 52 } } },
		patchTwinkle = { up = 119, list = { { 165, 100 }, { 190, 110 } } }, -- { angle, ring }
		dust = { up = 0.8, out = 0.5 }, -- moon dust over each porch, ledge and balcony: above its top, in front of its edge
		glint = { out = 1 }, -- in front of a window or a lantern's pane
		drip = { up = 56 },
	},
	particles = {
		crumbs = { rate = 1, lifetime = { 3, 4 }, speed = { 0.4, 0.8 }, size = { 0.9, 0.8 }, transparency = { 0.1, 0.6 }, fade = 0.2, spread = 30, colors = { "wedge", "cliff" } },
		twinkle = { rate = 2, lifetime = { 1, 2 }, speed = { 0, 0 }, size = { 1.2, 0.8 }, transparency = { 0, 0.4 }, fade = 0.25, spread = 180, emission = 1, colors = { "starNeon", "starNeon" } },
		patch = { rate = 1.5, lifetime = { 1, 2 }, speed = { 0, 0.2 }, size = { 1.2, 0.8 }, transparency = { 0, 0.4 }, fade = 0.25, spread = 60, emission = 1, colors = { "starNeon", "starNeon" } },
		dust = { rate = 0.8, lifetime = { 1.5, 2.5 }, speed = { 0.3, 0.6 }, size = { 1.2, 2 }, transparency = { 0.6, 0.95 }, fade = 0.3, spread = 60, sizeJitter = 0.2, colors = { "cap", "mouse" } },
		glint = { rate = 0.7, lifetime = { 1, 1.5 }, speed = { 0.2, 0.4 }, size = { 1.2, 0.8 }, transparency = { 0.1, 0.5 }, fade = 0.2, spread = 60, emission = 1, colors = { "windowNeon", "wedge" } },
		drip = { rate = 0.6, lifetime = { 2, 3 }, speed = { 1, 2 }, size = { 0.9, 0.8 }, transparency = { 0.1, 0.6 }, fade = 0.2, spread = 20, colors = { "string", "cliff" } },
	},
	-- Lights: lead.lights (4) and hotel.lights (3): 7, all on the lead and the hero, and the landing's: 8 of 12.
}
