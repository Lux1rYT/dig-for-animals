--!strict
-- Dig for Animals: Gui/Shop
-- Install: StarterPlayerScripts/Client/Gui/Shop (ModuleScript)
--
-- The shop (drafts: round 1 and round 3, 2026-12-01): the crate panel with three tabs.
--   SHOVELS   one card per shovel: tier, the shovel (our renders), its luck. Shovels only ever
--             add luck, never depth (decision Q18). Round 16 (2026-12-02): the 24 long cartoon
--             shovels of GameConfig.Shovels; each card takes its rarity's colour and says the rarity
--             in words under the name (the colour is never the only signal); Secret gets a rainbow edge.
--   BOULDERS  one card per training boulder (GameConfig.Smash.boulders): our drawn rock, its
--             Dig Power per smash. Dig Power is the only way deeper (Q18).
--   BOOSTS    Robux items (round 12: the brief's list, laid out to the LihFolk monetization rules):
--             PASSES (forever: Auto-Dig, x2 Coins, Bigger Cage, Bigger Plot, VIP; OWNED when owned)
--             and BOOSTS (one time: a 15-minute x2 luck boost, Golden Truffles). Every price comes from
--             the data (Roblox's own price from GetProductInfoAsync at runtime; "BUY" when unknown),
--             never typed in. Luck items change the den roll, so they are paid random items: an ODDS
--             button (a word, not an icon) on the card, the luck before and after (capped), MAX LUCK
--             and no sale at the cap, and a blocked card for restricted players (PolicyService on the
--             server; the card only shows it). Not drawn: coin packs (Q6), lantern refills (sold
--             between digs, not designed yet), the paid server-wide Gold Rush (what gold dens give is
--             open). Prices and items are examples for Max.
-- Gear follows the game's rule (GameConfig, "Gear"): ladders are bought in order and the best
-- tier you own is always the one in use, so there is no equip button. A card's one button
-- shows its state: IN USE (blue), OWNED (grey), the next tier's price (green; grey when you
-- cannot afford it yet), LOCKED (dark) for tiers past the next. The next one to buy turns its
-- sunburst and wears a rocking NEXT! sticker; the shop opens scrolled to it. Round 1 had
-- EQUIP buttons and buyable tiers past the next; corrected in round 3.
-- Purchases stay server-side: this screen only reports which button was pressed.
-- Not wired into the game yet.

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)
local Assets = require(script.Parent.Assets)

local Shop = {}

export type Gear = {
	id: string,
	name: string,
	tier: number,
	price: number,
	stat: string, -- "x1.3 LUCK" | "+6 DIG POWER"
	state: string, -- "inuse" | "owned" | "buy" | "poor" | "locked"
	color: Color3?, -- boulders: the card colour
	rarity: string?, -- shovels (round 16): "Common" to "Secret", the card's colour and its rarity line
}
export type Boost = {
	id: string,
	kind: string?, -- "pass" (forever) | "boost" (one time); default "pass"
	title: string,
	text: string,
	robux: number?, -- Roblox's price at runtime (GetProductInfoAsync); nil: the button says BUY
	icon: string,
	swatch: string,
	tag: string?, -- a fact, never a claim ("15 MIN", not "BEST DEAL")
	state: string?, -- "buy" | "owned" (passes) | "active" | "max" | "restricted" (boosts)
	odds: boolean?, -- changes the den roll: an ODDS button, and the luck lines below
	effect: string?, -- "Your luck: x1.25 -> x2.5" (computed, capped)
	example: string?, -- "Diamond Rhino: 1 in 150 -> 1 in 75" (from the roll tables)
	left: string?, -- active: "12:34"
	note: string?, -- restricted, or the free path ("Snack shop: 10M coins each")
}
export type State = {
	tab: string, -- "SHOVELS" | "BOULDERS" | "BOOSTS"
	coins: number,
	luck: number,
	power: number,
	shovels: { Gear },
	boulders: { Gear },
	boosts: { Boost },
	examples: boolean?, -- the preview: headings say the items and prices are examples
}

export type Shop = {
	root: Frame,
	pop: UIScale,
	set: (State) -> (),
	layout: (Device.Profile) -> (),
	open: () -> (),
	close: () -> (),
	closeButton: TextButton,
	pressed: BindableEvent, -- fires (kind, id): "buy" | "robux" | "odds"
}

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

