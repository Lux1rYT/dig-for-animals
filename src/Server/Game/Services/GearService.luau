--!strict
-- Dig for Animals: GearService
-- Install: ServerScriptService/Game/Services/GearService (ModuleScript)
--
-- The player's loadout: shovel, lantern and cage tiers (bought in order with
-- coins; the best one owned is always used), burrow-room purchases, and the
-- equipped snack. The one place a snack is consumed (one per dive, decision Q5).
-- Snacks themselves are bought through the LihFolk Shop (items "Snack_<id>")
-- and held as Inventory stacks.
-- Decision Q18: a shovel's only stat is luck. ShovelLuck is an EggHatch luck
-- source (registered in Main); a shovel cannot be bought during a dive, so the
-- odds a dive shows are the odds it rolls.
-- Boulders (GameConfig.Smash.boulders) are a fourth ladder: Dig Power per
-- smash at the Boulder Smash station, kept through a rebirth like all gear.
-- D1, the throw loop (Max, 2026-12-02): two more ladders, Backpack (room off the plot, GameConfig.Backpacks) and
-- Habitat (the plot's income, GameConfig.Habitats), in the cage's and the lantern's places; BurrowService reads their
-- tiers from the Gear slice and is refreshed after a purchase. Snacks are armed at the bar: the chip's tap
-- (Gear.ArmSnack) picks the snack and arms one for the next throw; the shovel drop's strike takes it only when armed
-- (TakeArmedSnack), then disarms. The hand dig still takes the equipped snack every dive (TakeSnack).
-- Remotes: Gear.Upgrade(kind, expectedTier?)   kind = "Shovel" | "Lantern" | "Cage" | "Room" | "Boulder" | "Backpack" | "Habitat"
--            expectedTier: the tier the caller means to end on. Already owned = ok with no charge; more than one
--            step ahead = "Stale". So a repeat of the same request never buys twice. A second tap that
--            lands after the reply asks for the next tier and buys it, on every row (2026-11-26 review).
--          Gear.EquipSnack(snackId)
--          Gear.ArmSnack(snackId)   "None" disarms; a snack id equips it and arms one for the next throw (D1)
-- Attributes: ShovelTier, LanternTier, CageTier, BoulderTier, BackpackTier, HabitatTier, Snack, SnackStock_<id>, SnackArmed
-- D1 (Backpack, Habitat, ArmSnack, TakeArmedSnack): reviewed, not run.
-- The Rainbow Cake (2026-12-02): its two stacks (GameConfig.Snacks.RainbowCake bought, RainbowCakeFree earned) are armed
-- like any snack (Gear.ArmSnack) and published as SnackStock_<id>; ArmedSnack lets the strike judge its PERFECT bar;
-- CountThrow gives a free cake every GameConfig.RainbowCake.freeEveryThrows throws; the product's prompt check refuses
-- past maxOwned. Not in SnackOrder: kept through a rebirth. Reviewed, not run.
-- Round 24 (2026-12-05): the packs of 3 and 10 (GameConfig.RainbowCake.packs) get the same prompt check, counting the
-- whole pack. Run in Studio 2026-12-05 through DevTools (Product adds 3 and 10; Prompt answers MaxStock when the
-- pack would not fit under maxOwned).
-- Signal: GearService.Upgraded(player, kind, tier)
-- Status: run in Studio (Phase 2; 2026-11-26 from a client: shovel luck, the dive check, boulder upgrades, a repeated request with the same expected tier, Stale and bad input; on screen: the Chalk Rock upgrade with F).
-- The ActivityService.Action hooks (2026-12-02): Gear.EquipSnack run in Studio (it opened the active-time window); Gear.Upgrade reviewed, not run.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared = ReplicatedStorage:WaitForChild("LihFolk")
local GameShared = ReplicatedStorage:WaitForChild("Game")
local Lib = ServerScriptService:WaitForChild("LihFolk") :: any

local Net = require(Shared:WaitForChild("Net"))
local Signal = require(Shared:WaitForChild("Signal"))
local GearMath = require(GameShared:WaitForChild("Pure"):WaitForChild("GearMath"))
local PlayerData = require(Lib.PlayerData)
local Currency = require(Lib.Currency)
local Inventory = require(Lib.Inventory)
local Receipts = require(Lib.Receipts)
local LuckyMath = require(GameShared:WaitForChild("Pure"):WaitForChild("LuckyMath"))
local BurrowService = require(script.Parent.BurrowService)
local DenService = require(script.Parent.DenService)
local Funnel = require(script.Parent.Funnel)
local ActivityService = require(script.Parent.ActivityService)

local T = Net.T
local COINS = "Coins"
local NONE = "None"

export type Config = {
	shovels: { any },
	lanterns: { any },
	cages: { any },
	backpacks: { any }, -- GameConfig.Backpacks (D1)
	habitats: { any }, -- GameConfig.Habitats (D1)
	boulders: { any }, -- GameConfig.Smash.boulders
	burrow: any,
	snacks: { [string]: any },
	snackOrder: { string },
	luck: any, -- GameConfig.Luck (cap and boostRoom)
	rollMode: string?, -- GameConfig.Roll.mode (D3)
	rainbow: any, -- GameConfig.RainbowCake (its product, the free one, the most owned)
	rates: any, -- GameConfig.Guards.rates
}

export type Loadout = { seconds: number, capacity: number }

local GearService = {}

-- Fired after every purchase: (player, kind, tier). SmashService counts it as the player being there.
GearService.Upgraded = Signal.new()

local cfg: Config? = nil
-- Set from Main once DiveService exists (DiveService requires this module, so it cannot be required back).
local isDiving: (Player) -> boolean = function(_player: Player): boolean
	return false
end

local function config(): Config
	assert(cfg, "GearService.Init has not run")
	return cfg :: Config
end

local LADDERS = { Shovel = "shovels", Lantern = "lanterns", Cage = "cages", Boulder = "boulders", Backpack = "backpacks", Habitat = "habitats" }

-- A snack armed for the next throw (session only: a rejoin starts disarmed).
local armed: { [Player]: boolean } = {}

local function publishSnacks(player: Player)
	local profile = PlayerData.Get(player)
	if not profile then
		return
	end
	local c = config()
	for id in c.snacks do
		if id ~= NONE then
			player:SetAttribute(`SnackStock_{id}`, Inventory.Count(player, id)) -- every snack, the Rainbow Cake's too
		end
	end
	player:SetAttribute("Snack", profile.Data.Gear.Snack)
	player:SetAttribute("SnackArmed", armed[player] == true)
end

local function publish(player: Player)
	local profile = PlayerData.Get(player)
	if not profile then
		return
	end
	local gear = profile.Data.Gear
	player:SetAttribute("ShovelTier", gear.Shovel)
	player:SetAttribute("LanternTier", gear.Lantern)
	player:SetAttribute("CageTier", gear.Cage)
	player:SetAttribute("BoulderTier", gear.Boulder)
	player:SetAttribute("BackpackTier", gear.Backpack)
	player:SetAttribute("HabitatTier", gear.Habitat)
	publishSnacks(player)
end

-- What the next dive uses. Read once, at the start of a dive.
function GearService.Loadout(player: Player): Loadout
	local c = config()
	local profile = PlayerData.Get(player)
	local gear = if profile then profile.Data.Gear else { Shovel = 1, Lantern = 1, Cage = 1 }
	return {
		seconds = c.lanterns[gear.Lantern].seconds,
		capacity = c.cages[gear.Cage].capacity,
	}
end

-- The luck of the player's shovel (1 without a profile). Never yields: it is
-- an EggHatch luck source, called for every roll and odds request.
function GearService.ShovelLuck(player: Player): number
	local profile = PlayerData.Get(player)
	if not profile then
		return 1
	end
	return GearMath.shovelLuck(config().shovels, profile.Data.Gear.Shovel)
end

-- Main passes DiveService.IsDiving here.
function GearService.SetDivingCheck(fn: (Player) -> boolean)
	isDiving = fn
end

-- The tier the player owns in one ladder ("Shovel", "Lantern", "Cage" or
-- "Boulder"), clamped into the ladder. Never yields; 1 without a profile.
function GearService.Tier(player: Player, kind: string): number
	local ladder = (config() :: any)[LADDERS[kind]]
	local profile = PlayerData.Get(player)
	local tier = if profile and ladder then profile.Data.Gear[kind] else nil
	if type(tier) ~= "number" or tier ~= tier then
		return 1
	end
	return math.clamp(math.floor(tier), 1, #ladder)
end

-- The snack this dive uses, taken from the stack now. Returns "None" when no
-- snack is equipped or none are left (and unequips it then).
function GearService.TakeSnack(player: Player): string
	local profile = PlayerData.Get(player)
	if not profile then
		return NONE
	end
	local gear = profile.Data.Gear
	local id = gear.Snack
	if id == NONE or not config().snacks[id] then
		return NONE
	end
	if not DenService.CanUseSnack(player, id) or not Inventory.RemoveStack(player, id, 1) then
		gear.Snack = NONE
		PlayerData.MarkDirty(profile)
		publishSnacks(player)
		return NONE
	end
	if Inventory.Count(player, id) <= 0 then
		gear.Snack = NONE -- the last one: the next dive goes without
	end
	PlayerData.MarkDirty(profile)
	publishSnacks(player)
	return id
end

-- The shovel drop's strike (D1): the snack only when one was armed at the bar, and the arm is used up either way.
function GearService.TakeArmedSnack(player: Player): string
	if not armed[player] then
		return NONE
	end
	armed[player] = nil
	local id = GearService.TakeSnack(player)
	publishSnacks(player)
	return id
end

-- The snack armed for the next throw, or nil (the strike reads it to judge the Rainbow Cake's PERFECT bar).
function GearService.ArmedSnack(player: Player): string?
	local profile = PlayerData.Get(player)
	if not armed[player] or not profile then
		return nil
	end
	local id = profile.Data.Gear.Snack
	return if id ~= NONE and config().snacks[id] then id else nil
end

-- After each counted throw (DiveService): a free Rainbow Cake every GameConfig.RainbowCake.freeEveryThrows throws, for
-- every account (an unpaid stack, so restricted accounts can use it too).
function GearService.CountThrow(player: Player, throws: number)
	local R = config().rainbow
	if R and LuckyMath.freeDue(throws, R.freeEveryThrows) then
		Inventory.Add(player, R.freeId, 1)
		publishSnacks(player)
	end
end

-- The snack that TakeSnack would use, without taking it (for checks).
function GearService.EquippedSnack(player: Player): string
	local profile = PlayerData.Get(player)
	return if profile then profile.Data.Gear.Snack else NONE
end

-- Rebirth (decision Q8): snacks go, gear stays.
function GearService.ResetForRebirth(player: Player)
	local c = config()
	local profile = PlayerData.Get(player)
	if not profile then
		return
	end
	for _, id in c.snackOrder do
		local count = if id ~= NONE then Inventory.Count(player, id) else 0
		if count > 0 then
			Inventory.RemoveStack(player, id, count)
		end
	end
	profile.Data.Gear.Snack = NONE
	armed[player] = nil
	PlayerData.MarkDirty(profile)
	publishSnacks(player)
end

local function upgrade(player: Player, kind: string, expected: number?): Net.Result
	local c = config()
	local profile = PlayerData.Get(player)
	if not profile then
		return Net.fail("NotReady")
	end
	-- A dive's odds are fixed when it starts (Q5); a new shovel would change the luck of its later rolls.
	if kind == "Shovel" and isDiving(player) then
		return Net.fail("Diving")
	end
	local gear = profile.Data.Gear
	-- The caller says which tier it means to end on: a repeated tap is answered without charging again.
	if expected then
		local owned = if kind == "Room" then profile.Data.Burrow.Rooms else gear[kind]
		if owned >= expected then
			return Net.ok({ kind = kind, tier = owned, already = true })
		elseif expected > owned + 1 then
			return Net.fail("Stale")
		end
	end
	local price: number?
	local nextTier: any = nil
	if kind == "Room" then
		price = GearMath.roomPrice(profile.Data.Burrow.Rooms, c.burrow)
	else
		nextTier = GearMath.nextTier((c :: any)[LADDERS[kind]], gear[kind])
		price = if nextTier then nextTier.price else nil
	end
	if not price then
		return Net.fail("MaxReached")
	end
	if not Currency.CanAfford(player, COINS, price) then
		return Net.fail("NotEnough")
	end
	-- Checks passed; nothing below yields.
	if not Currency.Spend(player, COINS, price, `gear:{kind}`) then
		return Net.fail("NotEnough")
	end
	local tier: number
	if kind == "Room" then
		tier = BurrowService.AddRoom(player)
	else
		gear[kind] += 1
		tier = gear[kind]
	end
	PlayerData.MarkDirty(profile)
	publish(player)
	if kind == "Backpack" or kind == "Habitat" then
		BurrowService.Refresh(player) -- the backpack's size or the plot's income changed
	end
	Funnel.mark(player, "first_upgrade")
	if kind == "Boulder" then
		Funnel.mark(player, "first_boulder")
	end
	GearService.Upgraded:Fire(player, kind, tier)
	ActivityService.Action(player, "upgrade")
	return Net.ok({ kind = kind, tier = tier })
end

local function equipSnack(player: Player, snackId: string): Net.Result
	local profile = PlayerData.Get(player)
	if not profile then
		return Net.fail("NotReady")
	end
	if snackId ~= NONE then
		local allowed, why = DenService.CanUseSnack(player, snackId)
		if not allowed then
			return Net.fail(why or "Restricted")
		end
		if Inventory.Count(player, snackId) < 1 then
			return Net.fail("NotOwned")
		end
	end
	profile.Data.Gear.Snack = snackId
	if snackId == NONE then
		armed[player] = nil
	end
	PlayerData.MarkDirty(profile)
	publishSnacks(player)
	ActivityService.Action(player, "snack")
	return Net.ok({ snack = snackId })
end

-- The snack chip at the bar (D1): a snack id equips that snack and arms one for the next throw; "None" disarms. The
-- same checks as equipping (allowed for this account, at least one owned). Nothing is taken until the strike.
local function armSnack(player: Player, snackId: string): Net.Result
	local profile = PlayerData.Get(player)
	if not profile then
		return Net.fail("NotReady")
	end
	if snackId == NONE then
		armed[player] = nil
		publishSnacks(player)
		return Net.ok({ snack = profile.Data.Gear.Snack, armed = false })
	end
	local allowed, why = DenService.CanUseSnack(player, snackId)
	if not allowed then
		return Net.fail(why or "Restricted")
	end
	if Inventory.Count(player, snackId) < 1 then
		return Net.fail("NotOwned")
	end
	profile.Data.Gear.Snack = snackId
	armed[player] = true
	PlayerData.MarkDirty(profile)
	publishSnacks(player)
	ActivityService.Action(player, "snack")
	return Net.ok({ snack = snackId, armed = true })
end

-- Old or edited saves: tiers clamped into the ladders, unknown snack unequipped.
local function reconcile(player: Player, profile: any)
	local c = config()
	local gear = profile.Data.Gear
	for kind, ladder in LADDERS do
		local tier = gear[kind]
		if type(tier) ~= "number" or tier ~= tier or tier < 1 then
			gear[kind] = 1
		else
			gear[kind] = math.clamp(math.floor(tier), 1, #(c :: any)[ladder])
		end
	end
	if type(gear.Snack) ~= "string" or not c.snacks[gear.Snack] then
		gear.Snack = NONE
	end
	publish(player)
end

function GearService.Init(newConfig: Config)
	assert(cfg == nil, "GearService.Init called twice")
	GearMath.validateLadder("Shovels", newConfig.shovels, "luck")
	assert(newConfig.shovels[1].luck == 1, "GearService: the free shovel must have luck 1")
	-- Snack luck: None is 1, the others rise along SnackOrder.
	local topSnackLuck = 1
	for _, id in newConfig.snackOrder do
		local snack = newConfig.snacks[id]
		local luck = if snack then snack.luck or 1 else 1
		assert(type(luck) == "number" and luck == luck and luck >= 1 and luck < math.huge, `GearService: snack {id} needs a luck >= 1`)
		if id == NONE then
			assert(luck == 1, "GearService: 'None' must have luck 1")
		else
			assert(luck > topSnackLuck, `GearService: snack {id} must have more luck than the one before it in SnackOrder`)
			topSnackLuck = luck
		end
	end
	local L = newConfig.luck
	local best = newConfig.shovels[#newConfig.shovels].luck * topSnackLuck
	-- the room check is the ranked roll's (D3's rarest-first roll has no cap: GameConfig.Roll.mode)
	assert(newConfig.rollMode == "rarestFirst" or best * L.boostRoom <= L.cap + 1e-9, `GearService: best coin luck x{best} must leave x{L.boostRoom} of room under Luck.cap x{L.cap}`)
	GearMath.validateLadder("Lanterns", newConfig.lanterns, "seconds")
	GearMath.validateLadder("Cages", newConfig.cages, "capacity")
	GearMath.validateLadder("Backpacks", newConfig.backpacks, "size")
	GearMath.validateLadder("Habitats", newConfig.habitats, "income")
	GearMath.validateBoulders(newConfig.boulders)
	GearMath.validateRooms(newConfig.burrow)
	assert(newConfig.snacks[NONE] and newConfig.snacks[NONE].price == 0, "GearService: Snacks needs a free 'None'")
	for _, id in newConfig.snackOrder do
		assert(newConfig.snacks[id], `GearService: SnackOrder names unknown snack {id}`)
		if id ~= NONE then
			local def = Inventory.GetDef(id)
			assert(def and def.stackable, `GearService: snack {id} must be a stackable Inventory item`)
		end
	end
	cfg = newConfig

	PlayerData.RegisterSlice("Gear", function()
		return { Shovel = 1, Lantern = 1, Cage = 1, Boulder = 1, Backpack = 1, Habitat = 1, Snack = NONE }
	end)

	local r = newConfig.rates
	Net.Handle("Gear.Upgrade", {
		rate = r.GearUpgrade,
		args = { T.oneOf({ "Shovel", "Lantern", "Cage", "Room", "Boulder", "Backpack", "Habitat" }), T.optional(T.integer(2, 1000)) },
		handler = upgrade,
	})
	Net.Handle("Gear.EquipSnack", {
		rate = r.GearSnack,
		args = { T.key(newConfig.snacks) },
		handler = equipSnack,
	})
	-- The Rainbow Cake's products (the single cake, and round 24's packs of 3 and 10): never past maxOwned cakes
	-- (bought and free together), the whole pack counted, so nobody pays for cakes that do not fit.
	local R = newConfig.rainbow
	if R then
		local sold = { { productKey = R.productKey, count = 1 } }
		for _, pack in R.packs or {} do
			table.insert(sold, pack)
		end
		for _, item in sold do
			if Receipts.GetProduct(item.productKey) then
				Receipts.SetPromptCheck(item.productKey, function(player: Player): (boolean, string?)
					if not PlayerData.Get(player) then
						return false, "NotReady"
					end
					if Inventory.Count(player, R.paidId) + Inventory.Count(player, R.freeId) + item.count > R.maxOwned then
						return false, "MaxStock"
					end
					return true, nil
				end)
			end
		end
	end
	Net.Handle("Gear.ArmSnack", {
		rate = r.GearArmSnack,
		args = { T.key(newConfig.snacks) },
		handler = armSnack,
	})

	PlayerData.Loaded:Connect(reconcile)
	Inventory.Changed:Connect(function(player: Player)
		publishSnacks(player)
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		armed[player] = nil
	end)
end

return GearService
