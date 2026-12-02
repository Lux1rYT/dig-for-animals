-- The WaferCliffs ambience preset for gen/BiomeAmbience.luau, fix round 2 (fix-b03, 2026-12-01; review_p3 B03-05: the
-- lighting read flat and even, the ceiling as bright as the walls, the lights only as faint bloom spots).
-- Status: reviewed, not run (2026-12-01).
-- Compiled with loadstring("local Ambience = {} Ambience.presets = { " .. this text .. " }").
--
-- WHERE IT GOES: it replaces the whole `WaferCliffs = { ... },` entry inside `Ambience.presets` (BiomeAmbience.luau lines
-- 76-95 today); the order line does not change. Then Dev.run("ambienceInstall").
-- WHAT CHANGES (three values; everything else as before):
--   Ambient and OutdoorAmbient (236, 226, 212) -> (222, 210, 194): side faces and the ceiling's underside get only the
--     ambient, so the walls and the sponge go a step darker (with the darker ceiling colour in ConfigB03), and the new
--     warm lights (three in the candle flames, one in each hero, a SurfaceLight on each of the three chocolate pools)
--     and the Neon accents have room to show as pools of light instead of washing out.
--   Brightness 1 -> 1.15: the sun straight overhead lights only top faces, so the terrace tops, the cream lips and the
--     layers' lighter lips keep their light while the faces under them darken: every ledge reads as a step.
--   grade Contrast 0.08 -> 0.1: a little more separation between the lit tops and the faces.
-- If the captures read too dark or muddy, go back to Ambient (230, 219, 204) before touching anything else.

	WaferCliffs = { -- the vault's "Bright cartoon" under the underground rule: no global shadows, the sun straight overhead and a
		-- warm ambient that carries the cream walls, one step lower than round 1 so local lights and Neon read (fix round 2);
		-- thin caramel haze (a thick light haze would wash the far wall to cream); a little more bloom than Blossom Valley, so
		-- the hero's sunlit icing and the candle flames glow
		lighting = {
			ClockTime = 12,
			GeographicLatitude = 23.5,
			Brightness = 1.15,
			Ambient = Color3.fromRGB(222, 210, 194),
			OutdoorAmbient = Color3.fromRGB(222, 210, 194),
			ColorShift_Top = Color3.fromRGB(255, 240, 215),
			ColorShift_Bottom = Color3.fromRGB(70, 52, 40), -- warm: the sponge ceiling's underside stays sponge, not violet
			EnvironmentDiffuseScale = 0,
			EnvironmentSpecularScale = 0, -- no gloss ("no glossy realistic food")
			ExposureCompensation = 0,
			GlobalShadows = false,
		},
		atmosphere = { Density = 0.22, Offset = 0.05, Color = Color3.fromRGB(240, 214, 180), Decay = Color3.fromRGB(196, 140, 96), Glare = 0, Haze = 0.6 },
		grade = { Brightness = 0, Contrast = 0.1, Saturation = 0.05, TintColor = Color3.fromRGB(255, 250, 242) }, -- calmer than Blossom's 0.1: the walls and floors stay calm; the candy colours carry the saturation
		bloom = { Intensity = 0.6, Size = 28, Threshold = 1 }, -- under 1.0 only the sunlit tops and the Neon flames bloom; side faces get ambient only
	},
