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
--   start   seconds into the clip where it starts (optional; for clips whose attack comes late: never early)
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
	-- S4 (2026-12-10): the dig, drop and reveal sounds from the VFX chat's launch handover (2026-12-09; every id from a
	-- Creator Store search in Studio, all loaded; NOT AUDITIONED, loudness untested). Each crust the shovel smashes
	-- through (was Roblox_UI_Sweep; crusts pass fast, so a shorter cooldown):
	LayerBreak = { ids = { id(9118598469), id(9118598729), id(9114109952) }, volume = 0.5, pitch = { 0.9, 1.15 }, cooldown = 0.15, choke = true, bus = "SFX",
		source = "Creator Store, ProSoundEffects: Rock Hit Dirt Impact 15 / 20 (0.4 s), Dirt Impacts 2 (1.3 s)" },
	-- the shovel leaves the hand (the drop's show starts)
	Throw = { ids = { id(9126229255), id(9126283592) }, volume = 0.4, pitch = { 0.95, 1.08 }, cooldown = 0.3, choke = true, bus = "SFX",
		source = "Creator Store, ProSoundEffects: Whoosh By Fast Airy Swooshing Whipping Thuds 2; Wood Swish Ruler Whoosh 17" },
	-- the dig clip's hit: the floor's first crack (the floor break starts)
	FloorCrack = { ids = { id(9118616114) }, volume = 0.45, pitch = { 0.9, 1 }, cooldown = 0.5, bus = "SFX",
		source = "Creator Store, ProSoundEffects: Rock Impact Dirt Hard Muted Thuds 1" },
	-- the floor collapses as the shovel lands (crust 1 with the floor break): four played together
	FloorBreakImpact = { ids = { id(9118598279), id(9118597103) }, volume = 0.6, pitch = { 0.85, 0.95 }, cooldown = 0.5, bus = "SFX",
		source = "Creator Store, ProSoundEffects: Rock Hit Dirt Impact 14 / 3" },
	FloorBreakCrunch = { ids = { id(9118614718), id(9118612324) }, volume = 0.45, pitch = { 0.95, 1.05 }, cooldown = 0.5, choke = true, start = 0.18, bus = "SFX",
		source = "Creator Store, ProSoundEffects: Rock Impact 1 / Rock Impact 4" },
	FloorBreakDebris = { ids = { id(9118770617), id(9118690959) }, volume = 0.3, pitch = { 0.95, 1.05 }, cooldown = 0.5, choke = true, bus = "SFX",
		source = "Creator Store, ProSoundEffects: Sand Silt 2 / Rocks Movement 1" },
	FloorBreakBoom = { ids = { id(9119386959) }, volume = 0.4, pitch = { 0.9, 0.9 }, cooldown = 0.5, start = 0.2, bus = "SFX",
		source = "Creator Store, ProSoundEffects: Spacecraft Hull Buckle 7 (a deep soft boom)" },
	-- the stop: the shovel digs in (with Dig)
	Land = { ids = { id(9114109300), id(9118616114) }, volume = 0.55, pitch = { 0.9, 1 }, cooldown = 0.3, bus = "SFX",
		source = "Creator Store, ProSoundEffects: Dirt Impacts 1; Rock Impact Dirt Hard Muted Thuds 1" },
	-- the animal lands beside you after its ride home (was Dig)
	HomeThump = { ids = { id(9113225986), id(9126267420) }, volume = 0.5, pitch = { 0.85, 1 }, cooldown = 0.5, bus = "SFX",
		source = "Creator Store, ProSoundEffects: Axe Impact Giant Thuddy Hits On Wood Floor 5; Wood Hit Giant Wood Beam Dull Thuds 1" },
	-- rare stings at the reveal move's impact beat, one per rarity, louder and longer as the rarity climbs (no jitter)
	RareLegendary = { ids = { id(1839997938) }, volume = 0.5, pitch = { 1, 1 }, cooldown = 1, start = 0.18, bus = "SFX",
		source = "Creator Store, APMOfficial: Correct Answer 3 (Game Show Toolkit)" },
	RareMythic = { ids = { id(1844539433) }, volume = 0.55, pitch = { 1, 1 }, cooldown = 1, start = 0.33, bus = "SFX",
		source = "Creator Store, APMOfficial: Orchestral Hits" },
	RareSecret = { ids = { id(1844645996) }, volume = 0.6, pitch = { 1, 1 }, cooldown = 1, start = 0.85, bus = "SFX",
		source = "Creator Store, APMOfficial: Orchestral Sweep To A Hit" },
	RareDivine = { ids = { id(1846902441) }, volume = 0.65, pitch = { 1, 1 }, cooldown = 1, start = 0.1, bus = "SFX",
		source = "Creator Store, APMOfficial: Drama Sting 7" },
	RareCelestial = { ids = { id(9039598193) }, volume = 0.7, pitch = { 1, 1 }, cooldown = 1, start = 0.15, bus = "SFX",
		source = "Creator Store, APMOfficial: Ad Mortem (sting a)" },
	RareCelestialBoom = { ids = { id(9119387133) }, volume = 0.5, pitch = { 0.85, 0.85 }, cooldown = 1, start = 0.83, bus = "SFX",
		source = "Creator Store, ProSoundEffects: Spacecraft Hull Buckle 8 (a deep boom)" },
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
	-- S4: the GUI chat's UI sound list (2026-12-09, its first picks; loaded in Studio, NOT AUDITIONED). The GUI's
	-- Kit.sound slots play these through Main.client's Kit.setSoundPlayer.
	UiOpen = { ids = { id(15675012262) }, volume = 0.4, pitch = { 0.97, 1.03 }, cooldown = 0.2, bus = "UI",
		source = "Creator Store, Roblox: Roblox_UI_Whoosh_04" },
	UiClose = { ids = { id(15675081158) }, volume = 0.35, pitch = { 0.97, 1.03 }, cooldown = 0.2, bus = "UI",
		source = "Creator Store, Roblox: Roblox_UI_Cute_Goodbye" },
	Banner = { ids = { id(15675046931) }, volume = 0.45, pitch = { 1, 1 }, cooldown = 1, bus = "UI",
		source = "Creator Store, Roblox: Roblox_UI_Sweep" },
	GuideDone = { ids = { id(9113849731) }, volume = 0.4, pitch = { 1.05, 1.05 }, cooldown = 0.3, bus = "UI",
		source = "Creator Store, ProSoundEffects: Coin Throws 2 (the list's second pick: its first, Whistle_Low, is Miss)" },
	GuideEnd = { ids = { id(9038514384) }, volume = 0.5, pitch = { 1, 1 }, cooldown = 2, bus = "UI",
		source = "Creator Store, APMOfficial: Halfway to Rio (sting b) (the list's second pick: its first is RareReveal's)" },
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
