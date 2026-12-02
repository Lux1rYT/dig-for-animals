--!strict
-- Dig for Animals: AmbienceController (client)
-- Install: StarterPlayerScripts/Client/Controllers/AmbienceController (ModuleScript)
--
-- Owns Lighting on this client: each biome's ambience preset, blended in from the zone above across the transition
-- band at the zone's top, by the camera's height. The game's port of the world chat's BiomeAmbiencePreview
-- (art/world/gen/BiomeAmbiencePreview.client.luau, run in Studio 2026-11-30), which the world brief asked the game to
-- replace (section 10); the logic is the same. The data is the world's: ReplicatedStorage.WorldAmbience.BiomeAmbience
-- (the presets) and .BiomeZones (heights, generated from WorldConfig by the world's AmbienceTools.install).
-- Numbers and colours blend; booleans switch in the middle of the band. The height is read ten times a second, and
-- every frame while the camera is inside a band. Without the world's data it does nothing (Lighting stays as built).
-- D2 (2026-12-02): the day and night. With GameConfig.Sky.standInLight, the surface zone's ClockTime comes from the
-- sky clock (Shared/Sky) instead of its preset, rewritten every UPDATE_SECONDS, and blends into the first biome's own
-- ClockTime across the band below the surface. The biomes keep their own light (the shared design). A stand-in until the
-- world chat's sky presets; reviewed in Studio after a first stand-in that set ClockTime everywhere left the biomes'
-- light wrong.
-- Status: run in Studio 2026-12-02 (S1 play test in build/DigForAnimalsDev-World.rbxl, play solo: the surface preset at the top, Wafer Cliffs' at y -330, back again).

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local GameShared = ReplicatedStorage:WaitForChild("Game")
local GameConfig = require(GameShared:WaitForChild("GameConfig")) :: any
local Sky = require(GameShared:WaitForChild("Sky"))

local UPDATE_SECONDS = 0.1 -- how often the camera's height is read outside a band
local STEP = 1 / 128 -- a blend is written again only when it has moved this far
local GROUPS = { "lighting", "atmosphere", "grade", "bloom" }

type Group = { [string]: any }
type Preset = { [string]: Group }

local AmbienceController = {}

local function effect(className: string, name: string): Instance
	local found = Lighting:FindFirstChildOfClass(className)
	if found then
		return found
	end
	local made = Instance.new(className)
	made.Name = name
	made.Parent = Lighting
	return made
end

local function mix(a: any, b: any, t: number): any
	if typeof(a) == "number" and typeof(b) == "number" then
		return a + (b - a) * t
	elseif typeof(a) == "Color3" and typeof(b) == "Color3" then
		return a:Lerp(b, t)
	end
	return if t < 0.5 then a else b -- booleans switch in the middle of the band
end

-- Starts in the background, so a missing folder never holds up the client's start (S1 review).
function AmbienceController.Start()
	task.spawn(AmbienceController.Run)
end

function AmbienceController.Run()
	local folder = ReplicatedStorage:WaitForChild("WorldAmbience", 10)
	local ambienceModule = folder and folder:WaitForChild("BiomeAmbience", 10)
	local zonesModule = folder and folder:WaitForChild("BiomeZones", 10)
	if not ambienceModule or not zonesModule then
		warn("[AmbienceController] ReplicatedStorage.WorldAmbience is missing or incomplete: no biome lighting")
		return
	end
	local Ambience = require(ambienceModule) :: any
	local Zones = require(zonesModule) :: any

	-- Every preset in full: fields a preset leaves out keep the value of the preset above it.
	local resolved: { [string]: Preset } = {}
	do
		local running: Preset = {}
		for _, group in GROUPS do
			running[group] = {}
		end
		for _, name in Ambience.order do
			local full: Preset = {}
			for _, group in GROUPS do
				full[group] = table.clone(running[group])
				for key, value in Ambience.presets[name][group] or {} do
					full[group][key] = value
				end
			end
			resolved[name] = full
			running = full
		end
	end

	local targets: { [string]: Instance } = {
		lighting = Lighting,
		atmosphere = effect("Atmosphere", "Atmosphere"),
		grade = effect("ColorCorrectionEffect", "ColorCorrection"),
		bloom = effect("BloomEffect", "Bloom"),
	}

	local function apply(from: Preset, to: Preset, t: number)
		for _, group in GROUPS do
			local target = targets[group] :: any
			local a, b = from[group], to[group]
			for key, value in b do
				local other = a[key]
				target[key] = if other == nil then value else mix(other, value, t)
			end
		end
	end

	-- The zone the camera is in, and how far its preset has blended in from the zone above (0 to 1).
	local function locate(y: number): (number, number)
		local zones = Zones.zones
		local index = 1
		for i = 2, #zones do
			if y < zones[i].top then
				index = i
			end
		end
		if index == 1 then
			return 1, 1
		end
		local t = math.clamp((zones[index].top - y) / Zones.band, 0, 1)
		return index, t * t * (3 - 2 * t)
	end

	-- The sky clock at the surface (D2): the surface zone, and the band where the first biome blends in under it.
	local function skyClock(index: number, t: number)
		if not (GameConfig.Sky and GameConfig.Sky.standInLight) or index > 2 or (index == 2 and t >= 1) then
			return
		end
		local clock = Sky.state().clockTime
		if index == 1 then
			Lighting.ClockTime = clock
		else
			local below = resolved[Zones.zones[2].name]
			local own = below and below.lighting.ClockTime
			Lighting.ClockTime = if type(own) == "number" then mix(clock, own, t) else clock
		end
	end

	local lastIndex, lastT = 0, -1
	local elapsed = UPDATE_SECONDS
	RunService.Heartbeat:Connect(function(dt: number)
		elapsed += dt
		local inBand = lastT > 0 and lastT < 1
		if elapsed < UPDATE_SECONDS and not inBand then
			return
		end
		elapsed = 0
		local camera = Workspace.CurrentCamera
		if not camera then
			return
		end
		local index, t = locate(camera.CFrame.Position.Y)
		if index == lastIndex and math.abs(t - lastT) < STEP then
			skyClock(index, t)
			return
		end
		lastIndex, lastT = index, t
		local zones = Zones.zones
		local to = resolved[zones[index].name]
		local from = if index > 1 then resolved[zones[index - 1].name] else to
		if to and from then
			apply(from, to, t)
		end
		skyClock(index, t)
	end)
end

return AmbienceController
