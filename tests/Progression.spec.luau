--!nonstrict
-- Dig for Animals spec: gear ladders, rooms, Boulder Smash, rebirth and offline
-- earnings, checked against GameConfig. Pure logic only.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Game = ReplicatedStorage:WaitForChild("Game")
local GameConfig = require(Game.GameConfig)
local GearMath = require(Game.Pure.GearMath)
local RebirthMath = require(Game.Pure.RebirthMath)
local IncomeMath = require(Game.Pure.IncomeMath)
local DigMath = require(Game.Pure.DigMath)
-- The roster's animals in biomes the world does not have yet (6-10 since 2026-12-07): in GameConfig.Animals, in no
-- biome's table, their income band their roster biome.
local WAITING = {}
for _, row in require(Game.RosterOdds) do
	if row.biome > #GameConfig.Biomes then
		table.insert(WAITING, row.id)
	end
end

return function()
	describe("Gear ladders in GameConfig", function()
		it("start free and rise in price and effect every step", function()
			GearMath.validateLadder("Shovels", GameConfig.Shovels, "luck")
			GearMath.validateLadder("Lanterns", GameConfig.Lanterns, "seconds")
			GearMath.validateLadder("Cages", GameConfig.Cages, "capacity")
			GearMath.validateRooms(GameConfig.Burrow)
			GearMath.validateBoulders(GameConfig.Smash.boulders)
		end)
		it("has 24 shovels, one for each shovel model", function()
			expect(#GameConfig.Shovels).to.equal(24)
		end)
		it("gives shovels luck only: the free one x1, at most two decimals (decision Q18)", function()
			expect(GameConfig.Shovels[1].luck).to.equal(1)
			for _, shovel in GameConfig.Shovels do
				expect(shovel.digMult).to.equal(nil)
				expect(math.abs(shovel.luck * 100 - math.floor(shovel.luck * 100 + 0.5)) < 1e-9).to.equal(true)
			end
		end)
		it("gives snacks luck that rises along SnackOrder, None x1", function()
			local last = 1
			for _, id in GameConfig.SnackOrder do
				local snack = GameConfig.Snacks[id]
				expect(snack.tierMult).to.equal(nil)
				local luck = snack.luck or 1
				if id == "None" then
					expect(luck).to.equal(1)
				else
					expect(luck > last).to.equal(true)
					last = luck
				end
			end
		end)
		it("leaves Luck.boostRoom under the cap for the best coin luck (top shovel x top snack)", function()
			-- the coin ladder only: the Rainbow Cake lifts the cap on its own throw by design (LuckyMath.lifted)
			local topSnack = 1
			for _, snack in GameConfig.Snacks do
				if not snack.liftsCap then
					topSnack = math.max(topSnack, snack.luck or 1)
				end
			end
			local best = GameConfig.Shovels[#GameConfig.Shovels].luck * topSnack
			if GameConfig.Roll.mode == "rarestFirst" then
				-- D3: no cap (GameConfig.Roll); the room that matters is under the ceiling (tests/RollMath.spec)
				expect(best * GameConfig.Luck.boostRoom <= GameConfig.Roll.ceiling).to.equal(true)
			else
				expect(best * GameConfig.Luck.boostRoom <= GameConfig.Luck.cap + 1e-9).to.equal(true)
			end
		end)
		it("never holds more animals than the inventory allows", function()
			local burrowMax = GearMath.maxRooms(GameConfig.Burrow) * GameConfig.Burrow.animalsPerRoom
			local cageMax = GameConfig.Cages[#GameConfig.Cages].capacity
			expect(burrowMax + cageMax <= GameConfig.Limits.maxAnimalsOwned).to.equal(true)
		end)
		it("fits the longest lantern's dens into the den-index range", function()
			local count = 0
			for _, layer in require(script.Parent.WorldFixture).rows() do
				count += math.ceil((layer.to - layer.from) / (layer.denSpacing * (1 - GameConfig.Dive.denJitter))) + 1
			end
			expect(count <= GameConfig.Guards.maxDensPerDive).to.equal(true)
		end)
		it("lets the longest coax ring be tapped within maxTapMs", function()
			for _, class in GameConfig.Coax.classes do
				expect(class.durationMs + GameConfig.Coax.lateMs <= GameConfig.Guards.maxTapMs).to.equal(true)
			end
		end)
	end)

	describe("GearMath", function()
		it("returns the next tier, or nil at the top", function()
			expect(GearMath.nextTier(GameConfig.Shovels, 1).id).to.equal(GameConfig.Shovels[2].id)
			expect(GearMath.nextTier(GameConfig.Shovels, #GameConfig.Shovels)).to.equal(nil)
		end)
		it("reads a shovel's luck and clamps bad tiers into the ladder", function()
			local s = GameConfig.Shovels
			expect(GearMath.shovelLuck(s, 1)).to.equal(1)
			expect(GearMath.shovelLuck(s, #s)).to.equal(s[#s].luck)
			expect(GearMath.shovelLuck(s, 0)).to.equal(1)
			expect(GearMath.shovelLuck(s, 99)).to.equal(s[#s].luck)
			expect(GearMath.shovelLuck(s, 0 / 0)).to.equal(1)
			expect(GearMath.shovelLuck(s, "x")).to.equal(1)
		end)
		it("prices rooms in order and stops at the maximum", function()
			local b = GameConfig.Burrow
			expect(GearMath.roomPrice(b.startRooms, b)).to.equal(b.roomPrices[1])
			expect(GearMath.roomPrice(GearMath.maxRooms(b), b)).to.equal(nil)
		end)
		it("prices the next boulder and stops at the top", function()
			local bs = GameConfig.Smash.boulders
			expect(GearMath.nextTier(bs, 1).id).to.equal(bs[2].id)
			expect(GearMath.nextTier(bs, #bs)).to.equal(nil)
		end)
	end)

	describe("RebirthMath", function()
		local c = GameConfig.Rebirth
		it("accepts GameConfig and keeps the last price under the coin ceiling", function()
			RebirthMath.validate(c, GameConfig.Limits.currencyCeiling)
		end)
		it("asks for a biome that exists (needsBiome 0 = coins only)", function()
			local needs = c.needsBiome or 0
			expect(needs == math.floor(needs) and needs >= 0 and needs <= #GameConfig.Biomes).to.equal(true)
		end)
		it("costs base * growth^n and stops at the maximum", function()
			expect(RebirthMath.cost(0, c)).to.equal(c.baseCost)
			expect(RebirthMath.cost(1, c)).to.equal(math.floor(c.baseCost * c.costGrowth))
			expect(RebirthMath.cost(c.maxRebirths, c)).to.equal(nil)
		end)
		it("makes each rebirth take a little longer than the last at a fixed base income", function()
			local last = 0
			for n = 0, c.maxRebirths - 2 do
				local t = RebirthMath.cost(n + 1, c) / RebirthMath.multiplier(n + 1, c)
				expect(t > last).to.equal(true)
				last = t
			end
		end)
		it("fits the last rebirth multiplier under the coin multiplier cap", function()
			local Config = require(ReplicatedStorage:WaitForChild("LihFolkConfig"))
			expect(RebirthMath.multiplier(c.maxRebirths, c) <= Config.Currency.maxMultiplier).to.equal(true)
		end)
		it("refuses a multiplier that grows as fast as the cost", function()
			expect(function()
				RebirthMath.validate({ baseCost = 10, costGrowth = 2, multiplierBase = 2, maxRebirths = 3 }, 1e15)
			end).to.throw()
		end)
		it("refuses a last price above the ceiling", function()
			expect(function()
				RebirthMath.validate({ baseCost = 1e14, costGrowth = 10, multiplierBase = 2, maxRebirths = 5 }, 1e15)
			end).to.throw()
		end)
	end)

	describe("IncomeMath.offline", function()
		local c = GameConfig.Income
		it("pays a share of the live rate", function()
			expect(IncomeMath.offline(100, 1000, c)).to.equal(math.floor(100 * c.offlineShare * 1000))
		end)
		it("caps the time away", function()
			expect(IncomeMath.offline(100, c.offlineMaxSeconds * 10, c)).to.equal(math.floor(100 * c.offlineShare * c.offlineMaxSeconds))
		end)
		it("pays nothing for short absences, bad numbers or no income", function()
			expect(IncomeMath.offline(100, c.offlineMinSeconds - 1, c)).to.equal(0)
			expect(IncomeMath.offline(0, 5000, c)).to.equal(0)
			expect(IncomeMath.offline(0 / 0, 5000, c)).to.equal(0)
			expect(IncomeMath.offline(100, 0 / 0, c)).to.equal(0)
			expect(IncomeMath.offline(-5, 5000, c)).to.equal(0)
		end)
	end)

	describe("Biomes", function()
		it("are all playable now", function()
			expect(DigMath.deepestPlayable(GameConfig.Biomes)).to.equal(#GameConfig.Biomes)
		end)
		it("list each of the roster's animals once, except those waiting for biomes 6-10", function()
			local seen, count = {}, 0
			for _, id in WAITING do
				seen[id] = true
			end
			for _, layer in GameConfig.Biomes do
				for _, tier in layer.tiers do
					for _, entry in tier.animals do
						expect(seen[entry.id]).to.equal(nil)
						seen[entry.id] = true
						count += 1
					end
				end
			end
			expect(count + #WAITING).to.equal(#require(Game.RosterOdds))
		end)
	end)
end
