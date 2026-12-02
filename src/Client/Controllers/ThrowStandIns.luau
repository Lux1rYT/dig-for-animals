--!strict
-- Dig for Animals: ThrowStandIns (client)
-- Install: StarterPlayerScripts/Client/Controllers/ThrowStandIns (ModuleScript)
--
-- Plain stand-ins for the D1 pieces the GUI chat has not drawn yet (the master chat, 2026-12-02: "use plain stand-ins
-- and tell the GUI chat what data they need"). Greybox on purpose; they decide nothing, the server checks everything:
--   * the snack chip beside the dig bar (Chip(true) while the bar charges): the equipped snack, else the first one
--     owned, and how many are left. A tap arms one for this throw (Gear.ArmSnack(id)); a second tap disarms ("None").
--     The server takes it at the strike only when armed, and the luck card includes it.
--   * "Backpack full!" when DIG is refused (Dive.Start "BackpackFull", data { weakest }): it names the weakest animal and
--     what it sells for on the button, so the tap is the confirmation; it sells exactly that animal through the normal
--     sell path (Burrow.Release(uid)). Nothing is sold without the tap.
--   * MY ANIMALS: a plain button that opens the GUI chat's drafted panel (Gui/MyAnimals) on the server's state
--     (Burrow.Mine, Burrow.MineChanged); PUT OUT / TAKE IN / EQUIP BEST go to Burrow.PutOut / TakeIn / EquipBest.
--   * the Rainbow Cake's chip (2026-12-02), under the snack chip while the bar charges and a cake is owned: a tap arms
--     one (the free ones first), a second tap disarms. Armed, the throw rolls at x100 past the cap and the server judges
--     the bar PERFECT; the GUI chat's DigCharge draws the full bar.
-- Status: reviewed, not run.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("LihFolk")
local GameShared = ReplicatedStorage:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local Feedback = require(Shared:WaitForChild("Feedback"))
local GameConfig = require(GameShared:WaitForChild("GameConfig")) :: any
local Ui = require(script.Parent.Ui)
local HudController = require(script.Parent.HudController)
local Gui = script.Parent.Parent:WaitForChild("Gui")
local Device = require(Gui:WaitForChild("Device"))

local player = Players.LocalPlayer
local NONE = "None"

local ThrowStandIns = {}

local gui: ScreenGui? = nil
local chip: TextButton? = nil
local chipOn = false
local full: Frame? = nil
local fullText: TextLabel? = nil
local sellButton: TextButton? = nil
local offer: { [string]: any }? = nil
local busy = false
local animalsButton: TextButton? = nil
local cakeChip: TextButton? = nil

local function attr(name: string, default: any): any
	local v = player:GetAttribute(name)
	return if v == nil then default else v
end

-- The snack the chip offers: the equipped one while some are left, else the first owned in SnackOrder.
local function chipSnack(): string?
	local equipped = attr("Snack", NONE)
	-- only the coin ladder here: the Rainbow Cake has its own chip
	if equipped ~= NONE and table.find(GameConfig.SnackOrder, equipped) and attr(`SnackStock_{equipped}`, 0) > 0 then
		return equipped
	end
	for _, id in GameConfig.SnackOrder do
		if id ~= NONE and attr(`SnackStock_{id}`, 0) > 0 then
			return id
		end
	end
	return nil
end

local function cakeIds(): (string, string)
	return GameConfig.RainbowCake.freeId, GameConfig.RainbowCake.paidId
end

local function drawCake()
	local k = cakeChip
	if not k then
		return
	end
	local freeId, paidId = cakeIds()
	local free, paid = attr(`SnackStock_{freeId}`, 0), attr(`SnackStock_{paidId}`, 0)
	k.Visible = chipOn and free + paid > 0
	local current = attr("Snack", NONE)
	local armed = attr("SnackArmed", false) == true and (current == freeId or current == paidId)
	if armed then
		k.Text = `RAINBOW CAKE READY  x100 luck + PERFECT  ({free + paid} left)`
		k.BackgroundColor3 = Color3.fromRGB(200, 90, 200)
	else
		k.Text = `Rainbow Cake x{free + paid}  -  tap: x100 luck + full bar`
		k.BackgroundColor3 = Color3.fromRGB(120, 70, 150)
	end
end

local function tapCake()
	if busy then
		return
	end
	local freeId, paidId = cakeIds()
	local current = attr("Snack", NONE)
	local armed = attr("SnackArmed", false) == true and (current == freeId or current == paidId)
	local id = if armed then NONE elseif attr(`SnackStock_{freeId}`, 0) > 0 then freeId else paidId
	busy = true
	local result = Net.Request("Gear.ArmSnack", id)
	busy = false
	if not result.ok then
		HudController.Banner(Feedback.Text(result.code), Color3.fromRGB(255, 150, 120), 1.5)
	end
	drawCake()
end

local function drawChip()
	drawCake()
	local c = chip
	if not c then
		return
	end
	c.Visible = chipOn
	if animalsButton then
		animalsButton.Visible = not chipOn
	end
	if not chipOn then
		return
	end
	local id = chipSnack()
	local armed = attr("SnackArmed", false) == true
	if not id then
		c.Text = "No snacks (the shop sells them)"
		c.BackgroundColor3 = Color3.fromRGB(90, 90, 95)
		c.AutoButtonColor = false
		return
	end
	local def = GameConfig.Snacks[id]
	local count = attr(`SnackStock_{id}`, 0)
	c.AutoButtonColor = true
	if armed and attr("Snack", NONE) == id then
		c.Text = `{def.name} READY  x{Ui.luck(def.luck or 1)} luck  ({count} left)`
		c.BackgroundColor3 = Color3.fromRGB(60, 170, 80)
	else
		c.Text = `Snack: {def.name} x{count}  - tap to use`
		c.BackgroundColor3 = Color3.fromRGB(150, 110, 60)
	end
end

local function tapChip()
	if busy then
		return
	end
	local id = chipSnack()
	if not id then
		return
	end
	busy = true
	local armed = attr("SnackArmed", false) == true and attr("Snack", NONE) == id
	local result = Net.Request("Gear.ArmSnack", if armed then NONE else id)
	busy = false
	if not result.ok then
		HudController.Banner(Feedback.Text(result.code), Color3.fromRGB(255, 150, 120), 1.5)
	end
	drawChip()
end

-- Shows or hides the snack chip (DiveController: while the dig bar charges).
function ThrowStandIns.Chip(on: boolean)
	chipOn = on
	drawChip()
end

local function hideFull()
	offer = nil
	if full then
		full.Visible = false
	end
end

-- DIG was refused because the plot and the backpack are full. `data.weakest` is the server's pick (nil: no animals).
function ThrowStandIns.BackpackFull(data: any)
	local f, text, button = full, fullText, sellButton
	if not f or not text or not button then
		return
	end
	local weakest = if type(data) == "table" then data.weakest else nil
	offer = weakest
	f.Visible = true
	if type(weakest) == "table" then
		local mutation = if weakest.mutation then `{weakest.mutation} ` else ""
		text.Text = "Backpack full! No room on your plot or in your backpack."
		button.Text = `SELL {mutation}{weakest.name} (+{Ui.number(weakest.coins)} coins)`
		button.Visible = true
	else
		text.Text = "Backpack full!"
		button.Visible = false
	end
end

local function sellWeakest()
	local o = offer
	if busy or not o then
		return
	end
	busy = true
	local result = Net.Request("Burrow.Release", o.uid) -- the Sell stands' own path
	busy = false
	hideFull()
	if result.ok then
		HudController.Banner(`Sold {o.name} for {Ui.number(result.data.coins)} coins`, Color3.fromRGB(255, 220, 110), 1.6)
	else
		HudController.Banner(Feedback.Text(result.code), Color3.fromRGB(255, 150, 120), 1.5)
	end
end

function ThrowStandIns.Start()
	local screen = Ui.screen("ThrowStandIns", 8)
	gui = screen

	local c = Ui.button({
		Name = "SnackChip",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 16, 0.4, 0),
		Size = UDim2.fromOffset(300, 46),
		Visible = false,
	}, screen)
	c.Activated:Connect(tapChip)
	chip = c
	local k = Ui.button({
		Name = "CakeChip",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 16, 0.4, 54),
		Size = UDim2.fromOffset(340, 46),
		Visible = false,
	}, screen)
	k.Activated:Connect(tapCake)
	cakeChip = k
	for _, name in { "Snack", "SnackArmed" } do
		player:GetAttributeChangedSignal(name):Connect(drawChip)
	end
	player.AttributeChanged:Connect(function(name: string)
		if string.sub(name, 1, 11) == "SnackStock_" then
			drawChip()
		end
	end)

	local f = Ui.make("Frame", {
		Name = "BackpackFull",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0.16, 0),
		Size = UDim2.fromOffset(460, 150),
		BackgroundColor3 = Color3.fromRGB(40, 30, 25),
		BackgroundTransparency = 0.1,
		Visible = false,
	}, screen)
	Ui.corner(f, 0.08)
	fullText = Ui.label({ Name = "Text", Position = UDim2.fromOffset(14, 8), Size = UDim2.new(1, -28, 0, 44), Text = "" }, f)
	local sell = Ui.button({
		Name = "SellWeakest",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 58),
		Size = UDim2.new(1, -28, 0, 44),
		BackgroundColor3 = Color3.fromRGB(200, 120, 40),
	}, f)
	sell.Activated:Connect(sellWeakest)
	sellButton = sell
	local close = Ui.button({
		Name = "NotNow",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 108),
		Size = UDim2.fromOffset(140, 32),
		Text = "Not now",
		BackgroundColor3 = Color3.fromRGB(90, 90, 95),
	}, f)
	close.Activated:Connect(hideFull)
	full = f

	-- MY ANIMALS: the GUI chat's drafted panel on the server's state. The draft is loaded in a pcall, so a problem in it
	-- leaves the stand-ins working.
	local ok, MyAnimals = pcall(require, Gui:WaitForChild("MyAnimals"))
	if not ok then
		warn(`[ThrowStandIns] Gui/MyAnimals did not load: {MyAnimals}`)
		return
	end
	local panelGui = Instance.new("ScreenGui")
	panelGui.Name = "MyAnimalsStandIn"
	panelGui.ResetOnSpawn = false
	panelGui.DisplayOrder = 9
	panelGui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	panelGui.Parent = player:WaitForChild("PlayerGui")
	local made, panel = pcall(MyAnimals.new, panelGui)
	if not made then
		warn(`[ThrowStandIns] MyAnimals.new failed: {panel}`)
		return
	end
	-- The kit's backdrop (the screen's dim) follows the panel gui's Enabled: the gui is on only while the panel is open.
	-- (The kit may close it from its own X too, so this watches the panel rather than wrapping close.)
	panel.root.Visible = false
	panelGui.Enabled = false
	panel.root:GetPropertyChangedSignal("Visible"):Connect(function()
		if not panel.root.Visible then
			panelGui.Enabled = false
		end
	end)
	Device.Watch(function()
		panel.layout(Device.Profile(panelGui))
	end, { panelGui })
	local function mutationOf(id: string?): any
		if not id then
			return nil
		end
		for _, m in GameConfig.Mutations do
			if m.id == id and m.color then
				return { name = m.name, color = Ui.rgb(m.color) }
			end
		end
		return nil
	end
	local function show(state: any)
		if type(state) ~= "table" then
			return
		end
		local animals = {}
		for _, a in state.animals do
			table.insert(animals, { uid = a.uid, id = a.id, name = a.name, rarity = a.rarity, mutation = mutationOf(a.mutation), rate = a.rate, onPlot = a.onPlot })
		end
		local spot = state.spot
		if spot then
			spot = { gain = spot.gain, price = spot.price, affordable = attr("Coins", 0) >= spot.price }
		end
		panel.set({ animals = animals, capacity = state.capacity, backpackSize = state.backpackSize, spot = spot, better = state.better })
	end
	Net.On("Burrow.MineChanged", show)
	local function ask(name: string, ...: any)
		local result = Net.Request(name, ...)
		if not result.ok then
			HudController.Banner(Feedback.Text(result.code), Color3.fromRGB(255, 150, 120), 1.5)
		end
	end
	panel.putOut.Event:Connect(function(uid: string)
		ask("Burrow.PutOut", uid)
	end)
	panel.takeIn.Event:Connect(function(uid: string)
		ask("Burrow.TakeIn", uid)
	end)
	panel.equipBest.Event:Connect(function()
		ask("Burrow.EquipBest")
	end)
	panel.buySpot.Event:Connect(function()
		ask("Gear.Upgrade", "Room")
	end)
	panel.closeButton.Activated:Connect(function()
		panel.close()
	end)
	local open = Ui.button({
		Name = "MyAnimals",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 70), -- top centre under the HUD's Dig Power bar: clear of its left column and DIG
		Size = UDim2.fromOffset(170, 44),
		Text = "MY ANIMALS",
		BackgroundColor3 = Color3.fromRGB(70, 140, 90),
	}, screen)
	open.Activated:Connect(function()
		local result = Net.Request("Burrow.Mine")
		if result.ok then
			panelGui.Enabled = true
			show(result.data)
			panel.layout(Device.Profile(panelGui))
			panel.open()
		end
	end)
	animalsButton = open
end

return ThrowStandIns
