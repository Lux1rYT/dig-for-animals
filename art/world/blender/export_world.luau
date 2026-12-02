-- export_world.luau: writes everything under Workspace.World (except World._Test) to JSON files for the Blender
-- remake (art/world/blender/build_world_blend.py). Run it with execute_luau (Edit) on a COPY of the world place,
-- with art/world/blender/receive_export.py listening on 127.0.0.1:35111. It switches HttpService.HttpEnabled on
-- for the posts and off again at the end, and it applies the ambience presets one by one to read their sun and
-- light values (then the Surface preset again): run it on a copy, never on the place that is kept.
-- Files: parts_<k>.json (the BaseParts in chunks), models.json, world.json (lights, billboards, emitters, Lighting,
-- the presets and the zones). Positions are Roblox studs; CFrames are CFrame:GetComponents() (x, y, z, R00..R22).
-- Status: run 2026-12-01 on WorldExport_ForBlender_2026-12-01.rbxl (a copy of DigForAnimals_World.rbxl as saved
-- 2026-11-30 15:31).

local HttpService = game:GetService("HttpService")
local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local URL = "http://127.0.0.1:35111/?name="
local CHUNK = 700 -- parts per file

local world = workspace:FindFirstChild("World")
assert(world, "Workspace.World is missing")
local skip = world:FindFirstChild("_Test")

local function round(x: number, digits: number): number
	local m = 10 ^ digits
	return math.round(x * m) / m
end
local function vec(v: Vector3, digits: number?): { number }
	local d = digits or 4
	return { round(v.X, d), round(v.Y, d), round(v.Z, d) }
end
local function col(c: Color3): { number }
	return { round(c.R, 4), round(c.G, 4), round(c.B, 4) }
end
local function frame(c: CFrame): { number }
	local out = {}
	for i, x in { c:GetComponents() } do
		out[i] = round(x, if i <= 3 then 4 else 6)
	end
	return out
end
local function udim2(u: UDim2): { number }
	return { u.X.Scale, u.X.Offset, u.Y.Scale, u.Y.Offset }
end
local function rel(inst: Instance): string
	local names = {}
	local p: Instance? = inst
	while p and p ~= world do
		table.insert(names, 1, p.Name)
		p = p.Parent
	end
	return table.concat(names, "/")
end
local function attrs(inst: Instance): { [string]: any }?
	local out, any = {}, false
	for k, v in inst:GetAttributes() do
		local t = typeof(v)
		out[k] = if t == "string" or t == "number" or t == "boolean" then v else tostring(v)
		any = true
	end
	return if any then out else nil
end
local function tags(inst: Instance): { string }?
	local t = CollectionService:GetTags(inst)
	return if #t > 0 then t else nil
end
local function inWorld(inst: Instance): boolean
	return inst:IsDescendantOf(world) and not (skip and inst:IsDescendantOf(skip))
end

local function guiItems(parent: Instance): { any }
	local out = {}
	for _, g in parent:GetChildren() do
		local item: any = nil
		if g:IsA("GuiObject") then
			local corner = g:FindFirstChildOfClass("UICorner")
			item = {
				name = g.Name,
				class = g.ClassName,
				size = udim2(g.Size),
				pos = udim2(g.Position),
				anchor = { g.AnchorPoint.X, g.AnchorPoint.Y },
				bg = col(g.BackgroundColor3),
				bgT = round(g.BackgroundTransparency, 3),
				rot = g.Rotation,
				visible = g.Visible,
				corner = if corner then { corner.CornerRadius.Scale, corner.CornerRadius.Offset } else nil,
			}
			if g:IsA("TextLabel") or g:IsA("TextButton") or g:IsA("TextBox") then
				local t = g :: any
				local okFont, font = pcall(function()
					return t.Font.Name
				end)
				local stroke = t:FindFirstChildOfClass("UIStroke")
				item.text = t.Text
				item.color = col(t.TextColor3)
				item.scaled = t.TextScaled
				item.wrapped = t.TextWrapped
				item.textSize = t.TextSize
				item.font = if okFont then font else "unknown"
				item.xAlign = t.TextXAlignment.Name
				item.yAlign = t.TextYAlignment.Name
				item.strokeT = round(t.TextStrokeTransparency, 3)
				item.strokeColor = col(t.TextStrokeColor3)
				item.uiStroke = if stroke then { color = col(stroke.Color), thickness = stroke.Thickness } else nil
			elseif g:IsA("ImageLabel") or g:IsA("ImageButton") then
				local im = g :: any
				item.image = im.Image
				item.imageColor = col(im.ImageColor3)
				item.imageT = round(im.ImageTransparency, 3)
			end
			item.items = guiItems(g)
		end
		if item then
			table.insert(out, item)
		end
	end
	return out
