--!nonstrict
-- Dig for Animals spec: the first-session funnel's order rule (GameConfig.Funnel, Pure/FunnelMath; S5, 2026-12-12)
-- and the fresh v2 save store (GameConfig.Data; Max, 2026-12-10: "Fresh v2 store").
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Game = ReplicatedStorage:WaitForChild("Game")
local GameConfig = require(Game.GameConfig)
local FunnelMath = require(Game.Pure.FunnelMath)

return function()
	local F = GameConfig.Funnel

	local function fresh()
		local saved = { step = 0, seen = {} }
		FunnelMath.settle(saved, F.steps)
		return saved
	end

	describe("GameConfig.Data", function()
		it("saves into the fresh v2 store at schema 2", function()
			expect(GameConfig.Data.storeName).to.equal("DigForAnimals_PlayerData_v2")
			expect(GameConfig.Data.schemaVersion).to.equal(2)
		end)
		it("starts the three leaderboards fresh in _v2 stores (Max, 2026-12-12: \"Yes, start fresh\")", function()
			expect(#GameConfig.Leaderboards.boards).to.equal(3)
			for _, board in GameConfig.Leaderboards.boards do
				expect(string.sub(board.storeName, -3)).to.equal("_v2")
			end
		end)
	end)

	describe("GameConfig.Funnel", function()
		it("has the seven onboarding steps in order, each event reaching one step", function()
			local names = { "Joined", "First throw", "First animal caught", "First animal home", "First upgrade bought", "Biome 2 reached", "First rebirth" }
			expect(#F.steps).to.equal(#names)
			local seen = {}
			for i, step in F.steps do
				expect(step.name).to.equal(names[i])
				for _, event in step.events do
					expect(seen[event]).to.equal(nil)
					seen[event] = true
				end
			end
			expect(FunnelMath.stepOf(F.steps, "spawn")).to.equal(1)
			expect(FunnelMath.stepOf(F.steps, "first_animal")).to.equal(3)
			expect(FunnelMath.stepOf(F.steps, "first_smash")).to.equal(nil)
		end)
	end)

	describe("FunnelMath.note", function()
		it("sends a new player's steps one by one, in order", function()
			local saved = fresh()
			local order = { "spawn", "first_throw", "first_catch", "first_haul_banked", "first_upgrade", "biome2_revealed", "first_rebirth" }
			for i, event in order do
				local send = FunnelMath.note(saved, F.steps, event)
				expect(#send).to.equal(1)
				expect(send[1]).to.equal(i)
			end
			expect(saved.step).to.equal(7)
			expect(next(saved.seen)).to.equal(nil)
		end)
		it("holds a step that comes early until the earlier ones have happened", function()
			local saved = fresh()
			FunnelMath.note(saved, F.steps, "spawn")
			FunnelMath.note(saved, F.steps, "first_throw")
			local early, changed = FunnelMath.note(saved, F.steps, "first_upgrade") -- before the first animal is home
			expect(#early).to.equal(0)
			expect(changed).to.equal(true)
			expect(saved.seen["First upgrade bought"]).to.equal(true)
			FunnelMath.note(saved, F.steps, "first_catch")
			local send = FunnelMath.note(saved, F.steps, "first_haul_banked")
			expect(#send).to.equal(2)
			expect(send[1]).to.equal(4)
			expect(send[2]).to.equal(5)
		end)
		it("never sends a step twice, and changes nothing on repeats or unknown events", function()
			local saved = fresh()
			FunnelMath.note(saved, F.steps, "spawn")
			local again, changed = FunnelMath.note(saved, F.steps, "spawn")
			expect(#again).to.equal(0)
			expect(changed).to.equal(false)
			local _, other = FunnelMath.note(saved, F.steps, "first_smash")
			expect(other).to.equal(false)
			expect(saved.step).to.equal(1)
		end)
		it("lets a returning player go on from the saved step", function()
			local saved = { step = 4, seen = {} }
			FunnelMath.settle(saved, F.steps)
			expect(#FunnelMath.note(saved, F.steps, "spawn")).to.equal(0)
			local send = FunnelMath.note(saved, F.steps, "first_upgrade")
			expect(send[1]).to.equal(5)
		end)
	end)

	describe("FunnelMath.settle", function()
		it("repairs a damaged slice", function()
			local saved = { step = "x", seen = 3 }
			expect(FunnelMath.settle(saved, F.steps)).to.equal(true)
			expect(saved.step).to.equal(0)
			expect(type(saved.seen)).to.equal("table")
			local big = { step = 99, seen = {} }
			FunnelMath.settle(big, F.steps)
			expect(big.step).to.equal(#F.steps)
		end)
	end)
end
