--!strict
-- Dig for Animals: RebirthService
-- Install: ServerScriptService/Game/Services/RebirthService (ModuleScript)
--
-- Rebirth (decision Q8): pay the cost in coins; coins, Dig Power, snacks and
-- burrow animals reset; gear, burrow rooms, the index and the Personal Record
-- stay. The reward is a permanent coins-per-second multiplier. Since Q18 Dig
-- Power is what opens biomes, so a rebirth also closes every biome but the
-- first; Rebirth.needsBiome asks for that biome to be open first (biome 4 while
-- four exist, S1 2026-12-02; it was the Magma Core). The
-- bought boulder is gear and stays, so training back is quick; a running
-- auto-smash keeps going (SmashService.Refresh republishes its state).
-- The LihFolk Rebirth module is not used: its multiplier is linear (the
-- vault's most common pacing mistake) and it can only reset currencies. This
-- service keeps the same profile slice shape ("Rebirth" = { Count }) and puts
-- the formulas in RebirthMath, which the client panel shares.
-- Remote: Rebirth.Request()
-- Attributes: Rebirths, RebirthCost (0 at the maximum), CoinMultiplier
-- Status: run in Studio (Phase 2): resets and keeps per Q8; refused while diving and when short. The needsLayer refusal run (2026-11-26); a rebirth with the Magma Core open not run since Q18.
-- The ActivityService.Action hook (2026-12-02): reviewed, not run.
-- Round 24 (Max, 2026-12-05: coin packs go in, but bought coins cannot pay a rebirth): the cost must be covered by the
-- coins that are not bought (SetPlayCoins, wired in Main to CoinPackService.PlayCoins). Short only because of bought
-- coins, the request answers "BoughtCoins". Run in Studio 2026-12-05 from a client (refused, then passed).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared = ReplicatedStorage:WaitForChild("LihFolk")
local GameShared = ReplicatedStorage:WaitForChild("Game")
local Lib = ServerScriptService:WaitForChild("LihFolk") :: any

local Net = require(Shared:WaitForChild("Net"))
local RebirthMath = require(GameShared:WaitForChild("Pure"):WaitForChild("RebirthMath"))
local PlayerData = require(Lib.PlayerData)
local Currency = require(Lib.Currency)
local DiveService = require(script.Parent.DiveService)
local GearService = require(script.Parent.GearService)
local BurrowService = require(script.Parent.BurrowService)
local SmashService = require(script.Parent.SmashService)
local Funnel = require(script.Parent.Funnel)
local ActivityService = require(script.Parent.ActivityService)

local COINS = "Coins"

export type Config = { rebirth: RebirthMath.Config, ceiling: number, rates: any, layerCount: number }

local RebirthService = {}

local cfg: Config? = nil
local fxPush: Net.Push? = nil
-- The coins that can pay a rebirth (nil while the profile loads). The whole balance until Main wires the coin packs.
local playCoins: (Player) -> number? = function(player: Player): number?
	return Currency.Get(player, COINS)
end

local function config(): Config
	assert(cfg, "RebirthService.Init has not run")
	return cfg :: Config
end

function RebirthService.Count(player: Player): number
	local profile = PlayerData.Get(player)
	return if profile then profile.Data.Rebirth.Count else 0
end

local function publish(player: Player)
	local c = config()
	local n = RebirthService.Count(player)
	player:SetAttribute("Rebirths", n)
	player:SetAttribute("RebirthCost", RebirthMath.cost(n, c.rebirth) or 0)
	player:SetAttribute("CoinMultiplier", RebirthMath.multiplier(n, c.rebirth))
end

local function request(player: Player): Net.Result
	local c = config()
	local profile = PlayerData.Get(player)
	if not profile then
		return Net.fail("NotReady")
	end
	local n = profile.Data.Rebirth.Count
	local cost = RebirthMath.cost(n, c.rebirth)
	if not cost then
		return Net.fail("MaxReached")
	end
	-- Not mid-dive (the haul would be lost) and not while animals wait for a
	-- burrow-full decision.
	if DiveService.IsDiving(player) or BurrowService.HasHeld(player) then
		return Net.fail("Busy")
	end
	local needs = c.rebirth.needsBiome or 0
	-- the biome AND its level (Rebirth.needsLevel; Max's three levels per biome, 2026-12-02)
	if needs > 0 and not DiveService.MeetsLevel(player, needs, c.rebirth.needsLevel or 1) then
		return Net.fail("NeedsLayer")
	end
	if not Currency.CanAfford(player, COINS, cost) then
		return Net.fail("NotEnough")
	end
	-- Bought coins cannot pay a rebirth (round 24): the coins that are not bought must cover the cost.
	local own = playCoins(player)
	if not own or own < cost then
		return Net.fail("BoughtCoins")
	end
	-- Checks passed; nothing below yields.
	Currency.Set(player, COINS, 0, "rebirth")
	DiveService.ResetForRebirth(player)
	GearService.ResetForRebirth(player)
	BurrowService.ResetForRebirth(player)
	SmashService.Refresh(player)
	profile.Data.Rebirth.Count = n + 1
	PlayerData.MarkDirty(profile)
	publish(player)
	Funnel.mark(player, "first_rebirth")
	if fxPush then
		fxPush:FireAll(player.UserId, n + 1) -- everyone sees the light pillar
	end
	ActivityService.Action(player, "rebirth")
	return Net.ok({ rebirths = n + 1, multiplier = RebirthMath.multiplier(n + 1, c.rebirth) })
end

-- Round 24: which coins can pay a rebirth (Main passes CoinPackService.PlayCoins).
function RebirthService.SetPlayCoins(fn: (Player) -> number?)
	playCoins = fn
end

function RebirthService.Init(newConfig: Config)
	assert(cfg == nil, "RebirthService.Init called twice")
	RebirthMath.validate(newConfig.rebirth, newConfig.ceiling)
	local needs = newConfig.rebirth.needsBiome or 0
	assert(type(needs) == "number" and needs == math.floor(needs) and needs >= 0 and needs <= newConfig.layerCount, "RebirthService: Rebirth.needsBiome must be a whole number from 0 to the number of biomes")
	cfg = newConfig

	PlayerData.RegisterSlice("Rebirth", function()
		return { Count = 0 }
	end)
	-- Coins-per-second multiplier. Cheap and non-yielding, as Currency requires.
	Currency.AddMultiplier(COINS, function(player: Player): number
		return RebirthMath.multiplier(RebirthService.Count(player), newConfig.rebirth)
	end)
	fxPush = Net.Push("Rebirth.Fx")
	Net.Handle("Rebirth.Request", {
		rate = newConfig.rates.RebirthRequest,
		args = {},
		handler = request,
	})
	PlayerData.Loaded:Connect(function(player: Player, profile: any)
		local count = profile.Data.Rebirth.Count
		if type(count) ~= "number" or count ~= count or count < 0 then
			profile.Data.Rebirth.Count = 0
		else
			profile.Data.Rebirth.Count = math.min(math.floor(count), newConfig.rebirth.maxRebirths)
		end
		publish(player)
	end)
end

return RebirthService
