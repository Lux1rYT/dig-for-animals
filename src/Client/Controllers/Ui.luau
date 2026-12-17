--!strict
-- Dig for Animals: Ui (client helper, greybox)
-- Install: StarterPlayerScripts/Client/Controllers/Ui (ModuleScript)
--
-- Small builders for the Phase 1 greybox UI. Everything is sized in scale so
-- it holds on a phone. Phase 3 replaces the look with roblox-ui-builder and
-- the LihFolk house style; controllers keep their logic.
-- Status: run in Studio (Phase 1). Ui.number rewritten 2026-12-02 (a float error showed 1150 as "1.14K") and the
-- hourglass icon added: run in Studio (the HUD and the coins board showed "1.15K").

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Sfx = require(script.Parent.Sfx)
local RollMath = require(ReplicatedStorage:WaitForChild("Game"):WaitForChild("Pure"):WaitForChild("RollMath"))

local Ui = {}

function Ui.rgb(c: { number }): Color3
	return Color3.fromRGB(c[1], c[2], c[3])
end

function Ui.screen(name: string, order: number): ScreenGui
	local gui = Instance.new("ScreenGui")
	gui.Name = name
	gui.ResetOnSpawn = false
	gui.DisplayOrder = order
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return gui
end

-- The insets of a panel's gui. A phone gives the panel the whole safe screen, as it was designed (under Roblox's top bar it
-- drew at 0.62 instead of 0.75 on a Galaxy A16, with tap targets under 44 px); Kit.fitPanel keeps the title and the
-- buttons clear of Roblox's own. Bigger screens keep the panel under the top bar. Device is the GUI chat's Gui/Device.
function Ui.panelInsets(gui: ScreenGui, Device: any)
	Device.Watch(function()
		gui.ScreenInsets = if Device.Profile().kind == "phone" then Enum.ScreenInsets.DeviceSafeInsets else Enum.ScreenInsets.CoreUISafeInsets
	end)
end

-- Creates an instance, applies props, parents it last.
function Ui.make(className: string, props: { [string]: any }, parent: Instance?): any
	local instance = Instance.new(className) :: any
	for key, value in props do
		instance[key] = value
	end
	instance.Parent = parent
	return instance
end

function Ui.corner(target: Instance, scale: number)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(scale, 0)
	corner.Parent = target
end

-- Phase 3 look (ArtConfig.Ui): a round bold font and thick dark outlines, to
-- match the chunky voxel world. Text without an outline keeps none.
local INK = Color3.fromRGB(28, 22, 34)
local FONT = Enum.Font.FredokaOne

-- A thick outline on a frame or button, or around text (contextual).
function Ui.outline(target: Instance, thickness: number, onText: boolean?)
	local stroke = Instance.new("UIStroke")
	stroke.Color = INK
	stroke.Thickness = thickness
	stroke.LineJoinMode = Enum.LineJoinMode.Round
	stroke.ApplyStrokeMode = if onText then Enum.ApplyStrokeMode.Contextual else Enum.ApplyStrokeMode.Border
	stroke.Parent = target
end

-- The candy look (style study, 2026-11-25): a glossy strip across the top of a slab.
function Ui.gloss(target: GuiObject)
	local shine = Ui.make("Frame", {
		Name = "Shine",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0.07),
		Size = UDim2.fromScale(0.9, 0.34),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.8,
		BorderSizePixel = 0,
		ZIndex = target.ZIndex,
	}, target)
	Ui.corner(shine, 0.5)
end

