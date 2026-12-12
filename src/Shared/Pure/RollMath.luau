--!strict
-- Dig for Animals: RollMath (pure)
-- Install: ReplicatedStorage/Game/Pure/RollMath (ModuleScript)
--
-- D3, the genre's odds and luck (Max approved all six picks, 2026-12-05 relay: "Yes, all six"). GameConfig.Roll.
-- The roll is rarest-first: a biome's table is walked from its rarest animal to its commonest; each one is caught with
-- chance min(1, luck / N) (its base "1 in N"); the first success wins; the biome's fallback (its commonest) takes what
-- is left. The odds shown come from finals(), the same walk written as a product, so the odds shown are the odds rolled.
-- The commons rule (Max, 2026-12-08: option C of the sim v3 report): a row marked `lucky = false` (Common, Uncommon and
-- Rare; GameConfig.Roll.luckyFrom = "Epic") is caught at its base 1 in N whatever the luck, so no gear makes it certain.
--   order(rows)                       the walk (rarest first) and the fallback row
--   chance(oneIn, luck, mult?)        one row's chance on the walk: min(1, luck x mult / oneIn)
--   luckOf(row, luck)                 the luck a row gets: x1 for a row marked lucky = false, else luck
--   finals(rows, luck, pity?)         every row's real chance (sums to 1), commonest first: { id, tier, rank, p, oneIn }
--                                     (oneIn = the base N); pity = { [id] = multiplier } on a row's chance
--   steps(c, step)                    the draw's steps for a chance c: whole 1-in-`step` steps while c is below 1/step,
--                                     then the rest; their product is c (so no step needs more than a double's bits)
--   draw(c, rng, step)                one yes/no draw with chance c, in those steps
--   pick(rows, luck, rng, step, pity?) the walk itself: (row, its chance in finals)
--   depthLuck(perLevel, level, through)  x perLevel a level inside one biome (level 1 .. Levels.count): x1 at the top
--                                     of every biome (Max, 2026-12-07: real odds), blended inside a level by `through`
--                                     (0..1), so a deeper landing still helps a little; x perLevel ^ 3 at a biome's bottom
--   pity(P, misses, expected)         the soft pity's multiplier on a biome's rarest animal (1 until misses pass
--                                     P.startAt x expected, then + P.step every P.stepEvery x expected, at most P.max)
--   format(n)                         1,234 / 12.3K / 4.5M / 2B / 7.1T / 3Qa / 1Qi (the one formatter for odds and luck)
--   oneIn(p)                          "1 in 12.3K" ("never" for 0)
--   tag(oneIn, tags)                  the catch's tag by the animal's 1 in N (nil below the first threshold)
--   stretch(luck, top, oldTop)        a ladder value moved so oldTop becomes top and x1 stays x1 (two decimals)
--   validate(R, tables)               errors on a bad GameConfig.Roll or table
-- Status: specs in tests/RollMath.spec.luau.

local RollMath = {}

export type Row = { id: string, oneIn: number, tier: string?, fallback: boolean?, lucky: boolean? }
export type Final = { id: string, tier: string, rank: number, p: number, oneIn: number }

-- The walk (rarest first; ties keep their listed order) and the fallback.
function RollMath.order(rows: { Row }): ({ Row }, Row)
	local walk: { Row } = {}
	local fallback: Row? = nil
	for _, row in rows do
		if row.fallback then
			fallback = row
		else
			table.insert(walk, row)
		end
	end
	assert(fallback, "RollMath: a table needs one fallback row")
	local index: { [Row]: number } = {}
	for i, row in walk do
		index[row] = i
	end
	table.sort(walk, function(a: Row, b: Row): boolean
		if a.oneIn ~= b.oneIn then
			return a.oneIn > b.oneIn
		end
		return index[a] < index[b]
	end)
	return walk, fallback :: Row
end

function RollMath.chance(oneIn: number, luck: number, mult: number?): number
	if oneIn <= 0 then
		return 1
	end
	return math.min(1, math.max(luck, 0) * (mult or 1) / oneIn)
end

-- Luck leaves a row marked lucky = false alone (the commons rule); a row without the mark takes the luck.
function RollMath.luckOf(row: Row, luck: number): number
	return if row.lucky == false then 1 else luck
end

function RollMath.finals(rows: { Row }, luck: number, pity: { [string]: number }?): { Final }
	local walk, fallback = RollMath.order(rows)
	local survive = 1
	local walked: { Final } = {}
	for _, row in walk do
		local c = RollMath.chance(row.oneIn, RollMath.luckOf(row, luck), pity and pity[row.id])
		table.insert(walked, { id = row.id, tier = row.tier or "", rank = 0, p = survive * c, oneIn = row.oneIn })
		survive *= 1 - c
	end
	-- commonest first, like the tier tables: the fallback, then the walk from its commonest
	local out: { Final } = { { id = fallback.id, tier = fallback.tier or "", rank = 1, p = survive, oneIn = fallback.oneIn } }
	for i = #walked, 1, -1 do
		local f = walked[i]
		f.rank = #out + 1
		table.insert(out, f)
	end
	return out
end

function RollMath.steps(c: number, step: number): { number }
	local out: { number } = {}
	if c <= 0 then
		return { 0 }
	end
	c = math.min(c, 1)
	while c < 1 / step do
		table.insert(out, 1 / step)
		c *= step
	end
	table.insert(out, c)
	return out
end

-- rng: a Random (or anything with NextInteger(min, max) and NextNumber()).
function RollMath.draw(c: number, rng: any, step: number): boolean
	if c >= 1 then
		return true
	elseif not (c > 0) then
		return false
	end
	while c < 1 / step do
		if rng:NextInteger(1, step) ~= 1 then
			return false
		end
		c *= step
	end
	return rng:NextNumber() < c
end

function RollMath.pick(rows: { Row }, luck: number, rng: any, step: number, pity: { [string]: number }?): (Row, number)
	local walk, fallback = RollMath.order(rows)
	local survive = 1
	for _, row in walk do
		local c = RollMath.chance(row.oneIn, RollMath.luckOf(row, luck), pity and pity[row.id])
		if RollMath.draw(c, rng, step) then
			return row, survive * c
		end
		survive *= 1 - c
	end
	return fallback, survive
end

function RollMath.depthLuck(perLevel: number, level: number, through: number): number
	return perLevel ^ (math.max(level, 1) - 1 + math.clamp(through, 0, 1))
end

function RollMath.pity(P: any, misses: number, expected: number): number
	if not P or P.enabled ~= true or not (expected > 0) or not (misses > 0) then
		return 1
	end
	local ratio = misses / expected
	if ratio < P.startAt then
		return 1
	end
	local steps = math.floor((ratio - P.startAt) / P.stepEvery) + 1
	return math.min(P.max, 1 + steps * P.step)
end

local SUFFIXES = { "K", "M", "B", "T", "Qa", "Qi" }

local function commas(n: number): string
	local s = tostring(math.floor(n + 0.5))
	local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	if out:sub(1, 1) == "," then
		out = out:sub(2)
	end
	return out
end

function RollMath.format(n: number): string
	if n ~= n then
		return "?"
	elseif n == math.huge then
		return "infinite"
	elseif n < 10 then
		local s = string.format("%.1f", n)
		return if s:sub(-2) == ".0" then s:sub(1, -3) else s
	elseif n < 10000 then
		return commas(n)
	end
	local k = 0
	while n >= 999.5 and k < #SUFFIXES do
		n /= 1000
		k += 1
	end
	local text = if n < 10 then string.format("%.2f", n) elseif n < 100 then string.format("%.1f", n) else string.format("%.0f", n)
	if text:find("%.") then
		text = text:gsub("0+$", ""):gsub("%.$", "")
	end
	return text .. SUFFIXES[k]
end

function RollMath.oneIn(p: number): string
	if not (p > 0) then
		return "never"
	end
	return `1 in {RollMath.format(1 / p)}`
end

function RollMath.tag(oneIn: number, tags: { { oneIn: number, text: string } }): string?
	local best: string? = nil
	for _, t in tags do
		if oneIn >= t.oneIn then
			best = t.text
		end
	end
	return best
end

function RollMath.stretch(luck: number, top: number, oldTop: number): number
	if luck <= 1 or oldTop <= 1 then
		return luck
	end
	local v = luck ^ (math.log(top) / math.log(oldTop))
	return math.floor(v * 100 + 0.5) / 100
end

function RollMath.validate(R: any, tables: { [string]: { Row } }?)
	assert(R.mode == "ranked" or R.mode == "rarestFirst", 'GameConfig.Roll.mode must be "ranked" or "rarestFirst"')
	assert(type(R.ceiling) == "number" and R.ceiling >= 1 and R.ceiling < math.huge, "GameConfig.Roll.ceiling must be a finite number >= 1")
	assert(type(R.step) == "number" and R.step >= 2 and R.step <= 2 ^ 31 and R.step == math.floor(R.step), "GameConfig.Roll.step must be a whole number from 2 to 2^31")
	assert(type(R.perLevel) == "number" and R.perLevel >= 1, "GameConfig.Roll.perLevel must be >= 1")
	assert(type(R.shovelTop) == "number" and R.shovelTop >= 1, "GameConfig.Roll.shovelTop must be >= 1")
	local P = R.pity
	assert(type(P) == "table" and type(P.enabled) == "boolean", "GameConfig.Roll.pity needs enabled")
	assert(P.startAt > 0 and P.stepEvery > 0 and P.step > 0 and P.max >= 1, "GameConfig.Roll.pity: startAt, stepEvery and step above 0, max >= 1")
	assert(type(R.announceOneIn) == "number" and R.announceOneIn >= 1, "GameConfig.Roll.announceOneIn must be >= 1")
	local last = 0
	for _, t in R.tags do
		assert(type(t.text) == "string" and t.oneIn > last, "GameConfig.Roll.tags must rise in oneIn")
		last = t.oneIn
	end
	for id, rows in tables or {} do
		local fallbacks, seen = 0, {}
		for _, row in rows do
			assert(type(row.id) == "string" and not seen[row.id], `Roll table {id}: each animal once`)
			seen[row.id] = true
			assert(type(row.oneIn) == "number" and row.oneIn >= 1 and row.oneIn < math.huge, `Roll table {id}: {row.id} needs oneIn >= 1`)
			-- real odds (Max, 2026-12-07: "Real odds, 10M cap"): nothing rarer than R.maxOneIn when it is set
			assert(R.maxOneIn == nil or row.oneIn <= R.maxOneIn, `Roll table {id}: {row.id} is rarer than 1 in {R.maxOneIn}`)
			assert(row.lucky == nil or type(row.lucky) == "boolean", `Roll table {id}: {row.id}'s lucky must be true, false or nil`)
			if row.fallback then
				fallbacks += 1
			end
		end
		assert(fallbacks == 1, `Roll table {id}: exactly one fallback row (found {fallbacks})`)
	end
end

return RollMath
