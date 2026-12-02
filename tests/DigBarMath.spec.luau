--!nonstrict
-- Dig for Animals spec: DigBarMath (the dig bar's curve and how the server judges a press). Pure logic only.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Game = ReplicatedStorage:WaitForChild("Game")
local DigBarMath = require(Game.Pure.DigBarMath)
local GameConfig = require(Game.GameConfig)

local B = GameConfig.DigBar

return function()
	describe("DigBarMath.heightAt", function()
		it("starts at the bottom, tops out half a swing later and comes back", function()
			expect(DigBarMath.heightAt(B.swingSeconds, 0)).to.be.near(0)
			expect(DigBarMath.heightAt(B.swingSeconds, -1)).to.be.near(0)
			expect(DigBarMath.heightAt(B.swingSeconds, B.swingSeconds / 2)).to.be.near(1)
			expect(DigBarMath.heightAt(B.swingSeconds, B.swingSeconds)).to.be.near(0, 1e-9)
			expect(DigBarMath.heightAt(B.swingSeconds, B.swingSeconds / 4)).to.be.near(0.5)
		end)
	end)

	describe("GameConfig.DigBar", function()
		it("is valid: zones rise from 0, BAD gives nothing and PERFECT the most", function()
			DigBarMath.validate(B)
			expect(B.zones[1].id).to.equal("Bad")
			expect(B.zones[1].headStart).to.equal(0)
			local top = B.zones[#B.zones]
			expect(top.id).to.equal("Perfect")
			for _, zone in B.zones do
				expect(zone.headStart <= top.headStart).to.equal(true)
			end
		end)
		it("gives the bar time to press itself before the server's time-out", function()
			expect(B.autoSeconds + B.startDelay < B.timeoutSeconds).to.equal(true)
		end)
		it("makes the bar's own press BAD: not pressing never pays", function()
			local zone, head = DigBarMath.judge(B, B.autoSeconds, B.autoSeconds + B.startDelay)
			expect(zone.id).to.equal("Bad")
			expect(head).to.equal(0)
		end)
	end)

	describe("DigBarMath.startDepth", function()
		it("gives Max's head starts in a whole biome: 0, 7, 13 and 20 studs", function()
			local heads = {}
			for _, zone in B.zones do
				table.insert(heads, zone.headStart)
			end
			expect(table.concat(heads, ",")).to.equal("0,7,13,20")
			expect(DigBarMath.startDepth(136, 264, 20, GameConfig.Dive.denMargin)).to.equal(156)
			expect(DigBarMath.startDepth(136, 264, 0, GameConfig.Dive.denMargin)).to.equal(136)
		end)
		it("never passes the target biome's floor, even with PERFECT's 20 near it", function()
			local margin = GameConfig.Dive.denMargin
			-- a short band of 15 studs: PERFECT stops above the floor and the dens' margin
			expect(DigBarMath.startDepth(0, 15, 20, margin)).to.equal(15 - margin - 1)
			-- a band too short for any head start keeps its top
			expect(DigBarMath.startDepth(10, 11, 20, margin)).to.equal(10)
			for _, zone in B.zones do
				for _, band in { { 0, 136 }, { 392, 520 }, { 0, 18 } } do
					local start = DigBarMath.startDepth(band[1], band[2], zone.headStart, margin)
					expect(start >= band[1] and start < band[2]).to.equal(true)
				end
			end
		end)
	end)

	describe("DigBarMath.judge", function()
		it("gives PERFECT at the top and BAD at the bottom", function()
			local top = B.swingSeconds / 2
			local zone, head = DigBarMath.judge(B, top, top + B.startDelay)
			expect(zone.id).to.equal("Perfect")
			expect(head).to.equal(B.zones[#B.zones].headStart)
			local low, nothing = DigBarMath.judge(B, 0.01, 0.01 + B.startDelay)
			expect(low.id).to.equal("Bad")
			expect(nothing).to.equal(0)
		end)
		it("never believes a press the server could not have heard yet", function()
			-- reported at the top, but heard only 0.1 s after the marker could start: judged at 0.1 s (BAD)
			local zone = DigBarMath.judge(B, B.swingSeconds / 2, 0.1 + B.startDelay)
			expect(zone.id).to.equal("Bad")
		end)
		it("accepts a press up to latencySeconds earlier than it was heard, and no earlier", function()
			local heard = 2
			expect(DigBarMath.acceptedTime(B, heard - 0.2, heard + B.startDelay)).to.be.near(heard - 0.2)
			expect(DigBarMath.acceptedTime(B, 0, heard + B.startDelay)).to.be.near(heard - B.latencySeconds)
		end)
		it("gives the server's time-out the weakest zone, whatever the clock says", function()
			expect(DigBarMath.worst(B).id).to.equal("Bad")
			expect(DigBarMath.worst(B).headStart).to.equal(0)
		end)
		it("treats a missing or broken report as the moment it was heard", function()
			expect(DigBarMath.acceptedTime(B, nil, 1 + B.startDelay)).to.be.near(1)
			expect(DigBarMath.acceptedTime(B, 0 / 0, 1 + B.startDelay)).to.be.near(1)
		end)
	end)
end
