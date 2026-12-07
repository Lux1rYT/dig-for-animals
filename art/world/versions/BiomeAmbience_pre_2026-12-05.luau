--!strict
-- BiomeAmbience: the look of the air in every part of the world, as data (WORLD_BRIEF section 10). One preset for
-- the surface and one per biome: Lighting, Atmosphere, ColorCorrection and Bloom values. The preview LocalScript
-- (BiomeAmbiencePreview) blends from one preset to the next by camera depth across each transition band; the
-- scripting session can replace that script and keep this table.
-- Sources: the vault's "Stylized Lighting Recipes" (Bright cartoon, Golden hour, Crystal cave) as starting points,
-- then tuned by eye in Studio on the built biomes (2026-11-30, desktop; not seen on a phone).
-- Underground rule (measured, CP2 report): the shells cast no shadows, so with GlobalShadows on, everything that
-- does cast one on the surface (the Dig Tower, stalls, trees) throws its shadow down through every biome. So every
-- biome preset turns GlobalShadows off, puts the sun straight overhead (ClockTime 12 at GeographicLatitude 23.5)
-- and lets Ambient carry the walls: tops are lit, walls are even all round the ring, and a phone without shadows
-- shows the same picture as a desktop.
-- Fields left out of a preset keep the value of the preset above it.

local Ambience = {}

Ambience.order = { "Surface", "BlossomValley", "CrystalFalls", "WaferCliffs", "GlowCircuit" } -- top to bottom; biome i is order[i + 1]

Ambience.presets = {
	Surface = { -- the vault's "Bright cartoon"
		lighting = {
			ClockTime = 13.5,
			GeographicLatitude = 41.7,
			Brightness = 2.5,
			Ambient = Color3.fromRGB(110, 110, 125),
			OutdoorAmbient = Color3.fromRGB(150, 150, 160),
			ColorShift_Top = Color3.fromRGB(255, 240, 215),
			ColorShift_Bottom = Color3.fromRGB(0, 0, 0),
			EnvironmentDiffuseScale = 0.3,
			EnvironmentSpecularScale = 0,
			ExposureCompensation = 0,
			GlobalShadows = true,
		},
		atmosphere = { Density = 0.25, Offset = 0.1, Color = Color3.fromRGB(200, 225, 255), Decay = Color3.fromRGB(120, 160, 210), Glare = 0, Haze = 0.5 },
		grade = { Brightness = 0.02, Contrast = 0.08, Saturation = 0.15, TintColor = Color3.fromRGB(255, 255, 255) },
		bloom = { Intensity = 0.5, Size = 24, Threshold = 1.2 },
	},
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
	CrystalFalls = { -- tuned by eye on the built biome (2026-11-30): dark and cool, never gloomy. The walls stay dark
		-- because their colours are dark; the ambient light is high and near neutral so the pastel crystals keep their
		-- colours; the glow comes from Neon water and crystals.
		lighting = {
			ClockTime = 12,
			GeographicLatitude = 23.5,
			Brightness = 0.8,
			Ambient = Color3.fromRGB(150, 168, 188),
			OutdoorAmbient = Color3.fromRGB(150, 168, 188),
			ColorShift_Top = Color3.fromRGB(150, 220, 255),
			ColorShift_Bottom = Color3.fromRGB(40, 30, 80),
			EnvironmentDiffuseScale = 0,
			EnvironmentSpecularScale = 0,
			ExposureCompensation = 0.2,
			GlobalShadows = false,
		},
		atmosphere = { Density = 0.32, Offset = 0, Color = Color3.fromRGB(110, 160, 180), Decay = Color3.fromRGB(60, 60, 120), Glare = 0, Haze = 1 },
		grade = { Brightness = 0, Contrast = 0.1, Saturation = 0.2, TintColor = Color3.fromRGB(236, 246, 255) },
		bloom = { Intensity = 0.8, Size = 30, Threshold = 1 },
	},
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

return Ambience
