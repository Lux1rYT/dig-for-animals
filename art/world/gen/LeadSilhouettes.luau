--!strict
-- The ten lead landmarks as flat black block silhouettes on white, side by side (CP1, second council: "show the
-- lead silhouettes together"). A diagram, not world art: each silhouette follows its BIOME_BIBLE entry (size,
-- class, where it hangs or stands) inside one biome's open height, between a floor line and a ceiling line.
-- `Silhouettes.mask` casts an orthographic ray grid at one slot and returns its filled cells, so shapes can be
-- compared by overlap (intersection over union) after scaling each to the same box.
-- Status: run in Studio 2026-11-27 (CP1 lead silhouette row). v2: the tree and the tallest sunflower reach their bible
-- size (104; v1 drew them about 6 studs short), and the crucible's lava fall lands on the crust at +12 as the bible
-- says. The diagram is drawn for a 128-stud band: only the trim height comes from the config, and the shapes use
-- absolute heights that assume that band (120 open studs).

local Kit = require(script.Parent.Kit)
local Config = require(script.Parent.WorldConfig)

local Silhouettes = {}

-- The diagram is drawn for the recommended 128-stud biome; its open height (ceiling minus floor) comes from the
-- config's transition band. SLOT, ROW and DEPTH are the diagram's own layout, not world dimensions.
local DIAGRAM_BIOME_HEIGHT = 128
local OPEN = DIAGRAM_BIOME_HEIGHT - Config.TRANSITION_HEIGHT
local SLOT = 110 -- studs between slot centres
local ROW = 175 -- studs between the two rows
local DEPTH = 2 -- thickness of every silhouette part
local BLACK = { color = Color3.new(0, 0, 0), query = true }

type Draw = (box: (x: number, y: number, w: number, h: number, angle: number?) -> (), ball: (x: number, y: number, d: number) -> ()) -> ()

