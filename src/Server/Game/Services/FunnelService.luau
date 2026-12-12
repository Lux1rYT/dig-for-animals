--!strict
-- Dig for Animals: FunnelService (server)
-- Install: ServerScriptService/Game/Services/FunnelService (ModuleScript)
--
-- The first-session funnel (S5, 2026-12-12; Max, 2026-12-11: "Yes, send it"). GameConfig.Funnel's steps go to
-- Creator Dashboard > Analytics > Funnels with AnalyticsService:LogOnboardingFunnelStepEvent(player, step, name),
-- strictly in order and once per player (Pure/FunnelMath). The "Funnel" save slice { step, seen } keeps the last step
-- sent and the steps that happened early, so a rejoin never sends a step twice and never skips one.
-- Events come from the game's own Funnel marks (Services/Funnel, listened to). An event that arrives before the
-- player's save has loaded waits until it has.
-- Roblox only takes these events from a published place: in Studio each step prints "[Onboarding] step n <name>".
-- No remote: the client sends nothing.
-- Status: run in Studio 2026-12-12 (a fresh profile in the v2 store): steps 1-4 printed in order on the first throw
-- (Joined, First throw, First animal caught, First animal home) and step 5 on a Backpack buy; the hold of an early
-- step is spec'd (tests/Funnel.spec.luau). Not run: sending from a published place (staging), steps 6 and 7 live.

local AnalyticsService = game:GetService("AnalyticsService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local Lib = ServerScriptService:WaitForChild("LihFolk") :: any
local GameShared = ReplicatedStorage:WaitForChild("Game")

local PlayerData = require(Lib.PlayerData)
local FunnelMath = require(GameShared:WaitForChild("Pure"):WaitForChild("FunnelMath"))
local Funnel = require(script.Parent.Funnel)

export type Config = { on: boolean, name: string, steps: { FunnelMath.Step } }

local FunnelService = {}

local cfg: Config? = nil
local pending: { [Player]: { string } } = {} -- events heard before the save loaded
local IS_STUDIO = RunService:IsStudio()

local function config(): Config
	return assert(cfg, "FunnelService: Init first")
end

local function send(player: Player, steps: { number })
	local c = config()
	for _, index in steps do
		local name = c.steps[index].name
		if IS_STUDIO then
			print(`[Onboarding] step {index} {name}`)
		else
			local ok, err = pcall(function()
				AnalyticsService:LogOnboardingFunnelStepEvent(player, index, name)
			end)
			if not ok then
				warn(`[Onboarding] step {index} not sent: {err}`)
			end
		end
	end
end

local function hear(player: Player, profile: any, event: string)
	local saved = profile.Data.Funnel
	local steps, changed = FunnelMath.note(saved, config().steps, event)
	if changed then
		PlayerData.MarkDirty(profile) -- a step sent, or one that came early now waiting in `seen`
	end
	if #steps > 0 then
		player:SetAttribute("FunnelStep", saved.step)
		send(player, steps)
	end
end

local function onEvent(player: Player, event: string)
	local profile = PlayerData.Get(player)
	if profile then
		hear(player, profile, event)
	else
		local list = pending[player] or {}
		pending[player] = list
		if #list < 32 then
			table.insert(list, event)
		end
	end
end

-- The step this player has reached (0 = none yet), for tests and DevTools.
function FunnelService.Step(player: Player): number
	local profile = PlayerData.Get(player)
	return if profile then profile.Data.Funnel.step else 0
end

function FunnelService.Init(newConfig: Config)
	assert(type(newConfig) == "table" and type(newConfig.steps) == "table" and #newConfig.steps > 0, "FunnelService: config.steps required")
	local names: { [string]: boolean } = {}
	local events: { [string]: boolean } = {}
	for i, step in newConfig.steps do
		assert(type(step.name) == "string" and step.name ~= "", `FunnelService: step {i} needs a name`)
		assert(not names[step.name], `FunnelService: step name {step.name} used twice`)
		names[step.name] = true
		assert(type(step.events) == "table" and #step.events > 0, `FunnelService: step {i} needs events`)
		for _, event in step.events do
			assert(not events[event], `FunnelService: event {event} reaches two steps`)
			events[event] = true
		end
	end
	cfg = newConfig

	PlayerData.RegisterSlice("Funnel", function()
		return { step = 0, seen = {} }
	end)

	if not newConfig.on then
		return
	end
	Funnel.listen(onEvent)
	PlayerData.Loaded:Connect(function(player: Player, profile: any)
		if FunnelMath.settle(profile.Data.Funnel, config().steps) then
			PlayerData.MarkDirty(profile)
		end
		player:SetAttribute("FunnelStep", profile.Data.Funnel.step)
		local list = pending[player]
		pending[player] = nil
		for _, event in list or {} do
			hear(player, profile, event)
		end
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		pending[player] = nil
	end)
end

return FunnelService
