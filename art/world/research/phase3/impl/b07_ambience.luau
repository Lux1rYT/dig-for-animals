-- research/phase3/impl/b07_ambience.luau, biome 7 (Upside Outback, 2026-12-08): the UpsideOutback preset for
-- gen/BiomeAmbience.luau, from research/phase3/b07_upside_outback_spec_v002.md section 18. Status: reviewed, not run
-- (2026-12-08). This file is never loaded: the preset sits in a stand-in table only so a compile check covers it.
-- Written against BiomeAmbience.luau with the EmberCore preset of 2026-12-07 (after its fix round 1) last. Both edits
-- below are already made in gen/BiomeAmbience.luau (2026-12-08, at the world session's request); the old text is kept
-- in art/world/versions/BiomeAmbience_pre_b07_2026-12-08.luau.
--
-- Edit 1, the order (line 27; biome i uses order[i + 1], so order[8] = "UpsideOutback"):
--   old: Ambience.order = { "Surface", "BlossomValley", "CrystalFalls", "WaferCliffs", "GlowCircuit", "SudsySprings", "EmberCore" } -- top to bottom; biome i is order[i + 1]
--   new: Ambience.order = { "Surface", "BlossomValley", "CrystalFalls", "WaferCliffs", "GlowCircuit", "SudsySprings", "EmberCore", "UpsideOutback" } -- top to bottom; biome i is order[i + 1]
-- Edit 2, the preset: the lines between the stand-in table's braces (from `UpsideOutback = {` to its `},`) go into
-- `Ambience.presets` after the EmberCore entry's closing `},` and before the presets table's closing `}`.
--
-- Why these values (the bible's "Sun below"; brief v4 lessons 5 and 6):
--   lighting         the underground rule (no global shadows, the sun straight overhead). Brightness 1.0, between Sudsy
--                    Springs' 1.1 and Blossom Valley's 1.3: the bright interlude after Ember Core (0.3). A warm neutral
--                    ambient (222, 214, 204) carries the vertical faces: the cloud wall renders about L 0.94 by the light
--                    model, the sky bands their own values. ColorShift_Top (180, 200, 224) gives the cloud tops a cooler,
--                    softer light; ColorShift_Bottom (255, 200, 140) is the sun below: the land overhead (mid sand) renders
--                    about L 0.89 on its underside, sunlit, never a dark cave roof.
--   grade            Contrast 0.14, Saturation 0.2, Tint (255, 252, 246): inside the family (0.12 to 0.16, 0.15 to 0.25).
--   atmosphere       Density 0.12, Haze 0.08 (lesson 5: 0.15 and 0.1 or less), pale blue: the far sky fades a little, the
--                    land stays crisp.
--   bloom            Threshold 1.5, Sudsy Springs' line (critique v001 minor 6: 1.7 was above every preset): the Neon
--                    (lips, horizon band, sun, shaft cores, lamps) blooms; the cloud tops (about 1.58) only softly.
-- Tuning order in Studio: 1. the Neon swatch row (sunEdge, horizonGlow, sunNeon, sunCore, shaftGlow, glowNeon), before
-- the first full capture; 2. Ambient (the cloud wall's render); 3. Brightness (the land's underside lit, under the
-- horizon band); 4. Threshold; ExposureCompensation last and only with a new Neon chart.

local presets = { -- stand-in, not part of the splice
	UpsideOutback = { -- added 2026-12-08 (b07 spec v002 section 18): the bible's "Sun below", under the underground rule.
		-- Vertical faces see only the warm neutral ambient, so the white cloud wall and the sky bands keep their own values;
		-- cloud tops get a cooler, softer top light; a warm ColorShift_Bottom lights every face that points down (the land
		-- overhead, the hung pieces' undersides), so the land reads sunlit from below. A thin pale-blue haze (lesson 5);
		-- the grade inside the family; bloom at 1.5 (Sudsy Springs' line): the Neon blooms, the cloud tops (about 1.58 by the
		-- light model) only softly. Not tuned in Studio: start with the Neon swatch row (spec v002 23.7).
		lighting = {
			ClockTime = 12,
			GeographicLatitude = 23.5,
			Brightness = 1.0,
			Ambient = Color3.fromRGB(222, 214, 204),
			OutdoorAmbient = Color3.fromRGB(222, 214, 204),
			ColorShift_Top = Color3.fromRGB(180, 200, 224),
			ColorShift_Bottom = Color3.fromRGB(255, 200, 140),
			EnvironmentDiffuseScale = 0,
			EnvironmentSpecularScale = 0,
			ExposureCompensation = 0,
			GlobalShadows = false,
		},
		atmosphere = { Density = 0.12, Offset = 0.05, Color = Color3.fromRGB(214, 232, 248), Decay = Color3.fromRGB(164, 200, 236), Glare = 0, Haze = 0.08 },
		grade = { Brightness = 0, Contrast = 0.14, Saturation = 0.2, TintColor = Color3.fromRGB(255, 252, 246) },
		bloom = { Intensity = 0.5, Size = 24, Threshold = 1.5 },
	},
}

return presets