end

local function light(l: Instance): any
	local L = l :: any
	local out = { class = l.ClassName, name = l.Name, range = L.Range, brightness = L.Brightness, color = col(L.Color), shadows = L.Shadows, enabled = L.Enabled }
	if l:IsA("SpotLight") or l:IsA("SurfaceLight") then
		out.angle = L.Angle
		out.face = L.Face.Name
	end
	return out
end

-- ---------------------------------------------------------------------------------------------------- parts
-- every Model gets an id (paths repeat: kit clones of one prop under one folder share a name)
local modelIds: { [Instance]: number } = {}
local modelList: { Model } = {}
for _, d in world:GetDescendants() do
	if d:IsA("Model") and inWorld(d) then
		table.insert(modelList, d :: Model)
		modelIds[d] = #modelList
	end
end
local function nearestModel(inst: Instance): number?
	local p = inst.Parent
	while p and p ~= world do
		if p:IsA("Model") then
			return modelIds[p]
		end
		p = p.Parent
	end
	return nil
end
local function nearestFolder(inst: Instance): string
	local p = inst.Parent
	while p and p ~= world do
		if p:IsA("Folder") then
			return rel(p)
		end
		p = p.Parent
	end
	return ""
end

local ids: { [Instance]: number } = {}
local parts = {}
local lights, emitters, billboards = {}, {}, {}
local counts = { classes = {}, shapes = {}, textures = 0, decals = 0, surfaceGuis = 0, lights = 0, emitters = 0, billboards = 0 }

for _, d in world:GetDescendants() do
	if d:IsA("BasePart") and inWorld(d) then
		local p = d :: BasePart
		local shape = p.ClassName
		if p:IsA("Part") then
			shape = (p :: Part).Shape.Name
		elseif p:IsA("WedgePart") then
			shape = "Wedge"
		elseif p:IsA("CornerWedgePart") then
			shape = "CornerWedge"
		end
		local rec: any = {
			i = #parts + 1,
			p = rel(p),
			mi = nearestModel(p),
			fp = nearestFolder(p),
			c = p.ClassName,
			sh = shape,
			s = vec(p.Size),
			f = frame(p.CFrame),
			col = col(p.Color),
			m = p.Material.Name,
			t = round(p.Transparency, 3),
			rf = if p.Reflectance > 0 then round(p.Reflectance, 3) else nil,
			cs = p.CastShadow,
			cc = p.CanCollide,
			tg = tags(p),
			at = attrs(p),
		}
		if p:IsA("MeshPart") then
			rec.mesh = (p :: MeshPart).MeshId
		end
		for _, ch in p:GetChildren() do
			if ch:IsA("Texture") then
				local tx = ch :: Texture
				rec.tex = rec.tex or {}
				table.insert(rec.tex, { face = tx.Face.Name, id = tx.Texture, su = tx.StudsPerTileU, sv = tx.StudsPerTileV, ou = tx.OffsetStudsU, ov = tx.OffsetStudsV, col = col(tx.Color3), t = round(tx.Transparency, 3) })
				counts.textures += 1
			elseif ch:IsA("Decal") then
				local dc = ch :: Decal
				rec.dec = rec.dec or {}
				table.insert(rec.dec, { face = dc.Face.Name, id = dc.Texture, col = col(dc.Color3), t = round(dc.Transparency, 3) })
				counts.decals += 1
			elseif ch:IsA("SurfaceGui") then
				local sg = ch :: SurfaceGui
				rec.sg = rec.sg or {}
				table.insert(rec.sg, { name = sg.Name, face = sg.Face.Name, sizing = sg.SizingMode.Name, pps = sg.PixelsPerStud, canvas = { sg.CanvasSize.X, sg.CanvasSize.Y }, enabled = sg.Enabled, items = guiItems(sg) })
				counts.surfaceGuis += 1
			end
		end
		ids[p] = rec.i
		counts.classes[p.ClassName] = (counts.classes[p.ClassName] or 0) + 1
		counts.shapes[shape] = (counts.shapes[shape] or 0) + 1
		table.insert(parts, rec)
	end
