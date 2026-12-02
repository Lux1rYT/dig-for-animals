--!nocheck
-- PropKitPreview: shows the Blender prop kit in Studio BEFORE anything is imported or uploaded. It builds every prop
-- from build.py's mesh data (out/studio/<Prop>.json) as EditableMesh MeshParts, with the stud overlay as an
-- EditableImage in an Overlay SurfaceAppearance: the same look the imported kit gets from PropKitSetup.
-- Edit mode only; EditableMeshes and EditableImages are not saved with the place.
--
-- Load it from a local file server (art/world/props_stud served on 127.0.0.1) into a ModuleScript, then:
--   local P = require(module)
--   local kit = P.load("http://127.0.0.1:8791", { "TreeL", "FencePost", ... })   -- name -> function that builds one
--   P.lineup(kit, CFrame.new(20000, 0, 20000))                                   -- a row in Workspace._PropKitPreview
--   P.swapInPlace(kit, workspace.World)    -- puts a copy on every hub model of the same Kit name and hides the old one
--   P.restore()                            -- shows the old models again and removes the copies
-- Status: written 2026-12-02.

local AssetService = game:GetService("AssetService")
local HttpService = game:GetService("HttpService")
local ServerStorage = game:GetService("ServerStorage")

local P = {}

local function get(url: string): string
	local was = HttpService.HttpEnabled
	HttpService.HttpEnabled = true
	local ok, body = pcall(HttpService.GetAsync, HttpService, url)
	HttpService.HttpEnabled = was
	assert(ok, body)
	return body
end

local function image(base: string)
	local body = get(base .. "/StudOverlay.hex")
	local nl = string.find(body, "\n")
	local w, h = string.match(string.sub(body, 1, nl - 1), "(%d+) (%d+)")
	w, h = tonumber(w), tonumber(h)
	local hex = string.sub(body, nl + 1)
	local buf = buffer.create(w * h * 4)
	for i = 0, w * h * 4 - 1 do
		buffer.writeu8(buf, i, tonumber(string.sub(hex, i * 2 + 1, i * 2 + 2), 16))
	end
	local img = AssetService:CreateEditableImage({ Size = Vector2.new(w, h) })
	img:WritePixelsBuffer(Vector2.zero, Vector2.new(w, h), buf)
	return img
end

local function meshPart(part: any): MeshPart
	local em = AssetService:CreateEditableMesh()
	local v, uv, t, n = part.v, part.uv, part.t, part.n
	local ids, uvIds = {}, {}
	for i = 0, #v // 3 - 1 do
		ids[i] = em:AddVertex(Vector3.new(v[i * 3 + 1], v[i * 3 + 2], v[i * 3 + 3]))
		uvIds[i] = em:AddUV(Vector2.new(uv[i * 2 + 1], uv[i * 2 + 2]))
	end
	for k = 0, #t // 3 - 1 do
		local a, b, c = t[k * 3 + 1], t[k * 3 + 2], t[k * 3 + 3]
		local f = em:AddTriangle(ids[a], ids[b], ids[c])
		em:SetFaceUVs(f, { uvIds[a], uvIds[b], uvIds[c] })
		local q = k // 2 -- two triangles per quad, one normal per quad
		local nid = em:AddNormal(Vector3.new(n[q * 3 + 1], n[q * 3 + 2], n[q * 3 + 3]))
		em:SetFaceNormals(f, { nid, nid, nid })
	end
	return AssetService:CreateMeshPartAsync(Content.fromObject(em))
end

local function has(list: { string }?, key: string): boolean
	return list ~= nil and table.find(list, key) ~= nil
end

-- One prop as a Model: pivot at the middle of its footprint on the ground, front = -Z (LookVector).
local function build(data: any, sa: SurfaceAppearance): Model
	local m = Instance.new("Model")
	m.Name = data.name
	m:SetAttribute("Kit", data.name)
	m:SetAttribute("PropKit", "preview")
	local setup = data.setup
	for _, part in data.parts do
		local mp = meshPart(part)
		mp.Name = part.name
		mp.Anchored = true
		mp.CanTouch = false
		mp.CanQuery = false
		mp.CanCollide = has(setup.collide, part.key)
		mp.CastShadow = setup.shadow == true and part.kind ~= "neon"
		mp.Transparency = part.transparency or 0
		mp.Color = Color3.fromRGB(part.color[1], part.color[2], part.color[3])
		if part.kind == "neon" then
			mp.Material = Enum.Material.Neon
		else
			mp.Material = Enum.Material.SmoothPlastic
			if part.studded then
				sa:Clone().Parent = mp
			end
		end
		if has(setup.foliage, part.key) then
			mp:SetAttribute("Foliage", true)
		end
		if has(setup.accent, part.key) then
			mp:SetAttribute("Accent", "plain")
		end
		mp.CFrame = CFrame.new(part.centre[1], part.centre[2], part.centre[3])
		mp.Parent = m
	end
	m.WorldPivot = CFrame.identity
	return m
