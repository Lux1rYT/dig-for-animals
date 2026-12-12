--!strict
-- Dig for Animals: SkyController (client)
-- Install: StarterPlayerScripts/Client/Controllers/SkyController (ModuleScript)
--
-- Round 27 (G31: Max approved the GUI chat's sky event screens, 2026-12-05; wired the same day on the master chat's
-- word, under Max's order to put every finished piece into the dev place). The GUI chat's sky pill (Gui/SkyBanner)
-- replaces SkyStandIn's greybox event line:
--   an event runs   its picture, the mutation in its colour with the boost ("GOLDEN x4"), the time left and a bar
--                   that drains with it (the time turns red in the last 30 seconds)
--   none runs       the next event's picture, "Next event" and the time until it starts
-- The GUI chat's Hud places the pill beside its depth gauge, but that Hud is not wired yet (phase S3). Until then the
-- pill has its own gui at the top left, where the stand-in line was, at the HUD scale (Gui/Device). Phones get the
-- narrow shape; wider screens get the wide one (the event's name on line 1) when the room left of the greybox top bar
-- allows it. Like the Hud's pill it hides while you dig (the drop's luck card carries the event's tag then) and while
-- an announcement shows (OddsScreens calls Covered).
-- Also the shared look of an event for the other round 27 screens (EventView): OddsScreens' event row and banner and
-- DropController's tag and badge.
-- GameConfig.SkyEvents.styled = false brings the stand-in line back (SkyStandIn reads it) and leaves this off.
-- Reads Shared/Sky and the player's attributes; decides nothing.
-- Status: run in Studio 2026-12-05 (desktop, play solo): the pill shows the next event (wide shape), Golden Hour forced
-- shows its running state with the draining bar, it steps aside under the banner and while you dig, and comes back.
-- Not run: a phone or tablet (the narrow shape), the urgent last 30 seconds. No picture shows until Max uploads.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameShared = ReplicatedStorage:WaitForChild("Game")
local GameConfig = require(GameShared:WaitForChild("GameConfig")) :: any
local Sky = require(GameShared:WaitForChild("Sky"))
local Ui = require(script.Parent.Ui)
local Gui = script.Parent.Parent:WaitForChild("Gui")

local SkyController = {}

-- where the pill sits in its gui (CoreUISafeInsets, as the stand-in's): pixels from the top left corner
local EDGE, TOP = 16, 8
-- the share of the screen's width the pill may take at the left: the greybox top bar spans the middle 36%
local ROOM_SHARE = 0.3
-- from this many units of room the pill takes its wide shape (the Hud's own rule, round 27)
local WIDE_ROOM = 240
-- the last seconds of an event, when its time turns red (SkyBanner's urgent)
local URGENT_SECONDS = 30

local player = Players.LocalPlayer
local pillFrame: Frame? = nil
local covered = false

local function mmss(seconds: number): string
	local s = math.max(0, math.floor(seconds))
	return string.format("%d:%02d", s // 60, s % 60)
end
SkyController.mmss = mmss

local function mutationColour(id: string): Color3
	for _, m in GameConfig.Mutations do
		if m.id == id and m.color then
			return Ui.rgb(m.color)
		end
	end
	return Color3.new(1, 1, 1)
end

function SkyController.Styled(): boolean
	return GameConfig.SkyEvents.styled == true
end

-- An event as the round 27 screens take it: { id, name, mutation, color, boost }. ev is a Sky.state() event, a
-- Den.GetOdds event or a strike reply's drop.event (each has id, name and mutation).
function SkyController.EventView(ev: any): any
	if type(ev) ~= "table" or type(ev.id) ~= "string" then
		return nil
	end
	return {
		id = ev.id,
		name = ev.name,
		mutation = ev.mutation,
		color = mutationColour(ev.mutation),
		boost = if type(ev.boost) == "number" then ev.boost else GameConfig.SkyEvents.boost,
	}
end

-- An announcement is showing (OddsScreens): the pill steps aside, as the Hud's does.
local coveredChanged = Instance.new("BindableEvent")
SkyController.CoveredChanged = coveredChanged.Event -- S3: the styled HUD covers its depth gauge and pill too
function SkyController.Covered(on: boolean)
	if covered ~= on then
		covered = on
		coveredChanged:Fire(on)
	end
end

-- The pixel row under the pill in its gui (SkyStandIn puts the Lucky Hour line there); nil: no pill.
function SkyController.Bottom(): number?
	local frame = pillFrame
	if not frame then
		return nil
	end
	return TOP + frame.AbsoluteSize.Y
end

-- The pill's state now (SkyBanner.State): the running event, or the next one.
local function pillState(state: any): any
	local ev = state.event
	if ev then
		local seconds = math.max(ev.endsAt - ev.startsAt, 1)
		return {
			event = SkyController.EventView(ev),
			time = mmss(ev.secondsLeft),
			left = math.clamp(ev.secondsLeft / seconds, 0, 1),
			urgent = ev.secondsLeft <= URGENT_SECONDS,
		}
	end
	local nx = state.nextEvent
	return { next = SkyController.EventView(nx), time = mmss(nx.secondsUntil) }
end

-- S3 (2026-12-07): with the styled HUD on, the Hud's own pill (beside its depth gauge) shows the sky and this module
-- builds none. The HUD reads the pill's state here: a key that changes when the event (or the next one) changes, and
-- SkyBanner's State.
function SkyController.PillState(): (string, any)
	local state = Sky.state()
	local key = if state.event then "e" .. state.event.id .. state.event.startsAt else "n" .. state.nextEvent.id .. state.nextEvent.startsAt
	return key, pillState(state)
end

function SkyController.IsCovered(): boolean
	return covered
end

local function styledHud(): boolean
	return GameConfig.Gui ~= nil and GameConfig.Gui.styledHud == true
end

function SkyController.Start()
	Sky.Start()
	if not SkyController.Styled() or styledHud() then
		return
	end
	local ok, err = pcall(function()
		local Device = require(Gui:WaitForChild("Device")) :: any
		local SkyBanner = require(Gui:WaitForChild("SkyBanner")) :: any
		local gui = Ui.screen("SkyPill", 7)
		local frame = Ui.make("Frame", { Name = "Sky", AnchorPoint = Vector2.new(0, 0), Position = UDim2.fromOffset(EDGE, TOP), BackgroundTransparency = 1 }, gui)
		local fit = Ui.make("UIScale", { Name = "Fit", Scale = 1 }, frame)
		local sky = SkyBanner.new(frame)
		pillFrame = frame

		Device.Watch(function()
			local p = Device.Profile(gui)
			local u = math.max(p.hud, 0.1)
			fit.Scale = u
			local room = (gui.AbsoluteSize.X * ROOM_SHARE - EDGE) / u
			local wide = p.kind ~= "phone" and room >= WIDE_ROOM
			sky.shape(wide, math.max(140, room))
		end, { gui })

		-- a full set() when the event (or the next one) changes; the time alone when its text changes
		local shownKey, shownTime = "", ""
		local acc = 1
		RunService.Heartbeat:Connect(function(dt: number)
			acc += dt
			if acc < 0.25 then
				return
			end
			acc = 0
			local state = Sky.state()
			local s = pillState(state)
			local key = if state.event then "e" .. state.event.id .. state.event.startsAt else "n" .. state.nextEvent.id .. state.nextEvent.startsAt
			if key ~= shownKey then
				shownKey, shownTime = key, s.time
				sky.set(s)
			elseif s.time ~= shownTime then
				shownTime = s.time
				sky.setTime(s.time, s.left, s.urgent)
			end
			-- hidden while you dig (the drop's readouts use the top of the screen) and under an announcement
			local digging = player:GetAttribute("Diving") == true or player:GetAttribute("Charging") == true or player:GetAttribute("DropPhase") ~= nil
			frame.Visible = not digging and not covered and sky.shown()
		end)
	end)
	if not ok then
		pillFrame = nil
		warn(`[SkyController] the sky pill could not be built (no pill; set GameConfig.SkyEvents.styled = false for the stand-in): {err}`)
	end
end

return SkyController
