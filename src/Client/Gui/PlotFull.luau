--!strict
-- Dig for Animals: Gui/PlotFull
-- Install: StarterPlayerScripts/Client/Gui/PlotFull (ModuleScript)
--
-- Plot full! (draft, round 6, 2026-12-02): the old BurrowController's "Burrow full!" choice, redrawn.
-- When a dig brings home more animals than the plot holds, each one that did not fit waits
-- GameConfig.Burrow.heldSeconds (45 s) for a choice (ArtConfig.Held: the countdown turns red at
-- 10 s), one at a time ("1 of 3"):
--   SWAP   sell one of yours to make room and keep the new one (the server's ResolveOverflow sells
--          the one swapped out, so its row shows what it pays)
--   SELL   sell the new one (what the old panel called "Let go")
-- Time running out sells the new one. Your animals are listed from the weakest up, so the usual
-- swap is on top. There is no close button: the two choices and the timer end it. Renders data
-- handed to set(); the server decides. Not wired into the game yet.

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)
local Hud = require(script.Parent.Hud)

local PlotFull = {}

export type Animal = {
	uid: string?,
	id: string,
	name: string,
	rarity: string,
	mutation: { name: string, color: Color3 }?,
	income: string, -- "+31/s"
	incomeValue: number, -- for sorting
	coins: number, -- what selling it pays
	new: boolean?,
}
export type State = {
	incoming: Animal,
	secondsLeft: number,
	queue: number, -- animals waiting, this one included
	own: { Animal },
}
export type PlotFull = {
	root: Frame,
	set: (State) -> (),
	setSeconds: (number) -> (),
	layout: (Device.Profile) -> (),
	open: () -> (),
	close: () -> (),
	chosen: BindableEvent, -- Fire(uid) for a swap, Fire(nil) to sell the new one
}

local WIDTH, HEIGHT = 800, 430
local ROW_H = 76
local WARN_FROM = 10 -- ArtConfig.Held.warnFrom
local TIMER = Color3.fromRGB(235, 235, 245) -- ArtConfig.Held.timerColor
local WARN = Color3.fromRGB(255, 110, 100) -- ArtConfig.Held.warnColor

local function clear(container: Instance)
	for _, child in container:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

local function plateFor(parent: Instance, a: Animal, position: UDim2, size: Vector2, portrait: number, z: number): Frame
	local rarity = Theme.Rarity[a.rarity] or Theme.Rarity.Common
	local plate = Kit.frame({ Name = "Plate", Position = position, Size = UDim2.fromOffset(size.X, size.Y), BackgroundColor3 = rarity:Lerp(Color3.new(1, 1, 1), 0.4), ZIndex = z, Parent = parent })
	Kit.corner(plate, 10)
	Kit.stroke(plate, 2.5)
	local studs = Kit.tile("stud", 18, { ImageTransparency = 0.6, ZIndex = z, Parent = plate })
	Kit.corner(studs, 10)
	Kit.image("animal_" .. a.id, { Name = "Portrait", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(portrait, portrait), ZIndex = z + 1, Parent = plate })
	return plate
end

