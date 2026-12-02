-- Checks ShovelBuild in Studio against the design geometry, without needing the screen.
-- Run in Edit mode in an UNPUBLISHED place with a local file server on art/shovels_stud (py serve_once.py . <port> 600):
--   the caller fetches this file, puts it in a temporary ModuleScript and calls the returned function with the base URL.
-- It loads ShovelBuild, the Catalog and every Data module from the server into a temporary folder, builds each shovel
-- far above the map, fires the rays of out/verify/<Id>.json at it (py verify_expected.py) and compares where they land.
-- It also counts parts, triangles, wedges, floating pieces, studded faces and Neon parts, and checks the template
-- contract (Body, Grip, Tip, Blade, one Weld per part). Everything it makes is destroyed again before it returns,
-- unless keep = true (then the package folder stays in ServerStorage for a capture and the caller removes it).
-- Status: run in Studio (Edit) on 2026-12-02.
local HttpService = game:GetService("HttpService")
local ServerStorage = game:GetService("ServerStorage")

-- plant = true turns the first wedge of every shovel half a turn before building: the rays must then report it
-- (a check that cannot fail proves nothing).
return function(base: string, keep: boolean?, plant: boolean?): string
	local function get(path: string): string
		return HttpService:GetAsync(base .. path, true)
	end
	local out = {}
	local old = ServerStorage:FindFirstChild("_ShovelCheck")
	if old then
		old:Destroy()
	end
	local package = Instance.new("Folder")
	package.Name = "_ShovelCheck"
	local function module(name: string, path: string, parent: Instance): ModuleScript
		local m = Instance.new("ModuleScript")
		m.Name = name
		m.Source = get(path)
		m.Parent = parent
		return m
	end
	local buildModule = module("ShovelBuild", "roblox/StudShovels/ShovelBuild.luau", package)
	module("Catalog", "roblox/StudShovels/Catalog.luau", package)
	local dataFolder = Instance.new("Folder")
	dataFolder.Name = "Data"
	dataFolder.Parent = package
	local index = HttpService:JSONDecode(get("out/verify/index.json"))
	for _, id in index do
		module(id, "roblox/StudShovels/Data/" .. id .. ".luau", dataFolder)
	end
	package.Parent = ServerStorage
	local Build = require(buildModule) :: any

	local stage = Instance.new("Folder")
	stage.Name = "_ShovelCheckStage"
	stage.Parent = workspace
	local origin = CFrame.new(0, 3000, 0)
	local totalRays, totalBad, totalTris, totalParts = 0, 0, 0, 0
	for _, id in index do
		local want = HttpService:JSONDecode(get("out/verify/" .. id .. ".json"))
		local dataModule = dataFolder:FindFirstChild(id)
		if not dataModule or not dataModule:IsA("ModuleScript") then
			error("no Data module for " .. id)
		end
		local data = require(dataModule) :: any
		if plant then
			local copy = table.clone(data)
			copy.Parts = table.clone(data.Parts)
			for i, row in copy.Parts do
				if row[1] == "W" then
					local r = table.clone(row)
					r[6], r[7] = -row[6], -row[7] -- y and z axes reversed: the slope now faces the other way
					copy.Parts[i] = r
					break
				end
			end
			data = copy
		end
		local model = Build.build(data, origin)
		model.Parent = stage
		local parts, wedges, floats, studded, neon, welds = 0, 0, 0, 0, 0, 0
		local body = model.PrimaryPart
		for _, d in model:GetDescendants() do
			if d:IsA("BasePart") and d ~= body then
				parts += 1
				if d:IsA("WedgePart") then
					wedges += 1
				end
				if d:GetAttribute("Float") then
					floats += 1
				end
				if d.Material == Enum.Material.Neon then
					neon += 1
				end
				for _, face in { "RightSurface", "LeftSurface", "TopSurface", "BottomSurface", "BackSurface", "FrontSurface" } do
					if (d :: any)[face] == Enum.SurfaceType.Studs then
						studded += 1
					end
				end
				local weld = d:FindFirstChildOfClass("Weld")
				if weld and weld.Part0 == body and weld.Part1 == d then
					welds += 1
				end
				d.CanQuery = true
			end
		end
		local tris = (parts - wedges) * 12 + wedges * 8
		local problems = {}
		local function expect(label: string, got: number, wanted: number)
			if got ~= wanted then
				table.insert(problems, `{label} {got} (want {wanted})`)
			end
		end
		expect("parts", parts, want.parts)
		expect("tris", tris, want.tris)
		expect("wedges", wedges, want.wedges)
		expect("floats", floats, want.floats)
		expect("studded faces", studded, want.studded)
		expect("neon", neon, want.neon)
		expect("welds", welds, want.parts)
		if not body or body.Name ~= "Body" then
			table.insert(problems, "no Body PrimaryPart")
		else
			for _, name in { "Grip", "Tip", "Blade" } do
				if not body:FindFirstChild(name) then
					table.insert(problems, "no " .. name .. " attachment")
				end
			end
		end
		-- the rays
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = { model }
		local bad, worst, k = 0, 0, 0
		local where = {}
		local function note(x: number, y: number, got: string, e: number)
			bad += 1
			if #where < 8 then
				table.insert(where, string.format("(%.4f, %.4f) got %s want %.3f", x, y, got, e))
			end
		end
		for j = 0, want.ny - 1 do
			for i = 0, want.nx - 1 do
				k += 1
				local x, y = want.x0 + i * want.d, want.y0 + j * want.d
				local from = origin * Vector3.new(x, y, -50)
				local hit = workspace:Raycast(from, Vector3.new(0, 0, 100), params)
				local e = want.z[k]
				if hit then
					local z = hit.Position.Z - origin.Position.Z
					if e == want.miss then
						note(x, y, string.format("%.3f", z), e)
					else
						local err = math.abs(z - e)
						worst = math.max(worst, err)
						if err > 0.02 then
							note(x, y, string.format("%.3f", z), e)
						end
					end
				elseif e ~= want.miss then
					note(x, y, "miss", e)
				end
			end
		end
		totalRays += k
		totalBad += bad
		totalTris += tris
		totalParts += parts
		table.insert(out, string.format("%-16s parts %2d tris %3d rays off %3d of %d (worst depth error %.4f)%s", id, parts, tris, bad, k, worst,
			if #problems > 0 then "  !! " .. table.concat(problems, "; ") else ""))
		if #where > 0 then
			table.insert(out, "    off rays: " .. table.concat(where, " | "))
		end
		model:Destroy()
		task.wait()
	end
	-- the templates folder, as the game would make it
	local folder = Build.templates(package, stage, "ShovelTemplates")
	local n = #folder:GetChildren()
	table.insert(out, string.format("templates: %d models; all shovels: %d parts, %d triangles; rays off %d of %d", n, totalParts, totalTris, totalBad, totalRays))
	stage:Destroy()
	if not keep then
		package:Destroy()
	end
	return table.concat(out, "\n")
end
