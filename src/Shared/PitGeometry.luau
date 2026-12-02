--!strict
-- Dig for Animals: PitGeometry (shared)
-- Install: ReplicatedStorage/Game/PitGeometry (ModuleScript)
--
-- A floor across the whole pit that meets its 24-sided wall with no gap: a round disc, plus a 24-sided ring just
-- under the disc's top that fills the corners between the circle and the polygon. A port of the world's test floor
-- (art/world/gen Shots.floor with Kit.cylinder, Kit.ringSolid and Kit.triangle), which the world chat checked in
-- Studio; the geometry is the same, only the inputs come from WorldInfo instead of WorldConfig.
-- The server builds the resting floor with it; each client builds its own floor and other divers' glass floors.
-- Angles: 0 = north (-Z), clockwise seen from above; side i is centred on angle i * 360 / sides (north is a side).
-- Status: run in Studio (S1 play test, 2026-12-02: the resting floor and a player's own floor; the pivot fix below).

local PitGeometry = {}

export type Pit = { centre: Vector3, apothem: number, sides: number }
export type Look = { color: Color3, transparency: number?, material: Enum.Material?, collide: boolean? }

local function dir(angle: number): Vector3
	local a = math.rad(angle)
	return Vector3.new(math.sin(a), 0, -math.cos(a))
end

local function tangent(angle: number): Vector3
	local a = math.rad(angle)
	return Vector3.new(math.cos(a), 0, math.sin(a))
end

local function halfSide(pit: Pit, apothem: number): number
	return apothem * math.tan(math.pi / pit.sides)
end

local function dress(p: BasePart, name: string, look: Look, collide: boolean)
	p.Name = name
	p.Anchored = true
	p.Color = look.color
	p.Material = look.material or Enum.Material.SmoothPlastic
	p.Transparency = look.transparency or 0
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CanCollide = collide
	p.CanTouch = false
	p.CanQuery = collide
	p.CastShadow = false
end

-- A right triangle lying flat, its right angle at b (Kit.triangle: a WedgePart's triangle lies in its local Y-Z plane
-- with the right angle at -Y, +Z).
local function triangle(parent: Instance, name: string, a: Vector3, b: Vector3, c: Vector3, yTop: number, thickness: number, look: Look)
	local zv = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
	local yv = Vector3.new(c.X - b.X, 0, c.Z - b.Z)
	local zl, yl = zv.Magnitude, yv.Magnitude
	zv, yv = zv.Unit, yv.Unit
	local mid = Vector3.new((a.X + c.X) / 2, yTop - thickness / 2, (a.Z + c.Z) / 2)
	local w = Instance.new("WedgePart")
	dress(w, name, look, false)
	w.Size = Vector3.new(thickness, yl, zl)
	w.CFrame = CFrame.fromMatrix(mid, yv:Cross(zv), yv, zv)
	w.Parent = parent
end

-- The 24-sided ring between two apothems: one box and two flat corner triangles per side (Kit.ringSolid).
local function ring(parent: Instance, pit: Pit, inner: number, outer: number, yTop: number, height: number, look: Look)
	local h1, h2 = halfSide(pit, inner), halfSide(pit, outer)
	local o = pit.centre
	for i = 0, pit.sides - 1 do
		local angle = i * 360 / pit.sides
		local d, t = dir(angle), tangent(angle)
		local box = Instance.new("Part")
		dress(box, `Edge_{i}`, look, false)
		box.Size = Vector3.new(h1 * 2, height, outer - inner)
		local middle = o + d * ((inner + outer) / 2) + Vector3.new(0, yTop - height / 2 - o.Y, 0)
		box.CFrame = CFrame.fromMatrix(Vector3.new(middle.X, yTop - height / 2, middle.Z), t, Vector3.yAxis)
		box.Parent = parent
		for _, s in { -1, 1 } do
			local a = o + d * inner + t * (h1 * s)
			local b = o + d * outer + t * (h1 * s)
			local c = o + d * outer + t * (h2 * s)
			triangle(parent, `Edge_{i}_{if s < 0 then "L" else "R"}`, a, b, c, yTop, height, look)
		end
	end
end

-- Builds a floor whose top is at world height yTop. `inset`: the disc stops this far inside the wall; `edge`: the
-- corner ring starts this far inside the disc's edge. Only the disc collides (when look.collide). The model's pivot is
-- the middle of the disc's top, so PitGeometry.move can set its height.
function PitGeometry.floor(parent: Instance, pit: Pit, name: string, yTop: number, thickness: number, look: Look, inset: number, edge: number): Model
	local model = Instance.new("Model")
	model.Name = name
	local radius = pit.apothem - inset
	local disc = Instance.new("Part")
	dress(disc, "Disc", look, look.collide == true)
	disc.Shape = Enum.PartType.Cylinder
	disc.Size = Vector3.new(thickness, radius * 2, radius * 2)
	disc.CFrame = CFrame.new(pit.centre.X, yTop - thickness / 2, pit.centre.Z) * CFrame.Angles(0, 0, math.rad(90))
	disc.Parent = model
	local sink = 0.05 -- under the disc, so the two never fight where they overlap
	ring(model, pit, radius - edge, pit.apothem - 0.02, yTop - sink, thickness - sink, look)
	-- No PrimaryPart: the pivot must be the model's own (level, at the disc's top). With the disc as PrimaryPart the
	-- pivot would be the disc's CFrame, which is turned 90 degrees to lie flat, and moving the floor to a level CFrame
	-- stood the disc on its edge (found in the S1 play test, 2026-12-02).
	model.WorldPivot = CFrame.new(pit.centre.X, yTop, pit.centre.Z)
	model.Parent = parent
	return model
