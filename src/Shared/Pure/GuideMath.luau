--!strict
-- Dig for Animals: GuideMath (pure)
-- Install: ReplicatedStorage/Game/Pure/GuideMath (ModuleScript)
--
-- The first-minute guide's rules with no Roblox in them (GameConfig.Guide; GUI rounds 29 and 30, G35; the guide slice
-- of S3, 2026-12-12), so the specs can check them:
--   settle   the saved "Guide" slice on load and after each throw: a profile that already had throws when the slice
--            first loaded counts every step as done (Max: "Players who already have throws count as done"); once the
--            first throw is banked, the first-throw steps are done.
--   encode   the done steps as the GuideDone attribute (ids in GameConfig.Guide.steps order, comma separated).
--   decode   the attribute back into a set.
--   first    which of the first steps to show now: "first_go" (out of the pit), "first_dig" (in the pit, DIG not yet
--            pressed), "first_throw" (the dig bar is up), "quiet" (the throw's show runs: draw nothing) or nil (the
--            first steps are over, or the guide is off or not ready).
-- Status: reviewed, not run.

local GuideMath = {}

export type Saved = { v: number?, done: { [string]: boolean }? }

export type FirstInput = {
	on: boolean, -- GameConfig.Guide.on and the styled HUD is up
	ready: boolean, -- the profile has loaded (DataReady)
	dives: number, -- the server's throw count (Dives)
	done: { [string]: boolean }, -- the saved steps (GuideDone)
	state: string, -- DiveController.State(): Idle | Starting | Charging | Dropping | Riding | Diving | ...
	inPit: boolean, -- standing where DIG starts a throw
}

-- The slice's version: a slice at any other version has never been settled (a new profile, or one from before the
-- guide), so the "already has throws" rule runs once for it.
GuideMath.VERSION = 1

-- Brings a saved slice up to date. `all` and `firstThrow` are GameConfig.Guide.steps and .firstThrow. Returns true
-- when it changed something (the caller marks the profile dirty).
function GuideMath.settle(saved: Saved, dives: number, all: { string }, firstThrow: { string }): boolean
	local changed = false
	local done = saved.done
	if type(done) ~= "table" then
		done = {}
		saved.done = done
		changed = true
	end
	local set = done :: { [string]: boolean }
	if saved.v ~= GuideMath.VERSION then
		saved.v = GuideMath.VERSION
		changed = true
		if dives > 0 then
			for _, id in all do
				set[id] = true
			end
		end
	end
	if dives > 0 then
		for _, id in firstThrow do
			if set[id] ~= true then
				set[id] = true
				changed = true
			end
		end
	end
	return changed
end

-- The done steps as one string, in the order of `all` (unknown ids are left out).
function GuideMath.encode(done: { [string]: boolean }?, all: { string }): string
	local out = {}
	if done then
		for _, id in all do
			if done[id] == true then
				table.insert(out, id)
			end
		end
	end
	return table.concat(out, ",")
end

-- The attribute's string back into a set (anything not a string reads as nothing done).
function GuideMath.decode(text: any): { [string]: boolean }
	local set: { [string]: boolean } = {}
	if type(text) == "string" and text ~= "" then
		for _, id in string.split(text, ",") do
			if id ~= "" then
				set[id] = true
			end
		end
	end
	return set
end

-- The first steps (round 29's first_go, first_dig, first_throw and the silent first_catch).
function GuideMath.first(s: FirstInput): string?
	if not s.on or not s.ready then
		return nil
	end
	if s.dives > 0 or s.done.first_throw == true then
		return nil
	end
	if s.state == "Charging" then
		return "first_throw"
	elseif s.state == "Idle" then
		return if s.inPit then "first_dig" else "first_go"
	elseif s.state == "Starting" then
		return "first_dig" -- DIG was pressed; the bar comes with the server's reply (or Idle again after a refusal)
	end
	return "quiet" -- the show: the reveal is the reward
end

return GuideMath
