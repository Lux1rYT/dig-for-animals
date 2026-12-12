--!strict
-- Dig for Animals: Sfx (client)
-- Install: StarterPlayerScripts/Client/Controllers/Sfx (ModuleScript)
--
-- Plays the sounds named in AudioConfig, on the client only (lihfolk-sfx:
-- cosmetic sounds are local). Your own actions play 2D, so the camera's
-- distance never quiets them. Round-robin takes, small pitch jitter, a
-- cooldown per name, "choke" for long takes that repeat fast, a voice cap,
-- and SoundGroups so volume settings can work later.
-- Status: run in Studio (Phase 3: every sound loads, checked again 2026-11-26; the music pausing for a dive checked by property, not heard). Not auditioned; the voice cap and choke unchecked.

local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local AudioConfig = require(ReplicatedStorage:WaitForChild("Game"):WaitForChild("AudioConfig")) :: any

local Sfx = {}

local groups: { [string]: SoundGroup } = {}
local pools: { [string]: { Sound } } = {}
local nextTake: { [string]: number } = {}
local lastPlay: { [string]: number } = {}
local lastSound: { [string]: Sound } = {}
local live = 0
local rng = Random.new()
local music: Sound? = nil

-- pitch (optional) replaces the entry's jitter: the GUI's Kit.sound sends its own
function Sfx.play(name: string, volumeScale: number?, pitch: number?)
	local def = AudioConfig.Sounds[name]
	local pool = pools[name]
	if not def or not pool or #pool == 0 then
		return
	end
	local now = os.clock()
	if now - (lastPlay[name] or 0) < def.cooldown or live >= AudioConfig.MaxVoices then
		return
	end
	lastPlay[name] = now
	if def.choke and lastSound[name] then
		lastSound[name]:Stop()
	end
	local take = (nextTake[name] or 0) % #pool + 1
	nextTake[name] = take
	local sound = pool[take]
	sound.Volume = def.volume * (volumeScale or 1)
	sound.PlaybackSpeed = pitch or rng:NextNumber(def.pitch[1], def.pitch[2])
	sound.TimePosition = def.start or 0 -- S4: some clips' attack comes late (AudioConfig's start)
	sound:Play()
	lastSound[name] = sound
	live += 1
	task.delay(math.max(sound.TimeLength, 0.5), function()
		live = math.max(0, live - 1)
	end)
end

-- S3 (2026-12-07): the player's MUSIC and SOUNDS sliders (Settings, saved by the server as Setting_Music and
-- Setting_Sounds). `scale` 0..1 multiplies the bus's own level in AudioConfig.Buses. "Music" sets the Music bus,
-- "Sounds" every other bus (digs, catches and buttons).
local scales: { [string]: number } = {}
local function applyScales()
	for name, group in groups do
		local key = if name == "Music" then "Music" else "Sounds"
		group.Volume = (AudioConfig.Buses[name] or 1) * (scales[key] or 1)
	end
end
function Sfx.setVolume(which: string, scale: number)
	if (which ~= "Music" and which ~= "Sounds") or type(scale) ~= "number" or scale ~= scale then
		return
	end
	scales[which] = math.clamp(scale, 0, 1)
	applyScales()
end

-- Surface music on or off (off while diving, so the dig sounds carry the dive).
function Sfx.music(on: boolean)
	if music then
		if on and not music.IsPlaying then
			music:Play()
		elseif not on and music.IsPlaying then
			music:Pause()
		end
	end
end

function Sfx.Start()
	for name, level in AudioConfig.Buses do
		local group = Instance.new("SoundGroup")
		group.Name = name
		group.Volume = level
		group.Parent = SoundService
		groups[name] = group
	end
	applyScales() -- a slider moved before Start (the settings arrive with the profile)
	local preload = {}
	for name, def in AudioConfig.Sounds do
		pools[name] = {}
		for index, soundId in def.ids do
			local sound = Instance.new("Sound")
			sound.Name = `{name}{index}`
			sound.SoundId = soundId
			sound.SoundGroup = groups[def.bus] or groups.SFX
			sound.Parent = SoundService
			table.insert(pools[name], sound)
			table.insert(preload, sound)
		end
	end
	local bed = Instance.new("Sound")
	bed.Name = "MusicBed"
	bed.SoundId = AudioConfig.Music.id
	bed.Volume = AudioConfig.Music.volume
	bed.Looped = true
	bed.SoundGroup = groups.Music
	bed.Parent = SoundService
	music = bed
	table.insert(preload, bed)
	task.spawn(function()
		pcall(function()
			ContentProvider:PreloadAsync(preload)
		end)
		bed:Play()
	end)
end

return Sfx
