--!nonstrict
-- Dig for Animals spec: DigMath (depth, the Dig Power gate, fixed swings per layer). Pure logic only.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Game = ReplicatedStorage:WaitForChild("Game")
local DigMath = require(Game.Pure.DigMath)
local GameConfig = require(Game.GameConfig)
local ArtConfig = require(Game.ArtConfig)

local LAYERS = {
	{ from = 0, to = 25, swings = 125, powerRequired = 0, denSpacing = 2, tiers = {} },
	{ from = 25, to = 75, swings = 125, powerRequired = 10, denSpacing = 4, tiers = {} },
	{ from = 75, to = 150, swings = 125, powerRequired = 20, denSpacing = 6 },
}

local function copyLayers()
	local out = {}
	for i, layer in GameConfig.Layers do
		out[i] = table.clone(layer)
	end
	return out
end

return function()
	describe("DigMath.layerIndex", function()
		it("finds the layer a depth is in", function()
			expect(DigMath.layerIndex(0, LAYERS)).to.equal(1)
			expect(DigMath.layerIndex(24.9, LAYERS)).to.equal(1)
			expect(DigMath.layerIndex(25, LAYERS)).to.equal(2)
			expect(DigMath.layerIndex(74.9, LAYERS)).to.equal(2)
			expect(DigMath.layerIndex(75, LAYERS)).to.equal(3)
			expect(DigMath.layerIndex(99999, LAYERS)).to.equal(3)
		end)
		it("puts the floor of an open layer in the next layer (DiveService caps it)", function()
			local layers = GameConfig.Layers
			for i = 1, #layers - 1 do
				expect(DigMath.layerIndex(layers[i].to, layers)).to.equal(i + 1)
				expect(math.min(DigMath.layerIndex(layers[i].to, layers), i)).to.equal(i)
			end
		end)
	end)

	describe("DigMath.studs and metres", function()
		it("gives every layer the same height on the cliff", function()
			expect(DigMath.studs(0, LAYERS, 64)).to.be.near(0)
			expect(DigMath.studs(12.5, LAYERS, 64)).to.be.near(32)
			expect(DigMath.studs(25, LAYERS, 64)).to.be.near(64)
			expect(DigMath.studs(50, LAYERS, 64)).to.be.near(96)
			expect(DigMath.studs(75, LAYERS, 64)).to.be.near(128)
			expect(DigMath.studs(150, LAYERS, 64)).to.be.near(192)
		end)
		it("clamps below the last layer and above the surface", function()
			expect(DigMath.studs(-5, LAYERS, 64)).to.be.near(0)
			expect(DigMath.studs(1e6, LAYERS, 64)).to.be.near(192)
		end)
		it("round-trips metres -> studs -> metres on the real layers", function()
			local layers = GameConfig.Layers
			local step = GameConfig.Map.layerStuds
			for _, m in { 0, 1, 12.5, 24.99, 25, 60, 75, 149, 300, 640, 800, 1199 } do
				expect(DigMath.metres(DigMath.studs(m, layers, step), layers, step)).to.be.near(m, 1e-6)
			end
		end)
		it("never decreases as depth grows", function()
			local layers = GameConfig.Layers
			local last = -1
			for m = 0, 1200, 3 do
				local s = DigMath.studs(m, layers, GameConfig.Map.layerStuds)
				expect(s >= last).to.equal(true)
				last = s
			end
		end)
	end)

	describe("DigMath.swingMetres", function()
		it("is the layer length over its swings, with no gear or Dig Power term", function()
			expect(DigMath.swingMetres(LAYERS[1])).to.be.near(0.2)
			local expected = { 0.2, 0.4, 0.6, 1.2, 1.6, 2.4, 3.2 }
			for i, layer in GameConfig.Layers do
				expect(DigMath.swingMetres(layer)).to.be.near(expected[i], 1e-9)
			end
		end)
	end)

	describe("DigMath.openLayer and nextLayer", function()
		it("opens layers in order at their powerRequired", function()
			expect(DigMath.openLayer(0, LAYERS)).to.equal(1)
			expect(DigMath.openLayer(9, LAYERS)).to.equal(1)
			expect(DigMath.openLayer(10, LAYERS)).to.equal(2)
			expect(DigMath.openLayer(1e12, LAYERS)).to.equal(2) -- layer 3 has no tiers
			expect(DigMath.openLayer(0 / 0, LAYERS)).to.equal(1)
			expect(DigMath.openLayer(-5, LAYERS)).to.equal(1)
			expect(DigMath.openLayer(nil, LAYERS)).to.equal(1)
		end)
		it("matches the GameConfig gates exactly", function()
			local layers = GameConfig.Layers
			expect(DigMath.openLayer(0, layers)).to.equal(1)
			for i = 2, #layers do
				expect(DigMath.openLayer(layers[i].powerRequired - 1, layers)).to.equal(i - 1)
				expect(DigMath.openLayer(layers[i].powerRequired, layers)).to.equal(i)
			end
			expect(DigMath.openLayer(1e12, layers)).to.equal(#layers)
			expect(DigMath.nextLayer(0, layers)).to.equal(2)
			expect(DigMath.nextLayer(layers[#layers].powerRequired, layers)).to.equal(nil)
		end)
	end)

	describe("DigMath.cleanPower", function()
		it("turns a damaged saved Dig Power into a safe number", function()
			local dig = GameConfig.Dig
			expect(DigMath.cleanPower(nil, dig)).to.equal(dig.startPower)
			expect(DigMath.cleanPower("x", dig)).to.equal(dig.startPower)
			expect(DigMath.cleanPower(0 / 0, dig)).to.equal(dig.startPower)
			expect(DigMath.cleanPower(-3, dig)).to.equal(dig.startPower)
			expect(DigMath.cleanPower(dig.maxPower * 10, dig)).to.equal(dig.maxPower)
			expect(DigMath.cleanPower(500, dig)).to.equal(500)
		end)
	end)

	describe("DigMath.maxDens", function()
		it("bounds ShaftService.place on every GameConfig layer", function()
			local ShaftService = require(ServerScriptService:WaitForChild("Game"):WaitForChild("Services"):WaitForChild("ShaftService"))
			for _, layer in GameConfig.Layers do
				local bound = DigMath.maxDens(layer, GameConfig.Dive)
				expect(bound).to.equal(12)
				for seed = 1, 500 do
					expect(#ShaftService.place(layer, GameConfig.Dive, Random.new(seed)) <= bound).to.equal(true)
				end
			end
		end)
	end)

	describe("lanterns, cages and time never add depth", function()
		it("lets the starter lantern dig through every layer while skipping every den", function()
			local dive, dig = GameConfig.Dive, GameConfig.Dig
			for _, layer in GameConfig.Layers do
				expect(DigMath.crossSeconds(layer, dive, dig.swingsPerSecond) <= GameConfig.Lanterns[1].seconds).to.equal(true)
			end
			DigMath.validateLayers(GameConfig.Layers, dive, GameConfig.Lanterns[1].seconds, dig.swingsPerSecond)
		end)
		it("refuses layers that break the rule", function()
			local dive, dig, starter = GameConfig.Dive, GameConfig.Dig, GameConfig.Lanterns[1].seconds
			local slow = copyLayers()
			slow[7].swings = 200
			expect(function()
				DigMath.validateLayers(slow, dive, starter, dig.swingsPerSecond)
			end).to.throw()
			local free = copyLayers()
			free[2].powerRequired = 0
			expect(function()
				DigMath.validateLayers(free, dive, starter, dig.swingsPerSecond)
			end).to.throw()
			local falling = copyLayers()
			falling[4].powerRequired = falling[3].powerRequired - 1
			expect(function()
				DigMath.validateLayers(falling, dive, starter, dig.swingsPerSecond)
			end).to.throw()
		end)
	end)

	describe("DigMath.deepestPlayable", function()
		it("stops at the first layer without tiers", function()
			expect(DigMath.deepestPlayable(LAYERS)).to.equal(2)
			expect(DigMath.deepestPlayable({ { from = 0, to = 1 } })).to.equal(0)
		end)
	end)

	describe("GameConfig layers", function()
		it("are contiguous from 0, open at rising Dig Power and take whole swings", function()
			local at, need = 0, -1
			for i, layer in GameConfig.Layers do
				expect(layer.from).to.equal(at)
				expect(layer.to > layer.from).to.equal(true)
				if i == 1 then
					expect(layer.powerRequired).to.equal(0)
				else
					expect(layer.powerRequired > need).to.equal(true)
				end
				expect(layer.swings >= 1 and layer.swings == math.floor(layer.swings)).to.equal(true)
				expect(layer.denSpacing > 0).to.equal(true)
				at, need = layer.to, layer.powerRequired
			end
		end)
		it("have at least one playable layer and fit above the engine's part floor", function()
			expect(DigMath.deepestPlayable(GameConfig.Layers) >= 1).to.equal(true)
			local bottom = GameConfig.Map.surfaceY - #GameConfig.Layers * GameConfig.Map.layerStuds
			expect(bottom > -500).to.equal(true)
		end)
		it("let a new player's first dive reach every scripted den before the lantern ends", function()
			local dig, layers = GameConfig.Dig, GameConfig.Layers
			local perSecond = DigMath.swingMetres(layers[1]) * dig.swingsPerSecond
			local deepest, coaxSeconds = 0, 0
			for _, den in GameConfig.Onboarding.firstDive do
				deepest = math.max(deepest, den.depth)
				coaxSeconds += GameConfig.Coax.classes.Easy.durationMs / 1000 + 1
			end
			expect(deepest < layers[1].to).to.equal(true)
			expect(deepest / perSecond + coaxSeconds < GameConfig.Lanterns[1].seconds).to.equal(true)
			expect(#GameConfig.Onboarding.firstDive <= GameConfig.Cages[1].capacity).to.equal(true)
		end)
		it("snap the dirt on every ride down and never while digging", function()
			local fewestSwings = math.huge
			for _, layer in GameConfig.Layers do
				fewestSwings = math.min(fewestSwings, layer.swings)
			end
			local perSwing = GameConfig.Map.layerStuds / fewestSwings
			expect(ArtConfig.Shaft.snapStuds < GameConfig.Map.layerStuds).to.equal(true)
			expect(ArtConfig.Shaft.snapStuds > perSwing * GameConfig.Guards.rates.DigSwingBurst).to.equal(true)
		end)
	end)
end
