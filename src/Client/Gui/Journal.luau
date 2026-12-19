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
-- Tabs: ANIMALS (the banners), MUTATIONS and REWARDS; a tap on a tab shows its page (State.tab; nil: ANIMALS).
-- MUTATIONS (2026-12-18, Max: "Build them"): every mutation as a card with its coin and chip in its colour, its odds,
-- what it pays (Mutation.income, optional) and the player's animals that have it now. It reads the same Animal.mutations
-- maps the animal's card reads, so "found" means "on an animal you own now" (the server keeps no list of every
-- mutation ever caught). One not found yet is grey with a lock and is named "???" (Max, 2026-12-18: "Show ???"); its
-- odds stay, as an unfound animal's CHANCE does, and what it pays is hidden, as an unfound animal's EARNS is. The
-- animal's own card names it "???" too (2026-12-19); the Odds panel keeps every name (the paid-odds disclosure).
-- REWARDS: a COMING SOON page until the game has rewards to hand over (nothing to claim, no numbers).
-- Sizes in design units; every text is 17 units or more (12.7 px on the smallest phone, scale
-- 0.747). Renders data handed to set(); no game state. Not wired into the game yet.
-- Christmas 2026 (2026-12-18): a season's animals get their own block over the biomes (State.season): its banner
-- (banner_<season id>, on the Christmas sheet), an EVENT chip, "Until Jan 6" or "Event over", a one-line note and its
-- own bar. The caller hands it over while the season is open or once the player has caught one of its animals.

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
-- income: what the mutation pays, in words ("x3 coins"; GameConfig.Mutations[...].income); nil: not shown
export type Mutation = { id: string, color: Color3, oneIn: string, income: string? }
-- Christmas 2026: a season's animals (GameConfig.EventAnimals rows of one season)
export type Season = {
	id: string, -- GameConfig.Seasons id ("Christmas2026"): its banner (banner_<id>) and its look (Theme.Season)
	name: string, -- "Christmas 2026"
	live: boolean, -- the season is open now
	ends: string?, -- while live: "Until Jan 6" (the last day, in the player's own time)
	animals: { Animal },
}
export type State = {
	biomes: { Biome },
	season: Season?, -- Christmas 2026: the season block over the biomes; nil: none
	tab: string?, -- 2026-12-18: the page shown, "ANIMALS" (nil too), "MUTATIONS" or "REWARDS"; a tab tap sets it
	biome: number, -- the biome scrolled to (0: the season block)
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
local MUT_H = 100 -- a card of the MUTATIONS tab
-- on the dark cards: words that are not the main thing, and a coin not found yet
local DIM = Color3.fromRGB(205, 194, 182)
local UNFOUND = Color3.fromRGB(104, 88, 76)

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
	local tabButtons: { [string]: any } = {}
	for i, def in tabDefs do
		local active = i == 1
		-- 60 units tall: 44.8 px on the smallest phone
		local w = math.ceil(Kit.textWidth(def.name, 21, "Display")) + 70
		local b = Kit.button({ Name = def.name, Swatch = if active then def.swatch else "Dark", Size = UDim2.fromOffset(w, 60), Text = def.name, TextSize = 21, Icon = def.icon, IconSize = 28, Corner = 12, Lip = 6, LayoutOrder = i, ZIndex = 6, Parent = tabRow })
		b.button.Name = def.name
		tabButtons[def.name] = b
	end
	local countSign, countText = Kit.sign({ Name = "Count", Text = "0/0 FOUND", Height = 36, TextSize = 21, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 6), ZIndex = 7, Parent = body })
	local countBar = Kit.progress({ Size = UDim2.fromOffset(160, 14), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 48), Fill = 0, Swatch = "Green", Text = "", TextSize = 17, ZIndex = 7, Parent = body })
	countBar.text.Visible = false

	-------------------------------------------------------------------- the banners
	local scroller = Kit.scroll({ Name = "Biomes", Position = UDim2.fromOffset(0, TOP + 6), Size = UDim2.new(1, 0, 1, -TOP - 6), ScrollBarThickness = 8, ZIndex = 5, Parent = body })
	Kit.list(scroller, false, 16)
	Kit.padding(scroller, 12, 2, 24, 14)

	-------------------------------------------------------------------- the MUTATIONS tab
	-- the same place and padding as the banners; the cards' width comes from layout() (two a row, three on a wide panel)
	local mutScroller = Kit.scroll({ Name = "MutationList", Position = UDim2.fromOffset(0, TOP + 6), Size = UDim2.new(1, 0, 1, -TOP - 6), ScrollBarThickness = 8, Visible = false, ZIndex = 5, Parent = body })
	Kit.padding(mutScroller, 12, 4, 24, 14)
	local mutCards = Kit.new("UIGridLayout", { CellSize = UDim2.fromOffset(400, MUT_H), CellPadding = UDim2.fromOffset(GAP, GAP), SortOrder = Enum.SortOrder.LayoutOrder, Parent = mutScroller })

	-------------------------------------------------------------------- the REWARDS tab (nothing to claim yet)
	local rewards = Kit.frame({ Name = "Rewards", Position = UDim2.fromOffset(0, TOP + 6), Size = UDim2.new(1, 0, 1, -TOP - 6), Visible = false, ZIndex = 5, Parent = body })
	Kit.image("icon_chest", { Name = "Chest", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0.5, -34), Size = UDim2.fromOffset(90, 90), ZIndex = 6, Parent = rewards })
	Kit.sign({ Name = "Soon", Text = "COMING SOON!", Height = 50, TextSize = 30, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.5, -24), ZIndex = 7, Parent = rewards })
	Kit.text({ Name = "Line", Text = "Rewards for filling your Index are on the way.", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.5, 40), Size = UDim2.new(1, -60, 0, 52), TextSize = 21, Font = "Body", Stroke = 2.5, Y = "top", Wrap = true, ZIndex = 6, Parent = rewards })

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
	local fillCard: (State) -> ()
	-- 2026-12-18 (Max's phone test: the Index was slow): what the page was last drawn for. layout() draws it again only
	-- when one of these changed (an open calls set(), then layout(): every banner and card was built twice)
	local builtWidth, builtScale = -1, -1
	-- G3 (2026-12-19): the ANIMALS list is built again only when what it draws changed. listSig is that data as one
	-- string (every field of every biome, season and animal: ADD A FIELD HERE when a new one is drawn in the list),
	-- listWidth and listScale the size it was built for, listHeights each block's height (index 0: the season block)
	-- for the jump to a biome. keepPlace: a tab tap leaves the list where the player scrolled it.
	local listSig, listWidth, listScale = "", -1, -1
	local listHeights: { [number]: number } = {}
	local keepPlace = false
	local function animalsSig(s: State): string
		local out: { string } = {}
		local n = 0
		local function add(v: any)
			n += 1
			out[n] = tostring(v)
		end
		local function animals(list: { Animal })
			add(#list)
			for _, a in list do
				add(a.id)
				add(a.name)
				add(a.rarity)
				add(a.found)
				add(a.caught)
				add(a.oneIn)
				add(a.base)
				add(a.income)
				add(a.best)
				add(a.note)
				local has = a.mutations
				for _, m in s.mutations do
					add(if has and has[m.id] then 1 else 0)
				end
			end
		end
		for _, m in s.mutations do
			add(m.id)
			add(m.oneIn)
			add(m.color)
		end
		local season = s.season
		if season then
			add(season.id)
			add(season.name)
			add(season.live)
			add(season.ends)
			animals(season.animals)
		end
		add(#s.biomes)
		for _, b in s.biomes do
			add(b.id)
			add(b.name)
			add(b.chip)
			add(b.locked)
			add(b.gate)
			animals(b.animals)
		end
		return table.concat(out, "\31")
	end

	-- 2026-12-18: a tapped animal fills its card only. The banners behind it stay as they are (every biome was rebuilt
	-- here, and the list had to be put back where it was).
	-- G3: the card buttons can be older than the state (the list is kept while its data is the same), so the state
	-- shown now is used, not the one the button was built for.
	local function openCard(_: State, a: Animal)
		local s = state
		if not s then
			return
		end
		s.selected = a.id
		s.detail = true
		fillCard(s)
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

	-- Christmas 2026: `season` draws the block as a season's: a night-sky fallback under its banner, an edge in its stripe
	-- colour, the EVENT chip with "Until ..." or "Event over", a note, and the bar in its colour
	local function biomeBlock(s: State, b: Biome, order: number, season: Season?): number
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
		local banner = Kit.frame({ Name = "Banner", Size = UDim2.new(1, 0, 0, bannerH), BackgroundColor3 = if season then Color3.fromRGB(18, 32, 80) else b.chip:Lerp(Color3.new(0, 0, 0), 0.5), ClipsDescendants = true, ZIndex = 5, Parent = block })
		Kit.corner(banner, 14)
		Kit.stroke(banner, 3)
		local art = Kit.image("banner_" .. idOf(b), { Name = "Art", Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Crop, ZIndex = 5, Parent = banner })
		art.ResampleMode = Enum.ResamplerMode.Pixelated
		Kit.corner(art, 14)
		if b.locked then
			local veil = Kit.frame({ Name = "Veil", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Ink, BackgroundTransparency = 0.38, ZIndex = 6, Parent = banner })
			Kit.corner(veil, 14)
		end
		local look = if season then (Theme.Season[season.id] or Theme.Season.Default) else nil
		if look then
			-- Christmas 2026: the season's edge inside the ink outline (as its rows in the Odds panel have)
			local ring = Kit.frame({ Name = "SeasonEdge", Position = UDim2.fromOffset(3, 3), Size = UDim2.new(1, -6, 1, -6), ZIndex = 6, Parent = banner })
			Kit.corner(ring, 11)
			Kit.stroke(ring, 3, look.stripe)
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
		if season and look then
			-- Christmas 2026: the EVENT chip and the time ("Until Jan 6", "Event over"), then what to do
			local tagRow = Kit.frame({ Name = "Season", Position = UDim2.fromOffset(14, nameH + 14), Size = UDim2.fromOffset(room, 32), ZIndex = 8, Parent = banner })
			Kit.list(tagRow, true, 10)
			Kit.chip({ Parent = tagRow, Text = "EVENT", Color = look.stripe, Height = 30, TextSize = 19, LayoutOrder = 1, ZIndex = 8 })
			Kit.text({ Name = "Time", Text = if season.live then (season.ends or "") else "Event over", Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 19, Font = "Body", Stroke = 2.5, X = "left", LayoutOrder = 2, ZIndex = 8, Parent = tagRow })
			Kit.text({ Name = "Note", Text = if season.live then "They dig up in every biome while the event runs." else "The animals you caught stay yours.", Position = UDim2.fromOffset(16, nameH + 54), Size = UDim2.fromOffset(room, 50), TextSize = 19, Font = "Body", Stroke = 2.5, X = "left", Y = "top", Wrap = true, ZIndex = 8, Parent = banner })
		end
		if b.locked then
			Kit.text({ Name = "Gate", Text = b.gate or "Dig deeper to open it", Position = UDim2.fromOffset(16, nameH + 12), Size = UDim2.fromOffset(room, 46), TextSize = 19, Font = "Body", Stroke = 2.5, X = "left", Y = "top", Wrap = true, ZIndex = 8, Parent = banner })
		end
		-- the bar under the banner, in the biome's colour
		local pct = math.floor(found / math.max(n, 1) * 100)
		local bar = Kit.progress({ Size = UDim2.new(1, 0, 0, BAR_H), Position = UDim2.fromOffset(0, bannerH + 8), Fill = found / math.max(n, 1), Swatch = "Green", Text = if season then `{b.name}: {found}/{n} - {pct}%` else `{b.name} {found}/{n} - {pct}%`, TextSize = 19, ZIndex = 6, Parent = block })
		local fillGradient = bar.fill:FindFirstChildOfClass("UIGradient")
		if fillGradient then
			fillGradient.Color = ColorSequence.new(b.chip:Lerp(WHITE, 0.3), b.chip)
		end
		return bannerH + 8 + BAR_H
	end

	-- The page shown: a state from the game has no tab (ANIMALS); a tab tap sets it.
	local function tabOf(s: State): string
		local tab = s.tab
		if tab == "MUTATIONS" or tab == "REWARDS" then
			return tab
		end
		return "ANIMALS"
	end

	-- The mutations the player has on an animal now (the MUTATIONS tab's "found"), by id.
	local function knownMutations(s: State): { [string]: boolean }
		local known: { [string]: boolean } = {}
		local function look(list: { Animal })
			for _, a in list do
				local muts = a.mutations
				if a.found and muts then
					for id, has in muts do
						if has == true then
							known[id] = true
						end
					end
				end
			end
		end
		if s.season then
			look(s.season.animals)
		end
		for _, b in s.biomes do
			look(b.animals)
		end
		return known
	end

	-- A card of the MUTATIONS tab, `w` units wide. True: the player has an animal with it now.
	local function mutationCard(s: State, m: Mutation, order: number, w: number): boolean
		-- the player's animals that have it, in the Index's order (the season's first)
		local on: { Animal } = {}
		local function look(list: { Animal })
			for _, a in list do
				if a.found and a.mutations ~= nil and a.mutations[m.id] == true then
					table.insert(on, a)
				end
			end
		end
		if s.season then
			look(s.season.animals)
		end
		for _, b in s.biomes do
			look(b.animals)
		end
		local has = #on > 0
		local plate = Kit.frame({ Name = m.id, BackgroundColor3 = Theme.Color.BodyCard, BackgroundTransparency = if has then 0 else 0.45, LayoutOrder = order, ZIndex = 6, Parent = mutScroller })
		Kit.corner(plate, 12)
		Kit.stroke(plate, 3)
		-- the coin, as on the animal's card: its colour (Rainbow its gradient), or grey with a lock
		local special = if has then Theme.MutationGradients[string.upper(m.id)] else nil
		local coin = Kit.frame({ Name = "Coin", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.fromOffset(60, 60), BackgroundColor3 = if special then WHITE elseif has then m.color else UNFOUND, ZIndex = 7, Parent = plate })
		Kit.round(coin)
		if special then
			Kit.new("UIGradient", { Name = "Special", Color = special, Rotation = 45, Parent = coin })
		end
		Kit.stroke(coin, 3)
		if has then
			local shine = Kit.frame({ Name = "Shine", Position = UDim2.fromOffset(11, 8), Size = UDim2.fromOffset(24, 14), BackgroundColor3 = WHITE, BackgroundTransparency = 0.35, ZIndex = 8, Parent = coin })
			Kit.round(shine)
		else
			Kit.image("icon_lock", { Name = "Lock", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(34, 34), ZIndex = 8, Parent = coin })
		end
		local x = 84
		local room = w - x - 10
		-- the name: its chip (Kit.chip keeps every mutation's colour readable on the brown cards). Not found: "???" (Max,
		-- 2026-12-18: "Show ???"), as an unfound animal's card: the name and what it pays are hidden, the odds stay
		if has then
			Kit.chip({ Parent = plate, Text = string.upper(m.id), Color = m.color, Height = 30, TextSize = 19, Position = UDim2.fromOffset(x, 8), ZIndex = 7 })
		else
			Kit.text({ Name = "Name", Text = "???", Position = UDim2.fromOffset(x, 8), Size = UDim2.fromOffset(room, 30), TextSize = 21, Font = "Body", Color = DIM, Stroke = 2.5, X = "left", ZIndex = 7, Parent = plate })
		end
		-- its odds and what it pays (the body font: "1 in 500" keeps its small letters)
		Kit.text({ Name = "Odds", Text = if has and m.income then `{m.oneIn}   {m.income}` else m.oneIn, Position = UDim2.fromOffset(x, 41), Size = UDim2.fromOffset(room, 24), TextSize = 19, Font = "Body", Color = if has then Theme.Color.Coin else DIM, Stroke = 2.5, X = "left", ZIndex = 7, Parent = plate })
		if not has then
			Kit.text({ Name = "Missing", Text = "Not found yet", Position = UDim2.fromOffset(x, 68), Size = UDim2.fromOffset(room, 24), TextSize = 17, Font = "Body", Color = DIM, Stroke = 2.5, X = "left", ZIndex = 7, Parent = plate })
			return false
		end
		-- the animals that have it: as many pictures as fit, then "+3"
		local row = Kit.frame({ Name = "On", Position = UDim2.fromOffset(x, 68), Size = UDim2.fromOffset(room, 24), ZIndex = 7, Parent = plate })
		Kit.list(row, true, 6)
		local heading = "FOUND ON"
		local headingW = math.ceil(Kit.textWidth(heading, 17, "Body")) + 4
		Kit.text({ Name = "Heading", Text = heading, Size = UDim2.new(0, headingW, 1, 0), TextSize = 17, Font = "Body", Color = DIM, Stroke = 2.5, X = "left", LayoutOrder = 0, ZIndex = 7, Parent = row })
		local PIC, MORE = 36, 34
		local fit = math.max(1, math.floor((room - headingW) / (PIC + 6)))
		local shown = if #on <= fit then #on else math.max(1, math.floor((room - headingW - MORE - 6) / (PIC + 6)))
		for i = 1, shown do
			Kit.image("animal_" .. on[i].id, { Name = on[i].id, Size = UDim2.new(0, PIC, 1, 0), LayoutOrder = i, ZIndex = 7, Parent = row })
		end
		if #on > shown then
			Kit.text({ Name = "More", Text = `+{#on - shown}`, Size = UDim2.new(0, MORE, 1, 0), TextSize = 17, Font = "Body", Stroke = 2.5, X = "left", LayoutOrder = shown + 1, ZIndex = 7, Parent = row })
		end
		return true
	end

	-- Draws the MUTATIONS tab; returns how many the player has.
	local function mutationList(s: State): number
		clear(mutScroller)
		local got = 0
		local w = mutCards.CellSize.X.Offset
		for order, m in s.mutations do
			if mutationCard(s, m, order, w) then
				got += 1
			end
		end
		mutScroller.CanvasPosition = Vector2.zero
		return got
	end

	fillCard = function(s: State)
		local a: Animal? = nil
		local inSeason = false
		for _, b in s.biomes do
			for _, x in b.animals do
				if x.id == s.selected and x.name ~= "???" then
					a = x
				end
			end
		end
		if s.season then
			for _, x in s.season.animals do
				if x.id == s.selected and x.name ~= "???" then
					a = x
					inSeason = true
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
		-- "3 CAUGHT", not "CAUGHT x3": Max's rule, a count is never written with an "x"
		caption.Text = if a.found then `{a.caught or 1} CAUGHT` else "NOT FOUND YET"
		caption.TextColor3 = if a.found then Color3.fromRGB(46, 150, 46) else FAINT
		chanceLabel.Text = a.base or a.oneIn or "?"
		earnsLabel.Text = if a.found then (a.income or "") else "???"
		bestLabel.Text = if a.found then (a.best or "-") else "-"
		local missing = if not inSeason then "Dig deeper in this biome to find it."
			elseif s.season and s.season.live then "Dig in any biome while the event runs to find it."
			else "It came with the event; it is over now."
		note.Text = if a.found then (a.note or "") else missing
		clear(mutGrid)
		local got = 0
		-- 2026-12-19 (Max: hide the names of unfound mutations here too): a mutation the player has on no animal is
		-- named "???", as on the MUTATIONS tab. One known from another animal keeps its name, with the lock (not on
		-- this animal). The odds stay.
		local known = knownMutations(s)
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
			Kit.text({ Name = "Name", Text = if known[m.id] then m.id else "???", Position = UDim2.fromOffset(40, 0), Size = UDim2.new(1, -40, 0, 20), TextSize = 17, Font = "Body", Color = if has then PAPER_INK else FAINT, Stroke = 0, X = "left", ZIndex = 23, Parent = cell })
			Kit.text({ Text = m.oneIn, Position = UDim2.fromOffset(40, 20), Size = UDim2.new(1, -40, 0, 20), TextSize = 17, Font = "Body", Color = FAINT, Stroke = 0, X = "left", ZIndex = 23, Parent = cell })
		end
		mutCount.Text = `{got}/{#s.mutations}`
		mutGrid.CanvasPosition = Vector2.zero
	end

	render = function(s: State)
		state = s
		builtWidth, builtScale = bannerWidth, panel.fit.Scale
		-- read once and cleared, whichever page is drawn: only the render a tab tap asked for keeps the list's place
		local keep = keepPlace
		keepPlace = false
		-- the tabs: the open one in its colour, its page shown; only that page is drawn
		local tab = tabOf(s)
		for _, def in tabDefs do
			Kit.setSwatch(tabButtons[def.name], if def.name == tab then def.swatch else "Dark")
		end
		scroller.Visible = tab == "ANIMALS"
		mutScroller.Visible = tab == "MUTATIONS"
		rewards.Visible = tab == "REWARDS"
		if tab == "MUTATIONS" then
			local got = mutationList(s)
			countText.Text = `{got}/{#s.mutations} FOUND`
			countBar.set(got / math.max(#s.mutations, 1))
			countBar.root.Size = UDim2.fromOffset(countSign.Size.X.Offset, 14)
			scrim.Visible = false
			return
		end
		countText.Text = `{s.found}/{s.total} FOUND`
		countBar.set(s.found / math.max(s.total, 1))
		countBar.root.Size = UDim2.fromOffset(countSign.Size.X.Offset, 14)
		if tab == "REWARDS" then
			scrim.Visible = false
			return
		end
		local sig = animalsSig(s)
		local rebuilt = sig ~= listSig or bannerWidth ~= listWidth or panel.fit.Scale ~= listScale
		if rebuilt then
			listSig, listWidth, listScale = sig, bannerWidth, panel.fit.Scale
			clear(scroller)
			listHeights = {}
			-- Christmas 2026: the season block first (LayoutOrder 0); biome 0 scrolls to it
			local season = s.season
			if season and #season.animals > 0 then
				local seasonBiome: Biome = { id = season.id, name = season.name, chip = (Theme.Season[season.id] or Theme.Season.Default).stripe, locked = false, animals = season.animals }
				listHeights[0] = biomeBlock(s, seasonBiome, 0, season)
			end
			for i, b in s.biomes do
				listHeights[i] = biomeBlock(s, b, i)
			end
		elseif keep then
			-- back from another tab with the same list: it stays where the player left it
			fillCard(s)
			return
		end
		-- the blocks differ in height since round 26: the jump to a biome adds up the ones above it
		local y = 0
		local seasonH = listHeights[0]
		if seasonH and (s.biome or 1) >= 1 then
			y += seasonH + 16
		end
		for i = 1, #s.biomes do
			local h = listHeights[i]
			if h and i < (s.biome or 1) then
				y += h + 16
			end
		end
		-- CanvasPosition is in screen pixels (the panel's UIScale applies), the list in units; set
		-- again after the list has its size (AutomaticCanvasSize settles a frame later)
		local target = Vector2.new(0, y * panel.fit.Scale)
		scroller.CanvasPosition = target
		task.defer(function()
			scroller.CanvasPosition = target
		end)
		fillCard(s)
	end

	for name, b in tabButtons do
		b.button.Activated:Connect(function()
			local s = state
			if s and tabOf(s) ~= name then
				s.tab = name
				s.detail = false
				keepPlace = true
				render(s)
			end
		end)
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
		-- the MUTATIONS tab: two cards a row, three on a wide panel
		local cols = if bannerWidth >= 3 * 330 + 2 * GAP then 3 else 2
		mutCards.CellSize = UDim2.fromOffset(math.floor((bannerWidth - (cols - 1) * GAP) / cols), MUT_H)
		-- the page again only when its width or the panel's scale changed (the names' room, the cards' width and the
		-- list's place in pixels come from them)
		if state and (bannerWidth ~= builtWidth or panel.fit.Scale ~= builtScale) then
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
