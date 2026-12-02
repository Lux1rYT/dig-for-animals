--!strict
-- Dig for Animals: LuckyHourService
-- Install: ServerScriptService/Game/Services/LuckyHourService (ModuleScript)
--
-- Lucky Hour (Max, 2026-12-02: "Lucky Hour boost", in place of the Rainbow Carrot): x2 luck on every throw for 15
-- minutes (GameConfig.LuckyHour). The game's first paid item. As a luck modifier it is a paid random item, so:
--   * the purchase goes through the LihFolk path only: Shop.PromptProduct("LuckyHour") (PolicyService gate failing
--     closed for `paidRandom`, then this service's prompt check), Receipts (the one ProcessReceipt: the grant below and
--     the PurchaseId saved in one write, granted once). Prices are never stored: the client shows GetProductInfoAsync.
--   * before the prompt the client shows the effect in numbers (LuckyHour.Preview: luck now and with it, the rarest
--     animal's chance now and with it, the cap applied), and the full odds with it (Den.GetOdds(snack, "LuckyHour")).
--   * restricted players: EggHatch leaves paid luck out of their luck (roll and display alike); they earn the same
--     boost free (every GameConfig.LuckyHour.freeEveryThrows throws, for everyone), which is not paid.
-- Time: profile.Data.LuckyHour = { Paid, Free } seconds, counted down only while the player is in the game. One x2 at a
-- time (Pure/LuckyMath): the paid time first (only where paid luck is allowed), then the free time; never x4.
-- Luck: two EggHatch luck sources, "LuckyHour" (paid) and "LuckyHourFree" (free), so the roll, the Odds panel, the drop's
-- luck card and every preview include it through the one luck function.
-- Remotes: LuckyHour.Preview()  -> { luckNow, luckWith, cap, animal, layer, now, after, extends, seconds, paidLeft,
--                                   freeLeft, maxed, allowed }
-- Attributes: LuckyHourLeft (seconds of the running one), LuckyHourKind ("paid" | "free" | ""), LuckyHourPaidLeft,
--             LuckyHourFreeLeft, LuckyHourFreeIn (throws to the next free one)
-- GameConfig.LuckyHour.enabled (on; Max wants it beside the rainbow snack, "Yes, both"): when false, Main does not Init
-- it and CountThrow does nothing.
-- Status: run in Studio 2026-12-02 while on (the preview, the boosted odds, paid plus free at x2, the free 15 minutes).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared = ReplicatedStorage:WaitForChild("LihFolk")
local GameShared = ReplicatedStorage:WaitForChild("Game")
local Lib = ServerScriptService:WaitForChild("LihFolk") :: any

local Net = require(Shared:WaitForChild("Net"))
local LuckyMath = require(GameShared:WaitForChild("Pure"):WaitForChild("LuckyMath"))
local PlayerData = require(Lib.PlayerData)
local Policy = require(Lib.Policy)
local EggHatch = require(Lib.EggHatch)
local Receipts = require(Lib.Receipts)
local DenService = require(script.Parent.DenService)

export type Config = { lucky: any, luck: any, rates: any }

local LuckyHourService = {}

local cfg: Config? = nil
local lastSaved: { [Player]: number } = {}

local function config(): Config
	assert(cfg, "LuckyHourService.Init has not run")
	return cfg :: Config
end

-- The saved state, repaired in place (old saves, edited values).
local function stateOf(profile: any): LuckyMath.State
	local s = profile.Data.LuckyHour
	if type(s) ~= "table" then
		s = { Paid = 0, Free = 0 }
		profile.Data.LuckyHour = s
	end
	for _, key in { "Paid", "Free" } do
		local v = s[key]
		if type(v) ~= "number" or v ~= v or v < 0 or v == math.huge then
			s[key] = 0
		end
	end
	return s
end

local function stateFor(player: Player): LuckyMath.State?
	local profile = PlayerData.Get(player)
	return if profile then stateOf(profile) else nil
end

local function publish(player: Player, profile: any)
	local L = config().lucky
	local s = stateOf(profile)
	local running = LuckyMath.running(s, Policy.CanBuyPaidRandom(player))
	player:SetAttribute("LuckyHourKind", running or "")
	player:SetAttribute("LuckyHourLeft", math.ceil(if running == "paid" then s.Paid elseif running == "free" then s.Free else 0))
	player:SetAttribute("LuckyHourPaidLeft", math.ceil(s.Paid))
	player:SetAttribute("LuckyHourFreeLeft", math.ceil(s.Free))
	local throws = profile.Data.Dig and profile.Data.Dig.Dives or 0
	local every = L.freeEveryThrows
	player:SetAttribute("LuckyHourFreeIn", if every > 0 then every - (throws % every) else 0)
end

-- The free way to earn it: called by DiveService after each throw is counted (stats.Dives).
function LuckyHourService.CountThrow(player: Player)
	if not cfg then
		return -- off (GameConfig.LuckyHour.enabled)
	end
	local profile = PlayerData.Get(player)
	if not profile then
		return
	end
	local L = config().lucky
	if LuckyMath.freeDue(profile.Data.Dig.Dives, L.freeEveryThrows) then
		stateOf(profile).Free += L.seconds
		PlayerData.MarkDirty(profile)
	end
	publish(player, profile)
end

-- The Receipts grant for the product (and DevTools' test grant): adds paid time. Synchronous, never refuses: a paid
-- receipt must always land (the bank's limit is checked at prompt time).
function LuckyHourService.GrantPaid(_player: Player, profile: any, seconds: number?): boolean
	local s = stateOf(profile)
	s.Paid += seconds or config().lucky.seconds
	return true
end

-- Studio test grant of free time (DevTools).
function LuckyHourService.GrantFree(player: Player, seconds: number)
	local profile = PlayerData.Get(player)
	if profile then
		stateOf(profile).Free += seconds
		PlayerData.MarkDirty(profile)
		publish(player, profile)
	end
end

-- What one purchase would change (the shop card's effect line, before the prompt).
local function preview(player: Player): Net.Result
	local profile = PlayerData.Get(player)
	if not profile then
		return Net.fail("NotReady")
	end
	local c = config()
	local L = c.lucky
	local s = stateOf(profile)
	local allowed = Policy.CanBuyPaidRandom(player)
	local running = LuckyMath.running(s, allowed)
	-- while a Lucky Hour runs, buying adds time, not luck (never x4)
	local data = DenService.PreviewBoost(player, if running then 1 else L.multiplier, true) or {}
	data.extends = running ~= nil
	data.seconds = L.seconds
	data.paidLeft = math.ceil(s.Paid)
	data.freeLeft = math.ceil(s.Free)
	data.maxed = s.Paid + L.seconds > L.maxPaidSeconds
	data.allowed = allowed
	data.multiplier = L.multiplier
	return Net.ok(data)
end

function LuckyHourService.Init(newConfig: Config)
	assert(cfg == nil, "LuckyHourService.Init called twice")
	LuckyMath.validate(newConfig.lucky, newConfig.luck)
	assert(Receipts.GetProduct(newConfig.lucky.productKey), `LuckyHourService: Receipts has no product {newConfig.lucky.productKey}`)
	assert(Receipts.GetProduct(newConfig.lucky.productKey).paidRandom == true, "LuckyHourService: the product must be paidRandom (a luck modifier)")
	cfg = newConfig
	local L = newConfig.lucky

	PlayerData.RegisterSlice("LuckyHour", function()
		return { Paid = 0, Free = 0 }
	end)

	-- Luck: one x2 at a time. The paid source counts only where paid luck is allowed (EggHatch drops it otherwise);
	-- the free source steps aside while paid time runs for a player allowed to use it.
	EggHatch.AddLuckSource("LuckyHour", true, function(player: Player): number
		local s = stateFor(player)
		return if s and s.Paid > 0 then L.multiplier else 1
	end)
	EggHatch.AddLuckSource("LuckyHourFree", false, function(player: Player): number
		local s = stateFor(player)
		if not s or s.Free <= 0 then
			return 1
		end
		if s.Paid > 0 and Policy.CanBuyPaidRandom(player) then
			return 1
		end
		return L.multiplier
	end)
	DenService.SetBoostPreview("LuckyHour", function(player: Player): number
		local s = stateFor(player)
		return if s and LuckyMath.running(s, Policy.CanBuyPaidRandom(player)) then 1 else L.multiplier
	end)

	Receipts.SetCustomGrant("LuckyHour", function(player: Player, profile: any, _receipt: any): boolean
		return LuckyHourService.GrantPaid(player, profile)
	end)
	-- Prompt time: never sell a boost that does nothing, and keep the bank bounded.
	Receipts.SetPromptCheck(L.productKey, function(player: Player): (boolean, string?)
		local profile = PlayerData.Get(player)
		if not profile then
			return false, "NotReady"
		end
		local s = stateOf(profile)
		if s.Paid + L.seconds > L.maxPaidSeconds then
			return false, "MaxStock"
		end
		if EggHatch.IsAtMaxLuck(player) and not LuckyMath.running(s, true) then
			return false, "MaxLuck"
		end
		return true, nil
	end)

	Net.Handle("LuckyHour.Preview", { rate = newConfig.rates.LuckyHourPreview, args = {}, handler = preview })

	PlayerData.Loaded:Connect(function(player: Player, profile: any)
		stateOf(profile)
		publish(player, profile)
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		lastSaved[player] = nil
	end)
	-- The countdown: only while the player is in the game.
	task.spawn(function()
		local last = os.clock()
		while true do
			task.wait(1)
			local now = os.clock()
			local dt = math.min(now - last, 5)
			last = now
			for _, player in Players:GetPlayers() do
				local profile = PlayerData.Get(player)
				if profile then
					local s = stateOf(profile)
					local before = LuckyMath.running(s, Policy.CanBuyPaidRandom(player))
					if before then
						LuckyMath.consume(s, dt, Policy.CanBuyPaidRandom(player))
						local after = LuckyMath.running(s, Policy.CanBuyPaidRandom(player))
						if after ~= before or now - (lastSaved[player] or 0) >= L.saveEverySeconds then
							lastSaved[player] = now
							PlayerData.MarkDirty(profile)
						end
						publish(player, profile)
					end
				end
			end
		end
	end)
end

return LuckyHourService
