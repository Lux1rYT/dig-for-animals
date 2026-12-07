--!strict
-- Dig for Animals: Gui/MyAnimals
-- Install: StarterPlayerScripts/Client/Gui/MyAnimals (ModuleScript)
--
-- MY ANIMALS (draft, GUI round 20, phase 2, 2026-12-02). Max: "add 'My animals' also so players can equip the best
-- animals and see what animals they have in their plots", after a reference shot of another game's My Pets panel;
-- he chose the backpack version: animals beyond the plot's spots wait in a backpack, off the plot, and earn nothing
-- until put out.
--   ON YOUR PLOT n/spots  the animals on your fenced plot, best earner first, then the empty spots; each row has
--                         TAKE IN (to the backpack)
--   BACKPACK n            the animals waiting off the plot, best first; each row has PUT OUT (grey "PLOT FULL" when
--                         no spot is free); a green edge and an up arrow mark the ones EQUIP BEST would put out
--   bottom bar            +3 SPOTS with the next plot room's price (GameConfig.Burrow.roomPrices, the Upgrade
--                         workshop's PLOT SPACE step), what the plot earns a second, and EQUIP BEST (+n)
-- No selling here (selling is only at the Sell stands, the scripting plan's answer 8). Opens from the HUD's MY ANIMALS
-- button (Hud buttons.Animals) anywhere. Renders data handed to set(); every button only fires a request event and
-- the server checks and does it (then sends a new state). Not wired into the game yet.
-- EQUIP BEST's rule (MyAnimals.bestPlan, pure, for the server to mirror): the plot holds the `capacity` animals that
-- earn the most a second; on a tie the one already on the plot stays (no pointless swaps), then the rarer one.

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)
local Hud = require(script.Parent.Hud)

local MyAnimals = {}

export type Animal = {
	uid: string,
	id: string, -- the animal's id: its portrait is "animal_<id>"
	name: string,
	rarity: string,
	mutation: { name: string, color: Color3 }?,
	rate: number, -- coins a second while on the plot
	onPlot: boolean,
}

export type State = {
	animals: { Animal },
	capacity: number, -- spots on the plot (GameConfig.Burrow: rooms x animalsPerRoom)
	backpackSize: number?, -- nil: the backpack shows only its count
	-- the next plot room: how many spots it adds, its price, whether the player can pay (nil: the plot is at its top)
	spot: { gain: number, price: number, affordable: boolean }?,
	better: number?, -- what EQUIP BEST would change, from the server; nil: worked out here with bestPlan
}

export type MyAnimals = {
	root: Frame,
	set: (State) -> (),
	layout: (Device.Profile) -> (),
	open: () -> (),
	close: () -> (),
	closeButton: TextButton,
	putOut: BindableEvent, -- Fire(uid): put this animal out on the plot
	takeIn: BindableEvent, -- Fire(uid): take this animal into the backpack
	equipBest: BindableEvent, -- Fire(): fill the plot with the best earners
	buySpot: BindableEvent, -- Fire(): buy the next plot room (the Upgrade workshop's PLOT SPACE)
	spotButton: GuiObject, -- round 29: the +3 SPOTS button, for the first-minute guide
	equipButton: GuiObject, -- round 30: EQUIP BEST, for the guide's step after +3 SPOTS (Max: "Yes, add the step")
}

local WIDTH, HEIGHT = 820, 430
-- two columns of rows: 2 x 372 + 12 fills the list's 756 units (the body is 792; the list keeps 8 units each side
-- and 14 on the right for the scroll bar)
local ROW_W, ROW_H = 372, 104
local GAP = 12
local LIST_W = 2 * ROW_W + GAP
-- the bottom bar under the list: 84 units leave 14 between the list's edge and the bar's buttons (10.5 px on the
-- smallest phone; at 80 a row's button cut by the list's edge came 7 px from them)
local BAR_H = 84

local function rank(rarity: string): number
	return table.find(Theme.RarityOrder, rarity) or 0
end

