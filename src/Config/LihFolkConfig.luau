--!strict
-- Dig for Animals: LihFolkConfig
-- Install: ReplicatedStorage/LihFolkConfig (ModuleScript)
--
-- DERIVED from GameConfig so that no number is typed twice. The LihFolk
-- library modules read their sections from here; humans edit GameConfig.
-- Status: run in Studio (Phases 1-2): snacks bought through Shop.Buy from a client.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameConfig = require(ReplicatedStorage:WaitForChild("Game"):WaitForChild("GameConfig"))

local Config = {}

Config.PlayerData = {
	storeName = GameConfig.Data.storeName,
	schemaVersion = GameConfig.Data.schemaVersion,
	migrations = {},
}

Config.Currency = {
	currencies = GameConfig.Currency,
	-- The library caps the product of all earn multipliers (default 1000). The
	-- last rebirth's multiplier must fit under it, or the last rebirths would
	-- silently add nothing.
	maxMultiplier = GameConfig.Rebirth.multiplierBase ^ GameConfig.Rebirth.maxRebirths,
}

-- Animals are unique items (one GUID each). Snacks are stackable items.
local items: { [string]: any } = {}
for id, animal in GameConfig.Animals :: { [string]: any } do
	items[id] = { name = animal.name, stackable = false, tradable = true }
end
for id, snack in GameConfig.Snacks :: { [string]: any } do
	if id ~= "None" then
		items[id] = { name = snack.name, stackable = true, maxStack = 999, tradable = false }
	end
end

Config.Inventory = {
	uniqueCapacity = GameConfig.Limits.maxAnimalsOwned,
	maxEquipped = 0, -- animals live in the burrow; nothing is "equipped"
	items = items,
}

-- EggHatch is installed as the single luck authority (GetEffectiveLuck, timed
-- boosts, policy exclusion, EffectiveLuck attribute). The game has no eggs:
-- den rolls go through DenService on top of Odds.
Config.Eggs = {
	-- the luck's one upper bound: Luck.cap in the ranked roll, Roll.ceiling in D3's rarest-first roll (no cap)
	maxLuck = GameConfig.Roll.maxLuck,
	eggs = {},
}

-- Snacks are sold for coins through the LihFolk Shop: item "Snack_<id>".
-- Price and reward come from GameConfig.Snacks; the client sends only intent.
local shopItems: { [string]: any } = {}
for id, snack in GameConfig.Snacks :: { [string]: any } do
	if id ~= "None" and not snack.robux then -- the Rainbow Cake is never sold for coins
		shopItems[`Snack_{id}`] = {
			price = { currency = "Coins", amount = snack.price },
			reward = { kind = "item", item = id, count = 1 },
			maxQuantity = GameConfig.SnackShop.maxPerPurchase,
		}
	end
end

Config.Shop = {
	items = shopItems,
	-- S5: the launch passes (ids in GameConfig.PassIds). x2 Coins is a paid modifier on the path to luck (coins buy
	-- shovels and snacks), so the Shop refuses its prompt to accounts that may not buy paid random items.
	passes = {
		DoubleCoins = { id = GameConfig.PassIds.DoubleCoins, paidModifier = true },
		FastDig = { id = GameConfig.PassIds.FastDig },
		Vip = { id = GameConfig.PassIds.Vip },
	},
}

-- Developer Products (the one ProcessReceipt: LihFolk Receipts). The ids live in GameConfig.ProductIds (0 until Max
-- creates the product); prices are never stored (the client shows GetProductInfoAsync's PriceInRobux).
local ids = GameConfig.ProductIds :: { [string]: number }
local products: { [string]: any } = {
	-- Lucky Hour (GameConfig.LuckyHour): a luck modifier, so paidRandom (the Shop's prompt path gates it on
	-- PolicyService, failing closed).
	LuckyHour = { id = ids.LuckyHour or 0, paidRandom = true, custom = "LuckyHour" },
	-- The Rainbow Cake (GameConfig.Snacks.RainbowCake): one bought cake per purchase, a luck modifier (paidRandom).
	RainbowCake = { id = ids.RainbowCake or 0, paidRandom = true, reward = { kind = "item", item = "RainbowCake", count = 1 } },
}
-- Round 24 (Max, 2026-12-05). Rainbow Cake packs: the same paid random item, more cakes a purchase.
for _, pack in GameConfig.RainbowCake.packs :: { any } do
	products[pack.productKey] = { id = ids[pack.productKey] or 0, paidRandom = true, reward = { kind = "item", item = GameConfig.RainbowCake.paidId, count = pack.count } }
end
-- The training ladder: a fixed multiplier (not random, no gate). Each step's grant is registered under its own key
-- (TrainingService).
for _, key in GameConfig.Training.productKeys :: { string } do
	products[key] = { id = ids[key] or 0, custom = key }
end
-- Coin packs: the grant is the buyer's own income (CoinPackService), registered under the pack's key. paidRandom:
-- bought coins can buy luck (shovels, snacks), so an account that may not buy paid random items cannot buy coins.
for _, pack in GameConfig.CoinPacks.packs :: { any } do
	products[pack.id] = { id = ids[pack.id] or 0, paidRandom = true, custom = pack.id }
end

Config.Receipts = {
	products = products,
}

return Config
