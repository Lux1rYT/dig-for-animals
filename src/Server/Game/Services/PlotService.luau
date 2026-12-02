--!strict
-- Dig for Animals: PlotService
-- Install: ServerScriptService/Game/Services/PlotService (ModuleScript)
--
-- One plot per player: the world's fenced plots round the hub (WorldMap.Plots, S1 of the game scripting plan). A plot
-- is given on joining, with no claim step (Max, 2026-12-02: phone first), and freed when the player leaves; a server
-- holds as many players as there are plots (MaxPlayers is a game setting). Characters spawn on their plot's spawn pad,
-- facing the pit. The owner sign shows the owner's name ("Unclaimed" when free; the world's text).
-- Fall recovery: dig floors are drawn by each client, so a character far below the resting floor while NOT diving
-- (a late join, a dropped frame, streaming) is put back on its plot.
-- S2 adds the plot's animals, its space and expansions, and the Boulder Smash site.
-- Status: run in Studio 2026-12-02 (S1 play test in build/DigForAnimalsDev-World.rbxl, play solo: plot 1 given on joining, spawn on its pad, the same after a death). Not run: two or more players,
-- leaving, fall recovery.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Signal = require(ReplicatedStorage:WaitForChild("LihFolk"):WaitForChild("Signal"))
local GameConfig = require(ReplicatedStorage:WaitForChild("Game"):WaitForChild("GameConfig")) :: any
local WorldMap = require(script.Parent.WorldMap)
local Funnel = require(script.Parent.Funnel)

local FREE_TEXT = "Unclaimed" -- the world's own text on a free plot's sign

local PlotService = {}
PlotService.Assigned = Signal.new() -- (player, index)
PlotService.Freed = Signal.new() -- (index, player)

export type Plot = WorldMap.Plot

local plots: { Plot } = {}
local ownerOf: { [number]: Player } = {}
local indexOf: { [Player]: number } = {}
local belowSince: { [Player]: number } = {}
local restY = 0

local function place(player: Player, character: Model)
	local index = indexOf[player]
	if not index then
		return
	end
	local root = character:WaitForChild("HumanoidRootPart", 10)
	if not root then
		return
	end
	-- CharacterAdded can fire before the character is parented to Workspace.
	local deadline = os.clock() + 5
	while not character:IsDescendantOf(Workspace) and os.clock() < deadline do
		task.wait()
	end
	if not character:IsDescendantOf(Workspace) then
		return
	end
	local spawn = plots[index].spawn
	character:PivotTo(spawn)
	-- The engine may finish its own spawn placement after CharacterAdded; check once more.
	task.wait(0.25)
	if character.Parent and (character:GetPivot().Position - spawn.Position).Magnitude > 12 then
		character:PivotTo(spawn)
	end
	Funnel.start(player)
end

local function setSign(index: number, text: string)
	local label = plots[index].sign
	if label then
		label.Text = text
	end
end

local function onPlayerAdded(player: Player)
	if indexOf[player] then
		return
	end
	for index, plot in plots do
		if not ownerOf[index] then
			ownerOf[index] = player
			indexOf[player] = index
			plot.model:SetAttribute("OwnerUserId", player.UserId)
			setSign(index, player.DisplayName)
			player:SetAttribute("Plot", index)
			PlotService.Assigned:Fire(player, index)
			break
		end
	end
	if not indexOf[player] then
		warn("[PlotService] no free plot: the server holds more players than plots")
	end
	player.CharacterAdded:Connect(function(character: Model)
		place(player, character)
	end)
	if player.Character then
		task.spawn(place, player, player.Character)
	end
end

local function onPlayerRemoving(player: Player)
	belowSince[player] = nil
	local index = indexOf[player]
	if not index then
		return
	end
	indexOf[player] = nil
	ownerOf[index] = nil
	plots[index].model:SetAttribute("OwnerUserId", 0)
	setSign(index, FREE_TEXT)
	PlotService.Freed:Fire(index, player)
end

local function recoverFallen()
	local now = os.clock()
	local P = GameConfig.Pit
	for player, index in indexOf do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local below = root ~= nil and root:IsA("BasePart") and root.Position.Y < restY - P.recoverBelow
		if below and player:GetAttribute("Diving") ~= true then
			local since = belowSince[player]
			if not since then
				belowSince[player] = now
			elseif now - since >= P.recoverAfter and character then
				belowSince[player] = nil
				character:PivotTo(plots[index].spawn)
			end
		else
			belowSince[player] = nil
		end
	end
end

-- WorldMap.Init must have run.
function PlotService.Init()
	assert(#plots == 0, "PlotService.Init called twice")
	plots = WorldMap.Plots()
	restY = WorldMap.Info().restY
	for index in plots do
		plots[index].model:SetAttribute("OwnerUserId", 0)
	end
	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(onPlayerRemoving)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end
	task.spawn(function()
		while true do
			task.wait(0.5)
			recoverFallen()
		end
	end)
end

function PlotService.Get(player: Player): Plot?
	local index = indexOf[player]
	return if index then plots[index] else nil
end

-- True when the SERVER sees this player's living character within `range`
-- studs of `position`. Every "you must be standing at X" rule uses this.
function PlotService.IsNear(player: Player, position: Vector3, range: number): boolean
	local character = player.Character
	if not character then
		return false
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not root or not root:IsA("BasePart") or not humanoid or humanoid.Health <= 0 then
		return false
	end
	return (root.Position - position).Magnitude <= range
end

function PlotService.GetIndex(player: Player): number?
	return indexOf[player]
end

function PlotService.OwnerOf(index: number): Player?
	return ownerOf[index]
end

function PlotService.Count(): number
	return #plots
end

return PlotService
