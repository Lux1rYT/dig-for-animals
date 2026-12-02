-- Config.B03 snippet for gen/WorldConfig.luau (impl-b03, 2026-12-01), from research/phase3/b03_wafer_cliffs_spec_v002.md.
-- Status: reviewed, not run (2026-12-01). Compiled with loadstring("local Config = {} " .. this text).
--
-- WHERE IT GOES: after the closing brace of `Config.B02 = { ... }` and before `function Config.square` (anchor by key,
-- not by line: two sessions edit WorldConfig). Everything from the banner below to the closing brace of Config.B03.
--
-- OTHER WORLDCONFIG LINES THAT CHANGE WITH IT (exact old and new text):
--   1. Config.BuiltBiomes (today line 974), when biome 3 is built; Dev.run("shared") then rebuilds the rail and ruler:
--      old: Config.BuiltBiomes = 2 -- how many biomes are built: the rail, the ruler, the markers and the checks reach this deep
--      new: Config.BuiltBiomes = 3 -- how many biomes are built: the rail, the ruler, the markers and the checks reach this deep
--   2. The "THE REAL BUILD" header (today line 390):
--      old: -- Config.Shared (rail, ruler, landing, markers) and one table per biome (Config.B01, Config.B02).
--      new: -- Config.Shared (rail, ruler, landing, markers) and one table per biome (Config.B01, Config.B02, Config.B03).
--   3. Config.Shared.nextMarker: nothing to add for biome 3. impl-b02's research/phase3/impl/shared_config.luau already
--      gives its marker Max's colour, neon[3] = { "orePart", 1 } (the ore's Neon colour #2662CC, measured #0194FE).
--   Not in WorldConfig's biome part, for the stands session: Hub.mapRows, the Wafer Cliffs row gets `discovered = true`.
--
-- KEYS ADDED AGAINST THE SPEC'S SECTION 14 (so no stud number stays in Biome03.luau): lead.icingOver, lead.icingShort,
-- dispenser.chuteAt, dispenser.panelAt, fountain.trayLift, fountain.curtainWidths, fall.dropInset.
-- KEYS OF THE FRAMEWORK THIS RELIES ON (gen/BiomeBuild.luau as impl-b01 left it, 2026-12-01 18:27): `sizeJitter` in
-- every emitter spec (Biome.emitter reads `E.sizeJitter or 0`); the trim list form is unchanged (BiomeBuild builds its
-- lowest stripe exact and closes the plates' corners in colors.plate: nothing to set here). The new optional
-- `capTopTile` is not set (the spec does not ask for it).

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
Config.B03 = {
	index = 3,
	key = "WaferCliffs",
	name = "Wafer Cliffs",
	folder = "B03_WaferCliffs",
	seed = 303, -- used only for the jitter of the cake wall's drips
	strongTile = false, -- the soft tile, for a bright wall (BiomePalette[3].tile = "soft")
	ceilingTile = true, -- the sponge underside carries our tile
	terraces = {
		{ floor = 8, inner = 64, outer = 96 }, -- lower terrace: gumdrop gardens, chocolate basins, the Layer Cake Tower, animal spots
		{ floor = 72, inner = 96, outer = 160 }, -- the plateau, the cake's flat top: the three smaller landmarks (48 studs of headroom)
	},
	-- the far wall, top first: caramel under the ceiling (what the first sight sees behind the candles), wafer bands below
	backdrop = { ring = 160, bands = { { 14, "back5" }, { 18, "back4", tile = true }, { 16, "back3", tile = true } } },
	trim = { { 2, "choc" }, { 4, "cliff", tile = true }, { 2, "caramel" } }, -- a cake's edge; no white stripe over the first sight, no Neon
	nameSides = { 6, 12, 18 },
	colors = {
		ceiling = Color3.fromRGB(217, 174, 120), -- sponge, L 0.78: a step darker than the wafer wall (0.87), with the soft tile
		plate = Color3.fromRGB(235, 223, 206), -- a light plate, 0.082 under the hero's white in side light
		plateText = Color3.fromRGB(104, 72, 56),
		icing = Color3.fromRGB(255, 255, 255), -- the Layer Cake Tower only: the lightest thing in the biome
		icingWarm = Color3.fromRGB(235, 223, 206), -- every other icing: the icing band, wall drips, pours, the dispenser's dome, cupcakes
		vanilla = Color3.fromRGB(233, 218, 191), -- canes' cream, lolly checker and sticks, dispenser posts and panel, mugs, the fountain
		choc = Color3.fromRGB(104, 72, 56), -- luminance 0.079 (above the near-black line), 0.137 from the dig floor
		milkChoc = Color3.fromRGB(140, 96, 70), -- the falls' edges, dashes, rolls and foam, basin surfaces, cocoa, recesses
		caramel = Color3.fromRGB(190, 128, 72),
		biscuit = Color3.fromRGB(212, 160, 102), -- cookies, door and alcove frames, cane feet, lolly bases, basin walls
		lemon = Color3.fromRGB(234, 219, 154), -- 2-stud parts only: it sits 0.037 from the wafer
		apricot = Color3.fromRGB(233, 180, 140), -- C 0.082, under the wall's 0.090
		apricotLight = Color3.fromRGB(250, 206, 166),
		sky = Color3.fromRGB(169, 198, 240), -- pale blue sweets (not the candy blue, which stays on the heroes)
		skyLight = Color3.fromRGB(208, 224, 248),
		popLight = Color3.fromRGB(141, 184, 255), -- rock candy beside an animal spot (it hints at the ore)
		floss = Color3.fromRGB(196, 220, 248), -- cotton candy
		flossLight = Color3.fromRGB(220, 233, 251),
		flame = Color3.fromRGB(255, 194, 51), -- the intended flame: particles and the lead's light only, never a part
		flameNeon = Color3.new(0.58, 0.4412, 0.116), -- flame x 0.58 as a Neon part: rendered #FFB900 (Star Side's chart row, close view); Max keeps this amber until a capture under the WaferCliffs preset decides
		recess = Color3.fromRGB(140, 96, 70), -- milk chocolate behind every door and alcove (a near-black recess read as a hole)
	},
	-- The prop kit (ReplicatedStorage.WorldKit.WaferCliffs). Round sweets are stepped: two crossed slabs per tier. Sizes are
	-- multiples of 2 and bottoms even, except details of a stud or less; large sizes are their own models, never a scale.
	kit = {
		Gumdrop = { -- 8 across, 8 tall
			{ "Drop", 8, 4, 6, 0, 0, 0, "sky" }, { "Drop", 6, 4, 8, 0, 0, 0, "sky" },
			{ "Drop", 6, 2, 4, 0, 4, 0, "sky" }, { "Drop", 4, 2, 6, 0, 4, 0, "sky" }, { "Sugar", 2, 2, 2, 0, 6, 0, "skyLight" },
		},
		GumdropApricot = {
			{ "Drop", 8, 4, 6, 0, 0, 0, "apricot" }, { "Drop", 6, 4, 8, 0, 0, 0, "apricot" },
			{ "Drop", 6, 2, 4, 0, 4, 0, "apricot" }, { "Drop", 4, 2, 6, 0, 4, 0, "apricot" }, { "Sugar", 2, 2, 2, 0, 6, 0, "apricotLight" },
		},
		GumdropLarge = { -- 12 across, 12 tall
			{ "Drop", 12, 6, 8, 0, 0, 0, "sky" }, { "Drop", 8, 6, 12, 0, 0, 0, "sky" },
			{ "Drop", 8, 4, 6, 0, 6, 0, "sky" }, { "Drop", 6, 4, 8, 0, 6, 0, "sky" }, { "Sugar", 4, 2, 4, 0, 10, 0, "skyLight" },
		},
		GumdropTrio = { -- three small gumdrops, 16 x 14, 4 tall
			{ "Drop", 6, 2, 4, -5, 0, -3, "vanilla" }, { "Drop", 4, 2, 6, -5, 0, -3, "vanilla" }, { "Sugar", 2, 2, 2, -5, 2, -3, "lemon" },
			{ "Drop", 6, 2, 4, 5, 0, -3, "apricot" }, { "Drop", 4, 2, 6, 5, 0, -3, "apricot" }, { "Sugar", 2, 2, 2, 5, 2, -3, "apricotLight" },
			{ "Drop", 6, 2, 4, 0, 0, 5, "sky" }, { "Drop", 4, 2, 6, 0, 0, 5, "sky" }, { "Sugar", 2, 2, 2, 0, 2, 5, "skyLight" },
		},
		LollipopTree = { -- 20 tall: a striped stick, a stepped round head 10 across facing front and back, two icing swirls
			{ "Base", 4, 2, 4, 0, 0, 0, "biscuit" },
			{ "Stick", 2, 4, 2, 0, 2, 0, "vanilla" }, { "Stick", 2, 4, 2, 0, 6, 0, "caramel" }, { "Stick", 2, 2, 2, 0, 10, 0, "vanilla" },
			{ "Head", 10, 6, 2, 0, 12, 0, "sky" }, { "Head", 6, 10, 2, 0, 10, 0, "sky" },
			{ "Swirl", 2, 2, 1, 2, 16, -1.5, "icingWarm" }, { "Swirl", 2, 2, 1, -2, 12, -1.5, "icingWarm" },
		},
		LollipopTreeLarge = { -- 24 tall, a head 12 across (the plateau's size)
			{ "Base", 6, 2, 6, 0, 0, 0, "biscuit" },
			{ "Stick", 2, 4, 2, 0, 2, 0, "vanilla" }, { "Stick", 2, 4, 2, 0, 6, 0, "caramel" }, { "Stick", 2, 4, 2, 0, 10, 0, "vanilla" },
			{ "Head", 12, 8, 2, 0, 14, 0, "sky" }, { "Head", 8, 12, 2, 0, 12, 0, "sky" },
			{ "Swirl", 2, 2, 1, 2, 18, -1.5, "icingWarm" }, { "Swirl", 2, 2, 1, -2, 14, -1.5, "icingWarm" },
		},
		CandyCanePost = { -- 12 tall, chocolate and vanilla stripes, a hook at the top
			{ "Stem", 2, 2, 2, 0, 0, 0, "vanilla" }, { "Stem", 2, 2, 2, 0, 2, 0, "choc" }, { "Stem", 2, 2, 2, 0, 4, 0, "vanilla" },
			{ "Stem", 2, 2, 2, 0, 6, 0, "choc" }, { "Stem", 2, 2, 2, 0, 8, 0, "vanilla" },
			{ "Hook", 4, 2, 2, 1, 10, 0, "choc" }, { "Hook", 2, 2, 2, 3, 8, 0, "vanilla" },
		},
		WaferFence = { -- a standing wafer biscuit, 10 long, 6 tall: two wafer sheets with our tile and a cream filling set in at the ends
			{ "Wafer", 10, 6, 1, 0, 0, -1, "cliff", { tile = "soft", faces = { "Front" } } },
			{ "Cream", 8, 4, 1, 0, 2, 0, "vanilla" },
			{ "Wafer", 10, 6, 1, 0, 0, 1, "cliff", { tile = "soft", faces = { "Back" } } },
		},
		SprinklePatch = { -- a puddle of icing with chunky sprinkles, 8 x 6 (details under a stud)
			{ "Icing", 6, 0.6, 6, 0, 0, 0, "icingWarm" }, { "Icing", 8, 0.4, 4, 0, 0, 0, "icingWarm" },
			{ "Sprinkle", 2, 0.6, 1, -1.5, 0.6, -1, "lemon" }, { "Sprinkle", 1, 0.6, 2, 1.5, 0.6, -1.5, "apricot" },
			{ "Sprinkle", 2, 0.6, 1, 1, 0.6, 1.5, "sky" }, { "Sprinkle", 1, 0.6, 2, -2, 0.6, 1.5, "choc" },
		},
		CookieStones = { -- three cookies to step on, 20 x 8 (1-stud details)
			{ "Cookie", 6, 1, 4, -7, 0, 1, "biscuit" }, { "Cookie", 4, 1, 6, -7, 0, 1, "biscuit" }, { "Chip", 1, 0.6, 1, -6, 1, 0, "choc" },
			{ "Cookie", 6, 1, 4, 0, 0, -1, "biscuit" }, { "Cookie", 4, 1, 6, 0, 0, -1, "biscuit" }, { "Chip", 1, 0.6, 1, 1, 1, -2, "choc" },
			{ "Cookie", 6, 1, 4, 7, 0, 0, "biscuit" }, { "Cookie", 4, 1, 6, 7, 0, 0, "biscuit" }, { "Chip", 1, 0.6, 1, 6, 1, 1, "choc" },
		},
		MacaroonStack = { -- three macaroons, 6 across, 18 tall; the filling's corners show between the crossed shells
			{ "Shell", 6, 2, 4, 0, 0, 0, "apricot" }, { "Shell", 4, 2, 6, 0, 0, 0, "apricot" }, { "Filling", 6, 2, 6, 0, 2, 0, "vanilla" },
			{ "Shell", 6, 2, 4, 0, 4, 0, "apricot" }, { "Shell", 4, 2, 6, 0, 4, 0, "apricot" },
			{ "Shell", 6, 2, 4, 0, 6, 0, "sky" }, { "Shell", 4, 2, 6, 0, 6, 0, "sky" }, { "Filling", 6, 2, 6, 0, 8, 0, "vanilla" },
			{ "Shell", 6, 2, 4, 0, 10, 0, "sky" }, { "Shell", 4, 2, 6, 0, 10, 0, "sky" },
			{ "Shell", 6, 2, 4, 0, 12, 0, "biscuit" }, { "Shell", 4, 2, 6, 0, 12, 0, "biscuit" }, { "Filling", 6, 2, 6, 0, 14, 0, "vanilla" },
			{ "Shell", 6, 2, 4, 0, 16, 0, "biscuit" }, { "Shell", 4, 2, 6, 0, 16, 0, "biscuit" },
		},
		MacaroonTower = { -- four macaroons, 8 across, 24 tall (the plateau's size)
			{ "Shell", 8, 2, 6, 0, 0, 0, "apricot" }, { "Shell", 6, 2, 8, 0, 0, 0, "apricot" }, { "Filling", 8, 2, 8, 0, 2, 0, "vanilla" },
			{ "Shell", 8, 2, 6, 0, 4, 0, "apricot" }, { "Shell", 6, 2, 8, 0, 4, 0, "apricot" },
			{ "Shell", 8, 2, 6, 0, 6, 0, "sky" }, { "Shell", 6, 2, 8, 0, 6, 0, "sky" }, { "Filling", 8, 2, 8, 0, 8, 0, "vanilla" },
			{ "Shell", 8, 2, 6, 0, 10, 0, "sky" }, { "Shell", 6, 2, 8, 0, 10, 0, "sky" },
			{ "Shell", 8, 2, 6, 0, 12, 0, "biscuit" }, { "Shell", 6, 2, 8, 0, 12, 0, "biscuit" }, { "Filling", 8, 2, 8, 0, 14, 0, "vanilla" },
			{ "Shell", 8, 2, 6, 0, 16, 0, "biscuit" }, { "Shell", 6, 2, 8, 0, 16, 0, "biscuit" },
			{ "Shell", 8, 2, 6, 0, 18, 0, "apricot" }, { "Shell", 6, 2, 8, 0, 18, 0, "apricot" }, { "Filling", 8, 2, 8, 0, 20, 0, "vanilla" },
			{ "Shell", 8, 2, 6, 0, 22, 0, "apricot" }, { "Shell", 6, 2, 8, 0, 22, 0, "apricot" },
		},
		RockCandy = { -- blue rock candy on a biscuit, the ore's look; only beside an animal spot (a reward hint), 9 tall
			{ "Base", 6, 2, 4, 0, 0, 0, "biscuit" },
			{ "Crystal", 2, 6, 2, 0, 2, 0, "pop", { rot = { 0, 45, 0 } } }, { "Crystal", 2, 4, 2, 2, 2, 0, "popLight", { rot = { 0, 45, 0 } } },
			{ "Crystal", 2, 2, 2, -2, 2, 0, "popLight", { rot = { 0, 45, 0 } } },
			{ "Glint", 1, 1, 1, 0, 8, 0, "oreNeon", { neon = true, rot = { 0, 45, 0 } } },
		},
		Cupcake = { -- 10 across, 14 tall: a ribbed caramel wrapper, a biscuit top, a stepped icing swirl, a lemon drop
			{ "Wrapper", 8, 4, 6, 0, 0, 0, "caramel" }, { "Wrapper", 6, 4, 8, 0, 0, 0, "caramel" },
			{ "Cake", 10, 2, 8, 0, 4, 0, "biscuit" }, { "Cake", 8, 2, 10, 0, 4, 0, "biscuit" },
			{ "Icing", 8, 2, 8, 0, 6, 0, "icingWarm" }, { "Icing", 6, 2, 6, 0, 8, 0, "icingWarm" }, { "Icing", 4, 2, 4, 0, 10, 0, "icingWarm" },
			{ "Drop", 2, 2, 2, 0, 12, 0, "lemon" },
		},
		CupcakeLarge = { -- 14 across, 20 tall (the plateau's size)
			{ "Wrapper", 12, 6, 8, 0, 0, 0, "caramel" }, { "Wrapper", 8, 6, 12, 0, 0, 0, "caramel" },
			{ "Cake", 14, 2, 10, 0, 6, 0, "biscuit" }, { "Cake", 10, 2, 14, 0, 6, 0, "biscuit" },
			{ "Icing", 12, 2, 12, 0, 8, 0, "icingWarm" }, { "Icing", 10, 2, 10, 0, 10, 0, "icingWarm" }, { "Icing", 8, 2, 8, 0, 12, 0, "icingWarm" },
			{ "Icing", 6, 2, 6, 0, 14, 0, "icingWarm" }, { "Icing", 4, 2, 4, 0, 16, 0, "icingWarm" }, { "Drop", 2, 2, 2, 0, 18, 0, "lemon" },
		},
		CocoaMug = { -- a vanilla mug of cocoa, 14 x 10, 11 tall; fall 3 overflows its front rim
			{ "Mug", 10, 8, 8, 0, 0, 0, "vanilla" }, { "Mug", 8, 8, 10, 0, 0, 0, "vanilla" },
			{ "Rim", 10, 2, 8, 0, 8, 0, "caramel" }, { "Rim", 8, 2, 10, 0, 8, 0, "caramel" }, { "Cocoa", 6, 1, 6, 0, 10, 0, "milkChoc" },
			{ "Handle", 4, 2, 2, 7, 2, 0, "vanilla" }, { "Handle", 4, 2, 2, 7, 6, 0, "vanilla" }, { "Handle", 2, 2, 2, 8, 4, 0, "vanilla" },
		},
		CocoaPot = { -- a pot of melted chocolate lying on its side, its mouth at the front (fall 2's source), 10 x 13, 12 tall
			{ "Pot", 10, 6, 12, 0, 2, 0, "vanilla" }, { "Pot", 6, 10, 12, 0, 0, 0, "vanilla" },
			{ "Cocoa", 6, 6, 1, 0, 2, -6.5, "milkChoc" }, { "Handle", 2, 2, 6, 0, 10, 0, "vanilla" },
			{ "Chock", 2, 2, 4, -4, 0, 2, "biscuit" }, { "Chock", 2, 2, 4, 4, 0, 2, "biscuit" },
		},
		CottonCloud = { -- cotton candy, 16 x 12, 12 tall
			{ "Floss", 16, 4, 10, 0, 0, 0, "floss" }, { "Floss", 12, 4, 12, 2, 4, 0, "floss" },
			{ "Floss", 8, 4, 8, -4, 4, 0, "flossLight" }, { "Floss", 8, 4, 8, 2, 8, 0, "flossLight" },
		},
		CottonCloudSmall = { -- 10 x 8, 8 tall
			{ "Floss", 10, 4, 8, 0, 0, 0, "floss" }, { "Floss", 6, 4, 6, 2, 4, 0, "flossLight" }, { "Floss", 4, 2, 4, -2, 4, 0, "floss" },
		},
		BalloonSweet = { -- a wrapped sweet on a balloon, 22 tall; floating() recolours the parts named Balloon and Knot
			{ "Twist", 2, 2, 2, -3, 0, 0, "vanilla" }, { "Sweet", 4, 2, 4, 0, 0, 0, "caramel" }, { "Twist", 2, 2, 2, 3, 0, 0, "vanilla" },
			{ "String", 0.4, 10, 0.4, 0, 2, 0, "choc" }, { "Knot", 2, 2, 2, 0, 12, 0, "sky" },
			{ "Balloon", 6, 8, 4, 0, 14, 0, "sky" }, { "Balloon", 4, 8, 6, 0, 14, 0, "sky" }, { "Balloon", 6, 4, 6, 0, 16, 0, "sky" },
		},
	},
	-- The cake wall (the wafer cliff on ring 96): three filling layers one stud proud of the wafer and an icing band one
	-- stud proud of the plateau's lip, with drips under each.
	layers = { -- { bottom above the band's bottom, height, colour, face = the ring of its front (default 96 - layerProud) }
		{ 20, 4, "choc" }, { 36, 4, "caramel" }, { 52, 4, "choc" },
		{ 68, 4, "icingWarm", face = 94 }, -- over the cap's lip (ring 95): the middle floor's eye line is non-hero icing
	},
	layerProud = 1,
	drips = { -- { hangs from (above the band's bottom), colour, drips per side, on every nth side, depth, lengths in turn }
		{ from = 68, color = "icingWarm", perSide = 5, every = 1, depth = 2, lengths = { 4, 8, 2, 6 } }, -- flush with the icing band
		{ from = 52, color = "choc", perSide = 3, every = 2, depth = 1, lengths = { 2, 6, 4 } },
		{ from = 36, color = "caramel", perSide = 3, every = 3, depth = 1, lengths = { 4, 2, 6 } },
		{ from = 20, color = "choc", perSide = 3, every = 2, depth = 1, lengths = { 2, 4, 6 } },
	},
	drip = { width = 2, wide = 4, wideEvery = 4, tip = 2, jitter = 1 }, -- every fourth drip is 4 wide with a 2 x 2 tip; jitter in whole studs
	dripClear = { fall = 8, alcove = 9, lead = { 190, 230 } }, -- no drips this many studs either side of a fall's or an alcove's middle, nor behind the lead
	-- The lead landmark: the Layer Cake Tower, five iced tiers on a chocolate board in front of the cake wall, three striped
	-- candles with Neon flames 2 to 10 studs under the ceiling (the first sight). Oblong along the ring (the lower terrace is
	-- 32 deep). T5's top hides under the top floor's sightline and T3's under the middle floor's, so no tier shows as a bar.
	lead = {
		angle = 210, ring = 80, terrace = 1, -- 210 is the middle of a side: the cake wall behind it is flat for 12.6 studs either side
		board = { width = 66, front = 65, back = 89, height = 2 },
		tiers = { -- { width along the ring, front ring, back ring, body height, body colour, icing colour }
			{ 64, 66, 88, 16, "icing", "pop" },
			{ 54, 68, 88, 14, "pop", "icing" },
			{ 44, 70, 88, 12, "icing", "pop" },
			{ 34, 72, 88, 16, "pop", "icing" },
			{ 24, 74, 88, 16, "icing", "pop" }, -- all backed at ring 88: 1.49 studs or more off every face behind them
		},
		icing = 2, -- each tier's icing slab, this thick ...
		icingOver = 1, -- ... this much wider than the body at both sides and the front (the drips hang under that overhang, as deep as it) ...
		icingShort = 1, -- ... and this much short of the body's back
		drips = { 6, 2, 8, 4 }, -- drip lengths down a tier's front, in turn
		dripEvery = 4, dripWidth = 2, sideDrips = 2,
		dripCut = 2, dripCutDotted = 6, -- a drip is at most the body's height minus this (more on the dotted white tiers)
		dot = Vector3.new(2, 2, 0.5), dotEvery = 8, dotAt = 2, -- candy-blue dots on the white tiers, their bottom this far above the tier's foot
		candles = { { -8, 14 }, { 0, 18 }, { 8, 14 } }, -- { studs along, height }; 6 x 6, in 2-stud bands from the bottom: icing, pop, ...
		candle = 6, candleBand = 2, candleRing = 79,
		flame = { Vector3.new(4, 4, 4), Vector3.new(2, 2, 2) }, -- a stepped flame on every candle, both parts Neon flameNeon
		light = { range = 40, brightness = 1, color = Color3.fromRGB(255, 196, 120) }, -- inside the middle flame
		sparkle = { rate = 3, lifetime = { 1.5, 3 }, speed = { 0.3, 0.8 }, size = { 1.6, 0.6 }, sizeJitter = 0.3, transparency = { 0, 0.3 }, fade = 0.2, spread = 70, accel = Vector3.new(0, 0.3, 0), spin = 90, emission = 1 },
	},
	-- The three smaller landmarks stand on the plateau; their tops (band 116) show in the top floor's first sight.
	dispenser = { -- the Sweet Dispenser: a caramel cabinet, an open cage piled with blue and cream candy, a stepped dome, a knob (no glass)
		angle = 98, ring = 118,
		foot = Vector3.new(4, 2, 4), footAt = Vector2.new(8, 6), -- four feet, this far along and across from the middle
		cabinet = Vector3.new(20, 12, 16), panel = Vector3.new(14, 8, 1), dial = Vector3.new(6, 6, 1), dialKnob = Vector3.new(2, 2, 2),
		chute = Vector3.new(8, 2, 4), -- the tray the sweets drop into, sticking out towards the pit
		chuteAt = 2, panelAt = 4, -- the chute's and the panel's bottoms above the cabinet's bottom (the panel's top meets the cabinet's top); the dial sits in the panel's middle
		cageRing = Vector3.new(22, 2, 18), post = 2, cageHeight = 16, -- a base, four corner posts, a top
		candy = 4, -- the pile: { studs along, bottom above the cage floor, studs towards the pit, colour }
		pile = {
			{ -6, 0, 4, "pop" }, { -2, 0, 4, "vanilla" }, { 2, 0, 4, "pop" }, { 6, 0, 4, "vanilla" },
			{ -6, 0, -2, "vanilla" }, { 0, 0, -2, "pop" }, { 6, 0, -2, "lemon" },
			{ -4, 4, 2, "pop" }, { 0, 4, 2, "vanilla" }, { 4, 4, 2, "pop" },
			{ -2, 8, 0, "vanilla" }, { 2, 8, 0, "pop" }, { 0, 12, 0, "pop" },
		},
		dome = { Vector3.new(18, 2, 14), Vector3.new(12, 2, 10), Vector3.new(6, 2, 6) },
		top = Vector3.new(4, 4, 4),
		colors = { foot = "choc", cabinet = "caramel", panel = "vanilla", dial = "pop", knob = "choc", chute = "choc", cage = "choc", post = "vanilla", dome = "icingWarm", top = "pop" },
		light = { range = 30, brightness = 0.6, color = Color3.fromRGB(225, 235, 255), at = 22, out = 2 }, -- inside the pile
		sweets = { rate = 0.7, lifetime = { 0.7, 1 }, speed = { 4, 7 }, size = { 1.2, 1.2 }, sizeJitter = 0.25, transparency = { 0, 0 }, fade = 0.02, spread = 25, accel = Vector3.new(0, -40, 0), spin = 200 },
	},
	lollies = { -- the Checker Lollies: three giant lollipops, heads of 4-stud cubes in a blue and vanilla checker, corners left out
		angle = 280,
		pops = { -- { studs along, ring, stick height, cells across, turn }
			{ 0, 116, 24, 5, 0 }, { -16, 108, 20, 4, -12 }, { 20, 126, 16, 4, 10 },
		},
		cell = 4, stick = 4, stripe = 4, base = Vector3.new(8, 2, 8), sink = 2, -- the head starts this far below the stick's top
		checker = { "pop", "vanilla" }, stickColors = { "vanilla", "pop" },
		light = { range = 30, brightness = 0.6, color = Color3.fromRGB(230, 238, 255) }, -- inside the tall head
	},
	fountain = { -- the Chocolate Fountain: a bowl at the plateau's lip, a column, two trays; chocolate runs tray to tray and over the cake wall (fall 1)
		angle = 330, ring = 110, -- the middle of a side; the bowl's front wall stands at ring 96
		bowl = Vector3.new(28, 4, 28), wall = 2, spout = 8, surface = 1, -- four walls 2 thick; the front one is open for `spout` studs
		column = Vector3.new(6, 32, 6), band = Vector3.new(8, 2, 8), -- a vanilla column with a caramel band under each tray
		trays = { { 20, 18, 2 }, { 14, 32, 2 } }, -- { side, underside above the plateau, thickness }
		trayInset = 2, -- each tray's chocolate top is this much smaller each side, flush with the tray's top ...
		trayLift = 0.04, -- ... and stands this much proud of it, so the two tops do not flicker (as fall.deepLift)
		finial = { Vector3.new(8, 4, 8), Vector3.new(4, 4, 4), Vector3.new(4, 2, 4) }, -- vanilla, vanilla, candy blue
		curtain = 1, -- chocolate sheets from each tray's front edge to the one below, on the side that faces the pit ...
		curtainWidths = { 14, 10 }, -- ... this wide, per tray (bottom first): rings 99-100 under the middle tray, 102-103 under the top
		light = { range = 30, brightness = 0.6, color = Color3.fromRGB(255, 214, 160), at = 20 }, -- inside the column
		drops = { rate = 4, lifetime = { 0.9, 0.9 }, speed = { 10, 16 }, size = { 0.7, 0.4 }, sizeJitter = 0.3, transparency = { 0, 0.3 }, fade = 0.05, spread = 4, spin = 30 }, -- from an unseen plate in front of the top curtain's head
	},
	-- Flow features: four candy canes on the lower terrace, their crooks hooked over the ceiling, one in each gap between
	-- the places (never 90 degrees apart); each crook bends along the ring toward its nearest hero.
	pillars = { { angle = 46, ring = 86, curl = 1 }, { angle = 128, ring = 86, curl = -1 }, { angle = 256, ring = 86, curl = 1 }, { angle = 306, ring = 86, curl = 1 } },
	pillar = {
		stem = 4, stripe = 4, top = 104, -- a 4 x 4 stem in 4-stud stripes, vanilla and chocolate, from the terrace up to `top`
		foot = Vector3.new(10, 2, 6), -- a cookie of two crossed slabs at its foot
		crook = { -- 4-deep blocks: { studs along (times curl), bottom above the band's bottom, width along, height }; the fourth touches the ceiling
			{ 0, 104, 4, 4 }, { 2, 108, 4, 4 }, { 4, 112, 4, 4 }, { 8, 116, 8, 4 }, { 12, 112, 4, 4 }, { 12, 108, 4, 4 }, { 12, 104, 4, 4 },
		},
	},
	-- Three chocolate falls down the cake wall into basins on the lower terrace (the first is the Chocolate Fountain's): a
	-- milk-chocolate roll at the plateau's lip, a dark sheet with milk-chocolate edges and dashes, foam with a blob, a basin.
	falls = { -- both at the middle of a side; the source's middle is `ring` on the plateau, turned to face the pit
		{ angle = 60, source = "CocoaMug", ring = 101, overflow = Vector3.new(4, 8, 0.5), overflowColor = "choc" }, -- a strip down the mug's front
		{ angle = 165, source = "CocoaPot", ring = 103, overflow = Vector3.new(4, 2, 2), overflowColor = "milkChoc" }, -- a spill from the pot's mouth
	},
	fall = {
		width = 10, edge = 2, sheet = 1.2, edgeProud = 0.2, -- the sheet stands in front of the layers' faces (ring 95)
		lip = Vector3.new(12, 4, 4), -- the roll over the plateau's lip (the source lip), rings 92-96
		highlights = { { 60, -1 }, { 46, 1 }, { 32, -1 }, { 18, 1 } }, highlight = Vector3.new(2, 4, 0.4), -- { bottom above the band's bottom, studs along }
		foot = Vector3.new(14, 4, 4), footBlob = Vector3.new(4, 4, 4), -- the foam stands 2 over the basin's rim; the blob sits on it
		basin = Vector3.new(22, 2, 14), basinWall = 2, basinRing = 88, surface = 1, deep = Vector3.new(10, 0.6, 6), deepLift = 0.04,
		dropPlate = 0.4, dropInset = 1, -- the unseen plate that drops the chocolate is this thick, and this much narrower than the sheet
		drops = { rate = 6, lifetime = { 3, 3 }, speed = { 10, 19 }, size = { 0.8, 0.5 }, sizeJitter = 0.3, transparency = { 0, 0.3 }, fade = 0.05, spread = 4, spin = 30 },
		splash = { rate = 5, lifetime = { 0.6, 1.1 }, speed = { 8, 12 }, size = { 0.7, 0.3 }, sizeJitter = 0.3, transparency = { 0, 0.2 }, fade = 0.1, spread = 55, accel = Vector3.new(0, -30, 0), spin = 180 },
	},
	-- Biscuit doors at the cake wall's foot and two rows of alcoves above them; each ledge holds an animal spot. Every one
	-- sits on its side's flat face (wallDetail asserts it).
	alcoves = { -- { angle, height of the ledge's top above the lower terrace, door = true for the biscuit doors }
		{ 30, 2, door = true }, { 135, 2, door = true }, { 285, 2, door = true }, -- doors: the ledge on the terrace, the arch touching the choc layer
		{ 72, 18 }, { 150, 18 }, { 285, 18 }, -- the middle row: ledges on the choc layer at 20-24
		{ 105, 50 }, { 316, 50 }, -- the high row, just under the middle floor's eye: ledges on the choc layer at 52-56
	},
	alcove = { recess = Vector3.new(8, 8, 0.6), ledge = Vector3.new(10, 2, 3), arch = Vector3.new(12, 2, 2), jamb = Vector3.new(2, 8, 2),
		knob = Vector3.new(2, 2, 1), knobAt = Vector2.new(2, 4), panel = Vector3.new(4, 4, 0.4),
		spot = Vector3.new(3, 0.3, 3), archColor = "biscuit", spotColor = "pop" },
	-- The ceiling: sponge with our tile and five pours of icing in three clusters, their drips hanging into the top floor's
	-- first sight (6 to 14 studs down); none within 20 studs of the lead's candles, none over the landing.
	pours = { -- drips: { studs along, studs towards the pit, width, length below the ceiling }
		{ angle = 24, ring = 78, size = "big", drips = { { -7, 3, 2, 8 }, { -4, 6, 4, 12 }, { 1, 5, 2, 6 }, { 6, 2, 4, 14 }, { 9, -3, 2, 10 } } },
		{ angle = 138, ring = 78, size = "small", drips = { { -3, 1, 2, 6 }, { 2, 2, 4, 10 } } },
		{ angle = 152, ring = 80, size = "big", drips = { { -6, 4, 4, 12 }, { 1, 5, 2, 8 }, { 6, 2, 4, 14 } } },
		{ angle = 234, ring = 78, size = "small", drips = { { 3, 1, 2, 6 }, { -2, 2, 4, 10 }, { 1, -3, 2, 8 } } },
		{ angle = 248, ring = 78, size = "big", drips = { { 7, 3, 2, 8 }, { 4, 6, 4, 12 }, { -1, 5, 2, 6 }, { -6, 2, 4, 14 }, { -9, -3, 2, 10 } } },
	},
	pour = {
		big = { blob = { Vector3.new(20, 2, 14), Vector3.new(14, 2, 20) }, lump = Vector3.new(10, 2, 10) },
		small = { blob = { Vector3.new(12, 2, 8), Vector3.new(8, 2, 12) }, lump = Vector3.new(6, 2, 6) },
		tip = Vector3.new(2, 2, 2), -- a 4-wide drip ends in this tip
	},
	sprinkles = { below = 5, plate = Vector3.new(16, 1, 12), under = "big", -- an unseen plate under each big pour, two emitters each
		rate = 3, lifetime = { 9, 13 }, speed = { 1.5, 3.5 }, size = { 0.7, 0.4 }, sizeJitter = 0.35, transparency = { 0, 0.2 }, fade = 0.08, spread = 30,
		accel = Vector3.new(0.4, -0.7, 0.2), spin = 120, pairs = { { "lemon", "apricot" }, { "sky", "icingWarm" } } },
	-- Floating: cotton candy within 20 studs of the ceiling (one cluster over the Dispenser Yard) and wrapped sweets on
	-- balloons over the NE gap.
	clouds = { -- { angle, ring, bottom above the band's bottom, yaw, kit model }
		{ 64, 84, 104, 20, "CottonCloud" }, { 74, 92, 108, 200, "CottonCloudSmall" }, { 58, 98, 100, 110, "CottonCloudSmall" },
	},
	balloons = { -- { angle, ring, bottom above the band's bottom, yaw, balloon colour }
		{ 26, 78, 70, 0, "sky" }, { 34, 84, 76, 40, "apricot" }, { 20, 86, 66, 300, "sky" },
	},
	-- Props on the terraces, as story groups: { kit model, studs along the ring, studs outward, yaw, scale }. Yaw 180 faces
	-- the pit. Every scale is 1 (a scaled 2-stud part leaves the grid); the large sizes are their own kit models.
	groups = {
		GumdropGarden = { { "GumdropLarge", -11, 5, 0, 1 }, { "GumdropApricot", 8, 6, 0, 1 }, { "GumdropTrio", 1, -7, 0, 1 }, { "LollipopTree", -1, 11, 180, 1 }, { "SprinklePatch", -12, -6, 90, 1 } },
		LipFence = { { "WaferFence", -10, 0, 180, 1 }, { "WaferFence", 6, 0, 180, 1 }, { "CandyCanePost", -2, 0, 180, 1 } },
		CupcakeCorner = { { "Cupcake", -8, 1, 0, 1 }, { "Gumdrop", 6, -3, 0, 1 }, { "MacaroonStack", 2, 7, 0, 1 }, { "SprinklePatch", -6, -9, 0, 1 }, { "CandyCanePost", 10, -8, 180, 1 } },
		DoorStep = { { "RockCandy", -6, 2, 0, 1 }, { "CookieStones", 2, -4, 0, 1 }, { "Gumdrop", 6, 4, 180, 1 } },
		PlateauDecor = { { "CupcakeLarge", -10, 0, 0, 1 }, { "MacaroonTower", 4, -3, 0, 1 }, { "LollipopTreeLarge", 5, 9, 180, 1 } },
	},
	-- Where the groups go: { group, angle, ring, terrace }. One lower-terrace group per place, empty ground between them;
	-- nothing under the landing (within 12.5 degrees of north on the lower terrace).
	placements = {
		{ "GumdropGarden", 86, 80, 1 }, { "PlateauDecor", 76, 108, 2 }, -- Dispenser Yard
		{ "LipFence", 174, 69, 1 }, { "CupcakeCorner", 247, 79, 1 }, { "PlateauDecor", 186, 108, 2 }, -- Cake Court
		{ "DoorStep", 285, 82, 1 }, { "PlateauDecor", 298, 108, 2 }, -- Lolly Lawn
	},
	animalSpots = { 30, 146, 260, 310 }, -- four more animal spots on the lower terrace, in the gaps between the places ...
	animalSpotOut = 72, -- ... this far from the pit's axis
	-- Silhouettes on the backdrop, one stud in front, in back5: they top out under the back5 band, in front of back3 and back4.
	far = {
		items = { { 18, 16, "stack" }, { 33, 20, "cake" }, { 136, 14, "stack" }, { 152, 22, "cake" }, { 168, 12, "stack" }, { 225, 18, "stack" }, { 243, 20, "cake" } }, -- { angle, base width, kind }
		stack = { { 12, 0 }, { 10, 4 }, { 8, 8 } }, -- steps: { height, width less than the base }
		cake = { { 16, 0 }, { 12, 8 } },
		thickness = 1, gap = 0.1, color = "back5",
	},
	texture = { square = "rbxasset://textures/particles/SquareParticle.png", smoke = "rbxasset://textures/particles/smoke_main.dds", sparkle = "rbxasset://textures/particles/sparkles_main.dds" },
}
