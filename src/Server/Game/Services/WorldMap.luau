--!strict
-- Dig for Animals: WorldMap
-- Install: ServerScriptService/Game/Services/WorldMap (ModuleScript)
--
-- Reads the world the world chat builds (Workspace.World, art/world/gen) once at server start, and gives every other
-- service what it needs from it (S1 of the game scripting plan, 2026-12-02). It replaces the old server-built greybox
-- cliff (GreyboxMap, VoxelDress, WorldDress): the game no longer builds a map, it reads one.
-- What it reads (the world chat's contract, confirmed 2026-12-02):
--   * DigVolume markers (tag): Biome (0 = the surface section), BiomeName, Top, Bottom, Radius, Sides. The surface
--     marker's Top is the resting floor's top; its X and Z are the pit's axis.
--   * ReplicatedStorage.WorldReveal.BiomeRevealData, if present: each biome's ceiling (where its reveal is due).
--   * World.Surface.Plots: Plot1..N models with a Plot attribute; parts tagged PlotSpawn and PlotOwnerSign inside, and
--     the paddock ground named Grass (S2: the plot's frame, published as attributes Frame on the plot and PlotFrame<i>
--     on ReplicatedStorage; a PlotBoulder pad is made at GameConfig.Plot.boulderAt when the plot has none).
--   * The world's own floor under the deepest built biome, if built (tag BottomCap, attributes PitFloor and Top; the world
--     chat, 2026-12-02): its Top goes to the ReplicatedStorage attribute WorldBottomCap, so clients drop their stand-in
--     cap (GroundFill.cap) without needing the model streamed in. Reviewed, not run in Play (built into the dev place).
-- What it makes: ReplicatedStorage.WorldInfo (Shared/WorldInfo.publish) and the resting floor, the "full pit" 8 studs
-- under the rim (Workspace.GameWorld.RestFloor), the floor everyone not diving stands on. It is game geometry, so the
-- game builds it; clients make it glass for themselves while their own floor is below it (FloorController).
-- Status: run in Studio 2026-12-02 (S1 play test in build/DigForAnimalsDev-World.rbxl, play solo: 4 biomes and 6 plots read, the resting floor built at -8, the MaxPlayers warning shown).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local GameShared = ReplicatedStorage:WaitForChild("Game")
local GameConfig = require(GameShared:WaitForChild("GameConfig")) :: any
local WorldInfo = require(GameShared:WaitForChild("WorldInfo"))
local PitGeometry = require(GameShared:WaitForChild("PitGeometry"))
local BiomeBands = require(GameShared:WaitForChild("Pure"):WaitForChild("BiomeBands"))

export type Plot = {
	index: number,
	model: Model,
	spawn: CFrame, -- on the spawn pad, facing the pit
	sign: TextLabel?, -- the owner sign's text
	smash: Vector3?, -- the Boulder Smash site (the PlotBoulder marker; S2 makes one at Plot.boulderAt when missing)
	frame: CFrame, -- the plot's own frame (S2): on the paddock's ground at its centre, -Z towards the pit
}

local WorldMap = {}

local info: WorldInfo.Info? = nil
local pit: PitGeometry.Pit? = nil
local plots: { Plot } = {}

local function rgb(c: Color3): { number }
	return { math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5) }
end

local function number(part: Instance, name: string): number
	local value = part:GetAttribute(name)
	assert(type(value) == "number", `WorldMap: {part:GetFullName()} has no number attribute {name}`)
	return value
end

-- The reveal ceilings from the world's reveal data, by biome index (empty when the world has none).
local function ceilings(): { [number]: number }
	local out: { [number]: number } = {}
	local folder = ReplicatedStorage:FindFirstChild("WorldReveal")
	local module = folder and folder:FindFirstChild("BiomeRevealData")
	if module and module:IsA("ModuleScript") then
		local ok, data = pcall(require, module)
		if ok and type(data) == "table" and type((data :: any).biomes) == "table" then
			for _, entry in (data :: any).biomes do
				if type(entry.index) == "number" and type(entry.ceilingY) == "number" then
					out[entry.index] = entry.ceilingY
				end
			end
		else
			warn("[WorldMap] WorldReveal.BiomeRevealData could not be read; reveals start at each band's top")
		end
	end
	return out
end

