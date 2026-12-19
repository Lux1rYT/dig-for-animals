--!strict
-- Dig for Animals: FenceController
-- Install: StarterPlayerScripts/Client/Controllers/FenceController (ModuleScript)
--
-- Fence levels (Max, 2026-12-18, for the launch of Dec 20): when a plot's owner buys a fence level, the server puts the
-- new fence up (PlotService: the plot's FenceLevel child, its FenceUpgradedAt attribute). Here every client near that
-- plot builds it in: the pieces start hidden just below their place and pop up in turn, from the gate outwards, over
-- GameConfig.Plot.fences.popSeconds; then a short white flash on the whole fence and a thump. Only this client's view
-- changes (local CFrame and LocalTransparencyModifier), and every piece ends exactly where the server put it.
-- Two looks (GameConfig.Plot.fences.animation): "build" hands the plot to FenceBuild (the fence animation chat's
-- build-in, 4.4 s, numbers in GameConfig.Plot.fences.build); "pop" is the plain pop-in below. Game code owns the
-- trigger (the server's FenceUpgradedAt stamp, this one listener, the FRESH and NEAR guards); the animation chat owns
-- FenceBuild's look. If FenceBuild fails to start, the plain pop-in plays instead; a watchdog stops a build that is
-- still running after its own length, so no piece can stay hidden or sunk on this client.
-- The gate is passed as a point (the plot's gate parts are loose in the plot), so it is never moved here.
-- Status: reviewed, not run in the game (FenceBuild was run in the animation chat's test copy on stand-in fences).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local GameConfig = require(ReplicatedStorage:WaitForChild("Game"):WaitForChild("GameConfig")) :: any
local World = require(script.Parent:WaitForChild("World"))
local Sfx = require(script.Parent:WaitForChild("Sfx"))
local FxKit = require(script.Parent:WaitForChild("FxKit"))
local FenceBuild = require(script.Parent:WaitForChild("FenceBuild"))

local FenceController = {}

local FRESH = 3 -- seconds: an upgrade older than this when it reaches us (a plot streaming in late) is not played
local NEAR = 250 -- studs: farther plots just swap
local DROP = 1.5 -- studs below its place where a piece starts, plus its own height
local WAIT = 1.5 -- seconds: the longest wait for the new fence's parts to reach this client (streaming)

local watched: { [number]: boolean } = {}
local playing: { [Model]: boolean } = {}
local handles: { [number]: FenceBuild.Handle } = {} -- the build running on each plot

-- The middle of the plot's gate: its visible parts named Gate* or placed from the gate template (PropSwap's Prop
-- attribute), else the hub build's GateArch, else the paddock's front edge.
local function gateOf(model: Model, frame: CFrame): Vector3
	local sum, n = Vector3.zero, 0
	for _, d in model:GetChildren() do
		if d:IsA("BasePart") and d.Transparency < 1 and (string.sub(d.Name, 1, 4) == "Gate" or d:GetAttribute("Prop") == "FenceGate") then
			sum += d.Position
			n += 1
		end
	end
	if n > 0 then
		return sum / n
	end
	local arch = model:FindFirstChild("GateArch", true)
	if arch and arch:IsA("BasePart") then
		return arch.Position
	end
	local P = GameConfig.Plot
	return (frame * CFrame.new(0, 0, P.paddock[3])).Position -- the paddock's front edge
end

local function thump(index: number)
	local owner = World.owner(index)
	Sfx.play("HomeThump", if owner == Players.LocalPlayer then 1 else 0.5)
end

-- FenceBuild's build-in. Returns false when it could not start (the caller plays the plain pop-in).
local function build(index: number, model: Model, fence: Model, frame: CFrame): boolean
	local F = GameConfig.Plot.fences
	local ok, handle = pcall(FenceBuild.play, {
		fence = fence,
		frame = frame,
		gate = gateOf(model, frame),
		level = model:GetAttribute("FenceLevel"),
		fx = FxKit,
		config = F.build,
		onHit = function()
			thump(index)
		end,
		onDone = function()
			playing[fence] = nil
		end,
	})
	if not ok then
		warn("[FenceController] FenceBuild did not start: " .. tostring(handle))
		return false
	end
	handles[index] = handle
	-- the watchdog: a build still running after its own length (a frame that errored) is stopped, which puts every
	-- piece home and visible
	task.delay((F.build.done or 4.4) + 1, function()
		if handles[index] == handle and not handle.done() then
			pcall(handle.stop)
		end
		if handles[index] == handle then
			handles[index] = nil
		end
	end)
	return true
end

local function play(index: number, model: Model)
	local fence = model:WaitForChild("FenceLevel", 2)
	if not fence or not fence:IsA("Model") or playing[fence] then
		return
	end
	-- the fence's parts can reach this client a moment after the stamp (streaming, 2026-12-18): wait until all of them
	-- are here (PlotService puts their count on the fence as Parts), so the build-in sees every piece
	local want = fence:GetAttribute("Parts")
	if type(want) == "number" then
		local deadline = os.clock() + WAIT
		while fence.Parent and os.clock() < deadline do
			local have = 0
			for _, d in fence:GetDescendants() do
				if d:IsA("BasePart") then
					have += 1
				end
			end
			if have >= want then
				break
			end
			task.wait()
		end
		if not fence.Parent or playing[fence] then
			return
		end
	end
	local frame = World.plotFrame(index)
	local camera = Workspace.CurrentCamera
	if not frame or not camera or (camera.CFrame.Position - frame.Position).Magnitude > NEAR then
		return
	end
	-- a build still running on this plot (two buys within its length) ends first: its pieces and the gate go home
	local running = handles[index]
	if running then
		handles[index] = nil
		pcall(running.stop)
	end
	playing[fence] = true
	if GameConfig.Plot.fences.animation == "build" and build(index, model, fence, frame) then
		return
	end
	local total = math.max(0.2, GameConfig.Plot.fences.popSeconds or 0.8)
	local gate = gateOf(model, frame)
	local parts: { { part: BasePart, at: CFrame, dist: number } } = {}
	local far = 1
	for _, d in fence:GetDescendants() do
		if d:IsA("BasePart") then
			local dist = (d.Position - gate).Magnitude
			far = math.max(far, dist)
			table.insert(parts, { part = d, at = d.CFrame, dist = dist })
		end
	end
	for _, p in parts do
		p.part.LocalTransparencyModifier = 1
		p.part.CFrame = p.at - Vector3.new(0, DROP + p.part.Size.Y, 0)
	end
	local rise = total * 0.3
	local info = TweenInfo.new(rise, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	for _, p in parts do
		task.delay((p.dist / far) * (total - rise), function()
			if p.part.Parent then
				p.part.LocalTransparencyModifier = 0
				TweenService:Create(p.part, info, { CFrame = p.at }):Play()
			end
		end)
	end
	task.delay(total + 0.05, function()
		for _, p in parts do
			if p.part.Parent then
				p.part.CFrame = p.at -- exactly where the server put it
				p.part.LocalTransparencyModifier = 0
			end
		end
		playing[fence] = nil
		if not fence.Parent then
			return
		end
		local flash = Instance.new("Highlight")
		flash.FillColor = Color3.new(1, 1, 1)
		flash.OutlineColor = Color3.new(1, 1, 1)
		flash.FillTransparency = 0.2
		flash.OutlineTransparency = 0
		flash.DepthMode = Enum.HighlightDepthMode.Occluded
		flash.Parent = fence
		TweenService:Create(flash, TweenInfo.new(0.35), { FillTransparency = 1, OutlineTransparency = 1 }):Play()
		task.delay(0.4, function()
			flash:Destroy()
		end)
		thump(index)
	end)
end

local function watch(index: number, model: Model)
	if watched[index] then
		return
	end
	watched[index] = true
	model:GetAttributeChangedSignal("FenceUpgradedAt"):Connect(function()
		local at = model:GetAttribute("FenceUpgradedAt")
		if type(at) == "number" and Workspace:GetServerTimeNow() - at <= FRESH then
			task.spawn(play, index, model)
		end
	end)
	model.AncestryChanged:Connect(function()
		if not model:IsDescendantOf(Workspace) then
			watched[index] = nil -- streamed out: watched again when it is back
		end
	end)
end

function FenceController.Start()
	task.spawn(function()
		-- plots stream in and out: look for unwatched ones now and then (cheap: one FindFirstChild chain per plot)
		while true do
			for index = 1, World.plotCount() do
				if not watched[index] then
					local model = World.plotModel(index)
					if model then
						watch(index, model)
					end
				end
			end
			task.wait(2)
		end
	end)
end

return FenceController
