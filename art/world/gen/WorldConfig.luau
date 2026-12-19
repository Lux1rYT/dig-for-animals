--!strict
-- Dig for Animals, the Vertical Biome World: every dimension in one place (WORLD_BRIEF.md section 5).
-- The generators in art/world/gen read this table and nothing else, so one edit here changes the whole world.
-- Angles are in degrees: 0 points north (-Z) and they grow clockwise seen from above (90 = east, +X).
-- Heights are studs above the pit centre at surface level (ORIGIN); down is negative.
-- Status: the CP1 values (above THE REAL BUILD) were run in Studio 2026-11-27 for the size tests; the Phase 2 values
--         below it were tuned from captures and reviews and run in Studio 2026-11-30.
--         The values marked TEST were Max's to choose at CP1; the ones marked DECIDED he chose on 2026-11-30
--         (round pit, radius 64, biome height 128, own dig floors, lead landmarks of about 100 studs).

local Config = {}

Config.ORIGIN = Vector3.new(0, 0, 0) -- pit centre at surface level
Config.CELL = 4 -- assumed dig-block size; big dimensions are multiples of it
-- Radius of the clear dig cylinder. DECIDED by Max at CP1 on 2026-11-30: the pit is round, radius 64 (the square
-- pit of reference image 12 was measured beside it and not chosen; its code stays, see Config.Square). 80 also
-- passed the walk targets with 6 plots. 48 (the brief's third size) does not build a clean hub with the v4 tower
-- rule: the tower's sector is emptied of stalls, three stalls share some sectors and four of them stand in plot
-- paths, 1.72 studs deep (Layout.faults lists them; reported in CP1 v5, not fixed).
Config.PIT_RADIUS = 64
Config.PIT_SIDES = 24 -- the round pit is a 24-sided polygon; north is the middle of a side
Config.DIG_START_DEPTH = 8 -- the dig floor starts this far below the rim
Config.SURFACE_THICKNESS = 16
-- Per biome, including its transition band. DECIDED by Max at CP1 on 2026-11-30: 128 (the brief started at 192;
-- 128, 192 and 256 were measured: at the bottom of a band a level camera holds 53%, 21% and 14% of the biome).
Config.BIOME_HEIGHT = 128
Config.TRANSITION_HEIGHT = 8 -- the trim ring at the top of each biome
Config.GALLERY_DEPTH = 96 -- how far a biome reaches outward from the pit edge
Config.BIOME_COUNT = 10
Config.PLOT_COUNT = 6 -- the layout also has to work with 8
Config.PLOT_WIDTH = 64 -- inside the fence, along the ring
Config.PLOT_DEPTH = 48 -- inside the fence, away from the pit
Config.PLOT_EXPANSIONS = 2 -- the room the layout keeps behind each paddock
-- the expansion footprints marked in a plot (stakes, ropes, the PlotExpansion plate). Fence levels (Max, 2026-12-18):
-- a plot holds 20 animals at most, so only Expansion1 ever opens (GameConfig.Plot.expansionAt); Expansion2 is gone.
Config.PLOT_EXPANSIONS_MARKED = 1
Config.PLOT_EXPANSION_DEPTH = 24
Config.WALK_SPEED = 16 -- studs per second (Roblox default)

-- A square pit (reference image 12, 2026-11-29), tested against the round one. With PIT_SHAPE = "square" a config
-- must also set PIT_SIDES = 4 and PIT_RADIUS = half the pit's side (centre to wall): every ring helper then builds
-- squares, and Layout places plots and stalls along the four sides. `Config.square(side, overrides)` does that;
-- setting PIT_SHAPE here alone does not (Layout refuses a square pit whose PIT_SIDES is not 4).
Config.PIT_SHAPE = "round" -- DECIDED 2026-11-30 (Max): round. "square" stays buildable for comparison
Config.Square = {
	-- The pit's side, a whole number of dig cells. `Config.square()` takes it from here when it is given no side.
	-- TEST 112 / 128. 96 and 120 are Computed only (research/square_pit_numbers.py), and 96 does not fit with
	-- plotOffset 48: the plot paths would end on the pit's corners and two masts would meet (Layout refuses it).
	side = 112,
	plotOffset = 48, -- plots stand two per side: their gate centres are this far left and right of the side's middle
	stallOffset = 24, -- two stalls per side, this far left and right of the side's middle; four more stand in the corners
	plotSides = { [6] = { 90, 180, 270 }, [8] = { 0, 90, 180, 270 } }, -- side angles; with 6 plots the Dig Tower's side has none
	-- Stairways per side (side angle = the middles of its stairways, measured along the side from its middle): one in
	-- the middle of the east, south and west sides, between that side's two plot paths, and two on the north side,
	-- either side of the Dig Tower. Five in all (the brief asks for 4 to 6); every plot path ends within 48 studs of one.
	stairOffsets = { [0] = { -32, 32 }, [90] = { 0 }, [180] = { 0 }, [270] = { 0 } },
	stairLength = 16, -- along the wall
	-- Bunting: "ring" runs from plot mast to plot mast round the pit, above the rim, and leaves the Dig Tower's side
	-- open; "across" joins opposite masts over the pit, as on the round hub (it then adds two spare masts where a side
	-- has no plots); "none" leaves the masts bare. Measured on the 6-plot hub (CP1_TESTS.md, "Bunting on the square
	-- hub"): across at 22 studs left 4 of the biome map's 11 rows clear in the worst view, a ring at 13 left 5, a ring
	-- at 22 left 8; the ring at 10.5 left 7 on that table's build, which still had two spare masts on the tower's
	-- side, and 8 without them (10 for the follow camera; research/square_pit_measurements_v001.txt, section 4).
	-- Seen on the captures, the low ring hangs its pennants at camera height in front of anyone standing at the rim
	-- (WCP1_square112_rim_ring_bunting.jpg), so the default is none: the plot masts mark the rim, and bunting waits for
	-- Phase 2, where it can go wherever it crosses no view of the map.
	bunting = "none", -- TEST "none" / "ring" / "across"
	buntingHeight = 10.5, -- the ring's line, when there is one
	propEvery = 16, -- band stand-ins: one prop every this many studs along each wall
	-- Station slots run clockwise from the first one east of the Dig Tower: north side, north-east corner, east side
	-- twice, south-east corner, south side twice, and so on. This list puts Config.Stations entries on those slots.
	-- The sell stands sit on slots 3, 6 and 10, the best three for 6 and 8 plots together (research/square_pit_numbers.py).
	-- Slots 4 and 9 are the stalls that the southern plots of the east and west sides look over towards the tower, so
	-- they hold board stalls, the lowest kind (measured: with the tall event tent on slot 9 that plot saw 4 of the
	-- map's 11 rows from head height; with a board stall 8).
	stationOrder = { "Index", "Gear", "Sell1", "Codes", "Upgrade", "Sell2", "Event", "Pets", "Leaderboards", "Sell3", "Spare", "Rebirth" },
}

-- The surface hub, from the pit outward: rim walkway, station ring, ring path, plots, boundary.
Config.Surface = {
	groundThickness = 4, -- greybox only; the real surface slab is SURFACE_THICKNESS
	rimWidth = 16,
	rimLipHeight = 1, -- characters step over 1 stud without jumping
	rimLipWidth = 2,
	stationBand = 28, -- 16 for the stall, the rest is clear ground behind and in front
	stationCount = 12,
	stationSize = Vector3.new(16, 14, 16),
	stationSignHeight = 5,
	stationPromptOut = 13, -- prompt-zone marker, studs in front of the stall centre
	stationNpcOut = 5, -- attendant marker, studs in front of the stall centre
	ringPathWidth = 24, -- the worldbuilding skill's main path is 20-34 studs wide
	plotGap = 4, -- ring path edge to the plot fence
	plotPathWidth = 12,
	fenceHeight = 4,
	fenceThickness = 1,
	gateWidth = 12,
	claimPadSize = 6,
	claimPadOut = 5, -- studs outside the gate
	spawnOut = 13, -- spawn point, studs outside the gate
	podiumSide = 12, -- display podium, studs to the left of the gate centre
	podiumSize = Vector3.new(6, 3, 6),
	signSide = 11, -- owner sign, studs to the right of the gate centre
	animalColumns = 4,
	animalRows = 3,
	animalSpacing = Vector2.new(14, 13),
	hugeAnimal = 16, -- placeholder cube for the biggest animal
	boundaryGap = 28, -- last expansion to the boundary cliff
	boundaryHeight = 20,
	boundaryThickness = 24,
	-- Stairways of the round hub (v6 layout, 2026-11-30, after Max chose the round pit), by PLOT_COUNT: the sides
	-- listed here, east of the Dig Tower's axis, and their mirror images west of it (side i and side PIT_SIDES - i),
	-- six in all. An east stairway goes down clockwise and a west one the other way, so every stairway starts at its
	-- end nearer the tower, and none lies under the tower.
	--   6 plots: sides 3, 7, 11 and 21, 17, 13 (45, 105, 165, 315, 255 and 195 degrees). The plot paths end on the
	--            middles of sides 2, 6, 10, ..., so every path has a stairway's top 7.5 degrees along the rim.
	--   8 plots: sides 3, 6, 9 and 21, 18, 15 (45, 90, 135, 315, 270 and 225 degrees). With 8 plots the paths run to
	--            the polygon's corners, so the stairways take sides that touch no path corner; every path then ends
	--            15 degrees from the end of a stairway (v6b: with the 6-plot sides four paths ended on a stairway).
	-- Until v5 six stairways were spread evenly from side 3 (3, 7, 11, 15, 19, 23) for both plot counts: the one on
	-- side 23 lay under the tower's west inner leg, and with 8 plots four paths ended on a stairway
	-- (CP1_TESTS.md, "what the checks had not looked at" and "The round hub after the decision").
	stairSides = { [6] = { 3, 7, 11 }, [8] = { 3, 6, 9 } }, -- side 3 is centred on 45 degrees
	stairWidth = 8,
	stairRiser = 1, -- studs per stair step; a stairway has DIG_START_DEPTH / stairRiser steps
	wallDepth = 40, -- greybox only: how far the rim blocks reach down
	towerHeight = 96,
	towerWidth = 26, -- v3: chunkier legs, braces, a bigger head and wheel (council: it read as a thin post);
	towerDepth = 22, -- with 6 plots, wider than 26 would touch the two stalls that flank it (computed)
	towerClearance = 1, -- v4: studs a stall must keep from the tower (6 plots: the flanking stalls clear it by 1.5;
	-- 8 plots: they would stand inside its outer legs, so the tower's sector gets no stalls)
	towerLeg = 5,
	towerSignBase = 30, -- height of the bottom edge of the biome map sign
	-- v4 (measured on the v3 capture: the legs hid the first letters of every row and the middle tie hid the
	-- Ember Core row): the map is a plus-shaped stack between the legs. Its front and back faces are as wide
	-- as the gap between the legs (towerWidth - 2 legs), its side faces as the other gap (towerDepth - 2 legs),
	-- and every face stands towerSignProud in front of the legs, so nothing on the tower can cover a letter.
	towerSignHeight = 60, -- the header plus one band per biome
	towerSignHeader = 6, -- the "BIOME MAP" band on top
	towerSignProud = 0.5,
	towerBraces = { 12, 22, 93 }, -- heights of the ties between the legs, all clear of the map (30 to 90)
	towerBraceSize = 2, -- tie thickness
	towerHeadOverhang = 3, -- the head sticks out this far past the legs on every side
	towerHeadHeight = 8,
	towerWheel = Vector2.new(26, 4), -- winch wheel above the head: diameter, thickness
	towerWheelRise = 21, -- wheel centre above the top of the legs
	towerHub = Vector3.new(5, 6, 6),
	towerBeacon = 6, -- neon cube on the head (edge length)
	towerBeaconRise = 11, -- beacon centre above the top of the legs
	-- Identity (added after the CP1 council review): players must tell stalls apart and find their own plot.
	stallPlatform = 1, -- studs
	stallPost = 1.5,
	stallCounter = Vector3.new(12, 3.5, 2), -- one counter on the path side and one on the pit side
	stallRoofBase = 10, -- height where the roof starts
	iconPixels = 40, -- floating icon above each stall, a fixed size on screen (measured: 64 filled a sixth of a small phone's height)
	iconHeight = 30, -- studs above the ground
	iconDistance = 110, -- the icon hides beyond this (measured: at 260 all 12 showed at once from a gate)
	flagPole = 24, -- plot flag pole height, about six fences tall
	flagSize = Vector2.new(9, 5),
	gateArch = 8, -- height of the gate's top bar
	pathStripe = 3, -- plot-colour stripe down the middle of each plot path
	rimTop = 1, -- the rim walkway's top layer; below it the rim wall shows the first biome's colour
	-- v3 (second council: the pit could not be seen from a gate): a mast on the rim at the end of each plot
	-- path, flying that plot's colour, and bunting lines across the pit between opposite masts.
	mastHeight = 26,
	-- v4 (measured on the v3 rim capture): a mast on the path's centre line stood exactly where a player walks
	-- up to look into the pit, and inside the stair band two of the eight-plot masts landed on stairways.
	mastOut = 1, -- studs outside the stair band (the rim's inner stairWidth), so a mast never meets a stairway
	mastSide = 8, -- studs beside the plot path's centre line (the path is 12 wide), on the side away from the Dig Tower;
	-- the flag flies outward. (v4b: on the tower side, plot 3's mast stood in its own view of the biome map: 1 of 11 rows clear)
	mastFlag = Vector2.new(6, 4),
	buntingHeight = 22, -- studs above the rim; the brief allows bunting over the pit above the dig floor
	buntingFlagEvery = 6,
	towerWheelOut = 1, -- studs the winch wheel sits outside the inner legs' centre line
}

-- Small part sizes of the greybox hub (v4: moved out of SurfaceBlockout.luau so no world dimension is inline; the
-- values are unchanged, and a rebuilt 6-plot hub was compared part by part with the old one).
Config.HubParts = {
	grassThickness = 0.2, -- plot grass and expansion plates
	gateTrim = 1.5, -- thickness of the gate's posts and top bar
	flagPoleThickness = 0.8,
	flagPoleSide = 3, -- studs outside the gate's right post
	flagThickness = 0.3,
	flagTopGap = 0.5, -- flag top below the pole top
	claimPadThickness = 0.4,
	ownerSign = Vector3.new(8, 3, 0.5),
	ownerSignHeight = 5, -- centre height
	ownerSignOut = 1, -- studs in front of the gate line
	ownerSignPost = Vector3.new(0.6, 3.6, 0.6),
	ownerSignPostOut = 0.9,
	podiumGap = 1, -- studs between the podium and the gate line
	spawnPad = Vector3.new(5, 0.3, 5),
	animalSpot = Vector3.new(3, 0.3, 3),
	hugeInset = 1.5, -- the biggest-animal cube: in from the left spot column
	hugeLift = 0.5, -- above the grass
	hugeBack = 3, -- in from the back fence
	expansionGap = 2, -- an expansion plate is this much shorter than PLOT_EXPANSION_DEPTH
	plotLabelRise = 3, -- the "Plot N" label above the flag pole's middle
	plotLabelWidth = 12,
	-- stall roofs: overhang past the stall on each axis (total), and layer thicknesses
	roofOverhang = 2,
	awningStrips = 8,
	awningLayer = 1,
	awningOverhangZ = 4,
	awningTopInset = 6,
	gableLayer = 1.5,
	gableDepths = { 2, -4, -10 }, -- added to the stall depth, bottom layer first (roof, second roof, ridge)
	steppedLayer = 1.5,
	steppedWidths = { 2, -3, -8 }, -- added to the stall width, bottom step first
	gem = 2, -- the upgrade roof's corner gem
	gemInset = 2,
	gemRise = 5.5,
	boardLayer = 1,
	boardPost = Vector3.new(1, 6, 1),
	boardPostInset = 1,
	tentLayer = 2.5,
	tentWidths = { 2, -4, -10 },
	tentFlag = Vector3.new(0.5, 4, 0.5),
	tentFlagInset = 1,
	tentFlagRise = 4,
	stallPostInset = 1,
	counterInset = 0.5,
	counterTopOverhang = 1,
	counterTopThickness = 0.6,
	promptZone = Vector3.new(8, 0.3, 6),
	npcMarker = Vector3.new(2, 0.3, 2),
	stationSignGap = 0.5, -- between the roof top and the sign
	stationSignDepth = 0.6,
	signDarkText = Color3.fromRGB(40, 36, 30), -- map rows lighter than mapTextDarkAbove get dark text
	mapTextDarkAbove = 0.55,
	-- the floating stall icon (a BillboardGui)
	iconAspect = 1.6, -- width over height
	iconCorner = 0.45,
	iconStroke = 3,
	iconTextSize = Vector2.new(0.86, 0.7),
	iconTextPosition = Vector2.new(0.07, 0.15),
	iconTextStroke = 0.4,
	-- the pit
	digFloorInset = 0.25, -- the test dig floor's edge, in from the pit wall
	digFloorThickness = 4,
	mastThickness = 1.2,
	mastFlagThickness = 0.3,
	mastFlagTopGap = 0.5,
	buntingLine = 0.3,
	pennant = Vector3.new(2.4, 2.4, 0.2),
	pennantDrop = 1.4, -- below the line
	pennantTurn = 45, -- degrees: a diamond
	pathThickness = 0.1,
	stripeThickness = 0.1,
	stripeHeight = 0.12, -- centre height, just above the path
	hugeTransparency = 0.35,
	expansionTransparency = 0.3,
	promptTransparency = 0.4,
}

-- Station slots in angle order, clockwise from the first slot east of the Dig Tower (WORLD_BRIEF 6.3).
-- A placeholder set: the scripting session decides the final stations. `group` picks the roof and colour;
-- `label` is the 3-8 word sign; `icon` is the short word on the floating icon.
Config.Stations = {
	{ id = "Index", label = "Animal Index Board", icon = "INDEX", group = "info" },
	{ id = "Sell1", label = "Sell Your Animals", icon = "SELL", group = "sell", title = "SELL", line = "Animals for coins" },
	{ id = "Gear", label = "Shovels and Gear", icon = "GEAR", group = "shop" },
	{ id = "Codes", label = "Codes and Gifts", icon = "CODES", group = "info" },
	{ id = "Upgrade", label = "Upgrade Workshop Here", icon = "UPGRADE", group = "power", title = "UPGRADES", line = "Shovels and gear" },
	{ id = "Sell2", label = "Sell Your Animals", icon = "SELL", group = "sell", title = "SELL", line = "Animals for coins" },
	{ id = "Leaderboards", label = "Top Diggers Board", icon = "TOP", group = "info" },
	{ id = "Pets", label = "Pet Shop Here", icon = "PETS", group = "shop" },
	{ id = "Event", label = "Event Stage Today", icon = "EVENT", group = "event" },
	{ id = "Sell3", label = "Sell Your Animals", icon = "SELL", group = "sell", title = "SELL", line = "Animals for coins" },
	{ id = "Spare", label = "Coming Soon Here", icon = "SOON", group = "event" },
	{ id = "Rebirth", label = "Rebirth Shrine Here", icon = "REBIRTH", group = "power", title = "REBIRTH", line = "Reset for more coins" },
}
-- `title` and `line` (2026-12-19, Task C): the name board and the one line of a kept stand (Hub.stands.cleanup), in
-- the GUI chat's words (art/ui/stands/StandSign.luau). With the cleanup on, `label` is no longer shown on a stand.

-- One look per group: colour, roof shape (awning, gable, stepped, board, tent). Greybox colours only.
Config.StationGroups = {
	sell = { roof = "awning", color = Color3.fromRGB(242, 190, 40), second = Color3.fromRGB(255, 252, 240) },
	shop = { roof = "gable", color = Color3.fromRGB(62, 140, 235), second = Color3.fromRGB(230, 240, 255) },
	power = { roof = "stepped", color = Color3.fromRGB(150, 90, 225), second = Color3.fromRGB(240, 230, 255) },
	info = { roof = "board", color = Color3.fromRGB(196, 206, 220), second = Color3.fromRGB(250, 252, 255) }, -- v3: grey, so green is free for plots
	event = { roof = "tent", color = Color3.fromRGB(255, 130, 45), second = Color3.fromRGB(255, 240, 225) },
}

-- A dummy amphitheatre profile for size tests: terraces step back as they rise.
-- top = floor height as a share of the open height (band height minus the transition band);
-- outer = where the terrace ends, as a share of GALLERY_DEPTH (the next one starts there).
Config.Biome = {
	floorThickness = 4,
	wallThickness = 8,
	terraces = {
		{ top = 0.12, outer = 0.28 },
		{ top = 0.36, outer = 0.60 },
		{ top = 0.60, outer = 1.00 },
	},
	-- Stand-in for a landmark (the brief: 30-80 studs). DECIDED by Max at CP1 on 2026-11-30: each biome also has one
	-- lead landmark of about 100 studs that reaches the ceiling (the firstSight lead below is its stand-in); the
	-- real heights are per biome, in the biome bible.
	heroSize = Vector3.new(32, 64, 32),
	heroAngles = { 45, 135, 225, 315 },
	flowWidth = 6, -- stand-in for a waterfall or pillar the full height of the band
	flowAngles = { 0, 90, 180, 270 },
	propSize = Vector3.new(4, 8, 4), -- stand-in for a prop on the lower terrace, one every 15 degrees
	propOut = 8, -- studs out from the lower terrace's inner edge
	heroCeilingGap = 4, -- hero stand-ins stop this far under the ceiling
	flowThickness = 1,
	flowInset = 0.6, -- flow strips sit this far inside a terrace's inner edge (on the cliff face)
	-- "First sight" stand-ins (added after the CP1 council review): what a player should see on entering a band.
	firstSight = {
		hangEvery = 30, -- degrees between things hanging from the ceiling
		hangLengths = { 12, 20, 28 }, -- studs they hang down, cycled
		hangRadii = { 84, 116, 146 }, -- distance from the pit centre, cycled
		hangWidth = 6,
		floatEvery = 45, -- degrees between floating slabs
		floatBelowCeiling = { 30, 44, 36 }, -- studs below the ceiling, cycled
		floatRadius = 104,
		floatSize = Vector3.new(14, 3, 8),
		leadAngle = 22.5, -- the lead landmark: from the middle terrace up to leadCeilingGap under the ceiling
		leadWidth = 24,
		leadCeilingGap = 4,
		hangOffset = 7.5, -- degrees: hanging pieces sit mid-way between the hangEvery steps' sides
		floatOffset = 15, -- degrees: slabs are turned off the hanging pieces' angles
	},
}

-- Greybox colours (tests only; the real palette comes from the biome bible).
-- Per-player dig floors. DECIDED by Max at CP1 on 2026-11-30: each player digs on an own floor across the whole pit
-- (not one shared floor); how it is scripted is the scripting session's work. Every client draws its own floor solid.
-- Another player's floor must not be solid: for anyone below it, it is a ceiling that hides the whole pit above
-- (two-player mock, screens/cp1/WCP1_twoplayer_solid.jpg). Drawn as glass with a lighter edge, the view stays open
-- and the other player reads as standing on something (WCP1_twoplayer_glass.jpg). At 0.85 with no edge the other
-- player looked as if floating (WCP1_twoplayer_faint085.jpg). A player never sees a floor below their own.
Config.OtherFloor = {
	transparency = 0.7, -- TEST
	edgeWidth = 2.75, -- the lighter ring at the floor's edge
	edgeThickness = 1.1,
	edgeTransparency = 0.35,
	edgeColor = Color3.fromRGB(255, 255, 255),
	edgeLift = 0.05, -- the edge ring sits this much above the disc's top, so the two never z-fight
}

Config.Greybox = {
	ground = Color3.fromRGB(126, 172, 104),
	rim = Color3.fromRGB(214, 200, 160),
	lip = Color3.fromRGB(240, 196, 60),
	stationBand = Color3.fromRGB(150, 186, 120),
	station = Color3.fromRGB(196, 150, 110),
	stationSign = Color3.fromRGB(250, 246, 235),
	ringPath = Color3.fromRGB(226, 210, 168),
	plotPath = Color3.fromRGB(240, 226, 188),
	plot = Color3.fromRGB(110, 160, 96),
	fence = Color3.fromRGB(150, 106, 70),
	boundary = Color3.fromRGB(150, 112, 84),
	wall = Color3.fromRGB(140, 104, 78),
	digFloor = Color3.fromRGB(120, 86, 60),
	stair = Color3.fromRGB(190, 176, 140),
	tower = Color3.fromRGB(200, 70, 60),
	towerSign = Color3.fromRGB(250, 246, 235),
	marker = Color3.fromRGB(255, 230, 70),
	expansion = Color3.fromRGB(170, 190, 150),
	huge = Color3.fromRGB(240, 130, 170),
	podium = Color3.fromRGB(120, 190, 230),
	hero = Color3.fromRGB(245, 200, 80),
	lead = Color3.fromRGB(255, 120, 60),
	hang = Color3.fromRGB(255, 150, 210),
	float = Color3.fromRGB(250, 250, 255),
	flow = Color3.fromRGB(110, 200, 235),
	prop = Color3.fromRGB(240, 240, 240),
	trim = Color3.fromRGB(245, 240, 225),
	rimTeaser = Color3.fromRGB(216, 140, 163), -- the first biome's cliff colour, seen on the pit's top 8 studs
	-- v3: plot colours avoid the stall groups' yellow, blue, purple, grey and orange (second council: a green
	-- plot stripe matched the green info stalls)
	plotAccents = {
		Color3.fromRGB(232, 69, 60), -- red
		Color3.fromRGB(60, 200, 106), -- green
		Color3.fromRGB(46, 196, 196), -- teal
		Color3.fromRGB(255, 111, 181), -- pink
		Color3.fromRGB(180, 224, 60), -- lime
		Color3.fromRGB(160, 104, 60), -- brown
		Color3.fromRGB(244, 244, 244), -- white
		Color3.fromRGB(74, 76, 86), -- charcoal
	},
	-- one tint per dummy band, so stacked bands are easy to tell apart
	bands = {
		{ cliff = Color3.fromRGB(190, 120, 150), floor = Color3.fromRGB(150, 200, 130), back = Color3.fromRGB(235, 200, 215) },
		{ cliff = Color3.fromRGB(70, 130, 140), floor = Color3.fromRGB(110, 190, 200), back = Color3.fromRGB(40, 80, 100) },
		{ cliff = Color3.fromRGB(200, 160, 110), floor = Color3.fromRGB(250, 220, 200), back = Color3.fromRGB(245, 190, 200) },
	},
}

-- =====================================================================================================================
-- THE REAL BUILD (Phase 2, the vertical slice, 2026-11-30). Everything above is the layout that was measured at CP1 and
-- the greybox's own sizes; the hub's rings, stalls, plots and tower still come from Config.Surface and Config.HubParts.
-- What follows are the sizes, colours and prop shapes of the built world: Config.Tile, Config.Hub (the surface),
-- Config.Shared (rail, ruler, landing, markers) and one table per biome (Config.B01, Config.B02, Config.B03, Config.B04).
-- A prop's shape is a list of block rows: { name, sizeX, sizeY, sizeZ, x, y, z, colour key, options }. x and z are the
-- block's centre and y its BOTTOM, in studs from the prop's own bottom centre (-Z is its front). Options: neon = true,
-- t = transparency, collide = true, shadow = true, rot = { rx, ry, rz } in degrees, accent = true (takes a plot's or
-- stall's own colour), tile = "soft" / "strong" with faces = { ... }.
-- Status: run in Studio 2026-11-30 (see art/world/CP2_REPORT.md for what was measured).
-- =====================================================================================================================

-- Our tile. First uploaded on 2026-11-30 to Max's own account (soft 127401899957214, strong 112640579730049); the game
-- is owned by Max's group SlopLab, so Max uploaded both again under the group on 2026-12-12 (ids resolved by game
-- code: both load, creator SlopLab). handover/launch/tile_swap.luau moves built Textures from the old ids to these.
Config.Tile = {
	soft = "rbxassetid://117411626774989", -- art/world/textures/tile_overlay_v002.png: 15% squares, for bright walls
	strong = "rbxassetid://133616514301746", -- tile_overlay_strong_v002.png: 26% squares, for mid and dark walls
	greySoft = "rbxassetid://99323065963619", -- tile_grey_v002.png (the custom-material test only)
	greyStrong = "rbxassetid://124090025717687", -- tile_grey_strong_v002.png (the custom-material test only)
	square = 4, -- studs per checker square; one image holds 2 x 2 squares
	digSquare = 2, -- the dig floor's squares: finer than the walls' (Max's CP2 decision 2), so a 4-stud dig cell holds 2 x 2
}

-- The surface hub as built. Layout numbers are Config.Surface's; these are the art's.
Config.Hub = {
	seed = 2611,
	neonScale = 0.65, -- a stall's or plot's own colour on a Neon part: the colour times this (Neon brightens; measured chart)
	-- Ground: unrotated slabs on the world grid, so one clean checker runs across the whole park (a 24-sided ring
	-- cannot carry it: every piece starts the pattern at its own corner). The grass is cut out round the pit on a
	-- coarse grid; the cut's jagged edge is hidden under the rim walkway, the one 24-sided piece of the surface.
	groundHalf = 288, -- the grass reaches this far from the pit centre along X and Z
	groundThickness = 4,
	grassCell = 8, -- the grass is merged from squares this big
	holeRadius = 66, -- grass squares whose nearest corner is closer to the pit centre than this are left out
	pathCell = 4, -- the ring path is a mosaic of single tile squares
	pathLift = 0.2, -- the sand paths' tops stand this far above the grass
	pathThickness = 0.4,
	plotPathLift = 0.3,
	plotPathThickness = 0.3,
	stripeLift = 0.05, -- a plot's colour stripe above its path, and above the rim top
	stripeThickness = 0.1,
	-- The rim walkway: raised a little, so its kerb reads and the grass can run under it.
	rimRise = 0.5,
	rimTopThickness = 1,
	lipStripes = 4, -- hazard stripes per side of the pit, alternating yellow and dark (one tile square each)
	rimPlanks = 4, -- planks per side of the rim walkway, in two wood tones
	railPost = Vector3.new(0.8, 3, 0.8),
	railBar = Vector3.new(10.8, 0.6, 0.6),
	railBarHeight = 2.4, -- bottom of the bar above the rim top
	railOut = 3, -- studs behind the pit wall
	railSkipBesideTower = 1, -- sides either side of the tower that get no rail (its legs stand there)
	-- Diving boards: the only things over the pit besides the tower's cage, all above the dig floor's start level.
	boardAngles = { 60, 180, 300 }, -- a board goes on the free side nearest each of these
	boardPlank = Vector3.new(3.2, 0.5, 13),
	boardOver = 6, -- studs the plank reaches over the pit
	boardBase = Vector3.new(3.6, 1.4, 4),
	boardTip = Vector3.new(3.2, 0.52, 1.4),
	-- The land behind the boundary cliff: a plateau at the cap's height with stepped hills on it (seen from high
	-- cameras only; players never get there).
	plateauHalf = 352,
	plateauCell = 16,
	plateauInner = 270, -- plateau squares nearer than this are left out; the jagged edge hides under the cliff's cap
	plateauDrop = 0.2, -- the plateau's top below the cap's top
	plateauThickness = 8,
	capThickness = 4,
	capOverhang = 2, -- the cap reaches this far in over the cliff face
	lipBlocks = { { 6, 3 }, { 4, 1.5 }, { 8, 4.5 }, { 5, 2 }, { 7, 3.5 } }, -- { width, drop } of the cap's uneven lip, cycled
	lipProud = 0.5,
	lipPerSide = 3,
	wallHeight = 90, -- the invisible wall on the boundary cliff
	wallThickness = 4,
	hills = { count = 16, radius = { 306, 338 }, width = { 60, 110 }, height = { 26, 62 }, steps = 3, shrink = 0.7, jitter = 6, depthShare = 0.6 },
	cloudCount = 11,
	cloudRadius = { 170, 340 },
	cloudHeight = { 150, 215 },
	parkRing = 246, -- trees stand on this ring between the expansions and the boundary cliff
	parkEvery = 15, -- degrees between them
	parkJitter = Vector2.new(5, 4), -- degrees, studs
	capTreeRing = 272,
	capTreeEvery = 30,
	lawnRadii = { 150, 208 }, -- cluster anchors in the lawns between neighbouring plots
	lampRing = 134.6, -- lamp posts at the ring path's outer edge, either side of every plot path
	stairProps = { [3] = "Wheelbarrow", [11] = "DirtPile", [17] = "Wheelbarrow", [21] = "Crates" }, -- by stair side
	pawEvery = 9, -- studs between muddy paw prints along a plot path
	pawSide = 3.4, -- studs either side of the path's middle
	buntingDrop = 1.4,
	buntingPennants = 5, -- per side of a plot's gate
	colors = {
		grass = Color3.fromRGB(118, 200, 88),
		plotGrass = Color3.fromRGB(92, 174, 74), -- a darker paddock green than the hub's grass, so a plot reads as its own lot
		mown = Color3.fromRGB(104, 186, 80),
		sand = Color3.fromRGB(238, 216, 152),
		stone = Color3.fromRGB(226, 214, 190),
		stoneDark = Color3.fromRGB(176, 160, 136),
		dirt = Color3.fromRGB(150, 106, 70),
		dirtDark = Color3.fromRGB(124, 86, 58),
		cliff = Color3.fromRGB(184, 128, 84),
		cap = Color3.fromRGB(140, 218, 96),
		wood = Color3.fromRGB(172, 122, 78),
		woodDark = Color3.fromRGB(128, 84, 52),
		woodLight = Color3.fromRGB(206, 160, 110),
		plankA = Color3.fromRGB(204, 160, 108),
		plankB = Color3.fromRGB(184, 140, 92),
		trunkA = Color3.fromRGB(152, 102, 64),
		trunkB = Color3.fromRGB(128, 84, 52),
		leafA = Color3.fromRGB(86, 178, 82),
		leafB = Color3.fromRGB(108, 200, 96),
		leafC = Color3.fromRGB(64, 156, 74),
		hazard = Color3.fromRGB(255, 204, 51),
		hazardDark = Color3.fromRGB(52, 48, 44),
		gold = Color3.fromRGB(255, 196, 40),
		towerRed = Color3.fromRGB(220, 60, 50),
		towerRedDark = Color3.fromRGB(168, 42, 40),
		cream = Color3.fromRGB(250, 246, 235),
		signText = Color3.fromRGB(40, 36, 30),
		cloud = Color3.fromRGB(250, 252, 255),
		cloudShade = Color3.fromRGB(226, 236, 250),
		water = Color3.fromRGB(84, 196, 232),
		waterDeep = Color3.fromRGB(58, 160, 214),
		metal = Color3.fromRGB(150, 158, 170),
		metalDark = Color3.fromRGB(84, 90, 102),
		hill1 = Color3.fromRGB(104, 184, 116),
		hill2 = Color3.fromRGB(132, 196, 160),
		hill3 = Color3.fromRGB(166, 212, 200),
		flowerWhite = Color3.fromRGB(255, 255, 255),
		flowerYellow = Color3.fromRGB(255, 221, 84),
		flowerOrange = Color3.fromRGB(255, 150, 60),
		crate = Color3.fromRGB(196, 150, 96),
		crateDark = Color3.fromRGB(160, 116, 72),
		sack = Color3.fromRGB(224, 200, 150),
		rope = Color3.fromRGB(120, 96, 70),
		straw = Color3.fromRGB(236, 200, 96),
		cable = Color3.fromRGB(60, 58, 64),
		lampGlow = Color3.fromRGB(140, 118, 60), -- warm lantern light as a Neon part colour (the colour x0.55; Neon brightens it)
		teaser = Color3.fromRGB(230, 169, 182), -- Blossom Valley's wall: the pit's top 16 studs hint at what is below
		-- the pit's wall under the rim (HubBuild's RimWall bands), dark earth since 2026-12-18 (Max, through the master
		-- chat: "Which ever they want"; picture B, with the tile): a clear step under the dirt floor and the dressing
		pitWall = Color3.fromRGB(84, 58, 40),
		paw = Color3.fromRGB(170, 126, 86),
		padNeon = Color3.fromRGB(148, 118, 30), -- hazard yellow as a Neon part colour (x0.58, as measured for a like yellow)
		fireNeon = Color3.fromRGB(204, 98, 8), -- fire as a Neon part colour (a deep orange; amber renders yellow on Neon)
		crystalNeon = Color3.fromRGB(44, 150, 96), -- a green gem as a Neon part colour
		blueprint = Color3.fromRGB(70, 140, 220),
		bone = Color3.fromRGB(245, 238, 220),
		carrier = Color3.fromRGB(214, 208, 196),
		pennantA = Color3.fromRGB(255, 204, 51),
		pennantB = Color3.fromRGB(250, 246, 235),
		pennantC = Color3.fromRGB(220, 60, 50),
	},
	lampSide = 21, -- lamp posts stand this far either side of a plot path, clear of the owner sign and the podium
	stairPropOut = 12, -- a stairway's prop stands this far behind the pit wall, on the next side past its low end ...
	stairPropPast = 3.5, -- ... and this many degrees past that end
	barrierBehind = 1.6, -- the two striped barriers along a stairway's open edge: this far behind it ...
	barrierApart = 3.4, -- ... and this far either side of its middle
	mastFoot = Vector3.new(2.2, 1, 2.2),
	stairPropYaw = 25, -- degrees a stairway's prop is turned off the rim's line
	capTreeJitter = Vector2.new(4, 3), -- degrees, studs
	cloudJitter = 10, -- degrees
	scale = { tree = { 0.9, 1.15 }, extra = { 0.9, 1.2 }, cloud = { 0.9, 1.3 } }, -- seeded size variation of cloned props
	parkExtra = { ahead = { 2.2, 3.4 }, inward = { 5, 9 } }, -- a small prop beside every second park tree: degrees ahead, studs inward
	-- The Dig Tower's art (its sizes are Config.Surface.tower*).
	tower = {
		-- Max, 2026-12-19, through the master chat: "remove the big tower that shows the different biomes". false builds
		-- no Dig Tower and no biome map: only the parked cage's floor stays in the notch, as PitRim.LiftPlate (the
		-- surface's ElevatorStop and BiomeLanding), the elevator rail ends under it (Shared.railTopNoTower) and a small
		-- park stands where the legs stood (Hub.towerSpot). true builds the tower as before.
		use = false,
		hazardBands = { 1, 5 }, -- heights of the two striped bands on every leg
		hazardBand = 2, -- band height
		hazardProud = 0.3,
		rungs = { from = 4, to = 28, every = 3, size = Vector3.new(2.6, 0.5, 0.6) }, -- ladder on the north-east leg
		wheelRim = 4, -- thickness of the winch wheel's rim blocks
		wheelSpoke = 2,
		cable = 0.5,
		cage = Vector3.new(7, 9, 5), -- the parked elevator cage in the notch between the inner legs
		cagePost = 0.6,
		cageFloor = 0.6,
		cageRoof = 0.8,
		lamp = 2, -- a lamp block under each corner of the head
		headTrim = 1.5,
		headTrimOver = 0.5, -- the trim band stands this far out from the head
		wheelCorner = 5, -- the four corner blocks that round the wheel off
		wheelCornerOut = 1, -- how far a corner block reaches into the rim's corner
		spokeDepth = 2.4,
		axle = 12, -- the axle's length
		beaconBack = 7, -- the beacon stands this far behind the tower's middle
	},
	-- Biome map rows, top to bottom. Colours of the biomes not built yet are their bible wall colours (the three
	-- that Max swapped in on 2026-11-30 have only the panel's two colours so far).
	mapRows = {
		-- `short`: the one word a row shows (CP2 review: two-line names were unreadable on a phone; one big word reads)
		{ name = "Blossom Valley", short = "BLOSSOM", color = Color3.fromRGB(230, 169, 182), discovered = true },
		{ name = "Crystal Falls", short = "CRYSTAL", color = Color3.fromRGB(28, 90, 85), discovered = true },
		{ name = "Wafer Cliffs", short = "WAFER", color = Color3.fromRGB(243, 204, 142), discovered = true }, -- built for CP3a (2026-12-01)
		{ name = "Glow Circuit", short = "CIRCUIT", color = Color3.fromRGB(34, 54, 106), discovered = true }, -- built for CP3a (2026-12-01)
		{ name = "Sudsy Springs", short = "SUDSY", color = Color3.fromRGB(134, 227, 184) },
		{ name = "Ember Core", short = "EMBER", color = Color3.fromRGB(74, 52, 54) },
		{ name = "Upside Outback", short = "OUTBACK", color = Color3.fromRGB(110, 198, 245) },
		{ name = "Star Side", short = "STARS", color = Color3.fromRGB(63, 76, 143) },
		{ name = "Cheddar Moon", short = "CHEDDAR", color = Color3.fromRGB(255, 207, 63) },
		{ name = "Void Isles", short = "VOID", color = Color3.fromRGB(78, 46, 124) },
	},
	mapText = Color3.fromRGB(255, 255, 255), -- dark rows: white text with a dark stroke (light rows keep HubParts.signDarkText)
	mapStroke = Color3.fromRGB(34, 26, 34),
	-- the floating stall icons of the real build: sized in studs, so they shrink with distance (fixed pixels were a
	-- tenth of a phone's screen each and crowded the sky round the tower), and hung just above their own board
	icon = { height = 25.5, studs = 3.4 },
	mapUnknown = "? ? ?", -- shown on a row whose biome is not discovered
	mapShowAll = false, -- true writes every name (for a capture of the finished sign)
	-- A stall slot (identical for every station), after Max's concept pictures 13 and 14 of 2026-11-30: thick wooden
	-- posts, a lean-to awning of stripes with a valance at its low edge, a cloth-covered counter towards the ring
	-- path, a plank counter towards the pit, a shelf between them. Its footprint is Surface.stationSize, as at CP1.
	stall = {
		post = 2, -- post thickness
		postFront = 9, -- height of the two posts on the ring-path side ...
		postBack = 13.5, -- ... and of the two on the pit side
		postCap = Vector3.new(2.5, 0.8, 2.5),
		band = 0.3, -- a lighter band round each post: how far it stands out ...
		bandHeight = 1.2,
		bandAt = 0.55, -- ... and where on the post (share of its height)
		beam = 1.2,
		awning = { stripes = 5, thickness = 0.9, overFront = 2.5, overBack = 1, overSide = 1, unfinished = 2 }, -- the half-built stall has only `unfinished` stripes laid
		valance = Vector3.new(0, 2, 0.5), -- the hanging strip at the awning's low edge (as wide as a stripe)
		counter = Vector3.new(12, 4, 3),
		cloth = 0.4, -- thickness of the cloth and of the pit counter's top
		clothOver = 0.3,
		drape = { { 9, 0.9 }, { 6, 0.9 }, { 3, 0.9 } }, -- the cloth's stepped, pointed hem: { width, height }, top first
		backCounter = Vector3.new(12, 3.4, 2),
		shelf = Vector3.new(11, 0.5, 2.4),
		shelfHeight = 7.2, -- the shelf's underside: an attendant stands under it
		shelfPost = 0.7,
		signRise = 0.8, -- between the awning's high edge and the sign
		signPost = 0.8,
		signFrame = 0.5, -- the coloured frame shows this far round the sign
		signFrameDepth = 0.3,
		vine = { strip = 0.4, reach = 0.8, every = 2.4, leaf = Vector3.new(1.3, 1.1, 0.5) }, -- vines up two posts: `reach` is the share of the post they climb
		promptPad = Vector3.new(8, 0.25, 5),
		promptColor = Color3.fromRGB(255, 226, 120),
		promptLift = 0.06, -- the pad's bottom above the grass
		promptOutPit = 11, -- the pit-side pad's middle, studs from the stall's middle (the path side keeps Surface.stationPromptOut): it lies on the grass between the stall and the rim's kerb
	},
	-- What stands on each kind of stall (rows from the stall's bottom centre; -Z is the ring-path side). Heights: the
	-- platform's top is 1, the cloth counter's top 5.4 (at z = -4.5), the pit counter's top 4.8 (z = 5), the shelf's top 7.7.
	stationDress = {
		Sell = {
			{ "ScaleBase", 1.8, 0.4, 1.2, -3.6, 5.4, -4.5, "metalDark" }, { "ScalePost", 0.4, 1.8, 0.4, -3.6, 5.8, -4.5, "metalDark" }, { "ScaleBar", 3.2, 0.3, 0.3, -3.6, 7.6, -4.5, "metalDark" },
			{ "ScalePan", 1.2, 0.2, 1.2, -5, 6.9, -4.5, "gold" }, { "ScalePan", 1.2, 0.2, 1.2, -2.2, 6.9, -4.5, "gold" },
			{ "Coins", 1.4, 0.5, 1.4, 0.8, 5.4, -4.6, "gold" }, { "Coins", 1.1, 0.5, 1.1, 0.9, 5.9, -4.6, "gold" }, { "Coins", 1.3, 0.5, 1.3, 2.6, 5.4, -4.2, "gold" },
			{ "LanternBase", 1.2, 0.3, 1.2, 4.8, 5.4, -4.5, "metalDark" }, { "Lantern", 1, 1.4, 1, 4.8, 5.7, -4.5, "lampGlow", { neon = true } }, { "LanternCap", 1.3, 0.3, 1.3, 4.8, 7.1, -4.5, "metalDark" },
			{ "Carrier", 2.8, 1.9, 2, -3, 7.7, 0, "carrier" }, { "CarrierDoor", 1.5, 1.2, 0.2, -3, 7.9, -1.05, "metalDark" }, { "CarrierHandle", 1.4, 0.3, 0.4, -3, 9.6, 0, "metalDark" },
			{ "CageBase", 2.6, 0.4, 2, 2.8, 7.7, 0, "metalDark" }, { "CageStraw", 2.2, 0.6, 1.6, 2.8, 8.1, 0, "straw" }, { "CageTop", 2.6, 0.3, 2, 2.8, 9.6, 0, "metalDark" },
			{ "CageBar", 0.25, 1.5, 0.25, 1.7, 8.1, -0.85, "metal" }, { "CageBar", 0.25, 1.5, 0.25, 3.9, 8.1, -0.85, "metal" },
			{ "Sack", 2.2, 2.4, 1.8, -3.6, 4.8, 5, "sack" }, { "SackTie", 1.1, 0.5, 1.1, -3.6, 7.2, 5, "rope" }, { "Crate", 2.4, 2.2, 1.8, 3.4, 4.8, 5, "crate" },
		},
		Upgrade = {
			{ "AnvilBase", 2.2, 0.8, 1.4, -3.6, 5.4, -4.5, "metalDark" }, { "AnvilNeck", 1.2, 0.6, 1, -3.6, 6.2, -4.5, "metalDark" }, { "AnvilTop", 3.4, 0.9, 1.6, -3.4, 6.8, -4.5, "metal" },
			{ "Blueprint", 3.4, 0.12, 2.2, 1.6, 5.4, -4.5, "blueprint", { rot = { 0, 12, 0 } } }, { "HammerHandle", 0.3, 0.3, 2.2, 4.4, 5.4, -4.3, "woodLight", { rot = { 0, 30, 0 } } },
			{ "HammerHead", 0.9, 0.7, 0.7, 4.9, 5.4, -5.2, "metalDark", { rot = { 0, 30, 0 } } },
			{ "Toolbox", 2.6, 1.4, 1.4, -3.2, 7.7, 0, "towerRed" }, { "ToolboxHandle", 1.2, 0.4, 0.4, -3.2, 9.1, 0, "metalDark" },
			{ "GearBar", 2.6, 0.9, 0.5, 0.4, 8.55, 0, "hazard" }, { "GearBar", 0.9, 2.6, 0.5, 0.4, 7.7, 0, "hazard" }, { "GearCore", 1.7, 1.7, 0.6, 0.4, 8.15, 0, "metalDark" },
			{ "Crystal", 0.9, 2, 0.9, 3.4, 7.7, 0.2, "crystalNeon", { neon = true, rot = { 0, 20, 8 } } }, { "Crystal", 0.7, 1.4, 0.7, 4.4, 7.7, -0.3, "accentNeon", { neon = true } },
			{ "Forge", 3.2, 3, 2, -3.2, 4.8, 5, "stoneDark" }, { "ForgeFire", 1.8, 1.3, 0.3, -3.2, 5.2, 6.1, "fireNeon", { neon = true } }, { "ForgeChimney", 1.2, 1.6, 1.2, -3.2, 7.8, 5, "stoneDark" },
			{ "Bucket", 1.6, 1.6, 1.6, 3.6, 4.8, 5, "metal" }, { "BucketWater", 1.2, 0.2, 1.2, 3.6, 6.3, 5, "water" },
		},
		Gear = {
			{ "Helmet", 1.8, 1, 1.8, -3.8, 5.4, -4.5, "hazard" }, { "HelmetBrim", 2.2, 0.3, 2.4, -3.8, 5.4, -4.7, "hazard" }, { "HelmetLamp", 0.6, 0.5, 0.3, -3.8, 5.8, -5.5, "lampGlow", { neon = true } },
			{ "Bucket", 1.6, 1.6, 1.6, 0.4, 5.4, -4.5, "metal" }, { "Gloves", 1.6, 0.5, 1.2, 3.6, 5.4, -4.4, "flowerOrange" },
			{ "Blade", 1.5, 1.8, 0.3, -3.6, 7.7, 0, "metal" }, { "Handle", 0.4, 1.6, 0.4, -3.6, 9.5, 0, "woodLight" }, { "Blade", 1.5, 1.8, 0.3, -1.2, 7.7, 0, "gold" }, { "Handle", 0.4, 1.6, 0.4, -1.2, 9.5, 0, "woodLight" },
			{ "Blade", 1.5, 1.8, 0.3, 1.2, 7.7, 0, "towerRed" }, { "Handle", 0.4, 1.6, 0.4, 1.2, 9.5, 0, "woodLight" }, { "Blade", 1.5, 1.8, 0.3, 3.6, 7.7, 0, "water" }, { "Handle", 0.4, 1.6, 0.4, 3.6, 9.5, 0, "woodLight" },
			{ "Crate", 2.4, 2.2, 1.8, -3.4, 4.8, 5, "crate" }, { "LanternBase", 1.2, 0.3, 1.2, 3.6, 4.8, 5, "metalDark" }, { "Lantern", 1, 1.4, 1, 3.6, 5.1, 5, "lampGlow", { neon = true } }, { "LanternCap", 1.3, 0.3, 1.3, 3.6, 6.5, 5, "metalDark" },
		},
		Pets = {
			{ "Bowl", 1.5, 0.6, 1.5, -3.8, 5.4, -4.5, "metal" }, { "BowlFood", 1.1, 0.25, 1.1, -3.8, 6, -4.5, "crateDark" }, { "Bowl", 1.5, 0.6, 1.5, -1.6, 5.4, -4.5, "metal" },
			{ "BowlWater", 1.1, 0.25, 1.1, -1.6, 6, -4.5, "water" }, { "Ball", 1.4, 1.4, 1.4, 1.6, 5.4, -4.5, "hazard" }, { "Collar", 1.6, 0.4, 1.6, 4, 5.4, -4.5, "towerRed" },
			{ "Carrier", 2.8, 1.9, 2, -3, 7.7, 0, "carrier" }, { "CarrierDoor", 1.5, 1.2, 0.2, -3, 7.9, -1.05, "metalDark" }, { "CarrierHandle", 1.4, 0.3, 0.4, -3, 9.6, 0, "metalDark" },
			{ "Cushion", 2.6, 0.7, 1.8, 2.8, 7.7, 0, "accent" }, { "Cushion", 2.2, 0.6, 1.6, 2.9, 8.4, 0, "cream" },
			{ "Bed", 3.6, 0.8, 1.8, -3.2, 4.8, 5, "cream" }, { "BedCushion", 2.8, 0.6, 1.3, -3.2, 5.6, 5, "accent" }, { "Sack", 2, 2.2, 1.7, 3.6, 4.8, 5, "sack" },
		},
		Index = {
			{ "Book", 3, 0.3, 2, -2.6, 5.4, -4.5, "cream" }, { "BookSpine", 0.3, 0.4, 2, -2.6, 5.4, -4.5, "towerRed" }, { "Lens", 1.2, 0.3, 1.2, 2.4, 5.4, -4.4, "metalDark" }, { "LensGlass", 0.8, 0.32, 0.8, 2.4, 5.4, -4.4, "water" },
			{ "Card", 1.6, 1.9, 0.2, -3.9, 7.7, -0.5, "towerRed" }, { "Card", 1.6, 1.9, 0.2, -1.3, 7.7, -0.5, "hazard" }, { "Card", 1.6, 1.9, 0.2, 1.3, 7.7, -0.5, "water" }, { "Card", 1.6, 1.9, 0.2, 3.9, 7.7, -0.5, "leafB" },
			{ "Card", 1.6, 1.9, 0.2, -3.9, 7.7, 0.5, "leafB" }, { "Card", 1.6, 1.9, 0.2, -1.3, 7.7, 0.5, "flowerOrange" }, { "Card", 1.6, 1.9, 0.2, 1.3, 7.7, 0.5, "towerRed" }, { "Card", 1.6, 1.9, 0.2, 3.9, 7.7, 0.5, "hazard" },
			{ "Book", 2.4, 0.5, 1.7, -3.4, 4.8, 5, "towerRed" }, { "Book", 2.2, 0.5, 1.5, -3.3, 5.3, 5, "water", { rot = { 0, 14, 0 } } }, { "Crate", 2.4, 2.2, 1.8, 3.4, 4.8, 5, "crate" },
		},
		Leaderboards = {
			{ "TrophyBase", 1.4, 0.5, 1.4, 0, 5.4, -4.5, "woodDark" }, { "TrophyCup", 1.8, 1.6, 1.8, 0, 5.9, -4.5, "gold" }, { "TrophyArm", 2.8, 0.4, 0.4, 0, 6.7, -4.5, "gold" },
			{ "Medal", 1, 0.3, 1, -3.6, 5.4, -4.5, "gold" }, { "Medal", 1, 0.3, 1, 3.6, 5.4, -4.5, "metal" },
			{ "Podium", 2, 1.2, 1.8, -2.2, 7.7, 0, "stone" }, { "Podium", 2, 1.9, 1.8, 0, 7.7, 0, "gold" }, { "Podium", 2, 0.8, 1.8, 2.2, 7.7, 0, "stoneDark" },
			{ "Crate", 2.4, 2.2, 1.8, -3.4, 4.8, 5, "crate" }, { "TrophyBase", 1, 0.4, 1, 3.4, 4.8, 5, "woodDark" }, { "TrophyCup", 1.2, 1.1, 1.2, 3.4, 5.2, 5, "metal" },
		},
		Codes = {
			{ "Gift", 2.2, 2.2, 2.2, -3.4, 5.4, -4.5, "towerRed" }, { "Ribbon", 2.3, 2.3, 0.5, -3.4, 5.35, -4.5, "cream" }, { "Ribbon", 0.5, 2.3, 2.3, -3.4, 5.35, -4.5, "cream" },
			{ "Gift", 1.6, 1.6, 1.6, 0.2, 5.4, -4.4, "water" }, { "Ribbon", 1.7, 1.7, 0.4, 0.2, 5.35, -4.4, "hazard" }, { "Ribbon", 0.4, 1.7, 1.7, 0.2, 5.35, -4.4, "hazard" },
			{ "Envelope", 2, 0.2, 1.4, 3.6, 5.4, -4.5, "cream" }, { "EnvelopeSeal", 0.5, 0.25, 0.5, 3.6, 5.4, -4.5, "towerRed" },
			{ "Gift", 1.8, 1.8, 1.8, -2.6, 7.7, 0, "hazard" }, { "Ribbon", 1.9, 1.9, 0.4, -2.6, 7.65, 0, "towerRed" }, { "Gift", 2, 1.4, 1.6, 1.8, 7.7, 0, "leafB" }, { "Ribbon", 0.4, 1.5, 1.7, 1.8, 7.65, 0, "cream" },
			{ "Sack", 2.2, 2.4, 1.8, -3.6, 4.8, 5, "sack" }, { "Crate", 2.4, 2.2, 1.8, 3.4, 4.8, 5, "crate" },
		},
		Rebirth = {
			{ "Plinth", 3, 0.6, 2.4, 0, 5.4, -4.5, "stone" }, { "Plinth", 2, 0.6, 1.8, 0, 6, -4.5, "stoneDark" }, { "Orb", 1.8, 1.8, 1.8, 0, 6.8, -4.5, "accentNeon", { neon = true, rot = { 0, 45, 0 } } },
			{ "Candle", 0.5, 1.2, 0.5, -4, 5.4, -4.5, "cream" }, { "Flame", 0.4, 0.5, 0.4, -4, 6.6, -4.5, "fireNeon", { neon = true } }, { "Candle", 0.5, 1.2, 0.5, 4, 5.4, -4.5, "cream" }, { "Flame", 0.4, 0.5, 0.4, 4, 6.6, -4.5, "fireNeon", { neon = true } },
			{ "Crystal", 0.9, 2, 0.9, -3, 7.7, 0, "accentNeon", { neon = true, rot = { 0, 30, 6 } } }, { "Crystal", 1.1, 2.6, 1.1, 0, 7.7, 0, "crystalNeon", { neon = true } }, { "Crystal", 0.8, 1.6, 0.8, 3, 7.7, 0.1, "accentNeon", { neon = true, rot = { 0, 10, -8 } } },
			{ "Crate", 2.4, 2.2, 1.8, -3.4, 4.8, 5, "crate" }, { "Scroll", 2.4, 0.6, 0.6, 3.4, 4.8, 5, "cream" }, { "ScrollEnd", 0.3, 0.8, 0.8, 2.1, 4.7, 5, "towerRed" }, { "ScrollEnd", 0.3, 0.8, 0.8, 4.7, 4.7, 5, "towerRed" },
		},
		Event = {
			{ "Megaphone", 1.2, 1.2, 1.6, -3.4, 5.4, -4.5, "towerRed" }, { "MegaphoneBell", 1.9, 1.9, 0.5, -3.4, 5.05, -5.5, "cream" }, { "Tickets", 1.8, 0.8, 1.8, 0.4, 5.4, -4.5, "hazard" },
			{ "StarPole", 0.4, 2.4, 0.4, 4, 5.4, -4.5, "metalDark" }, { "StarBar", 2.4, 0.8, 0.4, 4, 8.6, -4.5, "gold" }, { "StarBar", 0.8, 2.4, 0.4, 4, 7.8, -4.5, "gold" },
			{ "Speaker", 2, 1.8, 1.6, -3, 7.7, 0, "metalDark" }, { "Cone", 1.1, 1.1, 0.3, -3, 8.05, -0.9, "metal" }, { "Speaker", 2, 1.8, 1.6, 3, 7.7, 0, "metalDark" }, { "Cone", 1.1, 1.1, 0.3, 3, 8.05, -0.9, "metal" },
			{ "Crate", 2.4, 2.2, 1.8, -3.4, 4.8, 5, "crate" }, { "Sack", 2, 2.2, 1.7, 3.6, 4.8, 5, "sack" },
		},
		Spare = { -- "coming soon": the half-built stall, one of the hub's story moments
			{ "Plank", 8, 0.4, 1.3, -1, 5, -4.5, "woodLight" }, { "Plank", 8, 0.4, 1.3, -0.6, 5.4, -4.3, "woodLight", { rot = { 0, 6, 0 } } },
			{ "Bucket", 1.6, 1.6, 1.6, 4.2, 5, -4.5, "metal" }, { "Paint", 1.2, 0.2, 1.2, 4.2, 6.6, -4.5, "flowerOrange" },
			{ "Toolbox", 2.6, 1.4, 1.4, -3, 7.7, 0, "towerRed" }, { "ToolboxHandle", 1.2, 0.4, 0.4, -3, 9.1, 0, "metalDark" }, { "Crate", 2.4, 2.2, 1.8, 3.4, 4.8, 5, "crate" },
		},
	},
	-- Kit props round a stall's foot, by station: { kit model, studs along the stall, studs towards the pit, yaw, scale }.
	-- They stay inside the stall's own width (the Dig Tower's legs are 1.5 studs from its two neighbours) and beside
	-- the prompt pads.
	stationFoot = {
		Default = { { "DirtBones", -6.3, -10.9, 15, 1 }, { "ToolLean", -7.1, -8.9, 0, 1 }, { "Wheelbarrow", 6.3, -11.2, 82, 0.78 }, { "CrateSmall", -6.2, 10, -8, 1 }, { "Barrel", 6.2, 10, 0, 1 } },
		-- the props in front of a stall say what it does (CP2 review: Sell and Upgrade had the same ones)
		Sell = { { "Scale", -6.3, -10.6, 10, 1 }, { "CoinPile", 6.3, -10.6, 20, 1 }, { "CrateSmall", -6.2, 10, -8, 1 }, { "Barrel", 6.2, 10, 0, 1 } },
		Upgrade = { { "Anvil", -6.3, -10.6, 15, 1 }, { "Brazier", 6.3, -10.4, 0, 1 }, { "CrateSmall", -6.2, 10, -8, 1 }, { "ToolLean", 6.6, 9.6, 180, 1 } },
		Pets = { { "PetBed", -6.2, -10.6, 10, 0.9 }, { "CrateSmall", 6.3, -10.2, 12, 1 }, { "Barrel", -6.2, 10, 0, 1 }, { "DirtBones", 6.2, 10.2, 40, 1 } },
		Rebirth = { { "Pillar", -6.4, -10.4, 0, 1 }, { "Pillar", 6.4, -10.4, 0, 1 }, { "CrateSmall", -6.2, 10, -8, 1 }, { "Barrel", 6.2, 10, 0, 1 } },
		Event = { { "SpeakerStack", -6.4, -10.2, 0, 1 }, { "SpeakerStack", 6.4, -10.2, 0, 1 }, { "CrateSmall", -6.2, 10, -8, 1 }, { "Barrel", 6.2, 10, 0, 1 } },
		Leaderboards = { { "DirtBones", -6.3, -10.9, 15, 1 }, { "PodiumSet", 6.3, -10.4, 0, 1 }, { "CrateSmall", -6.2, 10, -8, 1 }, { "Barrel", 6.2, 10, 0, 1 } },
		Spare = { { "Planks", -6.2, -10.6, 80, 0.8 }, { "Sawhorse", 6.2, -10.4, 10, 1 }, { "CrateSmall", -6.2, 10, -8, 1 }, { "DirtBones", 6.2, 10.2, 40, 1 } },
		-- Gear and Codes: Default's path-side props only (2026-12-19, with the Dig Tower removed). The walking routes now
		-- pass in front of these two stalls, and the walk test's planner (PlayTests) cut straight through the crate and
		-- the barrel on their pit side (its navigation mesh does not see their small collision boxes) and stuck there:
		-- 3 of 18 walks. Without those two props all 18 pass (measured on a copy of the dev place, 2026-12-19).
		Gear = { { "DirtBones", -6.3, -10.9, 15, 1 }, { "ToolLean", -7.1, -8.9, 0, 1 }, { "Wheelbarrow", 6.3, -11.2, 82, 0.78 } },
		Codes = { { "DirtBones", -6.3, -10.9, 15, 1 }, { "ToolLean", -7.1, -8.9, 0, 1 }, { "Wheelbarrow", 6.3, -11.2, 82, 0.78 } },
	},
	-- Modelled stands in place of the generated stall: the Blender stands of art/world/kit (IMPORT.md there, "The hub
	-- swap"). ON since Max approved the swap (2026-12-01, "Yes, rebuild the hub"): a stall whose kind (its id without
	-- the trailing digits, as for stationDress) is in `kinds` gets a clone of the set-up model from `store` (made by the
	-- kit's StandSetup.makeTemplates; the build stops before replacing anything if it is missing), nested in its
	-- Station model, instead of the platform, posts, awning, counters, shelf, sign, vines and dress. The two prompt pads
	-- stay as they are. A place without ServerStorage.StandKit.Templates cannot rebuild the hub while this is on (the
	-- world place has it). Status: run in Studio 2026-12-01 on a throwaway hub copy, then on the real hub; the
	-- leaderboards (Station7) added 2026-12-02 (Max: "Yes, swap it in"; all world checks and 18 walks pass).
	stands = {
		use = true,
		store = { "ServerStorage", "StandKit", "Templates" }, -- a service, then folders: where the set-up stands are kept
		kinds = {
			Sell = { model = "SellHubStand" }, -- Station2, 6 and 10 on the round hub
			Upgrade = { model = "UpgradeHubStand" }, -- Station5
			-- The ring has no Attendant socket and no boards: its attendant stands in front of the ring, beside the
			-- button, on the side away from the Dig Tower ({ studs along the stall, studs towards the pit }, as
			-- stationFoot). Measured in Studio 2026-12-01 with the ring's real mesh shapes: its base fills everything
			-- nearer than about 4.5 studs in front of the middle, so a body there stands inside it; at (-4.5, -6) it is
			-- clear by at least 1.5 studs and 4.9 from the button. Its icon hangs on the Beam socket.
			Rebirth = { model = "RebirthLandmark", npcAt = { -4.5, -6 }, iconSocket = "Beam" }, -- Station12
			-- The leaderboards, "The Dig Cup" (art/world/kit/leaderboard_cup.py): three boards (money, diggers, playtime)
			-- under a gold cup, 22.6 studs wide, wider than a stall (Max, 2026-12-02: "B: full size, 30°", then "Yes, swap
			-- it in"). No sign board: the icon hangs on the cup (socket Cup); the label goes on the pit-side plate
			-- (PanelWord); the attendant stands behind the right board (socket Attendant). The boards' lists are not
			-- drawn by the hub: the game's server-fed display (src/Client/Controllers/LeaderboardController.luau,
			-- 2026-12-02) finds the stand by name and uses the sockets Board<Key>, ...Size, ...Aim.
			Leaderboards = { model = "LeaderboardStand", iconSocket = "Cup" }, -- Station7
		},
		npcLift = 0, -- the attendant marker's bottom above the grass (no platform under a stand; generated stalls keep Surface.stallPlatform)
		-- The words on a stand's boards: { carrier part, socket on the stand's Root, size attribute on the stand, face,
		-- the Stations field written }. "icon" is the short word (IMPORT.md "Signs": the long label wraps small on these
		-- boards); "label" writes the 3-8 word sign (WORLD_BRIEF's sign rule). Max's choice 2026-12-01 ("Word plus label
		-- plate", then "Yes, with the re-upload"): the short word on both faces of the roof board, the label on the word
		-- plate of the back panel (toward the pit) and on the name plate toward the ring path (the stands' board on the
		-- awning's flap, the ring's plaque; socket LabelPlate, in the kit's GLBs from 2026-12-01). A stand without a
		-- socket gets no words there (an older import without LabelPlate simply shows no path-side label).
		boards = {
			{ "SignTextFront", "SignFace", "SignSize", "Front", "icon" },
			{ "SignTextBack", "SignBack", "SignSize", "Back", "icon" },
			{ "PanelWordText", "PanelWord", "PanelWordSize", "Back", "label" },
			{ "LabelPlateText", "LabelPlate", "LabelPlateSize", "Front", "label" },
		},
		textGap = 0.02, -- studs between a board and its words
		textDepth = 0.12, -- the invisible part that carries the words (over 0.1: HubTests.overlaps shrinks every part by 0.1)
		iconAnchor = 0.2, -- the invisible part the floating icon hangs on (at the board's middle, or the kind's iconSocket)
		footProps = false, -- the stationFoot props round a stand's foot: off, the stands carry their own goods
		-- Max's decision 2026-12-01 ("Scoped exception"): the hub check (HubTests.check) leaves the modelled stands' meshes
		-- out of the toolkit's unique-mesh rule (more unique meshes than half the MeshParts warns, and any warning fails
		-- the hub line). The stands are hero models of 6 to 15 distinct meshes each; every stand of a kind is a clone of
		-- one template, so they already share what they can (5 stands: 28 unique meshes of 40). Every other MeshPart in
		-- the hub is still held to the rule. Only while `use` is on.
		uniqueMeshException = true,
		-- Task C, the hub stands cleanup (Max via the master chat, 2026-12-19: "Yes, your picks", after the Sell1
		-- sample of 2026-12-18). With `use` on, HubBuild leaves the stations in `remove` unbuilt (the slot stays grass),
		-- and every kept stand is cleaned by HubBuild's cleanStand: the two ground pads go; the prompt sits on one
		-- hidden PromptAnchor (tag StationPrompt, attributes Station, StationId and Reach, Attachment PromptPoint) in
		-- front of the counter; unseen walls close the back and sides (and the gap above the counter), so the prompt
		-- shows only from the front at reach 8; the back texts go and plain wood boards cover their white plates; the
		-- path side gets a name board and the line on the front plate, drawn by the GUI chat's StandSign (a copy of
		-- art/ui/stands/StandSign.luau in gen). The same function runs on a live hub (Hub.cleanStations), so a rebuild
		-- and an in-place run give the same parts.
		-- Kinds by stand model. prompt: the socket the anchor is measured from and how far in front of it (studs
		-- towards the ring path); walls: { name, low corner, high corner } in the station's frame (x along, y up from
		-- the grass, z towards the pit); cut: carriers removed; covers: { name, socket, width x height, studs off the
		-- socket towards the pit }; nameBoard: on a socket, its size, raised by `up`, `out` studs towards the ring
		-- path; line: the carrier that gets the line. A kind without `prompt` (the leaderboards: the boards are the
		-- station) loses its pads and gets no anchor.
		cleanup = {
			use = true,
			remove = { Index = true, Gear = true, Codes = true, Pets = true, Event = true, Spare = true },
			reach = 8, -- the prompt's distance (the Reach attribute; Sell1 sample: nearest root behind 10.46, beside 8.63)
			anchorUp = 2.5, -- the anchor's centre above the grass (the GUI chat: the card's centre sits 2.5 above it)
			anchorSize = 0.2,
			coverDepth = 0.1,
			coverColor = Color3.fromRGB(120, 78, 44), -- plain wood, as the sample
			kinds = (function()
				local V = Vector3.new
				-- the Sell and Upgrade stands share one frame (measured on Station2_Sell1, 2026-12-18)
				local stall = {
					prompt = { socket = "CounterFront", out = 0.6 },
					walls = {
						{ "Collide_BlockBack", V(-7.06, 0.15, 4.46), V(6.94, 10.15, 4.91) },
						{ "Collide_BlockSideL", V(6.95, 0.15, -4.23), V(7.4, 10.15, 4.91) },
						{ "Collide_BlockSideR", V(-7.51, 0.15, -4.23), V(-7.06, 10.15, 4.91) },
						{ "Collide_BlockFront", V(-7.06, 3.76, -4.23), V(6.94, 9.95, -3.78) },
					},
					cut = { "SignTextFront", "SignTextBack", "PanelWordText" },
					covers = { { "BackCoverTop", "SignBack", V(7.35, 1.75, 0), 0.06 }, { "BackCoverPanel", "PanelWord", V(8.35, 1.68, 0), 0.07 } },
					nameBoard = { socket = "SignFace", size = V(12, 3.2, 0.25), up = 0, out = 0.15 },
					line = "LabelPlateText",
				}
				return {
					SellHubStand = stall,
					UpgradeHubStand = stall,
					RebirthLandmark = { prompt = { socket = "Prompt", out = 1.8 }, line = "LabelPlateText" },
					LeaderboardStand = {},
				}
			end)(),
		},
	},
	-- The Blender prop kit in place of the block-built hub props (art/world/props_stud; Max 2026-12-02: "Yes, hub
	-- swap"). Off: the hub builds part for part as before. On (gen/PropSwap.luau): every kit model named in `kit` is a
	-- clone of the template of that name in `store` (set up by props_stud/studio/PropKitSetup, from the import or from
	-- studio/asset_ids.json), and each plot's fence, gate, trough and hay come from the templates too. The numbers
	-- below are the kit's own measures (props_stud/props.py) and apply only while `use` is on.
	props = {
		use = true, -- on since 2026-12-02 (Max: "Yes, rebuild it"); a hub build needs ServerStorage.PropKit.Templates
		store = { "ServerStorage", "PropKit", "Templates" }, -- a service, then folders: where the set-up props are kept
		kit = { "TreeS", "TreeM", "TreeL", "Bush", "BushWide", "FlowersA", "FlowersB", "Rock", "Lamp", "Bench", "Signpost", "Crates", "Barrel", "CloudA", "CloudB", "CloudC" },
		fence = {
			postModel = "FencePost", railsModel = "FenceRails", gateModel = "FenceGate",
			post = Vector3.new(2, 6, 2), -- a fence post with its cap: the bunting starts on its top
			bay = 6, -- a rail bay's length: posts 2 wide every 8 studs (plot.fencePostEvery) leave 6 between them
			rail = 1, -- a rail's thickness: the flag pole's base stands just inside it
			gatePost = Vector3.new(2, 8, 2), -- one of the gate's two posts: the unseen box players bump into
			gatePostAt = 7, -- its middle, studs either side of the gate's middle (12 clear between the posts: Surface.gateWidth)
			gateStub = Vector3.new(1, 3, 1), -- the gate's two rail stubs beyond a post, as one unseen box (the rails' own slab: 1 to 4 studs up)
			gateStubAt = Vector3.new(8.5, 2.5, 0), -- its middle, either side of the gate's middle: between the post and the first rail bay
			gateReach = 9, -- the gate with its rail stubs reaches this far either side of its middle
			gateShoulder = Vector3.new(8, 8, 0), -- where the bunting ends: a gate post's outer top corner
			-- These are the models' measures, written here because the plot is laid out by them. PropSwap.measure compares
			-- them with the templates before a plot is built and stops the build when a model has changed; this is
			-- how far (studs) a template may measure from them.
			tolerance = 0.01,
		},
		plot = { trough = "Trough", hay = "Hay" }, -- plot dressing swapped for templates (the pond stays block-built)
		ownerSignOut = 1.5, -- the owner sign's distance in front of the gate line (HubParts.ownerSignOut is 1): the gate's posts reach 1 stud in front of it
		ownerSignPostOut = 1.4, -- and its post's (HubParts.ownerSignPostOut is 0.9)
		-- What the swap changes in the hub's own placement while it is on (PropSwap.config), because some of the kit's
		-- props stand wider than the block-built ones. Only what differs is written here; everything else stays
		-- Config.Hub's, so a later change to the hub's lists carries into the swapped hub too.
		-- `hub`: values laid over Config.Hub (a table of named values is merged, anything else replaced): the lamps
		-- (base 3 x 3, was 1.8) half-way across the 4-stud strip between the ring path and the fence, whose posts are
		-- now 2 deep (lampRing is 134.6); the park ring's small props nearer their trees, clear of the plots'
		-- expansions (parkExtra.inward is 5 to 9; the rock is 9 x 5, was 5 x 4).
		hub = {
			lampRing = 133.5,
			parkExtra = { inward = { 0, 3 } },
		},
		-- `moves`: single props of Config.Hub.clusters moved clear of their neighbours: the group, the prop's name (it
		-- must stand once in the group), its new x and z.
		moves = {
			LawnFront = { Bush = { 9.5, -0.5 } }, -- was 8, -2: clear of the flower bed beside it
			LawnBack = { Rock = { 19, -4 } }, -- was 16, -5: clear of the bush beside it
		},
	},
	-- The half-built stall also gets scaffolding inside both ends and has only two of its awning's stripes laid.
	scaffold = { pole = Vector3.new(0.6, 11, 0.6), board = Vector3.new(6, 0.4, 2.2), boardHeights = { 5.6, 10 }, out = 3.4 },
	-- The plot template (the paddock's fence, gate and markers are placed from Config.Surface; these are the art's).
	plot = {
		grassThickness = 0.3,
		fencePost = Vector3.new(1.4, 5, 1.4),
		fencePostEvery = 8,
		fenceRail = 0.8,
		fenceRailHeights = { 1.6, 3.6 }, -- bottoms of the two rails
		gatePost = Vector3.new(1.6, 8, 1.6),
		gateBar = 1.6,
		poleBase = Vector3.new(1.8, 1, 1.8),
		padBorder = 0.5,
		spawnInner = Vector3.new(2.4, 0.06, 2.4),
		spotPad = Vector3.new(3, 0.08, 3),
		expansionStake = Vector3.new(1, 3, 1),
		expansionRope = 0.45, -- chunky: thin white ropes read as editor selection lines
		expansionRopeHeight = 1.8,
		expansionPlate = 0.12,
		podium = { -- our own display podium: a stepped plinth with a band in the plot's colour and four rope posts
			{ "Base", 6, 1, 6, 0, 0, 0, "stoneDark" }, { "Band", 5, 1, 5, 0, 1, 0, "accent", { accent = true } }, { "Top", 4, 1, 4, 0, 2, 0, "stone" },
			{ "Post", 0.5, 1.8, 0.5, -2.7, 1, -2.7, "woodDark" }, { "Post", 0.5, 1.8, 0.5, 2.7, 1, -2.7, "woodDark" },
			{ "Post", 0.5, 1.8, 0.5, -2.7, 1, 2.7, "woodDark" }, { "Post", 0.5, 1.8, 0.5, 2.7, 1, 2.7, "woodDark" },
			{ "Plaque", 2.4, 0.9, 0.2, 0, 0.1, -3.05, "gold" },
		},
		trough = { at = Vector3.new(-21, 0, 4.2), rows = {
			{ "Trough", 7, 1.5, 2.2, 0, 0, 0, "wood" }, { "Water", 6.2, 0.2, 1.5, 0, 1.4, 0, "water" },
			{ "Leg", 0.7, 0.5, 2.4, -2.6, 0, 0, "woodDark" }, { "Leg", 0.7, 0.5, 2.4, 2.6, 0, 0, "woodDark" },
		} },
		hay = { at = Vector3.new(24, 0, 4.5), rows = {
			{ "Bale", 4, 2.4, 2.6, 0, 0, 0, "straw" }, { "Bale", 4, 2.4, 2.6, 0.6, 2.4, 0.2, "straw", { rot = { 0, 10, 0 } } },
			{ "Band", 0.4, 2.5, 2.7, -1, 0, 0, "rope" }, { "Band", 0.4, 2.5, 2.7, 1, 0, 0, "rope" },
		} },
		pond = { at = Vector3.new(26.5, 0, 43), rows = {
			{ "Water", 9, 0.25, 7, 0, 0, 0, "water" }, { "Deep", 5, 0.3, 3.4, 0.4, 0, 0.2, "waterDeep" },
			{ "Stone", 2.4, 1.2, 2, -4.6, 0, -2.6, "stone" }, { "Stone", 1.6, 0.8, 1.6, 4.8, 0, 2.8, "stoneDark" }, { "Stone", 1.8, 1, 1.4, 4, 0, -3.4, "stone" },
		} },
		treeAt = Vector3.new(-26.5, 0, 42.5),
		tree = "TreeS",
		treeYaw = 40,
		signFrame = 0.4, -- the plot-colour frame shows this far round the owner sign
	},
	-- Hub props (ReplicatedStorage.WorldKit.Surface). Trees are a segmented trunk and flat leaf slabs.
	kit = {
		TreeS = {
			{ "Trunk", 2.4, 3.6, 2.4, 0, 0, 0, "trunkA", { shadow = true } }, { "Trunk", 2.4, 3.6, 2.4, 0, 3.6, 0, "trunkB", { shadow = true } },
			{ "Leaf", 10, 2.6, 10, 0, 7.2, 0, "leafA", { shadow = true, soft = true } }, { "Leaf", 7, 2.6, 7, 0.8, 9.8, -0.6, "leafB", { shadow = true, soft = true } },
		},
		TreeM = {
			{ "Trunk", 3, 4, 3, 0, 0, 0, "trunkA", { shadow = true } }, { "Trunk", 3, 4, 3, 0, 4, 0, "trunkB", { shadow = true } },
			{ "Trunk", 3, 4, 3, 0, 8, 0, "trunkA", { shadow = true } }, { "Trunk", 3, 4, 3, 0, 12, 0, "trunkB", { shadow = true } },
			{ "Leaf", 14, 3, 14, 0, 16, 0, "leafA", { shadow = true, soft = true } }, { "Leaf", 10, 3, 10, 1, 19, -1, "leafB", { shadow = true, soft = true } },
			{ "Leaf", 6, 3, 6, -1, 22, 1, "leafA", { shadow = true, soft = true } },
		},
		TreeL = {
			{ "Trunk", 3.6, 4.6, 3.6, 0, 0, 0, "trunkA", { shadow = true } }, { "Trunk", 3.6, 4.6, 3.6, 0, 4.6, 0, "trunkB", { shadow = true } },
			{ "Trunk", 3.6, 4.6, 3.6, 0, 9.2, 0, "trunkA", { shadow = true } }, { "Trunk", 3.6, 4.6, 3.6, 0, 13.8, 0, "trunkB", { shadow = true } },
			{ "Trunk", 3.6, 4.6, 3.6, 0, 18.4, 0, "trunkA", { shadow = true } },
			{ "Leaf", 18, 3.6, 18, 0, 23, 0, "leafC", { shadow = true, soft = true } }, { "Leaf", 13, 3.6, 13, -1.2, 26.6, 1, "leafA", { shadow = true, soft = true } },
			{ "Leaf", 8, 3.6, 8, 1, 30.2, -1, "leafB", { shadow = true, soft = true } },
		},
		Bush = { { "Bush", 5, 2.6, 5, 0, 0, 0, "leafA", { soft = true } }, { "Bush", 3.4, 2, 3.4, 0.6, 2.6, -0.4, "leafB", { soft = true } } },
		BushWide = { { "Bush", 8, 2.4, 4.6, 0, 0, 0, "leafC", { soft = true } }, { "Bush", 4, 2, 3.4, -1.6, 2.4, 0.2, "leafA", { soft = true } }, { "Bush", 3, 1.6, 3, 2.2, 2.4, -0.3, "leafB", { soft = true } } },
		FlowersA = {
			{ "Bed", 4.4, 0.3, 4.4, 0, 0, 0, "leafC" }, { "Flower", 0.9, 0.9, 0.9, -1.2, 0.3, -1, "flowerWhite" }, { "Flower", 0.9, 1.3, 0.9, 1, 0.3, -1.3, "flowerYellow" },
			{ "Flower", 0.9, 1.1, 0.9, 0, 0.3, 0.2, "flowerOrange" }, { "Flower", 0.9, 0.8, 0.9, -1.4, 0.3, 1.3, "flowerYellow" }, { "Flower", 0.9, 1.2, 0.9, 1.4, 0.3, 1.1, "flowerWhite" },
		},
		FlowersB = {
			{ "Bed", 6, 0.3, 3, 0, 0, 0, "leafC" }, { "Flower", 0.9, 1.2, 0.9, -2.2, 0.3, 0, "flowerOrange" }, { "Flower", 0.9, 0.9, 0.9, -0.8, 0.3, 0.7, "flowerWhite" },
			{ "Flower", 0.9, 1.3, 0.9, 0.7, 0.3, -0.6, "flowerYellow" }, { "Flower", 0.9, 1, 0.9, 2.2, 0.3, 0.4, "flowerWhite" },
		},
		Rock = { { "Rock", 3.2, 2, 2.8, 0, 0, 0, "stone" }, { "Rock", 2, 1.4, 1.8, 2, 0, 1, "stoneDark" }, { "Rock", 1.4, 0.9, 1.2, -1.9, 0, -1.2, "stoneDark" } },
		Lamp = {
			{ "Base", 1.8, 0.6, 1.8, 0, 0, 0, "metalDark" }, { "Pole", 0.7, 9, 0.7, 0, 0.6, 0, "metalDark", { shadow = true } },
			{ "Lantern", 2, 2, 2, 0, 9.6, 0, "lampGlow", { neon = true } }, { "Cap", 2.6, 0.5, 2.6, 0, 11.6, 0, "metalDark" },
		},
		Bench = {
			{ "Seat", 6, 0.5, 2, 0, 1.4, 0, "wood" }, { "Back", 6, 1.7, 0.4, 0, 1.9, 0.8, "wood" },
			{ "Leg", 0.5, 1.4, 1.8, -2.4, 0, 0, "woodDark" }, { "Leg", 0.5, 1.4, 1.8, 2.4, 0, 0, "woodDark" },
		},
		Barrier = {
			{ "Post", 0.7, 3.2, 0.7, -2.8, 0, 0, "cream" }, { "Post", 0.7, 3.2, 0.7, 2.8, 0, 0, "cream" },
			{ "Board", 1.6, 1.3, 0.4, -2.4, 1.6, 0, "hazard" }, { "Board", 1.6, 1.3, 0.4, -0.8, 1.6, 0, "hazardDark" },
			{ "Board", 1.6, 1.3, 0.4, 0.8, 1.6, 0, "hazard" }, { "Board", 1.6, 1.3, 0.4, 2.4, 1.6, 0, "hazardDark" },
		},
		Wheelbarrow = {
			{ "Tray", 3.4, 1.4, 2.6, 0, 1, 0, "towerRed" }, { "Dirt", 3, 0.9, 2.2, 0, 2.4, 0, "dirt" }, { "DirtTop", 1.6, 0.7, 1.4, 0.2, 3.3, 0, "dirtDark" },
			{ "Wheel", 0.5, 1.6, 1.6, -2.2, 0, 0, "metalDark" }, { "Handle", 3, 0.3, 0.3, 3, 1.9, -1, "woodLight" }, { "Handle", 3, 0.3, 0.3, 3, 1.9, 1, "woodLight" },
			{ "Leg", 0.3, 1, 0.3, 1.4, 0, -1, "metalDark" }, { "Leg", 0.3, 1, 0.3, 1.4, 0, 1, "metalDark" },
		},
		DirtPile = {
			{ "Dirt", 4, 4, 4, 0, 0, 0, "dirt" }, { "Dirt", 4, 4, 4, 3.6, 0, 1.2, "dirtDark", { rot = { 0, 12, 0 } } }, { "Dirt", 4, 4, 4, 1.4, 4, 0.4, "dirt", { rot = { 0, -9, 0 } } },
			{ "Shovel", 0.5, 5, 0.5, -2.8, 0, 1.6, "woodLight", { rot = { 0, 0, 14 } } }, { "Blade", 1.6, 1.6, 0.3, -2.3, 0, 1.6, "metal" },
		},
		Crates = { { "Crate", 3, 3, 3, 0, 0, 0, "crate" }, { "Crate", 3, 3, 3, 3.3, 0, 0.5, "crateDark", { rot = { 0, 10, 0 } } }, { "Crate", 2.6, 2.6, 2.6, 1.4, 3, 0.2, "crate", { rot = { 0, -8, 0 } } } },
		Signpost = {
			{ "Post", 0.7, 7, 0.7, 0, 0, 0, "woodDark" }, { "Arrow", 4, 1.2, 0.3, 1.4, 5.4, 0, "cream" }, { "Arrow", 4, 1.2, 0.3, -1.4, 3.8, 0, "woodLight" },
		},
		Picnic = {
			{ "Blanket", 3, 0.12, 3, -1.5, 0, -1.5, "towerRed" }, { "Blanket", 3, 0.12, 3, 1.5, 0, -1.5, "cream" }, { "Blanket", 3, 0.12, 3, -1.5, 0, 1.5, "cream" },
			{ "Blanket", 3, 0.12, 3, 1.5, 0, 1.5, "towerRed" }, { "Basket", 2, 1.4, 1.4, 1.2, 0.12, 0.8, "woodLight" }, { "BasketLid", 2.1, 0.3, 1.5, 1.2, 1.52, 0.8, "wood" },
			{ "Apple", 0.7, 0.7, 0.7, -1.4, 0.12, -0.6, "towerRed" },
		},
		Pond = {
			{ "Water", 28, 0.3, 18, 0, 0, 0, "water" }, { "Water", 16, 0.3, 8, 5, 0, 11, "water" }, { "Deep", 18, 0.34, 10, 0, 0, 0, "waterDeep" },
			{ "Stone", 3.4, 1.6, 3, -13, 0, -8, "stone" }, { "Stone", 2.4, 1.2, 2.2, 13.4, 0, -7, "stoneDark" }, { "Stone", 3, 1.4, 2.6, -6, 0, 12, "stone" },
			{ "Reed", 0.6, 4, 0.6, 12.6, 0, 6, "leafC" }, { "Reed", 0.6, 3.2, 0.6, 13.6, 0, 7.2, "leafA" }, { "ReedTop", 0.9, 1.4, 0.9, 12.6, 4, 6, "woodDark" },
		},
		CloudA = { { "Cloud", 46, 8, 24, 0, 0, 0, "cloud" }, { "Cloud", 30, 7, 18, 12, 6, 3, "cloud" }, { "Cloud", 24, 6, 16, -17, 3, -3, "cloudShade" }, { "Cloud", 26, 5, 14, 3, -4, 5, "cloudShade" } },
		CloudB = { { "Cloud", 34, 7, 20, 0, 0, 0, "cloud" }, { "Cloud", 22, 6, 14, -9, 5, 2, "cloud" }, { "Cloud", 18, 5, 12, 13, 2, -2, "cloudShade" } },
		CloudC = { { "Cloud", 58, 9, 26, 0, 0, 0, "cloud" }, { "Cloud", 36, 8, 20, -12, 7, -2, "cloud" }, { "Cloud", 28, 7, 16, 16, 6, 4, "cloud" }, { "Cloud", 30, 6, 18, 24, -3, -4, "cloudShade" }, { "Cloud", 26, 5, 14, -24, -3, 5, "cloudShade" } },
		-- round a stall's foot (after Max's concept pictures): leaning tools, dirt with a bone, crates, barrels, a brazier
		ToolLean = {
			{ "Handle", 0.45, 5, 0.45, -0.8, 0.8, 0, "woodLight", { rot = { 0, 0, -10 } } }, { "Blade", 1.5, 1.6, 0.3, -1.25, 0, 0, "metal", { rot = { 0, 0, -10 } } },
			{ "Handle", 0.45, 4.6, 0.45, 0.8, 0, 0.3, "woodLight", { rot = { 0, 0, 14 } } }, { "Pick", 3, 0.5, 0.5, 1.35, 4.2, 0.3, "metalDark", { rot = { 0, 0, 14 } } },
		},
		DirtBones = {
			{ "Dirt", 3.2, 1.2, 2.8, 0, 0, 0, "dirt" }, { "Dirt", 1.8, 0.8, 1.6, 0.3, 1.2, 0.1, "dirtDark" },
			{ "Bone", 1.6, 0.35, 0.35, -0.9, 1.25, -0.9, "bone", { rot = { 0, 25, 0 } } }, { "BoneEnd", 0.6, 0.55, 0.55, -1.6, 1.15, -1.22, "bone" }, { "BoneEnd", 0.6, 0.55, 0.55, -0.2, 1.15, -0.58, "bone" },
		},
		CrateSmall = { { "Crate", 2.6, 2.6, 2.6, 0, 0, 0, "crate" }, { "CrateBand", 2.75, 0.4, 2.75, 0, 1.1, 0, "crateDark" }, { "Box", 1.6, 1.4, 1.6, 0.2, 2.6, -0.2, "crateDark", { rot = { 0, 18, 0 } } } },
		Barrel = { { "Barrel", 2.3, 3, 2.3, 0, 0, 0, "wood" }, { "Hoop", 2.5, 0.4, 2.5, 0, 0.5, 0, "metalDark" }, { "Hoop", 2.5, 0.4, 2.5, 0, 2.1, 0, "metalDark" }, { "Lid", 2, 0.2, 2, 0, 3, 0, "woodDark" } },
		Brazier = {
			{ "Foot", 2.6, 0.5, 2.6, 0, 0, 0, "metalDark" }, { "Bowl", 2.2, 1.4, 2.2, 0, 0.5, 0, "metalDark" }, { "Coals", 1.8, 0.4, 1.8, 0, 1.9, 0, "dirtDark" },
			{ "Fire", 1.3, 1.5, 1.3, 0, 2.2, 0, "fireNeon", { neon = true } }, { "FireTip", 0.7, 0.9, 0.7, 0.1, 3.6, 0, "padNeon", { neon = true } },
		},
		PetBed = { { "Bed", 3.4, 0.9, 2.6, 0, 0, 0, "cream" }, { "Cushion", 2.6, 0.6, 1.8, 0, 0.9, 0, "sack" }, { "Ball", 1.1, 1.1, 1.1, 1.3, 1.5, 0.2, "hazard" } },
		SpeakerStack = { { "Speaker", 2.4, 2.6, 2.2, 0, 0, 0, "metalDark" }, { "Cone", 1.5, 1.5, 0.3, 0, 0.55, -1.25, "metal" }, { "Speaker", 2, 1.8, 1.9, 0, 2.6, 0, "metalDark" }, { "Cone", 1, 1, 0.3, 0, 3, -1.1, "metal" } },
		Pillar = { { "Base", 2.4, 0.7, 2.4, 0, 0, 0, "stoneDark" }, { "Shaft", 1.6, 4.2, 1.6, 0, 0.7, 0, "stone" }, { "Cap", 2.2, 0.6, 2.2, 0, 4.9, 0, "stoneDark" }, { "Gem", 1, 1, 1, 0, 5.5, 0, "crystalNeon", { neon = true, rot = { 0, 45, 0 } } } },
		PodiumSet = { { "Podium", 1.8, 1.4, 1.8, -1.9, 0, 0, "stone" }, { "Podium", 1.8, 2.2, 1.8, 0, 0, 0, "gold" }, { "Podium", 1.8, 0.9, 1.8, 1.9, 0, 0, "stoneDark" } },
		Scale = { -- a balance scale for the sell stall
			{ "Foot", 1.8, 0.4, 1.8, 0, 0, 0, "woodDark" }, { "Post", 0.4, 3.6, 0.4, 0, 0.4, 0, "metal" }, { "Beam", 3.8, 0.3, 0.3, 0, 3.9, 0, "metal" },
			{ "String", 0.12, 1.2, 0.12, -1.7, 2.7, 0, "rope" }, { "String", 0.12, 0.9, 0.12, 1.7, 3, 0, "rope" },
			{ "Pan", 1.4, 0.2, 1.4, -1.7, 2.5, 0, "gold" }, { "Pan", 1.4, 0.2, 1.4, 1.7, 2.8, 0, "gold" }, { "Weight", 0.6, 0.5, 0.6, -1.7, 2.7, 0, "metalDark" },
		},
		CoinPile = { -- coins in front of the sell stall
			{ "Sack", 1.8, 2, 1.6, -0.8, 0, 0.6, "sack" }, { "Coins", 2.2, 0.5, 2, 0.7, 0, -0.4, "gold" }, { "Coins", 1.6, 0.5, 1.4, 0.6, 0.5, -0.3, "gold", { rot = { 0, 20, 0 } } },
			{ "Coins", 1, 0.5, 0.9, 0.7, 1, -0.4, "gold", { rot = { 0, 45, 0 } } }, { "Coin", 0.8, 0.25, 0.8, 1.9, 0, 0.6, "gold" },
		},
		Anvil = { -- an anvil for the upgrade workshop
			{ "Block", 2.6, 1.2, 1.8, 0, 0, 0, "woodDark" }, { "Base", 2.2, 0.8, 1.4, 0, 1.2, 0, "metalDark" }, { "Waist", 1.2, 0.9, 0.9, 0, 2, 0, "metalDark" },
			{ "Top", 3.2, 0.9, 1.3, 0, 2.9, 0, "metal" }, { "Horn", 1.1, 0.6, 0.7, 2.1, 3.05, 0, "metal" },
		},
		Planks = { { "Plank", 6, 0.4, 1.3, 0, 0, 0, "woodLight" }, { "Plank", 6, 0.4, 1.3, 0.2, 0.4, 0.2, "woodLight", { rot = { 0, 7, 0 } } }, { "Plank", 6, 0.4, 1.3, -0.2, 0.8, -0.1, "wood", { rot = { 0, -5, 0 } } } },
		Sawhorse = { { "Beam", 4, 0.5, 0.8, 0, 2, 0, "wood" }, { "Leg", 0.5, 2, 0.5, -1.6, 0, 0, "woodDark" }, { "Leg", 0.5, 2, 0.5, 1.6, 0, 0, "woodDark" }, { "Bucket", 1.4, 1.4, 1.4, 0.2, 2.5, 0, "metal" }, { "Paint", 1.1, 0.2, 1.1, 0.2, 3.9, 0, "flowerOrange" } },
		Paw = { { "Pad", 1.3, 0.06, 1.1, 0, 0, 0.5, "paw" }, { "Toe", 0.45, 0.06, 0.45, -0.6, 0, -0.5, "paw" }, { "Toe", 0.45, 0.06, 0.45, 0, 0, -0.75, "paw" }, { "Toe", 0.45, 0.06, 0.45, 0.6, 0, -0.5, "paw" } },
	},
	-- What stands in each lawn between two plots, as { kit model, studs clockwise, studs outward, yaw, scale } from the
	-- cluster's anchor. Made things are turned in 90-degree steps plus a few degrees; grown things any way.
	clusters = {
		LawnFront = { { "TreeM", 0, 4, 20, 1 }, { "Bush", 8, -2, 40, 1, { soft = true } }, { "BushWide", -8, 6, 110, 0.9 }, { "FlowersA", 5, -9, 10, 1 }, { "Rock", -10, -4, 70, 1 }, { "Bench", -1, -13, 180, 1 } },
		LawnBack = { { "TreeL", -2, 0, 200, 1 }, { "TreeS", 13, 7, 80, 1.1 }, { "TreeM", -15, 9, 300, 0.9 }, { "Bush", 7, -8, 140, 1.1, { soft = true } }, { "FlowersB", -8, -10, 95, 1 }, { "Rock", 16, -5, 30, 1.2 } },
		North = { { "Pond", 0, 60, 8, 1 }, { "TreeL", -34, 70, 50, 1.05 }, { "TreeM", 32, 76, 130, 1 }, { "TreeS", 22, 52, 260, 1 }, { "Bench", -8, 44, 172, 1 }, { "Picnic", 12, 40, 14, 1 },
			{ "FlowersA", -22, 48, 0, 1 }, { "Bush", 30, 58, 60, 1, { soft = true } }, { "Signpost", -40, 30, 96, 1 }, { "Crates", 44, 34, 8, 1 }, { "Rock", -18, 72, 200, 1.3 } },
	},
	northAnchor = 140, -- the north park's cluster anchor, studs from the pit centre (behind the Dig Tower)
	-- Where the Dig Tower stood, with tower.use off (2026-12-19): two trees, a bench facing the pit and a lamp, in the
	-- grass between the rim (80) and the ring path (108), clear of the Rebirth and Index stands (their boxes start 17
	-- and 15 studs either side of north). Same rows as clusters (kit model, studs clockwise, studs outward, yaw, scale).
	towerSpot = { { "TreeS", -8.5, 19, 10, 1 }, { "TreeS", 7, 21, 200, 1 }, { "Bench", -2, 8, 180, 1 }, { "Lamp", 4, 8, 0, 1 } },
	towerSpotAnchor = 80, -- studs from the pit centre: the rim's outer edge
}

-- The shared vertical elements (WORLD_BRIEF 7.5): the elevator notch and rail at north, the depth ruler beside it,
-- one landing ledge per biome, the pit boundary panels and the dig volume markers.
Config.Shared = {
	notchWidth = 8, -- the notch in the pit wall at north, along the wall ...
	notchDepth = 6, -- ... and into it. Everything of the rail stays inside it, outside the dig cylinder.
	railX = 2.2, -- the two rails stand this far either side of the notch's middle ...
	railOut = 4.4, -- ... and this far behind the pit wall
	railSize = 1, -- a rail's thickness
	tieEvery = 8, -- studs between the ties that join the rails
	tie = Vector3.new(5.4, 0.6, 0.6),
	rack = Vector3.new(1.2, 0, 0.5), -- the toothed strip between the rails: width and depth (it is as long as the rail)
	railTop = 8, -- the rail reaches this far above the rim (into the parked cage)
	railTopNoTower = -0.7, -- with Hub.tower.use off: the rail's top this far from the rim's top, just under the LiftPlate
	rulerSide = 3.5, -- the depth ruler: a mast inside the notch, this far clockwise of its middle ...
	rulerOut = 0.6, -- ... its middle this far behind the pit wall's line
	rulerStrip = Vector3.new(0.8, 0, 0.8), -- the mast's width and depth (it is as long as the rail)
	tickEvery = 16, -- a tick mark every this many studs of depth
	tick = Vector3.new(0.9, 0.8, 0.9), -- a tick is a dark block round the mast
	plateEvery = 64, -- a number plate every this many studs
	plate = Vector3.new(7, 3.4, 0.6),
	plateOut = 0.7, -- the plate's middle behind the pit wall's line: it hangs beside the notch, outside the dig cylinder
	plateSide = 4.2, -- the plate's middle, clockwise of the mast
	-- The landing ledge of a biome: a platform hung under its ceiling at north, beside the rail.
	landingBelowCeiling = 16, -- the landing's floor, studs under the biome's ceiling
	landingWidth = 30, -- along the wall
	landingDepth = 20, -- back from the pit wall
	landingThickness = 2,
	landingGlow = 0.8, -- the glowing strip under the deck's edge over the pit
	lightBulb = 1, -- the glowing block that holds each landmark light (BiomeBuild.light)
	landingPost = 1.6, -- the four posts that hang it from the ceiling
	landingRail = Vector3.new(0.6, 3.2, 0.6), -- a railing post; the rail bar is as thick
	landingRailEvery = 6,
	landingRailPost = 2, -- the landing side rails' square posts (BiomeBuild; upright, on the 2-stud grid)
	capLip = 2, -- with a biome's capTop: the bright lip along a cap's pit edge, studs wide (BiomeBuild default)
	landingSign = Vector3.new(10.4, 6, 0.6), -- the biome's name, once either side of the rail (the north nameplates)
	landingSignDrop = 1, -- the sign's top, studs under the ceiling
	landingSignOut = 0.5, -- its middle behind the pit wall's line
	landingDoor = 9, -- the pit boundary is open this high above the landing's floor (the name signs hang above it)
	landingSignSide = 9.6, -- the two name signs hang this far either side of the notch's middle
	landingLight = { range = 34, brightness = 0.7, color = Color3.fromRGB(255, 226, 170) },
	stopPad = Vector3.new(5, 0.2, 4), -- the elevator stop marker behind the rail
	stopOut = 10, -- its middle, studs behind the pit wall
	vendorPad = Vector3.new(6, 0.2, 6), -- where a vendor could stand
	vendorAt = Vector2.new(9, 12), -- clockwise of the middle, back from the pit wall
	-- Pit boundary: invisible panels on the pit wall's line wherever a gallery is open, so players stay in the pit.
	panelThickness = 1,
	-- A biome's shell.
	trimDepth = 2, -- how far the trim ring of a transition band reaches into the slab behind it
	slabReach = 8, -- the ceiling slab runs this far past the gallery's outer ring
	capThickness = 4, -- a terrace's floor: the brighter cap layer
	capOverhang = 1, -- caps of the inner cliffs reach this far out over their cliff (never at the pit wall)
	cliffThickness = 8,
	plateText = "%d", -- a depth plate's text: the depth in studs below the rim
	rulerColors = { strip = Color3.fromRGB(250, 246, 235), tick = Color3.fromRGB(86, 80, 74), plate = Color3.fromRGB(86, 80, 74), plateText = Color3.fromRGB(255, 204, 51) }, -- ticks and plates over the near-black line (were 52, 48, 44)
	railColors = { rail = Color3.fromRGB(84, 90, 102), tie = Color3.fromRGB(120, 128, 140), rack = Color3.fromRGB(255, 204, 51) },
	-- The next biome's marker (SharedBuild): a glowing panel in the notch behind the ties, over the last 12 studs of every
	-- built band, in a Neon colour of the biome below it. neon[i] = { the palette's Neon part colour, scale } for biome i,
	-- each on a starred row of the Neon chart; no entry, no marker (biomes 5, 7 and 9 have placeholder palettes).
	-- out: 5.75 until 2026-12-02; 5.8 puts the marker in the plane of the notch's back panel (notchDepth - thickness / 2).
	nextMarker = { size = Vector3.new(8, 12, 0.4), out = 5.8, neon = { [2] = { "glowPart", 0.75 }, [3] = { "orePart", 1 }, [4] = { "glowPart", 1 }, [5] = { "orePart", 1 }, [6] = { "glowPart", 1 }, [7] = { "glowPart", 1 }, [8] = { "glowPart", 1 }, [9] = { "glowPart", 1 }, [10] = { "glowPart", 1 } } }, -- [5] the Fizz Gem's violet, uncalibrated (b05 spec v002 22.6); [6] Ember Core's glow (b06 spec v003 14); [7] Upside Outback's near-white glow (b07 spec v002 14); [8] Star Side's cyan glow, uncalibrated (b08 spec v002 14, ruling 6); [9] Cheddar Moon's near-white glow, uncalibrated (b09 spec v002 14); [10] Void Isles' violet glow, measured #9C00F2 (b10 spec v002 14)
	-- The notch's back (Max, 2026-12-02, "Yes, go ahead" on the world fixes): a solid panel at the back of the notch over
	-- each built band, in that band's wall colour with its tile, CanQuery on (the game's ground rays stop on it), behind
	-- the rail. It leaves the next-biome marker's 12 studs to the marker (the same plane) and stays open over the
	-- landing's deck and door, so riders can step off the cage.
	notchBack = { thickness = 0.4 },
	-- The pit's floor under the deepest built band (the same decision): a solid disc across the pit and the galleries, its
	-- top at that band's bottom, styled as the next biome's crust, not yet broken: the hub's dirt with our tile, and
	-- glowing cracks in the next biome's glow (none under the last biome). It moves down with BuiltBiomes. Phase 4 makes
	-- it the sealed floor with the locked hatch. Checks.digCylinder lets it through (attribute PitFloor).
	bottomCap = {
		thickness = 8, -- as deep as a transition band
		radius = 170, -- covers the slab's outer ring (apothem PIT_RADIUS + GALLERY_DEPTH + slabReach = 168, corners 169.4)
		crack = { width = 1.2, height = 0.35, rise = 0.05 }, -- rise: the cracks stand this far proud of the top (no shared plane)
		-- each crack: { angle, inner, bend, outer, turn }: from `inner` studs out along `angle` to `bend`, then on to `outer`
		-- turned by `turn` degrees; all inside the pit, where the falling camera sees them
		cracks = { { 15, 6, 24, 44, 14 }, { 80, 8, 26, 40, -12 }, { 140, 6, 22, 46, 10 }, { 205, 10, 28, 42, -16 }, { 260, 6, 20, 38, 12 }, { 320, 8, 26, 48, -10 } },
	},
	landingColors = { deck = Color3.fromRGB(172, 122, 78), trim = Color3.fromRGB(128, 84, 52), post = Color3.fromRGB(84, 90, 102), rail = Color3.fromRGB(250, 246, 235),
		stop = Color3.fromRGB(148, 118, 30), vendor = Color3.fromRGB(196, 150, 96) },
}

-- ---------------------------------------------------------------------------------------------------------------------
-- BIOME 1: BLOSSOM VALLEY (BIOME_BIBLE.md; palette from BiomePalette[1]). A sunny garden valley of blush-stone terraces.
-- Heights ("floor", "y") are studs above the BOTTOM of the band; rings are studs from the pit centre; angles as
-- everywhere (0 = north, clockwise). Changed against the bible's cross-section: the three smaller landmarks stand on
-- the middle terrace and rise past the balcony (the balcony has 32 studs under the ceiling; a 45 to 60-stud landmark
-- does not fit on it). Everything stays at 65 studs or more from the pit's axis.
-- ---------------------------------------------------------------------------------------------------------------------
Config.BuiltBiomes = 10 -- how many biomes are built: the rail, the ruler, the markers and the checks reach this deep

Config.B01 = require(script.Parent.ConfigB01) -- its table lives in ConfigB01.luau (a ModuleScript holds at most 200,000 characters)

-- A config for a square pit (see Config.Square), with further values replaced. `side` is the pit's side in studs;
-- without it the side is Config.Square.side.
-- ---------------------------------------------------------------------------------------------------------------------
-- BIOME 2: CRYSTAL FALLS (BIOME_BIBLE.md; palette from BiomePalette[2]). A cool, dark cavern forest where giant pastel
-- crystals grow from floor to ceiling and the water glows. Tall, thin, faceted shapes; never gloomy.
-- Two terraces only, so its two big walls stand on other rings than Blossom Valley's: a wide lower terrace close to
-- the band's bottom (ring 64 to 128), a wall on ring 128, an upper shelf, and the far wall on ring 160, which is
-- rock with our tile for its lower 36 studs and a haze above (the bible's five backdrop bands, top first).
-- Things that stand against a wall are at multiples of 15 degrees (the middle of a side of the 24-sided ring), or
-- are put on the flat face with BiomeBuild.onWall.
-- Changed against the bible: the Crystal Organ (60 studs) stands on the lower terrace against the wall, because the
-- shelf has 56 studs under the ceiling; the third waterfall is the Twin Falls Arch's own.
-- NOT COMPARED with the reference game's crystal zone: frames 3 to 5 never arrived, and Max said on 2026-11-30 to
-- build without them. Name and theme stay unapproved until they are compared.
-- ---------------------------------------------------------------------------------------------------------------------
Config.B02 = require(script.Parent.ConfigB02) -- its table lives in ConfigB02.luau (a ModuleScript holds at most 200,000 characters)

-- ---------------------------------------------------------------------------------------------------------------------
-- BIOME 3: WAFER CLIFFS (BIOME_BIBLE.md; palette from BiomePalette[3]). A bakery canyon: a tall wall of stacked wafer and
-- cake layers close to the pit, icing dripping off every layer, chocolate running down; the Layer Cake Tower stands in
-- front of it and three sweet machines stand on the cake's flat top. Vertical stacks; round sweets are stepped blocks
-- (two crossed slabs per tier); every size is a multiple of 2 studs and every story-group item stands at scale 1.
-- Cream, caramel and chocolate; candy blue only on the heroes, the animal spots and the rock candy; the Layer Cake Tower
-- carries the only pure white and the only flames.
-- Changed against the bible's cross-section (research/phase3/b03_wafer_cliffs_spec_v002.md, section 17 item 1; Max
-- approved every change on 2026-12-01): the plateau is at +72, not +92, so the three smaller landmarks (44 studs, not
-- 50 to 60) stand on it and reach into the top floor's first sight; the cake wall is 64 studs, still the tallest and
-- closest wall of biomes 1 to 4; the lead is 110 studs with three candles on a 24-wide top tier; the ceiling is sponge
-- with five icing pours in clusters, not white all over; standing canes hook the ceiling with their crooks; the
-- backdrop runs caramel at the top and cream at the foot; the dispenser is an open cage, not a glass cube. The top
-- floor's "lead seen 50%" target is waived for this lead (Max): the top floor sees its candles and flames only.
-- Things that stand against the cake wall are at multiples of 15 degrees or are put on the flat face with
-- BiomeBuild.onWall, and wallDetail and far assert that each one fits on its side.
-- NOT COMPARED with the reference game's candy zone (frames 3 to 5 never arrived); name and theme are placeholders.
-- ---------------------------------------------------------------------------------------------------------------------
Config.B03 = require(script.Parent.ConfigB03) -- its table lives in ConfigB03.luau (a ModuleScript holds at most 200,000 characters)

-- ---------------------------------------------------------------------------------------------------------------------
-- BIOME 4: GLOW CIRCUIT (BIOME_BIBLE.md; palette from BiomePalette[4]). A buried toy machine city of chunky dark blocks
-- with lit windows, screens and humming lights, in three city levels: the street (ring 64 to 96), the rooftops (96 to
-- 128) and the skyline deck (128 to 160), under a circuit-board ceiling. The darkest biome so far by colour, never
-- black: the palette's wall (luminance 0.040) and the dig floor (0.018) are lifted by the preset's ambient, not by
-- their colours; every other part colour is 0.073 or more.
-- Shape language: open square frames and routed lines. Rings, gantries, shelves and an arch you can see through;
-- cables, pipes and glow traces that run straight and turn at right angles; nothing round, no grid over a surface.
-- Glow only on edges and in sparse lit points: at most a sixth of any object (the square fall and the light columns
-- are flows and exempt), and two parallel glow lines on one surface at least 16 studs ("two tiles") apart. Glow
-- ladder: the Reactor's core, then its rims, then the amber windows (at least 0.05 under the rims), then the rest.
-- Five places with empty ground between them: the Arrival (north), Server Row (east), Reactor Square (south), the
-- Drone Dock (west) and the Screen Gate (north-west). The machine city stands on the walls too: towers and low fronts,
-- lit inside the places, dark in the gaps, none behind the Reactor.
-- Heights ("floor", "height", band numbers) are studs above the BOTTOM of the band; rings are studs from the pit's
-- axis; angles as everywhere (0 = north, clockwise); "along" is studs clockwise along the ring from a piece's middle.
-- Changed against the bible: the three smaller landmarks stand on the rooftops (the skyline deck has 20 studs under
-- the ceiling); the Ring Reactor's top ring is turned 45 degrees and hangs behind the middle ring (a flat ring at the
-- top floor's eye line reads as a bar, CP2); its rings are mid blue-grey so their cyan rims glow; the backdrop is
-- lifted (the bible's top bands render black); eight alcoves are added on three walls; the fall of squares is on the
-- north wall's second side (30 degrees), clear of the rail. NOT COMPARED with the reference game's neon zone: frames 3
-- to 5 never arrived. Names stay placeholders. Neon part colours other than glowNeon are uncalibrated (spec v002 21.4).
-- ---------------------------------------------------------------------------------------------------------------------
Config.B04 = require(script.Parent.ConfigB04) -- its table lives in ConfigB04.luau (a ModuleScript holds at most 200,000 characters)

-- ---------------------------------------------------------------------------------------------------------------------
-- BIOME 5: SUDSY SPRINGS (BIOME_BIBLE.md; palette from BiomePalette[5]). A giant's bathhouse, mint-tiled and kept warm
-- by the lava below, the bright interlude between Glow Circuit's dark grid and Ember Core's dark rock. Three terraces
-- on the level lines: the pool deck (level III, rings 64 to 128), the bath shelf (+42.667, level II, 128 to 144) and
-- the tile gallery (+85.333, level I, 144 to 160); three walls with three looks: the soap steps (ring 128, giant soap
-- bars), the tile wall (ring 144, story groups and portholes) and the arcade (ring 160, arches with far halls painted
-- in their heads).
-- Shape language: balls and cylinders. The Overflowing Tub at 180 is a violet tub under a heap of white foam balls in
-- three sections, one per level, so wherever the client's dirt cuts it at a stop it reads as foam rising out of the
-- ground; nothing thinner than 6 studs stands free across a stop height, and every hung piece ends at +111 or higher.
-- Heroes either side of every stop frame: the Bottle Huddle and the Great Plug with its warm drain on the left, the
-- Big Tap and its three-step cascade on the right (at 206, left of a phone's luck card).
-- Values: the white foam is the lightest mass; walls bright mint; one accent family (the violet and its pale tints);
-- the drain's warm light and steam are the only warm note. Under the SudsySprings preset only the foam's tops, the
-- Neon skylights and the Neon bath bombs bloom.
-- Heights are studs above the BOTTOM of the band; rings are studs from the pit's axis; angles as everywhere (0 =
-- north, clockwise); "along" is studs clockwise. Built for the Shovel Drop's fall and stop poses (spec v002 sections 1,
-- 11 and 12). Changed against the bible: spec v002 section 24. Names stay placeholders. Neon part colours other than
-- glowNeon are uncalibrated (spec v002 22.6).
-- ---------------------------------------------------------------------------------------------------------------------
Config.B05 = require(script.Parent.ConfigB05) -- its table lives in ConfigB05.luau (a ModuleScript holds at most 200,000 characters)

-- ---------------------------------------------------------------------------------------------------------------------
-- BIOME 6: EMBER CORE (BIOME_BIBLE.md; palette from BiomePalette[6]). The foundry at the planet's core: a black wall over
-- a cinder floor, a ring of lava, a field of ember spires under a ceiling of glowing fissures.
-- Shape language: stepped squares and octagons, hard edges, chains. The Great Crucible at 180 in three sections, one per
-- level: an iron crucible hung from the ceiling (level I), its twin lavafalls to the lava ring (levels II and I) and the
-- Lavafall Dam on the black wall (level III). Heroes: the Ember Bridge (146 to 160) and the Obsidian Crown (218) either
-- side of the stop frames, the Spare Ladle and a cage lantern hung on level I's flanks.
-- Built for the Shovel Drop's final stops (level I +100 to +86.3, II +75.3 to +43.7, III +32.7 to +1) and its rules: the
-- cut rule, rule 1 (floor props flat or out of the window) and rule 2 (no proud horizontal edge 0.3 to 8 studs over a
-- stop); B6.cutRisks lists what breaks them. Heights are studs above the BOTTOM of the band; rings are studs from the
-- pit's axis; angles as everywhere (0 = north, clockwise). Spec: research/phase3/b06_ember_core_spec_v003.md (its
-- section 25 lists what changed against the bible). Names stay placeholders. The cream Neon is uncalibrated (spec 5.5).
-- ---------------------------------------------------------------------------------------------------------------------
Config.B06 = require(script.Parent.ConfigB06) -- its table lives in ConfigB06.luau (a ModuleScript holds at most 200,000 characters)

-- ---------------------------------------------------------------------------------------------------------------------
-- BIOME 7: UPSIDE OUTBACK (BIOME_BIBLE.md; palette from BiomePalette[7]). The far side of the world, upside down: sunny
-- bushland hangs from the ceiling, open sky below it, and the terraces are white clouds: the cloud deck (+0.4, level
-- III's floor) and the cloud bank (+42.667), whose untiled face on ring 112 is the cloud wall; above it the sky on ring
-- 160 up to the land. The Topsy Windmill at 180 in three sections, one per level: its root with the stock tank and a
-- lamp globe (level I), the platform on the I/II line and an 8-blade wheel (level II), a warm sun shaft from the cloud
-- deck up to the wheel (level III). Heroes: the Bottle Tree (226, all three levels, its own sun shaft), the Roof-Down
-- Homestead (152) and the ute (240) hung in level I, the Hanging Mesa (146) with its rim on the I/II line, the sun on
-- the sky (210). Built for the Shovel Drop's final stops and rules as biome 6, with the world session's ruling of
-- 2026-12-08 for the round wheel; B7.cutRisks lists what breaks them. Heights are studs above the BOTTOM of the band;
-- rings are studs from the pit's axis; angles as everywhere (0 = north, clockwise). Spec:
-- research/phase3/b07_upside_outback_spec_v002.md (its section 25 lists what changed against the bible). Names stay
-- placeholders. The warm Neon colours are uncalibrated (spec v002 5.6).
-- ---------------------------------------------------------------------------------------------------------------------
Config.B07 = require(script.Parent.ConfigB07) -- its table lives in ConfigB07.luau (a ModuleScript holds at most 200,000 characters)

-- ---------------------------------------------------------------------------------------------------------------------
-- BIOME 8: STAR SIDE (BIOME_BIBLE.md; palette from BiomePalette[8]). Open space under the far side's sky: one floor, the
-- Launch Rock (+0.4, the biggest asteroid's top), and space on ring 160 in three bands, one per level, with stars, a level
-- I nebula, a ringed planet, a level II nebula band, dust, a far asteroid belt and two comets; under the ceiling (deep
-- navy) Neon stars and six studded cloud banks with aqua edges. The Launch Rocket at 180 in three stages with its joints
-- on the level lines: the lower stage with flared fins (level III), the main stage with a round window (level II), the
-- capsule and the windowed nose to +118 (level I). Heroes: the Wheel Station (158) and the Asteroid Base (232) in level
-- II, the Dish Field (228) in level III, a satellite at level I (156), the planet (225). Asteroids float (Afloat), a
-- broken Ring Station necklace marks the II/III line. Built for the Shovel Drop's final stops and rules as biomes 6 and
-- 7, with the world session's rulings of 2026-12-08 (Afloat, the nose as Hung); B8.cutRisks lists what breaks them.
-- Heights are studs above the BOTTOM of the band; rings are studs from the pit's axis; angles as everywhere (0 = north,
-- clockwise). Spec: research/phase3/b08_star_side_spec_v002.md (its section 24 lists what changed against the bible).
-- Names stay placeholders. The aqua Neon is uncalibrated (spec v002 5.6).
-- ---------------------------------------------------------------------------------------------------------------------
Config.B08 = require(script.Parent.ConfigB08) -- its table lives in ConfigB08.luau (a ModuleScript holds at most 200,000 characters)

-- ---------------------------------------------------------------------------------------------------------------------
-- BIOME 9: CHEDDAR MOON (BIOME_BIBLE.md; palette from BiomePalette[9]). Inside a giant hole in a hollow moon made of
-- cheese: one floor, the hole floor (+0.4, cream), and the hole's cheese wall as the backdrop on ring 128 (yellow, a step
-- darker at level III), with the moon's broken side painted deep blue on it (stepped, wider going up) and one far cheese
-- moon. The crust overhead yellow with our tile, a stepped sky patch behind the lead, round holes, two sagging cheese
-- strings with moonglow lanterns. The Great Wedge at 180 (a cream WedgePart slope from +116 at 148 degrees down to 222):
-- the summit with a mouse house, a lantern and two lookout mice (level I), a row of three mouse houses on its slope
-- (level II), the Big Hole (level III), rind porches on the level lines. The Hole Hotel at 234 (three studded holey
-- blocks, the top one Round), the Big Stretch at 128 (flow). Every round is a stepped voxel round. Built for the Shovel
-- Drop's final stops and rules as biomes 6 to 8; B9.cutRisks lists what breaks them. Heights are studs above the BOTTOM
-- of the band; rings are studs from the pit's axis; angles as everywhere (0 = north, clockwise). Spec:
-- research/phase3/b09_cheddar_moon_spec_v002.md (its section 24 lists what changed against the bible). Names stay
-- placeholders. The warm window Neon is biome 7's measured colour; the marker's glow is uncalibrated.
-- ---------------------------------------------------------------------------------------------------------------------
Config.B09 = require(script.Parent.ConfigB09) -- its table lives in ConfigB09.luau (a ModuleScript holds at most 200,000 characters)
-- ---------------------------------------------------------------------------------------------------------------------
-- BIOME 10: VOID ISLES (BIOME_BIBLE.md; palette from BiomePalette[10]). The last biome: a deep violet void under the
-- cheese moon, with pale moonstone isles floating in it. One floor (+0.4) out to the sky on ring 160 (no wall at ring
-- 128, open void), the sky in four bands (the fourth, back4, under +20) with its paint: 2 x 2, 3 x 3 and cross stars,
-- stepped far isles, a nebula and a far tower. The moon's rind and two warm holes only right of the animal (sides 195 to
-- 255), star cubes hung from the ceiling and star tiles further out, two root chains. The Tumbledown Steps at 180, one
-- form per level: a built stair of solid treads round a pale newel with a hung warm lantern (level III), pale slabs with
-- amethyst prisms round a cool light pillar (level II), the Summit Isle, a seven-tier stepped mass from +103 to +116.5
-- 32 wide with a big warm moon lantern under its lip (level I; fix rounds 1 and 2, research/phase3/b10_fix1_changes_v001.md
-- and b10_fix2_changes_v001.md), and a warm lantern under the I/II landing. Heroes: the Moon Lighthouse at 151.5 (level
-- I's landmark, a white tower with red bands and a warm lamp room), Obelisk Row at 226, the Amethyst Heart at 154, the
-- Root Arch between 218 and 238; every third star cyan; three small isles, ten drifting cubes, star-dust falls. Light pillars are Beams (ruling 2). Built for the Shovel
-- Drop's final stops and rules as biomes 6 to 9, with the world session's rulings of 2026-12-11 (Afloat bodies follow
-- the cut rule only); B10.cutRisks lists what breaks them. Heights are studs above the BOTTOM of the band; rings are studs
-- from the pit's axis; angles as everywhere (0 = north, clockwise). Spec: research/phase3/b10_void_isles_spec_v002.md
-- (its section 27 maps the critique of v001 to its fixes). Names stay placeholders. The marker's glow renders #9C00F2
-- (measured).
-- ---------------------------------------------------------------------------------------------------------------------
Config.B10 = require(script.Parent.ConfigB10) -- its table lives in ConfigB10.luau (a ModuleScript holds at most 200,000 characters)

function Config.square(side: number?, overrides: { [string]: any }?): any
	local copy = Config.with(overrides or {})
	local length = side or copy.Square.side
	assert(length % copy.CELL == 0, "a square pit's side must be a whole number of dig cells")
	copy.PIT_SHAPE = "square"
	copy.PIT_SIDES = 4
	copy.PIT_RADIUS = length / 2
	return copy
end

-- A copy of the config with some values replaced (the size tests use this).
function Config.with(overrides: { [string]: any }): any
	local copy = table.clone(Config) :: any
	for key, value in overrides do
		copy[key] = value
	end
	return copy
end

-- Height of the top of biome band `index` relative to ORIGIN (1 = the first biome under the surface).
function Config.bandTop(cfg: any, index: number): number
	return -cfg.SURFACE_THICKNESS - (index - 1) * cfg.BIOME_HEIGHT
end

return Config
