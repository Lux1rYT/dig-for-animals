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
-- The new world (S1 of the game scripting plan, 2026-12-02): the seven layers of the old shaft are gone. Depth is
-- dug in the world's biomes (GameConfig.Biomes), in studs below the pit's resting floor; where each biome starts and
-- ends comes from the world's DigVolume markers, not from this file (Shared/WorldInfo, Pure/BiomeBands).
-- Status: run in Studio (2026-11-26: Q18, auto-smash, boulder ladder). The S1 blocks (Biomes, Depth, Pit, Floors,
-- DigBar, Reveal, Rebirth.needsBiome): reviewed, not run. Numbers are placeholders for Max to tune.

local GameConfig = {}

---------------------------------------------------------------------------
-- Data and library
---------------------------------------------------------------------------

-- S5 (2026-12-12; Max, 2026-12-10: "Fresh v2 store"): the new world saves into a new DataStore and nobody's old save
-- is read or converted; every player starts fresh. The v1 store stays untouched (nothing deletes it). Schema 2 is the
-- new world's save: the slices the services register today (Dig, Burrow, Gear, Guide, Funnel, Settings, Rebirth, the
-- paid boosts and the library's); there is no step from 1 to 2 because nothing in this store was ever schema 1. The first change after
-- launch adds migrations[3] (LihFolkConfig.PlayerData) and bumps this to 3. The leaderboard stores keep their names
-- (GameConfig.Leaderboards; renaming them is Max's call).
GameConfig.Data = {
	storeName = "DigForAnimals_PlayerData_v2", -- never rename after launch (the switch, 2026-12-20, is its launch)
	schemaVersion = 2,
}

GameConfig.Currency = {
	-- Decision Q6 (2026-11-25) said no coin packs, so Coins could not be bought with Robux and stayed paid = false.
	-- Max reversed it on 2026-12-05 (proposal R24: coin packs, GameConfig.CoinPacks). Coins stay paid = false here,
	-- because the coin packs themselves are sold under the paid-random gate (LihFolkConfig: paidRandom = true): an
	-- account that may not buy paid random items cannot buy coins, so for it no Robux reaches a shovel or a snack.
	-- For every other account the roll's odds are shown live before any purchase. See GameConfig.CoinPacks.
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

-- D3, the genre's odds and luck (Max approved all six picks, "Yes, all six", relayed 2026-12-05; the scripting plan's
-- D3 section). PLACEHOLDERS to tune. Pure/RollMath.
--   mode           "rarestFirst" (D3): each biome is walked from its rarest animal to its commonest, each caught with
--                  chance min(1, luck / its 1 in N), the first success wins, its fallback takes the rest; luck has no
--                  cap. "ranked": the roll before D3 (tier weights shaped by GameConfig.Luck under Luck.cap). Both stay
--                  until Max has play-tested the new roll; specs cover both.
--   ceiling        rarestFirst's sanity ceiling on luck (keeps every number finite); ranked uses Luck.cap
--   perLevel       luck by depth: x this a level inside a biome, blended inside a level by depth so a deeper landing
--                  still helps. Real odds (Max, 2026-12-07: "I want realistic odds on the animals instead of a billion,
--                  trillion and etc.", then "Real odds, 10M cap"): it starts again at x1 at every biome's top, so a
--                  roster 1 in N is the real chance at a biome's top with a plain shovel, and about x5.4 (1.75 ^ 3) at its
--                  bottom. Before, it climbed over the world's 30 levels (x19 million at the bottom of biome 10).
--                  In rarestFirst it replaces Drop.luck.perStud and Levels.luckStep.
--   shovelTop      rarestFirst stretches the shovel ladder so the top shovel is this (x1 stays x1; tiers keep their index)
--   step           a chance below 1 in `step` is drawn in whole 1-in-step steps, then the rest (RollMath.steps)
--   pity           soft pity on each biome's rarest animal: past startAt x its expected throws without it (at the luck
--                  of the throw), its chance gains `step` every stepEvery x expected, up to x`max`. Counted per biome in
--                  the profile (slice Pity), reset by the catch, shown in the Odds panel and included in "for you now".
--   announceOneIn  a catch rarer than 1 in this (the animal's own 1 in N) is announced to everyone in the server
--   tags           the catch card's tag by the animal's 1 in N (the GUI chat draws it). Real odds (2026-12-07): the
--                  mutation and the size show as their own tags, never multiplied in, so nothing reads past 1 in 10M
--   oneIn          the stand-in base 1 in N of the animals the game has today, taken from the animals chat's roster table
--                  (art/animals_stud/roster_odds.csv); each biome's Common animal is its fallback. The whole roster is
--                  src/Shared/RosterOdds (tools/roster_odds.py); S4 moves the game onto it.
GameConfig.Roll = {
	mode = "rarestFirst",
	ceiling = 1e15,
	perLevel = 1.75,
	shovelTop = 15,
	step = 1000000,
	pity = { enabled = true, startAt = 2, stepEvery = 0.25, step = 0.1, max = 2 },
	announceOneIn = 1e5,
	-- real odds (Max, 2026-12-07: "Real odds, 10M cap"): no animal rarer than 1 in this (RollMath.validate; the roster
	-- generator refuses one too). The stand-in odds below follow the roster's real-odds values.
	maxOneIn = 1e7,
	-- the commons rule (Max, 2026-12-08: option C of the sim v3 report, "Epic and rarer"): luck (depth, shovel, snacks,
	-- Lucky Hour, the Rainbow Cake, the server's boosts) divides only the 1 in N of this tier and rarer. Common, Uncommon
	-- and Rare keep their base chance at every depth and with every boost, so no normal gear (best x257) makes an animal
	-- a sure catch (Epic's lowest is 1 in 500) and every biome keeps its commons. Each table row carries `lucky`.
	luckyFrom = "Epic",
	tags = {
		{ oneIn = 1e3, text = "LUCKY!" },
		{ oneIn = 1e4, text = "SUPER LUCKY!" },
		{ oneIn = 1e5, text = "INSANE!" },
		{ oneIn = 1e6, text = "IMPOSSIBLE!" },
	},
	oneIn = {
		Bunny = 2, Mole = 4, Hedgehog = 30, GoldenHamster = 800,
		Meerkat = 2, Fox = 5, Armadillo = 40, HoneyBadger = 800,
		Bat = 2, Raccoon = 5, Pangolin = 40, CaveBear = 4000,
		CaveFrog = 2, Axolotl = 5, Platypus = 40, AlbinoCrocodile = 35000,
		-- waiting for biomes 5-10 (players own them; no biome rolls them yet)
		QuartzLizard = 14, GemTortoise = 250, CrystalDeer = 3000, DiamondRhino = 10000,
		Raptor = 9, Stegosaurus = 800, Triceratops = 5500, TRex = 35000,
		LavaSalamander = 2, EmberFox = 5, MagmaBear = 40, Phoenix = 65000, CoreDragon = 120000,
	},
}
-- The luck's one upper bound everywhere (EggHatch's maxLuck, the drop's card, the Odds panel)
GameConfig.Roll.maxLuck = if GameConfig.Roll.mode == "rarestFirst" then GameConfig.Roll.ceiling else GameConfig.Luck.cap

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

-- Divine and Celestial (D3, 2026-12-05): the roster's rarest tiers (the animals chat's table), above Secret.
GameConfig.RarityOrder = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret", "Divine", "Celestial" }

GameConfig.Rarities = {
	Common = { color = { 190, 190, 190 }, lucky = false },
	Uncommon = { color = { 96, 200, 96 }, lucky = true },
	Rare = { color = { 80, 150, 240 }, lucky = true },
	Epic = { color = { 170, 100, 240 }, lucky = true },
	Legendary = { color = { 250, 180, 50 }, lucky = true },
	Mythic = { color = { 240, 70, 90 }, lucky = true },
	Secret = { color = { 30, 30, 30 }, lucky = true },
	Divine = { color = { 255, 240, 160 }, lucky = true },
	Celestial = { color = { 120, 220, 255 }, lucky = true },
}

---------------------------------------------------------------------------
-- Economy knobs. Animal numbers are DERIVED from these:
--   income       = layerIncome[layer] * rarityIncome[rarity]     coins per second
--   releaseCoins = income * releaseCoinsPerIncome
---------------------------------------------------------------------------

GameConfig.Economy = {
	-- one per biome, top first (x about 3.9 a biome). 7 and 8 confirmed with their rows (Max, 2026-12-09: 5,500 and
	-- 21,500); 9-10 are PLACEHOLDERS for the roster's animals there.
	layerIncome = { 1, 5, 22, 90, 360, 1400, 5500, 21500, 84000, 330000 },
	-- x3 (Max, 2026-12-08, through the master chat: "All income x3"): the commons rule (luck on Epic and rarer only) took
	-- luck's lift off Uncommon and Rare income, and the typical first rebirth went from 65 to 88 min; x3 keeps the
	-- ladder's ratios and brings it to about 58 min (sim v3). Was 1, 3, 8, 25, 80, 300, 1200, 5000, 20000.
	rarityIncome = { Common = 3, Uncommon = 9, Rare = 24, Epic = 75, Legendary = 240, Mythic = 900, Secret = 3600, Divine = 15000, Celestial = 60000 },
	releaseCoinsPerIncome = 10,
	-- mutation x size can multiply income by at most this much (D3: 100, was 20; Cosmic x15 and a Titan x25 meet it)
	traitIncomeCap = 100,
}

---------------------------------------------------------------------------
-- Animals: the animals chat's roster (art/animals_stud/roster_odds.csv -> Shared/RosterOdds by tools/roster_odds.py),
-- signed off as drafted (Max through the master chat, 2026-12-07): 115 animals, each with its biome, tier and base
-- 1 in N; 124 since the animals chat added 9 of its imaginary animals the same day (Max: "U can pick which new animals
-- go on the roster"; three in built biomes: Garnet Centipede, Caramel Camel, Soap Walrus). An animal's `layer` is its roster biome (its income row). ANIMAL_ROWS below are the 29 stand-ins the game
-- had before; only their placeholder colours are still used (every other animal takes its rarity's colour).
---------------------------------------------------------------------------

local RosterOdds = require(script.Parent:WaitForChild("RosterOdds")) :: { any }
local ROSTER: { [string]: any } = {}
for _, row in RosterOdds do
	ROSTER[row.id] = row
end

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

local STAND_IN_COLOR: { [string]: { number } } = {}
for _, row in ANIMAL_ROWS do
	STAND_IN_COLOR[row[1]] = row[5]
end

GameConfig.Animals = {} :: { [string]: any }
for _, row in RosterOdds do
	local income = GameConfig.Economy.layerIncome[row.biome] * GameConfig.Economy.rarityIncome[row.tier]
	GameConfig.Animals[row.id] = {
		name = row.title,
		layer = row.biome,
		rarity = row.tier,
		color = STAND_IN_COLOR[row.id] or GameConfig.Rarities[row.tier].color,
		income = income,
		releaseCoins = income * GameConfig.Economy.releaseCoinsPerIncome,
	}
	GameConfig.Roll.oneIn[row.id] = row.oneIn -- the roster's base 1 in N (replaces the stand-in table above)
end

---------------------------------------------------------------------------
-- Biomes, top first (the world brief's bands; S1 of the game scripting plan). Row i is the world's biome i (its
-- DigVolume marker's Biome attribute). Names, depths and dig colours come from the world, never from here.
-- Depth is in STUDS below the pit's resting floor; the HUD shows it in metres (Depth.metresPerStud). Biome 1 also
-- holds the 8 studs between the resting floor and its own top (the pit's top shows biome 1's colour).
--   levelPower  the Dig Power that opens each of the biome's three levels (GameConfig.Levels; Max, 2026-12-02: a
--               grind game). PLACEHOLDERS, about 3.5x to 6x today's biome gates: biome 2 at 350 (was 100), biome 3
--               at 3,000 (500), biome 4 at 15,000 (2,500); the rebirth gate, biome 4 level III, at 36,000.
--   powerRequired  the Dig Power that opens this biome (= levelPower[1]). Only Boulder Smash
--                  raises Dig Power (decision Q18). Biome 1 is 0; each next
--                  one is higher. Nothing else opens a biome.
--   swings      swings from the biome's top to its floor. No gear, snack,
--               rebirth or Dig Power term: every biome takes the same time.
--   densPerBiome  dens spread over the biome (about one every 2.5 s of digging);
--               their spacing is the biome's height over this number.
--   luck        the biome's luck factor (Max, 2026-12-02: "luck by depth", off
--               by default). It multiplies the dive's luck under Luck.cap.
--   tiers       rarity tiers and the animals in them (weights sum to 100): the roster's animals of that biome
--               (rosterTiers below). D3 rolls each animal's own 1 in N; the weights are what the old "ranked" roll uses,
--               set to D3's chances at x1 luck so both rolls agree there.
-- Gates are PLACEHOLDERS (Max, 2026-12-02): biomes 1-4 keep the old layers' Dig Power. Biome 5 (2026-12-07, the master
-- chat on Max's behalf: "on the curve of biomes 1-4"): level I at 1.67x biome 4's level III (biome 4's own step over
-- biome 3), then x1.5 a level (biome 4's last step), the numbers economy sim v2 already ran with.
-- DigMath.validateLayers refuses any biome the starter lantern could not dig
-- through while skipping every den, so a better lantern, a bigger cage or
-- more time never lets anyone dig deeper.
---------------------------------------------------------------------------

-- A roster biome's tiers, commonest first: each animal weighted by its chance in D3's rarest-first walk at x1 luck
-- (rarest first, each caught at 1 in N, the fallback takes what is left), each tier by the sum of its animals.
local function rosterTiers(biome: number): { any }
	local rows = {}
	for _, row in RosterOdds do
		if row.biome == biome then
			table.insert(rows, row)
		end
	end
	assert(#rows > 0, `GameConfig: the roster has no animals for biome {biome}`)
	table.sort(rows, function(a, b)
		return a.oneIn > b.oneIn -- rarest first, the order D3 walks
	end)
	local left = 1
	local chance: { [string]: number } = {}
	for _, row in rows do
		if not row.fallback then
			chance[row.id] = left / row.oneIn
			left -= chance[row.id]
		end
	end
	for _, row in rows do
		if row.fallback then
			chance[row.id] = left
		end
	end
	local out = {}
	for _, rarity in GameConfig.RarityOrder do
		local animals, sum = {}, 0
		for _, row in rows do
			if row.tier == rarity then
				table.insert(animals, { id = row.id, weight = chance[row.id] * 100 })
				sum += chance[row.id] * 100
			end
		end
		if #animals > 0 then
			table.sort(animals, function(a, b)
				return a.weight > b.weight
			end)
			table.insert(out, { rarity = rarity, weight = sum, animals = animals })
		end
	end
	return out
end

GameConfig.Biomes = {
	-- 1 Blossom Valley
	{ id = "B01", powerRequired = 0, levelPower = { 0, 60, 150 }, swings = 125, densPerBiome = 12, luck = 1, tiers = rosterTiers(1) },
	-- 2 Crystal Falls
	{ id = "B02", powerRequired = 350, levelPower = { 350, 800, 1600 }, swings = 125, densPerBiome = 12, luck = 1, tiers = rosterTiers(2) },
	-- 3 Wafer Cliffs
	{ id = "B03", powerRequired = 3000, levelPower = { 3000, 5500, 9000 }, swings = 125, densPerBiome = 12, luck = 1, tiers = rosterTiers(3) },
	-- 4 Glow Circuit
	{ id = "B04", powerRequired = 15000, levelPower = { 15000, 24000, 36000 }, swings = 125, densPerBiome = 12, luck = 1, tiers = rosterTiers(4) },
	-- 5 Sudsy Springs (the world chat's biome 5, in the dev place since 2026-12-05)
	{ id = "B05", powerRequired = 60000, levelPower = { 60000, 90000, 135000 }, swings = 125, densPerBiome = 12, luck = 1, tiers = rosterTiers(5) },
	-- 6 Ember Core (the world chat's biome 6, hand-over art/world/handover/b06; Max, 2026-12-08 through the master chat:
	-- "Row 6: yes", the gate proposed with the biome picker: level I x1.67 biome 5's level III, then about x1.47 a level)
	{ id = "B06", powerRequired = 225000, levelPower = { 225000, 330000, 480000 }, swings = 125, densPerBiome = 12, luck = 1, tiers = rosterTiers(6) },
	-- 7 Upside Outback and 8 Star Side (the world chat's biomes 7 and 8, hand-overs art/world/handover/b07 and b08; Max,
	-- 2026-12-09 through the master chat: "Option B + 2 boulders", "a bit faster for 7-10"): level I x1.5 the last
	-- biome's level III, then about x1.4 a level. Economy sim (typical, 40 runs x 12 h, p50 from spawn): biome 7 reached
	-- 1:49 and cleared 2:13, biome 8 reached 2:36 and cleared 3:03; the first life is unchanged (rebirth 1 at 58:31).
	{ id = "B07", powerRequired = 720000, levelPower = { 720000, 1000000, 1400000 }, swings = 125, densPerBiome = 12, luck = 1, tiers = rosterTiers(7) },
	{ id = "B08", powerRequired = 2100000, levelPower = { 2100000, 2950000, 4100000 }, swings = 125, densPerBiome = 12, luck = 1, tiers = rosterTiers(8) },
	-- 9 Cheddar Moon (the world chat's biome 9, hand-over art/world/handover/b09; Max, 2026-12-11 through the master chat:
	-- "B, two boulders", "Keep the names", "Hand it over for launch"): the same curve as rows 7-8 (level I x1.5 the last
	-- biome's level III, then about x1.4 a level) with Moon Rock and Moon Cheese on the boulder ladder.
	{ id = "B09", powerRequired = 6150000, levelPower = { 6150000, 8600000, 12000000 }, swings = 125, densPerBiome = 12, luck = 1, tiers = rosterTiers(9) },
	-- 10 Void Isles (the world chat's biome 10, hand-over art/world/handover/b10; Max, 2026-12-12 through the master
	-- chat: "Hand it over for launch"). DRAFT for Max: the same curve as rows 7-9 (level I x1.5 the last biome's level
	-- III, then about x1.4 a level) with two more boulders on the ladder (their names are drafts too).
	{ id = "B10", powerRequired = 18000000, levelPower = { 18000000, 25000000, 35000000 }, swings = 125, densPerBiome = 12, luck = 1, tiers = rosterTiers(10) },
}

-- D3: each biome's rarest-first table (GameConfig.Roll), built from the biome's animals and Roll.oneIn; the roster
-- names each biome's fallback (its one Common).
GameConfig.Roll.tables = {} :: { [string]: { any } }
local RARITY_RANK: { [string]: number } = {}
for i, name in GameConfig.RarityOrder do
	RARITY_RANK[name] = i
end
assert(RARITY_RANK[GameConfig.Roll.luckyFrom], `GameConfig.Roll.luckyFrom must be a rarity ({GameConfig.Roll.luckyFrom})`)
-- Luck divides this tier's 1 in N (Roll.luckyFrom and rarer); the sim reads it too.
function GameConfig.Roll.isLucky(tier: string): boolean
	return (RARITY_RANK[tier] or 0) >= RARITY_RANK[GameConfig.Roll.luckyFrom]
end
for _, biome in GameConfig.Biomes do
	local rows = {}
	for t, tier in biome.tiers do
		for _, entry in tier.animals do
			local fallback = if ROSTER[entry.id] then ROSTER[entry.id].fallback else t == 1
			table.insert(rows, {
				id = entry.id,
				tier = tier.rarity,
				oneIn = GameConfig.Roll.oneIn[entry.id],
				fallback = fallback,
				lucky = GameConfig.Roll.isLucky(tier.rarity),
			})
		end
	end
	GameConfig.Roll.tables[biome.id] = rows
end

-- Placeholder biomes for economy sim v2 only (D1: "30 levels"): src/Dev/EconomySimV2 continues the last world biome's
-- band below it for each entry (128 studs, an 8-stud crust); the game never reads them. Empty since 2026-12-12: the
-- world has all ten biomes (Void Isles became row 10), so the 30 levels are all the world's own.
GameConfig.FutureBiomes = {} :: { any }

-- Depth on screen (Max's plan decision 2026-12-02): metres = studs x this, the scale the stud animals are built at
-- (art/animals_stud VariantConfig.TrueSize: 1 stud = 0.28 m). Display only; every rule works in studs.
GameConfig.Depth = {
	metresPerStud = 0.28,
}

-- Levels (Max, 2026-12-02: "divide each biome in 3 different 'levels' so players can reach different levels at each
-- biome and they dont just reach next biome really fast because this game is supposed to be a grind game"; the master
-- chat's defaults, every number a placeholder for Max to tune). Each biome's band is cut in `count` levels of equal
-- height from the band's top (Pure/LevelMath); Dig Power opens each level (Biomes[i].levelPower), digging stops at the
-- floor of the deepest open level, and the rebirth asks for a level (Rebirth.needsLevel).
--   luckStep               inside a biome, level n's dens roll at x(1 + luckStep x (n - 1)) on top of every other luck
--   holdRarestToLastLevel  true: a biome's rarest tier only rolls on its last level (off: the same animals on every level)
--   cue                    a small banner the first time a player reaches a level (the reveal stays per biome)
GameConfig.Levels = {
	count = 3,
	luckStep = 0.15,
	holdRarestToLastLevel = false,
	cue = true,
}

-- The pit (its radius, sides and resting floor come from the world's markers).
GameConfig.Pit = {
	startHeight = 12, -- a dive starts only while the character is in the pit, at most this far above the resting floor
	startBelow = 4, -- ... and at most this far below its top
	edgeMargin = 1, -- studs inside the pit wall that still count as in the pit
	restThickness = 4, -- the resting floor's thickness (the world's test floor is 4)
	floorInset = 0.25, -- floors stop this far inside the pit wall (the world's digFloorInset)
	edgeRing = 1.5, -- the 24-sided ring under a floor's edge that fills the corners (the world's test floor)
	recoverBelow = 10, -- a player NOT diving this far under the resting floor ...
	recoverAfter = 2, -- ... for this many seconds is put back on their plot
	diverDrop = 20, -- a diver this far under their own floor is put back on it by their client
	streamTimeout = 3, -- seconds the server waits for the world round a ride's end to stream in
}

-- Players' own floors (Max's plan decision 2026-12-02, "your floor is the lift").
GameConfig.Floors = {
	maxOthers = 2, -- other divers' glass floors drawn at once, the nearest above you (a screen-wide see-through layer each)
	drawAboveStuds = 260, -- only floors at most this far above yours (about two biomes)
	followSpeed = 24, -- studs per second your floor sinks toward the server's depth while digging
	snapStuds = 12, -- a gap larger than this is closed at once (a ride, a late join)
	glassTransparency = 0.7, -- the world's OtherFloor look (WorldConfig.OtherFloor)
	edgeWidth = 2.75,
	edgeThickness = 1.1,
	edgeTransparency = 0.35,
	edgeColor = { 255, 255, 255 },
}

-- Looks of your own dig floor: a TEST for Max to pick from pictures (2026-12-02, through the master chat: "Yes, run
-- the test"; vault note "Dig for Animals - Map Direction (vertical vs horizontal)"). Max's idea: "dirt/stone floor and
-- then there are shadows around the circle in the color of brown shading, so it begins with really dark brown at the
-- bottom then fades towards lighter brown to the top." The shading is painted (stepped colour bands), since real
-- shadows are off on weak phones; no upload. Switch live in Studio: ServerStorage.DevTools:Invoke("FloorLook", nil,
-- "V2") (Shared/FloorLooks builds them).
--   V0  today's floor in the biome's dig colour (the baseline; the default, so S1's checkpoint is unchanged)
--   V1  dirt and stones, the same in every biome, with a low shaded rim where the floor meets the wall
--   V2  V1 with the shading up the whole wall above the floor (a comparison shot: it may hide the biome)
--   V3  V1 on a smaller floor with a rail and open air round it (revises CP1 decision 3: a test variant only)
-- Colours start from the GUI's soil (Gui/Theme: SoilTop 132,88,55, SoilBottom 92,59,39, Topsoil 70,44,29) and the
-- world's digFloor (120,86,60), so floor and panels match.
GameConfig.FloorLooks = {
	use = "V0",
	dirt = { 120, 86, 60 }, -- the floor's top (the world's digFloor)
	-- The resting floor (WorldMap's RestFloor) and your own floor while it is still at rest wear `dirt` instead of the top
	-- biome's colour (Max's Saturday pick, 2026-12-18: "dirt brown"). The crust, the landing and the HUD keep the biome's.
	restDirt = true,
	restDirtStuds = 1, -- your own floor wears the dirt until it is this many studs below the resting floor
	-- V4, the ground (after the world chat's blind scores, 2026-12-02: V0 7.9 / 8.3, V1 5.4 / 6.3, V2 1.3 / 0.4, V3 7.5 /
	-- 8.3 in Blossom Valley / Glow Circuit; V1 lost on its free-standing rim and its orange-brown): muted brown, no rim,
	-- `tint` of the way toward the biome's dig colour. The shovel drop's crusts and ending B's floor use it.
	ground = { color = { 108, 88, 72 }, tint = 0.16 },
	-- The soil per biome (Max, 2026-12-05: "make the digging/mud floor better. With textures like mud and when u dig.
	-- But it would probably be the best if the floor matches the biomes."). A biome listed in byBiome gives the shovel
	-- drop's floor, its ground out to the walls, the crusts the shovel drills through, the shaft's lining and the broken
	-- pieces a built-in textured material (no upload) and its own soil colours (FloorLooks.soil). A biome not listed
	-- keeps the ground look above (SmoothPlastic, `ground`, `shade`, the grey-brown stones). Blossom Valley's Mud was the
	-- sample; Max: "Yes, roll out" (2026-12-05) to the other biomes. `on` false turns every biome back to the ground look.
	-- The colours are the world chat's palette (art/world/research/phase3/soil_palette_b01_b05_v001.md, 2026-12-05): part
	-- colours set so the textured material renders the wanted shade (a texture darkens its colour: Mud to about 0.55,
	-- Basalt 0.67, Slate 0.8, Sand 0.9, Limestone 1.0), lighter than the cliffs' soil so the near-black cracks
	-- (Drop.cracks) show. Crystal Falls stays Slate (Max approved "Slate or Rock"; the world chat's first pick is Mud):
	-- its colours are the palette's Mud colours times Mud's / Slate's darkening, so it renders the same teal-grey.
	-- The flat stones stay SmoothPlastic (the world chat: the floor is the one textured surface).
	-- Max approved biomes 1, 2, 4 and 5 (2026-12-05: "wafer cliffs should resemble wafer instead of sand but every other
	-- biome is good"). Wafer Cliffs is a wafer biscuit: SmoothPlastic in the terrace caps' biscuit with the world's soft
	-- tile overlay (art/world/gen/WorldConfig.luau `soft`, already uploaded with Max's OK; the walls and terrace caps
	-- use it at 8 studs), 4 studs a tile here, picked by capture over CeramicTiles, Pavement, Brick, Fabric and
	-- DiamondPlate (only CeramicTiles showed a grid, and with light grout like a bathroom floor). In the drop's light the
	-- soft and strong tiles read the same; soft matches the walls.
	--   material   an Enum.Material name for the soil (the part's colour tints its texture)
	--   color      the soil's top; shade: the shaft's lining, dark at the bottom to light at the top
	--   stones     the flat stones' material and colours
	--   overlay    optional: { image = "rbxassetid://..", studsPerTile, transparency } laid on each soil part's face
	--              that looks up (the lining: its face toward the shaft)
	--   variant    optional: { name, base, pattern, studsPerTile, colorMap, normalMap, roughnessMap } of a
	--              MaterialVariant made in Studio in MaterialService from these values (a script-made one shows no
	--              texture; a spec checks the place's one matches). When it is there the soil parts use it (the
	--              material becomes its base) and the overlay is dropped; when not, the overlay stands in. The maps
	--              are IMAGE ids: a Decal id does not load in a MaterialVariant
	soil = {
		on = true,
		byBiome = {
			[1] = { -- Blossom Valley: rose mud, matching the rose cliff
				material = "Mud",
				color = { 250, 181, 185 },
				shade = { dark = { 143, 100, 108 }, mid = { 193, 137, 142 }, light = { 254, 193, 196 } },
				stones = { material = "SmoothPlastic", colors = { { 214, 188, 182 }, { 172, 146, 150 }, { 236, 220, 204 } } },
			},
			[2] = { -- Crystal Falls: wet teal-grey slate
				material = "Slate",
				color = { 106, 142, 149 },
				shade = { dark = { 49, 75, 82 }, mid = { 72, 103, 110 }, light = { 124, 163, 169 } },
				stones = { material = "SmoothPlastic", colors = { { 96, 140, 150 }, { 72, 112, 124 }, { 138, 176, 184 } } },
			},
			[3] = { -- Wafer Cliffs: a wafer biscuit (Max: "should resemble wafer"), the world chat's wafer-grid variant
				material = "SmoothPlastic", -- the stand-in's, only while the variant is missing
				color = { 200, 146, 92 },
				shade = { dark = { 104, 72, 50 }, mid = { 146, 104, 70 }, light = { 196, 148, 100 } },
				overlay = { image = "rbxassetid://117411626774989", studsPerTile = 4, transparency = 0 }, -- the stand-in: tile_overlay_v002 (soft), re-uploaded under SlopLab 2026-12-12
				-- art/world/textures/wafer_floor/WAFER_FLOOR_SETUP.md; Max uploaded the maps under SlopLab (2026-12-05) as
				-- Decals 115380749110482 (colour), 135149422986916 (normal), 133566439072328 (roughness); mapped by what
				-- each loads. These are the images behind them.
				variant = {
					name = "DFA_WaferFloor",
					base = "Sand",
					pattern = "Regular",
					studsPerTile = 8, -- 2-stud wafer squares
					colorMap = "rbxassetid://121544622565846",
					normalMap = "rbxassetid://107045804978301",
					roughnessMap = "rbxassetid://109657679465515",
				},
				stones = { material = "SmoothPlastic", colors = { { 233, 218, 191 }, { 222, 162, 100 } } },
			},
			[4] = { -- Glow Circuit: mid navy-grey basalt (the council found the floor near-black)
				material = "Basalt",
				color = { 137, 155, 197 },
				shade = { dark = { 72, 84, 115 }, mid = { 101, 116, 156 }, light = { 176, 197, 244 } },
				stones = { material = "SmoothPlastic", colors = { { 150, 168, 198 }, { 124, 142, 178 }, { 96, 116, 152 } } },
			},
			[5] = { -- Sudsy Springs: limestone a step darker and greyer than the mint walls (not seen in a throw yet: biome 5
				-- has no playable row)
				material = "Limestone",
				color = { 139, 172, 150 },
				shade = { dark = { 71, 110, 92 }, mid = { 100, 140, 119 }, light = { 153, 194, 167 } },
				stones = { material = "SmoothPlastic", colors = { { 224, 236, 231 }, { 229, 214, 249 }, { 210, 204, 232 } } },
			},
			[6] = { -- Ember Core: ash Basalt (Max, 2026-12-08: "Keep ash Basalt"; the world chat's first suggestion). An ash grey
				-- a step lighter than the near-black walls (#262020), so the cracks read: on screen about (117, 106, 103),
				-- floor to crack 3.43:1 (biomes 1-5: 3.26 to 7.20), floor to wall 3.06:1 (2.88 to 6.44); the palette
				-- note's method (part = on-screen / Basalt's 0.67), the crack the floor's colour x (1 - Drop.cracks.darken)
				material = "Basalt",
				color = { 174, 158, 152 },
				shade = { dark = { 90, 81, 78 }, mid = { 128, 116, 112 }, light = { 224, 203, 194 } },
				stones = { material = "SmoothPlastic", colors = { { 150, 140, 134 }, { 118, 108, 104 }, { 176, 92, 60 } } },
			},
			[7] = { -- Upside Outback: red-earth Sand (Max, 2026-12-09: "Red Sand"; the world chat's suggestion). On screen
				-- about (158, 78, 52) (part = on-screen / Sand's 0.9); estimated floor to crack 3.31:1, floor to the peach
				-- cliff 2.89:1. Shades and stones follow Ember Core's ratios (dark x0.52, mid x0.735, light x1.29).
				material = "Sand",
				color = { 176, 87, 58 },
				shade = { dark = { 92, 45, 30 }, mid = { 129, 64, 43 }, light = { 227, 112, 75 } },
				stones = { material = "SmoothPlastic", colors = { { 206, 132, 92 }, { 150, 84, 58 }, { 232, 196, 152 } } },
			},
			[8] = { -- Star Side: lunar blue-grey Slate (Max, 2026-12-09: "lunar Slate"). Lighter than the world chat's dark
				-- slate-blue, which measured about 1.25:1 against the navy walls (63, 76, 143) and read as Glow Circuit's
				-- floor. On screen about (140, 146, 170) (Slate's 0.8); estimated floor to crack 5.94:1, floor to wall 2.58:1.
				material = "Slate",
				color = { 175, 182, 212 },
				shade = { dark = { 91, 95, 110 }, mid = { 129, 134, 156 }, light = { 226, 235, 255 } },
				stones = { material = "SmoothPlastic", colors = { { 190, 196, 220 }, { 126, 134, 166 }, { 90, 210, 200 } } },
			},
			-- Biomes 9 and 10 (Max, 2026-12-11: "Dark rock 9 + lavender 10"; the world chat's entries, hand-over b09): the
			-- floor fills about half of every stop frame, so it steps away from the backdrop, dark under biome 9's bright
			-- cheese and light under biome 10's dark void. Shades follow Ember Core's ratios (x0.52 / x0.735 / x1.29); the
			-- stones' third colour is an accent. Biome 9's soil is also the crust over biome 10's top level. Estimated floor
			-- to crack: biome 9 about 2.4:1 (low: if the cracks do not show, lift toward 124, 120, 134), biome 10 4.3:1.
			[9] = { -- Cheddar Moon: dark moon rock Slate, a dark floor under the bright cheese
				material = "Slate",
				color = { 104, 100, 112 },
				shade = { dark = { 54, 52, 58 }, mid = { 76, 74, 82 }, light = { 134, 129, 144 } },
				stones = { material = "SmoothPlastic", colors = { { 124, 120, 134 }, { 80, 77, 88 }, { 226, 186, 72 } } }, -- the last: cheese crumbs
			},
			[10] = { -- Void Isles: light lavender Slate, a light floor under the dark void (read once biome 10 has a row)
				material = "Slate",
				color = { 158, 144, 200 },
				shade = { dark = { 82, 75, 104 }, mid = { 116, 106, 147 }, light = { 204, 186, 255 } },
				stones = { material = "SmoothPlastic", colors = { { 176, 164, 214 }, { 112, 100, 150 }, { 200, 90, 235 } } }, -- the last: the ore's violet
			},
		},
	},
	stones = {
		count = 46, -- flat stones set into the floor (seeded, the same layout every time)
		seed = 7,
		sizes = { 2, 3, 4 }, -- studs, square
		colors = { { 146, 132, 116 }, { 124, 112, 100 }, { 160, 148, 132 } }, -- grey-brown stone
		lift = 0.06, -- above the dirt, so the two never fight
		margin = 4, -- kept clear of the floor's edge
	},
	-- The shaded rim (V1, V3) and the shaded wall (V2): rings of colour just inside the pit wall, darkest at the floor.
	-- The dark part stays narrow (a wide dark area reads as mud in this bright world).
	shade = {
		dark = { 70, 44, 29 }, -- at the floor (the GUI's Topsoil)
		mid = { 92, 59, 39 }, -- (the GUI's SoilBottom)
		light = { 132, 88, 55 }, -- at the top (the GUI's SoilTop)
		inset = 0.1, -- the rings' face, studs inside the pit wall
		thickness = 0.5,
		rimHeight = 6, -- V1: the low rim
		rimBands = 4, -- its stepped bands (the lowest is the dark one)
		darkShare = 0.25, -- the share of the rim's height that is the dark colour (the bottom band)
		wallHeight = 120, -- V2: up the whole wall above the floor (a band is 128, its trim 8)
		wallBands = 10,
		-- false: the bands stand all round the floor (Max's picture: "shadows around the circle"; V2 then closes the
		-- view, as the test means it to). true: a band shows only where the world has a wall face behind it (a ray from
		-- the axis hits the world within wallReach of the wall), so it never fences off a terrace (FloorLooks.fitShade).
		-- Measured 2026-12-02: in Blossom Valley the floor's edge meets open terrace at the top and middle floors, so
		-- fitted bands showed 0 of 96 there; free-standing, the 6-stud rim hid the lower terrace's trees at the top.
		fitToWall = false,
		wallReach = 3,
		refitStuds = 1, -- the floor re-checks its bands after moving this far
	},
	-- V3: the smaller floor.
	small = {
		radius = 21, -- about a third of the pit's width (128)
		thickness = 6, -- its visible side is banded (dark at the bottom, light at the top)
		sideBands = 3,
		railHeight = 3,
		railPosts = 16, -- posts round the edge
		railPost = 0.6,
		railBar = 0.45,
		wood = { 172, 122, 78 }, -- the world's wood
		woodDark = { 128, 84, 52 },
		wallHeight = 12, -- an invisible wall at the edge, so nobody walks or jumps off
		keepIn = 3, -- a player is kept at least this far inside the edge (rides, falls)
	},
}

-- The ground to the walls (Max, 2026-12-02: "the walls for the biomes are not 'connected' to the dirt floor and u can
-- see through when looking at the side. Make it so that the walls connect to the levels on every biome"; Shared/
-- GroundFill). Your floor's ground runs from the pit's edge out to the biome's walls at its height, all the way round,
-- and a cap closes the sky under the deepest built biome. Drawn by your client only. On in the block-out; the
-- ReplicatedStorage attribute GroundFill (DevTools "GroundFill") switches it live.
--   rays          rays (and boxes) round the pit; probeHeight: studs above the floor's top they go out at
--   minWallWidth  a hit part narrower than this across (a trunk, a post, a sign) is not a wall: the ray goes on
--   embed         studs each box runs on into the wall; joinStuds: a box reaches as far as a farther neighbour
--                 within this many studs, so the steps between rays close inside the wall
--   maxRadius     no wall within this: the box stops here
GameConfig.GroundFill = {
	on = true,
	rays = 120,
	probeHeight = 0.6,
	minWallWidth = 6,
	maxRadius = 190,
	embed = 1.5,
	joinStuds = 14,
	overlap = 0.6, -- studs the ground starts inside the floor's edge
	thickness = 4,
	sink = 0.03, -- under the floor's top, so the two never fight where they overlap
	refitStuds = 1,
	capRadius = 260,
	capThickness = 8,
	capSink = 0.5,
	capColor = { 46, 36, 30 },
	-- The elevator notch in the pit wall (the world chat, 2026-12-02): due north (0 degrees), 8 studs wide, 6 deep, the
	-- full height of every band. Where a ray in it finds no wall, its back is the wall. keepClear: leave it open (for
	-- the elevator cage, if it ever runs in it; today the cage is scenery).
	notch = { angle = 0, width = 8, depth = 6, keepClear = false },
}

-- The dig bar (round 15; Max, 2026-12-02: "PERFECT gives a head start into the target biome, never past its floor;
-- BAD gives nothing; every result still starts the dig"). The SERVER judges the press: the marker's height is
-- (1 - cos(2 pi t / swingSeconds)) / 2, t seconds after it starts moving (Pure/DigBarMath; Gui/DigCharge draws the
-- same curve). The client reports t; the server accepts it only inside [heard - latencySeconds, heard], where heard
-- is how long after its start reply (plus startDelay) the press arrived. A faked perfect press gains no more than a
-- skilled one (the coax's rule A1).
--   zones      from the bottom: a press at height h is in the last zone whose `from` <= h
--   headStart  studs of free depth into the target biome, never past its floor (Pure/DigBarMath.startDepth).
--              Max, 2026-12-02: "make the bar go up to 20 and then do BAD GOOD GREAT and PERFECT", split 0 / 7 / 13 / 20.
GameConfig.DigBar = {
	swingSeconds = 1.8, -- the marker's whole swing, bottom to top and back (the bar is drawn with the same number)
	startDelay = 0.36, -- seconds from the start reply until the marker moves (Theme.Motion.digStartDelay)
	-- The bar presses itself after this long with no press. A whole number of swings (4 x 1.8), so the marker is at the
	-- bottom then and the press is BAD: not pressing must never pay (at 6 s it was GREAT; S1 play test, 2026-12-02).
	autoSeconds = 7.2,
	timeoutSeconds = 9, -- the server starts the dig as BAD if no press has come after this long
	latencySeconds = 0.6, -- a press may be judged up to this much earlier than the server heard it
	zones = {
		{ id = "Bad", from = 0, headStart = 0 },
		{ id = "Good", from = 0.40, headStart = 7 },
		{ id = "Great", from = 0.70, headStart = 13 },
		{ id = "Perfect", from = 0.88, headStart = 20 },
	},
}

-- The biome reveal (the world's reveal camera, art/world/research/phase3/reveal_spec_v001.md): once per biome per
-- player, the first time their floor passes the biome's ceiling.
GameConfig.Reveal = {
	seconds = 3.9, -- the shot's length (dive 1.2 + hold 1.8 + back 0.9 in the world's reveal data): swings wait this long
	creditLantern = true, -- the lantern gets these seconds back
}

-- The shovel drop: a BLOCK-OUT with two endings for Max to play and pick the core dig loop (2026-12-02; the dig
-- concepts note, "Max's picks" and "Shovel Drop in detail"; shaped after Max's two reference videos of a toss game:
-- the beats, the speed and the live readouts, never that game's names, art or layout). At the dig bar the camera is in
-- front of you with the shovel big in your hand; then you throw it down the pit. It smashes through a crust of dirt at
-- the top of each biome (drawn by this client only), whooshes through the biomes it passes, slows in the one it stops
-- in while the luck number climbs, and digs in with cracked ground.
--   ending  "off": step 1 as built (the floor-lift ride). "A", Shovel Drop: one animal bursts out where the shovel
--           stops (rolled by the server for that biome at the luck shown), its name fills in, and it rides back up
--           and lands beside you, so the next throw is ready at once. "B", the Shaft: you are taken down to a dirt
--           floor at that depth and dig on by hand as in step 1. DevTools "DropEnding" switches it live for every
--           player (a ReplicatedStorage attribute wins over this default).
--   reach   where a throw stops, in the deepest open level of the deepest open biome (or the one picked): `intoStuds`
--           under the level's top (`firstLevelStuds` in a biome's first level, under its ceiling), plus
--           Dig Power's progress toward the next biome's powerRequired times `powerShare` of the biome's height (the
--           deepest playable biome counts as full), plus the dig bar's head start (0 / 7 / 13 / 20) x `bonusScale`;
--           never past the biome's floor (Dive.denMargin). Pure/DropMath.reach.
--   luck    the luck-by-depth factor (the scripting plan's decision 10, ON while a drop ending is on): x(1 + perStud x
--           depth), times the biome row's own luck, under Luck.cap. A throw's animal and ending B's dens roll at it.
--   fall    seconds per stretch (Max's long-throw video: the near zones whoosh past, the time goes to the frontier):
--           crustSeconds to drill through each crust; passSeconds[i] to cross biome i on the way deeper (the last
--           entry serves deeper biomes); the biome just above the one it stops in at approachScale times that; and
--           the biome it stops in at frontierSeconds for the whole biome, times the share of it crossed, at least
--           frontierMin, slowing to frontierEndSpeed of its speed (it still hits hard). Pure/DropMath.timeline.
-- Numbers are first guesses for the block-out. Targets (master chat, 2026-12-02): about 2 s at the bar; one or two
-- biomes under about 6 s from the tap to the animal; the deepest up to about 12 s to the stop.
GameConfig.Drop = {
	-- Max's pick (2026-12-02, after playing the block-out): "A, Shovel Drop" is the core dig loop. "B" and step 1's
	-- hand dig ("off") stay in the code behind this switch.
	ending = "A",
	-- the readouts: "styled" = the GUI chat's Gui/DropHud (Max approved its look, G21, 2026-12-02; swapped in with D1),
	-- "greybox" = the block-out's own (kept as the fallback; also used when DropHud fails to load)
	hud = "styled",
	-- intoStuds: studs a stop lands under the top of its level at the least; firstLevelStuds: the same for a biome's first
	-- level, which starts under the crust (Max, 2026-12-05: "lets do first level", after a trial of 20 everywhere; the
	-- world chat found 10 left the stop in a 10-stud slot under the crust). Set it to intoStuds to undo.
	reach = { intoStuds = 10, firstLevelStuds = 20, powerShare = 0.6, bonusScale = 1 },
	luck = { perStud = 0.0135 }, -- x1 at the rim, about x8 at 520 studs (biome 4's floor)
	throwSeconds = 0.6, -- the throw, from the press to the shovel hitting the first crust
	fall = {
		crustSeconds = 0.15,
		passSeconds = { 0.5, 0.6, 0.7, 0.8 },
		approachScale = 1.6,
		frontierSeconds = 3.0,
		frontierMin = 1.2,
		frontierEndSpeed = 0.35,
	},
	crust = {
		holeApothem = 4.5, -- studs: the shaft it drills (the camera follows it through)
		liningBands = 4, -- the shaft's wall: dark brown at the bottom to light brown at the top (FloorLooks.shade)
		stones = 18, -- flat stones on each crust's top (the ground look, FloorLooks V4)
		chunks = 6, -- broken pieces left round the hole
	},
	floorLook = "V4", -- ending B's floor for the dive (the ground: no rim, a light biome tint)
	landSeconds = 0.9, -- the shovel digs in where it stops
	-- the cracked ground at the stop (Max, 2026-12-05: an image instead of the dark bars, and not the same one every time):
	-- one crack image flat on the floor, white on alpha, tinted a dark shade of the floor
	cracks = {
		-- VfxTextures name = its size factor; one is picked at random each stop (never the same twice running). The stop
		-- camera is about 2 studs over the ground, so thin lines vanish: only bold images read. Waiting for Max's upload
		-- (art/vfx/cracks/ground/, tested in play as EditableImages 2026-12-05): groundCrackStar = 1.1,
		-- groundCrackSplit = 1.05, groundCrackPlates = 1, groundCrackWeb = 1.05, groundCrackBurst = 1. Add each here
		-- once its id is in VfxTextures.
		images = { dropCrack = 1, craterNetwork = 1.05, craterCrack = 1.1 },
		size = { 22, 26 }, -- studs across the image before its factor (the crack fills 65-90% of it)
		darken = 0.86, -- how far the tint goes from the floor's colour to black (1 = black)
		transparency = 0,
		grow = 0.14, -- seconds the crack takes to spread out from the shovel (0 = at once; reduced motion skips it)
		growFrom = 0.3, -- the share of its size it starts at
		crater = 2.4, -- studs: the dark hole mark under the shovel, a radius (0 = none)
		craterImage = "puff", -- a VfxTextures name, tinted darker than the cracks
		craterDarken = 0.88,
	},
	shovelLength = 7, -- studs: the thrown shovel is scaled to this, so it reads from the camera above it
	revealDelay = 0.25, -- A: from the dig-in to the animal bursting out
	nameHoldSeconds = 1.0, -- A: once its name has filled in (a tap hurries it), the animal rides back up
	riseSeconds = 2.4, -- A: the ride back up through the biomes, in reverse
	homeSeconds = 0.6, -- A: from the top of the pit to beside you, landing with a thump
	besideSeconds = 2.2, -- A: it stands beside you this long, then goes to your plot
	keepTimeoutSeconds = 60, -- A: the server keeps the animal itself when the client never says the show is over
	skipAfter = 0.5, -- seconds after the throw before a skip works (the reveal's rule)
	banner = false, -- the GUI's BiomeBanner at each biome (it covered the shovel on phones; the top readout replaces it)
	bannerSeconds = 1.6,
	-- The dig moment (Max, 2026-12-05: "when the players press dig that animation plays then the shovel begins digging";
	-- "Yes on every dig"): on the dig bar's press the dig clip plays with the animation chat's DigCinematic (black bars,
	-- camera cuts, the game's guis hidden and put back), and the throw starts at the clip's hit, holdAfterHit later; the
	-- clip fades out and the cinematic hands the camera back there. The throw waits (hitAt + holdAfterHit) / speed
	-- seconds (0.95 s). The white flash follows the player's FlashingEffects setting (GameConfig.Settings); reduced
	-- motion skips the whole moment, as it skips the throw and the fall.
	cinematic = {
		on = true,
		-- the dig clip: ShovelDig, uploaded by Max under SlopLab (2026-12-05; 1.97 s, markers TakeOff 0.30, Dig 0.80) as
		-- 121844411527623, re-published by Max under SlopLab 2026-12-12 as 137517922640458 (Animation, checked by the master
		-- chat); the newer id is used. Empty: in Studio the KeyframeSequence ServerStorage[standIn] plays (registered for the
		-- test only; a live server cannot), elsewhere the camera alone
		clip = "rbxassetid://137517922640458",
		standIn = "ShovelDig",
		hitAt = 0.8, -- clip seconds: the blade goes into the ground (ShovelDig's "Dig" marker); the drop starts after it
		holdAfterHit = 0.15, -- clip seconds after the hit before the throw takes over (the impact and its flash read)
		speed = 1, -- the clip and the camera together
		clipFadeOut = 0.25, -- seconds the clip fades out over when the throw takes over
		-- [biome index] = { clip = "rbxassetid://...", hitAt = seconds }: a clip for digging into that biome (by the throw's
		-- target); missing keys use the ones above. Empty: Max wants one dig animation, ShovelDig (2026-12-05)
		byBiome = {},
	},
	-- The floor break (Max, 2026-12-07: "the WHOLE digging floor 'breaks' when the players presses dig and make it sync
	-- with the digging animation and ... when the shovel 'jumps' up"): from the dig clip's hit the whole resting floor
	-- (the slab down to biome 1's ceiling) cracks from the blade out, heaves as the shovel leaves the ground and falls away
	-- from the middle as it lands there; crust 1 is not drawn. This client only: the resting floor and your own floor are
	-- hidden for you (their collision stays, so everyone stays standing), a plate stays under every character in the pit,
	-- and the floor heals over healSeconds as the animal ends its ride up. The beats follow the dig moment: the heave at
	-- cinematic.holdAfterHit (the throw), the top at half of throwSeconds, the fall at throwSeconds. The effect is the VFX
	-- chat's Controllers/FloorBreak when it is in the game, else DropController's plain stand-in (FloorBreakStandIn).
	-- Off: the floor stays and crust 1 breaks as before. Needs the dig moment (cinematic.on); reduced motion skips both.
	floorBreak = {
		on = true,
		healSeconds = 0.3,
	},
	camera = {
		above = 10, -- studs above the shovel
		lateral = 14, -- studs off the axis (north) in an open biome, to see it; 0 inside a crust's shaft
		ramp = 26, -- studs over which it moves off and back onto the axis round a crust
		landDistance = 12, -- A: from the animal (at least; a big animal pushes it out)
		landHeight = 4,
		-- A: the stop camera's tilt in degrees (0 = the old view, about 15 down onto the animal). The camera swings down round
		-- the animal's middle by this much, so the view turns up the pit wall and the animal stays in the middle; it never
		-- goes under 1.5 studs over the ground (Max, 2026-12-05: "Yes, camera then fix"; the biome 5 council found the dirt
		-- covered about 65% of each stop frame). The world chat's DropShots uses the same value.
		landTilt = 15,
		-- A: studs the stop camera moves to its left (the side away from the depth bar), still looking at the animal, so
		-- the animal no longer stands on the camera's line to the biome's landmark. A trial (Max, 2026-12-05: "Yes, try
		-- both"); 0 is the view before it.
		landSide = 5,
		fieldOfView = 70, -- the reveal's
		-- at the bar: in front of you and well to the side (a three-quarter view), so the throw flies past the camera
		windup = { distance = 6, side = 8, height = 2 },
	},
	debris = {
		burst = 18, -- pieces flung out of each crust the shovel breaks
		trailEvery = 0.05, -- seconds between bits falling round the shovel
		maxLive = 56,
		gravity = 110,
		life = 1.1,
		speed = { 14, 34 },
		sizes = { 0.5, 1.6 },
		biomeShare = 0.65, -- of each burst and of the trail, the share in the biome's own material (the rest is dirt)
		-- The biome's own material, so the debris says where you are (placeholders by biome index; coloured parts only).
		byBiome = {
			{ kind = "petal", colors = { { 255, 168, 204 }, { 255, 214, 232 }, { 236, 120, 168 } } }, -- Blossom Valley
			{ kind = "shard", colors = { { 120, 220, 232 }, { 170, 140, 240 }, { 214, 248, 255 } } }, -- Crystal Falls
			{ kind = "crumb", colors = { { 232, 196, 146 }, { 196, 150, 100 }, { 248, 228, 196 } } }, -- Wafer Cliffs
			{ kind = "chip", colors = { { 60, 118, 220 }, { 36, 54, 84 }, { 110, 226, 255 } } }, -- Glow Circuit
			-- Sudsy Springs (the world chat, 2026-12-02; shows once biome 5 is built): soap bars in white and the foam shade
			-- #D2CCE8 (was lilac #D0AAFC, too close to Crystal Falls' accent; the world chat, 2026-12-05), violet bath-bomb
			-- crumbs and white foam puffs (balls); no water, nothing see-through. `mix` picks a kind by weight.
			{ mix = {
				{ kind = "soap", weight = 50, colors = { { 244, 250, 247 }, { 210, 204, 232 } } },
				{ kind = "crumb", weight = 15, colors = { { 143, 69, 216 } } },
				{ kind = "foam", weight = 35, colors = { { 244, 250, 247 } } },
			} },
		},
	},
}

---------------------------------------------------------------------------
-- The player's own settings (SettingsService saves them in the "Settings" slice and publishes each as the player
-- attribute Setting_<name>). Each key is a setting and its default; a value sent must have the default's type.
-- FlashingEffects (Max, 2026-12-05: "Keep the flash but add a setting for the people that have Epilepsy"): off, the
-- dig cinematic draws no white flash. The Settings screen's switch for it is the GUI chat's (S3 wires the screen,
-- and adds the screen's other rows here).
-- CameraShake (Max, 2026-12-05, approving the screen's CAMERA SHAKE row, "Shakes when you dig and catch": "Yes, both
-- shakes"): off, no camera shake from the game: the dig cinematic's, the drop's (a crust smashed, the animal's thump
-- home) and the catch effects' (FxKit.shake).
---------------------------------------------------------------------------
-- S3 (2026-12-07): the Settings screen's other rows (GUI round 28, approved G30) are saved too. Music and Sounds are
-- volumes 0..1 (`ranges`), Graphics one of `choices.Graphics`; the server refuses anything else.
--   Music, Sounds     the SoundGroups' volume on the client (Sfx.setVolume), times the bus level in AudioConfig
--   Graphics          the game's own effects level (Roblox's own graphics level is the player's, in the Roblox menu)
--   OthersEffects     other players' drops and bursts
--   QuickReveals      shorter catch animations
--   ServerMessages    the server-wide announcement of other players' rare catches
GameConfig.Settings = {
	defaults = {
		FlashingEffects = true,
		CameraShake = true,
		Music = 0.8,
		Sounds = 1,
		Graphics = "High",
		OthersEffects = true,
		QuickReveals = false,
		ServerMessages = true,
		-- the biome picker's ALWAYS DEEPEST (GUI round 32, Max approved G38 2026-12-07): on, every throw goes to the
		-- deepest open biome and follows a new one when it opens; a pick of a shallower biome turns it off
		AlwaysDeepest = true,
	},
	ranges = {
		Music = { 0, 1 },
		Sounds = { 0, 1 },
	},
	choices = {
		Graphics = { "Low", "Medium", "High" },
	},
	-- S3b (2026-12-10), what the rows do (client only). GRAPHICS: High is the game as built; Medium runs particle
	-- emitters at mediumParticleShare of their rate and turns light shadows off; Low runs them at lowParticleShare and
	-- also turns off global shadows, bloom and sun rays (Controllers/GraphicsQuality). QUICK REVEALS: a catch below
	-- `below` (Common to Rare) shows its whole name nameAfter seconds after it pops out, holds it holdSeconds and rides
	-- home in riseShare of Drop.riseSeconds (DropController; in the 2026-12-10 test a shorter hold and typing alone saved
	-- 0.1 s of a 9 s throw); `below` and rarer always play in full. OTHERS' EFFECTS off: no chunks from other players'
	-- boulders, no rebirth pillars over their plots (yours always show).
	graphics = { mediumParticleShare = 0.75, lowParticleShare = 0.5 },
	quickReveals = { below = "Epic", nameAfter = 0.3, holdSeconds = 0.6, riseShare = 0.5 },
}

-- S3, the GUI wiring (2026-12-07). styledHud: the GUI chat's HUD (Gui/Hud, through HudScreen) replaces the greybox
-- stats, button columns, Dig Power bar and DIG button; false brings the greybox back. Everything else here is a
-- display number for the wiring, not gameplay.
GameConfig.Gui = {
	styledHud = true,
	-- how often the HUD re-reads the caught-animal count for the INDEX badge after a catch (seconds; Burrow.Index)
	indexRefreshSeconds = 3,
	-- touch screens: the HUD hides while a panel is open (the panels fill a phone's screen and the HUD under the dim
	-- still took taps in the preview)
	hideHudUnderPanelsOnTouch = true,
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
	-- D2 (Max, 2026-12-02: "Also add more mutations like lava, toxic and etc."; Electric, Shadow and Cosmic approved the
	-- same day, "Yes, add all three"): five new rows, PLACEHOLDER chances and incomes for Max to tune. Today's six keep
	-- theirs; the plain outcome went from 88 to 85.1. Listed by income. Each one's sky event (GameConfig.SkyEvents)
	-- multiplies its chance while it runs.
	-- Silver and Ruby (Max, 2026-12-07 through the master chat, "Go with your picks"): their looks are the animals chat's
	-- (StudAnimals VariantConfig); chances and incomes are PLACEHOLDERS sitting between their neighbours (Silver rarer
	-- than Golden and paying a little more; Ruby between Diamond and Shadow). The plain outcome gave up 1.9 (85.1 to 83.2).
	{ id = "None", name = "", weight = 83.2, income = 1, lucky = false },
	{ id = "Muddy", name = "Muddy", weight = 5, income = 1.5, lucky = false, color = { 110, 80, 50 } },
	{ id = "Frozen", name = "Frozen", weight = 3, income = 2, lucky = false, color = { 170, 220, 255 } },
	{ id = "Golden", name = "Golden", weight = 2, income = 3, lucky = false, color = { 255, 200, 40 } },
	{ id = "Silver", name = "Silver", weight = 1.5, income = 3.2, lucky = false, color = { 200, 206, 220 } },
	{ id = "Lava", name = "Lava", weight = 1, income = 3.5, lucky = false, color = { 255, 90, 30 } },
	{ id = "Toxic", name = "Toxic", weight = 1, income = 3.5, lucky = false, color = { 130, 230, 40 } },
	-- Neon's colour matches its approved stud look (hot pink; the animals chat, 2026-12-02: a mint Neon rendered cyan like
	-- Diamond, and green would now sit beside Toxic). Was { 60, 255, 140 }.
	{ id = "Neon", name = "Neon", weight = 1.2, income = 4, lucky = false, color = { 255, 40, 200 } },
	{ id = "Electric", name = "Electric", weight = 0.5, income = 5, lucky = false, color = { 255, 230, 60 } },
	{ id = "Diamond", name = "Diamond", weight = 0.6, income = 6, lucky = false, color = { 190, 240, 255 } },
	{ id = "Ruby", name = "Ruby", weight = 0.4, income = 6.5, lucky = false, color = { 224, 20, 60 } },
	{ id = "Shadow", name = "Shadow", weight = 0.3, income = 7, lucky = false, color = { 70, 50, 100 } },
	{ id = "Rainbow", name = "Rainbow", weight = 0.2, income = 10, lucky = false, color = { 255, 90, 200 } },
	{ id = "Cosmic", name = "Cosmic", weight = 0.1, income = 15, lucky = false, color = { 150, 90, 255 } },
}

---------------------------------------------------------------------------
-- D2, the sky (Max approved, 2026-12-02: "Yes, all four"). One clock for every server, from the server time
-- (Workspace:GetServerTimeNow(), UTC everywhere): nothing is sent, every server and client works out the same phase
-- and the same sky event from the same moment (Shared/Sky, Pure/SkyClock, Pure/SkyEvents). PLACEHOLDERS to tune.
--   Sky.epoch          when day 0 began (2026-12-01 00:00 UTC); a day starts with dawn
--   Sky.phases         in order, seconds each (dawn 2, day 12, dusk 2, night 4 minutes: a 20-minute day) and the
--                      Lighting.ClockTime the phase runs across (night runs 19 to 29, i.e. to 5 the next morning)
--   Sky.standInLight   true: at the surface, AmbienceController takes Lighting.ClockTime from the clock instead of the
--                      surface preset (the biomes keep their own light) until the world chat's sky presets take over
---------------------------------------------------------------------------
GameConfig.Sky = {
	epoch = 1796083200,
	phases = {
		{ id = "Dawn", seconds = 120, clock = { 5, 7 } },
		{ id = "Day", seconds = 720, clock = { 7, 17 } },
		{ id = "Dusk", seconds = 120, clock = { 17, 19 } },
		{ id = "Night", seconds = 240, clock = { 19, 29 } },
	},
	standInLight = true,
}

-- Lucky Hour (Max, 2026-12-02: picked over the Rainbow Carrot, "Lucky Hour boost"): x`multiplier` luck on every throw
-- for `seconds`, the game's first paid item (a luck modifier, so a paid random item: odds before and after shown before
-- the prompt, PolicyService gate failing closed, price only from Roblox, one grant per receipt). PLACEHOLDERS to tune.
--   multiplier       must fit Luck.boostRoom: the luck cap keeps exactly that room above the best coin luck
--   seconds          one purchase (or one free reward); counts down only while the player is in the game
--   productKey       the Developer Product's key in LihFolkConfig.Receipts.products (its id is 0 until Max creates it)
--   maxPaidSeconds   the prompt refuses a purchase that would put more paid time than this in the bank
--   freeEveryThrows  every this many throws, everyone gets the same time free (the free way to earn it; 0 = none)
-- One x2 at a time (Pure/LuckyMath): paid time first, free time after; never x4. LuckyHourService.
GameConfig.LuckyHour = {
	-- Players see it as "Lucky Boost" (Max, 2026-12-18). The key, the product key and the save slice keep the
	-- name LuckyHour, so product ids and saved data do not change.
	-- On (Max, 2026-12-02: "Yes, both": Lucky Hour as built, and a rainbow snack beside it). false switches it off: then
	-- comment its product out of LihFolkConfig.Receipts too (Receipts.Start refuses a product with no grant).
	enabled = true,
	multiplier = 2,
	seconds = 900,
	productKey = "LuckyHour",
	maxPaidSeconds = 14400,
	freeEveryThrows = 200,
	saveEverySeconds = 10,
}

-- Sky events. The day has two slots; each starts `at` seconds into the day and lasts `seconds`; its event is picked by
-- weight from the events allowed in that slot's phase (`when`: "Day", "Night" or "Any"), from a seeded Random for that
-- slot's number, never the same event as the event before. While it runs, its mutation's weight is multiplied by
-- `boost` and the table is normalised again (the plain outcome shrinks a little). The roll, the Odds panel and the
-- drop's luck card all read the event running at that moment. No paid way to start one.
-- 2026-12-19 (Max, via the master: rarer, "spawn seperate" on each server, "not 4x"; option B for launch): an event
-- runs on one slot in `every` only (5: about one every 50 minutes, 3 minutes long, by day and by night in turn;
-- `every` must be odd while there are two slots), and each server picks its own phase and seed at start (Shared/Sky),
-- so servers run different events at different times. `seed` is only the fallback before a client has the server's.
-- `boost` was 4. Max's full design (a random 40-80 minute gap per server) is for after launch.
GameConfig.SkyEvents = {
	boost = 2.5,
	every = 5,
	-- round 27 (G31, 2026-12-05): the GUI chat's sky screens are wired (SkyController's pill, the event banner, the dig
	-- tag and badge, the Odds event row). false: SkyStandIn's greybox event line instead, and none of those
	styled = true,
	seed = 20261202,
	slots = {
		{ at = 420, seconds = 180, when = "Day" }, -- 7:00 to 10:00 into the day (the day runs 2:00 to 14:00)
		{ at = 990, seconds = 180, when = "Night" }, -- 16:30 to 19:30 (the night runs 16:00 to 20:00)
	},
	events = {
		{ id = "MudRain", name = "Mud Rain", mutation = "Muddy", when = "Any", weight = 1 },
		{ id = "Blizzard", name = "Blizzard", mutation = "Frozen", when = "Any", weight = 1 },
		{ id = "GoldenHour", name = "Golden Hour", mutation = "Golden", when = "Day", weight = 1 },
		{ id = "LavaMoon", name = "Lava Moon", mutation = "Lava", when = "Night", weight = 1 },
		{ id = "ToxicFog", name = "Toxic Fog", mutation = "Toxic", when = "Any", weight = 1 },
		{ id = "Aurora", name = "Aurora", mutation = "Neon", when = "Night", weight = 1 },
		{ id = "Thunderstorm", name = "Thunderstorm", mutation = "Electric", when = "Any", weight = 1 },
		{ id = "Starlight", name = "Starlight", mutation = "Diamond", when = "Night", weight = 1 },
		{ id = "Eclipse", name = "Eclipse", mutation = "Shadow", when = "Day", weight = 1 },
		{ id = "RainbowSky", name = "Rainbow Sky", mutation = "Rainbow", when = "Day", weight = 1 },
		{ id = "MeteorShower", name = "Meteor Shower", mutation = "Cosmic", when = "Night", weight = 1 },
	},
}

GameConfig.Sizes = {
	{ id = "Tiny", name = "Tiny", weight = 15, income = 0.7, scale = 0.6, lucky = false },
	{ id = "Normal", name = "", weight = 69.445, income = 1, scale = 1, lucky = false },
	{ id = "Big", name = "Big", weight = 12, income = 1.5, scale = 1.4, lucky = false },
	{ id = "Huge", name = "Huge", weight = 3, income = 3, scale = 2, lucky = false },
	-- D3 (2026-12-05): the rare sizes, about 1 in 200, 1 in 2,000 and 1 in 20,000 (Normal gave up 0.555). PLACEHOLDERS.
	{ id = "Massive", name = "Massive", weight = 0.5, income = 5, scale = 2.4, lucky = false },
	{ id = "Colossal", name = "Colossal", weight = 0.05, income = 10, scale = 2.8, lucky = false },
	{ id = "Titan", name = "Titan", weight = 0.005, income = 25, scale = 3.3, lucky = false },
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
	-- The Rainbow Cake (Max, 2026-12-02: "Yes a rainbow cake should be the 100x luck with full digging bar"): Robux only
	-- (`robux`: never sold for coins), not in SnackOrder (outside the coin ladder's checks, and kept through a rebirth).
	-- On the one throw it is armed for, the luck is the usual luck (capped at Luck.cap) x `luck`, with the cap lifted to
	-- Luck.cap x `luck` for that throw only (`liftsCap`), and the dig bar's press counts as PERFECT (`perfectBar`) within
	-- the levels already opened. Two stacks with the same effect: RainbowCake is bought (paid: refused for an account
	-- that may not use paid random items), RainbowCakeFree is earned (GameConfig.RainbowCake.freeEveryThrows), so every
	-- account can use the free ones.
	RainbowCake = { name = "Rainbow Cake", paid = true, robux = true, price = 0, luck = 100, liftsCap = true, perfectBar = true },
	RainbowCakeFree = { name = "Rainbow Cake", paid = false, robux = true, price = 0, luck = 100, liftsCap = true, perfectBar = true },
}

-- The Rainbow Cake's product and its free way to earn it (the paid-item rules: odds before the prompt, PolicyService gate
-- failing closed, price only from Roblox, one grant per receipt). PLACEHOLDERS to tune.
--   productKey       its Developer Product's key in LihFolkConfig.Receipts.products (id 0 until Max creates it)
--   freeEveryThrows  every this many throws, a free RainbowCakeFree for everyone (about every 10 hours of play)
--   maxOwned         the prompt refuses a purchase past this many cakes (bought and free together)
--   packs            round 24 (Max, 2026-12-05): packs of more cakes, each its own Developer Product with the same rules
--                    as the single cake (a paid random item); a pack only adds `count` cakes to the bought stack
GameConfig.RainbowCake = {
	productKey = "RainbowCake",
	paidId = "RainbowCake",
	freeId = "RainbowCakeFree",
	freeEveryThrows = 1000,
	maxOwned = 99,
	packs = {
		{ count = 3, productKey = "RainbowCake3" },
		{ count = 10, productKey = "RainbowCake10" },
	},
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

-- Each shovel's rarity, by tier (the SHOVEL SHOP's card colour and its rarity line; round 16 of the GUI drafts). The same
-- names as the tags above; display only.
GameConfig.ShovelRarity = {
	"Common", "Common", "Common", "Common",
	"Uncommon", "Uncommon", "Uncommon", "Uncommon",
	"Rare", "Rare", "Rare", "Rare",
	"Epic", "Epic", "Epic", "Epic",
	"Legendary", "Legendary", "Legendary", "Legendary",
	"Mythic", "Mythic", "Mythic",
	"Secret",
}
assert(#GameConfig.ShovelRarity == #GameConfig.Shovels, "GameConfig.ShovelRarity: one rarity per shovel")

-- D3 (rarestFirst): the ladder stretched so the top shovel is Roll.shovelTop (x10 -> x15), x1 staying x1:
-- luck ^ (ln shovelTop / ln oldTop), two decimals. Tiers keep their saved index; ranked keeps the x1 to x10 above.
if GameConfig.Roll.mode == "rarestFirst" then
	local oldTop = GameConfig.Shovels[#GameConfig.Shovels].luck
	local power = math.log(GameConfig.Roll.shovelTop) / math.log(oldTop)
	for _, shovel in GameConfig.Shovels do
		if shovel.luck > 1 then
			shovel.luck = math.floor(shovel.luck ^ power * 100 + 0.5) / 100
		end
	end
end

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

-- Phase D1, the throw loop (Max approved, 2026-12-02: "Backpack (in the cage's place) and Habitat (in the lantern's
-- place) are the new things to buy"). The hand dig (Drop.ending "off" or "B") still uses Lanterns and Cages.
--   Backpacks  room for animals off the plot (they earn nothing there; Pure/PlotMath). With the plot's spots and the
--              backpack both full, a throw is refused until there is room (nothing is sold on its own).
--   Habitats   the plot's income: every animal on it earns x`income` (about x1.1 a tier). Kept through a rebirth, like
--              all gear.
-- Bought in order with coins (Gear.Upgrade "Backpack" / "Habitat"); the best one owned is always in use. PLACEHOLDER
-- prices from economy sim v2 (src/Dev/EconomySimV2, 2026-12-02): cheap first tiers, and the Wagon, Sanctuary and
-- Paradise pulled down (3M, 2.5M, 15M before) to fill the 20-30 minute stretch, where the longest wait between buys was
-- 3:17 (now 2:45 p50).
GameConfig.Backpacks = {
	{ id = "Pouch", name = "Pouch", price = 0, size = 10 },
	{ id = "Satchel", name = "Satchel", price = 150, size = 15 },
	{ id = "Rucksack", name = "Rucksack", price = 1200, size = 20 },
	{ id = "ExplorerPack", name = "Explorer Pack", price = 15000, size = 30 },
	{ id = "Trunk", name = "Travel Trunk", price = 250000, size = 45 },
	-- 1,600,000 (was 2,000,000) and the Marble boulder 900,000 (was 1,100,000), 2026-12-18: with the fence ladder
	-- (Burrow.roomPrices) no fence is bought between 4 and 54 min, and the longest wait between buys in the first
	-- 30 min rose to 3:19 (the D1 target is 3:00). These two fill the gap: 2:55 (economy sim v2, typical bot).
	{ id = "Wagon", name = "Animal Wagon", price = 1600000, size = 60 },
}

GameConfig.Habitats = {
	{ id = "Dirt", name = "Dirt Patch", price = 0, income = 1 },
	{ id = "Grass", name = "Grass Patch", price = 300, income = 1.1 },
	{ id = "Garden", name = "Garden", price = 2000, income = 1.21 },
	{ id = "Meadow", name = "Meadow", price = 12000, income = 1.33 },
	{ id = "Grove", name = "Grove", price = 70000, income = 1.46 },
	{ id = "Pond", name = "Pond Garden", price = 400000, income = 1.61 },
	{ id = "Sanctuary", name = "Sanctuary", price = 1300000, income = 1.77 },
	{ id = "Paradise", name = "Animal Paradise", price = 6000000, income = 1.95 },
}

---------------------------------------------------------------------------
-- Digging
--   studs per swing = (biome.to - biome.from) / biome.swings  (about 1)
--   Dig Power opens biomes (Biomes.powerRequired); it does not change speed.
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
		{ id = "Marble", name = "Marble", price = 900000, perSmash = 10, color = { 235, 228, 240 } }, -- was 1,100,000 (2026-12-18: Backpacks, Wagon)
		{ id = "Basalt", name = "Basalt", price = 3400000, perSmash = 18, color = { 70, 72, 85 } },
		{ id = "Obsidian", name = "Obsidian", price = 10000000, perSmash = 30, color = { 40, 30, 50 } },
		{ id = "Jade", name = "Jade Boulder", price = 20000000, perSmash = 55, color = { 70, 190, 130 } },
		{ id = "Meteorite", name = "Meteorite", price = 40000000, perSmash = 90, color = { 120, 60, 160 } },
		{ id = "Comet", name = "Comet Rock", price = 160000000, perSmash = 160, color = { 170, 220, 255 } },
		{ id = "Starfall", name = "Starfall", price = 640000000, perSmash = 280, color = { 255, 215, 110 } },
		{ id = "Nebula", name = "Nebula Rock", price = 2600000000, perSmash = 500, color = { 190, 90, 255 } },
		-- biomes 7 and 8 (Max, 2026-12-09 through the master chat: "Option B + 2 boulders"): the ladder's own step (price
		-- x4, Dig Power x1.8, as Comet to Starfall to Nebula). Without them no level step above about 450k (3 minutes of
		-- Nebula) is ever trained in the economy sim, and every rebirth resets Dig Power.
		{ id = "Quasar", name = "Quasar Rock", price = 10400000000, perSmash = 900, color = { 80, 230, 220 } },
		{ id = "Supernova", name = "Supernova", price = 41600000000, perSmash = 1600, color = { 255, 120, 70 } },
		-- biome 9, Cheddar Moon (Max, 2026-12-11 through the master chat: "B, two boulders", "Keep the names"): the same
		-- step. With Moon Rock alone level III is never trained and the reopen rule fails (424 s). The ids are the GUI's
		-- image keys (boulder_MoonRock, boulder_MoonCheese).
		{ id = "MoonRock", name = "Moon Rock", price = 166400000000, perSmash = 2900, color = { 215, 205, 120 } },
		{ id = "MoonCheese", name = "Moon Cheese", price = 665600000000, perSmash = 5200, color = { 250, 175, 40 } },
		-- biome 10, Void Isles (Max, 2026-12-12 through the master chat: "Amethyst + Void Heart"): the same step again, in
		-- the biome's colours (its accent, the Dusk Fleck ore's #D93CFF, and its wall #4E2E7C). The ids are the GUI's image
		-- keys (boulder_Amethyst, boulder_VoidHeart).
		{ id = "Amethyst", name = "Amethyst", price = 2662400000000, perSmash = 9400, color = { 217, 60, 255 } },
		{ id = "VoidHeart", name = "Void Heart", price = 10649600000000, perSmash = 16900, color = { 78, 46, 124 } },
	},
}

---------------------------------------------------------------------------
-- Dive
---------------------------------------------------------------------------

GameConfig.Dive = {
	-- A dive starts in the pit (Pit.startHeight), not at a dig site: the old siteRadius is gone (S1, 2026-12-02).
	ascendSeconds = 2.5, -- the ride back up to the resting floor, on your own floor
	cooldownSeconds = 1, -- between dives
	endWhenCageFull = true, -- a full cage carries the player up at once
	denJitter = 0.3, -- dens sit within +-30% of their spacing of their even position
	firstDenAt = 0.6, -- the first den of a biome sits at this share of its spacing below where the dig starts
	denMargin = 1, -- studs kept clear of dens above a biome's floor
	-- Target biome: the player picks any biome their Dig Power has opened (default: the deepest). Their floor carries
	-- them to its top for free, and the dive can never pass the bottom of the deepest open biome.
	rideSeconds = 2, -- the free ride down to the chosen biome (and down a dig bar head start); the lantern starts after it
	headStartRideSeconds = 0.6, -- the ride down a dig bar head start in biome 1 (deeper biomes take rideSeconds)
	skipAllowanceSeconds = 1, -- per skipped den, in the check that the starter lantern can cross every biome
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
	classByRarity = { Common = "Easy", Uncommon = "Easy", Rare = "Tricky", Epic = "Tricky", Legendary = "Wild", Mythic = "Wild", Secret = "Wild", Divine = "Wild", Celestial = "Wild" },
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

-- Fence levels (Max, 2026-12-18, for the launch of Dec 20: "For each upgrade they can equip 2 more pets. Max pets are 20
-- so level 1 is max 10 pets"): the plot's space is still saved as Burrow.Rooms x animalsPerRoom, now 5 to 10 "rooms" of
-- 2, so 10, 12, 14, 16, 18 and 20 animals. Fence level = Rooms - startRooms + 1 (GearMath.fenceLevel), 1 to 6; each
-- level has its own fence look on the plot (GameConfig.Plot.fences). The levels are bought with coins in order and kept
-- through a rebirth (decision Q8), as rooms were. Before 2026-12-18: 2 rooms of 3 to start, 8 more, 6 to 30 animals.
GameConfig.Burrow = {
	startRooms = 5,
	animalsPerRoom = 2,
	heldSeconds = 45, -- how long haul animals wait when the burrow is full
	-- Price of each fence level after the first, in order (level 2 to level 6). maxRooms = startRooms + #roomPrices.
	-- Max, 2026-12-18 ("C, cheap first fence"): level 2 early (about 3.5 min in), then mid-to-late game: level 3 in the
	-- first life, level 4 after about 2 rebirths, level 5 after about 4, level 6 after about 7 (economy sim v2, typical
	-- bot). Late income reaches billions per second, so the top levels cost billions to trillions.
	roomPrices = { 3000, 20000000, 600000000, 12000000000, 2500000000000 },
}

---------------------------------------------------------------------------
-- Plots (phase S2, Max 2026-12-05 "Build it now"). Plot space is still saved as Burrow rooms x animalsPerRoom
-- (6 to 30, decision 5); schema 2 at S5 renames it. Every position below is in a plot's own frame: origin on the
-- paddock's ground at its centre, -Z towards the pit, +X to the right when facing the pit (WorldMap.PlotFrame). The
-- numbers were measured on the world's plot template in the dev place (2026-12-05: paddock 64 x 48, 12 spot markers
-- 14 studs apart, Expansion1 and Expansion2 64 x 22 behind the paddock, cliffs from about 80 studs behind it).
---------------------------------------------------------------------------

GameConfig.Plot = {
	-- plot space at which Expansion1 / Expansion2 open (decision 5). Since the fence levels (2026-12-18) a plot holds 20
	-- at most: the paddock's 12 spots, then Expansion1 from 14 (fence level 3); Expansion2 never opens.
	expansionAt = { 13 },
	-- Fence levels (2026-12-18): level 1 is the plot template's own fence (its parts tagged `tag`, else named FencePost or
	-- Fence<Back|Left|Right|Front...>); level n >= 2 is ServerStorage[folder]["Level" .. n], a Model in the plot's own
	-- frame (pivot on the paddock's ground at its centre, -Z towards the pit), cloned into the plot in place of the
	-- template's fence. The gate stays the same on every level. A missing level keeps the template's fence (reported once).
	-- `animation`: the client's build-in when a level is bought. "build" is the fence animation chat's FenceBuild
	-- (Controllers/FenceBuild, 4.4 s: dust, every piece rises in turn from the gate, sparkles, the hit with a flash, a
	-- light column at the gate and a ring over the grass; numbers in `build`). "pop" is game code's plain pop-in (the
	-- pieces pop up from the gate outwards over `popSeconds`, then a white flash). FenceController falls back to "pop"
	-- if FenceBuild fails to start. Dec 20 choice: "build" if it passes game code's check in the dev place with the
	-- real fence models by Sat 2026-12-19 10:00, else "pop".
	fences = {
		folder = "PlotFences",
		tag = "PlotFence",
		animation = "build",
		popSeconds = 0.8,
		-- FenceBuild's numbers (from art/world/props_stud/fence_anim/FenceBuildConfig.luau, 2026-12-18). Times are
		-- seconds from the buy; the hit (T) is when the gate slams down. Sizes are studs. Colours are { r, g, b }.
		build = {
			-- how pieces are hidden before they rise: "LocalTransparencyModifier" in the game (client only)
			hideWith = "LocalTransparencyModifier",
			-- beat 1, anticipation (0 - 0.45 s): dust round the plot, the old fence sinks (only when passed), the gate shivers
			dust = { at = 0.02, perSide = 8 },
			sink = { from = 0, seconds = 0.35 },
			shiver = { from = 0.15, to = 0.45, amp = 0.12, hz = 22 },
			-- beat 2, the build (0.45 - 2.67 s): a piece starts at from + key * span (key 0 at the gate, 1 at the back
			-- middle), rises its own height + `below` with an overshoot over `rise` and pops at `popAt` of its rise.
			-- `cluster`: parts whose centres lie this close (studs, seen from above) rise as one piece; `groupTol`: pieces
			-- this close in angle (radians) round the plot's middle share one beat (a mirrored pair).
			build = { from = 0.45, span = 2.0, rise = 0.22, below = 0.5, popAt = 0.45, sparks = 4, dust = 2, pool = 8, cluster = 2.5, groupTol = 0.03 },
			-- beat 3, the hit: the gate hops (only when a gate Model is passed) and slams at T = hop.hit; a fence piece whose
			-- name contains "Gate" drops from `heroDrop` studs above instead
			hop = { up = 2.55, top = 2.8, hit = 2.92, height = 1.4 },
			heroDrop = 8,
			flash = { fill = 0.45, outline = 0.1, seconds = 0.35 },
			column = { needles = 14, glow = true, glowUp = 18, glowSize = 6, glowSquash = 1.6 },
			ring = { r0 = 22, r1 = 62, seconds = 0.7, lift = 0.08 },
			pool = { size = 34, seconds = 0.35 },
			sparkle = { perSide = 10 },
			gateDust = 10,
			-- beat 4, settle: everything home and cleaned up
			done = 4.4,
			-- particle sizes (half the drawn width), for a camera about 60 studs from the plot
			sizes = { spark = 2.4, sparkHot = 1.6, dust = 2.6, sideSpark = 2.6, needle = 2.8, gateDust = 3.2 },
			-- colours: each level's `main` is the ring, the column and half the sparkles; `ink` a dark edge under the ring
			hot = { 255, 250, 235 },
			dustColor = { 250, 244, 228 },
			default = { main = { 255, 210, 80 } },
			levels = {
				[2] = { main = { 255, 210, 80 } }, -- sunny yellow
				[3] = { main = { 255, 150, 50 } }, -- lantern orange
				[4] = { main = { 255, 120, 190 } }, -- blossom pink
				[5] = { main = { 70, 210, 255 }, ink = { 10, 60, 120 } }, -- crystal cyan
				[6] = { main = { 255, 196, 50 } }, -- gold
			},
			-- VfxTextures names
			textures = { spark = "star4", dust = "puff", glow = "glow", ringShock = "ringShock", ringGlow = "ringGlow" },
		},
	},
	-- where animals may stand: the paddock, then each expansion once open (x1, x2, z1, z2)
	paddock = { -30, 30, -22, 22 },
	expansions = { { -30, 30, 26, 46 }, { -30, 30, 50, 70 } },
	-- giants (an animal that fits nowhere above): side-on, facing the pit, behind the paddock inside the plot's own
	-- wedge, never over a neighbour, a path or the cliffs; over the fence and the expansions is allowed (decision 6)
	giants = { -50, 50, 26, 84 },
	spots = { x = { -21, -7, 7, 21 }, z = { -13, 0, 13 } }, -- the 12 AnimalSpot markers, rows front to back
	spotFits = 12, -- an animal whose footprint fits in this square takes one of the 12 spot markers
	gap = 1, -- studs kept clear round every animal
	cell = 2, -- the layout grid, in studs
	-- a giant too big for the room left in the giants' area is shown smaller, in giantStep steps, never below
	-- giantMinScale (a Huge Core Dragon is about 170 studs long: two Huge giants need about 0.15 to stand side by side)
	giantMinScale = 0.1,
	giantStep = 0.05,
	-- the plot's own props, kept clear (x, z, width, depth): trough, hay, pond, shade tree
	blockers = { { -21, -20, 9, 5 }, { 23.5, -19.3, 7, 7 }, { 26.5, 19, 12, 10 }, { -26.5, 18.5, 13, 11 } },
	podium = { fit = 6 }, -- the podium shows a copy of your best animal (rarity, then income), fitted to this many studs
	-- Boulder Smash's site when the plot has no PlotBoulder marker: x, z in the plot's frame, then the pad's centre height
	-- in that frame. Moved off the walkway (Max's Saturday pick, 2026-12-18; the world chat picked the spot): left of the
	-- gate on the owner-sign side, on the grass at y 0 (0.3 below the frame's Grass top), 16.8 studs clear of every fence
	-- level, seen from the spawn. Was { 22, -33 } at height 0.1 (decision 7a), on the path in front of the plot.
	boulderAt = { 56, -26, -0.3 },
	walk = { speed = 16, maxSeconds = 8, newSeconds = 20 }, -- a caught animal walks to its place (only if caught
	-- this many seconds ago or less, so taking one out of the backpack does not walk)
	-- The animals mill about on the plots (Max, 2026-12-05: "make the animals walk around the plot so they just dont
	-- stand still on one spot"). Client looks only, and only for animated animals (GameConfig.PlotView's tiers). One
	-- rests pauseSeconds (a random time between the two), then walks to a point minStep to radius studs from its own
	-- place, inside its spot's square or its area and clear of the plot's props (and, outside the spots, of the 12 spot
	-- squares); homeChance of the walks go back to its place, so the layout stays readable. The hop and waddle clips step
	-- in place, so the speed follows their stride: stride studs a second per stud of the animal's length, kept between
	-- speedMin and speedMax. Giants (side-on, at the back) stay put unless giants = true.
	wander = { enabled = true, radius = 6, minStep = 1.5, pauseSeconds = { 3, 8 }, homeChance = 0.35, stride = 0.5, speedMin = 1.5, speedMax = 8, giants = false },
}

-- What clients draw of other plots (client cost only; the server never builds animals). Starting values, to tune
-- after measuring (S2: six full plots in the dev place).
GameConfig.PlotView = {
	drawStuds = 220, -- other plots' animals are built within this distance of the camera (your own always)
	-- animation in tiers by distance divided by the animal's size: every frame, every 2nd, every 4th, then still
	tiers = { 6, 14, 30 },
	animateMax = 24, -- at most this many animals animated at once (your own plot first)
	lightsPerPlotPhone = 4, -- mutation PointLights kept per plot on a touch screen (the rest are switched off)
	buildBudgetMs = 4, -- milliseconds of model building per frame (no hitch when six plots stream in)
}

-- The hub's 12 stations (the world's StationPrompt pads, attribute StationId). The server puts a ProximityPrompt
-- on each pad; the client opens the panel. Selling is the one rule the server enforces at a station.
GameConfig.Stations = {
	reach = 14, -- prompt distance (section 4 left 14 or 16 open)
	sellRange = 22, -- the server accepts a sale within this many studs of a Sell pad (reach plus lag)
	sellAtStandsOnly = true, -- decision 8; Backpack full's one-tap SELL of the weakest stays allowed anywhere
	open = {
		Index = { text = "Index", object = "Animal Index", panel = "Index" },
		Sell1 = { text = "Sell", object = "Sell Stand", panel = "Sell" },
		Sell2 = { text = "Sell", object = "Sell Stand", panel = "Sell" },
		Sell3 = { text = "Sell", object = "Sell Stand", panel = "Sell" },
		Gear = { text = "Shop", object = "Gear", panel = "Shop" },
		Pets = { text = "Snacks", object = "Snack Shop", panel = "Snacks" }, -- decision 8: the Pets slot sells snacks
		Upgrade = { text = "Upgrade", object = "Workshop", panel = "Upgrades" }, -- S3b: the GUI chat's Upgrade workshop
		Rebirth = { text = "Rebirth", object = "Rebirth", panel = "Rebirth" },
		Codes = { text = "Codes", object = "Codes", panel = "Soon" },
		Event = { text = "Event", object = "Events", panel = "Soon" },
		Spare = { text = "Look", object = "Coming soon", panel = "Soon" },
		-- Leaderboards: no prompt (the boards are the station)
	},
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
--   needsBiome    the biome that must be open before a rebirth (0 = coins only)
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
	-- how fast players open the rebirth biome: Biomes[needsBiome].powerRequired and the
	-- boulders. Re-run ServerStorage.Dev.EconomySim after any change.
	baseCost = 100000000,
	-- The biome that must be open before a rebirth (0 = coins only). Max, 2026-12-02: biome 4 while only four biomes
	-- exist (it was the Magma Core, layer 7). The first rebirth's timing changes with it: re-run the economy sim.
	needsBiome = 4,
	needsLevel = 3, -- and that biome's level (Max's levels, 2026-12-02; placeholder: biome 4, level III)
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
-- Round 24's paid items (Max approved proposal R24 on 2026-12-05, "Yes, your picks"). Rules: Pure/PaidMath.
-- Every one is a Developer Product granted by the one ProcessReceipt (LihFolk Receipts) and prompted only through
-- Shop.PromptProduct. No price is stored anywhere: the client shows Roblox's own price (GetProductInfoAsync).
---------------------------------------------------------------------------

-- The training ladder: Dig Power per smash x the owned step (on the server, SmashService through TrainingService).
-- One Developer Product a step, bought in order (checked at the prompt, never at the receipt: a paid receipt always
-- lands), kept for good and through a rebirth. A fixed multiplier, so not a random item: no odds, no age gate.
-- Max's pick: the ladder stops at x16 (the GUI chat drew it to x64). Sim v3 (typical bot, first rebirth): x1 51:42,
-- x2 43:04, x4 34:41, x8 29:18; past x8 coins hold the rebirth back, not Dig Power.
GameConfig.Training = {
	enabled = true, -- false: no offer anywhere; an owned step still counts
	steps = { 2, 4, 8, 16 },
	productKeys = { "Training2", "Training4", "Training8", "Training16" }, -- LihFolkConfig.Receipts.products
}

-- Coin packs: `hours` of the buyer's own coins per second (the rebirth multiplier included), never less than
-- floorPerSecond (a new player with no animals). The amount on the card and the amount granted come from the same
-- server function (CoinPackService); the server keeps what it quoted at the prompt for quoteSeconds and grants the
-- larger of that and the amount at the receipt.
-- Max's picks: bought coins cannot pay a rebirth (the rebirth asks for the coins that are not bought; bought coins
-- are spent first on everything else) and do not count on the coins leaderboard (they are not "earned").
-- Sold under the paid-random gate: bought coins can buy luck (shovels, snacks).
-- floorPerSecond is a PLACEHOLDER for Max (10 a second: the 1-hour pack is never under 36,000 coins).
GameConfig.CoinPacks = {
	enabled = true,
	floorPerSecond = 10,
	quoteSeconds = 900,
	packs = { -- id = the product's key in LihFolkConfig.Receipts.products; smallest first
		{ id = "Coins1h", hours = 1 },
		{ id = "Coins5h", hours = 5 },
		{ id = "Coins15h", hours = 15 },
		{ id = "Coins48h", hours = 48 },
	},
}

-- The Developer Product ids, in ONE place. 0 = not created yet: the item shows "not on sale yet" and cannot be
-- prompted or granted. Only Max creates products (Creator Dashboard) and types their ids here. Never a price.
-- Max sent the ids on 2026-12-18 (master chat); not yet checked with GetProductInfo from the live experience.
GameConfig.ProductIds = {
	LuckyHour = 124637072576008, -- shown as "Lucky Boost"
	RainbowCake = 103937444620400,
	RainbowCake3 = 113125171872779,
	RainbowCake10 = 123026688418370,
	Training2 = 83944568986664,
	Training4 = 124241229183057,
	Training8 = 86873172762570,
	Training16 = 80801883554376,
	Coins1h = 119121269147031,
	Coins5h = 122666515192960,
	Coins15h = 122490613985186,
	Coins48h = 123848609033805,
}

-- The three launch game passes (S5; Max, 2026-12-10: x2 Coins 399 R$, Fast Dig 199 R$, VIP 249 R$). Max creates them on
-- the experience and sends the ids; 0 = NOT ON SALE (the card says so and the server refuses the prompt). Ownership:
-- LihFolk Shop (LihFolkConfig.passes); the effects: Services/PassService. None changes odds.
-- Max sent the ids on 2026-12-18 (master chat); not yet checked with GetProductInfo from the live experience.
GameConfig.PassIds = {
	DoubleCoins = 84909121390158,
	FastDig = 102387745929480,
	Vip = 134200053554252,
}

GameConfig.Passes = {
	order = { "DoubleCoins", "FastDig", "Vip" }, -- the PASSES cards, left to right
	-- x2 Coins: plot income (online and offline) x this; coin packs are priced without it. Hidden in game and refused on
	-- the server for accounts that may not buy paid random items (Max: "Hide in-game for them").
	DoubleCoins = { incomeMultiplier = 2, title = "x2 Coins", icon = "icon_x2coins", text = "Your animals earn twice the coins, forever." },
	-- Fast Dig: the shovel's fall and the ride home take 1/speed of their time; the reveal plays in full.
	FastDig = { speed = 1.5, title = "Fast Dig", icon = "icon_fastdig", text = "Your shovel falls and your animal rides home 1.5x faster." },
	-- VIP: a gold name over your head, a [VIP] chat tag and VIP on your plot sign. Looks only.
	Vip = { color = { 255, 200, 40 }, nameOffset = 3, title = "VIP", icon = "icon_vip", text = "A gold name, a VIP chat tag and a VIP plot sign." },
}

---------------------------------------------------------------------------
-- Onboarding: the dens of a brand-new profile's first dive. A den with a
-- species is a scripted grant, not a roll (decision Q11: den 3 is an Uncommon
-- Mole). `easy` = that coax cannot be missed.
---------------------------------------------------------------------------

-- S5: the first-session funnel (Max, 2026-12-11, "Yes, send it"). One Onboarding funnel on Creator Dashboard >
-- Analytics > Funnels, sent with AnalyticsService:LogOnboardingFunnelStepEvent from the server, and only from a
-- published place (Studio prints "[Onboarding] step n" instead). Logging step n marks every earlier step done, so the
-- steps go out strictly in this order, once per player (the "Funnel" save slice keeps the last step sent and the steps
-- seen; a step that happens early waits for the earlier ones; Pure/FunnelMath). Each step is reached by any of its
-- `events`, the server's Funnel marks (Services/Funnel): "spawn" is the first placement on the plot.
-- Never reorder or rename a shipped step (the dashboard keys on the number); add new steps at the end.
GameConfig.Funnel = {
	on = true,
	name = "Onboarding",
	steps = {
		{ name = "Joined", events = { "spawn" } },
		{ name = "First throw", events = { "first_throw" } },
		{ name = "First animal caught", events = { "first_catch", "first_animal" } }, -- ending A's roll, or a coax
		{ name = "First animal home", events = { "first_haul_banked" } },
		{ name = "First upgrade bought", events = { "first_upgrade" } }, -- a shovel, backpack, plot space or boulder
		{ name = "Biome 2 reached", events = { "biome2_revealed" } },
		{ name = "First rebirth", events = { "first_rebirth" } },
	},
}

GameConfig.Onboarding = {
	-- Depths in studs below the resting floor (S1: the old 3, 7 and 11 m of a 25 m layer, scaled to biome 1's 136
	-- studs, then moved 8 deeper so the first scripted den stays below the biggest dig bar head start, PERFECT's 20;
	-- after a BAD the first den comes about 5.5 s into the first dig).
	-- Levels (2026-12-02): a new player digs only biome 1's level I (to 50.7 studs), so all three now sit inside it (the
	-- Mole was at 68, under level I's floor: the sim's "3 animals banked" went from 0:36 to 1:12).
	firstDive = {
		{ depth = 24, species = "Bunny", easy = true },
		{ depth = 35 },
		{ depth = 45, species = "Mole" },
	},
	-- The "train at the boulder" hint and the TRAIN marker over your boulder show until this biome is open.
	trainHintsUntilLayer = 3,
}

---------------------------------------------------------------------------
-- The first-minute guide (GUI rounds 29 and 30, Max approved the set as G35 on 2026-12-06; the guide slice of S3,
-- Max: "Yes, start the slice", 2026-12-12). GuideController (client) draws the steps with Gui/Guide; GuideService
-- (server) saves which steps a player has finished in the profile's "Guide" slice (Max, round 29: "Yes, save
-- progress") and publishes them as the attribute GuideDone (step ids, comma separated, in this order).
--   steps       every step id, in the order they come (round 29's table). The slice builds the first three only;
--               the others are listed so their saved flags have a home when they are wired.
--   firstThrow  the steps the first throw finishes. The server marks them when the player's first throw is banked
--               (Dives goes above 0); no client can mark them.
--   reported    the steps a client may mark with Guide.Done (later steps; nothing sends them yet).
-- A profile that already has throws when the slice first loads counts every step as done (Max: "Players who already
-- have throws count as done"). The first throw cannot be skipped or hurried (Max: "Off for first throw"): the strike
-- tells the client (drop.firstThrow), and the server ends a first throw no sooner than its show has landed.
---------------------------------------------------------------------------

-- The loading screen (ReplicatedFirst/Loader with the GUI chat's Gui/Loading; Max's Saturday pick, 2026-12-18). It never
-- blocks play: the bar is full at maxSeconds whatever, and with no PLAY! tap for playWaitSeconds the screen leaves by
-- itself. GuideController starts the guide when the screen is gone, or at the latest after maxSeconds + playWaitSeconds +
-- guideSlackSeconds (the loader died). The loader carries copies of these numbers for its first moments.
GameConfig.Loading = {
	minSeconds = 2, -- the screen shows at least this long, so it never flashes
	maxSeconds = 25, -- a slow load: the bar fills and PLAY! shows all the same
	tipSeconds = 4, -- a new tip under the bar this often
	playWaitSeconds = 30, -- no tap on PLAY! for this long: the screen leaves by itself
	guideSlackSeconds = 10,
}

GameConfig.Guide = {
	on = true, -- false: no guide at all (the old prompt line stays the only help)
	steps = { "first_go", "first_dig", "first_throw", "dig_again", "full_sell", "open_animals", "buy_spots", "equip_best", "stand_go", "stand_sell" },
	firstThrow = { "first_go", "first_dig", "first_throw" },
	reported = { "dig_again", "full_sell", "open_animals", "buy_spots", "equip_best", "stand_go", "stand_sell" },
	beaconLift = 6, -- studs above the pit's resting floor where JUMP IN THE PIT!'s arrow points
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
	sellMax = 60, -- most animals one Burrow.Sell may name (the largest backpack is 60)
	rates = {
		DiveStart = { burst = 2, perSecond = 0.5 },
		DiveStrike = { burst = 2, perSecond = 0.5 }, -- the dig bar's press
		DropDone = { burst = 2, perSecond = 0.5 }, -- the shovel drop's show is over (A: keep the animal)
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
		-- My Animals (D1): the panel's state, PUT OUT / TAKE IN (a player may tap down a list), EQUIP BEST
		BurrowMine = { burst = 4, perSecond = 1 },
		BurrowIndex = { burst = 4, perSecond = 1 }, -- the caller's own Index counts (round 25: the Index and Odds screens)
		BurrowMove = { burst = 8, perSecond = 4 },
		BurrowEquipBest = { burst = 2, perSecond = 1 },
		BurrowSell = { burst = 3, perSecond = 1 }, -- S2: one sale of up to Guards.sellMax animals at a Sell stand
		GearUpgrade = { burst = 4, perSecond = 2 },
		GearSnack = { burst = 4, perSecond = 2 },
		GearArmSnack = { burst = 4, perSecond = 2 }, -- the snack chip at the bar (D1)
		LuckyHourPreview = { burst = 4, perSecond = 1 }, -- the shop card's before/after (Lucky Hour)
		SmashStart = { burst = 3, perSecond = 1 },
		SmashStop = { burst = 4, perSecond = 2 },
		RebirthRequest = { burst = 2, perSecond = 0.5 },
		CoinPacksQuote = { burst = 4, perSecond = 1 }, -- the coin packs' amounts for the shop (round 24)
		SettingsSet = { burst = 6, perSecond = 2 }, -- a switch on the Settings screen (a player may flip a few in a row)
		GuideDone = { burst = 3, perSecond = 1 }, -- the guide's later steps, each sent once (GameConfig.Guide.reported)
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
-- S5 (Max, 2026-12-12: "Yes, start fresh"): the boards move to _v2 at the
-- switch, so they start empty like the v2 saves. The _v1 stores are left
-- untouched, never read again.
---------------------------------------------------------------------------

GameConfig.Leaderboards = {
	boards = {
		{ id = "CoinsEarned", key = "Money", storeName = "DFA_CoinsEarned_v2", title = "COINS", unit = "COINS EARNED", icon = "coin", format = "number", dark = { 152, 34, 45 }, unitColor = { 255, 255, 255 } },
		{ id = "AnimalsDug", key = "Diggers", storeName = "DFA_AnimalsDug_v2", title = "TOP DIGGERS", unit = "ANIMALS DUG UP", icon = "shovel", format = "number", dark = { 59, 47, 37 }, unitColor = { 242, 190, 40 } },
		{ id = "ActiveMinutes", key = "Playtime", storeName = "DFA_ActiveMinutes_v2", title = "PLAYTIME", unit = "ACTIVE TIME", icon = "hourglass", format = "minutes", dark = { 13, 112, 104 }, unitColor = { 255, 255, 255 } },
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
