--!strict
-- Dig for Animals: DenService
-- Install: ServerScriptService/Game/Services/DenService (ModuleScript)
--
-- What lives in a den. One function, computeFinals(), builds the odds for
-- (player, layer, snack) from the layer's table and the player's effective
-- luck. The den roll, the odds panel and the shop's before/after preview all
-- call it, so they cannot diverge (the EggHatch pattern from LihFolk Systems;
-- vault: Paid Random Items and Odds Disclosure in Practice).
--   * Luck comes from EggHatch.GetEffectiveLuck: one function, one cap, paid
--     sources excluded for restricted players. EggHatch has no eggs here; it
--     is the luck authority only. Its sources: the shovel (registered in
--     Main, decision Q18) and any timed boost; the dive's snack is passed in
--     as the extra multiplier, so shovel x snack x boosts share one cap.
--   * DenTables.finals shapes that one luck number with one rule
--     (GameConfig.Luck: ranked or the library rule).
--   * A roll is "paid" when the snack is paid or a paid luck source
--     contributed. That flag travels with the animal (Inventory Paid) for the
--     paid-trading gate.
--   * Odds are disclosed for every snack, paid or not.
--   * Sky events (D2, Max approved 2026-12-02): while one runs (Shared/Sky, the same moment on every server) its
--     mutation's weight is x SkyEvents.boost in the mutation table (one table per event, built at start). The roll and
--     the odds panel read the event running at that moment, so the odds shown are the odds rolled; the roll reports
--     the event it used (the drop's luck card shows it).
--   * Paid boost previews (Lucky Hour, 2026-12-02): PreviewBoost gives the before/after a purchase would make, and
--     Den.GetOdds(snackId, "LuckyHour") the whole odds table with it applied, both from the same computeFinals, so the
--     odds shown before the purchase are the odds it would roll. Restricted players get no paid boost in either.
--   * The Rainbow Cake (2026-12-02): a snack with `liftsCap` rolls at the usual luck (EggHatch's, capped) x its luck, the
--     cap lifted to cap x its luck for that throw only (Pure/LuckyMath.lifted). The same luckFor serves the roll, the odds
--     panel (Den.GetOdds("RainbowCake")) and Den.PreviewSnack, so the odds shown are the odds rolled.
--   * D3, the genre's odds (GameConfig.Roll.mode = "rarestFirst", Max approved 2026-12-05): the species roll is
--     Pure/RollMath's rarest-first walk over GameConfig.Roll.tables (each animal's base "1 in N", caught with chance
--     min(1, luck / N), the biome's commonest as the fallback). No luck cap (EggHatch's cap is Roll.ceiling). Mutations
--     and sizes take no luck. The soft pity on each biome's rarest animal lives in the profile's Pity slice
--     ({ [biome id] = expected catches missed }); the walk, the odds panel and the previews read the same pity, so the
--     odds shown are the odds rolled. A roll reports the animal's chance, the tag it earns (Roll.tags) and the pity
--     it used (real odds, Max 2026-12-07: never multiplied by the mutation's and size's; depth luck x1 at every
--     biome's top); DenService.Announce tells every player about a catch rarer than
--     Roll.announceOneIn. The odds panel and the shop previews show each biome at its first level (the top of the
--     biome); each level deeper is x Roll.perLevel. "ranked" keeps the roll described above.
--   * The biome picker (2026-12-07, GUI round 32 / G38): Den.GetOdds' layers[i] also carry where a throw into that
--     biome lands for this player (DiveService registers it with SetLanding: the strike's own DropMath.reach, without
--     the dig bar's head start): landLuck (the total luck there: shovel, snack, boosts and the depth factor), level (1 ..
--     Levels.count) and rarestHere (the biome's rarest animal's "1 in N" there), from the same computeFinals as the roll.
--     Only for the biomes the player can throw into; nil in "ranked" mode. Run in Studio (2026-12-07): at 20K Dig Power
--     biomes 1-3 land in level III (x4.48, x24.0, x128.7) and Glow Circuit in level I (x235.9, its top x153.9).
-- Remotes: Den.GetOdds(snackId, preview?), Den.Preview(), Den.PreviewSnack(snackId)
-- Pushes: Den.RareCatch({ name, userId, species, speciesName, rarity, mutation, size, oneIn, text, tag }) to everyone
-- D3 (the rarest-first path, the Pity slice, Announce): reviewed, not run.
-- D2 (the event tables, Roll's event, GetDisplayOdds' event): reviewed, not run.
-- Status: run in Studio (2026-11-26, from a client): shovel luck, the ranked rule, Den.GetOdds and Den.Preview; snack luck too (the Odds panel's Carrot tab at x1.21, one Carrot dive). The x8 cap never reached.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared = ReplicatedStorage:WaitForChild("LihFolk")
local GameShared = ReplicatedStorage:WaitForChild("Game")
local Pure = GameShared:WaitForChild("Pure")
local Lib = ServerScriptService:WaitForChild("LihFolk") :: any

local Net = require(Shared:WaitForChild("Net"))
local Odds = require(Shared:WaitForChild("Odds"))
local DenTables = require(Pure:WaitForChild("DenTables"))
local DigMath = require(Pure:WaitForChild("DigMath"))
local GearMath = require(Pure:WaitForChild("GearMath"))
local SkyEvents = require(Pure:WaitForChild("SkyEvents"))
local LuckyMath = require(Pure:WaitForChild("LuckyMath"))
local RollMath = require(Pure:WaitForChild("RollMath"))
local Sky = require(GameShared:WaitForChild("Sky"))
local PlayerData = require(Lib.PlayerData)
local Policy = require(Lib.Policy)
local EggHatch = require(Lib.EggHatch)

local T = Net.T
local NONE = "None"

export type Config = {
	layers: { any },
	snacks: { [string]: any },
	rarities: { [string]: any },
	rarityOrder: { string },
	animals: { [string]: any },
	mutations: { any },
	sizes: { any },
	maxLuck: number,
	luck: any, -- GameConfig.Luck
	roll: any?, -- GameConfig.Roll (D3: mode, tables, pity, tags, announceOneIn)
	levels: any?, -- GameConfig.Levels (holdRarestToLastLevel)
	sky: any, -- GameConfig.Sky (D2)
	skyEvents: any, -- GameConfig.SkyEvents (D2)
	shovels: { any }, -- GameConfig.Shovels (for the preview's next tier)
	rates: any, -- GameConfig.Guards.rates
}

-- event: the sky event the mutation was rolled under (nil: none running)
-- chance: the animal's own chance on this roll (= p; Max, 2026-12-07: the catch card and the announcement show the
-- animal's 1 in N, the mutation and size as their own tags, never one multiplied number); tag: what it earns by that
-- (Roll.tags) or nil;
-- pity: the soft pity's multiplier this roll used on the biome's rarest animal (1: none)
export type Roll = {
	species: string, rarity: string, paid: boolean, mutation: string, size: string, p: number, event: { [string]: any }?,
	chance: number, tag: string?, pity: number,
}

local DenService = {}

local cfg: Config? = nil
-- The biome picker: (player, biome index) -> the depth luck where a throw there lands and its level; nil when the player
-- cannot throw there. DiveService registers it (SetLanding).
local landing: ((Player, number) -> (number?, number?))? = nil
local tables: DenTables.Tables = {}
local heldTables: DenTables.Tables = {} -- each biome without its rarest tier (Levels.holdRarestToLastLevel)
local mutationTiers: { Odds.Tier } = {}
local eventTiers: { [string]: { Odds.Tier } } = {} -- the mutation table while each sky event runs (D2)
local boostPreviews: { [string]: (Player) -> number } = {} -- name -> the multiplier a purchase would add now
local sizeTiers: { Odds.Tier } = {}
local deepest = 1
local rng = Random.new()
-- D3 (rarest-first)
local rollRows: { [string]: { RollMath.Row } } = {} -- each biome's table (GameConfig.Roll.tables)
local heldRows: { [string]: { RollMath.Row } } = {} -- the same without its rarest animal (Levels.holdRarestToLastLevel)
local rarestRow: { [string]: RollMath.Row } = {} -- each biome's rarest animal (the pity's)
local layerIndex: { [string]: number } = {}
local rareCatchPush: any = nil

local function config(): Config
	assert(cfg, "DenService.Init has not run")
	return cfg :: Config
end

-- The one luck number for (player, snack): shovel x snack x boosts, capped.
-- `extra` multiplies on top (the shop preview's next-shovel step).
local function luckFor(player: Player, snackId: string, extra: number?, extraPaid: boolean?): (number, boolean)
	local c = config()
	local snack = c.snacks[snackId] or c.snacks[NONE]
	if snack.liftsCap then
		-- the Rainbow Cake: the usual capped luck (shovel, boosts, depth), then x its luck past the cap
		local base, paidBase = EggHatch.GetEffectiveLuck(player, extra, extraPaid == true)
		return LuckyMath.lifted(base, c.maxLuck, snack.luck or 1), paidBase or snack.paid == true
	end
	return EggHatch.GetEffectiveLuck(player, (snack.luck or 1) * (extra or 1), snack.paid == true or extraPaid == true)
end

local function rarestFirst(): boolean
	local c = config()
	return c.roll ~= nil and c.roll.mode == "rarestFirst"
end

-- D3: the soft pity. Pity[biome id] counts the expected catches of the biome's rarest animal the player has missed
-- since the last one (each roll adds that animal's chance without pity); RollMath.pity turns it into a multiplier.
local function pityProgress(player: Player, layerId: string): number
	local profile = PlayerData.Get(player)
	local slice = profile and profile.Data.Pity
	local v = type(slice) == "table" and slice[layerId]
	return if type(v) == "number" and v == v and v > 0 and v < math.huge then v else 0
end

local function pityMult(player: Player, layerId: string): number
	local c = config()
	if not rarestFirst() or not rarestRow[layerId] then
		return 1
	end
	return RollMath.pity(c.roll.pity, pityProgress(player, layerId), 1)
end

-- The biome's table for a roll (D3) and whether its rarest animal is in it.
local function rowsFor(layerId: string, lastLevel: boolean?): ({ RollMath.Row }, boolean)
	local c = config()
	if c.levels and c.levels.holdRarestToLastLevel == true and lastLevel == false and heldRows[layerId] then
		return heldRows[layerId], false
	end
	return rollRows[layerId], true
end

-- The luck at the top of a biome on top of every other luck: the biome's own factor. Under D3 the depth luck starts
-- again at x1 at every biome's top (Max, 2026-12-07: real odds), so a biome's top is its own factor alone. The odds
-- panel and the shop previews use it (a roll gets the landing's own factor from DiveService).
local function entryLuck(layer: any): number
	return if type(layer.luck) == "number" then layer.luck else 1
end

-- The single source of truth for (player, layer, snack).
local function computeFinals(player: Player, layerId: string, snackId: string, extra: number?, lastLevel: boolean?, extraPaid: boolean?): ({ Odds.Final }, number, boolean)
	local luck, paidLuck = luckFor(player, snackId, extra, extraPaid)
	local c = config()
	if rarestFirst() then
		local rows, hasRarest = rowsFor(layerId, lastLevel)
		local pity = if hasRarest then { [rarestRow[layerId].id] = pityMult(player, layerId) } else nil
		return RollMath.finals(rows, luck, pity) :: any, luck, paidLuck
	end
	-- off by default: the same animals on every level
	local held = c.levels and c.levels.holdRarestToLastLevel == true and lastLevel == false and heldTables[layerId]
	return DenTables.finals(if held then held else tables[layerId], luck, c.luck), luck, paidLuck
end

-- Mutation and size are two more rolls with their own tables, shaped by the
-- same rule at the den's luck. Nothing moves while every row has lucky = false.
-- D3: mutations and sizes take no luck (they roll at x1), so luck moves the animal alone.
local function traitFinals(tiers: { Odds.Tier }, luck: number): { Odds.Final }
	return DenTables.finals(tiers, if rarestFirst() then 1 else luck, config().luck)
end

-- The chance of the biome's rarest animal in `finals`, as "1 in N".
local function rarestText(finals: { Odds.Final }, layerId: string): string
	if rarestFirst() then
		local id = rarestRow[layerId].id
		for _, final in finals do
			if final.id == id then
				return RollMath.oneIn(final.p)
			end
		end
		return RollMath.oneIn(0)
	end
	return Odds.OneIn(Odds.ChanceAtOrAbove(finals, #tables[layerId]))
end

local function rarestName(layerId: string): string
	local c = config()
	if rarestFirst() then
		return c.animals[rarestRow[layerId].id].name
	end
	local tiers = tables[layerId]
	return c.animals[tiers[#tiers].items[1].id].name
end

-- The mutation table at this moment, and the sky event behind it (nil: none running).
local function mutationsNow(): ({ Odds.Tier }, SkyEvents.Running?)
	local ev = Sky.eventAt()
	if ev and eventTiers[ev.id] then
		return eventTiers[ev.id], ev
	end
	return mutationTiers, nil
end

local function eventInfo(ev: SkyEvents.Running?): { [string]: any }?
	if not ev then
		return nil
	end
	return { id = ev.id, name = ev.name, mutation = ev.mutation, boost = ev.boost, endsAt = ev.endsAt }
end

-- A paid snack is a paid random item: refused for restricted players, server-side.
function DenService.CanUseSnack(player: Player, snackId: string): (boolean, string?)
	local snack = config().snacks[snackId]
	if not snack then
		return false, "Invalid"
	end
	if snack.paid == true and not Policy.CanBuyPaidRandom(player) then
		return false, "Restricted"
	end
	return true, nil
end

-- The luck a roll for (player, snack) uses, and the cap over it (the shovel drop's luck number: the client shows
-- min(this x the depth factor, cap), which is what DenService.Roll applies with that factor as biomeLuck).
-- The Rainbow Cake (liftsCap): the luck without it, the usual cap, and its multiplier; the client shows
-- min(luck x depth factor, cap) x mult, which is LuckyMath.lifted on that throw. Other snacks: mult 1.
function DenService.Luck(player: Player, snackId: string): (number, number, number)
	local c = config()
	local snack = c.snacks[snackId]
	if snack and snack.liftsCap then
		return (EggHatch.GetEffectiveLuck(player)), c.maxLuck, snack.luck or 1
	end
	local luck = luckFor(player, snackId)
	return luck, c.maxLuck, 1
end

-- True when the layer has animals to roll.
function DenService.HasTable(layerId: string): boolean
	return tables[layerId] ~= nil
end

-- Rolls the animal in one den: species, then mutation, then size.
-- `biomeLuck`: the biome's own luck factor (GameConfig.Biomes[i].luck, 1 = off), under the same cap.
-- `lastLevel`: whether the den is on its biome's last level (only matters with Levels.holdRarestToLastLevel on).
function DenService.Roll(player: Player, layerId: string, snackId: string, biomeLuck: number?, lastLevel: boolean?): Roll
	local c = config()
	local mutations, ev = mutationsNow()
	local species, rarity, p, luck, paidLuck, pity
	if rarestFirst() then
		luck, paidLuck = luckFor(player, snackId, biomeLuck)
		local rows, hasRarest = rowsFor(layerId, lastLevel)
		local rarest = rarestRow[layerId]
		pity = if hasRarest then pityMult(player, layerId) else 1
		local row, chance = RollMath.pick(rows, luck, rng, c.roll.step, if hasRarest then { [rarest.id] = pity } else nil)
		species, rarity, p = row.id, row.tier or c.animals[row.id].rarity, chance
		-- the pity counts the rarest animal's chance without pity; catching it starts the count again
		local profile = PlayerData.Get(player)
		if hasRarest and profile and type(profile.Data.Pity) == "table" then
			profile.Data.Pity[layerId] = if row.id == rarest.id then nil else pityProgress(player, layerId) + RollMath.chance(rarest.oneIn, RollMath.luckOf(rarest, luck))
		end
	else
		local finals
		finals, luck, paidLuck = computeFinals(player, layerId, snackId, biomeLuck, lastLevel)
		local pick = Odds.Pick(finals, rng)
		species, rarity, p, pity = pick.id, pick.tier, pick.p, 1
	end
	local mutation = Odds.Pick(traitFinals(mutations, luck), rng)
	local size = Odds.Pick(traitFinals(sizeTiers, luck), rng)
	-- The catch's "1 in N" is the animal's own chance, the same number as its Odds row (Max, 2026-12-07: real odds; the
	-- mutation and the size show as their own tags, not multiplied in).
	return {
		species = species,
		rarity = rarity,
		paid = c.snacks[snackId].paid == true or paidLuck,
		mutation = mutation.id,
		size = size.id,
		p = p,
		event = eventInfo(ev),
		chance = p,
		tag = if c.roll and p > 0 then RollMath.tag(1 / p, c.roll.tags) else nil,
		pity = pity,
	}
end

-- D3: tells every player about a catch rarer than Roll.announceOneIn (the animal's 1 in N), `delay` seconds from now
-- (the catcher's own show first). Nothing below the threshold, and nothing in "ranked" mode.
function DenService.Announce(player: Player, roll: Roll, delay: number?)
	local c = config()
	if not rarestFirst() or not rareCatchPush or not (roll.chance > 0) or 1 / roll.chance < c.roll.announceOneIn then
		return
	end
	local animal = c.animals[roll.species]
	local payload = {
		name = player.DisplayName,
		userId = player.UserId,
		species = roll.species,
		speciesName = if animal then animal.name else roll.species,
		rarity = roll.rarity,
		mutation = roll.mutation,
		size = roll.size,
		oneIn = 1 / roll.chance,
		text = RollMath.oneIn(roll.chance),
		tag = roll.tag,
	}
	task.delay(math.max(delay or 0, 0), function()
		rareCatchPush:FireAll(payload)
	end)
end

-- What the odds panel shows for one snack: every playable layer's final
-- outcomes at the player's current luck. Same inputs as the roll.
function DenService.GetDisplayOdds(player: Player, snackId: string, previewName: string?): { [string]: any }?
	local c = config()
	local snack = c.snacks[snackId]
	if not snack or not PlayerData.Get(player) then
		return nil
	end
	local allowed = DenService.CanUseSnack(player, snackId)
	-- a paid boost's preview (the shop card's ODDS): its multiplier now, none for a restricted player
	local boostFn = previewName and boostPreviews[previewName]
	local boost = if boostFn and Policy.CanBuyPaidRandom(player) then boostFn(player) else 1
	local luck, paidLuck = luckFor(player, snackId, boost, boost > 1)
	local mutations, ev = mutationsNow()
	local baseLuck = EggHatch.GetEffectiveLuck(player) -- without the snack
	local snackLuck = snack.luck or 1
	local layers = {}
	local byRarest = rarestFirst()
	for index, layer in c.layers do
		if tables[layer.id] then
			local entry = entryLuck(layer)
			local finals = computeFinals(player, layer.id, snackId, entry * boost, nil, boost > 1)
			local rows = Odds.Shown(finals)
			for i, row in rows :: { any } do
				row.name = c.animals[row.id].name
				if byRarest then
					-- D3: the animal's base odds (x1 luck, before anything rarer is caught) and its chance for this player
					row.base = `1 in {RollMath.format((finals[i] :: any).oneIn)}`
					row.oneIn = RollMath.oneIn(finals[i].p)
				end
			end
			local info: { [string]: any } = { id = layer.id, name = layer.name, rows = rows }
			if byRarest then
				local levels = if c.levels then c.levels.count else 1
				info.entryLuck = entry -- the depth luck at the top of the biome (these rows), and at its bottom
				info.bottomLuck = entry * RollMath.depthLuck(c.roll.perLevel, levels, 1)
				info.pity = {
					id = rarestRow[layer.id].id,
					name = c.animals[rarestRow[layer.id].id].name,
					mult = pityMult(player, layer.id),
					progress = pityProgress(player, layer.id),
				}
				-- the biome picker: where a throw there lands for this player, at the roll's own luck
				local factor: number?, level: number? = nil, nil
				if landing then
					factor, level = landing(player, index)
				end
				if factor and level then
					local here, landLuck = computeFinals(player, layer.id, snackId, factor * boost, level == levels, boost > 1)
					info.landLuck = landLuck
					info.level = level
					info.rarestHere = rarestText(here, layer.id)
				end
			end
			table.insert(layers, info)
		end
	end
	return {
		snack = snackId,
		snackName = snack.name,
		paid = snack.paid == true,
		allowed = allowed,
		restrictedNote = if allowed then nil else "This snack is not available on your account. Digging without a snack still works.",
		luck = luck,
		baseLuck = baseLuck,
		snackLuck = snackLuck,
		capped = not byRarest and baseLuck * snackLuck > luck + 1e-9,
		maxLuck = c.maxLuck,
		-- D3: how the roll works (the panel's explanation), nil in "ranked" mode
		roll = if byRarest then { mode = c.roll.mode, perLevel = c.roll.perLevel, levels = if c.levels then c.levels.count else 1, pity = c.roll.pity } else nil,
		paidLuckActive = paidLuck,
		layers = layers,
		-- Every den also rolls these two tables; each sums to 100% on its own. While a sky event runs, the mutation table
		-- is that event's (its mutation boosted) until `event.endsAt`.
		mutations = Odds.Shown(traitFinals(mutations, luck)),
		event = eventInfo(ev),
		preview = if boost > 1 then previewName else nil, -- these odds include a boost not bought yet
		boost = boost,
		sizes = Odds.Shown(traitFinals(sizeTiers, luck)),
		disclaimer = Odds.Disclaimer,
	}
end

-- The shop's before/after line for the next shovel: the chance of the rarest
-- animal in the player's deepest open layer now and with the next shovel. The
-- client sends nothing; the server reads the tiers and applies the cap.
local function preview(player: Player): Net.Result
	local c = config()
	local profile = PlayerData.Get(player)
	if not profile then
		return Net.fail("NotReady")
	end
	local gear = profile.Data.Gear
	local snackId = if type(gear.Snack) == "string" and c.snacks[gear.Snack] and DenService.CanUseSnack(player, gear.Snack) then gear.Snack else NONE
	local layer = c.layers[math.min(DigMath.openLayer(profile.Data.Dig.Power, c.layers), deepest)]
	local rarest = rarestName(layer.id)
	local entry = if rarestFirst() then entryLuck(layer) else nil -- D3: at the top of the biome, like the odds panel
	local before, luckBefore = computeFinals(player, layer.id, snackId, entry)
	local now = rarestText(before, layer.id)
	local owned = gear.Shovel
	local tier = if type(owned) == "number" and owned == owned then math.clamp(math.floor(owned), 1, #c.shovels) else 1
	local nextShovel = GearMath.nextTier(c.shovels, tier)
	if not nextShovel then
		return Net.ok({ top = true, animal = rarest, layer = layer.name, now = now })
	end
	local step = nextShovel.luck / GearMath.shovelLuck(c.shovels, tier)
	local after, luckAfter = computeFinals(player, layer.id, snackId, step * (entry or 1))
	return Net.ok({
		top = false,
		animal = rarest,
		layer = layer.name,
		now = now,
		after = rarestText(after, layer.id),
		atCap = luckAfter <= luckBefore + 1e-9,
	})
end

-- DiveService registers where a throw lands (the biome picker's numbers in Den.GetOdds).
function DenService.SetLanding(fn: (Player, number) -> (number?, number?))
	landing = fn
end

-- A paid boost registers how much a purchase would add right now (1: nothing, e.g. one is already running).
function DenService.SetBoostPreview(name: string, fn: (Player) -> number)
	boostPreviews[name] = fn
end

-- Before and after a paid boost of `multiplier`: the luck and the rarest animal's chance in the player's deepest open
-- biome, at base depth, with the snack armed for the next throw. Same computeFinals as the roll. nil without a profile.
function DenService.PreviewBoost(player: Player, multiplier: number, paid: boolean): { [string]: any }?
	local c = config()
	local profile = PlayerData.Get(player)
	if not profile then
		return nil
	end
	if paid and not Policy.CanBuyPaidRandom(player) then
		multiplier = 1 -- a restricted player is never shown (or given) paid luck
	end
	local gear = profile.Data.Gear
	local armed = player:GetAttribute("SnackArmed") == true
	local snackId = if armed and type(gear.Snack) == "string" and c.snacks[gear.Snack] and DenService.CanUseSnack(player, gear.Snack) then gear.Snack else NONE
	local layer = c.layers[math.min(DigMath.openLayer(profile.Data.Dig.Power, c.layers), deepest)]
	local entry = if rarestFirst() then entryLuck(layer) else 1 -- D3: at the top of the biome, like the odds panel
	local before, luckNow = computeFinals(player, layer.id, snackId, entry)
	local after, luckWith = computeFinals(player, layer.id, snackId, multiplier * entry, nil, paid and multiplier > 1)
	return {
		animal = rarestName(layer.id),
		layer = layer.name,
		luckNow = luckNow / entry, -- the luck numbers stay the player's own (without the biome's depth luck)
		luckWith = luckWith / entry,
		cap = c.maxLuck,
		uncapped = rarestFirst(),
		now = rarestText(before, layer.id),
		after = rarestText(after, layer.id),
		atCap = luckWith <= luckNow + 1e-9,
	}
end

-- Before and after a snack (the Rainbow Cake's shop card): the luck and the rarest animal's chance in the player's
-- deepest open biome, at base depth, now (the snack armed for the next throw, or none) and with `snackId`. Same
-- computeFinals as the roll. A paid snack the account may not use shows no change.
function DenService.PreviewSnack(player: Player, snackId: string): { [string]: any }?
	local c = config()
	local profile = PlayerData.Get(player)
	if not profile or not c.snacks[snackId] then
		return nil
	end
	local gear = profile.Data.Gear
	local armed = player:GetAttribute("SnackArmed") == true
	local nowId = if armed and type(gear.Snack) == "string" and c.snacks[gear.Snack] and DenService.CanUseSnack(player, gear.Snack) then gear.Snack else NONE
	local withId = if DenService.CanUseSnack(player, snackId) then snackId else nowId
	local layer = c.layers[math.min(DigMath.openLayer(profile.Data.Dig.Power, c.layers), deepest)]
	local entry = if rarestFirst() then entryLuck(layer) else 1 -- D3: at the top of the biome, like the odds panel
	local before, luckNow = computeFinals(player, layer.id, nowId, entry)
	local after, luckWith = computeFinals(player, layer.id, withId, entry)
	return {
		snack = snackId,
		animal = rarestName(layer.id),
		layer = layer.name,
		luckNow = luckNow / entry,
		luckWith = luckWith / entry,
		now = rarestText(before, layer.id),
		after = rarestText(after, layer.id),
		allowed = withId == snackId,
	}
end

function DenService.Init(newConfig: Config)
	assert(cfg == nil, "DenService.Init called twice")
	DenTables.validateRule(newConfig.luck)
	tables = DenTables.build(newConfig.layers, newConfig.rarities, newConfig.rarityOrder, newConfig.animals)
	local withoutRarest = {}
	for _, layer in newConfig.layers do
		if layer.tiers and #layer.tiers > 1 then
			local copy = table.clone(layer)
			copy.tiers = table.clone(layer.tiers)
			table.remove(copy.tiers) -- tiers are listed in ascending rarity: the last is the rarest
			table.insert(withoutRarest, copy)
		end
	end
	heldTables = DenTables.build(withoutRarest, newConfig.rarities, newConfig.rarityOrder, newConfig.animals)
	assert(next(tables) ~= nil, "DenService: at least one layer needs tiers")
	mutationTiers = DenTables.traits("Mutations", newConfig.mutations)
	SkyEvents.validate(newConfig.sky, newConfig.skyEvents, newConfig.mutations)
	for _, ev in newConfig.skyEvents.events do
		eventTiers[ev.id] = DenTables.traits(`Mutations ({ev.name})`, SkyEvents.boosted(newConfig.mutations, ev.mutation, newConfig.skyEvents.boost))
	end
	sizeTiers = DenTables.traits("Sizes", newConfig.sizes)
	deepest = DigMath.deepestPlayable(newConfig.layers)
	for i, layer in newConfig.layers do
		layerIndex[layer.id] = i
	end
	if newConfig.roll then
		-- D3: the rarest-first tables, checked in both modes so the switch can never be flipped onto a bad table
		local R = newConfig.roll
		RollMath.validate(R, R.tables)
		for id in tables do
			local rows = R.tables[id]
			assert(rows, `DenService: biome {id} has no GameConfig.Roll table`)
			for _, row in rows do
				assert(newConfig.animals[row.id], `DenService: Roll table {id} names an unknown animal ({row.id})`)
			end
			local walk = RollMath.order(rows)
			assert(#walk >= 1, `DenService: Roll table {id} needs an animal besides its fallback`)
			rollRows[id] = rows
			rarestRow[id] = walk[1]
			local held = {}
			for _, row in rows do
				if row ~= walk[1] then
					table.insert(held, row)
				end
			end
			heldRows[id] = held
		end
	end
	-- The soft pity's count (D3). Registered in both modes so the switch needs no data change.
	PlayerData.RegisterSlice("Pity", function()
		return {}
	end)
	for id, snack in newConfig.snacks do
		local luck = snack.luck or 1
		assert(type(luck) == "number" and luck == luck and luck >= 1 and luck < math.huge, `DenService: snack {id} needs luck >= 1`)
	end
	cfg = newConfig
	rareCatchPush = Net.Push("Den.RareCatch")

	Net.Handle("Den.GetOdds", {
		rate = newConfig.rates.DenGetOdds,
		args = { T.key(newConfig.snacks), T.optional(T.oneOf({ "LuckyHour" })) },
		handler = function(player: Player, snackId: string, previewName: string?): Net.Result
			local odds = DenService.GetDisplayOdds(player, snackId, previewName)
			return if odds then Net.ok(odds) else Net.fail("NotReady")
		end,
	})
	Net.Handle("Den.Preview", {
		rate = newConfig.rates.DenPreview,
		args = {},
		handler = preview,
	})
	Net.Handle("Den.PreviewSnack", {
		rate = newConfig.rates.DenPreview,
		args = { T.key(newConfig.snacks) },
		handler = function(player: Player, snackId: string): Net.Result
			local data = DenService.PreviewSnack(player, snackId)
			return if data then Net.ok(data) else Net.fail("NotReady")
		end,
	})
end

return DenService
