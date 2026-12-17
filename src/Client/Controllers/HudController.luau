--!strict
-- Dig for Animals: HudController (client, greybox)
-- Install: StarterPlayerScripts/Client/Controllers/HudController (ModuleScript)
--
-- Renders server-owned state only (player attributes and server replies):
-- coins, income, burrow, the Dig Power bar (how close the next layer is), the
-- reveal card, the odds panel and the column of panel buttons.
-- The odds control is a button with the WORD "Odds" - a bare (i) icon is not
-- enough under the paid random item rules. The odds panel has a tab per snack
-- and shows the luck the server used (shovel x snack, the cap); its tile shows
-- the luck as "x1.05" once a shovel adds some.
-- Status: run in Studio (Phases 1-3; on screen 2026-11-26: the Q18 Dig bar, the odds luck rows and tile, "1 in N", banners, the reveal card and prompts). Not seen: the capped-luck line, "All 7 layers open!", the closed-layer odds headers, the Hidden Lake to Magma Core odds rows (with the Secret row), the welcome-back banner.
-- Fixes of 2026-11-26, run in Studio that evening: the banner above the reveal card (z-order seen in a local mock-up; the real cage-full moment only logged), the portrait shown 0.13 s after the card once loaded (timing log, not watched frame by frame), the outline on the Secret odds row (seen).

local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("LihFolk")
local GameShared = ReplicatedStorage:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local Odds = require(Shared:WaitForChild("Odds"))
local GameConfig = require(GameShared:WaitForChild("GameConfig")) :: any
local IncomeMath = require(GameShared:WaitForChild("Pure"):WaitForChild("IncomeMath"))
local RollMath = require(GameShared:WaitForChild("Pure"):WaitForChild("RollMath"))
local Ui = require(script.Parent.Ui)
local Juice = require(script.Parent.Juice)
local Sfx = require(script.Parent.Sfx)
local AnimalModels = require(script.Parent.AnimalModels)
local ArtConfig = require(GameShared:WaitForChild("ArtConfig")) :: any
local World = require(script.Parent.World) -- the biome rows (S1: GameConfig.Layers is gone)

local HudController = {}

local player = Players.LocalPlayer
local gui: ScreenGui
local promptLabel: TextLabel? = nil
local bannerLabel: TextLabel? = nil
local card: Frame? = nil
local cardName: TextLabel? = nil
local cardRarity: TextLabel? = nil
local cardNote: TextLabel? = nil
local oddsPanel: Frame? = nil
local openOddsWith: ((string?, string?) -> ())? = nil
local oddsList: ScrollingFrame? = nil
local oddsTitle: TextLabel? = nil
local oddsSnack: string? = nil -- the snack tab shown; nil = the equipped one
local oddsPreview: string? = nil -- a paid boost's preview (Lucky Hour): the odds as they would be once bought
-- Round 25 (G28): OddsScreens hands these in once the GUI chat's styled Odds panel and rare catch announcement are
-- built. nil (they could not be built): the greybox panel and banner below stay.
local styledOdds: { toggle: () -> (), open: (string?, string?) -> (), refresh: () -> () }? = nil
local styledRare: ((any) -> ())? = nil
-- S3 (2026-12-07): the styled HUD (HudScreen) takes over the greybox stats, button columns, Dig Power bar, banner
-- and float. AddButton still makes the greybox tile (hidden) and keeps its handler by name, so the styled HUD's
-- buttons press the same handlers (HudController.Press).
type StyledHooks = { banner: ((string, Color3?, number?) -> ())?, float: ((string) -> ())? }
local styled: StyledHooks? = nil
local pressHandlers: { [string]: () -> () } = {}
local buttonColumn: Frame? = nil
local buttonColumn2: Frame? = nil -- right of the first, for what the first has no room for (the Index)
local buttonCount = 0
local floatLabel: TextLabel? = nil
local portrait: ViewportFrame? = nil
local portraitCamera: Camera? = nil
local portraitModel: BasePart? = nil
local digBarFrame: Frame? = nil

local DARK = Color3.fromRGB(20, 30, 45)
local MUTATIONS = IncomeMath.byId(GameConfig.Mutations)
local SIZES = IncomeMath.byId(GameConfig.Sizes)

local function attr(name: string, default: any): any
	local value = player:GetAttribute(name)
	return if value == nil then default else value
end

-- WCAG relative luminance and contrast ratio (1 to 21), for text colours against a panel.
local function luminance(c: Color3): number
	local function channel(v: number): number
		return if v <= 0.03928 then v / 12.92 else ((v + 0.055) / 1.055) ^ 2.4
	end
	return 0.2126 * channel(c.R) + 0.7152 * channel(c.G) + 0.0722 * channel(c.B)
end

local function contrast(a: Color3, b: Color3): number
	local la, lb = luminance(a), luminance(b)
	return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05)
