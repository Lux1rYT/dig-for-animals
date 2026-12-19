--!strict
-- Dig for Animals: Gui/Rebirth
-- Install: StarterPlayerScripts/Client/Gui/Rebirth (ModuleScript)
--
-- Rebirth (round 13 redraw, 2026-12-02; round 2 drew the first one). Four parts, each under a
-- wooden sign, after Max's reference (a rebirth panel with YOU GET, YOU NEED, YOU LOSE and YOU
-- KEEP; conventions only):
--   YOU GET    the coin multiplier after this rebirth (a gold card), and the rebirth count
--              going up (two stone badges with an arrow between)
--   YOU NEED   one row per requirement: a tick or a lock, what it is, a bar, and DONE! or how far
--   YOU LOSE   what starts over (decision Q8: coins, Dig Power, snacks, plot animals)
--   YOU KEEP   what stays (shovels, boulders, the index, the deepest record)
-- and one REBIRTH! button: grey with the reason while a requirement is missing ("NEED COINS"),
-- purple when ready, and red "TAP AGAIN!" for 3 seconds after the first tap (no rebirth by
-- accident). Numbers come from GameConfig.Rebirth through set(): cost(n) = 100M x 5^n,
-- multiplier = 2^n. The server does the rebirth; this only shows it. Not wired into the game yet.

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)
local Assets = require(script.Parent.Assets)

local Rebirth = {}

export type State = {
	rebirths: number,
	now: number, -- coin multiplier now
	after: number, -- after this rebirth
	coins: number,
	bought: number?, -- round 26: coins bought with Robux still in the balance (the CoinsBought attribute); they do not pay a rebirth
	cost: number,
	biome: string, -- the biome that must be open
	biomeOpen: boolean,
	keep: { string },
	reset: { string },
	armed: boolean?, -- the first tap happened: the button asks for a second
}
export type Rebirth = {
	root: Frame,
	set: (State) -> (),
	layout: (Device.Profile) -> (),
	open: () -> (),
	close: () -> (),
	closeButton: TextButton,
	confirm: TextButton,
	confirmed: BindableEvent, -- fires on the second tap; the game asks the server
}

local WIDTH = 820
local WHITE = Color3.new(1, 1, 1)
local GREEN_TEXT = Color3.fromRGB(150, 240, 110)

local SUFFIXES = { "", "K", "M", "B", "T", "Qa" }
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

-- What each kept or lost thing looks like, and a short name for its tile.
local ITEMS: { [string]: { icon: string, label: string } } = {
	Coins = { icon = "icon_coin", label = "Coins" },
	["Dig Power"] = { icon = "icon_hammer", label = "Dig Power" },
	Snacks = { icon = "snack_Carrot", label = "Snacks" },
	["Caught animals"] = { icon = "icon_paw", label = "Animals" },
	["Plot animals"] = { icon = "icon_paw", label = "Animals" },
	Shovels = { icon = "shovel_FieldSpade", label = "Shovels" },
	Boulders = { icon = "boulder_Granite", label = "Boulders" },
	["Animal Index"] = { icon = "icon_book", label = "Index" },
	Index = { icon = "icon_book", label = "Index" },
	["Deepest record"] = { icon = "icon_rope", label = "Record" },
	-- fence levels (2026-12-18): plot space is the fence level now (a rebirth keeps it, under "Upgrades")
	["Burrow rooms"] = { icon = "icon_fence", label = "Fence" },
	Fence = { icon = "icon_fence", label = "Fence" },
	["Fence level"] = { icon = "icon_fence", label = "Fence" },
	Upgrades = { icon = "icon_upgrade", label = "Upgrades" }, -- launch: the workshop's ladders (it fell back to the box)
}

local function itemOf(text: string): { icon: string, label: string }
	local key = string.gsub(text, "%s*%b()", "")
	return ITEMS[key] or { icon = "icon_box", label = key }
end

