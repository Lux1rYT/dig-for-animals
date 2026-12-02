--!nocheck
-- PropKitSetup: makes the prop kit's templates, the finished props a generator or a builder clones.
--
--   local S = require(PropKitSetup)            -- with PropKitData beside it (or pass the data table)
--   S.run({ root = <the import> })              -- from the 3D Importer's import of out/PropKit.glb (finds its meshes by name)
--   S.fromAssets({ ids = <name -> mesh id>, image = <stud image id> })   -- or from the uploaded asset ids, in any place
--   print(S.check())                            -- re-measures every template against PropKitData ("" = clean)
--   S.assetIds("Templates")                     -- the ids of a set-up kit, for studio/asset_ids.json
-- A biome's kit: add data = require(PropKitData_<Key>) and kit = "<Key>" to each call.
--
-- Writes ServerStorage.PropKit.<kit> (the hub's kit is "Templates"): a Model per prop, pivot at the middle of its
-- footprint on the ground, front = -Z (LookVector), parts placed from PropKitData whatever the importer did to the
-- axes. Every part gets its colour; studded parts share ONE SurfaceAppearance (the stud image as ColorMap, AlphaMode
-- Overlay, so MeshPart.Color shows through; TextureID cleared, which would draw clear pixels black); glow parts are
-- Neon. Collision is what PropKitData says: in the hub's kit only the fence posts and rails collide (the gate gets
-- unseen boxes from the hub's swap). Nothing in an import is deleted or moved; an existing kit folder is kept as
-- PropKit.Previous<kit>.
-- The hub's budget rules are applied here (LihFolkWorld.budgetReport): a part under 2 studs casts no shadow, and a
-- colliding part under 3 studs carries LF_Collide (it collides on purpose). Shadows follow the hub's own habit: a
-- prop casts one or not (setup.shadow; the block fence's rails never did), a flat sheet never does, and a prop can
-- leave colours out (setup.no_shadow: a fence post's cap, whose shadow lies inside the post's own).
-- Status: run in Studio 2026-12-02 on the five real imports (PropKit_Preview.rbxl; every check clean); fromAssets and
-- assetIds added 2026-12-02 for the hub swap.

local ServerStorage = game:GetService("ServerStorage")
local AssetService = game:GetService("AssetService")

local S = {}

S.SMALL_SHADOW = 2 -- studs: a part whose longest side is under this casts no shadow
S.FLAT = 0.05 -- studs: a part thinner than this is a flat sheet (a barrel's lid) and casts no shadow
S.SMALL_COLLIDER = 3 -- studs: a colliding part whose longest side is under this is marked LF_Collide

local function data()
	local d = script.Parent:FindFirstChild("PropKitData")
	assert(d, "PropKitData is not beside PropKitSetup")
	return require(d)
end

local function has(list, key)
	return list ~= nil and table.find(list, key) ~= nil
end

local function v3(t)
	return Vector3.new(t[1], t[2], t[3])
end

-- every imported MeshPart named like a kit part, under root; refuses doubles (two imports) unless root narrows it
local function findParts(D, root)
	local want = {}
	for prop, p in D.props do
		for _, part in p.parts do
			want[part.name] = { prop = prop, part = part }
		end
	end
	local found, doubles = {}, {}
	for _, d in root:GetDescendants() do
		if d:IsA("MeshPart") and want[d.Name] and d:FindFirstAncestor("PropKit") == nil and d:GetAttribute("PropKit") == nil then
			if found[d.Name] then
				table.insert(doubles, d.Name)
			end
			found[d.Name] = d
		end
	end
	local missing = {}
	for name in want do
		if not found[name] then
			table.insert(missing, name)
		end
	end
	return found, want, missing, doubles
end

-- the importer's turn: identity or half a turn about Y, whichever puts every part where PropKitData says
local function turn(D, found)
	local best
	for _, R in { CFrame.identity, CFrame.Angles(0, math.pi, 0) } do
		local worst = 0
		for _, p in D.props do
			if #p.parts >= 2 then
				local first = found[p.parts[1].name]
				local origin = first.Position - R:VectorToWorldSpace(v3(p.parts[1].centre))
				for _, part in p.parts do
					local at = found[part.name].Position
					local want = origin + R:VectorToWorldSpace(v3(part.centre))
					worst = math.max(worst, (at - want).Magnitude)
				end
			end
		end
		if best == nil or worst < best.err then
			best = { R = R, err = worst }
		end
	end
	return best.R, best.err
end

local function studImage(found)
	local counts = {}
	for _, mp in found do
		local id = mp.TextureID
		local sa = mp:FindFirstChildOfClass("SurfaceAppearance")
		if (id == nil or id == "") and sa then
			id = sa.ColorMap
		end
		if id and id ~= "" then
			counts[id] = (counts[id] or 0) + 1
		end
	end
	local best, n = nil, 0
	for id, c in counts do
		if c > n then
			best, n = id, c
		end
	end
	return best
end

local function studsOf(image)
	local studs = Instance.new("SurfaceAppearance")
	studs.Name = "Studs"
	studs.ColorMap = image
	studs.AlphaMode = Enum.AlphaMode.Overlay
	return studs
end

local function fidelityOf(setup, part)
	local name = setup.fidelity and setup.fidelity[part.key]
	return if name then Enum.CollisionFidelity[name] else Enum.CollisionFidelity.Box
end

-- Whether a part casts a shadow: its prop does, and the part is not glowing, small, a flat sheet or of a colour the
-- prop leaves out.
local function castsShadow(size, part, setup)
	local longest = math.max(size.X, size.Y, size.Z)
	local thinnest = math.min(size.X, size.Y, size.Z)
	return setup.shadow == true and part.kind ~= "neon" and longest >= S.SMALL_SHADOW and thinnest >= S.FLAT and not has(setup.no_shadow, part.key)
end

-- One part of a template as the kit wants it: flags, colour, material, studs, the attributes the hub reads.
local function dress(mp, part, setup, studs)
	for _, c in mp:GetChildren() do
		c:Destroy() -- an importer's SurfaceAppearance or other children
	end
	local longest = math.max(mp.Size.X, mp.Size.Y, mp.Size.Z)
	mp.Name = part.name
	mp.Anchored = true
	mp.CanTouch = false
	mp.CanQuery = false
	mp.CanCollide = has(setup.collide, part.key)
	mp.TextureID = ""
	mp.Color = Color3.fromRGB(part.color[1], part.color[2], part.color[3])
	mp.CastShadow = castsShadow(mp.Size, part, setup)
	mp.Transparency = part.transparency or 0
	pcall(function()
		mp.DoubleSided = false
	end)
	if part.kind == "neon" then
		mp.Material = Enum.Material.Neon
	else
		mp.Material = Enum.Material.SmoothPlastic
		if part.studded then
			studs:Clone().Parent = mp
		end
	end
	local fidelity = fidelityOf(setup, part)
	if mp.CollisionFidelity ~= fidelity then
		local ok = pcall(function()
			mp.CollisionFidelity = fidelity
		end)
		if not ok then
			mp:SetAttribute("CollisionFidelityWanted", fidelity.Name)
		end
	end
	if mp.CanCollide and longest < S.SMALL_COLLIDER then
		mp:SetAttribute("LF_Collide", true) -- small, but players are stopped by it on purpose (a fence post's cap)
	end
	if has(setup.foliage, part.key) then
		mp:SetAttribute("Foliage", true)
	end
	if has(setup.accent, part.key) then
		mp:SetAttribute("Accent", "plain")
	end
	mp:SetAttribute("ColourKey", part.key)
end

local function newModel(prop, p)
	local m = Instance.new("Model")
	m.Name = prop
	m:SetAttribute("Kit", prop)
	m:SetAttribute("PropKit", 1)
	m:SetAttribute("FootprintX", p.size[1])
	m:SetAttribute("FootprintZ", p.size[3])
	m:SetAttribute("Height", p.size[2])
	return m
end

-- A landmark's own light (the Great Blossom Tree's glow under its crown), on an invisible anchor; then the pivot.
local function finish(m, setup)
	if setup.light then
		local L = setup.light
		local anchor = Instance.new("Part")
		anchor.Name = "LightAnchor"
		anchor.Size = Vector3.new(0.2, 0.2, 0.2)
		anchor.Transparency = 1
		anchor.Anchored, anchor.CanCollide, anchor.CanQuery, anchor.CanTouch, anchor.CastShadow = true, false, false, false, false
		anchor.CFrame = CFrame.new(L.at[1], L.at[2], -L.at[3]) -- along, up, towards the pit (the front, -Z)
		local light = Instance.new("PointLight")
		light.Range = L.range
		light.Brightness = L.brightness
		light.Color = if L.color then Color3.fromRGB(L.color[1], L.color[2], L.color[3]) else Color3.fromRGB(255, 198, 90)
		light.Shadows = false
		light.Parent = anchor
		anchor.Parent = m
	end
	m.WorldPivot = CFrame.identity
end

local function kitFolder()
	local kit = ServerStorage:FindFirstChild("PropKit") or Instance.new("Folder")
	kit.Name = "PropKit"
	kit:SetAttribute("Note", "World prop kit from art/world/props_stud (Blender). Its folders are rebuilt by PropKitSetup (run or fromAssets).")
	kit.Parent = ServerStorage
	return kit
end

-- The staging folder becomes the kit; a kit of that name already there is kept as Previous<name>.
local function install(kit, storeName, staging)
	local old = kit:FindFirstChild(storeName)
	if old then
		local prev = kit:FindFirstChild("Previous" .. storeName)
		if prev then
			prev:Destroy()
		end
		old.Name = "Previous" .. storeName
	end
	staging.Name = storeName
	staging.Parent = kit
end

function S.run(opts)
	opts = opts or {}
	local D = opts.data or data()
	local root = opts.root or workspace
	local found, want, missing, doubles = findParts(D, root)
	assert(#missing == 0, "not in the import: " .. table.concat(missing, ", "))
	assert(#doubles == 0, "found twice (two imports?), pass root = the import: " .. table.concat(doubles, ", "))
	local R, err = turn(D, found)
	assert(err < 0.05, string.format("the parts do not sit where PropKitData says (off by %.3f studs)", err))
	local image = opts.image or studImage(found)
	assert(image, "no stud image on the import (TextureID or SurfaceAppearance.ColorMap); pass opts.image")

	local kit = kitFolder()
	local storeName = opts.kit or "Templates" -- the hub's kit is "Templates"; a biome's kit is its key ("BlossomValley")
	local staging = Instance.new("Folder")
	local studs = studsOf(image)

	local count = 0
	for prop, p in D.props do
		local m = newModel(prop, p)
		local first = found[p.parts[1].name]
		local origin = first.Position - R:VectorToWorldSpace(v3(p.parts[1].centre))
		local frame = CFrame.new(origin) * R
		for _, part in p.parts do
			local src = found[part.name]
			local mp = src:Clone()
			mp.CFrame = frame:ToObjectSpace(src.CFrame) -- relative to the prop's origin; the template sits at the identity
			dress(mp, part, p.setup, studs)
			mp.Parent = m
		end
		finish(m, p.setup)
		m.Parent = staging
		count += 1
	end
	install(kit, storeName, staging)
	return {
		templates = count,
		turn = if R == CFrame.identity then "none" else "half turn about Y",
		placementError = err,
		image = image,
		store = staging:GetFullName(),
	}
end

-- The same templates from the uploaded asset ids (studio/asset_ids.json), for a place that never had the import: the
-- world place, a test copy. opts.ids maps every part name to its mesh id, opts.image is the stud image's id. Each
-- mesh is fetched from Roblox (AssetService:CreateMeshPartAsync, which also takes the collision shape), so the work is
-- done in slices: a call stops after opts.seconds (default 30) and returns done = false; call again until done. The
-- unfinished kit waits in ServerStorage.PropKit._Building_<kit>.
function S.fromAssets(opts)
	opts = opts or {}
	local D = opts.data or data()
	local ids, image = opts.ids, opts.image
	assert(type(ids) == "table" and type(image) == "string", "fromAssets needs opts.ids (part name -> mesh id) and opts.image (the stud image id)")
	local missing = {}
	for _, p in D.props do
		for _, part in p.parts do
			if not ids[part.name] then
				table.insert(missing, part.name)
			end
		end
	end
	assert(#missing == 0, "no asset id for: " .. table.concat(missing, ", "))
	local kit = kitFolder()
	local storeName = opts.kit or "Templates"
	local stagingName = "_Building_" .. storeName
	local staging = kit:FindFirstChild(stagingName) or Instance.new("Folder")
	staging.Name = stagingName
	staging.Parent = kit
	local studs = studsOf(image)
	local started, built, left = os.clock(), 0, 0
	local names = {}
	for prop in D.props do
		table.insert(names, prop)
	end
	table.sort(names)
	for _, prop in names do
		local p = D.props[prop]
		if staging:FindFirstChild(prop) then
			continue
		end
		if os.clock() - started > (opts.seconds or 30) then
			left += 1
			continue
		end
		local m = newModel(prop, p)
		for _, part in p.parts do
			local mp = AssetService:CreateMeshPartAsync(Content.fromUri(ids[part.name]), { CollisionFidelity = fidelityOf(p.setup, part) })
			local want = v3(part.size)
			local off = (mp.Size - want).Magnitude
			assert(off < 0.05, string.format("%s: the mesh behind %s is %s, PropKitData says %s", part.name, ids[part.name], tostring(mp.Size), tostring(want)))
			mp.CFrame = CFrame.new(v3(part.centre))
			dress(mp, part, p.setup, studs)
			mp.Parent = m
		end
		finish(m, p.setup)
		m.Parent = staging -- only whole props are kept, so a cut-off call leaves nothing half made
		built += 1
	end
	if left > 0 then
		return { done = false, built = built, left = left }
	end
	install(kit, storeName, staging)
	return { done = true, built = built, templates = #staging:GetChildren(), image = image, store = staging:GetFullName() }
end

-- The ids of a set-up kit: { image = <stud image id>, meshes = { <part name> = <mesh id> } }.
function S.assetIds(storeName)
	local store = ServerStorage:FindFirstChild("PropKit") and ServerStorage.PropKit:FindFirstChild(storeName or "Templates")
	assert(store, "no ServerStorage.PropKit." .. (storeName or "Templates"))
	local out = { image = nil, meshes = {} }
	for _, d in store:GetDescendants() do
		if d:IsA("MeshPart") then
			assert(out.meshes[d.Name] == nil or out.meshes[d.Name] == d.MeshId, d.Name .. " has two different meshes")
			out.meshes[d.Name] = d.MeshId
			local sa = d:FindFirstChildOfClass("SurfaceAppearance")
			if sa then
				assert(out.image == nil or out.image == sa.ColorMap, "two different stud images in " .. store.Name)
				out.image = sa.ColorMap
			end
		end
	end
	return out
end

-- Re-measures every template against PropKitData: part sizes, places, colours, studs, collision and the budget
-- rules. Returns the problems as text ("" = clean).
function S.check(opts)
	opts = opts or {}
	local D = opts.data or data()
	local storeName = opts.kit or "Templates"
	local store = ServerStorage:FindFirstChild("PropKit") and ServerStorage.PropKit:FindFirstChild(storeName)
	assert(store, "no ServerStorage.PropKit." .. storeName .. ": run S.run or S.fromAssets first")
	local problems = {}
	local function bad(s)
		table.insert(problems, s)
	end
	for prop, p in D.props do
		local m = store:FindFirstChild(prop)
		if not m then
			bad(prop .. ": no template")
			continue
		end
		for _, part in p.parts do
			local mp = m:FindFirstChild(part.name)
			if not mp then
				bad(part.name .. ": missing")
				continue
			end
			local dc = (mp.Position - v3(part.centre)).Magnitude
			if dc > 0.05 then
				bad(string.format("%s: %.2f studs from its place", part.name, dc))
			end
			local size = v3(part.size)
			local ds = math.abs(mp.Size.X - size.X) + math.abs(mp.Size.Y - size.Y) + math.abs(mp.Size.Z - size.Z)
			if ds > 0.05 then
				bad(string.format("%s: size %s, want %s", part.name, tostring(mp.Size), tostring(size)))
			end
			local want = Color3.fromRGB(part.color[1], part.color[2], part.color[3])
			if (Vector3.new(mp.Color.R, mp.Color.G, mp.Color.B) - Vector3.new(want.R, want.G, want.B)).Magnitude > 0.01 then
				bad(part.name .. ": colour")
			end
			local sa = mp:FindFirstChildOfClass("SurfaceAppearance")
			if part.studded and part.kind ~= "neon" and not sa then
				bad(part.name .. ": no studs")
			end
			if mp.TextureID ~= "" then
				bad(part.name .. ": TextureID set (draws black)")
			end
			if mp.CanCollide ~= has(p.setup.collide, part.key) then
				bad(part.name .. ": collision")
			end
			if not mp.Anchored then
				bad(part.name .. ": not anchored")
			end
			local longest = math.max(mp.Size.X, mp.Size.Y, mp.Size.Z)
			if mp.CastShadow ~= castsShadow(mp.Size, part, p.setup) then
				bad(string.format("%s: CastShadow is %s, the kit's rules say %s (set the kit up again)", part.name, tostring(mp.CastShadow), tostring(not mp.CastShadow)))
			end
			if mp.CanCollide and longest < S.SMALL_COLLIDER and mp:GetAttribute("LF_Collide") ~= true then
				bad(part.name .. ": a small colliding part without LF_Collide")
			end
			if mp.CollisionFidelity ~= fidelityOf(p.setup, part) then
				bad(part.name .. ": collision shape " .. mp.CollisionFidelity.Name)
			end
		end
	end
	return table.concat(problems, "\n")
end

return S
