--!nonstrict
-- Dig for Animals spec: the first-minute guide's rules (GameConfig.Guide, Pure/GuideMath; the guide slice of S3,
-- 2026-12-12). Max, GUI round 29: "Yes, save progress" (players who already have throws count as done) and "Off for
-- first throw".
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Game = ReplicatedStorage:WaitForChild("Game")
local GameConfig = require(Game.GameConfig)
local GuideMath = require(Game.Pure.GuideMath)

return function()
	local G = GameConfig.Guide

	describe("GameConfig.Guide", function()
		it("lists every step once, without commas, and the first throw's steps first", function()
			local seen = {}
			for _, id in G.steps do
				expect(seen[id]).to.equal(nil)
				expect(string.find(id, ",", 1, true)).to.equal(nil)
				seen[id] = true
			end
			expect(G.firstThrow[1]).to.equal("first_go")
			expect(G.firstThrow[2]).to.equal("first_dig")
			expect(G.firstThrow[3]).to.equal("first_throw")
		end)
		it("lets no client report a step the server marks", function()
			for _, id in G.reported do
				expect(table.find(G.firstThrow, id)).to.equal(nil)
				expect(table.find(G.steps, id) ~= nil).to.equal(true)
			end
		end)
	end)

	describe("GuideMath.settle", function()
		it("leaves a new profile with nothing done", function()
			local saved = { v = 0, done = {} }
			expect(GuideMath.settle(saved, 0, G.steps, G.firstThrow)).to.equal(true)
			expect(saved.v).to.equal(GuideMath.VERSION)
			expect(next(saved.done)).to.equal(nil)
		end)
		it("counts every step done for a profile that already had throws (Max: players with throws count as done)", function()
			local saved = { v = 0, done = {} }
			GuideMath.settle(saved, 12, G.steps, G.firstThrow)
			for _, id in G.steps do
				expect(saved.done[id]).to.equal(true)
			end
		end)
		it("marks only the first throw's steps once a new player's first throw is banked", function()
			local saved = { v = 0, done = {} }
			GuideMath.settle(saved, 0, G.steps, G.firstThrow)
			expect(GuideMath.settle(saved, 1, G.steps, G.firstThrow)).to.equal(true)
			for _, id in G.firstThrow do
				expect(saved.done[id]).to.equal(true)
			end
			expect(saved.done.dig_again).to.equal(nil)
			expect(GuideMath.settle(saved, 2, G.steps, G.firstThrow)).to.equal(false)
		end)
		it("repairs a damaged slice", function()
			local saved = { v = GuideMath.VERSION, done = "x" }
			expect(GuideMath.settle(saved, 0, G.steps, G.firstThrow)).to.equal(true)
			expect(type(saved.done)).to.equal("table")
		end)
	end)

	describe("GuideMath.encode and decode", function()
		it("writes the done steps in the config's order and reads them back", function()
			local text = GuideMath.encode({ first_throw = true, first_go = true, bogus = true }, G.steps)
			expect(text).to.equal("first_go,first_throw")
			local set = GuideMath.decode(text)
			expect(set.first_go).to.equal(true)
			expect(set.first_throw).to.equal(true)
			expect(set.first_dig).to.equal(nil)
			expect(next(GuideMath.decode(nil))).to.equal(nil)
			expect(next(GuideMath.decode(""))).to.equal(nil)
		end)
	end)

	describe("GuideMath.first", function()
		local function at(state, inPit, dives, done)
			return GuideMath.first({ on = true, ready = true, dives = dives or 0, done = done or {}, state = state, inPit = inPit })
		end
		it("walks a new player from the pit to DIG to the coached throw, then stays quiet through the show", function()
			expect(at("Idle", false)).to.equal("first_go")
			expect(at("Idle", true)).to.equal("first_dig")
			expect(at("Starting", true)).to.equal("first_dig")
			expect(at("Charging", true)).to.equal("first_throw")
			expect(at("Dropping", true)).to.equal("quiet")
		end)
		it("ends once the first throw is banked or saved as done, and waits for the profile", function()
			expect(at("Idle", true, 1)).to.equal(nil)
			expect(at("Idle", true, 0, { first_throw = true })).to.equal(nil)
			expect(GuideMath.first({ on = true, ready = false, dives = 0, done = {}, state = "Idle", inPit = true })).to.equal(nil)
			expect(GuideMath.first({ on = false, ready = true, dives = 0, done = {}, state = "Idle", inPit = true })).to.equal(nil)
		end)
	end)
end
