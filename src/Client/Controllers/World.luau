--!strict
-- Dig for Animals: World (client helper)
-- Install: StarterPlayerScripts/Client/Controllers/World (ModuleScript)
--
-- Where things are in the world the world chat builds (Workspace.World), for every controller that draws something
-- in it. The pit and its biomes come from Shared/WorldInfo (published by the server's WorldMap), so they are known
-- even where the world has not streamed in; plots are looked up in Workspace.World.Surface.Plots when needed (they
-- can stream out and back in).
-- S1 of the game scripting plan (2026-12-02) replaced the greybox cliff's helpers (shafts, plot X, metres to studs).
-- Status: run in Studio 2026-12-02 (S1 play test in build/DigForAnimalsDev-World.rbxl, play solo).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local GameShared = ReplicatedStorage:WaitForChild("Game")
local WorldInfo = require(GameShared:WaitForChild("WorldInfo"))

local World = {}

-- Waits for the server's world info. Returns false if it never arrives.
function World.wait(timeout: number): boolean
	return WorldInfo.get(timeout) ~= nil
end

function World.info(): WorldInfo.Info
	return WorldInfo.get() :: WorldInfo.Info
end

function World.pit(): { centre: Vector3, apothem: number, sides: number }
	local info = World.info()
	return { centre = info.centre, apothem = info.apothem, sides = info.sides }
end

-- The biome rows (GameConfig.Biomes with the world's names, depths and dig colours).
function World.rows(): { any }
	return WorldInfo.rows()
end

-- World Y of a depth (studs below the resting floor).
function World.y(depth: number): number
	return WorldInfo.y(depth)
end

function World.restY(): number
	return World.info().restY
end

function World.plotCount(): number
	return World.info().plotCount
end

-- S2: the plot's own frame (WorldMap.PlotFrame: on the paddock's ground at its centre, -Z towards the pit), from the
-- ReplicatedStorage attribute PlotFrame<i> (never streamed out). nil before the server has published it.
function World.plotFrame(index: number): CFrame?
	local frame = ReplicatedStorage:GetAttribute(`PlotFrame{index}`)
	return if typeof(frame) == "CFrame" then frame else nil
end

function World.plotModel(index: number): Model?
	local world = Workspace:FindFirstChild("World")
	local surface = world and world:FindFirstChild("Surface")
	local plots = surface and surface:FindFirstChild("Plots")
	local model = plots and plots:FindFirstChild(`Plot{index}`)
	return if model and model:IsA("Model") then model else nil
end

-- The player who owns a plot, if any (the server writes OwnerUserId on the plot model).
function World.owner(index: number): Player?
	local model = World.plotModel(index)
	local userId = model and model:GetAttribute("OwnerUserId")
	return if type(userId) == "number" and userId ~= 0 then Players:GetPlayerByUserId(userId) else nil
end

return World
