--!strict
-- Dig for Animals: FloorBreakStandIn (client)
-- Install: StarterPlayerScripts/Client/Controllers/FloorBreakStandIn (ModuleScript)
--
-- A plain stand-in for the VFX chat's FloorBreak (Max, 2026-12-07: "the WHOLE digging floor 'breaks' when the players
-- presses dig", in time with the dig clip and with the shovel's jump), so DropController's flow can be played before
-- the real effect arrives. DropController uses Controllers/FloorBreak when it is there, else this. The same API as the
-- VFX chat's v2:
--   FloorBreak.Prepare(spec, opts) -> handle: in the wind-up, builds the floor's copy hidden (no hitch at the hit);
--   handle.Start() at the dig clip's hit. FloorBreak.Play(spec, opts) = Prepare + Start.
--     spec.origin: where the blade went in, on the floor's top; spec.centre: the pit's axis at the floor's top;
--     spec.radius: studs from the axis to the pit wall's corners; spec.feet: { Vector3 }, a plate stays under each (the
--     digger first). origin and feet are read at Start, so the caller may set them in place just before it.
--     opts (or spec): jumpAt (the shovel leaves the ground: the floor heaves), apexAt (the top of its arc), collapseAt
--     (it lands in the middle: the floor falls away from the middle out), seconds from Start; thickness (the slab,
--     studs); floor (the resting floor: its Disc gives the look); floorY (the first floor under it: falling slabs are
--     gone before it; read when they fall, so it may be set later).
--   handle.Jump() / handle.Collapse(): that beat now, if it has not come yet.
--   handle.Heal(seconds, done?): the floor comes back over `seconds`; with done, done() runs then and it removes
--   itself; without, the whole floor stays until Stop(). handle.Stop(): everything goes at once (safe twice).
--   Called with a dot (a colon works too). Reduced motion: every call does nothing, and Heal still calls done.
-- Plain parts only: slabs in uneven rows that tile the pit (dark cracks open between them from the blade out), a heave,
-- a fall that fades out before the floor below and near the camera. Moves on FxKit's clock, so the DropFreeze captures
-- freeze it too.

local GuiService = game:GetService("GuiService")
local Workspace = game:GetService("Workspace")

local FxKit = require(script.Parent.FxKit)

local FloorBreakStandIn = {}