end

-- lights, emitters and billboards anywhere in the world: where they hang, in world coordinates
for _, d in world:GetDescendants() do
	if inWorld(d) then
		local host = d.Parent
		local function where(): (number?, { number }?)
			if host and host:IsA("BasePart") then
				return ids[host], frame((host :: BasePart).CFrame)
			elseif host and host:IsA("Attachment") then
				local a = host :: Attachment
				local part = a.Parent
				return (if part then ids[part] else nil), frame(a.WorldCFrame)
			end
			return nil, nil
		end
		if d:IsA("Light") then
			local id, at = where()
			local rec = light(d)
			rec.host, rec.at, rec.path = id, at, rel(d)
			table.insert(lights, rec)
			counts.lights += 1
		elseif d:IsA("ParticleEmitter") then
			local id, at = where()
			local e = d :: ParticleEmitter
			table.insert(emitters, { host = id, at = at, path = rel(d), rate = e.Rate, enabled = e.Enabled })
			counts.emitters += 1
		elseif d:IsA("BillboardGui") then
			local b = d :: BillboardGui
			local adornee = b.Adornee or (if host and host:IsA("BasePart") then host else nil)
			table.insert(billboards, {
				path = rel(d),
				host = if adornee then ids[adornee] else nil,
				at = if adornee and adornee:IsA("BasePart") then frame((adornee :: BasePart).CFrame) else nil,
				size = udim2(b.Size),
				offsetWorld = vec(b.StudsOffsetWorldSpace),
				offset = vec(b.StudsOffset),
				maxDistance = if b.MaxDistance < math.huge then b.MaxDistance else -1, -- JSON has no infinity
				alwaysOnTop = b.AlwaysOnTop,
				items = guiItems(b),
			})
			counts.billboards += 1
		end
	end
end

-- ---------------------------------------------------------------------------------------------------- models
local models = {}
for k, m in modelList do
	table.insert(models, { id = k, path = rel(m), name = m.Name, pivot = frame(m:GetPivot()), at = attrs(m), tg = tags(m), parent = nearestModel(m), fp = nearestFolder(m), primary = if m.PrimaryPart then rel(m.PrimaryPart) else nil })
end
local folders = {}
for _, d in world:GetDescendants() do
	if (d:IsA("Folder") or d:IsA("Model")) and inWorld(d) then
		folders[rel(d)] = { class = d.ClassName, at = attrs(d), tg = tags(d) }
	end
end

