-- Addons: the stud parts a mutation or a size tier adds to an animal (ice crystals, snow, a crown, mud clumps and
-- boots, neon bands and a halo, orbiting cubes, a size tier's fur tufts and ruff, a ground aura). Nothing here is modelled per animal: every piece is placed from the
-- animal's own shape (its skull, its back, its footprint), so one kit fits a slime and a dragon, at any size.
-- Every piece is welded to the part it sits on, so it moves with the animation, and carries the attribute Addon
-- (mutation kits; Variants.apply removes and rebuilds them) or Aura (size tiers; built once).
-- Only Plastic shows Roblox's studs (checked in Studio 2026-12-02: Metal, Foil, Glass, Ice, Neon and the rest are
-- smooth), so the animal's body is never given another material; the shiny materials are for these added parts.
-- Called by Variants. Numbers come from VariantConfig (lengths are in "units": one unit is about a tenth of the animal).
-- Status: run in Studio (Edit) in art/animals_stud/studio/StudAnimals_Preview.rbxl on 2026-12-02. Not wired into the game.
local Addons = {}

local FACES = { "TopSurface", "BottomSurface", "FrontSurface", "BackSurface", "LeftSurface", "RightSurface" }
local LIMBS = { "head", "leg", "hind", "arm", "tail", "wing", "fin", "ear", "claw", "antenna", "gill", "tent", "jaw" }

local function rgb(t): Color3
	return Color3.fromRGB(t[1], t[2], t[3])
end

-- the same "random" number every time for the same piece, so an animal looks the same on every client
local function rnd(i: number, salt: number): number
	return (math.sin(i * 12.9898 + salt * 78.233) * 43758.5453) % 1
end

