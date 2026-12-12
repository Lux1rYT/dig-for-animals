--!strict
-- Dig for Animals: ChatTags (client)
-- Install: StarterPlayerScripts/Client/Controllers/ChatTags (ModuleScript)
--
-- The VIP pass's chat tag (S5): a gold [VIP] before the name of a speaker who owns it. Ownership is the server's
-- attribute Pass_Vip on that speaker's Player (LihFolk Shop), so every client draws the same tags. TextChatService
-- allows one OnIncomingMessage callback per client: this module owns it (nothing else in the game sets it).
-- Status: reviewed, not run.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")

local GameConfig = require(ReplicatedStorage:WaitForChild("Game"):WaitForChild("GameConfig")) :: any

local ChatTags = {}

local started = false

function ChatTags.Start()
	if started then
		return
	end
	started = true
	local c = GameConfig.Passes.Vip.color
	local hex = string.format("#%02X%02X%02X", c[1], c[2], c[3])
	TextChatService.OnIncomingMessage = function(message: TextChatMessage): TextChatMessageProperties?
		local source = message.TextSource
		if not source then
			return nil
		end
		local speaker = Players:GetPlayerByUserId(source.UserId)
		if not speaker or speaker:GetAttribute("Pass_Vip") ~= true then
			return nil
		end
		local props = Instance.new("TextChatMessageProperties")
		props.PrefixText = `<font color="{hex}">[VIP]</font> {message.PrefixText}`
		return props
	end
end

return ChatTags