local function luckText(luck: number): string
	local text = string.format("%.2f", math.floor(luck * 100 + 1e-6) / 100)
	return "x" .. (text:gsub("0+$", ""):gsub("%.$", ""))
end

local ROBUX = utf8.char(0xE002)
local TABS = {
	{ name = "SHOVELS", swatch = "Orange", icon = "shovel_FieldSpade", width = 156 },
	{ name = "BOULDERS", swatch = "Green", icon = "boulder_Granite", width = 168 },
	{ name = "BOOSTS", swatch = "Purple", icon = "icon_chest", width = 142 },
}
-- how many tiers past the next one still show their art (the rest are silhouettes)
local TEASE = 3
-- a gear card: a 212-unit face and a 60-unit button half over its lower edge; shovel cards are 22
-- units taller for their rarity line (round 16)
local CARD_H = 246
local SHOVEL_H = 268
local WHITE = Color3.new(1, 1, 1)

local function clear(container: Instance)
	for _, child in container:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

function Shop.new(gui: ScreenGui): Shop
	local W = 900
	-- round 16: the best shovel (Wild Crown) over the title; its render already leans
	local panel = Kit.panel({ Name = "Shop", Title = "SHOP", Icon = "shovel_WildCrown", IconSize = 120, Width = W, Body = "Dark", Parent = gui })
	if panel.icon then
		panel.icon.Rotation = 0
	end
	local body = panel.body
	local pressed = Instance.new("BindableEvent")

	-- top strip inside the body: tabs on the left, your coins and the tab's stat on the right
	-- tabs and every button in the shop are 60 units tall: 44.8 px on the smallest phone
	-- (panel scale 0.747; the first 46-unit tabs drew 34 px)
	local strip = Kit.frame({ Name = "Strip", Position = UDim2.fromOffset(10, 8), Size = UDim2.new(1, -20, 0, 60), ZIndex = 5, Parent = body })
	local tabRow = Kit.frame({ Name = "Tabs", Size = UDim2.new(0.66, 0, 1, 0), ZIndex = 5, Parent = strip })
	-- 12 units between tabs: 9 px on the smallest phone (8 drew 6 px; found by round 12's panel gap check)
	Kit.list(tabRow, true, 12)
	local tabs: { [string]: Kit.Button } = {}
	for order, def in TABS do
		tabs[def.name] = Kit.button({ Name = def.name, Swatch = def.swatch, Size = UDim2.fromOffset(def.width, 60), Text = def.name, TextSize = 20, Icon = def.icon, IconSize = 32, Corner = 12, Lip = 6, LayoutOrder = order, ZIndex = 6, Parent = tabRow })
	end
	local wallet = Kit.frame({ Name = "Wallet", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(236, 40), BackgroundColor3 = Color3.fromRGB(18, 20, 40), BackgroundTransparency = 0.25, ZIndex = 5, Parent = strip })
	Kit.round(wallet)
	Kit.stroke(wallet, 2.5)
	Kit.padding(wallet, 8, 0, 14, 0)
	local walletRow = Kit.frame({ Size = UDim2.fromScale(1, 1), ZIndex = 5, Parent = wallet })
	local walletList = Kit.list(walletRow, true, 6, "right")
	walletList.VerticalAlignment = Enum.VerticalAlignment.Center
	Kit.image("icon_coin", { Size = UDim2.fromOffset(34, 34), LayoutOrder = 1, ZIndex = 6, Parent = walletRow })
	local coinsText = Kit.text({ Text = "0", Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 24, Font = "Body", Color = Theme.Color.Coin, Stroke = 2, LayoutOrder = 2, ZIndex = 6, Parent = walletRow })
	Kit.frame({ Size = UDim2.fromOffset(6, 10), LayoutOrder = 3, Parent = walletRow })
	local statIcon = Kit.image("icon_clover", { Size = UDim2.fromOffset(32, 32), LayoutOrder = 4, ZIndex = 6, Parent = walletRow })
	local statText = Kit.text({ Text = "x1", Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 24, Font = "Body", Color = Color3.fromRGB(150, 245, 110), Stroke = 2, LayoutOrder = 5, ZIndex = 6, Parent = walletRow })

	local list = Kit.scroll({ Name = "List", Position = UDim2.fromOffset(8, 74), Size = UDim2.new(1, -12, 1, -78), ZIndex = 5, Parent = body })
	Kit.padding(list, 6, 4, 14, 12)
	Kit.list(list, false, 10, "center")

	local state: State? = nil
	local innerWidth = 0
	local phoneLayout = false
	local spinners: { RBXScriptConnection } = {}

	local function stopSpinners()
		for _, c in spinners do
			c:Disconnect()
		end
		table.clear(spinners)
	end

	local function gearCard(parent: Instance, kind: string, g: Gear, cardW: number, order: number, nextBuy: boolean, tease: boolean)
		local band = Theme.ShovelBands[math.clamp(math.ceil(g.tier / 3), 1, #Theme.ShovelBands)]
		local top, bottom = band.top, band.bottom
		local rarity = if kind == "shovel" then g.rarity else nil
		local cardH = if rarity then SHOVEL_H else CARD_H
		if rarity then
			-- round 16: the rarity's colour (Secret is near black in the game: a deep violet card)
			local rc = Theme.Rarity[rarity] or Theme.Rarity.Common
			if rarity == "Secret" then
				top, bottom = Color3.fromRGB(86, 66, 112), Color3.fromRGB(30, 22, 42)
			else
				top, bottom = rc:Lerp(WHITE, 0.22), rc:Lerp(Color3.fromRGB(30, 30, 50), 0.32)
			end
		elseif kind == "boulder" and g.color then
			-- a boulder card takes its rock's colour, kept bright enough for white text
			top = g.color:Lerp(Color3.new(1, 1, 1), 0.35)
			bottom = g.color:Lerp(Color3.fromRGB(30, 30, 50), 0.35)
		end
		local locked = g.state == "locked"
		local holder = Kit.frame({ Name = g.id, Size = UDim2.fromOffset(cardW, cardH), LayoutOrder = order, ZIndex = 6, Parent = parent })
		Kit.shadow(holder, 5, 14, 0.5)
		local face = Kit.frame({ Name = "Face", Size = UDim2.new(1, 0, 1, -34), BackgroundColor3 = Color3.new(1, 1, 1), ClipsDescendants = true, ZIndex = 6, Parent = holder })
		Kit.corner(face, 14)
		local faceStroke = Kit.stroke(face, 3)
		if rarity == "Secret" then
			-- the Index's Secret edge: a rainbow round the card
			faceStroke.Color = WHITE
			faceStroke.Thickness = 4
			Kit.new("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 90, 90)),
					ColorSequenceKeypoint.new(0.33, Color3.fromRGB(255, 220, 80)),
					ColorSequenceKeypoint.new(0.66, Color3.fromRGB(90, 220, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(220, 110, 255)),
				}),
				Rotation = 45,
				Parent = faceStroke,
			})
		end
		Kit.gradient(face, if locked then top:Lerp(Color3.fromRGB(60, 60, 80), 0.6) else top, if locked then bottom:Lerp(Color3.fromRGB(30, 30, 46), 0.6) else bottom)
		local burst = Kit.image("sunburst", { Name = "Burst", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 74), Size = UDim2.fromOffset(300, 300), ImageTransparency = if nextBuy then 0.35 else 0.7, ZIndex = 6, Parent = face })
		if nextBuy then
			table.insert(spinners, Kit.spin(burst, Theme.Motion.sunburstSpeed))
		end
		local studs = Kit.tile("stud", 26, { Name = "Studs", ImageTransparency = 0.88, ZIndex = 6, Parent = face })
		Kit.corner(studs, 14)
		local shine = Kit.frame({ Name = "Shine", Position = UDim2.fromOffset(6, 5), Size = UDim2.new(1, -12, 0, 30), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.78, ZIndex = 6, Parent = face })
		Kit.corner(shine, 10)
		local chip = Kit.frame({ Name = "Tier", Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(38, 38), BackgroundColor3 = Theme.Ink, BackgroundTransparency = 0.15, ZIndex = 8, Parent = face })
		Kit.round(chip)
		Kit.stroke(chip, 2, Color3.new(1, 1, 1), 0.3)
		Kit.text({ Text = tostring(g.tier), TextSize = 21, Font = "Display", Stroke = 0, ZIndex = 9, Parent = chip })
		local artName = (if kind == "boulder" then "boulder_" else "shovel_") .. g.id
		-- round 16: the long shovels' renders already lean (handle up right): no extra tilt
		local art = Kit.image(artName, { Name = "Art", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 68), Size = UDim2.fromOffset(if kind == "boulder" then 128 else 122, if kind == "boulder" then 128 else 122), Rotation = 0, ZIndex = 7, Parent = face })
		local hidden = locked and not tease
		-- round 13, part 2: the art floats while its card is in view (not the locked silhouettes)
		if not locked then
			Kit.float(art, order * 0.53)
		end
		if hidden then
			art.ImageColor3 = Color3.fromRGB(28, 22, 36)
		elseif locked then
			art.ImageTransparency = 0.25
		end
		-- shovel cards: a bigger name over the rarity line (both were about 18 on the first capture)
		local nameMax = if rarity then 22 else 19
		local nameLabel = Kit.text({ Name = "Name", Text = if hidden then "???" else string.upper(g.name), Position = UDim2.fromOffset(6, if rarity then 119 else 124), Size = UDim2.new(1, -12, 0, if rarity then 25 else 22), TextSize = nameMax, Font = "Display", Stroke = 2.5, ZIndex = 8, Parent = face })
		nameLabel.TextScaled = true
		Kit.new("UITextSizeConstraint", { MaxTextSize = nameMax, MinTextSize = 16, Parent = nameLabel })
		if rarity then
			-- the rarity in words (shown on silhouettes too, like the Index): a pale tint of its colour,
			-- an ink edge for contrast on the card
			local rc = if rarity == "Secret" then WHITE else (Theme.Rarity[rarity] or Theme.Rarity.Common):Lerp(WHITE, 0.6)
			Kit.text({ Name = "Rarity", Text = string.upper(rarity), Position = UDim2.fromOffset(6, 145), Size = UDim2.new(1, -12, 0, 20), TextSize = 17, Font = "Body", Color = rc, Stroke = 2.5, ZIndex = 8, Parent = face })
		end
		local pill = Kit.frame({ Name = "Stat", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, if rarity then 170 else 149), Size = UDim2.fromOffset(0, 28), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Theme.Ink, BackgroundTransparency = 0.35, ZIndex = 8, Parent = face })
		Kit.round(pill)
		Kit.padding(pill, 6, 0, 12, 0)
		local pillRow = Kit.frame({ Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 8, Parent = pill })
		Kit.list(pillRow, true, 4)
		Kit.image(if kind == "boulder" then "icon_hammer" else "icon_clover", { Size = UDim2.fromOffset(26, 26), LayoutOrder = 1, ZIndex = 9, Parent = pillRow })
		Kit.text({ Text = if hidden then "?" else g.stat, Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 17, Font = "Body", Color = if kind == "boulder" then Color3.fromRGB(255, 200, 110) else Color3.fromRGB(160, 250, 120), Stroke = 2, LayoutOrder = 2, ZIndex = 9, Parent = pillRow })
		local swatch, text, icon =
			if g.state == "inuse" then "Blue"
			elseif g.state == "owned" then "Grey"
			elseif g.state == "buy" then "Green"
			elseif g.state == "poor" then "Grey"
			else "Dark",
			if g.state == "inuse" then "IN USE"
			elseif g.state == "owned" then "OWNED"
			elseif g.state == "locked" then "LOCKED"
			else short(g.price),
			if g.state == "inuse" or g.state == "owned" then "icon_check"
			elseif g.state == "locked" then "icon_lock"
			else "icon_coin"
		local b = Kit.button({ Name = "Action", Swatch = swatch, Size = UDim2.new(1, -16, 0, 60), Position = UDim2.new(0, 8, 1, -62), Text = text, TextSize = if #text > 6 then 21 else 24, Icon = icon, IconSize = 30, Corner = 10, Lip = 6, ZIndex = 10, Parent = holder })
		if g.state == "poor" and b.label then
			b.label.TextColor3 = Color3.fromRGB(255, 205, 200)
		end
		b.button.Activated:Connect(function()
			if g.state == "buy" then
				pressed:Fire("buy", g.id)
			end
		end)
		if nextBuy then
			local tag = Kit.tag({ Text = "NEXT!", Swatch = "Yellow", Position = UDim2.new(1, -14, 0, 10), Rotation = 10, TextSize = 18, Height = 28, ZIndex = 12, Parent = holder })
			Kit.rock(tag, 7, 1.3)
		end
	end

	-- One Robux item. Passes: art, title, text, the price (or OWNED). Boosts: also the luck before and after,
	-- an example from the roll tables, the time left while active, ODDS for anything that changes the roll,
	-- MAX LUCK at the cap, and a blocked card for restricted players.
	local BOOST_H = 176
	local function boostCard(parent: Instance, b: Boost, cardW: number, order: number)
		local isBoost = b.kind == "boost"
		local st = b.state or "buy"
		local h = if isBoost then BOOST_H else 150
		local swatch = Theme.Swatch[b.swatch] or Theme.Swatch.Purple
		local holder = Kit.frame({ Name = b.id, Size = UDim2.fromOffset(cardW, h), LayoutOrder = order, ZIndex = 6, Parent = parent })
		Kit.shadow(holder, 5, 14, 0.5)
		local face = Kit.frame({ Name = "Face", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), ClipsDescendants = true, ZIndex = 6, Parent = holder })
		Kit.corner(face, 14)
		Kit.stroke(face, 3)
		local blocked = st == "restricted"
		local top = if blocked then swatch.top:Lerp(Color3.fromRGB(60, 60, 80), 0.55) else swatch.top
		local bottom = if blocked then swatch.bottom:Lerp(Color3.fromRGB(30, 30, 46), 0.55) else swatch.bottom
		Kit.gradient(face, top, bottom, 120)
		local burst = Kit.image("sunburst", { Name = "Burst", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(72, h / 2), Size = UDim2.fromOffset(300, 300), ImageTransparency = if blocked then 0.85 else 0.45, ZIndex = 6, Parent = face })
		if not blocked then
			table.insert(spinners, Kit.spin(burst, Theme.Motion.sunburstSpeed * 0.6))
		end
		local studs = Kit.tile("stud", 26, { Name = "Studs", ImageTransparency = 0.88, ZIndex = 6, Parent = face })
		Kit.corner(studs, 14)
		local art = Kit.image(b.icon, { Name = "Art", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(72, h / 2 - 4), Size = UDim2.fromOffset(112, 112), Rotation = -8, ZIndex = 7, Parent = face })
		if blocked then
			art.ImageTransparency = 0.45
		else
			Kit.float(art, order * 0.53) -- round 13, part 2
		end
		-- the right column: the price (or the state), and ODDS under it on boosts
		local colW = 150
		local textX = 140
		-- boosts keep a right column (price over ODDS); a pass's price sits bottom-right, under its text
		local textW = if isBoost then cardW - textX - colW - 22 else cardW - textX - 10
		local title = Kit.text({ Name = "Title", Text = b.title, Position = UDim2.fromOffset(textX, 8), Size = UDim2.fromOffset(textW, 34), TextSize = 30, Font = "Display", Stroke = 3, X = "left", ZIndex = 8, Parent = face })
		title.TextScaled = true
		Kit.new("UITextSizeConstraint", { MaxTextSize = 30, MinTextSize = 18, Parent = title })
		Kit.text({ Name = "Text", Text = b.text, Position = UDim2.fromOffset(textX, 44), Size = UDim2.fromOffset(textW, 44), TextSize = 17, Font = "Body", Stroke = 2, X = "left", Y = "top", Wrap = true, ZIndex = 8, Parent = face })
		if isBoost then
			-- the numbers before buying: luck before -> after, an example from the roll tables; or why not
			local y = 90
			local function line(name: string, text: string, color: Color3, rows: number?)
				local n = rows or 1
				Kit.text({ Name = name, Text = text, Position = UDim2.fromOffset(textX, y), Size = UDim2.fromOffset(textW, 24 * n), TextSize = 18, Font = "Body", Color = color, Stroke = 2, X = "left", Y = "top", Wrap = n > 1, ZIndex = 8, Parent = face })
				y += 24 * n + 2
			end
			if blocked then
				-- two lines: the reason, and the free path where there is one (cut on one line on the iPhone 7)
				line("Note", b.note or "Not available for your account.", Color3.fromRGB(255, 210, 200), 2)
			else
				if b.effect then
					-- white: light green on the green luck card was too faint (iPhone 7 capture)
					line("Effect", b.effect, Color3.new(1, 1, 1))
				end
				if b.example then
					line("Example", b.example, Theme.Color.Coin)
				end
				if b.note then
					line("Note", b.note, Color3.fromRGB(220, 226, 250))
				end
			end
		end
		local buttonY = if isBoost then 10 else h - 68
		local live = st == "buy" or st == "active"
		local swatchName = if live then "Green" else "Grey"
		local text = if st == "owned" then "OWNED"
			elseif st == "max" then "MAX LUCK"
			elseif st == "restricted" then "NOT HERE"
			elseif b.robux then `{ROBUX} {b.robux}`
			else "BUY"
		local icon = if st == "owned" then "icon_check" elseif st == "restricted" then "icon_lock" else nil
		local button = Kit.button({ Name = "Buy", Swatch = swatchName, AnchorPoint = Vector2.new(1, 0), Size = UDim2.fromOffset(colW, 60), Position = UDim2.new(1, -10, 0, buttonY), Text = text, TextSize = if #text > 7 then 21 else 26, Font = if live and b.robux then "Body" else "Display", Icon = icon, IconSize = 28, Corner = 10, Lip = 6, ZIndex = 9, Parent = face })
		button.button.Activated:Connect(function()
			-- only a live price sells; OWNED, MAX LUCK and blocked cards do nothing (the server checks again)
			if live then
				pressed:Fire("robux", b.id)
			end
		end)
		if b.odds then
			local oddsButton = Kit.button({ Name = "Odds", Swatch = "Blue", AnchorPoint = Vector2.new(1, 0), Size = UDim2.fromOffset(colW, 60), Position = UDim2.new(1, -10, 0, buttonY + 72), Text = "ODDS", TextSize = 24, Icon = "icon_magnifier", IconSize = 30, Corner = 10, Lip = 6, ZIndex = 9, Parent = face })
			oddsButton.button.Activated:Connect(function()
				pressed:Fire("odds", b.id)
			end)
		end
		if st == "active" and b.left then
			-- running: the real time left over the art (buying again adds 15 minutes)
			Kit.chip({ Parent = face, Text = `ON  {b.left}`, Color = Theme.Swatch.Green.bottom, Height = 30, TextSize = 19, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0, 72, 1, -8), ZIndex = 10 })
		end
		if b.tag then
			Kit.tag({ Text = b.tag, Swatch = "Yellow", Position = UDim2.new(0, 30, 0, 4), Rotation = -8, TextSize = 17, Height = 26, ZIndex = 12, Parent = holder })
		end
	end

	local function gearGrid(kind: string, items: { Gear }, title: string, hint: string, width: number)
		local owned = 0
		for _, g in items do
			if g.state == "inuse" or g.state == "owned" then
				owned += 1
			end
		end
		Kit.section(list, `{title}  {owned}/{#items}`, 1, width)
		local gap = 12
		-- phones: three bigger cards a row, so two-word names fit at the 12 px minimum
		-- ("QUARRY SPLITTER" lost its second word on a quarter-width card)
		local cols = if phoneLayout then 3 else math.max(2, math.floor((width + gap) / (168 + gap)))
		local cardW = math.floor((width - (cols - 1) * gap) / cols)
		local gridFrame = Kit.frame({ Name = "Cards", Size = UDim2.fromOffset(width, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2, ZIndex = 6, Parent = list })
		Kit.new("UIGridLayout", { CellSize = UDim2.fromOffset(cardW, if kind == "shovel" then SHOVEL_H else CARD_H), CellPadding = UDim2.fromOffset(gap, 14), SortOrder = Enum.SortOrder.LayoutOrder, Parent = gridFrame })
		local nextOrder: number? = nil
		for order, g in items do
			if nextOrder == nil and (g.state == "buy" or g.state == "poor") then
				nextOrder = order
			end
		end
		for order, g in items do
			local tease = nextOrder ~= nil and order > nextOrder and order <= nextOrder + TEASE
			gearCard(gridFrame, kind, g, cardW, order, order == nextOrder, tease)
		end
		Kit.text({ Name = "Hint", Text = hint, Size = UDim2.fromOffset(width, 26), TextSize = 17, Font = "Body", Color = Color3.fromRGB(200, 205, 230), Stroke = 0, LayoutOrder = 3, ZIndex = 6, Parent = list })
		-- open on the row with the next one to buy (CanvasPosition is in screen pixels)
		local nextId = nextOrder and items[nextOrder].id
		task.defer(function()
			local target = nextId and gridFrame:FindFirstChild(nextId)
			if target and target:IsA("GuiObject") then
				-- show the next card whole, just under the list's top edge; in the first row keep
				-- the section heading in view instead
				local scale = panel.fit.Scale
				local y = target.AbsolutePosition.Y - list.AbsolutePosition.Y + list.CanvasPosition.Y
				local goal = y - 8 * scale
				if goal < 70 * scale then
					goal = 0
				end
				list.CanvasPosition = Vector2.new(0, goal)
			end
		end)
	end

	local function render(s: State)
		state = s
		stopSpinners()
		clear(list)
		list.CanvasPosition = Vector2.zero
		coinsText.Text = short(s.coins)
		local boulderTab = s.tab == "BOULDERS"
		statText.Text = if boulderTab then short(s.power) else luckText(s.luck)
		statText.TextColor3 = if boulderTab then Color3.fromRGB(255, 200, 110) else Color3.fromRGB(150, 245, 110)
		Assets.Apply(statIcon, if boulderTab then "icon_hammer" else "icon_clover")
		for _, def in TABS do
			local b = tabs[def.name]
			local active = def.name == s.tab
			b.visual.Size = if active then UDim2.fromScale(1, 1) else UDim2.fromScale(0.94, 0.9)
			Kit.setSwatch(b, if active then def.swatch else "Dark")
		end
		local width = innerWidth
		if s.tab == "SHOVELS" then
			gearGrid("shovel", s.shovels, "SHOVELS", "Shovels never dig deeper. Each one adds luck for rarer animals.", width)
		elseif s.tab == "BOULDERS" then
			gearGrid("boulder", s.boulders, "BOULDERS", "Smash your boulder to train Dig Power. More Dig Power opens deeper biomes.", width)
		else
			-- one-time boosts one to a row (they carry the luck lines and ODDS); passes two to a row
			local suffix = if s.examples then " (EXAMPLES)" else ""
			local passes, boosts = {}, {}
			for _, b in s.boosts do
				table.insert(if b.kind == "boost" then boosts else passes, b)
			end
			local gap = 12
			local function section(name: string, items: { Boost }, cols: number, h: number, order: number)
				if #items == 0 then
					return
				end
				Kit.section(list, name .. suffix, order, width)
				local cardW = math.floor((width - (cols - 1) * gap) / cols)
				local gridFrame = Kit.frame({ Name = name, Size = UDim2.fromOffset(width, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = order + 1, ZIndex = 6, Parent = list })
				Kit.new("UIGridLayout", { CellSize = UDim2.fromOffset(cardW, h), CellPadding = UDim2.fromOffset(gap, 14), SortOrder = Enum.SortOrder.LayoutOrder, Parent = gridFrame })
				for i, b in items do
					boostCard(gridFrame, b, cardW, i)
				end
			end
			section("BOOSTS", boosts, 1, BOOST_H, 1)
			section("PASSES", passes, if width >= 640 then 2 else 1, 150, 3)
			Kit.text({ Name = "Hint", Text = "Passes are yours forever. Boosts change your odds while they run: tap ODDS to see them.", Size = UDim2.fromOffset(width, 44), TextSize = 17, Font = "Body", Color = Color3.fromRGB(200, 205, 230), Stroke = 0, Wrap = true, LayoutOrder = 5, ZIndex = 6, Parent = list })
		end
	end

	local function layout(p: Device.Profile)
		Kit.fitPanel(panel, p, gui, W, p.panelHeight)
		phoneLayout = p.kind == "phone"
		local width = panel.root.Size.X.Offset
		-- body width minus the list's padding and scrollbar
		innerWidth = width - 28 - 12 - 6 - 14 - 8
		if state then
			render(state)
		end
	end

	for name, b in tabs do
		b.button.Activated:Connect(function()
			local s = state
			if s and s.tab ~= name then
				s.tab = name
				render(s)
			end
		end)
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
			Kit.close(panel.root, panel.pop, stopSpinners)
		end,
		closeButton = panel.close.button,
		pressed = pressed,
	}
end

return Shop
