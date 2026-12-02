-- research/phase3/impl/b02_config.luau, by impl-b02 (2026-12-01).
-- The full replacement of `Config.B02 = { ... }` in gen/WorldConfig.luau (from the line `Config.B02 = {` to its closing
-- `}`, today L1249-1572), for fix_b01_b02_spec_v002.md. The banner above the block is unchanged.
-- What changed against the current block, by spec section:
--   4.2  lead: chain 7 -> 3, chainLinks 2 -> 0, bandHeight 8 -> 5, jewel (4, 4, 1.2) -> (3, 3, 1), crest removed,
--        point (5, 7, 5), (3.4, 5, 3.4) -> (6, 10, 6), (4, 6, 4), pointTip 2.2 -> 2, new anchor (6, 1, 6).
--        pillar.glints { 20, 48, 76, 100 } -> { 20, 48, 76, 104 }.
--   6.2  groups (Meadow and Thicket five props each, new Shore), placements (36 -> 17, five places), animalSpots
--        37.5 -> 20, wallCrystals (18 -> 17, by place), veins 68 -> 52, 142 -> 170, 225 -> 240, dragonflies (8 -> 7),
--        motes.angles { 75, 165, 255, 345 } -> { 45, 175, 265 }.
--   7.2  canopy and hanging -> stalactite, stalactites, crystal, crystalClusters; pillar.collar -> root, rootCrystal,
--        rootCrystals; pillar.clear and pillar.clearRing removed (only the old ceiling read them); colours stalA, stalB.
--   9    trim in the 1-stud form; colour trimGlow (38, 120, 92).
--   10   plate (10, 34, 40) -> (56, 104, 110); plateText (190, 255, 236) -> (220, 255, 245).
--   11   fall.streak and fall.streaks (foam streaks); drops speed { 15, 19 } -> { 13, 20 }, spread 4 -> 10, spin 0 -> 30,
--        sizeJitter 0.35, lifetime now { 0.85, 1 } as shares of the fall time (Biome02.drops; the spec's 0.85 moved
--        out of the code); mist spin 20 -> 40, sizeJitter 0.3; sparkle sizeJitter 0.5; motes speed { 0.5, 1.2 } ->
--        { 0.3, 1.6 }, spin 30 -> 60, sizeJitter 0.5 (sizeJitter needs impl-b01's Biome.emitter change). Dragonfly
--        kit rows (flat wings at +-2.5). geodeA (64, 100, 112) -> (96, 128, 146), geodeB (48, 80, 92) -> (78, 108, 128).
--        rose and roseDark -> peach (255, 208, 176) and peachDark (226, 160, 130) everywhere (pastels, pillar 214, the
--        kit's shards, wall crystals); flowerA (255, 186, 216) -> (214, 196, 255). Kit Pool.Water glowNeon -> waterNeon.
--        recess (46, 42, 96) -> (76, 72, 138). Backdrop's lowest band back5 -> rockFoot (30, 88, 100).
-- Nothing outside this block changes for B02 (the Config.Shared edits are in shared_config.luau).
Config.B02 = {
	index = 2,
	key = "CrystalFalls",
	name = "Crystal Falls",
	folder = "B02_CrystalFalls",
	seed = 202,
	strongTile = true, -- the strong tile, for a dark wall
	ceilingTile = true, -- the slab's underside gets our tile (CP2 review: a near-black ceiling read as a void)
	terraces = {
		{ floor = 8, inner = 64, outer = 128 }, -- wide lower terrace: glowing pools, a meadow, crystal clusters
		{ floor = 64, inner = 128, outer = 160 }, -- upper shelf: the crystal forest
	},
	-- the far wall, top first: { height, colour, tile }. Haze above, rock with our tile below. The lowest band is
	-- rockFoot, not the palette's back5 (luminance 0.031: near-black).
	backdrop = { ring = 160, bands = { { 10, "back1" }, { 10, "back2" }, { 12, "back3", tile = true }, { 12, "back4", tile = true }, { 12, "rockFoot", tile = true } } },
	rockTop = 36, -- the far wall is rock up to this height above the shelf (its three lower bands)
	-- the trim ring, top first: a 1-stud glow line at half strength under a 1-stud dark line (CP2: the 2-stud full glow
	-- clipped to flat cyan, the largest and brightest shape in view)
	trim = { { 2, "trimDark" }, { 4, "cap", tile = true }, { 1, "trimDark" }, { 1, "trimGlow", neon = true } },
	nameSides = { 6, 12, 18 },
	pastels = { "lilac", "aqua", "peach", "ice" }, -- the crystal colours; each has a darker "<name>Dark" (peach, not rose: pink hues are Blossom Valley's)
	colors = {
		ceiling = Color3.fromRGB(34, 92, 96),
		trimDark = Color3.fromRGB(38, 80, 94), -- never near-black: the band read as a crack between the shells
		trimGlow = Color3.fromRGB(38, 120, 92), -- the glow at x0.5 (Neon chart #00DA79; re-measure under this biome's preset): the trim line and the ceiling's glowing tips
		plate = Color3.fromRGB(56, 104, 110), -- mid-dark (was 10, 34, 40: rendered black): over the near-black line, under the crown's band; no light plate in a dark biome
		plateText = Color3.fromRGB(220, 255, 245), -- text contrast 5.8:1
		lilac = Color3.fromRGB(201, 166, 255),
		lilacDark = Color3.fromRGB(160, 124, 220),
		aqua = Color3.fromRGB(150, 236, 226),
		aquaDark = Color3.fromRGB(96, 196, 196),
		peach = Color3.fromRGB(255, 208, 176), -- (was rose 255, 186, 216: a pink hue with chroma 0.088)
		peachDark = Color3.fromRGB(226, 160, 130),
		ice = Color3.fromRGB(182, 212, 255),
		iceDark = Color3.fromRGB(138, 170, 232),
		crown = Color3.fromRGB(112, 78, 190), -- the Glimmer Crown's band: darker than the haze behind it, more violet than the ceiling
		crownRim = Color3.fromRGB(236, 226, 255),
		leafA = Color3.fromRGB(24, 110, 96),
		leafB = Color3.fromRGB(34, 136, 112),
		leafC = Color3.fromRGB(16, 84, 80),
		trunkA = Color3.fromRGB(76, 92, 116), -- (was 44, 58, 70: rendered near-black)
		trunkB = Color3.fromRGB(62, 76, 98),
		rock = Color3.fromRGB(62, 100, 110),
		rockDark = Color3.fromRGB(50, 84, 96), -- (was 26, 50, 56: bases and lips rendered near-black, like holes)
		rockFoot = Color3.fromRGB(30, 88, 100), -- the far wall's lowest band (luminance 0.082; the palette's back5 is 0.031)
		stalA = Color3.fromRGB(70, 108, 120), -- stalactite rock: a step lighter than the ceiling (L 0.51 against 0.44), so it reads against it
		stalB = Color3.fromRGB(56, 92, 106),
		stone = Color3.fromRGB(96, 140, 150), -- landmark stone: lighter than the rock wall behind it, so the arch keeps its outline
		stoneDark = Color3.fromRGB(72, 112, 124),
		geodeA = Color3.fromRGB(96, 128, 146), -- the geode's shell: dark, but 0.16 lighter than the wall in Oklab (was 64, 100, 112: as dark as the wall)
		geodeB = Color3.fromRGB(78, 108, 128),
		waterDeep = Color3.fromRGB(24, 110, 110),
		foam = Color3.fromRGB(190, 255, 240),
		flowerA = Color3.fromRGB(214, 196, 255), -- (was 255, 186, 216: pink)
		flowerB = Color3.fromRGB(214, 255, 240),
		lily = Color3.fromRGB(40, 150, 120),
		recess = Color3.fromRGB(76, 72, 138), -- deep indigo, not black (was 46, 42, 96, luminance 0.031; now 0.080)
		beam = Color3.fromRGB(120, 200, 180), -- the shaft of light through the Glimmer Crown (a Neon part colour, mostly see-through)
		waterNeon = Color3.fromRGB(32, 104, 98), -- the falls and pools as a Neon part colour, dimmer than glowNeon so the sheets keep a shape instead of clipping to flat cyan
		far1 = Color3.fromRGB(110, 147, 180), -- far peaks: the second haze band's colour, seen on the first
		far2 = Color3.fromRGB(44, 116, 128), -- near spires: the rock's top colour, seen on both haze bands
	},
	-- The prop kit (ReplicatedStorage.WorldKit.CrystalFalls). "pop" is the biome's accent (lilac), "glowNeon" its glow and
	-- "oreNeon" its ore colour as Neon part colours. Shards are tilted blocks: no smooth crystal shapes. A tilted shard
	-- starts 0.4 studs up, inside its base, so the base stays the model's lowest part.
	kit = {
		CrystalSmall = {
			{ "Shard", 1.6, 5.4, 1.6, 0, 0.4, 0, "lilac", { rot = { 8, 20, -6 } } }, { "Shard", 1.2, 3.6, 1.2, 1.5, 0.4, 0.6, "aqua", { rot = { -10, 40, 12 } } },
			{ "Shard", 1, 2.6, 1, -1.3, 0.4, -0.8, "peach", { rot = { 12, 10, 14 } } }, { "Base", 4.4, 0.9, 4, 0, 0, 0, "rockDark" },
		},
		CrystalLarge = {
			{ "Shard", 3, 14, 3, 0, 0.4, 0, "aqua", { rot = { 5, 30, -4 } } }, { "Shard", 2.4, 10, 2.4, 2.8, 0.4, 1, "lilac", { rot = { -8, 15, 12 } } },
			{ "Shard", 2, 7.4, 2, -2.6, 0.4, -1, "ice", { rot = { 10, 50, 10 } } }, { "Shard", 1.6, 5, 1.6, 1, 0.4, -2.6, "peach", { rot = { 16, 0, -6 } } },
			{ "Shard", 1.4, 4, 1.4, -1.4, 0.4, 2.6, "lilacDark", { rot = { -14, 25, -8 } } }, { "Glint", 1.2, 1.2, 1.2, 0.2, 11, 0.2, "glowNeon", { neon = true, rot = { 5, 30, -4 } } },
			{ "Base", 8.4, 1.2, 7.6, 0, 0, 0, "rockDark" },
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
		TealTreeM = {
			{ "Trunk", 2.6, 6, 2.6, 0, 0, 0, "trunkA" }, { "Trunk", 2.6, 6, 2.6, 0, 6, 0, "trunkB" }, { "Trunk", 2.6, 6, 2.6, 0, 12, 0, "trunkA" },
			{ "Leaf", 15, 3, 15, 0, 18, 0, "leafA", { soft = true } }, { "Leaf", 11, 3, 11, 1, 21, -1, "leafB", { soft = true } }, { "Leaf", 6.4, 3, 6.4, -1, 24, 1, "leafC", { soft = true } },
			{ "Glint", 1.1, 1.1, 1.1, 5, 16.9, 4, "glowNeon", { neon = true } }, { "Glint", 1.1, 1.1, 1.1, -4.4, 16.9, -5, "oreNeon", { neon = true } },
		},
		TealTreeL = {
			{ "Trunk", 3.2, 7, 3.2, 0, 0, 0, "trunkA" }, { "Trunk", 3.2, 7, 3.2, 0, 7, 0, "trunkB" }, { "Trunk", 3.2, 7, 3.2, 0, 14, 0, "trunkA" }, { "Trunk", 3.2, 7, 3.2, 0, 21, 0, "trunkB" },
			{ "Leaf", 20, 3.6, 20, 0, 28, 0, "leafC", { soft = true } }, { "Leaf", 15, 3.6, 15, -1, 31.6, 1, "leafA", { soft = true } }, { "Leaf", 9, 3.6, 9, 1, 35.2, -1, "leafB", { soft = true } },
			{ "Glint", 1.2, 1.2, 1.2, 7, 26.8, -6, "glowNeon", { neon = true } }, { "Glint", 1.2, 1.2, 1.2, -6, 26.8, 7, "oreNeon", { neon = true } },
		},
		Dragonfly = { -- a blocky dragonfly: a body and four flat wings on the grid; it hangs still in the air (no scripts)
			{ "Body", 1, 1, 4, 0, 0, 0, "glowNeon", { neon = true } }, { "Head", 1, 1, 1, 0, 0, -2.5, "lilac" },
			{ "Wing", 4, 1, 2, 2.5, 0, -1, "aqua" }, { "Wing", 4, 1, 2, -2.5, 0, -1, "aqua" },
			{ "Wing", 4, 1, 2, 2.5, 0, 1.2, "lilac" }, { "Wing", 4, 1, 2, -2.5, 0, 1.2, "lilac" },
		},
	},
	-- Flow features: four free-standing crystal pillars from the lower terrace to the ceiling.
	-- not 90 degrees apart, and not all alike (CP2 review: the four quarters read as one copied four times)
	pillars = {
		{ angle = 30, ring = 108, color = "lilac", dark = "lilacDark", scale = 1 }, { angle = 112, ring = 112, color = "aqua", dark = "aquaDark", scale = 0.85 },
		{ angle = 214, ring = 106, color = "peach", dark = "peachDark", scale = 1.12 }, { angle = 287, ring = 110, color = "ice", dark = "iceDark", scale = 0.92 },
	},
	pillar = {
		shaft = 11, -- the main shaft's side; it is turned 45 degrees, so a corner faces the pit
		turn = 45,
		segments = 4, -- the shaft is this many blocks, each a little narrower and turned a little further; the top one is the light pastel
		taper = 0.9,
		twist = 9,
		foot = Vector3.new(17, 2, 17),
		shards = { -- the shards that lean against it: { side, height, studs along the ring, studs towards the pit, tilt along, tilt across }
			{ 7, 62, 6.5, -1, -7, 4 }, { 5.4, 40, -6, 2, 9, -5 }, { 4, 24, 2, 6.5, 4, 12 }, { 3.4, 16, -4, -6, -10, -9 }, { 3, 12, 7, 5, -12, 10 },
		},
		shardTurn = 37, -- each shard is turned this much further round its own axis
		glints = { 20, 48, 76, 104 }, -- heights of the glowing blocks set into the shaft's pit-side corner; the top one 8 under the ceiling, in the top floor's first-sight strip
		glint = 2.4,
		root = Vector3.new(18, 2, 18), -- rock where the shaft meets the ceiling (was a leaf collar); its width times the pillar's scale
		rootCrystal = 2, -- the root's crystals are this thick, turned 45 degrees, the first in the pillar's light pastel and the others dark
		rootCrystals = { { 7, 2, 6 }, { -6, 5, 8 }, { 1, -7, 5 } }, -- { along, towards the pit, length }; the place times the pillar's scale
	},
	-- The lead landmark: the Glimmer Crown, a giant upside-down crown hanging from the ceiling on three chains, its
	-- crystal strands reaching down to 16 studs above the lower terrace, a shaft of light through them into a pool.
	-- First sight (fix spec P3): the band hangs wholly above the top floor's eye (8.26 under the ceiling) and the points
	-- below it, so the top floor sees a thin band with eight teeth (CP2: a box with lights across the eye line).
	lead = {
		angle = 165, ring = 104,
		chain = 3, -- the chains' length under the ceiling: the band hangs 3 to 8 under (CP2: 7, the band 7 to 15 under)
		chainSize = 2.4, -- thick and pale, so the crown visibly hangs (1.4 and blue-grey vanished against the ceiling)
		anchor = Vector3.new(6, 1, 6), -- a pale plate where each chain meets the ceiling (no halo: a 48-stud pale plate would read as a light blob from below)
		chainAt = 17.5, -- the chains hold the band this far from the crown's axis ...
		chainTurn = 60, -- ... at this direction and every 120 degrees from it
		chainLinks = 0, -- glowing links on each chain: none, no room on a 3-stud chain under its anchor plate
		link = 1.8, -- a link's width as a multiple of the chain's
		sides = 8, -- the band is an octagon ...
		across = 40, -- ... this far across its flats
		bandHeight = 5,
		bandThickness = 5,
		rim = 1, -- pale rims above and below the band, this tall and this much wider (they sit 2 to 3 and 8 to 9 under)
		rimOver = 0.7,
		jewel = Vector3.new(3, 3, 1), -- one glowing jewel on each side of the band, turned 45 degrees into a diamond (4.24 tall: it fits the band)
		-- no crest: the band's top rim is 2 under the ceiling, no room for spires over it
		point = { Vector3.new(6, 10, 6), Vector3.new(4, 6, 4) }, -- the crown's points hang down from the band's corners (it is upside down); the first one 9 to 19 under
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
		light = { range = 56, brightness = 1.3, below = 16 },
	},
	arch = { -- Twin Falls Arch: a rock arch on the shelf; the third waterfall runs under it and over the lip in two falls
		angle = 255, ring = 137,
		pierSide = 15,
		pier = { Vector3.new(11, 14, 11), Vector3.new(9.6, 12, 9.6), Vector3.new(8.4, 10, 8.4) },
		lintel = { { -9.5, 7, 30, 8 }, { 9.5, 7, 30, 8 }, { 0, 13, 34, 8 } }, -- { along, width, underside above the shelf, thickness }; the last is the keystone
		lintelDepth = 9,
		moss = 1, -- a leaf cap on the piers and the keystone, this thick and this much wider
		mossOver = 1,
		crest = { { -4, 2.6, 4 }, { 0, 3.4, 5.5 }, { 4, 2.6, 3.5 } }, -- crystals on the keystone: { along, side, height }
		crestTip = 1.4,
		trim = 0.8, -- a glowing line round the opening, on the side that faces the pit
		basin = Vector3.new(26, 0.5, 5.5), -- the water gathers at the shelf's lip ...
		splitter = Vector3.new(9, 5, 5), -- ... and a rock in the middle parts it
		splitterCrystal = Vector3.new(2.6, 6, 2.6),
		twin = 8.5, -- each fall's middle, this far either side of the rock
		twinWidth = 6,
		poolOut = 117,
		pool = Vector3.new(40, 0.5, 20),
		light = { range = 44, brightness = 1.1, at = 22, out = 7 },
	},
	geode = { -- Geode Hall: a giant cracked geode on the shelf, dark outside, lilac crystals inside
		angle = 90, ring = 143,
		layers = { { 26, 6 }, { 34, 7 }, { 38, 8 }, { 36, 8 }, { 28, 7 }, { 18, 6 } }, -- { width, height } of the stacked layers, bottom first
		depth = 0.7, -- a layer's depth as a share of its width
		crack = { 5, 9, 12, 10, 7, 3 }, -- the crack's width in each layer, on the side that faces the pit
		inset = 3, -- the lilac lining stands this far back from the layer's face
		druse = 1.6, -- a glowing block on the lining in every layer
		shards = { { -3, 4, 12, 2.4, 8 }, { 2.6, 7, 15, 2.8, -6 }, { 0, 15, 9, 2, 14 }, { -4, 21, 7, 1.8, -12 }, { 3.6, 19, 8, 2, 10 } }, -- { along, up, length, side, tilt }
		shardLean = 55, -- how far they lean out of the crack, from upright
		shardSunk = 1.5,
		shardTip = 0.8, -- a glowing tip, this share of the shard's side
		light = { range = 44, brightness = 1.2, at = 16, out = 4 },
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
	-- Two glowing waterfalls out of the far wall's rock, across the shelf and down the wall on ring 128 into pools
	-- (the third is the Twin Falls Arch's).
	falls = { 45, 195 },
	fall = {
		dropInset = 1, -- the unseen plate that drops the water is this much narrower than the sheet
		width = 9,
		sheet = 1.2,
		streak = Vector3.new(1, 0, 0.4), -- two foam streaks down every sheet, in front of it and as tall as it (CP2 review: the falls read as glowing bars)
		streaks = { -2.5, 2 }, -- the streaks' middles, studs along the sheet from its middle
		spring = Vector3.new(13, 4, 3), -- the rock lip the water comes out from under, at the top of the far wall's rock
		springFoam = Vector3.new(10, 1.4, 2.4), -- the white water where it leaves the lip
		foam = Vector3.new(11, 2.4, 3),
		stream = 0.5,
		pool = Vector3.new(24, 0.5, 19),
		poolOut = 117.5,
		deepShare = 0.6,
		deepLift = 0.04,
		rock = Vector3.new(3.4, 2.4, 3),
		dropPlate = 0.4,
		mist = { rate = 4, lifetime = { 2, 3.2 }, speed = { 2, 4 }, size = { 3, 6 }, transparency = { 0.6, 0.92 }, fade = 0.15, spread = 35, accel = Vector3.new(0, 1.5, 0), spin = 40, sizeJitter = 0.3, emission = 0.4 },
		-- the drops' lifetime is a pair of shares of the time a drop takes to fall its whole sheet (Biome02.drops), so they
		-- end along the sheet's lower part; varied speed, spread, spin and size, so they no longer read as dashes (CP2 review)
		drops = { rate = 6, lifetime = { 0.85, 1 }, speed = { 13, 20 }, size = { 0.7, 0.5 }, transparency = { 0.1, 0.4 }, fade = 0.05, spread = 10, spin = 30, sizeJitter = 0.35, emission = 0.6 },
		sparkle = { rate = 2, lifetime = { 2.5, 4 }, speed = { 0.6, 1.4 }, size = { 0.5, 0.2 }, transparency = { 0, 0.3 }, fade = 0.2, spread = 60, accel = Vector3.new(0, 0.4, 0), spin = 90, sizeJitter = 0.5, emission = 1 },
	},
	-- Crystal veins: glowing stepped lines on both walls. Wall 1 is the wall on ring 128 (foot: the lower terrace),
	-- wall 2 the far wall (foot: the shelf). { angle, wall, start above its foot, steps, colour, 1 = climbs clockwise }
	veins = {
		{ 12, 1, 6, 9, "glowNeon", 1 }, { 52, 1, 22, 8, "oreNeon", -1 }, { 100, 1, 4, 7, "glowNeon", 1 }, { 170, 1, 20, 8, "oreNeon", -1 }, { 240, 1, 8, 9, "glowNeon", 1 },
		{ 288, 1, 24, 7, "oreNeon", -1 }, { 350, 1, 10, 8, "glowNeon", 1 },
		{ 187, 2, 10, 6, "glowNeon", -1 }, { 268.5, 2, 6, 6, "oreNeon", 1 }, { 359, 2, 12, 6, "glowNeon", -1 },
	},
	vein = { step = Vector3.new(4, 0.9, 0.5), rise = 3.4 },
	-- Crystals that grow out of the walls, by place (none in the empty ground). { angle, wall, height above its foot, colour }
	wallCrystals = {
		{ 322, 2, 18, "ice" }, { 334, 2, 26, "lilac" }, { 346, 2, 14, "aqua" }, -- Organ Landing
		{ 36, 1, 30, "lilac" }, { 56, 1, 20, "aqua" }, { 50, 2, 24, "ice" }, -- North Falls
		{ 86, 1, 44, "peach" }, { 104, 1, 30, "aqua" }, { 116, 2, 14, "lilac" }, -- Geode Hall
		{ 152, 1, 36, "lilac" }, { 184, 1, 38, "peach" }, { 212, 1, 24, "ice" }, { 158, 2, 22, "aqua" }, { 176, 2, 12, "lilac" }, -- Crown Pool
		{ 262, 1, 36, "ice" }, { 276, 1, 44, "peach" }, { 290, 2, 26, "aqua" }, -- Twin Falls Arch
	},
	wallCrystal = {
		socket = Vector3.new(4.4, 3.6, 1.4), -- the rock the shards grow from, on the wall's face (without it they seemed to hover)
		shards = { { 2.6, 9, 20 }, { 2, 6, -24 }, { 1.6, 4.4, 50 } }, -- { side, length, turn round the wall's normal }
		lean = 62, -- how far they lean out of the wall, from upright
		sunk = 1,
		tip = 0.8,
	},
	alcoves = { -- { angle, wall, height of the ledge above the wall's foot }; each ledge holds an animal spot
		{ 33, 1, 10 }, { 80, 1, 28 }, { 112, 1, 42 }, { 208, 1, 12 }, { 274, 1, 30 }, { 312, 1, 14 }, { 72, 2, 6 }, { 243, 2, 6 },
	},
	alcove = { recess = Vector3.new(8, 7, 0.6), ledge = Vector3.new(9.4, 1, 3.2), arch = Vector3.new(9.4, 1.4, 1), spot = Vector3.new(3, 0.3, 3), archColor = "rock", spotColor = "leafB" },
	-- The ceiling: rock stalactites in threes, and pastel crystals hanging in threes and fives over the three springs and
	-- beside the Glimmer Crown (CP2: leaf slabs read as empty frames; crystals were sprinkled evenly). 2 to 18 studs under.
	stalactite = { blocks = { 6, 4, 2 }, tip = 2, turns = { 0, 45, 0 } }, -- the blocks' sides, top first; a glowing tip on some; turned 0 or 45 degrees
	stalactites = { -- { place, angle, ring, root size, items { along, outward, { block heights, top first }, tip } }
		{ "Organ", 326, 86, Vector3.new(16, 2, 16), { { -5, -4, { 4, 4, 4 } }, { 5, 0, { 6, 6, 4 }, true }, { -2, 6, { 4, 2, 2 } } } },
		{ "Geode", 100, 80, Vector3.new(18, 2, 16), { { -6, -3, { 4, 4, 4 } }, { 5, -2, { 6, 6, 4 }, true }, { 0, 5, { 4, 2, 2 } } } },
		{ "Arch", 276, 82, Vector3.new(16, 2, 16), { { -5, 2, { 6, 4, 4 }, true }, { 5, -3, { 4, 4, 2 } }, { 0, 5, { 4, 2, 2 } } } },
	},
	crystal = { side = 4, tip = 2 }, -- hanging crystals 4 thick, turned 45 degrees; a glowing tip under the first (longest) one
	crystalClusters = { -- { place, angle, ring, root size, items { along, outward, length, colour key } }: all pastel; the first is the longest
		{ "NorthFalls", 45, 150, Vector3.new(14, 2, 14), { { 0, 0, 12, "lilac" }, { -4, 4, 8, "aqua" }, { 4, -4, 9, "ice" }, { -4, -4, 6, "peach" }, { 4, 4, 7, "aqua" } } },
		{ "CrownEast", 133, 92, Vector3.new(14, 2, 14), { { 0, 0, 12, "lilac" }, { -4, 3, 8, "ice" }, { 4, -3, 9, "aqua" } } },
		{ "SouthFall", 195, 150, Vector3.new(14, 2, 14), { { 0, 0, 11, "peach" }, { 4, 3, 8, "lilac" }, { -4, -3, 6, "aqua" } } },
		{ "ArchFall", 255, 152, Vector3.new(14, 2, 14), { { 0, 0, 12, "ice" }, { -4, 4, 8, "lilac" }, { 4, -4, 9, "peach" }, { -4, -4, 6, "aqua" }, { 4, 4, 7, "lilac" } } },
	},
	-- Props on the terraces, as story groups: { kit model, studs along the ring, studs outward, yaw, scale }.
	groups = {
		PoolSide = { { "Pool", 0, 0, 180, 1 }, { "ReedPerch", 11, 4, 30, 1 }, { "CrystalLantern", -11, 5, 180, 1 }, { "GlowFlowers", -6, -10, 20, 1 }, { "SteppingCrystals", 5, -10, 180, 1 } },
		Meadow = { { "GlowFlowers", 0, 0, 0, 1.2 }, { "TealFern", 6, 3, 40, 1.2 }, { "CrystalSmall", -3, 6.5, 70, 1.2 }, { "GlowFlowers", 8, -6, 90, 1 }, { "CrystalLantern", -10, -2, 180, 1 } }, -- five props (one fern fewer)
		Cluster = { { "CrystalLarge", 0, 2, 20, 1.15 }, { "CrystalSmall", 11, -5, 100, 1.3 }, { "CrystalSmall", -11, 5, 220, 1.1 }, { "TealFern", 5, 11, 300, 1.1 }, { "GlowFlowers", -5, -8, 10, 1 } },
		Grove = { { "TealTreeM", -6, 0, 30, 1 }, { "CrystalLarge", 7, 3, 250, 1 }, { "TealFern", 0, -8, 0, 1.3 }, { "CrystalLantern", 11, -7, 180, 1 }, { "GlowFlowers", -9, -9, 60, 1 } },
		Forest = { { "TealTreeL", -9, 2, 80, 1 }, { "TealTreeM", 9, 5, 200, 1.05 }, { "CrystalLarge", 0, -8, 140, 1.1 }, { "CrystalLantern", -8, -11, 180, 1 }, { "TealFern", 17, -8, 300, 1.2 } },
		Thicket = { { "TealTreeM", -7, 4, 150, 1.15 }, { "TealTreeM", 8, 2, 20, 0.9 }, { "CrystalSmall", 0, -9, 60, 1.5 }, { "CrystalLarge", -15, -7, 300, 0.9 }, { "GlowFlowers", 9, -10, 0, 1.2 } }, -- five props
		Shore = { { "GlowFlowers", 0, 1, 0, 1 }, { "CrystalSmall", 6, 2, 40, 1.2 }, { "TealFern", -6, 2, 200, 1 } }, -- at the lower terrace's lip (detail at eye height): nothing nearer the axis than ring 68.7
	},
	-- Where the groups go: { group, angle, ring, terrace }. Five places, each with its hero, empty ground between them
	-- (CP2 council: the even rhythm made every direction look the same). Gaps: 12-28, 62-80, 120-145, 218-238, 296-312.
	-- Nothing stands under the landing's deck (within 12.5 degrees of north on the inner ring).
	placements = {
		{ "Meadow", 322, 80, 1 }, { "Forest", 334, 142, 2 }, { "Shore", 318, 70, 1 }, -- Organ Landing
		{ "PoolSide", 58, 82, 1 }, { "Thicket", 58, 142, 2 }, { "Shore", 44, 70, 1 }, -- North Falls
		{ "Cluster", 96, 78, 1 }, { "Forest", 110, 142, 2 }, { "Shore", 110, 70, 1 }, -- Geode Hall
		{ "Meadow", 152, 80, 1 }, { "Grove", 182, 110, 1 }, { "PoolSide", 204, 82, 1 }, { "Forest", 174, 142, 2 }, { "Shore", 178, 70, 1 }, -- Crown Pool
		{ "Cluster", 246, 78, 1 }, { "Thicket", 280, 142, 2 }, { "Shore", 270, 70, 1 }, -- Twin Falls Arch
	},
	animalSpots = { 20, 126, 234, 287.5 }, -- on the lower terrace, in the gaps
	animalSpotOut = 72,
	dragonflies = { -- { angle, ring, height above the band's bottom, yaw, scale }; in the places, none over the landing
		{ 40, 88, 30, 40, 1.4 }, { 150, 90, 30, 300, 1.5 }, { 176, 96, 44, 10, 1.6 }, { 200, 86, 26, 200, 1.4 }, { 248, 92, 34, 120, 1.5 }, { 268, 84, 52, 250, 1.6 }, { 292, 98, 28, 80, 1.4 },
	},
	motes = { -- slow drifting motes: one emitter plate per place they drift over, low over the lower terrace
		angles = { 45, 175, 265 }, ring = 92, plate = Vector3.new(60, 1, 40), above = 12,
		rate = 4, lifetime = { 6, 9 }, speed = { 0.3, 1.6 }, size = { 0.6, 0.3 }, transparency = { 0.1, 0.4 }, fade = 0.2, spread = 70, accel = Vector3.new(0, 0.25, 0), spin = 60, sizeJitter = 0.5, emission = 1,
	},
	-- Silhouettes on the far wall's haze, { angle, width, height }: near spires stand on the rock's top in its colour,
	-- far peaks stand behind them on the second haze band in that band's colour.
	far = {
		spires = { { 8, 10, 16 }, { 30, 7, 11 }, { 68, 12, 18 }, { 98, 8, 13 }, { 126, 11, 17 }, { 160, 7, 10 }, { 180, 12, 19 }, { 212, 8, 12 }, { 238, 11, 16 }, { 272, 7, 11 }, { 290, 12, 18 }, { 318, 8, 13 }, { 346, 10, 15 } },
		peaks = { { 18, 14, 8 }, { 55, 10, 6 }, { 84, 16, 9 }, { 112, 10, 7 }, { 144, 14, 8 }, { 170, 10, 6 }, { 226, 16, 9 }, { 262, 10, 7 }, { 304, 14, 8 }, { 332, 10, 6 } },
		peakBase = 46, -- the peaks start where the top haze band starts, this far above the shelf
		steps = 3, shrink = 0.6, thickness = 1, gap = 0.1,
	},
	texture = { square = "rbxasset://textures/particles/SquareParticle.png", smoke = "rbxasset://textures/particles/smoke_main.dds", sparkle = "rbxasset://textures/particles/sparkles_main.dds" },
}
