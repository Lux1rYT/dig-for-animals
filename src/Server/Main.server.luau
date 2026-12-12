--!strict
-- Dig for Animals: bootstrap (the ONLY server Script)
-- Install: ServerScriptService/Main (Script)
--
-- Order matters (LihFolk Systems wiring order):
--   1. PlayerData.Configure            (store name, schema)
--   2. Policy.Init, then every service .Init(config)  (slices + remotes)
--   3. Cross-module hooks              (luck sources, multipliers)
--   4. Receipts.Start                  (the only ProcessReceipt)
--   5. PlayerData.Start                (loads players; nothing loads before slices exist)
-- Status: run in Studio (Phases 1-2; the Q18 wiring 2026-11-26). The new world's wiring (S1, 2026-12-02: WorldMap
-- first, the biome rows from the world's markers, no server-built map): reviewed, not run.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Server = ServerScriptService:WaitForChild("LihFolk")
local Services = ServerScriptService:WaitForChild("Game"):WaitForChild("Services")
local Config = require(ReplicatedStorage:WaitForChild("LihFolkConfig")) :: any
local GameConfig = require(ReplicatedStorage:WaitForChild("Game"):WaitForChild("GameConfig")) :: any

local PlayerData = require(Server.PlayerData)
local Policy = require(Server.Policy)
local Currency = require(Server.Currency)
local Inventory = require(Server.Inventory)
local Receipts = require(Server.Receipts)
local EggHatch = require(Server.EggHatch)
local Shop = require(Server.Shop)

local WorldInfo = require(ReplicatedStorage:WaitForChild("Game"):WaitForChild("WorldInfo"))
local WorldMap = require(Services.WorldMap)
local PlotService = require(Services.PlotService)
local DenService = require(Services.DenService)
local BurrowService = require(Services.BurrowService)
local IncomeService = require(Services.IncomeService)
local DiveService = require(Services.DiveService)
local CoaxService = require(Services.CoaxService)
local GearService = require(Services.GearService)
local SmashService = require(Services.SmashService)
local RebirthService = require(Services.RebirthService)
local ActivityService = require(Services.ActivityService)
local LeaderboardService = require(Services.LeaderboardService)
local LuckyHourService = require(Services.LuckyHourService)
local TrainingService = require(Services.TrainingService)
local CoinPackService = require(Services.CoinPackService)

local Guards = GameConfig.Guards

-- 1. Data layer
PlayerData.Configure(Config.PlayerData)

-- 2. Library services (each registers its profile slice and remotes)
Policy.Init()
Currency.Init(Config.Currency)
Inventory.Init(Config.Inventory)
Receipts.Init(Config.Receipts)
EggHatch.Init(Config.Eggs) -- luck authority only; zero eggs
Shop.Init(Config.Shop) -- snacks for coins, and the game passes' ownership (S5)
-- S5: what the three passes do (x2 Coins, Fast Dig, VIP); before PlotService, whose sign shows VIP
require(Services.PassService).Init(GameConfig.Passes)

