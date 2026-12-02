--!strict
-- Dig for Animals: GameConfig
-- Install: ReplicatedStorage/Game/GameConfig (ModuleScript)
--
-- The ONE module Max tunes. Every tunable number in the game lives here and
-- nowhere else. It is display-safe and replicated: the client reads it to draw
-- UI, the server reads its OWN copy to decide outcomes, so editing the client
-- copy changes nothing.
--
-- EVERY NUMBER BELOW IS A PLACEHOLDER for Max to tune. Prices and speeds were
-- set against the economy simulation (ServerStorage.Dev.EconomySim, Studio
-- only) so that the targets in the brief are roughly met; they are not final.
-- Phase 2 content: all seven layers and 29 animals, mutations and sizes,
-- 24 shovels, 7 lanterns, 6 cages, 8 burrow-room steps, 7 snacks, Boulder
-- Smash, rebirth and offline earnings.
-- Decision Q18 (Max, 2026-11-26): depth comes ONLY from training (Dig Power
-- opens layers) and shovels give ONLY luck. Boulder Smash auto-smashes until
-- Stop, and 12 coin-bought boulders set the Dig Power per smash.
-- Status: run in Studio (2026-11-26: Q18, auto-smash, boulder ladder). Numbers are placeholders for Max to tune.

local GameConfig = {}

---------------------------------------------------------------------------
-- Data and library
---------------------------------------------------------------------------

GameConfig.Data = {
	storeName = "DigForAnimals_PlayerData_v1", -- never rename after launch
	schemaVersion = 1,
}

GameConfig.Currency = {
	-- Decision Q6 (2026-11-25): no coin packs, so Coins cannot be bought with
	-- Robux in any way and stay paid = false.
	Coins = { start = 0, paid = false, leaderstat = true },
}

