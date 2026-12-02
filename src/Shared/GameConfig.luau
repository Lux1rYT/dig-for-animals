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
--   tiers       rarity tiers and the animals in them (weights sum to 100)
-- PLACEHOLDERS (Max, 2026-12-02): biomes 1-4 take the old layers 1-4's Dig
-- Power and animals until the roster is chosen.
-- DigMath.validateLayers refuses any biome the starter lantern could not dig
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

GameConfig.Biomes = {
	-- 1 Blossom Valley (placeholder animals: the old Grass Roots)
	{ id = "B01", powerRequired = 0, levelPower = { 0, 60, 150 }, swings = 125, densPerBiome = 12, luck = 1,
		tiers = tiers({ { "Common", 70, "Bunny" }, { "Uncommon", 22, "Mole" }, { "Rare", 7, "Hedgehog" }, { "Epic", 1, "GoldenHamster" } }) },
	-- 2 Crystal Falls (placeholder: the old Clay Burrows)
	{ id = "B02", powerRequired = 350, levelPower = { 350, 800, 1600 }, swings = 125, densPerBiome = 12, luck = 1,
		tiers = tiers({ { "Common", 70, "Meerkat" }, { "Uncommon", 22, "Fox" }, { "Rare", 7, "Armadillo" }, { "Epic", 1, "HoneyBadger" } }) },
	-- 3 Wafer Cliffs (placeholder: the old Stone Caves)
	{ id = "B03", powerRequired = 3000, levelPower = { 3000, 5500, 9000 }, swings = 125, densPerBiome = 12, luck = 1,
		tiers = tiers({ { "Common", 70, "Bat" }, { "Uncommon", 22, "Raccoon" }, { "Rare", 7, "Pangolin" }, { "Epic", 1, "CaveBear" } }) },
	-- 4 Glow Circuit (placeholder: the old Hidden Lake)
	{ id = "B04", powerRequired = 15000, levelPower = { 15000, 24000, 36000 }, swings = 125, densPerBiome = 12, luck = 1,
		tiers = tiers({ { "Common", 70, "CaveFrog" }, { "Uncommon", 22, "Axolotl" }, { "Rare", 7.5, "Platypus" }, { "Legendary", 0.5, "AlbinoCrocodile" } }) },
	-- The old layers 5-7 had these tables; their animals stay in GameConfig.Animals (players own them) and wait for
	-- biomes 5-10 and Max's roster:
	--   Crystal Caverns 10,000: QuartzLizard, GemTortoise, CrystalDeer, DiamondRhino (70 / 22 / 7.5 / 0.5)
	--   Dino Valley 30,000: Raptor, Stegosaurus, Triceratops, TRex (70 / 22 / 7.5 / 0.5)
	--   Magma Core 90,000: LavaSalamander, EmberFox, MagmaBear, Phoenix, CoreDragon (68 / 22 / 8.5 / 1.2 / 0.3)
}

