--!strict
-- Dig for Animals: Juice (client, Phase 3 effects)
-- Install: StarterPlayerScripts/Client/Controllers/Juice (ModuleScript)
--
-- Small, cheap, client-only effects (vault: lihfolk-vfx conventions - client
-- only, budgeted, at focal points). Every part made here is local, never
-- collides, never queried, and cleans itself up.
--   flash(color, strength)       a full-screen tint that fades (layer break)
--   pop(guiObject)               a scale pop for cards and banners
--   sparkle(position, color, n)  neon chips flying out (an animal comes out)
--   pillar(position, color)      a tall light pillar that fades (a rebirth)
-- Status: run in Studio (Phase 3; on screen 2026-11-26: the catch sparkle and pop-out, the boulder-upgrade sparkle). The rebirth pillar not run since Phase 3.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Juice = {}

local flashFrame: Frame? = nil
local folder: Folder? = nil
local rng = Random.new()

function Juice.flash(color: Color3, strength: number?)
	local frame = flashFrame
	if not frame then
		return
	end
	frame.BackgroundColor3 = color
	frame.BackgroundTransparency = 1 - (strength or 0.45)
	frame.Visible = true
	local tween = TweenService:Create(frame, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 })
	tween:Play()
end

function Juice.pop(target: GuiObject)
	local scale = target:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
	scale.Scale = 0.6
	scale.Parent = target
	TweenService:Create(scale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end

local function chip(size: number, position: Vector3, color: Color3): Part
	local part = Instance.new("Part")
	part.Size = Vector3.one * size
	part.Material = Enum.Material.Neon
	part.Color = color
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Anchored = true
	part.CFrame = CFrame.new(position)
	part.Parent = folder
	return part
end

function Juice.sparkle(position: Vector3, color: Color3, count: number?)
	if not folder then
		return
	end
	for _ = 1, count or 10 do
		local part = chip(rng:NextNumber(0.3, 0.7), position, color)
		local goal = position + Vector3.new(rng:NextNumber(-4, 4), rng:NextNumber(1, 6), rng:NextNumber(-3, -0.5))
		local tween = TweenService:Create(part, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { CFrame = CFrame.new(goal) * CFrame.Angles(rng:NextNumber(0, 3), rng:NextNumber(0, 3), 0), Transparency = 1, Size = Vector3.one * 0.1 })
		tween:Play()
		task.delay(0.65, function()
			part:Destroy()
		end)
	end
end

function Juice.pillar(position: Vector3, color: Color3)
	if not folder then
		return
	end
	local beam = chip(1, position, color)
	beam.Shape = Enum.PartType.Cylinder
	beam.Size = Vector3.new(2, 10, 10)
	beam.CFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90))
	beam.Transparency = 0.2
	TweenService:Create(beam, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = Vector3.new(160, 10, 10), CFrame = CFrame.new(position + Vector3.new(0, 80, 0)) * CFrame.Angles(0, 0, math.rad(90)) }):Play()
	task.delay(1.2, function()
		local fade = TweenService:Create(beam, TweenInfo.new(1.5), { Transparency = 1, Size = Vector3.new(160, 2, 2) })
		fade:Play()
		fade.Completed:Wait()
		beam:Destroy()
	end)
	Juice.sparkle(position + Vector3.new(0, 3, 0), color, 24)
end

-- A caught animal pops out at its den, hops, then shrinks away toward the digger's cage.
-- `part` is a ready, anchored model (AnimalModels.make); this function owns and destroys it.
function Juice.popOut(part: BasePart, at: Vector3, facing: CFrame, target: BasePart?, seconds: number)
	if not folder then
		part:Destroy()
		return
	end
	local full = part.Size
	local base = at + Vector3.new(0, full.Y / 2, 0)
	part.Size = full * 0.15
	part.CFrame = CFrame.new(base) * facing
	part.Parent = folder
	TweenService:Create(part, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = full, CFrame = CFrame.new(base + Vector3.new(0, 1.2, 0)) * facing }):Play()
	task.delay(0.3, function()
		if part.Parent then
			TweenService:Create(part, TweenInfo.new(0.25, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out), { CFrame = CFrame.new(base) * facing }):Play()
		end
	end)
	task.delay(seconds, function()
		if not part.Parent then
			return
		end
		local goal = if target and target.Parent then target.Position else base + Vector3.new(0, 6, 0)
		local out = TweenService:Create(part, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Size = full * 0.1, CFrame = CFrame.new(goal) * facing })
		out:Play()
		out.Completed:Wait()
		part:Destroy()
	end)
end

function Juice.Start()
	local gui = Instance.new("ScreenGui")
	gui.Name = "Juice"
	gui.IgnoreGuiInset = true
	gui.ScreenInsets = Enum.ScreenInsets.None -- 2026-12-19: the screen tint reaches every edge (iPhone Dynamic Island)
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 0 -- under the HUD
	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Active = false
	frame.Parent = gui
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	flashFrame = frame
	local f = Instance.new("Folder")
	f.Name = "JuiceLocal"
	f.Parent = Workspace
	folder = f
end

return Juice
