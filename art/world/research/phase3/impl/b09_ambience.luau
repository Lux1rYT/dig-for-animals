-- research/phase3/impl/b09_ambience.luau, biome 9 (Cheddar Moon, 2026-12-11): the CheddarMoon preset for
-- gen/BiomeAmbience.luau, from research/phase3/b09_cheddar_moon_spec_v002.md section 18. Status: reviewed, not run
-- (2026-12-11). This file is never loaded: the preset sits in a stand-in table only so a compile check covers it. Both edits
-- below are already made in gen/BiomeAmbience.luau (2026-12-11, at the world session's request); the old text is kept in
-- art/world/versions/BiomeAmbience_pre_b09_2026-12-09.luau.
--
-- Edit 1, the order (line 27; biome i uses order[i + 1], so order[10] = "CheddarMoon"):
--   old: Ambience.order = { "Surface", "BlossomValley", "CrystalFalls", "WaferCliffs", "GlowCircuit", "SudsySprings", "EmberCore", "UpsideOutback", "StarSide" } -- top to bottom; biome i is order[i + 1]
--   new: Ambience.order = { "Surface", "BlossomValley", "CrystalFalls", "WaferCliffs", "GlowCircuit", "SudsySprings", "EmberCore", "UpsideOutback", "StarSide", "CheddarMoon" } -- top to bottom; biome i is order[i + 1]
-- Edit 2, the preset: the lines between the stand-in table's braces (from `CheddarMoon = {` to its `},`) go into
-- `Ambience.presets` after the StarSide entry's closing `},` and before the presets table's closing `}`.
--
-- Why these values (the bible's "Moon day"; brief v4 lessons 5 and 6):
--   lighting    the underground rule (no global shadows, the sun straight overhead). Brightness 0.7, under Upside Outback's
--               1.0 so the wedge's lit top stays under the bloom line. Ambient (220, 216, 226) carries every vertical
--               face: the wall about 0.78, the wedge 0.86, the painted blue 0.38 (spec V). ColorShift_Top (236, 242, 255)
--               the cool small sun on tops; ColorShift_Bottom (110, 92, 64) a warm bounce on the crust (0.75 from below).
--   atmosphere  Density 0.08, Haze 0.05: clear air, the blue stays deep (lesson 5's 0.15 and 0.1 or less).
--   grade       Contrast 0.15, Saturation 0.2, TintColor (255, 252, 244): inside the family.
--   bloom       Threshold 1.4: the Neon (panes, windows, stars) blooms; the wedge's lit top (about 1.3 linear) does not.
-- Tuning order in Studio: 1. the Neon swatch row (windowNeon, glowNeon, starNeon, the wedge's cream under SummitLight and
-- LanternLight) and one +100 and one +17 capture, before the full capture; 2. Ambient (the wedge near 0.86, the blue near
-- 0.38); 3. the threshold; 4. Brightness; ExposureCompensation last and only with a new Neon chart.

local presets = { -- stand-in, not part of the splice
	CheddarMoon = { -- added 2026-12-11 (b09 spec v002 section 18): the bible's "Moon day", made from Bright cartoon under the
		-- underground rule. Vertical faces see only Ambient, high and a little cool: the wall renders about 0.78, the cream
		-- wedge 0.86, the painted deep blue 0.38 by the light model. A cool white top light (the small sun overhead, through
		-- the crust); a warm ColorShift_Bottom keeps the crust's underside golden (0.75), not grey. Clear air so the blue
		-- stays deep (lesson 5); the grade inside the family; bloom at 1.4: the Neon (lantern panes, windows, stars)
		-- blooms, the wedge's lit top (about 1.3 linear) does not. Not tuned in Studio: start with the swatch row (spec v002
		-- 23.6).
		lighting = {
			ClockTime = 12,
			GeographicLatitude = 23.5,
			Brightness = 0.7,
			Ambient = Color3.fromRGB(220, 216, 226),
			OutdoorAmbient = Color3.fromRGB(220, 216, 226),
			ColorShift_Top = Color3.fromRGB(236, 242, 255),
			ColorShift_Bottom = Color3.fromRGB(110, 92, 64),
			EnvironmentDiffuseScale = 0,
			EnvironmentSpecularScale = 0,
			ExposureCompensation = 0,
			GlobalShadows = false,
		},
		atmosphere = { Density = 0.08, Offset = 0, Color = Color3.fromRGB(196, 210, 245), Decay = Color3.fromRGB(118, 136, 206), Glare = 0, Haze = 0.05 },
		grade = { Brightness = 0, Contrast = 0.15, Saturation = 0.2, TintColor = Color3.fromRGB(255, 252, 244) },
		bloom = { Intensity = 0.6, Size = 24, Threshold = 1.4 },
	},
}

return presets
