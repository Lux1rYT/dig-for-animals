--!strict
-- Dig for Animals: HubController (client)
-- Install: StarterPlayerScripts/Client/Controllers/HubController (ModuleScript)
--
-- The hub's stations carry ProximityPrompts with an "Opens" attribute. Triggering one opens that panel on this client
-- only; nothing is sent to the server (the panels' own buttons do that).
-- S1 of the game scripting plan (2026-12-02): the old greybox stations (WorldDress) and the viewing deck's camera are
-- gone with the old map. S2 puts the prompts on the world's station pads (StationPrompt) and S3 opens the approved
-- GUI's panels from them.
-- Status: the prompt handling ran in Studio (Phase 3); the S1 cut: reviewed, not run.

local ProximityPromptService = game:GetService("ProximityPromptService")

local ShopController = require(script.Parent.ShopController)
local RebirthController = require(script.Parent.RebirthController)

local HubController = {}

function HubController.Start()
	ProximityPromptService.PromptTriggered:Connect(function(prompt: ProximityPrompt)
		local opens = prompt:GetAttribute("Opens")
		if opens == "Shop" then
			ShopController.Open()
		elseif opens == "Rebirth" then
			RebirthController.Open()
		end
	end)
end

return HubController
