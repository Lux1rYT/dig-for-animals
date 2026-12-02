--!strict
-- Dig for Animals: ShopController (client, greybox)
-- Install: StarterPlayerScripts/Client/Controllers/ShopController (ModuleScript)
--
-- The Shop panel: the next boulder (Training), shovel, lantern, cage and
-- burrow room, and the snacks (buy, and pick the one the next dive uses). Prices and effects come
-- from the shared GameConfig through GearMath, the same functions the server
-- charges with; the server checks everything again. A Buy button is only
-- green when the exact coin balance covers the exact price.
-- Decision Q18: a shovel's only stat is luck. Its row shows the luck and, from
-- the server (Den.Preview, the roll's own maths), how the next shovel changes
-- the chance of the rarest animal in the deepest open layer.
-- D1 (2026-12-02): the Habitat and Backpack rows replace the lantern and cage rows (the Upgrade workshop's stand-in);
-- the room row reads as plot spots. Reviewed, not run.
-- Lucky Hour (2026-12-02, a greybox stand-in for the GUI chat's Robux SHOP card): a "Boosts (Robux)" row with the effect
-- before and after (LuckyHour.Preview, the roll's own maths), ODDS (the Odds panel with the boost applied, before
-- buying), the price from Roblox (GetProductInfoAsync; never stored) and BUY through the LihFolk prompt path
-- (Shop.PromptProduct: the PolicyService gate and the prompt check run on the server). Hidden for an account that may
-- not buy paid random items (PaidRandomAllowed). Reviewed, not run.
-- The Rainbow Cake (2026-12-02, also a stand-in): its row shows the effect before and after (Den.PreviewSnack, the roll's
-- own maths), ODDS (the Odds panel on the cake's tab: its x100 past the cap), Roblox's price and BUY through
-- Shop.PromptProduct; restricted accounts see only the free line (one every RainbowCake.freeEveryThrows throws) and the
-- free cake's odds. Reviewed, not run.
-- Status: run in Studio (Phase 2; on screen 2026-11-26: the Training and luck rows, the shovel preview, buying and using a Carrot). Not clicked on screen: the gear rows and the Training-row Buy.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("LihFolk")
local GameShared = ReplicatedStorage:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local Feedback = require(Shared:WaitForChild("Feedback"))
local GameConfig = require(GameShared:WaitForChild("GameConfig")) :: any
local GearMath = require(GameShared:WaitForChild("Pure"):WaitForChild("GearMath"))
local Ui = require(script.Parent.Ui)
local Panel = require(script.Parent.Panel)
local HudController = require(script.Parent.HudController)
local Sfx = require(script.Parent.Sfx)
local LihFolkConfig = require(ReplicatedStorage:WaitForChild("LihFolkConfig")) :: any

local ShopController = {}
local shopPanel: Panel.Panel? = nil

local player = Players.LocalPlayer
local GREEN = Color3.fromRGB(70, 170, 90)
local GREY = Color3.fromRGB(90, 95, 110)
local BLUE = Color3.fromRGB(60, 120, 210)
local MESSAGES: { [string]: string } = {
	NotEnough = "Not enough coins yet.",
	Unavailable = "Lucky Hour is not on sale yet.", -- no Developer Product id in LihFolkConfig yet
	Restricted = "Lucky Hour is not available on your account.",
	MaxStock = "You have the most Lucky Hour time you can hold.",
	MaxLuck = "Your luck is already at the most.",
	MaxReached = "That is the best one.",
	NotOwned = "Buy one first.",
	Busy = "Not right now.",
	Diving = "Finish your dive first.",
}

type GearRow = { kind: string, label: TextLabel, buy: TextButton }
type SnackRow = { id: string, label: TextLabel, buy1: TextButton?, buy10: TextButton?, use: TextButton }

local gearRows: { GearRow } = {}
local snackRows: { SnackRow } = {}
local busy = false
local preview: { [string]: any }? = nil -- the server's next-shovel preview (Den.Preview)
type LuckyRow = { label: TextLabel, odds: TextButton, buy: TextButton, heading: TextLabel }
local lucky: LuckyRow? = nil
local luckyPreview: { [string]: any }? = nil -- LuckyHour.Preview
local luckyPrice: number? = nil -- Robux, from GetProductInfoAsync (nil: not on sale yet)
local luckyFetching = false
type CakeRow = { label: TextLabel, odds: TextButton, buy: TextButton }
local cake: CakeRow? = nil
local cakePreview: { [string]: any }? = nil
local cakePrice: number? = nil
local cakeFetching = false
local fetching = false

local function attr(name: string, default: any): any
	local value = player:GetAttribute(name)
	return if value == nil then default else value
end

local function say(code: string?)
	HudController.Banner(MESSAGES[code or ""] or Feedback.Text(code or "Error"), Color3.fromRGB(255, 200, 120), 1.6)
end

-- Next tier and price for a gear row: (current text, next text, price).
local function gearInfo(kind: string): (string, string?, number?)
	if kind == "Room" then
		local per = GameConfig.Burrow.animalsPerRoom
		local cap = attr("BurrowCapacity", GameConfig.Burrow.startRooms * per)
		local rooms = cap // per
		local price = GearMath.roomPrice(rooms, GameConfig.Burrow)
		local now = `<b>Plot</b>  {cap} spots`
		return now, if price then `{cap + per} spots` else nil, price
	end
	local ladder, tier, stat, unit
	if kind == "Shovel" then
		ladder, tier, stat, unit = GameConfig.Shovels, attr("ShovelTier", 1), "luck", ""
	elseif kind == "Lantern" then
		ladder, tier, stat, unit = GameConfig.Lanterns, attr("LanternTier", 1), "seconds", " s of light per dive"
	elseif kind == "Backpack" then
		ladder, tier, stat, unit = GameConfig.Backpacks, attr("BackpackTier", 1), "size", " animals off the plot"
	elseif kind == "Habitat" then
		ladder, tier, stat, unit = GameConfig.Habitats, attr("HabitatTier", 1), "income", ""
	elseif kind == "Boulder" then
		ladder, tier, stat, unit = GameConfig.Smash.boulders, attr("BoulderTier", 1), "perSmash", " Dig Power per smash"
	else
		ladder, tier, stat, unit = GameConfig.Cages, attr("CageTier", 1), "capacity", " animals per dive"
	end
	tier = math.clamp(tier, 1, #ladder)
	local current = ladder[tier]
	local nextTier = GearMath.nextTier(ladder, tier)
	local function fmt(t: any): string
		if kind == "Shovel" then
			return `Luck x{Ui.luck(t.luck)}`
		elseif kind == "Boulder" then
			return `+{Ui.number(t.perSmash)}{unit}`
		elseif kind == "Habitat" then
			return string.format("x%.2f plot income", t.income)
		end
		return `{t[stat]}{unit}`
	end
	local now = `<b>{current.name}</b>  {fmt(current)}`
	local nextText = if not nextTier then nil elseif kind == "Shovel" then `{nextTier.name}  {fmt(nextTier)}` else `{nextTier.name}: {fmt(nextTier)}`
	return now, nextText, if nextTier then nextTier.price else nil
end

-- The shovel row's third line: what the next shovel does to the rarest animal you can reach.
local function previewLine(): string?
	local p = preview
	if not p or p.top then
		return nil
	end
	if p.atCap then
		return `<font color="#c8f0c8">Your luck is already at the most (x{GameConfig.Luck.cap})</font>`
	end
	return `<font color="#c8f0c8">{p.animal}: {p.now} -> {p.after}</font>`
end

local function refresh()
	local coins = attr("Coins", 0)
	for _, row in gearRows do
		local now, nextText, price = gearInfo(row.kind)
		if price then
			local extra = if row.kind == "Shovel" then previewLine() else nil
			row.label.Text = `{now}\n<font color="#9fd6ff">Next: {nextText}</font>{if extra then "\n" .. extra else ""}`
			row.buy.Text = `Buy\n{Ui.number(price)}`
			row.buy.BackgroundColor3 = if coins >= price then GREEN else GREY
		else
			row.label.Text = `{now}\n<font color="#ffd36b">{if row.kind == "Shovel" then "The luckiest one!" else "The best one!"}</font>`
			row.buy.Text = "MAX"
			row.buy.BackgroundColor3 = GREY
		end
	end
	local equipped = attr("Snack", "None")
	for _, row in snackRows do
		local snack = GameConfig.Snacks[row.id]
		local owned = if row.id == "None" then nil else attr(`SnackStock_{row.id}`, 0)
		local effect = if row.id == "None" then "Free. Just your shovel's luck." else `Luck x{Ui.luck(snack.luck or 1)} for one dive  -  you have {owned}`
		row.label.Text = `<b>{snack.name}</b>{if row.id ~= "None" then `  ({Ui.number(snack.price)} each)` else ""}\n{effect}`
		if row.buy1 and row.buy10 then
			row.buy1.BackgroundColor3 = if coins >= snack.price then GREEN else GREY
			row.buy10.BackgroundColor3 = if coins >= snack.price * GameConfig.SnackShop.maxPerPurchase then GREEN else GREY
		end
		local isOn = equipped == row.id
		row.use.Text = if isOn then "Using" else "Use"
		row.use.BackgroundColor3 = if isOn then BLUE elseif row.id == "None" or (owned or 0) > 0 then GREEN else GREY
	end
end

local function request(name: string, ...: any)
	if busy then
		return
	end
	busy = true
	local result = Net.Request(name, ...)
	busy = false
	if result.code == "Stale" then
		-- The shop was a step behind (another button bought it): just redraw.
	elseif not result.ok then
		say(result.code)
		Sfx.play("Refused")
	else
		Sfx.play("Bought")
	end
	refresh()
	return result
end

local function mmss(seconds: number): string
	local s = math.max(0, math.floor(seconds))
	return string.format("%d:%02d", s // 60, s % 60)
end

-- The Lucky Hour row (a stand-in for the GUI chat's card).
local function refreshLucky()
	local row = lucky
	if not row then
		return
	end
	local L = GameConfig.LuckyHour
	local allowed = attr("PaidRandomAllowed", false) == true
	local p = luckyPreview
	local lines = { `<b>Lucky Hour</b>  x{L.multiplier} luck on every throw for {mmss(L.seconds)} (it counts down while you play)` }
	if not allowed then
		lines = { "<b>Lucky Hour</b>  not available on your account" }
	elseif p then
		if p.extends then
			table.insert(lines, `Adds {mmss(L.seconds)} to your Lucky Hour: luck stays x{Ui.luck(p.luckNow)} ({mmss(attr("LuckyHourLeft", 0))} left)`)
		else
			table.insert(lines, `<font color="#c8f0c8">{p.animal} ({p.layer}): {p.now} -> {p.after}   luck x{Ui.luck(p.luckNow)} -> x{Ui.luck(p.luckWith)} (most x{p.cap})</font>`)
		end
		if p.maxed then
			table.insert(lines, "You have the most Lucky Hour time you can hold.")
		end
	end
	table.insert(lines, `Free: one every {L.freeEveryThrows} throws (next in {attr("LuckyHourFreeIn", L.freeEveryThrows)})`)
	row.label.Text = table.concat(lines, "\n")
	row.buy.Visible = allowed
	row.odds.Visible = allowed
	row.buy.Text = if luckyPrice then `Buy\nR$ {luckyPrice}` else "Not on\nsale yet"
	row.buy.BackgroundColor3 = if luckyPrice and not (p and p.maxed) then GREEN else GREY
end

-- The before/after from the server, and the price from Roblox (regional pricing: never a stored number).
local function fetchLucky()
	if luckyFetching or not lucky then
		return
	end
	luckyFetching = true
	task.spawn(function()
		local result = Net.Request("LuckyHour.Preview")
		luckyPreview = if result.ok then result.data else nil
		local product = LihFolkConfig.Receipts.products[GameConfig.LuckyHour.productKey]
		local id = if product then product.id else 0
		luckyPrice = nil
		if id > 0 then
			local ok, info = pcall(function()
				return (MarketplaceService :: any):GetProductInfoAsync(id, Enum.InfoType.Product)
			end)
			if not ok then
				ok, info = pcall(function()
					return MarketplaceService:GetProductInfo(id, Enum.InfoType.Product)
				end)
			end
			if ok and type(info) == "table" and type(info.PriceInRobux) == "number" then
				luckyPrice = info.PriceInRobux
			end
		end
		luckyFetching = false
		refreshLucky()
	end)
end

-- The Rainbow Cake row (a stand-in for the GUI chat's card).
local function refreshCake()
	local row = cake
	if not row then
		return
	end
	local R = GameConfig.RainbowCake
	local allowed = attr("PaidRandomAllowed", false) == true
	local p = cakePreview
	local free, paid = attr(`SnackStock_{R.freeId}`, 0), attr(`SnackStock_{R.paidId}`, 0)
	local lines = { "<b>Rainbow Cake</b>  one throw: x100 luck past the luck cap, and a PERFECT dig" }
	if p then
		table.insert(lines, `<font color="#f0c8f0">{p.animal} ({p.layer}): {p.now} -> {p.after}   luck x{Ui.luck(p.luckNow)} -> x{Ui.luck(p.luckWith)}</font>`)
	end
	table.insert(lines, `Free: one every {R.freeEveryThrows} throws. You have {free} free{if allowed then `, {paid} bought` else ""}.`)
	row.label.Text = table.concat(lines, "\n")
	row.buy.Visible = allowed
	row.buy.Text = if cakePrice then `Buy\nR$ {cakePrice}` else "Not on\nsale yet"
	row.buy.BackgroundColor3 = if cakePrice and free + paid < R.maxOwned then GREEN else GREY
end

local function fetchCake()
	if cakeFetching or not cake then
		return
	end
	cakeFetching = true
	task.spawn(function()
		local R = GameConfig.RainbowCake
		local allowed = attr("PaidRandomAllowed", false) == true
		local result = Net.Request("Den.PreviewSnack", if allowed then R.paidId else R.freeId)
		cakePreview = if result.ok then result.data else nil
		local product = LihFolkConfig.Receipts.products[R.productKey]
		local id = if product then product.id else 0
		cakePrice = nil
		if id > 0 then
			local ok, info = pcall(function()
				return (MarketplaceService :: any):GetProductInfoAsync(id, Enum.InfoType.Product)
			end)
			if not ok then
				ok, info = pcall(function()
					return MarketplaceService:GetProductInfo(id, Enum.InfoType.Product)
				end)
			end
			if ok and type(info) == "table" and type(info.PriceInRobux) == "number" then
				cakePrice = info.PriceInRobux
			end
		end
		cakeFetching = false
		refreshCake()
	end)
end

-- Asks the server for the next-shovel preview, then redraws.
local function fetchPreview()
	if fetching then
		return
	end
	fetching = true
	task.spawn(function()
		local result = Net.Request("Den.Preview")
		fetching = false
		preview = if result.ok then result.data else nil
		refresh()
	end)
end

function ShopController.Start()
	local gui = Ui.screen("Shop", 3)
	local panel = Panel.new(gui, "ShopPanel", Color3.fromRGB(255, 160, 50))
	shopPanel = panel
	panel.title.Text = "Shop"
	panel.onOpen = function()
		refresh()
		fetchPreview()
		fetchLucky()
		fetchCake()
	end

	local order = 0
	local function nextOrder(): number
		order += 1
		return order
	end
	-- Training first: the boulder (Dig Power per smash) is what opens layers faster.
	Panel.heading(panel, nextOrder(), "Training  (kept when you rebirth)")
	do
		local label, buttons = Panel.row(panel, nextOrder(), 1)
		local row: GearRow = { kind = "Boulder", label = label, buy = buttons[1] }
		table.insert(gearRows, row)
		row.buy.Activated:Connect(function()
			-- The expected tier makes a repeated tap harmless; SmashController shows the boulder's banner.
			request("Gear.Upgrade", "Boulder", math.clamp(attr("BoulderTier", 1), 1, #GameConfig.Smash.boulders) + 1)
		end)
	end
	Panel.heading(panel, nextOrder(), "Gear  (kept when you rebirth)")
	-- D1: Habitat and Backpack in the lantern's and the cage's places
	for _, kind in { "Shovel", "Habitat", "Backpack", "Room" } do
		local label, buttons = Panel.row(panel, nextOrder(), 1, if kind == "Shovel" then 84 else nil)
		local row: GearRow = { kind = kind, label = label, buy = buttons[1] }
		table.insert(gearRows, row)
		row.buy.Activated:Connect(function()
			local result = request("Gear.Upgrade", kind)
			if result and result.ok then
				HudController.Banner(if kind == "Room" then "More plot spots!" else `New {kind:lower()}!`, Color3.fromRGB(150, 235, 150), 1.5)
			end
		end)
	end
	Panel.heading(panel, nextOrder(), "Snacks  (one is used per dive)")
	for _, id in GameConfig.SnackOrder do
		local buttons = if id == "None" then 1 else 3
		local label, list = Panel.row(panel, nextOrder(), buttons)
		local row: SnackRow = { id = id, label = label, use = list[buttons] }
		if id ~= "None" then
			row.buy1, row.buy10 = list[1], list[2]
			list[1].Text = "Buy 1"
			list[2].Text = `Buy {GameConfig.SnackShop.maxPerPurchase}`
			list[1].Activated:Connect(function()
				request("Shop.Buy", `Snack_{id}`, 1)
			end)
			list[2].Activated:Connect(function()
				request("Shop.Buy", `Snack_{id}`, GameConfig.SnackShop.maxPerPurchase)
			end)
		end
		row.use.Activated:Connect(function()
			request("Gear.EquipSnack", id)
		end)
		table.insert(snackRows, row)
	end
	-- Lucky Hour: Robux (the paid-random rules: the effect and the odds with it before the prompt, Roblox's price).
	-- Off with GameConfig.LuckyHour.enabled.
	if GameConfig.LuckyHour.enabled then
		local heading = Panel.heading(panel, nextOrder(), "Boosts  (Robux)")
		local label, buttons = Panel.row(panel, nextOrder(), 2, 96)
		buttons[1].Text = "Odds"
		buttons[1].Activated:Connect(function()
			HudController.OpenOdds("LuckyHour") -- the odds as they would be with it
		end)
		buttons[2].Activated:Connect(function()
			request("Shop.PromptProduct", GameConfig.LuckyHour.productKey)
		end)
		lucky = { label = label, odds = buttons[1], buy = buttons[2], heading = heading }
		for _, name in { "LuckyHourKind", "LuckyHourFreeIn", "PaidRandomAllowed" } do
			player:GetAttributeChangedSignal(name):Connect(function()
				if panel.frame.Visible then
					fetchLucky()
				end
			end)
		end
		MarketplaceService.PromptProductPurchaseFinished:Connect(function(userId: number, _productId: number, purchased: boolean)
			if purchased and userId == player.UserId then
				task.delay(1, fetchLucky)
			end
		end)
	end
	-- The Rainbow Cake: Robux (the paid-random rules: its effect and its odds before the prompt, Roblox's price)
	do
		Panel.heading(panel, nextOrder(), "Rainbow Cake  (Robux)")
		local label, buttons = Panel.row(panel, nextOrder(), 2, 96)
		buttons[1].Text = "Odds"
		buttons[1].Activated:Connect(function()
			local R = GameConfig.RainbowCake
			HudController.OpenOdds(nil, if attr("PaidRandomAllowed", false) == true then R.paidId else R.freeId)
		end)
		buttons[2].Activated:Connect(function()
			request("Shop.PromptProduct", GameConfig.RainbowCake.productKey)
		end)
		cake = { label = label, odds = buttons[1], buy = buttons[2] }
		player.AttributeChanged:Connect(function(name: string)
			if (name == "PaidRandomAllowed" or name:sub(1, 11) == "SnackStock_" or name == "SnackArmed") and panel.frame.Visible then
				fetchCake()
			end
		end)
		MarketplaceService.PromptProductPurchaseFinished:Connect(function(userId: number, _productId: number, purchased: boolean)
			if purchased and userId == player.UserId then
				task.delay(1, fetchCake)
			end
		end)
	end
	local footer = Panel.heading(panel, nextOrder(), "Shovels and snacks raise your luck: rarer animals more often. Luck never makes anything certain. Exact odds: the Odds button. Deeper layers open only by training at the boulder.")
	footer.TextSize = 14
	footer.TextWrapped = true -- several lines: it must never be cut off on a phone
	footer.Size = UDim2.new(1, -10, 0, 72)

	HudController.AddButton("Shop", Color3.fromRGB(64, 200, 96), function()
		Panel.toggle(panel)
	end, "shovel")

	for _, name in { "Coins", "ShovelTier", "LanternTier", "CageTier", "BackpackTier", "HabitatTier", "BoulderTier", "BurrowCapacity", "Snack" } do
		player:GetAttributeChangedSignal(name):Connect(function()
			if panel.frame.Visible then
				refresh()
			end
		end)
	end
	player.AttributeChanged:Connect(function(name: string)
		if name:sub(1, 11) == "SnackStock_" and panel.frame.Visible then
			refresh()
		end
	end)
	-- The preview depends on the shovel, the snack and the deepest open layer.
	for _, name in { "ShovelTier", "Snack", "OpenLayer" } do
		player:GetAttributeChangedSignal(name):Connect(function()
			if panel.frame.Visible then
				fetchPreview()
			end
		end)
	end
	refresh()
end

-- Opens the panel (the hub's gear shop and snack stand call this).
function ShopController.Open()
	if shopPanel then
		Panel.open(shopPanel)
	end
end

return ShopController
