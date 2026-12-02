--!strict
-- Dig for Animals: HubController (client)
-- Install: StarterPlayerScripts/Client/Controllers/HubController (ModuleScript)
--
-- The hub's stations (built by WorldDress) carry ProximityPrompts with an
-- "Opens" attribute. Triggering one opens that panel on this client only;
-- nothing is sent to the server (the panels' own buttons do that).
-- Status: run in Studio (Phase 3): the station prompts open their panels; the deck camera checked by its numbers only, never seen.

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local GameConfig = require(ReplicatedStorage:WaitForChild("Game"):WaitForChild("GameConfig")) :: any

local ShopController = require(script.Parent.ShopController)
local RebirthController = require(script.Parent.RebirthController)

local HubController = {}

local player = Players.LocalPlayer
local overview = false

-- The viewing deck's camera: frames the whole cliff face from in front, and
-- gives the camera back as soon as the player moves.
local function setOverview(on: boolean)
	local camera = Workspace.CurrentCamera
	if not camera or overview == on or player:GetAttribute("Diving") then
		return
	end
	overview = on
	if on then
		local map = GameConfig.Map
		local height = #GameConfig.Layers * map.layerStuds
		local midY = map.surfaceY - height / 2
		camera.CameraType = Enum.CameraType.Scriptable
		local goal = CFrame.lookAt(Vector3.new(0, midY + 20, -height * 1.25), Vector3.new(0, midY, 0))
		TweenService:Create(camera, TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), { CFrame = goal }):Play()
		camera.Focus = CFrame.new(0, midY, 0)
	else
		camera.CameraType = Enum.CameraType.Custom
		local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			camera.CameraSubject = humanoid
		end
	end
end

function HubController.Start()
	ProximityPromptService.PromptTriggered:Connect(function(prompt: ProximityPrompt)
		local opens = prompt:GetAttribute("Opens")
		if opens == "Shop" then
			ShopController.Open()
		elseif opens == "Rebirth" then
			RebirthController.Open()
		elseif opens == "Overview" then
			setOverview(not overview)
		end
	end)
	RunService.Heartbeat:Connect(function()
		if overview then
			local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			if not humanoid or humanoid.MoveDirection.Magnitude > 0.1 or player:GetAttribute("Diving") then
				setOverview(false)
			end
		end
	end)
end

return HubController
