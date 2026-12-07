--!strict
-- Dig for Animals: Gui/SmashHud
-- Install: StarterPlayerScripts/Client/Gui/SmashHud (ModuleScript)
--
-- Boulder Smash (draft, round 4, 2026-12-01): what the HUD shows at your training boulder.
-- Decisions Q18 (depth only from Dig Power) and Q19 (hold to start, it smashes by itself until
-- STOP; boulders are upgraded with coins). The rules come from GameConfig.Smash and the old
-- SmashController: states Off, On, Warn (the last 30 s before the 10-minute presence pause) and
-- Paused; every 12th smash cracks the boulder for x4.
--   card     your boulder on a plate, the state ("SMASHING!", "STILL THERE?", "PAUSED",
--            "BOULDER SMASH"), "+N DIG POWER a smash", the crack meter (12 studs, the 12th gold),
--            and when the next biome opens (or the pause countdown)
--   upgrade  UPGRADE BOULDER with the next boulder and its price; it takes the Odds button's slot
--            while you are at the station (Hud.setMode("smash") hides Odds: odds are about dens)
-- The round action button is Hud's (Hud.setAction: SMASH, STOP, KEEP GOING). Card placement
-- matches the catch card: phones under the menu row on the left (the move stick and the action
-- button stay clear), tablets under the menu row in the middle, desktop under the depth gauge.
-- Renders data handed to set(); the server owns smashing. Not wired into the game yet.

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)
local Assets = require(script.Parent.Assets)

local SmashHud = {}

export type State = {
	mode: string, -- "off" | "on" | "warn" | "paused"
	boulder: { id: string, name: string, tier: number, perSmash: number, color: Color3 },
	crack: number, -- smashes since the last crack, 0 .. crackEvery - 1
	crackEvery: number,
	crackMultiplier: number,
	nextBiome: string?, -- nil = every biome is open
	eta: string?, -- "3 min 20 s"
	warnLeft: number?, -- seconds before the pause (mode "warn")
	upgrade: { name: string, price: number, affordable: boolean }?, -- nil = the best boulder
	multiplier: number?, -- round 24: the training multiplier you own (2, 4 .. 64); perSmash is the boulder's own number
}
export type SmashHud = {
	root: Frame,
	set: (State) -> (),
	layout: (Device.Profile) -> (),
	upgradeButton: TextButton,
}

local W, H = 440, 136
local METER = 12

local SUFFIXES = { "", "K", "M", "B", "T" }
local function short(value: number): string
	local n = math.floor(value)
	if n < 1000 then
		return tostring(n)
	end
	local i, s = 1, n
	while s >= 1000 and i < #SUFFIXES do
		s /= 1000
		i += 1
	end
	local digits = if s >= 100 then 0 elseif s >= 10 then 1 else 2
	local f = 10 ^ digits
	local text = string.format("%." .. digits .. "f", math.floor(s * f) / f)
	if text:find("%.") then
		text = text:gsub("0+$", ""):gsub("%.$", "")
	end
	return text .. SUFFIXES[i]
end

