--!strict
-- Dig for Animals: SkyLight (shared data, read by the client's AmbienceController)
-- Install: ReplicatedStorage/Game/SkyLight (ModuleScript)
--
-- The hub's light and the sky events' looks (Max, 2026-12-05: "Make it to day only and when the weather events happen
-- the lighting changes based on what event it is."). Written by the lighting session; old and new values, captures
-- and the reasons are in the vault note "Dig for Animals - Lighting (new world)".
--   dayOnly       true: the surface keeps the Surface preset's own ClockTime (the world's BiomeAmbience) all day and
--                 night; the sky clock still schedules the events (GameConfig.Sky, SkyEvents). false: the D2 stand-in,
--                 where the surface's ClockTime follows the sky clock (GameConfig.Sky.standInLight).
--   fadeSeconds   an event's look blends in over this many seconds after it starts and out before it ends
--   sky           a Sky the client makes in Lighting when the place has none (Roblox's own textures, no upload), so
--                 the night events show stars and the moon; a Sky the place already has is left as it is
--   events        one look per GameConfig.SkyEvents id: values laid over the Surface preset at the surface only (the
--                 biomes keep their own light, the shared sky design). Groups and keys as in BiomeAmbience:
--                 lighting (Lighting), atmosphere (Atmosphere), grade (ColorCorrection), bloom (Bloom). A key left out
--                 keeps the Surface value. Night events use a ClockTime above 13.5 (24 is midnight) so the fade runs
--                 the sun forward through a sunset, not backwards through the morning.
--   flash         optional lightning: every `every` seconds (a random time in the range), ExposureCompensation jumps
--                 by `exposure` and falls back over `seconds`
-- Event looks are lighting only; rain, snow, embers, aurora ribbons and lightning bolts are effects for the VFX chat.
-- Status: run in Studio 2026-12-05 (play solo, dev place): dayOnly holds the surface in daytime, every event look in
-- events shows and fades over fadeSeconds, Thunderstorm's flash runs. Max's verdict on the looks: not given yet.

local C = Color3.fromRGB

local SkyLight = {}

SkyLight.dayOnly = true
SkyLight.fadeSeconds = 5

SkyLight.sky = {
	StarCount = 3000,
	CelestialBodiesShown = true,
	MoonAngularSize = 14,
	SunAngularSize = 18,
}

SkyLight.events = {
	MudRain = { -- grey rain clouds: overcast, soft shadows, brown-grey and calm
		lighting = { Brightness = 2, ExposureCompensation = -0.6, ColorShift_Top = C(200, 190, 175), OutdoorAmbient = C(185, 172, 158), Ambient = C(130, 120, 108), ShadowSoftness = 0.8 },
		atmosphere = { Density = 0.5, Offset = 0, Color = C(170, 160, 145), Decay = C(110, 95, 80), Haze = 1.8, Glare = 0 },
		grade = { Saturation = 0, Contrast = 0.05, TintColor = C(240, 230, 215) },
		bloom = { Intensity = 0.3, Threshold = 1.6 },
	},
	Blizzard = { -- pale snow sky: bright white-blue haze, cold
		lighting = { Brightness = 2.4, ColorShift_Top = C(225, 240, 255), OutdoorAmbient = C(200, 215, 240), Ambient = C(160, 175, 205), ShadowSoftness = 0.6 },
		atmosphere = { Density = 0.55, Offset = 0, Color = C(235, 242, 255), Decay = C(190, 212, 245), Haze = 2.8, Glare = 0 },
		grade = { Brightness = 0.03, Saturation = 0, Contrast = 0.05, TintColor = C(235, 245, 255) },
		bloom = { Intensity = 0.6, Size = 30, Threshold = 1.2 },
	},
	GoldenHour = { -- a long golden sunset: low warm sun, gold haze and glare
		lighting = { ClockTime = 17.4, Brightness = 2.8, ColorShift_Top = C(255, 190, 110), OutdoorAmbient = C(190, 160, 140), Ambient = C(130, 110, 100) },
		atmosphere = { Density = 0.3, Offset = 0.1, Color = C(255, 210, 150), Decay = C(230, 140, 90), Haze = 0.6, Glare = 0.8 },
		grade = { Saturation = 0.3, Contrast = 0.12, TintColor = C(255, 232, 190) },
		bloom = { Intensity = 0.6, Size = 30, Threshold = 1.1 },
	},
	LavaMoon = { -- red night sky
		lighting = { ClockTime = 24, Brightness = 1.4, ColorShift_Top = C(255, 130, 90), OutdoorAmbient = C(150, 88, 80), Ambient = C(100, 58, 54) },
		atmosphere = { Density = 0.4, Offset = 0.1, Color = C(200, 60, 40), Decay = C(110, 20, 20), Haze = 0.9, Glare = 0 },
		grade = { Saturation = 0.15, Contrast = 0.15, TintColor = C(255, 230, 220) },
		bloom = { Intensity = 0.8, Size = 28, Threshold = 1 },
	},
	ToxicFog = { -- sickly green sky and haze
		lighting = { Brightness = 1.8, ColorShift_Top = C(200, 255, 140), OutdoorAmbient = C(140, 170, 100), Ambient = C(100, 120, 70) },
		atmosphere = { Density = 0.5, Offset = 0, Color = C(160, 220, 90), Decay = C(90, 140, 40), Haze = 1.8, Glare = 0 },
		grade = { Saturation = 0.1, Contrast = 0.08, TintColor = C(225, 255, 200) },
		bloom = { Intensity = 0.5, Threshold = 1.2 },
	},
	Aurora = { -- green and pink night (the ribbons themselves are an effect)
		lighting = { ClockTime = 23, Brightness = 1.3, ColorShift_Top = C(160, 255, 220), OutdoorAmbient = C(92, 118, 172), Ambient = C(64, 80, 125) },
		atmosphere = { Density = 0.26, Offset = 0.25, Color = C(80, 190, 170), Decay = C(170, 60, 190), Haze = 0.4, Glare = 0 },
		grade = { Saturation = 0.25, Contrast = 0.1, TintColor = C(235, 245, 255) },
		bloom = { Intensity = 0.8, Size = 28, Threshold = 1 },
	},
	Thunderstorm = { -- dark purple clouds with lightning flashes
		lighting = { Brightness = 2, ExposureCompensation = -1.2, ColorShift_Top = C(180, 170, 230), OutdoorAmbient = C(170, 150, 220), Ambient = C(110, 95, 150), ShadowSoftness = 0.8 },
		atmosphere = { Density = 0.5, Offset = 0, Color = C(120, 95, 170), Decay = C(60, 40, 110), Haze = 2, Glare = 0 },
		grade = { Saturation = 0.05, Contrast = 0.15, TintColor = C(225, 212, 255) },
		bloom = { Intensity = 0.7, Threshold = 1 },
		flash = { every = { 4, 9 }, seconds = 0.35, exposure = 1.6 },
	},
	Starlight = { -- a crisp, bright starry night
		lighting = { ClockTime = 24, Brightness = 1.8, ColorShift_Top = C(200, 220, 255), OutdoorAmbient = C(120, 140, 200), Ambient = C(80, 95, 145) },
		atmosphere = { Density = 0.18, Offset = 0.3, Color = C(110, 140, 220), Decay = C(50, 70, 150), Haze = 0, Glare = 0 },
		grade = { Saturation = 0.2, Contrast = 0.12, TintColor = C(240, 248, 255) },
		bloom = { Intensity = 0.8, Size = 28, Threshold = 1 },
	},
	Eclipse = { -- the day goes dim, cold and grey, a halo round the sun
		lighting = { Brightness = 1.6, ExposureCompensation = -1.4, ColorShift_Top = C(200, 190, 255), OutdoorAmbient = C(150, 135, 200), Ambient = C(100, 85, 140) },
		atmosphere = { Density = 0.3, Offset = 0.2, Color = C(70, 60, 110), Decay = C(20, 15, 40), Haze = 0.3, Glare = 1.5 },
		grade = { Saturation = -0.2, Contrast = 0.2, TintColor = C(225, 215, 255) },
		bloom = { Intensity = 0.9, Size = 40, Threshold = 0.9 },
	},
	RainbowSky = { -- a rainbow after rain: the brightest, cleanest, most colourful day
		lighting = { Brightness = 3.2, ColorShift_Top = C(255, 250, 240), OutdoorAmbient = C(170, 175, 195) },
		atmosphere = { Density = 0.18, Offset = 0.3, Color = C(170, 215, 255), Decay = C(120, 170, 255), Haze = 0, Glare = 0 },
		grade = { Brightness = 0.02, Saturation = 0.4, Contrast = 0.12, TintColor = C(255, 255, 255) },
		bloom = { Intensity = 0.5, Threshold = 1.3 },
	},
	MeteorShower = { -- a deep violet night (the shooting stars are an effect)
		lighting = { ClockTime = 23.5, Brightness = 1.3, ColorShift_Top = C(190, 160, 255), OutdoorAmbient = C(100, 90, 170), Ambient = C(70, 60, 125) },
		atmosphere = { Density = 0.22, Offset = 0.25, Color = C(120, 90, 210), Decay = C(60, 30, 130), Haze = 0.2, Glare = 0 },
		grade = { Saturation = 0.25, Contrast = 0.12, TintColor = C(240, 230, 255) },
		bloom = { Intensity = 0.8, Size = 28, Threshold = 1 },
	},
}

return SkyLight
