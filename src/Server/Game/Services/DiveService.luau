--!strict
-- Dig for Animals: DiveService
-- Install: ServerScriptService/Game/Services/DiveService (ModuleScript)
--
-- The dive, server-side. Per player: Idle -> Charging (the dig bar) -> Diving -> (ride up) -> Idle.
--   * The client sends "start" (with the biome it wants) while its character is in the pit, then "strike" (the dig
--     bar's press), one message per dig swing (no arguments), and "surface". Depth, the lantern, which dens exist,
--     what lives in them and the haul are all decided and held here.
--   * The new world (S1 of the game scripting plan, 2026-12-02): one shared pit, biomes stacked downward. Each player
--     digs on their own floor across the whole pit, drawn by their own client at the Depth this service publishes.
--     Depth is in STUDS below the pit's resting floor; the biomes' ranges come from the world (WorldInfo.rows).
--   * Depth comes ONLY from Dig Power (decision Q18). A biome is open when the saved Dig Power reaches its
--     powerRequired (DigMath.openLayer). A dive may target any open biome; the player's floor carries them to its top
--     for free (Dive.rideSeconds), and the lantern starts after the ride. Digging can never pass the floor of the
--     deepest open biome: reaching it ends the dive ("Limit"; "Floor" at the bottom of the world).
--   * The dig bar (round 15; Max, 2026-12-02): after "start" the client shows a charging bar; "strike" reports when
--     the player pressed. The server judges it itself (Pure/DigBarMath, GameConfig.DigBar): PERFECT gives a head start
--     into the target biome, never past its floor; BAD gives nothing; every result starts the dig. No press within
--     DigBar.timeoutSeconds counts as BAD. Dens are placed and rolled at the strike, below where the dig starts.
--   * The biome reveal (the world's reveal camera): the first time a player's floor passes a biome's ceiling, the
--     profile remembers it (Dig.Seen), the client is told (Dive.Reveal), swings wait Reveal.seconds and the lantern gets
--     them back. A later entry only changes the Layer attribute (the client shows a banner).
--   * Every biome takes the same number of swings to dig through, whatever the gear (DigMath.swingMetres), and
--     DigMath.validateLayers proves the starter lantern can cross any biome while skipping every den. So lanterns,
--     cages, coins and time never add depth.
--   * Depth is published as the player's Depth attribute, at most once per swing; every client draws the diver's floor
--     from it (their own solid, others' as glass).
--   * The lantern is the server's clock: a deadline the reveal can move. When it ends, or the cage is full, or the
--     player surfaces, the haul is banked at once (BurrowService).
--   * A den that is reached becomes a GATE: digging stops there until it is coaxed or skipped (CoaxService). The client
--     knows a den's depth and rarity tier - never the species.
--   * Leaving mid-dive banks what was already coaxed.
--   * Levels (Max, 2026-12-02; GameConfig.Levels, Pure/LevelMath): each biome in three levels, each opened by its own
--     Dig Power; digging stops at the floor of the deepest open level ("Limit", naming the next level to open), and
--     each level's dens roll a luck step higher.
--   * The shovel drop (a block-out, 2026-12-02; GameConfig.Drop, Pure/DropMath): with a drop ending on, the strike
--     throws the shovel instead of starting the ride. Where it stops comes from Dig Power and the bar (DropMath.reach);
--     the luck-by-depth factor is on. Ending "A": one animal is rolled at the strike for the landing biome at the luck
--     shown there and goes in the cage at once (so leaving or dying banks it); Drop.Done (sent as it rides back up) or
--     Drop.keepTimeoutSeconds ends the dive ("Drop", no ride up). Ending "B": step 1's dive starting at that depth, the
--     show taking the ride's place; Drop.Done (a skipped show) starts the swings and the lantern early. The ending is
--     read at Dive.Start (the ReplicatedStorage attribute DropEnding, else the config) and kept for the dive.
-- Remotes: Dive.Start(target?), Dive.Strike(seconds?), Dig.Swing() [listen], Dive.Surface(), Drop.Done()
-- Push:    Dive.Dens(list), Dive.Ended(result), Dive.Reveal(index), Dive.Fx(userId, event, value), Dive.Struck(data)
-- Attributes: Diving, Charging, Depth, Layer, Gate, Carried, CageSize, DiveEndsAt, DiveReadyAt, RecordDepth,
--             RecordLayer, DigPower, OpenLayer, Animals, Dives, SeenBiomes (Layer, OpenLayer and RecordLayer hold biome indexes;
--             the names stay so the old HUD keeps working until S3)
-- Status: the dive's rules ran in Studio on the old map (2026-11-26). The S1 changes ran in Studio on 2026-12-02 (play
-- solo, real E presses): the pit start, the dig bar judged PERFECT and GOOD with their head starts, the ride to biome 3,
-- the reveal of biome 1 mid-dig and of biome 3 on arrival (Seen saved, the lantern +3.9 s), a den gate and a coax,
-- pulling up, death mid-dive, the bar's own press (at 6 s it was GREAT; at 7.2 s BAD, run again live), and
-- the Limit end at biome 1's floor (136 studs,
-- every den skipped, 41 s), the Floor end at biome 4's bottom (520 studs, after a ride and biome 4's reveal). Not run:
-- the server's strike time-out, leaving the dig bar, the lantern end in the new world, leaving mid-dive, two players.
-- Also run: the cage-full end (the first dive's scripted Bunny and Mole plus a rolled Bunny, banked at 60 studs).
-- After an independent review (2026-12-02): the strike checks the pit again (run: a client that left the pit while the
-- bar charged was refused TooFar, its dive dropped, a fresh start allowed); the server's time-out is always BAD; End
-- drops a dive still charging; reveals only up to the deepest open biome; activity counts at the strike (these last
-- four: reviewed, not run).
-- D1 (2026-12-02): Dive.Start refuses "BackpackFull" (data: { weakest }) with the plot and the backpack both full;
-- ending A's strike takes a snack only when armed at the bar and its card says NEW!, the income and where it goes.
-- Reviewed, not run.
-- The shovel drop (2026-12-02) ran in Studio: ending A's roll, keep and bank; ending B's start at the landing and its
-- skip moving the swings and the lantern forward; DropEnding switched live. Not run: the server's strike time-out push
-- (Dive.Struck), leaving or dying mid-drop.
-- The guide slice of S3 (2026-12-12; Max, GUI round 29: "Off for first throw"): ending A's strike reply carries
-- drop.firstThrow on the player's first throw (the client offers no SKIP, hurry or QUICK REVEALS then), and a Drop.Done
-- before that show has landed ends the dive when it lands. Run in Studio 2026-12-12 (desktop, keyboard, a fresh profile, twice): Space, Return and E
-- through the show skipped nothing ("skipped false"); Dives 1 at the landing.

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
local DigBarMath = require(GameShared:WaitForChild("Pure"):WaitForChild("DigBarMath"))
local BiomeBands = require(GameShared:WaitForChild("Pure"):WaitForChild("BiomeBands"))
local DropMath = require(GameShared:WaitForChild("Pure"):WaitForChild("DropMath"))
local LevelMath = require(GameShared:WaitForChild("Pure"):WaitForChild("LevelMath"))
local PlayerData = require(Lib.PlayerData)
local WorldMap = require(script.Parent.WorldMap)
local DenService = require(script.Parent.DenService)
local BurrowService = require(script.Parent.BurrowService)
local ShaftService = require(script.Parent.ShaftService)
local GearService = require(script.Parent.GearService)
local LuckyHourService = require(script.Parent.LuckyHourService)
local Funnel = require(script.Parent.Funnel)
local PassService = require(script.Parent.PassService) -- S5: the Fast Dig pass times the shovel drop
local ActivityService = require(script.Parent.ActivityService)

local T = Net.T

export type Config = {
	layers: { any }, -- the biome rows (WorldInfo.rows)
	animals: { [string]: any },
	dig: any,
	dive: any,
	pit: any,
	digBar: any,
	reveal: any,
	drop: any, -- GameConfig.Drop (the shovel drop block-out)
	levels: any, -- GameConfig.Levels (three levels per biome)
	roll: any?, -- GameConfig.Roll (D3: luck by depth per level in rarestFirst)
	lanterns: { any },
	cages: { any },
	onboarding: any,
	snacks: { [string]: any }, -- GameConfig.Snacks (the Rainbow Cake's PERFECT bar)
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
	chance: number?, -- D3: the animal's own chance on its roll (its 1 in N), for the server-wide announce
	tag: string?, -- D3: what the catch earns (GameConfig.Roll.tags)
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
	charging: boolean, -- between Dive.Start and the dig bar's strike: nothing is dug or rolled yet
	repliedAt: number, -- os.clock() when Dive.Start answered (the dig bar's clock)
	seconds: number, -- the lantern's seconds for this dive
	target: number, -- the biome the player digs in: no dens are placed above it
	densUpTo: number, -- the deepest biome whose dens have been placed (or skipped)
	open: number, -- the deepest biome Dig Power had opened when the dive started
	floor: number, -- studs: the bottom of that biome; digging never passes it
	readyAt: number, -- os.clock() when swings count (after the ride, after a reveal)
	lanternEnd: number, -- os.clock() when the lantern runs out (a reveal moves it)
	dropEnding: string, -- "off" | "A" | "B": the shovel drop's ending for this dive (read at Dive.Start)
	drop: { ending: string, depth: number, struckAt: number, landAt: number }?, -- set at the strike of a drop
}

local DiveService = {}

local cfg: Config? = nil
local dives: { [Player]: Dive } = {}
local busyUntil: { [Player]: number } = {}
local deepestLayer = 1
local rng = Random.new()
local densPush: Net.Push? = nil
local endedPush: Net.Push? = nil
local revealPush: Net.Push? = nil
local fxPush: Net.Push? = nil
local struckPush: Net.Push? = nil

local function config(): Config
	assert(cfg, "DiveService.Init has not run")
	return cfg :: Config
end

-- The shovel drop's ending for a new dive: DevTools "DropEnding" (a ReplicatedStorage attribute) wins over the config.
local function dropEnding(): string
	local live = ReplicatedStorage:GetAttribute("DropEnding")
	if live == "A" or live == "B" or live == "off" then
		return live
	end
	return config().drop.ending
end

local function openFor(power: number): number
	return math.min(DigMath.openLayer(power, config().layers), deepestLayer)
end

-- Publishes Dig Power and the deepest open biome (OpenLayer is display only:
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
		player:SetAttribute("SeenBiomes", table.concat(stats.Seen, ",")) -- display only: a seen biome gets a banner, not the reveal
	end
end

local function setIdle(player: Player)
	player:SetAttribute("Gate", 0)
	player:SetAttribute("Diving", false)
	player:SetAttribute("Charging", false)
	player:SetAttribute("Depth", 0)
	player:SetAttribute("Layer", 1)
	player:SetAttribute("Carried", 0)
	player:SetAttribute("DiveEndsAt", 0)
end

-- The biomes this profile has already seen revealed, as a set.
local function seenSet(stats: any): { [number]: boolean }
	local set: { [number]: boolean } = {}
	for _, index in stats.Seen do
		set[index] = true
	end
	return set
end

-- Asks the engine to stream the world in round a depth for this player (the end of a ride). Never yields the caller.
local function streamAround(player: Player, depth: number)
	task.spawn(function()
		local ok, err = pcall(function()
			player:RequestStreamAroundAsync(WorldMap.PointAt(depth), config().pit.streamTimeout)
		end)
		if not ok and player.Parent == Players then
			warn(`[DiveService] streaming round depth {depth} for {player.Name} failed: {err}`)
		end
	end)
end

-- Generates one biome's dens for a dive, below `from`, and returns what the client may know.
local function addDens(player: Player, dive: Dive, layerIndex: number, from: number?): { any }
	local c = config()
	local layer = c.layers[layerIndex]
	local range = if from and from > layer.from then { from = from, to = layer.to, denSpacing = layer.denSpacing } else layer
	local placements = if dive.firstDive and layerIndex == 1
		then ShaftService.scripted(c.onboarding.firstDive, range, c.dive, rng)
		else ShaftService.place(range, c.dive, rng)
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
			-- With a drop ending on, the luck-by-depth factor is on too (it includes the biome's own luck).
			-- Each level raises the luck inside its biome (GameConfig.Levels.luckStep).
			local level = LevelMath.at(layer, placement.depth, c.levels.count)
			-- D3 (rarest-first): the depth luck (x Roll.perLevel a level) whatever the ending.
			local byDepth = dive.dropEnding ~= "off" or (c.roll ~= nil and c.roll.mode == "rarestFirst")
			local luck = if byDepth then DropMath.luckAt(c.drop, c.layers, placement.depth, c.levels, c.roll) else layer.luck * LevelMath.luck(c.levels, level)
			local roll = DenService.Roll(player, layer.id, dive.snack, luck, level == c.levels.count)
			den = {
				index = #dive.dens + 1, depth = placement.depth, side = placement.side,
				species = roll.species, rarity = roll.rarity,
				paid = roll.paid, mutation = roll.mutation, size = roll.size, easy = false, state = "Waiting",
				p = roll.p, chance = roll.chance, tag = roll.tag,
			}
		end
		table.insert(dive.dens, den)
		table.insert(payload, { i = den.index, d = den.depth, s = den.side, r = den.rarity })
	end
	return payload
end

-- Places dens for every biome from the last one placed down to `reach`,
-- skipping biomes above the dive's target, and tells the diver.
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

local function publishEndsAt(player: Player, dive: Dive)
	player:SetAttribute("DiveEndsAt", Workspace:GetServerTimeNow() + (dive.lanternEnd - os.clock()))
end

-- The lantern's deadline: a timer that checks the dive's lanternEnd when it fires, and waits again if a reveal moved it.
local function scheduleEnd(player: Player, dive: Dive)
	task.delay(math.max(dive.lanternEnd - os.clock(), 0), function()
		if dives[player] ~= dive or dive.ending then
			return
		end
		if os.clock() < dive.lanternEnd - 1e-3 then
			scheduleEnd(player, dive)
		else
			DiveService.End(player, "Lantern")
		end
	end)
end

-- Reveals biome `index` to the player if their profile has not seen it: saves it, tells the client, holds the swings
-- for the shot and gives the lantern the time back. `at`: os.clock() when the shot starts (after a ride, or now).
local function revealIfNew(player: Player, dive: Dive, index: number, at: number)
	local c = config()
	local profile = PlayerData.Get(player)
	if not profile then
		return
	end
	local stats = profile.Data.Dig
	if seenSet(stats)[index] then
		return
	end
	table.insert(stats.Seen, index)
	PlayerData.MarkDirty(profile)
	player:SetAttribute("SeenBiomes", table.concat(stats.Seen, ","))
	local seconds = c.reveal.seconds
	dive.readyAt = math.max(dive.readyAt, at + seconds)
	if c.reveal.creditLantern then
		dive.lanternEnd += seconds
		publishEndsAt(player, dive)
	end
	if revealPush then
		revealPush:Fire(player, index)
	end
	Funnel.mark(player, `biome{index}_revealed`)
end

---------------------------------------------------------------------------
-- Public API (used by CoaxService, SmashService, RebirthService)
---------------------------------------------------------------------------

-- True from the start of a dive (the dig bar included) until the ride up is over.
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

-- True when the player's saved Dig Power has opened biome `index`'s level `level` (the rebirth's gate).
function DiveService.MeetsLevel(player: Player, index: number, level: number): boolean
	local row = config().layers[index]
	return row ~= nil and DiveService.GetPower(player) >= LevelMath.gate(row, level)
end

-- The deepest biome the player's saved Dig Power has opened (1 without a profile).
function DiveService.OpenLayer(player: Player): number
	local profile = PlayerData.Get(player)
	return if profile then openFor(profile.Data.Dig.Power) else 1
end

-- Rebirth (decision Q8): Dig Power goes back to the start, so only biome 1
-- is open again; records and seen biomes stay (history only).
function DiveService.ResetForRebirth(player: Player)
	local profile = PlayerData.Get(player)
	if not profile then
		return
	end
	profile.Data.Dig.Power = config().dig.startPower
	PlayerData.MarkDirty(profile)
	publishStats(player)
end

-- The running dive (not while the dig bar charges or once it is ending).
function DiveService.Get(player: Player): Dive?
	local dive = dives[player]
	return if dive and not dive.ending and not dive.charging then dive else nil
end

-- Ends the dive and banks the haul. Safe to call more than once.
function DiveService.End(player: Player, reason: string)
	local c = config()
	local dive = dives[player]
	if not dive or dive.ending then
		return
	end
	if dive.charging then
		-- Still on the dig bar: nothing was rolled or taken, so the dive is simply dropped (no Dives count, no wait).
		dives[player] = nil
		setIdle(player)
		return
	end
	local profile = PlayerData.Get(player)
	if not profile then
		return -- the player is leaving: the Releasing handler banks the haul
	end
	dive.ending = true
	dive.coax = nil
	DiveService.SetGate(player, dive, nil)
	player:SetAttribute("Charging", false)
	local results: { any } = {}
	do
		results = BurrowService.Deposit(player, dive.carried)
		local stats = profile.Data.Dig
		stats.Dives += 1
		stats.Animals += #dive.carried
		PlayerData.MarkDirty(profile)
		publishStats(player)
		LuckyHourService.CountThrow(player) -- every LuckyHour.freeEveryThrows throws: a free Lucky Hour
		GearService.CountThrow(player, stats.Dives) -- every RainbowCake.freeEveryThrows throws: a free Rainbow Cake
		if #dive.carried > 0 then
			Funnel.mark(player, "first_haul_banked")
		end
		if stats.Animals >= 3 then
			Funnel.mark(player, "three_animals_banked")
		end
	end
	-- Every den of the chosen biome is rolled (and its rarity shown) at the strike, so surfacing early must not be a
	-- free re-roll: after the rope (or a reset) the next dive waits until this dive's lantern would have run out.
	local restFrom = if reason == "Surface" then math.max(os.clock(), dive.lanternEnd) else os.clock()
	-- A shovel drop's ending A never left the rim: no ride up.
	local ascend = if dive.drop and dive.drop.ending == "A" then 0 else c.dive.ascendSeconds
	local ready = restFrom + ascend + c.dive.cooldownSeconds
	busyUntil[player] = ready
	player:SetAttribute("DiveReadyAt", Workspace:GetServerTimeNow() + (ready - os.clock()))
	streamAround(player, 0) -- the ride up ends on the resting floor
	if endedPush then
		-- what training opens next (a biome's level), for the "Too hard!" line
		local nb, nl = LevelMath.next(c.layers, profile.Data.Dig.Power)
		local nextName = if nb and nl and nb <= deepestLayer then `{c.layers[nb].name} {LevelMath.roman(nl)}` else nil
		endedPush:Fire(player, { reason = reason, depth = dive.depth, haul = results, ascendSeconds = ascend, open = dive.open, next = nextName })
	end
	if fxPush then
		fxPush:FireAll(player.UserId, "End", dive.depth)
	end
	-- The player stays "Diving" for the ride up so nothing treats them as fallen.
	task.delay(ascend, function()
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

-- Whether a full cage carries the player up at once (Dive.endWhenCageFull).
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
	if den.chance then
		-- D3: a catch rare enough is told to every player (nothing below GameConfig.Roll.announceOneIn)
		DenService.Announce(player, { species = den.species, rarity = den.rarity, mutation = den.mutation, size = den.size, chance = den.chance, tag = den.tag } :: any)
	end
	return #dive.carried >= dive.capacity
end

---------------------------------------------------------------------------
-- Remote handlers
---------------------------------------------------------------------------

-- A shovel drop's landing counts as depth reached (the record line in its show). Returns the record before it.
local function noteRecord(player: Player, profile: any, depth: number, index: number): number
	local stats = profile.Data.Dig
	local before = stats.RecordDepth
	if depth > before then
		stats.RecordDepth = depth
		stats.RecordLayer = math.max(stats.RecordLayer, index)
		PlayerData.MarkDirty(profile)
		player:SetAttribute("RecordDepth", math.floor(depth * 10 + 0.5) / 10)
		player:SetAttribute("RecordLayer", stats.RecordLayer)
	end
	return before
end

-- A shovel drop falls past every biome above its landing: asks the engine to stream the world in round each crust it
-- breaks and round the landing, all at once at the strike (the fall reaches them seconds later). Never yields.
local function streamDrop(player: Player, depth: number)
	for _, crust in DropMath.crusts(config().layers, depth) do
		if crust.top > 0 then
			streamAround(player, crust.bottom)
		end
	end
	streamAround(player, depth)
end

-- Ending A of the shovel drop: the throw is the whole dig. One animal is rolled now, for the biome the shovel lands
-- in, at the luck shown there (the luck-by-depth factor), and goes in the cage at once: leaving or dying banks it.
-- The client's Drop.Done (as the animal rides back up to the player), or keepTimeoutSeconds after the show, ends the
-- dive. The landing counts as the player's record depth.
local function strikeShovelDrop(player: Player, dive: Dive, profile: any, zone: any, headStart: number): Net.Result
	local c = config()
	local layer = c.layers[dive.target]
	local depth = DropMath.reach(c.drop, c.layers, dive.target, dive.open, profile.Data.Dig.Power, headStart, c.dive.denMargin, c.levels.count)
	local speed = PassService.DropSpeed(player) -- the Fast Dig pass (S5); 1 without it
	local line = DropMath.timeline(c.drop, c.layers, depth, speed)
	local snack = GearService.TakeArmedSnack(player) -- only when armed at the bar (D1), one per throw
	local factor = DropMath.luckAt(c.drop, c.layers, depth, c.levels, c.roll)
	local roll = DenService.Roll(player, layer.id, snack, factor, LevelMath.at(layer, depth, c.levels.count) == c.levels.count)
	Funnel.mark(player, "first_catch") -- the first-session funnel's step 3 (S5)
	local now = os.clock()
	dive.charging = false
	dive.snack = snack
	dive.depth = depth
	dive.layerIndex = dive.target
	dive.readyAt = math.huge -- no swings: the throw is the dig
	dive.lanternEnd = now -- no lantern either, so nothing to wait out after it
	dive.drop = { ending = "A", depth = depth, struckAt = now, landAt = now + line.total }
	table.insert(dive.carried, {
		species = roll.species,
		rarity = roll.rarity,
		paid = roll.paid,
		traits = { M = roll.mutation, S = roll.size },
	})
	-- Depth stays 0: the player stays at the rim, so nobody draws a floor for them down the pit.
	player:SetAttribute("Charging", false)
	player:SetAttribute("Carried", #dive.carried)
	streamDrop(player, depth)
	local record = noteRecord(player, profile, depth, dive.target)
	task.delay(line.total + c.drop.keepTimeoutSeconds, function()
		if dives[player] == dive and not dive.ending then
			DiveService.End(player, "Drop")
		end
	end)
	ActivityService.Action(player, "dive")
	DenService.Announce(player, roll, line.total) -- D3: a catch rare enough, told to every player once the show has landed
	local luck, cap, mult = DenService.Luck(player, snack)
	-- The card (D1): NEW! when the species is not in the player's Index yet (it is added when the dive ends, before the
	-- next throw can start), what it earns a second on the plot (with the Habitat), and where it goes (a free spot, else
	-- the backpack; the start made sure one of them has room).
	local traits = { M = roll.mutation, S = roll.size }
	return Net.ok({
		diveId = dive.id, zone = zone.id, headStart = headStart, target = dive.target, snack = snack, startDepth = depth,
		dens = {}, open = dive.open, capacity = dive.capacity, seconds = 0,
		drop = {
			-- shown luck = min(luck x depth factor, cap) x mult: mult is the Rainbow Cake's x100 past the cap (else 1)
			ending = "A", depth = depth, luck = luck, cap = cap, mult = mult, record = record,
			-- the player's first throw: no SKIP, no hurry, no QUICK REVEALS (Max, GUI round 29: "Off for first throw");
			-- dropDone holds the end until the show has landed
			firstThrow = dive.firstDive,
			speed = speed, -- the Fast Dig pass: the client plays the fall and the ride home at this speed
			animal = {
				species = roll.species, rarity = roll.rarity, mutation = roll.mutation, size = roll.size, p = roll.p,
				-- D3: the animal's own chance (its 1 in N), the tag it earns and the pity it used
				chance = roll.chance, tag = roll.tag, pity = roll.pity,
				new = BurrowService.IsNew(player, roll.species),
				income = BurrowService.RateFor(player, roll.species, traits),
				goes = BurrowService.Goes(player) or "pack",
			},
			event = roll.event, -- D2: the sky event its mutation was rolled under ({ id, name, mutation, boost, endsAt }) or nil
		},
	})
end

-- Begins the dig bar: checks everything a dive needs, then waits for the strike. Nothing is rolled yet.
local function start(player: Player, wanted: number?): Net.Result
	local c = config()
	local profile = PlayerData.Get(player)
	if not profile then
		return Net.fail("NotReady")
	end
	if dives[player] or os.clock() < (busyUntil[player] or 0) then
		return Net.fail("Busy")
	end
	if not WorldMap.InPit(player) then
		return Net.fail("TooFar")
	end
	-- Not while animals from the last haul wait for a plot-full choice: the panel would sit over the dive and
	-- they would usually time out mid-dive (Claude's call, 2026-11-26; RebirthService has the same rule).
	if BurrowService.HasHeld(player) then
		return Net.fail("Held")
	end
	-- The backpack rule (D1, Max: "throws are refused until there is room; nothing is sold automatically"): with every
	-- plot spot and the backpack full there is no throw. The refusal names the weakest animal and what it sells for, so
	-- the client can offer SELL WEAKEST, which goes through the normal sell path (Burrow.Release of that uid).
	if not BurrowService.Goes(player) then
		return Net.fail("BackpackFull", { weakest = BurrowService.Weakest(player) })
	end
	-- Checks passed; nothing below yields.
	local stats = profile.Data.Dig
	-- The target biome: what the player asked for, inside the biomes their Dig Power has opened. A brand-new
	-- profile's first dive always starts at the top.
	local firstDive = stats.Dives == 0
	local open = openFor(stats.Power)
	local target = if firstDive then 1 else math.clamp(wanted or open, 1, open)
	local dive: Dive = {
		id = HttpService:GenerateGUID(false),
		depth = 0,
		layerIndex = target,
		capacity = GearService.Loadout(player).capacity,
		snack = "None", -- taken at the strike, when the dive really starts
		dens = {},
		carried = {},
		gate = nil,
		coax = nil,
		coaxReadyAt = 0,
		ending = false,
		firstDive = firstDive,
		charging = true,
		repliedAt = os.clock(),
		seconds = 0,
		target = target,
		densUpTo = target,
		open = open,
		floor = LevelMath.floor(c.layers[open], stats.Power, c.levels.count), -- the deepest open level's floor
		readyAt = math.huge,
		lanternEnd = math.huge,
		dropEnding = dropEnding(),
		drop = nil,
	}
	dives[player] = dive
	player:SetAttribute("Gate", 0)
	player:SetAttribute("Diving", true)
	player:SetAttribute("Charging", true)
	player:SetAttribute("Depth", 0)
	player:SetAttribute("Layer", target)
	player:SetAttribute("Carried", 0)
	player:SetAttribute("CageSize", dive.capacity)
	player:SetAttribute("DiveEndsAt", 0)
	-- No press: the dig starts as BAD (the bar presses itself sooner on the client: DigBar.autoSeconds). Nobody asked
	-- for this strike, so its dens go to the client as a push.
	task.delay(c.digBar.timeoutSeconds, function()
		if dives[player] == dive and dive.charging then
			local result = DiveService.Strike(player, nil, true)
			if result.ok and densPush and #result.data.dens > 0 then
				densPush:Fire(player, result.data.dens)
			end
			-- A shovel drop needs the whole strike (where it lands, the animal): the client waits for this push.
			if result.ok and result.data.drop and struckPush then
				struckPush:Fire(player, result.data)
			end
		end
	end)
	local B = c.digBar
	return Net.ok({
		diveId = dive.id, target = target, open = open, drop = dive.dropEnding,
		bar = { swing = B.swingSeconds, startDelay = B.startDelay, auto = B.autoSeconds, zones = B.zones },
	})
end

-- The dig bar's press (or the server's time-out, timedOut = true: always BAD): judges it, places and rolls the dens,
-- starts the ride and the lantern. Returns what the client needs to dig.
function DiveService.Strike(player: Player, reported: number?, timedOut: boolean?): Net.Result
	local c = config()
	local dive = dives[player]
	if not dive or dive.ending or not dive.charging then
		return Net.fail("NotCharging")
	end
	local profile = PlayerData.Get(player)
	if not profile then
		return Net.fail("NotReady")
	end
	-- Still in the pit: the bar charges for up to timeoutSeconds, and the ride goes straight down from where the
	-- character stands (S1 review: walking up a stairway meanwhile would ride into the wall). Nothing is rolled yet,
	-- so the dive is simply dropped.
	if not WorldMap.InPit(player) then
		dives[player] = nil
		setIdle(player)
		return Net.fail("TooFar")
	end
	local zone, headStart
	if timedOut then
		zone = DigBarMath.worst(c.digBar)
		headStart = zone.headStart
	else
		zone, headStart = DigBarMath.judge(c.digBar, reported, os.clock() - dive.repliedAt)
	end
	local layer = c.layers[dive.target]
	Funnel.mark(player, "first_throw") -- the first-session funnel's step 2 (S5)
	if dive.dropEnding == "A" then
		-- The Rainbow Cake's full bar (Max, 2026-12-02): armed, the press counts as the best zone whatever its timing (or
		-- none). DropMath.reach still stops at the deepest level already opened: Dig Power's gates stay the grind.
		local armedId = GearService.ArmedSnack(player)
		local armedDef = armedId and c.snacks[armedId]
		if armedDef and armedDef.perfectBar then
			zone = c.digBar.zones[#c.digBar.zones]
			headStart = zone.headStart
		end
		return strikeShovelDrop(player, dive, profile, zone, headStart)
	end
	local startDepth, ride
	local drop: { [string]: any }? = nil
	if dive.dropEnding == "B" then
		-- The shaft: the thrown shovel's landing is where the dig starts; its show takes the ride's place.
		startDepth = DropMath.reach(c.drop, c.layers, dive.target, dive.open, profile.Data.Dig.Power, headStart, c.dive.denMargin, c.levels.count)
		local speed = PassService.DropSpeed(player) -- the Fast Dig pass (S5)
		local line = DropMath.timeline(c.drop, c.layers, startDepth, speed)
		ride = line.total
		dive.drop = { ending = "B", depth = startDepth, struckAt = os.clock(), landAt = os.clock() + line.total }
		drop = { ending = "B", depth = startDepth, speed = speed, record = noteRecord(player, profile, startDepth, dive.target) }
		streamDrop(player, startDepth)
	else
		-- The head start never passes the target biome's floor (nor the dens' margin above it).
		startDepth = DigBarMath.startDepth(layer.from, layer.to, headStart, c.dive.denMargin)
		ride = if dive.target > 1 then c.dive.rideSeconds elseif startDepth > 0 then c.dive.headStartRideSeconds else 0
	end
	local loadout = GearService.Loadout(player)
	local snack = GearService.TakeSnack(player) -- one per dive (decision Q5); "None" if none equipped
	dive.charging = false
	dive.snack = snack
	dive.seconds = loadout.seconds
	dive.depth = startDepth
	dive.layerIndex = dive.target
	dive.readyAt = os.clock() + ride
	dive.lanternEnd = os.clock() + ride + loadout.seconds
	-- Every den of the chosen biome is rolled now, below where the dig starts, so the dive's odds are fixed here.
	local payload = addDens(player, dive, dive.target, startDepth)
	if startDepth > 0 and not drop then
		streamAround(player, startDepth)
	end
	if drop then
		local luck, cap = DenService.Luck(player, snack)
		drop.luck, drop.cap = luck, cap
	end
	-- Arriving below a biome's ceiling it has never seen: the reveal plays when the ride ends.
	local profileSeen = seenSet(profile.Data.Dig)
	if startDepth >= layer.revealAt and not profileSeen[dive.target] then
		revealIfNew(player, dive, dive.target, dive.readyAt)
	end
	player:SetAttribute("Charging", false)
	player:SetAttribute("Depth", math.floor(startDepth * 100 + 0.5) / 100)
	player:SetAttribute("Layer", dive.target)
	publishEndsAt(player, dive)
	scheduleEnd(player, dive)
	if dive.target >= 2 then
		Funnel.mark(player, "first_layer2") -- a ride down never crosses a biome boundary in swing()
	end
	if fxPush then
		fxPush:FireAll(player.UserId, "Start", startDepth)
	end
	ActivityService.Action(player, "dive") -- at the strike: a start dropped on the dig bar is not play (S1 review)
	return Net.ok({
		diveId = dive.id, zone = zone.id, headStart = startDepth - layer.from, seconds = dive.seconds,
		endsAt = player:GetAttribute("DiveEndsAt"), capacity = dive.capacity, dens = payload,
		target = dive.target, snack = snack, startDepth = startDepth, rideSeconds = ride, open = dive.open, drop = drop,
	})
end

local function strike(player: Player, reported: number?): Net.Result
	return DiveService.Strike(player, reported)
end

local function swing(player: Player)
	local c = config()
	local dive = DiveService.Get(player)
	if not dive or dive.gate or dive.coax or os.clock() < dive.readyAt then
		return -- not diving, the dig bar still up, riding, in a reveal, or stopped at a den
	end
	local profile = PlayerData.Get(player)
	if not profile then
		return
	end
	local stats = profile.Data.Dig
	local before = dive.depth
	local target = math.min(dive.depth + DigMath.swingMetres(c.layers[dive.layerIndex]), dive.floor)
	-- Every biome this swing reaches gets its dens first, so a fast swing
	-- cannot pass a den in a biome it has only just entered. The floor of the
	-- deepest open biome belongs to the next biome (DigMath.layerIndex), so
	-- the index is capped at the open biome: a closed biome is never touched.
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
	-- Passing a biome's ceiling for the first time: the reveal.
	local due = BiomeBands.revealDue(c.layers, before, target, seenSet(stats), dive.open)
	if due then
		revealIfNew(player, dive, due, os.clock())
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
	-- so the floor takes them up instead of leaving them waiting.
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
	local dive = dives[player]
	if not dive or dive.ending then
		return Net.fail("NotDiving")
	end
	if dive.charging then
		-- Leaving the dig bar: nothing was rolled or taken, so the dive is simply dropped.
		dives[player] = nil
		setIdle(player)
		return Net.ok(nil)
	end
	DiveService.End(player, "Surface")
	ActivityService.Action(player, "surface")
	return Net.ok(nil)
end

-- The shovel drop's show is over on the client. Ending A: the tap that keeps the animal (already in the cage) ends
-- the dive. Ending B: a skipped show lands early, so the swings and the lantern start now (never sooner than
-- Drop.skipAfter after the strike) instead of when the full show would have ended.
local function dropDone(player: Player): Net.Result
	local c = config()
	local dive = dives[player]
	local drop = dive and dive.drop
	if not dive or not drop or dive.ending or dive.charging then
		return Net.fail("NotDropping")
	end
	if drop.ending == "A" then
		-- The first throw cannot be skipped (Max, GUI round 29: "Off for first throw"): a Drop.Done before its show has
		-- landed ends the dive when it lands, as the full show would (the guide slice of S3, 2026-12-12).
		local wait = if dive.firstDive then drop.landAt - os.clock() else 0
		if wait > 0 then
			task.delay(wait, function()
				if dives[player] == dive and not dive.ending then
					DiveService.End(player, "Drop")
				end
			end)
			return Net.ok(nil)
		end
		DiveService.End(player, "Drop")
		return Net.ok(nil)
	end
	local at = math.max(os.clock(), drop.struckAt + c.drop.skipAfter)
	if at < drop.landAt then
		local shift = drop.landAt - at
		drop.landAt = at
		dive.readyAt -= shift
		dive.lanternEnd -= shift
		publishEndsAt(player, dive)
		scheduleEnd(player, dive) -- the older timer finds the lantern already out and ends the dive on time
	end
	return Net.ok(nil)
end

function DiveService.Init(newConfig: Config)
	assert(cfg == nil, "DiveService.Init called twice")
	local dig, dive = newConfig.dig, newConfig.dive
	assert(dig.swingsPerSecond > 0 and dig.swingsPerSecond <= 20, "DiveService: Dig.swingsPerSecond must be in (0, 20]")
	assert(dig.startPower >= 0 and dig.startPower < dig.maxPower and dig.maxPower < math.huge, "DiveService: need 0 <= Dig.startPower < Dig.maxPower")
	assert(dive.ascendSeconds >= 0 and dive.cooldownSeconds >= 0, "DiveService: bad dive config")
	assert(dive.denJitter >= 0 and dive.denJitter < 0.5 and dive.firstDenAt > 0, "DiveService: bad den placement config")
	assert(dive.rideSeconds >= 0 and dive.rideSeconds <= 10, "DiveService: Dive.rideSeconds must be in [0, 10]")
	assert(dive.headStartRideSeconds >= 0 and dive.headStartRideSeconds <= dive.rideSeconds, "DiveService: Dive.headStartRideSeconds must be in [0, rideSeconds]")
	assert(dive.skipAllowanceSeconds > 0 and dive.denMargin >= 0, "DiveService: bad Dive.skipAllowanceSeconds or denMargin")
	assert(#newConfig.lanterns >= 1 and #newConfig.cages >= 1, "DiveService: each gear ladder needs a starter tier")
	assert(newConfig.lanterns[1].seconds >= 5 and newConfig.cages[1].capacity >= 1, "DiveService: bad starter gear")
	assert(newConfig.reveal.seconds >= 0 and newConfig.reveal.seconds < newConfig.lanterns[1].seconds, "DiveService: Reveal.seconds must be in [0, the starter lantern)")
	assert(newConfig.digBar.timeoutSeconds > newConfig.digBar.autoSeconds, "DiveService: DigBar.timeoutSeconds must be above autoSeconds")
	DigBarMath.validate(newConfig.digBar)
	DropMath.validate(newConfig.drop)
	LevelMath.validate(newConfig.layers, newConfig.levels)
	deepestLayer = DigMath.deepestPlayable(newConfig.layers)
	assert(deepestLayer >= 1, "DiveService: the first biome needs tiers")
	for index = 1, deepestLayer do
		assert(DenService.HasTable(newConfig.layers[index].id), `DiveService: biome {index} has no den table`)
	end
	-- The rule "lanterns, cages and time never add depth", checked at startup.
	DigMath.validateLayers(newConfig.layers, dive, newConfig.lanterns[1].seconds, dig.swingsPerSecond)
	for _, den in newConfig.onboarding.firstDive do
		assert(den.species == nil or newConfig.animals[den.species], "DiveService: onboarding names an unknown animal")
	end
	cfg = newConfig

	PlayerData.RegisterSlice("Dig", function()
		return { Power = dig.startPower, Hits = 0, Dives = 0, RecordDepth = 0, RecordLayer = 1, Animals = 0, Seen = {} }
	end)

	densPush = Net.Push("Dive.Dens")
	endedPush = Net.Push("Dive.Ended")
	revealPush = Net.Push("Dive.Reveal")
	fxPush = Net.Push("Dive.Fx")
	struckPush = Net.Push("Dive.Struck")
	-- The biome picker's numbers (Den.GetOdds): where a throw into biome `index` lands for this player, as the strike
	-- works it out (DropMath.reach without the dig bar's head start). nil: a biome the player cannot throw into (not open
	-- yet, or any but the first before the first throw), or no shovel drop.
	DenService.SetLanding(function(player: Player, index: number): (number?, number?)
		local c = config()
		local profile = PlayerData.Get(player)
		if not profile or dropEnding() == "off" then
			return nil, nil
		end
		local stats = profile.Data.Dig
		local open = openFor(stats.Power)
		if index > open or (stats.Dives == 0 and index ~= 1) then
			return nil, nil
		end
		local depth = DropMath.reach(c.drop, c.layers, index, open, stats.Power, 0, c.dive.denMargin, c.levels.count)
		return DropMath.luckAt(c.drop, c.layers, depth, c.levels, c.roll), LevelMath.at(c.layers[index], depth, c.levels.count)
	end)

	local rates = newConfig.guards.rates
	Net.Handle("Drop.Done", {
		rate = rates.DropDone,
		args = {},
		handler = dropDone,
	})
	Net.Handle("Dive.Start", {
		rate = rates.DiveStart,
		args = { T.optional(T.integer(1, #newConfig.layers)) },
		handler = start,
	})
	Net.Handle("Dive.Strike", {
		rate = rates.DiveStrike,
		args = { T.optional(T.number(0, 60)) },
		handler = strike,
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
		-- Dig Power is the depth key: a damaged value must never strand a player or open every biome.
		local stats = profile.Data.Dig
		stats.Power = DigMath.cleanPower(stats.Power, dig)
		if type(stats.Seen) ~= "table" then
			stats.Seen = {} -- a profile from before the reveal (S1)
		end
		publishStats(player)
		setIdle(player)
		player:SetAttribute("CageSize", GearService.Loadout(player).capacity)
	end)
	-- Leaving mid-dive: what was already coaxed is banked on the released profile.
	PlayerData.Releasing:Connect(function(player: Player, profile: any)
		local current = dives[player]
		if current and not current.ending then
			current.ending = true
			if not current.charging then
				BurrowService.BankOnRelease(profile, current.carried)
				profile.Data.Dig.Dives += 1
				profile.Data.Dig.Animals += #current.carried
			end
		end
	end)
	-- Dying or resetting mid-dive pulls the rope: the dive ends and what was
	-- already coaxed is banked, exactly as if the player had surfaced.
	local function watch(player: Player)
		local function pull()
			local current = dives[player]
			if current and not current.ending then
				surface(player)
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
