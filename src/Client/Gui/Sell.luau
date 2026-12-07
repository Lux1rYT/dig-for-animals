--!strict
-- Dig for Animals: Gui/Sell
-- Install: StarterPlayerScripts/Client/Gui/Sell (ModuleScript)
--
-- The Sell stand (draft, round 6, 2026-12-02): the animals on your plot as cards; tap the ones to
-- sell, then SELL and SURE? (two taps: selling cannot be undone). Selling is the server's
-- Burrow.Release: an animal pays GameConfig.Economy.releaseCoinsPerIncome (10) times its coins a
-- second, the same price the dig's "plot full" choice pays. Cards run from the cheapest up (rarity,
-- then price), so the usual sale is at the top. The plot line shows how full it is (the world
-- brief: the animals live on your fenced plot). Opens at the hub's Sell stands. Renders data handed
-- to set(); the picking is this screen's own, the server sells. Not wired into the game yet.

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)
local Hud = require(script.Parent.Hud)

local Sell = {}

export type Animal = {
	uid: string,
	id: string,
	name: string,
	rarity: string,
	mutation: { name: string, color: Color3 }?,
	income: string, -- "+12/s"
	coins: number, -- what selling it pays
}
export type State = {
	coins: number,
	used: number, -- animals on the plot
	capacity: number,
	animals: { Animal },
	picked: { string }?, -- uids picked already (the preview; the game starts with none)
	confirm: boolean?, -- show the SURE? step (the preview)
}
export type Sell = {
	root: Frame,
	set: (State) -> (),
	setCoins: (number) -> (), -- the wallet only; cards and picks stay
	layout: (Device.Profile) -> (),
	open: () -> (),
	close: () -> (),
	closeButton: TextButton,
	sold: BindableEvent, -- Fire({ uid }) after SURE?
	sellButton: GuiObject, -- round 29: the SELL button, for the first-minute guide
}

local WIDTH, HEIGHT = 820, 430
local CARD_W, CARD_H = 140, 172
local CONFIRM_SECONDS = 3 -- SURE? turns back into SELL after this

local function clear(container: Instance)
	for _, child in container:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

local function rank(rarity: string): number
	return table.find(Theme.RarityOrder, rarity) or 0
end

