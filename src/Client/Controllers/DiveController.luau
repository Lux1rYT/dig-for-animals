--!strict
-- Dig for Animals: DiveController (client, greybox)
-- Install: StarterPlayerScripts/Client/Controllers/DiveController (ModuleScript)
--
-- The dive on the client. It sends intent and shows the server's answer; it
-- decides nothing.
--   Idle --press at the dig site--> Diving --lantern / full cage / rope--> Ascending --> Idle
--   * One input for everything: the big button, left mouse, E, or gamepad X/R2.
--     HOLD to dig (one message per swing at the design rate; the server's
--     rate limit is the real cap). When the server stops the digger at a den
--     (the Gate attribute), the same button coaxes: press to start the ring,
--     press again when the ring reaches the snack.
--   * The ring is drawn here and the tap time is reported to the server, which
--     judges it. A miss is not the end: the den can be coaxed again.
--   * The dive camera looks at the shaft from in front of the cliff, side-on,
--     so the coloured layers and the dens below are in view while digging.
--   * Decision Q18: the layer picker offers the layers Dig Power has opened
--     (the OpenLayer attribute, worked out by the server). A dive into a deeper
--     layer starts with a free winch ride down (state Riding); the dive ends
--     at the floor of the deepest open layer with "Too hard! Train ...".
--     Hints point new players at the boulder until a few layers are open.
--   * At your own boulder: hold for Smash.holdToStartSeconds to start
--     auto-smash (SmashController; the server smashes); one press of the
--     button, E, X or R2 stops it, and a click in the world never does.
--     Digging stays hold-to-repeat (Q15).
-- Status: run in Studio (Phases 1-3; on screen 2026-11-26 with real keys and clicks: the picker's default target and closed-layer note, the ride, dens, the coax ring, catches and misses, every dive end including Limit, the recharge countdown, boulder hold and stop, and the train hint via a local OpenLayer fake). Not seen: "<" and a dive into a shallower layer, the first-dive picker rule, the "Dive into" hint after real training, a real KEEP GOING press, death mid-dive, touch and gamepad.
-- Fixes of 2026-11-26, run in Studio that evening (desktop): one dive banner ("Diving to Hidden Lake  -  using your Carrot"), the refusal prompt held 2.0 s through income ticks ("Catch your breath first." after a lantern-out end, and the Held refusal), the exit camera angle (12.6, 6.6, -8.4 from the character, seen), the coax "now" cue (logged switching at the window's start; its look not captured), the dive-end count ("Burrow full! 3 animals did not fit"). Not seen: touch, phones.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("LihFolk")
local GameShared = ReplicatedStorage:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local Feedback = require(Shared:WaitForChild("Feedback"))
local GameConfig = require(GameShared:WaitForChild("GameConfig")) :: any
local CoaxMath = require(GameShared:WaitForChild("Pure"):WaitForChild("CoaxMath"))
local Ui = require(script.Parent.Ui)
local World = require(script.Parent.World)
local HudController = require(script.Parent.HudController)
local ShaftController = require(script.Parent.ShaftController)
local BurrowController = require(script.Parent.BurrowController)
local SmashController = require(script.Parent.SmashController)
local Juice = require(script.Parent.Juice)
local Sfx = require(script.Parent.Sfx)
local AnimalModels = require(script.Parent.AnimalModels)
local ArtConfig = require(GameShared:WaitForChild("ArtConfig")) :: any
local ShovelController = require(script.Parent.ShovelController)

local SWING = 1 / GameConfig.Dig.swingsPerSecond
local CAM = ArtConfig.Camera
local H = ArtConfig.Hints
local MESSAGES: { [string]: string } = {
	TooFar = "Stand on your dig site to start a dive.",
	Busy = "Catch your breath first.",
	NotHere = "Dig down to the den first.",
	CageFull = "Your cage is full.",
	Held = "Choose which animal to keep first.", -- the server refuses a dive while the burrow-full panel waits
}
local END_TEXT: { [string]: string } = {
	Lantern = "The lantern is out - up you go!",
	CageFull = "Cage full - up you go!",
	Surface = "Up you go!",
	Floor = "You reached the bottom of the world!",
	-- Limit: "Too hard! Train at your boulder to open <next layer>." (built in onEnded)
}

type Ring = { index: number, startedAt: number, durationMs: number, windowMs: number, lateMs: number, done: boolean }

local DiveController = {}

local player = Players.LocalPlayer
local zoomMin, zoomMax = player.CameraMinZoomDistance, player.CameraMaxZoomDistance
local zoomPending = false
local state = "Idle" -- Idle | Starting | Diving | Ring | Ascending
local charging: number? = nil -- os.clock() when a hold to start auto-smash began at the boulder
local halo: Frame -- grows behind the action button while charging
local haloScale: UIScale
local actionMain: TextLabel -- the button's big word at the boulder (SMASH / STOP / KEEP GOING)
local actionSub: TextLabel -- its small line (HOLD E / AUTO)
local diveSeconds = GameConfig.Lanterns[1].seconds -- this dive's lantern, from the server
local chosenTarget: number? = nil -- nil = follow the deepest open layer
local hint: string? = nil -- "train" (go to the boulder) or "dive" (a layer just opened); nil = none
local flashText: string? = nil -- the picker's "train to N Dig Power" note
local flashUntil = 0
local promptNote: string? = nil -- a refusal shown on the prompt line for a while (refresh() must not wipe it)
local promptNoteUntil = 0
local targetFrame: Frame
local targetLabel: TextLabel
local held = false
local ring: Ring? = nil
local retryAt = 0
local lastSwing = 0
local cameraOn = false
local shakeUntil = 0
local shakeAmount = 0.3 -- studs; a power strike shakes harder
local rng = Random.new()

-- UI (created in Start)
local actionButton: TextButton
local skipButton: TextButton
local surfaceButton: TextButton
local diveFrame: Frame
local depthLabel: TextLabel
local lanternFill: Frame
local cageLabel: TextLabel
local ringFrame: Frame
local ringCircle: Frame
local ringStroke: UIStroke
local ringTarget: Frame
local ringLabel: TextLabel
local ringLooks: { [string]: { color: Color3, thickness: number, fill: number } } = {}
local snackColour, snackNowColour = Color3.new(1, 1, 1), Color3.new(1, 1, 1)

local function attr(name: string, default: any): any
	local value = player:GetAttribute(name)
	return if value == nil then default else value
end

local function rootPart(): BasePart?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

local function ownX(): number?
	return World.plotX(attr("Plot", 0))
end

local function nearDigSite(): boolean
	local root, x = rootPart(), ownX()
	if not root or not x then
		return false
	end
	return (root.Position - Vector3.new(x, World.surfaceY, World.shaftZ)).Magnitude <= GameConfig.Dive.siteRadius
end

---------------------------------------------------------------------------
-- Prompts and button labels
---------------------------------------------------------------------------

-- The look's colour for a layer: the cliff's own shade, so the HUD wears the colour of the ground you are in.
local function layerColour(layer: any): Color3
	local style = ArtConfig.Layers[layer.id]
	return Ui.rgb(if style then style.shades[1] else layer.color)
end

-- The deepest layer the player's Dig Power has opened (the server works it out; Q18).
local function openLayer(): number
	return attr("OpenLayer", 1)
end

local function maxTarget(): number
	return openLayer()
end

local function target(): number
	if attr("Dives", 0) == 0 then
		return 1 -- the first dive always starts at the top (the server's rule too)
	end
	return math.clamp(chosenTarget or maxTarget(), 1, maxTarget())
end

-- The next layer to open, or nil when every layer is open.
local function nextLayer(): any?
	local layer = GameConfig.Layers[openLayer() + 1]
	return if layer and layer.powerRequired then layer else nil
end

-- "keyboard", "gamepad" or "touch": which words the boulder prompt uses.
local function inputKind(): string
	local last = UserInputService:GetLastInputType()
	if last == Enum.UserInputType.Touch then
		return "touch"
	elseif last.Name:sub(1, 7) == "Gamepad" then
		return "gamepad"
	end
	return "keyboard"
end

local function refresh()
	local animals = attr("Animals", 0)
	local gate = attr("Gate", 0)
	local text: string? = nil
	local label = "..."
	local smash = SmashController.State()
	-- At the boulder: near it, or smashing (a smashing session keeps the boulder controls up).
	local atStation = state == "Idle" and (smash ~= "Off" or SmashController.IsNear())
	local upcoming = nextLayer()
	local stationColour = Color3.fromRGB(150, 120, 200)
	if state == "Idle" and atStation then
		label = ""
		local kind = inputKind()
		if smash == "On" or smash == "Starting" then
			actionMain.Text, actionSub.Text = "STOP", "AUTO"
			stationColour = Color3.fromRGB(225, 70, 70)
		elseif smash == "Warn" or smash == "Paused" then
			actionMain.Text, actionSub.Text = "KEEP\nGOING", ""
			stationColour = Color3.fromRGB(80, 190, 110)
		else
			actionMain.Text = "SMASH"
			actionSub.Text = if kind == "keyboard" then "HOLD E" elseif kind == "gamepad" then "HOLD X" else "HOLD"
		end
		text = SmashController.Prompt(kind)
	elseif state == "Idle" then
		label = "DIG"
		local recharge = attr("DiveReadyAt", 0) - Workspace:GetServerTimeNow()
		if recharge > H.rechargeFrom and nearDigSite() then -- longer than the normal cooldown: the rope was pulled early
			text = `Lantern recharging: {math.ceil(recharge)} s`
		elseif hint == "dive" then
			text = `Dive into {GameConfig.Layers[openLayer()].name}!`
		elseif hint == "train" and upcoming then
			text = `Train at the boulder to open {upcoming.name}`
		elseif animals < 3 then
			text = if nearDigSite() then "Hold to dig" else "Go to your dig site"
		end
	elseif state == "Riding" then
		label = "..."
	elseif state == "Diving" then
		if gate > 0 then
			label = "COAX"
			if animals == 0 then
				text = "Something is in there! Tap to coax it out"
			end
		else
			label = "DIG"
			-- The last stretch of the deepest open layer: nothing left to catch, and the floor ends the dive.
			if upcoming and attr("Layer", 1) == openLayer() and ShaftController.DensLeft() == 0 then
				text = "Hard rock below! Train to dig deeper"
			end
		end
	elseif state == "Ring" then
		label = "TAP!"
		if animals == 0 then
			text = "Tap when the ring hits the snack"
		end
	end
	-- A refusal ("Catch your breath first.") outlives the refreshes that income ticks and attributes cause.
	if promptNote and os.clock() < promptNoteUntil then
		text = promptNote
	end
	HudController.SetPrompt(text)
	actionButton.Text = label
	actionMain.Visible = atStation
	actionSub.Visible = atStation
	actionButton.BackgroundColor3 = if state == "Ring" then Color3.fromRGB(80, 190, 110)
		elseif state == "Diving" and gate > 0 then Color3.fromRGB(90, 130, 220)
		elseif atStation then stationColour
		elseif state == "Idle" and not nearDigSite() then Color3.fromRGB(110, 110, 120)
		else Color3.fromRGB(240, 150, 40)
	local layer = GameConfig.Layers[target()]
	targetFrame.Visible = state == "Idle" and not atStation and attr("Dives", 0) > 0
	targetLabel.Text = if flashText and os.clock() < flashUntil then flashText else `Dive to: {layer.name}`
	targetFrame.BackgroundColor3 = layerColour(layer) -- the picker wears the colour of the layer it points at
	skipButton.Visible = state == "Diving" and gate > 0
	surfaceButton.Visible = state == "Diving" or state == "Ring"
	diveFrame.Visible = state ~= "Idle" and state ~= "Starting"
	SmashController.SetHint(state == "Idle" and hint == "train" and smash == "Off")
	HudController.SetDigBarVisible(state == "Idle" and attr("DataReady", false) == true)
end

local function setState(next: string)
	state = next
	refresh()
end

-- Shows a line on the prompt for `seconds`, whatever refresh() would put there meanwhile.
local function showPromptNote(text: string, seconds: number)
	promptNote, promptNoteUntil = text, os.clock() + seconds
	refresh()
	task.delay(seconds + 0.05, function()
		if promptNote == text and os.clock() >= promptNoteUntil then
			promptNote = nil
			refresh()
		end
	end)
end

---------------------------------------------------------------------------
-- Camera and character
---------------------------------------------------------------------------

-- The dive camera sits far out in front of the cliff; without this the normal
-- camera would keep that distance as its zoom.
local function resetZoom()
	player.CameraMinZoomDistance = CAM.restoreZoom
	player.CameraMaxZoomDistance = CAM.restoreZoom
	task.delay(0.15, function()
		player.CameraMaxZoomDistance = zoomMax
		player.CameraMinZoomDistance = zoomMin
	end)
end

local function setCamera(on: boolean)
	local camera = Workspace.CurrentCamera
	if not camera or cameraOn == on then
		return
	end
	cameraOn = on
	if on then
		camera.CameraType = Enum.CameraType.Scriptable
	else
		-- Give the normal camera a clear angle to start from. It keeps the current direction, which would be the
		-- dive camera's: that put it inside the winch frame, behind the post (ArtConfig.Camera.exitFrom).
		local root = rootPart()
		if root then
			local from = CAM.exitFrom
			camera.CFrame = CFrame.lookAt(root.Position + Vector3.new(from[1], from[2], from[3]), root.Position)
		end
		camera.CameraType = Enum.CameraType.Custom
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			camera.CameraSubject = humanoid
		end
		resetZoom()
		-- A dive that ended because the character died: the camera moves to
		-- the new character later, so pull it in again then.
		zoomPending = humanoid == nil or humanoid.Health <= 0
	end
end

local function updateCamera()
	local camera = Workspace.CurrentCamera
	local root, x = rootPart(), ownX()
	if not cameraOn or not camera or not root or not x then
		return
	end
	local y = root.Position.Y
	local shake = Vector3.zero
	if os.clock() < shakeUntil then
		shake = Vector3.new(rng:NextNumber(-shakeAmount, shakeAmount), rng:NextNumber(-shakeAmount, shakeAmount), 0)
	end
	local goal = CFrame.lookAt(Vector3.new(x, y + 4, CAM.diveZ) + shake, Vector3.new(x, y - 6, World.shaftZ))
	camera.CFrame = camera.CFrame:Lerp(goal, 0.2)
	camera.Focus = CFrame.new(root.Position) -- a scripted camera must set its own focus
end

local function enterShaft()
	local character, x = player.Character, ownX()
	if character and x then
		local at = Vector3.new(x, World.surfaceY + 3, World.shaftZ)
		character:PivotTo(CFrame.lookAt(at, at + Vector3.new(0, 0, -1)))
	end
end

-- The free winch ride down to the chosen layer (decision Q18). The server has
-- already put the dive at startDepth; ShaftController snaps the dirt there as
-- soon as the Depth attribute arrives, so the character is lowered through an
-- open shaft. Cosmetic: the server ignores swings until the ride is over.
local function rideDown(startDepth: number, seconds: number)
	local waitUntil = os.clock() + ArtConfig.Shaft.rideWaitSeconds
	while attr("Depth", 0) + 0.01 < startDepth and os.clock() < waitUntil do
		RunService.RenderStepped:Wait()
	end
	RunService.RenderStepped:Wait() -- one frame for the dirt to snap
	local character, root, x = player.Character, rootPart(), ownX()
	if not character or not root or not x then
		return
	end
	local fromY = root.Position.Y
	local toY = World.y(startDepth) + 3
	local started = os.clock()
	while character.Parent do
		local alpha = math.clamp((os.clock() - started) / math.max(seconds, 0.05), 0, 1)
		local eased = alpha * alpha * (3 - 2 * alpha) -- smoothstep
		local at = Vector3.new(x, fromY + (toY - fromY) * eased, World.shaftZ)
		character:PivotTo(CFrame.lookAt(at, at + Vector3.new(0, 0, -1)))
		root.AssemblyLinearVelocity = Vector3.zero
		if alpha >= 1 then
			break
		end
		RunService.RenderStepped:Wait()
	end
end

-- The winch ride: lift the character up the shaft, then set it down beside
-- the dig site. Cosmetic; the haul is already banked on the server.
local function ascend(seconds: number)
	local character, root, x = player.Character, rootPart(), ownX()
	if not character or not root or not x then
		return
	end
	local fromY = root.Position.Y
	local toY = World.surfaceY + 4
	local started = os.clock()
	while os.clock() - started < seconds and character.Parent do
		local alpha = math.clamp((os.clock() - started) / seconds, 0, 1)
		local eased = 1 - (1 - alpha) * (1 - alpha)
		local at = Vector3.new(x, fromY + (toY - fromY) * eased, World.shaftZ)
		character:PivotTo(CFrame.lookAt(at, at + Vector3.new(0, 0, -1)))
		root.AssemblyLinearVelocity = Vector3.zero
		RunService.RenderStepped:Wait()
	end
	if character.Parent then
		-- Set down beside the dig site facing the plateau and the boulder (+z), with the camera behind (setCamera).
		local out = Vector3.new(x, World.surfaceY + 3, World.shaftSize + 5)
		character:PivotTo(CFrame.lookAt(out, out + Vector3.new(0, 0, 1)))
		root.AssemblyLinearVelocity = Vector3.zero
	end
end

---------------------------------------------------------------------------
-- Dive
---------------------------------------------------------------------------

local function startDive()
	setState("Starting")
	local result = Net.Request("Dive.Start", target())
	if not result.ok then
		local text = MESSAGES[result.code] or Feedback.Text(result.code)
		local left = attr("DiveReadyAt", 0) - Workspace:GetServerTimeNow()
		if result.code == "Busy" and left > H.rechargeFrom then
			-- After pulling the rope early, the next dive waits for the rest of that lantern (no free re-rolls).
			text = `Your lantern is recharging: {math.ceil(left)} s`
		end
		showPromptNote(text, H.refusalSeconds)
		task.wait(H.refusalSeconds)
		setState("Idle")
		return
	end
	diveSeconds = result.data.seconds or diveSeconds
	Sfx.music(false)
	ShaftController.ClearDens()
	ShaftController.AddDens(result.data.dens)
	-- One banner for the destination and the snack: two calls in one frame drew only the second (bug 13).
	local parts: { string } = {}
	if result.data.target and result.data.target > 1 then
		table.insert(parts, `Diving to {GameConfig.Layers[result.data.target].name}`)
	end
	if result.data.snack and result.data.snack ~= "None" then
		local snack = GameConfig.Snacks[result.data.snack]
		table.insert(parts, `{if #parts > 0 then "using" else "Using"} your {snack and snack.name or result.data.snack}`)
	end
	if #parts > 0 then
		local snackOnly = #parts == 1 and not (result.data.target and result.data.target > 1)
		HudController.Banner(table.concat(parts, "  -  "), if snackOnly then Color3.fromRGB(255, 200, 150) else Color3.new(1, 1, 1), H.diveBannerSeconds)
	end
	hint = nil
	enterShaft()
	setCamera(true)
	lastSwing = 0
	local ride = result.data.rideSeconds or 0
	if ride > 0 and result.data.startDepth then
		setState("Riding")
		rideDown(result.data.startDepth, ride)
		if state ~= "Riding" then
			return -- the dive ended during the ride (rope, reset)
		end
	end
	setState("Diving")
end

local function hideRing()
	ringFrame.Visible = false
	ring = nil
end

local function beginRing(index: number)
	if os.clock() < retryAt then
		return
	end
	setState("Ring")
	local result = Net.Request("Den.Coax", index)
	if state ~= "Ring" then
		return -- the dive ended while we waited
	end
	if not result.ok then
		if result.code ~= "TooSoon" and result.code ~= "Busy" then
			showPromptNote(MESSAGES[result.code] or Feedback.Text(result.code), H.refusalSeconds)
		end
		setState("Diving")
		return
	end
	local data = result.data
	promptNote = nil -- a refusal from an earlier press must not replace the ring's own instruction
	ring = { index = index, startedAt = os.clock(), durationMs = data.durationMs, windowMs = data.windowMs, lateMs = data.lateMs, done = false }
	Sfx.play("RingStart")
	ringLabel.Text = data.label
	ringFrame.Visible = true
	refresh()
end

local function tapRing()
	local current = ring
	if not current or current.done then
		return
	end
	current.done = true
	local tapMs = math.clamp(math.floor((os.clock() - current.startedAt) * 1000), 0, 6000)
	task.spawn(function()
		local result = Net.Request("Den.Tap", current.index, tapMs)
		hideRing()
		if result.ok and result.data.success then
			local at = ShaftController.RemoveDen(current.index)
			Sfx.play("Catch")
			local rarity = GameConfig.Rarities[result.data.animal.rarity]
			if at then
				Juice.sparkle(at, if rarity then Ui.rgb(rarity.color) else Color3.new(1, 1, 1), 14)
				-- The animal itself pops out of the den, facing the camera, then goes into the cage.
				local caught = result.data.animal
				local model = AnimalModels.make(caught.species, caught.mutation, caught.size)
				if model then
					local longest = math.max(model.Size.X, model.Size.Y, model.Size.Z)
					if longest > ArtConfig.Animals.popMax then -- a showpiece would not fit in the shaft at full size
						model.Size *= ArtConfig.Animals.popMax / longest
					end
					local front = Vector3.new(at.X, at.Y - 1.5, World.shaftZ - World.shaftSize / 2 + 1)
					Juice.popOut(model, front, AnimalModels.facing(Vector3.new(0, 0, -1)), rootPart(), ArtConfig.Animals.popSeconds)
				end
			end
			HudController.Reveal(result.data.animal, `In the cage: {result.data.carried} / {result.data.capacity}`)
		elseif result.ok then
			retryAt = os.clock() + (result.data.retryMs or GameConfig.Coax.retryMs) / 1000
			HudController.Banner("It ducked back in - try again!", Color3.fromRGB(255, 200, 120), 1.2)
			Sfx.play("Miss")
		end
		if state == "Ring" then
			setState("Diving")
		end
	end)
end

-- source: "button" (the round button), "mouse" (a click in the world) or "key" (E, gamepad X / R2).
local function onPress(source: string)
	if not attr("DataReady", false) or state == "Riding" then
		return
	end
	if state == "Idle" then
		local smash = SmashController.State()
		if smash == "On" or smash == "Starting" then
			-- One press stops auto-smash; a click in the world never does (it is often a camera drag).
			if source ~= "mouse" then
				SmashController.RequestStop()
			end
		elseif smash == "Warn" or smash == "Paused" then
			SmashController.RequestStart() -- KEEP GOING
		elseif SmashController.IsNear() then
			charging = os.clock() -- hold for Smash.holdToStartSeconds to start (frame() finishes it)
		elseif nearDigSite() then
			task.spawn(startDive)
		else
			refresh()
		end
	elseif state == "Diving" then
		local gate = attr("Gate", 0)
		if gate > 0 then
			task.spawn(beginRing, gate)
		end
	elseif state == "Ring" then
		tapRing()
	end
end

local function setHeld(value: boolean, source: string)
	if held == value then
		return
	end
	held = value
	if value then
		onPress(source)
	elseif charging then
		-- Let go before the hold finished: smashing did not start.
		charging = nil
		SmashController.HoldTooShort()
		refresh()
	end
end

local function onEnded(result: { [string]: any })
	promptNote = nil -- a refusal from the dive must not outlive it
	local text = END_TEXT[result.reason] or "Up you go!"
	if result.reason == "Limit" then
		-- The floor of the deepest open layer: only training opens the next one (Q18).
		local locked = GameConfig.Layers[(result.open or openLayer()) + 1]
		text = if locked then `Too hard! Train at your boulder to open {locked.name}.` else "Too hard! Train at your boulder."
		Sfx.play("Refused")
	end
	Sfx.play("Winch")
	hideRing()
	setState("Ascending")
	HudController.Banner(text, Color3.new(1, 1, 1), 1.6)
	task.spawn(function()
		ascend(math.max((result.ascendSeconds or GameConfig.Dive.ascendSeconds) - 0.3, 0.5))
		setCamera(false)
		ShaftController.ClearDens()
		local haul = result.haul or {}
		local upcoming = nextLayer()
		-- Entries with a heldId did not fit (the burrow-full panel offers them next), so they are not counted as banked.
		local banked, waiting = 0, 0
		for _, entry in haul do
			if entry.heldId then
				waiting += 1
			else
				banked += 1
			end
		end
		local function animals(n: number): string
			return `{n} {if n == 1 then "animal" else "animals"}`
		end
		if waiting > 0 then
			local text = if banked > 0 then `{animals(banked)} for your burrow - {waiting} did not fit` else `Burrow full! {animals(waiting)} did not fit`
			HudController.Banner(text, Color3.fromRGB(255, 220, 140), 2.5)
		elseif banked > 0 then
			HudController.Banner(`{animals(banked)} for your burrow!`, Color3.fromRGB(150, 235, 150), 2.5)
		elseif upcoming then
			local more = math.max(0, upcoming.powerRequired - attr("DigPower", 0))
			HudController.Banner(`Train {Ui.number(more)} more Dig Power to open {upcoming.name}`, Color3.fromRGB(200, 200, 255), 2)
		else
			HudController.Banner(`Reached {string.format("%.1f", result.depth or 0)} m`, Color3.new(1, 1, 1), 2)
		end
		BurrowController.OfferHeld(haul)
		hint = if openLayer() < GameConfig.Onboarding.trainHintsUntilLayer then "train" else nil
		setState("Idle")
		Sfx.music(true)
	end)
end

---------------------------------------------------------------------------
-- Per frame
---------------------------------------------------------------------------

local function isActionInput(input: InputObject): boolean
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.KeyCode == Enum.KeyCode.E
		or input.KeyCode == Enum.KeyCode.ButtonX
		or input.KeyCode == Enum.KeyCode.ButtonR2
end

local function frame()
	local now = os.clock()
	if state == "Diving" and held and attr("Gate", 0) == 0 and now - lastSwing >= SWING then
		lastSwing = now
		Net.Send("Dig.Swing")
		ShovelController.Swing()
		Sfx.play("Dig")
		if ArtConfig.DigFx.swingShake and now > shakeUntil then -- a normal swing never cuts a power strike's shake short
			shakeAmount = 0.3
			shakeUntil = now + 0.07
		end
		local root = rootPart()
		local layer = GameConfig.Layers[attr("Layer", 1)]
		if ArtConfig.DigFx.debris and root and layer then
			ShaftController.Burst(root.Position - Vector3.new(0, 3, 0), Ui.rgb(layer.color))
		end
	end

	local current = ring
	if current and not current.done then
		local elapsedMs = (now - current.startedAt) * 1000
		local scale = CoaxMath.ringScale(elapsedMs, current)
		ringCircle.Size = UDim2.fromScale(scale, scale)
		local close = math.abs(elapsedMs - current.durationMs) <= current.windowMs
		-- Inside the window the whole ring changes (stroke colour and thickness, fill) and the snack brightens:
		-- a faint fill tint alone was too weak a cue (seen 2026-11-26).
		local look = if close then ringLooks.now else ringLooks.ring
		ringCircle.BackgroundColor3 = look.color
		ringCircle.BackgroundTransparency = look.fill
		ringStroke.Color = look.color
		ringStroke.Thickness = look.thickness
		ringTarget.BackgroundColor3 = if close then snackNowColour else snackColour
		if elapsedMs > current.durationMs + current.lateMs then
			tapRing() -- nobody tapped: report it so the server can let us try again
		end
	end

	-- Holding to start auto-smash at the boulder: the halo grows; a full hold starts it.
	local started = charging
	if started then
		local progress = (now - started) / GameConfig.Smash.holdToStartSeconds
		if not held or state ~= "Idle" or not SmashController.IsNear() then
			charging = nil
		elseif progress >= 1 then
			charging = nil
			SmashController.RequestStart()
			refresh()
		end
		halo.Visible = charging ~= nil
		haloScale.Scale = 1 + (ArtConfig.SmashFx.haloScale - 1) * math.min(progress, 1)
	elseif halo.Visible then
		halo.Visible = false
	end

	if diveFrame.Visible then
		local depth = attr("Depth", 0)
		local layer = GameConfig.Layers[attr("Layer", 1)]
		depthLabel.Text = `{string.format("%.1f", depth)} m   {if layer then layer.name else ""}`
		cageLabel.Text = `Cage  {attr("Carried", 0)} / {attr("CageSize", 0)}`
		if layer then
			diveFrame.BackgroundColor3 = layerColour(layer)
		end
		local endsAt = attr("DiveEndsAt", 0)
		local total = diveSeconds
		local left = math.clamp(endsAt - Workspace:GetServerTimeNow(), 0, total)
		lanternFill.Size = UDim2.fromScale(left / total, 1)
		lanternFill.BackgroundColor3 = if left < 6 then Color3.fromRGB(240, 90, 70) else Color3.fromRGB(255, 205, 90)
	end

	updateCamera()
end

function DiveController.Start()
	local gui = Ui.screen("Dive", 2)

	-- The local player's power strike landed: shake harder, flash in the shovel's colour, play the heavy hit.
	ShovelController.OnPower = if not ArtConfig.DigFx.powerStrikes then nil else function(colour: Color3)
		local K = ArtConfig.Strikes
		shakeAmount = K.shake.studs
		shakeUntil = os.clock() + K.shake.seconds
		Sfx.play(K.sound)
		Juice.flash(colour, K.flash)
	end

	-- The hold-to-start halo sits behind the action button (same place and size).
	halo = Ui.make("Frame", {
		Name = "SmashHalo",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.fromScale(0.97, 0.56),
		Size = UDim2.fromScale(0.21, 0.21),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.45,
		Visible = false,
	}, gui)
	Ui.corner(halo, 0.5)
	haloScale = Ui.make("UIScale", { Scale = 1 }, halo)
	actionButton = Ui.button({
		Name = "Action",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.fromScale(0.97, 0.56),
		Size = UDim2.fromScale(0.21, 0.21),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		Text = "DIG",
		BackgroundColor3 = Color3.fromRGB(240, 150, 40),
	}, gui)
	Ui.corner(actionButton, 0.5)
	-- At the boulder the button shows a big word and a small line instead of its own text.
	actionMain = Ui.label({ Position = UDim2.fromScale(0.08, 0.16), Size = UDim2.fromScale(0.84, 0.46), Visible = false }, actionButton)
	actionSub = Ui.label({ Position = UDim2.fromScale(0.18, 0.62), Size = UDim2.fromScale(0.64, 0.2), Visible = false, TextColor3 = Color3.fromRGB(240, 240, 255) }, actionButton)
	skipButton = Ui.button({ Name = "Skip", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(0.97, 0.78), Size = UDim2.fromScale(0.12, 0.06), Text = "Skip den", BackgroundColor3 = Color3.fromRGB(120, 132, 168), Visible = false }, gui)
	-- Target layer: two arrows and the layer name above the action button.
	targetFrame = Ui.make("Frame", { Name = "Target", AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(0.97, 0.43), Size = UDim2.fromScale(0.26, 0.06), BackgroundColor3 = Color3.fromRGB(20, 30, 45), BackgroundTransparency = 0, Visible = false, Active = true }, gui)
	Ui.corner(targetFrame, 0.3)
	Ui.outline(targetFrame, 3)
	Ui.gloss(targetFrame)
	targetLabel = Ui.label({ Position = UDim2.fromScale(0.17, 0.08), Size = UDim2.fromScale(0.66, 0.84) }, targetFrame)
	local left = Ui.button({ Size = UDim2.fromScale(0.15, 1), Text = "<", BackgroundColor3 = Color3.fromRGB(255, 200, 60) }, targetFrame)
	local right = Ui.button({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.fromScale(0.15, 1), Text = ">", BackgroundColor3 = Color3.fromRGB(255, 200, 60) }, targetFrame)
	Ui.corner(left, 0.3)
	Ui.corner(right, 0.3)
	left.Activated:Connect(function()
		chosenTarget = math.max(1, target() - 1)
		refresh()
	end)
	right.Activated:Connect(function()
		local upcoming = nextLayer()
		if target() >= maxTarget() and upcoming then
			-- The next layer is still closed: say what opens it (Q18).
			flashText = `{upcoming.name}: train to {Ui.number(upcoming.powerRequired)} Dig Power`
			flashUntil = os.clock() + ArtConfig.Hints.flashSeconds
			Sfx.play("Refused")
			task.delay(ArtConfig.Hints.flashSeconds + 0.05, refresh)
		else
			chosenTarget = math.min(maxTarget(), target() + 1)
		end
		refresh()
	end)
	local lastOpen = player:GetAttribute("OpenLayer")
	player:GetAttributeChangedSignal("OpenLayer"):Connect(function()
		local open = player:GetAttribute("OpenLayer")
		chosenTarget = nil -- a new deepest layer (or a rebirth): follow it
		if type(lastOpen) == "number" and type(open) == "number" and open > lastOpen then
			hint = "dive"
		end
		lastOpen = open
		refresh()
	end)

	surfaceButton = Ui.button({ Name = "Surface", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(0.97, 0.34), Size = UDim2.fromScale(0.12, 0.06), Text = "Pull rope", BackgroundColor3 = Color3.fromRGB(236, 170, 80), Visible = false }, gui)

	diveFrame = Ui.make("Frame", { Name = "DiveHud", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.015), Size = UDim2.fromScale(0.36, 0.085), BackgroundColor3 = Color3.fromRGB(20, 30, 45), BackgroundTransparency = 0, Visible = false }, gui)
	Ui.corner(diveFrame, 0.2)
	Ui.outline(diveFrame, 3)
	Ui.gloss(diveFrame)
	depthLabel = Ui.label({ Size = UDim2.fromScale(0.62, 0.55), Position = UDim2.fromScale(0.03, 0.04), TextXAlignment = Enum.TextXAlignment.Left }, diveFrame)
	cageLabel = Ui.label({ Size = UDim2.fromScale(0.32, 0.55), Position = UDim2.fromScale(0.66, 0.04), TextXAlignment = Enum.TextXAlignment.Right }, diveFrame)
	local lanternBack = Ui.make("Frame", { Position = UDim2.fromScale(0.03, 0.66), Size = UDim2.fromScale(0.94, 0.22), BackgroundColor3 = Color3.fromRGB(28, 22, 34), BorderSizePixel = 0 }, diveFrame)
	Ui.corner(lanternBack, 0.5)
	Ui.outline(lanternBack, 2)
	lanternFill = Ui.make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(255, 205, 90), BorderSizePixel = 0 }, lanternBack)
	Ui.corner(lanternFill, 0.5)

	-- The coax ring: a circle shrinking onto a fixed target (the snack). The circle is drawn above the snack, so it
	-- stays visible in the late half of the window, when it is smaller than the snack.
	local C = ArtConfig.Coax
	ringLooks.ring = { color = Ui.rgb(C.ring.color), thickness = C.ring.thickness, fill = C.ring.fill }
	ringLooks.now = { color = Ui.rgb(C.now.color), thickness = C.now.thickness, fill = C.now.fill }
	snackColour, snackNowColour = Ui.rgb(C.snack), Ui.rgb(C.snackNow)
	ringFrame = Ui.make("Frame", { Name = "Ring", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.16, 0.16), SizeConstraint = Enum.SizeConstraint.RelativeYY, BackgroundTransparency = 1, Visible = false }, gui)
	ringCircle = Ui.make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(3, 3), BackgroundColor3 = ringLooks.ring.color, BackgroundTransparency = ringLooks.ring.fill, ZIndex = 4 }, ringFrame)
	Ui.corner(ringCircle, 0.5)
	ringStroke = Ui.make("UIStroke", { Thickness = ringLooks.ring.thickness, Color = ringLooks.ring.color }, ringCircle)
	ringTarget = Ui.make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), BackgroundColor3 = snackColour, ZIndex = 2 }, ringFrame)
	Ui.corner(ringTarget, 0.5)
	Ui.label({ Size = UDim2.fromScale(1, 1), Text = "snack", ZIndex = 3 }, ringTarget)
	ringLabel = Ui.label({ AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, -1.15), Size = UDim2.fromScale(2.4, 0.36) }, ringFrame)

	-- The button: press and hold (touch or mouse).
	local buttonInput: InputObject? = nil
	local worldInput = false
	actionButton.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			buttonInput = input
			setHeld(true, "button")
		end
	end)
	-- Anywhere else: left mouse, E, gamepad X / R2 (never while typing or on other UI).
	UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		if not processed and isActionInput(input) then
			worldInput = true
			setHeld(true, if input.UserInputType == Enum.UserInputType.MouseButton1 then "mouse" else "key")
		end
	end)
	UserInputService.InputEnded:Connect(function(input: InputObject)
		if buttonInput and (input == buttonInput or input.UserInputType == buttonInput.UserInputType) then
			buttonInput = nil
			if not worldInput then
				setHeld(false, "button")
			end
		elseif worldInput and isActionInput(input) then
			worldInput = false
			if not buttonInput then
				setHeld(false, "key")
			end
		end
	end)
	skipButton.Activated:Connect(function()
		local gate = attr("Gate", 0)
		if state == "Diving" and gate > 0 then
			Net.Send("Den.Skip", gate)
			ShaftController.RemoveDen(gate)
		end
	end)
	surfaceButton.Activated:Connect(function()
		if state == "Diving" or state == "Ring" then
			Net.Request("Dive.Surface")
		end
	end)

	Net.On("Dive.Dens", function(list: { any })
		ShaftController.AddDens(list)
	end)
	Net.On("Dive.Ended", onEnded)
	player.CharacterAdded:Connect(function(character: Model)
		if zoomPending then
			zoomPending = false
			character:WaitForChild("HumanoidRootPart", 10)
			task.wait(0.3) -- after the camera has moved to the new character
			if not cameraOn then
				resetZoom()
			end
		end
	end)

	player:GetAttributeChangedSignal("Gate"):Connect(function()
		if attr("Gate", 0) > 0 and state == "Diving" then
			Sfx.play("DenStop")
		end
		refresh()
	end)
	player:GetAttributeChangedSignal("Animals"):Connect(refresh)
	player:GetAttributeChangedSignal("Dives"):Connect(refresh)
	player:GetAttributeChangedSignal("DataReady"):Connect(refresh)
	-- The boulder controls follow the server's smash state, the boulder, coins and the input kind.
	for _, name in { "SmashState", "BoulderTier", "Coins" } do
		player:GetAttributeChangedSignal(name):Connect(refresh)
	end
	UserInputService.LastInputTypeChanged:Connect(function()
		refresh()
	end)
	player:GetAttributeChangedSignal("Layer"):Connect(function()
		local index = attr("Layer", 1)
		local layer = GameConfig.Layers[index]
		if layer and index > 1 and (state == "Diving" or state == "Ring") then
			-- Breaking into a new layer: its name and a rumble. The flash, shake and burst only play while the dig
			-- effects are switched on (ArtConfig.DigFx.layerBreakFx).
			local colour = Ui.rgb(layer.color)
			HudController.Banner(layer.name, colour:Lerp(Color3.new(1, 1, 1), 0.4), 2)
			Sfx.play("LayerBreak")
			Sfx.play("LayerRumble")
			if ArtConfig.DigFx.layerBreakFx then
				Juice.flash(colour:Lerp(Color3.new(1, 1, 1), 0.5), 0.5)
				shakeAmount = 0.3
				shakeUntil = os.clock() + 0.35
				local root = rootPart()
				if root then
					Juice.sparkle(root.Position - Vector3.new(0, 3, 0), colour, 16)
				end
			end
		end
	end)

	local nextRefresh = 0
	RunService.RenderStepped:Connect(function()
		frame()
		local now = os.clock()
		if state == "Idle" and now >= nextRefresh then
			nextRefresh = now + 0.2
			refresh() -- "near the dig site" changes as the player walks
		end
	end)
	refresh()
end

return DiveController
