--!strict
-- Config.B03, Wafer Cliffs: biome 3's part of WorldConfig (its banner comment stays in WorldConfig.luau).
-- Moved out of WorldConfig.luau on 2026-12-01 unchanged: a ModuleScript's Source holds at most 200,000 characters
-- and WorldConfig reached 201,945 with four biomes. WorldConfig requires this module as Config.B03.
-- Fix round 2 (research/phase3/impl/FIX2_BRIEF.md; review_p3 B03-01 to B03-14, XB-01, XB-02, XB-06, XB-11): four places
-- with their own cake-wall layers (Fountain Terrace N, Sweet Shop E, Cake Court S, Lolly Garden W); the three smaller
-- heroes two to three times bigger on the plateau's front lip, with Neon accents; a tiered chocolate fountain whose fall
-- runs down three steps (the cascade), a twin fall and a wide curtain into rimmed basins; J-hooked red and white canes;
-- an icing ledge with drips under the ceiling all round the backdrop; a darker ceiling; the terrace tops a calm caramel
-- checker (capTop); a chocolate band under every cap (ledgeShade); a candy gate in the landing's sightline; the kit's
-- pale, tilted sweets replaced by saturated ones on the grid. After its code review (fix2_problems_b03): every
-- cake-wall layer a lighter lip over its body over a dark under-strip (B03-05, B03-12); every third drip under the icing
-- band in its place's accent colour (XB-02); feet, bases and basin rims that stand off the calm terrace tops; the
-- dispenser on one plinth with its jars (B03-01); the fountain's bottom bowl in milk chocolate.
-- Fix round 3 (research/phase3/impl/FIX3_BRIEF.md; cp3a_council_v001.md, Wafer Cliffs 5.0):
--   Rule 1, a compass piece per direction in the top floor's strip (band 101 to 118), each with its own silhouette and
--   colour (`compass`): S the Layer Cake Tower, moved from 210 to 180 degrees and re-stacked so its top tier's upper band,
--   its white icing and three candles with their flames stand in the strip (white and amber, the brightest); E the
--   Sweet Dispenser's crown, a red frame, a stepped red dome and a Neon blue knob (red); W one giant lollipop of candy-blue
--   diagonal stripes (blue); N a candy bar, chocolate with a bite out of it, a red wrapper and gold foil, hung on two cords
--   beside the landing (chocolate brown). The three wafer chandeliers are gone: their red, green, blue and yellow gumballs
--   were the "primary-colour props" of every top view.
--   Rule 2: two bakery shelves on the Lolly Garden's bare wafer bands and a bakery corner on the plateau in front of the
--   backdrop's bare field; the counter's candy jar, the shop's loose bonbons and two of the garden's sweets thinned.
--   The palette: candy red and candy blue are the only candy accents (mint and lemon are gone); the jars' grey glass is
--   caramel with a cream label; the cake's tiers and board, the shop counter and the cupcake wrappers carry our tile.
--   The hero's lighting moment: two candle lights, brighter, and a spotlight from the trim over the cake on its top tier
--   and candles (10 lights in the biome, as before; none with shadows).
--   After its review (the world session, 2026-12-02): the lower terrace's ledge shade 1 stud of milk chocolate (M1); the
--   N candy bar out at ring 150, 30 wide, hung 6 under the ceiling, with a candy-red wrapper and a cream band (m1, m2);
--   three comments put right (m5).
-- Status: run in Studio 2026-12-02 (fix round 3 with its review's fixes: biome 3 rebuilt from this file by 08:38: 2,239 parts; every world check passes, self-test 7 of 7; compass pieces measured from the capture camera).
-- Before it: run in Studio 2026-12-02 (fix round 3 as first written: biome 3 built, 2,237 parts, 2,647 instances; every
-- world check passes). Before that: run 2026-12-01 (fix round 2 and its code review: biome 3 rebuilt from these values at
-- 23:53; every world check passes); before that, the values were run in Studio as part of WorldConfig.

return {
	index = 3,
	key = "WaferCliffs",
	name = "Wafer Cliffs",
	folder = "B03_WaferCliffs",
	seed = 303, -- used only for the jitter of the cake wall's drips
	strongTile = false, -- the soft tile, for a bright wall (BiomePalette[3].tile = "soft")
	ceilingTile = true, -- the sponge underside carries our tile
	terraces = {
		{ floor = 0.4, inner = 64, outer = 96 }, -- (2026-12-19, flicker fix: was 0, its cap top shared the plane of the next biome's ceiling slab and z-fought; 0.4 as in B05-B10) (2026-12-05, Max's floor edge: was 8; on the level line, so the stop's dirt covers it or it stands as a wall, see gen/FloorEdges.luau) lower terrace: the basins, the Sweet Shop's front, the Layer Cake Tower, the gardens, animal spots
		{ floor = 85.333, inner = 96, outer = 160 }, -- (2026-12-05, Max's floor edge with the final stop depths: was 74, and before that 72. Level II stops went back to intoStuds 10 (+75.3 to +43.7), so the plateau at 74 was a 0.7-7.7 stud curb at stops +66.3 to +73.3. On the level line +85.333 it stands 10 or more over every level II stop and 1 under the shallowest level I stop (+86.3), see gen/FloorEdges.luau. The Dispenser's body and the giant lolly's stick are shorter, so their crowns still end 2 under the ceiling (band 118)) the plateau, the cake's flat top: the Fountain, the Dispenser, the Lollies, the gate (34.667 studs of headroom; was 46)
	},
	-- The shared fix round 2 keys (BiomeBuild): the terrace tops a calm caramel wafer checker with a cream lip at each pit edge
	-- (XB-01, XB-06: from the rim the band read near white, and at the landing the terrace matched the cream rail, XB-11);
	-- the lowest stud of every cap a milk-chocolate band, so the counter's front is a cream lip over chocolate trim (B03-09)
	-- and the ledges read as steps (B03-05); the landing deck in calm milk chocolate (B03-14: the shared deck was the most
	-- saturated orange in view).
	capTop = "capCalm", capLip = 2, capTopTile = { 1, 2 },
	-- Fix round 3 review (M1): 1 stud of milk chocolate (was 2 of choc). The lower terrace's band was the biggest flat fill
	-- of the bottom close S view (about 18% of the frame); now a thin warm shadow line under the cap's cream lip (about 8%),
	-- Oklab L 0.53 against choc's 0.43. The plateau's band stays hidden behind the icing band.
	ledgeShade = { height = 1, color = "milkChoc" },
	landingColors = { deck = "landingDeck", trim = "choc", post = "choc" },
	-- Every foot and base that stands on the calm terrace tops: the canes' and the gate's cookies, the Checker Lollies' bases,
	-- the dispenser jars' bases (and in the kit the lollipops', the rock candy's and the candy jar's). Biscuit stood 1.04:1
	-- against capCalm (Oklab dE 0.015); milk chocolate stands 2.2:1.
	footColor = "milkChoc",
	-- the far wall, top first: caramel under the ceiling (now with our tile, B03-08; the icing ledge hides its top), wafer bands below
	backdrop = { ring = 160, bands = { { 32 / 3, "back5", tile = true }, { 12, "back4", tile = true }, { 12, "back3", tile = true } } }, -- (2026-12-05, final stop depths: was 14 / 18 / 14 over the plateau at 74 (and back3 16 at 72); the plateau rose to 85.333, so the bands sum to 34.667)
	trim = { { 2, "choc" }, { 4, "cliff", tile = true }, { 2, "caramel" } }, -- a cake's edge; no white stripe over the first sight, no Neon
	nameSides = { 6, 12, 18 },
	-- Fix round 3, Rule 1: a compass piece per direction in the top floor's strip. Every part of one carries Element =
	-- `element` and the attribute `attribute` = its direction (each piece's `direction`); the world session measures them
	-- from the top floor. Nothing of a compass piece comes closer than `clearCeiling` studs to the ceiling.
	compass = { element = "compass", attribute = "Direction" },
	clearCeiling = 2,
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
		caramel = Color3.fromRGB(190, 128, 72), -- also the jars' bodies (fix round 3: the grey glass read as unfinished) and the bakery shelves
		caramelLight = Color3.fromRGB(222, 162, 100), -- the caramel layers' lips (B03-12)
		biscuit = Color3.fromRGB(212, 160, 102), -- cookies, door and alcove frames, far wafers, the shop counter; never a foot on the terrace tops (footColor)
		wallShade = Color3.fromRGB(168, 130, 94), -- the wafer in deep shade: the under-strip under every chocolate layer and under the icing band (B03-05). L 0.63: 1.65:1 under the wafer tile's dark square (`second`) and 2.3:1 under its light one; the old 214, 170, 112 matched the dark square and vanished. Nothing darker than choc may stand under a choc layer (the near-black line)
		capCalm = Color3.fromRGB(204, 158, 106), -- the terrace tops (capTop): L 0.73, C 0.088 (calmer than the wafer's 0.090), 0.165 from the dig floor
		landingDeck = Color3.fromRGB(150, 108, 80), -- the landing deck: C 0.067 (the shared deck is 0.086)
		-- The candy accents (fix round 3, W3: "the primary-colour props fight the wafer palette"): two only besides the wafer,
		-- cream and caramel family, the canes' candy red and the cake's candy blue (the palette's accent, pop). Mint and lemon
		-- are gone. No pink (hue 330-25 is Blossom Valley's): candy red at hue 30.4.
		candyRed = Color3.fromRGB(238, 66, 46), -- L 0.631, C 0.212
		-- their Neon part colours: the colour x 0.65 (Config.Hub.neonScale's measured scale); candy blue's is the palette's oreNeon
		candyRedNeon = Color3.new(0.607, 0.169, 0.118),
		goldNeon = Color3.new(0.612, 0.447, 0.176), -- the fountain's caramel-gold rims, the chocolate bar's foil and glowing caramel sweets, (240, 176, 70) x 0.65
		popLight = Color3.fromRGB(141, 184, 255), -- rock candy beside an animal spot (it hints at the ore)
		flameNeon = Color3.new(0.58, 0.4412, 0.116), -- the intended flame (255, 194, 51) x 0.58 as a Neon part: rendered #FFB900 (Star Side's chart row, close view); Max keeps this amber until a capture under the WaferCliffs preset decides
		flameCore = Color3.new(0.62, 0.584, 0.388), -- the pale core that rises out of every flame, (255, 240, 160) x 0.62 (B03-05)
		recess = Color3.fromRGB(140, 96, 70), -- milk chocolate behind every door and alcove (a near-black recess read as a hole)
	},
	-- Neon part colour of each candy colour (the lollies' glowing cells, the gumballs, the jars' sweets)
	neon = { candyRed = "candyRedNeon", pop = "oreNeon", caramel = "goldNeon" },
	-- The prop kit (ReplicatedStorage.WorldKit.WaferCliffs). Round sweets are stepped: two crossed slabs per tier. Sizes are
	-- multiples of 2 and bottoms even, except details of a stud or less (a sleeve's or a check's 0.2 to 0.4 proud, a 1-stud
	-- fan, a chip); large sizes are their own models, never a scale. Every item is turned in 90-degree steps only (B03-07).
	-- A foot on the terrace is in footColor's milk chocolate. Fix round 3: no mint and no lemon; the jars caramel with a cream
	-- label (their grey glass read as unfinished); the counter's face and the cupcakes' wrappers carry our tile; the
	-- bakery's small cakes, cookie stacks and truffles for the shelves and the plateau.
	kit = {
		BonbonRed = { -- a wrapped sweet, 12 x 6, 6 tall: a candy-red middle, sugar twists pinched at half height, sugar fans
			{ "Sweet", 6, 6, 6, 0, 0, 0, "candyRed" },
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
		Cupcake = { -- 10 across, 15 tall: a caramel wrapper with our tile on its sides (fix round 3: a flat fill), a biscuit top, a
			-- stepped icing swirl with sprinkles, a cherry
			{ "Wrapper", 8, 4, 6, 0, 0, 0, "caramel", { tile = true, faces = { "Front", "Back", "Left", "Right" } } },
			{ "Wrapper", 6, 4, 8, 0, 0, 0, "caramel", { tile = true, faces = { "Front", "Back", "Left", "Right" } } },
			{ "Cake", 10, 2, 8, 0, 4, 0, "biscuit" }, { "Cake", 8, 2, 10, 0, 4, 0, "biscuit" },
			{ "Icing", 8, 2, 8, 0, 6, 0, "icingWarm" }, { "Icing", 6, 2, 6, 0, 8, 0, "icingWarm" }, { "Icing", 4, 2, 4, 0, 10, 0, "icingWarm" },
			{ "Sprinkle", 1, 0.6, 1, -3.5, 8, 0, "pop" }, { "Sprinkle", 1, 0.6, 1, 3.5, 8, 0, "candyRed" },
			{ "Sprinkle", 1, 0.6, 1, 0, 8, -3.5, "sugar" }, { "Sprinkle", 1, 0.6, 1, 0, 8, 3.5, "candyRed" },
			{ "Cherry", 2, 2, 2, 0, 12, 0, "candyRed" }, { "Stem", 0.6, 1, 0.6, 0, 14, 0, "choc" },
		},
		CupcakeLarge = { -- the bakery corner's big piece, 14 across, 20 tall: a tiled caramel wrapper, a biscuit top, four icing steps, sprinkles, a cherry
			{ "Wrapper", 12, 8, 10, 0, 0, 0, "caramel", { tile = true, faces = { "Front", "Back", "Left", "Right" } } },
			{ "Wrapper", 10, 8, 12, 0, 0, 0, "caramel", { tile = true, faces = { "Front", "Back", "Left", "Right" } } },
			{ "Cake", 14, 2, 12, 0, 8, 0, "biscuit" }, { "Cake", 12, 2, 14, 0, 8, 0, "biscuit" },
			{ "Icing", 12, 2, 12, 0, 10, 0, "icingWarm" }, { "Icing", 10, 2, 10, 0, 12, 0, "icingWarm" }, { "Icing", 8, 2, 8, 0, 14, 0, "icingWarm" }, { "Icing", 4, 2, 4, 0, 16, 0, "icingWarm" },
			{ "Sprinkle", 1, 0.6, 1, -5.5, 12, 0, "pop" }, { "Sprinkle", 1, 0.6, 1, 5.5, 12, 2, "candyRed" }, { "Sprinkle", 1, 0.6, 1, -1, 14, 4.5, "sugar" },
			{ "Cherry", 2, 2, 2, 0, 18, 0, "candyRed" },
		},
		MacaronStack = { -- three macarons, 6 across, 18 tall: caramel, candy-red and candy-blue shells; the filling's corners show between the crossed shells
			{ "Shell", 6, 2, 4, 0, 0, 0, "caramel" }, { "Shell", 4, 2, 6, 0, 0, 0, "caramel" }, { "Filling", 6, 2, 6, 0, 2, 0, "vanilla" },
			{ "Shell", 6, 2, 4, 0, 4, 0, "caramel" }, { "Shell", 4, 2, 6, 0, 4, 0, "caramel" },
			{ "Shell", 6, 2, 4, 0, 6, 0, "candyRed" }, { "Shell", 4, 2, 6, 0, 6, 0, "candyRed" }, { "Filling", 6, 2, 6, 0, 8, 0, "vanilla" },
			{ "Shell", 6, 2, 4, 0, 10, 0, "candyRed" }, { "Shell", 4, 2, 6, 0, 10, 0, "candyRed" },
			{ "Shell", 6, 2, 4, 0, 12, 0, "pop" }, { "Shell", 4, 2, 6, 0, 12, 0, "pop" }, { "Filling", 6, 2, 6, 0, 14, 0, "vanilla" },
			{ "Shell", 6, 2, 4, 0, 16, 0, "pop" }, { "Shell", 4, 2, 6, 0, 16, 0, "pop" },
		},
		MiniCake = { -- a little layer cake for the bakery shelves, 8 across, 10 tall: a candy-blue tier, a cream icing slab, a cream top tier and a cherry
			{ "Tier", 8, 4, 6, 0, 0, 0, "pop" }, { "Tier", 6, 4, 8, 0, 0, 0, "pop" },
			{ "Icing", 8, 2, 8, 0, 4, 0, "icingWarm" },
			{ "Top", 4, 2, 4, 0, 6, 0, "icingWarm" },
			{ "Cherry", 2, 2, 2, 0, 8, 0, "candyRed" },
		},
		CookieStack = { -- three big cookies, biscuit, chocolate and biscuit, 6 across, 6 tall, two chocolate chips on top (details)
			{ "Cookie", 6, 2, 4, 0, 0, 0, "biscuit" }, { "Cookie", 4, 2, 6, 0, 0, 0, "biscuit" },
			{ "Cookie", 6, 2, 4, 0, 2, 0, "choc" }, { "Cookie", 4, 2, 6, 0, 2, 0, "choc" },
			{ "Cookie", 6, 2, 4, 0, 4, 0, "biscuit" }, { "Cookie", 4, 2, 6, 0, 4, 0, "biscuit" },
			{ "Chip", 1, 0.4, 1, -1, 6, -1, "choc" }, { "Chip", 1, 0.4, 1, 1, 6, 1, "choc" },
		},
		TruffleTrio = { -- three chocolate truffles, 4 across, 4 tall: two side by side, one on top of them
			{ "Truffle", 2, 2, 2, -1, 0, 0, "choc" }, { "Truffle", 2, 2, 2, 1, 0, 0, "milkChoc" }, { "Truffle", 2, 2, 2, 0, 2, 0, "choc" },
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
		LollipopBlue = {
			{ "Base", 4, 2, 4, 0, 0, 0, "milkChoc" },
			{ "Stick", 2, 2, 2, 0, 2, 0, "sugar" }, { "Stick", 2, 2, 2, 0, 4, 0, "pop" }, { "Stick", 2, 2, 2, 0, 6, 0, "sugar" }, { "Stick", 2, 2, 2, 0, 8, 0, "pop" },
			{ "Head", 8, 10, 2, 0, 10, 0, "pop" }, { "Head", 10, 6, 2, 0, 12, 0, "pop" },
			{ "Check", 2.4, 2.4, 0.4, -2, 11.8, -1.2, "sugar" }, { "Check", 2.4, 2.4, 0.4, 2, 15.8, -1.2, "sugar" },
			{ "Check", 2.4, 2.4, 0.4, 2, 11.8, 1.2, "sugar" }, { "Check", 2.4, 2.4, 0.4, -2, 15.8, 1.2, "sugar" },
		},
		ShopFront = { -- the Sweet Shop's counter on the lower terrace, 24 x 9, 21 tall (front -Z): a biscuit counter with our tile on its
			-- face, a chocolate top and a caramel panel, three caramel jars with cream labels, coloured lids and glowing sweets on it
			-- (fix round 3: their grey glass read as unfinished), two posts in 2-stud stripes (like the canes) and a striped awning
			-- (1-stud slats) with a valance; every block on an even bottom
			{ "Counter", 20, 6, 6, 0, 0, 0, "biscuit", { tile = true, faces = { "Front" } } }, { "CounterTop", 24, 2, 8, 0, 6, -1, "choc" }, { "Panel", 16, 4, 0.4, 0, 2, -3.2, "caramel" },
			{ "Jar", 4, 6, 4, -6, 8, 0, "caramel" }, { "JarLabel", 4.4, 2, 4.4, -6, 10, 0, "sugar" }, { "JarLid", 4, 2, 4, -6, 14, 0, "candyRed" }, { "Sweet", 2, 2, 2, -6, 16, 0, "candyRedNeon", { neon = true } },
			{ "Jar", 4, 6, 4, 0, 8, 0, "caramel" }, { "JarLabel", 4.4, 2, 4.4, 0, 10, 0, "sugar" }, { "JarLid", 4, 2, 4, 0, 14, 0, "choc" }, { "Sweet", 2, 2, 2, 0, 16, 0, "goldNeon", { neon = true } },
			{ "Jar", 4, 6, 4, 6, 8, 0, "caramel" }, { "JarLabel", 4.4, 2, 4.4, 6, 10, 0, "sugar" }, { "JarLid", 4, 2, 4, 6, 14, 0, "pop" }, { "Sweet", 2, 2, 2, 6, 16, 0, "oreNeon", { neon = true } },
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
		-- cream and the caramel ones; it stands behind its cupcake (CupcakeCorner)
		SprinkleHeap = {
			{ "Sprinkle", 4, 2, 2, -2, 0, -2, "sugar" }, { "Sprinkle", 2, 2, 4, 2, 0, -1, "candyRed" },
			{ "Sprinkle", 4, 2, 2, -2, 0, 2, "caramel" }, { "Sprinkle", 2, 2, 4, -1, 2, 0, "pop" },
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
		-- (2026-12-05, Max's floor edge, Max: "looks good but fix it up a bit"): a 6th value in a layer is its own depth, its
		-- lip flush (Biome03.layerDepth). The five layers with bottoms at +20 to +36 sat 0 to 8 studs over the dirt at the
		-- common level III stops (+32.7 down to about +14, intoStuds 10) and in the fall, so they read as rails over the dirt;
		-- they are 0.6 deep now (were 2, lips 2.5), with their colours, heights, lips, under-strips and drips kept. The four
		-- layers with bottoms at +48 to +56 did the same over level II's deeper stops (+43.7 to about +62; seen at +58 from
		-- the fall camera), so they are 0.6 deep too. The two at +38 and +40 stay proud: level III's dirt stays 5.3 or more
		-- under them (7.3 from +40), and level II's dirt meets them only on its last 0.3 studs (+43.7 to +44).
		under = { height = 2, proud = 0.4, icing = "wallShade" }, -- the under-strips (faces on ring 95.6); `icing` is the strip's colour under the icing band
		sectors = { -- whole sides (side i faces 15 i degrees), each place's accent colour (wall drips) and its layers, bottom first:
			-- { bottom above the band's bottom, height with the lip, body colour, lip colour (lighter), under-strip colour (darker) }
			-- Fix round 3: the Fountain's accent is the gold of its rims (caramel; was candy blue), the Garden's the lollipop's blue (was mint)
			{ name = "Fountain", accent = "caramel", sides = { 22, 23, 0, 1, 2, 3 }, layers = { { 20, 6, "choc", "milkChoc", "wallShade", 0.6 }, { 38, 6, "choc", "milkChoc", "wallShade" }, { 56, 6, "choc", "milkChoc", "wallShade", 0.6 } } }, -- thick dark chocolate
			{ name = "Shop", accent = "candyRed", sides = { 4, 5, 6, 7, 8 }, layers = { { 24, 4, "caramel", "caramelLight", "milkChoc", 0.6 }, { 40, 4, "caramel", "caramelLight", "milkChoc" }, { 56, 4, "caramel", "caramelLight", "milkChoc", 0.6 } } }, -- toffee, higher
			{ name = "Court", accent = "pop", sides = { 9, 10, 11, 12, 13, 14, 15, 16 }, layers = { { 20, 4, "choc", "milkChoc", "wallShade", 0.6 }, { 36, 4, "caramel", "caramelLight", "milkChoc", 0.6 }, { 52, 4, "choc", "milkChoc", "wallShade", 0.6 } } }, -- the layer cake
			{ name = "Garden", accent = "pop", sides = { 17, 18, 19, 20, 21 }, layers = { { 28, 4, "choc", "milkChoc", "wallShade", 0.6 }, { 48, 4, "caramel", "caramelLight", "milkChoc", 0.6 } } }, -- two bands, more wafer: the bakery shelves stand on them
		},
		icing = { bottom = 81.333, height = 4, face = 94, color = "icingWarm" }, -- laid over the cap's lip (ring 95): the middle floor's eye line (2026-12-05: was 68 with the plateau at 72, 70 at 74; at 85.333 it sits on the lip again, 6 or more over every level II stop (+75.3) and under every level I stop's dirt)
	},
	drips = { -- drips hang under the icing band and under every layer (in its colour), clear of the layer or ground below
		icing = { perSide = 5, depth = 2, lengths = { 4, 8, 2, 6 }, accentEvery = 3 }, -- every third one in its place's accent colour (XB-02: the accent repeats round the band at the middle floor's eye line)
		layer = { perSide = 2, every = 2, depth = 2, lengths = { 2, 6, 4 } }, -- on every second side, staggered per layer
	},
	drip = { width = 2, wide = 4, wideEvery = 4, tip = 2, jitter = 1, gap = 1, shortest = 2 }, -- every fourth drip is 4 wide with a 2 x 2 tip; jitter in whole studs; a drip ends `gap` over what is below it, or is left out if shorter than `shortest`
	-- no drips this many studs either side of a fall's, an alcove's or a bakery shelf's middle, nor behind the lead (180) or the Sweet Shop
	dripClear = { fall = 13, alcove = 9, shelf = 14, arcs = { { 156, 204 }, { 80, 100 } } },
	-- The lead landmark: the Layer Cake Tower, five iced tiers on a chocolate board in front of the cake wall, three striped
	-- candles with Neon flames and cores. Fix round 3 (Rule 1, S): it stands at 180 degrees (was 210, 30 off south) and is
	-- re-stacked: the lower four tiers taller (20, 18, 18, 18), so the top tier (14) ends at band 106 and its white icing at
	-- 108; the candles are 4 tall (108 to 112), the flames 112 to 116, the cores to 118. The top floor sees, at rings 73 to
	-- 82, the top tier's upper band from band 103.3 (BandTests' eye; 102.8 from the camera's height), its icing, its blue
	-- dots, the candles and the flames: 14.7 studs of height, 34 of width (11.4 x 26.2 degrees from the top floor's eye),
	-- 72.8% of the compass parts' face area above the floor's sightline. Those parts are the S compass piece: the top tier's
	-- upper `compass` studs (a part of their own), its icing, dots, candles, flames and cores. The rest of the cake is `lead`.
	lead = {
		angle = 180, ring = 80, terrace = 1, direction = "S", -- 180 is the middle of side 12: the cake wall behind it is flat for 12.6 studs either side
		board = { width = 66, front = 65, back = 89, height = 2 },
		tiers = { -- bottom first: width along the ring, front and back ring, body height, body and icing colours; `dots` puts
			-- candy-blue dots near the body's foot or its top; `drips = false` leaves the drips out (white icing on a white body);
			-- `compass` (studs) is the body's top band that belongs to the S compass piece, built as a part of its own
			{ width = 64, front = 66, back = 88, height = 28, body = "icing", icing = "pop", dots = "foot" }, -- (2026-12-05: was 20 with the terrace at 8; the terrace went to 0, so the tower's top stays at band 112 and its top tier is not level with the +100 stop, edges council)
			{ width = 56, front = 68, back = 88, height = 18, body = "pop", icing = "icing" },
			{ width = 48, front = 70, back = 88, height = 18, body = "icing", icing = "pop", dots = "foot" },
			{ width = 40, front = 72, back = 88, height = 18, body = "pop", icing = "icing" },
			{ width = 32, front = 74, back = 88, height = 14, body = "icing", icing = "icing", dots = "top", drips = false, compass = 6 }, -- all backed at ring 88: the board 1.49 off the wafer, tier 1's back corners 0.22 in front of the Court layers' lips on sides 11 and 13, the others further off
		},
		icing = 2, -- each tier's icing slab, this thick ...
		icingOver = 1, -- ... this much wider than the body at both sides and the front (the drips hang under that overhang, as deep as it) ...
		icingShort = 1, -- ... and this much short of the body's back
		drips = { 6, 2, 8, 4 }, -- drip lengths down a tier's front, in turn ...
		sideDripPhase = 3, -- ... and down its sides from this far on in the list, so the sides do not run in step with the front
		dripEvery = 4, dripWidth = 2, sideDrips = 2,
		dripCut = 2, dripCutDotted = 6, -- a drip is at most the body's height minus this (more on the tiers dotted at their foot)
		dot = Vector3.new(2, 2, 0.5), dotEvery = 8, dotAt = 2, dotTop = 3, -- candy-blue dots: their bottom `dotAt` over a tier's foot, or `dotTop` under its top
		candles = { { -10, 4 }, { 0, 4 }, { 10, 4 } }, -- { studs along, height }; 4 x 4, in 2-stud bands from the bottom: icing, pop; tops at band 112
		candle = 4, candleBand = 2, candleRing = 80, -- on the top tier's icing (rings 73 to 87), on the 2-stud grid: rings 78 to 82
		flame = Vector3.new(4, 4, 4), -- the flame on every candle, Neon flameNeon ...
		core = Vector3.new(2, 4, 2), coreAt = 2, -- ... and its core, Neon flameCore, from this far above the candle's top (2 studs over the flame, 2 under the ceiling)
		-- The hero's lighting moment (W4), 3 lights: a warm light in each outer flame (range 14 from band 114: the sphere ends at the
		-- slab's top, band 128, so Crystal Falls above stays unlit, review B02-03), now brightness 2, which warms the sponge
		-- ceiling over the candles and the tier's top; and a spotlight hidden in the trim over the cake (the S name plate),
		-- aimed down and outward at the top tier's face and the candles: a light that only points down reaches nothing above.
		light = { range = 14, brightness = 2, color = Color3.fromRGB(255, 196, 120), flames = { 1, 3 } },
		spot = { ring = 65.5, y = 121, aim = Vector2.new(76, 103), range = 30, angle = 60, brightness = 2, color = Color3.fromRGB(255, 206, 150) }, -- its bulb's ring and band, and the { ring, band } it points at
		sparkle = { rate = 3, lifetime = { 1.5, 3 }, speed = { 0.3, 0.8 }, size = { 1.6, 0.6 }, sizeJitter = 0.3, transparency = { 0, 0.3 }, fade = 0.2, spread = 70, accel = Vector3.new(0, 0.3, 0), spin = 90, emission = 1 },
	},
	-- The three smaller landmarks stand on the plateau's front lip (B03-01), each with its own candy colour and a Neon accent.
	dispenser = { -- the Sweet Dispenser (E): a candy-red gumball machine, its open cage piled with gumballs, some glowing, a lit
		-- candy window and a glowing crank knob; two tall jars of glowing sweets at the ends of its plinth. Fix round 3 (Rule 1, E):
		-- its crown is the E compass piece, chunkier and higher: a red frame (band 102 to 106) on the cage's posts, a stepped red
		-- dome (106 to 114) and a Neon candy-blue knob (114 to 118); 16 studs of height and 42 of width in the strip from ring 99
		-- (9.0 x 24.0 degrees), all of it above the floor's sightline (101.5 there). The cage is 12 tall (was 16), so the crown
		-- starts under the sightline's level; the gumballs are red, cream, caramel and blue (no mint, no lemon).
		angle = 90, ring = 108, direction = "E",
		plinth = Vector3.new(64, 2, 18),
		cabinet = Vector3.new(40, 10, 16), -- (2026-12-05, final stop depths: was 14; the plateau rose 11.333, the body lost 12 so the knob still ends at band 117.3)
		panel = Vector3.new(20, 6, 1), panelAt = Vector2.new(-4, 2), -- on the cabinet's face: its middle this far along, its bottom this far above the cabinet's bottom (over the chute) (2026-12-05: was 8 tall at 4, for the 10-stud cabinet)
		window = Vector3.new(16, 4, 0.4), windowAt = 1, -- Neon candy blue on the panel, its bottom this far above the panel's (1 stud of panel round it; 2026-12-05: was 2)
		chute = Vector3.new(8, 2, 4), -- the chocolate tray the sweets drop into, at the cabinet's foot under the panel, out towards the pit
		crank = Vector3.new(2, 2, 2), crankAt = Vector2.new(12, 5), knob = Vector3.new(4, 4, 2), -- a stem out of the face and a Neon candy-blue knob on it (the knob's bottom even), 4 studs right of the panel (2026-12-05: crankAt was (12, 9), for the 10-stud cabinet)
		neck = Vector3.new(40, 2, 16), -- a sugar band on the cabinet, as wide as the cage
		cage = Vector2.new(40, 16), post = 2, cageHeight = 6, -- (2026-12-05: was 12, then 10 with the plateau at 74; 6 with it at 85.333, the pile two rows deep so it still stands 2 over the posts) four sugar corner posts on the neck, the crown on them
		gumball = 4, -- the pile, 8 x 3, 7 x 2 and 6 x 1 gumballs, 6 of them Neon: { studs along, bottom above the cage's floor, studs towards the pit, colour, Neon }
		gumballs = {
			{ -14, 0, 4, "candyRed" }, { -10, 0, 4, "sugar" }, { -6, 0, 4, "pop", true }, { -2, 0, 4, "candyRed" }, { 2, 0, 4, "caramel" }, { 6, 0, 4, "candyRed", true }, { 10, 0, 4, "sugar" }, { 14, 0, 4, "pop" },
			{ -14, 0, 0, "pop" }, { -10, 0, 0, "candyRed" }, { -6, 0, 0, "sugar" }, { -2, 0, 0, "candyRed" }, { 2, 0, 0, "caramel" }, { 6, 0, 0, "candyRed" }, { 10, 0, 0, "pop" }, { 14, 0, 0, "sugar" },
			{ -14, 0, -4, "candyRed" }, { -10, 0, -4, "caramel" }, { -6, 0, -4, "candyRed" }, { -2, 0, -4, "sugar" }, { 2, 0, -4, "pop" }, { 6, 0, -4, "candyRed" }, { 10, 0, -4, "sugar" }, { 14, 0, -4, "candyRed" },
			{ -12, 4, 2, "sugar" }, { -8, 4, 2, "candyRed", true }, { -4, 4, 2, "pop" }, { 0, 4, 2, "candyRed", true }, { 4, 4, 2, "caramel" }, { 8, 4, 2, "candyRed" }, { 12, 4, 2, "sugar" },
			{ -12, 4, -2, "candyRed" }, { -8, 4, -2, "pop" }, { -4, 4, -2, "sugar" }, { 0, 4, -2, "candyRed" }, { 4, 4, -2, "candyRed", true }, { 8, 4, -2, "caramel" }, { 12, 4, -2, "pop", true },
			-- (2026-12-05, final stop depths: the third row (6 gumballs at 8, 3 of them Neon) is gone with the shorter cage; three of row two are Neon in its place)
		},
		frame = Vector3.new(42, 4, 18), -- the crown: a red frame on the posts, 1 stud over the cage each side ...
		dome = { Vector3.new(34, 2, 14), Vector3.new(24, 2, 10) }, -- ... a stepped red dome on it ... (2026-12-05, final stop depths: steps 4 -> 2 tall)
		top = Vector3.new(6, 4, 6), -- ... and the Neon candy-blue knob (band 114 to 118)
		jars = { along = 26, base = Vector3.new(8, 2, 8), body = Vector3.new(6, 12, 6), label = Vector3.new(6.4, 4, 6.4), labelAt = 6, rim = Vector3.new(8, 2, 8), sweet = 2,
			sweets = { { -1, 0, -1, "candyRed" }, { 1, 0, -1, "pop" }, { -1, 0, 1, "caramel" }, { 1, 0, 1, "candyRed" }, { 0, 2, 0, "pop" } } }, -- on the plinth, their bases 2 studs off the cabinet and 2 in from the plinth's ends; base in footColor, body caramel, label cream, rim red; sweets: { x, bottom over the rim, z, colour } (all Neon)
		jarColors = { body = "caramel", label = "sugar" },
		light = { range = 30, brightness = 0.8, color = Color3.fromRGB(225, 235, 255), at = 20, out = 2 }, -- inside the pile (the gumball of its second layer at 0 along, 2 out; 2026-12-05: was 24, the cabinet is 4 shorter)
		sweets = { rate = 0.7, lifetime = { 0.7, 1 }, speed = { 4, 7 }, size = { 1.2, 1.2 }, sizeJitter = 0.25, transparency = { 0, 0 }, fade = 0.02, spread = 25, accel = Vector3.new(0, -40, 0), spin = 200 },
	},
	lollies = { -- the Checker Lollies (W): lollipops with heads of 4-stud cubes, the corners left out (a stepped disc facing the pit),
		-- their coloured cells round the middle Neon. Fix round 3 (Rule 1, W): one giant lollipop at 270 is the W compass piece,
		-- its head 7 cells across and 6 tall (28 x 24, band 94 to 118) in candy-blue diagonal stripes with every third
		-- diagonal sugar (blue leads, two to one), its four blue middle cells Neon; 17 studs of its height and 28 of its width in
		-- the strip from ring 106 (10.3 x 15.1 degrees), 77% of its face above the floor's sightline (101.05). Two small ones
		-- flank it, their heads (band 82 to 98, 82 to 94) under the sightline: red and caramel, each with a sugar checker.
		angle = 270, direction = "W",
		pops = { -- { studs along, ring, head's top above the plateau, cells across, cells tall, colours in turn along the head's diagonals, the compass piece }
			{ 0, 108, 32, 7, 6, { "pop", "pop", "sugar" }, true }, -- (2026-12-05: heads' tops were 46, 26, 22 over the plateau at 72, 44, 24, 20 at 74; the giant's is 32 at 85.333, its stick 12 shorter, so its head stays at band 94 to 118; the small ones keep 24 and 20, 11.3 higher)
			{ -22, 104, 24, 4, 4, { "candyRed", "sugar" } },
			{ 22, 104, 20, 3, 3, { "caramel", "sugar" } },
		},
		cell = 4, stick = 4, stripe = 4, base = Vector3.new(8, 2, 8), -- the base in footColor
		round = 6, cornerCut = { small = 0, large = 1 }, -- a head leaves out every cell whose distance from a corner (in cells, both ways added) is at most `large` (three cells a corner) when it is `round` cells across and tall or more, else at most `small` (one cell)
		glow = 1, -- coloured cells within this many cells of the head's middle are Neon (B03-05)
		stickColors = { "sugar", "pop" },
		light = { range = 22, brightness = 0.8, color = Color3.fromRGB(220, 232, 255) }, -- inside the tallest head (band 106: the sphere ends at 128); its bulb in that head's first colour, as Neon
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
	-- The N compass piece (fix round 3, Rule 1): a giant candy bar hung on two cords beside the landing, west of it. From
	-- the pit, west to east: bare chocolate (a slab with raised milk-chocolate squares and a bite out of its top corner),
	-- a candy-red paper wrapper with a cream band round it, and gold foil (Neon, the accent) sticking out of the wrapper's
	-- end. The wrapper and the foil are blocks of their own beside the slab, not sleeves over it.
	-- After the review of fix round 3 (m1, m2 and the world session's re-measure, every opaque part blocking: 6.8 x 10.0
	-- degrees and 57% seen from the real N camera, the west hanging posts 22%, the west name plate 17%; an unsaturated body):
	-- out at ring 150 and 30 wide (24 at ring 130), 18 tall (14), hung 4 under the ceiling (2), band 98 to 116, with the red
	-- wrapper. Computed from the real N camera (12.07 behind the pit centre, 7.74 over the top floor), the body alone (no
	-- cords): 6.8 x 10.8 degrees; seen 70.6% in a ray model of the landing (fine grid, every opaque landing part blocking:
	-- hanging posts 21%, the plate 3% (the top 2 studs of the east part only), the deck 2%, the rails 3%; the model put the
	-- old bar at 62.8%, the measure at 57%). Its foot (97.5 with the wrapper) 1.9 over the floor edge's sightline (95.6);
	-- the foil at azimuth 5.6 to 7.2 degrees, clear of the posts (8.0 to 9.0, 9.8 to 10.9). Its middle stays at 12 degrees
	-- off north, its east end (foil included) 15.8 studs west of the north line: beside the landing (30 wide), never in front
	-- of the deck or the rail's notch. Red covers about a quarter of its face: chocolate leads, so it never matches the red
	-- crown (E).
	chocolateBar = {
		angle = 348, ring = 150, direction = "N", -- the ring of the slab's face; the squares and the wrapper stand in front of it (to ring 147.5)
		below = 4, -- the bar's top this far under the ceiling (band 116): the cords span the gap
		bar = Vector3.new(30, 18, 2), -- the whole bar's width (foil, wrapper and bare chocolate), its height, the slab's depth behind its face
		segment = Vector2.new(4, 4), groove = 2, cols = 2, rows = 3, proud = 2, -- the raised squares on the bare chocolate (centred on it), the grooves between them, how far they stand out
		bite = { Vector2.new(6, 4), Vector2.new(2, 2) }, -- { width, depth } of the bite's two steps, from the bare end's top corner: the deep one at the top, the shallow one under its end
		biteEnd = -1, -- the bare, bitten end: -1 the counter-clockwise end (west, away from the landing), 1 the clockwise end
		foil = 4, foilOver = 0.25, -- the gold foil at the other end, this wide and this much proud of the bar all round (and past its end) ...
		wrapper = 8, wrapperOver = 0.5, -- ... the candy-red paper between it and the bare chocolate, this wide and this much proud ...
		label = 2, labelOver = 0.2, -- ... a cream band round the paper at half height, this tall and this much proud of the paper
		cords = { -7, 7 }, cord = 2, -- two chocolate cords from the ceiling to the bar's top (the paper's or the slab's), this far along either side of its middle, this thick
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
	-- Fix round 3: the curtain moves from 165 to 225 (side 15), since the cake at 180 covers 153 to 207 degrees.
	falls = {
		{ name = "TwinFall", angle = 60, form = "twin", streams = { -4, 4 }, widths = { 4, 6 }, split = 40, basin = Vector2.new(24, 14), puddle = Vector2.new(16, 6) },
		{ name = "CurtainFall", angle = 225, form = "curtain", streams = { 0 }, widths = { 16, 20 }, split = 40, basin = Vector2.new(26, 14), puddle = Vector2.new(24, 6) },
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
	-- Fix round 3, Rule 2: bakery shelves on the Lolly Garden's bare wafer bands (the widest of the cake wall's, 14 studs each),
	-- each a caramel board resting on a layer's lip with two chocolate brackets under it against the lip, and a story group
	-- on it (one big piece, a middle one, a small one); wall-mounted, nothing floats. { angle (a side's middle), the layer of
	-- its place the board rests on, group }
	shelves = { { 285, 2, "BakeShelf" }, { 300, 1, "CookieShelf" } },
	shelf = { board = Vector3.new(24, 2, 8), bracket = Vector3.new(2, 4, 2), bracketAt = 9, color = "caramel", bracketColor = "milkChoc",
		room = 1 }, -- the items stay this far under the under-strip of the layer above (asserted: 11 studs of room on both shelves; the tallest item, the little cake, is 10)
	-- The ceiling holds no chandeliers any more (fix round 3: their red, green, blue and yellow gumballs were the primary-colour
	-- props the council saw in every top view); the N chocolate bar is the one hanging piece besides the icing ledge's drips.
	-- The icing ledge under the ceiling all round the backdrop (B03-03: the top floor saw a plain caramel band there), 6 deep
	-- (rings 154 to 160), with cream drips (fix round 3: no candy-blue ones, so the compass pieces own the strip's colour);
	-- none behind the lead's candles
	icingLedge = { inner = 154, height = 6, color = "icingWarm",
		drips = { perSide = 4, width = 2, wide = 4, wideEvery = 3, lengths = { 4, 8, 6, 10 }, colors = { "icingWarm" } },
		-- no drip whose own angle (at the drip's middle) lies in these arcs: from the top floor S view the candles project onto
		-- the backdrop at about 171 to 189 degrees, so the nearest drips left stand 11 degrees or more off them
		clear = { { 160, 200 } } },
	animalSpots = { 22, 120, 258, 325 }, -- four more animal spots on the lower terrace, in the gaps between the places ...
	animalSpotOut = 72, -- ... this far from the pit's axis ...
	terraceSpot = Vector3.new(4, 2, 4), -- ... each a 2-stud candy-blue pad, a block rather than a bar (B03-10: the 0.3 and 1-stud pads read as slivers at the lip)
	-- Props on the terraces and the shelves, as story groups: { kit model, studs along the ring, studs outward, yaw, scale }.
	-- Yaw 180 faces the pit. Every scale is 1 and every yaw a multiple of 90 (B03-07). Fix round 3: the counter's candy jar,
	-- the shop's two bonbons and the garden's mint lollipop and bonbon are gone (clutter at the rim).
	groups = {
		ChocCorner = { { "ChocBar", -6, 0, 0, 1 }, { "BonbonRed", 6, 3, 90, 1 }, { "BonbonBlue", 2, -8, 0, 1 } },
		SweetShop = { { "ShopFront", 0, 0, 180, 1 } },
		CupcakeCorner = { { "Cupcake", -7, 2, 0, 1 }, { "MacaronStack", 6, 4, 0, 1 }, { "SprinkleHeap", -1, 12, 0, 1 } }, -- the heap behind the cupcake on rings 85 to 91
		LollyGarden = { { "LollipopRed", -8, 4, 180, 1 }, { "LollipopBlue", 6, 2, 180, 1 }, { "MacaronStack", -1, -6, 0, 1 } },
		RockSpot = { { "RockCandy", 0, 0, 0, 1 } },
		-- Rule 2: on the shelves (along the board, outward from its middle) and on the plateau in front of the backdrop
		BakeShelf = { { "MiniCake", -6, 0, 0, 1 }, { "CookieStack", 3, 0, 0, 1 }, { "TruffleTrio", 9, 0, 0, 1 } },
		CookieShelf = { { "BonbonBlue", -5, 0, 0, 1 }, { "CookieStack", 4, 0, 0, 1 }, { "TruffleTrio", 9, 0, 0, 1 } },
		BakeryCorner = { { "CupcakeLarge", -6, 0, 0, 1 }, { "MacaronStack", 6, 2, 0, 1 }, { "Cupcake", 14, -2, 0, 1 }, { "CookieStack", -16, -4, 0, 1 }, { "TruffleTrio", 2, -8, 0, 1 } }, -- tops at band 92 or under: hidden from the top floor (its sightline at ring 150 is 93.6 from the camera's eye, 97.9 from BandTests')
	},
	-- Where the groups go: { group, angle, ring, terrace }. Nothing under the landing (within 12.5 degrees of north on the
	-- lower terrace); one group or two per place, the gaps quiet.
	placements = {
		{ "ChocCorner", 338, 80, 1 }, -- Fountain Terrace, west of the landing
		{ "SweetShop", 90, 88, 1 }, -- Sweet Shop, under the Dispenser: its awning (band 28 to 29) 1 stud in front of the caramel layer's lip
		{ "CupcakeCorner", 142, 76, 1 }, -- Cake Court, east of the cake
		{ "LollyGarden", 293, 80, 1 }, { "RockSpot", 263, 74, 1 }, -- Lolly Garden
		{ "BakeryCorner", 145, 150, 2 }, -- Rule 2: the plateau in front of the backdrop's bare field (seen from the middle floor), where two wafer blocks stood
	},
	-- Wafer blocks on the plateau against the backdrop, in the gaps (B03-08: they were flat cardboard cut-outs): our tile on
	-- their faces, a cream filling set in between blocks, an icing cap with two drips; tops at band 94 or under
	far = {
		items = { { 15, 14, 3 }, { 62, 16, 3 }, { 238, 16, 2 }, { 328, 14, 3 }, { 345, 14, 2 } }, -- { angle, width, wafer blocks }; 15 and 345 flank the Sugar Gate in the landing's view (138 and 152 gave way to the bakery corner)
		block = 6, filling = 1, fillingInset = 1, depth = 6, color = "biscuit",
		cap = 2, capOver = 1, drip = 1, drips = { { -3, 3 }, { 4, 5 } }, -- { studs along, length } under the cap's front
	},
	texture = { square = "rbxasset://textures/particles/SquareParticle.png", sparkle = "rbxasset://textures/particles/sparkles_main.dds" },
}
