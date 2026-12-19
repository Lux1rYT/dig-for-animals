--!strict
-- Dig for Animals: PlotView (client)
-- Install: StarterPlayerScripts/Client/Controllers/PlotView (ModuleScript)
--
-- Phase S2 (Max, 2026-12-05: "Build it now"): the animals standing on every plot, drawn by each client from the
-- server's pushes (Burrow.Changed, Burrow.Snapshot: plot, owner, rooms, list of { uid, a, m, s, t }). The server never
-- builds an animal; it only says who owns what. Everything here is looks.
--   * Models: the stud animals (ReplicatedStorage.StudAnimals, the animals chat's package, read-only): Variants.build
--     with the animal's size and mutation, at true size. An animal the package cannot build gets a plain block.
--   * Where they stand: Pure/PlotLayout from the plot's list alone (every client draws the same plot), in the plot's
--     frame (World.plotFrame). Expansions open with the plot's space (GameConfig.Plot.expansionAt).
--   * Cost limits (GameConfig.PlotView): other plots are only built within drawStuds of the camera; models are built
--     within buildBudgetMs a frame; animation in tiers by distance over size, at most animateMax at once, your own plot
--     first; on a touch screen at most lightsPerPlotPhone mutation lights per plot.
--   * The podium: a copy of the owner's best animal (rarity, then income), fitted to GameConfig.Plot.podium.fit.
--   * A caught animal walks from beside its owner to its place (GameConfig.Plot.walk), seen by everyone who has the plot
--     drawn. Only an animal caught in the last walk.newSeconds walks (one put out of the backpack just appears).
--   * The animals mill about (Max, 2026-12-05, GameConfig.Plot.wander): an animated one rests a few seconds, walks a
--     short way inside its spot or area (clear of the props), and now and then back to its place. Each client picks its
--     own paths: looks only.
-- Status: run in Studio 2026-12-05 (S2 play test in build/DigForAnimalsDev-World.rbxl, play solo): your plot drawn with the
-- right layout (spots, paddock, Expansion1, giants side-on and scaled), the podium copy, caught animals walking in from
-- beside you, and six full plots measured with the Studio hook (162 animals, 16,816 parts, 60 fps on the dev PC after
-- building). Not run: other players' real plots, a phone, the touch-only light cap.
-- The wander: run in Studio 2026-12-05 (play solo, 9 animals on your plot): 7 of 9 walked inside their spot squares at
-- 1.6 to 2.1 studs a second, no errors; the Cave Bear fills its spot, so it stays put. Not run: paddock, expansion and
-- giant wanderers, a phone, how the steps line up with each walk clip (Move) at this speed.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("LihFolk")
local GameShared = ReplicatedStorage:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local GameConfig = require(GameShared:WaitForChild("GameConfig")) :: any
local PlotLayout = require(GameShared:WaitForChild("Pure"):WaitForChild("PlotLayout"))
local World = require(script.Parent.World)
local HudController = require(script.Parent.HudController)

local P = GameConfig.Plot
local V = GameConfig.PlotView
local W = P.wander

local PlotView = {}

type Entry = {
	uid: string,
	a: string,
	m: string,
	s: string,
	t: number,
	model: Model?,
	failed: boolean?,
	w: number,
	d: number,
	longest: number,
	place: PlotLayout.Place?,
	scaled: number, -- the giant scale the model was built at (1 = true size)
	animator: any?,
	clip: string?,
	walk: { from: CFrame, to: CFrame, t0: number, seconds: number, roam: boolean? }?, -- roam: a wander, not the walk-in
	wantsWalk: boolean?,
	home: CFrame?, -- its place in the world (the layout's), where wandering starts and returns
	plotFrame: CFrame?, -- its plot's frame, for the wander's bounds
	rest: number?, -- os.clock() when it may wander next
	tier: number,
}

type PlotState = {
	index: number,
	userId: number,
	rooms: number,
	entries: { [string]: Entry },
	loaded: boolean, -- a list has arrived for this owner before (new uids after this may walk)
	dirty: boolean,
	drawn: boolean,
	podium: Model?,
	podiumKey: string?,
}

local player = Players.LocalPlayer
local plots: { [number]: PlotState } = {}
local folder: Folder
local SA: Instance? = nil
local Variants: any = nil
local Animator: any = nil
local dataCache: { [string]: any } = {}
local clipCache: { [string]: any } = {}
local rarityRank: { [string]: number } = {}
local touchOnly = false
local frameNo = 0
local planned: { Entry } = {} -- the animals animated this round, refreshed a few times a second
local rng = Random.new()
local spotCentres: { { number } }? = nil -- PlotLayout.spots, once

local function serverNow(): number
	return Workspace:GetServerTimeNow()
end

local function dataOf(species: string): any
	if dataCache[species] == nil then
		local module = SA and SA:FindFirstChild("Data") and (SA :: any).Data:FindFirstChild(species)
		local ok, data = pcall(function()
			return if module then require(module) else nil
		end)
		dataCache[species] = if ok and data then data else false
	end
	return dataCache[species] or nil
end

local function clipsOf(species: string): any
	if clipCache[species] == nil then
		local module = SA and SA:FindFirstChild("Clips") and (SA :: any).Clips:FindFirstChild(species)
		local ok, clips = pcall(function()
			return if module then require(module) else nil
		end)
		clipCache[species] = if ok and clips then clips else false
	end
	return clipCache[species] or nil
end

local function plotOf(index: number): PlotState
	local plot = plots[index]
	if not plot then
		plot = { index = index, userId = 0, rooms = 0, entries = {}, loaded = false, dirty = true, drawn = false }
		plots[index] = plot
	end
	return plot
end

local function dropModel(e: Entry)
	if e.model then
		e.model:Destroy()
	end
	e.model, e.animator, e.clip, e.walk, e.place = nil, nil, nil, nil, nil
	e.rest = nil
	e.scaled = 1
end

local function dropPodium(plot: PlotState)
	if plot.podium then
		plot.podium:Destroy()
	end
	plot.podium, plot.podiumKey = nil, nil
end

-- A plain block for an animal the package cannot build (an unknown id, a build error).
local function block(e: Entry): Model
	local model = Instance.new("Model")
	model.Name = e.a
	local part = Instance.new("Part")
	part.Name = "Root"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CastShadow = false
	part.Size = Vector3.new(3, 3, 3)
	part.CFrame = CFrame.new(0, 1.5, 0)
	part.Parent = model
	model.PrimaryPart = part
	return model
end

-- Builds the entry's model at the origin (not parented) and measures its footprint facing the pit.
local function build(e: Entry, scale: number?)
	local data = dataOf(e.a)
	local model: Model? = nil
	if data and Variants then
		local ok, built = pcall(Variants.build, data, CFrame.identity, e.uid, {
			size = e.s,
			mutation = e.m,
			scale = scale,
		})
		if ok and built then
			model = built
		else
			warn(`[PlotView] could not build {e.a} ({e.s}, {e.m}): {built}`)
		end
	end
	if not model then
		model = block(e)
		e.failed = true
	end
	local m = model :: Model
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
		end
	end
	if not scale then
		local size = m:GetExtentsSize()
		e.w, e.d, e.longest = size.X, size.Z, math.max(size.X, size.Y, size.Z)
	end
	e.model = m
end

local function ownerRoot(userId: number): BasePart?
	local owner = Players:GetPlayerByUserId(userId)
	local character = owner and owner.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

-- Where a caught animal starts its walk: on the ground beside its owner (nil: the owner is not in view).
local function walkStart(plot: PlotState, target: CFrame): CFrame?
	local root = ownerRoot(plot.userId)
	if not root then
		return nil
	end
	local side = root.CFrame.RightVector * 4
	local origin = root.Position + side
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { folder, root.Parent :: Instance }
	local hit = Workspace:Raycast(origin, Vector3.new(0, -12, 0), params)
	-- 2026-12-19: the props' unseen collision boxes (the world's SolidPass, attribute SolidPass) are not ground; a walk
	-- started on one floated over the prop. Look past them (a few at most stand under one point).
	for _ = 1, 4 do
		if not (hit and hit.Instance:GetAttribute("SolidPass") ~= nil) then
			break
		end
		params:AddToFilter(hit.Instance)
		hit = Workspace:Raycast(origin, Vector3.new(0, -12, 0), params)
	end
	local ground = if hit then hit.Position else origin - Vector3.new(0, 3, 0)
	local toward = Vector3.new(target.Position.X - ground.X, 0, target.Position.Z - ground.Z)
	if toward.Magnitude < 1 then
		return nil
	end
	return CFrame.lookAt(ground, ground + toward.Unit)
end

local function play(e: Entry, name: string)
	if not e.animator or e.clip == name then
		return
	end
	if e.animator.Clips and e.animator.Clips[name] then
		e.animator:Play(name, true, 0.2)
		e.clip = name
	end
end

local function ensureAnimator(e: Entry)
	if e.animator or e.failed or not e.model or not Animator then
		return
	end
	local data, clips = dataOf(e.a), clipsOf(e.a)
	if not data or not clips then
		e.failed = true
		return
	end
	local ok, anim = pcall(Animator.new, e.model, data, clips)
	if ok then
		e.animator = anim
		play(e, "Idle")
	else
		e.failed = true
	end
end

-- The owner's best animal for the podium: rarer first, then the bigger earner, then the oldest.
local function best(plot: PlotState): Entry?
	local pick: Entry? = nil
	local pickRank, pickIncome = -1, -1
	for _, e in plot.entries do
		local def = GameConfig.Animals[e.a]
		local rank = rarityRank[def and def.rarity or ""] or 0
		local income = HudController.Income(e.a, e.m, e.s)
		local better = rank > pickRank
			or (rank == pickRank and income > pickIncome)
			or (rank == pickRank and income == pickIncome and pick ~= nil and (e.t < pick.t or (e.t == pick.t and e.uid < pick.uid)))
		if not pick or better then
			pick, pickRank, pickIncome = e, rank, income
		end
	end
	return pick
end

local function placePodium(plot: PlotState, frame: CFrame)
	local top = best(plot)
	local key = if top then `{top.a}|{top.m}|{top.s}` else nil
	if key == plot.podiumKey and (plot.podium ~= nil) == (key ~= nil) then
		return
	end
	dropPodium(plot)
	if not top or not Variants then
		return
	end
	local model = World.plotModel(plot.index)
	local stand = model and model:FindFirstChild("PodiumTop", true)
	if not stand or not stand:IsA("BasePart") then
		return -- not streamed in yet: tried again on the next change
	end
	local data = dataOf(top.a)
	if not data then
		return
	end
	local ok, copy = pcall(Variants.build, data, CFrame.identity, "Podium", { size = top.s, mutation = top.m, fit = P.podium.fit })
	if not ok or not copy then
		return
	end
	for _, d in copy:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
		end
	end
	local at = stand.Position + Vector3.new(0, stand.Size.Y / 2, 0)
	copy:PivotTo(CFrame.lookAt(at, at + frame.LookVector))
	copy.Parent = folder
	plot.podium, plot.podiumKey = copy, key
end

-- Lights a mutation adds: on a touch screen keep at most lightsPerPlotPhone per plot.
local function capLights(plot: PlotState)
	if not touchOnly then
		return
	end
	local kept = 0
	for _, e in plot.entries do
		if e.model then
			for _, d in e.model:GetDescendants() do
				if d:IsA("PointLight") then
					kept += 1
					d.Enabled = kept <= V.lightsPerPlotPhone
				end
			end
		end
	end
end

local function targetOf(frame: CFrame, place: PlotLayout.Place): CFrame
	return frame * CFrame.new(place.x, 0, place.z) * CFrame.Angles(0, math.rad(place.yaw), 0)
end

-- Every model in a drawn plot is built: work out the places and put them there.
local function arrange(plot: PlotState)
	local frame = World.plotFrame(plot.index)
	if not frame then
		return
	end
	local list = {}
	for _, e in plot.entries do
		table.insert(list, { uid = e.uid, w = e.w, d = e.d, t = e.t })
	end
	local space = plot.rooms * GameConfig.Burrow.animalsPerRoom
	local places = PlotLayout.layout(list, PlotLayout.openFor(space, P), P)
	for uid, place in places do
		local e = plot.entries[uid]
		if e and e.model then
			if math.abs(place.scale - e.scaled) > 1e-3 then
				-- a giant shown smaller: built again at that scale (the clips' root motion follows the build's Scale)
				local base = (e.model:GetAttribute("Scale") :: number?) or 1
				local keepW, keepD, keepL = e.w, e.d, e.longest
				dropModel(e)
				build(e, base / math.max(e.scaled, 1e-3) * place.scale)
				e.w, e.d, e.longest = keepW, keepD, keepL
				e.scaled = place.scale
			end
			local model = e.model :: Model
			local target = targetOf(frame, place)
			-- its place has not moved and the model stands in the plot already: a wanderer is left where it is (a catch
			-- or a sale on the plot does not snap every animal home)
			local settled = e.home ~= nil and model.Parent == folder and (e.home.Position - target.Position).Magnitude < 0.05
			e.place = place
			e.home, e.plotFrame = target, frame
			if e.wantsWalk then
				e.wantsWalk = nil
				local from = walkStart(plot, target)
				if from then
					local distance = (target.Position - from.Position).Magnitude
					local seconds = math.min(distance / P.walk.speed, P.walk.maxSeconds)
					e.walk = { from = from, to = target, t0 = os.clock(), seconds = math.max(seconds, 0.5) }
					model:PivotTo(from)
				else
					model:PivotTo(target)
				end
			elseif not e.walk then
				if not settled then
					model:PivotTo(target)
				end
			elseif not (e.walk.roam and settled) then
				e.walk.to = target
			end
			if model.Parent ~= folder then
				model.Parent = folder
			end
		end
	end
	placePodium(plot, frame)
	capLights(plot)
end

-- A push for one plot: the owner and the animals standing on it.
local function apply(index: number, userId: number, rooms: number, list: { any }, fromSnapshot: boolean?)
	if type(index) ~= "number" or type(list) ~= "table" then
		return
	end
	local plot = plotOf(index)
	if plot.userId ~= userId then
		for _, e in plot.entries do
			dropModel(e)
		end
		plot.entries = {}
		plot.loaded = false
		dropPodium(plot)
	end
	plot.userId, plot.rooms = userId, if type(rooms) == "number" then rooms else 0
	local seen: { [string]: boolean } = {}
	local now = serverNow()
	for _, row in list do
		if type(row) == "table" and type(row.uid) == "string" and type(row.a) == "string" then
			seen[row.uid] = true
			local e = plot.entries[row.uid]
			if e and (e.a ~= row.a or e.m ~= row.m or e.s ~= row.s) then
				dropModel(e) -- the same animal changed (a mutation applied later): build it again
				plot.entries[row.uid] = nil
				e = nil
			end
			if not e then
				local fresh: Entry = {
					uid = row.uid,
					a = row.a,
					m = if type(row.m) == "string" then row.m else "None",
					s = if type(row.s) == "string" then row.s else "Normal",
					t = if type(row.t) == "number" then row.t else 0,
					w = 3,
					d = 3,
					longest = 3,
					scaled = 1,
					tier = 0,
				}
				fresh.wantsWalk = plot.loaded and not fromSnapshot and now - fresh.t <= P.walk.newSeconds
				plot.entries[row.uid] = fresh
			end
		end
	end
	for uid, e in plot.entries do
		if not seen[uid] then
			dropModel(e)
			plot.entries[uid] = nil
		end
	end
	plot.loaded = userId ~= 0
	plot.dirty = true
end

-- Which plots are drawn: your own always, the rest within drawStuds of the camera.
local function refreshDrawn()
	local camera = Workspace.CurrentCamera
	local at = if camera then camera.CFrame.Position else Vector3.zero
	local mine = player:GetAttribute("Plot")
	for index, plot in plots do
		local frame = World.plotFrame(index)
		local drawn = plot.userId ~= 0
			and frame ~= nil
			and (index == mine or (frame.Position - at).Magnitude <= V.drawStuds)
		if drawn ~= plot.drawn then
			plot.drawn = drawn
			if not drawn then
				for _, e in plot.entries do
					dropModel(e)
				end
				dropPodium(plot)
			end
			plot.dirty = true
		end
	end
end

-- Builds missing models within the frame's budget (your own plot first); arranges a plot once all of its are built.
local function buildStep()
	local deadline = os.clock() + V.buildBudgetMs / 1000
	local mine = player:GetAttribute("Plot")
	local order = {}
	for index, plot in plots do
		if plot.drawn and plot.dirty then
			table.insert(order, plot)
		end
	end
	table.sort(order, function(a, b)
		return (a.index == mine) and not (b.index == mine)
	end)
	for _, plot in order do
		local ready = true
		for _, e in plot.entries do
			if not e.model then
				if os.clock() > deadline then
					return
				end
				build(e)
				if not e.model then
					ready = false
				end
			end
		end
		if ready then
			plot.dirty = false
			arrange(plot)
		end
	end
end

-- The wander's bounds in the plot's frame (x1, x2, z1, z2) for an animal half studs across from its centre: its spot's
-- square, or its area (the paddock, an expansion, the giants' strip). nil: it stays put.
local function wanderBounds(place: PlotLayout.Place, half: number): (number?, number?, number?, number?)
	local r: { number }? = nil
	if place.area == "spot" then
		local s = P.spotFits / 2
		r = { place.x - s, place.x + s, place.z - s, place.z + s }
	elseif place.area == "paddock" then
		r = P.paddock
	elseif place.area == "giant" then
		r = if W.giants then P.giants else nil
	else
		local n = tonumber(string.match(place.area, "^expansion(%d+)$"))
		r = if n then P.expansions[n] else nil
	end
	if not r then
		return nil, nil, nil, nil
	end
	local x1, x2 = math.min(r[1] + half, place.x), math.max(r[2] - half, place.x)
	local z1, z2 = math.min(r[3] + half, place.z), math.max(r[4] - half, place.z)
	return x1, x2, z1, z2
end

-- A point the animal may not stand on: a plot prop (P.blockers: x, z, width, depth) or, for an animal outside the
-- spots, one of the 12 spot squares.
local function blocked(x: number, z: number, half: number, area: string): boolean
	for _, b in P.blockers do
		if math.abs(x - b[1]) < b[3] / 2 + half and math.abs(z - b[2]) < b[4] / 2 + half then
			return true
		end
	end
	if area ~= "spot" then
		local centres = spotCentres or PlotLayout.spots(P)
		spotCentres = centres
		local s = P.spotFits / 2
		for _, c in centres do
			if math.abs(x - c[1]) < s + half and math.abs(z - c[2]) < s + half then
				return true
			end
		end
	end
	return false
end

-- Starts a wander: a short walk inside its bounds, or back to its place (W.homeChance). A point that is blocked or too
-- close is skipped; it tries again after the next rest.
local function roam(e: Entry, model: Model, clock: number)
	e.rest = clock + rng:NextNumber(W.pauseSeconds[1], W.pauseSeconds[2])
	local place, home, frame = e.place, e.home, e.plotFrame
	if not place or not home or not frame then
		return
	end
	local half = math.max(e.w, e.d) * place.scale / 2 + P.gap
	local x1, x2, z1, z2 = wanderBounds(place, half)
	if not x1 or not x2 or not z1 or not z2 then
		return
	end
	local pivot = model:GetPivot()
	local here = frame:PointToObjectSpace(pivot.Position)
	local goHome = rng:NextNumber() < W.homeChance
	local tx, tz = place.x, place.z
	if not goHome then
		local angle = rng:NextNumber() * 2 * math.pi
		local radius = rng:NextNumber(W.minStep, W.radius)
		tx = math.clamp(place.x + math.cos(angle) * radius, x1, x2)
		tz = math.clamp(place.z + math.sin(angle) * radius, z1, z2)
		if blocked(tx, tz, half, place.area) then
			return
		end
	end
	local distance = Vector2.new(tx - here.X, tz - here.Z).Magnitude
	if distance < W.minStep then
		return
	end
	local speed = math.clamp(W.stride * e.longest * place.scale, W.speedMin, W.speedMax)
	local to: CFrame
	if goHome then
		to = home
	else
		local at = (frame * CFrame.new(tx, 0, tz)).Position
		local flat = Vector3.new(at.X - pivot.Position.X, 0, at.Z - pivot.Position.Z)
		to = CFrame.lookAt(at, at + flat.Unit)
	end
	e.walk = { from = pivot, to = to, t0 = clock, seconds = distance / speed, roam = true }
end

-- Which animals animate, and how often: your own plot and walkers first, then by distance over size.
local function plan()
	local camera = Workspace.CurrentCamera
	local at = if camera then camera.CFrame.Position else Vector3.zero
	local mine = player:GetAttribute("Plot")
	local rows = {}
	for index, plot in plots do
		if plot.drawn then
			for _, e in plot.entries do
				if e.model and e.model.Parent then
					local ratio = (e.model:GetPivot().Position - at).Magnitude / math.max(e.longest, 3)
					local tier = 0
					local walkIn = e.walk ~= nil and not e.walk.roam
					if walkIn or index == mine then
						tier = 1
					elseif ratio < V.tiers[1] then
						tier = 1
					elseif ratio < V.tiers[2] then
						tier = 2
					elseif ratio < V.tiers[3] then
						tier = 4
					end
					e.tier = tier
					if tier > 0 then
						table.insert(rows, { e = e, key = (if walkIn then 0 elseif index == mine then 1 else 2) * 1e6 + ratio })
					end
				end
			end
		end
	end
	table.sort(rows, function(a, b)
		return a.key < b.key
	end)
	planned = {}
	for i = 1, math.min(#rows, V.animateMax) do
		table.insert(planned, rows[i].e)
	end
end

local function step(dt: number)
	frameNo += 1
	local clock = os.clock()
	for _, e in planned do
		local model = e.model
		if model and model.Parent then
			local walk = e.walk
			if walk then
				local alpha = math.clamp((clock - walk.t0) / walk.seconds, 0, 1)
				local pos = walk.from.Position:Lerp(walk.to.Position, alpha)
				local toward = Vector3.new(walk.to.Position.X - pos.X, 0, walk.to.Position.Z - pos.Z)
				if alpha >= 1 or toward.Magnitude < 0.5 then
					model:PivotTo(walk.to)
					e.walk = nil
					play(e, "Idle")
					e.rest = clock + rng:NextNumber(W.pauseSeconds[1], W.pauseSeconds[2])
				else
					model:PivotTo(CFrame.lookAt(pos, pos + toward.Unit))
					ensureAnimator(e)
					play(e, "Move")
				end
			elseif W and W.enabled and e.home then
				if not e.rest then
					e.rest = clock + rng:NextNumber(W.pauseSeconds[1], W.pauseSeconds[2])
				elseif clock >= e.rest then
					roam(e, model, clock)
				end
			end
			if e.tier > 0 and frameNo % e.tier == 0 then
				ensureAnimator(e)
				if e.animator then
					local ok = pcall(e.animator.Step, e.animator, dt * e.tier)
					if not ok then
						e.animator = nil
						e.failed = true
					end
				end
				if Variants and model:GetAttribute("Animated") == true then
					pcall(Variants.update, model, clock)
				end
			end
		end
	end
end

-- Test hook (Studio): how much the plots cost on this client now.
function PlotView.Stats(): { [string]: number }
	local models, parts, animated, lights = 0, 0, 0, 0
	for _, plot in plots do
		for _, e in plot.entries do
			if e.model and e.model.Parent then
				models += 1
				for _, d in e.model:GetDescendants() do
					if d:IsA("BasePart") then
						parts += 1
					elseif d:IsA("PointLight") and d.Enabled then
						lights += 1
					end
				end
			end
		end
		if plot.podium then
			for _, d in plot.podium:GetDescendants() do
				if d:IsA("BasePart") then
					parts += 1
				end
			end
		end
	end
	animated = #planned
	return { models = models, parts = parts, animated = animated, lights = lights }
end

-- Test hook (Studio): draws a made-up list on a plot nobody owns, to measure a full server alone.
function PlotView.Fake(index: number, list: { any }, rooms: number)
	apply(index, -index, rooms, list, true)
end

function PlotView.Start()
	folder = Instance.new("Folder")
	folder.Name = "PlotAnimals"
	folder.Parent = Workspace
	for i, rarity in GameConfig.RarityOrder do
		rarityRank[rarity] = i
	end
	touchOnly = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
	SA = ReplicatedStorage:WaitForChild("StudAnimals", 10)
	if SA then
		local okV, v = pcall(require, (SA :: any).Variants)
		local okA, a = pcall(require, (SA :: any).ModelAnimator)
		Variants = if okV then v else nil
		Animator = if okA then a else nil
	end
	if not Variants then
		warn("[PlotView] ReplicatedStorage.StudAnimals is missing or broken: plots show plain blocks")
	end
	Net.On("Burrow.Changed", function(index: number, userId: number, rooms: number, list: { any })
		apply(index, userId, rooms, list, false)
	end)
	task.spawn(function()
		local result = Net.Request("Burrow.Snapshot")
		if result.ok and type(result.data) == "table" then
			for _, row in result.data do
				if type(row) == "table" and type(row.plot) == "number" then
					apply(row.plot, row.userId, row.rooms, row.animals, true)
				end
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(leaving: Player)
		for index, plot in plots do
			if plot.userId == leaving.UserId then
				apply(index, 0, 0, {}, true)
			end
		end
	end)
	local lastDrawn, lastPlan = 0, 0
	RunService.Heartbeat:Connect(function(dt: number)
		local now = os.clock()
		if now - lastDrawn >= 0.5 then
			lastDrawn = now
			refreshDrawn()
		end
		buildStep()
		if now - lastPlan >= 0.25 then
			lastPlan = now
			plan()
		end
		step(dt)
	end)
	-- Studio only: the test hooks reachable from a command bar or a test tool (a required copy has its own empty state)
	if RunService:IsStudio() then
		local hook = Instance.new("BindableFunction")
		hook.Name = "PlotViewTest"
		hook.OnInvoke = function(action: string, ...: any): any
			if action == "Stats" then
				return PlotView.Stats()
			elseif action == "Fake" then
				PlotView.Fake(...)
				return true
			end
			return nil
		end
		hook.Parent = Players.LocalPlayer
	end
end

return PlotView
