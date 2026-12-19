-- Christmas hand-over, dev place: write ServerStorage.WorldGen.XmasRoofs from gen/XmasRoofs.luau (17087 characters, checksum 22277851).
local NAME, LEN, SUM = "XmasRoofs", 17087, 22277851
local SOURCE = [==[
--!strict
-- XmasRoofs: snow on the hub's roofs for the Christmas update. Max, 2026-12-18, through the master chat: "Yes, add
-- snow" (on the stalls, the leaderboard and the Dig Tower). World chat, 2026-12-18.
--
-- Edit time only. XmasRoofs.apply(dressing, surface) builds the snow out of plain parts (no new mesh, no import) into
-- dressing.Roofs, replacing an earlier build. XmasHub.bake calls it, so the roof snow sits in the baked _Christmas set
-- and comes and goes with the rest of it when XmasHub.set moves that folder. Nothing in the hub itself is changed.
--
-- What gets snow:
--   the six generated stalls  one slab over the striped awning with lumps hanging off its low edge, and a strip on the
--                             sign board's top
--   the modelled stands       Sell (three) and Upgrade: the three roof tiers (lumps on the eave), the two post caps at
--                             the back, the small awning over the pit window, the sign board's top and the emblem's
--                             plinth. Leaderboard: the two header rows on each of its three boards (lumps on the front
--                             rows). The faces were measured from the stands' GLBs (art/world/kit/out/game) in each
--                             MeshPart's own axes: the importer turns a GLB half a turn about Y, so the GLB's x and z
--                             change sign.
--   the Dig Tower             a slab on the head, lumps on all four edges, and two low drifts on top
-- The look follows the props chat's snow caps: colour `cloud` (250, 252, 255), SmoothPlastic, the kit's stud overlay
-- (one "L" per stud, 128 px = one stud) on the tops, no shadows, and nothing collides, touches or answers raycasts.
-- The lumps are seeded by the roof's name, so a second build gives the same parts.

local XmasRoofs = {}

XmasRoofs.FOLDER = "Roofs" -- dressing.Roofs
XmasRoofs.COLOR = Color3.fromRGB(250, 252, 255) -- the caps' `cloud`
XmasRoofs.STUDS = "rbxassetid://94357049351382" -- the kit's stud overlay, the image of the caps' SurfaceAppearance
XmasRoofs.SINK = 0.04 -- the snow starts this far inside the roof, so no face is shared with it

local V = Vector3.new
local X, Y = V(1, 0, 0), V(0, 1, 0)

type Range = { number }
type Look = { depth: number, over: number, width: Range, drop: Range, gap: Range, thick: number }

-- Snow depth, overhang past the roof's edges, and the lumps (width, how far below the slab they hang, the gap between
-- them, their thickness), per kind of roof, in studs.
XmasRoofs.LOOK = {
	stand = { depth = 0.45, over = 0.15, width = { 0.6, 1.4 }, drop = { 0.3, 0.75 }, gap = { 0.3, 1.6 }, thick = 0.3 },
	board = { depth = 0.35, over = 0.12, width = { 0.5, 1.1 }, drop = { 0.25, 0.55 }, gap = { 0.4, 1.8 }, thick = 0.25 },
	trim = { depth = 0.35, over = 0.1, width = { 0.5, 1 }, drop = { 0.2, 0.4 }, gap = { 1, 3 }, thick = 0.2 },
	stall = { depth = 0.7, over = 0.25, width = { 0.8, 2 }, drop = { 0.4, 1.1 }, gap = { 0.4, 2.2 }, thick = 0.4 },
	tower = { depth = 1, over = 0.4, width = { 1.2, 3.2 }, drop = { 0.6, 1.8 }, gap = { 0.6, 3 }, thick = 0.6 },
} :: { [string]: Look }

XmasRoofs.DRIFTS = 2 -- low drifts on the tower's head

type Face = { part: string, size: Vector3, c: Vector3, u: Vector3, n: Vector3, lu: number, lv: number, look: string, drip: boolean? }

-- A Sell or Upgrade stand: the roof mesh is the same in both, the frame (sign board, emblem) differs in height.
local function stallStand(name: string, frameSize: Vector3, signY: number, plinthY: number): { Face }
	local roof, roofSize, frame = name .. "_Roof", V(14, 10.092, 9.2), name .. "_Frame"
	local slope = V(0, 0.9778, -0.2095) -- the tiers fall towards the ring path (the stand's front, -Z)
	return {
		{ part = roof, size = roofSize, c = V(0, 1.727, -3.304), u = X, n = slope, lu = 13.92, lv = 2.587, look = "stand", drip = true }, -- the eave
		{ part = roof, size = roofSize, c = V(0, 2.673, -0.779), u = X, n = slope, lu = 13.92, lv = 2.587, look = "stand" },
		{ part = roof, size = roofSize, c = V(0, 3.619, 1.746), u = X, n = slope, lu = 13.92, lv = 2.587, look = "stand" },
		{ part = roof, size = roofSize, c = V(5.667, 5.046, 3.002), u = X, n = Y, lu = 1.253, lv = 1.253, look = "trim" }, -- post caps
		{ part = roof, size = roofSize, c = V(-5.667, 5.046, 3.002), u = X, n = Y, lu = 1.253, lv = 1.253, look = "trim" },
		{ part = roof, size = roofSize, c = V(0, -4.773, 4.214), u = X, n = V(0, 0.9778, 0.2095), lu = 9.947, lv = 0.747, look = "trim", drip = true }, -- over the pit window
		{ part = frame, size = frameSize, c = V(2.827, signY, 2.533), u = X, n = Y, lu = 2.267, lv = 0.32, look = "trim" }, -- the sign board, either side of the plinth
		{ part = frame, size = frameSize, c = V(-2.827, signY, 2.533), u = X, n = Y, lu = 2.267, lv = 0.32, look = "trim" },
		{ part = frame, size = frameSize, c = V(0, plinthY, 2.533), u = X, n = Y, lu = 3.387, lv = 1.12, look = "trim" }, -- the emblem's plinth
	}
end

local function leaderboard(): { Face }
	local roof, size = "LeaderboardStand_Roof", V(22.306, 2.252, 5.215)
	local mid, right, left = V(0, 0.9872, -0.1595), V(-0.0798, 0.987, -0.1396), V(0.0798, 0.987, -0.1396)
	local alongRight, alongLeft = V(0.8661, 0, -0.4999), V(0.8661, 0, 0.4999) -- the side boards turn 30 degrees forward
	return {
		{ part = roof, size = size, c = V(0, 0.448, 1.607), u = X, n = mid, lu = 7.78, lv = 0.594, look = "board", drip = true }, -- middle board, front row
		{ part = roof, size = size, c = V(0, 0.954, 2.274), u = X, n = mid, lu = 8.137, lv = 0.594, look = "board" }, -- back row, half a stud higher
		{ part = roof, size = size, c = V(7.219, 0.488, -0.336), u = alongRight, n = right, lu = 7.85, lv = 0.594, look = "board", drip = true },
		{ part = roof, size = size, c = V(7.475, 0.994, 0.286), u = alongRight, n = right, lu = 8.028, lv = 0.594, look = "board" },
		{ part = roof, size = size, c = V(-7.219, 0.488, -0.336), u = alongLeft, n = left, lu = 7.85, lv = 0.594, look = "board", drip = true },
		{ part = roof, size = size, c = V(-7.475, 0.994, 0.286), u = alongLeft, n = left, lu = 8.028, lv = 0.594, look = "board" },
	}
end

-- The modelled stands by model name (the station's Stand attribute). A stand without an entry (the Rebirth ring) gets no snow.
XmasRoofs.STANDS = {
	SellHubStand = stallStand("SellHubStand", V(13.96, 19.637, 9.017), 6.618, 6.985),
	UpgradeHubStand = stallStand("UpgradeHubStand", V(13.96, 20.237, 9.017), 6.318, 6.685),
	LeaderboardStand = leaderboard(),
} :: { [string]: { Face } }

local function seedOf(name: string): number
	local k = 7
	for i = 1, #name do
		k = (k * 31 + string.byte(name, i)) % 2147483647
	end
	return k
end

local function between(rng: Random, r: Range): number
	return r[1] + rng:NextNumber() * (r[2] - r[1])
end

local function block(parent: Instance, name: string, size: Vector3, cf: CFrame, studs: boolean): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.Material = Enum.Material.SmoothPlastic
	p.Color = XmasRoofs.COLOR
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if studs then
		local t = Instance.new("Texture")
		t.Name = "Studs"
		t.Texture = XmasRoofs.STUDS
		t.Face = Enum.NormalId.Top
		t.StudsPerTileU = 1
		t.StudsPerTileV = 1
		t.Parent = p
	end
	p.Parent = parent
	return p
end

-- Lumps along one edge of a slab. `face`: the roof face's middle (X along, Y out of the roof); the edge is at
-- `side` * (half the slab) along `axis` ("Z": the edge runs along X; "X": along Z).
local function lumps(parent: Instance, face: CFrame, half: Vector3, axis: string, side: number, L: Look, rng: Random)
	local length = if axis == "Z" then half.X * 2 else half.Z * 2
	local top = L.depth - XmasRoofs.SINK - 0.1
	local at = -length / 2 + between(rng, L.gap) / 2
	while at < length / 2 - 0.4 do
		local w = math.min(between(rng, L.width), length / 2 - at)
		if w >= 0.4 then
			local drop = between(rng, L.drop)
			local h = top + XmasRoofs.SINK + drop
			local y = top - h / 2
			local mid = at + w / 2
			local cf, size
			if axis == "Z" then
				cf = face * CFrame.new(mid, y, side * half.Z)
				size = V(w, h, L.thick)
			else
				cf = face * CFrame.new(side * half.X, y, mid)
				size = V(L.thick, h, w)
			end
			block(parent, "Lump", size, cf, false)
		end
		at += w + between(rng, L.gap)
	end
end

-- One slab of snow on a roof face. `face`: the face's middle, X along it, Y out of the roof. Lumps hang off the low
-- edge when `drip` (none when the face is level), or off all four edges when `dripAll`.
local function slab(parent: Instance, face: CFrame, lu: number, lv: number, L: Look, rng: Random, drip: boolean?, dripAll: boolean?): BasePart
	local size = V(lu + 2 * L.over, L.depth, lv + 2 * L.over)
	local p = block(parent, "Snow", size, face * CFrame.new(0, L.depth / 2 - XmasRoofs.SINK, 0), true)
	local half = size / 2
	if dripAll then
		lumps(parent, face, half, "Z", 1, L, rng)
		lumps(parent, face, half, "Z", -1, L, rng)
		lumps(parent, face, half, "X", 1, L, rng)
		lumps(parent, face, half, "X", -1, L, rng)
	elseif drip then
		local front = (face * CFrame.new(0, 0, -half.Z)).Position.Y
		local back = (face * CFrame.new(0, 0, half.Z)).Position.Y
		if math.abs(front - back) > 0.05 then
			lumps(parent, face, half, "Z", if front < back then -1 else 1, L, rng)
		end
	end
	return p
end

local function frame(along: Vector3, normal: Vector3): (Vector3, Vector3)
	local n = normal.Unit
	local u = (along - n * along:Dot(n)).Unit
	return u, n
end

-- A generated stall: one slab over all its awning stripes (they share one tilt), and a strip on the sign's top.
local function stall(out: Model, station: Model, rng: Random): number
	local awnings = {}
	for _, d in station:GetDescendants() do
		if d:IsA("BasePart") and d.Name == "Awning" and d.Transparency < 1 then
			table.insert(awnings, d)
		end
	end
	if #awnings == 0 then
		return 0
	end
	local ref = awnings[1].CFrame
	local x0, x1, z0, z1, top = math.huge, -math.huge, math.huge, -math.huge, -math.huge
	for _, a in awnings do
		local o = ref:ToObjectSpace(a.CFrame)
		assert(o.LookVector:Dot(Vector3.zAxis * -1) > 0.999 and o.UpVector.Y > 0.999, `XmasRoofs: {station.Name}'s awning stripes do not share one tilt`)
		x0, x1 = math.min(x0, o.X - a.Size.X / 2), math.max(x1, o.X + a.Size.X / 2)
		z0, z1 = math.min(z0, o.Z - a.Size.Z / 2), math.max(z1, o.Z + a.Size.Z / 2)
		top = math.max(top, o.Y + a.Size.Y / 2)
	end
	slab(out, ref * CFrame.new((x0 + x1) / 2, top, (z0 + z1) / 2), x1 - x0, z1 - z0, XmasRoofs.LOOK.stall, rng, true)
	local n = 1
	local signFrame = station:FindFirstChild("SignFrame", true)
	local sign = station:FindFirstChild("Sign", true)
	if signFrame and signFrame:IsA("BasePart") then
		local depth = if sign and sign:IsA("BasePart") then math.max(sign.Size.Z, signFrame.Size.Z) else signFrame.Size.Z
		slab(out, signFrame.CFrame * CFrame.new(0, signFrame.Size.Y / 2, 0), signFrame.Size.X, depth, XmasRoofs.LOOK.trim, rng)
		n += 1
	end
	return n
end

-- A modelled stand: its faces from XmasRoofs.STANDS, placed on the stand's own parts.
local function stand(out: Model, standModel: Model, faces: { Face }, rng: Random, faults: { string }): number
	local n = 0
	for _, f in faces do
		local part = standModel:FindFirstChild(f.part)
		if not (part and part:IsA("BasePart")) then
			table.insert(faults, `{standModel:GetFullName()} has no {f.part}`)
			continue
		end
		local d = part.Size - f.size
		if math.max(math.abs(d.X), math.abs(d.Y), math.abs(d.Z)) > 0.05 then
			-- the snow was measured on the mesh of 2026-12-18; a rebuilt stand needs measuring again
			table.insert(faults, `{part:GetFullName()} is {part.Size}, measured {f.size}: no snow on it`)
			continue
		end
		local u, nrm = frame(f.u, f.n)
		local face = part.CFrame * CFrame.fromMatrix(f.c, u, nrm)
		slab(out, face, f.lu, f.lv, XmasRoofs.LOOK[f.look], rng, f.drip)
		n += 1
	end
	return n
end

-- The Dig Tower's head: one slab as wide as the head's trim, lumps on all edges, low drifts on top.
local function tower(out: Model, towerModel: Model, rng: Random): number
	local head = towerModel:FindFirstChild("Head")
	assert(head and head:IsA("BasePart"), "XmasRoofs: the Dig Tower has no Head")
	local lu, lv = head.Size.X, head.Size.Z
	for _, d in towerModel:GetChildren() do
		if d:IsA("BasePart") and d.Name == "HeadTrim" then
			lu, lv = math.max(lu, d.Size.X), math.max(lv, d.Size.Z)
		end
	end
	local L = XmasRoofs.LOOK.tower
	local face = head.CFrame * CFrame.new(0, head.Size.Y / 2, 0)
	slab(out, face, lu, lv, L, rng, false, true)
	for _ = 1, XmasRoofs.DRIFTS do
		local size = V(between(rng, { 5, 9 }), between(rng, { 0.5, 0.8 }), between(rng, { 4, 8 }))
		local x = between(rng, { -(lu / 2 - size.X / 2 - 2), lu / 2 - size.X / 2 - 2 })
		local z = between(rng, { -(lv / 2 - size.Z / 2 - 2), lv / 2 - size.Z / 2 - 2 })
		block(out, "Drift", size, face * CFrame.new(x, L.depth - XmasRoofs.SINK + size.Y / 2 - 0.1, z), true)
	end
	return 1 + XmasRoofs.DRIFTS
end

-- Builds the roof snow into dressing.Roofs (replacing an earlier build). Returns a one-line report; faults (a stand
-- missing a part, or rebuilt since its roof was measured) are listed in it and that roof face gets no snow.
function XmasRoofs.apply(dressing: Instance, surface: Instance): string
	local old = dressing:FindFirstChild(XmasRoofs.FOLDER)
	if old then
		old:Destroy()
	end
	local folder = Instance.new("Folder")
	folder.Name = XmasRoofs.FOLDER
	folder:SetAttribute("Note", "Snow on the stalls, the stands and the Dig Tower (art/world/gen/XmasRoofs.luau).")
	local faults: { string } = {}
	local roofs, faces = 0, 0
	local stations = surface:FindFirstChild("Stations")
	assert(stations, "XmasRoofs: the hub has no Stations")
	local list = stations:GetChildren()
	table.sort(list, function(a, b)
		return a.Name < b.Name
	end)
	for _, station in list do
		if not station:IsA("Model") then
			continue
		end
		local out = Instance.new("Model")
		out.Name = "Snow_" .. station.Name
		local rng = Random.new(seedOf(station.Name))
		local kind = station:GetAttribute("Stand")
		local n = 0
		if typeof(kind) == "string" then
			local faceList = XmasRoofs.STANDS[kind]
			local standModel = station:FindFirstChild(kind)
			if faceList and standModel and standModel:IsA("Model") then
				n = stand(out, standModel, faceList, rng, faults)
			end
		else
			n = stall(out, station, rng)
		end
		if n > 0 then
			out.Parent = folder
			roofs += 1
			faces += n
		end
	end
	local towerModel = surface:FindFirstChild("DigTower")
	if towerModel and towerModel:IsA("Model") then
		local out = Instance.new("Model")
		out.Name = "Snow_DigTower"
		faces += tower(out, towerModel, Random.new(seedOf("DigTower")))
		out.Parent = folder
		roofs += 1
	else
		table.insert(faults, "the hub has no DigTower")
	end
	local parts = 0
	for _, d in folder:GetDescendants() do
		if d:IsA("BasePart") then
			parts += 1
		end
	end
	folder:SetAttribute("Parts", parts)
	folder.Parent = dressing
	dressing:SetAttribute("Roofs", parts)
	return string.format("roof snow: %d roofs, %d faces, %d parts, %d instances%s", roofs, faces, parts, #folder:GetDescendants() + 1,
		if #faults > 0 then "; FAULTS: " .. table.concat(faults, "; ") else "")
end

-- Checks a built set: every part is snow-coloured, anchored, casts no shadow and stays out of the way (no collide,
-- touch or query), and every roof is there. Returns "ROOF SNOW OK ..." or the faults.
function XmasRoofs.check(dressing: Instance, surface: Instance): string
	local folder = dressing:FindFirstChild(XmasRoofs.FOLDER)
	if not folder then
		return "ROOF SNOW MISSING: no " .. XmasRoofs.FOLDER .. " in " .. dressing:GetFullName()
	end
	local faults: { string } = {}
	local parts, textures = 0, 0
	for _, d in folder:GetDescendants() do
		if d:IsA("BasePart") then
			parts += 1
			if not d.Anchored or d.CanCollide or d.CanTouch or d.CanQuery or d.CastShadow or d.Color ~= XmasRoofs.COLOR then
				table.insert(faults, d:GetFullName() .. " has the wrong settings")
			end
		elseif d:IsA("Texture") then
			textures += 1
		end
	end
	local want = 0
	for _, station in (surface :: any).Stations:GetChildren() do
		local kind = station:GetAttribute("Stand")
		local snowy = if typeof(kind) == "string" then XmasRoofs.STANDS[kind] ~= nil else station:FindFirstChild("Awning", true) ~= nil
		if snowy then
			want += 1
			if not folder:FindFirstChild("Snow_" .. station.Name) then
				table.insert(faults, station.Name .. " has no snow")
			end
		end
	end
	if not folder:FindFirstChild("Snow_DigTower") then
		table.insert(faults, "the Dig Tower has no snow")
	end
	if folder:GetAttribute("Parts") ~= parts or dressing:GetAttribute("Roofs") ~= parts then
		table.insert(faults, "the Parts/Roofs attributes do not match the parts")
	end
	if #faults > 0 then
		return "ROOF SNOW FAULTS: " .. table.concat(faults, "; ")
	end
	return string.format("ROOF SNOW OK: %d stations and the tower, %d parts, %d stud textures", want, parts, textures)
end

return XmasRoofs
]==]
local function ck(s: string): (number, number)
	s = s:gsub("\r\n", "\n")
	local k = 0
	for i = 1, #s do
		k = (k * 31 + string.byte(s, i)) % 2147483647
	end
	return #s, k
end

local a, b = ck(SOURCE)
assert(a == LEN and b == SUM, string.format("the pasted text is %d/%d, the repo's is %d/%d: paste again", a, b, LEN, SUM))
local parent = game:GetService("ServerStorage"):FindFirstChild("WorldGen")
assert(parent, "no ServerStorage.WorldGen: stop and look")
local old = parent:FindFirstChild(NAME)
if old then
	local c, d = ck((old :: ModuleScript).Source)
	assert(c == LEN and d == SUM, string.format("ServerStorage.WorldGen.%s is already there (%d/%d), not the repo's: stop and ask", NAME, c, d))
	return string.format("ServerStorage.WorldGen.%s already there, unchanged: %d/%d", NAME, c, d)
end
local m = Instance.new("ModuleScript")
m.Name = NAME
m.Source = SOURCE
m.Parent = parent
local c, d = ck(m.Source)
assert(c == LEN and d == SUM, "written but reads back differently")
return string.format("ServerStorage.WorldGen.%s written: %d/%d", NAME, c, d)