function Rebirth.new(gui: ScreenGui): Rebirth
	local panel = Kit.panel({ Name = "Rebirth", Title = "REBIRTH", Icon = "icon_rebirth", IconSize = 108, Width = WIDTH, Body = "Dark", Parent = gui })
	local body = panel.body
	local confirmed = Instance.new("BindableEvent")

	local left = Kit.frame({ Name = "Left", Position = UDim2.fromOffset(12, 8), Size = UDim2.new(0.56, -18, 0, 262), ZIndex = 5, Parent = body })
	local right = Kit.frame({ Name = "Right", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 8), Size = UDim2.new(0.44, -18, 0, 262), ZIndex = 5, Parent = body })

	local function heading(parent: Instance, text: string, y: number): Frame
		local sign = Kit.sign({ Name = "Heading", Text = text, Height = 34, TextSize = 21, Position = UDim2.fromOffset(0, y), Rotation = -1.5, ZIndex = 7, Parent = parent })
		return sign
	end

	-------------------------------------------------------------------- YOU GET
	heading(left, "YOU GET", 0)
	-- the rebirth count going up: two stone badges and an arrow
	local count = Kit.frame({ Name = "Count", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, -4), Size = UDim2.fromOffset(150, 42), ZIndex = 7, Parent = left })
	local function badge(x: number, gold: boolean): TextLabel
		local disc = Kit.frame({ Name = "Badge", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(x, 0, 0.5, 0), Size = UDim2.fromOffset(42, 42), BackgroundColor3 = WHITE, ZIndex = 7, Parent = count })
		Kit.round(disc)
		Kit.stroke(disc, 3)
		Kit.gradient(disc, if gold then Theme.Swatch.Yellow.top else Color3.fromRGB(196, 190, 182), if gold then Theme.Swatch.Orange.bottom else Color3.fromRGB(122, 116, 110))
		local shine = Kit.frame({ Position = UDim2.fromOffset(8, 5), Size = UDim2.fromOffset(16, 9), BackgroundColor3 = WHITE, BackgroundTransparency = 0.4, ZIndex = 7, Parent = disc })
		Kit.round(shine)
		return Kit.text({ Text = "0", TextSize = 24, Font = "Display", Stroke = 2.5, ZIndex = 8, Parent = disc })
	end
	local fromText = badge(0.14, false)
	Kit.image("icon_upgrade", { Name = "Arrow", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(38, 38), Rotation = 90, ZIndex = 7, Parent = count })
	local toText = badge(0.86, true)

	local getCard = Kit.frame({ Name = "Get", Position = UDim2.fromOffset(0, 42), Size = UDim2.new(1, 0, 0, 74), BackgroundColor3 = WHITE, ClipsDescendants = true, ZIndex = 6, Parent = left })
	Kit.corner(getCard, 14)
	Kit.stroke(getCard, 3)
	Kit.gradient(getCard, Theme.Swatch.Yellow.top, Theme.Swatch.Orange.bottom)
	local getStuds = Kit.tile("stud", 24, { ImageTransparency = 0.6, ZIndex = 6, Parent = getCard })
	Kit.corner(getStuds, 14)
	local burst = Kit.image("sunburst", { Name = "Burst", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(52, 37), Size = UDim2.fromOffset(240, 240), ImageTransparency = 0.45, ZIndex = 6, Parent = getCard })
	Kit.spin(burst, Theme.Motion.sunburstSpeed)
	Kit.image("icon_coin", { Name = "Coin", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(52, 37), Size = UDim2.fromOffset(58, 58), ZIndex = 7, Parent = getCard })
	local multText = Kit.text({ Name = "Multiplier", Text = "x2", Position = UDim2.fromOffset(96, 2), Size = UDim2.fromOffset(110, 48), TextSize = 46, Font = "Display", Stroke = 4, X = "left", ZIndex = 7, Parent = getCard })
	Kit.text({ Name = "What", Text = "COINS", Position = UDim2.fromOffset(98, 46), Size = UDim2.fromOffset(110, 24), TextSize = 20, Font = "Display", Stroke = 2.5, X = "left", ZIndex = 7, Parent = getCard })
	local getNote = Kit.text({ Name = "Note", Text = "", Position = UDim2.fromOffset(204, 8), Size = UDim2.new(1, -214, 1, -16), TextSize = 18, Font = "Body", Stroke = 2, X = "left", Wrap = true, ZIndex = 7, Parent = getCard })

	-------------------------------------------------------------------- YOU NEED
	heading(left, "YOU NEED", 124)
	-- a row: a tick or a lock, what it is (a small caption over the value), a bar, DONE! or how far
	local function needRow(y: number, caption: string): (ImageLabel, TextLabel, Kit.Progress, TextLabel, TextLabel)
		local row = Kit.frame({ Name = "Need_" .. caption, Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = Theme.Color.Trench, BackgroundTransparency = 0.15, ZIndex = 6, Parent = left })
		Kit.corner(row, 10)
		Kit.stroke(row, 2, WHITE, 0.85)
		local icon = Kit.image("icon_check", { Name = "Icon", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 6, 0.5, 0), Size = UDim2.fromOffset(30, 30), ZIndex = 7, Parent = row })
		local captionLabel = Kit.text({ Name = "Caption", Text = caption, Position = UDim2.fromOffset(42, 2), Size = UDim2.new(0.56, -42, 0, 18), TextSize = 17, Font = "Body", Color = Color3.fromRGB(214, 196, 176), Stroke = 0, X = "left", ZIndex = 7, Parent = row })
		local value = Kit.text({ Name = "Value", Text = "", Position = UDim2.fromOffset(42, 19), Size = UDim2.new(0.56, -42, 0, 23), TextSize = 21, Font = "Display", Stroke = 2.5, X = "left", ZIndex = 7, Parent = row })
		local bar = Kit.progress({ Size = UDim2.new(0.2, 0, 0, 16), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0.56, 2, 0.5, 0), Fill = 0, Swatch = "Green", Text = "", TextSize = 17, ZIndex = 7, Parent = row })
		bar.text.Visible = false
		local status = Kit.text({ Name = "Status", Text = "", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 0), Size = UDim2.new(0.24, -14, 1, 0), TextSize = 19, Font = "Display", Stroke = 2.5, X = "right", ZIndex = 7, Parent = row })
		return icon, value, bar, status, captionLabel
	end
	local coinIcon, coinLabel, coinBar, coinStatus, coinCaption = needRow(166, "COINS")
	local biomeIcon, biomeLabel, biomeBar, biomeStatus = needRow(214, "OPEN THIS BIOME")

	-------------------------------------------------------------------- YOU LOSE and YOU KEEP
	local function tiles(y: number, title: string, mark: string): Frame
		heading(right, title, y)
		Kit.image(mark, { Name = "Mark", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -2, 0, y), Size = UDim2.fromOffset(30, 30), ZIndex = 7, Parent = right })
		local box = Kit.frame({ Name = title, Position = UDim2.fromOffset(0, y + 42), Size = UDim2.new(1, 0, 0, 76), BackgroundColor3 = Theme.Color.Trench, BackgroundTransparency = 0.15, ZIndex = 6, Parent = right })
		Kit.corner(box, 12)
		Kit.stroke(box, 2, WHITE, 0.85)
		local list = Kit.list(box, true, 4, "center")
		list.HorizontalFlex = Enum.UIFlexAlignment.SpaceEvenly
		return box
	end
	local loseBox = tiles(0, "YOU LOSE", "icon_lock")
	local keepBox = tiles(124, "YOU KEEP", "icon_check")
	local function fillTiles(box: Frame, items: { string })
		for _, child in box:GetChildren() do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		for order, text in items do
			local item = itemOf(text)
			local tile = Kit.frame({ Name = item.label, Size = UDim2.fromOffset(70, 74), LayoutOrder = order, ZIndex = 7, Parent = box })
			Kit.image(item.icon, { Name = "Icon", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 4), Size = UDim2.fromOffset(46, 46), ZIndex = 7, Parent = tile })
			Kit.text({ Name = "Label", Text = item.label, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -4), Size = UDim2.fromOffset(78, 20), TextSize = 17, Font = "Body", Stroke = 2, ZIndex = 8, Parent = tile })
		end
	end

	-------------------------------------------------------------------- the button
	local confirm = Kit.button({ Name = "Confirm", Swatch = "Purple", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -8), Size = UDim2.fromOffset(360, 64), Text = "REBIRTH!", TextSize = 32, Icon = "icon_rebirth", IconSize = 40, Corner = 14, Lip = 6, ZIndex = 8, Parent = body })
	Kit.shine(confirm)
	-- round 26: coins bought with Robux do not pay a rebirth (the server counts Coins - CoinsBought and answers
	-- BoughtCoins otherwise). While the player holds bought coins the coin row counts the earned ones and this note
	-- beside the button says why.
	local boughtNote = Kit.text({ Name = "BoughtNote", Text = "", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 14, 1, -10), Size = UDim2.new(0.5, -206, 0, 62), TextSize = 17, Font = "Body", Color = Theme.Color.Section, Stroke = 2, X = "left", Wrap = true, ZIndex = 7, Parent = body })
	boughtNote.Visible = false
	local function countedOf(s: State): number
		return math.max(0, s.coins - (s.bought or 0))
	end

	local current: State? = nil
	local armedAt = 0
	local valueRoom = 180 -- units the value text has in a need row (layout sets it)
	local function set(s: State)
		current = s
		fromText.Text = tostring(s.rebirths)
		toText.Text = tostring(s.rebirths + 1)
		multText.Text = `x{s.after}`
		getNote.Text = `Every animal earns {if s.after == s.now * 2 then "twice" else `x{s.after}`} the coins (now x{s.now}).`
		local bought = s.bought or 0
		local counted = countedOf(s)
		local coinsDone = counted >= s.cost
		coinCaption.Text = if bought > 0 then "COINS YOU EARNED" else "COINS"
		boughtNote.Visible = bought > 0
		boughtNote.Text = `Bought coins do not count. You earned {short(counted)} of your {short(s.coins)}.`
		coinLabel.Text = short(s.cost)
		coinBar.set(math.clamp(counted / math.max(s.cost, 1), 0, 1))
		coinStatus.Text = if coinsDone then "DONE!" else short(counted)
		coinStatus.TextColor3 = if coinsDone then GREEN_TEXT else WHITE
		Assets.Apply(coinIcon, if coinsDone then "icon_check" else "icon_lock")
		biomeLabel.Text = string.upper(s.biome)
		local size = 21
		while size > 17 and Kit.textWidth(biomeLabel.Text, size, "Display") > valueRoom do
			size -= 1
		end
		biomeLabel.TextSize = size
		biomeBar.set(if s.biomeOpen then 1 else 0)
		biomeStatus.Text = if s.biomeOpen then "DONE!" else "NOT YET"
		biomeStatus.TextColor3 = if s.biomeOpen then GREEN_TEXT else WHITE
		Assets.Apply(biomeIcon, if s.biomeOpen then "icon_check" else "icon_lock")
		fillTiles(loseBox, s.reset)
		fillTiles(keepBox, s.keep)
		local ready = s.biomeOpen and coinsDone
		local label = confirm.label
		if not ready then
			Kit.setSwatch(confirm, "Grey")
			if label then
				label.Text = if not coinsDone then "NEED COINS" else "NEED BIOME"
			end
		elseif s.armed then
			Kit.setSwatch(confirm, "Red")
			if label then
				label.Text = "TAP AGAIN!"
			end
		else
			Kit.setSwatch(confirm, "Purple")
			if label then
				label.Text = "REBIRTH!"
			end
		end
	end

	-- first tap arms the button for 3 s; the second one confirms (the server decides)
	confirm.button.Activated:Connect(function()
		local s = current
		if not s or not (s.biomeOpen and countedOf(s) >= s.cost) then
			return
		end
		if s.armed then
			s.armed = false
			set(s)
			confirmed:Fire()
			return
		end
		s.armed = true
		armedAt = os.clock()
		local stamp = armedAt
		set(s)
		task.delay(3, function()
			if current == s and s.armed and armedAt == stamp then
				s.armed = false
				set(s)
			end
		end)
	end)

	local function layout(p: Device.Profile)
		-- the long requirement ("OPEN UPSIDE OUTBACK") needs the wider left column; phones get
		-- Device's width (780 or more), never less than this panel's
		Kit.fitPanel(panel, p, gui, WIDTH, Theme.Size.panelHeight)
		local bodyW = math.min(WIDTH, math.floor(p.panelWidth)) - 28
		valueRoom = (bodyW * 0.56 - 18) * 0.56 - 42
		if current then
			set(current)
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
		confirm = confirm.button,
		confirmed = confirmed,
	}
end

return Rebirth
