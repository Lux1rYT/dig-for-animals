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
-- Remotes: Den.GetOdds(snackId, preview?), Den.Preview(), Den.PreviewSnack(snackId)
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
	levels: any?, -- GameConfig.Levels (holdRarestToLastLevel)
	sky: any, -- GameConfig.Sky (D2)
	skyEvents: any, -- GameConfig.SkyEvents (D2)
	shovels: { any }, -- GameConfig.Shovels (for the preview's next tier)
	rates: any, -- GameConfig.Guards.rates
}

-- event: the sky event the mutation was rolled under (nil: none running)
export type Roll = { species: string, rarity: string, paid: boolean, mutation: string, size: string, p: number, event: { [string]: any }? }

local DenService = {}

local cfg: Config? = nil
local tables: DenTables.Tables = {}
local heldTables: DenTables.Tables = {} -- each biome without its rarest tier (Levels.holdRarestToLastLevel)
local mutationTiers: { Odds.Tier } = {}
local eventTiers: { [string]: { Odds.Tier } } = {} -- the mutation table while each sky event runs (D2)
local boostPreviews: { [string]: (Player) -> number } = {} -- name -> the multiplier a purchase would add now
local sizeTiers: { Odds.Tier } = {}
local deepest = 1
local rng = Random.new()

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

-- The single source of truth for (player, layer, snack).
local function computeFinals(player: Player, layerId: string, snackId: string, extra: number?, lastLevel: boolean?, extraPaid: boolean?): ({ Odds.Final }, number, boolean)
	local luck, paidLuck = luckFor(player, snackId, extra, extraPaid)
	local c = config()
	-- off by default: the same animals on every level
	local held = c.levels and c.levels.holdRarestToLastLevel == true and lastLevel == false and heldTables[layerId]
	return DenTables.finals(if held then held else tables[layerId], luck, c.luck), luck, paidLuck
end

-- Mutation and size are two more rolls with their own tables, shaped by the
-- same rule at the den's luck. Nothing moves while every row has lucky = false.
local function traitFinals(tiers: { Odds.Tier }, luck: number): { Odds.Final }
	return DenTables.finals(tiers, luck, config().luck)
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
	local finals, luck, paidLuck = computeFinals(player, layerId, snackId, biomeLuck, lastLevel)
	local pick = Odds.Pick(finals, rng)
	local mutations, ev = mutationsNow()
	return {
		species = pick.id,
		rarity = pick.tier,
		paid = config().snacks[snackId].paid == true or paidLuck,
		mutation = Odds.Pick(traitFinals(mutations, luck), rng).id,
		size = Odds.Pick(traitFinals(sizeTiers, luck), rng).id,
		p = pick.p,
		event = eventInfo(ev),
	}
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
	for _, layer in c.layers do
		if tables[layer.id] then
			local finals = computeFinals(player, layer.id, snackId, layer.luck * boost, nil, boost > 1)
			local rows = Odds.Shown(finals)
			for _, row in rows :: { any } do
				row.name = c.animals[row.id].name
			end
			table.insert(layers, { id = layer.id, name = layer.name, rows = rows })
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
		capped = baseLuck * snackLuck > luck + 1e-9,
		maxLuck = c.maxLuck,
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
	local tiers = tables[layer.id]
	local rarest = c.animals[tiers[#tiers].items[1].id].name
	local before, luckBefore = computeFinals(player, layer.id, snackId)
	local now = Odds.OneIn(Odds.ChanceAtOrAbove(before, #tiers))
	local owned = gear.Shovel
	local tier = if type(owned) == "number" and owned == owned then math.clamp(math.floor(owned), 1, #c.shovels) else 1
	local nextShovel = GearMath.nextTier(c.shovels, tier)
	if not nextShovel then
		return Net.ok({ top = true, animal = rarest, layer = layer.name, now = now })
	end
	local step = nextShovel.luck / GearMath.shovelLuck(c.shovels, tier)
	local after, luckAfter = computeFinals(player, layer.id, snackId, step)
	return Net.ok({
		top = false,
		animal = rarest,
		layer = layer.name,
		now = now,
		after = Odds.OneIn(Odds.ChanceAtOrAbove(after, #tiers)),
		atCap = luckAfter <= luckBefore + 1e-9,
	})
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
	local tiers = tables[layer.id]
	local before, luckNow = computeFinals(player, layer.id, snackId)
	local after, luckWith = computeFinals(player, layer.id, snackId, multiplier, nil, paid and multiplier > 1)
	return {
		animal = c.animals[tiers[#tiers].items[1].id].name,
		layer = layer.name,
		luckNow = luckNow,
		luckWith = luckWith,
		cap = c.maxLuck,
		now = Odds.OneIn(Odds.ChanceAtOrAbove(before, #tiers)),
		after = Odds.OneIn(Odds.ChanceAtOrAbove(after, #tiers)),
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
	local tiers = tables[layer.id]
	local before, luckNow = computeFinals(player, layer.id, nowId)
	local after, luckWith = computeFinals(player, layer.id, withId)
	return {
		snack = snackId,
		animal = c.animals[tiers[#tiers].items[1].id].name,
		layer = layer.name,
		luckNow = luckNow,
		luckWith = luckWith,
		now = Odds.OneIn(Odds.ChanceAtOrAbove(before, #tiers)),
		after = Odds.OneIn(Odds.ChanceAtOrAbove(after, #tiers)),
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
	for id, snack in newConfig.snacks do
		local luck = snack.luck or 1
		assert(type(luck) == "number" and luck == luck and luck >= 1 and luck < math.huge, `DenService: snack {id} needs luck >= 1`)
	end
	cfg = newConfig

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
