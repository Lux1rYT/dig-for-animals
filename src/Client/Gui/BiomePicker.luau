--!strict
-- Dig for Animals: Gui/BiomePicker
-- Install: StarterPlayerScripts/Client/Gui/BiomePicker (ModuleScript)
--
-- The biome picker (draft, GUI round 32, 2026-12-07). Max, through the master chat ("Go with your picks"): every
-- throw goes to the deepest open biome; the picker lets a player throw into a shallower biome to chase its rares,
-- as the old DIG TO picker did (DiveHud, round 5, shelved with ending A in round 21). Two parts:
--   chip    on the HUD, above the big DIG in the bottom centre (where round 20 put the old picker): DIG TO and the
--           target biome's name on a strip of its banner, a DEEPEST pill while it is the deepest open biome, a
--           GOLD RUSH! sticker while that biome has one. A tap opens the panel. It shows with the big DIG (on mouse
--           screens DIG shows only at the pit). Max (G38, 2026-12-07): it shows from the first throw on, not only once
--           a second biome opens; it hides only while the guide's first throw runs (DIG shows alone then, and the
--           server sends that throw to biome 1) and while the dig bar runs (DIG is the compact one then).
--   panel   DIG TO: one banner card per biome (Theme.Biomes' ten, the Index's pixel-art banners), two across. An
--           open card shows the luck a throw lands with there and the level it lands in, the
--           biome's rarest animal (a silhouette with "???" until found, its rarity in words, its base "1 in N" from
--           GameConfig.Roll.oneIn) and, when the server sends it, that animal's odds for you there. The picked card
--           has a green edge and DIGGING HERE; the deepest open one says DEEPEST; a Gold Rush biome gets its sticker.
--           A locked card is veiled with a lock and what opens it ("Needs 15K Dig Power"); a biome the world does not
--           have yet says COMING SOON. Under the cards: ALWAYS DEEPEST (on: the target follows the deepest open biome,
--           also when a new one opens) and the trade in one line.
-- The pick goes to the server with each throw (Net.Request("Dive.Start", wanted); DiveService clamps it to the open
-- ones and keeps nothing); this only reports presses: `pressed` fires ("pick", index), ("locked", index) or ("auto",
-- on). A locked card answers a tap itself (a wobble, its gate line flashing gold), so "locked" needs no toast. The
-- controller's rules (the game-code chat, 2026-12-07): ALWAYS DEEPEST on is DiveController's chosenTarget =
-- nil (it follows a new biome when one opens); picking a shallower card turns it off, and the pick then stays when a
-- new biome opens; the pick lasts the session, ALWAYS DEEPEST is a saved setting (on by default). Lock state from
-- World.rows() and the DigPower / OpenLayer attributes (open: index <= OpenLayer; locked: "Needs levelPower[1] Dig
-- Power"; biomes the world does not have: COMING SOON, never GameConfig.FutureBiomes' placeholder numbers). Renders
-- data handed to set(); decides nothing.
-- Sizes in design units: panel text 17 units or more (12.7 px at the smallest phone's 0.747), taps 60 units or more;
-- the chip at the HUD scale (0.70 on the smallest phone): text 18 or more, its tap 72 units tall.
-- Status: approved (G38, 2026-12-07; Max: "Everything looks good"); run in the UI preview place with sample data; the
-- game-code chat wires it.

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)
local Assets = require(script.Parent.Assets)
local Motion = require(script.Parent.Motion)

local BiomePicker = {}

export type Rare = {
	id: string, -- the animal's id: its picture is "animal_" .. id
	name: string,
	rarity: string, -- GameConfig.RarityOrder name
	found: boolean, -- false: a black silhouette and "???"
	base: string, -- "1 in 800" (GameConfig.Roll.oneIn)
}
export type Biome = {
	id: string, -- Theme.Biomes id: the banner art is "banner_" .. id
	name: string,
	chip: Color3,
	state: string, -- "open" | "locked" | "soon"
	gate: string?, -- a locked biome: what opens it ("Needs 15K Dig Power")
	-- the server's numbers, from Den.GetOdds' layers[i] (the game-code chat, 2026-12-07: the same computeFinals as the
	-- roll, so they match it): the total luck at the throw's landing spot (shovel, snack, Lucky Boost and the depth
	-- factor) and the rarest animal's "1 in N" for this player there ("1 in 65"). nil: not drawn
	landLuck: number?,
	rarestHere: string?,
	level: number?, -- an open biome: the level a throw lands in (1 .. 3)
	rare: Rare?, -- the biome's rarest animal (nil for "soon")
	rush: string?, -- a Gold Rush there: its time left ("4:12")
}
export type State = {
	biomes: { Biome },
	picked: number, -- the target biome's index
	deepest: number, -- the deepest open biome's index
	auto: boolean, -- ALWAYS DEEPEST
	scrollTo: number?, -- the card to bring into view (default: the picked one); 0 = the bottom of the list
}
export type ChipState = { biome: Biome, deepest: boolean }

