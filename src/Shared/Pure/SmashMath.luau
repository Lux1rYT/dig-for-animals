--!strict
-- Dig for Animals: SmashMath (pure)
-- Install: ReplicatedStorage/Game/Pure/SmashMath (ModuleScript)
--
-- Boulder Smash numbers in one place (Max, 2026-11-26: hold E to auto-smash
-- until stop; upgrade the boulder for more Dig Power per smash). The server's
-- auto-smash loop, the client's prompt, EconomySim and the specs all call
-- these, so a label can never disagree with what the server gives.
-- Status: run in Studio (specs and the live smash loop, 2026-11-26).

local GearMath = require(script.Parent.GearMath)

local SmashMath = {}

export type Smash = {
	hitsPerSecond: number,
	siteRadius: number,
	siteHeight: number,
	siteDepth: number,
	leaveGraceSeconds: number,
	holdToStartSeconds: number,
	presenceSeconds: number,
	presenceWarnSeconds: number,
	presenceMoveStuds: number,
	hitsToCrack: number,
	crackMultiplier: number,
	boulders: { any },
}

-- Dig Power one smash gives: the boulder's perSmash, x crackMultiplier on a
-- crack, x the training multiplier (1 unless Rebirth.boostsSmash). Never below 1.
function SmashMath.gain(perSmash: number, multiplier: number, crack: boolean, smash: { crackMultiplier: number }): number
	return math.max(1, math.floor(perSmash * (if crack then smash.crackMultiplier else 1) * multiplier))
end

-- Average Dig Power a second while auto-smashing, cracks included.
function SmashMath.perSecond(perSmash: number, multiplier: number, smash: { hitsPerSecond: number, hitsToCrack: number, crackMultiplier: number }): number
	local plain = SmashMath.gain(perSmash, multiplier, false, smash)
	local crack = SmashMath.gain(perSmash, multiplier, true, smash)
	return smash.hitsPerSecond * (plain * (smash.hitsToCrack - 1) + crack) / smash.hitsToCrack
end

-- Whole seconds of smashing from `power` to `target` at `perSecond` (0 when already there).
function SmashMath.seconds(power: number, target: number, perSecond: number): number
	if target <= power then
		return 0
	end
	return math.ceil((target - power) / math.max(perSecond, 1e-9))
end

-- The server's smash clock. Returns (due, nextAt after this frame). A frame
-- before nextAt is not due. A due frame schedules the next smash one interval
-- after the last; if the server hitched past that, the backlog is dropped
-- (never paid out in a burst) and the next smash is one interval from now.
function SmashMath.nextHit(nextAt: number, now: number, interval: number): (boolean, number)
	if now < nextAt then
		return false, nextAt
	end
	local after = nextAt + interval
	if after <= now then
		after = now + interval
	end
	return true, after
end

-- Whether an offset from the station pad (position - pad) counts as being at
-- the station: within `radius` across the ground, and inside a band from
-- siteDepth below to siteHeight above the pad, so standing or hopping on top of
-- a big boulder still counts. The client passes a slightly smaller margin so it
-- never offers a start the server refuses.
function SmashMath.atStation(offset: Vector3, radius: number, smash: { siteHeight: number, siteDepth: number }, margin: number?): boolean
	local m = margin or 0
	return Vector3.new(offset.X, 0, offset.Z).Magnitude <= radius - m and offset.Y > -(smash.siteDepth - m) and offset.Y < smash.siteHeight - m
end

-- "about 45 s", "about 2 min 15 s", "over 30 min": seconds rounded up to a
-- step (at least one step), for the boulder's "opens in ..." line.
function SmashMath.etaText(seconds: number, hints: { etaRoundSeconds: number, etaMinutesFrom: number, etaOverSeconds: number }): string
	if seconds >= hints.etaOverSeconds then
		return `over {hints.etaOverSeconds // 60} min`
	end
	local step = hints.etaRoundSeconds
	local s = math.max(step, math.ceil(seconds / step) * step)
	if s < hints.etaMinutesFrom then
		return `about {s} s`
	end
	local m, rest = s // 60, s % 60
	return if rest == 0 then `about {m} min` else `about {m} min {rest} s`
end

-- Errors with a clear message unless the Boulder Smash config can work. Call at startup.
function SmashMath.validate(smash: Smash)
	GearMath.validateBoulders(smash.boulders)
	assert(smash.hitsPerSecond > 0 and smash.hitsPerSecond <= 20, "Smash.hitsPerSecond must be in (0, 20]")
	assert(smash.siteRadius > 0, "Smash.siteRadius must be above 0")
	assert(smash.siteHeight > 0 and smash.siteDepth > 0, "Smash.siteHeight and siteDepth must be above 0")
	assert(smash.leaveGraceSeconds >= 0, "Smash.leaveGraceSeconds must be 0 or more")
	assert(smash.holdToStartSeconds >= 0.2 and smash.holdToStartSeconds <= 1, "Smash.holdToStartSeconds must be in [0.2, 1]")
	assert(smash.hitsToCrack >= 2 and smash.hitsToCrack == math.floor(smash.hitsToCrack), "Smash.hitsToCrack must be a whole number >= 2")
	assert(smash.crackMultiplier >= 1, "Smash.crackMultiplier must be at least 1")
	assert(smash.presenceWarnSeconds > 0 and smash.presenceWarnSeconds < smash.presenceSeconds and smash.presenceSeconds < 1200, "Smash: need 0 < presenceWarnSeconds < presenceSeconds < 1200 (Roblox disconnects idle players at about 20 min)")
	assert(smash.presenceMoveStuds > 0, "Smash.presenceMoveStuds must be above 0")
end

return SmashMath
