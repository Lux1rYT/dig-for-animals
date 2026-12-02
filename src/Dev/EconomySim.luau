--!strict
-- Dig for Animals: EconomySim (Studio-only dev tool, not in the published place)
-- Install: ServerStorage/Dev/EconomySim (ModuleScript), from test.project.json
--
-- Plays the economy with bots, using the real GameConfig and the same pure
-- maths the server uses (DigMath, DenTables, IncomeMath, GearMath,
-- RebirthMath, SmashMath, ShaftService placement), so a price change is tested
-- against the brief's targets instead of guessed (vault: Progression and
-- Pacing Design, "anchor each curve to a target and solve"; Balancing with
-- Spreadsheets and Data, "percentiles from simulation").
-- The model (decision Q18 and the auto-smash change, 2026-11-26):
--   * Dig Power opens layers (Layers.powerRequired). A dive rides down to the
--     top of the deepest open layer (the first dive starts at the top), digs at
--     the layer's fixed swings, and ends at a full cage, the lantern, or that
--     layer's floor. The burrow earns during the dive with the animals it had.
--   * Luck = shovel luck x the dive's snack luck, capped (Luck.cap), applied by
--     DenTables.finals exactly as the server's rolls.
--   * Auto-smash at Smash.hitsPerSecond with the crack bonus; boulders are
--     bought with coins (cheapest first, boulders weighted by boulderBias) and
--     kept through a rebirth. Bots walk to the boulder when the next layer is
--     at most `horizon` seconds of smashing away, or when a rebirth is paid for
--     but waits on Rebirth.needsBiome; otherwise they dive again.
-- Run in PLAY mode on the server (Edit mode keeps old module copies):
--   print(require(game.ServerStorage.Dev.EconomySim).report({ runs = 100, minutes = 180 }))
-- What a bot is NOT: a real child on a phone. It never gets lost, never
-- reads, never idles. Treat its times as a lower bound on real play.
-- S1 (2026-12-02): the layers are the world's biomes (WorldInfo.rows: run it in a place with the world, in Play mode),
-- and the rebirth waits on Rebirth.needsBiome. Its 2026-11-26 results are stale (seven layers, the Magma Core gate):
-- re-run it before tuning.
-- Levels (2026-12-02): a dive digs to the floor of the deepest open level, dens roll at the level's luck step, every
-- level's gate is a training goal, and the rebirth waits on Rebirth.needsBiome's level Rebirth.needsLevel.
-- Status: run in Studio (2026-11-26, Play mode on the server, 100 runs x 180 min per bot); the S1 change: reviewed, not run.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Game = ReplicatedStorage:WaitForChild("Game")
local GameConfig = require(Game:WaitForChild("GameConfig")) :: any
local Odds = require(ReplicatedStorage:WaitForChild("LihFolk"):WaitForChild("Odds"))
local DigMath = require(Game.Pure.DigMath)
local DenTables = require(Game.Pure.DenTables)
local IncomeMath = require(Game.Pure.IncomeMath)
local GearMath = require(Game.Pure.GearMath)
local RebirthMath = require(Game.Pure.RebirthMath)
local SmashMath = require(Game.Pure.SmashMath)
local LevelMath = require(Game.Pure.LevelMath)
local ShaftService = require(ServerScriptService:WaitForChild("Game"):WaitForChild("Services"):WaitForChild("ShaftService"))

local EconomySim = {}

export type Bot = {
	name: string,
	reaction: number, -- seconds from stopping at a den to starting the coax
	miss: { [string]: number }, -- chance to miss a ring, by coax class
	overhead: number, -- seconds per dive outside the lantern (walk, winch, cooldown, reading)
	snackShare: number, -- spends up to this share of one cycle's income on a snack
	firstDiveAt: number, -- seconds from spawn to the first dive
	horizon: number, -- walks to the boulder when the next layer is at most this many seconds of smashing away
	switchSeconds: number, -- walking from the dig site to the boulder and holding to start
}

