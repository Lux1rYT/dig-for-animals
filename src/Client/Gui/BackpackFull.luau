--!strict
-- Dig for Animals: Gui/BackpackFull
-- Install: StarterPlayerScripts/Client/Gui/BackpackFull (ModuleScript)
--
-- Backpack full! (draft, round 22, 2026-12-02; the throw loop's rules, Max: "Yes, all six"). A throw is refused while
-- the plot and the backpack are both full (Dive.Start fails "BackpackFull" with data { weakest }). The popup says why,
-- shows the two full counts and offers the ways to make room:
--   SELL <NAME>      one tap sells the weakest animal: the server's pick (BurrowService.Weakest, PlotMath.weakest: the
--                    lowest earner), named with what it pays on the button itself, so the tap is the confirmation.
--                    Max's exception to selling only at the Sell stands; it goes through the stands' own path
--                    (Burrow.Release(uid)).
--   MY ANIMALS       opens My Animals (the plot and the backpack)
--   BIGGER BACKPACK  the next backpack's price (GameConfig.Backpacks), green when you can pay, grey when you cannot,
--                    gone when you own the biggest. (A suggestion of this draft: the D1 rules name SELL WEAKEST and
--                    My Animals only.)
-- The red X is "not now". Nothing is sold without the tap. Renders data handed to set(); the server decides.
-- Status: draft, not wired in, not run in the game.

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)
local Hud = require(script.Parent.Hud)

local BackpackFull = {}

