--!strict
-- Dig for Animals: Funnel
-- Install: ServerScriptService/Game/Services/Funnel (ModuleScript)
--
-- Server-side onboarding timestamps, measured from the moment a player is
-- first placed on their plot. Each event is recorded once per session and
-- mirrored as a player attribute (Funnel_<event>, seconds). Phase 1 uses it to
-- check "three animals banked inside 60 seconds"; Phase 5 feeds it to analytics.
-- Status: run in Studio (Phase 1).

local Players = game:GetService("Players")

local Funnel = {}

local startedAt: { [Player]: number } = {}
local marks: { [Player]: { [string]: number } } = {}

function Funnel.start(player: Player)
	if startedAt[player] then
		return
	end
	startedAt[player] = os.clock()
	marks[player] = {}
	player:SetAttribute("Funnel_spawn", 0)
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
