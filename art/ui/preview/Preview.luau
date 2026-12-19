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
local MODULES = { "Theme", "AssetMap", "Assets", "Device", "Motion", "Kit", "SkyBanner", "Hud", "Journal", "Shop", "Settings", "Offline", "LeaveLine", "Rebirth", "OddsPanel", "CatchCard", "Snacks", "Daily", "Toasts", "SmashHud", "Codes", "DiveHud", "DiveSummary", "Upgrades", "Sell", "PlotFull", "Guide", "Loading", "AnimalTag", "PlotSign", "Announce", "Prompt", "RebirthDone", "Quests", "Reveal", "DigCharge", "BiomeBanner", "MyAnimals", "DropHud", "Advent", "BackpackFull", "DigReach", "BiomePicker", "AdminKit", "AdminAir", "AdminCast", "AdminSky", "AdminLuck", "AdminEvents", "AdminPlayers", "AdminNetwork", "AdminLog", "AdminSetup", "AdminPanel" }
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

-- round 31 phase B: the admin desk's pages (DIGCAST TX-1). Sky events, mutation colours, Lucky Boost, rarities, gear
-- ladders and biomes are the game's (GameConfig.SkyEvents, Mutations, LuckyHour, RarityOrder, Shovels 24, Backpacks 6,
-- Habitats 8, Burrow 2 + 8 rooms; Theme.Biomes); servers, players, messages, admins and the log are made up
local ADMIN_SKY = {
	{ "MudRain", "Mud Rain", "Muddy", rgb(110, 80, 50), "Any" },
	{ "Blizzard", "Blizzard", "Frozen", rgb(170, 220, 255), "Any" },
	{ "GoldenHour", "Golden Hour", "Golden", rgb(255, 200, 40), "Day" },
	{ "LavaMoon", "Lava Moon", "Lava", rgb(255, 90, 30), "Night" },
	{ "ToxicFog", "Toxic Fog", "Toxic", rgb(130, 230, 40), "Any" },
	{ "Aurora", "Aurora", "Neon", rgb(255, 40, 200), "Night" },
	{ "Thunderstorm", "Thunderstorm", "Electric", rgb(255, 230, 60), "Any" },
	{ "Starlight", "Starlight", "Diamond", rgb(190, 240, 255), "Night" },
	{ "Eclipse", "Eclipse", "Shadow", rgb(70, 50, 100), "Day" },
	{ "RainbowSky", "Rainbow Sky", "Rainbow", rgb(255, 90, 200), "Day" },
	{ "MeteorShower", "Meteor Shower", "Cosmic", rgb(150, 90, 255), "Night" },
}

local function adminPages(Theme: any): { [string]: any }
	local events = {}
	local byId = {}
	for _, e in ADMIN_SKY do
		local ev = { id = e[1], name = e[2], mutation = e[3], color = e[4], when = e[5], boost = 4 }
		table.insert(events, ev)
		byId[ev.id] = ev
	end
	local function natural(at: string, startsIn: number, id: string): { [string]: any }
		local e = byId[id]
		return { at = at, startsIn = startsIn, id = id, name = e.name, color = e.color, when = e.when, mutation = e.mutation }
	end
	local biomes = {}
	for i = 1, 5 do
		local b = Theme.Biomes[i]
		table.insert(biomes, { id = b.id, name = b.name, color = b.chip })
	end
	local servers = {}
	local named = { "7F3A", "9C1E", "4B2C" }
	for i = 1, 42 do
		local old = i == 9 or i == 17 or i == 30
		table.insert(servers, {
			id = named[i] or string.format("%04X", (i * 40503 + 12345) % 65536),
			players = if i == 1 then 23 else 24 + (i * 11) % 16,
			max = 40,
			here = i == 1,
			old = old,
			stale = i == 23,
			uptime = string.format("%dh%02d", (i * 5) % 9, (i * 17) % 60),
			version = if old then "v40" else "v41",
		})
	end
	local bunny = { userId = 90210417, name = "BunnyBoss2015", display = "Bunny Boss", server = "7F3A", here = true }
	return {
		air = {
			phase = "Night",
			phaseAt = 0.84,
			phases = { { id = "Dawn", seconds = 120 }, { id = "Day", seconds = 720 }, { id = "Dusk", seconds = 120 }, { id = "Night", seconds = 240 } },
			nextSky = "Lava Moon",
			nextIn = 312,
			quick = {
				{ id = "Luck2", line1 = "x2 LUCK", line2 = "15 MIN" },
				{ id = "LuckyHour", line1 = "LUCKY BOOST", line2 = "1 STACK" },
				{ id = "GoldRush", line1 = "GOLD RUSH", line2 = "RANDOM" },
				{ id = "Aurora", line1 = "AURORA", line2 = "3 MIN" },
				{ id = "ClearSky", line1 = "CLEAR SKY", line2 = "NATURAL" },
				{ id = "Restart", line1 = "SAVED MSG", line2 = "RESTART 5" },
			},
		},
		cast = {
			band = "BANNER",
			text = "Double luck weekend! The rare ones are out, dig deep.",
			style = "HYPE",
			seconds = 8,
			countdown = 120,
			sign = true,
			saved = { "Server restart in 5 minutes", "Lucky Boost is live!", "Gold Rush in Crystal Falls", "Welcome, diggers!" },
			poll = { q = "Which sky event next?", options = { "Aurora", "Lava Moon", "Rainbow Sky", "Meteor Shower" }, seconds = 60 },
		},
		sky = {
			band = "EVENTS",
			phase = "Night",
			phaseLeft = 192,
			now = { name = "Aurora", left = 131 },
			next = { name = "Lava Moon", startsIn = 312 },
			events = events,
			pick = "Aurora",
			minutes = 3,
			auto = true,
			live = { Aurora = 131 },
			cyclePick = "Day",
			hold = 10,
			schedule = {
				natural("21:12", 312, "LavaMoon"),
				natural("21:15", 492, "Starlight"),
				{ at = "21:16", startsIn = 552, id = "q7", name = "Gold Rush", color = rgb(240, 170, 40), queued = "Crystal Falls · 3 min · ALL" },
				natural("21:18", 672, "MudRain"),
			},
		},
		events = {
			band = "GOLD RUSH",
			biome = "CrystalFalls",
			minutes = 3,
			biomes = biomes,
			lucky = { mult = 2, minutes = 15, stacks = 2, joiners = true }, -- GameConfig.LuckyHour: x2, 900 s
			recent = { { id = "r105", label = "x3 LUCK 15 MIN" }, { id = "r104", label = "AURORA 3 MIN" }, { id = "r103", label = "GOLD RUSH 3 MIN" } },
			recentPick = 2,
			delay = 30,
			queue = {
				{ id = "q7", at = "21:16", startsIn = 552, label = "Gold Rush · Crystal Falls", scope = "ALL" },
				{ id = "q8", at = "22:00", startsIn = 3192, label = "x2 Luck · 30 min", scope = "ALL" },
				{ id = "q9", at = "22:30", startsIn = 4992, label = "Banner: Lucky Boost is live!", scope = "SRV 9C1E" },
			},
		},
		people = {
			band = "FIND",
			give = "STATS",
			query = "bunny",
			results = {
				bunny,
				{ userId = 51772301, name = "bunnyhopper_x", display = "hop", server = "9C1E", here = false },
				{ userId = 33018842, name = "BunBunDigs", display = "BunBun", server = "4B2C", here = false },
			},
			target = {
				userId = bunny.userId,
				name = bunny.name,
				display = bunny.display,
				server = bunny.server,
				here = true,
				coins = 1204550,
				digPower = 312,
				rebirths = 4,
				gear = { { kind = "Shovel", tier = 9, max = 24 }, { kind = "Backpack", tier = 3, max = 6 }, { kind = "Habitat", tier = 2, max = 8 }, { kind = "Room", label = "Plot Space", tier = 4, max = 9 }, { kind = "Boulder", tier = 5, max = 12 } },
			},
			species = "Hedgehog",
			rarity = "Mythic",
			mutation = "Neon",
			rarities = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret", "Divine", "Celestial" },
			mutations = { "Muddy", "Frozen", "Golden", "Lava", "Toxic", "Neon", "Electric", "Diamond", "Shadow", "Rainbow", "Cosmic" },
			banDays = 7,
			text = "Spamming the chat after two warnings",
		},
		network = { band = "BOARD", servers = servers, oldest = 14, ping = { answered = 42, total = 42, seconds = 1.3 }, warn = 60 },
		logAll = {
			filter = "ALL",
			rows = {
				{ id = "r105", t = "21:05", admin = "Max", role = "OWNER", scope = "ALL", kind = "LUCK", what = "Luck x3 for 15 min", result = "41/42", args = "Luck.Set mult=3 minutes=15", detail = "missing 4B2C (no ack in 5 s) · median 210 ms", live = true, mine = true, effect = "luck1" },
				{ id = "r104", t = "21:04", admin = "Max", role = "OWNER", scope = "ALL", kind = "SKY", what = "Forced Aurora for 3 min", result = "41/42", args = "Sky.Force eventId=Aurora minutes=3", detail = "missing 4B2C · median 190 ms", live = true, mine = true, effect = "sky1" },
				{ id = "r103", t = "20:58", admin = "Pip", role = "MOD", scope = "THIS", kind = "EVENTS", what = "Gold Rush in Crystal Falls, 3 min", result = "OK" },
				{ id = "r102", t = "20:52", admin = "Pip", role = "MOD", scope = "UNIVERSE", kind = "MOD", what = "Muted hop for 15 min", result = "OK" },
				{ id = "r101", t = "20:40", admin = "Max", role = "OWNER", scope = "ALL", kind = "LUCK", what = "Luck x50 for 2 h", result = "REFUSED", args = "Luck.Set mult=50 minutes=120", detail = "refused: over the server luck limit (x20)", mine = true },
				{ id = "r100", t = "20:31", admin = "Max", role = "OWNER", scope = "ALL", kind = "CAST", what = "Banner: Lucky Boost is live!", result = "FAILED", mine = true },
				{ id = "r099", t = "20:12", admin = "Max", role = "OWNER", scope = "SRV 9C1E", kind = "NET", what = "Ping", result = "OK", mine = true },
			},
		},
		setup = { sounds = "ON", motion = "FULL", confirm = "HOLD 0.8 s", thisConfirm = "OFF", scopeOnOpen = "THIS", dryRun = "OFF", openKey = "F2", size = "100%", link = { ms = 118 }, roster = { { name = "Max", role = "OWNER" }, { name = "Pip", role = "MOD" } } },
	}
end

-- Round 32: the biome picker's sample (BiomePicker), on Max's real odds (2026-12-07): each biome's rarest animal and its
-- base 1 in N from the final table (src/Shared/RosterOdds); depth luck starts again at x1 at every biome's top, so the
-- landing luck is the game-code chat's Play reading (no shovel, no snack): x1.50 at level I, x4.48 at level III (level
-- II between them); rarestHere is base odds / luck; odds in RollMath.oneIn's form (commas under 10,000, then K and M).
-- Gates from powerRequired (biome 5, Sudsy Springs: 60K, its real row). biomes_all (all ten open, a x48 shovel and
-- snack luck) is a stress test only: biomes 6-10 are not in the world.
local function biomePickSamples(Theme: any): { [string]: any }
	local RARE = {
		{ "Kitsune", "Kitsune", "Epic", 2000 },
		{ "DiamondRhino", "Diamond Rhino", "Legendary", 10000 },
		{ "Unicorn", "Unicorn", "Legendary", 20000 },
		{ "AlbinoCrocodile", "Albino Crocodile", "Mythic", 35000 },
		{ "Kraken", "Kraken", "Mythic", 60000 },
		{ "CoreDragon", "Core Dragon", "Secret", 120000 },
		{ "Thunderbird", "Thunderbird", "Secret", 200000 },
		{ "StarWhale", "Star Whale", "Divine", 600000 },
		{ "DawnDragon", "Dawn Dragon", "Divine", 1500000 },
		{ "AbyssElder", "Abyss Elder", "Celestial", 4000000 },
	}
	local LEVEL_LUCK = { 1.50, 2.59, 4.48 }
	local GATE = { 0, 350, 3000, 15000, 60000, 230000, 880000, 3400000, 13000000, 50000000 }
	local function short(n: number): string
		local units = { "", "K", "M", "B", "T" }
		local i = 1
		while n >= 1000 and i < #units do
			n /= 1000
			i += 1
		end
		local t = if n >= 100 or n == math.floor(n) then string.format("%d", math.floor(n)) else string.format("%.1f", math.floor(n * 10) / 10)
		return (t:gsub("%.0$", "")) .. units[i]
	end
	-- RollMath.format: one decimal under 10, commas under 10,000, then K and M (3 figures)
	local function odds(n: number): string
		if n < 10 then
			local t = string.format("%.1f", n)
			return "1 in " .. (if t:sub(-2) == ".0" then t:sub(1, -3) else t)
		elseif n < 10000 then
			return "1 in " .. withCommas(math.floor(n + 0.5))
		end
		local units = { "", "K", "M", "B" }
		local k = 1
		while n >= 999.5 and k < #units do
			n /= 1000
			k += 1
		end
		local t = if n < 10 then string.format("%.2f", n) elseif n < 100 then string.format("%.1f", n) else string.format("%.0f", n)
		if t:find("%.") then
			t = (t:gsub("0+$", ""):gsub("%.$", ""))
		end
		return "1 in " .. t .. units[k]
	end
	-- open: how many biomes are open; built: how many the world has (the rest say COMING SOON); levels: the level a
	-- throw lands in, by biome (the deepest open one); found: which rarest animals the player has
	local function make(open: number, built: number, levels: { number }, found: { [number]: boolean }, rush: { [number]: string }?, boost: number?): { any }
		local out = {}
		for i, b in Theme.Biomes do
			local r = RARE[i]
			local entry: { [string]: any } = { id = b.id, name = b.name, chip = b.chip }
			if i <= open then
				local level = levels[i] or 3
				local luck = LEVEL_LUCK[level] * (boost or 1)
				entry.state = "open"
				entry.landLuck = math.floor(luck * 100 + 0.5) / 100
				entry.level = level
				entry.rare = { id = r[1], name = r[2], rarity = r[3], found = found[i] == true, base = odds(r[4]) }
				entry.rarestHere = odds(r[4] / luck)
			elseif i <= built then
				entry.state = "locked"
				entry.gate = "Needs " .. short(GATE[i]) .. " Dig Power"
				entry.rare = { id = r[1], name = r[2], rarity = r[3], found = false, base = odds(r[4]) }
			else
				entry.state = "soon"
			end
			entry.rush = rush and rush[i]
			table.insert(out, entry)
		end
		return out
	end
	local normal = make(4, 5, { 3, 3, 3, 1 }, { [1] = true, [2] = true })
	local first = make(1, 5, { 1 }, {})
	local rush = make(4, 5, { 3, 3, 3, 1 }, { [1] = true, [2] = true }, { [3] = "4:12" })
	local all = make(10, 10, { 3, 3, 3, 3, 3, 3, 3, 3, 3, 2 }, { [1] = true, [2] = true, [3] = true, [4] = true, [5] = true, [6] = true, [7] = true }, nil, 48)
	return {
		panels = {
			biomes = { biomes = normal, picked = 4, deepest = 4, auto = true },
			biomes_pick = { biomes = normal, picked = 2, deepest = 4, auto = false },
			biomes_rush = { biomes = rush, picked = 3, deepest = 4, auto = false },
			biomes_end = { biomes = normal, picked = 4, deepest = 4, auto = true, scrollTo = 0 },
			biomes_first = { biomes = first, picked = 1, deepest = 1, auto = true },
			biomes_all = { biomes = all, picked = 10, deepest = 10, auto = true },
		},
		-- the HUD sample's depth gauge is in Crystal Falls (biome 2), so the chip's deepest is Crystal Falls too
		chips = {
			hud_digto = { biome = normal[2], deepest = true },
			hud_digto_pick = { biome = normal[1], deepest = false },
			hud_digto_rush = { biome = make(2, 5, { 3, 1 }, {}, { [2] = "4:12" })[2], deepest = true },
			hud_digto_long = { biome = all[7], deepest = false },
		},
	}