-- Each entry draws in slot coordinates: x across (0 = slot centre), y up from the floor line (0) to the ceiling (OPEN).
local LEADS: { { name: string, class: string, draw: Draw } } = {
	{ name = "Great Blossom Tree", class = "canopy", draw = function(box)
		box(0, 0, 12, 104) -- short thick trunk, running up through the crowns
		for i, w in { 28, 36, 44, 52, 60 } do
			box(0, 50 + (i - 1) * 12, w, 6) -- five flat crowns, wider as they rise; the top one ends at 104
		end
	end },
	{ name = "Glimmer Crown", class = "hanging", draw = function(box)
		for _, x in { -14, 0, 14 } do box(x, 112, 0.8, 8) end -- three chains to the ceiling
		box(0, 100, 40, 12) -- the body, 40 across
		for i, len in { 40, 58, 70, 76, 70, 58, 40 } do
			box(-18 + (i - 1) * 6, 100 - len, 2, len) -- crystal strands; the longest ends 96 under the ceiling
		end
	end },
	{ name = "Layer Cake Tower", class = "stepped mound", draw = function(box)
		for i, w in { 60, 48, 36, 24, 12 } do box(0, (i - 1) * 18, w, 18) end
		for _, x in { -4, 0, 4 } do box(x, 90, 1.5, 10) end -- candles up to 100
	end },
	{ name = "Ring Reactor", class = "stacked rings", draw = function(box)
		box(0, 0, 16, 20) -- the short core block
		for _, y in { 30, 64, 98 } do box(0, y, 50, 6) end -- three square rings seen edge-on
		for _, x in { -23, 23 } do box(x, 0, 2, 70) end -- posts under the two lower rings
		for _, x in { -20, 20 } do box(x, 104, 0.8, 16) end -- cables holding the top ring
	end },
	{ name = "Leaning Sunflowers", class = "diagonal", draw = function(box)
		-- three stalks leaning back 20 to 30 degrees, square heads on top; the tallest head reaches 104
		-- the tallest head's top corner: stalk top + 14 * cos(20) + 7 * sin(20) - 7 = 104 when len = 101.6
		for _, s in { { x = -22, len = 70, a = 24 }, { x = -4, len = 101.6, a = 20 }, { x = 14, len = 82, a = 28 } } do
			local r = math.rad(s.a)
			box(s.x, 0, 3, s.len, s.a)
			local hx, hy = s.x + math.sin(r) * s.len, math.cos(r) * s.len
			box(hx, hy - 7, 14, 14, s.a)
		end
	end },
	{ name = "Great Crucible", class = "hanging bowl", draw = function(box)
		for _, x in { -12, -4, 4, 12 } do box(x, 112, 0.8, 8) end -- four chains; the rim is 8 under the ceiling
		for i, w in { 30, 24, 16 } do box(0, 112 - i * 6, w, 6) end -- the stepped bowl
		box(0, 12, 4, 82) -- the lava fall, from the bowl down the black wall onto the crust at +12
	end },
	{ name = "Kelp Cathedral", class = "arch", draw = function(box)
		-- six towers leaning together into a pointed arch with its tip at 104
		for _, t in { { x = -30, a = 16 }, { x = -24, a = 12 }, { x = -18, a = 8 } } do
			local len = 104 / math.cos(math.rad(t.a))
			box(t.x, 0, 5, len, t.a) -- left towers lean right
			box(-t.x, 0, 5, len, -t.a) -- right towers lean left
		end
	end },
	{ name = "Launch Rocket", class = "tower", draw = function(box)
		box(0, 10, 40, 10) -- the asteroid it stands on, floating low
		box(0, 24, 16, 60) -- body
		box(0, 20, 10, 4) -- engine
		for i, w in { 14, 11, 8, 5, 2 } do box(0, 84 + (i - 1) * 4, w, 4) end -- pointed nose, up to 104
		box(-14, 20, 4, 22, 32) -- fins flaring out at the bottom
		box(14, 20, 4, 22, -32)
		box(-27, 20, 4, 64) -- the gantry beside it
		box(-19, 72, 12, 2) -- its arm to the rocket
	end },
	{ name = "Star Egg Clutch", class = "round cluster", draw = function(box, ball)
		box(0, 0, 64, 12) -- the nest
		ball(-17, 30, 36)
		ball(17, 30, 36)
		ball(0, 80, 40) -- the top egg reaches 100
	end },
	{ name = "Tumbledown Steps", class = "spiral", draw = function(box)
		box(-12, 0, 30, 8) -- the low island
		for i = 1, 9 do
			local x = (if i % 2 == 0 then 1 else -1) * (6 + (i % 3) * 6)
			box(x, 8 + i * 10.5, 12, 3) -- floating slabs climbing round, the last one at 104
		end
	end },
}

local function slotOrigin(origin: Vector3, index: number): Vector3
	local col, row = (index - 1) % 5, (index - 1) // 5
	return origin + Vector3.new((col - 2) * SLOT, -row * ROW, 0)
end

-- Builds the row into a new folder (parent it yourself). `origin` is the floor line of the middle slot of row 1.
function Silhouettes.build(origin: Vector3): Folder
	local root = Kit.folder(nil, "LeadSilhouettes")
	root:SetAttribute("Note", "Diagram of the ten lead landmarks (BIOME_BIBLE), not world art. Test only.")
	Kit.box(root, "Backdrop", Vector3.new(5 * SLOT + 40, 2 * ROW + 40, 1), CFrame.new(origin + Vector3.new(0, OPEN / 2 - ROW / 2, -10)), { color = Color3.new(1, 1, 1) })
	for index, lead in LEADS do
		local base = slotOrigin(origin, index)
		local slot = Kit.folder(root, `Slot{index}`)
		slot:SetAttribute("Lead", lead.name)
		slot:SetAttribute("Class", lead.class)
		local grey = { color = Color3.fromRGB(170, 170, 170) }
		Kit.box(slot, "FloorLine", Vector3.new(SLOT - 14, 1, DEPTH), CFrame.new(base + Vector3.new(0, -0.5, -3)), grey)
		Kit.box(slot, "CeilingLine", Vector3.new(SLOT - 14, 1, DEPTH), CFrame.new(base + Vector3.new(0, OPEN + 0.5, -3)), grey)
		local shape = Kit.folder(slot, "Shape")
		local function box(x: number, y: number, w: number, h: number, angle: number?)
			-- (x, y) is the bottom centre; `angle` leans the box clockwise by that many degrees about its bottom centre
			local cf = CFrame.new(base + Vector3.new(x, y, 0)) * CFrame.Angles(0, 0, -math.rad(angle or 0)) * CFrame.new(0, h / 2, 0)
			Kit.box(shape, "Block", Vector3.new(w, h, DEPTH), cf, BLACK)
		end
		local function ball(x: number, y: number, d: number)
			local p = Kit.box(shape, "Ball", Vector3.new(d, d, d), CFrame.new(base + Vector3.new(x, y, 0)), BLACK)
			p.Shape = Enum.PartType.Ball
		end
		lead.draw(box, ball)
		local label = Kit.box(slot, "Label", Vector3.new(SLOT - 14, 12, 1), CFrame.new(base + Vector3.new(0, -10, -3)), { color = Color3.new(1, 1, 1) })
		Kit.sign(label, `{lead.name} ({lead.class})`, Enum.NormalId.Back)
	end
	return root
