--!strict
-- BiomeRevealPlayer (runtime ModuleScript, ReplicatedStorage.WorldReveal): plays the biome reveal on this client
-- (research/phase3/reveal_spec_v001.md; Max's decision 2026-12-02, "Reveal camera"). When a player's floor first
-- enters a biome, the camera dives down the pit to the bottom floor's raised look toward the biome's lead, pans across
-- it with the biome's name as a banner, and returns.
-- It needs only the data table that BiomeReveal.install writes (ReplicatedStorage.WorldReveal.BiomeRevealData), never
-- the generators. A preview for the world place: the game's port keeps the shot and moves the trigger, the control
-- lock and the banner's look into the game's own controllers (spec, "For the game").
-- Rules (vault: Cameras and Cutscenes; Motion Sensitivity and Camera Comfort; Input):
--   * no roll: yaw and pitch are eased separately and the frame is built level; a turn of more than params.cutTurn
--     degrees is a cut at the start (and back at the end), never a whip pan;
--   * the player's own floor and its texture are hidden only while the camera is under the floor, the own avatar while
--     the camera is under the floor or at the head;
--   * skippable after params.skipAfter seconds: tap, click, Space, Return, E or a gamepad face button (one
--     ContextActionService binding, sunk, so a skip does not also jump; typing in chat never skips), or the Skip button,
--     which shows in the safe area once a skip works;
--   * GuiService.ReducedMotionEnabled: one cut to the hold pose for params.hold seconds with the banner, then a cut back;
--   * every way out runs finish(), which clears the busy flag and unbinds first, then restores each piece under pcall;
--     a set-up error ends it at once; an independent watchdog (task.delay) ends it params.watchdog seconds past its
--     length even if frames stop.
-- v2 (2026-12-02): the static review's seven majors and minors m1, m2, m5, m6 fixed (see the spec's log).
-- Status: run in Studio 2026-12-02 (play solo: a full reveal, the cut path, a skip with Space, a death mid-reveal; all restore). Not run: reduced motion, touch, gamepad, phones.

local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

export type Params = {
	dive: number, -- seconds of the dive
	hold: number, -- seconds of the hold (and its pan)
	back: number, -- seconds of the return
	skipAfter: number, -- input before this many seconds does not skip (the held dig button)
	fade: number, -- seconds of the banner's fade in and out
	watchdog: number, -- seconds past the shot's length after which it is ended anyway
	cutTurn: number, -- degrees: a larger turn from the player's camera to the shot is a cut, not a pan
	floorMargin: number, -- studs: the floor hides once the camera is this far under its top
	headClear: number, -- studs: the own avatar hides while the camera is this close to the head
	bannerWidth: number, -- share of the screen's width (the centre 60% rule for phones)
	bannerHeight: number, -- share of the screen's height
	bannerTop: number, -- the banner's top, as a share of the screen's height
	skipText: string,
}

export type Entry = {
	index: number,
	name: string,
	ceilingY: number, -- the biome's ceiling (world Y): a character under it has entered the biome
	bottomY: number, -- the biome's bottom (world Y)
	axis: Vector3, -- a point on the pit's axis (world), for the dive's path
	holdFrom: CFrame, -- the pan's first frame (the hold pose, `pan` degrees east of the lead)
	holdMid: CFrame, -- the hold pose facing the lead
	holdTo: CFrame, -- the pan's last frame (`pan` degrees west of the lead)
	fieldOfView: number,
	plate: Color3,
	plateText: Color3,
}

local RevealPlayer = {}

local RENDER_NAME = "BiomeRevealCamera"
local SKIP_ACTION = "BiomeRevealSkip"
local SKIP_INPUTS = {
	Enum.KeyCode.Space, Enum.KeyCode.Return, Enum.KeyCode.E, Enum.KeyCode.ButtonA, Enum.KeyCode.ButtonB, Enum.KeyCode.ButtonX,
	Enum.KeyCode.ButtonY, Enum.KeyCode.ButtonR2, Enum.UserInputType.MouseButton1, Enum.UserInputType.Touch,
}
local player = Players.LocalPlayer
local active = false

local function smooth(a: number): number
	local x = math.clamp(a, 0, 1)
	return x * x * (3 - 2 * x)
end