export type Picker = {
	root: Frame,
	set: (State) -> (),
	layout: (Device.Profile) -> (),
	open: () -> (),
	close: () -> (),
	closeButton: TextButton,
	pressed: BindableEvent, -- ("pick", index) | ("locked", index) | ("auto", on)
}
export type Chip = {
	root: Frame,
	set: (ChipState) -> (),
	show: (boolean) -> (),
	layout: (Device.Profile) -> (),
	bottomTaken: () -> number, -- px the chip takes above the bottom of the screen (0 when hidden): Toasts.setLift
	pressed: BindableEvent, -- fires () on a tap: open the panel
}

local WIDTH = 880
-- two card sizes: wide (tablets and computers, 380 units or more a card) and compact (phones, two narrower columns
-- so four biomes show at once; the landing level is left off)
local CARD_H, CARD_H_COMPACT = 146, 128
local GAP = 14
local BAR_H = 68
local LIST_TOP = 14 -- under the close button's lower edge, 8 px or more on every phone
local RARE = { wide = Vector2.new(112, 128), compact = Vector2.new(100, 112) }
local WHITE = Color3.new(1, 1, 1)
local CREAM = Color3.fromRGB(255, 245, 220)
local ROMAN = { "I", "II", "III", "IV", "V" }

local function clear(container: Instance)
	for _, child in container:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

local function lightOf(rarity: string): Color3
	if rarity == "Secret" then
		return WHITE
	end
	return (Theme.Rarity[rarity] or Theme.Rarity.Common):Lerp(WHITE, 0.12)
end

-- a see-through ink wash from the left edge, so white words read on the bright banners
local function wash(parent: GuiObject, z: number, strength: number)
	local shade = Kit.frame({ Name = "Wash", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Ink, BackgroundTransparency = 0, ZIndex = z, Parent = parent })
	Kit.corner(shade, 14)
	Kit.new("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1 - strength),
			NumberSequenceKeypoint.new(0.55, 1 - strength * 0.55),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Parent = shade,
	})
	return shade
end

