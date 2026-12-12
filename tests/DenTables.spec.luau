--!nonstrict
-- Dig for Animals spec: DenTables (the one luck rule), IncomeMath and GameConfig consistency. Pure logic only.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Game = ReplicatedStorage:WaitForChild("Game")
local Odds = require(ReplicatedStorage:WaitForChild("LihFolk").Odds)
local DenTables = require(Game.Pure.DenTables)
local IncomeMath = require(Game.Pure.IncomeMath)
local DigMath = require(Game.Pure.DigMath)
local GameConfig = require(Game.GameConfig)
-- The roster's animals in biomes the world does not have yet (6-10 since 2026-12-07): in GameConfig.Animals, in no
-- biome's table, their income band their roster biome.
local WAITING = {}
for _, row in require(Game.RosterOdds) do
	if row.biome > #GameConfig.Biomes then
		table.insert(WAITING, row.id)
	end
end

local RULE = GameConfig.Luck
local UNIFORM = { ranked = false }

local function build()
	return DenTables.build(GameConfig.Biomes, GameConfig.Rarities, GameConfig.RarityOrder, GameConfig.Animals)
end

local function sum(finals)
	local s = 0
	for _, f in finals do
		s += f.p
	end
	return s
end

-- Probability of each tier (rank) in a finals list.
local function byRank(finals)
	local out = {}
	for _, f in finals do
		out[f.rank] = (out[f.rank] or 0) + f.p
	end
	return out
end

