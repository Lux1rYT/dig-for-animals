--!strict
-- Dig for Animals: SkyClock (pure)
-- Install: ReplicatedStorage/Game/Pure/SkyClock (ModuleScript)
--
-- D2 (Max, 2026-12-02: "Make the sky change from day to night"; a 20-minute day approved): the day's phase at a moment.
-- One clock for every server: `t` is server time (Workspace:GetServerTimeNow(), UTC on every server and client), so
-- the same moment gives the same phase everywhere and nothing is sent. GameConfig.Sky.
--   length(S)       seconds in a day
--   at(S, t)        { day, into, phase, phaseIndex, phaseInto (0..1), phaseLeft, clockTime, dayStart }
--   validate(S)
-- Status: specs in tests/SkyEvents.spec.luau.

local SkyClock = {}

export type Phase = { id: string, seconds: number, clock: { number } }
export type Config = { epoch: number, phases: { Phase } }
export type Moment = {
	day: number, -- whole days since Sky.epoch
	into: number, -- seconds into the day
	dayStart: number, -- server time the day began
	phase: string,
	phaseIndex: number,
	phaseInto: number, -- 0..1 through the phase
	phaseLeft: number, -- seconds left in the phase
	clockTime: number, -- Lighting.ClockTime for this moment (0..24)
}

function SkyClock.length(S: Config): number
	local total = 0
	for _, p in S.phases do
		total += p.seconds
	end
	return total
end

function SkyClock.at(S: Config, t: number): Moment
	local length = SkyClock.length(S)
	local since = t - S.epoch
	local day = math.floor(since / length)
	local into = since - day * length
	local from = 0
	for i, p in S.phases do
		if into < from + p.seconds or i == #S.phases then
			local share = math.clamp((into - from) / p.seconds, 0, 1)
			local clock = p.clock[1] + (p.clock[2] - p.clock[1]) * share
			return {
				day = day,
				into = into,
				dayStart = S.epoch + day * length,
				phase = p.id,
				phaseIndex = i,
				phaseInto = share,
				phaseLeft = math.max(from + p.seconds - into, 0),
				clockTime = clock % 24,
			}
		end
		from += p.seconds
	end
	error("SkyClock: no phases") -- unreachable after validate
end

function SkyClock.validate(S: Config)
	assert(type(S.epoch) == "number" and S.epoch == math.floor(S.epoch), "GameConfig.Sky.epoch must be a whole server time")
	assert(#S.phases >= 1, "GameConfig.Sky.phases needs at least one phase")
	for i, p in S.phases do
		assert(type(p.id) == "string" and type(p.seconds) == "number" and p.seconds > 0, `GameConfig.Sky.phases[{i}] needs an id and seconds above 0`)
		assert(type(p.clock) == "table" and #p.clock == 2, `GameConfig.Sky.phases[{i}].clock needs a start and an end`)
		local nextPhase = S.phases[i % #S.phases + 1]
		-- each phase's light ends where the next one's begins (mod 24), so the sky never jumps
		assert(math.abs((p.clock[2] - nextPhase.clock[1]) % 24) < 1e-6, `GameConfig.Sky.phases[{i}].clock must end where the next phase's begins`)
	end
end

return SkyClock
