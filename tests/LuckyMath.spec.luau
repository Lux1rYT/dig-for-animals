--!nonstrict
-- Dig for Animals spec: LuckyMath (Lucky Hour: one x2 at a time, paid time first, free time for everyone). Pure.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Game = ReplicatedStorage:WaitForChild("Game")
local LuckyMath = require(Game.Pure.LuckyMath)
local GameConfig = require(Game.GameConfig)

return function()
	describe("GameConfig.LuckyHour", function()
		it("is valid and fits the luck cap's room for one boost", function()
			LuckyMath.validate(GameConfig.LuckyHour, GameConfig.Luck)
			expect(GameConfig.LuckyHour.multiplier).to.equal(2)
			expect(GameConfig.LuckyHour.seconds).to.equal(900)
		end)
	end)

	describe("LuckyMath", function()
		it("runs one boost at a time: paid first, then free, never both", function()
			local s = { Paid = 10, Free = 5 }
			expect(LuckyMath.consume(s, 4, true)).to.equal("paid")
			expect(s.Paid).to.equal(6)
			expect(s.Free).to.equal(5)
			LuckyMath.consume(s, 10, true)
			expect(s.Paid).to.equal(0)
			expect(LuckyMath.running(s, true)).to.equal("free")
			LuckyMath.consume(s, 9, true)
			expect(s.Free).to.equal(0)
			expect(LuckyMath.running(s, true)).to.equal(nil)
		end)
		it("never runs paid time for a player who may not use paid luck: the free time runs instead", function()
			local s = { Paid = 100, Free = 20 }
			expect(LuckyMath.running(s, false)).to.equal("free")
			LuckyMath.consume(s, 5, false)
			expect(s.Paid).to.equal(100)
			expect(s.Free).to.equal(15)
			expect(LuckyMath.running({ Paid = 100, Free = 0 }, false)).to.equal(nil)
		end)
		it("the Rainbow Cake's throw: the usual capped luck x100, the cap lifted to x3,200 for it", function()
			expect(LuckyMath.lifted(1.65, 32, 100)).to.be.near(165, 1e-9)
			expect(LuckyMath.lifted(16 * 2, 32, 100)).to.equal(3200) -- Lucky Hour's x2 counts inside the cap
			expect(LuckyMath.lifted(50, 32, 100)).to.equal(3200) -- never past cap x mult
			expect(LuckyMath.lifted(0.5, 32, 100)).to.equal(100)
		end)
		it("keeps the Rainbow Cake out of the coin ladder: Robux only, kept through a rebirth, both stacks alike", function()
			local paid, free = GameConfig.Snacks.RainbowCake, GameConfig.Snacks.RainbowCakeFree
			expect(paid.paid).to.equal(true)
			expect(free.paid).to.equal(false)
			for _, def in { paid, free } do
				expect(def.luck).to.equal(100)
				expect(def.liftsCap and def.perfectBar and def.robux).to.equal(true)
			end
			expect(table.find(GameConfig.SnackOrder, "RainbowCake")).to.equal(nil)
			expect(table.find(GameConfig.SnackOrder, "RainbowCakeFree")).to.equal(nil)
			expect(GameConfig.Snacks.Carrot.luck).to.equal(1.1) -- the Carrot stays the plain coin snack
		end)
		it("earns a free Lucky Hour every N throws", function()
			expect(LuckyMath.freeDue(200, 200)).to.equal(true)
			expect(LuckyMath.freeDue(400, 200)).to.equal(true)
			expect(LuckyMath.freeDue(199, 200)).to.equal(false)
			expect(LuckyMath.freeDue(0, 200)).to.equal(false)
			expect(LuckyMath.freeDue(200, 0)).to.equal(false)
		end)
	end)
end
