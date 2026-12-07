--!nonstrict
-- Dig for Animals spec: PaidMath (round 24's paid items: the training ladder, coin packs, Rainbow Cake packs). Pure.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Game = ReplicatedStorage:WaitForChild("Game")
local PaidMath = require(Game.Pure.PaidMath)
local GameConfig = require(Game.GameConfig)
local LihFolkConfig = require(ReplicatedStorage:WaitForChild("LihFolkConfig"))

return function()
	local T, C, R = GameConfig.Training, GameConfig.CoinPacks, GameConfig.RainbowCake
	local products = LihFolkConfig.Receipts.products
	local STEPS = { 2, 4, 8, 16 }

	describe("round 24's config", function()
		it("is valid against the Receipts products", function()
			PaidMath.validate(T, C, R, products)
		end)
		it("stops the training ladder at x16: four products (Max's pick)", function()
			expect(#T.steps).to.equal(4)
			expect(T.steps[1]).to.equal(2)
			expect(T.steps[#T.steps]).to.equal(16)
			expect(#T.productKeys).to.equal(4)
		end)
		it("gates what can reach a roll and nothing else", function()
			for _, key in T.productKeys do
				expect(products[key].paidRandom).never.to.equal(true) -- a fixed multiplier: no gate
			end
			for _, pack in C.packs do
				expect(products[pack.id].paidRandom).to.equal(true) -- bought coins can buy luck
			end
			for _, pack in R.packs do
				expect(products[pack.productKey].paidRandom).to.equal(true)
			end
		end)
		it("sells four coin packs (1 hour, 5 hours, 15 hours, 2 days) and cake packs of 3 and 10", function()
			local hours = {}
			for _, pack in C.packs do
				table.insert(hours, pack.hours)
			end
			expect(table.concat(hours, ",")).to.equal("1,5,15,48")
			expect(R.packs[1].count).to.equal(3)
			expect(R.packs[2].count).to.equal(10)
			expect(products[R.packs[2].productKey].reward.count).to.equal(10)
			expect(products[R.packs[2].productKey].reward.item).to.equal(R.paidId)
		end)
		it("stores no price and every id in one table", function()
			for key, def in products do
				expect(def.price).to.equal(nil)
				expect(def.robux).to.equal(nil)
				expect(GameConfig.ProductIds[key]).to.be.ok()
				expect(def.id).to.equal(GameConfig.ProductIds[key])
			end
		end)
	end)

	describe("the training ladder", function()
		it("repairs a saved value to a real step", function()
			expect(PaidMath.owned(STEPS, nil)).to.equal(1)
			expect(PaidMath.owned(STEPS, 0)).to.equal(1)
			expect(PaidMath.owned(STEPS, 3)).to.equal(2)
			expect(PaidMath.owned(STEPS, 8)).to.equal(8)
			expect(PaidMath.owned(STEPS, 64)).to.equal(16) -- a save from a longer ladder
			expect(PaidMath.owned(STEPS, 0 / 0)).to.equal(1)
			expect(PaidMath.owned(STEPS, "16")).to.equal(1)
		end)
		it("offers only the next step, and nothing at the top", function()
			local i, m = PaidMath.nextStep(STEPS, 1)
			expect(i).to.equal(1)
			expect(m).to.equal(2)
			i, m = PaidMath.nextStep(STEPS, 4)
			expect(i).to.equal(3)
			expect(m).to.equal(8)
			i, m = PaidMath.nextStep(STEPS, 16)
			expect(i).to.equal(nil)
			expect(m).to.equal(nil)
		end)
		it("is bought in order: a step is refused unless it is the next one", function()
			expect(PaidMath.canBuy(STEPS, 1, 2)).to.equal(true)
			expect(PaidMath.canBuy(STEPS, 1, 4)).to.equal(false) -- skipping
			expect(PaidMath.canBuy(STEPS, 1, 16)).to.equal(false)
			expect(PaidMath.canBuy(STEPS, 4, 4)).to.equal(false) -- owned
			expect(PaidMath.canBuy(STEPS, 4, 2)).to.equal(false) -- below
			expect(PaidMath.canBuy(STEPS, 4, 8)).to.equal(true)
			expect(PaidMath.canBuy(STEPS, 16, 16)).to.equal(false)
			expect(PaidMath.canBuy(STEPS, 2, 3)).to.equal(false) -- not a step
		end)
		it("never refuses a paid receipt: the owned step becomes at least the one paid for, and never drops", function()
			expect(PaidMath.afterReceipt(STEPS, 1, 2)).to.equal(2)
			expect(PaidMath.afterReceipt(STEPS, 1, 8)).to.equal(8) -- out of order all the same: the money was taken
			expect(PaidMath.afterReceipt(STEPS, 8, 2)).to.equal(8) -- a late or repeated receipt
			expect(PaidMath.afterReceipt(STEPS, 16, 16)).to.equal(16)
		end)
	end)

	describe("coin packs", function()
		local P = { floorPerSecond = 10, quoteSeconds = 900 }
		it("pay the hours of the buyer's own income, in whole coins", function()
			expect(PaidMath.packAmount(34000, 1, P, 1e15)).to.equal(34000 * 3600)
			expect(PaidMath.packAmount(34000, 48, P, 1e15)).to.equal(34000 * 3600 * 48)
			expect(PaidMath.packAmount(12.5, 1, P, 1e15)).to.equal(45000)
		end)
		it("never go under the floor, for a player with no income", function()
			expect(PaidMath.packAmount(0, 1, P, 1e15)).to.equal(36000)
			expect(PaidMath.packAmount(3, 5, P, 1e15)).to.equal(180000)
			expect(PaidMath.packAmount(0 / 0, 1, P, 1e15)).to.equal(36000)
			expect(PaidMath.packAmount(-5, 1, P, 1e15)).to.equal(36000)
		end)
		it("never pass the coin ceiling", function()
			expect(PaidMath.packAmount(1e14, 48, P, 1e15)).to.equal(1e15)
		end)
		it("grant the larger of the quote and the amount at the receipt", function()
			expect(PaidMath.grantAmount(1000, 100, 160, 800, P)).to.equal(1000) -- income fell: the quote stands
			expect(PaidMath.grantAmount(1000, 100, 160, 1500, P)).to.equal(1500) -- income rose: the larger
			expect(PaidMath.grantAmount(nil, nil, 160, 800, P)).to.equal(800) -- no quote
		end)
		it("drop a quote that is too old or malformed", function()
			expect(PaidMath.grantAmount(1000, 100, 100 + 901, 800, P)).to.equal(800)
			expect(PaidMath.grantAmount(1000, 100, 100 + 900, 800, P)).to.equal(1000)
			expect(PaidMath.grantAmount(1000, 500, 100, 800, P)).to.equal(800) -- a quote from the future
			expect(PaidMath.grantAmount(0 / 0, 100, 160, 800, P)).to.equal(800)
			expect(PaidMath.grantAmount(1e300, 100, 160, 800, P)).to.equal(800)
			expect(PaidMath.grantAmount(-5, 100, 160, 800, P)).to.equal(800)
		end)
		it("spend bought coins first, and never count them toward a rebirth", function()
			expect(PaidMath.spendBought(1000, 300)).to.equal(700)
			expect(PaidMath.spendBought(1000, 5000)).to.equal(0)
			expect(PaidMath.spendBought(1000, -50)).to.equal(1000)
			expect(PaidMath.rebirthCoins(224e6, 124e6)).to.equal(100e6) -- 100M earned and a 124M pack: the rebirth's 100M is covered
			expect(PaidMath.rebirthCoins(184e6, 124e6)).to.equal(60e6) -- 60M earned and the same pack: not covered
			expect(PaidMath.rebirthCoins(50, 500)).to.equal(0)
		end)
		it("a first rebirth cannot be paid by a pack alone", function()
			local cost = GameConfig.Rebirth.baseCost
			local pack = PaidMath.packAmount(34000, 48, C, GameConfig.Limits.currencyCeiling) -- far above the cost
			expect(pack > cost).to.equal(true)
			expect(PaidMath.rebirthCoins(pack, pack) >= cost).to.equal(false)
		end)
	end)
end
