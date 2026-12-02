--!strict
-- Dig for Animals: DiveService
-- Install: ServerScriptService/Game/Services/DiveService (ModuleScript)
--
-- The dive, server-side. Per player: Idle -> Diving -> (winch) -> Idle.
--   * The client sends "start" (with the layer it wants), one message per dig
--     swing (no arguments), and "surface". Depth, the lantern, which dens
--     exist, what lives in them and the haul are all decided and held here.
--   * Depth comes ONLY from Dig Power (decision Q18). A layer is open when the
--     saved Dig Power reaches its powerRequired (DigMath.openLayer). A dive
--     may target any open layer; a free winch ride (Dive.rideSeconds) lowers
--     the diver to its top, and the lantern starts after the ride. Digging can
--     never pass the floor of the deepest open layer: reaching it ends the
--     dive ("Limit"; "Floor" at the bottom of the world).
--   * Every layer takes the same number of swings to dig through, whatever the
--     gear (DigMath.swingMetres), and DigMath.validateLayers proves the starter
--     lantern can cross any layer while skipping every den. So lanterns,
--     cages, coins and time never add depth.
--   * Depth is in metres. It is published as the player's Depth attribute, at
--     most once per swing; every client draws the dirt in the shaft from it.
--   * The lantern is the server's clock. When it ends, or the cage is full, or
--     the player surfaces, the haul is banked at once (BurrowService).
--   * A den that is reached becomes a GATE: digging stops there until it is
--     coaxed or skipped (CoaxService). The client knows a den's depth, wall
--     and rarity tier - never the species.
--   * Leaving mid-dive banks what was already coaxed.
-- Remotes: Dive.Start(target?), Dig.Swing() [listen], Dive.Surface()
-- Push:    Dive.Dens(list), Dive.Ended(result), Dive.Fx(userId, event, value)
-- Attributes: Diving, Depth, Layer, Gate, Carried, CageSize, DiveEndsAt, DiveReadyAt, RecordDepth, RecordLayer, DigPower, OpenLayer, Animals, Dives
-- Status: run in Studio (2026-11-26, from a client): the Dig Power gate (target clamped to the deepest open layer), the ride down, 125 swings to a Limit end, the early-surface lock. Phases 1-2 parts run in Studio.
-- The "Held" refusal (no dive while a burrow-full choice waits, 2026-11-26): run in Studio (two starts refused while three animals waited).
-- The ActivityService.Action hooks (dive, a dig swing that moves the digger, surface; 2026-12-02): reviewed, not run.

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("LihFolk")
local GameShared = ReplicatedStorage:WaitForChild("Game")
local Lib = ServerScriptService:WaitForChild("LihFolk") :: any

local Net = require(Shared:WaitForChild("Net"))
local DigMath = require(GameShared:WaitForChild("Pure"):WaitForChild("DigMath"))
local PlayerData = require(Lib.PlayerData)
local PlotService = require(script.Parent.PlotService)
local DenService = require(script.Parent.DenService)
local BurrowService = require(script.Parent.BurrowService)
local ShaftService = require(script.Parent.ShaftService)
local GearService = require(script.Parent.GearService)
local Funnel = require(script.Parent.Funnel)
local ActivityService = require(script.Parent.ActivityService)

local T = Net.T

export type Config = {
	layers: { any },
	animals: { [string]: any },
	dig: any,
	dive: any,
	lanterns: { any },
	cages: { any },
	onboarding: any,
	guards: any, -- GameConfig.Guards
}

export type Den = {
	index: number,
	depth: number,
	side: string,
	species: string,
	rarity: string,
	paid: boolean,
	mutation: string,
	size: string,
	easy: boolean,
	state: string, -- "Waiting" | "Taken" | "Skipped"
	p: number?, -- the rolled chance of this animal (nil for a scripted grant)
}

export type Coax = { index: number, startedAt: number, class: string, easy: boolean }

