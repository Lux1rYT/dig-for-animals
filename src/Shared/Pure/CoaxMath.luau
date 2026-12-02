--!strict
-- Dig for Animals: CoaxMath (pure)
-- Install: ReplicatedStorage/Game/Pure/CoaxMath (ModuleScript)
--
-- The coax timing ring. The client draws it and reports when the player
-- tapped (milliseconds from the ring's start); the server decides success
-- with judge() and checks the report against its own clock with plausible().
-- A latency-fair timing game has to be judged where it is seen (vault:
-- Teardown - Funky Friday), so a forged report can claim a perfect tap. That
-- is bounded by the rules: a perfect tap is what a skilled player does, and a
-- miss costs time, never the animal.
-- Status: run in Studio (specs).

local CoaxMath = {}

export type Class = { durationMs: number, windowMs: number }

-- True when a tap at tapMs lands inside the class's window. `generous` (the
-- very first den of a new player) accepts any tap.
function CoaxMath.judge(tapMs: number, class: Class, generous: boolean?): boolean
	if tapMs ~= tapMs then
		return false
	end
	if generous then
		return true
	end
	return math.abs(tapMs - class.durationMs) <= class.windowMs
end

-- Ring scale for drawing: 1 at the perfect moment, larger before, smaller after.
function CoaxMath.ringScale(elapsedMs: number, class: Class): number
	local t = elapsedMs / class.durationMs
	return math.max(0.4, 1 + 2 * (1 - t))
end

-- True when a tap reported as tapMs could really have happened, given that
-- serverElapsedMs have passed on the server since it started the coax. The
-- client starts its ring after the server (network delay), so the server's
-- elapsed time is normally a little MORE than the reported tap time.
function CoaxMath.plausible(tapMs: number, serverElapsedMs: number, earlyToleranceMs: number, lateToleranceMs: number): boolean
	if tapMs ~= tapMs or tapMs < 0 then
		return false
	end
	return serverElapsedMs >= tapMs - earlyToleranceMs and serverElapsedMs <= tapMs + lateToleranceMs
end

return CoaxMath
