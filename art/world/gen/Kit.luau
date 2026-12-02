--!strict
-- Shared building helpers for the world generators (edit time only; nothing here runs in a live game).
-- Everything is anchored. Decor has CanCollide, CanTouch and CanQuery off; `collide = true` is only for
-- places where players stand. Positions are relative to cfg.ORIGIN. Angles: 0 = north (-Z), clockwise.
-- Ring pieces follow the pit's polygon: side `i` is centred on angle i * 360 / PIT_SIDES, so north is a flat side.
-- With PIT_SIDES = 24 that is the round pit; with PIT_SIDES = 4 (PIT_SHAPE "square", PIT_RADIUS half the side) the
-- same helpers build square rings (added 2026-11-29 for reference image 12).
-- Status: run in Studio 2026-11-27 (CP1 greyboxes); the square pit run 2026-11-29.

local CollectionService = game:GetService("CollectionService")

local Kit = {}

export type Look = {
	color: Color3,
	material: Enum.Material?,
	transparency: number?,
	collide: boolean?,
	query: boolean?, -- lets view rays hit a part that players never touch (shells in the greybox tests)
	shadow: boolean?,
	kit: string?,
}

function Kit.dir(angle: number): Vector3
	local a = math.rad(angle)
	return Vector3.new(math.sin(a), 0, -math.cos(a))
end

-- The clockwise direction along the ring at this angle.
function Kit.tangent(angle: number): Vector3
	local a = math.rad(angle)
	return Vector3.new(math.cos(a), 0, math.sin(a))
end

function Kit.sideAngle(cfg: any, index: number): number
	return index * 360 / cfg.PIT_SIDES
end

-- Half the length of one polygon side at this apothem (distance from the centre to the middle of a side).
function Kit.halfSide(cfg: any, apothem: number): number
	return apothem * math.tan(math.pi / cfg.PIT_SIDES)
end

-- A point on the ground plane: `out` studs from the pit centre at `angle`, `side` studs clockwise from there.
function Kit.at(cfg: any, angle: number, out: number, y: number, side: number?): Vector3
	return cfg.ORIGIN + Kit.dir(angle) * out + Kit.tangent(angle) * (side or 0) + Vector3.new(0, y, 0)
end

-- A frame at that point whose -Z (front) points away from the pit and whose +X runs clockwise.
function Kit.frame(cfg: any, angle: number, out: number, y: number, side: number?): CFrame
	return CFrame.fromMatrix(Kit.at(cfg, angle, out, y, side), Kit.tangent(angle), Vector3.yAxis)
end

-- How far out a ring at `apothem` is in the direction `angle`. On the round pit the difference from the apothem is
-- under 1% and placement by apothem is kept, so the earlier tests stay comparable; on a square pit it is up to 41%.
function Kit.ringOut(cfg: any, angle: number, apothem: number): number
	if cfg.PIT_SHAPE ~= "square" then
		return apothem
	end
	local step = 360 / cfg.PIT_SIDES
	local delta = (angle + step / 2) % step - step / 2 -- degrees from the middle of the nearest side
	return apothem / math.cos(math.rad(delta))
end

local function dress(p: BasePart, name: string, look: Look)
	p.Name = name
	p.Anchored = true
	p.Color = look.color
	p.Material = look.material or Enum.Material.SmoothPlastic
	p.Transparency = look.transparency or 0
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	local collide = look.collide == true
	p.CanCollide = collide
	p.CanTouch = false
	p.CanQuery = collide or look.query == true
	p.CastShadow = look.shadow == true
	if look.kit then
		p:SetAttribute("Kit", look.kit)
	end
end

function Kit.box(parent: Instance, name: string, size: Vector3, cf: CFrame, look: Look): Part
	local p = Instance.new("Part")
	dress(p, name, look)
	p.Size = size
	p.CFrame = cf
	p.Parent = parent
	return p
end

