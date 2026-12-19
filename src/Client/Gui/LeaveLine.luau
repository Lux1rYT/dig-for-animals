--!strict
-- Dig for Animals: Gui/LeaveLine
-- Install: StarterPlayerScripts/Client/Gui/LeaveLine (ModuleScript)
--
-- The line shown while the Roblox menu is open (the moment a player may press Leave). Built 2026-12-18 from the
-- sample Max approved (art/ui/offline/sample_offline.jpg, "Build it"; Max: "when players decide to leave the game, a
-- pop up that says something like "YOU EARN MONEY WHILE OFFLINE""). At the top "YOU EARN COINS WHILE OFFLINE!" in the
-- title's gold with a coin either side; at the foot a wooden sign with the honest small print: "Your animals keep
-- earning for up to 2 hours. Come back to collect!" (the hours from GameConfig.Income.offlineMaxSeconds, handed to
-- set()). Roblox draws its menu over the game; this line sits above and below it.
-- The caller shows it on GuiService.MenuOpened and hides it on MenuClosed. Its gui: a ScreenGui with
-- ScreenInsets CoreUISafeInsets (under Roblox's top-bar buttons) and a DisplayOrder over the HUD. No buttons, nothing
-- to tap: the Roblox menu takes the input while it is open.
-- The top line keeps below Roblox's top bar (its menu and unibar buttons stay on screen while the menu is open):
-- GuiService.TopbarInset gives the bar's lower edge; 58 px when it reports nothing (Studio's Edit mode).
-- Status: reviewed, not run in the game; Check clean in the UI preview place on iPhone 7, Galaxy A16, iPad and
-- desktop (2026-12-18, state "leave"; smallest text 18.5 px).

local GuiService = game:GetService("GuiService")

local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)
local Motion = require(script.Parent.Motion)

local LeaveLine = {}

export type State = {
	maxSeconds: number, -- GameConfig.Income.offlineMaxSeconds: the longest absence that still pays
}
export type LeaveLine = {
	root: Frame,
	set: (State) -> (),
	layout: (Device.Profile) -> (),
	show: () -> (),
	hide: () -> (),
}

local LINE = "YOU EARN COINS WHILE OFFLINE!"
local LINE_SIZE, COIN = 64, 84 -- units
local SUB_SIZE, SIGN_H = 26, 54
local PAD = 10 -- px from the safe area's edges
local TOPBAR_FALLBACK = 58 -- px: Roblox's top bar (buttons 44 px at y 7) when TopbarInset reports nothing

-- "2 hours", "1 hour", "90 minutes"
local function span(seconds: number): string
	if seconds >= 3600 and seconds % 3600 == 0 then
		local h = seconds // 3600
		return if h == 1 then "1 hour" else `{h} hours`
	end
	local m = math.max(1, math.floor(seconds / 60 + 0.5))
	return if m == 1 then "1 minute" else `{m} minutes`
end

function LeaveLine.new(gui: ScreenGui): LeaveLine
	local root = Kit.frame({ Name = "LeaveLine", Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 60, Parent = gui })

	-- the top: the line between two coins
	local lineW = math.ceil(Kit.textWidth(LINE, LINE_SIZE, "Display")) + 12
	local topW = lineW + 2 * (COIN + 14)
	local top = Kit.frame({ Name = "Top", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, PAD), Size = UDim2.fromOffset(topW, COIN + 8), ZIndex = 60, Parent = root })
	local topFit = Kit.new("UIScale", { Name = "Fit", Parent = top })
	local line = Kit.text({ Name = "Line", Text = LINE, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(lineW, LINE_SIZE + 16), TextSize = LINE_SIZE, Font = "Display", Stroke = 6, ZIndex = 62, Parent = top })
	Kit.gradient(line, Color3.fromRGB(255, 238, 120), Color3.fromRGB(255, 168, 36))
	for i, side in { -1, 1 } do
		local coin = Kit.image("icon_coin", { Name = "Coin" .. i, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, side * (topW / 2 - COIN / 2 - 4), 0.5, 0), Size = UDim2.fromOffset(COIN, COIN), ZIndex = 61, Parent = top })
		Kit.rock(coin, 10, 1.8 + 0.3 * i)
	end

	-- the foot: the small print on a wooden sign
	local foot = Kit.frame({ Name = "Foot", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -PAD), Size = UDim2.fromOffset(600, SIGN_H + 8), ZIndex = 60, Parent = root })
	local footFit = Kit.new("UIScale", { Name = "Fit", Parent = foot })
	-- the sign grows with its words (Kit.sign without a Width)
	local sign, subText = Kit.sign({ Name = "Sign", Text = "", Height = SIGN_H, TextSize = SUB_SIZE, Font = "Body", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), ZIndex = 61, Parent = foot })
	local footW = 600
	local topY = PAD -- px from the gui's top: under Roblox's top bar

	local function layout(_p: Device.Profile)
		local area = gui.AbsoluteSize
		-- the top bar's lower edge on the screen, less where this gui starts (its insets may already skip it)
		local bar = GuiService.TopbarInset
		local barBottom = if bar.Height > 0 then bar.Max.Y else TOPBAR_FALLBACK
		topY = math.max(PAD, barBottom + PAD - gui.AbsolutePosition.Y)
		top.Position = UDim2.new(0.5, 0, 0, topY)
		-- the top spans the width (at most 1.3, and never taller than a sixth of the screen)
		topFit.Scale = math.clamp(math.min((area.X - 2 * PAD) / topW, (area.Y - topY) / 6 / (COIN + 8), 1.3), 0.2, 1.3)
		footFit.Scale = math.clamp(math.min((area.X - 2 * PAD) / footW, topFit.Scale * 1.25), 0.2, 1.3)
	end

	local function set(s: State)
		local text = `Your animals keep earning for up to {span(s.maxSeconds)}. Come back to collect!`
		subText.Text = text
		footW = sign.Size.X.Offset
		foot.Size = UDim2.fromOffset(footW, SIGN_H + 8)
		layout(Device.Profile(gui))
	end
	GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(function()
		layout(Device.Profile(gui))
	end)

	return {
		root = root,
		set = set,
		layout = layout,
		show = function()
			root.Visible = true
			if Motion.reduced() then
				return
			end
			-- the line drops in and the sign rises, a short pop each
			top.Position = UDim2.new(0.5, 0, 0, topY - 40)
			foot.Position = UDim2.new(0.5, 0, 1, -PAD + 40)
			Kit.tween(top, 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Position = UDim2.new(0.5, 0, 0, topY) })
			Kit.tween(foot, 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Position = UDim2.new(0.5, 0, 1, -PAD) })
		end,
		hide = function()
			root.Visible = false
		end,
	}
end

return LeaveLine
