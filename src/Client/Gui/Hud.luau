--!strict
-- Dig for Animals: Gui/Hud
-- Install: StarterPlayerScripts/Client/Gui/Hud (ModuleScript)
--
-- The always-on screen (draft, 2026-12-01). Six clusters, each with its own UIScale (the
-- Device hud scale), placed in pixels by layout():
--   Stats   top left: coins and income on a taped paper card; luck and Dig Power chips
--   Menu    under the stats: Journal, Shovels, Shop, Rebirth and (round 11) Quests: one row
--           on touch screens, a column on bigger mouse screens; with badges
--   Depth   top centre: the biome you can reach, the ten biomes as a strip (open ones in
--           their colour), and the Dig Power bar to the next one
--   Odds    right middle: the word "Odds" on the button (paid random item rules: an icon
--           alone is not enough, see HudController)
--   Gear    top right: settings
--   Dig     touch only: a big round button left of Roblox's jump button
-- The HUD lives in a CoreUISafeInsets gui, so the top clusters start under Roblox's top bar.
-- Phone rules (vault): HUD buttons draw at 48 px or more, text at 12 px or more.
-- Round 14 (2026-12-02): the dig-site look of round 13's panels, every size and place kept: the
-- stats on wooden signs (they were taped paper cards), grass on the menu plates, the depth gauge
-- as a slice of ground with grass on top; DIG throws dirt when pressed and a shine sweeps it now and
-- then; the coins count up when they grow; menu taps throw little copies of their icon.
-- Renders data handed to set(); it owns no game state. Not wired into the game yet.

local UserInputService = game:GetService("UserInputService")

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)
local Assets = require(script.Parent.Assets)
local Motion = require(script.Parent.Motion)

local Hud = {}

export type State = {
	coins: number,
	income: number, -- coins per second
	luck: number,
	power: number, -- Dig Power
	biome: number, -- deepest open biome, 1 to 10
	gateFrom: number, -- Dig Power that opened that biome
	gateNext: number?, -- Dig Power that opens the next one (nil: all open)
	found: number,
	total: number,
	shovelAlert: boolean, -- a better shovel is affordable
	shopNew: boolean,
	dailyReady: boolean?, -- today's daily reward waits
	questsReady: number?, -- round 11: quests whose reward waits to be claimed (the QUESTS badge)
	luckBoost: string?, -- round 12: a running luck boost's real time left, "14:32"; luck already includes the boost
}

export type Hud = {
	gui: ScreenGui,
	clusters: { [string]: Frame },
	set: (State) -> (),
	layout: (Device.Profile) -> (),
	buttons: { [string]: TextButton },
	setAction: (string) -> (), -- "dig" | "smash" | "stop" | "keep" | "coax" | "tap" | "wait"
	setMode: (string) -> (), -- "hub" | "smash" | "dive"
	setOnly: ({ string }?) -> (), -- round 7: show only these clusters (the first minute); nil = all
	coverGauge: (boolean) -> (), -- round 9: an announcement lies over the depth gauge (Announce)
	pressFx: (string) -> (), -- round 14: a press's effect without a press ("Dig", "Journal", ...)
	-- round 15: at the pit the DIG button pops up (every device; a key hint on keyboards and
	-- gamepads) and pulses a ring until pressed; away from it, it hides. nil: as before (touch only)
	setDigNear: (boolean?) -> (),
	targets: { [string]: { icon: GuiObject, value: TextLabel } }, -- round 13: where rewards fly to
}

local SUFFIXES = { "", "K", "M", "B", "T", "Qa", "Qi" }

-- 12450 -> "12.4K". Rounded down, so the HUD never shows more than the player has.
function Hud.Number(value: number): string
	local n = math.floor(value + 1e-6)
	if n < 1000 then
		return tostring(n)
	end
	local index, scaled = 1, n
	while scaled >= 1000 and index < #SUFFIXES do
		scaled /= 1000
		index += 1
	end
	local digits = if scaled >= 100 then 0 elseif scaled >= 10 then 1 else 2
	local factor = 10 ^ digits
	local text = string.format("%." .. digits .. "f", math.floor(scaled * factor) / factor)
	if text:find("%.") then
		text = text:gsub("0+$", ""):gsub("%.$", "")
	end
	return text .. SUFFIXES[index]
end

local function luckText(luck: number): string
	local text = string.format("%.2f", math.floor(luck * 100 + 1e-6) / 100)
	return "x" .. (text:gsub("0+$", ""):gsub("%.$", ""))
end