-- The biome's rarest animal on a scrap of the Index's paper: RAREST, its picture (a silhouette until found), its
-- rarity in words and its base odds.
local function rareCard(parent: GuiObject, b: Biome, z: number, compact: boolean)
	local rare = b.rare
	if not rare then
		return
	end
	local dims = if compact then RARE.compact else RARE.wide
	local pic = if compact then 48 else 58
	local card = Kit.frame({ Name = "Rare", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(dims.X, dims.Y), BackgroundColor3 = Theme.Color.Paper, Rotation = 2, ZIndex = z, Parent = parent })
	Kit.corner(card, 12)
	Kit.stroke(card, 3, Theme.Rarity[rare.rarity] and (Theme.Rarity[rare.rarity] :: Color3):Lerp(Theme.Ink, 0.35) or nil)
	local grain = Kit.tile("paper", 128, { ImageTransparency = 0.3, ZIndex = z, Parent = card })
	Kit.corner(grain, 12)
	Kit.text({ Name = "Label", Text = "RAREST", Position = UDim2.fromOffset(0, 4), Size = UDim2.new(1, 0, 0, 20), TextSize = 17, Font = "Display", Color = Theme.Color.PaperInk, Stroke = 0, ZIndex = z + 2, Parent = card })
	local img = Kit.image("animal_" .. rare.id, { Name = "Animal", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 24), Size = UDim2.fromOffset(pic, pic), ZIndex = z + 2, Parent = card })
	if not rare.found then
		img.ImageColor3 = Color3.fromRGB(10, 6, 6)
		img.ImageTransparency = 0.04
		Kit.text({ Name = "Unknown", Text = "???", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 24 + pic / 2), Size = UDim2.fromOffset(60, 24), TextSize = 22, Font = "Display", Color = WHITE, Stroke = 2.5, ZIndex = z + 3, Parent = card })
	end
	Kit.text({ Name = "Rarity", Text = string.upper(rare.rarity), Position = UDim2.fromOffset(2, dims.Y - 44), Size = UDim2.new(1, -4, 0, 20), TextSize = 17, Font = "Display", Color = lightOf(rare.rarity), Stroke = 2, ZIndex = z + 2, Parent = card })
	Kit.text({ Name = "Odds", Text = rare.base, Position = UDim2.fromOffset(2, dims.Y - 24), Size = UDim2.new(1, -4, 0, 20), TextSize = 17, Font = "Body", Color = Theme.Color.PaperInk, Stroke = 0, ZIndex = z + 2, Parent = card })
end

-- A locked card's "no": the card wobbles 3 degrees for 0.32 s (Reduced Motion: none) and its gate line flashes gold.
local function nudge(holder: GuiObject, gate: TextLabel?)
	local reduced = Motion.reduced()
	Motion.run(function(t: number)
		local u = math.min(t / 0.32, 1)
		if not reduced then
			holder.Rotation = math.sin(u * math.pi * 4) * 3 * (1 - u)
		end
		if gate then
			gate.TextColor3 = Theme.Color.Coin:Lerp(CREAM, math.min(t / 0.6, 1))
		end
		if t >= 0.6 then
			holder.Rotation = 0
			return true
		end
		return false
	end, holder)
end

