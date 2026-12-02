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
-- Remotes: Burrow.Snapshot(), Burrow.Release(uid), Burrow.ResolveOverflow(heldId, uid?)
-- Push:    Burrow.Changed(plotIndex, ownerUserId, rooms, list), Burrow.HeldExpired(heldId, coins)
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
local PlayerData = require(Lib.PlayerData)
local Currency = require(Lib.Currency)
local Inventory = require(Lib.Inventory)
local PlotService = require(script.Parent.PlotService)
local ActivityService = require(script.Parent.ActivityService)

local T = Net.T
local COINS = "Coins"

export type Config = {
	animals: { [string]: any },
	mutations: { any },
	sizes: { any },
	burrow: any, -- GameConfig.Burrow
	releaseCoinsPerIncome: number,
	traitIncomeCap: number,
	ceiling: number, -- GameConfig.Limits.currencyCeiling: the most coins a balance holds
	rates: any, -- GameConfig.Guards.rates
}

export type Traits = { M: string, S: string }
export type Animal = { species: string, rarity: string, paid: boolean, traits: Traits }
-- A held entry also carries expiresAt (server time, Workspace:GetServerTimeNow(); the client counts down to it) and
-- letGoCoins (what letting it go pays, the same number payHeld pays).
export type Banked = { species: string, rarity: string, mutation: string, size: string, uid: string?, heldId: string?, expiresAt: number?, letGoCoins: number?, isNew: boolean }

type Held = { species: string, paid: boolean, traits: Traits }

local BurrowService = {}
BurrowService.Changed = Signal.new() -- (player)

local cfg: Config? = nil
local held: { [Player]: { [string]: Held } } = {}
local incomeRate: { [Player]: number } = {}
local changedPush: Net.Push? = nil
local heldExpired: Net.Push? = nil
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

local function capacityOf(profile: any): number
	return profile.Data.Burrow.Rooms * config().burrow.animalsPerRoom
end

local function listFor(profile: any): { any }
	local animals = config().animals
	local traits = profile.Data.Burrow.Traits
	local out = {}
	for uid, unique in profile.Data.Inventory.Uniques do
		if animals[unique.Item] then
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

local function rateOf(profile: any): number
	local animals = config().animals
	local traits = profile.Data.Burrow.Traits
	local total = 0
	for uid, unique in profile.Data.Inventory.Uniques do
		local animal = animals[unique.Item]
		if animal then
			total += incomeOf(animal, traits[uid])
		end
	end
	return total
end

local function publish(player: Player)
	local profile = PlayerData.Get(player)
	if not profile then
		return
	end
	local list = listFor(profile)
	incomeRate[player] = rateOf(profile)
	player:SetAttribute("BurrowCount", #list)
	player:SetAttribute("BurrowCapacity", capacityOf(profile))
	local index = PlotService.GetIndex(player)
	if index and changedPush then
		changedPush:FireAll(index, player.UserId, profile.Data.Burrow.Rooms, list)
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

-- Adds one animal if there is room. Returns its uid, or nil. No push.
local function add(player: Player, profile: any, animal: Animal): string?
	local burrow = profile.Data.Burrow
	if not config().animals[animal.species] or countIn(profile) >= capacityOf(profile) then
		return nil
	end
	local ok, _, uids = Inventory.Add(player, animal.species, 1, { paid = animal.paid })
	if not ok or not uids or not uids[1] then
		return nil
	end
	local uid = uids[1]
	burrow.Traits[uid] = cleanTraits(animal.traits)
	local entry = burrow.Index[animal.species]
	if not entry then
		entry = { N = 0 }
		burrow.Index[animal.species] = entry
	end
	entry.N += 1
	return uid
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
		local uid = add(player, profile, animal)
		local entry: Banked = { species = animal.species, rarity = animal.rarity, mutation = traits.M, size = traits.S, uid = uid, heldId = nil, isNew = isNew }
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
function BurrowService.Release(player: Player, uid: string): number?
	local profile = PlayerData.Get(player)
	if not profile then
		return nil
	end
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
	Currency.Add(player, COINS, coins, "release")
	PlayerData.MarkDirty(profile)
	publish(player)
	return coins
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
			if countIn(profile) < capacityOf(profile) then
				local uid = HttpService:GenerateGUID(false)
				profile.Data.Inventory.Uniques[uid] = { Item = animal.species, Paid = animal.paid, Created = os.time(), Level = 1 }
				burrow.Traits[uid] = traits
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
	if type(burrow.Rooms) ~= "number" or burrow.Rooms < config().burrow.startRooms then
		burrow.Rooms = config().burrow.startRooms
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
	cfg = newConfig

	PlayerData.RegisterSlice("Burrow", function()
		return { Rooms = burrow.startRooms, Traits = {}, Index = {}, LastSeen = 0 }
	end)

	changedPush = Net.Push("Burrow.Changed")
	heldExpired = Net.Push("Burrow.HeldExpired")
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
			local coins = BurrowService.Release(player, uid)
			if coins then
				ActivityService.Action(player, "release")
			end
			return if coins then Net.ok({ coins = coins }) else Net.fail("NotOwned")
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
	Players.PlayerRemoving:Connect(function(player: Player)
		incomeRate[player] = nil
	end)
end

return BurrowService
