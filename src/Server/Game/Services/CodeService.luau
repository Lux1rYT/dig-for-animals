--!strict
-- Dig for Animals: CodeService (server)
-- Install: ServerScriptService/Game/Services/CodeService (ModuleScript)
--
-- The launch codes (S5, 2026-12-12; Max 2026-12-10, "Yes, as proposed"): DIGIN from the switch, MERRYDIG Dec 24 to
-- Jan 7, 1KLIKES held until Max switches it on. The list lives in ServerStorage/LihFolkSecrets (Secrets.Codes), never
-- in GameConfig: clients can read ReplicatedStorage, and an upcoming or held code must not leak.
-- Rewards are free, so every account may redeem (no paid-random gate). Kinds (Secrets.Codes.codes[CODE].rewards):
--   { kind = "luckyHour", seconds = n }      free Lucky Hour time (LuckyHourService.GrantFree)
--   { kind = "item", item = id, count = n }  snacks or the earned Rainbow Cake (Inventory; refused whole if it won't fit)
--   { kind = "income", hours = h }           h hours of the player's own coins per second, with the coin packs' floor and
--                                            the coin ceiling; priced like the packs (without the x2 Coins pass)
-- Rules: the vendor Codes' normalise/check (trimmed, case-insensitive, A-Z 0-9, 3-24; an upcoming code reads as "not a
-- code"); one use per account, kept in the save (slice "Codes", the vendor's shape) and marked in the same synchronous
-- block as the grant; a tight rate limit plus a lockout after repeated misses (by UserId, so rejoining does not reset it).
-- Remote: Codes.Redeem(text) -> ok { code, reward } | fail Locked/NotFound/Expired/AlreadyRedeemed/NotReady/BagFull.
-- The player's used codes: attribute CodesUsed ("DIGIN,MERRYDIG"), for the CODES tab's YOUR CODES chips.
-- Status: run in Studio 2026-12-12: " digin " gave 15 min of free Lucky Hour and 5 Carrots and set CodesUsed; again ->
-- AlreadyRedeemed; MERRYDIG (before Dec 24) and 1KLIKES (held) -> NotFound; the rate limit refused the 4th quick try.
-- Launch review 2026-12-12 (secure remotes): item rewards are checked together (CanAddMany); unknown items refused at
-- Init; DIGIN run again in Studio after the change.
-- Not run: the lockout, MERRYDIG's window live, a full snack bag, a save and rejoin (staging).

local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Lib = ServerScriptService:WaitForChild("LihFolk") :: any
local Net = require(ReplicatedStorage:WaitForChild("LihFolk"):WaitForChild("Net"))
local PlayerData = require(Lib.PlayerData)
local Inventory = require(Lib.Inventory)
local Currency = require(Lib.Currency)
local VendorCodes = require(Lib.Codes) -- only its pure normalise/check; its Init is never called
local PaidMath = require(ReplicatedStorage:WaitForChild("Game"):WaitForChild("Pure"):WaitForChild("PaidMath"))
local LuckyHourService = require(script.Parent.LuckyHourService)
local BurrowService = require(script.Parent.BurrowService)

local T = Net.T
local COINS = "Coins"

export type Reward = { kind: string, seconds: number?, item: string?, count: number?, hours: number? }
export type CodeDef = {
	enabled: boolean,
	rewards: { Reward },
	text: string, -- what the player is told they got ("a free Lucky Boost and 5 Carrots")
	startsAt: number?, -- unix seconds (UTC)
	expiresAt: number?, -- unix seconds (UTC)
}
export type Config = {
	codes: { [string]: CodeDef },
	maxMisses: number,
	missWindowSeconds: number,
	lockoutSeconds: number,
	packs: { floorPerSecond: number }, -- GameConfig.CoinPacks (the income reward's floor)
	ceiling: number, -- GameConfig.Limits.currencyCeiling
}

local CodeService = {}

local cfg: Config? = nil
local misses: { [number]: { count: number, windowStart: number, lockedUntil: number } } = {}

local function config(): Config
	return assert(cfg, "CodeService: Init first")
end

-- Pure: the code's definition as the vendor's check wants it (a disabled code does not exist).
function CodeService.live(def: CodeDef?): any
	if not def or not def.enabled then
		return nil
	end
	return def
end

local function publish(player: Player, redeemed: { [string]: number })
	local list = {}
	for code in redeemed do
		table.insert(list, code)
	end
	table.sort(list)
	player:SetAttribute("CodesUsed", table.concat(list, ","))
end

local function isLocked(userId: number, now: number): boolean
	local entry = misses[userId]
	return entry ~= nil and entry.lockedUntil > now
end

local function recordMiss(userId: number, now: number)
	local c = config()
	local entry = misses[userId]
	if not entry or now - entry.windowStart > c.missWindowSeconds then
		entry = { count = 0, windowStart = now, lockedUntil = 0 }
		misses[userId] = entry
	end
	entry.count += 1
	if entry.count >= c.maxMisses then
		entry.lockedUntil = now + c.lockoutSeconds
		entry.count = 0
		entry.windowStart = now
	end
end

-- The coins an income reward pays this player now (the packs' formula: rebirth multiplier, no x2 Coins pass).
local function incomeAmount(player: Player, hours: number): number
	local c = config()
	local perSecond = BurrowService.IncomeRate(player) * Currency.GetMultiplier(player, COINS)
	return PaidMath.packAmount(perSecond, hours, c.packs, c.ceiling)
end

local function redeem(player: Player, raw: string): Net.Result
	local now = os.time()
	if isLocked(player.UserId, now) then
		return Net.fail("Locked")
	end
	local code = VendorCodes.normalise(raw)
	if not code then
		recordMiss(player.UserId, now)
		return Net.fail("NotFound")
	end
	local profile = PlayerData.Get(player)
	if not profile then
		return Net.fail("NotReady")
	end
	local redeemed: { [string]: number } = profile.Data.Codes.Redeemed
	local def = CodeService.live(config().codes[code])
	local problem = VendorCodes.check(def, redeemed[code], now)
	if problem then
		if problem == "NotFound" then
			recordMiss(player.UserId, now)
		end
		return Net.fail(problem)
	end
	local codeDef = def :: CodeDef
	-- Everything must fit before anything is given: all item rewards checked together (launch review 2026-12-12: one
	-- check per reward let two rewards of the same item, or two new unique items, pass while their sum did not fit).
	local adds: { [string]: number } = {}
	for _, reward in codeDef.rewards do
		if reward.kind == "item" then
			local item = reward.item :: string
			adds[item] = (adds[item] or 0) + (reward.count :: number)
		end
	end
	if next(adds) ~= nil and not Inventory.CanAddMany(player, adds) then
		return Net.fail("BagFull")
	end
	-- Mark and grant together, no yield in between.
	redeemed[code] = now
	for _, reward in codeDef.rewards do
		if reward.kind == "luckyHour" then
			LuckyHourService.GrantFree(player, reward.seconds :: number)
		elseif reward.kind == "item" then
			local added, why = Inventory.Add(player, reward.item :: string, reward.count :: number)
			if not added then
				-- cannot happen after CanAddMany (no yield in between); kept loud so a config slip shows in the log
				warn(`[Codes] {code}: {reward.item} x{reward.count} not added ({why})`)
			end
		elseif reward.kind == "income" then
			Currency.Add(player, COINS, incomeAmount(player, reward.hours :: number), `code:{code}`)
		end
	end
	PlayerData.MarkDirty(profile)
	misses[player.UserId] = nil
	publish(player, redeemed)
	return Net.ok({ code = code, reward = codeDef.text })
end

function CodeService.Init(newConfig: Config)
	for key, def in newConfig.codes do
		assert(VendorCodes.normalise(key) == key, `CodeService: '{key}' must be written normalised (A-Z, 0-9, 3-24 chars)`)
		assert(type(def.enabled) == "boolean" and type(def.text) == "string" and #def.rewards > 0, `CodeService {key}: enabled, text, rewards`)
		if def.startsAt and def.expiresAt then
			assert(def.startsAt < def.expiresAt, `CodeService {key}: starts after it expires`)
		end
		for _, r in def.rewards do
			if r.kind == "luckyHour" then
				assert(type(r.seconds) == "number" and r.seconds > 0, `CodeService {key}: luckyHour seconds`)
			elseif r.kind == "item" then
				assert(type(r.item) == "string" and type(r.count) == "number" and r.count >= 1 and r.count % 1 == 0, `CodeService {key}: item, count`)
				assert(Inventory.Exists(r.item), `CodeService {key}: unknown item {r.item}`) -- else it reads as BagFull forever
			elseif r.kind == "income" then
				assert(type(r.hours) == "number" and r.hours > 0, `CodeService {key}: income hours`)
			else
				error(`CodeService {key}: unknown reward kind {r.kind}`)
			end
		end
	end
	assert(newConfig.maxMisses >= 1 and newConfig.missWindowSeconds > 0 and newConfig.lockoutSeconds > 0, "CodeService: lockout numbers")
	cfg = newConfig

	PlayerData.RegisterSlice("Codes", function()
		return { Redeemed = {} }
	end)
	PlayerData.Loaded:Connect(function(player: Player, profile: any)
		publish(player, profile.Data.Codes.Redeemed)
	end)
	Net.Handle("Codes.Redeem", {
		rate = { burst = 3, perSecond = 0.1 }, -- a few tries a minute
		args = { T.string(64) },
		handler = redeem,
	})
	task.spawn(function()
		while true do
			task.wait(60)
			local now = os.time()
			for userId, entry in misses do
				if entry.lockedUntil <= now and now - entry.windowStart > newConfig.missWindowSeconds then
					misses[userId] = nil
				end
			end
		end
	end)
end

return CodeService