EconomySim.Bots = {
	typical = { name = "typical", reaction = 0.8, miss = { Easy = 0.15, Tricky = 0.3, Wild = 0.45 }, overhead = 7, snackShare = 0.2, firstDiveAt = 12, horizon = 180, switchSeconds = 4 },
	slow = { name = "slow", reaction = 1.5, miss = { Easy = 0.3, Tricky = 0.5, Wild = 0.65 }, overhead = 12, snackShare = 0.1, firstDiveAt = 20, horizon = 150, switchSeconds = 6 },
	grinder = { name = "grinder", reaction = 0.5, miss = { Easy = 0.05, Tricky = 0.15, Wild = 0.3 }, overhead = 5, snackShare = 0.3, firstDiveAt = 8, horizon = 300, switchSeconds = 3 },
	-- An attended player who accepts long training sessions (it never meets the 10-minute presence pause).
	trainer = { name = "trainer", reaction = 0.8, miss = { Easy = 0.15, Tricky = 0.3, Wild = 0.45 }, overhead = 7, snackShare = 0.2, firstDiveAt = 12, horizon = 600, switchSeconds = 4 },
} :: { [string]: Bot }

-- Boulders are picked against other purchases at price x this (the station shows the button).
EconomySim.boulderBias = 0.5

local C = GameConfig
local layers = require(ReplicatedStorage:WaitForChild("Game"):WaitForChild("WorldInfo")).rows()
local deepest = DigMath.deepestPlayable(layers)
local SMASH = C.Smash
local tables = DenTables.build(layers, C.Rarities, C.RarityOrder, C.Animals)
local mutationTiers = DenTables.traits("Mutations", C.Mutations)
local sizeTiers = DenTables.traits("Sizes", C.Sizes)
local mutationsById = IncomeMath.byId(C.Mutations)
local sizesById = IncomeMath.byId(C.Sizes)
local rarityRank: { [string]: number } = {}
for i, r in C.RarityOrder do
	rarityRank[r] = i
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

local function openOf(power: number): number
	return math.min(DigMath.openLayer(power, layers), deepest)
end

-- Levels (Max, 2026-12-02): every biome in GameConfig.Levels.count levels, each with its own Dig Power gate.
local LEVELS = C.Levels
local LCOUNT = if LEVELS then LEVELS.count else 1

-- The Dig Power the rebirth waits on: Rebirth.needsBiome's level Rebirth.needsLevel.
local function rebirthGate(): number
	local needs = C.Rebirth.needsBiome or 0
	if needs <= 0 then
		return 0
	end
	return LevelMath.gate(layers[needs], C.Rebirth.needsLevel or 1)
end

-- The next level's gate above `power` (nil when every playable level is open).
local function nextGate(power: number): number?
	local b, _, need = LevelMath.next(layers, power)
	return if b and b <= deepest then need else nil
end

local function coaxClass(rarity: string): any
	return C.Coax.classes[C.Coax.classByRarity[rarity]]
end

local function rollAnimal(rng: Random, layerId: string, luck: number, species: string?): any
	local id, rarity
	local traits = { M = "None", S = "Normal" }
	if species then
		id, rarity = species, C.Animals[species].rarity -- a scripted onboarding grant
	else
		local pick = Odds.Pick(finalsFor(layerId, tables[layerId], luck), rng)
		id, rarity = pick.id, pick.tier
		traits = { M = Odds.Pick(finalsFor("M", mutationTiers, luck), rng).id, S = Odds.Pick(finalsFor("S", sizeTiers, luck), rng).id }
	end
	local income = IncomeMath.income(C.Animals[id], traits, mutationsById, sizesById, C.Economy.traitIncomeCap)
	return { id = id, rarity = rarity, layer = C.Animals[id].layer, income = income }
end

