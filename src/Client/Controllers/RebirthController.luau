--!strict
-- Dig for Animals: RebirthController (client, greybox)
-- Install: StarterPlayerScripts/Client/Controllers/RebirthController (ModuleScript)
--
-- The Rebirth panel: what you have now against what you will have after, with
-- every reset line tagged RESETS and every kept thing listed, so nobody
-- rebirths without seeing the cost (vault: Rebirth and Prestige System End to
-- End). The numbers come from RebirthMath, the same module the server charges
-- with. The button needs a second tap to confirm. Since decision Q18 Dig Power
-- is what opens biomes, so the panel says a rebirth sends you back to the first
-- biome, and the button waits until Rebirth.needsBiome is open (S1: it was a layer).
-- Status: run in Studio (Phase 2; the Q18 lines and the locked needsLayer button on screen 2026-11-26); the unlocked button and a rebirth from it not run.
-- Round 24 (2026-12-05): bought coins (the CoinsBought attribute, coin packs) are left out of what can pay a rebirth,
-- and the kept list names the training boost. The server's refusal run 2026-12-05; the panel's lines not looked at.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("LihFolk")
local GameShared = ReplicatedStorage:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local Feedback = require(Shared:WaitForChild("Feedback"))
local GameConfig = require(GameShared:WaitForChild("GameConfig")) :: any
local RebirthMath = require(GameShared:WaitForChild("Pure"):WaitForChild("RebirthMath"))
local Ui = require(script.Parent.Ui)
local Panel = require(script.Parent.Panel)
local HudController = require(script.Parent.HudController)
local Juice = require(script.Parent.Juice)
local Sfx = require(script.Parent.Sfx)
local World = require(script.Parent.World)

local RebirthController = {}
local rebirthPanel: Panel.Panel? = nil
local styledOpen: (() -> ())? = nil -- S3b: the GUI chat's Rebirth screen (ShopScreens), when it was built

local player = Players.LocalPlayer
local RED = "#ff8a7a"
local KEEP = "#9fe69f"
local MESSAGES: { [string]: string } = {
	NotEnough = "Not enough coins yet.",
	Busy = "Finish your dive (and any burrow choice) first.",
	MaxReached = "You have reached the last rebirth.",
	NeedsLayer = "Open the Magma Core first: train at the boulder.",
	BoughtCoins = "Bought coins cannot pay a rebirth. Earn the rest by playing.",
}
local LINES = 8

local function attr(name: string, default: any): any
	local value = player:GetAttribute(name)
	return if value == nil then default else value
end

