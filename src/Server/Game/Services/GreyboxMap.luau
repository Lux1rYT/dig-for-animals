--!strict
-- Dig for Animals: GreyboxMap
-- Install: ServerScriptService/Game/Services/GreyboxMap (ModuleScript)
--
-- Builds the Phase 1-2 blockout of the Ant Farm Cliff at server start,
-- entirely from GameConfig, so the layers in the world are always the layers
-- the server uses. Nothing is stored in the place file and nothing in the
-- place is touched: everything goes in a new Workspace.Map folder. Phase 3
-- replaces this with the real cliff.
--
-- Layout: the cliff face is the plane z = 0 and looks toward -Z (open air).
-- The plateau is +Z. Plots run along X. Each shaft is a square column just
-- behind the face (z from 1 to 1 + shaftSize), open at the front behind one
-- invisible wall, so everyone outside can watch. Every layer is layerStuds
-- tall. The surface is at Map.surfaceY: the engine removes parts below -500.
--
-- This is the "static segment columns" design: the cliff never changes. The
-- dirt in a shaft is not here at all - each client draws it from the diver's
-- replicated Depth (see ShaftController).
-- Status: run in Studio (Phases 1-2).

local Workspace = game:GetService("Workspace")

local GRASS = Color3.fromRGB(110, 190, 90)
local TURF = 0.3 -- studs of grass on top of the cliff

local GreyboxMap = {}

export type Plot = {
	index: number,
	model: Model,
	x: number,
	digSite: Vector3, -- centre of the shaft at the surface
	spawn: CFrame,
	smash: Vector3, -- the Boulder Smash station
	sign: TextLabel,
}

local function rgb(c: { number }): Color3
	return Color3.fromRGB(c[1], c[2], c[3])
end

local function block(name: string, size: Vector3, position: Vector3, color: Color3, parent: Instance): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Size = size
	part.Position = position
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

local function billboard(adornee: BasePart, text: string, size: UDim2, offsetY: number, maxDistance: number): TextLabel
	local gui = Instance.new("BillboardGui")
	gui.Name = "Label"
	gui.Size = size
	gui.StudsOffset = Vector3.new(0, offsetY, 0)
	gui.MaxDistance = maxDistance
	gui.Adornee = adornee
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0.3
	label.Text = text
	label.Parent = gui
	gui.Parent = adornee
	return label
end

