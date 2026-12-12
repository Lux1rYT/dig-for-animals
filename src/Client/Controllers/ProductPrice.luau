--!strict
-- Dig for Animals: ProductPrice (client helper)
-- Install: StarterPlayerScripts/Client/Controllers/ProductPrice (ModuleScript)
--
-- Roblox's own price of a Developer Product, by its key in LihFolkConfig.Receipts.products. A price is never stored in
-- the game (regional pricing): it is asked from Roblox at runtime and kept only for this session.
--   ProductPrice.get(key)        the price already known, or nil (not asked yet, no product id yet, or no answer)
--   ProductPrice.fetch(key)      asks Roblox if needed (YIELDS); returns the price or nil
--   ProductPrice.load(keys, done)  fetches several in the background, then calls done() once
--   ProductPrice.onSale(key)     true when the product has an id (it may still have no price yet)
-- S5: a game pass's key (LihFolkConfig.Shop.passes: DoubleCoins, FastDig, Vip) works the same way (InfoType.GamePass).
-- Status: reviewed, not run (no product or pass has an id yet, so every price is nil).

local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LihFolkConfig = require(ReplicatedStorage:WaitForChild("LihFolkConfig")) :: any

local ProductPrice = {}

local prices: { [string]: number } = {}
local RETRY_SECONDS = 30
local askedAt: { [string]: number } = {}

local function idOf(key: string): (number, Enum.InfoType)
	local product = LihFolkConfig.Receipts.products[key]
	if product then
		return if type(product.id) == "number" then product.id else 0, Enum.InfoType.Product
	end
	local pass = LihFolkConfig.Shop.passes[key]
	return if pass and type(pass.id) == "number" then pass.id else 0, Enum.InfoType.GamePass
end

function ProductPrice.onSale(key: string): boolean
	return idOf(key) > 0
end

function ProductPrice.get(key: string): number?
	return prices[key]
end

function ProductPrice.fetch(key: string): number?
	local known = prices[key]
	if known then
		return known
	end
	local id, infoType = idOf(key)
	if id <= 0 then
		return nil
	end
	local now = os.clock()
	if askedAt[key] and now - askedAt[key] < RETRY_SECONDS then
		return nil -- Roblox did not answer a moment ago: do not ask on every redraw
	end
	askedAt[key] = now
	local ok, info = pcall(function()
		return (MarketplaceService :: any):GetProductInfoAsync(id, infoType)
	end)
	if not ok then
		ok, info = pcall(function()
			return MarketplaceService:GetProductInfo(id, infoType)
		end)
	end
	if ok and type(info) == "table" and type(info.PriceInRobux) == "number" then
		prices[key] = info.PriceInRobux
		return info.PriceInRobux
	end
	return nil
end

function ProductPrice.load(keys: { string }, done: (() -> ())?)
	task.spawn(function()
		for _, key in keys do
			ProductPrice.fetch(key)
		end
		if done then
			done()
		end
	end)
end

return ProductPrice
