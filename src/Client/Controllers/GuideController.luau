--!strict
-- Dig for Animals: GuideController (client)
-- Install: StarterPlayerScripts/Client/Controllers/GuideController (ModuleScript)
--
-- The first-minute guide in the game (GUI rounds 29 and 30, Max approved the set as G35 on 2026-12-06). This is the
-- guide slice of S3 (Max: "Yes, start the slice", 2026-12-12): the first three steps only, then it stops and the
-- whole HUD comes back:
--   first_go     out of the pit: the line JUMP IN THE PIT! and the gold arrow over the pit (the edge arrow when it is
--                off screen); no HUD at all.
--   first_dig    in the pit: TAP DIG! (PRESS E TO DIG! / PRESS X TO DIG!); only DIG on the HUD; the hand taps DIG (on
--                keyboards its E chip, which dips; on a gamepad no glove) under the spotlight.
--   first_throw  the dig bar is up: no line (the bar's coached TAP AT THE TOP! is the line); the hand taps DIG from
--                above in the bar's time and keeps off the bar; no spotlight. An early tap is NOT YET! (DigCharge).
--   (the show)   nothing: the reveal is the reward. The first throw cannot be skipped or hurried (server's rule).
-- Which step shows comes from GuideMath.first on the server's state (DataReady, Dives, GuideDone) and the dive's
-- (DiveController.State, InPit). A profile whose first throw is banked (Dives > 0) or whose saved steps say so never
-- sees these steps again (GuideService saves them; Max: "Yes, save progress").
-- Roblox's own touch controls stay under the dim (Max, 2026-12-06: "Keep them dimmed").
-- Needs the styled HUD (GameConfig.Gui.styledHud); GameConfig.Guide.on = false turns the guide off.
-- Not in this slice: DIG AGAIN!, the BACKPACK FULL, MY ANIMALS, +3 SPOTS, EQUIP BEST and sell stand steps, and quiet
-- switches for server-wide announcements during the first throw.
-- Status: Run in Studio 2026-12-12 (desktop, keyboard, a fresh profile, twice): JUMP IN THE PIT! with the edge arrow and no HUD,
-- PRESS E TO DIG! with the dim and only DIG, the coached bar (PRESS E AT THE TOP!, early taps NOT YET!, no snack bar),
-- the show with no SKIP, then the whole HUD back and GuideDone = first_go,first_dig,first_throw. The glove and arrow
-- draw blank until Max uploads the icon atlas. Not run: touch, gamepad, a rejoin with a saved profile (Studio saves
-- nothing; the staging test covers it).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local GameShared = ReplicatedStorage:WaitForChild("Game")
local GameConfig = require(GameShared:WaitForChild("GameConfig")) :: any
local GuideMath = require(GameShared:WaitForChild("Pure"):WaitForChild("GuideMath"))

local DiveController = require(script.Parent.DiveController)
local HudScreen = require(script.Parent.HudScreen)
local Ui = require(script.Parent.Ui)
local World = require(script.Parent.World)

local Gui = script.Parent.Parent:WaitForChild("Gui")

local GuideController = {}

local player = Players.LocalPlayer
local CHECK_SECONDS = 0.1 -- how often the step is worked out (in the pit or not changes as the player walks)
-- over the panels (9, 10) and the toasts (11); its dim sits one under it (Gui/Guide)
local DISPLAY_ORDER = 20

local function attr(name: string, default: any): any
	local value = player:GetAttribute(name)
	return if value == nil then default else value
end

-- "touch", "gamepad" or "keyboard": which words and which pointer (DiveController reads input the same way).
local function inputKind(): string
	local last = UserInputService:GetLastInputType()
	if last == Enum.UserInputType.Touch then
		return "touch"
	elseif string.sub(last.Name, 1, 7) == "Gamepad" then
		return "gamepad"
	elseif last == Enum.UserInputType.Keyboard or string.sub(last.Name, 1, 5) == "Mouse" then
		return "keyboard"
	end
	return if UserInputService.TouchEnabled then "touch" else "keyboard"
end

local DIG_LINE = { touch = "Tap DIG!", keyboard = "Press E to dig!", gamepad = "Press X to dig!" }
-- The coach card (the GUI chat's first-minute build, 2026-12-18): the step count and one short reason under the line.
-- Two cards: the first throw keeps no line (a card at the top covered the dig bar's top on phones; the bar's own TAP AT
-- THE TOP! and the hand teach it).
local COACH = {
	first_go = { step = 1, of = 2, why = "Your first dig starts down there." },
	first_dig = { step = 2, of = 2, why = "Dig down to find your first animal!" },
}

function GuideController.Start()
	local G = GameConfig.Guide
	if not (G and G.on) then
		return
	end
	local hud = HudScreen.Hud()
	if not hud then
		return -- the greybox HUD: its prompt line stays the only help
	end
	local ok, Guide, Device, Theme = pcall(function()
		return require(Gui:WaitForChild("Guide")) :: any, require(Gui:WaitForChild("Device")) :: any, require(Gui:WaitForChild("Theme")) :: any
	end)
	if not ok then
		warn(`[GuideController] the guide could not be loaded (no guide): {Guide}`)
		return
	end

	local gui = Ui.screen("Guide", DISPLAY_ORDER)
	gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	local guide = Guide.new(gui)
	Device.Watch(function()
		guide.layout(Device.Profile(gui))
	end, { gui })

	-- the line keeps clear of the HUD's clusters (it drops under the coins card on phones when they are back)
	local topParts = {}
	for name, frame in hud.clusters do
		if name ~= "Dig" then
			table.insert(topParts, frame)
		end
	end
	guide.avoid(topParts)

	local keyText = hud.keys.Dig:FindFirstChild("Text")
	local shown = "" -- the step drawn now ("" = none yet)
	local shownInput = ""
	local finished = false

	local function finish()
		finished = true
		guide.clear()
		hud.setGuideFocus(false)
		hud.setOnly(nil)
		DiveController.SetGuided(false)
		if keyText and keyText:IsA("TextLabel") then
			keyText.Text = "E"
		end
	end

	local function draw(step: string, kind: string)
		guide.clear() -- one step at a time, no exits between them
		if step == "first_go" then
			hud.setOnly({})
			local pit = World.pit()
			guide.say("Jump in the pit!", COACH.first_go)
			guide.beacon(Vector3.new(pit.centre.X, World.restY() + G.beaconLift, pit.centre.Z), true)
		elseif step == "first_dig" then
			hud.setOnly({ "Dig" })
			guide.say(DIG_LINE[kind] or DIG_LINE.touch, COACH.first_dig)
			local key = hud.keys.Dig
			if keyText and keyText:IsA("TextLabel") then
				keyText.Text = if kind == "gamepad" then "X" else "E"
			end
			if kind ~= "touch" and key.Visible then
				-- the E (or X) chip: the glove taps it and it dips; on a gamepad no glove (a glove means touch); DIG lit
				-- round it
				local gamepad = kind == "gamepad"
				guide.point(key, nil, { dip = not gamepad, hand = not gamepad, read = true, spot = hud.buttons.Dig })
			else
				guide.point(hud.buttons.Dig)
			end
		elseif step == "first_throw" then
			hud.setOnly({ "Dig" })
			local bar = DiveController.Bar()
			if bar then
				-- the hand touches DIG as the marker passes the top (inside PERFECT), from above, off the bar; no
				-- spotlight (the bar has to stay bright too). Where DIG is hidden while the bar runs (mouse screens) the
				-- hand stays away and the bar's own line teaches.
				guide.keep({ bar.root })
				guide.point(hud.buttons.Dig, "above", {
					beat = { clock = bar.elapsed, period = GameConfig.DigBar.swingSeconds, contact = bar.timeFor(Theme.Motion.guide.contactH) },
					dim = false,
					hand = kind ~= "gamepad",
				})
			end
		end
		-- "quiet": the show, nothing drawn
	end

	-- nothing is drawn under the loading screen: wait for PLAY! (ReplicatedFirst/Loader sets LoadingDone), or at the
	-- latest the whole screen's time (GameConfig.Loading), so the guide starts even if the loader died
	local Lc = GameConfig.Loading
	local loadingCap = Lc.maxSeconds + Lc.playWaitSeconds + Lc.guideSlackSeconds
	local startedAt = os.clock()
	local function loadingUp(): boolean
		return player:GetAttribute("LoadingDone") ~= true and os.clock() - startedAt < loadingCap
	end

	local function check()
		if finished or loadingUp() then
			return
		end
		local step = GuideMath.first({
			on = true,
			ready = attr("DataReady", false) == true,
			dives = attr("Dives", 0),
			done = GuideMath.decode(player:GetAttribute("GuideDone")),
			state = DiveController.State(),
			inPit = DiveController.InPit(),
		})
		if step == nil then
			if attr("DataReady", false) == true and type(player:GetAttribute("GuideDone")) == "string" then
				-- loaded, and the first steps are done (now, or before this session): the slice ends here
				finish()
			end
			return
		end
		DiveController.SetGuided(true)
		local kind = inputKind()
		if step ~= shown or (kind ~= shownInput and step == "first_dig") then
			shown, shownInput = step, kind
			draw(step, kind)
		end
	end

	local acc = CHECK_SECONDS
	local connection: RBXScriptConnection? = nil
	connection = RunService.Heartbeat:Connect(function(dt: number)
		acc += dt
		if acc < CHECK_SECONDS then
			return
		end
		acc = 0
		check()
		if finished and connection then
			connection:Disconnect()
			connection = nil
		end
	end)
	-- a respawn: draw the step again from scratch
	player.CharacterAdded:Connect(function()
		if not finished then
			shown = ""
		end
	end)
end

return GuideController
