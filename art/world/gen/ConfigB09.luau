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
-- broken side is paint on it; every round is a stepped voxel round; one sky body (the far moon, seen at levels I and II); no
-- AnimalSpot on the wedge's top; nextMarker.neon[9] = glowPart.
-- Status: written 2026-12-09 from spec v002; built 2026-12-11 (all checks pass), council 5.8. Fix round 1 (2026-12-11,
-- research/phase3/b09_fix1_changes_v001.md): a darker wall in three steps with no tile, a darker ceiling, a lighter
-- Hotel, holes with a lit lip and a two-tone inside in varied sizes and outlines, a bigger summit (house, lantern, mice),
-- the far moon left of the animal, the Hotel's top leaning left, wall holes as explicit lists with three lit houses on
-- the right wall. Built 2026-12-11 (all checks pass), council 7.1. Fix round 2 (2026-12-11,
-- research/phase3/b09_fix2_changes_v001.md): values recalibrated on the fix 1 frames (the wedge 0.80, the wall 0.66 /
-- 0.64 / 0.575, the Hotel 0.75), small warm pools at the wedge's houses, a stepped shade band along the slope and rind
-- ribs on the level lines, small holes in clusters, the right wall filled beyond the Hotel with dark rind bands on the
-- level lines, and the moon lamp hung right of the animal at level I. Reviewed, not run.

local TOP = 256 / 3 -- line I/II
local MID = 128 / 3 -- line II/III