function PlotFull.new(gui: ScreenGui): PlotFull
	local panel = Kit.panel({ Name = "PlotFull", Title = "PLOT FULL!", Icon = "icon_fence", Width = WIDTH, Height = HEIGHT, Body = "Dark", Parent = gui })
	panel.close.button.Visible = false
	local body = panel.body
	local chosen = Instance.new("BindableEvent")
	local ink = Theme.Color.PaperInk

	-------------------------------------------------------------------- left: the new animal
	local card = Kit.frame({ Name = "Incoming", Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(228, 206), BackgroundColor3 = Theme.Color.Paper, ZIndex = 5, Parent = body })
	Kit.corner(card, 14)
	Kit.stroke(card, 3)
	local grain = Kit.tile("paper", 128, { ImageTransparency = 0.3, ZIndex = 5, Parent = card })
	Kit.corner(grain, 14)
	local cardContent = Kit.frame({ Name = "Content", Size = UDim2.fromScale(1, 1), ZIndex = 6, Parent = card })
	local sellNew = Kit.button({ Name = "SellNew", Swatch = "Orange", Position = UDim2.fromOffset(8, 222), Size = UDim2.fromOffset(228, 62), Text = "SELL IT", TextSize = 24, Icon = "icon_coin", IconSize = 32, Corner = 12, Lip = 6, ZIndex = 8, Parent = body })
	Kit.text({ Name = "Timeout", Text = "When time runs out, it is sold.", Position = UDim2.fromOffset(8, 290), Size = UDim2.fromOffset(228, 52), TextSize = 17, Font = "Body", Color = Color3.fromRGB(200, 206, 235), Stroke = 0, Wrap = true, ZIndex = 5, Parent = body })

	-------------------------------------------------------------------- right: the timer and your animals
	local right = Kit.frame({ Name = "Swap", Position = UDim2.fromOffset(248, 6), Size = UDim2.new(1, -256, 1, -12), ZIndex = 5, Parent = body })
	local timer = Kit.text({ Name = "Timer", Text = "", Position = UDim2.fromOffset(4, 0), Size = UDim2.new(1, -120, 0, 32), TextSize = 26, Font = "Body", Stroke = 2.5, X = "left", ZIndex = 6, Parent = right })
	local queueHolder = Kit.frame({ Name = "Queue", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 0), Size = UDim2.fromOffset(0, 32), ZIndex = 6, Parent = right })
	Kit.text({ Name = "Note", Text = "Keep it: swap out one of yours (it is sold).", Position = UDim2.fromOffset(4, 34), Size = UDim2.new(1, -8, 0, 26), TextSize = 18, Font = "Body", Color = Color3.fromRGB(200, 206, 235), Stroke = 0, X = "left", ZIndex = 6, Parent = right })
	local list = Kit.scroll({ Name = "Yours", Position = UDim2.fromOffset(0, 64), Size = UDim2.new(1, 0, 1, -64), ZIndex = 6, Parent = right })
	Kit.list(list, false, 8)
	Kit.padding(list, 2, 2, 12, 4)

	local current: State? = nil
	local nameRoom = 258 -- units a row's name has on one line (layout sets it from the panel's width)

	local function setSeconds(left: number)
		local s = current
		local more = if s and s.queue > 1 then s.queue else nil
		timer.Text = `{math.max(0, math.ceil(left))} s to choose`
		timer.TextColor3 = if left <= WARN_FROM then WARN else TIMER
		clear(queueHolder)
		if more then
			Kit.chip({ Parent = queueHolder, Text = `1 OF {more}`, Color = Theme.Swatch.Dark.top, Height = 32, TextSize = 18, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), ZIndex = 7 })
		end
	end

	local function row(a: Animal, order: number)
		local r = Kit.frame({ Name = a.uid or a.id, Size = UDim2.new(1, 0, 0, ROW_H), BackgroundColor3 = Theme.Color.Paper, LayoutOrder = order, ZIndex = 7, Parent = list })
		Kit.corner(r, 12)
		Kit.stroke(r, 2.5)
		local rowGrain = Kit.tile("paper", 128, { ImageTransparency = 0.3, ZIndex = 7, Parent = r })
		Kit.corner(rowGrain, 12)
		plateFor(r, a, UDim2.fromOffset(7, 7), Vector2.new(62, 62), 66, 8)
		-- the game's own naming puts the mutation first ("Muddy Bunny"); "sells for" keeps the coins
		-- apart from the income ("+20 coins" beside "+2/s" read as two kinds of income)
		local name = string.upper(if a.mutation then `{a.mutation.name} {a.name}` else a.name)
		-- round 26: a name too long for one line at 17 ("RAINBOW TITAN ALBINO CROCODILE") goes on two
		local nameSize, nameLines = Kit.fitName(name, nameRoom, 19, 17)
		local twoLine = nameLines == 2
		Kit.text({ Name = "Name", Text = name, Position = UDim2.fromOffset(78, if twoLine then 2 else 6), Size = UDim2.new(1, -78 - 160, 0, if twoLine then 40 else 30), TextSize = nameSize, Wrap = twoLine, Font = "Display", Color = ink, Stroke = 0, X = "left", ZIndex = 8, Parent = r })
		local gold = "#C48414"
		local green = "#2E962E"
		Kit.text({ Name = "Line", Text = `<font color="{green}">{a.income}</font>   sells for <font color="{gold}">{Hud.Number(a.coins)}</font>`, Position = UDim2.fromOffset(78, if twoLine then 44 else 38), Size = UDim2.new(1, -78 - 160, 0, 26), TextSize = 17, Font = "Body", Color = Theme.Color.PaperFaint, Stroke = 0, X = "left", Rich = true, ZIndex = 8, Parent = r })
		local swap = Kit.button({ Name = "SwapButton", Swatch = "Green", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(144, 62), Text = "SWAP", TextSize = 26, Corner = 12, Lip = 6, ZIndex = 9, Parent = r })
		swap.button.Activated:Connect(function()
			chosen:Fire(a.uid)
		end)
	end

	sellNew.button.Activated:Connect(function()
		chosen:Fire(nil)
	end)

	local function set(s: State)
		current = s
		local a = s.incoming
		clear(cardContent)
		-- round 26: a name too long for one line at 18 goes on two, and the plate gives the room
		local newName = string.upper(a.name)
		local newSize, newLines = Kit.fitName(newName, 208, 22, 18)
		local twoLine = newLines == 2
		local plate = plateFor(cardContent, a, UDim2.fromOffset(8, 8), Vector2.new(212, if twoLine then 100 else 118), if twoLine then 110 else 128, 6)
		if a.mutation then
			Kit.chip({ Parent = plate, Text = string.upper(a.mutation.name), Color = a.mutation.color, Height = 28, TextSize = 17, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, -2, 1, 6), ZIndex = 9 })
		end
		if a.new then
			-- inside the card's corner (at -20 it reached the timer line on the iPhone 7 capture)
			local tag = Kit.tag({ Text = "NEW!", Swatch = "Yellow", Position = UDim2.new(1, -44, 0, 22), Rotation = 10, TextSize = 19, Height = 30, ZIndex = 10, Parent = cardContent })
			Kit.rock(tag, 6, 1.4)
		end
		Kit.text({ Name = "Name", Text = newName, Position = UDim2.fromOffset(8, if twoLine then 116 else 130), Size = UDim2.new(1, -16, 0, if twoLine then 44 else 30), TextSize = newSize, Wrap = twoLine, Font = "Display", Color = ink, Stroke = 0, ZIndex = 7, Parent = cardContent })
		local facts = Kit.frame({ Name = "Facts", Position = UDim2.fromOffset(0, 164), Size = UDim2.new(1, 0, 0, 32), ZIndex = 7, Parent = cardContent })
		Kit.list(facts, true, 8, "center")
		Kit.chip({ Parent = facts, Text = string.upper(a.rarity), Color = Theme.Rarity[a.rarity] or Theme.Rarity.Common, Height = 28, TextSize = 17, LayoutOrder = 1, ZIndex = 8 })
		Kit.text({ Name = "Income", Text = a.income, Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 21, Font = "Body", Color = Color3.fromRGB(46, 150, 46), Stroke = 0, LayoutOrder = 2, ZIndex = 8, Parent = facts })
		local label = sellNew.label
		if label then
			label.Text = `SELL IT: +{Hud.Number(a.coins)}`
		end

		clear(list)
		local own = table.clone(s.own)
		table.sort(own, function(x, y)
			return x.incomeValue < y.incomeValue
		end)
		for i, o in own do
			row(o, i)
		end
		list.CanvasPosition = Vector2.zero
		setSeconds(s.secondsLeft)
	end

	local function layout(p: Device.Profile)
		Kit.fitPanel(panel, p, gui, WIDTH, HEIGHT)
		-- the row's width: the panel's, less the body's margins (28), the left column (256), the list's padding (14),
		-- the picture (78) and the SWAP button (160); 6 units spare
		local room = math.min(WIDTH, math.floor(p.panelWidth)) - 28 - 256 - 14 - 78 - 160 - 6
		if room ~= nameRoom then
			nameRoom = room
			if current then
				set(current)
			end
		end
	end

	return {
		root = panel.root,
		set = set,
		setSeconds = setSeconds,
		layout = layout,
		open = function()
			Kit.open(panel.root, panel.pop)
		end,
		close = function()
			Kit.close(panel.root, panel.pop)
		end,
		chosen = chosen,
	}
end

return PlotFull
