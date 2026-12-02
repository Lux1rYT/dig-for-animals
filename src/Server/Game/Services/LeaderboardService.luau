--!strict
-- Dig for Animals: LeaderboardService
-- Install: ServerScriptService/Game/Services/LeaderboardService (ModuleScript)
--
-- The three global boards on the Dig Cup stand (Max, 2026-12-02: "Yes, those three"): lifetime coins earned
-- (Currency Earned.Coins), animals dug up (Dig.Animals) and active play minutes (ActivityService's
-- Play.ActiveSeconds, in whole minutes). Wires them into the LihFolk Leaderboard module: all-time boards, written
-- "never lower" (every value only rises). It also publishes each player's own values as the attributes
-- LB_<boardId>, for the boards' "your place" line when the player is not among the rows read. Store names, row
-- count and intervals: GameConfig.Leaderboards. Leaderboard.Init registers a profile slice, so Init runs before
-- PlayerData.Start.
-- Status: run in Studio 2026-12-02 (local test place): the three boards start, the LB_ attributes follow the
-- profile (1150 earned coins, 2 active minutes), and the write and read loops run every 120 s. Not run: real
-- DataStore writes and reads (an unpublished place refuses them, as expected), ranking with several players.

local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")

local Lib = ServerScriptService:WaitForChild("LihFolk") :: any
local PlayerData = require(Lib.PlayerData)
local Leaderboard = require(Lib.Leaderboard)
local ActivityMath = require(game:GetService("ReplicatedStorage"):WaitForChild("Game"):WaitForChild("Pure"):WaitForChild("ActivityMath"))

local LeaderboardService = {}

local COINS = "Coins"

-- Each board's value, read from the GIVEN profile (the final write on leave runs on a released profile).
local SOURCES: { [string]: (Player, any) -> number } = {
	CoinsEarned = function(_player: Player, profile: any): number
		local earned = profile.Data.Currency and profile.Data.Currency.Earned
		return if earned then earned[COINS] or 0 else 0
	end,
	AnimalsDug = function(_player: Player, profile: any): number
		return if profile.Data.Dig then profile.Data.Dig.Animals or 0 else 0
	end,
	ActiveMinutes = function(_player: Player, profile: any): number
		return if profile.Data.Play then ActivityMath.minutes(profile.Data.Play.ActiveSeconds or 0) else 0
	end,
}

local started = false

function LeaderboardService.Init(c: any)
	assert(not started, "LeaderboardService.Init called twice")
	started = true
	local boards = {}
	for _, b in c.boards do
		local source = SOURCES[b.id]
		assert(source, `LeaderboardService: no source for the board {b.id}`)
		boards[b.id] = { storeName = b.storeName, period = "all", source = source, topN = c.topN }
	end
	Leaderboard.Init({ boards = boards, writeSeconds = c.writeSeconds, refreshSeconds = c.refreshSeconds })

	-- Each player's own values, for the "your place" line (display only; the boards read the profile themselves).
	task.spawn(function()
		while true do
			for _, player in Players:GetPlayers() do
				local profile = PlayerData.Get(player)
				if profile then
					for _, b in c.boards do
						local ok, value = pcall(SOURCES[b.id], player, profile)
						if ok and type(value) == "number" and value == value then
							player:SetAttribute("LB_" .. b.id, math.floor(value))
						end
					end
				end
			end
			task.wait(c.ownValueSeconds)
		end
	end)
end

return LeaderboardService