-- One dive. Returns the animals caught, the seconds it took (lantern time, not the ride) and when each was caught.
local function dive(s: any, bot: Bot, rng: Random, luck: number): ({ any }, number, { number })
	local seconds = C.Lanterns[s.lantern].seconds
	local capacity = C.Cages[s.cage].capacity
	local target = if s.dives == 0 then 1 else openOf(s.power)
	local layer = layers[target]
	local perSecond = C.Dig.swingsPerSecond * DigMath.swingMetres(layer)
	local placed = if s.dives == 0 then ShaftService.scripted(C.Onboarding.firstDive, layer, C.Dive, rng) else ShaftService.place(layer, C.Dive, rng)
	-- the dig stops at the floor of the deepest open level
	local floor = if target == openOf(s.power) then LevelMath.floor(layer, s.power, LCOUNT) else layer.to
	local t, depth, caught, times = 0, layer.from, {}, {}
	for _, den in placed do
		if den.depth >= floor then
			break
		end
		local dt = (den.depth - depth) / perSecond
		if t + dt > seconds then
			return caught, seconds, times
		end
		t += dt
		depth = den.depth
		local levelLuck = if LEVELS then LevelMath.luck(LEVELS, LevelMath.at(layer, den.depth, LCOUNT)) else 1
		local animal = rollAnimal(rng, layer.id, math.min(luck * levelLuck, C.Luck.cap), den.species)
		local class = coaxClass(animal.rarity)
		t += bot.reaction + class.durationMs / 1000
		if not den.easy then
			while rng:NextNumber() < bot.miss[C.Coax.classByRarity[animal.rarity]] and t <= seconds do
				t += C.Coax.retryMs / 1000 + bot.reaction + class.durationMs / 1000
			end
		end
		if t > seconds then
			return caught, seconds, times
		end
		table.insert(caught, animal)
		table.insert(times, t)
		if #caught >= capacity and C.Dive.endWhenCageFull then
			return caught, t, times
		end
	end
	-- No den left: dig on to the floor, where the dive ends ("Limit", or "Floor" at the bottom).
	return caught, math.min(seconds, t + (floor - depth) / perSecond), times
end

local function incomeRate(s: any): number
	local total = 0
	for _, a in s.burrow do
		total += a.income
	end
	return total * RebirthMath.multiplier(s.rebirths, C.Rebirth)
end

local function advance(s: any, seconds: number)
	s.coins += incomeRate(s) * seconds
	s.t += seconds
end

local function boost(s: any): number
	return if C.Rebirth.boostsSmash then RebirthMath.multiplier(s.rebirths, C.Rebirth) else 1
end

local function rate(s: any): number
	return SmashMath.perSecond(SMASH.boulders[s.boulder].perSmash, boost(s), SMASH)
end

