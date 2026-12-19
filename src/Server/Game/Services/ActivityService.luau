--!strict
-- Dig for Animals: ActivityService
-- Install: ServerScriptService/Game/Services/ActivityService (ModuleScript)
--
-- Counts active play time for the "active minutes" leaderboard (Max, 2026-12-02: the boards rank lifetime coins
-- earned, active play minutes and animals dug up). Server only, from what the server accepted (vault: AFK Detection
-- Idle Kicks and AFK Reward Rules):
--   * a play action opens a window of windowSeconds: ActivityService.Action, called by the services where they
--     accept a request (a dive, a dig swing that moves the digger, surfacing, a coax, a tap, a skip, a release, an
--     overflow choice, a snack, an upgrade, a rebirth, smash start or stop), and a shop purchase (Currency.Changed
--     with a "shop:" reason);
--   * helpers keep an open window open up to helperMaxSeconds after the last action but never open one: auto-smash
--     running (the SmashState attribute "On" or "Warn") and walking moveStuds across the ground in one tick;
--   * smash taps on their own stop opening the window after smashOnlyMaxSeconds with no other action;
--   * at most dailyCapMinutes count per UTC day.
-- The rule is ActivityMath (pure, with specs); the numbers are GameConfig.ActiveTime. Saved in the profile slice
-- "Play" { ActiveSeconds, Day, DaySeconds } (a new slice: old saves get it from PlayerData's reconcile, no migration).
-- The player list (Max, 2026-12-18; the GUI chat's art/ui/offline/WIRING.md): after Currency's Coins, two more
-- leaderstats, Rebirths (follows the Rebirths attribute) and Time (ActivityMath.playtime of Play.ActiveSeconds, set
-- each tick). The list sorts by its first column, so Coins stays the sort key. Time shows the capped active time
-- (dailyCapMinutes a day), the same number the Dig Cup board uses; an uncapped total would be a new Play field.
-- Status of the list stats: reviewed, not run.
-- Status: run in Studio 2026-12-02 (local test place, one player): idle from join counts 0; after one accepted action
-- (Gear.EquipSnack) 5 s a tick; the window closed at 120 s; a steady walk then counted inside the helper limit, a
-- hop back and forth to the same spot did not. Not run: the leave path (the last tick on Releasing), the daily cap
-- and the smash rules in play (their rules pass the specs), saving (an unpublished place saves nothing).

local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")

local Lib = ServerScriptService:WaitForChild("LihFolk") :: any
local PlayerData = require(Lib.PlayerData)
local Currency = require(Lib.Currency)
local ActivityMath = require(game:GetService("ReplicatedStorage"):WaitForChild("Game"):WaitForChild("Pure"):WaitForChild("ActivityMath"))

local ActivityService = {}

local cfg: ActivityMath.Config? = nil
local states: { [Player]: ActivityMath.State } = {}
local lastTick: { [Player]: number } = {}
local lastPos: { [Player]: Vector3 } = {}
local listTime: { [Player]: StringValue } = {} -- the player list's Time value

-- A play action the server has just accepted (see the header for the kinds). Cheap; safe before a profile loads.
function ActivityService.Action(player: Player, kind: string)
	local c = cfg
	local state = states[player]
	if c and state then
		ActivityMath.action(state, kind, os.clock(), c)
	end
end

-- Whether a helper shows the player is still there this tick. Reads and updates the ground position: call once a tick.
local function helperNow(player: Player, c: ActivityMath.Config): boolean
	local smash = player:GetAttribute("SmashState")
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local moved = false
	if root and root:IsA("BasePart") then
		local before = lastPos[player]
		lastPos[player] = root.Position
		moved = before ~= nil and ActivityMath.groundDistance(root.Position, before) >= c.moveStuds
	end
	return smash == "On" or smash == "Warn" or moved
end

-- Adds the time since this player's last tick to the given profile, if it counts.
local function accrue(player: Player, profile: any, now: number, helper: boolean)
	local c = cfg
	local state = states[player]
	local last = lastTick[player]
	lastTick[player] = now
	if not c or not state or not last then
		return
	end
	local play = profile.Data.Play
	if type(play) ~= "table" then
		return
	end
	local day = ActivityMath.dayIndex(os.time())
	if play.Day ~= day then
		play.Day = day
		play.DaySeconds = 0
	end
	local add = ActivityMath.stepSeconds(now - last, ActivityMath.isActive(state, now, helper, c), play.DaySeconds, c)
	if add > 0 then
		play.ActiveSeconds += add
		play.DaySeconds += add
		PlayerData.MarkDirty(profile)
	end
end

local function forget(player: Player)
	states[player], lastTick[player], lastPos[player], listTime[player] = nil, nil, nil, nil
end

-- The player list's Rebirths and Time, after Currency's Coins (Currency makes leaderstats when the profile loads).
local function addListStats(player: Player, profile: any)
	local folder = player:WaitForChild("leaderstats", 10)
	if not folder or not player.Parent then
		return
	end
	local rebirths = Instance.new("IntValue")
	rebirths.Name = "Rebirths"
	rebirths.Value = profile.Data.Rebirth and profile.Data.Rebirth.Count or 0
	rebirths.Parent = folder
	player:GetAttributeChangedSignal("Rebirths"):Connect(function()
		local n = player:GetAttribute("Rebirths")
		rebirths.Value = if type(n) == "number" then n else 0
	end)
	local time = Instance.new("StringValue")
	time.Name = "Time"
	time.Value = ActivityMath.playtime(if type(profile.Data.Play) == "table" then profile.Data.Play.ActiveSeconds or 0 else 0)
	time.Parent = folder
	if states[player] then
		listTime[player] = time
	end
end

function ActivityService.Init(newConfig: ActivityMath.Config)
	assert(cfg == nil, "ActivityService.Init called twice")
	ActivityMath.validate(newConfig)
	cfg = newConfig

	PlayerData.RegisterSlice("Play", function()
		return { ActiveSeconds = 0, Day = 0, DaySeconds = 0 }
	end)
	PlayerData.Loaded:Connect(function(player: Player, profile: any)
		local now = os.clock()
		states[player] = ActivityMath.newState(now)
		lastTick[player] = now
		task.spawn(addListStats, player, profile)
	end)
	-- The last part of a session goes onto the released profile (PlayerData.Get is nil by now). Release hooks, such as
	-- the leaderboard's final write, run after these handlers, so they see it.
	PlayerData.Releasing:Connect(function(player: Player, profile: any)
		if states[player] then
			accrue(player, profile, os.clock(), false)
		end
		forget(player)
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		task.delay(10, function()
			forget(player) -- in case the profile never loaded
		end)
	end)
	-- A shop purchase is a play action (Shop spends with the reason "shop:<item>").
	Currency.Changed:Connect(function(player: Player, _name: string, _balance: number, _delta: number, reason: any)
		if type(reason) == "string" and string.sub(reason, 1, 5) == "shop:" then
			ActivityService.Action(player, "buy")
		end
	end)

	task.spawn(function()
		while true do
			task.wait(newConfig.tickSeconds)
			local now = os.clock()
			for player in states do
				local profile = PlayerData.Get(player)
				if profile then
					accrue(player, profile, now, helperNow(player, newConfig))
					local time = listTime[player]
					if time and type(profile.Data.Play) == "table" then
						local text = ActivityMath.playtime(profile.Data.Play.ActiveSeconds or 0)
						if time.Value ~= text then
							time.Value = text
						end
					end
				end
			end
		end
	end)
end

return ActivityService
