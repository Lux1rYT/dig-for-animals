--!nonstrict
-- Dig for Animals spec: fence levels (Max, 2026-12-18, for the launch: "For each upgrade they can equip 2 more pets. Max
-- pets are 20 so level 1 is max 10 pets"). Plot space is Burrow.Rooms x animalsPerRoom; the fence level is
-- GearMath.fenceLevel. Pure logic only.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Game = ReplicatedStorage:WaitForChild("Game")
local GameConfig = require(Game.GameConfig)
local GearMath = require(Game.Pure.GearMath)
local PlotLayout = require(Game.Pure.PlotLayout)

return function()
	local B = GameConfig.Burrow
	local P = GameConfig.Plot

	describe("fence levels", function()
		it("gives 6 levels: 10, 12, 14, 16, 18 and 20 animals", function()
			expect(1 + #B.roomPrices).to.equal(6)
			local spaces = {}
			for rooms = B.startRooms, GearMath.maxRooms(B) do
				table.insert(spaces, rooms * B.animalsPerRoom)
			end
			expect(table.concat(spaces, ",")).to.equal("10,12,14,16,18,20")
		end)
		it("prices the 5 upgrades in order, each above the one before", function()
			expect(#B.roomPrices).to.equal(5)
			expect(function()
				GearMath.validateRooms(B)
			end).never.to.throw()
			expect(GearMath.roomPrice(B.startRooms, B)).to.equal(B.roomPrices[1])
			expect(GearMath.roomPrice(GearMath.maxRooms(B), B)).to.equal(nil)
		end)
		it("reads the fence level from the plot space, clamped into 1 to 6", function()
			for level = 1, 6 do
				local space = (B.startRooms + level - 1) * B.animalsPerRoom
				expect(GearMath.fenceLevel(space, B)).to.equal(level)
			end
			expect(GearMath.fenceLevel(0, B)).to.equal(1)
			expect(GearMath.fenceLevel(6, B)).to.equal(1) -- an old save's start before the load clamp
			expect(GearMath.fenceLevel(30, B)).to.equal(6) -- an old save's top before the load clamp
			expect(GearMath.fenceLevel(11, B)).to.equal(1)
			expect(GearMath.fenceLevel(0 / 0, B)).to.equal(1)
			expect(GearMath.fenceLevel("x" :: any, B)).to.equal(1)
		end)
		it("fits the plot: the paddock's spots up to the first expansion, which a level reaches", function()
			local spots = #P.spots.x * #P.spots.z
			local top = GearMath.maxRooms(B) * B.animalsPerRoom
			for _, at in P.expansionAt do
				expect(at <= top).to.equal(true) -- every expansion that is listed can open
			end
			expect(P.expansionAt[1] - 1 <= spots).to.equal(true) -- below the first expansion the paddock's spots hold all
			expect(PlotLayout.openFor(B.startRooms * B.animalsPerRoom, P)).to.equal(0)
			expect(PlotLayout.openFor(top, P)).to.equal(#P.expansionAt)
		end)
		it("names where the level fences live", function()
			local F = P.fences
			expect(type(F.folder)).to.equal("string")
			expect(type(F.tag)).to.equal("string")
			expect(type(F.popSeconds) == "number" and F.popSeconds > 0 and F.popSeconds <= 3).to.equal(true)
		end)
	end)
end
