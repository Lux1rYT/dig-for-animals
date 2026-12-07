--!strict
-- Dig for Animals: PaidMath (pure)
-- Install: ReplicatedStorage/Game/Pure/PaidMath (ModuleScript)
--
-- Round 24's paid items (Max approved proposal R24 on 2026-12-05: "Yes, your picks"). The rules that must hold whatever
-- a client sends, written once so the server, the shop's text and the specs share them.
-- The training ladder (GameConfig.Training): Dig Power per smash x2, x4, x8, x16, one Developer Product a step, bought
-- in order, kept for good and through a rebirth.
--   owned(steps, value)             a saved value repaired: the largest step not above it, or 1 (none bought)
--   nextStep(steps, owned)          (index, multiplier) of the step that may be bought now; nil at the top
--   canBuy(steps, owned, asked)     true only for the next step (checked at the prompt, never at the receipt)
--   afterReceipt(steps, owned, paidFor)  a paid receipt is never refused: the owned step becomes at least paidFor
-- Coin packs (GameConfig.CoinPacks): hours of the buyer's own income. Bought coins cannot pay a rebirth and are not
-- "earned" (the coins leaderboard reads earned coins).
--   packAmount(perSecond, hours, C, ceiling)   whole coins of a pack: the income (at least C.floorPerSecond) x the hours
--   grantAmount(quote, quotedAt, now, amountNow, C)  what a receipt grants: the larger of the amount now and the
--                                   amount quoted at the prompt, while that quote is not older than C.quoteSeconds
--   spendBought(bought, spent)      bought coins leave the balance first when coins are spent or reset
--   rebirthCoins(balance, bought)   the coins that can pay a rebirth: the balance without the bought coins in it
--   validate(T, C, cake, products)  errors on a bad config (products = LihFolkConfig.Receipts.products)
-- Status: specs in tests/PaidMath.spec.luau.

local PaidMath = {}

export type Quote = { Amount: number, At: number }

local function whole(n: any): boolean
	return type(n) == "number" and n == n and n >= 0 and n < 2 ^ 53 and math.floor(n) == n
end

function PaidMath.owned(steps: { number }, value: any): number
	if type(value) ~= "number" or value ~= value then
		return 1
	end
	local best = 1
	for _, step in steps do
		if step <= value and step > best then
			best = step
		end
	end
	return best
end

function PaidMath.nextStep(steps: { number }, owned: number): (number?, number?)
	for i, step in steps do
		if step > owned then
			return i, step
		end
	end
	return nil, nil
end

function PaidMath.canBuy(steps: { number }, owned: number, asked: number): boolean
	local _, nextOne = PaidMath.nextStep(steps, owned)
	return nextOne ~= nil and nextOne == asked
end

function PaidMath.afterReceipt(steps: { number }, owned: number, paidFor: number): number
	return math.max(PaidMath.owned(steps, owned), PaidMath.owned(steps, paidFor))
end

function PaidMath.packAmount(perSecond: number, hours: number, C: { floorPerSecond: number }, ceiling: number): number
	local rate = if type(perSecond) == "number" and perSecond == perSecond then perSecond else 0
	rate = math.max(rate, C.floorPerSecond)
	return math.clamp(math.floor(rate * hours * 3600), 1, ceiling)
end

function PaidMath.grantAmount(quote: number?, quotedAt: number?, now: number, amountNow: number, C: { quoteSeconds: number }): number
	if type(quote) == "number" and type(quotedAt) == "number" and whole(quote) and now - quotedAt <= C.quoteSeconds and now >= quotedAt then
		return math.max(quote, amountNow)
	end
	return amountNow
end

function PaidMath.spendBought(bought: number, spent: number): number
	return math.max(0, bought - math.max(spent, 0))
end

function PaidMath.rebirthCoins(balance: number, bought: number): number
	return math.max(0, balance - math.max(bought, 0))
end

function PaidMath.validate(T: any, C: any, cake: any, products: { [string]: any })
	assert(type(T.enabled) == "boolean", "GameConfig.Training needs enabled")
	assert(#T.steps >= 1 and #T.steps == #T.productKeys, "GameConfig.Training: one product key for each step")
	local last = 1
	for i, step in T.steps do
		assert(whole(step) and step > last, "GameConfig.Training.steps must be whole numbers that rise from 2")
		last = step
		local def = products[T.productKeys[i]]
		assert(def, `GameConfig.Training: Receipts has no product {T.productKeys[i]}`)
		-- A fixed multiplier is not a random item: it must not be gated like one.
		assert(def.paidRandom ~= true and def.custom == T.productKeys[i], `Training product {T.productKeys[i]}: custom grant under its own key, not paidRandom`)
	end
	assert(type(C.enabled) == "boolean", "GameConfig.CoinPacks needs enabled")
	assert(type(C.floorPerSecond) == "number" and C.floorPerSecond > 0, "GameConfig.CoinPacks.floorPerSecond must be above 0")
	assert(type(C.quoteSeconds) == "number" and C.quoteSeconds >= 60, "GameConfig.CoinPacks.quoteSeconds must be at least 60")
	local hours = 0
	for _, pack in C.packs do
		assert(type(pack.id) == "string" and type(pack.hours) == "number" and pack.hours > hours, "GameConfig.CoinPacks.packs: an id each, hours rising")
		hours = pack.hours
		local def = products[pack.id]
		assert(def, `GameConfig.CoinPacks: Receipts has no product {pack.id}`)
		-- Bought coins can buy luck (shovels, snacks), so a coin pack is sold under the paid-random gate.
		assert(def.paidRandom == true and def.custom == pack.id, `Coin pack {pack.id}: custom grant under its own key, and paidRandom`)
	end
	local count = 1
	for _, pack in cake.packs do
		assert(whole(pack.count) and pack.count > count, "GameConfig.RainbowCake.packs: counts rising from above 1")
		count = pack.count
		local def = products[pack.productKey]
		assert(def, `GameConfig.RainbowCake: Receipts has no product {pack.productKey}`)
		assert(def.paidRandom == true and def.reward and def.reward.item == cake.paidId and def.reward.count == pack.count, `Cake pack {pack.productKey}: paidRandom, and its count of {cake.paidId}`)
	end
	assert(count <= cake.maxOwned, "GameConfig.RainbowCake: the largest pack must fit maxOwned")
end

return PaidMath
