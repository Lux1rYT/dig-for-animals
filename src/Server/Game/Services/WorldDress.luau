--!strict
-- Dig for Animals: WorldDress
-- Install: ServerScriptService/Game/Services/WorldDress (ModuleScript)
--
-- Phase 3: the setting around the Ant Farm Cliff, in the same voxel
-- brick/stud style (decision Q14). Built once at server start from ArtConfig,
-- into Workspace.Map.World; nothing in the place file is touched.
--   * canyon walls either side of the face, so it sits inside a bigger cliff,
--     and a canyon floor under it (the cliff no longer floats)
--   * a viewing deck in front of the face, reached by a bridge along the left
--     canyon wall: every shaft visible at once (brief section 6)
--   * the hub behind the plots: gear shop, snack stand, rebirth shrine (each
--     with a prompt that opens its panel on the client), two boards for later
--     phases, and a hedge along the back edge
-- Walkable parts collide; decoration never collides, is never queried.
-- Status: run in Studio (Phase 3 and the Candy pass; on screen again 2026-11-26).

local WorldDress = {}

local STUDS = Enum.SurfaceType.Studs
local SMOOTH = Enum.SurfaceType.Smooth

local function rgb(c: { number }): Color3
	return Color3.fromRGB(c[1], c[2], c[3])
end

local count = 0
local shadows = true -- off while the deck and bridge are built: their shadow fell across the cliff face

local function part(parent: Instance, size: Vector3, cframe: CFrame, color: Color3, solid: boolean, neon: boolean?): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = solid
	p.CanQuery = solid
	p.CanTouch = false
	p.CastShadow = shadows and solid and size.Magnitude > 12
	p.Size = size
	p.CFrame = cframe
	p.Color = color
	p.Material = if neon then Enum.Material.Neon else Enum.Material.Plastic
	p.TopSurface = if neon then SMOOTH else STUDS
	p.BottomSurface = SMOOTH
	p.FrontSurface = if neon then SMOOTH else STUDS
	p.Parent = parent
	count += 1
	return p
end

-- Checker tiles: thin plates of a second colour on every other cell of a ground rectangle. They do not collide,
-- so they change nothing but the look. tile 0 = none.
local function checker(parent: Instance, centre: Vector3, sizeX: number, sizeZ: number, tile: number, color: Color3, skip: ((number, number) -> boolean)?, thick: number?)
	if tile <= 0 then
		return
	end
	local t = thick or 0.2
	local nx, nz = math.floor(sizeX / tile), math.floor(sizeZ / tile)
	local x0, z0 = centre.X - nx * tile / 2, centre.Z - nz * tile / 2
	for i = 0, nx - 1 do
		for j = 0, nz - 1 do
			local x, z = x0 + (i + 0.5) * tile, z0 + (j + 0.5) * tile
			if (i + j) % 2 == 0 and not (skip and skip(x, z)) then
				part(parent, Vector3.new(tile, t, tile), CFrame.new(x, centre.Y + t / 2, z), color, false)
			end
		end
	end
end

-- A grass edge that faces the viewer (-Z): a one-stud overhang with stepped teeth hanging from it.
local function drips(parent: Instance, x0: number, x1: number, yTop: number, zFace: number, drip: any, color: Color3, rng: Random)
	if drip.chance <= 0 then
		return
	end
	local from, to = math.min(x0, x1), math.max(x0, x1)
	part(parent, Vector3.new(to - from, 2, 1), CFrame.new((from + to) / 2, yTop - 1, zFace - 0.5), color, false)
	local x = from
	while x + drip.width <= to do
		if rng:NextNumber() < drip.chance then
			local rows = rng:NextInteger(1, drip.maxRows)
			part(parent, Vector3.new(drip.width, 2 * rows, 1), CFrame.new(x + drip.width / 2, yTop - 2 - rows, zFace - 0.5), color, false)
		end
		x += drip.width
	end
end

