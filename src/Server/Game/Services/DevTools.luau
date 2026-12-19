--!strict
-- Dig for Animals: DevTools (Studio only)
-- Install: ServerScriptService/Game/Services/DevTools (ModuleScript)
--
-- Test hooks for play-testing Phase 2 without hours of grinding. Main calls
-- Init only when RunService:IsStudio(); Init refuses to run anywhere else, so
-- nothing here exists in a live server. Used through a BindableFunction that
-- only server code (the Studio command bar or MCP) can reach:
--   game.ServerStorage.DevTools:Invoke("Coins", userId, 1e6)
--   actions: Coins (set), Power (set), Gear (kind = Shovel | Lantern | Cage | Boulder, tier), Rooms (set),
--            Rebirths (set), AwayFor (seconds; then pays offline earnings),
--            Animals (list of { species, mutation?, size? } banked into the burrow, for art checks),
--            Earn (adds coins through Currency.Add, so they count as earned: the coins leaderboard),
--            Seen (forgets the biomes this profile has seen revealed, so a reveal can be played again; S1),
--            Dives (sets the dive count, so a test profile skips the first-dive rule; S1),
--            Guide (forgets the first-minute guide's saved steps; with Dives 0 the guide's first steps show again; the
--            guide slice of S3, 2026-12-12),
--            Pass (a = "DoubleCoins" | "FastDig" | "Vip", b = true | false: acts as if the player owned that game pass, for
--            this server only; the passes have no ids in Studio; S5, 2026-12-12),
--            FloorLook (a = "V0" | "V1" | "V2" | "V3" | "V4": every client rebuilds its own dig floor in that look; the floor
--            looks test for Max, GameConfig.FloorLooks; it needs no player),
--            GroundFill (a = true | false: the ground out to the walls round every client's floor, and the cap under
--            the world; GameConfig.GroundFill; it needs no player),
--            DropEnding (a = "A" | "B" | "off": the shovel drop block-out's ending for every dive started from now on,
--            GameConfig.Drop; it needs no player),
--            Play (returns the active-time slice { ActiveSeconds, Day, DaySeconds }; changes nothing),
--            Fill (D1: Bunnies into every free plot spot and backpack place, so the next DIG is refused "BackpackFull"
--            and SELL WEAKEST can be tried at once),
--            Snacks (D1: a = snack id, b = how many: added to the player's stack, for the chip at the bar),
--            SkyOffset (D2: a = seconds added to the sky's clock for every server and client in this Studio test; nil
--            clears it), SkyEvent (D2: a = an event id from GameConfig.SkyEvents: jumps the clock to 2 s after its next
--            start), SkyPhase (D2: a = "Dawn" | "Day" | "Dusk" | "Night": jumps to 2 s after that phase's next start).
--            These three need no player.
--            Pity (D3: a = a biome id, b = the expected catches of its rarest animal missed; 2 starts the soft pity),
--            AnnounceAt (D3: a = the animal's 1 in N from which a catch is told to every player, this test only),
--            Prompt (round 24: a = a product key from LihFolkConfig.Receipts.products: answers what Shop.PromptProduct
--            would, short of Roblox's prompt: "Restricted", the product's own prompt check's code, or "ok"; a product
--            with id 0 is checked all the same, so the order rule and the quotes can be tried before Max creates it),
--            Product (round 24: a = a product key: grants it through the same function the receipt handler calls, with
--            no PurchaseId: the training step, the coin pack (returns the coins added) or the item reward),
--            LuckyHour (a = "paid" | "free", b = seconds, default one purchase: adds that time through the same grant the
--            Receipts handler calls for "paid"; for testing in Studio, where no Developer Product can be bought)
-- D1 (2026-12-02): Gear takes Backpack and Habitat too; Animals fits the plot's spots and the backpack.
-- Power and Gear check their input (Dig Power opens layers, a bad gear tier
-- would break the loadout) and republish what depends on them.
-- Status: run in Studio (Phase 2; Animals added in Phase 3; Gear with valid Lantern tiers 2026-11-26); the bad-input refusals reviewed, not run.
-- Animals trimmed to the burrow's free places (2026-11-26): reviewed, not run.
-- Earn and Play (2026-12-02, for the leaderboards): run in Studio.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Lib = ServerScriptService:WaitForChild("LihFolk") :: any
local PlayerData = require(Lib.PlayerData)
local Currency = require(Lib.Currency)
local Inventory = require(Lib.Inventory)
local Receipts = require(Lib.Receipts)
local Rewards = require(Lib.Rewards)
local Policy = require(Lib.Policy)
local Workspace = game:GetService("Workspace")
local SkyClock = require(ReplicatedStorage:WaitForChild("Game"):WaitForChild("Pure"):WaitForChild("SkyClock"))
local SkyEvents = require(ReplicatedStorage:WaitForChild("Game"):WaitForChild("Pure"):WaitForChild("SkyEvents"))
local Sky = require(ReplicatedStorage:WaitForChild("Game"):WaitForChild("Sky"))
local GameConfig = require(ReplicatedStorage:WaitForChild("Game"):WaitForChild("GameConfig")) :: any

local DevTools = {}
local announceDefault: number? = nil -- GameConfig.Roll.announceOneIn before AnnounceAt changed it

local GEAR_LADDERS = { Shovel = GameConfig.Shovels, Lantern = GameConfig.Lanterns, Cage = GameConfig.Cages, Boulder = GameConfig.Smash.boulders, Backpack = GameConfig.Backpacks, Habitat = GameConfig.Habitats }

-- Free places for animals: the plot's spots and the backpack's (D1).
local function freePlaces(data: any): number
	local owned = 0
	for _, unique in data.Inventory.Uniques do
		if GameConfig.Animals[unique.Item] then
			owned += 1
		end
	end
	local tier = math.clamp(tonumber(data.Gear.Backpack) or 1, 1, #GameConfig.Backpacks)
	return math.max(0, data.Burrow.Rooms * GameConfig.Burrow.animalsPerRoom + GameConfig.Backpacks[tier].size - owned)
end

function DevTools.Init(hooks: { passSet: (Player, string, boolean) -> boolean, guideReset: (Player) -> boolean, payOffline: (Player) -> number, deposit: (Player, { any }) -> number, refreshPower: (Player) -> (), refreshBurrow: (Player) -> (), luckyPaid: (Player, any, number) -> (), luckyFree: (Player, number) -> (), training: (Player, any, number) -> boolean, coinPack: (Player, any, string) -> (boolean, number) })
	assert(RunService:IsStudio(), "DevTools must never run outside Studio")
	local fn = Instance.new("BindableFunction")
	fn.Name = "DevTools"
	fn.OnInvoke = function(action: string, userId: number?, a: any, b: any): any
		if action == "FloorLook" then
			if type(a) ~= "string" or not table.find({ "V0", "V1", "V2", "V3", "V4" }, a) then
				return "bad look (V0, V1, V2, V3 or V4)"
			end
			ReplicatedStorage:SetAttribute("FloorLook", a)
			return "ok"
		end
		if action == "GroundFill" then
			if type(a) ~= "boolean" then
				return "pass true or false"
			end
			ReplicatedStorage:SetAttribute("GroundFill", a)
			return "ok"
		end
		if action == "SkyOffset" or action == "SkyEvent" or action == "SkyPhase" then
			-- this server's own event schedule (2026-12-19, option B: its phase and seed), as the roll and the HUD use
			local S, E = GameConfig.Sky, Sky.events()
			local real = Workspace:GetServerTimeNow()
			local current = ReplicatedStorage:GetAttribute("SkyOffset")
			local now = real + (if type(current) == "number" then current else 0)
			local target: number? = nil
			if action == "SkyOffset" then
				if a ~= nil and (type(a) ~= "number" or a ~= a) then
					return "pass seconds, or nothing to clear"
				end
				ReplicatedStorage:SetAttribute("SkyOffset", a)
				return "ok"
			elseif action == "SkyEvent" then
				target = SkyEvents.find(S, E, now, a, 400)
				if not target then
					return "no such event in the next 400 days (an id from GameConfig.SkyEvents)"
				end
			else
				local m = SkyClock.at(S, now)
				local from = 0
				for _, p in S.phases do
					if p.id == a then
						target = m.dayStart + from
						if target <= now then
							target += SkyClock.length(S)
						end
					end
					from += p.seconds
				end
				if not target then
					return "bad phase (Dawn, Day, Dusk or Night)"
				end
			end
			ReplicatedStorage:SetAttribute("SkyOffset", (target :: number) + 2 - real)
			return "ok"
		end
		if action == "DropEnding" then
			if a ~= "A" and a ~= "B" and a ~= "off" then
				return "bad ending (A, B or off)"
			end
			ReplicatedStorage:SetAttribute("DropEnding", a)
			return "ok"
		end
		local player = if userId then Players:GetPlayerByUserId(userId) else Players:GetPlayers()[1]
		local profile = player and PlayerData.Get(player)
		if not player or not profile then
			return "no loaded player"
		end
		local data = profile.Data
		if action == "Coins" then
			Currency.Set(player, "Coins", a, "devtools")
		elseif action == "Earn" then
			if not Currency.Add(player, "Coins", a, "devtools") then
				return "bad amount"
			end
		elseif action == "Play" then
			return table.clone(data.Play or {})
		elseif action == "Seen" then
			data.Dig.Seen = {}
			player:SetAttribute("SeenBiomes", "")
		elseif action == "Dives" then
			if type(a) ~= "number" or a < 0 or a ~= math.floor(a) then
				return "bad count"
			end
			data.Dig.Dives = a
			player:SetAttribute("Dives", a)
		elseif action == "Guide" then
			if not hooks.guideReset(player) then
				return "no loaded player"
			end
		elseif action == "Pass" then
			if not hooks.passSet(player, a, b == true) then
				return "bad pass"
			end
		elseif action == "Power" then
			if type(a) ~= "number" or a ~= a or a < 0 then
				return "bad power"
			end
			data.Dig.Power = math.min(a, GameConfig.Dig.maxPower)
			hooks.refreshPower(player) -- DigPower, OpenLayer and the boulder
		elseif action == "Gear" then
			local ladder = GEAR_LADDERS[a]
			if not ladder or type(b) ~= "number" or b ~= math.floor(b) or b < 1 or b > #ladder then
				return "bad gear"
			end
			data.Gear[a] = b
			player:SetAttribute(`{a}Tier`, b)
			if a == "Backpack" or a == "Habitat" then
				hooks.refreshBurrow(player)
			end
		elseif action == "Rooms" then
			data.Burrow.Rooms = a
		elseif action == "Rebirths" then
			data.Rebirth.Count = a
		elseif action == "AwayFor" then
			data.Burrow.LastSeen = os.time() - a
			return hooks.payOffline(player)
		elseif action == "Animals" then
			if type(a) ~= "table" then
				return "bad list"
			end
			-- Only what fits. Animals past capacity would be held with no panel to choose from (only the end of a
			-- dive offers them), and since 2026-11-26 a held animal refuses every dive until it times out.
			local free = freePlaces(data)
			local fits = {}
			for _, row in a do
				if #fits >= free then
					break
				end
				if type(row) == "table" and GameConfig.Animals[row[1]] then
					table.insert(fits, row)
				end
			end
			return hooks.deposit(player, fits)
		elseif action == "Fill" then
			local list = {}
			for _ = 1, freePlaces(data) do
				table.insert(list, { "Bunny" })
			end
			return hooks.deposit(player, list)
		elseif action == "LuckyHour" then
			if not GameConfig.LuckyHour.enabled then
				return "Lucky Boost is off (GameConfig.LuckyHour.enabled)"
			end
			if a ~= "paid" and a ~= "free" then
				return "pass \"paid\" or \"free\""
			end
			local seconds = if type(b) == "number" and b > 0 then b else GameConfig.LuckyHour.seconds
			if a == "paid" then
				hooks.luckyPaid(player, profile, seconds)
			else
				hooks.luckyFree(player, seconds)
			end
		elseif action == "Prompt" then
			local def = type(a) == "string" and Receipts.GetProduct(a)
			if not def then
				return "no such product key"
			end
			if def.paidRandom and not Policy.CanBuyPaidRandom(player) then
				return "Restricted"
			end
			local check = Receipts.GetPromptCheck(a)
			if check then
				local ok, code = check(player)
				if not ok then
					return code or "Unavailable"
				end
			end
			return if def.id > 0 then "ok" else "ok (id 0: no real prompt yet)"
		elseif action == "Product" then
			local def = type(a) == "string" and Receipts.GetProduct(a)
			if not def then
				return "no such product key"
			end
			local step = table.find(GameConfig.Training.productKeys, a)
			if step then
				hooks.training(player, profile, GameConfig.Training.steps[step])
			elseif def.reward then
				Rewards.Grant(player, def.reward, `product:{a}`, true, true) -- as Receipts grants a paid item
			else
				for _, pack in GameConfig.CoinPacks.packs do
					if pack.id == a then
						local _, added = hooks.coinPack(player, profile, a)
						PlayerData.MarkDirty(profile)
						return added
					end
				end
				return "use the LuckyHour action for that one"
			end
		elseif action == "Pity" then
			-- D3: a = a biome id ("B01"), b = the expected catches of its rarest animal missed (2 starts the soft pity)
			if type(a) ~= "string" or not GameConfig.Roll.tables[a] or type(b) ~= "number" or b < 0 then
				return "pass a biome id and a count (0 clears it)"
			end
			data.Pity = if type(data.Pity) == "table" then data.Pity else {}
			data.Pity[a] = if b > 0 then b else nil
		elseif action == "AnnounceAt" then
			-- D3: a = the animal's 1 in N from which a catch is told to every player, for this Studio test only
			-- (GameConfig.Roll.announceOneIn; nil puts the config's own back)
			announceDefault = announceDefault or GameConfig.Roll.announceOneIn
			GameConfig.Roll.announceOneIn = if type(a) == "number" and a >= 1 then a else announceDefault
		elseif action == "Snacks" then
			local def = GameConfig.Snacks[a]
			if not def or a == "None" or type(b) ~= "number" or b < 1 or b ~= math.floor(b) then
				return "bad snack (an id from GameConfig.Snacks and a whole count)"
			end
			if not Inventory.Add(player, a, b) then
				return "could not add"
			end
		else
			return "unknown action"
		end
		PlayerData.MarkDirty(profile)
		return "ok"
	end
	fn.Parent = ServerStorage
end

return DevTools