-- 2b. Game services (same shape: Init asserts config, registers slice and remotes)
-- The world first: it is read, not built (Workspace.World, the world chat's), and its bands become the biome rows.
WorldMap.Init()
local biomes = WorldInfo.rows()
PlotService.Init()
require(Services.StationService).Init() -- S2: prompts on the hub's station pads; the Sell-stand check
DenService.Init({
	layers = biomes,
	snacks = GameConfig.Snacks,
	rarities = GameConfig.Rarities,
	rarityOrder = GameConfig.RarityOrder,
	animals = GameConfig.Animals,
	mutations = GameConfig.Mutations,
	sizes = GameConfig.Sizes,
	maxLuck = GameConfig.Roll.maxLuck,
	luck = GameConfig.Luck,
	roll = GameConfig.Roll, -- D3: the rarest-first roll, its tables and the pity
	levels = GameConfig.Levels,
	shovels = GameConfig.Shovels,
	sky = GameConfig.Sky,
	skyEvents = GameConfig.SkyEvents,
	rates = Guards.rates,
})
BurrowService.Init({
	animals = GameConfig.Animals,
	mutations = GameConfig.Mutations,
	sizes = GameConfig.Sizes,
	burrow = GameConfig.Burrow,
	backpacks = GameConfig.Backpacks,
	habitats = GameConfig.Habitats,
	rarityOrder = GameConfig.RarityOrder,
	releaseCoinsPerIncome = GameConfig.Economy.releaseCoinsPerIncome,
	traitIncomeCap = GameConfig.Economy.traitIncomeCap,
	ceiling = GameConfig.Limits.currencyCeiling,
	rates = Guards.rates,
})
GearService.Init({
	shovels = GameConfig.Shovels,
	lanterns = GameConfig.Lanterns,
	cages = GameConfig.Cages,
	backpacks = GameConfig.Backpacks,
	habitats = GameConfig.Habitats,
	boulders = GameConfig.Smash.boulders,
	burrow = GameConfig.Burrow,
	snacks = GameConfig.Snacks,
	snackOrder = GameConfig.SnackOrder,
	luck = GameConfig.Luck,
	rollMode = GameConfig.Roll.mode, -- D3: the cap's room check is the ranked roll's only
	rainbow = GameConfig.RainbowCake,
	rates = Guards.rates,
})
IncomeService.Init(GameConfig.Income)
-- Lucky Hour: its luck sources, its Receipts grant and prompt check (before Receipts.Start, below)
if GameConfig.LuckyHour.enabled then
	LuckyHourService.Init({ lucky = GameConfig.LuckyHour, luck = GameConfig.Luck, rates = Guards.rates })
end
DiveService.Init({
	layers = biomes,
	animals = GameConfig.Animals,
	dig = GameConfig.Dig,
	dive = GameConfig.Dive,
	pit = GameConfig.Pit,
	digBar = GameConfig.DigBar,
	reveal = GameConfig.Reveal,
	drop = GameConfig.Drop,
	levels = GameConfig.Levels,
	roll = GameConfig.Roll, -- D3: luck by depth per level in rarestFirst
	lanterns = GameConfig.Lanterns,
	cages = GameConfig.Cages,
	onboarding = GameConfig.Onboarding,
	snacks = GameConfig.Snacks,
	guards = Guards,
})
CoaxService.Init({
	coax = GameConfig.Coax,
	animals = GameConfig.Animals,
	guards = Guards,
})
SmashService.Init({ smash = GameConfig.Smash, dig = GameConfig.Dig, rates = Guards.rates })
RebirthService.Init({ rebirth = GameConfig.Rebirth, ceiling = GameConfig.Limits.currencyCeiling, rates = Guards.rates, layerCount = #biomes })
-- The leaderboards (2026-12-02): active play time first (its "Play" slice feeds a board), then the three boards.
-- Both register profile slices, so they stay before PlayerData.Start.
ActivityService.Init(GameConfig.ActiveTime)
LeaderboardService.Init(GameConfig.Leaderboards)
-- The player's own settings (2026-12-05: FlashingEffects, for the dig cinematic's flash): a profile slice, so before
-- PlayerData.Start.
require(Services.SettingsService).Init({ settings = GameConfig.Settings, rates = Guards.rates })
-- The first-minute guide's saved progress (the guide slice of S3, 2026-12-12): a profile slice, so before
-- PlayerData.Start.
local GuideService = require(Services.GuideService)
GuideService.Init({ guide = GameConfig.Guide, rates = Guards.rates })
-- S5 (2026-12-12): the first-session funnel (Creator Dashboard > Analytics > Funnels; prints in Studio)
require(Services.FunnelService).Init(GameConfig.Funnel)
-- S5: the launch codes (DIGIN, MERRYDIG, 1KLIKES held); the list is server-only (ServerStorage.LihFolkSecrets)
require(Services.CodeService).Init((require(game:GetService("ServerStorage"):WaitForChild("LihFolkSecrets")) :: any).Codes)

-- Round 24's paid items (Max, 2026-12-05). Their config is checked against the Receipts products first; each service
-- registers its slice, its receipt grants and its prompt checks, so they stay before Receipts.Start.
require(ReplicatedStorage.Game.Pure.PaidMath).validate(GameConfig.Training, GameConfig.CoinPacks, GameConfig.RainbowCake, Config.Receipts.products)
TrainingService.Init({ training = GameConfig.Training })
CoinPackService.Init({ packs = GameConfig.CoinPacks, ceiling = GameConfig.Limits.currencyCeiling, rates = Guards.rates })
RebirthService.SetPlayCoins(CoinPackService.PlayCoins) -- bought coins cannot pay a rebirth

-- Dig Power per smash: the boulder's number x the bought training step (round 24) x the rebirth multiplier when
-- Rebirth.boostsSmash is on.
do
	local RebirthMath = require(ReplicatedStorage.Game.Pure.RebirthMath)
	SmashService.SetGainMultiplier(function(player: Player): number
		local rebirth = if GameConfig.Rebirth.boostsSmash then RebirthMath.multiplier(RebirthService.Count(player), GameConfig.Rebirth) else 1
		return rebirth * TrainingService.Multiplier(player)
	end)
end

-- Studio-only test hooks (DevTools refuses to run anywhere else).
if game:GetService("RunService"):IsStudio() then
	-- The dig clip's stand-in (GameConfig.Drop.cinematic.standIn): until Max uploads ShovelDig, clients play the
	-- KeyframeSequence kept in ServerStorage, registered for the test (KeyframeSequenceProvider works in Studio only).
	-- A copy goes where clients can read it.
	local cinematic = GameConfig.Drop.cinematic
	local standIn = cinematic and type(cinematic.standIn) == "string" and game:GetService("ServerStorage"):FindFirstChild(cinematic.standIn)
	if standIn and standIn:IsA("KeyframeSequence") then
		local devClips = Instance.new("Folder")
		devClips.Name = "DevClips"
		standIn:Clone().Parent = devClips
		devClips.Parent = ReplicatedStorage
	end
	require(Services.DevTools).Init({
		payOffline = IncomeService.PayOffline,
		-- Forgets the guide's saved steps (with Dives = 0 the first steps show again; the guide slice of S3)
		guideReset = GuideService.Reset,
		-- S5: acts as if the player owned a game pass (the passes have no ids in Studio)
		passSet = (require(Services.PassService) :: any).StudioSet,
		-- After a test sets Dig Power: republish DigPower, OpenLayer and the boulder.
		refreshPower = function(player: Player)
			DiveService.PublishPower(player)
			SmashService.Refresh(player)
		end,
		-- Banks a hand-picked list of animals, so the burrow, halos and mutation looks can be checked without a grind.
		deposit = function(player: Player, list: { any }): number
			local haul = {}
			for _, row in list do
				local def = GameConfig.Animals[row[1]]
				if def then
					table.insert(haul, { species = row[1], rarity = def.rarity, paid = false, traits = { M = row[2] or "None", S = row[3] or "Normal" } })
				end
			end
			return #BurrowService.Deposit(player, haul)
		end,
		-- After a test sets the Backpack or Habitat tier (D1): the backpack's size and the plot's income.
		refreshBurrow = function(player: Player)
			BurrowService.Refresh(player)
		end,
		-- Lucky Hour test grants: "paid" through the same function the Receipts grant calls
		luckyPaid = function(player: Player, profile: any, seconds: number)
			LuckyHourService.GrantPaid(player, profile, seconds)
		end,
		luckyFree = function(player: Player, seconds: number)
			LuckyHourService.GrantFree(player, seconds)
		end,
		-- Round 24 test grants, through the same functions the Receipts grants call
		training = TrainingService.Grant,
		coinPack = CoinPackService.Grant,
	})
end

-- 3. Cross-module hooks: the rebirth coin multiplier is registered by
--    RebirthService.Init (Currency.AddMultiplier).
-- Shovel luck (decision Q18). Unpaid: shovels cost Coins and Coins cannot be
-- bought with Robux (Q6); any Robux path to shovels or coins makes this paid = true.
EggHatch.AddLuckSource("Shovel", false, GearService.ShovelLuck)
-- A shovel cannot be bought mid-dive (the dive's odds are fixed at its start).
GearService.SetDivingCheck(DiveService.IsDiving)

-- 4. Purchases
Receipts.Start()

-- 5. Load players last
PlayerData.Start()