end

-- "Golden Big Mole": mutation, then size, then the animal.
function HudController.DisplayName(species: string, mutation: string?, size: string?): string
	local animal = GameConfig.Animals[species]
	local parts = {}
	local m = mutation and MUTATIONS[mutation]
	local z = size and SIZES[size]
	if m and m.name ~= "" then
		table.insert(parts, m.name)
	end
	if z and z.name ~= "" then
		table.insert(parts, z.name)
	end
	table.insert(parts, if animal then animal.name else species)
	return table.concat(parts, " ")
end

-- Coins per second this animal earns for this player (rebirth multiplier included).
function HudController.Income(species: string, mutation: string?, size: string?): number
	local animal = GameConfig.Animals[species]
	local base = if animal then IncomeMath.income(animal, { M = mutation, S = size }, MUTATIONS, SIZES, GameConfig.Economy.traitIncomeCap) else 0
	local pass = if attr("Pass_DoubleCoins", false) == true then GameConfig.Passes.DoubleCoins.incomeMultiplier else 1 -- S5
	return base * attr("CoinMultiplier", 1) * pass
end

-- Where the luck without a snack comes from, for the odds panels: your shovel, and a running Lucky Hour when the server's
-- number is more than the shovel's own (those are the only luck sources: Main and LuckyHourService's AddLuckSource).
function HudController.LuckFrom(baseLuck: number): string
	local shovel = GameConfig.Shovels[math.clamp(attr("ShovelTier", 1), 1, #GameConfig.Shovels)]
	return if baseLuck > shovel.luck * 1.001 then "shovel and Lucky Hour" else "shovel"
end

-- One short line at the bottom of the screen, or nothing.
-- Opens the Odds panel; `previewName` ("LuckyHour") shows the odds as a purchase would make them, `snackId` a snack's
-- own odds (the Rainbow Cake's).
function HudController.OpenOdds(previewName: string?, snackId: string?)
	if openOddsWith then
		openOddsWith(previewName, snackId)
	end
end

-- The styled Odds panel takes over the Odds button, HudController.OpenOdds and the live refresh.
function HudController.SetStyledOdds(hooks: { toggle: () -> (), open: (string?, string?) -> (), refresh: () -> () })
	styledOdds = hooks
	if oddsPanel then
		oddsPanel.Visible = false
	end
end

-- The styled announcement takes over Den.RareCatch (the data is checked before it is handed on).
function HudController.SetRareCatch(show: (any) -> ())
	styledRare = show
end

-- S3: the styled HUD takes over (see `styled` above). The greybox pieces it replaces are hidden; their code keeps
-- running, so GameConfig.Gui.styledHud = false brings them back.
-- A hook left out (no toasts) keeps that greybox piece.
function HudController.SetStyled(hooks: StyledHooks)
	styled = hooks
	if gui then
		local hide = { "Stats", "Buttons", "Buttons2", "DigBar" }
		if hooks.banner then
			table.insert(hide, "Banner")
		end
		if hooks.float then
			table.insert(hide, "Float")
		end
		for _, name in hide do
			local item = gui:FindFirstChild(name)
			if item and item:IsA("GuiObject") then
				item.Visible = false
			end
		end
	end
end

function HudController.Styled(): boolean
	return styled ~= nil
end

-- Presses a menu button by the name AddButton was given ("Shop", "Rebirth", "Odds", "Index"). False: no such button.
function HudController.Press(name: string): boolean
	local handler = pressHandlers[name]
	if not handler then
		return false
	end
	task.spawn(handler)
	return true
end

-- S3: the prompt line keeps above the styled HUD's big DIG (px it takes at the bottom; 0: its usual place).
function HudController.SetPromptLift(px: number)
	local label = promptLabel
	if not label then
		return
	end
	if px > 0 then
		label.Position = UDim2.new(0.5, 0, 1, -(px + 6))
	else
		label.Position = UDim2.fromScale(0.5, 0.88)
	end
end

function HudController.SetPrompt(text: string?)
	if promptLabel then
		promptLabel.Text = text or ""
		promptLabel.Visible = text ~= nil and text ~= ""
	end
end

-- A big line near the top for a moment (layer names, "3 animals!").
function HudController.Banner(text: string, color: Color3?, seconds: number?)
	local hooks = styled
	local banner = hooks and hooks.banner
	if banner then
		banner(text, color, seconds)
		return
	end
	local label = bannerLabel
	if not label then
		return
	end
	label.Text = text
	label.TextColor3 = color or Color3.new(1, 1, 1)
	label.Visible = true
	task.delay(seconds or 1.8, function()
		if label.Text == text then
			label.Visible = false
		end
	end)
end

-- A small rising number near the action button ("+3 Dig Power").
function HudController.Float(text: string)
	local hooks = styled
	local float = hooks and hooks.float
	if float then
		float(text)
		return
	end
	local label = floatLabel
	if not label then
		return
	end
	label.Text = text
	label.Visible = true
	label.Position = UDim2.fromScale(0.86, 0.43)
	local stamp = text .. tostring(os.clock())
	label:SetAttribute("Stamp", stamp)
	task.delay(0.6, function()
		if label:GetAttribute("Stamp") == stamp then
			label.Visible = false
		end
	end)
end

-- Adds a square tile to the column under the stats (Odds, Shop, Rebirth...). icon is a Ui.icon kind
-- ("shovel") or a short piece of text ("%"); the name sits under it.
-- second: put it in the second column (right of the first; three buttons fill the first on a short screen).
function HudController.AddButton(text: string, color: Color3, onPress: () -> (), icon: string?, second: boolean?): TextButton
	assert(buttonColumn and buttonColumn2, "HudController.Start must run first")
	buttonCount += 1
	local button = Ui.button({
		Name = `{text}Button`,
		Size = UDim2.fromScale(1, 1),
		SizeConstraint = Enum.SizeConstraint.RelativeXX,
		LayoutOrder = buttonCount,
		Text = "",
		BackgroundColor3 = color,
	}, if second then buttonColumn2 else buttonColumn)
	Ui.corner(button, 0.22)
	if icon == "shovel" or icon == "coin" or icon == "burrow" then
		Ui.icon(icon, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.06), Size = UDim2.fromScale(0.62, 0.62) }, button)
	else
		Ui.label({ Name = "Icon", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.04), Size = UDim2.fromScale(0.8, 0.64), Text = icon or text:sub(1, 1) }, button)
	end
	Ui.label({ AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 0.97), Size = UDim2.fromScale(0.94, 0.3), Text = text }, button)
	button.Activated:Connect(onPress)
	pressHandlers[text] = onPress
	return button
