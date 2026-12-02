-- Dig for Animals: Rare FX lab (run in Play, on the CLIENT datamodel, through the Studio MCP or the command bar
-- with the client selected). Builds a small local stage 140 studs above the player and plays the rare-find reveals,
-- auras and shovel moments there. Everything is client-side and temporary: nothing is saved, nothing reaches the server.
--   _G.FxLab.reveal(species, mutation, size, x, z)        spawns the animal at (x, z) on the stage and plays its reveal
--   _G.FxLab.aura(species, mutation, size, level, x, z)   an animal standing there with an aura (level: Great..Impossible)
--   _G.FxLab.shot(from, at, seconds)                      holds the camera there (then use screen_capture)
--   _G.FxLab.freeze(on)                                   stops or restarts every FxKit layer and particle: exact frames
--   _G.FxLab.equip(tier, x)                               a shovel on a stand-in: the equip burst, then its gleam
--   _G.FxLab.ShovelShowcase.Card(tier)                    the "NEW SHOVEL!" card
-- Captures: the Studio window must not be minimized (it then draws only the GUI). Freeze before a capture: the
-- capture call takes a second or two and the effect would move on.
-- Status: run in Studio 2026-11-30 (vault: "Dig for Animals - Rare Find VFX").

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local t0 = os.clock()
while not (player.Character and player.Character:FindFirstChild("HumanoidRootPart")) and os.clock() - t0 < 25 do
	task.wait(0.25)
end
local controllers = player:WaitForChild("PlayerScripts"):WaitForChild("Client"):WaitForChild("Controllers")
local FxKit = require(controllers:WaitForChild("FxKit"))
local RareFx = require(controllers:WaitForChild("RareFx"))
local ShovelShowcase = require(controllers:WaitForChild("ShovelShowcase"))
local AnimalModels = require(controllers:WaitForChild("AnimalModels"))
local GameConfig = require(ReplicatedStorage:WaitForChild("Game"):WaitForChild("GameConfig"))

local Lab = {}
_G.FxLab = Lab
Lab.FxKit, Lab.RareFx, Lab.ShovelShowcase = FxKit, RareFx, ShovelShowcase

local origin = player.Character.HumanoidRootPart.Position + Vector3.new(0, 140, 0)
Lab.origin = origin
local old = Workspace:FindFirstChild("_FxLabStage")
if old then
	old:Destroy()
end
local stage = Instance.new("Folder")
stage.Name = "_FxLabStage"
stage.Parent = Workspace
Lab.stage = stage

-- A candy floor: lime checker plates with studs.
for i = -3, 3 do
	for j = -2, 2 do
		local plate = Instance.new("Part")
		plate.Anchored = true
		plate.Size = Vector3.new(8, 1, 8)
		plate.Color = if (i + j) % 2 == 0 then Color3.fromRGB(120, 214, 72) else Color3.fromRGB(104, 196, 62)
		plate.TopSurface = Enum.SurfaceType.Studs
		plate.Material = Enum.Material.SmoothPlastic
		plate.CFrame = CFrame.new(origin + Vector3.new(i * 8, -0.5, j * 8))
		plate.Parent = stage
	end
end

local function animalData(species: string, mutation: string?, size: string?)
	local def = GameConfig.Animals[species]
	return { species = species, rarity = def and def.rarity or "Common", mutation = mutation or "None", size = size or "Normal" }
end

local function spawnAnimal(species: string, mutation: string?, size: string?, x: number, z: number?): (BasePart?, Vector3)
	local model = AnimalModels.make(species, mutation, size)
	local at = origin + Vector3.new(x, 0, z or 0)
	if model then
		model.CFrame = CFrame.new(at + Vector3.new(0, model.Size.Y / 2, 0)) * AnimalModels.facing(Vector3.new(0, 0, -1))
	end
	return model, at
end

function Lab.reveal(species: string, mutation: string?, size: string?, x: number?, z: number?)
	local model, at = spawnAnimal(species, mutation, size, x or 0, z)
	local def = GameConfig.Animals[species]
	return RareFx.Reveal(animalData(species, mutation, size), at, {
		model = model,
		toward = Vector3.new(0, 0, -1),
		focus = false,
		name = (if mutation and mutation ~= "None" then mutation .. " " else "") .. (if size and size ~= "Normal" then size .. " " else "") .. (if def then def.name else species),
		onImpact = function()
			if model then
				model.Parent = stage
			end
		end,
	}), model
end

function Lab.aura(species: string, mutation: string?, size: string?, level: string?, x: number?, z: number?)
	local model = spawnAnimal(species, mutation, size, x or 0, z)
	if not model then
		return nil, nil
	end
	model.Parent = stage
	return RareFx.Aura(model, animalData(species, mutation, size), level), model
end

local shotToken = 0
function Lab.shot(from: Vector3, at: Vector3, seconds: number?)
	shotToken += 1
	local token = shotToken
	pcall(function()
		RunService:UnbindFromRenderStep("FxLabShot")
	end)
	RunService:BindToRenderStep("FxLabShot", Enum.RenderPriority.Last.Value, function()
		local camera = Workspace.CurrentCamera
		camera.CameraType = Enum.CameraType.Scriptable
		camera.CFrame = CFrame.lookAt(from, at)
	end)
	task.delay(seconds or 30, function()
		if shotToken == token then
			pcall(function()
				RunService:UnbindFromRenderStep("FxLabShot")
			end)
			Workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
		end
	end)
end

function Lab.freeze(on: boolean)
	FxKit.setTimeScale(if on then 0 else 1)
end

function Lab.equip(tier: number, x: number?)
	local def = GameConfig.Shovels[tier]
	local folder = ReplicatedStorage:FindFirstChild("Shovels")
	local template = def and folder and folder:FindFirstChild(def.id)
	if not template then
		return nil, nil
	end
	local holder = Instance.new("Model")
	holder.Name = "ShovelStandIn"
	holder.Parent = stage
	local model = template:Clone()
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
		end
	end
	local _, size = model:GetBoundingBox()
	model:PivotTo(CFrame.new(origin + Vector3.new(x or 0, size.Y * 0.5 + 0.6, 0)) * CFrame.Angles(0, math.rad(90), math.rad(-12)))
	model.Parent = holder
	ShovelShowcase.Equip(model, tier)
	return ShovelShowcase.Gleam(model, tier), model
end

function Lab.clear()
	FxKit.setTimeScale(1)
	FxKit.clear()
	pcall(function()
		RunService:UnbindFromRenderStep("FxLabShot")
	end)
	Workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
	stage:Destroy()
	_G.FxLab = nil
end

return "FxLab ready at " .. tostring(origin)
