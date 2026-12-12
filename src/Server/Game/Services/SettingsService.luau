--!strict
-- Dig for Animals: SettingsService (server)
-- Install: ServerScriptService/Game/Services/SettingsService (ModuleScript)
--
-- The player's own settings, saved in the profile's "Settings" slice. GameConfig.Settings.defaults names each setting
-- and its default; a value sent must have its default's type. Each one is published as the player attribute
-- Setting_<name> for the client (nil until the profile loads: the client uses the default until then).
-- Remote: Settings.Set(name, value)   name: a key of GameConfig.Settings.defaults; value: of the default's type.
--                                     A number must lie in GameConfig.Settings.ranges[name] (Music, Sounds: 0..1), a
--                                     string must be one of GameConfig.Settings.choices[name] (Graphics). Changes
--                                     nothing but the setting itself.
-- FlashingEffects (Max, 2026-12-05: "Keep the flash but add a setting for the people that have Epilepsy"): on by
-- default; off, the dig cinematic draws no white flash (DropController.Dig). The Settings screen's switch is the GUI
-- chat's; it shows when S3 wires the screen. Until then a test sets it with Net.Request("Settings.Set", ...).
-- CameraShake (Max, 2026-12-05: "Yes, both shakes"): on by default; off, no camera shake from the dig cinematic, the
-- drop or the catch effects (DropController, FxKit.shake).
-- S3 (2026-12-07): the Settings screen's other rows (Music, Sounds, Graphics, OthersEffects, QuickReveals,
-- ServerMessages) are saved here too; numbers and strings need their bounds in GameConfig.Settings (Init checks it).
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
	settings: {
		defaults: { [string]: boolean | number | string },
		ranges: { [string]: { number } }?, -- a number setting's { min, max }
		choices: { [string]: { string } }?, -- a string setting's allowed values
	},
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
	assert(cfg, "SettingsService.Init has not run")
	if type(value) == "number" then
		local range = (cfg.settings.ranges or {})[name]
		if not range or value ~= value or value < range[1] or value > range[2] then
			return Net.fail("Invalid")
		end
	elseif type(value) == "string" then
		local choices = (cfg.settings.choices or {})[name]
		if not choices or not table.find(choices, value) then
			return Net.fail("Invalid")
		end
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
		-- a number or string setting needs its bounds (the remote's check refuses everything without them)
		if kind == "number" then
			local range = (newConfig.settings.ranges or {})[name]
			assert(type(range) == "table" and type(range[1]) == "number" and type(range[2]) == "number" and range[1] <= default and default <= range[2], `SettingsService: {name} needs GameConfig.Settings.ranges.{name} round its default`)
		elseif kind == "string" then
			local choices = (newConfig.settings.choices or {})[name]
			assert(type(choices) == "table" and table.find(choices, default) ~= nil, `SettingsService: {name} needs GameConfig.Settings.choices.{name} with its default in it`)
		end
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
		-- the value's own bounds are checked in set() per setting; here only its shape (a boolean, a finite number or
		-- a short string)
		args = { T.key(newConfig.settings.defaults), function(v: any): boolean
			local kind = type(v)
			return kind == "boolean" or (kind == "number" and v == v and v > -math.huge and v < math.huge) or (kind == "string" and #v <= 16)
		end },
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
