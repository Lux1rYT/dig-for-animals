--!strict
-- Play-mode tests on the built world (WORLD_BRIEF sections 6.6, 13 and 14). Test only, never gameplay: run from
-- execute_luau on the Server data model of a Studio play test; nothing here is saved, because a play test's changes
-- are thrown away when it stops.
--   PlayTests.plan(cfg)          the walking routes of the brief's timing targets, for every plot: gate to the pit
--                                rim, gate to the nearest sell stall, gate to the farthest stall. "Nearest" and
--                                "farthest" are chosen by the length of a computed path (PathfindingService) to each
--                                stall's nearer prompt pad, so a stall served on both sides counts by its nearer side.
--   PlayTests.startWalks(cfg)    walks every planned route with the real character in a background thread and
--                                keeps the results; PlayTests.results() returns them so far, as text.
-- How a walk is timed (as at CP1): the character stands at the start; time runs from its first step until it is
-- within PARAMS.arrive studs of the goal (on the ground plane), at the default WalkSpeed of 16.
-- The dig floor is moved deep first, so no path crosses the pit (a player who jumps in cannot walk back up).
-- The server takes over the character's physics for the walks (SetNetworkOwner(nil)): Studio throttles an unfocused
-- window to about 15 frames a second, and a character simulated by that client walked at about 9.5 studs a second
-- instead of 16 (measured 2026-11-30). The distance actually walked is summed frame by frame.
-- Status: run in Studio 2026-11-30 (play tests: the 18 walks in CP2_REPORT.md ran with this version).

local Players = game:GetService("Players")
local PathfindingService = game:GetService("PathfindingService")
local CollectionService = game:GetService("CollectionService")

local Layout = require(script.Parent.Layout)
local Kit = require(script.Parent.Kit)
local Shots = require(script.Parent.Shots)

local PlayTests = {}

PlayTests.PARAMS = {
	-- no jumping: with jumps allowed the planner went in at a stall's open side and over its pit counter (3.4 studs),
	-- where the character stuck (measured 2026-11-30); a player walks round
	agent = { AgentRadius = 2, AgentHeight = 5, AgentCanJump = false, AgentCanClimb = false, WaypointSpacing = 4 },
	arrive = 2.5, -- studs from the goal that count as arrived (CP1's rule)
	stepTimeout = 6, -- seconds a single waypoint may take before the walk is called stuck
	settle = 1, -- seconds the character stands still after a teleport
	lift = 3, -- studs above the start the character is put down
	rimIn = 1, -- the rim target: this far past the rim's lip walk, towards the pit (CP1's rule)
	deepFloor = "bottom", -- the dig floor stands at the bottom of the deepest built biome during walks
	targets = { gateToRim = 5, nearestSell = 8, farthestStall = 20 }, -- seconds (WORLD_BRIEF 6.6)
}

local results: { any } = {}
local running = false

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

local function pathLength(points: { Vector3 }): number
	local n = 0
	for i = 2, #points do
		n += (points[i] - points[i - 1]).Magnitude
	end
	return n
end

local function compute(from: Vector3, to: Vector3): (Path?, number, string)
	local path = PathfindingService:CreatePath(PlayTests.PARAMS.agent)
	local ok, err = pcall(function()
		path:ComputeAsync(from, to)
	end)
	if not ok then
		return nil, math.huge, "error: " .. tostring(err)
	end
	if path.Status ~= Enum.PathStatus.Success then
		return nil, math.huge, tostring(path.Status)
	end
	local points = {}
	for _, w in path:GetWaypoints() do
		table.insert(points, w.Position)
	end
	return path, pathLength(points), "Success"
end

-- The prompt pads of every stall: { stall name, id, group, side, position }.
local function pads(): { any }
	local list = {}
	-- only the real hub's pads: CP1's test hubs under World._Test carry the same tags and stall names
	local surface = (workspace :: any).World.Surface
	for _, p in CollectionService:GetTagged("StationPrompt") do
		if p:IsA("BasePart") and p:IsDescendantOf(surface) then
			local stall = p.Parent
			table.insert(list, { stall = if stall then stall.Name else "?", id = p:GetAttribute("StationId"), side = p:GetAttribute("Side"), position = p.Position })
		end
	end
	return list
end

function PlayTests.plan(cfg: any): { any }
	local S = cfg.Surface
	local L = Layout.surface(cfg)
	local P = PlayTests.PARAMS
	local all = pads()
	local routes = {}
	for _, plot in L.plots do
		local gate: Vector3 = plot.gate
		local rim = Kit.at(cfg, plot.angle, L.rimInner + S.rimLipWidth + P.rimIn, 0)
		table.insert(routes, { name = `plot {plot.index}: gate to the pit rim`, kind = "gateToRim", from = gate, to = rim })
		-- every stall by its nearer pad
		local best: { [string]: any } = {}
		for _, pad in all do
			local _, studs, status = compute(gate, pad.position)
			local old = best[pad.stall]
			if status == "Success" and (old == nil or studs < old.studs) then
				best[pad.stall] = { stall = pad.stall, id = pad.id, side = pad.side, studs = studs, position = pad.position }
			end
		end
		local nearestSell, farthest = nil, nil
		for _, b in best do
			if typeof(b.id) == "string" and string.find(b.id, "^Sell") and (nearestSell == nil or b.studs < nearestSell.studs) then
				nearestSell = b
			end
			if farthest == nil or b.studs > farthest.studs then
				farthest = b
			end
		end
		if nearestSell then
			table.insert(routes, { name = `plot {plot.index}: gate to the nearest sell stall ({nearestSell.stall}, {nearestSell.side} side, path {string.format("%.1f", nearestSell.studs)} studs)`, kind = "nearestSell", from = gate, to = nearestSell.position })
		end
		if farthest then
			table.insert(routes, { name = `plot {plot.index}: gate to the farthest stall ({farthest.stall}, {farthest.side} side, path {string.format("%.1f", farthest.studs)} studs)`, kind = "farthestStall", from = gate, to = farthest.position })
		end
	end
	return routes
