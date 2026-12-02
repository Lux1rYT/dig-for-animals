-- research/phase3/impl/b04_config.luau, by impl-b04 (2026-12-01): the complete Config.B04 block for gen/WorldConfig.luau,
-- from research/phase3/b04_glow_circuit_spec_v002.md (its section 18, completed so that no stud or colour stays in
-- gen/Biome04.luau). Status: reviewed, not run (2026-12-01). Compiled with loadstring("local Config = {} " .. this text).
--
-- WHERE IT GOES: everything from the banner below to the closing brace of Config.B04, after the closing brace of
-- `Config.B03 = { ... }` (or of `Config.B02 = { ... }` while biome 3 is not in) and before `function Config.square`.
-- Find the anchors by their text, not by line numbers: two sessions edit WorldConfig.
--
-- OTHER WORLDCONFIG LINES THAT CHANGE WITH IT (exact old and new text; nothing in Config.Shared changes for biome 4):
--   1. Config.BuiltBiomes (today line 978), once biomes 3 and 4 are built; then Dev.run("shared") rebuilds the rail,
--      the ruler and the depth plates (the WorldChecks DepthPlate target becomes 8):
--      old: Config.BuiltBiomes = 2 -- how many biomes are built: the rail, the ruler, the markers and the checks reach this deep
--      new: Config.BuiltBiomes = 4 -- how many biomes are built: the rail, the ruler, the markers and the checks reach this deep
--      (if impl-b03's change to 3 is already in, the old text ends "= 3 -- ...").
--   2. The "THE REAL BUILD" header (today line 390):
--      old: -- Config.Shared (rail, ruler, landing, markers) and one table per biome (Config.B01, Config.B02).
--      new: -- Config.Shared (rail, ruler, landing, markers) and one table per biome (Config.B01, Config.B02, Config.B03, Config.B04).
--      (if impl-b03's change is in, the old text ends "Config.B02, Config.B03).").
--
-- THE WALL FALLBACK (Max, 2026-12-01). Built with the bible's wall #22366A (BiomePalette[4].cliff). If it renders too
-- dark under the maximum ambient (spec 21.5), set `wallFallback = true` below. That one change recolours the cliffs
-- #30487E and every facade part #4060A0 (the tower and low fronts, the deck fronts, the tower tops and the kit's RoofBox
-- and RoofPad plinth): 0.087 lighter in Oklab L than the fallback wall (today's facade would sit 0.028 from it). Then
-- lower the GlowCircuit preset's Ambient in steps of 10 until the wall renders 0.28 to 0.32 (b04_ambience.luau). The
-- palette is not touched: BiomePalette is generated, so the bible would get the new wall later.
--
-- KEYS ADDED OR CHANGED AGAINST THE SPEC'S SECTION 18 (the spec's numbers are kept):
--   wallFallback, fallback (the wall switch); wallMargin (fits()' 0.5); colors.hot (a particle colour only);
--   every emitter spec: sizeSpread -> sizeJitter (BiomeBuild's key: a share of the size, here the spec's spread over the
--   start size), and colors = { key, key } (the particle colours by key); lead.top.turn, lead.statusRows,
--   lead.boardRuns, lead.postYaw; signal.edge (a Vector3 now), signal.blinkColor; signal.dishAt dropped (the dish sits on
--   the mast's top, band 108, as the spec says); gate.edge (a Vector3 now), gate.blinkColor, gate.blinkLife;
--   columns.angle; squareFall.slotAt, .litSquare, .trough.floor; strip.lipPad is also the pad the strips' fits() uses;
--   facade.edge (a Vector3 now), facade.headroom, facade.topCap, facade.topLit; boards' 5th and 6th values (where the
--   chip sits, clear of the L, the pads and the bundles' clamps); bundle.tips; bundle.kinds.B.loop's 5th and 6th values
--   (where the loop hangs: in front of the two cables, which it would cross at along 0); blinks' 4th values (colours).
-- NUMBERS MOVED AGAINST THE SPEC (reasons beside them below; found with an offline port of WorldChecks.propOverlaps and
-- of the strips' routes): groups.Corner's LightPost (out -2 -> -5) and BatteryCube (along 12 -> 13), groups.Dish's
-- PipeRun (along 9 -> 12), the ring-128 front at 205.2 -> 207.8.
-- KEYS OF THE FRAMEWORK THIS RELIES ON (impl-b01's BiomeBuild, in gen/BiomeBuild.luau since 18:33): `sizeJitter` in the
-- emitter specs; the trim list in the 1-stud form (its lowest stripe built as exact pieces and the plates' corners
-- closed by BiomeBuild, nothing to set here). `capTopTile` is not used: the cap tops stay plain.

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
Config.B04 = {
	index = 4,
	key = "GlowCircuit",
	name = "Glow Circuit",
	folder = "B04_GlowCircuit",
	seed = 404, -- only the lit windows of the towers and the low fronts use it
	strongTile = true, -- the strong tile, for a dark wall (BiomePalette[4].tile = "strong")
	ceilingTile = true, -- the slab's underside gets our tile (CP2 review: a near-black ceiling read as a void)
	heroesOnly = false, -- true builds the shell, the landing and the four landmarks only (BandTests on the greybox before dressing)
	-- The wall: false keeps the bible's #22366A (the palette's cliff). true is Max's fallback (2026-12-01) for a wall that
	-- renders too dark under the maximum ambient: the cliffs and every facade part take these two colours (one switch).
	wallFallback = false,
	fallback = { cliff = Color3.fromRGB(48, 72, 126), facade = Color3.fromRGB(64, 96, 160) }, -- #30487E (luminance 0.068) and #4060A0
	terraces = {
		{ floor = 4, inner = 64, outer = 96 }, -- the street: the Ring Reactor, vending cubes, cable pylons, animal spots (level with the bottom floor)
		{ floor = 52, inner = 96, outer = 128 }, -- the rooftops: three landmarks, vents, screens, parked drones
		{ floor = 100, inner = 128, outer = 160 }, -- the skyline deck: tower tops, antennas, a group per place (20 studs under the ceiling)
	},
	-- the far wall, top first: { height, colour, tile }. Dark navy to a lighter horizon (the bible's bands, lifted); the
	-- far towers are at most 12 tall, so they stand on the horizon band only
	backdrop = { ring = 160, bands = { { 4, "sky1" }, { 4, "sky2" }, { 12, "sky3", tile = true } } },
	trim = { { 2, "trimDark" }, { 4, "trimMid", tile = true }, { 1, "trimDark" }, { 1, "traceNeon", neon = true } }, -- a thin, dim glow line on the ceiling's edge (CP2: the 2-stud stripe was the brightest shape)
	nameSides = { 6, 12, 18 },
	colors = {
		ceiling = Color3.fromRGB(46, 78, 126), -- luminance 0.075; its tiled dark squares 0.041
		trimDark = Color3.fromRGB(52, 76, 122), -- 0.073
		trimMid = Color3.fromRGB(70, 98, 150), -- not the light cap: a 4-stud light ring would run round the top of every view
		plate = Color3.fromRGB(156, 182, 222), -- a light plate with dark letters (contrast 7.5:1; a dark plate rendered black in Crystal Falls)
		plateText = Color3.fromRGB(22, 34, 70),
		sky1 = Color3.fromRGB(52, 76, 124), -- the backdrop, top first: luminance 0.074, 0.100, 0.159 (the bible's #0A1022 to #2A4C9A, lifted)
		sky2 = Color3.fromRGB(60, 88, 146),
		sky3 = Color3.fromRGB(74, 110, 180), -- its tiled dark squares 0.084
		farTower = Color3.fromRGB(52, 76, 124), -- far city outlines: 0.124 darker in Oklab L than sky3, the only band they stand on
		board = Color3.fromRGB(44, 104, 128), -- circuit boards under the ceiling: teal, a step lighter than the slab
		chip = Color3.fromRGB(66, 76, 106),
		metalDark = Color3.fromRGB(62, 78, 112),
		metal = Color3.fromRGB(96, 116, 152),
		metalLight = Color3.fromRGB(150, 168, 198),
		reactor = Color3.fromRGB(124, 142, 178), -- the Ring Reactor's rings: mid blue-grey, so the 1-stud cyan rims glow against them (models 0.17 under the rims)
		facade = Color3.fromRGB(52, 80, 136), -- tower and low fronts on the walls, a step lighter than the wall (wallFallback replaces it)
		cableA = Color3.fromRGB(66, 78, 110),
		cableB = Color3.fromRGB(96, 108, 138),
		cableC = Color3.fromRGB(56, 108, 124),
		screenOff = Color3.fromRGB(48, 84, 104), -- a screen that is off: dark teal glass, not black
		screenDim = Color3.fromRGB(72, 122, 142), -- a dim pixel
		fallTrail = Color3.fromRGB(60, 104, 126), -- the dim square above a fall drop: between the strip and the lowest band
		glass = Color3.fromRGB(56, 76, 118), -- an unlit window
		drone = Color3.fromRGB(150, 170, 204),
		dish = Color3.fromRGB(168, 182, 206), -- the lightest plain colour on a landmark, still under the rims
		crateA = Color3.fromRGB(128, 102, 80),
		crateB = Color3.fromRGB(96, 112, 134),
		vend = Color3.fromRGB(84, 110, 160),
		pipe = Color3.fromRGB(84, 98, 128),
		recess = Color3.fromRGB(60, 74, 122), -- alcove backs: indigo, not black (0.031 rendered as a hole in Crystal Falls)
		foam = Color3.fromRGB(150, 190, 210), -- the pale squares where the square fall lands, under the rims
		-- Neon part colours. Neon roughly doubles a part colour and clips at 255 (research/render_check_v001.md). Only
		-- glowNeon (the palette's) is measured; each one below needs a row in the Neon chart under this biome's preset.
		coreNeon = Color3.fromRGB(96, 123, 128), -- #BFF6FF x 0.5: the Reactor's core, the brightest glow in the biome (predicted #81DDEE)
		traceNeon = Color3.fromRGB(18, 101, 112), -- glow x 0.44: traces, strips, pips, the trim line (predicted #0092B8)
		windowNeon = Color3.fromRGB(120, 101, 8), -- dim amber: windows, lamps, beacons, the Gate's chevron (predicted #D39200, 0.07 under the rims, hue 77)
		fallA = Color3.fromRGB(20, 110, 122), -- glow x 0.48, 0.45, 0.42: the square fall's three bands, none clipped
		fallB = Color3.fromRGB(18, 103, 115),
		fallC = Color3.fromRGB(17, 97, 107),
		hot = Color3.fromRGB(255, 255, 255), -- a particle colour only (rising squares fade to white-hot), never a part
	},
	wallMargin = 0.5, -- a wall piece stays this far inside its side of the 24-gon, so a cornice one stud wider ends at the corner at most
	-- The prop kit (ReplicatedStorage.WorldKit.GlowCircuit). The front is -Z (yaw 180 faces the pit). Bodies on the
	-- 2-stud grid; poles and masts 2 wide (a 1-stud pole was 3 px on a phone); trims, pips and glass 0.4 to 1 thick.
	-- Turned parts (dish slabs, drone arms) are placed by eye.
	kit = {
		LightPost = { -- a street lamp: an amber light under a head that reaches forward
			{ "Base", 3, 1, 3, 0, 0, 0, "metalDark" }, { "Pole", 2, 10, 2, 0, 1, 0, "metal" }, { "Arm", 2, 1, 4, 0, 10, -2, "metal" },
			{ "Head", 3, 1, 3, 0, 10, -4.5, "metalDark" }, { "Lamp", 2, 0.4, 2, 0, 9.6, -4.5, "windowNeon", { neon = true } },
		},
		CablePylon = { -- a pylon with three insulators on a cross arm and a small light on top
			{ "Foot", 4, 1, 4, 0, 0, 0, "metalDark" }, { "Mast", 2, 15, 2, 0, 1, 0, "metal" }, { "Arm", 12, 1, 2, 0, 14, -1.5, "metalDark" },
			{ "Insulator", 2, 2, 2, -4, 12, -1.5, "cableB" }, { "Insulator", 2, 2, 2, 0, 12, -1.5, "cableB" }, { "Insulator", 2, 2, 2, 4, 12, -1.5, "cableB" },
			{ "Pip", 2, 1, 2, 0, 16, 0, "traceNeon", { neon = true } },
		},
		VentBlock = { -- a rooftop vent: a box, a fan housing and a cross fan, a grille at the front
			{ "Box", 6, 4, 6, 0, 0, 0, "metal" }, { "Housing", 5, 1, 5, 0, 4, 0, "metalDark" },
			{ "Fan", 4, 0.4, 1, 0, 5, 0, "metalLight" }, { "Fan", 1, 0.4, 4, 0, 5, 0, "metalLight" }, { "Grille", 4, 2, 0.4, 0, 1, -3.2, "glass" },
		},
		ScreenSign = { -- a screen with stepped corners (two crossed slabs) on two posts, two lit pixels
			{ "Post", 2, 6, 2, -3, 0, 0, "metalDark" }, { "Post", 2, 6, 2, 3, 0, 0, "metalDark" },
			{ "Frame", 8, 4, 1, 0, 7, 0, "metalDark" }, { "Frame", 6, 6, 1, 0, 6, 0, "metalDark" }, { "Screen", 6, 4, 0.4, 0, 7, -0.7, "screenOff" },
			{ "Pixel", 2, 2, 0.2, -1.5, 8, -1, "traceNeon", { neon = true } }, { "Pixel", 1, 1, 0.2, 1.5, 9, -1, "windowNeon", { neon = true } },
		},
		BatteryCube = { -- a big toy battery with a charge meter: two of three bars lit
			{ "Body", 4, 6, 4, 0, 0, 0, "crateB" }, { "Terminal", 2, 1, 2, 0, 6, 0, "metalLight" },
			{ "Bar", 2.4, 0.8, 0.4, 0, 1.2, -2.2, "traceNeon", { neon = true } }, { "Bar", 2.4, 0.8, 0.4, 0, 2.4, -2.2, "traceNeon", { neon = true } },
			{ "Bar", 2.4, 0.8, 0.4, 0, 3.6, -2.2, "glass" },
		},
		Antenna = { -- a mast with three cross bars and an amber beacon
			{ "Foot", 3, 1, 3, 0, 0, 0, "metalDark" }, { "Mast", 2, 12, 2, 0, 1, 0, "metalLight" },
			{ "Bar", 4, 1, 1, 0, 6, 0, "metal" }, { "Bar", 3, 1, 1, 0, 9, 0, "metal" }, { "Bar", 1, 1, 3, 0, 11, 0, "metal" },
			{ "Beacon", 2, 2, 2, 0, 13, 0, "windowNeon", { neon = true } },
		},
		PipeRun = { -- a pipe routed at right angles: up out of the ground, forward, sideways; elbows, never bends
			{ "Riser", 2, 6, 2, -4, 0, 3, "pipe" }, { "Elbow", 3, 3, 3, -4, 5, 3, "metalDark" }, { "Run", 2, 2, 8, -4, 5.5, -1.5, "pipe" },
			{ "Elbow", 3, 3, 3, -4, 5, -6, "metalDark" }, { "Cross", 8, 2, 2, 0.5, 5.5, -6, "pipe" }, { "Cap", 3, 3, 3, 5.5, 5, -6, "metalDark" },
			{ "Valve", 2, 1, 2, 0.5, 7.5, -6, "metalLight" },
		},
		HoverPad = { -- a landing pad: a dark slab, a pale square ring and four lit corner pips (only inside PadDrone and RoofPad)
			{ "Pad", 10, 1, 10, 0, 0, 0, "metalDark" },
			{ "Ring", 8, 0.4, 1, 0, 1, -3.5, "metalLight" }, { "Ring", 8, 0.4, 1, 0, 1, 3.5, "metalLight" }, { "Ring", 1, 0.4, 6, -3.5, 1, 0, "metalLight" }, { "Ring", 1, 0.4, 6, 3.5, 1, 0, "metalLight" },
			{ "Pip", 1, 0.4, 1, -4.5, 1, -4.5, "traceNeon", { neon = true } }, { "Pip", 1, 0.4, 1, 4.5, 1, -4.5, "traceNeon", { neon = true } },
			{ "Pip", 1, 0.4, 1, -4.5, 1, 4.5, "traceNeon", { neon = true } }, { "Pip", 1, 0.4, 1, 4.5, 1, 4.5, "traceNeon", { neon = true } },
		},
		CrateStack = { -- three toy crates with straps
			{ "Crate", 4, 4, 4, -2.2, 0, 0, "crateA" }, { "Crate", 4, 4, 4, 2.2, 0, 0.4, "crateB" }, { "Crate", 4, 4, 4, -0.6, 4, 0.2, "crateA" },
			{ "Strap", 4.2, 0.6, 4.2, -2.2, 1.6, 0, "metalDark" }, { "Strap", 4.2, 0.6, 4.2, -0.6, 5.6, 0.2, "metalDark" },
		},
		SatelliteDish = { -- a small dish of stepped slabs turned 40 degrees to the front, a horn and a lit tip
			{ "Base", 4, 2, 4, 0, 0, 0, "metalDark" }, { "Neck", 2, 4, 2, 0, 2, 0, "metal" },
			{ "Dish", 8, 1, 8, 0, 5.4, 0.6, "dish", { rot = { -40, 0, 0 } } }, { "Dish", 6, 1, 6, 0, 6.1, 0.1, "dish", { rot = { -40, 0, 0 } } },
			{ "Dish", 3, 1, 3, 0, 6.8, -0.4, "dish", { rot = { -40, 0, 0 } } }, { "Horn", 1, 3, 1, 0, 7.2, -1, "metalLight", { rot = { -40, 0, 0 } } },
			{ "Tip", 1, 1, 1, 0, 9.4, -2.6, "windowNeon", { neon = true } },
		},
		VendingCube = { -- a vending cube: a dark window, an amber sign, two lit buttons
			{ "Body", 4, 6, 3, 0, 0, 0, "vend" }, { "Glass", 2.4, 3, 0.4, -0.4, 2, -1.6, "glass" }, { "Slot", 2.4, 0.6, 0.4, -0.4, 0.8, -1.6, "metalDark" },
			{ "Sign", 2.4, 0.8, 0.4, -0.4, 5.2, -1.6, "windowNeon", { neon = true } },
			{ "Button", 0.6, 0.6, 0.4, 1.4, 3.4, -1.6, "traceNeon", { neon = true } }, { "Button", 0.6, 0.6, 0.4, 1.4, 2.6, -1.6, "traceNeon", { neon = true } },
		},
		Drone = { -- a toy drone: a body and four rotor slabs on crossed arms, skids, a lit eye at the front
			{ "Skid", 1, 1, 4, -1.6, 0, 0, "metalDark" }, { "Skid", 1, 1, 4, 1.6, 0, 0, "metalDark" }, { "Body", 4, 2, 4, 0, 1, 0, "drone" },
			{ "Arm", 8, 1, 1, 0, 2, 0, "metal", { rot = { 0, 45, 0 } } }, { "Arm", 8, 1, 1, 0, 2, 0, "metal", { rot = { 0, -45, 0 } } },
			{ "Rotor", 3, 0.4, 3, -2.8, 3, -2.8, "metalDark" }, { "Rotor", 3, 0.4, 3, 2.8, 3, -2.8, "metalDark" },
			{ "Rotor", 3, 0.4, 3, -2.8, 3, 2.8, "metalDark" }, { "Rotor", 3, 0.4, 3, 2.8, 3, 2.8, "metalDark" },
			{ "Eye", 2, 0.8, 0.4, 0, 1.6, -2.2, "traceNeon", { neon = true } },
		},
		PadDrone = { -- a hover pad with a drone parked on it (one model, so the drone stands on the pad)
			{ "Pad", 10, 1, 10, 0, 0, 0, "metalDark" },
			{ "Ring", 8, 0.4, 1, 0, 1, -3.5, "metalLight" }, { "Ring", 8, 0.4, 1, 0, 1, 3.5, "metalLight" }, { "Ring", 1, 0.4, 6, -3.5, 1, 0, "metalLight" }, { "Ring", 1, 0.4, 6, 3.5, 1, 0, "metalLight" },
			{ "Pip", 1, 0.4, 1, -4.5, 1, -4.5, "traceNeon", { neon = true } }, { "Pip", 1, 0.4, 1, 4.5, 1, -4.5, "traceNeon", { neon = true } },
			{ "Pip", 1, 0.4, 1, -4.5, 1, 4.5, "traceNeon", { neon = true } }, { "Pip", 1, 0.4, 1, 4.5, 1, 4.5, "traceNeon", { neon = true } },
			{ "Skid", 1, 1, 4, -1.6, 1, 0, "metalDark" }, { "Skid", 1, 1, 4, 1.6, 1, 0, "metalDark" }, { "Body", 4, 2, 4, 0, 2, 0, "drone" },
			{ "Arm", 8, 1, 1, 0, 3, 0, "metal", { rot = { 0, 45, 0 } } }, { "Arm", 8, 1, 1, 0, 3, 0, "metal", { rot = { 0, -45, 0 } } },
			{ "Rotor", 3, 0.4, 3, -2.8, 4, -2.8, "metalDark" }, { "Rotor", 3, 0.4, 3, 2.8, 4, -2.8, "metalDark" },
			{ "Rotor", 3, 0.4, 3, -2.8, 4, 2.8, "metalDark" }, { "Rotor", 3, 0.4, 3, 2.8, 4, 2.8, "metalDark" },
			{ "Eye", 2, 0.8, 0.4, 0, 2.6, -2.2, "traceNeon", { neon = true } },
		},
		RoofBox = { -- a small block for the skyline deck: a lit window, a mast and a beacon
			{ "Box", 8, 6, 6, 0, 0, 0, "facade" }, { "Cap", 6, 1, 4, 0, 6, 0, "metalDark" }, { "Window", 2, 2, 0.4, -2, 2, -3.2, "windowNeon", { neon = true } },
			{ "Mast", 2, 6, 2, 2, 7, 1, "metalLight" }, { "Beacon", 2, 2, 2, 2, 13, 1, "windowNeon", { neon = true } },
		},
	},
	-- Kit models made from another model's rows, raised on a block (Biome04's liftedKit): { source model, lift, block row }.
	-- The middle floor's edge hides the rooftops up to 2.3 to 4 studs above them, so rooftop props stand on plinths.
	kitLift = {
		RoofPad = { "PadDrone", 6, { "Plinth", 10, 6, 10, 0, 0, 0, "facade" } }, -- a parked drone the middle floor sees (body at band 60 to 62)
		VentTall = { "VentBlock", 4, { "Base", 6, 4, 6, 0, 0, 0, "metalDark" } },
	},
	-- The lead landmark: the Ring Reactor, three square rings stacked one above another round a short core block, from
	-- the street to the ceiling; you can see through all three. R1 holds the core; R2 is the widest, its middle at the
	-- middle floor's eye; R3 is turned 45 degrees and hangs from a socket in a circuit board on the ceiling by its top
	-- corner and from two cables at its side corners, in a plane behind R2, its bottom corner showing inside R2. No
	-- horizontal edge sits near the top floor's eye line (CP2 lesson 2). The rings are mid blue-grey and their rims glow.
	lead = {
		angle = 180, ring = 80, -- R1 and R2's plane, their middle
		depth = 6, -- every ring's thickness towards the pit
		plinth = { Vector3.new(36, 4, 20), Vector3.new(28, 4, 14) }, -- two steps on the street, bottom first (along, up, across)
		fins = { -15, -12, 12, 15 }, fin = Vector3.new(1, 3, 1), -- cooling fins on the low step's pit face: detail at eye height (close view)
		ports = { -8, 8 }, port = Vector3.new(2, 2, 0.4), -- amber sockets on the high step's pit face
		rings = { -- { outer size, bar width, height of its bottom above the street }
			{ 32, 6, 8 }, -- R1: band 12 to 44
			{ 40, 6, 48 }, -- R2: band 52 to 92
		},
		clamp = { 6, 8 }, -- cube clamps on R1's and R2's outer corners (the joints overlap: no notches)
		clampRows = { { -1, 1 }, { -1 } }, -- which corners get one: R1 bottom and top, R2 bottom only (its top clamps merged with R3's side clamps)
		statusRows = { 1, -1 }, -- the clamp row with an amber status light: R1's top clamps, R2's bottom clamps
		status = Vector3.new(2, 2, 0.4),
		core = Vector3.new(12, 12, 12), coreCap = Vector3.new(8, 4, 8), slot = Vector3.new(8, 3, 0.4), slotAt = 4.5, -- the slot is a sixth of the core's face, band 22.5 to 25.5
		conduits = { { 0, 4 }, { -8, 2 }, { 8, 2 } }, -- { studs along, side }: pipes from R1's top to R2's bottom
		top = { outer = 26, bar = 6, ring = 88, drop = 4, turn = 45 }, -- R3: a diamond (hung by its top and side corners: keep the turn at 45), its plane 8 behind, its top corner this far under the ceiling
		cornerClamp = 6, -- turned cubes on R3's corners
		socket = Vector3.new(6, 4, 6), -- the ceiling socket R3's top corner hangs in
		cable = 2, cableClamp = Vector3.new(4, 2, 4), -- the two cables from R3's side corners to the ceiling
		board = Vector3.new(44, 1, 24), boardTrace = 1, boardTraceThick = 0.4, boardPad = Vector3.new(2, 0.4, 2), -- the board R3 plugs into
		boardRuns = { 17, 8 }, -- a cross of traces from the socket's sides: two runs this long along the ring, two across, a pad under each end
		rim = { width = 1, thick = 0.4 }, -- the lit inner edge of every ring: 12 to 14 percent of a ring's face
		posts = { -24, 24 }, postOut = 70, postYaw = 180, -- two light posts flanking the plinth, facing the pit
		risePlate = Vector3.new(8, 0.4, 2), -- unseen, in front of the core at the cap's height: the squares rise in front of the rings, not inside their bars
		rise = { rate = 5, lifetime = { 5.5, 8 }, speed = { 6, 9 }, size = { 1.6, 0.8 }, sizeJitter = 0.25, transparency = { 0, 0.4 }, fade = 0.1, spread = 8, spin = 15, turn = { -10, 10 }, emission = 1, colors = { "glow", "hot" } }, -- at most 72 studs: band 106
		sparks = { rate = 2, lifetime = { 0.8, 1.4 }, speed = { 3, 6 }, size = { 1, 0.4 }, sizeJitter = 0.2, transparency = { 0, 0.3 }, fade = 0.1, spread = 70, accel = Vector3.new(0, -10, 0), spin = 90, emission = 1, colors = { "glow", "pop" } },
		light = { core = { range = 40, brightness = 1.2, out = 8 }, top = { range = 36, brightness = 1, out = 3 } },
	},
	signal = { -- Signal Stack: server cubes stacked off-centre, an open rack between two of them, a dish on a mast
		angle = 84, ring = 112, -- on the rooftops
		base = Vector3.new(20, 8, 16), doors = { -5, 5 }, door = Vector3.new(4, 6, 0.4),
		cubes = { { Vector3.new(16, 12, 14), 2, 8, "metal" }, { Vector3.new(14, 12, 12), -3, 26, "metalDark" }, { Vector3.new(10, 10, 10), 1, 38, "metal" } }, -- { size, studs along, bottom above the rooftop, colour }
		rack = { posts = { -5, 3 }, inset = 5, post = Vector3.new(2, 5, 2), plate = Vector3.new(10, 1, 12), plateAlong = -1 }, -- open posts where cubes 1 and 2 overlap (along -6 to 4): each carries cube 2
		cell = 4, window = Vector3.new(2, 2, 0.4), -- one window per 4-stud square of a cube's pit face
		lit = { { 1, 1, 2 }, { 1, 4, 1 }, { 1, 3, 3 }, { 2, 2, 1 }, { 2, 3, 3 }, { 3, 1, 2 } }, -- { cube, column, row from the top }, counted from the top left as seen from the pit
		blink = { { 1, 2, 1, 0.6 }, { 2, 1, 2, 0.9 }, { 3, 2, 1, 1.3 } }, blinkSize = 2.2, blinkColor = "pop", -- unlit windows that light up now and then: { cube, column, row, per second }
		edges = { { 1, -1 }, { 2, 1 } }, edge = Vector3.new(1, 0, 0.4), -- a glow line up one pit-facing corner: { cube, side }; its width and thickness (as tall as the cube)
		mast = Vector3.new(2, 8, 2), -- on the top cube; the dish sits on its top (band 108)
		dish = { Vector3.new(12, 1, 12), Vector3.new(9, 1, 9), Vector3.new(5, 1, 5) }, dishTilt = 40, -- stepped slabs turned towards the pit (no flat mass at the eye line)
		horn = Vector3.new(1, 4, 1), tip = 1,
		light = { range = 34, brightness = 0.9, at = 30, out = 10, color = Color3.fromRGB(255, 176, 96) },
	},
	dock = { -- Drone Dock: an open tower of four posts with landing shelves on alternating sides, drones parked and leaving
		angle = 252, ring = 110,
		frame = 12, post = 2, height = 56, -- four corner posts this far apart (outside to outside), this tall
		floors = { 14, 28, 42, 56 }, floor = 1, -- open floors: their tops above the rooftop
		shelves = { { 12, 0 }, { 26, 90 }, { 40, 0 }, { 54, 270 } }, -- { top above the rooftop, side: 0 towards the pit, 90 clockwise, 270 counter-clockwise }
		shelf = Vector3.new(10, 1, 10), bracket = Vector3.new(2, 3, 2),
		edgeLight = Vector3.new(10, 0.6, 0.6), -- a glow line on each shelf's outer edge
		mast = Vector3.new(2, 6, 2), beacon = 2,
		drones = { { 1, 0, 20 }, { 3, 3, 300 } }, -- { shelf, studs above it, yaw }: one parked, one lifting off (the lifting one gets the wash)
		light = { range = 36, brightness = 0.9, at = 34, out = 9 },
	},
	gate = { -- Screen Gate: an arch on the rooftops; its lintel is a screen of big squares showing a chevron that points down
		angle = 310, ring = 112,
		pylon = Vector3.new(8, 52, 8), pylonSide = 20, foot = Vector3.new(10, 2, 10),
		lintel = Vector3.new(48, 16, 8), lintelAt = 28, -- underside above the rooftop: band 80 to 96, out of the top floor's sight (at 88 to 104 it read as a bar on the horizon)
		cap = Vector3.new(6, 8, 6), antenna = Vector3.new(2, 4, 2), -- on each pylon: two capped towers with sky between them, seen from the top floor
		screen = Vector3.new(40, 12, 0.4), cell = 4, pixel = Vector3.new(3.6, 3.6, 0.4),
		picture = { { 1, 1 }, { 2, 1 }, { 9, 1 }, { 10, 1 }, { 3, 2 }, { 4, 2 }, { 7, 2 }, { 8, 2 }, { 5, 3 }, { 6, 3 } }, -- lit cells { column, row from the top }
		trail = { { 3, 1 }, { 8, 1 }, { 5, 2 }, { 6, 2 } }, -- dim cells above the chevron's arms: a frozen slide
		blink = { { 5, 3, 0.5 }, { 6, 3, 0.8 } }, blinkSize = 3.8, blinkColor = "pop", blinkLife = { 0.4, 0.6 }, -- { column, row, per second }
		edge = Vector3.new(1, 0, 0.4), edgeTo = 28, -- a glow line up each pylon's inner pit-facing corner, from the rooftop to the lintel
		light = { range = 34, brightness = 0.8, at = 30, out = 6 },
	},
	-- Flow features: two light columns either side of the elevator rail, the square fall, four light strips.
	columns = { -- see-through glowing columns from the street to the ceiling, framing the landing (outside the dig cylinder)
		angle = 0, along = 16, ring = 67, -- clear of the name signs (to along 14.8), the depth plates (to 11.2) and the deck (to 15)
		beam = 2, transparency = 0.75, base = Vector3.new(4, 4, 4), cap = Vector3.new(2, 2, 2), collar = Vector3.new(3, 1, 3), collars = { 36, 68 }, -- collars centred at these heights
		rise = { rate = 3, lifetime = { 11, 13.5 }, speed = { 6, 8 }, size = { 1.4, 0.7 }, sizeJitter = 0.18, transparency = { 0.1, 0.5 }, fade = 0.1, spread = 4, spin = 10, turn = { -8, 8 }, emission = 1, colors = { "glow", "glow" } }, -- at most 108 studs: under the ceiling
	},
	-- The square fall: glowing squares pour from a machine on the skyline deck down the north wall's second side (30
	-- degrees: at 0 the rail's rack would cover it, at 15 the right light column would), along a trough across the
	-- rooftops and down into a collector on the street, never to the dig floor. A source lip, three bands below
	-- clipping, foam and a basin (CP2 lesson 11). A flow: exempt from the sixth (30 percent lit).
	squareFall = {
		angle = 30,
		spout = Vector3.new(12, 8, 8), hood = Vector3.new(14, 2, 10), slot = Vector3.new(8, 1, 0.6), slotAt = 0.5, -- the spout stands on the deck behind its lip; the slot's foot above the deck
		strip = { width = 10, thickness = 1, proud = 0.4 }, -- a dark screen strip this far in front of each cap's lip
		cell = 2, columns = 4, drop = Vector3.new(2, 6, 0.6), trailSquare = Vector3.new(2, 2, 0.6), -- a drop is three squares tall (one part), a dim square above it
		upper = { { 3, 12, 19 }, { 7, 15, 22 }, { 2, 10, 17 }, { 5, 14, 21 } }, -- per column (along -3, -1, 1, 3): the first row of each drop, from the top
		lower = { { 6, 13, 21 }, { 2, 10, 18 }, { 5, 14, 20 }, { 3, 9, 17 } },
		bands = { "fallA", "fallB", "fallC" }, -- by a drop's middle row: rows 1 to 8, 9 to 16, 17 to 24
		trough = { width = 8, rail = 1, floor = 0.4, squares = { 6, 14, 22 } }, -- lit squares this far from the ring-128 wall
		litSquare = Vector3.new(2, 0.4, 2), -- the lit squares in the trough and on the basin's inner plate
		basin = Vector3.new(14, 2, 10), inner = Vector3.new(10, 0.4, 6), basinSquares = { { -4, -2 }, { 0, 2 }, { 4, -1 }, { -2, 3 }, { 3, 3 } }, -- { along, towards the pit }
		foam = Vector3.new(2, 1, 2), foams = { -5, -2, 2, 5 }, -- along the strip's foot
		dropInset = 2, dropPlate = 0.4, sheet = 1, -- the unseen plates the drops start from (as Biome02's drops())
		drops = { rate = 7, lifetime = { 3.8, 3.8 }, speed = { 11, 14 }, size = { 2.2, 1.6 }, sizeJitter = 0.14, transparency = { 0, 0.3 }, fade = 0.05, spread = 3, spin = 0, turn = { -6, 6 }, emission = 1, colors = { "fallA", "fallC" } }, -- lifetime: the strip's height over the mean speed
		splash = { rate = 9, lifetime = { 0.6, 1.2 }, speed = { 4, 9 }, size = { 1.4, 0.5 }, sizeJitter = 0.21, transparency = { 0, 0.4 }, fade = 0.1, spread = 40, accel = Vector3.new(0, -30, 0), spin = 60, emission = 1, colors = { "foam", "glow" } },
	},
	-- Four light strips from the ceiling to the street: glowing traces that follow the stepped walls and turn at right
	-- angles, each on its own route (so every direction looks different), each ending at an animal spot on the street.
	-- The upright runs lie on the cliff faces and step out round each cap's lip.
	strips = {
		{ angle = 48, deck = 0, roof = 0, street = -8 }, -- jogs along the ring (studs) halfway across that level
		{ angle = 135, deck = 0, roof = 0, street = 0 },
		{ angle = 210, deck = -12, roof = 12, street = 0 },
		{ angle = 280, deck = 0, roof = 0, street = 0, tee = 12 }, -- one line down both walls; on the street it ends in a T (a bar 12 along the ring), the spot in front of its middle
	},
	strip = { width = 2, proud = 0.4, pad = Vector3.new(4, 0.6, 4), lipPad = Vector3.new(4, 4, 0.6), endRing = 74 },
	-- Towers of the machine city: one front on the street's wall (ring 96), one on the rooftops' wall (ring 128) and a
	-- top on the skyline deck, at the same angle, so each reads as one building stepping back through three levels.
	towers = { -- { angle, width, street front height, rooftop front height, top size, antenna height (0: none), lit edge (-1 left, 1 right) }
		{ 62, 16, 44, 36, Vector3.new(12, 10, 12), 7, -1 },
		{ 104, 12, 36, 44, Vector3.new(10, 12, 10), 0, 1 },
		{ 238, 14, 40, 40, Vector3.new(12, 8, 12), 6, -1 },
		{ 267, 12, 44, 32, Vector3.new(8, 12, 10), 5, 1 },
		{ 343, 12, 40, 40, Vector3.new(10, 8, 10), 6, -1 },
	},
	-- A front: a slab `proud` thick with our strong tile and a cornice; windows on `cell` squares in rows every `rowEvery`
	-- from `firstRow` (a row only while the window stays `headroom` under the top), about `litShare` of a tower's lit,
	-- never two side by side; one lit `edge` line. A tower's top stands `topBack` behind the deck's edge with a cap
	-- `topCap.inset` smaller, `topLit` lit windows (one on a top only two cells wide), an antenna and a beacon.
	facade = { proud = 2, cornice = Vector3.new(1, 1, 2.6), edge = Vector3.new(1, 0, 0.4), cell = 4, rowEvery = 8, firstRow = 6, headroom = 1, window = Vector3.new(2, 2, 0.4), litShare = 0.34,
		topBack = 2, topCap = { inset = 2, height = 1 }, topLit = 2, beacon = 2, antenna = 2, glowGap = 16 }, -- glowGap: two glow lines on one wall at least this far apart ("two tiles", asserted)
	beacons = { 1, 3 }, -- the towers whose beacons blink
	-- The city on the walls between the towers: low fronts, the same look as a tower front, no top. { angle, wall (1 =
	-- ring 96, foot the street; 2 = ring 128, foot the rooftops), width, height above the wall's foot, lit windows, edge
	-- line side (-1 left, 1 right; only where no glow line lies within 16 studs) }. Each stays on one flat side of the
	-- 24-gon, 1 stud clear of every other wall piece. Lit only inside the five places; none behind the Reactor.
	-- One moved against the spec: the dark front at 205.2 on ring 128 -> 207.8. Strip 3 jogs 12 counter-clockwise on the
	-- deck, so its run down the ring-128 cliff lies at along -12 on the 210 side, inside that front's -14.8 to -6.8; it
	-- now spans -8.9 to -0.9, 1.1 clear of the strip's lip pad.
	fronts = {
		{ -3.1, 1, 12, 28, 2, -1 }, { 4.1, 1, 8, 16, 1 }, { 12.8, 1, 16, 36, 2, 1 }, { 72.2, 1, 12, 20, 2, -1 }, { 85.7, 1, 8, 12, 1 }, { 92.9, 1, 12, 32, 2, 1 },
		{ 115.5, 1, 8, 24, 1 }, { 122.6, 1, 8, 40, 0 }, { 130.7, 1, 8, 28, 0 }, { 146.3, 1, 8, 16, 0 }, { 205.5, 1, 8, 36, 0 }, { 251, 1, 8, 20, 1 },
		{ 258.2, 1, 8, 12, 1 }, { 274.7, 1, 8, 32, 0 }, { 283.9, 1, 8, 24, 0 }, { 289.8, 1, 8, 40, 1 }, { 295.7, 1, 8, 28, 1 }, { 302.9, 1, 8, 16, 1 },
		{ 311.6, 1, 12, 36, 2, 1 }, { 327.2, 1, 12, 20, 0 },
		{ -4.2, 2, 12, 40, 2, -1 }, { 1.2, 2, 8, 12, 1 }, { 11.5, 2, 16, 32, 2, -1 }, { 19.1, 2, 12, 20, 2, -1 }, { 24.9, 2, 8, 24, 1 }, { 35.4, 2, 8, 36, 1 },
		{ 54.7, 2, 8, 16, 0 }, { 71.9, 2, 16, 28, 2, -1 }, { 79.5, 2, 12, 40, 2, -1 }, { 85.4, 2, 8, 12, 1 }, { 90.7, 2, 12, 32, 2, 1 }, { 109.6, 2, 8, 20, 1 },
		{ 114.9, 2, 8, 24, 1 }, { 130.4, 2, 8, 36, 0 }, { 145.6, 2, 12, 16, 0 }, { 207.8, 2, 8, 28, 0 }, { 219.9, 2, 8, 40, 0 }, { 244.3, 2, 8, 12, 1 },
		{ 250.6, 2, 12, 32, 2, 1 }, { 257.8, 2, 8, 20, 1 }, { 273.3, 2, 12, 24, 0 }, { 283.6, 2, 8, 36, 0 }, { 296.5, 2, 16, 16, 2 }, { 304.1, 2, 12, 28, 2, -1 },
		{ 309.9, 2, 8, 40, 1 }, { 315.3, 2, 12, 12, 2 }, { 325.6, 2, 12, 32, 0 }, { 348.6, 2, 8, 20, 1 },
	},
	alcoves = { -- { angle, wall (1 = ring 96, foot the street; 2 = ring 128, foot the rooftops; 3 = ring 160, foot the deck), ledge above its foot }
		{ 41, 1, 6 }, { 224, 1, 30 }, { 44, 2, 6 }, { 122, 2, 30 }, { 226, 2, 18 }, { 289, 2, 18 }, { 139, 3, 8 }, { 326, 3, 8 },
	},
	alcove = { recess = Vector3.new(8, 7, 0.6), ledge = Vector3.new(9.4, 1, 3.2), arch = Vector3.new(9.4, 1.4, 1), spot = Vector3.new(3, 0.3, 3), archColor = "metalLight", spotColor = "pop",
		lamp = Vector3.new(4, 0.6, 0.4), -- an amber lamp under each arch (Biome04's, not Biome.alcove's)
		deckFront = Vector3.new(14, 16, 2) }, -- on the backdrop an alcove sits in a building front on the deck (with a facade cornice), not in the far city's sky
	-- The circuit-board ceiling: teal boards (one L of glow trace each), glow traces on the slab from seven of them to
	-- the trim, and bundles of cables hanging 10 to 19 studs from them, in three clusters over the places; none over the
	-- landing, none within 20 studs of the Ring Reactor. Each cluster has its own shape.
	boards = { -- { angle, ring, width along, depth across, chip along, chip towards the pit }: the chip clear of the L, its pads and the clamps
		{ 64, 80, 16, 12, -4.5, 4 }, { 84, 80, 16, 12, -4.5, 4 }, { 74, 100, 28, 16, -5, 2 }, { 104, 90, 20, 14, -4, 2 }, { 122, 80, 16, 12, -4.5, 4 }, -- Server Row: five
		{ 232, 80, 16, 12, 3, 4 }, { 248, 98, 20, 20, -4, 3 }, { 264, 82, 24, 12, -4, 2.5 }, -- the Drone Dock: three
		{ 292, 80, 20, 14, -2.5, 4.5 }, { 308, 100, 24, 16, -5, 2 }, { 320, 82, 16, 12, -2, 2 }, -- the Screen Gate: three
	},
	-- A board's L: a run along the ring `behind` x its depth outside its middle, then a run across towards the pit; on a
	-- board that feeds a slab trace the along-run goes from its far end (`along`/2 of the width out) to the trace and the
	-- across-run to the board's pit edge, elsewhere they cover `along` of the width and `across` of the depth.
	board = { thickness = 1, trace = 1, traceThick = 0.4, pad = Vector3.new(2, 0.4, 2), chip = Vector3.new(4, 1.6, 4), along = 0.7, across = 0.6, behind = 0.3 },
	traces = { -- glow traces on the slab from a board's pit edge to the slab's inner edge (ring 66): { board, studs along, jog ring?, jog? }
		{ 3, 0 }, { 4, 0, 76, -6 }, { 7, 0, 76, -6 }, { 8, 6 }, { 9, -6 }, { 10, 0, 78, -4 }, { 11, 4 },
	},
	trace = { width = 1, thick = 0.4, pad = Vector3.new(2, 0.4, 2) }, -- a pad under each turn and the end
	bundles = { -- { angle, ring, kind }: each hangs from a board
		{ 64, 80, "C" }, { 84, 80, "A" }, { 122, 80, "B" },
		{ 230, 80, "A" }, { 236, 82, "C" }, { 268, 82, "B" },
		{ 294, 80, "D" },
	},
	bundle = {
		clamp = Vector3.new(8, 2, 4), plug = Vector3.new(2.4, 2, 2.4), tip = Vector3.new(1, 0.6, 1), tips = { "traceNeon", "windowNeon" }, -- a lit tip under each plug, by turns
		kinds = { -- cables: { length under the clamp, studs along, studs towards the pit, side, colour }; loop: { down, across, side, colour, studs along, studs towards the pit }
			A = { cables = { { 8, -2, 0, 2, "cableA" }, { 13, 1.5, 0.5, 2, "cableB" }, { 6, 0, -1.5, 1.6, "cableC" } } },
			B = { cables = { { 14, -2.5, 0, 2, "cableA" }, { 10, 2.5, 0, 2, "cableC" } }, loop = { 12, 6, 1.6, "cableB", 0, 1.8 } },
			C = { cables = { { 16, -3, 0, 2, "cableA" }, { 11, -1, 1, 1.6, "cableB" }, { 7, 1, -1, 2, "cableC" }, { 13, 3, 0, 1.6, "cableA" } } },
			D = { clamp = Vector3.new(12, 2, 4), cables = { { 15, -4, 0, 2, "cableA" }, { 9, -2, 1, 1.6, "cableB" }, { 12, 0, -1, 2, "cableC" }, { 6, 2, 1, 1.6, "cableA" }, { 14, 4, 0, 2, "cableB" } } },
		},
	},
	-- Floating: drones within 20 studs of the ceiling (first sight), banked so their rotors show; a line of hoops out of
	-- the Drone Dock; cubes frozen mid-tumble over Server Row; rising light squares over the street at three places.
	drones = { { 222, 84, 110, 300, 1.4, 24, 8 }, { 240, 94, 112, 30, 1.3, -24, 8 }, { 40, 76, 108, 200, 1.4, 24, -8 } }, -- { angle, ring, height of its foot above the band's bottom, yaw, scale, roll, pitch }
	hoops = { { 250, 98, 106, 12 }, { 248, 88, 106, 10 }, { 246, 78, 108, 8 } }, -- { angle, ring, middle's height, outer size }
	hoop = { bar = 2, depth = 1, pip = Vector3.new(1, 1, 1.2) }, -- lit only at its four outer corners
	cubes = { { 92, 76, 104, 4 }, { 100, 82, 110, 3 }, { 114, 72, 100, 4 } }, -- { angle, ring, middle's height, side }
	cube = { tilt = { 20, 30, 0 }, belt = 0.6, beltOver = 0.2, plate = Vector3.new(30, 1, 14), -- the sparkle plate sits at the cubes' middle
		sparkle = { rate = 3, lifetime = { 1.5, 2.5 }, speed = { 0.5, 1.5 }, size = { 1.2, 0.4 }, sizeJitter = 0.17, transparency = { 0, 0.3 }, fade = 0.2, spread = 180, spin = 120, emission = 1, colors = { "glow", "pop" } } },
	motes = { angles = { 84, 252, 310 }, ring = 80, plate = Vector3.new(40, 1, 24), above = 4,
		rate = 3, lifetime = { 8, 12 }, speed = { 1.5, 3 }, size = { 1.6, 0.8 }, sizeJitter = 0.19, transparency = { 0.1, 0.5 }, fade = 0.2, spread = 50, accel = Vector3.new(0, 0.4, 0), spin = 25, turn = { -15, 15 }, emission = 1, colors = { "glow", "glow" } }, -- at most 65 studs: band 73
	-- A blink: a light that turns on and off without a script, as a particle that does not move and lives a moment, on
	-- its own unseen host cube at the light's centre (an emitter spawns over its host's whole box).
	blink = { lifetime = { 0.35, 0.6 }, speed = { 0, 0 }, transparency = { 0, 0.15 }, fade = 0.12, spread = 0, spin = 0, turn = { 0, 0 }, emission = 1 },
	blinkHost = 0.2,
	blinks = { drone = { 2, { 1, 1.3, 0.8 }, { 0.15, 0.25 }, { "glow", "pop", "glow" } }, dock = { 2.4, 0.7, { 0.25, 0.4 }, "pop" }, tower = { 2, { 0.6, 1.1 }, { 0.25, 0.4 }, "pop" } }, -- { size, rate(s), lifetime, colour key(s) }
	wash = { rate = 4, lifetime = { 1.5, 2.5 }, speed = { 2, 4 }, size = { 1.4, 0.6 }, sizeJitter = 0.14, transparency = { 0.2, 0.6 }, fade = 0.1, spread = 30, spin = 30, turn = { -20, 20 }, emission = 0.6, colors = { "glow", "glow" } },
	-- Props on the terraces, as story groups (3 or 5 items): { kit model, studs along the ring, studs outward, yaw, scale }.
	-- A kit model's pivot is the middle of its bounding box (Art.prop), not its rows' origin: the LightPost's is 2.25
	-- towards its head, the PipeRun's (0.75, 1.5) off. Three items moved against the spec so no two overlap
	-- (WorldChecks.propOverlaps, checked offline): Corner's LightPost out -2 -> -5 (its pole stood in the PipeRun's
	-- elbow) and BatteryCube along 12 -> 13 (in the crates); Dish's PipeRun along 9 -> 12 (its cap in the dish).
	groups = {
		Corner = { { "VendingCube", 0, 2, 180, 1 }, { "LightPost", -7, -5, 180, 1 }, { "CrateStack", 7, 3, 160, 1 }, { "BatteryCube", 13, -1, 180, 1 }, { "PipeRun", -12, 5, 180, 1 } },
		Kiosk = { { "VendingCube", -3, 1, 180, 1 }, { "VendingCube", 3, 1, 180, 1 }, { "LightPost", 9, -2, 180, 1 } },
		Pylons = { { "CablePylon", -9, 2, 180, 1 }, { "CablePylon", 9, 3, 180, 1 }, { "CrateStack", 0, 5, 200, 0.9 } },
		RoofVents = { { "VentTall", -7, 3, 0, 1.2 }, { "VentTall", 5, 4, 90, 1 }, { "ScreenSign", 0, -2, 180, 1.2 }, { "Antenna", 11, 0, 0, 1.2 }, { "BatteryCube", -14, -2, 180, 1.4 } },
		Pad = { { "RoofPad", 0, 2, 0, 1 }, { "CrateStack", -10, 4, 180, 1 }, { "Antenna", 9, 4, 0, 1.2 } }, -- yaw 0: at 30 the pad reached ring 126.8, into the fronts
		Dish = { { "SatelliteDish", 0, 2, 180, 1.4 }, { "VentBlock", -9, 5, 0, 1 }, { "PipeRun", 12, 2, 180, 1 } },
		SkyDish = { { "RoofBox", 0, 4, 180, 1 }, { "SatelliteDish", -9, 2, 180, 1.2 }, { "VentBlock", 9, 8, 90, 0.8 } }, -- one deck group per place
		SkyPad = { { "RoofPad", 0, 2, 0, 1 }, { "RoofBox", -11, 6, 180, 1 }, { "Antenna", 10, 6, 0, 1.2 } }, -- the parked drone the top floor sees
		SkySign = { { "RoofBox", 0, 4, 180, 1 }, { "ScreenSign", -9, 0, 180, 1.2 }, { "Antenna", 8, 7, 0, 1.2 } },
	},
	placements = { -- { group, angle, ring, terrace }: only at the five places; nothing under the landing (within 12.5 degrees of
		-- north on the street) and nothing in Reactor Square (160 to 200); rooftop groups at ring 118, where the middle floor sees over the lip
		{ "Kiosk", 18, 80, 1 }, -- the Arrival
		{ "Pylons", 70, 80, 1 }, { "Corner", 98, 80, 1 }, { "RoofVents", 66, 118, 2 }, { "Dish", 104, 110, 2 }, { "SkyDish", 118, 146, 3 }, -- Server Row
		{ "Pylons", 244, 80, 1 }, { "Pad", 238, 118, 2 }, { "Pad", 266, 118, 2 }, { "SkyPad", 226, 146, 3 }, -- the Drone Dock
		{ "Corner", 298, 80, 1 }, { "RoofVents", 290, 118, 2 }, { "SkySign", 316, 146, 3 }, -- the Screen Gate
	},
	roofPropParts = { "Body", "Box", "Screen", "Mast", "Crate" }, -- parts of terrace-2 group items tagged Element = "roofProp" (BandTests)
	animalSpots = { 42, 135, 210, 280 }, -- four more animal spots on the street, where the light strips end ...
	animalSpotOut = 68, -- ... this far from the pit's axis
	-- The far city on the backdrop: stepped tower outlines on the horizon band and rows of small amber windows. None behind the Reactor.
	far = {
		towers = { { 12, 10, 12 }, { 42, 8, 9 }, { 56, 12, 12 }, { 92, 6, 10 }, { 124, 10, 12 }, { 150, 8, 8 }, { 206, 12, 11 }, { 215, 8, 9 }, { 284, 10, 12 }, { 296, 6, 10 }, { 350, 8, 9 } }, -- { angle, width, height above the deck (12 at most: sky3 only) }
		steps = 2, shrink = 0.6, thickness = 1, gap = 0.1,
		window = Vector3.new(2, 2, 0.4), windowRows = { 3, 7 }, windowEvery = 6, -- every second slot lit (by slot, row and tower), only lit ones are built
	},
	texture = { square = "rbxasset://textures/particles/SquareParticle.png", smoke = "rbxasset://textures/particles/smoke_main.dds", sparkle = "rbxasset://textures/particles/sparkles_main.dds" },
}
