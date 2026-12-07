--!strict
-- Dig for Animals: CoinPackService
-- Install: ServerScriptService/Game/Services/CoinPackService (ModuleScript)
--
-- Coin packs (round 24; Max approved proposal R24 on 2026-12-05, "Yes, your picks": coin packs go in, but bought coins
-- cannot pay a rebirth and do not count on the coins leaderboard). A pack is `hours` of the buyer's OWN coins per
-- second (the plot's income x the rebirth multiplier, never under GameConfig.CoinPacks.floorPerSecond).
--   * Each pack is its own Developer Product (the pack's id is its key), prompted only through the LihFolk path
--     (Shop.PromptProduct) and granted only by the one ProcessReceipt (Receipts), the PurchaseId saved in the same write.
--   * One function gives the amount: amountOf(). The shop's card (CoinPacks.Quote) and the grant both call it, so the
--     amount shown is the amount granted. At the prompt the server saves what it quoted; the receipt grants the larger
--     of that quote (while it is not older than quoteSeconds) and the amount at that moment, so a player never gets
--     less than the card said. A rebirth clears the quotes (the income they came from is gone).
--   * A paid receipt is never refused. The prompt refuses a pack that would not fit under the coin ceiling.
--   * Sold under the paid-random gate (LihFolkConfig: paidRandom): bought coins can buy luck (shovels, snacks), so an
--     account that may not buy paid random items cannot buy coins (PolicyService, failing closed, in Shop's prompt path).
--   * Bought coins are added with Currency.Set, which does not count them as "earned": the coins leaderboard reads
--     earned coins, so they never reach it.
--   * The slice keeps how many bought coins are still in the balance ("CoinPacks" = { Bought, Quotes }). Whenever coins
--     leave the balance (a purchase, a rebirth's reset) the bought ones leave first (PaidMath.spendBought), and a
--     rebirth can only be paid with the rest (CoinPackService.PlayCoins; RebirthService asks through Main).
-- Remote: CoinPacks.Quote() -> { enabled, allowed, perSecond, floor, bought, packs = { { id, hours, amount, fits } } }
-- Attribute: CoinsBought (bought coins still in the balance)
-- Status: run in Studio 2026-12-05 (CoinPacks.Quote from a client; the rest through DevTools Prompt and Product): the
-- quote and its grant, a grant with no quote, the refusal at the coin ceiling, bought coins leaving first on a shop
-- purchase, a rebirth refused "BoughtCoins" and then passed once played coins covered it, earned coins unchanged by a
-- pack. Not run: a real purchase, a restricted account, a player with income (only the floor amounts), a quote that
-- outlives a drop in income.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared = ReplicatedStorage:WaitForChild("LihFolk")
local GameShared = ReplicatedStorage:WaitForChild("Game")
local Lib = ServerScriptService:WaitForChild("LihFolk") :: any

local Net = require(Shared:WaitForChild("Net"))
local PaidMath = require(GameShared:WaitForChild("Pure"):WaitForChild("PaidMath"))
local PlayerData = require(Lib.PlayerData)
local Currency = require(Lib.Currency)
local Policy = require(Lib.Policy)
local Receipts = require(Lib.Receipts)
local BurrowService = require(script.Parent.BurrowService)

local COINS = "Coins"

export type Config = { packs: any, ceiling: number, rates: any }

local CoinPackService = {}

local cfg: Config? = nil
local byId: { [string]: any } = {}

local function config(): Config
	assert(cfg, "CoinPackService.Init has not run")
	return cfg :: Config
end

-- The saved state, repaired in place (an old save, an edited value).
local function stateOf(profile: any): { Bought: number, Quotes: { [string]: PaidMath.Quote } }
	local s = profile.Data.CoinPacks
	if type(s) ~= "table" then
		s = { Bought = 0, Quotes = {} }
		profile.Data.CoinPacks = s
	end
	local bought = s.Bought
	if type(bought) ~= "number" or bought ~= bought or bought < 0 or bought == math.huge then
		s.Bought = 0
	end
	if type(s.Quotes) ~= "table" then
		s.Quotes = {}
	end
	return s
end

local function publish(player: Player, profile: any)
	player:SetAttribute("CoinsBought", stateOf(profile).Bought)
end

-- The player's own coins per second, as the income loop pays it.
local function perSecond(player: Player): number
	return BurrowService.IncomeRate(player) * Currency.GetMultiplier(player, COINS)
end

-- THE amount of a pack for this player now. The card and the grant both use it.
local function amountOf(player: Player, pack: any): number
	local c = config()
	return PaidMath.packAmount(perSecond(player), pack.hours, c.packs, c.ceiling)
end

-- The coins that can pay a rebirth: the balance without the bought coins still in it. nil while the profile loads.
function CoinPackService.PlayCoins(player: Player): number?
	local profile = PlayerData.Get(player)
	local balance = Currency.Get(player, COINS)
	if not profile or not balance or not cfg then
		return balance
	end
	return PaidMath.rebirthCoins(balance, stateOf(profile).Bought)
end

-- The Receipts grant of one pack (and DevTools' test grant). Synchronous, never refuses. Returns the coins added.
function CoinPackService.Grant(player: Player, profile: any, packId: string): (boolean, number)
	local c = config()
	local pack = byId[packId]
	local s = stateOf(profile)
	local quote = s.Quotes[packId]
	local amount = PaidMath.grantAmount(if type(quote) == "table" then quote.Amount else nil, if type(quote) == "table" then quote.At else nil, os.time(), amountOf(player, pack), c.packs)
	s.Quotes[packId] = nil
	local before = Currency.Get(player, COINS) or 0
	-- Set, not Add: bought coins are not "earned" (the coins leaderboard). Currency clamps at the ceiling.
	Currency.Set(player, COINS, math.min(before + amount, c.ceiling), `coinpack:{packId}`)
	local added = math.max((Currency.Get(player, COINS) or before) - before, 0)
	s.Bought = math.min(s.Bought + added, c.ceiling)
	publish(player, profile)
	return true, added
end

local function quote(player: Player): Net.Result
	local profile = PlayerData.Get(player)
	if not profile then
		return Net.fail("NotReady")
	end
	local c = config()
	local balance = Currency.Get(player, COINS) or 0
	local rate = perSecond(player)
	local packs = {}
	for _, pack in c.packs.packs do
		local amount = amountOf(player, pack)
		table.insert(packs, { id = pack.id, hours = pack.hours, amount = amount, fits = balance + amount <= c.ceiling })
	end
	return Net.ok({
		enabled = c.packs.enabled == true,
		allowed = Policy.CanBuyPaidRandom(player),
		perSecond = rate,
		floor = rate < c.packs.floorPerSecond, -- the amounts come from the floor, not the player's income
		bought = stateOf(profile).Bought,
		packs = packs,
	})
end

function CoinPackService.Init(newConfig: Config)
	assert(cfg == nil, "CoinPackService.Init called twice")
	assert(Currency.Exists(COINS), "CoinPackService: no Coins currency")
	cfg = newConfig
	local C = newConfig.packs

	PlayerData.RegisterSlice("CoinPacks", function()
		return { Bought = 0, Quotes = {} }
	end)

	for _, pack in C.packs do
		byId[pack.id] = pack
		local def = Receipts.GetProduct(pack.id)
		assert(def and def.paidRandom == true, `CoinPackService: the product {pack.id} must exist and be paidRandom (bought coins can buy luck)`)
		Receipts.SetCustomGrant(pack.id, function(player: Player, profile: any, _receipt: any): boolean
			return (CoinPackService.Grant(player, profile, pack.id))
		end)
		-- Prompt time: the pack must fit under the coin ceiling, and the amount on the card is saved as the quote.
		Receipts.SetPromptCheck(pack.id, function(player: Player): (boolean, string?)
			local profile = PlayerData.Get(player)
			if not profile then
				return false, "NotReady"
			end
			if C.enabled ~= true then
				return false, "Unavailable"
			end
			local amount = amountOf(player, pack)
			if (Currency.Get(player, COINS) or 0) + amount > newConfig.ceiling then
				return false, "MaxCoins"
			end
			stateOf(profile).Quotes[pack.id] = { Amount = amount, At = os.time() }
			PlayerData.MarkDirty(profile)
			return true, nil
		end)
	end

	-- Coins leaving the balance take the bought ones first; a rebirth's reset also clears the quotes.
	Currency.Changed:Connect(function(player: Player, name: string, _balance: number, delta: number, reason: any)
		if name ~= COINS then
			return
		end
		local profile = PlayerData.Get(player)
		if not profile then
			return
		end
		local s = stateOf(profile)
		if reason == "rebirth" then
			s.Quotes = {}
		end
		if delta < 0 and s.Bought > 0 then
			s.Bought = PaidMath.spendBought(s.Bought, -delta)
			PlayerData.MarkDirty(profile)
			publish(player, profile)
		end
	end)

	Net.Handle("CoinPacks.Quote", { rate = newConfig.rates.CoinPacksQuote, args = {}, handler = quote })

	PlayerData.Loaded:Connect(function(player: Player, profile: any)
		local s = stateOf(profile)
		-- never more bought coins than coins
		s.Bought = math.min(s.Bought, Currency.Get(player, COINS) or 0)
		publish(player, profile)
	end)
end

return CoinPackService