end

local function character(): (Model, Humanoid, BasePart)
	local player = Players:GetPlayers()[1]
	assert(player, "no player: start a play test first")
	local char = player.Character or player.CharacterAdded:Wait()
	local hum = char:WaitForChild("Humanoid") :: Humanoid
	local root = char:WaitForChild("HumanoidRootPart") :: BasePart
	return char, hum, root
end

local function walk(route: any): any
	local P = PlayTests.PARAMS
	local char, hum, root = character()
	hum.WalkSpeed = 16
	char:PivotTo(CFrame.lookAt(route.from + Vector3.new(0, P.lift, 0), route.to + Vector3.new(0, P.lift, 0)))
	pcall(function()
		root:SetNetworkOwner(nil) -- the server simulates the character at full rate
	end)
	hum:MoveTo(route.from) -- a teleported character keeps walking to its last target otherwise
	task.wait(P.settle)
	local path, studs, status = compute(root.Position, route.to)
	if not path then
		return { name = route.name, kind = route.kind, status = status }
	end
	local waypoints = path:GetWaypoints()
	local t0 = os.clock()
	local arrived = false
	local stuck = false
	local walked = 0
	local last = flat(root.Position)
	local conn = game:GetService("RunService").Heartbeat:Connect(function()
		local now = flat(root.Position)
		walked += (now - last).Magnitude
		last = now
	end)
	for i = 2, #waypoints do
		local w = waypoints[i]
		if w.Action == Enum.PathWaypointAction.Jump then
			hum.Jump = true
		end
		hum:MoveTo(w.Position)
		local started = os.clock()
		while true do
			if (flat(root.Position) - flat(route.to)).Magnitude <= P.arrive then
				arrived = true
				break
			end
			if (flat(root.Position) - flat(w.Position)).Magnitude <= 1.5 then
				break
			end
			if os.clock() - started > P.stepTimeout then
				stuck = true
				break
			end
			task.wait()
		end
		if arrived or stuck then
			break
		end
	end
	if not arrived and not stuck then
		hum:MoveTo(route.to)
		local started = os.clock()
		while (flat(root.Position) - flat(route.to)).Magnitude > P.arrive and os.clock() - started < P.stepTimeout do
			task.wait()
		end
		arrived = (flat(root.Position) - flat(route.to)).Magnitude <= P.arrive
	end
	local seconds = os.clock() - t0
	conn:Disconnect()
	return { name = route.name, kind = route.kind, status = if arrived then "arrived" elseif stuck then "stuck" else "not arrived", seconds = seconds, studs = studs, walked = walked, target = P.targets[route.kind] }
end

-- Puts the dig floor deep, plans every route and walks them one after another in a background thread.
function PlayTests.startWalks(cfg: any): string
	if running then
		return "walks are already running"
	end
	running = true
	results = {}
	local deep = Shots.floors(cfg, cfg.BuiltBiomes)[PlayTests.PARAMS.deepFloor]
	Shots.floor(cfg, deep)
	task.spawn(function()
		local ok, err = pcall(function()
			local routes = PlayTests.plan(cfg)
			table.insert(results, { name = `planned {#routes} routes`, status = "plan" })
			for _, route in routes do
				table.insert(results, walk(route))
			end
		end)
		if not ok then
			table.insert(results, { name = "error", status = tostring(err) })
		end
		running = false
	end)
	return "walks started"
end

-- Copies PlayTestsClient into ReplicatedStorage so the client can require it (a play-test change: it is thrown away
-- when the test stops). Run on the Server data model of a play test only.
function PlayTests.shareClient(): string
	assert(game:GetService("RunService"):IsRunning(), "only during a play test")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local old = ReplicatedStorage:FindFirstChild("PlayTestsClient")
	if old then
		old:Destroy()
	end
	local copy = (script.Parent :: any).PlayTestsClient:Clone()
	copy.Parent = ReplicatedStorage
	return "PlayTestsClient shared"
end

function PlayTests.results(): string
	local lines = { if running then "RUNNING" else "DONE" }
	for _, r in results do
		if r.seconds then
			local verdict = if r.status ~= "arrived" then "FAIL (" .. r.status .. ")" elseif r.target and r.seconds <= r.target then "PASS" else "FAIL"
			table.insert(lines, string.format("%s %s: %.2f s, walked %.1f studs (planned path %.1f) at %.1f studs/s (target %s s)", verdict, r.name, r.seconds, r.walked or 0, r.studs, (r.walked or 0) / math.max(r.seconds, 0.01), tostring(r.target)))
		else
			table.insert(lines, string.format("%s: %s", r.name, tostring(r.status)))
		end
	end
	return table.concat(lines, "\n")
end

return PlayTests