-- A right triangle lying flat, its right angle at `b`. Only the X and Z of the three points are used.
-- (A WedgePart's triangle lies in its local Y-Z plane with the right angle at -Y, +Z; measured in Studio.)
function Kit.triangle(parent: Instance, name: string, a: Vector3, b: Vector3, c: Vector3, yTop: number, thickness: number, look: Look): WedgePart
	local zv = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
	local yv = Vector3.new(c.X - b.X, 0, c.Z - b.Z)
	local zl, yl = zv.Magnitude, yv.Magnitude
	zv, yv = zv.Unit, yv.Unit
	local mid = Vector3.new((a.X + c.X) / 2, yTop - thickness / 2, (a.Z + c.Z) / 2)
	local w = Instance.new("WedgePart")
	dress(w, name, look)
	w.Size = Vector3.new(thickness, yl, zl)
	w.CFrame = CFrame.fromMatrix(mid, yv:Cross(zv), yv, zv)
	w.Parent = parent
	return w
end

-- An upright cylinder (a round disc or column) on the pit axis; yTop is relative to ORIGIN.
function Kit.cylinder(parent: Instance, cfg: any, name: string, radius: number, yTop: number, height: number, look: Look): Part
	local p = Instance.new("Part")
	dress(p, name, look)
	p.Shape = Enum.PartType.Cylinder
	p.Size = Vector3.new(height, radius * 2, radius * 2)
	p.CFrame = CFrame.new(cfg.ORIGIN + Vector3.new(0, yTop - height / 2, 0)) * CFrame.Angles(0, 0, math.rad(90))
	p.Parent = parent
	return p
end

-- A slab the shape of the pit, `inset` studs in from the wall: a disc in a round pit, a square in a square one.
function Kit.pitFloor(parent: Instance, cfg: any, name: string, inset: number, yTop: number, height: number, look: Look): Part
	if cfg.PIT_SHAPE == "square" then
		local side = (cfg.PIT_RADIUS - inset) * 2
		return Kit.box(parent, name, Vector3.new(side, height, side), CFrame.new(cfg.ORIGIN + Vector3.new(0, yTop - height / 2, 0)), look)
	end
	return Kit.cylinder(parent, cfg, name, cfg.PIT_RADIUS - inset, yTop, height, look)
end

-- A ring of flat boxes (one per side) whose pit-facing faces sit exactly on the polygon at `apothem` and meet at its
-- corners. The boxes overlap behind those faces, so use this only where the top and the back are hidden.
-- `skip` lists side indices to leave open.
function Kit.ringWall(parent: Instance, cfg: any, name: string, apothem: number, yTop: number, height: number, thickness: number, look: Look, skip: { [number]: boolean }?): { Part }
	local list = {}
	local half = Kit.halfSide(cfg, apothem)
	for i = 0, cfg.PIT_SIDES - 1 do
		if not (skip and skip[i]) then
			local angle = Kit.sideAngle(cfg, i)
			local cf = Kit.frame(cfg, angle, apothem + thickness / 2, yTop - height / 2)
			table.insert(list, Kit.box(parent, `{name}_{i}`, Vector3.new(half * 2, height, thickness), cf, look))
		end
	end
	return list
end

-- A ring between two apothems made of exact pieces: per side one box and two flat triangles, so neighbours
-- share an edge with no gap and no overlap. Use this wherever the top is visible (floors, caps, lips, trims).
-- `skip` leaves whole sides out; `cornersOnly` builds just the two triangles of those sides (stairways).
function Kit.ringSolid(parent: Instance, cfg: any, name: string, inner: number, outer: number, yTop: number, height: number, look: Look, skip: { [number]: boolean }?, cornersOnly: { [number]: boolean }?)
	local h1, h2 = Kit.halfSide(cfg, inner), Kit.halfSide(cfg, outer)
	local o = cfg.ORIGIN
	for i = 0, cfg.PIT_SIDES - 1 do
		if not (skip and skip[i]) then
			local angle = Kit.sideAngle(cfg, i)
			local d, t = Kit.dir(angle), Kit.tangent(angle)
			if not (cornersOnly and cornersOnly[i]) then
				Kit.box(parent, `{name}_{i}`, Vector3.new(h1 * 2, height, outer - inner), Kit.frame(cfg, angle, (inner + outer) / 2, yTop - height / 2), look)
			end
			for _, s in { -1, 1 } do
				local a = o + d * inner + t * (h1 * s)
				local b = o + d * outer + t * (h1 * s)
				local c = o + d * outer + t * (h2 * s)
				local tri = Kit.triangle(parent, `{name}_{i}_{if s < 0 then "L" else "R"}`, a, b, c, o.Y + yTop, height, look)
				if look.collide then
					tri:SetAttribute("LF_Collide", true) -- a small piece of a walkable ring, not decor
				end
			end
		end
	end
end

function Kit.folder(parent: Instance?, name: string): Folder
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	return f
end

function Kit.tag(inst: Instance, tag: string)
	CollectionService:AddTag(inst, tag)
end

-- A small world label for greyboxes (not AlwaysOnTop, so screen captures show it).
function Kit.label(part: BasePart, text: string, studsUp: number?, width: number?)
	local gui = Instance.new("BillboardGui")
	gui.Name = "Label"
	gui.Size = UDim2.fromScale(width or 14, 3.2)
	gui.StudsOffsetWorldSpace = Vector3.new(0, studsUp or 6, 0)
	gui.MaxDistance = 600
	gui.LightInfluence = 0
	gui.Adornee = part
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = Color3.fromRGB(20, 24, 32)
	label.BackgroundTransparency = 0.25
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.Text = text
	label.Parent = gui
	gui.Parent = part
end

-- A flat sign with text on its front (-Z) face.
function Kit.sign(part: BasePart, text: string, face: Enum.NormalId?)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Sign"
	gui.Face = face or Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 20
	gui.LightInfluence = 0
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.fromRGB(40, 36, 30)
	label.TextScaled = true
	label.TextWrapped = true
	label.Font = Enum.Font.GothamBold
	label.Text = text
	label.Parent = gui
	gui.Parent = part
end

return Kit