end

-- Filled cells of one slot's silhouette on a `cell`-stud grid. Returns the cells cropped to their bounding box
-- ({ w, h, cells = { [y * w + x] = true }, area }) and, as `raw`, the same cells keyed "x,y" from the slot's
-- floor line and centre, so two slots can also be compared at real size.
function Silhouettes.mask(root: Folder, index: number, cell: number): any
	local slot = root:FindFirstChild(`Slot{index}`)
	local shape = if slot then slot:FindFirstChild("Shape") else nil
	assert(shape, `no Slot{index}.Shape under {root:GetFullName()}`)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { shape }
	local first = shape:FindFirstChildWhichIsA("BasePart")
	assert(first, `Slot{index} has no parts`)
	local floorLine = slot and slot:FindFirstChild("FloorLine")
	assert(floorLine and floorLine:IsA("BasePart"), `Slot{index} has no FloorLine`)
	local z = first.Position.Z
	local cx = floorLine.Position.X
	local y0 = floorLine.Position.Y + floorLine.Size.Y / 2
	local hits = {}
	local raw = {}
	local minX, maxX, minY, maxY = math.huge, -math.huge, math.huge, -math.huge
	for gy = 0, math.floor((OPEN + 4) / cell) do
		for gx = -math.floor(60 / cell), math.floor(60 / cell) do
			local px, py = cx + gx * cell, y0 + gy * cell
			local hit = workspace:Raycast(Vector3.new(px, py, z + 20), Vector3.new(0, 0, -40), params)
			if hit then
				table.insert(hits, { gx, gy })
				raw[`{gx},{gy}`] = true
				minX, maxX = math.min(minX, gx), math.max(maxX, gx)
				minY, maxY = math.min(minY, gy), math.max(maxY, gy)
			end
		end
	end
	local w, h = maxX - minX + 1, maxY - minY + 1
	local cells = {}
	for _, c in hits do
		cells[(c[2] - minY) * w + (c[1] - minX)] = true
	end
	return { w = w, h = h, cells = cells, area = #hits, raw = raw }
end

-- Overlap of two masks at real size, both standing on their floor line and centred in their slot.
function Silhouettes.iouRaw(a: any, b: any): number
	local inter, union = 0, 0
	for key in a.raw do
		union += 1
		if b.raw[key] then inter += 1 end
	end
	for key in b.raw do
		if not a.raw[key] then union += 1 end
	end
	return if union > 0 then inter / union else 0
end

-- Overlap of two masks after scaling both to a size x size box (nearest cell): intersection over union.
function Silhouettes.iou(a: any, b: any, size: number): number
	local inter, union = 0, 0
	for y = 0, size - 1 do
		for x = 0, size - 1 do
			local ax, ay = math.floor((x + 0.5) / size * a.w), math.floor((y + 0.5) / size * a.h)
			local bx, by = math.floor((x + 0.5) / size * b.w), math.floor((y + 0.5) / size * b.h)
			local ina = a.cells[ay * a.w + ax] == true
			local inb = b.cells[by * b.w + bx] == true
			if ina and inb then inter += 1 end
			if ina or inb then union += 1 end
		end
	end
	return if union > 0 then inter / union else 0
end

Silhouettes.LEADS = LEADS
return Silhouettes
