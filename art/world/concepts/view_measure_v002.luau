--!strict
-- Dig for Animals: what can a player see? (art brief, Phase 2; Edit mode, Studio MCP)
-- Lives in DigForAnimals_World as Workspace.ReferenceWorld._Tools.ViewMeasure. For one concept folder it casts
-- rays from where the DEFAULT ROBLOX CAMERA would be (12.5 studs from the head, behind the character) to points
-- every 8 studs down each plot's shaft strip, and to the stand-in diver on it. A point counts as seen when nothing
-- solid is in the way AND it is inside the camera's 70-degree vertical field of view.
--   look "level"  the camera pitched 20 degrees down, turned toward that shaft (how players usually hold it)
--   look "steep"  the camera pitched 60 degrees down, turned toward that shaft (a deliberate look into the depth)
--   look "down"   the camera straight above the character, looking straight down (glass floors); the frame is
--                 about 35 degrees from straight down along its short side and 51 along its long side
-- Rays skip every Glass part (a view passes through glass). v001 relied on CanQuery = false, which Roblox ignores
-- on a part that still collides, so its glass floors blocked every ray.
-- Status: run in Studio 2026-11-27 (v001 gave wrong results for glass floors; v002's results are in timings.md).
-- (The copy inside the place still carries the older status comment.)

local M = {}

local LAYER, DEPTH = 64, 448
local ZOOM = 12.5 -- default camera distance from the head
local HEAD = 4.5 -- head height above the ground the character stands on

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.FilterDescendantsInstances = {}

type Shaft = { index: number, shaft: BasePart, diver: BasePart, top: CFrame }

local function shaftsOf(concept: Instance): { Shaft }
	local list = {}
	local plots = concept:FindFirstChild("Plots")
	for i = 1, 6 do
		local plot = plots and plots:FindFirstChild("Plot" .. i)
		local shaft = plot and plot:FindFirstChild(`Plot{i}_Shaft`)
		local diver = plot and plot:FindFirstChild(`Plot{i}_Diver`)
		if shaft and shaft:IsA("BasePart") and diver and diver:IsA("BasePart") then
			table.insert(list, { index = i, shaft = shaft, diver = diver, top = shaft.CFrame * CFrame.new(0, DEPTH / 2, -0.35) })
		end
	end
	return list
end

local function seen(camera: Vector3, point: Vector3, s: Shaft): boolean
	local hit = workspace:Raycast(camera, (point - camera) * 1.02, params)
	return hit ~= nil and (hit.Instance == s.shaft or hit.Instance == s.diver) and (hit.Position - point).Magnitude < 3
end

-- ground = the point on the ground the character stands on.
function M.look(concept: Instance, ground: Vector3, mode: string): string
	local list = shaftsOf(concept)
	local glass = {}
	for _, d in concept:GetDescendants() do
		if d:IsA("BasePart") and d.Material == Enum.Material.Glass then
			table.insert(glass, d)
		end
	end
	params.FilterDescendantsInstances = glass
	local perLayer = table.create(7, 0)
	local shaftsSeen, diversSeen, samples, samplesSeen = 0, 0, 0, 0
	local l6, l7 = 0, 0
	local head = ground + Vector3.new(0, HEAD, 0)
	for _, s in list do
		local camera: Vector3
		local inFrame: (Vector3) -> boolean
		if mode == "down" then
			camera = head + Vector3.new(0, ZOOM, 0)
			inFrame = function(p: Vector3): boolean
				local d = (p - camera).Unit
				return math.deg(math.acos(math.clamp(-d.Y, -1, 1))) <= 35
			end
		else
			local pitch = if mode == "steep" then 60 else 20
			local flat = Vector3.new(s.top.Position.X - ground.X, 0, s.top.Position.Z - ground.Z)
			local f = if flat.Magnitude > 0.01 then flat.Unit else Vector3.new(0, 0, -1)
			camera = head - f * (ZOOM * math.cos(math.rad(pitch))) + Vector3.new(0, ZOOM * math.sin(math.rad(pitch)), 0)
			inFrame = function(p: Vector3): boolean
				local d = (p - camera).Unit
				local depression = math.deg(math.asin(math.clamp(-d.Y, -1, 1)))
				return depression >= pitch - 35 and depression <= pitch + 35
			end
		end
		local any = false
		for d = 4, DEPTH - 4, 8 do
			local point = (s.top * CFrame.new(0, -d, 0)).Position
			samples += 1
			if inFrame(point) and seen(camera, point, s) then
				samplesSeen += 1
				any = true
				local layer = math.clamp(math.ceil(d / LAYER), 1, 7)
				perLayer[layer] += 1
				local a = ((s.top * CFrame.new(0, -(d - 4), 0)).Position - camera).Unit
				local b = ((s.top * CFrame.new(0, -(d + 4), 0)).Position - camera).Unit
				local ang = math.deg(math.acos(math.clamp(a:Dot(b), -1, 1)))
				if layer == 6 then
					l6 += ang
				elseif layer == 7 then
					l7 += ang
				end
			end
		end
		if any then
			shaftsSeen += 1
		end
		if inFrame(s.diver.Position) and seen(camera, s.diver.Position, s) then
			diversSeen += 1
		end
	end
	local layers = {}
	for l = 1, 7 do
		table.insert(layers, string.format("%3d", perLayer[l] / (#list * 8) * 100))
	end
	local n = math.max(1, shaftsSeen)
	return string.format("%-6s shafts %d/6  divers %d/6  length seen %3d%%  by layer %%: %s  | Dino %.1f deg, Magma %.1f deg per shaft seen",
		mode, shaftsSeen, diversSeen, samplesSeen / math.max(1, samples) * 100, table.concat(layers, " "), l6 / n, l7 / n)
end

-- All three looks from one standing point. marker = a Route_* part (it floats 3 studs above the ground).
function M.report(conceptName: string, markerPath: { string }, label: string): string
	local concept = workspace.ReferenceWorld.Concepts:FindFirstChild(conceptName)
	if not concept then
		return `{conceptName}: not in Workspace`
	end
	local node: Instance? = concept
	for _, name in markerPath do
		node = node and node:FindFirstChild(name)
	end
	if not node or not node:IsA("BasePart") then
		return `{conceptName} {label}: marker not found`
	end
	local ground = node.Position - Vector3.new(0, 3, 0)
	local lines = { `{conceptName}  from {label}` }
	for _, mode in { "level", "steep", "down" } do
		table.insert(lines, "    " .. M.look(concept, ground, mode))
	end
	return table.concat(lines, "\n")
end

return M
