--!strict
-- Dig for Animals: ThrowStandIns (client)
-- Install: StarterPlayerScripts/Client/Controllers/ThrowStandIns (ModuleScript)
--
-- Plain stand-ins for the D1 pieces the GUI chat has not drawn yet (the master chat, 2026-12-02: "use plain stand-ins
-- and tell the GUI chat what data they need"). Greybox on purpose; they decide nothing, the server checks everything:
--   * "Backpack full!" when DIG is refused (Dive.Start "BackpackFull", data { weakest }): it names the weakest animal and
--     what it sells for on the button, so the tap is the confirmation; it sells exactly that animal through the normal
--     sell path (Burrow.Release(uid)). Nothing is sold without the tap.
--   * MY ANIMALS: a plain button that opens the GUI chat's drafted panel (Gui/MyAnimals) on the server's state
--     (Burrow.Mine, Burrow.MineChanged); PUT OUT / TAKE IN / EQUIP BEST go to Burrow.PutOut / TakeIn / EquipBest.
--     It hides while the dig bar charges (Charging).
-- The snack chip and the Rainbow Cake's chip are gone (2026-12-05): the GUI chat's snack bar on the dig bar replaced
-- them (DiveController, Gui/DigCharge setSnacks).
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

local ThrowStandIns = {}

local gui: ScreenGui? = nil
local full: Frame? = nil
local fullText: TextLabel? = nil
local sellButton: TextButton? = nil
local offer: { [string]: any }? = nil
local busy = false
local animalsButton: TextButton? = nil

local function attr(name: string, default: any): any
	local v = player:GetAttribute(name)
	return if v == nil then default else v
end

local charging = false
local covered = false
-- S3 (2026-12-07): the styled HUD has its own MY ANIMALS button (Gui/Hud buttons.Animals), which opens the same panel
-- through OpenAnimals; this plain button stays hidden then.
local function styledHud(): boolean
	return GameConfig.Gui ~= nil and GameConfig.Gui.styledHud == true
end
local opener: (() -> ())? = nil
local better = 0 -- how many animals EQUIP BEST would put out (the server's Burrow.Mine `better`)
local betterChanged = Instance.new("BindableEvent")
ThrowStandIns.BetterChanged = betterChanged.Event

local function showAnimalsButton()
	if animalsButton then
		animalsButton.Visible = not charging and not covered and not styledHud()
	end
end

-- Opens MY ANIMALS (the styled HUD's button). False: the panel could not be built.
function ThrowStandIns.OpenAnimals(): boolean
	local open = opener
	if not open then
		return false
	end
	task.spawn(open)
	return true
end

-- The MY ANIMALS panel's gui (PanelManager tracks it); nil until Start built it.
function ThrowStandIns.AnimalsGui(): ScreenGui?
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	local g = playerGui and playerGui:FindFirstChild("MyAnimalsStandIn")
	return if g and g:IsA("ScreenGui") then g else nil
end

-- The MY ANIMALS button's red count: animals EQUIP BEST would put out on the plot.
function ThrowStandIns.Better(): number
	return better
end

-- The dig bar charges (DiveController): MY ANIMALS steps aside.
function ThrowStandIns.Charging(on: boolean)
	charging = on
	showAnimalsButton()
end

-- A server-wide announcement shows in its place (OddsScreens, round 25): MY ANIMALS steps aside for it too.
function ThrowStandIns.Covered(on: boolean)
	covered = on
	showAnimalsButton()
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
	Ui.panelInsets(panelGui, Device)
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
	local drawn = false -- the panel holds a server reply (the first count below, or Burrow.MineChanged): it opens at once
	local function show(state: any)
		if type(state) ~= "table" then
			return
		end
		local count = if type(state.better) == "number" then state.better elseif type(state.better) == "table" then #state.better else 0
		if count ~= better then
			better = count
			betterChanged:Fire(count)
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
		drawn = true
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
	-- Opens at once on what the panel already holds and asks again in the background (the spot's price against the coins
	-- now); only before any reply has landed does the open wait for one (Max's phone test, 2026-12-18: the menus opened
	-- up to 1.5 s late).
	local function openPanel()
		if drawn then
			panelGui.Enabled = true
			panel.layout(Device.Profile(panelGui))
			panel.open()
			task.spawn(function()
				local result = Net.Request("Burrow.Mine")
				if result.ok then
					show(result.data)
				end
			end)
			return
		end
		local result = Net.Request("Burrow.Mine")
		if result.ok then
			panelGui.Enabled = true
			show(result.data)
			panel.layout(Device.Profile(panelGui))
			panel.open()
		end
	end
	open.Activated:Connect(openPanel)
	opener = openPanel
	-- the first count for the styled HUD's MY ANIMALS badge (later ones come with Burrow.MineChanged)
	task.spawn(function()
		local result = Net.Request("Burrow.Mine")
		if result.ok then
			show(result.data)
		end
	end)
	animalsButton = open
	showAnimalsButton()
end

return ThrowStandIns
