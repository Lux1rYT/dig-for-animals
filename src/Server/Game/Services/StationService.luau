--!strict
-- Dig for Animals: StationService
-- Install: ServerScriptService/Game/Services/StationService (ModuleScript)
--
-- The hub's 12 stations (phase S2, 2026-12-05). The world has two prompt pads per station (tag StationPrompt,
-- attribute StationId: Index, Sell1..3, Gear, Codes, Upgrade, Leaderboards, Pets, Event, Spare, Rebirth). The server
-- puts a ProximityPrompt on each pad (GameConfig.Stations.open; no prompt at Leaderboards: the boards are the station);
-- the client opens the panel when its own prompt fires (StationController). Opening a panel needs no server check:
-- every action inside one is checked by its own remote.
-- The one station rule the server enforces: selling happens at a Sell stand (decision 8). AtSell(player) is true when
-- the server sees the player's living character within Stations.sellRange of a Sell pad.
-- Remotes: none. Prompts are Roblox ProximityPrompts (attribute Station = the StationId).
-- Status: run in Studio 2026-12-05 (S2 play test, play solo): 22 prompts on the 24 pads (none at Leaderboards), 6 Sell
-- pads; AtSell refuses a sale away from a stand.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local GameConfig = require(ReplicatedStorage:WaitForChild("Game"):WaitForChild("GameConfig")) :: any
local PlotService = require(script.Parent.PlotService)

local StationService = {}

local sellPads: { Vector3 } = {}
local started = false

local function addPrompt(pad: BasePart, id: string, spec: { text: string, object: string })
	if pad:FindFirstChild("StationPrompt") then
		return
	end
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "StationPrompt"
	prompt.ActionText = spec.text
	prompt.ObjectText = spec.object
	prompt.KeyboardKeyCode = Enum.KeyCode.F
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = GameConfig.Stations.reach
	prompt.RequiresLineOfSight = false
	prompt:SetAttribute("Station", id)
	prompt.Parent = pad
end

function StationService.Init()
	assert(not started, "StationService.Init called twice")
	started = true
	local S = GameConfig.Stations
	local prompts, missing = 0, {}
	for _, pad in CollectionService:GetTagged("StationPrompt") do
		-- the world kit keeps templates outside Workspace: only the built world's pads count
		if pad:IsA("BasePart") and pad:IsDescendantOf(Workspace) then
			local id = pad:GetAttribute("StationId")
			if type(id) == "string" then
				if string.match(id, "^Sell%d*$") then
					table.insert(sellPads, pad.Position)
				end
				local spec = S.open[id]
				if spec then
					addPrompt(pad, id, spec)
					prompts += 1
				elseif id ~= "Leaderboards" then
					missing[id] = true
				end
			end
		end
	end
	for id in missing do
		warn(`[StationService] no GameConfig.Stations.open entry for station {id}: it gets no prompt`)
	end
	if #sellPads == 0 then
		warn("[StationService] the world has no Sell pads: with Stations.sellAtStandsOnly nothing can be sold")
	end
	print(`[StationService] {prompts} station prompts, {#sellPads} Sell pads`)
end

-- True when the server sees this player standing at a Sell stand.
function StationService.AtSell(player: Player): boolean
	local range = GameConfig.Stations.sellRange
	for _, at in sellPads do
		if PlotService.IsNear(player, at, range) then
			return true
		end
	end
	return false
end

return StationService