local function yawPitch(look: Vector3): (number, number)
	return math.atan2(look.X, look.Z), math.asin(math.clamp(look.Y, -1, 1))
end

local function direction(yaw: number, pitch: number): Vector3
	local c = math.cos(pitch)
	return Vector3.new(c * math.sin(yaw), math.sin(pitch), c * math.cos(yaw))
end

-- The shortest signed turn from angle a to angle b (radians).
local function turn(a: number, b: number): number
	return (b - a + math.pi) % (2 * math.pi) - math.pi
end

-- A cubic Bezier from p0 to p3 with both inner points on the pit's axis: in toward the axis at the start's height, down
-- the axis, out to the end. Its height follows a smoothstep in t, so a linear t already eases the drop.
local function path(p0: Vector3, p3: Vector3, axis: Vector3, t: number): Vector3
	local p1 = Vector3.new(axis.X, p0.Y, axis.Z)
	local p2 = Vector3.new(axis.X, p3.Y, axis.Z)
	local u = 1 - t
	return p0 * (u * u * u) + p1 * (3 * u * u * t) + p2 * (3 * u * t * t) + p3 * (t * t * t)
end

-- A level frame at `position` looking along the eased yaw and pitch from (yaw0, pitch0) to (yaw1, pitch1).
local function level(position: Vector3, yaw0: number, pitch0: number, yaw1: number, pitch1: number, e: number): CFrame
	local yaw = yaw0 + turn(yaw0, yaw1) * e
	local pitch = pitch0 + (pitch1 - pitch0) * e
	return CFrame.lookAt(position, position + direction(yaw, pitch))
end

-- Parts and their decals and textures under `roots` (a part's own transparency does not hide its decals).
local function visuals(roots: { Instance }): { Instance }
	local list: { Instance } = {}
	for _, root in roots do
		if root:IsA("BasePart") or root:IsA("Decal") then
			table.insert(list, root)
		end
		for _, d in root:GetDescendants() do
			if d:IsA("BasePart") or d:IsA("Decal") then
				table.insert(list, d)
			end
		end
	end
	return list
end

local function setHidden(list: { Instance }, saved: { [Instance]: number }, hidden: boolean)
	for _, v in list do
		if v.Parent then
			if hidden then
				if saved[v] == nil then
					saved[v] = (v :: any).LocalTransparencyModifier
				end
				(v :: any).LocalTransparencyModifier = 1
			elseif saved[v] ~= nil then
				(v :: any).LocalTransparencyModifier = saved[v]
			end
		end
	end
end

-- The world Y of a part's top (its world bounding box), so a rotated cylinder counts too.
local function topOf(part: BasePart): number
	local cf, s = part.CFrame, part.Size
	return part.Position.Y + 0.5 * (math.abs(cf.XVector.Y) * s.X + math.abs(cf.YVector.Y) * s.Y + math.abs(cf.ZVector.Y) * s.Z)
end

local function reducedMotion(): boolean
	local ok, on = pcall(function()
		return (GuiService :: any).ReducedMotionEnabled
	end)
	return ok and on == true
end

local function banner(entry: Entry, params: Params): (ScreenGui, Frame, TextLabel)
	local gui = Instance.new("ScreenGui")
	gui.Name = "BiomeRevealBanner"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 50
	local plate = Instance.new("Frame")
	plate.AnchorPoint = Vector2.new(0.5, 0)
	plate.Position = UDim2.fromScale(0.5, params.bannerTop)
	plate.Size = UDim2.fromScale(params.bannerWidth, params.bannerHeight)
	plate.BackgroundColor3 = entry.plate
	plate.BackgroundTransparency = 1
	plate.BorderSizePixel = 0
	plate.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.18, 0)
	corner.Parent = plate
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(0.92, 0.8)
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, 0.5)
	label.Font = Enum.Font.GothamBlack
	label.Text = string.upper(entry.name)
	label.TextScaled = true
	label.TextColor3 = entry.plateText
	label.TextTransparency = 1
	label.Parent = plate
	return gui, plate, label
end

