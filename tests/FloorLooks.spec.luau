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

	describe("FloorLooks.soil", function()
		it("is valid, and gives a listed biome its own material and colours and the others the ground look", function()
			FloorLooks.validateSoil()
			local S = GameConfig.FloorLooks.soil
			local pink = Color3.fromRGB(200, 100, 160)
			local listed, unlisted = nil, nil
			for index = 1, 10 do
				if S.on and S.byBiome[index] then
					listed = listed or index
				else
					unlisted = unlisted or index
				end
			end
			if listed then
				local own = S.byBiome[listed]
				local soil = FloorLooks.soil(listed, pink)
				expect(soil.own).to.equal(true)
				expect(soil.material).to.equal((Enum.Material :: any)[own.material])
				expect(soil.color).to.equal(Color3.fromRGB(own.color[1], own.color[2], own.color[3]))
				expect(#soil.stoneColors > 0).to.equal(true)
			end
			if unlisted then
				local soil = FloorLooks.soil(unlisted, pink)
				expect(soil.own).to.equal(false)
				expect(soil.material).to.equal(Enum.Material.SmoothPlastic)
				expect(soil.color).to.equal(FloorLooks.ground(pink))
			end
			-- the surface crust (biome 0) takes biome 1's soil
			expect(FloorLooks.soil(0, pink).material).to.equal(FloorLooks.soil(1, pink).material)
		end)
	end)

	describe("FloorLooks.dress", function()
		local pink = Color3.fromRGB(200, 100, 160)
		local overlay = { image = "rbxassetid://133616514301746", studsPerTile = 4, transparency = 0 } -- tile_overlay_strong_v002 (SlopLab, 2026-12-12)
		local function plain(o)
			local soil = FloorLooks.soil(99, pink)
			soil.overlay = o
			return soil
		end
		local function textures(p)
			local list = {}
			for _, c in p:GetChildren() do
				if c:IsA("Texture") then
					table.insert(list, c)
				end
			end
			return list
		end

		it("lays the overlay on the face that looks up, even on a turned cylinder", function()
			local disc = Instance.new("Part")
			disc.Shape = Enum.PartType.Cylinder
			disc.CFrame = CFrame.Angles(0, 0, math.rad(90)) -- as the drop's floor and crusts: the cylinder's +X looks up
			FloorLooks.dress(disc, plain(overlay))
			local list = textures(disc)
			expect(#list).to.equal(1)
			expect(list[1].Face).to.equal(Enum.NormalId.Right)
			expect(list[1].Texture).to.equal(overlay.image)
			expect(list[1].StudsPerTileU).to.equal(4)
			disc:Destroy()
		end)
		it("lays it on the side facing a point for a lining box", function()
			local box = Instance.new("Part")
			box.CFrame = CFrame.new(10, 5, 0) -- its -X side (Left) faces the shaft at the origin
			FloorLooks.dress(box, plain(overlay), Vector3.new(0, -50, 0))
			local list = textures(box)
			expect(#list).to.equal(1)
			expect(list[1].Face).to.equal(Enum.NormalId.Left)
			box:Destroy()
		end)
		it("adds nothing for a soil with no overlay or variant", function()
			local p = Instance.new("Part")
			FloorLooks.dress(p, plain(nil))
			expect(#textures(p)).to.equal(0)
			expect(p.MaterialVariant).to.equal("")
			p:Destroy()
		end)
		it("finds the place's MaterialVariant built from the config's values, and the soil uses it", function()
			local MaterialService = game:GetService("MaterialService")
			for index, own in GameConfig.FloorLooks.soil.byBiome do
				local v = own.variant
				local made = v and MaterialService:FindFirstChild(v.name)
				if v and v.colorMap and GameConfig.FloorLooks.soil.on then
					expect(made ~= nil and made:IsA("MaterialVariant")).to.equal(true)
					expect(made.ColorMap).to.equal(v.colorMap)
					expect(made.NormalMap).to.equal(v.normalMap or "")
					expect(made.RoughnessMap).to.equal(v.roughnessMap or "")
					expect(made.BaseMaterial.Name).to.equal(v.base or made.BaseMaterial.Name)
					expect(made.StudsPerTile).to.equal(v.studsPerTile or made.StudsPerTile)
					expect(made.MaterialPattern.Name).to.equal(v.pattern or made.MaterialPattern.Name)
					local soil = FloorLooks.soil(index, Color3.new(1, 1, 1))
					expect(soil.variant).to.equal(v.name)
					expect(soil.material).to.equal(made.BaseMaterial)
					expect(soil.overlay).to.equal(nil)
				end
			end
		end)
		it("uses a biome's MaterialVariant once it is in MaterialService, and the overlay until then", function()
			local S = GameConfig.FloorLooks.soil
			local index = nil
			for i, own in S.byBiome do
				if own.variant and own.overlay then
					index = i
				end
			end
			if not (S.on and index) then
				return
			end
			local name = S.byBiome[index].variant.name
			local MaterialService = game:GetService("MaterialService")
			if MaterialService:FindFirstChild(name) then
				return -- the real variant is in the place; the capture checks it
			end
			local before = FloorLooks.soil(index, pink)
			expect(before.overlay ~= nil).to.equal(true)
			expect(before.variant).to.equal(nil)
			local v = Instance.new("MaterialVariant")
			v.Name = name
			v.BaseMaterial = Enum.Material.Concrete
			v.Parent = MaterialService
			local after = FloorLooks.soil(index, pink)
			v:Destroy()
			expect(after.variant).to.equal(name)
			expect(after.overlay).to.equal(nil)
			expect(after.material).to.equal(Enum.Material.Concrete)
			local p = Instance.new("Part")
			FloorLooks.dress(p, after)
			expect(p.MaterialVariant).to.equal(name)
			expect(#textures(p)).to.equal(0)
			p:Destroy()
		end)
	end)
end
