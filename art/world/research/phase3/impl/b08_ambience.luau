-- research/phase3/impl/b08_ambience.luau, biome 8 (Star Side, 2026-12-08): the StarSide preset for gen/BiomeAmbience.luau,
-- from research/phase3/b08_star_side_spec_v002.md section 18. Status: reviewed, not run (2026-12-08). This file is never
-- loaded: the preset sits in a stand-in table only so a compile check covers it. Written against BiomeAmbience.luau with
-- the UpsideOutback preset of 2026-12-08 last. Both edits below are already made in gen/BiomeAmbience.luau (2026-12-08,
-- at the world session's request); the old text is kept in art/world/versions/BiomeAmbience_pre_b08_2026-12-08.luau.
--
-- Edit 1, the order (line 27; biome i uses order[i + 1], so order[9] = "StarSide"):
--   old: Ambience.order = { "Surface", "BlossomValley", "CrystalFalls", "WaferCliffs", "GlowCircuit", "SudsySprings", "EmberCore", "UpsideOutback" } -- top to bottom; biome i is order[i + 1]
--   new: Ambience.order = { "Surface", "BlossomValley", "CrystalFalls", "WaferCliffs", "GlowCircuit", "SudsySprings", "EmberCore", "UpsideOutback", "StarSide" } -- top to bottom; biome i is order[i + 1]
-- Edit 2, the preset: the lines between the stand-in table's braces (from `StarSide = {` to its `},`) go into
-- `Ambience.presets` after the UpsideOutback entry's closing `},` and before the presets table's closing `}`.
--
-- Why these values (the bible's "Readable night"; brief v4 lessons 5 and 6):
--   lighting    the underground rule (no global shadows, the sun straight overhead). Brightness 0.5, between Glow Circuit's
--               0.35 and Upside Outback's 1.0. Ambient (178, 186, 226) carries every vertical face: the hull about 0.77,
--               the rock 0.36, the space bands 0.13 to 0.21 (spec V). ColorShift_Top (170, 190, 255) cool starlight on
--               tops; ColorShift_Bottom (40, 90, 100) a faint aqua under-light on the clouds' undersides.
--   atmosphere  Density 0.06, Haze 0: clear air, far objects sharp (the bible; lesson 5's 0.15 and 0.1 or less).
--   grade       Contrast 0.15, Saturation 0.2, TintColor (236, 242, 255): inside the family.
--   bloom       Threshold 1: the Neon (stars, aqua lights) blooms; the hull's lit top (about 0.7 linear) does not.
-- Tuning order in Studio: 1. the Neon swatch row (aquaNeon, starNeon, glowNeon, oreNeon, the hull and cone under
-- NoseLight) and one +100 capture, before the full capture; 2. Ambient (the hull near 0.77, space not under 0.10);
-- 3. the threshold; 4. Brightness; ExposureCompensation last and only with a new Neon chart.

local presets = { -- stand-in, not part of the splice
	StarSide = { -- added 2026-12-08 (b08 spec v002 section 18): the vault's "Readable night" under the underground rule. Its
		-- own Ambient (60, 70, 110) would crush every vertical face (they see only Ambient), so it is lifted as Glow Circuit's
		-- was: the hull renders about 0.77, the rock 0.36, space 0.13 to 0.21 by the light model. Cool starlight on tops; a
		-- faint aqua ColorShift_Bottom lifts the clouds' undersides ("an aqua glow at their edge") and leaves the navy
		-- ceiling at 0.28. Clear air (the bible), the grade inside the family (lesson 5), bloom at 1: the Neon (stars, aqua
		-- lights) blooms, the hull's lit top does not. Not tuned in Studio: start with the swatch row (spec v002 23.6).
		lighting = {
			ClockTime = 12,
			GeographicLatitude = 23.5,
			Brightness = 0.5,
			Ambient = Color3.fromRGB(178, 186, 226),
			OutdoorAmbient = Color3.fromRGB(178, 186, 226),
			ColorShift_Top = Color3.fromRGB(170, 190, 255),
			ColorShift_Bottom = Color3.fromRGB(40, 90, 100),
			EnvironmentDiffuseScale = 0,
			EnvironmentSpecularScale = 0,
			ExposureCompensation = 0,
			GlobalShadows = false,
		},
		atmosphere = { Density = 0.06, Offset = 0, Color = Color3.fromRGB(40, 52, 110), Decay = Color3.fromRGB(16, 20, 52), Glare = 0, Haze = 0 },
		grade = { Brightness = 0, Contrast = 0.15, Saturation = 0.2, TintColor = Color3.fromRGB(236, 242, 255) },
		bloom = { Intensity = 0.9, Size = 24, Threshold = 1 },
	},
}

return presets
