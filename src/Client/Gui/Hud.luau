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
-- Round 19 (2026-12-02, Max: "for the phones its kinda cramp so if u can make a button that expands and then hides
-- the index, shovels, shop, rebirth and quests"): on phones the five menu buttons fold behind a MENU button (a
-- dirt-brown plate, four little tiles). Tapping it slides them out from behind it in a row; tapping it again (its
-- picture is now an arrow pointing back) or tapping one of them folds them away. Folded, it wears a red "!" when
-- something inside wants a look (a better shovel, a quest to claim, something new in the shop). It starts folded;
-- setMenuOpen lets the tutorial open it. Tablets and bigger screens keep every button out, with no MENU button.
-- Round 20 (Max's reference shots): DIG is big in the bottom centre in the hub (the key to press at its right
-- end, its shovel hopping like the reference's egg) and compact by the jump button while digging, at the boulder
-- and while the dig bar runs (setStrike); a round MY ANIMALS button (bunny face, a red count for EQUIP BEST).
-- Renders data handed to set(); it owns no game state. Not wired into the game yet.

local UserInputService = game:GetService("UserInputService")

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local SkyBanner = require(script.Parent.SkyBanner)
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
	betterAnimals: number?, -- round 20: animals EQUIP BEST would put out on the plot (the MY ANIMALS count)
	luckBoost: string?, -- round 12: a running luck boost's real time left, "14:32"; luck already includes the boost
	luckBoostTag: string?, -- round 23 (Lucky Boost, Max: "Yes, both"): leads the time line on the luck chip ("x2 12:34")
	sky: SkyBanner.State?, -- round 27: the running sky event, or the next one (SkyBanner); nil: no pill
}

