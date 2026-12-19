--!strict
-- Dig for Animals: Sky (shared: server and client)
-- Install: ReplicatedStorage/Game/Sky (ModuleScript)
--
-- D2 (Max approved, 2026-12-02): the day's phase and the sky event at this moment, for the game and for the other
-- chats' pieces. Nothing is sent: every server and client works it out from server time (Pure/SkyClock,
-- Pure/SkyEvents, GameConfig.Sky and SkyEvents), so all servers show the same sky and the same event.
--   Sky.now()          server time used for the sky (Workspace:GetServerTimeNow() + the Studio test offset)
--   Sky.state(t?)      State (below)
--   Sky.eventAt(t?)    the running event or nil (what the roll uses)
--   Sky.Changed        Signal (state): fired on each phase change, event start and event end, once Sky.Start() runs
--   Sky.Start()        starts the watcher (the client's Main; a server may call it too)
-- State = {
--   t, day, phase ("Dawn" | "Day" | "Dusk" | "Night"), phaseInto (0..1), secondsLeft (in the phase), clockTime (0..24),
--   event = { id, name, mutation, boost, startsAt, endsAt, secondsLeft }?,      -- running now
--   nextEvent = { id, name, mutation, startsAt, secondsUntil },                 -- the next to start
-- }
-- The world chat's sky presets take (phase, phaseInto, event); the GUI chat's banner reads event and its seconds left
-- (the mutation's name and colour: GameConfig.Mutations). Test offset: the ReplicatedStorage attribute SkyOffset
-- (seconds), set only by the Studio DevTools ("SkyOffset", "SkyEvent").
-- 2026-12-19 (sky events option B, Max via the master): each server runs its own events. Sky.events() is GameConfig.SkyEvents
-- with this server's phase and seed: the server picks them at random the first time it is asked (in Play only) and puts
-- them on ReplicatedStorage (attributes SkyEventPhase and SkyEventSeed); its clients read the same two attributes, so the
-- roll, the Odds panel, the HUD and the banner all agree. Pure/SkyEvents runs one slot in GameConfig.SkyEvents.every.
--   Sky.events()       this server's schedule (pass it to Pure/SkyEvents, as DevTools does)
-- Status: reviewed, not run.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local GameShared = ReplicatedStorage:WaitForChild("Game")
local GameConfig = require(GameShared:WaitForChild("GameConfig")) :: any
local SkyClock = require(GameShared:WaitForChild("Pure"):WaitForChild("SkyClock"))
local SkyEvents = require(GameShared:WaitForChild("Pure"):WaitForChild("SkyEvents"))
local Signal = require(ReplicatedStorage:WaitForChild("LihFolk"):WaitForChild("Signal"))

local S, E = GameConfig.Sky, GameConfig.SkyEvents
local PHASE_ATTR, SEED_ATTR = "SkyEventPhase", "SkyEventSeed"

local Sky = {}
Sky.Changed = Signal.new()

-- This server's copy of GameConfig.SkyEvents (one table per phase and seed, so Pure/SkyEvents' cached chain is kept).
local mine: any = nil
local mineKey = ""

function Sky.events(): any
	local phase = ReplicatedStorage:GetAttribute(PHASE_ATTR)
	local seed = ReplicatedStorage:GetAttribute(SEED_ATTR)
	if RunService:IsServer() and RunService:IsRunning() and (type(phase) ~= "number" or type(seed) ~= "number") then
		-- the first ask on a running server picks them (never in Edit, where the attributes would be saved in the place)
		local rng = Random.new()
		phase = rng:NextInteger(0, (E.every or 1) - 1)
		seed = rng:NextInteger(1, 1000000000)
		ReplicatedStorage:SetAttribute(PHASE_ATTR, phase)
		ReplicatedStorage:SetAttribute(SEED_ATTR, seed)
	end
	-- a client that has not got them yet (or Edit) uses the config's own until they arrive; Sky.Start sees the change
	local p = if type(phase) == "number" then phase else 0
	local s = if type(seed) == "number" then seed else E.seed
	local key = `{p}|{s}`
	if key ~= mineKey then
		local copy = table.clone(E)
		copy.phase, copy.seed = p, s
		mine, mineKey = copy, key
	end
	return mine
end

function Sky.now(): number
	local offset = ReplicatedStorage:GetAttribute("SkyOffset")
	return Workspace:GetServerTimeNow() + (if type(offset) == "number" and offset == offset then offset else 0)
end

function Sky.eventAt(t: number?): SkyEvents.Running?
	return SkyEvents.eventAt(S, Sky.events(), t or Sky.now())
end

function Sky.state(t: number?): { [string]: any }
	local now = t or Sky.now()
	local m = SkyClock.at(S, now)
	local mineNow = Sky.events()
	local ev = SkyEvents.eventAt(S, mineNow, now)
	local nx = SkyEvents.nextAt(S, mineNow, now)
	return {
		t = now,
		day = m.day,
		phase = m.phase,
		phaseInto = m.phaseInto,
		secondsLeft = m.phaseLeft,
		clockTime = m.clockTime,
		event = if ev
			then { id = ev.id, name = ev.name, mutation = ev.mutation, boost = ev.boost, startsAt = ev.startsAt, endsAt = ev.endsAt, secondsLeft = math.max(ev.endsAt - now, 0) }
			else nil,
		nextEvent = { id = nx.id, name = nx.name, mutation = nx.mutation, startsAt = nx.startsAt, secondsUntil = math.max(nx.startsAt - now, 0) },
	}
end

local started = false
function Sky.Start()
	if started then
		return
	end
	started = true
	local lastPhase, lastEvent = "", ""
	local acc = 0
	RunService.Heartbeat:Connect(function(dt: number)
		acc += dt
		if acc < 0.25 then
			return
		end
		acc = 0
		local state = Sky.state()
		local eventId = if state.event then state.event.id .. state.event.startsAt else ""
		if state.phase ~= lastPhase or eventId ~= lastEvent then
			lastPhase, lastEvent = state.phase, eventId
			Sky.Changed:Fire(state)
		end
	end)
end

return Sky
