--!strict
-- BiomeAmbience: the look of the air in every part of the world, as data (WORLD_BRIEF section 10). One preset for
-- the surface and one per biome: Lighting, Atmosphere, ColorCorrection and Bloom values. The preview LocalScript
-- (BiomeAmbiencePreview) blends from one preset to the next by camera depth across each transition band; the
-- scripting session can replace that script and keep this table.
-- Sources: the vault's "Stylized Lighting Recipes" (Bright cartoon, Golden hour, Crystal cave) as starting points,
-- then tuned by eye in Studio on the built biomes (2026-11-30, desktop; not seen on a phone).
-- Retuned 2026-12-05: all five presets were replaced with the lighting session's values ("better lighting that
-- matches the map"; Max picked them from before/after shots in build/DigForAnimalsDev-World.rbxl, with day-only
-- light at the hub; the sky-event looks are game code, not this file). Source: the side-session note
-- lighting-presets-for-world-chat.md. The old values and the shots: vault note "Dig for Animals - Lighting (new
-- world)"; the old file: art/world/versions/BiomeAmbience_pre_2026-12-05.luau. Surface gains ShadowSoftness 0.2
-- (AmbienceTools.apply and the preview copy every key). Under each preset, the notes marked "Before 2026-12-05"
-- describe the earlier tuning, kept for its reasons.
-- Underground rule (measured, CP2 report): the shells cast no shadows, so with GlobalShadows on, everything that
-- does cast one on the surface (the Dig Tower, stalls, trees) throws its shadow down through every biome. So every
-- biome preset turns GlobalShadows off, puts the sun straight overhead (ClockTime 12 at GeographicLatitude 23.5)
-- and lets Ambient carry the walls: tops are lit, walls are even all round the ring, and a phone without shadows
-- shows the same picture as a desktop. The 2026-12-05 retune keeps this rule.
-- Fields left out of a preset keep the value of the preset above it.
-- Status: the values ran in the dev place (the lighting session's before/after shots, 2026-12-05). This file is
-- reviewed but not compiled in Studio: a script check found that, outside comments, it equals the earlier module
-- (which ran) with the lighting session's preset block in place of the old one. Not run in the world place.

local Ambience = {}

Ambience.order = { "Surface", "BlossomValley", "CrystalFalls", "WaferCliffs", "GlowCircuit", "SudsySprings", "EmberCore", "UpsideOutback", "StarSide", "CheddarMoon", "VoidIsles" } -- top to bottom; biome i is order[i + 1]

Ambience.presets = {
	Surface = { -- retuned 2026-12-05 (day-only light at the hub). Before 2026-12-05: the vault's "Bright cartoon"
		lighting = {
			ClockTime = 13.5,
			GeographicLatitude = 41.7,
			Brightness = 3,
			Ambient = Color3.fromRGB(126, 122, 136),
			OutdoorAmbient = Color3.fromRGB(158, 156, 172),
			ColorShift_Top = Color3.fromRGB(255, 242, 222),
			ColorShift_Bottom = Color3.fromRGB(0, 0, 0),
			EnvironmentDiffuseScale = 0.2,
			EnvironmentSpecularScale = 0,
			ExposureCompensation = 0,
			GlobalShadows = true,
			ShadowSoftness = 0.2,
		},
		atmosphere = { Density = 0.22, Offset = 0.2, Color = Color3.fromRGB(180, 218, 255), Decay = Color3.fromRGB(92, 140, 215), Glare = 0, Haze = 0 },
		grade = { Brightness = 0, Contrast = 0.12, Saturation = 0.25, TintColor = Color3.fromRGB(255, 255, 255) },
		bloom = { Intensity = 0.4, Size = 24, Threshold = 1.4 },
	},
	BlossomValley = { -- retuned 2026-12-05. Before 2026-12-05: from "Golden hour", softened: warm ambient so nothing goes
		-- dark, a thin golden haze, no shadows; ColorShift_Bottom (84, 58, 44) was warm so the ceiling's underside stayed
		-- peach, not mauve; the haze was 0.6, half round 1's, peach-gold (XB-03, B01-05)
		lighting = {
			ClockTime = 12,
			GeographicLatitude = 23.5,
			Brightness = 1.3,
			Ambient = Color3.fromRGB(214, 194, 196),
			OutdoorAmbient = Color3.fromRGB(214, 194, 196),
			ColorShift_Top = Color3.fromRGB(255, 236, 214),
			ColorShift_Bottom = Color3.fromRGB(96, 62, 62),
			EnvironmentDiffuseScale = 0,
			EnvironmentSpecularScale = 0,
			ExposureCompensation = 0,
			GlobalShadows = false,
		},
		atmosphere = { Density = 0.12, Offset = 0.1, Color = Color3.fromRGB(255, 212, 222), Decay = Color3.fromRGB(232, 160, 182), Glare = 0, Haze = 0.2 },
		grade = { Brightness = 0, Contrast = 0.14, Saturation = 0.22, TintColor = Color3.fromRGB(255, 250, 250) },
		bloom = { Intensity = 0.6, Size = 28, Threshold = 1.05 },
	},
	CrystalFalls = { -- retuned 2026-12-05. Before 2026-12-05: tuned by eye on the built biome (2026-11-30): dark and cool,
		-- never gloomy. The walls stay dark because their colours are dark; the ambient light is high and near neutral so
		-- the pastel crystals keep their colours; the glow comes from Neon water and crystals.
		lighting = {
			ClockTime = 12,
			GeographicLatitude = 23.5,
			Brightness = 1.0,
			Ambient = Color3.fromRGB(140, 160, 200),
			OutdoorAmbient = Color3.fromRGB(140, 160, 200),
			ColorShift_Top = Color3.fromRGB(170, 225, 255),
			ColorShift_Bottom = Color3.fromRGB(50, 34, 100),
			EnvironmentDiffuseScale = 0,
			EnvironmentSpecularScale = 0,
			ExposureCompensation = 0.25,
			GlobalShadows = false,
		},
		atmosphere = { Density = 0.3, Offset = 0, Color = Color3.fromRGB(90, 130, 200), Decay = Color3.fromRGB(70, 50, 140), Glare = 0, Haze = 0.8 },
		grade = { Brightness = 0, Contrast = 0.14, Saturation = 0.28, TintColor = Color3.fromRGB(236, 244, 255) },
		bloom = { Intensity = 1.0, Size = 32, Threshold = 0.95 },
	},
	WaferCliffs = { -- retuned 2026-12-05. Before 2026-12-05: the vault's "Bright cartoon" under the underground rule: no
		-- global shadows, the sun straight overhead and a warm ambient that carries the cream walls, one step lower than
		-- round 1 so local lights and Neon read (fix round 2); thin caramel haze (a thick light haze would wash the far
		-- wall to cream); a little more bloom than Blossom Valley, so the hero's sunlit icing and the candle flames glow.
		-- ColorShift_Bottom (70, 52, 40) was warm so the sponge ceiling's underside stayed sponge, not violet; the grade's
		-- Saturation 0.05 was calmer than Blossom's 0.1, so the walls and floors stayed calm and the candy colours carried it.
		lighting = {
			ClockTime = 12,
			GeographicLatitude = 23.5,
			Brightness = 1.4,
			Ambient = Color3.fromRGB(215, 200, 185),
			OutdoorAmbient = Color3.fromRGB(215, 200, 185),
			ColorShift_Top = Color3.fromRGB(255, 240, 220),
			ColorShift_Bottom = Color3.fromRGB(80, 56, 40),
			EnvironmentDiffuseScale = 0,
			EnvironmentSpecularScale = 0, -- no gloss ("no glossy realistic food")
			ExposureCompensation = 0,
			GlobalShadows = false,
		},
		atmosphere = { Density = 0.15, Offset = 0.05, Color = Color3.fromRGB(255, 228, 196), Decay = Color3.fromRGB(210, 150, 110), Glare = 0, Haze = 0.25 },
		grade = { Brightness = 0, Contrast = 0.14, Saturation = 0.18, TintColor = Color3.fromRGB(255, 252, 246) },
		bloom = { Intensity = 0.6, Size = 28, Threshold = 1 }, -- at 1.0 only the sunlit tops and the Neon flames bloom; side faces get ambient only
	},
	GlowCircuit = { -- retuned 2026-12-05. Before 2026-12-05: from the vault's "Neon city", with the ambient far above its
		-- (40, 30, 60). Vertical faces see only the ambient, so the lift is there; fix round 2 (B04-08) lowered it one step
		-- so the light pools show (the wall about L 0.31, its soft-tile dark squares 0.28; the dig floor, a top face, 0.23).
		-- The top light was low (Brightness 0.15): at Brightness 1 it lifted the floor into the walls and made the deck's
		-- pale cap brighter than the Ring Reactor's rims. Exposure was 0 because the Neon chart was measured at 0; the
		-- retune's 0.1 means the Neon renders in this biome are no longer exactly the measured ones. Bloom was small and
		-- tight (Size 14), so the rings kept their open middles.
		lighting = {
			ClockTime = 12,
			GeographicLatitude = 23.5,
			Brightness = 0.35,
			Ambient = Color3.fromRGB(138, 152, 204),
			OutdoorAmbient = Color3.fromRGB(138, 152, 204),
			ColorShift_Top = Color3.fromRGB(190, 200, 235),
			ColorShift_Bottom = Color3.fromRGB(70, 40, 130),
			EnvironmentDiffuseScale = 0,
			EnvironmentSpecularScale = 0,
			ExposureCompensation = 0.1,
			GlobalShadows = false,
		},
		atmosphere = { Density = 0.32, Offset = 0, Color = Color3.fromRGB(50, 80, 160), Decay = Color3.fromRGB(30, 30, 100), Glare = 0, Haze = 1 },
		grade = { Brightness = 0, Contrast = 0.16, Saturation = 0.25, TintColor = Color3.fromRGB(230, 240, 255) },
		bloom = { Intensity = 1.0, Size = 18, Threshold = 0.9 },
	},
	SudsySprings = { -- added 2026-12-05 (CP3b, spec v002 section 17): the vault's "Bright cartoon" under the underground
		-- rule, tuned into a steam bath. Vertical faces see only the cool white ambient, so the mint walls keep their colour;
		-- tops add the top light, and the bloom line (1.5) sits between the deck mint tops (1.38 by the light model) and the
		-- foam's (1.67): only the foam, the Neon skylights and the Neon bath bombs bloom. A near-black ColorShift_Bottom
		-- keeps the heap's undersides level with its sides. A thin pale-mint haze: the far walls stay mint. Contrast and
		-- saturation sit inside the 2026-12-05 family, lower than the bright biomes above it, so mint and white stay calm and
		-- the violet carries the colour. Not tuned in Studio yet (spec v002 22.7).
		lighting = {
			ClockTime = 12,
			GeographicLatitude = 23.5,
			Brightness = 1.1,
			Ambient = Color3.fromRGB(212, 226, 222),
			OutdoorAmbient = Color3.fromRGB(212, 226, 222),
			ColorShift_Top = Color3.fromRGB(240, 250, 255),
			ColorShift_Bottom = Color3.fromRGB(20, 28, 26),
			EnvironmentDiffuseScale = 0,
			EnvironmentSpecularScale = 0,
			ExposureCompensation = 0,
			GlobalShadows = false,
		},
		atmosphere = { Density = 0.18, Offset = 0.05, Color = Color3.fromRGB(226, 246, 238), Decay = Color3.fromRGB(160, 214, 196), Glare = 0, Haze = 0.5 },
		grade = { Brightness = 0, Contrast = 0.12, Saturation = 0.15, TintColor = Color3.fromRGB(248, 255, 252) },
		bloom = { Intensity = 0.5, Size = 24, Threshold = 1.5 }, -- only tops over 1.5 bloom: the foam's, and the Neon parts
	},
	EmberCore = { -- added 2026-12-07 (b06 spec v003 section 18): the underground rule in a foundry. Vertical faces see only
		-- the warm grey ambient, so the black wall, the ash-rock wall and the backdrop keep their own values (the ladder of
		-- spec 5.4); the top light is low (0.3) and ashy; an orange ColorShift_Bottom warms every underside (the ceiling,
		-- the crucible's belly, the bridge, the stalactites) with no shadows. Bloom at 1: the Neon parts bloom, no plain top
		-- reaches 1 by the light model. The grade (Contrast 0.05, Saturation 0.08) is a starting point under the family's
		-- 0.12 to 0.16 (critique v002 13): tune it at the first capture against Sudsy Springs above it. Not tuned in Studio.
		lighting = {
			ClockTime = 12,
			GeographicLatitude = 23.5,
			Brightness = 0.3,
			Ambient = Color3.fromRGB(222, 188, 168), -- fix round 1 (2026-12-07): warmer, was (234, 224, 218) (the council: muddy, ashen)
			OutdoorAmbient = Color3.fromRGB(222, 188, 168),
			ColorShift_Top = Color3.fromRGB(170, 140, 120),
			ColorShift_Bottom = Color3.fromRGB(255, 140, 60),
			EnvironmentDiffuseScale = 0,
			EnvironmentSpecularScale = 0,
			ExposureCompensation = 0,
			GlobalShadows = false,
		},
		-- fix round 1 (2026-12-07): thinner haze (Density 0.22 and Haze 0.2 washed the crucible and the far wall into brown) and the
		-- family's grade (was Contrast 0.05, Saturation 0.08, the flattest of the six), a touch warmer; bloom a little stronger
		atmosphere = { Density = 0.14, Offset = 0, Color = Color3.fromRGB(150, 70, 44), Decay = Color3.fromRGB(90, 40, 28), Glare = 0, Haze = 0.1 },
		grade = { Brightness = 0, Contrast = 0.15, Saturation = 0.22, TintColor = Color3.fromRGB(255, 244, 236) },
		bloom = { Intensity = 0.8, Size = 24, Threshold = 1 }, -- the Neon blooms; the Ember Line and the lava are plain colour
	},
	UpsideOutback = { -- added 2026-12-08 (b07 spec v002 section 18): the bible's "Sun below", under the underground rule.
		-- Vertical faces see only the warm neutral ambient, so the white cloud wall and the sky bands keep their own values;
		-- cloud tops get a cooler, softer top light; a warm ColorShift_Bottom lights every face that points down (the land
		-- overhead, the hung pieces' undersides), so the land reads sunlit from below. A thin pale-blue haze (lesson 5);
		-- the grade inside the family; bloom at 1.5 (Sudsy Springs' line): the Neon blooms, the cloud tops (about 1.58 by the
		-- light model) only softly. Not tuned in Studio: start with the Neon swatch row (spec v002 23.7).
		lighting = {
			ClockTime = 12,
			GeographicLatitude = 23.5,
			Brightness = 1.0,
			Ambient = Color3.fromRGB(222, 214, 204),
			OutdoorAmbient = Color3.fromRGB(222, 214, 204),
			ColorShift_Top = Color3.fromRGB(180, 200, 224),
			ColorShift_Bottom = Color3.fromRGB(255, 200, 140),
			EnvironmentDiffuseScale = 0,
			EnvironmentSpecularScale = 0,
			ExposureCompensation = 0,
			GlobalShadows = false,
		},
		atmosphere = { Density = 0.12, Offset = 0.05, Color = Color3.fromRGB(214, 232, 248), Decay = Color3.fromRGB(164, 200, 236), Glare = 0, Haze = 0.08 },
		grade = { Brightness = 0, Contrast = 0.14, Saturation = 0.2, TintColor = Color3.fromRGB(255, 252, 246) },
		bloom = { Intensity = 0.5, Size = 24, Threshold = 1.5 },
	},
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
	CheddarMoon = { -- added 2026-12-11 (b09 spec v002 section 18): the bible's "Moon day", made from Bright cartoon under the
		-- underground rule. Vertical faces see only Ambient, high and a little cool: the wall rendered about 0.78 (0.63 after
		-- fix 1's darker colours), the cream
		-- wedge 0.86, the painted deep blue 0.38 by the light model. A cool white top light (the small sun overhead, through
		-- the crust); a warm ColorShift_Bottom keeps the crust's underside golden (0.75), not grey. Clear air so the blue
		-- stays deep (lesson 5); the grade inside the family; bloom at 1.4: the Neon (lantern panes, windows, stars)
		-- blooms, the wedge's lit top (about 1.3 linear) does not. Not tuned in Studio: start with the swatch row (spec v002
		-- 23.6). Fix round 1 (2026-12-11, b09_fix1_changes_v001.md): Contrast 0.15 to 0.28, with the darker wall, so the
		-- wedge and the lit houses lift and the holes and the blue deepen; the air stays as it was (clear, the blue deep).
		-- Fix round 2 (b09_fix2_changes_v001.md): no change here. Contrast 0.28 also lifted the yellows (the fix 1 wall
		-- rendered 0.72 to 0.74, not 0.63); ConfigB09's colours are refitted at 0.28, so changing it would undo them.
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
		grade = { Brightness = 0, Contrast = 0.28, Saturation = 0.2, TintColor = Color3.fromRGB(255, 252, 244) },
		bloom = { Intensity = 0.6, Size = 24, Threshold = 1.4 },
	},
	VoidIsles = { -- added 2026-12-11 (b10 spec v002 section 18): the bible's deep violet void, made from Crystal cave under
		-- the underground rule. Vertical faces see only Ambient, mid and violet: the pale moonstone renders about 0.75, the
		-- rim 0.55, the sky bands 0.14 to 0.38 by the light model. A cool top light (moonlight); a violet ColorShift_Bottom
		-- for the undersides. Clear air so the void stays deep (lesson 5); the grade inside the family; bloom at 1.3: the
		-- Neon (stars, panes, pools) blooms, the stone's lit top does not. Not tuned in Studio: start with the swatch row
		-- (spec v002 23.6). Fix round 2 (2026-12-11, b10_fix2_changes_v001.md; backup
		-- art/world/versions/BiomeAmbience_pre_b10f2_2026-12-11.luau): the grade's Saturation 0.2 to 0.12 and its
		-- TintColor (240, 232, 255) to (246, 240, 255), a less violet grade so the lavender floor, the navy sky and the
		-- new warm (beacon red, lamp gold) and cool (cyan star) accents read apart; Ambient and the light kept (the
		-- values above hold).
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
		grade = { Brightness = 0, Contrast = 0.15, Saturation = 0.12, TintColor = Color3.fromRGB(246, 240, 255) },
		bloom = { Intensity = 0.8, Size = 24, Threshold = 1.3 },
	},
}

-- Seasons: looks laid over the Surface preset at the hub only (the biomes keep their own light), as SkyLight's event
-- looks are; a key left out keeps the Surface value. The season in force is the `Season` attribute of
-- ReplicatedStorage.WorldAmbience (nil: none), which XmasHub.set sets. The game's AmbienceController reads it (game
-- code's port; the world chat's hand-over asks for it), and a running sky event's look mixes over the season's.
-- Winter (Christmas update, live 2026-12-24; world chat 2026-12-12): Max's whole-bowl snow is near white, so the
-- day light comes down and cools (exposure -0.2, a lower warm sun), a soft cool haze sets the hills back, and bloom
-- starts lower so the Christmas set's Neon bulbs and star glow. The Snowfall event's look (SkyLight.events.Snowfall)
-- goes over it during the event. Status: tuned by eye in the world place over the snowed hub (2026-12-12, desktop).
Ambience.seasons = {
	Winter = {
		lighting = {
			ClockTime = 14.6,
			Brightness = 2.4,
			Ambient = Color3.fromRGB(136, 144, 168),
			OutdoorAmbient = Color3.fromRGB(162, 172, 198),
			ColorShift_Top = Color3.fromRGB(255, 228, 198),
			ExposureCompensation = -0.2,
			ShadowSoftness = 0.3,
		},
		atmosphere = { Density = 0.3, Offset = 0.15, Color = Color3.fromRGB(206, 220, 240), Decay = Color3.fromRGB(140, 160, 205), Glare = 0.15, Haze = 0.6 },
		grade = { Contrast = 0.14, Saturation = 0.18, TintColor = Color3.fromRGB(246, 249, 255) },
		bloom = { Intensity = 0.55, Size = 26, Threshold = 1.2 },
	},
}

return Ambience
