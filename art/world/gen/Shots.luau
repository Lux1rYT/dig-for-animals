--!strict
-- The fixed camera shots of art/world/shots.json as code (WORLD_BRIEF section 14), so every checkpoint uses the same
-- angles. Edit time only. Shots.pose(cfg, name, ...) returns the camera's CFrame; Shots.park places the Edit camera
-- there (type Scriptable: after the device simulator has run, Studio turns a camera of type Fixed) and waits a
-- moment, because the first capture of a new area can come back dark and without sign text. Shots.floor moves the
-- test dig floor (World._Test.TestFloor) to a depth and gives it the dig colour of the biome at that depth.
-- The numbers in PARAMS are the shot list's own (camera offsets), not world dimensions.
-- Status: run in Studio 2026-11-30 (Phase 2); Shots.floor with finer squares and the edge ring run 2026-12-01.

local Kit = require(script.Parent.Kit)
local Art = require(script.Parent.Art)
local Palette = require(script.Parent.BiomePalette) :: any

local Shots = {}

Shots.PARAMS = {
	headHeight = 4.5, -- eye of a standing R15 character above its feet
	cameraBack = 12.07, -- the default Roblox camera: this far behind the head ...
	cameraUp = 3.24, -- ... and this far above it (12.5 studs away, 15 degrees above)
	lookAhead = 40, -- a level look: at a point this far ahead of the head
	raisedUp = 28, -- a raised look: the same point lifted this much (about 35 degrees up)
	closeUp = 8, -- the close-up: this far from the pit wall
	rimLean = 6, -- the rim-down view: the eye this far in over the pit's edge (a player leaning over) ...
	rimLeanUp = 3.5, -- ... and this far above head height
	topBelowCeiling = 16, -- the "top" floor of a band is this far under its ceiling
	bottomAbove = 4, -- the "bottom" floor is this far above the band's bottom
	landingBack = 1, -- the landing view: a character at the deck's back rail ...
	landingDown = 40, -- ... the look lowered this much at lookAhead (about 45 degrees: over the rail and down at what
	-- lies below the deck; at 30 degrees the deck and the rail filled the frame) ...
	landingCameraBack = 4, -- ... and the camera this far behind the head: at the default 12 it stood in the elevator
	-- rail's notch, 1 stud from the yellow rack, which filled the frame (first landing captures, 2026-12-01)
	parkSeconds = 1.2,
	fieldOfView = 70,
}

-- The three test-floor heights of a biome band: top, middle, bottom (relative to ORIGIN).
function Shots.floors(cfg: any, index: number): { [string]: number }
	local P = Shots.PARAMS
	local top = -cfg.SURFACE_THICKNESS - (index - 1) * cfg.BIOME_HEIGHT
	local ceiling = top - cfg.TRANSITION_HEIGHT
	local bottom = top - cfg.BIOME_HEIGHT
	return {
		top = ceiling - P.topBelowCeiling,
		middle = math.round((ceiling + bottom) / 2 / cfg.CELL) * cfg.CELL,
		bottom = bottom + P.bottomAbove,
	}
end

