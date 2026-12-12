-- research/phase3/impl/b10_ambience.luau, biome 10 (Void Isles, 2026-12-11): the VoidIsles preset for
-- gen/BiomeAmbience.luau, from research/phase3/b10_void_isles_spec_v002.md section 18. Status: reviewed, not run
-- (2026-12-11). This file is never loaded: the preset sits in a stand-in table only so a compile check covers it. Both edits
-- below are already made in gen/BiomeAmbience.luau (2026-12-11, at the world session's request); the old text is kept in
-- art/world/versions/BiomeAmbience_pre_b10_2026-12-11.luau.
--
-- Edit 1, the order (line 27; biome i uses order[i + 1], so order[11] = "VoidIsles"):
--   old: Ambience.order = { "Surface", "BlossomValley", "CrystalFalls", "WaferCliffs", "GlowCircuit", "SudsySprings", "EmberCore", "UpsideOutback", "StarSide", "CheddarMoon" } -- top to bottom; biome i is order[i + 1]
--   new: Ambience.order = { "Surface", "BlossomValley", "CrystalFalls", "WaferCliffs", "GlowCircuit", "SudsySprings", "EmberCore", "UpsideOutback", "StarSide", "CheddarMoon", "VoidIsles" } -- top to bottom; biome i is order[i + 1]
-- Edit 2, the preset: the lines between the stand-in table's braces (from `VoidIsles = {` to its `},`) go into
-- `Ambience.presets` after the CheddarMoon entry's closing `},` and before the presets table's closing `}`.
--
-- Why these values (the bible's "deep violet void under the cheese moon"; brief v5 point 9, value first):
--   lighting    the underground rule (no global shadows, the sun straight overhead). Brightness 0.5, the lowest of the
--               world, so the void stays dark and only the pale moonstone and the Neon read. Ambient (190, 178, 230)
--               carries every vertical face: stone about 0.75, rim 0.55, stoneDark 0.47, the sky bands 0.14 to 0.38
--               (spec v002 V). ColorShift_Top (200, 186, 255) a cool moonlight on tops; ColorShift_Bottom (130, 70, 170)
--               a violet bounce on undersides (the Summit's underside, the crust: 0.41 brown or 0.74 moon dust from
--               below, B2).
--   atmosphere  Density 0.1, Haze 0.05: clear air (lesson 5), a violet colour and decay so the far isles sink into the
--               void instead of greying.
--   grade       Contrast 0.15, Saturation 0.2, TintColor (240, 232, 255): inside the family, a little cool.
--   bloom       Threshold 1.3: the Neon (stars, the moon lantern's pane, the warm pane, the pools) blooms; the stone's
--               lit top (about 1.1 linear) does not. Intensity 0.8: a void with few lights carries more glow than biome 9.
-- Tuning order in Studio: 1. the Neon swatch row (paleNeon, warmNeon, glowNeon, oreNeon, stone under SummitLight and
-- PillarLight) and one +100 and one +60 capture, before the full capture; 2. Ambient (stone near 0.75, back1 near 0.14);
-- 3. the threshold; 4. Brightness; ExposureCompensation last and only with a new Neon chart.

local presets = { -- stand-in, not part of the splice
	VoidIsles = { -- added 2026-12-11 (b10 spec v002 section 18): the bible's deep violet void, made from Crystal cave under
		-- the underground rule. Vertical faces see only Ambient, mid and violet: the pale moonstone renders about 0.75, the
		-- rim 0.55, the sky bands 0.14 to 0.38 by the light model. A cool top light (moonlight); a violet ColorShift_Bottom
		-- for the undersides. Clear air so the void stays deep (lesson 5); the grade inside the family; bloom at 1.3: the
		-- Neon (stars, panes, pools) blooms, the stone's lit top does not. Not tuned in Studio: start with the swatch row
		-- (spec v002 23.6).
		lighting = {
			ClockTime = 12,
			GeographicLatitude = 23.5,
			Brightness = 0.5,
			Ambient = Color3.fromRGB(190, 178, 230),
			OutdoorAmbient = Color3.fromRGB(190, 178, 230),
			ColorShift_Top = Color3.fromRGB(200, 186, 255),
			ColorShift_Bottom = Color3.fromRGB(130, 70, 170),
			EnvironmentDiffuseScale = 0,
			EnvironmentSpecularScale = 0,
			ExposureCompensation = 0,
			GlobalShadows = false,
		},
		atmosphere = { Density = 0.1, Offset = 0, Color = Color3.fromRGB(150, 120, 210), Decay = Color3.fromRGB(70, 40, 120), Glare = 0, Haze = 0.05 },
		grade = { Brightness = 0, Contrast = 0.15, Saturation = 0.2, TintColor = Color3.fromRGB(240, 232, 255) },
		bloom = { Intensity = 0.8, Size = 24, Threshold = 1.3 },
	},
}

return presets
