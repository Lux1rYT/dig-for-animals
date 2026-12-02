--!nonstrict
-- Dig for Animals spec: FloorLooks (the dig floor looks test, 2026-12-02). Builds each look away from the world.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Game = ReplicatedStorage:WaitForChild("Game")
local FloorLooks = require(Game.FloorLooks)
local PitGeometry = require(Game.PitGeometry)
local GameConfig = require(Game.GameConfig)

local PIT = { centre = Vector3.new(0, 0, 0), apothem = 64, sides = 24 }
local Y = -40

local function build(look)
	local holder = Instance.new("Folder")
	local model = FloorLooks.build(holder, PIT, look, Y, Color3.fromRGB(10, 200, 10))
	return model, holder
end

local function parts(model)
	local out = {}
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			table.insert(out, d)
		end
	end
	return out
end

return function()
	describe("FloorLooks.build", function()
		it("builds every look with a level pivot at the floor's top", function()
			for _, look in FloorLooks.NAMES do
				local model, holder = build(look)
				local pivot = model:GetPivot()
				expect(pivot.Position.Y).to.be.near(Y)
				expect(pivot.UpVector.Y).to.be.near(1)
				expect(model:GetAttribute("Look")).to.equal(look)
				holder:Destroy()
			end
		end)
		it("keeps today's floor (V0) as it was: the biome's colour, one disc that collides", function()
			local model, holder = build("V0")
			local colliding = 0
			for _, p in parts(model) do
				expect(p.Color).to.equal(Color3.fromRGB(10, 200, 10))
				if p.CanCollide then
					colliding += 1
				end
			end
			expect(colliding).to.equal(1)
			holder:Destroy()
		end)
		it("paints V1 to V3 the same in every biome, and only the floor collides", function()
			for _, look in { "V1", "V2" } do
				local model, holder = build(look)
				local colliding, green = 0, 0
				for _, p in parts(model) do
					if p.CanCollide then
						colliding += 1
					end
					if p.Color == Color3.fromRGB(10, 200, 10) then
						green += 1
					end
				end
				expect(colliding).to.equal(1)
				expect(green).to.equal(0)
				holder:Destroy()
			end
		end)
		it("keeps V1's shading low and narrow, and runs V2's up the wall", function()
			local S = GameConfig.FloorLooks.shade
			for _, case in { { "V1", S.rimHeight }, { "V2", S.wallHeight } } do
				local model, holder = build(case[1])
				local top, darkTop = -math.huge, -math.huge
				for _, p in model.Shade:GetDescendants() do
					if p:IsA("BasePart") then
						top = math.max(top, p.Position.Y + p.Size.Y / 2)
						if string.sub(p.Name, 1, 4) == "Dark" then
							darkTop = math.max(darkTop, p.Position.Y + p.Size.Y / 2)
							expect(p.Color).to.equal(Color3.fromRGB(S.dark[1], S.dark[2], S.dark[3]))
						end
					end
				end
				expect(top).to.be.near(Y + case[2], 1e-3)
				expect(darkTop - Y <= S.rimHeight * S.darkShare + 1e-3).to.equal(true)
				holder:Destroy()
			end
		end)
		it("stands every shading band inside the pit wall, never in the world's wall", function()
			local model, holder = build("V2")
			for _, p in model.Shade:GetDescendants() do
				if p:IsA("BasePart") then
					expect(PitGeometry.inside(PIT, p.Position, 0)).to.equal(true)
				end
			end
			holder:Destroy()
		end)
		it("gives V3 a small floor that collides and an invisible wall that keeps players on it", function()
			local model, holder = build("V3")
			local small = GameConfig.FloorLooks.small
			expect(model.Disc.CanCollide).to.equal(true)
			expect(model.Disc.Size.Y).to.be.near(small.radius * 2)
			local walls = 0
			for _, p in model.KeepIn:GetChildren() do
				expect(p.CanCollide).to.equal(true)
				expect(p.Transparency).to.equal(1)
				walls += 1
			end
			expect(walls).to.equal(24)
			expect(FloorLooks.keepRadius("V3")).to.equal(small.radius - small.keepIn)
			expect(FloorLooks.keepRadius("V1")).to.equal(nil)
			holder:Destroy()
		end)
	end)

	describe("FloorLooks.show", function()
		it("hides a floor completely and gives back each part's own look", function()
			local model, holder = build("V3")
			FloorLooks.show(model, false)
			for _, p in parts(model) do
				expect(p.Transparency).to.equal(1)
				expect(p.CanCollide).to.equal(false)
			end
			FloorLooks.show(model, true)
			expect(model.Disc.Transparency).to.equal(0)
			expect(model.Disc.CanCollide).to.equal(true)
			for _, p in model.KeepIn:GetChildren() do
				expect(p.Transparency).to.equal(1) -- the invisible wall stays invisible
				expect(p.CanCollide).to.equal(true)
			end
			holder:Destroy()
		end)
		it("builds the ground (V4) with no rim, tinted by the biome, and repaints it per biome", function()
			local model, holder = build("V4")
			expect(model:FindFirstChild("Shade")).to.equal(nil)
			-- a part's colour is stored in 8 bits per channel
			local function same(a, b)
				return math.abs(a.R - b.R) < 1 / 255 and math.abs(a.G - b.G) < 1 / 255 and math.abs(a.B - b.B) < 1 / 255
			end
			local green = Color3.fromRGB(10, 200, 10)
			expect(same(model.Disc.Color, FloorLooks.ground(green))).to.equal(true)
			expect(same(model.Disc.Color, green)).to.equal(false)
			expect(model.Disc.CanCollide).to.equal(true)
			FloorLooks.paint(model, Color3.fromRGB(200, 100, 160))
			expect(same(model.Disc.Color, FloorLooks.ground(Color3.fromRGB(200, 100, 160)))).to.equal(true)
			local stone = model.Stones:GetChildren()[1]
			expect(same(stone.Color, FloorLooks.ground(Color3.fromRGB(200, 100, 160)))).to.equal(false)
			holder:Destroy()
		end)
		it("repaints only today's floor", function()
			local v0, h0 = build("V0")
			FloorLooks.paint(v0, Color3.fromRGB(1, 2, 3))
			expect(v0.Disc.Color).to.equal(Color3.fromRGB(1, 2, 3))
			local v1, h1 = build("V1")
			local before = v1.Disc.Color
			FloorLooks.paint(v1, Color3.fromRGB(1, 2, 3))
			expect(v1.Disc.Color).to.equal(before)
			h0:Destroy()
			h1:Destroy()
		end)
	end)
end
