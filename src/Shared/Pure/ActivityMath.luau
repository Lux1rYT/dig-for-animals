--!strict
-- Dig for Animals: ActivityMath (pure)
-- Install: ReplicatedStorage/Game/Pure/ActivityMath (ModuleScript)
--
-- The rule behind the "active minutes" leaderboard (Max, 2026-12-02: the boards rank lifetime coins earned, active
-- play minutes and animals dug up). Kept pure so the specs can test it; the server (ActivityService) keeps one State
-- per player and asks this module what an action does and how many seconds a tick adds. Numbers:
-- GameConfig.ActiveTime. Sources: the vault's AFK rules (art/world/kit/research/leaderboard_code_map_v001.md, "afk").
-- Status: run in Studio 2026-12-02 (local test place): its specs pass (tests/ActivityMath.spec.luau).

local ActivityMath = {}

export type Config = {
	tickSeconds: number,
	maxStepSeconds: number,
	windowSeconds: number,
	helperMaxSeconds: number,
	smashOnlyMaxSeconds: number,
	dailyCapMinutes: number,
	moveStuds: number,
}

export type State = {
	lastAction: number?, -- clock of the last action that opened the window
	lastOther: number, -- clock of the last action that was not a smash tap (the session's start at first)
}

function ActivityMath.validate(cfg: Config)
	assert(cfg.tickSeconds > 0 and cfg.maxStepSeconds >= cfg.tickSeconds, "ActiveTime: tickSeconds > 0, maxStepSeconds >= tickSeconds")
	assert(cfg.windowSeconds > 0 and cfg.helperMaxSeconds >= cfg.windowSeconds, "ActiveTime: windowSeconds > 0, helperMaxSeconds >= windowSeconds")
	assert(cfg.smashOnlyMaxSeconds > 0 and cfg.dailyCapMinutes >= 0 and cfg.moveStuds > 0, "ActiveTime: bad smashOnlyMaxSeconds, dailyCapMinutes or moveStuds")
end

function ActivityMath.newState(now: number): State
	return { lastAction = nil, lastOther = now }
end

-- A play action the server accepted. Returns whether it opened the window. Smash taps on their own stop opening it
-- once smashOnlyMaxSeconds pass with no other kind of action (a macro that only taps E); any other action resets that.
function ActivityMath.action(state: State, kind: string, now: number, cfg: Config): boolean
	if kind == "smash" then
		if now - state.lastOther > cfg.smashOnlyMaxSeconds then
			return false
		end
	else
		state.lastOther = now
	end
	state.lastAction = now
	return true
end

-- Whether time counts at `now`: within windowSeconds of the last action, or within helperMaxSeconds of it while a
-- helper (auto-smash running, walking across the ground) shows the player is still there. A helper never opens the
-- window on its own: with no action yet, nothing counts.
function ActivityMath.isActive(state: State, now: number, helper: boolean, cfg: Config): boolean
	local last = state.lastAction
	if not last then
		return false
	end
	local since = now - last
	return since <= cfg.windowSeconds or (helper and since <= cfg.helperMaxSeconds)
end

-- Seconds still allowed today (dailyCapMinutes per UTC day; 0 = no cap).
function ActivityMath.allowance(daySeconds: number, cfg: Config): number
	if cfg.dailyCapMinutes <= 0 then
		return math.huge
	end
	return math.max(0, cfg.dailyCapMinutes * 60 - daySeconds)
end

-- Seconds a tick adds: the time since the last tick while active, at most maxStepSeconds (a server hitch adds
-- nothing extra) and within the day's allowance. Never negative, never NaN.
function ActivityMath.stepSeconds(dt: number, active: boolean, daySeconds: number, cfg: Config): number
	if not active or dt ~= dt or dt <= 0 then
		return 0
	end
	return math.min(dt, cfg.maxStepSeconds, ActivityMath.allowance(daySeconds, cfg))
end

-- The UTC day of a unix time: one shared formula for every server.
function ActivityMath.dayIndex(unixTime: number): number
	return math.floor(unixTime / 86400)
end

-- Distance across the ground (x and z only): a jump in place moves nothing.
function ActivityMath.groundDistance(a: Vector3, b: Vector3): number
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

-- Whole minutes for the board (rounded down).
function ActivityMath.minutes(activeSeconds: number): number
	if activeSeconds ~= activeSeconds or activeSeconds <= 0 then
		return 0
	end
	return math.floor(activeSeconds / 60)
end

-- The player list's Time column (Max, 2026-12-18, GUI chat's art/ui/offline/WIRING.md): "42m", "3h 5m", "2d 4h".
function ActivityMath.playtime(activeSeconds: number): string
	local m = ActivityMath.minutes(activeSeconds)
	if m < 60 then
		return `{m}m`
	end
	local h = m // 60
	if h < 24 then
		return `{h}h {m % 60}m`
	end
	return `{h // 24}d {h % 24}h`
end

return ActivityMath
