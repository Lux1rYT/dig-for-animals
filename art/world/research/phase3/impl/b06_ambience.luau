-- research/phase3/impl/b06_ambience.luau, biome 6 (Ember Core, 2026-12-07): the EmberCore preset for
-- gen/BiomeAmbience.luau, from research/phase3/b06_ember_core_spec_v003.md section 18. Status: reviewed, not run
-- (2026-12-07). This file is never loaded: the preset sits in a stand-in table only so a compile check covers it.
-- Written against BiomeAmbience.luau as retuned on 2026-12-05 (the lighting session's presets, Max's pick) with the
-- SudsySprings preset of 2026-12-05 last. Both edits below are already made in gen/BiomeAmbience.luau (2026-12-07, at
-- the world session's request); this file keeps the record.
--
-- Edit 1, the order (line 27; biome i uses order[i + 1]):
--   old: Ambience.order = { "Surface", "BlossomValley", "CrystalFalls", "WaferCliffs", "GlowCircuit", "SudsySprings" } -- top to bottom; biome i is order[i + 1]
--   new: Ambience.order = { "Surface", "BlossomValley", "CrystalFalls", "WaferCliffs", "GlowCircuit", "SudsySprings", "EmberCore" } -- top to bottom; biome i is order[i + 1]
-- Edit 2, the preset: the lines between the stand-in table's braces (from `EmberCore = {` to its `},`) go into
-- `Ambience.presets` after the SudsySprings entry's closing `},` and before the presets table's closing `}`. Then
-- Dev.run("ambienceInstall").
--
-- How it sits between its neighbours (the transition bands blend preset to preset by camera depth): every key of the
-- retuned family (critique v002 12: OutdoorAmbient and both environment scales are given, so nothing is inherited
-- from Sudsy Springs' mint), the underground rule kept (no global shadows, the sun overhead, Ambient carries the walls).
--   Brightness       Sudsy Springs 1.1 > Ember 0.3: the top light is low, so the tops (cap lips, deck, spire field)
--                    stay ash, not white, and the Neon carries the light. Glow Circuit, the other dark biome, has 0.35.
--   Ambient          warm grey (234, 224, 218), = OutdoorAmbient: a vertical face renders near its own colour, so the
--                    value ladder of spec 5.4 holds (black wall, ash rock, the backdrop's bands).
--   ColorShift_Top   (170, 140, 120): ashy tops. ColorShift_Bottom (255, 140, 60): every underside warm (the ceiling,
--                    the crucible's belly, the bridge's deck, the stalactites, the ladle) with no shadows.
--   ExposureCompensation 0: the Neon chart's condition (glowNeon and oreNeon measured at 0).
--   grade            Contrast 0.05, Saturation 0.08, Tint (255, 250, 245): a starting point. The family is now 0.12 to
--                    0.16 (Glow Circuit was retuned to 0.16 / 0.25 on 2026-12-05), so this sits under it on purpose: a
--                    dark biome loses its darks to contrast first. Tune at the first capture against Sudsy Springs and
--                    Glow Circuit, and measure the wall's render then (critique v002 13).
--   atmosphere       a thin smoke-red haze (Density 0.22, Haze 0.2): the far walls (130 to 160 studs from a stop) turn
--                    toward the backdrop's red, not grey.
--   bloom            Threshold 1: by the light model (vertical face = Ambient; top = Ambient + 0.3 x ColorShift_Top) the
--                    brightest plain tops (ash, lava) stay under 1 in luminance; the Neon parts bloom. Intensity 0.7,
--                    Size 24.
-- Tuning order in Studio: 1. Ambient (the black wall's render against the ladder), 2. the grade, 3. Brightness (the ash
-- lips under the Ember Line), 4. Threshold, ExposureCompensation last and only with a new Neon chart.

local presets = { -- stand-in, not part of the splice
	EmberCore = { -- added 2026-12-07 (b06 spec v003 section 18): the underground rule in a foundry. Vertical faces see only
		-- the warm grey ambient, so the black wall, the ash-rock wall and the backdrop keep their own values (the ladder of
		-- spec 5.4); the top light is low (0.3) and ashy; an orange ColorShift_Bottom warms every underside (the ceiling,
		-- the crucible's belly, the bridge, the stalactites) with no shadows. Bloom at 1: the Neon parts bloom, no plain top
		-- reaches 1 by the light model. The grade (Contrast 0.05, Saturation 0.08) is a starting point under the family's
		-- 0.12 to 0.16 (critique v002 13): tune it at the first capture against Sudsy Springs above it. Not tuned in Studio.
		lighting = {
			ClockTime = 12,
			GeographicLatitude = 23.5,
			Brightness = 0.3,
			Ambient = Color3.fromRGB(234, 224, 218),
			OutdoorAmbient = Color3.fromRGB(234, 224, 218),
			ColorShift_Top = Color3.fromRGB(170, 140, 120),
			ColorShift_Bottom = Color3.fromRGB(255, 140, 60),
			EnvironmentDiffuseScale = 0,
			EnvironmentSpecularScale = 0,
			ExposureCompensation = 0,
			GlobalShadows = false,
		},
		atmosphere = { Density = 0.22, Offset = 0, Color = Color3.fromRGB(130, 64, 46), Decay = Color3.fromRGB(80, 38, 30), Glare = 0, Haze = 0.2 },
		grade = { Brightness = 0, Contrast = 0.05, Saturation = 0.08, TintColor = Color3.fromRGB(255, 250, 245) },
		bloom = { Intensity = 0.7, Size = 24, Threshold = 1 }, -- the Neon blooms; the Ember Line and the lava are plain colour
	},
}

return presets