return {
	index = 9,
	key = "CheddarMoon",
	name = "Cheddar Moon",
	folder = "B09_CheddarMoon",
	seed = 909, -- the stars and the wall's holes (everything else is listed)
	strongTile = false, -- the soft tile, for a bright wall (BiomePalette[9].tile = "soft")
	-- Fix 1: no tile on the ceiling or the wall (it read as a checker, stopII_60 and stopII_75); the holes carry them
	ceilingTile = false,
	-- One floor, the hole floor, at the band's bottom; the hole's cheese wall is the backdrop on ring 128 (the world
	-- session's ruling 1: BiomeBuild's shell, so GroundFill and FloorEdges meet it at every level).
	terraces = {
		{ floor = 0.4, inner = 64, outer = 128 },
	},
	capTop = "floorTop", -- calm cream
	capTopTile = { 1 }, -- with the soft tile
	capLip = 2,
	capLipColor = "rind", -- a plain golden lip at the pit edge (the pass's level mark)
	-- The cheese wall on ring 128, top first, one colour per level and no tile (fix 1): level I renders about 0.66,
	-- level II 0.64, level III 0.575 (fix 2), under the cream wedge's 0.80. The seams at the level lines are level marks,
	-- each under a dark rind band (wallBands).
	-- 104 / 3 + 128 / 3 + (128 / 3 - 0.4) = 119.6
	backdrop = {
		ring = 128,
		bands = { { 104 / 3, "wallHigh" }, { 128 / 3, "wallMid" }, { 128 / 3 - 0.4, "wallLow" } },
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
		-- Values are the frames' Oklab L on a vertical face away from lights. Fix 2 refitted them on the fix 1 frames
		-- (Contrast 0.28): (208, 168, 48) rendered 0.72 to 0.74 (fix 1 aimed at 0.63), (188, 150, 44) 0.65, the wedge's
		-- (255, 244, 204) 0.895, its lip (255, 252, 236) 0.913, the ceiling 0.604, the blue 0.295. The new fit is within
		-- 0.02 of all eight samples.
		-- BiomeBuild's keys
		ceiling = Color3.fromRGB(176, 138, 44), -- the crust from inside: about 0.6 (was 0.83 and read brighter than the wall)
		plate = Color3.fromRGB(255, 240, 179), -- the name plates: the cap's cream
		plateText = Color3.fromRGB(24, 100, 180), -- the names: the accent darkened (L 0.50 on 0.95)
		recess = Color3.fromRGB(112, 70, 24), -- Biome.alcove only (not used); given so no shell path can assert
		floorTop = Color3.fromRGB(246, 222, 140), -- capTop: the hole floor, calm cream
		rind = Color3.fromRGB(206, 138, 40), -- capLipColor, trim stripe 3, the wedge's outline, porches, masts
		-- The cheese wall (backdrop bands), darker going down: dark goldenrod, not orange (the Hotel keeps the orange)
		wallHigh = Color3.fromRGB(192, 154, 45), -- level I: about 0.66 (fix 2; (214, 174, 50) rendered about 0.75)
		wallMid = Color3.fromRGB(186, 148, 43), -- level II: about 0.64 (fix 2; (208, 168, 48) rendered 0.72 to 0.74)
		wallLow = Color3.fromRGB(166, 132, 38), -- level III: about 0.575 (fix 2; (188, 150, 44) rendered 0.65)
		wallRind = Color3.fromRGB(150, 96, 28), -- the dark rind bands on the level lines: about 0.47
		-- The Great Wedge: the only cream mass, a step under the pale floor (fix 2: it rendered 0.895, 0.98 by the lights)
		wedge = Color3.fromRGB(222, 204, 158), -- about 0.80, warmer than the floor's Limestone
		wedgeShade = Color3.fromRGB(196, 178, 134), -- the stepped shade band along the slope: about 0.72
		-- Holes everywhere: a lit lip (lighter than the face it is cut in), the shadow under the lip at the top of the
		-- inside, the lit back as a crescent at the bottom (fix 2)
		lipWedge = Color3.fromRGB(244, 234, 206), -- on the cream wedge: about 0.88 on 0.80 (fix 2: it rendered 0.91, white)
		lipWall = Color3.fromRGB(226, 198, 108), -- on the wall and round the ceiling holes: about 0.785 on 0.65
		lipHotel = Color3.fromRGB(240, 218, 140), -- on the Hotel: about 0.84 on 0.75
		holeDeep = Color3.fromRGB(90, 64, 40), -- the shadow: about 0.23, brown, not red
		holeBack = Color3.fromRGB(166, 126, 64), -- the lit back: about 0.5
		-- The Hole Hotel: lighter than the new wall by 0.1 or more, its rim lighter still
		hotel = Color3.fromRGB(232, 174, 48), -- about 0.75 unlit (fix 2: (248, 190, 54) rendered 0.82 lit)
		hotelRim = Color3.fromRGB(246, 230, 180), -- about 0.865 (fix 2: it rendered 0.95, over the wedge)
		-- Sky and space (the moon's broken side, painted; the palette's back1 to back3 are the bands of it)
		skyHole = Color3.fromRGB(62, 70, 134), -- the ceiling's sky patch and holes: the palette's back1
		moonFar = Color3.fromRGB(236, 204, 104), -- the far cheese moon
		moonFarShade = Color3.fromRGB(196, 156, 64), -- its craters
		-- Mice, ropes, lanterns, strings
		ropeBlue = Color3.fromRGB(36, 112, 196), -- rope ladders
		lanternFrame = Color3.fromRGB(40, 124, 214), -- moonglow lantern frames, the wedge's lantern arm
		string = Color3.fromRGB(255, 226, 120), -- melted cheese strings and the Big Stretch's ropes
		mouse = Color3.fromRGB(212, 204, 226), -- light grey-lilac (chroma 0.035: not pink), never yellow; about 0.77, so a
		-- mouse reads on the darker wall and the blue
		mouseEar = Color3.fromRGB(184, 174, 204),
		dimple = Color3.fromRGB(226, 190, 90), -- floor dimples
		-- Neon
		windowNeon = Color3.fromRGB(204, 112, 26), -- lit windows: measured warm gold in this biome's frames (pale oranges
		-- render lemon; (226, 96, 24) renders orange)
		starNeon = Color3.fromRGB(220, 230, 255), -- stars: renders white
		-- the lights' colours (never a part)
		lightWarm = Color3.fromRGB(255, 214, 150),
		lightEmber = Color3.fromRGB(255, 184, 100), -- the wedge's house lights (fix 2): a gold pool, not a white halo
		lightCool = Color3.fromRGB(226, 236, 255),
	},
	-- The lead and the hero stream in whole (a set, read by name)
	atomic = { GreatWedge = true, HoleHotel = true },
	heroesOnly = false, -- true builds the shell, the landing, the lead and the hero only (a greybox for the views)
	limits = { lights = 12, emitters = 30 }, -- ruling R5; B9.build asserts both

	-- A stepped voxel round (the world session's ruling 3): centred boxes whose corners step round the circle, as shares
	-- of the round's { width, height }. A round names its outline in `shapes`; without a name it takes two boxes under
	-- `mid` across, three under `big`, else four. Sizes snap to `snap` studs. `reach` is how far a round's corner stands
	-- from its centre, as a share of its across (the ceiling holes' asserts; they take the default outlines).
	round = {
		mid = 10,
		big = 20,
		shapes = { -- fix 2: four outlines, so the repeat breaks
			two = { { 1, 0.5 }, { 0.5, 1 } },
			three = { { 1, 0.43 }, { 0.71, 0.71 }, { 0.43, 1 } },
			four = { { 1, 0.33 }, { 0.87, 0.6 }, { 0.6, 0.87 }, { 0.33, 1 } },
			cushion = { { 1, 0.6 }, { 0.8, 0.8 }, { 0.6, 1 } }, -- squarer
		},
		snap = 0.5,
		reach = 0.56, -- the two-box round's corner is 0.559 of its across
	},
	-- A hole, read as a recess lit from above (fix 2): the lip round, the hole's full size (`lip` proud, lighter than the
	-- face); the inside, `inner` of its size and set `lift` of its height higher, so the lip is a thin line at the top and
	-- a lit sill at the bottom; on the inside the shadow round (`shadowProud`, the darkest) and the lit back
	-- (`backProud`): each of the shadow round's boxes again with its top cut down by `shadow` of the inside's height, so
	-- a lighter crescent shows at the bottom and the dark stays at the top. A house adds a door on the inside's foot and
	-- one or two lit windows (`window`, shares of the hole's width and height, up from the inside's centre). Every
	-- piece is paint: `houseProud` is the most, at most 0.6 (drop.flat).
	hole = {
		lip = 0.2,
		inner = 0.72,
		lift = 0.1,
		shadowProud = 0.35,
		backProud = 0.45,
		shadow = 0.5,
		door = { 0.2, 0.34 }, -- width (share of the width), height (share of the height)
		window = { size = 0.16, along = 0.2, up = 0.06 },
		houseProud = 0.55,
	},
	ladder = { rail = 0.6, apart = 2.4, rung = { 3, 0.5 }, every = 3.5 }, -- two rails, rungs (rope ladders, paint)
	-- 1.5 times the first build's mouse (fix 3: readable lookouts): 3 studs tall
	mouse = { body = { 3, 1.8, 3.6 }, head = { 1.8, 0.9 }, ear = { 1.2, 0.9, 0.3 }, tail = { 0.45, 3 } }, -- head: size, lift
	lantern = { base = { 4, 0.6 }, body = { 3.4, 3.8 }, pane = { 3.8, 2.4, 3 }, cap = { 4.4, 0.8 }, hook = 0.6, paneLift = 0.4 },

	-- The lead, the Great Wedge, at 180: Kit.frame(cfg, 180, 74, band bottom). The triangle face is the plane in = 0 (ring
	-- 74), the body runs to in = -depth. The tall end at along -46 (148 degrees), the flat top to along -14 at +115, the
	-- slope at 55 degrees down to the floor at along +66.5 (222 degrees): one WedgePart from -1 (in the floor's cap).
	-- Fix 3: the top is one stud lower (+115, was +116), so the lookout mice can be 3 studs tall and still end at +118.
	lead = {
		angle = 180, -- BiomeReveal reads lead.angle
		ring = 74,
		depth = 20,
		tallEnd = -46,
		topRight = -14,
		top = 115,
		slope = 55,
		bury = 1,
		rind = { width = 2.5, proud = 0.3, top = 112.5, tallTo = -43.5, base = { 0.4, 2.4, 64 }, slopeFrom = 112.5, slopeTo = 3, inset = 1.45 },
		margin = { left = -42.5, top = 111.5, bottom = 3.4, slope = 3.5 }, -- every hole inside the rind bands (critique minor 1); slope: along, clear of the slope's strip
		-- Holes { along, up, width, height, outline, windows, section }: windows 0 is a plain hole, 1 or 2 a house (a door
		-- and that many lit windows). Fix 2 of round 1: sizes 9 to 26, four outlines, no two alike in a row. Round 2: sizes
		-- 4 to 26 (a bigger middle house and low hole, three holes made smaller, thirteen small holes in clusters by the
		-- big ones), none crossing a rib (asserted). The order keeps hole 5 the row's middle house (ladder 2, the glint).
		holes = {
			-- high (level I): the summit house, wide, with two lit windows (fix 3), and two holes under it (seen at +93
			-- and +86.3, so the two top stops differ)
			{ -30, 104.5, 21, 14, "four", 2, "high" },
			{ -35, 92, 10, 9, "three", 0, "high" },
			{ -19, 91.5, 12, 11, "cushion", 0, "high" },
			-- mid (level II): the row of three houses, raised so +75.3 sees their windows, and three holes
			{ -35, 76, 15, 14, "four", 1, "mid" },
			{ -16, 77, 19, 14, "cushion", 1, "mid" }, -- round 2: the biggest of the row (was 16 wide)
			{ 1.5, 72, 11, 11, "three", 1, "mid" }, -- round 2: the smallest (was 13 by 13 at -0.5, +73)
			{ -37, 55, 10, 9, "two", 0, "mid" },
			{ -6, 55, 12, 11, "three", 0, "mid" },
			{ 13.5, 59, 9, 10, "two", 0, "mid" },
			-- low (level III): four holes round the Big Hole
			{ 6, 16, 18, 16, "cushion", 0, "low" }, -- round 2: bigger (was 16 by 14)
			{ 24, 8.5, 11, 10, "three", 0, "low" },
			{ 37, 10, 7, 6, "two", 0, "low" }, -- round 2: smaller (was 9 by 8)
			{ -1, 33, 6, 5, "two", 0, "low" }, -- round 2: smaller (was 10 by 9)
			-- round 2: small holes, 4 to 6 across, in twos and threes by the big ones (stopIII_1 read a field of
			-- near-identical holes)
			{ -10, 98, 4, 4, "two", 0, "high" },
			{ -4, 89, 4, 4, "two", 0, "high" },
			{ -40, 64, 4, 4, "two", 0, "mid" },
			{ -26, 62, 5, 5, "two", 0, "mid" },
			{ -22, 49, 6, 5, "three", 0, "mid" },
			{ 4, 46, 4, 4, "two", 0, "mid" },
			{ 20, 47, 6, 5, "three", 0, "mid" },
			{ 24, 27, 5, 5, "two", 0, "low" },
			{ 36, 22, 4, 4, "two", 0, "low" },
			{ -8, 20, 4.5, 4.5, "two", 0, "low" },
			{ -40, 8, 5, 5, "two", 0, "low" },
			{ -40, 30, 4, 4, "two", 0, "low" },
			{ 12, 30, 5, 4, "two", 0, "low" },
		},
		bigHole = { -24, 26, 26, 24, "four", 2, "low" }, -- the biggest house (hole 0), as a hole above
		porches = { { -32, -16, MID - 1, MID, "low" }, { -40, -24, TOP - 1, TOP, "high" } }, -- rind slabs on the level lines
		-- Relief (fix 2 of round 2: "one huge, flat, over-bright cream plane"), all paint and CutOK:
		--   ribs  rind ribs across the face on the level lines { up from, up to }, from the tall end's rind to under the
		--         slope's rind (the porches stand on them; the wall's dark rind bands carry the same lines)
		--   edge  a stepped shade band along the slope: steps `step` tall and `width` wide, each with its outer corner
		--         `inset` inside the slope line at its top, from +`from` to +`to`; under the slope's rind (0.3), the
		--         lips (0.2) and the ribs (0.25), so the rind covers the small cream triangles between the steps
		ribs = { { MID - 1, MID }, { TOP - 1, TOP } },
		ribProud = 0.25,
		edge = { step = 4, width = 5, inset = 0.2, from = 3, to = 112.5, proud = 0.1 },
		porchOut = 4, -- a 4-stud animal (3.6 deep) fits (critique minor 4)
		-- The moonglow lantern, 1.35 times the strings' (fix 3): its bottom at +108.2 (rule 2's window starts at +108), its
		-- hook up to an arm lying on the top and reaching out over the face { bottom, top, half its width, back }
		lantern = { along = -15.5, inn = 4, bottom = 108.2, scale = 1.35, arm = { 115, 116.5, 0.5, 3 } },
		mice = { -42, -36, -21 }, -- three lookouts sitting on the top edge, along; their heads toward the pit
		mouseIn = -1.2, -- their bodies on the top, their heads over the edge
		ladders = { { -24, 2.4, 0 }, { -16, MID, 5 } }, -- { along, from, up to the door of hole n (0: the Big Hole) } (critique minor 6)
		ladderProud = 0.4, -- over the lip (0.2), under the house parts (0.55); a ladder never crosses an inside
		lights = {
			-- round 2: small gold pools at the houses, 4 studs out (was 8), ranges 14 to 16 (was 24 to 28), brightness 0.5
			-- to 0.6 (was 0.9 to 1.2): the cream by them rendered 0.97 to 0.99, white halos
			{ name = "SummitLight", at = { -30, 104.5, 4 }, range = 14, brightness = 0.6, color = "lightEmber" },
			{ name = "LanternLight", at = { -15.5, 112, 4 }, range = 12, brightness = 0.6, color = "lightCool" },
			{ name = "RowLight", at = { -18, 77, 4 }, range = 16, brightness = 0.5, color = "lightEmber" },
			{ name = "BigHoleLight", at = { -24, 26, 4 }, range = 16, brightness = 0.6, color = "lightEmber" },
		},
	},

	-- The Hole Hotel at 234: Kit.frame(cfg, 234, 110, band bottom). Three studded blocks, tops on the level lines; the top
	-- block turned `tilt` degrees about the in-axis (Round), its bottom face's centre at (0, TOP, top.inn). The turn is
	-- CFrame.Angles(0, 0, -tilt): a negative tilt leans the top to -X, toward the wedge and the animal (fix 3: its
	-- right edge was on the HUD's right fifth at every stop, x 0.80; leaning left it ends by x 0.75, measured on the
	-- stop pose).
	hotel = {
		angle = 234,
		ring = 110,
		low = { -12, 12, -1, MID, -8, 8 },
		mid = { -10, 10, MID, TOP, -8, 4 },
		top = { size = Vector3.new(20, 26, 8), inn = -4, tilt = -22 },
		rim = { width = 1.5, lip = 1.2, proud = 0.3 },
		-- holes { along, up, width, height, outline, windows }, as the wedge's; each inside its face's rims (asserted)
		holes = {
			low = { { -3.5, 24, 13, 15, "four", 1 }, { 5.5, 11, 10, 9, "three", 0 }, { 7, 36, 7, 8, "two", 0 } },
			mid = { { -1.5, 54, 14, 12, "cushion", 1 }, { 0, 73, 12, 14, "four", 1 } },
			top = { { 0, 12, 14, 13, "four", 1 } }, -- in the top block's own face frame: up from its bottom face
		},
		mast = { along = -2, inn = -4, size = 1, bottom = 110, top = 116, tip = { 2, 1 } }, -- on the top's high side
		spots = { { "HotelLedge", 6, MID, 6 }, { "HotelBalcony", -5, TOP, 2 } }, -- { name, along, top, in }
		lights = { -- 0.55 (was 0.7): the lighter Hotel stays under the wedge
			{ name = "HotelTopLight", at = { 0, 100, 12 }, range = 18, brightness = 0.55, color = "lightWarm" },
			{ name = "HotelLight", at = { 0, 64, 12 }, range = 20, brightness = 0.55, color = "lightWarm" },
			{ name = "HotelLowLight", at = { 0, 22, 14 }, range = 20, brightness = 0.55, color = "lightWarm" },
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
		-- the one sky body (ruling 5): the far cheese moon, just left of the animal at every level I and II stop (fix 3; it
		-- was behind the animal at level I): side 195, along -9, measured whole and in the clear frame at x 0.41 to 0.445.
		-- Craters { along, up, across } from its centre. Depths: stars 0.25 < moon 0.35 < craters 0.45 (critique B1: a star
		-- under the moon is hidden, no assert)
		moon = { angle = 191, up = 108, across = 14, proud = 0.35, craters = { { 2.5, 2.5, 4.5 }, { -3, -1.5, 3.5 }, { 1.5, -4, 2.5 } }, craterProud = 0.45 },
	},

	-- Wall paint (Props, one model per side): holes, mouse houses, ladders and masts, only where a camera looks (critique
	-- M3). Fix 2 and 4: explicit lists (no seed decides anything), placed from a ray cast of the stop frames with the
	-- Hotel leaning left: side 150 along -10 to 0 (x 0 to 0.07), side 210 along 6 to 15 at level III (x 0.57 to 0.59),
	-- side 225 along -16 to 6 (x 0.6 to 0.67, and to 15 at level I), side 240 along -3 to 7 at levels II and III and
	-- -12 to 7 at level I (x 0.72 to 0.8); side 135 and side 240 behind the Hotel for the fall. Each hole { along, up,
	-- width, height, outline, windows, extra }: extra "ladder" hangs `ladder` studs under a house's door, "mast" stands
	-- over a house. Asserted at build start: on its side (wallMargin inside the corners), between the floor and the
	-- ceiling (`margin`), no two overlapping (a house's own ladder or mast excepted), none under the painted break.
	-- Round 2 (no plain wall beyond the Hotel: stopII_60, stopII_44, stopIII_33): side 240 along 5 to 16 (x 0.76 to 0.84)
	-- and side 255 (x 0.84 to 1, under the HUD's right fifth) at every level, from a ray cast of the stop frames.
	wallPaint = {
		sides = {
			[135] = {
				{ -6, 20, 14, 12, "four", 1, "ladder" },
				{ 7, 38, 9, 8, "two", 0 },
				{ 4, 64, 16, 14, "cushion", 1, "ladder" },
				{ -9, 84, 10, 9, "three", 0 },
				{ -3, 104, 12, 12, "three", 1, "mast" },
			},
			[150] = {
				{ -5, 22, 15, 13, "four", 1, "ladder" },
				{ -7, 44, 9, 9, "two", 0 },
				{ -4, 66, 13, 14, "three", 1, "ladder" },
				{ -2, 86, 10, 8, "two", 0 },
			},
			[210] = { { 10, 22, 11, 10, "three", 0 } },
			[225] = {
				{ -6, 30, 14, 13, "four", 1, "ladder" },
				{ -11.5, 10, 9, 8, "two", 0 },
				{ -1, 9, 9, 8, "two", 0 },
				{ -11, 56, 10, 10, "three", 0 },
				{ 0, 50, 9, 8, "two", 0 },
				{ -6, 78, 17, 14, "four", 2, "ladder" }, -- fix 4: lit house, level II (WallLightII)
				{ -7, 107, 14, 12, "cushion", 2, "mast" }, -- fix 4: lit house, level I, left of the Hotel (WallLightI)
			},
			[240] = {
				{ 2, 26, 10, 9, "three", 0 },
				{ 3, 62, 9, 10, "two", 0 },
				{ -10, 40, 12, 11, "three", 0 }, -- behind the Hotel: the fall
				{ -4, 106, 15, 13, "four", 2, "mast" }, -- fix 4: lit house, level I, right of the Hotel (WallLightIRight)
				-- round 2: beyond the Hotel, x 0.76 to 0.84
				{ 11.5, 8, 8, 7, "two", 0 },
				{ 11.5, 18, 8, 8, "cushion", 0 },
				{ 11, 30, 5, 5, "two", 0 },
				{ 10.5, 50, 11, 10, "three", 1, "ladder" },
				{ 13, 64, 5, 5, "two", 0 },
				{ 12, 75, 8, 9, "two", 0 },
				{ 10, 92, 10, 9, "cushion", 0 },
				{ 12.5, 106, 6, 6, "two", 0 },
			},
			[255] = { -- round 2: x 0.84 to 1 at every stop
				{ -9, 13, 13, 11, "four", 1, "ladder" },
				{ 5, 24, 10, 9, "three", 0 },
				{ -12, 32, 8, 7, "two", 0 },
				{ 7, 7, 6, 5, "two", 0 },
				{ -1, 38, 5, 5, "two", 0 },
				{ -6, 58, 14, 12, "cushion", 1, "ladder" },
				{ 7, 49, 7, 6, "three", 0 },
				{ 8, 70, 9, 9, "two", 0 },
				{ -13, 74, 6, 6, "two", 0 },
				{ -4, 101, 13, 12, "four", 2, "mast" },
				{ -13, 90, 6, 6, "two", 0 },
				{ 8, 110, 7, 6, "two", 0 },
				{ 9, 92, 8, 8, "cushion", 0 },
			},
		},
		margin = 0.5, -- over the floor (+0.4) and under the ceiling (+120)
		ladder = 6,
		ladderProud = 0.4,
		mast = { width = 1, height = 3.5, tip = { 2, 1.5 }, gap = 0.5, proud = 0.3, tipProud = 0.5 },
	},
	-- Dark rind bands on the level lines (round 2: the cheese reads as a volume, Skeptic), one box per flat side across
	-- its whole width, so the sides' bands meet in the corners: { up from, up to } on each side in `sides`; under the
	-- lips (0.2). Sides 210 and 195 are left out (the break covers the level lines there).
	wallBands = {
		sides = { 135, 150, 225, 240, 255 },
		list = { { MID - 1, MID + 1 }, { TOP - 1, TOP + 1 } },
		proud = 0.1,
		color = "wallRind",
	},
	-- Fix 1 and 4: warm pools at the three lit wall houses, `out` studs in front of the wall (lights 8 to 11 of 12)
	-- { name, at = { side, along, up, out }, range, brightness, color }
	wallLights = {
		{ name = "WallLightII", at = { 225, -6, 76, 7 }, range = 20, brightness = 1.0, color = "lightWarm" },
		{ name = "WallLightI", at = { 225, -7, 105, 7 }, range = 16, brightness = 0.9, color = "lightWarm" },
		{ name = "WallLightIRight", at = { 240, -4, 104, 7 }, range = 18, brightness = 1.0, color = "lightWarm" },
	},

	-- The ceiling: the sky patch (strips across the frame at `angle`, { out from, out to, half width }), its stars, the
	-- round holes (each { angle, ring, across }; every corner kept in rings `near` to `far`: critique M2; fix 1: three
	-- more on the left, where the level I stops see the ceiling, each clear of the sky patch, asserted), two strings.
	skyPatch = {
		angle = 178,
		thick = 0.2,
		strips = { { 68, 76, 24 }, { 76, 84, 34 }, { 84, 92, 42 }, { 92, 100, 50 }, { 100, 108, 56 }, { 108, 116, 52 }, { 116, 124, 28 } },
		stars = { count = 16, sizes = { 2, 3 }, thick = 0.2, inset = 2 },
	},
	ceilingHoles = {
		list = { { 214, 94, 14 }, { 222, 80, 8 }, { 226, 104, 24 }, { 238, 86, 14 }, { 216, 116, 8 }, { 244, 108, 8 }, { 140, 100, 16 }, { 146, 80, 10 }, { 132, 114, 10 } },
		rimExtra = 4, -- the rim round (lipWall) is this much wider than the sky round
		rim = 0.2,
		sky = 0.4,
		near = 66.5, -- under the slab, clear of the trim
		far = 127.5, -- in front of the wall
	},
	-- Round 2 (level I still the weakest): the first string is now the moon lamp, right of the animal at every level I
	-- stop: a lantern `scale` times the strings' (11.6 tall) on two cheese strings in a V from the crust (`vee`: half its
	-- width at the top, its top), its bottom at +104.5 (hangFloor +101). Under hangThin (+110) every part is 6 or more
	-- across: its panes are `paneDeep` deep (6 at scale 2; the body's corners still show as posts). Its whole width
	-- stays outside ring 64.2 (bulbClear). Measured on the stop pose: x 0.586 to 0.635, rows 0.37 to 0.48 at +100, 0.30
	-- to 0.42 at +93, 0.24 to 0.37 at +86.3, and 0.13 to 0.28 at +75.3. Its light is the twelfth of 12.
	strings = {
		list = {
			{
				angle = 222,
				ring = 70, -- 69 put the glint host 0.51 inside the dig cylinder (world session, 2026-12-11)
				bottom = 104.5,
				scale = 2,
				paneDeep = 3,
				vee = { 6, 120.5 },
				light = { name = "MoonLampLight", range = 18, brightness = 0.8, color = "lightCool" },
			},
			{ angle = 138, ring = 80 },
		},
		points = { { -8, 120.5 }, { -2.5, 111.2 }, { 2.5, 111.2 }, { 8, 120.5 } }, -- { along, up }: three bars (no vee)
		thick = 1.2,
		lanternBottom = 110.2,
		climber = { list = 2, along = -5, bottom = 116 }, -- one mouse on the second string (round 2: the first is the lamp)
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

	-- Particles (Biome.emitter; built-in sprites only): 22 emitters (cap 30; round 2 adds the moon lamp's glint).
	-- colors = { at birth, at death }. Every end size 0.8 or more. emit() checks the rise of every emitter whose
	-- direction is Top or whose spread is over 90.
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
	-- Lights: lead.lights (4), hotel.lights (3), wallLights (3) and the moon lamp (1): 11, and the landing's: 12 of 12.
}
