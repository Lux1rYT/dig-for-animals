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
	--             times the animal's height) and pillarFade (its transparency). Only the rarest tiers have one.
	Sizes = {
		Tiny = { scale = 0.6, head = 1.2, features = -0.5 },
		Normal = { scale = 1 },
		Big = { scale = 1.4, head = 0.97, features = 0.5, pieces = { tufts = 3, height = 1.2 } },
		Huge = { scale = 2, head = 0.95, features = 1, pieces = { tufts = 5, height = 1.4, ruff = 7, ruffLength = 1.7 },
			aura = { color = { 255, 190, 50 }, rings = 1, segments = 10, width = 0.8, speed = 0.12 } },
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
	-- glints = small Neon cubes on the corners of its biggest parts. facet = every other part is this much nearer
	-- white, for a cut-gem look.
	-- addons = the stud parts it adds (see Addons.luau; lengths in units, one unit is about a tenth of the animal):
	--   crystals (on head | back): count, length, width, spread (degrees), from..to colours, material, reflectance,
	--                              tip (the material of the top step)
	--   cap (on head | back): a slab with a smaller lump on it; thickness, grow, fringe = { front, side } teeth hanging
	--                         over the edges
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
	},

	-- PROPOSALS: looks only. The game never rolls these, because GameConfig has no such ids, odds or income for them.
	-- They are here so the tiers and mutations of Max's brief of 2026-12-02 can be seen and judged; adding one to the
	-- game means adding it to GameConfig (odds, income, the income cap) and moving its entry up into the tables above.
	Proposed = {
		Sizes = {
			Massive = { scale = 3, head = 0.94, features = 1.3, pieces = { tufts = 6, height = 1.5, ruff = 8, ruffLength = 1.9 },
				aura = { color = { 255, 110, 40 }, rings = 1, segments = 12, width = 0.8, speed = 0.12, motes = 4 } },
			Colossal = { scale = 4.5, head = 0.93, features = 1.6, pieces = { tufts = 7, height = 1.7, ruff = 9, ruffLength = 2.1 },
				aura = { color = { 170, 90, 255 }, color2 = { 255, 120, 220 }, rings = 2, segments = 12, width = 0.8, speed = 0.1, motes = 6 } },
			Titan = { scale = 7, head = 0.92, features = 2, pieces = { tufts = 7, height = 1.9, ruff = 10, ruffLength = 2.3 },
				aura = { color = { 255, 240, 170 }, color2 = { 120, 230, 255 }, rings = 3, segments = 14, width = 0.8, speed = 0.08, motes = 8, pillar = 6, pillarFade = 0.9 } },
		},
		Mutations = {
			Silver = { kind = "ramp", from = { 66, 74, 92 }, to = { 212, 218, 230 }, keep = 0, reflectance = 0.16, glow = { 255, 255, 255 },
				glints = 6, glintSize = 0.3, minChange = 0.16, alts = { { from = { 40, 46, 60 }, to = { 170, 178, 196 } } },
				addons = { { kind = "plates", count = 3, color = { 214, 220, 232 }, material = "Metal", reflectance = 0.3 } } },
			Ruby = { kind = "ramp", from = { 92, 0, 22 }, to = { 236, 26, 58 }, keep = 0, reflectance = 0.1, facet = 0.12, glow = { 255, 170, 190 },
				glints = 6, glintSize = 0.4, minChange = 0.18, alts = { { from = { 60, 0, 40 }, to = { 220, 30, 120 } } },
				addons = {
					{ kind = "crystals", on = "back", count = 4, length = 4, width = 1.6, spread = 30, shift = 0, from = { 200, 0, 50 }, to = { 255, 150, 170 }, reflectance = 0.2, tip = "Neon" },
					{ kind = "light", color = { 255, 60, 80 }, range = 1.4, brightness = 0.9 },
				} },
		},
	},
}
