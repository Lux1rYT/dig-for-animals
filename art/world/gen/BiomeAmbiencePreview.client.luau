--!strict
-- BiomeAmbiencePreview (LocalScript, StarterPlayerScripts): the one runtime script of the world brief (section 10).
-- It owns Lighting on this client. It reads the camera's height and sets Lighting, Atmosphere, ColorCorrection and
-- Bloom to the preset of the zone the camera is in, blending in from the zone above across the transition band at
-- the zone's top. Numbers and colours blend; booleans switch in the middle of the band.
-- It reads the height ten times a second, and every frame while the camera is inside a band.
-- Data: ReplicatedStorage.WorldAmbience.BiomeAmbience (the presets) and .BiomeZones (heights, generated from
-- WorldConfig by AmbienceTools.install). Source of truth: art/world/gen in the repo.
-- A preview only: the scripting session can replace it and keep the data. No remotes, no gameplay state.
-- Status: run in Studio 2026-11-30 (play test: the lighting sweep in CP2_REPORT.md, section 4).

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local UPDATE_SECONDS = 0.1 -- how often the camera's height is read outside a band
local STEP = 1 / 128 -- a blend is written again only when it has moved this far

local folder = ReplicatedStorage:WaitForChild("WorldAmbience")
local Ambience = require(folder:WaitForChild("BiomeAmbience")) :: any
local Zones = require(folder:WaitForChild("BiomeZones")) :: any

type Group = { [string]: any }
type Preset = { [string]: Group }

local GROUPS = { "lighting", "atmosphere", "grade", "bloom" }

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

local targets: { [string]: Instance } = {
	lighting = Lighting,
	atmosphere = effect("Atmosphere", "Atmosphere"),
	grade = effect("ColorCorrectionEffect", "ColorCorrection"),
	bloom = effect("BloomEffect", "Bloom"),
}

local function mix(a: any, b: any, t: number): any
	if typeof(a) == "number" and typeof(b) == "number" then
		return a + (b - a) * t
	elseif typeof(a) == "Color3" and typeof(b) == "Color3" then
		return a:Lerp(b, t)
	end
	return if t < 0.5 then a else b -- booleans switch in the middle of the band
end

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

local lastIndex, lastT = 0, -1
local elapsed = UPDATE_SECONDS

RunService.Heartbeat:Connect(function(dt: number)
	elapsed += dt
	local inBand = lastT > 0 and lastT < 1
	if elapsed < UPDATE_SECONDS and not inBand then
		return
	end
	elapsed = 0
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local index, t = locate(camera.CFrame.Position.Y)
	if index == lastIndex and math.abs(t - lastT) < STEP then
		return
	end
	lastIndex, lastT = index, t
	local zones = Zones.zones
	local to = resolved[zones[index].name]
	local from = if index > 1 then resolved[zones[index - 1].name] else to
	if to and from then
		apply(from, to, t)
	end
end)