function BiomePicker.new(gui: ScreenGui): Picker
	local panel = Kit.panel({ Name = "BiomePicker", Title = "DIG TO", Icon = "icon_shovel", IconSize = 96, Width = WIDTH, Body = "Dark", Parent = gui })
	local body = panel.body
	local pressed = Instance.new("BindableEvent")
	-- the cards; 26 units of padding on top so the stickers on the first row's top edge are not cut
	local list = Kit.scroll({ Name = "List", Position = UDim2.fromOffset(8, LIST_TOP), Size = UDim2.new(1, -12, 1, -(BAR_H + LIST_TOP + 20)), ZIndex = 5, Parent = body })
	Kit.padding(list, 6, 26, 16, 12)
	local grid = Kit.new("UIGridLayout", { CellSize = UDim2.fromOffset(400, CARD_H), CellPadding = UDim2.fromOffset(GAP, GAP + 14), SortOrder = Enum.SortOrder.LayoutOrder, Parent = list })

	-- ALWAYS DEEPEST and the trade, under the cards. Max's real odds (2026-12-07): depth luck starts again at x1 at every
	-- biome's top (x5.36 at its bottom), so a deeper biome means rarer animals, not more luck
	local bar = Kit.frame({ Name = "Bar", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -8), Size = UDim2.new(1, -20, 0, BAR_H), BackgroundColor3 = Theme.Color.BodyCard, BackgroundTransparency = 0.1, ZIndex = 6, Parent = body })
	Kit.corner(bar, 14)
	Kit.stroke(bar, 3)
	local toggle = Kit.toggle({ Parent = bar, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 8, 0.5, 0), On = true, ZIndex = 7 })
	Kit.text({ Name = "Auto", Text = "ALWAYS DEEPEST", Position = UDim2.fromOffset(144, 6), Size = UDim2.new(1, -156, 0, 28), TextSize = 22, Font = "Display", Stroke = 2.5, X = "left", ZIndex = 7, Parent = bar })
	local trade = Kit.text({ Name = "Trade", Text = "Each biome has its own animals. Deeper biomes have rarer ones.", Position = UDim2.fromOffset(144, 36), Size = UDim2.new(1, -156, 0, 24), TextSize = 18, Font = "Body", Color = CREAM, Stroke = 2, X = "left", ZIndex = 7, Parent = bar })
	trade.TextTruncate = Enum.TextTruncate.AtEnd
	toggle.changed.Event:Connect(function(on: boolean)
		pressed:Fire("auto", on)
	end)

	local state: State? = nil
	local cardW = 400
	local compact = false

	local function card(s: State, b: Biome, i: number)
		local picked = s.picked == i and b.state == "open"
		local open = b.state == "open"
		local gate: TextLabel? = nil
		local holder = Kit.new("TextButton", { Name = "Biome_" .. i, Text = "", AutoButtonColor = false, BackgroundTransparency = 1, LayoutOrder = i, ZIndex = 6, Parent = list })
		Kit.shadow(holder, 5, 14, 0.5)
		local face = Kit.frame({ Name = "Face", Size = UDim2.fromScale(1, 1), BackgroundColor3 = b.chip:Lerp(Color3.new(0, 0, 0), 0.5), ClipsDescendants = true, ZIndex = 6, Parent = holder })
		Kit.corner(face, 14)
		local art = Kit.image("banner_" .. b.id, { Name = "Art", Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Crop, ZIndex = 6, Parent = face })
		art.ResampleMode = Enum.ResamplerMode.Pixelated
		Kit.corner(art, 14)
		wash(face, 7, if open then 0.72 else 0.5)
		if not open then
			local veil = Kit.frame({ Name = "Veil", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Ink, BackgroundTransparency = if b.state == "soon" then 0.25 else 0.4, ZIndex = 8, Parent = face })
			Kit.corner(veil, 14)
		end
		-- the edge: green and thick on the picked card
		local edge = Kit.frame({ Name = "Edge", Size = UDim2.fromScale(1, 1), ZIndex = 12, Parent = holder })
		Kit.corner(edge, 14)
		Kit.stroke(edge, if picked then 5 else 3, if picked then Theme.Swatch.Green.top else nil)

		-- the name (a lock in front of a locked one), fitted to the room left of the rare card
		local leftW = cardW - (if compact then RARE.compact.X else RARE.wide.X) - 34
		local lockW = if open then 0 else 34
		local size = Kit.fitName(b.name, leftW - lockW, if compact then 26 else 30, 18, "Display")
		local nameRow = Kit.frame({ Name = "Name", Position = UDim2.fromOffset(14, 14), Size = UDim2.fromOffset(leftW, 36), ZIndex = 9, Parent = face })
		Kit.list(nameRow, true, 6).VerticalAlignment = Enum.VerticalAlignment.Center
		if not open then
			Kit.image("icon_lock", { Size = UDim2.fromOffset(28, 28), LayoutOrder = 1, ZIndex = 9, Parent = nameRow })
		end
		Kit.text({ Text = b.name, Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = size, Font = "Display", Stroke = 3.5, X = "left", LayoutOrder = 2, ZIndex = 9, Parent = nameRow })

		if open then
			-- the luck a throw lands with there and the level it lands in
			local row = Kit.frame({ Name = "Luck", Position = UDim2.fromOffset(12, 56), Size = UDim2.fromOffset(leftW, 32), ZIndex = 9, Parent = face })
			Kit.list(row, true, 8).VerticalAlignment = Enum.VerticalAlignment.Center
			local luck = Kit.frame({ Name = "LuckChip", Size = UDim2.fromOffset(0, 32), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Theme.Swatch.Green.bottom, LayoutOrder = 1, ZIndex = 9, Parent = row })
			Kit.round(luck)
			Kit.stroke(luck, 2.5)
			Kit.padding(luck, 6, 0, 10, 0)
			Kit.list(luck, true, 4).VerticalAlignment = Enum.VerticalAlignment.Center
			Kit.image("icon_clover", { Size = UDim2.fromOffset(24, 24), LayoutOrder = 1, ZIndex = 10, Parent = luck })
			Kit.text({ Text = `{Kit.luckText(b.landLuck or 1)} LUCK`, Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 18, Font = "Display", Stroke = 2, LayoutOrder = 2, ZIndex = 10, Parent = luck })
			if b.level and not compact then
				Kit.chip({ Parent = row, Text = `LEVEL {ROMAN[b.level] or tostring(b.level)}`, Color = Theme.Swatch.Dark.bottom, Height = 32, TextSize = 17, LayoutOrder = 2, ZIndex = 9 })
			end
			-- the rarest animal's odds for you there (the server's number), when sent
			if b.rarestHere then
				Kit.text({ Name = "ForYou", Text = `For you: {b.rarestHere}`, Position = UDim2.fromOffset(14, if compact then 94 else 98), Size = UDim2.fromOffset(leftW, 24), TextSize = 19, Font = "Body", Color = Theme.Color.Coin, Stroke = 2.5, X = "left", ZIndex = 9, Parent = face })
			end
		elseif b.state == "locked" then
			gate = Kit.text({ Name = "Gate", Text = b.gate or "Dig deeper to open it", Position = UDim2.fromOffset(14, 56), Size = UDim2.fromOffset(leftW, 52), TextSize = 19, Font = "Body", Color = CREAM, Stroke = 2.5, X = "left", Y = "top", Wrap = true, ZIndex = 9, Parent = face })
		end
		if b.state == "soon" then
			Kit.stamp({ Text = "COMING SOON", Color = Theme.Color.Section, Size = UDim2.fromOffset(178, 48), Position = UDim2.new(1, -18, 0.5, 6), AnchorPoint = Vector2.new(1, 0.5), Rotation = -6, TextSize = 22, ZIndex = 10, Parent = face })
		else
			rareCard(face, b, 10, compact)
		end

		-- stickers on the top edge (outside the face, so the face's clipping keeps them whole): DIGGING HERE on the
		-- left, DEEPEST and GOLD RUSH! on the right
		if picked then
			local tag = Kit.tag({ Text = "DIGGING HERE", Swatch = "Green", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(10, -8), Rotation = -4, TextSize = 18, Height = 30, ZIndex = 14, Parent = holder })
			tag.Name = "Picked"
		end
		local right = Kit.frame({ Name = "Stickers", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0, -8), Size = UDim2.fromOffset(0, 30), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 14, Parent = holder })
		Kit.list(right, true, 6, "right").VerticalAlignment = Enum.VerticalAlignment.Center
		if b.rush then
			local rush = Kit.tag({ Text = `GOLD RUSH! {b.rush}`, Swatch = "Yellow", Position = UDim2.new(), Rotation = 4, TextSize = 18, Height = 30, ZIndex = 14, Parent = right })
			rush.LayoutOrder = 1
		end
		if s.deepest == i and open then
			local deep = Kit.tag({ Text = "DEEPEST", Swatch = "Dark", Position = UDim2.new(), Rotation = 3, TextSize = 18, Height = 30, ZIndex = 14, Parent = right })
			deep.LayoutOrder = 2
		end

		Kit.pressable(holder, holder)
		holder.Activated:Connect(function()
			if open then
				if not picked then
					pressed:Fire("pick", i)
				end
			else
				-- a locked or coming-soon card answers on the card itself (round 32 wiring: a toast lifted over the chip
				-- landed mid-panel on a computer screen): a short "no" wobble, and the gate line flashes gold
				nudge(holder, gate)
				pressed:Fire("locked", i)
			end
		end)
	end

	local function render(s: State)
		state = s
		clear(list)
		for i, b in s.biomes do
			card(s, b, i)
		end
		toggle.set(s.auto)
		-- bring a card into view: the picked one unless scrollTo says otherwise (0: the bottom)
		local target = s.scrollTo or s.picked
		task.defer(function()
			if state ~= s then
				return
			end
			if target == 0 then
				list.CanvasPosition = Vector2.new(0, math.max(0, list.AbsoluteCanvasSize.Y - list.AbsoluteWindowSize.Y))
				return
			end
			local item = list:FindFirstChild("Biome_" .. target)
			if item and item:IsA("GuiObject") then
				-- CanvasPosition is in pixels: measure the card's place on screen
				local y = item.AbsolutePosition.Y - list.AbsolutePosition.Y + list.CanvasPosition.Y
				local room = list.AbsoluteWindowSize.Y - item.AbsoluteSize.Y
				list.CanvasPosition = Vector2.new(0, math.max(0, y - math.max(0, room / 2)))
			end
		end)
	end

	local function layout(p: Device.Profile)
		Kit.fitPanel(panel, p, gui, WIDTH, p.panelHeight)
		local width = panel.root.Size.X.Offset
		local inner = width - 28 - 12 - 6 - 16 - 8
		-- two columns everywhere (300 units a card at the least); wide cards from 380 units
		local cols = if inner >= 2 * 300 + GAP then 2 else 1
		cardW = math.floor((inner - (cols - 1) * GAP) / cols)
		compact = cardW < 380
		grid.CellSize = UDim2.fromOffset(cardW, if compact then CARD_H_COMPACT else CARD_H)
		if state then
			render(state)
		end
	end

	return {
		root = panel.root,
		set = render,
		layout = layout,
		open = function()
			Kit.open(panel.root, panel.pop)
		end,
		close = function()
			Kit.close(panel.root, panel.pop)
		end,
		closeButton = panel.close.button,
		pressed = pressed,
	}
