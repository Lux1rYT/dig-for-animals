--!strict
-- Dig for Animals: DiveController (client)
-- Install: StarterPlayerScripts/Client/Controllers/DiveController (ModuleScript)
--
-- The dive on the client. It sends intent and shows the server's answer; it decides nothing.
--   Idle --DIG in the pit--> Charging (the dig bar) --press--> Riding --> (Reveal) --> Diving
--        --lantern / full cage / rope--> Ascending --> Idle
--   * The new world (S1 of the game scripting plan, 2026-12-02): one shared pit. A dive starts with the character in
--     the pit on the resting floor (the server checks it too). Your own floor (FloorController) carries you down to
--     the chosen biome and back up ("your floor is the lift", Max), and sinks as you dig. The camera stays the
--     player's own camera: the old side-on shaft camera is gone.
--   * The dig bar (round 15; Max: PERFECT gives a head start, BAD nothing, every result starts the dig): after
--     Dive.Start the bar (Gui/DigCharge) charges; the press goes to the server as Dive.Strike with the time it was
--     made, and the server judges it with the same curve (Pure/DigBarMath, GameConfig.DigBar).
--   * One input for everything: the big button, left mouse, E, or gamepad X/R2. HOLD to dig (one message per swing
--     at the design rate; the server's rate limit is the real cap). When the server stops the digger at a den (the
--     Gate attribute), a den opens in the floor at your feet and the same button coaxes: press to start the ring,
--     press again when the ring reaches the snack. A miss is not the end: the den can be coaxed again.
--   * The biome reveal: the server sends Dive.Reveal the first time your floor enters a biome; it plays once the ride
--     down has arrived (RevealController, the world chat's shot). Later entries show the biome's name as a banner.
--   * Decision Q18: the picker offers the biomes Dig Power has opened (OpenLayer); the dive ends at the floor of the
--     deepest open biome with "Too hard! Train ...". Hints point new players at training until a few are open.
--   * At your own boulder (S2 brings it back in the new world): hold to start auto-smash, one press stops it.
-- The greybox HUD pieces here (picker, lantern bar, ring) are S1's stopgap; S3 moves them onto the approved GUI.
--   * The shovel drop (a block-out, 2026-12-02; GameConfig.Drop): with a drop ending on, the strike's reply carries
--     `drop` and DropController plays the throw and the fall instead of the ride (state Dropping). Ending A ends the
--     dive with the tap that keeps the animal (Drop.Done); ending B lands you on your floor down there and the dig goes
--     on as in step 1. The bar reads THROW instead of HEAD START.
--   * The snack bar (the GUI chat's round 22c, approved G26; 2026-12-05): on a throw (ending A) the dig bar shows the
--     snacks owned, strongest first, and the Rainbow Cake on top (its Roblox price while none are owned). A tap arms
--     one for this throw (Gear.ArmSnack; the cake takes the free ones first), the armed one again disarms. The server
--     takes it at the strike. The cake's BUY drops the throw (Dive.Surface, nothing rolled or taken) and opens the
--     shop at the cake's row, where its effect and the odds come before Roblox's prompt.
--   * The dig moment (2026-12-05, Max: "when the players press dig that animation plays then the shovel begins
--     digging"): DropController.Dig(target) on the bar's press of a throw (or in runDrop when the server's time-out
--     struck for us) plays the dig clip and DigCinematic; DropController.Play starts the throw at the clip's hit.
--   * The guide slice of S3 (2026-12-12): SetGuided(on) (GuideController) quiets the prompt line, and the next dig bar
--     is coached (DigCharge's coach, G35) with no snack bar and no TRAIN marker; Bar() hands the guide the dig bar. Run
--     in Studio 2026-12-12 (desktop); the TRAIN marker rule is reviewed, not run.
-- Status: the dive's client rules ran in Studio on the old map (2026-11-26). The S1 rewrite ran in Studio on
-- 2026-12-02 (play solo, keyboard E and a click on Pull up): the dig bar, rides, a den in the floor and its coax,
-- reveals, the end after a death. Not run: touch, gamepad, the picker's arrows, Skip, the dig bar's time-out.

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
local DigBarMath = require(GameShared:WaitForChild("Pure"):WaitForChild("DigBarMath"))
local LevelMath = require(GameShared:WaitForChild("Pure"):WaitForChild("LevelMath"))
local PitGeometry = require(GameShared:WaitForChild("PitGeometry"))
local Ui = require(script.Parent.Ui)
local World = require(script.Parent.World)
local HudController = require(script.Parent.HudController)
local BurrowController = require(script.Parent.BurrowController)
local SmashController = require(script.Parent.SmashController)
local FloorController = require(script.Parent.FloorController)
local RevealController = require(script.Parent.RevealController)
local DropController = require(script.Parent.DropController)
local Juice = require(script.Parent.Juice)
local Sfx = require(script.Parent.Sfx)
local AnimalModels = require(script.Parent.AnimalModels)
local ArtConfig = require(GameShared:WaitForChild("ArtConfig")) :: any
local ShovelController = require(script.Parent.ShovelController)
local ThrowStandIns = require(script.Parent.ThrowStandIns)
local ShopController = require(script.Parent.ShopController)
local Gui = script.Parent.Parent:WaitForChild("Gui")
local DigCharge = require(Gui:WaitForChild("DigCharge"))
local Device = require(Gui:WaitForChild("Device"))

local SWING = 1 / GameConfig.Dig.swingsPerSecond
local H = ArtConfig.Hints
local P = GameConfig.Pit
local MESSAGES: { [string]: string } = {
	TooFar = "Jump into the pit to dig.",
	Busy = "Catch your breath first.",
	NotHere = "Dig down to the den first.",
	CageFull = "Your cage is full.",
	Held = "Choose which animal to keep first.", -- the server refuses a dive while the plot-full panel waits
	BackpackFull = "Backpack full! Sell an animal or put some out.", -- D1: the stand-in offers SELL WEAKEST
}
local END_TEXT: { [string]: string } = {
	Lantern = "The lantern is out - up you go!",
	CageFull = "Cage full - up you go!",
	Surface = "Up you go!",
	Floor = "You reached the bottom of the world!",
	-- Limit: "Too hard! Train at your boulder to open <next biome>." (built in onEnded)
}

type Ring = { index: number, startedAt: number, durationMs: number, windowMs: number, lateMs: number, done: boolean }
type DenInfo = { depth: number, rarity: string }

local DiveController = {}

local player = Players.LocalPlayer
local state = "Idle" -- Idle | Starting | Charging | Riding | Dropping | Reveal | Diving | Ring | Ascending
local charging: number? = nil -- os.clock() when a hold to start auto-smash began at the boulder
local halo: Frame -- grows behind the action button while charging
local haloScale: UIScale
local actionMain: TextLabel -- the button's big word at the boulder (SMASH / STOP / KEEP GOING)
local actionSub: TextLabel -- its small line (HOLD E / AUTO)
local diveSeconds = GameConfig.Lanterns[1].seconds -- this dive's lantern, from the server
local chosenTarget: number? = nil -- nil = follow the deepest open biome
local stickyPick = false -- the biome picker's pick: it stays when a new biome opens (SetTarget)
local hint: string? = nil -- "train" (go to the boulder) or "dive" (a biome just opened); nil = none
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
local dens: { [number]: DenInfo } = {}
local pendingReveals: { number } = {}
local bar: any = nil -- the dig bar (Gui/DigCharge)
local barPressed: BindableEvent = Instance.new("BindableEvent") -- (seconds the marker had moved, or nil)
local pressedReal = 0 -- os.clock() of the dig bar's press (the shovel drop's "tap to reveal" measure)
local digReal = 0 -- os.clock() of the DIG press that started this dive (the drop's "bar" beat)
local LV = GameConfig.Levels -- three levels per biome (Max, 2026-12-02)
local levelBest = 0 -- the record depth when this dive started: reaching a level deeper than it gets a small cue
local cuedLevel = 0 -- biome x 10 + level the floor was last in (0 = not yet looked at)
local struck: any = nil -- the server's own strike of a shovel drop (its time-out): Dive.Struck
local dropEnded: any = nil -- ending A's Dive.Ended, kept until the show is over (the animal still rides back up)
local snacksShown = false -- the dig bar shows the snack bar (a throw, ending A, while the bar charges)
local buying = false -- the snack bar's BUY was tapped: this throw is dropped and the shop opens
local snackBusy = false -- a Gear.ArmSnack request is on its way
-- The guide slice of S3 (2026-12-12): while the first-minute guide runs its first steps (GuideController), the guide's
-- line replaces the prompt line, the dig bar coaches the throw (DigCharge's coach: "TAP AT THE TOP!", an early tap
-- forgiven) and no snack bar shows (nothing paid while the guide runs; GUI round 29).
local guided = false

-- S3 (2026-12-07): the styled HUD's DIG (Gui/Hud through HudScreen) is bound with BindButton and does what the greybox
-- action button does; OnAction hands it the button's job after every refresh. The greybox button hides then.
local actionHook: ((any) -> ())? = nil
local styledButton: GuiObject? = nil
local pressInput: InputObject? = nil -- the touch or click holding a DIG button
local worldPress = false -- left mouse, E or gamepad X / R2 held outside the UI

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

-- The same zone the server checks for a dive's start: in the pit, on or just above the resting floor.
local function inPit(): boolean
	local root = rootPart()
	if not root then
		return false
	end
	local rest = World.restY()
	local y = root.Position.Y
	return y >= rest - P.startBelow and y <= rest + P.startHeight and PitGeometry.inside(World.pit(), root.Position, P.edgeMargin)
end

local function rows(): { any }
	return World.rows()
end

local function metres(studs: number): string
	return string.format("%.1f m", studs * GameConfig.Depth.metresPerStud)
end

---------------------------------------------------------------------------
-- Prompts and button labels
---------------------------------------------------------------------------

-- The HUD wears the colour of the ground you are in: the biome's dig colour from the world.
local function layerColour(layer: any): Color3
	return Ui.rgb(layer.color)
end

-- The deepest biome the player's Dig Power has opened (the server works it out; Q18).
local function openLayer(): number
	return attr("OpenLayer", 1)
end

local function maxTarget(): number
	return math.min(openLayer(), #rows())
end

local function target(): number
	if attr("Dives", 0) == 0 then
		return 1 -- the first dive always starts at the top (the server's rule too)
	end
	return math.clamp(chosenTarget or maxTarget(), 1, maxTarget())
end

-- The next biome to open, or nil when every biome is open.
local function nextLayer(): any?
	local layer = rows()[openLayer() + 1]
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

-- Dens of this dive still ahead of the digger in the deepest open biome (for the "hard rock below" hint).
local function densLeft(): number
	local depth = attr("Depth", 0)
	local count = 0
	for _, den in dens do
		if den.depth > depth + 1e-6 then
			count += 1
		end
	end
	return count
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
	local here = inPit()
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
		if recharge > H.rechargeFrom and here then -- longer than the normal cooldown: the rope was pulled early
			text = `Lantern recharging: {math.ceil(recharge)} s`
		elseif hint == "dive" and rows()[openLayer()] then
			-- a pick of a shallower biome stays when a new one opens (the biome picker): say where the new one is
			text = if stickyPick and target() < maxTarget() then `{rows()[openLayer()].name} is open! Pick it in DIG TO` else `Dig down to {rows()[openLayer()].name}!`
		elseif hint == "train" and upcoming then
			text = `Train at the boulder to open {upcoming.name}`
		elseif animals < 3 then
			text = if here then "Tap DIG!" else "Jump into the pit to dig"
		end
	elseif state == "Charging" then
		label = "TAP!"
	elseif state == "Riding" or state == "Reveal" or state == "Starting" or state == "Dropping" then
		label = "..."
	elseif state == "Diving" then
		if gate > 0 then
			label = "COAX"
			if animals == 0 then
				text = "Something is in there! Tap to coax it out"
			end
		else
			label = "DIG"
			-- The last stretch of the deepest open biome: nothing left to catch, and the floor ends the dive.
			if upcoming and attr("Layer", 1) == openLayer() and densLeft() == 0 then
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
	if guided and not (promptNote and os.clock() < promptNoteUntil) then
		text = nil -- the guide's own line says it (a refusal still shows)
	end
	HudController.SetPrompt(text)
	actionButton.Text = label
	actionButton.Visible = state ~= "Dropping" and styledButton == nil
	local hook = actionHook
	if hook then
		hook({ state = state, label = label, atStation = atStation, smash = smash, near = here, gate = gate, ready = attr("DataReady", false) == true })
	end
	actionMain.Visible = atStation
	actionSub.Visible = atStation
	actionButton.BackgroundColor3 = if state == "Ring" or state == "Charging" then Color3.fromRGB(80, 190, 110)
		elseif state == "Diving" and gate > 0 then Color3.fromRGB(90, 130, 220)
		elseif atStation then stationColour
		elseif state == "Idle" and not here then Color3.fromRGB(110, 110, 120)
		else Color3.fromRGB(240, 150, 40)
	local layer = rows()[target()]
	-- the DIG TO picker was shelved with ending A (GUI round 21); the styled HUD leaves it out, so a throw goes to the
	-- deepest open biome
	targetFrame.Visible = state == "Idle" and not atStation and attr("Dives", 0) > 0 and layer ~= nil and styledButton == nil
	if layer then
		targetLabel.Text = if flashText and os.clock() < flashUntil then flashText else `Dig to: {layer.name}`
		targetFrame.BackgroundColor3 = layerColour(layer) -- the picker wears the colour of the biome it points at
	end
	skipButton.Visible = state == "Diving" and gate > 0
	surfaceButton.Visible = state == "Diving" or state == "Ring"
	diveFrame.Visible = state == "Diving" or state == "Ring" or state == "Riding" or state == "Reveal"
	SmashController.SetHint(state == "Idle" and hint == "train" and smash == "Off" and not guided) -- no TRAIN marker in the guide (round 29)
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
-- Dens and reveals
---------------------------------------------------------------------------

local function addDens(list: { any })
	for _, den in list do
		dens[den.i] = { depth = den.d, rarity = den.r }
	end
end

local function rarityColour(rarity: string): Color3
	local def = GameConfig.Rarities[rarity]
	return if def then Ui.rgb(def.color) else Color3.new(1, 1, 1)
end

-- Plays the reveals the server has sent, one after another (state Reveal: no digging meanwhile).
local function playReveals()
	while #pendingReveals > 0 and (state == "Diving" or state == "Riding" or state == "Reveal") do
		local index = table.remove(pendingReveals, 1) :: number
		setState("Reveal")
		held = false -- the held dig button must not keep swinging under the shot
		if not RevealController.Play(index, FloorController.OwnFloor()) then
			HudController.Banner(RevealController.Name(index), Color3.new(1, 1, 1), 2.5)
			task.wait(GameConfig.Reveal.seconds)
		end
		if state == "Reveal" then
			setState("Diving")
		end
	end
end

---------------------------------------------------------------------------
-- Dive
---------------------------------------------------------------------------

-- The wind-up: no walking or jumping while the dig bar charges (the server also checks the pit again at the strike,
-- and the ride goes straight down from where the character stands). Returns a function that puts them back.
local function lockMoves(): () -> ()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return function() end
	end
	local walk, jumpPower, jumpHeight = humanoid.WalkSpeed, humanoid.JumpPower, humanoid.JumpHeight
	humanoid.WalkSpeed, humanoid.JumpPower, humanoid.JumpHeight = 0, 0, 0
	return function()
		if humanoid.Parent then
			humanoid.WalkSpeed, humanoid.JumpPower, humanoid.JumpHeight = walk, jumpPower, jumpHeight
		end
	end
end

-- The snack bar's state for the dig bar (Gui/DigCharge setSnacks), from the server's attributes: the coin snacks owned
-- (SnackStock_<id>), which one is armed (Snack + SnackArmed) and the Rainbow Cake (both stacks shown as one slot; the
-- free ones are armed first). Roblox's price comes from the shop; a restricted account (PaidRandomAllowed false) gets no
-- Robux path, so DigCharge shows the cake only while some are owned.
local function snackBar(): any
	local R = GameConfig.RainbowCake
	local snacks = {}
	for _, id in GameConfig.SnackOrder do
		local count = attr(`SnackStock_{id}`, 0)
		if id ~= "None" and count > 0 then
			table.insert(snacks, { id = id, icon = `snack_{id}`, count = count, luck = GameConfig.Snacks[id].luck or 1 })
		end
	end
	local current = attr("Snack", "None")
	local armed: string? = nil
	if attr("SnackArmed", false) == true and current ~= "None" then
		armed = if current == R.freeId or current == R.paidId then R.paidId else current
	end
	return {
		snacks = snacks,
		armed = armed,
		rainbow = {
			id = R.paidId,
			icon = `snack_{R.paidId}`,
			count = attr(`SnackStock_{R.freeId}`, 0) + attr(`SnackStock_{R.paidId}`, 0),
			luck = GameConfig.Snacks[R.paidId].luck,
			price = ShopController.CakePrice(),
			restricted = attr("PaidRandomAllowed", false) ~= true,
			maxBar = GameConfig.Snacks[R.paidId].perfectBar == true,
		},
	}
end

-- Redraws the snack bar while it is shown (an attribute changed: armed, a count, the policy).
local function refreshSnacks()
	if snacksShown and bar then
		bar.setSnacks(snackBar())
	end
end

-- A snack tapped on the bar: arm it for this throw, or disarm the armed one. The server checks stock and state.
local function armSnack(id: string)
	if snackBusy or not snacksShown then
		return
	end
	local R = GameConfig.RainbowCake
	local current = attr("Snack", "None")
	local armedNow = attr("SnackArmed", false) == true
	local want: string
	if id == R.paidId then
		local cakeArmed = armedNow and (current == R.freeId or current == R.paidId)
		want = if cakeArmed then "None" elseif attr(`SnackStock_{R.freeId}`, 0) > 0 then R.freeId else R.paidId
	else
		want = if armedNow and current == id then "None" else id
	end
	snackBusy = true
	local result = Net.Request("Gear.ArmSnack", want)
	snackBusy = false
	if not result.ok then
		HudController.Banner(Feedback.Text(result.code), Color3.fromRGB(255, 150, 120), 1.5)
	end
	refreshSnacks()
end

-- Waits for the dig bar's press (or for the server's time-out, which strikes for us: Charging goes false; or for the
-- snack bar's BUY, which has already sunk the bar).
local function waitForPress(): (boolean, number?)
	local pressedAt: number? = nil
	local done = false
	local connection = barPressed.Event:Connect(function(seconds: number?)
		pressedAt = seconds
		pressedReal = os.clock()
		done = true
	end)
	local deadline = os.clock() + GameConfig.DigBar.timeoutSeconds + 2
	while not done and os.clock() < deadline do
		if attr("Charging", false) ~= true or buying then
			break -- the server struck without us (its time-out), or BUY dropped the throw
		end
		RunService.Heartbeat:Wait()
	end
	connection:Disconnect()
	return done, pressedAt
end

local onEnded: (result: { [string]: any }) -> () -- below; runDrop passes ending A's end on to it

-- The shovel drop (GameConfig.Drop): the show instead of the ride. Ending A: the tap that keeps the animal ends the
-- dive (Drop.Done; the server banks it and sends Dive.Ended). Ending B: you land on your floor down there and the dig
-- goes on as in step 1.
local function runDrop(data: any)
	setState("Dropping")
	held = false
	dropEnded = nil
	FloorController.Finish() -- the show draws its own crusts and landing; your floor comes back down there (B)
	Sfx.music(false)
	local unlock = lockMoves()
	DropController.Dig(data.target or target()) -- the server's time-out struck for us: the dig moment plays here (once per throw)
	local ending = data.drop.ending
	local keptSent = false
	local played = DropController.Play(data, {
		tappedAt = if pressedReal > 0 then pressedReal else nil,
		digAt = digReal,
		look = if ending == "B" then GameConfig.Drop.floorLook else FloorController.Look(), -- ending B digs on the ground
		arrive = function()
			FloorController.SetLookOverride(GameConfig.Drop.floorLook)
			FloorController.Begin()
			FloorController.Ride(data.startDepth or data.drop.depth, 0)
		end,
		-- A: the animal starts its ride back up: the server banks it and ends the dive now, so the next throw is
		-- ready by the time it lands beside you
		kept = function()
			keptSent = true
			task.spawn(Net.Request, "Drop.Done")
		end,
	})
	unlock()
	if ending == "A" then
		if not keptSent and state == "Dropping" then
			Net.Request("Drop.Done")
		end
		local result = dropEnded
		dropEnded = nil
		if state == "Dropping" then
			setState("Idle")
		end
		if result then
			onEnded(result)
		end
		return
	end
	if state ~= "Dropping" then
		return -- the dive ended meanwhile (Dive.Ended took over)
	end
	if not played then
		return
	end
	Net.Request("Drop.Done") -- a skipped show lands early: the swings and the lantern start now
	diveSeconds = data.seconds or diveSeconds
	addDens(data.dens or {})
	hint = nil
	lastSwing = 0
	FloorController.Follow()
	setState("Diving")
	playReveals()
end

local function startDive()
	digReal = os.clock()
	levelBest = attr("RecordDepth", 0)
	cuedLevel = 0
	setState("Starting")
	-- A tap inside the short rest after a dive waits out the rest of it and then starts, instead of a "Busy" reply that
	-- locked DIG for H.refusalSeconds (Max's phone test, 2026-12-18). The early-rope lock (longer than H.rechargeFrom)
	-- is still refused with its own line below. One retry covers the client's and the server's clocks not quite agreeing.
	local function restLeft(): number
		return attr("DiveReadyAt", 0) - Workspace:GetServerTimeNow()
	end
	local rest = restLeft()
	if rest > 0 and rest <= H.rechargeFrom then
		task.wait(rest + H.readyMargin)
	end
	local result = Net.Request("Dive.Start", target())
	if not result.ok and result.code == "Busy" then
		rest = restLeft()
		if rest <= H.rechargeFrom then
			task.wait(math.max(rest, 0) + H.readyMargin)
			result = Net.Request("Dive.Start", target())
		end
	end
	if not result.ok then
		local text = MESSAGES[result.code] or Feedback.Text(result.code)
		local left = attr("DiveReadyAt", 0) - Workspace:GetServerTimeNow()
		if result.code == "Busy" and left > H.rechargeFrom then
			-- After pulling the rope early, the next dive waits for the rest of that lantern (no free re-rolls).
			text = `Your lantern is recharging: {math.ceil(left)} s`
		end
		if result.code == "BackpackFull" then
			ThrowStandIns.BackpackFull(result.data) -- names the weakest animal on its SELL button (D1)
		end
		showPromptNote(text, H.refusalSeconds)
		task.wait(H.refusalSeconds)
		setState("Idle")
		return
	end
	table.clear(dens)
	table.clear(pendingReveals)
	struck = nil
	pressedReal = 0
	FloorController.Begin()
	-- The dig bar: the server's numbers, and the same curve the server judges with.
	local B = result.data.bar
	setState("Charging")
	if result.data.drop == "A" or result.data.drop == "B" then
		DropController.Windup(true, target()) -- the camera in front of you, the shovel big in your hand; the dig clip loads
	end
	-- D1: snacks are armed at the bar, for one throw (ending A); setSnacks comes before start (DigCharge)
	buying = false
	local coached = guided -- the guide's first throw (GuideController): coach the bar, no snack bar
	snacksShown = result.data.drop == "A" and not coached
	bar.setSnacks(if snacksShown then snackBar() else nil)
	bar.start({
		coach = if coached then { forgive = true } else nil, -- G35: TAP AT THE TOP!, an early tap is NOT YET!
		zones = B.zones,
		swing = B.swing,
		startDelay = B.startDelay,
		auto = B.auto,
		heightAt = function(t: number): number
			return DigBarMath.heightAt(B.swing, t)
		end,
		format = function(studs: number): string
			return `+{math.max(1, math.floor(studs * GameConfig.Depth.metresPerStud + 0.5))} m`
		end,
		caption = if result.data.drop == "A" or result.data.drop == "B" then "THROW" else "HEAD START",
	})
	local unlock = lockMoves()
	ThrowStandIns.Charging(true)
	local pressed, seconds = waitForPress()
	ThrowStandIns.Charging(false)
	snacksShown = false
	unlock()
	if buying then
		-- the snack bar's BUY (the Rainbow Cake with none left): the bar has sunk; drop this throw (nothing was rolled
		-- or taken) and show the cake in the shop, its effect and odds before Roblox's prompt
		buying = false
		Net.Request("Dive.Surface")
		DropController.Windup(false)
		FloorController.Finish()
		setState("Idle")
		ShopController.OpenCake()
		return
	end
	if state ~= "Charging" then
		DropController.Windup(false)
		return -- the dive ended meanwhile (rope, reset)
	end
	if pressed and (result.data.drop == "A" or result.data.drop == "B") then
		DropController.Dig(target()) -- the dig clip and cinematic from the press, while the strike goes out; the throw waits for its hit
	end
	local strike = if pressed then Net.Request("Dive.Strike", seconds) else nil
	local data: any = nil
	if strike and strike.ok then
		data = strike.data
	elseif attr("Charging", false) ~= true and attr("Diving", false) == true and (result.data.drop == "A" or result.data.drop == "B") then
		-- The server's time-out struck a shovel drop: its reply comes as Dive.Struck (wait a moment for it).
		local waitUntil = os.clock() + 2
		while not struck and os.clock() < waitUntil do
			task.wait(0.05)
		end
		data = struck
		if not data then
			Net.Request("Dive.Surface")
			bar.hide()
			DropController.Windup(false)
			FloorController.Finish()
			setState("Idle")
			return
		end
	elseif attr("Charging", false) ~= true and attr("Diving", false) == true then
		-- The server's time-out struck as BAD, or our own strike lost that race: its dens come by Dive.Dens, and the
		-- ride and the lantern are read from what the server published (S1 review).
		local depth = attr("Depth", 0)
		local index = attr("Layer", 1)
		local left = attr("DiveEndsAt", 0) - Workspace:GetServerTimeNow()
		data = {
			startDepth = depth,
			rideSeconds = if index > 1 then GameConfig.Dive.rideSeconds elseif depth > 0 then GameConfig.Dive.headStartRideSeconds else 0,
			dens = {},
			seconds = if left > 0 then left else diveSeconds,
			target = index,
		}
	else
		if strike and strike.code == "TooFar" then
			showPromptNote(MESSAGES.TooFar, H.refusalSeconds) -- left the pit while the bar charged
		end
		Net.Request("Dive.Surface") -- the strike failed: drop the dive
		bar.hide()
		DropController.Windup(false)
		FloorController.Finish()
		setState("Idle")
		return
	end
	if data.drop then
		runDrop(data)
		return
	end
	diveSeconds = data.seconds or diveSeconds
	addDens(data.dens or {})
	Sfx.music(false)
	-- One banner for the destination and the snack.
	local parts: { string } = {}
	if data.target and data.target > 1 and rows()[data.target] then
		table.insert(parts, `Digging to {rows()[data.target].name}`)
	end
	if data.snack and data.snack ~= "None" then
		local snack = GameConfig.Snacks[data.snack]
		table.insert(parts, `{if #parts > 0 then "using" else "Using"} your {snack and snack.name or data.snack}`)
	end
	if #parts > 0 then
		HudController.Banner(table.concat(parts, "  -  "), Color3.new(1, 1, 1), H.diveBannerSeconds)
	end
	hint = nil
	lastSwing = 0
	local ride = data.rideSeconds or 0
	if ride > 0 then
		setState("Riding")
		FloorController.Ride(data.startDepth or 0, ride)
		if state ~= "Riding" then
			return -- the dive ended during the ride (rope, reset)
		end
	else
		FloorController.Follow()
	end
	setState("Diving")
	playReveals()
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
			dens[current.index] = nil
			local at = FloorController.RemoveDen(current.index)
			Sfx.play("Catch")
			local caught = result.data.animal
			if at then
				Juice.sparkle(at, rarityColour(caught.rarity), 14)
				-- The animal itself pops out of the den, facing the camera, then goes into the cage.
				local model = AnimalModels.make(caught.species, caught.mutation, caught.size)
				if model then
					local longest = math.max(model.Size.X, model.Size.Y, model.Size.Z)
					if longest > ArtConfig.Animals.popMax then -- a showpiece is shown smaller as it comes out
						model.Size *= ArtConfig.Animals.popMax / longest
					end
					local camera = Workspace.CurrentCamera
					local toCamera = if camera then (camera.CFrame.Position - at) * Vector3.new(1, 0, 1) else Vector3.new(0, 0, -1)
					local facing = if toCamera.Magnitude > 1e-3 then toCamera.Unit else Vector3.new(0, 0, -1)
					Juice.popOut(model, at, AnimalModels.facing(facing), rootPart(), ArtConfig.Animals.popSeconds)
				end
			end
			HudController.Reveal(caught, `In the cage: {result.data.carried} / {result.data.capacity}`)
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
	if not attr("DataReady", false) or state == "Riding" or state == "Reveal" or state == "Starting" or state == "Dropping" then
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
		elseif inPit() then
			task.spawn(startDive)
		else
			refresh()
		end
	elseif state == "Charging" then
		bar.press() -- the bar's own pressed event tells the server (a press before the marker moves is ignored)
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

onEnded = function(result: { [string]: any })
	if result.reason == "Drop" and state == "Dropping" then
		dropEnded = result -- the show finishes first (the animal rides back up to you); runDrop passes it on
		return
	end
	promptNote = nil -- a refusal from the dive must not outlive it
	local text = END_TEXT[result.reason] or "Up you go!"
	local dropped = result.reason == "Drop" -- the shovel drop's ending A: you never left the rim
	if result.reason == "Limit" then
		-- The floor of the deepest open biome: only training opens the next one (Q18).
		local locked = rows()[(result.open or openLayer()) + 1]
		-- the server names the next level to open (Max's levels: "Crystal Falls II")
		local nextName = result.next or (locked and locked.name)
		text = if nextName then `Too hard! Train at your boulder to open {nextName}.` else "Too hard! Train at your boulder."
		Sfx.play("Refused")
	end
	if not dropped then
		Sfx.play("Winch")
	end
	hideRing()
	table.clear(pendingReveals)
	setState("Ascending")
	if not dropped then
		HudController.Banner(text, Color3.new(1, 1, 1), 1.6)
	end
	task.spawn(function()
		FloorController.ClearDens()
		if not dropped then
			FloorController.Ride(0, math.max((result.ascendSeconds or GameConfig.Dive.ascendSeconds) - 0.3, 0.5), "hold")
		end
		table.clear(dens)
		local haul = result.haul or {}
		local upcoming = nextLayer()
		-- Entries with a heldId did not fit (the plot-full panel offers them next), so they are not counted as banked.
		local banked, waiting, packed = 0, 0, 0
		for _, entry in haul do
			if entry.heldId then
				waiting += 1
			else
				banked += 1
				if entry.toPack then
					packed += 1 -- D1: no plot spot was free, so it waits in the backpack
				end
			end
		end
		local function animals(n: number): string
			return `{n} {if n == 1 then "animal" else "animals"}`
		end
		if waiting > 0 then
			local line = if banked > 0 then `{animals(banked)} for your plot - {waiting} did not fit` else `Plot full! {animals(waiting)} did not fit`
			HudController.Banner(line, Color3.fromRGB(255, 220, 140), 2.5)
		elseif banked > 0 and packed == banked then
			HudController.Banner(`{animals(packed)} to your backpack (plot full)`, Color3.fromRGB(255, 220, 140), 2.5)
		elseif banked > 0 and packed > 0 then
			HudController.Banner(`{animals(banked - packed)} for your plot, {packed} to your backpack`, Color3.fromRGB(150, 235, 150), 2.5)
		elseif banked > 0 then
			HudController.Banner(`{animals(banked)} for your plot!`, Color3.fromRGB(150, 235, 150), 2.5)
		elseif upcoming then
			local more = math.max(0, upcoming.powerRequired - attr("DigPower", 0))
			HudController.Banner(`Train {Ui.number(more)} more Dig Power to open {upcoming.name}`, Color3.fromRGB(200, 200, 255), 2)
		else
			HudController.Banner(`Reached {metres(result.depth or 0)}`, Color3.new(1, 1, 1), 2)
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
	end

	local current = ring
	if current and not current.done then
		local elapsedMs = (now - current.startedAt) * 1000
		local scale = CoaxMath.ringScale(elapsedMs, current)
		ringCircle.Size = UDim2.fromScale(scale, scale)
		local close = math.abs(elapsedMs - current.durationMs) <= current.windowMs
		-- Inside the window the whole ring changes (stroke colour and thickness, fill) and the snack brightens.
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

	-- A level reached for the first time gets a small cue (the biome's own first entry gets the world's reveal).
	if state == "Diving" and LV.cue then
		local depth = attr("Depth", 0)
		local index = attr("Layer", 1)
		local row = rows()[index]
		if row then
			local level = LevelMath.at(row, depth, LV.count)
			local key = index * 10 + level
			if key > cuedLevel then
				local from = LevelMath.bounds(row, LV.count)[level].from
				if cuedLevel > 0 and level > 1 and from >= levelBest - 1e-6 then
					HudController.Banner(`{row.name} {LevelMath.roman(level)}!`, layerColour(row):Lerp(Color3.new(1, 1, 1), 0.5), 1.4)
				end
				cuedLevel = key
			end
		end
	end

	if diveFrame.Visible then
		local depth = attr("Depth", 0)
		local layer = rows()[attr("Layer", 1)]
		depthLabel.Text = `{metres(depth)}   {if layer then `{layer.name} {LevelMath.roman(LevelMath.at(layer, depth, LV.count))}` else ""}`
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
end

-- Press and hold on `button` does what DIG does (touch or left mouse). The greybox button is bound in Start; S3's
-- styled DIG is bound by HudScreen.
function DiveController.BindButton(button: GuiObject)
	button.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			pressInput = input
			setHeld(true, "button")
		end
	end)
end

-- S3: the styled HUD's DIG takes the greybox button's place. `onAction` gets the button's job after every refresh:
-- { state, label, atStation, smash, near (in the pit), gate, ready }. The hold-to-smash halo moves behind `button`.
function DiveController.UseStyledButton(button: GuiObject, onAction: (any) -> ())
	styledButton = button
	actionHook = onAction
	DiveController.BindButton(button)
	if halo then
		halo.AnchorPoint = Vector2.new(0.5, 0.5)
		halo.Position = UDim2.fromScale(0.5, 0.5)
		halo.Size = UDim2.fromScale(1.15, 1.15)
		halo.SizeConstraint = Enum.SizeConstraint.RelativeYY
		halo.ZIndex = 0
		halo.Parent = button.Parent
	end
	refresh()
end

-- The biome picker (S3, 2026-12-07; GUI round 32, Max approved G38): the biome the next throw goes to (1 until the
-- first throw, as the server does) and the deepest open one.
function DiveController.Target(): number
	return target()
end

function DiveController.Deepest(): number
	return maxTarget()
end

-- A pick (the biome picker): `index` stays the target for the session, also when a new biome opens (Dive.Start clamps
-- it to the open ones; a rebirth clamps it the same way). nil: follow the deepest open biome again (ALWAYS DEEPEST).
function DiveController.SetTarget(index: number?)
	chosenTarget = index
	stickyPick = index ~= nil
	refresh()
end

-- The dive's state now ("Idle", "Charging", "Riding", "Dropping", "Diving", ...).
function DiveController.State(): string
	return state
end

-- The player stands in the pit (where DIG starts a throw).
function DiveController.InPit(): boolean
	return inPit()
end

-- The guide slice of S3: GuideController turns this on while the guide's first steps run (the prompt line goes quiet,
-- the next dig bar is coached and shows no snack bar).
function DiveController.SetGuided(on: boolean)
	if guided ~= on then
		guided = on
		refresh()
	end
end

-- The dig bar (Gui/DigCharge's object: root, elapsed, timeFor, ...), for the guide's hand on the first throw.
function DiveController.Bar(): any
	return bar
end

function DiveController.Start()
	local gui = Ui.screen("Dive", 2)

	-- The dig bar (the approved GUI's DigCharge, round 15/16) in a gui of its own.
	local barGui = Instance.new("ScreenGui")
	barGui.Name = "DigBar"
	barGui.ResetOnSpawn = false
	barGui.DisplayOrder = 6
	barGui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	barGui.Parent = player:WaitForChild("PlayerGui")
	bar = DigCharge.new(barGui)
	Device.Watch(function()
		bar.layout(Device.Profile(barGui))
	end, { barGui })
	bar.pressed.Event:Connect(function(result: any)
		barPressed:Fire(if type(result) == "table" then result.t else nil)
	end)
	-- The snack bar (round 22c): a tap arms or disarms; BUY ends the wait above (the bar has already sunk).
	bar.snackPressed.Event:Connect(function(id: any)
		if type(id) == "string" then
			armSnack(id)
		end
	end)
	bar.buyPressed.Event:Connect(function()
		if snacksShown then
			buying = true
		end
	end)
	for _, name in { "Snack", "SnackArmed", "PaidRandomAllowed" } do
		player:GetAttributeChangedSignal(name):Connect(refreshSnacks)
	end
	player.AttributeChanged:Connect(function(name: string)
		if string.sub(name, 1, 11) == "SnackStock_" then
			refreshSnacks()
		end
	end)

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
	-- Target biome: two arrows and the biome's name above the action button.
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
			-- The next biome is still closed: say what opens it (Q18).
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
		if not stickyPick then
			chosenTarget = nil -- a new deepest biome (or a rebirth): follow it
		end
		if type(lastOpen) == "number" and type(open) == "number" and open > lastOpen then
			hint = "dive"
		end
		lastOpen = open
		refresh()
	end)

	surfaceButton = Ui.button({ Name = "Surface", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(0.97, 0.34), Size = UDim2.fromScale(0.12, 0.06), Text = "Pull up", BackgroundColor3 = Color3.fromRGB(236, 170, 80), Visible = false }, gui)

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
	DiveController.BindButton(actionButton)
	-- Anywhere else: left mouse, E, gamepad X / R2 (never while typing or on other UI).
	UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		if not processed and isActionInput(input) then
			worldPress = true
			setHeld(true, if input.UserInputType == Enum.UserInputType.MouseButton1 then "mouse" else "key")
		end
	end)
	UserInputService.InputEnded:Connect(function(input: InputObject)
		local holding = pressInput
		if holding and (input == holding or input.UserInputType == holding.UserInputType) then
			pressInput = nil
			if not worldPress then
				setHeld(false, "button")
			end
		elseif worldPress and isActionInput(input) then
			worldPress = false
			if not pressInput then
				setHeld(false, "key")
			end
		end
	end)
	skipButton.Activated:Connect(function()
		local gate = attr("Gate", 0)
		if state == "Diving" and gate > 0 then
			Net.Send("Den.Skip", gate)
			dens[gate] = nil
			FloorController.RemoveDen(gate)
		end
	end)
	surfaceButton.Activated:Connect(function()
		if state == "Diving" or state == "Ring" then
			Net.Request("Dive.Surface")
		end
	end)

	Net.On("Dive.Dens", addDens)
	Net.On("Dive.Struck", function(data: any)
		struck = data
	end)
	Net.On("Dive.Ended", function(result: { [string]: any })
		if state == "Charging" then
			bar.hide()
		end
		onEnded(result)
	end)
	Net.On("Dive.Reveal", function(index: number)
		table.insert(pendingReveals, index)
		if state == "Diving" then
			task.spawn(playReveals)
		end
	end)

	player:GetAttributeChangedSignal("Gate"):Connect(function()
		local gate = attr("Gate", 0)
		if gate > 0 and (state == "Diving" or state == "Reveal") then
			Sfx.play("DenStop")
			local den = dens[gate]
			FloorController.ShowDen(gate, rarityColour(if den then den.rarity else "Common"))
		end
		refresh()
	end)
	player:GetAttributeChangedSignal("Animals"):Connect(refresh)
	player:GetAttributeChangedSignal("Dives"):Connect(refresh)
	player:GetAttributeChangedSignal("DataReady"):Connect(refresh)
	-- Leaving the dive another way (death, the server dropping a dig bar): back to idle.
	player:GetAttributeChangedSignal("Diving"):Connect(function()
		if attr("Diving", false) ~= true and (state == "Charging" or state == "Starting") then
			bar.hide()
			DropController.Windup(false)
			setState("Idle")
		end
	end)
	-- The boulder controls follow the server's smash state, the boulder, coins and the input kind.
	for _, name in { "SmashState", "BoulderTier", "Coins" } do
		player:GetAttributeChangedSignal(name):Connect(refresh)
	end
	UserInputService.LastInputTypeChanged:Connect(function()
		refresh()
	end)
	player:GetAttributeChangedSignal("Layer"):Connect(function()
		local index = attr("Layer", 1)
		local layer = rows()[index]
		local seen = string.split(tostring(attr("SeenBiomes", "")), ",")
		-- Entering a biome seen before: its name and a rumble (a first entry gets the reveal instead).
		if layer and index > 1 and table.find(seen, tostring(index)) and (state == "Diving" or state == "Ring") then
			HudController.Banner(layer.name, layerColour(layer):Lerp(Color3.new(1, 1, 1), 0.4), 2)
			Sfx.play("LayerBreak")
			Sfx.play("LayerRumble")
		end
	end)

	local nextRefresh = 0
	RunService.RenderStepped:Connect(function()
		frame()
		local now = os.clock()
		if state == "Idle" and now >= nextRefresh then
			nextRefresh = now + 0.2
			refresh() -- "in the pit" changes as the player walks
		end
	end)
	refresh()
end

return DiveController
