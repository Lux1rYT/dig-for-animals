--!strict
-- Config.B03, Wafer Cliffs: biome 3's part of WorldConfig (its banner comment stays in WorldConfig.luau).
-- Moved out of WorldConfig.luau on 2026-12-01 unchanged: a ModuleScript's Source holds at most 200,000 characters
-- and WorldConfig reached 201,945 with four biomes. WorldConfig requires this module as Config.B03.
-- Fix round 2 (research/phase3/impl/FIX2_BRIEF.md; review_p3 B03-01 to B03-14, XB-01, XB-02, XB-06, XB-11): four places
-- with their own cake-wall layers (Fountain Terrace N, Sweet Shop E, Cake Court S, Lolly Garden W); the three smaller
-- heroes two to three times bigger on the plateau's front lip, in the candy accent family (candy red, mint, candy blue)
-- with Neon accents; a tiered chocolate fountain whose fall runs down three steps (the cascade), a twin fall and a wide
-- curtain into rimmed basins; J-hooked red and white canes; an icing ledge with drips under the ceiling all round the
-- backdrop; wafer-cookie chandeliers on ropes instead of the icing pours, cotton candy and balloons; a darker ceiling;
-- the terrace tops a calm caramel checker (capTop); a chocolate band under every cap (ledgeShade); a candy gate in the
-- landing's sightline; the kit's pale, tilted sweets replaced by saturated ones on the grid.
-- Fix round 2, after its code review (scratchpad fix2_problems_b03.json): nothing under 2 studs tall near the counter
-- lip (the sprinkle puddle by the S counter lip is a heap of 2-stud sprinkles behind its cupcake, the animal spots are
-- 2-stud pads; B03-10); every cake-wall layer a lighter top lip over its body over a dark under-strip (B03-05, B03-12:
-- the old shade band matched the wafer tile's dark square); in each place's accent colour every third drip under the
-- icing band (XB-02); feet, bases and basin rims that stand off the calm terrace tops; the Sweet Dispenser wider, on one
-- plinth that carries its jars (B03-01); the fountain's bottom bowl in milk chocolate (lesson 5); the Checker Lollies
-- led by mint, so W and E lead with different colours; the kit, the chandeliers, the cascade's steps, the candles, the
-- icing ledge and the gate's drips on the 2-stud grid.
-- Status: run in Studio 2026-12-01 (fix round 2 and its code review: biome 3 rebuilt from these values at 23:53;
-- every world check passes). Before it: the values were run in Studio as part of WorldConfig.

return {
	index = 3,
	key = "WaferCliffs",
	name = "Wafer Cliffs",
	folder = "B03_WaferCliffs",
	seed = 303, -- used only for the jitter of the cake wall's drips
	strongTile = false, -- the soft tile, for a bright wall (BiomePalette[3].tile = "soft")
	ceilingTile = true, -- the sponge underside carries our tile
	terraces = {
		{ floor = 8, inner = 64, outer = 96 }, -- lower terrace: the basins, the Sweet Shop's front, the Layer Cake Tower, the gardens, animal spots
		{ floor = 72, inner = 96, outer = 160 }, -- the plateau, the cake's flat top: the Fountain, the Dispenser, the Lollies, the gate (48 studs of headroom)
	},
	-- The shared fix round 2 keys (BiomeBuild): the terrace tops a calm caramel wafer checker with a cream lip at each pit edge
	-- (XB-01, XB-06: from the rim the band read near white, and at the landing the terrace matched the cream rail, XB-11);
	-- the lowest 2 studs of every cap a chocolate band, so the counter's front is a cream lip over chocolate trim (B03-09)
	-- and the ledges read as steps (B03-05); the landing deck in calm milk chocolate (B03-14: the shared deck was the most
	-- saturated orange in view).
	capTop = "capCalm", capLip = 2, capTopTile = { 1, 2 },
	ledgeShade = { height = 2, color = "choc" },
	landingColors = { deck = "landingDeck", trim = "choc", post = "choc" },
	-- Every foot and base that stands on the calm terrace tops: the canes' and the gate's cookies, the Checker Lollies' bases,
	-- the dispenser jars' bases (and in the kit the lollipops', the rock candy's and the candy jar's). Biscuit stood 1.04:1
	-- against capCalm (Oklab dE 0.015); milk chocolate stands 2.2:1.
	footColor = "milkChoc",
	-- the far wall, top first: caramel under the ceiling (now with our tile, B03-08; the icing ledge hides its top), wafer bands below
	backdrop = { ring = 160, bands = { { 14, "back5", tile = true }, { 18, "back4", tile = true }, { 16, "back3", tile = true } } },
	trim = { { 2, "choc" }, { 4, "cliff", tile = true }, { 2, "caramel" } }, -- a cake's edge; no white stripe over the first sight, no Neon
	nameSides = { 6, 12, 18 },
	colors = {
		ceiling = Color3.fromRGB(190, 144, 96), -- sponge, L 0.69: a tone darker than before (0.78; B03-05), so the walls and the hanging pieces stand off it
		plate = Color3.fromRGB(235, 223, 206), -- a light plate, 0.082 under the hero's white in side light
		plateText = Color3.fromRGB(104, 72, 56),
		icing = Color3.fromRGB(255, 255, 255), -- the Layer Cake Tower only: the lightest thing in the biome
		icingWarm = Color3.fromRGB(235, 223, 206), -- every other icing: the icing band and ledge, wall drips, caps, cupcakes, the gate's lintel
		vanilla = Color3.fromRGB(233, 218, 191), -- the fountain's upper bowls, the basins' rims, the dispenser's panel, macaron filling
		sugar = Color3.fromRGB(246, 238, 226), -- the white of the candy stripes (canes, sticks, awning), L 0.95: under the lead's pure white
		choc = Color3.fromRGB(104, 72, 56), -- luminance 0.079 (above the near-black line), 0.137 from the dig floor
		milkChoc = Color3.fromRGB(140, 96, 70), -- pour lips, streaks, foam, step tops, the choc layers' lips, the caramel layers' under-strips, the fountain's bottom bowl, feet and bases (footColor)
		caramel = Color3.fromRGB(190, 128, 72),
		caramelLight = Color3.fromRGB(222, 162, 100), -- the caramel layers' lips (B03-12)
		biscuit = Color3.fromRGB(212, 160, 102), -- cookies, door and alcove frames, far wafers, the shop counter; never a foot on the terrace tops (footColor)
		wallShade = Color3.fromRGB(168, 130, 94), -- the wafer in deep shade: the under-strip under every chocolate layer and under the icing band (B03-05). L 0.63: 1.65:1 under the wafer tile's dark square (`second`) and 2.3:1 under its light one; the old 214, 170, 112 matched the dark square and vanished. Nothing darker than choc may stand under a choc layer (the near-black line)
		capCalm = Color3.fromRGB(204, 158, 106), -- the terrace tops (capTop): L 0.73, C 0.088 (calmer than the wafer's 0.090), 0.165 from the dig floor
		landingDeck = Color3.fromRGB(150, 108, 80), -- the landing deck: C 0.067 (the shared deck is 0.086)
		-- The candy accent family (XB-02). The heroes, the interactables and the rewards lead with it, and the sweets on the
		-- terraces wear it too (B03-07 asked for sweets that read as sweets: the pale ones read as grey rubble); the cake wall,
		-- the ceiling and the terrace tops stay calm, but for one accent drip in three under the icing band. Each place leads
		-- with a colour of its own (B03-02): candy red at the Sweet Shop (E), mint in the Lolly Garden (W), candy blue at the
		-- cake (S), gold rims and the Sugar Gate's candy-blue drips at the Fountain Terrace (N; N and S face each other across
		-- the pit, so no view holds both). No pink (hue 330-25 is Blossom Valley's): candy red at hue 30.4, mint at 166, candy
		-- blue is the palette's accent (pop)
		candyRed = Color3.fromRGB(238, 66, 46), -- L 0.631, C 0.212
		mint = Color3.fromRGB(96, 216, 172), -- L 0.802, C 0.126
		lemonCandy = Color3.fromRGB(250, 214, 80), -- gumballs and sprinkles only
		-- their Neon part colours: the colour x 0.65 (Config.Hub.neonScale's measured scale); candy blue's is the palette's oreNeon
		candyRedNeon = Color3.new(0.607, 0.169, 0.118),
		mintNeon = Color3.new(0.245, 0.551, 0.438),
		lemonNeon = Color3.new(0.635, 0.545, 0.204),
		goldNeon = Color3.new(0.612, 0.447, 0.176), -- the fountain's caramel-gold rims, (240, 176, 70) x 0.65
		skyLight = Color3.fromRGB(208, 224, 248), -- jar glass
		popLight = Color3.fromRGB(141, 184, 255), -- rock candy beside an animal spot (it hints at the ore)
		flameNeon = Color3.new(0.58, 0.4412, 0.116), -- the intended flame (255, 194, 51) x 0.58 as a Neon part: rendered #FFB900 (Star Side's chart row, close view); Max keeps this amber until a capture under the WaferCliffs preset decides
		flameCore = Color3.new(0.62, 0.584, 0.388), -- the pale core that rises out of every flame, (255, 240, 160) x 0.62 (B03-05)
		recess = Color3.fromRGB(140, 96, 70), -- milk chocolate behind every door and alcove (a near-black recess read as a hole)
	},
	-- Neon part colour of each candy colour (the lollies' glowing cells, the gumballs)
	neon = { candyRed = "candyRedNeon", mint = "mintNeon", pop = "oreNeon", lemonCandy = "lemonNeon" },
	-- The prop kit (ReplicatedStorage.WorldKit.WaferCliffs). Round sweets are stepped: two crossed slabs per tier. Sizes are
	-- multiples of 2 and bottoms even, except details of a stud or less (a sleeve's or a check's 0.2 to 0.4 proud, a 1-stud
	-- fan); large sizes are their own models, never a scale. Every item is turned in 90-degree steps only (B03-07). The
	-- pale gumdrops, cotton candy and balloons are gone. A foot on the terrace is in footColor's milk chocolate.
	kit = {
		BonbonRed = { -- a wrapped sweet, 12 x 6, 6 tall: a candy-red middle, sugar twists pinched at half height, sugar fans
			{ "Sweet", 6, 6, 6, 0, 0, 0, "candyRed" },
			{ "Twist", 2, 2, 2, -4, 2, 0, "sugar" }, { "Twist", 2, 2, 2, 4, 2, 0, "sugar" },
			{ "Fan", 1, 6, 4, -5.5, 0, 0, "sugar" }, { "Fan", 1, 6, 4, 5.5, 0, 0, "sugar" },
		},
		BonbonMint = {
			{ "Sweet", 6, 6, 6, 0, 0, 0, "mint" },
			{ "Twist", 2, 2, 2, -4, 2, 0, "sugar" }, { "Twist", 2, 2, 2, 4, 2, 0, "sugar" },
			{ "Fan", 1, 6, 4, -5.5, 0, 0, "sugar" }, { "Fan", 1, 6, 4, 5.5, 0, 0, "sugar" },
		},
		BonbonBlue = {
			{ "Sweet", 6, 6, 6, 0, 0, 0, "pop" },
			{ "Twist", 2, 2, 2, -4, 2, 0, "sugar" }, { "Twist", 2, 2, 2, 4, 2, 0, "sugar" },
			{ "Fan", 1, 6, 4, -5.5, 0, 0, "sugar" }, { "Fan", 1, 6, 4, 5.5, 0, 0, "sugar" },
		},
		ChocBar = { -- a bar of chocolate half in its red wrapper, 12 x 6.4, 2.6 tall: four raised squares on its bare half (details);
			-- the wrapper 0.2 proud of the bar on top and at both sides and 2 studs past its end (no two end faces in one plane)
			{ "Bar", 10, 2, 6, -1, 0, 0, "choc" },
			{ "Square", 2, 0.6, 2, -4.5, 2, -1.5, "milkChoc" }, { "Square", 2, 0.6, 2, -4.5, 2, 1.5, "milkChoc" },
			{ "Square", 2, 0.6, 2, -1.5, 2, -1.5, "milkChoc" }, { "Square", 2, 0.6, 2, -1.5, 2, 1.5, "milkChoc" },
			{ "Wrapper", 6, 2.4, 6.4, 3, 0, 0, "candyRed" },
		},
		CandyJar = { -- the Cake Court's reward at eye height on the counter: a jar with a red label and rim, glowing sweets heaped on it, 8 across, 14 tall
			{ "Base", 8, 2, 8, 0, 0, 0, "milkChoc" },
			{ "Jar", 6, 6, 6, 0, 2, 0, "skyLight" },
			{ "Label", 6.4, 2, 6.4, 0, 4, 0, "candyRed" },
			{ "Rim", 8, 2, 8, 0, 8, 0, "candyRed" },
			{ "Sweet", 2, 2, 2, -1, 10, -1, "candyRedNeon", { neon = true } }, { "Sweet", 2, 2, 2, 1, 10, -1, "mintNeon", { neon = true } },
			{ "Sweet", 2, 2, 2, -1, 10, 1, "oreNeon", { neon = true } }, { "Sweet", 2, 2, 2, 1, 10, 1, "lemonNeon", { neon = true } },
			{ "Sweet", 2, 2, 2, 0, 12, 0, "mintNeon", { neon = true } },
		},
		Cupcake = { -- 10 across, 15 tall: a ribbed caramel wrapper, a biscuit top, a stepped icing swirl with sprinkles, a cherry
			{ "Wrapper", 8, 4, 6, 0, 0, 0, "caramel" }, { "Wrapper", 6, 4, 8, 0, 0, 0, "caramel" },
			{ "Cake", 10, 2, 8, 0, 4, 0, "biscuit" }, { "Cake", 8, 2, 10, 0, 4, 0, "biscuit" },
			{ "Icing", 8, 2, 8, 0, 6, 0, "icingWarm" }, { "Icing", 6, 2, 6, 0, 8, 0, "icingWarm" }, { "Icing", 4, 2, 4, 0, 10, 0, "icingWarm" },
			{ "Sprinkle", 1, 0.6, 1, -3.5, 8, 0, "mint" }, { "Sprinkle", 1, 0.6, 1, 3.5, 8, 0, "pop" },
			{ "Sprinkle", 1, 0.6, 1, 0, 8, -3.5, "lemonCandy" }, { "Sprinkle", 1, 0.6, 1, 0, 8, 3.5, "mint" },
			{ "Cherry", 2, 2, 2, 0, 12, 0, "candyRed" }, { "Stem", 0.6, 1, 0.6, 0, 14, 0, "choc" },
		},
		MacaronStack = { -- three macarons, 6 across, 18 tall: mint, candy red and candy blue shells; the filling's corners show between the crossed shells
			{ "Shell", 6, 2, 4, 0, 0, 0, "mint" }, { "Shell", 4, 2, 6, 0, 0, 0, "mint" }, { "Filling", 6, 2, 6, 0, 2, 0, "vanilla" },
			{ "Shell", 6, 2, 4, 0, 4, 0, "mint" }, { "Shell", 4, 2, 6, 0, 4, 0, "mint" },
			{ "Shell", 6, 2, 4, 0, 6, 0, "candyRed" }, { "Shell", 4, 2, 6, 0, 6, 0, "candyRed" }, { "Filling", 6, 2, 6, 0, 8, 0, "vanilla" },
			{ "Shell", 6, 2, 4, 0, 10, 0, "candyRed" }, { "Shell", 4, 2, 6, 0, 10, 0, "candyRed" },
			{ "Shell", 6, 2, 4, 0, 12, 0, "pop" }, { "Shell", 4, 2, 6, 0, 12, 0, "pop" }, { "Filling", 6, 2, 6, 0, 14, 0, "vanilla" },
			{ "Shell", 6, 2, 4, 0, 16, 0, "pop" }, { "Shell", 4, 2, 6, 0, 16, 0, "pop" },
		},
		-- Lollipops, 20 tall (B03-07: stepped square heads on 2-stud sticks, like the Checker Lollies): a chocolate foot, a stick
		-- in 2-stud sugar and colour stripes that stops under the head, a head of two crossed slabs 10 across with a 2 x 2
		-- sugar checker on both faces (0.4 proud)
		LollipopRed = {
			{ "Base", 4, 2, 4, 0, 0, 0, "milkChoc" },
			{ "Stick", 2, 2, 2, 0, 2, 0, "sugar" }, { "Stick", 2, 2, 2, 0, 4, 0, "candyRed" }, { "Stick", 2, 2, 2, 0, 6, 0, "sugar" }, { "Stick", 2, 2, 2, 0, 8, 0, "candyRed" },
			{ "Head", 8, 10, 2, 0, 10, 0, "candyRed" }, { "Head", 10, 6, 2, 0, 12, 0, "candyRed" },
			{ "Check", 2.4, 2.4, 0.4, -2, 11.8, -1.2, "sugar" }, { "Check", 2.4, 2.4, 0.4, 2, 15.8, -1.2, "sugar" },
			{ "Check", 2.4, 2.4, 0.4, 2, 11.8, 1.2, "sugar" }, { "Check", 2.4, 2.4, 0.4, -2, 15.8, 1.2, "sugar" },
		},
		LollipopMint = {
			{ "Base", 4, 2, 4, 0, 0, 0, "milkChoc" },
			{ "Stick", 2, 2, 2, 0, 2, 0, "sugar" }, { "Stick", 2, 2, 2, 0, 4, 0, "mint" }, { "Stick", 2, 2, 2, 0, 6, 0, "sugar" }, { "Stick", 2, 2, 2, 0, 8, 0, "mint" },
			{ "Head", 8, 10, 2, 0, 10, 0, "mint" }, { "Head", 10, 6, 2, 0, 12, 0, "mint" },
			{ "Check", 2.4, 2.4, 0.4, -2, 11.8, -1.2, "sugar" }, { "Check", 2.4, 2.4, 0.4, 2, 15.8, -1.2, "sugar" },
			{ "Check", 2.4, 2.4, 0.4, 2, 11.8, 1.2, "sugar" }, { "Check", 2.4, 2.4, 0.4, -2, 15.8, 1.2, "sugar" },
		},
		LollipopBlue = {
			{ "Base", 4, 2, 4, 0, 0, 0, "milkChoc" },
			{ "Stick", 2, 2, 2, 0, 2, 0, "sugar" }, { "Stick", 2, 2, 2, 0, 4, 0, "pop" }, { "Stick", 2, 2, 2, 0, 6, 0, "sugar" }, { "Stick", 2, 2, 2, 0, 8, 0, "pop" },
			{ "Head", 8, 10, 2, 0, 10, 0, "pop" }, { "Head", 10, 6, 2, 0, 12, 0, "pop" },
			{ "Check", 2.4, 2.4, 0.4, -2, 11.8, -1.2, "sugar" }, { "Check", 2.4, 2.4, 0.4, 2, 15.8, -1.2, "sugar" },
			{ "Check", 2.4, 2.4, 0.4, 2, 11.8, 1.2, "sugar" }, { "Check", 2.4, 2.4, 0.4, -2, 15.8, 1.2, "sugar" },
		},
		ShopFront = { -- the Sweet Shop's counter on the lower terrace, 24 x 9, 21 tall (front -Z): a biscuit counter with a chocolate
			-- top and a caramel panel, three jars of glowing sweets with coloured lids on it, two posts in 2-stud stripes (like the
			-- canes) and a striped awning (1-stud slats) with a valance; every block on an even bottom
			{ "Counter", 20, 6, 6, 0, 0, 0, "biscuit" }, { "CounterTop", 24, 2, 8, 0, 6, -1, "choc" }, { "Panel", 16, 4, 0.4, 0, 2, -3.2, "caramel" },
			{ "Jar", 4, 6, 4, -6, 8, 0, "skyLight" }, { "JarLid", 4, 2, 4, -6, 14, 0, "candyRed" }, { "Sweet", 2, 2, 2, -6, 16, 0, "candyRedNeon", { neon = true } },
			{ "Jar", 4, 6, 4, 0, 8, 0, "skyLight" }, { "JarLid", 4, 2, 4, 0, 14, 0, "mint" }, { "Sweet", 2, 2, 2, 0, 16, 0, "mintNeon", { neon = true } },
			{ "Jar", 4, 6, 4, 6, 8, 0, "skyLight" }, { "JarLid", 4, 2, 4, 6, 14, 0, "pop" }, { "Sweet", 2, 2, 2, 6, 16, 0, "oreNeon", { neon = true } },
			{ "Post", 2, 2, 2, -11, 8, -2, "sugar" }, { "Post", 2, 2, 2, -11, 10, -2, "candyRed" }, { "Post", 2, 2, 2, -11, 12, -2, "sugar" },
			{ "Post", 2, 2, 2, -11, 14, -2, "candyRed" }, { "Post", 2, 2, 2, -11, 16, -2, "sugar" }, { "Post", 2, 2, 2, -11, 18, -2, "candyRed" },
			{ "Post", 2, 2, 2, 11, 8, -2, "sugar" }, { "Post", 2, 2, 2, 11, 10, -2, "candyRed" }, { "Post", 2, 2, 2, 11, 12, -2, "sugar" },
			{ "Post", 2, 2, 2, 11, 14, -2, "candyRed" }, { "Post", 2, 2, 2, 11, 16, -2, "sugar" }, { "Post", 2, 2, 2, 11, 18, -2, "candyRed" },
			{ "Awning", 4, 1, 8, -10, 20, 0, "candyRed" }, { "Awning", 4, 1, 8, -6, 20, 0, "sugar" }, { "Awning", 4, 1, 8, -2, 20, 0, "candyRed" },
			{ "Awning", 4, 1, 8, 2, 20, 0, "sugar" }, { "Awning", 4, 1, 8, 6, 20, 0, "candyRed" }, { "Awning", 4, 1, 8, 10, 20, 0, "sugar" },
			{ "Valance", 4, 2, 1, -10, 18, -3.5, "candyRed" }, { "Valance", 4, 2, 1, -6, 18, -3.5, "sugar" }, { "Valance", 4, 2, 1, -2, 18, -3.5, "candyRed" },
			{ "Valance", 4, 2, 1, 2, 18, -3.5, "sugar" }, { "Valance", 4, 2, 1, 6, 18, -3.5, "candyRed" }, { "Valance", 4, 2, 1, 10, 18, -3.5, "sugar" },
		},
		-- Four giant sprinkles spilt off a cupcake, 7 x 6, 4 tall: 2-stud blocks on the terrace, the blue one lying across the
		-- lemon and the mint ones. It replaces a puddle of icing with 0.6-stud sprinkles that stood 0 to 6 studs behind the S
		-- counter lip and brought back B03-10's thin blue slivers there; it stands behind its cupcake (CupcakeCorner).
		SprinkleHeap = {
			{ "Sprinkle", 4, 2, 2, -2, 0, -2, "lemonCandy" }, { "Sprinkle", 2, 2, 4, 2, 0, -1, "candyRed" },
			{ "Sprinkle", 4, 2, 2, -2, 0, 2, "mint" }, { "Sprinkle", 2, 2, 4, -1, 2, 0, "pop" },
		},
		RockCandy = { -- blue rock candy on a chocolate foot, the ore's look; only beside an animal spot (a reward hint), 9 tall; on the grid (B03-07)
			{ "Base", 6, 2, 4, 0, 0, 0, "milkChoc" },
			{ "Crystal", 2, 6, 2, 0, 2, 0, "pop" }, { "Crystal", 2, 4, 2, 2, 2, 0, "popLight" }, { "Crystal", 2, 2, 2, -2, 2, 0, "popLight" },
			{ "Glint", 1, 1, 1, 0, 8, 0, "oreNeon", { neon = true } },
		},
	},
	-- The cake wall (the wafer cliff on ring 96), per place (B03-02: each place its own layers, not one set of stripes all
	-- round). Every filling layer is a step of three tones (B03-05, B03-12: the layers read as stripes painted on the wall):
	-- a lighter top lip `lip` studs tall standing `lipOver` in front of the body, the body `proud` studs in front of the
	-- wafer, and right under the body a dark under-strip `under.height` tall on the wafer, `under.proud` in front of it. The
	-- strip is milk chocolate under a caramel layer (darker than its body) and the wafer in deep shade (wallShade) under a
	-- chocolate one (nothing darker than choc is allowed). The icing band over the plateau's lip runs all round, cut open
	-- where a fall pours over (B03-06), with its own wallShade strip under it.
	wall = {
		proud = 2, lip = 1, lipOver = 0.5, -- layer faces on ring 94, lips on 93.5
		under = { height = 2, proud = 0.4, icing = "wallShade" }, -- the under-strips (faces on ring 95.6); `icing` is the strip's colour under the icing band
		sectors = { -- whole sides (side i faces 15 i degrees), each place's accent colour (wall drips) and its layers, bottom first:
			-- { bottom above the band's bottom, height with the lip, body colour, lip colour (lighter), under-strip colour (darker) }
			{ name = "Fountain", accent = "pop", sides = { 22, 23, 0, 1, 2, 3 }, layers = { { 20, 6, "choc", "milkChoc", "wallShade" }, { 38, 6, "choc", "milkChoc", "wallShade" }, { 56, 6, "choc", "milkChoc", "wallShade" } } }, -- thick dark chocolate
			{ name = "Shop", accent = "candyRed", sides = { 4, 5, 6, 7, 8 }, layers = { { 24, 4, "caramel", "caramelLight", "milkChoc" }, { 40, 4, "caramel", "caramelLight", "milkChoc" }, { 56, 4, "caramel", "caramelLight", "milkChoc" } } }, -- toffee, higher
			{ name = "Court", accent = "pop", sides = { 9, 10, 11, 12, 13, 14, 15, 16 }, layers = { { 20, 4, "choc", "milkChoc", "wallShade" }, { 36, 4, "caramel", "caramelLight", "milkChoc" }, { 52, 4, "choc", "milkChoc", "wallShade" } } }, -- the layer cake
			{ name = "Garden", accent = "mint", sides = { 17, 18, 19, 20, 21 }, layers = { { 28, 4, "choc", "milkChoc", "wallShade" }, { 48, 4, "caramel", "caramelLight", "milkChoc" } } }, -- two bands, more wafer
		},
		icing = { bottom = 68, height = 4, face = 94, color = "icingWarm" }, -- laid over the cap's lip (ring 95): the middle floor's eye line
	},
	drips = { -- drips hang under the icing band and under every layer (in its colour), clear of the layer or ground below
		icing = { perSide = 5, depth = 2, lengths = { 4, 8, 2, 6 }, accentEvery = 3 }, -- every third one in its place's accent colour (XB-02: the accent repeats round the band at the middle floor's eye line)
		layer = { perSide = 2, every = 2, depth = 2, lengths = { 2, 6, 4 } }, -- on every second side, staggered per layer
	},
	drip = { width = 2, wide = 4, wideEvery = 4, tip = 2, jitter = 1, gap = 1, shortest = 2 }, -- every fourth drip is 4 wide with a 2 x 2 tip; jitter in whole studs; a drip ends `gap` over what is below it, or is left out if shorter than `shortest`
	dripClear = { fall = 13, alcove = 9, arcs = { { 186, 234 }, { 80, 100 } } }, -- no drips this many studs either side of a fall's or an alcove's middle, behind the lead or the Sweet Shop
	-- The lead landmark: the Layer Cake Tower, five iced tiers on a chocolate board in front of the cake wall, three striped
	-- candles with Neon flames under the ceiling (the first sight). Fix round 2 (B03-03, B03-05): the tiers are 8 lower in all
	-- (top at band 86), so the candles are 4 across and 26 tall (were 6 across, 14 to 18), each flame has a paler Neon core
	-- rising out of it and a warm light of its own; from the top floor each shows 9 studs of candle and 6 of flame.
	lead = {
		angle = 210, ring = 80, terrace = 1, -- 210 is the middle of a side: the cake wall behind it is flat for 12.6 studs either side
		board = { width = 66, front = 65, back = 89, height = 2 },
		tiers = { -- { width along the ring, front ring, back ring, body height, body colour, icing colour }
			{ 64, 66, 88, 14, "icing", "pop" },
			{ 54, 68, 88, 14, "pop", "icing" },
			{ 44, 70, 88, 10, "icing", "pop" },
			{ 34, 72, 88, 14, "pop", "icing" },
			{ 24, 74, 88, 14, "icing", "pop" }, -- all backed at ring 88: 1.49 studs or more off every face behind them
		},
		icing = 2, -- each tier's icing slab, this thick ...
		icingOver = 1, -- ... this much wider than the body at both sides and the front (the drips hang under that overhang, as deep as it) ...
		icingShort = 1, -- ... and this much short of the body's back
		drips = { 6, 2, 8, 4 }, -- drip lengths down a tier's front, in turn ...
		sideDripPhase = 3, -- ... and down its sides from this far on in the list, so the sides do not run in step with the front
		dripEvery = 4, dripWidth = 2, sideDrips = 2,
		dripCut = 2, dripCutDotted = 6, -- a drip is at most the body's height minus this (more on the dotted white tiers)
		dot = Vector3.new(2, 2, 0.5), dotEvery = 8, dotAt = 2, -- candy-blue dots on the white tiers, their bottom this far above the tier's foot
		candles = { { -8, 26 }, { 0, 26 }, { 8, 26 } }, -- { studs along, height }; 4 x 4, in 2-stud bands from the bottom: icing, pop, ... (white at both ends); tops at band 112
		candle = 4, candleBand = 2, candleRing = 80, -- on the top tier's icing (rings 73 to 87), on the 2-stud grid: rings 78 to 82
		flame = Vector3.new(4, 4, 4), -- the flame on every candle, Neon flameNeon ...
		core = Vector3.new(2, 4, 2), coreAt = 2, -- ... and its core, Neon flameCore, from this far above the candle's top (2 studs over the flame)
		light = { range = 14, brightness = 1, color = Color3.fromRGB(255, 196, 120) }, -- in every flame; 14, not 36: at 36 the candles near the ceiling lit Crystal Falls above orange (review B02-03)
		sparkle = { rate = 3, lifetime = { 1.5, 3 }, speed = { 0.3, 0.8 }, size = { 1.6, 0.6 }, sizeJitter = 0.3, transparency = { 0, 0.3 }, fade = 0.2, spread = 70, accel = Vector3.new(0, 0.3, 0), spin = 90, emission = 1 },
	},
	-- The three smaller landmarks stand on the plateau's front lip, between their place's two canes (B03-01): 40 to 78 studs
	-- across, up to band 118, each with its own candy colour and a Neon accent.
	dispenser = { -- the Sweet Dispenser (E): a candy-red gumball machine, its open cage piled with gumballs, some glowing, a lit
		-- candy window and a glowing crank knob, a stepped red lid with a Neon knob; two tall jars of glowing sweets at the ends
		-- of its plinth. Review pass: the machine was 1.3 times its round-1 size (B03-01 asked for 2 to 3, round 1 was 20 to 22
		-- wide): its cabinet and cage are 40 wide (were 24), its lid 44 (was 28), about 12.4% of the bottom raised view E on
		-- their own (24 and 28 were 7.8 to 8.8%); one plinth, 64 across, carries the machine and its jars, which stand 3 studs
		-- off the cabinet, so the group reads as one machine about 17% of that view wide from jar to jar. From below the
		-- plateau's lip hides the plinth (its top projects on the lip's line); the top floor sees it whole (23% of top level E)
		angle = 90, ring = 108,
		plinth = Vector3.new(64, 2, 18),
		cabinet = Vector3.new(40, 14, 16),
		panel = Vector3.new(20, 8, 1), panelAt = Vector2.new(-4, 4), -- on the cabinet's face: its middle this far along, its bottom this far above the cabinet's bottom (over the chute)
		window = Vector3.new(16, 4, 0.4), windowAt = 2, -- Neon candy blue on the panel, its bottom this far above the panel's (2 studs of panel round it)
		chute = Vector3.new(8, 2, 4), -- the chocolate tray the sweets drop into, at the cabinet's foot under the panel, out towards the pit
		crank = Vector3.new(2, 2, 2), crankAt = Vector2.new(12, 9), knob = Vector3.new(4, 4, 2), -- a stem out of the face and a Neon mint knob on it (the knob's bottom even), 4 studs right of the panel
		neck = Vector3.new(40, 2, 16), -- a sugar band on the cabinet, as wide as the cage
		cage = Vector2.new(40, 16), post = 2, cageHeight = 16, cageTop = 2, -- four sugar corner posts on the neck, a red frame on them
		gumball = 4, -- the pile, 8 x 3, 7 x 2 and 6 x 1 gumballs, 7 of them Neon: { studs along, bottom above the cage's floor, studs towards the pit, colour, Neon }
		gumballs = {
			{ -14, 0, 4, "mint" }, { -10, 0, 4, "candyRed", true }, { -6, 0, 4, "lemonCandy" }, { -2, 0, 4, "pop", true }, { 2, 0, 4, "candyRed" }, { 6, 0, 4, "mint" }, { 10, 0, 4, "lemonCandy" }, { 14, 0, 4, "pop", true },
			{ -14, 0, 0, "pop" }, { -10, 0, 0, "lemonCandy" }, { -6, 0, 0, "mint" }, { -2, 0, 0, "candyRed" }, { 2, 0, 0, "pop" }, { 6, 0, 0, "lemonCandy" }, { 10, 0, 0, "candyRed" }, { 14, 0, 0, "mint" },
			{ -14, 0, -4, "candyRed" }, { -10, 0, -4, "pop" }, { -6, 0, -4, "candyRed" }, { -2, 0, -4, "lemonCandy" }, { 2, 0, -4, "mint" }, { 6, 0, -4, "pop" }, { 10, 0, -4, "mint" }, { 14, 0, -4, "lemonCandy" },
			{ -12, 4, 2, "lemonCandy" }, { -8, 4, 2, "mint", true }, { -4, 4, 2, "pop" }, { 0, 4, 2, "candyRed", true }, { 4, 4, 2, "mint" }, { 8, 4, 2, "pop" }, { 12, 4, 2, "candyRed" },
			{ -12, 4, -2, "pop" }, { -8, 4, -2, "candyRed" }, { -4, 4, -2, "lemonCandy" }, { 0, 4, -2, "mint" }, { 4, 4, -2, "candyRed" }, { 8, 4, -2, "lemonCandy" }, { 12, 4, -2, "mint" },
			{ -10, 8, 0, "candyRed" }, { -6, 8, 0, "pop" }, { -2, 8, 0, "mint", true }, { 2, 8, 0, "lemonCandy" }, { 6, 8, 0, "candyRed", true }, { 10, 8, 0, "pop" },
		},
		lid = { Vector3.new(44, 2, 20), Vector3.new(36, 2, 14), Vector3.new(28, 2, 8) },
		top = Vector3.new(4, 4, 4), -- the Neon candy-blue knob on the lid (band 118: the top floor's first sight)
		jars = { along = 26, base = Vector3.new(8, 2, 8), body = Vector3.new(6, 16, 6), label = Vector3.new(6.4, 4, 6.4), labelAt = 6, rim = Vector3.new(8, 2, 8), sweet = 2,
			sweets = { { -1, 0, -1, "candyRed" }, { 1, 0, -1, "mint" }, { -1, 0, 1, "pop" }, { 1, 0, 1, "lemonCandy" }, { 0, 2, 0, "candyRed" } } }, -- on the plinth, their bases 2 studs off the cabinet and 2 in from the plinth's ends; base in footColor; sweets: { x, bottom over the rim, z, colour } (all Neon)
		light = { range = 30, brightness = 0.8, color = Color3.fromRGB(225, 235, 255), at = 24, out = 2 }, -- inside the pile (the gumball of its second layer at 0 along, 2 out)
		sweets = { rate = 0.7, lifetime = { 0.7, 1 }, speed = { 4, 7 }, size = { 1.2, 1.2 }, sizeJitter = 0.25, transparency = { 0, 0 }, fade = 0.02, spread = 25, accel = Vector3.new(0, -40, 0), spin = 200 },
	},
	lollies = { -- the Checker Lollies (W): four giant lollipops of four sizes, heads of 4-stud cubes in a candy checker with the
		-- corners left out (a stepped disc facing the pit), the coloured cells round the middle Neon; striped sticks. The W place
		-- leads with mint (its tallest head, its sticks and its light), so it no longer leads with the dispenser's candy red (E)
		angle = 280,
		pops = { -- { studs along, ring, head's top above the plateau, cells across, checker colours }
			{ 2, 112, 46, 7, { "mint", "sugar" } },
			{ -20, 104, 38, 6, { "candyRed", "sugar" } },
			{ 22, 102, 34, 5, { "pop", "sugar" } },
			{ -38, 112, 28, 4, { "mint", "candyRed" } },
		},
		cell = 4, stick = 4, stripe = 4, base = Vector3.new(8, 2, 8), -- the base in footColor
		round = 6, cornerCut = { small = 0, large = 1 }, -- a head leaves out every cell whose distance from a corner (in cells, both ways added) is at most `large` (three cells a corner) when it is `round` cells across or more, else at most `small` (one cell)
		glow = 1, -- coloured cells within this many cells of the head's middle are Neon (B03-05)
		stickColors = { "sugar", "mint" },
		light = { range = 30, brightness = 0.8, color = Color3.fromRGB(222, 255, 236) }, -- inside the tallest head; its bulb in that head's first checker colour, as Neon
	},
	fountain = { -- the Chocolate Fountain (N, NE of the landing): four bowls stacked on chocolate columns, each smaller and higher,
		-- with caramel-gold Neon rims; chocolate pours from every bowl's front and sides into the one below, and from the bottom
		-- bowl's spout over the lip down the cascade (fall 1); a cherry on top (B03-01: no fountain could be found)
		angle = 30, ring = 108, -- the middle of a side, beside the rail: the cascade runs down a flat face
		bowls = { -- { width along, depth, bottom above the plateau, height, colour }, bottom first; the bottom one is hollow, the rest solid
			{ 40, 20, 0, 6, "milkChoc" }, -- the biggest piece: vanilla stood 1.03:1 against back3 behind it from the middle floor and the landing; milk chocolate stands 4.1:1 there and 2.3:1 against back5 from below
			{ 30, 14, 14, 4, "vanilla" }, { 22, 10, 26, 4, "vanilla" }, { 12, 6, 34, 4, "vanilla" }, -- the cream bowls the curtains pour over
		},
		wall = 2, spout = 8, spoutFill = 3, -- the bottom bowl's walls; its front wall's gap and the chocolate in the gap
		surface = 1, -- the bottom bowl's chocolate, this far under its walls' tops
		rim = 1, -- the gold Neon rim on every bowl's top edge, this tall and wide
		inset = 2, chocLift = 0.04, -- a solid bowl's chocolate top is this much smaller each side and this much proud (no flicker)
		columns = { 6, 4, 4 }, -- under the second, third and fourth bowl
		curtain = 1, curtainShort = 4, -- chocolate sheets this thick down a bowl's front and sides, each this much narrower than its face
		cherry = Vector3.new(4, 4, 4), stem = Vector3.new(1, 2, 1),
		light = { range = 30, brightness = 0.8, color = Color3.fromRGB(255, 214, 160), at = 22 }, -- inside the second column
		dropsBowl = 3, -- the drops run down this bowl's front curtain (bowl 2 or higher: the bottom bowl has none), from an unseen plate in front of it
		drops = { rate = 4, lifetime = { 0.9, 0.9 }, speed = { 10, 16 }, size = { 0.7, 0.4 }, sizeJitter = 0.3, transparency = { 0, 0.3 }, fade = 0.05, spread = 4, spin = 30 },
	},
	cascade = { -- fall 1, the stepped cascade (B03-02): from the fountain's spout over the plateau's lip and down three chocolate
		-- steps that stand in for the Fountain place's three layers there, each 4 studs further out than the one above, into a basin
		steps = { { width = 14, proud = 4 }, { width = 16, proud = 8 }, { width = 18, proud = 12 } }, -- top first: the top layer's first; faces on rings 92, 88 and 84 (step 2 stood on 89)
		widths = { 8, 10, 12, 14 }, -- the four sheets, top first: lip to step 1, 1 to 2, 2 to 3, 3 to the pool; the second and third land 2.8 studs in from their step's face
		basin = Vector2.new(22, 18), -- width, depth from the wafer: the rim's front on ring 78, the last sheet's splash 1.9 studs inside the rim
	},
	gate = { -- the Sugar Gate on the plateau at north, in the landing's sightline (XB-11, B03-14): two candy canes whose J hooks
		-- turn towards each other, an icing lintel between them with candy-blue and cream drips
		angle = 0, ring = 126, half = 12, -- the canes' middles this far either side
		foot = Vector3.new(8, 2, 4), stem = 4, stripe = 2, top = 26, stripes = { "sugar", "candyRed" }, -- a cookie of two crossed slabs; stems in 2-stud stripes up to `top` above the plateau
		hook = { { 3, 26, 10, 4 }, { 6, 22, 4, 4 } }, -- { studs inward, bottom above the plateau, width, height }: the bar over the stem, the short leg
		lintel = Vector3.new(20, 4, 4), lintelAt = 18, drip = 2,
		drips = { { -7, 4, "pop" }, { -3, 6, "icingWarm" }, { 1, 2, "pop" }, { 5, 6, "icingWarm" }, { 9, 2, "pop" } }, -- { studs along, length, colour }: 2 wide on even edges, even lengths; the last hangs against the east cane
	},
	-- Flow: four candy canes on the lower terrace, red and white in 2-stud stripes (XB-02), one in each gap between the places
	-- (never 90 degrees apart). Each J hook (B03-03: lopsided, a short leg of two blocks, the straight shaft up to band 116)
	-- bends along the ring towards its nearest hero and its bar touches the ceiling.
	pillars = { { angle = 45, ring = 86, curl = -1 }, { angle = 128, ring = 86, curl = -1 }, { angle = 250, ring = 86, curl = 1 }, { angle = 312, ring = 86, curl = -1 } },
	pillar = {
		stem = 4, stripe = 2, top = 116, stripes = { "sugar", "candyRed" }, -- a 4 x 4 stem from the foot up to `top` (band)
		foot = Vector3.new(10, 2, 6), -- a cookie of two crossed slabs at its foot
		hook = { -- 4-deep blocks: { studs along (times curl), bottom (band), width along, height }
			{ 4, 116, 12, 4 }, -- the bar, from the stem's far edge over to 10 along; it touches the ceiling
			{ 8, 112, 4, 4 }, { 8, 108, 4, 4 }, -- the short leg
		},
	},
	-- Falls 2 and 3 (B03-06): chocolate from a puddle on the plateau pours over the lip through a notch in the icing band, down
	-- the cake wall in front of the layers' lips, widening at `split`, into a rimmed basin; a twin fall and a wide curtain.
	falls = {
		{ name = "TwinFall", angle = 60, form = "twin", streams = { -4, 4 }, widths = { 4, 6 }, split = 40, basin = Vector2.new(24, 14), puddle = Vector2.new(16, 6) },
		{ name = "CurtainFall", angle = 165, form = "curtain", streams = { 0 }, widths = { 16, 20 }, split = 40, basin = Vector2.new(26, 14), puddle = Vector2.new(24, 6) },
	},
	fall = { -- shared by the three falls
		sheet = 1.2, front = 92, -- a sheet's thickness; falls 2 and 3 have their pit-side face on this ring (the lips end at 93.5)
		lip = 91.6, back = 98, tongue = 1, -- the chocolate over the plateau's lip runs from this ring back to `back`, this thick
		notch = 1, -- the icing band is cut this much wider than the chocolate on each side
		streak = Vector2.new(1, 0.2), twoStreaks = 8, -- milk-chocolate streaks down every sheet, this wide and proud: two on a sheet this wide or wider, else one
		rim = 4, rimWall = 2, pool = 2, -- the basin's rim (B03-06: 2 studs over the pool) and the pool's top above the terrace
		rimColor = "vanilla", -- a cream rim: 1.8:1 against the terrace tops (biscuit stood 1.04:1, so the raised rim vanished from above), 5.9:1 against the pool
		crown = { over = 1, height = 2, depth = 3, spike = 2 }, -- the splash at a sheet's foot: a slab this much wider each side, three spikes on it
		light = { range = 16, brightness = 2, angle = 120, color = Color3.fromRGB(255, 190, 120) }, -- a SurfaceLight on every pool (B03-05)
		dropPlate = 0.4, dropInset = 1, -- the unseen plate that drops the chocolate is this thick, and this much narrower than the sheet
		drops = { rate = 6, lifetime = { 3, 3 }, speed = { 10, 19 }, size = { 0.8, 0.5 }, sizeJitter = 0.3, transparency = { 0, 0.3 }, fade = 0.05, spread = 4, spin = 30 },
		splash = { rate = 5, lifetime = { 0.6, 1.1 }, speed = { 8, 12 }, size = { 0.7, 0.3 }, sizeJitter = 0.3, transparency = { 0, 0.2 }, fade = 0.1, spread = 55, accel = Vector3.new(0, -30, 0), spin = 180 },
	},
	-- Biscuit doors at the cake wall's foot and alcoves on the layers; each ledge holds an animal spot. Every one sits on its
	-- side's flat face (wallDetail asserts it) and under the layer above it.
	alcoves = { -- { angle, the layer of its place that its ledge sits on (0: a biscuit door on the lower terrace) }
		{ 135, 0 }, { 285, 0 }, { 345, 0 },
		{ 15, 1 }, { 75, 1 }, { 105, 2 }, { 150, 1 }, { 270, 2 },
	},
	alcove = { recess = Vector3.new(8, 8, 0.6), ledge = Vector3.new(10, 2, 4), arch = Vector3.new(12, 2, 2), jamb = Vector3.new(2, 8, 2),
		knob = Vector3.new(2, 2, 1), knobAt = Vector2.new(2, 4), panel = Vector3.new(4, 4, 0.4), doorLift = 2, -- a door's ledge stands this tall on the terrace
		spot = Vector3.new(4, 2, 2), archColor = "biscuit", spotColor = "pop" }, -- the spot stands 2 studs tall on the ledge, clear of its faces, a block rather than a bar (B03-10)
	-- The ceiling: wafer-cookie chandeliers on licorice ropes, hanging 16 studs into the top floor's first sight in three gaps
	-- (B03-03, B03-04: the icing pours read as loose squares, the cotton candy and the balloons as floating)
	chandeliers = { { angle = 148, ring = 78, glow = "oreNeon" }, { angle = 232, ring = 78, glow = "mintNeon" }, { angle = 338, ring = 78, glow = "candyRedNeon" } },
	chandelier = { -- every piece 2 studs or 4 under the ceiling (the 1-stud rosette and the 3-stud gumballs put them on odd heights):
		-- rosette 0 to 2 down, rope 2 to 6, crown 6 to 8, tray 8 to 10, the short ropes 10 to 12, the gumballs 12 to 16
		rosette = Vector3.new(6, 2, 6), -- chocolate, flush with the ceiling: where the rope joins it
		rope = 2, link = 2, links = 2, -- the rope in 2-stud links, chocolate and candy red
		crown = Vector3.new(4, 2, 4),
		tray = Vector3.new(16, 2, 16), -- the wafer cookie, our tile on its top and underside
		corner = 6, pendantRope = 1, pendantLength = 2, ball = 4, balls = { "candyRed", "mint", "pop", "lemonCandy" }, -- a gumball under each corner, its outer faces under the tray's edges
		centreRope = 2, centreLength = 2, glowBall = 4, -- a Neon gumball under the middle (the entry's glow colour), 2 studs clear of the corner ones
		plate = Vector3.new(12, 1, 12), below = 1, -- an unseen plate this far under the lowest gumball drops sprinkles
	},
	sprinkles = { rate = 3, lifetime = { 9, 13 }, speed = { 1.5, 3.5 }, size = { 0.7, 0.4 }, sizeJitter = 0.35, transparency = { 0, 0.2 }, fade = 0.08, spread = 30,
		accel = Vector3.new(0.4, -0.7, 0.2), spin = 120, pairs = { { "lemonCandy", "candyRed" }, { "mint", "pop" } } },
	-- The icing ledge under the ceiling all round the backdrop (B03-03: the top floor saw a plain caramel band there), 6 deep
	-- (rings 154 to 160), with cream and candy-blue drips; none behind the lead's candles
	icingLedge = { inner = 154, height = 6, color = "icingWarm",
		drips = { perSide = 4, width = 2, wide = 4, wideEvery = 3, lengths = { 4, 8, 6, 10 }, colors = { "pop", "icingWarm" } },
		-- no drip whose own angle (at the drip's middle) lies in these arcs: from the top floor S view the candles project onto
		-- the backdrop at 201 to 215 degrees, so the nearest drips left (189.5 and 230.5) stand 11 and 15 degrees off them
		clear = { { 190, 230 } } },
	animalSpots = { 22, 120, 258, 325 }, -- four more animal spots on the lower terrace, in the gaps between the places ...
	animalSpotOut = 72, -- ... this far from the pit's axis ...
	terraceSpot = Vector3.new(4, 2, 4), -- ... each a 2-stud candy-blue pad, a block rather than a bar (B03-10: the 0.3 and 1-stud pads read as slivers at the lip)
	-- Props on the lower terrace, as story groups: { kit model, studs along the ring, studs outward, yaw, scale }. Yaw 180 faces
	-- the pit. Every scale is 1 and every yaw a multiple of 90 (B03-07).
	groups = {
		ChocCorner = { { "ChocBar", -6, 0, 0, 1 }, { "BonbonRed", 6, 3, 90, 1 }, { "BonbonBlue", 2, -8, 0, 1 } },
		SweetShop = { { "ShopFront", 0, 0, 180, 1 }, { "BonbonMint", -10, -12, 0, 1 }, { "BonbonRed", 9, -13, 90, 1 } },
		CakeCounter = { { "CandyJar", -4, 0, 0, 1 }, { "Cupcake", -16, -2, 0, 1 } }, -- the close view's reward, 4 studs clear of the cake's board (B03-09)
		CupcakeCorner = { { "Cupcake", -7, 2, 0, 1 }, { "MacaronStack", 6, 4, 0, 1 }, { "SprinkleHeap", -1, 12, 0, 1 } }, -- the heap behind the cupcake on rings 85 to 91, 19 studs or more from the counter lip
		LollyGarden = { { "LollipopRed", -8, 4, 180, 1 }, { "LollipopMint", 4, 6, 180, 1 }, { "LollipopBlue", 12, -2, 180, 1 }, { "MacaronStack", -2, -6, 0, 1 }, { "BonbonMint", -14, -6, 90, 1 } },
		RockSpot = { { "RockCandy", 0, 0, 0, 1 } },
	},
	-- Where the groups go: { group, angle, ring, terrace }. Nothing under the landing (within 12.5 degrees of north on the
	-- lower terrace); one group or two per place, the gaps quiet.
	placements = {
		{ "ChocCorner", 338, 80, 1 }, -- Fountain Terrace, west of the landing
		{ "SweetShop", 90, 88, 1 }, -- Sweet Shop, under the Dispenser: its awning (band 28 to 29) 1 stud in front of the caramel layer's lip
		{ "CakeCounter", 180, 74, 1 }, { "CupcakeCorner", 142, 76, 1 }, -- Cake Court
		{ "LollyGarden", 293, 80, 1 }, { "RockSpot", 263, 74, 1 }, -- Lolly Garden
	},
	-- Wafer blocks on the plateau against the backdrop, in the gaps (B03-08: they were flat cardboard cut-outs): our tile on
	-- their faces, a cream filling set in between blocks, an icing cap with two drips; tops at band 94 or under
	far = {
		items = { { 15, 14, 3 }, { 62, 16, 3 }, { 138, 14, 2 }, { 152, 18, 3 }, { 238, 16, 2 }, { 328, 14, 3 }, { 345, 14, 2 } }, -- { angle, width, wafer blocks }; 15 and 345 flank the Sugar Gate in the landing's view
		block = 6, filling = 1, fillingInset = 1, depth = 6, color = "biscuit",
		cap = 2, capOver = 1, drip = 1, drips = { { -3, 3 }, { 4, 5 } }, -- { studs along, length } under the cap's front
	},
	texture = { square = "rbxasset://textures/particles/SquareParticle.png", sparkle = "rbxasset://textures/particles/sparkles_main.dds" },
}