-- A block tree: a trunk and three stacked slabs in alternating greens. It does not collide.
local function tree(parent: Instance, at: Vector3, scale: number, T: any, rng: Random)
	local trunkHeight = rng:NextInteger(4, 6) * scale
	part(parent, Vector3.new(2 * scale, trunkHeight, 2 * scale), CFrame.new(at.X, at.Y + trunkHeight / 2, at.Z), rgb(T.trunk), false).CastShadow = true
	local y = at.Y + trunkHeight
	local first = rng:NextInteger(0, #T.leaves - 1)
	for i, size in { 8, 6, 4 } do
		local s, h = size * scale, 2 * scale
		part(parent, Vector3.new(s, h, s), CFrame.new(at.X, y + h / 2, at.Z), rgb(T.leaves[(first + i) % #T.leaves + 1]), false).CastShadow = true
		y += h
	end
end

-- A flat block cloud: three white slabs.
local function cloud(parent: Instance, at: Vector3, scale: number, color: Color3)
	for _, def in { { 0, 0, 60, 10, 30 }, { -12, 9, 34, 9, 24 }, { 14, 8, 26, 7, 20 } } do
		local slab = part(parent, Vector3.new(def[3] * scale, def[4] * scale, def[5] * scale), CFrame.new(at.X + def[1] * scale, at.Y + def[2] * scale, at.Z), color, false)
		slab.TopSurface = SMOOTH
		slab.FrontSurface = SMOOTH
	end
end

-- Applies the look's lighting recipe (ArtConfig.Lighting) when the world is built, so the look travels with the
-- scripts and the saved place's own Lighting is never edited. Only values a server script may set.
local function light(L: any)
	local Lighting = game:GetService("Lighting")
	Lighting.ClockTime = L.clockTime
	Lighting.GeographicLatitude = L.latitude
	Lighting.Brightness = L.brightness
	Lighting.Ambient = rgb(L.ambient)
	Lighting.OutdoorAmbient = rgb(L.outdoorAmbient)
	Lighting.ShadowSoftness = L.shadowSoftness
	Lighting.GlobalShadows = true
	local function effect(className: string, name: string): any
		local found = Lighting:FindFirstChild(name)
		if found and found.ClassName == className then
			return found
		end
		local made = Instance.new(className)
		made.Name = name
		made.Parent = Lighting
		return made
	end
	local atmosphere = effect("Atmosphere", "Atmosphere")
	atmosphere.Density = L.atmosphere.density
	atmosphere.Offset = L.atmosphere.offset
	atmosphere.Haze = L.atmosphere.haze
	atmosphere.Glare = L.atmosphere.glare
	atmosphere.Color = rgb(L.atmosphere.color)
	atmosphere.Decay = rgb(L.atmosphere.decay)
	local grade = effect("ColorCorrectionEffect", "Grade")
	grade.Contrast = L.grade.contrast
	grade.Saturation = L.grade.saturation
	grade.Brightness = L.grade.brightness
	local bloom = effect("BloomEffect", "Bloom")
	bloom.Intensity = L.bloom.intensity
	bloom.Size = L.bloom.size
	bloom.Threshold = L.bloom.threshold
end

-- A sign face: a SurfaceGui with big bold text on the front of a part.
local function signText(target: BasePart, title: string, note: string?, color: Color3?)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.LightInfluence = 0
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, if note then 0.62 else 1)
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.Text = title
	label.TextColor3 = color or Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0
	label.TextStrokeColor3 = Color3.fromRGB(30, 20, 20)
	label.Parent = gui
	if note then
		local small = label:Clone()
		small.Position = UDim2.fromScale(0.05, 0.62)
		small.Size = UDim2.fromScale(0.9, 0.32)
		small.Text = note
		small.TextStrokeTransparency = 0.6
		small.Parent = gui
	end
	gui.Parent = target
end

local function prompt(parent: Instance, at: Vector3, action: string, object: string, opens: string, distance: number)
	local anchor = part(parent, Vector3.new(2, 2, 2), CFrame.new(at), Color3.new(1, 1, 1), false)
	anchor.Transparency = 1
	anchor.Name = `{opens}Prompt`
	local p = Instance.new("ProximityPrompt")
	p.ActionText = action
	p.ObjectText = object
	p.HoldDuration = 0
	p.MaxActivationDistance = distance
	p.RequiresLineOfSight = false
	-- E is the dig / smash key; prompts use F so the two never fight.
	p.KeyboardKeyCode = Enum.KeyCode.F
	p.GamepadKeyCode = Enum.KeyCode.ButtonY
	p:SetAttribute("Opens", opens)
	p.Parent = anchor
end

local function station(parent: Instance, def: any, top: number, z: number, distance: number)
	local w, h, d = def.size[1], def.size[2], def.size[3]
	local x = def.x
	local wall, roof = rgb(def.wall), rgb(def.roof)
	local front = z - d / 2 -- the side facing the cliff (-Z)
	if def.id == "Rebirth" then
		-- A stepped shrine with a glowing crystal on top and an arch in front.
		for k = 0, 2 do
			part(parent, Vector3.new(w - k * 4, 3, d - k * 4), CFrame.new(x, top + 1.5 + k * 3, z), if k == 2 then roof else wall, true)
		end
		part(parent, Vector3.new(3, 7, 3), CFrame.new(x, top + 9 + 3.5, z) * CFrame.Angles(0, math.rad(45), 0), Color3.fromRGB(240, 150, 255), false, true)
		part(parent, Vector3.new(1.5, 8, 1.5), CFrame.new(x - 5, top + 4, front - 4), wall, true)
		part(parent, Vector3.new(1.5, 8, 1.5), CFrame.new(x + 5, top + 4, front - 4), wall, true)
		local lintel = part(parent, Vector3.new(12, 2.5, 1.5), CFrame.new(x, top + 9.2, front - 4), roof, true)
		signText(lintel, def.title, nil, Color3.fromRGB(80, 30, 120))
		prompt(parent, Vector3.new(x, top + 2, front - 4), "Rebirth", def.title, def.opens, distance)
		return
	end
	if def.id == "Snacks" then
		-- A market stall: counter, posts and a striped awning.
		local counter = part(parent, Vector3.new(w, 3.5, 3), CFrame.new(x, top + 1.75, front + 1.5), wall, true)
		signText(counter, def.title, nil, Color3.fromRGB(120, 60, 20))
		part(parent, Vector3.new(w, 6, d - 3), CFrame.new(x, top + 3, z + 1.5), wall:Lerp(Color3.new(0, 0, 0), 0.15), true)
		for _, sx in { -1, 1 } do
			part(parent, Vector3.new(1, h, 1), CFrame.new(x + sx * (w / 2 - 0.5), top + h / 2, front + 0.5), rgb({ 150, 104, 66 }), true)
		end
		for k = 0, math.floor(w / 2) - 1 do
			part(parent, Vector3.new(2, 1, d - 1), CFrame.new(x - w / 2 + 1 + k * 2, top + h + 0.5, z) * CFrame.Angles(math.rad(-12), 0, 0), if k % 2 == 0 then roof else Color3.new(1, 1, 1), false)
		end
		prompt(parent, Vector3.new(x, top + 2, front - 2), "Buy snacks", def.title, def.opens, distance)
		return
	end
	-- A shop: walls with a door gap, a stepped roof and a sign over the door.
	part(parent, Vector3.new(w, h, 1), CFrame.new(x, top + h / 2, z + d / 2 - 0.5), wall, true) -- back
	part(parent, Vector3.new(1, h, d), CFrame.new(x - w / 2 + 0.5, top + h / 2, z), wall, true)
	part(parent, Vector3.new(1, h, d), CFrame.new(x + w / 2 - 0.5, top + h / 2, z), wall, true)
	local doorW = 6
	part(parent, Vector3.new((w - doorW) / 2, h, 1), CFrame.new(x - (w + doorW) / 4, top + h / 2, front + 0.5), wall, true)
	part(parent, Vector3.new((w - doorW) / 2, h, 1), CFrame.new(x + (w + doorW) / 4, top + h / 2, front + 0.5), wall, true)
	part(parent, Vector3.new(doorW, h - 8, 1), CFrame.new(x, top + 8 + (h - 8) / 2, front + 0.5), wall, true)
	part(parent, Vector3.new(w + 2, 1.5, d + 2), CFrame.new(x, top + h + 0.75, z), roof, true)
	part(parent, Vector3.new(w - 4, 1.5, d - 4), CFrame.new(x, top + h + 2.25, z), roof:Lerp(Color3.new(1, 1, 1), 0.15), true)
	local sign = part(parent, Vector3.new(w - 2, 3, 0.6), CFrame.new(x, top + h - 2, front - 0.3), Color3.fromRGB(40, 30, 30), false)
	signText(sign, def.title, nil, rgb(def.roof):Lerp(Color3.new(1, 1, 1), 0.4))
	prompt(parent, Vector3.new(x, top + 2, front - 2), "Open shop", def.title, def.opens, distance)
end

function WorldDress.dress(root: Instance, map: any, layers: { any }, art: any): number
	count = 0
	local world = Instance.new("Model")
	world.Name = "World"
	world.ModelStreamingMode = Enum.ModelStreamingMode.Persistent -- the canyon frames every view
	local top = map.surfaceY
	local step = map.layerStuds
	local width = map.plotCount * map.plotSpacing + 80
	local frameOut = width / 2 + art.Frame.thickness
	local bottom = top - #layers * step
	local C, D, H = art.Canyon, art.Deck, art.Hub
	local plateauBack = (map.shaftSize + 1) + 120 -- the blockout plateau's far edge
	local depth = plateauBack - C.setBack

	-- Canyon walls: a column of layer-coloured slabs each side, grass on top.
	for _, side in { -1, 1 } do
		local cx = side * (frameOut + C.wallWidth / 2)
		for index, layer in layers do
			local style = art.Layers[layer.id]
			local colour = (if style then rgb(style.shades[2]) else Color3.fromRGB(120, 90, 60)):Lerp(rgb(C.rock), C.wallFade)
			part(world, Vector3.new(C.wallWidth, step, depth), CFrame.new(cx, top - (index - 0.5) * step, C.setBack + depth / 2), colour, true)
		end
		-- One name board per layer on the wall beside the frame, readable from the deck.
		for index, layer in layers do
			local S = C.layerSign
			local board = part(world, Vector3.new(S.width, S.height, 0.6), CFrame.new(side * (frameOut + 1.5 + S.width / 2), top - (index - 1) * step - S.down, C.setBack - 0.3), rgb(S.board), false)
			board.TopSurface = SMOOTH
			board.FrontSurface = SMOOTH
			signText(board, layer.name, `{layer.from} m`, rgb(layer.color):Lerp(Color3.new(1, 1, 1), 0.55))
		end
		-- Buttresses: each one starts further out, stands further forward and is lower, so the walls
		-- step in towards the face like stage wings. Their side faces catch the sun differently from the
		-- front, which gives depth with no shadows at all.
		local stepW = C.wallWidth / (C.buttresses + 1)
		for k = 1, C.buttresses do
			local x0 = frameOut + k * stepW
			local w = C.wallWidth - k * stepW
			local bx = side * (x0 + w / 2)
			local zFront = C.setBack - k * C.buttressForward
			local bz = zFront + C.buttressForward / 2
			local bTop = top - k * C.buttressDrop
			for index, layer in layers do
				local style = art.Layers[layer.id]
				local colour = (if style then rgb(style.shades[2]) else Color3.fromRGB(120, 90, 60)):Lerp(rgb(C.rock), C.wallFade)
				local sliceTop = math.min(top - (index - 1) * step, bTop - 2)
				local sliceBottom = top - index * step
				if sliceTop > sliceBottom then
					part(world, Vector3.new(w, sliceTop - sliceBottom, C.buttressForward), CFrame.new(bx, (sliceTop + sliceBottom) / 2, bz), colour, true)
				end
			end
			part(world, Vector3.new(w, 2, C.buttressForward), CFrame.new(bx, bTop - 1, bz), rgb(art.Grass.top), true)
		end
		local grass = part(world, Vector3.new(C.wallWidth, 1, depth), CFrame.new(cx, top + 0.5 - 1, C.setBack + depth / 2), rgb(art.Grass.top), true)
		grass.Size = Vector3.new(C.wallWidth, 2, depth)
		grass.CFrame = CFrame.new(cx, top - 1, C.setBack + depth / 2)
		-- Fill the strip behind the frame between the plateau and the wall.
		part(world, Vector3.new(art.Frame.thickness, 4, depth + C.setBack), CFrame.new(side * (width / 2 + art.Frame.thickness / 2), top - 2, (C.setBack + depth) / 2), rgb(art.Grass.top), true)
	end

	-- The look's extras (ArtConfig.Look): checker tiles, grass drips, block trees and clouds. Each is off at 0 and
	-- they draw from their own random stream, so the Earthy look is unchanged.
	local G, T = art.Ground, art.Trees
	local lookRng = Random.new(art.Seed + 7)
	local tileColour = rgb(art.Grass.top):Lerp(Color3.new(0, 0, 0), G.shade)
	local sideColour = rgb(art.Grass.side)
	for _, side in { -1, 1 } do
		local cx = side * (frameOut + C.wallWidth / 2)
		checker(world, Vector3.new(cx, top, C.setBack + depth / 2), C.wallWidth, depth, G.tile, tileColour)
		drips(world, cx - C.wallWidth / 2, cx + C.wallWidth / 2, top, C.setBack, art.Drip, sideColour, lookRng)
		for _ = 1, T.wings do
			tree(world, Vector3.new(cx + lookRng:NextNumber(-C.wallWidth / 2 + 14, C.wallWidth / 2 - 8), top, C.setBack + lookRng:NextNumber(40, depth - 10)), lookRng:NextNumber(1, 1.5), T, lookRng)
		end
		local stepW = C.wallWidth / (C.buttresses + 1)
		for k = 1, C.buttresses do
			local w = C.wallWidth - k * stepW
			local bx = side * (frameOut + k * stepW + w / 2)
			local zFront = C.setBack - k * C.buttressForward
			local bTop = top - k * C.buttressDrop
			drips(world, bx - w / 2, bx + w / 2, bTop, zFront, art.Drip, sideColour, lookRng)
			for _ = 1, T.buttress do
				tree(world, Vector3.new(bx + lookRng:NextNumber(-w / 2 + 6, w / 2 - 6), bTop, zFront + lookRng:NextNumber(8, C.buttressForward - 6)), lookRng:NextNumber(0.9, 1.3), T, lookRng)
			end
		end
	end

	-- Canyon floor and rocks.
	local floorTop = bottom - art.Frame.thickness
	part(world, Vector3.new(C.groundSize, 8, C.groundSize), CFrame.new(0, floorTop - 4, -C.groundSize / 2 + C.setBack + 200), rgb(C.floorColor), true)
	-- A packed-dirt apron in front of the face: the cliff stands on something, and the green starts further out.
	local apronWidth = 2 * (frameOut + C.wallWidth)
	part(world, Vector3.new(apronWidth, 1, C.apronDepth), CFrame.new(0, floorTop + 0.5, C.setBack - C.apronDepth / 2), rgb(C.apron), true)
	part(world, Vector3.new(apronWidth + 40, 0.5, C.apronDepth + 30), CFrame.new(0, floorTop + 0.25, C.setBack - (C.apronDepth + 30) / 2), rgb(C.apron):Lerp(rgb(C.floorColor), 0.5), true)
	checker(world, Vector3.new(0, floorTop + 1, C.setBack - C.apronDepth / 2), apronWidth, C.apronDepth, G.tile, rgb(C.apron):Lerp(Color3.new(0, 0, 0), G.shade))
	checker(world, Vector3.new(0, floorTop, C.setBack - G.farDepth / 2), G.farWidth, G.farDepth, G.farTile, rgb(C.floorColor):Lerp(Color3.new(0, 0, 0), G.shade), function(x: number, z: number): boolean
		return math.abs(x) < apronWidth / 2 + 4 and z > C.setBack - C.apronDepth - 14 -- hidden under the apron and the walls
	end)
	for _, side in { -1, 1 } do
		for _ = 1, T.floor do
			local at = Vector3.new(side * (apronWidth / 2 + 40 + lookRng:NextNumber(0, 200)), floorTop, C.setBack - lookRng:NextNumber(10, G.farDepth - 60))
			tree(world, at, lookRng:NextNumber(T.floorScale[1], T.floorScale[2]), T, lookRng)
		end
	end
	for _ = 1, art.Clouds.count do
		local K = art.Clouds
		cloud(world, Vector3.new(lookRng:NextNumber(-600, 600), top + K.above + lookRng:NextNumber(0, K.spread), lookRng:NextNumber(180, 420)), lookRng:NextNumber(1, 2.2), rgb(K.color))
	end
	local rng = Random.new(art.Seed + 1)
	-- Distant voxel hills, so the horizon is land, not sky under the cliff.
	for k = 1, C.hills do
		local angle = (k / C.hills) * math.pi - math.pi
		local dist = rng:NextNumber(500, 800)
		local hx, hz = math.cos(angle) * dist, math.sin(angle) * dist * 0.8 - 150
		local base = rng:NextInteger(60, 120)
		for tier = 0, 3 do
			local s = base * (1 - tier * 0.22)
			part(world, Vector3.new(s, 30, s * 0.8), CFrame.new(hx, floorTop + 15 + tier * 30, hz), rgb(C.floorColor):Lerp(Color3.fromRGB(40, 80, 50), tier * 0.12), false)
		end
	end
	-- Viewing deck in front of the face, and the bridge out to it.
	shadows = false
	local plank, rail = rgb(D.plank), rgb(D.rail)
	local deckY = top - 1
	part(world, Vector3.new(D.width, 2, D.depth), CFrame.new(0, deckY, D.z), plank, true)
	-- The rail facing the cliff is a low bar, so it never hides the view.
	part(world, Vector3.new(D.width, 1, 1), CFrame.new(0, deckY + 1.5, D.z + D.depth / 2 - 0.5), rail, true)
	part(world, Vector3.new(D.width, 3, 1), CFrame.new(0, deckY + 2.5, D.z - D.depth / 2 + 0.5), rail, true)
	part(world, Vector3.new(1, 3, D.depth), CFrame.new(D.width / 2 - 0.5, deckY + 2.5, D.z), rail, true)
	-- Bridge: out from the left canyon wall, then across to the deck.
	local bx = D.bridgeX
	local runZ = C.setBack - D.z
	part(world, Vector3.new(D.bridgeWidth, 2, runZ), CFrame.new(bx, deckY, D.z + runZ / 2), plank, true)
	part(world, Vector3.new(1, 3, runZ), CFrame.new(bx - D.bridgeWidth / 2 + 0.5, deckY + 2.5, D.z + runZ / 2), rail, true)
	part(world, Vector3.new(1, 3, runZ - D.bridgeWidth), CFrame.new(bx + D.bridgeWidth / 2 - 0.5, deckY + 2.5, D.z + D.bridgeWidth / 2 + (runZ - D.bridgeWidth) / 2), rail, true)
	local spanX = (bx + D.bridgeWidth / 2) - (-D.width / 2)
	local spanLen = math.abs(spanX)
	part(world, Vector3.new(spanLen, 2, D.bridgeWidth), CFrame.new((bx + D.bridgeWidth / 2 - D.width / 2) / 2, deckY, D.z), plank, true)
	part(world, Vector3.new(spanLen, 3, 1), CFrame.new((bx + D.bridgeWidth / 2 - D.width / 2) / 2, deckY + 2.5, D.z - D.bridgeWidth / 2 + 0.5), rail, true)
	-- No pillars: tall supports crossed the cliff face in every far view (council review). The deck simply
	-- hangs off the bridge; it is a game.
	shadows = true
	local deckSign = part(world, Vector3.new(16, 4, 0.6), CFrame.new(-D.width / 2 + 12, deckY + 6, D.z - D.depth / 2 + 1), Color3.fromRGB(40, 30, 30), false)
	deckSign.CFrame = deckSign.CFrame * CFrame.Angles(0, math.pi, 0)
	signText(deckSign, "VIEWING DECK", nil, Color3.fromRGB(255, 220, 120))
	-- A prompt at the rail swings the camera out to frame the whole cliff
	-- (HubController), so every shaft can be watched at once.
	prompt(world, Vector3.new(0, deckY + 3, D.z + D.depth / 2 - 3), "View all shafts", "VIEWING DECK", "Overview", 14)

	-- Hub stations, boards and a hedge along the back edge.
	-- Paths and plaza: lighter and smoother than the grass, so the way from the
	-- plots to the stations reads without any UI (worldbuilding skill, layout pass).
	local path = rgb(H.path)
	local plaza = part(world, Vector3.new(H.plazaRadius * 2, 0.4, H.plazaRadius * 1.2), CFrame.new(0, top + 0.2, H.z - 6), path, true)
	plaza.TopSurface = SMOOTH
	local lane = part(world, Vector3.new(10, 0.4, H.z - 6 - H.plazaRadius * 0.6 - (map.shaftSize + 18)), CFrame.new(0, top + 0.2, (map.shaftSize + 18 + H.z - 6 - H.plazaRadius * 0.6) / 2), path, true)
	lane.TopSurface = SMOOTH
	local walk = part(world, Vector3.new(width, 0.4, 6), CFrame.new(0, top + 0.2, map.shaftSize + 12), path:Lerp(Color3.new(1, 1, 1), 0.1), true)
	walk.TopSurface = SMOOTH
	-- Story groups of bushes with flowers along the edges, never on the paths.
	for _ = 1, H.bushes do
		local side = if rng:NextNumber() < 0.5 then -1 else 1
		local bx = side * rng:NextNumber(H.plazaRadius + 30, width / 2 - 6)
		local bz = rng:NextNumber(H.z - 20, plateauBack - 8)
		local s = rng:NextInteger(3, 5)
		part(world, Vector3.new(s, s * 0.7, s), CFrame.new(bx, top + s * 0.35, bz), Color3.fromRGB(70, 140, 70), false)
		local flower = H.flowers[rng:NextInteger(1, #H.flowers)]
		part(world, Vector3.new(1, 1, 1), CFrame.new(bx + rng:NextNumber(-1, 1), top + s * 0.7 + 0.5, bz + rng:NextNumber(-1, 1)), rgb(flower), false)
	end

	for _, def in H.stations do
		station(world, def, top, H.z, H.promptDistance)
	end
	for _, def in H.boards do
		part(world, Vector3.new(1, 10, 1), CFrame.new(def.x - 7, top + 5, H.boardZ), rgb({ 150, 104, 66 }), true)
		part(world, Vector3.new(1, 10, 1), CFrame.new(def.x + 7, top + 5, H.boardZ), rgb({ 150, 104, 66 }), true)
		local board = part(world, Vector3.new(16, 7, 0.8), CFrame.new(def.x, top + 7, H.boardZ - 0.4), Color3.fromRGB(60, 44, 34), true)
		signText(board, def.title, def.note, Color3.fromRGB(255, 230, 150))
	end
	local hx = -width / 2
	while hx < width / 2 do
		part(world, Vector3.new(8, 3, 3), CFrame.new(hx + 4, top + 1.5, plateauBack - 1.5), Color3.fromRGB(70, 150, 70), true)
		hx += 8
	end

	-- Checker tiles and trees on the plateau, and the look's light.
	local cliff = root:FindFirstChild("Cliff")
	local plateau = cliff and cliff:FindFirstChild("Plateau")
	if plateau and plateau:IsA("BasePart") then
		checker(world, plateau.Position + Vector3.new(0, plateau.Size.Y / 2, 0), plateau.Size.X, plateau.Size.Z, G.tile, tileColour, nil, 0.06) -- thinner than the paths (0.1 above the turf)
	end
	for _, side in { -1, 1 } do
		for _ = 1, T.plateau do
			tree(world, Vector3.new(side * lookRng:NextNumber(H.plazaRadius + 50, width / 2 - 8), top, lookRng:NextNumber(H.z - 30, plateauBack - 10)), lookRng:NextNumber(1, 1.4), T, lookRng)
		end
	end
	light(art.Lighting)

	world.Parent = root
	return count
end

return WorldDress
