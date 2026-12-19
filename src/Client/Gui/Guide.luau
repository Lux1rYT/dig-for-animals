--!strict
-- Dig for Animals: Gui/Guide
-- Install: StarterPlayerScripts/Client/Gui/Guide (ModuleScript)
--
-- The first minute's guide (draft; round 7, 2026-12-02; redone for the Shovel Drop throw loop in round 29,
-- 2026-12-05; round 30, the same day, for Max's "improve the hand that shows where to press"): no reading
-- required, one short line at a time, always paired with one marked target; nothing sold or offered;
-- returning players skip it all.
--   line     the one line, on a paper strip at the top centre, under Roblox's top bar (it pops when it
--            changes)
--   point    a button to press: a still two-tone halo in the button's own shape, and a gloved hand that
--            really taps it: its fingertip lands on the button's face, the glove squashes a little, a ring
--            is born round the button and a small splash at the fingertip, then the hand lifts. The hand
--            picks its own side: it keeps off words, other buttons, the line and Roblox's own controls, and
--            never points up. On the dig bar it keeps the bar's time (opts.beat): it touches DIG as the
--            marker reaches the top, so a player who copies it scores PERFECT
--   beacon   a place to go: a gold arrow bobbing over it with how far it is; when it is off the screen,
--            an arrow at the screen's edge points the way, with the distance
-- The throw loop's steps (the vault note "Dig for Animals - GUI Drafts (round 29)"): go to the pit, DIG,
-- the dig bar (its own words are the line, the guide only points), a silent show (the reveal is the
-- reward), DIG again; later, once each when the game gets there: SELL on BACKPACK FULL, MY ANIMALS, +3
-- SPOTS, the sell stand. The hand leaves by itself when its target or the target's gui is hidden, and
-- comes back when it shows again.
-- The guide draws what the controller asks; the controller owns the steps, their words and when they end.
-- All motion runs on Motion's clock (one idle loop, only while something is drawn), with its values in
-- Theme.Motion.guide; Reduced Motion keeps the hand still on the button. Not wired into the game yet.
-- Round 30, phase B (Max: "Yes, build the rest"): done() stamps a finished step (a check on the line's end and a
-- green ring from the button; on a panel a check pops on the button; a closing line with a pinch of dirt after the
-- last step); pips() shows paws under the words (DIG AGAIN's 1 to 3); the hand can stay away (opts.hand = false:
-- gamepads, the halo and ring only) or make its target dip on each touch (opts.dip: the E chip, which has no
-- press of its own); the line slides sideways before it drops under a HUD part; the edge arrow turns sideways
-- when the place is behind the camera; clear() stops everything at once.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Assets = require(script.Parent.Assets)
local Device = require(script.Parent.Device)
local Motion = require(script.Parent.Motion)

local Guide = {}

