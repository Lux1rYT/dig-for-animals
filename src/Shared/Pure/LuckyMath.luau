--!strict
-- Dig for Animals: LuckyMath (pure)
-- Install: ReplicatedStorage/Game/Pure/LuckyMath (ModuleScript)
--
-- Lucky Hour (Max, 2026-12-02: picked over the Rainbow Carrot): x2 luck on every throw for a while. A player has
-- seconds of paid time (bought with Robux) and seconds of free time (earned by throwing); both count down only while
-- they are in the game. Only one x2 runs at a time, never x4: the paid time runs first, and only for a player who may
-- use paid luck (PolicyService); otherwise the free time runs. GameConfig.LuckyHour.
--   running(state, paidAllowed)        "paid", "free" or nil
--   consume(state, dt, paidAllowed)    counts the running time down by dt (in place); returns what ran
--   freeDue(throws, every)             true when this throw count earns a free Lucky Hour (or a free Rainbow Cake)
--   lifted(luck, cap, mult)            the Rainbow Cake's throw: the usual luck capped at `cap`, then x `mult` (the cap is
--                                      lifted to cap x mult for that throw only); Lucky Hour's x2 counts inside the cap
--   validate(L, luck)
-- state = { Paid: number, Free: number } (seconds left)
-- Status: specs in tests/LuckyMath.spec.luau.

local LuckyMath = {}

export type State = { Paid: number, Free: number }

function LuckyMath.running(state: State, paidAllowed: boolean): string?
	if paidAllowed and state.Paid > 0 then
		return "paid"
	elseif state.Free > 0 then
		return "free"
	end
	return nil
end

function LuckyMath.consume(state: State, dt: number, paidAllowed: boolean): string?
	local which = LuckyMath.running(state, paidAllowed)
	if which == "paid" then
		state.Paid = math.max(state.Paid - dt, 0)
	elseif which == "free" then
		state.Free = math.max(state.Free - dt, 0)
	end
	return which
end

function LuckyMath.freeDue(throws: number, every: number): boolean
	return every > 0 and throws > 0 and throws % every == 0
end

function LuckyMath.lifted(luck: number, cap: number, mult: number): number
	return math.clamp(luck, 1, cap) * mult
end

function LuckyMath.validate(L: any, luck: any)
	assert(type(L.multiplier) == "number" and L.multiplier > 1, "GameConfig.LuckyHour.multiplier must be above 1")
	-- the luck cap keeps exactly Luck.boostRoom of room above the best coin luck for one boost: Lucky Hour must fit it
	assert(L.multiplier <= luck.boostRoom, `GameConfig.LuckyHour.multiplier must be at most Luck.boostRoom (x{luck.boostRoom})`)
	assert(type(L.seconds) == "number" and L.seconds > 0, "GameConfig.LuckyHour.seconds must be above 0")
	assert(type(L.maxPaidSeconds) == "number" and L.maxPaidSeconds >= L.seconds, "GameConfig.LuckyHour.maxPaidSeconds must hold at least one")
	assert(type(L.freeEveryThrows) == "number" and L.freeEveryThrows >= 0 and L.freeEveryThrows == math.floor(L.freeEveryThrows), "GameConfig.LuckyHour.freeEveryThrows must be a whole number (0: none)")
	assert(type(L.productKey) == "string", "GameConfig.LuckyHour.productKey must name the Receipts product")
end

return LuckyMath