end

-- The reveal card for one animal.
function HudController.Reveal(animal: { [string]: any }, note: string?)
	local frame, nameLabel, rarityLabel, noteLabel = card, cardName, cardRarity, cardNote
	if not frame or not nameLabel or not rarityLabel or not noteLabel or not GameConfig.Animals[animal.species] then
		return
	end
	local rarity = GameConfig.Rarities[animal.rarity]
	local text = HudController.DisplayName(animal.species, animal.mutation, animal.size)
	nameLabel.Text = text
	-- Rolled Rare-or-rarer animals show the chance they had ("1 in 13"), the same number as their Odds row.
	local rankOf = table.find(GameConfig.RarityOrder, animal.rarity) or 1
	local fromRank = GameConfig.Luck.revealFromRank or 0
	local chance = if type(animal.p) == "number" and fromRank > 0 and rankOf >= fromRank then `    {Odds.OneIn(animal.p)}` else ""
	if type(animal.chance) == "number" and GameConfig.Roll.mode == "rarestFirst" then
		-- D3: every catch shows the animal's "1 in N" and the tag it earned
		chance = `    {RollMath.oneIn(animal.chance)}{if animal.tag then "  " .. animal.tag else ""}`
	end
	rarityLabel.Text = `{animal.rarity}    +{Ui.number(HudController.Income(animal.species, animal.mutation, animal.size))}/s{chance}`
	rarityLabel.TextColor3 = Color3.new(1, 1, 1) -- the card itself carries the rarity colour
	noteLabel.Text = note or ""
	-- A spinning 3D portrait beside the card, when this animal has a model.
	local view, cam = portrait, portraitCamera
	if view and cam then
		if portraitModel then
			portraitModel:Destroy()
			portraitModel = nil
		end
		local model = AnimalModels.make(animal.species, animal.mutation, animal.size)
		view.Visible = model ~= nil
		if model then
			model.CFrame = AnimalModels.facing(Vector3.new(0, 0, -1))
			model.Parent = view
			portraitModel = model
			local reach = math.max(model.Size.X, model.Size.Y, model.Size.Z)
			cam.CFrame = CFrame.lookAt(Vector3.new(reach * 0.7, reach * 0.45, -reach * 2.5), Vector3.zero)
			-- The tinted square shows at once; the animal appears when its mesh and textures have loaded and it has
			-- drawn a few frames, instead of popping in empty, then grey, then coloured. PreloadAsync yields, so it
			-- runs in its own task (Reveal is called from the dive's tap task).
			view.ImageTransparency = 1
			task.spawn(function()
				local content: { Instance } = model:GetDescendants()
				table.insert(content, model)
				pcall(function()
					ContentProvider:PreloadAsync(content)
				end)
				for _ = 1, ArtConfig.Animals.portraitWarmFrames do
					RunService.RenderStepped:Wait()
				end
				if portraitModel == model then
					view.ImageTransparency = 0
				end
			end)
		end
	end
	-- Rarer animals get a card in their rarity colour with a glowing edge.
	local rank = table.find(GameConfig.RarityOrder, animal.rarity) or 1
	local tint = if rarity then Ui.rgb(rarity.color) else Color3.new(1, 1, 1)
	-- Candy look: the whole card is a slab in the rarity colour (Secret stays near-black) with an ink outline that
	-- thickens with rarity; the portrait sits on a lighter tint of the same colour.
	frame.BackgroundColor3 = tint
	local stroke = frame:FindFirstChildOfClass("UIStroke")
	if stroke then
		stroke.Thickness = 3 + math.floor(rank / 2)
	end
	if portrait then
		portrait.BackgroundColor3 = tint:Lerp(Color3.new(1, 1, 1), 0.45)
		local viewStroke = portrait:FindFirstChildOfClass("UIStroke")
		if viewStroke then
			viewStroke.Thickness = 3 + math.floor(rank / 2)
		end
	end
	frame.Visible = true
	Juice.pop(frame)
	if rank >= 3 then
		Juice.flash(tint, 0.3)
		Sfx.play("RareReveal")
	end
	task.delay(2, function()
		if nameLabel.Text == text then
			frame.Visible = false
		end
	end)
end

---------------------------------------------------------------------------
-- Odds panel (same numbers the server rolls)
---------------------------------------------------------------------------

local function renderOdds()
	local styledNow = styledOdds
	if styledNow then
		styledNow.refresh() -- the styled panel asks the server again if it is open
		return
	end
	local panel, list, title = oddsPanel, oddsList, oddsTitle
	if not panel or not list or not title or not panel.Visible then
		return
	end
	local result = Net.Request("Den.GetOdds", oddsSnack or attr("Snack", GameConfig.SnackOrder[1]), oddsPreview)
	for _, child in list:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	if not result.ok then
		title.Text = "Odds are loading..."
		return
	end
	local odds = result.data
	local L = GameConfig.Luck
	title.Text = `Den odds  -  {odds.snackName}  -  Luck x{Ui.luck(odds.luck)}{if odds.preview then "  WITH LUCKY HOUR (not bought yet)" elseif odds.paidLuckActive then " (includes paid boosts)" else ""}`
	local order = 0
	local white = Color3.new(1, 1, 1)
	local O = ArtConfig.Odds
	local function row(text: string, color: Color3, bold: boolean)
		order += 1
		local label = Ui.label({
			Size = UDim2.new(1, -8, 0, 24),
			LayoutOrder = order,
			Text = text,
			TextColor3 = color,
			TextScaled = false,
			TextSize = if bold then 17 else 15,
			Font = if bold then Enum.Font.GothamBold else Enum.Font.Gotham,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextStrokeTransparency = 1,
		}, list)
		-- A rarity colour too dark for the panel (Secret, 30,30,30: about 1:1) gets a light outline.
		if contrast(color, DARK) < O.minContrast then
			Ui.make("UIStroke", { Color = Ui.rgb(O.darkRowStroke.color), Thickness = O.darkRowStroke.thickness, ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual }, label)
		end
	end
	if not odds.allowed and odds.restrictedNote then
		row(odds.restrictedNote, Color3.fromRGB(255, 200, 120), true)
	end
	-- The luck the server used, and where it comes from (the shovel is today's only permanent source).
	local D3 = odds.roll -- set while the rarest-first roll is on (GameConfig.Roll.mode): no luck cap
	local tail = if D3 then "" elseif odds.capped then `  (capped at x{L.cap})` else `  (most possible x{L.cap})`
	local breakdown = if odds.snackLuck > 1
		then `Luck x{Ui.luck(odds.luck)} = {HudController.LuckFrom(odds.baseLuck)} x{Ui.luck(odds.baseLuck)} x {odds.snackName} x{Ui.luck(odds.snackLuck)}`
		else `Luck x{Ui.luck(odds.luck)} from your {HudController.LuckFrom(odds.baseLuck)}`
	row(breakdown .. tail, Color3.fromRGB(150, 235, 150), true)
	-- Short rows: each one is a single line, so long sentences are split rather than cut off on a phone.
	if D3 then
		local from = GameConfig.Roll.luckyFrom
		if from then
			-- the commons rule (Max, 2026-12-08): luck divides only Roll.luckyFrom and rarer
			row(`Every animal has its own 1 in N. Luck divides it for {from} and rarer.`, Color3.fromRGB(200, 200, 200), false)
			row(`Animals below {from} always keep their own 1 in N.`, Color3.fromRGB(200, 200, 200), false)
		else
			row("Every animal has its own 1 in N. Luck divides that N.", Color3.fromRGB(200, 200, 200), false)
		end
		row("The rarest animal is tried first. The first one caught is yours.", Color3.fromRGB(200, 200, 200), false)
		row(`Deeper in a biome is luckier: x{Ui.luck(D3.perLevel)} luck for every level you pass; each biome starts at x1.`, Color3.fromRGB(200, 200, 200), false)
		row("The chances below are at the top of each biome.", Color3.fromRGB(200, 200, 200), false)
		if D3.pity and D3.pity.enabled then
			row(`Pity: after {Ui.luck(D3.pity.startAt)}x the usual tries without a biome's rarest,`, Color3.fromRGB(200, 200, 200), false)
			row(`its chance grows, up to x{Ui.luck(D3.pity.max)}. Nothing is ever certain.`, Color3.fromRGB(200, 200, 200), false)
		end
	elseif L.ranked then
		row("Luck makes the rarest animal in each layer up to that many times as likely.", Color3.fromRGB(200, 200, 200), false)
		row("Rarer animals get more of the boost. Nothing is ever certain.", Color3.fromRGB(200, 200, 200), false)
	else
		row("Luck makes every animal above Common likelier. Nothing is ever certain.", Color3.fromRGB(200, 200, 200), false)
	end
	row("Dens are rolled when they appear on your dive.", Color3.fromRGB(200, 200, 200), false)
	row("Your very first dive has two set animals.", Color3.fromRGB(200, 200, 200), false)
	local open = attr("OpenLayer", 1)
	for _, layer in odds.layers do
		local index = 1
		for i, def in World.rows() do
			if def.id == layer.id then
				index = i
			end
		end
		local need = World.rows()[index].powerRequired
		row(if index > open and need then `{layer.name}  (opens at {Ui.number(need)} Dig Power)` else layer.name, white, true)
		if D3 and layer.entryLuck then
			row(`   Depth luck x{Ui.luck(layer.entryLuck)} at its top, x{Ui.luck(layer.bottomLuck)} at its bottom`, Color3.fromRGB(150, 235, 150), false)
		end
		for _, entry in layer.rows do
			local rarity = GameConfig.Rarities[entry.tier]
			local text = if D3 and entry.base
				then `   {entry.name}  -  {entry.tier}  -  {entry.base}  -  for you {entry.oneIn}`
				else `   {entry.name}  -  {entry.tier}  -  {entry.text}  ({entry.oneIn})`
			row(text, if rarity then Ui.rgb(rarity.color) else white, false)
		end
		if D3 and layer.pity and layer.pity.mult > 1 then
			row(`   Pity on: {layer.pity.name} is x{Ui.luck(layer.pity.mult)} as likely until you catch one`, Color3.fromRGB(255, 220, 90), false)
		end
	end
	local function luckyAny(list: { any }): boolean
		for _, entry in list do
			if entry.lucky then
				return true
			end
		end
		return false
	end
	if #odds.mutations > 1 then
		row(if luckyAny(GameConfig.Mutations) and not D3 then "Mutation (every layer; luck raises the rarer ones)" else "Mutation (every layer; luck does not change these)", white, true)
		for _, entry in odds.mutations do
			row(`   {if entry.id == "None" then "No mutation" else entry.id}  -  {entry.text}  ({entry.oneIn})`, white, false)
		end
	end
	if #odds.sizes > 1 then
		row(if luckyAny(GameConfig.Sizes) and not D3 then "Size (every layer; luck raises the rarer ones)" else "Size (every layer; luck does not change these)", white, true)
		for _, entry in odds.sizes do
			row(`   {entry.id}  -  {entry.text}  ({entry.oneIn})`, white, false)
		end
	end
	row(odds.disclaimer, Color3.fromRGB(200, 200, 200), false)
	list.CanvasSize = UDim2.new(0, 0, 0, order * 26 + 8)
end

function HudController.Start()
	gui = Ui.screen("Hud", 1)

	-- Council review (2026-11-25): five lines of small text were too dense for a phone, so only coins, the rate and
	-- the burrow show. Candy look (style study): no box; an icon and a big outlined number in the stat's colour.
	local stats = Ui.make("Frame", { Name = "Stats", Position = UDim2.fromScale(0.015, 0.15), Size = UDim2.fromScale(0.26, 0.18), BackgroundTransparency = 1 }, gui)
	local function statLine(y: number, height: number, icon: string?, color: Color3): TextLabel
		local line = Ui.make("Frame", { Position = UDim2.fromScale(0, y), Size = UDim2.fromScale(1, height), BackgroundTransparency = 1 }, stats)
		Ui.make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0.03, 0) }, line)
		local slot = { Size = UDim2.fromScale(1, 1), SizeConstraint = Enum.SizeConstraint.RelativeYY, LayoutOrder = 1 }
		if icon then
			Ui.icon(icon, slot, line)
		else
			slot.BackgroundTransparency = 1
			Ui.make("Frame", slot, line) -- keeps the number in line with the rows that have an icon
		end
		return Ui.label({ Size = UDim2.fromScale(0.78, 1), LayoutOrder = 2, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = color }, line)
	end
	local coins = statLine(0, 0.42, "coin", Color3.fromRGB(255, 220, 90))
	local income = statLine(0.43, 0.22, nil, Color3.fromRGB(150, 245, 130))
	local burrow = statLine(0.68, 0.32, "burrow", Color3.new(1, 1, 1))

	local function refresh()
		local multiplier = attr("CoinMultiplier", 1)
		coins.Text = Ui.number(attr("Coins", 0))
		income.Text = `+{Ui.number(attr("IncomePerSecond", 0))} / s{if multiplier > 1 then `   x{Ui.number(multiplier)}` else ""}`
		burrow.Text = `{attr("BurrowCount", 0)} / {attr("BurrowCapacity", 0)}`
	end
	for _, name in { "Coins", "IncomePerSecond", "BurrowCount", "BurrowCapacity", "CoinMultiplier" } do
		player:GetAttributeChangedSignal(name):Connect(refresh)
	end
	refresh()

	-- The Dig Power bar (decision Q18: Dig Power is the only way deeper): how close the next layer is.
	-- DiveController shows it while the player is not diving.
	local digBar = Ui.make("Frame", { Name = "DigBar", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.015), Size = UDim2.fromScale(0.36, 0.07), BackgroundColor3 = DARK, BackgroundTransparency = 0, Visible = false }, gui)
	Ui.corner(digBar, 0.25)
	Ui.outline(digBar, 3)
	Ui.gloss(digBar)
	local digBack = Ui.make("Frame", { Position = UDim2.fromScale(0.03, 0.52), Size = UDim2.fromScale(0.94, 0.34), BackgroundColor3 = Color3.fromRGB(28, 22, 34), BorderSizePixel = 0 }, digBar)
	Ui.corner(digBack, 0.5)
	Ui.outline(digBack, 2)
	local digFill = Ui.make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.fromRGB(255, 205, 90), BorderSizePixel = 0 }, digBack)
	Ui.corner(digFill, 0.5)
	local digLabel = Ui.label({ Position = UDim2.fromScale(0.03, 0.05), Size = UDim2.fromScale(0.68, 0.44), TextXAlignment = Enum.TextXAlignment.Left }, digBar)
	Ui.label({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(0.97, 0.08), Size = UDim2.fromScale(0.27, 0.38), TextXAlignment = Enum.TextXAlignment.Right, Text = "Dig Power", TextColor3 = Color3.fromRGB(200, 200, 255) }, digBar)
	digBarFrame = digBar
	local function refreshDig()
		local layers = World.rows()
		local open = attr("OpenLayer", 1)
		local power = attr("DigPower", 0)
		local nextLayer = layers[open + 1]
		if nextLayer and nextLayer.powerRequired then
			local from = layers[open].powerRequired or 0
			local share = math.clamp((power - from) / math.max(nextLayer.powerRequired - from, 1), 0, 1)
			local style = ArtConfig.Layers[nextLayer.id]
			digFill.Size = UDim2.fromScale(share, 1)
			digFill.BackgroundColor3 = Ui.rgb(if style then style.shades[1] else nextLayer.color)
			digLabel.Text = `{nextLayer.name}  {Ui.number(power)} / {Ui.number(nextLayer.powerRequired)}`
		else
			digFill.Size = UDim2.fromScale(1, 1)
			digFill.BackgroundColor3 = Color3.fromRGB(255, 205, 90)
			digLabel.Text = `All {#layers} layers open!`
		end
	end
	for _, name in { "DigPower", "OpenLayer" } do
		player:GetAttributeChangedSignal(name):Connect(refreshDig)
	end
	refreshDig()

	buttonColumn = Ui.make("Frame", { Name = "Buttons", Position = UDim2.fromScale(0.015, 0.36), Size = UDim2.fromScale(0.07, 0.5), BackgroundTransparency = 1 }, gui)
	Ui.make("UISizeConstraint", { MinSize = Vector2.new(58, 0) }, buttonColumn)
	Ui.make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8) }, buttonColumn)
	-- The second column follows the first (its place and size in pixels, the minimum width included).
	do
		local first = buttonColumn :: Frame
		local column2 = Ui.make("Frame", { Name = "Buttons2", BackgroundTransparency = 1 }, gui)
		Ui.make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8) }, column2)
		buttonColumn2 = column2
		local function place()
			local origin = gui.AbsolutePosition
			column2.Position = UDim2.fromOffset(first.AbsolutePosition.X - origin.X + first.AbsoluteSize.X + 8, first.AbsolutePosition.Y - origin.Y)
			column2.Size = UDim2.fromOffset(first.AbsoluteSize.X, first.AbsoluteSize.Y)
		end
		first:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
		first:GetPropertyChangedSignal("AbsolutePosition"):Connect(place)
		place()
	end
	floatLabel = Ui.label({ Name = "Float", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromScale(0.2, 0.05), TextColor3 = Color3.fromRGB(200, 200, 255), Visible = false }, gui)

	promptLabel = Ui.label({ Name = "Prompt", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 0.88), Size = UDim2.fromScale(0.56, 0.06), Visible = false }, gui)
	-- ZIndex 2: drawn over the reveal card and its portrait, which are created later at the default ZIndex (bug 14).
	-- 2026-12-05: 128 px down, below the top row (the dig power bar and the MY ANIMALS button own the top centre; at
	-- 10 % of the screen the text drew under MY ANIMALS). S3 replaces this greybox with the GUI chat's Toasts.
	bannerLabel = Ui.label({ Name = "Banner", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 128), Size = UDim2.fromScale(0.6, 0.08), Visible = false, ZIndex = 2 }, gui)

	local frame = Ui.make("Frame", {
		Name = "Reveal",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.43, 0.2), -- left of centre: the card and its portrait are centred as a pair, clear of the right-hand buttons
		Size = UDim2.fromScale(0.34, 0.19),
		BackgroundColor3 = DARK,
		BackgroundTransparency = 0,
		Visible = false,
	}, gui)
	Ui.corner(frame, 0.12)
	Ui.outline(frame, 4)
	Ui.gloss(frame)
	card = frame
	cardName = Ui.label({ Size = UDim2.fromScale(0.9, 0.42), Position = UDim2.fromScale(0.05, 0.05) }, frame)
	cardRarity = Ui.label({ Size = UDim2.fromScale(0.9, 0.25), Position = UDim2.fromScale(0.05, 0.47) }, frame)
	cardNote = Ui.label({ Size = UDim2.fromScale(0.9, 0.22), Position = UDim2.fromScale(0.05, 0.74), TextColor3 = Color3.fromRGB(255, 220, 90) }, frame)
	-- Portrait: a square to the right of the card (clear of the stats box), only for animals that have a model.
	local view = Ui.make("ViewportFrame", {
		Name = "Portrait",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(1, 12, 0.5, 0),
		Size = UDim2.fromScale(1.6, 1.6),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		BackgroundColor3 = DARK,
		BackgroundTransparency = 0,
		Ambient = Color3.fromRGB(200, 200, 210),
		LightColor = Color3.fromRGB(255, 250, 240),
		LightDirection = Vector3.new(-0.4, -1, 0.6),
		Visible = false,
	}, frame)
	Ui.corner(view, 0.16)
	Ui.outline(view, 4)
	local cam = Instance.new("Camera")
	cam.FieldOfView = 30
	cam.Parent = view
	view.CurrentCamera = cam
	portrait, portraitCamera = view, cam
	RunService.RenderStepped:Connect(function(dt: number)
		local model = portraitModel
		if model and frame.Visible then
			model.CFrame = model.CFrame * CFrame.Angles(0, math.rad(ArtConfig.Animals.revealSpin) * dt, 0)
		end
	end)

	-- Its own layer, above the dive controls, like the Shop and Rebirth panels.
	local oddsGui = Ui.screen("Odds", 3)
	local panel = Ui.make("Frame", {
		Name = "OddsPanel",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.47),
		Size = UDim2.fromScale(0.5, 0.7),
		BackgroundColor3 = DARK,
		BackgroundTransparency = 0.03,
		Visible = false,
		Active = true, -- a click on the panel is not a dig
		ZIndex = 10,
	}, oddsGui)
	Ui.corner(panel, 0.04)
	Ui.outline(panel, 4)
	oddsPanel = panel
	-- Candy look: the same header slab and square red close button as the Shop and Rebirth panels.
	local header = Ui.make("Frame", { Name = "Header", Position = UDim2.fromScale(0.012, 0.012), Size = UDim2.fromScale(0.976, 0.092), BackgroundColor3 = Color3.fromRGB(60, 150, 255), BorderSizePixel = 0, ZIndex = 10 }, panel)
	Ui.corner(header, 0.3)
	Ui.outline(header, 3)
	Ui.gloss(header)
	oddsTitle = Ui.label({ Size = UDim2.fromScale(0.8, 0.07), Position = UDim2.fromScale(0.045, 0.022), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 11 }, panel)
	local close = Ui.button({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(0.975, 0.02), Size = UDim2.fromScale(0.076, 0.076), SizeConstraint = Enum.SizeConstraint.RelativeYY, Text = "X", BackgroundColor3 = Color3.fromRGB(240, 70, 80), ZIndex = 11 }, panel)
	Ui.corner(close, 0.25)
	-- One tab per snack: the odds of any snack can be read before buying it.
	local tabs = Ui.make("Frame", { Position = UDim2.fromScale(0.04, 0.11), Size = UDim2.fromScale(0.92, 0.07), BackgroundTransparency = 1, ZIndex = 11 }, panel)
	Ui.make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, tabs)
	for order, id in GameConfig.SnackOrder do
		local tab = Ui.button({ Size = UDim2.fromScale(1 / #GameConfig.SnackOrder - 0.006, 1), LayoutOrder = order, Text = GameConfig.Snacks[id].name, TextScaled = true, BackgroundColor3 = Color3.fromRGB(70, 96, 160), ZIndex = 11 }, tabs)
		Ui.corner(tab, 0.2)
		tab.Activated:Connect(function()
			oddsSnack = id
			task.spawn(renderOdds)
		end)
	end
	local list = Ui.make("ScrollingFrame", {
		Position = UDim2.fromScale(0.04, 0.2),
		Size = UDim2.fromScale(0.92, 0.77),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 6,
		CanvasSize = UDim2.new(),
		ZIndex = 11,
	}, panel)
	Ui.make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }, list)
	oddsList = list
	local oddsButton = HudController.AddButton("Odds", Color3.fromRGB(60, 150, 255), function()
		local styledNow = styledOdds
		if styledNow then
			task.spawn(styledNow.toggle)
			return
		end
		panel.Visible = not panel.Visible
		oddsSnack = nil
		oddsPreview = nil
		task.spawn(renderOdds)
	end, "%")
	-- The shop's Lucky Hour row opens the odds with the boost applied, before the purchase (the paid-random rules).
	openOddsWith = function(previewName: string?, snackId: string?)
		local styledNow = styledOdds
		if styledNow then
			task.spawn(styledNow.open, previewName, snackId)
			return
		end
		panel.Visible = true
		oddsSnack = snackId -- the Rainbow Cake's own odds (its x100 past the cap), before buying it
		oddsPreview = previewName
		task.spawn(renderOdds)
	end
	-- live odds while a boost starts or ends
	player:GetAttributeChangedSignal("LuckyHourKind"):Connect(function()
		task.spawn(renderOdds)
	end)
	-- The tile shows the luck the server uses ("x1.05") once a shovel adds some; the name stays "Odds".
	local oddsIcon = oddsButton:FindFirstChild("Icon")
	local function refreshLuckIcon()
		local luck = attr("EffectiveLuck", 1)
		if oddsIcon and oddsIcon:IsA("TextLabel") then
			oddsIcon.Text = if luck > 1 then `x{Ui.luck(luck)}` else "%"
		end
	end
	player:GetAttributeChangedSignal("EffectiveLuck"):Connect(refreshLuckIcon)
	refreshLuckIcon()

	-- Welcome back: offline earnings were paid when the profile loaded.
	local function welcome()
		local paid = attr("OfflineCoins", 0)
		if paid > 0 then
			local minutes = math.floor(attr("OfflineSeconds", 0) / 60)
			HudController.Banner(`Welcome back! Your burrow earned {Ui.number(paid)} coins in {minutes} min`, Color3.fromRGB(255, 220, 90), 5)
		end
	end
	player:GetAttributeChangedSignal("OfflineCoins"):Connect(welcome)
	task.delay(2, welcome)
	close.Activated:Connect(function()
		panel.Visible = false
	end)
	-- Luck changed (a boost started or ended): open panels must show the true odds.
	Net.On("Eggs.OddsChanged", function()
		task.spawn(renderOdds)
	end)
	-- D3: a catch rarer than GameConfig.Roll.announceOneIn, told to every player: the GUI chat's styled announcement
	-- (round 25, through OddsScreens), or this greybox banner if that could not be built. The server sends it after
	-- the catcher's own show.
	Net.On("Den.RareCatch", function(data: any)
		if type(data) ~= "table" or type(data.name) ~= "string" or not GameConfig.Animals[data.species] then
			return
		end
		local styledNow = styledRare
		if styledNow then
			styledNow(data)
			return
		end
		local rarity = GameConfig.Rarities[data.rarity]
		local what = HudController.DisplayName(data.species, data.mutation, data.size)
		HudController.Banner(`{data.name} caught {what}!  {data.text}{if data.tag then "  " .. data.tag else ""}`, if rarity then Ui.rgb(rarity.color) else nil, 6)
	end)
	-- EggHatch re-checks luck only once a second; a new shovel, snack or open layer re-renders at once.
	for _, name in { "ShovelTier", "Snack", "OpenLayer" } do
		player:GetAttributeChangedSignal(name):Connect(function()
			task.spawn(renderOdds)
		end)
	end
end

-- Shows or hides the Dig Power bar (DiveController: only while not diving).
function HudController.SetDigBarVisible(visible: boolean)
	local frame = digBarFrame
	if frame then
		frame.Visible = visible and styled == nil -- the styled HUD's depth gauge shows Dig Power instead
	end
end

return HudController