-- 2026-12-18 (Max: "The players just see an arrow ... adding text on what the players should do", then "Build it" on the
-- first-minute sample): say(text, opts) with opts makes the line a coach card: the guide (the Bunny) on a round plate
-- at the left, "STEP 2 OF 3" over the words, the words bigger and white with an ink edge, and under them one short
-- line saying why ("Dig down to find your first animal!"). say(text) alone draws the paper strip as before.
-- "auto": the hand picks its side (from above for a button in the screen's lower half, else from the
-- middle's side); "above", "left", "right": that side is preferred, and the hand still keeps off words.
-- "below" is read as "auto" (round 30: a glove pointing up reads as one raised finger).
export type PointSide = "auto" | "above" | "below" | "left" | "right"
-- the hand's taps keep time with a clock (the dig bar's): a touch at `contact + k * period` on that clock;
-- while the clock gives nil the hand rests
export type Beat = { clock: () -> number?, period: number, contact: number }
export type PointOpts = {
	delay: number?, -- seconds before the hand comes (the halo shows at once)
	aim: number?, -- 0..1 along the button's facing edge (default: the search picks 0.25, 0.5 or 0.75)
	keepClear: { GuiObject }?, -- more parts the hand keeps off, for this point only
	beat: Beat?,
	hand: boolean?, -- round 30: false: no glove (gamepads: a glove means touch); the halo and the ring still play
	dip: boolean?, -- round 30: the target dips on each touch (the E chip; DIG's own press is never faked)
	-- round 30: the target's own words must stay readable (the E chip's letter is the lesson): the fingertip rests on
	-- its rim, and its words count as words to keep off
	read: boolean?,
	-- round 30: false: no spotlight (the first throw: the dig bar has to stay bright too)
	dim: boolean?,
	-- round 30: a part the spotlight lights with the target (default: the target alone): a frame or button by its box
	-- (DIG round its E chip), words by their own width (a HUD button's caption, whose label is wider than its words)
	spot: GuiObject?,
}
-- round 30: done(): a step is finished
export type DoneOpts = {
	quiet: boolean?, -- the ring and the hand's exit only
	text: string?, -- the closing line, held `hold` seconds (default 2.5), with a pinch of dirt off the strip
	hold: number?,
}
-- 2026-12-18: say()'s coach card: the step it is (step of `of`), one short reason under the words, the guide's picture
export type SayOpts = {
	why: string?, -- under the words, in Body (wraps past COACH_WHY units)
	step: number?, -- with `of`: "STEP 2 OF 3" over the words
	of: number?,
	guide: string?, -- the picture on the plate (an Assets name; default "animal_Bunny", the first animal a player meets)
}
export type Rect = { x: number, y: number, w: number, h: number }
-- for the preview's checker (absolute pixels)
export type Debug = {
	shown: boolean,
	tip: Vector2?, -- where the fingertip touches
	glove: { Vector2 }?, -- the glove's opaque box as drawn now (4 corners)
	hand: { centre: Vector2, size: Vector2, rotation: number }?, -- the picture as drawn (to map parts of it)
	angle: number?, -- the hand's side, degrees from straight above
	scale: number?,
	cost: number?,
	trace: string?, -- the last search: each side's best cost ("angle:cost"), and how many things it kept off
	target: Rect?,
	line: Rect?,
	edge: Rect?,
}

export type Guide = {
	say: (string?, SayOpts?) -> (), -- nil hides the line; opts make it a coach card (2026-12-18)
	point: (GuiObject?, PointSide?, PointOpts?) -> (), -- nil stops pointing
	beacon: (Vector3?, boolean?) -> (), -- the place (nil clears); alwaysOnTop (default true)
	layout: (Device.Profile) -> (),
	destroy: () -> (),
	lineBottom: () -> number?, -- the line's lower edge on the screen (absolute px), nil when hidden
	below: (number?) -> (), -- keep the line under this screen line (a panel's or MY ANIMALS' lower edge), nil frees it
	avoid: ({ GuiObject }?) -> (), -- round 29: HUD parts the line must not touch (it drops under the ones in its way)
	keep: ({ GuiObject }?) -> (), -- round 30: parts the hand keeps off (the dig bar on the first throw)
	done: (DoneOpts?) -> (), -- round 30: stamp the step done (a say() in the next 0.7 s waits for the stamp)
	pips: (number?, number?) -> (), -- round 30: filled, total paws under the words (nil hides)
	clear: () -> (), -- round 30: everything off at once, no exits (a respawn, a teleport, the preview's next state)
	debug: () -> Debug,
}

local G = Theme.Motion.guide
local GOLD = Theme.Color.Guide
local INK = Theme.Ink
local WHITE = Theme.White
local EDGE_MARGIN = 70 -- px kept between the edge arrow and the screen's edge
-- the glove's fingertip in its picture and the way its finger points there (90: straight down), measured by
-- art/ui/make_icons.py --hand
local HAND_TIP = Vector2.new(0.420, 0.918)
local HAND_AXIS = 90
-- the glove's opaque box in its picture (the same run), for the checker; and its two parts, the palm with the
-- cuff and the finger (x0, y0, x1, y1 as shares of the picture), which the side search keeps off things
local GLOVE_BOX = { 0.215, 0.082, 0.785, 0.918 }
local PALM = { 0.215, 0.082, 0.785, 0.66 }
local FINGER = { 0.31, 0.47, 0.53, 0.918 }
-- the side search: where the hand may be round its button (degrees from straight above; never straight
-- below) and where its fingertip lands along the facing edge
local ANGLES = { 0, -15, 15, -30, 30, -45, 45, -60, 60, -90, 90, -120, 120 }
local AIMS = { 0.5, 0.25, 0.75 }
-- what the hand must not cover, by weight (each part pays the weight times how deep it lies on the thing, up
-- to 6 units deep; 1 px is free)
local W_CONTROL, W_LINE, W_TEXT, W_BUTTON, W_OWN = 6, 6, 4, 3, 1
local MAX_PARTS = 400
local LINE_WRAP = 300 -- round 30: the line's words wrap past this width (units; PRESS E TO DIG AGAIN! is 284)
-- 2026-12-18: the coach card: its words' size and wrap, the reason line's size and wrap, the guide's plate
local COACH_TEXT, COACH_WRAP, COACH_WHY_SIZE, COACH_WHY, COACH_PLATE = 34, 420, 20, 400, 88
-- round 30: done(): the green ring's time, how long the line's stamp is held, the panel check's hold
local DONE_RING, DONE_HOLD, DONE_PANEL = 0.45, 0.7, 0.5
local DIP, DIP_TIME = 0.93, 0.16 -- opts.dip: the target's scale on the touch, and its way back (Back Out)

type Pick = { angle: number, aim: number, scale: number, cost: number }
type Zone = { r: Rect, w: number, n: string }
type Ring = { ink: Frame, gold: Frame, inkCorner: UICorner, goldCorner: UICorner, inkStroke: UIStroke, goldStroke: UIStroke }

local function quadOut(a: number): number
	return Motion.ease(math.clamp(a, 0, 1), Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
end

local function rotate(v: Vector2, deg: number): Vector2
	local r = math.rad(deg)
	local c, s = math.cos(r), math.sin(r)
	return Vector2.new(v.X * c - v.Y * s, v.X * s + v.Y * c)
end

local function inside(p: Vector2, r: Rect): boolean
	return p.X > r.x and p.X < r.x + r.w and p.Y > r.y and p.Y < r.y + r.h
end

local function rectOf(o: GuiObject): Rect
	return { x = o.AbsolutePosition.X, y = o.AbsolutePosition.Y, w = o.AbsoluteSize.X, h = o.AbsoluteSize.Y }
end

-- a part of the glove picture (x0, y0, x1, y1 shares) drawn at `centre`, `sx` by `sy` px, turned `rot` degrees; `back`
-- stretches it back from the fingertip by that share (the space a tap sweeps through)
local function partPoly(centre: Vector2, sx: number, sy: number, rot: number, b: { number }, back: number): { Vector2 }
	local out = {}
	for _, uv in { { b[1], b[2] - back }, { b[3], b[2] - back }, { b[3], b[4] }, { b[1], b[4] } } do
		table.insert(out, centre + rotate(Vector2.new((uv[1] - 0.5) * sx, (uv[2] - 0.5) * sy), rot))
	end
	return out
end

-- how deep a turned box lies on a rect (px; 0 or less: apart), by separating axes
local function depth(poly: { Vector2 }, r: Rect): number
	local box = { Vector2.new(r.x, r.y), Vector2.new(r.x + r.w, r.y), Vector2.new(r.x + r.w, r.y + r.h), Vector2.new(r.x, r.y + r.h) }
	local least = math.huge
	for _, a in { Vector2.new(1, 0), Vector2.new(0, 1), (poly[2] - poly[1]).Unit, (poly[4] - poly[1]).Unit } do
		local a0, a1, b0, b1 = math.huge, -math.huge, math.huge, -math.huge
		for _, p in poly do
			local v = p:Dot(a)
			a0, a1 = math.min(a0, v), math.max(a1, v)
		end
		for _, p in box do
			local v = p:Dot(a)
			b0, b1 = math.min(b0, v), math.max(b1, v)
		end
		least = math.min(least, math.min(a1, b1) - math.max(a0, b0))
		if least <= 0 then
			return least
		end
	end
	return least
end

-- the target is on screen only if it and every GuiObject above it are Visible and its gui is Enabled
-- (the show disables "Dive", the BACKPACK FULL frame hides, MY ANIMALS hides at the bar)
local function shown(target: GuiObject): boolean
	if not target.Parent or target.AbsoluteSize.X <= 0 then
		return false
	end
	local node: Instance? = target
	while node do
		if node:IsA("GuiObject") then
			if not node.Visible then
				return false
			end
		elseif node:IsA("LayerCollector") then
			return node.Enabled
		end
		node = node.Parent
	end
	return false -- not under a gui: not drawn
end

-- the part of an object that shows (clipped by the scrollers and clipping frames it is in), or nil
local function clipped(o: GuiObject): Rect?
	local x0, y0 = o.AbsolutePosition.X, o.AbsolutePosition.Y
	local x1, y1 = x0 + o.AbsoluteSize.X, y0 + o.AbsoluteSize.Y
	local node = o.Parent
	while node and node:IsA("GuiObject") do
		if node:IsA("ScrollingFrame") or node.ClipsDescendants then
			local p, s = node.AbsolutePosition, node.AbsoluteSize
			x0, y0, x1, y1 = math.max(x0, p.X), math.max(y0, p.Y), math.min(x1, p.X + s.X), math.min(y1, p.Y + s.Y)
		end
		node = node.Parent
	end
	if x1 - x0 < 1 or y1 - y0 < 1 then
		return nil
	end
	return { x = x0, y = y0, w = x1 - x0, h = y1 - y0 }
end

local function viewport(): Vector2
	local camera = Workspace.CurrentCamera
	return if camera then camera.ViewportSize else Vector2.new(1280, 720)
end

-- Roblox's own controls (absolute px): the menu and the unibar always; on touch the thumbstick and the jump
-- button (the TouchGui's own frames in the game; where Check.luau puts them when there is no TouchGui)
local function controlRects(touch: boolean): { Rect }
	local list: { Rect } = { { x = 12, y = 7, w = 44, h = 44 }, { x = 64, y = 7, w = 98, h = 44 } }
	if not touch then
		return list
	end
	local player = Players.LocalPlayer
	local pg = player and player:FindFirstChildOfClass("PlayerGui")
	local touchGui = pg and pg:FindFirstChild("TouchGui")
	local frame = touchGui and touchGui:FindFirstChild("TouchControlFrame")
	local found = false
	if frame then
		for _, name in { "ThumbstickFrame", "DynamicThumbstickFrame", "JumpButton" } do
			local f = frame:FindFirstChild(name)
			if f and f:IsA("GuiObject") and f.Visible and f.AbsoluteSize.X > 0 then
				table.insert(list, rectOf(f))
				found = true
			end
		end
	end
	if not found then
		local v = viewport()
		if math.min(v.X, v.Y) <= 500 then
			table.insert(list, { x = v.X - 95, y = v.Y - 90, w = 70, h = 70 })
			table.insert(list, { x = 40, y = v.Y - 150, w = 110, h = 110 })
		else
			table.insert(list, { x = v.X - 170, y = v.Y - 210, w = 120, h = 120 })
			table.insert(list, { x = 60, y = v.Y - 230, w = 160, h = 160 })
		end
	end
	return list
end

-- an open panel round the target covers Roblox's controls there (panels draw over the TouchGui): its
-- biggest painted ancestor that is at least half the screen each way
local function panelOf(target: GuiObject): Rect?
	local v = viewport()
	local best: Rect? = nil
	local node = target.Parent
	while node and node:IsA("GuiObject") do
		local painted = node.BackgroundTransparency < 1 or (node:IsA("ImageLabel") and node.Image ~= "")
		if painted and node.AbsoluteSize.X >= v.X * 0.5 and node.AbsoluteSize.Y >= v.Y * 0.5 then
			best = rectOf(node)
		end
		node = node.Parent
	end
	return best
end

function Guide.new(gui: ScreenGui): Guide
	local fit = 1
	local touch = false

	-------------------------------------------------------------------- the layer: shown only while something is drawn
	local layer = Kit.frame({ Name = "GuideLayer", Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 38, Parent = gui })

	-------------------------------------------------------------------- round 30: the spotlight
	-- Max: "make the screen a little faded and cut out the faded part for where the players should press". The whole
	-- screen dims while the hand points at a button, except a hole round it the size of its halo, so the halo is the
	-- hole's outline. Its own gui, one under the guide's (over every panel, under the line and the hand), edge to edge:
	-- a frame the size of the hole with a stroke so wide it reaches every corner of the screen, so the hole keeps the
	-- halo's round corners. Neither takes input: the button is pressed through the hole, and taps elsewhere go through.
	local dimGui: ScreenGui? = nil
	local spot: Frame? = nil
	local spotCorner: UICorner? = nil
	local spotStroke: UIStroke? = nil
	local dimLevel = 0 -- 0 off .. 1 full
	local dimAt = 0 -- the Motion clock when it was last drawn
	local spotRect: Rect? = nil -- the hole as drawn (it glides to a new target)
	local spotRound = 0

	-------------------------------------------------------------------- the line
	local line = Kit.frame({ Name = "GuideLine", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 66), AutomaticSize = Enum.AutomaticSize.XY, BackgroundColor3 = Theme.Color.Paper, Visible = false, ZIndex = 40, Parent = layer })
	-- one UIScale only (a second one on the same object is ignored): the pop animates it too
	local lineFit = Kit.new("UIScale", { Name = "Fit", Parent = line })
	Kit.corner(line, 16)
	Kit.stroke(line, 3.5)
	Kit.padding(line, 18, 10, 22, 10)
	-- round 30: a column: the words' row, and under it the paws (pips)
	-- 2026-12-18: a row: the coach card's guide plate (hidden on a plain line), then the column
	local lineWrap = Kit.frame({ Name = "Wrap", Size = UDim2.new(), AutomaticSize = Enum.AutomaticSize.XY, ZIndex = 41, Parent = line })
	Kit.list(lineWrap, true, 14)
	local plate = Kit.frame({ Name = "Guide", Size = UDim2.fromOffset(COACH_PLATE, COACH_PLATE), BackgroundColor3 = WHITE, LayoutOrder = 0, Visible = false, ZIndex = 41, Parent = lineWrap })
	Kit.round(plate)
	Kit.stroke(plate, 3)
	Kit.gradient(plate, Theme.Swatch.Green.top:Lerp(WHITE, 0.35), Theme.Swatch.Green.top)
	local plateArt = Kit.image("animal_Bunny", { Name = "Art", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -4), Size = UDim2.fromScale(0.96, 0.96), ZIndex = 42, Parent = plate })
	local plateArtName = "animal_Bunny"
	local lineCol = Kit.frame({ Name = "Col", Size = UDim2.new(), AutomaticSize = Enum.AutomaticSize.XY, LayoutOrder = 1, ZIndex = 41, Parent = lineWrap })
	local colList = Kit.list(lineCol, false, 4, "center")
	-- 2026-12-18: the coach card's step ("STEP 2 OF 3") over the words, and its reason under them
	local stepText = Kit.text({ Name = "Step", Text = "", Size = UDim2.new(), TextSize = 18, Font = "Body", Color = Theme.Color.PaperInk, Stroke = 0, X = "left", AutoX = true, LayoutOrder = 0, Visible = false, ZIndex = 42, Parent = lineCol })
	stepText.AutomaticSize = Enum.AutomaticSize.XY
	local lineRow = Kit.frame({ Name = "Row", Size = UDim2.new(), AutomaticSize = Enum.AutomaticSize.XY, LayoutOrder = 1, ZIndex = 41, Parent = lineCol })
	Kit.list(lineRow, true, 10)
	local rowBump = Kit.new("UIScale", { Name = "Bump", Parent = lineRow })
	local paw = Kit.image("icon_paw", { Size = UDim2.fromOffset(40, 40), LayoutOrder = 1, ZIndex = 42, Parent = lineRow })
	local lineText = Kit.text({ Name = "Text", Text = "", Size = UDim2.new(), TextSize = 28, Font = "Display", Color = Theme.Color.PaperInk, Stroke = 0, Wrap = true, LayoutOrder = 2, ZIndex = 42, Parent = lineRow })
	lineText.AutomaticSize = Enum.AutomaticSize.XY
	Kit.new("UISizeConstraint", { MaxSize = Vector2.new(520, 140), Parent = lineText })
	-- 2026-12-18: the coach card's words are white with an ink edge (the plain strip keeps ink words, no edge)
	local coachStroke = Kit.new("UIStroke", { Name = "CoachStroke", Thickness = 3, Color = INK, LineJoinMode = Enum.LineJoinMode.Round, Enabled = false, Parent = lineText })
	local lineInk = Theme.Color.PaperInk -- the words' colour when no stamp shows (WHITE on a coach card)
	local whyText = Kit.text({ Name = "Why", Text = "", Size = UDim2.new(), TextSize = COACH_WHY_SIZE, Font = "Body", Color = Theme.Color.PaperInk, Stroke = 0, X = "left", Wrap = true, LayoutOrder = 3, Visible = false, ZIndex = 42, Parent = lineCol })
	whyText.AutomaticSize = Enum.AutomaticSize.Y
	-- round 30: the paws (pips): 22 units, 8 apart; the empty ones faint
	local pipRow = Kit.frame({ Name = "Pips", Size = UDim2.new(), AutomaticSize = Enum.AutomaticSize.XY, LayoutOrder = 2, Visible = false, ZIndex = 41, Parent = lineCol })
	Kit.list(pipRow, true, 8)
	local pipImages: { ImageLabel } = {}
	local pipScales: { UIScale } = {}
	local pipFilled, pipTotal = 0, 0
	local pipFillAt, pipPop = -math.huge, 0 -- Motion's clock: the last paw filled, and which (it pops)
	-- the tape holds the strip's top-left corner, over the paw (at the top centre it covered the first
	-- row's letters, and at the right corner a long row's last letter)
	Kit.tape(line, UDim2.new(0, 14, 0, 2), 58, -26, 43)
	local lineIntent = 0
	local lineExit: Tween? = nil -- say(nil)'s shrink; the same line sent again before it ends cancels it

	-------------------------------------------------------------------- the pointer
	-- a ring: an ink stroke under a gold one on a frame 1.5 units larger, so the gold has an ink edge either
	-- side (gold alone hardly shows on the orange DIG or the green and yellow buttons)
	local pointRoot = Kit.frame({ Name = "GuidePoint", Visible = false, ZIndex = 38, Parent = layer })
	local function ring(name: string, z: number, parent: GuiObject?): Ring
		local ink = Kit.frame({ Name = name .. "Ink", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = z, Parent = parent or pointRoot })
		local gold = Kit.frame({ Name = name, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = z + 1, Parent = parent or pointRoot })
		return {
			ink = ink,
			gold = gold,
			inkCorner = Kit.corner(ink, 12),
			goldCorner = Kit.corner(gold, 12),
			inkStroke = Kit.stroke(ink, 6, INK),
			goldStroke = Kit.stroke(gold, 3, GOLD),
		}
	end
	local halo = ring("Halo", 38)
	local pulse = ring("Ring", 40)
	-- the fingertip's splash, on the touch
	local splash = Kit.frame({ Name = "Splash", AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = WHITE, Visible = false, ZIndex = 42, Parent = layer })
	Kit.round(splash)
	local splashStroke = Kit.stroke(splash, 2.5, INK)
	-- the glove, and its shadow (the same picture in ink under it, closing in as it presses)
	local shadow = Kit.image("icon_hand", { Name = "HandShadow", AnchorPoint = Vector2.new(0.5, 0.5), ScaleType = Enum.ScaleType.Stretch, ImageColor3 = INK, ImageTransparency = 0.6, Visible = false, ZIndex = 43, Parent = layer })
	local hand = Kit.image("icon_hand", { Name = "Hand", AnchorPoint = Vector2.new(0.5, 0.5), ScaleType = Enum.ScaleType.Stretch, Visible = false, ZIndex = 44, Parent = layer })
	-- round 30: done(): a green two-tone ring from the finished button's box (snapshotted at the call), a check
	-- slammed onto the line's right end, or (no line: a panel's step) a check popped on the button's top
	local doneRoot = Kit.frame({ Name = "GuideDone", Visible = false, ZIndex = 38, Parent = layer })
	local doneRing = ring("DoneRing", 40, doneRoot)
	doneRing.goldStroke.Color = Theme.Color.GuideDone
	local lineCheck = Kit.image("icon_check", { Name = "LineCheck", AnchorPoint = Vector2.new(0.5, 0.5), Visible = false, ZIndex = 44, Parent = layer })
	local panelCheck = Kit.image("icon_check", { Name = "PanelCheck", AnchorPoint = Vector2.new(0.5, 0.5), Visible = false, ZIndex = 44, Parent = layer })
	local doneMode: string? = nil -- "line" | "panel" | "quiet" | "end"
	local doneAt = -math.huge
	local doneBox: Rect? = nil
	local doneCorner = 12
	local doneUntil = -math.huge -- a say() before then waits (the stamp is held)
	local queued: { text: string?, opts: SayOpts? }? = nil
	-- opts.dip: the UIScale the guide put on its target (back to 1 when the pointing ends)
	local dipScale: UIScale? = nil

	local pointTarget: GuiObject? = nil
	local pointSide: PointSide = "auto"
	local pointOpts: PointOpts = {}
	local keepList: { GuiObject } = {}
	-- the hand: "off" (not drawn), "in" (pointing; maybe still entering or waiting out its delay), "out" (leaving)
	local handState = "off"
	local firstEnter = true -- the delay applies to a point's first entrance only
	local enterAt = 0 -- Motion's clock: the entrance starts
	local exitAt = 0
	local exitTarget: GuiObject? = nil -- the button the hand is leaving (point(nil) while it still shows)
	local cycleAt = 0 -- the taps' own zero (without a beat)
	-- the side search's pick, kept between searches; a better side must stay better a while to take over
	local pick: Pick? = nil
	local challenger: Pick? = nil
	local challengerSince = 0
	local lastSearch = -math.huge
	local lastCentre: Vector2? = nil
	local zoneCache: { Zone }? = nil
	local zoneAt = -math.huge
	local trace = ""
	-- a glide from the last button's pose to the new one's (no exit and entrance between steps)
	local glideFrom: { tip: Vector2, rot: number }? = nil
	local glideAt, glideTime = 0, 0
	-- the last drawn pose (for a glide, and for the checker)
	local drawnTip: Vector2? = nil -- local px
	local drawnRot = 0
	local contactTip: Vector2? = nil -- local px: where the fingertip touches

	-------------------------------------------------------------------- the beacon (a place in the world)
	local beaconPart: BasePart? = nil
	local beaconBill: BillboardGui? = nil
	local beaconDistance: TextLabel? = nil
	local beaconArrow: ImageLabel? = nil
	local beaconTarget: Vector3? = nil
	local edge = Kit.frame({ Name = "GuideEdge", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(96, 96), Visible = false, ZIndex = 45, Parent = layer })
	local edgeFit = Kit.new("UIScale", { Name = "Fit", Parent = edge })
	local edgeDisc = Kit.frame({ Name = "Disc", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(78, 78), BackgroundColor3 = Theme.Color.BodyBottom, BackgroundTransparency = 0.15, ZIndex = 45, Parent = edge })
	Kit.round(edgeDisc)
	Kit.stroke(edgeDisc, 3.5, GOLD)
	local edgeArrow = Kit.image("icon_upgrade", { Name = "Arrow", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(60, 60), ZIndex = 46, Parent = edge })
	-- the distance sits on the arrow's inner side, toward the screen's middle (under it, it ran off the
	-- bottom edge on the iPhone 7 capture)
	local edgeDistance = Kit.text({ Name = "Distance", Text = "", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(120, 30), TextSize = 22, Font = "Display", Color = GOLD, Stroke = 3, ZIndex = 46, Parent = edge })

	local function distanceTo(target: Vector3): number
		local player = Players.LocalPlayer
		local character = player and player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") then
			return (root.Position - target).Magnitude
		end
		local camera = Workspace.CurrentCamera
		return if camera then (camera.CFrame.Position - target).Magnitude else 0
	end

	-- the line's placement, set further down (the loop re-places it while it avoids HUD parts)
	local placeLine: () -> ()
	local say: (string?) -> () -- set in the API (frame() plays a line that waited for a done stamp)
	local avoidList: { GuiObject } = {} -- HUD parts the line keeps clear of (avoid)

	-- the layer shows while anything is asked for or still leaving; the idle loop runs only while it shows
	local function refresh()
		layer.Visible = line.Visible or pointTarget ~= nil or handState ~= "off" or beaconTarget ~= nil or doneMode ~= nil or queued ~= nil or dimLevel > 0
	end

	-- the line's settled box (absolute px): its set position and its size without the pop
	local function lineRect(): Rect?
		if not line.Visible then
			return nil
		end
		local settle = fit / math.max(lineFit.Scale, 0.01)
		local size = line.AbsoluteSize * settle
		local origin, area = gui.AbsolutePosition, gui.AbsoluteSize
		local cx = line.Position.X.Scale * area.X + line.Position.X.Offset -- round 30: it may slide sideways
		return { x = origin.X + cx - size.X / 2, y = origin.Y + line.Position.Y.Offset, w = size.X, h = size.Y }
	end

	-- the target's corner in pixels: its own UICorner (or the first one inside it, Kit.button's Body), else
	-- 12 units. The corner's units are scaled by every UIScale above it (a panel's Fit, DIG's Pop), not the
	-- guide's HUD fit
	local function cornerOf(target: GuiObject, w: number, h: number): number
		local c = target:FindFirstChildWhichIsA("UICorner") or target:FindFirstChildWhichIsA("UICorner", true)
		if c then
			local scale = 1
			local node: Instance? = c.Parent
			while node and not node:IsA("LayerCollector") do
				local s = node:FindFirstChildOfClass("UIScale")
				if s then
					scale *= s.Scale
				end
				node = node.Parent
			end
			return math.min(c.CornerRadius.Scale * math.min(w, h) + c.CornerRadius.Offset * scale, math.min(w, h) / 2)
		end
		return 12 * fit
	end

	-------------------------------------------------------------------- the side search
	-- what the hand must keep off: Roblox's controls (unless a panel covers them), the line, the edge
	-- arrow, and the words and buttons of the target's gui, the HUD parts (avoid), keep() and keepClear
	local function zones(target: GuiObject, now: number): { Zone }
		local cached = zoneCache
		if cached and now - zoneAt < 0.25 then
			return cached
		end
		local out: { Zone } = {}
		local panel = panelOf(target)
		for _, r in controlRects(touch) do
			local covered = panel ~= nil and inside(Vector2.new(r.x + r.w / 2, r.y + r.h / 2), panel :: Rect)
			if not covered then
				table.insert(out, { r = r, w = W_CONTROL, n = "control" })
			end
		end
		local lr = lineRect()
		if lr then
			local m = 8 * fit
			table.insert(out, { r = { x = lr.x - m, y = lr.y - m, w = lr.w + 2 * m, h = lr.h + 2 * m }, w = W_LINE, n = "line" })
		end
		if edge.Visible then
			table.insert(out, { r = rectOf(edge), w = W_LINE, n = "edge" })
		end
		local roots: { Instance } = {}
		local targetGui = target:FindFirstAncestorWhichIsA("LayerCollector")
		if targetGui then
			table.insert(roots, targetGui)
		end
		local extra = pointOpts.keepClear or {}
		for _, list in { avoidList, keepList, extra } :: { { GuiObject } } do
			for _, o in list do
				table.insert(roots, o)
			end
		end
		local seen: { [Instance]: boolean } = {}
		local count = 0
		local function consider(o: Instance)
			if seen[o] or count >= MAX_PARTS or not o:IsA("GuiObject") then
				return
			end
			seen[o] = true
			local isText = (o:IsA("TextLabel") or o:IsA("TextButton")) and (o :: any).Text ~= "" and (o :: any).TextTransparency < 1
			local isButton = o:IsA("GuiButton")
			if not (isText or isButton) or o:IsDescendantOf(layer) or not shown(o) then
				return
			end
			local r = clipped(o)
			if not r then
				return
			end
			local v = viewport()
			if isButton and not isText and r.w >= v.X * 0.9 and r.h >= v.Y * 0.9 then
				return -- a full-screen catch-all (a panel's scrim)
			end
			if o == target or o:IsDescendantOf(target) or o:IsAncestorOf(target) then
				if isText then
					table.insert(out, { r = r :: Rect, w = if pointOpts.read and not o:IsAncestorOf(target) then W_TEXT else W_OWN, n = o.Name })
				end
				return
			end
			count += 1
			table.insert(out, { r = r :: Rect, w = if isText then W_TEXT else W_BUTTON, n = o.Name })
		end
		for _, root in roots do
			consider(root)
			for _, o in root:GetDescendants() do
				consider(o)
			end
		end
		-- keep() parts are kept off whole (the dig bar's tube and its pictures, not only its words)
		for _, list in { keepList, extra } :: { { GuiObject } } do
			for _, o in list do
				if shown(o) then
					table.insert(out, { r = rectOf(o), w = W_BUTTON, n = o.Name })
				end
			end
		end
		zoneCache, zoneAt = out, now
		return out
	end

	-- the fingertip and the way to the hand for a side: the hand at `angle` degrees from straight above the
	-- button, its tip on the button's face just inside the edge on that side, `aim` along that edge
	local function geometry(box: Rect, angle: number, aim: number): (Vector2, Vector2)
		local a = math.rad(angle)
		local u = Vector2.new(math.sin(a), -math.cos(a)) -- from the button toward the hand
		local c = Vector2.new(box.x + box.w / 2, box.y + box.h / 2)
		local perp = Vector2.new(-u.Y, u.X)
		local spread = math.abs(perp.X) * box.w / 2 + math.abs(perp.Y) * box.h / 2
		local p = c + perp * ((aim - 0.5) * 2 * spread * 0.8)
		-- a target under 2 px on an axis (a button shrinking in its pop) would make math.clamp throw: use its centre
		p = Vector2.new(
			if box.w >= 2 then math.clamp(p.X, box.x + 1, box.x + box.w - 1) else c.X,
			if box.h >= 2 then math.clamp(p.Y, box.y + 1, box.y + box.h - 1) else c.Y
		)
		local function reach(v: Vector2): number
			local tx = if v.X > 1e-4 then (box.x + box.w - p.X) / v.X elseif v.X < -1e-4 then (box.x - p.X) / v.X else math.huge
			local ty = if v.Y > 1e-4 then (box.y + box.h - p.Y) / v.Y elseif v.Y < -1e-4 then (box.y - p.Y) / v.Y else math.huge
			return math.min(tx, ty)
		end
		local outward, back = reach(u), reach(-u)
		local inset = if pointOpts.read then math.min(3 * fit, 0.15 * (outward + back)) else math.min(14 * fit, 0.3 * (outward + back))
		return p + u * (outward - inset), u
	end

	-- the rotation that turns the glove (pointing down in its picture) to point along -u
	local function rotationFor(u: Vector2): number
		return math.deg(math.atan2(-u.Y, -u.X)) - HAND_AXIS
	end

	-- a side's cost: what the glove would lie on through its whole tap (its palm stretched back by the travel, and
	-- its finger), how much of it would be off the screen, and how far it is from the preferred side
	local function costOf(box: Rect, angle: number, aim: number, scale: number, list: { Zone }, preferred: number): (number, string)
		local tip, u = geometry(box, angle, aim)
		local size = G.size * fit * scale
		local rot = rotationFor(u)
		local centre = tip - rotate(Vector2.new((HAND_TIP.X - 0.5) * size, (HAND_TIP.Y - 0.5) * size), rot)
		local polys = { partPoly(centre, size, size, rot, PALM, G.travel * fit / size), partPoly(centre, size, size, rot, FINGER, 0) }
		local origin, area = gui.AbsolutePosition, gui.AbsoluteSize
		local function onScreen(p: Vector2, margin: number): boolean
			return p.X >= origin.X + margin and p.Y >= origin.Y + margin and p.X <= origin.X + area.X - margin and p.Y <= origin.Y + area.Y - margin
		end
		-- the tip and the finger's first part always stay on the screen
		for _, f in { 0, 0.2, 0.4 } do
			if not onScreen(tip + u * (f * size), 4) then
				return math.huge, "edge of screen"
			end
		end
		local cost, off, n = 0, 0, 0
		local deep = 6 * fit
		local worst, why = 0, ""

		for _, poly in polys do
			-- off the screen: a 4 by 4 grid over the part
			for i = 0, 3 do
				local a, b = poly[1]:Lerp(poly[2], (i + 0.5) / 4), poly[4]:Lerp(poly[3], (i + 0.5) / 4)
				for j = 0, 3 do
					n += 1
					if not onScreen(a:Lerp(b, (j + 0.5) / 4), 0) then
						off += 1
					end
				end
			end
			-- what it lies on (its bounding box first, to skip what is far away)
			local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge
			for _, p in poly do
				x0, y0, x1, y1 = math.min(x0, p.X), math.min(y0, p.Y), math.max(x1, p.X), math.max(y1, p.Y)
			end
			for _, z in list do
				local r = z.r
				if r.x < x1 and r.x + r.w > x0 and r.y < y1 and r.y + r.h > y0 then
					local d = depth(poly, r)
					if d > 1 then
						local c = z.w * math.min((d - 1) / deep, 1)
						cost += c
						if c > worst then
							worst, why = c, z.n
						end
					end
				end
			end
		end
		local share = off / n
		if share > 0.35 then
			cost += 6 * (share - 0.35)
		end
		cost += 0.5 * math.abs(angle - preferred) / 30
		if aim ~= 0.5 then
			cost += 0.2
		end
		if math.abs(angle) >= 120 then
			cost += 2
		end
		if scale < 1 then
			cost += 0.1
		end
		return cost, why
	end

	local function preferredAngle(box: Rect): number
		if pointSide == "above" then
			return 0
		elseif pointSide == "left" then
			return -90
		elseif pointSide == "right" then
			return 90
		end
		local origin, area = gui.AbsolutePosition, gui.AbsoluteSize
		local c = Vector2.new(box.x + box.w / 2, box.y + box.h / 2)
		if c.Y - origin.Y > area.Y / 2 then
			return 0
		end
		local m = origin + area / 2 - c
		local a = math.deg(math.atan2(m.X, -m.Y))
		return math.clamp(math.floor(a / 30 + 0.5) * 30, -90, 90)
	end

	local function search(target: GuiObject, box: Rect, now: number)
		local list = zones(target, now)
		local preferred = preferredAngle(box)
		local aims = if pointOpts.aim then { pointOpts.aim :: number } else AIMS
		local best: Pick? = nil
		local sides = {}
		for _, scale in { 1, 0.85 } do
			if scale < 1 and best and best.cost < 2 then
				break
			end
			for _, angle in ANGLES do
				local side, sideWhy = math.huge, ""
				for _, aim in aims do
					local cost, why = costOf(box, angle, aim, scale, list, preferred)
					if cost < side then
						side, sideWhy = cost, why
					end
					if best == nil or cost < best.cost then
						best = { angle = angle, aim = aim, scale = scale, cost = cost }
					end
				end
				table.insert(sides, string.format("%d%s:%.2f%s", angle, if scale < 1 then "s" else "", side, if sideWhy ~= "" then "(" .. sideWhy .. ")" else ""))
			end
		end
		trace = `{#list} things; ` .. table.concat(sides, " ")
		if best == nil then
			return
		end
		local current = pick
		if current == nil then
			pick, challenger = best, nil
			return
		end
		-- the current side, measured again; a better one must stay better by G.better for G.settle seconds
		current.cost = costOf(box, current.angle, current.aim, current.scale, list, preferred)
		if current.cost == math.huge then
			pick, challenger = best, nil
		elseif best.cost <= current.cost - G.better then
			local c = challenger
			if c and c.angle == best.angle and c.aim == best.aim and c.scale == best.scale then
				if now - challengerSince >= G.settle then
					pick, challenger = best, nil
				end
			else
				challenger, challengerSince = best, now
			end
		else
			challenger = nil
		end
	end

	-------------------------------------------------------------------- drawing the pointer
	local function setRing(r: Ring, pad: number, corner: number, inkWidth: number, goldWidth: number, transparency: number)
		local inner = 1.5 * fit
		r.ink.Size = UDim2.new(1, pad * 2, 1, pad * 2)
		r.gold.Size = UDim2.new(1, (pad + inner) * 2, 1, (pad + inner) * 2)
		r.inkCorner.CornerRadius = UDim.new(0, corner + pad)
		r.goldCorner.CornerRadius = UDim.new(0, corner + pad + inner)
		r.inkStroke.Thickness = inkWidth
		r.goldStroke.Thickness = goldWidth
		r.inkStroke.Transparency = transparency
		r.goldStroke.Transparency = transparency
	end

	-- opts.dip: the target's own UIScale for the dip (none when it has a UIScale already: a second one is ignored)
	local function setDip(target: GuiObject?, s: number)
		local cur = dipScale
		if cur and (target == nil or cur.Parent ~= target) then
			cur.Scale = 1
			dipScale = nil
			cur = nil
		end
		if target == nil then
			return
		end
		if cur == nil then
			local found = target:FindFirstChild("GuideDip")
			if found and found:IsA("UIScale") then
				cur = found
			elseif target:FindFirstChildOfClass("UIScale") == nil then
				cur = Kit.new("UIScale", { Name = "GuideDip", Parent = target })
			end
			dipScale = cur
		end
		if cur then
			cur.Scale = s
		end
	end

	local function hidePointer()
		setDip(nil, 1)
		pointRoot.Visible = false
		hand.Visible = false
		shadow.Visible = false
		splash.Visible = false
		drawnTip = nil
		contactTip = nil
	end

	-- one tap at phase p (seconds into a beat): how far out the fingertip is (units), the squash (0..1) and
	-- the seconds since the touch (counting from the last beat's touch before it)
	local function cycle(p: number, period: number): (number, number, number)
		local a, hold, release, lift = G.approach, G.hold, G.release, G.lift
		local out, squash = G.travel, 0
		if p < a then
			-- the fingertip comes in and speeds up into the touch
			out = G.travel * (1 - Motion.ease(p / a, Enum.EasingStyle.Back, Enum.EasingDirection.In))
		elseif p < a + hold then
			out, squash = 0, 1 -- the touch: squashed at once
		elseif p < a + hold + lift then
			local k = p - a - hold
			out = G.travel * Motion.ease(k / lift, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
			squash = 1 - Motion.ease(math.min(k / release, 1), Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		end
		local since = p - a
		if since < 0 then
			since += period
		end
		return out, squash, since
	end

	local function startEnter(now: number)
		handState = "in"
		enterAt = now + (if firstEnter then pointOpts.delay or 0 else 0)
		cycleAt = enterAt + Motion.Tokens.pop[1]
		firstEnter = false
		exitTarget = nil
	end

	local function drawPointer(now: number)
		local target = pointTarget
		local visible = target ~= nil and shown(target :: GuiObject)
		if visible then
			if handState ~= "in" then
				startEnter(now)
			end
		elseif handState == "in" then
			-- the button went away: the hand leaves where it is (and comes back if it shows again)
			handState, exitAt, exitTarget = "out", now, nil
			glideFrom = nil
		end
		if handState == "off" then
			hidePointer()
			return
		end
		local reduced = Motion.reduced()
		local leave = 0
		if handState == "out" then
			local a = (now - exitAt) / Motion.Tokens.exit[1]
			if a >= 1 then
				handState = "off"
				hidePointer()
				refresh()
				return
			end
			leave = Motion.ease(math.max(a, 0), Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			local leaving = exitTarget
			if leaving == nil or not shown(leaving) then
				-- nothing left to measure: fade where it was
				hand.ImageTransparency = leave
				shadow.ImageTransparency = 0.6 + 0.4 * leave
				for _, s in { halo.inkStroke, halo.goldStroke } do
					s.Transparency = math.max(s.Transparency, leave)
				end
				pulse.inkStroke.Transparency, pulse.goldStroke.Transparency = 1, 1
				splash.Visible = false
				return
			end
			target = leaving
		end
		local t = target :: GuiObject
		local origin = gui.AbsolutePosition
		local box = rectOf(t)
		local centre = Vector2.new(box.x + box.w / 2, box.y + box.h / 2)
		-- the side search: a few times a second, or at once when the button moves
		if handState == "in" then
			local moved = lastCentre == nil or ((lastCentre :: Vector2) - centre).Magnitude > 4
			if pick == nil or moved or now - lastSearch >= 1 / G.searchHz then
				if moved then
					zoneCache = nil
				end
				search(t, box, now)
				lastSearch, lastCentre = now, centre
			end
		end
		local chosen = pick
		if chosen == nil then
			hidePointer()
			return
		end
		local tipAbs, u = geometry(box, chosen.angle, chosen.aim)
		local tip = tipAbs - origin
		local rot = rotationFor(u)
		local size = G.size * fit * chosen.scale

		-- the halo and the ring frame the button's own box and corners
		pointRoot.Size = UDim2.fromOffset(box.w, box.h)
		pointRoot.Position = UDim2.fromOffset(box.x - origin.X, box.y - origin.Y)
		pointRoot.Visible = true
		local corner = cornerOf(t, box.w, box.h)
		if now < enterAt then
			-- waiting out the delay: the halo only
			hand.Visible, shadow.Visible, splash.Visible = false, false, false
			setRing(halo, G.halo * fit, corner, 6 * fit, 3 * fit, 0.25)
			setRing(pulse, 0, corner, 0, 0, 1)
			return
		end
		local entering = 0 -- 1 just starting .. 0 in
		local enterTime = Motion.Tokens.pop[1]
		if now - enterAt < enterTime then
			entering = 1 - math.clamp((now - enterAt) / enterTime, 0, 1)
		end

		-- where in the tap (the bar's beat, or its own)
		local out, squash, since = G.travel, 0, math.huge
		local beat = pointOpts.beat
		if beat then
			local c = beat.clock()
			if c then
				out, squash, since = cycle((c - (beat.contact - G.approach)) % beat.period, beat.period)
			end
		elseif now >= cycleAt then
			out, squash, since = cycle((now - cycleAt) % G.beat, G.beat)
		end
		local gliding = glideFrom ~= nil and now - glideAt < glideTime
		if gliding then
			out, squash, since = G.travel, 0, math.huge
		elseif glideFrom then
			glideFrom = nil
			cycleAt = now -- the taps start again from rest
			if not beat then
				out, squash, since = G.travel, 0, math.huge
			end
		end
		if reduced then
			-- Reduced Motion: the hand stays still on the button; no ring, no splash, no glide; fades only
			out, squash, since = 0, 0, math.huge
		end

		-- round 30: opts.dip: the target itself dips on the touch and springs back
		if pointOpts.dip and handState == "in" then
			setDip(t, if since < DIP_TIME and not reduced then DIP + (1 - DIP) * Motion.ease(since / DIP_TIME, Enum.EasingStyle.Back, Enum.EasingDirection.Out) else 1)
		else
			setDip(nil, 1)
		end
		-- the halo stays still and flashes as the finger touches
		local haloT = if since < 0.3 then 0.25 * since / 0.3 else 0.25
		setRing(halo, G.halo * fit, corner, 6 * fit, 3 * fit, math.max(haloT, leave, entering))
		-- the ring is born on the touch and grows out
		if since < G.ringTime and entering == 0 then
			local a = since / G.ringTime
			local pad = (G.ringFrom + (G.ringTo - G.ringFrom) * quadOut(a)) * fit
			setRing(pulse, pad, corner, 7 * fit, 4 * fit, math.max(0.1 + 0.9 * a, leave))
		else
			setRing(pulse, 0, corner, 0, 0, 1)
		end
		-- the splash at the fingertip
		if since < G.splashTime and entering == 0 then
			local a = since / G.splashTime
			local d = (G.splashFrom + (G.splashTo - G.splashFrom) * quadOut(a)) * fit
			splash.Size = UDim2.fromOffset(d, d)
			splash.Position = UDim2.fromOffset(tip.X, tip.Y)
			splash.BackgroundTransparency = math.max(0.2 + 0.8 * a, leave)
			splashStroke.Transparency = math.max(a, leave)
			splashStroke.Thickness = 2.5 * fit
			splash.Visible = true
		else
			splash.Visible = false
		end

		-- the glove: its fingertip `out` units back along the way in, squashed on the touch, pivoting on the
		-- tip; it pops in from further out, and shrinks away on the way out
		local scale, extra = 1, 0
		if entering > 0 and not reduced then
			local pop = Motion.ease(1 - entering, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			scale = G.enterFrom + (1 - G.enterFrom) * pop
			extra = G.enterOut * (1 - pop)
		end
		if leave > 0 and not reduced then
			scale *= 1 - (1 - G.exitTo) * leave
			extra += G.exitOut * leave
		end
		if pointOpts.hand == false then
			-- round 30: no glove (gamepads): the halo and the ring keep the beat
			hand.Visible, shadow.Visible, splash.Visible = false, false, false
			drawnTip, drawnRot, contactTip = nil, rot, nil
			return
		end
		local drawTip = tip + u * ((out + extra) * fit)
		local drawRot = rot
		local from = glideFrom
		if gliding and from then
			local a = Motion.ease(math.clamp((now - glideAt) / glideTime, 0, 1), Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
			drawTip = from.tip:Lerp(drawTip, a)
			local turn = ((rot - from.rot + 180) % 360) - 180
			drawRot = from.rot + turn * a
		end
		local sx = size * scale * (1 + (G.squashAcross - 1) * squash)
		local sy = size * scale * (1 + (G.squashAlong - 1) * squash)
		local offset = rotate(Vector2.new((HAND_TIP.X - 0.5) * sx, (HAND_TIP.Y - 0.5) * sy), drawRot)
		local at = drawTip - offset
		local fade = math.max(entering, leave)
		hand.Size = UDim2.fromOffset(sx, sy)
		hand.Rotation = drawRot
		hand.Position = UDim2.fromOffset(at.X, at.Y)
		hand.ImageTransparency = fade
		hand.Visible = true
		-- the shadow closes in as the glove comes down
		local lift = math.clamp(out / G.travel, 0, 1)
		shadow.Size = hand.Size
		shadow.Rotation = drawRot
		shadow.Position = UDim2.fromOffset(at.X + (1 + 3 * lift) * fit, at.Y + (2 + 4 * lift) * fit)
		shadow.ImageTransparency = 0.6 + 0.4 * fade
		shadow.Visible = true
		drawnTip, drawnRot = drawTip, drawRot
		contactTip = tip
	end

	-------------------------------------------------------------------- round 30: done() and the pips
	local function endDone()
		doneMode = nil
		doneBox = nil
		doneUntil = -math.huge
		doneRoot.Visible, lineCheck.Visible, panelCheck.Visible = false, false, false
		lineText.TextColor3 = lineInk
		rowBump.Scale = 1
	end

	local function drawDone(now: number)
		local mode = doneMode
		if mode == nil then
			return
		end
		local since = now - doneAt
		local reduced = Motion.reduced()
		local origin = gui.AbsolutePosition
		local busy = false
		-- the green ring leaves the button's box (Reduced Motion: it fades where it is)
		local box = doneBox
		if box and since < DONE_RING then
			busy = true
			local a = since / DONE_RING
			doneRoot.Size = UDim2.fromOffset(box.w, box.h)
			doneRoot.Position = UDim2.fromOffset(box.x - origin.X, box.y - origin.Y)
			local pad = (if reduced then 8 else 4 + 36 * quadOut(a)) * fit
			setRing(doneRing, pad, doneCorner, 7 * fit, 4 * fit, 0.1 + 0.9 * a)
			doneRoot.Visible = true
		else
			doneRoot.Visible = false
		end
		local exitT = Motion.Tokens.exit[1]
		if mode == "line" or mode == "end" then
			-- the check slams onto the strip's right end (1.6 to 1, 0.20 s Back Out) and the words' row bumps
			local r = lineRect()
			local hold = if mode == "end" then math.huge else DONE_HOLD
			if r and since < hold + exitT then
				busy = true
				local s = if reduced then 1 else 1.6 - 0.6 * Motion.ease(math.clamp(since / 0.2, 0, 1), Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				local fade = if since > hold then (since - hold) / exitT elseif reduced then 1 - math.clamp(since / 0.12, 0, 1) else 0
				local d = 40 * fit * s
				lineCheck.Size = UDim2.fromOffset(d, d)
				lineCheck.Position = UDim2.fromOffset(r.x + r.w - origin.X - 4 * fit, r.y + r.h / 2 - origin.Y)
				lineCheck.ImageTransparency = math.clamp(fade, 0, 1)
				lineCheck.Visible = true
				rowBump.Scale = if reduced then 1 else 1 + 0.05 * (1 - quadOut(math.clamp(since / 0.22, 0, 1)))
			else
				lineCheck.Visible = false
				rowBump.Scale = 1
			end
		elseif mode == "panel" then
			-- a check pops on the button's top centre, is held, then leaves
			local pop = Motion.Tokens.pop[1]
			if box and since < pop + DONE_PANEL + exitT then
				busy = true
				local s, fade = 1, 0
				if since < pop then
					s = if reduced then 1 else 0.6 + 0.4 * Motion.ease(since / pop, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
					fade = if reduced then 1 - since / pop else 0
				elseif since > pop + DONE_PANEL then
					local a = (since - pop - DONE_PANEL) / exitT
					s, fade = if reduced then 1 else 1 - 0.15 * a, a
				end
				local d = 56 * fit * s
				panelCheck.Size = UDim2.fromOffset(d, d)
				panelCheck.Position = UDim2.fromOffset(box.x + box.w / 2 - origin.X, box.y - origin.Y)
				panelCheck.ImageTransparency = math.clamp(fade, 0, 1)
				panelCheck.Visible = true
			else
				panelCheck.Visible = false
			end
		end
		if mode == "end" then
			if now >= doneUntil then
				-- the closing line has been held: it leaves (or the line that waited takes its place)
				local q = queued
				queued = nil
				endDone()
				say(if q then q.text else nil, if q then q.opts else nil)
				refresh()
			end
		elseif not busy then
			endDone()
			refresh()
		end
	end

	local function drawPips(now: number)
		local since = now - pipFillAt
		for i, s in pipScales do
			s.Scale = if i == pipPop and since < Motion.Tokens.pop[1] and not Motion.reduced() then 1.4 - 0.4 * Motion.ease(since / Motion.Tokens.pop[1], Enum.EasingStyle.Back, Enum.EasingDirection.Out) else 1
		end
	end

	-------------------------------------------------------------------- per frame (Motion's clock): the line, the pointer, the beacon
	local behindSide = 1 -- the edge arrow's side while the place is behind the camera (1 right, -1 left)
	-- round 30: the spotlight's gui, made the first time it shows (the guide's gui has a parent by then)
	local function ensureDim(): boolean
		if dimGui and dimGui.Parent then
			return true
		end
		local parent = gui.Parent
		if not parent then
			return false
		end
		local name = gui.Name .. "Dim"
		local old = parent:FindFirstChild(name)
		if old and old ~= dimGui then
			old:Destroy() -- a guide made again (the preview's reload)
		end
		local g = Kit.new("ScreenGui", {
			Name = name,
			ScreenInsets = Enum.ScreenInsets.None,
			IgnoreGuiInset = true,
			ResetOnSpawn = false,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			DisplayOrder = gui.DisplayOrder - 1,
			Enabled = false,
		})
		pcall(function()
			(g :: any).SafeAreaCompatibility = Enum.SafeAreaCompatibility.None
		end)
		pcall(function()
			(g :: any).ClipToDeviceSafeArea = false
		end)
		local f = Kit.frame({ Name = "Spot", BackgroundTransparency = 1, Active = false, Parent = g })
		pcall(function()
			(f :: any).Interactable = false
		end)
		spotCorner = Kit.new("UICorner", { Parent = f })
		local s = Kit.new("UIStroke", { Color = Theme.Color.GuideDim, Transparency = 1, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = Enum.LineJoinMode.Round, Parent = f })
		pcall(function()
			(s :: any).BorderStrokePosition = Enum.BorderStrokePosition.Outer
		end)
		spotStroke = s
		g.Parent = parent
		dimGui, spot = g, f
		return true
	end

	-- round 30: the spotlight off at once (and its stroke clear, so a gui someone else turns back on shows nothing)
	local function dimOff()
		dimLevel, spotRect = 0, nil
		if dimGui then
			dimGui.Enabled = false
		end
		if spotStroke then
			spotStroke.Transparency = 1
		end
		refresh()
	end
	-- review (round 30): the dim is its own gui, and the guide's loop stops while the guide's gui is off, so the dim
	-- follows the guide's gui here, outside the loop (a cinematic or the drop hiding the guide)
	local enabledConn = gui:GetPropertyChangedSignal("Enabled"):Connect(function()
		if not gui.Enabled then
			dimOff()
		end
	end)

	-- round 30: the spotlight, each frame: in over G.dimIn while the hand points at a button that shows, out over
	-- G.dimOut when it goes (a done stamp lifts it); the hole glides to a new target over G.spotGlide
	local function drawDim(now: number)
		local dt = math.clamp(now - dimAt, 0, 0.1)
		dimAt = now
		if not gui.Enabled then
			-- an API call while the guide is hidden must not turn the dim back on
			if dimLevel > 0 or (dimGui and dimGui.Enabled) then
				dimOff()
			end
			return
		end
		local t = pointTarget
		local want = t ~= nil and pointOpts.dim ~= false and handState == "in" and doneMode == nil and shown(t :: GuiObject)
		if want then
			dimLevel = math.min(1, dimLevel + dt / G.dimIn)
		else
			dimLevel = math.max(0, dimLevel - dt / G.dimOut)
		end
		if dimLevel <= 0 then
			dimOff()
			return
		end
		if not ensureDim() then
			return
		end
		if want then
			local target = t :: GuiObject
			local box = rectOf(target)
			local lit = pointOpts.spot
			if lit and shown(lit) then
				local o = lit :: GuiObject
				local r: Rect
				if o:IsA("TextLabel") then
					-- the words themselves, not their label's box (placed by the label's alignment)
					local p, size, tb = o.AbsolutePosition, o.AbsoluteSize, o.TextBounds
					local ax = if o.TextXAlignment == Enum.TextXAlignment.Left then 0 elseif o.TextXAlignment == Enum.TextXAlignment.Right then 1 else 0.5
					local ay = if o.TextYAlignment == Enum.TextYAlignment.Top then 0 elseif o.TextYAlignment == Enum.TextYAlignment.Bottom then 1 else 0.5
					local wx, wy = math.min(tb.X, size.X), math.min(tb.Y, size.Y)
					r = { x = p.X + (size.X - wx) * ax, y = p.Y + (size.Y - wy) * ay, w = wx, h = wy }
				else
					r = rectOf(o)
				end
				local x0, y0 = math.min(box.x, r.x), math.min(box.y, r.y)
				local x1, y1 = math.max(box.x + box.w, r.x + r.w), math.max(box.y + box.h, r.y + r.h)
				box = { x = x0, y = y0, w = x1 - x0, h = y1 - y0 }
			end
			local pad = G.halo * fit
			local goal = { x = box.x - pad, y = box.y - pad, w = box.w + 2 * pad, h = box.h + 2 * pad }
			local r = spotRect
			if r == nil or Motion.reduced() then
				spotRect = goal
			else
				local k = 1 - math.exp(-3 * dt / G.spotGlide) -- 95% of the way in G.spotGlide
				spotRect = { x = r.x + (goal.x - r.x) * k, y = r.y + (goal.y - r.y) * k, w = r.w + (goal.w - r.w) * k, h = r.h + (goal.h - r.h) * k }
			end
			spotRound = (if lit and not lit:IsA("TextLabel") then cornerOf(lit, box.w, box.h) elseif lit then 12 * fit else cornerOf(target, box.w, box.h)) + pad
		end
		local r = spotRect
		local g, f, c, s = dimGui, spot, spotCorner, spotStroke
		if not (r and g and f and c and s) then
			return
		end
		local origin = g.AbsolutePosition
		f.Position = UDim2.fromOffset(r.x - origin.X, r.y - origin.Y)
		f.Size = UDim2.fromOffset(r.w, r.h)
		c.CornerRadius = UDim.new(0, math.min(spotRound, math.min(r.w, r.h) / 2))
		local v = viewport()
		s.Thickness = v.X + v.Y -- from any hole to every corner of the screen
		s.Transparency = 1 - (1 - G.dim) * Motion.ease(dimLevel, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		g.Enabled = true
	end

	local function frame()
		local now = Motion.now()
		-- a line that waited for a done stamp
		local q = queued
		if q and now >= doneUntil and doneMode ~= "end" then
			queued = nil
			say(q.text, q.opts)
		end
		if #avoidList > 0 then
			placeLine()
		end
		drawPointer(now)
		drawDim(now)
		drawDone(now)
		if pipRow.Visible then
			drawPips(now)
		end

		local place = beaconTarget
		local camera = Workspace.CurrentCamera
		if place and camera then
			local meters = math.floor(distanceTo(place) * 0.28 + 0.5) -- 1 stud = 0.28 m (Roblox's character scale)
			local text = `{meters} m`
			if beaconDistance then
				beaconDistance.Text = text
			end
			if beaconArrow then
				local bob = if Motion.reduced() then 0 else math.sin(now * 2.4) * 8
				beaconArrow.Position = UDim2.new(0.5, 0, 0, 40 + bob)
			end
			local screen, onScreen = camera:WorldToScreenPoint(place)
			local origin, area = gui.AbsolutePosition, gui.AbsoluteSize
			if onScreen then
				edge.Visible = false
			else
				-- off the screen: an arrow on the edge, pointing the way
				local centre = area / 2
				local dir: Vector2
				local at: Vector2
				if screen.Z < 0 then
					-- round 30: behind the camera: on the left or right edge at 45% height, pointing sideways (the
					-- side changes only once the place is 2 studs past the middle, so it does not flicker)
					local rel = camera.CFrame:PointToObjectSpace(place)
					if rel.X > 2 then
						behindSide = 1
					elseif rel.X < -2 then
						behindSide = -1
					end
					dir = Vector2.new(behindSide, 0)
					local m = EDGE_MARGIN * fit
					local x = if behindSide > 0 then area.X - m else m
					local y = area.Y * 0.45
					-- review (round 30): off the HUD on that edge (Odds and the daily gift on the right, the menu on
					-- the left of a desktop or tablet): the nearest clear height, the disc and its distance words
					local half, words = 48 * fit, (64 + 60) * fit
					local x0 = if behindSide > 0 then x - words else x - half
					local x1 = if behindSide > 0 then x + half else x + words
					local rects = {}
					for _, part in avoidList do
						if shown(part) then
							local p = part.AbsolutePosition - origin
							table.insert(rects, { x = p.X, y = p.Y, w = part.AbsoluteSize.X, h = part.AbsoluteSize.Y })
						end
					end
					local function free(cy: number): boolean
						for _, r in rects do
							if r.x < x1 and r.x + r.w > x0 and r.y < cy + half and r.y + r.h > cy - half then
								return false
							end
						end
						return true
					end
					if not free(y) then
						local best: number? = nil
						for _, r in rects do
							for _, cy in { r.y - half - 1, r.y + r.h + half + 1 } do
								cy = math.clamp(cy, m, area.Y - m)
								if free(cy) and (best == nil or math.abs(cy - y) < math.abs((best :: number) - y)) then
									best = cy
								end
							end
						end
						y = best or y
					end
					at = Vector2.new(x, y)
				else
					dir = Vector2.new(screen.X, screen.Y) - origin - centre
					if dir.Magnitude < 1 then
						dir = Vector2.new(0, 1)
					end
					local half = centre - Vector2.new(EDGE_MARGIN, EDGE_MARGIN) * fit
					local reach = math.min(half.X / math.max(math.abs(dir.X), 1e-3), half.Y / math.max(math.abs(dir.Y), 1e-3))
					at = centre + dir * reach
				end
				edge.Position = UDim2.fromOffset(at.X, at.Y)
				edgeArrow.Rotation = math.deg(math.atan2(dir.Y, dir.X)) + 90 -- the arrow art points up
				local inward = -dir.Unit
				edgeDistance.Position = UDim2.new(0.5, inward.X * 64, 0.5, inward.Y * 58)
				edgeDistance.Text = text
				edge.Visible = true
			end
		else
			edge.Visible = false
		end
	end
	local loop = Motion.idle(layer, function()
		frame()
	end)

	-------------------------------------------------------------------- API
	say = function(text: string?, opts: SayOpts?)
		if Motion.now() < doneUntil then
			-- round 30: a step's done stamp is held a moment: the next line waits for it
			queued = { text = text, opts = opts }
			refresh()
			return
		end
		lineIntent += 1
		local mine = lineIntent
		if text == nil or text == "" then
			if line.Visible and not Motion.reduced() then
				-- it shrinks away (Motion's exit), then hides
				local tween = Motion.tween(lineFit, "exit", { Scale = fit * 0.7 })
				lineExit = tween
				tween.Completed:Once(function()
					if lineExit == tween then
						lineExit = nil
					end
					if lineIntent == mine then
						line.Visible = false
						lineFit.Scale = fit
						refresh()
					end
				end)
			else
				line.Visible = false
				refresh()
			end
			return
		end
		-- compared upper-cased (the label holds it so): a mixed-case line sent again each frame does not pop
		local upper = string.upper(text)
		-- 2026-12-18: the coach card's parts (a plain say() turns them off)
		local coach = opts ~= nil
		local stepLine = if opts and opts.step and opts.of then `STEP {opts.step} OF {opts.of}` else ""
		local why = if opts then opts.why or "" else ""
		local changed = lineText.Text ~= upper or not line.Visible or plate.Visible ~= coach or stepText.Text ~= stepLine or whyText.Text ~= why
		if lineExit then
			-- the line was leaving: stop the shrink and pop it back
			lineExit:Cancel()
			lineExit = nil
			changed = true
		end
		if changed and doneMode == "line" then
			-- review (round 30): a new line ends the step's stamp: its words go back to ink, the check leaves with the
			-- old line (it showed the next step in the stamp's green with the check on it for 0.12 s)
			endDone()
		end
		lineText.Text = upper
		plate.Visible = coach
		paw.Visible = not coach
		coachStroke.Enabled = coach
		lineText.TextSize = if coach then COACH_TEXT else 28
		lineInk = if coach then WHITE else Theme.Color.PaperInk
		if doneMode ~= "end" then
			lineText.TextColor3 = lineInk
		end
		colList.HorizontalAlignment = if coach then Enum.HorizontalAlignment.Left else Enum.HorizontalAlignment.Center
		stepText.Text = stepLine
		stepText.Visible = stepLine ~= ""
		local guideName = if opts and opts.guide then opts.guide else "animal_Bunny"
		if guideName ~= plateArtName then
			plateArtName = guideName
			Assets.Apply(plateArt, guideName)
		end
		whyText.Text = why
		whyText.Visible = why ~= ""
		if why ~= "" then
			-- 2026-12-18 phone check: at 14 px on the Galaxy A16 the Body words draw 2.5% wider than measured, so a reason
			-- that just fits wrapped its last word ("animal!") alone onto a second row; 6% and 4 units of slack keep it on one
			whyText.Size = UDim2.fromOffset(math.min(math.ceil(Kit.textWidth(why, COACH_WHY_SIZE, "Body") * 1.06) + 4, COACH_WHY), 0)
		end
		-- round 30: the words' width is measured, not left to AutomaticSize: wrapped words inside the line's auto-sized
		-- column kept the last line's width (DIG AGAIN! after a shorter line showed only DIG). One line up to
		-- LINE_WRAP units, wrapped past that (a long line on one row would not fit between the phone's corner cards)
		local width = math.min(math.ceil(Kit.textWidth(upper, lineText.TextSize, "Display")) + 2, if coach then COACH_WRAP else LINE_WRAP)
		lineText.AutomaticSize = Enum.AutomaticSize.Y
		lineText.Size = UDim2.fromOffset(width, 0)
		line.Visible = true
		refresh()
		if changed and not Motion.reduced() then
			lineFit.Scale = fit * 0.82
			Motion.tween(lineFit, "pop", { Scale = fit })
		elseif changed then
			lineFit.Scale = fit
		end
		zoneCache = nil
		frame()
	end

	local function point(target: GuiObject?, side: PointSide?, opts: PointOpts?)
		local now = Motion.now()
		local before = pointTarget
		pointSide = if side == nil or side == "below" then "auto" else side
		local wasRead = pointOpts.read
		-- review (round 30): point(nil) keeps the leaving step's options for the exit (hand = false: no glove flashes
		-- on a gamepad as it leaves; read and beat keep their places); the next point replaces them
		if target ~= nil or opts ~= nil then
			pointOpts = opts or {}
		end
		if pointOpts.read ~= wasRead then
			zoneCache = nil -- the target's own words weigh differently
		end
		if target ~= nil and target == before then
			frame()
			return
		end
		pointTarget = target
		zoneCache, lastCentre = nil, nil
		if target == nil then
			if handState == "in" then
				handState, exitAt, exitTarget = "out", now, before
			end
			glideFrom = nil
		else
			pick, challenger = nil, nil
			firstEnter = true
			local tip = drawnTip
			if handState == "in" and tip and before ~= nil and now >= enterAt and not Motion.reduced() and shown(target) then
				-- already pointing: it glides over to the new button, with no exit and no new entrance
				local box = rectOf(target)
				local c = Vector2.new(box.x + box.w / 2, box.y + box.h / 2) - gui.AbsolutePosition
				glideFrom = { tip = tip, rot = drawnRot }
				glideAt = now
				glideTime = math.clamp(G.glideMin + 0.012 * math.sqrt((c - tip).Magnitude), G.glideMin, G.glideMax)
				firstEnter = false
			else
				-- a fresh entrance (drawPointer starts it as soon as the button shows)
				glideFrom = nil
				if handState == "in" then
					handState = "off"
				end
			end
		end
		refresh()
		frame()
	end

	local function beacon(target: Vector3?, alwaysOnTop: boolean?)
		beaconTarget = target
		if not target then
			if beaconPart then
				beaconPart:Destroy()
			end
			beaconPart, beaconBill, beaconDistance, beaconArrow = nil, nil, nil, nil
			edge.Visible = false
			refresh()
			return
		end
		if not beaconPart then
			local part = Instance.new("Part")
			part.Name = "GuideBeacon"
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.Transparency = 1
			part.Size = Vector3.new(1, 1, 1)
			-- a BillboardGui sized in pixels: the arrow keeps its size at any distance
			local bill = Instance.new("BillboardGui")
			bill.Name = "Beacon"
			bill.Size = UDim2.fromOffset(120, 140)
			bill.StudsOffsetWorldSpace = Vector3.new(0, 5, 0)
			bill.LightInfluence = 0
			bill.MaxDistance = 2000
			bill.ResetOnSpawn = false
			bill.Adornee = part
			bill.Parent = part
			-- the distance on top, the arrow under it with its tip toward the spot (under the arrow, the
			-- ground hid the distance whenever the billboard was not drawn on top)
			local distance = Kit.text({ Name = "Distance", Text = "", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 0), Size = UDim2.fromOffset(120, 34), TextSize = 26, Font = "Display", Color = GOLD, Stroke = 3, Parent = bill })
			local arrow = Kit.image("icon_upgrade", { Name = "Arrow", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 40), Size = UDim2.fromOffset(88, 88), Rotation = 180, Parent = bill })
			part.Parent = Workspace
			beaconPart, beaconBill, beaconDistance, beaconArrow = part, bill, distance, arrow
		end
		local part, bill = beaconPart, beaconBill
		if part and bill then
			part.Position = target
			-- in the game the arrow shows through walls; Studio's screen_capture leaves out AlwaysOnTop
			-- billboards, so the preview passes false
			bill.AlwaysOnTop = alwaysOnTop ~= false
		end
		refresh()
		frame()
	end

	local insetTop = 58
	local belowAbs: number? = nil
	-- under Roblox's top bar, centred in the safe area; under the dig bar or a panel's edge when one stands
	-- there too; and under any HUD part in its way (round 29: on phones a long line touched the coins card at
	-- the top right). The line's settled size: the pop scales it for a moment.
	placeLine = function()
		local y = insetTop + 10 * math.max(fit, 1)
		local under = belowAbs
		if under then
			y = math.max(y, under - gui.AbsolutePosition.Y + 8)
		end
		local midX = gui.AbsoluteSize.X / 2
		local x = midX
		if #avoidList > 0 and line.Visible then
			local origin = gui.AbsolutePosition
			local settle = fit / math.max(lineFit.Scale, 0.01)
			local halfW = line.AbsoluteSize.X * settle / 2
			local h = line.AbsoluteSize.Y * settle
			local margin = 8 * math.max(fit, 0.7)
			local parts: { Rect } = {}
			for _, part in avoidList do
				if shown(part) then
					local at = part.AbsolutePosition - origin
					table.insert(parts, { x = at.X, y = at.Y, w = part.AbsoluteSize.X, h = part.AbsoluteSize.Y })
				end
			end
			local function clear(cx: number, cy: number): boolean
				for _, r in parts do
					if r.x < cx + halfW + margin and r.x + r.w > cx - halfW - margin and r.y < cy + h + margin and r.y + r.h > cy - margin then
						return false
					end
				end
				return true
			end
			if not clear(x, y) then
				-- round 30: first slide sideways, to the free gap nearest the middle (the line stays at the top);
				-- only when no gap is wide enough does it drop under the parts in its way
				local lo, hi = halfW + margin, gui.AbsoluteSize.X - halfW - margin
				local best: number? = nil
				if hi >= lo then
					for _, r in parts do
						for _, cx in { r.x - margin - halfW - 1, r.x + r.w + margin + halfW + 1 } do
							cx = math.clamp(cx, lo, hi)
							if clear(cx, y) and (best == nil or math.abs(cx - midX) < math.abs((best :: number) - midX)) then
								best = cx
							end
						end
					end
				end
				if best then
					x = best
				else
					-- twice, in case dropping under one part brings the line into another
					for _ = 1, 2 do
						for _, r in parts do
							local acrossX = r.x < x + halfW + margin and r.x + r.w > x - halfW - margin
							local acrossY = r.y < y + h + margin and r.y + r.h > y - margin
							if acrossX and acrossY then
								y = r.y + r.h + margin
							end
						end
					end
				end
			end
		end
		if line.Position.Y.Offset ~= y or line.Position.X.Offset ~= x or line.Position.X.Scale ~= 0 then
			line.Position = UDim2.new(0, x, 0, y)
			zoneCache = nil
		end
	end

	local function layout(p: Device.Profile)
		fit = p.hud
		touch = p.touch
		lineFit.Scale = p.hud
		edgeFit.Scale = p.hud
		insetTop = p.insetTop or 58
		if handState ~= "out" then
			pick = nil -- (while the hand leaves it keeps its pose, so the exit plays)
		end
		challenger, lastCentre, zoneCache = nil, nil, nil
		placeLine()
		frame()
	end

	local function below(absY: number?)
		belowAbs = absY
		placeLine()
	end

	local function avoid(list: { GuiObject }?)
		avoidList = list or {}
		zoneCache = nil
		placeLine()
	end

	local function keep(list: { GuiObject }?)
		keepList = list or {}
		if handState ~= "out" then
			pick = nil -- (while the hand leaves it keeps its pose, so the exit plays)
		end
		challenger, zoneCache = nil, nil
	end

	-- round 30: a step is finished. The hand leaves; a green ring leaves the button; with a line, a check slams onto
	-- its end and the words turn green, held 0.7 s (the next say() waits); without one (a panel's step) a check pops
	-- on the button. text: the closing line instead, held `hold` seconds, with a pinch of dirt off the strip
	local function done(opts: DoneOpts?)
		local o = opts or {}
		local now = Motion.now()
		local target = pointTarget or exitTarget
		-- review (round 30): a closing line is held: a done() without words keeps that line's own exit (and any say()
		-- waiting for it), and plays only the ring; else the closing line stayed on screen for good
		local heldEnd = doneMode == "end" and not o.text
		local endUntil, endQueued = doneUntil, queued
		endDone()
		queued = nil
		if target and shown(target) then
			local box = rectOf(target)
			doneBox, doneCorner = box, cornerOf(target, box.w, box.h)
		end
		point(nil)
		doneAt = now
		if heldEnd then
			doneMode, doneUntil, queued = "end", endUntil, endQueued
			lineText.TextColor3 = Theme.Swatch.Green.lip
			Kit.sound("guideDone")
		elseif o.text then
			say(o.text)
			doneMode = "end"
			doneUntil = now + (o.hold or 2.5)
			lineText.TextColor3 = Theme.Swatch.Green.lip
			local r = lineRect()
			if r and not Motion.reduced() then
				local origin = gui.AbsolutePosition
				Motion.burst(layer, Vector2.new(r.x + r.w / 2 - origin.X, r.y + r.h - origin.Y), { count = 8, spread = r.w * 0.5, up = 220, side = 160, size = 16, life = 0.6, puffs = 1, zIndex = 39 })
			end
			Kit.sound("guideEnd")
		elseif o.quiet then
			doneMode = "quiet"
		elseif line.Visible then
			doneMode = "line"
			doneUntil = now + DONE_HOLD
			lineText.TextColor3 = Theme.Swatch.Green.lip
			Kit.sound("guideDone")
		else
			doneMode = "panel"
			Kit.sound("guideDone")
		end
		refresh()
		frame()
	end

	-- round 30: paws under the words: `filled` of `total` (nil hides). A paw that fills pops
	local function pips(filled: number?, total: number?)
		if filled == nil or total == nil or total <= 0 then
			pipRow.Visible = false
			pipFilled, pipTotal = 0, 0
			zoneCache = nil
			return
		end
		while #pipImages < total do
			local i = #pipImages + 1
			local img = Kit.image("icon_paw", { Name = "Pip" .. i, Size = UDim2.fromOffset(22, 22), LayoutOrder = i, ZIndex = 42, Parent = pipRow })
			table.insert(pipImages, img)
			table.insert(pipScales, Kit.new("UIScale", { Name = "Pop", Parent = img }))
		end
		if total == pipTotal and filled > pipFilled then
			pipFillAt, pipPop = Motion.now(), filled
		end
		pipFilled, pipTotal = filled, total
		for i, img in pipImages do
			img.Visible = i <= total
			-- an empty paw is a faint print (a tint alone left all three looking filled on the paper)
			img.ImageColor3 = if i <= filled then WHITE else Theme.Color.PaperLine
			img.ImageTransparency = if i <= filled then 0 else 0.6
		end
		pipRow.Visible = true
		zoneCache = nil
		refresh()
	end

	-- round 30: everything off at once, with no exits
	local function clear()
		lineIntent += 1
		local exit = lineExit
		if exit then
			exit:Cancel()
			lineExit = nil
		end
		endDone()
		queued = nil
		line.Visible = false
		lineFit.Scale = fit
		pips(nil)
		pointTarget, exitTarget, glideFrom = nil, nil, nil
		handState, firstEnter = "off", true
		pick, challenger = nil, nil
		keepList = {}
		hidePointer()
		pointOpts = {}
		dimOff()
		beacon(nil)
		refresh()
	end

	local function destroy()
		loop.stop()
		enabledConn:Disconnect()
		beacon(nil)
		if dimGui then
			dimGui:Destroy()
		end
		layer:Destroy()
	end

	local function lineBottom(): number?
		if not line.Visible then
			return nil
		end
		-- from the line's set position (AbsolutePosition lags a frame after a move) and its settled size
		-- (the pop scales it for a moment)
		return gui.AbsolutePosition.Y + line.Position.Y.Offset + line.AbsoluteSize.Y * (fit / math.max(lineFit.Scale, 0.01))
	end

	local function debug(): Debug
		local origin = gui.AbsolutePosition
		local d: Debug = { shown = hand.Visible, line = lineRect(), edge = if edge.Visible then rectOf(edge) else nil }
		local tip = contactTip
		if hand.Visible and tip then
			d.tip = tip + origin
			local sx, sy = hand.Size.X.Offset, hand.Size.Y.Offset
			local c = Vector2.new(hand.Position.X.Offset, hand.Position.Y.Offset) + origin
			local corners = {}
			for _, uv in { { GLOVE_BOX[1], GLOVE_BOX[2] }, { GLOVE_BOX[3], GLOVE_BOX[2] }, { GLOVE_BOX[3], GLOVE_BOX[4] }, { GLOVE_BOX[1], GLOVE_BOX[4] } } do
				table.insert(corners, c + rotate(Vector2.new((uv[1] - 0.5) * sx, (uv[2] - 0.5) * sy), hand.Rotation))
			end
			d.glove = corners
			d.hand = { centre = c, size = Vector2.new(sx, sy), rotation = hand.Rotation }
			local p = pick
			if p then
				d.angle, d.scale, d.cost = p.angle, p.scale, p.cost
			end
			d.trace = trace
		end
		local target = pointTarget
		if target and target.Parent then
			d.target = rectOf(target)
		end
		return d
	end

	return { say = say, point = point, beacon = beacon, layout = layout, destroy = destroy, lineBottom = lineBottom, below = below, avoid = avoid, keep = keep, done = done, pips = pips, clear = clear, debug = debug }
end

return Guide