local function matches(bone: string, key: string): boolean
	if bone == key then
		return true
	end
	if string.sub(bone, 1, #key) ~= key then
		return false
	end
	local c = string.sub(bone, #key + 1, #key + 1)
	return c == "." or (c >= "0" and c <= "9")
end

-- Everything the kits need to know about one built animal. Positions are in the Root part's space:
-- y up from the ground, the nose towards -z, the tail towards +z.
function Addons.measure(model: Model)
	local root = model.PrimaryPart :: BasePart
	local parent = {}
	local joints = model:FindFirstChild("Joints")
	if joints then
		for _, m in joints:GetChildren() do
			local p = m:GetAttribute("Parent")
			parent[m.Name] = if p and p ~= "" then p else nil
		end
	end
	local ctx = { model = model, root = root, rootCF = root.CFrame, parts = {}, parent = parent }
	local lo, hi = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, p in model:GetChildren() do
		if p:IsA("BasePart") and p.Transparency < 1 and not (p:GetAttribute("Addon") or p:GetAttribute("Aura") or p:GetAttribute("Glint")) then
			local rel = root.CFrame:ToObjectSpace(p.CFrame)
			local s = p.Size / 2
			local h = Vector3.new(
				math.abs(rel.XVector.X) * s.X + math.abs(rel.YVector.X) * s.Y + math.abs(rel.ZVector.X) * s.Z,
				math.abs(rel.XVector.Y) * s.X + math.abs(rel.YVector.Y) * s.Y + math.abs(rel.ZVector.Y) * s.Z,
				math.abs(rel.XVector.Z) * s.X + math.abs(rel.YVector.Z) * s.Y + math.abs(rel.ZVector.Z) * s.Z
			)
			local w = p:FindFirstChildOfClass("Weld")
			local bone = if w and w.Part0 and string.sub(w.Part0.Name, 1, 2) == "B_" then string.sub(w.Part0.Name, 3) else ""
			table.insert(ctx.parts, { part = p, c = rel.Position, h = h, bone = bone })
			lo, hi = lo:Min(rel.Position - h), hi:Max(rel.Position + h)
		end
	end
	ctx.lo, ctx.hi = lo, hi
	local size = hi - lo
	ctx.size = size
	ctx.unit = 0.1 * math.max(size.X * size.Y * size.Z, 1e-3) ^ (1 / 3)
	for i, e in ctx.parts do
		e.index = i
		e.up = (e.c.Y - lo.Y) / math.max(size.Y, 1e-3) -- 0 at the feet .. 1 at the top
		e.topUp = (e.c.Y + e.h.Y - lo.Y) / math.max(size.Y, 1e-3)
		e.along = (e.c.Z - lo.Z) / math.max(size.Z, 1e-3) -- 0 at the nose .. 1 at the tail
	end
	return ctx
end

-- is this bone the named one or attached somewhere below it?
local function under(ctx, bone: string, key: string): boolean
	local b: string? = bone
	local guard = 0
	while b and guard < 32 do
		if matches(b, key) then
			return true
		end
		b, guard = ctx.parent[b], guard + 1
	end
	return false
end

local function isLimb(ctx, bone: string): boolean
	for _, key in LIMBS do
		if under(ctx, bone, key) then
			return true
		end
	end
	return false
end

-- A wide part whose top lies below this share of the animal's height is a base it stands on, not its back. A fallback:
-- what an animal stands on is normally declared in its Data module (Ground), and those parts are not "body" at all.
-- Variants sets it from VariantConfig.Kit.baseTop.
Addons.baseTop = 0.15

-- The places a kit can ask for. Every animal has all of them: where a bone is missing the shape decides.
--   head = the biggest box of the head (the front third of the animal if it has no head bone)
--   back = the biggest, highest box of the trunk     tail = the box furthest back
function Addons.anchor(ctx, name: string)
	ctx.anchors = ctx.anchors or {}
	if ctx.anchors[name] ~= nil then
		return ctx.anchors[name] or nil
	end
	local best, bestScore = nil, -math.huge
	for _, e in ctx.parts do
		if e.role == "body" then
			local volume = e.h.X * e.h.Y * e.h.Z
			local score = -math.huge
			if name == "head" then
				if e.bone == "head" then
					score = volume
				elseif not ctx.hasHead and e.along <= 0.34 and e.topUp >= 0.45 then
					score = volume
				end
			elseif name == "back" then
				if not isLimb(ctx, e.bone) or not ctx.hasTrunk then
					score = e.h.X * e.h.Z * (0.4 + e.topUp)
					if e.topUp < Addons.baseTop then -- what the animal stands on (a cloud, a ring of water) is not its back
						score *= 0.05
					end
				end
			elseif name == "tail" then
				score = e.c.Z + e.h.Z
			end
			if score > bestScore then
				best, bestScore = e, score
			end
		end
	end
	ctx.anchors[name] = best or false
	return best
end

-- call once after the roles are known (Variants sets e.role)
function Addons.ready(ctx)
	ctx.hasHead, ctx.hasTrunk = false, false
	for _, e in ctx.parts do
		if e.role == "body" then
			if e.bone == "head" then
				ctx.hasHead = true
			end
			if not isLimb(ctx, e.bone) then
				ctx.hasTrunk = true
			end
		end
	end
	ctx.anchors = nil
end

-- The length unit for a kit that sits on one part: the animal's unit, but no bigger than fits that part. A griffin's
-- wings make the animal wide, and a crystal sized by the whole animal would bury its small head.
local function unitOn(ctx, e): number
	return math.min(ctx.unit, 0.3 * (e.h.X + e.h.Z))
end

-- one added part; cf is in the Root part's space
local function piece(ctx, host: BasePart, cf: CFrame, size: Vector3, color: Color3, material: string?, opts: { [string]: any }?)
	local o = opts or {}
	local p = Instance.new("Part")
	if o.cylinder then
		p.Shape = Enum.PartType.Cylinder
	end
	p.Name = o.name or "Addon"
	p.Size = Vector3.new(math.max(size.X, 0.05), math.max(size.Y, 0.05), math.max(size.Z, 0.05))
	p.Color = color
	local mat = (Enum.Material :: any)[material or "Plastic"]
	p.Material = mat
	local studs = mat == Enum.Material.Plastic and o.studs ~= false
	for _, f in FACES do
		(p :: any)[f] = if studs then Enum.SurfaceType.Studs else Enum.SurfaceType.Smooth
	end
	p.Transparency = o.transparency or 0
	p.Reflectance = o.reflectance or 0
	p.CanCollide, p.CanQuery, p.CanTouch, p.Massless = false, false, false, true
	p.CastShadow = o.shadow == true
	p:SetAttribute(o.tag or "Addon", true)
	local world = ctx.rootCF * cf
	p.CFrame = world
	local w = Instance.new("Weld")
	w.Part0, w.Part1, w.C0 = host, p, host.CFrame:ToObjectSpace(world)
	w.Parent = p
	p.Parent = ctx.model
	return p, w
end

-- a frame whose Y axis points along dir
local function along(pos: Vector3, dir: Vector3, twist: number): CFrame
	local up = dir.Unit
	local side = up:Cross(if math.abs(up.Z) > 0.9 then Vector3.xAxis else Vector3.zAxis).Unit
	return CFrame.fromMatrix(pos, side, up) * CFrame.Angles(0, twist, 0)
end

-- a stepped crystal: boxes on top of each other, each thinner than the one below
local function spike(ctx, host, base: Vector3, dir: Vector3, length: number, width: number, look, i: number)
	local from, to = rgb(look.from), rgb(look.to or look.from)
	local steps = { { 0, 0.46, 1 }, { 0.42, 0.34, 0.68 }, { 0.72, 0.28, 0.4 } } -- start, length, width (shares)
	local twist = rnd(i, 3) * math.pi
	local function lowest(len: number): number -- the lowest corner of all the steps, in the Root's space (ground = 0)
		local low = math.huge
		for _, st in steps do
			local cf = along(base + dir.Unit * len * (st[1] + st[2] / 2), dir, twist)
			local w, h = width * st[3] / 2, len * st[2] / 2
			low = math.min(low, cf.Position.Y - (math.abs(cf.XVector.Y) * w + math.abs(cf.YVector.Y) * h + math.abs(cf.ZVector.Y) * w))
		end
		return low
	end
	if dir.Unit.Y < -0.2 then -- hanging (a drip, an icicle): it ends above the ground, or is left out when there is no room
		if lowest(length) < 0.04 then
			local lo, hi = 0, length -- the longest length that stays 0.04 above the ground
			for _ = 1, 16 do
				local mid = (lo + hi) / 2
				if lowest(mid) >= 0.04 then
					lo = mid
				else
					hi = mid
				end
			end
			if lo < length * 0.35 then
				return
			end
			length = lo
		end
	else -- a leaning crystal on a low part (a perch, a shell) is lifted clear of the ground
		local low = lowest(length)
		if low < 0.02 then
			base += Vector3.new(0, 0.02 - low, 0)
		end
	end
	for n, st in steps do
		local cf = along(base + dir.Unit * length * (st[1] + st[2] / 2), dir, twist)
		local material = if n == #steps and look.tip then look.tip else (look.material or "SmoothPlastic")
		piece(ctx, host, cf, Vector3.new(width * st[3], length * st[2], width * st[3]), from:Lerp(to, (n - 1) / (#steps - 1)), material, {
			transparency = look.transparency, reflectance = look.reflectance, name = look.name,
		})
	end
end

local kits = {}
local LEAN = { 250, 290, 70, 110, 0, 180 } -- which way the 2nd, 3rd, ... crystal of a cluster leans (degrees; 270 = to the front)

-- crystals growing out of the head or the back: one tall one and shorter ones leaning away from it
function kits.crystals(ctx, look)
	local e = Addons.anchor(ctx, look.on or "head")
	if not e then
		return
	end
	local u = unitOn(ctx, e)
	local length, width = (look.length or 3) * u, (look.width or 0.9) * u
	if look.side then -- one cluster on each shoulder, leaning outward: it widens the silhouette
		local lean = math.rad(look.spread or 38)
		for _, s in { -1, 1 } do
			local base = Vector3.new(e.c.X + s * e.h.X * 0.78, e.c.Y + e.h.Y - 0.12 * length, e.c.Z - e.h.Z * (look.forward or 0.4))
			spike(ctx, e.part, base, Vector3.new(s * math.sin(lean), math.cos(lean), 0.12), length, width, look, 20 + s)
			spike(ctx, e.part, base + Vector3.new(0, 0, e.h.Z * 0.45), Vector3.new(s * math.sin(lean * 1.35), math.cos(lean * 1.35), -0.1), length * 0.68, width * 0.8, look, 30 + s)
		end
		return
	end
	local top = e.c + Vector3.new(0, e.h.Y - 0.12 * length, (look.shift or 0.2) * e.h.Z)
	for i = 1, look.count or 3 do
		if i == 1 then
			spike(ctx, e.part, top, Vector3.new(0, 1, 0.1), length, width, look, i)
		else
			local a = math.rad(LEAN[(i - 2) % #LEAN + 1])
			local lean = math.rad(look.spread or 32)
			local out = Vector3.new(math.cos(a), 0, math.sin(a))
			local dir = Vector3.new(0, math.cos(lean), 0) + out * math.sin(lean)
			spike(ctx, e.part, top + out * width * 0.72, dir, length * (0.6 + 0.2 * rnd(i, 1)), width * 0.82, look, i)
		end
	end
end

-- a pile lying on top of the head or the back: a slab, a smaller lump on it, and a jagged fringe of teeth hanging
-- over the front and the sides (snow)
function kits.cap(ctx, look)
	local e = Addons.anchor(ctx, look.on or "head")
	if not e then
		return
	end
	local u = unitOn(ctx, e)
	local t = (look.thickness or 0.5) * u
	local color = rgb(look.color)
	local grow = look.grow or 1.03
	local top = e.c.Y + e.h.Y
	local opts = { studs = look.studs, shadow = true, transparency = look.transparency, reflectance = look.reflectance }
	piece(ctx, e.part, CFrame.new(e.c.X, top + t / 2 - 0.02, e.c.Z), Vector3.new(e.h.X * 2 * grow, t, e.h.Z * 2 * grow), color, look.material, opts)
	piece(ctx, e.part, CFrame.new(e.c.X + e.h.X * 0.1, top + t * 1.4, e.c.Z + e.h.Z * 0.12), Vector3.new(e.h.X * 1.2, t * 0.85, e.h.Z * 1.15), color, look.material, opts)
	local fringe = look.fringe or {}
	-- a tooth that would cover a face mark (an eye, a nose) is left out: on the T-Rex the head's side drips ran over its
	-- eyes, which sit on the sides of the head
	local function onFace(pos: Vector3, size: Vector3): boolean
		local half = size / 2
		for _, p in ctx.parts do
			if p.role == "detail" and math.abs(p.c.X - pos.X) < p.h.X + half.X + 0.02 and math.abs(p.c.Y - pos.Y) < p.h.Y + half.Y + 0.02
				and math.abs(p.c.Z - pos.Z) < p.h.Z + half.Z + 0.02 then
				return true
			end
		end
		return false
	end
	local function tooth(pos: Vector3, size: Vector3)
		if not onFace(pos, size) then
			piece(ctx, e.part, CFrame.new(pos), size, color, look.material, opts)
		end
	end
	local n = fringe.front or 0
	for i = 1, n do -- over the forehead: short, so the eyes stay clear
		local len = t * (1 + 0.3 * rnd(i, 7))
		local w = e.h.X * 2 * grow / n
		local x = e.c.X - e.h.X * grow + w * (i - 0.5)
		tooth(Vector3.new(x, top + t - len / 2, e.c.Z - e.h.Z * grow - t * 0.3), Vector3.new(w * 0.86, len, t * 0.7))
	end
	n = fringe.side or 0
	-- on a head the side drips keep to its back half, away from the eyes; on a back they run its whole length
	local z0 = if (look.on or "head") == "head" then e.c.Z else e.c.Z - e.h.Z * grow
	for i = 1, n do
		local w = (e.c.Z + e.h.Z * grow - z0) / n
		local z = z0 + w * (i - 0.5)
		for _, s in { -1, 1 } do
			local len = t * (1.6 + 1.4 * rnd(i + s, 4))
			tooth(Vector3.new(e.c.X + s * (e.h.X * grow + t * 0.3), top + t - len / 2, z), Vector3.new(t * 0.7, len, w * 0.86))
		end
	end
end

-- crystals hanging from the lower edges of the trunk
function kits.icicles(ctx, look)
	local e = Addons.anchor(ctx, look.on or "back")
	if not e then
		return
	end
	local u = unitOn(ctx, e)
	local n = look.count or 4
	for i = 1, n do
		local s = if i % 2 == 0 then 1 else -1
		local z = e.c.Z + ((math.ceil(i / 2) - 0.5) / math.ceil(n / 2) - 0.5) * e.h.Z * 1.6
		local base = Vector3.new(e.c.X + s * e.h.X * 0.86, e.c.Y - e.h.Y + 0.05, z)
		local length = (look.length or 1.6) * u * (0.6 + 0.6 * rnd(i, 5))
		spike(ctx, e.part, base, Vector3.new(0, -1, 0), length, (look.width or 0.45) * u, look, i + 10)
	end
end

-- lumps stuck to the flanks and the top of the back, and one on the head
function kits.clumps(ctx, look)
	local back, head = Addons.anchor(ctx, "back"), Addons.anchor(ctx, "head")
	if not back then
		return
	end
	local u = unitOn(ctx, back)
	local color, dark = rgb(look.color), rgb(look.dark or look.color)
	local opts = { studs = look.studs, shadow = true }
	for i = 1, look.count or 5 do
		local w = (look.size or 1) * u * (0.75 + 0.6 * rnd(i, 1))
		local t = w * 0.42
		local c = color:Lerp(dark, rnd(i, 9))
		if i % 3 == 0 then -- on top
			local pos = Vector3.new(back.c.X + (rnd(i, 2) - 0.5) * back.h.X * 1.3, back.c.Y + back.h.Y + t / 2 - 0.02, back.c.Z + (rnd(i, 3) - 0.5) * back.h.Z * 1.5)
			piece(ctx, back.part, CFrame.new(pos), Vector3.new(w, t, w * 0.9), c, look.material, opts)
		else -- on a flank, in the lower half
			local sx = if i % 2 == 0 then 1 else -1
			local pos = Vector3.new(back.c.X + sx * (back.h.X + t / 2 - 0.02), back.c.Y + (rnd(i, 2) - 0.75) * back.h.Y, back.c.Z + (rnd(i, 3) - 0.5) * back.h.Z * 1.5)
			piece(ctx, back.part, CFrame.new(pos), Vector3.new(t, w * 0.9, w), c, look.material, opts)
		end
	end
	if head and look.splat ~= false then
		-- what shows from the front: a splat on top of the head, a run down the forehead beside one eye, a lump on a cheek
		local w = (look.size or 1) * unitOn(ctx, head) * 1.9
		local top = head.c.Y + head.h.Y
		local front = head.c.Z - head.h.Z
		piece(ctx, head.part, CFrame.new(head.c.X + head.h.X * 0.2, top + w * 0.14, head.c.Z - head.h.Z * 0.15), Vector3.new(w, w * 0.3, w * 0.9), dark, look.material, opts)
		piece(ctx, head.part, CFrame.new(head.c.X - head.h.X * 0.2, top + w * 0.36, head.c.Z + head.h.Z * 0.05), Vector3.new(w * 0.55, w * 0.22, w * 0.5), color, look.material, opts)
		piece(ctx, head.part, CFrame.new(head.c.X + head.h.X * 0.78, top - w * 0.3, front - w * 0.06), Vector3.new(w * 0.3, w * 0.7, w * 0.16), dark, look.material, opts)
		piece(ctx, head.part, CFrame.new(head.c.X - head.h.X - w * 0.07, head.c.Y - head.h.Y * 0.35, head.c.Z - head.h.Z * 0.3), Vector3.new(w * 0.18, w * 0.5, w * 0.55), color, look.material, opts)
	end
end

-- a crown on top of the head: a square band, a point on each corner, a taller one front and back, and gems
function kits.crown(ctx, look)
	local e = Addons.anchor(ctx, "head")
	if not e then
		return
	end
	local a = (look.fit or 0.92) * 2 * math.min(e.h.X, e.h.Z) -- outer side of the band
	local bh, th = a * 0.26, a * 0.14
	local color = rgb(look.color)
	local material = look.material or "Metal"
	local frame = CFrame.new(e.c.X, e.c.Y + e.h.Y - 0.03, e.c.Z + e.h.Z * (look.shift or 0.05)) * CFrame.Angles(0, 0, math.rad(look.tilt or 6))
	local opts = { reflectance = look.reflectance or 0, shadow = true }
	local half = a / 2 - th / 2
	for _, s in { -1, 1 } do
		piece(ctx, e.part, frame * CFrame.new(0, bh / 2, s * half), Vector3.new(a, bh, th), color, material, opts)
		piece(ctx, e.part, frame * CFrame.new(s * half, bh / 2, 0), Vector3.new(th, bh, a - th * 2), color, material, opts)
		for _, s2 in { -1, 1 } do
			piece(ctx, e.part, frame * CFrame.new(s * half, bh + bh * 0.55, s2 * half), Vector3.new(th * 1.25, bh * 1.2, th * 1.25), color, material, opts)
		end
		piece(ctx, e.part, frame * CFrame.new(0, bh + bh * 0.85, s * half), Vector3.new(th * 1.4, bh * 1.8, th * 1.25), color, material, opts)
		if look.gem then
			piece(ctx, e.part, frame * CFrame.new(s * (half + th * 0.45), bh * 0.5, 0), Vector3.new(th * 0.6, bh * 0.6, th * 1.5), rgb(look.gem2 or look.gem), "Neon")
		end
	end
	if look.gem and look.gemTop then -- on the front point, above the face (low on a small face it can read as a tongue)
		piece(ctx, e.part, frame * CFrame.new(0, bh + bh * 1.05, -half - th * 0.7), Vector3.new(th * 1.1, bh * 0.65, th * 0.5), rgb(look.gem), "Neon")
	elseif look.gem then
		piece(ctx, e.part, frame * CFrame.new(0, bh * 0.5, -half - th * 0.45), Vector3.new(th * 1.7, bh * 0.7, th * 0.6), rgb(look.gem), "Neon")
	end
end

-- glowing strips along the back
function kits.stripes(ctx, look)
	local e = Addons.anchor(ctx, "back")
	if not e then
		return
	end
	local n = look.count or 2
	local t = (look.thickness or 0.16) * unitOn(ctx, e)
	for i = 1, n do
		local x = e.c.X + ((i - 0.5) / n - 0.5) * e.h.X * 1.2
		piece(ctx, e.part, CFrame.new(x, e.c.Y + e.h.Y + t / 2 - 0.02, e.c.Z), Vector3.new(e.h.X * 2 * (look.width or 0.14), t, e.h.Z * 2 * 0.9), rgb(look.color), "Neon")
	end
end

-- overlapping plates over the back and down the flanks
function kits.plates(ctx, look)
	local e = Addons.anchor(ctx, "back")
	if not e then
		return
	end
	local n = look.count or 3
	local t = (look.thickness or 0.3) * unitOn(ctx, e)
	local color = rgb(look.color)
	local opts = { reflectance = look.reflectance or 0.2, shadow = true }
	local len = e.h.Z * 2 / n
	for i = 1, n do
		local z = e.c.Z - e.h.Z + len * (i - 0.5)
		local y = e.c.Y + e.h.Y + t / 2 + (n - i) * t * 0.22
		piece(ctx, e.part, CFrame.new(e.c.X, y, z), Vector3.new(e.h.X * 2 + t * 1.6, t, len * 1.12), color, look.material or "Metal", opts)
		for _, s in { -1, 1 } do
			piece(ctx, e.part, CFrame.new(e.c.X + s * (e.h.X + t / 2), y - e.h.Y * 0.42, z), Vector3.new(t, e.h.Y * 0.84, len * 1.04), color, look.material or "Metal", opts)
		end
	end
end

-- a mane of blocks along the top of the head and down the back, tallest in the middle. Without `colors` it runs
-- through the rainbow and Variants.update keeps it moving.
function kits.crest(ctx, look)
	local head, back = Addons.anchor(ctx, "head"), Addons.anchor(ctx, "back")
	local n = look.count or 7
	local u = ctx.unit
	local spots = {}
	if head then
		local k = if back then math.ceil(n * 0.45) else n
		for i = 1, k do
			table.insert(spots, { host = head, len = head.h.Z * 1.6 / k,
				pos = Vector3.new(head.c.X, head.c.Y + head.h.Y, head.c.Z - head.h.Z * 0.75 + (i - 0.5) / k * head.h.Z * 1.6) })
		end
	end
	if back then
		local k = n - #spots
		for i = 1, k do
			table.insert(spots, { host = back, len = back.h.Z * 1.5 / k,
				pos = Vector3.new(back.c.X, back.c.Y + back.h.Y, back.c.Z - back.h.Z * 0.8 + (i - 0.5) / k * back.h.Z * 1.5) })
		end
	end
	for i, s in spots do
		local t = (i - 1) / math.max(#spots - 1, 1)
		local su = unitOn(ctx, s.host)
		local height = (look.height or 1.6) * su * (0.55 + 0.75 * math.sin(t * math.pi))
		local hue = t * (look.span or 0.83)
		local color = if look.colors then rgb(look.colors[(i - 1) % #look.colors + 1]) else Color3.fromHSV(hue, look.saturation or 0.8, 1)
		local p = piece(ctx, s.host.part, CFrame.new(s.pos + Vector3.new(0, height / 2 - 0.03, 0)), Vector3.new((look.width or 0.9) * su, height, s.len * 0.92), color, look.material, { shadow = true })
		if not look.colors then
			p:SetAttribute("Hue", hue)
			p:SetAttribute("HueSat", look.saturation or 0.8)
			p:SetAttribute("HueVal", 1)
		end
	end
end

-- small glowing cubes circling the animal; Variants.update turns the hub
function kits.orbit(ctx, look)
	local centre = Vector3.new((ctx.lo.X + ctx.hi.X) / 2, ctx.lo.Y + ctx.size.Y * (look.height or 0.62), (ctx.lo.Z + ctx.hi.Z) / 2)
	local radius = math.max(ctx.size.X, ctx.size.Z) * 0.5 * (look.reach or 1.12) + ctx.unit
	local size = (look.size or 0.62) * ctx.unit
	-- the tilted ring must clear the ground on a low animal (an eel): its lowest cube is this far below the centre
	local dip = radius * math.sin(math.rad(math.abs(look.tilt or 12))) + size * 1.1
	centre = Vector3.new(centre.X, math.max(centre.Y, dip + 0.05), centre.Z)
	local hub, hubWeld = piece(ctx, ctx.root, CFrame.new(centre) * CFrame.Angles(math.rad(look.tilt or 12), 0, 0), Vector3.one * 0.2, Color3.new(1, 1, 1), "SmoothPlastic", { transparency = 1, name = "OrbitHub" })
	hub:SetAttribute("Speed", look.speed or 0.35)
	hub:SetAttribute("BaseCFrame", hubWeld.C0)
	local n = look.count or 6
	for i = 1, n do
		local a = (i - 1) / n * math.pi * 2
		local world = hub.CFrame * CFrame.new(math.cos(a) * radius, math.sin(a * 2) * size * 0.6, math.sin(a) * radius)
		local color = if look.colors then rgb(look.colors[(i - 1) % #look.colors + 1]) else Color3.fromHSV((i - 1) / n, 0.85, 1)
		local p = piece(ctx, hub, ctx.rootCF:ToObjectSpace(world), Vector3.one * size, color, "Neon", { name = "Orbiter" })
		if not look.colors then
			p:SetAttribute("Hue", (i - 1) / n)
			p:SetAttribute("HueSat", 0.85)
			p:SetAttribute("HueVal", 1)
		end
	end
end

-- a light inside the animal
function kits.light(ctx, look)
	local e = Addons.anchor(ctx, "back")
	if not e then
		return
	end
	local holder = piece(ctx, e.part, CFrame.new(e.c), Vector3.one * 0.2, Color3.new(1, 1, 1), "SmoothPlastic", { transparency = 1, name = "Glow" })
	local l = Instance.new("PointLight")
	l.Color = rgb(look.color)
	l.Range = (look.range or 1.6) * math.max(ctx.size.X, ctx.size.Y, ctx.size.Z)
	l.Brightness = look.brightness or 1.2
	l.Shadows = false
	l.Parent = holder
end

-- glowing bands wrapping over the back and down both flanks, like neon tubes. Each band sits on the outside of the
-- whole trunk at its place along the body (not only the biggest box), so side steps cannot bury it.
function kits.bands(ctx, look)
	local e = Addons.anchor(ctx, "back")
	if not e then
		return
	end
	local u = unitOn(ctx, e)
	local n = look.count or 3
	local t = (look.thickness or 0.22) * u
	local w = (look.width or 0.5) * u
	local color = rgb(look.color)
	for i = 1, n do
		local z = e.c.Z - e.h.Z * 0.8 + (i - 0.5) / n * e.h.Z * 1.6
		local x0, x1, y0, y1 = e.c.X - e.h.X, e.c.X + e.h.X, e.c.Y - e.h.Y, e.c.Y + e.h.Y
		for _, p in ctx.parts do -- the trunk's outside at this z
			-- wide parts only: a dorsal fin or a crest would lift the band into a hoop over the animal; and only on the
			-- back's own bone: on the Burrow Wyrm the band bridged the whole arch (36 studs over a 13-stud back)
			if p.role == "body" and not isLimb(ctx, p.bone) and p.bone == e.bone and math.abs(p.c.Z - z) <= p.h.Z and p.h.X >= 0.5 * e.h.X then
				x0, x1 = math.min(x0, p.c.X - p.h.X), math.max(x1, p.c.X + p.h.X)
				y1 = math.max(y1, p.c.Y + p.h.Y)
				y0 = math.min(y0, p.c.Y - p.h.Y)
			end
		end
		local len = (y1 - y0) * (look.down or 0.7)
		local cx = (x0 + x1) / 2
		piece(ctx, e.part, CFrame.new(cx, y1 + t / 2 - 0.02, z), Vector3.new(x1 - x0 + t * 2, t, w), color, "Neon")
		for _, s in { -1, 1 } do
			local x = if s < 0 then x0 - t / 2 + 0.02 else x1 + t / 2 - 0.02
			piece(ctx, e.part, CFrame.new(x, y1 - len / 2, z), Vector3.new(t, len, w), color, "Neon")
		end
	end
end

-- a ring of glowing segments floating over the head, above the ears; Variants.update turns it
function kits.halo(ctx, look)
	local e = Addons.anchor(ctx, "head")
	if not e then
		return
	end
	local u = unitOn(ctx, e)
	local top = e.c.Y + e.h.Y
	for _, p in ctx.parts do -- the highest point of the head and everything on it (ears, horns)
		if p.role ~= nil and under(ctx, p.bone, "head") then
			top = math.max(top, p.c.Y + p.h.Y)
		end
	end
	if not ctx.hasHead then -- a slime, a shark or a mimic: above the whole animal, not inside it
		top = ctx.hi.Y
	end
	local radius = math.max(e.h.X, e.h.Z) * (look.reach or 0.8)
	local centre = Vector3.new(e.c.X, top + (look.lift or 0.7) * u, e.c.Z)
	local hub, hubWeld = piece(ctx, e.part, CFrame.new(centre) * CFrame.Angles(math.rad(look.tilt or -10), 0, 0), Vector3.one * 0.2, Color3.new(1, 1, 1), "SmoothPlastic", { transparency = 1, name = "HaloHub" })
	hub:SetAttribute("Speed", look.speed or 0.12)
	hub:SetAttribute("BaseCFrame", hubWeld.C0)
	local n = look.segments or 10
	local arc = 2 * math.pi * radius / n
	local t = (look.thickness or 0.3) * u
	for i = 1, n do
		local a = (i - 1) / n * math.pi * 2
		local world = hub.CFrame * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, radius)
		piece(ctx, hub, ctx.rootCF:ToObjectSpace(world), Vector3.new(arc * 0.72, t, t), rgb(look.color), "Neon")
	end
end

-- caked mud round the feet: a shell round every body part that stands on the ground (none on a swimmer or a flyer)
function kits.boots(ctx, look)
	local u = ctx.unit
	local t = (look.thickness or 0.16) * u
	local color, dark = rgb(look.color), rgb(look.dark or look.color)
	local made = 0
	for _, e in ctx.parts do
		if made >= (look.max or 8) then
			break
		end
		local bottom, top = e.c.Y - e.h.Y, e.c.Y + e.h.Y
		if e.role == "body" and bottom <= 0.05 and top <= ctx.size.Y * (look.upTo or 0.3) and e.h.X * e.h.Z > 0.02 * u * u then
			local height = math.min(top, ctx.size.Y * (look.height or 0.15)) + t
			local c = dark:Lerp(color, rnd(e.index, 4) * 0.6)
			piece(ctx, e.part, CFrame.new(e.c.X, height / 2 + 0.01, e.c.Z), Vector3.new(e.h.X * 2 + t * 2, height, e.h.Z * 2 + t * 2), c, look.material, { studs = look.studs, shadow = true })
			made += 1
		end
	end
end

-- The outermost box over a point of a trunk. A back or a head is often a core box under a cap and side steps (the
-- kit's loaf), so something laid on the core's own faces is buried. Among the body parts on the same bone: the one
-- whose top is highest over the core's middle, or whose side reaches furthest out (sx = -1 or 1) at its middle.
local function outerTop(ctx, e)
	local best, y = e, e.c.Y + e.h.Y
	for _, p in ctx.parts do
		if p.role == "body" and p.bone == e.bone and math.abs(p.c.X - e.c.X) <= p.h.X and math.abs(p.c.Z - e.c.Z) <= p.h.Z and p.c.Y + p.h.Y > y then
			best, y = p, p.c.Y + p.h.Y
		end
	end
	return best
end
local function outerSide(ctx, e, sx: number)
	local best, x = e, e.c.X + sx * e.h.X
	for _, p in ctx.parts do
		if p.role == "body" and p.bone == e.bone and math.abs(p.c.Y - e.c.Y) <= p.h.Y and math.abs(p.c.Z - e.c.Z) <= p.h.Z and sx * (p.c.X + sx * p.h.X) > sx * x then
			best, x = p, p.c.X + sx * p.h.X
		end
	end
	return best
end

-- glowing cracks (Lava; lightning on Electric): short zig-zags of thin strips laid on the top of the back, down both
-- flanks, over the back half of the head top and down the sides of the head behind the eyes (a strip that would touch
-- a face mark is left out). count = cracks on the back's top, sides = cracks down each flank, head = cracks on the
-- head top, headSides = cracks down each side of the head; width, thickness and length (units, per strip), steps
-- (strips per crack), zig (degrees each strip turns), color, material (Neon)
function kits.cracks(ctx, look)
	local color, material = rgb(look.color), look.material or "Neon"
	local function span(v: number, lo: number, hi: number): number -- math.clamp, but safe on a part thinner than a strip
		return if lo > hi then (lo + hi) / 2 else math.clamp(v, lo, hi)
	end
	local function strip(host, a: Vector3, b: Vector3, normal: Vector3, w: number, t: number)
		local d = b - a
		if d.Magnitude < 1e-3 then
			return
		end
		local mid = (a + b) / 2
		local reach = Vector3.new(math.abs(d.X), math.abs(d.Y), math.abs(d.Z)) / 2 + Vector3.one * w
		for _, p in ctx.parts do -- never over an eye, a nostril, the mouth or the teeth
			if p.role == "detail" and math.abs(p.c.X - mid.X) < p.h.X + reach.X and math.abs(p.c.Y - mid.Y) < p.h.Y + reach.Y
				and math.abs(p.c.Z - mid.Z) < p.h.Z + reach.Z then
				return
			end
		end
		local along, up = d.Unit, normal
		local cf = CFrame.fromMatrix(mid + up * (t / 2 - 0.02), up:Cross(along), up)
		piece(ctx, host, cf, Vector3.new(w, t, d.Magnitude + w * 0.8), color, material)
	end
	local function crack(core, face: string, i: number, front: number?) -- front: the crack keeps behind this share of the part
		local u = unitOn(ctx, core)
		local e = if face == "top" then outerTop(ctx, core) else outerSide(ctx, core, if face == "left" then -1 else 1)
		local w, t, seg = (look.width or 0.42) * u, (look.thickness or 0.16) * u, (look.length or 1.3) * u
		local zig = math.rad(look.zig or 38)
		local pts, normal = {}, Vector3.yAxis
		if face == "top" then
			local y = e.c.Y + e.h.Y
			local zMin = if front then e.c.Z + e.h.Z * front else e.c.Z - e.h.Z + w -- the head's crack keeps to its back half
			local p = Vector3.new(e.c.X + (rnd(i, 21) - 0.5) * e.h.X * 1.1, y, math.max(zMin, e.c.Z + (rnd(i, 22) - 0.5) * e.h.Z * 1.3))
			local heading = rnd(i, 23) * math.pi * 2
			pts[1] = p
			for s = 1, look.steps or 3 do
				local a = heading + (if s % 2 == 0 then zig else -zig)
				local q = p + Vector3.new(math.cos(a), 0, math.sin(a)) * seg
				q = Vector3.new(span(q.X, e.c.X - e.h.X + w, e.c.X + e.h.X - w), y, span(q.Z, zMin, e.c.Z + e.h.Z - w))
				table.insert(pts, q)
				p = q
			end
		else -- down a flank, from near its top edge
			local sx = if face == "left" then -1 else 1
			local x = e.c.X + sx * e.h.X
			local zLo = if front then e.c.Z + e.h.Z * front else e.c.Z - e.h.Z + w
			local p = Vector3.new(x, e.c.Y + e.h.Y * 0.75, math.max(zLo, e.c.Z + (rnd(i, 24) - 0.5) * e.h.Z * 1.4))
			pts[1] = p
			for s = 1, look.steps or 3 do
				local a = if s % 2 == 0 then zig else -zig
				local q = p + Vector3.new(0, -math.cos(a), math.sin(a)) * seg
				q = Vector3.new(x, span(q.Y, e.c.Y - e.h.Y * 0.8, e.c.Y + e.h.Y - w), span(q.Z, zLo, e.c.Z + e.h.Z - w))
				table.insert(pts, q)
				p = q
			end
			normal = Vector3.new(sx, 0, 0)
		end
		for k = 1, #pts - 1 do
			strip(e.part, pts[k], pts[k + 1], normal, w, t)
		end
	end
	local back, head = Addons.anchor(ctx, "back"), Addons.anchor(ctx, "head")
	if back then
		for i = 1, look.count or 3 do
			crack(back, "top", i)
		end
		for i = 1, look.sides or 2 do
			crack(back, "left", 10 + i)
			crack(back, "right", 20 + i)
		end
	end
	if head and ctx.hasHead and head ~= back then
		for i = 1, look.head or 1 do
			crack(head, "top", 30 + i, 0.05)
		end
		for i = 1, look.headSides or 0 do -- down the sides of the head, behind the eyes
			crack(head, "left", 40 + i, 0.05)
			crack(head, "right", 50 + i, 0.05)
		end
	end
end

-- a pool on the ground under the body (Lava, Toxic, Shadow): five flat blocks of `rim` colour in an uneven blob, each
-- with a smaller block of `color` on it (Neon by default). Wider than the body (reach, reachZ: times the back's half
-- size); none under an animal that does not touch the ground (a hovering bee, a swimmer), so it never floats.
function kits.pool(ctx, look)
	if ctx.lo.Y > (look.maxLift or 0.1) * ctx.size.Y then
		return
	end
	local e = Addons.anchor(ctx, "back")
	if not e then
		return
	end
	-- wider than the body, so it shows round the feet (half sizes; the blobs spread a little further)
	local rx = math.max(e.h.X * (look.reach or 2.2), ctx.size.X * 0.5)
	local rz = math.max(e.h.Z * (look.reachZ or 1.5), ctx.size.Z * 0.35)
	local t = math.max((look.thickness or 0.1) * ctx.unit, 0.06)
	local rim, glow = rgb(look.rim), rgb(look.color)
	local blobs = { { 0, 0, 1, 1 }, { 0.55, 0.25, 0.55, 0.6 }, { -0.5, -0.3, 0.6, 0.55 }, { 0.2, -0.6, 0.5, 0.45 }, { -0.25, 0.6, 0.5, 0.5 } }
	for _, b in blobs do
		local x, z = e.c.X + b[1] * rx, e.c.Z + b[2] * rz
		local w, d = rx * 1.3 * b[3], rz * 1.3 * b[4]
		piece(ctx, ctx.root, CFrame.new(x, t / 2 + 0.01, z), Vector3.new(w, t, d), rim, "Plastic")
		piece(ctx, ctx.root, CFrame.new(x, t + 0.01 + t * 0.3 - 0.02, z), Vector3.new(w * 0.7, t * 0.6, d * 0.7), glow, look.material or "Neon", { transparency = look.transparency })
	end
end

-- bubbles (Toxic; puffs of smoke on Shadow): blisters half sunk into the top of the back and the back half of the head
-- top, and a short column rising from the back, each higher one smaller and clearer. A bubble is a cube with a light
-- fleck on its top corner. count, headCount, rising, size (units), color, fleck, transparency, material, reflectance
function kits.bubbles(ctx, look)
	local color, fleck = rgb(look.color), rgb(look.fleck or { 255, 255, 255 })
	local function bubble(host, pos: Vector3, s: number, clear: number)
		piece(ctx, host, CFrame.new(pos), Vector3.one * s, color, look.material or "SmoothPlastic", { transparency = clear, reflectance = look.reflectance or 0.06 })
		piece(ctx, host, CFrame.new(pos + Vector3.new(-s * 0.2, s * 0.42, -s * 0.2)), Vector3.one * s * 0.24, fleck, "SmoothPlastic", { transparency = clear })
	end
	local back, head = Addons.anchor(ctx, "back"), Addons.anchor(ctx, "head")
	local clear = look.transparency or 0.15
	if back then
		local u = unitOn(ctx, back)
		local top = outerTop(ctx, back) -- the cap over the back's middle, not the buried core
		for i = 1, look.count or 5 do
			local s = (look.size or 1) * u * (0.6 + 0.6 * rnd(i, 31))
			bubble(top.part, Vector3.new(top.c.X + (rnd(i, 32) - 0.5) * top.h.X * 1.3, top.c.Y + top.h.Y + s * 0.15, top.c.Z + (rnd(i, 33) - 0.5) * top.h.Z * 1.4), s, clear)
		end
		local from = Vector3.new(top.c.X + top.h.X * 0.25, top.c.Y + top.h.Y, top.c.Z + top.h.Z * 0.35)
		if (look.rising or 3) > 0 then
			-- the rising ones circle slowly round a column over the back (Variants.update turns the hub), so they drift
			-- instead of hanging still in the air
			local hub, hubWeld = piece(ctx, top.part, CFrame.new(from), Vector3.one * 0.2, Color3.new(1, 1, 1), "SmoothPlastic", { transparency = 1, name = "BubbleHub" })
			hub:SetAttribute("Speed", look.swirl or 0.12)
			hub:SetAttribute("BaseCFrame", hubWeld.C0)
			for k = 1, look.rising or 3 do
				local s = (look.size or 1) * u * (0.8 - 0.16 * k)
				local a = k * 2.1
				bubble(hub, from + Vector3.new(math.cos(a) * 0.45 * u * k, (0.9 + 1.2 * k) * u, math.sin(a) * 0.45 * u * k), s, math.min(clear + 0.15 * k, 0.7))
			end
		end
	end
	if head and ctx.hasHead and head ~= back then
		local u = unitOn(ctx, head)
		local top = outerTop(ctx, head)
		for i = 1, look.headCount or 2 do
			local s = (look.size or 1) * u * (0.5 + 0.4 * rnd(i, 34))
			bubble(top.part, Vector3.new(top.c.X + (rnd(i, 35) - 0.5) * top.h.X * 1.1, top.c.Y + top.h.Y + s * 0.15, top.c.Z + top.h.Z * (0.1 + 0.6 * rnd(i, 36))), s, clear)
		end
	end
end

-- lightning bolts standing up out of the back (Electric): zig-zags of three glowing segments, the middle one tallest,
-- leaning a little outward, in a diagonal plane so the zig-zag shows from the front and from the side. count, height
-- and width (units), lean (sideways share), color
function kits.bolts(ctx, look)
	local back = Addons.anchor(ctx, "back")
	if not back then
		return
	end
	local top = outerTop(ctx, back)
	local u = unitOn(ctx, back)
	local w = (look.width or 0.5) * u
	local color = rgb(look.color)
	local n = look.count or 3
	for i = 1, n do
		local t = (i - 0.5) / n
		local sx = if i % 2 == 0 then 1 else -1
		local h = (look.height or 3.2) * u * (0.7 + 0.3 * math.sin(t * math.pi)) -- the middle bolt the tallest
		local base = Vector3.new(top.c.X + sx * top.h.X * 0.3, top.c.Y + top.h.Y - 0.05, top.c.Z - top.h.Z * 0.7 + t * top.h.Z * 1.4)
		local zig = Vector3.new(sx * 0.7, 0, 0.7).Unit
		local up = Vector3.new(sx * (look.lean or 0.25), 1, 0).Unit
		local p1 = base + up * h * 0.42 + zig * h * 0.22
		local p2 = p1 + up * h * 0.16 - zig * h * 0.34
		local p3 = p2 + up * h * 0.42 + zig * h * 0.22
		for k, seg in { { base, p1, 1 }, { p1, p2, 0.85 }, { p2, p3, 0.65 } } do
			local a, b = seg[1], seg[2]
			local d = b - a
			piece(ctx, top.part, along((a + b) / 2, d, 0), Vector3.new(w * seg[3], d.Magnitude + w * 0.5, w * seg[3]), color, "Neon")
		end
	end
end

-- a shooting star (Cosmic): a bright four-pointed star high over the front of the back, behind the head, with a long
-- tail of glowing blocks streaming back and up from it, each smaller and clearer than the one before, so it reads from
-- far away. size (the star), rise (above the animal), length (the tail), all in units; count (tail blocks), color (the
-- star), tail (the tail's end colour)
function kits.comet(ctx, look)
	local back = Addons.anchor(ctx, "back")
	if not back then
		return
	end
	local top = outerTop(ctx, back)
	local u = ctx.unit
	local s = (look.size or 1.5) * u
	local pos = Vector3.new(top.c.X, math.max(top.c.Y + top.h.Y, ctx.lo.Y + ctx.size.Y * 0.8) + (look.rise or 2.6) * u, top.c.Z - top.h.Z * 0.3)
	local star = rgb(look.color or { 255, 236, 120 })
	-- the star: a cube stood on a corner and a flat cross through it, so it sparkles from every side
	piece(ctx, top.part, CFrame.new(pos) * CFrame.Angles(math.rad(45), math.rad(45), 0), Vector3.one * s * 0.72, star, "Neon")
	piece(ctx, top.part, CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(45)), Vector3.new(s * 1.3, s * 0.22, s * 0.22), star, "Neon")
	piece(ctx, top.part, CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(-45)), Vector3.new(s * 1.3, s * 0.22, s * 0.22), star, "Neon")
	-- the tail streams back (+z, away from the face) and a little up, as if the star were falling forward
	local dir = Vector3.new(0, 0.42, 1).Unit
	local n = look.count or 5
	local seg = (look.length or 5) * u / n
	local tail = rgb(look.tail or { 120, 240, 255 })
	for k = 1, n do
		local f = (k - 0.5) / n
		local c = pos + dir * (s * 0.35 + seg * (k - 0.5))
		local w = s * 0.62 * (1 - 0.7 * f)
		piece(ctx, top.part, along(c, dir, 0), Vector3.new(w, seg * 1.02, w), star:Lerp(tail, math.min(1, f * 1.6)), "Neon", { transparency = 0.5 * f })
	end
end

-- an eclipse behind the head (Shadow): a dark disc standing upright just behind the head, facing forward, with a
-- bright rim of glowing segments round it that turns slowly, so from the front the head is framed by a corona like a
-- black sun. size = the disc's radius as a share of the head's bigger half-size, rise (the disc's centre above the
-- head's middle, in head heights), color (the rim), color2 (every other rim segment), disc (its colour), segments,
-- thickness (units), speed (turns a second). An animal with no head bone gets it above its back.
function kits.eclipse(ctx, look)
	local e = Addons.anchor(ctx, "head")
	if not e or not ctx.hasHead then
		e = Addons.anchor(ctx, "back")
	end
	if not e then
		return
	end
	local u = unitOn(ctx, e)
	local r = math.max(e.h.X, e.h.Y) * (look.size or 1.35)
	local d = math.max(0.12 * u, 0.06)
	local centre = Vector3.new(e.c.X, e.c.Y + e.h.Y * (look.rise or 0.35), e.c.Z + e.h.Z + d * 0.9)
	if not ctx.hasHead then -- above a headless animal's back, not through it
		centre = Vector3.new(e.c.X, ctx.hi.Y + r * 0.9, e.c.Z)
	end
	local t = (look.thickness or 0.26) * u
	-- on a low, flat animal (a crocodile, an axolotl) the disc would reach into the ground: lift it until its rim clears
	-- the ground (the full check of 2026-12-02 found it 0.76 studs down on the Thorn Wyvern)
	local low = centre.Y - (r * 1.06 + t / 2)
	if low < 0.05 then
		centre += Vector3.new(0, 0.05 - low, 0)
	end
	local dark = rgb(look.disc or { 14, 10, 22 })
	-- the disc: three overlapping boxes of slightly different depth (no two faces in one plane), a rough circle
	piece(ctx, e.part, CFrame.new(centre), Vector3.new(r * 2, r * 1.2, d), dark, "SmoothPlastic")
	piece(ctx, e.part, CFrame.new(centre), Vector3.new(r * 1.2, r * 2, d * 1.15), dark, "SmoothPlastic")
	piece(ctx, e.part, CFrame.new(centre), Vector3.new(r * 1.72, r * 1.72, d * 1.3), dark, "SmoothPlastic")
	-- the rim: a hub whose own Y axis points out of the disc, so Variants.update turns the ring in its own plane
	local hub, hubWeld = piece(ctx, e.part, CFrame.new(centre) * CFrame.Angles(math.rad(90), 0, 0), Vector3.one * 0.2, Color3.new(1, 1, 1), "SmoothPlastic", { transparency = 1, name = "EclipseHub" })
	hub:SetAttribute("Speed", look.speed or 0.05)
	hub:SetAttribute("BaseCFrame", hubWeld.C0)
	local n = look.segments or 16
	local radius = r * 1.06
	local arc = 2 * math.pi * radius / n
	local c1, c2 = rgb(look.color or { 235, 215, 255 }), rgb(look.color2 or look.color or { 190, 120, 255 })
	for i = 1, n do
		local a = (i - 1) / n * math.pi * 2
		local world = hub.CFrame * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, radius)
		piece(ctx, hub, ctx.rootCF:ToObjectSpace(world), Vector3.new(arc * 0.8, d * 1.6, t), if i % 2 == 0 then c2 else c1, "Neon")
	end
end

-- builds one mutation's parts on an animal that Addons.measure has looked at
function Addons.kit(ctx, list)
	for _, look in list do
		local make = kits[look.kind]
		if make then
			make(ctx, look)
		end
	end
end

function Addons.clear(model: Model, tag: string)
	for _, p in model:GetChildren() do
		if p:GetAttribute(tag) then
			p:Destroy()
		end
	end
end

-- The size tier's ground aura: rings of glowing segments round the feet that turn slowly, cubes hovering over them,
-- and for the very rarest a pillar of light. Welded to Root, so it stays on the ground while the animal hops.
function Addons.aura(ctx, look)
	local reach = math.max(ctx.size.X, ctx.size.Z) * 0.5
	local color = rgb(look.color)
	local centre = Vector3.new((ctx.lo.X + ctx.hi.X) / 2, 0.08, (ctx.lo.Z + ctx.hi.Z) / 2)
	local opts = { tag = "Aura" }
	for ring = 1, look.rings or 1 do
		local radius = reach * (1.08 + 0.26 * (ring - 1)) + ctx.unit
		local hub, hubWeld = piece(ctx, ctx.root, CFrame.new(centre + Vector3.new(0, 0.04 * ring, 0)), Vector3.one * 0.2, color, "SmoothPlastic", { transparency = 1, name = "AuraHub", tag = "Aura" })
		hub:SetAttribute("Speed", (look.speed or 0.25) * (if ring % 2 == 0 then -1 else 1))
		hub:SetAttribute("BaseCFrame", hubWeld.C0)
		local n = (look.segments or 10) + 2 * (ring - 1)
		local arc = 2 * math.pi * radius / n
		local c = if look.color2 and ring % 2 == 0 then rgb(look.color2) else color
		for i = 1, n do
			local a = (i - 1) / n * math.pi * 2
			local world = hub.CFrame * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, radius)
			piece(ctx, hub, ctx.rootCF:ToObjectSpace(world), Vector3.new(arc * 0.62, 0.14 * math.max(ctx.unit, 0.5), (look.width or 0.5) * ctx.unit), c, "Neon", opts)
		end
		for i = 1, (look.motes or 0) do
			local a = (i - 0.5) / look.motes * math.pi * 2
			local world = hub.CFrame * CFrame.Angles(0, a, 0) * CFrame.new(0, ctx.size.Y * (0.25 + 0.5 * rnd(i, ring)), radius)
			piece(ctx, hub, ctx.rootCF:ToObjectSpace(world), Vector3.one * 0.5 * ctx.unit, c, "Neon", opts)
		end
	end
	if look.pillar then
		-- pillarMax: a Titan Brachiosaurus is about 140 studs tall, so 6 times its height would be 850 studs (and a Part
		-- stops at 2,048); pillarWidth keeps a giant's beam a beam, not a glowing tube round its whole body
		-- It rises out of the animal's back (from 0.8 of its height) instead of standing round it: a see-through Neon
		-- tube round the body tinted the whole animal its colour (a Titan Fox came out pink, 2026-12-07).
		local height = math.min(ctx.size.Y * look.pillar, look.pillarMax or 2000)
		local width = math.min(reach * 0.9, height * (look.pillarWidth or 1), math.min(ctx.size.X, ctx.size.Z) * 0.5)
		local base = ctx.lo.Y + ctx.size.Y * 0.8
		local cf = CFrame.new(centre.X, base + height / 2, centre.Z) * CFrame.Angles(0, 0, math.rad(90))
		piece(ctx, ctx.root, cf, Vector3.new(height, width, width), color, "Neon", { cylinder = true, transparency = look.pillarFade or 0.8, tag = "Aura", name = "AuraPillar" })
	end
end

-- A size tier's own pieces, so a big animal looks bigger in itself, not only scaled: stepped tufts of fur (or scales)
-- along the back and, on an animal with a head, a ruff of tufts round the back of the head that frames the face from
-- the front. They take the colour of the part they sit on (a little lighter) and are named after it, so a mutation
-- recolours them like the rest of the body. Built before the mutation; they carry the attribute Tier.
function Addons.tier(ctx, look)
	local back, head = Addons.anchor(ctx, "back"), Addons.anchor(ctx, "head")
	-- the ruff takes the animal's lightest big colour (a fox's cream chest), so it stands out as a mane
	local light, best, biggest = nil, -1, 0
	for _, e in ctx.parts do
		if e.role == "body" then
			biggest = math.max(biggest, e.h.X * e.h.Y * e.h.Z)
		end
	end
	for _, e in ctx.parts do
		local c = (e.part :: BasePart).Color
		local L = 0.2126 * c.R + 0.7152 * c.G + 0.0722 * c.B
		if e.role == "body" and e.h.X * e.h.Y * e.h.Z >= 0.04 * biggest and L > best then
			light, best = c, L
		end
	end
	local function tuft(host, base: Vector3, dir: Vector3, length: number, width: number, i: number, color: Color3?)
		local part = host.part :: BasePart
		local c = color or part.Color:Lerp(Color3.new(1, 1, 1), look.lighten or 0.2)
		local opts = { tag = "Tier", name = part.Name, shadow = true }
		local twist = (rnd(i, 6) - 0.5) * 0.5
		piece(ctx, part, along(base + dir.Unit * length * 0.3, dir, twist), Vector3.new(width, length * 0.62, width), c, part.Material.Name, opts)
		piece(ctx, part, along(base + dir.Unit * length * 0.78, dir, twist), Vector3.new(width * 0.6, length * 0.42, width * 0.6), c, part.Material.Name, opts)
	end
	if back and (look.tufts or 0) > 0 then
		local u = unitOn(ctx, back)
		local n = look.tufts
		for i = 1, n do
			local t = (i - 0.5) / n
			local z = back.c.Z - back.h.Z * 0.85 + t * back.h.Z * 1.7
			local length = (look.height or 1.2) * u * (0.6 + 0.4 * math.sin(t * math.pi))
			local base = Vector3.new(back.c.X, back.c.Y + back.h.Y - 0.1 * length, z)
			tuft(back, base, Vector3.new(0, 1, 0.35), length, (look.width or 1) * u, i)
		end
	end
	if head and ctx.hasHead and (look.ruff or 0) > 0 then
		local u = unitOn(ctx, head)
		local n = look.ruff
		for i = 1, n do
			local a = -1.75 + 3.5 * (i - 1) / math.max(n - 1, 1) -- from one side, over the top, to the other side
			local out = Vector3.new(math.sin(a), math.cos(a), 0)
			local base = head.c + Vector3.new(out.X * head.h.X, out.Y * head.h.Y, head.h.Z * 0.4)
			local length = (look.ruffLength or 1.6) * u * (0.85 + 0.3 * rnd(i, 8))
			tuft(head, base, out + Vector3.new(0, 0, 0.35), length, (look.width or 1) * u * 1.1, 40 + i, light)
		end
	end
end

-- named points for effects made later (particles, beams): on the ground, in the middle of the body, on top of the head
function Addons.points(ctx)
	local head = Addons.anchor(ctx, "head")
	local spots = {
		FxFeet = Vector3.new((ctx.lo.X + ctx.hi.X) / 2, 0, (ctx.lo.Z + ctx.hi.Z) / 2),
		FxBody = (ctx.lo + ctx.hi) / 2,
		FxCrown = if head then head.c + Vector3.new(0, head.h.Y, 0) else Vector3.new(0, ctx.hi.Y, 0),
	}
	for name, pos in spots do
		local a = ctx.root:FindFirstChild(name) or Instance.new("Attachment")
		a.Name = name
		a.Position = pos
		a.Parent = ctx.root
	end
end

return Addons
