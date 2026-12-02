--!strict
-- StandTestArea: a test area for the kit's imported models, far from the world (Workspace._StandKitTest), beside a
-- copy of a generated stall, with the hub's prompt pads, the attendant marker, the sign text on both faces, the
-- floating icon and the ring's prompt. Test only, never gameplay.
-- STATUS: run in Studio 2026-12-01 on the three imports and again on the fixed stands (setUp, audit and walks; the
-- results are in IMPORT.md). 2026-12-02: a fifth slot for the leaderboards (LeaderboardStand, wider than a stall: its
-- footprint and walks use StandData's slotHalfWidth), the station's label on PanelWord as the hub writes it, and
-- test-only sample rows on the leaderboards' faces (previewBoards) to judge their size in the engine.
--
-- Edit time (execute_luau on the Edit data model, or the command bar), after File > Import 3D of the GLBs (IMPORT.md):
--     local T = require(game.ServerStorage.StandKit.StandTestArea)
--     print(T.buildArea())  -- once: the ground, one slot per model with the hub's pads, a copy of a generated stall
--     print(T.setUp())      -- after each import: moves the raw imports into ServerStorage.StandKit.Imported and sets
--                           -- a copy of each up in its slot (StandSetup), with the extras above
--     print(T.audit())      -- the hub's own audit and budget report on each set-up model, and a control without lift
-- Play mode (execute_luau on the Server data model of a play test; nothing a play test changes is kept):
--     print(require(game.ServerStorage.StandKit.StandTestArea).walks())
-- Changes nothing outside Workspace._StandKitTest and ServerStorage.StandKit: the generated stall, its sign text and
-- its icons are cloned, never moved.

local CollectionService = game:GetService("CollectionService")
local ServerStorage = game:GetService("ServerStorage")

local T = {}

T.CONFIG = {
	centre = Vector3.new(8000, 0, -9000), -- far outside the world (checked: no parts or terrain within 200 studs)
	first = -60, -- x of the first slot's middle, from the centre
	spacing = 30, -- studs between slot middles along x
	order = { "Generated", "SellHubStand", "UpgradeHubStand", "RebirthLandmark", "LeaderboardStand" },
	ground = Vector3.new(300, 4, 160),
	groundColour = Color3.fromRGB(118, 200, 88), -- used only when the hub's grass (Ground.Grass_3) is missing
	generated = "Station2_Sell1", -- the generated stall copied for comparison
	-- the generated station that lends each model its sign text and floating icon
	station = { SellHubStand = "Station2_Sell1", UpgradeHubStand = "Station5_Upgrade", RebirthLandmark = "Station12_Rebirth", LeaderboardStand = "Station7_Leaderboards" },
	signGap = 0.03, -- studs between the sign's text and the board's face
	signDepth = 0.05, -- the invisible part that carries the text
	markerSeeThrough = 0.5, -- the attendant marker is invisible in the hub; half see-through here so it shows in shots
	iconAnchorSocket = { RebirthLandmark = "Beam", LeaderboardStand = "Cup" }, -- where the icon hangs when a model has no sign board
	-- test-only sample rows on the leaderboards' faces (sockets Board<Key>, Board<Key>Size, Board<Key>Aim and the same
	-- with Title): made-up names and numbers, only to judge the faces' size in the engine. The game's own display (the
	-- server-fed src/Client/Controllers/LeaderboardController.luau, 2026-12-02) replaces them in the game.
	previewBoards = {
		pixels = 40, -- SurfaceGui PixelsPerStud (the hub's signs use 40)
		rows = 10,
		footerShare = 0.1, -- of the face's height, for the viewer's own place
		margin = 0.05, -- of the face's width, each side
		textShare = 0.62, -- a row's text height, as a share of the row's
		background = Color3.fromRGB(239, 227, 196), -- the parchment colour, opaque: it covers the painted bake's light and shade
		ink = Color3.fromRGB(40, 36, 30),
		titles = { Money = "COINS", Diggers = "TOP DIGGERS", Playtime = "PLAYTIME" },
		names = { "MoleKing", "DirtDasher", "PawPrints22", "BurrowBee", "SpadeSam", "PebblePip", "RootRunner", "TunnelTess", "LanternLu", "GritGopher" },
		values = {
			Money = { "9.81B", "4.20B", "1.73B", "802M", "655M", "410M", "97.2M", "51.0M", "8.40M", "990K" },
			Diggers = { "18.2K", "12.9K", "9,804", "7,311", "5,020", "3,876", "2,450", "1,902", "877", "415" },
			Playtime = { "412h", "388h", "301h", "254h", "199h", "151h", "97h", "64h", "40h", "22h" },
		},
		footer = "You: #57",
	},
	ringState = "count3", -- the ring's glow steps shown in the test
	prompt = { distance = 12, lineOfSight = false }, -- the ring's prompt; its reach comes from StandData.promptReach (kit_config.STUDIO), 12 only if that is missing (as tested first, 2026-12-01)
	edge = { width = 0.2, height = 0.06, seeThrough = 0.35 }, -- the footprint outline on the ground
	-- walks (play mode)
	walk = { settle = 1, timeout = 6, startOut = 9, sideOut = 10, character = 3, jumpFrom = 7, jumpDelay = 0.15 },
}

local function kitFolder(): Folder
	return ServerStorage:WaitForChild("StandKit") :: Folder
end

-- root.a.b.c by FindFirstChild, nil as soon as one is missing
local function find(root: Instance?, ...: string): Instance?
	local node = root
	for _, n in { ... } do
		if not node then
			return nil
		end
		node = node:FindFirstChild(n)
	end
	return node
end

local function must(root: Instance?, ...: string): Instance
	local node = find(root, ...)
	assert(node, "missing: " .. (if root then root:GetFullName() else "?") .. "." .. table.concat({ ... }, "."))
	return node
end

local function config(): any
	return require(ServerStorage:WaitForChild("WorldGen"):WaitForChild("WorldConfig") :: ModuleScript) :: any
end

local function part(name: string, size: Vector3, cf: CFrame, color: Color3, parent: Instance, opts: { [string]: any }?): Part
	local o = opts or {}
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = o.material or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = o.collide == true
	p.CanQuery = o.collide == true
	p.CanTouch = false
	p.CastShadow = false
	p.Transparency = o.transparency or 0
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function slotCFrame(i: number): CFrame
	local C = T.CONFIG
	return CFrame.new(C.centre + Vector3.new(C.first + (i - 1) * C.spacing, 0, 0))
end

-- How far a model may reach sideways from its slot's middle: StandData's slotHalfWidth (a model Max allowed wider than
-- a stall, the leaderboards), else half the hub's station.
local function halfWidth(name: string, cfg: any): number
	local ok, Data = pcall(function()
		return require(kitFolder():FindFirstChild("StandData") :: ModuleScript) :: any
	end)
	local d = ok and Data and Data[name]
	return if d and d.slotHalfWidth then d.slotHalfWidth else cfg.Surface.stationSize.X / 2
end

-- One slot: its footprint outline on the ground and, for an import, the hub's two prompt pads.
local function addSlot(test: Instance, i: number, name: string, cfg: any)
	local C = T.CONFIG
	local stall = cfg.Hub.stall
	local spot = slotCFrame(i)
	local slot = Instance.new("Folder")
	slot.Name = "Slot_" .. name
	slot:SetAttribute("SpotCFrame", spot)
	slot.Parent = test
	local E = C.edge
	local hx, hz = halfWidth(name, cfg), cfg.Surface.stationSize.Z / 2
	for _, e in { { 0, -hz, 2 * hx + E.width, E.width }, { 0, hz, 2 * hx + E.width, E.width }, { -hx, 0, E.width, 2 * hz + E.width }, { hx, 0, E.width, 2 * hz + E.width } } do
		part("FootprintEdge", Vector3.new(e[3], E.height, e[4]), spot * CFrame.new(e[1], E.height / 2, e[2]), Color3.new(1, 1, 1), slot, { transparency = E.seeThrough })
	end
	if name ~= "Generated" then
		for side, z in { Path = -cfg.Surface.stationPromptOut, Pit = stall.promptOutPit } do
			part("Pad" .. side, stall.promptPad, spot * CFrame.new(0, stall.promptLift + stall.promptPad.Y / 2, z), stall.promptColor, slot, { transparency = 0.25 })
		end
	end
	return slot
end

-- ------------------------------------------------------------------------------------------------- the area

function T.buildArea(): string
	local C = T.CONFIG
	local existing = workspace:FindFirstChild("_StandKitTest")
	if existing then
		-- top up an area built before a model joined the list (the leaderboards, 2026-12-02): add only its slot
		local added = {}
		for i, name in C.order do
			if not existing:FindFirstChild("Slot_" .. name) then
				addSlot(existing, i, name, config())
				table.insert(added, name)
			end
		end
		return if #added > 0 then "the test area was there; added the slots for " .. table.concat(added, ", ") else "the test area is already there"
	end
	local cfg = config()
	local test = Instance.new("Folder")
	test.Name = "_StandKitTest"
	test:SetAttribute("Note", "Blender stands Studio test, far from the world. Test only; safe to delete.")
	local grass = find(workspace, "World", "Surface", "Ground", "Grass_3") :: BasePart?
	local ground = part("Ground", C.ground, CFrame.new(C.centre - Vector3.new(0, C.ground.Y / 2, 0)),
		if grass then grass.Color else C.groundColour, test, { collide = true, material = if grass then grass.Material else nil })
	CollectionService:AddTag(ground, "LF_Ground") -- like the hub's grass; WorldChecks.audit masks it outside the floors it is given
	for i, name in C.order do
		addSlot(test, i, name, cfg)
	end
	-- the generated stall, its slot middle (the Platform's centre) on the first spot; tags and station attributes off.
	-- Once the hub has stands (WorldConfig Hub.stands) the configured stall may be one: then the first station that is
	-- still generated (it has a Platform), and no copy at all if none is.
	local stations = must(workspace, "World", "Surface", "Stations")
	local found = stations:FindFirstChild(C.generated)
	if not (found and found:FindFirstChild("Platform")) then
		found = nil
		for _, s in stations:GetChildren() do
			if s:IsA("Model") and s:FindFirstChild("Platform") then
				found = s
				break
			end
		end
	end
	if not found then
		test.Parent = workspace
		return string.format("built the test area at (%.0f, %.0f, %.0f): %d slots, no generated stall left to copy", C.centre.X, C.centre.Y, C.centre.Z, #C.order)
	end
	local src = found :: Model
	local copy = src:Clone()
	copy.Name = "GeneratedStall_copy"
	for _, d in { copy, unpack(copy:GetDescendants()) } do
		for _, t in CollectionService:GetTags(d) do
			CollectionService:RemoveTag(d, t)
		end
		for _, a in { "Station", "StationId", "Side", "Group", "Kit" } do
			if d:GetAttribute(a) ~= nil then
				d:SetAttribute(a, nil)
			end
		end
	end
	copy:SetAttribute("CopyOf", src:GetFullName())
	local platform = must(src, "Platform") :: BasePart
	local offset = src:GetPivot():PointToObjectSpace(platform.Position)
	copy:PivotTo(slotCFrame(1) * CFrame.new(-offset.X, 0, -offset.Z))
	copy.Parent = must(test, "Slot_Generated")
	test.Parent = workspace
	return string.format("built the test area at (%.0f, %.0f, %.0f): %d slots, a copy of %s", C.centre.X, C.centre.Y, C.centre.Z, #C.order, src.Name)
end

-- ------------------------------------------------------------------------------------------------- set-up

-- The raw imports in Workspace (outside the test area), found by their MarkO mesh: the importer may name the model
-- "Scene". Returns model name -> the import (a Model, a folder holding it, or a new Model gathering loose MeshParts),
-- and a line for every mark it would not take: one inside the built world, inside a test copy (a folder with the
-- TestOnly attribute) or inside a set-up stand (a Model with a Root part) is not an import, and taking it would move
-- that whole thing into StandKit.Imported. (The hub's templates have no marks; this guards against any that do.)
local function findImports(test: Instance, Data: any): ({ [string]: Instance }, { string })
	local found: { [string]: Instance } = {}
	local skipped: { string } = {}
	local world = workspace:FindFirstChild("World")
	for _, d in workspace:GetDescendants() do
		if d:IsA("MeshPart") and not d:IsDescendantOf(test) then
			local model = string.match(d.Name, "^(.-)_MarkO$")
			if model and Data[model] and not found[model] then
				local why: string? = nil
				if world and d:IsDescendantOf(world) then
					why = "inside the built world"
				else
					local node = d.Parent
					while node and node ~= workspace do
						if node:GetAttribute("TestOnly") then
							why = "inside a test copy"
							break
						end
						local r = if node:IsA("Model") then node:FindFirstChild("Root") else nil
						if r and r:IsA("BasePart") then
							why = "inside a set-up stand"
							break
						end
						node = node.Parent
					end
				end
				if why then
					table.insert(skipped, string.format("found %s, not taken: %s", d:GetFullName(), why))
					continue
				end
				local top: Instance = d
				while top.Parent and top.Parent ~= workspace do
					top = top.Parent :: Instance
				end
				if top:IsA("BasePart") then
					-- loose parts straight in Workspace: gather this model's meshes into one Model
					local m = Instance.new("Model")
					m.Name = model
					for _, c in workspace:GetChildren() do
						if c:IsA("MeshPart") and string.sub(c.Name, 1, #model + 1) == model .. "_" then
							c.Parent = m
						end
					end
					top = m
				end
				found[model] = top
			end
		end
	end
	return found, skipped
end

-- The generated station's floating icon and its short word ("SELL", "UPGRADE", "REBIRTH": Config.Stations[i].icon).
-- The modelled boards are small, so they carry the short word, not the long label ("Sell Your Animals").
local function generatedSign(station: string): (string?, BillboardGui?)
	local st = find(workspace, "World", "Surface", "Stations", station)
	-- a generated stall hangs its icon on its Sign; a stall swapped for a stand (Hub.stands) on its IconAnchor
	local icon = find(st, "Sign", "Icon") or find(st, "IconAnchor", "Icon")
	local word = find(icon, "Frame", "TextLabel")
	return if word and word:IsA("TextLabel") then word.Text else nil, if icon and icon:IsA("BillboardGui") then icon else nil
end

-- The station's 3-8 word label (Config.Stations[i].label), which the hub writes on PanelWord and LabelPlate.
local function stationLabel(station: string?, cfg: any): string?
	local id = string.match(station or "", "^Station%d+_(.+)$")
	for _, s in cfg.Stations do
		if s.id == id then
			return s.label
		end
	end
	return nil
end

-- Test-only sample rows on the leaderboards' faces: a carrier at each Board<Key> socket, turned to look at its Aim
-- point (the wings are turned and sockets carry no turn), with a SurfaceGui on its Front face.
local function previewBoards(model: Model, data: any, lines: { string })
	local P = T.CONFIG.previewBoards
	local root = must(model, "Root") :: BasePart
	for key, title in P.titles do
		for _, which in { "", "Title" } do
			local at, aim = find(root, "Board" .. key .. which), find(root, "Board" .. key .. which .. "Aim")
			local size = data.sizes and data.sizes["Board" .. key .. which .. "Size"]
			if at and at:IsA("Attachment") and aim and aim:IsA("Attachment") and size then
				local w, h = size[1], size[3]
				local look = (aim.WorldPosition - at.WorldPosition).Unit
				local carrier = part("Preview" .. key .. which, Vector3.new(w, h, 0.05), CFrame.lookAt(at.WorldPosition + look * 0.03, aim.WorldPosition), Color3.new(1, 1, 1), model, { transparency = 1 })
				carrier:SetAttribute("Note", "test only: sample rows to judge the face's size; the game's display replaces them")
				local gui = Instance.new("SurfaceGui")
				gui.Face = Enum.NormalId.Front
				gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
				gui.PixelsPerStud = P.pixels
				gui.LightInfluence = 0
				gui.AlwaysOnTop = false
				gui.Parent = carrier
				local bg = Instance.new("Frame")
				bg.Size = UDim2.fromScale(1, 1)
				bg.BackgroundColor3 = P.background
				bg.BorderSizePixel = 0
				bg.Parent = gui
				local px, py = w * P.pixels, h * P.pixels
				local function label(text: string, x: number, y: number, lw: number, lh: number, align: Enum.TextXAlignment)
					local t = Instance.new("TextLabel")
					t.BackgroundTransparency = 1
					t.Position = UDim2.fromOffset(x, y)
					t.Size = UDim2.fromOffset(lw, lh)
					t.Text = text
					t.TextColor3 = P.ink
					t.FontFace = Font.fromEnum(Enum.Font.GothamBold)
					t.TextSize = math.floor(lh * P.textShare)
					t.TextXAlignment = align
					t.AutoLocalize = false
					t.Parent = bg
				end
				if which == "Title" then
					label(title, 0, 0, px, py, Enum.TextXAlignment.Center)
				else
					local m = px * P.margin
					local rowH = py * (1 - P.footerShare) / P.rows
					for r = 1, P.rows do
						label(r .. "  " .. P.names[r], m, (r - 1) * rowH, px * 0.7, rowH, Enum.TextXAlignment.Left)
						label(P.values[key][r], px * 0.6, (r - 1) * rowH, px * 0.4 - m, rowH, Enum.TextXAlignment.Right)
					end
					label(P.footer, 0, py * (1 - P.footerShare), px, py * P.footerShare, Enum.TextXAlignment.Center)
					table.insert(lines, string.format("   preview rows on %s: face %.2f x %.2f studs, row %.2f studs, text %d px at %d px per stud (%.2f studs)",
						key, w, h, rowH / P.pixels, math.floor(rowH * P.textShare), P.pixels, math.floor(rowH * P.textShare) / P.pixels))
				end
			end
		end
	end
end

local function extras(model: Model, name: string, spot: CFrame, data: any, cfg: any, lines: { string })
	local C = T.CONFIG
	local Art = require(must(ServerStorage, "WorldGen", "Art") :: ModuleScript) :: any
	local root = must(model, "Root") :: BasePart
	local text, icon = generatedSign(C.station[name])
	local labelText = stationLabel(C.station[name], cfg) or text
	-- the attendant marker at ground level under the socket Attendant (the hub's NpcMarker: 2 x 0.3 x 2)
	local att = find(root, "Attendant")
	if att and att:IsA("Attachment") then
		local size: Vector3 = cfg.HubParts.npcMarker
		local p = att.WorldPosition
		local marker = part("AttendantMarker", size, CFrame.new(p.X, spot.Y + size.Y / 2, p.Z) * spot.Rotation, cfg.Hub.colors.hazard, model, { transparency = C.markerSeeThrough })
		marker:SetAttribute("Note", "test: where the hub's NpcMarker goes (socket Attendant, at ground level)")
		table.insert(lines, string.format("   attendant marker at %.2f studs in front of the slot's middle", -spot:PointToObjectSpace(marker.Position).Z))
	end
	-- the sign text on both faces of the board (sockets SignFace, SignBack, SignSize), in the generator's sign style
	local faceInst, backInst = find(root, "SignFace"), find(root, "SignBack")
	local face = if faceInst and faceInst:IsA("Attachment") then faceInst else nil
	local back = if backInst and backInst:IsA("Attachment") then backInst else nil
	local size = data.sizes and data.sizes.SignSize
	local signStyle = { color = cfg.Hub.colors.signText, pixels = data.signPixels }
	if face and back and size and text then
		for _, s in { { att = face, dir = -1, face = "Front" }, { att = back, dir = 1, face = "Back" } } do
			local cf = s.att.WorldCFrame * CFrame.new(0, 0, s.dir * C.signGap)
			local p = part("SignText" .. s.face, Vector3.new(size[1], size[3], C.signDepth), cf, Color3.new(1, 1, 1), model, { transparency = 1 })
			Art.sign(p, s.face, text, signStyle)
		end
		table.insert(lines, string.format("   sign text on both faces: %q (%.2f x %.2f studs, %s px per stud)", text, size[1], size[3], tostring(data.signPixels)))
	end
	-- the station's word on the back panel's plate, toward the pit (socket PanelWord, size PanelWordSize)
	local wordAt = find(root, "PanelWord")
	local wordSize = data.sizes and data.sizes.PanelWordSize
	if wordAt and wordAt:IsA("Attachment") and wordSize and labelText then
		local cf = wordAt.WorldCFrame * CFrame.new(0, 0, C.signGap)
		local p = part("PanelWordText", Vector3.new(wordSize[1], wordSize[3], C.signDepth), cf, Color3.new(1, 1, 1), model, { transparency = 1 })
		Art.sign(p, "Back", labelText, signStyle) -- the label, as the hub writes it (Hub.stands.boards)
		table.insert(lines, string.format("   panel word toward the pit: %q (%.2f x %.2f studs)", labelText, wordSize[1], wordSize[3]))
	end
	-- the leaderboards' faces: sample rows, test only
	if find(root, "BoardDiggers") then
		previewBoards(model, data, lines)
	end
	-- the floating icon: a clone of the generated station's, its centre at Hub.icon.height above the ground
	if icon then
		local anchorAt: Vector3
		if face and back then
			anchorAt = (face.WorldPosition + back.WorldPosition) / 2
		else
			local a = find(root, C.iconAnchorSocket[name] or "")
			anchorAt = if a and a:IsA("Attachment") then a.WorldPosition else root.Position
		end
		local anchor = part("IconAnchor", Vector3.new(0.2, 0.2, 0.2), CFrame.new(anchorAt) * spot.Rotation, Color3.new(1, 1, 1), model, { transparency = 1 })
		local gui = icon:Clone()
		gui.Adornee = anchor
		gui.StudsOffset = Vector3.zero
		gui.StudsOffsetWorldSpace = Vector3.new(0, spot.Y + cfg.Hub.icon.height - anchorAt.Y, 0)
		gui.Parent = anchor
		table.insert(lines, string.format("   icon centre %.2f above the ground (the generated stall's: %.2f)", anchorAt.Y + gui.StudsOffsetWorldSpace.Y - spot.Y, cfg.Hub.icon.height))
	end
	-- the ring: its prompt on the button, and a few glow steps lit
	local promptAt = find(root, "Prompt")
	if promptAt and promptAt:IsA("Attachment") then
		local pp = Instance.new("ProximityPrompt")
		pp.Name = "TestPrompt"
		pp.ActionText = text or name
		pp.ObjectText = "test"
		pp.MaxActivationDistance = data.promptReach or C.prompt.distance
		pp.RequiresLineOfSight = C.prompt.lineOfSight
		pp.HoldDuration = 0
		pp.Parent = promptAt
		table.insert(lines, string.format("   prompt on the button, %.2f studs from the path pad's middle", (promptAt.WorldPosition - (spot * CFrame.new(0, 0, -cfg.Surface.stationPromptOut)).Position).Magnitude))
	end
	if data.states and data.states[C.ringState] then
		local Setup = require(must(kitFolder(), "StandSetup") :: ModuleScript) :: any
		Setup.showClasses(model, data, data.states[C.ringState])
		table.insert(lines, "   glow shown: " .. C.ringState)
	end
end

local function describeImport(name: string, src: Instance, lines: { string })
	local meshes, textured, surface, kinds = 0, 0, 0, {}
	for _, d in src:GetDescendants() do
		if d:IsA("MeshPart") then
			meshes += 1
			if d.TextureID ~= "" then
				textured += 1
			end
			if d:FindFirstChildOfClass("SurfaceAppearance") then
				surface += 1
			end
			local id = d.MeshId
			kinds[string.match(id, "^(%a+://)") or (if id == "" then "(empty)" else id)] = true
		end
	end
	local k = {}
	for v in kinds do
		table.insert(k, v)
	end
	table.insert(lines, string.format("%s: import '%s' (%s), %d MeshParts, %d with TextureID, %d with a SurfaceAppearance, mesh ids %s",
		name, src.Name, src.ClassName, meshes, textured, surface, table.concat(k, " ")))
end

function T.setUp(): string
	local C = T.CONFIG
	local kit = kitFolder()
	local Setup = require(must(kit, "StandSetup") :: ModuleScript) :: any
	local Data = require(must(kit, "StandData") :: ModuleScript) :: any
	local cfg = config()
	local test = workspace:FindFirstChild("_StandKitTest")
	assert(test, "no test area: run T.buildArea() first")
	local store = kit:FindFirstChild("Imported")
	if not store then
		store = Instance.new("Folder")
		store.Name = "Imported"
		store:SetAttribute("Note", "the raw 3D Importer results, kept as they came; StandTestArea sets copies up")
		store.Parent = kit
	end
	local lines = {}
	local imports, skipped = findImports(test, Data)
	for _, s in skipped do
		table.insert(lines, s)
	end
	for name, src in imports do
		-- a newer import replaces the kept one; the older one moves to Imported.Previous (archived, never deleted)
		local older = store:FindFirstChild(name)
		if older then
			local previous = store:FindFirstChild("Previous")
			if not previous then
				previous = Instance.new("Folder")
				previous.Name = "Previous"
				previous.Parent = store
			end
			local n = 1
			while previous:FindFirstChild(string.format("%s_%d", name, n)) do
				n += 1
			end
			older.Name = string.format("%s_%d", name, n)
			older.Parent = previous
			table.insert(lines, string.format("kept the older import of %s as Imported.Previous.%s", name, older.Name))
		end
		src.Name = name
		src.Parent = store
		table.insert(lines, "moved the import of " .. name .. " into ServerStorage.StandKit.Imported")
	end
	for i, name in C.order do
		local src = store:FindFirstChild(name)
		local slot = test:FindFirstChild("Slot_" .. name)
		if src and slot and Data[name] then
			describeImport(name, src, lines)
			local old = slot:FindFirstChild(name)
			if old then
				old:Destroy() -- an earlier set-up copy made here, inside the test area
			end
			local spot = slotCFrame(i)
			local model = Setup.setup(src:Clone(), Data[name], spot, { parent = slot })
			local box, bsize = model:GetBoundingBox()
			table.insert(lines, string.format("   set up: lowest point %.3f, top %.2f above the ground, %d collision boxes",
				box.Y - bsize.Y / 2 - spot.Y, box.Y + bsize.Y / 2 - spot.Y, #(function() local t = {} for _, c in model:GetChildren() do if string.match(c.Name, "^Collide_") then table.insert(t, c) end end return t end)()))
			extras(model, name, spot, Data[name], cfg, lines)
		elseif Data[name] then
			table.insert(lines, name .. ": not imported yet")
		end
	end
	return table.concat(lines, "\n")
end

-- ------------------------------------------------------------------------------------------------- audit

function T.audit(): string
	local C = T.CONFIG
	local Checks = require(must(ServerStorage, "WorldGen", "WorldChecks") :: ModuleScript) :: any
	local World = require(must(ServerStorage, "WorldGen", "LihFolkWorld") :: ModuleScript) :: any
	local kit = kitFolder()
	local Setup = require(must(kit, "StandSetup") :: ModuleScript) :: any
	local Data = require(must(kit, "StandData") :: ModuleScript) :: any
	local test = must(workspace, "_StandKitTest")
	local ground = must(test, "Ground")
	local lines = {}
	local function one(label: string, model: Instance)
		-- audit the model alone: a folder holding just it (the audit's unit is the outermost Model under the root)
		local holder = Instance.new("Folder")
		holder.Name = "_Audit"
		local parent = model.Parent
		holder.Parent = test
		model.Parent = holder
		local ok, issues, summary = pcall(Checks.audit, holder, { ground })
		local okB, budget = pcall(World.budgetReport, holder, "mobile")
		model.Parent = parent
		holder:Destroy()
		local found = {}
		if ok then
			for _, issue in issues do
				table.insert(found, string.format("%s (%s)", tostring(issue.kind), tostring(issue.detail)))
			end
		end
		table.insert(lines, string.format("%s: audit %s; budget %s", label,
			if ok then (if #found == 0 then "clean" else table.concat(found, ", ")) else ("failed: " .. tostring(issues)),
			if okB then (if #budget.warnings == 0 then "no warnings" else table.concat(budget.warnings, "; ")) else ("failed: " .. tostring(budget))))
	end
	for i, name in C.order do
		local slot = test:FindFirstChild("Slot_" .. name)
		local model = slot and (slot:FindFirstChild(name) or slot:FindFirstChild("GeneratedStall_copy"))
		if model then
			one(name, model)
		end
		-- the control: the same import set up without the lift must fail the floating test
		local src = find(kit, "Imported", name)
		if src and name == "SellHubStand" then
			local data = table.clone(Data[name])
			data.lift = 0
			local control = Setup.setup(src:Clone(), data, slotCFrame(i) * CFrame.new(0, 0, -40), { parent = test })
			control.Name = name .. "_NoLiftControl"
			one(name .. " without the lift (control)", control)
			control:Destroy()
		end
	end
	return table.concat(lines, "\n")
end

-- ------------------------------------------------------------------------------------------------- play mode

-- Walks the real character into and round each set-up model (server physics, as PlayTests does: an unfocused Studio
-- client runs at about 15 frames a second). Reports where the character stops when it walks straight at the middle
-- from the front, the back and the side (the side walk runs through the middle of the collision boxes, not the
-- footprint's: on the ring the footprint's middle lies 0.5 studs from the plinth's corner and the character slid
-- round it, 2026-12-01), where it lands when it jumps at the front counter, and whether it gets from the path pad
-- round to the pit pad.
function T.walks(): string
	local C = T.CONFIG
	local W = C.walk
	local Players = game:GetService("Players")
	local player = Players:GetPlayers()[1]
	assert(player, "no player: start a play test first")
	local char = player.Character or player.CharacterAdded:Wait()
	local hum = char:WaitForChild("Humanoid") :: Humanoid
	local hrp = char:WaitForChild("HumanoidRootPart") :: BasePart
	hrp:SetNetworkOwner(nil)
	local cfg = config()
	local lines = {}
	local function put(at: Vector3, look: Vector3)
		hrp.AssemblyLinearVelocity = Vector3.zero
		local p = at + Vector3.new(0, W.character, 0)
		char:PivotTo(CFrame.lookAt(p, p + Vector3.new(look.X, 0, look.Z)))
		task.wait(W.settle)
	end
	local function go(goal: Vector3): (Vector3, boolean, number)
		local done, reached = false, false
		local conn = hum.MoveToFinished:Connect(function(r)
			done, reached = true, r
		end)
		local t0 = os.clock()
		hum:MoveTo(goal)
		while not done and os.clock() - t0 < W.timeout do
			task.wait(0.1)
		end
		conn:Disconnect()
		return hrp.Position, reached, os.clock() - t0
	end
	for i, name in C.order do
		local test = workspace:FindFirstChild("_StandKitTest")
		local slot = test and test:FindFirstChild("Slot_" .. name)
		if slot and (slot:FindFirstChild(name) or name == "Generated") then
			local spot = slotCFrame(i)
			local function local_(v: Vector3): Vector3
				return spot:PointToObjectSpace(v)
			end
			local parts = {}
			-- the middle of the collision boxes along the front axis (0 when the model has none)
			local zLo, zHi = math.huge, -math.huge
			local model = slot:FindFirstChild(name)
			for _, c in (if model then model:GetChildren() else {}) do
				if c:IsA("BasePart") and string.match(c.Name, "^Collide_") then
					local z = local_(c.Position).Z
					zLo, zHi = math.min(zLo, z - c.Size.Z / 2), math.max(zHi, z + c.Size.Z / 2)
				end
			end
			local zMid = if zLo < zHi then (zLo + zHi) / 2 else 0
			-- a model wider than a stall (the leaderboards) is walked round further out
			local wide = halfWidth(name, cfg) - cfg.Surface.stationSize.X / 2
			local startOut, sideOut = W.startOut + math.max(0, wide), W.sideOut + math.max(0, wide)
			for _, probe in {
				{ label = "front", from = Vector3.new(0, 0, -W.startOut), to = Vector3.zero },
				{ label = "back", from = Vector3.new(0, 0, W.startOut), to = Vector3.zero },
				{ label = "side", from = Vector3.new(startOut, 0, zMid), to = Vector3.new(0, 0, zMid) },
			} do
				local from = (spot * CFrame.new(probe.from)).Position
				local to = (spot * CFrame.new(probe.to)).Position
				put(from, to - from)
				local stop = go(to)
				local l = local_(stop)
				local out = if probe.label == "side" then l.X else (if probe.label == "front" then -l.Z else l.Z)
				table.insert(parts, string.format("%s stops %.2f from the middle", probe.label, out))
			end
			-- a jump at the front counter: run at the middle from W.jumpFrom in front and jump once
			do
				local from = (spot * CFrame.new(0, 0, -W.jumpFrom)).Position
				put(from, spot.Position - from)
				hum:MoveTo(spot.Position)
				task.wait(W.jumpDelay)
				hum.Jump = true
				task.wait(W.timeout / 2)
				local l = local_(hrp.Position)
				table.insert(parts, string.format("a jump at the front ends at (%.2f, %.2f) from the middle", l.X, l.Z))
			end
			-- round from the path pad to the pit pad, past the side
			local path = (spot * CFrame.new(0, 0, -cfg.Surface.stationPromptOut)).Position
			put(path, spot.Position - path)
			local t = 0
			local ok = true
			for _, wp in { Vector3.new(sideOut, 0, -cfg.Surface.stationPromptOut), Vector3.new(sideOut, 0, cfg.Hub.stall.promptOutPit), Vector3.new(0, 0, cfg.Hub.stall.promptOutPit) } do
				local _, reached, dt = go((spot * CFrame.new(wp)).Position)
				t += dt
				ok = ok and reached
			end
			local endAt = local_(hrp.Position)
			table.insert(parts, string.format("path pad to pit pad round the side: %s in %.1f s (ends %.2f from the pit pad's middle)",
				if ok then "arrived" else "did not arrive", t, (Vector3.new(endAt.X, 0, endAt.Z) - Vector3.new(0, 0, cfg.Hub.stall.promptOutPit)).Magnitude))
			table.insert(lines, name .. ": " .. table.concat(parts, "; "))
		end
	end
	return table.concat(lines, "\n")
end

return T
