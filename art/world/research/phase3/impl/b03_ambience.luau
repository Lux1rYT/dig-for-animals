-- The WaferCliffs ambience preset for gen/BiomeAmbience.luau (impl-b03, 2026-12-01), from
-- research/phase3/b03_wafer_cliffs_spec_v002.md section 12. Status: reviewed, not run (2026-12-01).
-- Compiled with loadstring("local Ambience = {} Ambience.presets = { " .. this text .. " }").
--
-- WHERE IT GOES: inside `Ambience.presets = { ... }`, after the CrystalFalls preset (today it closes at line 75) and
-- before the table's closing brace; the entry below is already indented one tab, as the other presets are.
-- THE ORDER LINE CHANGES WITH IT (BiomeAmbience.luau line 17; biome i uses order[i + 1], so without this entry
-- Tools.apply(nil) errors below band -272 and play shows CrystalFalls in biome 3):
--   old: Ambience.order = { "Surface", "BlossomValley", "CrystalFalls" } -- top to bottom; biome i is order[i + 1]
--   new: Ambience.order = { "Surface", "BlossomValley", "CrystalFalls", "WaferCliffs" } -- top to bottom; biome i is order[i + 1]
-- ("GlowCircuit" follows with biome 4.) Then Dev.run("ambienceInstall").
-- Check the landing shot (b03_landing_N) for bloom on the plateau's sunlit top: the fallback is bloom Threshold 1.1.

	WaferCliffs = { -- the vault's "Bright cartoon" under the underground rule: no global shadows, the sun straight overhead and a
		-- high warm ambient that carries the cream walls; thin caramel haze (a thick light haze would wash the far wall to
		-- cream); a little more bloom than Blossom Valley, so the hero's sunlit icing and the candle flames glow
		lighting = {
			ClockTime = 12,
			GeographicLatitude = 23.5,
			Brightness = 1,
			Ambient = Color3.fromRGB(236, 226, 212),
			OutdoorAmbient = Color3.fromRGB(236, 226, 212),
			ColorShift_Top = Color3.fromRGB(255, 240, 215),
			ColorShift_Bottom = Color3.fromRGB(70, 52, 40), -- warm: the sponge ceiling's underside stays sponge, not violet
			EnvironmentDiffuseScale = 0,
			EnvironmentSpecularScale = 0, -- no gloss ("no glossy realistic food")
			ExposureCompensation = 0,
			GlobalShadows = false,
		},
		atmosphere = { Density = 0.22, Offset = 0.05, Color = Color3.fromRGB(240, 214, 180), Decay = Color3.fromRGB(196, 140, 96), Glare = 0, Haze = 0.6 },
		grade = { Brightness = 0, Contrast = 0.08, Saturation = 0.05, TintColor = Color3.fromRGB(255, 250, 242) }, -- calmer than Blossom's 0.1: the floor and props stay calm
		bloom = { Intensity = 0.6, Size = 28, Threshold = 1 }, -- under 1.0 only the sunlit tops and the Neon flames bloom; side faces get ambient only
	},
