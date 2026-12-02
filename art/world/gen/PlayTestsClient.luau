--!strict
-- The client half of the play-mode tests (see PlayTests.luau). Self-contained, because the client cannot see
-- ServerStorage: during a play test the server copies this module into ReplicatedStorage (a play-test change, thrown
-- away when the test stops) and execute_luau on the Client data model requires it from there. Test only.
--   PlayTestsClient.ambience()       moves the camera through the hub and both biomes and compares what Lighting,
--                                    Atmosphere, ColorCorrection and Bloom hold with what the presets and the zone
--                                    heights say they should hold (an implementation of its own, not the preview's)
--   PlayTestsClient.perf(poses)      frames per second and the Stats service's scene numbers at camera poses
--   PlayTestsClient.counts()         how many parts of each area this client holds (for the streaming test)
--   PlayTestsClient.release()        hands the camera back to the player
-- Status: run in Studio 2026-11-30 (play tests: the lighting sweep, the scene numbers and the streaming counts).

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local PlayTestsClient = {}

PlayTestsClient.PARAMS = {
	wait = 0.5, -- seconds after a camera move before reading (the preview updates ten times a second outside a band)
	heights = { 40, -10, -17, -20, -23, -40, -120, -145, -148, -151, -200, -260 }, -- camera heights of the sweep
	tolerance = 2, -- largest difference, in 0..255 colour steps, or 0.02 for numbers, that still counts as equal
	perfSeconds = 2,
}

local GROUPS = { "lighting", "atmosphere", "grade", "bloom" }

local function presets(): (any, any, { [string]: any })
	local folder = ReplicatedStorage:WaitForChild("WorldAmbience", 10)
	assert(folder, "ReplicatedStorage.WorldAmbience is missing")
	local A = require(folder:WaitForChild("BiomeAmbience") :: ModuleScript) :: any
	local Z = require(folder:WaitForChild("BiomeZones") :: ModuleScript) :: any
	local resolved: { [string]: any } = {}
	local running: { [string]: any } = { lighting = {}, atmosphere = {}, grade = {}, bloom = {} }
	for _, name in A.order do
		local full: { [string]: any } = {}
		for _, g in GROUPS do
			full[g] = table.clone(running[g])
			for k, v in A.presets[name][g] or {} do
				full[g][k] = v
			end
		end
		resolved[name] = full
		running = full
	end
	return A, Z, resolved
end

-- The two presets and the blend at camera height y, by the zone table.
local function expected(Z: any, resolved: { [string]: any }, y: number): (any, any, number, string)
	local zones = Z.zones
	local index = 1
	for i = 2, #zones do
		if y < zones[i].top then
			index = i
		end
	end
	if index == 1 then
		return resolved[zones[1].name], resolved[zones[1].name], 1, zones[1].name
	end
	local t = math.clamp((zones[index].top - y) / Z.band, 0, 1)
	t = t * t * (3 - 2 * t)
	return resolved[zones[index - 1].name], resolved[zones[index].name], t, zones[index - 1].name .. ">" .. zones[index].name
end

local function difference(a: any, b: any): number
	if typeof(a) == "Color3" and typeof(b) == "Color3" then
		return math.max(math.abs(a.R - b.R), math.abs(a.G - b.G), math.abs(a.B - b.B)) * 255
	elseif typeof(a) == "number" and typeof(b) == "number" then
		return math.abs(a - b) / 0.02 * PlayTestsClient.PARAMS.tolerance
	end
	return if a == b then 0 else math.huge
end

local function mix(a: any, b: any, t: number): any
	if typeof(a) == "number" and typeof(b) == "number" then
		return a + (b - a) * t
	elseif typeof(a) == "Color3" and typeof(b) == "Color3" then
		return a:Lerp(b, t)
	end
	return if t < 0.5 then a else b
end

local function target(group: string): Instance?
	if group == "lighting" then
		return Lighting
	elseif group == "atmosphere" then
		return Lighting:FindFirstChildOfClass("Atmosphere")
	elseif group == "grade" then
		return Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
	end
	return Lighting:FindFirstChildOfClass("BloomEffect")
end

function PlayTestsClient.ambience(): string
	local P = PlayTestsClient.PARAMS
	local _, Z, resolved = presets()
	local camera = workspace.CurrentCamera
	camera.CameraType = Enum.CameraType.Scriptable
	local lines = {}
	local worst = 0
	for _, y in P.heights do
		camera.CFrame = CFrame.new(0, y, 0) -- the pit's axis (ORIGIN is the world origin); the preview reads only the height
		task.wait(P.wait)
		local camY = camera.CFrame.Position.Y
		local a, b, t, zone = expected(Z, resolved, camY)
		local bad = {}
		local largest = 0
		for _, g in GROUPS do
			local inst = target(g) :: any
			if inst then
				for key, want in b[g] do
					local other = a[g][key]
					local exp = if other == nil then want else mix(other, want, t)
					local ok, now = pcall(function()
						return inst[key]
					end)
					if ok then
						local d = difference(now, exp)
						largest = math.max(largest, if d == math.huge then 999 else d)
						if d > P.tolerance then
							table.insert(bad, string.format("%s.%s is %s, expected %s", g, key, tostring(now), tostring(exp)))
						end
					end
				end
			end
		end
		worst = math.max(worst, largest)
		table.insert(lines, string.format("camera y %.1f (%s, blend %.2f): Ambient %s, Brightness %.2f, GlobalShadows %s; %s", camY, zone, t, tostring(Lighting.Ambient), Lighting.Brightness, tostring(Lighting.GlobalShadows),
			if #bad == 0 then "all values as expected" else table.concat(bad, "; ")))
	end
	table.insert(lines, string.format("largest difference: %.2f (tolerance %.2f)", worst, P.tolerance))
	return table.concat(lines, "\n")
end

-- poses: { { name, CFrame } }
function PlayTestsClient.perf(poses: { any }): string
	local P = PlayTestsClient.PARAMS
	local Stats = game:GetService("Stats") :: any
	local camera = workspace.CurrentCamera
	camera.CameraType = Enum.CameraType.Scriptable
	local lines = {}
	for _, pose in poses do
		camera.CFrame = pose[2]
		task.wait(1)
		local frames = 0
		local conn = RunService.RenderStepped:Connect(function()
			frames += 1
		end)
		task.wait(P.perfSeconds)
		conn:Disconnect()
		local parts = {}
		for _, key in { "SceneDrawcallCount", "SceneTriangleCount", "ShadowsDrawcallCount", "RenderCPUFrameTime", "RenderGPUFrameTime", "FrameTime", "InstanceCount", "PrimitivesCount" } do
			local ok, v = pcall(function()
				return Stats[key]
			end)
			table.insert(parts, key .. " " .. (if ok then (if typeof(v) == "number" then string.format("%.2f", v) else tostring(v)) else "n/a"))
		end
		local okM, mem = pcall(function()
			return Stats:GetTotalMemoryUsageMb()
		end)
		table.insert(lines, string.format("%s: %.1f frames a second; %s; memory %s MB", pose[1], frames / P.perfSeconds, table.concat(parts, ", "), if okM then string.format("%.0f", mem) else "n/a"))
	end
	return table.concat(lines, "\n")
end

function PlayTestsClient.counts(): string
	local world = workspace:FindFirstChild("World")
	if not world then
		return "World: not on this client"
	end
	local lines = {}
	local function count(root: Instance?, filter: ((BasePart) -> boolean)?): number
		if not root then
			return 0
		end
		local n = 0
		for _, d in root:GetDescendants() do
			if d:IsA("BasePart") and (filter == nil or filter(d)) then
				n += 1
			end
		end
		return n
	end
	local biomes = world:FindFirstChild("Biomes")
	table.insert(lines, "Surface " .. count(world:FindFirstChild("Surface")))
	table.insert(lines, "Shared " .. count(world:FindFirstChild("Shared")))
	if biomes then
		for _, b in biomes:GetChildren() do
			local backdrop = count(b, function(p: BasePart): boolean
				return p:GetAttribute("Element") == "backdrop"
			end)
			local shell = b:FindFirstChild("Shell")
			table.insert(lines, string.format("%s %d (shell %d, backdrop %d)", b.Name, count(b), count(shell), backdrop))
		end
	end
	local camera = workspace.CurrentCamera
	table.insert(lines, string.format("camera at (%.0f, %.0f, %.0f)", camera.CFrame.Position.X, camera.CFrame.Position.Y, camera.CFrame.Position.Z))
	return table.concat(lines, "; ")
end

function PlayTestsClient.release(): string
	workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
	return "camera handed back"
end

return PlayTestsClient
