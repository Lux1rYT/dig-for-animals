--!strict
-- Dig for Animals: server-only config
-- Install: ServerStorage/LihFolkSecrets (ModuleScript)
-- ServerStorage never replicates, so clients cannot read this.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameConfig = require(ReplicatedStorage:WaitForChild("Game"):WaitForChild("GameConfig")) :: any

local Secrets = {}

-- The launch codes (S5; Max 2026-12-10, "Yes, as proposed"). Read by Services/CodeService (the vendor Codes is not
-- used: its rewards cannot give Lucky Hour time or income). Codes are written normalised: A-Z and 0-9, 3-24 characters.
-- Times are unix seconds UTC. enabled = false hides a code completely (it reads as "not a code").
Secrets.Codes = {
	codes = {
		-- from the switch, no end date
		DIGIN = {
			enabled = true,
			text = "a free Lucky Hour and 5 Carrots",
			rewards = {
				{ kind = "luckyHour", seconds = GameConfig.LuckyHour.seconds },
				{ kind = "item", item = "Carrot", count = 5 },
			},
		},
		-- Dec 24 to Jan 7: from 2026-12-24 00:00 UTC to the end of 2027-01-07 UTC
		MERRYDIG = {
			enabled = true,
			startsAt = 1798070400,
			expiresAt = 1799366400,
			text = "a free Rainbow Cake and 3 Berries",
			rewards = {
				{ kind = "item", item = GameConfig.RainbowCake.freeId, count = 1 }, -- the earned kind
				{ kind = "item", item = "Berries", count = 3 },
			},
		},
		-- held: Max switches it on when the game reaches 1,000 likes
		["1KLIKES"] = {
			enabled = false,
			text = "30 minutes of your coins",
			rewards = { { kind = "income", hours = 0.5 } },
		},
	},
	maxMisses = 5,
	missWindowSeconds = 120,
	lockoutSeconds = 300,
	packs = GameConfig.CoinPacks,
	ceiling = GameConfig.Limits.currencyCeiling,
}

return Secrets
