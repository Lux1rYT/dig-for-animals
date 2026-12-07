--!strict
-- Dig for Animals: SettingsService (server)
-- Install: ServerScriptService/Game/Services/SettingsService (ModuleScript)
--
-- The player's own settings, saved in the profile's "Settings" slice. GameConfig.Settings.defaults names each setting
-- and its default; a value sent must have its default's type. Each one is published as the player attribute
-- Setting_<name> for the client (nil until the profile loads: the client uses the default until then).
-- Remote: Settings.Set(name, value)   name: a key of GameConfig.Settings.defaults; value: of the default's type
--                                     (a boolean for every setting so far). Changes nothing but the setting itself.
-- FlashingEffects (Max, 2026-12-05: "Keep the flash but add a setting for the people that have Epilepsy"): on by
-- default; off, the dig cinematic draws no white flash (DropController.Dig). The Settings screen's switch is the GUI
-- chat's; it shows when S3 wires the screen. Until then a test sets it with Net.Request("Settings.Set", ...).
-- CameraShake (Max, 2026-12-05: "Yes, both shakes"): on by default; off, no camera shake from the dig cinematic, the
-- drop or the catch effects (DropController, FxKit.shake).
-- Status: reviewed, not run.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared = ReplicatedStorage:WaitForChild("LihFolk")
local Lib = ServerScriptService:WaitForChild("LihFolk") :: any

local Net = require(Shared:WaitForChild("Net"))
local PlayerData = require(Lib.PlayerData)

local T = Net.T

export type Config = {
	settings: { defaults: { [string]: boolean | number | string } },
	rates: any, -- GameConfig.Guards.rates
}

local SettingsService = {}

local cfg: Config? = nil

local function defaults(): { [string]: any }
	assert(cfg, "SettingsService.Init has not run")
	return cfg.settings.defaults
end

-- The profile's settings, every key there (an old save lacks the newer ones; reconcile fills them on load).
local function stateOf(profile: any): { [string]: any }
	local s = profile.Data.Settings
	if type(s) ~= "table" then
		s = {}
		profile.Data.Settings = s
	end
	for name, default in defaults() do
		if type(s[name]) ~= type(default) then
			s[name] = default
		end
	end
	return s
end

local function publish(player: Player, profile: any)
	for name, value in stateOf(profile) do
		if defaults()[name] ~= nil then
			player:SetAttribute(`Setting_{name}`, value)
		end
	end
end

local function set(player: Player, name: string, value: any): Net.Result
	local profile = PlayerData.Get(player)
	if not profile then
		return Net.fail("NotReady")
	end
	local default = defaults()[name]
	if type(value) ~= type(default) then
		return Net.fail("Invalid")
	end
	local s = stateOf(profile)
	if s[name] ~= value then
		s[name] = value
		PlayerData.MarkDirty(profile)
	end
	player:SetAttribute(`Setting_{name}`, value)
	return Net.ok({ name = name, value = value })
end

-- The setting's value for a player (the default before the profile loads).
function SettingsService.Get(player: Player, name: string): any
	local default = defaults()[name]
	local profile = PlayerData.Get(player)
	if not profile then
		return default
	end
	return stateOf(profile)[name]
end

function SettingsService.Init(newConfig: Config)
	assert(cfg == nil, "SettingsService.Init called twice")
	assert(type(newConfig.settings) == "table" and type(newConfig.settings.defaults) == "table", "SettingsService: GameConfig.Settings.defaults is missing")
	for name, default in newConfig.settings.defaults do
		assert(type(name) == "string" and #name <= 64, "SettingsService: a setting's name must be a short string")
		local kind = type(default)
		assert(kind == "boolean" or kind == "number" or kind == "string", `SettingsService: {name}'s default must be a boolean, number or string`)
		-- only booleans are sent so far: a number or string setting needs its own bounds in the remote's check first
		assert(kind == "boolean", `SettingsService: {name} is not a boolean; give Settings.Set bounds for it first`)
	end
	cfg = newConfig

	PlayerData.RegisterSlice("Settings", function()
		local out = {}
		for name, default in newConfig.settings.defaults do
			out[name] = default
		end
		return out
	end)

	Net.Handle("Settings.Set", {
		rate = newConfig.rates.SettingsSet,
		args = { T.key(newConfig.settings.defaults), T.boolean },
		handler = set,
	})

	PlayerData.Loaded:Connect(function(player: Player, profile: any)
		publish(player, profile)
	end)
	-- a player whose profile loaded before this ran (Init runs before PlayerData.Start, so none; kept for safety)
	for _, player in Players:GetPlayers() do
		local profile = PlayerData.Get(player)
		if profile then
			publish(player, profile)
		end
	end
end

return SettingsService
