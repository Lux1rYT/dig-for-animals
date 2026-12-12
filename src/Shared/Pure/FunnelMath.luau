--!strict
-- Dig for Animals: Pure/FunnelMath
-- Install: ReplicatedStorage/Game/Pure/FunnelMath (ModuleScript)
--
-- The order rule of the first-session funnel (GameConfig.Funnel; S5, 2026-12-12). Roblox's onboarding funnel counts
-- step n as reaching every earlier step, so steps must go out in order for every player. The saved state
-- { step = the last step sent, seen = { [step name] = true } } holds a step that happened early (an upgrade before the
-- first animal is home) until every earlier one has happened. No services, no yields: specs call it directly.
-- Status: spec'd (tests/Funnel.spec.luau).

local FunnelMath = {}

export type Step = { name: string, events: { string } }
export type Saved = { step: number, seen: { [string]: boolean } }

-- The step an event reaches, or nil when no step listens for it.
function FunnelMath.stepOf(steps: { Step }, event: string): number?
	for i, step in steps do
		if table.find(step.events, event) then
			return i
		end
	end
	return nil
end

-- Repairs a damaged or empty slice in place. Returns true if it changed anything.
function FunnelMath.settle(saved: any, steps: { Step }): boolean
	local changed = false
	if type(saved.step) ~= "number" or saved.step ~= saved.step or saved.step < 0 then
		saved.step = 0
		changed = true
	end
	saved.step = math.min(math.floor(saved.step), #steps)
	if type(saved.seen) ~= "table" then
		saved.seen = {}
		changed = true
	end
	return changed
end

-- Notes `event` and returns the step numbers to send now, in order (often none), and whether `saved` changed. Steps
-- already sent are never sent again; a step whose earlier steps have not all happened waits in `seen`.
function FunnelMath.note(saved: Saved, steps: { Step }, event: string): ({ number }, boolean)
	local index = FunnelMath.stepOf(steps, event)
	local changed = false
	if index and index > saved.step and not saved.seen[steps[index].name] then
		saved.seen[steps[index].name] = true
		changed = true
	end
	local send: { number } = {}
	while saved.step < #steps and saved.seen[steps[saved.step + 1].name] do
		saved.step += 1
		saved.seen[steps[saved.step].name] = nil -- sent: only waiting steps stay in `seen`
		table.insert(send, saved.step)
	end
	return send, changed or #send > 0
end

return FunnelMath
