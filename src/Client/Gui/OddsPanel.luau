--!strict
-- Dig for Animals: Gui/OddsPanel
-- Install: StarterPlayerScripts/Client/Gui/OddsPanel (ModuleScript)
--
-- The Odds panel (draft, round 2, 2026-12-01): the same numbers the server rolls, shown
-- per biome. Top: biome chips and your luck. A line says where the luck comes from (shovel
-- x snack, capped) and what it does (the rarest animal in a biome becomes that many times
-- as likely; GameConfig.Luck.ranked). Then one row per animal: portrait (a silhouette until
-- found, the name always shown), rarity, percent and "1 in N" (LihFolk Odds.Format and
-- Odds.OneIn formats), then the mutation and size odds, which luck does not move.
-- The HUD button carries the word ODDS (paid random item rules, see HudController).
-- Renders rows handed to set(); the server's Den.GetOdds reply is the source.
-- Not wired into the game yet.

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)

local OddsPanel = {}

export type Row = { id: string, name: string, rarity: string, found: boolean, percent: string, oneIn: string }
export type Simple = { id: string, color: Color3?, percent: string, oneIn: string }
export type State = {
	biomes: { { name: string, chip: Color3, locked: boolean } },
	biome: number,
	luck: string, -- "x1.25"
	luckNote: string,
	rows: { Row },
	mutations: { Simple },
	sizes: { Simple },
	footer: string,
}
export type OddsPanel = {
	root: Frame,
	set: (State) -> (),
	layout: (Device.Profile) -> (),
	open: () -> (),
	close: () -> (),
	closeButton: TextButton,
	biomePicked: BindableEvent, -- fires (biome index); the caller fetches that biome's odds and calls set()
}

local function clear(container: Instance)
	for _, child in container:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

