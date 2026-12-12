--!nonstrict
-- Dig for Animals spec: the player's saved settings (GameConfig.Settings, SettingsService). Pure config checks.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Game = ReplicatedStorage:WaitForChild("Game")
local GameConfig = require(Game.GameConfig)

return function()
	describe("GameConfig.Settings", function()
		it("saves FLASHING EFFECTS and CAMERA SHAKE, both on by default (Max, 2026-12-05)", function()
			local d = GameConfig.Settings.defaults
			expect(d.FlashingEffects).to.equal(true)
			expect(d.CameraShake).to.equal(true)
		end)
		it("has a boolean, number or string default for every setting", function()
			for name, default in GameConfig.Settings.defaults do
				expect(type(name)).to.equal("string")
				local kind = type(default)
				expect(kind == "boolean" or kind == "number" or kind == "string").to.equal(true)
			end
		end)
		it("bounds every number setting by a range round its default and every string setting by its choices (S3)", function()
			local s = GameConfig.Settings
			for name, default in s.defaults do
				if type(default) == "number" then
					local range = s.ranges[name]
					expect(type(range)).to.equal("table")
					expect(range[1] <= default and default <= range[2]).to.equal(true)
				elseif type(default) == "string" then
					expect(table.find(s.choices[name], default) ~= nil).to.equal(true)
				end
			end
		end)
		it("saves every row of the approved Settings screen (round 28, G30)", function()
			for _, name in { "Music", "Sounds", "Graphics", "CameraShake", "FlashingEffects", "OthersEffects", "QuickReveals", "ServerMessages", "AlwaysDeepest" } do
				expect(GameConfig.Settings.defaults[name] ~= nil).to.equal(true)
			end
		end)
	end)
end