end

function Preview.sample(): { [string]: any }
	-- odds from GameConfig.Mutations (weights out of 100). Round 22c: eleven since D2 (Lava, Toxic, Electric, Shadow,
	-- Cosmic added; Neon hot pink; Rainbow drawn in Theme.Rainbow, its colour only a fallback)
	local mutations = {
		-- 2026-12-18: thirteen (Silver and Ruby since 2026-12-07) and what each pays (the MUTATIONS tab's "x3 coins")
		{ id = "Muddy", color = rgb(110, 80, 50), oneIn = "1 in 20", income = "x1.5 coins" },
		{ id = "Frozen", color = rgb(170, 220, 255), oneIn = "1 in 33", income = "x2 coins" },
		{ id = "Golden", color = rgb(255, 200, 40), oneIn = "1 in 50", income = "x3 coins" },
		{ id = "Silver", color = rgb(200, 206, 220), oneIn = "1 in 67", income = "x3.2 coins" },
		{ id = "Lava", color = rgb(255, 90, 30), oneIn = "1 in 100", income = "x3.5 coins" },
		{ id = "Toxic", color = rgb(130, 230, 40), oneIn = "1 in 100", income = "x3.5 coins" },
		{ id = "Neon", color = rgb(255, 40, 200), oneIn = "1 in 83", income = "x4 coins" },
		{ id = "Electric", color = rgb(255, 230, 60), oneIn = "1 in 200", income = "x5 coins" },
		{ id = "Diamond", color = rgb(190, 240, 255), oneIn = "1 in 167", income = "x6 coins" },
		{ id = "Ruby", color = rgb(224, 20, 60), oneIn = "1 in 250", income = "x6.5 coins" },
		{ id = "Shadow", color = rgb(70, 50, 100), oneIn = "1 in 333", income = "x7 coins" },
		{ id = "Rainbow", color = rgb(255, 90, 200), oneIn = "1 in 500", income = "x10 coins" },
		{ id = "Cosmic", color = rgb(150, 90, 255), oneIn = "1 in 1,000", income = "x15 coins" },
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
	-- round 25 (D3): base odds on the Index cards (the stand-ins in GameConfig.Roll.oneIn), written like RollMath.format
	local BASE: { [string]: number } = { Bunny = 2, Meerkat = 2, Mole = 4, Fox = 5, Hedgehog = 30, GoldenHamster = 800, CaveFrog = 2, Axolotl = 5, QuartzLizard = 14, GemTortoise = 250, CrystalDeer = 3000, DiamondRhino = 50000 }
	local function oneInN(n: number): string
		if n ~= n or n == math.huge then
			return "never"
		end
		return "1 in " .. (if n >= 10000 then mods.Kit.short(n) elseif n < 10 then (string.format("%.1f", n):gsub("%.0$", "")) else withCommas(n))
	end
	for _, b in biomes do
		for _, an in b.animals do
			if BASE[an.id] then
				an.base = oneInN(BASE[an.id])
			end
		end
	end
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
		-- round 23: Lucky Boost (Max: "Yes, both"; the game-code chat's data: LuckyHour.Preview gives the before and after,
		-- "Golden Hamster 1 in 100 -> 1 in 50" in its example; the price is Roblox's, 0 until the product exists)
		{ id = "LuckyHour", kind = "boost", title = "LUCKY BOOST", text = "x2 luck on every throw for 15 minutes of play.", robux = 49, icon = "icon_clover", swatch = "Green", tag = "15 MIN", odds = true, effect = `Your luck {x(LUCK)}, with it {x(boostedLuck)}`, example = "Golden Hamster 1 in 100, with it 1 in 50" },
		-- round 22c: the Robux snack Max asked for (it replaces the Robux Golden Truffles: coins snacks are never sold for
		-- Robux, decision Q6). Its luck lines are real: the cap is lifted for its throw
		{ id = "RainbowCake", kind = "boost", title = "RAINBOW CAKE", text = "One throw: x100 luck, past the cap, and a PERFECT dig.", robux = 49, icon = "snack_RainbowCake", swatch = "Purple", tag = "1 THROW", odds = true, effect = `Your luck {x(LUCK)}, on its throw {x(LUCK * RAINBOW_LUCK)}`, example = "Diamond Rhino 1 in 16, on its throw 1 in 2.5" },
		-- round 24: the training ladder (Max: "buy 2x training then 4x, 8x, 16x and etc ... max 64x ... make the 2x like 9
		-- robux then u choose the prices"): one card that sells the next step; TRAINING_LADDER below holds the draft prices
		{ id = "Training", kind = "boost", title = "TRAINING BOOST", text = "All Dig Power from training, x2. Yours for good.", robux = 9, icon = "icon_hammer", swatch = "Orange", tag = "FOREVER", ladder = { steps = { 2, 4, 8, 16, 32, 64 }, owned = 1 }, effect = "+2 a smash now, +4 with it" },
		-- ^ the real strings come from the game-code chat's function (the same as the roll). Its rule shares luck across the
		-- rare tiers and keeps the plain tier at 15% or more: for a typical player the rarest tier goes 6.4% to 40.6%,
		-- about 3 to 6 times, not 100 (the master chat, 2026-12-02); the sample shows numbers of that size
		-- round 24: coin packs (Max's reference shots). Sample amounts: 1 hour, 5 hours, 15 hours and 2 days of this
		-- player's +24/s; the amounts and prices are the server's, the ribbons are worked out from them
		{ id = "Coins1", kind = "pack", title = "COINS", text = "", amount = 86400, robux = 19, icon = "icon_coin", swatch = "Yellow" },
		{ id = "Coins2", kind = "pack", title = "COINS", text = "", amount = 432000, robux = 79, icon = "icon_coin", swatch = "Yellow" },
		{ id = "Coins3", kind = "pack", title = "COINS", text = "", amount = 1296000, robux = 199, icon = "icon_coin", swatch = "Yellow" },
		{ id = "Coins4", kind = "pack", title = "COINS", text = "", amount = 4147200, robux = 499, icon = "icon_coin", swatch = "Yellow" },
		-- launch (2026-12-10): the three game passes Max picked (the vault note "Launch Passes and Codes"); prices are
		-- Roblox's at runtime (GetProductInfoAsync), these are the ones Max set
		{ id = "Coins2x", title = "x2 COINS", text = "Every animal on your plot earns double.", robux = 399, icon = "icon_x2coins", swatch = "Orange" },
		{ id = "FastDig", title = "FAST DIG", text = "Your shovel falls and your animal rides home 1.5x faster.", robux = 199, icon = "icon_fastdig", swatch = "Blue" },
		{ id = "Vip", title = "VIP", text = "A VIP chat tag, a gold name and a VIP plaque on your plot.", robux = 249, icon = "icon_vip", swatch = "Purple", state = "owned" },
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
	-- round 23: the bank of Lucky Boost time is full (grey FULL), and no Roblox price yet (NOT ON SALE)
	local boostsFull = variant(function(b)
		if b.id == "LuckyHour" then
			b.state, b.left = "full", "58:10"
			b.effect = "You have all the Lucky Boost time you can bank."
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
	-- round 23: Lucky Boost's card is hidden on a restricted account (the game-code chat); its free line stays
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
	-- round 25 (D3): the Odds panel on the rarest-first rules (Pure/RollMath.finals, repeated here): base odds, and
	-- "for you now" at the player's luck x the biome's depth luck, with the soft pity on the rarest animal
	local function pct(p: number): string
		if not (p > 0) then
			return "0%"
		end
		local v = p * 100
		local decimals = if v >= 1 then 2 else -math.floor(math.log10(v)) + 1
		local text = string.format("%." .. decimals .. "f", v)
		text = (text:gsub("0+$", ""):gsub("%.$", ""))
		return text .. "%"
	end
	local function d3Rows(listed: { any }, luck: number, pityMult: number): { any }
		local walk = table.clone(listed)
		local fallback = table.remove(walk, 1) -- the first listed: the commonest animal of the biome
		table.sort(walk, function(m: any, n: any)
			return m[5] > n[5]
		end)
		local survive = 1
		local rows = {}
		for i, r in walk do
			local c = math.min(1, luck * (if i == 1 then pityMult else 1) / r[5])
			local p = survive * c
			survive *= 1 - c
			table.insert(rows, { id = r[1], name = r[2], rarity = r[3], found = r[4], base = oneInN(r[5]), oneIn = oneInN(1 / p), percent = pct(p) })
		end
		table.insert(rows, { id = fallback[1], name = fallback[2], rarity = fallback[3], found = fallback[4], base = oneInN(fallback[5]), oneIn = oneInN(1 / survive), percent = pct(survive) })
		return rows
	end
	local sizeOdds3 = {}
	for _, z in { { "Tiny", 15 }, { "Normal", 69.445 }, { "Big", 12 }, { "Huge", 3 }, { "Massive", 0.5 }, { "Colossal", 0.05 }, { "Titan", 0.005 } } do -- GameConfig.Sizes
		table.insert(sizeOdds3, { id = z[1], color = Theme.SizeColor[z[1]], percent = pct(z[2] / 100), oneIn = oneInN(100 / z[2]) })
	end
	local D3_FOOTER = "Every catch rolls its animal, then a mutation and a size. Luck does not change mutations and sizes. The odds of a catch are the three multiplied."
	local D3_PER_LEVEL = 1.75 -- GameConfig.Roll.perLevel
	local oddsD3 = {
		biome = 1,
		luck = mods.Kit.luckText(2.4),
		luckNote = "Your luck x2.4 comes from your shovel. Every level deeper multiplies it. Animals are tried from the rarest down, each with chance luck / its base odds. Nothing is ever certain.",
		rows = d3Rows({ { "Bunny", "Bunny", "Common", true, 2 }, { "Mole", "Mole", "Uncommon", true, 4 }, { "Fox", "Fox", "Uncommon", true, 5 }, { "Hedgehog", "Hedgehog", "Rare", true, 30 }, { "GoldenHamster", "Golden Hamster", "Epic", false, 800 } }, 2.4, 1),
		depth = { top = 1, bottom = D3_PER_LEVEL ^ 3, perLevel = D3_PER_LEVEL },
		pity = { name = "Golden Hamster", mult = 1, progress = 1.24, startAt = 2, max = 2 },
		sizes = sizeOdds3,
		footer = D3_FOOTER,
	}
	-- a deep biome (Ember Core, levels 16 to 18) with a Divine and a Celestial animal, luck in the thousands and the
	-- pity running. Sample odds: the real tables come with the roster (S4)
	local deepTop = D3_PER_LEVEL ^ 15
	local oddsD3Deep = {
		biome = 6,
		luck = mods.Kit.luckText(4.2),
		luckNote = `Your luck x4.2 comes from your shovel. Down here the depth multiplies it by {mods.Kit.luckText(deepTop)} or more. Animals are tried from the rarest down, each with chance luck / its base odds. Nothing is ever certain.`,
		rows = d3Rows({ { "LavaSalamander", "Lava Salamander", "Common", true, 2 }, { "EmberFox", "Ember Fox", "Rare", true, 50000 }, { "MagmaBear", "Magma Bear", "Legendary", true, 2000000 }, { "Phoenix", "Phoenix", "Divine", false, 150000000 }, { "CoreDragon", "Core Dragon", "Celestial", false, 500000000 } }, 4.2 * deepTop, 1.3),
		depth = { top = deepTop, bottom = D3_PER_LEVEL ^ 18, perLevel = D3_PER_LEVEL },
		pity = { name = "Core Dragon", mult = 1.3, progress = 2.6, startAt = 2, max = 2 },
		sizes = sizeOdds3,
		footer = D3_FOOTER,
	}
	-- round 27: sky events on the Odds panel. The mutation rows while an event runs, worked out as Pure/SkyEvents.boosted
	-- does: the event's mutation weight (GameConfig.Mutations) x GameConfig.SkyEvents.boost, every row scaled back to 100
	-- (the plain outcome shrinks), in the sample's formats; the boosted row carries boost
	local SKY_BOOST = 4 -- GameConfig.SkyEvents.boost
	local MUTATION_WEIGHTS: { { id: string, weight: number, color: Color3? } } = {
		{ id = "None", weight = 85.1 },
		{ id = "Muddy", weight = 5, color = rgb(110, 80, 50) },
		{ id = "Frozen", weight = 3, color = rgb(170, 220, 255) },
		{ id = "Golden", weight = 2, color = rgb(255, 200, 40) },
		{ id = "Lava", weight = 1, color = rgb(255, 90, 30) },
		{ id = "Toxic", weight = 1, color = rgb(130, 230, 40) },
		{ id = "Neon", weight = 1.2, color = rgb(255, 40, 200) },
		{ id = "Electric", weight = 0.5, color = rgb(255, 230, 60) },
		{ id = "Diamond", weight = 0.6, color = rgb(190, 240, 255) },
		{ id = "Shadow", weight = 0.3, color = rgb(70, 50, 100) },
		{ id = "Rainbow", weight = 0.2, color = rgb(255, 90, 200) },
		{ id = "Cosmic", weight = 0.1, color = rgb(150, 90, 255) },
	}
	local function skyMutations(mutation: string, boost: number): { any }
		local total = 0
		for _, m in MUTATION_WEIGHTS do
			total += if m.id == mutation then m.weight * boost else m.weight
		end
		local rows = {}
		for _, m in MUTATION_WEIGHTS do
			if m.id ~= "None" then
				local percent = (if m.id == mutation then m.weight * boost else m.weight) * 100 / total
				table.insert(rows, { id = m.id, color = m.color, percent = percentText(percent), oneIn = oneIn(percent / 100), boost = if m.id == mutation then boost else nil })
			end
		end
		return rows
	end
	-- the odds_d3 sample with a sky event running; time = m:ss left until the event's endsAt
	local function oddsSky(id: string, name: string, mutation: string, color: Color3, time: string): { [string]: any }
		local s: { [string]: any } = table.clone(oddsD3) :: any
		s.event = { id = id, name = name, mutation = mutation, color = color, boost = SKY_BOOST, time = time }
		s.mutations = skyMutations(mutation, SKY_BOOST)
		return s
	end
	local oddsSkyStates = {
		odds_sky = oddsSky("GoldenHour", "Golden Hour", "Golden", rgb(255, 200, 40), "2:31"),
		odds_sky_dark = oddsSky("Eclipse", "Eclipse", "Shadow", rgb(70, 50, 100), "1:40"),
		odds_sky_rainbow = oddsSky("RainbowSky", "Rainbow Sky", "Rainbow", rgb(255, 90, 200), "2:59"),
	}
	-- Christmas 2026 (2026-12-18): the Snowfall sky event (Peppermint, eventOnly) and the season's four animals, tried
	-- before the biome's own (RollMath.eventFinals). Sample odds at luck x2.4 from GameConfig.EventAnimals; the biome's
	-- rows keep their sample odds (layout only)
	do
		local s = oddsSky("Snowfall", "Snowfall", "Peppermint", rgb(214, 18, 40), "4:12")
		local weights = table.clone(MUTATION_WEIGHTS)
		table.insert(weights, { id = "Peppermint", weight = 1.5, color = rgb(214, 18, 40) })
		local total = 0
		for _, m in weights do
			total += if m.id == "Peppermint" then m.weight * SKY_BOOST else m.weight
		end
		local muts = {}
		for _, m in weights do
			if m.id ~= "None" then
				local w = if m.id == "Peppermint" then m.weight * SKY_BOOST else m.weight
				table.insert(muts, { id = m.id, color = m.color, percent = percentText(w * 100 / total), oneIn = oneIn(w / total), boost = if m.id == "Peppermint" then SKY_BOOST else nil })
			end
		end
		s.mutations = muts
		local rows = {}
		local survive = 1
		for _, r in { { "CandyCaneSerpent", "Candy Cane Serpent", "Legendary", false, 10000 }, { "GingerbreadBear", "Gingerbread Bear", "Epic", false, 1000 }, { "JingleReindeer", "Jingle Reindeer", "Rare", true, 150 }, { "FrostFox", "Frost Fox", "Uncommon", true, 20 } } do
			local c = math.min(1, 2.4 / r[5])
			local p = survive * c
			survive *= 1 - c
			table.insert(rows, { id = r[1], name = r[2], rarity = r[3], found = r[4], base = oneInN(r[5]), oneIn = oneInN(1 / p), percent = pct(p), event = true })
		end
		for _, r in oddsD3.rows do
			table.insert(rows, r)
		end
		s.rows = rows
		s.season = "Christmas2026"
		oddsSkyStates.odds_xmas = s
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
	-- round 26: the longest names the D3 sizes make (the size is in the name; some screens put the mutation in front)
	local RAINBOW = { name = "Rainbow", color = rgb(255, 90, 200) }
	local longPlot = table.clone(fullPlot)
	longPlot[1] = animal("u1", "AlbinoCrocodile", "Titan Albino Crocodile", "Legendary", 12_400, RAINBOW)
	longPlot[2] = animal("u2", "Phoenix", "Colossal Phoenix", "Divine", 2_100_000)
	local longIncoming = animal(nil, "AlbinoCrocodile", "Colossal Albino Crocodile", "Legendary", 9_000, RAINBOW)
	longIncoming.new = true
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
	-- round 29: a new player's animals for the guide's later steps: 6 on the plot (GameConfig.Burrow: 2 rooms x 3) and
	-- the Pouch's 10 in the backpack, all from the first biome, one Rare among them (never pre-picked for selling).
	-- BACKPACK FULL sells the weakest (g7, a Bunny); MY ANIMALS and the sell stand come after it, with 9 left
	local starterPlot = {
		animal("s1", "Mole", "Mole", "Uncommon", 6),
		animal("s2", "Bunny", "Bunny", "Common", 3),
		animal("s3", "Meerkat", "Meerkat", "Common", 3),
		animal("s4", "Bunny", "Bunny", "Common", 2, { name = "Muddy", color = rgb(150, 105, 60) }),
		animal("s5", "Mole", "Mole", "Uncommon", 5),
		animal("s6", "Meerkat", "Meerkat", "Common", 2),
	}
	local starterBag = {
		animal("g1", "Bunny", "Bunny", "Common", 2),
		animal("g2", "Meerkat", "Meerkat", "Common", 3),
		animal("g3", "Hedgehog", "Hedgehog", "Rare", 18),
		animal("g4", "Bunny", "Bunny", "Common", 2),
		animal("g5", "Mole", "Mole", "Uncommon", 6),
		animal("g6", "Meerkat", "Meerkat", "Common", 3),
		animal("g7", "Bunny", "Bunny", "Common", 1),
		animal("g8", "Bunny", "Bunny", "Common", 2),
		animal("g9", "Meerkat", "Meerkat", "Common", 3),
		animal("g10", "Mole", "Mole", "Uncommon", 5),
	}
	local afterSale = {}
	for _, a in starterBag do
		if a.uid ~= "g7" then
			table.insert(afterSale, a)
		end
	end
	local starterAll = table.clone(starterPlot)
	for _, a in afterSale do
		table.insert(starterAll, a)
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
		local b, h = B[backpack], H[habitat]
		local nb, nh = B[backpack + 1], H[habitat + 1]
		local function times(x: number): string
			local t = string.format("%.2f", x):gsub("0+$", ""):gsub("%.$", "")
			return "x" .. t
		end
		local fence = math.clamp(rooms - 1, 1, 6) -- 2 rooms is the first step: fence level 1
		local fencePrices = { 3000, 20000, 120000, 700000, 4000000 } -- GameConfig.Burrow.roomPrices (levels 2 to 6)
		return {
			{ id = "Backpack", title = "BACKPACK", icon = "icon_backpack", color = rgb(110, 190, 245), tier = backpack, tiers = #B, now = `{b[1]}, room for {b[3]}`, next = nb and nb[1], gain = nb and `+{nb[3] - b[3]} ROOM`, price = nb and nb[2], expected = nb and backpack + 1 },
			{ id = "Habitat", title = "HABITAT", icon = "icon_habitat", color = rgb(140, 220, 110), tier = habitat, tiers = #H, now = `{h[1]}, income {times(h[3])}`, next = nh and nh[1], gain = nh and `+{math.floor((nh[3] / h[3] - 1) * 100 + 0.5)}% INCOME`, price = nh and nh[2], expected = nh and habitat + 1 },
			-- fence levels (2026-12-18): level = rooms - 1 here (2 = level 1, 10 animals), 6 levels of +2 (GameConfig.Burrow);
			-- the short "Level n: N animals" fits the card's Now line (236 units) on every device
			{ id = "Room", title = "FENCE", icon = "icon_fence", color = rgb(255, 204, 90), tier = fence, tiers = 1 + #fencePrices, now = `Level {fence}: {8 + 2 * fence} animals`, next = if fencePrices[fence] then `Level {fence + 1}: {10 + 2 * fence} animals` else nil, gain = if fencePrices[fence] then "+2 ANIMALS" else nil, price = fencePrices[fence], expected = if fencePrices[fence] then rooms + 1 else nil },
		}
	end
	local adminExtra = adminPages(Theme)
	return {
		quests = { tabs = questTabs, tab = "Daily" },
		upgrades = { coins = coins, ladders = ladders(2, 3, 3) }, -- a Satchel, a Garden, fence level 2 (12 animals)
		upgradesMax = { coins = 31_400_000, ladders = ladders(6, 8, 9) }, -- the best backpack, habitat and fence (level 6, 20 animals)
		sell = { coins = coins, used = 7, capacity = 9, animals = plotAnimals },
		-- round 20: MY ANIMALS. The plot's 7 of 9 (3 rooms), a backpack of 4; EQUIP BEST puts the Crystal Deer and the
		-- Cave Frog out (+2, the HUD's count); the next room is +3 spots for 3K (GameConfig.Burrow.roomPrices[2])
		myAnimals = { capacity = 9, animals = mine(plotAnimals, { incoming, animal("b2", "CaveFrog", "Cave Frog", "Common", 24, { name = "Neon", color = rgb(255, 40, 200) }), animal("b3", "Meerkat", "Meerkat", "Common", 1), animal("b4", "Bunny", "Bunny", "Common", 1) }), spot = { gain = 3, price = 3000, affordable = coins >= 3000 } },
		-- the plot full (9 of 9): PUT OUT says PLOT FULL; EQUIP BEST swaps the Crystal Deer in (+1)
		myAnimalsFull = { capacity = 9, animals = mine(fullPlot, { incoming, animal("b4", "Bunny", "Bunny", "Common", 1) }), spot = { gain = 3, price = 3000, affordable = coins >= 3000 } },
		-- a new player: 6 empty spots, nothing in the backpack, the next room 400
		myAnimalsEmpty = { capacity = 6, animals = {}, spot = { gain = 3, price = 400, affordable = true } },
		-- round 29, the guide's later steps. BACKPACK FULL for the first time: the Pouch (10) and 6 spots, the weakest a
		-- Bunny in the backpack (GameConfig.Backpacks: the Satchel, 15 for 150, is next)
		guideFull = { weakest = { uid = "g7", id = "Bunny", name = "Bunny", rarity = "Common", coins = 10, onPlot = false, income = "+1/s" }, plot = { used = 6, capacity = 6 }, backpack = { used = 10, size = 10 }, nextPack = { name = "Satchel", size = 15, price = 150, affordable = true, expected = 2 } },
		-- MY ANIMALS after that sale: 6 of 6 out, 9 in the backpack, +3 SPOTS for 400 (GameConfig.Burrow.roomPrices[1])
		guideAnimals = { capacity = 6, animals = mine(starterPlot, afterSale), spot = { gain = 3, price = 400, affordable = true } },
		-- round 30: the same just after +3 SPOTS: 9 spots, 3 of them empty (EQUIP BEST fills them); 60 coins left, the next
		-- room 3K (GameConfig.Burrow.roomPrices[2])
		guideAnimalsSpots = { capacity = 9, animals = mine(starterPlot, afterSale), spot = { gain = 3, price = 3000, affordable = false } },
		-- the sell stand: the backpack's Commons and Uncommons pre-picked (they earn nothing there); the Rare is left
		guideSell = { coins = 460, used = 6, capacity = 6, animals = starterAll, picked = { "g1", "g2", "g4", "g5", "g6", "g8", "g9", "g10" } },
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
		myAnimalsLong = { capacity = 9, animals = mine(longPlot, { longIncoming }), spot = { gain = 3, price = 3000, affordable = coins >= 3000 } },
		sellLong = { coins = coins, used = 9, capacity = 9, animals = longPlot },
		plotFullLong = { incoming = longIncoming, secondsLeft = 38, queue = 2, own = longPlot },
		backpackFullTitan = { weakest = { uid = "b9", id = "AlbinoCrocodile", name = "Colossal Albino Crocodile", rarity = "Legendary", mutation = RAINBOW, coins = 1_240_000, onPlot = false, income = "+12.4K/s" }, plot = { used = 27, capacity = 27 }, backpack = { used = 30, size = 30 }, nextPack = { name = "Travel Trunk", size = 45, price = 250_000, affordable = false, expected = 5 } },
		hud = { coins = coins, income = 24, luck = LUCK, power = 1480, biome = 2, gateFrom = 500, gateNext = 2500, found = found, total = total, shovelAlert = true, shopNew = true, dailyReady = true, questsReady = 2, betterAnimals = 2 },
		journal = { biomes = biomes, biome = 1, selected = "Fox", found = found, total = total, mutations = mutations },
		shop = { tab = "SHOVELS", coins = coins, luck = LUCK, power = 1480, shovels = shovels, boulders = boulders, boosts = boosts, examples = true, boostsNote = "Free Lucky Boost: 15 minutes every 200 throws. Next in 37 throws." },
		shopLate = { tab = "SHOVELS", coins = 250_000_000, luck = 6.5, power = 1480, shovels = lateShovels, boulders = boulders, boosts = boosts, examples = true, boostsNote = "Free Lucky Boost: 15 minutes every 200 throws. Next in 37 throws." },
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
		-- round 24: the dig reach strip. Dig Power 1.48K: Crystal Falls 2 is open (800), Crystal Falls 3 opens at 1,600
		-- (GameConfig.Biomes[2].levelPower), Wafer Cliffs after it. The ladder's first step, x2 for 9 Robux (Max)
		reach = {
			digging = true,
			reach = "86 m",
			here = { name = "Crystal Falls 2", color = rgb(47, 184, 160) },
			progress = 0.85,
			next = { name = "Crystal Falls 3", color = rgb(47, 184, 160), need = 120 },
			beyond = rgb(232, 168, 90),
			offer = { multiplier = 2, robux = 9 },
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
		-- admin desk sample (DIGCAST TX-1, 2026-12-06): made-up servers and players; the luck cap, the sky events and their
		-- mutation colours are the game's (the luck cap is GameConfig.Roll.maxLuck: since D3 only the 1e15 sanity ceiling,
		-- so the desk reads UNCAPPED; SkyEvents, Mutations)
		admin = {
			scope = "ALL",
			servers = 42,
			players = 1318,
			here = { id = "7F3A", players = 23 },
			page = "LUCK",
			luck = { now = 1, cap = 1e15, stops = { 2, 3, 5, 10 }, pick = 3, minuteStops = { 5, 15, 30, 60, 120 }, minutes = 15, shovel = 4, snack = 2 },
			effects = {
				{ id = "sky1", label = "AURORA", scope = "ALL", page = "SKY", color = rgb(255, 40, 200), applied = 41, total = 42, left = 131, length = 180, extend = "+3 MIN" },
				{ id = "rush1", label = "GOLD RUSH", scope = "THIS", page = "EVENTS", color = rgb(240, 170, 40), note = "Crystal Falls", left = 84, length = 180, extend = "+3 MIN" },
			},
			log = {
				{ t = "21:04", scope = "ALL", what = "AURORA", result = "41/42" },
				{ t = "20:58", scope = "THIS", what = "GOLD RUSH", result = "OK" },
				{ t = "20:40", scope = "ALL", what = "LUCK", result = "REFUSED" },
				{ t = "20:31", scope = "ALL", what = "CAST", result = "FAILED" },
			},
			air = adminExtra.air,
			cast = adminExtra.cast,
			sky = adminExtra.sky,
			events = adminExtra.events,
			people = adminExtra.people,
			network = adminExtra.network,
			logAll = adminExtra.logAll,
			setup = adminExtra.setup,
		},
		codes = { typed = "DIGDAY", status = "CODE REDEEMED! +500 COINS", ok = true, used = { "DIGDAY", "BUNNY100", "SLOPLAB" } },
		-- round 28: the SHOP's CODES tab (Codes.State, as codes above): typed = "" empties the box (nil keeps what is typed);
		-- each show calls the SHOP's set(), which puts typed in the box once
		shopCodes = {
			shop_codes = { typed = "", used = { "DIGDAY", "BUNNY100", "SLOPLAB" } },
			shop_codes_ok = { typed = "DIGDAY", status = "CODE REDEEMED! +500 COINS", ok = true, used = { "DIGDAY", "BUNNY100", "SLOPLAB" } },
			shop_codes_bad = { typed = "OLDCODE", status = "THIS CODE HAS EXPIRED", ok = false, used = { "DIGDAY", "BUNNY100", "SLOPLAB" } },
			shop_codes_new = { typed = "", used = {} },
		},
		settings = { Music = 0.6, Sounds = 0.8, Graphics = "High", CameraShake = true, FlashingEffects = true, OthersEffects = true, QuickReveals = false, ServerMessages = true },
		-- round 28: settings_low, laid over settings (Settings.set takes any subset of the keys)
		settingsLow = { Graphics = "Low", Music = 0, OthersEffects = false },
		offline = {
			coins = "+" .. Hud.Number(offlineCoins),
			away = "Your animals earned this in 1 h 32 min.", -- 2026-12-18: the rebuilt panel (no note: the leave line says it)
		},
		-- 2026-12-18: the line over the Roblox menu (GameConfig.Income.offlineMaxSeconds)
		leave = { maxSeconds = 2 * 3600 },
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
		oddsD3 = oddsD3,
		oddsD3Deep = oddsD3Deep,
		oddsSky = oddsSkyStates, -- round 27: odds_sky, odds_sky_dark, odds_sky_rainbow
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

-- round 27: mutation_chips, a test sheet for the chips' rim and stroke rules (Kit.chip, Kit.chipEdge, Theme.Chip): the
-- eleven mutations in GameConfig.Mutations' colours, each at the catch card's size (31 units, words 19) and at the
-- default size (no Height, no TextSize: 26 units, words 17, as Sell and the dive summary draw them), on the surfaces a
-- chip sits on: the bare tunnel body (both sizes), a brown card (My Animals' cards, the default size), a wooden card
-- (the drop's luck card) and a paper card (the catch card, Sell, Plot Full). In the three wide columns the two sizes
-- swap lanes every row, so each chip has surface on every side (4.5 units to the next one in its lane, 8 across)
-- and the sheet still fits a phone at the panels' scale: 442 units tall (the Galaxy A16's safe area, about 338 px,
-- gives 0.749 against the panels' 0.747) and about 952 wide (smaller only if the safe width is under about 726 px).
local function mutationChipSheet(gui: ScreenGui, mods: { [string]: any }): { layout: (any) -> () }
	local Kit = mods.Kit
	local Theme = mods.Theme
	local C = Theme.Color
	local MUTATIONS: { { name: string, color: Color3 } } = {
		{ name = "Muddy", color = Color3.fromRGB(110, 80, 50) },
		{ name = "Frozen", color = Color3.fromRGB(170, 220, 255) },
		{ name = "Golden", color = Color3.fromRGB(255, 200, 40) },
		{ name = "Lava", color = Color3.fromRGB(255, 90, 30) },
		{ name = "Toxic", color = Color3.fromRGB(130, 230, 40) },
		{ name = "Neon", color = Color3.fromRGB(255, 40, 200) },
		{ name = "Electric", color = Color3.fromRGB(255, 230, 60) },
		{ name = "Diamond", color = Color3.fromRGB(190, 240, 255) },
		{ name = "Shadow", color = Color3.fromRGB(70, 50, 100) },
		{ name = "Rainbow", color = Color3.fromRGB(255, 90, 200) }, -- drawn as the rainbow (Theme.MutationGradients)
		{ name = "Cosmic", color = Color3.fromRGB(150, 90, 255) },
	}
	-- a row's chips are 35 units with their ink (31 + 2 a side); STEP 37 leaves 4.5 units of surface to the
	-- next chip in a lane, as a lane takes a big and a small chip in turn ((35 + 30) / 2 = 32.5)
	local PAD, GAP, STEP, TITLE = 8, 8, 37, 20
	-- Kit.chip's width with its ink: the words, its padding (0.42 of the height each side) and 2 units of ink a side
	local function chipW(text: string, h: number, size: number): number
		return math.ceil(Kit.textWidth(string.upper(text), size, "Body")) + 2 * math.floor(h * 0.42) + 4
	end
	local big, small = 0, 0
	for _, m in MUTATIONS do
		big = math.max(big, chipW(m.name, 31, 19))
		small = math.max(small, chipW(m.name, 26, 17))
	end
	local lane = big -- each lane holds either size
	local laneA, laneB = PAD + 2, PAD + lane + GAP + 2 -- a chip's frame starts 2 units in, so its ink starts at the lane
	local colW = PAD + lane + GAP + lane + PAD
	local cardW = math.max(PAD + small + PAD, math.ceil(Kit.textWidth("BROWN CARD", 18, "Display")) + PAD * 2)
	local firstY = PAD + TITLE + 18 -- the first row's middle: its big chip's ink starts 0.5 under the title row
	local colH = firstY + (#MUTATIONS - 1) * STEP + 18 + PAD -- 442 units
	local sheetW = colW * 3 + cardW + GAP * 3
	Kit.frame({ Name = "Backdrop", Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.Trench, ZIndex = 1, Parent = gui })
	local root = Kit.frame({ Name = "Sheet", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(sheetW, colH), ZIndex = 2, Parent = gui })
	local scale = Kit.new("UIScale", { Parent = root })
	local function column(x: number, w: number, title: string, ink: Color3?, radius: number?, edge: number?): Frame
		local col = Kit.frame({ Name = title, Position = UDim2.fromOffset(x, 0), Size = UDim2.fromOffset(w, colH), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 2, Parent = root })
		Kit.corner(col, radius or 16)
		Kit.stroke(col, edge or 3)
		Kit.text({ Name = "Title", Text = title, Position = UDim2.fromOffset(PAD, PAD - 3), Size = UDim2.new(1, -PAD * 2, 0, TITLE), TextSize = 18, Font = "Display", Color = ink, Stroke = if ink then 0 else 2.5, X = "left", ZIndex = 4, Parent = col })
		return col
	end
	-- the tunnel body (Kit.panel's dark body), bare
	local tunnel = column(0, colW, "TUNNEL BODY")
	Kit.gradient(tunnel, C.BodyTop, C.BodyBottom)
	local grit = Kit.tile("soil", 0, { Name = "Grit", TileSize = UDim2.fromOffset(110, 110), ImageTransparency = 0.84, ZIndex = 2, Parent = tunnel })
	Kit.corner(grit, 16)
	-- a brown card as My Animals draws its rows (BodyCard, corner 12, ink 2.5)
	local card = column(colW + GAP, cardW, "BROWN CARD", nil, 12, 2.5)
	card.BackgroundColor3 = C.BodyCard
	-- a wooden card (the drop's luck card, Kit.sign's wood)
	local wood = column(colW + GAP + cardW + GAP, colW, "WOODEN CARD")
	Kit.gradient(wood, C.WoodTop, C.WoodBottom)
	-- a paper card (the catch card, Sell, Plot Full, Backpack Full, the dive summary)
	local paper = column(colW * 2 + GAP * 3 + cardW, colW, "PAPER CARD", C.PaperInk)
	paper.BackgroundColor3 = C.Paper
	local grain = Kit.tile("paper", 128, { Name = "Grain", ImageTransparency = 0.3, ZIndex = 2, Parent = paper })
	Kit.corner(grain, 16)
	for i, m in MUTATIONS do
		local y = firstY + (i - 1) * STEP
		local bigFirst = i % 2 == 1
		for _, col in { tunnel, wood, paper } do
			Kit.chip({ Parent = col, Text = string.upper(m.name), Color = m.color, Height = 31, TextSize = 19, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(if bigFirst then laneA else laneB, y), ZIndex = 6 })
			-- the default size: no Height, no TextSize (Kit.chip's own 26 units and words of at least 17)
			Kit.chip({ Parent = col, Text = string.upper(m.name), Color = m.color, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(if bigFirst then laneB else laneA, y), ZIndex = 6 })
		end
		Kit.chip({ Parent = card, Text = string.upper(m.name), Color = m.color, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(PAD + 2, y), ZIndex = 6 })
	end
	return {
		layout = function(p: any)
			local area = gui.AbsoluteSize
			if area.X <= 0 or area.Y <= 0 then
				return
			end
			-- the panels' scale on this device (0.747 on the Galaxy A16); smaller only if the sheet would not fit
			scale.Scale = math.min(p.panel, area.X * 0.98 / sheetW, area.Y * 0.98 / colH)
		end,
	}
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
	-- 2026-12-18: the SHOVEL SHOP with its UPGRADES tab and the workshop with its SHOVELS button (both off in the game
	-- until it asks for them)
	local shop = mods.Shop.new(shopGui, "gear", { upgradesTab = true })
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
	-- 2026-12-18: the line shown while the Roblox menu is open
	local leaveGui = screen("DraftLeave", 95, Enum.ScreenInsets.CoreUISafeInsets)
	local leave = mods.LeaveLine.new(leaveGui)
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
	local reach = mods.DigReach.new(smashGui) -- round 24: the dig reach strip, in the boulder card's gui
	local codesGui = screen("DraftCodes", 28, Enum.ScreenInsets.DeviceSafeInsets)
	local codes = mods.Codes.new(codesGui)
	-- the admin desk (DIGCAST TX-1, sample): its own gui over every panel
	local adminGui = screen("DraftAdmin", 50, Enum.ScreenInsets.DeviceSafeInsets)
	local admin = mods.AdminPanel.new(adminGui)
	-- round 5
	local diveGui = screen("DraftDive", 7, Enum.ScreenInsets.CoreUISafeInsets)
	local dive = mods.DiveHud.new(diveGui, topRow)
	local summaryGui = screen("DraftSummary", 29, Enum.ScreenInsets.DeviceSafeInsets)
	local summary = mods.DiveSummary.new(summaryGui)
	-- round 6
	local upgradesGui = screen("DraftUpgrades", 31, Enum.ScreenInsets.DeviceSafeInsets)
	local upgrades = mods.Upgrades.new(upgradesGui, { shovels = true })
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
	-- round 32: the biome picker (DIG TO): its panel, and the HUD's chip above DIG (a HUD-like gui)
	local biomePickGui = screen("DraftBiomePick", 37, Enum.ScreenInsets.DeviceSafeInsets)
	local biomePick = mods.BiomePicker.new(biomePickGui)
	local biomeChipGui = screen("DraftBiomeChip", 7, Enum.ScreenInsets.CoreUISafeInsets)
	local biomeChip = mods.BiomePicker.chip(biomeChipGui)
	data.biomePick = biomePickSamples(mods.Theme)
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
	-- round 27: the mutation chips' test sheet (P.show("mutation_chips")), over the ghosts; off until shown
	local mutationChipsGui = screen("DraftMutationChips", 101, Enum.ScreenInsets.DeviceSafeInsets)
	local mutationChips = mutationChipSheet(mutationChipsGui, mods)
	mutationChipsGui.Enabled = false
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
		leave = leave,
		rebirth = rebirth,
		odds = odds,
		snacks = snacks,
		daily = daily,
		toasts = toasts,
		smash = smash,
		reach = reach,
		codes = codes,
		admin = admin,
		dive = dive,
		summary = summary,
		upgrades = upgrades,
		sell = sell,
		plotFull = plotFull,
		myAnimals = myAnimals,
		backpackFull = backpackFull,
		biomePick = biomePick, -- round 32
		biomeChip = biomeChip,
		mutationChips = mutationChips, -- round 27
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
		guis = { biomeBanner = biomeBannerGui, digCharge = digChargeGui, digWipe = digWipeGui, reveal = revealGui, hud = hudGui, hudTop = topGui, journal = journalGui, shop = shopGui, robuxShop = robuxShopGui, catch = catchGui, settings = settingsGui, offline = offlineGui, leave = leaveGui, rebirth = rebirthGui, odds = oddsGui, snacks = snacksGui, daily = dailyGui, toasts = toastsGui, smash = smashGui, codes = codesGui, admin = adminGui, dive = diveGui, summary = summaryGui, upgrades = upgradesGui, sell = sellGui, plotFull = plotFullGui, myAnimals = myAnimalsGui, backpackFull = backpackFullGui, drop = dropGui, dropLines = dropLinesGui, advent = adventGui, guide = guideGui, loading = loadingGui, announce = announceGui, rebirthDone = rebirthDoneGui, quests = questsGui, ghost = ghostGui, mutationChips = mutationChipsGui, biomePick = biomePickGui, biomeChip = biomeChipGui },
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
	leave.set(data.leave)
	rebirth.set(data.rebirth)
	odds.set(data.odds)
	snacks.set(data.snacks)
	daily.set(data.daily)
	smash.set(data.smash)
	reach.set(data.reach)
	codes.set(data.codes)
	admin.set(data.admin)
	dive.set(data.dive)
	summary.set(data.summary)
	upgrades.set(data.upgrades)
	sell.set(data.sell)
	plotFull.set(data.plotFull)
	myAnimals.set(data.myAnimals)
	backpackFull.set(data.backpackFull)
	loading.set({ progress = 0.64, tip = mods.Loading.TIPS[1], done = false })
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
			local hudLike = name == "hud" or name == "catch" or name == "smash" or name == "toasts" or name == "dive" or name == "guide" or name == "announce" or name == "drop" or name == "biomeChip"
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
			if name == "smash" and d.reach then
				d.reach.layout(p)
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
	-- round 30: with the clock frozen (the captures), everything Motion draws redraws once on the new layout (the guide's
	-- hand finds its side again)
	if mods.Motion.isFrozen() then
		mods.Motion.seek(mods.Motion.now())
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

-- round 29: the HUD's numbers for a new player during the guide (after 1 to 3 throws; after the first full backpack)
local NEW_PLAYER = { luck = 1, power = 40, biome = 1, gateFrom = 0, gateNext = 100, found = 2, shovelAlert = false, shopNew = false, dailyReady = false, questsReady = 0, betterAnimals = 0 }
local function newPlayer(coins: number, income: number, found: number): { [string]: any }
	local h = table.clone(NEW_PLAYER)
	h.coins, h.income, h.found = coins, income, found
	return h
end
local GUIDE_HUD: { [string]: { [string]: any } } = {
	first_dig = newPlayer(0, 0, 0),
	first_throw = newPlayer(0, 0, 0),
	first_throw_rest = newPlayer(0, 0, 0),
	first_throw_early = newPlayer(0, 0, 0),
	dig_again = newPlayer(20, 3, 1),
	open_animals = newPlayer(460, 21, 4),
	stand_go = newPlayer(520, 21, 5),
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
-- round 30: the guided first throw, frozen where each state shows it (seconds the marker has swung): just after the
-- hand's touch (the ring just born, the marker at the top), the hand at rest before it, and an early tap the bar forgives
local FIRST_THROW: { [string]: number } = { first_throw = 0.86, first_throw_rest = 0.50, first_throw_early = 0.30 }
local METRES_PER_STUD = 0.28
local function digBarOpts(d: any, coach: boolean?): { [string]: any }
	return {
		-- round 30: the guided first throw; forgive is Max's call 1 (the recommendation, shown on)
		coach = if coach then { forgive = true } else nil,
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

local guideReduced = false -- round 30: first_dig_reduced turned Reduced Motion on
-- round 31: the admin desk's show states. Each picks a page, a reach and a view, and changes the sample where it needs to:
--   admin (LUCK, ALL), admin_confirm (the hold at 60 %), admin_sent (17 of 42 acks), admin_partial (41 of 42, a new x3
--   LUCK cartridge), admin_this, admin_undo (THIS, the 5 s UNDO), admin_setup (the drawer, DRY RUN on), and one or more
--   per page and band
local function adminState(which: string, base: { [string]: any }): { [string]: any }?
	if which ~= "admin" and string.sub(which, 1, 6) ~= "admin_" then
		return nil
	end
	local function with(t: { [string]: any }?, o: { [string]: any }): { [string]: any }
		local c = table.clone(t or {})
		for k, v in o do
			c[k] = v
		end
		return c
	end
	local s = table.clone(base)
	s.view = "idle"
	s.scope = "ALL"
	s.page = "LUCK"
	s.drawer = false
	s.tuned = nil
	s.confirm = { summary = "x3 luck for 15 min on ALL 42 servers", facts = { { "REACH", "42 servers · ~1,318 players" }, { "ENDS", "21:19 server time (in 15:00)" }, { "STACKS", "x each player's own luck · uncapped" } }, hold = 0.6 }
	s.tx = { acks = 17, total = 42 }
	s.partial = { applied = 41, total = 42 }
	if which == "admin" then
		-- LUCK in ALL
	elseif which == "admin_confirm" then
		s.view = "confirm"
	elseif which == "admin_sent" then
		s.view = "sent"
	elseif which == "admin_partial" then
		s.view = "partial"
		local effects = { { id = "luck1", label = "x3 LUCK", scope = "ALL", page = "LUCK", color = Color3.fromRGB(255, 204, 72), applied = 41, total = 42, left = 900, length = 900 } }
		for _, e in s.effects do
			table.insert(effects, e)
		end
		s.effects = effects
		s.luck = with(s.luck, { now = 3, left = 900 })
		local log = { { t = "21:05", scope = "ALL", what = "LUCK x3", result = "41/42" } }
		for i = 1, 3 do
			table.insert(log, s.log[i])
		end
		s.log = log
	elseif which == "admin_this" then
		s.scope = "THIS"
	elseif which == "admin_undo" then
		s.scope = "THIS"
		s.view = "undo"
		s.window = { left = 3.4, length = 5 }
	elseif which == "admin_setup" then
		s.drawer = true
		s.dryRun = true
		s.setup = with(s.setup, { dryRun = "ON" })
	elseif which == "admin_air" then
		s.page = "AIR"
	elseif which == "admin_air_empty" then
		s.page = "AIR"
		s.scope = "THIS"
		s.effects = {}
	elseif which == "admin_cast" then
		s.page = "CAST"
	elseif which == "admin_cast_saved" then
		s.page = "CAST"
		s.cast = with(s.cast, { savedOpen = true })
	elseif which == "admin_cast_abort" then
		s.page = "CAST"
		s.view = "abort"
		s.window = { left = 2.2, length = 3 }
	elseif which == "admin_cast_poll" then
		s.page = "CAST"
		s.scope = "THIS"
		s.cast = with(s.cast, { band = "POLL" })
	elseif which == "admin_cast_live" then
		s.page = "CAST"
		s.cast = with(s.cast, { band = "POLL", poll = with(s.cast.poll, { live = { id = "p1", votes = { 18, 31, 9, 12 }, reporting = 40, total = 42, left = 34 } }) })
	elseif which == "admin_sky" then
		s.page = "SKY"
	elseif which == "admin_sky_off" then
		-- THIS, AUTO TIME off, a day event picked at night: the day marks turn red and the line warns
		s.page = "SKY"
		s.scope = "THIS"
		local sky = with(s.sky, { pick = "GoldenHour", auto = false, live = {} })
		sky.now = nil
		s.sky = sky
	elseif which == "admin_sky_cycle" then
		s.page = "SKY"
		s.sky = with(s.sky, { band = "CYCLE" })
	elseif which == "admin_sky_schedule" then
		s.page = "SKY"
		s.sky = with(s.sky, { band = "SCHEDULE" })
	elseif which == "admin_events" then
		s.page = "EVENTS"
	elseif which == "admin_events_lucky" then
		s.page = "EVENTS"
		s.events = with(s.events, { band = "LUCKY BOOST" })
	elseif which == "admin_events_schedule" then
		s.page = "EVENTS"
		s.events = with(s.events, { band = "SCHEDULE" })
	elseif which == "admin_players" then
		s.page = "PLAYERS"
	elseif which == "admin_players_this" then
		-- THIS: the search stays on this server; nobody picked yet
		s.page = "PLAYERS"
		s.scope = "THIS"
		local p = with(s.people, { results = { s.people.results[1] } })
		p.target = nil
		s.people = p
	elseif which == "admin_players_give" then
		s.page = "PLAYERS"
		s.people = with(s.people, { band = "GIVE", give = "STATS" })
	elseif which == "admin_players_gear" then
		s.page = "PLAYERS"
		s.people = with(s.people, { band = "GIVE", give = "GEAR" })
	elseif which == "admin_players_animal" then
		s.page = "PLAYERS"
		s.people = with(s.people, { band = "GIVE", give = "ANIMAL" })
	elseif which == "admin_players_mod" then
		s.page = "PLAYERS"
		s.people = with(s.people, { band = "MOD" })
	elseif which == "admin_network" then
		s.page = "NETWORK"
	elseif which == "admin_network_sent" then
		-- after a transmission: 17 of 42 acks in, their cells green
		s.page = "NETWORK"
		local list = {}
		for i, sv in s.network.servers do
			table.insert(list, with(sv, { acked = i <= 17 }))
		end
		s.network = with(s.network, { servers = list })
	elseif which == "admin_network_table" then
		-- TABLE, tuned to SRV 9C1E: the lamp reads SRV 9C1E with an amber outline
		s.page = "NETWORK"
		s.scope = "THIS"
		s.tuned = "9C1E"
		s.network = with(s.network, { band = "TABLE" })
	elseif which == "admin_log" then
		s.page = "LOG"
	elseif which == "admin_log_open" then
		s.page = "LOG"
		s.logAll = with(s.logAll, { open = "r105" })
	elseif which == "admin_log_issues" then
		s.page = "LOG"
		s.logAll = with(s.logAll, { filter = "ISSUES" })
	else
		return nil
	end
	return s
end

function Preview.show(which: string): string
	local d = G.GuiDraft
	-- round 30, phase B: the guide's new states draw as the step they follow, then add their own part further down:
	-- first_dig on a gamepad (no glove, X) and with Reduced Motion; step_done (a step's stamp); equip_best and its stamp
	-- (Max's call 3); stand_close (BACKPACK FULL again in the stand lesson: the hand on its X, Max's call 2); guide_end
	-- (the closing line)
	local GUIDE_VARIANT = { coach_go = "first_go", coach_dig = "first_dig", coach_throw = "first_throw", first_dig_gamepad = "first_dig", first_dig_reduced = "first_dig", step_done = "first_dig", equip_best = "buy_spots", equip_best_done = "buy_spots", stand_close = "full_sell", guide_end = "stand_go" }
	local variant = which
	which = GUIDE_VARIANT[which] or which
	-- Reduced Motion for first_dig_reduced only: the next state, whatever it is, turns it off again
	if variant == "first_dig_reduced" then
		d.mods.Motion.setReduced(true)
		guideReduced = true
	elseif guideReduced then
		d.mods.Motion.setReduced(nil)
		guideReduced = false
	end
	-- round 27: the chips' test sheet is off for every other state (some branches below return before its line)
	if d.guis.mutationChips and which ~= "mutation_chips" then
		d.guis.mutationChips.Enabled = false
	end
	-- round 18: the biome banner: the first entry at the reveal's hold (the HUD slid away), the same with reduced motion,
	-- a long name, and a later entry while digging
	-- round 21: the shovel drop's readouts over a view down this copy's pit (the camera above the shovel, like the
	-- block-out's fall camera); the HUD hidden as the drop hides it; Roblox's controls (ghosts) stay, as in the drop
	-- round 22: drop_catch_pack, the card of an animal that goes to the backpack (TO BACKPACK), with NEW! too
	-- round 22c: drop_rainbow, a rainbow snack throw (the cap lifted): luck x1,518 on the card, the catch a Secret
	-- round 23: drop_lucky, a throw under Lucky Boost (the tag under the luck card; the luck already doubled)
	-- round 25 (D3): drop_odds*, the catch card with the whole catch's "1 in N" and its luck tag (GameConfig.Roll.tags)
	-- round 27: drop_sky (falling under Golden Hour: its tag under the luck card), drop_sky_lucky (Lucky Boost and Lava
	-- Moon at once: both tags on one axis left of the ladder's column, the ladder a step lower), drop_sky_rim (the same at
	-- the rim: the shovel knob at the tube's top beside the tags), drop_sky_catch (a Golden catch under Golden Hour: the
	-- sky badge on the mutation chip, with NEW!, the odds bar and its luck tag), drop_sky_catch_dark (a Shadow catch
	-- under Eclipse: a long rarity and name beside the badge, a long income stepped down to clear it, TO BACKPACK)
	local DROP_ODDS: { [string]: any } = {
		-- Max's real odds (2026-12-07): the animal's own 1 in N (the final table), tags at 1K / 10K / 100K / 1M, depth luck
		-- x1 to x5.36 in every biome; the animals of biomes 6-10 are future samples for the INSANE and IMPOSSIBLE looks
		drop_odds = { luck = 4.48, card = { name = "Hedgehog", rarity = "Rare", new = false, luck = 4.48, income = "+12/s", goes = "plot", oneIn = "1 in 30" } },
		drop_odds_lucky = { luck = 8.96, card = { name = "Tiger", rarity = "Epic", mutation = { name = "Golden", color = Color3.fromRGB(255, 200, 40) }, new = true, luck = 8.96, income = "+90/s", goes = "plot", oneIn = "1 in 1,200", tag = "LUCKY!", tagLevel = 1 } },
		drop_odds_super = { luck = 21.5, card = { name = "Diamond Rhino", rarity = "Legendary", mutation = { name = "Diamond", color = Color3.fromRGB(150, 230, 255) }, new = false, luck = 21.5, income = "+1.2K/s", goes = "plot", oneIn = "1 in 10K", tag = "SUPER LUCKY!", tagLevel = 2 } },
		drop_odds_insane = { luck = 43, card = { name = "Huge Core Dragon", rarity = "Secret", mutation = { name = "Shadow", color = Color3.fromRGB(110, 90, 160) }, new = true, luck = 43, income = "+48.6K/s", goes = "pack", oneIn = "1 in 120K", tag = "INSANE!", tagLevel = 3 } },
		drop_odds_impossible = { luck = 86, card = { name = "Titan Dawn Dragon", rarity = "Divine", mutation = { name = "Rainbow", color = Color3.fromRGB(255, 90, 200) }, new = true, luck = 86, income = "+7.35M/s", goes = "pack", oneIn = "1 in 1.5M", tag = "IMPOSSIBLE!", tagLevel = 4 } },
		-- the two tiers above Secret
		drop_odds_divine = { luck = 64, card = { name = "Star Whale", rarity = "Divine", mutation = { name = "Golden", color = Color3.fromRGB(255, 200, 40) }, new = true, luck = 64, income = "+2.1M/s", goes = "plot", oneIn = "1 in 600K", tag = "INSANE!", tagLevel = 3 } },
		drop_odds_celestial = { luck = 120, card = { name = "Colossal Abyss Elder", rarity = "Celestial", mutation = { name = "Cosmic", color = Color3.fromRGB(150, 90, 255) }, new = true, luck = 120, income = "+18.4M/s", goes = "pack", oneIn = "1 in 4M", tag = "IMPOSSIBLE!", tagLevel = 4 } },
	}
	-- round 27: the sky event each drop_sky state runs under (Reading.event; colours from GameConfig.Mutations)
	local SKY_GOLDEN = { id = "GoldenHour", name = "Golden Hour", mutation = "Golden", color = Color3.fromRGB(255, 200, 40), boost = 4 }
	local SKY_LAVA = { id = "LavaMoon", name = "Lava Moon", mutation = "Lava", color = Color3.fromRGB(255, 90, 30), boost = 4 }
	local SKY_ECLIPSE = { id = "Eclipse", name = "Eclipse", mutation = "Shadow", color = Color3.fromRGB(70, 50, 100), boost = 4 }
	local DROP_SKY: { [string]: any } = { drop_sky = SKY_GOLDEN, drop_sky_lucky = SKY_LAVA, drop_sky_rim = SKY_LAVA, drop_sky_catch = SKY_GOLDEN, drop_sky_catch_dark = SKY_ECLIPSE }
	local dropStates = { drop_odds_divine = true, drop_odds_celestial = true, drop_odds = true, drop_odds_lucky = true, drop_odds_super = true, drop_odds_insane = true, drop_odds_impossible = true, drop_fall = true, drop_deep = true, drop_record = true, drop_catch = true, drop_catch_typing = true, drop_catch_pack = true, drop_rainbow = true, drop_lucky = true, drop_sky = true, drop_sky_lucky = true, drop_sky_rim = true, drop_sky_catch = true, drop_sky_catch_dark = true }
	if dropStates[which] then
		d.guide.clear() -- review (round 30): no hand, line, beacon or dim carried over from the state before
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
		local depth = if which == "drop_fall" or which == "drop_lucky" or which == "drop_sky" or which == "drop_sky_lucky" then 44.9 elseif which == "drop_sky_rim" then 0.8 elseif which == "drop_deep" then 124.1 else 136.8
		local odds = DROP_ODDS[which]
		local stopped = odds ~= nil or which == "drop_catch" or which == "drop_catch_typing" or which == "drop_catch_pack" or which == "drop_rainbow" or which == "drop_sky_catch" or which == "drop_sky_catch_dark"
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
		local luck = if odds then odds.luck elseif which == "drop_fall" or which == "drop_sky" then 3.16 elseif which == "drop_deep" then 6.98 elseif which == "drop_rainbow" then 1518.4 elseif which == "drop_lucky" or which == "drop_sky_lucky" then 6.32 elseif which == "drop_sky_rim" then 2 else 7.59
		hud.update({ depth = depth, biome = b, level = level, through = through, luck = luck, tier = if which == "drop_rainbow" then "Secret" else DROP_TIERS[b], focus = Vector2.new(p.X, p.Y), recordY = recordY, boost = if which == "drop_lucky" or which == "drop_sky_lucky" or which == "drop_sky_rim" then "LUCKY BOOST x2" else nil, event = DROP_SKY[which] })
		hud.setSkip(not stopped)
		if which == "drop_record" then
			hud.newRecord()
		end
		if stopped then
			if odds then
				hud.card(odds.card)
			elseif which == "drop_rainbow" then
				hud.card({ name = "Core Dragon", rarity = "Secret", mutation = { name = "Rainbow", color = Color3.fromRGB(255, 90, 200) }, new = true, luck = 1518.4, income = "+98.5K/s", goes = "plot" })
			elseif which == "drop_sky_catch" then
				-- round 27: a Golden catch rolled under Golden Hour (the strike reply's drop.event): the sky badge on the chip
				hud.card({ name = "Tiger", rarity = "Epic", mutation = { name = "Golden", color = Color3.fromRGB(255, 200, 40) }, new = true, luck = 4.48, income = "+90/s", goes = "plot", oneIn = "1 in 1,200", tag = "LUCKY!", tagLevel = 1, event = { id = "GoldenHour", name = "Golden Hour", mutation = "Golden" } })
			elseif which == "drop_sky_catch_dark" then
				-- round 27: a Shadow catch under Eclipse: a long rarity and name beside the badge, the income (7,200 x 7 x the
				-- Grass Patch's 1.1) stepped down to 20 to clear it, to the backpack
				hud.card({ name = "Albino Crocodile", rarity = "Mythic", mutation = { name = "Shadow", color = Color3.fromRGB(70, 50, 100) }, new = false, luck = 4.48, income = "+55.44K/s", goes = "pack", oneIn = "1 in 35K", tag = "SUPER LUCKY!", tagLevel = 2, event = { id = "Eclipse", name = "Eclipse", mutation = "Shadow" } })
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
	-- round 29: the throw loop's guide (first_go and first_behind are its first step, in view and off screen)
	local firstStates = { first_spawn = true, first_go = true, first_behind = true, first_coax = true, first_dig = true, first_throw = true, first_throw_rest = true, first_throw_early = true, dig_again = true, full_sell = true, open_animals = true, buy_spots = true, stand_go = true, stand_sell = true }
	-- the steps on a panel (the panel hides the HUD on touch, as everywhere)
	local guidePanels = { full_sell = true, buy_spots = true, stand_sell = true }
	local loadingState = which == "loading" or which == "loading_done" or which == "loading_ready" or which == "loading_back" -- 2026-12-18: the rebuilt screen
	-- round 9: announcements over the depth gauge
	local announceStates = { announce_epic = true, announce_rare = true, announce_divine = true, announce_insane = true, announce_find = true, announce_secret = true, announce_break = true, announce_rush = true, announce_sky = true, announce_sky_long = true, announce_sky_dark = true, announce_sky_rainbow = true }
	-- round 27: a sky event starts (Announce's "sky" kind): Golden Hour; the longest first line (Starlight, Diamond); a
	-- dark colour (Eclipse, Shadow); the rainbow (Rainbow Sky). Colours from GameConfig.Mutations
	local SKY_STARTS: { [string]: any } = {
		announce_sky = { id = "GoldenHour", name = "Golden Hour", mutation = "Golden", color = Color3.fromRGB(255, 200, 40), boost = 4 },
		announce_sky_long = { id = "Starlight", name = "Starlight", mutation = "Diamond", color = Color3.fromRGB(190, 240, 255), boost = 4 },
		announce_sky_dark = { id = "Eclipse", name = "Eclipse", mutation = "Shadow", color = Color3.fromRGB(70, 50, 100), boost = 4 },
		announce_sky_rainbow = { id = "RainbowSky", name = "Rainbow Sky", mutation = "Rainbow", color = Color3.fromRGB(255, 90, 200), boost = 4 },
	}
	local digging = digStates[which] == true and which ~= "digspot" and which ~= "digspot_rush" and which ~= "digspot_rush_other"
	-- round 23: reveal_lucky, the free Lucky Boost every 200 throws (its clover flies to the HUD's luck chip)
	local revealState = which == "reveal" or which == "reveal_unlock" or which == "reveal_chest" or which == "reveal_lucky"
	-- round 15: walking up to the pit and the dig bar
	-- round 22: the snack chip's states charge like dig_charge (dig_snack: a snack to use; armed; none left)
	-- round 22b: dig_snack_arming (the snack mid-flight to the shovel), dig_snack_throw (an armed throw: the burst and the luck)
	-- round 22c: the snack bar: dig_snack_rainbow (the Robux snack armed), dig_snack_restricted (no Robux path),
	-- dig_snack_many (every snack owned: the three strongest show)
	local DIG_HEIGHTS = { first_throw = 0.5, first_throw_rest = 0.5, first_throw_early = 0.5, dig_charge = 0.62, dig_perfect = 0.95, dig_great = 0.79, dig_good = 0.55, dig_bad = 0.22, dig_snack = 0.45, dig_snack_armed = 0.7, dig_snack_none = 0.3, dig_snack_arming = 0.5, dig_snack_throw = 0.84, dig_snack_rainbow = 0.66, dig_snack_restricted = 0.4, dig_snack_many = 0.58 }
	local pitState = which == "pit_away" or which == "pit_arrive" or DIG_HEIGHTS[which] ~= nil or which == "first_dig" or which == "dig_again" -- round 29: DIG has popped up in the pit
	-- round 27: the sky event pill (SkyBanner): a day event running, its last seconds, a night event running (a long
	-- mutation name, a dark colour, the rainbow), and the quiet "next event" pill
	local GOLDEN = { id = "GoldenHour", name = "Golden Hour", mutation = "Golden", color = Color3.fromRGB(255, 200, 40), boost = 4 }
	local LAVA = { id = "LavaMoon", name = "Lava Moon", mutation = "Lava", color = Color3.fromRGB(255, 90, 30), boost = 4 }
	local skyStates: { [string]: any } = {
		sky_event = { event = GOLDEN, time = "2:31", left = 151 / 180 },
		sky_event_end = { event = GOLDEN, time = "0:19", left = 19 / 180, urgent = true },
		sky_event_night = { event = LAVA, time = "1:04", left = 64 / 180 },
		sky_event_long = { event = { id = "RainbowSky", name = "Rainbow Sky", mutation = "Rainbow", color = Color3.fromRGB(255, 90, 200), boost = 4 }, time = "2:59", left = 179 / 180 },
		sky_event_dark = { event = { id = "Eclipse", name = "Eclipse", mutation = "Shadow", color = Color3.fromRGB(70, 50, 100), boost = 4 }, time = "1:40", left = 100 / 180 },
		sky_event_wide = { event = { id = "MeteorShower", name = "Meteor Shower", mutation = "Cosmic", color = Color3.fromRGB(150, 90, 255), boost = 4 }, time = "2:08", left = 128 / 180 },
		sky_next = { next = LAVA, time = "4:12" },
		sky_next_long = { next = GOLDEN, time = "12:48" },
	}
	local smashStates = { smash = true, smash_warn = true, smash_boost = true, smash_max = true, smash_soon = true, smash_deepest = true, smash_opened = true }
	-- round 27: the sky announcements come as the event starts, so the HUD's sky pill runs under them (Hud.coverGauge
	-- hides it; Check sees an overlap if it does not)
	for name, event in SKY_STARTS do
		skyStates[name] = { event = event, time = "3:00", left = 1 }
	end
	-- round 32: the biome picker: hud_digto* (the HUD with the DIG TO chip above DIG), biomes* (the DIG TO panel)
	local pickChips = d.data.biomePick.chips
	local pickPanels = d.data.biomePick.panels
	local onHud = pitState or revealState or which == "hud" or pickChips[which] ~= nil or which == "catch" or which == "catch_rare" or which == "toasts" or smashStates[which] == true or digStates[which] == true or (firstStates[which] == true and not guidePanels[which]) or loadingState or announceStates[which] == true or which == "hud_boost" or which == "hud_menu_open" or skyStates[which] ~= nil
	local panel = not onHud
	-- round 4: at the boulder the HUD switches to smash mode
	local atBoulder = smashStates[which] == true
	d.guis.smash.Enabled = atBoulder
	d.guis.codes.Enabled = which == "codes"
	-- the admin desk (round 31): adminState names every state
	local adminShow = adminState(which, d.data.admin)
	d.guis.admin.Enabled = adminShow ~= nil
	if adminShow then
		d.admin.open()
		d.admin.set(adminShow)
	end
	d.hud.setMode(if atBoulder then "smash" elseif digging then "dive" else "hub", true)
	-- round 20: the dig bar states put DIG in its compact place (setStrike); every other state has the big DIG
	d.hud.setStrike(DIG_HEIGHTS[which] ~= nil, true)
	d.hud.setAction(if (atBoulder and which ~= "smash_warn") or which == "dive_auto" then "stop" elseif which == "smash_warn" then "keep" elseif which == "den" then "coax" elseif which == "ring" or which == "ring_now" or which == "first_coax" then "tap" else "dig")
	-- round 12: the HUD with a running luck boost (the luck chip shows the boosted luck, the pill the time left)
	if which == "hud_boost" then
		local h = table.clone(d.data.hud)
		h.luck = h.luck * 2
		h.luckBoost = "12:34"
		h.luckBoostTag = "x2" -- round 23: Lucky Boost
		d.hud.set(h)
	elseif skyStates[which] then
		local h = table.clone(d.data.hud)
		h.sky = skyStates[which]
		d.hud.set(h)
	elseif GUIDE_HUD[which] then
		-- round 29: a new player's numbers (first biome, no badges: nothing waits to be bought or claimed)
		local h = table.clone(d.data.hud)
		for k, v in GUIDE_HUD[which] do
			h[k] = v
		end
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
	-- round 25 (D3): Den.RareCatch, a rare catch with its luck tag; since Max's real odds (2026-12-07) the odds are the
	-- animal's own 1 in N from the final table (nothing past 1 in 10M), tags at 1K / 10K / 100K / 1M
	local item = if which == "announce_epic" then { kind = "find", player = "Mia_digs", animal = { id = "GoldenHamster", name = "Golden Hamster", rarity = "Epic" }, oneIn = "1 in 800" } -- round 26: "found an"
		elseif which == "announce_rare" then { kind = "find", player = "xX_DiggerKing_Xx", animal = { id = "AlbinoCrocodile", name = "Titan Rainbow Albino Crocodile", rarity = "Mythic" }, oneIn = "1 in 35K", tag = "SUPER LUCKY!", tagLevel = 2 }
		elseif which == "announce_divine" then { kind = "find", player = "BunnyBoss2015", animal = { id = "DawnDragon", name = "Golden Dawn Dragon", rarity = "Divine" }, oneIn = "1 in 1.5M", tag = "IMPOSSIBLE!", tagLevel = 4 }
		elseif which == "announce_insane" then { kind = "find", player = "Pip", animal = { id = "Thunderbird", name = "Huge Shadow Thunderbird", rarity = "Secret" }, oneIn = "1 in 200K", tag = "INSANE!", tagLevel = 3 }
		elseif which == "announce_find" then { kind = "find", player = "BunnyBoss2015", animal = { id = "Phoenix", name = "Phoenix", rarity = "Secret" }, oneIn = "1 in 65K" }
		elseif which == "announce_secret" then { kind = "find", player = "xX_DiggerKing_Xx", animal = { id = "CoreDragon", name = "Core Dragon", rarity = "Secret" }, oneIn = "1 in 120K" }
		elseif which == "announce_break" then { kind = "breakthrough", player = "Pip", biome = { name = Theme.Biomes[4].name, chip = Theme.Biomes[4].chip }, depth = "1,240 m" }
		elseif which == "announce_rush" then { kind = "rush", biome = { name = Theme.Biomes[2].name, chip = Theme.Biomes[2].chip }, lasts = "3 min" }
		elseif SKY_STARTS[which] then { kind = "sky", event = SKY_STARTS[which], lasts = "3 min" } -- round 27
		else nil
	d.announce.show(item)
	d.hud.coverGauge(item ~= nil)
	-- round 29: DIG alone, then the coins too (they pop in after the first catch); the later steps show all but the daily
	-- gift (nothing offered while the guide runs)
	local laterSteps = { full_sell = true, open_animals = true, buy_spots = true, stand_go = true, stand_sell = true }
	d.hud.setOnly(if which == "first_spawn" or which == "first_coax" or which == "first_dig" then { "Dig" } elseif which == "dig_again" then { "Dig", "Stats" } elseif which == "first_go" or which == "first_behind" then {} elseif laterSteps[which] then { "Stats", "Menu", "Depth", "Sky", "Odds", "Gear", "Animals", "Dig" } else nil)
	-- round 15: the DIG button pops up at the pit; the dig bar charges with only DIG on the HUD
	do
		local Motion = d.mods.Motion
		Motion.freeze(true)
		if d.digCharge.root.Visible then
			d.digCharge.hide()
		end
		d.guis.digCharge.Enabled = DIG_HEIGHTS[which] ~= nil
		-- round 32: the DIG TO chip shows with the big DIG; mouse screens show DIG only at the pit, so there the chip
		-- states stand at the pit
		d.hud.setDigNear(if which == "pit_away" then false elseif pitState or (pickChips[which] ~= nil and not touch) then true else nil)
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
			-- round 29: the guide's first throw shows no snack bar (no Robux slot while the guide runs; the bar draws larger)
			d.digCharge.setSnacks(if FIRST_THROW[which] then nil else BARS[which] or { snacks = { sn("Berries", 3) }, rainbow = rainbow(0) })
			task.wait(0.05)
			Preview.relayout()
			d.digCharge.start(digBarOpts(d, FIRST_THROW[which] ~= nil))
			-- round 30: the guided first throw runs on after the hand has come in (the guide's steps below)
			if not FIRST_THROW[which] then
				Preview.advance(Motion, Motion.now() + DIG_BAR.startDelay + d.digCharge.timeFor(h))
			end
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
	guide.clear() -- round 30: everything off at once (no exits between the preview's states)
	d.hud.setGuideFocus(false)
	local keyText = d.hud.keys.Dig:FindFirstChild("Text")
	if keyText and keyText:IsA("TextLabel") then
		keyText.Text = if variant == "first_dig_gamepad" then "X" else "E"
	end
	-- round 29: the line drops under any HUD part in its way (the coins card at the top right on phones)
	local topParts = {}
	for name, frame in d.hud.clusters do
		if name ~= "Dig" then
			table.insert(topParts, frame)
		end
	end
	guide.avoid(topParts)
	local touchScreen = d.kind == "phone" or d.kind == "tablet"
	-- 2026-12-18: the coach card (Max's "Build it" on the first-minute sample): the coach_ states draw their step with
	-- the step, the guide and one short reason; the others keep the plain strip
	local function coach(step: number, why: string): any
		-- 2026-12-18 phone check: two cards, not three. On the first throw a card at the top covered the top of the dig
		-- bar (the spot it told players to stop at) and found no room beside it on phones, so that step keeps no line:
		-- the bar's own TAP AT THE TOP! and the hand teach it (as in round 30)
		return if string.sub(variant, 1, 6) == "coach_" then { step = step, of = 2, why = why } else nil
	end
	if which == "first_dig" then
		-- round 29, the throw loop's first DIG: in the pit, DIG has popped up; the hand points on every device. Round 30:
		-- on keyboards the hand taps DIG's E chip, which dips (DIG itself never fakes a press); on a gamepad there is no
		-- glove (a glove means touch): the halo and the ring keep the beat on the X chip
		local gamepad = variant == "first_dig_gamepad"
		guide.say(if touchScreen then "Tap DIG!" elseif gamepad then "Press X to dig!" else "Press E to dig!", coach(2, "Dig down to find your first animal!"))
		local key = d.hud.keys.Dig
		if not touchScreen and key.Visible then
			guide.point(key, nil, { dip = not gamepad, hand = not gamepad, read = true, spot = d.hud.buttons.Dig }) -- read: the glove keeps off the key's letter; spot: DIG lit round it
		else
			guide.point(d.hud.buttons.Dig)
		end
	elseif FIRST_THROW[which] then
		-- the dig bar is up: its own words are the line (round 30: "TAP AT THE TOP!"). Round 30: the hand taps DIG in the
		-- bar's time, touching it as the marker passes the top (Theme.Motion.guide.contactH), and keeps off the bar. It
		-- comes in while the tube rises; then the frozen clock runs on to the state's moment
		local Motion = d.mods.Motion
		guide.keep({ d.digCharge.root })
		-- 2026-12-18: coach_throw shows that the coach cards leave this step alone (no line over the bar)
		-- round 30: no spotlight on the first throw (the dig bar has to stay bright too)
		guide.point(d.hud.buttons.Dig, "above", { beat = { clock = d.digCharge.elapsed, period = DIG_BAR.swing, contact = d.digCharge.timeFor(d.mods.Theme.Motion.guide.contactH) }, dim = false })
		Preview.throwAt(FIRST_THROW[which])
		if which == "first_throw_early" then
			-- a tap far too early: NOT YET!, the bar keeps swinging (Max's call 1), 0.15 s into its wobble
			d.digCharge.press()
			Preview.advance(Motion, Motion.now() + 0.15)
		end
	elseif which == "dig_again" then
		-- throws 2 and 3, after the bank banner
		-- short on touch: "TAP DIG AGAIN!" touched the coins card on phones and dropped to mid-screen
		guide.say(if touchScreen then "Dig again!" else "Press E to dig again!")
		guide.pips(1, 3) -- round 30: throws 1 to 3, one done
		local key = d.hud.keys.Dig
		if not touchScreen and key.Visible then
			guide.point(key, nil, { dip = true, read = true, spot = d.hud.buttons.Dig })
		else
			guide.point(d.hud.buttons.Dig)
		end
	elseif which == "open_animals" then
		guide.say(if touchScreen then "Tap MY ANIMALS!" else "Click MY ANIMALS!")
		guide.point(d.hud.buttons.Animals, nil, { spot = d.hud.buttons.Animals.Parent:FindFirstChild("Label") :: GuiObject? }) -- round 30: the spotlight lights its caption too
		d.hud.setGuideFocus(true) -- round 30: the big DIG stops hopping while the hand is on MY ANIMALS
	elseif which == "stand_go" then
		-- a sell stand in view (the preview's hub: Station10_Sell3; Sell1 stood behind the coins card), over its roof
		local stations = workspace:FindFirstChild("World") and workspace.World:FindFirstChild("Surface") and workspace.World.Surface:FindFirstChild("Stations")
		local stand = stations and stations:FindFirstChild("Station10_Sell3")
		d.hud.setGuideFocus(true)
		if variant ~= "guide_end" then
			guide.say("Sell at the stand!")
			guide.beacon((if stand and stand:IsA("Model") then stand:GetPivot().Position else Vector3.new(-92, 0, -25)) + Vector3.new(0, 8, 0), false)
		end
	elseif which == "first_spawn" then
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
		guide.say("Jump in the pit!", coach(1, "Your first dig starts down there.")) -- round 29 (round 7: "Go to the dig spot!" / "This way to dig!")
		guide.beacon(target, false)
	end
	if loadingState then
		-- 2026-12-18: the rebuilt loading screen: digging (64%), ready for a new player, ready for a returning one with
		-- the longest display name Roblox allows (20 letters)
		local tips = d.mods.Loading.TIPS
		if which == "loading" then
			d.loading.set({ progress = 0.64, tip = tips[1], done = false })
		elseif which == "loading_back" then
			d.loading.set({ progress = 1, tip = tips[3], done = true, name = "Bartholomew_TheGreat", returning = true })
		else
			d.loading.set({ progress = 1, done = true, name = "soes" })
		end
		-- the picture is not uploaded yet: the preview shows a local copy (rbxasset://, installed in Studio's content
		-- folder for the check and removed after), when one is set
		local backdrop = d.loading.root:FindFirstChild("Backdrop", true)
		if backdrop and G.GuiDraftBackdrop then
			(backdrop :: ImageLabel).Image = G.GuiDraftBackdrop
		end
	end
	d.guis.dive.Enabled = digStates[which] == true
	d.guis.summary.Enabled = which == "summary" or which == "summary_empty"
	-- round 6: the workshop, the sell stand and the plot-full choice
	d.guis.upgrades.Enabled = which == "upgrades" or which == "upgrades_max"
	d.guis.sell.Enabled = which == "sell" or which == "sell_confirm" or which == "sell_long" or which == "stand_sell"
	d.guis.plotFull.Enabled = which == "plotfull" or which == "plotfull_hurry" or which == "plotfull_long"
	-- round 20, phase 2: MY ANIMALS
	local animalStates = { buy_spots = "guideAnimals", my_animals = "myAnimals", my_animals_full = "myAnimalsFull", my_animals_empty = "myAnimalsEmpty", my_animals_long = "myAnimalsLong" }
	d.guis.myAnimals.Enabled = animalStates[which] ~= nil
	-- round 32: the biome picker
	d.guis.biomeChip.Enabled = pickChips[which] ~= nil
	if pickChips[which] then
		d.biomeChip.show(true)
		d.biomeChip.set(pickChips[which])
	end
	d.guis.biomePick.Enabled = pickPanels[which] ~= nil
	if pickPanels[which] then
		d.biomePick.set(pickPanels[which])
	end
	-- round 22: BACKPACK FULL
	local fullStates = { full_sell = "guideFull", backpack_full = "backpackFull", backpack_full_long = "backpackFullLong", backpack_full_max = "backpackFullMax", backpack_full_titan = "backpackFullTitan" }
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
	elseif which == "sell" or which == "sell_confirm" or which == "sell_long" or which == "stand_sell" then
		d.sell.set(if which == "sell_confirm" then d.data.sellConfirm elseif which == "sell_long" then d.data.sellLong elseif which == "stand_sell" then d.data.guideSell else d.data.sell)
	elseif which == "plotfull" or which == "plotfull_hurry" or which == "plotfull_long" then
		local s = table.clone(if which == "plotfull_long" then d.data.plotFullLong else d.data.plotFull)
		if which == "plotfull_hurry" then
			s.secondsLeft = 7
		end
		d.plotFull.set(s)
	end
	-- round 29: the guide's steps on a panel point at the panel's button once it is built. No line: on phones the
	-- panel fills the screen and the line covered its words (BACKPACK FULL's text and WEAKEST tag); the panel's title
	-- and the button's own words are the line, as the dig bar's TAP TO DIG! is on the first throw
	if which == "full_sell" then
		if variant == "stand_close" then
			-- round 30 (Max's call 2, "Hand points at X"): BACKPACK FULL came up again during the stand lesson: the hand
			-- points at its X; once it is shut, SELL AT THE STAND! and the beacon come back (stand_go)
			guide.point(d.backpackFull.closeButton)
		else
			guide.point(d.backpackFull.sellButton(), "above") -- from above: between PLOT and BACKPACK, off the animal's card
		end
	elseif which == "buy_spots" then
		if variant == "equip_best" or variant == "equip_best_done" then
			-- round 30 (Max's call 3, "Yes, add the step"): after +3 SPOTS, 3 empty spots; no line, the hand on EQUIP BEST
			d.myAnimals.set(d.data.guideAnimalsSpots)
			guide.point(d.myAnimals.equipButton, "above")
		else
			guide.point(d.myAnimals.spotButton, "above") -- from above: over a card's words, off the TAKE IN buttons
		end
	elseif which == "stand_sell" then
		guide.point(d.sell.sellButton)
	end
	-- round 30: the hand taps on Motion's clock, which the preview freezes: run it on to just after its first touch (its
	-- entrance, then one approach), the moment the first throw shows too
	if not FIRST_THROW[which] and guide.debug().target ~= nil then
		local Motion = d.mods.Motion
		Preview.advance(Motion, Motion.now() + Motion.Tokens.pop[1] + d.mods.Theme.Motion.guide.approach + 0.06)
	end
	-- round 30, phase B: a step's done stamp (0.12 s into it on the line; the panel's check while it is held), and the
	-- closing line after the stand sale (its pinch of dirt in the air)
	if variant == "step_done" or variant == "equip_best_done" then
		local Motion = d.mods.Motion
		guide.done()
		Preview.advance(Motion, Motion.now() + (if variant == "step_done" then 0.12 else 0.3))
	elseif variant == "guide_end" then
		local Motion = d.mods.Motion
		guide.done({ text = "You've got it! Keep digging!" })
		Preview.advance(Motion, Motion.now() + 0.3)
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
		-- round 24: the training ladder. smash_boost owns x4 (the next step is x8), smash_max owns the cap
		local r = table.clone(d.data.reach)
		if which == "smash_boost" then
			s.multiplier = 4
			r.offer = { multiplier = 8, robux = 59 }
		elseif which == "smash_max" then
			s.multiplier = 64
			r.offer, r.cap = nil, 64
		elseif which == "smash_soon" then
			r.offer = { multiplier = 2 }
		elseif which == "smash_deepest" then
			r.here = { name = "Void Isles 3", color = Color3.fromRGB(155, 72, 214) }
			r.reach, r.progress, r.next, r.beyond = "2,480 m", 1, nil, nil
		end
		d.smash.set(s)
		d.reach.set(r)
		if which == "smash_opened" then
			d.reach.opened("Crystal Falls 3")
		end
	end
	-- touch screens hide the HUD under a panel (vault rule for phones; on the iPad capture the
	-- HUD peeking out behind the index's tabs looked busy, so tablets too); desktop keeps it
	d.guis.hud.Enabled = not (panel and touch)
	d.guis.hudTop.Enabled = d.guis.hud.Enabled
	-- round 22c: boosts_rainbow, the SHOP opened from the snack bar's BUY, on the rainbow snack's card
	-- round 23: boosts_full (Lucky Boost's bank full) and boosts_soon (no Roblox price yet)
	local boostTab = which == "boosts" or which == "boosts_active" or which == "boosts_max" or which == "boosts_restricted" or which == "boosts_rainbow" or which == "boosts_full" or which == "boosts_soon" or string.sub(which, 1, 15) == "boosts_training" or which == "boosts_packs" or which == "boosts_soldout"
	-- round 20: two shops: the SHOVEL SHOP (shovels, boulders) and the Robux SHOP (boosts, and "passes")
	local coinsTab = which == "coins" or which == "coins_soon" -- round 24
	local robuxTab = boostTab or coinsTab or which == "passes"
	-- round 28: the SHOP on its CODES tab (Codes in the shop): shop_codes, shop_codes_ok, shop_codes_bad, shop_codes_new
	local codesTab = d.data.shopCodes ~= nil and d.data.shopCodes[which] ~= nil
	robuxTab = robuxTab or codesTab
	d.guis.shop.Enabled = which == "shop" or which == "shop_late" or which == "boulders"
	d.guis.robuxShop.Enabled = robuxTab
	d.guis.journal.Enabled = which == "journal" or which == "journal_locked" or which == "journal_detail" or which == "journal_d3" or which == "journal_11" or which == "journal_11_locked" or which == "journal_xmas" or which == "journal_xmas_over" or which == "journal_xmas_card" or which == "journal_mutations" or which == "journal_mutations_none" or which == "journal_mutations_all" or which == "journal_rewards"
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
	-- round 28: settings (the list at its top), settings_low (QUALITY on LOW, music at 0, others' effects off; scrolled
	-- to the QUALITY row: QUALITY, CAMERA SHAKE and OTHERS' EFFECTS whole, the GRAPHICS sign just above, since the
	-- section is taller than the list; MUSIC at 0% is above, out of view) and settings_end (scrolled to the bottom:
	-- SERVER MESSAGES and the footer). Each state sets the full sample first, so no state keeps another's values or scroll.
	-- round 30: settings_flash, FLASHING EFFECTS switched off, scrolled to it
	local settingsState = which == "settings" or which == "settings_low" or which == "settings_end" or which == "settings_flash"
	d.guis.settings.Enabled = settingsState
	if settingsState then
		d.settings.set(d.data.settings)
		if which == "settings_low" then
			d.settings.set(d.data.settingsLow)
		elseif which == "settings_flash" then
			d.settings.set({ FlashingEffects = false })
		end
		-- a ScreenGui just turned on reports its size a frame later: lay out, let the list settle, then scroll from the
		-- rows' drawn places (Settings.jump measures each target's distance below the top row and sets the place again
		-- after the next Heartbeat); the last wait lets that second setting land before anything reads the scroll
		task.wait(0.05)
		Preview.relayout()
		task.wait(0.05)
		d.settings.jump(if which == "settings_low" then "quality" elseif which == "settings_end" then "end" elseif which == "settings_flash" then "camera shake" else "top")
		task.wait(0.05)
	end
	d.guis.offline.Enabled = which == "offline"
	-- 2026-12-18: the line over the Roblox menu (Roblox draws the menu itself; here the line shows on the dimmed HUD)
	d.guis.leave.Enabled = which == "leave"
	if which == "leave" then
		d.leave.show()
	else
		d.leave.hide()
	end
	d.guis.rebirth.Enabled = which == "rebirth" or which == "rebirth_ready" or which == "rebirth_confirm" or which == "rebirth_bought" or which == "rebirth_bought_ready"
	d.guis.odds.Enabled = which == "odds" or which == "odds2" or which == "odds_boost" or which == "odds_d3" or which == "odds_d3_deep" or (d.data.oddsSky or {})[which] ~= nil -- round 27: the sky event states
	d.guis.catch.Enabled = which == "catch" or which == "catch_rare"
	d.guis.mutationChips.Enabled = which == "mutation_chips" -- round 27: the chips' test sheet
	if which == "mutation_chips" then
		task.wait(0.05) -- a ScreenGui just turned on reports its size a frame later; then the sheet takes its scale
		Preview.relayout()
	end
	if which == "catch" then
		d.catch.show(d.data.catch)
	elseif which == "catch_rare" then
		d.catch.show(d.data.catchRare)
	elseif which == "rebirth" or which == "rebirth_ready" or which == "rebirth_confirm" or which == "rebirth_bought" or which == "rebirth_bought_ready" then
		d.data.rebirth.coins = if which == "rebirth" then 62_400_000 elseif which == "rebirth_bought_ready" then 150_000_000 else 104_200_000
		-- round 26: 30M of the coins were bought (CoinsBought): 74.2M earned does not pay the 100M; 120M earned does
		d.data.rebirth.bought = if which == "rebirth_bought" or which == "rebirth_bought_ready" then 30_000_000 else nil
		d.data.rebirth.armed = which == "rebirth_confirm" -- round 13: the first tap asks for a second
		d.rebirth.set(d.data.rebirth)
	elseif d.data.oddsSky and d.data.oddsSky[which] then -- round 27: a sky event running: the odds_d3 sample with its event and boosted mutations
		local s = table.clone(d.data.odds)
		for k, v in d.data.oddsSky[which] :: { [string]: any } do
			s[k] = v
		end
		d.odds.set(s)
	elseif which == "odds_d3" or which == "odds_d3_deep" then -- round 25: the panel on the rarest-first rules
		local s = table.clone(d.data.odds)
		for k, v in (if which == "odds_d3" then d.data.oddsD3 else d.data.oddsD3Deep) :: { [string]: any } do
			s[k] = v
		end
		d.odds.set(s)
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
		shopState.tab = if which == "passes" then "PASSES" elseif coinsTab then "COINS" elseif boostTab then "BOOSTS" elseif which == "boulders" then "BOULDERS" else "SHOVELS"
		if codesTab then
			shopState.tab = "CODES" -- round 28
			shopState.codes = d.data.shopCodes[which]
		end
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
		-- round 24: the Rainbow Cake in packs and a limited animal over the boosts (a placeholder animal and stock);
		-- coins_soon: the coin packs before their Developer Products exist
		if which == "boosts_packs" or which == "boosts_soldout" then
			local list = table.clone(shopState.boosts)
			for i, b in list do
				if b.id == "RainbowCake" then
					local c = table.clone(b)
					c.packs = { { count = 1, label = "1 CAKE", robux = 49 }, { count = 3, label = "3 CAKES", robux = 129 }, { count = 10, label = "10 CAKES", robux = 399 } }
					list[i] = c
				end
			end
			local soldOut = which == "boosts_soldout"
			table.insert(list, { id = "LimitedPhoenix", kind = "limited", title = "PHOENIX", text = "One for each player. When all 500 are gone, it never comes back.", robux = 399, icon = "animal_Phoenix", swatch = "Red", rarity = "Mythic", effect = "+1.2K/s", stock = { left = if soldOut then 0 else 442, total = 500 }, state = if soldOut then "soldout" else "buy" })
			shopState.boosts = list
			shopState.focus = if soldOut then nil else "RainbowCake"
		elseif which == "coins_soon" then
			local list = table.clone(shopState.boosts)
			for i, b in list do
				if b.kind == "pack" then
					local c = table.clone(b)
					c.robux, c.state = nil, "soon"
					list[i] = c
				end
			end
			shopState.boosts = list
		end
		-- round 24: the training ladder's card on its next step (x8 after x4), at the cap, and with no Roblox price yet
		if string.sub(which, 1, 15) == "boosts_training" then
			shopState.focus = "Training"
			local list = table.clone(shopState.boosts)
			for i, b in list do
				if b.id == "Training" then
					local c = table.clone(b)
					if which == "boosts_training_mid" then
						c.robux, c.ladder = 59, { steps = b.ladder.steps, owned = 4 }
						c.text, c.effect = "All Dig Power from training, x8. Yours for good.", "+8 a smash now, +16 with it"
					elseif which == "boosts_training_max" then
						c.robux, c.state, c.ladder = nil, "max", { steps = b.ladder.steps, owned = 64 }
						c.text, c.effect = "All Dig Power from training, x64. Yours for good.", "+128 a smash. This is the top step."
					elseif which == "boosts_training_soon" then
						c.robux, c.state = nil, "soon"
					end
					list[i] = c
				end
			end
			shopState.boosts = list
		end
		if robuxTab then
			d.robuxShop.set(shopState)
		else
			d.shop.set(shopState)
		end
	elseif which == "journal_mutations" or which == "journal_mutations_none" or which == "journal_mutations_all" or which == "journal_rewards" then
		-- 2026-12-18: the MUTATIONS tab (the sample's own animals; none found; every one found, on every found animal) and
		-- the REWARDS tab's COMING SOON page
		local s = table.clone(d.data.journal)
		s.detail = false
		s.tab = if which == "journal_rewards" then "REWARDS" else "MUTATIONS"
		if which ~= "journal_mutations" and which ~= "journal_rewards" then
			local all = {}
			if which == "journal_mutations_all" then
				for _, m in s.mutations do
					all[m.id] = true
				end
			end
			local biomes = {}
			for i, b in s.biomes do
				local copy = table.clone(b)
				copy.animals = {}
				for k, animal in b.animals do
					local one = table.clone(animal)
					one.mutations = all
					copy.animals[k] = one
				end
				biomes[i] = copy
			end
			s.biomes = biomes
		end
		d.journal.set(s)
	elseif which == "journal" then
		d.data.journal.tab = nil
		d.data.journal.biome = 1
		d.data.journal.selected = "Fox"
		d.data.journal.detail = false
		d.journal.set(d.data.journal)
	elseif which == "journal_d3" then -- round 25: Divine and Celestial cards (two sample animals added to biome 1)
		local s = table.clone(d.data.journal)
		s.biomes = table.clone(s.biomes)
		local b1 = table.clone(s.biomes[1])
		b1.animals = table.clone(b1.animals)
		table.insert(b1.animals, { id = "StarWhale", name = "Star Whale", rarity = "Divine", found = true, caught = 1, base = "1 in 600K", income = "+2.1M/s", best = "Golden", note = "A sample for the look.", mutations = {} })
		table.insert(b1.animals, { id = "AbyssElder", name = "Abyss Elder", rarity = "Celestial", found = false, base = "1 in 4M" })
		s.biomes[1] = b1
		s.biome = 1
		s.selected = "Fox"
		s.detail = false
		d.journal.set(s)
	elseif which == "journal_11" or which == "journal_11_locked" then -- round 26: 11 animals in a biome (the roster's size): a third row
		local s = table.clone(d.data.journal)
		s.biomes = table.clone(s.biomes)
		local k = if which == "journal_11" then 1 else 3
		local bk = table.clone(s.biomes[k])
		bk.animals = table.clone(bk.animals)
		for _, x in { { "Bee", "Bee", "Uncommon", true, "1 in 6" }, { "OrigamiChick", "Origami Chick", "Uncommon", true, "1 in 10" }, { "Hummingbird", "Hummingbird", "Rare", false, "1 in 50" }, { "PetalKoi", "Petal Koi", "Rare", true, "1 in 90" }, { "Shiba", "Shiba", "Rare", false, "1 in 200" }, { "Panda", "Panda", "Epic", true, "1 in 500" }, { "Kitsune", "Kitsune", "Epic", false, "1 in 2,000" } } do
			if #bk.animals < 11 then
				local found = k == 1 and x[4]
				table.insert(bk.animals, { id = x[1], name = x[2], rarity = x[3], found = found, caught = if found then 1 else nil, base = x[5], income = "+1/s", best = "-", note = "A sample to fill the biome.", mutations = {} })
			end
		end
		s.biomes[k] = bk
		s.biome = k
		s.selected = "Fox"
		s.detail = false
		d.journal.set(s)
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
	elseif which == "journal_xmas" or which == "journal_xmas_over" or which == "journal_xmas_card" then
		-- Christmas 2026 (2026-12-18): the season block over the biomes, live with two found, over with one, and the
		-- card of one not found yet
		local s = table.clone(d.data.journal)
		local live = which ~= "journal_xmas_over"
		local function a(id: string, name: string, rarity: string, found: boolean, base: string): { [string]: any }
			return { id = id, name = name, rarity = rarity, found = found, caught = if found then 1 else nil, base = base, income = if found then "+48/s" else nil, best = if found then "Normal" else nil, mutations = {} }
		end
		s.season = { id = "Christmas2026", name = "Christmas 2026", live = live, ends = if live then "Until Jan 6" else nil, animals = {
			a("FrostFox", "Frost Fox", "Uncommon", true, "1 in 20"),
			a("JingleReindeer", "Jingle Reindeer", "Rare", live, "1 in 150"),
			a("GingerbreadBear", "Gingerbread Bear", "Epic", false, "1 in 1K"),
			a("CandyCaneSerpent", "Candy Cane Serpent", "Legendary", false, "1 in 10K"),
		} }
		s.found += if live then 2 else 1
		s.total += 4
		s.biome = 0
		s.selected = if which == "journal_xmas_card" then "CandyCaneSerpent" else ""
		s.detail = which == "journal_xmas_card"
		d.journal.set(s)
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

-- round 30: the guided first throw's strip. Runs the frozen clock on until the dig bar's marker has swung `t` seconds,
-- forward only (seeking back breaks the bar's max-digging climb); press = true then presses there, as a player copying
-- the hand would, and the hand leaves (the game's guide stops pointing on the press)
function Preview.throwAt(t: number, press: boolean?): string
	local d = G.GuiDraft
	local Motion = d.mods.Motion
	local e = d.digCharge.elapsed()
	if e == nil then
		return "the dig bar is not charging"
	end
	if t > e then
		advance(Motion, Motion.now() + (t - e))
	end
	if press then
		-- the time it is really pressed at (the clock only moves forward, so it can be later than t)
		local at = d.digCharge.elapsed() or t
		local r = d.digCharge.press()
		if r then
			d.guide.point(nil)
		end
		return `pressed at {string.format("%.2f", at)}: {if r then r.zone.id else "not counted"}`
	end
	return `bar at {string.format("%.2f", d.digCharge.elapsed() or -1)}`
end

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
		-- round 23: the free Lucky Boost every 200 throws (GameConfig.LuckyHour.freeEveryThrows); after TAP TO CONTINUE the
		-- clover flies to the HUD's luck chip, which turns gold with the time left
		local d = G.GuiDraft
		return {
			headline = "FREE LUCKY BOOST!",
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
	for _, name in { "DraftHud", "DraftHudTop", "DraftJournal", "DraftShop", "DraftRobuxShop", "DraftCatch", "DraftSettings", "DraftOffline", "DraftLeave", "DraftRebirth", "DraftOdds", "DraftSnacks", "DraftDaily", "DraftToasts", "DraftSmash", "DraftCodes", "DraftDive", "DraftSummary", "DraftUpgrades", "DraftSell", "DraftPlotFull", "DraftMyAnimals", "DraftBackpackFull", "DraftDrop", "DraftDropLines", "DraftAdvent", "DraftGuide", "DraftLoading", "DraftAnnounce", "DraftRebirthDone", "DraftQuests", "DraftReveal", "DraftDigCharge", "DraftDigWipe", "DraftBiomeBanner", "DraftGhosts", "DraftMutationChips", "StrokeTest" } do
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
