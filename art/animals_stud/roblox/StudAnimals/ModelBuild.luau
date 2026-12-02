-- ModelBuild: builds a stud animal from its Data module (exported from Blender by art/animals_stud).
-- Based on the LihFolk stud-voxel pack's references/roblox/ModelBuild.luau. Dig for Animals changes (2026-12-01):
--   * eye, glow and other small detail parts get Smooth surfaces on all six faces. A new Part starts with a Studs top
--     and an Inlet bottom, so the pack's version left a stud on top of every eye and nose.
--   * detail and glow parts cast no shadow; the model carries Title / Rarity / Tier / Move / Scale attributes.
-- One Part per box (native square studs on all six faces of the big parts, Neon for glow colours), welded to an
-- invisible "bone part". Bone parts are chained with Motor6D (folder Joints); ModelAnimator writes Motor6D.Transform.
-- Front of the animal = the Root part's LookVector (-Z). Only Root is anchored.
--   * an optional scale builds the whole animal bigger or smaller. Studs stay one stud.
--   * optional smoothBelow (2026-12-02): parts whose two shorter sides are under this many studs get no studs
--     (an animal built small for its true size would show only slices of studs on them).
--   * optional groups (2026-12-02) change proportions: { head = 1.2, tail = 1.15 } makes the head and everything on it
--     1.2 times bigger around the neck joint and each tail 1.15 times bigger around its root. A key matches a bone
--     of that name or that name followed by a number or ".L"/".R" (leg = leg.L, leg1.R; tail = tail1..9). In a chain
--     (tail1 > tail2 > tail3) the factor is applied once, at the first bone. Afterwards the animal is put back on the
--     ground at the height it was designed for.
-- Usage: local build = require(ModelBuild); local model = build(require(Data.Fox), CFrame.new(0, 0, 0), "Fox"); model.Parent = workspace
-- For a size and a mutation use Variants.build instead.
-- Status: run in Studio (Edit) in art/animals_stud/studio/StudAnimals_Preview.rbxl, 2026-12-01 and (groups) 2026-12-02.
-- Not play-tested in the game.
local FACES = { "TopSurface", "BottomSurface", "FrontSurface", "BackSurface", "LeftSurface", "RightSurface" }
local DEFAULT_GLOW = { EY = true, IC = true, GL = true, GO = true, GP = true }
local DEFAULT_NOSTUD = { EY = true, IR = true, WH = true, SH = true, PU = true } -- eyes are never studded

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

local function factorFor(groups, bone: string, parent: string?): number
	local f = 1
	for key, value in groups do
		if matches(bone, key) and not (parent and matches(parent, key)) then
			f *= value
		end
	end
	return f
end

-- half of a box's height in root space
local function halfHeight(size: Vector3, xv: Vector3, yv: Vector3, zv: Vector3): number
	return (math.abs(xv.Y) * size.X + math.abs(yv.Y) * size.Y + math.abs(zv.Y) * size.Z) / 2
end

