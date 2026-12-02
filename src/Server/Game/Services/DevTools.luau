--!strict
-- Dig for Animals: DevTools (Studio only)
-- Install: ServerScriptService/Game/Services/DevTools (ModuleScript)
--
-- Test hooks for play-testing Phase 2 without hours of grinding. Main calls
-- Init only when RunService:IsStudio(); Init refuses to run anywhere else, so
-- nothing here exists in a live server. Used through a BindableFunction that
-- only server code (the Studio command bar or MCP) can reach:
--   game.ServerStorage.DevTools:Invoke("Coins", userId, 1e6)
--   actions: Coins (set), Power (set), Gear (kind = Shovel | Lantern | Cage | Boulder, tier), Rooms (set),
--            Rebirths (set), AwayFor (seconds; then pays offline earnings),
--            Animals (list of { species, mutation?, size? } banked into the burrow, for art checks),
--            Earn (adds coins through Currency.Add, so they count as earned: the coins leaderboard),
--            Play (returns the active-time slice { ActiveSeconds, Day, DaySeconds }; changes nothing)
-- Power and Gear check their input (Dig Power opens layers, a bad gear tier
-- would break the loadout) and republish what depends on them.
-- Status: run in Studio (Phase 2; Animals added in Phase 3; Gear with valid Lantern tiers 2026-11-26); the bad-input refusals reviewed, not run.
-- Animals trimmed to the burrow's free places (2026-11-26): reviewed, not run.
-- Earn and Play (2026-12-02, for the leaderboards): run in Studio.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Lib = ServerScriptService:WaitForChild("LihFolk") :: any
local PlayerData = require(Lib.PlayerData)
local Currency = require(Lib.Currency)
local GameConfig = require(ReplicatedStorage:WaitForChild("Game"):WaitForChild("GameConfig")) :: any

local DevTools = {}

local GEAR_LADDERS = { Shovel = GameConfig.Shovels, Lantern = GameConfig.Lanterns, Cage = GameConfig.Cages, Boulder = GameConfig.Smash.boulders }

function DevTools.Init(hooks: { payOffline: (Player) -> number, deposit: (Player, { any }) -> number, refreshPower: (Player) -> () })
	assert(RunService:IsStudio(), "DevTools must never run outside Studio")
	local fn = Instance.new("BindableFunction")
	fn.Name = "DevTools"
	fn.OnInvoke = function(action: string, userId: number?, a: any, b: any): any
		local player = if userId then Players:GetPlayerByUserId(userId) else Players:GetPlayers()[1]
		local profile = player and PlayerData.Get(player)
		if not player or not profile then
			return "no loaded player"
		end
		local data = profile.Data
		if action == "Coins" then
			Currency.Set(player, "Coins", a, "devtools")
		elseif action == "Earn" then
			if not Currency.Add(player, "Coins", a, "devtools") then
				return "bad amount"
			end
		elseif action == "Play" then
			return table.clone(data.Play or {})
		elseif action == "Power" then
			if type(a) ~= "number" or a ~= a or a < 0 then
				return "bad power"
			end
			data.Dig.Power = math.min(a, GameConfig.Dig.maxPower)
			hooks.refreshPower(player) -- DigPower, OpenLayer and the boulder
		elseif action == "Gear" then
			local ladder = GEAR_LADDERS[a]
			if not ladder or type(b) ~= "number" or b ~= math.floor(b) or b < 1 or b > #ladder then
				return "bad gear"
			end
			data.Gear[a] = b
			player:SetAttribute(`{a}Tier`, b)
		elseif action == "Rooms" then
			data.Burrow.Rooms = a
		elseif action == "Rebirths" then
			data.Rebirth.Count = a
		elseif action == "AwayFor" then
			data.Burrow.LastSeen = os.time() - a
			return hooks.payOffline(player)
		elseif action == "Animals" then
			if type(a) ~= "table" then
				return "bad list"
			end
			-- Only what fits. Animals past capacity would be held with no panel to choose from (only the end of a
			-- dive offers them), and since 2026-11-26 a held animal refuses every dive until it times out.
			local owned = 0
			for _, unique in data.Inventory.Uniques do
				if GameConfig.Animals[unique.Item] then
					owned += 1
				end
			end
			local free = math.max(0, data.Burrow.Rooms * GameConfig.Burrow.animalsPerRoom - owned)
			local fits = {}
			for _, row in a do
				if #fits >= free then
					break
				end
				if type(row) == "table" and GameConfig.Animals[row[1]] then
					table.insert(fits, row)
				end
			end
			return hooks.deposit(player, fits)
		else
			return "unknown action"
		end
		PlayerData.MarkDirty(profile)
		return "ok"
	end
	fn.Parent = ServerStorage
end

return DevTools
