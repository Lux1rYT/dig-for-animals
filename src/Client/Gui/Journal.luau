--!strict
-- Dig for Animals: Gui/Journal
-- Install: StarterPlayerScripts/Client/Gui/Journal (ModuleScript)
--
-- The animal index (round 13 redraw, 2026-12-02). Every biome is a banner: a pixel-art slice of
-- its ground (sky, surface, soil layers, burrows; one den has eyes in the dark) with its animals
-- as cards on the right. Found animals show in colour; the rest are black silhouettes with "???".
-- Every card says its rarity in words as well as in its edge colour. A bar under each banner
-- counts that biome ("Blossom Valley 5/6 - 83%"). Locked biomes are darkened and say what opens
-- them. Tapping an animal opens its card: photo, catch count, chance (the same "1 in N" as the
-- Odds panel), earnings, best catch, a note and the six mutations with their odds.
-- From Max's references (2026-12-02: biome banners with silhouette cards and a bar under each)
-- we take the conventions only; the banner art is our own (art/ui/make_dig_art.py).
-- Rounds 1 to 12 drew a ring-bound journal; its animal page lives on as the pop-up card.
-- Tabs: Animals, Mutations, Rewards (only Animals is drawn in this draft).
-- Sizes in design units; every text is 17 units or more (12.7 px on the smallest phone, scale
-- 0.747). Renders data handed to set(); no game state. Not wired into the game yet.

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)
local Assets = require(script.Parent.Assets)

local Journal = {}

export type Animal = {
	id: string,
	name: string,
	rarity: string,
	found: boolean,
	caught: number?,
	oneIn: string?, -- "1 in 12", from the server's odds
	base: string?, -- round 25 (D3): the animal's base odds, "1 in 800" (on its card in the grid, and CHANCE)
	income: string?, -- "+120/s"
	best: string?, -- best catch, "Golden Big"
	note: string?,
	mutations: { [string]: boolean }?,
}
export type Biome = {
	id: string?, -- Theme.Biomes id: picks the banner art (banner_<id>)
	name: string,
	chip: Color3,
	locked: boolean,
	gate: string?, -- what opens a locked biome ("2.5K Dig Power opens it")
	animals: { Animal },
}
export type Mutation = { id: string, color: Color3, oneIn: string }
export type State = {
	biomes: { Biome },
	biome: number, -- the biome scrolled to
	selected: string, -- the animal whose card is open (with detail)
	detail: boolean?, -- show the selected animal's card
	found: number,
	total: number,
	mutations: { Mutation },
}

export type Journal = {
	root: Frame,
	pop: UIScale,
	set: (State) -> (),
	layout: (Device.Profile) -> (),
	open: () -> (),
	close: () -> (),
	closeButton: TextButton,
}

local PAPER_INK = Theme.Color.PaperInk
local FAINT = Theme.Color.PaperFaint
local WHITE = Color3.new(1, 1, 1)

-- 11 units between cards: 8.2 px on the smallest phone (8 drew 6.6 px on the iPhone 7)
local CARD_W, CARD_H, GAP = 128, 100, 11 -- round 25: 84 before the odds line
local BANNER_H = 2 * CARD_H + GAP + 22
local BAR_H = 34
local TOP = 70 -- the tab row at the top of the body

-- Rarity colours made dark enough to read on paper.
local function inkOf(rarity: string): Color3
	local c = Theme.Rarity[rarity] or Theme.Rarity.Common
	if rarity == "Secret" then
		return Color3.fromRGB(40, 30, 50)
	elseif rarity == "Divine" then
		return Color3.fromRGB(168, 112, 14) -- round 25: its pale gold is too light on paper
	elseif rarity == "Celestial" then
		return Color3.fromRGB(28, 112, 170)
	end
	return c:Lerp(Color3.new(0, 0, 0), 0.32)
end

-- Rarity colours made light enough to read on the dark cards (Secret is near black: white).
local function lightOf(rarity: string): Color3
	if rarity == "Secret" then
		return WHITE
	end
	return (Theme.Rarity[rarity] or Theme.Rarity.Common):Lerp(WHITE, 0.12)
end

local function clear(container: Instance)
	for _, child in container:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

local function idOf(b: Biome): string
	if b.id then
		return b.id
	end
	local s = string.gsub(b.name, "%s", "")
	return s
end

