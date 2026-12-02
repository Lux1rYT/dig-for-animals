--!strict
-- Dig for Animals: Gui/CatchCard
-- Install: StarterPlayerScripts/Client/Gui/CatchCard (ModuleScript)
--
-- The catch card (draft, round 2, 2026-12-01): a taped snapshot that pops in when you
-- catch an animal, like a photo for your Animal Index. Left: the photo (rarity colours,
-- a sunburst, the animal). Right: the name, chips for rarity, mutation and size, the
-- chance ("1 in N", shown from Rare up like the old reveal card, GameConfig.Luck
-- revealFromRank) and what it earns. A red CAUGHT! stamp; a rocking NEW! sticker on a
-- first catch. Legendary, Mythic and Secret get a stamp with their own name, a glowing
-- edge in their colour and a turning sunburst behind the card.
-- It sits in the HUD's scale under the top rows (phones: centred between the menu row
-- and the stats, clear of both). The 3D pop-out (AnimalReveal) is separate.
-- Not wired into the game yet.

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)
local Assets = require(script.Parent.Assets)

local CatchCard = {}

export type Card = {
	id: string,
	name: string,
	rarity: string,
	mutation: { name: string, color: Color3 }?,
	size: string?,
	oneIn: string?,
	income: string,
	new: boolean,
}
export type CatchCard = {
	root: Frame,
	show: (Card) -> (),
	hide: () -> (),
	layout: (Device.Profile) -> (),
}

local W, H = 470, 146
local BIG = { Legendary = true, Mythic = true, Secret = true }

