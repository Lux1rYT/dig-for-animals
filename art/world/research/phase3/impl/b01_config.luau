-- research/phase3/impl/b01_config.luau, by impl-b01 (2026-12-01).
-- The full replacement of `Config.B01 = { ... }` in gen/WorldConfig.luau (from the line `Config.B01 = {` to its closing
-- `}`, today L976-1232), for fix_b01_b02_spec_v002.md with Max's option A (the lower terrace at +8). The BIOME 1 banner
-- above the block and `Config.BuiltBiomes` stay as they are. Nothing outside this block changes for B01 (the
-- Config.Shared edits of the spec's section 10 are impl-b02's shared_config.luau). Goes with gen/Biome01.luau and
-- gen/BiomeBuild.luau as impl-b01 wrote them on 2026-12-01: the old Biome01 cannot read this block, nor this Biome01
-- the old block.
-- What changed against the current block, by spec section:
--   3    lead: a trunk and five rounded clumps (trunkTop, rootFlare 15 -> 16, branch, branches, layers, clumps,
--        lanterns by clump, skyGlow, light { 46, 0.9, 70, 2 } -> { 40, 1, 96, 8 } in band y). Gone: crowns, crownInner,
--        topTuft, crownLight, crownLightHeight, crownEdge, crownEdgeHeight, branchShare, the old branch vector.
--   4.1  fall.high: the wooden sluice high on the backdrop over the 290 fall.
--   5    colours (the section 5.2 table): ceiling, plate, blossomA-C, trunkA-B, stone, stoneDark, roof, wall, recess,
--        moon, cloud, far1, far2; new leadTop, leadLight, leadBody, leadUnder, skyGlow, trimMid, haze1-4, paper.
--        backdrop: four haze bands (list form). The kit BannerPole's banner pop -> roofLight (the wall banners'
--        colour is in Biome01). petals' colours.
--   6.1  groups: PondSide, Garden and Bridge get a fifth prop; Balcony's two big trees at scale 0.8; new BalconyLow,
--        LipGarden, LipGardenTall; Orchard stays defined but is no longer placed. placements 31 -> 15 (five places).
--        falls 90 -> 125. windows 10 -> 7 (angles). banners every 30 from 7 -> five angles (clear gone). clouds.
--        petals: one plate per place (plates). far.mountains 10 -> 9 in three ranges.
--   7.1  canopy and the old lanterns -> lanterns (bigger paper lanterns, here and on the lead), puff, ceilingClusters;
--        the kit gains PagodaLantern, MoonLantern and MillLantern.
--   8    option A: terraces[1].floor 12 -> 8.
--   9    trim in the 1-stud form { 2 trimDark, 4 trimMid tile, 1 trimDark, 1 glowNeon neon }.
--   10   plate (86, 44, 66) -> (124, 66, 92); plateText unchanged.
--   11   fall.streak, fall.streaks; drops speed { 15, 19 } -> { 13, 20 }, spread 4 -> 10, spin 0 -> 30, sizeJitter 0.35,
--        lifetime now { 0.85, 1 } as shares of the fall time (Biome01.drops; the spec's 0.85 moved out of the code,
--        as impl-b02 did for Crystal Falls); mist spin 20 -> 40, sizeJitter 0.3; petals speed { 1.4, 2.4 } ->
--        { 0.8, 2.6 }, spin 40 -> 80, sizeJitter 0.4. windows: square paper panes with 1-stud bars (frame, pane, bar;
--        glass, cut, glassCut gone). alcove.lamp, alcove.lampAt. gate.moonAt 13 -> 18, gate.moonBar,
--        gate.moonBarLength, gate.light.at 13 -> 28. mill.wheelAt 12 -> 22, mill.flume.
--        New and optional: capTopTile (read by BiomeBuild), left empty: no cap top is tiled until the world session
--        tries one terrace.
-- Against the spec: windows angle 112 -> 111 (on the wall's flat face, Biome.onWall, a 6-wide frame at 112 crosses the
-- corner at 112.5 by 1.9 studs into the next side; at 111 it ends 0.4 short of it; still 6.7 studs from the banner at
-- 108). fall.proud removed (nothing read it). The middle terrace's comment no longer names the orchard.

