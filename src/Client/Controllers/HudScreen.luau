--!strict
-- Dig for Animals: HudScreen (client controller)
-- Install: StarterPlayerScripts/Client/Controllers/HudScreen (ModuleScript)
--
-- S3a of the game scripting plan (section 5.1; Max, 2026-12-07: "Commit, then S3"). Wires the GUI chat's approved
-- always-on screen (Gui/Hud, rounds 1 to 30) and three pieces round it into the game, in place of the greybox:
--   * Gui/Hud: coins and income, luck (with Lucky Hour's "x2 12:34") and Dig Power, the depth gauge (the deepest open
--     biome and the Dig Power bar to the next), the sky pill, the menu (INDEX, SHOVELS, SHOP, REBIRTH, QUESTS; folded
--     behind MENU on phones), ODDS, the gear, MY ANIMALS with its EQUIP BEST count, and DIG.
--   * Gui/Toasts: HudController.Banner and Float land here (short pills at the bottom centre).
--   * Gui/Settings: the gear opens it; every row is saved by the server (Settings.Set, Setting_<name> attributes).
--   * PanelManager: one panel at a time; on touch screens the HUD slides away while a panel is open.
--   * Gui/BiomePicker (round 32, Max approved G38 2026-12-07): the DIG TO chip above the big DIG and its panel, through
--     BiomePickScreen; the toasts keep above the chip too.
-- The buttons press the same handlers as before: INDEX, ODDS, SHOP and REBIRTH through HudController.Press (the
-- greybox shop and rebirth panels stay until S3b restyles them; SHOVELS and SHOP both open that shop until then),
-- MY ANIMALS through ThrowStandIns, DIG through DiveController (hold, E, click: everything DIG did). QUESTS and the
-- daily gift have no rules yet (plan 5.1: after S5): they say "coming soon".
-- Display only: every number comes from the server's attributes and replies; nothing here decides anything.
-- GameConfig.Gui.styledHud = false leaves this off and the greybox HUD on. If the styled HUD cannot be built, the
-- greybox stays (a warning says why).
-- Status: reviewed, not run.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("LihFolk")
local GameShared = ReplicatedStorage:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local Feedback = require(Shared:WaitForChild("Feedback"))
local GameConfig = require(GameShared:WaitForChild("GameConfig")) :: any

local HudController = require(script.Parent.HudController)
local DiveController = require(script.Parent.DiveController)
local SkyController = require(script.Parent.SkyController)
local ThrowStandIns = require(script.Parent.ThrowStandIns)
local PanelManager = require(script.Parent.PanelManager)
local ShopController = require(script.Parent.ShopController)
local ShopScreens = require(script.Parent.ShopScreens)
local BiomePickScreen = require(script.Parent.BiomePickScreen)
local Panel = require(script.Parent.Panel)
local Sfx = require(script.Parent.Sfx)
local Ui = require(script.Parent.Ui)
local World = require(script.Parent.World)

local Gui = script.Parent.Parent:WaitForChild("Gui")

local HudScreen = {}

local player = Players.LocalPlayer

local hud: any = nil
local toasts: any = nil
local settingsOpen: (() -> ())? = nil
local hudHidden = false -- the HUD has slid away under a panel (touch screens)
local chipTaken: () -> number = function(): number -- px the biome picker's chip takes at the bottom (BiomePickScreen)
	return 0
end

local function attr(name: string, default: any): any
	local value = player:GetAttribute(name)
	return if value == nil then default else value
end

