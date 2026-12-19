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
-- Round 24 (2026-12-05; Max approved proposal R24, "Yes, your picks"), greybox stand-ins for the GUI chat's SHOP cards:
--   * the training ladder's row under Training (the owned step, the next one and what it does to this boulder's Dig
--     Power per smash, Roblox's price, BUY through Shop.PromptProduct: the server checks the order);
--   * the Rainbow Cake's packs of 3 and 10 under the cake's row (the same paid random item: the same Odds button, the
--     same account rule, Roblox's price each);
--   * coin packs (CoinPacks.Quote: the amounts come from the server's own function, the one the grant uses), hidden for
--     an account that may not buy paid random items (bought coins can buy luck), with the two rules in words: bought
--     coins cannot pay a rebirth and do not count on the coins leaderboard.
--   Prices: Controllers/ProductPrice (Roblox's, never stored). On screen in Studio 2026-12-05: the three sets of rows
--   with the server's amounts and "not on sale yet". Not run: a price, a Buy press that prompts (no product exists).
-- S3b (2026-12-10): ShopScreens draws the GUI chat's styled SHOVEL SHOP, SHOP, Upgrades and Snacks and registers them with
-- SetStyled; Open, OpenCake and the greybox HUD button then open those, and this panel stays as the fallback when one
-- cannot be built. Request is the one purchase path both use (one request at a time, the refusal toasts).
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
local PaidMath = require(GameShared:WaitForChild("Pure"):WaitForChild("PaidMath"))
local ProductPrice = require(script.Parent.ProductPrice)

local ShopController = {}
local shopPanel: Panel.Panel? = nil

-- S3b: the styled screens' openers (ShopScreens.Start), nil while a screen does not exist
type Styled = { gear: (() -> ())?, robux: ((string?) -> ())?, upgrades: (() -> ())?, snacks: (() -> ())? }
local styled: Styled = {}

local player = Players.LocalPlayer
local GREEN = Color3.fromRGB(70, 170, 90)
local GREY = Color3.fromRGB(90, 95, 110)
local BLUE = Color3.fromRGB(60, 120, 210)
local MESSAGES: { [string]: string } = {
	NotEnough = "Not enough coins yet.",
	Unavailable = "That is not on sale yet.", -- no Developer Product id yet (GameConfig.ProductIds)
	Restricted = "That is not available on your account.",
	MaxStock = "You have the most of that you can hold.",
	AlreadyOwned = "You already own that step.",
	OutOfOrder = "Buy the step before it first.",
	MaxCoins = "Your coins are almost at the most: that pack would not fit.",
	NotReady = "One moment: your save is still loading.",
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
-- Round 24: the training ladder's row, the cake packs' row and the coin packs' rows
type TrainRow = { label: TextLabel, buy: TextButton }
local train: TrainRow? = nil
type CakePackRow = { label: TextLabel, odds: TextButton, buttons: { TextButton } }
local cakePacks: CakePackRow? = nil
type CoinRow = { id: string, hours: number, label: TextLabel, buy: TextButton }
local coinRows: { CoinRow } = {}
local coinNote: TextLabel? = nil
local coinQuote: { [string]: any }? = nil -- CoinPacks.Quote
local coinFetching = false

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
		local now = `<b>Fence {rooms - GameConfig.Burrow.startRooms + 1}</b>  {cap} spots` -- fence levels (2026-12-18)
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
		return `<font color="#c8f0c8">Your luck is already at the most (x{Ui.luck(GameConfig.Roll.maxLuck)})</font>`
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

-- The training ladder's row: the owned step, the next one, what it does to this boulder, Roblox's price.
local function trainingNext(): (number, number?, string?)
	local T = GameConfig.Training
	local owned = PaidMath.owned(T.steps, attr("TrainingMultiplier", 1))
	local index, multiplier = PaidMath.nextStep(T.steps, owned)
	return owned, multiplier, if index then T.productKeys[index] else nil
end

local function refreshTraining()
	local row = train
	if not row then
		return
	end
	local T = GameConfig.Training
	local owned, nextOne, key = trainingNext()
	local boulder = GameConfig.Smash.boulders[math.clamp(attr("BoulderTier", 1), 1, #GameConfig.Smash.boulders)]
	local lines = { `<b>Training boost</b>  {if owned > 1 then `x{owned} Dig Power per smash` else "none bought yet"}` }
	if nextOne and key then
		table.insert(lines, `<font color="#9fd6ff">Next: x{nextOne}  ({boulder.name}: +{Ui.number(boulder.perSmash * owned)} -> +{Ui.number(boulder.perSmash * nextOne)} Dig Power per smash)</font>`)
		table.insert(lines, `Kept for good, also when you rebirth. Bought in order, up to x{T.steps[#T.steps]}.`)
		local price = ProductPrice.get(key)
		row.buy.Text = if price and T.enabled then `Buy x{nextOne}\nR$ {price}` else "Not on\nsale yet"
		row.buy.BackgroundColor3 = if price and T.enabled then GREEN else GREY
	else
		table.insert(lines, `<font color="#ffd36b">The top step: x{owned} for good, also when you rebirth.</font>`)
		row.buy.Text = "MAX"
		row.buy.BackgroundColor3 = GREY
	end
	row.label.Text = table.concat(lines, "\n")
end

local function hoursText(hours: number): string
	if hours >= 48 and hours % 24 == 0 then
		return `{hours // 24} days`
	end
	return if hours == 1 then "1 hour" else `{hours} hours`
end

-- The coin packs' rows: amounts from the server (the grant's own function), prices from Roblox.
local function refreshCoins()
	local q = coinQuote
	local allowed = attr("PaidRandomAllowed", false) == true
	local amounts: { [string]: any } = {}
	for _, pack in (if q then q.packs else {}) :: { any } do
		amounts[pack.id] = pack
	end
	for _, row in coinRows do
		local pack = amounts[row.id]
		local price = ProductPrice.get(row.id)
		local lines = { `<b>{hoursText(row.hours)} of your income</b>  {if pack then `+{Ui.number(pack.amount)} coins` else "..."}` }
		if not allowed then
			lines = { `<b>{hoursText(row.hours)} of your income</b>  not available on your account` }
		elseif q and q.floor then
			table.insert(lines, "Your plot earns little yet: this is the smallest size a pack can be.")
		elseif pack and not pack.fits then
			table.insert(lines, "Your coins are almost at the most: this pack would not fit.")
		end
		row.label.Text = table.concat(lines, "\n")
		row.buy.Visible = allowed
		local onSale = price ~= nil and q ~= nil and q.enabled == true
		row.buy.Text = if onSale then `Buy\nR$ {price}` else "Not on\nsale yet"
		row.buy.BackgroundColor3 = if onSale and pack and pack.fits then GREEN else GREY
	end
	local note = coinNote
	if note then
		local bought = attr("CoinsBought", 0)
		note.Text = `Bought coins buy gear and snacks. They cannot pay a rebirth and do not count on the coins leaderboard.{if bought > 0 then ` You hold {Ui.number(bought)} bought coins: they are spent first.` else ""}`
	end
end

local function fetchCoins()
	if coinFetching or #coinRows == 0 then
		return
	end
	coinFetching = true
	task.spawn(function()
		local result = Net.Request("CoinPacks.Quote")
		coinQuote = if result.ok then result.data else nil
		coinFetching = false
		refreshCoins()
	end)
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
	local lines = { `<b>Lucky Boost</b>  x{L.multiplier} luck on every throw for {mmss(L.seconds)} (it counts down while you play)` }
	if not allowed then
		lines = { "<b>Lucky Boost</b>  not available on your account" }
	elseif p then
		if p.extends then
			table.insert(lines, `Adds {mmss(L.seconds)} to your Lucky Boost: luck stays x{Ui.luck(p.luckNow)} ({mmss(attr("LuckyHourLeft", 0))} left)`)
		else
			table.insert(lines, `<font color="#c8f0c8">{p.animal} ({p.layer}): {p.now} -> {p.after}   luck x{Ui.luck(p.luckNow)} -> x{Ui.luck(p.luckWith)}{if p.uncapped then "" else ` (most x{p.cap})`}</font>`)
		end
		if p.maxed then
			table.insert(lines, "You have the most Lucky Boost time you can hold.")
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
	local lines = { if GameConfig.Roll.mode == "rarestFirst"
		then "<b>Rainbow Cake</b>  one throw: x100 luck, and a PERFECT dig"
		else "<b>Rainbow Cake</b>  one throw: x100 luck past the luck cap, and a PERFECT dig" }
	if p then
		table.insert(lines, `<font color="#f0c8f0">{p.animal} ({p.layer}): {p.now} -> {p.after}   luck x{Ui.luck(p.luckNow)} -> x{Ui.luck(p.luckWith)}</font>`)
	end
	table.insert(lines, `Free: one every {R.freeEveryThrows} throws. You have {free} free{if allowed then `, {paid} bought` else ""}.`)
	row.label.Text = table.concat(lines, "\n")
	row.buy.Visible = allowed
	row.buy.Text = if cakePrice then `Buy\nR$ {cakePrice}` else "Not on\nsale yet"
	row.buy.BackgroundColor3 = if cakePrice and free + paid < R.maxOwned then GREEN else GREY
	-- Round 24: the packs (the same cake, the same rules; each its own product with Roblox's own price)
	local packs = cakePacks
	if packs then
		packs.label.Text = if allowed
			then "<b>Rainbow Cake packs</b>  the same cake, more in one purchase\nThe same odds as one cake: the Odds button shows them."
			else "<b>Rainbow Cake packs</b>  not available on your account"
		packs.odds.Visible = allowed
		for i, pack in R.packs :: { any } do
			local button = packs.buttons[i]
			if button then
				local price = ProductPrice.get(pack.productKey)
				button.Visible = allowed
				button.Text = if price then `{pack.count} cakes\nR$ {price}` else `{pack.count} cakes\nnot on sale`
				button.BackgroundColor3 = if price and free + paid + pack.count <= R.maxOwned then GREEN else GREY
			end
		end
	end
end

-- Roblox's price for the Rainbow Cake (nil: no product id yet, or Roblox did not answer). Yields.
local function lookUpCakePrice(): number?
	local product = LihFolkConfig.Receipts.products[GameConfig.RainbowCake.productKey]
	local id = if product then product.id else 0
	if id <= 0 then
		return nil
	end
	local ok, info = pcall(function()
		return (MarketplaceService :: any):GetProductInfoAsync(id, Enum.InfoType.Product)
	end)
	if not ok then
		ok, info = pcall(function()
			return MarketplaceService:GetProductInfo(id, Enum.InfoType.Product)
		end)
	end
	if ok and type(info) == "table" and type(info.PriceInRobux) == "number" then
		return info.PriceInRobux
	end
	return nil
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
		cakePrice = lookUpCakePrice()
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
		refreshTraining()
		fetchCoins()
		-- Roblox's prices for round 24's products (asked once each; nil while a product has no id)
		local keys = table.clone(GameConfig.Training.productKeys)
		for _, pack in GameConfig.RainbowCake.packs do
			table.insert(keys, pack.productKey)
		end
		for _, pack in GameConfig.CoinPacks.packs do
			table.insert(keys, pack.id)
		end
		ProductPrice.load(keys, function()
			refreshTraining()
			refreshCake()
			refreshCoins()
		end)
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
	-- Round 24: the training ladder (Robux). The server checks the order at the prompt; a step is kept for good.
	do
		local label, buttons = Panel.row(panel, nextOrder(), 1, 84)
		train = { label = label, buy = buttons[1] }
		buttons[1].Activated:Connect(function()
			local _, _, key = trainingNext()
			if key then
				request("Shop.PromptProduct", key)
			end
		end)
		for _, name in { "TrainingMultiplier", "BoulderTier" } do
			player:GetAttributeChangedSignal(name):Connect(function()
				if panel.frame.Visible then
					refreshTraining()
				end
			end)
		end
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
		local label, list = Panel.row(panel, nextOrder(), buttons, if id == "None" then nil else 84)
		local row: SnackRow = { id = id, label = label, use = list[buttons] }
		-- Each snack's own odds, before buying it (the styled Odds panel has no snack tabs; round 25). A narrow
		-- button left of the row's own, with the text block made that much narrower.
		local oddsWidth = 0.1
		label.Size = UDim2.new(1 - buttons * 0.2 - 0.03 - oddsWidth - 0.015, 0, 1, -8)
		local odds = Ui.button({
			Name = "Odds",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1 - buttons * 0.2 - 0.01, 0, 0.5, 0),
			Size = UDim2.new(oddsWidth, 0, 0, 48),
			Text = "Odds",
			TextScaled = false,
			TextSize = 14,
			BackgroundColor3 = Color3.fromRGB(60, 150, 255),
			ZIndex = 23,
		}, label.Parent)
		Ui.corner(odds, 0.2)
		odds.Activated:Connect(function()
			HudController.OpenOdds(nil, id)
		end)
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
		task.spawn(function()
			cakePrice = lookUpCakePrice() -- the dig bar's cake slot shows it while none are owned
		end)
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
	-- Round 24: the Rainbow Cake's packs, right under the cake's own row (its effect line and its Odds come first)
	do
		local R = GameConfig.RainbowCake
		local label, buttons = Panel.row(panel, nextOrder(), 1 + #R.packs, 84)
		buttons[1].Text = "Odds"
		buttons[1].Activated:Connect(function()
			HudController.OpenOdds(nil, if attr("PaidRandomAllowed", false) == true then R.paidId else R.freeId)
		end)
		local list = {}
		for i, pack in R.packs do
			local button = buttons[i + 1]
			table.insert(list, button)
			button.Activated:Connect(function()
				request("Shop.PromptProduct", pack.productKey)
			end)
		end
		cakePacks = { label = label, odds = buttons[1], buttons = list }
	end
	-- Round 24: coin packs (Robux). Hours of your own income; the amounts come from the server.
	if GameConfig.CoinPacks.enabled then
		Panel.heading(panel, nextOrder(), "Coins  (Robux)")
		for _, pack in GameConfig.CoinPacks.packs do
			local label, buttons = Panel.row(panel, nextOrder(), 1)
			local row: CoinRow = { id = pack.id, hours = pack.hours, label = label, buy = buttons[1] }
			table.insert(coinRows, row)
			row.buy.Activated:Connect(function()
				request("Shop.PromptProduct", pack.id)
			end)
		end
		local note = Panel.heading(panel, nextOrder(), "")
		note.TextSize = 14
		note.TextWrapped = true
		note.Size = UDim2.new(1, -10, 0, 56)
		coinNote = note
		for _, name in { "IncomePerSecond", "CoinMultiplier", "PaidRandomAllowed", "CoinsBought" } do
			player:GetAttributeChangedSignal(name):Connect(function()
				if panel.frame.Visible then
					fetchCoins()
				end
			end)
		end
	end
	MarketplaceService.PromptProductPurchaseFinished:Connect(function(userId: number, _productId: number, purchased: boolean)
		if purchased and userId == player.UserId then
			task.delay(1, function()
				refreshTraining()
				fetchCoins()
			end)
		end
	end)
	-- the commons rule (Max, 2026-12-08): luck divides only Roll.luckyFrom and rarer
	local lucky = if GameConfig.Roll.luckyFrom then `{GameConfig.Roll.luckyFrom} and rarer animals` else "rarer animals"
	local footer = Panel.heading(panel, nextOrder(), `Shovels and snacks raise your luck: {lucky} more often. Luck never makes anything certain. Exact odds: the Odds button. Deeper layers open only by training at the boulder.`)
	footer.TextSize = 14
	footer.TextWrapped = true -- several lines: it must never be cut off on a phone
	footer.Size = UDim2.new(1, -10, 0, 72)

	HudController.AddButton("Shop", Color3.fromRGB(64, 200, 96), function()
		local gear = styled.gear
		if gear then
			gear()
		else
			Panel.toggle(panel)
		end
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
	refreshTraining()
	refreshCoins()
end

-- Opens a shop (the hub's stations and the HUD call this): "gear" the SHOVEL SHOP (default), "robux" the SHOP,
-- "upgrades" the Upgrade workshop, "snacks" the snack picker. Without the styled screen, the greybox panel (it holds them
-- all).
function ShopController.Open(which: string?)
	local key = which or "gear"
	local opener = (styled :: any)[key]
	if opener then
		opener()
		return
	end
	if shopPanel then
		Panel.open(shopPanel)
	end
end

-- S3b: ShopScreens registers the styled screens it built.
function ShopController.SetStyled(openers: Styled)
	styled = openers
end

-- S3b: the one purchase path (the styled screens use it too): one request at a time; a refusal shows its toast.
function ShopController.Request(name: string, ...: any): any
	return request(name, ...)
end

-- The Rainbow Cake's Roblox price for the dig bar's snack slot (nil: not known yet, or the product has no id yet).
function ShopController.CakePrice(): number?
	return cakePrice
end

-- The dig bar's BUY (the Rainbow Cake tapped with none left): opens the shop at the cake's row, where its effect, the
-- odds as they would be with it and the Odds button come before Roblox's prompt (the paid-random rules). This never
-- prompts by itself: the row's Buy button does.
function ShopController.OpenCake()
	local robux = styled.robux
	if robux then
		robux("RainbowCake") -- the SHOP on BOOSTS, scrolled to the cake's card
		return
	end
	local panel = shopPanel
	if not panel then
		return
	end
	Panel.open(panel)
	local row = cake
	if not row then
		return
	end
	task.defer(function()
		local frame = row.label.Parent
		if not frame or not frame:IsA("GuiObject") then
			return
		end
		local list = panel.list
		local y = frame.AbsolutePosition.Y - list.AbsolutePosition.Y + list.CanvasPosition.Y - 40 -- its heading too
		list.CanvasPosition = Vector2.new(0, math.max(0, y))
	end)
end

return ShopController
