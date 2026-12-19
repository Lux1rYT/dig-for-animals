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
local asking: { [string]: boolean } = {} -- a request to Roblox is on its way for this key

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
	if asking[key] then
		-- another caller is asking Roblox now: wait for that answer rather than report no price
		while asking[key] do
			task.wait()
		end
		return prices[key]
	end
	local now = os.clock()
	if askedAt[key] and now - askedAt[key] < RETRY_SECONDS then
		return nil -- Roblox did not answer a moment ago: do not ask on every redraw
	end
	askedAt[key] = now
	asking[key] = true
	local ok, info = pcall(function()
		return (MarketplaceService :: any):GetProductInfoAsync(id, infoType)
	end)
	if not ok then
		ok, info = pcall(function()
			return MarketplaceService:GetProductInfo(id, infoType)
		end)
	end
	asking[key] = nil
	if ok and type(info) == "table" and type(info.PriceInRobux) == "number" then
		prices[key] = info.PriceInRobux
		return info.PriceInRobux
	end
	return nil
end

-- Every key at once (one after another, the SHOP's first open waited for each key in turn: Max's phone test, 2026-12-18).
function ProductPrice.load(keys: { string }, done: (() -> ())?)
	local left = #keys
	if left == 0 then
		if done then
			task.spawn(done)
		end
		return
	end
	for _, key in keys do
		task.spawn(function()
			pcall(ProductPrice.fetch, key)
			left -= 1
			if left == 0 and done then
				done()
			end
		end)
	end
end

return ProductPrice
