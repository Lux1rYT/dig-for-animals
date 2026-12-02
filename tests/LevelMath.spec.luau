--!nonstrict
-- Dig for Animals spec: LevelMath (Max's three levels per biome, 2026-12-02). Pure logic.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Game = ReplicatedStorage:WaitForChild("Game")
local LevelMath = require(Game.Pure.LevelMath)
local DigMath = require(Game.Pure.DigMath)
local GameConfig = require(Game.GameConfig)
local Fixture = require(script.Parent.WorldFixture)

local L = GameConfig.Levels

return function()
	local rows = Fixture.rows()

	describe("GameConfig.Levels", function()
		it("is valid: every biome has a rising gate per level, level I at its powerRequired", function()
			LevelMath.validate(rows, L)
			expect(L.count).to.equal(3)
			expect(L.holdRarestToLastLevel).to.equal(false)
		end)
		it("asks the rebirth for a level that exists", function()
			local R = GameConfig.Rebirth
			expect(R.needsLevel >= 1 and R.needsLevel <= L.count).to.equal(true)
			expect(LevelMath.gate(rows[R.needsBiome], R.needsLevel) > rows[R.needsBiome].powerRequired).to.equal(true)
		end)
	end)

	describe("LevelMath.bounds", function()
		it("cuts each band in thirds from its top: the lines about 43 and 85 studs above its bottom", function()
			for i = 2, #rows do
				local b = LevelMath.bounds(rows[i], 3)
				expect(b[1].from).to.equal(rows[i].from)
				expect(b[3].to).to.equal(rows[i].to)
				expect(rows[i].to - b[3].from).to.be.near(128 / 3, 0.01)
				expect(rows[i].to - b[2].from).to.be.near(256 / 3, 0.01)
			end
			-- biome 1's level I also holds the 8 studs under the resting floor
			local b1 = LevelMath.bounds(rows[1], 3)
			expect(b1[1].from).to.equal(0)
			expect(rows[1].to - b1[3].from).to.be.near(128 / 3, 0.01)
		end)
		it("puts every depth of a biome in exactly one level", function()
			local row = rows[3]
			local b = LevelMath.bounds(row, 3)
			for d = row.from, row.to - 0.01, 3.7 do
				local level = LevelMath.at(row, d, 3)
				expect(d >= b[level].from and d < b[level].to + 1e-9).to.equal(true)
			end
		end)
	end)

	describe("gates", function()
		it("opens levels one at a time and stops digging at the deepest open level's floor", function()
			local row = rows[1]
			local b = LevelMath.bounds(row, 3)
			expect(LevelMath.openLevels(row, 0)).to.equal(1)
			expect(LevelMath.floor(row, 0, 3)).to.equal(b[1].to)
			expect(LevelMath.openLevels(row, row.levelPower[2])).to.equal(2)
			expect(LevelMath.floor(row, row.levelPower[2], 3)).to.equal(b[2].to)
			expect(LevelMath.floor(row, 1e12, 3)).to.equal(row.to)
			expect(LevelMath.openLevels(rows[2], 0)).to.equal(0)
		end)
		it("names the next gate across biomes, and nothing once all are open", function()
			local b, l, need = LevelMath.next(rows, 0)
			expect(b).to.equal(1)
			expect(l).to.equal(2)
			expect(need).to.equal(rows[1].levelPower[2])
			b, l = LevelMath.next(rows, rows[1].levelPower[3])
			expect(b).to.equal(2)
			expect(l).to.equal(1)
			expect(LevelMath.next(rows, 1e12)).to.equal(nil)
		end)
		it("keeps the biome gates where DigMath reads them (level I = powerRequired)", function()
			for i, row in rows do
				expect(DigMath.openLayer(row.levelPower[1], rows) >= i).to.equal(true)
			end
		end)
		it("keeps the first dive's scripted dens inside biome 1's level I, where a new player digs", function()
			local floor = LevelMath.floor(rows[1], 0, L.count) - GameConfig.Dive.denMargin
			for _, den in GameConfig.Onboarding.firstDive do
				expect(den.depth < floor).to.equal(true)
			end
		end)
		it("raises the luck a step per level", function()
			expect(LevelMath.luck(L, 1)).to.equal(1)
			expect(LevelMath.luck(L, 3)).to.be.near(1 + 2 * L.luckStep)
			expect(LevelMath.roman(2)).to.equal("II")
		end)
	end)
end
