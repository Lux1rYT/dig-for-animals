--!nonstrict
-- Dig for Animals spec: RollMath (D3, the genre's odds: the rarest-first walk, its draw in steps, the depth luck, the
-- soft pity, the formatter) and GameConfig.Roll with its tables. Pure logic.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Game = ReplicatedStorage:WaitForChild("Game")
local RollMath = require(Game.Pure.RollMath)
local GameConfig = require(Game.GameConfig)
local RosterOdds = require(Game.RosterOdds)

local R = GameConfig.Roll

-- A generator that answers from a script: NextInteger gives `ints` in turn (1 = that step passed), NextNumber `nums`.
local function scripted(ints: { number }, nums: { number })
	local i, n = 0, 0
	local rng = { ints = 0, nums = 0 }
	function rng:NextInteger(_min: number, _max: number): number
		i += 1
		self.ints = i
		return ints[i] or 2
	end
	function rng:NextNumber(): number
		n += 1
		self.nums = n
		return nums[n] or 0.999999
	end
	return rng
end

local function byId(finals: { any }): { [string]: any }
	local out = {}
	for _, f in finals do
		out[f.id] = f
	end
	return out
end

return function()
	local rows = {
		{ id = "A", oneIn = 2, tier = "Common", fallback = true },
		{ id = "B", oneIn = 10, tier = "Rare" },
		{ id = "C", oneIn = 1000, tier = "Epic" },
		{ id = "D", oneIn = 1e6, tier = "Legendary" },
	}

	describe("GameConfig.Roll", function()
		it("is valid, with one table for every biome", function()
			RollMath.validate(R, R.tables)
			for _, biome in GameConfig.Biomes do
				expect(R.tables[biome.id] ~= nil).to.equal(true)
			end
		end)
		it("gives every animal of a biome its 1 in N, rising with its tier", function()
			for _, biome in GameConfig.Biomes do
				local last = 0
				for _, row in R.tables[biome.id] do
					expect(type(row.oneIn)).to.equal("number")
					expect(GameConfig.Animals[row.id] ~= nil).to.equal(true)
					expect(row.oneIn >= last).to.equal(true)
					last = row.oneIn
				end
			end
		end)
		it("has no luck cap but its ceiling while rarest-first is on, and the old cap in ranked mode", function()
			if R.mode == "rarestFirst" then
				expect(R.maxLuck).to.equal(R.ceiling)
				expect(GameConfig.Shovels[#GameConfig.Shovels].luck).to.be.near(R.shovelTop, 0.011)
			else
				expect(R.maxLuck).to.equal(GameConfig.Luck.cap)
			end
			expect(GameConfig.Shovels[1].luck).to.equal(1)
		end)
		it("keeps the Rainbow Cake's whole x100 under the ceiling at a biome's bottom with the best gear", function()
			local most = RollMath.depthLuck(R.perLevel, GameConfig.Levels.count, 1) * R.shovelTop * 100 * GameConfig.LuckyHour.multiplier
			expect(most < R.ceiling).to.equal(true)
		end)
		-- the commons rule (Max, 2026-12-08: "Epic and rarer")
		it("lets luck divide only Epic and rarer: every row below Epic is marked lucky = false", function()
			expect(R.luckyFrom).to.equal("Epic")
			for _, biome in GameConfig.Biomes do
				for _, row in R.tables[biome.id] do
					local rank = table.find(GameConfig.RarityOrder, row.tier)
					expect(row.lucky).to.equal(rank >= table.find(GameConfig.RarityOrder, "Epic"))
				end
			end
		end)
	end)

	describe("RosterOdds (the 124-animal table)", function()
		it("is ten valid biome tables in the shape the roll reads", function()
			local tables, count = {}, 0
			for _, a in RosterOdds do
				local key = `B{a.biome}`
				tables[key] = tables[key] or {}
				table.insert(tables[key], a)
				count += 1
			end
			expect(count).to.equal(124)
			RollMath.validate(R, tables)
			local biomes = 0
			for _, list in tables do
				biomes += 1
				local sum = 0
				for _, f in RollMath.finals(list, 1) do
					sum += f.p
				end
				expect(sum).to.be.near(1, 1e-9)
			end
			expect(biomes).to.equal(10)
		end)
		-- the commons rule: the best normal gear at a biome's bottom (top shovel x15, depth x5.36, the best coin snack
		-- x1.6, Lucky Hour x2: about x257) leaves every biome its Common above 10% and every Common and Uncommon
		-- above 0.1% (sim v3's table C: the lowest Common share is Blossom Valley's 11.8%)
		it("keeps every biome's commons with the best normal gear (luck on Epic and rarer only)", function()
			local luck = R.shovelTop * RollMath.depthLuck(R.perLevel, GameConfig.Levels.count, 1) * 1.6 * GameConfig.LuckyHour.multiplier
			expect(luck > 250).to.equal(true)
			local tables = {}
			for _, a in RosterOdds do
				local key = `B{a.biome}`
				tables[key] = tables[key] or {}
				table.insert(tables[key], { id = a.id, tier = a.tier, oneIn = a.oneIn, fallback = a.fallback, lucky = R.isLucky(a.tier) })
			end
			for key, list in tables do
				local common = 0
				for _, f in RollMath.finals(list, luck) do
					if f.tier == "Common" then
						common += f.p
					end
					if f.tier == "Common" or f.tier == "Uncommon" then
						expect(f.p > 0.001).to.equal(true)
					end
				end
				expect(common > 0.1).to.equal(true)
			end
		end)
	end)

	describe("RollMath.finals", function()
		it("sums to 1 at any luck", function()
			for _, luck in { 1, 7, 1000, 1e9 } do
				local sum = 0
				for _, f in RollMath.finals(rows, luck) do
					sum += f.p
				end
				expect(sum).to.be.near(1, 1e-9)
			end
		end)
		it("lists the fallback first, then the walk from its commonest, ranked 1..n", function()
			local finals = RollMath.finals(rows, 1)
			expect(finals[1].id).to.equal("A")
			expect(finals[2].id).to.equal("B")
			expect(finals[4].id).to.equal("D")
			for i, f in finals do
				expect(f.rank).to.equal(i)
			end
			expect(finals[4].oneIn).to.equal(1e6)
		end)
		it("gives the rarest exactly luck / N, and the next ones what the rarer left", function()
			local f = byId(RollMath.finals(rows, 1))
			expect(f.D.p).to.be.near(1e-6, 1e-15)
			expect(f.C.p).to.be.near((1 - 1e-6) * 1e-3, 1e-12)
			expect(f.B.p).to.be.near((1 - 1e-6) * (1 - 1e-3) * 0.1, 1e-12)
			expect(f.A.p).to.be.near((1 - 1e-6) * (1 - 1e-3) * 0.9, 1e-12)
			local lucky = byId(RollMath.finals(rows, 50))
			expect(lucky.D.p).to.be.near(50e-6, 1e-15)
		end)
		it("makes an animal certain once luck reaches its N, and nothing commoner is left", function()
			local f = byId(RollMath.finals(rows, 1000))
			expect(f.C.p).to.be.near(1 - 1e-3, 1e-12)
			expect(f.B.p).to.equal(0)
			expect(f.A.p).to.equal(0)
		end)
		it("applies a pity to its animal only", function()
			local f = byId(RollMath.finals(rows, 1, { D = 2 }))
			expect(f.D.p).to.be.near(2e-6, 1e-15)
			expect(f.C.p).to.be.near((1 - 2e-6) * 1e-3, 1e-12)
		end)
		it("leaves a row marked lucky = false at its base 1 in N at any luck", function()
			local marked = {
				{ id = "A", oneIn = 2, tier = "Common", fallback = true, lucky = false },
				{ id = "B", oneIn = 10, tier = "Rare", lucky = false },
				{ id = "C", oneIn = 1000, tier = "Epic", lucky = true },
			}
			local f = byId(RollMath.finals(marked, 50))
			expect(f.C.p).to.be.near(0.05, 1e-12)
			expect(f.B.p).to.be.near(0.95 * 0.1, 1e-12)
			expect(f.A.p).to.be.near(0.95 * 0.9, 1e-12)
			expect(RollMath.luckOf(marked[2], 50)).to.equal(1)
			expect(RollMath.luckOf(marked[3], 50)).to.equal(50)
			expect(RollMath.luckOf(rows[2], 50)).to.equal(50) -- no mark: luck as before
			local everything = byId(RollMath.finals(marked, 1e6))
			expect(everything.C.p).to.equal(1)
			expect(everything.B.p).to.equal(0)
		end)
	end)

	describe("RollMath.steps and draw", function()
		it("cuts a chance below 1 in `step` into whole steps whose product is the chance", function()
			for _, c in { 0.5, 1e-6, 3e-7, 1e-13, 2.5e-16 } do
				local product = 1
				local steps = RollMath.steps(c, R.step)
				for i, s in steps do
					product *= s
					if i < #steps then
						expect(s).to.equal(1 / R.step)
					else
						expect(s >= 1 / R.step - 1e-18).to.equal(true)
					end
				end
				expect(math.abs(product - c) <= c * 1e-9).to.equal(true)
			end
			expect(#RollMath.steps(1e-13, 1000000)).to.equal(3)
			expect(#RollMath.steps(0.5, 1000000)).to.equal(1)
		end)
		it("draws those steps: every integer step must come up 1, then the rest decides", function()
			-- 1e-13 at a step of 1e6: two integer steps, then a 0.1 chance
			expect(RollMath.draw(1e-13, scripted({ 1, 1 }, { 0.05 }), 1000000)).to.equal(true)
			expect(RollMath.draw(1e-13, scripted({ 1, 1 }, { 0.5 }), 1000000)).to.equal(false)
			expect(RollMath.draw(1e-13, scripted({ 1, 2 }, { 0 }), 1000000)).to.equal(false)
			local rng = scripted({ 7 }, { 0 })
			expect(RollMath.draw(1e-13, rng, 1000000)).to.equal(false)
			expect(rng.ints).to.equal(1) -- it stops at the first failed step
			expect(rng.nums).to.equal(0)
		end)
		it("needs no draw for a certain or an impossible chance", function()
			local rng = scripted({}, {})
			expect(RollMath.draw(1, rng, 1000000)).to.equal(true)
			expect(RollMath.draw(0, rng, 1000000)).to.equal(false)
			expect(rng.ints + rng.nums).to.equal(0)
		end)
	end)

	describe("RollMath.pick", function()
		it("walks from the rarest: a generator that says yes to everything catches the rarest", function()
			local row, p = RollMath.pick(rows, 1, scripted({ 1, 1, 1 }, { 0, 0, 0 }), 1000000)
			expect(row.id).to.equal("D")
			expect(p).to.be.near(1e-6, 1e-15)
		end)
		it("falls back to the commonest when every draw fails, with what the walk left", function()
			local row, p = RollMath.pick(rows, 1, scripted({}, {}), 1000000)
			expect(row.id).to.equal("A")
			expect(p).to.be.near((1 - 1e-6) * (1 - 1e-3) * 0.9, 1e-12)
		end)
		it("rolls what finals shows (200,000 seeded rolls at x100)", function()
			local rng = Random.new(20261205)
			local counts = { A = 0, B = 0, C = 0, D = 0 }
			local N = 200000
			for _ = 1, N do
				local row = RollMath.pick(rows, 100, rng, R.step)
				counts[row.id] += 1
			end
			for _, f in RollMath.finals(rows, 100) do
				local expected = f.p * N
				-- six standard deviations of a binomial count (and at least 3 for the empty rows)
				local slack = math.max(6 * math.sqrt(math.max(expected * (1 - f.p), 0)), 3)
				expect(math.abs(counts[f.id] - expected) <= slack).to.equal(true)
			end
		end)
	end)

	describe("RollMath.depthLuck", function()
		it("is x1 at the top of level 1 and x perLevel for every level passed, blended inside a level", function()
			expect(RollMath.depthLuck(1.75, 1, 0)).to.equal(1)
			expect(RollMath.depthLuck(1.75, 1, 1)).to.be.near(1.75)
			expect(RollMath.depthLuck(1.75, 2, 0)).to.be.near(1.75)
			expect(RollMath.depthLuck(1.75, 2, 0.5)).to.be.near(1.75 ^ 1.5)
			expect(RollMath.depthLuck(1.75, 30, 1)).to.be.near(1.75 ^ 30, 1)
			expect(RollMath.depthLuck(1.75, 3, 7)).to.be.near(1.75 ^ 3) -- `through` is clamped
		end)
	end)

	describe("RollMath.pity", function()
		local P = { enabled = true, startAt = 2, stepEvery = 0.25, step = 0.1, max = 2 }
		it("is off until the misses pass startAt x the expected tries, then climbs in steps to its max", function()
			expect(RollMath.pity(P, 0, 1)).to.equal(1)
			expect(RollMath.pity(P, 1.99, 1)).to.equal(1)
			expect(RollMath.pity(P, 2, 1)).to.be.near(1.1)
			expect(RollMath.pity(P, 2.25, 1)).to.be.near(1.2)
			expect(RollMath.pity(P, 2000, 1000)).to.be.near(1.1)
			expect(RollMath.pity(P, 100, 1)).to.equal(2)
		end)
		it("is always 1 when switched off", function()
			expect(RollMath.pity({ enabled = false, startAt = 2, stepEvery = 0.25, step = 0.1, max = 2 }, 100, 1)).to.equal(1)
		end)
	end)

	describe("RollMath.format, oneIn and tag", function()
		it("writes numbers the genre's way", function()
			expect(RollMath.format(5)).to.equal("5")
			expect(RollMath.format(2.5)).to.equal("2.5")
			expect(RollMath.format(1234)).to.equal("1,234")
			expect(RollMath.format(12345)).to.equal("12.3K")
			expect(RollMath.format(4500000)).to.equal("4.5M")
			expect(RollMath.format(2e9)).to.equal("2B")
			expect(RollMath.format(7.1e12)).to.equal("7.1T")
			expect(RollMath.format(3e15)).to.equal("3Qa")
			expect(RollMath.format(1e18)).to.equal("1Qi")
			expect(RollMath.format(999999)).to.equal("1M")
		end)
		it("writes a chance as 1 in N", function()
			expect(RollMath.oneIn(1 / 12345)).to.equal("1 in 12.3K")
			expect(RollMath.oneIn(0.5)).to.equal("1 in 2")
			expect(RollMath.oneIn(0)).to.equal("never")
		end)
		it("tags a catch by the animal's 1 in N", function()
			expect(RollMath.tag(10, R.tags)).to.equal(nil)
			expect(RollMath.tag(R.tags[1].oneIn, R.tags)).to.equal(R.tags[1].text)
			expect(RollMath.tag(R.tags[#R.tags].oneIn * 5, R.tags)).to.equal(R.tags[#R.tags].text)
		end)
	end)

	describe("RollMath.stretch", function()
		it("moves a ladder's top and keeps x1", function()
			expect(RollMath.stretch(1, 15, 10)).to.equal(1)
			expect(RollMath.stretch(10, 15, 10)).to.equal(15)
			local mid = RollMath.stretch(3, 15, 10)
			expect(mid > 3 and mid < 15).to.equal(true)
		end)
	end)
end