-- Moves the test dig floor so its top is at `y`, in the dig colour of the biome at that depth, with the dig floor's
-- finer squares (Tile.digSquare, Max's CP2 decision 2) on the world's grid, so each 4-stud dig cell holds 2 x 2 of
-- them. The disc is round and the pit wall has 24 sides: a ring just under the disc's top (TestFloorEdge) fills the
-- corners between them, which showed as crescent gaps at CP2.
function Shots.floor(cfg: any, y: number): Part
	local world = workspace:FindFirstChild("World")
	assert(world, "Workspace.World is missing")
	local test = world:FindFirstChild("_Test")
	assert(test, "Workspace.World._Test is missing")
	for _, name in { "TestFloor", "TestFloorEdge" } do
		local old = test:FindFirstChild(name)
		if old then
			old:Destroy()
		end
	end
	local H = cfg.HubParts
	local index = math.clamp(math.floor((-cfg.SURFACE_THICKNESS - y) / cfg.BIOME_HEIGHT) + 1, 1, #Palette)
	local p = Palette[index]
	local look = { color = p.digBase, collide = true }
	local radius = cfg.PIT_RADIUS - H.digFloorInset
	local disc = Kit.cylinder(test, cfg, "TestFloor", radius, y, H.digFloorThickness, look)
	disc:SetAttribute("TestOnly", true)
	disc:SetAttribute("Note", "The movable dig floor for views and walks (WORLD_BRIEF 14). Test only.")
	-- the biome's own tile strength (the strong tile made Blossom Valley's floor the loudest thing in view; CP2 review)
	local period = cfg.Tile.digSquare * 2
	local offset = (-radius) % period -- the face's pattern starts at the disc's edge; this puts the squares on the grid
	Art.tile(cfg, disc, if disc.CFrame.XVector.Y > 0 then "Right" else "Left", p.tile == "strong", period, offset, offset, period)
	local edge = Kit.folder(test, "TestFloorEdge")
	edge:SetAttribute("TestOnly", true)
	local sink = 0.05 -- under the disc, so the two never fight where they overlap
	Kit.ringSolid(edge, cfg, "Edge", radius - 1.5, cfg.PIT_RADIUS - 0.02, y - sink, H.digFloorThickness - sink, look)
	return disc
end

-- The default player camera for a character standing at `feet` and facing `forward` (a unit vector on the ground).
function Shots.player(feet: Vector3, forward: Vector3, raised: boolean?): CFrame
	local P = Shots.PARAMS
	local head = feet + Vector3.new(0, P.headHeight, 0)
	local camera = head - forward * P.cameraBack + Vector3.new(0, P.cameraUp, 0)
	local look = head + forward * P.lookAhead + Vector3.new(0, if raised then P.raisedUp else 0, 0)
	return CFrame.lookAt(camera, look)
end

-- Named shots. Biome shots take (index, level, forward angle); surface shots take none.
--   "centre"   the player camera at the pit centre on the floor of that level, level look
--   "raised"   the same with the raised look
--   "close"    eye height, closeUp studs from the pit wall at the given angle, looking at the wall
--   "up"       from the pit centre, eye height, looking straight up
--   "rimDown"  from the surface rim at the given angle, looking down into the pit at 60 degrees
--   "landing"  the player camera of a character on the biome's landing deck (north, where the elevator stops),
--              landingBack studs from the deck's back edge, facing `angle` (0: out at the north wall), looking down
--              (added 2026-12-01 for Phase 3: no shot showed where every player arrives)
function Shots.pose(cfg: any, name: string, index: number?, level: string?, angle: number?): CFrame
	local P = Shots.PARAMS
	local o: Vector3 = cfg.ORIGIN
	local a = angle or 0
	if name == "gate" then
		return CFrame.lookAt(o + Vector3.new(-67.5, 7.7, 117.0), o + Vector3.new(-41.5, 4.5, 71.9))
	elseif name == "rim" then
		return CFrame.lookAt(o + Vector3.new(-40.0, 7.7, 69.3), o + Vector3.new(-14.0, 4.5, 24.2))
	elseif name == "overview" then
		return CFrame.lookAt(o + Vector3.new(120, 250, 340), o + Vector3.new(0, 0, -10))
	elseif name == "plan" then
		return CFrame.lookAt(o + Vector3.new(0, 400, 1), o)
	elseif name == "thumbnail" then
		return CFrame.lookAt(o + Vector3.new(150, 90, 210), o + Vector3.new(0, 20, 0))
	end
	assert(index, "a biome shot needs the biome's index")
	local floors = Shots.floors(cfg, index)
	local y = floors[level or "middle"]
	local forward = Kit.dir(a)
	if name == "centre" or name == "raised" then
		return Shots.player(o + Vector3.new(0, y, 0), forward, name == "raised")
	elseif name == "close" then
		local eye = o + forward * (cfg.PIT_RADIUS - P.closeUp) + Vector3.new(0, y + P.headHeight, 0)
		return CFrame.lookAt(eye, eye + forward * P.closeUp)
	elseif name == "up" then
		local eye = o + Vector3.new(0, y + P.headHeight, 0)
		return CFrame.lookAt(eye, eye + Vector3.new(0, 100, 0), -forward)
	elseif name == "rimDown" then
		local eye = o + forward * (cfg.PIT_RADIUS - P.rimLean) + Vector3.new(0, P.headHeight + P.rimLeanUp, 0)
		return CFrame.lookAt(eye, eye - forward * 10 + Vector3.new(0, -10 * math.tan(math.rad(60)), 0))
	elseif name == "landing" then
		local Sh = cfg.Shared
		local deck = floors.top + P.topBelowCeiling - Sh.landingBelowCeiling -- the deck's top: its ceiling less landingBelowCeiling
		local at = o + Kit.dir(0) * (cfg.PIT_RADIUS + Sh.landingDepth - P.landingBack) + Vector3.new(0, deck, 0)
		local head = at + Vector3.new(0, P.headHeight, 0)
		local camera = head - forward * P.landingCameraBack + Vector3.new(0, P.cameraUp, 0)
		return CFrame.lookAt(camera, head + forward * P.lookAhead - Vector3.new(0, P.landingDown, 0))
	end
	error("Shots.pose: unknown shot '" .. name .. "'")
end

-- Places the Edit camera and waits; capture with screen_capture and no camera arguments afterwards.
function Shots.park(cf: CFrame, fieldOfView: number?)
	local camera = workspace.CurrentCamera
	camera.CameraType = Enum.CameraType.Scriptable
	camera.FieldOfView = fieldOfView or Shots.PARAMS.fieldOfView
	camera.CFrame = cf
	task.wait(Shots.PARAMS.parkSeconds)
	camera.CFrame = cf
end

return Shots
