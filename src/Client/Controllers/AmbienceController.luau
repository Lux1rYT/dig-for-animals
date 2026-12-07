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
-- 2026-12-05 (the lighting session; Max: "Make it to day only and when the weather events happen the lighting changes
-- based on what event it is."): with Shared/SkyLight.dayOnly the surface keeps its preset's own ClockTime (the sky
-- clock above is skipped); while a sky event runs, its look from SkyLight.events is laid over the Surface preset at the
-- surface and in the band below it, faded in and out over SkyLight.fadeSeconds; an event with `flash` adds lightning
-- (a short ExposureCompensation jump, at the surface only). The biomes keep their own light. A Sky from SkyLight.sky is
-- made in Lighting when the place has none. Without the SkyLight module everything works as before.
-- Status: run in Studio 2026-12-02 (S1 play test in build/DigForAnimalsDev-World.rbxl, play solo: the surface preset at the top, Wafer Cliffs' at y -330, back again).
-- The 2026-12-05 changes (day only, event looks, lightning, the Sky): run in Studio 2026-12-05 (play solo, dev place):
-- the surface stays at ClockTime 13.5 while the sky clock says night; all 11 event looks show at the hub; Thunderstorm
-- flashes every 4 to 9 s and falls back to Exposure -1.2; during Meteor Shower the look holds to y -16, is half blended
-- at -20 and gives way to Blossom Valley at -24, and Crystal Falls, Wafer Cliffs and Glow Circuit keep their own light.
-- Not run: a phone, graphics quality 1, the falling camera, a published server.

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

	-- The hub's light and the sky events' looks (2026-12-05). Optional: without the module nothing below changes.
	local skyLightModule = GameShared:WaitForChild("SkyLight", 5)
	local SkyLight: any = nil
	if skyLightModule then
		local ok, result = pcall(require, skyLightModule)
		if ok then
			SkyLight = result
		else
			warn("[AmbienceController] SkyLight failed to load: " .. tostring(result))
		end
	end
	local events: { [string]: any } = (SkyLight and SkyLight.events) or {}
	local fadeSeconds = math.max((SkyLight and SkyLight.fadeSeconds) or 5, 0.1)

	if SkyLight and SkyLight.sky and not Lighting:FindFirstChildOfClass("Sky") then
		local sky = Instance.new("Sky")
		sky.Name = "Sky"
		for key, value in SkyLight.sky do
			pcall(function()
				(sky :: any)[key] = value
			end)
		end
		sky.Parent = Lighting
	end

	-- The Surface preset, plus the value Lighting has now for any key an event look uses that the preset leaves out, so a
	-- look always fades back to where it started.
	local surfaceName = Zones.zones[1].name
	local base: Preset = resolved[surfaceName]
	if base then
		for _, look in events do
			for _, group in GROUPS do
				for key in look[group] or {} do
					if base[group][key] == nil then
						local ok, value = pcall(function()
							return (targets[group] :: any)[key]
						end)
						if ok then
							base[group][key] = value
						end
					end
				end
			end
		end
	end

	-- The surface's look now: the Surface preset, with the running event's look mixed over it by its fade.
	local function surfaceLook(): (Preset, string, any, number)
		local ev = Sky.eventAt()
		local look = ev and events[ev.id]
		if not (base and ev and look) then
			return base, "", nil, 0
		end
		local now = Sky.now()
		local w = math.clamp(math.min((now - ev.startsAt) / fadeSeconds, (ev.endsAt - now) / fadeSeconds, 1), 0, 1)
		w = w * w * (3 - 2 * w)
		if w <= 0 then
			return base, "", nil, 0
		end
		local out: Preset = {}
		for _, group in GROUPS do
			local mixed = table.clone(base[group])
			for key, value in look[group] or {} do
				local from = mixed[key]
				mixed[key] = if from == nil then value else mix(from, value, w)
			end
			out[group] = mixed
		end
		return out, string.format("%s:%.3f", ev.id, w), look, w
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

	-- The sky clock at the surface (D2): the surface zone, and the band where the first biome blends in under it.
	local function skyClock(index: number, t: number)
		if (SkyLight and SkyLight.dayOnly) or not (GameConfig.Sky and GameConfig.Sky.standInLight) or index > 2 or (index == 2 and t >= 1) then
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

	local lastIndex, lastT, lastLook = 0, -1, ""
	local elapsed = UPDATE_SECONDS
	-- Lightning (an event look's `flash`): the next strike's time, and the strike now running (os.clock seconds).
	local rng = Random.new()
	local flashAt, flashFrom, flashSeconds, flashExposure, flashing = 0, 0, 0, 0, false
	RunService.Heartbeat:Connect(function(dt: number)
		elapsed += dt
		local inBand = lastT > 0 and lastT < 1
		if elapsed < UPDATE_SECONDS and not inBand and not flashing then
			return
		end
		elapsed = 0
		local camera = Workspace.CurrentCamera
		if not camera then
			return
		end
		local index, t = locate(camera.CFrame.Position.Y)
		local surface, lookKey, look, weight = base, "", nil, 0
		if index == 1 or (index == 2 and t < 1) then
			surface, lookKey, look, weight = surfaceLook()
		end
		if index ~= lastIndex or math.abs(t - lastT) >= STEP or lookKey ~= lastLook then
			lastIndex, lastT, lastLook = index, t, lookKey
			local zones = Zones.zones
			local to = if index == 1 then surface else resolved[zones[index].name]
			local from = if index == 2 then surface elseif index > 2 then resolved[zones[index - 1].name] else to
			if to and from then
				apply(from, to, t)
			end
		end
		skyClock(index, t)

		-- Lightning at the surface only, on top of whatever the look wrote; the look's exposure comes back when it ends.
		local flash = if index == 1 and look then look.flash else nil
		local now = os.clock()
		if flash and type(flash.every) == "table" then
			if flashAt == 0 then
				flashAt = now + rng:NextNumber(flash.every[1], flash.every[2])
			elseif now >= flashAt then
				flashFrom, flashSeconds, flashExposure = now, math.max(flash.seconds or 0.3, 0.05), (flash.exposure or 1) * weight
				flashAt = now + rng:NextNumber(flash.every[1], flash.every[2])
				flashing = true
			end
		else
			flashAt = 0
		end
		if flashing then
			local k = 1 - (now - flashFrom) / flashSeconds
			local baseExposure = surface and surface.lighting.ExposureCompensation
			if k <= 0 or index ~= 1 or type(baseExposure) ~= "number" then
				flashing = false
				if index == 1 and type(baseExposure) == "number" then
					Lighting.ExposureCompensation = baseExposure
				end
			else
				Lighting.ExposureCompensation = baseExposure + flashExposure * k
			end
		end
	end)
end

return AmbienceController