-- Luck L = shovel luck x the dive's snack luck x any timed boost, capped at `cap`
-- (EggHatch.GetEffectiveLuck), and applied to the den odds by DenTables.finals.
-- The roll, the Odds panel and the shop preview all use that one function.
--   ranked        an outcome marked lucky at rank r of n gets weight x L^(((r-1)/(n-1))^spread),
--                 so each layer's rarest animal is exactly L times as likely; outcomes not marked
--                 lucky share the rest in proportion to their weights and together never fall
--                 below lowestFloor. Past that point (about x9 with today's layer tables) every lucky
--                 outcome is scaled down together, so the rarest animal gains less than L times.
--                 false = the library rule (every lucky tier x L, renormalised).
--   boostRoom     the best coin luck (top shovel x top snack) times this must fit under cap, so
--                 a future boost is never wasted on a top player.
--   revealFromRank  rolled animals of this rarity rank or rarer show "1 in N" on the reveal card; 0 = never.
GameConfig.Luck = {
	-- One cap for roll and display. x32 = the best shovel (x10) x the best snack (x1.6) x boostRoom (x2): Max's
	-- choice on 2026-12-02, when the shovels went from x2.5 to x10 (the cap was 8 before).
	cap = 32,
	ranked = true,
	spread = 1,
	lowestFloor = 0.15,
	boostRoom = 2,
	revealFromRank = 3,
}

GameConfig.Limits = {
	-- Hard ceiling on animals a profile can hold (largest burrow plus a full
	-- cage waiting to be banked).
	maxAnimalsOwned = 150, -- largest burrow (Burrow.maxRooms * animalsPerRoom) plus a full cage
	-- The LihFolk Currency module's default ceiling for one balance.
	currencyCeiling = 1e15,
}

---------------------------------------------------------------------------
-- Rarities (ascending). `lucky` = luck multiplies this tier's weight.
---------------------------------------------------------------------------

GameConfig.RarityOrder = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret" }

GameConfig.Rarities = {
	Common = { color = { 190, 190, 190 }, lucky = false },
	Uncommon = { color = { 96, 200, 96 }, lucky = true },
	Rare = { color = { 80, 150, 240 }, lucky = true },
	Epic = { color = { 170, 100, 240 }, lucky = true },
	Legendary = { color = { 250, 180, 50 }, lucky = true },
	Mythic = { color = { 240, 70, 90 }, lucky = true },
	Secret = { color = { 30, 30, 30 }, lucky = true },
}

---------------------------------------------------------------------------
-- Economy knobs. Animal numbers are DERIVED from these:
--   income       = layerIncome[layer] * rarityIncome[rarity]     coins per second
--   releaseCoins = income * releaseCoinsPerIncome
---------------------------------------------------------------------------

GameConfig.Economy = {
	layerIncome = { 1, 5, 22, 90, 360, 1400, 5500 }, -- one per layer, top first
	rarityIncome = { Common = 1, Uncommon = 3, Rare = 8, Epic = 25, Legendary = 80, Mythic = 300, Secret = 1200 },
	releaseCoinsPerIncome = 10,
	traitIncomeCap = 20, -- mutation x size can multiply income by at most this much
}

---------------------------------------------------------------------------
-- Animals: { id, name, layer index, rarity, placeholder colour }. Names are ours.
-- Four per layer, five in the Magma Core: 29 in all (brief section 3).
---------------------------------------------------------------------------

local ANIMAL_ROWS: { { any } } = {
	-- 1 Grass Roots
	{ "Bunny", "Bunny", 1, "Common", { 235, 225, 215 } },
	{ "Mole", "Mole", 1, "Uncommon", { 90, 75, 70 } },
	{ "Hedgehog", "Hedgehog", 1, "Rare", { 150, 115, 85 } },
	{ "GoldenHamster", "Golden Hamster", 1, "Epic", { 240, 180, 60 } },
	-- 2 Clay Burrows
	{ "Meerkat", "Meerkat", 2, "Common", { 200, 165, 120 } },
	{ "Fox", "Fox", 2, "Uncommon", { 225, 110, 50 } },
	{ "Armadillo", "Armadillo", 2, "Rare", { 160, 150, 140 } },
	{ "HoneyBadger", "Honey Badger", 2, "Epic", { 60, 60, 65 } },
	-- 3 Stone Caves
	{ "Bat", "Bat", 3, "Common", { 70, 60, 80 } },
	{ "Raccoon", "Raccoon", 3, "Uncommon", { 120, 120, 125 } },
	{ "Pangolin", "Pangolin", 3, "Rare", { 170, 130, 90 } },
	{ "CaveBear", "Cave Bear", 3, "Epic", { 110, 80, 60 } },
	-- 4 Hidden Lake
	{ "CaveFrog", "Cave Frog", 4, "Common", { 120, 200, 140 } },
	{ "Axolotl", "Axolotl", 4, "Uncommon", { 250, 170, 200 } },
	{ "Platypus", "Platypus", 4, "Rare", { 140, 100, 70 } },
	{ "AlbinoCrocodile", "Albino Crocodile", 4, "Legendary", { 240, 235, 225 } },
	-- 5 Crystal Caverns
	{ "QuartzLizard", "Quartz Lizard", 5, "Common", { 220, 220, 240 } },
	{ "GemTortoise", "Gem Tortoise", 5, "Uncommon", { 80, 190, 170 } },
	{ "CrystalDeer", "Crystal Deer", 5, "Rare", { 180, 140, 240 } },
	{ "DiamondRhino", "Diamond Rhino", 5, "Legendary", { 170, 230, 250 } },
	-- 6 Dino Valley
	{ "Raptor", "Raptor", 6, "Common", { 120, 150, 80 } },
	{ "Stegosaurus", "Stegosaurus", 6, "Uncommon", { 100, 140, 120 } },
	{ "Triceratops", "Triceratops", 6, "Rare", { 170, 120, 80 } },
	{ "TRex", "T-Rex", 6, "Legendary", { 90, 110, 60 } },
	-- 7 Magma Core
	{ "LavaSalamander", "Lava Salamander", 7, "Common", { 230, 90, 40 } },
	{ "EmberFox", "Ember Fox", 7, "Uncommon", { 250, 140, 50 } },
	{ "MagmaBear", "Magma Bear", 7, "Rare", { 120, 40, 30 } },
	{ "Phoenix", "Phoenix", 7, "Mythic", { 255, 120, 60 } },
	{ "CoreDragon", "Core Dragon", 7, "Secret", { 40, 20, 30 } },
}

GameConfig.Animals = {} :: { [string]: any }
for _, row in ANIMAL_ROWS do
	local income = GameConfig.Economy.layerIncome[row[3]] * GameConfig.Economy.rarityIncome[row[4]]
	GameConfig.Animals[row[1]] = {
		name = row[2],
		layer = row[3],
		rarity = row[4],
		color = row[5],
		income = income,
		releaseCoins = income * GameConfig.Economy.releaseCoinsPerIncome,
	}
end

---------------------------------------------------------------------------
-- Layers, top first. Depth is in METRES, the game's number. On the cliff every
-- layer is drawn the same height (Map.layerStuds), decision Q3.
--   powerRequired  the Dig Power that opens this layer. Only Boulder Smash
--                  raises Dig Power (decision Q18). Layer 1 is 0; each next
--                  one is higher. Nothing else opens a layer.
--   swings      swings from the layer's top to its floor. No gear, snack,
--               rebirth or Dig Power term: every layer takes the same time.
--   denSpacing  average metres between dens: about 12 per layer, one every
--               ~2.5 s of digging.
--   tiers       rarity tiers and the animals in them (weights sum to 100)
-- DigMath.validateLayers refuses any layer the starter lantern could not dig
-- through while skipping every den, so a better lantern, a bigger cage or
-- more time never lets anyone dig deeper.
---------------------------------------------------------------------------

local function tiers(rows: { { any } }): { any }
	local out = {}
	for _, row in rows do
		table.insert(out, { rarity = row[1], weight = row[2], animals = { { id = row[3], weight = 1 } } })
	end
	return out
end

GameConfig.Layers = {
	{
		id = "GrassRoots", name = "Grass Roots", from = 0, to = 25, color = { 120, 85, 55 }, powerRequired = 0, swings = 125, denSpacing = 2,
		tiers = tiers({ { "Common", 70, "Bunny" }, { "Uncommon", 22, "Mole" }, { "Rare", 7, "Hedgehog" }, { "Epic", 1, "GoldenHamster" } }),
	},
	{
		id = "ClayBurrows", name = "Clay Burrows", from = 25, to = 75, color = { 215, 125, 60 }, powerRequired = 100, swings = 125, denSpacing = 4,
		tiers = tiers({ { "Common", 70, "Meerkat" }, { "Uncommon", 22, "Fox" }, { "Rare", 7, "Armadillo" }, { "Epic", 1, "HoneyBadger" } }),
	},
	{
		id = "StoneCaves", name = "Stone Caves", from = 75, to = 150, color = { 130, 135, 140 }, powerRequired = 500, swings = 125, denSpacing = 6,
		tiers = tiers({ { "Common", 70, "Bat" }, { "Uncommon", 22, "Raccoon" }, { "Rare", 7, "Pangolin" }, { "Epic", 1, "CaveBear" } }),
	},
	{
		id = "HiddenLake", name = "Hidden Lake", from = 150, to = 300, color = { 60, 130, 210 }, powerRequired = 2500, swings = 125, denSpacing = 12,
		tiers = tiers({ { "Common", 70, "CaveFrog" }, { "Uncommon", 22, "Axolotl" }, { "Rare", 7.5, "Platypus" }, { "Legendary", 0.5, "AlbinoCrocodile" } }),
	},
	{
		id = "CrystalCaverns", name = "Crystal Caverns", from = 300, to = 500, color = { 150, 90, 210 }, powerRequired = 10000, swings = 125, denSpacing = 16,
		tiers = tiers({ { "Common", 70, "QuartzLizard" }, { "Uncommon", 22, "GemTortoise" }, { "Rare", 7.5, "CrystalDeer" }, { "Legendary", 0.5, "DiamondRhino" } }),
	},
	{
		id = "DinoValley", name = "Dino Valley", from = 500, to = 800, color = { 60, 150, 80 }, powerRequired = 30000, swings = 125, denSpacing = 25,
		tiers = tiers({ { "Common", 70, "Raptor" }, { "Uncommon", 22, "Stegosaurus" }, { "Rare", 7.5, "Triceratops" }, { "Legendary", 0.5, "TRex" } }),
	},
	-- Decision Q7: the Magma Core runs 800-1,200 m and ends in a floor.
	{
		id = "MagmaCore", name = "Magma Core", from = 800, to = 1200, color = { 230, 80, 40 }, powerRequired = 90000, swings = 125, denSpacing = 33,
		tiers = tiers({ { "Common", 68, "LavaSalamander" }, { "Uncommon", 22, "EmberFox" }, { "Rare", 8.5, "MagmaBear" }, { "Mythic", 1.2, "Phoenix" }, { "Secret", 0.3, "CoreDragon" } }),
	},
}

---------------------------------------------------------------------------
-- Mutations and sizes: two more rolls for every den, each with its own odds
-- table (plain outcome first, weights sum to 100). `income` multiplies coins
-- per second; mutation x size is capped at Economy.traitIncomeCap.
-- Luck multiplies only outcomes marked lucky (Q18: shovel luck is for
-- rarity), so these odds never move. To let luck raise mutations and Big/Huge
-- sizes, set lucky = true on Muddy..Rainbow and on Big and Huge; None, Tiny
-- and Normal must stay false (the first outcome may never be lucky).
-- Mutations are colour/material swaps on the same model (brief section 5).
---------------------------------------------------------------------------

GameConfig.Mutations = {
	{ id = "None", name = "", weight = 88, income = 1, lucky = false },
	{ id = "Muddy", name = "Muddy", weight = 5, income = 1.5, lucky = false, color = { 110, 80, 50 } },
	{ id = "Frozen", name = "Frozen", weight = 3, income = 2, lucky = false, color = { 170, 220, 255 } },
	{ id = "Golden", name = "Golden", weight = 2, income = 3, lucky = false, color = { 255, 200, 40 } },
	{ id = "Neon", name = "Neon", weight = 1.2, income = 4, lucky = false, color = { 60, 255, 140 } },
	{ id = "Diamond", name = "Diamond", weight = 0.6, income = 6, lucky = false, color = { 190, 240, 255 } },
	{ id = "Rainbow", name = "Rainbow", weight = 0.2, income = 10, lucky = false, color = { 255, 90, 200 } },
}

GameConfig.Sizes = {
	{ id = "Tiny", name = "Tiny", weight = 15, income = 0.7, scale = 0.6, lucky = false },
	{ id = "Normal", name = "", weight = 70, income = 1, scale = 1, lucky = false },
	{ id = "Big", name = "Big", weight = 12, income = 1.5, scale = 1.4, lucky = false },
	{ id = "Huge", name = "Huge", weight = 3, income = 3, scale = 2, lucky = false },
}

---------------------------------------------------------------------------
-- Snacks: luck for one dive (decision Q5: one per dive, locked at the start;
-- "None" is the free baseline). A snack's luck multiplies the shovel's luck
-- under Luck.cap (one luck number, shown everywhere). It never guarantees
-- anything.
--   luck   1 for None; above 1 and rising along SnackOrder for the others
--   price  coins for ONE snack. paid = true only if Robux can buy this snack
--          directly or indirectly (none can: Coins are not sold, decision Q6).
---------------------------------------------------------------------------

GameConfig.SnackOrder = { "None", "Carrot", "Berries", "BugMix", "Fish", "Steak", "CrystalCandy", "GoldenTruffle" }

GameConfig.Snacks = {
	None = { name = "No snack", free = true, paid = false, price = 0, luck = 1 },
	Carrot = { name = "Carrot", paid = false, price = 40, luck = 1.1 },
	Berries = { name = "Berries", paid = false, price = 400, luck = 1.2 },
	BugMix = { name = "Bug Mix", paid = false, price = 3000, luck = 1.25 },
	Fish = { name = "Fish", paid = false, price = 20000, luck = 1.3 },
	Steak = { name = "Steak", paid = false, price = 150000, luck = 1.4 },
	CrystalCandy = { name = "Crystal Candy", paid = false, price = 1200000, luck = 1.5 },
	GoldenTruffle = { name = "Golden Truffle", paid = false, price = 10000000, luck = 1.6 },
}

GameConfig.SnackShop = {
	maxPerPurchase = 10, -- the shop sells 1 or up to this many at once
}

---------------------------------------------------------------------------
-- Gear. Ladders bought in order with coins; the best tier owned is always the
-- one used (no equip screen). Kept through a rebirth (decision Q8).
--   Shovels: luck (rarer animals more often; never depth).
--   Lanterns: seconds of light per dive.
--   Cages: animals carried per dive.
--   Boulders (Smash.boulders): Dig Power per smash at the Boulder Smash station.
-- None of them changes how deep you can dig: only Dig Power does (Q18).
---------------------------------------------------------------------------

-- PLACEHOLDER NUMBERS for Max to tune. Luck x1 to x10 (Max, 2026-12-02: "from 1x luck to 10x luck"), about +10% a
-- step with a bigger last step; the prices are the old ones, about x2.2 a step, so the ladder lasts several runs.
-- The best shovel times the best snack (x16) leaves Luck.boostRoom (x2) under Luck.cap. id = the shovel's model in
-- ReplicatedStorage.ShovelTemplates (the Blender long shovels of art/shovels_long, made by its set-up script); a
-- place without them falls back to the Data module in ReplicatedStorage.StudShovels. The word after each row is the
-- shovel's rarity (for shop colours); it is not a layer.
GameConfig.Shovels = {
	{ id = "RustySpade", name = "Rusty Spade", price = 0, luck = 1 }, -- Common
	{ id = "SandboxScoop", name = "Sandbox Scoop", price = 60, luck = 1.1 }, -- Common
	{ id = "CarrotDigger", name = "Carrot Digger", price = 130, luck = 1.2 }, -- Common
	{ id = "BoneDigger", name = "Bone Digger", price = 290, luck = 1.35 }, -- Common
	{ id = "DuckBill", name = "Duck Foot", price = 640, luck = 1.5 }, -- Uncommon (renamed: the blade is a webbed foot; Max, 2026-12-02)
	{ id = "MoleClaw", name = "Mole Claw", price = 1400, luck = 1.65 }, -- Uncommon
	{ id = "TurtleShell", name = "Turtle Shell", price = 3100, luck = 1.8 }, -- Uncommon
	{ id = "BeaverPaddle", name = "Beaver Paddle", price = 6800, luck = 2 }, -- Uncommon
	{ id = "FieldSpade", name = "Field Spade", price = 15000, luck = 2.25 }, -- Rare
	{ id = "BumbleDipper", name = "Bumble Dipper", price = 33000, luck = 2.5 }, -- Rare
	{ id = "Flamingo", name = "Flamingo", price = 72000, luck = 2.75 }, -- Rare
	{ id = "SharkBite", name = "Shark Bite", price = 160000, luck = 3 }, -- Rare
	{ id = "PandaBamboo", name = "Panda Bamboo", price = 350000, luck = 3.4 }, -- Epic
	{ id = "StagAntler", name = "Stag Antler", price = 770000, luck = 3.8 }, -- Epic
	{ id = "LionsMane", name = "Lion's Mane", price = 1700000, luck = 4.2 }, -- Epic
	{ id = "UnicornHorn", name = "Unicorn Horn", price = 3700000, luck = 4.6 }, -- Epic
	{ id = "MammothTusk", name = "Mammoth Tusk", price = 8200000, luck = 5 }, -- Legendary
	{ id = "FrostFang", name = "Frost Fang", price = 18000000, luck = 5.5 }, -- Legendary
	{ id = "TreasureChomper", name = "Treasure Chomper", price = 40000000, luck = 6 }, -- Legendary
	{ id = "GriffinWing", name = "Griffin Wing", price = 87000000, luck = 6.5 }, -- Legendary
	{ id = "KrakensGrasp", name = "Kraken's Grasp", price = 190000000, luck = 7 }, -- Mythic
	{ id = "Thunderbird", name = "Thunderbird", price = 420000000, luck = 7.75 }, -- Mythic
	{ id = "DragonsHoard", name = "Dragon's Hoard", price = 930000000, luck = 8.5 }, -- Mythic
	{ id = "WildCrown", name = "Wild Crown", price = 2000000000, luck = 10 }, -- Secret
}

-- Seconds of light per dive inside the chosen layer (the ride down is free): more time to fill a bigger cage,
-- never more depth. A layer takes at most about 43 s to dig through even when every den is skipped, so lanterns
-- longer than about 80 s would do nothing.
GameConfig.Lanterns = {
	{ id = "Candle", name = "Candle Lantern", price = 0, seconds = 50 }, -- 40 s left a slow first-timer under 3 s of slack on the first dive (measured)
	{ id = "OilLamp", name = "Oil Lamp", price = 600, seconds = 55 },
	{ id = "Brass", name = "Brass Lantern", price = 6000, seconds = 60 },
	{ id = "Miner", name = "Miner's Lamp", price = 50000, seconds = 65 },
	{ id = "Glow", name = "Glow Lamp", price = 400000, seconds = 70 },
	{ id = "Crystal", name = "Crystal Lamp", price = 3000000, seconds = 75 },
	{ id = "SunStone", name = "Sun Stone", price = 25000000, seconds = 80 },
}

GameConfig.Cages = {
	{ id = "Pouch", name = "Pouch", price = 0, capacity = 3 },
	{ id = "Basket", name = "Basket", price = 1000, capacity = 4 },
	{ id = "Crate", name = "Crate", price = 10000, capacity = 5 },
	{ id = "Cage", name = "Cage", price = 80000, capacity = 6 },
	{ id = "BigCage", name = "Big Cage", price = 600000, capacity = 8 },
	{ id = "Wagon", name = "Wagon", price = 5000000, capacity = 10 },
}

---------------------------------------------------------------------------
-- Digging
--   metres per swing = (layer.to - layer.from) / layer.swings
--   Dig Power opens layers (Layers.powerRequired); it does not change speed.
--   The client holds a button and sends one message per swing; the SERVER's
--   rate limit (swingsPerSecond) is the real cap (decision Q15).
---------------------------------------------------------------------------

GameConfig.Dig = {
	swingsPerSecond = 4,
	startPower = 0, -- Dig Power of a new profile, and after a rebirth
	maxPower = 1e12, -- Dig Power never goes above this (saved data stays a sane number)
}

---------------------------------------------------------------------------
-- Boulder Smash: Dig Power training at each plot's station (Max, 2026-11-26:
-- hold E and it auto-smashes until you press stop; upgrade the boulder for
-- more Dig Power per smash). Hold the action input for holdToStartSeconds to
-- start; the SERVER then smashes hitsPerSecond times a second until the player
-- presses Stop, is outside siteRadius for leaveGraceSeconds, dies, dives or
-- leaves. With no tap, purchase or step for presenceSeconds it pauses until a
-- tap, after a warning for the last presenceWarnSeconds. Each smash adds the bought
-- boulder's perSmash; every hitsToCrack-th smash counts crackMultiplier times.
-- Boulders are bought in order with coins and kept through a rebirth (Q8).
-- Only Dig Power opens layers (Q18): a boulder only makes training faster.
-- Q15 hold-to-repeat now covers digging only.
--   Dig Power a second = hitsPerSecond x ((hitsToCrack - 1) + crackMultiplier) / hitsToCrack x perSmash
--                      = 5 x perSmash with the numbers below.
---------------------------------------------------------------------------