-- Biomes 5-10: PLACEHOLDERS for economy sim v2 only (D1: "30 levels"). The world has four biomes, so the game never
-- reads these (WorldInfo.rows holds the world's own); src/Dev/EconomySimV2 continues biome 4's band below for each
-- (128 studs, an 8-stud crust). Animals: the old layers 5-7's tables; biomes 8-10 reuse the Magma Core's, earning
-- x`incomeScale` (in the sim only). Gates keep rising: about x1.5 a level, a biome's level I about x1.7 the last one's
-- level III. Replace them with the real rows when the world chat builds biomes 5-10.
GameConfig.FutureBiomes = {
	{ id = "B05", name = "Biome 5", levelPower = { 60000, 90000, 135000 }, incomeScale = 1,
		tiers = tiers({ { "Common", 70, "QuartzLizard" }, { "Uncommon", 22, "GemTortoise" }, { "Rare", 7.5, "CrystalDeer" }, { "Legendary", 0.5, "DiamondRhino" } }) },
	{ id = "B06", name = "Biome 6", levelPower = { 230000, 345000, 520000 }, incomeScale = 1,
		tiers = tiers({ { "Common", 70, "Raptor" }, { "Uncommon", 22, "Stegosaurus" }, { "Rare", 7.5, "Triceratops" }, { "Legendary", 0.5, "TRex" } }) },
	{ id = "B07", name = "Biome 7", levelPower = { 880000, 1320000, 1980000 }, incomeScale = 1,
		tiers = tiers({ { "Common", 68, "LavaSalamander" }, { "Uncommon", 22, "EmberFox" }, { "Rare", 8.5, "MagmaBear" }, { "Mythic", 1.2, "Phoenix" }, { "Secret", 0.3, "CoreDragon" } }) },
	{ id = "B08", name = "Biome 8", levelPower = { 3400000, 5100000, 7600000 }, incomeScale = 4,
		tiers = tiers({ { "Common", 68, "LavaSalamander" }, { "Uncommon", 22, "EmberFox" }, { "Rare", 8.5, "MagmaBear" }, { "Mythic", 1.2, "Phoenix" }, { "Secret", 0.3, "CoreDragon" } }) },
	{ id = "B09", name = "Biome 9", levelPower = { 13000000, 19500000, 29000000 }, incomeScale = 16,
		tiers = tiers({ { "Common", 68, "LavaSalamander" }, { "Uncommon", 22, "EmberFox" }, { "Rare", 8.5, "MagmaBear" }, { "Mythic", 1.2, "Phoenix" }, { "Secret", 0.3, "CoreDragon" } }) },
	{ id = "B10", name = "Biome 10", levelPower = { 50000000, 75000000, 112000000 }, incomeScale = 64,
		tiers = tiers({ { "Common", 68, "LavaSalamander" }, { "Uncommon", 22, "EmberFox" }, { "Rare", 8.5, "MagmaBear" }, { "Mythic", 1.2, "Phoenix" }, { "Secret", 0.3, "CoreDragon" } }) },
}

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
	-- V4, the ground (after the world chat's blind scores, 2026-12-02: V0 7.9 / 8.3, V1 5.4 / 6.3, V2 1.3 / 0.4, V3 7.5 /
	-- 8.3 in Blossom Valley / Glow Circuit; V1 lost on its free-standing rim and its orange-brown): muted brown, no rim,
	-- `tint` of the way toward the biome's dig colour. The shovel drop's crusts and ending B's floor use it.
	ground = { color = { 108, 88, 72 }, tint = 0.16 },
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
--   reach   where a throw stops, in the deepest open biome (or the one picked): `intoStuds` under its ceiling, plus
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
	reach = { intoStuds = 10, powerShare = 0.6, bonusScale = 1 },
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
	cracks = { count = 8, length = { 3, 7 }, width = { 0.25, 0.55 }, crater = 2.4 }, -- the cracked ground at the stop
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
	camera = {
		above = 10, -- studs above the shovel
		lateral = 14, -- studs off the axis (north) in an open biome, to see it; 0 inside a crust's shaft
		ramp = 26, -- studs over which it moves off and back onto the axis round a crust
		landDistance = 12, -- A: from the animal (at least; a big animal pushes it out)
		landHeight = 4,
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
			-- Sudsy Springs (the world chat, 2026-12-02; shows once biome 5 is built): soap bars in white and lilac, violet
			-- bath-bomb crumbs and white foam puffs (balls); no water, nothing see-through. `mix` picks a kind by weight.
			{ mix = {
				{ kind = "soap", weight = 50, colors = { { 244, 250, 247 }, { 208, 170, 252 } } },
				{ kind = "crumb", weight = 15, colors = { { 143, 69, 216 } } },
				{ kind = "foam", weight = 35, colors = { { 244, 250, 247 } } },
			} },
		},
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
	-- D2 (Max, 2026-12-02: "Also add more mutations like lava, toxic and etc."; Electric, Shadow and Cosmic approved the
	-- same day, "Yes, add all three"): five new rows, PLACEHOLDER chances and incomes for Max to tune. Today's six keep
	-- theirs; the plain outcome went from 88 to 85.1. Listed by income. Each one's sky event (GameConfig.SkyEvents)
	-- multiplies its chance while it runs.
	{ id = "None", name = "", weight = 85.1, income = 1, lucky = false },
	{ id = "Muddy", name = "Muddy", weight = 5, income = 1.5, lucky = false, color = { 110, 80, 50 } },
	{ id = "Frozen", name = "Frozen", weight = 3, income = 2, lucky = false, color = { 170, 220, 255 } },
	{ id = "Golden", name = "Golden", weight = 2, income = 3, lucky = false, color = { 255, 200, 40 } },
	{ id = "Lava", name = "Lava", weight = 1, income = 3.5, lucky = false, color = { 255, 90, 30 } },
	{ id = "Toxic", name = "Toxic", weight = 1, income = 3.5, lucky = false, color = { 130, 230, 40 } },
	-- Neon's colour matches its approved stud look (hot pink; the animals chat, 2026-12-02: a mint Neon rendered cyan like
	-- Diamond, and green would now sit beside Toxic). Was { 60, 255, 140 }.
	{ id = "Neon", name = "Neon", weight = 1.2, income = 4, lucky = false, color = { 255, 40, 200 } },
	{ id = "Electric", name = "Electric", weight = 0.5, income = 5, lucky = false, color = { 255, 230, 60 } },
	{ id = "Diamond", name = "Diamond", weight = 0.6, income = 6, lucky = false, color = { 190, 240, 255 } },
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

-- Sky events: two a day, the same on every server. Each slot starts `at` seconds into the day and lasts `seconds`; its
-- event is picked by weight from the events allowed in that slot's phase (`when`: "Day", "Night" or "Any"), from a
-- seeded Random for that slot's number, never the same event as the slot before. While it runs, its mutation's weight
-- is multiplied by `boost` and the table is normalised again (the plain outcome shrinks a little). The roll, the Odds
-- panel and the drop's luck card all read the event running at that moment. No paid way to start one.
GameConfig.SkyEvents = {
	boost = 4,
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
GameConfig.RainbowCake = {
	productKey = "RainbowCake",
	paidId = "RainbowCake",
	freeId = "RainbowCakeFree",
	freeEveryThrows = 1000,
	maxOwned = 99,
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
	{ id = "Wagon", name = "Animal Wagon", price = 2000000, size = 60 },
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
-- Onboarding: the dens of a brand-new profile's first dive. A den with a
-- species is a scripted grant, not a roll (decision Q11: den 3 is an Uncommon
-- Mole). `easy` = that coax cannot be missed.
---------------------------------------------------------------------------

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
		BurrowMove = { burst = 8, perSecond = 4 },
		BurrowEquipBest = { burst = 2, perSecond = 1 },
		GearUpgrade = { burst = 4, perSecond = 2 },
		GearSnack = { burst = 4, perSecond = 2 },
		GearArmSnack = { burst = 4, perSecond = 2 }, -- the snack chip at the bar (D1)
		LuckyHourPreview = { burst = 4, perSecond = 1 }, -- the shop card's before/after (Lucky Hour)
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