function GreyboxMap.build(map: any, layers: { any }): { Plot }
	assert(Workspace:FindFirstChild("Map") == nil, "GreyboxMap: Workspace.Map already exists; refusing to build over it")
	local root = Instance.new("Folder")
	root.Name = "Map"

	local shaft = map.shaftSize
	local step = map.layerStuds
	local top = map.surfaceY
	local height = #layers * step
	local bottom = top - height
	assert(bottom > -480, "GreyboxMap: the cliff would reach the engine's part floor (y = -500); raise Map.surfaceY")
	local width = map.plotCount * map.plotSpacing + 80
	local wallDepth = shaft + 1 -- the face slab the shafts are cut into: z from 0 to shaft + 1
	local shaftZ = 1 + shaft / 2

	local plotX: { number } = {}
	for index = 1, map.plotCount do
		plotX[index] = (index - (map.plotCount + 1) / 2) * map.plotSpacing
	end

	-- The cliff: per layer, one dark backdrop behind the shafts and one slab
	-- for every gap between shafts.
	local cliff = Instance.new("Model")
	cliff.Name = "Cliff"
	cliff.ModelStreamingMode = Enum.ModelStreamingMode.Persistent -- about 60 big parts everyone must always see
	for layerIndex, layer in layers do
		local y = top - (layerIndex - 0.5) * step
		local color = rgb(layer.color)
		block(`Back_{layer.id}`, Vector3.new(width, step, 20), Vector3.new(0, y, wallDepth + 10), color:Lerp(Color3.new(0, 0, 0), 0.5), cliff)
		local left = -width / 2
		for gap = 1, map.plotCount + 1 do
			local right = if gap <= map.plotCount then plotX[gap] - shaft / 2 else width / 2
			if right > left then
				block(`Face_{layer.id}_{gap}`, Vector3.new(right - left, step, wallDepth), Vector3.new((left + right) / 2, y, wallDepth / 2), color, cliff)
				if layerIndex == 1 then
					-- Grass on the cliff's top edge, level with the plateau.
					block(`Turf_{gap}`, Vector3.new(right - left, TURF, wallDepth), Vector3.new((left + right) / 2, top + TURF / 2, wallDepth / 2), GRASS, cliff)
				end
			end
			if gap <= map.plotCount then
				left = plotX[gap] + shaft / 2
			end
		end
	end
	block("Floor", Vector3.new(width, 4, wallDepth + 20), Vector3.new(0, bottom - 2, (wallDepth + 20) / 2), Color3.fromRGB(40, 20, 20), cliff)
	-- The plateau's top sits a little above the cliff's so the two never share a plane.
	block("Plateau", Vector3.new(width, 4, 120), Vector3.new(0, top - 2 + TURF, wallDepth + 60), GRASS, cliff)
	-- One invisible wall along the whole face: the "glass" of the ant farm. It
	-- keeps divers in their shafts and walkers off the edge.
	local glass = block("FrontGlass", Vector3.new(width, height + 16, 1), Vector3.new(0, bottom + (height + 16) / 2, 0.5), Color3.new(1, 1, 1), cliff)
	glass.Transparency = 1
	glass.CanQuery = false
	glass.CastShadow = false
	cliff.Parent = root

	-- Plots.
	local plotsFolder = Instance.new("Folder")
	plotsFolder.Name = "Plots"
	plotsFolder.Parent = root
	local plots: { Plot } = {}
	for index = 1, map.plotCount do
		local x = plotX[index]
		local model = Instance.new("Model")
		model.Name = `Plot{index}`
		model:SetAttribute("Index", index)
		model:SetAttribute("OwnerUserId", 0)
		model:SetAttribute("X", x)

		-- A marker for the dig site. It does not collide: the floor a player
		-- stands on is the client-drawn dirt.
		local site = block("DigSite", Vector3.new(shaft, 0.2, shaft), Vector3.new(x, top + 0.1, shaftZ), Color3.fromRGB(255, 220, 90), model)
		site.CanCollide = false
		site.CanQuery = false
		site.Transparency = 0.6

		local post = block("Sign", Vector3.new(0.6, 6, 0.6), Vector3.new(x - shaft / 2 - 2, top + 3, wallDepth + 2), Color3.fromRGB(120, 90, 60), model)
		local sign = billboard(post, `Plot {index}`, UDim2.fromOffset(220, 44), 4, 90)

		local hole = block("BurrowHole", Vector3.new(4, 0.4, 4), Vector3.new(x + shaft / 2 + 5, top + 0.2, shaftZ), Color3.fromRGB(40, 30, 25), model)
		hole.CanCollide = false
		billboard(hole, "Burrow", UDim2.fromOffset(160, 32), 3, 45)

		-- Layer names beside the shaft, on the face. The voxel look names each layer once, on sign boards beside
		-- the frame (WorldDress): 42 floating labels were clutter and sat on top of the burrow rooms.
		for layerIndex, layer in if map.style == "voxel" then {} else layers do
			local marker = block(`LayerLabel{layerIndex}`, Vector3.new(1, 1, 1), Vector3.new(x - shaft / 2 - 9, top - (layerIndex - 1) * step - 6, -1), Color3.new(1, 1, 1), model)
			marker.Transparency = 1
			marker.CanCollide = false
			marker.CanQuery = false
			local label = billboard(marker, `{layer.name}  {layer.from} m`, UDim2.fromScale(16, 2.6), 0, 400)
			label.TextColor3 = rgb(layer.color):Lerp(Color3.new(1, 1, 1), 0.6)
		end

		-- Boulder Smash station: a pad the boulder sits on (the boulder itself is
		-- drawn by clients from the owner's BoulderTier attribute).
		local smashAt = Vector3.new(x, top, wallDepth + map.smashOffset)
		local pad = block("SmashPad", Vector3.new(8, 0.3, 8), smashAt + Vector3.new(0, 0.15, 0), Color3.fromRGB(110, 90, 70), model)
		pad.CanCollide = false
		local smashSign = block("SmashSign", Vector3.new(0.6, 6, 0.6), smashAt + Vector3.new(5, 3, 0), Color3.fromRGB(120, 90, 60), model)
		billboard(smashSign, "Boulder Smash", UDim2.fromOffset(220, 40), 4, 45)

		model.Parent = plotsFolder
		table.insert(plots, {
			index = index,
			model = model,
			x = x,
			digSite = Vector3.new(x, top, shaftZ),
			spawn = CFrame.lookAt(Vector3.new(x, top + 3, wallDepth + 4), Vector3.new(x, top + 3, -100)),
			sign = sign,
			smash = smashAt,
		})
	end

	root:SetAttribute("SurfaceY", top)
	root:SetAttribute("ShaftZ", shaftZ)
	root.Parent = Workspace
	return plots
end

return GreyboxMap