GameConfig.Smash = {
	hitsPerSecond = 4, -- the server's auto-smash clock, and the exact rate
	siteRadius = 10, -- studs from your OWN station, measured across the ground: starting and every smash need it
	siteHeight = 20, -- studs above the pad that still count (standing or hopping on top of a big boulder)
	siteDepth = 5, -- studs below the pad that still count
	leaveGraceSeconds = 1, -- outside the station this long stops it (a jump never does)
	holdToStartSeconds = 0.4, -- how long the action input is held to start (client feel only)
	presenceSeconds = 600, -- no tap, purchase or step for this long pauses it until a tap
	presenceWarnSeconds = 30, -- the warning shows for the last this-many seconds before the pause
	presenceMoveStuds = 2, -- a step at least this long counts as being there
	hitsToCrack = 12, -- every 12th smash cracks the boulder...
	crackMultiplier = 4, -- ...and counts this many times (1 = a look only)
	-- PLACEHOLDER prices for Max: one boulder pairs with each layer step from Hidden Lake down (about 2-2.5 min of
	-- smashing each), with half steps between; the last three are post-rebirth goals. Names avoid layer, shovel,
	-- lantern and mutation words.
	boulders = {
		{ id = "Clod", name = "Dirt Clod", price = 0, perSmash = 1, color = { 140, 100, 70 } },
		{ id = "Pebbles", name = "Pebble Pile", price = 150, perSmash = 2, color = { 165, 155, 140 } },
		{ id = "Chalk", name = "Chalk Rock", price = 47000, perSmash = 3, color = { 235, 230, 215 } },
		{ id = "Granite", name = "Granite", price = 230000, perSmash = 6, color = { 150, 150, 155 } },
		{ id = "Marble", name = "Marble", price = 1100000, perSmash = 10, color = { 235, 228, 240 } },
		{ id = "Basalt", name = "Basalt", price = 3400000, perSmash = 18, color = { 70, 72, 85 } },
		{ id = "Obsidian", name = "Obsidian", price = 10000000, perSmash = 30, color = { 40, 30, 50 } },
		{ id = "Jade", name = "Jade Boulder", price = 20000000, perSmash = 55, color = { 70, 190, 130 } },
		{ id = "Meteorite", name = "Meteorite", price = 40000000, perSmash = 90, color = { 120, 60, 160 } },
		{ id = "Comet", name = "Comet Rock", price = 160000000, perSmash = 160, color = { 170, 220, 255 } },
		{ id = "Starfall", name = "Starfall", price = 640000000, perSmash = 280, color = { 255, 215, 110 } },
		{ id = "Nebula", name = "Nebula Rock", price = 2600000000, perSmash = 500, color = { 190, 90, 255 } },
	},
}

