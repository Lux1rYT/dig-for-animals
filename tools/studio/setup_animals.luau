-- Dig for Animals: turns freshly imported animal meshes into the templates the game uses.
-- Run in Studio (Edit mode) AFTER importing art/import/AllAnimals.glb (or the seven per-layer files) with the
-- 3D Importer. It only READS the imported meshes: it copies each one into a new ReplicatedStorage.AnimalModels
-- folder and never changes or deletes what the importer made. Safe to run again (it rebuilds the folder it made).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameConfig = require(ReplicatedStorage.Game.GameConfig)
local ArtConfig = require(ReplicatedStorage.Game.ArtConfig)

local wanted = {}
for id in GameConfig.Animals do
	wanted[id] = true
end

local found: { [string]: MeshPart } = {}
for _, d in workspace:GetDescendants() do
	if d:IsA("MeshPart") and wanted[d.Name] and not found[d.Name] and d.MeshId ~= "" then
		found[d.Name] = d
	end
end

local folderName = ArtConfig.Animals.folder
local old = ReplicatedStorage:FindFirstChild(folderName)
if old and old:GetAttribute("MadeBySetupAnimals") then
	old:Destroy()
elseif old then
	return `ReplicatedStorage.{folderName} already exists and was not made by this script; nothing changed`
end
local folder = Instance.new("Folder")
folder.Name = folderName
folder:SetAttribute("MadeBySetupAnimals", true)

local report, missing, uploaded = {}, {}, 0
for id in wanted do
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
	-- A SurfaceAppearance lets a mutation tint the texture (SurfaceAppearance.Color) and keeps the face readable.
	-- The plain TextureID stays as well, for places that do not draw SurfaceAppearance.
	local appearance = part:FindFirstChildOfClass("SurfaceAppearance")
	if not appearance and part.TextureID ~= "" then
		appearance = Instance.new("SurfaceAppearance")
		appearance.ColorMap = part.TextureID
		appearance.Parent = part
	end
	if part.MeshId:match("^rbxassetid://%d+") then
		uploaded += 1
	end
	part.Parent = folder
	table.insert(report, string.format("%s %.1fx%.1fx%.1f tex=%s sa=%s", id, part.Size.X, part.Size.Y, part.Size.Z, tostring(part.TextureID ~= ""), tostring(appearance ~= nil)))
end
folder.Parent = ReplicatedStorage
table.sort(report)
table.sort(missing)
return `{#report} templates made ({uploaded} with uploaded mesh ids), missing: {table.concat(missing, ", ")}\n` .. table.concat(report, "\n")
