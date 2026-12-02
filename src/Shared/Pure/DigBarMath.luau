--!strict
-- Dig for Animals: DigBarMath (pure)
-- Install: ReplicatedStorage/Game/Pure/DigBarMath (ModuleScript)
--
-- The dig bar's rules (round 15; Max, 2026-12-02). The marker's height t seconds after it starts moving is
--   h(t) = (1 - cos(2 pi t / swing)) / 2        (0 at the bottom, 1 at the top; Gui/DigCharge draws the same curve)
-- The press's zone is the last one whose `from` <= h; the zone gives a head start in studs (GameConfig.DigBar).
-- The server judges: the client reports how long after the marker started it pressed; the server only accepts a
-- time inside [heard - latency, heard], where `heard` is how long after the marker could have started the press
-- arrived. Outside that it uses the nearest end. NaN or a missing report counts as `heard`.
-- Status: run in Studio 2026-12-02 (specs, and live presses judged PERFECT and GOOD).

local DigBarMath = {}

export type Zone = { id: string, from: number, headStart: number }
export type Config = { swingSeconds: number, startDelay: number, latencySeconds: number, zones: { Zone } }

function DigBarMath.heightAt(swing: number, t: number): number
	if t <= 0 then
		return 0
	end
	return (1 - math.cos(2 * math.pi * t / swing)) / 2
end

function DigBarMath.zoneAt(zones: { Zone }, h: number): Zone
	local pick = zones[1]
	for _, zone in zones do
		if h >= zone.from then
			pick = zone
		end
	end
	return pick
end

-- The press time the server accepts: `reported` (seconds after the marker started, from the client) clamped into
-- [heard - latency, heard]; `heard` = seconds from the server's start reply to the press arriving, minus startDelay.
function DigBarMath.acceptedTime(cfg: Config, reported: any, sinceReply: number): number
	local heard = math.max(sinceReply - cfg.startDelay, 0)
	if type(reported) ~= "number" or reported ~= reported then
		return heard
	end
	return math.clamp(reported, math.max(heard - cfg.latencySeconds, 0), heard)
end

-- The judged result of a press: its zone and head start in studs.
function DigBarMath.judge(cfg: Config, reported: any, sinceReply: number): (Zone, number, number)
	local t = DigBarMath.acceptedTime(cfg, reported, sinceReply)
	local h = DigBarMath.heightAt(cfg.swingSeconds, t)
	local zone = DigBarMath.zoneAt(cfg.zones, h)
	return zone, zone.headStart, h
end

-- Where a dig starts in its target biome (from..to, in studs) after a head start: never past the biome's floor, and
-- clear of the dens' margin above it (Max's rule: a head start never goes past the target biome's floor).
function DigBarMath.startDepth(from: number, to: number, headStart: number, denMargin: number): number
	if headStart <= 0 then
		return from
	end
	return math.max(from, math.min(from + headStart, to - denMargin - 1))
end

-- The weakest zone (BAD): what a strike nobody pressed gets, whatever the clock says (the server's time-out).
function DigBarMath.worst(cfg: Config): Zone
	return cfg.zones[1]
end

-- Errors with a clear message unless the dig bar's config is usable.
function DigBarMath.validate(cfg: Config)
	assert(cfg.swingSeconds > 0 and cfg.startDelay >= 0 and cfg.latencySeconds >= 0, "DigBar: swingSeconds > 0, startDelay and latencySeconds >= 0")
	assert(#cfg.zones >= 1 and cfg.zones[1].from == 0, "DigBar: the first zone must start at 0")
	for i, zone in cfg.zones do
		assert(type(zone.headStart) == "number" and zone.headStart >= 0, `DigBar.zones[{i}]: headStart must be >= 0`)
		if i > 1 then
			assert(zone.from > cfg.zones[i - 1].from and zone.from <= 1, `DigBar.zones[{i}]: 'from' must rise and stay <= 1`)
		end
	end
end

return DigBarMath