---------------------------------------------------------------------------
-- Dive
---------------------------------------------------------------------------

GameConfig.Dive = {
	siteRadius = 14, -- studs from the dig site within which a dive may start
	ascendSeconds = 2.5, -- the winch ride back up
	cooldownSeconds = 1, -- between dives
	endWhenCageFull = true, -- a full cage winches the player up at once
	denJitter = 0.3, -- dens sit within +-30% of denSpacing of their even position
	firstDenAt = 0.6, -- the first den of a layer sits at this share of denSpacing
	denMargin = 1, -- metres kept clear of dens above a layer's floor
	-- Target layer: the player picks any layer their Dig Power has opened
	-- (default: the deepest). The winch lowers them to its top for free, and
	-- the dive can never pass the bottom of the deepest open layer.
	rideSeconds = 2, -- the free winch ride down to the chosen layer (none into Grass Roots); the lantern starts after it
	skipAllowanceSeconds = 1, -- per skipped den, in the check that the starter lantern can cross every layer
}

---------------------------------------------------------------------------
-- Coax (decision Q4: a miss costs lantern time, never the animal)
--   A ring shrinks for durationMs and the player taps when it reaches the
--   snack icon. A tap within windowMs of durationMs succeeds. After a miss the
--   den can be coaxed again once retryMs have passed.
---------------------------------------------------------------------------

