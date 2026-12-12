--!strict
-- Shared helpers for the REAL build (Phase 2): our tile on walls and tops, props made from block rows, kit models,
-- signs, a greedy mosaic and a chunked deploy. Edit time only; nothing here runs in a live game. Every stud and colour
-- comes from WorldConfig (Config.Tile, Config.Hub, Config.Shared, Config.B01, ...); the numbers left here are halves,
-- degrees-to-radians and loop counters.
--
-- How a Texture lies on a part (measured in Studio on 2026-11-30, probe scenes under _Test.Phase2Probe):
--   side faces  the pattern starts at the face's top-left corner as seen from outside; U runs to the right and V down.
--   top face    it starts at the part's +X, +Z corner; U runs towards -X and V towards -Z.
--   offsets     the texel at distance a from the start is a + OffsetStuds, so a positive offset moves the pattern
--               towards the start.
-- So an unrotated slab gets the world's checker with OffsetStudsU = (-xMax) mod 8 and OffsetStudsV = (-zMax) mod 8,
-- wherever it lies, and an upright wall gets rows on the world's 4-stud heights with OffsetStudsV = (-yTop) mod 8.
-- Status: run in Studio 2026-11-30.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Kit = require(script.Parent.Kit)

local Art = {}

-- ---------------------------------------------------------------------------------------------------------- tile

function Art.tile(cfg: any, part: BasePart, face: string, strong: boolean?, tileU: number?, offsetU: number?, offsetV: number?, tileV: number?): Texture
	local T = cfg.Tile
	local period = T.square * 2
	local tex = Instance.new("Texture")
	tex.Name = "Tile_" .. face
	tex.Face = (Enum.NormalId :: any)[face]
	tex.StudsPerTileU = tileU or period
	tex.StudsPerTileV = tileV or period
	tex.OffsetStudsU = offsetU or 0
	tex.OffsetStudsV = offsetV or 0
	tex.Texture = if strong then T.strong else T.soft
	tex.Parent = part
	return tex
end

-- The world's checker on the top of an unrotated part.
function Art.tileTop(cfg: any, part: BasePart, strong: boolean?): Texture
	local period = cfg.Tile.square * 2
	local xMax = part.Position.X - cfg.ORIGIN.X + part.Size.X / 2
	local zMax = part.Position.Z - cfg.ORIGIN.Z + part.Size.Z / 2
	return Art.tile(cfg, part, "Top", strong, nil, (-xMax) % period, (-zMax) % period)
end

-- A side face of an upright part: rows on the world's heights. `tileU` stretches the squares sideways (ring walls),
-- `along` is how far the part's left edge (seen from outside) lies from the start of the pattern it continues.
function Art.tileWall(cfg: any, part: BasePart, face: string, strong: boolean?, tileU: number?, along: number?): Texture
	local period = cfg.Tile.square * 2
	local top = part.Position.Y - cfg.ORIGIN.Y + part.Size.Y / 2
	local u = tileU or period
	return Art.tile(cfg, part, face, strong, u, (along or 0) % u, (-top) % period)
end

-- The tile width that puts a whole, even number of squares on one side of the ring at `apothem`, so the checker
-- closes round the ring by itself (4.213 studs on every ring at a multiple of 16; measured at 64 and 160).
function Art.ringTileU(cfg: any, apothem: number): number
	local side = Kit.halfSide(cfg, apothem) * 2
	local squares = math.max(2, math.round(side / cfg.Tile.square / 2) * 2)
	return side / squares * 2
end

-- ---------------------------------------------------------------------------------------------------------- rings