end

-- A flat ring of `width` studs at the floor's edge, for other divers' glass floors (WorldConfig.OtherFloor's edge).
function PitGeometry.edgeRing(parent: Instance, pit: Pit, name: string, yTop: number, width: number, thickness: number, look: Look, inset: number): Model
	local model = Instance.new("Model")
	model.Name = name
	ring(model, pit, pit.apothem - width, pit.apothem - inset, yTop, thickness, look)
	model.WorldPivot = CFrame.new(pit.centre.X, yTop, pit.centre.Z)
	model.Parent = parent
	return model
end

-- A thin upright ring of `sides` boxes whose inner face stands at `apothem` (from the centre to the middle of a side),
-- from yBottom up `height` (the floor looks' shading bands and rails). Boxes are a little longer than a side, so the
-- corners close. Returns the boxes.
function PitGeometry.wallRing(parent: Instance, pit: Pit, name: string, apothem: number, yBottom: number, height: number, thickness: number, look: Look): { Part }
	local out: { Part } = {}
	local middle = apothem + thickness / 2
	local length = halfSide(pit, apothem + thickness) * 2 + 0.05
	for i = 0, pit.sides - 1 do
		local angle = i * 360 / pit.sides
		local d, t = dir(angle), tangent(angle)
		local box = Instance.new("Part")
		dress(box, `{name}_{i}`, look, look.collide == true)
		box.Size = Vector3.new(length, height, thickness)
		local at = pit.centre + d * middle
		box.CFrame = CFrame.fromMatrix(Vector3.new(at.X, yBottom + height / 2, at.Z), t, Vector3.yAxis)
		box.Parent = parent
		table.insert(out, box)
	end
	return out
end

-- Moves a floor built above so its top is at world height y.
function PitGeometry.move(model: Model, pit: Pit, y: number)
	model:PivotTo(CFrame.new(pit.centre.X, y, pit.centre.Z))
end

-- True when a point is inside the pit's polygon, `margin` studs in from the wall.
function PitGeometry.inside(pit: Pit, position: Vector3, margin: number): boolean
	local offset = Vector3.new(position.X - pit.centre.X, 0, position.Z - pit.centre.Z)
	local distance = offset.Magnitude
	if distance < 1e-6 then
		return true
	end
	-- the distance to the wall in this direction: the apothem over the cosine of the angle to the nearest side's middle
	local angle = math.deg(math.atan2(offset.X, -offset.Z)) % 360
	local step = 360 / pit.sides
	local delta = (angle + step / 2) % step - step / 2
	return distance <= pit.apothem / math.cos(math.rad(delta)) - margin
end

return PitGeometry