GameConfig.Coax = {
	retryMs = 500,
	lateMs = 600, -- how long after durationMs the ring stays tappable (always a miss)
	classByRarity = { Common = "Easy", Uncommon = "Easy", Rare = "Tricky", Epic = "Tricky", Legendary = "Wild", Mythic = "Wild", Secret = "Wild" },
	classes = {
		Easy = { label = "Easy", durationMs = 2200, windowMs = 420 },
		Tricky = { label = "Tricky", durationMs = 1700, windowMs = 300 },
		Wild = { label = "Wild", durationMs = 1200, windowMs = 200 },
	},
	-- What the server tolerates between its own clock and the reported tap time.
	earlyToleranceMs = 350,
	lateToleranceMs = 2500,
}

---------------------------------------------------------------------------
-- Burrow and income
---------------------------------------------------------------------------

GameConfig.Burrow = {
	startRooms = 2,
	animalsPerRoom = 3,
	heldSeconds = 45, -- how long haul animals wait when the burrow is full
	-- Price of each extra room, in order (room 3, room 4, ...). Rooms are kept
	-- through a rebirth (decision Q8). maxRooms = startRooms + #roomPrices.
	roomPrices = { 400, 3000, 20000, 120000, 700000, 4000000, 20000000, 100000000 },
}

