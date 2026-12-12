-- How a size tier and a mutation look on a stud animal. Numbers only; Variants.luau and Addons.luau read them.
-- The game's odds and income multipliers live in GameConfig.Mutations / GameConfig.Sizes; the ids here match those
-- ids, and each tier's scale mirrors GameConfig.Sizes[*].scale (for places that have no GameConfig, like the preview).
-- Status: run in Studio (Edit) in art/animals_stud/studio/StudAnimals_Preview.rbxl; recolours 2026-12-01, retuned from
-- close-ups 2026-12-02; proportions, added parts and auras 2026-12-02. Not wired into the game.
return {
	-- TRUE SIZE (Max, 2026-12-02: "make the animals real life size. So a t rex should be its true size")
	-- Every animal's Data module carries its real size (Real = { metres, measure }), written by pack_roblox.py from
	-- art/animals_stud/real_sizes.csv. At the Normal tier the animal is built so that this one dimension (its length
	-- nose to tail, its height, or its wingspan) is that many metres; the size tiers below multiply on top.
	--   studsPerMetre  Roblox's own figure is 1 stud = 0.28 m, so a 5-stud avatar is 1.4 m tall
	--   minStuds       no animal's longest side is shown smaller than this, so the small animals can still be seen.
	--                  An animal far bigger than this is exactly true to life; one near it is eased up to it:
	--                  shown = (true ^ blend + minStuds ^ blend) ^ (1 / blend), in studs, for its longest side. With
	--                  3 studs and blend 3 a 2 m animal is 2% bigger than life, a fox 13%, and a hamster, a beetle
	--                  and a bee are all 3 studs. (The longest side, not the side the real size is given for: a
	--                  rabbit's known size is its length, but with its ears up the model is taller than long.)
	--                  Why 3: one pixel on a phone covers distance / 520 studs (LihFolk vault), so a 3-stud animal
	--                  is 78 pixels long from 20 studs away and its face about 30.
	--                  minStuds = 0 makes everything literally true size (a hamster is half a stud).
	--   blend          how sharp that corner is (bigger = sharper: small animals closer to minStuds, mid ones truer)
	--   trueWithin     an animal shown no more than this share bigger than life counts as "true size" on a label
	--                  The minimum is for the Normal tier: a Tiny animal is 0.6 of it and its wings shrink a little (about 1.6 studs at the least), so
	--                  the tiers of a small animal still differ in size.
	--   maxStuds       optional: no animal's longest side grows past this, whatever its size tier. nil = no limit,
	--                  the setting since Max's answer on 2026-12-02: "its okay if they dont fit the plot". A limit
	--                  never makes an animal smaller than its true size, so it only holds back the tiers above Normal
	--                  on the giants: shown = x * (1 + (x / maxStuds) ^ maxBlend) ^ (-1 / maxBlend), x = true size
	--                  times the tier's scale. With 64 (a plot's width) a Huge T-Rex would be 60 studs instead of
	--                  90 (Huge also lengthens its tail). Without a limit a Huge Core Dragon is 134 studs long, more
	--                  than the dig pit is wide (128).
	--   maxBlend       how sharp that limit is (bigger = the tiers keep their full scale for longer, then stop harder)
	-- A blind review on 2026-12-02 replaced the first rule (a curve from 1.5 m down, 2.2 studs at least): it made a
	-- rabbit two thirds of the player's height and a fox a quarter longer than life.
	TrueSize = {
		enabled = true,
		studsPerMetre = 1 / 0.28,
		minStuds = 3,
		blend = 3,
		trueWithin = 0.05,
		maxStuds = nil,
		maxBlend = 4,
		-- parts whose two shorter sides are both under this many studs lose their studs: a face that small can only
		-- show a slice of one stud, which reads as noise on a small animal (0 = keep studs everywhere)
		smoothBelow = 0,
	},

	-- KIT PLACEMENT (shared by every mutation kit and tier piece)
	--   baseTop  a fallback: a wide part whose top lies below this share of the animal's height is not taken as the
	--            animal's back. What an animal stands on (the Thunderbird's cloud, the Sea Serpent's water, the Dawn
	--            Dragon's clouds, the Burrow Wyrm's mounds) is declared in its Data module (Ground, written by
	--            pack_roblox.py); those parts get the role "ground", so no mutation or kit touches them. On the 99 animals checked on 2026-12-02 a real trunk's top is at 0.25 of
	--            the height or higher.
	--   glintMax a glint (the small glowing cubes of Golden and Diamond) grows with the animal up to this many studs
	--            and no further, so it stays a sparkle on a 30-stud animal
	Kit = {
		baseTop = 0.15,
		glintMax = 0.45,
	},

	-- SIZE TIERS
	--   scale     how much bigger the whole animal is built, on top of its true size
	--   head      the head (with its ears, jaw, horns) this much bigger or smaller around the neck: a baby's big head
	--             for Tiny, a slightly smaller one for the big tiers so the body reads as more powerful
	--   features  how strongly the Features below grow (negative = they shrink)
	--   pieces    the tier's own stud pieces in the animal's colours: tufts = how many fur tufts along the back
	--             (height, width in units), ruff = how many round the back of the head in the animal's lightest
	--             colour (animals with a head; ruffLength in units)
	--   aura      rings of glowing segments on the ground round the feet: color, rings, segments, width (units),
	--             speed (turns a second), motes (cubes hovering over each ring), pillar (a column of light this many
	--             times the animal's height, at most pillarMax studs tall and pillarWidth times its height wide) and
	--             pillarFade (its transparency). Only the rarest tiers have one.
	-- Massive, Colossal and Titan: Max's brief of 2026-12-02 named them; built then as look proposals (x3, x4.5, x7);
	-- made real 2026-12-07 (Max, through the master chat: "Go with your picks", Q3 (a)). Scales are the game's
	-- (GameConfig.Sizes, D3: 2.4 / 2.8 / 3.3, about 1 in 200 / 2,000 / 20,000): at true size the old x7 made a Titan
	-- Core Dragon about 450 studs. Each goes one step past Huge in proportions and pieces (rule A2: a tier changes the
	-- animal, not only its scale) and wears its own aura in the colour the GUI already gives its tag (Theme.SizeColor:
	-- Massive orange, Colossal red, Titan violet), so the animal and its card agree.
	Sizes = {
		Tiny = { scale = 0.6, head = 1.2, features = -0.5 },
		Normal = { scale = 1 },
		Big = { scale = 1.4, head = 0.97, features = 0.5, pieces = { tufts = 3, height = 1.2 } },
		Huge = { scale = 2, head = 0.95, features = 1, pieces = { tufts = 5, height = 1.4, ruff = 7, ruffLength = 1.7 },
			aura = { color = { 255, 190, 50 }, rings = 1, segments = 10, width = 0.8, speed = 0.12 } },
		Massive = { scale = 2.4, head = 0.94, features = 1.3, pieces = { tufts = 6, height = 1.5, ruff = 8, ruffLength = 1.9 },
			-- Neon renders brighter and yellower than its Color: the GUI's orange (255, 150, 60) came out as yellow as
			-- Huge's gold ring, so the ring is set deeper to read orange in the game
			aura = { color = { 255, 105, 25 }, rings = 1, segments = 12, width = 0.8, speed = 0.12, motes = 4 } },
		Colossal = { scale = 2.8, head = 0.93, features = 1.6, pieces = { tufts = 7, height = 1.7, ruff = 9, ruffLength = 2.1 },
			aura = { color = { 240, 84, 84 }, color2 = { 255, 170, 150 }, rings = 2, segments = 12, width = 0.8, speed = 0.1, motes = 6 } },
		Titan = { scale = 3.3, head = 0.92, features = 2, pieces = { tufts = 7, height = 1.9, ruff = 10, ruffLength = 2.3 },
			-- the GUI's violet (178, 112, 255) came out pink-white in Neon and (120, 45, 255) magenta; a bluer violet reads
			-- as the tag's purple (Studio captures, 2026-12-07)
			aura = { color = { 85, 35, 255 }, color2 = { 235, 215, 255 }, rings = 3, segments = 14, width = 0.8, speed = 0.08, motes = 8,
				pillar = 6, pillarMax = 100, pillarWidth = 0.4, pillarFade = 0.9 } },
	},

	-- What grows faster than the rest of the animal as it gets bigger: a share per bone group, for every animal and
	-- by the way it moves (GameConfig / the animal's Move). With features = 1 a tail is 1.12 times bigger again,
	-- a bird's wing 1.3 times. A group is every bone of that name (leg = leg.L, leg1.R; tail = tail1..9).
	Features = {
		all = { tail = 0.12, ear = 0.08, claw = 0.15, wing = 0.15 },
		trot = { leg = 0.06, hind = 0.06 },
		hop = { ear = 0.14, hind = 0.1 },
		waddle = { arm = 0.1 },
		stride = { jaw = 0.08, tail = 0.06, hind = 0.08 },
		crawl = { tail = 0.06 },
		slither = { seg = 0.06 },
		swim = { fin = 0.2, tail = 0.1 },
		float = { tent = 0.15 },
		flap = { wing = 0.15 },
		scuttle = { claw = 0.12, leg = 0.08 },
	},

	-- MUTATIONS. Each is a recolour of the body plus its own added stud parts. kind:
	--   "dip"      mud up to a height: parts below `upTo` (share of the animal's height) take the colour, fading over `soft`
	--   "ramp"     a statue in one material: every body colour becomes a point on from..to by its own lightness, so the
	--              light tops and dark undersides survive; `keep` leaves that share of the animal's own colour
	--   "neon"     parts turn to Neon in `color`, mixed `mix` into the animal's own colour and kept at least `minSaturation`.
	--              With `accents` only the feet (lowest share) and the tips glow: the top ends of ears and antennae and
	--              the far ends of tails, fins and tentacles, no bigger than maxShare of the biggest body part (so a
	--              mimic's lid stays). The body keeps its studs, `dim` darker; without `accents` the whole body glows
	--              (Neon has no studs)
	--   "rainbow"  hue = start + bands x (nose to tail) + rise x (feet to top), in turns of the colour wheel;
	--              Variants.update moves it
	-- Face marks (eyes, nose, mouth, blush, claws, teeth) are never touched, so the animal keeps its face, unless the
	-- recipe names one in `details` (Frozen and Diamond turn the claws, key CL, to crystal).
	-- glow = the colour its own Neon parts take. cap = the top share of the animal that gets a second colour (snow).
	-- feet = { color, share } (ramp only): the parts in the lowest share of the animal's height turn to Neon in that colour.
	-- glints = small Neon cubes on the corners of its biggest parts. facet = every other part is this much nearer
	-- white, for a cut-gem look.
	-- addons = the stud parts it adds (see Addons.luau; lengths in units, one unit is about a tenth of the animal):
	--   crystals (on head | back): count, length, width, spread (degrees), from..to colours, material, reflectance,
	--                              tip (the material of the top step)
	--   cap (on head | back): a slab with a smaller lump on it; thickness, grow, fringe = { front, side } teeth hanging
	--                         over the edges; material, transparency, reflectance (Toxic's slime is glossy)
	--   icicles (on back): count, length, width, hanging from the lower edges of the trunk
	--   clumps: count, size; follow = take the recipe's colours
	--   crown: color, material, gem, gem2     stripes: count, color (glowing strips along the back)
	--   plates: count, color, material        orbit: count, size, reach, speed (turns a second), height, tilt
	--   crest: count, height, width (a mane of blocks over the head and down the back; rainbow unless `colors`)
	--   bands: count, color, thickness, width, down (glowing bands over the back and down the flanks)
	--   halo: color, segments, thickness, reach, lift, speed (a glowing ring above the head and ears)
	--   boots: color, dark, thickness, height (caked mud round every body part that stands on the ground)
	--   crystals with side = true: a cluster on each shoulder leaning outward
	--   light: color, range (times the animal's size), brightness
	--   cracks: count, sides, head, headSides, color, width, thickness, length, steps, zig (glowing zig-zags on the back, flanks and
	--           the head top and its sides behind the eyes; never over a face mark)
	--   pool: reach, reachZ, rim, color, material, transparency (a puddle on the ground under the body, wider than it;
	--         none under a hovering animal)
	--   bubbles: count, headCount, rising, size, color, fleck, transparency (blisters on the back and head, a rising column)
	--   eclipse: size, rise, color, color2, disc, segments, thickness, speed (a dark disc behind the head with a turning
	--            bright rim)
	--   bolts: count, height, width, lean, color (glowing lightning zig-zags standing up out of the back)
	--   comet: size, rise, length, count, color, tail (a glowing shooting star over the back, its tail streaming back)
	-- What the close-ups of 2026-12-02 showed (keep these in mind when tuning):
	--   * only Plastic shows studs, so the body is never given another material; shine belongs to the added parts.
	--   * reflectance stays low: a high value mirrors the pale sky and washes the colour out (Golden at 0.32 came out beige).
	--   * keep stays 0 on a blue ramp: mixing an orange animal into ice blue gives grey (Frozen at keep 0.36 read as stone).
	--   * Frozen and Diamond are both blue, so they differ in strength: Frozen (the commoner one) is pale frost with
	--     snow on top, Diamond (the rarer one) is a vivid cyan gem with white facets and glints.
	--   * a Rainbow that runs nose to tail shows one colour from the front; top to bottom reads from every side.
	--   * Neon is hot pink because no other mutation uses it (a mint Neon rendered cyan, like Diamond).
	--   * After a blind review (2026-12-02): Neon (x4) looked less valuable than Golden (x3), Muddy was mostly brown, and
	--     Frozen and Diamond were alike on blue animals. So Neon has bands and a halo, Muddy boots and drips, Frozen is
	--     whiter, Diamond has shoulder crystals, and the size tiers add their own tufts and ruff.
	-- minChange + alts: a recipe that would hardly change an animal (ice on the white Yeti, gold on the Golden Hamster,
	-- mud on a brown or a black animal) is swapped for the alternate that changes it most. Variants measures the change
	-- as the mean colour distance over the body parts (0 = none, about 0.2 to 0.4 on most animals).
	Mutations = {
		None = {},
		Muddy = { kind = "dip", color = { 128, 92, 54 }, dark = { 92, 62, 36 }, upTo = 0.4, soft = 0.2, strength = 0.9,
			minChange = 0.15, alts = { { color = { 70, 48, 32 }, dark = { 42, 28, 20 } }, { color = { 190, 164, 124 }, dark = { 150, 124, 92 } } },
			addons = {
				{ kind = "clumps", count = 5, size = 1, follow = true, color = { 128, 92, 54 }, dark = { 92, 62, 36 } },
				{ kind = "boots", follow = true, color = { 128, 92, 54 }, dark = { 92, 62, 36 }, thickness = 0.16, height = 0.15 },
				{ kind = "icicles", on = "back", count = 4, length = 1.3, width = 0.4, from = { 110, 78, 46 }, to = { 84, 56, 34 } },
			} },
		Frozen = { kind = "ramp", from = { 150, 198, 242 }, to = { 238, 248, 255 }, keep = 0, reflectance = 0.1,
			glow = { 214, 244, 255 }, cap = { color = { 255, 255, 255 }, top = 0.2, strength = 0.95 },
			minChange = 0.2, alts = { { from = { 30, 90, 205 }, to = { 125, 192, 255 } } },
			details = { CL = { color = { 110, 230, 255 }, material = "Neon" } },
			addons = {
				{ kind = "cap", on = "head", color = { 255, 255, 255 }, thickness = 0.5, fringe = { front = 4, side = 3 } },
				{ kind = "cap", on = "back", color = { 255, 255, 255 }, thickness = 0.42 },
				{ kind = "crystals", on = "head", count = 3, length = 3.2, width = 1.5, spread = 24, from = { 40, 196, 255 }, to = { 190, 244, 255 }, reflectance = 0.12 },
			} },
		Golden = { kind = "ramp", from = { 178, 96, 0 }, to = { 250, 194, 36 }, keep = 0, reflectance = 0.08, glow = { 255, 246, 196 },
			glints = 6, glintSize = 0.3, minChange = 0.18, alts = { { from = { 140, 70, 0 }, to = { 255, 186, 20 } } },
			addons = {
				{ kind = "crown", color = { 255, 230, 120 }, material = "Metal", reflectance = 0.12, gem = { 255, 40, 80 }, gem2 = { 60, 160, 255 } },
				{ kind = "light", color = { 255, 214, 120 }, range = 1.4, brightness = 0.8 },
			} },
		Neon = { kind = "neon", color = { 255, 40, 200 }, mix = 0.9, minSaturation = 0.8,
			accents = { feet = 0.14, top = 0.14, tail = 0.14, dim = 0.12, maxShare = 0.25 },
			addons = {
				{ kind = "bands", count = 3, color = { 255, 60, 210 }, thickness = 0.38, width = 1.1, down = 0.8 },
				{ kind = "halo", color = { 255, 90, 220 }, segments = 10, thickness = 0.3, speed = 0.12 },
				{ kind = "light", color = { 255, 60, 210 }, range = 1.5, brightness = 1.2 },
			} },
		Diamond = { kind = "ramp", from = { 0, 150, 200 }, to = { 70, 240, 255 }, keep = 0, reflectance = 0.12, facet = 0.4,
			glow = { 255, 255, 255 }, glints = 10, glintSize = 0.5, minChange = 0.18, alts = { { from = { 0, 84, 170 }, to = { 60, 190, 255 } } },
			details = { CL = { color = { 255, 255, 255 }, material = "Neon" } },
			addons = {
				{ kind = "crystals", on = "back", count = 5, length = 5.6, width = 1.9, spread = 30, shift = 0, from = { 60, 220, 255 }, to = { 255, 255, 255 }, reflectance = 0.25, tip = "Neon" },
				{ kind = "crystals", on = "head", count = 3, length = 3.4, width = 1.4, spread = 26, from = { 60, 220, 255 }, to = { 255, 255, 255 }, reflectance = 0.25, tip = "Neon" },
				{ kind = "crystals", on = "back", side = true, length = 3.6, width = 1.3, spread = 40, from = { 60, 220, 255 }, to = { 255, 255, 255 }, reflectance = 0.25, tip = "Neon" },
				{ kind = "light", color = { 120, 240, 255 }, range = 1.4, brightness = 0.9 },
			} },
		Rainbow = { kind = "rainbow", start = 0.85, bands = 0.15, rise = -0.85, saturation = 0.72, keepLight = 0.6, value = 1, speed = 0.2,
			addons = { { kind = "crest", count = 7, height = 1.6, width = 0.9 }, { kind = "orbit", count = 5, size = 0.8, reach = 1.3, speed = 0.3, height = 0.7, tilt = 12 } } },
		-- Max, 2026-12-02: "Also add more mutations like lava, toxic and etc." Built as looks. GameConfig.Mutations has their
		-- placeholder chances and incomes (the game code's D2, tag d2-sky-events); the game tints them until it uses Variants.build.
		-- Lava: cooled charcoal rock with many glowing cracks (back, flanks, back of the head), molten glowing feet, molten
		-- drips from the belly, glowing claws, tall volcanic spikes on the back with molten tips, a lava pool on the
		-- ground and an orange light. Glowing red-hot rock on an animal that is already dark.
		-- (After a blind review: the first body came out chocolate brown, near Muddy, and the glow was too little.)
		Lava = { kind = "ramp", from = { 16, 14, 16 }, to = { 66, 62, 64 }, keep = 0, reflectance = 0, glow = { 255, 150, 40 },
			minChange = 0.12, alts = { { from = { 80, 20, 12 }, to = { 186, 64, 26 } } },
			details = { CL = { color = { 255, 96, 8 }, material = "Neon" } },
			feet = { color = { 255, 96, 12 }, share = 0.1 },
			addons = {
				{ kind = "cracks", count = 5, sides = 3, head = 2, headSides = 2, color = { 255, 84, 0 }, width = 0.5, thickness = 0.16, length = 1.4, steps = 4 },
				{ kind = "icicles", on = "back", count = 4, length = 1.4, width = 0.45, from = { 255, 70, 0 }, to = { 255, 176, 40 }, material = "Neon" },
				{ kind = "crystals", on = "back", count = 4, length = 4.4, width = 1.5, spread = 28, shift = 0, from = { 34, 28, 28 }, to = { 255, 110, 20 }, tip = "Neon" },
				{ kind = "pool", rim = { 30, 24, 24 }, color = { 255, 80, 0 } },
				{ kind = "light", color = { 255, 110, 30 }, range = 1.5, brightness = 1.2 },
			} },
		-- Toxic: a poisoned blue-violet body with acid-green slime poured over its head and back (running down the sides of
		-- the back and the back half of the head, never over an eye), slime dripping from the belly, bubbles on the back
		-- and the back of the head and more swirling up from it, a puddle of dark ooze with a glowing lime middle, and a
		-- soft green light. Green slime on violet, because a green animal disappears on the game's green ground (seen in
		-- Studio). An animal that is already violet gets a dark teal body instead.
		Toxic = { kind = "ramp", from = { 34, 16, 56 }, to = { 140, 104, 230 }, keep = 0, reflectance = 0.04, glow = { 190, 255, 70 },
			minChange = 0.16, alts = { { from = { 16, 34, 30 }, to = { 70, 130, 116 } } },
			addons = {
				{ kind = "cap", on = "head", color = { 132, 255, 46 }, thickness = 0.55, material = "SmoothPlastic", reflectance = 0.08, fringe = { front = 0, side = 3 } },
				{ kind = "cap", on = "back", color = { 132, 255, 46 }, thickness = 0.5, material = "SmoothPlastic", reflectance = 0.08, fringe = { side = 4 } },
				{ kind = "icicles", on = "back", count = 5, length = 1.9, width = 0.55, from = { 120, 220, 30 }, to = { 190, 255, 80 }, transparency = 0.1, tip = "Neon" },
				{ kind = "bubbles", count = 5, headCount = 2, rising = 3, size = 1.3, color = { 150, 255, 60 }, transparency = 0.12, swirl = 0.12 },
				{ kind = "pool", rim = { 46, 18, 66 }, color = { 120, 255, 40 } },
				{ kind = "light", color = { 150, 255, 80 }, range = 1.2, brightness = 0.55 },
			} },
		-- Electric, Shadow and Cosmic: the master chat's suggestions, each tied to a sky event in "Dig for Animals - Sky,
		-- Events and Mutations"; Max approved all three on 2026-12-02 ("Yes, add all three"). Chances and incomes as above.
		-- Electric (Thunderstorm): a storm-cloud grey body, three yellow lightning bolts standing up out of the back (the
		-- middle one tallest), lightning zig-zags down the flanks and over the back of the head, yellow claws, sparks
		-- circling fast and a pale blue-white light (grey, not blue: a blue Electric looked like Cosmic in Studio).
		Electric = { kind = "ramp", from = { 40, 42, 54 }, to = { 150, 156, 174 }, keep = 0, reflectance = 0.04, glow = { 255, 245, 140 },
			minChange = 0.14, alts = { { from = { 18, 22, 60 }, to = { 70, 92, 168 } } },
			details = { CL = { color = { 255, 240, 90 }, material = "Neon" } },
			addons = {
				{ kind = "bolts", count = 3, height = 3.4, width = 0.55, lean = 0.25, color = { 255, 230, 40 } },
				{ kind = "cracks", count = 1, sides = 3, head = 1, color = { 255, 226, 40 }, width = 0.55, length = 1.7, steps = 3, zig = 55 },
				{ kind = "orbit", count = 8, size = 0.36, reach = 1.1, speed = 0.7, height = 0.6, tilt = 20, colors = { { 255, 240, 80 }, { 200, 240, 255 } } },
				{ kind = "light", color = { 210, 225, 255 }, range = 1.5, brightness = 1.2 },
			} },
		-- Shadow (Eclipse): near-black with a violet sheen, an eclipse behind the head (a dark disc with a bright violet-
		-- white rim that turns slowly: a black sun framing the face), see-through dark spires on the back, puffs of shadow
		-- rising, a shadow pool on the ground and a dim violet light; the face keeps its own colours.
		Shadow = { kind = "ramp", from = { 10, 8, 16 }, to = { 64, 48, 92 }, keep = 0, reflectance = 0, glow = { 210, 110, 255 },
			minChange = 0.12, alts = { { from = { 26, 14, 38 }, to = { 110, 80, 150 } } },
			addons = {
				{ kind = "eclipse", size = 1.35, rise = 0.35, color = { 240, 225, 255 }, color2 = { 180, 110, 255 }, segments = 16, thickness = 0.26, speed = 0.05 },
				{ kind = "crystals", on = "back", count = 5, length = 3.4, width = 1.3, spread = 34, shift = 0, from = { 30, 20, 44 }, to = { 130, 80, 210 }, transparency = 0.3 },
				{ kind = "bubbles", count = 0, headCount = 0, rising = 4, size = 1.3, color = { 40, 26, 60 }, fleck = { 150, 90, 230 }, transparency = 0.35 },
				{ kind = "pool", reach = 2.6, reachZ = 1.8, rim = { 18, 12, 28 }, color = { 70, 36, 120 }, material = "SmoothPlastic", transparency = 0.2 },
				{ kind = "light", color = { 150, 80, 255 }, range = 1.2, brightness = 0.7 },
			} },
		-- Cosmic (Meteor Shower), the rarest of the eleven. Made brighter after Max's verdict (2026-12-02, "Yes, with that
		-- fix"): from a plot's distance the first one read as a dark blue-violet animal, like Shadow. Now a bright starlit
		-- body (vivid ultramarine to periwinkle, a violet-pink nebula on the ears and the tail tip) with many white stars,
		-- a shooting star streaking over its back (a gold star with a long glowing cyan tail), three big glowing planets
		-- circling it (gold, cyan, pink), a ring of bright stars and a strong blue light. An animal that is already
		-- blue (the Void Pup) gets a violet-magenta galaxy instead.
		Cosmic = { kind = "ramp", from = { 44, 54, 190 }, to = { 150, 170, 255 }, keep = 0, reflectance = 0.04, glow = { 255, 255, 255 },
			cap = { color = { 214, 120, 255 }, top = 0.07, strength = 0.75 }, -- only the very top (ears, tail tip): 0.14 turned a tiger's whole head top violet
			glints = 24, glintSize = 0.22, minChange = 0.14, alts = { { from = { 90, 20, 140 }, to = { 236, 150, 255 } } },
			addons = {
				{ kind = "comet", size = 1.5, rise = 2.6, length = 5, count = 5, color = { 255, 236, 120 }, tail = { 120, 240, 255 } },
				-- both rings circle above the head, so no star or planet passes over the face (a planet at head height crossed
				-- the fox's face in the close view)
				{ kind = "orbit", count = 10, size = 0.5, reach = 1.12, speed = 0.06, height = 1.0, tilt = 12, colors = { { 255, 255, 255 }, { 255, 240, 170 } } },
				{ kind = "orbit", count = 3, size = 1.5, reach = 1.3, speed = 0.03, height = 1.18, tilt = -8, colors = { { 255, 190, 60 }, { 90, 230, 255 }, { 255, 120, 210 } } },
				{ kind = "light", color = { 140, 150, 255 }, range = 1.6, brightness = 1.6 },
			} },
		-- Silver and Ruby: named in Max's brief of 2026-12-02, built then as look proposals, made real 2026-12-07 (Max,
		-- through the master chat: "Go with your picks", Q3 (a)). Their chances and incomes are GameConfig's (the
		-- game-code chat's); until it adds them, the game never rolls them. Max's numbers (2026-12-07, through the
		-- master chat): Silver 1.5% at x3.2 income (more than Golden), Ruby 0.4% at x6.5.
		-- Silver: a polished silver statue (body kept studded Plastic, with shine) wearing overlapping metal armour plates
		-- over its back and flanks, with glints.
		Silver = { kind = "ramp", from = { 66, 74, 92 }, to = { 212, 218, 230 }, keep = 0, reflectance = 0.16, glow = { 255, 255, 255 },
			glints = 6, glintSize = 0.3, minChange = 0.16, alts = { { from = { 40, 46, 60 }, to = { 170, 178, 196 } } },
			addons = { { kind = "plates", count = 3, color = { 214, 220, 232 }, material = "Metal", reflectance = 0.3 } } },
		-- Ruby: a deep red cut gem (every other part a little nearer white) with red crystals rising from its back, glints
		-- and a red light; a red-violet gem on an animal that is already red.
		Ruby = { kind = "ramp", from = { 92, 0, 22 }, to = { 236, 26, 58 }, keep = 0, reflectance = 0.1, facet = 0.12, glow = { 255, 170, 190 },
			glints = 6, glintSize = 0.4, minChange = 0.18, alts = { { from = { 60, 0, 40 }, to = { 220, 30, 120 } } },
			addons = {
				{ kind = "crystals", on = "back", count = 4, length = 4, width = 1.6, spread = 30, shift = 0, from = { 200, 0, 50 }, to = { 255, 150, 170 }, reflectance = 0.2, tip = "Neon" },
				{ kind = "light", color = { 255, 60, 80 }, range = 1.4, brightness = 0.9 },
			} },
		-- Peppermint: the Snowfall sky event's mutation for the Christmas update (Dec 24). The VFX chat's recipe, look
		-- approved by Max 2026-12-11 ("Looks good"); its chance and income are GameConfig's (the game-code chat wires the
		-- event Dec 21-23), so until then the game never rolls it. Dark markings candy red, big parts white, small parts
		-- striped red and white along the body (kind "candy", Variants.apply); four red glowing bands, a red-and-white
		-- crest, holly-green glowing claws, six red, white and green cubes orbiting above the head and a pink-red light.
		Peppermint = { kind = "candy", start = 0, bands = 0.5, rise = -0.5, stripes = 8, darker = 0.18, bigShare = 0.3,
			base = { 250, 246, 244 }, mark = { 214, 18, 40 }, colors = { { 214, 18, 40 }, { 250, 246, 244 } },
			glow = { 255, 236, 236 },
			-- an animal the red-and-white recolour would hardly change (it moves its colours less than minChange, the
			-- measure of Ruby's alts) turns mint instead: green stripes and markings. Only the Candy Cane Serpent on
			-- 2026-12-11 (0.138; the next, Ghost, 0.193). Max: "Yes, use mint" (2026-12-11). Added parts unchanged.
			swap = { minChange = 0.17, mark = { 16, 112, 56 }, colors = { { 30, 160, 80 }, { 250, 246, 244 } }, glow = { 236, 255, 240 } },
			details = { CL = { color = { 30, 170, 80 }, material = "Neon" } },
			addons = {
				{ kind = "bands", count = 4, color = { 200, 14, 36 }, thickness = 0.34, width = 1.0, down = 0.85 },
				{ kind = "crest", count = 7, height = 1.3, width = 0.8, colors = { { 214, 18, 40 }, { 250, 246, 244 } } },
				{ kind = "orbit", count = 6, size = 0.85, reach = 1.25, speed = 0.15, height = 1.0, tilt = 12,
					colors = { { 214, 18, 40 }, { 250, 246, 244 }, { 30, 170, 80 } } },
				{ kind = "light", color = { 255, 120, 130 }, range = 1.3, brightness = 0.7 },
			} },
	},

	-- PROPOSALS: looks only, which the game never rolls. Empty since 2026-12-07: Massive, Colossal, Titan, Silver and
	-- Ruby moved up into the tables above. A new idea for a tier or mutation goes here first, so it can be seen and
	-- judged before GameConfig gets its odds and income.
	Proposed = {
		Sizes = {},
		Mutations = {},
	},
}
