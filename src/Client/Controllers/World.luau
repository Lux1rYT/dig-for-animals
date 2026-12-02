--!strict
-- Dig for Animals: World (client helper)
-- Install: StarterPlayerScripts/Client/Controllers/World (ModuleScript)
--
-- Where things are on the greybox cliff, computed from GameConfig and the
-- attributes the server put on the map. Every controller that draws something
-- in the world (dirt, dens, markers, burrow rooms, the dive camera) asks here,
-- so depth-to-position maths exists once.
-- Status: run in Studio (Phase 1).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local GameShared = ReplicatedStorage:WaitForChild("Game")
local GameConfig = require(GameShared:WaitForChild("GameConfig")) :: any
local DigMath = require(GameShared:WaitForChild("Pure"):WaitForChild("DigMath"))

local World = {}

World.shaftSize = GameConfig.Map.shaftSize :: number
World.surfaceY = GameConfig.Map.surfaceY :: number
World.totalStuds = #GameConfig.Layers * GameConfig.Map.layerStuds
World.bottomY = World.surfaceY - World.totalStuds
World.shaftZ = 1 + GameConfig.Map.shaftSize / 2

-- Waits for the server-built map. Returns false if it never arrives.
function World.wait(timeout: number): boolean
	local map = Workspace:WaitForChild("Map", timeout)
	return map ~= nil and map:WaitForChild("Plots", timeout) ~= nil
end

function World.plotModel(index: number): Model?
	local map = Workspace:FindFirstChild("Map")
	local plots = map and map:FindFirstChild("Plots")
	local model = plots and plots:FindFirstChild(`Plot{index}`)
	return if model and model:IsA("Model") then model else nil
end

-- X of a plot's shaft centre, or nil while the plot has not streamed in.
function World.plotX(index: number): number?
	local model = World.plotModel(index)
	local x = model and model:GetAttribute("X")
	return if type(x) == "number" then x else nil
end

-- The player who owns a plot, if any.
function World.owner(index: number): Player?
	local model = World.plotModel(index)
	local userId = model and model:GetAttribute("OwnerUserId")
	return if type(userId) == "number" and userId ~= 0 then Players:GetPlayerByUserId(userId) else nil
end

-- Studs below the surface for a depth in metres.
function World.studs(metres: number): number
	return DigMath.studs(metres, GameConfig.Layers, GameConfig.Map.layerStuds)
end

-- World Y of a depth in metres.
function World.y(metres: number): number
	return World.surfaceY - World.studs(metres)
end

-- Centre of a shaft at a depth.
function World.shaftPoint(x: number, metres: number): Vector3
	return Vector3.new(x, World.y(metres), World.shaftZ)
end

return World
