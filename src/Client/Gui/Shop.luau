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
-- Round 20 (2026-12-02, Max's reference shot of another game's shop: "make the gui layout match the game"): the tabs
-- moved out of the body into a column down the panel's right side, drawn as the HUD's menu plates (icon, grass top,
-- the word under it; the open one bright, the others dimmed); a GIFT button sits in the header left of the close
-- button (pressed("gift"): the gift flow is a later panel); the gear tabs open on a wide NEXT SHOVEL / NEXT BOULDER
-- card (the art on a sunburst, the name and rarity, the stat now -> next, a big price button) above the round 16
-- cards; the wallet keeps a slim strip at the body's top. Items and rules are unchanged.
-- Then two shops (Max: "make the name 'shovel shop' ... i dont want players to confuse the shovel shop with the robux
-- shop"): Shop.new(gui, "gear") is the SHOVEL SHOP (SHOVELS and BOULDERS, coins; the HUD's SHOVELS button) and
-- Shop.new(gui, "robux") the SHOP (BOOSTS and PASSES, Robux, with GIFT: only Robux items can be gifted; the HUD's
-- SHOP button). Same module, same cards, same rules.
-- Round 28 (2026-12-05, Max: "Codes in the shop"): the SHOP gets a fourth tab, CODES (the key; the gift stands in until
-- the key is in the atlas). It shows the CODES panel's body (Codes.body, the one builder both screens use), built once
-- and shown in place of the list: the box and REDEEM at the top (the phone keyboard covers the lower 40 to 45 percent
-- of the screen while typing), the status line, YOUR CODES (a line saying where they will show while there are none)
-- and the footer. The wallet strip and GIFT hide on CODES (codes cannot be gifted) and come back on the other tabs.
-- REDEEM fires pressed("redeem", code). Four plates at 96 units with 26 between them do not fit down a 430-unit panel
-- (469 units from the column's top), so there the column starts higher and shrinks evenly to fit (layout); the SHOVEL
-- SHOP's two plates and every list keep their sizes.
-- Round 28 review: set() puts codes.typed in the box once per call (render runs again with the same state on tab taps,
-- layout passes and every later set(), and must not put an old typed back over what the player is typing), and the
-- tab is as tall as the CODES panel's body (Codes.BodyHeight), so it looks like that panel on tall screens too.
-- Not wired into the game yet.

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)
local Assets = require(script.Parent.Assets)
local Codes = require(script.Parent.Codes) -- round 28: the CODES tab's body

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
	kind: string?, -- "pass" (forever) | "boost" (one time); default "pass". Round 24: "pack" (coins, the COINS tab) and
	-- "limited" (an animal with a fixed stock, a LIMITED section over the boosts)
	title: string,
	text: string,
	robux: number?, -- Roblox's price at runtime (GetProductInfoAsync); nil: the button says BUY
	icon: string,
	swatch: string,
	tag: string?, -- a fact, never a claim ("15 MIN", not "BEST DEAL")
	state: string?, -- "buy" | "owned" (passes) | "active" | "max" | "restricted" (boosts); round 23: "full" (a time
	-- bank is full: grey FULL) and "soon" (no Roblox price yet: grey NOT ON SALE)
	odds: boolean?, -- changes the den roll: an ODDS button, and the luck lines below
	effect: string?, -- "Your luck: x1.25 -> x2.5" (computed, capped)
	example: string?, -- "Diamond Rhino: 1 in 150 -> 1 in 75" (from the roll tables)
	left: string?, -- active: "12:34"
	note: string?, -- restricted, or the free path ("Snack shop: 10M coins each")
	packs: { { count: number, label: string, robux: number? } }?, -- round 24 (boosts): sold in packs ("1 CAKE", "3 CAKES",
	-- "10 CAKES": a count never has an "x"); the buttons replace the one price and fire pressed("robux", id, count)
	amount: number?, -- round 24 (packs): the coins in the pack; its "+25% MORE" ribbon is worked out from amounts and prices
	rarity: string?, -- round 24 (limited): the animal's rarity
	stock: { left: number, total: number }?, -- round 24 (limited): the server's count for the whole game
	ladder: { steps: { number }, owned: number }?, -- round 24: steps bought in order and kept (training: 2, 4 .. 64);
	-- owned = the multiplier you have (1 = none). The card sells the next step; state "max" at the last one
}
export type State = {
	tab: string, -- the SHOVEL SHOP: "SHOVELS" | "BOULDERS"; the SHOP: "BOOSTS" | "PASSES" (round 20); "COINS" (round 24) and
	-- "CODES" (round 28)
	coins: number,
	luck: number,
	power: number,
	shovels: { Gear },
	boulders: { Gear },
	boosts: { Boost },
	examples: boolean?, -- the preview: headings say the items and prices are examples
	luckyFrom: string?, -- the rarest-luck rule's first tier (GameConfig.Roll.luckyFrom; Max, 2026-12-08: luck boosts only
	-- Epic and rarer): the SHOVELS note names it. nil: "Epic"
	focus: string?, -- round 22c: an item's id to open on (the snack bar's BUY opens the rainbow snack's card)
	boostsNote: string?, -- round 23: a gold line under the boosts (the free path: "Free Lucky Boost: 15 minutes every 200
	-- throws. Next in 37."); it stays when a restricted account sees no paid cards
	codes: Codes.State?, -- round 28 (the CODES tab): the same shape as Codes.State. typed: put in the box once per set()
	-- that carries it (when the CODES tab next shows, if another tab is open; tab taps and layout passes never put it
	-- back), so send it once, with the redeem result, and nil after: nil leaves the box as it is (the player may be
	-- typing), "" clears it; status and ok: the status line (green with the tick when ok, red when not); used: the codes
	-- already redeemed (the chips). nil: no status and no codes; the box keeps what is typed (send typed = "" to clear it)
}

