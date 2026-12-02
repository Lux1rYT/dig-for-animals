--!nonstrict
-- Dig for Animals spec: CoaxMath. Pure logic only.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Game = ReplicatedStorage:WaitForChild("Game")
local CoaxMath = require(Game.Pure.CoaxMath)
local GameConfig = require(Game.GameConfig)

local CLASS = { durationMs = 2000, windowMs = 300 }

return function()
	describe("CoaxMath.judge", function()
		it("accepts taps inside the window and rejects the rest", function()
			expect(CoaxMath.judge(2000, CLASS)).to.equal(true)
			expect(CoaxMath.judge(1700, CLASS)).to.equal(true)
			expect(CoaxMath.judge(2300, CLASS)).to.equal(true)
			expect(CoaxMath.judge(1699, CLASS)).to.equal(false)
			expect(CoaxMath.judge(2301, CLASS)).to.equal(false)
			expect(CoaxMath.judge(0, CLASS)).to.equal(false)
		end)
		it("accepts any tap when generous, but never NaN", function()
			expect(CoaxMath.judge(5, CLASS, true)).to.equal(true)
			expect(CoaxMath.judge(9999, CLASS, true)).to.equal(true)
			expect(CoaxMath.judge(0 / 0, CLASS, true)).to.equal(false)
			expect(CoaxMath.judge(0 / 0, CLASS)).to.equal(false)
		end)
	end)

	describe("CoaxMath.plausible", function()
		it("needs the server to have waited about as long as the tap claims", function()
			expect(CoaxMath.plausible(2000, 2100, 350, 2500)).to.equal(true) -- normal: server a little ahead
			expect(CoaxMath.plausible(2000, 1700, 350, 2500)).to.equal(true) -- inside the early tolerance
			expect(CoaxMath.plausible(2000, 300, 350, 2500)).to.equal(false) -- claims 2 s after 0.3 s
			expect(CoaxMath.plausible(2000, 4600, 350, 2500)).to.equal(false) -- far too late
		end)
		it("rejects negative and NaN times", function()
			expect(CoaxMath.plausible(-1, 100, 350, 2500)).to.equal(false)
			expect(CoaxMath.plausible(0 / 0, 100, 350, 2500)).to.equal(false)
		end)
		it("makes an instant perfect tap impossible for every class", function()
			local coax = GameConfig.Coax
			for _, class in coax.classes do
				expect(CoaxMath.plausible(class.durationMs, 50, coax.earlyToleranceMs, coax.lateToleranceMs)).to.equal(false)
			end
		end)
	end)

	describe("CoaxMath.ringScale", function()
		it("is 1 at the perfect moment and larger before it", function()
			expect(CoaxMath.ringScale(2000, CLASS)).to.be.near(1)
			expect(CoaxMath.ringScale(0, CLASS)).to.be.near(3)
			expect(CoaxMath.ringScale(1000, CLASS) > 1).to.equal(true)
			expect(CoaxMath.ringScale(99999, CLASS)).to.be.near(0.4)
		end)
	end)

	describe("GameConfig coax classes", function()
		it("give every rarity a class, harder for rarer animals", function()
			local coax = GameConfig.Coax
			local lastWindow = math.huge
			for _, rarity in GameConfig.RarityOrder do
				local class = coax.classes[coax.classByRarity[rarity]]
				expect(class ~= nil).to.equal(true)
				expect(class.windowMs <= lastWindow).to.equal(true)
				expect(class.windowMs > 0 and class.durationMs > class.windowMs).to.equal(true)
				lastWindow = class.windowMs
			end
		end)
	end)
end