export type Dive = {
	id: string,
	depth: number,
	layerIndex: number,
	capacity: number,
	snack: string,
	dens: { Den },
	carried: { BurrowService.Animal },
	gate: number?, -- index of the den the digger is stopped at
	coax: Coax?,
	coaxReadyAt: number,
	ending: boolean,
	firstDive: boolean,
	target: number, -- the layer the player fishes in: no dens are placed above it
	densUpTo: number, -- the deepest layer whose dens have been placed (or skipped)
	open: number, -- the deepest layer Dig Power had opened when the dive started
	floor: number, -- metres: the bottom of that layer; digging never passes it
	readyAt: number, -- os.clock() when the ride down ends; swings before it are ignored
	lanternEnd: number, -- os.clock() when the lantern runs out
}

local DiveService = {}

local cfg: Config? = nil
local dives: { [Player]: Dive } = {}
local busyUntil: { [Player]: number } = {}
local deepestLayer = 1
local rng = Random.new()
local densPush: Net.Push? = nil
local endedPush: Net.Push? = nil
local fxPush: Net.Push? = nil

local function config(): Config
	assert(cfg, "DiveService.Init has not run")
	return cfg :: Config
end

local function openFor(power: number): number
	return math.min(DigMath.openLayer(power, config().layers), deepestLayer)
end

-- Publishes Dig Power and the deepest open layer (OpenLayer is display only:
-- every check works it out again from the saved Dig Power).
function DiveService.PublishPower(player: Player)
	local profile = PlayerData.Get(player)
	if not profile then
		return
	end
	local power = profile.Data.Dig.Power
	local open = openFor(power)
	local before = player:GetAttribute("OpenLayer")
	player:SetAttribute("DigPower", power)
	if before ~= open then
		player:SetAttribute("OpenLayer", open)
		if type(before) == "number" and open > before then
			Funnel.mark(player, `layer{open}_open`)
		end
	end
end

local function publishStats(player: Player)
	local profile = PlayerData.Get(player)
	if profile then
		local stats = profile.Data.Dig
		DiveService.PublishPower(player)
		player:SetAttribute("RecordDepth", math.floor(stats.RecordDepth * 10 + 0.5) / 10)
		player:SetAttribute("RecordLayer", stats.RecordLayer)
		player:SetAttribute("Animals", stats.Animals)
		player:SetAttribute("Dives", stats.Dives) -- the client's first-dive rule matches the server's (Dives == 0)
	end
end

local function setIdle(player: Player)
	player:SetAttribute("Gate", 0)
	player:SetAttribute("Diving", false)
	player:SetAttribute("Depth", 0)
	player:SetAttribute("Layer", 1)
	player:SetAttribute("Carried", 0)
	player:SetAttribute("DiveEndsAt", 0)
end

-- Generates one layer's dens for a dive and returns what the client may know.
local function addDens(player: Player, dive: Dive, layerIndex: number): { any }
	local c = config()
	local layer = c.layers[layerIndex]
	local placements = if dive.firstDive and layerIndex == 1
		then ShaftService.scripted(c.onboarding.firstDive, layer, c.dive, rng)
		else ShaftService.place(layer, c.dive, rng)
	local payload = {}
	for _, placement in placements do
		if #dive.dens >= c.guards.maxDensPerDive then
			break
		end
		local den: Den
		if placement.species then
			-- A scripted onboarding den is a grant, not a roll.
			den = {
				index = #dive.dens + 1, depth = placement.depth, side = placement.side,
				species = placement.species, rarity = c.animals[placement.species].rarity,
				paid = false, mutation = "None", size = "Normal", easy = placement.easy == true, state = "Waiting",
			}
		else
			local roll = DenService.Roll(player, layer.id, dive.snack)
			den = {
				index = #dive.dens + 1, depth = placement.depth, side = placement.side,
				species = roll.species, rarity = roll.rarity,
				paid = roll.paid, mutation = roll.mutation, size = roll.size, easy = false, state = "Waiting",
				p = roll.p,
			}
		end
		table.insert(dive.dens, den)
		table.insert(payload, { i = den.index, d = den.depth, s = den.side, r = den.rarity })
	end
	return payload
end

