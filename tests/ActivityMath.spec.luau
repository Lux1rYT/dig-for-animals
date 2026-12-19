--!nonstrict
-- Dig for Animals spec: ActivityMath. Pure logic only (the "active minutes" leaderboard rule).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Game = ReplicatedStorage:WaitForChild("Game")
local ActivityMath = require(Game.Pure.ActivityMath)
local GameConfig = require(Game.GameConfig)

local CFG = {
	tickSeconds = 5,
	maxStepSeconds = 10,
	windowSeconds = 120,
	helperMaxSeconds = 300,
	smashOnlyMaxSeconds = 900,
	dailyCapMinutes = 180,
	moveStuds = 4,
}

return function()
	describe("ActivityMath.validate", function()
		it("accepts the game's own numbers", function()
			expect(function()
				ActivityMath.validate(GameConfig.ActiveTime)
			end).never.to.throw()
		end)
		it("refuses a helper limit shorter than the window", function()
			local bad = table.clone(CFG)
			bad.helperMaxSeconds = 60
			expect(function()
				ActivityMath.validate(bad)
			end).to.throw()
		end)
	end)

	describe("ActivityMath.action and isActive", function()
		it("counts nothing before the first action, even with a helper", function()
			local s = ActivityMath.newState(0)
			expect(ActivityMath.isActive(s, 10, true, CFG)).to.equal(false)
		end)
		it("opens the window for windowSeconds after an action", function()
			local s = ActivityMath.newState(0)
			expect(ActivityMath.action(s, "dive", 100, CFG)).to.equal(true)
			expect(ActivityMath.isActive(s, 220, false, CFG)).to.equal(true)
			expect(ActivityMath.isActive(s, 221, false, CFG)).to.equal(false)
		end)
		it("lets a helper keep the window open up to helperMaxSeconds, never longer", function()
			local s = ActivityMath.newState(0)
			ActivityMath.action(s, "dig", 100, CFG)
			expect(ActivityMath.isActive(s, 399, true, CFG)).to.equal(true)
			expect(ActivityMath.isActive(s, 401, true, CFG)).to.equal(false)
		end)
		it("stops smash taps alone from opening the window after smashOnlyMaxSeconds", function()
			local s = ActivityMath.newState(0)
			expect(ActivityMath.action(s, "smash", 899, CFG)).to.equal(true)
			expect(ActivityMath.action(s, "smash", 1500, CFG)).to.equal(false)
			expect(ActivityMath.isActive(s, 1500, false, CFG)).to.equal(false)
			-- any other action resets it
			expect(ActivityMath.action(s, "buy", 1600, CFG)).to.equal(true)
			expect(ActivityMath.action(s, "smash", 1700, CFG)).to.equal(true)
		end)
	end)

	describe("ActivityMath.stepSeconds", function()
		it("adds the elapsed time while active, capped per tick", function()
			expect(ActivityMath.stepSeconds(5, true, 0, CFG)).to.equal(5)
			expect(ActivityMath.stepSeconds(30, true, 0, CFG)).to.equal(10)
			expect(ActivityMath.stepSeconds(5, false, 0, CFG)).to.equal(0)
		end)
		it("never adds negative, zero or NaN time", function()
			expect(ActivityMath.stepSeconds(-3, true, 0, CFG)).to.equal(0)
			expect(ActivityMath.stepSeconds(0 / 0, true, 0, CFG)).to.equal(0)
		end)
		it("stops at the daily cap, and has none at 0", function()
			expect(ActivityMath.stepSeconds(5, true, 180 * 60 - 2, CFG)).to.equal(2)
			expect(ActivityMath.stepSeconds(5, true, 180 * 60, CFG)).to.equal(0)
			local open = table.clone(CFG)
			open.dailyCapMinutes = 0
			expect(ActivityMath.stepSeconds(5, true, 10 ^ 9, open)).to.equal(5)
		end)
	end)

	describe("ActivityMath helpers", function()
		it("measures distance across the ground only", function()
			expect(ActivityMath.groundDistance(Vector3.new(0, 0, 0), Vector3.new(0, 50, 0))).to.equal(0)
			expect(ActivityMath.groundDistance(Vector3.new(0, 0, 0), Vector3.new(3, 9, 4))).to.equal(5)
		end)
		it("gives whole UTC days and whole minutes", function()
			expect(ActivityMath.dayIndex(86400 * 3 + 5)).to.equal(3)
			expect(ActivityMath.minutes(119.9)).to.equal(1)
			expect(ActivityMath.minutes(0 / 0)).to.equal(0)
		end)
		it("writes the player list's Time column", function()
			expect(ActivityMath.playtime(0)).to.equal("0m")
			expect(ActivityMath.playtime(0 / 0)).to.equal("0m")
			expect(ActivityMath.playtime(59 * 60 + 59)).to.equal("59m")
			expect(ActivityMath.playtime(3600)).to.equal("1h 0m")
			expect(ActivityMath.playtime(3 * 3600 + 5 * 60)).to.equal("3h 5m")
			expect(ActivityMath.playtime(24 * 3600)).to.equal("1d 0h")
			expect(ActivityMath.playtime(2 * 86400 + 4 * 3600 + 59 * 60)).to.equal("2d 4h")
		end)
	end)
end
