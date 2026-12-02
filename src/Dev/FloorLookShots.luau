--!strict
-- Dig for Animals: FloorLookShots (Studio-only dev tool, Edit mode; not in the published place)
-- Install: ServerStorage/Dev/FloorLookShots (ModuleScript), from test.project.json
--
-- Poses the dig view of the floor looks test (GameConfig.FloorLooks, 2026-12-02) for captures that compare with the
-- world chat's CP3a pictures: the same player camera (its Shots.pose "centre": the default Roblox camera behind a
-- standing character, a level look), the same floors (top, middle, bottom of a band: its Shots.floors), facing south
-- toward each biome's lead (angle 180, its "_S" views), its biome ambience (AmbienceTools.apply) and its phone size
-- (Studio's device simulator, iPhone 7, 667 x 375). It reads the world's generator modules in ServerStorage.WorldGen
-- and changes nothing of the world; everything it builds sits in Workspace._FloorLookShots and goes with clear().
--   require(game.ServerStorage.Dev.FloorLookShots).setup("V1", 1, "top", false)   -- then screen_capture
--   require(game.ServerStorage.Dev.FloorLookShots).clear()
-- Status: run in Studio 2026-12-02 (48 captures, desktop and phone, biomes 1 and 4). levelShot: the levels and ground test.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local FloorLookShots = {}

FloorLookShots.LEVELS = { "top", "middle", "bottom" }
FloorLookShots.ANGLE = 180 -- south: toward each biome's lead (the reveal and CP3a's "_S" views face it)
FloorLookShots.PHONE = "iphone_7" -- the world's phone preset: 667 x 375
FloorLookShots.FOLDER = "_FloorLookShots"

local phoneOn = false

local function gen(name: string): any
	local folder = ServerStorage:FindFirstChild("WorldGen")
	assert(folder, "ServerStorage.WorldGen is missing: run this in the dev copy of the world place")
	return require(folder:WaitForChild(name)) :: any
end

local function simulator(on: boolean)
	if phoneOn == on then
		return
	end
	local svc = game:GetService("StudioDeviceSimulatorService") :: any
	if on then
		svc:SetDeviceAsync(FloorLookShots.PHONE)
		svc:SetOrientationAsync(Enum.ScreenOrientation.LandscapeRight) -- after the device (the world's order)
	else
		svc:StopSimulationAsync()
	end
	phoneOn = on
	task.wait(1)
end

local function folder(): Folder
	local existing = workspace:FindFirstChild(FloorLookShots.FOLDER)
	if existing and existing:IsA("Folder") then
		return existing
	end
	local made = Instance.new("Folder")
	made.Name = FloorLookShots.FOLDER
	made.Parent = workspace
	return made
end

-- The biome's dig colour, from its DigVolume marker (what today's floor, V0, is painted).
local function digColour(index: number): Color3
	for _, marker in CollectionService:GetTagged("DigVolume") do
		if marker:IsA("BasePart") and marker:GetAttribute("Biome") == index then
			return marker.Color
		end
	end
	return Color3.fromRGB(150, 150, 150)
end

