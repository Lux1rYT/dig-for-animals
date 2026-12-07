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
	end)
end