local function shop(s: any, log: { any })
	local rebirthCost = RebirthMath.cost(s.rebirths, C.Rebirth) or math.huge
	while true do
		local best, bestPrice, bestScore = nil, math.huge, math.huge
		local options = {
			{ "Shovel", GearMath.nextTier(C.Shovels, s.shovel), 1 },
			{ "Lantern", GearMath.nextTier(C.Lanterns, s.lantern), 1 },
			{ "Cage", GearMath.nextTier(C.Cages, s.cage), 1 },
			{ "Boulder", GearMath.nextTier(SMASH.boulders, s.boulder), EconomySim.boulderBias },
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
		-- Upgrades far cheaper than the next rebirth are bought first: gear and rooms survive it.
		if not best or bestPrice > s.coins or bestPrice > rebirthCost * 0.4 then
			break
		end
		s.coins -= bestPrice
		if best == "Shovel" then
			s.shovel += 1
		elseif best == "Lantern" then
			s.lantern += 1
		elseif best == "Cage" then
			s.cage += 1
		elseif best == "Boulder" then
			s.boulder += 1
			table.insert(s.boulderAt, { t = s.t, tier = s.boulder, rebirths = s.rebirths })
		else
			s.rooms += 1
		end
		table.insert(log, { t = s.t, what = best, price = bestPrice })
	end
	if s.coins >= rebirthCost and s.power >= rebirthGate() then
		s.coins = 0
		s.rebirths += 1
		s.power = C.Dig.startPower
		s.burrow = {}
		table.insert(s.rebirthAt, s.t)
		table.insert(s.reopen, {})
		table.insert(log, { t = s.t, what = "Rebirth", price = rebirthCost })
	end
end

-- Auto-smash for `seconds`, in 5 s chunks with shopping between them (a boulder bought mid-session counts at once).
local function smash(s: any, seconds: number, log: { any })
	local left = seconds
	while left > 1e-9 do
		local chunk = math.min(5, left)
		local hits = math.floor(chunk * SMASH.hitsPerSecond + 0.5)
		local gained = 0
		for _ = 1, hits do
			s.crack += 1
			gained += SmashMath.gain(SMASH.boulders[s.boulder].perSmash, boost(s), s.crack % SMASH.hitsToCrack == 0, SMASH)
		end
		local before = openOf(s.power)
		s.power = math.min(s.power + gained, C.Dig.maxPower)
		if s.rebirths == 0 and not s.gateAt and s.power >= rebirthGate() then
			s.gateAt = s.t + chunk
		end
		local after = openOf(s.power)
		advance(s, chunk)
		s.smashT += chunk
		for L = before + 1, after do
			if s.rebirths == 0 then
				s.openAt[L] = s.openAt[L] or s.t
			else
				local reopen = s.reopen[#s.reopen]
				reopen[L] = reopen[L] or (s.t - s.rebirthAt[#s.rebirthAt])
			end
		end
		left -= chunk
		shop(s, log)
	end
end

local CHECKPOINTS = { 1, 2, 5, 10, 15, 20, 30, 45, 60, 90, 120, 180 }

-- One bot, one run. Returns its state and purchase log.
function EconomySim.run(bot: Bot, minutes: number, seed: number): (any, { any })
	local rng = Random.new(seed)
	local s = {
		t = 0, coins = C.Currency.Coins.start, power = C.Dig.startPower, shovel = 1, lantern = 1, cage = 1,
		rooms = C.Burrow.startRooms, boulder = 1, rebirths = 0, burrow = {}, dives = 0, crack = 0,
		openAt = { [1] = 0 } :: { [number]: number }, smashT = 0, boulderAt = {}, rebirthAt = {}, reopen = {}, sessions = {},
		firstAnimal = nil :: number?, firstUncommon = nil :: number?, threeAt = nil :: number?, banked = 0, checkpoints = {},
		gateAt = nil :: number?, -- first life: when Dig Power reached the rebirth's level gate
	}
	local log = {}
	local horizon = minutes * 60
	advance(s, bot.firstDiveAt)
	local lastIncome = 0
	while s.t < horizon do
		-- The best snack the bot is willing to spend on.
		local plan = C.Lanterns[s.lantern].seconds + bot.overhead
		local snack = "None"
		for _, id in C.SnackOrder do
			local def = C.Snacks[id]
			if def.price > 0 and def.price <= lastIncome * plan * bot.snackShare and def.price <= s.coins then
				snack = id
			end
		end
		s.coins -= C.Snacks[snack].price
		local luck = math.clamp(GearMath.shovelLuck(C.Shovels, s.shovel) * (C.Snacks[snack].luck or 1), 1, C.Luck.cap)
		local ride = if s.dives > 0 and openOf(s.power) > 1 then C.Dive.rideSeconds else 0
		local started = s.t
		local caught, seconds, times = dive(s, bot, rng, luck)
		s.dives += 1
		advance(s, ride + seconds) -- the burrow earns during the dive; the haul is banked at its end
		for i, a in caught do
			local at = started + ride + times[i]
			s.firstAnimal = s.firstAnimal or at
			if not s.firstUncommon and rarityRank[a.rarity] >= 2 then
				s.firstUncommon = at
			end
		end
		s.banked += #caught
		if not s.threeAt and s.banked >= 3 then
			s.threeAt = s.t
		end
		for _, a in caught do
			table.insert(s.burrow, a)
		end
		table.sort(s.burrow, function(a, b)
			return a.income > b.income
		end)
		local capacity = s.rooms * C.Burrow.animalsPerRoom
		while #s.burrow > capacity do
			local a = table.remove(s.burrow) :: any
			s.coins += IncomeMath.releaseCoins(a.income, C.Economy.releaseCoinsPerIncome)
		end
		lastIncome = incomeRate(s)
		advance(s, bot.overhead)
		shop(s, log)
		-- Training: go to the boulder when the next layer is close, or when a paid-for rebirth waits on it.
		local goal = nextGate(s.power) -- the next level (Max's levels: each one is a training goal)
		if goal then
			local eta = SmashMath.seconds(s.power, goal, rate(s))
			local cost = RebirthMath.cost(s.rebirths, C.Rebirth) or math.huge
			local waiting = s.coins >= cost and s.power < rebirthGate()
			if eta <= (if waiting then math.huge else bot.horizon) then
				advance(s, bot.switchSeconds)
				local t0 = s.t
				local life = s.rebirths -- a rebirth mid-session ends it and counts it toward the life it started in
				while s.power < goal and s.rebirths == life and s.t - t0 < 1800 do
					local left = SmashMath.seconds(s.power, goal, rate(s))
					smash(s, math.min(5, left + 0.25), log)
				end
				table.insert(s.sessions, { rebirths = life, seconds = s.t - t0 })
			end
		end
		for _, m in CHECKPOINTS do
			if not s.checkpoints[m] and s.t >= m * 60 then
				s.checkpoints[m] = { income = incomeRate(s), power = s.power, open = openOf(s.power), boulder = s.boulder, shovel = s.shovel, coins = s.coins, rebirths = s.rebirths }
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

-- Many runs of one bot. Returns readable lines and the medians the PASS checks use.
function EconomySim.summarise(bot: Bot, runs: number, minutes: number): ({ string }, { [string]: any })
	local opens: { [number]: { number } } = {}
	local neverOpen: { [number]: number } = {}
	for L = 2, deepest do
		opens[L], neverOpen[L] = {}, 0
	end
	local rebirths: { [number]: { number } } = { {}, {}, {}, {}, {} }
	local gates: { number } = {}
	local firstAnimal, firstUncommon, three, share, longest, gaps, reopenMagma = {}, {}, {}, {}, {}, {}, {}
	local tiers: { [number]: { number } } = {}
	local incomes: { [number]: { number } } = {}
	for run = 1, runs do
		local s, log = EconomySim.run(bot, minutes, run * 7919)
		for L = 2, deepest do
			if s.openAt[L] then
				table.insert(opens[L], s.openAt[L])
			else
				neverOpen[L] += 1
			end
		end
		if s.gateAt then
			table.insert(gates, s.gateAt)
		end
		for k = 1, 5 do
			if s.rebirthAt[k] then
				table.insert(rebirths[k], s.rebirthAt[k])
			end
		end
		if s.firstAnimal then
			table.insert(firstAnimal, s.firstAnimal)
		end
		if s.firstUncommon then
			table.insert(firstUncommon, s.firstUncommon)
		end
		if s.threeAt then
			table.insert(three, s.threeAt)
		end
		local firstLife = s.rebirthAt[1] or s.t
		local smashed, worst = 0, 0
		for _, session in s.sessions do
			if session.rebirths == 0 then
				smashed += session.seconds
				worst = math.max(worst, session.seconds)
			end
		end
		table.insert(share, smashed / math.max(firstLife, 1))
		table.insert(longest, worst)
		local last, gap = 0, 0
		for _, e in log do
			if e.t <= 1800 then
				gap = math.max(gap, e.t - last)
				last = e.t
			end
		end
		table.insert(gaps, math.max(gap, 1800 - last))
		if s.reopen[1] and s.reopen[1][deepest] then
			table.insert(reopenMagma, s.reopen[1][deepest])
		end
		for _, b in s.boulderAt do
			if b.rebirths == 0 then
				tiers[b.tier] = tiers[b.tier] or {}
				table.insert(tiers[b.tier], b.t)
			end
		end
		for m, cp in s.checkpoints do
			incomes[m] = incomes[m] or {}
			table.insert(incomes[m], cp.income)
		end
		if run % 10 == 0 then
			task.wait()
		end
	end
	local lines = { `== {bot.name}: {runs} runs x {minutes} min   (p10 / p50 / p90, m:ss from spawn; "never" = runs that did not get there)` }
	local function add(label: string, list: { number }, never: number?)
		table.insert(lines, string.format("%-38s %s%s", label, triple(list), if never and never > 0 then `   never in {never}/{runs}` else ""))
	end
	add("first animal", firstAnimal)
	add("3 animals banked", three)
	add("first Uncommon+", firstUncommon)
	for L = 2, deepest do
		add(`{layers[L].name} opens`, opens[L], neverOpen[L])
	end
	local needs = C.Rebirth.needsBiome or 0
	if needs > 0 then
		add(`{layers[needs].name} {LevelMath.roman(C.Rebirth.needsLevel or 1)} (rebirth gate)`, gates, runs - #gates)
	end
	for k = 1, 5 do
		add(`rebirth {k}`, rebirths[k], runs - #rebirths[k])
	end
	local spacing = {}
	for k = 2, 5 do
		local a, b = percentile(rebirths[k - 1], 0.5), percentile(rebirths[k], 0.5)
		if a and b then
			table.insert(spacing, string.format("%.1f", (b - a) / 60))
		end
	end
	table.insert(lines, `rebirth spacing (min between medians): {table.concat(spacing, ", ")}`)
	add(`{layers[deepest].name} open again after rebirth 1`, reopenMagma)
	local tierParts = {}
	for k = 2, #SMASH.boulders do
		if tiers[k] then
			table.insert(tierParts, `{k}:{mmss(percentile(tiers[k], 0.5))}`)
		end
	end
	table.insert(lines, `boulder bought (first life, p50): {table.concat(tierParts, "  ")}`)
	local meanShare = 0
	for _, x in share do
		meanShare += x
	end
	meanShare /= math.max(#share, 1)
	table.insert(lines, string.format("smashing share of the first life: %d%%   longest training session p50/p90: %s / %s", math.floor(meanShare * 100 + 0.5), mmss(percentile(longest, 0.5)), mmss(percentile(longest, 0.9))))
	table.insert(lines, string.format("longest wait between buys, 0-30 min p50/p90: %s / %s", mmss(percentile(gaps, 0.5)), mmss(percentile(gaps, 0.9))))
	for _, m in CHECKPOINTS do
		local list = incomes[m]
		if list then
			table.insert(lines, string.format("income/s at %3d min %15s / %6s / %6s", m, short(percentile(list, 0.1) or 0), short(percentile(list, 0.5) or 0), short(percentile(list, 0.9) or 0)))
		end
	end
	local medians = {
		clay = percentile(opens[2], 0.5),
		firstAnimal = percentile(firstAnimal, 0.5),
		firstUncommon = percentile(firstUncommon, 0.5),
		rebirth1 = percentile(rebirths[1], 0.5),
		longest = percentile(longest, 0.5),
		gap = percentile(gaps, 0.5),
		spacing = spacing,
	}
	return lines, medians
end

function EconomySim.report(options: { runs: number?, minutes: number?, bots: { string }? }?): string
	local o = options or {}
	local out = {}
	local medians: { [string]: any } = {}
	for _, name in o.bots or { "slow", "typical", "grinder", "trainer" } do
		local lines, m = EconomySim.summarise(EconomySim.Bots[name], o.runs or 100, o.minutes or 180)
		medians[name] = m
		for _, line in lines do
			table.insert(out, line)
		end
	end
	-- Against the brief (Brief: first animal < 20 s, first Uncommon < 2 min, Clay < 5 min, first rebirth about 45-60 min).
	local function check(label: string, ok: boolean?)
		if ok ~= nil then
			table.insert(out, `{if ok then "PASS" else "FAIL"}  {label}`)
		end
	end
	local typical, slow = medians.typical, medians.slow
	if typical then
		check("typical first animal <= 0:20", typical.firstAnimal and typical.firstAnimal <= 20)
		check("typical first Uncommon <= 2:00", typical.firstUncommon and typical.firstUncommon <= 120)
		check("typical first rebirth 45-60 min", typical.rebirth1 ~= nil and typical.rebirth1 >= 45 * 60 and typical.rebirth1 <= 60 * 60)
		check("typical longest training session <= 3:00", typical.longest ~= nil and typical.longest <= 180)
		check("typical longest wait between buys (0-30 min) <= 3:00", typical.gap ~= nil and typical.gap <= 180)
		local rising = true
		for i = 2, #typical.spacing do
			local now, before = (tonumber(typical.spacing[i]) :: number), (tonumber(typical.spacing[i - 1]) :: number)
			if now < before - 0.5 then
				rising = false
			end
		end
		check("typical rebirth spacing never shrinks (0.5 min slack)", rising)
	end
	if slow then
		check("slow first rebirth <= 60 min", slow.rebirth1 ~= nil and slow.rebirth1 <= 60 * 60)
	end
	for name, m in medians do
		check(`{name}: Clay Burrows opens <= 5:00`, m.clay ~= nil and m.clay <= 300)
	end
	return table.concat(out, "\n")
end

return EconomySim
