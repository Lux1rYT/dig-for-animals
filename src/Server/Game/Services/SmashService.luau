--!strict
-- Dig for Animals: SmashService
-- Install: ServerScriptService/Game/Services/SmashService (ModuleScript)
--
-- Boulder Smash: Dig Power training at the player's own station (Max,
-- 2026-11-26: hold E and it auto-smashes until you press stop; upgrade the
-- boulder for more Dig Power per smash).
--   * The client sends intent only: Smash.Start (after holding the action
--     input for Smash.holdToStartSeconds) and Smash.Stop. The SERVER then
--     smashes on its own clock, hitsPerSecond times a second, with nothing
--     held (SmashMath.nextHit: a hitch drops the backlog, never pays a burst).
--   * Every smash checks, by the server's own view: the profile is loaded, the
--     player is not diving, and they are at their OWN station (within
--     siteRadius across the ground, inside a height band, so standing on top of
--     a big boulder counts). Away for leaveGraceSeconds stops the session (a
--     jump never does); dying, diving or leaving stops it too.
--   * Presence: with no start tap, purchase or step of presenceMoveStuds for
--     presenceSeconds it pauses until a tap (Smash.Start doubles as KEEP GOING);
--     it warns (SmashState "Warn") for the last presenceWarnSeconds first. Nothing
--     fakes input: Roblox's own ~20-minute idle disconnect stays the outer limit.
--   * Each smash adds the bought boulder's perSmash (GearService "Boulder");
--     every hitsToCrack-th smash counts crackMultiplier times. The crack count
--     and the smash clock survive Stop/Start, so toggling can never add a smash
--     or farm a crack.
--   * Dig Power lives in the Dig slice (DiveService), which this service only
--     adds to. Only Dig Power opens layers (decision Q18).
-- Remotes: Smash.Start(), Smash.Stop()
-- Push:    Smash.Stopped(reason, hits, gained)   to the owner only
-- Attributes: SmashState ("Off" | "On" | "Warn" | "Paused"), SmashCracks (cracks this session on the server)
-- Status: run in Studio (2026-11-26, from a client): start, 4 smashes a second, cracks, Stop, walking away, the TooFar and Diving refusals, the warning at 570 s and pause at 600 s, KEEP GOING.
-- The ActivityService.Action hooks (Smash.Start, KEEP GOING, Smash.Stop with a session; 2026-12-02): reviewed, not run.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared = ReplicatedStorage:WaitForChild("LihFolk")
local GameShared = ReplicatedStorage:WaitForChild("Game")
local Lib = ServerScriptService:WaitForChild("LihFolk") :: any

local Net = require(Shared:WaitForChild("Net"))
local SmashMath = require(GameShared:WaitForChild("Pure"):WaitForChild("SmashMath"))
local PlayerData = require(Lib.PlayerData)
local PlotService = require(script.Parent.PlotService)
local DiveService = require(script.Parent.DiveService)
local GearService = require(script.Parent.GearService)
local Funnel = require(script.Parent.Funnel)
local ActivityService = require(script.Parent.ActivityService)

export type Config = { smash: any, dig: any, rates: any }

type Session = {
	state: string, -- "On" | "Warn" | "Paused"
	presenceUntil: number, -- os.clock()
	anchor: Vector3?, -- where the player stood when presence was last refreshed
	awaySince: number?, -- os.clock() when they left the station radius
	hits: number,
	gained: number,
}

-- Multiplies Dig Power per smash: the bought training step (round 24, TrainingService) x the rebirth multiplier when
-- Rebirth.boostsSmash. Main sets it once those services exist; until then every smash counts x1.
local gainMultiplier: (Player) -> number = function(_player: Player): number
	return 1
end

local SmashService = {}

local cfg: Config? = nil
local stoppedPush: Net.Push? = nil
local sessions: { [Player]: Session } = {}
local nextAt: { [Player]: number } = {} -- survives Stop/Start
local cracks: { [Player]: number } = {} -- survives Stop/Start
local lastWarn: { [Player]: number } = {}

local function config(): Config
	assert(cfg, "SmashService.Init has not run")
	return cfg :: Config
end

local function rootOf(player: Player): BasePart?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

local function alive(player: Player): boolean
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	return humanoid ~= nil and humanoid.Health > 0
end

