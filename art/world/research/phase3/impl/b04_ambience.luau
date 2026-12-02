-- research/phase3/impl/b04_ambience.luau, by impl-b04 (2026-12-01): the GlowCircuit preset for gen/BiomeAmbience.luau,
-- from research/phase3/b04_glow_circuit_spec_v002.md section 16. Status: reviewed, not run (2026-12-01). This file is
-- never loaded: the preset sits in a stand-in table only so the compile check covers it.
--
-- Edit 1, the order (line 17 at 18:38, when WaferCliffs was already in; biome i uses order[i + 1]):
--   old: Ambience.order = { "Surface", "BlossomValley", "CrystalFalls", "WaferCliffs" } -- top to bottom; biome i is order[i + 1]
--   new: Ambience.order = { "Surface", "BlossomValley", "CrystalFalls", "WaferCliffs", "GlowCircuit" } -- top to bottom; biome i is order[i + 1]
-- Edit 2, the preset: copy the lines between the stand-in table's braces (from `GlowCircuit = {` to its `},`) into
-- `Ambience.presets`, after the WaferCliffs entry's closing `},` and before the presets table's closing `}` (line 96
-- at 18:38). Then Dev.run("ambienceInstall").
--
-- With the wall fallback (Config.B04.wallFallback = true, a lighter wall #30487E): lower Ambient and OutdoorAmbient
-- in steps of 10 per channel, keeping the blue bias, until the ring-96 wall's light squares render 0.28 to 0.32 in
-- Oklab L (spec 22). Tuning order otherwise: 1. Ambient (vertical faces see only it), 2. Brightness (tops and the dig
-- floor), 3. ExposureCompensation last, and only with a new Neon chart run at the new value (spec 16, 21.5).

local presets = { -- stand-in, not part of the splice
	GlowCircuit = { -- from the vault's "Neon city", with the ambient far above its (40, 30, 60). Vertical faces see only the
		-- ambient, so the lift is there: the palette's wall (luminance 0.040) models at L 0.33 and its dark squares at 0.27,
		-- the dig floor (#1D2434, a decided colour) at 0.25, 0.10 from the wall (rule 3). The top light is low: at
		-- Brightness 1 it lifted the floor into the walls and made the deck's pale cap brighter than the Ring Reactor's
		-- rims. Exposure 0: the Neon chart was measured at 0, so its renders hold here. Bloom small and tight, so the rings
		-- keep their open middles. Not tuned in Studio yet (spec v002).
		lighting = {
			ClockTime = 12,
			GeographicLatitude = 23.5,
			Brightness = 0.15,
			Ambient = Color3.fromRGB(220, 234, 255),
			OutdoorAmbient = Color3.fromRGB(220, 234, 255),
			ColorShift_Top = Color3.fromRGB(110, 130, 180),
			ColorShift_Bottom = Color3.fromRGB(36, 54, 110),
			EnvironmentDiffuseScale = 0,
			EnvironmentSpecularScale = 0,
			ExposureCompensation = 0,
			GlobalShadows = false,
		},
		atmosphere = { Density = 0.28, Offset = 0, Color = Color3.fromRGB(64, 88, 148), Decay = Color3.fromRGB(36, 46, 100), Glare = 0, Haze = 1 },
		grade = { Brightness = 0, Contrast = 0.05, Saturation = 0.1, TintColor = Color3.fromRGB(232, 240, 255) },
		bloom = { Intensity = 0.5, Size = 14, Threshold = 1 },
	},
}

return presets