local UP = Vector3.yAxis
local GAP = 0.7 -- studs: the cracks between slabs
local ROW = { 9, 15 } -- studs: a row's depth
local PIECE = { 9, 17 } -- studs: a slab's width along its row
local HEAVE = { 0.8, 2.2 } -- studs the slabs rise when the shovel jumps
local TILT = 6 -- degrees at most
local SPREAD = 0.35 -- seconds the fall takes to reach the wall from the middle
local GRAVITY = 110 -- studs/s^2 (the drop's debris)
local FADE = 0.55 -- a falling slab fades out from this share of its fall to spec.floorY (gone 4 studs over it)
local NEAR = 12 -- studs: a falling slab fades out as it comes this close to the camera (it follows the shovel down)
local KEEP = 3.2 -- studs: the radius of the plate under each character
local KEEP_THICK = 4 -- studs: its thickness (the whole slab's 16 read as a dark pillar from below on the ride up)

type Slab = {
	part: Part,
	home: CFrame, -- where it lies, whole
	size: Vector3,
	crackShare: number, -- of jumpAt: when its cracks open (by its distance from the blade, at Start)
	rise: number,
	axis: Vector3,
	tilt: number,
	fallDelay: number, -- after collapseAt
	fallFor: number?, -- seconds of fall before it is gone (when it starts to fall)
	reach: number, -- half its diagonal
	spin: number,
	gone: boolean,
}

local function slabPart(parent: Instance, name: string, size: Vector3, cf: CFrame, look: any): Part
	local p = FxKit.part({
		Name = name,
		Size = size,
		CFrame = cf,
		Color = look.color,
		Material = look.material,
		CastShadow = true,
	}, parent)
	return p
end

-- Rows across the pit (turned at random), each cut into slabs of uneven width; they meet edge to edge. A slab that
-- crosses the wall has its outer edges moved in until it fits (the gap it leaves is part of the crack round the rim).
local function layout(centre: Vector3, radius: number, rng: Random): { { at: Vector3, size: Vector2, yaw: number } }
	local out = {}
	local yaw = rng:NextNumber(0, math.pi)
	local rot = CFrame.Angles(0, yaw, 0)
	local inside = (radius - 0.3) ^ 2
	local z = -radius
	while z < radius do
		local depth = math.min(rng:NextNumber(ROW[1], ROW[2]), radius - z)
		local x = -radius - rng:NextNumber(0, PIECE[1])
		while x < radius do
			local width = rng:NextNumber(PIECE[1], PIECE[2])
			local x0, x1, z0, z1 = x, x + width, z, z + depth
			for _ = 1, 40 do
				local fx = if math.abs(x0) > math.abs(x1) then x0 else x1
				local fz = if math.abs(z0) > math.abs(z1) then z0 else z1
				if fx * fx + fz * fz <= inside or x1 - x0 < 2.5 or z1 - z0 < 2.5 then
					break
				end
				-- move the edge that sticks out more in by a stud
				if math.abs(fx) >= math.abs(fz) then
					if fx == x0 then x0 += 1 else x1 -= 1 end
				else
					if fz == z0 then z0 += 1 else z1 -= 1 end
				end
			end
			local fx = math.max(math.abs(x0), math.abs(x1))
			local fz = math.max(math.abs(z0), math.abs(z1))
			if fx * fx + fz * fz <= inside and x1 - x0 >= 2.5 and z1 - z0 >= 2.5 then
				local mid = Vector3.new((x0 + x1) / 2, 0, (z0 + z1) / 2)
				table.insert(out, { at = centre + rot:VectorToWorldSpace(mid), size = Vector2.new(x1 - x0, z1 - z0), yaw = yaw })
			end
			x += width
		end
		z += depth
	end
	return out
end

-- Seconds as a number from a dot or colon call: f(x) or h:f(x).
local function arg(a: any, b: any?): any
	if type(a) == "table" then
		return b
	end
	return a
end

function FloorBreakStandIn.Prepare(spec: { [string]: any }, opts: { [string]: any }?): { [string]: any }
	local o = opts or spec
	local handle = {}
	if GuiService.ReducedMotionEnabled then
		function handle.Start() end
		function handle.Jump() end
		function handle.Collapse() end
		function handle.Stop() end
		function handle.Heal(a: any, b: any?, c: any?)
			local done = if type(a) == "table" then c else b
			if type(done) == "function" then
				done()
			end
		end
		return handle
	end
	local centre: Vector3 = spec.centre
	local radius: number = spec.radius
	local thickness: number = o.thickness or spec.thickness or 16
	local look = { color = Color3.fromRGB(150, 150, 150), material = Enum.Material.SmoothPlastic }
	local floor: Instance? = o.floor or spec.floor
	local disc = floor and floor:FindFirstChild("Disc", true)
	if disc and disc:IsA("BasePart") then
		look = { color = disc.Color, material = disc.Material }
	elseif spec.look then
		look = spec.look
	end
	local jumpAt, apexAt, collapseAt = o.jumpAt or 0.15, o.apexAt or 0.45, o.collapseAt or 0.75
	local rng = Random.new()

	local folder = Instance.new("Folder")
	folder.Name = "FloorBreakStandIn" -- parented at Start
	local half = thickness / 2
	-- dark under the slabs: what shows through the cracks
	local under = FxKit.part({
		Name = "Under",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(0.4, radius * 2 - 0.2, radius * 2 - 0.2),
		CFrame = CFrame.new(centre - UP * 1.2) * CFrame.Angles(0, 0, math.rad(90)),
		Color = look.color:Lerp(Color3.new(0, 0, 0), 0.82),
	}, folder)
	-- the slabs, whole at first (they meet: the floor looks as it did)
	local slabs: { Slab } = {}
	for i, cell in layout(centre, radius, rng) do
		local size = Vector3.new(cell.size.X, thickness, cell.size.Y)
		local home = CFrame.new(cell.at - UP * half) * CFrame.Angles(0, cell.yaw, 0)
		local fromMiddle = (Vector3.new(cell.at.X, 0, cell.at.Z) - Vector3.new(centre.X, 0, centre.Z)).Magnitude
		local a = rng:NextNumber(0, math.pi * 2)
		table.insert(slabs, {
			part = slabPart(folder, `Slab{i}`, size, home, look),
			home = home,
			size = size,
			crackShare = 0,
			rise = rng:NextNumber(HEAVE[1], HEAVE[2]) * (1 - 0.5 * fromMiddle / radius),
			axis = Vector3.new(math.cos(a), 0, math.sin(a)),
			tilt = math.rad(rng:NextNumber(1, TILT)),
			fallDelay = SPREAD * fromMiddle / radius + rng:NextNumber(0, 0.06),
			fallFor = nil,
			reach = (size / 2).Magnitude,
			spin = math.rad(rng:NextNumber(-90, 90)),
			gone = false,
		})
	end

	local t = 0
	local started = false
	local stopped = false
	local healing: { from: number, seconds: number, disc: Part, done: (() -> ())? }? = nil

	local function step(dt: number): boolean
		if stopped then
			return false
		end
		t += dt
		local camera = Workspace.CurrentCamera
		local eye = if camera then camera.CFrame.Position else centre + UP * 1e4
		local floorY: number = o.floorY or spec.floorY or (centre.Y - 136)
		local parts, frames = {}, {}
		for _, s in slabs do
			if s.gone then
				continue
			end
			local cracked = t >= jumpAt * s.crackShare
			local size = if cracked then s.size - Vector3.new(GAP, 0, GAP) else s.size
			if s.part.Size ~= size then
				s.part.Size = size
			end
			local cf = s.home
			local fallAt = collapseAt + s.fallDelay
			if t >= fallAt then
				local f = t - fallAt
				local sag = s.rise * 0.35
				local fallFor = s.fallFor
				if not fallFor then
					local drop = math.max((s.home.Position.Y - half + sag) - floorY - 4, 2) -- its bottom to 4 studs over the floor
					fallFor = math.sqrt(2 * drop / GRAVITY)
					s.fallFor = fallFor
				end
				cf = CFrame.new(s.home.Position + UP * (sag - 0.5 * GRAVITY * f * f))
					* CFrame.fromAxisAngle(s.axis, s.tilt * 0.35 + s.spin * f)
					* s.home.Rotation
				if f >= (fallFor :: number) then
					s.gone = true
					s.part:Destroy()
					continue
				end
				local fade = math.clamp((f / (fallFor :: number) - FADE) / (1 - FADE), 0, 1)
				local near = 1 - math.clamp(((cf.Position - eye).Magnitude - s.reach) / NEAR, 0, 1)
				s.part.Transparency = math.max(fade, near)
			elseif t >= jumpAt then
				-- up to the top of the shovel's arc, then down a little before the fall
				local h
				if t < apexAt then
					h = s.rise * FxKit.easeOut((t - jumpAt) / math.max(apexAt - jumpAt, 1e-3))
				else
					h = s.rise * (1 - 0.65 * FxKit.ease(math.min((t - apexAt) / math.max(collapseAt - apexAt, 1e-3), 1)))
				end
				local k = h / math.max(s.rise, 1e-3)
				cf = CFrame.new(s.home.Position + UP * h) * CFrame.fromAxisAngle(s.axis, s.tilt * k) * s.home.Rotation
			end
			table.insert(parts, s.part)
			table.insert(frames, cf)
		end
		if #parts > 0 then
			Workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
		end
		if under.Parent and t >= collapseAt then
			under:Destroy() -- the camera follows the shovel down through here
		end
		local h = healing
		if h then
			local p = math.clamp((t - h.from) / math.max(h.seconds, 1e-3), 0, 1)
			h.disc.Transparency = 1 - FxKit.ease(p)
			for _, s in slabs do
				if not s.gone then
					s.part.Transparency = math.max(s.part.Transparency, FxKit.ease(p))
				end
			end
			if p >= 1 and h.done then
				local done = h.done
				h.done = nil
				stopped = true
				folder:Destroy()
				task.spawn(done :: () -> ())
				return false
			end
		end
		return true
	end

	function handle.Start()
		if started or stopped then
			return
		end
		started = true
		-- cracks open from the blade out, reaching the wall as the shovel jumps
		local origin: Vector3 = spec.origin or centre
		local farthest = 1
		for _, s in slabs do
			farthest = math.max(farthest, (Vector3.new(s.home.X, 0, s.home.Z) - Vector3.new(origin.X, 0, origin.Z)).Magnitude)
		end
		for _, s in slabs do
			s.crackShare = (Vector3.new(s.home.X, 0, s.home.Z) - Vector3.new(origin.X, 0, origin.Z)).Magnitude / farthest
		end
		-- a plate under every character, still until Stop
		for i, foot in spec.feet or {} do
			local keepThick = math.min(KEEP_THICK, thickness)
			local keep = slabPart(folder, `Keep{i}`, Vector3.new(keepThick, KEEP * 2, KEEP * 2),
				CFrame.new(Vector3.new(foot.X, centre.Y + 0.05 - keepThick / 2, foot.Z)) * CFrame.Angles(0, 0, math.rad(90)), look)
			keep.Shape = Enum.PartType.Cylinder
		end
		folder.Parent = Workspace
		FxKit.animate(step)
	end

	function handle.Jump()
		if started and t < jumpAt then
			local early = jumpAt - t
			jumpAt -= early
			apexAt -= early
		end
	end

	function handle.Collapse()
		if started and t < collapseAt then
			collapseAt = t
		end
	end

	function handle.Stop()
		if stopped then
			return
		end
		stopped = true
		folder:Destroy()
	end

	function handle.Heal(a: any, b: any?, c: any?)
		local seconds = arg(a, b)
		local done = if type(a) == "table" then c else b
		seconds = if type(seconds) == "number" then seconds else 0.3
		if stopped or healing or not started then
			if type(done) == "function" then
				task.spawn(done)
			end
			return
		end
		local whole = slabPart(folder, "Healed", Vector3.new(thickness, radius * 2 - 0.2, radius * 2 - 0.2),
			CFrame.new(centre - UP * half) * CFrame.Angles(0, 0, math.rad(90)), look)
		whole.Shape = Enum.PartType.Cylinder
		whole.Transparency = 1
		healing = { from = t, seconds = math.max(seconds, 0), disc = whole, done = if type(done) == "function" then done else nil }
	end

	return handle
end

function FloorBreakStandIn.Play(spec: { [string]: any }, opts: { [string]: any }?): { [string]: any }
	local handle = FloorBreakStandIn.Prepare(spec, opts)
	handle.Start()
	return handle
end

return FloorBreakStandIn
