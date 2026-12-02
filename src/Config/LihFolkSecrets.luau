--!strict
-- Dig for Animals: server-only config
-- Install: ServerStorage/LihFolkSecrets (ModuleScript)
-- ServerStorage never replicates, so clients cannot read this.

local Secrets = {}

Secrets.Codes = {
	codes = {}, -- Phase 5
	maxMisses = 5,
	missWindowSeconds = 120,
}

return Secrets
