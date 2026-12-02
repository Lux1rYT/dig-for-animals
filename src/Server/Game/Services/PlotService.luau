--!strict
-- Dig for Animals: PlotService
-- Install: ServerScriptService/Game/Services/PlotService (ModuleScript)
--
-- One plot per player: a dig site with its shaft below. A plot is assigned
-- when the player joins (the server holds exactly as many players as there
-- are plots) and freed when they leave. Characters are placed on their own
-- plot, facing the cliff edge, every time they spawn.
-- Fall recovery: the floor of a shaft is drawn by each client, so a character
-- that is far below the surface while NOT diving (late join, a dropped frame)
-- is put back on its plot.
-- Status: run in Studio (Phase 1).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Signal = require(ReplicatedStorage:WaitForChild("LihFolk"):WaitForChild("Signal"))
local GreyboxMap = require(script.Parent.GreyboxMap)
local VoxelDress = require(script.Parent.VoxelDress)
local WorldDress = require(script.Parent.WorldDress)
local Funnel = require(script.Parent.Funnel)

local RECOVER_BELOW = 10 -- studs under the surface
local RECOVER_AFTER = 2 -- seconds spent there while not diving

local PlotService = {}
PlotService.Assigned = Signal.new() -- (player, index)
PlotService.Freed = Signal.new() -- (index, player)

local plots: { GreyboxMap.Plot } = {}
local ownerOf: { [number]: Player } = {}
local indexOf: { [Player]: number } = {}
local belowSince: { [Player]: number } = {}
local surfaceY = 0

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

local function onPlayerAdded(player: Player)
	if indexOf[player] then
		return
	end
	for index, plot in plots do
		if not ownerOf[index] then
			ownerOf[index] = player
			indexOf[player] = index
			plot.model:SetAttribute("OwnerUserId", player.UserId)
			plot.sign.Text = player.DisplayName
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
	local plot = plots[index]
	plot.model:SetAttribute("OwnerUserId", 0)
	plot.sign.Text = `Plot {index}`
	PlotService.Freed:Fire(index, player)
end

local function recoverFallen()
	local now = os.clock()
	for player, index in indexOf do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local below = root ~= nil and root:IsA("BasePart") and root.Position.Y < surfaceY - RECOVER_BELOW
		if below and player:GetAttribute("Diving") ~= true then
			local since = belowSince[player]
			if not since then
				belowSince[player] = now
			elseif now - since >= RECOVER_AFTER and character then
				belowSince[player] = nil
				character:PivotTo(plots[index].spawn)
			end
		else
			belowSince[player] = nil
		end
	end
end

function PlotService.Init(map: any, layers: { any })
	assert(#plots == 0, "PlotService.Init called twice")
	assert(map.plotCount >= 1 and map.plotSpacing > map.shaftSize + 4, "PlotService: bad map config")
	plots = GreyboxMap.build(map, layers)
	if map.style == "voxel" then
		-- Phase 3 look over the same geometry (decision Q14).
		local ArtConfig = require(game:GetService("ReplicatedStorage"):WaitForChild("Game"):WaitForChild("ArtConfig"))
		local parts = VoxelDress.dress(game:GetService("Workspace"):WaitForChild("Map"), plots, map, layers, ArtConfig)
		local worldParts = WorldDress.dress(game:GetService("Workspace"):WaitForChild("Map"), map, layers, ArtConfig)
		print(`[VoxelDress] {parts} cliff decoration parts, {worldParts} world parts`)
	end
	surfaceY = map.surfaceY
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

function PlotService.Get(player: Player): GreyboxMap.Plot?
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
