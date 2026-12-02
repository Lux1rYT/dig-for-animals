--!strict
-- Dig for Animals: GUI draft preview (Studio Edit mode only; a dev tool, never shipped)
--
-- Run from the Studio MCP in the UI preview place (art/ui/studio/DigForAnimals_UI.rbxl,
-- a renamed copy of the world place), with two local file servers:
--   127.0.0.1:8765  the repo root (modules are read from src/Client/Gui/)
--   127.0.0.1:8766  the image folder written by art/ui/make_ui_textures.py
-- Images become EditableImages (nothing is uploaded; they are not saved with the place).
-- Screens are built into StarterGui as Draft* ScreenGuis with SAMPLE data, so the Edit
-- viewport shows them; Studio's device simulator gives the phone and tablet sizes.
-- A see-through "ghost" layer marks where Roblox's own top bar, move stick and jump
-- button sit on touch screens (preview only).
--
--   local P = require(<this module>)
--   P.images()            load or refresh images (kept in _G across module reloads)
--   P.modules()           fresh copies of the Gui modules
--   P.build()             build every screen with sample data
--   P.device("phone")     "phone" | "phone_android" | "phone_wide" | "tablet" | "tablet_wide" | "desktop"
--   P.show("hud")         "hud" | "hud_menu_open" | "shop" | "boosts" | "journal" | "journal_locked"
--   P.view("hub")         "hub" | "biome"

local AssetService = game:GetService("AssetService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")

local REPO = "http://127.0.0.1:8765/"
local TEX = "http://127.0.0.1:8766/"
local MODULES = { "Theme", "AssetMap", "Assets", "Device", "Motion", "Kit", "Hud", "Journal", "Shop", "Settings", "Offline", "Rebirth", "OddsPanel", "CatchCard", "Snacks", "Daily", "Toasts", "SmashHud", "Codes", "DiveHud", "DiveSummary", "Upgrades", "Sell", "PlotFull", "Guide", "Loading", "AnimalTag", "PlotSign", "Announce", "Prompt", "RebirthDone", "Quests", "Reveal", "DigCharge", "BiomeBanner", "MyAnimals", "DropHud", "Advent", "BackpackFull" }
local TOPBAR = 58 -- px the Roblox top bar takes (read live in the game; a fixed guess here)

local Preview = {}

local G = _G :: any

local function get(url: string): string
	return HttpService:GetAsync(url .. "?t=" .. tostring(os.clock()), true)
end

---------------------------------------------------------------------------
-- images
---------------------------------------------------------------------------

function Preview.images(force: boolean?): string
	G.GuiDraftImages = G.GuiDraftImages or {}
	local images = G.GuiDraftImages
	local manifest = HttpService:JSONDecode(get(TEX .. "manifest.json"))
	local lut = {}
	for i = 0, 9 do
		lut[48 + i] = i
	end
	for i = 0, 5 do
		lut[97 + i] = 10 + i
		lut[65 + i] = 10 + i
	end
	local loaded = 0
	for key, size in manifest do
		if force or not images[key] then
			local body = get(TEX .. key .. ".hex")
			local nl = string.find(body, "\n", 1, true) or 0
			local w, h = size[1], size[2]
			local n = w * h * 4
			local buf = buffer.create(n)
			local at = nl + 1
			for i = 0, n - 1 do
				local a, b = string.byte(body, at, at + 1)
				buffer.writeu8(buf, i, lut[a] * 16 + lut[b])
				at += 2
			end
			local image = AssetService:CreateEditableImage({ Size = Vector2.new(w, h) })
			image:WritePixelsBuffer(Vector2.zero, Vector2.new(w, h), buf)
			images[key] = image
			loaded += 1
			task.wait()
		end
	end
	return `images: {loaded} loaded`
end

---------------------------------------------------------------------------
-- modules
---------------------------------------------------------------------------

function Preview.modules(): { [string]: any }
	local old = ReplicatedStorage:FindFirstChild("GuiDraft")
	if old then
		old:Destroy()
	end
	local folder = Instance.new("Folder")
	folder.Name = "GuiDraft"
	for _, name in MODULES do
		local module = Instance.new("ModuleScript")
		module.Name = name
		;(module :: any).Source = get(REPO .. "src/Client/Gui/" .. name .. ".luau")
		module.Parent = folder
	end
	folder.Parent = ReplicatedStorage
	local mods: { [string]: any } = {}
	for _, name in MODULES do
		local module = folder:FindFirstChild(name)
		if module and module:IsA("ModuleScript") then
			mods[name] = require(module) :: any
		end
	end
	for key, image in G.GuiDraftImages or {} do
		mods.Assets.SetPreview(key, image)
	end
	G.GuiDraftMods = mods
	return mods
end