function RebirthController.Start()
	local gui = Ui.screen("Rebirth", 3)
	local panel = Panel.new(gui, "RebirthPanel", Color3.fromRGB(176, 96, 246))
	rebirthPanel = panel
	local lines = {}
	for i = 1, LINES do
		local label = Ui.label({
			Size = UDim2.new(1, -10, 0, 30),
			LayoutOrder = i,
			TextScaled = false,
			TextSize = 18,
			RichText = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			Font = Enum.Font.GothamMedium,
			TextStrokeTransparency = 1,
			ZIndex = 22,
		}, panel.list)
		lines[i] = label
	end
	local keeps = Ui.label({
		Size = UDim2.new(1, -10, 0, 52),
		LayoutOrder = LINES + 1,
		TextScaled = false,
		TextSize = 16,
		TextWrapped = true,
		RichText = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.Gotham,
		TextStrokeTransparency = 1,
		ZIndex = 22,
	}, panel.list)
	local button = Ui.button({ Size = UDim2.new(1, -10, 0, 64), LayoutOrder = LINES + 2, TextScaled = false, TextSize = 22, ZIndex = 22 }, panel.list)
	Ui.corner(button, 0.2)

	local confirmUntil = 0

	-- The layer that must be open first (0 = none), and whether it is.
	local function layerReady(): (boolean, any)
		local needs = GameConfig.Rebirth.needsBiome or 0
		return needs <= 0 or attr("OpenLayer", 1) >= needs, World.rows()[needs]
	end

	local function refresh()
		local n = attr("Rebirths", 0)
		local cost = RebirthMath.cost(n, GameConfig.Rebirth)
		local coins = attr("Coins", 0)
		-- Round 24: bought coins (coin packs) cannot pay a rebirth; the server checks the same sum.
		local bought = math.clamp(attr("CoinsBought", 0), 0, coins)
		local own = coins - bought
		local now, after = RebirthMath.multiplier(n, GameConfig.Rebirth), RebirthMath.multiplier(n + 1, GameConfig.Rebirth)
		panel.title.Text = if cost then `Rebirth {n + 1}` else "Rebirth"
		if not cost then
			lines[1].Text = "You have done every rebirth there is."
			for i = 2, LINES do
				lines[i].Text = ""
			end
			keeps.Text = ""
			button.Text = "MAX"
			button.BackgroundColor3 = Color3.fromRGB(90, 95, 110)
			return
		end
		local ready, needed = layerReady()
		lines[1].Text = `<b>Coins per second</b>   x{Ui.number(now)}  ->  <font color="{KEEP}"><b>x{Ui.number(after)}</b></font>   forever`
		lines[2].Text = if GameConfig.Rebirth.boostsSmash then `<b>Training</b>   x{Ui.number(now)}  ->  <font color="{KEEP}"><b>x{Ui.number(after)}</b></font>   forever` else ""
		lines[3].Text = if bought > 0
			then `<b>Costs</b>   {Ui.number(cost)} coins   (you have {Ui.number(own)}; your {Ui.number(bought)} bought coins cannot pay a rebirth)`
			else `<b>Costs</b>   {Ui.number(cost)} coins   (you have {Ui.number(coins)})`
		lines[4].Text = if needed
			then `<b>Needs</b>   the {needed.name} open   {if ready then `<font color="{KEEP}"><b>DONE</b></font>` else `<font color="{RED}"><b>train at the boulder</b></font>`}`
			else ""
		lines[5].Text = `Coins   {Ui.number(coins)}  ->  0   <font color="{RED}"><b>RESETS</b></font>`
		lines[6].Text = `Dig Power   {Ui.number(attr("DigPower", 0))}  ->  {GameConfig.Dig.startPower}   <font color="{RED}"><b>RESETS: you dig from {World.rows()[1].name} again</b></font>`
		lines[7].Text = `Burrow animals   {attr("BurrowCount", 0)}  ->  0   <font color="{RED}"><b>RESETS</b></font>`
		lines[8].Text = `Snacks   all  ->  none   <font color="{RED}"><b>RESETS</b></font>`
		keeps.Text = `<font color="{KEEP}"><b>You keep:</b> your shovels and their luck, your lantern and cage, your boulder{if attr("TrainingMultiplier", 1) > 1 then ` and your x{attr("TrainingMultiplier", 1)} training` else ""}, your burrow rooms, your animal index and your Personal Record.</font>`
		if not ready and needed then
			button.Text = `Open the {needed.name} first`
			button.BackgroundColor3 = Color3.fromRGB(90, 95, 110)
		elseif os.clock() < confirmUntil then
			button.Text = "Tap again to rebirth"
			button.BackgroundColor3 = Color3.fromRGB(220, 120, 40)
		elseif own >= cost then
			button.Text = "Rebirth"
			button.BackgroundColor3 = Color3.fromRGB(180, 90, 220)
		else
			button.Text = `Need {Ui.number(cost - own)} more coins`
			button.BackgroundColor3 = Color3.fromRGB(90, 95, 110)
		end
	end
	panel.onOpen = function()
		confirmUntil = 0
		refresh()
	end

	button.Activated:Connect(function()
		local cost = RebirthMath.cost(attr("Rebirths", 0), GameConfig.Rebirth)
		if not cost or attr("Coins", 0) - math.max(attr("CoinsBought", 0), 0) < cost or not layerReady() then
			return
		end
		if os.clock() >= confirmUntil then
			confirmUntil = os.clock() + 3
			refresh()
			task.delay(3.1, refresh)
			return
		end
		confirmUntil = 0
		local result = Net.Request("Rebirth.Request")
		if result.ok then
			Sfx.play("Rebirth")
			panel.frame.Visible = false
			HudController.Banner(`Rebirth {result.data.rebirths}!  Coins x{Ui.number(result.data.multiplier)} forever`, Color3.fromRGB(220, 170, 255), 3)
		else
			HudController.Banner(MESSAGES[result.code] or Feedback.Text(result.code), Color3.fromRGB(255, 200, 120), 2)
		end
		refresh()
	end)

	-- Anyone's rebirth: a light pillar over their plot, seen by the whole server.
	Net.On("Rebirth.Fx", function(userId: number, _count: number)
		-- S3b: OTHERS' EFFECTS off (Settings) shows only your own pillar
		if userId ~= player.UserId and player:GetAttribute("Setting_OthersEffects") == false then
			return
		end
		for index = 1, World.plotCount() do
			local owner = World.owner(index)
			local model = World.plotModel(index)
			if owner and owner.UserId == userId and model then
				Juice.pillar(model:GetPivot().Position + Vector3.new(0, 2, 0), Color3.fromRGB(230, 170, 255))
			end
		end
	end)

	HudController.AddButton("Rebirth", Color3.fromRGB(176, 96, 246), function()
		local styled = styledOpen
		if styled then
			styled()
		else
			Panel.toggle(panel)
		end
	end, "★")
	for _, name in { "Coins", "CoinsBought", "Rebirths", "DigPower", "BurrowCount", "OpenLayer" } do
		player:GetAttributeChangedSignal(name):Connect(function()
			if panel.frame.Visible then
				refresh()
			end
		end)
	end
end

-- Opens the panel (the hub's rebirth shrine calls this).
function RebirthController.Open()
	local styled = styledOpen
	if styled then
		styled()
		return
	end
	if rebirthPanel then
		Panel.open(rebirthPanel)
	end
end

-- S3b: ShopScreens registers the styled Rebirth screen; the HUD, the shrine and Open then open it.
function RebirthController.SetStyled(open: () -> ())
	styledOpen = open
end

return RebirthController
