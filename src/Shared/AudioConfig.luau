--!strict
-- Dig for Animals: AudioConfig (the audio manifest)
-- Install: ReplicatedStorage/Game/AudioConfig (ModuleScript)
--
-- Every sound id in the game, with where it came from. Every id below came
-- back from a Creator Store search in Studio on 2026-11-25 (lihfolk-sfx rule:
-- never invent an id). Sources: creator "Roblox" (Roblox's own UI set),
-- "ProSoundEffects" (Pro Sound Effects partner uploads, "Courtesy of Pro Sound
-- Effects") and "APMOfficial" (APM Music partner). No community uploads.
-- NOT AUDITIONED: Claude cannot listen. Max should play each one in the
-- Toolbox and swap any that sound wrong. Loudness is untested.
--   ids     round-robin takes; volume; pitch range (jitter); cooldown seconds;
--   choke   a new play stops the last one (for sounds longer than their repeat rate)
--   bus     "SFX" | "UI" | "Music"
-- Status: run in Studio (Phase 3: every id loads, checked again 2026-11-26); not auditioned.

local AudioConfig = {}

local function id(n: number): string
	return `rbxassetid://{n}`
end

AudioConfig.Sounds = {
	Dig = { ids = { id(9114083746), id(9114083260) }, volume = 0.35, pitch = { 1.1, 1.35 }, cooldown = 0.2, choke = true, bus = "SFX",
		source = "Creator Store, ProSoundEffects: Dirt Dig Dirt Throws From Shovel 12 / 1 (SFX)" },
	DenStop = { ids = { id(15675085146) }, volume = 0.5, pitch = { 1, 1 }, cooldown = 0.3, bus = "SFX",
		source = "Creator Store, Roblox: Roblox_UI_Indicator" },
	RingStart = { ids = { id(15675028888) }, volume = 0.35, pitch = { 1, 1 }, cooldown = 0.2, bus = "SFX",
		source = "Creator Store, Roblox: Roblox_UI_Whoosh_02" },
	Catch = { ids = { id(15675055424) }, volume = 0.6, pitch = { 1, 1 }, cooldown = 0.1, bus = "SFX",
		source = "Creator Store, Roblox: Roblox_UI_Cute_Pop" },
	Miss = { ids = { id(15675062723) }, volume = 0.45, pitch = { 1, 1 }, cooldown = 0.3, bus = "SFX",
		source = "Creator Store, Roblox: Roblox_UI_Whistle_Low" },
	RareReveal = { ids = { id(15675043410) }, volume = 0.6, pitch = { 1, 1 }, cooldown = 0.5, bus = "SFX",
		source = "Creator Store, Roblox: Roblox_UI_Tonal_Stinger" },
	LayerBreak = { ids = { id(15675046931) }, volume = 0.55, pitch = { 1, 1 }, cooldown = 0.5, bus = "SFX",
		source = "Creator Store, Roblox: Roblox_UI_Sweep" },
	LayerRumble = { ids = { id(9125869797) }, volume = 0.3, pitch = { 0.8, 0.9 }, cooldown = 0.5, choke = true, bus = "SFX",
		source = "Creator Store, ProSoundEffects: Rock Drops Smashes Impacts Hits Some Rocking 7 (SFX)" },
	Smash = { ids = { id(9125869797), id(9118587494) }, volume = 0.4, pitch = { 1.05, 1.3 }, cooldown = 0.15, choke = true, bus = "SFX",
		source = "Creator Store, ProSoundEffects: Rock Drops Smashes Impacts Hits 7; Rock Drop On Concrete Drops Breaks 2 (SFX)" },
	-- Every 12th smash cracks the boulder (GameConfig.Smash.hitsToCrack): a lower, heavier take of the same rock drop.
	SmashCrack = { ids = { id(9118587494) }, volume = 0.6, pitch = { 0.8, 0.9 }, cooldown = 0.5, bus = "SFX",
		source = "Creator Store, ProSoundEffects: Rock Drop On Concrete Drops Breaks 2 (SFX), the take Smash already uses" },
	Winch = { ids = { id(9114416778) }, volume = 0.4, pitch = { 1, 1 }, cooldown = 1, choke = true, bus = "SFX",
		source = "Creator Store, ProSoundEffects: Film Synchronizer 61 (SFX) - a whirring crank, stands in for the winch" },
	Rebirth = { ids = { id(9038514384) }, volume = 0.6, pitch = { 1, 1 }, cooldown = 2, bus = "SFX",
		source = "Creator Store, APMOfficial: Halfway to Rio (sting b), courtesy of APM Music" },
	Click = { ids = { id(15675059323) }, volume = 0.4, pitch = { 0.97, 1.03 }, cooldown = 0.05, bus = "UI",
		source = "Creator Store, Roblox: Roblox_UI_Bright_Click" },
	Bought = { ids = { id(15675055424) }, volume = 0.5, pitch = { 1.15, 1.15 }, cooldown = 0.1, bus = "UI",
		source = "Creator Store, Roblox: Roblox_UI_Cute_Pop (pitched up)" },
	Refused = { ids = { id(15675075163) }, volume = 0.4, pitch = { 1, 1 }, cooldown = 0.2, bus = "UI",
		source = "Creator Store, Roblox: Roblox_UI_Delete" },
}

-- A quiet bed on the surface (Roblox's own loop). Off while diving.
AudioConfig.Music = {
	id = id(15675051846),
	volume = 0.12,
	source = "Creator Store, Roblox: Roblox_UI_Loop_Guitar_Acoustic",
}

AudioConfig.Buses = { Master = 1, SFX = 0.9, UI = 0.7, Music = 0.6 }
AudioConfig.MaxVoices = 16

return AudioConfig
