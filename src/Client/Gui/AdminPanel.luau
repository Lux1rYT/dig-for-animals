--!strict
-- Dig for Animals: Gui/AdminPanel
-- Install: StarterPlayerScripts/Client/Gui/AdminPanel (ModuleScript)
--
-- DIGCAST TX-1, the admin desk (draft, 2026-12-06). Max (2026-12-05): "make an admin panel that i can send messages,
-- change weather events, change server luck and etc on ALL servers ... The GUI doesnt have to match the games theme just
-- make it unique and good, come up with ur own designs and more buttons if that is needed."
-- Picked by a design workflow (three directions and a judge): a warm graphite broadcast transmitter. A key-switch sets the
-- reach (THIS SERVER or ALL SERVERS). In ALL the frame turns red, a hazard tape runs under the header and every verb names
-- the reach. Running effects sit as cartridges in the ON AIR bay, each with a countdown and a STOP key.
-- SAMPLE ONLY: the frame, the LUCK page, the bay, the preset bank and four states (idle, confirm, sent, partial). The other
-- pages (AIR, CAST, SKY, EVENTS, PLAYERS, NETWORK, LOG) come after Max's verdict.
-- It renders what set() is given. Every action is a request: the server checks the admin, the role and the limits, does
-- the work and reports back; the GUI never decides an outcome. Not wired; untested in a live game.
-- Its own look (Max exempted it from the game's style): the colours, fonts and timings are in the tables below, not Theme.
-- Drawn in design units on an 880 x 448 canvas with one UIScale (0.749 on an iPhone 7, 0.737 on a Galaxy A16: text 17
-- units = 12.5 px or more, taps 60 units = 44.2 px or more, gaps 11 units = 8.1 px or more).

local TweenService = game:GetService("TweenService")
local Motion = require(script.Parent.Motion)

local AdminPanel = {}

local W, H = 880, 448 -- 448 tall: the Galaxy A16 (685 x 338 inside its insets) draws it at 0.737, taps 44.2 px
local SCALE_MIN, SCALE_MAX = 0.72, 1.25
local MONO_ADVANCE = 0.482 -- RobotoMono's advance per unit of text size (measured: 16 characters at 17 = 131 units)

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

local C = {
	body = rgb(34, 30, 27),
	faceTop = rgb(50, 45, 39),
	faceBottom = rgb(42, 38, 33),
	well = rgb(16, 14, 12),
	bevel = rgb(78, 70, 61),
	depth = rgb(22, 19, 17),
	capTop = rgb(66, 60, 53),
	capBottom = rgb(48, 43, 38),
	capDown = rgb(38, 34, 30),
	faderTop = rgb(92, 84, 74),
	faderBottom = rgb(52, 47, 41),
	ink = rgb(236, 226, 204),
	dim = rgb(164, 154, 138),
	tape = rgb(234, 223, 190),
	tapeInk = rgb(40, 34, 28),
	amber = rgb(255, 178, 58),
	ghost = rgb(64, 46, 22),
	red = rgb(236, 60, 42),
	redDeep = rgb(104, 22, 16),
	redGlow = rgb(255, 118, 94),
	redText = rgb(255, 240, 228),
	redLine = rgb(255, 214, 200),
	cyan = rgb(70, 206, 222),
	cyanDeep = rgb(18, 58, 64),
	cyanTop = rgb(40, 130, 142),
	cyanText = rgb(230, 250, 252),
	green = rgb(126, 220, 104),
	seg = rgb(60, 54, 48),
	refused = rgb(190, 40, 30),
	refusedInk = rgb(255, 244, 236),
	failed = rgb(12, 11, 10),
	failedInk = rgb(255, 96, 76),
	stop = rgb(120, 26, 20),
	stopEdge = rgb(255, 90, 70),
	txIdle = rgb(70, 28, 22),
	rxIdle = rgb(30, 52, 28),
	screw = rgb(128, 120, 108),
	slot = rgb(44, 40, 36),
	knobTop = rgb(200, 194, 182),
	knobBottom = rgb(118, 110, 98),
	knobSlot = rgb(30, 27, 24),
	knobEdge = rgb(40, 36, 31),
	lampOff = rgb(36, 32, 28),
	lampThisText = rgb(200, 246, 252),
	lampAllText = rgb(255, 226, 214),
	housingEdge = rgb(70, 63, 55),
	bayEdge = rgb(58, 52, 46),
	cardFill = rgb(22, 19, 17),
	pipOff = rgb(60, 40, 24),
}

local function fam(name: string, weight: Enum.FontWeight?): Font
	return Font.new("rbxasset://fonts/families/" .. name .. ".json", weight or Enum.FontWeight.Regular)
end

local F = {
	silk = fam("Michroma"), -- labels of 3 to 12 characters (about 11 units a character at 17)
	key = fam("Oswald", Enum.FontWeight.SemiBold), -- the preset keys' legends
	tape = fam("SpecialElite"), -- masking-tape labels, never under 18 units
	mono = fam("RobotoMono", Enum.FontWeight.Bold), -- readouts, values, chips
	monoMed = fam("RobotoMono", Enum.FontWeight.Medium), -- log lines
	body = fam("BuilderSans", Enum.FontWeight.Medium),
	bodyBold = fam("BuilderSans", Enum.FontWeight.Bold),
}

-- seconds (TweenService and Motion's clock)
local T = {
	press = 0.06,
	release = 0.10,
	tapeSpeed = 16, -- units a second
	tile = 20, -- the hazard tape's tile (two stripes a tile, so the tiles join)
	pulse = 1.2,
	sweep = 0.6,
}

local PAGES = { "AIR", "CAST", "SKY", "LUCK", "EVENTS", "PLAYERS", "NETWORK", "LOG" }

export type Effect = {
	id: string,
	label: string, -- "AURORA", "GOLD RUSH", "x3 LUCK"
	scope: string, -- "ALL" | "THIS" | "SRV"
	page: string?, -- the preset key whose pip pulses while it runs ("SKY", "EVENTS", "LUCK")
	color: Color3, -- the spine (a sky event's mutation colour)
	applied: number?,
	total: number?,
	note: string?, -- in place of applied (Gold Rush: its layer)
	left: number, -- seconds
	length: number, -- seconds (the progress bar)
	endsAt: number?, -- server time; when given, the countdown follows workspace:GetServerTimeNow()
}

export type LogLine = { t: string, scope: string, what: string, result: string } -- result: "41/42", "OK", "REFUSED", "FAILED"

export type State = {
	scope: string?, -- "ALL" | "THIS"
	servers: number,
	players: number,
	here: { id: string, players: number },
	page: string?,
	luck: { now: number, left: number?, cap: number, stops: { number }, pick: number, minuteStops: { number }, minutes: number, shovel: number, snack: number },
	effects: { Effect },
	log: { LogLine },
	view: string?, -- "idle" | "confirm" | "sent" | "partial"
	confirm: { summary: string, facts: { { string } }, hold: number }?,
	tx: { acks: number, total: number }?,
	partial: { applied: number, total: number }?,
}

export type Handlers = {
	request: ((req: { [string]: any }) -> ())?,
	execute: (() -> ())?,
	stop: ((id: string) -> ())?,
}

---------------------------------------------------------------------------
-- building blocks
---------------------------------------------------------------------------

local function make(class: string, props: { [string]: any }, parent: Instance?): any
	local o = Instance.new(class)
	if o:IsA("GuiObject") then
		o.BorderSizePixel = 0
	end
	for k, v in props do
		(o :: any)[k] = v
	end
	if parent then
		o.Parent = parent
	end
	return o
end

local function box(parent: Instance, name: string, x: number, y: number, w: number, h: number, color: Color3?, z: number?): Frame
	return make("Frame", { Name = name, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = color or C.body, BackgroundTransparency = if color then 0 else 1, ZIndex = z or 1 }, parent)
end

local function corner(o: Instance, r: number)
	make("UICorner", { CornerRadius = UDim.new(0, r) }, o)
end

local function stroke(o: Instance, t: number, color: Color3, transparency: number?): UIStroke
	return make("UIStroke", { Thickness = t, Color = color, Transparency = transparency or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
end

-- a UIGradient multiplies the background colour: the frame goes white so the gradient's colours are the ones drawn
local WHITE = Color3.new(1, 1, 1)
local function grad(o: Instance, top: Color3, bottom: Color3, rot: number?): UIGradient
	if o:IsA("GuiObject") then
		o.BackgroundColor3 = WHITE
	end
	return make("UIGradient", { Color = ColorSequence.new(top, bottom), Rotation = rot or 90 }, o)
end

local LEFT, CENTER, RIGHT = Enum.TextXAlignment.Left, Enum.TextXAlignment.Center, Enum.TextXAlignment.Right

local function text(parent: Instance, name: string, x: number, y: number, w: number, h: number, str: string, font: Font, size: number, color: Color3, align: Enum.TextXAlignment?, z: number?): TextLabel
	return make("TextLabel", { Name = name, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, Text = str, FontFace = font, TextSize = size, TextColor3 = color, TextXAlignment = align or LEFT, TextYAlignment = Enum.TextYAlignment.Center, ZIndex = z or 1 }, parent)
end

local function circle(parent: Instance, name: string, cx: number, cy: number, d: number, color: Color3, z: number?): Frame
	local f = box(parent, name, cx - d / 2, cy - d / 2, d, d, color, z)
	corner(f, math.ceil(d / 2))
	return f
end

-- RobotoMono is monospaced: a string's width is its character count times the advance
local function monoWidth(str: string, size: number): number
	return (utf8.len(str) or #str) * size * MONO_ADVANCE
end

local function clock(seconds: number): string
	local s = math.max(0, math.floor(seconds + 0.5))
	if s >= 3600 then
		return string.format("%d:%02d:%02d", s // 3600, (s // 60) % 60, s % 60)
	end
	return string.format("%02d:%02d", s // 60, s % 60)
end

local function mult(n: number): string
	return if n == math.floor(n) then "x" .. tostring(n) else "x" .. string.format("%.1f", n)
end

local function minutesText(m: number): string
	return if m > 60 and m % 60 == 0 then tostring(m // 60) .. "h" else tostring(m) .. "m"
end

local function tapped(input: InputObject): boolean
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

-- A hardware key. The TextButton takes the tap over its whole box; the cap inside goes down 3 units while pressed (a
-- latched key rests 3 units down). Returns the button and its cap (put legends on the cap).
local function key(parent: Instance, name: string, x: number, y: number, w: number, h: number, z: number?): (TextButton, Frame)
	local zz = z or 3
	local b: TextButton = make("TextButton", { Name = name, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = zz }, parent)
	local depthStrip = box(b, "Depth", 0, 4, w, h - 4, C.depth, zz)
	corner(depthStrip, 8)
	local cap = box(b, "Cap", 0, 0, w, h - 4, C.capTop, zz + 1)
	corner(cap, 8)
	cap:SetAttribute("Rest", 0)
	grad(cap, C.capTop, C.capBottom)
	box(cap, "Shine", 6, 1, w - 12, 1, C.bevel, zz + 1)
	b.InputBegan:Connect(function(input)
		if tapped(input) then
			local rest = cap:GetAttribute("Rest") :: number
			TweenService:Create(cap, TweenInfo.new(T.press, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(0, rest + 3) }):Play()
		end
	end)
	b.InputEnded:Connect(function(input)
		if tapped(input) then
			local rest = cap:GetAttribute("Rest") :: number
			TweenService:Create(cap, TweenInfo.new(T.release, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(0, rest) }):Play()
		end
	end)
	return b, cap
end

local function latch(cap: Frame, on: boolean)
	local rest = if on then 3 else 0
	cap:SetAttribute("Rest", rest)
	cap.Position = UDim2.fromOffset(0, rest)
	local g = cap:FindFirstChildOfClass("UIGradient")
	if g then
		g.Enabled = not on
	end
	cap.BackgroundColor3 = if on then C.capDown else WHITE
end

-- Hazard stripes filling a box: square tiles with a stepped UIGradient at 45 degrees (two stripes a tile, so the tiles
-- join), inside an unrotated clip frame. Returns the clip frame and the strip (move the strip by up to one tile to scroll).
local function hazard(parent: Instance, name: string, x: number, y: number, w: number, h: number, z: number): (Frame, Frame)
	local clip = box(parent, name, x, y, w, h, C.depth, z)
	clip.ClipsDescendants = true
	local strip = box(clip, "Strip", 0, 0, w + T.tile, h, nil, z)
	local cols = math.ceil((w + T.tile) / T.tile)
	local rows = math.max(1, math.ceil(h / T.tile))
	local oy = (h - rows * T.tile) / 2
	local seq = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.25, 0),
		NumberSequenceKeypoint.new(0.2501, 1),
		NumberSequenceKeypoint.new(0.5, 1),
		NumberSequenceKeypoint.new(0.5001, 0),
		NumberSequenceKeypoint.new(0.75, 0),
		NumberSequenceKeypoint.new(0.7501, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
	for r = 0, rows - 1 do
		for c = 0, cols - 1 do
			local tile = box(strip, "T", c * T.tile, oy + r * T.tile, T.tile, T.tile, C.red, z)
			make("UIGradient", { Rotation = 45, Transparency = seq }, tile)
		end
	end
	return clip, strip
end

-- Masking tape with torn ends (small squares of the plate's colour turned 45 degrees on each short edge).
local function tape(parent: Instance, name: string, x: number, y: number, w: number, h: number, str: string, font: Font, size: number, rot: number, fill: Color3?, ink: Color3?, edge: Color3?, z: number?): (Frame, TextLabel)
	local zz = z or 4
	local t = box(parent, name, x, y, w, h, fill or C.tape, zz)
	t.Rotation = rot
	local label = text(t, "Text", 8, 0, w - 16, h, str, font, size, ink or C.tapeInk, CENTER, zz + 1)
	if edge then
		for i = 0, 2 do
			for _, side in { -3, w - 3 } do
				local nub = box(t, "Torn", side, 3 + i * ((h - 12) / 2), 6, 6, edge, zz + 1)
				nub.Rotation = 45
			end
		end
	end
	return t, label
end

-- A VFD readout: live amber digits over dim ghost segments of the same font and size.
local function vfd(parent: Instance, name: string, x: number, y: number, w: number, h: number, size: number, align: Enum.TextXAlignment, z: number): TextLabel
	local ghost = text(parent, name .. "Ghost", x, y, w, h, "", F.mono, size, C.ghost, align, z)
	local live = text(parent, name, x, y, w, h, "", F.mono, size, C.amber, align, z + 1)
	live:GetPropertyChangedSignal("Text"):Connect(function()
		ghost.Text = (live.Text:gsub("[%w]", "8"))
	end)
	return live
end

-- The signal glyph: a dot and three arcs (rings clipped to their right half).
local function waves(parent: Instance, cx: number, cy: number, color: Color3, z: number)
	circle(parent, "WaveDot", cx, cy, 6, color, z)
	local clip = box(parent, "Waves", cx + 2, cy - 19, 20, 38, nil, z)
	clip.ClipsDescendants = true
	for i, r in { 8, 13, 18 } do
		local ring = box(clip, "Ring" .. i, -2 - r, 19 - r, r * 2, r * 2, nil, z)
		corner(ring, r)
		stroke(ring, 2, color)
	end
end

---------------------------------------------------------------------------
-- the panel
---------------------------------------------------------------------------

function AdminPanel.new(gui: ScreenGui, handlers: Handlers?)
	local h: Handlers = handlers or {}
	local state: State? = nil
	local scope = "THIS" -- the reach of the next request (the panel opens on THIS)
	local page = "LUCK"
	local pick, minutes = 3, 15
	local render: () -> ()

	local root = make("Frame", { Name = "DigcastTX", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(W, H), BackgroundColor3 = C.body, ZIndex = 1 }, gui)
	corner(root, 12)
	local frameStroke = stroke(root, 2, C.cyan)
	local uiScale = make("UIScale", { Scale = 0.749 }, root)

	-- screws: one in the header's free corner (CLOSE fills the other), two at the bank's ends
	for i, p in { { 8, 8, 12 }, { 3, 408, 140 }, { 865, 408, 33 } } do
		local s = circle(root, "Screw" .. i, p[1] + 6, p[2] + 6, 12, C.screw, 4)
		local slotMark = box(s, "Slot", 1, 5, 10, 2, C.slot, 4)
		slotMark.Rotation = p[3]
	end

	-------------------------------------------------------------------- header
	local header = box(root, "Header", 0, 0, W, 64, C.faceTop, 2)
	corner(header, 12)
	grad(header, C.faceTop, C.faceBottom)
	box(header, "Square", 0, 52, W, 12, C.faceBottom, 2) -- square bottom corners
	box(header, "Shine", 14, 0, W - 28, 1, C.bevel, 3)
	-- the vent grille lies under Roblox's own top-left buttons on phones (decoration only, never a tap)
	for i = 0, 4 do
		box(header, "Vent" .. i, 24, 13 + i * 8, 182, 4, C.well, 3)
		box(header, "VentShine" .. i, 24, 17 + i * 8, 182, 1, C.bevel, 3)
	end
	text(header, "Brand", 218, 7, 92, 24, "DIGCAST", F.silk, 18, C.ink, LEFT, 3)
	text(header, "Model", 312, 7, 60, 24, "TX-1", F.mono, 18, C.amber, LEFT, 3)
	local srvLine = text(header, "Server", 218, 33, 168, 22, "", F.mono, 17, C.dim, LEFT, 3)

	-- the scope key-switch
	local switch: TextButton = make("TextButton", { Name = "Scope", Position = UDim2.fromOffset(392, 2), Size = UDim2.fromOffset(248, 60), BackgroundColor3 = C.well, Text = "", AutoButtonColor = false, ZIndex = 3 }, header)
	corner(switch, 10)
	stroke(switch, 2, C.housingEdge)
	local function lamp(name: string, x: number, line1: string): (Frame, TextLabel, TextLabel, UIStroke)
		local l = box(switch, name, x, 6, 84, 48, C.lampOff, 4)
		corner(l, 6)
		local s = stroke(l, 2, C.cyan, 1)
		local a = text(l, "Line1", 0, 3, 84, 24, line1, F.silk, 18, C.dim, CENTER, 5)
		local b = text(l, "Line2", 0, 25, 84, 20, "", F.mono, 17, C.dim, CENTER, 5)
		return l, a, b, s
	end
	local thisLamp, thisA, thisB, thisStroke = lamp("ThisLamp", 4, "THIS")
	local allLamp, allA, allB, allStroke = lamp("AllLamp", 160, "ALL")
	local knob = circle(switch, "Knob", 124, 30, 56, C.knobTop, 4)
	grad(knob, C.knobTop, C.knobBottom)
	stroke(knob, 2, C.knobEdge)
	local slotBar = make("Frame", { Name = "Slot", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(28, 28), Size = UDim2.fromOffset(8, 34), BackgroundColor3 = C.knobSlot, ZIndex = 5 }, knob)
	corner(slotBar, 4)
	circle(slotBar, "Index", 4, 4, 4, C.ink, 6)

	-- TX and RX lamps (not taps)
	local tx = circle(header, "TX", 666, 23, 20, C.txIdle, 3)
	local rx = circle(header, "RX", 698, 23, 20, C.rxIdle, 3)
	text(header, "TXLabel", 651, 35, 30, 22, "TX", F.silk, 17, C.dim, CENTER, 3)
	text(header, "RXLabel", 683, 35, 30, 22, "RX", F.silk, 17, C.dim, CENTER, 3)

	local setButton, setCap = key(header, "Setup", 722, 2, 60, 60, 3)
	text(setCap, "Text", 0, 0, 60, 56, "SET", F.silk, 17, C.ink, CENTER, 5)
	local closeButton, closeCap = key(header, "Close", 814, 2, 60, 60, 3)
	for _, r in { 45, -45 } do
		local bar = make("Frame", { Name = "X", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(30, 28), Size = UDim2.fromOffset(4, 28), BackgroundColor3 = C.ink, Rotation = r, ZIndex = 5 }, closeCap)
		corner(bar, 2)
	end

	-------------------------------------------------------------------- scope tape
	local tapeHolder = box(root, "ScopeTape", 0, 64, W, 8, C.depth, 2)
	local hazardClip, hazardStrip = hazard(tapeHolder, "Hazard", 0, 0, W, 8, 3)
	local cyanLine = box(tapeHolder, "ThisLine", 0, 3, W, 2, C.cyan, 3)

	-------------------------------------------------------------------- plate (the deck and the bay)
	local plate = box(root, "Plate", 0, 72, W, 308, C.faceTop, 2)
	grad(plate, C.faceTop, C.faceBottom)
	local deck = box(root, "Deck", 0, 0, W, H, nil, 3) -- deck positions use the root's units

	-- LUCK page
	local luckPage = box(deck, "Luck", 0, 0, W, H, nil, 3)
	tape(luckPage, "Tape", 12, 78, 176, 32, "SERVER LUCK", F.tape, 20, -1.5, nil, nil, C.faceTop, 4)
	local readout = box(luckPage, "Readout", 202, 78, 346, 32, C.well, 4)
	corner(readout, 4)
	local nowText = vfd(readout, "Now", 10, 0, 220, 32, 17, LEFT, 5)
	local capText = vfd(readout, "Cap", 230, 0, 106, 32, 17, RIGHT, 5)

	local function fader(name: string, y: number, label: string, onPick: (number) -> ()): { [string]: any }
		text(luckPage, name .. "Label", 12, y - 20, 220, 18, label, F.silk, 17, C.dim, LEFT, 4)
		local row = box(luckPage, name, 12, y, 536, 60, nil, 4)
		local groove = box(row, "Groove", 12, 27, 512, 6, C.well, 4)
		corner(groove, 3)
		box(row, "GrooveShine", 12, 33, 512, 1, C.bevel, 4)
		local o: { [string]: any } = { labels = {}, patches = {}, buttons = {} }
		for i = 1, 5 do
			local cx = 48 + 107 * (i - 1)
			box(row, "TickUp" .. i, cx - 1, 6, 2, 8, C.dim, 4)
			box(row, "TickDown" .. i, cx - 1, 46, 2, 8, C.dim, 4)
			local patch = box(row, "Patch" .. i, cx - 32, 16, 64, 28, C.faceTop, 5)
			corner(patch, 4)
			o.patches[i] = patch
			o.labels[i] = text(patch, "Text", 0, 0, 64, 28, "", F.mono, 22, C.dim, CENTER, 6)
			local b: TextButton = make("TextButton", { Name = name .. "Stop" .. i, Position = UDim2.fromOffset(cx - 48, 0), Size = UDim2.fromOffset(96, 60), BackgroundTransparency = 1, Text = "", ZIndex = 8 }, row)
			b.Activated:Connect(function()
				onPick(i)
			end)
			o.buttons[i] = b
		end
		local capHolder = box(row, "Cap", 0, 4, 96, 52, nil, 7)
		local capDepth = box(capHolder, "Depth", 0, 4, 96, 48, C.depth, 7)
		corner(capDepth, 6)
		local cap = box(capHolder, "Face", 0, 0, 96, 48, C.faderTop, 7)
		corner(cap, 6)
		grad(cap, C.faderTop, C.faderBottom)
		box(cap, "Grip", 18, 40, 60, 2, C.depth, 7)
		o.capText = text(cap, "Text", 0, 2, 96, 36, "", F.mono, 22, C.amber, CENTER, 7)
		o.cap = capHolder
		return o
	end

	local multFader = fader("Multiplier", 134, "MULTIPLIER", function(i)
		local s = state
		if s then
			pick = s.luck.stops[i] or pick
			render()
		end
	end)
	local minuteFader = fader("Duration", 218, "DURATION", function(i)
		local s = state
		if s then
			minutes = s.luck.minuteStops[i] or minutes
			render()
		end
	end)
	local maths = text(luckPage, "Maths", 12, 282, 536, 20, "", F.body, 17, C.dim, LEFT, 4)

	-- TRANSMIT (its slot also holds the sent and partial states)
	local slot = box(luckPage, "TransmitSlot", 12, 308, 536, 60, nil, 4)
	local transmit: TextButton = make("TextButton", { Name = "Transmit", Position = UDim2.fromOffset(0, 0), Size = UDim2.fromOffset(536, 60), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 5 }, slot)
	local txDepth = box(transmit, "Depth", 0, 4, 536, 56, C.redDeep, 5)
	corner(txDepth, 8)
	local txCap = box(transmit, "Cap", 0, 0, 536, 56, C.red, 6)
	txCap.ClipsDescendants = true
	corner(txCap, 8)
	local txGrad = grad(txCap, C.red, C.redDeep)
	local txStroke = stroke(txCap, 2, C.redGlow)
	local txShine = box(txCap, "Shine", 8, 1, 520, 2, C.redGlow, 6)
	waves(txCap, 30, 28, C.ink, 7)
	local txLine1 = text(txCap, "Line1", 80, 3, 440, 28, "TRANSMIT", F.silk, 24, C.redText, LEFT, 7)
	local txLine2 = text(txCap, "Line2", 80, 32, 440, 20, "", F.mono, 17, C.redLine, LEFT, 7)
	local sweep = box(txCap, "Sweep", -80, 0, 80, 56, Color3.new(1, 1, 1), 7)
	sweep.BackgroundTransparency = 0.8
	sweep.Visible = false
	local ackBar = box(txCap, "Acks", 306, 37, 210, 10, nil, 7)
	ackBar.Visible = false
	local ackSegs: { Frame } = {}
	for i = 1, 42 do
		ackSegs[i] = box(ackBar, "Seg" .. i, (i - 1) * 5, 0, 4, 10, C.seg, 7)
	end
	transmit.InputBegan:Connect(function(input)
		if tapped(input) then
			TweenService:Create(txCap, TweenInfo.new(T.press), { Position = UDim2.fromOffset(0, 3) }):Play()
		end
	end)
	transmit.InputEnded:Connect(function(input)
		if tapped(input) then
			TweenService:Create(txCap, TweenInfo.new(T.release, Enum.EasingStyle.Back), { Position = UDim2.fromOffset(0, 0) }):Play()
		end
	end)
	transmit.Activated:Connect(function()
		local handler = h.request
		if handler then
			handler({ action = "Luck.Set", scope = { kind = scope }, args = { mult = pick, minutes = minutes } })
		end
	end)

	-- the partial result, in the slot's place
	local partialWell = box(slot, "Partial", 0, 0, 536, 60, C.well, 5)
	corner(partialWell, 8)
	partialWell.Visible = false
	circle(partialWell, "Lamp", 20, 30, 16, C.amber, 6)
	local _, partialText = tape(partialWell, "Tape", 36, 4, 214, 26, "", F.mono, 17, -0.5, nil, nil, nil, 6)
	local partialBar = box(partialWell, "Acks", 36, 40, 210, 10, nil, 6)
	local partialSegs: { Frame } = {}
	for i = 1, 42 do
		partialSegs[i] = box(partialBar, "Seg" .. i, (i - 1) * 5, 0, 4, 10, C.seg, 6)
	end
	local resendButton, resendCap = key(partialWell, "Resend", 258, 0, 150, 60, 6)
	local resendText = text(resendCap, "Text", 0, 0, 150, 56, "", F.mono, 17, C.ink, CENTER, 8)
	local detailsButton, detailsCap = key(partialWell, "Details", 419, 0, 117, 60, 6)
	text(detailsCap, "Text", 0, 0, 117, 56, "DETAILS", F.mono, 17, C.ink, CENTER, 8)

	-- the other pages: after Max's verdict on the sample
	local laterPage = box(deck, "Later", 12, 78, 536, 290, C.well, 3)
	corner(laterPage, 8)
	laterPage.Visible = false
	local laterText = text(laterPage, "Text", 20, 0, 496, 290, "", F.silk, 17, C.dim, CENTER, 4)

	-------------------------------------------------------------------- the ON AIR bay
	local bay = box(root, "Bay", 560, 78, 308, 296, C.well, 3)
	corner(bay, 8)
	stroke(bay, 1, C.bayEdge)
	local airDot = circle(bay, "AirDot", 18, 16, 12, C.red, 4)
	text(bay, "OnAir", 30, 4, 150, 24, "ON AIR", F.silk, 17, C.ink, LEFT, 4)
	local countChip = circle(bay, "Count", 283, 16, 26, C.red, 4)
	local countText = text(countChip, "Text", 0, 0, 26, 26, "", F.mono, 17, C.ink, CENTER, 5)
	local cartList: ScrollingFrame = make("ScrollingFrame", { Name = "Carts", Position = UDim2.fromOffset(12, 30), Size = UDim2.fromOffset(290, 158), BackgroundTransparency = 1, ScrollBarThickness = 4, ScrollBarImageColor3 = C.dim, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, ZIndex = 4 }, bay)
	make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, cartList)
	local logButton: TextButton = make("TextButton", { Name = "LogTail", Position = UDim2.fromOffset(12, 192), Size = UDim2.fromOffset(284, 102), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 4 }, bay)
	text(logButton, "Title", 0, 0, 120, 22, "LOG", F.silk, 17, C.dim, LEFT, 5)
	local logLines = box(logButton, "Lines", 0, 22, 284, 80, nil, 5)

	-------------------------------------------------------------------- preset bank
	local bank = box(root, "Bank", 0, 380, W, 68, nil, 2)
	box(bank, "Shine", 12, 0, W - 24, 2, C.bevel, 2)
	local presets: { [string]: { button: TextButton, cap: Frame, legend: TextLabel, pip: Frame } } = {}
	for i, name in PAGES do
		local b, cap = key(bank, "Preset" .. name, 17.5 + 107 * (i - 1), 4, 96, 60, 3)
		text(cap, "Num", 8, 3, 20, 18, tostring(i), F.mono, 17, C.dim, LEFT, 5)
		local pip = box(cap, "Pip", 70, 10, 18, 5, C.pipOff, 5)
		corner(pip, 2)
		local legend = text(cap, "Legend", 0, 22, 96, 30, name, F.key, 20, C.ink, CENTER, 5)
		presets[name] = { button = b, cap = cap, legend = legend, pip = pip }
		b.Activated:Connect(function()
			page = name
			render()
		end)
	end
	local badge = circle(presets.AIR.button, "Badge", 91, 5, 26, C.red, 7)
	local badgeText = text(badge, "Text", 0, 0, 26, 26, "", F.mono, 17, C.ink, CENTER, 8)

	-------------------------------------------------------------------- the confirm cover (dims the plate and the bank only)
	local cover: TextButton = make("TextButton", { Name = "DetailCover", Position = UDim2.fromOffset(0, 72), Size = UDim2.fromOffset(W, H - 72), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, Text = "", AutoButtonColor = false, ZIndex = 40, Visible = false }, root)
	local card = box(cover, "Card", 160, 52, 560, 272, nil, 41)
	hazard(card, "Ring", 0, 0, 560, 272, 41)
	local inner = box(card, "Inner", 10, 10, 540, 252, C.cardFill, 42)
	tape(inner, "Stamp", 16, 8, 250, 30, "CONFIRM BROADCAST", F.silk, 17, 1, C.refused, C.refusedInk, nil, 43)
	local statement: TextLabel = make("TextLabel", { Name = "Statement", Position = UDim2.fromOffset(16, 44), Size = UDim2.fromOffset(508, 70), BackgroundTransparency = 1, Text = "", FontFace = F.bodyBold, TextSize = 28, TextColor3 = C.ink, TextWrapped = true, TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Center, ZIndex = 43 }, inner)
	local factRows: { { TextLabel } } = {}
	for i = 1, 3 do
		local y = 116 + (i - 1) * 22
		factRows[i] = { text(inner, "FactKey" .. i, 16, y, 90, 22, "", F.mono, 17, C.dim, LEFT, 43), text(inner, "FactValue" .. i, 106, y, 418, 22, "", F.mono, 17, C.ink, LEFT, 43) }
	end
	local cancelButton, cancelCap = key(inner, "Cancel", 16, 186, 180, 60, 43)
	text(cancelCap, "Text", 0, 0, 180, 56, "CANCEL", F.silk, 17, C.ink, CENTER, 45)
	local holdButton: TextButton = make("TextButton", { Name = "Hold", Position = UDim2.fromOffset(210, 186), Size = UDim2.fromOffset(314, 60), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 43 }, inner)
	local holdDepth = box(holdButton, "Depth", 0, 4, 314, 56, C.redDeep, 43)
	corner(holdDepth, 8)
	local holdCap = box(holdButton, "Cap", 0, 0, 314, 56, C.red, 44)
	holdCap.ClipsDescendants = true
	corner(holdCap, 8)
	grad(holdCap, C.red, C.redDeep)
	stroke(holdCap, 2, C.redGlow)
	local holdFill = box(holdCap, "Fill", 0, 0, 0, 56, C.amber, 45)
	holdFill.BackgroundTransparency = 0.35
	local holdText = text(holdCap, "Text", 0, 0, 314, 56, "HOLD TO TRANSMIT", F.silk, 17, C.redText, CENTER, 46)

	-- holding: the fill grows over the server's hold time, then the request goes; let go early and it drains
	local holding = false
	local holdStart = 0
	local holdSeconds = 0.8
	holdButton.InputBegan:Connect(function(input)
		if tapped(input) then
			holding = true
			holdStart = Motion.now()
			holdText.Text = "KEEP HOLDING"
			Motion.run(function()
				if not holding then
					return true
				end
				local a = math.clamp((Motion.now() - holdStart) / holdSeconds, 0, 1)
				holdFill.Size = UDim2.fromOffset(314 * a, 56)
				if a >= 1 then
					holding = false
					local handler = h.execute
					if handler then
						handler()
					end
					return true
				end
				return false
			end, holdButton)
		end
	end)
	holdButton.InputEnded:Connect(function(input)
		if tapped(input) and holding then
			holding = false
			holdText.Text = "HOLD TO TRANSMIT"
			TweenService:Create(holdFill, TweenInfo.new(0.15), { Size = UDim2.fromOffset(0, 56) }):Play()
		end
	end)

	-------------------------------------------------------------------- the closed puck
	local puck: TextButton = make("TextButton", { Name = "OpenPuck", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(60, 60), BackgroundColor3 = C.capTop, Text = "", AutoButtonColor = false, Visible = false, ZIndex = 1 }, gui)
	corner(puck, 10)
	stroke(puck, 2, C.depth)
	local puckScale = make("UIScale", { Scale = 0.749 }, puck)
	waves(puck, 22, 30, C.ink, 2)
	local puckDot = circle(puck, "OnAir", 50, 10, 12, C.red, 3)

	---------------------------------------------------------------------------
	-- rendering
	---------------------------------------------------------------------------

	local function setLamp(l: Frame, a: TextLabel, b: TextLabel, s: UIStroke, lit: boolean, color: Color3, deep: Color3, ink: Color3, thick: number, transparency: number)
		l.BackgroundColor3 = if lit then deep else C.lampOff
		s.Color = color
		s.Thickness = thick
		s.Transparency = if lit then transparency else 1
		a.TextColor3 = if lit then ink else C.dim
		b.TextColor3 = if lit then ink else C.dim
	end

	local function fillSegs(segs: { Frame }, n: number, total: number, missingStroke: boolean?)
		for i, seg in segs do
			seg.Visible = i <= total
			seg.BackgroundColor3 = if i <= n then C.green else C.seg
			local s = seg:FindFirstChildOfClass("UIStroke")
			if i > n and i <= total and missingStroke then
				seg.BackgroundTransparency = 1
				if not s then
					stroke(seg, 1, C.red)
				end
			else
				seg.BackgroundTransparency = 0
				if s then
					s:Destroy()
				end
			end
		end
	end

	local function setFader(o: { [string]: any }, values: { number }, chosen: number, fmt: (number) -> string)
		local at = 1
		for i, v in values do
			if v == chosen then
				at = i
			end
		end
		for i = 1, 5 do
			local v = values[i]
			o.labels[i].Text = if v then fmt(v) else "x?"
			o.patches[i].Visible = i ~= at
		end
		o.cap.Position = UDim2.fromOffset(107 * (at - 1), 4)
		o.capText.Text = fmt(chosen)
	end

	local function chip(parent: Instance, x: number, y: number, label: string, kind: string, z: number): number
		local w = math.ceil(monoWidth(label, 17)) + 12
		local fill = if kind == "ALL" then C.red elseif kind == "THIS" then C.cyanDeep else C.ghost
		local c = box(parent, "Chip", x, y, w, 22, fill, z)
		corner(c, 4)
		if kind == "THIS" then
			stroke(c, 1, C.cyan)
		end
		text(c, "Text", 0, 0, w, 22, label, F.mono, 17, if kind == "THIS" then C.lampThisText else C.ink, CENTER, z + 1)
		return w
	end

	local carts: { { label: TextLabel, effect: Effect, bar: Frame } } = {}

	local function renderCarts(s: State)
		for _, c in cartList:GetChildren() do
			if c:IsA("GuiObject") then
				c:Destroy()
			end
		end
		table.clear(carts)
		for i, e in s.effects do
			local cart = box(cartList, "Cart" .. i, 0, 0, 280, 76, C.faceTop, 4)
			cart.LayoutOrder = i
			corner(cart, 6)
			local spine = box(cart, "Spine", 0, 0, 8, 76, e.color, 5)
			corner(spine, 4)
			text(cart, "Title", 16, 6, 116, 26, e.label, F.bodyBold, 20, C.ink, LEFT, 5)
			local cw = chip(cart, 16, 38, e.scope, e.scope, 5)
			local after = if e.applied then string.format("%d/%d", e.applied, e.total or e.applied) else (e.note or "")
			text(cart, "Applied", 22 + cw, 38, 110 - cw, 22, after, F.mono, 17, if e.applied then C.amber else C.dim, LEFT, 5)
			text(cart, "LeftGhost", 132, 6, 72, 30, "88:88", F.mono, 24, C.ghost, RIGHT, 5)
			local left = text(cart, "Left", 132, 6, 72, 30, clock(e.left), F.mono, 24, C.amber, RIGHT, 6)
			local track = box(cart, "Track", 16, 66, 188, 2, C.seg, 5)
			local bar = box(track, "Bar", 0, 0, 188 * math.clamp(e.left / math.max(1, e.length), 0, 1), 2, C.amber, 6)
			local stopButton: TextButton = make("TextButton", { Name = "Stop" .. i, Position = UDim2.fromOffset(212, 8), Size = UDim2.fromOffset(60, 60), BackgroundColor3 = C.stop, Text = "", AutoButtonColor = false, ZIndex = 5 }, cart)
			corner(stopButton, 8)
			stroke(stopButton, 2, C.stopEdge)
			box(stopButton, "Square", 23, 10, 14, 14, C.ink, 6)
			text(stopButton, "Text", 0, 30, 60, 22, "STOP", F.mono, 17, C.ink, CENTER, 6)
			stopButton.Activated:Connect(function()
				local handler = h.stop
				if handler then
					handler(e.id)
				end
			end)
			table.insert(carts, { label = left, effect = e, bar = bar })
		end
	end

	local function renderLog(s: State)
		logLines:ClearAllChildren()
		local adv = 17 * MONO_ADVANCE
		for i, l in s.log do
			if i > 4 then
				break
			end
			local y = (i - 1) * 20
			local x = 0
			local function seg(str: string, color: Color3)
				local w = monoWidth(str, 17)
				text(logLines, "Seg", x, y, w + 2, 20, str, F.monoMed, 17, color, LEFT, 6)
				x += w + adv
			end
			seg(l.t, C.dim)
			seg(l.scope, if l.scope == "ALL" then C.red else C.cyan)
			seg(l.what, C.ink)
			if l.result == "REFUSED" or l.result == "FAILED" then
				local refused = l.result == "REFUSED"
				local w = monoWidth(l.result, 17) + 10
				local stamp = box(logLines, "Dymo", x - 2, y + 1, w, 18, if refused then C.refused else C.failed, 6)
				stamp.Rotation = if refused then -2 else 1.5
				corner(stamp, 2)
				if not refused then
					stroke(stamp, 1, C.failedInk, 0.5)
				end
				text(stamp, "Text", 0, 0, w, 18, l.result, F.mono, 17, if refused then C.refusedInk else C.failedInk, CENTER, 7)
			else
				seg(l.result, if l.result == "OK" then C.green else C.amber)
			end
		end
	end

	render = function()
		local s = state
		if not s then
			return
		end
		local all = scope == "ALL"
		local view = s.view or "idle"
		-- the frame says the reach: the key, the lamps, the stroke and the tape
		frameStroke.Color = if all then C.red else C.cyan
		slotBar.Rotation = if all then 40 else -40
		setLamp(thisLamp, thisA, thisB, thisStroke, not all, C.cyan, C.cyanDeep, C.lampThisText, 2, 0)
		setLamp(allLamp, allA, allB, allStroke, all, C.redGlow, C.redDeep, C.lampAllText, 3, 0.2)
		thisB.Text = "#" .. s.here.id
		allB.Text = tostring(s.servers) .. " SRV"
		hazardClip.Visible = all
		cyanLine.Visible = not all
		srvLine.Text = string.format("SRV %s · %d ON", s.here.id, s.here.players)

		-- LUCK
		luckPage.Visible = page == "LUCK"
		laterPage.Visible = page ~= "LUCK"
		laterText.Text = page .. " · AFTER THE SAMPLE"
		local luck = s.luck
		nowText.Text = if luck.now > 1 then "NOW " .. mult(luck.now) .. " · " .. (if luck.left then clock(luck.left) else "ON") else "NOW x1 · OFF"
		capText.Text = "CAP " .. mult(luck.cap)
		setFader(multFader, luck.stops, pick, mult)
		setFader(minuteFader, luck.minuteStops, minutes, minutesText)
		local total = math.min(luck.shovel * luck.snack * pick, luck.cap)
		maths.Text = string.format("Shovel %s · snack %s · server %s = %s · cap %s", mult(luck.shovel), mult(luck.snack), mult(pick), mult(total), mult(luck.cap))
		local reach = if all then string.format("ALL %d SERVERS", s.servers) else "THIS SERVER #" .. s.here.id
		txGrad.Color = if all then ColorSequence.new(C.red, C.redDeep) else ColorSequence.new(C.cyanTop, C.cyanDeep)
		txStroke.Color = if all then C.redGlow else C.cyan
		txShine.BackgroundColor3 = if all then C.redGlow else C.cyan
		txDepth.BackgroundColor3 = if all then C.redDeep else C.cyanDeep
		txLine1.TextColor3 = if all then C.redText else C.cyanText
		txLine2.TextColor3 = if all then C.redLine else C.cyanText

		-- the slot's state
		local sent = view == "sent"
		local partial = view == "partial"
		transmit.Visible = not partial
		partialWell.Visible = partial
		sweep.Visible = sent
		ackBar.Visible = sent
		local txState = s.tx
		if sent and txState then
			txLine1.Text = "TRANSMITTING"
			txLine2.Text = string.format("SENT · ACK %d/%d", txState.acks, txState.total)
			fillSegs(ackSegs, txState.acks, txState.total)
		else
			txLine1.Text = "TRANSMIT"
			txLine2.Text = string.format("%s LUCK · %d MIN · %s", mult(pick), minutes, reach)
		end
		local p = s.partial
		if partial and p then
			partialText.Text = string.format("APPLIED ON %d OF %d", p.applied, p.total)
			fillSegs(partialSegs, p.applied, p.total, true)
			resendText.Text = string.format("RESEND TO %d", p.total - p.applied)
		end

		-- the confirm cover
		local c = s.confirm
		cover.Visible = view == "confirm" and c ~= nil
		if view == "confirm" and c then
			statement.Text = c.summary
			for i, row in factRows do
				local f = c.facts[i]
				row[1].Text = if f then f[1] else ""
				row[2].Text = if f then f[2] else ""
			end
			holdFill.Size = UDim2.fromOffset(314 * math.clamp(c.hold, 0, 1), 56)
			holdText.Text = if c.hold > 0 then "KEEP HOLDING" else "HOLD TO TRANSMIT"
		end

		-- the bay
		renderCarts(s)
		renderLog(s)
		local n = #s.effects
		countText.Text = tostring(n)
		countChip.Visible = n > 0
		airDot.Visible = n > 0
		puckDot.Visible = n > 0

		-- the preset bank: the page's key latched, a pulsing pip on pages with something on air
		badgeText.Text = tostring(n)
		badge.Visible = n > 0
		for name, preset in presets do
			local on = name == page
			latch(preset.cap, on)
			preset.legend.TextColor3 = if on then C.amber else C.ink
			preset.pip.BackgroundColor3 = if on then C.amber else C.pipOff
			preset.pip:SetAttribute("Live", false)
		end
		for _, e in s.effects do
			local preset = if e.page then presets[e.page] else nil
			if preset and e.page ~= page then
				preset.pip:SetAttribute("Live", true)
			end
		end
	end

	-- one loop while shown: the hazard tape, the ON AIR dot, the live pips, the colons, the countdowns, TX and the sweep
	Motion.idle(root, function(t)
		hazardStrip.Position = UDim2.fromOffset(-((t * T.tapeSpeed) % T.tile), 0)
		local pulse = 0.2 - 0.2 * math.cos(t * math.pi * 2 / T.pulse)
		airDot.BackgroundTransparency = pulse
		for _, preset in presets do
			if preset.pip:GetAttribute("Live") then
				preset.pip.BackgroundColor3 = C.amber
				preset.pip.BackgroundTransparency = pulse
			else
				preset.pip.BackgroundTransparency = 0
			end
		end
		local colon = (t % 1) < 0.5
		local now = workspace:GetServerTimeNow()
		for _, c in carts do
			local e = c.effect
			local left = if e.endsAt then e.endsAt - now else e.left
			local s = clock(left)
			c.label.Text = if colon then s else (s:gsub(":", " "))
			c.label.TextColor3 = if left <= 60 then C.red else C.amber
			c.bar.Size = UDim2.fromOffset(188 * math.clamp(left / math.max(1, e.length), 0, 1), 2)
		end
		local st = state
		local sending = st ~= nil and st.view == "sent"
		tx.BackgroundColor3 = if sending and (t * 4) % 1 < 0.5 then C.red else C.txIdle
		if sending then
			sweep.Position = UDim2.fromOffset(-80 + ((t % T.sweep) / T.sweep) * 616, 0)
		end
	end)

	---------------------------------------------------------------------------
	-- the panel's API
	---------------------------------------------------------------------------

	local function layout(_profile: any?)
		local size = gui.AbsoluteSize
		if size.X < 1 then
			return
		end
		local scale = math.clamp(math.min((size.X - 8) / W, (size.Y - 8) / H), SCALE_MIN, SCALE_MAX)
		uiScale.Scale = scale
		puckScale.Scale = scale
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		layout()
	end)

	local function open()
		root.Visible = true
		puck.Visible = false
		scope = "THIS" -- the reach starts at THIS each time it opens
		render()
	end

	local function close()
		root.Visible = false
		puck.Visible = true
	end

	switch.Activated:Connect(function()
		scope = if scope == "ALL" then "THIS" else "ALL"
		render()
	end)
	closeButton.Activated:Connect(close)
	puck.Activated:Connect(open)
	cancelButton.Activated:Connect(function()
		cover.Visible = false
	end)
	local _unused = { setButton, resendButton, detailsButton, logButton, rx }

	local function set(s: State)
		state = s
		scope = s.scope or scope
		page = s.page or page
		pick = s.luck.pick
		minutes = s.luck.minutes
		render()
	end

	layout()
	return {
		root = root,
		set = set,
		layout = layout,
		open = open,
		close = close,
		closeButton = closeButton,
	}
end

return AdminPanel
