--!strict
-- Dig for Animals: SkyEvents (pure)
-- Install: ReplicatedStorage/Game/Pure/SkyEvents (ModuleScript)
--
-- D2 (Max, 2026-12-02: "add different sky events that boosts the different mutations"; "Yes, all four"): the sky event
-- running at a moment, the same on every server. GameConfig.SkyEvents has a few slots a day; slot number n counts every
-- slot since Sky.epoch (day x slots + slot). Its event is a weighted pick, from a Random seeded with n, among the events
-- allowed in the slot's phase ("Any" fits both), leaving out the event of slot n - 1, so the same event never runs twice
-- in a row. That chain is walked from slot 0 once and then forward (cached), so every server and client lands on the same
-- events from the same moment without sending anything.
-- 2026-12-19 (Max, via the master: "Make the different weathers more rare so they just dont come every 5 minutes",
-- "maybe make them spawn seperate so they dont come one after one", "Make the odds a little less also so its not 4x";
-- option B for launch, the master's pick): an event runs on one slot in E.every only, the slots n with
-- (n - E.phase) % E.every == 0; the others stay clear. "Never twice in a row" holds between those active slots. Each
-- server picks its own phase and seed at start (Sky.events: the ReplicatedStorage attributes SkyEventPhase and
-- SkyEventSeed), so servers run different events at different times, and a server and its clients still work out the
-- same schedule from those two numbers. E.every and E.phase left out mean 1 and 0 (every slot, as before).
--   eventAt(S, E, t)        the running event { id, name, mutation, boost, slot, startsAt, endsAt } or nil
--   nextAt(S, E, t)         the next event to start after t (same shape)
--   active(E, n)            true when slot n runs an event
--   pick(E, n)              slot n's event definition (n an active slot)
--   boosted(rows, mutation, boost)   the mutation rows with one row's weight x boost, normalised to 100 again
--   find(S, E, t, id, days) the first time from t (within `days` days) that event `id` starts, or nil
--   validate(S, E, mutations)
-- Status: specs in tests/SkyEvents.spec.luau.

local SkyClock = require(script.Parent.SkyClock)

local SkyEvents = {}

export type Event = { id: string, name: string, mutation: string, when: string, weight: number }
export type Running = { id: string, name: string, mutation: string, boost: number, slot: number, startsAt: number, endsAt: number }

-- The raw pick for slot n among the events allowed in its phase, leaving out `skip`.
local function draw(E: any, n: number, skip: string?): Event
	local slot = E.slots[n % #E.slots + 1]
	local allowed: { Event } = {}
	local total = 0
	for _, ev in E.events do
		if (ev.when == "Any" or ev.when == slot.when) and ev.id ~= skip and ev.weight > 0 then
			table.insert(allowed, ev)
			total += ev.weight
		end
	end
	local rng = Random.new(E.seed + n * 7919)
	local x = rng:NextNumber() * total
	for _, ev in allowed do
		x -= ev.weight
		if x < 0 then
			return ev
		end
	end
	return allowed[#allowed]
end

local function every(E: any): number
	return E.every or 1
end

local function firstSlot(E: any): number
	return (E.phase or 0) % every(E)
end

function SkyEvents.active(E: any, n: number): boolean
	return (n - firstSlot(E)) % every(E) == 0
end

-- The chain's cache: the last active slot walked and its event, for one config table.
local cacheE: any = nil
local cacheN = -1
local cacheEvent: Event? = nil

function SkyEvents.pick(E: any, n: number): Event
	local step, first = every(E), firstSlot(E)
	if n < first then
		return draw(E, n, nil) -- before the first active slot: no chain (never shown in play)
	end
	-- the chain walks the active slots only (first, first + step, ...), so "never twice in a row" is between the events
	-- a player sees one after the other
	if cacheE ~= E or n < cacheN then
		cacheE, cacheN, cacheEvent = E, first - step, nil
	end
	while cacheN + step <= n do
		cacheN += step
		cacheEvent = draw(E, cacheN, if cacheEvent then cacheEvent.id else nil)
	end
	return cacheEvent :: Event
end

local function running(S: any, E: any, day: number, k: number): Running
	local slot = E.slots[k]
	local n = day * #E.slots + (k - 1)
	local ev = SkyEvents.pick(E, n)
	local startsAt = S.epoch + day * SkyClock.length(S) + slot.at
	return { id = ev.id, name = ev.name, mutation = ev.mutation, boost = E.boost, slot = n, startsAt = startsAt, endsAt = startsAt + slot.seconds }
end

function SkyEvents.eventAt(S: any, E: any, t: number): Running?
	local m = SkyClock.at(S, t)
	for k, slot in E.slots do
		if m.into >= slot.at and m.into < slot.at + slot.seconds then
			if SkyEvents.active(E, m.day * #E.slots + (k - 1)) then
				return running(S, E, m.day, k)
			end
			return nil
		end
	end
	return nil
end

function SkyEvents.nextAt(S: any, E: any, t: number): Running
	local m = SkyClock.at(S, t)
	-- every + 1 days hold more than `every` slots, so the next active one is always inside them
	for day = m.day, m.day + every(E) + 1 do
		for k, slot in E.slots do
			if (day > m.day or slot.at > m.into) and SkyEvents.active(E, day * #E.slots + (k - 1)) then
				return running(S, E, day, k)
			end
		end
	end
	error("SkyEvents.nextAt: no active slot") -- unreachable after validate
end

function SkyEvents.find(S: any, E: any, t: number, id: string, days: number): number?
	local m = SkyClock.at(S, t)
	for day = m.day, m.day + days do
		for k in E.slots do
			if SkyEvents.active(E, day * #E.slots + (k - 1)) then
				local r = running(S, E, day, k)
				if r.id == id and r.startsAt >= t then
					return r.startsAt
				end
			end
		end
	end
	return nil
end

-- The rows with `mutation`'s weight x boost, all scaled so they sum to 100 again.
function SkyEvents.boosted(rows: { any }, mutation: string, boost: number): { any }
	local out = {}
	local total = 0
	for _, row in rows do
		local copy = table.clone(row)
		if copy.id == mutation then
			copy.weight *= boost
		end
		total += copy.weight
		table.insert(out, copy)
	end
	for _, row in out do
		row.weight = row.weight * 100 / total
	end
	return out
end

function SkyEvents.validate(S: any, E: any, mutations: { any })
	SkyClock.validate(S)
	assert(type(E.boost) == "number" and E.boost >= 1, "GameConfig.SkyEvents.boost must be at least 1")
	assert(type(E.seed) == "number" and E.seed == math.floor(E.seed), "GameConfig.SkyEvents.seed must be a whole number")
	local step = E.every or 1
	assert(type(step) == "number" and step >= 1 and step == math.floor(step), "GameConfig.SkyEvents.every must be a whole number, 1 or more")
	assert(E.phase == nil or (type(E.phase) == "number" and E.phase == math.floor(E.phase) and E.phase >= 0 and E.phase < step),
		"SkyEvents.phase must be a whole number from 0 to every - 1")
	-- every and the number of slots share no factor, so each slot (day and night) takes its turn
	local a, b = step, #E.slots
	while b ~= 0 do
		a, b = b, a % b
	end
	assert(a == 1, "GameConfig.SkyEvents.every and the number of slots must share no factor (with two slots: an odd every)")
	local byId: { [string]: boolean } = {}
	for _, row in mutations do
		byId[row.id] = true
	end
	local phaseOf: { [string]: { number } } = {}
	local from = 0
	for _, p in S.phases do
		phaseOf[p.id] = { from, from + p.seconds }
		from += p.seconds
	end
	for i, slot in E.slots do
		local span = phaseOf[slot.when]
		assert(span, `GameConfig.SkyEvents.slots[{i}].when must name a phase`)
		assert(slot.at >= span[1] and slot.at + slot.seconds <= span[2], `GameConfig.SkyEvents.slots[{i}] must lie inside its phase ({slot.when})`)
		local before = E.slots[i - 1]
		assert(not before or slot.at >= before.at + before.seconds, "GameConfig.SkyEvents.slots must be in order and not overlap")
	end
	local seen: { [string]: boolean } = {}
	for _, ev in E.events do
		assert(not seen[ev.id], `GameConfig.SkyEvents: event {ev.id} listed twice`)
		seen[ev.id] = true
		assert(byId[ev.mutation] and ev.mutation ~= "None", `GameConfig.SkyEvents: {ev.id} boosts unknown mutation {ev.mutation}`)
		assert(ev.when == "Any" or phaseOf[ev.when], `GameConfig.SkyEvents: {ev.id}.when must be "Any" or a phase`)
		assert(type(ev.weight) == "number" and ev.weight >= 0, `GameConfig.SkyEvents: {ev.id} needs a weight`)
	end
	-- every slot needs at least two possible events, or "never twice in a row" could not hold
	for i, slot in E.slots do
		local count = 0
		for _, ev in E.events do
			if (ev.when == "Any" or ev.when == slot.when) and ev.weight > 0 then
				count += 1
			end
		end
		assert(count >= 2, `GameConfig.SkyEvents.slots[{i}] needs at least two possible events`)
	end
end

return SkyEvents
