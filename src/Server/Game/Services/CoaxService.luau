--!strict
-- Dig for Animals: CoaxService
-- Install: ServerScriptService/Game/Services/CoaxService (ModuleScript)
--
-- The catch moment at a den. Decision Q4 (2026-11-25): a miss costs lantern
-- time, never the animal - the den can be coaxed again after a short pause.
--   * Den.Coax starts the ring for the den the digger is stopped at and tells
--     the client how long the ring runs and how wide the window is.
--   * Den.Tap reports when the player tapped, in milliseconds from the ring's
--     start. Timing is judged where it is seen (the client); the server checks
--     that the report is possible by its own clock (CoaxMath.plausible) and
--     decides success from the reported time (CoaxMath.judge). One tap per ring.
--   * Den.Skip leaves a den behind and frees the digger.
-- A forged perfect tap is bounded: it is what a skilled player does, and it
-- still cannot arrive before the ring could have run.
-- Remotes: Den.Coax(index), Den.Tap(index, tapMs), Den.Skip(index) [listen]
-- Status: run in Studio (Phase 1).
-- S1 (2026-12-02): no coax or skip while the dive's readyAt is ahead (a ride or a biome reveal, whose seconds the
-- lantern gets back): reviewed, not run.
-- The ActivityService.Action hooks (coax, tap, skip; 2026-12-02): reviewed, not run.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("LihFolk")
local GameShared = ReplicatedStorage:WaitForChild("Game")

local Net = require(Shared:WaitForChild("Net"))
local CoaxMath = require(GameShared:WaitForChild("Pure"):WaitForChild("CoaxMath"))
local DiveService = require(script.Parent.DiveService)
local Funnel = require(script.Parent.Funnel)
local ActivityService = require(script.Parent.ActivityService)

local T = Net.T
local ANIMAL_EVENTS = { "first_animal", "second_animal", "third_animal" }

export type Config = { coax: any, animals: { [string]: any }, guards: any }

local CoaxService = {}

local cfg: Config? = nil
local coaxedThisSession: { [Player]: number } = {}

local function config(): Config
	assert(cfg, "CoaxService.Init has not run")
	return cfg :: Config
end

-- A ring nobody tapped is over once it can no longer be tapped.
local function expire(dive: DiveService.Dive)
	local c = config().coax
	local coax = dive.coax
	if coax then
		local class = c.classes[coax.class]
		local elapsedMs = (os.clock() - coax.startedAt) * 1000
		if elapsedMs > class.durationMs + c.lateMs + c.lateToleranceMs then
			dive.coax = nil
			dive.coaxReadyAt = 0
		end
	end
end

local function coax(player: Player, index: number): Net.Result
	local c = config().coax
	local dive = DiveService.Get(player)
	if not dive then
		return Net.fail("NotDiving")
	end
	-- Not during a ride or a biome reveal: the lantern gives the reveal's seconds back, so they must not be coax time
	-- (S1 review, 2026-12-02).
	if os.clock() < dive.readyAt then
		return Net.fail("Busy")
	end
	expire(dive)
	if dive.coax then
		return Net.fail("Busy")
	end
	local den = dive.dens[index]
	if dive.gate ~= index or not den or den.state ~= "Waiting" then
		return Net.fail("NotHere") -- only the den the digger is stopped at
	end
	if #dive.carried >= dive.capacity then
		return Net.fail("CageFull")
	end
	if os.clock() < dive.coaxReadyAt then
		return Net.fail("TooSoon")
	end
	local className: string = c.classByRarity[den.rarity]
	local class = c.classes[className]
	dive.coax = { index = index, startedAt = os.clock(), class = className, easy = den.easy }
	Funnel.mark(player, "first_coax")
	ActivityService.Action(player, "coax")
	return Net.ok({ durationMs = class.durationMs, windowMs = class.windowMs, lateMs = c.lateMs, label = class.label, easy = den.easy })
end