end

local DATA, SA = {}, nil

-- Fetches the mesh data and the stud image. Returns a kit: name -> function() that builds a fresh Model (copies of
-- EditableMesh MeshParts are not made by cloning: a lineup of clones left one Studio window drawing nothing).
-- dir: where the kit's mesh data sits under base ("out/studio" for the hub's kit, "out/biome1/studio" for a biome's).
function P.load(base: string, names: { string }, dir: string?): { [string]: () -> Model }
	if not SA then
		SA = Instance.new("SurfaceAppearance")
		SA.Name = "Studs"
		SA.AlphaMode = Enum.AlphaMode.Overlay
		SA.ColorMapContent = Content.fromObject(image(base))
	end
	local kit = {}
	for _, name in names do
		DATA[(dir or "") .. name] = HttpService:JSONDecode(get(base .. "/" .. (dir or "out/studio") .. "/" .. name .. ".json"))
		local key = (dir or "") .. name
		kit[name] = function()
			return build(DATA[key], SA)
		end
	end
	return kit
end

-- A row on the ground from `origin` along +X (sorted by height), with a 5.5-stud player block at the start.
function P.lineup(kit: { [string]: () -> Model }, origin: CFrame, gap: number?): Folder
	local old = workspace:FindFirstChild("_PropKitPreview")
	if old then
		old:Destroy()
	end
	local f = Instance.new("Folder")
	f.Name = "_PropKitPreview"
	local list = {}
	for name, make in kit do
		local m = make()
		local _, size = m:GetBoundingBox()
		table.insert(list, { name = name, m = m, size = size })
		task.wait()
	end
	table.sort(list, function(a, b)
		return a.size.Y < b.size.Y
	end)
	local x = 0
	local block = Instance.new("Part")
	block.Name = "PlayerSize"
	block.Anchored = true
	block.Size = Vector3.new(2, 5.5, 1)
	block.Color = Color3.fromRGB(90, 90, 96)
	block.CFrame = origin * CFrame.new(-3, 2.75, 0)
	block.Parent = f
	for _, item in list do
		local c = item.m
		local cf, size = c:GetBoundingBox()
		local off = c:GetPivot():PointToObjectSpace(cf.Position)
		x += size.X / 2 - off.X
		c:PivotTo(origin * CFrame.new(x, 0, 0))
		x += size.X / 2 + off.X + (gap or 3)
		c.Parent = f
	end
	f.Parent = workspace
	return f
end

local hidden = {}

-- A copy of every template on each hub model with the same Kit name (its pivot, turn and scale); the old model's
-- parts are hidden with LocalTransparencyModifier (nothing in the world is changed or moved).
function P.swapInPlace(kit: { [string]: () -> Model }, root: Instance): number
	local f = workspace:FindFirstChild("_PropKitInPlace") or Instance.new("Folder")
	f.Name = "_PropKitInPlace"
	f.Parent = workspace
	local count = 0
	for _, m in root:GetDescendants() do
		if m:IsA("Model") and kit[m:GetAttribute("Kit") or ""] and m:GetAttribute("PropKit") == nil then
			local c = kit[m:GetAttribute("Kit")]()
			c:ScaleTo(m:GetScale())
			c:PivotTo(m:GetPivot())
			c.Parent = f
			for _, p in m:GetDescendants() do
				if p:IsA("BasePart") then
					p.LocalTransparencyModifier = 1
					table.insert(hidden, p)
				end
			end
			count += 1
		end
	end
	return count
end

function P.restore()
	for _, p in hidden do
		p.LocalTransparencyModifier = 0
	end
	table.clear(hidden)
	local f = workspace:FindFirstChild("_PropKitInPlace")
	if f then
		f:Destroy()
	end
end

return P