-- Round 14: a wooden sign (the panels' title signs, small): boards on a darker lip, grain, an ink
-- outline and nails, soft shadow. The stats sit on these (rounds 1 to 13: taped paper cards).
local function paperCard(parent: Instance, size: UDim2, position: UDim2, radius: number, z: number): Frame
	local holder = Kit.frame({ Size = size, Position = position, ZIndex = z, Parent = parent })
	Kit.shadow(holder, 4, radius, 0.6)
	local card = Kit.frame({ Name = "Card", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Color.WoodLip, ZIndex = z, Parent = holder })
	Kit.corner(card, radius)
	Kit.stroke(card, 3)
	local face = Kit.frame({ Name = "Face", Size = UDim2.new(1, 0, 1, -4), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = z, Parent = card })
	Kit.corner(face, radius)
	Kit.gradient(face, Theme.Color.WoodTop, Theme.Color.WoodBottom)
	local h = size.Y.Offset
	local grain = Kit.tile("wood", 0, { Name = "Grain", TileSize = UDim2.fromOffset(h * 3.2, h * 0.8), ImageTransparency = 0.08, ZIndex = z, Parent = face })
	Kit.corner(grain, radius)
	local shine = Kit.frame({ Name = "Shine", Position = UDim2.fromOffset(radius * 0.7, 3), Size = UDim2.new(1, -radius * 1.4, 0, 3), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.55, ZIndex = z, Parent = face })
	Kit.round(shine)
	for _, side in { 0, 1 } do
		local nail = Kit.frame({ Name = "Nail", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(side, if side == 0 then 8 else -8, 0, 8), Size = UDim2.fromOffset(7, 7), BackgroundColor3 = Theme.Color.Nail, ZIndex = z + 1, Parent = card })
		Kit.round(nail)
		Kit.stroke(nail, 1.5)
	end
	return holder
end

local function statChip(parent: Instance, name: string, icon: string, position: UDim2, color: Color3): TextLabel
	local chip = paperCard(parent, UDim2.fromOffset(118, 44), position, 12, 2)
	chip.Name = name
	Kit.image(icon, { Name = "Icon", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(14, 20), Size = UDim2.fromOffset(48, 48), ZIndex = 4, Parent = chip })
	return Kit.text({ Name = "Value", Text = "", Position = UDim2.fromOffset(42, 2), Size = UDim2.new(1, -48, 1, -4), TextSize = 25, Font = "Body", Color = color, Stroke = 2, X = "left", ZIndex = 4, Parent = chip })
end

-- topRow: a frame covering the free part of Roblox's top bar row (in the game: a frame
-- filling a ScreenGui with ScreenInsets = TopbarSafeInsets). Phones put the depth gauge
-- and the gear there. Without one they sit just under the top of the HUD.
function Hud.new(gui: ScreenGui, topRow: GuiObject?): Hud
	local clusters: { [string]: Frame } = {}
	local buttons: { [string]: TextButton } = {}
	local function cluster(name: string, size: Vector2, anchor: Vector2): Frame
		local frame = Kit.frame({ Name = name, Size = UDim2.fromOffset(size.X, size.Y), AnchorPoint = anchor, Parent = gui })
		Kit.new("UIScale", { Name = "Fit", Parent = frame })
		clusters[name] = frame
		return frame
	end

	-------------------------------------------------------------------- Stats
	local stats = cluster("Stats", Vector2.new(260, 122), Vector2.new(0, 0))
	local coinCard = paperCard(stats, UDim2.fromOffset(246, 64), UDim2.fromOffset(14, 0), 14, 2)
	coinCard.Name = "Coins"
	local coinIcon = Kit.image("icon_coin", { Name = "Icon", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(12, 30), Size = UDim2.fromOffset(70, 70), Rotation = -8, ZIndex = 5, Parent = coinCard })
	local coinsLabel = Kit.text({ Name = "Value", Text = "0", Position = UDim2.fromOffset(52, 1), Size = UDim2.new(1, -60, 0, 40), TextSize = 36, Font = "Body", Stroke = 3, X = "left", ZIndex = 4, Parent = coinCard })
	local incomeLabel = Kit.text({ Name = "Income", Text = "", Position = UDim2.fromOffset(54, 37), Size = UDim2.new(1, -62, 0, 22), TextSize = 19, Font = "Body", Color = Color3.fromRGB(160, 245, 120), Stroke = 2, X = "left", ZIndex = 4, Parent = coinCard })
	local luckLabel = statChip(stats, "Luck", "icon_clover", UDim2.fromOffset(18, 76), Color3.fromRGB(150, 245, 110))
	local powerLabel = statChip(stats, "Power", "icon_hammer", UDim2.fromOffset(142, 76), Color3.fromRGB(255, 190, 90))
	-- round 12: a running luck boost turns the luck chip's edge gold and puts the real time left under the luck,
	-- inside the chip (a pill hung under it came within 3 px of the INDEX badge on tablets and desktop);
	-- 18 units: 12.6 px on the smallest phone
	local luckChip = luckLabel.Parent :: GuiObject
	local luckCard = luckChip:FindFirstChild("Card")
	local luckStroke = if luckCard then luckCard:FindFirstChildOfClass("UIStroke") else nil
	local boostTime = Kit.text({ Name = "BoostTime", Text = "", Position = UDim2.fromOffset(42, 23), Size = UDim2.new(1, -48, 0, 19), TextSize = 18, Font = "Body", Color = Theme.Color.Coin, Stroke = 2, X = "left", ZIndex = 4, Parent = luckChip })
	boostTime.Visible = false

	-------------------------------------------------------------------- Menu
	local menu = cluster("Menu", Vector2.new(204, 204), Vector2.new(0, 0))
	local grid = Kit.new("UIGridLayout", { Name = "Grid", CellSize = UDim2.fromOffset(96, 96), CellPadding = UDim2.fromOffset(12, 14), SortOrder = Enum.SortOrder.LayoutOrder, Parent = menu })
	local menuItems = {
		{ name = "Journal", icon = "icon_book", label = "INDEX", plate = Color3.fromRGB(255, 120, 96) },
		{ name = "Shovels", icon = "shovel_SandboxScoop", label = "SHOVELS", plate = Color3.fromRGB(120, 220, 90) }, -- round 16: a long shovel
		{ name = "Shop", icon = "icon_chest", label = "SHOP", plate = Color3.fromRGB(255, 205, 70) },
		{ name = "Rebirth", icon = "icon_rebirth", label = "REBIRTH", plate = Color3.fromRGB(190, 120, 255) },
		-- round 11: quests (the vault's HUD note lists Quests among the menu buttons); last, so the
		-- four approved buttons keep their places
		{ name = "Quests", icon = "icon_scroll", label = "QUESTS", plate = Color3.fromRGB(96, 190, 255) },
	}
	local MENU_COUNT = #menuItems
	local menuButtons: { [string]: Kit.IconButton } = {}
	for order, item in menuItems do
		local b = Kit.iconButton({ Name = item.name, Icon = item.icon, Label = item.label, Size = 96, LayoutOrder = order, Plate = item.plate, Parent = menu })
		menuButtons[item.name] = b
		buttons[item.name] = b.button
	end
	-- round 16: the long shovels' renders already lean like a held tool; let it fill the plate
	menuButtons.Shovels.icon.Rotation = 0
	menuButtons.Shovels.icon.Size = UDim2.fromScale(1, 1)
	local journalBadge = Kit.badge(menuButtons.Journal.visual, "0/0", "Dark", 28)
	local shovelBadge = Kit.badge(menuButtons.Shovels.visual, "!", "Red", 30)
	local questBadge = Kit.badge(menuButtons.Quests.visual, "1", "Red", 30)
	local shopTag = Kit.tag({ Text = "NEW!", Swatch = "Yellow", Position = UDim2.new(1, -8, 0, 4), Rotation = 12, TextSize = 18, Height = 27, ZIndex = 9, Parent = menuButtons.Shop.visual })
	Kit.rock(shopTag, 6, 1.4)

	-------------------------------------------------------------------- Depth
	local DEPTH_W = 304 -- design width on bigger screens; phones use a narrower gauge (layout)
	local depth = cluster("Depth", Vector2.new(DEPTH_W, 92), Vector2.new(0.5, 0))
	Kit.shadow(depth, 4, 16, 0.6)
	local plate = Kit.frame({ Name = "Plate", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 1, Parent = depth })
	Kit.corner(plate, 16)
	Kit.stroke(plate, 3)
	-- round 14: soil with pebbles under a grass edge (the biome strip below reads as its layers)
	Kit.gradient(plate, Theme.Color.SoilTop:Lerp(Theme.Color.BodyTop, 0.45), Theme.Color.BodyBottom)
	local plateSoil = Kit.tile("soil", 0, { Name = "Soil", TileSize = UDim2.fromOffset(72, 72), ImageTransparency = 0.35, ZIndex = 1, Parent = plate })
	Kit.corner(plateSoil, 16)
	local gaugeTurf = Kit.tile("turf", 0, { Name = "Turf", TileSize = UDim2.fromOffset(70, 20), Position = UDim2.fromOffset(6, -9), Size = UDim2.new(1, -12, 0, 22), ZIndex = 2, Parent = depth })
	local biomeLabel = Kit.text({ Name = "Biome", Text = "", Position = UDim2.fromOffset(10, 3), Size = UDim2.new(1, -20, 0, 28), TextSize = 23, Font = "Display", Stroke = 2.5, ZIndex = 3, Parent = depth })
	local strata = Kit.frame({ Name = "Strata", Position = UDim2.fromOffset(12, 33), Size = UDim2.new(1, -24, 0, 18), ZIndex = 2, Parent = depth })
	Kit.list(strata, true, 3, "center")
	local segments: { Frame } = {}
	local segW = math.floor((DEPTH_W - 24 - 9 * 3) / 10)
	for i, biome in Theme.Biomes do
		local seg = Kit.frame({ Name = biome.id, Size = UDim2.fromOffset(segW, 18), BackgroundColor3 = biome.chip, LayoutOrder = i, ZIndex = 2, Parent = strata })
		Kit.corner(seg, 4)
		Kit.stroke(seg, 2)
		segments[i] = seg
	end
	local marker = Kit.frame({ Name = "Marker", AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(16, 12), Position = UDim2.fromOffset(0, 33), ZIndex = 4, Parent = depth })
	Kit.text({ Text = "▼", TextSize = 16, Font = "Body", Color = Theme.Color.Coin, Stroke = 2, ZIndex = 4, Parent = marker })
	local bar = Kit.progress({ Size = UDim2.new(1, -24, 0, 26), Position = UDim2.fromOffset(12, 58), Fill = 0, Swatch = "Orange", Text = "", TextSize = 16, ZIndex = 3, Parent = depth })
	-- Compact gauge (phones): 56 units tall so it fits Roblox's top bar row; no marker (the
	-- reached segment gets a white edge instead) and the bar shows only the numbers.
	local compact = false
	local function setCompact(on: boolean)
		compact = on
		local w = if on then 268 else DEPTH_W
		depth.Size = UDim2.fromOffset(w, if on then 56 else 92)
		biomeLabel.Position = UDim2.fromOffset(10, if on then 1 else 3)
		biomeLabel.Size = UDim2.new(1, -20, 0, if on then 20 else 28)
		biomeLabel.TextSize = if on then 18 else 23
		strata.Position = UDim2.fromOffset(12, if on then 22 else 33)
		strata.Size = UDim2.new(1, -24, 0, if on then 9 else 18)
		segW = math.floor((w - 24 - 9 * 3) / 10)
		for _, seg in segments do
			seg.Size = UDim2.fromOffset(segW, if on then 9 else 18)
		end
		marker.Visible = not on
		gaugeTurf.Position = UDim2.fromOffset(6, if on then -5 else -9)
		gaugeTurf.Size = UDim2.new(1, -12, 0, if on then 15 else 22)
		gaugeTurf.TileSize = UDim2.fromOffset(if on then 48 else 70, if on then 14 else 20)
		bar.root.Position = UDim2.fromOffset(12, if on then 33 else 58)
		bar.root.Size = UDim2.new(1, -24, 0, if on then 21 else 26)
		-- 18 units on phones: 12.6 px at the smallest phone's HUD scale (16 drew 11.2)
		bar.text.TextSize = if on then 18 else 17
	end

	-------------------------------------------------------------------- Odds
	-- HUD buttons are at least 64 units: 44.8 px at the smallest phone's HUD scale (0.70)
	local odds = cluster("Odds", Vector2.new(124, 64), Vector2.new(1, 0.5))
	local oddsButton = Kit.button({ Name = "OddsButton", Swatch = "Blue", Size = UDim2.fromScale(1, 1), Text = "ODDS", TextSize = 26, Icon = "icon_magnifier", IconSize = 36, Parent = odds })
	buttons.Odds = oddsButton.button

	-------------------------------------------------------------------- Gear
	local gear = cluster("Gear", Vector2.new(64, 64), Vector2.new(1, 0))
	local gearButton = Kit.button({ Name = "Settings", Swatch = "Dark", Size = UDim2.fromScale(1, 1), Corner = 32, Lip = 5, Icon = "icon_gear", IconSize = 44, Studs = false, Parent = gear })
	buttons.Settings = gearButton.button

	-------------------------------------------------------------------- Daily (round 3)
	local daily = cluster("Daily", Vector2.new(64, 64), Vector2.new(1, 0))
	local dailyButton = Kit.button({ Name = "DailyButton", Swatch = "Red", Size = UDim2.fromScale(1, 1), Corner = 32, Lip = 5, Icon = "icon_gift", IconSize = 48, Studs = false, Parent = daily })
	local dailyBadge = Kit.badge(dailyButton.visual, "!", "Yellow", 26)
	buttons.Daily = dailyButton.button

	-------------------------------------------------------------------- Dig (touch)
	local dig = cluster("Dig", Vector2.new(108, 108), Vector2.new(1, 1))
	local digButton = Kit.button({ Name = "DigButton", Swatch = "Orange", Size = UDim2.fromScale(1, 1), Corner = 54, Lip = 8, Studs = true, Parent = dig })
	digButton.content:ClearAllChildren()
	local actionArt = Kit.image("shovel_FieldSpade", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.4), Size = UDim2.fromOffset(62, 62), Rotation = 0, ZIndex = 3, Parent = digButton.content })
	local actionText = Kit.text({ Text = "DIG", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -6), Size = UDim2.fromOffset(96, 30), TextSize = 28, Font = "Display", Stroke = 3, ZIndex = 4, Parent = digButton.content })
	buttons.Dig = digButton.button
	-- round 14: every press throws a little dirt (non-interactive layer), a shine sweeps the face
	local digFx = Kit.frame({ Name = "Fx", Size = UDim2.fromScale(1, 1), ZIndex = 10, Parent = dig })
	Kit.shine(digButton)
	-- round 15: the pop-up at the pit. A Pop scale on the button (its visual has the Press scale),
	-- a ring that pulses round it while it waits, a key hint for keyboards and gamepads.
	local digPop = Kit.new("UIScale", { Name = "Pop", Parent = digButton.button })
	local digRing = Kit.frame({ Name = "Ring", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(108, 108), ZIndex = 0, Parent = dig })
	Kit.round(digRing)
	local digRingStroke = Kit.stroke(digRing, 5, Color3.new(1, 1, 1), 1)
	local keyChip = Kit.frame({ Name = "Key", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(12, 12), Size = UDim2.fromOffset(38, 38), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 12, Visible = false, Parent = dig })
	Kit.corner(keyChip, 9)
	Kit.stroke(keyChip, 3)
	Kit.gradient(keyChip, Color3.new(1, 1, 1), Color3.fromRGB(206, 206, 218))
	local keyText = Kit.text({ Name = "Text", Text = "E", TextSize = 26, Font = "Display", Color = Theme.Ink, Stroke = 0, ZIndex = 13, Parent = keyChip })
	local digNear: boolean? = nil
	local nearIntent = 0

	local function digPress()
		Kit.sound("dig", 0.95 + math.random() * 0.1)
		Motion.burst(digFx, Vector2.new(54, 26), { count = 7, spread = 56, up = 300, side = 210, size = 22, life = 0.5, puffs = 1, zIndex = 10 })
	end
	digButton.button.Activated:Connect(digPress)

	-- The round action button's jobs (round 4): DIG at your dig spot, SMASH at your boulder,
	-- STOP while it smashes by itself, KEEP GOING when the presence pause is close (Q19).
	-- Round 5, the dig (DiveController's labels and colours): DIG while digging down, COAX at a
	-- den (blue), TAP! while the coax ring runs (green), "..." on the ride down.
	local ACTIONS = {
		dig = { swatch = "Orange", art = "shovel_FieldSpade", rotation = 0, text = "DIG", size = 28 }, -- round 16: a long shovel, already leaning
		smash = { swatch = "Orange", art = "icon_hammer", rotation = 0, text = "SMASH", size = 24 },
		stop = { swatch = "Red", art = nil, rotation = 0, text = "STOP", size = 34 },
		keep = { swatch = "Yellow", art = nil, rotation = 0, text = "KEEP\nGOING", size = 24 },
		coax = { swatch = "Blue", art = "icon_paw", rotation = -10, text = "COAX", size = 26 },
		tap = { swatch = "Green", art = nil, rotation = 0, text = "TAP!", size = 38 },
		wait = { swatch = "Grey", art = nil, rotation = 0, text = "...", size = 38 },
	}
	local shownCoins = -1 -- what the coin card shows (-1: nothing yet, no count-up the first time)
	local countIntent = 0
	local function setAction(kind: string)
		local a = ACTIONS[kind] or ACTIONS.dig
		Kit.setSwatch(digButton, a.swatch)
		actionArt.Visible = a.art ~= nil
		if a.art then
			Assets.Apply(actionArt, a.art)
			actionArt.Rotation = a.rotation
		end
		actionText.Text = a.text
		actionText.TextSize = a.size
		actionText.AnchorPoint = if a.art then Vector2.new(0.5, 1) else Vector2.new(0.5, 0.5)
		actionText.Position = if a.art then UDim2.new(0.5, 0, 1, -6) else UDim2.fromScale(0.5, 0.5)
		actionText.Size = if a.art then UDim2.fromOffset(96, 30) else UDim2.fromOffset(100, 70)
	end

	-- "hub", "smash" or "dive": at the boulder the Odds button gives its slot to UPGRADE BOULDER
	-- (SmashHud); while digging (round 5, DiveHud) the menu, the depth gauge, Odds and the gift
	-- step aside for the dig bar, the cage, PULL UP and the hint. Coins and the gear stay.
	-- setOnly (round 7): the first minute shows only what it needs (the vault's "First 60 Seconds":
	-- one HUD element, the DIG button; the coins join after the first catch), on top of the mode.
	local mode = "hub"
	local only: { [string]: boolean }? = nil
	local touch = true
	local covered = false
	local function applyVisibility()
		local dive = mode == "dive"
		odds.Visible = mode == "hub"
		menu.Visible = not dive
		depth.Visible = not dive and not covered
		daily.Visible = not dive
		stats.Visible = true
		gear.Visible = true
		-- round 15: in the hub the round button shows at the pit (every device) once setDigNear is used
		dig.Visible = if mode == "hub" and digNear ~= nil then digNear else touch
		keyChip.Visible = mode == "hub" and digNear == true and not touch
		local show = only
		if show then
			for name, frame in clusters do
				if not show[name] then
					frame.Visible = false
				end
			end
		end
	end
	local function setMode(m: string)
		mode = m
		applyVisibility()
	end
	local function coverGauge(on: boolean)
		covered = on
		applyVisibility()
	end
	local function setOnly(names: { string }?)
		if names then
			local set: { [string]: boolean } = {}
			for _, name in names do
				set[name] = true
			end
			only = set
		else
			only = nil
		end
		applyVisibility()
	end

	-------------------------------------------------------------------- state
	local last: State? = nil
	local function set(s: State)
		last = s
		local from = shownCoins
		shownCoins = s.coins
		countIntent += 1
		local mine = countIntent
		if s.coins > from and from >= 0 and not Motion.reduced() then
			local to = s.coins
			Motion.run(function(t)
				if countIntent ~= mine then
					return true
				end
				local e = Motion.ease(t / 0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				coinsLabel.Text = Hud.Number(from + (to - from) * e)
				return t >= 0.35
			end, coinsLabel)
		else
			coinsLabel.Text = Hud.Number(s.coins)
		end
		incomeLabel.Text = `+{Hud.Number(s.income)}/s`
		luckLabel.Text = luckText(s.luck)
		local boosted = s.luckBoost ~= nil
		luckLabel.Position = UDim2.fromOffset(42, if boosted then 0 else 2)
		luckLabel.Size = if boosted then UDim2.new(1, -48, 0, 24) else UDim2.new(1, -48, 1, -4)
		luckLabel.TextSize = if boosted then 22 else 25
		boostTime.Visible = boosted
		boostTime.Text = s.luckBoost or ""
		if luckStroke then
			luckStroke.Color = if boosted then Theme.Color.Coin else Theme.Ink
			luckStroke.Thickness = if boosted then 4 else 3
		end
		powerLabel.Text = Hud.Number(s.power)
		local open = math.clamp(s.biome, 1, #Theme.Biomes)
		biomeLabel.Text = string.upper(Theme.Biomes[open].name)
		biomeLabel.TextColor3 = Color3.new(1, 1, 1)
		for i, seg in segments do
			local biome = Theme.Biomes[i]
			if i <= open then
				seg.BackgroundColor3 = biome.chip
				seg.BackgroundTransparency = 0
			else
				seg.BackgroundColor3 = biome.chip:Lerp(Color3.fromRGB(30, 30, 46), 0.72)
				seg.BackgroundTransparency = 0
			end
			local edgeStroke = seg:FindFirstChildOfClass("UIStroke")
			if edgeStroke then
				local reached = compact and i == open
				edgeStroke.Color = if reached then Color3.new(1, 1, 1) else Theme.Ink
				edgeStroke.Thickness = if reached then 2.5 else 2
			end
		end
		-- marker over the deepest open biome
		local x = 12 + (open - 1) * (segW + 3) + segW / 2
		marker.Position = UDim2.fromOffset(x, 35)
		if s.gateNext then
			local share = (s.power - s.gateFrom) / math.max(s.gateNext - s.gateFrom, 1)
			local nextName = Theme.Biomes[math.min(open + 1, #Theme.Biomes)].name
			local numbers = `{Hud.Number(s.power)} / {Hud.Number(s.gateNext)}`
			bar.set(share, if compact then numbers else `{numbers}  {string.upper(nextName)}`)
		else
			bar.set(1, "ALL BIOMES OPEN!")
		end
		local badgeText = journalBadge:FindFirstChildWhichIsA("TextLabel")
		if badgeText then
			badgeText.Text = `{s.found}/{s.total}`
		end
		shovelBadge.Visible = s.shovelAlert
		local ready = s.questsReady or 0
		questBadge.Visible = ready > 0
		local questText = questBadge:FindFirstChildWhichIsA("TextLabel")
		if questText then
			questText.Text = tostring(ready)
		end
		shopTag.Visible = s.shopNew
		dailyBadge.Visible = s.dailyReady == true
	end

	local function setDigNear(near: boolean?)
		local was = digNear
		nearIntent += 1
		local mine = nearIntent
		if near == true and was ~= true then
			digNear = true
			applyVisibility()
			if Motion.reduced() then
				digPop.Scale = 1
				return
			end
			-- it pops up out of the ground with a little dirt (0.32 s Back Out)
			Motion.run(function(t)
				if nearIntent ~= mine then
					return true
				end
				digPop.Scale = Motion.ease(t / 0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				return t >= 0.32
			end, dig)
			Motion.burst(digFx, Vector2.new(54, 98), { count = 8, spread = 80, up = 300, side = 220, size = 22, life = 0.5, puffs = 1, zIndex = 10 })
		elseif near ~= true and was == true and not Motion.reduced() then
			-- it shrinks away (0.15 s Quad In), then hides
			Motion.run(function(t)
				if nearIntent ~= mine then
					return true
				end
				digPop.Scale = 1 - Motion.ease(t / 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
				if t >= 0.15 then
					digNear = near
					applyVisibility()
					digPop.Scale = 1
					return true
				end
				return false
			end, dig)
		else
			digNear = near
			digPop.Scale = 1
			applyVisibility()
		end
	end
	-- while it waits at the pit, a ring pulses out of the button every 1.6 s
	Motion.idle(digRing, function(t)
		-- an invitation only: no pulse in a focus mode (the dig bar, the first minute)
		if digNear ~= true or mode ~= "hub" or only ~= nil or Motion.reduced() then
			digRingStroke.Transparency = 1
			return
		end
		local u = (t % 1.6) / 0.9
		if u < 1 then
			local e = Motion.ease(u, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			digRing.Size = UDim2.fromOffset(108 * (1 + 0.45 * e), 108 * (1 + 0.45 * e))
			digRingStroke.Transparency = 0.1 + 0.9 * u
		else
			digRingStroke.Transparency = 1
		end
	end)

	-------------------------------------------------------------------- layout
	local function layout(p: Device.Profile)
		local u = p.hud
		for _, frame in clusters do
			local fit = frame:FindFirstChild("Fit")
			if fit and fit:IsA("UIScale") then
				fit.Scale = u
			end
		end
		local edge = math.floor(10 * math.max(u, 1))
		local top = edge + (p.insetTop or 0)
		local phone = p.kind == "phone"
		setCompact(phone)
		if last then
			set(last)
		end
		if phone then
			-- Phones (a 360 to 440 px tall screen; the Galaxy A16 capture showed the old
			-- stacked layout colliding and reaching into the move stick):
			--   top bar row  compact depth gauge in its free middle, the gear at its right end
			--   under it     the menu row on the left; coins, luck and Dig Power on the right,
			--                with Odds under them; the lower half stays free for both thumbs
			local row = topRow or gui
			depth.Parent = row
			gear.Parent = row
			daily.Parent = row
			depth.AnchorPoint = Vector2.new(0.5, 0.5)
			gear.AnchorPoint = Vector2.new(1, 0.5)
			daily.AnchorPoint = Vector2.new(1, 0.5)
			-- Roblox's top bar row is about 58 px: on the biggest phones 64 units at the HUD scale
			-- stuck out of it by 1.5 px (measured in round 5), so the row's items are capped to it
			local rowH = if topRow then topRow.AbsoluteSize.Y else 58
			local gearFit = math.min(u, (rowH - 2) / 64)
			for _, frame in { gear, daily } do
				local fit = frame:FindFirstChild("Fit")
				if fit and fit:IsA("UIScale") then
					fit.Scale = gearFit
				end
			end
			local depthFit = depth:FindFirstChild("Fit")
			if depthFit and depthFit:IsA("UIScale") then
				depthFit.Scale = math.min(u, (rowH - 2) / 56)
			end
			-- the daily gift sits left of the gear in the same row, 14 units apart (9.8 px on the
			-- smallest phone; 10 units gave 7 px, under the 8 px rule)
			local beside = edge + (64 + 14) * gearFit
			if topRow then
				depth.Position = UDim2.fromScale(0.5, 0.5)
				gear.Position = UDim2.new(1, -edge, 0.5, 0)
				daily.Position = UDim2.new(1, -beside, 0.5, 0)
			else
				depth.Position = UDim2.new(0.5, 0, 0, edge + 28 * u)
				gear.Position = UDim2.new(1, -edge, 0, edge + 28 * u)
				daily.Position = UDim2.new(1, -beside, 0, edge + 28 * u)
			end
			local cell = 76
			grid.CellSize = UDim2.fromOffset(cell, cell)
			grid.CellPadding = UDim2.fromOffset(12, 12)
			grid.FillDirectionMaxCells = MENU_COUNT
			menu.Size = UDim2.fromOffset(MENU_COUNT * cell + (MENU_COUNT - 1) * 12, cell)
			menu.Position = UDim2.fromOffset(edge + 4 * u, top + 4 * u)
			stats.AnchorPoint = Vector2.new(1, 0)
			stats.Position = UDim2.new(1, -edge, 0, top)
			odds.AnchorPoint = Vector2.new(1, 0)
			odds.Position = UDim2.new(1, -edge, 0, top + (122 + 14) * u)
		else
			depth.Parent = gui
			gear.Parent = gui
			daily.Parent = gui
			depth.AnchorPoint = Vector2.new(0.5, 0)
			gear.AnchorPoint = Vector2.new(1, 0)
			daily.AnchorPoint = Vector2.new(1, 0)
			depth.Position = UDim2.new(0.5, 0, 0, top)
			gear.Position = UDim2.new(1, -edge, 0, top)
			-- the daily gift under the Odds button on the right (centred under its 124 units)
			daily.Position = UDim2.new(1, -edge - 30 * u, 0.42, (32 + 14) * u)
			-- the coin art hangs 24 units past the card's left edge
			stats.AnchorPoint = Vector2.zero
			stats.Position = UDim2.fromOffset(edge + 10 * u, top)
			-- The menu starts under the stats. Touch screens: one row of four buttons, so the
			-- bottom left stays free for the thumb's move stick (it rests about 230 px from
			-- the bottom-left corner on tablets; a column ran into it on the iPad capture).
			-- Mouse screens: a column when it fits, else a 2 x 2 grid.
			local menuTop = top + (122 + 16) * u
			if p.touch then
				local cell = 88
				grid.CellSize = UDim2.fromOffset(cell, cell)
				grid.CellPadding = UDim2.fromOffset(12, 12)
				grid.FillDirectionMaxCells = MENU_COUNT
				menu.Size = UDim2.fromOffset(MENU_COUNT * cell + (MENU_COUNT - 1) * 12, cell)
			else
				-- a column of every button when the screen is tall enough: 96-unit cells, down to 84
				-- on a short window (five buttons since round 11); else two columns
				grid.CellPadding = UDim2.fromOffset(12, 14)
				local room = (gui.AbsoluteSize.Y - edge - menuTop) / u - 12
				local cell = math.min(96, math.floor((room - (MENU_COUNT - 1) * 14) / MENU_COUNT))
				if cell >= 84 then
					grid.CellSize = UDim2.fromOffset(cell, cell)
					grid.FillDirectionMaxCells = 1
					menu.Size = UDim2.fromOffset(cell, MENU_COUNT * cell + (MENU_COUNT - 1) * 14)
				else
					local rows = math.ceil(MENU_COUNT / 2)
					grid.CellSize = UDim2.fromOffset(96, 96)
					grid.FillDirectionMaxCells = 2
					menu.Size = UDim2.fromOffset(204, rows * 96 + (rows - 1) * 14)
				end
			end
			menu.Position = UDim2.fromOffset(edge + 4 * u, menuTop)
			odds.AnchorPoint = Vector2.new(1, 0.5)
			odds.Position = UDim2.new(1, -edge, 0.42, 0)
		end
		-- the Dig button sits left of Roblox's jump button (its default spots: 70 px at
		-- (1, -95, 1, -90) on small screens, 120 px at (1, -170, 1, -210) otherwise)
		touch = p.touch
		applyVisibility()
		local small = math.min(p.viewport.X, p.viewport.Y) <= 500
		local jumpRight, jumpBottom, jumpSize = if small then 95 else 170, if small then 90 else 210, if small then 70 else 120
		if p.touch then
			dig.Position = UDim2.new(1, -(jumpRight + 16), 1, -(jumpBottom - jumpSize))
		else
			-- round 15: mouse screens have no jump button: the bottom right corner, a margin in
			dig.Position = UDim2.new(1, -edge - 26 * u, 1, -edge - 26 * u)
		end
		keyText.Text = if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then "X" else "E"
	end

	-- round 13, part 2: where rewards fly to (Reveal's collect flight bumps the icon and the value)
	local targets = { coins = { icon = coinIcon, value = coinsLabel } }
	-- the press effects without a press (the preview's motion frames; tests)
	local function pressFx(name: string)
		if name == "Dig" then
			digPress()
		elseif menuButtons[name] then
			local item = menuButtons[name]
			Kit.iconBurst(item.visual, (item.icon :: any):GetAttribute("IconName") or "icon_book", 96)
		end
	end
	for _, item in menuItems do
		menuButtons[item.name].icon:SetAttribute("IconName", item.icon)
	end
	return { gui = gui, clusters = clusters, set = set, layout = layout, buttons = buttons, setAction = setAction, setMode = setMode, setOnly = setOnly, coverGauge = coverGauge, targets = targets, pressFx = pressFx, setDigNear = setDigNear }
end

return Hud