export type Hud = {
	gui: ScreenGui,
	clusters: { [string]: Frame },
	set: (State) -> (),
	layout: (Device.Profile) -> (),
	buttons: { [string]: TextButton },
	setAction: (string) -> (), -- "dig" | "smash" | "stop" | "keep" | "coax" | "tap" | "wait"
	setMode: (string, boolean?) -> (), -- "hub" | "smash" | "dive"; instant: no DIG move animation (round 20)
	-- round 20: the dig bar runs (true): DIG takes its compact place by the jump button; instant skips the move
	setStrike: (boolean, boolean?) -> (),
	bottomTaken: () -> number, -- round 20: px the big DIG takes at the bottom (toasts, the dig spot's picker)
	setOnly: ({ string }?) -> (), -- round 7: show only these clusters (the first minute); nil = all
	coverGauge: (boolean) -> (), -- round 9: an announcement lies over the depth gauge (Announce)
	sky: SkyBanner.SkyBanner, -- round 27: the sky pill; sky.setTime("2:30", 0.83) every second, without a full set()
	pressFx: (string) -> (), -- round 14: a press's effect without a press ("Dig", "Journal", ...)
	-- round 15: at the pit the DIG button pops up (every device; a key hint on keyboards and
	-- gamepads) and pulses a ring until pressed; away from it, it hides. nil: as before (touch only)
	setDigNear: (boolean?) -> (),
	targets: { [string]: { icon: GuiObject, value: TextLabel } }, -- round 13: where rewards fly to
	setHidden: (boolean) -> (), -- round 17: every cluster slides off its nearest edge (the biome reveal), and back
	-- round 19: phones only: fold the menu row out (true) or away behind MENU (false); instant skips the slide
	setMenuOpen: (boolean, boolean?) -> (),
	menuOpen: () -> boolean,
	-- round 30: the first-minute guide. keys.Dig is DIG's E (or X) chip on keyboards and gamepads, which the guide's
	-- hand taps there; setGuideFocus(true) stops the big DIG's shovel hop and its dirt while the guide points
	-- somewhere else (MY ANIMALS, the sell stand), so the eye goes where the hand is
	keys: { [string]: GuiObject },
	setGuideFocus: (boolean) -> (),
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
	return Kit.luckText(luck) -- round 22c: one rule (whole numbers with commas from x100)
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
	-- round 17: every cluster slides off its nearest edge while the biome reveal plays (Kit.hider)
	local hider = Kit.hider()
	local function cluster(name: string, size: Vector2, anchor: Vector2): Frame
		local frame = Kit.frame({ Name = name, Size = UDim2.fromOffset(size.X, size.Y), AnchorPoint = anchor, Parent = gui })
		Kit.new("UIScale", { Name = "Fit", Parent = frame })
		clusters[name] = frame
		hider.add(frame)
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
	-- round 19: the five buttons sit in their own frame, so the phones' MENU button can sit beside the grid
	-- the slot clips the row while it slides (phones), so the buttons come out of MENU's right edge instead of
	-- peeking out round it; at rest it clips nothing (badges, tags and taps' icon bursts reach past the cells)
	local slot = Kit.frame({ Name = "Slot", Size = UDim2.fromScale(1, 1), ZIndex = 1, Parent = menu })
	local items = Kit.frame({ Name = "Items", Size = UDim2.fromScale(1, 1), ZIndex = 1, Parent = slot })
	local grid = Kit.new("UIGridLayout", { Name = "Grid", CellSize = UDim2.fromOffset(96, 96), CellPadding = UDim2.fromOffset(12, 14), SortOrder = Enum.SortOrder.LayoutOrder, Parent = items })
	local menuItems = {
		{ name = "Journal", icon = "icon_book", label = "INDEX", plate = Color3.fromRGB(255, 120, 96) },
		{ name = "Shovels", icon = "icon_shovel", label = "SHOVELS", plate = Color3.fromRGB(120, 220, 90) }, -- round 18: the graphic button picture
		{ name = "Shop", icon = "icon_chest", label = "SHOP", plate = Color3.fromRGB(255, 205, 70) },
		{ name = "Rebirth", icon = "icon_rebirth", label = "REBIRTH", plate = Color3.fromRGB(190, 120, 255) },
		-- round 11: quests (the vault's HUD note lists Quests among the menu buttons); last, so the
		-- four approved buttons keep their places
		{ name = "Quests", icon = "icon_scroll", label = "QUESTS", plate = Color3.fromRGB(96, 190, 255) },
	}
	local MENU_COUNT = #menuItems
	local menuButtons: { [string]: Kit.IconButton } = {}
	for order, item in menuItems do
		local b = Kit.iconButton({ Name = item.name, Icon = item.icon, Label = item.label, Size = 96, LayoutOrder = order, Plate = item.plate, Parent = items })
		menuButtons[item.name] = b
		buttons[item.name] = b.button
	end
	local journalBadge = Kit.badge(menuButtons.Journal.visual, "0/0", "Dark", 28)
	local shovelBadge = Kit.badge(menuButtons.Shovels.visual, "!", "Red", 30)
	local questBadge = Kit.badge(menuButtons.Quests.visual, "1", "Red", 30)
	local shopTag = Kit.tag({ Text = "NEW!", Swatch = "Yellow", Position = UDim2.new(1, -8, 0, 4), Rotation = 12, TextSize = 18, Height = 27, ZIndex = 9, Parent = menuButtons.Shop.visual })
	Kit.rock(shopTag, 6, 1.4)
	-- round 19: the phones' MENU button, drawn over the row so the buttons slide out from behind it. Not in
	-- `buttons` (it opens no panel); setMenuOpen is its API.
	local MENU_GAP = 12
	local toggle = Kit.iconButton({ Name = "MenuToggle", Icon = "icon_menu", Label = "MENU", Size = 96, Plate = Color3.fromRGB(176, 116, 70), Parent = menu })
	toggle.button.ZIndex = 2
	toggle.button.Visible = false
	local toggleBadge = Kit.badge(toggle.visual, "!", "Red", 30)
	toggleBadge.Visible = false
	local compactMenu = false -- phones: the MENU button shows and the row can fold
	local menuOpen = false
	local menuIntent = 0
	local menuSizes = { open = UDim2.fromOffset(204, 204), shut = UDim2.fromOffset(96, 96) }
	local lastState: State? = nil -- for the MENU button's "!" (set() keeps it)
	local function updateToggleBadge()
		local s = lastState
		toggleBadge.Visible = compactMenu and not menuOpen and s ~= nil and (s.shovelAlert or (s.questsReady or 0) > 0 or s.shopNew)
	end
	local ICON_SIZE = toggle.icon.Size
	-- The row's buttons slide out from behind MENU one after another (0.26 s Back Out, 0.035 s apart) and slide back
	-- in together (0.16 s Quad In, no overshoot); MENU's picture spins into the other one (tiles <-> an arrow
	-- pointing back). Reduced motion: no slide, no spin.
	local function placeItems(open: boolean, instant: boolean?)
		menuIntent += 1
		local mine = menuIntent
		local order: { Kit.IconButton } = {}
		for i, item in menuItems do
			order[i] = menuButtons[item.name]
		end
		local artName = if compactMenu and open then "icon_arrow" else "icon_menu"
		if not compactMenu or instant or Motion.reduced() then
			slot.ClipsDescendants = false
			for _, b in order do
				b.button.Visible = open or not compactMenu
				b.visual.Position = UDim2.fromScale(0.5, 0.5)
			end
			Assets.Apply(toggle.icon, artName)
			toggle.icon.Rotation = 0
			toggle.icon.Size = ICON_SIZE
			return
		end
		local step = grid.CellSize.X.Offset + MENU_GAP
		slot.ClipsDescendants = true
		local from: { number } = {}
		for i, b in order do
			if open and not b.button.Visible then
				b.visual.Position = UDim2.new(0.5, -i * step, 0.5, 0) -- start behind MENU
			end
			b.button.Visible = true
			from[i] = b.visual.Position.X.Offset
		end
		local swapped = false
		Motion.run(function(t)
			if menuIntent ~= mine then
				return true
			end
			-- MENU's picture shrinks and turns away (0.08 s), swaps, and pops back (0.18 s Back Out)
			if t < 0.08 then
				local k = 1 - Motion.ease(t / 0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
				toggle.icon.Size = UDim2.fromScale(ICON_SIZE.X.Scale * k, ICON_SIZE.Y.Scale * k)
				toggle.icon.Rotation = 90 * (1 - k)
			else
				if not swapped then
					swapped = true
					Assets.Apply(toggle.icon, artName)
				end
				local w = math.min((t - 0.08) / 0.18, 1)
				local k = Motion.ease(w, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				toggle.icon.Size = UDim2.fromScale(ICON_SIZE.X.Scale * k, ICON_SIZE.Y.Scale * k)
				toggle.icon.Rotation = -90 * (1 - w)
			end
			local done = t >= 0.26
			for i, b in order do
				local target = if open then 0 else -i * step
				local w = if open then math.clamp((t - (i - 1) * 0.035) / 0.26, 0, 1) else math.clamp(t / 0.16, 0, 1)
				local e = if open
					then Motion.ease(w, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
					else Motion.ease(w, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
				b.visual.Position = UDim2.new(0.5, from[i] + (target - from[i]) * e, 0.5, 0)
				if w < 1 then
					done = false
				end
			end
			if done then
				slot.ClipsDescendants = false
				for _, b in order do
					b.button.Visible = open
					b.visual.Position = UDim2.fromScale(0.5, 0.5)
				end
				toggle.icon.Size = ICON_SIZE
				toggle.icon.Rotation = 0
			end
			return done
		end, menu)
	end
	local function setMenuOpen(open: boolean, instant: boolean?)
		if open == menuOpen and not instant then
			return
		end
		menuOpen = open
		if compactMenu then
			menu.Size = if open then menuSizes.open else menuSizes.shut
		end
		placeItems(open, instant)
		updateToggleBadge()
	end
	toggle.button.Activated:Connect(function()
		setMenuOpen(not menuOpen)
	end)
	-- a tap on one of the five opens its panel (which hides the HUD on touch); the row folds away behind it
	for _, item in menuItems do
		menuButtons[item.name].button.Activated:Connect(function()
			if compactMenu and menuOpen then
				task.delay(0.2, function()
					setMenuOpen(false)
				end)
			end
		end)
	end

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
	-- round 18: grass that follows the plate's rounded top (rebuilt for the compact gauge in setCompact)
	local gaugeGrass = Kit.grassTop(plate, { radius = 16, band = 11, z = 1, fringe = 11 })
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
	-- Round 27: the sky event pill (SkyBanner). Phones: in the top bar row, left of the gauge. Bigger screens: right
	-- of the gauge. It steps aside with the gauge (while digging, under an announcement).
	local skyFrame = cluster("Sky", Vector2.new(174, 52), Vector2.new(1, 0.5))
	local sky = SkyBanner.new(skyFrame)
	local lastSky: SkyBanner.State? = nil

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
		gaugeGrass.band:Destroy()
		if gaugeGrass.fringe then
			gaugeGrass.fringe:Destroy()
		end
		-- phones: a thinner band and shorter blades, so they stay inside the top bar row
		gaugeGrass = Kit.grassTop(plate, { radius = 16, band = if on then 8 else 11, z = 1, fringe = if on then 7 else 11 })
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

	-------------------------------------------------------------------- My Animals (round 20)
	-- Max: "add 'My animals' also so players can equip the best animals and see what animals they have in their
	-- plots". A round green button with a bunny's face and MY ANIMALS under it (the reference's big round Pets
	-- button); its red count is how many animals EQUIP BEST would put out (State.betterAnimals). Phones: left of
	-- Odds, under the stats; bigger screens: on the right, under the daily gift. It opens MyAnimals (buttons.Animals).
	local animals = cluster("Animals", Vector2.new(68, 68), Vector2.new(1, 0))
	local animalsButton = Kit.button({ Name = "AnimalsButton", Swatch = "Green", Size = UDim2.fromScale(1, 1), Corner = 34, Lip = 5, Icon = "icon_animals", IconSize = 54, Studs = false, Parent = animals })
	Kit.text({ Name = "Label", Text = "MY ANIMALS", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, -1), Size = UDim2.fromOffset(150, 22), TextSize = 18, Font = "Display", Stroke = 3, ZIndex = 6, Parent = animals })
	local animalsBadge = Kit.badge(animalsButton.visual, "0", "Red", 28)
	animalsBadge.Visible = false
	buttons.Animals = animalsButton.button

	-------------------------------------------------------------------- Dig (the action button)
	-- Round 17 (2026-12-02; Max: "too round right now, maybe a rectangle would be better and better image
	-- for the shovel"): an orange brick rectangle with a strip of grass along its top like the menu plates, the
	-- job's picture leaning out over its left edge, and the word on the right. Every job of the action button
	-- keeps its colour and its word; the art slot holds the job's picture.
	-- Round 20 (Max's reference shots: "the dig button should be like in the reference image, in the middle and
	-- kinda big with what button the player should press for them to begin digging"): in the hub and at the pit
	-- DIG is big (Theme.Size.digW x digH) in the bottom centre. It reads DIG!, the key to press sits in a dark chip
	-- at its right end (keyboards and gamepads), and its shovel hops now and then like the egg on the reference's
	-- button (measured from Max's video). While digging, at the boulder and while the dig bar runs (setStrike) it is
	-- the compact button at the bottom right, so those screens keep the places Max approved in rounds 15 to 19.
	local DIG_W, DIG_H = Theme.Size.digW, Theme.Size.digH
	local SMALL_W, SMALL_H = Theme.Size.digSmallW, Theme.Size.digSmallH
	local dig = cluster("Dig", Vector2.new(DIG_W, DIG_H), Vector2.new(0.5, 1))
	local digButton = Kit.button({ Name = "DigButton", Swatch = "Orange", Size = UDim2.fromScale(1, 1), Corner = 20, Lip = 8, Studs = true, Parent = dig })
	digButton.content:ClearAllChildren()
	-- round 18: grass that follows the face's rounded top (a straight strip ran past the corners); the art and
	-- the word are above it: content's ZIndex 5 beats the band (3) and the blades (4). Round 20: at 4 the blades
	-- tied with the content and, made later, drew over the shovel's handle (Max spotted it).
	Kit.grassTop(digButton.face, { radius = 20, band = 12, z = 3, fringe = 12 })
	digButton.content.ZIndex = 5
	local actionArt = Kit.image("icon_shovel", { Name = "Art", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 28, 0.5, -2), Size = UDim2.fromOffset(84, 84), ZIndex = 4, Parent = digButton.content })
	local actionText = Kit.text({ Name = "Word", Text = "DIG!", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, -1), Size = UDim2.fromOffset(78, 60), TextSize = 38, Font = "Display", Stroke = 3.5, ZIndex = 5, Parent = digButton.content })
	buttons.Dig = digButton.button
	-- round 14: every press throws a little dirt (non-interactive layer), a shine sweeps the face
	local digFx = Kit.frame({ Name = "Fx", Size = UDim2.fromScale(1, 1), ZIndex = 10, Parent = dig })
	Kit.shine(digButton)
	-- round 15: the pop-up at the pit. A Pop scale on the button (its visual has the Press scale),
	-- a ring that pulses round it while it waits, a key hint for keyboards and gamepads.
	local digPop = Kit.new("UIScale", { Name = "Pop", Parent = digButton.button })
	local digRing = Kit.frame({ Name = "Ring", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), ZIndex = 0, Parent = dig })
	local digRingCorner = Kit.corner(digRing, 20)
	local digRingStroke = Kit.stroke(digRing, 5, Color3.new(1, 1, 1), 1)
	-- round 20: the key to press in a dark chip at the big button's right end (touch screens tap DIG itself)
	local keyChip = Kit.frame({ Name = "Key", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 2), Size = UDim2.fromOffset(46, 46), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 12, Visible = false, Parent = dig })
	Kit.corner(keyChip, 10)
	Kit.stroke(keyChip, 3)
	Kit.gradient(keyChip, Color3.fromRGB(104, 72, 50), Color3.fromRGB(58, 38, 26))
	local keyText = Kit.text({ Name = "Text", Text = "E", TextSize = 30, Font = "Display", Color = Color3.new(1, 1, 1), Stroke = 0, ZIndex = 13, Parent = keyChip })
	keyText.Position = UDim2.fromOffset(0, math.floor(30 * Kit.DisplayLift + 0.5))
	local digNear: boolean? = nil
	local nearIntent = 0
	local digBig = true -- round 20: the big DIG in the bottom centre; false: the compact one at the bottom right
	local guideFocus = false -- round 30: the guide points elsewhere: no hop, no dirt
	local striking = false -- round 20: the dig bar runs (setStrike)
	local touch = true
	local currentAction = "dig"
	local artHome = { x = 28, y = -2, size = 84, rotation = 0 } -- the job picture's resting place (the hop starts here)

	-- round 22c (Max: pressing DIG many times piled the dirt up and lagged): one throw of dirt per 0.25 s, whatever
	-- the tap rate (Motion.burst also caps the clods one layer holds)
	local lastDirt = -1
	local function digPress()
		Kit.sound("dig", 0.95 + math.random() * 0.1)
		if Motion.now() - lastDirt < 0.25 then
			return
		end
		lastDirt = Motion.now()
		-- the dirt flies off the shovel's blade, at the button's lower left
		local h = if digBig then DIG_H else SMALL_H
		Motion.burst(digFx, Vector2.new(artHome.x - artHome.size * 0.18, h * 0.7), { count = 7, spread = 40, up = 300, side = 210, size = 22, life = 0.5, puffs = 1, zIndex = 10 })
	end
	digButton.button.Activated:Connect(digPress)

	-- Round 20: the shovel's hop on the big DIG, measured frame by frame from Max's reference video (the egg on its
	-- TOSS! button, 60 fps): every 2.6 s it rises a third of its height in 0.20 s (Quad Out) while it swings from
	-- leaning left to leaning right and grows 4 %, hangs 0.03 s, drops back in 0.17 s (Quad In), bounces a tenth of
	-- its height (0.07 s up, 0.08 s down) and rests. On landing a pinch of dirt flies. Big DIG and DIG's own job
	-- only; no hop with Reduced Motion.
	local HOP = { period = 2.6, rise = 0.20, hang = 0.03, fall = 0.17, up = 0.07, down = 0.08, height = 0.34, bounce = 0.1, lean = -8, tilt = 10, grow = 0.04 }
	local lastHop = 0
	Motion.idle(actionArt, function(t)
		local s = artHome.size
		local dy, k, rot = 0, 0, 0
		if digBig and currentAction == "dig" and not guideFocus and not Motion.reduced() then
			local u = t % HOP.period
			local a = HOP.rise
			local b = a + HOP.hang
			local c = b + HOP.fall
			local d = c + HOP.up
			local e = d + HOP.down
			if u < a then
				k = Motion.ease(u / a, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				dy = -HOP.height * s * k
			elseif u < b then
				k = 1
				dy = -HOP.height * s
			elseif u < c then
				k = 1 - Motion.ease((u - b) / HOP.fall, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
				dy = -HOP.height * s * k
			elseif u < d then
				dy = -HOP.bounce * s * Motion.ease((u - c) / HOP.up, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			elseif u < e then
				dy = -HOP.bounce * s * (1 - Motion.ease((u - d) / HOP.down, Enum.EasingStyle.Quad, Enum.EasingDirection.In))
			end
			rot = HOP.lean + (HOP.tilt - HOP.lean) * k
			-- the landing: a pinch of dirt off the blade (once a hop)
			if u >= c and lastHop < c and dig.Visible then
				Motion.burst(digFx, Vector2.new(artHome.x - s * 0.2, DIG_H * 0.62), { count = 4, spread = 30, up = 170, side = 120, size = 14, life = 0.35, puffs = 1, zIndex = 10 })
			end
			lastHop = u
		end
		local g = 1 + HOP.grow * k
		actionArt.Position = UDim2.new(0, artHome.x, 0.5, artHome.y + dy)
		actionArt.Rotation = artHome.rotation + rot
		actionArt.Size = UDim2.fromOffset(s * g, s * g)
	end)

	-- The round action button's jobs (round 4): DIG at your dig spot, SMASH at your boulder,
	-- STOP while it smashes by itself, KEEP GOING when the presence pause is close (Q19).
	-- Round 5, the dig (DiveController's labels and colours): DIG while digging down, COAX at a
	-- den (blue), TAP! while the coax ring runs (green), "..." on the ride down.
	-- Round 20: on the big DIG the dig job shows the plain spade (bigArt; it hops) and reads DIG!; the compact button
	-- keeps the spade in its dirt mound (round 18b) and DIG.
	local ACTIONS = {
		dig = { swatch = "Orange", art = "icon_dig", bigArt = "icon_shovel", artSize = 84, rotation = 0, text = "DIG", bigText = "DIG!", size = 38 }, -- round 18: graphic, a spade in a dirt mound
		smash = { swatch = "Orange", art = "icon_hammer", artSize = 72, rotation = 0, text = "SMASH", size = 30 },
		stop = { swatch = "Red", art = nil, text = "STOP", size = 38 },
		keep = { swatch = "Yellow", art = nil, text = "KEEP\nGOING", size = 26 },
		coax = { swatch = "Blue", art = "icon_paw", artSize = 66, rotation = -10, text = "COAX", size = 32 },
		tap = { swatch = "Green", art = nil, text = "TAP!", size = 42 },
		wait = { swatch = "Grey", art = nil, text = "...", size = 42 },
	} :: { [string]: { swatch: string, art: string?, bigArt: string?, artSize: number?, rotation: number?, text: string, bigText: string?, size: number } }
	local shownCoins = -1 -- what the coin card shows (-1: nothing yet, no count-up the first time)
	local countIntent = 0
	-- The job's colour, picture and word, sized for the current button (round 20: big or compact).
	local function setAction(kind: string)
		currentAction = if ACTIONS[kind] then kind else "dig"
		local a = ACTIONS[currentAction]
		local big = digBig
		local w, h = if big then DIG_W else SMALL_W, if big then DIG_H else SMALL_H
		dig.Size = UDim2.fromOffset(w, h)
		Kit.setSwatch(digButton, a.swatch)
		local art = if big and a.bigArt then a.bigArt else a.art
		actionArt.Visible = art ~= nil
		if art then
			Assets.Apply(actionArt, art)
			-- big: the picture is 1.45 times the size, centred 26 units in and raised 10, so it leans out over the
			-- button's left end and top like the reference's egg
			artHome.size = (a.artSize or 84) * (if big then 1.45 else 1)
			artHome.x = if big then 26 else 28
			artHome.y = if big then -10 else -2
			artHome.rotation = a.rotation or 0
			actionArt.Rotation = artHome.rotation
			actionArt.Size = UDim2.fromOffset(artHome.size, artHome.size)
			actionArt.Position = UDim2.new(0, artHome.x, 0.5, artHome.y)
		end
		-- the word: right of the picture (and, on the big button, left of the key chip), or across the whole face;
		-- as big as fits (never under 20 units)
		local text = if big and a.bigText then a.bigText else a.text
		local left = if art then (if big then 88 else 54) else 8
		local right = w - 8 - (if big and not touch then 58 else 0)
		local room = right - left
		local size = math.floor(a.size * (if big then 1.45 else 1))
		local widest = 0
		for line in string.gmatch(text, "[^\n]+") do
			widest = math.max(widest, Kit.textWidth(line, size, "Display"))
		end
		while size > 20 and widest > room do
			size -= 1
			widest = 0
			for line in string.gmatch(text, "[^\n]+") do
				widest = math.max(widest, Kit.textWidth(line, size, "Display"))
			end
		end
		actionText.Text = text
		actionText.TextSize = size
		if big then
			-- centred in its room, nudged down by Luckiest Guy's high-sitting glyphs (Kit.DisplayLift)
			actionText.AnchorPoint = Vector2.new(0.5, 0.5)
			actionText.Position = UDim2.new(0, (left + right) / 2, 0.5, -2 + math.floor(size * Kit.DisplayLift + 0.5))
			actionText.Size = UDim2.fromOffset(room, h - 12)
		else
			actionText.AnchorPoint = if art then Vector2.new(1, 0.5) else Vector2.new(0.5, 0.5)
			actionText.Position = if art then UDim2.new(1, -8, 0.5, -1) else UDim2.new(0.5, 0, 0.5, -1)
			actionText.Size = if art then UDim2.fromOffset(78, 64) else UDim2.fromOffset(w - 12, 70)
		end
	end

	-- "hub", "smash" or "dive": at the boulder the Odds button gives its slot to UPGRADE BOULDER
	-- (SmashHud); while digging (round 5, DiveHud) the menu, the depth gauge, Odds and the gift
	-- step aside for the dig bar, the cage, PULL UP and the hint. Coins and the gear stay.
	-- setOnly (round 7): the first minute shows only what it needs (the vault's "First 60 Seconds":
	-- one HUD element, the DIG button; the coins join after the first catch), on top of the mode.
	local mode = "hub"
	local only: { [string]: boolean }? = nil
	local covered = false
	local function applyVisibility()
		local dive = mode == "dive"
		odds.Visible = mode == "hub"
		menu.Visible = not dive
		depth.Visible = not dive and not covered
		skyFrame.Visible = not dive and not covered and sky.shown()
		daily.Visible = not dive
		animals.Visible = mode == "hub" -- like Odds: at the boulder UPGRADE BOULDER takes the row
		stats.Visible = true
		gear.Visible = true
		-- round 15: in the hub the round button shows at the pit (every device) once setDigNear is used
		dig.Visible = if mode == "hub" and digNear ~= nil then digNear else touch
		keyChip.Visible = mode == "hub" and digNear == true and not touch and digBig
		local show = only
		if show then
			for name, frame in clusters do
				if not show[name] then
					frame.Visible = false
				end
			end
		end
	end
	-- Round 20: where DIG sits. Big: the bottom centre (hub). Compact: left of Roblox's jump button on touch screens
	-- (its default spots: 70 px at (1, -95, 1, -90) on small screens, 120 px at (1, -170, 1, -210) otherwise), the
	-- bottom right corner on mouse screens.
	local lastProfile: Device.Profile? = nil
	local function placeDig()
		local p = lastProfile
		if not p then
			return
		end
		local u = p.hud
		local edge = math.floor(10 * math.max(u, 1))
		if digBig then
			dig.AnchorPoint = Vector2.new(0.5, 1)
			dig.Position = UDim2.new(0.5, 0, 1, -(edge + 8 * u))
		else
			dig.AnchorPoint = Vector2.new(1, 1)
			local small = math.min(p.viewport.X, p.viewport.Y) <= 500
			local jumpRight, jumpBottom, jumpSize = if small then 95 else 170, if small then 90 else 210, if small then 70 else 120
			if p.touch then
				dig.Position = UDim2.new(1, -(jumpRight + 16), 1, -(jumpBottom - jumpSize))
			else
				dig.Position = UDim2.new(1, -edge - 26 * u, 1, -edge - 26 * u)
			end
		end
	end
	-- The big DIG belongs to the hub; digging, the boulder and the dig bar use the compact one. A change while it
	-- shows: it shrinks away (0.10 s Quad In) and pops up at its other place (0.22 s Back Out).
	local spotIntent = 0
	local function updateDigSpot(instant: boolean?)
		local want = mode == "hub" and not striking
		if want == digBig then
			return
		end
		spotIntent += 1
		local mine = spotIntent
		local function swap()
			digBig = want
			setAction(currentAction)
			placeDig()
			applyVisibility()
			hider.placed()
		end
		if instant or Motion.reduced() or not dig.Visible then
			swap()
			digPop.Scale = 1
			return
		end
		Motion.run(function(t)
			if spotIntent ~= mine then
				return true
			end
			if t < 0.1 then
				digPop.Scale = 1 - Motion.ease(t / 0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
				return false
			end
			if digBig ~= want then
				swap()
			end
			local w = math.min((t - 0.1) / 0.22, 1)
			digPop.Scale = Motion.ease(w, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			return w >= 1
		end, dig)
	end
	local function setMode(m: string, instant: boolean?)
		mode = m
		applyVisibility()
		updateDigSpot(instant)
	end
	local function setStrike(on: boolean, instant: boolean?)
		striking = on
		updateDigSpot(instant)
	end
	-- px the big DIG takes at the bottom of the screen (toasts and the dig spot's picker keep above it); 0 otherwise
	local function bottomTaken(): number
		if not digBig or not dig.Visible or dig.AbsoluteSize.Y <= 0 then
			return 0
		end
		local guiBottom = gui.AbsolutePosition.Y + gui.AbsoluteSize.Y
		return guiBottom - dig.AbsolutePosition.Y + 8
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
		if s.sky ~= lastSky then
			lastSky = s.sky
			sky.set(s.sky)
			skyFrame.Visible = depth.Visible and sky.shown()
		end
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
		-- round 23: Lucky Boost's "x2" leads the time line ("x2 12:34"; a badge on the chip's corner touched the hammer
		-- chip beside it)
		boostTime.Text = if s.luckBoostTag then `{s.luckBoostTag} {s.luckBoost or ""}` else (s.luckBoost or "")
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
		local better = s.betterAnimals or 0
		animalsBadge.Visible = better > 0
		local betterText = animalsBadge:FindFirstChildWhichIsA("TextLabel")
		if betterText then
			betterText.Text = tostring(better)
		end
		lastState = s
		updateToggleBadge()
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
			-- round 17: a rounded rectangle growing out of the rectangular button
			digRing.Size = UDim2.new(1, 44 * e, 1, 44 * e)
			digRingCorner.CornerRadius = UDim.new(0, 20 + 12 * e)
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
			-- round 27: the sky pill left of the gauge in the same row, 8 px from it and as wide as the room there
			-- (142 px on the iPhone 7 between Roblox's own buttons and the gauge: 168 units)
			local skyFit = math.min(u, (rowH - 2) / 56)
			local depthPx = depth.Size.X.Offset * skyFit
			local skyRoom = (if topRow then topRow.AbsoluteSize.X else gui.AbsoluteSize.X - 340) / 2 - depthPx / 2 - 8 - 2
			local skyScale = skyFrame:FindFirstChild("Fit")
			if skyScale and skyScale:IsA("UIScale") then
				skyScale.Scale = skyFit
			end
			skyFrame.Parent = row
			skyFrame.AnchorPoint = Vector2.new(1, 0.5)
			skyFrame.Position = if topRow then UDim2.new(0.5, -(depthPx / 2 + 8), 0.5, 0) else UDim2.new(0.5, -(depthPx / 2 + 8), 0, edge + 28 * u)
			sky.shape(false, math.max(140, skyRoom / skyFit))
			local cell = 76
			grid.CellSize = UDim2.fromOffset(cell, cell)
			grid.CellPadding = UDim2.fromOffset(MENU_GAP, 12)
			grid.FillDirectionMaxCells = MENU_COUNT
			-- round 19: MENU first and the row beside it; folded, the cluster is MENU alone
			compactMenu = true
			toggle.button.Visible = true
			toggle.button.Size = UDim2.fromOffset(cell, cell)
			toggle.button.Position = UDim2.new()
			-- the slot starts at MENU's right edge, with room above, below and right for badges, tags and labels
			local rowW = MENU_COUNT * cell + (MENU_COUNT - 1) * MENU_GAP
			local slack = 34
			slot.Position = UDim2.fromOffset(cell, -slack)
			slot.Size = UDim2.fromOffset(MENU_GAP + rowW + slack, cell + 2 * slack)
			items.Position = UDim2.fromOffset(MENU_GAP, slack)
			items.Size = UDim2.fromOffset(rowW, cell)
			menuSizes.open = UDim2.fromOffset((MENU_COUNT + 1) * cell + MENU_COUNT * MENU_GAP, cell)
			menuSizes.shut = UDim2.fromOffset(cell, cell)
			menu.Size = if menuOpen then menuSizes.open else menuSizes.shut
			menu.Position = UDim2.fromOffset(edge + 4 * u, top + 4 * u)
			placeItems(menuOpen, true)
			stats.AnchorPoint = Vector2.new(1, 0)
			stats.Position = UDim2.new(1, -edge, 0, top)
			odds.AnchorPoint = Vector2.new(1, 0)
			odds.Position = UDim2.new(1, -edge, 0, top + (122 + 14) * u)
			-- round 20: MY ANIMALS left of Odds, level with it (its label hangs under it, inside the stats' width)
			animals.AnchorPoint = Vector2.new(1, 0)
			animals.Position = UDim2.new(1, -edge - (124 + 16) * u, 0, top + (122 + 12) * u)
		else
			depth.Parent = gui
			gear.Parent = gui
			daily.Parent = gui
			depth.AnchorPoint = Vector2.new(0.5, 0)
			gear.AnchorPoint = Vector2.new(1, 0)
			daily.AnchorPoint = Vector2.new(1, 0)
			depth.Position = UDim2.new(0.5, 0, 0, top)
			gear.Position = UDim2.new(1, -edge, 0, top)
			-- round 27: the sky pill right of the gauge and level with it, with the event's name when the room up to
			-- the gear allows (under the gauge it lay on the tablets' menu row: found by the round's HUD check)
			local skyRoom = (gui.AbsoluteSize.X / 2 - edge - 64 * u - DEPTH_W * u / 2 - 20) / u
			skyFrame.Parent = gui
			skyFrame.AnchorPoint = Vector2.new(0, 0.5)
			skyFrame.Position = UDim2.new(0.5, DEPTH_W * u / 2 + 10, 0, top + 46 * u)
			sky.shape(skyRoom >= 240, math.max(140, skyRoom))
			-- the daily gift under the Odds button on the right (centred under its 124 units)
			daily.Position = UDim2.new(1, -edge - 30 * u, 0.42, (32 + 14) * u)
			-- round 20: MY ANIMALS under the gift, centred under Odds' 124 units like the gift
			animals.AnchorPoint = Vector2.new(1, 0)
			animals.Position = UDim2.new(1, -edge - 28 * u, 0.42, (32 + 14 + 64 + 20) * u)
			-- the coin art hangs 24 units past the card's left edge
			stats.AnchorPoint = Vector2.zero
			stats.Position = UDim2.fromOffset(edge + 10 * u, top)
			-- The menu starts under the stats. Touch screens: one row of four buttons, so the
			-- bottom left stays free for the thumb's move stick (it rests about 230 px from
			-- the bottom-left corner on tablets; a column ran into it on the iPad capture).
			-- Mouse screens: a column when it fits, else a 2 x 2 grid.
			local menuTop = top + (122 + 16) * u
			-- round 19: no MENU button here; every button out
			compactMenu = false
			toggle.button.Visible = false
			slot.Position = UDim2.new()
			slot.Size = UDim2.fromScale(1, 1)
			items.Position = UDim2.new()
			items.Size = UDim2.fromScale(1, 1)
			placeItems(true, true)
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
		-- round 20: DIG big in the bottom centre in the hub, compact by Roblox's jump button otherwise (placeDig)
		touch = p.touch
		lastProfile = p
		setAction(currentAction)
		placeDig()
		applyVisibility()
		keyText.Text = if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then "X" else "E"
		updateToggleBadge()
		hider.placed()
	end

	-- round 13, part 2: where rewards fly to (Reveal's collect flight bumps the icon and the value)
	-- round 23: the luck chip too (the free Lucky Boost's clover flies to it)
	local targets = { coins = { icon = coinIcon, value = coinsLabel }, luck = { icon = luckChip:FindFirstChild("Icon") :: GuiObject, value = luckLabel } }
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
	return { gui = gui, clusters = clusters, set = set, layout = layout, buttons = buttons, setAction = setAction, setMode = setMode, setOnly = setOnly, coverGauge = coverGauge, sky = sky, targets = targets, pressFx = pressFx, setDigNear = setDigNear, setHidden = function(on: boolean)
		hider.set(on)
	end, setMenuOpen = setMenuOpen, menuOpen = function(): boolean
		return menuOpen
	end, setStrike = setStrike, bottomTaken = bottomTaken, keys = { Dig = keyChip }, setGuideFocus = function(on: boolean)
		guideFocus = on
	end }
end

return Hud
