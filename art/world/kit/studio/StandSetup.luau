--!strict
-- StandSetup: turns an imported kit model (a stand or a landmark from art/world/kit) into a set-up Model.
-- STATUS: setup and showClasses run in Studio 2026-12-01 on the three imports and play-tested
-- (studio/StandTestArea.luau; results in IMPORT.md). template and makeTemplates (the hub's store, read by
-- art/world/gen/HubBuild.luau when WorldConfig's Hub.stands.use is on): first version run in Studio 2026-12-01 on a
-- throwaway hub copy; the review fixes (staging and archiving, GlowClass) run again the same day (see IMPORT.md).
--
-- Edit-time helper. Import the GLB with the 3D Importer first (see IMPORT.md), then, from the command bar or a
-- generator:
--     local Setup = require(path.StandSetup)
--     local Data = require(path.StandData)
--     local model = Setup.setup(workspace.Scene, Data.UpgradeHubStand, CFrame.new(0, 0, 0))
-- The model's pivot is the middle of its footprint on the ground; its front is the pivot's LookVector. The geometry
-- stands data.lift above the pivot: the outline shell dips a little below the model's origin, and the hub's floating
-- test needs the lowest point above the grass (kit_config.STUDIO.ground_clearance). Sockets move with the geometry,
-- so the floor sockets (kit z = 0: Attendant, Customer, CounterFront, PitCounterFront, the ring's Stand) sit data.lift
-- above the ground: take the ground's height from the model's pivot (model:GetPivot(), or spot.cframe in HubBuild),
-- never from a socket. Read sockets by WorldPosition or WorldCFrame; sizes (SignSize) are in data.sizes, not sockets.
--
-- How places are found: the importer may turn or rename the model, so nothing here trusts the model's name or its
-- axes. Two tiny marker meshes say where the stand stands (<Model>_MarkO) and which way it faces (<Model>_MarkF,
-- data.markGap studs in front; another gap means the import was scaled, a wrong Scale unit, and setup refuses it).
-- Everything else in StandData is given in the kit's frame, as Blender shows the model from its front: x to the
-- viewer's right, y to the back, z up. Such a point (x, y, z) lies at frame * Vector3.new(-x, z, y), where frame
-- looks along the stand's front (the viewer's right is the stand's own left, hence -x).

local StandSetup = {}

-- The hub's templates (makeTemplates): kept in ServerStorage.StandKit.<store>, the folder WorldConfig's
-- Hub.stands.store names. A landmark with states is shown in `state` there, the world's look for everyone; a client
-- then shows the player's own count with showClasses.
StandSetup.TEMPLATE = {
	store = "Templates",
	previous = "PreviousTemplates", -- where a replaced template is kept (StandKit.PreviousTemplates.<name>_<n>), never deleted
	staging = "_TemplateStaging", -- a new template is built here first, so a failed setup leaves the old one in place
	state = "count0", -- the rebirth ring as everyone sees it in the world: the button lit, no steps
	kit = "stand", -- the Kit and Biome attributes every kit model carries (WORLD_BRIEF: a later pass may merge kit meshes)
	biome = "Surface",
}

export type Box ={ name: string, centre: { number }, size: { number } }
export type Mesh = { name: string, class: string, kind: string, colour: { number }? }
export type Data = {
	model: string,
	tris: number?,
	meshes: { Mesh },
	states: { [string]: { string } }?, -- a landmark's named states: the mesh classes each one shows
	boxes: { Box },
	sockets: { [string]: { number } },
	sizes: { [string]: { number } }?, -- sizes, not points (SignSize: width, 0, height)
	lights: { [string]: { brightness: number, range: number, colour: { number } } },
	outline: { number },
	tint: number,
	neonValue: number,
	lift: number, -- studs the geometry stands above the pivot (its lowest vertex then clears the ground)
	rootSize: number, -- the invisible Root part that carries the sockets
	markGap: number, -- studs from <Model>_MarkO to <Model>_MarkF in the file
	markTolerance: number,
	signPixels: number?, -- for whoever writes on the boards: SurfaceGui PixelsPerStud (SignFace, SignBack, PanelWord)
	promptReach: number?, -- the ring's: ProximityPrompt.MaxActivationDistance on the socket Prompt
}

local function rgb(c: { number }): Color3
	return Color3.fromRGB(c[1], c[2], c[3])
end

-- The imported parts of one kit model, by mesh class ("Frame", "Roof", "Outline", "MarkO" ...).
local function collect(root: Instance, data: Data): { [string]: MeshPart }
	local byName: { [string]: string } = {}
	for _, mesh in data.meshes do
		byName[mesh.name] = mesh.class
	end
	local parts: { [string]: MeshPart } = {}
	for _, inst in root:GetDescendants() do
		if inst:IsA("MeshPart") and byName[inst.Name] then
			parts[byName[inst.Name]] = inst
		end
	end
	return parts
end

local function kitPoint(p: { number }): Vector3
	return Vector3.new(-p[1], p[3], p[2])
end

-- options.parent: where the finished model goes (default workspace). Not ReplicatedStorage.WorldKit.Surface: every hub
-- rebuild (Dev.actions.hub: Hub.kit -> Art.kitFolder) destroys that folder and everything in it. For the hub, make the
-- templates with makeTemplates below (ServerStorage.StandKit.Templates); HubBuild's standStall clones them per slot
-- with Art.place when WorldConfig's Hub.stands.use is on (IMPORT.md, "The hub swap").
function StandSetup.setup(root: Instance, data: Data, target: CFrame, options: { collide: boolean?, lights: boolean?, outline: boolean?, parent: Instance? }?): Model
	local opts = options or {}
	assert(data.lift and data.rootSize and data.markGap and data.markTolerance, data.model
		.. ": StandData has no lift, rootSize or marks (written before check_glb.py measured the GLBs); run check_glb.py, then make_studio_data.py, and copy the new StandData into Studio")
	local parts = collect(root, data)
	local markO, markF = parts.MarkO, parts.MarkF
	assert(markO and markF, data.model .. ": the two mark meshes were not found under " .. root:GetFullName())
	local origin = markO.Position
	local forward = (markF.Position - origin) * Vector3.new(1, 0, 1)
	assert(math.abs(forward.Magnitude - data.markGap) <= data.markTolerance, string.format(
		"%s: the marks are %.3f studs apart, not %.3f: the import was scaled (3D Importer Scale unit must be Stud)", data.model, forward.Magnitude, data.markGap))
	local frame = CFrame.lookAt(origin, origin + forward.Unit)

	local model = Instance.new("Model")
	model.Name = data.model
	local kinds: { [string]: Mesh } = {}
	for _, mesh in data.meshes do
		kinds[mesh.class] = mesh
	end
	for class, part in parts do
		local mesh = kinds[class]
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		-- nothing collides with or queries the meshes (the Collide_ boxes do that): the cheapest collision geometry
		part.CollisionFidelity = Enum.CollisionFidelity.Box
		if mesh.kind == "outline" then
			-- An inside-out shell: it must stay single-sided and must not cast a shadow, or the stand turns black.
			part.DoubleSided = false
			part.CastShadow = false
			part.Material = Enum.Material.SmoothPlastic
			part.Color = rgb(data.outline)
			if opts.outline == false then
				part.Transparency = 1
			end
		elseif mesh.kind == "glow" then
			part.Material = Enum.Material.Neon
			part.CastShadow = false
			if mesh.colour then
				local h, s, v = rgb(mesh.colour):ToHSV()
				part.Color = Color3.fromHSV(h, math.min(1, s * 1.1), v * data.neonValue) -- Neon shows brighter and yellower than its Color
			end
		elseif mesh.kind == "mark" then
			part.Transparency = 1
			part.CastShadow = false
		else
			-- The painted texture multiplies with Color: below 1 it stops the texture washing out under a bright sun.
			part.Color = Color3.new(data.tint, data.tint, data.tint)
		end
		part.Parent = model
	end

	-- Root: small, invisible, no shadow, its bottom on the model's origin plane (so it never reaches below the ground).
	-- Its PivotOffset puts the model's pivot data.lift under the origin: placing the pivot on the ground lifts the
	-- geometry by data.lift.
	local rootSize = data.rootSize
	local half = rootSize / 2
	local lift = data.lift
	local rootPart = Instance.new("Part")
	rootPart.Name = "Root"
	rootPart.Size = Vector3.new(rootSize, rootSize, rootSize)
	rootPart.Transparency = 1
	rootPart.Anchored = true
	rootPart.CanCollide = false
	rootPart.CanTouch = false
	rootPart.CanQuery = false
	rootPart.CastShadow = false
	rootPart.CFrame = frame * CFrame.new(0, half, 0)
	rootPart.PivotOffset = CFrame.new(0, -half - lift, 0)
	rootPart.Parent = model
	model.PrimaryPart = rootPart

	for name, p in data.sockets do
		local attachment = Instance.new("Attachment")
		attachment.Name = name
		attachment.CFrame = CFrame.new(kitPoint(p) - Vector3.new(0, half, 0))
		attachment.Parent = rootPart
		local light = data.lights[string.match(name, "^Light_(%a+)_%d+$") or ""]
		if light and opts.lights ~= false then
			local point = Instance.new("PointLight")
			point.Brightness = light.brightness
			point.Range = light.range
			point.Color = rgb(light.colour)
			point.Shadows = false
			point.Parent = attachment
		end
	end

	if opts.collide ~= false then
		for _, box in data.boxes do
			local wall = Instance.new("Part")
			wall.Name = "Collide_" .. box.name
			wall.Size = Vector3.new(box.size[1], box.size[3], box.size[2])
			wall.CFrame = frame * CFrame.new(kitPoint(box.centre))
			wall.Transparency = 1
			wall.Anchored = true
			wall.CanCollide = true
			wall.CanTouch = false
			wall.CanQuery = true
			wall.CastShadow = false
			wall.Parent = model
		end
	end

	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	model:PivotTo(target)
	model.Parent = opts.parent or workspace
	return model
end

-- Shows only the glow meshes a landmark state lists and hides its other glow meshes (the painted meshes and the
-- outline always stay). For the rebirth ring: StandSetup.showClasses(model, data, data.states.count10), or build
-- the list from the player's own count (GlowStep01 .. GlowStepNN, and GlowMax at ten). This module lives in
-- ServerStorage, which clients never get: in the game, a client shows its player's own count by the GlowClass
-- attribute makeTemplates writes on each glow part (show the parts whose class is in the list, hide the other glow
-- parts). The count comes from the server (a replicated attribute), never from the client.
function StandSetup.showClasses(model: Model, data: Data, classes: { string })
	local wanted: { [string]: boolean } = {}
	for _, class in classes do
		wanted[class] = true
	end
	for _, mesh in data.meshes do
		if mesh.kind == "glow" then
			local part = model:FindFirstChild(mesh.name)
			if part and part:IsA("BasePart") then
				part.Transparency = if wanted[mesh.class] then 0 else 1
			end
		end
	end
end

-- A template for the hub to clone (WorldConfig Hub.stands): set up at the origin, its two marks removed (nothing reads
-- them after setup, and a mark placed in the world would make StandTestArea.setUp take whatever holds it for a new
-- import), the numbers the hub needs written on it as attributes (the board sizes, SignPixels, PromptReach, Lift), and
-- a landmark shown in TEMPLATE.state. `raw` is used up: pass a clone of the import.
function StandSetup.template(raw: Instance, data: Data, parent: Instance): Model
	local T = StandSetup.TEMPLATE
	local model = StandSetup.setup(raw, data, CFrame.identity, { parent = parent })
	for _, mesh in data.meshes do
		if mesh.kind == "mark" then
			local mark = model:FindFirstChild(mesh.name)
			if mark then
				mark:Destroy()
			end
		end
	end
	for name, size in data.sizes or {} do
		model:SetAttribute(name, Vector3.new(size[1], size[2], size[3]))
	end
	model:SetAttribute("SignPixels", data.signPixels)
	model:SetAttribute("PromptReach", data.promptReach)
	model:SetAttribute("Lift", data.lift)
	model:SetAttribute("Tris", data.tris)
	model:SetAttribute("Kit", T.kit)
	model:SetAttribute("Biome", T.biome)
	-- each glow part says which class it is, so a client can show a player's own count without the kit's modules
	-- (ServerStorage does not reach clients): show the parts whose GlowClass is in the state's list
	for _, mesh in data.meshes do
		if mesh.kind == "glow" then
			local part = model:FindFirstChild(mesh.name)
			if part then
				part:SetAttribute("GlowClass", mesh.class)
			end
		end
	end
	if data.states and data.states[T.state] then
		StandSetup.showClasses(model, data, data.states[T.state])
		model:SetAttribute("State", T.state)
	end
	return model
end

-- Makes the hub's store, ServerStorage.StandKit.<TEMPLATE.store>, from the raw imports that StandTestArea.setUp files
-- in StandKit.Imported (each named exactly as its StandData entry: SellHubStand, UpgradeHubStand, RebirthLandmark).
-- Each template is built first in a staging folder; only when that worked does the old template move to
-- StandKit.<TEMPLATE.previous> (kept, never deleted) and the new one take its place. `only` limits the run to some
-- names. Run it after each import:
--     local kit = game.ServerStorage.StandKit
--     print(require(kit.StandSetup).makeTemplates(kit, require(kit.StandData)))
-- It must print one "template with ..." line per stand; a "NO template" line means Hub.build stops at that stand.
function StandSetup.makeTemplates(kit: Instance, Data: { [string]: Data }, only: { string }?): string
	local T = StandSetup.TEMPLATE
	local imported = kit:FindFirstChild("Imported")
	assert(imported, "no " .. kit:GetFullName() .. ".Imported: import the GLBs and run StandTestArea.setUp first")
	local function folder(name: string, note: string): Instance
		local f = kit:FindFirstChild(name)
		if not f then
			f = Instance.new("Folder")
			f.Name = name
			f:SetAttribute("Note", note)
			f.Parent = kit
		end
		return f :: Instance
	end
	local store = folder(T.store, "Set-up stands for the hub (WorldConfig Hub.stands), made from Imported by StandSetup.makeTemplates.")
	local wanted: { [string]: boolean }? = nil
	if only then
		wanted = {}
		for _, n in only do
			(wanted :: { [string]: boolean })[n] = true
		end
	end
	local lines = {}
	for name, data in Data do
		if wanted and not wanted[name] then
			continue
		end
		local raw = imported:FindFirstChild(name)
		local old = store:FindFirstChild(name)
		if not raw then
			table.insert(lines, name .. ": not in Imported; " .. (if old then "the existing template is kept" else "NO template, so Hub.build stops at this stand"))
			continue
		end
		local staging = Instance.new("Folder")
		staging.Name = T.staging
		staging.Parent = kit
		local ok, made = pcall(StandSetup.template, raw:Clone(), data, staging)
		if not ok then
			staging:Destroy()
			table.insert(lines, name .. ": NOT rebuilt (" .. tostring(made) .. "); " .. (if old then "the existing template is kept" else "NO template, so Hub.build stops at this stand"))
			continue
		end
		local model = made :: Model
		if old then
			local previous = folder(T.previous, "Templates replaced by StandSetup.makeTemplates, kept for comparison; safe to delete by hand.")
			local n = 1
			while previous:FindFirstChild(string.format("%s_%d", name, n)) do
				n += 1
			end
			old.Name = string.format("%s_%d", name, n)
			old.Parent = previous
		end
		model.Parent = store
		staging:Destroy()
		do
			local meshes, ids = 0, {}
			for _, d in model:GetDescendants() do
				if d:IsA("MeshPart") then
					meshes += 1
					ids[d.MeshId] = true
				end
			end
			local unique = 0
			for _ in ids do
				unique += 1
			end
			table.insert(lines, string.format("%s: template with %d meshes (%d unique), %d collision boxes, %d lights%s", name, meshes, unique,
				#(function() local t = {} for _, c in model:GetChildren() do if string.match(c.Name, "^Collide_") then table.insert(t, c) end end return t end)(),
				#(function() local t = {} for _, d in model:GetDescendants() do if d:IsA("PointLight") then table.insert(t, d) end end return t end)(),
				if model:GetAttribute("State") then ", shown as " .. tostring(model:GetAttribute("State")) else "") .. (if old then "; the old one is kept as " .. old:GetFullName() else ""))
		end
	end
	table.sort(lines)
	return table.concat(lines, "\n")
end

return StandSetup
