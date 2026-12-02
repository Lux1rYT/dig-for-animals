--!strict
-- Dig for Animals: RevealController (client)
-- Install: StarterPlayerScripts/Client/Controllers/RevealController (ModuleScript)
--
-- Plays the biome reveal (Max's decision of 2026-12-02, "Reveal camera"; art/world/research/phase3/reveal_spec_v001.md)
-- when the SERVER says so (Dive.Reveal, sent once per biome per profile: DiveService). The shot itself is the world
-- chat's: ReplicatedStorage.WorldReveal.BiomeRevealPlayer with its data (BiomeRevealData), which locks walking, hides
-- your floor while its camera passes under it, shows the biome's name, can be skipped and restores everything on every
-- way out. This module only decides when: DiveController asks it to play once the ride down has arrived.
-- Without the world's reveal it shows the biome's name as a banner instead.
-- Status: run in Studio 2026-12-02 (S1 play test in build/DigForAnimalsDev-World.rbxl, play solo: biome 1 mid-dig, biome 3 on arrival after a ride; the camera came back both times).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local World = require(script.Parent.World)

local RevealController = {}

local Data: any = nil
local Player: any = nil

-- Plays biome `index`'s reveal, the floor being `ownFloor`. Yields until it is over. Returns false if it could not
-- play (no world reveal, another one playing, no character); the caller then shows a banner.
function RevealController.Play(index: number, ownFloor: { Instance }): boolean
	if not Data or not Player then
		return false
	end
	local entry = nil
	for _, e in Data.biomes do
		if e.index == index then
			entry = e
		end
	end
	if not entry then
		return false
	end
	local ok, started = pcall(Player.play, entry, Data.params, ownFloor)
	if not ok then
		warn(`[RevealController] the reveal of biome {index} failed: {started}`)
		return false
	end
	if not started then
		return false
	end
	while Player.busy() do
		task.wait(0.05)
	end
	return true
end

-- The shot's length in seconds (what the server credits the lantern; GameConfig.Reveal.seconds should match).
function RevealController.Seconds(): number?
	if not Data then
		return nil
	end
	local p = Data.params
	return p.dive + p.hold + p.back
end

function RevealController.Name(index: number): string
	local row = World.rows()[index]
	return if row then row.name else `Biome {index}`
end

-- Loads the world's reveal in the background, so a missing folder never holds up the client's start (S1 review).
function RevealController.Start()
	task.spawn(function()
		local folder = ReplicatedStorage:WaitForChild("WorldReveal", 10)
		local dataModule = folder and folder:WaitForChild("BiomeRevealData", 10)
		local playerModule = folder and folder:WaitForChild("BiomeRevealPlayer", 10)
		if not dataModule or not playerModule then
			warn("[RevealController] ReplicatedStorage.WorldReveal is missing or incomplete: biome reveals show a banner only")
			return
		end
		local okData, data = pcall(require, dataModule)
		local okPlayer, revealPlayer = pcall(require, playerModule)
		if okData and okPlayer then
			Data, Player = data, revealPlayer
		else
			warn("[RevealController] the world's reveal could not be loaded: biome reveals show a banner only")
		end
	end)
end

return RevealController
