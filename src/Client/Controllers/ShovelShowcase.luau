--!strict
-- Dig for Animals: ShovelShowcase (client)
-- Install: StarterPlayerScripts/Client/Controllers/ShovelShowcase (ModuleScript)
--
-- The shovel moments that are not digging (Max, 2026-11-26: no effects when digging; confirmed again 2026-11-30):
--   Equip(model, tier)   a short burst when a shovel comes into the hand: a circle at the feet in the shovel's own
--                        colours, a ring, sparkles from the blade and a glint at the tip
--   Gleam(model, tier)   while held: now and then a glint runs from the grip to the tip; from RareFxConfig.Shovel.rimFrom
--                        an outline in the shovel's colour. Returns a handle with Destroy(); it also ends by itself
--                        when the shovel leaves the world.
--   Card(tier)           the "NEW SHOVEL!" card after a purchase: the shovel turning in a window with rays behind it,
--                        its name and luck, and voxel confetti. A click or tap closes it.
-- Colours come from ShovelFxConfig (each shovel's main, hot, dark and accent). Cosmetic, client only.
-- Status: run in Studio 2026-11-30 on a test stage: Equip and Card seen on frozen frames; Gleam ran, not seen close up.
-- Not wired into ShovelController or the shop.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local GameShared = ReplicatedStorage:WaitForChild("Game")
local GameConfig = require(GameShared:WaitForChild("GameConfig")) :: any
local ArtConfig = require(GameShared:WaitForChild("ArtConfig")) :: any
local FxConfig = require(GameShared:WaitForChild("ShovelFxConfig")) :: any
local C = require(GameShared:WaitForChild("RareFxConfig")) :: any
local Textures = require(GameShared:WaitForChild("VfxTextures")) :: any
local FxKit = require(script.Parent:WaitForChild("FxKit"))
local FxVoxel = require(script.Parent:WaitForChild("FxVoxel"))

local ShovelShowcase = {}
local VOXEL = C.Look == "Voxel"

local S = C.Shovel
local FONT = Enum.Font.FredokaOne
local RAINBOW_TIER = 24
local rng = Random.new()
local make = FxKit.make

local function palette(tier: number): FxKit.Palette
	local pal = (FxConfig.Shovels[tier] or FxConfig.Shovels[1]).pal
	return FxKit.palette({ main = pal.main, hot = pal.hot, dark = pal.dark, accent = pal.accent, rainbow = tier == RAINBOW_TIER })
end

local function attachment(model: Model, name: string): Attachment?
	local body = model.PrimaryPart
	local found = body and body:FindFirstChild(name)
	return if found and found:IsA("Attachment") then found else nil
end

---------------------------------------------------------------------------------------------------------------------
-- Equip
---------------------------------------------------------------------------------------------------------------------

function ShovelShowcase.Equip(model: Model, tier: number)
	local body = model.PrimaryPart
	if not body then
		return
	end
	local camera = Workspace.CurrentCamera
	if camera and (camera.CFrame.Position - body.Position).Magnitude > C.AuraLimits.sleepBeyond then
		return
	end
	local g = FxKit.group("ShovelEquip", 2.5)
	if not g then
		return
	end
	local group = g :: Model
	local pal = palette(tier)
	local grow = 1 + tier * S.equip.grow
	-- The feet: straight down from the shovel.
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { model.Parent or model, FxKit.Folder() }
	local hit = Workspace:Raycast(body.Position, Vector3.new(0, -12, 0), params)
	local feet = if hit then hit.Position else body.Position - Vector3.new(0, 3, 0)
	local circleCf = CFrame.new(feet + Vector3.new(0, C.Kit.circleLift, 0))
	local circle = FxKit.circle(circleCf, S.equip.circle * grow, pal, { star = if tier >= S.rimFrom then 6 else 0, ticks = 12 }, group)
	circle.set(0)
	circle.scale.Scale = 0.3
	-- Voxel look: a ring of studded tiles rises round the circle, a few bricks pop out and a pixel star glints.
	local tiles = if VOXEL then FxVoxel.tileRing(circleCf, S.equip.circle * grow + 0.35, pal, group, { popSeconds = 0.3 }) else nil
	local last = 0
	local length = 0.95
	FxKit.over(length, function(p: number)
		local dt = (p - last) * length
		last = p
		circle.scale.Scale = 0.3 + 0.7 * FxKit.easeBack(p / 0.4)
		local alpha = if p < 0.6 then FxKit.ease(p / 0.12) else 1 - FxKit.ease((p - 0.6) / 0.4)
		circle.set(alpha)
		circle.spin(dt, { ticks = 140, star = -100, circle = 20 })
		if pal.rainbow then
			circle.tint(Color3.fromHSV((os.clock() * 0.6) % 1, 0.55, 1))
		end
		if tiles then
			tiles.step(dt)
			tiles.set(alpha)
		end
	end, function()
		if tiles then
			tiles.destroy()
		end
	end)
	if VOXEL then
		FxVoxel.brickBurst(feet + Vector3.new(0, 1, 0), { pal.main, pal.hot, pal.accent }, pal.dark, 6, 0.75 * grow, group, nil, feet.Y)
	end
	FxKit.shock(CFrame.new(feet + Vector3.new(0, 0.12, 0)), 0.5, 4.4 * grow, 0.5, pal, group)
	local blade = attachment(model, "Blade")
	FxKit.burst(if blade then blade.WorldPosition else body.Position, pal, S.equip.burst, 0.55 * grow, group)
	local tip = attachment(model, "Tip")
	if tip then
		FxKit.flash(tip.WorldPosition, pal, 1.7, group)
		if VOXEL then
			FxVoxel.star(tip.WorldPosition, 0.18, pal.hot, pal.dark, group, 0.45)
		end
	end
end

---------------------------------------------------------------------------------------------------------------------
-- Gleam (while held)
---------------------------------------------------------------------------------------------------------------------

function ShovelShowcase.Gleam(model: Model, tier: number): { Destroy: () -> () }
	local none = { Destroy = function() end }
	if tier < S.gleamFrom then
		return none
	end
	local body = model.PrimaryPart
	local grip, tip = attachment(model, "Grip"), attachment(model, "Tip")
	if not body or not grip or not tip then
		return none
	end
	local pal = palette(tier)
	local spark = make("Attachment", { Name = "Gleam" }, body)
	local trail = FxKit.emitter(spark, { texture = C.Kit.sparkleTexture, color = pal.hot, life = { 0.18, 0.26 }, size = { { 0, 0.32 }, { 1, 0 } }, rot = { 0, 360 }, le = 0.8, bright = 1.8, z = 0.5 })
	local star = FxKit.emitter(spark, { texture = "lensStar", color = pal.hot, life = { 0.3, 0.34 }, size = { { 0, 0 }, { 0.3, 1.6 }, { 1, 0 } }, spin = { 90, 90 }, z = 1 })
	-- The outline lives inside the shovel model, so it goes when the shovel goes.
	local rim = if tier >= S.rimFrom then FxKit.rim(model, pal.main, S.rimTransparency, model) else nil
	local alive = true
	local t, run = 0, -1
	local nextAt = rng:NextNumber(0.4, 1.4)
	local function stop()
		alive = false
		spark:Destroy()
		if rim then
			rim:Destroy()
		end
	end
	FxKit.animate(function(dt: number): boolean
		if not alive then
			return false
		end
		if not model.Parent or not body.Parent then
			stop()
			return false
		end
		t += dt
		if run < 0 and t >= nextAt then
			local camera = Workspace.CurrentCamera
			if camera and (camera.CFrame.Position - body.Position).Magnitude > C.AuraLimits.sleepBeyond then
				nextAt = t + 2
			else
				run = 0
			end
		end
		if run >= 0 then
			run += dt / 0.32
			local p = math.min(1, run)
			spark.Position = grip.Position:Lerp(tip.Position, FxKit.ease(p))
			trail:Emit(1)
			if p >= 1 then
				star:Emit(1)
				run = -1
				nextAt = t + rng:NextNumber(S.gleamEvery[1], S.gleamEvery[2])
			end
		end
		if rim and pal.rainbow then
			rim.OutlineColor = Color3.fromHSV((t * 0.25) % 1, 0.55, 1)
		end
		return true
	end)
	return { Destroy = stop }
end

---------------------------------------------------------------------------------------------------------------------
-- Purchase card
---------------------------------------------------------------------------------------------------------------------

local card: ScreenGui? = nil

local function luckText(luck: number): string
	if luck == math.floor(luck) then
		return string.format("Luck x%d", luck)
	end
	local text = string.format("%.2f", luck):gsub("0+$", "")
	return "Luck x" .. text
end

function ShovelShowcase.Card(tier: number)
	local def = GameConfig.Shovels[tier]
	if not def then
		return
	end
	local pal = palette(tier)
	local old = card
	if old then
		old:Destroy()
	end
	local gui = make("ScreenGui", { Name = "ShovelCard", IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 55, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, Players.LocalPlayer:WaitForChild("PlayerGui"))
	card = gui
	local dim = make("TextButton", { Name = "Dim", Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 1 }, gui)
	TweenService:Create(dim, TweenInfo.new(0.25), { BackgroundTransparency = 0.45 }):Play()
	-- Centred a little low, so its title clears the HUD's top bar (seen 2026-11-30).
	local holder = make("Frame", { Name = "Card", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.57), Size = UDim2.fromScale(0.56, 0.64), BackgroundTransparency = 1, ZIndex = 2 }, gui)
	make("UIAspectRatioConstraint", { AspectRatio = 0.92 }, holder)
	local pop = make("UIScale", { Scale = 0.3 }, holder)
	TweenService:Create(pop, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	local rays = make("ImageLabel", { Name = "Rays", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.48), Size = UDim2.fromScale(1.25, 1.25), SizeConstraint = Enum.SizeConstraint.RelativeXX, BackgroundTransparency = 1, Image = Textures.rays.id, ImageColor3 = pal.main, ImageTransparency = 0.3, ZIndex = 2 }, holder)
	local view = make("ViewportFrame", { Name = "View", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.48), Size = UDim2.fromScale(0.78, 0.66), BackgroundTransparency = 1, Ambient = Color3.fromRGB(210, 210, 215), LightColor = Color3.new(1, 1, 1), LightDirection = Vector3.new(-1, -1.4, -1), ZIndex = 3 }, holder)
	local folder = ReplicatedStorage:FindFirstChild(ArtConfig.Shovels.folder)
	local template = folder and folder:FindFirstChild(def.id)
	local model: Model? = nil
	local centre, base = Vector3.zero, CFrame.new()
	if template and template:IsA("Model") then
		local clone = template:Clone()
		for _, d in clone:GetDescendants() do
			if d:IsA("ParticleEmitter") or d:IsA("Light") or d:IsA("Beam") or d:IsA("Trail") then
				d:Destroy()
			end
		end
		clone.Parent = view
		local cf, size = clone:GetBoundingBox()
		centre = cf.Position
		base = cf:ToObjectSpace(clone:GetPivot())
		local camera = make("Camera", { FieldOfView = 34 }, view)
		local reach = math.max(size.X, size.Y, size.Z)
		camera.CFrame = CFrame.lookAt(centre + Vector3.new(0, reach * 0.12, reach * 1.75), centre)
		view.CurrentCamera = camera
		model = clone
	end
	local function label(text: string, y: number, h: number, colour: Color3, stroke: number, gradient: ColorSequence?, maxSize: number): TextLabel
		local l = make("TextLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, y), Size = UDim2.fromScale(1, h), BackgroundTransparency = 1, Font = FONT, Text = text, TextColor3 = colour, TextScaled = true, ZIndex = 4 }, holder)
		make("UITextSizeConstraint", { MaxTextSize = maxSize }, l)
		make("UIStroke", { Color = pal.dark, Thickness = stroke, LineJoinMode = Enum.LineJoinMode.Round }, l)
		if gradient then
			make("UIGradient", { Color = gradient }, l)
		end
		return l
	end
	local word = label("NEW SHOVEL!", 0.06, 0.14, Color3.new(1, 1, 1), 4, FxKit.colors({ pal.hot, pal.main, pal.hot }), 72)
	label(def.name, 0.86, 0.1, Color3.new(1, 1, 1), 3, FxKit.colors({ pal.hot, pal.main }), 48)
	label(luckText(def.luck or 1), 0.95, 0.07, Color3.fromRGB(255, 236, 140), 3, nil, 34)
	local gradient = word:FindFirstChildOfClass("UIGradient")
	-- Voxel confetti falling over the card.
	local bits = {}
	local colours = { pal.main, pal.hot, pal.accent }
	for i = 1, S.card.confetti do
		local edge = rng:NextNumber(0.012, 0.022)
		local tint = if pal.rainbow then Color3.fromHSV(rng:NextNumber(), 0.6, 1) else colours[(i - 1) % 3 + 1]
		local bit = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromScale(edge, edge), SizeConstraint = Enum.SizeConstraint.RelativeXX, BackgroundColor3 = tint, BorderSizePixel = 0, ZIndex = 5 }, gui)
		make("UIStroke", { Color = pal.dark, Thickness = 2 }, bit)
		if VOXEL then
			-- a round stud in the middle: a 1x1 brick seen from above
			local stud = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.58, 0.58), BackgroundColor3 = tint:Lerp(Color3.new(1, 1, 1), 0.35), BorderSizePixel = 0, ZIndex = 6 }, bit)
			make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, stud)
		end
		table.insert(bits, { frame = bit, x = rng:NextNumber(0.05, 0.95), y = rng:NextNumber(-0.35, -0.02), vy = rng:NextNumber(0.25, 0.45), sway = rng:NextNumber(0, 6), spin = rng:NextNumber(-260, 260) })
	end
	local t = 0
	local closing = false
	local function close()
		if closing then
			return
		end
		closing = true
		TweenService:Create(pop, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.6 }):Play()
		TweenService:Create(dim, TweenInfo.new(0.22), { BackgroundTransparency = 1 }):Play()
		task.delay(0.24, function()
			gui:Destroy()
			if card == gui then
				card = nil
			end
		end)
	end
	dim.Activated:Connect(close)
	FxKit.animate(function(dt: number): boolean
		if not gui.Parent then
			return false
		end
		t += dt
		rays.Rotation = (rays.Rotation + S.card.rays * dt) % 360
		if gradient then
			gradient.Offset = Vector2.new((t * 0.8) % 2 - 1, 0)
		end
		local m = model
		if m then
			m:PivotTo(CFrame.new(centre) * CFrame.Angles(0, math.rad(S.card.spin) * t, 0) * CFrame.Angles(0, 0, math.rad(-18)) * base)
		end
		for _, b in bits do
			b.y += b.vy * dt
			b.frame.Position = UDim2.fromScale(b.x + math.sin(t * 2 + b.sway) * 0.015, b.y)
			b.frame.Rotation += b.spin * dt
		end
		if t >= S.card.seconds then
			close()
		end
		return true
	end)
end

return ShovelShowcase