-- Places dens for every layer from the last one placed down to `reach`,
-- skipping layers above the dive's target, and tells the diver.
local function placeDensTo(player: Player, dive: Dive, reach: number)
	while dive.densUpTo < reach do
		dive.densUpTo += 1
		if dive.densUpTo >= dive.target then
			local payload = addDens(player, dive, dive.densUpTo)
			if densPush and #payload > 0 then
				densPush:Fire(player, payload)
			end
		end
	end
end

---------------------------------------------------------------------------
-- Public API (used by CoaxService, SmashService, RebirthService)
---------------------------------------------------------------------------

-- True from the start of a dive until the winch ride is over.
function DiveService.IsDiving(player: Player): boolean
	return dives[player] ~= nil
end

-- Adds Dig Power (Boulder Smash). Returns the new total.
function DiveService.AddPower(player: Player, amount: number): number
	local profile = PlayerData.Get(player)
	if not profile then
		return 0
	end
	local stats = profile.Data.Dig
	if type(amount) ~= "number" or amount ~= amount or amount <= 0 or amount == math.huge then
		return stats.Power -- a bad amount never touches the depth key
	end
	stats.Power = math.min(stats.Power + amount, config().dig.maxPower)
	stats.Hits = (stats.Hits or 0) + 1
	PlayerData.MarkDirty(profile)
	DiveService.PublishPower(player)
	return stats.Power
end

function DiveService.GetPower(player: Player): number
	local profile = PlayerData.Get(player)
	return if profile then profile.Data.Dig.Power else 0
end

-- The deepest layer the player's saved Dig Power has opened (1 without a profile).
function DiveService.OpenLayer(player: Player): number
	local profile = PlayerData.Get(player)
	return if profile then openFor(profile.Data.Dig.Power) else 1
end

-- Rebirth (decision Q8): Dig Power goes back to the start, so only Grass Roots
-- is open again; records stay (history only).
function DiveService.ResetForRebirth(player: Player)
	local profile = PlayerData.Get(player)
	if not profile then
		return
	end
	profile.Data.Dig.Power = config().dig.startPower
	PlayerData.MarkDirty(profile)
	publishStats(player)
end

function DiveService.Get(player: Player): Dive?
	local dive = dives[player]
	return if dive and not dive.ending then dive else nil
end

-- Ends the dive and banks the haul. Safe to call more than once.
function DiveService.End(player: Player, reason: string)
	local c = config()
	local dive = dives[player]
	if not dive or dive.ending then
		return
	end
	local profile = PlayerData.Get(player)
	if not profile then
		return -- the player is leaving: the Releasing handler banks the haul
	end
	dive.ending = true
	dive.coax = nil
	DiveService.SetGate(player, dive, nil)
	local results: { any } = {}
	do
		results = BurrowService.Deposit(player, dive.carried)
		local stats = profile.Data.Dig
		stats.Dives += 1
		stats.Animals += #dive.carried
		PlayerData.MarkDirty(profile)
		publishStats(player)
		if #dive.carried > 0 then
			Funnel.mark(player, "first_haul_banked")
		end
		if stats.Animals >= 3 then
			Funnel.mark(player, "three_animals_banked")
		end
	end
	-- Every den of the chosen layer is rolled (and its rarity shown) at the start, so surfacing early must not be a
	-- free re-roll: after the rope (or a reset) the next dive waits until this dive's lantern would have run out.
	local restFrom = if reason == "Surface" then math.max(os.clock(), dive.lanternEnd) else os.clock()
	local ready = restFrom + c.dive.ascendSeconds + c.dive.cooldownSeconds
	busyUntil[player] = ready
	player:SetAttribute("DiveReadyAt", Workspace:GetServerTimeNow() + (ready - os.clock()))
	if endedPush then
		endedPush:Fire(player, { reason = reason, depth = dive.depth, haul = results, ascendSeconds = c.dive.ascendSeconds, open = dive.open })
	end
	if fxPush then
		fxPush:FireAll(player.UserId, "End", dive.depth)
	end
	-- The player stays "Diving" for the winch ride so nothing treats them as fallen.
	task.delay(c.dive.ascendSeconds, function()
		if dives[player] == dive then
			dives[player] = nil
			if player.Parent == Players then
				setIdle(player)
			end
		end
	end)