GameConfig.Income = {
	tickSeconds = 1,
	-- Decision Q9: offline earnings are small and capped.
	-- At most offlineShare * offlineMaxSeconds of live income per absence:
	-- 0.05 * 2 h = 6 minutes. (The first draft, 0.1 * 4 h = 24 minutes, could pay
	-- for a whole rebirth in one night; council review, 2026-11-25.)
	offlineShare = 0.05, -- share of the live coins-per-second paid while away
	offlineMaxSeconds = 2 * 3600,
	offlineMinSeconds = 60, -- shorter absences pay nothing (rejoins, crashes)
	lastSeenEverySeconds = 30, -- how often the server notes "still here"
}

---------------------------------------------------------------------------
-- Rebirth (decision Q8). Resets coins, Dig Power, snacks and burrow animals;
-- keeps gear, burrow rooms, the index and the Personal Record. Because Dig
-- Power is what opens layers (Q18), a rebirth also closes every layer but
-- Grass Roots until the player trains again.
--   cost(n)       = baseCost * costGrowth ^ n            (n = rebirths done)
--   multiplier(n) = multiplierBase ^ n                   (coins per second)
--   needsLayer    the layer that must be open before a rebirth (0 = coins only)
-- The multiplier grows slower than the cost (vault: Progression and Pacing
-- Design, 5). The gap is wider than the vault's "slightly below" because gear
-- is kept through a rebirth, so base income keeps climbing: in the economy
-- simulation, costGrowth 2.5 made each rebirth come FASTER than the last
-- (23, 18, 11, 9, 7 minutes apart); 5 levels off at 15-20 minutes apart.
-- maxRebirths keeps the last price under the coin ceiling.
---------------------------------------------------------------------------