function SmashHud.new(gui: ScreenGui): SmashHud
	-------------------------------------------------------------------- card
	local root = Kit.frame({ Name = "SmashCard", AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(W, H), ZIndex = 10, Parent = gui })
	local fit = Kit.new("UIScale", { Name = "Fit", Parent = root })
	Kit.shadow(root, 5, 18, 0.5)
	local card = Kit.frame({ Name = "Card", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), ClipsDescendants = true, ZIndex = 10, Parent = root })
	Kit.corner(card, 18)
	local edge = Kit.stroke(card, 3.5)
	Kit.gradient(card, Theme.Color.BodyTop, Theme.Color.BodyBottom)
	local studs = Kit.tile("stud", 26, { ImageTransparency = 0.9, ZIndex = 10, Parent = card })
	Kit.corner(studs, 18)
	local rim = Kit.frame({ Name = "Rim", Position = UDim2.fromOffset(3, 3), Size = UDim2.new(1, -6, 1, -6), ZIndex = 10, Parent = card })
	Kit.corner(rim, 15)
	local rimStroke = Kit.stroke(rim, 3, Theme.Color.CrateBottom)

	-- your boulder on a plate
	local plate = Kit.frame({ Name = "Plate", Position = UDim2.fromOffset(12, 12), Size = UDim2.fromOffset(112, 112), BackgroundColor3 = Color3.new(1, 1, 1), ClipsDescendants = true, ZIndex = 11, Parent = card })
	Kit.corner(plate, 14)
	Kit.stroke(plate, 2.5)
	local plateGradient = Kit.gradient(plate, Color3.new(1, 1, 1), Color3.new(1, 1, 1))
	local burst = Kit.image("sunburst", { Name = "Burst", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(240, 240), ImageTransparency = 0.45, ZIndex = 11, Parent = plate })
	Kit.spin(burst, Theme.Motion.sunburstSpeed * 2)
	local rock = Kit.image("boulder_Clod", { Name = "Boulder", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.54), Size = UDim2.fromOffset(100, 100), ZIndex = 12, Parent = plate })
	local tierChip = Kit.frame({ Name = "Tier", Position = UDim2.fromOffset(6, 6), Size = UDim2.fromOffset(32, 32), BackgroundColor3 = Theme.Ink, BackgroundTransparency = 0.15, ZIndex = 13, Parent = plate })
	Kit.round(tierChip)
	local tierText = Kit.text({ Text = "1", TextSize = 20, Font = "Display", Stroke = 0, ZIndex = 14, Parent = tierChip })
	-- round 24: the training multiplier you own, a gold plate on the boulder's corner (Body font: a small x)
	local boostPlate = Kit.frame({ Name = "Boost", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -5, 1, -5), Size = UDim2.fromOffset(0, 28), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Theme.Color.Coin, Rotation = -6, Visible = false, ZIndex = 13, Parent = plate })
	Kit.corner(boostPlate, 9)
	Kit.stroke(boostPlate, 2.5)
	Kit.new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), Parent = boostPlate })
	local boostText = Kit.text({ Text = "", Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 21, Font = "Body", Color = Theme.Ink, Stroke = 0, ZIndex = 14, Parent = boostPlate })

	-- the words
	local x0 = 138
	local title = Kit.text({ Name = "Title", Text = "", Position = UDim2.fromOffset(x0, 8), Size = UDim2.new(1, -x0 - 100, 0, 32), TextSize = 28, Font = "Display", Stroke = 3, X = "left", ZIndex = 12, Parent = card })
	title.TextScaled = true -- "BOULDER SMASH" is wider than the space at 28
	Kit.new("UITextSizeConstraint", { MaxTextSize = 28, MinTextSize = 21, Parent = title })
	local stateHolder = Kit.frame({ Name = "State", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 12), Size = UDim2.fromOffset(90, 26), ZIndex = 12, Parent = card })
	local pill = Kit.frame({ Name = "Gain", Position = UDim2.fromOffset(x0, 44), Size = UDim2.fromOffset(0, 30), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Color3.fromRGB(18, 20, 40), BackgroundTransparency = 0.25, ZIndex = 12, Parent = card })
	Kit.round(pill)
	Kit.padding(pill, 6, 0, 12, 0)
	local pillRow = Kit.frame({ Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 12, Parent = pill })
	Kit.list(pillRow, true, 5)
	Kit.image("icon_hammer", { Size = UDim2.fromOffset(26, 26), LayoutOrder = 1, ZIndex = 13, Parent = pillRow })
	-- Every text here is 19 units or more: on phones the card draws at 0.92 of the HUD scale,
	-- 0.644 on the smallest phone, and 19 units is 12.2 px there (the first 15-unit chip drew 9.7).
	local gainText = Kit.text({ Text = "", Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 19, Font = "Display", Color = Color3.fromRGB(255, 200, 110), Stroke = 2, LayoutOrder = 2, ZIndex = 13, Parent = pillRow })
	Kit.text({ Text = "A SMASH", Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 19, Font = "Body", Color = Color3.fromRGB(205, 210, 238), Stroke = 0, LayoutOrder = 3, ZIndex = 13, Parent = pillRow })
	-- the crack meter: one stud per smash, the last one gold
	local meter = Kit.frame({ Name = "Crack", Position = UDim2.fromOffset(x0, 80), Size = UDim2.new(1, -x0 - 12, 0, 22), ZIndex = 12, Parent = card })
	Kit.list(meter, true, 2)
	local studsOn: { Frame } = {}
	for i = 1, METER do
		local s = Kit.frame({ Name = "Stud" .. i, Size = UDim2.fromOffset(13, 15), BackgroundColor3 = Color3.fromRGB(60, 66, 104), LayoutOrder = i, ZIndex = 12, Parent = meter })
		Kit.corner(s, 4)
		Kit.stroke(s, 2)
		studsOn[i] = s
	end
	local crackText = Kit.text({ Name = "CrackText", Text = "", Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 19, Font = "Display", Color = Theme.Color.Coin, Stroke = 2, LayoutOrder = METER + 1, ZIndex = 13, Parent = meter })
	local footer = Kit.text({ Name = "Footer", Text = "", Position = UDim2.fromOffset(x0, 105), Size = UDim2.new(1, -x0 - 12, 0, 24), TextSize = 19, Font = "Body", Stroke = 2, X = "left", Rich = true, ZIndex = 12, Parent = card })

	-------------------------------------------------------------------- upgrade button
	local upgradeHolder = Kit.frame({ Name = "SmashUpgrade", Size = UDim2.fromOffset(232, 64), ZIndex = 10, Parent = gui })
	local upgradeFit = Kit.new("UIScale", { Name = "Fit", Parent = upgradeHolder })
	local upgrade = Kit.button({ Name = "Upgrade", Swatch = "Green", Size = UDim2.fromScale(1, 1), Corner = 12, Lip = 6, ZIndex = 10, Parent = upgradeHolder })
	upgrade.content:ClearAllChildren()
	local upTop = Kit.text({ Text = "UPGRADE BOULDER", Position = UDim2.fromOffset(0, 4), Size = UDim2.new(1, 0, 0, 24), TextSize = 19, Font = "Display", Stroke = 2.5, ZIndex = 12, Parent = upgrade.content })
	local upRow = Kit.frame({ Position = UDim2.fromOffset(0, 28), Size = UDim2.new(1, 0, 0, 24), ZIndex = 12, Parent = upgrade.content })
	Kit.list(upRow, true, 4, "center")
	local upName = Kit.text({ Text = "", Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 18, Font = "Body", Stroke = 2, LayoutOrder = 1, ZIndex = 12, Parent = upRow })
	local upCoin = Kit.image("icon_coin", { Size = UDim2.fromOffset(22, 22), LayoutOrder = 2, ZIndex = 12, Parent = upRow })
	local upPrice = Kit.text({ Text = "", Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 18, Font = "Display", Color = Theme.Color.Coin, Stroke = 2, LayoutOrder = 3, ZIndex = 12, Parent = upRow })

	-------------------------------------------------------------------- state
	local function set(s: State)
		local warn = s.mode == "warn"
		local on = s.mode == "on" or warn
		title.Text = if s.mode == "on" then "SMASHING!" elseif warn then "STILL THERE?" elseif s.mode == "paused" then "PAUSED" else "BOULDER SMASH"
		title.TextColor3 = if warn then Theme.Color.Coin else Color3.new(1, 1, 1)
		for _, child in stateHolder:GetChildren() do
			child:Destroy()
		end
		local chipText, chipColor = "READY", Color3.fromRGB(110, 120, 160)
		if s.mode == "on" then
			chipText, chipColor = "AUTO", Theme.Swatch.Green.bottom
		elseif warn then
			chipText, chipColor = `{s.warnLeft or 0} s`, Theme.Swatch.Orange.bottom
		elseif s.mode == "paused" then
			chipText, chipColor = "PAUSED", Color3.fromRGB(110, 120, 160)
		end
		Kit.chip({ Parent = stateHolder, Text = chipText, Color = chipColor, Height = 30, TextSize = 19, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), ZIndex = 13 })
		rimStroke.Color = if warn then Theme.Color.Coin else Theme.Color.CrateBottom
		rimStroke.Thickness = if warn then 4 else 3
		edge.Thickness = if warn then 4 else 3.5
		local c = s.boulder.color
		plateGradient.Color = ColorSequence.new(c:Lerp(Color3.new(1, 1, 1), 0.7), c:Lerp(Color3.new(1, 1, 1), 0.35))
		burst.Visible = on
		Assets.Apply(rock, "boulder_" .. s.boulder.id)
		tierText.Text = tostring(s.boulder.tier)
		local boost = s.multiplier or 1
		boostPlate.Visible = boost > 1
		boostText.Text = `x{boost}`
		gainText.Text = `+{short(s.boulder.perSmash * boost)} DIG POWER`
		local every = math.max(s.crackEvery, 1)
		for i, stud in studsOn do
			stud.Visible = i <= every
			local filled = i <= s.crack
			local last = i == every
			stud.BackgroundColor3 = if filled then (if last then Theme.Color.Coin else Theme.Swatch.Orange.top) elseif last then Color3.fromRGB(120, 100, 60) else Color3.fromRGB(60, 66, 104)
		end
		crackText.Text = `CRACK x{s.crackMultiplier}`
		-- short lines: at 19 units about 30 characters fit beside the boulder
		if warn then
			footer.Text = `Pausing in <font color="#FFD648">{s.warnLeft or 0} s!</font>`
		elseif s.mode == "paused" then
			footer.Text = "Tap SMASH to go on."
		elseif s.nextBiome then
			footer.Text = `<font color="#FFD648">{string.upper(s.nextBiome)}</font> in {s.eta or "?"}`
		else
			footer.Text = "Every biome is open!"
		end
		-- the upgrade button
		if s.upgrade then
			upgradeHolder.Visible = true
			upTop.Text = "UPGRADE BOULDER"
			upName.Text = s.upgrade.name
			upPrice.Text = short(s.upgrade.price)
			upCoin.Visible = true
			upPrice.Visible = true
			Kit.setSwatch(upgrade, if s.upgrade.affordable then "Green" else "Grey")
			upPrice.TextColor3 = if s.upgrade.affordable then Theme.Color.Coin else Color3.fromRGB(255, 205, 200)
		else
			upTop.Text = "BEST BOULDER!"
			upName.Text = s.boulder.name
			upCoin.Visible = false
			upPrice.Visible = false
			Kit.setSwatch(upgrade, "Yellow")
		end
	end

	-------------------------------------------------------------------- layout
	local function layout(p: Device.Profile)
		local u = p.hud
		local edgePx = math.floor(10 * math.max(u, 1))
		local top = edgePx + (p.insetTop or 0)
		if p.kind == "phone" then
			fit.Scale = u * 0.92
			root.AnchorPoint = Vector2.zero
			root.Position = UDim2.fromOffset(edgePx + 6, top + 88 * u)
			-- the Odds slot (Hud, phones): under the stats on the right; full HUD scale so the
			-- button stays 44 px tall on the smallest phone
			upgradeFit.Scale = u
			upgradeHolder.AnchorPoint = Vector2.new(1, 0)
			upgradeHolder.Position = UDim2.new(1, -edgePx, 0, top + (122 + 14) * u)
		else
			fit.Scale = u
			root.AnchorPoint = Vector2.new(0.5, 0)
			local below = if p.touch then 122 + 16 + 88 + 18 else 108
			local y = top + below * u
			-- clear UPGRADE BOULDER (232 x 64 in the Odds slot): on the iPad the card's top-right corner ran 15 px
			-- under it (found by round 11's stricter check), so the card drops below the button when they meet
			local area = gui.AbsoluteSize
			local cardRight = area.X / 2 + W * u / 2
			local slotLeft = area.X - edgePx - 232 * u
			local slotBottom = area.Y * 0.42 + 32 * u
			if cardRight > slotLeft - 8 and y < slotBottom + 8 then
				y = slotBottom + 8
			end
			root.Position = UDim2.new(0.5, 0, 0, y)
			upgradeFit.Scale = u
			upgradeHolder.AnchorPoint = Vector2.new(1, 0.5)
			upgradeHolder.Position = UDim2.new(1, -edgePx, 0.42, 0)
		end
	end

	return { root = root, set = set, layout = layout, upgradeButton = upgrade.button }
end

return SmashHud