-- Small icons drawn from plain frames: "coin", "burrow", "shovel". There are no image assets yet; real icons
-- will be rendered from the finished models (vault: AI Image Generation for Icons Thumbnails and Concepts).
function Ui.icon(kind: string, props: { [string]: any }, parent: Instance?): Frame
	local base: { [string]: any } = { Name = kind .. "Icon", BackgroundTransparency = 1 }
	for key, value in props do
		base[key] = value
	end
	local holder = Ui.make("Frame", base, parent)
	local z = holder.ZIndex
	local function shape(size: Vector2, at: Vector2, color: Color3, round: number, outline: number?, turn: number?): Frame
		local frame = Ui.make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(at.X, at.Y),
			Size = UDim2.fromScale(size.X, size.Y),
			Rotation = turn or 0,
			BackgroundColor3 = color,
			BorderSizePixel = 0,
			ZIndex = z,
		}, holder)
		Ui.corner(frame, round)
		if outline then
			Ui.outline(frame, outline)
		end
		return frame
	end
	if kind == "coin" then
		shape(Vector2.new(0.84, 0.84), Vector2.new(0.5, 0.5), Color3.fromRGB(255, 190, 40), 0.5, 3)
		shape(Vector2.new(0.54, 0.54), Vector2.new(0.5, 0.5), Color3.fromRGB(255, 226, 110), 0.5)
		shape(Vector2.new(0.16, 0.16), Vector2.new(0.36, 0.34), Color3.new(1, 1, 1), 0.5)
	elseif kind == "burrow" then
		shape(Vector2.new(0.84, 0.84), Vector2.new(0.5, 0.5), Color3.fromRGB(184, 122, 66), 0.5, 3)
		shape(Vector2.new(0.5, 0.5), Vector2.new(0.5, 0.6), Color3.fromRGB(52, 32, 24), 0.5)
	elseif kind == "shovel" then
		shape(Vector2.new(0.15, 0.6), Vector2.new(0.62, 0.38), Color3.fromRGB(206, 144, 80), 0.5, 2, 45)
		shape(Vector2.new(0.42, 0.48), Vector2.new(0.31, 0.69), Color3.fromRGB(214, 224, 240), 0.3, 2, 45)
	elseif kind == "hourglass" then
		-- two glass diamonds meeting in the middle, sand in the lower one, a wooden cap above and below
		shape(Vector2.new(0.3, 0.3), Vector2.new(0.5, 0.33), Color3.fromRGB(214, 236, 240), 0.15, 2, 45)
		shape(Vector2.new(0.3, 0.3), Vector2.new(0.5, 0.67), Color3.fromRGB(255, 200, 90), 0.15, 2, 45)
		shape(Vector2.new(0.72, 0.13), Vector2.new(0.5, 0.1), Color3.fromRGB(206, 144, 80), 0.3, 2)
		shape(Vector2.new(0.72, 0.13), Vector2.new(0.5, 0.9), Color3.fromRGB(206, 144, 80), 0.3, 2)
	end
	return holder
end

function Ui.label(props: { [string]: any }, parent: Instance?): TextLabel
	local base: { [string]: any } = {
		BackgroundTransparency = 1,
		Font = FONT,
		TextColor3 = Color3.new(1, 1, 1),
		TextScaled = true,
		TextStrokeTransparency = 1,
		Text = "",
	}
	local outlined = props.TextStrokeTransparency ~= 1
	for key, value in props do
		if key ~= "TextStrokeTransparency" then
			base[key] = value
		end
	end
	local label = Ui.make("TextLabel", base, parent)
	if outlined then
		Ui.outline(label, 2, true)
	end
	return label
end

function Ui.button(props: { [string]: any }, parent: Instance?): TextButton
	local base: { [string]: any } = {
		BackgroundColor3 = Color3.fromRGB(40, 110, 200),
		Font = FONT,
		TextColor3 = Color3.new(1, 1, 1),
		TextScaled = true,
		AutoButtonColor = true,
		Text = "",
	}
	for key, value in props do
		base[key] = value
	end
	local button = Ui.make("TextButton", base, parent)
	Ui.corner(button, 0.2)
	Ui.outline(button, 3)
	-- The text gets its own outline from a child label-free stroke: a second
	-- UIStroke in Contextual mode would replace the border, so the text uses
	-- the legacy stroke instead.
	button.TextStrokeTransparency = 0
	button.TextStrokeColor3 = INK
	-- A soft top-to-bottom shade gives buttons a chunky, pressable look.
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(200, 200, 210))
	gradient.Rotation = 90
	gradient.Parent = button
	Ui.gloss(button)
	button.Activated:Connect(function()
		Sfx.play("Click")
	end)
	return button
end

local SUFFIXES = { "", "K", "M", "B", "T", "Qa" }

-- 1234 -> "1.23K". Display only.
function Ui.number(value: number): string
	local n = math.floor(value + 0.5)
	if n < 1000 then
		return tostring(n)
	end
	local index, unit = 1, 1
	while n >= unit * 1000 and index < #SUFFIXES do
		unit *= 1000
		index += 1
	end
	-- Rounded DOWN: 999,999 shows as 999.99K, never as 1M, so a label never
	-- suggests the player can afford something the server will refuse. Whole
	-- hundredths of the unit come from one division by an exact power of ten:
	-- (n / unit) * 100 lost a hundredth to float error (1150 showed "1.14K").
	local hundredths = n // (unit / 100)
	local text = string.format("%d.%02d", hundredths // 100, hundredths % 100)
	text = text:gsub("0+$", ""):gsub("%.$", "")
	return text .. SUFFIXES[index]
end

-- A luck multiplier for display: at most two decimals, rounded DOWN (never
-- shows more luck than the server uses), trailing zeros trimmed.
-- 1.15 -> "1.15", 2 -> "2", 1.05 x 1.2 = 1.26 -> "1.26".
function Ui.luck(value: number): string
	if value >= 1000 then
		return RollMath.format(value) -- D3: luck has no cap, so big ones read 1,234 / 12.3K / 4.5M
	end
	local text = string.format("%.2f", math.floor(value * 100 + 1e-6) / 100)
	return (text:gsub("0+$", ""):gsub("%.$", ""))
end

return Ui