function OddsPanel.new(gui: ScreenGui): OddsPanel
	local W = 900
	local panel = Kit.panel({ Name = "Odds", Title = "ODDS", Icon = "icon_magnifier", IconSize = 104, Width = W, Body = "Dark", Parent = gui })
	local body = panel.body
	-- biome chips are 58-unit tap areas round 42-unit pills (43 px on the smallest phone; the
	-- first 34-unit chips drew 25 px)
	local strip = Kit.frame({ Name = "Strip", Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 60), ZIndex = 5, Parent = body })
	local chips = Kit.scroll({ Name = "Chips", Size = UDim2.new(1, -190, 1, 0), ScrollingDirection = Enum.ScrollingDirection.X, AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollBarThickness = 0, ZIndex = 5, Parent = strip })
	-- 12 units apart: the pills 13 px on the smallest phone, the tap areas 9 px (2 drew 4.5 and 1.5 px;
	-- round 12's panel gap check)
	local chipList = Kit.list(chips, true, 12)
	chipList.VerticalAlignment = Enum.VerticalAlignment.Center
	Kit.padding(chips, 2, 0, 2, 0)
	local luckPill = Kit.frame({ Name = "Luck", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(176, 40), BackgroundColor3 = Color3.fromRGB(18, 20, 40), BackgroundTransparency = 0.25, ZIndex = 5, Parent = strip })
	Kit.round(luckPill)
	Kit.stroke(luckPill, 2.5)
	Kit.image("icon_clover", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 4, 0.5, 0), Size = UDim2.fromOffset(36, 36), ZIndex = 6, Parent = luckPill })
	local luckText = Kit.text({ Text = "", Position = UDim2.fromOffset(44, 0), Size = UDim2.new(1, -52, 1, 0), TextSize = 22, Font = "Display", Color = Color3.fromRGB(160, 250, 120), Stroke = 2.5, X = "left", ZIndex = 6, Parent = luckPill })
	local luckNote = Kit.text({ Name = "LuckNote", Text = "", Position = UDim2.fromOffset(12, 68), Size = UDim2.new(1, -24, 0, 44), TextSize = 17, Font = "Body", Color = Color3.fromRGB(205, 210, 238), Stroke = 0, X = "left", Y = "top", Wrap = true, ZIndex = 5, Parent = body })
	local list = Kit.scroll({ Name = "List", Position = UDim2.fromOffset(8, 114), Size = UDim2.new(1, -12, 1, -118), ZIndex = 5, Parent = body })
	Kit.padding(list, 4, 4, 14, 10)
	Kit.list(list, false, 8)

	local state: State? = nil
	local rowWidth = 0
	local biomePicked = Instance.new("BindableEvent")

	local function header(order: number, text: string)
		Kit.section(list, text, order, rowWidth)
	end

	local function animalRow(order: number, r: Row)
		local rarity = Theme.Rarity[r.rarity] or Theme.Rarity.Common
		local row = Kit.frame({ Name = r.id, Size = UDim2.fromOffset(rowWidth, 60), BackgroundColor3 = Theme.Color.BodyCard, LayoutOrder = order, ZIndex = 6, Parent = list })
		Kit.corner(row, 12)
		Kit.stroke(row, 2.5)
		local band = Kit.frame({ Name = "Band", Size = UDim2.new(0, 10, 1, 0), BackgroundColor3 = if r.rarity == "Secret" then Color3.fromRGB(60, 60, 70) else rarity, ZIndex = 6, Parent = row })
		Kit.corner(band, 12)
		local portraitBox = Kit.frame({ Name = "Portrait", Position = UDim2.fromOffset(18, 5), Size = UDim2.fromOffset(50, 50), BackgroundColor3 = if r.found then rarity:Lerp(Color3.new(1, 1, 1), 0.45) else Color3.fromRGB(70, 74, 104), ZIndex = 6, Parent = row })
		Kit.corner(portraitBox, 10)
		Kit.stroke(portraitBox, 2)
		local img = Kit.image("animal_" .. r.id, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1.05, 1.05), ZIndex = 7, Parent = portraitBox })
		if not r.found then
			img.ImageColor3 = Color3.fromRGB(28, 22, 34)
		end
		local w = rowWidth
		local nameLabel = Kit.text({ Name = "Name", Text = string.upper(r.name), Position = UDim2.fromOffset(78, 0), Size = UDim2.new(0, math.floor(w * 0.34) - 78, 1, 0), TextSize = 21, Font = "Display", Stroke = 2.5, X = "left", ZIndex = 7, Parent = row })
		nameLabel.TextScaled = true
		Kit.new("UITextSizeConstraint", { MaxTextSize = 21, MinTextSize = 15, Parent = nameLabel })
		Kit.chip({ Parent = row, Text = string.upper(r.rarity), Color = if r.rarity == "Secret" then Color3.fromRGB(70, 60, 90) else rarity, Height = 29, TextSize = 17, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, math.floor(w * 0.36), 0.5, 0), ZIndex = 7 })
		Kit.text({ Name = "Percent", Text = r.percent, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(0, math.floor(w * 0.76), 0.5, 0), Size = UDim2.fromOffset(150, 30), TextSize = 21, Font = "Body", Stroke = 2, X = "right", ZIndex = 7, Parent = row })
		Kit.text({ Name = "OneIn", Text = r.oneIn, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(math.floor(w * 0.22), 30), TextSize = 22, Font = "Display", Color = Theme.Color.Coin, Stroke = 2.5, X = "right", ZIndex = 7, Parent = row })
	end

	local function smallGrid(order: number, items: { Simple }, columns: number)
		local gap = 8
		local cellW = math.floor((rowWidth - (columns - 1) * gap) / columns)
		local grid = Kit.frame({ Name = "Grid", Size = UDim2.fromOffset(rowWidth, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = order, ZIndex = 6, Parent = list })
		Kit.new("UIGridLayout", { CellSize = UDim2.fromOffset(cellW, 54), CellPadding = UDim2.fromOffset(gap, gap), SortOrder = Enum.SortOrder.LayoutOrder, Parent = grid })
		for i, item in items do
			local cell = Kit.frame({ Name = item.id, BackgroundColor3 = Theme.Color.BodyCard, LayoutOrder = i, ZIndex = 6, Parent = grid })
			Kit.corner(cell, 10)
			Kit.stroke(cell, 2)
			local x = 10
			if item.color then
				local coin = Kit.frame({ AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 8, 0.5, 0), Size = UDim2.fromOffset(30, 30), BackgroundColor3 = item.color, ZIndex = 7, Parent = cell })
				Kit.round(coin)
				Kit.stroke(coin, 2)
				x = 46
			end
			Kit.text({ Text = string.upper(item.id), Position = UDim2.fromOffset(x, 3), Size = UDim2.new(1, -x - 8, 0, 22), TextSize = 18, Font = "Display", Stroke = 2, X = "left", ZIndex = 7, Parent = cell })
			Kit.text({ Text = `{item.percent}  ({item.oneIn})`, Position = UDim2.fromOffset(x, 27), Size = UDim2.new(1, -x - 8, 0, 21), TextSize = 17, Font = "Body", Color = Color3.fromRGB(205, 210, 238), Stroke = 0, X = "left", ZIndex = 7, Parent = cell })
		end
	end

	local function render(s: State)
		state = s
		clear(chips)
		for i, b in s.biomes do
			local picked = i == s.biome
			-- the button is the 58-unit tap area; the pill inside is what shows
			local chip = Kit.new("TextButton", { Name = b.name, Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromOffset(0, 60), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = i, ZIndex = 6, Parent = chips })
			Kit.padding(chip, 2, 0, 2, 0)
			local pill = Kit.frame({ Name = "Pill", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(0, 42), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = if picked then b.chip elseif b.locked then Color3.fromRGB(60, 64, 92) else Color3.fromRGB(40, 46, 82), ZIndex = 6, Parent = chip })
			Kit.corner(pill, 10)
			Kit.stroke(pill, 2.5, if picked then nil else b.chip:Lerp(Color3.new(0, 0, 0), 0.2))
			Kit.padding(pill, 12, 0, 12, 0)
			local row = Kit.frame({ Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 6, Parent = pill })
			Kit.list(row, true, 4)
			if b.locked then
				Kit.image("icon_lock", { Size = UDim2.fromOffset(22, 22), LayoutOrder = 0, ZIndex = 7, Parent = row })
			end
			Kit.text({ Text = b.name, Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 17, Font = "Body", Color = if b.locked and not picked then Color3.fromRGB(170, 175, 205) else Color3.new(1, 1, 1), Stroke = 2, LayoutOrder = 1, ZIndex = 7, Parent = row })
			chip.Activated:Connect(function()
				-- the rows come from the server for each biome: ask for them, do not reuse these
				biomePicked:Fire(i)
			end)
		end
		luckText.Text = `LUCK {s.luck}`
		luckNote.Text = s.luckNote
		clear(list)
		local order = 0
		local function nextOrder(): number
			order += 1
			return order
		end
		header(nextOrder(), string.upper(s.biomes[s.biome].name))
		-- Common first, rarest last; within a rarity the likelier animal first
		local sorted = table.clone(s.rows)
		local rank: { [string]: number } = {}
		for i, name in Theme.RarityOrder do
			rank[name] = i
		end
		local function chance(r: Row): number
			return tonumber((r.percent:gsub("%%", ""))) or 0
		end
		table.sort(sorted, function(a: Row, b: Row)
			local ra, rb = rank[a.rarity] or 0, rank[b.rarity] or 0
			if ra ~= rb then
				return ra < rb
			end
			return chance(a) > chance(b)
		end)
		for _, r in sorted do
			animalRow(nextOrder(), r)
		end
		header(nextOrder(), "MUTATIONS")
		smallGrid(nextOrder(), s.mutations, if rowWidth >= 760 then 3 else 2)
		header(nextOrder(), "SIZES")
		smallGrid(nextOrder(), s.sizes, 4)
		Kit.text({ Name = "Footer", Text = s.footer, Size = UDim2.fromOffset(rowWidth, 48), TextSize = 17, Font = "Body", Color = Color3.fromRGB(190, 196, 225), Stroke = 0, Wrap = true, LayoutOrder = nextOrder(), ZIndex = 6, Parent = list })
	end

	local function layout(p: Device.Profile)
		Kit.fitPanel(panel, p, gui, W, p.panelHeight)
		local width = panel.root.Size.X.Offset
		rowWidth = width - 28 - 12 - 4 - 14 - 8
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
		biomePicked = biomePicked,
	}
end

return OddsPanel