local function mmss(seconds: number): string
	local s = math.max(0, math.floor(seconds))
	return string.format("%d:%02d", s // 60, s % 60)
end

-- The styled HUD (Gui/Hud) once built; nil when it is off or could not be built. The guide (S3d) points at its
-- buttons.
function HudScreen.Hud(): any
	return hud
end

-- A toast (Gui/Toasts): kind "error" | "success" | "reward" | "info" | "biome". Falls back to the greybox banner.
function HudScreen.Toast(text: string, kind: string?, options: any?)
	local t = toasts
	if t then
		t.show(text, kind or "info", options)
	else
		HudController.Banner(text)
	end
end

---------------------------------------------------------------------------
-- Toasts: where HudController.Banner and Float go now
---------------------------------------------------------------------------

local RED = Color3.fromRGB(255, 150, 120)

local function startToasts(Toasts: any, Device: any)
	-- 11: over the panels (9 and 10) and their dim, so a refusal tapped inside a panel shows (a setting the server
	-- refused, the biome picker's ALWAYS DEEPEST not saved); it was 8, under them (2026-12-07)
	local gui = Ui.screen("Toasts", 11)
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	local t = Toasts.new(gui)
	Device.Watch(function()
		t.layout(Device.Profile(gui))
	end, { gui })
	toasts = t
	HudController.SetStyled({
		banner = function(text: string, color: Color3?, seconds: number?)
			-- the greybox callers pass the refusal colour for "no" (Feedback texts); those read as errors
			local kind = if color and color == RED then "error" else "info"
			t.show(text, kind, { color = if kind == "info" then color else nil, seconds = seconds })
		end,
		float = function(text: string)
			t.show(text, "success", { seconds = 1 })
		end,
	})
end

---------------------------------------------------------------------------
-- Settings
---------------------------------------------------------------------------

local function startSettings(Settings: any, Device: any)
	local defaults = GameConfig.Settings.defaults
	local gui = Ui.screen("SettingsStyled", 10)
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	local panel = Settings.new(gui)
	panel.root.Visible = false
	gui.Enabled = false
	panel.root:GetPropertyChangedSignal("Visible"):Connect(function()
		if not panel.root.Visible then
			gui.Enabled = false
		end
	end)
	panel.closeButton.Activated:Connect(function()
		panel.close()
	end)
	Device.Watch(function()
		panel.layout(Device.Profile(gui))
	end, { gui })

	-- What the screen shows: the saved value (Setting_<name>), else the default; a value the player is dragging wins
	-- until the server has it.
	local pending: { [string]: any } = {}
	local function value(name: string): any
		if pending[name] ~= nil then
			return pending[name]
		end
		local saved = player:GetAttribute(`Setting_{name}`)
		return if type(saved) == type(defaults[name]) then saved else defaults[name]
	end
	local function apply(name: string)
		local v = value(name)
		if (name == "Music" or name == "Sounds") and type(v) == "number" then
			Sfx.setVolume(name, v)
		end
	end
	local function show()
		local state = {}
		for name in defaults do
			state[name] = value(name)
		end
		panel.set(state)
	end
	for name in defaults do
		player:GetAttributeChangedSignal(`Setting_{name}`):Connect(function()
			apply(name)
			if gui.Enabled and pending[name] == nil then
				show()
			end
		end)
		apply(name)
	end

	-- A switch or a level is sent at once; a slider is sent once it has rested a moment (it fires while dragged, and the
	-- server's rate limit is a few a second).
	local SLIDER_REST = 0.4
	local stamp: { [string]: number } = {}
	local function send(name: string, v: any)
		task.spawn(function()
			local result = Net.Request("Settings.Set", name, v)
			if pending[name] == v then
				pending[name] = nil
			end
			if not result.ok then
				HudScreen.Toast(Feedback.Text(result.code), "error")
				apply(name)
				show()
			end
		end)
	end
	panel.changed.Event:Connect(function(name: string, v: any)
		if defaults[name] == nil or type(v) ~= type(defaults[name]) then
			return
		end
		pending[name] = v
		apply(name) -- volumes change while the slider moves
		if type(v) == "number" then
			local mine = os.clock()
			stamp[name] = mine
			task.delay(SLIDER_REST, function()
				if stamp[name] == mine then
					send(name, v)
				end
			end)
		else
			send(name, v)
		end
	end)

	settingsOpen = function()
		if gui.Enabled and panel.root.Visible then
			panel.close()
			return
		end
		gui.Enabled = true
		show()
		panel.layout(Device.Profile(gui))
		panel.open()
	end
	PanelManager.TrackGui("Settings", gui, function()
		panel.close()
	end)
end

---------------------------------------------------------------------------
-- The HUD
---------------------------------------------------------------------------

-- Animals of the playable biomes and how many of them the player has caught (the INDEX badge "found/total").
local caught: { [string]: number } = {}
local function indexCounts(): (number, number)
	local playable = 0
	for _, row in World.rows() do
		if type(row.powerRequired) == "number" then
			playable += 1
		end
	end
	local found, total = 0, 0
	for species, def in GameConfig.Animals do
		if type(def.layer) == "number" and def.layer <= playable then
			total += 1
			if (caught[species] or 0) > 0 then
				found += 1
			end
		end
	end
	return found, total
end

local function fetchIndex(): boolean
	local result = Net.Request("Burrow.Index")
	if result.ok and type(result.data) == "table" and type(result.data.counts) == "table" then
		caught = result.data.counts
		return true
	end
	return false
end

-- The deepest open biome, the Dig Power that opened it and the Dig Power that opens the next (nil: the last open).
local function gates(): (number, number, number?)
	local rows = World.rows()
	local open = math.clamp(attr("OpenLayer", 1), 1, math.max(#rows, 1))
	local here = rows[open]
	local nextRow = rows[open + 1]
	local from = if here and type(here.powerRequired) == "number" then here.powerRequired else 0
	local nextGate = if nextRow and type(nextRow.powerRequired) == "number" then nextRow.powerRequired else nil
	return open, from, nextGate
end

-- A better shovel is affordable (the SHOVELS "!").
local function shovelAlert(): boolean
	local nextShovel = GameConfig.Shovels[attr("ShovelTier", 1) + 1]
	return nextShovel ~= nil and attr("Coins", 0) >= nextShovel.price
end

local function luckyHour(): (string?, string?)
	local kind = attr("LuckyHourKind", "")
	local left = attr("LuckyHourLeft", 0)
	if type(kind) == "string" and kind ~= "" and type(left) == "number" and left > 0 then
		return mmss(left), `x{GameConfig.LuckyHour.multiplier}`
	end
	return nil, nil
end

local function startHud(Hud: any, Device: any)
	local gui = Ui.screen("HudStyled", 1)
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	-- phones put the depth gauge and the gear in the free part of Roblox's top bar row (Hud.new's topRow)
	local rowGui = Ui.screen("HudStyledTopRow", 1)
	rowGui.ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets
	local topRow = Ui.make("Frame", { Name = "TopRow", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, rowGui)
	local h = Hud.new(gui, topRow)
	hud = h
	Device.Watch(function()
		h.layout(Device.Profile(gui))
	end, { gui, rowGui })

	-- the drop's show turns the HUD's gui off (DropController); the top row follows it
	gui:GetPropertyChangedSignal("Enabled"):Connect(function()
		rowGui.Enabled = gui.Enabled
	end)

	------------------------------------------------------------------ state
	local skyState: any = nil
	local skyKey = ""
	local dirty = true
	local function markDirty()
		dirty = true
	end
	local function build(): any
		local open, from, nextGate = gates()
		local found, total = indexCounts()
		local boost, boostTag = luckyHour()
		return {
			coins = attr("Coins", 0),
			income = attr("IncomePerSecond", 0),
			luck = attr("EffectiveLuck", 1),
			power = attr("DigPower", 0),
			biome = open,
			gateFrom = from,
			gateNext = nextGate,
			found = found,
			total = total,
			shovelAlert = shovelAlert(),
			shopNew = false,
			dailyReady = nil,
			questsReady = nil,
			betterAnimals = ThrowStandIns.Better(),
			luckBoost = boost,
			luckBoostTag = boostTag,
			sky = skyState,
		}
	end
	for _, name in { "Coins", "IncomePerSecond", "EffectiveLuck", "DigPower", "OpenLayer", "ShovelTier", "LuckyHourKind" } do
		player:GetAttributeChangedSignal(name):Connect(markDirty)
	end
	ThrowStandIns.BetterChanged:Connect(markDirty)
	-- a catch may be a new species: read the Index again (throttled)
	local indexDue = 0
	player:GetAttributeChangedSignal("Animals"):Connect(function()
		indexDue = os.clock() + (GameConfig.Gui.indexRefreshSeconds or 3)
	end)
	task.spawn(function()
		if fetchIndex() then
			markDirty()
		end
	end)

	local acc = 1
	local shownBoost = ""
	RunService.Heartbeat:Connect(function(dt: number)
		acc += dt
		if acc >= 0.25 then
			acc = 0
			-- the sky pill: a full set() when the event changes, else only its time
			if SkyController.Styled() then
				local key, s = SkyController.PillState()
				if key ~= skyKey then
					skyKey, skyState = key, s
					dirty = true
				elseif skyState and s.time ~= skyState.time then
					skyState.time, skyState.left, skyState.urgent = s.time, s.left, s.urgent
					h.sky.setTime(s.time, s.left, s.urgent)
				end
			end
			-- Lucky Hour's time on the luck chip counts down every second
			local boost = luckyHour() or ""
			if boost ~= shownBoost then
				shownBoost = boost
				dirty = true
			end
			if indexDue > 0 and os.clock() >= indexDue then
				indexDue = 0
				task.spawn(function()
					if fetchIndex() then
						markDirty()
					end
				end)
			end
			local taken = math.max(h.bottomTaken(), chipTaken())
			if toasts then
				toasts.setLift(taken)
			end
			HudController.SetPromptLift(taken)
		end
		if dirty then
			dirty = false
			h.set(build())
		end
	end)

	------------------------------------------------------------------ buttons
	local function soon(what: string)
		HudScreen.Toast(`{what}: COMING SOON!`, "info")
	end
	local function press(name: string, fallback: string)
		if not HudController.Press(name) then
			soon(fallback)
		end
	end
	local b = h.buttons
	b.Journal.Activated:Connect(function()
		press("Index", "INDEX")
	end)
	b.Shovels.Activated:Connect(function()
		ShopController.Open("gear") -- S3b: the styled SHOVEL SHOP (the greybox shop when it was not built)
	end)
	b.Shop.Activated:Connect(function()
		ShopController.Open("robux") -- S3b: the styled SHOP (the greybox shop holds the Robux rows otherwise)
	end)
	b.Rebirth.Activated:Connect(function()
		press("Rebirth", "REBIRTH")
	end)
	b.Quests.Activated:Connect(function()
		soon("QUESTS")
	end)
	b.Daily.Activated:Connect(function()
		soon("DAILY GIFTS")
	end)
	b.Odds.Activated:Connect(function()
		press("Odds", "ODDS")
	end)
	b.Animals.Activated:Connect(function()
		if not ThrowStandIns.OpenAnimals() then
			soon("MY ANIMALS")
		end
	end)
	b.Settings.Activated:Connect(function()
		local open = settingsOpen
		if open then
			open()
		end
	end)

	------------------------------------------------------------------ DIG
	-- The dive's state picks DIG's job, the HUD's mode and whether the dig bar runs.
	local shown = { action = "", mode = "", strike = false, near = nil :: boolean? }
	local function onAction(view: any)
		local action, mode, strike, near = "dig", "hub", false, nil :: boolean?
		local st = view.state
		if st == "Idle" and view.atStation then
			mode = "smash"
			action = if view.smash == "On" or view.smash == "Starting" then "stop"
				elseif view.smash == "Warn" or view.smash == "Paused" then "keep"
				else "smash"
		elseif st == "Idle" then
			near = view.ready and view.near
		elseif st == "Charging" then
			mode, action, strike = "dive", "tap", true
		elseif st == "Diving" then
			mode, action = "dive", if view.gate > 0 then "coax" else "dig"
		elseif st == "Ring" then
			mode, action = "dive", "tap"
		else -- Starting, Riding, Reveal, Dropping, Ascending
			mode, action = "dive", "wait"
		end
		if mode ~= shown.mode then
			shown.mode = mode
			h.setMode(mode)
		end
		if action ~= shown.action then
			shown.action = action
			h.setAction(action)
		end
		if strike ~= shown.strike then
			shown.strike = strike
			h.setStrike(strike)
		end
		if near ~= shown.near then
			shown.near = near
			h.setDigNear(if mode == "hub" then near == true else nil)
		end
	end
	DiveController.UseStyledButton(b.Dig, onAction)

	------------------------------------------------------------------ cover and panels
	-- a server-wide announcement lies over the depth gauge and the sky pill (round 9)
	SkyController.CoveredChanged:Connect(function(on: boolean)
		h.coverGauge(on)
	end)
	-- touch screens: the HUD slides away while a panel is open
	local touch = UserInputService.TouchEnabled
	PanelManager.Changed:Connect(function()
		if touch and GameConfig.Gui.hideHudUnderPanelsOnTouch then
			hudHidden = PanelManager.AnyOpen()
			h.setHidden(hudHidden)
		end
	end)
end

-- Tracks every panel the game has (greybox and styled) once the other controllers have built theirs.
local function trackPanels()
	for _, panel in Panel.list() do
		PanelManager.TrackFrame(panel.frame.Name, panel.frame)
	end
	local playerGui = player:WaitForChild("PlayerGui")
	local names = { "OddsStyled", "IndexStyled", "MyAnimalsStandIn", "SellStand" }
	for _, name in ShopScreens.Guis() do -- S3b: the styled shops, Upgrades, Snacks and Rebirth
		table.insert(names, name)
	end
	for _, name in names do
		local g = playerGui:FindFirstChild(name)
		if g and g:IsA("ScreenGui") then
			PanelManager.TrackGui(name, g, function()
				-- a kit panel closes by hiding its root (its own handler turns the gui off)
				for _, child in g:GetChildren() do
					if child:IsA("GuiObject") and child:GetAttribute("KitPanel") and child.Visible then
						child.Visible = false
					end
				end
				g.Enabled = false
			end)
		end
	end
end

function HudScreen.Start()
	if not (GameConfig.Gui and GameConfig.Gui.styledHud) then
		return
	end
	local loaded, Device, Hud, Toasts, Settings = pcall(function()
		return require(Gui:WaitForChild("Device")) :: any, require(Gui:WaitForChild("Hud")) :: any, require(Gui:WaitForChild("Toasts")) :: any, require(Gui:WaitForChild("Settings")) :: any
	end)
	if not loaded then
		warn(`[HudScreen] the GUI modules could not be loaded (the greybox HUD stays): {Device}`)
		return
	end
	-- The HUD first: if it cannot be built, nothing of the greybox has been hidden yet and the greybox stays.
	local ok, err = pcall(startHud, Hud, Device)
	if not ok then
		hud = nil
		local playerGui = player:FindFirstChildOfClass("PlayerGui")
		for _, name in { "HudStyled", "HudStyledTopRow" } do
			local g = playerGui and playerGui:FindFirstChild(name)
			if g then
				g:Destroy()
			end
		end
		warn(`[HudScreen] the styled HUD could not be built (set GameConfig.Gui.styledHud = false for the greybox): {err}`)
		return
	end
	local toastsOk, toastsErr = pcall(startToasts, Toasts, Device)
	if not toastsOk then
		-- the greybox stats and buttons still step aside for the styled HUD; banners keep the greybox line
		HudController.SetStyled({})
		warn(`[HudScreen] the toasts could not be built (banners use the greybox line): {toastsErr}`)
	end
	local settingsOk, settingsErr = pcall(startSettings, Settings, Device)
	if not settingsOk then
		warn(`[HudScreen] the Settings panel could not be built (the gear does nothing): {settingsErr}`)
	end
	-- the biome picker: without it every throw goes to the deepest open biome, as before
	local pickOk, pickErr = pcall(function()
		local screen = BiomePickScreen.Start({
			hud = hud,
			Device = Device,
			found = function(species: string): boolean
				return (caught[species] or 0) > 0
			end,
			hidden = function(): boolean
				return hudHidden
			end,
			toast = function(text: string, kind: string)
				HudScreen.Toast(text, kind)
			end,
		})
		chipTaken = screen.bottomTaken
	end)
	if not pickOk then
		warn(`[HudScreen] the biome picker could not be built (throws go to the deepest open biome): {pickErr}`)
	end
	trackPanels()
end

return HudScreen
