-- Dig for Animals: fence build preview (a TEST BENCH, never shipped)
-- Plays FenceBuild on Part stand-ins of fence level 1 -> 2 (FencePreviewData, from fences.py) in a COPY of
-- build/vfx-ref/VFX_RefTest.rbxl, at x 200 (away from the stage's dummy), from a player's camera in front of the gate.
-- Pack this folder (oneshot-vfx scripts/pack_sources.py <this folder> fence_anim), then in execute_luau (Edit):
--   local pack = game:GetObjects("rbxasset://oneshot_vfx/fence_anim.rbxmx")[1]
--   return loadstring(pack:FindFirstChild("preview.luau").Source)()
-- Workspace attributes, read BEFORE the reset (the reset clears them):
--   FxStills = "1.435,2.705,2.965,3.155,3.405,3.905"  the clock freezes at each; resume with FxKit.setTimeScale(0.25)
--   FxSlow = 0.1     motion-sheet mode: the whole run at that speed with a clock label, returns at once
--   FxEnd = 4.3      the slow run freezes here
--   FxLevel = 2      whose colours (2..6); the stand-in pieces stay level 2
-- The layout is gen/PropSwap.fence's (template frame: the gate at the origin, the paddock behind it at +Z).

local OPT_STILLS = workspace:GetAttribute("FxStills")
local OPT_SLOW = workspace:GetAttribute("FxSlow")
local OPT_END = workspace:GetAttribute("FxEnd")
local OPT_LEVEL = workspace:GetAttribute("FxLevel")

local RunService = game:GetService("RunService")
local FxKit = require(game.ReplicatedStorage.Game.FxKit)
-- RESET (the same block starts every effect file): put the stage back and take a new run token
local stageKit = game:GetService("ServerStorage"):FindFirstChild("StageKit")
if stageKit then
	require(stageKit:Clone()).reset()
else
	local oldFolder = workspace:FindFirstChild("FxKit")
	if oldFolder then
		oldFolder:Destroy()
	end
	pcall(function()
		RunService:UnbindFromRenderStep("FxHold")
	end)
	FxKit.setTimeScale(1)
	local token = workspace:GetAttribute("FxRun")
	local valid = type(token) == "number" and token == token and token >= 0 and token < 2 ^ 31 and token % 1 == 0
	workspace:SetAttribute("FxRun", if valid then token + 1 else 1)
end
local run = workspace:GetAttribute("FxRun")
local function alive()
	return workspace:GetAttribute("FxRun") == run
end
local function animate(step)
	FxKit.animate(function(dt)
		return alive() and step(dt)
	end)
end

-- the modules under test, from the same pack
local pack = game:GetObjects("rbxasset://oneshot_vfx/fence_anim.rbxmx")[1]
local function load(name)
	local file = pack:FindFirstChild(name)
	assert(file, "the pack has no " .. name .. ": run pack_sources.py again")
	local fn, err = loadstring(file.Source)
	assert(fn, err)
	return fn()
end
local FenceBuild = load("FenceBuild.luau")
local Config = load("FenceBuildConfig.luau")
local Data = load("FencePreviewData.luau")
-- our ring drawings: the place's VfxTextures copy may be older than the game's; fall back to the uploaded ids
-- (the test place's FxKit predates FxKit.hasTexture: read its VfxTextures directly)
local RAW = { ringShock = "rbxassetid://103987539983822", ringGlow = "rbxassetid://135999819482840" }
local Textures = require(game.ReplicatedStorage.Game.VfxTextures)
local missing = {}
for key, name in Config.textures do
	if Textures[name] == nil then
		if RAW[name] then
			Config.textures[key] = RAW[name]
		end
		table.insert(missing, name)
	end
end

-- the stage: a grass ground with its top at y 0.5, the old fence (level 1), the plot's gate, the new fence (level 2)
local O = Vector3.new(200, 0.5, 0)
local CF0 = CFrame.new(O)
local oldScene = workspace:FindFirstChild("FencePreview")
if oldScene then
	oldScene:Destroy()
end
local scene = Instance.new("Model")
scene.Name = "FencePreview"
scene.Parent = workspace
local ground = Instance.new("Part")
ground.Name = "Ground"
ground.Anchored = true
ground.Size = Vector3.new(300, 4, 300)
ground.CFrame = CF0 * CFrame.new(0, -2, 24)
ground.Color = Color3.fromRGB(104, 178, 76)
ground.Material = Enum.Material.SmoothPlastic
ground.TopSurface = Enum.SurfaceType.Smooth
ground.Parent = scene

local function piece(name, cf, parent)
	local m = Instance.new("Model")
	m.Name = name
	for _, b in Data.pieces[name] do
		local lo, hi = Vector3.new(b[1], b[2], b[3]), Vector3.new(b[4], b[5], b[6])
		local col = Data.palette[b[7]]
		local p = Instance.new("Part")
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Size = hi - lo
		p.CFrame = cf * CFrame.new((lo + hi) / 2)
		p.Color = Color3.fromRGB(col[1], col[2], col[3])
		p.Material = if col[4] == "neon" then Enum.Material.Neon else Enum.Material.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = m
	end
	m.WorldPivot = cf
	m.Parent = parent
	return m
end

local function fenceOf(level)
	local m = Instance.new("Model")
	m.Name = "Level" .. level
	local W, D, EVERY = 64, 48, 8
	local postName, bayName = ("Fence%dPost"):format(level), ("Fence%dBay"):format(level)
	local function post(x, z)
		piece(postName, CF0 * CFrame.new(x, 0, z), m)
	end
	local function bay(x, z, turned)
		piece(bayName, CF0 * CFrame.new(x, 0, z) * (if turned then CFrame.Angles(0, math.rad(90), 0) else CFrame.identity), m)
	end
	for k = 0, W / EVERY do
		post(-W / 2 + k * EVERY, D)
	end
	for k = 1, W / EVERY do
		bay(-W / 2 + (k - 0.5) * EVERY, D, false)
	end
	for _, s in { -1, 1 } do
		for k = 0, D / EVERY - 1 do
			post(s * W / 2, k * EVERY)
		end
		for k = 1, D / EVERY do
			bay(s * W / 2, (k - 0.5) * EVERY, true)
		end
		for _, x in { 24, 16 } do
			post(s * x, 0)
		end
		for _, x in { 28, 20, 12 } do
			bay(s * x, 0, false)
		end
	end
	m.WorldPivot = CF0
	m.Parent = scene
	return m
end
local oldFence = fenceOf(1)
local gate = piece("Fence1Gate", CF0, scene)
local newFence = fenceOf(2)
local frame = CF0 * CFrame.new(0, 0, 24) -- the paddock's middle on the ground, -Z toward the gate
-- as in the game: the Level model's pivot is the plot frame, and the plot carries FenceLevel (play() reads both)
newFence.WorldPivot = frame
scene:SetAttribute("FenceLevel", OPT_LEVEL or 2)

-- the player's camera: in front of the gate, 55 studs out and 25 up, looking at the plot's middle
local cam = workspace.CurrentCamera
cam.FieldOfView = 70
local camCF = CFrame.lookAt(O + Vector3.new(0, 25, -55), O + Vector3.new(0, 4, 24))
RunService:BindToRenderStep("FxHold", Enum.RenderPriority.Camera.Value + 1, function()
	cam.CFrame = camCF
	cam.Focus = camCF * CFrame.new(0, 0, -60)
end)

local handle = FenceBuild.play({
	plot = scene,
	fence = newFence,
	gate = gate,
	old = oldFence,
	fx = FxKit,
	config = Config,
	alive = alive,
})

local clockLabel
if OPT_SLOW then
	local board = FxKit.make("BillboardGui", { Size = UDim2.fromOffset(120, 40), AlwaysOnTop = true }, FxKit.anchor(CF0 * CFrame.new(-44, 16, 0), FxKit.Folder()))
	board.Adornee = board.Parent
	clockLabel = FxKit.make("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.3, TextColor3 = Color3.new(1, 1, 1), TextScaled = true, Font = Enum.Font.Code, Text = "0.00" }, board)
end

local STILLS = {}
if type(OPT_STILLS) == "string" then
	for s in string.gmatch(OPT_STILLS, "[^,]+") do
		table.insert(STILLS, tonumber(s))
	end
end
local nextStill, t = 1, 0
animate(function(dt)
	t += dt
	if clockLabel then
		clockLabel.Text = string.format("%.2f", t)
	end
	if OPT_SLOW and t >= (OPT_END or 4.3) then
		FxKit.setTimeScale(0)
		return false
	end
	local target = STILLS[nextStill]
	if target and t >= target then
		nextStill += 1
		FxKit.setTimeScale(0)
	end
	return not handle.done() and (OPT_SLOW ~= nil or nextStill <= #STILLS)
end)

if OPT_SLOW then
	FxKit.setTimeScale(OPT_SLOW)
	return ("slow run started at %g; missing textures: %s"):format(OPT_SLOW, table.concat(missing, ","))
end
if #STILLS == 0 then
	return ("run started; missing textures: %s"):format(table.concat(missing, ","))
end
FxKit.setTimeScale(0.25)
while FxKit.timeScale() > 0 and alive() do
	task.wait()
end
task.wait(0.1)
return ("frozen at %.3f; missing textures: %s"):format(t, table.concat(missing, ","))
