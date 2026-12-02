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
	maxLuck = GameConfig.Luck.cap,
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
	passes = {}, -- Phase 5
}

Config.Receipts = {
	products = {
		-- Lucky Hour (GameConfig.LuckyHour): a luck modifier, so paidRandom (the Shop's prompt path gates it on
		-- PolicyService, failing closed). id 0 until Max creates the Developer Product on the Creator Dashboard; prices
		-- are never stored here (the client shows GetProductInfoAsync's PriceInRobux).
		LuckyHour = { id = 0, paidRandom = true, custom = "LuckyHour" },
		-- The Rainbow Cake (GameConfig.Snacks.RainbowCake): one bought cake per purchase, a luck modifier (paidRandom).
		-- id 0 until Max creates the Developer Product.
		RainbowCake = { id = 0, paidRandom = true, reward = { kind = "item", item = "RainbowCake", count = 1 } },
	},
}

return Config