return function()
	describe("DenTables.build on GameConfig", function()
		it("builds one tier list for every playable biome, and none for the rest", function()
			local tables = build()
			local playable = DigMath.deepestPlayable(GameConfig.Biomes)
			for index, layer in GameConfig.Biomes do
				if index <= playable then
					expect(tables[layer.id]).to.be.ok()
					expect(#tables[layer.id] >= 2).to.equal(true)
				else
					expect(tables[layer.id]).to.equal(nil)
				end
			end
		end)
		it("sums to 100% at every luck from 1 to the cap, under both rules", function()
			for _, tiers in build() do
				for _, luck in { 1, 1.05, 1.5, 2.5, 4, RULE.cap } do
					expect(sum(DenTables.finals(tiers, luck, RULE))).to.be.near(1, 1e-9)
					expect(sum(DenTables.finals(tiers, luck, UNIFORM))).to.be.near(1, 1e-9)
				end
			end
		end)
		it("at luck 1 the ranked rule gives every tier its plain weight share", function()
			for _, tiers in build() do
				local total = 0
				for _, tier in tiers do
					total += tier.weight
				end
				local p = byRank(DenTables.finals(tiers, 1, RULE))
				for rank, tier in tiers do
					expect(p[rank]).to.be.near(tier.weight / total, 1e-12)
				end
			end
		end)
		-- With the stand-in tables (Commons 70%) this held exactly up to x8. The roster's tables (2026-12-07) give the
		-- fallback a smaller share, so the floor comes sooner; the rule's promise is the same either way.
		it("keeps its promise: the rarest animal is exactly L times as likely until Commons reach the floor, never more", function()
			for _, tiers in build() do
				local base = byRank(DenTables.finals(tiers, 1, RULE))
				for _, luck in { 1.05, 1.6, 2.5, 4, 8 } do
					local p = byRank(DenTables.finals(tiers, luck, RULE))
					expect(p[1] >= RULE.lowestFloor - 1e-12).to.equal(true)
					if p[1] > RULE.lowestFloor + 1e-9 then
						expect(p[#tiers]).to.be.near(base[#tiers] * luck, 1e-9)
					else
						expect(p[#tiers] <= base[#tiers] * luck + 1e-9).to.equal(true)
					end
				end
			end
		end)
		-- Since 2026-12-02 the cap is x32 (shovels go to x10). With today's layer tables the outcomes that are not
		-- lucky reach lowestFloor at about x9; from there every lucky outcome is scaled down together.
		it("from x10 to the cap holds Commons at the floor: the rarest animal gains, but never more than L times", function()
			for _, tiers in build() do
				local base = byRank(DenTables.finals(tiers, 1, RULE))
				local last = base[#tiers]
				for _, luck in { 10, 16, RULE.cap } do
					local p = byRank(DenTables.finals(tiers, luck, RULE))
					expect(p[1] >= RULE.lowestFloor - 1e-12).to.equal(true)
					expect(p[#tiers] <= base[#tiers] * luck + 1e-9).to.equal(true)
					expect(p[#tiers] > last).to.equal(true)
					last = p[#tiers]
				end
			end
		end)
		it("raises every lucky tier from luck 1 to the cap and never makes any outcome certain", function()
			for _, tiers in build() do
				local low = byRank(DenTables.finals(tiers, 1, RULE))
				local high = byRank(DenTables.finals(tiers, RULE.cap, RULE))
				for rank = 2, #tiers do
					expect(high[rank] > low[rank]).to.equal(true)
					expect(high[rank] < 1).to.equal(true)
				end
				expect(high[1] < low[1] and high[1] >= RULE.lowestFloor - 1e-12).to.equal(true)
			end
		end)
		it("matches its own rolls (chi-square) at luck 1, 4 and the cap", function()
			local rng = Random.new(20261125)
			local n = 20000
			for _, tiers in build() do
				for _, luck in { 1, 4, RULE.cap } do
					local finals = DenTables.finals(tiers, luck, RULE)
					local counts = {}
					for _ = 1, n do
						local id = Odds.Pick(finals, rng).id
						counts[id] = (counts[id] or 0) + 1
					end
					local chi, dof = Odds.ChiSquare(finals, counts, n)
					-- 7 layers x 3 lucks = 21 tables, so the bar is set for about a 1-in-10,000 false
					-- alarm per table. A real mismatch gives a chi-square in the hundreds at this size.
					expect(chi / dof < 8).to.equal(true)
				end
			end
		end)
	end)

	describe("DenTables.finals clamp and refusals", function()
		local rarities = { Common = { lucky = false }, Rare = { lucky = true } }
		local order = { "Common", "Rare" }
		local animals = { A = { rarity = "Common", layer = 1 }, B = { rarity = "Rare", layer = 1 } }
		local layer = { id = "L", tiers = {
			{ rarity = "Common", weight = 50, animals = { { id = "A", weight = 1 } } },
			{ rarity = "Rare", weight = 50, animals = { { id = "B", weight = 1 } } },
		} }
		it("holds the outcomes that are not lucky at lowestFloor at a huge luck", function()
			local tiers = DenTables.build({ layer }, rarities, order, animals).L
			local p = byRank(DenTables.finals(tiers, 100, RULE))
			expect(p[1]).to.be.near(RULE.lowestFloor, 1e-12)
			expect(p[1] + p[2]).to.be.near(1, 1e-12)
		end)
		it("refuses a lucky lowest tier", function()
			expect(function()
				DenTables.build({ layer }, { Common = { lucky = true }, Rare = { lucky = true } }, order, animals)
			end).to.throw("lowest tier")
		end)
		it("refuses a lucky first trait outcome", function()
			expect(function()
				DenTables.traits("Bad", { { id = "None", weight = 1, lucky = true }, { id = "Gold", weight = 1 } })
			end).to.throw("plain")
		end)
		it("refuses a bad rule", function()
			expect(function()
				DenTables.validateRule({ ranked = true, spread = 0, lowestFloor = 0.15 })
			end).to.throw()
			expect(function()
				DenTables.validateRule({ ranked = true, spread = 1, lowestFloor = 1 })
			end).to.throw()
			DenTables.validateRule(RULE)
		end)
		it("refuses an animal in the wrong rarity tier or the wrong layer", function()
			local wrongTier = { id = "L", tiers = { { rarity = "Common", weight = 1, animals = { { id = "B", weight = 1 } } } } }
			expect(function()
				DenTables.build({ wrongTier }, rarities, order, animals)
			end).to.throw("sits in")
			-- "Other" has no tiers and is skipped, so L sits at index 2 while animal A belongs to layer 1.
			expect(function()
				DenTables.build({ { id = "Other" }, layer }, rarities, order, animals)
			end).to.throw("belongs to")
		end)
		it("skips layers that have no tiers", function()
			local tables = DenTables.build({ layer, { id = "Empty" } }, rarities, order, animals)
			expect(tables.Empty).to.equal(nil)
			expect(tables.L).to.be.ok()
		end)
	end)

	describe("trait tables", function()
		for _, pair in { { "Mutations", GameConfig.Mutations }, { "Sizes", GameConfig.Sizes } } do
			it(pair[1] .. " sum to 100% and do not move with luck while no row is lucky", function()
				local tiers = DenTables.traits(pair[1], pair[2])
				local low = DenTables.finals(tiers, 1, RULE)
				local high = DenTables.finals(tiers, RULE.cap, RULE)
				expect(sum(low)).to.be.near(1, 1e-9)
				expect(sum(high)).to.be.near(1, 1e-9)
				local anyLucky = false
				for _, entry in pair[2] do
					anyLucky = anyLucky or entry.lucky == true
				end
				if not anyLucky then
					for i, f in low do
						expect(high[i].p).to.be.near(f.p, 1e-12)
					end
				end
			end)
		end
		it("with Big and Huge lucky, x4 gives Huge 12% and Big 30.24%, the rest shared 15:70", function()
			local sizes = {
				{ id = "Tiny", weight = 15 }, { id = "Normal", weight = 70 },
				{ id = "Big", weight = 12, lucky = true }, { id = "Huge", weight = 3, lucky = true },
			}
			local p = byRank(DenTables.finals(DenTables.traits("Sizes", sizes), 4, RULE))
			expect(p[4]).to.be.near(0.12, 1e-9)
			expect(p[3]).to.be.near(0.12 * 4 ^ (2 / 3), 1e-9)
			local rest = 1 - p[3] - p[4]
			expect(p[1]).to.be.near(rest * 15 / 85, 1e-9)
			expect(p[2]).to.be.near(rest * 70 / 85, 1e-9)
		end)
		it("refuses a table whose plain outcome is unreachable", function()
			expect(function()
				DenTables.traits("Bad", { { id = "None", weight = 0 }, { id = "Gold", weight = 1 } })
			end).to.throw("reachable")
		end)
	end)

	describe("luck stacking", function()
		it("multiplies shovel and snack under the cap (EggHatch.combineLuck)", function()
			local EggHatch = require(ServerScriptService:WaitForChild("LihFolk").EggHatch)
			expect(EggHatch.combineLuck({ 2.5, 1.6 }, RULE.cap)).to.be.near(4, 1e-9)
			expect(EggHatch.combineLuck({ 10, 1.6 }, RULE.cap)).to.be.near(16, 1e-9)
			expect(EggHatch.combineLuck({ 10, 1.6, 2 }, RULE.cap)).to.be.near(32, 1e-9)
			expect(EggHatch.combineLuck({ 10, 1.6, 4 }, RULE.cap)).to.be.near(RULE.cap, 1e-9)
		end)
	end)

	describe("IncomeMath", function()
		local mutations = { None = { id = "None", income = 1 }, Golden = { id = "Golden", income = 2 }, Rainbow = { id = "Rainbow", income = 12 } }
		local sizes = { Normal = { id = "Normal", income = 1 }, Huge = { id = "Huge", income = 5 } }
		local animal = { income = 10 }
		it("multiplies mutation and size, capped", function()
			expect(IncomeMath.income(animal, { M = "Golden", S = "Huge" }, mutations, sizes, 20)).to.be.near(100)
			expect(IncomeMath.income(animal, { M = "Rainbow", S = "Huge" }, mutations, sizes, 20)).to.be.near(200)
			expect(IncomeMath.income(animal, { M = "Rainbow", S = "Huge" }, mutations, sizes)).to.be.near(600)
		end)
		it("treats missing or unknown traits as x1", function()
			expect(IncomeMath.income(animal, nil, mutations, sizes, 20)).to.be.near(10)
			expect(IncomeMath.income(animal, { M = "Nope", S = "Nope" }, mutations, sizes, 20)).to.be.near(10)
		end)
		it("pays whole release coins, at least 1", function()
			expect(IncomeMath.releaseCoins(1, 10)).to.equal(10)
			expect(IncomeMath.releaseCoins(0.05, 10)).to.equal(1)
			expect(IncomeMath.releaseCoins(2.57, 10)).to.equal(25)
		end)
	end)

	describe("GameConfig consistency", function()
		it("gives every animal a positive income, and a biome that lists it at its income band (or waits for one)", function()
			local listed = {}
			for _, id in WAITING do
				listed[id] = GameConfig.Animals[id].layer -- no biome yet: its income band stays its old layer's
			end
			for index, layer in GameConfig.Biomes do
				for _, tier in layer.tiers or {} do
					for _, entry in tier.animals do
						expect(listed[entry.id]).to.equal(nil)
						listed[entry.id] = index
					end
				end
			end
			for id, animal in GameConfig.Animals do
				expect(animal.income > 0 and animal.releaseCoins >= 1).to.equal(true)
				expect(listed[id]).to.equal(animal.layer)
			end
		end)
		it("scripts onboarding dens only with animals from the first layer", function()
			for _, den in GameConfig.Onboarding.firstDive do
				if den.species then
					expect(GameConfig.Animals[den.species].layer).to.equal(1)
				end
			end
		end)
		it("has a free baseline snack and one starter of each gear", function()
			expect(GameConfig.Snacks[GameConfig.SnackOrder[1]].free).to.equal(true)
			expect(GameConfig.Shovels[1].price).to.equal(0)
			expect(GameConfig.Lanterns[1].price).to.equal(0)
			expect(GameConfig.Cages[1].price).to.equal(0)
			expect(GameConfig.Cages[1].capacity >= 1).to.equal(true)
		end)
	end)
end
