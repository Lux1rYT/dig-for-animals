--!strict
-- DropShots: edit-time captures of a biome as Shovel Drop shows it (world session, 2026-12-05). Not part of the game.
-- Mirrors the game's camera (DropController.fallPose and landPose, read 2026-12-02; numbers from GameConfig.Drop:
-- camera 10 above the shovel, 14 north of the axis in open air, looking at 4 under the shovel and 0.3 x the offset
-- south; at the stop the animal stands 3.2 north of the shovel and the camera max(12, 2.4 x size) north of it,
-- 4 + 0.3 x size up, looking at the animal's middle; field of view 70).
-- Since 2026-12-05 the stop pose has the game's tilt (GameConfig.Drop.camera.landTilt 15, DropController landPose, as
-- the game-code chat sent it): the camera swings down round the aim by landTilt (the aim stays the animal's middle),
-- then never comes nearer the ground than 1.5 over the feet. For a 4-stud animal: about 2 over the ground, 12.4 back,
-- looking level. stopPose's `tilt` 0 gives the old pose.
-- Since 2026-12-05 (later, Max: "Yes, try both", in the game-code chat's dev place) the camera then moves landSide 5
-- studs along world +X (the camera looks +Z, so +X is its left, away from the depth bar) and still looks at the aim:
-- the patch the animal hides moves off angle 180. stopPose's `side` 0 gives the unshifted pose. The same trial set
-- GameConfig.Drop.reach.intoStuds 20: the shallowest stop of every level is 20 under its top (level I: +100 under the
-- +120 ceiling); stop depths are passed in, so nothing here changes for it.
-- For the ground at the stop depth it uses the game's own shared modules, installed for the run under
-- ReplicatedStorage.Game (GameConfig, PitGeometry, FloorLooks, GroundFill, fetched from the game's src/Shared over a
-- local file server; DropShots.install). Stand-ins built per scene, all in Workspace.DropStandIn (outside
-- Workspace.World, so the game's ground rays and the world checks never see them):
--   * the landing: a disc in FloorLooks.ground(the biome's dig colour), 4 thick, as DropController.buildLanding (A);
--   * GroundFill.build at the stop height, against Workspace.World, as the game draws it;
--   * the broken crust at the band's top: a 24-sided ring from the 4.5-stud shaft out to the pit's wall, 8 thick, in
--     FloorLooks.ground(the biome above), as DropController.breakCrust (without the lining bands and chunks);
--   * an animal stand-in: a plain box `size` studs tall, centred where the game puts the animal.
-- The DropHud is not drawn: captures carry its zones as an overlay drawn afterwards (top band, right fifth).
-- Status: ran 2026-12-05 (biome 5 captures, the tilt included); landSide: reviewed, not run (2026-12-05).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")

local Palette = require(script.Parent.BiomePalette) :: any

local DropShots = {}

DropShots.CAM = { above = 10, lateral = 14, landDistance = 12, landHeight = 4, animalSide = 3.2, look = 4, lookSouth = 0.3, landTilt = 15, floorClear = 1.5, landSide = 5 }
DropShots.CRUST = { holeApothem = 4.5, thickness = 8 }
DropShots.SHARED_URL = "http://127.0.0.1:34998/" -- the game's src/Shared, served read-only for the run
DropShots.SHARED = { "GameConfig", "PitGeometry", "FloorLooks", "GroundFill" }
DropShots.ANIMAL_COLOR = Color3.fromRGB(214, 112, 46) -- the schematic's orange stand-in

-- Installs the game's shared modules under ReplicatedStorage.Game (only those missing). HttpEnabled is put back.
function DropShots.install(): string
	local game_ = ReplicatedStorage:FindFirstChild("Game")
	if not game_ then
		game_ = Instance.new("Folder")
		game_.Name = "Game"
		game_:SetAttribute("DropShotsStandIn", true) -- made by DropShots for captures; remove with DropShots.uninstall
		game_.Parent = ReplicatedStorage
	end
	local was = HttpService.HttpEnabled
	HttpService.HttpEnabled = true
	local got = {}
	for _, name in DropShots.SHARED do
		if not game_:FindFirstChild(name) then
			local ok, src = pcall(HttpService.GetAsync, HttpService, DropShots.SHARED_URL .. name .. ".luau?t=" .. os.clock())
			assert(ok, `DropShots.install: {name}: {tostring(src)}`)
			local m = Instance.new("ModuleScript")
			m.Name = name
			m.Source = src
			m.Parent = game_
			table.insert(got, name)
		end
	end
	HttpService.HttpEnabled = was
	return "installed: " .. (if #got > 0 then table.concat(got, ", ") else "nothing new")
end

function DropShots.uninstall(): string
	local game_ = ReplicatedStorage:FindFirstChild("Game")
	if game_ and game_:GetAttribute("DropShotsStandIn") == true then
		game_:Destroy()
	end
	DropShots.clear()
	return "removed"
end

local function bandBottom(cfg: any, index: number): number
	return cfg.ORIGIN.Y - cfg.SURFACE_THICKNESS - index * cfg.BIOME_HEIGHT
end

-- The fall camera with the shovel at `shovelRel` studs above band `index`'s bottom, at a lateral offset (default the
-- open-air 14; 0 inside a crust's shaft).
function DropShots.fallPose(cfg: any, index: number, shovelRel: number, lateral: number?): (Vector3, Vector3)
	local o, C = cfg.ORIGIN, DropShots.CAM
	local y = bandBottom(cfg, index) + shovelRel
	local lat = if lateral ~= nil then lateral else C.lateral
	return Vector3.new(o.X, y + C.above, o.Z - lat), Vector3.new(o.X, y - C.look, o.Z + lat * C.lookSouth)
end

-- The stop camera with the shovel's tip at `stopRel` studs above band `index`'s bottom and an animal `size` studs
-- (the game's r = max(size, 2)); `tilt` in degrees, default CAM.landTilt (0: the pose before 2026-12-05); `side` in
-- studs along world +X, default CAM.landSide (0: no shift).
function DropShots.stopPose(cfg: any, index: number, stopRel: number, size: number, tilt: number?, side: number?): (Vector3, Vector3)
	local o, C = cfg.ORIGIN, DropShots.CAM
	local r = math.max(size, 2)
	local feet = Vector3.new(o.X, bandBottom(cfg, index) + stopRel, o.Z - C.animalSide)
	local distance = math.max(C.landDistance, r * 2.4)
	local position = feet + Vector3.new(0, C.landHeight + r * 0.3, -distance)
	local aim = feet + Vector3.new(0, r * 0.5, 0)
	local offset = position - aim
	local radius = offset.Magnitude
	local elevation = math.asin(offset.Y / radius) - math.rad(if tilt ~= nil then tilt else C.landTilt)
	position = aim + Vector3.new(0, math.sin(elevation) * radius, -math.cos(elevation) * radius)
	position = Vector3.new(position.X, math.max(position.Y, feet.Y + C.floorClear), position.Z)
	position += Vector3.new(if side ~= nil then side else C.landSide, 0, 0) -- after the floor clamp, as the game does
	return position, aim
end

function DropShots.clear()
	local f = Workspace:FindFirstChild("DropStandIn")
	if f then
		f:Destroy()
	end
end

local function box(parent: Instance, name: string, size: Vector3, cf: CFrame, colour: Color3, shape: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then
		p.Shape = shape
	end
	p.Size = size
	p.CFrame = cf
	p.Color = colour
	p.Parent = parent
	return p
end

-- One scene: the landing and the ground at `stopRel` (nil: no ground, as on a pass), the broken crust at the band's
-- top, and the animal stand-in when `size` is given. Returns a line for the log.
function DropShots.scene(cfg: any, index: number, stopRel: number?, size: number?): string
	DropShots.clear()
	local folder = Instance.new("Folder")
	folder.Name = "DropStandIn"
	folder.Parent = Workspace
	local GameShared = ReplicatedStorage:WaitForChild("Game")
	local FloorLooks = require(GameShared:WaitForChild("FloorLooks")) :: any
	local GroundFill = require(GameShared:WaitForChild("GroundFill")) :: any
	local o = cfg.ORIGIN
	local pit = { centre = o, apothem = cfg.PIT_RADIUS, sides = cfg.PIT_SIDES }
	local here = Palette[index]
	local above = Palette[index - 1] or here
	local radius = cfg.PIT_RADIUS / math.cos(math.pi / cfg.PIT_SIDES)
	local lines = {}
	if stopRel then
		local y = bandBottom(cfg, index) + stopRel
		local ground = FloorLooks.ground(here.digBase)
		box(folder, "Landing", Vector3.new(4, radius * 2, radius * 2), CFrame.new(o.X, y - 2, o.Z) * CFrame.Angles(0, 0, math.rad(90)), ground, Enum.PartType.Cylinder)
		local fill = GroundFill.build(folder, pit, Workspace:FindFirstChild("World"), y, ground)
		table.insert(lines, string.format("ground at %.1f (%d boxes)", y, #fill.boxes))
		if size then
			local feet = Vector3.new(o.X, y, o.Z - DropShots.CAM.animalSide)
			box(folder, "Animal", Vector3.new(size * 0.7, size, size * 0.9), CFrame.new(feet + Vector3.new(0, size / 2, 0)), DropShots.ANIMAL_COLOR)
		end
	end
	-- the broken crust at the band's top
	local top = bandBottom(cfg, index) + cfg.BIOME_HEIGHT
	local C = DropShots.CRUST
	local crust = FloorLooks.ground(above.digBase)
	local A, r = cfg.PIT_RADIUS, C.holeApothem
	local width = 2 * A * math.tan(math.pi / cfg.PIT_SIDES) + 0.1
	for i = 0, cfg.PIT_SIDES - 1 do
		local a = math.rad(i * 360 / cfg.PIT_SIDES)
		local dir = Vector3.new(math.sin(a), 0, -math.cos(a))
		local tangent = Vector3.new(math.cos(a), 0, math.sin(a))
		local middle = o + dir * ((A + r) / 2)
		box(folder, `Crust{i}`, Vector3.new(width, C.thickness, A - r), CFrame.fromMatrix(Vector3.new(middle.X, top - C.thickness / 2, middle.Z), tangent, Vector3.yAxis), crust)
	end
	table.insert(lines, string.format("crust %.1f to %.1f", top - C.thickness, top))
	return table.concat(lines, "; ")
end

return DropShots
