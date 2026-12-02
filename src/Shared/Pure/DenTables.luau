--!strict
-- Dig for Animals: DenTables (pure)
-- Install: ReplicatedStorage/Game/Pure/DenTables (ModuleScript)
--
-- Builds one LihFolk Odds tier table per layer from GameConfig and turns it
-- into final odds at a given luck. DenService rolls AND displays from
-- `finals`, so the odds a player sees cannot drift from the odds the server
-- rolls (vault: Paid Random Items and Odds Disclosure in Practice).
--   layer  decides WHICH animals are in the table and their base tier weights
--   luck   the one luck number (shovel x snack x boosts, already capped by
--          EggHatch) applied by ONE rule (vault: RNG Drops and Luck Systems,
--          "pick one definition and apply it everywhere"):
--            ranked (GameConfig.Luck.ranked = true): an outcome marked lucky
--              at rank r of n gets its chance x L^(((r-1)/(n-1))^spread), so
--              the rarest outcome is exactly L times as likely. Outcomes not
--              marked lucky share what is left in proportion to their weights
--              and together never fall below lowestFloor.
--            otherwise: the library rule (Odds.Flatten): every lucky tier's
--              weight x L, then everything is renormalised.
-- The lowest tier is never lucky, so every den stays uncertain.
-- Status: run in Studio (specs, and the live odds at luck 1.1, 2026-11-26).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Odds = require(ReplicatedStorage:WaitForChild("LihFolk"):WaitForChild("Odds"))

local DenTables = {}

export type Tables = { [string]: { Odds.Tier } }
export type LuckRule = { ranked: boolean?, spread: number?, lowestFloor: number? }

-- Returns tables[layerId] (a tier list) for every layer that has tiers. Errors
-- with a clear message on bad config.
function DenTables.build(
	layers: { any },
	rarities: { [string]: { lucky: boolean } },
	rarityOrder: { string },
	animals: { [string]: { rarity: string, layer: number } }
): Tables
	local rank: { [string]: number } = {}
	for index, name in rarityOrder do
		rank[name] = index
	end
	local tables: Tables = {}
	for layerIndex, layer in layers do
		if layer.tiers then
			assert(tables[layer.id] == nil, `DenTables: layer '{layer.id}' listed twice`)
			local label = `Den {layer.id}`
			local tiers: { Odds.Tier } = {}
			local lastRank = 0
			for _, tier in layer.tiers do
				local rarity = rarities[tier.rarity]
				assert(rarity and rank[tier.rarity], `{label}: unknown rarity '{tier.rarity}'`)
				assert(rank[tier.rarity] > lastRank, `{label}: tiers must be listed in ascending rarity`)
				lastRank = rank[tier.rarity]
				local items: { Odds.Item } = {}
				for _, entry in tier.animals do
					local animal = animals[entry.id]
					assert(animal, `{label}: unknown animal '{entry.id}'`)
					assert(animal.rarity == tier.rarity, `{label}: {entry.id} is {animal.rarity} but sits in the {tier.rarity} tier`)
					assert(animal.layer == layerIndex, `{label}: {entry.id} belongs to layer {animal.layer}`)
					table.insert(items, { id = entry.id, weight = entry.weight })
				end
				table.insert(tiers, { name = tier.rarity, weight = tier.weight, lucky = rarity.lucky == true, items = items })
			end
			Odds.Validate(label, tiers)
			assert(tiers[1].weight > 0, `{label}: the lowest tier must stay reachable`)
			assert(not tiers[1].lucky, `{label}: the lowest tier may never be lucky: it keeps every den uncertain`)
			local sum = 0
			for _, final in Odds.Flatten(tiers) do
				sum += final.p
			end
			assert(math.abs(sum - 1) < 1e-9, `{label}: odds sum to {sum * 100}%`)
			tables[layer.id] = tiers
		end
	end
	return tables
end

-- One tier table for a trait roll (mutation or size): every outcome is its own
-- tier, including the plain one, so the table sums to 100%.
function DenTables.traits(label: string, list: { { id: string, weight: number, lucky: boolean? } }): { Odds.Tier }
	local tiers: { Odds.Tier } = {}
	for _, entry in list do
		table.insert(tiers, { name = entry.id, weight = entry.weight, lucky = entry.lucky == true, items = { { id = entry.id, weight = 1 } } })
	end
	Odds.Validate(label, tiers)
	assert(tiers[1].weight > 0, `{label}: the first (plain) outcome must stay reachable`)
	assert(not tiers[1].lucky, `{label}: the first (plain) outcome may never be lucky`)
	local sum = 0
	for _, final in Odds.Flatten(tiers) do
		sum += final.p
	end
	assert(math.abs(sum - 1) < 1e-9, `{label}: odds sum to {sum * 100}%`)
	return tiers
end

-- Errors unless the luck rule's numbers can work. Call at startup.
function DenTables.validateRule(rule: LuckRule)
	if rule.ranked == true then
		local spread, floor = rule.spread, rule.lowestFloor
		assert(type(spread) == "number" and spread == spread and spread > 0 and spread < math.huge, "Luck.spread must be a number above 0")
		assert(type(floor) == "number" and floor > 0 and floor < 1, "Luck.lowestFloor must be between 0 and 1")
	end
end

-- Final-outcome probabilities for one table at a given luck (p sums to 1).
-- `luck` is already capped (EggHatch.GetEffectiveLuck); this only shapes it.
function DenTables.finals(tiers: { Odds.Tier }, luck: number, rule: LuckRule?): { Odds.Final }
	if rule == nil or rule.ranked ~= true or #tiers < 2 then
		return (Odds.Flatten(tiers, { luck = luck }))
	end
	local n = #tiers
	local spread = rule.spread or 1
	local floor = rule.lowestFloor or 0
	local total = 0
	for _, tier in tiers do
		total += tier.weight
	end
	local p: { number } = {}
	local luckySum, plainBase = 0, 0
	for r, tier in tiers do
		local q = tier.weight / total
		if r >= 2 and tier.lucky then
			p[r] = q * luck ^ (((r - 1) / (n - 1)) ^ spread)
			luckySum += p[r]
		else
			p[r] = q
			plainBase += q
		end
	end
	-- Past a very high luck the lucky outcomes would crowd out the rest: hold
	-- the outcomes that are not lucky at lowestFloor together.
	if 1 - luckySum < floor then
		local scale = (1 - floor) / luckySum
		for r, tier in tiers do
			if r >= 2 and tier.lucky then
				p[r] *= scale
			end
		end
		luckySum = 1 - floor
	end
	local shaped: { Odds.Tier } = {}
	for r, tier in tiers do
		local weight = if r >= 2 and tier.lucky then p[r] else p[r] * (1 - luckySum) / plainBase
		table.insert(shaped, { name = tier.name, weight = weight, lucky = false, items = tier.items })
	end
	return (Odds.Flatten(shaped))
end

return DenTables
