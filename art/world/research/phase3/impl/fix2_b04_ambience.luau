-- research/phase3/impl/fix2_b04_ambience.luau, by fix-b04 (fix round 2, 2026-12-01): the GlowCircuit preset for
-- gen/BiomeAmbience.luau, answering review finding B04-08 ("the mood comes from dark material colours, not from light,
-- and the walls are evenly lit everywhere ... drop the general wall or ambient one step so the pools show, keeping the
-- darkest wall a tinted navy, never black"). Status: reviewed, not run (2026-12-01). This file is never loaded: the
-- preset sits in a stand-in table only so the compile check covers it.
--
-- One change against the preset in gen/BiomeAmbience.luau (the rest is copied unchanged):
--   lighting.Ambient and lighting.OutdoorAmbient (220, 234, 255) -> (198, 212, 240): one value step down, about 20
--   percent less light on every vertical face (they see only the ambient), the blue bias kept. Modelled (spec v002's
--   light model): the wall's light squares from Oklab L 0.33 to about 0.31, its dark squares about 0.28 (the shell now
--   has the soft tile, Config.B04.strongTile = false; with the strong one they were 0.27), still a tinted navy; the
--   facades 0.44 (strong tile, dark squares 0.35), the heroes' bodies 0.57. The dig floor (a top face) 0.25 -> 0.23,
--   the terrace tops (capTop) 0.33. The Neon parts do not change (Neon ignores the light), so every glow gains against
--   the walls, and Biome04's PointLights (range 18 to 30) show as pools: the Reactor's core, its second ring and its
--   top ring, the square fall's collector, the Screen Gate, the Drone Dock, the Signal Stack, an amber pool at the
--   arrival front and one at a tower's windows (9 of the biome's 10 lights, under the mobile cap of 12; the second
--   ring's, the fall's, the arrival's and the tower's are new, and the older ones are tighter and brighter).
--   The dig floor is a top face: it keeps Brightness x ColorShift_Top, so it darkens less than the walls and stays apart
--   from them (rule 3).
--
-- Where it goes: replace the `GlowCircuit = { ... },` entry of `Ambience.presets` in gen/BiomeAmbience.luau with the
-- lines between the stand-in table's braces below (from `GlowCircuit = {` to its `},`), then Dev.run("ambienceInstall").
-- With the wall fallback (Config.B04.wallFallback = true): tune Ambient as research/phase3/impl/b04_ambience.luau says.
-- Check on the built biome: bottom_raised_N and bottom_raised_W should show a cyan pool on the wall round the square
-- fall and round the Screen Gate; if the wall's dark squares render under Oklab L 0.22 (near black on a phone), go
-- back half a step (209, 223, 248).

local presets = { -- stand-in, not part of the splice
	GlowCircuit = { -- from the vault's "Neon city", with the ambient far above its (40, 30, 60). Vertical faces see only the
		-- ambient, so the lift is there; fix round 2 (B04-08) lowered it one step so the light pools show (the wall about
		-- L 0.31, its soft-tile dark squares 0.28; the dig floor, a top face, 0.23). The top light is low: at
		-- Brightness 1 it lifted the floor into the walls and made the deck's pale cap brighter than the Ring Reactor's
		-- rims. Exposure 0: the Neon chart was measured at 0, so its renders hold here. Bloom small and tight, so the rings
		-- keep their open middles.
		lighting = {
			ClockTime = 12,
			GeographicLatitude = 23.5,
			Brightness = 0.15,
			Ambient = Color3.fromRGB(198, 212, 240),
			OutdoorAmbient = Color3.fromRGB(198, 212, 240),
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