Config.B01 = {
	index = 1,
	key = "BlossomValley",
	name = "Blossom Valley",
	folder = "B01_BlossomValley",
	seed = 101,
	strongTile = false, -- the soft tile, for a bright wall
	ceilingTile = true, -- the slab's underside gets our tile (CP2 review: a flat ceiling read as a void)
	terraces = {
		{ floor = 8, inner = 64, outer = 96 }, -- lower terrace: ponds, footbridges, lanterns. At +8, not the bible's +12 (Max, 2026-12-01, option A of the Phase 3 fix spec): the bottom floor faces a 4-stud ledge and the close view sees across this terrace
		{ floor = 36, inner = 96, outer = 128 }, -- middle terrace: the landmarks' feet and the tea garden
		{ floor = 88, inner = 128, outer = 160 }, -- balcony: blossom trees, the waterfalls' sources
	},
	-- the backdrop, top first: four 8-stud haze bands from the ceiling down to the balcony, two to three value steps
	-- under CP2's palette bands (the palette's back1-back5 stay in the bible), so the tree stands lighter than its sky
	backdrop = { ring = 160, bands = { { 8, "haze1" }, { 8, "haze2" }, { 8, "haze3" }, { 8, "haze4" } } },
	-- the transition band, top first: { height, colour }. CP2's orange ring rendered #E68F00 (Oklab C 0.159), 2 studs
	-- tall round the whole pit in every top-floor look: the most saturated shape in view. Now a 1-stud glow under a
	-- 1-stud dark line (glowNeon is the palette's glow at x0.5, on the Neon chart); BiomeBuild builds the lowest
	-- stripe as an exact band, so its corners close.
	trim = { { 2, "trimDark" }, { 4, "trimMid", tile = true }, { 1, "trimDark" }, { 1, "glowNeon", neon = true } },
	nameSides = { 6, 12, 18 }, -- nameplates at east, south and west (north's is the landing's sign)
	capTopTile = {}, -- optional (BiomeBuild; CP2 review R4:102, the ground read as flat colour): the terraces whose cap tops get our tile too, for example { 2 } to try one first; the corner triangles between the sides stay plain
	-- Colours (the Phase 3 value ladder, fix spec section 5; Oklab L in brackets): the Great Blossom Tree's faces are the
	-- lightest large masses, 0.15 or more over the haze and the ceiling behind them; the ceiling, the backdrop, the kit
	-- blossoms and the buildings sit 0.04 or more under the tree's body; nothing is near-black (luminance 0.07 or more).
	colors = {
		ceiling = Color3.fromRGB(186, 166, 178), -- [0.746] darker and cooler than CP2's (236, 208, 196): under haze1 and the tree; the ceiling puffs (blossomA) stand 0.074 over it (BiomeBuild: ceilingTile)
		trimDark = Color3.fromRGB(150, 84, 104),
		trimMid = Color3.fromRGB(170, 198, 150), -- [0.793] the trim's middle stripe (it was the lime cap, C 0.148)
		plate = Color3.fromRGB(124, 66, 92), -- still a dark plate, lifted over the near-black line (was 86, 44, 66: luminance 0.042, now 0.090); text contrast 6.7:1
		plateText = Color3.fromRGB(255, 241, 207),
		leadTop = Color3.fromRGB(255, 242, 247), -- [0.973] the four lead keys are the Great Blossom Tree's alone: the lightest tops ...
		leadLight = Color3.fromRGB(255, 222, 236), -- [0.932]
		leadBody = Color3.fromRGB(255, 198, 222), -- [0.884]
		leadUnder = Color3.fromRGB(214, 128, 166), -- [0.702] ... and the strongest pink, on the undersides
		skyGlow = Color3.fromRGB(120, 110, 86), -- the warm glow set into the ceiling over the tree, a Neon part colour (it needs a row on the Neon chart)
		haze1 = Color3.fromRGB(198, 172, 186), -- [0.771] the backdrop's bands, top first
		haze2 = Color3.fromRGB(186, 158, 176), -- [0.730]
		haze3 = Color3.fromRGB(172, 144, 166), -- [0.686]
		haze4 = Color3.fromRGB(158, 130, 154), -- [0.640]
		paper = Color3.fromRGB(238, 214, 184), -- [0.888] paper windows and the big lanterns' bodies: about the tree's body, under its light layers
		blossomA = Color3.fromRGB(226, 182, 198), -- [0.820] pale: kit trees, ceiling puffs, vines
		blossomB = Color3.fromRGB(204, 156, 176), -- [0.743]
		blossomC = Color3.fromRGB(226, 192, 204), -- [0.840] 0.044 under leadBody
		trunkA = Color3.fromRGB(124, 78, 70), -- [0.474] lifted with trunkB, so the trunk keeps its two browns
		trunkB = Color3.fromRGB(106, 64, 60), -- roots, branches, strings, stems (was 88, 52, 50: near-black)
		stone = Color3.fromRGB(214, 188, 182), -- [0.816] a warmer blush stone (CP2 review: "muddy grey")
		stoneDark = Color3.fromRGB(172, 146, 150), -- [0.685]
		roof = Color3.fromRGB(112, 60, 86), -- lantern caps, window frames and bars, roofs (was 92, 48, 70: near-black)
		roofLight = Color3.fromRGB(128, 70, 92), -- also the banners: the accent stays on small pops only
		wall = Color3.fromRGB(212, 198, 188), -- [0.835] the pagoda's and the mill's walls, under the tree
		wood = Color3.fromRGB(156, 100, 84),
		woodDark = Color3.fromRGB(112, 68, 62), -- [0.436] also the sluice and the mill's lantern: it reads against the haze behind it
		gold = Color3.fromRGB(242, 192, 92),
		water = Color3.fromRGB(64, 208, 200),
		waterDeep = Color3.fromRGB(40, 176, 180),
		fall = Color3.fromRGB(140, 232, 226),
		foam = Color3.fromRGB(240, 255, 252),
		lily = Color3.fromRGB(96, 184, 110),
		vine = Color3.fromRGB(96, 176, 100),
		bamboo = Color3.fromRGB(170, 200, 110),
		moss = Color3.fromRGB(128, 200, 112),
		recess = Color3.fromRGB(150, 96, 116), -- [0.554] the alcoves read lit, not as dark windows (was 104, 56, 78)
		moon = Color3.fromRGB(244, 224, 182), -- [0.913] pale gold, a plain part (on Neon it rendered as a hard yellow); under the tree's light layers
		cloud = Color3.fromRGB(208, 196, 202), -- [0.832] under the tree (white was the lightest thing in view)
		far1 = Color3.fromRGB(128, 100, 128), -- [0.541] silhouettes on the backdrop: 0.10 under haze4, the band their first step stands on ...
		far2 = Color3.fromRGB(142, 114, 146), -- [0.590] ... and 0.10 under haze3
	},
	-- The prop kit (ReplicatedStorage.WorldKit.BlossomValley). "pop" is the biome's own accent, "glowNeon" its glow as
	-- a Neon part colour, "cap" its cap colour.
	kit = {
		BlossomTreeS = {
			{ "Trunk", 2, 5, 2, 0, 0, 0, "trunkA" }, { "Trunk", 2, 4, 2, 0, 5, 0, "trunkB" },
			{ "Crown", 10, 2.6, 10, 0, 9, 0, "blossomA", { soft = true } }, { "Crown", 7, 2.6, 7, 0.6, 11.6, -0.5, "blossomC", { soft = true } },
		},
		BlossomTreeM = {
			{ "Trunk", 3, 5, 3, 0, 0, 0, "trunkA" }, { "Trunk", 3, 5, 3, 0, 5, 0, "trunkB" }, { "Trunk", 3, 5, 3, 0, 10, 0, "trunkA" },
			{ "Crown", 16, 3, 16, 0, 15, 0, "blossomB", { soft = true } }, { "Crown", 12, 3, 12, 1, 18, -1, "blossomA", { soft = true } }, { "Crown", 7, 3, 7, -1, 21, 1, "blossomC", { soft = true } },
		},
		BlossomTreeL = {
			{ "Trunk", 3.6, 6, 3.6, 0, 0, 0, "trunkA" }, { "Trunk", 3.6, 6, 3.6, 0, 6, 0, "trunkB" }, { "Trunk", 3.6, 6, 3.6, 0, 12, 0, "trunkA" },
			{ "Crown", 20, 3.4, 20, 0, 18, 0, "blossomA", { soft = true } }, { "Crown", 15, 3.4, 15, -1, 21.4, 1, "blossomB", { soft = true } }, { "Crown", 9, 3.4, 9, 1, 24.8, -1, "blossomC", { soft = true } },
		},
		StoneLantern = {
			{ "Base", 3, 1, 3, 0, 0, 0, "stoneDark" }, { "Post", 1.4, 3, 1.4, 0, 1, 0, "stone" }, { "Tray", 3, 0.5, 3, 0, 4, 0, "stone" },
			{ "Light", 2.2, 2, 2.2, 0, 4.5, 0, "glowNeon", { neon = true } }, { "Roof", 4, 0.8, 4, 0, 6.5, 0, "roof" }, { "Cap", 1.6, 0.8, 1.6, 0, 7.3, 0, "roofLight" },
		},
		Footbridge = { -- it stands in a pond on purpose: every part may overlap
			{ "Deck", 4.4, 1, 6, -5, 0, 0, "wood", { overlap = true } }, { "Deck", 6, 1, 6, 0, 1, 0, "wood", { overlap = true } }, { "Deck", 4.4, 1, 6, 5, 0, 0, "wood", { overlap = true } },
			{ "Post", 0.7, 2.6, 0.7, -6.6, 1, -2.7, "pop", { overlap = true } }, { "Post", 0.7, 2.6, 0.7, 6.6, 1, -2.7, "pop", { overlap = true } },
			{ "Post", 0.7, 2.6, 0.7, -6.6, 1, 2.7, "pop", { overlap = true } }, { "Post", 0.7, 2.6, 0.7, 6.6, 1, 2.7, "pop", { overlap = true } },
			{ "Rail", 14, 0.5, 0.5, 0, 3.6, -2.7, "pop" }, { "Rail", 14, 0.5, 0.5, 0, 3.6, 2.7, "pop" },
		},
		Pond = {
			{ "Water", 14, 0.4, 10, 0, 0, 0, "water" }, { "Deep", 8, 0.45, 5, 0.6, 0, 0.2, "waterDeep" },
			{ "Stone", 3, 1.6, 2.6, -6.6, 0, -4, "stone" }, { "Stone", 2.2, 1.1, 2, 6.8, 0, 3.8, "stoneDark" }, { "Stone", 2.4, 1.3, 1.8, 5.6, 0, -4.6, "stone" },
			{ "Lily", 2.4, 0.2, 2.4, -3, 0.4, 1.6, "lily" }, { "LilyFlower", 0.8, 0.7, 0.8, -3, 0.6, 1.6, "blossomC" }, { "Lily", 2, 0.2, 2, 2.6, 0.4, -2.2, "lily" },
		},
		BambooFence = {
			{ "Cane", 0.8, 4.2, 0.8, -3.2, 0, 0, "bamboo" }, { "Cane", 0.8, 5, 0.8, -1.6, 0, 0, "bamboo" }, { "Cane", 0.8, 4.4, 0.8, 0, 0, 0, "bamboo" },
			{ "Cane", 0.8, 5.2, 0.8, 1.6, 0, 0, "bamboo" }, { "Cane", 0.8, 4, 0.8, 3.2, 0, 0, "bamboo" }, { "Tie", 7.4, 0.4, 0.5, 0, 2.6, 0, "woodDark" },
		},
		TeaTable = {
			{ "Leg", 2, 1.4, 2, 0, 0, 0, "woodDark" }, { "Top", 5, 0.6, 5, 0, 1.4, 0, "wood" }, { "Pot", 1.1, 1.1, 1.1, 0.4, 2, -0.3, "wall" },
			{ "Cushion", 1.8, 0.6, 1.8, -4.2, 0, 0, "pop" }, { "Cushion", 1.8, 0.6, 1.8, 4.2, 0, 0, "gold" },
			{ "Cushion", 1.8, 0.6, 1.8, 0, 0, -4.2, "blossomB" }, { "Cushion", 1.8, 0.6, 1.8, 0, 0, 4.2, "wall" },
		},
		BannerPole = { -- the banner in roofLight: the accent only on small pops (fix spec P5)
			{ "Pole", 0.8, 16, 0.8, 0, 0, 0, "woodDark" }, { "Arm", 4.4, 0.6, 0.6, 1.8, 14.6, 0, "woodDark" },
			{ "Banner", 3.4, 9, 0.3, 2.2, 5.4, 0, "roofLight" }, { "BannerTip", 3.4, 1, 0.32, 2.2, 4.4, 0, "gold" },
		},
		BoulderStack = {
			{ "Rock", 5, 4, 4.6, 0, 0, 0, "stone" }, { "Rock", 3.4, 3, 3, 0.6, 4, -0.2, "stoneDark" }, { "Moss", 3.8, 0.7, 3.4, 0.6, 7, -0.2, "moss" },
			{ "Rock", 2.2, 1.6, 2, -3.4, 0, 1.4, "stoneDark" },
		},
		SteppingStones = {
			{ "Stone", 2.6, 0.5, 2.6, -5, 0, 0.6, "stone" }, { "Stone", 2.4, 0.5, 2.4, -1.6, 0, -0.5, "stoneDark" },
			{ "Stone", 2.6, 0.5, 2.6, 1.8, 0, 0.4, "stone" }, { "Stone", 2.4, 0.5, 2.4, 5.2, 0, -0.6, "stoneDark" },
		},
		FlowerPatch = {
			{ "Bed", 4.6, 0.3, 4.6, 0, 0, 0, "moss" }, { "Flower", 0.9, 1, 0.9, -1.3, 0.3, -1, "blossomB" }, { "Flower", 0.9, 1.4, 0.9, 1, 0.3, -1.2, "blossomC" },
			{ "Flower", 0.9, 1.1, 0.9, 0.1, 0.3, 0.4, "pop" }, { "Flower", 0.9, 0.9, 0.9, -1.4, 0.3, 1.3, "blossomC" }, { "Flower", 0.9, 1.3, 0.9, 1.4, 0.3, 1.2, "blossomA" },
		},
		Cloud = { { "Cloud", 18, 3, 9, 0, 0, 0, "cloud" }, { "Cloud", 11, 2.6, 7, 4, 2.6, 1, "cloud" }, { "Cloud", 9, 2, 6, -6, 1.6, -1, "cloud" } },
		-- the three places' big ceiling lanterns (hung by Biome01.ceiling, bottom first). Their "Body" and "Glow" parts
		-- count as hanging for BandTests; the glow is one 1-stud band, under a sixth of the lantern
		PagodaLantern = { -- square, under a wide roof with turned-up tips: Pagoda Hill. 15 tall
			{ "Tassel", 2, 1, 2, 0, 0, 0, "gold" }, { "Plate", 12, 2, 12, 0, 1, 0, "roof" },
			{ "Body", 8, 3, 8, 0, 3, 0, "paper" }, { "Glow", 8, 1, 8, 0, 6, 0, "glowNeon", { neon = true } }, { "Body", 8, 4, 8, 0, 7, 0, "paper" },
			{ "Roof", 16, 2, 16, 0, 11, 0, "roof" }, { "RoofTip", 2, 1, 2, -7, 13, -7, "roofLight" }, { "RoofTip", 2, 1, 2, 7, 13, -7, "roofLight" },
			{ "RoofTip", 2, 1, 2, -7, 13, 7, "roofLight" }, { "RoofTip", 2, 1, 2, 7, 13, 7, "roofLight" }, { "Knob", 2, 2, 2, 0, 13, 0, "roofLight" },
		},
		MoonLantern = { -- round and stepped, 12 across (layers of two crossed slabs): Moon Gate Falls. 14 tall
			{ "Tassel", 2, 1, 2, 0, 0, 0, "gold" }, { "Cap", 4, 1, 4, 0, 1, 0, "roof" },
			{ "Body", 8, 2, 4, 0, 2, 0, "paper" }, { "Body", 4, 2, 8, 0, 2, 0, "paper" },
			{ "Body", 12, 3, 6, 0, 4, 0, "paper" }, { "Body", 6, 3, 12, 0, 4, 0, "paper" },
			{ "Glow", 12, 1, 6, 0, 7, 0, "glowNeon", { neon = true } }, { "Glow", 6, 1, 12, 0, 7, 0, "glowNeon", { neon = true } },
			{ "Body", 12, 3, 6, 0, 8, 0, "paper" }, { "Body", 6, 3, 12, 0, 8, 0, "paper" },
			{ "Body", 8, 2, 4, 0, 11, 0, "paper" }, { "Body", 4, 2, 8, 0, 11, 0, "paper" }, { "Cap", 4, 1, 4, 0, 13, 0, "roof" },
		},
		MillLantern = { -- a square cage in dark wood: Mill Falls. 14 tall
			{ "Base", 10, 2, 10, 0, 0, 0, "woodDark" }, { "Body", 8, 3, 8, 0, 2, 0, "paper" }, { "Glow", 8, 1, 8, 0, 5, 0, "glowNeon", { neon = true } },
			{ "Body", 8, 4, 8, 0, 6, 0, "paper" }, { "Post", 1, 8, 1, -4.5, 2, -4.5, "woodDark" }, { "Post", 1, 8, 1, 4.5, 2, -4.5, "woodDark" },
			{ "Post", 1, 8, 1, -4.5, 2, 4.5, "woodDark" }, { "Post", 1, 8, 1, 4.5, 2, 4.5, "woodDark" }, { "Cap", 10, 2, 10, 0, 10, 0, "woodDark" },
			{ "Hook", 2, 2, 2, 0, 12, 0, "woodDark" },
		},
	},
	-- Hero landmarks. Each: where it stands (angle, ring, which terrace) and its own sizes.
	-- The Great Blossom Tree (decision 4, 2026-12-01): a trunk from the lower terrace and five rounded clumps. Only the
	-- centre dome rises into the top floor's view (one dome, not a bar); the side lobes hang lower, so the middle floor
	-- sees a three-lobed crown; the low clump is what the bottom floor sees. Heights are studs above the BAND's bottom.
	lead = {
		angle = 190, out = 86, terrace = 1,
		trunk = Vector3.new(10, 8, 10), -- one trunk segment; segments alternate two browns from the terrace up to trunkTop
		trunkTop = 102, -- the centre dome's underside
		rootFlare = Vector3.new(16, 4, 16),
		branch = 4, -- a branch's thickness
		branches = { { -11, 34, 12, 0 }, { 10, 72, 10, 0 }, { -13, 84, 16, 0 }, { 13, 86, 16, 0 } }, -- { along, bottom, length, towards the pit }: each from the trunk's face to under its clump
		layers = { -- a clump's layers, bottom first: { inset, height, corner cut, colour key }
			L8 = { { 3, 2, 3, "leadUnder" }, { 0, 2, 3, "leadBody" }, { 2, 2, 3, "leadLight" }, { 5, 2, 3, "leadTop" } },
			L10 = { { 4, 2, 4, "leadUnder" }, { 0, 4, 4, "leadBody" }, { 2, 2, 4, "leadLight" }, { 6, 2, 4, "leadTop" } },
			L14 = { { 4, 2, 4, "leadUnder" }, { 0, 6, 5, "leadBody" }, { 2, 2, 5, "leadLight" }, { 5, 2, 4, "leadLight" }, { 9, 2, 3, "leadTop" } },
		},
		clumps = { -- { name, along, bottom, towards the pit, width along the ring, depth across it, layers }; none nearer the axis than ring 70
			{ "LowClump", -15, 38, 0, 30, 24, "L10" },
			{ "MidClump", 13, 76, 2, 24, 20, "L8" }, -- above the middle floor's eye (67.74), so it is seen from below, not side-on
			{ "DomeLeft", -22, 88, 0, 22, 28, "L10" }, -- the side lobes stay under the top floor's sightline
			{ "DomeCentre", 0, 102, 0, 30, 32, "L14" },
			{ "DomeRight", 22, 90, -1, 22, 26, "L10" },
		},
		lanterns = { -- { clump, along, towards the pit, cord }: paper lanterns, each cord inside its clump's lowest layer
			{ "DomeCentre", -6, 10, 6 }, { "DomeCentre", 7, 9, 10 }, { "DomeLeft", -22, 6, 4 }, { "MidClump", 14, 6, 4 }, { "LowClump", -20, 4, 4 },
		},
		skyGlow = { ring = 76, thickness = 1, slabs = { { 36, 8 }, { 28, 12 } } }, -- a glow set into the ceiling in front of the dome's top (rings 70-82): { width along the ring, depth across it } per slab
		light = { range = 40, brightness = 1, at = 96, out = 8 }, -- band y, studs in front of the trunk's middle (it touches no part)
	},
	pagoda = { -- the Lantern Pagoda: five stacked square roofs, each smaller than the one below
		angle = 55, out = 112, terrace = 2,
		base = Vector3.new(27, 3, 27),
		tiers = { 20, 17, 14, 11, 8 }, -- body width of each tier
		body = 7, -- body height
		roofOver = 4, -- a roof reaches this far past its body on every side
		roof = 2, -- roof thickness
		tip = Vector3.new(2.4, 1.4, 2.4), -- the turned-up corner blocks of each roof
		lantern = Vector3.new(1.6, 2, 1.6),
		lanternTiers = { 1, 3, 5 },
		door = Vector3.new(5, 6, 0.6),
		window = Vector3.new(2.6, 3.2, 0.4), -- a lit window on every tier above the door
		spire = { Vector3.new(3, 4, 3), Vector3.new(1.6, 4, 1.6) },
		light = { range = 40, brightness = 0.8, at = 20, out = 3 },
	},
	gate = { -- the Moon Bridge Gate: a stepped arch bridge between two rock towers, a moon window under it, the east fall's stream through it
		angle = 125, out = 113, terrace = 2,
		towerSide = 17, -- each tower's middle, studs either side
		tower = { Vector3.new(14, 18, 14), Vector3.new(12, 16, 12), Vector3.new(10, 12, 10) }, -- stacked, bottom first; our tile on every side
		towerCap = Vector3.new(11.5, 1.6, 11.5),
		arch = { -- { studs along the ring (middle), width, height of its underside above the terrace, thickness }
			{ -9.5, 5, 26, 4 }, { -5, 6, 29, 4 }, { 0, 8, 31, 4 }, { 5, 6, 29, 4 }, { 9.5, 5, 26, 4 },
		},
		archDepth = 7,
		railPost = Vector3.new(0.8, 3, 0.8),
		moonAt = 18, -- the moon's middle above the terrace (CP2: 13; from the middle floor it showed 0.8 degrees, now 3.2): it still fits under the arch (10 to 26 against undersides 26 to 31) and its frame passes 7.5 studs over the stream
		moon = { { 8, 16 }, { 13, 12 }, { 16, 6 } }, -- { width, height } of the stacked slabs that make a round moon
		moonDepth = 1.2,
		moonStep = 0.04, -- each slab is this much deeper than the last, so their faces never share a plane
		ring = 2, -- the frame round the moon is this much bigger
		moonBar = 1, -- two bars across the moon's face, so the disc reads as a window: their thickness ...
		moonBarLength = 14, -- ... and length
		light = { range = 36, brightness = 1, at = 28, out = 3 }, -- under the arch (CP2: 13, its bulb dotted the moon)
	},
	mill = { -- the Waterwheel House, beside the west waterfall
		angle = 290, out = 114, terrace = 2,
		side = -15, -- the house stands this far along the ring from the waterfall's line
		base = Vector3.new(16, 6, 14),
		body = Vector3.new(13, 20, 11),
		roof = { Vector3.new(18, 3, 16), Vector3.new(13, 3, 11), Vector3.new(7, 3, 6) },
		window = Vector3.new(3, 4, 0.5),
		windows = { { -3.2, 9 }, { 3.2, 9 }, { 0, 15 } }, -- lit windows: { studs along the ring, height above the base }
		door = Vector3.new(4, 5, 0.5),
		wheel = 22, -- the wheel's size across
		wheelRim = 3,
		wheelDepth = 4,
		wheelGap = 0.6, -- between the house's base and the wheel
		wheelCorner = 4.4, -- the corner blocks that round the wheel off
		wheelCornerOut = 0.8,
		spoke = 1.6,
		wheelSide = 10.5, -- its middle, studs from the house's middle towards the waterfall
		wheelAt = 22, -- its middle above the terrace: its top (33) meets the flume; 6.5 degrees from the middle floor (CP2: 12, 1.5 degrees; v001: 30, a dry wheel on the roof line)
		-- an overshot wheel: a flume from the fall's upper sheet to the wheel's top (`gap` studs short of the sheet, its
		-- middle `side` studs past the wheel's middle towards the fall; water on it narrower by `wall` each side), and a
		-- sheet as wide from under the wheel's lowest paddle down to the stream
		flume = { width = 4, height = 2, wall = 1, water = 0.5, side = 1.5, gap = 0.1 },
		paddle = Vector3.new(4.6, 1, 5),
		light = { range = 30, brightness = 0.7, at = 16, out = 3 },
	},
	-- Flow features: three waterfalls from the balcony's lip down the back wall, across the middle terrace and down to a
	-- pond on the lower terrace (the east one runs through the Moon Bridge Gate's arch, so the bridge spans water; the
	-- mill's one comes from a wooden sluice high on the backdrop); and one curtain of flowering vines down the back wall.
	falls = { 125, 235, 290 }, -- (the east fall was at 90)
	fall = {
		dropInset = 1, -- the unseen plate that drops the water is this much narrower than the sheet
		width = 10,
		sheet = 1.2, -- thickness
		foam = Vector3.new(12, 2.4, 3),
		source = Vector3.new(14, 0.5, 11), -- the pool on the balcony at the lip
		stream = 0.5, -- thickness of the stream across the middle terrace
		pond = Vector3.new(22, 0.5, 19), -- the pond on the lower terrace
		pondOut = 85.5,
		deepShare = 0.6, -- the darker middle of the pond, as a share of its size ...
		deepLift = 0.04, -- ... and how far it stands above the pond
		rock = Vector3.new(3.4, 2.2, 3),
		dropPlate = 0.4, -- the unseen plates the drops fall from
		streak = Vector3.new(1, 0, 0.4), -- two foam streaks in front of every sheet, as tall as the sheet: { width, -, depth } ...
		streaks = { -2.5, 2 }, -- ... and where they run, studs along the sheet (CP2 review R4:108: plain sheets did not read as water)
		-- the mill's fall leaves a wooden sluice high on the backdrop (first sight, W): at these angles a lip (`spring`) on
		-- two `post`s with a sheet `width` wide between them, from `top` (band y) down to the balcony, then a stream across
		-- the balcony to the source
		high = { angles = { 290 }, top = 112, width = 14, spring = Vector3.new(18, 4, 3), springFoam = Vector3.new(14, 1.4, 2.4), post = Vector3.new(2, 24, 2) },
		-- motion without scripts (ParticleEmitters): mist where the water lands, drops down the sheets. sizeJitter: each
		-- particle's size varies by this share (BiomeBuild.emitter), so the drops stop reading as even dashes
		mist = { rate = 5, lifetime = { 2, 3.2 }, speed = { 2, 4 }, size = { 3, 6.5 }, sizeJitter = 0.3, transparency = { 0.55, 0.9 }, fade = 0.15, spread = 35, accel = Vector3.new(0, 1.5, 0), spin = 40 },
		drops = { rate = 7, lifetime = { 0.85, 1 }, speed = { 13, 20 }, size = { 0.7, 0.5 }, sizeJitter = 0.35, transparency = { 0.1, 0.4 }, fade = 0.05, spread = 10, spin = 30 }, -- lifetime: shares of the time a drop takes to fall its whole sheet (Biome01.drops)
	},
	vines = { angle = 160, strips = 5, strip = Vector3.new(2.2, 0, 0.8), gap = 3.2, proud = 0.6, blossom = Vector3.new(1.4, 1.4, 0.5), blossomEvery = 7, ragged = 2.5 },
	-- Detail built into the back wall (ring 128): square paper windows, lit alcoves at three heights (each holds an animal
	-- spot), stepped stairs and banners under the balcony's lip.
	windows = { angles = { 32, 46, 111, 138, 174, 244, 300 }, at = { 34, 22, 40 }, frame = Vector3.new(6, 6, 1), pane = Vector3.new(4, 4, 0.4), bar = Vector3.new(1, 0, 0.4) }, -- square paper windows with a cross of 1-stud bars, on the wall's flat face (CP2: round orange windows read as coins); `at` cycles the heights above the middle terrace
	alcoves = { -- { angle, which terrace's cliff it is cut into (2 = middle cliff, 3 = back wall), height above that cliff's foot }
		{ 36, 3, 8 }, { 100, 3, 26 }, { 150, 3, 40 }, { 205, 3, 8 }, { 225, 3, 26 }, { 320, 3, 40 }, { 50, 2, 6 }, { 270, 2, 6 },
	},
	alcove = { recess = Vector3.new(8, 7, 0.6), ledge = Vector3.new(9.4, 1, 3.2), arch = Vector3.new(9.4, 1.4, 1), spot = Vector3.new(3, 0.3, 3),
		lamp = Vector3.new(2, 2, 2), lampAt = 2.8 }, -- a glowing lamp on each ledge, this far along from the spot (CP2 review R5:127: dark recesses read as dark windows)
	wallStairs = { { angle = 70, from = 4, steps = 8 }, { angle = 255, from = 6, steps = 8 } }, -- stepped stairs up the back wall
	wallStair = { step = Vector3.new(4.6, 2.6, 3.6), rise = 2.6, run = 4.6 }, -- solid steps that touch each other (thin gapped ones read as loose bricks)
	banners = { angles = { 40, 108, 142, 248, 304 }, size = Vector3.new(4, 11, 0.4), tip = Vector3.new(4, 1.2, 0.42), proud = 0.8 }, -- one per place, each 13 degrees or more from a waterfall or the vines
	-- The ceiling (CP2: flat boards spread evenly read as debris; v001's clumps copied the lead's shape): one cluster per
	-- place, each a big lantern of the place's own shape (kit models), two one-layer blossom puffs and two paper lanterns.
	-- Every piece hangs 0 to 16 studs under the ceiling at rings 66 to 94: the top floor's first-sight strip.
	lanterns = { string = 1, body = Vector3.new(4, 4, 4), cap = Vector3.new(6, 1, 6), tassel = Vector3.new(1, 2, 1) }, -- paper lanterns (here and on the lead)
	puff = { size = Vector3.new(8, 4, 8), cut = 2, stem = 2, color = "blossomA" }, -- one layer: two crossed slabs on a stem (`stem` is its thickness)
	ceilingClusters = { -- { place, angle, ring, items { kind, studs along, studs outward, cord or stem } }; a kind is a kit lantern, "puff" or "lantern"; 1 stud apart or more in plan
		{ "PagodaHill", 70, 78, { { "PagodaLantern", 0, 0, 1 }, { "puff", -18, 4, 4 }, { "puff", 17, -2, 2 }, { "lantern", -12, -9, 3 }, { "lantern", 12, 10, 5 } } },
		{ "MoonGate", 125, 78, { { "MoonLantern", 0, 0, 2 }, { "puff", -15, 2, 2 }, { "puff", 14, 6, 4 }, { "lantern", 10, -9, 3 }, { "lantern", -10, 12, 5 } } },
		{ "MillFalls", 272, 80, { { "MillLantern", 0, 0, 2 }, { "puff", -16, 4, 2 }, { "puff", 15, -3, 4 }, { "lantern", -7, -10, 3 }, { "lantern", 7, 11, 5 } } },
	},
	-- Props on the terraces, as story groups: { kit model, studs along the ring, studs outward from the group's
	-- anchor, yaw, scale }. Yaw 180 faces the pit. Three or five props per group.
	groups = {
		PondSide = { { "StoneLantern", -9, 2, 180, 1 }, { "BoulderStack", 10, 4, 200, 1 }, { "FlowerPatch", -4, -5, 20, 1 }, { "SteppingStones", 0, -8, 180, 1 }, { "BambooFence", 12, -4, 160, 0.8 } },
		Garden = { { "BlossomTreeS", 0, 3, 40, 1 }, { "StoneLantern", 6, -3, 180, 1 }, { "FlowerPatch", -6, -4, 60, 1 }, { "BoulderStack", -9, 5, 110, 0.8 }, { "FlowerPatch", 9, 4, 200, 0.9 } },
		Bridge = { { "Pond", 0, 0, 180, 1 }, { "Footbridge", 0, 0, 180, 1 }, { "StoneLantern", 10, -4, 180, 1 }, { "BlossomTreeS", -11, 5, 220, 1.1 }, { "SteppingStones", 0, -10, 180, 1 } },
		Orchard = { { "BlossomTreeM", -8, 2, 30, 1 }, { "BlossomTreeS", 6, -6, 250, 1.1 }, { "BlossomTreeM", 10, 7, 140, 0.9 }, { "FlowerPatch", -2, -9, 0, 1.2 }, { "BoulderStack", 14, -4, 70, 0.9 } }, -- no longer placed (kept for a denser re-shoot, fix spec 12.7)
		Tea = { { "TeaTable", 0, -4, 180, 1 }, { "BannerPole", -9, 3, 180, 1 }, { "BambooFence", 8, 6, 180, 1 }, { "BambooFence", -2, 8, 180, 1 }, { "StoneLantern", 10, -5, 180, 1 } },
		Balcony = { { "BlossomTreeL", -12, 1, 80, 0.8 }, { "BlossomTreeM", 10, 4, 200, 0.8 }, { "BannerPole", 1, -10, 180, 1 }, { "StoneLantern", -8, -11, 180, 1 }, { "BlossomTreeS", 21, -8, 300, 1.1 } }, -- crowns under the top floor's eye (critique S8)
		BalconyLow = { { "TeaTable", 0, -4, 180, 1 }, { "StoneLantern", 9, -6, 180, 1 }, { "BambooFence", -9, 4, 180, 1 } }, -- nothing above band 96: hidden from the top floor (critique M1)
		LipGarden = { { "FlowerPatch", 0, 0, 0, 1 }, { "StoneLantern", 6, 1, 180, 1 }, { "SteppingStones", -7, 2, 90, 0.8 } }, -- option A (+8): at the lower terrace's lip; nothing nearer the axis than ring 65.8
		LipGardenTall = { { "BlossomTreeS", 6, 4, 40, 1 }, { "StoneLantern", -5, 1, 180, 1 }, { "BambooFence", -13, 2, 90, 0.8 } }, -- option B (+12): tops over the 8-stud ledge (not placed with option A)
	},
	-- Where the groups go: { group, angle, ring, terrace }. Five places, each with its hero, empty ground between them
	-- (CP2 council: the even rhythm made every direction look the same). Gaps: 12-35, 79-106, 146-158, 215-228, 300-348.
	-- Option B (lower terrace kept at +12): the four "LipGarden" entries become "LipGardenTall".
	placements = {
		{ "BalconyLow", 0, 141, 3 }, -- the Landing
		{ "Garden", 42, 81, 1 }, { "Balcony", 60, 141, 3 }, { "LipGarden", 50, 70, 1 }, -- Pagoda Hill
		{ "PondSide", 142, 80, 1 }, { "Balcony", 140, 141, 3 }, { "LipGarden", 118, 70, 1 }, -- Moon Gate Falls
		{ "Bridge", 166, 80, 1 }, { "Tea", 174, 113, 2 }, { "BalconyLow", 168, 141, 3 }, { "BalconyLow", 212, 141, 3 }, { "LipGarden", 182, 70, 1 }, -- Great Blossom Tree
		{ "Bridge", 262, 80, 1 }, { "Balcony", 262, 141, 3 }, { "LipGarden", 272, 70, 1 }, -- Mill Falls
	},
	animalSpots = { 30, 130, 225, 330 }, -- four more animal spots on the lower terrace, at these angles ...
	animalSpotOut = 72, -- ... this far from the pit's axis
	-- Silhouettes on the backdrop: stepped mountains and two far pagoda outlines, one stud in front of the wall.
	far = {
		mountains = { -- { angle, width, height above the balcony }: three ranges behind three places; none behind the tree or the landing. All share one ring, so none may overlap another
			{ 38, 40, 14 }, { 50, 24, 20 }, { 74, 40, 16 }, -- Pagoda Hill: the far pagoda at 62 stands in the gap
			{ 112, 44, 14 }, { 128, 40, 21 }, { 142, 32, 12 }, -- Moon Gate Falls
			{ 234, 36, 13 }, { 262, 48, 19 }, { 278, 24, 14 }, -- Mill Falls: the far pagoda at 248 in the gap; the sluice at 290 stays clear
		},
		steps = 3, shrink = 0.62, thickness = 1, gap = 0.1,
		pagodas = { 62, 248 }, pagodaWidth = 12, pagodaTiers = 4, pagodaTier = 4.4, pagodaBodyShare = 0.62, pagodaRoofOver = 1.5,
	},
	clouds = { { 95, 108, 84 }, { 222, 110, 92 }, { 322, 106, 96 } }, -- small cloud blocks in the open air, one per gap between places: { angle, ring, height above the band's bottom }
	petals = { -- slow falling petals: an unseen emitter plate over two places and one under the tree's centre lobe
		plates = { { 55, 90, 114, Vector3.new(50, 1, 40) }, { 190, 86, 100, Vector3.new(20, 1, 24) }, { 272, 90, 114, Vector3.new(50, 1, 40) } }, -- { angle, ring, band y, size }; the 190 plate fits between the side lobes, so petals fall from the tree
		rate = 5, lifetime = { 12, 15 }, speed = { 0.8, 2.6 }, size = { 0.9, 0.9 }, sizeJitter = 0.4, transparency = { 0, 0 }, fade = 0.08, spread = 25, accel = Vector3.new(0.6, -0.4, 0.3), spin = 80,
		colorA = Color3.fromRGB(244, 200, 214), colorB = Color3.fromRGB(255, 232, 240),
	},
	texture = { square = "rbxasset://textures/particles/SquareParticle.png", smoke = "rbxasset://textures/particles/smoke_main.dds", sparkle = "rbxasset://textures/particles/sparkles_main.dds" },
}