function Journal.new(gui: ScreenGui): Journal
	local W = 900
	local panel = Kit.panel({ Name = "Journal", Title = "INDEX", Icon = "icon_book", IconSize = 108, Width = W, Body = "Dark", Parent = gui })
	local body = panel.body

	-------------------------------------------------------------------- tabs and the count
	local tabDefs = {
		{ name = "ANIMALS", swatch = "Red", icon = "icon_paw" },
		{ name = "MUTATIONS", swatch = "Green", icon = "icon_clover" },
		{ name = "REWARDS", swatch = "Blue", icon = "icon_chest" },
	}
	local tabRow = Kit.frame({ Name = "Tabs", Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 60), ZIndex = 6, Parent = body })
	Kit.list(tabRow, true, 12)
	for i, def in tabDefs do
		local active = i == 1
		-- 60 units tall: 44.8 px on the smallest phone
		local w = math.ceil(Kit.textWidth(def.name, 21, "Display")) + 70
		local b = Kit.button({ Name = def.name, Swatch = if active then def.swatch else "Dark", Size = UDim2.fromOffset(w, 60), Text = def.name, TextSize = 21, Icon = def.icon, IconSize = 28, Corner = 12, Lip = 6, LayoutOrder = i, ZIndex = 6, Parent = tabRow })
		b.button.Name = def.name
	end
	local countSign, countText = Kit.sign({ Name = "Count", Text = "0/0 FOUND", Height = 36, TextSize = 21, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 6), ZIndex = 7, Parent = body })
	local countBar = Kit.progress({ Size = UDim2.fromOffset(160, 14), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 48), Fill = 0, Swatch = "Green", Text = "", TextSize = 17, ZIndex = 7, Parent = body })
	countBar.text.Visible = false

	-------------------------------------------------------------------- the banners
	local scroller = Kit.scroll({ Name = "Biomes", Position = UDim2.fromOffset(0, TOP + 6), Size = UDim2.new(1, 0, 1, -TOP - 6), ScrollBarThickness = 8, ZIndex = 5, Parent = body })
	Kit.list(scroller, false, 16)
	Kit.padding(scroller, 12, 2, 24, 14)

	-------------------------------------------------------------------- the animal's card (pop-up)
	local scrim = Kit.new("TextButton", { Name = "Detail", Text = "", AutoButtonColor = false, BackgroundColor3 = Theme.Ink, BackgroundTransparency = 0.35, Size = UDim2.fromScale(1, 1), ZIndex = 20, Visible = false, Parent = body })
	-- round 22c: no tilt (it was -0.6): Roblox ignores ClipsDescendants under a rotated ancestor, and the mutations' grid
	-- now scrolls inside the card
	local card = Kit.frame({ Name = "Card", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(680, 334), BackgroundColor3 = Theme.Color.Paper, Rotation = 0, Active = true, ZIndex = 21, Parent = scrim })
	Kit.corner(card, 16)
	Kit.stroke(card, 3.5)
	local paperTile = Kit.tile("paper", 256, { Name = "Paper", ZIndex = 21, Parent = card })
	Kit.corner(paperTile, 16)
	local cardPop = Kit.new("UIScale", { Name = "Pop", Parent = card })

	local photo = Kit.frame({ Name = "Photo", Position = UDim2.fromOffset(18, 18), Size = UDim2.fromOffset(186, 206), BackgroundColor3 = Color3.fromRGB(255, 253, 247), Rotation = -3, ZIndex = 22, Parent = card })
	Kit.corner(photo, 6)
	Kit.stroke(photo, 2.5)
	local photoInner = Kit.frame({ Name = "Inner", Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 1, -44), BackgroundColor3 = WHITE, ClipsDescendants = true, ZIndex = 22, Parent = photo })
	Kit.corner(photoInner, 4)
	Kit.stroke(photoInner, 2)
	local photoGradient = Kit.gradient(photoInner, WHITE, WHITE)
	local burst = Kit.image("sunburst", { Name = "Burst", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.55), Size = UDim2.fromOffset(280, 280), ImageTransparency = 0.5, ZIndex = 22, Parent = photoInner })
	Kit.spin(burst, Theme.Motion.sunburstSpeed)
	local photoImage = Kit.image("animal_Bunny", { Name = "Animal", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromScale(0.96, 0.96), ZIndex = 23, Parent = photoInner })
	local caption = Kit.text({ Name = "Caption", Text = "", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -7), Size = UDim2.new(1, -12, 0, 26), TextSize = 20, Font = "Display", Color = Color3.fromRGB(46, 150, 46), Stroke = 0, ZIndex = 23, Parent = photo })
	Kit.tape(photo, UDim2.new(0, 10, 0, 4), 50, -38, 24)
	Kit.tape(photo, UDim2.new(1, -10, 0, 4), 50, 38, 24)

	local _, nameText = Kit.sign({ Name = "Name", Text = "???", Height = 46, TextSize = 30, Position = UDim2.fromOffset(222, 14), Rotation = -1, ZIndex = 23, Parent = card })
	local stampHolder = Kit.frame({ Name = "Stamp", Size = UDim2.fromScale(1, 1), ZIndex = 22, Parent = card })
	local stats = Kit.frame({ Name = "Stats", Position = UDim2.fromOffset(222, 104), Size = UDim2.new(1, -240, 0, 54), ZIndex = 22, Parent = card })
	local function stat(x: number, heading: string, color: Color3): TextLabel
		Kit.text({ Text = heading, Position = UDim2.new(x, 0, 0, 0), Size = UDim2.new(1 / 3, -6, 0, 20), TextSize = 17, Font = "Body", Color = FAINT, Stroke = 0, X = "left", ZIndex = 22, Parent = stats })
		return Kit.text({ Text = "", Position = UDim2.new(x, 0, 0, 20), Size = UDim2.new(1 / 3, -6, 0, 30), TextSize = 25, Font = "Display", Color = color, Stroke = 0, X = "left", ZIndex = 22, Parent = stats })
	end
	local chanceLabel = stat(0, "CHANCE", PAPER_INK)
	-- round 25: the body font ("1 in 2.4Qa" keeps its small letters; Luckiest Guy has capitals only)
	chanceLabel.FontFace = (Theme.Font :: any).Body
	chanceLabel.TextSize = 23
	local earnsLabel = stat(1 / 3, "EARNS", Color3.fromRGB(46, 150, 46))
	local bestLabel = stat(2 / 3, "BEST CATCH", PAPER_INK)
	local note = Kit.text({ Name = "Note", Text = "", Position = UDim2.fromOffset(222, 160), Size = UDim2.new(1, -240, 0, 44), TextSize = 20, Font = "Hand", Color = PAPER_INK, Stroke = 0, X = "left", Y = "top", Wrap = true, ZIndex = 22, Parent = card })
	Kit.text({ Name = "MutationsTitle", Text = "MUTATIONS", Position = UDim2.fromOffset(222, 208), Size = UDim2.fromOffset(200, 22), TextSize = 19, Font = "Display", Color = FAINT, Stroke = 0, X = "left", ZIndex = 22, Parent = card })
	local mutCount = Kit.text({ Name = "MutationsCount", Text = "", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -18, 0, 208), Size = UDim2.fromOffset(80, 22), TextSize = 19, Font = "Display", Color = FAINT, Stroke = 0, X = "right", ZIndex = 22, Parent = card })
	-- round 22c: eleven mutations since D2 (the two rows here held six; the last ones spilled past the card): the grid
	-- scrolls, two rows in view, its yellow bar saying there is more
	local mutGrid = Kit.scroll({ Name = "Mutations", Position = UDim2.fromOffset(214, 234), Size = UDim2.new(1, -218, 0, 90), ScrollBarThickness = 8, ScrollBarImageColor3 = PAPER_INK, ScrollBarImageTransparency = 0.35, ZIndex = 22, Parent = card })
	Kit.padding(mutGrid, 4, 0, 0, 0) -- the first coins' ink edge stays inside the clip
	local mutLayout = Kit.new("UIGridLayout", { CellSize = UDim2.fromOffset(146, 40), CellPadding = UDim2.fromOffset(8, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = mutGrid })
	-- 62 units, like every close button (46 px on the smallest phone)
	local cardClose = Kit.closeButton(card, 62, UDim2.new(1, -42, 0, 42), 30)

	-------------------------------------------------------------------- render
	local state: State? = nil
	local bannerWidth = 700
	local render: (State) -> ()
	-- where the list stays when render() rebuilds it for a tapped card (without it the list jumped back to
	-- state.biome behind the detail card when the card was in another biome)
	local keepScroll: Vector2? = nil

	local function openCard(s: State, a: Animal)
		s.selected = a.id
		s.detail = true
		keepScroll = scroller.CanvasPosition
		render(s)
		keepScroll = nil
		cardPop.Scale = 0.86
		Kit.tween(cardPop, 0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Scale = 1 })
	end

	local function animalCard(parent: Instance, s: State, a: Animal, order: number)
		local holder = Kit.new("TextButton", { Name = a.id, Text = "", AutoButtonColor = false, BackgroundTransparency = 1, LayoutOrder = order, ZIndex = 7, Parent = parent })
		local plate = Kit.frame({ Name = "Plate", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(24, 16, 13), BackgroundTransparency = 0.2, ZIndex = 7, Parent = holder })
		Kit.corner(plate, 12)
		local edge = Kit.stroke(plate, 3, Theme.Rarity[a.rarity] or Theme.Rarity.Common)
		-- round 25: Secret's rainbow edge, Divine's gold and Celestial's sky (Theme.RarityEdge)
		local special = Theme.RarityEdge[a.rarity]
		if special then
			edge.Color = WHITE
			Kit.new("UIGradient", { Color = special, Parent = edge })
		end
		Kit.text({ Name = "Name", Text = if a.found then a.name else "???", Position = UDim2.fromOffset(4, 3), Size = UDim2.new(1, -8, 0, 20), TextSize = 17, Font = "Body", Stroke = 2, ZIndex = 9, Parent = holder })
		local img = Kit.image("animal_" .. a.id, { Name = "Animal", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 42), Size = UDim2.fromOffset(62, 40), ZIndex = 8, Parent = holder })
		if not a.found then
			img.ImageColor3 = Color3.fromRGB(10, 6, 6)
			img.ImageTransparency = 0.04
		end
		-- round 25 (D3): the animal's base odds over its rarity; shown for an animal not found yet too
		if a.base then
			Kit.text({ Name = "Odds", Text = a.base, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 4, 1, -21), Size = UDim2.new(1, -8, 0, 19), TextSize = 17, Font = "Body", Color = Theme.Color.Coin, Stroke = 2, ZIndex = 9, Parent = holder })
		end
		Kit.text({ Name = "Rarity", Text = a.rarity, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 4, 1, -3), Size = UDim2.new(1, -8, 0, 19), TextSize = 17, Font = "Body", Color = lightOf(a.rarity), Stroke = 2, ZIndex = 9, Parent = holder })
		holder.Activated:Connect(function()
			openCard(s, a)
		end)
	end

	local function biomeBlock(s: State, b: Biome, order: number): number
		local found = 0
		for _, a in b.animals do
			if a.found then
				found += 1
			end
		end
		local n = #b.animals
		-- round 26: four columns at most (the biome's name needs its room), so a biome of 9 to 12 animals (the roster
		-- has about 11 a biome) gets a third row and a taller banner; smaller biomes keep the two-row height
		local cols = if n <= 4 then 2 elseif n <= 6 then 3 else 4
		local rows = math.max(1, math.ceil(n / cols))
		local bannerH = math.max(BANNER_H, rows * CARD_H + (rows - 1) * GAP + 22)
		local block = Kit.frame({ Name = "Biome_" .. order, Size = UDim2.new(1, 0, 0, bannerH + 8 + BAR_H), LayoutOrder = order, ZIndex = 5, Parent = scroller })
		local banner = Kit.frame({ Name = "Banner", Size = UDim2.new(1, 0, 0, bannerH), BackgroundColor3 = b.chip:Lerp(Color3.new(0, 0, 0), 0.5), ClipsDescendants = true, ZIndex = 5, Parent = block })
		Kit.corner(banner, 14)
		Kit.stroke(banner, 3)
		local art = Kit.image("banner_" .. idOf(b), { Name = "Art", Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Crop, ZIndex = 5, Parent = banner })
		art.ResampleMode = Enum.ResamplerMode.Pixelated
		Kit.corner(art, 14)
		if b.locked then
			local veil = Kit.frame({ Name = "Veil", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Ink, BackgroundTransparency = 0.38, ZIndex = 6, Parent = banner })
			Kit.corner(veil, 14)
		end
		-- the cards: two or three rows on the right; the name and the art on the left
		local gridW = cols * CARD_W + (cols - 1) * GAP
		local grid = Kit.frame({ Name = "Animals", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(gridW, rows * CARD_H + (rows - 1) * GAP), ZIndex = 7, Parent = banner })
		Kit.new("UIGridLayout", { CellSize = UDim2.fromOffset(CARD_W, CARD_H), CellPadding = UDim2.fromOffset(GAP, GAP), FillDirectionMaxCells = cols, SortOrder = Enum.SortOrder.LayoutOrder, Parent = grid })
		for i, a in b.animals do
			animalCard(grid, s, a, i)
		end
		-- the name fits the room left of the cards (smaller type for long names on narrow screens)
		local room = bannerWidth - gridW - 40
		-- round 26: the lock beside the name takes 36 units of the room (without it a locked biome's name could stay
		-- too big for two lines: "Wafer Cliffs" overflowed with four columns on a wide phone)
		local lockW = if b.locked then 36 else 0
		local size = 30
		while size > 22 and Kit.textWidth(b.name, size, "Display") > room - lockW do
			size -= 2
		end
		-- round 25: with four columns of cards (8 animals) a long name does not fit on one line even at 22: two lines
		local twoLines = Kit.textWidth(b.name, size, "Display") > room - lockW
		local nameH = if twoLines then 54 else 36
		local row = Kit.frame({ Name = "Name", Position = UDim2.fromOffset(14, 8), Size = UDim2.new(0, room, 0, nameH), ZIndex = 8, Parent = banner })
		Kit.list(row, true, 6)
		if b.locked then
			Kit.image("icon_lock", { Size = UDim2.fromOffset(30, 30), LayoutOrder = 1, ZIndex = 8, Parent = row })
		end
		if twoLines then
			Kit.text({ Text = b.name, Size = UDim2.new(0, room - lockW, 1, 0), TextSize = size, Font = "Display", Stroke = 3.5, X = "left", Wrap = true, LayoutOrder = 2, ZIndex = 8, Parent = row })
		else
			Kit.text({ Text = b.name, Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = size, Font = "Display", Stroke = 3.5, X = "left", LayoutOrder = 2, ZIndex = 8, Parent = row })
		end
		if b.locked then
			Kit.text({ Name = "Gate", Text = b.gate or "Dig deeper to open it", Position = UDim2.fromOffset(16, nameH + 12), Size = UDim2.fromOffset(room, 46), TextSize = 19, Font = "Body", Stroke = 2.5, X = "left", Y = "top", Wrap = true, ZIndex = 8, Parent = banner })
		end
		-- the bar under the banner, in the biome's colour
		local pct = math.floor(found / math.max(n, 1) * 100)
		local bar = Kit.progress({ Size = UDim2.new(1, 0, 0, BAR_H), Position = UDim2.fromOffset(0, bannerH + 8), Fill = found / math.max(n, 1), Swatch = "Green", Text = `{b.name} {found}/{n} - {pct}%`, TextSize = 19, ZIndex = 6, Parent = block })
		local fillGradient = bar.fill:FindFirstChildOfClass("UIGradient")
		if fillGradient then
			fillGradient.Color = ColorSequence.new(b.chip:Lerp(WHITE, 0.3), b.chip)
		end
		return bannerH + 8 + BAR_H
	end

	local function fillCard(s: State)
		local a: Animal? = nil
		for _, b in s.biomes do
			for _, x in b.animals do
				if x.id == s.selected and x.name ~= "???" then
					a = x
				end
			end
		end
		scrim.Visible = s.detail == true and a ~= nil
		if not a then
			return
		end
		local rarityColor = Theme.Rarity[a.rarity] or Theme.Rarity.Common
		nameText.Text = if a.found then string.upper(a.name) else "???"
		clear(stampHolder)
		-- the rarity in words, in its colour, under the name (the card's close button has the corner)
		Kit.chip({ Parent = stampHolder, Text = string.upper(a.rarity), Color = inkOf(a.rarity), Height = 30, TextSize = 19, Position = UDim2.fromOffset(224, 66), ZIndex = 23 })
		photoGradient.Color = ColorSequence.new(rarityColor:Lerp(WHITE, 0.62), rarityColor:Lerp(WHITE, 0.18))
		Assets.Apply(photoImage, "animal_" .. a.id)
		photoImage.ImageColor3 = if a.found then WHITE else Color3.fromRGB(34, 22, 30)
		caption.Text = if a.found then `CAUGHT x{a.caught or 1}` else "NOT FOUND YET"
		caption.TextColor3 = if a.found then Color3.fromRGB(46, 150, 46) else FAINT
		chanceLabel.Text = a.base or a.oneIn or "?"
		earnsLabel.Text = if a.found then (a.income or "") else "???"
		bestLabel.Text = if a.found then (a.best or "-") else "-"
		note.Text = if a.found then (a.note or "") else "Dig deeper in this biome to find it."
		clear(mutGrid)
		local got = 0
		for order, m in s.mutations do
			local has = a.found and a.mutations ~= nil and a.mutations[m.id] == true
			if has then
				got += 1
			end
			local cell = Kit.frame({ Name = m.id, LayoutOrder = order, ZIndex = 22, Parent = mutGrid })
			-- round 22c: a mutation drawn in a gradient (Rainbow) shows it on its coin too
			local special = if has then Theme.MutationGradients[string.upper(m.id)] else nil
			local coin = Kit.frame({ Name = "Coin", Position = UDim2.fromOffset(0, 3), Size = UDim2.fromOffset(34, 34), BackgroundColor3 = if special then WHITE elseif has then m.color else Color3.fromRGB(190, 178, 160), ZIndex = 22, Parent = cell })
			Kit.round(coin)
			if special then
				Kit.new("UIGradient", { Name = "Special", Color = special, Rotation = 45, Parent = coin })
			end
			Kit.stroke(coin, 2.5)
			if has then
				local shine = Kit.frame({ Position = UDim2.fromOffset(6, 4), Size = UDim2.fromOffset(14, 9), BackgroundColor3 = WHITE, BackgroundTransparency = 0.35, ZIndex = 23, Parent = coin })
				Kit.round(shine)
			else
				Kit.image("icon_lock", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(24, 24), ZIndex = 23, Parent = coin })
			end
			Kit.text({ Text = m.id, Position = UDim2.fromOffset(40, 0), Size = UDim2.new(1, -40, 0, 20), TextSize = 17, Font = "Body", Color = if has then PAPER_INK else FAINT, Stroke = 0, X = "left", ZIndex = 23, Parent = cell })
			Kit.text({ Text = m.oneIn, Position = UDim2.fromOffset(40, 20), Size = UDim2.new(1, -40, 0, 20), TextSize = 17, Font = "Body", Color = FAINT, Stroke = 0, X = "left", ZIndex = 23, Parent = cell })
		end
		mutCount.Text = `{got}/{#s.mutations}`
		mutGrid.CanvasPosition = Vector2.zero
	end

	render = function(s: State)
		state = s
		countText.Text = `{s.found}/{s.total} FOUND`
		countBar.set(s.found / math.max(s.total, 1))
		countBar.root.Size = UDim2.fromOffset(countSign.Size.X.Offset, 14)
		clear(scroller)
		-- the blocks differ in height since round 26: the jump to a biome adds up the ones above it
		local y = 0
		for i, b in s.biomes do
			local h = biomeBlock(s, b, i)
			if i < (s.biome or 1) then
				y += h + 16
			end
		end
		-- CanvasPosition is in screen pixels (the panel's UIScale applies), the list in units; set
		-- again after the list has its size (AutomaticCanvasSize settles a frame later)
		local target = keepScroll or Vector2.new(0, y * panel.fit.Scale)
		scroller.CanvasPosition = target
		task.defer(function()
			scroller.CanvasPosition = target
		end)
		fillCard(s)
	end

	scrim.Activated:Connect(function()
		local s = state
		if s then
			s.detail = false
			scrim.Visible = false
		end
	end)
	cardClose.button.Activated:Connect(function()
		local s = state
		if s then
			s.detail = false
			scrim.Visible = false
		end
	end)

	-------------------------------------------------------------------- layout
	local function layout(p: Device.Profile)
		-- every screen: Device's width; taller screens show more banners
		local width = math.floor(p.panelWidth)
		local height = if p.kind == "phone" then Theme.Size.panelHeight else (p.panelHeight or Theme.Size.panelHeight)
		Kit.fitPanel(panel, p, gui, width, height)
		local bodyW = width - 28
		local bodyH = height - 58 - 8 - 14
		bannerWidth = bodyW - 12 - 24
		-- the card keeps a margin inside the body on every screen
		local cardW = math.min(bodyW - 32, 700)
		local cardH = math.min(bodyH - 14, 334)
		card.Size = UDim2.fromOffset(cardW, cardH)
		mutLayout.CellSize = UDim2.fromOffset(math.floor((cardW - 222 - 16 - 12) / 3), 40) -- 12: room for the scroll bar
		if state then
			render(state)
		end
	end

	return {
		root = panel.root,
		pop = panel.pop,
		set = render,
		layout = layout,
		open = function()
			Kit.open(panel.root, panel.pop)
		end,
		close = function()
			Kit.close(panel.root, panel.pop)
		end,
		closeButton = panel.close.button,
	}
end

return Journal
