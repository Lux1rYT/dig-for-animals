--!strict
-- Dig for Animals: BiomePickScreen (client controller)
-- Install: StarterPlayerScripts/Client/Controllers/BiomePickScreen (ModuleScript)
--
-- Wires the GUI chat's biome picker (Gui/BiomePicker, round 32; Max approved it as G38 on 2026-12-07: "Everything looks
-- good") into the game. HudScreen starts it once the styled HUD is up.
--   * The chip (DIG TO and the target biome) sits on the HUD's gui above the big DIG. It shows with the big DIG (in the
--     hub, at the pit) from the first throw on: never while the guide's first throw runs (Dives = 0: the server sends
--     that throw to biome 1), while the dig bar runs (DIG is the compact one), while the drop's show has the HUD off, or
--     while the HUD has slid away under a panel on a touch screen. A tap opens the panel.
--   * The panel: one card per Theme.Biomes biome. Open: index <= OpenLayer; locked: the world has it and Dig Power has
--     not opened it ("Needs 15K Dig Power", its first level's gate); COMING SOON: the world does not have it (never
--     GameConfig.FutureBiomes' placeholder numbers). An open card's luck, level and "For you" odds are the server's
--     (Den.GetOdds' layers[i].landLuck / level / rarestHere, from the roll's own computeFinals at the throw's landing
--     spot). The rarest animal and its base odds come from GameConfig.Roll.tables (the server's rarest-first walk);
--     "found" from Burrow.Index.
--   * The rules (the game-code chat, 2026-12-07): ALWAYS DEEPEST on = DiveController's target follows the deepest open
--     biome, also when a new one opens. Picking a shallower card turns it off; the pick then stays when a new biome
--     opens and lasts the session. ALWAYS DEEPEST is a saved setting (Settings.Set "AlwaysDeepest", on by default).
--     The pick goes to the server with each throw (Dive.Start(target)); DiveService clamps it to the open biomes.
-- Display only: nothing here decides a roll or a gate.
-- Status: run in Studio (2026-12-07, the dev place, a 1642x695 mouse screen): the chip at the pit above DIG; the panel
-- with the server's numbers (20K Dig Power: biomes 1-4 open, 5 locked "Needs 60K Dig Power", 6-10 COMING SOON); a
-- pick of Crystal Falls turned ALWAYS DEEPEST off (saved) and the throw went to biome 2; the pick stayed when Sudsy
-- Springs opened; ALWAYS DEEPEST on moved the target to Sudsy Springs. (The locked card's toast went the same day: the
-- card answers a tap itself now, the GUI chat's wobble and gold gate line.) No
-- warnings. Not run: a phone (the HUD sliding away under a panel), an armed snack, Lucky Hour, a rebirth, a rejoin
-- with ALWAYS DEEPEST off.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("LihFolk")
local GameShared = ReplicatedStorage:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local Feedback = require(Shared:WaitForChild("Feedback"))
local GameConfig = require(GameShared:WaitForChild("GameConfig")) :: any
local RollMath = require(GameShared:WaitForChild("Pure"):WaitForChild("RollMath"))

local DiveController = require(script.Parent.DiveController)
local PanelManager = require(script.Parent.PanelManager)
local Sfx = require(script.Parent.Sfx)
local Ui = require(script.Parent.Ui)
local World = require(script.Parent.World)

local Gui = script.Parent.Parent:WaitForChild("Gui")

local BiomePickScreen = {}

export type Deps = {
	hud: any, -- Gui/Hud's handle (HudScreen.Hud())
	Device: any,
	found: (species: string) -> boolean, -- the player has caught it (Burrow.Index)
	hidden: () -> boolean, -- the HUD has slid away under a panel
	toast: (text: string, kind: string) -> (),
}

local player = Players.LocalPlayer
local NO_SNACK = GameConfig.SnackOrder[1]
local SETTING = "AlwaysDeepest"
local REFETCH_SECONDS = 1 -- while the panel is open, a change asks the server again at most this often

local function attr(name: string, default: any): any
	local value = player:GetAttribute(name)
	return if value == nil then default else value
end

local function alwaysDeepest(): boolean
	local saved = player:GetAttribute(`Setting_{SETTING}`)
	if type(saved) == "boolean" then
		return saved
	end
	return GameConfig.Settings.defaults[SETTING] ~= false
end

-- Each biome's rarest animal: the first of the server's rarest-first walk over GameConfig.Roll.tables.
local rarestCache: { [string]: any } = {}
local function rarestOf(rowId: string): any?
	if rarestCache[rowId] ~= nil then
		return rarestCache[rowId] or nil
	end
	local rows = GameConfig.Roll and GameConfig.Roll.tables and GameConfig.Roll.tables[rowId]
	local first = if rows then (RollMath.order(rows))[1] else nil
	rarestCache[rowId] = first or false
	return first
end

function BiomePickScreen.Start(deps: Deps): { bottomTaken: () -> number }
	local Theme = require(Gui:WaitForChild("Theme")) :: any
	local Kit = require(Gui:WaitForChild("Kit")) :: any
	local BiomePicker = require(Gui:WaitForChild("BiomePicker")) :: any
	local Device = deps.Device
	local h = deps.hud

	------------------------------------------------------------------ the panel
	local gui = Ui.screen("BiomePickerStyled", 10)
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	local picker = BiomePicker.new(gui)
	picker.root.Visible = false
	gui.Enabled = false
	picker.root:GetPropertyChangedSignal("Visible"):Connect(function()
		if not picker.root.Visible then
			gui.Enabled = false
		end
	end)
	picker.closeButton.Activated:Connect(function()
		picker.close()
	end)
	Device.Watch(function()
		picker.layout(Device.Profile(gui))
	end, { gui })
	local function isOpen(): boolean
		return gui.Enabled and picker.root.Visible
	end

	-- The last Den.GetOdds reply's layers by biome id (the luck, level and "For you" numbers).
	local landing: { [string]: any } = {}
	local autoPending: boolean? = nil -- ALWAYS DEEPEST as switched here, until the server has saved it

	local function auto(): boolean
		if autoPending ~= nil then
			return autoPending
		end
		return alwaysDeepest()
	end

	local function biomes(): { any }
		local rows = World.rows()
		local open = DiveController.Deepest()
		local out = {}
		for i, theme in Theme.Biomes do
			local row = rows[i]
			local entry: { [string]: any } = { id = theme.id, name = if row and type(row.name) == "string" then row.name else theme.name, chip = theme.chip }
			local playable = row ~= nil and type(row.powerRequired) == "number"
			if playable and i <= open then
				entry.state = "open"
				local info = landing[row.id]
				if info then
					entry.landLuck = info.landLuck
					entry.level = info.level
					entry.rarestHere = info.rarestHere
				end
			elseif playable then
				entry.state = "locked"
				local gate = if type(row.levelPower) == "table" and type(row.levelPower[1]) == "number" then row.levelPower[1] else row.powerRequired
				entry.gate = `Needs {Kit.short(gate)} Dig Power`
			else
				entry.state = "soon"
			end
			local rare = if entry.state ~= "soon" and row then rarestOf(row.id) else nil
			local def = rare and GameConfig.Animals[rare.id]
			if rare and def then
				entry.rare = {
					id = rare.id,
					name = def.name,
					rarity = def.rarity,
					found = deps.found(rare.id),
					base = `1 in {RollMath.format(rare.oneIn)}`,
				}
			end
			table.insert(out, entry)
		end
		return out
	end

	-- scrollTo: the card to bring into view (default: the picked one); -1 keeps the list where it is
	local function render(scrollTo: number?)
		picker.set({
			biomes = biomes(),
			picked = DiveController.Target(),
			deepest = DiveController.Deepest(),
			auto = auto(),
			scrollTo = scrollTo,
		})
	end

	-- Asks the server for the landing numbers (the snack armed for the next throw, else none) and draws them.
	local fetching = false
	local fetchedAt = -math.huge
	local function fetch()
		if fetching then
			return
		end
		fetching = true
		fetchedAt = os.clock()
		task.spawn(function()
			local snack = if attr("SnackArmed", false) == true then attr("Snack", NO_SNACK) else NO_SNACK
			local result = Net.Request("Den.GetOdds", snack, nil)
			fetching = false
			if result.ok and type(result.data) == "table" and type(result.data.layers) == "table" then
				landing = {}
				for _, info in result.data.layers do
					if type(info) == "table" and type(info.id) == "string" then
						landing[info.id] = info
					end
				end
				if isOpen() then
					render(-1) -- keep the list where it is (-1: no card to bring into view)
				end
			end
		end)
	end

	------------------------------------------------------------------ the chip
	local chip = BiomePicker.chip(h.gui)
	chip.show(false)
	Device.Watch(function()
		chip.layout(Device.Profile(h.gui))
	end, { h.gui })

	local function chipState()
		local i = DiveController.Target()
		local theme = Theme.Biomes[i]
		if not theme then
			return
		end
		local row = World.rows()[i]
		chip.set({
			biome = { id = theme.id, name = if row and type(row.name) == "string" then row.name else theme.name, chip = theme.chip, state = "open" },
			deepest = i == DiveController.Deepest(),
		})
	end

	local stale = false -- something the numbers depend on changed since the last reply
	local function openPanel()
		if isOpen() then
			picker.close()
			return
		end
		stale = false
		gui.Enabled = true
		render()
		picker.layout(Device.Profile(gui))
		picker.open()
		fetch()
	end
	chip.pressed.Event:Connect(openPanel)

	------------------------------------------------------------------ presses
	local function saveAuto(on: boolean)
		autoPending = on
		task.spawn(function()
			local result = Net.Request("Settings.Set", SETTING, on)
			if autoPending == on then
				autoPending = nil
			end
			if not result.ok then
				deps.toast(Feedback.Text(result.code), "error")
				if isOpen() then
					render(-1)
				end
			end
		end)
	end

	picker.pressed.Event:Connect(function(kind: string, value: any)
		if kind == "pick" and type(value) == "number" then
			local deepest = DiveController.Deepest()
			if value < deepest and auto() then
				saveAuto(false) -- a shallower pick turns ALWAYS DEEPEST off
			end
			DiveController.SetTarget(if value < deepest or not auto() then value else nil)
			chipState()
			render(-1)
		elseif kind == "locked" and type(value) == "number" then
			-- the card answers the tap itself (BiomePicker: a wobble and its gate line flashing gold; the GUI chat,
			-- 2026-12-07: no toast); the refusal sound goes with it
			Sfx.play("Refused")
		elseif kind == "auto" and type(value) == "boolean" then
			saveAuto(value)
			-- on: follow the deepest open biome; off: the biome now picked stays (also when a new one opens)
			DiveController.SetTarget(if value then nil else DiveController.Target())
			chipState()
			render(-1)
		end
	end)

	------------------------------------------------------------------ changes
	-- A saved ALWAYS DEEPEST of on (another device, or the server's reply) clears a pick.
	player:GetAttributeChangedSignal(`Setting_{SETTING}`):Connect(function()
		if autoPending == nil and alwaysDeepest() then
			DiveController.SetTarget(nil)
		end
		chipState()
		if isOpen() then
			render(-1)
		end
	end)
	for _, name in { "OpenLayer", "Dives", "DigPower", "ShovelTier", "SnackArmed", "LuckyHourKind" } do
		player:GetAttributeChangedSignal(name):Connect(function()
			chipState()
			stale = true
		end)
	end
	chipState()

	-- Every frame: the chip shows with the big DIG; an open panel asks again after a change (at most once a second).
	local shown = false
	RunService.Heartbeat:Connect(function()
		local want = attr("DataReady", false) == true and attr("Dives", 0) > 0 and h.bottomTaken() > 0 and not deps.hidden()
		if want ~= shown then
			shown = want
			if want then
				chipState()
			end
			chip.show(want)
		end
		if stale and isOpen() and os.clock() - fetchedAt >= REFETCH_SECONDS then
			stale = false
			render(-1)
			fetch()
		end
	end)

	PanelManager.TrackGui("BiomePicker", gui, function()
		picker.close()
	end)

	return {
		bottomTaken = function(): number
			return if shown then chip.bottomTaken() else 0
		end,
	}
end

return BiomePickScreen