-- A ring band between two apothems, made of exact pieces (a box and two flat corner triangles per side), so
-- neighbours share an edge with no gap and no overlap: for anything whose top or underside is seen. `spec(side)` says what each side gets: "full" (a box and its two corner
-- triangles), "corners" (the triangles only), "skip", or a list of { from, to } stretches along the side to leave
-- open. With `stripes` a side's box is cut into that many pieces, every second one in the look `alt`.
-- Returns the boxes as { part, side, from, to } (from and to along the side, from its middle).
function Art.band(parent: Instance, cfg: any, name: string, inner: number, outer: number, yTop: number, height: number, look: any, spec: (number) -> any, stripes: number?, alt: any?): { any }
	local h1, h2 = Kit.halfSide(cfg, inner), Kit.halfSide(cfg, outer)
	local o = cfg.ORIGIN
	local made = {}
	for i = 0, cfg.PIT_SIDES - 1 do
		local s = spec(i)
		if s ~= "skip" then
			local angle = Kit.sideAngle(cfg, i)
			local d, t = Kit.dir(angle), Kit.tangent(angle)
			for _, sgn in { -1, 1 } do
				local a = o + d * inner + t * (h1 * sgn)
				local b = o + d * outer + t * (h1 * sgn)
				local c = o + d * outer + t * (h2 * sgn)
				local tri = Kit.triangle(parent, `{name}_{i}_{if sgn < 0 then "L" else "R"}`, a, b, c, o.Y + yTop, height, look)
				if look.collide then
					tri:SetAttribute("LF_Collide", true) -- a small piece of a walkable ring, not decor
				end
			end
			if s ~= "corners" then
				local cuts = if typeof(s) == "table" then s else {}
				local from, n = -h1, 0
				local function piece(a: number, b: number)
					if b - a > 0.01 then
						n += 1
						local count = if stripes then math.max(1, math.round((b - a) / (h1 * 2 / stripes))) else 1
						local w = (b - a) / count
						for k = 1, count do
							local mid = a + (k - 0.5) * w
							local lk = if alt and k % 2 == 0 then alt else look
							local p = Kit.box(parent, `{name}_{i}_{n}` .. (if count > 1 then `_{k}` else ""), Vector3.new(w, height, outer - inner), Kit.frame(cfg, angle, (inner + outer) / 2, yTop - height / 2, mid), lk)
							table.insert(made, { part = p, side = i, from = mid - w / 2, to = mid + w / 2 })
						end
					end
				end
				for _, cut in cuts do
					piece(from, cut[1])
					from = cut[2]
				end
				piece(from, h1)
			end
		end
	end
	return made
end