function Sell.new(gui: ScreenGui): Sell
	local panel = Kit.panel({ Name = "Sell", Title = "SELL ANIMALS", Icon = "icon_coin", Width = WIDTH, Height = HEIGHT, Body = "Dark", Parent = gui })
	local body = panel.body
	local sold = Instance.new("BindableEvent")

	-- the plot line and the wallet
	local plot = Kit.frame({ Name = "Plot", Position = UDim2.fromOffset(10, 8), Size = UDim2.fromOffset(0, 40), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Color3.fromRGB(18, 20, 40), BackgroundTransparency = 0.25, ZIndex = 5, Parent = body })
	Kit.round(plot)
	Kit.stroke(plot, 2.5)
	Kit.padding(plot, 6, 0, 16, 0)
	Kit.list(plot, true, 6)
	Kit.image("icon_fence", { Size = UDim2.fromOffset(36, 36), LayoutOrder = 1, ZIndex = 6, Parent = plot })
	local plotText = Kit.text({ Name = "Count", Text = "", Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 21, Font = "Display", Stroke = 2.5, LayoutOrder = 2, ZIndex = 6, Parent = plot })
	local wallet = Kit.frame({ Name = "Wallet", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 8), Size = UDim2.fromOffset(0, 40), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Color3.fromRGB(18, 20, 40), BackgroundTransparency = 0.25, ZIndex = 5, Parent = body })
	Kit.round(wallet)
	Kit.stroke(wallet, 2.5)
	Kit.padding(wallet, 8, 0, 16, 0)
	Kit.list(wallet, true, 6)
	Kit.image("icon_coin", { Size = UDim2.fromOffset(34, 34), LayoutOrder = 1, ZIndex = 6, Parent = wallet })
	local coinsText = Kit.text({ Name = "Coins", Text = "0", Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 24, Font = "Body", Color = Theme.Color.Coin, Stroke = 2, LayoutOrder = 2, ZIndex = 6, Parent = wallet })

	-- the cards: a grid that scrolls; the first row shows whole and the next one peeks. 12 units
	-- between cards: 9 px on the smallest phone (10 drew 7.5); the grid stops 10 units above SELL
	-- (it fills the body between the plot line and the bottom bar: 214 units on phones, more rows
	-- on the taller panels of bigger screens)
	local grid = Kit.scroll({ Name = "Cards", Position = UDim2.fromOffset(8, 56), Size = UDim2.new(1, -16, 1, -56 - 84), ZIndex = 5, Parent = body })
	local gridLayout = Kit.new("UIGridLayout", { CellSize = UDim2.fromOffset(CARD_W, CARD_H), CellPadding = UDim2.fromOffset(12, 12), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center, Parent = grid })
	local _ = gridLayout
	Kit.padding(grid, 4, 4, 12, 8)
	local empty = Kit.text({ Name = "Empty", Text = "No animals on your plot yet. Dig some up!", Position = UDim2.fromOffset(20, 120), Size = UDim2.new(1, -40, 0, 40), TextSize = 21, Font = "Body", Color = Color3.fromRGB(200, 206, 235), Stroke = 0, Wrap = true, ZIndex = 5, Parent = body })

	-- the bottom bar: what is picked, and SELL
	local summary = Kit.text({ Name = "Summary", Text = "", Position = UDim2.new(0, 14, 1, -66), Size = UDim2.new(1, -330, 0, 58), TextSize = 21, Font = "Body", Color = Color3.fromRGB(220, 226, 250), Stroke = 0, X = "left", Wrap = true, Rich = true, ZIndex = 5, Parent = body })
	local sellButton = Kit.button({ Name = "SellButton", Swatch = "Grey", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -10, 1, -8), Size = UDim2.fromOffset(290, 62), Text = "SELL", TextSize = 26, Icon = "icon_coin", IconSize = 34, Corner = 12, Lip = 6, ZIndex = 8, Parent = body })

	local animals: { Animal } = {}
	-- round 26: big numbers ("+12.4K/s" beside "124K") do not fit side by side in a card: then every card is 20
	-- units taller, with what it earns over what it sells for
	local stacked = false
	local STACK_ADD = 20
	local picked: { [string]: boolean } = {}
	local confirming = false
	local confirmToken = 0
	local cards: { [string]: { check: Frame, edge: UIStroke } } = {}

	local function total(): (number, number)
		local n, coins = 0, 0
		for _, a in animals do
			if picked[a.uid] then
				n += 1
				coins += a.coins
			end
		end
		return n, coins
	end

	local function refresh()
		local n, coins = total()
		for uid, c in cards do
			c.check.Visible = picked[uid] == true
			c.edge.Color = if picked[uid] then Theme.Swatch.Green.bottom else Theme.Ink
			c.edge.Thickness = if picked[uid] then 5 else 2.5
		end
		local gold = "#FFD648"
		summary.Text = if n == 0 then "Tap animals to pick them." else `{n} picked: <font color="{gold}">+{Hud.Number(coins)}</font> coins`
		local label = sellButton.label
		if n == 0 then
			Kit.setSwatch(sellButton, "Grey")
			if label then
				label.Text = "SELL"
			end
		elseif confirming then
			Kit.setSwatch(sellButton, "Orange")
			if label then
				label.Text = `SURE? +{Hud.Number(coins)}`
			end
		else
			Kit.setSwatch(sellButton, "Green")
			if label then
				label.Text = `SELL {n}: +{Hud.Number(coins)}`
			end
		end
	end

	local function card(a: Animal, order: number)
		local button = Kit.new("TextButton", { Name = a.uid, Text = "", AutoButtonColor = false, BackgroundTransparency = 1, LayoutOrder = order, ZIndex = 6, Parent = grid })
		local visual = Kit.frame({ Name = "Visual", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Color.Paper, ZIndex = 6, Parent = button })
		Kit.corner(visual, 12)
		local edge = Kit.stroke(visual, 2.5)
		local grain = Kit.tile("paper", 128, { ImageTransparency = 0.3, ZIndex = 6, Parent = visual })
		Kit.corner(grain, 12)
		local rarity = Theme.Rarity[a.rarity] or Theme.Rarity.Common
		local plate = Kit.frame({ Name = "Plate", Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 0, 80), BackgroundColor3 = rarity:Lerp(Color3.new(1, 1, 1), 0.4), ZIndex = 7, Parent = visual })
		Kit.corner(plate, 9)
		Kit.stroke(plate, 2.5)
		local studs = Kit.tile("stud", 18, { ImageTransparency = 0.6, ZIndex = 7, Parent = plate })
		Kit.corner(studs, 9)
		Kit.image("animal_" .. a.id, { Name = "Portrait", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(88, 88), ZIndex = 8, Parent = plate })
		-- round 26: a name on two lines starts right under the plate, so the mutation's chip stays inside the plate
		-- there (hanging 6 units below, it covered the first line of "TITAN ALBINO CROCODILE")
		local twoLine = Kit.textWidth(string.upper(a.name), 17, "Display") > CARD_W - 10
		if a.mutation then
			Kit.chip({ Parent = plate, Text = string.upper(a.mutation.name), Color = a.mutation.color, Height = 26, TextSize = 17, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, -2, 1, if twoLine then -2 else 6), ZIndex = 9 })
		end
		local ink = Theme.Color.PaperInk
		Kit.text({ Name = "Name", Text = string.upper(a.name), Position = UDim2.fromOffset(4, 90), Size = UDim2.new(1, -8, 0, 38), TextSize = 17, Font = "Display", Color = ink, Stroke = 0, Wrap = true, ZIndex = 7, Parent = visual })
		local price: Frame
		if stacked then
			Kit.text({ Name = "Income", Text = a.income, Position = UDim2.fromOffset(4, 130), Size = UDim2.new(1, -8, 0, 24), TextSize = 18, Font = "Body", Color = Color3.fromRGB(46, 150, 46), Stroke = 0, ZIndex = 7, Parent = visual })
			price = Kit.frame({ Name = "Price", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 154), Size = UDim2.fromOffset(0, 30), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 7, Parent = visual })
		else
			Kit.text({ Name = "Income", Text = a.income, Position = UDim2.fromOffset(8, 132), Size = UDim2.new(0.5, -8, 0, 30), TextSize = 18, Font = "Body", Color = Color3.fromRGB(46, 150, 46), Stroke = 0, X = "left", ZIndex = 7, Parent = visual })
			price = Kit.frame({ Name = "Price", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 132), Size = UDim2.fromOffset(0, 30), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 7, Parent = visual })
		end
		Kit.list(price, true, 2, "right")
		Kit.image("icon_coin", { Size = UDim2.fromOffset(24, 24), LayoutOrder = 1, ZIndex = 8, Parent = price })
		Kit.text({ Text = Hud.Number(a.coins), Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 18, Font = "Body", Color = Color3.fromRGB(196, 132, 20), Stroke = 0, LayoutOrder = 2, ZIndex = 8, Parent = price })
		-- the pick mark
		local check = Kit.frame({ Name = "Picked", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 4, 0, -4), Size = UDim2.fromOffset(40, 40), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 10, Parent = visual })
		Kit.round(check)
		Kit.stroke(check, 2.5)
		Kit.gradient(check, Theme.Swatch.Green.top, Theme.Swatch.Green.bottom)
		Kit.image("icon_check", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(30, 30), ZIndex = 11, Parent = check })
		Kit.pressable(button, visual)
		cards[a.uid] = { check = check, edge = edge }
		button.Activated:Connect(function()
			picked[a.uid] = not picked[a.uid] or nil
			confirming = false
			refresh()
		end)
	end

	sellButton.button.Activated:Connect(function()
		local n = total()
		if n == 0 then
			return
		end
		if not confirming then
			confirming = true
			confirmToken += 1
			local token = confirmToken
			task.delay(CONFIRM_SECONDS, function()
				if confirming and token == confirmToken then
					confirming = false
					refresh()
				end
			end)
			refresh()
			return
		end
		confirming = false
		local uids = {}
		for _, a in animals do
			if picked[a.uid] then
				table.insert(uids, a.uid)
			end
		end
		table.clear(picked)
		refresh()
		sold:Fire(uids)
	end)

	local function set(s: State)
		plotText.Text = `YOUR PLOT {s.used}/{s.capacity}`
		coinsText.Text = Hud.Number(s.coins)
		animals = table.clone(s.animals)
		table.sort(animals, function(a, b)
			if rank(a.rarity) ~= rank(b.rarity) then
				return rank(a.rarity) < rank(b.rarity)
			end
			return a.coins < b.coins
		end)
		clear(grid)
		table.clear(cards)
		local keep: { [string]: boolean } = {}
		for _, uid in s.picked or {} do
			keep[uid] = true
		end
		picked = keep
		stacked = false
		for _, a in animals do
			-- the income has half the card less 8; the price (a coin, the number) the other half less 6
			if Kit.textWidth(a.income, 18, "Body") > CARD_W / 2 - 10 or Kit.textWidth(Hud.Number(a.coins), 18, "Body") + 26 > CARD_W / 2 - 8 then
				stacked = true
			end
		end
		gridLayout.CellSize = UDim2.fromOffset(CARD_W, CARD_H + (if stacked then STACK_ADD else 0))
		for i, a in animals do
			card(a, i)
		end
		grid.Visible = #animals > 0
		empty.Visible = #animals == 0
		confirming = s.confirm == true
		refresh()
	end

	-- the wallet ticks up while the panel is open (income keeps adding): this redraws only the
	-- number, so the cards, the picks and the SURE? step stay as they are
	local function setCoins(n: number)
		coinsText.Text = Hud.Number(n)
	end

	local function layout(p: Device.Profile)
		-- phones get 430 (Kit.fitPanel caps it); tablets and desktop the taller panel height,
		-- so two rows of cards show (430 showed one on the iPad capture)
		Kit.fitPanel(panel, p, gui, WIDTH, p.panelHeight or HEIGHT)
	end

	return {
		root = panel.root,
		set = set,
		setCoins = setCoins,
		layout = layout,
		open = function()
			Kit.open(panel.root, panel.pop)
		end,
		close = function()
			Kit.close(panel.root, panel.pop)
		end,
		closeButton = panel.close.button,
		sold = sold,
		sellButton = sellButton.button,
	}
end

return Sell
