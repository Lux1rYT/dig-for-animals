-- Dig for Animals: turns the freshly imported VOXEL animal meshes into the templates the game uses.
-- Run in Studio (Edit mode) AFTER importing art/import_voxel/VoxelAnimals.glb (or the seven per-layer files in
-- that folder) with the 3D Importer. It only READS the imported meshes: it copies each one into a new
-- ReplicatedStorage.VoxelAnimals folder and never changes or deletes what the importer made, nor the older soft
-- set in ReplicatedStorage.AnimalModels (which stays as the fallback). Safe to run again (it rebuilds its own folder).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameConfig = require(ReplicatedStorage.Game.GameConfig)
local ArtConfig = require(ReplicatedStorage.Game.ArtConfig)

local FOLDER = ArtConfig.Animals.folders[1] -- "VoxelAnimals"

-- Meshes of the soft set, so a soft animal still lying in Workspace is never mistaken for a voxel one.
local soft: { [string]: boolean } = {}
local softFolder = ReplicatedStorage:FindFirstChild(ArtConfig.Animals.folder)
if softFolder then
	for _, child in softFolder:GetChildren() do
		if child:IsA("MeshPart") then
			soft[child.MeshId] = true
		end
	end
end

local found: { [string]: MeshPart } = {}
for _, d in workspace:GetDescendants() do
	if d:IsA("MeshPart") and GameConfig.Animals[d.Name] and not found[d.Name] and d.MeshId ~= "" and not soft[d.MeshId] then
		found[d.Name] = d
	end
end

local old = ReplicatedStorage:FindFirstChild(FOLDER)
if old and old:GetAttribute("MadeBySetupAnimals") then
	old:Destroy()
elseif old then
	return `ReplicatedStorage.{FOLDER} already exists and was not made by this script; nothing changed`
end
local folder = Instance.new("Folder")
folder.Name = FOLDER
folder:SetAttribute("MadeBySetupAnimals", true)

local report, missing = {}, {}
for id in GameConfig.Animals do
	local source = found[id]
	if not source then
		table.insert(missing, id)
		continue
	end
	local part = source:Clone()
	part.Name = id
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.CFrame = CFrame.new()
	part.PivotOffset = CFrame.new()
	part.Material = Enum.Material.SmoothPlastic
	-- A SurfaceAppearance lets a mutation tint the texture and carries the glow map when the importer made one.
	local appearance = part:FindFirstChildOfClass("SurfaceAppearance")
	if not appearance and part.TextureID ~= "" then
		appearance = Instance.new("SurfaceAppearance")
		appearance.ColorMap = part.TextureID
		appearance.Parent = part
	end
	local glow = false
	if appearance then
		pcall(function()
			glow = tostring((appearance :: any).EmissiveMaskContent.Uri or "") ~= ""
		end)
	end
	part.Parent = folder
	table.insert(report, string.format("%s %.1fx%.1fx%.1f mesh=%s tex=%s glow=%s", id, part.Size.X, part.Size.Y, part.Size.Z, part.MeshId, part.TextureID, tostring(glow)))
end
folder.Parent = ReplicatedStorage
table.sort(report)
table.sort(missing)
return `{#report} voxel templates made, missing: {table.concat(missing, ", ")}\n` .. table.concat(report, "\n")