GameConfig.Rebirth = {
	-- The Phase 2 simulation figures that stood here are stale (they assumed
	-- shovel dig speed). Since Q18 the lever for the first rebirth's timing is
	-- how fast players open the Magma Core: Layers[7].powerRequired and the
	-- boulders. Re-run ServerStorage.Dev.EconomySim after any change.
	baseCost = 100000000,
	needsLayer = 7, -- the Magma Core must be open: players see the core before they give their depth back
	costGrowth = 5,
	multiplierBase = 2,
	maxRebirths = 10,
	-- true = the rebirth multiplier also multiplies Boulder Smash gains. Off:
	-- the bought boulder is kept through a rebirth, so training back is already
	-- quick (the Meteorite reopens all seven layers in about 200 s); on makes
	-- each rebirth come sooner than the last. Claude's Phase 2 idea, now off
	-- pending Max's call.
	boostsSmash = false,
}

---------------------------------------------------------------------------
-- Onboarding: the dens of a brand-new profile's first dive. A den with a
-- species is a scripted grant, not a roll (decision Q11: den 3 is an Uncommon
-- Mole). `easy` = that coax cannot be missed.
---------------------------------------------------------------------------

GameConfig.Onboarding = {
	firstDive = {
		{ depth = 3, species = "Bunny", easy = true },
		{ depth = 7 },
		{ depth = 11, species = "Mole" },
	},
	-- The "train at the boulder" hint and the TRAIN marker over your boulder show until this layer is open.
	trainHintsUntilLayer = 3,
}

---------------------------------------------------------------------------
-- Greybox map (Phases 1-2 blockout, replaced by the real cliff in Phase 3)
--   The plateau sits high: the engine removes parts below y = -500.
---------------------------------------------------------------------------

GameConfig.Map = {
	style = "voxel", -- "voxel" dresses the blockout in the Phase 3 look (ArtConfig); "greybox" keeps it plain
	plotCount = 6,
	plotSpacing = 40,
	surfaceY = 500,
	layerStuds = 64, -- every layer is this tall on the cliff
	shaftSize = 12, -- studs, square
	smashOffset = 20, -- studs from the dig site, back toward the plateau, to the Boulder Smash station
}

---------------------------------------------------------------------------
-- Guards: limits on what clients may send. Not game balance, but numbers all
-- the same, so they live here. rate = { burst, perSecond } per remote.
---------------------------------------------------------------------------

GameConfig.Guards = {
	maxDensPerDive = 200, -- also the range den-index validators accept
	maxTapMs = 6000, -- longest coax tap time accepted (longest ring + lateMs must fit)
	leaveGraceSeconds = 2, -- a leaving player's dive is forgotten after this
	humanoidWaitSeconds = 10,
	rates = {
		DiveStart = { burst = 2, perSecond = 0.5 },
		DigSwingBurst = 3, -- sustained rate is Dig.swingsPerSecond
		DiveSurface = { burst = 2, perSecond = 0.5 },
		DenCoax = { burst = 3, perSecond = 2 },
		DenTap = { burst = 3, perSecond = 2 },
		DenSkip = { burst = 3, perSecond = 2 },
		DenGetOdds = { burst = 6, perSecond = 2 },
		DenPreview = { burst = 6, perSecond = 2 },
		BurrowSnapshot = { burst = 4, perSecond = 1 },
		BurrowRelease = { burst = 4, perSecond = 2 },
		BurrowResolve = { burst = 6, perSecond = 2 },
		GearUpgrade = { burst = 4, perSecond = 2 },
		GearSnack = { burst = 4, perSecond = 2 },
		SmashStart = { burst = 3, perSecond = 1 },
		SmashStop = { burst = 4, perSecond = 2 },
		RebirthRequest = { burst = 2, perSecond = 0.5 },
	},
}

---------------------------------------------------------------------------
-- Active play time, for the "active minutes" leaderboard (Max, 2026-12-02:
-- "Yes, those three"). Counted on the server: a play action the server
-- accepted opens a window; helpers (auto-smash running, walking across the
-- ground) keep an open window open longer but never open one. Starting
-- values from the vault's AFK rules (art/world/kit/research/
-- leaderboard_code_map_v001.md, "afk"); Max tunes. Rule: Pure/ActivityMath.
---------------------------------------------------------------------------