-- The Skip button in its own ScreenGui inside the device's safe area (notches, home indicators, TV overscan).
local function skipButton(entry: Entry, params: Params, onSkip: () -> ()): (ScreenGui, TextButton)
	local gui = Instance.new("ScreenGui")
	gui.Name = "BiomeRevealSkip"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 51
	gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	local skip = Instance.new("TextButton")
	skip.Name = "Skip"
	skip.AnchorPoint = Vector2.new(1, 1)
	skip.Position = UDim2.fromScale(0.97, 0.95)
	skip.Size = UDim2.fromScale(0.14, 0.08)
	skip.Font = Enum.Font.GothamBold
	skip.Text = params.skipText
	skip.TextScaled = true
	skip.TextColor3 = entry.plateText
	skip.BackgroundColor3 = entry.plate
	skip.BackgroundTransparency = 0.25
	skip.Visible = false -- shown once a skip works (params.skipAfter)
	skip.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.3, 0)
	corner.Parent = skip
	skip.Activated:Connect(onSkip)
	return gui, skip
end

function RevealPlayer.busy(): boolean
	return active
end

-- Plays the reveal of `entry`. `ownFloor` holds the player's own floor (parts or folders): hidden for this player while
-- the camera is under it. Returns true when the reveal started; it then runs on the render step and cleans up after
-- itself. Returns false when it could not start (no character, another reveal playing, or a set-up error).
function RevealPlayer.play(entry: Entry, params: Params, ownFloor: { Instance }): boolean
	if active then
		return false
	end
	local camera = Workspace.CurrentCamera
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	-- lihfolk-ignore: findfirstchild-chain (a type cast, not an index; head is nil-checked on the next line)
	local head = character and character:FindFirstChild("Head") :: BasePart?
	if not camera or not character or not humanoid or not head or humanoid.Health <= 0 then
		return false
	end
	local hum: Humanoid = humanoid :: Humanoid -- narrowed above; the closures below keep these types
	local headPart: BasePart = head :: BasePart
	local cam: Camera = camera :: Camera
	active = true
	local reduced = reducedMotion()
	local length = if reduced then params.hold else params.dive + params.hold + params.back
	local start = cam.CFrame
	local savedType, savedSubject, savedFov = cam.CameraType, cam.CameraSubject, cam.FieldOfView
	local savedWalk, savedJumpPower, savedJumpHeight = hum.WalkSpeed, hum.JumpPower, hum.JumpHeight
	local floorList = visuals(ownFloor)
	local floorSaved: { [Instance]: number } = {}
	local avatarList = visuals({ character })
	local avatarSaved: { [Instance]: number } = {}
	local floorTop = -math.huge
	for _, v in floorList do
		if v:IsA("BasePart") then
			floorTop = math.max(floorTop, topOf(v))
		end
	end
	local connections: { RBXScriptConnection } = {}
	local guis: { ScreenGui } = {}
	local began = os.clock()

	local finished = false
	local function finish()
		if finished then
			return
		end
		finished = true
		active = false
		pcall(function()
			RunService:UnbindFromRenderStep(RENDER_NAME)
		end)
		pcall(function()
			ContextActionService:UnbindAction(SKIP_ACTION)
		end)
		for _, c in connections do
			pcall(function()
				c:Disconnect()
			end)
		end
		pcall(setHidden, floorList, floorSaved, false)
		pcall(setHidden, avatarList, avatarSaved, false)
		pcall(function()
			if hum.Parent then
				hum.WalkSpeed, hum.JumpPower, hum.JumpHeight = savedWalk, savedJumpPower, savedJumpHeight
			end
		end)
		pcall(function()
			cam.FieldOfView = savedFov
			cam.CFrame = start
			cam.CameraType = if savedType == Enum.CameraType.Scriptable then Enum.CameraType.Custom else savedType
			cam.CameraSubject = if hum.Parent and hum.Health > 0 then hum else savedSubject
		end)
		for _, g in guis do
			pcall(function()
				g:Destroy()
			end)
		end
	end
	task.delay(length + params.watchdog, finish) -- the watchdog: ends it even if frames stop

	local ok, err = pcall(function()
		local function skip()
			if os.clock() - began >= params.skipAfter then
				finish()
			end
		end
		local bannerGui, plate, label = banner(entry, params)
		table.insert(guis, bannerGui)
		local skipGui, skipBtn = skipButton(entry, params, skip)
		table.insert(guis, skipGui)
		local playerGui = player:WaitForChild("PlayerGui")
		bannerGui.Parent = playerGui
		skipGui.Parent = playerGui
		local fadeInfo = TweenInfo.new(params.fade, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local bannerShown, bannerHidden, skipShown = false, false, false
		local function showBanner()
			TweenService:Create(plate, fadeInfo, { BackgroundTransparency = 0.1 }):Play()
			TweenService:Create(label, fadeInfo, { TextTransparency = 0 }):Play()
		end
		local function hideBanner()
			TweenService:Create(plate, fadeInfo, { BackgroundTransparency = 1 }):Play()
			TweenService:Create(label, fadeInfo, { TextTransparency = 1 }):Play()
		end

		-- the lock: no walking or jumping while the camera is away (the game's port uses its own lock state)
		hum.WalkSpeed, hum.JumpPower, hum.JumpHeight = 0, 0, 0
		table.insert(connections, hum.Died:Connect(finish))
		table.insert(connections, player.CharacterRemoving:Connect(finish))
		ContextActionService:BindActionAtPriority(SKIP_ACTION, function(_: string, state: Enum.UserInputState, _: InputObject): Enum.ContextActionResult
			if state == Enum.UserInputState.Begin then
				skip()
			end
			return Enum.ContextActionResult.Sink
		end, false, Enum.ContextActionPriority.High.Value + 1, table.unpack(SKIP_INPUTS))

		-- the shot's angles: a turn over cutTurn degrees is a cut at the start and back at the end
		local yawStart, pitchStart = yawPitch(start.LookVector)
		local yawFrom, pitchFrom = yawPitch(entry.holdFrom.LookVector)
		local yawTo, pitchTo = yawPitch(entry.holdTo.LookVector)
		local cut = math.abs(turn(yawStart, yawFrom)) > math.rad(params.cutTurn)
		local yawDive = if cut then yawFrom else yawStart -- the dive's first yaw (after the cut, if any)
		local yawBack = if cut then yawTo else yawStart -- the return's last yaw (then the cut back)
		local pitchDive = if cut then pitchFrom else pitchStart
		local pitchBack = if cut then pitchTo else pitchStart

		cam.CameraType = Enum.CameraType.Scriptable
		RunService:BindToRenderStep(RENDER_NAME, Enum.RenderPriority.Camera.Value + 1, function()
			local t = os.clock() - began
			if not skipShown and t >= params.skipAfter then
				skipShown = true
				skipBtn.Visible = true
			end
			local frame: CFrame
			local fov = entry.fieldOfView
			if reduced then
				if t >= length then
					finish()
					return
				end
				if not bannerShown then
					bannerShown = true
					showBanner()
				end
				frame = entry.holdMid
			elseif t < params.dive then
				local a = t / params.dive
				local e = smooth(a)
				frame = level(path(start.Position, entry.holdFrom.Position, entry.axis, a), yawDive, pitchDive, yawFrom, pitchFrom, e)
				fov = savedFov + (entry.fieldOfView - savedFov) * e
			elseif t < params.dive + params.hold then
				if not bannerShown then
					bannerShown = true
					showBanner()
				end
				local e = smooth((t - params.dive) / params.hold)
				frame = level(entry.holdFrom.Position:Lerp(entry.holdTo.Position, e), yawFrom, pitchFrom, yawTo, pitchTo, e)
				if not bannerHidden and t > params.dive + params.hold - params.fade then
					bannerHidden = true
					hideBanner()
				end
			elseif t < length then
				local a = (t - params.dive - params.hold) / params.back
				local e = smooth(a)
				frame = level(path(entry.holdTo.Position, start.Position, entry.axis, a), yawTo, pitchTo, yawBack, pitchBack, e)
				fov = entry.fieldOfView + (savedFov - entry.fieldOfView) * e
			else
				finish()
				return
			end
			local below = frame.Position.Y < floorTop - params.floorMargin
			setHidden(floorList, floorSaved, below)
			setHidden(avatarList, avatarSaved, below or (frame.Position - headPart.Position).Magnitude < params.headClear)
			cam.FieldOfView = fov
			cam.CFrame = frame
			cam.Focus = frame -- a scripted camera must set its own focus (lighting and streaming detail follow it)
		end)
	end)
	if not ok then
		warn("BiomeReveal: set-up failed, the camera is restored: " .. tostring(err))
		finish()
		return false
	end
	return true
end

return RevealPlayer