-- A ring of upright faces: one box per side whose pit-facing (+Z) face lies exactly on the polygon at `apothem` and
-- meets its neighbours at the corners; the box reaches `thickness` studs outward, where a thin wedge stays open
-- behind every corner (unseen from the pit). For cliffs, trims and backdrops. `spec(side)` returns "full", "skip" or
-- a list of { from, to } stretches along the side to leave open. Returns the boxes as { part, side, from, to }.
function Art.ringFace(parent: Instance, cfg: any, name: string, apothem: number, yTop: number, height: number, thickness: number, look: any, spec: ((number) -> any)?): { any }
	local half = Kit.halfSide(cfg, apothem)
	local made = {}
	for i = 0, cfg.PIT_SIDES - 1 do
		local s = if spec then spec(i) else "full"
		if s ~= "skip" then
			local angle = Kit.sideAngle(cfg, i)
			local cuts = if typeof(s) == "table" then s else {}
			local from, n = -half, 0
			local function piece(a: number, b: number)
				if b - a > 0.01 then
					n += 1
					local p = Kit.box(parent, `{name}_{i}` .. (if #cuts > 0 then `_{n}` else ""), Vector3.new(b - a, height, thickness), Kit.frame(cfg, angle, apothem + thickness / 2, yTop - height / 2, (a + b) / 2), look)
					table.insert(made, { part = p, side = i, from = a, to = b })
				end
			end
			for _, cut in cuts do
				piece(from, cut[1])
				from = cut[2]
			end
			piece(from, half)
		end
	end
	return made
end

-- ---------------------------------------------------------------------------------------------------------- blocks

export type Colors = { [string]: Color3 }

-- Builds block rows (see WorldConfig, "THE REAL BUILD") into `parent`, standing on the frame `base`.
-- `opts.accent` is the colour of rows flagged accent (and of the keys "accent" and "accentNeon"); `opts.shadow`
-- makes every block cast a shadow; `opts.kit` is written to each part's Kit attribute.
function Art.blocks(cfg: any, parent: Instance, base: CFrame, rows: { any }, colors: Colors, opts: any?): { BasePart }
	local o = opts or {}
	local made = {}
	for _, r in rows do
		local name: string, sx: number, sy: number, sz: number, x: number, y: number, z: number, key: string = r[1], r[2], r[3], r[4], r[5], r[6], r[7], r[8]
		local f = r[9] or {}
		local color = colors[key]
		if key == "second" then
			color = o.second or colors.cream
		elseif key == "accent" then
			color = o.accent or colors.cream
		elseif key == "accentNeon" then
			local a: Color3 = o.accent or colors.cream
			local k = cfg.Hub.neonScale
			color = Color3.new(a.R * k, a.G * k, a.B * k)
		end
		assert(color, `Art.blocks: no colour '{key}' for block '{name}'`)
		local cf = base * CFrame.new(x, y + sy / 2, z)
		if f.rot then
			cf = cf * CFrame.Angles(math.rad(f.rot[1]), math.rad(f.rot[2]), math.rad(f.rot[3]))
		end
		local part = Kit.box(parent, name, Vector3.new(sx, sy, sz), cf, {
			color = color,
			material = if f.neon then Enum.Material.Neon else nil,
			transparency = f.t,
			collide = f.collide == true,
			query = f.query == true,
			shadow = (f.shadow == true or o.shadow == true) and not f.neon,
			kit = o.kit,
		})
		if f.accent or key == "accent" or key == "accentNeon" then
			part:SetAttribute("Accent", if key == "accentNeon" then "neon" else "plain")
		end
		if f.soft then
			part:SetAttribute("Foliage", true) -- crowns and canopies may merge with each other (WorldChecks.propOverlaps)
		end
		if f.overlap then
			part:SetAttribute("LF_AllowOverlap", true)
		end
		if f.collide and math.max(sx, sy, sz) < 3 then
			part:SetAttribute("LF_Collide", true) -- small, but players stand on it or are stopped by it on purpose
		end
		if f.tile then
			for _, face in f.faces or { "Top" } do
				Art.tile(cfg, part, face, f.tile == "strong")
			end
		end
		table.insert(made, part)
	end
	return made
end

-- A model's pivot at the bottom centre of its bounding box, turned like `facing` (the toolkit's convention).
function Art.pivotBottom(model: Model, facing: CFrame)
	model.WorldPivot = facing
	local box, size = model:GetBoundingBox()
	model.WorldPivot = CFrame.new(box.Position - facing.UpVector * (size.Y / 2)) * facing.Rotation
end

function Art.model(name: string, kit: string?, biome: string?): Model
	local m = Instance.new("Model")
	m.Name = name
	if kit then
		m:SetAttribute("Kit", kit)
	end
	if biome then
		m:SetAttribute("Biome", biome)
	end
	return m
end

-- One prop model from block rows, standing on `base`.
function Art.prop(cfg: any, parent: Instance?, name: string, base: CFrame, rows: { any }, colors: Colors, opts: any?): Model
	local o = opts or {}
	local m = Art.model(name, o.kit or name, o.biome)
	Art.blocks(cfg, m, base, rows, colors, o)
	Art.pivotBottom(m, base)
	if o.float then
		m:SetAttribute("LF_AllowFloat", true)
	end
	m.Parent = parent
	return m
end

-- ---------------------------------------------------------------------------------------------------------- kits

-- ReplicatedStorage.WorldKit.<name>: the prop models a generator clones. Rebuilt from the config every time.
function Art.kitFolder(name: string): Folder
	local kits = ReplicatedStorage:FindFirstChild("WorldKit")
	if not kits then
		kits = Kit.folder(ReplicatedStorage, "WorldKit")
		kits:SetAttribute("Note", "World prop kits, built by art/world/gen from WorldConfig. Edit the config, not these.")
	end
	local old = kits:FindFirstChild(name)
	if old then
		old:Destroy()
	end
	return Kit.folder(kits, name)
end

function Art.buildKit(cfg: any, name: string, defs: { [string]: { any } }, colors: Colors, biome: string?, opts: any?): Folder
	local folder = Art.kitFolder(name)
	local names = {}
	for propName in defs do
		table.insert(names, propName)
	end
	table.sort(names)
	for _, propName in names do
		local o = table.clone(opts or {})
		o.kit = propName
		o.biome = biome
		Art.prop(cfg, folder, propName, CFrame.identity, defs[propName], colors, o)
	end
	return folder
end

-- A clone of a kit model, its bottom centre on `cf`, scaled.
-- A model scaled down can leave a part under the budget's 2 studs (LihFolkWorld.budgetReport: such a part should not
-- cast a shadow); that part's shadow is turned off here, as the prop kits' setup does for a part that small at scale 1.
-- (2026-12-12: the hub kit v2's small tree has a trunk just over 2 studs; the hub places it at 0.9 or so.)
Art.SMALL_SHADOW = 2
function Art.place(kit: Instance, name: string, cf: CFrame, parent: Instance, scale: number?): Model
	local template = kit:FindFirstChild(name)
	assert(template and template:IsA("Model"), `no kit model '{name}' in {kit:GetFullName()}`)
	local m = template:Clone()
	if scale and math.abs(scale - 1) > 1e-3 then
		m:ScaleTo(scale)
		if scale < 1 then
			for _, d in m:GetDescendants() do
				if d:IsA("BasePart") and d.CastShadow and math.max(d.Size.X, d.Size.Y, d.Size.Z) < Art.SMALL_SHADOW then
					d.CastShadow = false
				end
			end
		end
	end
	m:PivotTo(cf)
	m.Parent = parent
	return m
end

-- ---------------------------------------------------------------------------------------------------------- signs

-- Text on one face of a part. opts: color, stroke (Color3), font, pixels (per stud), distance, back (Color3),
-- pad (share of the face left free round the text), name.
function Art.sign(part: BasePart, face: string, text: string, opts: any?): TextLabel
	local o = opts or {}
	local gui = Instance.new("SurfaceGui")
	gui.Name = o.name or ("Sign_" .. face)
	gui.Face = (Enum.NormalId :: any)[face]
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = o.pixels or 20
	gui.LightInfluence = 0
	gui.MaxDistance = o.distance or 1000
	local label = Instance.new("TextLabel")
	label.Name = "Label"
	local pad = o.pad or 0.06
	label.Size = UDim2.fromScale(1 - pad * 2, 1 - pad * 2)
	label.Position = UDim2.fromScale(pad, pad)
	label.BackgroundTransparency = if o.back then 0 else 1
	if o.back then
		label.BackgroundColor3 = o.back
	end
	label.TextColor3 = o.color or Color3.fromRGB(40, 36, 30)
	label.TextScaled = true
	label.TextWrapped = true
	label.Font = o.font or Enum.Font.GothamBold
	label.Text = text
	if o.stroke then
		local stroke = Instance.new("UIStroke")
		stroke.Color = o.stroke
		stroke.Thickness = o.strokeThickness or 2
		stroke.Parent = label
	end
	label.Parent = gui
	gui.Parent = part
	return label
end

-- ---------------------------------------------------------------------------------------------------------- mosaic

-- Greedy rectangles over the cells i, j in -n .. n - 1 for which filled(i, j) is true: { { i, j, w, h }, ... }.
function Art.greedy(n: number, filled: (number, number) -> boolean): { { number } }
	local size = n * 2
	local grid = table.create(size * size, false)
	for j = -n, n - 1 do
		for i = -n, n - 1 do
			grid[(j + n) * size + (i + n) + 1] = filled(i, j)
		end
	end
	local rects = {}
	for j = 0, size - 1 do
		local i = 0
		while i < size do
			if grid[j * size + i + 1] then
				local w = 1
				while i + w < size and grid[j * size + i + w + 1] do
					w += 1
				end
				local h = 1
				while j + h < size do
					local whole = true
					for k = 0, w - 1 do
						if not grid[(j + h) * size + i + k + 1] then
							whole = false
							break
						end
					end
					if not whole then
						break
					end
					h += 1
				end
				for dj = 0, h - 1 do
					for k = 0, w - 1 do
						grid[(j + dj) * size + i + k + 1] = false
					end
				end
				table.insert(rects, { i - n, j - n, w, h })
				i += w
			else
				i += 1
			end
		end
	end
	return rects
end

-- Slabs for those rectangles: cell (i, j) covers x from i * cell and z from j * cell, relative to ORIGIN.
function Art.mosaic(cfg: any, parent: Instance, name: string, rects: { { number } }, cell: number, yTop: number, thickness: number, look: any, strong: boolean?): { Part }
	local list = {}
	for index, r in rects do
		local size = Vector3.new(r[3] * cell, thickness, r[4] * cell)
		local centre = cfg.ORIGIN + Vector3.new((r[1] + r[3] / 2) * cell, yTop - thickness / 2, (r[2] + r[4] / 2) * cell)
		local part = Kit.box(parent, `{name}_{index}`, size, CFrame.new(centre), look)
		if look.tile ~= false then
			Art.tileTop(cfg, part, strong)
		end
		table.insert(list, part)
	end
	return list
end

-- Distance from the origin of the XZ plane to the nearest point of the square cell (i, j) of side `cell`.
function Art.cellNear(i: number, j: number, cell: number): number
	local x = math.clamp(0, i * cell, (i + 1) * cell)
	local z = math.clamp(0, j * cell, (j + 1) * cell)
	return math.sqrt(x * x + z * z)
end

-- ---------------------------------------------------------------------------------------------------------- deploy

function Art.tag(inst: Instance, tag: string)
	CollectionService:AddTag(inst, tag)
end

-- Empties `target` (a folder this build owns) and moves the children of `built` into it, one child at a time with a
-- yield between them, so no single parenting step is large. Returns the number of instances now under the target.
function Art.deploy(target: Instance, built: Instance): number
	for _, child in target:GetChildren() do
		child:Destroy()
	end
	task.wait()
	for name, value in built:GetAttributes() do
		target:SetAttribute(name, value)
	end
	for _, child in built:GetChildren() do
		local n = #child:GetDescendants()
		if n > 1500 and (child:IsA("Folder") or child:IsA("Model")) and not child:IsA("Model") then
			-- a big folder: make it first, then move its children over one by one
			local shell = Instance.new("Folder")
			shell.Name = child.Name
			for name, value in child:GetAttributes() do
				shell:SetAttribute(name, value)
			end
			shell.Parent = target
			for _, grand in child:GetChildren() do
				grand.Parent = shell
				task.wait()
			end
			child:Destroy()
		else
			child.Parent = target
		end
		task.wait()
	end
	built:Destroy()
	return #target:GetDescendants()
end

return Art