-- At the player's OWN station, by the server's view of their position: alive, within siteRadius across the
-- ground and inside the height band (SmashMath.atStation), so standing on top of a big boulder still counts.
-- `pad` is nil while the plot has no Boulder Smash site (the new world has none until S2's PlotBoulder marker).
local function atStation(player: Player, pad: Vector3?): boolean
	local root = rootOf(player)
	if not pad or not root or not alive(player) then
		return false
	end
	local smash = config().smash
	return SmashMath.atStation(root.Position - pad, smash.siteRadius, smash)
end

local function setState(player: Player, session: Session, state: string)
	session.state = state
	if player:GetAttribute("SmashState") ~= state then
		player:SetAttribute("SmashState", state)
	end
end

local function stop(player: Player, reason: string)
	local session = sessions[player]
	if not session then
		return
	end
	sessions[player] = nil
	if player.Parent == Players then
		player:SetAttribute("SmashState", "Off")
		if stoppedPush then
			stoppedPush:Fire(player, reason, session.hits, session.gained)
		end
	end
end

-- One due tick of one player's session: the checks, then at most one smash.
local function step(player: Player, session: Session, now: number)
	local c = config()
	local smash = c.smash
	if player.Parent ~= Players or not PlayerData.Get(player) then
		stop(player, "Gone")
		return
	end
	if DiveService.IsDiving(player) then
		stop(player, "Diving")
		return
	end
	local plot = PlotService.Get(player)
	if not plot then
		stop(player, "Gone")
		return
	end
	if not atStation(player, plot.smash) then
		local since = session.awaySince or now
		session.awaySince = since
		if now - since >= smash.leaveGraceSeconds then
			stop(player, if alive(player) then "Left" else "Gone")
		end
		return -- no smash while away
	end
	session.awaySince = nil
	-- Presence: a step of presenceMoveStuds counts as being there.
	local root = rootOf(player)
	if root then
		local anchor = session.anchor
		if not anchor or (root.Position - anchor).Magnitude >= smash.presenceMoveStuds then
			session.anchor = root.Position
			session.presenceUntil = now + smash.presenceSeconds
		end
	end
	if session.state == "Paused" then
		return -- only a tap (Smash.Start) resumes
	end
	if now >= session.presenceUntil then
		setState(player, session, "Paused")
		return
	end
	setState(player, session, if now >= session.presenceUntil - smash.presenceWarnSeconds then "Warn" else "On")
	if DiveService.GetPower(player) >= c.dig.maxPower then
		stop(player, "Max")
		return
	end
	-- One smash with the bought boulder; every hitsToCrack-th one is a crack.
	local tier = GearService.Tier(player, "Boulder")
	local count = (cracks[player] or 0) + 1
	cracks[player] = count
	local crack = count % smash.hitsToCrack == 0
	local gain = SmashMath.gain(smash.boulders[tier].perSmash, gainMultiplier(player), crack, smash)
	if crack then
		-- Before AddPower, so the client sees the crack before the Dig Power it brings.
		player:SetAttribute("SmashCracks", (player:GetAttribute("SmashCracks") or 0) + 1)
	end
	DiveService.AddPower(player, gain)
	session.hits += 1
	session.gained += gain
	Funnel.mark(player, "first_smash")
end

local function start(player: Player): Net.Result
	local c = config()
	if not PlayerData.Get(player) then
		return Net.fail("NotReady")
	end
	if DiveService.IsDiving(player) then
		return Net.fail("Diving")
	end
	local plot = PlotService.Get(player)
	if not plot or not atStation(player, plot.smash) then
		return Net.fail("TooFar")
	end
	-- Checks passed; nothing below yields.
	local now = os.clock()
	local root = rootOf(player)
	local session = sessions[player]
	if session then
		-- KEEP GOING (or a repeated start): refresh presence and smash on.
		session.anchor = if root then root.Position else nil
		session.presenceUntil = now + c.smash.presenceSeconds
		session.awaySince = nil
		setState(player, session, "On")
		ActivityService.Action(player, "smash")
		return Net.ok({ state = "On" })
	end
	local fresh: Session = {
		state = "Off",
		presenceUntil = now + c.smash.presenceSeconds,
		anchor = if root then root.Position else nil,
		awaySince = nil,
		hits = 0,
		gained = 0,
	}
	sessions[player] = fresh
	nextAt[player] = math.max(nextAt[player] or 0, now)
	setState(player, fresh, "On")
	ActivityService.Action(player, "smash")
	return Net.ok({ state = "On" })
end

function SmashService.SetGainMultiplier(fn: (Player) -> number)
	gainMultiplier = fn
end

-- True while the player has a smashing session (on, warning or paused).
function SmashService.IsSmashing(player: Player): boolean
	return sessions[player] ~= nil
end

-- Republishes the smash state (after a rebirth or a DevTools change).
function SmashService.Refresh(player: Player)
	local session = sessions[player]
	player:SetAttribute("SmashState", if session then session.state else "Off")
end

function SmashService.Init(newConfig: Config)
	assert(cfg == nil, "SmashService.Init called twice")
	SmashMath.validate(newConfig.smash)
	-- The old check that the station kept clear of the dig site is gone with the greybox map (S1, 2026-12-02): dives
	-- start in the pit, and the boulder's site in each plot comes in S2.
	assert(newConfig.dig.maxPower > 0, "SmashService: Dig.maxPower must be above 0")
	cfg = newConfig

	stoppedPush = Net.Push("Smash.Stopped")
	Net.Handle("Smash.Start", {
		rate = newConfig.rates.SmashStart,
		args = {},
		handler = start,
	})
	Net.Handle("Smash.Stop", {
		rate = newConfig.rates.SmashStop,
		args = {},
		handler = function(player: Player): Net.Result
			local had = sessions[player] ~= nil
			stop(player, "Stopped")
			if had then
				ActivityService.Action(player, "smash")
			end
			return Net.ok(nil)
		end,
	})

	-- The server's smash clock: one Heartbeat walks the sessions (at most one smash per player per frame).
	RunService.Heartbeat:Connect(function()
		local now = os.clock()
		local interval = 1 / config().smash.hitsPerSecond
		for player, session in sessions do
			local due, after = SmashMath.nextHit(nextAt[player] or now, now, interval)
			if due then
				nextAt[player] = after
				local ok, err = pcall(step, player, session, now)
				if not ok then
					stop(player, "Error")
					if now - (lastWarn[player] or -math.huge) >= 30 then
						lastWarn[player] = now
						warn(`[SmashService] smashing stopped for {player.Name}: {err}`)
					end
				end
			end
		end
	end)

	-- A purchase counts as being there (it does not resume a pause).
	GearService.Upgraded:Connect(function(player: Player)
		local session = sessions[player]
		if session then
			session.presenceUntil = os.clock() + config().smash.presenceSeconds
		end
	end)
	PlayerData.Loaded:Connect(function(player: Player)
		player:SetAttribute("SmashState", "Off")
		player:SetAttribute("SmashCracks", 0)
	end)
	PlayerData.Releasing:Connect(function(player: Player)
		sessions[player] = nil
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		sessions[player] = nil
		nextAt[player] = nil
		cracks[player] = nil
		lastWarn[player] = nil
	end)
end

return SmashService
