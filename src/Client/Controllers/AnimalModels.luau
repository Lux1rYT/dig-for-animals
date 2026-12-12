--!strict
-- Dig for Animals: AnimalModels (client)
-- Install: StarterPlayerScripts/Client/Controllers/AnimalModels (ModuleScript)
--
-- Hands out animal models. The templates are MeshParts made in Blender (soft
-- cartoon, decision Q14), one per animal id, in ReplicatedStorage.AnimalModels.
-- Animals are only ever drawn on clients (vault: no server-side pet models).
--   make(species, mutation, size)  a ready clone, or nil when there is no model
--                                  for that animal yet (callers then draw a cube)
--   build(species, mutation, size, fit?)  S4 (2026-12-10): the stud animal from the animals chat's kit
--                                  (ReplicatedStorage.StudAnimals, Variants.build, as PlotView builds the plots), its
--                                  longest side at most `fit` studs (the kit measures the rest pose); attribute
--                                  FeetLift = studs from its lowest part up to its pivot (the kit's pivot is not always at
--                                  the lowest point: a Bee's is 0.5 above it), so a caller stands it on a floor with
--                                  PivotTo(feet + FeetLift); nil when the kit cannot build it (callers fall back to make,
--                                  then a cube).
--                                  Aura parts (a tier's ground ring, a Titan's beam, Rainbow's orbiting cubes; the
--                                  kit's Aura attribute) are left out: the reveal frames and scales the model by its
--                                  bounding box, and a 100-stud beam would put the animal in the air. The plot keeps them.
--   extent(model)                  the longest side of a built model, in studs
-- A clone never collides, is never queried and casts no shadow. Its size comes
-- from ArtConfig (rarity) and GameConfig.Sizes (Tiny..Huge). A mutation tints
-- the texture through SurfaceAppearance.Color, so the face stays readable.
-- Status: run in Studio with the real imported models (burrow; on screen 2026-11-26: the reveal portrait, the den pop-out and a Frozen mutation). The portrait pops in empty, then grey, then coloured.

local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameShared = ReplicatedStorage:WaitForChild("Game")
local GameConfig = require(GameShared:WaitForChild("GameConfig")) :: any
local ArtConfig = require(GameShared:WaitForChild("ArtConfig")) :: any
local IncomeMath = require(GameShared:WaitForChild("Pure"):WaitForChild("IncomeMath"))

local AnimalModels = {}

local A = ArtConfig.Animals
local MUTATIONS = IncomeMath.byId(GameConfig.Mutations)
local SIZES = IncomeMath.byId(GameConfig.Sizes)
local folder: Instance? = nil
local Variants: any = nil -- the stud kit (S4); nil until Start finds it, or when it is missing
local studData: { [string]: any } = {}
local rainbow: { [SurfaceAppearance | BasePart]: boolean } = {}

-- The first of ArtConfig.Animals.folders that exists and holds models.
local function findFolder(): Instance?
	for _, name in A.folders do
		local f = ReplicatedStorage:FindFirstChild(name)
		if f and #f:GetChildren() > 0 then
			return f
		end
	end
	return nil
end

local function template(species: string): BasePart?
	local f = folder or findFolder()
	folder = f
	local found = f and f:FindFirstChild(species)
	return if found and found:IsA("BasePart") then found else nil
end

function AnimalModels.has(species: string): boolean
	return template(species) ~= nil
end

-- The longest side, in studs, an animal of this rarity and size is drawn at.
function AnimalModels.sizeOf(species: string, size: string?): number
	local animal = GameConfig.Animals[species]
	local rarity = if animal then A.rarityScale[animal.rarity] or 1 else 1
	local sizeDef = size and SIZES[size]
	local scale = if sizeDef then sizeDef.scale else 1
	local show = A.showpieces[species]
	if show then
		return math.min(show * scale, A.showpieceMax)
	end
	return math.min(A.size * rarity * scale, A.maxSize)
end

-- Showpieces are the big rare sculptures: they stand still in a hall instead of pacing a gallery lane.
function AnimalModels.isShowpiece(species: string): boolean
	return A.showpieces[species] ~= nil
end

-- Colours a clone (or a plain cube) for a mutation.
function AnimalModels.tint(part: BasePart, mutation: string?)
	local def = mutation and MUTATIONS[mutation]
	local appearance = part:FindFirstChildOfClass("SurfaceAppearance")
	local target: any = appearance or part
	if not def or mutation == "None" then
		return
	end
	local look = A.mutationLooks[mutation :: string] or { tint = true }
	if mutation == "Rainbow" then
		rainbow[target] = true
		part.Destroying:Connect(function()
			rainbow[target] = nil
		end)
	elseif def.color then
		local c = Color3.fromRGB(def.color[1], def.color[2], def.color[3])
		if look.material and part:IsA("MeshPart") then
			-- A statue of the material: the texture goes, the shape stays.
			if appearance then
				appearance:Destroy()
			end
			part.TextureID = ""
			part.Material = (Enum.Material :: any)[look.material]
			part.Color = c
			part.Reflectance = look.reflectance or 0
			part.Transparency = look.transparency or 0
		elseif appearance then
			appearance.Color = c
		else
			part.Color = part.Color:Lerp(c, 0.65)
		end
	end
end

function AnimalModels.make(species: string, mutation: string?, size: string?): BasePart?
	local source = template(species)
	if not source then
		return nil
	end
	local clone = source:Clone()
	local longest = math.max(source.Size.X, source.Size.Y, source.Size.Z)
	clone.Size = source.Size * (AnimalModels.sizeOf(species, size) / math.max(longest, 0.01))
	clone.Anchored = true
	clone.CanCollide = false
	clone.CanQuery = false
	clone.CanTouch = false
	clone.CastShadow = false
	AnimalModels.tint(clone, mutation)
	return clone
end

local function dataOf(species: string): any
	if studData[species] == nil then
		local kit = ReplicatedStorage:FindFirstChild("StudAnimals")
		local module = kit and kit:FindFirstChild("Data") and (kit :: any).Data:FindFirstChild(species)
		local ok, data = pcall(function()
			return if module then require(module) else nil
		end)
		studData[species] = if ok and data then data else false
	end
	return studData[species] or nil
end

function AnimalModels.build(species: string, mutation: string?, size: string?, fit: number?): Model?
	local data = Variants and dataOf(species)
	if not data then
		return nil
	end
	local ok, model = pcall(Variants.build, data, CFrame.identity, species, { size = size, mutation = mutation, fit = fit })
	if not ok or not model then
		warn(`[AnimalModels] the stud kit could not build {species} ({size}, {mutation}): {model}`)
		return nil
	end
	for _, d in (model :: Model):GetDescendants() do
		if d:IsA("BasePart") then
			if d:GetAttribute("Aura") ~= nil then
				d:Destroy()
			else
				d.CanCollide = false
				d.CanQuery = false
				d.CanTouch = false
			end
		end
	end
	local box, size = (model :: Model):GetBoundingBox()
	model:SetAttribute("FeetLift", model:GetPivot().Position.Y - (box.Position.Y - size.Y / 2))
	return model
end

function AnimalModels.extent(model: Model): number
	local size = model:GetExtentsSize()
	return math.max(size.X, size.Y, size.Z)
end

-- The rotation that makes a model face along `direction` (flat), standing upright.
function AnimalModels.facing(direction: Vector3): CFrame
	local flat = Vector3.new(direction.X, 0, direction.Z)
	if flat.Magnitude < 1e-3 then
		flat = Vector3.new(0, 0, -1)
	end
	return CFrame.lookAt(Vector3.zero, flat) * CFrame.Angles(0, math.rad(A.yaw), 0)
end

function AnimalModels.Start()
	folder = findFolder()
	task.spawn(function()
		local kit = ReplicatedStorage:WaitForChild("StudAnimals", 10)
		local ok, v = pcall(function()
			return require((kit :: any).Variants)
		end)
		Variants = if kit and ok then v else nil
		if not Variants then
			warn("[AnimalModels] ReplicatedStorage.StudAnimals is missing or broken: reveals use the old models or cubes")
		end
	end)
	-- Load every animal's mesh and texture up front, so the first reveal of an animal is never an empty frame.
	task.spawn(function()
		local f = folder
		local waited = 0
		while not f and waited < 30 do
			waited += task.wait(0.5)
			f = findFolder()
		end
		folder = folder or f
		if f then
			pcall(function()
				ContentProvider:PreloadAsync(f:GetChildren())
			end)
		end
	end)
	RunService.Heartbeat:Connect(function()
		if next(rainbow) then
			local c = Color3.fromHSV((os.clock() * 0.25) % 1, 0.55, 1)
			for target in rainbow do
				(target :: any).Color = c
			end
		end
	end)
end

return AnimalModels
