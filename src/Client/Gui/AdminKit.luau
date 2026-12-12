--!strict
-- Dig for Animals: Gui/AdminKit
-- Install: StarterPlayerScripts/Client/Gui/AdminKit (ModuleScript)
--
-- The admin desk's own look and parts (DIGCAST TX-1, round 31). AdminPanel and its pages (AdminLuck, AdminAir,
-- AdminCast, AdminSky, AdminEvents, AdminPlayers, AdminNetwork, AdminLog, AdminSetup) build from these. Max exempted the
-- desk from the game's style (2026-12-05: "The GUI doesnt have to match the games theme just make it unique and good"),
-- so its colours, fonts and timings live here, not in Theme. Sample approved as G36 (2026-12-07).
-- Units: the desk is drawn on an 880 x 448 canvas with one UIScale (0.749 on an iPhone 7, 0.737 on a Galaxy A16). Floors
-- that pass there: text 17 units (12.5 px), taps 60 units (44.2 px), gaps 11 units (8.1 px).
-- Not wired; untested in a live game.

local TweenService = game:GetService("TweenService")

local Kit = {}

Kit.W, Kit.H = 880, 448
Kit.SCALE_MIN, Kit.SCALE_MAX = 0.72, 1.25
Kit.GAP = 11 -- units between two taps
Kit.TAP = 60 -- a tap's smaller side
local MONO_ADVANCE = 0.482 -- RobotoMono's advance per unit of text size (16 characters at 17 = 131 units)
Kit.MONO_ADVANCE = MONO_ADVANCE

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end
Kit.rgb = rgb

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
	amberDeep = rgb(92, 60, 14),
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
	greenDeep = rgb(28, 64, 24),
	plum = rgb(150, 70, 130),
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
	-- the four sky phases' horizon swatches (top, bottom)
	dawnTop = rgb(255, 170, 120),
	dawnBottom = rgb(120, 92, 150),
	dayTop = rgb(120, 200, 255),
	dayBottom = rgb(236, 244, 214),
	duskTop = rgb(230, 110, 80),
	duskBottom = rgb(70, 40, 90),
	nightTop = rgb(20, 24, 60),
	nightBottom = rgb(56, 46, 100),
}
Kit.C = C

-- muted tones for a player's initials disc, picked by a hash of the UserId
Kit.DISC = { rgb(120, 86, 70), rgb(84, 104, 86), rgb(86, 96, 124), rgb(124, 96, 64), rgb(104, 80, 112), rgb(76, 108, 112) }

local function fam(name: string, weight: Enum.FontWeight?): Font
	return Font.new("rbxasset://fonts/families/" .. name .. ".json", weight or Enum.FontWeight.Regular)
end

local F = {
	silk = fam("Michroma"), -- labels of 3 to 12 characters (about 11 units a character at 17)
	key = fam("Oswald", Enum.FontWeight.SemiBold), -- the preset keys' and band keys' legends
	tape = fam("SpecialElite"), -- masking-tape labels, never under 18 units
	mono = fam("RobotoMono", Enum.FontWeight.Bold), -- readouts, values, chips
	monoMed = fam("RobotoMono", Enum.FontWeight.Medium), -- log lines
	body = fam("BuilderSans", Enum.FontWeight.Medium),
	bodyBold = fam("BuilderSans", Enum.FontWeight.Bold),
}
Kit.F = F