local function tap(player: Player, index: number, tapMs: number): Net.Result
	local c = config().coax
	local dive = DiveService.Get(player)
	if not dive then
		return Net.fail("NotDiving")
	end
	local current = dive.coax
	local den = dive.dens[index]
	if not current or current.index ~= index or not den or den.state ~= "Waiting" then
		return Net.fail("NoCoax")
	end
	-- One tap per ring, whatever happens next.
	dive.coax = nil
	local class = c.classes[current.class]
	local elapsedMs = (os.clock() - current.startedAt) * 1000
	local success = CoaxMath.plausible(tapMs, elapsedMs, c.earlyToleranceMs, c.lateToleranceMs)
		and CoaxMath.judge(tapMs, class, current.easy)
	ActivityService.Action(player, "tap") -- a hit or a miss: the tap was played
	if not success then
		dive.coaxReadyAt = os.clock() + c.retryMs / 1000
		return Net.ok({ success = false, retryMs = c.retryMs })
	end
	-- Checks passed; nothing below yields.
	den.state = "Taken"
	DiveService.SetGate(player, dive, nil)
	local full = DiveService.Carry(player, dive, den)
	local count = (coaxedThisSession[player] or 0) + 1
	coaxedThisSession[player] = count
	local event = ANIMAL_EVENTS[count]
	if event then
		Funnel.mark(player, event)
	end
	if full and DiveService.EndWhenFull() then
		-- After this reply has gone out, so the client sees the animal first.
		task.defer(DiveService.End, player, "CageFull")
	end
	return Net.ok({
		success = true,
		-- p: the chance this animal had when it was rolled (nil for a scripted grant), for "1 in N" on the reveal card.
		animal = { species = den.species, rarity = den.rarity, mutation = den.mutation, size = den.size, p = den.p },
		carried = #dive.carried,
		capacity = dive.capacity,
	})
end

local function skip(player: Player, index: number)
	local dive = DiveService.Get(player)
	if not dive or os.clock() < dive.readyAt then
		return
	end
	expire(dive)
	local den = dive.dens[index]
	if dive.gate == index and den and den.state == "Waiting" and not dive.coax then
		den.state = "Skipped"
		DiveService.SetGate(player, dive, nil)
		ActivityService.Action(player, "skip")
	end
end

function CoaxService.Init(newConfig: Config)
	assert(cfg == nil, "CoaxService.Init called twice")
	local c = newConfig.coax
	assert(c.retryMs >= 0 and c.lateMs >= 0 and c.earlyToleranceMs >= 0 and c.lateToleranceMs > 0, "CoaxService: bad coax timings")
	for name, class in c.classes do
		assert(class.durationMs >= 300 and class.durationMs + c.lateMs <= newConfig.guards.maxTapMs, `CoaxService: class {name} duration plus lateMs must fit in Guards.maxTapMs`)
		assert(class.windowMs > 0 and class.windowMs < class.durationMs, `CoaxService: class {name} window must be inside its duration`)
		-- An instant forged tap must never pass the plausibility check.
		assert(class.durationMs - class.windowMs > c.earlyToleranceMs, `CoaxService: class {name} is too short for the early tolerance`)
	end
	for _, animal in newConfig.animals do
		assert(c.classes[c.classByRarity[animal.rarity]], `CoaxService: no coax class for rarity {animal.rarity}`)
	end
	cfg = newConfig

	local g = newConfig.guards
	Net.Handle("Den.Coax", {
		rate = g.rates.DenCoax,
		args = { T.integer(1, g.maxDensPerDive) },
		handler = coax,
	})
	Net.Handle("Den.Tap", {
		rate = g.rates.DenTap,
		args = { T.integer(1, g.maxDensPerDive), T.integer(0, g.maxTapMs) },
		handler = tap,
	})
	Net.Listen("Den.Skip", {
		rate = g.rates.DenSkip,
		args = { T.integer(1, g.maxDensPerDive) },
		handler = skip,
	})
	game:GetService("Players").PlayerRemoving:Connect(function(player: Player)
		coaxedThisSession[player] = nil
	end)
end

return CoaxService
