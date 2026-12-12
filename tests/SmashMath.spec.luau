--!nonstrict
-- Dig for Animals spec: SmashMath and the Boulder Smash config (auto-smash, coin-bought boulders). Pure logic only.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Game = ReplicatedStorage:WaitForChild("Game")
local SmashMath = require(Game.Pure.SmashMath)
local GameConfig = require(Game.GameConfig)
local ArtConfig = require(Game.ArtConfig)

local S = GameConfig.Smash

local function copySmash()
	local out = table.clone(S)
	out.boulders = {}
	for i, b in S.boulders do
		out.boulders[i] = table.clone(b)
	end
	return out
end

return function()
	describe("SmashMath.gain", function()
		it("gives perSmash, x crackMultiplier on a crack, never below 1", function()
			expect(SmashMath.gain(1, 1, false, S)).to.equal(1)
			expect(SmashMath.gain(1, 1, true, S)).to.equal(S.crackMultiplier)
			expect(SmashMath.gain(90, 1, true, S)).to.equal(90 * S.crackMultiplier)
			expect(SmashMath.gain(3, 1.5, false, S)).to.equal(4)
			expect(SmashMath.gain(1, 0.5, false, S)).to.equal(1)
		end)
	end)

	describe("SmashMath.perSecond and seconds", function()
		it("averages the crack into Dig Power a second", function()
			local expected = S.hitsPerSecond * ((S.hitsToCrack - 1) + S.crackMultiplier) / S.hitsToCrack
			expect(SmashMath.perSecond(1, 1, S)).to.be.near(expected, 1e-9)
			expect(SmashMath.perSecond(90, 1, S)).to.be.near(expected * 90, 1e-9)
		end)
		it("counts whole seconds to a target", function()
			expect(SmashMath.seconds(0, 100, 5)).to.equal(20)
			expect(SmashMath.seconds(0, 101, 5)).to.equal(21)
			expect(SmashMath.seconds(150, 100, 5)).to.equal(0)
		end)
	end)

	describe("SmashMath.nextHit", function()
		it("is due on time and not before", function()
			local due, after = SmashMath.nextHit(1, 1, 0.25)
			expect(due).to.equal(true)
			expect(after).to.be.near(1.25)
			due, after = SmashMath.nextHit(1.25, 1.2, 0.25)
			expect(due).to.equal(false)
			expect(after).to.be.near(1.25)
		end)
		it("gives exactly 240 smashes in 60 s of 60 fps frames", function()
			local nextAt, count = 0, 0
			for frame = 0, 3599 do
				local due, after = SmashMath.nextHit(nextAt, frame / 60, 0.25)
				if due then
					count += 1
					nextAt = after
				end
			end
			expect(count).to.equal(240)
		end)
		it("drops the backlog after a hitch instead of paying a burst", function()
			local due, after = SmashMath.nextHit(1, 6, 0.25)
			expect(due).to.equal(true)
			expect(after).to.be.near(6.25)
		end)
	end)

	describe("SmashMath.etaText", function()
		it("rounds up and words the time", function()
			local H = ArtConfig.Hints
			expect(SmashMath.etaText(133, H)).to.equal("about 2 min 15 s")
			expect(SmashMath.etaText(43, H)).to.equal("about 45 s")
			expect(SmashMath.etaText(60, H)).to.equal("about 1 min")
			expect(SmashMath.etaText(4000, H)).to.equal(`over {H.etaOverSeconds // 60} min`)
		end)
	end)

	describe("Smash config", function()
		it("passes SmashMath.validate", function()
			SmashMath.validate(S)
		end)
		it("refuses broken copies", function()
			local breakers = {
				function(c) c.boulders[1].price = 150 end,
				function(c) c.boulders[3].price = c.boulders[2].price - 1 end,
				function(c) c.boulders[3].perSmash = c.boulders[2].perSmash - 1 end,
				function(c) c.boulders[2].perSmash = 2.5 end,
				function(c) c.hitsToCrack = 1 end,
				function(c) c.crackMultiplier = 0.5 end,
				function(c) c.presenceSeconds = 1200 end,
				function(c) c.presenceWarnSeconds = c.presenceSeconds end,
				function(c) c.holdToStartSeconds = 0 end,
				function(c) c.hitsPerSecond = 25 end,
			}
			for _, breakIt in breakers do
				local c = copySmash()
				breakIt(c)
				expect(function()
					SmashMath.validate(c)
				end).to.throw()
			end
		end)
		it("has the new remotes and no per-hit remote", function()
			local rates = GameConfig.Guards.rates
			expect(rates.SmashStart).to.be.ok()
			expect(rates.SmashStop).to.be.ok()
			expect(rates.SmashHitBurst).to.equal(nil)
		end)
		it("gives every boulder a look that still counts as being at the station from on top", function()
			for _, boulder in S.boulders do
				local look = ArtConfig.Boulders[boulder.id]
				expect(look).to.be.ok()
				expect(type(look.material)).to.equal("string")
				-- standing on top: the root is about 3.3 studs above the rock's top, and the client's margin is 0.5
				expect(look.size >= 4 and look.size + 3.3 < S.siteHeight - 0.5).to.equal(true)
				expect(SmashMath.atStation(Vector3.new(0, look.size + 3.3, 0), S.siteRadius, S, 0.5)).to.equal(true)
			end
		end)
		it("judges the station across the ground with a height band", function()
			expect(SmashMath.atStation(Vector3.new(9.9, 3, 0), S.siteRadius, S)).to.equal(true)
			expect(SmashMath.atStation(Vector3.new(10.1, 3, 0), S.siteRadius, S)).to.equal(false)
			expect(SmashMath.atStation(Vector3.new(0, S.siteHeight + 1, 0), S.siteRadius, S)).to.equal(false)
			expect(SmashMath.atStation(Vector3.new(0, -S.siteDepth - 1, 0), S.siteRadius, S)).to.equal(false)
			-- the client's margin is always inside the server's rule
			expect(SmashMath.atStation(Vector3.new(9.7, 3, 0), S.siteRadius, S, 0.5)).to.equal(false)
		end)
	end)

	describe("Boulder ladder against the layer gates", function()
		-- A boulder priced at most 0.4 x a rebirth's cost is one bought in that life (the sim's buy cap): the first life's
		-- with the first rebirth, the second life's with the second (baseCost x costGrowth).
		local function boughtBefore(cost: number)
			local out = {}
			for _, boulder in S.boulders do
				if boulder.price <= 0.4 * cost then
					table.insert(out, boulder)
				end
			end
			return out
		end
		local function firstLife()
			return boughtBefore(GameConfig.Rebirth.baseCost)
		end
		-- The first life's biomes: up to one past the rebirth gate (Rebirth.needsBiome). Deeper biomes (Ember Core, row 6
		-- since 2026-12-08: 225k, Max's OK) are for the second life: the best first-life boulder takes about 6 min from
		-- biome 5's gate and 8 min from 0, so they are checked against the second life's boulders below.
		local FIRST_LIFE = math.min(GameConfig.Rebirth.needsBiome + 1, #GameConfig.Biomes)
		-- Max's levels (2026-12-02, a grind game): the first training goal is biome 1's level II, no longer biome 2.
		it("opens the first level gate within a minute of smashing on the free boulder", function()
			local rate = SmashMath.perSecond(S.boulders[1].perSmash, 1, S)
			expect(SmashMath.seconds(0, GameConfig.Biomes[1].levelPower[2], rate) <= 60).to.equal(true)
		end)
		it("has a first-life boulder that opens each deeper layer in 1 to 3 minutes", function()
			local layers = GameConfig.Biomes
			for L = 4, FIRST_LIFE do
				local ok = false
				for _, boulder in firstLife() do
					local t = SmashMath.seconds(layers[L - 1].powerRequired, layers[L].powerRequired, SmashMath.perSecond(boulder.perSmash, 1, S))
					if t >= 60 and t <= 180 then
						ok = true
					end
				end
				expect(ok).to.equal(true)
			end
		end)
		it("lets the best first-life boulder reopen every layer from 0 within 5 minutes", function()
			local list = firstLife()
			local best = list[#list]
			local t = SmashMath.seconds(0, GameConfig.Biomes[FIRST_LIFE].powerRequired, SmashMath.perSecond(best.perSmash, 1, S))
			expect(t <= 300).to.equal(true)
		end)
		it("has a boulder that opens each biome past the first life in 1 to 3 minutes", function()
			local layers = GameConfig.Biomes
			for L = FIRST_LIFE + 1, #layers do
				local ok = false
				for _, boulder in S.boulders do
					local t = SmashMath.seconds(layers[L - 1].powerRequired, layers[L].powerRequired, SmashMath.perSecond(boulder.perSmash, 1, S))
					if t >= 60 and t <= 180 then
						ok = true
					end
				end
				expect(ok).to.equal(true)
			end
		end)
		-- Max's rule (2026-12-10, "(a) 5 min a life later"): each biome past the first life reopens from 0 within 5 minutes
		-- with the best boulder of the life after the one in which players first reach it. Biome 6 is first reached in the
		-- first life, 7 in the third and 8 in the fifth, so they reopen with the second life's boulder (Comet Rock), the
		-- fourth's (Nebula Rock) and the sixth's (Supernova). Biome 9 (Cheddar Moon, 2026-12-11) is first reached in the
		-- seventh life (the economy sim: after 6 rebirths at the median, never sooner) and reopens with the eighth's (Moon Cheese).
		-- Biome 10 (Void Isles, 2026-12-12) is first reached in the eighth life (the sim: after 7 rebirths at the median) and
		-- reopens with the ninth's (Void Heart). A new biome fails here until it has a row.
		local FIRST_REACHED = { [6] = 1, [7] = 3, [8] = 5, [9] = 7, [10] = 8 }
		it("lets each deeper biome reopen from 0 within 5 minutes, a life after players first reach it", function()
			for L = FIRST_LIFE + 1, #GameConfig.Biomes do
				local reached = FIRST_REACHED[L]
				expect(reached ~= nil and "has a row" or `biome {L} has no FIRST_REACHED row`).to.equal("has a row")
				local life = reached + 1
				local list = boughtBefore(GameConfig.Rebirth.baseCost * GameConfig.Rebirth.costGrowth ^ (life - 1))
				local best = list[#list]
				local t = SmashMath.seconds(0, GameConfig.Biomes[L].powerRequired, SmashMath.perSecond(best.perSmash, 1, S))
				expect(if t <= 300 then "within 5 min" else `biome {L}: {t} s with {best.name} (life {life})`).to.equal("within 5 min")
			end
		end)
	end)
end
