--!strict
-- Dig for Animals: TrainingService
-- Install: ServerScriptService/Game/Services/TrainingService (ModuleScript)
--
-- The training ladder (round 24; Max approved proposal R24 on 2026-12-05, "Yes, your picks": the ladder stops at x16
-- and is kept through a rebirth). Dig Power per smash is the boulder's number x the owned step (x2, x4, x8, x16).
--   * Each step is its own Developer Product (GameConfig.Training.productKeys), prompted only through the LihFolk path
--     (Shop.PromptProduct) and granted only by the one ProcessReceipt (Receipts), the PurchaseId saved in the same write.
--   * Bought in order. The order is checked at the PROMPT (Receipts.SetPromptCheck, which Shop.PromptProduct runs):
--     only the next step can be prompted. A receipt is never refused: paying for step k sets the owned step to at
--     least k (PaidMath.afterReceipt), so money is never taken for nothing.
--   * A fixed multiplier, not a random item: no odds, no PolicyService gate.
--   * The owned step lives in its own profile slice ("Training" = { Owned }), which a rebirth does not touch.
--   * GameConfig.Training.enabled = false stops the prompts; an owned step still counts and a late receipt still lands.
-- No remote of its own: the client sends Shop.PromptProduct(<the step's product key>) and the check runs there.
-- Attribute: TrainingMultiplier (1 = none bought)
-- Status: run in Studio 2026-12-05 through DevTools (Prompt, Product): only the next step passes the prompt check
-- (OutOfOrder, AlreadyOwned), a grant out of order still lands, a late one never lowers the step, and the step is kept
-- through a rebirth. Not run: a real purchase (no product exists yet), and a real smash with the multiplier (the new
-- world has no boulder site until S2; the multiplier reaches SmashMath.gain through Main's SetGainMultiplier).

local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameShared = ReplicatedStorage:WaitForChild("Game")
local Lib = ServerScriptService:WaitForChild("LihFolk") :: any

local PaidMath = require(GameShared:WaitForChild("Pure"):WaitForChild("PaidMath"))
local PlayerData = require(Lib.PlayerData)
local Receipts = require(Lib.Receipts)

export type Config = { training: any }

local TrainingService = {}

local cfg: Config? = nil

local function config(): Config
	assert(cfg, "TrainingService.Init has not run")
	return cfg :: Config
end

-- The owned step of a profile, repaired in place (an old save, an edited value).
local function ownedOf(profile: any): number
	local s = profile.Data.Training
	if type(s) ~= "table" then
		s = { Owned = 1 }
		profile.Data.Training = s
	end
	local owned = PaidMath.owned(config().training.steps, s.Owned)
	s.Owned = owned
	return owned
end

-- Dig Power per smash is multiplied by this (SmashService's gain multiplier, wired in Main). 1 until the profile loads.
function TrainingService.Multiplier(player: Player): number
	if not cfg then
		return 1
	end
	local profile = PlayerData.Get(player)
	return if profile then ownedOf(profile) else 1
end

-- The Receipts grant of one step (and DevTools' test grant). Synchronous, never refuses.
function TrainingService.Grant(player: Player, profile: any, multiplier: number): boolean
	local steps = config().training.steps
	profile.Data.Training.Owned = PaidMath.afterReceipt(steps, ownedOf(profile), multiplier)
	player:SetAttribute("TrainingMultiplier", profile.Data.Training.Owned)
	return true
end

function TrainingService.Init(newConfig: Config)
	assert(cfg == nil, "TrainingService.Init called twice")
	local T = newConfig.training
	cfg = newConfig

	PlayerData.RegisterSlice("Training", function()
		return { Owned = 1 }
	end)

	for i, key in T.productKeys do
		local step = T.steps[i]
		assert(Receipts.GetProduct(key), `TrainingService: Receipts has no product {key}`)
		Receipts.SetCustomGrant(key, function(player: Player, profile: any, _receipt: any): boolean
			return TrainingService.Grant(player, profile, step)
		end)
		-- Prompt time: only the next step, so nobody pays for a step they own or skips one.
		Receipts.SetPromptCheck(key, function(player: Player): (boolean, string?)
			local profile = PlayerData.Get(player)
			if not profile then
				return false, "NotReady"
			end
			if T.enabled ~= true then
				return false, "Unavailable"
			end
			local owned = ownedOf(profile)
			if owned >= step then
				return false, "AlreadyOwned"
			end
			if not PaidMath.canBuy(T.steps, owned, step) then
				return false, "OutOfOrder"
			end
			return true, nil
		end)
	end

	PlayerData.Loaded:Connect(function(player: Player, profile: any)
		player:SetAttribute("TrainingMultiplier", ownedOf(profile))
	end)
end

return TrainingService