-- ---------------------------------------------------------------------------------------------------- lighting
local function lightingNow(): any
	local function effect(class: string): Instance?
		return Lighting:FindFirstChildOfClass(class)
	end
	local out: any = {
		clockTime = Lighting.ClockTime,
		latitude = Lighting.GeographicLatitude,
		brightness = Lighting.Brightness,
		ambient = col(Lighting.Ambient),
		outdoorAmbient = col(Lighting.OutdoorAmbient),
		colorShiftTop = col(Lighting.ColorShift_Top),
		colorShiftBottom = col(Lighting.ColorShift_Bottom),
		envDiffuse = Lighting.EnvironmentDiffuseScale,
		envSpecular = Lighting.EnvironmentSpecularScale,
		globalShadows = Lighting.GlobalShadows,
		exposure = Lighting.ExposureCompensation,
		sunDirection = vec(Lighting:GetSunDirection(), 5),
	}
	local atm = effect("Atmosphere") :: any
	if atm then
		out.atmosphere = { density = atm.Density, offset = atm.Offset, color = col(atm.Color), decay = col(atm.Decay), glare = atm.Glare, haze = atm.Haze }
	end
	local cc = effect("ColorCorrectionEffect") :: any
	if cc then
		out.grade = { brightness = cc.Brightness, contrast = cc.Contrast, saturation = cc.Saturation, tint = col(cc.TintColor), enabled = cc.Enabled }
	end
	local bloom = effect("BloomEffect") :: any
	if bloom then
		out.bloom = { intensity = bloom.Intensity, size = bloom.Size, threshold = bloom.Threshold, enabled = bloom.Enabled }
	end
	local sky = effect("Sky") :: any
	if sky then
		out.sky = { bk = sky.SkyboxBk, dn = sky.SkyboxDn, ft = sky.SkyboxFt, lf = sky.SkyboxLf, rt = sky.SkyboxRt, up = sky.SkyboxUp, sunSize = sky.SunAngularSize, celestial = sky.CelestialBodiesShown }
	end
	return out
end

local saved = lightingNow()
local presets = {}
local zones = nil
local okPresets, presetErr = pcall(function()
	local gen = ServerStorage:FindFirstChild("WorldGen")
	local Ambience = require((gen :: any).BiomeAmbience) :: any
	local Tools = require((gen :: any).AmbienceTools) :: any
	for _, name in Ambience.order do
		Tools.apply(name)
		presets[name] = lightingNow()
	end
	Tools.apply(Ambience.order[1])
	local wa = ReplicatedStorage:FindFirstChild("WorldAmbience")
	if wa and wa:FindFirstChild("BiomeZones") then
		zones = require((wa :: any).BiomeZones)
	end
end)

local roots = {}
for _, c in world:GetChildren() do
	if c ~= skip then
		roots[c.Name] = { class = c.ClassName, at = attrs(c) }
	end
end

-- ---------------------------------------------------------------------------------------------------- posting
local posted, bytes = {}, 0
local function post(name: string, data: any)
	local body = HttpService:JSONEncode(data)
	HttpService:PostAsync(URL .. name, body, Enum.HttpContentType.ApplicationJson, false)
	table.insert(posted, name)
	bytes += #body
end

local wasEnabled = HttpService.HttpEnabled
HttpService.HttpEnabled = true
local ok, err = pcall(function()
	local chunks = math.ceil(#parts / CHUNK)
	for k = 1, chunks do
		local slice = table.move(parts, (k - 1) * CHUNK + 1, math.min(k * CHUNK, #parts), 1, {})
		post(string.format("parts_%02d.json", k), { chunk = k, chunks = chunks, parts = slice })
	end
	post("models.json", { models = models, folders = folders })
	post("world.json", {
		source = game.Name,
		exported = DateTime.now():ToIsoDate(),
		partCount = #parts,
		modelCount = #models,
		counts = counts,
		roots = roots,
		lights = lights,
		emitters = emitters,
		billboards = billboards,
		lightingSaved = saved,
		presets = presets,
		presetsError = if okPresets then nil else tostring(presetErr),
		zones = zones,
		chunks = chunks,
	})
end)
HttpService.HttpEnabled = wasEnabled

local classes = {}
for k, v in counts.classes do
	table.insert(classes, k .. " " .. v)
end
local shapes = {}
for k, v in counts.shapes do
	table.insert(shapes, k .. " " .. v)
end
table.sort(classes)
table.sort(shapes)
return string.format(
	"export %s; posted %d files, %d bytes; parts %d (%s; shapes %s); models %d; textures %d, decals %d, surface guis %d, lights %d, emitters %d, billboards %d; presets %s; HttpEnabled now %s",
	if ok then "OK" else ("FAILED: " .. tostring(err)),
	#posted, bytes, #parts, table.concat(classes, ", "), table.concat(shapes, ", "), #models,
	counts.textures, counts.decals, counts.surfaceGuis, counts.lights, counts.emitters, counts.billboards,
	if okPresets then "ok" else ("failed: " .. tostring(presetErr)),
	tostring(HttpService.HttpEnabled)
)
