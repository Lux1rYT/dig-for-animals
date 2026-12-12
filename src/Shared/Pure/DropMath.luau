--!strict
-- Dig for Animals: DropMath (pure)
-- Install: ReplicatedStorage/Game/Pure/DropMath (ModuleScript)
--
-- The shovel drop's numbers (the block-out of 2026-12-02, GameConfig.Drop). The server and the client use the same
-- functions, so where a throw stops, the luck it rolls at and how long the show runs never differ between them.
-- Depth is in studs below the pit's resting floor (as everywhere; Pure/BiomeBands). A biome row's crust is the ground
-- between its `from` (the floor of the biome above, or the resting floor) and its `revealAt` (its ceiling).
--   reach(D, rows, target, open, power, headStart, denMargin, levels)  the depth a throw stops at: inside the deepest
--                                 open level of the biome (Pure/LevelMath; Max's three levels per biome), at least
--                                 reach.intoStuds under the level's top (reach.firstLevelStuds in level I, under the crust)
--   luckAt(D, rows, depth, L?, R?)  the luck-by-depth factor there (x1 at the rim), times the level's step with L;
--                                 with R (GameConfig.Roll) in rarestFirst (D3): x R.perLevel a level inside the biome
--                                 (x1 at every biome's top since 2026-12-07, real odds), blended inside the level by
--                                 depth (RollMath.depthLuck), times the row's luck
--   crusts(rows, depth)           the crusts a throw to `depth` breaks, top first: { index, top, bottom }
--   timeline(D, rows, depth)      the fall: events (fall, crust, biome, land), the landing time and the show's length;
--                                 per stretch seconds from GameConfig.Drop.fall (fast through the biomes it passes, slower
--                                 in the one it stops in)
--   depthAt(line, t)              the shovel's depth t seconds after the throw (0 before the fall, the landing after)
--   validate(D)
-- Status: specs in tests/DropMath.spec.luau.

local LevelMath = require(script.Parent:WaitForChild("LevelMath"))
local RollMath = require(script.Parent:WaitForChild("RollMath"))

local DropMath = {}

export type Crust = { index: number, top: number, bottom: number }
export type Event = { t: number, kind: string, depth: number, index: number? }
export type Timeline = {
	events: { Event },
	samples: { number }, -- the depth every STEP seconds from the fall's start
	fallAt: number, -- seconds after the throw: the shovel hits the first crust
	landAt: number, -- seconds after the throw: it stops
	total: number, -- the show's length: landAt + landSeconds
	depth: number,
}

local STEP = 1 / 120

-- The index of the row a depth lies in (the deepest whose `from` is at or above it).
local function rowAt(rows: { any }, depth: number): number
	local index = 1
	for i, row in rows do
		if depth >= row.from then
			index = i
		end
	end
	return index
end

function DropMath.reach(D: any, rows: { any }, target: number, open: number, power: number, headStart: number, denMargin: number, levels: number?): number
	local row = rows[target]
	assert(row, `DropMath.reach: no biome {target}`)
	local R = D.reach
	local count = levels or 1
	-- the deepest open level of the target biome (all of them in a biome above the deepest open one)
	local reached = if target < open then count else math.clamp(LevelMath.openLevels(row, power), 1, count)
	local band = LevelMath.bounds(row, count)[reached]
	local top = math.max(band.from, row.revealAt)
	local bottom = math.max(band.to - denMargin, top)
	-- Dig Power's progress toward the next gate (the next level, or the next biome's first)
	local share = 1
	if target >= open then
		local here = LevelMath.gate(row, reached)
		local nextRow = rows[target + 1]
		local need = if reached < count then LevelMath.gate(row, reached + 1) elseif nextRow and type(nextRow.powerRequired) == "number" then LevelMath.gate(nextRow, 1) else nil
		if need and need > here then
			share = math.clamp((power - here) / (need - here), 0, 1)
		end
	end
	-- a biome's first level starts under its crust, so its stop goes deeper (Max, 2026-12-05: "lets do first level")
	local into = if reached == 1 then R.firstLevelStuds or R.intoStuds else R.intoStuds
	local room = math.max(bottom - top - into, 0)
	local depth = top + into + share * R.powerShare * room + math.max(headStart, 0) * R.bonusScale
	return math.clamp(depth, top, bottom)
end

function DropMath.luckAt(D: any, rows: { any }, depth: number, L: any?, R: any?): number
	local index = rowAt(rows, depth)
	local row = rows[index]
	local own = if row and type(row.luck) == "number" then row.luck else 1
	if R and R.mode == "rarestFirst" and L and row then
		local level = LevelMath.at(row, depth, L.count)
		local b = LevelMath.bounds(row, L.count)[level]
		local through = if b and b.to > b.from then (depth - b.from) / (b.to - b.from) else 0
		-- real odds (Max, 2026-12-07): the depth luck starts again at x1 at every biome's top
		return own * RollMath.depthLuck(R.perLevel, level, through)
	end
	local level = if L and row then LevelMath.luck(L, LevelMath.at(row, depth, L.count)) else 1
	return own * level * (1 + D.luck.perStud * math.max(depth, 0))
end

function DropMath.crusts(rows: { any }, depth: number): { Crust }
	local out: { Crust } = {}
	for i, row in rows do
		if row.from < depth and row.revealAt > row.from then
			table.insert(out, { index = i, top = row.from, bottom = row.revealAt })
		end
	end
	return out
end

-- speed (S5, the Fast Dig pass): the fall through the crusts and biomes takes 1/speed of its time; the throw before it
-- and the landing after it keep theirs. Server and client must pass the same speed (the server sends it as drop.speed).
function DropMath.timeline(D: any, rows: { any }, depth: number, speed: number?): Timeline
	local F = D.fall
	local k = 1 / math.max(speed or 1, 1)
	local crusts = DropMath.crusts(rows, depth)
	local land = rowAt(rows, depth)
	local events: { Event } = { { t = D.throwSeconds, kind = "fall", depth = 0 } }
	local samples: { number } = { 0 }
	local t = 0 -- seconds since the shovel hit the first crust
	-- one stretch from `from` to `to` in `seconds`; shape(u) is the share of the distance covered at the share u of the time
	local function run(from: number, to: number, seconds: number, shape: (number) -> number)
		local steps = math.max(1, math.floor(seconds / STEP + 0.5))
		for s = 1, steps do
			table.insert(samples, from + (to - from) * shape(s / steps))
		end
		t += steps * STEP
	end
	local function linear(u: number): number
		return u
	end
	-- slowing evenly from full speed to frontierEndSpeed of it
	local a = 1 - F.frontierEndSpeed
	local function slowing(u: number): number
		return (u - a * u * u / 2) / (1 - a / 2)
	end
	for i, crust in crusts do
		table.insert(events, { t = D.throwSeconds + t, kind = "crust", depth = crust.top, index = crust.index })
		run(crust.top, crust.bottom, F.crustSeconds * k, linear)
		table.insert(events, { t = D.throwSeconds + t, kind = "biome", depth = crust.bottom, index = crust.index })
		local row = rows[crust.index]
		if crust.index == land then
			-- the frontier: the time goes here, while the luck number climbs
			local share = math.clamp((depth - row.revealAt) / math.max(row.to - row.revealAt, 1), 0, 1)
			run(crust.bottom, depth, math.max(F.frontierMin, F.frontierSeconds * share) * k, slowing)
		else
			local pass = F.passSeconds[math.min(crust.index, #F.passSeconds)]
			if crust.index == land - 1 then
				pass *= F.approachScale
			end
			local nextCrust = crusts[i + 1]
			run(crust.bottom, if nextCrust then nextCrust.top else row.to, pass * k, linear)
		end
	end
	local landAt = D.throwSeconds + t
	table.insert(events, { t = landAt, kind = "land", depth = depth, index = land })
	return { events = events, samples = samples, fallAt = D.throwSeconds, landAt = landAt, total = landAt + D.landSeconds, depth = depth }
end

function DropMath.depthAt(line: Timeline, t: number): number
	local f = (t - line.fallAt) / STEP
	if f <= 0 then
		return 0
	end
	local n = #line.samples
	if f >= n - 1 then
		return line.samples[n]
	end
	local i = math.floor(f)
	local a = f - i
	return line.samples[i + 1] + (line.samples[i + 2] - line.samples[i + 1]) * a
end

function DropMath.validate(D: any)
	assert(D.ending == "off" or D.ending == "A" or D.ending == "B", `GameConfig.Drop.ending must be "off", "A" or "B"`)
	local R, F, C = D.reach, D.fall, D.crust
	assert(R.intoStuds >= 0 and R.powerShare >= 0 and R.powerShare <= 1 and R.bonusScale >= 0, "GameConfig.Drop.reach: bad numbers")
	assert(R.firstLevelStuds == nil or R.firstLevelStuds >= 0, "GameConfig.Drop.reach.firstLevelStuds must be >= 0")
	assert(D.luck.perStud >= 0, "GameConfig.Drop.luck.perStud must be >= 0")
	assert(F.crustSeconds >= 0 and #F.passSeconds >= 1 and F.approachScale > 0, "GameConfig.Drop.fall: bad crust, pass or approach seconds")
	for _, seconds in F.passSeconds do
		assert(seconds > 0, "GameConfig.Drop.fall.passSeconds must all be above 0")
	end
	assert(F.frontierSeconds > 0 and F.frontierMin > 0, "GameConfig.Drop.fall: frontier seconds must be above 0")
	assert(F.frontierEndSpeed > 0 and F.frontierEndSpeed <= 1, "GameConfig.Drop.fall.frontierEndSpeed must be in (0, 1]")
	assert(C.holeApothem > 0, "GameConfig.Drop.crust.holeApothem must be above 0")
	assert(D.throwSeconds >= 0 and D.landSeconds >= 0 and D.skipAfter >= 0 and D.keepTimeoutSeconds > 0, "GameConfig.Drop: bad seconds")
	local K = D.cinematic
	if K then
		assert(type(K.clip) == "string" and K.hitAt >= 0 and K.holdAfterHit >= 0 and K.speed > 0 and K.clipFadeOut >= 0, "GameConfig.Drop.cinematic: bad clip or seconds")
		for biome, own in K.byBiome or {} do
			assert(type(biome) == "number" and type(own) == "table", "GameConfig.Drop.cinematic.byBiome: [biome index] = { clip, hitAt }")
			assert(own.clip == nil or type(own.clip) == "string", "GameConfig.Drop.cinematic.byBiome: clip must be a string")
			assert(own.hitAt == nil or own.hitAt >= 0, "GameConfig.Drop.cinematic.byBiome: hitAt must be >= 0")
		end
	end
end

return DropMath
