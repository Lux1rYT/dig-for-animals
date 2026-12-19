--!strict
-- Dig for Animals: ShopScreens (client controller)
-- Install: StarterPlayerScripts/Client/Controllers/ShopScreens (ModuleScript)
--
-- S3b (2026-12-10; the Christmas launch plan's critical path): the GUI chat's styled shop screens in place of the
-- greybox Shop and Rebirth panels. Display and wiring only: every price, tier and rule comes from the shared GameConfig
-- (the same tables the server charges with) or from a server reply, and every purchase goes through the same remotes
-- the greybox used (ShopController.Request: one request at a time, the refusal toasts). The server checks it all again.
--   * Gui/Shop "gear", the SHOVEL SHOP (HUD SHOVELS, the Gear station): SHOVELS and BOULDERS, bought in order with coins
--     (Gear.Upgrade with the tier it should end on, so a repeated tap is harmless).
--   * Gui/Shop "robux", the SHOP (HUD SHOP): BOOSTS (Lucky Hour, the Rainbow Cake and its packs, the training ladder),
--     COINS (coin packs), PASSES (none exist yet: the tab says so) and CODES (no codes yet: REDEEM says so). Prices are
--     Roblox's (ProductPrice); an item with no product id says NOT ON SALE. Accounts that may not buy paid random items
--     see no Lucky Hour or coin pack cards and the Rainbow Cake's restricted card (the R24 rules). GIFT: coming soon.
--   * Gui/Upgrades (the Upgrade station): BACKPACK, HABITAT, PLOT SPACE.
--   * Gui/Snacks (the Snack Shop station): pick one snack for the next throw, or buy one.
--   * Gui/Rebirth and Gui/RebirthDone (HUD REBIRTH, the Rebirth station): two taps, then the celebration.
-- A screen re-renders only when what it shows changes (its state without the wallet numbers); the wallet's coins, luck and
-- Dig Power are written straight into its labels, so income ticks never rebuild the cards or scroll the list. Each
-- screen is built in its own pcall: one that fails leaves the greybox panel in its place.
-- Status: written 2026-12-10; see the scripting plan's S3b section for what ran in Studio.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local MarketplaceService = game:GetService("MarketplaceService")

local Shared = ReplicatedStorage:WaitForChild("LihFolk")
local GameShared = ReplicatedStorage:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local Feedback = require(Shared:WaitForChild("Feedback"))
local GameConfig = require(GameShared:WaitForChild("GameConfig")) :: any
local GearMath = require(GameShared:WaitForChild("Pure"):WaitForChild("GearMath"))
local PaidMath = require(GameShared:WaitForChild("Pure"):WaitForChild("PaidMath"))
local RebirthMath = require(GameShared:WaitForChild("Pure"):WaitForChild("RebirthMath"))
local Ui = require(script.Parent.Ui)
local HudController = require(script.Parent.HudController)
local ShopController = require(script.Parent.ShopController)
local RebirthController = require(script.Parent.RebirthController)
local ProductPrice = require(script.Parent.ProductPrice)
local Sfx = require(script.Parent.Sfx)
local World = require(script.Parent.World)
local PanelManager = require(script.Parent.PanelManager)

local Gui = script.Parent.Parent:WaitForChild("Gui")

local ShopScreens = {}

local player = Players.LocalPlayer

local function attr(name: string, default: any): any
	local value = player:GetAttribute(name)
	return if value == nil then default else value
end

local function toast(text: string, ok: boolean?)
	HudController.Banner(text, if ok then Color3.fromRGB(150, 235, 150) else Color3.fromRGB(255, 200, 120), 1.6)
end

local function rgb(c: { number }?): Color3?
	return if c then Color3.fromRGB(c[1], c[2], c[3]) else nil
end

local function mmss(seconds: number): string
	local s = math.max(0, math.floor(seconds))
	return string.format("%d:%02d", s // 60, s % 60)
end

-- A stable text of a state table, for "did anything on the cards change?". Keys sorted; Color3 and numbers as text.
local function signature(value: any, skip: { [string]: boolean }?): string
	local t = typeof(value)
	if t ~= "table" then
		return tostring(value)
	end
	local keys = {}
	for k in value do
		if not (skip and skip[k]) then
			table.insert(keys, tostring(k))
		end
	end
	table.sort(keys)
	local parts = table.create(#keys)
	for _, k in keys do
		local v = value[k]
		if v == nil then
			v = value[tonumber(k) :: any]
		end
		table.insert(parts, k .. "=" .. signature(v))
	end
	return "{" .. table.concat(parts, ",") .. "}"
end

---------------------------------------------------------------------------
-- One styled panel in its own ScreenGui (the OddsScreens pattern)
---------------------------------------------------------------------------

type Screen = {
	name: string,
	gui: ScreenGui,
	panel: any,
	build: () -> any, -- the state now
	skip: { [string]: boolean }?, -- state keys that are only the wallet (not part of the signature)
	wallet: ((any) -> boolean)?, -- writes the wallet numbers straight into the labels; false: not found, set() instead
	last: string?,
	state: any,
	keep: ((old: any, new: any) -> ())?, -- carries what the panel changed on its own state (the open tab, armed)
	onOpen: (() -> ())?, -- fetches what the screen needs from the server (the SHOP's previews and prices)
}

local screens: { [string]: Screen } = {}
local Device: any = nil

local function isOpen(s: Screen): boolean
	return s.gui.Enabled and s.panel.root.Visible
end

-- Every scrolling list's position, so a re-render keeps the player's place.
local function scrolls(root: Instance): { [ScrollingFrame]: Vector2 }
	local out = {}
	for _, d in root:GetDescendants() do
		if d:IsA("ScrollingFrame") then
			out[d] = d.CanvasPosition
		end
	end
	return out
end

local function render(s: Screen, force: boolean?)
	local ok, err = pcall(function()
		local state = s.build()
		if s.state and s.keep then
			s.keep(s.state, state)
		end
		local sig = signature(state, s.skip)
		if not force and sig == s.last then
			-- only the wallet moved: its labels, and the panel's own copy of the state (a tab tap re-renders from it)
			if s.wallet and s.wallet(state) then
				local stored = s.state
				if stored then
					for key in s.skip or {} do
						stored[key] = state[key]
					end
				end
				return
			end
		end
		local kept = if force then nil else scrolls(s.panel.root)
		s.last = sig
		s.state = state
		s.panel.set(state)
		if kept then
			task.defer(function()
				for frame, at in kept do
					if frame.Parent then
						frame.CanvasPosition = at
					end
				end
			end)
		end
	end)
	if not ok then
		warn(`[ShopScreens] {s.name} could not be drawn: {err}`)
	end
end

local function openScreen(s: Screen)
	s.gui.Enabled = true
	s.last = nil
	render(s, true)
	s.panel.layout(Device.Profile(s.gui))
	s.panel.open()
end

local function closeScreen(s: Screen)
	if isOpen(s) then
		s.panel.close()
	end
end

local function makeScreen(name: string, order: number, module: any, ...: any): (ScreenGui, any)
	local gui = Ui.screen(name, order)
	Ui.panelInsets(gui, Device)
	local panel = module.new(gui, ...)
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
	return gui, panel
end

-- The wallet's labels by their place in the wallet row (Gui/Shop: coins LayoutOrder 2, the stat 5).
local function walletLabel(root: Instance, order: number): TextLabel?
	local wallet = root:FindFirstChild("Wallet", true)
	if not wallet then
		return nil
	end
	for _, d in wallet:GetDescendants() do
		if d:IsA("TextLabel") and d.LayoutOrder == order then
			return d
		end
	end
	return nil
end

---------------------------------------------------------------------------
-- Requests
---------------------------------------------------------------------------

local function request(name: string, ...: any): any
	return ShopController.Request(name, ...)
end

local function prompt(key: string?)
	if not key then
		return
	end
	if not ProductPrice.onSale(key) then
		toast("That is not on sale yet.")
		Sfx.play("Refused")
		return
	end
	request("Shop.PromptProduct", key)
end

---------------------------------------------------------------------------
-- The SHOVEL SHOP
---------------------------------------------------------------------------

local SHOP_WALLET = { coins = true, luck = true, power = true }

local function gearList(ladder: { any }, owned: number, coins: number, statOf: (any) -> string, extra: ((any, any, number) -> ())?): { any }
	local out = {}
	for i, g in ladder do
		local state = if i == owned then "inuse"
			elseif i < owned then "owned"
			elseif i == owned + 1 then (if coins >= g.price then "buy" else "poor")
			else "locked"
		local item = { id = g.id, name = g.name, tier = i, price = g.price, stat = statOf(g), state = state }
		if extra then
			extra(item, g, i)
		end
		table.insert(out, item)
	end
	return out
end

local function gearState(Kit: any): any
	local coins = attr("Coins", 0)
	local rarities = GameConfig.ShovelRarity or {}
	return {
		tab = "SHOVELS",
		coins = coins,
		luck = attr("EffectiveLuck", 1),
		power = attr("DigPower", 0),
		luckyFrom = GameConfig.Roll.luckyFrom,
		shovels = gearList(GameConfig.Shovels, math.clamp(attr("ShovelTier", 1), 1, #GameConfig.Shovels), coins, function(g)
			return `{Kit.luckText(g.luck)} LUCK`
		end, function(item, _g, i)
			item.rarity = rarities[i]
		end),
		boulders = gearList(GameConfig.Smash.boulders, math.clamp(attr("BoulderTier", 1), 1, #GameConfig.Smash.boulders), coins, function(g)
			return `+{Kit.short(g.perSmash)} DIG POWER`
		end, function(item, g)
			item.color = rgb(g.color)
		end),
		boosts = {},
	}
end

-- What a "buy" id is: the shovel or boulder, and the tier it ends on.
local function gearOf(id: string): (string?, number?)
	for i, g in GameConfig.Shovels do
		if g.id == id then
			return "Shovel", i
		end
	end
	for i, g in GameConfig.Smash.boulders do
		if g.id == id then
			return "Boulder", i
		end
	end
	return nil, nil
end

---------------------------------------------------------------------------
-- The SHOP (Robux)
---------------------------------------------------------------------------

local previews: { [string]: any } = {} -- LuckyHour.Preview, Den.PreviewSnack (the cake), CoinPacks.Quote
local fetching: { [string]: boolean } = {}
local codesStatus: { status: string?, ok: boolean?, typed: string? } = {}
-- S5: CodeService's replies, as the CODES tab's status line says them
local CODE_MESSAGES: { [string]: string } = {
	NotFound = "That is not a code. Check the spelling!",
	Expired = "That code has run out.",
	AlreadyRedeemed = "You already used that code.",
	Locked = "Too many tries. Wait a few minutes.",
	BagFull = "Your snack bag is full. Use some snacks first.",
	NotReady = "Still loading. Try again in a moment.",
	TooFast = "Slow down a little, then try again.",
}
local function usedCodes(): { string }
	local raw = player:GetAttribute("CodesUsed")
	local list = {}
	if type(raw) == "string" and raw ~= "" then
		for code in string.gmatch(raw, "[^,]+") do
			table.insert(list, code)
		end
	end
	return list
end

local function productKeys(): { string }
	local keys = { GameConfig.LuckyHour.productKey, GameConfig.RainbowCake.productKey }
	for _, pack in GameConfig.RainbowCake.packs do
		table.insert(keys, pack.productKey)
	end
	for _, key in GameConfig.Training.productKeys do
		table.insert(keys, key)
	end
	for _, pack in GameConfig.CoinPacks.packs do
		table.insert(keys, pack.id)
	end
	for _, key in GameConfig.Passes.order do
		table.insert(keys, key)
	end
	return keys
end

local function robuxState(Kit: any): any
	local L, R, T = GameConfig.LuckyHour, GameConfig.RainbowCake, GameConfig.Training
	local allowed = attr("PaidRandomAllowed", false) == true
	local x = Kit.luckText
	local boosts = {}

	-- Lucky Hour: hidden on a restricted account (round 23); its free line stays (boostsNote)
	if L.enabled and allowed then
		local p = previews.lucky
		local price = ProductPrice.get(L.productKey)
		local card: any = {
			id = "LuckyHour", kind = "boost", title = "LUCKY BOOST",
			text = `x{L.multiplier} luck on every throw for {L.seconds // 60} minutes of play.`,
			robux = price, icon = "icon_clover", swatch = "Green", tag = `{L.seconds // 60} MIN`, odds = true,
			state = if price then "buy" else "soon",
		}
		local left = attr("LuckyHourLeft", 0)
		if p then
			if p.maxed then
				card.state, card.left = "full", mmss(left)
				card.effect = "You have all the Lucky Boost time you can bank."
			elseif p.extends then
				card.state = if price then "active" else "soon"
				card.left = mmss(left)
				card.effect = `Your luck {x(p.luckNow)} now. Another adds {mmss(L.seconds)}.`
				card.example = `{p.animal} {p.now} now`
			elseif p.luckWith and p.luckNow and p.luckWith <= p.luckNow + 1e-6 then
				card.state = "max"
				card.effect = `Your luck is already at the maximum, {x(p.cap or p.luckNow)}.`
			else
				card.effect = `Your luck {x(p.luckNow)}, with it {x(p.luckWith)}`
				card.example = `{p.animal} {p.now}, with it {p.after}`
			end
		end
		table.insert(boosts, card)
	end

	-- the Rainbow Cake and its packs (one card: the pack buttons replace the one price)
	do
		local p = previews.cake
		local free, paid = attr(`SnackStock_{R.freeId}`, 0), attr(`SnackStock_{R.paidId}`, 0)
		local packs = { { count = 1, label = "1 CAKE", robux = ProductPrice.get(R.productKey) } }
		for _, pack in R.packs do
			table.insert(packs, { count = pack.count, label = `{pack.count} CAKES`, robux = ProductPrice.get(pack.productKey) })
		end
		local any = false
		for _, pack in packs do
			any = any or pack.robux ~= nil
		end
		local card: any = {
			id = "RainbowCake", kind = "boost", title = "RAINBOW CAKE",
			text = if GameConfig.Roll.mode == "rarestFirst" then "One throw: x100 luck and a PERFECT dig." else "One throw: x100 luck, past the cap, and a PERFECT dig.",
			robux = packs[1].robux, icon = "snack_RainbowCake", swatch = "Purple", tag = "1 THROW", odds = true,
			state = if not allowed then "restricted" elseif free + paid >= R.maxOwned then "full" elseif any then "buy" else "soon",
			packs = if allowed then packs else nil,
		}
		if not allowed then
			card.note = `Not for sale on your account. Free: one every {Ui.number(R.freeEveryThrows)} throws.`
		end
		if p then
			card.effect = `Your luck {x(p.luckNow)}, on its throw {x(p.luckWith)}`
			card.example = `{p.animal} {p.now}, on its throw {p.after}`
		end
		table.insert(boosts, card)
	end

	-- the training ladder: one card that sells the next step (R24)
	if T.enabled then
		local owned = PaidMath.owned(T.steps, attr("TrainingMultiplier", 1))
		local index, nextOne = PaidMath.nextStep(T.steps, owned)
		local key = if index then T.productKeys[index] else nil
		local price = if key then ProductPrice.get(key) else nil
		local boulder = GameConfig.Smash.boulders[math.clamp(attr("BoulderTier", 1), 1, #GameConfig.Smash.boulders)]
		local card: any = {
			id = "Training", kind = "boost", title = "TRAINING BOOST",
			text = if nextOne then `All Dig Power from training, x{nextOne}. Yours for good.` else `All Dig Power from training, x{owned}. Yours for good.`,
			robux = price, icon = "icon_hammer", swatch = "Orange", tag = "FOREVER",
			ladder = { steps = T.steps, owned = owned },
			state = if not nextOne then "max" elseif price then "buy" else "soon",
		}
		card.effect = if nextOne
			then `+{Kit.short(boulder.perSmash * owned)} a smash now, +{Kit.short(boulder.perSmash * nextOne)} with it`
			else `+{Kit.short(boulder.perSmash * owned)} a smash, the top step.`
		table.insert(boosts, card)
	end

	-- coin packs: amounts from the server (the grant's own function); hidden on a restricted account
	if GameConfig.CoinPacks.enabled and allowed then
		local q = previews.coins
		local byId: { [string]: any } = {}
		for _, pack in (if q then q.packs else {}) :: { any } do
			byId[pack.id] = pack
		end
		for _, pack in GameConfig.CoinPacks.packs do
			local quote = byId[pack.id]
			local price = ProductPrice.get(pack.id)
			table.insert(boosts, {
				id = pack.id, kind = "pack", title = "COINS", text = "",
				amount = if quote then quote.amount else nil, robux = price, icon = "icon_coin", swatch = "Yellow",
				state = if not (price and q and q.enabled) then "soon" elseif quote and not quote.fits then "full" else "buy",
			})
		end
	end

	-- S5: the three passes (GameConfig.Passes). x2 Coins is hidden on a restricted account (Max: "Hide in-game for
	-- them"), unless it is already owned (bought on the game's page: it works, so it shows as owned).
	for _, key in GameConfig.Passes.order do
		local def = GameConfig.Passes[key]
		local owned = attr(`Pass_{key}`, false) == true
		if key ~= "DoubleCoins" or allowed or owned then
			local price = ProductPrice.get(key)
			table.insert(boosts, {
				id = key, kind = "pass", title = string.upper(def.title), text = def.text,
				robux = price, icon = def.icon, swatch = "Purple",
				state = if owned then "owned" elseif price then "buy" else "soon",
			})
		end
	end

	local freeIn = attr("LuckyHourFreeIn", L.freeEveryThrows)
	return {
		tab = "BOOSTS",
		coins = attr("Coins", 0),
		luck = attr("EffectiveLuck", 1),
		power = attr("DigPower", 0),
		shovels = {},
		boulders = {},
		boosts = boosts,
		luckyFrom = GameConfig.Roll.luckyFrom,
		boostsNote = if L.enabled then `Free Lucky Boost: {L.seconds // 60} minutes every {L.freeEveryThrows} throws. Next in {freeIn}.` else nil,
		codes = { status = codesStatus.status, ok = codesStatus.ok, used = usedCodes(), typed = codesStatus.typed },
	}
end

-- `done` always runs once, after the answer (a fetch already under way is waited for, not asked twice).
local function fetch(name: string, done: () -> ())
	if fetching[name] then
		task.spawn(function()
			while fetching[name] do
				task.wait()
			end
			done()
		end)
		return
	end
	fetching[name] = true
	task.spawn(function()
		local result
		if name == "lucky" then
			result = Net.Request("LuckyHour.Preview")
		elseif name == "cake" then
			local R = GameConfig.RainbowCake
			result = Net.Request("Den.PreviewSnack", if attr("PaidRandomAllowed", false) == true then R.paidId else R.freeId)
		else
			result = Net.Request("CoinPacks.Quote")
		end
		previews[name] = if result.ok then result.data else nil
		fetching[name] = false
		done()
	end)
end

---------------------------------------------------------------------------
-- Upgrades, Snacks, Rebirth
---------------------------------------------------------------------------

local function upgradesState(): any
	local coins = attr("Coins", 0)
	local function ladder(id: string, title: string, icon: string, color: Color3, list: { any }, tierAttr: string, nowOf: (any) -> string, gainOf: (any, any) -> string): any
		local tier = math.clamp(attr(tierAttr, 1), 1, #list)
		local cur, nxt = list[tier], list[tier + 1]
		return {
			id = id, title = title, icon = icon, color = color, tier = tier, tiers = #list,
			now = nowOf(cur), next = if nxt then nxt.name else nil, gain = if nxt then gainOf(cur, nxt) else nil,
			price = if nxt then nxt.price else nil, expected = if nxt then tier + 1 else nil,
		}
	end
	local B = GameConfig.Burrow
	local per = B.animalsPerRoom
	local cap = attr("BurrowCapacity", B.startRooms * per)
	local rooms = cap // per
	local roomPrice = GearMath.roomPrice(rooms, B)
	return {
		coins = coins,
		ladders = {
			ladder("Backpack", "BACKPACK", "icon_backpack", Color3.fromRGB(110, 190, 245), GameConfig.Backpacks, "BackpackTier", function(g)
				return `{g.name}, room for {g.size}`
			end, function(a, b)
				return `+{b.size - a.size} ROOM`
			end),
			ladder("Habitat", "HABITAT", "icon_habitat", Color3.fromRGB(140, 220, 110), GameConfig.Habitats, "HabitatTier", function(g)
				local text = (string.format("%.2f", g.income):gsub("0+$", ""):gsub("%.$", ""))
				return `{g.name}, income x{text}`
			end, function(a, b)
				return `+{math.floor((b.income / a.income - 1) * 100 + 0.5)}% INCOME`
			end),
			{
				-- fence levels (2026-12-18): each level is a new fence on the plot and 2 more animals on it
				id = "Room", title = "FENCE", icon = "icon_fence", color = Color3.fromRGB(255, 204, 90),
				tier = rooms - B.startRooms + 1, tiers = 1 + #B.roomPrices,
				-- the card's Now field is 236 units wide (GUI chat, 2026-12-18), so the lines stay short
				now = `Level {rooms - B.startRooms + 1}: {cap} animals`,
				next = if roomPrice then `Level {rooms - B.startRooms + 2}: {cap + per} animals` else nil,
				gain = if roomPrice then `+{per} ANIMALS` else nil, price = roomPrice, expected = if roomPrice then rooms + 1 else nil,
			},
		},
	}
end

local function snacksState(): any
	local list = {}
	for _, id in GameConfig.SnackOrder do
		local s = GameConfig.Snacks[id]
		table.insert(list, { id = id, name = s.name, luck = s.luck or 1, price = s.price, count = if id == "None" then 0 else attr(`SnackStock_{id}`, 0), free = id == "None" })
	end
	local shovel = GameConfig.Shovels[math.clamp(attr("ShovelTier", 1), 1, #GameConfig.Shovels)]
	return { snacks = list, picked = attr("Snack", "None"), coins = attr("Coins", 0), shovelLuck = shovel.luck, cap = GameConfig.Roll.maxLuck }
end

-- what a rebirth keeps and resets (decision Q8). Four each: the panel's rows hold four tiles, and the celebration's two
-- lines hold four short words (the 2026-12-10 test: five tiles ran past the panel, long words were cut off)
local KEEP = { "Shovels", "Boulders", "Upgrades", "Animal Index" }
local RESET = { "Coins", "Dig Power (train to reopen biomes)", "Snacks", "Plot animals" }
local DONE_KEEP = { "Shovels", "Boulders", "Upgrades", "Index" }
local DONE_RESET = { "Coins", "Dig Power", "Snacks", "Plot animals" }

local function rebirthState(): any
	local R = GameConfig.Rebirth
	local n = attr("Rebirths", 0)
	local cost = RebirthMath.cost(n, R) or 0
	local coins = attr("Coins", 0)
	local needs = R.needsBiome or 0
	local row = if needs > 0 then World.rows()[needs] else nil
	return {
		rebirths = n,
		now = RebirthMath.multiplier(n, R),
		after = RebirthMath.multiplier(n + 1, R),
		coins = coins,
		bought = math.clamp(attr("CoinsBought", 0), 0, coins),
		cost = cost,
		biome = if row then row.name else "",
		biomeOpen = needs <= 0 or attr("OpenLayer", 1) >= needs,
		keep = KEEP,
		reset = RESET,
	}
end

---------------------------------------------------------------------------
-- Building
---------------------------------------------------------------------------

local returnTo: Screen? = nil -- the shop an ODDS button left: it opens again when the odds close

local function startShops(Shop: any, Kit: any)
	-- the SHOVEL SHOP
	-- 2026-12-19 (Max: "Wire it"; the shovels and the gear at the Upgrades stand): the SHOVEL SHOP's third plate, UPGRADES,
	-- leads to the Upgrades panel, and Upgrades' SHOVELS button back here (Gui/Shop opts.upgradesTab, Gui/Upgrades
	-- opts.shovels). Client only: each side closes itself and opens the other in the same frame (no HUD flash).
	local gGui, gPanel = makeScreen("ShovelShopStyled", 8, Shop, "gear", { upgradesTab = true })
	local gear: Screen
	gear = {
		name = "ShovelShop", gui = gGui, panel = gPanel, skip = SHOP_WALLET,
		build = function()
			return gearState(Kit)
		end,
		keep = function(old, new)
			new.tab = old.tab
		end,
		wallet = function(state)
			local coins, stat = walletLabel(gPanel.root, 2), walletLabel(gPanel.root, 5)
			if not coins or not stat then
				return false
			end
			coins.Text = Kit.short(state.coins)
			stat.Text = if state.tab == "BOULDERS" then Kit.short(state.power) else Kit.luckText(state.luck)
			return true
		end,
	}
	screens.gear = gear
	gPanel.jump.Event:Connect(function(name: string)
		if name == "UPGRADES" then
			closeScreen(gear)
			ShopScreens.Open("upgrades")
		end
	end)
	gPanel.pressed.Event:Connect(function(kind: string, id: string?)
		if kind ~= "buy" or not id then
			return
		end
		local what, tier = gearOf(id)
		if not what or not tier then
			return
		end
		local result = request("Gear.Upgrade", what, tier)
		if result and result.ok then
			toast(if what == "Shovel" then `New shovel: {GameConfig.Shovels[tier].name}!` else `New boulder: {GameConfig.Smash.boulders[tier].name}!`, true)
		end
		render(gear)
	end)

	-- the SHOP
	local rGui, rPanel = makeScreen("ShopStyled", 8, Shop, "robux")
	local robux: Screen
	robux = {
		name = "Shop", gui = rGui, panel = rPanel, skip = SHOP_WALLET,
		build = function()
			return robuxState(Kit)
		end,
		keep = function(old, new)
			new.tab = old.tab
			new.focus = nil
		end,
		wallet = function(state)
			local coins, stat = walletLabel(rPanel.root, 2), walletLabel(rPanel.root, 5)
			if not coins or not stat then
				return false
			end
			coins.Text = Kit.short(state.coins)
			stat.Text = Kit.luckText(state.luck)
			return true
		end,
	}
	screens.robux = robux
	-- The four answers the SHOP shows (three server previews and Roblox's prices), asked together; the open panel is drawn
	-- once when all four are in, not once per answer (each draw rebuilt the list, up to four times while it opened: the
	-- stutter in Max's phone test, 2026-12-18; the GUI chat's C2).
	local function prefetch()
		local left = 4
		local function one()
			left -= 1
			if left == 0 and isOpen(robux) then
				render(robux)
			end
		end
		fetch("lucky", one)
		fetch("cake", one)
		fetch("coins", one)
		ProductPrice.load(productKeys(), one)
	end
	robux.onOpen = prefetch
	-- once at the start too, when the profile is ready, so the first open already has the prices and previews
	task.spawn(function()
		while attr("DataReady", false) ~= true do
			player:GetAttributeChangedSignal("DataReady"):Wait()
		end
		prefetch()
	end)
	rPanel.pressed.Event:Connect(function(kind: string, id: any, count: any)
		local R = GameConfig.RainbowCake
		if kind == "gift" then
			toast("GIFTS: COMING SOON!")
		elseif kind == "redeem" then
			-- S5: CodeService checks and grants; the box keeps what was typed only when it failed
			local result = Net.Request("Codes.Redeem", id)
			if result.ok then
				codesStatus = { status = `{result.data.code}: you got {result.data.reward}!`, ok = true, typed = "" }
				Sfx.play("Bought")
			else
				codesStatus = { status = CODE_MESSAGES[result.code] or Feedback.Text(result.code), ok = false }
				Sfx.play("Refused")
			end
			render(robux, true)
		elseif kind == "odds" then
			returnTo = robux
			if id == "LuckyHour" then
				HudController.OpenOdds("LuckyHour")
			elseif id == "RainbowCake" then
				HudController.OpenOdds(nil, if attr("PaidRandomAllowed", false) == true then R.paidId else R.freeId)
			end
		elseif kind == "robux" then
			if id == "LuckyHour" then
				prompt(GameConfig.LuckyHour.productKey)
			elseif id == "RainbowCake" then
				local key = R.productKey
				for _, pack in R.packs do
					if pack.count == count then
						key = pack.productKey
					end
				end
				prompt(key)
			elseif id == "Training" then
				local T = GameConfig.Training
				local index = PaidMath.nextStep(T.steps, PaidMath.owned(T.steps, attr("TrainingMultiplier", 1)))
				prompt(if index then T.productKeys[index] else nil)
			elseif GameConfig.Passes[id] and table.find(GameConfig.Passes.order, id) then
				-- S5: a game pass (the server refuses it if it is not on sale, owned, or x2 Coins on a restricted account)
				if not ProductPrice.onSale(id) then
					toast("That is not on sale yet.")
					Sfx.play("Refused")
				else
					request("Shop.PromptPass", id)
				end
			else
				for _, pack in GameConfig.CoinPacks.packs do
					if pack.id == id then
						prompt(pack.id)
					end
				end
			end
		end
	end)
	MarketplaceService.PromptProductPurchaseFinished:Connect(function(userId: number, _productId: number, purchased: boolean)
		if purchased and userId == player.UserId then
			task.delay(1, function()
				if isOpen(robux) then
					prefetch() -- draws once, when all four answers are in
				end
			end)
		end
	end)
end

local function startUpgrades(Upgrades: any, Kit: any)
	local gui, panel = makeScreen("UpgradesStyled", 8, Upgrades, { shovels = true })
	local s: Screen
	s = {
		name = "Upgrades", gui = gui, panel = panel, skip = { coins = true },
		build = upgradesState,
		wallet = function(state)
			local coins = panel.root:FindFirstChild("Coins", true)
			if not coins or not coins:IsA("TextLabel") then
				return false
			end
			coins.Text = Kit.short(state.coins)
			return true
		end,
	}
	screens.upgrades = s
	panel.jump.Event:Connect(function(name: string)
		if name == "SHOVELS" then
			closeScreen(s)
			ShopScreens.Open("gear")
		end
	end)
	panel.pressed.Event:Connect(function(id: string, expected: number?)
		local result = request("Gear.Upgrade", id, expected)
		if result and result.ok then
			toast(if id == "Room" then "More plot space!" elseif id == "Backpack" then "Bigger backpack!" else "Better habitat!", true)
		end
		render(s)
	end)
end

local function startSnacks(Snacks: any)
	local gui, panel = makeScreen("SnacksStyled", 8, Snacks)
	local s: Screen = { name = "Snacks", gui = gui, panel = panel, build = snacksState }
	screens.snacks = s
	panel.pressed.Event:Connect(function(kind: string, id: string)
		if kind == "pick" then
			request("Gear.EquipSnack", id)
		elseif kind == "buy" and id ~= "None" then
			request("Shop.Buy", `Snack_{id}`, 1)
		end
		render(s)
	end)
end

local function startRebirth(Rebirth: any, RebirthDone: any)
	local gui, panel = makeScreen("RebirthStyled", 8, Rebirth)
	local s: Screen = {
		name = "Rebirth", gui = gui, panel = panel, build = rebirthState,
		keep = function(old, new)
			new.armed = old.armed -- the panel marks its own first tap on the state it was given
		end,
	}
	screens.rebirth = s

	local doneGui = Ui.screen("RebirthDoneStyled", 30)
	doneGui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	doneGui.Enabled = false
	local done = RebirthDone.new(doneGui)
	Device.Watch(function()
		done.layout(Device.Profile(doneGui))
	end, { doneGui })
	done.go.Activated:Connect(function()
		doneGui.Enabled = false
	end)

	local MESSAGES: { [string]: string } = {
		NotEnough = "Not enough coins yet.",
		Busy = "Finish your throw first.",
		MaxReached = "You have reached the last rebirth.",
		NeedsLayer = "Open the biome it needs first: train at the boulder.",
		BoughtCoins = "Bought coins cannot pay a rebirth. Earn the rest by playing.",
	}
	panel.confirmed.Event:Connect(function()
		local result = Net.Request("Rebirth.Request")
		if result.ok then
			Sfx.play("Rebirth")
			panel.close()
			done.set({ rebirths = result.data.rebirths, multiplier = result.data.multiplier, keep = DONE_KEEP, reset = DONE_RESET })
			doneGui.Enabled = true
			done.layout(Device.Profile(doneGui))
		else
			toast(MESSAGES[result.code] or Feedback.Text(result.code))
			Sfx.play("Refused")
			render(s, true)
		end
	end)
end

---------------------------------------------------------------------------
-- Opening
---------------------------------------------------------------------------

local function open(key: string, focus: string?)
	local s = screens[key]
	if not s then
		return false
	end
	local onOpen = s.onOpen
	if onOpen then
		onOpen()
	end
	openScreen(s)
	if focus and s.state then
		s.state.tab = "BOOSTS"
		s.state.focus = focus
		s.panel.set(s.state)
	end
	return true
end

function ShopScreens.Open(key: string, focus: string?): boolean
	return open(key, focus)
end

function ShopScreens.Start()
	local ok, err = pcall(function()
		local Kit = require(Gui:WaitForChild("Kit")) :: any
		Device = require(Gui:WaitForChild("Device")) :: any
		local builders = {
			{ "shops", function()
				startShops(require(Gui:WaitForChild("Shop")), Kit)
			end },
			{ "upgrades", function()
				startUpgrades(require(Gui:WaitForChild("Upgrades")), Kit)
			end },
			{ "snacks", function()
				startSnacks(require(Gui:WaitForChild("Snacks")))
			end },
			{ "rebirth", function()
				startRebirth(require(Gui:WaitForChild("Rebirth")), require(Gui:WaitForChild("RebirthDone")))
			end },
		}
		for _, b in builders do
			local built, why = pcall(b[2])
			if not built then
				warn(`[ShopScreens] the styled {b[1]} could not be built (the greybox stays): {why}`)
			end
		end
	end)
	if not ok then
		warn(`[ShopScreens] the GUI modules could not be loaded (the greybox shop and rebirth stay): {err}`)
		return
	end

	-- the greybox openers route here while a styled screen exists
	ShopController.SetStyled({
		gear = if screens.gear then function()
			open("gear")
		end else nil,
		robux = if screens.robux then function(focus: string?)
			open("robux", focus)
		end else nil,
		upgrades = if screens.upgrades then function()
			open("upgrades")
		end else nil,
		snacks = if screens.snacks then function()
			open("snacks")
		end else nil,
	})
	if screens.rebirth then
		RebirthController.SetStyled(function()
			open("rebirth")
		end)
	end

	-- redraw an open screen when what it shows changes (at most 4 times a second)
	local dirty = false
	player.AttributeChanged:Connect(function(name: string)
		dirty = true
		if name == "PaidRandomAllowed" or name == "ShovelTier" or name == "Snack" or name == "OpenLayer" or name == "LuckyHourKind" then
			previews.lucky, previews.cake = nil, nil
			local robux = screens.robux
			if robux and isOpen(robux) then
				local function done()
					render(robux)
				end
				fetch("lucky", done)
				fetch("cake", done)
			end
		elseif name == "IncomePerSecond" or name == "CoinMultiplier" or name == "CoinsBought" then
			local robux = screens.robux
			if robux and isOpen(robux) then
				fetch("coins", function()
					render(robux)
				end)
			end
		end
	end)
	local last = 0
	RunService.Heartbeat:Connect(function()
		local now = os.clock()
		if not dirty or now - last < 0.25 then
			return
		end
		dirty, last = false, now
		for _, s in screens do
			if isOpen(s) then
				render(s)
			end
		end
	end)

	-- an ODDS button's shop opens again when the odds close (unless another panel took the screen)
	task.spawn(function()
		local odds = player:WaitForChild("PlayerGui"):WaitForChild("OddsStyled", 30)
		if odds and odds:IsA("ScreenGui") then
			odds:GetPropertyChangedSignal("Enabled"):Connect(function()
				local back = returnTo
				if odds.Enabled or not back then
					return
				end
				returnTo = nil
				task.defer(function()
					if not PanelManager.AnyOpen() then
						openScreen(back)
					end
				end)
			end)
		end
	end)
end

-- The ScreenGuis the panel manager tracks (HudScreen.trackPanels).
function ShopScreens.Guis(): { string }
	local out = {}
	for _, s in screens do
		table.insert(out, s.gui.Name)
	end
	return out
end

-- for tests and the checkpoint: close every styled shop screen
function ShopScreens.CloseAll()
	for _, s in screens do
		closeScreen(s)
	end
end

return ShopScreens
