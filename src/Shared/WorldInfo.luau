--!strict
-- Dig for Animals: WorldInfo (shared)
-- Install: ReplicatedStorage/Game/WorldInfo (ModuleScript)
--
-- What the game knows about the world the world chat builds (art/world/gen, Workspace.World): the pit and its bands.
-- The server reads the world's markers once at start (Server/Game/Services/WorldMap) and publishes them here, as
-- attributes on ReplicatedStorage.WorldInfo, so every client has the same numbers even where the markers have not
-- streamed in. Every world number stays the world's (WorldConfig); this module only carries them.
--   WorldInfo.publish(info)   server, once
--   WorldInfo.get(timeout?)   the info, waiting for the server's publish (nil on time-out)
--   WorldInfo.rows()          the dig rows (Pure/BiomeBands.rows of GameConfig.Biomes and the bands), cached
-- Depth is studs below the resting floor: y = restY - depth.
-- Status: run in Studio 2026-12-02 (S1 play test in build/DigForAnimalsDev-World.rbxl, play solo: published by the server, read by the client).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameConfig = require(script.Parent:WaitForChild("GameConfig")) :: any
local BiomeBands = require(script.Parent:WaitForChild("Pure"):WaitForChild("BiomeBands"))

export type Info = {
	centre: Vector3, -- the pit's axis at surface level (the surface marker's X and Z, Y 0)
	apothem: number, -- the pit's radius to the middle of a side (64)
	sides: number, -- 24
	restY: number, -- the resting floor's top (world Y)
	bands: { BiomeBands.Band },
	plotCount: number, -- the world's plots (Workspace.World.Surface.Plots)
}

local FOLDER = "WorldInfo"

local WorldInfo = {}

local cached: Info? = nil
local cachedRows: { BiomeBands.Row }? = nil

local function rgb(c: Color3): { number }
	return { math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5) }
end

-- Server: writes the info for every client. Call once, before players load.
function WorldInfo.publish(info: Info)
	assert(RunService:IsServer(), "WorldInfo.publish is the server's")
	assert(ReplicatedStorage:FindFirstChild(FOLDER) == nil, "WorldInfo.publish called twice")
	local folder = Instance.new("Folder")
	folder.Name = FOLDER
	folder:SetAttribute("CentreX", info.centre.X)
	folder:SetAttribute("CentreZ", info.centre.Z)
	folder:SetAttribute("Apothem", info.apothem)
	folder:SetAttribute("Sides", info.sides)
	folder:SetAttribute("RestY", info.restY)
	folder:SetAttribute("BandCount", #info.bands)
	folder:SetAttribute("PlotCount", info.plotCount)
	for _, band in info.bands do
		local entry = Instance.new("Configuration")
		entry.Name = `Band{band.index}`
		entry:SetAttribute("Index", band.index)
		entry:SetAttribute("Name", band.name)
		entry:SetAttribute("Top", band.top)
		entry:SetAttribute("Bottom", band.bottom)
		if band.ceiling then
			entry:SetAttribute("Ceiling", band.ceiling)
		end
		if band.color then
			entry:SetAttribute("Color", Color3.fromRGB(band.color[1], band.color[2], band.color[3]))
		end
		entry.Parent = folder
	end
	folder:SetAttribute("Ready", true)
	folder.Parent = ReplicatedStorage
	cached = info
end

local function read(folder: Instance): Info
	local bands: { BiomeBands.Band } = {}
	local count = folder:GetAttribute("BandCount") :: number
	for i = 1, count do
		local entry = folder:WaitForChild(`Band{i}`)
		local colour = entry:GetAttribute("Color")
		table.insert(bands, {
			index = entry:GetAttribute("Index") :: number,
			name = entry:GetAttribute("Name") :: string,
			top = entry:GetAttribute("Top") :: number,
			bottom = entry:GetAttribute("Bottom") :: number,
			ceiling = entry:GetAttribute("Ceiling") :: number?,
			color = if typeof(colour) == "Color3" then rgb(colour) else nil,
		})
	end
	return {
		centre = Vector3.new(folder:GetAttribute("CentreX") :: number, 0, folder:GetAttribute("CentreZ") :: number),
		apothem = folder:GetAttribute("Apothem") :: number,
		sides = folder:GetAttribute("Sides") :: number,
		restY = folder:GetAttribute("RestY") :: number,
		bands = bands,
		plotCount = folder:GetAttribute("PlotCount") :: number,
	}
end

-- The world info, waiting up to `timeout` seconds (default 60) for the server to publish it.
function WorldInfo.get(timeout: number?): Info?
	if cached then
		return cached
	end
	local folder = ReplicatedStorage:WaitForChild(FOLDER, timeout or 60)
	if not folder then
		return nil
	end
	local deadline = os.clock() + (timeout or 60)
	while folder:GetAttribute("Ready") ~= true and os.clock() < deadline do
		task.wait(0.1)
	end
	if folder:GetAttribute("Ready") ~= true then
		return nil
	end
	cached = read(folder)
	return cached
end

-- The dig rows (one per configured biome). Errors if the world has not been published yet.
function WorldInfo.rows(): { BiomeBands.Row }
	if cachedRows then
		return cachedRows
	end
	local info = WorldInfo.get()
	assert(info, "WorldInfo: the world was never published")
	cachedRows = BiomeBands.rows(GameConfig.Biomes, info.bands, info.restY)
	return cachedRows :: { BiomeBands.Row }
end

-- World Y of a depth (studs below the resting floor).
function WorldInfo.y(depth: number): number
	local info = WorldInfo.get() :: Info
	return info.restY - depth
end

-- Metres shown for a depth in studs.
function WorldInfo.metres(depth: number): number
	return depth * GameConfig.Depth.metresPerStud
end

return WorldInfo
