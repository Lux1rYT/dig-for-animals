--!strict
-- Dig for Animals: EconomySimV2 (Studio-only dev tool, not in the published place)
-- Install: ServerStorage/Dev/EconomySimV2 (ModuleScript), from test.project.json
--
-- Economy sim v2 (phase D1, the throw loop; Max approved D1 on 2026-12-02). Bots play the shovel drop's ending A with
-- the real GameConfig and the server's own pure maths: DropMath (where a throw lands, its show's seconds, the luck by
-- depth), LevelMath (30 levels), DenTables (the roll), IncomeMath, PlotMath (the backpack rule), GearMath, SmashMath,
-- RebirthMath. EconomySim (v1) stays for the hand dig.
-- The model:
--   * One animal per throw. A throw: the bot presses DIG (`react` after the last animal landed beside it), then THROW on
--     the bar (`bar` seconds; the zone from `zones`: BAD / GOOD / GREAT / PERFECT, the head start from DigBar.zones).
--     It lands per DropMath.reach in the deepest open biome; the animal shows at the show's end + Drop.revealDelay and
--     lands beside the bot AFTER seconds later (the next throw is ready then; measured 5.0-5.1 s in Studio, 2026-12-02).
--     A skip (`skip` share of throws) cuts the show at Drop.skipAfter and hurries the name.
--   * The roll: the landed biome's table at min(shovel x snack x DropMath.luckAt(depth), Luck.cap); mutation and size
--     at the same luck. A snack is bought and armed when it costs at most `snackShare` of a throw's income.
--   * The backpack rule (PlotMath): the animal takes a free plot spot, else the backpack; EQUIP BEST after a throw when
--     something in the backpack beats the plot (`equipSeconds`); with both full, SELL WEAKEST before the throw.
--     Only plot animals earn, x the Habitat, x the rebirth multiplier.
--   * 30 levels: the world's 4 biomes (WorldInfo.rows: run it in the dev place, in Play) and GameConfig.FutureBiomes
--     (5-10, placeholders below biome 4's band). Training at the boulder as v1: when the next level's gate is at most
--     `horizon` seconds of smashing away, or when a paid-for rebirth waits on Rebirth.needsBiome's level needsLevel.
--   * Sky events (D2): every run starts at a random moment of the sky's clock; a throw's mutation is rolled under the
--     event running then (Pure/SkyEvents, the server's own tables), like the server's DenService.
--   * Lucky Hour (2026-12-02): the free one only (a bot spends no Robux): every LuckyHour.freeEveryThrows throws the
--     bot's luck is x LuckyHour.multiplier for LuckyHour.seconds of its time, under Luck.cap.
--   * Shopping as v1, with the D1 ladders: the cheapest of the next shovel, habitat, backpack, plot spot and boulder
--     (boulders weighted by boulderBias), while it costs under 40% of the next rebirth. Snacks are not counted as buys.
-- v3 (phase D3, the genre's odds; Max approved 2026-12-05): with GameConfig.Roll.mode = "rarestFirst" the roll is
-- Pure/RollMath's rarest-first walk with the server's soft pity, at shovel x snack x Lucky Hour x the depth luck
-- (DropMath.luckAt with GameConfig.Roll: x Roll.perLevel a level inside the biome, x1 at every biome's top since
-- 2026-12-07) and no cap but Roll.ceiling; mutations and sizes
-- take no luck. EconomySimV2.tables picks the animals:
--   "game"    what the game rolls today: GameConfig.Roll.oneIn for the biomes' stand-in animals (the default)
--   "roster"  the animals chat's 115 animals (Shared/RosterOdds), earning Economy.layerIncome[min(biome, 7)] x
--             rarityIncome[tier] x the placeholder biome's incomeScale; what S4 swaps the game onto
-- The report ends with the chase: for each biome's rarest animal, its base 1 in N, the luck a bot really threw with
-- there (the geometric mean over its throws; "est." where no run got there: the top shovel at the middle of the
-- biome), its "for you" 1 in N and the hours to a 50% chance of one.
-- Run in PLAY mode on the server (Edit mode keeps old module copies):
--   print(require(game.ServerStorage.Dev.EconomySimV2).report({ runs = 100, minutes = 180 }))
-- A bot is not a child on a phone: it never gets lost, never reads, never idles. Its times are a lower bound.
-- Status: run in Studio (see the scripting plan's D1 section for the latest numbers).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = ReplicatedStorage:WaitForChild("Game")
local GameConfig = require(Game:WaitForChild("GameConfig")) :: any
local Odds = require(ReplicatedStorage:WaitForChild("LihFolk"):WaitForChild("Odds"))
local DenTables = require(Game.Pure.DenTables)
local IncomeMath = require(Game.Pure.IncomeMath)
local GearMath = require(Game.Pure.GearMath)
local RebirthMath = require(Game.Pure.RebirthMath)
local SmashMath = require(Game.Pure.SmashMath)
local LevelMath = require(Game.Pure.LevelMath)
local DropMath = require(Game.Pure.DropMath)
local PlotMath = require(Game.Pure.PlotMath)
local SkyEvents = require(Game.Pure.SkyEvents)
local RollMath = require(Game.Pure.RollMath)
local RosterOdds = require(Game:WaitForChild("RosterOdds")) :: { any }
local WorldInfo = require(Game:WaitForChild("WorldInfo"))

local EconomySimV2 = {}

EconomySimV2.tables = "game" -- "game" or "roster" (v3, rarest-first only)
EconomySimV2.training = 1 -- round 24's training ladder, for its proposal: Dig Power a smash x this (2 .. 64; not in the game)
EconomySimV2.chaseThrowsPerHour = 100 -- the proposal's dial: a child's throws an hour (a bot's own rate is printed too)
-- Game-pass proposal dials (2026-12-10, not in the game): plot income x coins; backpack places + packPlaces; the fall and
-- the ride home fallSpeed times faster (the reveal and the name hold unchanged).
EconomySimV2.passes = { coins = 1, packPlaces = 0, fallSpeed = 1 }

export type Bot = {
	name: string,
	firstThrowAt: number, -- seconds from spawn to the first DIG press (the walk to the pit)
	react: number, -- seconds from the animal landing beside it to pressing DIG again
	bar: number, -- seconds on the dig bar before THROW
	zones: { number }, -- chance of each DigBar zone, in its order (Bad, Good, Great, Perfect)
	skip: number, -- share of throws skipped
	snackShare: number, -- spends up to this share of a throw's income on a snack
	horizon: number, -- trains when the next level is at most this many seconds of smashing away
	switchSeconds: number, -- walking from the pit to the boulder and holding to start
	equipSeconds: number, -- opening My Animals and pressing EQUIP BEST
	sellSeconds: number, -- reading "Backpack full!" and tapping SELL WEAKEST
}

EconomySimV2.Bots = {
	typical = { name = "typical", firstThrowAt = 12, react = 0.8, bar = 1.4, zones = { 0.1, 0.3, 0.4, 0.2 }, skip = 0, snackShare = 0.2, horizon = 180, switchSeconds = 4, equipSeconds = 3, sellSeconds = 2 },
	slow = { name = "slow", firstThrowAt = 20, react = 1.6, bar = 2.2, zones = { 0.25, 0.4, 0.25, 0.1 }, skip = 0, snackShare = 0.1, horizon = 150, switchSeconds = 6, equipSeconds = 6, sellSeconds = 4 },
	grinder = { name = "grinder", firstThrowAt = 8, react = 0.4, bar = 1.1, zones = { 0.05, 0.2, 0.4, 0.35 }, skip = 0.6, snackShare = 0.3, horizon = 300, switchSeconds = 3, equipSeconds = 2, sellSeconds = 1.5 },
} :: { [string]: Bot }

EconomySimV2.boulderBias = 0.5

local C = GameConfig
local D = C.Drop
local LV = C.Levels
local LCOUNT = LV.count
local SMASH = C.Smash
-- After the animal shows: its name types in (about 0.65 s), holds, rides up, flies home, settles (0.35 s).
local TYPING, SETTLE = 0.65, 0.35
local AFTER = TYPING + D.nameHoldSeconds + D.riseSeconds + D.homeSeconds + SETTLE
local AFTER_SKIPPED = 0.3 + D.riseSeconds + D.homeSeconds + SETTLE

-- The 30 levels: the world's biomes, then the placeholders below biome 4's band.
local rows: { any } = {}
for _, row in WorldInfo.rows() do
	table.insert(rows, row)
end
do
	local last = rows[#rows]
	local height = last.to - last.from
	for k, f in C.FutureBiomes do
		local off = height * k
		table.insert(rows, {
			id = f.id,
			index = #rows + 1,
			name = f.name,
			from = last.from + off,
			to = last.to + off,
			revealAt = last.revealAt + off,
			top = last.top + off,
			color = last.color,
			powerRequired = f.levelPower[1],
			levelPower = f.levelPower,
			swings = last.swings,
			denSpacing = last.denSpacing,
			luck = 1,
			tiers = f.tiers,
			incomeScale = f.incomeScale or 1,
		})
	end
end
local LEVELS_TOTAL = #rows * LCOUNT

-- Each biome's den table, built alone (biomes 8-10 reuse the Magma Core's animals).
local tables: { [string]: { Odds.Tier } } = {}
do
	local loose: { [string]: any } = {}
	for id, a in C.Animals do
		loose[id] = { rarity = a.rarity, layer = 1 }
	end
	for _, row in rows do
		tables[row.id] = DenTables.build({ { id = row.id, tiers = row.tiers } }, C.Rarities, C.RarityOrder, loose)[row.id]
	end
end
local mutationTiers = DenTables.traits("Mutations", C.Mutations)
local eventTiers: { [string]: { Odds.Tier } } = {}
for _, ev in C.SkyEvents.events do
	eventTiers[ev.id] = DenTables.traits(ev.id, SkyEvents.boosted(C.Mutations, ev.mutation, C.SkyEvents.boost))
end
local sizeTiers = DenTables.traits("Sizes", C.Sizes)
local mutationsById = IncomeMath.byId(C.Mutations)
local sizesById = IncomeMath.byId(C.Sizes)
local rarityRank: { [string]: number } = {}
for i, r in C.RarityOrder do
	rarityRank[r] = i
end

-- v3: the rarest-first tables. "game": each biome's tiers at GameConfig.Roll.oneIn; "roster": RosterOdds by biome.
local R = C.Roll
local RF = R.mode == "rarestFirst"
local gameRows: { { any } } = {}
local rosterRows: { { any } } = {}
local rosterIncome: { [string]: number } = {}
for b, row in rows do
	local list = {}
	for t, tier in row.tiers do
		for _, entry in tier.animals do
			table.insert(list, { id = entry.id, tier = tier.rarity, oneIn = R.oneIn[entry.id], fallback = t == 1, lucky = R.isLucky(tier.rarity) })
		end
	end
	gameRows[b] = list
	rosterRows[b] = {}
end
for _, a in RosterOdds do
	if rosterRows[a.biome] then
		table.insert(rosterRows[a.biome], { id = a.id, tier = a.tier, oneIn = a.oneIn, fallback = a.fallback, lucky = R.isLucky(a.tier) })
		local E = C.Economy
		rosterIncome[a.id] = E.layerIncome[math.min(a.biome, #E.layerIncome)] * E.rarityIncome[a.tier] * (rows[a.biome].incomeScale or 1)
	end
end
local function rollRows(b: number): { any }
	return if EconomySimV2.tables == "roster" and #rosterRows[b] > 0 then rosterRows[b] else gameRows[b]
end
local function rarestOf(b: number): any
	return (RollMath.order(rollRows(b)))[1]
end

local finalsCache: { [string]: { Odds.Final } } = {}
local function finalsFor(id: string, tiers: { Odds.Tier }, luck: number): { Odds.Final }
	local key = `{id}|{math.floor(luck * 100 + 0.5)}`
	local f = finalsCache[key]
	if not f then
		f = DenTables.finals(tiers, luck, C.Luck)
		finalsCache[key] = f
	end
	return f
end

-- The deepest biome Dig Power has opened.
local function openOf(power: number): number
	local open = 1
	for i, row in rows do
		if power >= row.powerRequired then
			open = i
		end
	end
	return open
end

-- How many of the 30 levels are open.
local function levelsOpen(power: number): number
	local n = 0
	for _, row in rows do
		n += LevelMath.openLevels(row, power)
	end
	return n
end

local function rebirthGate(): number
	local needs = C.Rebirth.needsBiome or 0
	return if needs > 0 then LevelMath.gate(rows[needs], C.Rebirth.needsLevel or 1) else 0
end

local function nextGate(power: number): number?
	local _, _, need = LevelMath.next(rows, power)
	return need
end

-- pityBy: the bot's pity counts ({ [biome index] = expected catches missed }), as the server's Pity slice.
local function roll(rng: Random, row: any, luck: number, skyT: number, pityBy: { [number]: number }): any
	local ev = SkyEvents.eventAt(C.Sky, C.SkyEvents, skyT)
	local mTiers = if ev then eventTiers[ev.id] else mutationTiers
	local id, tier, base, rarest
	if RF then
		-- the server's DenService.Roll: the walk with the soft pity; mutation and size at x1
		local b = row.index
		local list = rollRows(b)
		local top = rarestOf(b)
		local picked = RollMath.pick(list, luck, rng, R.step, { [top.id] = RollMath.pity(R.pity, pityBy[b] or 0, 1) })
		pityBy[b] = if picked.id == top.id then 0 else (pityBy[b] or 0) + RollMath.chance(top.oneIn, RollMath.luckOf(top, luck))
		id, tier, rarest = picked.id, picked.tier, picked.id == top.id
		base = if EconomySimV2.tables == "roster" and rosterIncome[id] then rosterIncome[id] else C.Animals[id].income * (row.incomeScale or 1)
		luck = 1
	else
		local pick = Odds.Pick(finalsFor(row.id, tables[row.id], luck), rng)
		id, tier, rarest = pick.id, pick.tier, false
		base = C.Animals[id].income * (row.incomeScale or 1)
	end
	local traits = { M = Odds.Pick(finalsFor(if ev then "M" .. ev.id else "M", mTiers, luck), rng).id, S = Odds.Pick(finalsFor("S", sizeTiers, luck), rng).id }
	local income = IncomeMath.income({ income = base }, traits, mutationsById, sizesById, C.Economy.traitIncomeCap)
	return { id = id, rarity = tier, income = income, rank = rarityRank[tier] or 0, mutated = traits.M ~= "None", boosted = ev ~= nil and traits.M == ev.mutation, rarest = rarest }
end

local function habitat(s: any): number
	return C.Habitats[s.habitat].income
end

local function incomeRate(s: any): number
	local total = 0
	for _, a in s.plot do
		total += a.income
	end
	return total * habitat(s) * RebirthMath.multiplier(s.rebirths, C.Rebirth) * EconomySimV2.passes.coins
end

local function advance(s: any, seconds: number)
	s.coins += incomeRate(s) * seconds
	s.t += seconds
	s.luckyLeft = math.max((s.luckyLeft or 0) - seconds, 0) -- Lucky Hour counts down with any time in the game
end

local function spots(s: any): number
	return s.rooms * C.Burrow.animalsPerRoom
end

local function packSize(s: any): number
	return C.Backpacks[s.backpack].size + EconomySimV2.passes.packPlaces
end

-- PlotMath's view of the bot's animals (uids are their list positions).
local function asRows(s: any): ({ PlotMath.Animal }, { [string]: any })
	local out: { PlotMath.Animal } = {}
	local byUid: { [string]: any } = {}
	for i, a in s.plot do
		local uid = `p{i}`
		table.insert(out, { uid = uid, rate = a.income, onPlot = true, rank = a.rank })
		byUid[uid] = a
	end
	for i, a in s.pack do
		local uid = `b{i}`
		table.insert(out, { uid = uid, rate = a.income, onPlot = false, rank = a.rank })
		byUid[uid] = a
	end
	return out, byUid
end

local function equipBest(s: any, bot: Bot)
	local list, byUid = asRows(s)
	local best, changes = PlotMath.bestPlan(list, spots(s))
	if changes == 0 then
		return
	end
	local plot, pack = {}, {}
	for _, row in list do
		table.insert(if best[row.uid] then plot else pack, byUid[row.uid])
	end
	s.plot, s.pack = plot, pack
	s.equips += 1
	advance(s, bot.equipSeconds)
end

local function sellWeakest(s: any, bot: Bot)
	local list, byUid = asRows(s)
	local pick = PlotMath.weakest(list)
	if not pick then
		return
	end
	local a = byUid[pick.uid]
	local from = if pick.onPlot then s.plot else s.pack
	table.remove(from, table.find(from, a) :: number)
	s.coins += IncomeMath.releaseCoins(a.income, C.Economy.releaseCoinsPerIncome)
	if s.rebirths == 0 then
		s.sells += 1
	end
	advance(s, bot.sellSeconds)
end

local function boost(s: any): number
	return if C.Rebirth.boostsSmash then RebirthMath.multiplier(s.rebirths, C.Rebirth) else 1
end

local function smashRate(s: any): number
	return SmashMath.perSecond(SMASH.boulders[s.boulder].perSmash * EconomySimV2.training, boost(s), SMASH)
end

local function noteLevels(s: any)
	local n = levelsOpen(s.power)
	-- 2026-12-11: the first time each level opens in ANY life, with that life (rows 9-10: which life first reaches a
	-- biome, for the reopen rule's FIRST_REACHED)
	for L = 2, n do
		if not s.anyLevelAt[L] then
			s.anyLevelAt[L] = { t = s.t, life = s.rebirths }
		end
	end
	if s.rebirths == 0 then
		for L = 2, n do
			s.levelAt[L] = s.levelAt[L] or s.t
		end
	end
	if s.rebirths == 0 and not s.gateAt and s.power >= rebirthGate() then
		s.gateAt = s.t
	end
end

local function shop(s: any, log: { any })
	local rebirthCost = RebirthMath.cost(s.rebirths, C.Rebirth) or math.huge
	while true do
		local best, bestPrice, bestScore = nil, math.huge, math.huge
		local options = {
			{ "Shovel", GearMath.nextTier(C.Shovels, s.shovel), 1 },
			{ "Habitat", GearMath.nextTier(C.Habitats, s.habitat), 1 },
			{ "Backpack", GearMath.nextTier(C.Backpacks, s.backpack), 1 },
			{ "Boulder", GearMath.nextTier(SMASH.boulders, s.boulder), EconomySimV2.boulderBias },
		}
		for _, o in options do
			if o[2] and o[2].price * o[3] < bestScore then
				best, bestPrice, bestScore = o[1], o[2].price, o[2].price * o[3]
			end
		end
		local room = GearMath.roomPrice(s.rooms, C.Burrow)
		if room and room < bestScore then
			best, bestPrice, bestScore = "Room", room, room
		end
		if not best or bestPrice > s.coins or bestPrice > rebirthCost * 0.4 then
			break
		end
		s.coins -= bestPrice
		if best == "Shovel" then
			s.shovel += 1
		elseif best == "Habitat" then
			s.habitat += 1
		elseif best == "Backpack" then
			s.backpack += 1
		elseif best == "Boulder" then
			s.boulder += 1
		else
			s.rooms += 1
		end
		table.insert(log, { t = s.t, what = best, price = bestPrice, life = s.rebirths })
	end
	if s.coins >= rebirthCost and s.power >= rebirthGate() then
		s.coins = 0
		s.rebirths += 1
		s.power = C.Dig.startPower
		s.plot, s.pack = {}, {}
		table.insert(s.rebirthAt, s.t)
		table.insert(log, { t = s.t, what = "Rebirth", price = rebirthCost, life = s.rebirths - 1 })
	end
end

local function smash(s: any, seconds: number, log: { any })
	local left = seconds
	while left > 1e-9 do
		local chunk = math.min(5, left)
		local hits = math.floor(chunk * SMASH.hitsPerSecond + 0.5)
		local gained = 0
		for _ = 1, hits do
			s.crack += 1
			gained += SmashMath.gain(SMASH.boulders[s.boulder].perSmash * EconomySimV2.training, boost(s), s.crack % SMASH.hitsToCrack == 0, SMASH)
		end
		s.power = math.min(s.power + gained, C.Dig.maxPower)
		advance(s, chunk)
		s.smashT += chunk
		noteLevels(s)
		left -= chunk
		shop(s, log)
	end
end

local function pickZone(rng: Random, bot: Bot): any
	local x = rng:NextNumber()
	for i, share in bot.zones do
		x -= share
		if x <= 0 then
			return C.DigBar.zones[i]
		end
	end
	return C.DigBar.zones[#C.DigBar.zones]
end

local CHECKPOINTS = { 1, 2, 5, 10, 15, 20, 30, 45, 60, 90, 120, 180 }

-- One throw: returns nothing; moves the clock to when the animal lands beside the bot.
local function throw(s: any, bot: Bot, rng: Random, lastIncome: number, cycle: number)
	if PlotMath.room(#s.plot, spots(s), #s.pack, packSize(s)) < 1 then
		sellWeakest(s, bot)
	end
	-- the snack: bought and armed when cheap enough against a throw's income
	local snack = "None"
	for _, id in C.SnackOrder do
		local def = C.Snacks[id]
		if def.price > 0 and def.price <= lastIncome * cycle * bot.snackShare and def.price <= s.coins then
			snack = id
		end
	end
	s.coins -= C.Snacks[snack].price
	local open = openOf(s.power)
	local target = if s.throws == 0 then 1 else open
	local zone = pickZone(rng, bot)
	local depth = DropMath.reach(D, rows, target, open, s.power, zone.headStart, C.Dive.denMargin, LCOUNT)
	local line = DropMath.timeline(D, rows, depth)
	local skipped = rng:NextNumber() < bot.skip
	local base = GearMath.shovelLuck(C.Shovels, s.shovel) * (C.Snacks[snack].luck or 1) * (if s.luckyLeft > 0 then C.LuckyHour.multiplier else 1)
	local luck = math.clamp(base * DropMath.luckAt(D, rows, depth, LV, R), 1, R.maxLuck)
	local animal = roll(rng, rows[target], luck, s.skyStart + s.t, s.pity)
	-- v3: the luck the bot really throws with in each biome (for the chase), and its rarest animal's first catch
	local seen = s.luckLog[target] or { sum = 0, n = 0 }
	seen.sum += math.log(luck)
	seen.n += 1
	s.luckLog[target] = seen
	if animal.rarest and not s.rarestAt[target] then
		s.rarestAt[target] = s.t
	end
	local tap = bot.react + bot.bar
	local F = EconomySimV2.passes.fallSpeed
	local shows = (if skipped then D.skipAfter else line.total) / F + D.revealDelay
	advance(s, tap + shows)
	s.throws += 1
	if s.rebirths == 0 then
		s.mutated += if animal.mutated then 1 else 0
		s.boostedHits += if animal.boosted then 1 else 0
		s.lifeThrows += 1
	end
	s.firstAnimal = s.firstAnimal or s.t
	if not s.firstUncommon and animal.rank >= 2 then
		s.firstUncommon = s.t
	end
	local where = PlotMath.place(#s.plot, spots(s), #s.pack, packSize(s))
	if where == "plot" then
		table.insert(s.plot, animal)
	elseif where == "pack" then
		table.insert(s.pack, animal)
		if s.rebirths == 0 then
			s.toPack += 1
		end
	end
	advance(s, (if skipped then AFTER_SKIPPED else AFTER) - D.riseSeconds * (1 - 1 / F))
	equipBest(s, bot)
	if C.LuckyHour.freeEveryThrows > 0 and s.throws % C.LuckyHour.freeEveryThrows == 0 then
		s.luckyLeft += C.LuckyHour.seconds
	end
end

function EconomySimV2.run(bot: Bot, minutes: number, seed: number): (any, { any })
	local rng = Random.new(seed)
	local s = {
		t = 0, coins = C.Currency.Coins.start, power = C.Dig.startPower, shovel = 1, habitat = 1, backpack = 1,
		rooms = C.Burrow.startRooms, boulder = 1, rebirths = 0, plot = {}, pack = {}, throws = 0, crack = 0,
		levelAt = { [1] = 0 } :: { [number]: number }, anyLevelAt = {} :: { [number]: any }, smashT = 0, rebirthAt = {}, sessions = {},
		firstAnimal = nil :: number?, firstUncommon = nil :: number?, checkpoints = {}, gateAt = nil :: number?,
		sells = 0, equips = 0, toPack = 0, throws30 = 0,
		skyStart = C.Sky.epoch + 1200 * 30 + rng:NextInteger(0, 1199), mutated = 0, boostedHits = 0, lifeThrows = 0,
		luckyLeft = 0,
		pity = {} :: { [number]: number }, luckLog = {} :: { [number]: any }, rarestAt = {} :: { [number]: number },
	}
	local log = {}
	local horizon = minutes * 60
	advance(s, bot.firstThrowAt - bot.react)
	local lastIncome, cycle = 0, 10
	while s.t < horizon do
		local t0 = s.t
		throw(s, bot, rng, lastIncome, cycle)
		cycle = s.t - t0
		if s.t <= 1800 then
			s.throws30 += 1
		end
		lastIncome = incomeRate(s)
		shop(s, log)
		local goal = nextGate(s.power)
		if goal then
			local eta = SmashMath.seconds(s.power, goal, smashRate(s))
			local cost = RebirthMath.cost(s.rebirths, C.Rebirth) or math.huge
			local waiting = s.coins >= cost and s.power < rebirthGate()
			if eta <= (if waiting then math.huge else bot.horizon) then
				advance(s, bot.switchSeconds)
				local started = s.t
				local life = s.rebirths
				while s.power < goal and s.rebirths == life and s.t - started < 1800 do
					local left = SmashMath.seconds(s.power, goal, smashRate(s))
					smash(s, math.min(5, left + 0.25), log)
				end
				table.insert(s.sessions, { rebirths = life, seconds = s.t - started })
				advance(s, bot.switchSeconds)
			end
		end
		for _, m in CHECKPOINTS do
			if not s.checkpoints[m] and s.t >= m * 60 then
				s.checkpoints[m] = { income = incomeRate(s), levels = levelsOpen(s.power), rebirths = s.rebirths, plot = #s.plot, pack = #s.pack }
			end
		end
	end
	return s, log
end

local function percentile(list: { number }, p: number): number?
	if #list == 0 then
		return nil
	end
	local sorted = table.clone(list)
	table.sort(sorted)
	return sorted[math.clamp(math.floor(p * #sorted + 0.5), 1, #sorted)]
end

local function mmss(seconds: number?): string
	if not seconds then
		return "never"
	end
	return string.format("%d:%02d", seconds // 60, math.floor(seconds % 60))
end

local function short(n: number): string
	if n >= 1e9 then
		return string.format("%.1fB", n / 1e9)
	elseif n >= 1e6 then
		return string.format("%.1fM", n / 1e6)
	elseif n >= 1e3 then
		return string.format("%.1fk", n / 1e3)
	end
	return tostring(math.floor(n))
end

local function triple(list: { number }): string
	return string.format("%6s / %6s / %6s", mmss(percentile(list, 0.1)), mmss(percentile(list, 0.5)), mmss(percentile(list, 0.9)))
end

function EconomySimV2.summarise(bot: Bot, runs: number, minutes: number): ({ string }, { [string]: any })
	local firstAnimal, firstUncommon, gates, gaps, buys30, throws30, sells, toPack, share = {}, {}, {}, {}, {}, {}, {}, {}, {}
	local mutatedShare, boostedShare = {}, {}
	local levelOpens: { [number]: { number } } = {}
	local levelNever: { [number]: number } = {}
	for L = 2, LEVELS_TOTAL do
		levelOpens[L], levelNever[L] = {}, 0
	end
	local rebirths: { [number]: { number } } = { {}, {}, {}, {}, {} }
	local incomes: { [number]: { number } } = {}
	local levelsAt: { [number]: { number } } = {}
	local firstBuys: { [string]: { number } } = {}
	local luckBy: { [number]: any } = {} -- v3: each biome's throws over every run ({ sum of ln luck, throws, runs that caught its rarest })
	local throwsAll, secondsAll = 0, 0
	for run = 1, runs do
		local s, log = EconomySimV2.run(bot, minutes, run * 7919)
		throwsAll += s.throws
		secondsAll += s.t
		for b, seen in s.luckLog do
			local all = luckBy[b] or { sum = 0, n = 0, caught = 0 }
			all.sum += seen.sum
			all.n += seen.n
			all.caught += if s.rarestAt[b] then 1 else 0
			luckBy[b] = all
		end
		if s.firstAnimal then
			table.insert(firstAnimal, s.firstAnimal)
		end
		if s.firstUncommon then
			table.insert(firstUncommon, s.firstUncommon)
		end
		if s.gateAt then
			table.insert(gates, s.gateAt)
		end
		for L = 2, LEVELS_TOTAL do
			if s.levelAt[L] then
				table.insert(levelOpens[L], s.levelAt[L])
			else
				levelNever[L] += 1
			end
		end
		for k = 1, 5 do
			if s.rebirthAt[k] then
				table.insert(rebirths[k], s.rebirthAt[k])
			end
		end
		local last, gap, n30 = 0, 0, 0
		local seen: { [string]: boolean } = {}
		for _, e in log do
			if e.life == 0 and e.what ~= "Rebirth" and not seen[e.what] then
				seen[e.what] = true
				firstBuys[e.what] = firstBuys[e.what] or {}
				table.insert(firstBuys[e.what], e.t)
			end
			if e.t <= 1800 then
				gap = math.max(gap, e.t - last)
				last = e.t
				n30 += 1
			end
		end
		table.insert(gaps, math.max(gap, 1800 - last))
		table.insert(buys30, n30)
		table.insert(throws30, s.throws30)
		table.insert(sells, s.sells)
		table.insert(toPack, s.toPack)
		table.insert(mutatedShare, s.mutated / math.max(s.lifeThrows, 1))
		table.insert(boostedShare, s.boostedHits / math.max(s.lifeThrows, 1))
		local firstLife = s.rebirthAt[1] or s.t
		local smashed = 0
		for _, session in s.sessions do
			if session.rebirths == 0 then
				smashed += session.seconds
			end
		end
		table.insert(share, smashed / math.max(firstLife, 1))
		for m, cp in s.checkpoints do
			incomes[m] = incomes[m] or {}
			table.insert(incomes[m], cp.income)
			levelsAt[m] = levelsAt[m] or {}
			table.insert(levelsAt[m], cp.levels)
		end
		if run % 10 == 0 then
			task.wait()
		end
	end
	local lines = { `== {bot.name}: {runs} runs x {minutes} min   (p10 / p50 / p90, m:ss from spawn; "never" = runs that did not get there)` }
	local function add(label: string, list: { number }, never: number?)
		table.insert(lines, string.format("%-40s %s%s", label, triple(list), if never and never > 0 then `   never in {never}/{runs}` else ""))
	end
	add("first animal", firstAnimal)
	add("first Uncommon+", firstUncommon)
	for L = 2, LEVELS_TOTAL do
		local b = (L - 1) // LCOUNT + 1
		local level = (L - 1) % LCOUNT + 1
		if level == 1 or L <= 6 then
			add(`{rows[b].name} {LevelMath.roman(level)} opens (level {L}/{LEVELS_TOTAL})`, levelOpens[L], levelNever[L])
		end
	end
	local needs = C.Rebirth.needsBiome or 0
	if needs > 0 then
		add(`{rows[needs].name} {LevelMath.roman(C.Rebirth.needsLevel or 1)} (rebirth gate)`, gates, runs - #gates)
	end
	for k = 1, 5 do
		add(`rebirth {k}`, rebirths[k], runs - #rebirths[k])
	end
	local buyParts = {}
	for _, what in { "Shovel", "Habitat", "Backpack", "Room", "Boulder" } do
		if firstBuys[what] then
			table.insert(buyParts, `{what} {mmss(percentile(firstBuys[what], 0.5))}`)
		end
	end
	table.insert(lines, `first buy of each (first life, p50): {table.concat(buyParts, "  ")}`)
	table.insert(lines, string.format("longest wait between buys, 0-30 min p50/p90: %s / %s   buys in 30 min p50: %d", mmss(percentile(gaps, 0.5)), mmss(percentile(gaps, 0.9)), percentile(buys30, 0.5) or 0))
	table.insert(lines, string.format("throws in 30 min p50: %d   animals to the backpack (first life) p50: %d   SELL WEAKEST (first life) p50/p90: %d / %d", percentile(throws30, 0.5) or 0, percentile(toPack, 0.5) or 0, percentile(sells, 0.5) or 0, percentile(sells, 0.9) or 0))
	local meanShare = 0
	for _, x in share do
		meanShare += x
	end
	table.insert(lines, string.format("smashing share of the first life: %d%%", math.floor(meanShare / math.max(#share, 1) * 100 + 0.5)))
	local function mean(list: { number }): number
		local total = 0
		for _, x in list do
			total += x
		end
		return total / math.max(#list, 1)
	end
	table.insert(lines, string.format("first life: throws with a mutation %.1f%%; with the running sky event's own mutation %.1f%%", mean(mutatedShare) * 100, mean(boostedShare) * 100))
	for _, m in CHECKPOINTS do
		if incomes[m] then
			table.insert(lines, string.format("at %3d min: income/s %7s / %7s / %7s   levels open p50 %d of %d", m, short(percentile(incomes[m], 0.1) or 0), short(percentile(incomes[m], 0.5) or 0), short(percentile(incomes[m], 0.9) or 0), percentile(levelsAt[m], 0.5) or 0, LEVELS_TOTAL))
		end
	end
	return lines, {
		firstAnimal = percentile(firstAnimal, 0.5),
		rebirth1 = percentile(rebirths[1], 0.5),
		gap = percentile(gaps, 0.5),
		gate = percentile(gates, 0.5),
		luckBy = luckBy,
		throwsPerHour = throwsAll / math.max(secondsAll, 1) * 3600,
		runs = runs,
	}
end

-- v3: the chase. For each biome's rarest animal: its base 1 in N, the luck the bot threw with there (the geometric mean
-- of its throws; "est." where no run got there: the top shovel at the middle of the biome), the "for you" 1 in N at
-- that luck and the hours to a 50% chance of one (ln 2 x N throws), at chaseThrowsPerHour and at the bot's own rate.
function EconomySimV2.chase(name: string, m: any): { string }
	local lines = { `== the chase, {name} ({EconomySimV2.tables} tables): each biome's rarest animal; hours to a 50% chance at {EconomySimV2.chaseThrowsPerHour} throws/h, and at the bot's own {math.floor(m.throwsPerHour + 0.5)} throws/h` }
	for b, row in rows do
		local top = rarestOf(b)
		local seen = m.luckBy[b]
		local luck, how
		if seen and seen.n > 0 then
			luck, how = math.exp(seen.sum / seen.n), `{seen.n // m.runs} throws/run, caught in {seen.caught}/{m.runs}`
		else
			luck = C.Shovels[#C.Shovels].luck * RollMath.depthLuck(R.perLevel, 2, 0.5) -- x1 at every biome's top (2026-12-07)
			how = "est."
		end
		local forYou = 1 / RollMath.chance(top.oneIn, RollMath.luckOf(top, luck))
		local throws = math.log(2) * forYou
		table.insert(lines, string.format("%-16s %-18s base 1 in %-7s luck x%-7s for you 1 in %-7s %7.1f h   (own rate %6.1f h)   %s",
			row.name, top.id, RollMath.format(top.oneIn), RollMath.format(luck), RollMath.format(forYou),
			throws / EconomySimV2.chaseThrowsPerHour, throws / math.max(m.throwsPerHour, 1), how))
	end
	return lines
end

function EconomySimV2.report(options: { runs: number?, minutes: number?, bots: { string }? }?): string
	local o = options or {}
	local out = {}
	local medians: { [string]: any } = {}
	for _, name in o.bots or { "slow", "typical", "grinder" } do
		local lines, m = EconomySimV2.summarise(EconomySimV2.Bots[name], o.runs or 100, o.minutes or 180)
		medians[name] = m
		for _, line in lines do
			table.insert(out, line)
		end
	end
	-- D1's targets (Max, 2026-12-02): first animal under 0:20, a buy at least every 3:00 in the first 30 minutes, the
	-- first rebirth about 60 minutes for a typical player (here: 50 to 70).
	local function check(label: string, ok: boolean?)
		if ok ~= nil then
			table.insert(out, `{if ok then "PASS" else "FAIL"}  {label}`)
		end
	end
	local typical = medians.typical
	if typical then
		check("typical first animal < 0:20", typical.firstAnimal ~= nil and typical.firstAnimal < 20)
		check("typical longest wait between buys (0-30 min) <= 3:00", typical.gap ~= nil and typical.gap <= 180)
		check("typical first rebirth 50-70 min (about 60)", typical.rebirth1 ~= nil and typical.rebirth1 >= 50 * 60 and typical.rebirth1 <= 70 * 60)
	end
	if RF then
		-- D3's dial (the proposal's placeholders): about 7 hours at biome 1 rising to about 230 at biome 10, typical
		for _, name in { "typical", "grinder" } do
			if medians[name] then
				for _, line in EconomySimV2.chase(name, medians[name]) do
					table.insert(out, line)
				end
			end
		end
	end
	return table.concat(out, "\n")
end

return EconomySimV2
