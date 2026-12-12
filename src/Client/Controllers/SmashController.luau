--!strict
-- Dig for Animals: SmashController (client)
-- Install: StarterPlayerScripts/Client/Controllers/SmashController (ModuleScript)
--
-- Boulder Smash, drawn on every client (Max, 2026-11-26: hold E and it
-- auto-smashes until you press stop; upgrade the boulder for more Dig Power
-- per smash). The SERVER smashes (SmashService); this module only shows it and
-- sends intent:
--   * DiveController owns the one action button: holding it at your own
--     boulder for Smash.holdToStartSeconds calls RequestStart; one press calls
--     RequestStop. KEEP GOING (the presence warning or pause) is RequestStart.
--   * Every owned station shows its owner's bought boulder (BoulderTier): size,
--     material, colour, a light on the top tiers and "<name>'s <boulder>".
--   * Smashing is drawn from replicated attributes, never a per-hit message:
--     your own boulder reacts to each DigPower rise while your SmashState is
--     On or Warn; other players' boulders animate on a local clock while
--     theirs is; SmashCracks rising is a crack.
--   * The UPGRADE BOULDER button (one tap, or F / gamepad Y) buys the next
--     boulder through Gear.Upgrade("Boulder", nextTier) - coins, never Dig Power.
--   * Only Dig Power opens layers (Q18): the prompt says how long smashing
--     takes to open the next one, and that a boulder only makes it faster.
-- Training effects (chunks, the rock's shake, a quieter sound) are training's
-- own, not shovel effects; there is no camera shake.
-- Status: run in Studio (2026-11-26, real E, F and clicks): hold-to-start, Stop, a short tap, walking away, the stop banner, cracks, F refused, the Chalk Rock upgrade with F. Seen only with local fakes (captures skip AlwaysOnTop): the +N float, the TRAIN marker, KEEP GOING and the pause prompt. Not seen: boulder looks past Chalk Rock, a layer opening through real training, UPGRADE BOULDER by click or touch, two players.
-- Fixes of 2026-11-26, run in Studio that evening (desktop, keyboard): the post label hidden on the owned plot, "+6" on the rock's upper face below the name (captured with AlwaysOnTop off and the rock see-through), "[F]" clear of the title, the TRAIN marker at its final size and offset (local OpenLayer fake), "1 smash" and "117 smashes". Not seen: the title on touch, phones.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("LihFolk")
local GameShared = ReplicatedStorage:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local Feedback = require(Shared:WaitForChild("Feedback"))
local GameConfig = require(GameShared:WaitForChild("GameConfig")) :: any
local ArtConfig = require(GameShared:WaitForChild("ArtConfig")) :: any
local SmashMath = require(GameShared:WaitForChild("Pure"):WaitForChild("SmashMath"))
local Ui = require(script.Parent.Ui)
local World = require(script.Parent.World)
local HudController = require(script.Parent.HudController)
local Sfx = require(script.Parent.Sfx)
local Juice = require(script.Parent.Juice)
local ShovelController = require(script.Parent.ShovelController)

local SmashController = {}

local player = Players.LocalPlayer
local SMASH = GameConfig.Smash
local FX = ArtConfig.SmashFx
local H = ArtConfig.Hints
local GOLD = Color3.fromRGB(255, 210, 80)
local REFUSALS: { [string]: string } = {
	TooFar = "Stand next to your boulder",
	Diving = "Finish your dive first",
}
local STOP_LINES: { [string]: string } = {
	Left = "You walked away, so smashing stopped.",
	Gone = "Smashing stopped.",
	Diving = "Smashing stopped for your dive.",
	Max = "Your Dig Power is maxed out!",
	Error = "Smashing stopped. Hold SMASH to start again.",
}

type Station = {
	boulder: Part,
	pad: BasePart,
	gui: BillboardGui,
	label: TextLabel,
	light: PointLight,
	size: number, -- the full size of this boulder
	tier: number?,
	ownerId: number?,
	shakeUntil: number,
	nextFx: number,
	cracks: number?,
	regrow: boolean, -- growing back after a crack
}

local folder: Folder
local stations: { [number]: Station } = {}
local hintOn = false
local hintGui: BillboardGui? = nil
local chunksAlive = 0
local rng = Random.new()

-- Local start/stop state: trusted until the server's SmashState changes or pendingSeconds pass.
local pending: string? = nil -- "Starting" | "Stopping"
local pendingUntil = 0
local starting = false -- a Smash.Start request is in flight
local stopping = false -- a Smash.Stop request is in flight
local stopAfterStart = false -- STOP was pressed while the start was still in flight
local buying = false
local sessionsStarted = 0
local noteText: string? = nil
local noteUntil = 0
local warnSince = 0
local crackPending = false
local floatGui: BillboardGui? = nil
local floatLabel: TextLabel? = nil
local floatStamp = 0

local function attr(name: string, default: any): any
	local value = player:GetAttribute(name)
	return if value == nil then default else value
end

local function clampTier(value: any): number
	local t = if type(value) == "number" and value == value then math.floor(value) else 1
	return math.clamp(t, 1, #SMASH.boulders)
end

-- The same multiplier the server smashes with: the bought training step (round 24) x the rebirth multiplier when on.
local function boost(): number
	local training = attr("TrainingMultiplier", 1)
	training = if type(training) == "number" and training >= 1 then training else 1
	return training * (if GameConfig.Rebirth.boostsSmash then attr("CoinMultiplier", 1) else 1)
end

local function serverState(): string
	return attr("SmashState", "Off")
end

-- "Off" | "Starting" | "On" | "Warn" | "Paused"
function SmashController.State(): string
	local s = serverState()
	if pending and os.clock() < pendingUntil then
		if pending == "Starting" and s == "Off" then
			return "Starting"
		elseif pending == "Stopping" and s ~= "Off" then
			return "Off"
		end
	end
	return s
end

local function showNote(text: string)
	noteText = text
	noteUntil = os.clock() + FX.noteSeconds
end

---------------------------------------------------------------------------
-- Stations
---------------------------------------------------------------------------

local missUntil: { [number]: number } = {} -- plots looked at without a boulder site: not looked at again until then

local function station(index: number): Station?
	local existing = stations[index]
	if existing then
		return existing
	end
	if os.clock() < (missUntil[index] or 0) then
		return nil
	end
	missUntil[index] = os.clock() + 5 -- a plot without a site (all of them until S2) is checked every 5 s, not every frame
	local model = World.plotModel(index)
	-- The plot's boulder site: S2's PlotBoulder marker (the new world has none yet, so no boulder is drawn in S1).
	local pad: Instance? = nil
	if model then
		for _, d in model:GetDescendants() do
			if d:IsA("BasePart") and game:GetService("CollectionService"):HasTag(d, "PlotBoulder") then
				pad = d
				break
			end
		end
	end
	if not pad or not pad:IsA("BasePart") then
		return nil
	end
	local boulder = Instance.new("Part")
	boulder.Name = `Boulder{index}`
	boulder.Shape = Enum.PartType.Ball
	boulder.Size = Vector3.one * 5
	boulder.Anchored = true
	boulder.CanCollide = true
	boulder.CanQuery = false
	boulder.Material = Enum.Material.Slate
	boulder.Position = pad.Position + Vector3.new(0, 2.5, 0)
	boulder.Parent = folder
	local light = Instance.new("PointLight")
	light.Enabled = false
	light.Parent = boulder
	local gui = Ui.make("BillboardGui", { Size = UDim2.fromOffset(200, 26), StudsOffset = Vector3.new(0, 4.5, 0), MaxDistance = FX.labelDistance, Adornee = boulder }, boulder)
	local label = Ui.label({ Size = UDim2.fromScale(1, 1) }, gui)
	local s: Station = { boulder = boulder, pad = pad, gui = gui, label = label, light = light, size = 5, tier = nil, ownerId = nil, shakeUntil = 0, nextFx = 0, cracks = nil, regrow = false }
	stations[index] = s
	return s
end

-- Applies a boulder tier's look to a station (no animation).
local function applyLook(s: Station, tier: number, owner: Player)
	local def = SMASH.boulders[tier]
	local look = ArtConfig.Boulders[def.id] or { material = "Slate", size = 5 }
	local ok, material = pcall(function()
		return (Enum.Material :: any)[look.material]
	end)
	s.boulder.Material = if ok and material then material else Enum.Material.Slate
	s.boulder.Color = Ui.rgb(def.color)
	s.size = look.size
	s.boulder.Size = Vector3.one * look.size
	s.light.Enabled = look.light ~= nil
	if look.light then
		s.light.Range = look.light
		s.light.Brightness = FX.lightBrightness
		s.light.Color = Ui.rgb(def.color)
	end
	s.label.Text = `{owner.DisplayName}'s {def.name}`
	s.gui.StudsOffset = Vector3.new(0, look.size / 2 + FX.labelGap, 0)
end

local function chunkBurst(at: Vector3, color: Color3, count: number)
	for _ = 1, count do
		if chunksAlive >= FX.maxChunks then
			return
		end
		chunksAlive += 1
		local chunk = Instance.new("Part")
		chunk.Size = Vector3.one * rng:NextNumber(0.4, 0.9)
		chunk.Color = color
		chunk.Material = Enum.Material.Slate
		chunk.CanCollide = false
		chunk.CanQuery = false
		chunk.CanTouch = false
		chunk.Position = at + Vector3.new(rng:NextNumber(-1, 1), rng:NextNumber(0, 1.5), rng:NextNumber(-1, 1))
		chunk.AssemblyLinearVelocity = Vector3.new(rng:NextNumber(-14, 14), rng:NextNumber(14, 26), rng:NextNumber(-14, 14))
		chunk.Parent = folder
		task.delay(FX.chunkLife, function()
			chunk:Destroy()
			chunksAlive -= 1
		end)
	end
end

local function crackLook(s: Station)
	s.boulder.Size = Vector3.one * 0.5 -- grows back in the frame loop
	s.regrow = true
end

-- A float over your own boulder: "+N", or a gold "CRACK! +N".
local function float(s: Station, text: string, color: Color3)
	local gui, label = floatGui, floatLabel
	if not gui or not label then
		return
	end
	floatStamp += 1
	local stamp = floatStamp
	gui.Adornee = s.boulder
	gui.Enabled = true
	label.Text = text
	label.TextColor3 = color
	local started = os.clock()
	task.spawn(function()
		while floatStamp == stamp and os.clock() - started < FX.floatSeconds do
			local alpha = (os.clock() - started) / FX.floatSeconds
			-- From the rock's upper face up to its top: below the name label, never through it (bug 2).
			gui.StudsOffset = Vector3.new(0, s.size / 2 + FX.floatFrom + FX.floatRise * alpha, 0)
			label.TextTransparency = alpha * 0.6
			RunService.RenderStepped:Wait()
		end
		if floatStamp == stamp then
			gui.Enabled = false
		end
	end)
end

local function ownStation(): Station?
	return stations[attr("Plot", 0)]
end

---------------------------------------------------------------------------
-- API for DiveController
---------------------------------------------------------------------------

function SmashController.IsNear(): boolean
	local s = ownStation()
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not s or not root or not root:IsA("BasePart") then
		return false
	end
	-- The server's own rule (SmashMath.atStation) with a small margin, so the button never offers a start the
	-- server refuses. Standing on top of a big boulder still counts.
	return SmashMath.atStation(root.Position - s.pad.Position, SMASH.siteRadius, SMASH, 0.5)
end

local function sendStop()
	if stopping then
		return
	end
	stopping = true
	pending, pendingUntil = "Stopping", os.clock() + FX.pendingSeconds
	task.spawn(function()
		Net.Request("Smash.Stop")
		stopping = false
	end)
end

function SmashController.RequestStart()
	if starting or stopping then
		return
	end
	starting = true
	stopAfterStart = false
	local fresh = serverState() == "Off"
	pending, pendingUntil = "Starting", os.clock() + FX.pendingSeconds
	task.spawn(function()
		local result = Net.Request("Smash.Start")
		starting = false
		if not result.ok then
			pending = nil
			local note = REFUSALS[result.code or ""]
			if note then
				Sfx.play("Refused")
				showNote(note)
			end
			return
		end
		if fresh then
			sessionsStarted += 1
		end
		if stopAfterStart then
			-- STOP was pressed while the start was on its way: honour it now.
			stopAfterStart = false
			sendStop()
		end
	end)
end

function SmashController.RequestStop()
	if starting then
		stopAfterStart = true -- sent as soon as the start's reply arrives
		pending, pendingUntil = "Stopping", os.clock() + FX.pendingSeconds
		return
	end
	sendStop()
end

-- The action input was let go before the hold finished.
function SmashController.HoldTooShort()
	showNote("Keep holding to start smashing")
end

-- The two prompt lines at the boulder. kind = "keyboard" | "gamepad" | "touch".
function SmashController.Prompt(kind: string): string
	local now = os.clock()
	local state = SmashController.State()
	local tier = clampTier(attr("BoulderTier", 1))
	local perSmash = SMASH.boulders[tier].perSmash
	local gain = SmashMath.gain(perSmash, boost(), false, SMASH)
	local key = if kind == "gamepad" then "X" elseif kind == "keyboard" then "E" else nil
	local line1: string
	if noteText and now < noteUntil then
		line1 = noteText
	elseif state == "On" or state == "Starting" then
		if sessionsStarted <= H.autoHintSessions then
			line1 = if key then `Smashing by itself! Press {key} to stop` else "Smashing by itself! Tap STOP when you're done"
		else
			line1 = `Auto-smashing: +{Ui.number(gain)} Dig Power per smash`
		end
	elseif state == "Warn" then
		local left = math.max(0, math.ceil(SMASH.presenceWarnSeconds - (now - warnSince)))
		line1 = if key then `Still there? Press {key} to keep going (pausing in {left})` else `Still there? Tap KEEP GOING (pausing in {left})`
	elseif state == "Paused" then
		line1 = `Smashing paused after {SMASH.presenceSeconds // 60} minutes. Still training?`
	else
		line1 = if key then `Hold {key} to smash: +{Ui.number(gain)} Dig Power per smash` else `Hold SMASH: +{Ui.number(gain)} Dig Power per smash`
	end
	local layers = World.rows()
	local nextLayer = layers[attr("OpenLayer", 1) + 1]
	local line2: string
	if nextLayer and nextLayer.powerRequired then
		local rate = SmashMath.perSecond(perSmash, boost(), SMASH)
		local seconds = SmashMath.seconds(attr("DigPower", 0), nextLayer.powerRequired, rate)
		local eta = SmashMath.etaText(seconds, H)
		if state == "Off" then
			line2 = `{nextLayer.name} opens at {Ui.number(nextLayer.powerRequired)} Dig Power: {eta} of smashing`
		else
			line2 = `{nextLayer.name} opens in {eta}`
			local better = SMASH.boulders[tier + 1]
			if seconds > H.betterBoulderFrom and better and attr("Coins", 0) >= better.price then
				line2 ..= " - a better boulder makes it faster"
			end
		end
	else
		line2 = "Every layer is open! More Dig Power does nothing until you rebirth"
	end
	return `{line1}\n{line2}`
end

-- Shows or hides the bobbing TRAIN marker over the local player's own boulder
-- (onboarding for "train to dig deeper", decision Q18).
function SmashController.SetHint(on: boolean)
	hintOn = on
end

---------------------------------------------------------------------------
-- Start
---------------------------------------------------------------------------

function SmashController.Start()
	folder = Instance.new("Folder")
	folder.Name = "SmashLocal"
	folder.Parent = Workspace

	-- The UPGRADE BOULDER button, in the target picker's slot (the picker hides at the station).
	local gui = Ui.screen("Smash", 2)
	local upgrade = Ui.button({ Name = "UpgradeBoulder", AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(0.97, 0.42), Size = UDim2.fromScale(0.26, 0.085), Visible = false }, gui)
	Ui.make("UISizeConstraint", { MinSize = Vector2.new(150, 46) }, upgrade)
	-- While a key hint ("[F]", "[Y]") shows, the main line is inset on both sides so it ends where the hint begins
	-- (bug 3); on touch there is no hint and it keeps the full width (refreshUpgrade).
	local upgradeMain = Ui.label({ Position = UDim2.fromScale(0.04, 0.06), Size = UDim2.fromScale(0.92, 0.5), Text = "UPGRADE BOULDER" }, upgrade)
	local upgradeSub = Ui.label({ Position = UDim2.fromScale(0.04, 0.56), Size = UDim2.fromScale(0.92, 0.38), TextColor3 = Color3.fromRGB(255, 240, 200) }, upgrade)
	local keyHint = Ui.label({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(0.99, 0.02), Size = UDim2.fromScale(0.16, 0.34), TextColor3 = Color3.fromRGB(230, 230, 255) }, upgrade)

	local function refreshUpgrade()
		local show = attr("DataReady", false) == true and attr("Diving", false) ~= true and (SmashController.IsNear() or SmashController.State() ~= "Off")
		upgrade.Visible = show
		if not show then
			return
		end
		local tier = clampTier(attr("BoulderTier", 1))
		local nextDef = SMASH.boulders[tier + 1]
		local coins = attr("Coins", 0)
		local input = UserInputService:GetLastInputType()
		local gamepad = input.Name:sub(1, 7) == "Gamepad"
		local touch = input == Enum.UserInputType.Touch
		keyHint.Text = if touch then "" elseif gamepad then "[Y]" else "[F]"
		upgradeMain.Position = UDim2.fromScale(if touch then 0.04 else 0.17, 0.06)
		upgradeMain.Size = UDim2.fromScale(if touch then 0.92 else 0.66, 0.5)
		if not nextDef then
			upgradeMain.Text = "BEST BOULDER!"
			upgradeSub.Text = SMASH.boulders[tier].name
			upgrade.BackgroundColor3 = Color3.fromRGB(255, 200, 60)
			upgrade.Active = false
		elseif coins >= nextDef.price then
			upgradeMain.Text = "UPGRADE BOULDER"
			upgradeSub.Text = `{nextDef.name}: {Ui.number(nextDef.price)} coins`
			upgrade.BackgroundColor3 = Color3.fromRGB(70, 170, 90)
			upgrade.Active = true
		else
			upgradeMain.Text = "UPGRADE BOULDER"
			upgradeSub.Text = `{Ui.number(nextDef.price - coins)} more coins`
			upgrade.BackgroundColor3 = Color3.fromRGB(90, 95, 110)
			upgrade.Active = true
		end
	end

	local function buy()
		if buying or not upgrade.Visible then
			return
		end
		local tier = clampTier(attr("BoulderTier", 1))
		if not SMASH.boulders[tier + 1] then
			return
		end
		buying = true
		task.spawn(function()
			local result = Net.Request("Gear.Upgrade", "Boulder", tier + 1)
			buying = false
			if result.ok then
				Sfx.play("Bought")
			elseif result.code == "NotEnough" then
				HudController.Banner("Not enough coins yet.", Color3.fromRGB(255, 200, 120), 1.6)
				Sfx.play("Refused")
			elseif result.code == "MaxReached" then
				HudController.Banner("That is the best one.", Color3.fromRGB(255, 200, 120), 1.6)
			elseif result.code ~= "Stale" then
				HudController.Banner(Feedback.Text(result.code or "Error"), Color3.fromRGB(255, 200, 120), 1.6)
			end
			refreshUpgrade()
		end)
	end
	upgrade.Activated:Connect(buy)
	UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		if not processed and (input.KeyCode == Enum.KeyCode.F or input.KeyCode == Enum.KeyCode.ButtonY) then
			buy()
		end
	end)

	-- Your own boulder: the "+N" float.
	local floater = Ui.make("BillboardGui", { Name = "SmashFloat", Size = UDim2.fromOffset(160, 34), AlwaysOnTop = true, MaxDistance = 120, Enabled = false }, folder)
	floatGui = floater
	floatLabel = Ui.label({ Size = UDim2.fromScale(1, 1), TextColor3 = Color3.fromRGB(200, 220, 255) }, floater)

	-- The TRAIN marker.
	local marker = Ui.make("BillboardGui", { Name = "TrainHint", Size = UDim2.fromOffset(H.markerSize[1], H.markerSize[2]), AlwaysOnTop = true, MaxDistance = 300, Enabled = false }, folder)
	Ui.label({ Size = UDim2.fromScale(1, 1), Text = "TRAIN", TextColor3 = Color3.fromRGB(255, 220, 90) }, marker)
	hintGui = marker

	local lastRefresh = 0
	RunService.RenderStepped:Connect(function(dt: number)
		local now = os.clock()
		local camera = Workspace.CurrentCamera
		for index = 1, World.plotCount() do
			local s = station(index)
			if s then
				local owner = World.owner(index)
				s.boulder.Transparency = if owner then 0 else 1
				s.boulder.CanCollide = owner ~= nil
				s.gui.Enabled = owner ~= nil
				-- One label per station: the post's "Boulder Smash" only while nobody owns the plot. Next to the
				-- owner's "<name>'s <boulder>" it covered the start of the name (bug 1). Looked up every frame: the
				-- plot model can stream out and back in. Local only; the server never sets it again.
				local plotModel = World.plotModel(index)
				local post = plotModel and plotModel:FindFirstChild("SmashSign")
				local postLabel = post and post:FindFirstChild("Label")
				if postLabel and postLabel:IsA("BillboardGui") then
					postLabel.Enabled = owner == nil
				end
				if owner then
					-- The owner's boulder: a rise (same owner) pops and sparkles; anything else just applies.
					local tier = clampTier(owner:GetAttribute("BoulderTier"))
					if tier ~= s.tier or owner.UserId ~= s.ownerId then
						local rose = s.tier ~= nil and owner.UserId == s.ownerId and tier > (s.tier :: number)
						applyLook(s, tier, owner)
						if rose then
							s.boulder.Size = Vector3.one * s.size * FX.popFrom
							TweenService:Create(s.boulder, TweenInfo.new(FX.popSeconds, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = Vector3.one * s.size }):Play()
							Juice.sparkle(s.boulder.Position + Vector3.new(0, s.size / 2, 0), s.boulder.Color, FX.sparkleChips)
						end
						s.tier = tier
						s.ownerId = owner.UserId
						s.cracks = owner:GetAttribute("SmashCracks")
					end
					-- Other players' smashing: a local clock while their SmashState is On or Warn.
					if owner ~= player then
						local state = owner:GetAttribute("SmashState")
						-- S3b: OTHERS' EFFECTS off (Settings) leaves out their chunks; the boulder still shakes and cracks
						local near = camera ~= nil and (camera.CFrame.Position - s.boulder.Position).Magnitude <= FX.fxBeyond
							and player:GetAttribute("Setting_OthersEffects") ~= false
						if (state == "On" or state == "Warn") and now >= s.nextFx then
							s.nextFx = now + 1 / SMASH.hitsPerSecond
							s.shakeUntil = now + FX.shakeSeconds
							if near then
								chunkBurst(s.boulder.Position + Vector3.new(0, s.size / 2, 0), s.boulder.Color, FX.otherChunks)
							end
							ShovelController.Swing(owner)
						end
						local cracks = owner:GetAttribute("SmashCracks")
						if type(cracks) == "number" and type(s.cracks) == "number" and cracks > (s.cracks :: number) then
							crackLook(s)
							if near then
								chunkBurst(s.boulder.Position, s.boulder.Color, FX.otherCrackChunks)
							end
						end
						s.cracks = cracks
					end
				end
				-- Grow back after a crack; shake after a smash.
				if s.regrow then
					local size = math.min(s.size, s.boulder.Size.X + dt * FX.regrowPerSecond)
					s.boulder.Size = Vector3.one * size
					s.regrow = size < s.size
				end
				local base = s.pad.Position + Vector3.new(0, s.boulder.Size.X / 2, 0)
				local shake = if now < s.shakeUntil then Vector3.new(rng:NextNumber(-FX.shakeStuds, FX.shakeStuds), 0, rng:NextNumber(-FX.shakeStuds, FX.shakeStuds)) else Vector3.zero
				s.boulder.Position = base + shake
			end
		end
		-- The TRAIN marker follows your own boulder and bobs.
		local own = ownStation()
		if hintGui then
			hintGui.Enabled = hintOn and own ~= nil
			if own then
				hintGui.Adornee = own.boulder
				-- Measured from the rock's top, like the name label, so a bigger boulder keeps the gap (bug 24).
				hintGui.StudsOffset = Vector3.new(0, own.size / 2 + H.markerOffset + H.bobStuds * math.sin(2 * math.pi * now / H.bobSeconds), 0)
			end
		end
		if now - lastRefresh >= 0.2 then
			lastRefresh = now
			refreshUpgrade()
		end
	end)

	-- Your own smashing, from the attributes the server sets.
	local lastPower = attr("DigPower", 0)
	player:GetAttributeChangedSignal("DigPower"):Connect(function()
		local power = attr("DigPower", 0)
		local gained = power - lastPower
		lastPower = power
		local state = serverState()
		local s = ownStation()
		if gained <= 0 or (state ~= "On" and state ~= "Warn") or not s then
			return
		end
		s.shakeUntil = os.clock() + FX.shakeSeconds
		chunkBurst(s.boulder.Position + Vector3.new(0, s.size / 2, 0), s.boulder.Color, FX.chunks)
		Sfx.play("Smash", FX.soundScale)
		ShovelController.Swing()
		if crackPending then
			crackPending = false
			float(s, `CRACK! +{Ui.number(gained)}`, GOLD)
		else
			float(s, `+{Ui.number(gained)}`, Color3.fromRGB(200, 220, 255))
		end
	end)
	local lastCracks = attr("SmashCracks", 0)
	player:GetAttributeChangedSignal("SmashCracks"):Connect(function()
		local cracks = attr("SmashCracks", 0)
		local rose = cracks > lastCracks
		lastCracks = cracks
		local s = ownStation()
		if rose and s then
			crackPending = true
			crackLook(s)
			chunkBurst(s.boulder.Position, s.boulder.Color, FX.crackChunks)
			Sfx.play("SmashCrack")
		end
	end)
	player:GetAttributeChangedSignal("SmashState"):Connect(function()
		pending = nil
		if serverState() == "Warn" then
			warnSince = os.clock()
		end
		refreshUpgrade()
	end)

	-- Your boulder got better: a banner in its colour.
	local lastTier = player:GetAttribute("BoulderTier")
	player:GetAttributeChangedSignal("BoulderTier"):Connect(function()
		local tier = player:GetAttribute("BoulderTier")
		local before = lastTier
		lastTier = tier
		if type(before) ~= "number" or type(tier) ~= "number" or tier <= before then
			refreshUpgrade()
			return
		end
		local def = SMASH.boulders[clampTier(tier)]
		local old = SMASH.boulders[clampTier(before)]
		local colour = Ui.rgb(def.color)
		HudController.Banner(`{string.upper(def.name)}!  +{Ui.number(def.perSmash)} Dig Power per smash  (was +{Ui.number(old.perSmash)})`, colour:Lerp(Color3.new(1, 1, 1), 0.5), 2.5)
		Sfx.play("RareReveal")
		Juice.flash(colour, FX.upgradeFlash)
		refreshUpgrade()
	end)
	player:GetAttributeChangedSignal("Coins"):Connect(refreshUpgrade)

	-- Smashing stopped (Stop pressed, walked away, dive, ...): a short summary.
	Net.On("Smash.Stopped", function(reason: string, hits: number, gained: number)
		pending = nil
		if type(hits) ~= "number" or hits <= 0 then
			return
		end
		local line = STOP_LINES[reason]
		local text = `{Ui.number(hits)} {if hits == 1 then "smash" else "smashes"}: +{Ui.number(gained or 0)} Dig Power{if line then "\n" .. line else ""}`
		HudController.Banner(text, Color3.fromRGB(200, 200, 255), 1.8)
	end)

	-- A layer opened (Dig Power reached its number): a banner in the layer's colour, the layer sounds and one
	-- sparkle at the boulder. Training feedback, not digging (ArtConfig.TrainFx). Not on the first value after
	-- joining, and not on a drop (a rebirth).
	local lastOpen = player:GetAttribute("OpenLayer")
	player:GetAttributeChangedSignal("OpenLayer"):Connect(function()
		local open = player:GetAttribute("OpenLayer")
		local before = lastOpen
		lastOpen = open
		if type(before) ~= "number" or type(open) ~= "number" or open <= before then
			return
		end
		local layer = World.rows()[open]
		if not layer then
			return
		end
		local style = ArtConfig.Layers[layer.id]
		local colour = Ui.rgb(if style then style.shades[1] else layer.color)
		HudController.Banner(`{string.upper(layer.name)} IS OPEN!`, colour:Lerp(Color3.new(1, 1, 1), 0.4), 2.5)
		Sfx.play("LayerBreak")
		Sfx.play("LayerRumble")
		local s = ownStation()
		if ArtConfig.TrainFx.layerOpenSparkle and s then
			Juice.sparkle(s.boulder.Position + Vector3.new(0, 3, 0), colour, ArtConfig.TrainFx.sparkleChips)
		end
	end)
end

return SmashController
