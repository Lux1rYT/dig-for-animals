--!strict
-- Dig for Animals: Funnel
-- Install: ServerScriptService/Game/Services/Funnel (ModuleScript)
--
-- Server-side onboarding timestamps, measured from the moment a player is
-- first placed on their plot. Each event is recorded once per session and
-- mirrored as a player attribute (Funnel_<event>, seconds). Phase 1 uses it to
-- check "three animals banked inside 60 seconds"; Phase 5 feeds it to analytics.
-- S5 (2026-12-12): listeners (FunnelService, the first-session funnel) hear "spawn" at the first placement and every
-- event the first time it is marked in a session. Listeners must not yield.
-- Status: run in Studio (Phase 1); the listeners run in Studio 2026-12-12 (FunnelService).

local Players = game:GetService("Players")

local Funnel = {}

local startedAt: { [Player]: number } = {}
local marks: { [Player]: { [string]: number } } = {}
local listeners: { (Player, string) -> () } = {}

local function tell(player: Player, event: string)
	for _, fn in listeners do
		local ok, err = pcall(fn, player, event)
		if not ok then
			warn(`[Funnel] a listener failed on {event}: {err}`)
		end
	end
end

-- Calls fn(player, event) for "spawn" and for each first mark of an event in a session.
function Funnel.listen(fn: (Player, string) -> ())
	table.insert(listeners, fn)
end

function Funnel.start(player: Player)
	if startedAt[player] then
		return
	end
	startedAt[player] = os.clock()
	marks[player] = {}
	player:SetAttribute("Funnel_spawn", 0)
	tell(player, "spawn")
end

-- Records `event` the first time it happens. Returns the seconds since spawn.
function Funnel.mark(player: Player, event: string): number?
	local t0 = startedAt[player]
	local list = marks[player]
	if not t0 or not list or list[event] then
		return nil
	end
	local t = math.floor((os.clock() - t0) * 100 + 0.5) / 100
	list[event] = t
	player:SetAttribute("Funnel_" .. event, t)
	print(`[Funnel] {event} at {t} s`)
	tell(player, event)
	return t
end

function Funnel.get(player: Player): { [string]: number }
	return marks[player] or {}
end

Players.PlayerRemoving:Connect(function(player: Player)
	startedAt[player] = nil
	marks[player] = nil
end)

return Funnel