-- seconds (TweenService and Motion's clock)
local T = {
	press = 0.06,
	release = 0.10,
	tapeSpeed = 16, -- units a second
	tile = 20, -- the hazard tape's tile (two stripes a tile, so the tiles join)
	pulse = 1.2,
	sweep = 0.6,
	abort = 3, -- a message's abort window
	undo = 5, -- a THIS-scope action's UNDO window
	arm = 3, -- a two-tap STOP stays armed this long
}
Kit.T = T

Kit.PAGES = { "AIR", "CAST", "SKY", "LUCK", "EVENTS", "PLAYERS", "NETWORK", "LOG" }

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
Kit.make = make

local function box(parent: Instance, name: string, x: number, y: number, w: number, h: number, color: Color3?, z: number?): Frame
	return make("Frame", { Name = name, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = color or C.body, BackgroundTransparency = if color then 0 else 1, ZIndex = z or 1 }, parent)
end
Kit.box = box

local function corner(o: Instance, r: number)
	make("UICorner", { CornerRadius = UDim.new(0, r) }, o)
end
Kit.corner = corner

local function stroke(o: Instance, t: number, color: Color3, transparency: number?): UIStroke
	return make("UIStroke", { Thickness = t, Color = color, Transparency = transparency or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
end
Kit.stroke = stroke

-- a UIGradient multiplies the background colour: the frame goes white so the gradient's colours are the ones drawn
local WHITE = Color3.new(1, 1, 1)
Kit.WHITE = WHITE
local function grad(o: Instance, top: Color3, bottom: Color3, rot: number?): UIGradient
	if o:IsA("GuiObject") then
		o.BackgroundColor3 = WHITE
	end
	return make("UIGradient", { Color = ColorSequence.new(top, bottom), Rotation = rot or 90 }, o)
end
Kit.grad = grad

local LEFT, CENTER, RIGHT = Enum.TextXAlignment.Left, Enum.TextXAlignment.Center, Enum.TextXAlignment.Right
Kit.LEFT, Kit.CENTER, Kit.RIGHT = LEFT, CENTER, RIGHT

local function text(parent: Instance, name: string, x: number, y: number, w: number, h: number, str: string, font: Font, size: number, color: Color3, align: Enum.TextXAlignment?, z: number?): TextLabel
	return make("TextLabel", { Name = name, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, Text = str, FontFace = font, TextSize = size, TextColor3 = color, TextXAlignment = align or LEFT, TextYAlignment = Enum.TextYAlignment.Center, ZIndex = z or 1 }, parent)
end
Kit.text = text

local function circle(parent: Instance, name: string, cx: number, cy: number, d: number, color: Color3, z: number?): Frame
	local f = box(parent, name, cx - d / 2, cy - d / 2, d, d, color, z)
	corner(f, math.ceil(d / 2))
	return f
end
Kit.circle = circle

-- RobotoMono is monospaced: a string's width is its character count times the advance
local function monoWidth(str: string, size: number): number
	return (utf8.len(str) or #str) * size * MONO_ADVANCE
end
Kit.monoWidth = monoWidth

function Kit.clock(seconds: number): string
	local s = math.max(0, math.floor(seconds + 0.5))
	if s >= 3600 then
		return string.format("%d:%02d:%02d", s // 3600, (s // 60) % 60, s % 60)
	end
	return string.format("%02d:%02d", s // 60, s % 60)
end

function Kit.mult(n: number): string
	return if n == math.floor(n) then "x" .. tostring(n) else "x" .. string.format("%.1f", n)
end

function Kit.minutesText(m: number): string
	return if m > 60 and m % 60 == 0 then tostring(m // 60) .. "h" else tostring(m) .. "m"
end

-- 1204550 -> "1,204,550"
function Kit.commas(n: number): string
	local s = tostring(math.floor(n))
	local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	return (out:gsub("^,", ""))
end

local function tapped(input: InputObject): boolean
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end
Kit.tapped = tapped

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
Kit.key = key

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
Kit.latch = latch

-- A key with a centred legend. Returns the button, its cap and the legend.
function Kit.legendKey(parent: Instance, name: string, x: number, y: number, w: number, h: number, legend: string, font: Font?, size: number?, z: number?): (TextButton, Frame, TextLabel)
	local zz = z or 3
	local b, cap = key(parent, name, x, y, w, h, zz)
	local label = text(cap, "Legend", 4, 0, w - 8, h - 4, legend, font or F.key, size or 20, C.ink, CENTER, zz + 2)
	return b, cap, label
end

-- Hazard stripes filling a box: square tiles with a stepped UIGradient at 45 degrees (two stripes a tile, so the tiles
-- join), inside an unrotated clip frame. Returns the clip frame and the strip (move the strip by up to one tile to scroll).
function Kit.hazard(parent: Instance, name: string, x: number, y: number, w: number, h: number, z: number, color: Color3?): (Frame, Frame)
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
			local tile = box(strip, "T", c * T.tile, oy + r * T.tile, T.tile, T.tile, color or C.red, z)
			make("UIGradient", { Rotation = 45, Transparency = seq }, tile)
		end
	end
	return clip, strip
end

-- Masking tape with torn ends (small squares of the plate's colour turned 45 degrees on each short edge).
function Kit.tape(parent: Instance, name: string, x: number, y: number, w: number, h: number, str: string, font: Font, size: number, rot: number, fill: Color3?, ink: Color3?, edge: Color3?, z: number?): (Frame, TextLabel)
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
function Kit.vfd(parent: Instance, name: string, x: number, y: number, w: number, h: number, size: number, align: Enum.TextXAlignment, z: number): TextLabel
	local ghost = text(parent, name .. "Ghost", x, y, w, h, "", F.mono, size, C.ghost, align, z)
	local live = text(parent, name, x, y, w, h, "", F.mono, size, C.amber, align, z + 1)
	live:GetPropertyChangedSignal("Text"):Connect(function()
		ghost.Text = (live.Text:gsub("[%w]", "8"))
	end)
	return live
end

-- A recessed well holding a VFD value and a dim caption under it (the AIR and NETWORK counters).
function Kit.meter(parent: Instance, name: string, x: number, y: number, w: number, caption: string, z: number): TextLabel
	local well = box(parent, name, x, y, w, 60, C.well, z)
	corner(well, 6)
	local value = Kit.vfd(well, "Value", 8, 4, w - 16, 30, 24, CENTER, z + 1)
	text(well, "Caption", 4, 34, w - 8, 22, caption, F.silk, 17, C.dim, CENTER, z + 1)
	return value
end

-- The signal glyph: a dot and three arcs (rings clipped to their right half).
function Kit.waves(parent: Instance, cx: number, cy: number, color: Color3, z: number)
	circle(parent, "WaveDot", cx, cy, 6, color, z)
	local clip = box(parent, "Waves", cx + 2, cy - 19, 20, 38, nil, z)
	clip.ClipsDescendants = true
	for i, r in { 8, 13, 18 } do
		local ring = box(clip, "Ring" .. i, -2 - r, 19 - r, r * 2, r * 2, nil, z)
		corner(ring, r)
		stroke(ring, 2, color)
	end
end

-- A scope chip: ALL red, THIS cyan, SRV amber, UNIVERSE plum. Returns its width.
function Kit.chip(parent: Instance, x: number, y: number, label: string, kind: string, z: number): number
	local w = math.ceil(monoWidth(label, 17)) + 12
	local fill = if kind == "ALL" then C.red elseif kind == "THIS" then C.cyanDeep elseif kind == "UNIVERSE" then C.plum else C.amberDeep
	local c = box(parent, "Chip", x, y, w, 22, fill, z)
	corner(c, 4)
	if kind == "THIS" then
		stroke(c, 1, C.cyan)
	elseif kind == "SRV" or kind == "HERE" then
		stroke(c, 1, C.amber)
	end
	text(c, "Text", 0, 0, w, 22, label, F.mono, 17, if kind == "THIS" then C.lampThisText else C.ink, CENTER, z + 1)
	return w
end

-- The colour a result reads in: 42/42 green, 41/42 amber, OK green.
function Kit.resultColor(result: string): Color3
	if result == "OK" then
		return C.green
	end
	local a, b = result:match("^(%d+)/(%d+)$")
	if a and b and a == b then
		return C.green
	end
	return C.amber
end

-- A Dymo result stamp (REFUSED red, FAILED black), tilted a little. Returns its width.
function Kit.dymo(parent: Instance, x: number, y: number, result: string, z: number, tilt: number?): number
	local refused = result == "REFUSED"
	local w = math.ceil(monoWidth(result, 17)) + 10
	local stamp = box(parent, "Dymo", x, y, w, 20, if refused then C.refused else C.failed, z)
	stamp.Rotation = tilt or (if refused then -2 else 1.5)
	corner(stamp, 2)
	if not refused then
		stroke(stamp, 1, C.failedInk, 0.5)
	end
	text(stamp, "Text", 0, 0, w, 20, result, F.mono, 17, if refused then C.refusedInk else C.failedInk, CENTER, z + 1)
	return w
end

-- A dim section label (Michroma 17).
function Kit.label(parent: Instance, name: string, x: number, y: number, w: number, str: string, z: number?): TextLabel
	return text(parent, name, x, y, w, 20, str, F.silk, 17, C.dim, LEFT, z or 4)
end

---------------------------------------------------------------------------
-- controls
---------------------------------------------------------------------------

export type Band = { set: (string) -> (), keys: { [string]: TextButton } }

-- A band switch: keys of equal width with 11-unit gaps across w. The active key latches with an amber legend.
function Kit.band(parent: Instance, name: string, x: number, y: number, w: number, labels: { string }, onPick: (string) -> (), z: number?): Band
	local zz = z or 4
	local n = #labels
	local kw = (w - Kit.GAP * (n - 1)) / n
	local caps: { [string]: { cap: Frame, legend: TextLabel } } = {}
	local keys: { [string]: TextButton } = {}
	for i, label in labels do
		local b, cap, legend = Kit.legendKey(parent, name .. label:gsub("%W", ""), x + (i - 1) * (kw + Kit.GAP), y, kw, 60, label, F.key, 20, zz)
		caps[label] = { cap = cap, legend = legend }
		keys[label] = b
		b.Activated:Connect(function()
			onPick(label)
		end)
	end
	return {
		keys = keys,
		set = function(active: string)
			for label, c in caps do
				latch(c.cap, label == active)
				c.legend.TextColor3 = if label == active then C.amber else C.ink
			end
		end,
	}
end

export type Cycler = { button: TextButton, set: (string) -> (), caption: TextLabel?, value: TextLabel }

-- A key that steps through a few values on each tap (a compact stepper). Line 1 is a dim caption, line 2 the value.
function Kit.cycler(parent: Instance, name: string, x: number, y: number, w: number, caption: string?, onTap: () -> (), z: number?): Cycler
	local zz = z or 4
	local b, cap = key(parent, name, x, y, w, 60, zz)
	local cap1: TextLabel? = nil
	local value: TextLabel
	if caption then
		cap1 = text(cap, "Caption", 4, 3, w - 8, 20, caption, F.silk, 17, C.dim, CENTER, zz + 2)
		value = text(cap, "Value", 4, 25, w - 8, 28, "", F.mono, 20, C.amber, CENTER, zz + 2)
	else
		value = text(cap, "Value", 4, 0, w - 8, 56, "", F.mono, 20, C.amber, CENTER, zz + 2)
	end
	b.Activated:Connect(onTap)
	return {
		button = b,
		caption = cap1,
		value = value,
		set = function(v: string)
			value.Text = v
		end,
	}
end

export type Toggle = { button: TextButton, set: (boolean) -> () }

-- A latching key with a lamp: lit green when on.
function Kit.toggle(parent: Instance, name: string, x: number, y: number, w: number, label: string, onTap: () -> (), z: number?): Toggle
	local zz = z or 4
	local b, cap = key(parent, name, x, y, w, 60, zz)
	local lampDot = circle(cap, "Lamp", 16, 28, 12, C.lampOff, zz + 2)
	stroke(lampDot, 1, C.depth)
	local legend = text(cap, "Legend", 28, 0, w - 34, 56, label, F.key, 20, C.ink, CENTER, zz + 2)
	b.Activated:Connect(onTap)
	return {
		button = b,
		set = function(on: boolean)
			latch(cap, on)
			lampDot.BackgroundColor3 = if on then C.green else C.lampOff
			legend.TextColor3 = if on then C.amber else C.ink
		end,
	}
end

export type Field = { box: TextBox, counter: TextLabel?, set: (string) -> () }

-- A text field in a well: BuilderSans, never cleared on focus. With maxChars it keeps a counter at its bottom right.
function Kit.field(parent: Instance, name: string, x: number, y: number, w: number, h: number, placeholder: string, maxChars: number?, multiline: boolean?, z: number?): Field
	local zz = z or 4
	local well = box(parent, name, x, y, w, h, C.well, zz)
	corner(well, 6)
	stroke(well, 1, C.bayEdge)
	local counter: TextLabel? = nil
	local bottomPad = if maxChars and multiline then 20 else 0
	local tb: TextBox = make("TextBox", {
		Name = "Box",
		Position = UDim2.fromOffset(10, 4),
		Size = UDim2.fromOffset(w - 20 - (if maxChars and not multiline then 70 else 0), h - 8 - bottomPad),
		BackgroundTransparency = 1,
		Text = "",
		PlaceholderText = placeholder,
		PlaceholderColor3 = C.dim,
		FontFace = F.body,
		TextSize = 20,
		TextColor3 = C.ink,
		TextXAlignment = LEFT,
		TextYAlignment = if multiline then Enum.TextYAlignment.Top else Enum.TextYAlignment.Center,
		TextWrapped = multiline == true,
		MultiLine = multiline == true,
		ClearTextOnFocus = false,
		TextTruncate = if multiline then Enum.TextTruncate.None else Enum.TextTruncate.AtEnd,
		ZIndex = zz + 1,
	}, well)
	if maxChars then
		if multiline then
			counter = text(well, "Counter", w - 90, h - 22, 80, 20, "", F.mono, 17, C.dim, RIGHT, zz + 1)
		else
			counter = text(well, "Counter", w - 80, 0, 70, h, "", F.mono, 17, C.dim, RIGHT, zz + 1)
		end
		local function count()
			if #tb.Text > maxChars then
				tb.Text = tb.Text:sub(1, maxChars)
			end
			local c = counter
			if c then
				c.Text = string.format("%d/%d", #tb.Text, maxChars)
			end
		end
		tb:GetPropertyChangedSignal("Text"):Connect(count)
		count()
	end
	return {
		box = tb,
		counter = counter,
		set = function(str: string)
			tb.Text = str
		end,
	}
end

-- A list that scrolls: rows go in with LayoutOrder; the canvas grows with them.
function Kit.list(parent: Instance, name: string, x: number, y: number, w: number, h: number, pad: number?, z: number?): ScrollingFrame
	local sf: ScrollingFrame = make("ScrollingFrame", {
		Name = name,
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(w, h),
		BackgroundTransparency = 1,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = C.dim,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ZIndex = z or 4,
	}, parent)
	make("UIListLayout", { Padding = UDim.new(0, pad or Kit.GAP), SortOrder = Enum.SortOrder.LayoutOrder }, sf)
	return sf
end

function Kit.clearList(sf: ScrollingFrame)
	for _, c in sf:GetChildren() do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
end

-- A small red key with a square and STOP (60 x 60). Two-tap: the first tap arms it ("TAP AGAIN" for 3 s).
function Kit.stopKey(parent: Instance, name: string, x: number, y: number, onStop: () -> (), z: number): TextButton
	local b: TextButton = make("TextButton", { Name = name, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(60, 60), BackgroundColor3 = C.stop, Text = "", AutoButtonColor = false, ZIndex = z }, parent)
	corner(b, 8)
	stroke(b, 2, C.stopEdge)
	local square = box(b, "Square", 23, 10, 14, 14, C.ink, z + 1)
	local label = text(b, "Text", 0, 30, 60, 22, "STOP", F.mono, 17, C.ink, CENTER, z + 1)
	local armedAt = -math.huge
	b.Activated:Connect(function()
		local now = os.clock()
		if now - armedAt <= T.arm then
			armedAt = -math.huge
			label.Text = "STOP"
			square.Visible = true
			onStop()
		else
			armedAt = now
			square.Visible = false
			label.Text = "AGAIN"
			task.delay(T.arm, function()
				if os.clock() - armedAt >= T.arm - 0.05 then
					label.Text = "STOP"
					square.Visible = true
				end
			end)
		end
	end)
	return b
end

---------------------------------------------------------------------------
-- cartridges (running effects)
---------------------------------------------------------------------------

export type Effect = {
	id: string,
	label: string, -- "AURORA", "GOLD RUSH", "x3 LUCK"
	scope: string, -- "ALL" | "THIS" | "SRV"
	page: string?, -- the preset key whose pip pulses while it runs ("SKY", "EVENTS", "LUCK")
	color: Color3, -- the spine (a sky event's mutation colour)
	applied: number?,
	total: number?,
	note: string?, -- in place of applied (Gold Rush: its biome)
	left: number, -- seconds
	length: number, -- seconds (the progress bar)
	endsAt: number?, -- server time; when given, the countdown follows workspace:GetServerTimeNow()
	extend: string?, -- the +TIME key's legend ("+15 MIN", "+3 MIN"), shown on the AIR page
}

export type Cart = { label: TextLabel, effect: Effect, bar: Frame, barWidth: number }

-- One cartridge, w wide and 76 tall: spine, title, scope chip, applied, countdown over its ghost, progress, and keys at
-- the right (STOP always; +TIME when withExtend and the effect has one).
function Kit.cart(parent: Instance, i: number, e: Effect, w: number, withExtend: boolean, onStop: (string) -> (), onExtend: ((string) -> ())?, z: number): Cart
	local cart = box(parent, "Cart" .. i, 0, 0, w, 76, C.faceTop, z)
	cart.LayoutOrder = i
	corner(cart, 6)
	local spine = box(cart, "Spine", 0, 0, 8, 76, e.color, z + 1)
	corner(spine, 4)
	local keysW = 68 + (if withExtend and e.extend then 71 else 0)
	local inner = w - keysW -- the title, chip and countdown share this
	local clockW = 84
	text(cart, "Title", 16, 6, inner - 16 - clockW, 26, e.label, F.bodyBold, 20, C.ink, LEFT, z + 1)
	local cw = Kit.chip(cart, 16, 38, e.scope, e.scope, z + 1)
	local after = if e.applied then string.format("%d/%d", e.applied, e.total or e.applied) else (e.note or "")
	text(cart, "Applied", 22 + cw, 38, inner - 30 - cw, 22, after, F.mono, 17, if e.applied then C.amber else C.dim, LEFT, z + 1)
	text(cart, "LeftGhost", inner - clockW - 4, 6, clockW, 30, "88:88", F.mono, 24, C.ghost, RIGHT, z + 1)
	local left = text(cart, "Left", inner - clockW - 4, 6, clockW, 30, Kit.clock(e.left), F.mono, 24, C.amber, RIGHT, z + 2)
	local barWidth = inner - 20
	local track = box(cart, "Track", 16, 66, barWidth, 2, C.seg, z + 1)
	local bar = box(track, "Bar", 0, 0, barWidth * math.clamp(e.left / math.max(1, e.length), 0, 1), 2, C.amber, z + 2)
	if withExtend and e.extend then
		local xb, xcap = key(cart, "Extend" .. i, w - 139, 8, 60, 60, z + 1)
		local m = e.extend:match("^(%+%d+)") or e.extend
		text(xcap, "Plus", 0, 4, 60, 26, m, F.mono, 20, C.amber, CENTER, z + 3)
		text(xcap, "Unit", 0, 28, 60, 22, "MIN", F.mono, 17, C.dim, CENTER, z + 3)
		xb.Activated:Connect(function()
			if onExtend then
				onExtend(e.id)
			end
		end)
	end
	Kit.stopKey(cart, "Stop" .. i, w - 68, 8, function()
		onStop(e.id)
	end, z + 1)
	return { label = left, effect = e, bar = bar, barWidth = barWidth }
end

-- The shared countdown tick for a set of carts: blinking colon, red in the last minute, the bar draining.
function Kit.tickCarts(carts: { Cart }, t: number)
	local colon = (t % 1) < 0.5
	local now = workspace:GetServerTimeNow()
	for _, c in carts do
		local e = c.effect
		local left = if e.endsAt then e.endsAt - now else e.left
		local s = Kit.clock(left)
		c.label.Text = if colon then s else (s:gsub(":", " "))
		c.label.TextColor3 = if left <= 60 then C.red else C.amber
		c.bar.Size = UDim2.fromOffset(c.barWidth * math.clamp(left / math.max(1, e.length), 0, 1), 2)
	end
end

---------------------------------------------------------------------------
-- the fire key (TRANSMIT, FORCE, SEND, ...) and its result states
---------------------------------------------------------------------------

export type FireView = {
	mode: string, -- "idle" | "sent" | "partial" | "abort" | "undo" | "off"
	all: boolean, -- the reach is ALL (red) or THIS / one server (cyan)
	line1: string,
	line2: string,
	acks: number?,
	total: number?,
	applied: number?, -- partial
	left: number?, -- abort / undo: seconds left in the window
	window: number?, -- abort / undo: the window's length
}

export type Fire = {
	button: TextButton,
	set: (FireView) -> (),
	tick: (t: number) -> (),
	resend: TextButton,
	details: TextButton?,
}

-- A fire key w x 60 with a signal glyph, a verb (line 1) and the reach (line 2). Its slot also shows SENT (a sweep and an
-- ack bar), PARTIAL (a well with APPLIED ON n OF m, the missing server hollow, RESEND and, when wide, DETAILS), ABORT (a
-- message's 3 s window: SENDING IN 3 · TAP TO ABORT with an amber bar draining) and UNDO (a THIS action's 5 s UNDO).
function Kit.fireKey(parent: Instance, name: string, x: number, y: number, w: number, onFire: (mode: string) -> (), z: number?): Fire
	local zz = z or 4
	local slot = box(parent, name, x, y, w, 60, nil, zz)
	local fire: TextButton = make("TextButton", { Name = "Fire", Position = UDim2.fromOffset(0, 0), Size = UDim2.fromOffset(w, 60), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = zz + 1 }, slot)
	local depthStrip = box(fire, "Depth", 0, 4, w, 56, C.redDeep, zz + 1)
	corner(depthStrip, 8)
	local cap = box(fire, "Cap", 0, 0, w, 56, C.red, zz + 2)
	cap.ClipsDescendants = true
	corner(cap, 8)
	local g = grad(cap, C.red, C.redDeep)
	local s = stroke(cap, 2, C.redGlow)
	local shine = box(cap, "Shine", 8, 1, w - 16, 2, C.redGlow, zz + 2)
	Kit.waves(cap, 30, 28, C.ink, zz + 3)
	local line1 = text(cap, "Line1", 72, 3, w - 84, 28, "", F.silk, 24, C.redText, LEFT, zz + 3)
	local line2 = text(cap, "Line2", 72, 32, w - 84, 20, "", F.mono, 17, C.redLine, LEFT, zz + 3)
	local sweep = box(cap, "Sweep", -80, 0, 80, 56, WHITE, zz + 3)
	sweep.BackgroundTransparency = 0.8
	sweep.Visible = false
	local segW = 5
	local barW = 42 * segW
	local ackBar = box(cap, "Acks", w - barW - 20, 37, barW, 10, nil, zz + 3)
	ackBar.Visible = false
	local ackSegs: { Frame } = {}
	for i = 1, 42 do
		ackSegs[i] = box(ackBar, "Seg" .. i, (i - 1) * segW, 0, 4, 10, C.seg, zz + 3)
	end
	local drain = box(cap, "Drain", 0, 52, w, 4, C.amber, zz + 3) -- abort and undo windows
	drain.Visible = false
	fire.InputBegan:Connect(function(input)
		if tapped(input) then
			TweenService:Create(cap, TweenInfo.new(T.press), { Position = UDim2.fromOffset(0, 3) }):Play()
		end
	end)
	fire.InputEnded:Connect(function(input)
		if tapped(input) then
			TweenService:Create(cap, TweenInfo.new(T.release, Enum.EasingStyle.Back), { Position = UDim2.fromOffset(0, 0) }):Play()
		end
	end)
	local view: FireView = { mode = "idle", all = false, line1 = "", line2 = "" }
	fire.Activated:Connect(function()
		onFire(view.mode)
	end)

	-- the partial result, in the slot's place
	local wide = w >= 500
	local well = box(slot, "Partial", 0, 0, w, 60, C.well, zz + 1)
	corner(well, 8)
	well.Visible = false
	circle(well, "Lamp", 20, 30, 16, C.amber, zz + 2)
	local _, partialText = Kit.tape(well, "Tape", 36, 4, 214, 26, "", F.mono, 17, -0.5, nil, nil, nil, zz + 2)
	local partialBar = box(well, "Acks", 36, 40, barW, 10, nil, zz + 2)
	local partialSegs: { Frame } = {}
	for i = 1, 42 do
		partialSegs[i] = box(partialBar, "Seg" .. i, (i - 1) * segW, 0, 4, 10, C.seg, zz + 2)
	end
	local resendW = if wide then 150 else w - 258
	local resendButton, resendCap = key(well, "Resend", 258, 0, resendW, 60, zz + 2)
	local resendText = text(resendCap, "Text", 0, 0, resendW, 56, "", F.mono, 17, C.ink, CENTER, zz + 4)
	local detailsButton: TextButton? = nil
	if wide then
		local db, dcap = key(well, "Details", 419, 0, w - 419, 60, zz + 2)
		text(dcap, "Text", 0, 0, w - 419, 56, "DETAILS", F.mono, 17, C.ink, CENTER, zz + 4)
		detailsButton = db
	end

	local function fillSegs(segs: { Frame }, n: number, total: number, missingStroke: boolean?)
		for i, seg in segs do
			seg.Visible = i <= total
			seg.BackgroundColor3 = if i <= n then C.green else C.seg
			local st = seg:FindFirstChildOfClass("UIStroke")
			if i > n and i <= total and missingStroke then
				seg.BackgroundTransparency = 1
				if not st then
					stroke(seg, 1, C.red)
				end
			else
				seg.BackgroundTransparency = 0
				if st then
					st:Destroy()
				end
			end
		end
	end

	local function set(v: FireView)
		view = v
		local all = v.all
		local off = v.mode == "off"
		g.Color = if off then ColorSequence.new(C.capTop, C.capBottom) elseif all then ColorSequence.new(C.red, C.redDeep) else ColorSequence.new(C.cyanTop, C.cyanDeep)
		s.Color = if off then C.housingEdge elseif all then C.redGlow else C.cyan
		shine.BackgroundColor3 = if off then C.bevel elseif all then C.redGlow else C.cyan
		depthStrip.BackgroundColor3 = if off then C.depth elseif all then C.redDeep else C.cyanDeep
		line1.TextColor3 = if off then C.dim elseif all then C.redText else C.cyanText
		line2.TextColor3 = if off then C.dim elseif all then C.redLine else C.cyanText
		local partial = v.mode == "partial"
		fire.Visible = not partial
		well.Visible = partial
		local sent = v.mode == "sent"
		sweep.Visible = sent
		ackBar.Visible = sent
		drain.Visible = v.mode == "abort" or v.mode == "undo"
		line1.Text = v.line1
		line2.Text = v.line2
		if sent then
			fillSegs(ackSegs, v.acks or 0, v.total or 42)
			-- the ack bar takes the right end of line 2
			line2.Size = UDim2.fromOffset(math.max(60, w - 84 - barW - 24), 20)
		else
			line2.Size = UDim2.fromOffset(w - 84, 20)
		end
		if v.mode == "abort" or v.mode == "undo" then
			local frac = math.clamp((v.left or 0) / math.max(0.01, v.window or 1), 0, 1)
			drain.Size = UDim2.fromOffset(w * frac, 4)
			drain.BackgroundColor3 = if v.mode == "abort" then C.amber else C.cyan
		end
		if partial then
			local total = v.total or 42
			local applied = v.applied or total
			partialText.Text = string.format("APPLIED ON %d OF %d", applied, total)
			fillSegs(partialSegs, applied, total, true)
			resendText.Text = string.format("RESEND TO %d", total - applied)
		end
	end

	local function tick(t: number)
		if view.mode == "sent" then
			sweep.Position = UDim2.fromOffset(-80 + ((t % T.sweep) / T.sweep) * (w + 80), 0)
		end
	end

	return { button = fire, set = set, tick = tick, resend = resendButton, details = detailsButton }
end

-- The reach as words for line 2 of a fire key ("ALL 42 SERVERS", "THIS SERVER #7F3A", "SRV 9C1E").
function Kit.reach(scope: string, servers: number, here: string, tuned: string?, short: boolean?): string
	if scope == "ALL" then
		return if short then string.format("ALL %d SRV", servers) else string.format("ALL %d SERVERS", servers)
	elseif tuned then
		return "SRV " .. tuned
	end
	return if short then "#" .. here else "THIS SERVER #" .. here
end

return Kit
