--!strict
-- Config.B02, Crystal Falls: biome 2's part of WorldConfig (its banner comment stays in WorldConfig.luau).
-- Moved out of WorldConfig.luau on 2026-12-01 (unchanged by the move itself; fix round 2 below then rewrote much of it):
-- a ModuleScript's Source holds at most 200,000 characters and WorldConfig reached 201,945 with four biomes.
-- WorldConfig requires this module as Config.B02.
-- Phase 3 fix round 2 (2026-12-01 evening; CP3 review findings B02-01 to B02-18 and XB-01, XB-06, XB-07, XB-08,
-- XB-13): no peach or tan anywhere (the orchid pastel replaces it, the landing deck is cool stone), calm checkered
-- terrace tops with a bright lip (BiomeBuild's shared keys capTop, capLip, capTopTile, ledgeShade, landingColors), a
-- darker, cooler far wall with crystal spires, falls from crystal spouts under the ceiling in two-tone stripes, a
-- fourth fall behind the landing, crown points and crystal stems on the Glimmer Crown, tapered crystal hangers in
-- eight clusters, faceted pillars with crystal tips, a bigger rough geode, a lavender arch with a crystal keystone,
-- veins, outcrops and trees on the lower cliff and terrace, a lit beacon seen from the rim, framed alcoves.
-- Fix round 2, after its code review: every part colour at relative luminance 0.07 or more (trimDark, geodeB, haze2,
-- ledge, recessGlow lifted; capTop so that the strong tile's dark square stays over the line too), a lighter slate
-- geode shell that stands 0.08 or more (Oklab) off both haze bands and the rock behind it, a calm trim stripe, a
-- cooler geode light, the far spires on the wall's face, the 108 alcove's frame under the shelf's cap, the arch,
-- geode, beacon, crown stems and crest and pillar tips on the 2-stud grid, and one `diamond` turn for every 45 degrees.
-- Phase 3 fix round 3 (2026-12-02; research/phase3/impl/FIX3_BRIEF.md, council cp3a_council_v001.md). Rule 1: four
-- compass pieces in the top floor's strip, each its own silhouette and colour (rendered under this band's cool light:
-- S purple, E green, W blue, N cyan): S the Glimmer Crown moved to 180, wider, brighter, with a crown's row of points
-- (`lead`); E a burst of mint crystals out of Geode Hall's top (`geode.burst`); W the Twin Falls Arch moved to 270,
-- raised so its opening shows in the strip, in pale ice-blue stone (`arch`); N the Crystal Wings beside the landing
-- (`compass`). Every part of each carries Element "compass" and its Direction. Rule 2: three crystal groups on the
-- bare wall bands (`wallGroups`). Thinned: the pillar at 287 and every pillar's two tallest leaning shards, three veins
-- ("bolts"), three alcove frames, every floating dragonfly, five of the eight hanging clusters, the outcrop at 218 and
-- four far spires. Moved for room: the third fall (195 to 210), the Grove (182 to 162), a Forest (174 to 150), a
-- Thicket (280 to 296). Revised after the world session's first build and its review (2026-12-02): wall group 3 at
-- 348, clear of the organ; the wings on two cables with a gem on each wing, rows on the 2-stud grid, led by aquaDark,
-- a dimmer light; the gate in this biome's ice family, out of Wafer Cliffs' candy blue; the burst led by mintDark.
-- Status: run in Studio 2026-12-02 (fix round 3 with its review's fixes: biome 2 rebuilt from this file by 08:38: 2,382 parts; every world check passes, self-test 7 of 7; compass pieces measured from the capture camera).
-- Fix round 3's first version was built by the world session on 2026-12-02 (2,376 parts, 2,854 instances, no error;
-- one prop overlap, the organ and wall group 3); this revision answers that build and its review.
-- Before it: run in Studio 2026-12-01 (fix round 2: biome 2 rebuilt from these values at 23:53; every world check passes).

return {
	index = 2,
	key = "CrystalFalls",
	name = "Crystal Falls",
	folder = "B02_CrystalFalls",
	seed = 202,
	strongTile = true, -- the strong tile, for a dark wall
	ceilingTile = true, -- the slab's underside gets our tile (CP2 review: a near-black ceiling read as a void)
	terraces = {
		{ floor = 0.4, inner = 64, outer = 128 }, -- (2026-12-19, flicker fix: was 0, its cap top shared the plane of the next biome's ceiling slab and z-fought; 0.4 as in B05-B10) (2026-12-05, Max's floor edge: was 8; on the level line, so the stop's dirt covers it or it stands as a wall, see gen/FloorEdges.luau) wide lower terrace: glowing pools, a meadow, crystal clusters
		{ floor = 42.667, inner = 128, outer = 160 }, -- (2026-12-05, Max's floor edge: was 64, a low curb ring at level II stops +56.3 to +63.3. On the level line +42.667, so every level II stop's dirt covers it and from level III it stands as a wall, see gen/FloorEdges.luau. Not up: the ceiling's underside is band 120, and Geode Hall (40 tall, its burst tuned to end 2.5 under the ceiling) and the 38.8 tree stand on the shelf, so any rise puts them into the ceiling) upper shelf: the crystal forest
	},
	-- Terrace tops (CP3 review XB-01, XB-06, B02-11): the flat palette cap rendered as neon cyan and was the brightest,
	-- largest surface in view and, from the rim, a cyan disc. Now every top is a calm deep teal with our tile, the bright
	-- palette cap stays only as a 2-stud lip along each cap's pit edge, and a dark band under each cap's front makes every
	-- ledge read as a step (BiomeBuild's shared keys).
	capTop = "capTop",
	capLip = 2,
	capTopTile = { 1, 2 },
	ledgeShade = { height = 2, color = "ledge" },
	-- The landing deck in this band's cool stone (XB-07: warm tan belongs to Wafer Cliffs; the shared deck is tan wood
	-- and its brown underside showed in every look up at north). The rail and the elevator stop keep the shared colours.
	landingColors = {
		deck = Color3.fromRGB(86, 112, 132),
		trim = Color3.fromRGB(56, 80, 104),
		post = Color3.fromRGB(84, 90, 102),
		rail = Color3.fromRGB(250, 246, 235),
		stop = Color3.fromRGB(148, 118, 30),
		vendor = Color3.fromRGB(110, 132, 160),
	},
	-- the far wall, top first: { height, colour, tile }. Haze above, rock with our tile below. The two haze bands are a
	-- deep indigo and a deep blue-teal, about half the value of the bible's lavender and blue-grey (CP3 review B02-06:
	-- the lavender haze had the crystals' own colour, so every lilac crystal lost its outline against it; lavender is for
	-- crystals only now). The lowest band is rockFoot, not the palette's back5 (luminance 0.031: near-black).
	backdrop = { ring = 160, bands = { { 10, "haze1" }, { 10, "haze2" }, { 18, "back3", tile = true }, { 18, "back4", tile = true }, { 64 / 3, "rockFoot", tile = true } } }, -- (2026-12-05: the rock bands were 12, 12, 12; the shelf went down 21.333 to 42.667, so the rock is 57.333 and its top stays at band 100)
	rockTop = 172 / 3, -- the far wall is rock up to this height above the shelf (its three lower bands; was 36 with the shelf at 64; 57.333 over the shelf at 42.667: the far spires still stand at band 100)
	-- the trim ring, top first: a 1-stud glow line at half strength under a 1-stud dark line (CP2: the 2-stud full glow
	-- clipped to flat cyan, the largest and brightest shape in view). Its 4-stud stripe is the calm terrace-top teal with
	-- the tile, not the bright cap (CP3 review B02-01: from the top floor the cap stripe, right over the dressed strip,
	-- was the strongest element in all four looks); the glow line stays the rim's accent.
	trim = { { 2, "trimDark" }, { 4, "capTop", tile = true }, { 1, "trimDark" }, { 1, "trimGlow", neon = true } },
	nameSides = { 6, 12, 18 },
	-- The diamond turn: every crystal, gem, tip and faceted block the generator builds turns this far about its own axis,
	-- so a corner, not a flat face, looks at the pit (the kit's rows below give their own turns).
	diamond = 45,
	-- the crystal colours; each has a darker "<name>Dark". Orchid, a pink-violet (Oklab hue 322, under Blossom Valley's
	-- pinks at 330 to 25), replaces peach: under this band's cool light peach rendered as tan and khaki (CP3 review
	-- B02-03, XB-07: a sandstone tower, khaki organ pipes and tan shards in Wafer Cliffs' colour)
	pastels = { "lilac", "aqua", "orchid", "ice" },
	colors = {
		ceiling = Color3.fromRGB(34, 92, 96),
		trimDark = Color3.fromRGB(38, 82, 96), -- never near-black: the band read as a crack between the shells (luminance 0.073; 38, 80, 94 was 0.0696)
		trimGlow = Color3.fromRGB(38, 120, 92), -- the glow at x0.5 (Neon chart #00DA79; re-measure under this biome's preset): the trim line
		plate = Color3.fromRGB(56, 104, 110), -- mid-dark (was 10, 34, 40: rendered black): over the near-black line, under the crown's band; no light plate in a dark biome
		plateText = Color3.fromRGB(220, 255, 245), -- text contrast 5.8:1
		lilac = Color3.fromRGB(201, 166, 255),
		lilacDark = Color3.fromRGB(160, 124, 220),
		aqua = Color3.fromRGB(150, 236, 226),
		aquaDark = Color3.fromRGB(96, 196, 196),
		orchid = Color3.fromRGB(242, 170, 252), -- Oklab hue 322, chroma 0.135 (the pink rule is hue 330 to 25 at chroma 0.08 or more)
		orchidDark = Color3.fromRGB(192, 118, 212), -- hue 319
		ice = Color3.fromRGB(182, 212, 255),
		iceDark = Color3.fromRGB(138, 170, 232),
		-- the Glimmer Crown's band, the S compass piece (fix round 3: the deep violet 112, 78, 190 read as "a low blue lump"
		-- from the top floor): a light orchid-violet, Oklab L 0.81 against haze1's 0.43, hue 318 (under the pinks at 330);
		-- it renders purple under this band's cool light, apart from the blue gate, the green burst and the cyan wings
		crown = Color3.fromRGB(232, 160, 255),
		crownDark = Color3.fromRGB(184, 112, 228), -- the small crown points (Oklab hue 311, luminance 0.27)
		crownRim = Color3.fromRGB(236, 226, 255),
		leafA = Color3.fromRGB(24, 110, 96),
		leafB = Color3.fromRGB(34, 136, 112),
		leafC = Color3.fromRGB(16, 84, 80),
		leafLight = Color3.fromRGB(70, 170, 142), -- the light top of every canopy (CP3 review B02-14: two-tone canopies; one-tone dark ones read as tufts)
		trunkA = Color3.fromRGB(76, 92, 116), -- (was 44, 58, 70: rendered near-black)
		trunkB = Color3.fromRGB(62, 76, 98),
		rock = Color3.fromRGB(62, 100, 110),
		rockDark = Color3.fromRGB(50, 84, 96), -- (was 26, 50, 56: bases and lips rendered near-black, like holes)
		rockFoot = Color3.fromRGB(30, 88, 100), -- the far wall's lowest band (luminance 0.082; the palette's back5 is 0.031)
		stalA = Color3.fromRGB(70, 108, 120), -- the rock plates the hanging crystals grow from: a step lighter than the ceiling (L 0.51 against 0.44)
		stone = Color3.fromRGB(96, 140, 150), -- the organ's plinth top
		stoneDark = Color3.fromRGB(72, 112, 124), -- the organ's plinth
		-- the Twin Falls Arch, the W compass piece: pale ice-blue stone, light and dark (CP3 review B02-08: dark teal on a
		-- dark teal wall lost its outline; fix round 3: its lavender rendered periwinkle, too near the crown's purple, and
		-- the saturated blue tried after it, 130, 170, 250, sat 0.16 and 3 degrees of hue from Wafer Cliffs' candy-blue
		-- accent next door). This biome's own ice family: Oklab L 0.86 and 0.82, 0.29 and 0.24 from the candy blue; it
		-- renders a pale blue
		archA = Color3.fromRGB(182, 212, 255),
		archB = Color3.fromRGB(160, 196, 255),
		archCap = Color3.fromRGB(214, 232, 255), -- its paler cap
		-- the burst out of Geode Hall's top, the E compass piece: the palette's mint glow made greener (Oklab hue 155) and a
		-- darker twin, so it renders green beside the cyan wings at north (luminance 0.64 and 0.36)
		mint = Color3.fromRGB(80, 236, 150),
		mintDark = Color3.fromRGB(40, 184, 112),
		-- the geode's shell: slate-indigo, two tones (CP3 review B02-07: the mid-blue shell sat on the blue backdrop). Not
		-- dark: a dark slate (70, 78, 128 / 58, 66, 110) was the dark haze's own colour (Oklab distance 0.03 to 0.05), so
		-- the upper outline dissolved again. This pair stands 0.082 or more off both haze bands, 0.088 off the rock band
		-- behind it (back3; 0.118 off its tile's dark square) and 0.105 off the lining, and is lighter than the haze
		-- (L 0.56 and 0.51 against 0.43 and 0.42). The dark violet lining stays the geode's dark accent.
		geodeA = Color3.fromRGB(104, 112, 168), -- luminance 0.174
		geodeB = Color3.fromRGB(88, 96, 150), -- luminance 0.126
		geodeLining = Color3.fromRGB(88, 56, 156), -- the opening's lining: dark violet, so the crystals in front of it stand out (luminance 0.073)
		geodeViolet = Color3.fromRGB(140, 84, 236), -- the crystals inside the geode: saturated violet (Oklab hue 296) ...
		geodeMagenta = Color3.fromRGB(196, 86, 232), -- ... and violet-magenta (hue 317, under the pinks at 330)
		geodeGlow = Color3.fromRGB(104, 56, 170), -- the glowing heart of the geode as a Neon part colour (uncalibrated: re-measure on the Neon chart)
		waterDeep = Color3.fromRGB(24, 110, 110),
		waterPale = Color3.fromRGB(168, 242, 228), -- the pale stripes down every fall, between the glowing ones (CP3 review B02-09)
		foam = Color3.fromRGB(190, 255, 240),
		flowerA = Color3.fromRGB(214, 196, 255), -- (was 255, 186, 216: pink)
		flowerB = Color3.fromRGB(214, 255, 240),
		lily = Color3.fromRGB(40, 150, 120),
		recess = Color3.fromRGB(76, 72, 138), -- deep indigo, not black (was 46, 42, 96, luminance 0.031; now 0.080)
		recessGlow = Color3.fromRGB(72, 64, 150), -- a faint glow inside each alcove as a Neon part colour (CP3 review B02-13; luminance 0.073, was 56, 50, 124 at 0.046)
		beam = Color3.fromRGB(120, 200, 180), -- the shaft of light through the Glimmer Crown (a Neon part colour, mostly see-through)
		waterNeon = Color3.fromRGB(32, 104, 98), -- the falls and pools as a Neon part colour, dimmer than glowNeon so the sheets keep a shape instead of clipping to flat cyan
		haze1 = Color3.fromRGB(76, 68, 136), -- the far wall's top haze band: deep indigo (luminance 0.074; the bible's lavender 185, 168, 236 is 0.444)
		haze2 = Color3.fromRGB(46, 78, 112), -- the second haze band: deep blue-teal (luminance 0.072; 44, 74, 108 was 0.065)
		spireNear = Color3.fromRGB(64, 112, 150), -- the crystal spires on the far wall's rock: a step lighter than the haze (Oklab 0.12 and 0.11 off the two bands)
		-- the terrace tops and the trim's stripe (XB-01: deep teal). The strong tile darkens its squares to 0.74 of this,
		-- (30, 83, 86): about XB-01's darker tone #1E5458, at luminance 0.071, over the near-black line (36, 100, 102,
		-- XB-01's lighter tone #246466, gave squares at 0.056). Still a clear step under the bright lip (Oklab L 0.50
		-- against 0.66).
		capTop = Color3.fromRGB(40, 112, 116),
		ledge = Color3.fromRGB(30, 84, 88), -- the shade band under every cap's front: XB-01's #1E5458 (luminance 0.073; 30, 80, 88 was 0.067)
	},
	-- The prop kit (ReplicatedStorage.WorldKit.CrystalFalls). "pop" is the biome's accent (lilac), "glowNeon" its glow and
	-- "oreNeon" its ore colour as Neon part colours. Shards are tilted blocks: no smooth crystal shapes. A tilted shard
	-- starts 0.4 studs up, inside its base, so the base stays the model's lowest part.
	kit = {
		CrystalSmall = {
			{ "Shard", 1.6, 5.4, 1.6, 0, 0.4, 0, "lilac", { rot = { 8, 20, -6 } } }, { "Shard", 1.2, 3.6, 1.2, 1.5, 0.4, 0.6, "aqua", { rot = { -10, 40, 12 } } },
			{ "Shard", 1, 2.6, 1, -1.3, 0.4, -0.8, "orchid", { rot = { 12, 10, 14 } } }, { "Base", 4.4, 0.9, 4, 0, 0, 0, "rockDark" },
		},
		CrystalLarge = {
			{ "Shard", 3, 14, 3, 0, 0.4, 0, "aqua", { rot = { 5, 30, -4 } } }, { "Shard", 2.4, 10, 2.4, 2.8, 0.4, 1, "lilac", { rot = { -8, 15, 12 } } },
			{ "Shard", 2, 7.4, 2, -2.6, 0.4, -1, "ice", { rot = { 10, 50, 10 } } }, { "Shard", 1.6, 5, 1.6, 1, 0.4, -2.6, "orchid", { rot = { 16, 0, -6 } } },
			{ "Shard", 1.4, 4, 1.4, -1.4, 0.4, 2.6, "lilacDark", { rot = { -14, 25, -8 } } }, { "Glint", 1.2, 1.2, 1.2, 0.2, 11, 0.2, "glowNeon", { neon = true, rot = { 5, 30, -4 } } },
			{ "Base", 8.4, 1.2, 7.6, 0, 0, 0, "rockDark" },
		},
		-- XB-06: a lit crystal cluster at the lower terrace's edge, where the open shaft shows it from the rim: upright
		-- crystals turned 45 degrees in steps, each with a glowing tip (and a light over it, B02.beacon). Base and crystals
		-- on the 2-stud grid (fix round 2 review); the tips stay small accents.
		CrystalBeacon = {
			{ "Base", 12, 2, 12, 0, 0, 0, "rockDark" },
			{ "Crystal", 6, 14, 6, 0, 2, 0, "lilac", { rot = { 0, 45, 0 } } }, { "Crystal", 4, 6, 4, 0, 16, 0, "lilacDark", { rot = { 0, 45, 0 } } },
			{ "Tip", 2, 2, 2, 0, 22, 0, "oreNeon", { neon = true, rot = { 0, 45, 0 } } },
			{ "Crystal", 4, 10, 4, 4.4, 2, 1.6, "aqua", { rot = { 0, 45, 0 } } }, { "Tip", 1.6, 1.6, 1.6, 4.4, 12, 1.6, "glowNeon", { neon = true, rot = { 0, 45, 0 } } },
			{ "Crystal", 4, 8, 4, -4.2, 2, -1.4, "orchid", { rot = { 0, 45, 0 } } }, { "Tip", 1.6, 1.6, 1.6, -4.2, 10, -1.4, "oreNeon", { neon = true, rot = { 0, 45, 0 } } },
			{ "Crystal", 4, 6, 4, 1, 2, -4.4, "ice", { rot = { 0, 45, 0 } } }, { "Tip", 1.4, 1.4, 1.4, 1, 8, -4.4, "glowNeon", { neon = true, rot = { 0, 45, 0 } } },
			{ "Crystal", 2, 6, 2, -1.6, 2, 4.4, "aquaDark", { rot = { 0, 45, 0 } } },
		},
		TealFern = {
			{ "Stem", 0.6, 2.4, 0.6, 0, 0, 0, "leafC" }, { "Frond", 4.4, 0.5, 1.4, 0, 2.2, 0, "leafB", { rot = { 0, 20, 12 }, soft = true } },
			{ "Frond", 4, 0.5, 1.4, 0, 2.8, 0, "leafA", { rot = { 0, 110, -12 }, soft = true } }, { "Frond", 3, 0.5, 1.2, 0, 3.4, 0, "leafB", { rot = { 0, 65, 8 }, soft = true } },
		},
		GlowFlowers = {
			{ "Bed", 4.6, 0.3, 4.6, 0, 0, 0, "leafC" }, { "Flower", 0.9, 1.2, 0.9, -1.3, 0.3, -1, "flowerA" }, { "Flower", 0.9, 1.5, 0.9, 1, 0.3, -1.2, "flowerB" },
			{ "Bloom", 0.7, 0.7, 0.7, 0.1, 1.4, 0.4, "glowNeon", { neon = true } }, { "Stem", 0.3, 1.1, 0.3, 0.1, 0.3, 0.4, "leafB" },
			{ "Flower", 0.9, 1, 0.9, -1.4, 0.3, 1.3, "flowerB" }, { "Flower", 0.9, 1.3, 0.9, 1.4, 0.3, 1.2, "flowerA" },
		},
		Pool = { -- a glowing pool with rim stones and lily pads; its water as dim as the falls' pools (it was brighter, in glowNeon)
			{ "Water", 14, 0.4, 10, 0, 0, 0, "waterNeon", { neon = true } }, { "Deep", 8, 0.45, 5, 0.5, 0, 0.2, "waterDeep" },
			{ "Stone", 3, 1.6, 2.6, -6.6, 0, -4, "rock" }, { "Stone", 2.2, 1.1, 2, 6.8, 0, 3.8, "rockDark" }, { "Stone", 2.4, 1.3, 1.8, 5.6, 0, -4.6, "rock" },
			{ "Lily", 2.4, 0.2, 2.4, -3, 0.4, 1.6, "lily" }, { "LilyFlower", 0.8, 0.7, 0.8, -3, 0.6, 1.6, "flowerA" }, { "Lily", 2, 0.2, 2, 2.6, 0.4, -2.2, "lily" },
			{ "Shard", 1.2, 3.4, 1.2, -6.2, 1.4, -3.6, "aqua", { rot = { -8, 20, 10 } } },
		},
		CrystalLantern = {
			{ "Base", 2.4, 0.8, 2.4, 0, 0, 0, "rockDark" }, { "Post", 1, 4, 1, 0, 0.8, 0, "rock" }, { "Crystal", 1.8, 3, 1.8, 0, 4.8, 0, "glowNeon", { neon = true, rot = { 0, 45, 0 } } },
			{ "Cap", 1, 1, 1, 0, 7.6, 0, "lilac", { rot = { 0, 45, 0 } } },
		},
		ReedPerch = {
			{ "Reed", 0.5, 6, 0.5, 0, 0, 0, "leafB" }, { "Reed", 0.5, 4.6, 0.5, 0.9, 0, 0.4, "leafA" }, { "Reed", 0.5, 5.2, 0.5, -0.8, 0, -0.5, "leafC" },
			{ "Head", 0.9, 1.6, 0.9, 0, 6, 0, "trunkA" }, { "Head", 0.9, 1.4, 0.9, 0.9, 4.6, 0.4, "trunkA" }, { "Perch", 3, 0.4, 0.4, 0.2, 3.4, 0, "trunkB" },
		},
		SteppingCrystals = {
			{ "Step", 2.6, 0.8, 2.6, -5, 0, 0.6, "aquaDark", { rot = { 0, 20, 0 } } }, { "Step", 2.4, 1.2, 2.4, -1.6, 0, -0.5, "lilacDark", { rot = { 0, 50, 0 } } },
			{ "Step", 2.6, 1.6, 2.6, 1.8, 0, 0.4, "aquaDark", { rot = { 0, 10, 0 } } }, { "Step", 2.4, 2, 2.4, 5.2, 0, -0.6, "iceDark", { rot = { 0, 35, 0 } } },
		},
		-- CP3 review B02-05, B02-14: a mid tree for the lower terrace, taller than the avatar (19.8 studs), its canopy two
		-- tones (dark under, light on top, 12 studs across) and two glowing fruits under it
		GlowTree = {
			{ "Trunk", 2.4, 6, 2.4, 0, 0, 0, "trunkA" }, { "Trunk", 2, 6, 2, 0, 6, 0, "trunkB" },
			{ "Leaf", 12, 2.4, 12, 0, 11, 0, "leafC", { soft = true } }, { "Leaf", 10, 2.4, 10, 0.5, 13.4, -0.5, "leafA", { soft = true } },
			{ "Leaf", 7, 2.2, 7, -0.5, 15.8, 0.5, "leafLight", { soft = true } }, { "Leaf", 4, 1.8, 4, 0, 18, 0, "leafLight", { soft = true } },
			{ "Fruit", 1.1, 1.1, 1.1, 4, 9.9, 3, "glowNeon", { neon = true } }, { "Fruit", 1.1, 1.1, 1.1, -3.6, 9.9, -4, "oreNeon", { neon = true } },
		},
		TealTreeM = { -- the canopy's top is the light tone (B02-14: two tones; its top was the darkest)
			{ "Trunk", 2.6, 6, 2.6, 0, 0, 0, "trunkA" }, { "Trunk", 2.6, 6, 2.6, 0, 6, 0, "trunkB" }, { "Trunk", 2.6, 6, 2.6, 0, 12, 0, "trunkA" },
			{ "Leaf", 15, 3, 15, 0, 18, 0, "leafC", { soft = true } }, { "Leaf", 11, 3, 11, 1, 21, -1, "leafA", { soft = true } }, { "Leaf", 6.4, 3, 6.4, -1, 24, 1, "leafLight", { soft = true } },
			{ "Glint", 1.1, 1.1, 1.1, 5, 16.9, 4, "glowNeon", { neon = true } }, { "Glint", 1.1, 1.1, 1.1, -4.4, 16.9, -5, "oreNeon", { neon = true } },
		},
		TealTreeL = {
			{ "Trunk", 3.2, 7, 3.2, 0, 0, 0, "trunkA" }, { "Trunk", 3.2, 7, 3.2, 0, 7, 0, "trunkB" }, { "Trunk", 3.2, 7, 3.2, 0, 14, 0, "trunkA" }, { "Trunk", 3.2, 7, 3.2, 0, 21, 0, "trunkB" },
			{ "Leaf", 20, 3.6, 20, 0, 28, 0, "leafC", { soft = true } }, { "Leaf", 15, 3.6, 15, -1, 31.6, 1, "leafA", { soft = true } }, { "Leaf", 9, 3.6, 9, 1, 35.2, -1, "leafLight", { soft = true } },
			{ "Glint", 1.2, 1.2, 1.2, 7, 26.8, -6, "glowNeon", { neon = true } }, { "Glint", 1.2, 1.2, 1.2, -6, 26.8, 7, "oreNeon", { neon = true } },
		},
		Dragonfly = { -- a blocky dragonfly: a body and four flat wings on the grid; it hangs still in the air (no scripts)
			{ "Body", 1, 1, 4, 0, 0, 0, "glowNeon", { neon = true } }, { "Head", 1, 1, 1, 0, 0, -2.5, "lilac" },
			{ "Wing", 4, 1, 2, 2.5, 0, -1, "aqua" }, { "Wing", 4, 1, 2, -2.5, 0, -1, "aqua" },
			{ "Wing", 4, 1, 2, 2.5, 0, 1.2, "lilac" }, { "Wing", 4, 1, 2, -2.5, 0, 1.2, "lilac" },
		},
	},
	-- Flow features: free-standing crystal pillars from the lower terrace to the ceiling (three since fix round 3, below),
	-- not 90 degrees apart, and not all alike (CP2 review: the four quarters read as one copied four times). CP3 review:
	-- the third is orchid, not peach (B02-03: a tan sandstone tower), and stands at 234, not 214: at 214 the Layer Cake
	-- Tower's candle light in Wafer Cliffs below (at 210, 6 under that band's ceiling, 22 under this terrace; no shadows,
	-- so it shines through the slab) lit its foot orange, which read as fire; at 234 the foot is out of the candles'
	-- reach (36 studs each, fix round 2). The second moves from 112 to 124 to clear the bigger geode (B02-07).
	-- Fix round 3 (the seats: "leaning pillars" crowd the heroes in bottom_raised_E and _W): three pillars. The one at
	-- 287 is gone (the gate moved to 270 and its pool would touch the pillar's foot); the one at 124 is ice, not aqua, so
	-- the green burst on the geode stands apart from it in the E views (the cyan belongs to the wings at north).
	pillars = {
		{ angle = 30, ring = 108, color = "lilac", dark = "lilacDark", scale = 1 }, { angle = 124, ring = 110, color = "ice", dark = "iceDark", scale = 0.85 },
		{ angle = 234, ring = 106, color = "orchid", dark = "orchidDark", scale = 1.12 },
	},
	pillar = {
		shaft = 11, -- the main shaft's side; it starts at the diamond turn, so a corner faces the pit
		segments = 4, -- the shaft is this many blocks, each a little narrower and turned a little further
		taper = 0.9,
		twist = 9,
		-- the crystal tip that runs into the ceiling (CP3 review B02-12: the rock root read as a pitched roof): steps of
		-- { side, height } above the shaft, the last touching the ceiling. On the 2-stud grid and not scaled with the
		-- pillar (shares of the top segment gave 4.97 and 2.89 studs); 0.44 to 0.59 of the four top segments' sides.
		tip = { { 4, 8 }, { 2, 6 } },
		-- and a small collar of crystals hanging from the ceiling round it: { along, towards the pit, length }, times the scale
		collar = { { 4, 0, 5 }, { -4, 1, 4 }, { 0, -4, 3 }, { 1, 4, 3.5 } },
		collarSide = 1.6,
		foot = Vector3.new(17, 2, 17),
		-- the shards that lean against it: { side, height, studs along the ring, studs towards the pit, tilt along, tilt
		-- across }. Fix round 3: the 62- and 40-stud shards are gone (from below they read as more leaning pillars); the
		-- three small ones keep the foot from looking bare.
		shards = {
			{ 4, 24, 2, 6.5, 4, 12 }, { 3.4, 16, -4, -6, -10, -9 }, { 3, 12, 7, 5, -12, 10 },
		},
		shardTurn = 37, -- each shard is turned this much further round its own axis
		glints = { 20, 48, 76, 104 }, -- heights of the glowing blocks set into the corner that faces the pit; the top one 8 under the ceiling, in the tip, in the top floor's first-sight strip
		glint = 2.4,
	},
	-- The lead landmark: the Glimmer Crown, a giant upside-down crown hanging from the ceiling on three crystal stems, its
	-- crystal strands reaching down to 16 studs above the lower terrace, a shaft of light through them into a pool.
	-- First sight (CP3 review B02-04, XB-08: from the top floor the band with its teeth below read as a booth or a gate):
	-- the band hangs 9 to 14 under the ceiling, at the top floor's eye (8.26 under), and a stepped crystal point stands
	-- on every corner of its top rim, up to 2.6 under the ceiling: from the top floor its outline is a crown's row of
	-- points over a jewelled band; from below the points that hang from the band keep the upside-down crown.
	-- Fix round 3 (FIX3_BRIEF Rule 1; the seats: from the top floor the crown was "a low blue lump" or a speck, off to the
	-- side at 165): the S compass piece. It hangs at 180, under the S name plate, 44 across (was 40), its band 11 to 17
	-- under the ceiling in a light orchid-violet between pale rims, with bigger glowing jewels and a crown's row of points
	-- on its top rim: a big stepped point on every corner (8 tall, up to 2 under the ceiling), a small one over every
	-- jewel but where a stem stands. From the top floor's eye (8.26 under the ceiling at the pit centre) its front, at ring
	-- 82, shows down to 18.2 under: points, rims and band are all in the strip, 16 studs tall and 47.6 across its corners
	-- (27.9 by 11.1 degrees: the biggest of the four compass pieces, and with 21 glowing points and jewels in the strip
	-- the brightest). From below, the band and the points that hang from it keep the chandelier.
	lead = {
		angle = 180, ring = 104,
		direction = "S", -- the compass piece's Direction, on its stems, band, rims, jewels and crest
		chain = 11, -- the band's top is this far under the ceiling (CP3: 3; fix round 2: 9, no room for a crown's points)
		stem = { -- three short crystal stems from the ceiling to the band's top rim, on three of its sides (B02-04: the pale plates and chains read as grey saucers)
			at = { 135, 180, 225 }, -- directions in the crown (0 faces the pit): three sides at its back, so from the pit the stems stand between the crest's points and none in front of them
			side = 4,
			key = "aqua",
			collar = Vector3.new(6, 2, 6), -- a darker block where each stem meets the ceiling
		},
		sides = 8, -- the band is an octagon ...
		across = 44, -- ... this far across its flats (the band's back corner reaches ring 127.8, just over the shelf's lip and 38 over its floor)
		bandHeight = 6,
		bandThickness = 5,
		rim = 1, -- pale rims above and below the band, this tall and this much wider (they sit 10 to 11 and 17 to 18 under)
		rimOver = 0.7,
		jewel = Vector3.new(4, 4, 1), -- one glowing jewel on each side of the band, turned 45 degrees into a diamond (5.66 tall: it fits the 6-stud band)
		-- the crown's points on the top rim, on the 2-stud grid: { side, height, colour key } steps from the rim up, then a
		-- glowing tip. A big one on every corner (8 tall: from 10 to 2 under the ceiling) and a small one over every jewel
		-- (3.6 tall; none where a stem meets the rim)
		crest = { steps = { { 6, 4, "crown" }, { 4, 2, "crownRim" } }, tip = 2 },
		crestSmall = { steps = { { 4, 2, "crownDark" } }, tip = 1.6 },
		clear = 2, -- no point of the crest comes nearer the ceiling than this (the generator checks it)
		point = { Vector3.new(6, 10, 6), Vector3.new(4, 6, 4) }, -- the crown's points hang down from the band's corners (it is upside down)
		pointTip = 2,
		spoke = 1.6, -- beams across the band's underside, which the inner strands hang from
		hub = Vector3.new(8, 3, 8),
		strands = { -- { direction in the crown (0 faces the pit), studs from its axis, where it ends below the ceiling, side }
			{ 0, 0, 96, 3.4 },
			{ 45, 9, 78, 2.8 }, { 135, 9, 70, 2.8 }, { 225, 9, 82, 2.8 }, { 315, 9, 66, 2.8 },
			{ 0, 17.5, 52, 2.2 }, { 90, 17.5, 44, 2.2 }, { 180, 17.5, 56, 2.2 }, { 270, 17.5, 46, 2.2 },
			{ 45, 17.5, 30, 2 }, { 135, 17.5, 34, 2 }, { 225, 17.5, 28, 2 }, { 315, 17.5, 36, 2 },
		},
		thread = 0.5,
		crystalEvery = 9, -- a crystal and a glowing bead on every strand, this far apart
		crystal = 5, -- a crystal's height
		crystalGap = 1,
		bead = 0.6, -- a bead's size as a share of the strand's side
		beadGap = 0.7,
		strandTurn = 20, -- each strand's crystals are turned this much further
		tip = 8, -- every strand ends in a long pale crystal ...
		tipWide = 0.8, -- ... this share of the strand's side wide, with a glowing point under it
		tipGlow = 0.7,
		beam = 9, -- the shaft of light through the strands, from the band down to the pool
		beamTransparency = 0.82,
		pool = Vector3.new(30, 0.5, 24),
		poolDeep = 0.55,
		poolStones = { { -15, -9, 3.2, 2 }, { 14, 11, 2.6, 1.6 }, { 16, -8, 3, 2.2 }, { -13, 12, 2.4, 1.4 }, { 0, 13.5, 2.8, 1.2 }, { 2, -13.5, 3, 1.8 } }, -- { along, towards the pit, side, height }
		poolLilies = { { -7, 5, 2.6 }, { 8, -4, 2.2 }, { 5, 7, 2 } }, -- { along, towards the pit, side }
		lily = 0.2,
		-- 16 under the band (33 under the ceiling since fix round 3), dimmer and shorter than CP3's 1.3 and 56 (B02-18: at
		-- graphics quality 1 the crown washed out to cyan-white); 44 studs from there stop 5 under Blossom Valley's floor (no
		-- shadows: a light shines through the slab into the band above)
		light = { range = 44, brightness = 1, below = 16 },
	},
	-- Twin Falls Arch: a lavender stone arch on the shelf; its own waterfall (the fourth) runs under it and over the lip in two falls.
	-- CP3 review B02-08: lavender stone with a pale cap, an opening that steps in under the beam, and a big crystal
	-- keystone through the beam that rises into the top floor's strip (2 under the ceiling) and hangs into the opening.
	-- The stonework is on the 2-stud grid (fix round 2 review): even piers, depth and corbels, so the beam widens to 58.
	-- Fix round 3 (FIX3_BRIEF Rule 1): the W compass piece. It stands at 270 (it stood at 255, 15 degrees off W) under the
	-- W name plate, in blue stone, raised so its opening shows from the top floor (from there it read as a flat table):
	-- piers 42 tall, the beam's underside 42 over the shelf (106 over the band's bottom). From the top floor's eye its
	-- front (ring 132) shows down to 95.8: the top pier blocks, the corbels, the stepped top of the opening with the far
	-- wall and the arch's own fall behind it, the beam, the cap and the keystone up to 2 under the ceiling: 22 studs tall
	-- and 60 wide (25.8 by 10.2 degrees). Those parts carry Element "compass"; the lower piers stay "hero".
	arch = {
		angle = 270, ring = 137,
		direction = "W", -- the compass piece's Direction
		compassPier = 3, -- the pier blocks from this one up belong to the compass piece (the strip shows them, not the lower ones)
		pierSide = 21, -- (was 15, then 19: 15 percent of the frame from across the pit, the fix brief's lesson 5)
		pier = { Vector3.new(12, 16, 12), Vector3.new(10, 14, 10), Vector3.new(8, 12, 8) }, -- 42 tall; the top one's inner face 17 from the middle
		depth = 10, -- the corbels' and the beam's depth
		-- { along (both sides), width, underside above the shelf, height }: the opening steps in from 17 to 13 and 9 either
		-- side, its top at 34, 38 and 42 (fix round 3: one step fewer, so more of the opening shows in the strip)
		corbels = { { 15, 4, 34, 8 }, { 11, 4, 38, 4 } },
		beam = { 58, 42, 6 }, -- { width, underside above the shelf, height }: 2 past the lowest piers either side
		cap = 1, -- the pale cap on the beam, this thick and this much wider and deeper
		capOver = 1,
		-- { side, from, to } above the shelf; a glowing core down its corner that faces the pit; 6 across turned 45 degrees
		-- (4.24 either side), inside the inner corbels' 9. Its tip ends 2 under the ceiling; it hangs 2 into the opening (it
		-- hung 6 and split the opening in two from the top floor). Ice, so the gate reads blue all over.
		keystone = { key = "ice", steps = { { 6, 40, 48 }, { 4, 48, 52 } }, tip = 2, core = 1 },
		trim = 0.8, -- a glowing line round the opening, on the side that faces the pit
		under = Vector3.new(16, 0.6, 10), -- a glowing pool on the shelf in the opening, the light pool under the arch
		basin = Vector3.new(26, 0.5, 5.5), -- the water gathers at the shelf's lip ...
		splitter = Vector3.new(9, 5, 5), -- ... and a rock in the middle parts it (the arch's light is inside it)
		splitterCrystal = Vector3.new(2.6, 6, 2.6),
		twin = 8.5, -- each fall's middle, this far either side of the rock
		twinWidth = 6,
		poolOut = 117,
		pool = Vector3.new(40, 0.5, 20),
		light = { range = 26, brightness = 1.2 }, -- in the splitter: it lights the shelf under the arch and the falls' tops
	},
	-- Geode Hall: a giant cracked geode on the shelf, its front on the shelf's lip (CP3 review B02-07: 1.5 times as wide
	-- and 1.1 times as tall as CP3's; a rough two-tone slate shell, lighter than the dark haze behind it; a wide opening
	-- lined in dark violet and framed by leaning pastel crystals; saturated violet crystals inside round a glowing
	-- heart). 56 studs across, 46 tall, its crest up to 2.1 under the ceiling.
	-- On the 2-stud grid (fix round 2 review): widths and openings in steps of 4, so depths, shell halves and linings are even.
	-- Fix round 3 (FIX3_BRIEF Rule 1): the E compass piece. The top layer (32 by 6) and the small crest are gone; out of
	-- the new top layer's top (40 over the shelf, 104 over the band's bottom) bursts a fan of seven mint crystals, leaning
	-- out of the middle and towards the pit, each with a glowing tip, up to 2.5 under the ceiling. From the top floor's eye
	-- the top layer's front (ring 132) shows from 95.8: the top layer and the burst, 19.5 studs tall (98 to 117.5) and 44
	-- wide (18.1 by 8.3 degrees), carry Element "compass"; the layers under it stay "hero". The top layer has no rim teeth:
	-- the burst is its crown. Two hanging clusters that flanked the geode (70 and 108) are gone with it.
	geode = {
		angle = 90, ring = 143,
		direction = "E", -- the compass piece's Direction (the top layer and the burst)
		layers = { { 36, 8 }, { 52, 10 }, { 56, 8 }, { 52, 8 }, { 44, 6 } }, -- { width, height } of the stacked layers, bottom first (56 across: 15 percent of the frame from across the pit)
		depth = 0.5, -- a layer's depth as a share of its width (the widest reaches from ring 129 to 157)
		opening = { 12, 20, 28, 24, 16 }, -- the opening's width in each layer, on the side that faces the pit (about half the width)
		jag = { { 0, 2, 2 }, { 2, 0, -2 }, { 0, -2, 2 }, { 2, 2, 0 }, { -2, 0, -2 } }, -- per layer: how much further out the left and right halves reach, and how far the right one stands forward of the left (rough, not stacked rings)
		inset = 4, -- the dark violet lining stands this far back from the shell's face
		druse = 2.4, -- a glowing block on the lining in every layer
		rim = { -- the jagged rim: a crystal at both edges of the opening in every layer, leaning out of it and towards the pit
			side = 2.4, lean = 35, out = 25, sunk = 1, tip = 0.7,
			teeth = { { 4, 5 }, { 6, 4 }, { 7, 8 }, { 8, 6 }, { 0, 0 } }, -- { left, right } lengths per layer (0: none; the top layer has the burst)
			keys = { "ice", "lilac", "aqua", "orchid" },
		},
		crystals = { { -6, 1, 14, 3.6, 12 }, { 5, 2, 16, 4, -10 }, { -9, 17, 10, 3, 16 }, { 9, 18, 11, 3, -14 }, { -3, 27, 8, 2.6, 10 }, { 4, 28, 9, 2.6, -8 } }, -- inside, round the heart: { along, up, length, side, tilt }
		lean = 30, -- how far they lean out of the opening, from upright
		sunk = 1.5,
		tip = 0.8, -- a glowing tip, this share of a crystal's side
		-- the burst out of the top layer (fix round 3, the E compass piece; it replaces the three-crystal crest): one big
		-- crystal, two middle, four small, each { along, towards the pit, side, length, lean (degrees, + clockwise), colour
		-- key }, standing on the top layer's top, sides and lengths on the 2-stud grid; the tallest tip ends 2.5 under the
		-- ceiling. The big one and the two at 13 are mintDark (most of the burst's face), so the burst renders a deep green
		-- and stays under the crown's brightness (fix round 3 review: mint, L 0.84, was lighter than the crown's 0.81)
		burst = {
			crystals = {
				{ 0, 1, 6, 12, 0, "mintDark" }, { -7, 2, 4, 10, -14, "mint" }, { 7, 0, 4, 8, 16, "mint" },
				{ -13, 1, 4, 6, -28, "mintDark" }, { 13, 2, 4, 8, 26, "mintDark" }, { -18, 0, 2, 4, -40, "mint" }, { 18, 1, 2, 4, 42, "mint" },
			},
			pitch = 8, -- every crystal leans this far towards the pit ...
			sunk = 1, -- ... and stands this deep in the top layer
			tip = 0.4, -- a glowing tip, this share of its side
		},
		clear = 2, -- no tip of the burst comes nearer the ceiling than this (the generator checks it)
		heart = 3, -- a glowing diamond in the opening's middle, against the lining, the light inside it ...
		heartAt = 20, -- ... this high (the crystals lean out round it)
		-- as bright as the crown's light, not twice it (2.2 at 40 would wash the violet crystals beside it out to pale
		-- lilac, as 1.3 did the crown at graphics quality 1, B02-18): the Neon heart, druses and tips carry the glow
		light = { range = 36, brightness = 1 },
	},
	organ = { -- the Crystal Organ: a row of crystal pipes of stepped heights on the lower terrace, against the wall
		angle = 330, ring = 121,
		pipes = { 26, 34, 42, 50, 58, 60, 52, 44, 36 }, -- heights
		pipe = 4,
		gap = 0.6,
		plinth = Vector3.new(46, 3, 9),
		plinthTop = Vector3.new(43, 1, 7),
		lowShare = 0.3, -- a pipe's darker foot, as a share of its height ...
		upperWide = 0.85, -- ... and its upper part's width, as a share of the foot's
		tip = 2.6,
		mouth = Vector3.new(2.4, 1, 0.5), -- the glowing slot on each pipe's foot
		mouthAt = 4,
		light = { range = 40, brightness = 1, at = 30, out = 5 },
	},
	-- Waterfalls (the arch's is the fourth): each pours from a crystal spout under the ceiling down the far wall, across
	-- the shelf and over its lip through a notch down the wall on ring 128 into a pool. CP3 review B02-09, B02-01, B02-11:
	-- they started at the rock's top under pale caps and read as capped glass tubes; now they start at the ceiling, past
	-- the top floor's eye, in stripes of glowing and pale water, with chunky foam at every foot. The fall at 15 is new:
	-- behind the landing, in the arrival view over its back rail (15, a side's middle, clears the landing's posts and
	-- signs from the top floor). Fix round 3: the third fall moves from 195 to 210 (a side's middle): at 195 it stood
	-- beside the crown, which now hangs at 180, and from below the two read as one.
	falls = { 15, 45, 210 },
	fall = {
		dropInset = 1, -- the unseen plate that drops the water is this much narrower than the sheet
		width = 9,
		sheet = 1.2,
		stripes = { { 0.24, "waterNeon", true }, { 0.16, "waterPale", false }, { 0.2, "waterNeon", true }, { 0.16, "waterPale", false }, { 0.24, "waterNeon", true } }, -- { share of the width, colour key, Neon }, left to right
		stripeProud = 0.3, -- the pale stripes stand this far in front of the glowing ones
		spout = { -- a dark rock under the ceiling against the far wall; the water leaves under it; crystals hang from the ceiling either side
			rock = Vector3.new(16, 3, 4),
			crystalOut = 3, -- the crystals' middles stand this far from the wall
			crystals = { { -11, 10, "lilac" }, { -15.5, 6, "aqua" }, { 11, 8, "orchid" }, { 15, 5, "ice" } }, -- { along, length, colour key }
		},
		splash = { { 0, 1, Vector3.new(4, 2, 2), "foam" }, { -3, 1.5, Vector3.new(2, 2, 2), "waterPale" }, { 3, 1.5, Vector3.new(2, 2, 2), "foam" }, { -1, 3, Vector3.new(2, 1, 2), "foam" }, { 2, 3.2, Vector3.new(2, 1, 2), "waterPale" } }, -- at every foot, the twin falls' too (8 across, a stud past each side of their 6-stud sheets; scaled to 6/9 they were 1.33-stud blocks off the grid): { along, out from the sheet, size, colour key }; the first carries the mist
		lipRock = Vector3.new(3, 2, 3), -- two rocks on the shelf's lip either side of each pour: a notch
		rock = Vector3.new(3.4, 2.4, 3),
		rockAt = 7.2, -- the two rocks at the far wall's foot stand this far either side of the fall
		stream = 0.5,
		pool = Vector3.new(24, 0.5, 19),
		poolOut = 117.5,
		deepShare = 0.6,
		deepLift = 0.04,
		dropPlate = 0.4,
		light = { range = 16, brightness = 0.9 }, -- a teal light in each pool's rim rock (CP3 review B02-17: nothing lit the terrace); 16 studs stop short of Wafer Cliffs' ceiling under the slab
		mist = { rate = 4, lifetime = { 2, 3.2 }, speed = { 2, 4 }, size = { 3, 6 }, transparency = { 0.6, 0.92 }, fade = 0.15, spread = 35, accel = Vector3.new(0, 1.5, 0), spin = 40, sizeJitter = 0.3, emission = 0.4 },
		-- the drops' lifetime is a pair of shares of the time a drop takes to fall its whole sheet (Biome02.drops), so they
		-- end along the sheet's lower part; varied speed, spread, spin and size, so they no longer read as dashes (CP2 review)
		drops = { rate = 6, lifetime = { 0.85, 1 }, speed = { 13, 20 }, size = { 0.7, 0.5 }, transparency = { 0.1, 0.4 }, fade = 0.05, spread = 10, spin = 30, sizeJitter = 0.35, emission = 0.6 },
		sparkle = { rate = 2, lifetime = { 2.5, 4 }, speed = { 0.6, 1.4 }, size = { 0.5, 0.2 }, transparency = { 0, 0.3 }, fade = 0.2, spread = 60, accel = Vector3.new(0, 0.4, 0), spin = 90, sizeJitter = 0.5, emission = 1 },
	},
	-- Crystal veins (CP3 review B02-05: the lower cliff was an empty wall with loose glowing dashes): a stepped glowing
	-- line two studs wide down a wall, one in each quarter of the lower cliff and two on the far wall's rock, its bars
	-- joined where they step aside. Wall 1 is the wall on ring 128 (foot: the lower terrace, 52 studs to the shelf's cap),
	-- wall 2 the far wall (foot: the shelf). { angle, wall, colour key, bars { { along, top, bottom } above the foot } }
	-- Fix round 3 (the seats: "bolts" crowd the heroes in bottom_raised_E and _W): three of the six are gone (66, beside the
	-- geode, where a crystal group now grows; 300, beside the gate; 312 on the far wall); three stay, between the places.
	veins = {
		{ 140, 1, "oreNeon", { { 0, 47, 35 }, { 2, 35, 23 }, { -1, 23, 11 }, { 1, 11, 0 } } },
		{ 222, 1, "glowNeon", { { 0, 48, 36 }, { 2, 36, 24 }, { -1, 24, 12 }, { 1, 12, 0 } } },
		{ 132, 2, "glowNeon", { { 0, 30, 20 }, { 2, 20, 10 }, { 0, 10, 2 } } },
	},
	vein = { width = 2, depth = 0.6 },
	-- Crystals that grow out of the walls, by place (none in the empty ground). { angle, wall, height above its foot, colour }
	-- Fix round 3: 56 and 110 gave way to the crystal groups (wallGroups), 212 and 276 to the moved falls (210, the gate
	-- at 270), 158 and 290 to the moved Forest (150) and Thicket (296).
	wallCrystals = {
		{ 322, 2, 18, "ice" }, { 338, 2, 26, "lilac" }, { 346, 2, 14, "aqua" }, -- Organ Landing (338, not 334: clear of the Forest's big tree)
		{ 36, 1, 30, "lilac" }, { 50, 2, 24, "ice" }, -- North Falls
		{ 86, 1, 44, "orchid" }, { 104, 1, 30, "aqua" }, -- Geode Hall
		{ 152, 1, 36, "lilac" }, { 184, 1, 38, "orchid" }, { 176, 2, 12, "lilac" }, -- Crown Pool
		{ 262, 1, 36, "ice" }, -- Twin Falls Arch
	},
	wallCrystal = {
		socket = Vector3.new(4.4, 3.6, 1.4), -- the rock the shards grow from, on the wall's face (without it they seemed to hover)
		shards = { { 2.6, 9, 20 }, { 2, 6, -24 }, { 1.6, 4.4, 50 } }, -- { side, length, turn round the wall's normal }
		lean = 62, -- how far they lean out of the wall, from upright
		sunk = 1,
		tip = 0.8,
	},
	-- { angle, wall, height of the ledge above the wall's foot }; each ledge holds an animal spot. 79 and 108, not 80
	-- and 112: with its frame each alcove stays on one flat side of the ring. The one at 108 has its ledge at 40, not
	-- 42: at 42 its frame's lintel (10.4 over the ledge) rose 0.4 into the shelf's cap where it overhangs the wall; at
	-- 40 the lintel's top is 1.6 under the cap (wallDetail checks every frame against its wall's top).
	-- Fix round 3 (the seats: "floating frames" crowd the heroes in bottom_raised_E and _W): the framed alcoves at 79 and
	-- 108 (either side of the geode) and 274 (under the gate, now at 270) are gone; 208 moves to 198, clear of the fall
	-- now at 210. Five alcoves and the four terrace spots: nine animal spots (the framework wants 8 to 12).
	alcoves = {
		{ 33, 1, 10 }, { 198, 1, 12 }, { 312, 1, 14 }, { 72, 2, 6 }, { 243, 2, 6 },
	},
	alcove = {
		recess = Vector3.new(8, 7, 0.6), ledge = Vector3.new(9.4, 1, 3.2), arch = Vector3.new(9.4, 1.4, 1), spot = Vector3.new(3, 0.3, 3), archColor = "lilacDark", spotColor = "leafB",
		-- CP3 review B02-13 (blank dark squares read as empty screens): a pastel crystal frame round each alcove, this deep,
		-- with a glowing gem on its lintel and a faint glow under the arch inside, so it reads as a tunnel mouth
		frame = { post = 2, lintel = 2, depth = 2.6, gem = Vector3.new(2, 2, 0.6), glow = 0.6, glowDepth = 0.4, glowInset = 0.5 },
	},
	-- Hanging crystals (CP3 review B02-10, B02-01, XB-13): every hanging crystal narrows downwards in grid steps to a
	-- glowing point, turned 45 degrees, light and dark in turn, with a glowing core down the corner of its first step that
	-- faces the pit. The rock stalactites read as dark navy shapes that vanished into the ceiling; the flat-faced crystals
	-- read as banners.
	crystal = {
		sides = { 4, 2 }, -- the steps' sides, top first ...
		shares = { 0.6, 0.4 }, -- ... and their shares of the crystal's length
		bigSides = { 6, 4, 2 }, -- a big crystal's
		bigShares = { 0.45, 0.35, 0.2 },
		tip = 1.4, -- the glowing point under the last step
		core = 0.8, -- the glowing core: this thick ...
		coreShare = 0.8, -- ... and this share of the first step long (each crystal turns by the diamond turn)
	},
	-- Clusters near the rim (rings 76 to 92), 2 to 18 studs under the ceiling: eight in fix round 2, over each hero,
	-- framing it in the looks from the floor and filling the top floor's strip (B02-01); three since fix round 3, between
	-- the compass pieces (below). Not an even fringe round the rim (the CP2 council: an even rhythm makes every direction
	-- alike).
	-- { place, angle, ring, root size, crystals { along, outward, length, colour key, big } }; the root is a rock plate
	-- under the ceiling that every crystal hangs from.
	-- Fix round 3 (FIX3_BRIEF Rule 1, "use what is there"; the seats: E, S and W showed "a ring of similar props"): the
	-- compass pieces replace the five clusters that stood within 20 to 30 degrees of them (70 and 108 by the geode, 210
	-- by the crown and the moved fall, 276 in front of the gate, 330 beside the wings); three stay, between the directions.
	hangers = {
		{ "Rim", 310, 76, Vector3.new(14, 2, 12), { { 0, 0, 12, "orchid" }, { -4, 3, 8, "lilac" }, { 4, -3, 10, "ice" }, { -4, -3, 6, "aqua" }, { 4, 3, 7, "lilac" } } },
		{ "CrownEast", 133, 92, Vector3.new(14, 2, 14), { { 0, 0, 12, "lilac" }, { -4, 3, 8, "ice" }, { 4, -3, 9, "aqua" }, { 0, -4, 6, "orchid" } } },
		{ "ArchSouth", 238, 80, Vector3.new(14, 2, 14), { { 0, 0, 12, "orchid" }, { -4, 4, 8, "aqua" }, { 4, -4, 9, "lilac" }, { 4, 4, 6, "ice" } } },
	},
	-- Fix round 3 (FIX3_BRIEF Rule 1): the N compass piece, the Crystal Wings: two crystal wings spread from a bar with a
	-- glowing gem on each wing, hung from the ceiling on two crystal cables beside the landing (S, E and W are the crown,
	-- the geode's burst and the gate: `lead`, `geode.burst`, `arch`). Its middle is at 349.15 degrees, 10.85 west of
	-- north and 144 out; the rows under the bar start 2 to 9 studs out from the middle, so the landing's west posts and
	-- rail, which every top-floor eye sees across the middle, cover little more than the bar there. Fix round 3, after
	-- the build: from the top_level_N capture camera (12.07 behind the pit's centre) the front-west post stood in front of
	-- the single gem in the bar's middle (20% of it seen) and the post with the west name plate in front of the single
	-- cable (1%). So it hangs on two cables 11 out either side (the west one is seen whole from every eye) and carries
	-- two gems 8 out on the first row's front (both seen whole from the capture camera). Its rows touch, on the 2-stud
	-- grid. From that camera, every opaque part blocking (plates, posts, deck, rails, its own gems), about 73% of it is
	-- seen (81% if its own gems are not counted; the same model gave 77 to 79% for the build that measured 80%), 8.7 by
	-- 11.0 degrees with its west cable (the body alone 6.5 tall); by BandTests' eye about 71%. The bar's top hangs 6
	-- under the ceiling, under the name plate's lower edge as the top floor sees it (5.4 to 5.7 under at this ring); the
	-- body reaches down to 24.4 under. Its east tip stays 1.3 degrees west of the rail's notch from the capture camera
	-- (1.1 from the pit's centre). 18 tall, 30.8 wide with its tips. Led by aquaDark, so it renders a darker cyan than
	-- the pale blue gate and stays under the crown's brightness.
	compass = {
		north = {
			direction = "N",
			angle = 349.15, ring = 144,
			below = 6, -- the bar's top is this far under the ceiling; the cables fill the gap
			bar = { half = 13, height = 4, depth = 4 }, -- the bar across the top, the wings' leading edge
			barKey = "aquaDark",
			-- the rows under the bar, touching, top first: { inner end, outer end } in studs from the middle, both sides; every
			-- length on the 2-stud grid
			rows = { { 2, 14 }, { 4, 14 }, { 5, 13 }, { 6, 12 }, { 7, 11 }, { 8, 10 }, { 9, 11 } },
			feather = 2, -- a row's height, and the step from one row to the next
			depth = 2, -- the rows' depth
			keys = { "aquaDark", "aqua" }, -- the rows in turn, top first
			tip = 2, -- a crystal point at both ends of the bar and of every row, turned by the diamond turn about its face
			tipKey = "aqua",
			gem = Vector3.new(4, 4, 1), -- a glowing gem, a diamond like the crown's jewels ...
			gems = { { -8, 1 }, { 8, 1 } }, -- ... on these rows' fronts: { studs along from the middle, row }
			cable = 2, -- the crystal cables from the bar to the ceiling, this thick (the brief's 1 to 2) ...
			cables = { -11, 11 }, -- ... this far along from the middle
			cableKey = "aquaDark",
			light = { range = 18, brightness = 0.8 }, -- in the bar's middle, its bulb hidden there; dimmer than the crown's (the eleventh light of twelve)
		},
	},
	-- Fix round 3 (FIX3_BRIEF Rule 2; the seats: big bare tile fields on the middle and upper walls in bottom_raised_E and
	-- _N): three crystal groups, each on a rock ledge mounted on a wall, one big crystal, two middle and two small, leaning
	-- out of the wall. { angle, wall, the ledge's top above the wall's foot, { colour key, colour key } }; wall 1 is the
	-- wall on ring 128 (foot: the lower terrace), 2 the far wall (foot: the shelf). Each stays under its wall's top (the
	-- generator checks it).
	wallGroups = {
		{ 64, 1, 20, { "lilac", "ice" } }, -- the lower wall left of the geode, where the vein at 66 was (2026-12-05: ledge 26 -> 20, the wall is 42.667 tall now, was 56)
		{ 106, 2, 10, { "orchid", "lilac" } }, -- the far wall's rock right of the geode
		{ 348, 1, 20, { "lilac", "orchid" } }, -- the lower wall between the organ and the elevator rail (348, not 344: at 344 a small crystal leaned 1 stud into the organ's last pipe; still on side 345)
	},
	wallGroup = {
		ledge = Vector3.new(18, 4, 6), -- a rock ledge on the wall's face, its top at the group's height ...
		foot = Vector3.new(12, 2, 4), -- ... over a smaller rock, so it reads as an outcrop of the wall
		-- { along, out from the wall, side, length, lean (degrees, + clockwise), colour (1 or 2) }; the first is the big one.
		-- Sides and lengths on the 2-stud grid; the big one ends 18 over its ledge
		crystals = { { 0, 3, 4, 16, 4, 1 }, { -5, 2, 4, 10, -14, 2 }, { 5, 3, 4, 8, 16, 2 }, { -8, 3, 2, 6, -26, 1 }, { 8, 2, 2, 4, 24, 1 } },
		pitch = 12, -- every crystal leans this far out of the wall ...
		sunk = 0.4, -- ... and stands this deep in the ledge
		tip = 0.6, -- the big one's glowing tip, this share of its side
	},
	-- Props on the terraces, as story groups: { kit model, studs along the ring, studs outward, yaw, scale }.
	groups = {
		PoolSide = { { "Pool", 0, 0, 180, 1 }, { "ReedPerch", 11, 4, 30, 1 }, { "CrystalLantern", -11, 5, 180, 1 }, { "GlowFlowers", -6, -10, 20, 1 }, { "SteppingCrystals", 5, -10, 180, 1 } },
		Meadow = { { "GlowFlowers", 0, 0, 0, 1.2 }, { "TealFern", 6, 3, 40, 1.2 }, { "CrystalSmall", -3, 6.5, 70, 1.2 }, { "GlowFlowers", 8, -6, 90, 1 }, { "CrystalLantern", -10, -2, 180, 1 } }, -- five props (one fern fewer)
		Cluster = { { "CrystalLarge", 0, 2, 20, 1.15 }, { "CrystalSmall", 11, -5, 100, 1.3 }, { "CrystalSmall", -11, 5, 220, 1.1 }, { "GlowTree", 5, 15, 300, 1 }, { "GlowFlowers", -5, -8, 10, 1 } }, -- a tree for scale (B02-14: the fern read as a 3-stud tree next to the avatar)
		Grove = { { "TealTreeM", -6, 0, 30, 1 }, { "CrystalLarge", 7, 3, 250, 1 }, { "TealFern", 0, -8, 0, 1.3 }, { "CrystalLantern", 11, -7, 180, 1 }, { "GlowFlowers", -9, -9, 60, 1 } },
		Forest = { { "TealTreeL", -9, 2, 80, 1 }, { "TealTreeM", 9, 5, 200, 1.05 }, { "CrystalLarge", 0, -8, 140, 1.1 }, { "CrystalLantern", -8, -11, 180, 1 }, { "TealFern", 17, -8, 300, 1.2 } },
		Thicket = { { "TealTreeL", -7, 4, 150, 0.95 }, { "TealTreeM", 8, 2, 20, 0.9 }, { "CrystalSmall", 0, -9, 60, 1.5 }, { "CrystalLarge", -15, -7, 300, 0.9 }, { "GlowFlowers", 9, -10, 0, 1.2 } }, -- a tall tree whose light top rises into the top floor's strip (B02-01)
		Shore = { { "CrystalLarge", 0, 3.5, 0, 0.8 }, { "CrystalSmall", 8.5, 2.5, 0, 1.5 }, { "GlowFlowers", -8, 2, 0, 1.2 } }, -- at the lower terrace's lip; three bigger pieces instead of three small ones (B02-05: specks on a phone); nothing nearer the axis than ring 68.7
		-- CP3 review B02-05, B02-14: trees between the heroes, taller than the avatar
		Stand = { { "GlowTree", -5, 2, 20, 1 }, { "GlowTree", 7, -1, 110, 0.85 }, { "CrystalSmall", 1, -8, 60, 1.4 }, { "GlowFlowers", -7, -8, 0, 1 }, { "TealFern", 9, 7, 200, 1.2 } },
		-- B02-05: big crystals growing out of the lower cliff's foot, under a vein (up to 24 studs tall)
		Outcrop = { { "CrystalLarge", 0, 0, 0, 1.7 }, { "CrystalLarge", -14, -2, 0, 1.15 }, { "CrystalSmall", 13, -1, 0, 1.6 }, { "GlowFlowers", 3, -11, 0, 1.2 }, { "TealFern", -6, -11, 140, 1.1 } },
		-- B02-11: the shelf behind the landing, seen over its back rail: a big crystal cluster and a tall tree
		Landing = { { "CrystalLarge", -8, 0, 20, 1.4 }, { "TealTreeL", 7, 3, 80, 0.9 }, { "CrystalSmall", -1, -9, 60, 1.3 }, { "GlowFlowers", 6, -10, 0, 1.2 }, { "CrystalLantern", -15, -10, 180, 1.2 } },
		-- XB-06: the lit cluster seen from the rim
		Beacon = { { "CrystalBeacon", 0, 0, 15, 1 }, { "CrystalSmall", -12, 3, 80, 1.3 } },
	},
	-- Where the groups go: { group, angle, ring, terrace }. Five places, each with its hero, quiet ground between them
	-- (CP2 council: the even rhythm made every direction look the same); trees and outcrops in three of the gaps (CP3
	-- review B02-05: the lower cliff and terrace were bare), a beacon grove in the fourth (XB-06).
	-- Nothing stands under the landing's deck (within 12.5 degrees of north on the inner ring).
	-- (Shores at 314, 40 and 118, not 318, 44 and 115: clear of their places' wider pieces.)
	-- Fix round 3: the Grove moves from 182 to 162 (the crown's pool and strands are at 180 now), the Crown Pool's Forest
	-- from 174 to 150 (from the top floor its tree tops showed through the crown), the arch's Thicket from 280 to 296
	-- (the gate at 270 reaches to 281), and the outcrop at 218 is gone (the fall at 210 has its pool there; and thinner
	-- clutter at the rim, the seats' ask).
	placements = {
		{ "Meadow", 322, 80, 1 }, { "Forest", 334, 142, 2 }, { "Shore", 314, 70, 1 }, { "Landing", 0, 146, 2 }, -- Organ Landing, and the shelf behind the landing
		{ "PoolSide", 58, 82, 1 }, { "Thicket", 58, 142, 2 }, { "Shore", 40, 70, 1 }, -- North Falls
		{ "Stand", 72, 102, 1 }, -- trees between North Falls and Geode Hall
		{ "Cluster", 96, 78, 1 }, { "Forest", 118, 142, 2 }, { "Shore", 118, 70, 1 }, -- Geode Hall (the Forest at 118, not 110: clear of the bigger geode)
		{ "Outcrop", 140, 118, 1 }, -- under the vein at 140
		{ "Meadow", 152, 80, 1 }, { "Grove", 162, 110, 1 }, { "PoolSide", 204, 82, 1 }, { "Forest", 150, 142, 2 }, { "Shore", 178, 70, 1 }, -- Crown Pool
		{ "Cluster", 246, 78, 1 }, { "Thicket", 296, 142, 2 }, { "Shore", 270, 70, 1 }, -- Twin Falls Arch
		{ "Beacon", 300, 78, 1 }, { "Stand", 302, 104, 1 }, -- the beacon grove
	},
	beacon = { angle = 300, ring = 78, light = { range = 22, brightness = 1.4, at = 10 } }, -- the light inside the beacon's big crystal (22 studs from 18 above the band's bottom: it does not reach the band below)
	animalSpots = { 20, 130, 234, 287.5 }, -- on the lower terrace, in the gaps (130, not 126: clear of the Shore at 118)
	animalSpotOut = 72,
	-- { angle, ring, height above the band's bottom, yaw, scale }; in the places, none over the landing. Fix round 3: none
	-- (the seats read them from below as flat slabs floating round the heroes; the wings at north are the biome's
	-- dragonfly now). The kit keeps the Dragonfly model.
	dragonflies = {},
	motes = { -- slow drifting motes: one emitter plate per place they drift over, low over the lower terrace
		angles = { 45, 175, 265 }, ring = 92, plate = Vector3.new(60, 1, 40), above = 12,
		rate = 4, lifetime = { 6, 9 }, speed = { 0.3, 1.6 }, size = { 0.6, 0.3 }, transparency = { 0.1, 0.4 }, fade = 0.2, spread = 70, accel = Vector3.new(0, 0.25, 0), spin = 60, sizeJitter = 0.5, emission = 1,
	},
	-- Crystal spires on the far wall's rock top, against the dark haze (CP3 review B02-06: wide stepped triangles in
	-- two rows read as a pine skyline at dusk): one row of narrow stepped spires of varied height, each with a shorter
	-- companion, a glowing glint on some tips. Each spire and its companion stay on one flat side of the ring (most at a
	-- side's middle), none behind the falls (15, 45, 210, and the gate's at 270), the geode (78 to 102), the crown (168 to
	-- 192), the gate (259 to 281) or the wings (343 to 355) as the top floor sees them (fix round 3 positions).
	-- { angle, height, width, { companion's along, height, width }, glint }. The rock's top is 20 under the ceiling, so a
	-- spire with a glint stays at 18 or less (a 19 put its glint 0.4 into the slab).
	-- Fix round 3: 210 (behind the moved fall), 274 and 285 (behind and beside the gate at 270) and 345 (behind the wings)
	-- are gone, so nothing stands behind a compass piece as the top floor sees it.
	far = {
		spires = {
			{ 30, 17, 5, { 5, 9, 3 }, true }, { 60, 11, 4, { -4, 6, 3 } }, { 120, 15, 5, { 5, 8, 3 }, true }, { 135, 10, 4, { -4, 6, 3 } },
			{ 225, 12, 4, { 4, 7, 3 } }, { 236, 9, 4, { -4, 5, 3 } },
			{ 300, 12, 4, { 4, 7, 3 } }, { 315, 18, 6, { -5, 11, 4 }, true }, { 330, 11, 4, { 4, 6, 3 } },
		},
		-- each spire block and glint stands on the wall's face with this small gap behind it (it stood 1.2 off the wall
		-- and read as a cut-out floating in front of it, against the fix brief's lesson 4)
		steps = 3, shrink = 0.55, thickness = 1, gap = 0.05, glint = 1.4,
	},
	texture = { square = "rbxasset://textures/particles/SquareParticle.png", smoke = "rbxasset://textures/particles/smoke_main.dds", sparkle = "rbxasset://textures/particles/sparkles_main.dds" },
}