GameConfig.ActiveTime = {
	tickSeconds = 5, -- how often the server adds time
	maxStepSeconds = 10, -- at most this much per tick: a server hitch adds nothing extra
	windowSeconds = 120, -- a play action counts the next 2 minutes (Roblox's own idle signal comes at about 2)
	helperMaxSeconds = 300, -- helpers keep counting up to 5 minutes after the last play action
	smashOnlyMaxSeconds = 900, -- smash taps alone stop counting after 15 minutes with no other kind of action
	dailyCapMinutes = 180, -- at most this many minutes count per UTC day (0 = no cap)
	moveStuds = 4, -- walking this far across the ground in one tick is a helper (a jump in place is not)
}

---------------------------------------------------------------------------
-- The three global boards on the Dig Cup stand (Max, 2026-12-02: "Yes,
-- those three"). All-time; every value only rises. A new storeName starts a
-- fresh, empty board. `key` is the stand's socket key (Board<key>). Titles,
-- units and icons are display text (Max's call; the councils asked for short
-- titles). `dark` is the board's trim colour: on the parchment, 4.7:1 or
-- more. The server reads ids and storeNames; the client reads the rest.
---------------------------------------------------------------------------

GameConfig.Leaderboards = {
	boards = {
		{ id = "CoinsEarned", key = "Money", storeName = "DFA_CoinsEarned_v1", title = "COINS", unit = "COINS EARNED", icon = "coin", format = "number", dark = { 152, 34, 45 }, unitColor = { 255, 255, 255 } },
		{ id = "AnimalsDug", key = "Diggers", storeName = "DFA_AnimalsDug_v1", title = "TOP DIGGERS", unit = "ANIMALS DUG UP", icon = "shovel", format = "number", dark = { 59, 47, 37 }, unitColor = { 242, 190, 40 } },
		{ id = "ActiveMinutes", key = "Playtime", storeName = "DFA_ActiveMinutes_v1", title = "PLAYTIME", unit = "ACTIVE TIME", icon = "hourglass", format = "minutes", dark = { 13, 112, 104 }, unitColor = { 255, 255, 255 } },
	},
	topN = 50, -- rows read per board (one page, at most 100): the boards show rowsShown, the "your place" line uses all
	writeSeconds = 120, -- each player's values are written at most this often (at least 60), plus once on leaving
	refreshSeconds = 120, -- each board is read this often (at least 60)
	ownValueSeconds = 10, -- how often each player's own values are published (attributes LB_<id>) for the "your place" line
	-- The display (client, LeaderboardController): one SurfaceGui per board and per title plate, on invisible parts
	-- just off the stand's faces. Pixel sizes are at `pixels` per stud: a 7.5 x 9 stud board is 300 x 360 px, a
	-- 6.9 x 1.25 stud title plate 276 x 50 px. Layout from the code map (research/leaderboard_code_map_v001.md,
	-- "client"); row text at 22 px is 0.55 studs, about 15 px on a phone screen 16 studs away.
	display = {
		standName = "LeaderboardStand", -- the Model the hub places (Hub.stands.kinds.Leaderboards)
		pixels = 40,
		maxDistance = 100, -- studs; farther away only the painted parchment shows
		gap = 0.03, -- studs from a board's face to the middle of the invisible part the list is drawn on
		depth = 0.05, -- that part's thickness (gap and depth as in the tested preview, StandTestArea.previewBoards)
		waitSeconds = 10, -- how long a streamed-in stand may take to bring its sockets
		rowsShown = 10, -- fewer when the face is too short for them
		margin = 15, -- px kept clear at each side (the side boards are turned)
		-- text sizes after the 2026-12-02 council (Player Advocate: 18 and 20 px were small on a phone): rows 22 px
		-- (0.55 studs), the unit band at most 22 px (it shrinks to fit a long unit)
		header = { top = 5, height = 30, text = 22, pad = 8, corner = 6 },
		rows = { top = 38, pitch = 27, text = 22, rank = 30, gap = 6, value = 90, disc = 24, line = 1, corner = 6 },
		strip = { height = 42, bottom = 8, text = 26, inset = 12, gap = 8, corner = 8, stroke = 2 },
		title = { icon = 36, gap = 8, text = 28 },
		statusText = 20,
		ownStroke = 2,
		colors = {
			parchment = { 239, 227, 196 },
			ink = { 88, 58, 40 }, -- ranks and names (8:1 on the parchment)
			line = { 226, 204, 166 }, -- under each row
			own = { 255, 232, 140 }, -- the viewer's own row, and their value in the strip
			stroke = { 34, 22, 30 },
			white = { 255, 255, 255 },
			medals = { { 255, 196, 46 }, { 200, 206, 214 }, { 222, 160, 104 } }, -- discs behind ranks 1-3 (ink on them: 4.5:1 or more)
		},
		text = {
			you = "YOU",
			rank = "#%d",
			unranked = "%d+", -- the viewer's place when a full read (topN rows) does not include them
			unlisted = "-", -- ... when the board has room but no row for them yet (their first write is still to come)
			-- the playtime board's unit, with ActiveTime.dailyCapMinutes when there is a cap (the vault: say what idle
			-- or capped time earns): "ACTIVE TIME (MAX 3H/DAY)"
			capUnit = "%s (MAX %s/DAY)",
			loading = "Loading...",
			empty = "No one yet. Be the first!",
		},
	},
}

return GameConfig
