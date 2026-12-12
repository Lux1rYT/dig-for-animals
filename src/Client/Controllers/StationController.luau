--!strict
-- Dig for Animals: StationController (client)
-- Install: StarterPlayerScripts/Client/Controllers/StationController (ModuleScript)
--
-- Phase S2 (2026-12-05): the hub's station prompts open their panels. The server puts a ProximityPrompt on every
-- station pad (StationService; attribute Station = the world's StationId); this module listens for the local player's
-- own prompt and opens what GameConfig.Stations.open names: the Sell stand, the shop, the snack shop, the Index, the
-- rebirth panel, or "coming soon". Opening needs no server check; what happens inside a panel is checked by its remote.
-- The Sell stand is the GUI chat's approved screen (Gui/Sell, round 6, its round 26 card layout), fed from My Animals'
-- state (Burrow.Mine: every animal you own, with the server's sell price) and sold through Burrow.Sell. The server
-- only sells at a Sell stand (decision 8); walking away closes the panel.
-- Status: run in Studio 2026-12-05 (S2 play test, play solo): the Sell stand opens at a Sell pad with your animals and
-- prices, sells after SURE?, refreshes, and closes when you walk away; the Index prompt opens the Index; "coming soon"
-- shows at Codes. Not run: the Shop, Snacks and Rebirth prompts.
-- S3b (2026-12-10): Gear opens the styled SHOVEL SHOP, Pets the snack picker, Upgrade the Upgrade workshop, Rebirth the
-- styled Rebirth (each falls back to the greybox panel when its screen was not built).

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("LihFolk")
local GameShared = ReplicatedStorage:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local Feedback = require(Shared:WaitForChild("Feedback"))
local GameConfig = require(GameShared:WaitForChild("GameConfig")) :: any
local IncomeMath = require(GameShared:WaitForChild("Pure"):WaitForChild("IncomeMath"))
local Ui = require(script.Parent.Ui)
local HudController = require(script.Parent.HudController)
local ShopController = require(script.Parent.ShopController)
local RebirthController = require(script.Parent.RebirthController)
local OddsScreens = require(script.Parent.OddsScreens)
local Gui = script.Parent.Parent:WaitForChild("Gui")

local StationController = {}

local player = Players.LocalPlayer
local MUTATIONS = IncomeMath.byId(GameConfig.Mutations)

local sellGui: ScreenGui? = nil
local sellPanel: any = nil
local sellAt: BasePart? = nil -- the pad whose prompt opened the Sell stand
local busy = false

local function attr(name: string, default: number): number
	local value = player:GetAttribute(name)
	return if type(value) == "number" then value else default
end

-- My Animals' state (Burrow.Mine) as the Sell screen's State.
local function sellState(mine: any): any
	local animals = {}
	for _, row in mine.animals or {} do
		local mutation = nil
		local def = row.mutation and MUTATIONS[row.mutation]
		if def then
			mutation = { name = def.name, color = if def.color then Ui.rgb(def.color) else Color3.new(1, 1, 1) }
		end
		table.insert(animals, {
			uid = row.uid,
			id = row.id,
			name = HudController.DisplayName(row.id, row.mutation, row.size),
			rarity = row.rarity,
			mutation = mutation,
			income = `+{Ui.number(row.rate or 0)}/s`,
			coins = row.price or 0,
		})
	end
	return { coins = attr("Coins", 0), used = mine.plotCount or 0, capacity = mine.capacity or 0, animals = animals }
end

local function refreshSell()
	if not sellPanel then
		return
	end
	local result = Net.Request("Burrow.Mine")
	if result.ok and type(result.data) == "table" then
		sellPanel.set(sellState(result.data))
	end
end

local function openSell(pad: BasePart?)
	if not sellGui or not sellPanel then
		HudController.Banner("The Sell stand could not be drawn.", nil, 3)
		return
	end
	sellAt = pad
	refreshSell()
	sellGui.Enabled = true
	sellPanel.open()
end

local function closeSell()
	if sellPanel and sellGui and sellGui.Enabled then
		sellPanel.close()
	end
	sellAt = nil
end

local function sell(uids: { string })
	if busy or type(uids) ~= "table" or #uids == 0 then
		return
	end
	busy = true
	local result = Net.Request("Burrow.Sell", uids)
	busy = false
	if result.ok then
		HudController.Float(`+{Ui.number(result.data.coins)} coins`)
	elseif result.code == "NotAtStand" then
		HudController.Banner("Sell at a Sell stand.", nil, 3)
	else
		HudController.Banner(Feedback.Text(result.code), Color3.fromRGB(255, 150, 120), 1.5)
	end
	refreshSell()
end

local function buildSell()
	local ok, err = pcall(function()
		local Device = require(Gui:WaitForChild("Device")) :: any
		local Sell = require(Gui:WaitForChild("Sell")) :: any
		local gui = Ui.screen("SellStand", 10)
		gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
		local panel = Sell.new(gui)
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
		panel.sold.Event:Connect(sell)
		Device.Watch(function()
			panel.layout(Device.Profile(gui))
		end, { gui })
		sellGui, sellPanel = gui, panel
	end)
	if not ok then
		warn(`[StationController] the Sell stand screen failed to build: {err}`)
	end
end

local function open(prompt: ProximityPrompt)
	local id = prompt:GetAttribute("Station")
	local spec = type(id) == "string" and GameConfig.Stations.open[id]
	if not spec then
		return
	end
	local panel = spec.panel
	if panel == "Sell" then
		openSell(if prompt.Parent and prompt.Parent:IsA("BasePart") then prompt.Parent else nil)
	elseif panel == "Shop" then
		ShopController.Open("gear") -- S3b: the styled SHOVEL SHOP (the greybox shop when it was not built)
	elseif panel == "Snacks" then
		ShopController.Open("snacks")
	elseif panel == "Upgrades" then
		ShopController.Open("upgrades")
	elseif panel == "Index" then
		OddsScreens.OpenIndex()
	elseif panel == "Rebirth" then
		RebirthController.Open()
	else
		HudController.Banner(`{spec.object}: coming soon!`, nil, 2.5)
	end
end

function StationController.Start()
	buildSell()
	-- S3b: the world's ProximityPrompts in the GUI's style (Gui/Prompt, round 10): a navy card with the station's name over
	-- the action and the key, gamepad button or tap glove for this player's input. Drawn on this client only; a prompt
	-- the module cannot draw keeps Roblox's own look.
	if GameConfig.Gui and GameConfig.Gui.styledHud then
		local ok, err = pcall(function()
			local Prompt = require(script.Parent.Parent:WaitForChild("Gui"):WaitForChild("Prompt")) :: any
			Prompt.watch(player:WaitForChild("PlayerGui"))
			Prompt.adopt(workspace)
		end)
		if not ok then
			warn(`[StationController] the styled prompts could not be set up (Roblox's own stay): {err}`)
		end
	end
	ProximityPromptService.PromptTriggered:Connect(function(prompt: ProximityPrompt, who: Player)
		if who == player and prompt.Name == "StationPrompt" then
			open(prompt)
		end
	end)
	-- the wallet follows your income while the Sell stand is open (setCoins, the GUI chat's 2026-12-05 addition)
	player:GetAttributeChangedSignal("Coins"):Connect(function()
		if sellPanel and sellGui and sellGui.Enabled and sellPanel.setCoins then
			sellPanel.setCoins(attr("Coins", 0))
		end
	end)
	-- the Sell stand stays open only while you stand at it (the server would refuse a sale anyway)
	local last = 0
	RunService.Heartbeat:Connect(function()
		local now = os.clock()
		if now - last < 0.5 or not sellAt then
			return
		end
		last = now
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local pad = sellAt
		if not root or not root:IsA("BasePart") or not pad or not pad.Parent
			or (root.Position - pad.Position).Magnitude > GameConfig.Stations.sellRange - 2 then
			closeSell()
		end
	end)
end

return StationController
