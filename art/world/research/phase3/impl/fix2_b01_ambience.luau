-- The BlossomValley ambience preset for gen/BiomeAmbience.luau (fix-b01, fix round 2, 2026-12-01), for the cp3 review's
-- B01-05 (the warm peach haze had turned into a dusty rose-mauve) and XB-03 (the top floor's level view was lost in
-- haze: the far wall and its silhouettes flattened into one mauve band, the tree 1.6:1 against it).
-- Status: reviewed, not run (2026-12-01). Compiled with
-- loadstring("local Ambience = {} Ambience.presets = { " .. this text .. " }").
--
-- WHERE IT GOES: it replaces the whole `BlossomValley = { ... },` entry inside `Ambience.presets = { ... }` (today
-- lines 38 to 55 of gen/BiomeAmbience.luau); the entry below is already indented one tab, as the other presets are.
-- Ambience.order does not change. Then Dev.run("ambienceInstall").
--
-- What changes against today's preset, and why:
--   atmosphere.Density 0.3 -> 0.15 and Haze 1.2 -> 0.6: half the haze (XB-03), so the backdrop's three rows of
--     silhouettes and the tree's crown keep their contrast from the top floor; Offset 0.15 -> 0.1.
--   atmosphere.Color (255, 222, 190) -> (255, 214, 172) and Decay (226, 160, 150) -> (236, 174, 140): warm peach-gold
--     air; the rose decay pulled the far wall to mauve (B01-05).
--   lighting.ColorShift_Bottom (60, 40, 80) -> (84, 58, 44): faces turned away from the sun (the ceiling's underside, the
--     canopies' undersides) took a violet shift, which made the ceiling read dusty mauve; now a warm shift of about the
--     same strength, so the warm peach ceiling (ConfigB01 colors.ceiling) reads peach.
--   lighting.Ambient and OutdoorAmbient (232, 214, 208) -> (236, 216, 202): a touch warmer.
--   grade.Saturation 0.1 -> 0.15, Contrast 0.05 -> 0.08, TintColor (255, 250, 244) -> (255, 248, 238): round 1's frames
--     were 15 to 20% less saturated than CP2's; the saturated blossoms carry the rest (ConfigB01 colours).
--   Unchanged: the underground rule (ClockTime 12 at GeographicLatitude 23.5, GlobalShadows off), Brightness 0.9, the
--     environment scales, exposure and bloom.
-- Check on the re-shoot: b01_top_level_S (the crown against the backdrop, the plum front row of silhouettes on the
-- horizon), b01_landing_N (the far wall warm, not mauve), b01_bottom_raised_S (the ceiling peach). If the far wall
-- still washes out, the next step is Density 0.12; if the ceiling reads orange, ColorShift_Bottom (70, 50, 46).

	BlossomValley = { -- from "Golden hour", softened: warm ambient so nothing goes dark, a thin golden haze, no shadows
		lighting = {
			ClockTime = 12,
			GeographicLatitude = 23.5,
			Brightness = 0.9,
			Ambient = Color3.fromRGB(236, 216, 202),
			OutdoorAmbient = Color3.fromRGB(236, 216, 202),
			ColorShift_Top = Color3.fromRGB(255, 232, 196),
			ColorShift_Bottom = Color3.fromRGB(84, 58, 44), -- warm: the ceiling's underside stays peach, not mauve
			EnvironmentDiffuseScale = 0,
			EnvironmentSpecularScale = 0,
			ExposureCompensation = 0,
			GlobalShadows = false,
		},
		atmosphere = { Density = 0.15, Offset = 0.1, Color = Color3.fromRGB(255, 214, 172), Decay = Color3.fromRGB(236, 174, 140), Glare = 0, Haze = 0.6 }, -- half round 1's haze, peach-gold (XB-03, B01-05)
		grade = { Brightness = 0, Contrast = 0.08, Saturation = 0.15, TintColor = Color3.fromRGB(255, 248, 238) },
		bloom = { Intensity = 0.6, Size = 28, Threshold = 1.1 },
	},
