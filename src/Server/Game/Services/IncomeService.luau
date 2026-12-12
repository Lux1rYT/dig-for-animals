--!strict
-- Dig for Animals: IncomeService
-- Install: ServerScriptService/Game/Services/IncomeService (ModuleScript)
--
-- Burrow income. One server loop adds coins for every loaded player; clients
-- only display the IncomePerSecond attribute. Coins are whole numbers, so the
-- fractional part is carried per player instead of being lost every tick.
-- Offline earnings (decision Q9): the server notes "last seen" every
-- lastSeenEverySeconds and when the player leaves; on the next join it pays a
-- capped share of the rate they had. Attributes OfflineCoins and
-- OfflineSeconds tell the client what was paid, for a welcome-back banner.
-- Status: run in Studio. Offline pay run through DevTools (1 h, 30 s, 24 h cap), and after real rejoins of the published place on 2026-11-26 (OfflineCoins 4,320 at one join).

local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")

local Lib = ServerScriptService:WaitForChild("LihFolk") :: any
local PlayerData = require(Lib.PlayerData)
local Currency = require(Lib.Currency)
local IncomeMath = require(game:GetService("ReplicatedStorage"):WaitForChild("Game"):WaitForChild("Pure"):WaitForChild("IncomeMath"))
local BurrowService = require(script.Parent.BurrowService)
local PassService = require(script.Parent.PassService) -- S5: the x2 Coins pass

local COINS = "Coins"
local MAX_STEP_SECONDS = 5 -- a long hitch never pays out more than this at once

local IncomeService = {}

local carry: { [Player]: number } = {}
local started = false
local cfg: any = nil

-- Pays for time away. Runs once per join, after the profile has loaded.
-- Also used by the Studio-only DevTools to test it without a published place.
function IncomeService.PayOffline(player: Player): number
	local profile = PlayerData.Get(player)
	if not profile or not cfg then
		return 0
	end
	local burrow = profile.Data.Burrow
	local lastSeen = burrow.LastSeen
	local now = os.time()
	burrow.LastSeen = now
	PlayerData.MarkDirty(profile)
	if type(lastSeen) ~= "number" or lastSeen <= 0 or lastSeen > now then
		return 0 -- a new profile, or a clock that went backwards
	end
	local rate = BurrowService.RateOfProfile(profile) * Currency.GetMultiplier(player, COINS) * PassService.IncomeMultiplier(player)
	local coins = IncomeMath.offline(rate, now - lastSeen, cfg)
	if coins >= 1 and Currency.Add(player, COINS, coins, "offline") then
		player:SetAttribute("OfflineCoins", coins)
		player:SetAttribute("OfflineSeconds", math.min(now - lastSeen, cfg.offlineMaxSeconds))
		return coins
	end
	return 0
end

local function tick(dt: number)
	for _, player in Players:GetPlayers() do
		if PlayerData.Get(player) then
			local multiplier = Currency.GetMultiplier(player, COINS) * PassService.IncomeMultiplier(player)
			local perSecond = BurrowService.IncomeRate(player) * multiplier
			if player:GetAttribute("IncomePerSecond") ~= perSecond then
				player:SetAttribute("IncomePerSecond", perSecond)
			end
			if perSecond > 0 then
				local total = (carry[player] or 0) + perSecond * dt
				local whole = math.floor(total)
				if whole >= 1 and Currency.Add(player, COINS, whole, "burrow") then
					total -= whole
				end
				carry[player] = total
			end
		end
	end
end

function IncomeService.Init(config: any)
	assert(not started, "IncomeService.Init called twice")
	assert(config.tickSeconds >= 0.25, "IncomeService: tickSeconds must be at least 0.25")
	assert(config.offlineShare >= 0 and config.offlineShare <= 1, "IncomeService: offlineShare must be 0..1")
	assert(config.offlineMaxSeconds >= 0 and config.offlineMinSeconds >= 0 and config.lastSeenEverySeconds >= 5, "IncomeService: bad offline numbers")
	started = true
	cfg = config
	-- Runs after BurrowService's Loaded handler (it was connected first), so
	-- the burrow is reconciled before its rate is read.
	PlayerData.Loaded:Connect(function(player: Player)
		IncomeService.PayOffline(player)
	end)
	PlayerData.Releasing:Connect(function(_player: Player, profile: any)
		profile.Data.Burrow.LastSeen = os.time()
	end)
	task.spawn(function()
		while true do
			task.wait(config.lastSeenEverySeconds)
			local now = os.time()
			for _, player in Players:GetPlayers() do
				local profile = PlayerData.Get(player)
				if profile then
					profile.Data.Burrow.LastSeen = now
					PlayerData.MarkDirty(profile)
				end
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		carry[player] = nil
	end)
	task.spawn(function()
		local last = os.clock()
		while true do
			task.wait(config.tickSeconds)
			local now = os.clock()
			local dt = math.min(now - last, MAX_STEP_SECONDS)
			last = now
			tick(dt)
		end
	end)
end

return IncomeService