-- An R15 stand-in for the player, standing at `feet` (the world's dummy colours).
local function dummy(parent: Instance, feet: CFrame)
	local made = Players:CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
	made.Name = "Player"
	for _, d in made:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanQuery = false
			local name = d.Name
			d.Color = if string.find(name, "Leg") or string.find(name, "Foot") then Color3.fromRGB(40, 127, 71)
				elseif string.find(name, "Torso") then Color3.fromRGB(13, 105, 172)
				else Color3.fromRGB(255, 204, 153)
		end
	end
	made.Parent = parent
	made:PivotTo(feet)
	local box, size = made:GetBoundingBox()
	made:PivotTo(feet * CFrame.new(0, feet.Position.Y - (box.Position.Y - size.Y / 2), 0))
end

-- Builds look `look` at biome `index`'s floor `level`, stands the player on it, sets the biome's ambience and the
-- screen size, and parks the camera. Returns a short description of the shot.
function FloorLookShots.setup(look: string, index: number, level: string, phone: boolean, FloorLooks: any?): string
	local cfg = gen("WorldConfig")
	local Shots = gen("Shots")
	local Tools = gen("AmbienceTools")
	local Ambience = gen("BiomeAmbience")
	local Looks = FloorLooks or require(ReplicatedStorage:WaitForChild("Game"):WaitForChild("FloorLooks")) :: any
	simulator(phone)
	Tools.apply(Ambience.order[index + 1])
	local root = folder()
	root:ClearAllChildren()
	local y = Shots.floors(cfg, index)[level]
	assert(y, `no floor "{level}"`)
	local o: Vector3 = cfg.ORIGIN
	local pit = { centre = Vector3.new(o.X, 0, o.Z), apothem = cfg.PIT_RADIUS, sides = cfg.PIT_SIDES }
	local model = Looks.build(root, pit, look, o.Y + y, digColour(index))
	Looks.fitShade(model, pit, workspace:WaitForChild("World"), true)
	local a = math.rad(FloorLookShots.ANGLE)
	local forward = Vector3.new(math.sin(a), 0, -math.cos(a))
	local feet = o + Vector3.new(0, y, 0)
	dummy(root, CFrame.lookAt(feet, feet + forward))
	Shots.park(Shots.pose(cfg, "centre", index, level, FloorLookShots.ANGLE))
	return string.format("%s biome %d %s %s floor y %g", look, index, level, if phone then "phone" else "desktop", y)
end

-- The levels and the ground to the walls (2026-12-02; GameConfig.Levels, Shared/GroundFill). Builds the ground look (V4)
-- on biome `index`'s level `level` floor (its line, where digging stops while it is the deepest open level), with or
-- without the ground out to the walls (and the cap), a stand-in player at the pit's middle, the biome's ambience and the
-- screen size, and parks the camera: "player" (12 studs behind the head, a level look south toward the biome's lead)
-- or "drop" (the drop's camera at the stop: 9 up and 13 north of the shovel, looking down at it). Returns a short
-- description and the world parts that pass up through the ground (they may look cut through).
--   require(game.ServerStorage.Dev.FloorLookShots).levelShot(4, 2, "player", true, true)
-- `mods` (optional): fresh copies { FloorLooks, GroundFill, LevelMath, GameConfig } (Edit mode keeps old module copies).
function FloorLookShots.levelShot(index: number, level: number, view: string, fill: boolean, phone: boolean, mods: any?): (string, { any })
	local Tools = gen("AmbienceTools")
	local Ambience = gen("BiomeAmbience")
	local Game = ReplicatedStorage:WaitForChild("Game")
	local m = mods or {}
	local Looks = m.FloorLooks or require(Game:WaitForChild("FloorLooks")) :: any
	local GroundFill = m.GroundFill or require(Game:WaitForChild("GroundFill")) :: any
	local LevelMath = m.LevelMath or require(Game:WaitForChild("Pure"):WaitForChild("LevelMath")) :: any
	local GameConfig = m.GameConfig or require(Game:WaitForChild("GameConfig")) :: any
	local Fixture = require(game:GetService("ServerScriptService"):WaitForChild("GameTests"):WaitForChild("WorldFixture")) :: any
	simulator(phone)
	Tools.apply(Ambience.order[index + 1])
	local root = folder()
	root:ClearAllChildren()
	local rows = Fixture.rows()
	local row = rows[index]
	local depth = LevelMath.bounds(row, GameConfig.Levels.count)[level].to
	local y = Fixture.restY - depth
	local cfg = gen("WorldConfig")
	local o: Vector3 = cfg.ORIGIN
	local pit = { centre = Vector3.new(o.X, 0, o.Z), apothem = cfg.PIT_RADIUS, sides = cfg.PIT_SIDES }
	local colour = digColour(index)
	Looks.build(root, pit, "V4", y, colour)
	local crossing = {}
	if fill then
		local f = GroundFill.build(root, pit, workspace:WaitForChild("World"), y, Looks.ground(colour))
		GroundFill.cap(root, pit, Fixture.restY - rows[#rows].to)
		crossing = GroundFill.crossing(f)
	end
	local feet = Vector3.new(o.X, y, o.Z)
	local south = Vector3.new(0, 0, 1)
	dummy(root, CFrame.lookAt(feet, feet + south))
	local camera = workspace.CurrentCamera
	camera.CameraType = Enum.CameraType.Scriptable
	camera.FieldOfView = 70
	if view == "drop" then
		camera.CFrame = CFrame.lookAt(feet + Vector3.new(0, 9, -13), feet + Vector3.new(0, 1, 0))
	else
		local head = feet + Vector3.new(0, 5, 0)
		camera.CFrame = CFrame.lookAt(head - south * 12 + Vector3.new(0, 1.5, 0), head + south * 20 - Vector3.new(0, 2, 0))
	end
	return string.format("%s level %s, %s view, ground %s, floor y %.1f (%.1f m)", row.name, LevelMath.roman(level), view, if fill then "on" else "off", y, depth * GameConfig.Depth.metresPerStud), crossing
end

-- Removes the shot set-up, the phone size and the biome ambience (back to the surface's).
function FloorLookShots.clear()
	local existing = workspace:FindFirstChild(FloorLookShots.FOLDER)
	if existing then
		existing:Destroy()
	end
	simulator(false)
	local Tools = gen("AmbienceTools")
	local Ambience = gen("BiomeAmbience")
	Tools.apply(Ambience.order[1])
	local camera = workspace.CurrentCamera
	camera.CameraType = Enum.CameraType.Fixed
end

return FloorLookShots