end

-- Sets or clears the den the digger is stopped at. The client reads the Gate
-- attribute (a den index, 0 for none) to know when to offer the coax; it must
-- not guess from Depth, which is rounded for display.
function DiveService.SetGate(player: Player, dive: Dive, index: number?)
	dive.gate = index
	player:SetAttribute("Gate", index or 0)
end

-- Whether a full cage winches the player up at once (Dive.endWhenCageFull).
function DiveService.EndWhenFull(): boolean
	return config().dive.endWhenCageFull == true
end

-- Adds a coaxed animal to the haul. Returns true when the cage is now full.
function DiveService.Carry(player: Player, dive: Dive, den: Den): boolean
	table.insert(dive.carried, {
		species = den.species,
		rarity = den.rarity,
		paid = den.paid,
		traits = { M = den.mutation, S = den.size },
	})
	player:SetAttribute("Carried", #dive.carried)
	return #dive.carried >= dive.capacity
end

---------------------------------------------------------------------------
-- Remote handlers
---------------------------------------------------------------------------

local function start(player: Player, wanted: number?): Net.Result
	local c = config()
	local profile = PlayerData.Get(player)
	if not profile then
		return Net.fail("NotReady")
	end
	if dives[player] or os.clock() < (busyUntil[player] or 0) then
		return Net.fail("Busy")
	end
	local plot = PlotService.Get(player)
	if not plot or not PlotService.IsNear(player, plot.digSite, c.dive.siteRadius) then
		return Net.fail("TooFar")
	end
	-- Not while animals from the last haul wait for a burrow-full choice: the panel would sit over the dive and
	-- they would usually time out mid-dive (Claude's call, 2026-11-26; RebirthService has the same rule).
	if BurrowService.HasHeld(player) then
		return Net.fail("Held")
	end
	-- Checks passed; nothing below yields.
	local stats = profile.Data.Dig
	-- The target layer: what the player asked for, inside the layers their Dig
	-- Power has opened. A brand-new profile's first dive always starts at the top.
	local firstDive = stats.Dives == 0
	local open = openFor(stats.Power)
	local target = if firstDive then 1 else math.clamp(wanted or open, 1, open)
	local ride = if target > 1 then c.dive.rideSeconds else 0
	local startDepth = c.layers[target].from
	local loadout = GearService.Loadout(player)
	local snack = GearService.TakeSnack(player) -- one per dive (decision Q5); "None" if none equipped
	local seconds = loadout.seconds
	local dive: Dive = {
		id = HttpService:GenerateGUID(false),
		depth = startDepth,
		layerIndex = target,
		capacity = loadout.capacity,
		snack = snack,
		dens = {},
		carried = {},
		gate = nil,
		coax = nil,
		coaxReadyAt = 0,
		ending = false,
		firstDive = firstDive,
		target = target,
		densUpTo = target,
		open = open,
		floor = c.layers[open].to,
		readyAt = os.clock() + ride,
		lanternEnd = os.clock() + ride + seconds,
	}
	dives[player] = dive
	-- Every den of the chosen layer is rolled now, so the odds of the dive are fixed at its start.
	local payload = addDens(player, dive, target)
	local endsAt = Workspace:GetServerTimeNow() + ride + seconds
	player:SetAttribute("Gate", 0)
	player:SetAttribute("Diving", true)
	player:SetAttribute("Depth", math.floor(startDepth * 100 + 0.5) / 100)
	player:SetAttribute("Layer", target)
	player:SetAttribute("Carried", 0)
	player:SetAttribute("CageSize", dive.capacity)
	player:SetAttribute("DiveEndsAt", endsAt)
	task.delay(ride + seconds, function()
		if dives[player] == dive then
			DiveService.End(player, "Lantern")
		end
	end)
	if target >= 2 then
		Funnel.mark(player, "first_layer2") -- a ride down never crosses a layer boundary in swing()
	end
	if fxPush then
		fxPush:FireAll(player.UserId, "Start", startDepth)
	end
	ActivityService.Action(player, "dive")
	return Net.ok({
		diveId = dive.id, seconds = seconds, endsAt = endsAt, capacity = dive.capacity, dens = payload,
		target = target, snack = snack, startDepth = startDepth, rideSeconds = ride, open = open,
	})
end

local function swing(player: Player)
	local c = config()
	local dive = DiveService.Get(player)
	if not dive or dive.gate or dive.coax or os.clock() < dive.readyAt then
		return -- not diving, still riding down, or stopped at a den
	end
	local profile = PlayerData.Get(player)
	if not profile then
		return
	end
	local stats = profile.Data.Dig
	local target = math.min(dive.depth + DigMath.swingMetres(c.layers[dive.layerIndex]), dive.floor)
	-- Every layer this swing reaches gets its dens first, so a fast swing
	-- cannot pass a den in a layer it has only just entered. The floor of the
	-- deepest open layer belongs to the next layer (DigMath.layerIndex), so
	-- the index is capped at the open layer: a closed layer is never touched.
	placeDensTo(player, dive, math.min(DigMath.layerIndex(target, c.layers), dive.open))

	-- Stop at the next den that is still waiting (unless the cage is full).
	if #dive.carried < dive.capacity then
		for _, den in dive.dens do
			if den.state == "Waiting" and den.depth > dive.depth - 1e-9 then
				if target >= den.depth - 1e-6 then
					target = den.depth
					DiveService.SetGate(player, dive, den.index)
				end
				break
			end
		end
	end
	target = math.min(target, dive.floor)
	if target > dive.depth + 1e-6 then
		ActivityService.Action(player, "dig") -- only a swing that moves the digger counts as play
	end
	dive.depth = target
	Funnel.mark(player, "first_dig")

	local layerIndex = math.min(DigMath.layerIndex(target, c.layers), dive.open)
	if layerIndex ~= dive.layerIndex then
		dive.layerIndex = layerIndex
		player:SetAttribute("Layer", layerIndex)
		if fxPush then
			fxPush:FireAll(player.UserId, "Layer", layerIndex)
		end
		if layerIndex >= 2 then
			Funnel.mark(player, "first_layer2")
		end
	end
	player:SetAttribute("Depth", math.floor(target * 100 + 0.5) / 100)
	if target > stats.RecordDepth then
		stats.RecordDepth = target
		stats.RecordLayer = math.max(stats.RecordLayer, layerIndex)
		PlayerData.MarkDirty(profile)
		player:SetAttribute("RecordDepth", math.floor(target * 10 + 0.5) / 10)
		player:SetAttribute("RecordLayer", stats.RecordLayer)
	end
	-- The bottom of what this player may dig: nothing is left to do down here,
	-- so the winch takes them up instead of leaving them waiting.
	if target >= dive.floor - 1e-6 then
		if dive.open < deepestLayer then
			Funnel.mark(player, "first_limit")
			DiveService.End(player, "Limit")
		else
			DiveService.End(player, "Floor")
		end
	end
end

local function surface(player: Player): Net.Result
	if not DiveService.Get(player) then
		return Net.fail("NotDiving")
	end
	DiveService.End(player, "Surface")
	ActivityService.Action(player, "surface")
	return Net.ok(nil)
end

function DiveService.Init(newConfig: Config)
	assert(cfg == nil, "DiveService.Init called twice")
	local dig, dive = newConfig.dig, newConfig.dive
	assert(dig.swingsPerSecond > 0 and dig.swingsPerSecond <= 20, "DiveService: Dig.swingsPerSecond must be in (0, 20]")
	assert(dig.startPower >= 0 and dig.startPower < dig.maxPower and dig.maxPower < math.huge, "DiveService: need 0 <= Dig.startPower < Dig.maxPower")
	assert(dive.siteRadius > 0 and dive.ascendSeconds >= 0 and dive.cooldownSeconds >= 0, "DiveService: bad dive config")
	assert(dive.denJitter >= 0 and dive.denJitter < 0.5 and dive.firstDenAt > 0, "DiveService: bad den placement config")
	assert(dive.rideSeconds >= 0 and dive.rideSeconds <= 10, "DiveService: Dive.rideSeconds must be in [0, 10]")
	assert(dive.skipAllowanceSeconds > 0 and dive.denMargin >= 0, "DiveService: bad Dive.skipAllowanceSeconds or denMargin")
	assert(#newConfig.lanterns >= 1 and #newConfig.cages >= 1, "DiveService: each gear ladder needs a starter tier")
	assert(newConfig.lanterns[1].seconds >= 5 and newConfig.cages[1].capacity >= 1, "DiveService: bad starter gear")
	deepestLayer = DigMath.deepestPlayable(newConfig.layers)
	assert(deepestLayer >= 1, "DiveService: the first layer needs tiers")
	for index = 1, deepestLayer do
		assert(DenService.HasTable(newConfig.layers[index].id), `DiveService: layer {index} has no den table`)
	end
	-- The rule "lanterns, cages and time never add depth", checked at startup.
	DigMath.validateLayers(newConfig.layers, dive, newConfig.lanterns[1].seconds, dig.swingsPerSecond)
	for _, den in newConfig.onboarding.firstDive do
		assert(den.species == nil or newConfig.animals[den.species], "DiveService: onboarding names an unknown animal")
	end
	cfg = newConfig

	PlayerData.RegisterSlice("Dig", function()
		return { Power = dig.startPower, Hits = 0, Dives = 0, RecordDepth = 0, RecordLayer = 1, Animals = 0 }
	end)

	densPush = Net.Push("Dive.Dens")
	endedPush = Net.Push("Dive.Ended")
	fxPush = Net.Push("Dive.Fx")
	local rates = newConfig.guards.rates
	Net.Handle("Dive.Start", {
		rate = rates.DiveStart,
		args = { T.optional(T.integer(1, #newConfig.layers)) },
		handler = start,
	})
	Net.Listen("Dig.Swing", {
		-- The design rate is the sustained cap; the burst absorbs jitter.
		rate = { burst = rates.DigSwingBurst, perSecond = dig.swingsPerSecond },
		args = {},
		handler = swing,
	})
	Net.Handle("Dive.Surface", {
		rate = rates.DiveSurface,
		args = {},
		handler = surface,
	})

	PlayerData.Loaded:Connect(function(player: Player, profile: any)
		-- Dig Power is the depth key: a damaged value must never strand a player or open every layer.
		local stats = profile.Data.Dig
		stats.Power = DigMath.cleanPower(stats.Power, dig)
		publishStats(player)
		setIdle(player)
		player:SetAttribute("CageSize", GearService.Loadout(player).capacity)
	end)
	-- Leaving mid-dive: what was already coaxed is banked on the released profile.
	PlayerData.Releasing:Connect(function(player: Player, profile: any)
		local dive = dives[player]
		if dive and not dive.ending then
			dive.ending = true
			BurrowService.BankOnRelease(profile, dive.carried)
			profile.Data.Dig.Dives += 1
			profile.Data.Dig.Animals += #dive.carried
		end
	end)
	-- Dying or resetting mid-dive pulls the rope: the dive ends and what was
	-- already coaxed is banked, exactly as if the player had surfaced.
	local function watch(player: Player)
		local function pull()
			if DiveService.Get(player) then
				DiveService.End(player, "Surface")
			end
		end
		local function onCharacter(character: Model)
			local humanoid = character:WaitForChild("Humanoid", newConfig.guards.humanoidWaitSeconds)
			if humanoid and humanoid:IsA("Humanoid") then
				humanoid.Died:Connect(pull)
			end
		end
		player.CharacterAdded:Connect(onCharacter)
		player.CharacterRemoving:Connect(pull)
		if player.Character then
			task.spawn(onCharacter, player.Character)
		end
	end
	Players.PlayerAdded:Connect(watch)
	for _, player in Players:GetPlayers() do
		watch(player)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		busyUntil[player] = nil
		task.delay(newConfig.guards.leaveGraceSeconds, function()
			dives[player] = nil
		end)
	end)
end

return DiveService
