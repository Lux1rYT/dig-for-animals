--!nonstrict
-- Dig for Animals spec: PlotMath (the backpack rule, phase D1). Pure logic.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Game = ReplicatedStorage:WaitForChild("Game")
local PlotMath = require(Game.Pure.PlotMath)
local GameConfig = require(Game.GameConfig)

local function a(uid, rate, onPlot, rank)
	return { uid = uid, rate = rate, onPlot = onPlot, rank = rank or 1 }
end

return function()
	describe("PlotMath.place", function()
		it("puts a new animal on a free spot first, then in the backpack, then nowhere", function()
			expect(PlotMath.place(5, 6, 0, 10)).to.equal("plot")
			expect(PlotMath.place(6, 6, 9, 10)).to.equal("pack")
			expect(PlotMath.place(6, 6, 10, 10)).to.equal(nil)
			expect(PlotMath.room(6, 6, 10, 10)).to.equal(0)
			expect(PlotMath.room(4, 6, 7, 10)).to.equal(5)
			-- an old save over its spots still counts no negative room
			expect(PlotMath.room(8, 6, 3, 10)).to.equal(7)
		end)
	end)

	describe("PlotMath.bestPlan (EQUIP BEST)", function()
		it("keeps the best earners on the plot and counts the ones it brings out", function()
			local list = { a("a", 5, true), a("b", 1, true), a("c", 9, false), a("d", 3, false) }
			local best, changes = PlotMath.bestPlan(list, 2)
			expect(best.c).to.equal(true)
			expect(best.a).to.equal(true)
			expect(best.b).to.equal(nil)
			expect(best.d).to.equal(nil)
			expect(changes).to.equal(1)
		end)
		it("never swaps two equal earners (the one on the plot stays), then prefers the rarer one", function()
			local best, changes = PlotMath.bestPlan({ a("x", 4, false, 3), a("y", 4, true, 1) }, 1)
			expect(best.y).to.equal(true)
			expect(changes).to.equal(0)
			local best2 = PlotMath.bestPlan({ a("x", 4, false, 3), a("y", 4, false, 1) }, 1)
			expect(best2.x).to.equal(true)
		end)
		it("fills every spot when there are fewer animals than spots", function()
			local best, changes = PlotMath.bestPlan({ a("a", 1, false), a("b", 2, false) }, 6)
			expect(best.a and best.b).to.equal(true)
			expect(changes).to.equal(2)
		end)
	end)

	describe("PlotMath.weakest (SELL WEAKEST)", function()
		it("names the lowest earner; on a tie the one in the backpack, then the less rare one", function()
			expect(PlotMath.weakest({ a("a", 5, true), a("b", 1, true), a("c", 9, false) }).uid).to.equal("b")
			expect(PlotMath.weakest({ a("a", 1, true), a("b", 1, false) }).uid).to.equal("b")
			expect(PlotMath.weakest({ a("a", 1, false, 2), a("b", 1, false, 1) }).uid).to.equal("b")
			expect(PlotMath.weakest({})).to.equal(nil)
		end)
	end)

	describe("GameConfig.Backpacks and Habitats (D1)", function()
		it("start free, grow every tier, and Habitat multiplies income from x1", function()
			for _, pair in { { GameConfig.Backpacks, "size" }, { GameConfig.Habitats, "income" } } do
				local ladder, stat = pair[1], pair[2]
				expect(ladder[1].price).to.equal(0)
				for i = 2, #ladder do
					expect(ladder[i].price > ladder[i - 1].price).to.equal(true)
					expect(ladder[i][stat] > ladder[i - 1][stat]).to.equal(true)
				end
			end
			expect(GameConfig.Habitats[1].income).to.equal(1)
			expect(#GameConfig.Habitats >= 8).to.equal(true)
			expect(GameConfig.Backpacks[1].size >= 10).to.equal(true)
		end)
	end)
end