---------------------------------------------------------------------------
-- sample data (made up for the drafts; not the game's numbers unless noted)
---------------------------------------------------------------------------

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

-- Odds the way the game shows them (LihFolk Odds.Format and Odds.OneIn).
local function withCommas(n: number): string
	local s = tostring(math.floor(n + 0.5))
	local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	return (out:gsub("^,", ""))
end
local function oneIn(p: number): string
	local n = 1 / p
	if n < 10 then
		return string.format("1 in %.1f", n)
	end
	return "1 in " .. withCommas(n)
end
local function percentText(percent: number): string
	local decimals = 4
	if percent < 1 then
		decimals = -math.floor(math.log10(percent)) + 4
	end
	local text = string.format("%." .. decimals .. "f", percent)
	text = text:gsub("0+$", ""):gsub("%.$", "")
	return text .. "%"
end

-- The game's ranked luck (GameConfig.Luck.ranked, spread 1): a lucky tier at rank r of n
-- gets weight x L^((r-1)/(n-1)); tiers not marked lucky share the rest (floor 15%).
-- tiers: { { rarity, lucky, { { id, weight } } } } with weights out of 100.
local function rankedOdds(tiers: { any }, luck: number): { [string]: number }
	local n = #tiers
	local luckyTotal, plainTotal = 0, 0
	local raised: { [number]: number } = {}
	for r, tier in tiers do
		local w = 0
		for _, item in tier[3] do
			w += item[2]
		end
		if tier[2] then
			local m = luck ^ ((r - 1) / math.max(n - 1, 1))
			raised[r] = w * m / 100
			luckyTotal += raised[r]
		else
			plainTotal += w / 100
		end
	end
	local plainShare = math.max(1 - luckyTotal, 0.15)
	local scaleLucky = if luckyTotal > 0 then (1 - plainShare) / luckyTotal else 0
	local out: { [string]: number } = {}
	for r, tier in tiers do
		local w = 0
		for _, item in tier[3] do
			w += item[2]
		end
		for _, item in tier[3] do
			if tier[2] then
				out[item[1]] = raised[r] * scaleLucky * (item[2] / w)
			else
				out[item[1]] = plainShare * ((item[2] / 100) / math.max(plainTotal, 1e-9))
			end
		end
	end
	return out
end

function Preview.sample(): { [string]: any }
	-- odds from GameConfig.Mutations (weights out of 100). Round 22c: eleven since D2 (Lava, Toxic, Electric, Shadow,
	-- Cosmic added; Neon hot pink; Rainbow drawn in Theme.Rainbow, its colour only a fallback)
	local mutations = {
		{ id = "Muddy", color = rgb(110, 80, 50), oneIn = "1 in 20" },
		{ id = "Frozen", color = rgb(170, 220, 255), oneIn = "1 in 33" },
		{ id = "Golden", color = rgb(255, 200, 40), oneIn = "1 in 50" },
		{ id = "Lava", color = rgb(255, 90, 30), oneIn = "1 in 100" },
		{ id = "Toxic", color = rgb(130, 230, 40), oneIn = "1 in 100" },
		{ id = "Neon", color = rgb(255, 40, 200), oneIn = "1 in 83" },
		{ id = "Electric", color = rgb(255, 230, 60), oneIn = "1 in 200" },
		{ id = "Diamond", color = rgb(190, 240, 255), oneIn = "1 in 167" },
		{ id = "Shadow", color = rgb(70, 50, 100), oneIn = "1 in 333" },
		{ id = "Rainbow", color = rgb(255, 90, 200), oneIn = "1 in 500" },
		{ id = "Cosmic", color = rgb(150, 90, 255), oneIn = "1 in 1,000" },
	}
	local function a(id: string, name: string, rarity: string, found: boolean, extra: { [string]: any }?): { [string]: any }
		local t: { [string]: any } = { id = id, name = name, rarity = rarity, found = found }
		if extra then
			for k, v in extra do
				t[k] = v
			end
		end
		return t
	end
	local biomes = {}
	local mods = G.GuiDraftMods
	local Theme = mods.Theme
	for i, b in Theme.Biomes do
		-- round 13: the id picks the index banner art; gate says what opens a locked biome
		biomes[i] = { id = b.id, name = b.name, chip = b.chip, locked = i > 2, gate = if i == 3 then "2.5K Dig Power opens it" elseif i > 3 then "Dig deeper to open it" else nil, animals = {} }
	end
	-- Sample biome tables (weights out of 100, our stand-in animals) put through the game's
	-- luck rule at luck x1.65 (round 16: the Mole Claw in use; x1.25 before), so the index, odds panel and catch
	-- card agree.
	local LUCK = 1.65
	local tiers1 = {
		{ "Common", false, { { "Bunny", 40 }, { "Meerkat", 30 } } },
		{ "Uncommon", true, { { "Mole", 14 }, { "Fox", 8 } } },
		{ "Rare", true, { { "Hedgehog", 7 } } },
		{ "Epic", true, { { "GoldenHamster", 1 } } },
	}
	local tiers2 = {
		{ "Common", false, { { "CaveFrog", 40 }, { "QuartzLizard", 30 } } },
		{ "Uncommon", true, { { "Axolotl", 13 }, { "GemTortoise", 9 } } }, -- 14/8 made a Rare likelier than an Uncommon
		{ "Rare", true, { { "CrystalDeer", 7.5 } } },
		{ "Legendary", true, { { "DiamondRhino", 0.5 } } },
	}
	local p1 = rankedOdds(tiers1, LUCK)
	local p2 = rankedOdds(tiers2, LUCK)
	local function odds(p: { [string]: number }, id: string): string
		return oneIn(p[id])
	end
	biomes[1].animals = {
		a("Bunny", "Bunny", "Common", true, { caught = 14, oneIn = odds(p1, "Bunny"), income = "+2/s", best = "Golden Big", note = "Pops out of the flower roots the moment you dig close.", mutations = { Muddy = true, Golden = true } }),
		a("Meerkat", "Meerkat", "Common", true, { caught = 9, oneIn = odds(p1, "Meerkat"), income = "+3/s", best = "Big", note = "Always on watch. Stands up to see who is digging.", mutations = { Muddy = true } }),
		a("Mole", "Mole", "Uncommon", true, { caught = 6, oneIn = odds(p1, "Mole"), income = "+6/s", best = "Muddy", note = "Digs faster than you. Do not race it.", mutations = { Muddy = true } }),
		a("Fox", "Fox", "Uncommon", true, { caught = 3, oneIn = odds(p1, "Fox"), income = "+8/s", best = "Frozen", note = "Sly little digger. Loves the soft soil under the blossoms.", mutations = { Muddy = true, Frozen = true } }),
		a("Hedgehog", "Hedgehog", "Rare", true, { caught = 2, oneIn = odds(p1, "Hedgehog"), income = "+14/s", best = "Big", note = "Rolls into a ball when the shovel gets too close.", mutations = {} }),
		a("GoldenHamster", "Golden Hamster", "Epic", false, { oneIn = odds(p1, "GoldenHamster") }),
	}
	biomes[2].animals = {
		a("CaveFrog", "Cave Frog", "Common", true, { caught = 4, oneIn = odds(p2, "CaveFrog"), income = "+12/s", best = "Neon", note = "Sings in the spray of the falls.", mutations = { Neon = true } }),
		a("Axolotl", "Axolotl", "Uncommon", true, { caught = 1, oneIn = odds(p2, "Axolotl"), income = "+30/s", best = "-", note = "Smiles at everyone. Even the shovel.", mutations = {} }),
		a("QuartzLizard", "Quartz Lizard", "Common", false, { oneIn = odds(p2, "QuartzLizard") }),
		a("GemTortoise", "Gem Tortoise", "Uncommon", false, { oneIn = odds(p2, "GemTortoise") }),
		a("CrystalDeer", "Crystal Deer", "Rare", false, { oneIn = odds(p2, "CrystalDeer") }),
		a("DiamondRhino", "Diamond Rhino", "Legendary", false, { oneIn = odds(p2, "DiamondRhino") }),
	}
	-- locked biomes: stand-in silhouettes from our own renders (the real lists come from GameConfig)
	local standIns = { "Armadillo", "HoneyBadger", "Pangolin", "Raccoon", "Bat", "CaveBear", "Platypus", "AlbinoCrocodile", "Raptor", "Stegosaurus", "Triceratops", "TRex", "LavaSalamander", "EmberFox", "MagmaBear", "Phoenix", "CoreDragon", "Bat", "Raccoon", "CaveFrog" }
	local standRarity = { "Common", "Uncommon", "Rare", "Epic" }
	local k0 = 0
	for i = 3, #biomes do
		for k = 1, 4 do
			k0 += 1
			biomes[i].animals[k] = a(standIns[(k0 - 1) % #standIns + 1], "???", standRarity[k], false)
		end
	end
	local found, total = 0, 0
	for _, b in biomes do
		for _, x in b.animals do
			total += 1
			if x.found then
				found += 1
			end
		end
	end
	-- round 16: the 24 long cartoon shovels, as GameConfig.Shovels has them (ids, names, prices, luck; the
	-- rarity from the shovel session's art/shovels_long/out/shovels.json, a comment in the config)
	local shovelDefs = {
		{ "RustySpade", "Rusty Spade", 0, 1, "Common" }, { "SandboxScoop", "Sandbox Scoop", 60, 1.1, "Common" }, { "CarrotDigger", "Carrot Digger", 130, 1.2, "Common" },
		{ "BoneDigger", "Bone Digger", 290, 1.35, "Common" }, { "DuckBill", "Duck Foot", 640, 1.5, "Uncommon" }, { "MoleClaw", "Mole Claw", 1400, 1.65, "Uncommon" },
		{ "TurtleShell", "Turtle Shell", 3100, 1.8, "Uncommon" }, { "BeaverPaddle", "Beaver Paddle", 6800, 2, "Uncommon" }, { "FieldSpade", "Field Spade", 15000, 2.25, "Rare" },
		{ "BumbleDipper", "Bumble Dipper", 33000, 2.5, "Rare" }, { "Flamingo", "Flamingo", 72000, 2.75, "Rare" }, { "SharkBite", "Shark Bite", 160000, 3, "Rare" },
		{ "PandaBamboo", "Panda Bamboo", 350000, 3.4, "Epic" }, { "StagAntler", "Stag Antler", 770000, 3.8, "Epic" }, { "LionsMane", "Lion's Mane", 1700000, 4.2, "Epic" },
		{ "UnicornHorn", "Unicorn Horn", 3700000, 4.6, "Epic" }, { "MammothTusk", "Mammoth Tusk", 8200000, 5, "Legendary" }, { "FrostFang", "Frost Fang", 18000000, 5.5, "Legendary" },
		{ "TreasureChomper", "Treasure Chomper", 40000000, 6, "Legendary" }, { "GriffinWing", "Griffin Wing", 87000000, 6.5, "Legendary" }, { "KrakensGrasp", "Kraken's Grasp", 190000000, 7, "Mythic" },
		{ "Thunderbird", "Thunderbird", 420000000, 7.75, "Mythic" }, { "DragonsHoard", "Dragon's Hoard", 930000000, 8.5, "Mythic" }, { "WildCrown", "Wild Crown", 2000000000, 10, "Secret" },
	} -- GameConfig.Shovels (Max's to tune)
	local coins = 4820
	-- the game's gear rule: bought in order, the best one owned is in use, the next one is for
	-- sale, everything past it is locked
	local function ladder(owned: number, price: (number) -> number): (number) -> string
		return function(tier: number): string
			if tier < owned then
				return "owned"
			elseif tier == owned then
				return "inuse"
			elseif tier == owned + 1 then
				return if price(tier) <= coins then "buy" else "poor"
			end
			return "locked"
		end
	end
	local function luckLabel(l: number): string
		local text = string.format("%.2f", l)
		return "x" .. (text:gsub("0+$", ""):gsub("%.$", "")) .. " LUCK"
	end
	local shovelState = ladder(6, function(tier)
		return shovelDefs[tier][3]
	end)
	local shovels = {}
	for tier, d in shovelDefs do
		shovels[tier] = { id = d[1], name = d[2], tier = tier, price = d[3], stat = luckLabel(d[4]), state = shovelState(tier), rarity = d[5] }
	end
	-- round 16: late in the game (the Griffin Wing in use, 250M coins): the Legendary, Mythic and Secret cards
	local lateShovels = {}
	for tier, d in shovelDefs do
		local st = if tier < 20 then "owned" elseif tier == 20 then "inuse" elseif tier == 21 then "buy" else "locked"
		lateShovels[tier] = { id = d[1], name = d[2], tier = tier, price = d[3], stat = luckLabel(d[4]), state = st, rarity = d[5] }
	end
	local boulderDefs = { -- GameConfig.Smash.boulders (Max's placeholder prices)
		{ "Clod", "Dirt Clod", 0, 1, { 140, 100, 70 } }, { "Pebbles", "Pebble Pile", 150, 2, { 165, 155, 140 } }, { "Chalk", "Chalk Rock", 47000, 3, { 235, 230, 215 } },
		{ "Granite", "Granite", 230000, 6, { 150, 150, 155 } }, { "Marble", "Marble", 1100000, 10, { 235, 228, 240 } }, { "Basalt", "Basalt", 3400000, 18, { 70, 72, 85 } },
		{ "Obsidian", "Obsidian", 10000000, 30, { 40, 30, 50 } }, { "Jade", "Jade Boulder", 20000000, 55, { 70, 190, 130 } }, { "Meteorite", "Meteorite", 40000000, 90, { 120, 60, 160 } },
		{ "Comet", "Comet Rock", 160000000, 160, { 170, 220, 255 } }, { "Starfall", "Starfall", 640000000, 280, { 255, 215, 110 } }, { "Nebula", "Nebula Rock", 2600000000, 500, { 190, 90, 255 } },
	}
	local boulderState = ladder(2, function(tier)
		return boulderDefs[tier][3]
	end)
	local boulders = {}
	for tier, d in boulderDefs do
		boulders[tier] = { id = d[1], name = d[2], tier = tier, price = d[3], stat = `+{d[4]} DIG POWER`, state = boulderState(tier), color = rgb(d[5][1], d[5][2], d[5][3]) }
	end
	local snacks = {}
	for _, d in { -- GameConfig.Snacks; the counts are made up
		{ "None", "No snack", 1, 0, 0, true }, { "Carrot", "Carrot", 1.1, 40, 3 }, { "Berries", "Berries", 1.2, 400, 1 }, { "BugMix", "Bug Mix", 1.25, 3000, 0 },
		{ "Fish", "Fish", 1.3, 20000, 0 }, { "Steak", "Steak", 1.4, 150000, 0 }, { "CrystalCandy", "Crystal Candy", 1.5, 1200000, 0 }, { "GoldenTruffle", "Golden Truffle", 1.6, 10000000, 0 },
	} do
		table.insert(snacks, { id = d[1], name = d[2], luck = d[3], price = d[4], count = d[5], free = d[6] == true })
	end
	local days = { -- placeholder amounts for Max's economy
		{ day = 1, icon = "icon_coin", amount = "500 COINS" },
		{ day = 2, icon = "snack_Carrot", amount = "3 CARROTS" },
		{ day = 3, icon = "icon_coin", amount = "2.5K COINS" },
		{ day = 4, icon = "snack_BugMix", amount = "2 BUG MIX" },
		{ day = 5, icon = "icon_coin", amount = "10K COINS" },
		{ day = 6, icon = "snack_Fish", amount = "2 FISH" },
		{ day = 7, icon = "icon_box", amount = "25K COINS", label = "+ x2 luck for 15 min" },
	}
	-- round 12: the brief's Robux items (passes and one-time boosts), prices made up for the drafts. The luck lines
	-- come from the same luck rule as the odds panel (rankedOdds), capped at GameConfig.Luck.cap (x32)
	local LUCK_CAP = 32
	local function x(l: number): string -- Kit.luckText's rule (whole numbers with commas from x100)
		if l >= 100 then
			return "x" .. withCommas(math.floor(l + 1e-6))
		end
		local text = string.format("%.2f", math.floor(l * 100 + 1e-6) / 100)
		return "x" .. (text:gsub("0+$", ""):gsub("%.$", ""))
	end
	-- round 22c (Max: "Lift the cap", then "remove the 'rainbow' carrot but keep the carrot. There should be another
	-- rainbow snack that gives 100x luck and max digging on the digging bar"): the rainbow snack's throw ignores the x32
	-- cap, so its luck is the real x100. Max picked the Rainbow Cake (from cake, apple and mushroom)
	local RAINBOW_LUCK = 100
	local pRainbow = rankedOdds(tiers2, LUCK * RAINBOW_LUCK)
	local boostedLuck = math.min(LUCK * 2, LUCK_CAP)
	local pBoosted = rankedOdds(tiers2, boostedLuck)
	local boosts = {
		-- round 23: Lucky Hour (Max: "Yes, both"; the game-code chat's data: LuckyHour.Preview gives the before and after,
		-- "Golden Hamster 1 in 100 -> 1 in 50" in its example; the price is Roblox's, 0 until the product exists)
		{ id = "LuckyHour", kind = "boost", title = "LUCKY HOUR", text = "x2 luck on every throw for 15 minutes of play.", robux = 49, icon = "icon_clover", swatch = "Green", tag = "15 MIN", odds = true, effect = `Your luck {x(LUCK)}, with it {x(boostedLuck)}`, example = "Golden Hamster 1 in 100, with it 1 in 50" },
		-- round 22c: the Robux snack Max asked for (it replaces the Robux Golden Truffles: coins snacks are never sold for
		-- Robux, decision Q6). Its luck lines are real: the cap is lifted for its throw
		{ id = "RainbowCake", kind = "boost", title = "RAINBOW CAKE", text = "One throw: x100 luck, past the cap, and a PERFECT dig.", robux = 49, icon = "snack_RainbowCake", swatch = "Purple", tag = "1 THROW", odds = true, effect = `Your luck {x(LUCK)}, on its throw {x(LUCK * RAINBOW_LUCK)}`, example = "Diamond Rhino 1 in 16, on its throw 1 in 2.5" },
		-- ^ the real strings come from the game-code chat's function (the same as the roll). Its rule shares luck across the
		-- rare tiers and keeps the plain tier at 15% or more: for a typical player the rarest tier goes 6.4% to 40.6%,
		-- about 3 to 6 times, not 100 (the master chat, 2026-12-02); the sample shows numbers of that size
		{ id = "AutoDig", title = "AUTO-DIG", text = "Digs down for you. You still coax the animals.", robux = 199, icon = "shovel_FieldSpade", swatch = "Blue" },
		{ id = "Coins2x", title = "x2 COINS", text = "Every animal on your plot earns double.", robux = 249, icon = "icon_coin", swatch = "Orange" },
		{ id = "BigCage", title = "BIGGER CAGE", text = "Carry 2 more animals on every dig.", robux = 149, icon = "icon_cage", swatch = "Purple" },
		{ id = "BigPlot", title = "BIGGER PLOT", text = "Room for 6 more animals on your plot.", robux = 149, icon = "icon_fence", swatch = "Green" },
		{ id = "Vip", title = "VIP", text = "A VIP name tag, a VIP chat tag and the VIP shovel.", robux = 299, icon = "icon_upgrade", swatch = "Purple", state = "owned" },
	}
	-- the same items while the luck boost runs, at the luck cap, and for a player restricted from paid random items
	local function variant(change: (any) -> ()): { any }
		local out = {}
		for i, b in boosts do
			local c = table.clone(b)
			change(c)
			out[i] = c
		end
		return out
	end
	local boostsActive = variant(function(b)
		if b.id == "LuckyHour" then
			-- one runs: buying again adds 15:00, the luck stays x2 (never more than one x2 at once)
			b.state, b.left = "active", "12:34"
			b.effect = `Your luck {x(boostedLuck)} now. Another adds 15:00.`
			b.example = "Golden Hamster 1 in 50 now"
		end
	end)
	-- round 23: the bank of Lucky Hour time is full (grey FULL), and no Roblox price yet (NOT ON SALE)
	local boostsFull = variant(function(b)
		if b.id == "LuckyHour" then
			b.state, b.left = "full", "58:10"
			b.effect = "You have all the Lucky Hour time you can bank."
			b.example = nil
		end
	end)
	local boostsSoon = variant(function(b)
		if b.id == "LuckyHour" then
			b.state, b.robux = "soon", nil
		end
	end)
	local boostsMax = variant(function(b)
		if b.odds and b.id ~= "RainbowCake" then -- the rainbow snack lifts the cap: it is never "at the maximum"
			b.state = "max"
			b.effect = `Your luck is already at the maximum, {x(LUCK_CAP)}.`
			b.example, b.note = nil, nil
		end
	end)
	local boostsRestricted = variant(function(b)
		if b.odds then
			b.state = "restricted"
			b.note = if b.id == "RainbowCake" then "Not for sale on your account. Free: one every 1,000 throws." else "Luck boosts are not available on your account."
		end
	end)
	-- round 23: Lucky Hour's card is hidden on a restricted account (the game-code chat); its free line stays
	for i = #boostsRestricted, 1, -1 do
		if boostsRestricted[i].id == "LuckyHour" then
			table.remove(boostsRestricted, i)
		end
	end
	-- odds panel rows for the two open sample biomes
	local function oddsRows(biome: any, p: { [string]: number }): { any }
		local rows = {}
		for _, x in biome.animals do
			if p[x.id] then
				table.insert(rows, { id = x.id, name = x.name, rarity = x.rarity, found = x.found, percent = percentText(p[x.id] * 100), oneIn = oneIn(p[x.id]) })
			end
		end
		return rows
	end
	local mutationOdds = {}
	for _, m in { { "Muddy", 5, rgb(110, 80, 50) }, { "Frozen", 3, rgb(170, 220, 255) }, { "Golden", 2, rgb(255, 200, 40) }, { "Lava", 1, rgb(255, 90, 30) }, { "Toxic", 1, rgb(130, 230, 40) }, { "Neon", 1.2, rgb(255, 40, 200) }, { "Electric", 0.5, rgb(255, 230, 60) }, { "Diamond", 0.6, rgb(190, 240, 255) }, { "Shadow", 0.3, rgb(70, 50, 100) }, { "Rainbow", 0.2, rgb(255, 90, 200) }, { "Cosmic", 0.1, rgb(150, 90, 255) } } do
		table.insert(mutationOdds, { id = m[1], color = m[3], percent = percentText(m[2]), oneIn = oneIn(m[2] / 100) })
	end
	local sizeOdds = {}
	for _, s in { { "Tiny", 15 }, { "Normal", 70 }, { "Big", 12 }, { "Huge", 3 } } do -- GameConfig.Sizes
		table.insert(sizeOdds, { id = s[1], percent = percentText(s[2]), oneIn = oneIn(s[2] / 100) })
	end
	local oddsBiomes = {}
	local diveBiomes = {}
	for i, b in biomes do
		oddsBiomes[i] = { name = b.name, chip = b.chip, locked = b.locked }
		diveBiomes[i] = { name = b.name, chip = b.chip }
	end
	-- offline pay as GameConfig.Income works it out: 5% of live income, up to 2 hours
	local awaySeconds = 92 * 60
	local offlineCoins = 24 * 0.05 * math.min(awaySeconds, 2 * 3600)
	local Hud = mods.Hud
	-- round 11: quests from the game's own actions (digs, catches, smashes, Dig Power, the Index); the game has
	-- no quest rules yet, so goals and rewards are samples for Max
	local function quest(id: string, title: string, icon: string, text: string, cur: number, amount: number, rewards: { any }, state: string): { [string]: any }
		return { id = id, title = title, icon = icon, text = text, current = cur, amount = amount, rewards = rewards, state = state }
	end
	local questTabs = {
		{ id = "Daily", name = "DAILY", resetsIn = "5h 12m", quests = {
			quest("Digs", "Busy digger", "shovel_FieldSpade", "Go on 5 digs", 3, 5, { { icon = "icon_coin", text = "1.5K" } }, "active"),
			quest("Catches", "Animal friend", "icon_paw", "Catch 8 animals", 8, 8, { { icon = "icon_coin", text = "2.5K" }, { icon = "snack_Carrot", text = "x2" } }, "ready"),
			quest("Smashes", "Rock breaker", "icon_hammer", "Smash your boulder 200 times", 200, 200, { { icon = "snack_Berries", text = "x1" } }, "ready"),
		} },
		{ id = "Goals", name = "GOALS", quests = {
			quest("Wafer", "Deeper and deeper", "icon_upgrade", "Open Wafer Cliffs (Dig Power)", 1480, 2500, { { icon = "icon_coin", text = "10K" } }, "active"),
			quest("Collector", "Collector", "icon_book", "Find 10 kinds of animals", 7, 10, { { icon = "snack_GoldenTruffle", text = "x1" } }, "active"),
			quest("FirstRare", "Lucky find", "icon_paw", "Catch a Rare animal", 1, 1, { { icon = "icon_coin", text = "500" } }, "claimed"),
		} },
	}
	-- round 6: the plot holds 7 of 9 (3 rooms of 3, GameConfig.Burrow); the workshop's ladders from
	-- GameConfig.Lanterns, Cages and Burrow.roomPrices; an animal sells for 10 x its coins a second
	local function animal(uid: string?, id: string, name: string, rarity: string, perSecond: number, mutation: any?): { [string]: any }
		return { uid = uid, id = id, name = name, rarity = rarity, income = `+{Hud.Number(perSecond)}/s`, incomeValue = perSecond, coins = perSecond * 10, mutation = mutation }
	end
	local plotAnimals = {
		animal("u1", "Bunny", "Bunny", "Common", 2),
		animal("u2", "Meerkat", "Meerkat", "Common", 3),
		animal("u3", "Bunny", "Bunny", "Common", 3, { name = "Muddy", color = rgb(150, 105, 60) }),
		animal("u4", "Mole", "Mole", "Uncommon", 6),
		animal("u5", "Fox", "Fox", "Uncommon", 12, { name = "Frozen", color = rgb(170, 220, 255) }),
		animal("u6", "Hedgehog", "Hedgehog", "Rare", 18),
		animal("u7", "Axolotl", "Axolotl", "Uncommon", 30),
	}
	local fullPlot = table.clone(plotAnimals)
	table.insert(fullPlot, animal("u8", "CaveFrog", "Cave Frog", "Common", 24, { name = "Neon", color = rgb(255, 40, 200) }))
	table.insert(fullPlot, animal("u9", "QuartzLizard", "Quartz Lizard", "Common", 12))
	local incoming = animal(nil, "CrystalDeer", "Crystal Deer", "Rare", 45)
	incoming.new = true
	-- round 20: MY ANIMALS rows from the sample animals: the plot's, then the backpack's (uids kept, incoming's given one)
	local function mine(onPlot: { any }, inBag: { any }): { any }
		local out = {}
		for _, a in onPlot do
			table.insert(out, { uid = a.uid, id = a.id, name = a.name, rarity = a.rarity, mutation = a.mutation, rate = a.incomeValue, onPlot = true })
		end
		for i, a in inBag do
			table.insert(out, { uid = a.uid or ("b" .. i), id = a.id, name = a.name, rarity = a.rarity, mutation = a.mutation, rate = a.incomeValue, onPlot = false })
		end
		return out
	end
	-- round 20, phase 4: the advent calendar's EXAMPLE rewards (Max's to choose): coins, snacks, Dig Power, luck boosts
	-- (the clover: x2 luck for that long), and behind door 24 a Yeti
	local ADVENT = {
		{ "icon_coin", "500" }, { "snack_Carrot", "x3" }, { "icon_coin", "1K" }, { "icon_hammer", "+50" },
		{ "snack_Berries", "x5" }, { "icon_clover", "15 MIN" }, { "icon_coin", "2.5K" }, { "snack_GoldenTruffle", "x1" },
		{ "icon_coin", "5K" }, { "icon_hammer", "+150" }, { "snack_Fish", "x5" }, { "icon_clover", "30 MIN" },
		{ "icon_coin", "10K" }, { "snack_CrystalCandy", "x3" }, { "icon_coin", "15K" }, { "snack_GoldenTruffle", "x2" },
		{ "icon_hammer", "+400" }, { "icon_coin", "25K" }, { "icon_clover", "1 HOUR" }, { "snack_Steak", "x10" },
		{ "icon_coin", "50K" }, { "snack_GoldenTruffle", "x3" }, { "icon_coin", "100K" }, { "animal_Yeti", "YETI!" },
	}
	local function adventState(today: number, missed: { [number]: boolean }, claimedToday: boolean): { [string]: any }
		local days = {}
		for i, r in ADVENT do
			local st = if i < today then (if missed[i] then "missed" else "claimed")
				elseif i == today then (if claimedToday then "claimed" else "today")
				else "locked"
			days[i] = { day = i, state = st, icon = r[1], amount = r[2] }
		end
		return { days = days, today = today, nextIn = "14:32:10", note = "Missed doors stay shut.", examples = true }
	end
	-- round 22: the workshop's ladders after the shovel drop's rules (D1): GameConfig.Backpacks, GameConfig.Habitats
	-- (names, prices and numbers copied from it) and plot space (GameConfig.Burrow.roomPrices)
	local function ladders(backpack: number, habitat: number, rooms: number): { any }
		local B = { { "Pouch", 0, 10 }, { "Satchel", 150, 15 }, { "Rucksack", 1200, 20 }, { "Explorer Pack", 15000, 30 }, { "Travel Trunk", 250000, 45 }, { "Animal Wagon", 2000000, 60 } }
		local H = { { "Dirt Patch", 0, 1 }, { "Grass Patch", 300, 1.1 }, { "Garden", 2000, 1.21 }, { "Meadow", 12000, 1.33 }, { "Grove", 70000, 1.46 }, { "Pond Garden", 400000, 1.61 }, { "Sanctuary", 1300000, 1.77 }, { "Animal Paradise", 6000000, 1.95 } }
		local roomPrices = { 400, 3000, 20000, 120000, 700000, 4000000, 20000000, 100000000 }
		local b, h = B[backpack], H[habitat]
		local nb, nh = B[backpack + 1], H[habitat + 1]
		local function times(x: number): string
			local t = string.format("%.2f", x):gsub("0+$", ""):gsub("%.$", "")
			return "x" .. t
		end
		local roomTier = rooms - 1 -- 2 rooms is the first step
		return {
			{ id = "Backpack", title = "BACKPACK", icon = "icon_backpack", color = rgb(110, 190, 245), tier = backpack, tiers = #B, now = `{b[1]}, room for {b[3]}`, next = nb and nb[1], gain = nb and `+{nb[3] - b[3]} ROOM`, price = nb and nb[2], expected = nb and backpack + 1 },
			{ id = "Habitat", title = "HABITAT", icon = "icon_habitat", color = rgb(140, 220, 110), tier = habitat, tiers = #H, now = `{h[1]}, income {times(h[3])}`, next = nh and nh[1], gain = nh and `+{math.floor((nh[3] / h[3] - 1) * 100 + 0.5)}% INCOME`, price = nh and nh[2], expected = nh and habitat + 1 },
			{ id = "Room", title = "PLOT SPACE", icon = "icon_fence", color = rgb(255, 204, 90), tier = roomTier, tiers = 1 + #roomPrices, now = `{rooms * 3} animals on your plot`, next = if roomPrices[rooms - 1] then `{(rooms + 1) * 3} animals` else nil, gain = if roomPrices[rooms - 1] then "+3 ANIMALS" else nil, price = roomPrices[rooms - 1], expected = if roomPrices[rooms - 1] then rooms + 1 else nil },
		}
	end
	return {
		quests = { tabs = questTabs, tab = "Daily" },
		upgrades = { coins = coins, ladders = ladders(2, 3, 3) }, -- a Satchel, a Garden, 9 spots
		upgradesMax = { coins = 31_400_000, ladders = ladders(6, 8, 9) }, -- the best backpack and habitat; one room left
		sell = { coins = coins, used = 7, capacity = 9, animals = plotAnimals },
		-- round 20: MY ANIMALS. The plot's 7 of 9 (3 rooms), a backpack of 4; EQUIP BEST puts the Crystal Deer and the
		-- Cave Frog out (+2, the HUD's count); the next room is +3 spots for 3K (GameConfig.Burrow.roomPrices[2])
		myAnimals = { capacity = 9, animals = mine(plotAnimals, { incoming, animal("b2", "CaveFrog", "Cave Frog", "Common", 24, { name = "Neon", color = rgb(255, 40, 200) }), animal("b3", "Meerkat", "Meerkat", "Common", 1), animal("b4", "Bunny", "Bunny", "Common", 1) }), spot = { gain = 3, price = 3000, affordable = coins >= 3000 } },
		-- the plot full (9 of 9): PUT OUT says PLOT FULL; EQUIP BEST swaps the Crystal Deer in (+1)
		myAnimalsFull = { capacity = 9, animals = mine(fullPlot, { incoming, animal("b4", "Bunny", "Bunny", "Common", 1) }), spot = { gain = 3, price = 3000, affordable = coins >= 3000 } },
		-- a new player: 6 empty spots, nothing in the backpack, the next room 400
		myAnimalsEmpty = { capacity = 6, animals = {}, spot = { gain = 3, price = 400, affordable = true } },
		-- round 22: BACKPACK FULL (the throw refused). A Satchel (15) and 3 rooms (9): the weakest is a Meerkat on the plot;
		-- the next backpack, the Rucksack (20 for 1.2K), is affordable
		backpackFull = { weakest = { uid = "u2", id = "Meerkat", name = "Meerkat", rarity = "Common", coins = 30, onPlot = true, income = "+3/s" }, plot = { used = 9, capacity = 9 }, backpack = { used = 15, size = 15 }, nextPack = { name = "Rucksack", size = 20, price = 1200, affordable = true, expected = 3 } },
		-- the longest name the game has, in the backpack (it earns nothing there), and a Travel Trunk the player cannot pay
		backpackFullLong = { weakest = { uid = "b9", id = "AlbinoCrocodile", name = "Albino Crocodile", rarity = "Legendary", mutation = { name = "Rainbow", color = rgb(255, 90, 200) }, coins = 1_240_000, onPlot = false, income = "+12.4K/s" }, plot = { used = 27, capacity = 27 }, backpack = { used = 30, size = 30 }, nextPack = { name = "Travel Trunk", size = 45, price = 250_000, affordable = false, expected = 5 } },
		-- the Animal Wagon (60) owned: no bigger backpack
		backpackFullMax = { weakest = { uid = "b2", id = "CaveFrog", name = "Cave Frog", rarity = "Common", mutation = { name = "Neon", color = rgb(255, 40, 200) }, coins = 240, onPlot = false, income = "+24/s" }, plot = { used = 27, capacity = 27 }, backpack = { used = 60, size = 60 } },
		-- round 20, phase 4: the advent calendar on 2 December (door 1 open, door 2 today), on the 14th with doors 5 and 9
		-- missed, and the 14th once opened
		advent = adventState(2, {}, false),
		adventLate = adventState(14, { [5] = true, [9] = true }, false),
		adventClaimed = adventState(14, { [5] = true, [9] = true }, true),
		sellConfirm = { coins = coins, used = 7, capacity = 9, animals = plotAnimals, picked = { "u1", "u2" }, confirm = true },
		plotFull = { incoming = incoming, secondsLeft = 38, queue = 2, own = fullPlot },
		hud = { coins = coins, income = 24, luck = LUCK, power = 1480, biome = 2, gateFrom = 500, gateNext = 2500, found = found, total = total, shovelAlert = true, shopNew = true, dailyReady = true, questsReady = 2, betterAnimals = 2 },
		journal = { biomes = biomes, biome = 1, selected = "Fox", found = found, total = total, mutations = mutations },
		shop = { tab = "SHOVELS", coins = coins, luck = LUCK, power = 1480, shovels = shovels, boulders = boulders, boosts = boosts, examples = true, boostsNote = "Free Lucky Hour: 15 minutes every 200 throws. Next in 37 throws." },
		shopLate = { tab = "SHOVELS", coins = 250_000_000, luck = 6.5, power = 1480, shovels = lateShovels, boulders = boulders, boosts = boosts, examples = true, boostsNote = "Free Lucky Hour: 15 minutes every 200 throws. Next in 37 throws." },
		boostsActive = boostsActive,
		boostsFull = boostsFull,
		boostsSoon = boostsSoon,
		boostsMax = boostsMax,
		boostsRestricted = boostsRestricted,
		snacks = { snacks = snacks, picked = "Carrot", coins = coins, shovelLuck = LUCK, cap = 32 }, -- GameConfig.Luck.cap (32 since 2026-12-02)
		daily = { days = days, today = 3, claimedToday = false, nextIn = "14:32:08" },
		-- the Pebble Pile in use (tier 2, +2 a smash), the Chalk Rock next (GameConfig.Smash)
		smash = {
			mode = "on",
			boulder = { id = "Pebbles", name = "Pebble Pile", tier = 2, perSmash = 2, color = rgb(165, 155, 140) },
			crack = 7,
			crackEvery = 12,
			crackMultiplier = 4,
			nextBiome = "Wafer Cliffs",
			eta = "8 min 20 s",
			upgrade = { name = "Chalk Rock", price = 47000, affordable = false },
		},
		-- round 5: the dig. Crystal Falls is the deepest open biome; the Oil Lamp (55 s) and the Crate
		-- (5 animals) from GameConfig.Lanterns and Cages; luck = shovel x1.65 x Carrot x1.1
		dive = {
			mode = "spot",
			biomes = diveBiomes,
			target = 2,
			open = 2,
			snack = { id = "Carrot", name = "Carrot", count = 3 },
			luck = LUCK * 1.1,
			depth = 38,
			lanternLeft = 37,
			lanternMax = 55,
			capacity = 5,
			caught = { { id = "CaveFrog", rarity = "Common" }, { id = "Axolotl", rarity = "Uncommon" } },
		},
		summary = {
			reason = "CageFull",
			depth = 41,
			biome = { name = "Crystal Falls", chip = Theme.Biomes[2].chip },
			record = true,
			haul = {
				{ id = "CaveFrog", name = "Cave Frog", rarity = "Common" },
				{ id = "Axolotl", name = "Axolotl", rarity = "Uncommon" },
				{ id = "QuartzLizard", name = "Quartz Lizard", rarity = "Common", new = true },
				{ id = "GemTortoise", name = "Gem Tortoise", rarity = "Uncommon", new = true, mutation = { name = "Golden", color = rgb(255, 200, 40) } },
				{ id = "CaveFrog", name = "Cave Frog", rarity = "Common", mutation = { name = "Neon", color = rgb(255, 40, 200) } },
			},
			income = "+118/s",
		},
		summaryEmpty = { reason = "Lantern", depth = 12, biome = { name = "Blossom Valley", chip = Theme.Biomes[1].chip }, haul = {} },
		codes = { typed = "DIGDAY", status = "CODE REDEEMED! +500 COINS", ok = true, used = { "DIGDAY", "BUNNY100", "SLOPLAB" } },
		settings = { Music = 0.6, Sounds = 0.8, LowGraphics = false, CameraShake = true, QuickReveals = false },
		offline = {
			coins = "+" .. Hud.Number(offlineCoins),
			away = "You were away for 1 h 32 min",
			note = "Your animals keep earning while you're away: 5% of their coins, for up to 2 hours.",
		},
		rebirth = { -- GameConfig.Rebirth: cost 100M x 5^n, coins x2^n; Q8 keeps and resets
			rebirths = 0,
			now = 1,
			after = 2,
			coins = 62_400_000,
			cost = 100_000_000,
			biome = "Upside Outback",
			biomeOpen = true,
			keep = { "Shovels", "Boulders", "Animal Index", "Deepest record" },
			reset = { "Coins", "Dig Power (train to reopen biomes)", "Snacks", "Caught animals" },
		},
		odds = {
			biomes = oddsBiomes,
			biome = 1,
			luck = x(LUCK),
			luckNote = `Your luck {x(LUCK)} comes from your shovel ({x(LUCK)}) with no snack. It makes the rarest animal in each biome {LUCK} times as likely; Common animals get a little less likely. Nothing is ever certain.`,
			rows = oddsRows(biomes[1], p1),
			rows2 = oddsRows(biomes[2], p2),
			-- round 12: the same biome while the x2 LUCK boost runs (the odds a player sees then)
			rowsBoost = oddsRows(biomes[1], rankedOdds(tiers1, math.min(LUCK * 2, LUCK_CAP))),
			luckBoost = x(math.min(LUCK * 2, LUCK_CAP)),
			luckNoteBoost = `Your luck {x(math.min(LUCK * 2, LUCK_CAP))}: your shovel's {x(LUCK)}, doubled by your x2 LUCK boost for 12:34 more. Every chance below already counts it; when the boost ends, they go back.`,
			mutations = mutationOdds,
			sizes = sizeOdds,
			footer = "Every den rolls its animal, then a mutation and a size. Mutations and sizes are the same in every biome; luck does not change them.",
		},
		catch = { id = "Hedgehog", name = "Hedgehog", rarity = "Rare", mutation = { name = "Muddy", color = rgb(150, 105, 60) }, size = "Big", oneIn = odds(p1, "Hedgehog"), income = "+31/s", new = true },
		catchRare = { id = "DiamondRhino", name = "Diamond Rhino", rarity = "Legendary", mutation = { name = "Golden", color = rgb(255, 200, 40) }, oneIn = odds(p2, "DiamondRhino"), income = "+2.9K/s", new = true },
	}
end

---------------------------------------------------------------------------
-- screens
---------------------------------------------------------------------------

local function screen(name: string, order: number, insets: Enum.ScreenInsets): ScreenGui
	for _, n in { name, name .. "Backdrop" } do -- round 13: panels make a backdrop gui beside theirs
		local old = StarterGui:FindFirstChild(n)
		if old then
			old:Destroy()
		end
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = name
	gui.DisplayOrder = order
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.ScreenInsets = insets
	gui.SafeAreaCompatibility = Enum.SafeAreaCompatibility.None
	gui.Parent = StarterGui
	return gui
end

local function ghost(gui: ScreenGui, kind: string, panelOpen: boolean?)
	gui:ClearAllChildren()
	if kind ~= "phone" and kind ~= "tablet" then
		return
	end
	local function shape(position: UDim2, size: UDim2, round: boolean, anchor: Vector2?)
		local f = Instance.new("Frame")
		f.AnchorPoint = anchor or Vector2.zero
		f.Position = position
		f.Size = size
		f.BackgroundColor3 = Color3.new(0, 0, 0)
		f.BackgroundTransparency = 0.6
		f.BorderSizePixel = 0
		local c = Instance.new("UICorner")
		c.CornerRadius = if round then UDim.new(1, 0) else UDim.new(0, 12)
		c.Parent = f
		local s = Instance.new("UIStroke")
		s.Color = Color3.new(1, 1, 1)
		s.Transparency = 0.5
		s.Thickness = 2
		s.Parent = f
		f.Parent = gui
	end
	-- Roblox top bar: menu button and the unibar pill, top left
	shape(UDim2.fromOffset(12, 7), UDim2.fromOffset(44, 44), false)
	shape(UDim2.fromOffset(64, 7), UDim2.fromOffset(98, 44), true)
	local small = true
	local camera = workspace.CurrentCamera
	if camera then
		small = math.min(camera.ViewportSize.X, camera.ViewportSize.Y) <= 500
	end
	-- move stick (appears where the thumb lands; drawn at its usual spot) and the jump button;
	-- left out while a panel is open (the panel takes the touches there)
	if panelOpen then
		return
	end
	if small then
		shape(UDim2.new(0, 40, 1, -150), UDim2.fromOffset(110, 110), true)
		shape(UDim2.new(1, -95, 1, -90), UDim2.fromOffset(70, 70), true)
	else
		shape(UDim2.new(0, 60, 1, -230), UDim2.fromOffset(160, 160), true)
		shape(UDim2.new(1, -170, 1, -210), UDim2.fromOffset(120, 120), true)
	end
end

function Preview.build(): string
	-- the guide runs a per-frame connection and a world part: stop the old one first
	local old = G.GuiDraft
	if old and old.guide then
		pcall(old.guide.destroy)
	end
	local mods = G.GuiDraftMods or Preview.modules()
	local data = Preview.sample()
	local hudGui = screen("DraftHud", 4, Enum.ScreenInsets.CoreUISafeInsets)
	-- stands in for a TopbarSafeInsets gui: in Edit there is no top bar, so draw its row. Inside
	-- the device's safe area, like Roblox's own top bar (round 5: a full-screen row put the gear
	-- under the rounded corner on notched phones, 37 px past the safe area)
	local topGui = screen("DraftHudTop", 5, Enum.ScreenInsets.DeviceSafeInsets)
	local topRow = Instance.new("Frame")
	topRow.Name = "TopRow"
	topRow.BackgroundTransparency = 1
	topRow.Position = UDim2.fromOffset(170, 0) -- right of Roblox's menu button and unibar
	topRow.Size = UDim2.new(1, -170, 0, TOPBAR)
	topRow.Parent = topGui
	local hud = mods.Hud.new(hudGui, topRow)
	hud.set(data.hud)
	local journalGui = screen("DraftJournal", 21, Enum.ScreenInsets.DeviceSafeInsets)
	local journal = mods.Journal.new(journalGui)
	local shopGui = screen("DraftShop", 20, Enum.ScreenInsets.DeviceSafeInsets)
	local shop = mods.Shop.new(shopGui)
	-- round 20: the Robux SHOP apart from the SHOVEL SHOP (Max: "i dont want players to confuse the shovel shop with the robux shop")
	local robuxShopGui = screen("DraftRobuxShop", 21, Enum.ScreenInsets.DeviceSafeInsets)
	local robuxShop = mods.Shop.new(robuxShopGui, "robux")
	-- round 2
	local catchGui = screen("DraftCatch", 6, Enum.ScreenInsets.CoreUISafeInsets)
	local catch = mods.CatchCard.new(catchGui)
	local settingsGui = screen("DraftSettings", 22, Enum.ScreenInsets.DeviceSafeInsets)
	local settings = mods.Settings.new(settingsGui)
	local offlineGui = screen("DraftOffline", 23, Enum.ScreenInsets.DeviceSafeInsets)
	local offline = mods.Offline.new(offlineGui)
	local rebirthGui = screen("DraftRebirth", 24, Enum.ScreenInsets.DeviceSafeInsets)
	local rebirth = mods.Rebirth.new(rebirthGui)
	local oddsGui = screen("DraftOdds", 25, Enum.ScreenInsets.DeviceSafeInsets)
	local odds = mods.OddsPanel.new(oddsGui)
	-- round 3
	local snacksGui = screen("DraftSnacks", 26, Enum.ScreenInsets.DeviceSafeInsets)
	local snacks = mods.Snacks.new(snacksGui)
	local dailyGui = screen("DraftDaily", 27, Enum.ScreenInsets.DeviceSafeInsets)
	local daily = mods.Daily.new(dailyGui)
	local toastsGui = screen("DraftToasts", 30, Enum.ScreenInsets.CoreUISafeInsets)
	local toasts = mods.Toasts.new(toastsGui)
	-- round 4
	local smashGui = screen("DraftSmash", 6, Enum.ScreenInsets.CoreUISafeInsets)
	local smash = mods.SmashHud.new(smashGui)
	local codesGui = screen("DraftCodes", 28, Enum.ScreenInsets.DeviceSafeInsets)
	local codes = mods.Codes.new(codesGui)
	-- round 5
	local diveGui = screen("DraftDive", 7, Enum.ScreenInsets.CoreUISafeInsets)
	local dive = mods.DiveHud.new(diveGui, topRow)
	local summaryGui = screen("DraftSummary", 29, Enum.ScreenInsets.DeviceSafeInsets)
	local summary = mods.DiveSummary.new(summaryGui)
	-- round 6
	local upgradesGui = screen("DraftUpgrades", 31, Enum.ScreenInsets.DeviceSafeInsets)
	local upgrades = mods.Upgrades.new(upgradesGui)
	local sellGui = screen("DraftSell", 32, Enum.ScreenInsets.DeviceSafeInsets)
	local sell = mods.Sell.new(sellGui)
	local plotFullGui = screen("DraftPlotFull", 33, Enum.ScreenInsets.DeviceSafeInsets)
	local plotFull = mods.PlotFull.new(plotFullGui)
	-- round 20, phase 2: MY ANIMALS (opened from the HUD's MY ANIMALS button)
	local myAnimalsGui = screen("DraftMyAnimals", 34, Enum.ScreenInsets.DeviceSafeInsets)
	local myAnimals = mods.MyAnimals.new(myAnimalsGui)
	-- round 21: the shovel drop's readouts (DropHud): a DeviceSafeInsets gui and a viewport gui for its world lines
	local dropGui = screen("DraftDrop", 7, Enum.ScreenInsets.DeviceSafeInsets)
	local dropLinesGui = screen("DraftDropLines", 6, Enum.ScreenInsets.None)
	local drop = mods.DropHud.new(dropGui, dropLinesGui)
	-- round 20, phase 4: the advent calendar
	local adventGui = screen("DraftAdvent", 35, Enum.ScreenInsets.DeviceSafeInsets)
	local advent = mods.Advent.new(adventGui)
	-- round 22: BACKPACK FULL (a throw refused)
	local backpackFullGui = screen("DraftBackpackFull", 36, Enum.ScreenInsets.DeviceSafeInsets)
	local backpackFull = mods.BackpackFull.new(backpackFullGui)
	-- round 7: the first minute's guide and the loading screen
	local guideGui = screen("DraftGuide", 40, Enum.ScreenInsets.DeviceSafeInsets)
	local guide = mods.Guide.new(guideGui)
	local loadingGui = screen("DraftLoading", 90, Enum.ScreenInsets.None)
	local loading = mods.Loading.new(loadingGui)
	-- round 9: breakthrough announcements (phones: in the top bar row)
	local announceGui = screen("DraftAnnounce", 8, Enum.ScreenInsets.CoreUISafeInsets)
	local announce = mods.Announce.new(announceGui, topRow)
	-- round 10: the moment after a rebirth (full screen, over everything)
	local rebirthDoneGui = screen("DraftRebirthDone", 95, Enum.ScreenInsets.None)
	local rebirthDone = mods.RebirthDone.new(rebirthDoneGui)
	-- round 11: the quest board
	local questsGui = screen("DraftQuests", 34, Enum.ScreenInsets.DeviceSafeInsets)
	local quests = mods.Quests.new(questsGui)
	-- round 13: the reward moment (full screen, over the HUD and panels)
	local revealGui = screen("DraftReveal", 96, Enum.ScreenInsets.None)
	local reveal = mods.Reveal.new(revealGui)
	-- round 15: the dig bar (over the HUD, under the panels) and its soil wipe (edge to edge)
	local digChargeGui = screen("DraftDigCharge", 9, Enum.ScreenInsets.CoreUISafeInsets)
	local digWipeGui = screen("DraftDigWipe", 97, Enum.ScreenInsets.None)
	local digCharge = mods.DigCharge.new(digChargeGui, digWipeGui)
	-- round 18: the biome banner (over the HUD, under the dig bar's wipe). DeviceSafeInsets: the first entry's card sits
	-- in the top bar row's free middle. Timings: a copy of what GameConfig.Reveal will hold (the reveal spec's numbers).
	local biomeBannerGui = screen("DraftBiomeBanner", 10, Enum.ScreenInsets.DeviceSafeInsets)
	local biomeBanner = mods.BiomeBanner.new(biomeBannerGui, { dive = 1.2, hold = 1.8, fade = 0.3, repeatSeconds = 2.2 })
	local ghostGui = screen("DraftGhosts", 100, Enum.ScreenInsets.DeviceSafeInsets)
	G.GuiDraft = {
		mods = mods,
		data = data,
		hud = hud,
		journal = journal,
		shop = shop,
		robuxShop = robuxShop,
		catch = catch,
		settings = settings,
		offline = offline,
		rebirth = rebirth,
		odds = odds,
		snacks = snacks,
		daily = daily,
		toasts = toasts,
		smash = smash,
		codes = codes,
		dive = dive,
		summary = summary,
		upgrades = upgrades,
		sell = sell,
		plotFull = plotFull,
		myAnimals = myAnimals,
		backpackFull = backpackFull,
		drop = drop,
		advent = advent,
		guide = guide,
		loading = loading,
		announce = announce,
		rebirthDone = rebirthDone,
		quests = quests,
		reveal = reveal,
		digCharge = digCharge,
		biomeBanner = biomeBanner,
		guis = { biomeBanner = biomeBannerGui, digCharge = digChargeGui, digWipe = digWipeGui, reveal = revealGui, hud = hudGui, hudTop = topGui, journal = journalGui, shop = shopGui, robuxShop = robuxShopGui, catch = catchGui, settings = settingsGui, offline = offlineGui, rebirth = rebirthGui, odds = oddsGui, snacks = snacksGui, daily = dailyGui, toasts = toastsGui, smash = smashGui, codes = codesGui, dive = diveGui, summary = summaryGui, upgrades = upgradesGui, sell = sellGui, plotFull = plotFullGui, myAnimals = myAnimalsGui, backpackFull = backpackFullGui, drop = dropGui, dropLines = dropLinesGui, advent = adventGui, guide = guideGui, loading = loadingGui, announce = announceGui, rebirthDone = rebirthDoneGui, quests = questsGui, ghost = ghostGui },
		kind = "desktop",
	}
	Preview.relayout()
	journal.set(data.journal)
	shop.set(data.shop)
	local robuxStart = table.clone(data.shop)
	robuxStart.tab = "BOOSTS"
	robuxShop.set(robuxStart)
	settings.set(data.settings)
	offline.set(data.offline)
	rebirth.set(data.rebirth)
	odds.set(data.odds)
	snacks.set(data.snacks)
	daily.set(data.daily)
	smash.set(data.smash)
	codes.set(data.codes)
	dive.set(data.dive)
	summary.set(data.summary)
	upgrades.set(data.upgrades)
	sell.set(data.sell)
	plotFull.set(data.plotFull)
	myAnimals.set(data.myAnimals)
	backpackFull.set(data.backpackFull)
	loading.set({ progress = 0.64, tip = "Tip: snacks make rare animals more likely. Pick one before you dig!", done = false })
	-- the first rebirth (GameConfig.Rebirth: x2 coins); kept and reset by decision Q8, in short words
	rebirthDone.set({ rebirths = 1, multiplier = 2, keep = { "Shovels", "Boulders", "Index", "Deepest record" }, reset = { "Coins", "Dig Power", "Snacks", "Plot animals" } })
	-- round 22: Kit panels start closed (the game opens them); the preview shows each one, and P.show turns its gui on
	for _, g in StarterGui:GetChildren() do
		if g:IsA("ScreenGui") and string.sub(g.Name, 1, 5) == "Draft" then
			for _, child in g:GetChildren() do
				if child:IsA("GuiObject") and child:GetAttribute("KitPanel") then
					child.Visible = true
				end
			end
		end
	end
	-- round 13: idle animation time is counted from here (Preview.at)
	G.GuiDraftBuildClock = mods.Motion.now()
	return "built"
end

function Preview.relayout()
	local d = G.GuiDraft
	local mods = d.mods
	local touch = d.kind == "phone" or d.kind == "tablet"
	for name, gui in d.guis do
		if name ~= "ghost" and name ~= "hudTop" and name ~= "digCharge" and name ~= "biomeBanner" then
			local p = mods.Device.Profile(gui)
			p.touch = touch
			local hudLike = name == "hud" or name == "catch" or name == "smash" or name == "toasts" or name == "dive" or name == "guide" or name == "announce" or name == "drop"
			p.insetTop = if hudLike then TOPBAR else 0
			if hudLike then
				-- in the game the HUD's CoreUISafeInsets gui is already TOPBAR shorter; in Edit
				-- it is not, so scale from the height the game would give it
				p.hud = mods.Device.HudScale(p.kind, gui.AbsoluteSize - Vector2.new(0, TOPBAR))
			end
			local screenObject = d[name]
			if screenObject and screenObject.layout then
				screenObject.layout(p)
			end
		end
	end
	-- round 15: the dig bar after the HUD (it keeps clear of the DIG button); HUD-like insets
	if d.digCharge then
		local p = mods.Device.Profile(d.guis.digCharge)
		p.touch = touch
		p.insetTop = TOPBAR
		p.hud = mods.Device.HudScale(p.kind, d.guis.digCharge.AbsoluteSize - Vector2.new(0, TOPBAR))
		d.digCharge.layout(p, { d.hud.clusters.Dig })
	end
	-- round 17: the biome banner after the HUD too (its short strip keeps left of the coin card on phones)
	if d.biomeBanner then
		local p = mods.Device.Profile(d.guis.biomeBanner)
		p.touch = touch
		p.insetTop = TOPBAR
		p.hud = mods.Device.HudScale(p.kind, d.guis.biomeBanner.AbsoluteSize - Vector2.new(0, TOPBAR))
		local avoid: { GuiObject } = { d.hud.clusters.Stats }
		for _, name in { "Cage", "DigBar" } do
			local f = d.guis.dive:FindFirstChild(name, true)
			if f and f:IsA("GuiObject") then
				table.insert(avoid, f)
			end
		end
		d.biomeBanner.layout(p, avoid)
	end
	ghost(d.guis.ghost, d.kind, d.panelOpen)
	-- round 7: the dive HUD keeps its ring under the guide's line while both show
	if d.guide and d.dive then
		local both = d.guis.guide.Enabled and d.guis.dive.Enabled
		d.guide.below(if both then d.dive.topTaken() else nil)
		d.dive.reserveTop(if both then d.guide.lineBottom() else nil)
	end
end

local DEVICES = {
	phone = { id = "iphone_7", kind = "phone" },
	phone_android = { id = "samsung_galaxy_a16", kind = "phone" },
	phone_wide = { id = "iphone_13", kind = "phone" },
	phone_max = { id = "iphone_16_pro_max", kind = "phone" },
	tablet = { id = "ipad_9th_generation", kind = "tablet" },
	tablet_wide = { id = "samsung_galaxy_tab_a9", kind = "tablet" },
	desktop = { id = nil, kind = "desktop" },
}

function Preview.device(which: string): string
	local d = G.GuiDraft
	local def = DEVICES[which]
	assert(def, "unknown device " .. which)
	local svc = game:GetService("StudioDeviceSimulatorService") :: any
	if def.id then
		svc:SetDeviceAsync(def.id)
		svc:SetOrientationAsync(Enum.ScreenOrientation.LandscapeRight) -- after the device: the other order errors
	else
		pcall(function()
			svc:StopSimulationAsync()
		end)
	end
	task.wait(1)
	d.kind = def.kind
	d.mods.Device.Force(def.kind)
	Preview.relayout()
	task.wait(0.3)
	Preview.relayout() -- once more after the gui sizes settle
	local camera = workspace.CurrentCamera
	return `{which}: viewport {camera and camera.ViewportSize or "?"}`
end

-- Edit camera views (the world place's own coordinates).
local VIEWS = {
	hub = CFrame.lookAt(Vector3.new(-6, 56.6, 89), Vector3.new(-6, 56.6, 89) + Vector3.new(0, -0.5, -0.86)),
}

local function touchScreenOf(d: any): boolean
	return d.kind == "phone" or d.kind == "tablet"
end

-- round 16: the dig bar's gameplay numbers, a copy of GameConfig.DigBar as the scripting session wrote it
-- (2026-12-02; its placeholders: Max named only PERFECT and BAD). Head starts in studs; metres on screen =
-- studs x 0.28 (Depth.metresPerStud). Max's rule: BAD gives nothing.
local DIG_BAR = {
	swing = 1.8, -- swingSeconds
	startDelay = 0.36,
	auto = 7.2, -- autoSeconds: four whole swings, so the bar's own press lands at the bottom (BAD), as the server judges it
	zones = {
		{ id = "Bad", from = 0, headStart = 0 },
		{ id = "Good", from = 0.40, headStart = 7 }, -- Max, 2026-12-02: "0 / 7 / 13 / 20"
		{ id = "Great", from = 0.70, headStart = 13 },
		{ id = "Perfect", from = 0.88, headStart = 20 },
	},
}
local METRES_PER_STUD = 0.28
local function digBarOpts(d: any): { [string]: any }
	return {
		zones = DIG_BAR.zones,
		swing = DIG_BAR.swing,
		startDelay = DIG_BAR.startDelay,
		auto = DIG_BAR.auto,
		format = function(studs: number): string
			return `+{math.floor(studs * METRES_PER_STUD + 0.5)} m`
		end,
		caption = "HEAD START",
		input = if touchScreenOf(d) then "touch" else "mouse",
		shovel = "shovel_MoleClaw",
	}
end

-- round 18: the biome banner's samples (depths: each band's top x 0.28 m a stud, the scripting plan's table)
local BIOME_DEPTHS = { "2 m", "38 m", "74 m", "110 m", "146 m", "182 m", "218 m", "254 m", "290 m", "326 m" }

-- round 21: the shovel drop (DropHud). This copy's four built biomes in metres below the rim (the world's floors: biome i
-- from y -17 - 128 (i - 1) to -142 - 128 (i - 1); the rest floor at y -8; 0.28 m a stud). Three levels a biome (Max,
-- 2026-12-02) as thirds: an assumption until the game-code chat writes the rule. The "Up to" tiers as in its block-out.
local DROP_REST_Y = -8
local DROP_M = { { 0, 37.9 }, { 37.9, 73.8 }, { 73.8, 109.6 }, { 109.6, 145.4 } }
local DROP_TIERS = { "Epic", "Epic", "Epic", "Legendary" }
local DROP_RECORD = 135.1
local function dropLevel(depth: number): (number, number, number)
	for i, r in DROP_M do
		if depth < r[2] or i == #DROP_M then
			local share = math.clamp((depth - r[1]) / (r[2] - r[1]), 0, 0.9999)
			local level = math.floor(share * 3) + 1
			return i, level, share * 3 - (level - 1)
		end
	end
	return 1, 1, 0
end

function Preview.show(which: string): string
	local d = G.GuiDraft
	-- round 18: the biome banner: the first entry at the reveal's hold (the HUD slid away), the same with reduced motion,
	-- a long name, and a later entry while digging
	-- round 21: the shovel drop's readouts over a view down this copy's pit (the camera above the shovel, like the
	-- block-out's fall camera); the HUD hidden as the drop hides it; Roblox's controls (ghosts) stay, as in the drop
	-- round 22: drop_catch_pack, the card of an animal that goes to the backpack (TO BACKPACK), with NEW! too
	-- round 22c: drop_rainbow, a rainbow snack throw (the cap lifted): luck x1,518 on the card, the catch a Secret
	-- round 23: drop_lucky, a throw under Lucky Hour (the tag under the luck card; the luck already doubled)
	local dropStates = { drop_fall = true, drop_deep = true, drop_record = true, drop_catch = true, drop_catch_typing = true, drop_catch_pack = true, drop_rainbow = true, drop_lucky = true }
	if dropStates[which] then
		local Motion = d.mods.Motion
		local Theme = d.mods.Theme
		Motion.freeze(true)
		for name, g in d.guis do
			g.Enabled = name == "drop" or name == "dropLines" or name == "ghost"
		end
		local blur = Lighting:FindFirstChild("DraftBlur")
		if blur and blur:IsA("BlurEffect") then
			blur.Size = 0
		end
		d.panelOpen = false
		ghost(d.guis.ghost, d.kind, false)
		local depth = if which == "drop_fall" or which == "drop_lucky" then 44.9 elseif which == "drop_deep" then 124.1 else 136.8
		local stopped = which == "drop_catch" or which == "drop_catch_typing" or which == "drop_catch_pack" or which == "drop_rainbow"
		local function worldY(m: number): number
			return DROP_REST_Y - m / 0.28
		end
		local cam = workspace.CurrentCamera
		cam.FieldOfView = 70
		local y = worldY(depth)
		local eye = if stopped then Vector3.new(0, y + 8, 14) else Vector3.new(0, y + 14, 16)
		Preview.view("drop", CFrame.lookAt(eye, Vector3.new(0, y - (if stopped then 1 else 6), 0)))
		d.dropCam = true
		task.wait(0.05)
		Preview.relayout()
		local biomes = {}
		for i, r in DROP_M do
			biomes[i] = { name = Theme.Biomes[i].name, chip = Theme.Biomes[i].chip, from = r[1], to = r[2] }
		end
		local hud = d.drop
		hud.start({ biomes = biomes, maxDepth = DROP_M[#DROP_M][2], record = DROP_RECORD })
		local b, level, through = dropLevel(depth)
		local p = cam:WorldToViewportPoint(Vector3.new(0, y, 0))
		local r = cam:WorldToViewportPoint(Vector3.new(0, worldY(DROP_RECORD), 0))
		local recordY = if depth < DROP_RECORD and r.Z > 0 and r.Y >= 0 and r.Y <= cam.ViewportSize.Y then r.Y else nil
		local luck = if which == "drop_fall" then 3.16 elseif which == "drop_deep" then 6.98 elseif which == "drop_rainbow" then 1518.4 elseif which == "drop_lucky" then 6.32 else 7.59
		hud.update({ depth = depth, biome = b, level = level, through = through, luck = luck, tier = if which == "drop_rainbow" then "Secret" else DROP_TIERS[b], focus = Vector2.new(p.X, p.Y), recordY = recordY, boost = if which == "drop_lucky" then "LUCKY HOUR x2" else nil })
		hud.setSkip(not stopped)
		if which == "drop_record" then
			hud.newRecord()
		end
		if stopped then
			if which == "drop_rainbow" then
				hud.card({ name = "Core Dragon", rarity = "Secret", mutation = { name = "Rainbow", color = Color3.fromRGB(255, 90, 200) }, new = true, luck = 1518.4, income = "+98.5K/s", goes = "plot" })
			else
				hud.card({ name = "Axolotl", rarity = "Uncommon", mutation = { name = "Golden", color = Color3.fromRGB(255, 200, 40) }, new = true, luck = 7.59, income = "+90/s", goes = if which == "drop_catch_pack" then "pack" else "plot" })
			end
		end
		Preview.advance(Motion, Motion.now() + (if which == "drop_record" then 0.45 else 0.6))
		if which == "drop_catch_typing" then
			hud.cardLetters(4)
		end
		-- the preview's stand-in for the thrown shovel (in the game it is the block-out's 3D model)
		local lines = d.guis.dropLines
		local stand = lines:FindFirstChild("PreviewShovel")
		if stand then
			stand:Destroy()
		end
		if not stopped then
			local size = 150 * math.clamp(cam.ViewportSize.Y / 753, 0.45, 1.2)
			d.mods.Kit.image("shovel_FieldSpade", { Name = "PreviewShovel", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(p.X, p.Y), Size = UDim2.fromOffset(size, size), Rotation = -45, ZIndex = 1, Parent = lines })
		end
		return `showing {which}`
	end
	local bannerStates = { reveal_biome = true, reveal_biome_reduced = true, reveal_biome_long = true, biome_banner = true }
	if bannerStates[which] then
		Preview.show("dive")
		if which == "biome_banner" then
			-- the dig bar names the biome the banner announces (Wafer Cliffs, 74 m), not the dive state's Crystal Falls
			local s = table.clone(d.data.dive)
			s.mode, s.target, s.open, s.depth = "dive", 3, 3, 74
			d.dive.set(s)
		end
		local Motion = d.mods.Motion
		Motion.freeze(true)
		d.guis.biomeBanner.Enabled = true
		task.wait(0.05)
		Preview.relayout()
		if which == "biome_banner" then
			d.biomeBanner.show(3, false, { depth = BIOME_DEPTHS[3] })
			Preview.advance(Motion, Motion.now() + 0.6)
		else
			d.hud.setHidden(true)
			d.dive.setHidden(true)
			Motion.setReduced(if which == "reveal_biome_reduced" then true else nil)
			if which == "reveal_biome_long" then
				d.biomeBanner.show(7, true, { depth = BIOME_DEPTHS[7] }) -- Upside Outback: the longest working name
			else
				d.biomeBanner.show(1, true, { depth = BIOME_DEPTHS[1] })
			end
			-- the hold beat: the dive (1.2 s), the fade (0.3 s), then a moment
			Preview.advance(Motion, Motion.now() + (if which == "reveal_biome_reduced" then 0.6 else 1.2 + 0.3 + 0.4))
			Motion.setReduced(nil)
		end
		return `showing {which}`
	end
	-- round 21: leaving the drop's states: its readouts off, the stand-in shovel gone, the hub camera back
	if d.drop then
		d.drop.stop()
		local stand = d.guis.dropLines:FindFirstChild("PreviewShovel")
		if stand then
			stand:Destroy()
		end
		if d.dropCam then
			d.dropCam = false
			Preview.view("hub")
		end
	end
	-- round 17: every other state: the HUD back in place, no banner
	if d.biomeBanner then
		local Motion = d.mods.Motion
		Motion.freeze(true)
		d.hud.setHidden(false)
		d.dive.setHidden(false)
		d.biomeBanner.hide()
		Preview.advance(Motion, Motion.now() + 0.4)
		d.guis.biomeBanner.Enabled = false
	end
	local touch = d.kind == "phone" or d.kind == "tablet"
	-- round 5: the dig (at the dig spot, digging, at a den, the coax ring before and in its window)
	local digStates = { digspot = true, dive = true, den = true, ring = true, ring_now = true, first_coax = true, digspot_rush = true, digspot_rush_other = true, dive_auto = true }
	-- round 7: the first minute
	local firstStates = { first_spawn = true, first_go = true, first_behind = true, first_coax = true }
	local loadingState = which == "loading" or which == "loading_done"
	-- round 9: announcements over the depth gauge
	local announceStates = { announce_find = true, announce_secret = true, announce_break = true, announce_rush = true }
	local digging = digStates[which] == true and which ~= "digspot" and which ~= "digspot_rush" and which ~= "digspot_rush_other"
	-- round 23: reveal_lucky, the free Lucky Hour every 200 throws (its clover flies to the HUD's luck chip)
	local revealState = which == "reveal" or which == "reveal_unlock" or which == "reveal_chest" or which == "reveal_lucky"
	-- round 15: walking up to the pit and the dig bar
	-- round 22: the snack chip's states charge like dig_charge (dig_snack: a snack to use; armed; none left)
	-- round 22b: dig_snack_arming (the snack mid-flight to the shovel), dig_snack_throw (an armed throw: the burst and the luck)
	-- round 22c: the snack bar: dig_snack_rainbow (the Robux snack armed), dig_snack_restricted (no Robux path),
	-- dig_snack_many (every snack owned: the three strongest show)
	local DIG_HEIGHTS = { dig_charge = 0.62, dig_perfect = 0.95, dig_great = 0.79, dig_good = 0.55, dig_bad = 0.22, dig_snack = 0.45, dig_snack_armed = 0.7, dig_snack_none = 0.3, dig_snack_arming = 0.5, dig_snack_throw = 0.84, dig_snack_rainbow = 0.66, dig_snack_restricted = 0.4, dig_snack_many = 0.58 }
	local pitState = which == "pit_away" or which == "pit_arrive" or DIG_HEIGHTS[which] ~= nil
	local onHud = pitState or revealState or which == "hud" or which == "catch" or which == "catch_rare" or which == "toasts" or which == "smash" or which == "smash_warn" or digStates[which] == true or firstStates[which] == true or loadingState or announceStates[which] == true or which == "hud_boost" or which == "hud_menu_open"
	local panel = not onHud
	-- round 4: at the boulder the HUD switches to smash mode
	local atBoulder = which == "smash" or which == "smash_warn"
	d.guis.smash.Enabled = atBoulder
	d.guis.codes.Enabled = which == "codes"
	d.hud.setMode(if atBoulder then "smash" elseif digging then "dive" else "hub", true)
	-- round 20: the dig bar states put DIG in its compact place (setStrike); every other state has the big DIG
	d.hud.setStrike(DIG_HEIGHTS[which] ~= nil, true)
	d.hud.setAction(if which == "smash" or which == "dive_auto" then "stop" elseif which == "smash_warn" then "keep" elseif which == "den" then "coax" elseif which == "ring" or which == "ring_now" or which == "first_coax" then "tap" else "dig")
	-- round 12: the HUD with a running luck boost (the luck chip shows the boosted luck, the pill the time left)
	if which == "hud_boost" then
		local h = table.clone(d.data.hud)
		h.luck = h.luck * 2
		h.luckBoost = "12:34"
		h.luckBoostTag = "x2" -- round 23: Lucky Hour
		d.hud.set(h)
	else
		d.hud.set(d.data.hud)
	end
	-- round 19: phones fold the menu row behind MENU; "hud_menu_open" shows it folded out
	d.hud.setMenuOpen(which == "hud_menu_open", true)
	-- the first minute: only DIG on the HUD (nothing at all while walking to the spot); the guide's
	-- one line and one target
	d.guis.guide.Enabled = firstStates[which] == true
	d.guis.loading.Enabled = loadingState
	d.guis.announce.Enabled = announceStates[which] == true
	d.guis.rebirthDone.Enabled = which == "rebirth_done"
	-- round 13: the reward moment, shown at its end state (Preview.motion steps through it)
	d.guis.reveal.Enabled = revealState
	if revealState then
		local Motion = d.mods.Motion
		Motion.freeze(true)
		d.reveal.show(Preview.revealSample(which))
		Preview.advance(Motion, Motion.now() + 1.6)
	end
	d.guis.quests.Enabled = which == "quests" or which == "quests_goals"
	if which == "quests" or which == "quests_goals" then
		local s = table.clone(d.data.quests)
		s.tab = if which == "quests_goals" then "Goals" else "Daily"
		d.quests.set(s)
	end
	local Theme = d.mods.Theme
	local item = if which == "announce_find" then { kind = "find", player = "BunnyBoss2015", animal = { id = "Phoenix", name = "Phoenix", rarity = "Mythic" }, oneIn = "1 in 24K" }
		elseif which == "announce_secret" then { kind = "find", player = "xX_DiggerKing_Xx", animal = { id = "CoreDragon", name = "Core Dragon", rarity = "Secret" }, oneIn = "1 in 250K" }
		elseif which == "announce_break" then { kind = "breakthrough", player = "Pip", biome = { name = Theme.Biomes[4].name, chip = Theme.Biomes[4].chip }, depth = "1,240 m" }
		elseif which == "announce_rush" then { kind = "rush", biome = { name = Theme.Biomes[2].name, chip = Theme.Biomes[2].chip }, lasts = "3 min" }
		else nil
	d.announce.show(item)
	d.hud.coverGauge(item ~= nil)
	d.hud.setOnly(if which == "first_spawn" or which == "first_coax" then { "Dig" } elseif which == "first_go" or which == "first_behind" then {} else nil)
	-- round 15: the DIG button pops up at the pit; the dig bar charges with only DIG on the HUD
	do
		local Motion = d.mods.Motion
		Motion.freeze(true)
		if d.digCharge.root.Visible then
			d.digCharge.hide()
		end
		d.guis.digCharge.Enabled = DIG_HEIGHTS[which] ~= nil
		d.hud.setDigNear(if which == "pit_away" then false elseif pitState then true else nil)
		Preview.advance(Motion, Motion.now() + 0.5)
		local h = DIG_HEIGHTS[which]
		if h then
			d.hud.setOnly({ "Dig" })
			-- round 22: the snack chip (GameConfig.Snacks: Berries x1.2, Fish x1.3); before the layout, which makes room for it
			-- round 22c: the snack bar (GameConfig.Snacks' luck; the Robux snack's price is an example: Roblox's own at runtime)
			local LUCKS = { Carrot = 1.1, Berries = 1.2, BugMix = 1.25, Fish = 1.3, Steak = 1.4, CrystalCandy = 1.5, GoldenTruffle = 1.6 }
			local function sn(id: string, count: number): any
				return { id = id, icon = "snack_" .. id, count = count, luck = LUCKS[id] }
			end
			local function rainbow(count: number, restricted: boolean?): any
				-- the rainbow snack: the Rainbow Cake, Max's pick (never "Rainbow": the mutation's and its sky event's id)
				return { id = "RainbowCake", icon = "snack_RainbowCake", count = count, luck = 100, price = 49, restricted = restricted, maxBar = true }
			end
			local three = { sn("Carrot", 5), sn("Berries", 3), sn("Fish", 4) }
			local BARS = {
				dig_snack = { snacks = { sn("Carrot", 5) }, rainbow = rainbow(0) }, -- "if u only have carrots theres only carrots in the bar"
				dig_snack_arming = { snacks = three, rainbow = rainbow(0) },
				dig_snack_armed = { snacks = three, armed = "Fish", rainbow = rainbow(0) },
				dig_snack_rainbow = { snacks = { sn("Carrot", 5), sn("Fish", 4) }, armed = "RainbowCake", rainbow = rainbow(2) },
				dig_snack_throw = { snacks = { sn("Carrot", 5), sn("Fish", 4) }, armed = "RainbowCake", rainbow = rainbow(2) },
				dig_snack_none = { snacks = {}, rainbow = rainbow(0) },
				dig_snack_restricted = { snacks = { sn("Carrot", 5), sn("Berries", 3) }, rainbow = rainbow(0, true) },
				dig_snack_many = { snacks = { sn("Carrot", 9), sn("Berries", 6), sn("BugMix", 2), sn("Fish", 4), sn("Steak", 3), sn("CrystalCandy", 1), sn("GoldenTruffle", 2) }, armed = "GoldenTruffle", rainbow = rainbow(1) },
			}
			d.digCharge.setSnacks(BARS[which] or { snacks = { sn("Berries", 3) }, rainbow = rainbow(0) })
			task.wait(0.05)
			Preview.relayout()
			d.digCharge.start(digBarOpts(d))
			Preview.advance(Motion, Motion.now() + DIG_BAR.startDelay + d.digCharge.timeFor(h))
			if which == "dig_snack_arming" then
				-- the server said yes to the Fish: it is thrown onto the shovel; frozen just past the top of its arc
				d.digCharge.setSnacks({ snacks = { sn("Carrot", 5), sn("Berries", 3), sn("Fish", 4) }, armed = "Fish", rainbow = rainbow(0) })
				Preview.advance(Motion, Motion.now() + 0.24)
			end
			local PRESSED = { dig_perfect = true, dig_great = true, dig_good = true, dig_bad = true, dig_snack_throw = true }
			if PRESSED[which] then
				d.digCharge.press()
				Preview.advance(Motion, Motion.now() + 0.34)
			end
		end
	end
	local guide = d.guide
	guide.say(nil)
	guide.point(nil)
	guide.beacon(nil)
	local touchScreen = d.kind == "phone" or d.kind == "tablet"
	if which == "first_spawn" then
		guide.say(if touchScreen then "Tap DIG to dig!" else "Press E to dig!") -- round 15: a tap starts the dig bar (was "Hold")
		guide.point(if touchScreen then d.hud.buttons.Dig else nil)
	elseif which == "first_coax" then
		guide.say(if touchScreen then "Tap when the ring hits the carrot!" else "Click when the ring hits the carrot!")
		guide.point(if touchScreen then d.hud.buttons.Dig else nil)
	elseif which == "first_go" or which == "first_behind" then
		-- a spot in view (the ground ahead of the hub camera), or one behind it
		local view = VIEWS.hub
		local target: Vector3
		if which == "first_go" then
			-- a ray a little under the view's middle lands on the near pit floor (the middle ray
			-- hit the far wall, so the arrow stood behind the guide's line)
			local hit = workspace:Raycast(view.Position, (view.LookVector - view.UpVector * 0.34).Unit * 600)
			-- lifted 4 studs for the capture: the preview draws the arrow without AlwaysOnTop
			-- (captures leave such billboards out), so the floor would cut its tip
			target = (if hit then hit.Position else view.Position + view.LookVector * 60) + Vector3.new(0, 4, 0)
		else
			target = view.Position - view.LookVector * 90 - Vector3.new(0, 20, 0)
		end
		guide.say(if which == "first_go" then "Go to the dig spot!" else "This way to dig!")
		guide.beacon(target, false)
	end
	if which == "loading" or which == "loading_done" then
		d.loading.set({ progress = 0.64, tip = "Tip: snacks make rare animals more likely. Pick one before you dig!", done = which == "loading_done" })
	end
	d.guis.dive.Enabled = digStates[which] == true
	d.guis.summary.Enabled = which == "summary" or which == "summary_empty"
	-- round 6: the workshop, the sell stand and the plot-full choice
	d.guis.upgrades.Enabled = which == "upgrades" or which == "upgrades_max"
	d.guis.sell.Enabled = which == "sell" or which == "sell_confirm"
	d.guis.plotFull.Enabled = which == "plotfull" or which == "plotfull_hurry"
	-- round 20, phase 2: MY ANIMALS
	local animalStates = { my_animals = "myAnimals", my_animals_full = "myAnimalsFull", my_animals_empty = "myAnimalsEmpty" }
	d.guis.myAnimals.Enabled = animalStates[which] ~= nil
	-- round 22: BACKPACK FULL
	local fullStates = { backpack_full = "backpackFull", backpack_full_long = "backpackFullLong", backpack_full_max = "backpackFullMax" }
	d.guis.backpackFull.Enabled = fullStates[which] ~= nil
	if fullStates[which] then
		d.backpackFull.set(d.data[fullStates[which]])
	end
	-- round 20, phase 4: the advent calendar
	local adventStates = { advent = "advent", advent_late = "adventLate", advent_claimed = "adventClaimed" }
	d.guis.advent.Enabled = adventStates[which] ~= nil
	if adventStates[which] then
		d.advent.set(d.data[adventStates[which]])
	end
	if animalStates[which] then
		d.myAnimals.set(d.data[animalStates[which]])
	end
	if which == "upgrades" or which == "upgrades_max" then
		d.upgrades.set(if which == "upgrades_max" then d.data.upgradesMax else d.data.upgrades)
	elseif which == "sell" or which == "sell_confirm" then
		d.sell.set(if which == "sell_confirm" then d.data.sellConfirm else d.data.sell)
	elseif which == "plotfull" or which == "plotfull_hurry" then
		local s = table.clone(d.data.plotFull)
		if which == "plotfull_hurry" then
			s.secondsLeft = 7
		end
		d.plotFull.set(s)
	end
	if not digStates[which] then
		-- the dig bar and the cage counter sit in the top bar row on phones (another gui), so
		-- leaving the dig is mode "off", not just a disabled gui
		local off = table.clone(d.data.dive)
		off.mode = "off"
		d.dive.set(off)
		-- round 20: toasts keep above the big DIG in the bottom centre
		task.defer(function()
			d.toasts.setLift(d.hud.bottomTaken())
		end)
	end
	if digStates[which] then
		local s = table.clone(d.data.dive)
		s.mode = if which == "digspot" or which == "digspot_rush" or which == "digspot_rush_other" then "spot" else "dive"
		-- round 9: a Gold Rush in Crystal Falls (biome 2), on the picked biome or another open one
		if which == "digspot_rush" then
			s.rush = { biome = 2, left = "2:41" }
		elseif which == "digspot_rush_other" then
			s.rush = { biome = 2, left = "2:41" }
			s.target = 1
		end
		if which == "den" then
			s.den = true
			s.hint = "Something is in there! Tap COAX to coax it out."
		elseif which == "ring" then
			-- a Tricky den (GameConfig.Coax: 1700 ms, window 300 ms) early in the ring, with the
			-- lantern nearly out (the bar turns red under 10 s)
			s.ring = { class = "Tricky", scale = 1.75, band = 2 * 300 / 1700, now = false }
			s.hint = "Tap when the ring hits the snack!"
			s.lanternLeft = 8
			s.caught = { { id = "CaveFrog", rarity = "Common" }, { id = "Axolotl", rarity = "Uncommon" }, { id = "QuartzLizard", rarity = "Common" }, { id = "CaveFrog", rarity = "Common" } }
		elseif which == "ring_now" then
			s.ring = { class = "Easy", scale = 1.12, band = 2 * 420 / 2200, now = true }
		elseif which == "dive_auto" then
			-- round 12: the Auto-Dig pass digs while the button says STOP (like auto-smash, Q19); you still coax
			s.hint = "Auto-Dig is digging for you. Coax the animals yourself!"
		elseif which == "first_coax" then
			-- the first dive (GameConfig.Onboarding): den 1 at 3 m, a Bunny, Easy, the starter Pouch and Candle
			s.ring = { class = "Easy", scale = 1.6, band = 2 * 420 / 2200, now = false }
			s.target, s.depth, s.capacity, s.caught = 1, 3, 3, {}
			s.lanternLeft, s.lanternMax = 46, 50
			s.snack = nil
			s.calm = true
		end
		d.dive.set(s)
		task.defer(function()
			d.toasts.setLift(math.max(d.dive.bottomTaken(), d.hud.bottomTaken()))
		end)
	elseif which == "summary" then
		d.summary.set(d.data.summary)
	elseif which == "summary_empty" then
		d.summary.set(d.data.summaryEmpty)
	end
	if atBoulder then
		local s = table.clone(d.data.smash)
		if which == "smash_warn" then
			s.mode = "warn"
			s.warnLeft = 23
			s.crack = 3
		end
		d.smash.set(s)
	end
	-- touch screens hide the HUD under a panel (vault rule for phones; on the iPad capture the
	-- HUD peeking out behind the index's tabs looked busy, so tablets too); desktop keeps it
	d.guis.hud.Enabled = not (panel and touch)
	d.guis.hudTop.Enabled = d.guis.hud.Enabled
	-- round 22c: boosts_rainbow, the SHOP opened from the snack bar's BUY, on the rainbow snack's card
	-- round 23: boosts_full (Lucky Hour's bank full) and boosts_soon (no Roblox price yet)
	local boostTab = which == "boosts" or which == "boosts_active" or which == "boosts_max" or which == "boosts_restricted" or which == "boosts_rainbow" or which == "boosts_full" or which == "boosts_soon"
	-- round 20: two shops: the SHOVEL SHOP (shovels, boulders) and the Robux SHOP (boosts, and "passes")
	local robuxTab = boostTab or which == "passes"
	d.guis.shop.Enabled = which == "shop" or which == "shop_late" or which == "boulders"
	d.guis.robuxShop.Enabled = robuxTab
	d.guis.journal.Enabled = which == "journal" or which == "journal_locked" or which == "journal_detail"
	d.guis.snacks.Enabled = which == "snacks"
	d.guis.daily.Enabled = which == "daily"
	d.guis.toasts.Enabled = which == "toasts"
	if which == "toasts" then
		d.toasts.clear()
		local Theme = d.mods.Theme
		d.toasts.show("NOT ENOUGH COINS!", "error", { icon = "icon_coin", hold = true })
		d.toasts.show("CRYSTAL FALLS IS OPEN!", "biome", { color = Theme.Biomes[2].chip, icon = "icon_upgrade", hold = true })
		d.toasts.show("+1 TURTLE SHELL", "success", { icon = "shovel_TurtleShell", hold = true }) -- round 16: the sample's next shovel
	end
	d.guis.settings.Enabled = which == "settings"
	d.guis.offline.Enabled = which == "offline"
	d.guis.rebirth.Enabled = which == "rebirth" or which == "rebirth_ready" or which == "rebirth_confirm"
	d.guis.odds.Enabled = which == "odds" or which == "odds2" or which == "odds_boost"
	d.guis.catch.Enabled = which == "catch" or which == "catch_rare"
	if which == "catch" then
		d.catch.show(d.data.catch)
	elseif which == "catch_rare" then
		d.catch.show(d.data.catchRare)
	elseif which == "rebirth" or which == "rebirth_ready" or which == "rebirth_confirm" then
		d.data.rebirth.coins = if which == "rebirth" then 62_400_000 else 104_200_000
		d.data.rebirth.armed = which == "rebirth_confirm" -- round 13: the first tap asks for a second
		d.rebirth.set(d.data.rebirth)
	elseif which == "odds" or which == "odds2" or which == "odds_boost" then
		d.data.odds.biome = if which == "odds2" then 2 else 1
		local rows = if which == "odds2" then d.data.odds.rows2 elseif which == "odds_boost" then d.data.odds.rowsBoost else d.data.odds.rows
		local s = table.clone(d.data.odds)
		s.rows = rows
		if which == "odds_boost" then
			s.luck = d.data.odds.luckBoost
			s.luckNote = d.data.odds.luckNoteBoost
		end
		d.odds.set(s)
	end
	if which == "shop" or which == "shop_late" or which == "boulders" or robuxTab then
		local shopState = table.clone(if which == "shop_late" then d.data.shopLate else d.data.shop)
		shopState.tab = if which == "passes" then "PASSES" elseif boostTab then "BOOSTS" elseif which == "boulders" then "BOULDERS" else "SHOVELS"
		shopState.boosts = if which == "boosts_active" then d.data.boostsActive
			elseif which == "boosts_full" then d.data.boostsFull
			elseif which == "boosts_soon" then d.data.boostsSoon
			elseif which == "boosts_max" then d.data.boostsMax
			elseif which == "boosts_restricted" then d.data.boostsRestricted
			else d.data.shop.boosts
		if which == "boosts_max" then
			shopState.luck = 32
		end
		shopState.focus = if which == "boosts_rainbow" then "RainbowCake" else nil
		if robuxTab then
			d.robuxShop.set(shopState)
		else
			d.shop.set(shopState)
		end
	elseif which == "journal" then
		d.data.journal.biome = 1
		d.data.journal.selected = "Fox"
		d.data.journal.detail = false
		d.journal.set(d.data.journal)
	elseif which == "journal_locked" then
		d.data.journal.biome = 3
		d.data.journal.selected = "DiamondRhino"
		d.data.journal.detail = false
		d.journal.set(d.data.journal)
	elseif which == "journal_detail" then -- round 13: an animal's card over the banners
		d.data.journal.biome = 1
		d.data.journal.selected = "Fox"
		d.data.journal.detail = true
		d.journal.set(d.data.journal)
	end
	local found = Lighting:FindFirstChild("DraftBlur")
	local blur: BlurEffect
	if found and found:IsA("BlurEffect") then
		blur = found
	else
		blur = Instance.new("BlurEffect")
		blur.Name = "DraftBlur"
		blur.Parent = Lighting
	end
	blur.Size = if panel then d.mods.Theme.Motion.blur else 0
	d.panelOpen = panel
	ghost(d.guis.ghost, d.kind, panel)
	return "showing " .. which
end


-- round 13: moves the frozen Motion clock to `to` a frame (1/60 s) at a time, as the game would
local function advance(Motion: any, to: number)
	local now = Motion.now()
	while now < to - 1e-6 do
		now = math.min(now + 1 / 60, to)
		Motion.seek(now)
	end
end
Preview.advance = advance

-- round 13: the reward moment's samples: a daily reward (3 Golden Truffles) and a bought pass
function Preview.revealSample(which: string): { [string]: any }
	if which == "reveal_chest" then
		-- round 13, part 2: the day 7 chest; gems burst with the dirt, then four coins fly to the HUD's
		-- coin card, each landing counting the coins up and bumping the card (the library's collect flight)
		local d = G.GuiDraft
		local Motion = d.mods.Motion
		local hud = d.hud
		local base = d.data.hud.coins
		return {
			headline = "YOU DUG UP!",
			name = "BIG CHEST",
			icon = "icon_chest",
			note = "Day 7: 25K coins and x2 luck for 15 min",
			gems = true,
			collect = {
				target = hud.targets.coins.icon,
				image = "icon_coin",
				count = 4,
				onLand = function(i: number, n: number)
					local h = table.clone(d.data.hud)
					h.coins = base + 25000 * i / n
					hud.set(h)
					Motion.bump(hud.targets.coins.icon, 1.25)
					Motion.bump(hud.targets.coins.value, 1.08)
				end,
			},
		}
	end
	if which == "reveal_lucky" then
		-- round 23: the free Lucky Hour every 200 throws (GameConfig.LuckyHour.freeEveryThrows); after TAP TO CONTINUE the
		-- clover flies to the HUD's luck chip, which turns gold with the time left
		local d = G.GuiDraft
		return {
			headline = "FREE LUCKY HOUR!",
			name = "x2 LUCK FOR 15:00",
			icon = "icon_clover",
			note = "Every 200 throws. It counts down while you play.",
			color = Color3.fromRGB(120, 230, 90),
			gems = true,
			collect = { target = d.hud.targets.luck.icon, image = "icon_clover", count = 1 },
		}
	end
	if which == "reveal_unlock" then
		return { headline = "UNLOCKED!", name = "AUTO-DIG", icon = "shovel_FieldSpade", note = "It digs down for you. You still coax the animals.", color = Color3.fromRGB(110, 200, 255) }
	end
	return { headline = "YOU DUG UP!", name = "GOLDEN TRUFFLE", icon = "snack_GoldenTruffle", count = "x3", note = "Your day 3 reward" }
end

-- round 13: animation, frame by frame. The Motion clock is frozen and moved by hand, so a capture
-- shows exactly the moment asked for:
--   P.at(t)                       the idle decor t seconds after build (sway, lantern, glints, peeks)
--   P.motion("open", t, "shop")   a panel's entrance t seconds in (t = 0 starts it; any screen key)
--   P.motion("close", t, "shop")  its exit
--   P.motion("reveal", t)         the reward moment
function Preview.at(t: number): string
	local Motion = G.GuiDraftMods.Motion
	Motion.freeze(true)
	local to = (G.GuiDraftBuildClock or 0) + t
	if to < Motion.now() then
		-- going back: first run on 1.2 s so one-off animations (bursts, flights) finish and clean up,
		-- then jump back (idle loops are pure functions of time; a burst left mid-air was captured once)
		advance(Motion, Motion.now() + 1.2)
		Motion.seek(to)
	else
		advance(Motion, to)
	end
	return `idle clock {t}`
end

function Preview.motion(kind: string, t: number, which: string?): string
	local d = G.GuiDraft
	local Motion = d.mods.Motion
	Motion.freeze(true)
	if t == 0 or G.GuiDraftMotion ~= kind .. (which or "") then
		G.GuiDraftMotion = kind .. (which or "")
		G.GuiDraftStrike = nil
		local base = Motion.now() + 5
		G.GuiDraftMotionBase = base
		Motion.seek(base)
		local screenObject = d[which or "shop"]
		if kind == "open" and screenObject then
			if screenObject.root then
				screenObject.root.Visible = false
			end
			screenObject.open()
		elseif kind == "close" and screenObject then
			screenObject.close()
		elseif kind == "reveal" then
			-- a disabled gui keeps its old size: show it, let it take this screen's size, lay out
			d.guis.reveal.Enabled = true
			task.wait(0.1)
			Preview.relayout()
			d.reveal.show(Preview.revealSample(which or "reveal"))
		elseif kind == "press" then
			-- round 14: a HUD press's effect (which = "Dig", "Journal", "Shop", ...)
			d.hud.pressFx(which or "Dig")
		elseif kind == "advent" then
			-- round 20, phase 4: today's door (14) swings open once the server has said yes
			d.advent.set(d.data.adventClaimed)
			d.advent.play(14)
		elseif kind == "menu" then
			-- round 19: the phones' MENU button folding the row out (which = "close": folding it away)
			d.hud.setMenuOpen(which == "close", true)
			d.hud.setMenuOpen(which ~= "close")
		elseif kind == "biome" then
			-- round 17: the first entry into a biome: the HUD slides away, the big banner drops in
			d.guis.biomeBanner.Enabled = true
			task.wait(0.05)
			Preview.relayout()
			d.hud.setHidden(true)
			d.dive.setHidden(true)
			d.biomeBanner.show(tonumber(which) or 1, true, { depth = BIOME_DEPTHS[tonumber(which) or 1] })
		elseif kind == "arrive" then
			-- round 15: walking up to the pit: the DIG button pops up
			d.hud.setDigNear(false)
			advance(Motion, Motion.now() + 0.3)
			G.GuiDraftMotionBase = Motion.now()
			d.hud.setDigNear(true)
		elseif kind == "wipe" then
			-- round 15: DIG pressed: the soil wipe while the camera moves behind the digger
			d.guis.digWipe.Enabled = true
			d.digCharge.wipe(function()
				d.hud.setOnly({ "Dig" })
				d.hud.setStrike(true, true) -- round 20: behind the wipe DIG takes its compact place
			end)
		elseif kind == "charge" or kind == "strike" then
			-- round 15: the bar rises and charges; "strike" presses it when the marker is at `which`
			-- (a height, 0 to 1; default 0.95, a PERFECT)
			d.guis.digCharge.Enabled = true
			d.hud.setDigNear(true)
			d.hud.setOnly({ "Dig" })
			d.hud.setStrike(true, true) -- round 20: the dig bar uses the compact DIG
			task.wait(0.05)
			Preview.relayout()
			d.digCharge.start(digBarOpts(d))
			G.GuiDraftStrike = if kind == "strike" then { at = Motion.now() + DIG_BAR.startDelay + d.digCharge.timeFor(tonumber(which) or 0.95), done = false } else nil
			G.GuiDraftMotionBase = Motion.now()
		elseif kind == "collect" then
			-- round 13, part 2: the reveal at its end, then TAP TO CONTINUE: the reward flies to the HUD
			d.hud.set(d.data.hud)
			d.guis.reveal.Enabled = true
			task.wait(0.1)
			Preview.relayout()
			d.reveal.show(Preview.revealSample(which or "reveal_chest"))
			advance(Motion, Motion.now() + 1.6)
			d.reveal.hide()
			G.GuiDraftMotionBase = Motion.now()
		end
	end
	local strike = G.GuiDraftStrike
	if strike and not strike.done and G.GuiDraftMotionBase + t >= strike.at then
		advance(Motion, strike.at)
		strike.done = true
		d.digCharge.press()
	end
	advance(Motion, G.GuiDraftMotionBase + t)
	return `{kind} {which or ""} at {t} s`
end

function Preview.view(which: string, cf: CFrame?): string
	local camera = workspace.CurrentCamera
	if not camera then
		return "no camera"
	end
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = cf or VIEWS[which] or camera.CFrame
	return "view " .. which
end

-- Round 8: your plot, in the world. Stands stud animals (the animals session's builder and data, read from
-- the repo) on Plot1 of this preview copy: six on the spots nearest the gate, the best one on the podium; puts
-- an AnimalTag over each, our owner sign and the podium plaque on the plot (the world's own Sign_Front is
-- switched off meanwhile; clean() puts it back), and points the camera in from the path.
local STUD = "art/animals_stud/roblox/StudAnimals/"
function Preview.plot(which: string): string
	local d = G.GuiDraft
	local mods = d.mods
	local folder = ReplicatedStorage:FindFirstChild("DraftStud")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "DraftStud"
		folder.Parent = ReplicatedStorage
	end
	local function module(path: string, name: string): any
		local m = folder:FindFirstChild(name)
		if not m then
			local new = Instance.new("ModuleScript")
			new.Name = name
			;(new :: any).Source = get(REPO .. STUD .. path)
			new.Parent = folder
			m = new
		end
		return require(m :: ModuleScript)
	end
	local build = module("ModelBuild.luau", "ModelBuild")
	local plot = workspace.World.Surface.Plots.Plot1
	local old = workspace:FindFirstChild("DraftPlot")
	if old then
		old:Destroy()
	end
	local root = Instance.new("Folder")
	root.Name = "DraftPlot"
	root.Parent = workspace
	local facing = plot.OwnerSign.CFrame.LookVector -- toward the pit
	local gate = plot.GateArch.Position
	local spots = {}
	for i = 1, 12 do
		local spot = plot:FindFirstChild("AnimalSpot" .. i)
		if spot then
			table.insert(spots, spot)
		end
	end
	table.sort(spots, function(a, b)
		return (a.Position - gate).Magnitude < (b.Position - gate).Magnitude
	end)
	local animals = {
		{ id = "Bunny", name = "Bunny", rarity = "Common", income = "+2/s" },
		{ id = "Meerkat", name = "Meerkat", rarity = "Common", income = "+3/s" },
		{ id = "Bunny", name = "Muddy Bunny", rarity = "Common", income = "+3/s" },
		{ id = "Mole", name = "Mole", rarity = "Uncommon", income = "+6/s" },
		{ id = "Fox", name = "Frozen Fox", rarity = "Uncommon", income = "+12/s" },
		{ id = "Axolotl", name = "Axolotl", rarity = "Uncommon", income = "+30/s" },
		{ id = "Hedgehog", name = "Hedgehog", rarity = "Rare", income = "+18/s", best = true, oneIn = "1 in 13" },
	}
	local spotIndex = 0
	for _, a in animals do
		local where: Vector3
		if a.best then
			where = plot.PodiumTop.Position + Vector3.new(0, plot.PodiumTop.Size.Y / 2, 0)
		else
			spotIndex += 1
			local spot = spots[spotIndex]
			where = spot.Position + Vector3.new(0, spot.Size.Y / 2, 0)
		end
		local model = build(module("Data/" .. a.id .. ".luau", a.id), CFrame.lookAt(where, where + facing), a.id)
		model.Parent = root
		local anchor: BasePart? = nil
		for _, part in model:GetDescendants() do
			if part:IsA("BasePart") and part.Anchored then
				anchor = part
				break
			end
		end
		if anchor then
			local cf, size = model:GetBoundingBox()
			mods.AnimalTag.new(anchor, cf.Position.Y + size.Y / 2 - anchor.Position.Y, { name = a.name, rarity = a.rarity, income = a.income, best = a.best, oneIn = a.oneIn })
		end
		task.wait()
	end
	local front = plot.OwnerSign:FindFirstChild("Sign_Front")
	if front and front:IsA("SurfaceGui") then
		front.Enabled = false
	end
	local flag = plot:FindFirstChild("Flag")
	local color = if flag and flag:IsA("BasePart") then flag.Color else Color3.fromRGB(255, 120, 96)
	if which == "plot_free" then
		mods.PlotSign.owner(plot.OwnerSign, { color = color })
	else
		mods.PlotSign.owner(plot.OwnerSign, { name = "BunnyBoss2015", color = color, income = "+118/s", used = 7, capacity = 9 })
	end
	mods.PlotSign.plaque(plot.PodiumPlaque)
	-- a player's view in over the gate: above the arch, looking down the plot (at the gate's height the arch
	-- filled the frame)
	-- "plot": from the path (the podium stands outside the gate; the other tags are past their 45 studs);
	-- "plot_inside": among the animals, just inside the gate; "plot_sign" / "plot_free": the owner sign
	local eye, look
	if which == "plot_inside" then
		eye = gate + facing * 7 + Vector3.new(0, 15, 0)
		look = plot.Grass.Position + facing * 6 + Vector3.new(0, 1, 0)
	elseif which == "plot_podium" then
		local top = plot.PodiumTop.Position
		eye = top + facing * 19 + Vector3.new(0, 5, 0)
		look = top + Vector3.new(0, 2.2, 0)
	elseif which == "plot_sign" or which == "plot_free" then
		local sign = plot.OwnerSign.Position
		eye = sign + facing * 9 + Vector3.new(0, 2.5, 0)
		look = sign
	else
		eye = gate + facing * 30 + Vector3.new(0, 20, 0)
		look = (plot.PodiumTop.Position + plot.Grass.Position) / 2 + Vector3.new(0, 1, 0)
	end
	Preview.view("plot", CFrame.lookAt(eye, look))
	return "plot " .. which
end

-- Round 10: a station's prompt in our style. Stages a ProximityPrompt (Style Custom) on an anchor at the gear
-- stall's path-side prompt zone (the world session's marker; no prompts exist there yet), draws it for one
-- input with Prompt.draw (not AlwaysOnTop: captures leave those out), and points the camera at it from the path.
function Preview.prompt(input: string, hold: boolean?): string
	local d = G.GuiDraft
	local old = workspace:FindFirstChild("DraftPrompt")
	if old then
		old:Destroy()
	end
	local station = workspace.World.Surface.Stations.Station3_Gear
	local zone = station:FindFirstChild("PromptZonePath", true) :: BasePart
	local folder = Instance.new("Folder")
	folder.Name = "DraftPrompt"
	folder.Parent = workspace
	local anchor = Instance.new("Part")
	anchor.Name = "PromptAnchor"
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.Transparency = 1
	anchor.Size = Vector3.new(1, 1, 1)
	anchor.Position = zone.Position + Vector3.new(0, 3, 0)
	anchor.Parent = folder
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "Gear"
	-- the hold sample is the same stall held (a style sample; the plot's claim pad is stepped on, round 8)
	prompt.ActionText = if hold then "Hold to open" else "Open shop"
	prompt.ObjectText = "Shovels and Gear"
	prompt.HoldDuration = if hold then 1 else 0
	prompt.KeyboardKeyCode = Enum.KeyCode.F
	prompt.GamepadKeyCode = Enum.KeyCode.ButtonY
	prompt.Style = Enum.ProximityPromptStyle.Custom
	prompt.Parent = anchor
	local drawn = d.mods.Prompt.draw(prompt, anchor, input, false)
	if hold then
		drawn.setHold(0.6)
	end
	-- from the path, at a player's camera
	local flat = (zone.Position - station:GetPivot().Position) * Vector3.new(1, 0, 1)
	local out = if flat.Magnitude > 0.1 then flat.Unit else Vector3.new(0, 0, 1)
	local eye = zone.Position + out * 24 + Vector3.new(0, 8, 0)
	Preview.view("prompt", CFrame.lookAt(eye, zone.Position + Vector3.new(0, 4.5, 0)))
	return "prompt " .. input
end

-- Removes every draft gui and the blur (the place keeps nothing of the preview).
function Preview.clean(): string
	-- round 13: every panel gui has a backdrop gui beside it (Kit.backdrop)
	for _, gui in StarterGui:GetChildren() do
		if gui:IsA("ScreenGui") and string.sub(gui.Name, 1, 5) == "Draft" and string.sub(gui.Name, -8) == "Backdrop" then
			gui:Destroy()
		end
	end
	for _, name in { "DraftHud", "DraftHudTop", "DraftJournal", "DraftShop", "DraftRobuxShop", "DraftCatch", "DraftSettings", "DraftOffline", "DraftRebirth", "DraftOdds", "DraftSnacks", "DraftDaily", "DraftToasts", "DraftSmash", "DraftCodes", "DraftDive", "DraftSummary", "DraftUpgrades", "DraftSell", "DraftPlotFull", "DraftMyAnimals", "DraftBackpackFull", "DraftDrop", "DraftDropLines", "DraftAdvent", "DraftGuide", "DraftLoading", "DraftAnnounce", "DraftRebirthDone", "DraftQuests", "DraftReveal", "DraftDigCharge", "DraftDigWipe", "DraftBiomeBanner", "DraftGhosts", "StrokeTest" } do
		local g = StarterGui:FindFirstChild(name)
		if g then
			g:Destroy()
		end
	end
	local blur = Lighting:FindFirstChild("DraftBlur")
	if blur then
		blur:Destroy()
	end
	local d = G.GuiDraft
	if d and d.guide then
		pcall(d.guide.destroy)
	end
	for _, part in workspace:GetChildren() do
		if part.Name == "GuideBeacon" or part.Name == "DraftPlot" or part.Name == "DraftPrompt" then
			part:Destroy()
		end
	end
	local stud = ReplicatedStorage:FindFirstChild("DraftStud")
	if stud then
		stud:Destroy()
	end
	-- round 8: the plot's own sign back, ours off
	local plots = workspace:FindFirstChild("World") and workspace.World:FindFirstChild("Surface") and workspace.World.Surface:FindFirstChild("Plots")
	if plots then
		for _, plot in plots:GetChildren() do
			local sign = plot:FindFirstChild("OwnerSign")
			if sign then
				local front = sign:FindFirstChild("Sign_Front")
				if front and front:IsA("SurfaceGui") then
					front.Enabled = true
				end
				local ours = sign:FindFirstChild("OwnerSign")
				if ours then
					ours:Destroy()
				end
			end
			local plaque = plot:FindFirstChild("PodiumPlaque")
			local ours = plaque and plaque:FindFirstChild("Plaque")
			if ours then
				ours:Destroy()
			end
		end
	end
	pcall(function()
		(game:GetService("StudioDeviceSimulatorService") :: any):StopSimulationAsync()
	end)
	return "clean"
end

return Preview
