-- research/phase3/impl/b05_ambience.luau, by CP3b (biome 5, 2026-12-05): the SudsySprings preset for
-- gen/BiomeAmbience.luau, from research/phase3/b05_sudsy_springs_spec_v002.md section 17. Status: reviewed, not run
-- (2026-12-02): CP3b. This file is never loaded: the preset sits in a stand-in table only so the compile check covers it.
-- Written against BiomeAmbience.luau as retuned on 2026-12-05 (the lighting session's presets, Max's pick).
--
-- Edit 1, the order (line 27 on 2026-12-05; biome i uses order[i + 1]):
--   old: Ambience.order = { "Surface", "BlossomValley", "CrystalFalls", "WaferCliffs", "GlowCircuit" } -- top to bottom; biome i is order[i + 1]
--   new: Ambience.order = { "Surface", "BlossomValley", "CrystalFalls", "WaferCliffs", "GlowCircuit", "SudsySprings" } -- top to bottom; biome i is order[i + 1]
--   (Ember Core's spec adds "EmberCore" after it later.)
-- Edit 2, the preset: copy the lines between the stand-in table's braces (from `SudsySprings = {` to its `},`) into
-- `Ambience.presets`, after the GlowCircuit entry's closing `},` (line 135 on 2026-12-05) and before the presets
-- table's closing `}`. Then Dev.run("ambienceInstall").
--
-- How it sits between its neighbours (the transition bands blend preset to preset by camera depth): every key of the
-- retuned family, the underground rule kept (no global shadows, the sun overhead, Ambient carries the walls).
--   Brightness       Glow Circuit 0.35 > Sudsy 1.1 > Ember 0.3 (Ember spec v001): the bright interlude, under Blossom
--                    Valley's 1.3 and Wafer Cliffs' 1.4. Its tops are what blooms (see below), so it stays there.
--   Ambient          cool white (212, 226, 222), between Glow Circuit's blue (138, 152, 204) and Ember's warm grey
--                    (234, 224, 218): the walls are bright mint by their colour, near white light keeps them mint.
--   ColorShift_Bottom (20, 28, 26), near black: the heap's undersides stay level with its sides (luminance 0.71 and
--                    0.70 by the light model; critique 4 found (64, 86, 80) lifted them 0.04 over the sides). A bottom
--                    light can only add, so level is the floor; the crease balls carry the shade (spec v002 6.4).
--                    Glow Circuit's violet bottom above, Ember's orange below.
--   ExposureCompensation 0, as Ember: the Neon chart's condition.
--   grade            Contrast 0.12 and Saturation 0.15: inside the family (contrast 0.12 to 0.16; saturation Ember 0.08
--                    to Glow Circuit 0.25), lower than the retuned Blossom (0.22) because mint and white wash to
--                    candy at more; the violet carries the colour.
--   atmosphere       a thin pale-mint steam (Density 0.18, Haze 0.5), between Blossom's 0.12 / 0.2 and Glow Circuit's
--                    and Ember's 0.26 to 0.32 / 1: the far walls (140 to 175 studs from a stop) stay mint, never white.
--   bloom            Threshold 1.5, over the family's 0.9 to 1.4: under the light model (vertical face = Ambient; top
--                    = Ambient + Brightness x ColorShift_Top; linear, no grade) the tops render foam 1.67, water 1.52
--                    (its tops are slivers; the falls are vertical), back2 1.59 (not used by this biome), softWhite
--                    1.45, pool water 1.43, deck mint 1.38, pale lilac 1.27, wall mint 1.14. So the foam's tops, the
--                    Neon skylights and the Neon bath bombs bloom, and the lips, rims, floors and walls do not. At the
--                    family's threshold of 1 every light top in this biome would bloom (critique 4). Intensity 0.5 and
--                    Size 24 are the family's middle.
-- Tuning order in Studio (spec 22.7): 1. Ambient (the wall's light squares about L 0.74 to 0.78 on vertical faces),
-- 2. Brightness (the foam's tops over 1.5, the deck's under it), 3. Threshold, 4. ExposureCompensation last, and only
-- with a new Neon chart run at the new value.

local presets = { -- stand-in, not part of the splice
	SudsySprings = { -- added 2026-12-05 (CP3b, spec v002 section 17): the vault's "Bright cartoon" under the underground
		-- rule, tuned into a steam bath. Vertical faces see only the cool white ambient, so the mint walls keep their colour;
		-- tops add the top light, and the bloom line (1.5) sits between the deck mint tops (1.38 by the light model) and the
		-- foam's (1.67): only the foam, the Neon skylights and the Neon bath bombs bloom. A near-black ColorShift_Bottom
		-- keeps the heap's undersides level with its sides. A thin pale-mint haze: the far walls stay mint. Contrast and
		-- saturation sit inside the 2026-12-05 family, lower than the bright biomes above it, so mint and white stay calm and
		-- the violet carries the colour. Not tuned in Studio yet (spec v002 22.7).
		lighting = {
			ClockTime = 12,
			GeographicLatitude = 23.5,
			Brightness = 1.1,
			Ambient = Color3.fromRGB(212, 226, 222),
			OutdoorAmbient = Color3.fromRGB(212, 226, 222),
			ColorShift_Top = Color3.fromRGB(240, 250, 255),
			ColorShift_Bottom = Color3.fromRGB(20, 28, 26),
			EnvironmentDiffuseScale = 0,
			EnvironmentSpecularScale = 0,
			ExposureCompensation = 0,
			GlobalShadows = false,
		},
		atmosphere = { Density = 0.18, Offset = 0.05, Color = Color3.fromRGB(226, 246, 238), Decay = Color3.fromRGB(160, 214, 196), Glare = 0, Haze = 0.5 },
		grade = { Brightness = 0, Contrast = 0.12, Saturation = 0.15, TintColor = Color3.fromRGB(248, 255, 252) },
		bloom = { Intensity = 0.5, Size = 24, Threshold = 1.5 }, -- only tops over 1.5 bloom: the foam's, and the Neon parts
	},
}

return presets
