--!strict
-- Dig for Animals: BurrowService
-- Install: ServerScriptService/Game/Services/BurrowService (ModuleScript)
--
-- The animals a player owns and the burrow they live in.
--   * An animal is a LihFolk Inventory unique (stable GUID, Paid provenance).
--     Inventory uniques have no room for mutation or size, so those live in
--     profile.Data.Burrow.Traits[uid]. This service is the ONLY code that adds
--     or removes animals, so the two tables cannot drift; a reconcile on load
--     repairs them anyway.
--   * Capacity = rooms x animalsPerRoom. Animals from a haul that do not fit
--     are HELD for Burrow.heldSeconds: release an old animal to keep one, or
--     let it go for coins. Timeout or leaving = coins. Either everything
--     happens or nothing does.
--   * Burrow contents are pushed to every client as plain data; clients build
--     and animate the models themselves.
--   * The backpack rule (phase D1, Max's backpack; Pure/PlotMath): the plot has rooms x animalsPerRoom spots and the
--     animals on them earn (x the Habitat's income). The rest wait in the backpack (GameConfig.Backpacks: its size is
--     the owned tier's), off the plot, earning nothing until put out. profile.Data.Burrow.Pack holds the uids in the
--     backpack; every other animal is on the plot. A new animal takes a free spot, else the backpack; with both full
--     DiveService refuses the throw (Room) and the client offers SELL WEAKEST (Weakest, sold through Burrow.Release).
--     Only plot animals are pushed to the other clients (their models stand on the plot).
-- Remotes: Burrow.Snapshot(), Burrow.Release(uid), Burrow.ResolveOverflow(heldId, uid?)
--          My Animals (D1): Burrow.Mine(), Burrow.PutOut(uid), Burrow.TakeIn(uid), Burrow.EquipBest()
--          Burrow.Index() -> { counts = { [species] = caught } }: the caller's own Index, read-only (round 25)
--          Burrow.Sell(uids) -> { coins, sold }: sells up to Guards.sellMax of the caller's animals at once (S2)
-- Selling at the Sell stands only (S2, decision 8; GameConfig.Stations.sellAtStandsOnly): Burrow.Sell and Burrow.Release
-- need the player at a Sell stand (StationService.AtSell). The one exception is Backpack full's one-tap SELL: with the
-- plot and the backpack both full, Burrow.Release of the weakest animal (Weakest's pick) works anywhere. Swapping an
-- animal out in the plot-full choice (ResolveOverflow) is not a sale at a stand and stays allowed anywhere.
-- S2 also: publish tells PlotService the plot's space (its expansions), and My Animals' rows carry each animal's sell
-- price (`price`, the Sell stand's card). S2 parts run in Studio 2026-12-05: Burrow.Sell at a stand, NotAtStand
-- away from one (Sell and Release), and the full-backpack exception (only the weakest, only while plot and backpack are full).
-- Push:    Burrow.Changed(plotIndex, ownerUserId, rooms, list), Burrow.HeldExpired(heldId, coins)
--          Burrow.MineChanged(state) to the owner only (My Animals' state; see mineState)
-- D1 (backpack, habitat, My Animals remotes, Weakest, IsNew, RateFor): reviewed, not run.
-- Status: run in Studio (Phases 1-2; 2026-11-26: a swap and the 45 s held timeout). AddRoom and ResetForRebirth run; HasHeld run only as a refusal path; the "let it go" choice not run.
-- Held entries' expiresAt and letGoCoins (2026-11-26): run in Studio (the client counted down to the deadline; the let-go price matched the coins paid at the timeout and on "Let go").
-- payReleased (coins paid on a released profile also count as earned, for the coins leaderboard) and the
-- ActivityService.Action hooks (release, overflow), 2026-12-02: reviewed, not run.

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("LihFolk")
local GameShared = ReplicatedStorage:WaitForChild("Game")
local Lib = ServerScriptService:WaitForChild("LihFolk") :: any

local Net = require(Shared:WaitForChild("Net"))
local Signal = require(Shared:WaitForChild("Signal"))
local IncomeMath = require(GameShared:WaitForChild("Pure"):WaitForChild("IncomeMath"))
local PlotMath = require(GameShared:WaitForChild("Pure"):WaitForChild("PlotMath"))
local GearMath = require(GameShared:WaitForChild("Pure"):WaitForChild("GearMath"))
local PlayerData = require(Lib.PlayerData)
local Currency = require(Lib.Currency)
local Inventory = require(Lib.Inventory)
local PlotService = require(script.Parent.PlotService)
local StationService = require(script.Parent.StationService)
local GameConfig = require(GameShared:WaitForChild("GameConfig")) :: any
local ActivityService = require(script.Parent.ActivityService)

local T = Net.T
local COINS = "Coins"

export type Config = {
	animals: { [string]: any },
	mutations: { any },
	sizes: { any },
	burrow: any, -- GameConfig.Burrow
	backpacks: { any }, -- GameConfig.Backpacks (D1)
	habitats: { any }, -- GameConfig.Habitats (D1)
	rarityOrder: { string },
	releaseCoinsPerIncome: number,
	traitIncomeCap: number,
	ceiling: number, -- GameConfig.Limits.currencyCeiling: the most coins a balance holds
	rates: any, -- GameConfig.Guards.rates
}

export type Traits = { M: string, S: string }
export type Animal = { species: string, rarity: string, paid: boolean, traits: Traits }
-- A held entry also carries expiresAt (server time, Workspace:GetServerTimeNow(); the client counts down to it) and
-- letGoCoins (what letting it go pays, the same number payHeld pays).
-- toPack: it went into the backpack (no plot spot was free).
export type Banked = { species: string, rarity: string, mutation: string, size: string, uid: string?, heldId: string?, expiresAt: number?, letGoCoins: number?, isNew: boolean, toPack: boolean? }

type Held = { species: string, paid: boolean, traits: Traits }

local BurrowService = {}
BurrowService.Changed = Signal.new() -- (player)

local cfg: Config? = nil
local held: { [Player]: { [string]: Held } } = {}
local incomeRate: { [Player]: number } = {}
local changedPush: Net.Push? = nil
local heldExpired: Net.Push? = nil
local minePush: Net.Push? = nil
local rarityRank: { [string]: number } = {}
local mutationsById: { [string]: any } = {}
local sizesById: { [string]: any } = {}
local PLAIN: Traits = { M = "None", S = "Normal" }

local function config(): Config
	assert(cfg, "BurrowService.Init has not run")
	return cfg :: Config
end

---------------------------------------------------------------------------
-- Reading the profile
---------------------------------------------------------------------------

local function cleanTraits(traits: Traits?): Traits
	local m = if traits and mutationsById[traits.M] then traits.M else PLAIN.M
	local s = if traits and sizesById[traits.S] then traits.S else PLAIN.S
	return { M = m, S = s }
end

local function incomeOf(animal: any, traits: any): number
	return IncomeMath.income(animal, traits, mutationsById, sizesById, config().traitIncomeCap)
end

local function releaseValue(animal: any, traits: any): number
	return IncomeMath.releaseCoins(incomeOf(animal, traits), config().releaseCoinsPerIncome)
end

-- The plot's spots.
local function capacityOf(profile: any): number
	return profile.Data.Burrow.Rooms * config().burrow.animalsPerRoom
end

-- The tier owned in a gear ladder, read from the profile (GearService owns the Gear slice and reconciles it; this
-- reads it without requiring GearService, which requires this module).
local function tierIn(profile: any, kind: string, ladder: { any }): number
	local gear = profile.Data.Gear
	local tier = if type(gear) == "table" then gear[kind] else nil
	if type(tier) ~= "number" or tier ~= tier then
		return 1
	end
	return math.clamp(math.floor(tier), 1, #ladder)
end

local function packSizeOf(profile: any): number
	local c = config()
	return c.backpacks[tierIn(profile, "Backpack", c.backpacks)].size
end

local function habitatOf(profile: any): number
	local c = config()
	return c.habitats[tierIn(profile, "Habitat", c.habitats)].income
end

-- The uids in the backpack (made on first use: older saves have none).
local function packOf(profile: any): { [string]: boolean }
	local burrow = profile.Data.Burrow
	if type(burrow.Pack) ~= "table" then
		burrow.Pack = {}
	end
	return burrow.Pack
end

-- How many animals are on the plot and how many in the backpack.
local function counts(profile: any): (number, number)
	local animals = config().animals
	local pack = packOf(profile)
	local plot, inPack = 0, 0
	for uid, unique in profile.Data.Inventory.Uniques do
		if animals[unique.Item] then
			if pack[uid] then
				inPack += 1
			else
				plot += 1
			end
		end
	end
	return plot, inPack
end

-- Every animal as PlotMath sees it (rate with the habitat: what it earns on the plot).
local function plotRows(profile: any): { PlotMath.Animal }
	local animals = config().animals
	local traits = profile.Data.Burrow.Traits
	local pack = packOf(profile)
	local habitat = habitatOf(profile)
	local out: { PlotMath.Animal } = {}
	for uid, unique in profile.Data.Inventory.Uniques do
		local def = animals[unique.Item]
		if def then
			table.insert(out, { uid = uid, rate = incomeOf(def, traits[uid]) * habitat, onPlot = not pack[uid], rank = rarityRank[def.rarity] or 0 })
		end
	end
	return out
end

-- The animals standing on the plot (the backpack's are not drawn), for every client's plot models.
local function listFor(profile: any): { any }
	local animals = config().animals
	local traits = profile.Data.Burrow.Traits
	local pack = packOf(profile)
	local out = {}
	for uid, unique in profile.Data.Inventory.Uniques do
		if animals[unique.Item] and not pack[uid] then
			local t = traits[uid]
			table.insert(out, { uid = uid, a = unique.Item, m = if t then t.M else PLAIN.M, s = if t then t.S else PLAIN.S, t = unique.Created })
		end
	end
	table.sort(out, function(a, b)
		if a.t ~= b.t then
			return a.t < b.t
		end
		return a.uid < b.uid
	end)
	return out
end

local function countIn(profile: any): number
	local animals = config().animals
	local n = 0
	for _, unique in profile.Data.Inventory.Uniques do
		if animals[unique.Item] then
			n += 1
		end
	end
	return n
end

-- Coins a second from the animals on the plot (the backpack's earn nothing), x the Habitat.
local function rateOf(profile: any): number
	local animals = config().animals
	local traits = profile.Data.Burrow.Traits
	local pack = packOf(profile)
	local total = 0
	for uid, unique in profile.Data.Inventory.Uniques do
		local animal = animals[unique.Item]
		if animal and not pack[uid] then
			total += incomeOf(animal, traits[uid])
		end
	end
	return total * habitatOf(profile)
end

-- My Animals' state (the GUI chat's Gui/MyAnimals State, with plain values: the client turns the mutation id into its
-- name and colour from GameConfig.Mutations). Everything here is the server's: rates include the Habitat.
local function mineState(player: Player, profile: any): { [string]: any }
	local c = config()
	local traits = profile.Data.Burrow.Traits
	local pack = packOf(profile)
	local habitat = habitatOf(profile)
	local list = {}
	for uid, unique in profile.Data.Inventory.Uniques do
		local def = c.animals[unique.Item]
		if def then
			local t = cleanTraits(traits[uid])
			table.insert(list, {
				uid = uid,
				id = unique.Item,
				name = def.name,
				rarity = def.rarity,
				mutation = if t.M ~= PLAIN.M then t.M else nil,
				size = t.S,
				rate = incomeOf(def, t) * habitat,
				onPlot = not pack[uid],
				price = releaseValue(def, t), -- what the Sell stand pays (S2)
			})
		end
	end
	local spots = capacityOf(profile)
	local plotUsed, packUsed = counts(profile)
	local _, better = PlotMath.bestPlan(plotRows(profile), spots)
	local price = GearMath.roomPrice(profile.Data.Burrow.Rooms, c.burrow)
	return {
		animals = list,
		capacity = spots,
		plotCount = plotUsed,
		backpackSize = packSizeOf(profile),
		backpackCount = packUsed,
		habitat = habitat,
		rate = rateOf(profile),
		spot = if price then { gain = c.burrow.animalsPerRoom, price = price, affordable = Currency.CanAfford(player, COINS, price) } else nil,
		better = better,
	}
end

local function publish(player: Player)
	local profile = PlayerData.Get(player)
	if not profile then
		return
	end
	local list = listFor(profile)
	local _, packUsed = counts(profile)
	incomeRate[player] = rateOf(profile)
	player:SetAttribute("BurrowCount", #list) -- on the plot
	player:SetAttribute("BurrowCapacity", capacityOf(profile)) -- the plot's spots
	player:SetAttribute("PackCount", packUsed)
	player:SetAttribute("PackSize", packSizeOf(profile))
	player:SetAttribute("HabitatIncome", habitatOf(profile))
	local index = PlotService.GetIndex(player)
	if index then
		PlotService.SetSpace(index, capacityOf(profile)) -- S2: the plot's expansions
	end
	if index and changedPush then
		changedPush:FireAll(index, player.UserId, profile.Data.Burrow.Rooms, list)
	end
	if minePush then
		minePush:Fire(player, mineState(player, profile))
	end
	BurrowService.Changed:Fire(player)
end

---------------------------------------------------------------------------
-- Public API (all synchronous: validate, then mutate, no yields)
---------------------------------------------------------------------------

function BurrowService.Count(player: Player): number
	local profile = PlayerData.Get(player)
	return if profile then countIn(profile) else 0
end

function BurrowService.IncomeRate(player: Player): number
	return incomeRate[player] or 0
end

-- Coins per second of a profile's burrow, before multipliers.
function BurrowService.RateOfProfile(profile: any): number
	return rateOf(profile)
end

-- Where the next animal would go: "plot", "pack", or nil when both are full (a throw is refused then).
function BurrowService.Goes(player: Player): string?
	local profile = PlayerData.Get(player)
	if not profile then
		return nil
	end
	local plotUsed, packUsed = counts(profile)
	return PlotMath.place(plotUsed, capacityOf(profile), packUsed, packSizeOf(profile))
end

-- SELL WEAKEST's pick, named to the player before they tap: the lowest earner (PlotMath.weakest) and what selling it
-- pays (the Sell stands' price, Burrow.Release). nil without animals.
function BurrowService.Weakest(player: Player): { [string]: any }?
	local profile = PlayerData.Get(player)
	if not profile then
		return nil
	end
	local pick = PlotMath.weakest(plotRows(profile))
	if not pick then
		return nil
	end
	local unique = profile.Data.Inventory.Uniques[pick.uid]
	local def = config().animals[unique.Item]
	local traits = cleanTraits(profile.Data.Burrow.Traits[pick.uid])
	return {
		uid = pick.uid,
		id = unique.Item,
		name = def.name,
		rarity = def.rarity,
		mutation = if traits.M ~= PLAIN.M then traits.M else nil,
		coins = releaseValue(def, traits),
		onPlot = pick.onPlot,
	}
end

-- True when the player has never had this species (the Index's NEW!).
function BurrowService.IsNew(player: Player, species: string): boolean
	local profile = PlayerData.Get(player)
	return profile ~= nil and profile.Data.Burrow.Index[species] == nil
end

-- What an animal with these traits earns a second on this player's plot (with the Habitat; boosts apart).
function BurrowService.RateFor(player: Player, species: string, traits: Traits?): number
	local def = config().animals[species]
	local profile = PlayerData.Get(player)
	if not def then
		return 0
	end
	return incomeOf(def, cleanTraits(traits)) * (if profile then habitatOf(profile) else 1)
end

-- Publishes again after something outside this module changed the burrow's numbers (a Backpack or Habitat bought).
function BurrowService.Refresh(player: Player)
	publish(player)
end

-- Adds one animal if there is room: a free plot spot, else the backpack. Returns its uid and where it went, or nil.
-- No push.
local function add(player: Player, profile: any, animal: Animal): (string?, string?)
	local burrow = profile.Data.Burrow
	if not config().animals[animal.species] then
		return nil, nil
	end
	local plotUsed, packUsed = counts(profile)
	local where = PlotMath.place(plotUsed, capacityOf(profile), packUsed, packSizeOf(profile))
	if not where then
		return nil, nil
	end
	local ok, _, uids = Inventory.Add(player, animal.species, 1, { paid = animal.paid })
	if not ok or not uids or not uids[1] then
		return nil, nil
	end
	local uid = uids[1]
	if where == "pack" then
		packOf(profile)[uid] = true
	end
	burrow.Traits[uid] = cleanTraits(animal.traits)
	local entry = burrow.Index[animal.species]
	if not entry then
		entry = { N = 0 }
		burrow.Index[animal.species] = entry
	end
	entry.N += 1
	return uid, where
end

local function payHeld(player: Player, heldId: string): number
	local mine = held[player]
	local h = mine and mine[heldId]
	if not mine or not h then
		return 0
	end
	mine[heldId] = nil
	local coins = releaseValue(config().animals[h.species], h.traits)
	Currency.Add(player, COINS, coins, "release")
	return coins
end

-- Banks a haul. Animals go into the burrow while there is room; the rest are
-- held for a keep/release choice. Returns one entry per animal, in order.
function BurrowService.Deposit(player: Player, haul: { Animal }): { Banked }
	local profile = PlayerData.Get(player)
	local results: { Banked } = {}
	if not profile then
		return results
	end
	local burrow = profile.Data.Burrow
	local newHeld: { string } = {}
	for _, animal in haul do
		local traits = cleanTraits(animal.traits)
		local isNew = burrow.Index[animal.species] == nil
		local uid, where = add(player, profile, animal)
		local entry: Banked = { species = animal.species, rarity = animal.rarity, mutation = traits.M, size = traits.S, uid = uid, heldId = nil, isNew = isNew, toPack = where == "pack" }
		if not uid then
			local heldId = HttpService:GenerateGUID(false)
			local mine = held[player]
			if not mine then
				mine = {}
				held[player] = mine
			end
			mine[heldId] = { species = animal.species, paid = animal.paid, traits = traits }
			entry.heldId = heldId
			entry.expiresAt = Workspace:GetServerTimeNow() + config().burrow.heldSeconds
			entry.letGoCoins = releaseValue(config().animals[animal.species], traits)
			table.insert(newHeld, heldId)
		end
		table.insert(results, entry)
	end
	if #newHeld > 0 then
		task.delay(config().burrow.heldSeconds, function()
			for _, heldId in newHeld do
				if held[player] and held[player][heldId] then
					local coins = payHeld(player, heldId)
					if heldExpired then
						heldExpired:Fire(player, heldId, coins)
					end
				end
			end
		end)
	end
	PlayerData.MarkDirty(profile)
	publish(player)
	return results
end

-- Releases an owned animal for coins. Returns the coins, or nil if not owned.
-- Sells one animal without telling anyone yet (the caller publishes). Returns the coins paid, nil if not owned.
local function sellOne(player: Player, profile: any, uid: string): number?
	local unique = Inventory.GetUnique(player, uid)
	local animal = if unique then config().animals[unique.Item] else nil
	if not animal then
		return nil
	end
	local coins = releaseValue(animal, profile.Data.Burrow.Traits[uid])
	if not Inventory.RemoveUnique(player, uid) then
		return nil
	end
	profile.Data.Burrow.Traits[uid] = nil
	packOf(profile)[uid] = nil
	Currency.Add(player, COINS, coins, "release")
	PlayerData.MarkDirty(profile)
	return coins
end

function BurrowService.Release(player: Player, uid: string): number?
	local profile = PlayerData.Get(player)
	if not profile then
		return nil
	end
	local coins = sellOne(player, profile, uid)
	if coins then
		publish(player)
	end
	return coins
end

-- S2: may this player sell this animal where they stand? At a Sell stand always; elsewhere only Backpack full's
-- one-tap SELL (plot and backpack both full, and the animal is Weakest's pick). `uid` nil = a sale of several.
local function maySellHere(player: Player, uid: string?): boolean
	if GameConfig.Stations.sellAtStandsOnly ~= true or StationService.AtSell(player) then
		return true
	end
	if not uid or BurrowService.Goes(player) ~= nil then
		return false -- there is room: the one-tap exception is only for a full plot and backpack
	end
	local weakest = BurrowService.Weakest(player)
	return weakest ~= nil and weakest.uid == uid
end

-- One more room (GearService has already charged for it). Returns the new count.
function BurrowService.AddRoom(player: Player): number
	local profile = PlayerData.Get(player)
	if not profile then
		return 0
	end
	profile.Data.Burrow.Rooms += 1
	PlayerData.MarkDirty(profile)
	publish(player)
	return profile.Data.Burrow.Rooms
end

-- True while haul animals wait for an overflow decision.
function BurrowService.HasHeld(player: Player): boolean
	local mine = held[player]
	return mine ~= nil and next(mine) ~= nil
end

-- Rebirth (decision Q8): every animal leaves; rooms and the index stay.
function BurrowService.ResetForRebirth(player: Player)
	local profile = PlayerData.Get(player)
	if not profile then
		return
	end
	local animals = config().animals
	local uids = {}
	for uid, unique in profile.Data.Inventory.Uniques do
		if animals[unique.Item] then
			table.insert(uids, uid)
		end
	end
	for _, uid in uids do
		Inventory.RemoveUnique(player, uid)
		profile.Data.Burrow.Traits[uid] = nil
	end
	profile.Data.Burrow.Pack = {}
	held[player] = nil
	PlayerData.MarkDirty(profile)
	publish(player)
end

-- Coins for an animal let go on a released profile, where Currency.Add cannot run (PlayerData.Get is nil by then):
-- the balance, and the lifetime total Currency.Add would also raise (Earned, which the "coins earned" leaderboard
-- reads; 2026-12-02), each with Currency's own cap.
local MAX_SAFE = 2 ^ 53
local function payReleased(profile: any, coins: number)
	local currency = profile.Data.Currency
	currency.Balances[COINS] = math.min((currency.Balances[COINS] or 0) + coins, config().ceiling)
	if type(currency.Earned) == "table" then
		currency.Earned[COINS] = math.min((currency.Earned[COINS] or 0) + coins, MAX_SAFE - 1)
	end
end

-- For a player who leaves mid-dive or with held animals. PlayerData.Get is
-- already nil at that point, so this writes the released profile directly
-- (here and in the Releasing handler, both through payReleased).
function BurrowService.BankOnRelease(profile: any, haul: { Animal })
	local c = config()
	local burrow = profile.Data.Burrow
	for _, animal in haul do
		local def = c.animals[animal.species]
		if def then
			local traits = cleanTraits(animal.traits)
			local plotUsed, packUsed = counts(profile)
			local where = PlotMath.place(plotUsed, capacityOf(profile), packUsed, packSizeOf(profile))
			if where then
				local uid = HttpService:GenerateGUID(false)
				profile.Data.Inventory.Uniques[uid] = { Item = animal.species, Paid = animal.paid, Created = os.time(), Level = 1 }
				burrow.Traits[uid] = traits
				if where == "pack" then
					packOf(profile)[uid] = true
				end
				local entry = burrow.Index[animal.species]
				if not entry then
					entry = { N = 0 }
					burrow.Index[animal.species] = entry
				end
				entry.N += 1
			else
				payReleased(profile, releaseValue(def, traits))
			end
		end
	end
end

---------------------------------------------------------------------------
-- Remotes
---------------------------------------------------------------------------

local function resolveOverflow(player: Player, heldId: string, uid: string?): Net.Result
	local mine = held[player]
	local h = mine and mine[heldId]
	if not mine or not h then
		return Net.fail("NoHeld")
	end
	if uid == nil then
		return Net.ok({ kept = false, coins = payHeld(player, heldId) })
	end
	local unique = Inventory.GetUnique(player, uid)
	if not unique or not config().animals[unique.Item] then
		return Net.fail("NotOwned")
	end
	local profile = PlayerData.Get(player)
	if not profile then
		return Net.fail("NotReady")
	end
	-- Checks passed; nothing below yields.
	local coins = BurrowService.Release(player, uid)
	if not coins then
		return Net.fail("NotOwned")
	end
	mine[heldId] = nil
	local newUid = add(player, profile, { species = h.species, rarity = config().animals[h.species].rarity, paid = h.paid, traits = h.traits })
	if not newUid then
		-- Cannot happen (a place was just freed), but never lose an animal.
		mine[heldId] = h
		return Net.ok({ kept = false, coins = coins + payHeld(player, heldId) })
	end
	PlayerData.MarkDirty(profile)
	publish(player)
	return Net.ok({ kept = true, coins = coins, uid = newUid })
end

-- My Animals (D1). Each one: the profile, the animal is the player's own (an id, looked up on the server), then the
-- rule; the write follows with no yield. A request for what is already so answers ok without changing anything.
local function ownedAnimal(player: Player, profile: any, uid: string): boolean
	local unique = profile.Data.Inventory.Uniques[uid]
	return unique ~= nil and config().animals[unique.Item] ~= nil and Inventory.GetUnique(player, uid) ~= nil
end

local function putOut(player: Player, uid: string): Net.Result
	local profile = PlayerData.Get(player)
	if not profile then
		return Net.fail("NotReady")
	end
	if not ownedAnimal(player, profile, uid) then
		return Net.fail("NotOwned")
	end
	local pack = packOf(profile)
	if not pack[uid] then
		return Net.ok({ uid = uid, onPlot = true, already = true })
	end
	local plotUsed = counts(profile)
	if plotUsed >= capacityOf(profile) then
		return Net.fail("PlotFull")
	end
	pack[uid] = nil
	PlayerData.MarkDirty(profile)
	publish(player)
	return Net.ok({ uid = uid, onPlot = true })
end

local function takeIn(player: Player, uid: string): Net.Result
	local profile = PlayerData.Get(player)
	if not profile then
		return Net.fail("NotReady")
	end
	if not ownedAnimal(player, profile, uid) then
		return Net.fail("NotOwned")
	end
	local pack = packOf(profile)
	if pack[uid] then
		return Net.ok({ uid = uid, onPlot = false, already = true })
	end
	local _, packUsed = counts(profile)
	if packUsed >= packSizeOf(profile) then
		return Net.fail("BackpackFull")
	end
	pack[uid] = true
	PlayerData.MarkDirty(profile)
	publish(player)
	return Net.ok({ uid = uid, onPlot = false })
end

-- The plot keeps its `spots` best earners (PlotMath.bestPlan, the GUI's own rule); the rest go in the backpack.
local function equipBest(player: Player): Net.Result
	local profile = PlayerData.Get(player)
	if not profile then
		return Net.fail("NotReady")
	end
	local rows = plotRows(profile)
	local best, changes = PlotMath.bestPlan(rows, capacityOf(profile))
	if changes == 0 then
		return Net.ok({ changed = 0 }) -- already the best
	end
	local pack = packOf(profile)
	for _, row in rows do
		pack[row.uid] = if best[row.uid] then nil else true
	end
	PlayerData.MarkDirty(profile)
	publish(player)
	return Net.ok({ changed = changes })
end

local function snapshot(): { any }
	local out = {}
	for _, player in Players:GetPlayers() do
		local index = PlotService.GetIndex(player)
		local profile = PlayerData.Get(player)
		if index and profile then
			table.insert(out, { plot = index, userId = player.UserId, rooms = profile.Data.Burrow.Rooms, animals = listFor(profile) })
		end
	end
	return out
end

local function reconcile(player: Player, profile: any)
	local burrow = profile.Data.Burrow
	local uniques = profile.Data.Inventory.Uniques
	local animals = config().animals
	local changed = false
	for uid in burrow.Traits do
		if not uniques[uid] then
			burrow.Traits[uid] = nil
			changed = true
		end
	end
	for uid, unique in uniques do
		if animals[unique.Item] and not burrow.Traits[uid] then
			burrow.Traits[uid] = { M = PLAIN.M, S = PLAIN.S }
			changed = true
		end
	end
	if type(burrow.Rooms) ~= "number" or burrow.Rooms ~= burrow.Rooms or burrow.Rooms < config().burrow.startRooms then
		burrow.Rooms = config().burrow.startRooms
		changed = true
	elseif burrow.Rooms > GearMath.maxRooms(config().burrow) then
		-- fence levels (2026-12-18): never more than the top level, whatever an older or edited save says
		burrow.Rooms = GearMath.maxRooms(config().burrow)
		changed = true
	elseif burrow.Rooms ~= math.floor(burrow.Rooms) then
		burrow.Rooms = math.floor(burrow.Rooms)
		changed = true
	end
	-- The backpack (D1): only owned animals in it; an older save (every animal on the plot) or a plot over its spots
	-- keeps the best earners out and puts the rest in the backpack.
	local pack = packOf(profile)
	for uid in pack do
		local unique = uniques[uid]
		if not unique or not animals[unique.Item] then
			pack[uid] = nil
			changed = true
		end
	end
	local plotUsed = counts(profile)
	if plotUsed > capacityOf(profile) then
		local onPlot = {}
		for _, row in plotRows(profile) do
			if row.onPlot then
				table.insert(onPlot, row)
			end
		end
		local best = PlotMath.bestPlan(onPlot, capacityOf(profile))
		for _, row in onPlot do
			if not best[row.uid] then
				pack[row.uid] = true
			end
		end
		changed = true
	end
	if changed then
		PlayerData.MarkDirty(profile)
	end
	publish(player)
end

function BurrowService.Init(newConfig: Config)
	assert(cfg == nil, "BurrowService.Init called twice")
	local burrow = newConfig.burrow
	assert(burrow.startRooms >= 1 and burrow.startRooms == math.floor(burrow.startRooms), "BurrowService: startRooms must be a whole number >= 1")
	assert(burrow.animalsPerRoom >= 1 and burrow.animalsPerRoom == math.floor(burrow.animalsPerRoom), "BurrowService: animalsPerRoom must be a whole number >= 1")
	assert(burrow.heldSeconds >= 5, "BurrowService: heldSeconds must be at least 5")
	assert(newConfig.releaseCoinsPerIncome > 0 and newConfig.traitIncomeCap >= 1, "BurrowService: bad economy numbers")
	assert(type(newConfig.ceiling) == "number" and newConfig.ceiling > 0, "BurrowService: ceiling (Limits.currencyCeiling) must be above 0")
	for id, animal in newConfig.animals do
		local def = Inventory.GetDef(id)
		assert(def and not def.stackable, `BurrowService: animal {id} must be a unique item in the Inventory catalog`)
		assert(animal.income > 0, `BurrowService: bad income for {id}`)
	end
	mutationsById = IncomeMath.byId(newConfig.mutations)
	sizesById = IncomeMath.byId(newConfig.sizes)
	assert(mutationsById[PLAIN.M] and sizesById[PLAIN.S], "BurrowService: Mutations needs 'None' and Sizes needs 'Normal'")
	GearMath.validateLadder("Backpacks", newConfig.backpacks, "size")
	GearMath.validateLadder("Habitats", newConfig.habitats, "income")
	assert(newConfig.habitats[1].income == 1, "BurrowService: the free habitat must earn x1")
	for _, tier in newConfig.backpacks do
		assert(tier.size == math.floor(tier.size) and tier.size >= 0, "BurrowService: a backpack's size must be a whole number")
	end
	for i, rarity in newConfig.rarityOrder do
		rarityRank[rarity] = i
	end
	cfg = newConfig

	PlayerData.RegisterSlice("Burrow", function()
		return { Rooms = burrow.startRooms, Traits = {}, Index = {}, LastSeen = 0, Pack = {} }
	end)

	changedPush = Net.Push("Burrow.Changed")
	heldExpired = Net.Push("Burrow.HeldExpired")
	minePush = Net.Push("Burrow.MineChanged")
	local r = newConfig.rates
	Net.Handle("Burrow.Mine", {
		rate = r.BurrowMine,
		args = {},
		handler = function(player: Player): Net.Result
			local profile = PlayerData.Get(player)
			return if profile then Net.ok(mineState(player, profile)) else Net.fail("NotReady")
		end,
	})
	-- The caller's own Index: how many of each species they have ever caught (round 25: the Index screen and the Odds
	-- panel's found marks). Read-only, no arguments, the caller's save only, known species only (a bounded reply).
	Net.Handle("Burrow.Index", {
		rate = r.BurrowIndex,
		args = {},
		handler = function(player: Player): Net.Result
			local profile = PlayerData.Get(player)
			if not profile then
				return Net.fail("NotReady")
			end
			local counts: { [string]: number } = {}
			local index = profile.Data.Burrow.Index
			if type(index) == "table" then
				for species, entry in index do
					if newConfig.animals[species] and type(entry) == "table" and type(entry.N) == "number" and entry.N > 0 then
						counts[species] = entry.N
					end
				end
			end
			return Net.ok({ counts = counts })
		end,
	})
	Net.Handle("Burrow.PutOut", { rate = r.BurrowMove, args = { T.guid }, handler = putOut })
	Net.Handle("Burrow.TakeIn", { rate = r.BurrowMove, args = { T.guid }, handler = takeIn })
	Net.Handle("Burrow.EquipBest", { rate = r.BurrowEquipBest, args = {}, handler = equipBest })
	Net.Handle("Burrow.Snapshot", {
		rate = newConfig.rates.BurrowSnapshot,
		args = {},
		handler = function(_player: Player): Net.Result
			return Net.ok(snapshot())
		end,
	})
	Net.Handle("Burrow.Release", {
		rate = newConfig.rates.BurrowRelease,
		args = { T.guid },
		handler = function(player: Player, uid: string): Net.Result
			if not maySellHere(player, uid) then
				return Net.fail("NotAtStand")
			end
			local coins = BurrowService.Release(player, uid)
			if coins then
				ActivityService.Action(player, "release")
			end
			return if coins then Net.ok({ coins = coins }) else Net.fail("NotOwned")
		end,
	})
	-- S2: the Sell stand's SELL (Gui/Sell picks several, then SURE?). All or what is owned; nothing is sold twice.
	Net.Handle("Burrow.Sell", {
		rate = r.BurrowSell,
		args = { T.array(T.guid, GameConfig.Guards.sellMax) },
		handler = function(player: Player, uids: { string }): Net.Result
			local profile = PlayerData.Get(player)
			if not profile then
				return Net.fail("NotReady")
			end
			if not maySellHere(player, nil) then
				return Net.fail("NotAtStand")
			end
			local seen: { [string]: boolean } = {}
			local coins, sold = 0, 0
			for _, uid in uids do
				if not seen[uid] then
					seen[uid] = true
					local paid = sellOne(player, profile, uid)
					if paid then
						coins += paid
						sold += 1
					end
				end
			end
			if sold == 0 then
				return Net.fail("NotOwned")
			end
			publish(player)
			ActivityService.Action(player, "release")
			return Net.ok({ coins = coins, sold = sold })
		end,
	})
	Net.Handle("Burrow.ResolveOverflow", {
		rate = newConfig.rates.BurrowResolve,
		args = { T.guid, T.optional(T.guid) },
		handler = function(player: Player, heldId: string, uid: string?): Net.Result
			local result = resolveOverflow(player, heldId, uid)
			if result.ok then
				ActivityService.Action(player, "overflow")
			end
			return result
		end,
	})

	PlayerData.Loaded:Connect(reconcile)
	PlayerData.Releasing:Connect(function(player: Player, profile: any)
		-- Held animals leave as coins. Runs before the final save, on the released profile.
		local mine = held[player]
		if mine then
			held[player] = nil
			for _, h in mine do
				payReleased(profile, releaseValue(config().animals[h.species], h.traits))
			end
		end
	end)
	PlotService.Freed:Connect(function(index: number)
		if changedPush then
			changedPush:FireAll(index, 0, 0, {})
		end
	end)
	-- A plot can be given after the save has loaded (Studio's in-memory store loads at once, 2026-12-18): publish again
	-- then, so the plot gets its space, its fence level and its animals at once, and the first fence bought plays.
	PlotService.Assigned:Connect(function(player: Player)
		publish(player)
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		incomeRate[player] = nil
	end)
end

return BurrowService