-- The animals EQUIP BEST keeps on the plot: the `capacity` best earners (rate first; on a tie the one already on the
-- plot, then the rarer one, then the uid, so the answer never flips between two equal animals). Returns that set and
-- how many of them wait in the backpack now (the changes it makes; the HUD's MY ANIMALS count).
function MyAnimals.bestPlan(animals: { Animal }, capacity: number): ({ [string]: boolean }, number)
	local order = table.clone(animals)
	table.sort(order, function(a, b)
		if a.rate ~= b.rate then
			return a.rate > b.rate
		end
		if a.onPlot ~= b.onPlot then
			return a.onPlot
		end
		if rank(a.rarity) ~= rank(b.rarity) then
			return rank(a.rarity) > rank(b.rarity)
		end
		return a.uid < b.uid
	end)
	local best: { [string]: boolean } = {}
	local changes = 0
	for i = 1, math.min(capacity, #order) do
		local a = order[i]
		best[a.uid] = true
		if not a.onPlot then
			changes += 1
		end
	end
	return best, changes
end

local function clear(container: Instance)
	for _, child in container:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

-- a name as big as fits its width (21 units down to 17: 12.7 px on the smallest phone)
local function fitName(label: TextLabel, text: string, width: number)
	local size = 21
	while size > 17 and Kit.textWidth(text, size, "Display") > width do
		size -= 1
	end
	label.TextSize = size
end

function MyAnimals.new(gui: ScreenGui): MyAnimals
	local panel = Kit.panel({ Name = "MyAnimals", Title = "MY ANIMALS", Icon = "icon_animals", Width = WIDTH, Height = HEIGHT, Body = "Dark", Parent = gui })
	local body = panel.body
	local putOut = Instance.new("BindableEvent")
	local takeIn = Instance.new("BindableEvent")
	local equipBest = Instance.new("BindableEvent")
	local buySpot = Instance.new("BindableEvent")
	-- round 26: the rows' width follows the panel's (layout sets it): on a 16:9 phone the panel is 780 units wide,
	-- not 820, and rows of 372 were cut at both edges of the list on the iPhone 7
	local rowW, listW = ROW_W, LIST_W
	local current: State? = nil

	-- the list: the plot's rows, then the backpack's, one scroll
	local list = Kit.scroll({ Name = "List", Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 1, -8 - BAR_H), ZIndex = 5, Parent = body })
	Kit.padding(list, 6, 4, 14, 10)
	Kit.list(list, false, 10, "center")

	local function grid(name: string, order: number): Frame
		local g = Kit.frame({ Name = name, Size = UDim2.fromOffset(listW, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = order, ZIndex = 5, Parent = list })
		Kit.new("UIGridLayout", { CellSize = UDim2.fromOffset(rowW, ROW_H), CellPadding = UDim2.fromOffset(GAP, GAP), FillDirectionMaxCells = 2, SortOrder = Enum.SortOrder.LayoutOrder, Parent = g })
		return g
	end

	-- the bottom bar: +3 SPOTS, what the plot earns, EQUIP BEST
	local spotButton = Kit.button({ Name = "SpotButton", Swatch = "Green", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 10, 1, -8), Size = UDim2.fromOffset(252, 62), Text = "+3 SPOTS", TextSize = 22, Icon = "icon_fence", IconSize = 36, Corner = 12, Lip = 6, ZIndex = 8, Parent = body })
	Kit.image("icon_coin", { Name = "Coin", Size = UDim2.fromOffset(30, 30), LayoutOrder = 3, ZIndex = 9, Parent = spotButton.content })
	local spotPrice = Kit.text({ Name = "Price", Text = "", Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 22, Font = "Body", Color = Theme.Color.Coin, Stroke = 2.5, LayoutOrder = 4, ZIndex = 9, Parent = spotButton.content })
	local earn = Kit.frame({ Name = "Earn", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, -14, 1, -8), Size = UDim2.fromOffset(200, 62), ZIndex = 6, Parent = body })
	Kit.text({ Name = "Label", Text = "PLOT EARNS", Position = UDim2.fromOffset(0, 2), Size = UDim2.new(1, 0, 0, 24), TextSize = 18, Font = "Display", Color = Color3.fromRGB(230, 214, 190), Stroke = 2.5, ZIndex = 6, Parent = earn })
	local earnRow = Kit.frame({ Name = "Row", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 26), Size = UDim2.fromOffset(0, 34), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 6, Parent = earn })
	Kit.list(earnRow, true, 4, "center")
	Kit.image("icon_coin", { Size = UDim2.fromOffset(30, 30), LayoutOrder = 1, ZIndex = 7, Parent = earnRow })
	local earnText = Kit.text({ Name = "Value", Text = "", Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 26, Font = "Body", Color = Color3.fromRGB(160, 245, 120), Stroke = 2.5, LayoutOrder = 2, ZIndex = 7, Parent = earnRow })
	local bestButton = Kit.button({ Name = "EquipBest", Swatch = "Yellow", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -10, 1, -8), Size = UDim2.fromOffset(292, 62), Text = "EQUIP BEST", TextSize = 22, Icon = "icon_animals", IconSize = 40, Corner = 12, Lip = 6, ZIndex = 8, Parent = body })

	local better = 0
	local hasAnimals = false
	local plotFree = 0

	local function row(a: Animal, order: number, markBetter: boolean, parent: Instance)
		local card = Kit.frame({ Name = a.uid, BackgroundColor3 = Theme.Color.BodyCard, LayoutOrder = order, ZIndex = 6, Parent = parent })
		Kit.corner(card, 12)
		local edge = Kit.stroke(card, 2.5)
		if markBetter then
			edge.Color = Theme.Swatch.Green.bottom
			edge.Thickness = 4
		end
		local shine = Kit.frame({ Name = "Shine", Position = UDim2.fromOffset(10, 3), Size = UDim2.new(1, -20, 0, 3), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.8, ZIndex = 6, Parent = card })
		Kit.round(shine)
		-- the portrait on a plate in its rarity's colour (the Sell cards' plate)
		local tone = Theme.Rarity[a.rarity] or Theme.Rarity.Common
		local plate = Kit.frame({ Name = "Plate", Position = UDim2.fromOffset(8, 10), Size = UDim2.fromOffset(84, 84), BackgroundColor3 = tone:Lerp(Color3.new(1, 1, 1), 0.4), ZIndex = 7, Parent = card })
		Kit.corner(plate, 10)
		Kit.stroke(plate, 2.5)
		local studs = Kit.tile("stud", 18, { ImageTransparency = 0.6, ZIndex = 7, Parent = plate })
		Kit.corner(studs, 10)
		Kit.image("animal_" .. a.id, { Name = "Portrait", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(90, 90), ZIndex = 8, Parent = plate })
		if a.mutation then
			Kit.chip({ Parent = plate, Text = string.upper(a.mutation.name), Color = a.mutation.color, Height = 24, TextSize = 17, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, -2, 1, 6), ZIndex = 9 })
		end
		-- the name across the row's top, its rarity and what it earns under it, the button bottom right
		local nameText = string.upper(a.name)
		local name = Kit.text({ Name = "Name", Text = nameText, Position = UDim2.fromOffset(102, 8), Size = UDim2.fromOffset(rowW - 110, 28), TextSize = 21, Font = "Display", Stroke = 2.5, X = "left", ZIndex = 7, Parent = card })
		fitName(name, nameText, rowW - 110)
		-- Secret's colour is near black: its word is white on the dark card
		local word = if a.rarity == "Secret" then Color3.new(1, 1, 1) else tone
		Kit.text({ Name = "Rarity", Text = string.upper(a.rarity), Position = UDim2.fromOffset(102, 40), Size = UDim2.fromOffset(120, 24), TextSize = 18, Font = "Body", Color = word, Stroke = 2, X = "left", ZIndex = 7, Parent = card })
		if markBetter then
			Kit.image("icon_upgrade", { Name = "Better", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(math.min(210, rowW - 154), 52), Size = UDim2.fromOffset(28, 28), ZIndex = 8, Parent = card })
		end
		Kit.image("icon_coin", { Name = "Coin", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(100, 80), Size = UDim2.fromOffset(28, 28), ZIndex = 7, Parent = card })
		Kit.text({ Name = "Income", Text = `+{Hud.Number(a.rate)}/s`, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(130, 80), Size = UDim2.fromOffset(110, 30), TextSize = 20, Font = "Body", Color = Color3.fromRGB(160, 245, 120), Stroke = 2, X = "left", ZIndex = 7, Parent = card })
		-- 116 x 60 units: 87 x 45 px on the smallest phone
		local text, swatch
		if a.onPlot then
			text, swatch = "TAKE IN", "Blue"
		elseif plotFree > 0 then
			text, swatch = "PUT OUT", "Green"
		else
			text, swatch = "PLOT FULL", "Grey" -- grey is "cannot", with the reason in words
		end
		local action = Kit.button({ Name = "Action", Swatch = swatch, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -8, 1, -8), Size = UDim2.fromOffset(116, 60), Text = text, TextSize = 19, Corner = 10, Lip = 5, ZIndex = 9, Parent = card })
		action.button.Activated:Connect(function()
			if a.onPlot then
				takeIn:Fire(a.uid)
			elseif plotFree > 0 then
				putOut:Fire(a.uid)
			end
		end)
	end

	-- an empty spot on the plot: a faded card with the fence, so the plot's size reads at a glance
	local function emptySpot(order: number, parent: Instance)
		local card = Kit.frame({ Name = "Empty" .. order, BackgroundColor3 = Theme.Color.BodyCard, BackgroundTransparency = 0.55, LayoutOrder = order, ZIndex = 6, Parent = parent })
		Kit.corner(card, 12)
		Kit.stroke(card, 2.5, Theme.Ink, 0.45)
		local mid = Kit.frame({ Name = "Mid", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(0, 44), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 7, Parent = card })
		Kit.list(mid, true, 8, "center")
		Kit.image("icon_fence", { Size = UDim2.fromOffset(40, 40), ImageTransparency = 0.35, LayoutOrder = 1, ZIndex = 7, Parent = mid })
		Kit.text({ Text = "EMPTY SPOT", Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 20, Font = "Display", Color = Color3.fromRGB(214, 196, 172), Stroke = 2, LayoutOrder = 2, ZIndex = 7, Parent = mid })
	end

	local function note(text: string, order: number)
		Kit.text({ Name = "Note", Text = text, Size = UDim2.fromOffset(listW, 28), TextSize = 21, Font = "Hand", Color = Color3.fromRGB(236, 222, 198), Stroke = 0, LayoutOrder = order, ZIndex = 6, Parent = list })
	end

	local function set(s: State)
		current = s
		local plot, bag = {}, {}
		for _, a in s.animals do
			table.insert(if a.onPlot then plot else bag, a)
		end
		local byRate = function(a: Animal, b: Animal): boolean
			if a.rate ~= b.rate then
				return a.rate > b.rate
			end
			return rank(a.rarity) > rank(b.rarity)
		end
		table.sort(plot, byRate)
		table.sort(bag, byRate)
		local best, changes = MyAnimals.bestPlan(s.animals, s.capacity)
		better = if s.better ~= nil then s.better else changes
		hasAnimals = #s.animals > 0
		plotFree = math.max(s.capacity - #plot, 0)

		clear(list)
		Kit.section(list, `ON YOUR PLOT {#plot}/{s.capacity}`, 1, listW)
		local plotGrid = grid("Plot", 2)
		local total = 0
		for i, a in plot do
			total += a.rate
			row(a, i, false, plotGrid)
		end
		for i = 1, plotFree do
			emptySpot(#plot + i, plotGrid)
		end
		Kit.section(list, if s.backpackSize then `BACKPACK {#bag}/{s.backpackSize}` else `BACKPACK {#bag}`, 3, listW)
		if #bag > 0 then
			note("Animals in your backpack earn nothing until you put them out.", 4)
			local bagGrid = grid("Backpack", 5)
			for i, a in bag do
				row(a, i, best[a.uid] == true, bagGrid)
			end
		else
			note("Your backpack is empty. Animals you take in wait here.", 4)
		end
		list.CanvasPosition = Vector2.zero

		-- the bar
		earnText.Text = `+{Hud.Number(total)}/s`
		local spot = s.spot
		spotButton.button.Visible = spot ~= nil
		if spot then
			Kit.setSwatch(spotButton, if spot.affordable then "Green" else "Grey")
			if spotButton.label then
				spotButton.label.Text = `+{spot.gain} SPOTS`
			end
			spotPrice.Text = Hud.Number(spot.price)
		end
		local label = bestButton.label
		if better > 0 then
			Kit.setSwatch(bestButton, "Yellow")
			if label then
				label.Text = `EQUIP BEST (+{better})`
			end
		else
			Kit.setSwatch(bestButton, "Grey")
			if label then
				label.Text = if hasAnimals then "BEST ARE OUT" else "NO ANIMALS YET"
			end
		end
	end

	spotButton.button.Activated:Connect(function()
		buySpot:Fire()
	end)
	bestButton.button.Activated:Connect(function()
		if better > 0 then
			equipBest:Fire()
		end
	end)

	local function layout(p: Device.Profile)
		-- phones get 430 (Kit.fitPanel caps it); tablets and desktop the taller panel, so more rows show
		Kit.fitPanel(panel, p, gui, WIDTH, p.panelHeight or HEIGHT)
		-- the list's inner width: the panel's, less the body's margins (28) and the list's own (16 + 6 + 14)
		local inner = math.min(WIDTH, math.floor(p.panelWidth)) - 28 - 36
		local w = math.min(ROW_W, math.floor((inner - GAP) / 2))
		if w ~= rowW then
			rowW = w
			listW = 2 * w + GAP
			if current then
				set(current)
			end
		end
	end

	return {
		root = panel.root,
		set = set,
		layout = layout,
		open = function()
			Kit.open(panel.root, panel.pop)
		end,
		close = function()
			Kit.close(panel.root, panel.pop)
		end,
		closeButton = panel.close.button,
		putOut = putOut,
		takeIn = takeIn,
		equipBest = equipBest,
		buySpot = buySpot,
		spotButton = spotButton.button,
		equipButton = bestButton.button,
	}
end

return MyAnimals