export type Weakest = {
	uid: string,
	id: string, -- the species ("CaveFrog"); its picture is animal_<id>
	name: string,
	rarity: string,
	mutation: { name: string, color: Color3 }?,
	coins: number, -- what selling it pays (the Sell stands' price)
	onPlot: boolean?, -- true on the plot, false in the backpack
	income: string?, -- "+2/s": shown for one on the plot (in the backpack it earns nothing)
}
export type State = {
	weakest: Weakest?, -- nil: nothing to sell (the card and SELL hide)
	plot: { used: number, capacity: number },
	backpack: { used: number, size: number },
	-- the next backpack (GameConfig.Backpacks); expected: Gear.Upgrade's expectedTier for it. nil: the biggest is owned
	nextPack: { name: string, size: number, price: number, affordable: boolean, expected: number? }?,
}
export type BackpackFull = {
	root: Frame,
	set: (State) -> (),
	layout: (Device.Profile) -> (),
	open: () -> (),
	close: () -> (),
	closeButton: TextButton,
	sell: BindableEvent, -- Fire(uid) when SELL is tapped
	myAnimals: BindableEvent, -- Fire() when MY ANIMALS is tapped
	upgrade: BindableEvent, -- Fire(expected) when an affordable BIGGER BACKPACK is tapped: Gear.Upgrade("Backpack", expected)
	sellButton: () -> GuiObject?, -- round 29: the SELL button for the first-minute guide (rebuilt on every set; nil with no weakest)
}

local WIDTH, HEIGHT = 760, 430
local CARD_W = 236
local RIGHT_X = 256 -- the right column: the reason, the counts and the buttons
local RIGHT_W = 468
local SELL_H = 112
local SMALL_W, SMALL_H = 230, 72 -- the counts
local BUTTON_W = 226 -- the two small buttons: 16 units apart (8 drew 6 px on the Galaxy A16)
local WARM = Color3.fromRGB(236, 222, 198) -- body text on the tunnel (as My Animals)
local FULL = Color3.fromRGB(255, 120, 100)
local POOR = Color3.fromRGB(255, 205, 200) -- a price you cannot pay (as the workshop)

local function clear(container: Instance)
	for _, child in container:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

-- The biggest size from `from` down to `floor` (steps of 2) at which `text` fits `width` units.
local function fitSize(text: string, from: number, floor: number, width: number, font: string): number
	local size = from
	while size > floor and Kit.textWidth(text, size, font) > width do
		size -= 2
	end
	return size
end

-- A line of text sized to its measured width (AutomaticSize under the panel's UIScale cut the last letter of a tag in
-- round 21).
local function line(text: string, size: number, font: string, props: { [string]: any }): TextLabel
	local label = Kit.text({
		Name = props.Name,
		Text = text,
		Size = UDim2.fromOffset(math.ceil(Kit.textWidth(text, size, font)) + 6, size + 6),
		TextSize = size,
		Font = font,
		Color = props.Color,
		Stroke = props.Stroke,
		LayoutOrder = props.LayoutOrder,
		ZIndex = props.ZIndex,
		Parent = props.Parent,
	})
	return label
end

function BackpackFull.new(gui: ScreenGui): BackpackFull
	local panel = Kit.panel({ Name = "BackpackFull", Title = "BACKPACK FULL!", Icon = "icon_backpack", Width = WIDTH, Height = HEIGHT, Body = "Dark", Parent = gui })
	local body = panel.body
	local ink = Theme.Color.PaperInk
	local sell = Instance.new("BindableEvent")
	local myAnimals = Instance.new("BindableEvent")
	local upgrade = Instance.new("BindableEvent")

	-------------------------------------------------------------------- left: the weakest animal on a paper card
	local card = Kit.frame({ Name = "Weakest", Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(CARD_W, 246), BackgroundColor3 = Theme.Color.Paper, ZIndex = 5, Parent = body })
	Kit.corner(card, 14)
	Kit.stroke(card, 3)
	local grain = Kit.tile("paper", 128, { ImageTransparency = 0.3, ZIndex = 5, Parent = card })
	Kit.corner(grain, 14)
	local cardContent = Kit.frame({ Name = "Content", Size = UDim2.fromScale(1, 1), ZIndex = 6, Parent = card })
	local hint = Kit.text({ Name = "Hint", Text = "It earns the least of all your animals.", Position = UDim2.fromOffset(8, 262), Size = UDim2.fromOffset(CARD_W, 50), TextSize = 17, Font = "Body", Color = WARM, Stroke = 0, Wrap = true, ZIndex = 5, Parent = body })

	-------------------------------------------------------------------- right: why, the counts, the ways to make room
	Kit.text({ Name = "Why", Text = "No room on your plot or in your backpack. Make room to throw again.", Position = UDim2.fromOffset(RIGHT_X, 6), Size = UDim2.fromOffset(RIGHT_W, 52), TextSize = 19, Font = "Body", Color = WARM, Stroke = 0, X = "left", Wrap = true, ZIndex = 5, Parent = body })
	local meters = Kit.frame({ Name = "Counts", Position = UDim2.fromOffset(RIGHT_X, 66), Size = UDim2.fromOffset(RIGHT_W, 46), ZIndex = 5, Parent = body })
	Kit.list(meters, true, 8)
	local actions = Kit.frame({ Name = "Actions", Position = UDim2.fromOffset(RIGHT_X, 124), Size = UDim2.fromOffset(RIGHT_W, 200), ZIndex = 5, Parent = body })

	-- A count on a dark well: icon, name, used/total (red when full).
	local function meter(icon: string, label: string, used: number, total: number, order: number)
		local m = Kit.frame({ Name = label, Size = UDim2.fromOffset(SMALL_W, 46), BackgroundColor3 = Theme.Color.Trench, BackgroundTransparency = 0.1, LayoutOrder = order, ZIndex = 6, Parent = meters })
		Kit.corner(m, 12)
		Kit.stroke(m, 2.5)
		Kit.padding(m, 8, 0, 10, 0)
		Kit.list(m, true, 8)
		Kit.image(icon, { Name = "Icon", Size = UDim2.fromOffset(38, 38), LayoutOrder = 1, ZIndex = 7, Parent = m })
		line(label, 18, "Display", { Name = "Label", LayoutOrder = 2, ZIndex = 7, Parent = m })
		line(`{used}/{total}`, 20, "Body", { Name = "Count", Color = if used >= total then FULL else Theme.Color.Income, Stroke = 2, LayoutOrder = 3, ZIndex = 7, Parent = m })
	end

	-- Two lines on a brick button's face: a big one over a small one, centred. `small` may carry an icon before it.
	local function twoLines(b: Kit.Button, big: string, bigSize: number, small: string, smallSize: number, smallIcon: string?, z: number): (TextLabel, TextLabel)
		-- measured widths, so the block sits beside a button's icon (the face's list centres them together)
		local iconW = if smallIcon then smallSize + 8 + 4 else 0
		local smallW = iconW + math.ceil(Kit.textWidth(small, smallSize, "Body")) + 6
		local width = math.max(math.ceil(Kit.textWidth(big, bigSize, "Display")) + 6, smallW)
		local lines = Kit.frame({ Name = "Lines", Size = UDim2.new(0, width, 1, 0), LayoutOrder = 2, ZIndex = z + 1, Parent = b.content })
		local list = Kit.list(lines, false, 0, "center")
		list.VerticalAlignment = Enum.VerticalAlignment.Center
		local top = line(big, bigSize, "Display", { Name = "Big", LayoutOrder = 1, ZIndex = z + 1, Parent = lines })
		local row = Kit.frame({ Name = "SmallRow", Size = UDim2.fromOffset(smallW, smallSize + 8), LayoutOrder = 2, ZIndex = z + 1, Parent = lines })
		Kit.list(row, true, 4, "center")
		if smallIcon then
			Kit.image(smallIcon, { Name = "Icon", Size = UDim2.fromOffset(smallSize + 8, smallSize + 8), LayoutOrder = 1, ZIndex = z + 1, Parent = row })
		end
		local bottom = line(small, smallSize, "Body", { Name = "Small", LayoutOrder = 2, ZIndex = z + 1, Parent = row })
		return top, bottom
	end

	local current: State? = nil

	local function set(s: State)
		current = s
		clear(meters)
		meter("icon_fence", "PLOT", s.plot.used, s.plot.capacity, 1)
		meter("icon_backpack", "BACKPACK", s.backpack.used, s.backpack.size, 2)

		-- the card
		clear(cardContent)
		local w = s.weakest
		card.Visible = w ~= nil
		hint.Visible = w ~= nil
		if w then
			local rarity = Theme.Rarity[w.rarity] or Theme.Rarity.Common
			-- round 26: a name too long for one line at 18 goes on two, and the plate gives the room
			local name = string.upper(w.name)
			local nameSize, nameLines = Kit.fitName(name, CARD_W - 20, 22, 18)
			local twoLine = nameLines == 2
			local plate = Kit.frame({ Name = "Plate", Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(CARD_W - 16, if twoLine then 112 else 128), BackgroundColor3 = rarity:Lerp(Color3.new(1, 1, 1), 0.4), ZIndex = 6, Parent = cardContent })
			Kit.corner(plate, 10)
			Kit.stroke(plate, 2.5)
			local studs = Kit.tile("stud", 18, { ImageTransparency = 0.6, ZIndex = 6, Parent = plate })
			Kit.corner(studs, 10)
			Kit.image("animal_" .. w.id, { Name = "Portrait", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = if twoLine then UDim2.fromOffset(110, 110) else UDim2.fromOffset(124, 124), ZIndex = 7, Parent = plate })
			if w.mutation then
				Kit.chip({ Parent = plate, Text = string.upper(w.mutation.name), Color = w.mutation.color, Height = 28, TextSize = 17, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, -2, 1, 6), ZIndex = 9 })
			end
			Kit.tag({ Text = "WEAKEST", Swatch = "Yellow", Position = UDim2.new(1, -50, 0, 20), Rotation = 8, TextSize = 17, Height = 30, ZIndex = 10, Parent = cardContent })
			Kit.text({ Name = "Name", Text = name, Position = UDim2.fromOffset(8, if twoLine then 130 else 142), Size = UDim2.new(1, -16, 0, if twoLine then 42 else 30), TextSize = nameSize, Font = "Display", Color = ink, Stroke = 0, Wrap = twoLine, ZIndex = 7, Parent = cardContent })
			local facts = Kit.frame({ Name = "Facts", Position = UDim2.fromOffset(0, 176), Size = UDim2.new(1, 0, 0, 32), ZIndex = 7, Parent = cardContent })
			Kit.list(facts, true, 8, "center")
			Kit.chip({ Parent = facts, Text = string.upper(w.rarity), Color = rarity, Height = 28, TextSize = 17, LayoutOrder = 1, ZIndex = 8 })
			if w.onPlot ~= false and w.income then
				line(w.income, 20, "Body", { Name = "Income", Color = Color3.fromRGB(46, 150, 46), Stroke = 0, LayoutOrder = 2, ZIndex = 8, Parent = facts })
			end
			Kit.text({ Name = "Where", Text = if w.onPlot == false then "In your backpack" else "On your plot", Position = UDim2.fromOffset(8, 212), Size = UDim2.new(1, -16, 0, 24), TextSize = 17, Font = "Body", Color = Theme.Color.PaperFaint, Stroke = 0, ZIndex = 7, Parent = cardContent })
		end

		-- the buttons
		clear(actions)
		local y = 0
		if w then
			local b = Kit.button({ Name = "Sell", Swatch = "Orange", Position = UDim2.fromOffset(0, 0), Size = UDim2.fromOffset(RIGHT_W, SELL_H), Corner = 14, Lip = 7, ZIndex = 9, Parent = actions })
			local what = string.upper(if w.mutation then `{w.mutation.name} {w.name}` else w.name)
			local big = `SELL {what}`
			twoLines(b, big, fitSize(big, 30, 20, RIGHT_W - 36, "Display"), `+{Hud.Number(w.coins)} coins`, 22, "icon_coin", 9)
			local uid = w.uid
			b.button.Activated:Connect(function()
				sell:Fire(uid)
			end)
			y = SELL_H + 16
		end
		local nextPack = s.nextPack
		local animals = Kit.button({ Name = "MyAnimals", Swatch = "Blue", Position = UDim2.fromOffset(0, y), Size = UDim2.fromOffset(if nextPack then BUTTON_W else RIGHT_W, SMALL_H), Text = "MY ANIMALS", TextSize = 22, Icon = "icon_animals", IconSize = 46, Corner = 12, Lip = 6, ZIndex = 9, Parent = actions })
		animals.button.Activated:Connect(function()
			myAnimals:Fire()
		end)
		if nextPack then
			local affordable = nextPack.affordable
			local b = Kit.button({ Name = "BiggerBackpack", Swatch = if affordable then "Green" else "Grey", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, y), Size = UDim2.fromOffset(BUTTON_W, SMALL_H), Icon = "icon_backpack", IconSize = 40, Corner = 12, Lip = 6, ZIndex = 9, Parent = actions })
			local _, price = twoLines(b, "BIGGER BACKPACK", 18, Hud.Number(nextPack.price), 20, "icon_coin", 9)
			if not affordable then
				price.TextColor3 = POOR
			end
			b.button.Activated:Connect(function()
				local np = current and current.nextPack
				if np and np.affordable then
					upgrade:Fire(np.expected)
				end
			end)
		end
	end

	local function layout(p: Device.Profile)
		Kit.fitPanel(panel, p, gui, WIDTH, HEIGHT)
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
		sell = sell,
		myAnimals = myAnimals,
		upgrade = upgrade,
		sellButton = function(): GuiObject?
			local b = actions:FindFirstChild("Sell")
			return if b and b:IsA("GuiObject") then b else nil
		end,
	}
end

return BackpackFull