return function(data, place: CFrame, name: string?, glow: { [string]: boolean }?, scale: number?, groups: { [string]: number }?, smoothBelow: number?)
	glow = glow or data.Glow or DEFAULT_GLOW
	local s = scale or 1
	local noStud = data.NoStud or DEFAULT_NOSTUD
	local model = Instance.new("Model")
	model.Name = name or "Animal"
	for _, key in { "Title", "Rarity", "Tier", "Move" } do
		if data[key] then
			model:SetAttribute(key, data[key])
		end
	end
	model:SetAttribute("Scale", s)

	-- where every bone ends up and how much bigger its own boxes are (1 everywhere without groups)
	local rest, at, grow = {}, {}, {}
	for _, b in data.Bones do -- parents always come before their children
		local boneName, parentName, pos = b[1], b[2], b[3]
		local parentGrow = parentName and grow[parentName] or 1
		rest[boneName] = pos
		grow[boneName] = parentGrow * (if groups then factorFor(groups, boneName, parentName) else 1)
		at[boneName] = (parentName and at[parentName] or Vector3.zero) + (pos - (parentName and rest[parentName] or Vector3.zero)) * s * parentGrow
	end
	if groups then -- back onto the ground: the lowest point returns to the height it was designed at
		local designed, now = math.huge, math.huge
		for _, bx in data.Boxes do
			local bone, size, pos, xv, yv, zv = bx[1], bx[3], bx[4], bx[5], bx[6], bx[7]
			local h = halfHeight(size, xv, yv, zv)
			designed = math.min(designed, pos.Y - h)
			now = math.min(now, (at[bone] + (pos - rest[bone]) * s * grow[bone]).Y - h * s * grow[bone])
		end
		local lift = Vector3.new(0, designed * s - now, 0)
		for boneName, p in at do
			at[boneName] = p + lift
		end
	end

	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.one
	root.Transparency = 1
	root.Anchored = true
	root.CanCollide, root.CanQuery, root.CanTouch = false, false, false
	root.CFrame = place
	root.Parent = model
	model.PrimaryPart = root

	local joints = Instance.new("Folder")
	joints.Name = "Joints"
	joints.Parent = model

	local bones = {}
	for _, b in data.Bones do
		local boneName, parentName = b[1], b[2]
		local pos = at[boneName]
		local p = Instance.new("Part")
		p.Name = "B_" .. boneName
		p.Size = Vector3.one * 0.4
		p.Transparency = 1
		p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
		p.CastShadow = false
		p.Massless = true
		p.CFrame = place * CFrame.new(pos)
		p.Parent = model
		bones[boneName] = p

		local m = Instance.new("Motor6D")
		m.Name = boneName
		m.Part0 = parentName and bones[parentName] or root
		m.Part1 = p
		m.C0 = CFrame.new(pos - (parentName and at[parentName] or Vector3.zero))
		m:SetAttribute("Parent", parentName or "")
		m:SetAttribute("BaseC0", m.C0.Position)
		m.Parent = joints
	end

	for _, bx in data.Boxes do
		local bone, k, size, pos, xv, yv, zv = table.unpack(bx)
		local g = s * grow[bone]
		size, pos = size * g, at[bone] + (pos - rest[bone]) * g
		local cf = CFrame.fromMatrix(pos, xv, yv, zv)
		local shape = bx[8] -- nil = box, "Wedge" = WedgePart, "Cyl" = cylinder (axis = local X)
		local p = Instance.new(shape == "Wedge" and "WedgePart" or "Part")
		if shape == "Cyl" then
			p.Shape = Enum.PartType.Cylinder
		end
		p.Name = k
		p.Size = size
		p.CFrame = place * cf
		p.Color = Color3.fromHex(data.Colors[k])
		local studded = not glow[k] and not noStud[k]
		local body = studded
		if studded and smoothBelow then -- a part too small to show a whole stud on any face stays plain
			local big = math.max(size.X, size.Y, size.Z)
			local mid = size.X + size.Y + size.Z - big - math.min(size.X, size.Y, size.Z)
			if mid < smoothBelow then
				studded = false
			end
		end
		p.Material = if glow[k] then Enum.Material.Neon elseif studded then Enum.Material.Plastic else Enum.Material.SmoothPlastic
		for _, f in FACES do
			p[f] = if studded then Enum.SurfaceType.Studs else Enum.SurfaceType.Smooth
		end
		p.CastShadow = body
		p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
		p.Massless = true
		p:SetAttribute("BaseSize", size)
		local w = Instance.new("Weld")
		w.Part0 = bones[bone]
		w.Part1 = p
		w.C0 = CFrame.new(at[bone]):Inverse() * cf -- bone parts are world-aligned at rest
		w:SetAttribute("BaseOffset", w.C0.Position)
		w.Parent = p
		p.Parent = model
	end
	return model
end
