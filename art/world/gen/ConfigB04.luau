--!strict
-- Config.B04, Glow Circuit: biome 4's part of WorldConfig (its banner comment stays in WorldConfig.luau).
-- Moved out of WorldConfig.luau on 2026-12-01 unchanged: a ModuleScript's Source holds at most 200,000 characters
-- and WorldConfig reached 201,945 with four biomes. WorldConfig requires this module as Config.B04.
-- Fix round 2 (research/phase3/impl/FIX2_BRIEF.md, 2026-12-01), against the review's findings B04-01 to B04-17 and
-- XB-01, XB-06, XB-08 (the finding is named where a value changed): a calm, darker shell (soft tile, plain ceiling,
-- navy terrace tops via BiomeBuild's capTop / capLip / capTopTile, navy landing via landingColors), mid-blue ledge
-- fronts with cyan lines, lighter heroes with one Neon accent each, the Reactor as open rings, window clusters,
-- distinct places, hung ceiling pieces. The ambience change is research/phase3/impl/fix2_b04_ambience.luau.
-- Fix round 2, second pass (the code review of the first): the three secondary heroes are about 8 studs wider, so each
-- fills 15% or more of the frame width in its quadrant's bottom raised view (B04-01, FIX2 lesson 5); fewer, larger hung
-- pieces (B04-12); a lit sill in front of the Reactor that the rim sees (XB-06); every light bulb sits on a part (FIX2
-- lesson 4); the shell's new navy tones over the near-black line; pieces back on the 2-stud grid.
-- Fix round 3 (research/phase3/impl/FIX3_BRIEF.md, after the CP3a council): Max's wall fallback on (a lighter wall and
-- facade); four compass pieces in the top floor's strip, each its own silhouette and colour, all from Glow Circuit's
-- own cyan, amber and white (S the Reactor's top ring in cyan round the brightest Neon; E a signal mast in amber; W a
-- dock crane in white; N the Arrival's stepped tower in the heroes' blue with amber windows; keys lead.top,
-- signal.mast, crane, spire; numbers from a model of BandTests' sightlines and of the top_level camera, scratch work
-- outside the repo); three window patterns on the fronts, the tower tops and the far city, with some windows off and
-- dark windows on the dark fronts (facade.patterns); three machine groups on the bare walls (wallSets, wallGroups).
-- What the pieces replace is gone: the Signal Stack's top cube and beacon mast, T4's top (T4 is two fronts now), the
-- bundle at 268, the far tower at 12, the RoofScreens group's vent and battery (the crane stands there); the far tower
-- and the hung cube at 92 moved clear of the signal mast. After the build's review: the crane's foot narrower, its jib
-- of 2-stud bars, N's upper tiers stepped clockwise out from behind the landing's post, plate and light column, the
-- ring 18 tall (its lower Neon bar over the sightline), no green or violet (other biomes' colours).
-- Status: run in Studio 2026-12-02 (fix round 3 with its review's fixes: biome 4 rebuilt from this file by 08:38: 2,963 parts; every world check passes, self-test 7 of 7; compass pieces measured from the capture camera).
-- Before: run in Studio 2026-12-01 (fix round 2: biome 4 rebuilt from these values at 23:53; every world check passes).

return {
	index = 4,
	key = "GlowCircuit",
	name = "Glow Circuit",
	folder = "B04_GlowCircuit",
	seed = 404, -- only which window clusters of the towers and the low fronts are lit
	-- B04-05: the shell (cliffs, cap faces and tops, trim, backdrop) takes the soft tile: a calmer, lower-contrast wall.
	-- The city's fronts and tower tops keep the strong tile (Biome04's front()): two checker pairs, the brighter on the
	-- buildings. BiomePalette[4].tile stays "strong" for the dig floor.
	strongTile = false,
	-- B04-05: a plain navy ceiling. Its tiled slab pieces read as plain checker towers converging on the opening ("ribs
	-- of a cage") and as moire streaks from the top floor.
	ceilingTile = false,
	-- The terrace caps (BiomeBuild's shared keys, fix round 2; XB-01, XB-06, B04-03): a calm slate-navy checker on top
	-- instead of the palette's pale cap, which made the darkest biome the whitest ring in the pit; a 2-stud lip keeps the
	-- cap colour; the lowest 3 studs of every cap are a mid-blue band (the ledge's front, and the overhang's underside).
	-- Biome04's ledges() lays a Neon cyan line over each lip and the lit stud of the front above the band, so from below
	-- every ledge is a mid-blue step traced with cyan (the pale fronts were the two brightest bands of every view).
	capTop = "capTop",
	capLip = 2,
	capTopTile = { 1, 2, 3 },
	ledgeShade = { height = 3, color = "capFace" },
	-- B04-10: the landing deck in navy (it was the band's only warm wood); every key of Config.Shared.landingColors. The
	-- deck and its trim at luminance 0.079 and 0.073 (they were 0.067 and 0.044, under the near-black line)
	landingColors = {
		deck = Color3.fromRGB(56, 78, 128),
		trim = Color3.fromRGB(52, 76, 122), -- trimDark
		post = Color3.fromRGB(62, 78, 112),
		rail = Color3.fromRGB(150, 168, 198),
		stop = Color3.fromRGB(148, 118, 30), -- as Config.Shared's: the elevator stop looks the same in every band
		vendor = Color3.fromRGB(84, 104, 150),
	},
	heroesOnly = false, -- true builds the shell, the landing and the four landmarks only (BandTests on the greybox before dressing)
	-- The wall: false keeps the bible's #22366A (the palette's cliff). true is Max's fallback (2026-12-01) for a wall that
	-- renders too dark under the maximum ambient: the cliffs and every facade part take these two colours (one switch).
	-- Fix round 3: on (Max approved it without asking again; the council called the wall a "monotone deep blue" with
	-- "large flat navy wall areas"). The preset stays as fix round 2 left it, so the lighter wall shows: modelled, the
	-- wall's light squares about Oklab L 0.37 (were 0.31), the fronts about 0.45 (were 0.44: #4060A0 is next to round
	-- 2's own facade); the dig floor, a top face, is unchanged, so it stays well apart from the wall (rule 3).
	wallFallback = true,
	fallback = { cliff = Color3.fromRGB(48, 72, 126), facade = Color3.fromRGB(64, 96, 160) }, -- #30487E (luminance 0.068) and #4060A0, the values Max approved (fix round 3; round 2 had a facade of 80, 114, 180)
	terraces = {
		{ floor = 0.4, inner = 64, outer = 96 }, -- (2026-12-19, flicker fix: was 0, its cap top shared the plane of the next biome's ceiling slab and z-fought; 0.4 as in B05-B10) (2026-12-05, Max's floor edge: was 4; on the level line, so the stop's dirt covers it or it stands as a wall, see gen/FloorEdges.luau) the street: the Ring Reactor, vending cubes, cable pylons, animal spots (level with the bottom floor)
		{ floor = 42.667, inner = 96, outer = 128 }, -- (2026-12-05, Max's floor edge: was 52; on the level line +42.667, so the stop's dirt covers it or it stands as a wall, see gen/FloorEdges.luau) the rooftops: three landmarks, vents, screens, parked drones
		{ floor = 85.333, inner = 128, outer = 160 }, -- (2026-12-05, Max's floor edge: was 100; on the level line +85.333, so the stop's dirt covers it or it stands as a wall, see gen/FloorEdges.luau) the skyline deck: tower tops, antennas, a group per place (34.7 studs under the ceiling; was 20)
	},
	-- the far wall, top first: { height, colour, tile }. Dark navy to a lighter horizon (the bible's bands, lifted); the
	-- far towers are at most 12 tall, so they stand on the horizon band only
	backdrop = { ring = 160, bands = { { 32 / 3, "sky1" }, { 12, "sky2" }, { 12, "sky3", tile = true } } }, -- (2026-12-05: sky1 and sky2 were 4 and 4 over the deck at 100; at 85.333 the bands total 104 / 3, the horizon band stays 12)
	trim = { { 2, "trimDark" }, { 4, "trimMid", tile = true }, { 1, "trimDark" }, { 1, "traceNeon", neon = true } }, -- a thin, dim glow line on the ceiling's edge (CP2: the 2-stud stripe was the brightest shape)
	nameSides = { 6, 12, 18 },
	colors = {
		ceiling = Color3.fromRGB(46, 78, 126), -- luminance 0.075, untiled now (B04-05)
		trimDark = Color3.fromRGB(52, 76, 122), -- 0.073
		trimMid = Color3.fromRGB(58, 84, 132), -- B04-06: a step darker (was 70, 98, 150): the trim reads as a dark lip under the band above
		plate = Color3.fromRGB(52, 76, 122), -- B04-17: a navy plate (trimDark) with cyan letters, so the S plate no longer outshines the Reactor under it
		plateText = Color3.fromRGB(122, 232, 255), -- contrast about 6:1 on the plate (the text is not lit: SurfaceGui LightInfluence 0)
		sky1 = Color3.fromRGB(52, 76, 124), -- the backdrop, top first: luminance 0.074, 0.100, 0.159 (the bible's #0A1022 to #2A4C9A, lifted)
		sky2 = Color3.fromRGB(60, 88, 146),
		sky3 = Color3.fromRGB(74, 110, 180), -- its tiled dark squares 0.084
		farTower = Color3.fromRGB(52, 76, 124), -- far city outlines: 0.124 darker in Oklab L than sky3, the only band they stand on
		board = Color3.fromRGB(44, 104, 128), -- circuit boards under the ceiling: teal, a step lighter than the slab
		chip = Color3.fromRGB(66, 76, 106),
		metalDark = Color3.fromRGB(62, 78, 112),
		metal = Color3.fromRGB(96, 116, 152),
		metalLight = Color3.fromRGB(150, 168, 198),
		reactor = Color3.fromRGB(124, 142, 178), -- the Ring Reactor's rings: mid blue-grey, so their Neon inner edges glow against them
		heroBody = Color3.fromRGB(116, 142, 192), -- B04-01: the secondary heroes' bodies, clearly lighter than the wall (luminance 0.26 against 0.040), like the Reactor's rings
		facade = Color3.fromRGB(64, 94, 156), -- B04-05: tower and low fronts, brighter (was 52, 80, 136; luminance 0.115 against the wall's 0.040), with the strong tile
		capTop = Color3.fromRGB(54, 76, 126), -- XB-01: the terrace tops, slate navy (soft tile), calmer than the wall: luminance 0.075, over the near-black line (XB-01's #2A3D70 was 0.048)
		capFace = Color3.fromRGB(50, 90, 170), -- B04-03: the ledges' fronts under their cyan line (ledgeShade), a mid blue a step above the wall
		cableA = Color3.fromRGB(66, 78, 110),
		cableB = Color3.fromRGB(96, 108, 138),
		cableC = Color3.fromRGB(56, 108, 124),
		screenOff = Color3.fromRGB(48, 84, 104), -- a screen that is off: dark teal glass, not black
		screenDim = Color3.fromRGB(72, 122, 142), -- a dim pixel
		fallTrail = Color3.fromRGB(60, 104, 126), -- the dim square above a fall drop: between the strip and the lowest band
		glass = Color3.fromRGB(56, 76, 118), -- an unlit window
		drone = Color3.fromRGB(150, 170, 204),
		dish = Color3.fromRGB(168, 182, 206), -- the lightest plain colour on a landmark
		pack = Color3.fromRGB(70, 90, 132), -- B04-09: slate battery packs (the crates were warm wood, 128, 102, 80)
		crateB = Color3.fromRGB(96, 112, 134),
		vend = Color3.fromRGB(84, 110, 160),
		pipe = Color3.fromRGB(84, 98, 128),
		recess = Color3.fromRGB(60, 76, 122), -- alcove backs: indigo, not black (0.031 rendered as a hole in Crystal Falls); luminance 0.075 (it was 0.0726)
		foam = Color3.fromRGB(150, 190, 210), -- the pale squares where the square fall lands
		-- Neon part colours. Neon roughly doubles a part colour and clips at 255 (research/render_check_v001.md). Only
		-- glowNeon (the palette's) is measured; each one below needs a row in the Neon chart under this biome's preset.
		coreNeon = Color3.fromRGB(96, 123, 128), -- #BFF6FF x 0.5: the Reactor's core, the brightest glow in the biome (predicted #81DDEE)
		traceNeon = Color3.fromRGB(18, 101, 112), -- glow x 0.44: traces, strips, ledge lines, the trim line (predicted #0092B8)
		-- B04-11: amber windows, lamps and beacons. The only measurement under this biome's preset: (120, 101, 8) rendered
		-- (190, 142, 0). Scaled by that in linear light, (140, 110, 68) would render about (220, 154, 20), short of the
		-- review's (255, 176, 40); this value puts it near (254, 175). A Neon chart row under GlowCircuit must confirm it.
		windowNeon = Color3.fromRGB(162, 126, 50),
		pixelNeon = Color3.fromRGB(20, 112, 124), -- glow x 0.48: the Screen Gate's and the arrival screen's lit squares (predicted #00B4DC)
		fallA = Color3.fromRGB(20, 110, 122), -- glow x 0.48, 0.45, 0.42: the square fall's three bands, none clipped
		fallB = Color3.fromRGB(18, 103, 115),
		fallC = Color3.fromRGB(17, 97, 107),
		hot = Color3.fromRGB(255, 255, 255), -- a particle colour only (rising squares fade to white-hot), never a part
		-- Fix round 3 (rule 1): the compass pieces keep to Glow Circuit's own cyan, amber and white and are told apart by
		-- value, hue and silhouette. S, the ring: a cyan body (the palette glow's family) round the biome's brightest Neon,
		-- the only glowing body; E, the signal mast: amber; W, the crane: near white, the lightest solid in the strip; N,
		-- the stepped tower: the heroes' blue (heroBody) with amber windows. Oklab distances: ring to crane 0.16, to the
		-- tower 0.19, to the mast 0.24. (This round's first build had a green crane and a violet tower, Crystal Falls' and
		-- Wafer Cliffs' colours, and an azure ring, Crystal Falls' ice; the build's review took them out.) None pink, none
		-- near-black.
		ringTop = Color3.fromRGB(96, 214, 240), -- [L 0.818, C 0.111, h 215] the Reactor's top ring (S): cyan, round its coreNeon inner ring (rendered about 0.72 against 0.85)
		signalAmber = Color3.fromRGB(226, 168, 56), -- [L 0.767, C 0.140, h 80] the signal mast (E), its lamps windowNeon
		craneWhite = Color3.fromRGB(230, 236, 246), -- [L 0.941] the dock crane (W), its lamps windowNeon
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
		PackStack = { -- B04-09: three slate battery packs, two with a lit cyan strap across the front (they were warm wooden
			-- crates); a strap is a front label, not a band round the pack, whose buried top glowShares would count
			{ "Pack", 4, 4, 4, -2.2, 0, 0, "pack" }, { "Pack", 4, 4, 4, 2.2, 0, 0.4, "crateB" }, { "Pack", 4, 4, 4, -0.6, 4, 0.2, "pack" },
			{ "Strap", 4.2, 0.6, 0.2, -2.2, 1.6, -2.1, "traceNeon", { neon = true } }, { "Strap", 4.2, 0.6, 0.2, -0.6, 5.6, -1.9, "traceNeon", { neon = true } },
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
		Lift = { -- B04-07, the repair bay: a platform raised between two columns, a control box with an amber button
			{ "Base", 8, 1, 8, 0, 0, 0, "metalDark" }, { "Column", 2, 10, 2, -3, 1, 3, "metal" }, { "Column", 2, 10, 2, 3, 1, 3, "metal" },
			{ "Beam", 8, 1, 2, 0, 11, 3, "metalDark" }, { "Platform", 8, 1, 6, 0, 5, -1, "metalLight" },
			{ "Control", 2, 3, 2, 3, 1, -2.5, "vend" }, { "Button", 1, 1, 0.4, 3, 2.5, -3.7, "windowNeon", { neon = true } },
		},
		HalfDrone = { -- B04-07, the repair bay: a drone half built on a stand, one arm and one rotor on, its eye lit
			{ "Stand", 2, 4, 2, 0, 0, 0, "metalDark" }, { "Body", 4, 2, 4, 0, 4, 0, "drone" }, { "Arm", 8, 1, 1, 0, 5, 0, "metal" },
			{ "Rotor", 3, 0.4, 3, -3.5, 6, 0, "metalDark" }, { "Eye", 2, 0.8, 0.4, 0, 4.6, -2.2, "traceNeon", { neon = true } },
		},
		PartsRack = { -- B04-07, the repair bay: a rack of drone parts on three shelves
			{ "Post", 2, 9, 2, -4, 0, 0, "metalDark" }, { "Post", 2, 9, 2, 4, 0, 0, "metalDark" },
			{ "Shelf", 10, 1, 4, 0, 1, 0, "metal" }, { "Shelf", 10, 1, 4, 0, 5, 0, "metal" }, { "Shelf", 10, 1, 4, 0, 9, 0, "metal" },
			{ "Part", 2, 2, 2, -1.5, 2, 0, "crateB" }, { "Part", 2, 1, 2, 1.5, 2, 0, "pack" }, { "Rotor", 3, 0.4, 3, 0, 6, 0, "metalDark" },
			{ "Part", 2, 2, 2, 2, 10, 0, "vend" },
		},
		MonitorStack = { -- B04-07, the Screen Gate's street: old screens stacked on a cabinet, a lit pixel on each
			{ "Cabinet", 6, 3, 4, 0, 0, 0, "metalDark" },
			{ "Monitor", 6, 4, 2, 0, 3, 0, "metal" }, { "Screen", 5, 3, 0.4, 0, 3.5, -1.2, "screenOff" }, { "Pixel", 1, 1, 0.2, -1, 4.5, -1.5, "pixelNeon", { neon = true } },
			{ "Monitor", 5, 4, 2, 0.5, 7, 0.4, "metal" }, { "Screen", 4, 3, 0.4, 0.5, 7.5, -0.8, "screenOff" }, { "Pixel", 1, 1, 0.2, 1.5, 8.5, -1.1, "pixelNeon", { neon = true } },
		},
	},
	-- Kit models made from another model's rows, raised on a block (Biome04's liftedKit): { source model, lift, block row }.
	-- The middle floor's edge hides the rooftops up to 2.3 to 4 studs above them, so rooftop props stand on plinths.
	kitLift = {
		RoofPad = { "PadDrone", 6, { "Plinth", 10, 6, 10, 0, 0, 0, "facade" } }, -- a parked drone the middle floor sees (body at band 60 to 62)
		VentTall = { "VentBlock", 4, { "Base", 6, 4, 6, 0, 0, 0, "metalDark" } },
	},
	-- The lead landmark: the Ring Reactor (B04-02, B04-04, B04-15, XB-08). Three open square rings, each a body in the
	-- Reactor's colour round a Neon inner ring (Biome04's litRing: the inner faces glow through the ring's depth), from
	-- the street to the ceiling, with gaps you see through: R1 holds a static Neon core (it glows at quality 1 with no
	-- particle or light), R2 carries a flat stepped cap, and R3 hangs upright from a board on the ceiling by two cables
	-- over its side bars, a gap over the cap, facing the pit at the top floor's eye (the diamond's half read as a
	-- pitched roof, the board on its cables as a canopy on posts). XB-06: a lit sill on the street in front of the plinth
	-- is the piece the surface rim sees down the shaft. Whole Reactor with the sill: 16.2% lit by Biome04.glowShares'
	-- measure (computed offline; R3's Neon edge is 1 stud like R1's and R2's: at 1.2 it was 16.7%, at the sixth).
	-- Fix round 3: R3 is its own model now (ReactorTop, the compass piece S: see `top`), hung from the slab by its two
	-- cables beside its board, so the stack's model (R1, R2, the cap, the core, the sill) lights less than the 16.2%.
	-- Deviations from the bible kept from the first pass: the rings are smaller than round 1's (R1 32 -> 28, R2 40 -> 30;
	-- the widest piece is now the 32-wide cap), still the bottom floor's focal point by value and glow.
	lead = {
		angle = 180, ring = 80, -- every ring's plane, its middle
		depth = 6, -- every ring's thickness towards the pit
		plinth = { Vector3.new(36, 4, 20), Vector3.new(28, 4, 14) }, -- two steps on the street, bottom first (along, up, across), the strong tile on their pit faces
		plinthEdge = 0.6, -- B04-15: a Neon cyan strip this square along the high step's top front edge
		fins = { -15, -12, 12, 15 }, fin = Vector3.new(1, 3, 1), -- cooling fins on the low step's pit face: detail at eye height (close view)
		ports = { -8, 8 }, port = Vector3.new(2, 2, 0.4), -- amber sockets on the high step's pit face
		rings = { -- { outer size, bar width, height of its bottom above the street, Neon inner width }
			{ 28, 6, 8, 1 }, -- R1: band 12 to 40
			{ 30, 6, 42, 1 }, -- R2: band 46 to 76, 6 over R1
		},
		clamp = 6, clampProud = 0.5, statusRing = 1, -- clamps on each ring's two lower corners, proud of every face they meet; R1's carry amber status lights
		status = Vector3.new(2, 2, 0.4),
		core = Vector3.new(8, 8, 8), coreCap = Vector3.new(6, 2, 6), -- the Neon core on R1's bottom bar, band 18 to 26, and its pale cap
		panels = { -6, 6 }, panel = Vector3.new(4, 2, 0.3), slots = 2, slot = Vector3.new(2.4, 0.4, 0.2), slotEvery = 0.9, bolt = 0.4, -- B04-15: inset panels (on the 2-stud grid) with vent slots and corner bolts on R1's bottom bar
		conduits = { { -8, 2 }, { 8, 2 } }, -- { studs along, side }: thin pipes from R1's top to R2's bottom, at the sides so the gap reads
		cap = { Vector3.new(32, 2, 10), Vector3.new(24, 2, 8) }, -- the stack's flat stepped cap on R2: band 76 to 80
		-- Fix round 3 (rule 1, S): R3, the top ring, is the compass piece S, the biggest and brightest of the four. Round 2's
		-- (28 square at ring 80, band 86 to 114, a 1-stud glowNeon edge) showed 44% of itself to the top floor. Now it hangs
		-- at ring 100 (rule 1: rings 96 to 150), 20 behind the stack's plane, a landscape ring 44 x 18 (band 98 to 116): a
		-- square ring this size would show under half of itself over the top floor's sightline, and at 20 tall its lower
		-- Neon bar sank under it (it read as an arch). Its inner ring is 2 wide in coreNeon, the biome's brightest glow, on
		-- a cyan body. Computed (a model of BandTests' head eye): 74% seen from the top floor with its cables and board;
		-- from the top floor's eye at the pit centre the ring is 16 studs tall in the strip (band 100 to 116, its lower Neon
		-- bar in it; 20 with its cables) and all 44 wide, 25 x 9 degrees (22 x 8 from the top_level camera). From the bottom
		-- floor it sits just over the cap's top, so the stack still reads as one tower; from the middle floor it hangs clear
		-- over the cap. A model of its own (ReactorTop), GlowExempt as a lit frame, like the hoops.
		top = { ring = 100, size = Vector2.new(44, 18), bars = { 6, 6, 4 }, lit = 2, drop = 4, color = "ringTop", glow = "coreNeon" }, -- bars: top, sides, bottom (each with the Neon `lit` inside); drop: its top under the ceiling
		cable = 2, cableClamp = Vector3.new(3, 1, 3), -- R3's two cables from the slab over its side bars (3 long), a clamp at the slab, beside the board
		board = Vector3.new(34, 1, 12), hub = Vector3.new(4, 1, 4), -- the board on the ceiling over R3's middle, between its cables, and a junction box in its middle
		boardTrace = 1, boardTraceThick = 0.4, boardPad = Vector3.new(2, 0.4, 2), boardRuns = { 7, 3 }, -- a cross of traces from the hub: two runs this long along the ring, two across, a pad under each end
		posts = { -24, 24 }, postOut = 70, postYaw = 180, -- two light posts flanking the plinth, facing the pit
		risePlate = Vector3.new(8, 0.4, 2), -- unseen, at the core cap's height in front of the core and of the stack's cap: the squares rise in front of the rings and the cap
		-- XB-06: the sill, a lit square frame lying on the street in front of the plinth (from ring 66, the lip's back
		-- edge, to the plinth's foot at 70; 22 wide, so the fins at 12 stay clear): a navy plate `size` (along, up,
		-- across) centred at ring `out`, a Neon cyan frame `line` wide and `lineThick` tall round its top
		sill = { out = 68, size = Vector3.new(22, 0.4, 4), line = 1, lineThick = 0.2 },
		rise = { rate = 5, lifetime = { 5.5, 8 }, speed = { 6, 9 }, size = { 1.6, 0.8 }, sizeJitter = 0.25, transparency = { 0, 0.4 }, fade = 0.1, spread = 8, spin = 15, turn = { -10, 10 }, emission = 1, colors = { "glow", "hot" } }, -- at most 72 studs: band 100
		sparks = { rate = 2, lifetime = { 0.8, 1.4 }, speed = { 3, 6 }, size = { 1, 0.4 }, sizeJitter = 0.2, transparency = { 0, 0.3 }, fade = 0.1, spread = 70, accel = Vector3.new(0, -10, 0), spin = 90, emission = 1, colors = { "glow", "pop" } },
		-- B04-08: light pools (range 16 to 30) at the core (its bulb on the core's pit face), in R2's opening (on its bottom
		-- bar) and at R3 (fix round 3: on a short bracket out of its bottom bar's pit face, so it lights the ring's front):
		-- FIX2 lesson 4, no bulb in mid-air
		light = { core = { range = 30, brightness = 1.4 }, ring = { range = 22, brightness = 1.4 }, top = { range = 24, brightness = 1.2 } },
	},
	-- The Signal Stack (B04-01): three stacks of server cubes in the heroes' light colour on a dark base, 52 wide (round 1:
	-- 20; first pass: 44), amber window clusters and blinking windows (its one accent), an open rack, a dish and an
	-- antenna on the side stacks, and over the tallest stack a 4-stud amber beacon on a mast in the top floor's strip
	-- (band 110 to 118; B04-02). In the E bottom raised view (Shots.player) its silhouette fills 18% of the frame width,
	-- 15.5% as width / frame width at its middle (the review's measure, which put the 44-wide stack at 13%).
	-- Fix round 3 (rule 1, E): the middle stack's top cube (band 100 to 110) and the beacon mast gave way to the signal
	-- mast, the compass piece E (`mast`): an amber mast with three crossarms, an amber lamp on each arm's two ends and a
	-- beacon on top (band 100 to 118), 32 wide, 6 degrees off east at ring 106. Computed: 98% seen from the top floor
	-- (BandTests' head eye), 18 studs tall and 32 wide in the strip, 17 x 10 degrees from the top floor's eye at the pit
	-- centre. The cubes after the removed one moved up one place in the lists below.
	signal = {
		angle = 84, ring = 106, -- on the rooftops, its base from ring 97 to 115, 70 to 98 degrees (RoofVents and Dish moved clear)
		base = Vector3.new(52, 6, 18), doors = { -6, 6 }, door = Vector3.new(4, 4, 0.4),
		cubes = { -- { size, studs along, bottom above the rooftop, colour }
			{ Vector3.new(14, 12, 12), -19, 6, "heroBody" }, { Vector3.new(12, 12, 10), -19, 18, "heroBody" }, -- the left stack
			{ Vector3.new(16, 16, 14), 0, 6, "heroBody" }, { Vector3.new(14, 12, 12), 0, 26, "heroBody" }, -- the middle stack, its second cube on the rack ...
			{ Vector3.new(12, 10, 12), 0, 38, "heroBody" }, -- ... up to band 100, where the signal mast stands
			{ Vector3.new(14, 14, 12), 19, 6, "heroBody" }, { Vector3.new(10, 8, 10), 19, 20, "heroBody" }, -- the right stack
		},
		rack = { cube = 4, posts = { -5, 5 }, inset = 4, post = Vector3.new(2, 4, 2) }, -- open posts carry cube 4 over cube 3 (an opening you see through)
		clusters = { { 1, 0, 1 }, { 3, -4, 3 }, { 3, 4, -4 }, { 4, 0, 0 }, { 6, -3, 2 }, { 6, 3, -3 } }, -- 2 x 2 window clusters: { cube, studs along and up from its pit face's middle }
		window = Vector3.new(2, 2, 0.4),
		blink = { { 2, 0, 1, 0.6 }, { 5, 0, 0, 0.9 }, { 7, 0, 0, 1.3 } }, blinkSize = 2.2, blinkColor = "pop", -- unlit windows that light up now and then: { cube, along, up, per second }
		-- the signal mast on cube `on`'s top (band 100): a mast `size`, arms { width, bottom above the mast's foot } `arm`
		-- tall (X) and deep (Y) (bands 102, 108, 112), a `lamp`-stud amber lamp on each arm's top at its two ends, a
		-- `beacon` on the mast's top (band 116 to 118) flashing `beaconBlink` times a second
		mast = { on = 5, size = Vector3.new(4, 16, 4), arms = { { 32, 2 }, { 22, 8 }, { 12, 12 } }, arm = Vector2.new(2, 2), lamp = 2, beacon = 2, beaconBlink = 0.7, color = "signalAmber" },
		dishOn = 7, dishMast = Vector3.new(2, 4, 2), dish = { Vector3.new(8, 1, 8), Vector3.new(5, 1, 5), Vector3.new(3, 1, 3) }, dishTilt = 40, horn = Vector3.new(1, 3, 1), tip = 1,
		antennaOn = 2, antenna = Vector3.new(2, 12, 2), antennaBars = { { Vector3.new(6, 1, 1), 5 }, { Vector3.new(4, 1, 1), 9 } }, -- { size, height above the antenna's foot }
		-- its amber pool: the bulb on a short bracket (B.bracket) out of cube `cube`'s pit face, `up` over the face's middle
		-- (between that cube's two window clusters)
		light = { range = 24, brightness = 1.2, cube = 3, up = 5, color = Color3.fromRGB(255, 176, 96) },
	},
	-- The Drone Dock (B04-01): an open tower in the heroes' light colour (round 1's frame was 12) with its floors and its
	-- deep landing shelves on alternating sides in that colour too, and on top a wide pad (band 102 to 104) with three
	-- drones parked on it and amber landing lights at its corners (its one accent), a mast and a beacon: the Dock's marker
	-- in the top floor's strip (B04-02). The side shelves reach 26 studs either side: 52 wide (first pass: 40). In the W
	-- bottom raised view its silhouette fills 16% of the frame width, 15.6% by the review's measure (40 wide: 12%).
	dock = {
		angle = 252, ring = 108,
		frame = 20, post = 2, height = 52, -- four corner posts this far apart (outside to outside), this tall: the pad's top
		floors = { 14, 28, 40 }, floor = 2, -- open floors: their tops above the rooftop
		pad = Vector3.new(32, 2, 32), padLight = Vector3.new(1.4, 0.4, 1.4), -- the pad from ring 92 to 124, 3 short of the deck's lip
		padDrones = { { -8, 7, 180, 1.2 }, { 8, 7, 180, 1.2 }, { 0, -8, 90, 1.2 } }, -- { studs along, towards the pit, yaw, scale } on the pad
		shelves = { { 12, 0 }, { 26, 90 }, { 40, 270 } }, -- { top above the rooftop, side: 0 towards the pit, 90 clockwise, 270 counter-clockwise }
		shelf = Vector3.new(12, 2, 16), bracket = Vector3.new(2, 2, 8), -- a shelf 16 deep on a beam under its inner half
		edgeLight = Vector3.new(12, 0.6, 0.6), -- an amber line on each shelf's outer edge
		mast = Vector3.new(2, 6, 2), beacon = 2,
		drones = { { 1, 0, 180 }, { 2, 3, 90 } }, -- { shelf, studs above it, yaw in the shelf's frame }: one parked, one lifting off (it gets the wash); both face the pit
		light = { range = 24, brightness = 1.2, under = 3 }, -- its bulb under this floor's pit edge
	},
	-- Fix round 3 (rule 1, W): the dock crane, the compass piece W: a near-white tower crane on the rooftops at 275 degrees
	-- whose jib reaches counter-clockwise towards the Drone Dock and lowers a drone towards the RoofPad at 266 (a mast of
	-- four corner posts with tie frames, a turntable, a tower head with a lamp, a cab, a truss jib with a lamp at its tip,
	-- a counter-jib and its weight, a trolley and a hook); amber lamps, the lightest solid in the strip, a T on the
	-- skyline. The compass piece is the crane's top in the strip: the mast's top `head` studs and everything over them
	-- (Element "compass"); the mast below is a hero part, the hook's cable and its drone are not tagged (they hang below
	-- the top floor's sightline). Computed: 90% of the compass parts seen from the top floor (BandTests' head eye), 21
	-- studs tall (band 98 to 119) and 40 wide in the strip, 20 x 10 degrees from the top floor's eye at the pit centre;
	-- bounding box centred 1.2 degrees past west (area centre 2.6). After the build's review: the RoofScreens group's vent
	-- and battery stood where the crane stands (they are gone), the foot is 8 wide (the group's left screen post is 0.7
	-- clear), every bar of the jib is 2 studs (poles are 2 wide), and the crane is white, not green (Crystal Falls' hue).
	crane = {
		angle = 275, ring = 116, -- 5 degrees clockwise of the RoofPad group at 266 (its antenna 3.8 clear), 5 studs from light strip 4's rooftop run at 280
		foot = Vector3.new(8, 4, 8), -- a block on the rooftop under the mast
		mast = 8, post = 2, height = 52, head = 8, -- four corner posts (8 outside to outside) from the foot to `height` over the rooftop (band 104); their top `head` studs are separate parts (the compass piece's)
		ties = 8, tie = 2, -- a square frame of ties round the mast every `ties` studs over the foot, under the head (an open lattice)
		turntable = Vector3.new(10, 2, 10), -- on the mast (band 104 to 106) ...
		tower = Vector3.new(4, 12, 4), topLamp = Vector3.new(2, 1, 2), -- ... the tower head on it, the jibs on its sides (band 106 to 118), an amber lamp on top (to band 119)
		cab = Vector3.new(6, 4, 4), window = Vector3.new(4, 2, 0.4), -- the cab on the turntable against the tower head's pit face, a window towards the pit
		jib = { length = 24, low = 2, depth = 8, chord = 2, width = 2, every = 6, strut = 2 }, -- a truss counter-clockwise from the tower head: chords `chord` thick and `width` deep, `depth` tall overall, the lower one `low` over the turntable (band 108 to 116); a strut every `every` studs
		lamp = Vector3.new(2, 2, 2), -- the amber lamp at the jib's tip, between its chords
		counter = { length = 10, beam = Vector2.new(2, 2), low = 6, weight = Vector3.new(4, 6, 4) }, -- the counter-jib clockwise (its beam `low` over the turntable: band 112 to 114), the weight under its end
		hook = { at = 20, trolley = Vector3.new(3, 1, 3), cable = 1, block = Vector3.new(2, 2, 2), load = "Drone", scale = 1.2, bottom = 32 }, -- the trolley `at` studs out along the jib; the hook lowers a kit drone (its skids at band 84) towards the RoofPad
		color = "craneWhite", accent = "windowNeon", blink = { 1.6, 0.8, { 0.25, 0.4 }, "pop" }, -- the tip lamp's blink { size, per second, lifetime, colour }
	},
	-- Fix round 3 (rule 1, N): the Arrival's tower, the compass piece N: a stepped tower in the heroes' blue with a dense
	-- grid of amber windows in the fronts' patterns (one window of a cell off with the fronts' chance, by the seed), our
	-- strong tile on its pit faces and a cyan spire, on the skyline deck beside the landing: its lowest tier centred
	-- 11.8 degrees clockwise of north, its near edge 12.7 studs along the north wall, by the deck's edge at 15 (the far
	-- tower at 12 gave way). From the top_level camera the landing fills 11.4 degrees either side of north: the
	-- near-right hang post at 10.4 degrees, the right name plate to 10.9 (band 113 to 119), the right column's beam at
	-- 10.8 to 12.1. After the build's review the upper tiers step clockwise (`shift`) so the spire stands at 14.8 degrees
	-- from the pit centre, 13.6 from the camera, clear of all three, and the lowest tier is 28 wide (26 measured 10.1
	-- degrees from the camera, at the edge of rule 1's 10). Computed: all of it seen by BandTests' head eye; from the
	-- top_level camera, with the landing's posts, plates, rails, deck and (a quarter opaque) beams in the way, 74% of its
	-- pit faces clear and all of the spire (54% and 19% before the shift), the part seen 11.1 x 7.0 degrees; 18 studs
	-- tall (band 100 to 118) and 28 wide in the strip, 12.1 x 7.7 degrees from the top floor's eye at the pit centre. Its
	-- bounding box is centred at 11.8 degrees, the middle of its area at 13.0. Lit at most 15% (glowShares' measure, with
	-- no window off).
	spire = {
		angle = 11.8, front = 129.5, -- its lowest tier's pit face, just behind the deck's lip line (ring 126.4 to 129); every tier centred in depth on the lowest one's middle, so each steps back
		tiers = { Vector3.new(28, 4, 12), Vector3.new(14, 6, 10), Vector3.new(10, 4, 8), Vector3.new(6, 2, 6) }, -- bottom first: band 100 to 116
		shift = { 0, 4, 6, 7 }, -- each tier's middle, studs clockwise of the lowest one's (the spire stands on the top tier's middle)
		tip = Vector3.new(2, 2, 2), -- the lit spire, band 116 to 118
		windows = { -- { tier, pattern (one of facade.patterns), cells: their middles, studs along from the tier's middle }: amber, each cell centred on its tier's height
			{ 1, 2, { -6, 6 } }, { 2, 3, { -3.5, 3.5 } }, { 3, 2, { 0 } },
		},
		color = "heroBody", spireColor = "traceNeon", blink = { 2, 0.5, { 0.4, 0.6 }, "glow" }, -- the spire's blink { size, per second, lifetime, colour }
	},
	-- The Screen Gate (B04-01): two pylons in the heroes' light colour joined by a header (band 104 to 108), and between them
	-- a screen that fills the opening (it read as the wall lit cyan): big lit squares in cyan Neon (its one accent)
	-- showing two chevrons pointing down at the pit and the dim top of a third one under them. Capped towers with cyan
	-- beacons and the screen's top row rise into the top floor's strip (B04-02). 58 wide over its caps (first pass: 50):
	-- 30% of the W bottom raised view's frame width (it stands 40 degrees off that view's axis), 19.7% by the review's
	-- measure. Lit: about 12% of its pit-facing area. Deviation (the review asked for it, B04-01): the screen fills the
	-- opening, so the shape language's "arch you can see through" no longer holds for the Gate.
	gate = {
		angle = 310, ring = 112,
		pylon = Vector3.new(8, 52, 8), pylonSide = 24, foot = Vector3.new(10, 2, 10),
		header = Vector3.new(56, 4, 8),
		cap = Vector3.new(10, 4, 10), antenna = Vector3.new(2, 4, 2), beacon = 2, -- on each pylon over the header: band 108 to 118
		screen = Vector3.new(40, 48, 1), screenAt = 4, inset = 2, -- the screen's bottom above the rooftop (band 56 to 104); set back from the pylons' pit faces
		cell = 4, pixel = Vector3.new(3.6, 3.6, 0.4),
		picture = { -- lit cells { column, row from the top } of a 10 x 12 grid: two chevrons, five rows each
			{ 1, 1 }, { 2, 1 }, { 9, 1 }, { 10, 1 }, { 2, 2 }, { 3, 2 }, { 8, 2 }, { 9, 2 }, { 3, 3 }, { 4, 3 }, { 7, 3 }, { 8, 3 }, { 4, 4 }, { 5, 4 }, { 6, 4 }, { 7, 4 }, { 5, 5 }, { 6, 5 },
			{ 1, 6 }, { 2, 6 }, { 9, 6 }, { 10, 6 }, { 2, 7 }, { 3, 7 }, { 8, 7 }, { 9, 7 }, { 3, 8 }, { 4, 8 }, { 7, 8 }, { 8, 8 }, { 4, 9 }, { 5, 9 }, { 6, 9 }, { 7, 9 }, { 5, 10 }, { 6, 10 },
		},
		trail = { { 1, 11 }, { 2, 11 }, { 9, 11 }, { 10, 11 }, { 2, 12 }, { 3, 12 }, { 8, 12 }, { 9, 12 } }, -- the dim third chevron's top rows
		blink = { { 5, 10, 0.5 }, { 6, 10, 0.8 } }, blinkSize = 3.8, blinkColor = "glow", blinkLife = { 0.4, 0.6 }, -- { column, row, per second }: the lower chevron's tip
		light = { range = 24, brightness = 1.2 }, -- its bulb under the header's pit edge: the cyan pool under the lintel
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
		light = { range = 20, brightness = 1.2 }, -- B04-08: a cyan pool at the collector that lights the wall round the fall, its bulb on the basin's pit-side rim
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
	-- The caps' edges (Biome04's ledges(); B04-03, XB-01, XB-06): on every cap a Neon cyan line over its lip (capLip wide)
	-- and over the lit layer of its pit face above the ledgeShade band, `proud` in front of the face and `up` over the
	-- top (on the street, the pit edge, `up` thick on the lip only: nothing stands in front of ring 64).
	ledge = { color = "traceNeon", proud = 0.6, up = 0.2 },
	-- Towers of the machine city: one front on the street's wall (ring 96), one on the rooftops' wall (ring 128) and a
	-- top on the skyline deck, at the same angle, so each reads as one building stepping back through three levels.
	-- B04-05: window clusters on both fronts, a pair of windows and a cyan corner line on the top, varied crowns.
	-- Fix round 3: T4 (267) lost its top, which stood behind the dock crane in the top floor's west look; its two fronts
	-- are low fronts now (the last two rows of `fronts`). The tower at 343 is the fourth in this list now; `beacons` and
	-- `towerLight` name towers 1 and 3, as before.
	towers = { -- { angle, width, street front height, rooftop front height, top size, antenna height (the antenna crown), lit edge (-1 left, 1 right), crown, { clusters asked for on the street front, on the rooftop front } }
		{ 62, 16, 44, 36, Vector3.new(12, 10, 12), 0, -1, "steps", { 4, 3 } },
		{ 104, 12, 36, 44, Vector3.new(10, 12, 10), 0, 1, "dish", { 2, 3 } },
		{ 238, 14, 40, 40, Vector3.new(12, 8, 12), 6, -1, "antenna", { 3, 3 } },
		{ 343, 12, 40, 40, Vector3.new(10, 8, 10), 0, -1, "steps", { 3, 3 } },
	},
	crowns = { -- on a tower top's cap; every crown stays at least a stud under the ceiling
		antenna = {}, -- an antenna as tall as the tower's own, an amber beacon on it (facade.antenna, facade.beacon)
		steps = { steps = { Vector3.new(8, 2, 8), Vector3.new(4, 2, 4) }, beacon = 2 }, -- two stepped slabs and an amber beacon
		dish = { neck = Vector3.new(2, 2, 2), slabs = { Vector3.new(6, 1, 6), Vector3.new(4, 1, 4) }, tilt = 40, tip = 1 }, -- a dish turned towards the pit, an amber tip
		spire = { steps = { Vector3.new(4, 2, 4), Vector3.new(2, 2, 2) }, tip = 2 }, -- a tapering mast (on the 2-stud grid), a cyan tip (no tower uses it since fix round 3)
	},
	-- B04-08: an amber pool on this tower's street front among its window clusters: the bulb on a short bracket out of the
	-- front's face, `up` over its foot, between the clusters' two columns
	towerLight = { tower = 1, up = 24, range = 18, brightness = 1, color = Color3.fromRGB(255, 176, 96) },
	-- FIX2 lesson 4 (nothing in mid-air): a light that pools on a face sits on a short bracket, an arm `arm` studs square
	-- that holds its bulb `reach` studs out from the face; every other bulb sits on a face or under a ledge
	bracket = { arm = 1, reach = 3 },
	-- A front: a slab `proud` thick with our strong tile and a cornice; window clusters (B04-11: 2 x 2 amber windows
	-- `clusterGap` apart, so they read on a phone) on a grid `clusterEvery` apart from `clusterFirst`, a row only while a
	-- cluster stays `headroom` under the top, as many as asked but never so many that the front's glow (with its edge
	-- line) passes `glowCap`; one lit `edge` line. A tower's top stands `topBack` behind the deck's edge with a cap
	-- `topCap.inset` smaller, a window pair and a `topEdge`-wide corner line.
	-- Fix round 3 (W5: "the yellow windows are all the same pattern"): each lit cell of a front takes one of three
	-- `patterns`, picked by the seed: a 2 x 2 block, a row of three, two tall windows ({ window size, the windows' middles
	-- from the cell's middle }; none lights more than the 2 x 2 block's 16 square studs, so the glow cap holds). In a lit
	-- cell one window is off (glass) with the chance `offChance`. After its lit cells a front takes `dark.lit` cells (it
	-- has lit ones) or `dark.unlit` cells (a dark front in a gap) with every window off, from the same checkerboard colour,
	-- so no two cells touch; the dark fronts read as buildings with their lights out, not as bare slabs. The tower tops'
	-- window pair and the far city's lit slots take a pattern too wherever one fits (the far city's small steps mostly
	-- keep their single window), and the Arrival's tower is windowed with them: the top floor sees all three.
	facade = { proud = 2, cornice = Vector3.new(1, 1, 2.6), edge = Vector3.new(1, 0, 0.4), topEdge = 0.6,
		window = Vector3.new(2, 2, 0.4), clusterGap = 1, clusterEvery = 8, clusterFirst = 6, headroom = 1, glowCap = 1 / 6,
		topBack = 2, topCap = { inset = 2, height = 1 }, beacon = 2, antenna = 2, glowGap = 16, -- glowGap: two glow lines on one wall at least this far apart ("two tiles", asserted)
		patterns = {
			{ size = Vector3.new(2, 2, 0.4), at = { Vector2.new(-1.5, -1.5), Vector2.new(1.5, -1.5), Vector2.new(-1.5, 1.5), Vector2.new(1.5, 1.5) } }, -- a 2 x 2 block (round 2's only pattern)
			{ size = Vector3.new(2, 2, 0.4), at = { Vector2.new(-3, 0), Vector2.new(0, 0), Vector2.new(3, 0) } }, -- a row of three, as wide as a cell
			{ size = Vector3.new(2, 4, 0.4), at = { Vector2.new(-1.5, 0), Vector2.new(1.5, 0) } }, -- two tall windows
		},
		offChance = 0.4, dark = { lit = 1, unlit = 2 } },
	beacons = { 1, 3 }, -- the towers whose beacons blink
	-- The city on the walls between the towers: low fronts, the same look as a tower front, no top. { angle, wall (1 =
	-- ring 96, foot the street; 2 = ring 128, foot the rooftops), width, height above the wall's foot, window clusters
	-- asked for, edge line side (-1 left, 1 right; only where no glow line lies within 16 studs) }. Each stays on one flat
	-- side of the 24-gon, 1 stud clear of every other wall piece. Lit only inside the five places; none behind the Reactor.
	-- One moved against the spec: the dark front at 205.2 on ring 128 -> 207.8 (strip 3's run down the ring-128 cliff).
	-- B04-13: the two fronts at -4.2 and 1.2 on ring 128 gave way to the arrival front.
	-- Fix round 3: the last two are T4's fronts (it lost its top to the dock crane); their edge line (right) is 16.3 studs
	-- from light strip 4's on ring 96 and 23.5 on ring 128, so the asserted 16-stud rule holds.
	fronts = {
		{ -3.1, 1, 12, 28, 2, -1 }, { 4.1, 1, 8, 16, 1 }, { 12.8, 1, 16, 36, 2, 1 }, { 72.2, 1, 12, 20, 2, -1 }, { 85.7, 1, 8, 12, 1 }, { 92.9, 1, 12, 32, 2, 1 },
		{ 115.5, 1, 8, 24, 1 }, { 122.6, 1, 8, 40, 0 }, { 130.7, 1, 8, 28, 0 }, { 146.3, 1, 8, 16, 0 }, { 205.5, 1, 8, 36, 0 }, { 251, 1, 8, 20, 1 },
		{ 258.2, 1, 8, 12, 1 }, { 274.7, 1, 8, 32, 0 }, { 283.9, 1, 8, 24, 0 }, { 289.8, 1, 8, 40, 1 }, { 295.7, 1, 8, 28, 1 }, { 302.9, 1, 8, 16, 1 },
		{ 311.6, 1, 12, 36, 2, 1 }, { 327.2, 1, 12, 20, 0 },
		{ 11.5, 2, 16, 32, 2, -1 }, { 19.1, 2, 12, 20, 2, -1 }, { 24.9, 2, 8, 24, 1 }, { 35.4, 2, 8, 36, 1 },
		{ 54.7, 2, 8, 16, 0 }, { 71.9, 2, 16, 28, 2, -1 }, { 79.5, 2, 12, 40, 2, -1 }, { 85.4, 2, 8, 12, 1 }, { 90.7, 2, 12, 32, 2, 1 }, { 109.6, 2, 8, 20, 1 },
		{ 114.9, 2, 8, 24, 1 }, { 130.4, 2, 8, 36, 0 }, { 145.6, 2, 12, 16, 0 }, { 207.8, 2, 8, 28, 0 }, { 219.9, 2, 8, 40, 0 }, { 244.3, 2, 8, 12, 1 },
		{ 250.6, 2, 12, 32, 2, 1 }, { 257.8, 2, 8, 20, 1 }, { 273.3, 2, 12, 24, 0 }, { 283.6, 2, 8, 36, 0 }, { 296.5, 2, 16, 16, 2 }, { 304.1, 2, 12, 28, 2, -1 },
		{ 309.9, 2, 8, 40, 1 }, { 315.3, 2, 12, 12, 2 }, { 325.6, 2, 12, 32, 0 }, { 348.6, 2, 8, 20, 1 },
		{ 267, 1, 12, 44, 3, 1 }, { 267, 2, 12, 32, 2, 1 },
	},
	-- B04-13: what the landing's back rail looks over (the arriving player saw plain checker wall): a lit front on the
	-- rooftops' wall right behind the deck, 28 x 40, four amber window clusters, a screen with a cyan paw (the game's
	-- animals), an edge line (checked like a low front's), an amber light pool; ArrivalPad parks a drone in front of it.
	arrival = {
		angle = 0, wall = 2, width = 28, height = 40, edge = -1,
		clusters = { { -8, 8 }, { 8, 8 }, { -8, 36 }, { 8, 36 } }, -- { studs along, up }: the clusters' middles
		screen = { at = Vector2.new(0, 26), frame = Vector3.new(16, 14, 0.6), size = Vector3.new(14, 12, 0.4), cell = 2, pixel = Vector3.new(1.8, 1.8, 0.4), cols = 6, rows = 5,
			picture = { { 2, 1 }, { 5, 1 }, { 1, 2 }, { 6, 2 }, { 3, 3 }, { 4, 3 }, { 2, 4 }, { 3, 4 }, { 4, 4 }, { 5, 4 }, { 3, 5 }, { 4, 5 } } }, -- four toes and a pad, { column, row from the top }; 2-stud cells
		light = { range = 18, brightness = 1.2, color = Color3.fromRGB(255, 176, 96) }, -- its bulb under the screen frame's bottom edge, against the front
	},
	alcoves = { -- { angle, wall (1 = ring 96, foot the street; 2 = ring 128, foot the rooftops; 3 = ring 160, foot the deck), ledge above its foot }
		{ 41, 1, 6 }, { 224, 1, 30 }, { 44, 2, 6 }, { 122, 2, 30 }, { 226, 2, 18 }, { 289, 2, 18 }, { 139, 3, 8 }, { 326, 3, 8 },
	},
	alcove = { recess = Vector3.new(8, 7, 0.6), ledge = Vector3.new(9.4, 1, 3.2), arch = Vector3.new(9.4, 1.4, 1), spot = Vector3.new(3, 0.3, 3), archColor = "metalLight", spotColor = "pop",
		lamp = Vector3.new(4, 0.6, 0.4), -- an amber lamp under each arch (Biome04's, not Biome.alcove's)
		deckFront = Vector3.new(14, 16, 2) }, -- on the backdrop an alcove sits in a building front on the deck (with a facade cornice), not in the far city's sky
	-- Fix round 3 (rule 2, W5: "large flat navy wall areas"): three machine groups mounted on the bare walls, each one big
	-- piece, two middle and two small (a pump bay and a cooler bay either side of the Reactor in the south looks, a power
	-- bay in the north's), standing on the wall's floor. Rows as the kit's ({ name, size x, y, z, along, bottom above the
	-- wall's foot, its middle out from the wall's face, colour, flags }), in a frame on the wall's face (+Z towards the
	-- pit). Bodies in the Reactor's mid blue-grey (a clear step over the wall), pipes and conduits in metalLight (lit
	-- lines routed at right angles), one or two Neon pips each. `width` is what fits() checks on the wall's flat side:
	-- twice the farthest reach of a row from the group's middle.
	wallSets = {
		PumpBay = { width = 14.4, rows = { -- a pump tank (big), a pipe loop out of its top and down into the floor, a control panel (middle), a valve and a junction box (small); its bands reach 7.2 out
			{ "Tank", 8, 12, 6, -3, 0, 3, "reactor" }, { "Band", 8.4, 1, 6.2, -3, 3, 3.1, "metalDark" }, { "Band", 8.4, 1, 6.2, -3, 8, 3.1, "metalDark" },
			{ "Cap", 6, 1, 5, -3, 12, 2.5, "metalDark" }, { "Gauge", 2, 2, 0.4, -3, 5, 6.2, "metalLight" }, { "Needle", 1, 1, 0.2, -3, 5.5, 6.5, "windowNeon", { neon = true } },
			{ "Riser", 2, 5, 2, -3, 13, 3, "metalLight" }, { "Elbow", 3, 3, 3, -3, 18, 3, "metalDark" }, { "Run", 5, 2, 2, 1, 18.5, 3, "metalLight" },
			{ "Elbow", 3, 3, 3, 5, 18, 3, "metalDark" }, { "Drop", 2, 18, 2, 5, 0, 3, "metalLight" },
			{ "Panel", 4, 5, 1, 1, 22, 0.5, "metalDark" }, { "Button", 1, 1, 0.4, 0, 24, 1.2, "traceNeon", { neon = true } }, { "Button", 1, 1, 0.4, 2, 24, 1.2, "windowNeon", { neon = true } },
			{ "Valve", 3, 1, 3, 5, 9, 3, "metalDark" }, { "Box", 3, 3, 1.5, -5.5, 15, 0.75, "vend" }, { "Pip", 1, 1, 0.2, -5.5, 16, 1.6, "traceNeon", { neon = true } },
		} },
		CoolerBay = { width = 16, rows = { -- a cooling unit with a fan behind its grille (big), a duct and hood from its top, a breaker panel (middle), two junction boxes (small)
			{ "Cooler", 12, 12, 5, -2, 0, 2.5, "reactor" }, { "Grille", 10, 9, 0.4, -2, 1, 5.2, "glass" },
			{ "Blade", 8, 1.2, 0.4, -2, 4.9, 5.6, "metalLight" }, { "Blade", 1.2, 8, 0.4, -2, 1.5, 5.6, "metalLight" }, { "Hub", 2, 2, 0.4, -2, 4.5, 6, "metalDark" },
			{ "Status", 1, 1, 0.2, 2.5, 10.6, 5.1, "traceNeon", { neon = true } },
			{ "Duct", 4, 8, 3, -2, 12, 1.5, "metalLight" }, { "Hood", 6, 2, 4, -2, 20, 2, "metalDark" },
			{ "Breaker", 4, 8, 1.2, 6, 2, 0.6, "metalDark" }, { "Switch", 1, 2, 0.4, 5, 6, 1.4, "metalLight" }, { "Switch", 1, 2, 0.4, 7, 6, 1.4, "metalLight" },
			{ "Bar", 2.4, 0.6, 0.2, 6, 3.5, 1.3, "windowNeon", { neon = true } },
			{ "Conduit", 1, 3, 1, 6, 10, 0.5, "metalLight" }, { "Box", 3, 3, 1.5, 6, 13, 0.75, "vend" }, { "Pip", 1, 1, 0.2, 6, 14, 1.6, "traceNeon", { neon = true } },
			{ "Box", 3, 3, 1.5, -6.5, 15, 0.75, "vend" },
		} },
		PowerBay = { width = 16, rows = { -- a transformer with fins and insulators (big), a conduit up to a junction box, a meter panel (middle), a switch box and a plate (small)
			{ "Transformer", 10, 10, 6, -3, 0, 3, "reactor" },
			{ "Fin", 1, 8, 1, -6.5, 1, 6.5, "metalDark" }, { "Fin", 1, 8, 1, -4, 1, 6.5, "metalDark" }, { "Fin", 1, 8, 1, -1.5, 1, 6.5, "metalDark" },
			{ "Insulator", 2, 3, 2, -6, 10, 3, "cableB" }, { "Insulator", 2, 3, 2, -3, 10, 3, "cableB" }, { "Insulator", 2, 3, 2, 0, 10, 3, "cableB" },
			{ "Warning", 2, 2, 0.2, 1, 7, 6.1, "windowNeon", { neon = true } },
			{ "Conduit", 2, 16, 1.5, 4, 0, 0.75, "metalLight" }, { "Junction", 4, 4, 2, 4, 16, 1, "vend" }, { "Pip", 1, 1, 0.2, 4, 18, 2.1, "traceNeon", { neon = true } },
			{ "Meter", 6, 5, 1, -3, 15, 0.5, "metalDark" }, { "Bar", 4, 0.6, 0.2, -3, 17, 1.1, "traceNeon", { neon = true } },
			{ "Box", 2.5, 2.5, 1.5, 6.75, 3, 0.75, "vend" }, { "Plate", 2.5, 1.5, 0.2, 6.75, 8, 0.1, "metalLight" },
		} },
	},
	wallGroups = { -- { set, angle, wall (1 = ring 96, its foot the street; 2 = ring 128, its foot the rooftops) }: each on one flat side, 1 stud or more clear of the next wall piece
		{ "PumpBay", 197.5, 1 }, -- right of the Reactor in the south looks (side 195, along -2.8 to 11.2; the front at 205.5 is on the next side); the Reactor's right light post stands in front of it from the bottom floor
		{ "CoolerBay", 153.5, 2 }, -- left of the Reactor, on the rooftops' wall (side 150, along -0.2 to 15.8; the front at 145.6 ends at -3.9)
		{ "PowerBay", 333, 2 }, -- the north looks' left, between the dark front at 325.6 (it ends at along -3.9) and T5 (side 330, along -1.3 to 14.7)
	},
	-- B04-10: amber lamps on the deck's four hang posts, `up` over the deck (over the rail): a collar round each back post;
	-- each near post stands against a light column's beam (along 15), so its lamp sits on the post's notch side
	landingDress = { collar = Vector3.new(2.4, 1, 2.4), lamp = Vector3.new(1, 1, 1.6), up = 6 },
	-- The circuit-board ceiling: teal boards (one L of glow trace each), glow traces on the slab from seven of them to
	-- the trim, and short cable bundles hanging from them (B04-12: their plugs 8 or more above the deck), in three
	-- clusters over the places; none over the landing, none within 20 studs of the Ring Reactor.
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
	bundles = { -- { angle, ring, kind }: each hangs from a board (B04-12: five, was seven), its clamp clear of the board's L
		-- fix round 3: the one at 268 hung in front of the dock crane's tower head in the top floor's west look; four now
		{ 64, 80, "C" }, { 122, 80, "B" },
		{ 232, 80, "C" },
		{ 294, 80, "D" },
	},
	bundle = {
		clamp = Vector3.new(8, 2, 4), plug = Vector3.new(2.4, 2, 2.4), tip = Vector3.new(1, 0.6, 1), tips = { "traceNeon", "windowNeon" }, -- a lit tip under each plug, by turns
		kinds = { -- cables: { length under the clamp (6 at most: the plug's tip at band 108.4 or more), studs along, studs towards the pit, side, colour }; loop: { down, across, side, colour, studs along, studs towards the pit }
			A = { cables = { { 4, -2, 0, 2, "cableA" }, { 6, 1.5, 0.5, 2, "cableB" }, { 3, 0, -1.5, 1.6, "cableC" } } },
			B = { cables = { { 6, -2.5, 0, 2, "cableA" }, { 4, 2.5, 0, 2, "cableC" } }, loop = { 5, 6, 1.6, "cableB", 0, 1.8 } },
			C = { cables = { { 6, -3, 0, 2, "cableA" }, { 4, -1, 1, 1.6, "cableB" }, { 2, 1, -1, 2, "cableC" }, { 5, 3, 0, 1.6, "cableA" } } },
			D = { clamp = Vector3.new(12, 2, 4), cables = { { 6, -4, 0, 2, "cableA" }, { 3, -2, 1, 1.6, "cableB" }, { 5, 0, -1, 2, "cableC" }, { 2, 2, 1, 1.6, "cableA" }, { 4, 4, 0, 2, "cableB" } } },
		},
	},
	-- Hung under the ceiling (B04-12): fewer, larger pieces, level, each on a visible cable from the ceiling or the board
	-- over it, their lowest points 8 or more above the deck (band 108), clear of every board (checked offline): three
	-- drones (8.6 studs), three 8 to 10-stud hoops, two 4-stud cubes; with the bundles 13 hung pieces (the first pass
	-- had 15 with hoops of 6 to 8, round 1 had 16). Fix round 3: 12 (four bundles), and the Reactor's top ring.
	hang = { cable = 1, color = "cableB" },
	drones = { -- { angle, ring, bottom above the band's bottom, yaw in the frame (180 faces the pit), scale }
		{ 40, 78, 109, 180, 1 }, -- the Arrival
		{ 72, 82, 109, 180, 1 }, -- Server Row
		{ 222, 86, 109, 180, 1 }, -- the Drone Dock
	},
	hoops = { { 250, 86, 118, 10 }, { 247, 79, 118, 10 }, { 244, 72, 118, 8 } }, -- { angle, ring, top, outer size }: frames out of the Drone Dock towards the pit on 2-stud cables, bottoms at band 108 and 110
	hoop = { bar = 2, lit = 0.6, depth = 1 }, -- a drone-coloured frame (1.4 wide) round a Neon inner edge (B04-12)
	cubes = { { 100, 76, 108, 4 }, { 114, 74, 108, 4 } }, -- { angle, ring, bottom, side }: lit server cubes over Server Row, level (fix round 3: the first moved from 92, in front of the signal mast's right arm, to 100)
	cube = { belt = 0.6, beltOver = 0.2, plate = Vector3.new(30, 1, 14), -- the sparkle plate sits at the cubes' middle
		sparkle = { rate = 3, lifetime = { 1.5, 2.5 }, speed = { 0.5, 1.5 }, size = { 1.2, 0.4 }, sizeJitter = 0.17, transparency = { 0, 0.3 }, fade = 0.2, spread = 180, spin = 120, emission = 1, colors = { "glow", "pop" } } },
	motes = { angles = { 84, 252, 310 }, ring = 80, plate = Vector3.new(40, 1, 24), above = 4,
		rate = 3, lifetime = { 8, 12 }, speed = { 1.5, 3 }, size = { 1.6, 0.8 }, sizeJitter = 0.19, transparency = { 0.1, 0.5 }, fade = 0.2, spread = 50, accel = Vector3.new(0, 0.4, 0), spin = 25, turn = { -15, 15 }, emission = 1, colors = { "glow", "glow" } }, -- at most 65 studs: band 73
	-- A blink: a light that turns on and off without a script, as a particle that does not move and lives a moment, on
	-- its own unseen host cube at the light's centre (an emitter spawns over its host's whole box).
	blink = { lifetime = { 0.35, 0.6 }, speed = { 0, 0 }, transparency = { 0, 0.15 }, fade = 0.12, spread = 0, spin = 0, turn = { 0, 0 }, emission = 1 },
	blinkHost = 0.2,
	blinks = { drone = { 2, { 1, 1.3, 1.1 }, { 0.15, 0.25 }, { "glow", "pop", "glow" } }, dock = { 2.4, 0.7, { 0.25, 0.4 }, "pop" }, tower = { 2, { 0.6, 1.1 }, { 0.25, 0.4 }, "pop" } }, -- { size, rate(s), lifetime, colour key(s) }: one rate and colour per drone
	wash = { rate = 4, lifetime = { 1.5, 2.5 }, speed = { 2, 4 }, size = { 1.4, 0.6 }, sizeJitter = 0.14, transparency = { 0.2, 0.6 }, fade = 0.1, spread = 30, spin = 30, turn = { -20, 20 }, emission = 0.6, colors = { "glow", "glow" } },
	-- Props on the terraces, as story groups (3 or 5 items): { kit model, studs along the ring, studs outward, yaw, scale }.
	-- A kit model's pivot is the middle of its bounding box (Art.prop), not its rows' origin: the LightPost's is 2.25
	-- towards its head, the PipeRun's (0.75, 1.5) off. B04-07: every place has its own groups (the E and W streets held the
	-- same cluster): a signal yard and the corner at Server Row, a repair bay at the Drone Dock, a screen yard and rooftop
	-- screens at the Screen Gate; B04-13: a parked drone in front of the arrival front.
	groups = {
		Corner = { { "VendingCube", 0, 2, 180, 1 }, { "LightPost", -7, -5, 180, 1 }, { "PackStack", 7, 3, 160, 1 }, { "BatteryCube", 13, -1, 180, 1 }, { "PipeRun", -12, 5, 180, 1 } },
		Kiosk = { { "VendingCube", -3, 1, 180, 1 }, { "VendingCube", 3, 1, 180, 1 }, { "LightPost", 9, -2, 180, 1 } },
		SignalYard = { { "CablePylon", -9, 2, 180, 1 }, { "CablePylon", 9, 3, 180, 1 }, { "Antenna", 0, 7, 0, 1.6 }, { "BatteryCube", -16, -2, 180, 1.2 }, { "PackStack", 16, 0, 160, 1 } },
		RepairBay = { { "Lift", 0, 4, 180, 1.2 }, { "HalfDrone", -11, 2, 180, 1.2 }, { "PartsRack", 11, 6, 180, 1 }, { "BatteryCube", -19, 0, 180, 1 }, { "PackStack", 20, 0, 200, 0.9 } },
		ScreenYard = { { "MonitorStack", 0, 4, 180, 1.4 }, { "ScreenSign", -10, 2, 180, 1.2 }, { "LightPost", 9, -3, 180, 1 }, { "BatteryCube", 14, 3, 180, 1 }, { "PackStack", -21, 4, 160, 0.9 } },
		RoofVents = { { "VentTall", -7, 3, 0, 1.2 }, { "VentTall", 5, 4, 90, 1 }, { "ScreenSign", 0, -3, 180, 1.2 }, { "Antenna", 11, 0, 0, 1.2 }, { "BatteryCube", -14, -2, 180, 1.4 } },
		-- at 284 its big screen sign stands over light strip 4's rooftop run (angle 280, along -8.4): the strip runs between its posts, 1.7 clear;
		-- fix round 3: its tall vent (along -19) stood where the dock crane stands and its battery went with it (three items, odd)
		RoofScreens = { { "ScreenSign", -8.4, 2, 180, 1.4 }, { "ScreenSign", 7, 3, 180, 1.2 }, { "Antenna", 16, 3, 0, 1.2 } },
		Pad = { { "RoofPad", 0, 2, 0, 1 }, { "PackStack", -10, 4, 180, 1 }, { "Antenna", 9, 4, 0, 1.2 } }, -- yaw 0: at 30 the pad reached ring 126.8, into the fronts
		ArrivalPad = { { "RoofPad", 0, 0, 0, 1.2 }, { "BatteryCube", -9, 2, 180, 1.2 }, { "Antenna", 9, 4, 0, 1.2 } },
		Dish = { { "SatelliteDish", 0, 2, 180, 1.4 }, { "VentBlock", -9, 5, 0, 1 }, { "PipeRun", 13, 2, 180, 1 } },
		SkyDish = { { "RoofBox", 0, 4, 180, 1 }, { "SatelliteDish", -9, 2, 180, 1.2 }, { "VentBlock", 9, 8, 90, 0.8 } }, -- one deck group per place
		SkyPad = { { "RoofPad", 0, 2, 0, 1 }, { "RoofBox", -11, 6, 180, 1 }, { "Antenna", 10, 6, 0, 1.2 } }, -- the parked drone the top floor sees
		SkySign = { { "RoofBox", 0, 4, 180, 1 }, { "ScreenSign", -9, 0, 180, 1.2 }, { "Antenna", 8, 7, 0, 1.2 } },
	},
	placements = { -- { group, angle, ring, terrace }: only at the five places; nothing under the landing (within 12.5 degrees of
		-- north on the street) and nothing in Reactor Square (160 to 200); rooftop groups at ring 118, where the middle floor sees over the lip.
		-- Moved for the wider heroes (every piece 1 stud or more clear, checked offline): RoofVents 66 -> 62 and Dish 104 ->
		-- 107 (the Signal Stack reaches 70 to 98 degrees), RoofScreens 290 -> 284 (the Screen Gate's left foot reaches 295.5)
		{ "Kiosk", 18, 80, 1 }, { "ArrivalPad", 0, 114, 2 }, -- the Arrival
		{ "SignalYard", 70, 80, 1 }, { "Corner", 98, 80, 1 }, { "RoofVents", 62, 118, 2 }, { "Dish", 107, 110, 2 }, { "SkyDish", 118, 146, 3 }, -- Server Row
		{ "RepairBay", 244, 80, 1 }, { "Pad", 238, 118, 2 }, { "Pad", 266, 118, 2 }, { "SkyPad", 226, 146, 3 }, -- the Drone Dock
		{ "ScreenYard", 300, 80, 1 }, { "RoofScreens", 284, 118, 2 }, { "SkySign", 316, 146, 3 }, -- the Screen Gate
	},
	roofPropParts = { "Body", "Box", "Screen", "Mast", "Pack" }, -- parts of terrace-2 group items tagged Element = "roofProp" (BandTests)
	animalSpots = { 42, 135, 210, 280 }, -- four more animal spots on the street, where the light strips end ...
	animalSpotOut = 68, -- ... this far from the pit's axis
	-- The far city on the backdrop: stepped tower outlines on the horizon band and rows of small amber windows. None behind the Reactor.
	-- Fix round 3: the one at 12 gave way to the Arrival's tower (it stood right behind it); the one at 92, behind the signal
	-- mast's right arm, moved to 96 (at 99 the hung cube at 100 covered it in the east look).
	far = {
		towers = { { 42, 8, 9 }, { 56, 12, 12 }, { 96, 6, 10 }, { 124, 10, 12 }, { 150, 8, 8 }, { 206, 12, 11 }, { 215, 8, 9 }, { 284, 10, 12 }, { 296, 6, 10 }, { 350, 8, 9 } }, -- { angle, width, height above the deck (12 at most: sky3 only) }
		steps = 2, shrink = 0.6, thickness = 1, gap = 0.1,
		window = Vector3.new(2, 2, 0.4), windowRows = { 3, 7 }, windowEvery = 6, -- every second slot lit (by slot, row and tower), only lit ones are built; a lit slot takes a window pattern where one fits its step, else this one window
	},
	texture = { square = "rbxasset://textures/particles/SquareParticle.png", smoke = "rbxasset://textures/particles/smoke_main.dds", sparkle = "rbxasset://textures/particles/sparkles_main.dds" },
}