end

-- The HUD's DIG TO chip, above the big DIG (Hud puts DIG in the bottom centre, Theme.Size.digW x digH, 8 units over
-- the edge). Its gui is a CoreUISafeInsets one, like the HUD's.
local CHIP_W, CHIP_H = 268, 72
function BiomePicker.chip(gui: ScreenGui): Chip
	local root = Kit.frame({ Name = "DigTo", AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(CHIP_W, CHIP_H), ZIndex = 10, Parent = gui })
	local fit = Kit.new("UIScale", { Name = "Fit", Parent = root })
	local button = Kit.new("TextButton", { Name = "Button", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 10, Parent = root })
	local visual = Kit.frame({ Name = "Visual", Size = UDim2.fromScale(1, 1), ZIndex = 10, Parent = button })
	Kit.shadow(visual, 4, 14, 0.5)
	local face = Kit.frame({ Name = "Face", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Ink, ClipsDescendants = true, ZIndex = 10, Parent = visual })
	Kit.corner(face, 16)
	local art = Kit.image("banner_BlossomValley", { Name = "Art", Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Crop, ZIndex = 10, Parent = face })
	art.ResampleMode = Enum.ResamplerMode.Pixelated
	Kit.corner(art, 16)
	wash(face, 11, 0.78)
	local edge = Kit.frame({ Name = "Edge", Size = UDim2.fromScale(1, 1), ZIndex = 16, Parent = visual })
	Kit.corner(edge, 16)
	Kit.stroke(edge, 3.5)
	-- DIG TO and the DEEPEST pill on the first line, the biome's name under them
	local top = Kit.frame({ Name = "Top", Position = UDim2.fromOffset(12, 6), Size = UDim2.new(1, -76, 0, 22), ZIndex = 13, Parent = face })
	Kit.list(top, true, 8).VerticalAlignment = Enum.VerticalAlignment.Center
	Kit.text({ Name = "DigTo", Text = "DIG TO", Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 19, Font = "Display", Color = CREAM, Stroke = 2.5, LayoutOrder = 1, ZIndex = 13, Parent = top })
	local deepest = Kit.frame({ Name = "Deepest", Size = UDim2.fromOffset(0, 22), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Theme.Swatch.Dark.bottom, LayoutOrder = 2, ZIndex = 13, Parent = top })
	Kit.round(deepest)
	Kit.stroke(deepest, 2)
	Kit.padding(deepest, 8, 0, 8, 0)
	Kit.text({ Text = "DEEPEST", Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 18, Font = "Display", Stroke = 0, ZIndex = 14, Parent = deepest })
	local name = Kit.text({ Name = "Biome", Text = "", Position = UDim2.fromOffset(12, 30), Size = UDim2.new(1, -76, 0, 34), TextSize = 28, Font = "Display", Stroke = 3, X = "left", ZIndex = 13, Parent = face })
	-- the change key on the right: a dark stud with the arrow pointing down (the list opens)
	local key = Kit.frame({ Name = "Change", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(52, 52), BackgroundColor3 = WHITE, ZIndex = 13, Parent = face })
	Kit.corner(key, 12)
	Kit.stroke(key, 3)
	Kit.gradient(key, Theme.Swatch.Dark.top, Theme.Swatch.Dark.bottom)
	Kit.image("icon_arrow", { Name = "Arrow", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(34, 34), Rotation = 90, ZIndex = 14, Parent = key })
	local rush = Kit.tag({ Text = "GOLD RUSH!", Swatch = "Yellow", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 8, 0, -4), Rotation = 6, TextSize = 18, Height = 28, ZIndex = 17, Parent = visual })
	rush.Visible = false
	Kit.pressable(button, visual)
	local pressed = Instance.new("BindableEvent")
	button.Activated:Connect(function()
		pressed:Fire()
	end)

	local lastProfile: Device.Profile? = nil
	local function layout(p: Device.Profile)
		lastProfile = p
		local u = p.hud
		fit.Scale = u
		-- DIG's top edge (Hud.placeDig: anchored at the bottom centre, edge + 8 units up, digH tall), and 32 units over
		-- it: DIG's shovel hops up out of the button every 2.6 s, and 12 or 20 px let its blade cross the chip's corner
		-- (on the wide tablet too)
		local edgePx = math.floor(10 * math.max(u, 1))
		local digTop = edgePx + 8 * u + Theme.Size.digH * u
		root.Position = UDim2.new(0.5, 0, 1, -(digTop + 32 * u))
	end

	return {
		root = root,
		set = function(s: ChipState)
			local b = s.biome
			Assets.Apply(art, "banner_" .. b.id)
			face.BackgroundColor3 = b.chip:Lerp(Color3.new(0, 0, 0), 0.5)
			name.Text = b.name
			name.TextSize = Kit.fitName(b.name, CHIP_W - 88, 28, 20, "Display")
			deepest.Visible = s.deepest
			rush.Visible = b.rush ~= nil
		end,
		show = function(on: boolean)
			root.Visible = on
		end,
		layout = layout,
		bottomTaken = function(): number
			if not root.Visible or not lastProfile then
				return 0
			end
			return gui.AbsoluteSize.Y - root.AbsolutePosition.Y + 6
		end,
		pressed = pressed,
	}
end

return BiomePicker
