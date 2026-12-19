--!strict
-- Dig for Animals: staging prep (S5, 2026-12-12). Run in Studio's Edit mode on a COPY of the dev place
-- (build/DigForAnimals-Staging.rbxl), never on the dev place itself and never on the published place.
--
-- How the staging file is made:
--   1. Save the dev place; copy build/DigForAnimalsDev-World.rbxl to build/DigForAnimals-Staging.rbxl.
--   2. Open the copy in Studio and run this file's code (BUILD below names the build).
--   3. Play once: no errors in the output; then save the copy and close it.
-- It removes only what default.project.json leaves out (the specs and the Dev tools), turns HTTP off and tags the build.
-- Everything else stays as in the dev place: the world, the other chats' Studio-made folders in ServerStorage (they do
-- not replicate and do not run) and the two world previews in StarterPlayerScripts, which are disabled.
-- Max publishes the file to the private staging experience under SlopLab and sets that experience's MaxPlayers to 6.
-- The staging experience (made by Max 2026-12-18): "Dig for Animals STAGING", placeId 129564513635488, creator the group
-- SlopLab 312246105 (game code checked with GetProductInfoAsync, 2026-12-18). Publish over this place, never a new one.

local BUILD = "staging-2026-12-19c" -- change for each new staging file

local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")
local HttpService = game:GetService("HttpService")

local out = {}
for _, path in { { ServerScriptService, "GameTests" }, { ServerScriptService, "LihFolkTests" }, { ServerStorage, "Dev" } } do
	local item = (path[1] :: Instance):FindFirstChild(path[2] :: string)
	if item then
		item:Destroy()
		table.insert(out, `removed {(path[1] :: Instance).Name}.{path[2]}`)
	end
end
HttpService.HttpEnabled = false
workspace:SetAttribute("Build", BUILD)
table.insert(out, `Build = {BUILD}`)

-- What must already be right (set in the dev place; reported, not changed)
table.insert(out, `FallenPartsDestroyHeight {workspace.FallenPartsDestroyHeight} (want -2500)`)
table.insert(out, `StreamingEnabled {workspace.StreamingEnabled}, radii {workspace.StreamingMinRadius} / {workspace.StreamingTargetRadius} (want 320 / 1024)`)
-- The VIP pass's chat tag (ChatTags) needs TextChatService; ChatVersion is not scriptable, so Max sets it in Studio
-- (Explorer > TextChatService > Properties > ChatVersion). Found on LegacyChatService 2026-12-12.
local chat = game:GetService("TextChatService").ChatVersion
table.insert(out, if chat == Enum.ChatVersion.TextChatService
	then "ChatVersion TextChatService"
	else `WARNING: ChatVersion {chat.Name}: the VIP chat tag will not show; set TextChatService in Studio before publishing`)
for _, name in { "BiomeAmbiencePreview", "BiomeRevealPreview" } do
	local s = game:GetService("StarterPlayer").StarterPlayerScripts:FindFirstChild(name)
	if s and (s :: any).Enabled then
		table.insert(out, `WARNING: {name} is enabled`)
	end
end
print("[StagingPrep] " .. table.concat(out, "; "))
return table.concat(out, "\n")