local function readBands(): (WorldInfo.Info, BasePart)
	local surface: BasePart? = nil
	local bands: { BiomeBands.Band } = {}
	local tops = ceilings()
	for _, marker in CollectionService:GetTagged("DigVolume") do
		if marker:IsA("BasePart") and marker:IsDescendantOf(Workspace) then
			local index = number(marker, "Biome")
			if index == 0 then
				assert(surface == nil, "WorldMap: two surface DigVolume markers")
				surface = marker
			else
				table.insert(bands, {
					index = index,
					name = tostring(marker:GetAttribute("BiomeName") or `Biome {index}`),
					top = number(marker, "Top"),
					bottom = number(marker, "Bottom"),
					ceiling = tops[index],
					color = rgb(marker.Color),
				})
			end
		end
	end
	assert(surface, "WorldMap: the world has no surface DigVolume marker (Biome = 0): is Workspace.World in this place?")
	local s = surface :: BasePart
	table.sort(bands, function(a, b)
		return a.index < b.index
	end)
	local result: WorldInfo.Info = {
		centre = Vector3.new(s.Position.X, 0, s.Position.Z),
		apothem = number(s, "Radius"),
		sides = number(s, "Sides"),
		restY = number(s, "Top"),
		bands = bands,
		plotCount = 0, -- set once the plots are read
	}
	BiomeBands.validate(bands, result.restY, #GameConfig.Biomes)
	return result, s
end

local function tagged(model: Instance, tag: string): BasePart?
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and CollectionService:HasTag(d, tag) then
			return d
		end
	end
	return nil
end

local function readPlots(centre: Vector3)
	local world = Workspace:FindFirstChild("World")
	local surface = world and world:FindFirstChild("Surface")
	local folder = surface and surface:FindFirstChild("Plots")
	assert(folder, "WorldMap: Workspace.World.Surface.Plots is missing")
	for _, model in folder:GetChildren() do
		local index = model:GetAttribute("Plot")
		if model:IsA("Model") and type(index) == "number" then
			local pad = tagged(model, "PlotSpawn")
			assert(pad, `WorldMap: {model.Name} has no PlotSpawn`)
			local at = pad.Position + Vector3.new(0, pad.Size.Y / 2 + 3, 0)
			local toPit = Vector3.new(centre.X - at.X, 0, centre.Z - at.Z)
			local spawn = CFrame.lookAt(at, at + (if toPit.Magnitude > 1e-3 then toPit.Unit else Vector3.new(0, 0, -1)))
			local signPart = tagged(model, "PlotOwnerSign")
			local gui = signPart and signPart:FindFirstChild("Sign_Front")
			local label = gui and gui:FindFirstChild("Label")
			-- S2: the plot's frame, from its paddock ground (the part named Grass) facing the pit. GameConfig.Plot's
			-- positions are in this frame. Published as the plot's Frame attribute and as ReplicatedStorage's
			-- PlotFrame<i> (clients have every frame from the start, wherever the world has streamed in).
			local ground = model:FindFirstChild("Grass")
			assert(ground and ground:IsA("BasePart"), `WorldMap: {model.Name} has no Grass part (the paddock ground)`)
			local top = ground.Position + Vector3.new(0, ground.Size.Y / 2, 0)
			local frame = CFrame.lookAt(top, Vector3.new(centre.X, top.Y, centre.Z))
			model:SetAttribute("Frame", frame)
			ReplicatedStorage:SetAttribute(`PlotFrame{index}`, frame) -- never streamed out, unlike the world's models
			local boulder = tagged(model, "PlotBoulder")
			if not boulder then
				-- Decision 7a: a boulder in each plot's front corner by the gate. The world has no PlotBoulder marker,
				-- so the game makes one at GameConfig.Plot.boulderAt (a runtime part; the world files are not changed).
				local at = GameConfig.Plot.boulderAt
				local pad = Instance.new("Part")
				pad.Name = "SmashPad"
				pad.Anchored = true
				pad.CanCollide = false
				pad.CanQuery = false
				pad.CanTouch = false
				pad.Transparency = 1
				pad.Size = Vector3.new(6, 0.2, 6)
				pad.CFrame = frame * CFrame.new(at[1], at[3] or 0.1, at[2]) -- the boulder sits on the pad's centre
				pad.Parent = model
				CollectionService:AddTag(pad, "PlotBoulder")
				boulder = pad
			end
			table.insert(plots, {
				index = index,
				model = model,
				spawn = spawn,
				sign = if label and label:IsA("TextLabel") then label else nil,
				smash = if boulder then boulder.Position else nil,
				frame = frame,
			})
		end
	end
	table.sort(plots, function(a, b)
		return a.index < b.index
	end)
	for i, plot in plots do
		assert(plot.index == i, `WorldMap: the plots are not numbered 1..{#plots} (found Plot {plot.index} at {i})`)
	end
	assert(#plots >= 1, "WorldMap: the world has no plots")
	if Players.MaxPlayers > #plots then
		warn(`[WorldMap] the server holds {Players.MaxPlayers} players but the world has {#plots} plots: set MaxPlayers to {#plots} in the game settings`)
	end
end

local function buildRestFloor(current: WorldInfo.Info)
	local folder = Instance.new("Folder")
	folder.Name = "GameWorld"
	folder.Parent = Workspace
	local P = GameConfig.Pit
	-- dirt brown when FloorLooks.restDirt is on (2026-12-18); FloorBreak copies this colour, so the crack starts in dirt
	local colour = if GameConfig.FloorLooks.restDirt
		then GameConfig.FloorLooks.dirt
		else current.bands[1] and current.bands[1].color or { 150, 150, 150 }
	local model = PitGeometry.floor(folder, pit :: PitGeometry.Pit, "RestFloor", current.restY, P.restThickness, {
		color = Color3.fromRGB(colour[1], colour[2], colour[3]),
		collide = true,
	}, P.floorInset, P.edgeRing)
	-- Every client needs it from the first frame (it is what a new player lands on in the pit), and it is small.
	model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
end

function WorldMap.Init()
	assert(info == nil, "WorldMap.Init called twice")
	local current = readBands()
	info = current
	pit = { centre = current.centre, apothem = current.apothem, sides = current.sides }
	local deepest = current.bands[#GameConfig.Biomes].bottom
	if Workspace.FallenPartsDestroyHeight > deepest - 50 then
		warn(`[WorldMap] Workspace.FallenPartsDestroyHeight is {Workspace.FallenPartsDestroyHeight}, but biome {#GameConfig.Biomes}'s floor is at {deepest}: set it to -2500 in Studio (scripts cannot)`)
	end
	readPlots(current.centre)
	current.plotCount = #plots
	for _, cap in CollectionService:GetTagged("BottomCap") do
		local top = cap:GetAttribute("Top")
		if cap:IsDescendantOf(Workspace) and cap:GetAttribute("PitFloor") == true and type(top) == "number" then
			ReplicatedStorage:SetAttribute("WorldBottomCap", top)
		end
	end
	WorldInfo.publish(current)
	buildRestFloor(current)
	print(`[WorldMap] {#current.bands} biomes, {#plots} plots, resting floor at {current.restY}`)
end

function WorldMap.Info(): WorldInfo.Info
	assert(info, "WorldMap.Init has not run")
	return info :: WorldInfo.Info
end

function WorldMap.Pit(): PitGeometry.Pit
	assert(pit, "WorldMap.Init has not run")
	return pit :: PitGeometry.Pit
end

function WorldMap.Plots(): { Plot }
	return plots
end

-- The living character's root, or nil.
local function rootOf(player: Player): BasePart?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not root:IsA("BasePart") or not humanoid or humanoid.Health <= 0 then
		return nil
	end
	return root
end

-- True when the SERVER sees the player's character in the pit, on or just above the resting floor: where a dive
-- starts (Pit.startHeight, startBelow, edgeMargin).
function WorldMap.InPit(player: Player): boolean
	local root = rootOf(player)
	if not root or not info then
		return false
	end
	local P = GameConfig.Pit
	local y = root.Position.Y
	local rest = (info :: WorldInfo.Info).restY
	return y >= rest - P.startBelow and y <= rest + P.startHeight and PitGeometry.inside(pit :: PitGeometry.Pit, root.Position, P.edgeMargin)
end

-- Where a floor at `depth` puts a character standing at the middle of the pit (for streaming requests).
function WorldMap.PointAt(depth: number): Vector3
	local current = WorldMap.Info()
	return Vector3.new(current.centre.X, current.restY - depth + 3, current.centre.Z)
end

return WorldMap