function CatchCard.new(gui: ScreenGui): CatchCard
	local root = Kit.frame({ Name = "CatchCard", AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(W, H), Visible = false, ZIndex = 20, Parent = gui })
	local fit = Kit.new("UIScale", { Name = "Fit", Parent = root })
	local popFrame = Kit.frame({ Name = "Pop", Size = UDim2.fromScale(1, 1), ZIndex = 20, Parent = root })
	local pop = Kit.new("UIScale", { Name = "Pop", Parent = popFrame })
	local glow = Kit.image("glow", { Name = "Glow", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(W + 260, H + 200), ImageTransparency = 0.25, ZIndex = 20, Parent = popFrame })
	local burst = Kit.image("sunburst", { Name = "Burst", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(560, 560), ImageTransparency = 0.35, ZIndex = 20, Parent = popFrame })
	Kit.spin(burst, Theme.Motion.sunburstSpeed * 1.5)
	local card = Kit.frame({ Name = "Card", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Color.Paper, Rotation = -2, ZIndex = 21, Parent = popFrame })
	Kit.corner(card, 16)
	local cardStroke = Kit.stroke(card, 3.5)
	local grain = Kit.tile("paper", 128, { ImageTransparency = 0.3, ZIndex = 21, Parent = card })
	Kit.corner(grain, 16)
	Kit.tape(card, UDim2.new(0, 30, 0, 2), 64, -30, 27)
	Kit.tape(card, UDim2.new(1, -150, 0, 0), 64, 8, 27)

	-- the photo
	local photo = Kit.frame({ Name = "Photo", Position = UDim2.fromOffset(12, 12), Size = UDim2.fromOffset(122, 122), BackgroundColor3 = Color3.fromRGB(255, 253, 247), Rotation = 2, ZIndex = 22, Parent = card })
	Kit.corner(photo, 8)
	Kit.stroke(photo, 2.5)
	local inner = Kit.frame({ Name = "Inner", Position = UDim2.fromOffset(7, 7), Size = UDim2.new(1, -14, 1, -14), BackgroundColor3 = Color3.new(1, 1, 1), ClipsDescendants = true, ZIndex = 22, Parent = photo })
	Kit.corner(inner, 6)
	Kit.stroke(inner, 2)
	local innerGradient = Kit.gradient(inner, Color3.new(1, 1, 1), Color3.new(1, 1, 1))
	local photoBurst = Kit.image("sunburst", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(240, 240), ImageTransparency = 0.5, ZIndex = 22, Parent = inner })
	Kit.spin(photoBurst, Theme.Motion.sunburstSpeed)
	local animal = Kit.image("animal_Bunny", { Name = "Animal", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.55), Size = UDim2.fromScale(1.08, 1.08), ZIndex = 23, Parent = inner })
	local newTag = Kit.tag({ Text = "NEW!", Swatch = "Yellow", Position = UDim2.fromOffset(16, 10), Rotation = -14, TextSize = 19, Height = 30, ZIndex = 30, Parent = popFrame })
	Kit.rock(newTag, 8, 1.1)

	-- the words
	-- 200 units: "DIAMOND RHINO" wrapped and lost its second word at 170 (phone capture)
	local nameLabel = Kit.text({ Name = "Name", Text = "", Position = UDim2.fromOffset(150, 12), Size = UDim2.new(1, -262, 0, 38), TextSize = 34, Font = "Display", Color = Theme.Color.PaperInk, Stroke = 0, X = "left", ZIndex = 23, Parent = card })
	nameLabel.TextScaled = true
	Kit.new("UITextSizeConstraint", { MaxTextSize = 34, MinTextSize = 18, Parent = nameLabel })
	local chips = Kit.frame({ Name = "Chips", Position = UDim2.fromOffset(150, 56), Size = UDim2.new(1, -160, 0, 30), ZIndex = 23, Parent = card })
	Kit.list(chips, true, 6)
	local info = Kit.frame({ Name = "Info", Position = UDim2.fromOffset(150, 96), Size = UDim2.new(1, -160, 0, 36), ZIndex = 23, Parent = card })
	Kit.list(info, true, 14)
	local chanceText = Kit.text({ Name = "Chance", Text = "", Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 26, Font = "Display", Color = Theme.Color.PaperInk, Stroke = 0, LayoutOrder = 1, ZIndex = 23, Parent = info })
	local earnText = Kit.text({ Name = "Earns", Text = "", Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 26, Font = "Display", Color = Color3.fromRGB(46, 150, 46), Stroke = 0, LayoutOrder = 2, ZIndex = 23, Parent = info })
	local stampHolder = Kit.frame({ Name = "StampHolder", Size = UDim2.fromScale(1, 1), ZIndex = 24, Parent = card })

	local function show(c: Card)
		local color = Theme.Rarity[c.rarity] or Theme.Rarity.Common
		local shown = if c.rarity == "Secret" then Color3.fromRGB(120, 90, 200) else color
		local big = BIG[c.rarity] == true
		nameLabel.Text = string.upper(c.name)
		innerGradient.Color = ColorSequence.new(shown:Lerp(Color3.new(1, 1, 1), 0.6), shown:Lerp(Color3.new(1, 1, 1), 0.15))
		Assets.Apply(animal, "animal_" .. c.id)
		for _, child in chips:GetChildren() do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		-- 19 units: 12.2 px at the smallest phone's catch-card scale (0.644)
		Kit.chip({ Parent = chips, Text = string.upper(c.rarity), Color = shown, Height = 31, TextSize = 19, LayoutOrder = 1, ZIndex = 24 })
		if c.mutation then
			Kit.chip({ Parent = chips, Text = string.upper(c.mutation.name), Color = c.mutation.color, Height = 31, TextSize = 19, LayoutOrder = 2, ZIndex = 24 })
		end
		if c.size then
			Kit.chip({ Parent = chips, Text = string.upper(c.size), Color = Color3.fromRGB(120, 130, 160), Height = 31, TextSize = 19, LayoutOrder = 3, ZIndex = 24 })
		end
		chanceText.Text = c.oneIn or ""
		chanceText.Visible = c.oneIn ~= nil
		earnText.Text = c.income
		newTag.Visible = c.new
		for _, child in stampHolder:GetChildren() do
			child:Destroy()
		end
		-- the stamp sits on the card's top-right corner, clear of the name
		-- rare stamps use a deep shade of the rarity colour: gold at 85% was too faint on paper
		Kit.stamp({ Text = if big then string.upper(c.rarity) .. "!" else "CAUGHT!", Color = if big then shown:Lerp(Color3.new(0, 0, 0), 0.38) else Theme.Color.Stamp, Size = UDim2.fromOffset(if big then 168 else 134, 44), Position = UDim2.new(1, if big then -64 else -56, 0, 14), Rotation = 10, TextSize = 24, Parent = stampHolder, ZIndex = 25 })
		cardStroke.Color = if big then shown else Theme.Ink
		cardStroke.Thickness = if big then 5 else 3.5
		glow.ImageColor3 = shown
		glow.Visible = big or c.rarity == "Epic" or c.rarity == "Rare"
		glow.ImageTransparency = if big then 0.15 else 0.45
		burst.ImageColor3 = shown:Lerp(Color3.new(1, 1, 1), 0.3)
		burst.Visible = big
		root.Visible = true
		pop.Scale = 0.6
		Kit.tween(pop, 0.38, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Scale = 1 })
	end

	local function layout(p: Device.Profile)
		local u = p.hud
		local top = math.floor(10 * math.max(u, 1)) + (p.insetTop or 0)
		if p.kind == "phone" then
			-- Phones: left-aligned just under the menu row, a little smaller. Centred, the card
			-- covered the DIG button's corner on the iPhone 7 capture, and the thumb is on DIG
			-- when a catch happens; the stats column on the right stays clear too.
			fit.Scale = u * 0.92
			root.AnchorPoint = Vector2.zero
			root.Position = UDim2.fromOffset(math.floor(10 * math.max(u, 1)) + 6, top + 88 * u)
		else
			-- tablets: under the HUD's menu row (centred under the depth gauge, the card hid
			-- SHOP and REBIRTH on the iPad capture); desktop: under the gauge, clear of the
			-- left column
			fit.Scale = u
			root.AnchorPoint = Vector2.new(0.5, 0)
			local below = if p.touch then 122 + 16 + 88 + 18 else 108
			root.Position = UDim2.new(0.5, 0, 0, top + below * u)
		end
	end

	return {
		root = root,
		show = show,
		hide = function()
			root.Visible = false
		end,
		layout = layout,
	}
end

return CatchCard