export type Shop = {
	root: Frame,
	pop: UIScale,
	set: (State) -> (),
	layout: (Device.Profile) -> (),
	open: () -> (),
	close: () -> (),
	closeButton: TextButton,
	-- 2026-12-18: fires (name) when a tab that leads out of this shop is tapped: "UPGRADES" (opts.upgradesTab). The
	-- game closes this shop and opens that screen; nothing else changes here
	jump: BindableEvent,
	pressed: BindableEvent, -- fires (kind, id): "buy" | "robux" | "odds" | "gift" (round 20; id nil); round 24: a pack
	-- button fires ("robux", id, count); round 28: REDEEM on the CODES tab fires ("redeem", code), the code trimmed and in
	-- upper case, never empty (the server checks it and sends the result back as State.codes)
	codeBox: TextBox?, -- round 28: the CODES tab's box (the SHOP only; nil in the SHOVEL SHOP), for the game to focus it
	-- (codeBox:CaptureFocus()) or clear it (codeBox.Text = "", or set with codes.typed = "" once)
	-- launch (2026-12-10, the game-code chat's S3b): only the wallet strip's words (coins, and luck or Dig Power by the
	-- open tab) when only the wallet changes; nil keeps a value. The cards' BUY / can't-afford state follows at the next
	-- set()
	setWallet: (coins: number, luck: number?, power: number?) -> (),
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
	return Kit.luckText(luck) -- round 22c: one rule (whole numbers with commas from x100)
end

local ROBUX = utf8.char(0xE002)
-- round 20: the tabs down the panel's right side, as the HUD's menu plates (plate colours like the HUD's)
-- round 28: fallback, the picture shown while icon is not in the atlas yet (Assets.Has)
type TabDef = { name: string, icon: string, plate: Color3, fallback: string? }
local GEAR_TABS: { TabDef } = {
	{ name = "SHOVELS", icon = "icon_shovel", plate = Color3.fromRGB(120, 220, 90) },
	{ name = "BOULDERS", icon = "boulder_Granite", plate = Color3.fromRGB(176, 150, 128) },
}
local ROBUX_TABS: { TabDef } = {
	{ name = "BOOSTS", icon = "icon_clover", plate = Color3.fromRGB(120, 220, 90) },
	{ name = "COINS", icon = "icon_coin", plate = Color3.fromRGB(255, 190, 70) }, -- round 24
	{ name = "PASSES", icon = "icon_pass", plate = Color3.fromRGB(190, 120, 255) },
	-- round 28: Codes in the SHOP (Max: "Codes in the shop"); the key is drawn this round, the gift stands in till then
	{ name = "CODES", icon = "icon_key", fallback = "icon_gift", plate = Color3.fromRGB(90, 190, 255) },
}
local TAB_SIZE = 96 -- the plates: 72 px on the smallest phone
local TAB_W = TAB_SIZE + 22 -- the column beside the panel, with its gap
-- round 28: the column's shape. As before: plates 96 units, 26 between them, from 84 units down the panel; the open
-- tab's label hangs 7 units under its plate (4, and the plate drawn at 1.06). When the plates do not fit the panel's
-- height (the SHOP's four on a 430-unit panel need 84 + 469 units) the column starts 14 units from the panel's top (52
-- when the close button overhangs the corner, to stay 11 units clear of it) and the whole column (plates, labels,
-- gaps) scales round its top middle to end 8 units above the panel's foot. On a 430-unit panel that is 0.87: plates
-- 83.5 units (62 px on the Galaxy A16, 69 px on the iPhone 7), labels 19 units (14.3 px), gaps 22.6 units (16.9 px).
-- Never under 0.78 (labels 17 units). The column keeps its middle line (TAB_X) and the panel keeps its width (TAB_W),
-- so the lists of the other tabs are as before.
local TAB_GAP = 26
local TAB_TOP = 84
local TAB_X = 22 + TAB_SIZE / 2
local TAB_HANG = 7
local TAB_TOP_MIN = 14
local TAB_TOP_OPEN = 52
local TAB_FOOT = 8
local TAB_SCALE_MIN = 0.78
local FEATURE_H = 156 -- round 20: the wide NEXT card
-- how many tiers past the next one still show their art (the rest are silhouettes)
local TEASE = 3
-- a gear card: a 212-unit face and a 60-unit button half over its lower edge; shovel cards are 22
-- units taller for their rarity line (round 16)
local CARD_H = 246
local SHOVEL_H = 268
local WHITE = Color3.new(1, 1, 1)
local NO_CODES: Codes.State = { used = {} } -- round 28: the CODES tab before the server has sent any

local function clear(container: Instance)
	for _, child in container:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

-- kind (round 20): "gear" (default) the SHOVEL SHOP, "robux" the SHOP
-- opts.hide (launch, 2026-12-10): tab names left out of this shop, e.g. { "CODES" } while the codes are not live, or
-- { "PASSES" } until the passes exist; a set() that asks for a hidden tab opens the first shown one
-- opts.upgradesTab (2026-12-18, Max: the shovels and the gear at the Upgrades stand): the SHOVEL SHOP's column gets
-- a third plate, UPGRADES. It is a way out, not a page: a tap fires jump ("UPGRADES") and the game opens the Upgrade
-- workshop (Gui/Upgrades, whose SHOVELS button leads back here). Off unless the game asks for it
function Shop.new(gui: ScreenGui, kind: string?, opts: { hide: { string }?, upgradesTab: boolean? }?): Shop
	local robux = kind == "robux"
	local TABS: { TabDef } = {}
	local hidden: { [string]: boolean } = {}
	for _, name in (opts and opts.hide) or {} do
		hidden[name] = true
	end
	for _, def in (if robux then ROBUX_TABS else GEAR_TABS) do
		if not hidden[def.name] then
			table.insert(TABS, def)
		end
	end
	local jumpTabs: { [string]: boolean } = {}
	if not robux and opts and opts.upgradesTab then
		table.insert(TABS, { name = "UPGRADES", icon = "icon_upgrade", plate = Color3.fromRGB(110, 190, 245) })
		jumpTabs["UPGRADES"] = true
	end
	local jump = Instance.new("BindableEvent")
	local W = 900
	-- round 16: the best shovel (Wild Crown) over the SHOVEL SHOP's title; its render already leans. The SHOP has the
	-- chest (the HUD's SHOP button)
	local panel = Kit.panel({ Name = if robux then "RobuxShop" else "Shop", Title = if robux then "SHOP" else "SHOVEL SHOP", Icon = if robux then "icon_chest" else "shovel_WildCrown", IconSize = if robux then 104 else 120, Width = W, Body = "Dark", Parent = gui })
	if panel.icon then
		panel.icon.Rotation = 0
	end
	local body = panel.body
	local pressed = Instance.new("BindableEvent")

	-- top strip inside the body: your coins and the tab's stat (round 20: the tabs moved to the column beside the panel)
	-- every button in the shop is 60 units tall or more: 44.8 px on the smallest phone (panel scale 0.747)
	local strip = Kit.frame({ Name = "Strip", Position = UDim2.fromOffset(10, 8), Size = UDim2.new(1, -20, 0, 44), ZIndex = 5, Parent = body })
	-- Kit.panel's open/close frame ("Pop"); the root itself if it is ever missing (then the column does not pop)
	local popFrame: Instance = panel.root:FindFirstChild("Pop") or panel.root
	-- round 20: the tab column beside the panel's right edge, in the pop frame so it opens and closes with the panel
	-- round 28: hung by its top middle (the same place: 22 units right of the panel, 96 wide) with a UIScale, which scales
	-- round that point: layout() moves it up and shrinks it when the plates do not fit the panel's height
	local tabCol = Kit.frame({ Name = "Tabs", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(1, TAB_X, 0, TAB_TOP), Size = UDim2.fromOffset(TAB_SIZE, 0), AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 5, Parent = popFrame })
	local tabFit: UIScale = Kit.new("UIScale", { Name = "Fit", Parent = tabCol })
	-- 26 units between the plates: their labels hang just under them
	Kit.list(tabCol, false, TAB_GAP, "center")
	local tabs: { [string]: Kit.IconButton } = {}
	for order, def in TABS do
		-- round 28: a picture not in the atlas yet shows its stand-in (CODES: the gift until the key is drawn)
		local fallback = def.fallback
		local icon = if fallback and not Assets.Has(def.icon) then fallback else def.icon
		tabs[def.name] = Kit.iconButton({ Name = def.name, Icon = icon, Label = def.name, Size = TAB_SIZE, LayoutOrder = order, Plate = def.plate, Parent = tabCol })
	end
	-- round 20: GIFT in the header, left of the close button (placed in layout, after the header is)
	local giftButton = Kit.button({ Name = "Gift", Swatch = "Blue", AnchorPoint = Vector2.new(1, 0.5), Size = UDim2.fromOffset(136, 62), Text = "GIFT", TextSize = 24, Icon = "icon_gift", IconSize = 42, Corner = 12, Lip = 6, ZIndex = 19, Parent = popFrame })
	giftButton.button.Visible = robux -- only Robux items can be gifted: the SHOVEL SHOP has no GIFT
	giftButton.button.Activated:Connect(function()
		pressed:Fire("gift", nil)
	end)
	local wallet = Kit.frame({ Name = "Wallet", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(236, 40), BackgroundColor3 = Color3.fromRGB(18, 20, 40), BackgroundTransparency = 0.25, ZIndex = 5, Parent = strip })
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

	-- round 20: under the wallet strip (round 16 kept 11 units under the tabs here: no buttons sit above it now)
	local list = Kit.scroll({ Name = "List", Position = UDim2.fromOffset(8, 58), Size = UDim2.new(1, -12, 1, -62), ZIndex = 5, Parent = body })
	Kit.padding(list, 6, 4, 14, 12)
	Kit.list(list, false, 10, "center")

	-- round 28: the CODES tab's body (the SHOP only): the CODES panel's (Codes.body), built once and shown in place of the
	-- list and the wallet strip, so a set() while the player types keeps the box and what is in it. As wide as the CODES
	-- panel's body (592 units; the SHOP's body is 634 or more), centred, at the body's top
	-- round 28 (review): and as tall as the CODES panel's body (Codes.BodyHeight, 320 units; the SHOP's body is 350 or
	-- more), not the full height of the body: a body-tall tab left the footer up to 237 units under the chips on an iPad
	local codesHolder: Frame? = nil
	local codesView: Codes.Body? = nil
	if robux then
		local holder = Kit.frame({ Name = "Codes", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromOffset(Codes.BodyWidth, Codes.BodyHeight), Visible = false, ZIndex = 5, Parent = body })
		local view = Codes.body(holder, Codes.BodyWidth, { empty = "Codes you redeem show here." })
		view.redeem.Event:Connect(function(code: string)
			pressed:Fire("redeem", code)
		end)
		codesHolder, codesView = holder, view
	end

	local state: State? = nil
	-- round 28: the codes.typed the game last sent, waiting for the CODES tab to show it (see set below); nil: none
	local typedPending: string? = nil
	local innerWidth = 0
	local phoneLayout = false
	-- 2026-12-18 (Max's phone test: the shop was slow to open): what the list was last drawn for. layout() draws it
	-- again only when one of these changed (an open calls set(), then layout(): the list was built twice)
	local builtWidth, builtPhone, builtScale = -1, false, -1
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

	-- Round 20: the wide NEXT card at the top of a gear tab (the reference shop's featured card): the next one to buy,
	-- big, in its card colour, with the stat you have now and the one it brings, and a big price button (green, or
	-- grey with how many coins are missing). Returns false when every tier is owned (then there is no card).
	local function featureCard(kind: string, items: { Gear }, width: number, coins: number): boolean
		local g: Gear? = nil
		local now: Gear? = nil
		for _, item in items do
			if item.state == "inuse" then
				now = item
			end
			if g == nil and (item.state == "buy" or item.state == "poor") then
				g = item
			end
		end
		if g == nil then
			return false
		end
		local nextGear = g :: Gear
		Kit.section(list, if kind == "boulder" then "NEXT BOULDER" else "NEXT SHOVEL", -2, width)
		local rarity = if kind == "shovel" then nextGear.rarity else nil
		local band = Theme.ShovelBands[math.clamp(math.ceil(nextGear.tier / 3), 1, #Theme.ShovelBands)]
		local top, bottom = band.top, band.bottom
		if rarity then
			local rc = Theme.Rarity[rarity] or Theme.Rarity.Common
			if rarity == "Secret" then
				top, bottom = Color3.fromRGB(86, 66, 112), Color3.fromRGB(30, 22, 42)
			else
				top, bottom = rc:Lerp(WHITE, 0.22), rc:Lerp(Color3.fromRGB(30, 30, 50), 0.32)
			end
		elseif kind == "boulder" and nextGear.color then
			top = nextGear.color:Lerp(WHITE, 0.35)
			bottom = nextGear.color:Lerp(Color3.fromRGB(30, 30, 50), 0.35)
		end
		local h = FEATURE_H
		local holder = Kit.frame({ Name = "Next", Size = UDim2.fromOffset(width, h), LayoutOrder = -1, ZIndex = 6, Parent = list })
		Kit.shadow(holder, 5, 16, 0.5)
		local face = Kit.frame({ Name = "Face", Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, ClipsDescendants = true, ZIndex = 6, Parent = holder })
		Kit.corner(face, 16)
		Kit.stroke(face, 3)
		Kit.gradient(face, top, bottom, 100)
		local burst = Kit.image("sunburst", { Name = "Burst", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(96, h / 2), Size = UDim2.fromOffset(360, 360), ImageTransparency = 0.35, ZIndex = 6, Parent = face })
		table.insert(spinners, Kit.spin(burst, Theme.Motion.sunburstSpeed))
		local studs = Kit.tile("stud", 26, { Name = "Studs", ImageTransparency = 0.88, ZIndex = 6, Parent = face })
		Kit.corner(studs, 16)
		local shine = Kit.frame({ Name = "Shine", Position = UDim2.fromOffset(8, 5), Size = UDim2.new(1, -16, 0, 26), BackgroundColor3 = WHITE, BackgroundTransparency = 0.8, ZIndex = 6, Parent = face })
		Kit.corner(shine, 10)
		local art = Kit.image((if kind == "boulder" then "boulder_" else "shovel_") .. nextGear.id, { Name = "Art", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(96, h / 2), Size = UDim2.fromOffset(140, 140), ZIndex = 7, Parent = face })
		Kit.float(art, 0.3)
		-- the text between the art and the price
		-- the price is 224 units wide, narrower on narrow cards (the iPhone 7's card left 160 units for the text)
		local priceW = math.clamp(math.floor(width * 0.3), 180, 224)
		local textX = 190
		local textW = width - textX - priceW - 30
		local name = Kit.text({ Name = "Name", Text = string.upper(nextGear.name), Position = UDim2.fromOffset(textX, 12), Size = UDim2.fromOffset(textW, 40), TextSize = 34, Font = "Display", Stroke = 3, X = "left", ZIndex = 8, Parent = face })
		name.TextScaled = true
		Kit.new("UITextSizeConstraint", { MaxTextSize = 34, MinTextSize = 20, Parent = name })
		local rc = if rarity == "Secret" then WHITE elseif rarity then (Theme.Rarity[rarity] or Theme.Rarity.Common):Lerp(WHITE, 0.6) else Color3.fromRGB(235, 228, 216)
		Kit.text({ Name = "Rarity", Text = if rarity then `TIER {nextGear.tier} · {string.upper(rarity)}` else `TIER {nextGear.tier}`, Position = UDim2.fromOffset(textX, 54), Size = UDim2.fromOffset(textW, 24), TextSize = 19, Font = "Body", Color = rc, Stroke = 2.5, X = "left", ZIndex = 8, Parent = face })
		-- now -> next in one pill: the stat's icon (the clover is luck, the hammer Dig Power, as on the HUD and the grid's
		-- pills), the value you have (dim), an arrow, the value this brings (bright). Two pills with the words ran into
		-- the price on phones
		local statColor = if kind == "boulder" then Color3.fromRGB(255, 200, 110) else Color3.fromRGB(160, 250, 120)
		local nextValue = string.match(nextGear.stat, "^(%S+)") or nextGear.stat
		local change = nextValue
		if now then
			local nowValue = string.match(now.stat, "^(%S+)") or now.stat
			change = `<font color="#D6CEC4">{nowValue}</font>  <font color="#FFD648">→</font>  {nextValue}`
		end
		local pill = Kit.frame({ Name = "Change", Position = UDim2.fromOffset(textX, 90), Size = UDim2.fromOffset(0, 38), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Theme.Ink, BackgroundTransparency = 0.35, ZIndex = 8, Parent = face })
		Kit.round(pill)
		Kit.padding(pill, 10, 0, 14, 0)
		Kit.list(pill, true, 6)
		Kit.image(if kind == "boulder" then "icon_hammer" else "icon_clover", { Size = UDim2.fromOffset(30, 30), LayoutOrder = 1, ZIndex = 9, Parent = pill })
		Kit.text({ Text = change, Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 21, Font = "Body", Color = statColor, Stroke = 2, Rich = true, LayoutOrder = 2, ZIndex = 9, Parent = pill })
		-- the price: 224 x 84 units (167 x 63 px on the smallest phone), centred on the card's right
		local canBuy = nextGear.state == "buy"
		local b = Kit.button({ Name = "Buy", Swatch = if canBuy then "Green" else "Grey", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, if canBuy then 0 else -10), Size = UDim2.fromOffset(priceW, 84), Text = short(nextGear.price), TextSize = 34, Icon = "icon_coin", IconSize = 44, Corner = 14, Lip = 8, ZIndex = 10, Parent = face })
		if not canBuy then
			if b.label then
				b.label.TextColor3 = Color3.fromRGB(255, 205, 200)
			end
			Kit.text({ Name = "Need", Text = `NEED {short(nextGear.price - coins)} MORE`, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(1, -14 - priceW / 2, 0.5, 36), Size = UDim2.fromOffset(priceW, 24), TextSize = 18, Font = "Body", Color = Color3.fromRGB(255, 214, 205), Stroke = 2.5, ZIndex = 10, Parent = face })
		end
		b.button.Activated:Connect(function()
			if canBuy then
				pressed:Fire("buy", nextGear.id)
			end
		end)
		local tag = Kit.tag({ Text = "NEXT!", Swatch = "Yellow", Position = UDim2.new(0, 22, 0, 0), Rotation = -10, TextSize = 18, Height = 28, ZIndex = 12, Parent = holder })
		Kit.rock(tag, 7, 1.3)
		return true
	end

	-- One Robux item. Passes: art, title, text, the price (or OWNED). Boosts: also the luck before and after,
	-- an example from the roll tables, the time left while active, ODDS for anything that changes the roll,
	-- MAX LUCK at the cap, and a blocked card for restricted players.
	local BOOST_H = 176
	local function boostCard(parent: Instance, b: Boost, cardW: number, order: number)
		local isBoost = b.kind == "boost"
		local st = b.state or "buy"
		local packs = if isBoost and st ~= "restricted" then b.packs else nil
		local artH = if isBoost then BOOST_H else 150 -- the art keeps its place when the pack row makes the card taller
		local h = artH + (if packs then 72 else 0)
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
		local burst = Kit.image("sunburst", { Name = "Burst", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(72, artH / 2), Size = UDim2.fromOffset(300, 300), ImageTransparency = if blocked then 0.85 else 0.45, ZIndex = 6, Parent = face })
		if not blocked then
			table.insert(spinners, Kit.spin(burst, Theme.Motion.sunburstSpeed * 0.6))
		end
		local studs = Kit.tile("stud", 26, { Name = "Studs", ImageTransparency = 0.88, ZIndex = 6, Parent = face })
		Kit.corner(studs, 14)
		local art = Kit.image(b.icon, { Name = "Art", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(72, artH / 2 - 4), Size = UDim2.fromOffset(112, 112), Rotation = -8, ZIndex = 7, Parent = face })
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
				-- round 20: a line that does not fit takes two rows (the panel is narrower beside the tab column)
				local n = rows or (if Kit.textWidth(text, 18, "Body") > textW - 4 then 2 else 1)
				Kit.text({ Name = name, Text = text, Position = UDim2.fromOffset(textX, y), Size = UDim2.fromOffset(textW, 24 * n), TextSize = 18, Font = "Body", Color = color, Stroke = 2, X = "left", Y = "top", Wrap = n > 1, ZIndex = 8, Parent = face })
				y += 24 * n + 2
			end
			local ladder = b.ladder
			if ladder and not blocked then
				-- round 24: the ladder's steps in a row: yours in gold, the one on sale white, the later ones dark
				local steps = ladder.steps
				local gap = 4
				local pipW = math.min(52, math.floor((textW - (#steps - 1) * gap) / #steps))
				for i, m in steps do
					local have = m <= ladder.owned
					local onSale = not have and (i == 1 or steps[i - 1] <= ladder.owned)
					local pip = Kit.frame({ Name = "Step" .. m, Position = UDim2.fromOffset(textX + (i - 1) * (pipW + gap), y), Size = UDim2.fromOffset(pipW, 28), BackgroundColor3 = if have then Theme.Color.Coin elseif onSale then Color3.new(1, 1, 1) else Color3.fromRGB(70, 50, 40), ZIndex = 8, Parent = face })
					Kit.corner(pip, 8)
					Kit.stroke(pip, 2.5)
					Kit.text({ Name = "Step", Text = `x{m}`, TextSize = 17, Font = "Body", Color = if have or onSale then Theme.Ink else Color3.fromRGB(200, 180, 160), Stroke = 0, ZIndex = 9, Parent = pip })
				end
				y += 34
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
			elseif st == "max" then (if b.ladder then "MAX" else "MAX LUCK")
			elseif st == "restricted" then "NOT HERE"
			elseif st == "full" then "FULL"
			elseif st == "soon" then "NOT ON SALE"
			elseif b.robux then `{ROBUX} {b.robux}`
			else "BUY"
		local icon = if st == "owned" then "icon_check" elseif st == "restricted" then "icon_lock" else nil
		-- round 23: the words fit the button ("NOT ON SALE"), never under 18 units
		local buttonFont = if live and b.robux then "Body" else "Display"
		local buttonSize = if #text > 7 then 21 else 26
		while buttonSize > 18 and Kit.textWidth(text, buttonSize, buttonFont) + (if icon then 34 else 0) > colW - 22 do
			buttonSize -= 1
		end
		local button = Kit.button({ Name = "Buy", Swatch = swatchName, AnchorPoint = Vector2.new(1, 0), Size = UDim2.fromOffset(colW, 60), Position = UDim2.new(1, -10, 0, buttonY), Text = text, TextSize = buttonSize, Font = buttonFont, Icon = icon, IconSize = 28, Corner = 10, Lip = 6, ZIndex = 9, Parent = face })
		button.button.Activated:Connect(function()
			-- only a live price sells; OWNED, MAX LUCK and blocked cards do nothing (the server checks again)
			if live then
				pressed:Fire("robux", b.id)
			end
		end)
		if packs then
			-- round 24: packs in a row along the card's foot, each with its count over Roblox's price; ODDS takes the
			-- one price's place
			button.button:Destroy()
			local gapP = 12 -- 9 px on the smallest phone (10 units drew 7.5 px)
			local bw = math.floor((cardW - 20 - (#packs - 1) * gapP) / #packs)
			for i, pk in packs do
				local sells = live and pk.robux ~= nil
				local pb = Kit.button({ Name = "Pack" .. pk.count, Swatch = if sells then "Green" else "Grey", Position = UDim2.fromOffset(10 + (i - 1) * (bw + gapP), h - 72), Size = UDim2.fromOffset(bw, 62), Corner = 10, Lip = 6, ZIndex = 9, Parent = face })
				pb.content:ClearAllChildren()
				Kit.text({ Name = "Count", Text = pk.label, Position = UDim2.fromOffset(0, 3), Size = UDim2.new(1, 0, 0, 26), TextSize = 20, Font = "Display", Stroke = 2.5, ZIndex = 11, Parent = pb.content })
				Kit.text({ Name = "Price", Text = if pk.robux then `{ROBUX} {pk.robux}` else "SOON", Position = UDim2.fromOffset(0, 28), Size = UDim2.new(1, 0, 0, 24), TextSize = 20, Font = "Body", Stroke = 2.5, ZIndex = 11, Parent = pb.content })
				pb.button.Activated:Connect(function()
					if sells then
						pressed:Fire("robux", b.id, pk.count)
					end
				end)
			end
		end
		if b.odds then
			local oddsButton = Kit.button({ Name = "Odds", Swatch = "Blue", AnchorPoint = Vector2.new(1, 0), Size = UDim2.fromOffset(colW, 60), Position = UDim2.new(1, -10, 0, buttonY + (if packs then 0 else 72)), Text = "ODDS", TextSize = 24, Icon = "icon_magnifier", IconSize = 30, Corner = 10, Lip = 6, ZIndex = 9, Parent = face })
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

	-- round 24: a coin pack (Max's reference shots: four packs in a row, a ribbon, the amount, the price). The ribbon is
	-- a fact worked out here, never typed: how many more coins a Robux buys than in the pack that gives the fewest
	local PACK_H = 214
	local packRate = 0 -- coins a Robux in the pack that gives the fewest (render sets it)
	local PILES = { -- the coin pile by pack: x, y, size, turn (back to front)
		{ { 0, 0, 64, -6 } },
		{ { -20, -6, 46, -14 }, { 20, -2, 50, 10 }, { -2, 12, 56, -4 } },
		{ { -30, -10, 44, -16 }, { 26, -14, 46, 12 }, { 0, -18, 48, 4 }, { -18, 10, 52, -8 }, { 20, 12, 54, 8 } },
		{ { -40, -4, 40, -18 }, { 40, -6, 42, 16 }, { -14, -24, 44, 6 }, { 16, -26, 44, -10 }, { -26, 4, 48, -6 }, { 28, 6, 48, 10 }, { 0, -6, 50, 2 }, { -34, 22, 46, -14 }, { 24, 22, 50, 12 }, { -6, 18, 58, -8 } },
	}
	local RIBBONS = { "Blue", "Blue", "Orange", "Purple" }
	local function packCard(parent: Instance, b: Boost, cardW: number, order: number)
		local st = b.state or "buy"
		local holder = Kit.frame({ Name = b.id, Size = UDim2.fromOffset(cardW, PACK_H), LayoutOrder = order, ZIndex = 6, Parent = parent })
		Kit.shadow(holder, 5, 14, 0.5)
		local face = Kit.frame({ Name = "Face", Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, ClipsDescendants = true, ZIndex = 6, Parent = holder })
		Kit.corner(face, 14)
		Kit.stroke(face, 3)
		Kit.gradient(face, Theme.Color.SoilTop, Theme.Color.SoilBottom)
		local burst = Kit.image("sunburst", { Name = "Burst", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 74), Size = UDim2.fromOffset(250, 250), ImageTransparency = 0.6, ZIndex = 6, Parent = face })
		table.insert(spinners, Kit.spin(burst, Theme.Motion.sunburstSpeed * 0.6))
		local studs = Kit.tile("stud", 26, { Name = "Studs", ImageTransparency = 0.88, ZIndex = 6, Parent = face })
		Kit.corner(studs, 14)
		local rank = math.clamp(order, 1, #PILES)
		for i, c in PILES[rank] do
			Kit.image("icon_coin", { Name = "Coin" .. i, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, c[1], 0, 76 + c[2]), Size = UDim2.fromOffset(c[3], c[3]), Rotation = c[4], ZIndex = 7, Parent = face })
		end
		local pill = Kit.frame({ Name = "Amount", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 114), Size = UDim2.fromOffset(0, 30), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Theme.Ink, BackgroundTransparency = 0.3, ZIndex = 8, Parent = face })
		Kit.round(pill)
		Kit.new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), Parent = pill })
		Kit.text({ Name = "Coins", Text = `+{short(b.amount or 0)}`, Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 21, Font = "Body", Color = Theme.Color.Coin, Stroke = 0, ZIndex = 9, Parent = pill })
		local price = b.robux
		local live = st == "buy" and price ~= nil
		-- "SOON": NOT ON SALE is wider than a pack's button
		local button = Kit.button({ Name = "Buy", Swatch = if live then "Green" else "Grey", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -8), Size = UDim2.fromOffset(cardW - 16, 60), Text = if live then `{ROBUX} {price}` else "SOON", TextSize = 24, Font = if live then "Body" else "Display", Corner = 10, Lip = 6, ZIndex = 9, Parent = face })
		button.button.Activated:Connect(function()
			if live then
				pressed:Fire("robux", b.id)
			end
		end)
		if live and price and b.amount and packRate > 0 then
			local more = math.floor(((b.amount / price) / packRate - 1) * 100 + 0.5)
			if more >= 1 then
				Kit.tag({ Text = `+{more}% MORE`, Swatch = RIBBONS[rank], Position = UDim2.new(0.5, 0, 0, 12), Rotation = -3, TextSize = 17, Height = 26, ZIndex = 12, Parent = holder })
			end
		end
	end

	-- round 24: a limited animal (Max's reference: "442 / 500 LEFT"): one fixed stock for the whole game, the server's
	-- count. Not a random item: you see the animal you get
	local function commas(n: number): string
		local grouped = tostring(math.floor(n)):reverse():gsub("(%d%d%d)", "%1,"):reverse()
		return if string.sub(grouped, 1, 1) == "," then string.sub(grouped, 2) else grouped
	end
	local function limitedCard(parent: Instance, b: Boost, cardW: number, order: number)
		local st = b.state or "buy"
		local h = BOOST_H
		local rarity = Theme.Rarity[b.rarity or "Legendary"] or Theme.Rarity.Legendary
		local holder = Kit.frame({ Name = b.id, Size = UDim2.fromOffset(cardW, h), LayoutOrder = order, ZIndex = 6, Parent = parent })
		Kit.shadow(holder, 5, 14, 0.5)
		local face = Kit.frame({ Name = "Face", Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, ClipsDescendants = true, ZIndex = 6, Parent = holder })
		Kit.corner(face, 14)
		Kit.stroke(face, 3)
		Kit.gradient(face, rarity:Lerp(WHITE, 0.2), rarity:Lerp(Color3.new(0, 0, 0), 0.3), 120)
		local burst = Kit.image("sunburst", { Name = "Burst", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(78, h / 2), Size = UDim2.fromOffset(300, 300), ImageTransparency = 0.45, ZIndex = 6, Parent = face })
		table.insert(spinners, Kit.spin(burst, Theme.Motion.sunburstSpeed * 0.6))
		local studs = Kit.tile("stud", 26, { Name = "Studs", ImageTransparency = 0.88, ZIndex = 6, Parent = face })
		Kit.corner(studs, 14)
		local art = Kit.image(b.icon, { Name = "Art", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(78, h / 2 + 6), Size = UDim2.fromOffset(132, 132), ZIndex = 7, Parent = face })
		Kit.float(art, order * 0.53)
		local colW = 150
		local textX = 152
		local textW = cardW - textX - colW - 22
		local title = Kit.text({ Name = "Title", Text = b.title, Position = UDim2.fromOffset(textX, 8), Size = UDim2.fromOffset(textW, 34), TextSize = 30, Font = "Display", Stroke = 3, X = "left", ZIndex = 8, Parent = face })
		title.TextScaled = true
		Kit.new("UITextSizeConstraint", { MaxTextSize = 30, MinTextSize = 18, Parent = title })
		local facts = Kit.frame({ Name = "Facts", Position = UDim2.fromOffset(textX, 46), Size = UDim2.fromOffset(textW, 28), ZIndex = 8, Parent = face })
		Kit.list(facts, true, 8)
		Kit.chip({ Parent = facts, Text = string.upper(b.rarity or "Legendary"), Color = rarity:Lerp(Color3.new(0, 0, 0), 0.45), Height = 28, TextSize = 17, LayoutOrder = 1, ZIndex = 9 })
		if b.effect then
			Kit.text({ Name = "Effect", Text = b.effect, Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 19, Font = "Body", Stroke = 2, LayoutOrder = 2, ZIndex = 9, Parent = facts })
		end
		local stock = b.stock
		if stock then
			local gone = stock.left <= 0
			Kit.progress({ Size = UDim2.fromOffset(textW, 32), Position = UDim2.fromOffset(textX, 82), Fill = stock.left / math.max(stock.total, 1), Swatch = "Orange", Text = if gone then `ALL {commas(stock.total)} ARE GONE` else `{commas(stock.left)} OF {commas(stock.total)} LEFT`, TextSize = 18, Parent = face, ZIndex = 8 })
		end
		Kit.text({ Name = "Text", Text = b.text, Position = UDim2.fromOffset(textX, 120), Size = UDim2.fromOffset(textW, 46), TextSize = 17, Font = "Body", Stroke = 2, X = "left", Y = "top", Wrap = true, ZIndex = 8, Parent = face })
		local live = st == "buy" and b.robux ~= nil
		local text = if st == "owned" then "OWNED" elseif st == "soldout" then "SOLD OUT" elseif live then `{ROBUX} {b.robux}` else "NOT ON SALE"
		local icon = if st == "owned" then "icon_check" else nil
		local buttonFont = if live then "Body" else "Display"
		local buttonSize = if #text > 7 then 21 else 26
		while buttonSize > 18 and Kit.textWidth(text, buttonSize, buttonFont) + (if icon then 34 else 0) > colW - 22 do
			buttonSize -= 1
		end
		local button = Kit.button({ Name = "Buy", Swatch = if live then "Green" else "Grey", AnchorPoint = Vector2.new(1, 0), Size = UDim2.fromOffset(colW, 60), Position = UDim2.new(1, -10, 0, 10), Text = text, TextSize = buttonSize, Font = buttonFont, Icon = icon, IconSize = 28, Corner = 10, Lip = 6, ZIndex = 9, Parent = face })
		button.button.Activated:Connect(function()
			if live then
				pressed:Fire("robux", b.id)
			end
		end)
		Kit.tag({ Text = "LIMITED", Swatch = "Yellow", Position = UDim2.new(0, 46, 0, 6), Rotation = -8, TextSize = 17, Height = 26, ZIndex = 12, Parent = holder })
	end

	-- scrollToNext (default true): open on the next card's row; false when the NEXT card above shows it (round 20)
	local function gearGrid(kind: string, items: { Gear }, title: string, hint: string, width: number, scrollToNext: boolean?)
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
		if scrollToNext == false then
			return
		end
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
		-- launch: a hidden tab (opts.hide) opens the first shown one
		if (not tabs[s.tab] or jumpTabs[s.tab]) and TABS[1] then
			s.tab = TABS[1].name
		end
		state = s
		builtWidth, builtPhone, builtScale = innerWidth, phoneLayout, panel.fit.Scale
		stopSpinners()
		clear(list)
		list.CanvasPosition = Vector2.zero
		coinsText.Text = short(s.coins)
		local boulderTab = s.tab == "BOULDERS"
		statText.Text = if boulderTab then short(s.power) else luckText(s.luck)
		statText.TextColor3 = if boulderTab then Color3.fromRGB(255, 200, 110) else Color3.fromRGB(150, 245, 110)
		Assets.Apply(statIcon, if boulderTab then "icon_hammer" else "icon_clover")
		-- round 20: the open tab's plate bright and a little bigger, the others dimmed
		for _, def in TABS do
			local t = tabs[def.name]
			local active = def.name == s.tab
			local plate = t.visual:FindFirstChild("Plate")
			if plate and plate:IsA("Frame") then
				plate.BackgroundColor3 = if active then def.plate else def.plate:Lerp(Color3.fromRGB(44, 32, 26), 0.62)
			end
			t.icon.ImageTransparency = if active then 0 else 0.3
			t.label.TextColor3 = if active then WHITE else Color3.fromRGB(205, 194, 182)
			t.visual.Size = if active then UDim2.fromScale(1.06, 1.06) else UDim2.fromScale(0.92, 0.92)
		end
		-- round 28: CODES shows the codes body in place of the list and the wallet strip; GIFT hides there (codes cannot
		-- be gifted) and comes back on the other tabs
		local view = if s.tab == "CODES" then codesView else nil
		local holder = codesHolder
		if holder then
			holder.Visible = view ~= nil
		end
		list.Visible = view == nil
		strip.Visible = view == nil
		giftButton.button.Visible = robux and view == nil
		local width = innerWidth
		if view then
			-- round 28: typed goes into the box once per set() from the game (typedPending), never from the stored state:
			-- render runs again on tab taps and layout passes, and those keep what the player is typing
			local c = s.codes or NO_CODES
			view.set({ typed = typedPending, status = c.status, ok = c.ok, used = c.used })
			typedPending = nil
		elseif s.tab == "SHOVELS" then
			local featured = featureCard("shovel", s.shovels, width, s.coins)
			gearGrid("shovel", s.shovels, if featured then "ALL SHOVELS" else "SHOVELS", `Shovels never dig deeper. Each one adds luck for {s.luckyFrom or "Epic"} and rarer animals.`, width, not featured)
		elseif s.tab == "BOULDERS" then
			local featured = featureCard("boulder", s.boulders, width, s.coins)
			gearGrid("boulder", s.boulders, if featured then "ALL BOULDERS" else "BOULDERS", "Smash your boulder to train Dig Power. More Dig Power opens deeper biomes.", width, not featured)
		else
			-- the SHOP (round 20): BOOSTS (one time, one to a row: they carry the luck lines and ODDS) or PASSES (forever,
			-- two to a row on wide lists)
			local suffix = if s.examples then " (EXAMPLES)" else ""
			local passes, boosts, coinPacks, limited = {}, {}, {}, {}
			for _, b in s.boosts do
				table.insert(if b.kind == "boost" then boosts elseif b.kind == "pack" then coinPacks elseif b.kind == "limited" then limited else passes, b)
			end
			local gap = 12
			local function section(name: string, items: { Boost }, cols: number, h: number, order: number, make: ((Instance, Boost, number, number) -> ())?)
				if #items == 0 then
					return
				end
				Kit.section(list, name .. suffix, order, width)
				local cardW = math.floor((width - (cols - 1) * gap) / cols)
				local gridFrame = Kit.frame({ Name = name, Size = UDim2.fromOffset(width, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = order + 1, ZIndex = 6, Parent = list })
				if cols == 1 then
					-- round 24: one to a row is a list, so a card may be taller than the others (the cake's pack row)
					Kit.list(gridFrame, false, 14)
				else
					Kit.new("UIGridLayout", { CellSize = UDim2.fromOffset(cardW, h), CellPadding = UDim2.fromOffset(gap, 14), SortOrder = Enum.SortOrder.LayoutOrder, Parent = gridFrame })
				end
				for i, b in items do
					(make or boostCard)(gridFrame, b, cardW, i)
				end
				-- round 22c: open on the asked-for card, whole, just under the list's top (CanvasPosition is in pixels)
				local focus = s.focus
				if focus then
					task.defer(function()
						local target = gridFrame:FindFirstChild(focus)
						if target and target:IsA("GuiObject") then
							local scale = panel.fit.Scale
							local y = target.AbsolutePosition.Y - list.AbsolutePosition.Y + list.CanvasPosition.Y
							list.CanvasPosition = Vector2.new(0, math.max(y - 8 * scale, 0))
						end
					end)
				end
			end
			if s.tab == "PASSES" then
				-- two passes a row from 700 units (round 20: at 640 the wide phone's narrower list left the VIP text a third line)
				section("PASSES", passes, if width >= 700 then 2 else 1, 150, 1)
				Kit.text({ Name = "Hint", Text = "Passes are yours forever.", Size = UDim2.fromOffset(width, 30), TextSize = 17, Font = "Body", Color = Color3.fromRGB(200, 205, 230), Stroke = 0, Wrap = true, LayoutOrder = 5, ZIndex = 6, Parent = list })
			elseif s.tab == "COINS" then
				-- round 24: four packs a row as in Max's reference (two on a list under 560 units)
				packRate = 0
				for _, b in coinPacks do
					if b.robux and b.amount and (b.state or "buy") == "buy" then
						local rate = b.amount / b.robux
						packRate = if packRate == 0 then rate else math.min(packRate, rate)
					end
				end
				section("COIN PACKS", coinPacks, if width >= 560 then 4 else 2, PACK_H, 1, packCard)
				Kit.text({ Name = "Hint", Text = "Coins buy shovels, boulders, snacks and upgrades.", Size = UDim2.fromOffset(width, 30), TextSize = 17, Font = "Body", Color = Color3.fromRGB(200, 205, 230), Stroke = 0, Wrap = true, LayoutOrder = 5, ZIndex = 6, Parent = list })
			else
				section("LIMITED", limited, 1, BOOST_H, -3, limitedCard) -- round 24: only while the game has one
				section("BOOSTS", boosts, 1, BOOST_H, 1)
				local note = s.boostsNote
				if note then
					local rows = if Kit.textWidth(note, 18, "Body") > width - 8 then 2 else 1
					Kit.text({ Name = "Free", Text = note, Size = UDim2.fromOffset(width, 24 * rows + 6), TextSize = 18, Font = "Body", Color = Theme.Color.Coin, Stroke = 2, Wrap = rows > 1, LayoutOrder = 4, ZIndex = 6, Parent = list })
				end
				Kit.text({ Name = "Hint", Text = "Boosts change your odds while they run: tap ODDS to see them.", Size = UDim2.fromOffset(width, 30), TextSize = 17, Font = "Body", Color = Color3.fromRGB(200, 205, 230), Stroke = 0, Wrap = true, LayoutOrder = 5, ZIndex = 6, Parent = list })
			end
		end
	end

	local function layout(p: Device.Profile)
		-- round 20: the panel gives the tab column its width (TAB_W) and the pair is centred on the screen
		local panelW = math.min(W + TAB_W, p.panelWidth) - TAB_W
		Kit.fitPanel(panel, p, gui, panelW, p.panelHeight)
		local area = gui.AbsoluteSize
		local scale = panel.fit.Scale
		if p.kind ~= "phone" then
			-- bigger screens: Kit.fitPanel scaled the panel alone; the pair must fit the width too. Mouse screens keep
			-- the HUD up (dimmed) behind panels: there the tabs stay 170 px in from the edges, clear of the HUD's right
			-- column (Odds, the gift, MY ANIMALS); the first desktop capture had SHOVELS over ODDS
			local room = if p.touch then area.X * 0.94 else area.X - 2 * 170
			-- the floor: Device's panel scale on touch screens; on mouse screens 1 (text stays 17 px or more), since
			-- Device's desktop scale is larger than the room by the HUD allows
			local floor = if p.touch then p.panel else math.min(p.panel, 1)
			scale = math.max(math.min(scale, room / (panelW + TAB_W)), floor)
			panel.fit.Scale = scale
		end
		local h = panel.root.Size.Y.Offset
		panel.root.Position = UDim2.new(0.5, -TAB_W * scale / 2, 0.5, 0)
		-- the header and the decor again, with the gap left of the pair (the panel sits TAB_W/2 left of centre)
		local topGap = (area.Y - h * scale) / 2
		local leftGap = (area.X - (panelW + TAB_W) * scale) / 2
		local compact = topGap < 90 and leftGap < 175
		Kit.panelCompact(panel, compact, panelW, leftGap, scale)
		if panel.decor then
			Kit.layoutDecor(panel, { compact = compact, top = topGap / scale, side = leftGap / scale, width = panelW, height = h })
		end
		-- round 28: the tab column for the panel's height (see TAB_GAP): as before while it fits, else higher and smaller
		local count = #TABS
		local natural = count * TAB_SIZE + (count - 1) * TAB_GAP + TAB_HANG
		local colTop, colScale = TAB_TOP, 1
		if TAB_TOP + natural > h - TAB_FOOT then
			colTop = if compact then TAB_TOP_MIN else TAB_TOP_OPEN
			colScale = math.clamp((h - TAB_FOOT - colTop) / natural, TAB_SCALE_MIN, 1)
		end
		tabCol.Position = UDim2.new(1, TAB_X, 0, colTop)
		tabFit.Scale = colScale
		-- GIFT 12 units left of the close button (62 units, centred on its point)
		local close = panel.close.button
		giftButton.button.Position = close.Position - UDim2.fromOffset(31 + 12, 0)
		-- decor standing where GIFT now is (the lantern hangs by the close button) steps aside
		local giftRight = close.Position.X.Offset + panelW * close.Position.X.Scale - 43
		local giftLeft = giftRight - 136
		local d = panel.decor
		if d then
			-- the shovel in its dirt pile stands by the panel's bottom-left corner here (the tabs have the right side)
			d.pile.AnchorPoint = Vector2.new(1, 1)
			d.pile.Position = UDim2.new(0, -4, 1, 6)
			local pieces: { GuiObject } = { d.lantern, d.flower, d.mushroom }
			for _, tuft in d.tufts do
				table.insert(pieces, tuft.image)
			end
			for _, piece in pieces do
				local x = piece.Position.X.Offset + piece.Position.X.Scale * panelW
				local w = piece.Size.X.Offset
				local left = x - piece.AnchorPoint.X * w
				if robux and piece.Visible and left < giftRight + 6 and left + w > giftLeft - 6 then
					piece.Visible = false
				end
			end
		end
		phoneLayout = p.kind == "phone"
		local width = panel.root.Size.X.Offset
		-- body width minus the list's padding and scrollbar
		innerWidth = width - 28 - 12 - 6 - 14 - 8
		if state and (innerWidth ~= builtWidth or phoneLayout ~= builtPhone or panel.fit.Scale ~= builtScale) then
			render(state)
		end
	end

	-- round 28: the game's set(). A codes.typed it sends waits in typedPending and goes into the box once, when the CODES
	-- tab next renders (now, if it is open). A later set() with typed nil keeps it waiting, so a clear sent while another
	-- tab is open is not lost
	local function set(s: State)
		local c = s.codes
		if c and c.typed ~= nil then
			typedPending = c.typed
		end
		render(s)
	end

	for name, b in tabs do
		b.button.Activated:Connect(function()
			if jumpTabs[name] then
				jump:Fire(name)
				return
			end
			local s = state
			if s and s.tab ~= name then
				s.tab = name
				render(s)
			end
		end)
	end

	-- launch: the wallet strip's words only (see the type); the stored state keeps the new values for the next render
	local function setWallet(coins: number, luck: number?, power: number?)
		local s = state
		if s then
			s.coins = coins
			s.luck = luck or s.luck
			s.power = power or s.power
		end
		coinsText.Text = short(coins)
		local boulderTab = s ~= nil and s.tab == "BOULDERS"
		if boulderTab and power then
			statText.Text = short(power)
		elseif not boulderTab and luck then
			statText.Text = luckText(luck)
		end
	end

	return {
		root = panel.root,
		pop = panel.pop,
		set = set, -- round 28: set (it was render): codes.typed goes into the box once per call
		setWallet = setWallet,
		layout = layout,
		open = function()
			Kit.open(panel.root, panel.pop)
		end,
		close = function()
			Kit.close(panel.root, panel.pop, stopSpinners)
		end,
		closeButton = panel.close.button,
		pressed = pressed,
		jump = jump,
		codeBox = if codesView then codesView.box else nil, -- round 28
	}
end

return Shop
