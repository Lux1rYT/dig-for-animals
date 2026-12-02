--!strict
-- Dig for Animals: Gui/Advent
-- Install: StarterPlayerScripts/Client/Gui/Advent (ModuleScript)
--
-- The advent calendar (draft, GUI round 20, phase 4, 2026-12-02). Max: "also add an advent calender! That would be
-- great for the players to return and continue playing", then "make the advent calender more christmas themed!".
-- The dig-site panel in the snow: snow on its grass edge, on the title sign, on every door and on the clock, snow
-- falling over the doors, holly, a string of Christmas lights, a penguin peeking out of the snow (with room above).
-- One door a day, painted red and green like a wooden advent calendar:
--   today     a gold door on a turning sunburst with a wreath round its number, breathing gently, a green OPEN!
--             ribbon: the whole door is the button (opened fires the day)
--   late      a past door the server still lets you open (its rule): its red or green door with the OPEN! ribbon
--   claimed   the door stands open against the left side of its hole and the hole shows what it gave, with a tick
--   missed    a past door the server keeps shut: frosted over, MISSED under the number
--   locked    a door to come; what is behind stays a surprise
--   the last  (day 24) a pine-green door with a Christmas tree, its number on a gold coin
-- The bar under the doors says which day it is, the server's rule and how long until the next door. The game may open
-- after December, so the title, the days and the rewards are data. Renders data handed to set(); the server owns the
-- clock, the rules and the rewards; play(day) swings a door open once the server has said yes. Not wired in yet.

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)
local Motion = require(script.Parent.Motion)

local Advent = {}

export type Day = {
	day: number,
	state: string, -- "locked" | "today" | "late" | "claimed" | "missed"
	icon: string?, -- the reward's picture (shown once the door is open)
	amount: string?, -- "500", "x3", "15 MIN"
}
export type State = {
	title: string?, -- default "ADVENT CALENDAR"
	days: { Day },
	today: number,
	nextIn: string, -- when the next door opens, from the server's clock ("14:32:10")
	note: string?, -- the server's rule, in short words ("Missed doors stay shut.")
	examples: boolean?, -- the preview: the rewards are examples
}
export type Advent = {
	root: Frame,
	set: (State) -> (),
	layout: (Device.Profile) -> (),
	open: () -> (),
	close: () -> (),
	closeButton: TextButton,
	opened: BindableEvent, -- Fire(day): a today or late door was tapped (the server decides)
	play: (number) -> (), -- swings that door open (after set() with it claimed)
}

local WIDTH = 860
local GAP = 10
local GRID_TOP = 40 -- under the lights (the doors' snow rises into the gap above them)
local WHITE = Color3.new(1, 1, 1)
local INK = Theme.Ink

-- the Christmas colours: painted doors in red and green, gold for today, frost for a missed door, pine for the last
type Tone = { top: Color3, bottom: Color3 }
local RED: Tone = { top = Color3.fromRGB(234, 82, 72), bottom = Color3.fromRGB(168, 32, 42) }
local GREEN: Tone = { top = Color3.fromRGB(82, 186, 86), bottom = Color3.fromRGB(26, 114, 54) }
local GOLD: Tone = { top = Theme.Swatch.Yellow.top, bottom = Theme.Swatch.Orange.bottom }
local FROST: Tone = { top = Color3.fromRGB(224, 236, 248), bottom = Color3.fromRGB(150, 172, 202) }
local PINE: Tone = { top = Color3.fromRGB(44, 132, 78), bottom = Color3.fromRGB(14, 66, 42) }
local SNOW_SHADE = Color3.fromRGB(226, 238, 250)
local SNOW_EDGE = Color3.fromRGB(150, 178, 216)
local WIRE = Color3.fromRGB(30, 92, 50)
local BULBS = {
	Color3.fromRGB(255, 72, 72),
	Color3.fromRGB(255, 214, 72),
	Color3.fromRGB(86, 222, 96),
	Color3.fromRGB(96, 186, 255),
}

local function clear(container: Instance)
	for _, child in container:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

-- Snow resting on a frame's top edge (decoration only, never input): a white band in the frame's own corner radius,
-- so it follows the rounded corners (Kit.grassTop's way), soft lumps along the flat top and a few drips under the band.
-- The lumps and drips are drawn over ink copies of themselves a little bigger, and the band sits between the two
-- layers, so one ink outline runs round the snow's top and drips while the band hides the rest.
type SnowOpts = { radius: number, depth: number, z: number, lumps: number, rise: number, drips: number?, seed: number?, lift: number? }
local function snowTop(target: GuiObject, o: SnowOpts): Frame
	local r, b = o.radius, o.depth
	local seed = o.seed or 0
	-- lift: the whole cap sits that many units higher (on top of a sign rather than over its words)
	local holder = Kit.frame({ Name = "Snow", Position = UDim2.fromOffset(0, -(o.lift or 0)), Size = UDim2.fromScale(1, 1), ZIndex = o.z, Parent = target })
	-- three layers in the holder: the ink copies (z), the band (z + 1), the white lumps and drips (z + 2)
	local function boxes(name: string, z: number): (Frame, Frame)
		local lumps = Kit.frame({ Name = name .. "Lumps", Position = UDim2.new(0, r * 0.5, 0, -o.rise), Size = UDim2.new(1, -r, 0, o.rise * 2), ZIndex = z, Parent = holder })
		local drips = Kit.frame({ Name = name .. "Drips", Position = UDim2.new(0, r, 0, b - 5), Size = UDim2.new(1, -2 * r, 0, 24), ZIndex = z, Parent = holder })
		return lumps, drips
	end
	local inkLumps, inkDrips = boxes("Ink", o.z)
	local whiteLumps, whiteDrips = boxes("White", o.z + 2)
	local function put(parent: Frame, x: number, y: number, w: number, h: number, anchor: Vector2, ink: boolean)
		local grow = if ink then 5 else 0
		local dy = if ink and anchor.Y == 0 then -2.5 else 0
		local f = Kit.frame({ Name = if ink then "Ink" else "Snow", AnchorPoint = anchor, Position = UDim2.new(x, 0, 0, y + dy), Size = UDim2.fromOffset(w + grow, h + grow), BackgroundColor3 = if ink then INK else WHITE, ZIndex = parent.ZIndex, Parent = parent })
		Kit.round(f)
	end
	for i = 1, o.lumps do
		local k = 0.82 + 0.34 * ((i * 7 + seed * 3) % 5) / 4
		local d = o.rise * 2 * k
		local x = (i - 0.5) / o.lumps
		put(inkLumps, x, o.rise, d, d, Vector2.new(0.5, 0.5), true)
		put(whiteLumps, x, o.rise, d, d, Vector2.new(0.5, 0.5), false)
	end
	for j = 1, (o.drips or 0) do
		local m = o.drips :: number
		local w = 9 + ((j * 5 + seed) % 3) * 3
		local h = 11 + ((j * 3 + seed * 2) % 3) * 4
		local x = (j - 0.5) / m + 0.06 * (((j + seed) % 3) - 1)
		put(inkDrips, x, 0, w, h, Vector2.new(0.5, 0), true)
		put(whiteDrips, x, 0, w, h, Vector2.new(0.5, 0), false)
	end
	local h = math.max(2 * r, b + r) + 2
	local f = b / h
	local band = Kit.frame({ Name = "Band", Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = WHITE, ZIndex = o.z + 1, Parent = holder })
	Kit.corner(band, r)
	Kit.new("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, WHITE),
			ColorSequenceKeypoint.new(f * 0.55, WHITE),
			ColorSequenceKeypoint.new(f * 0.8, SNOW_SHADE),
			ColorSequenceKeypoint.new(f * 0.84, SNOW_EDGE),
			ColorSequenceKeypoint.new(1, SNOW_EDGE),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(f, 0),
			NumberSequenceKeypoint.new(math.min(f + 0.001, 0.998), 1),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Parent = band,
	})
	return holder
end

-- lumps for a width: each about 2 x rise wide, a quarter overlapping the next, so the snow's top reads as one fluffy edge
local function lumpsFor(width: number, rise: number): number
	return math.max(3, math.floor(width / (1.5 * rise)))
end

function Advent.new(gui: ScreenGui): Advent
	local panel = Kit.panel({ Name = "Advent", Title = "ADVENT CALENDAR", Icon = "icon_advent", IconSize = 104, Width = WIDTH, Body = "Dark", Parent = gui })
	panel.title.TextSize = 36
	local body = panel.body
	local opened = Instance.new("BindableEvent")

	-- winter on the panel: snow over the grass edge (the grass blades and drips stay under it, hidden), on the sign,
	-- holly on the sign's end; a penguin peeks out of the snow (Kit's peek, where there is room above the panel)
	panel.turf.Visible = false
	local grassDrips = panel.crate:FindFirstChild("GrassDrips")
	if grassDrips and grassDrips:IsA("GuiObject") then
		grassDrips.Visible = false
	end
	snowTop(panel.crate, { radius = 24, depth = 16, z = 5, lumps = lumpsFor(WIDTH - 24, 9), rise = 9, drips = 9, seed = 1 })
	snowTop(panel.sign, { radius = 12, depth = 5, z = 9, lumps = lumpsFor(panel.sign.Size.X.Offset - 12, 6), rise = 6, seed = 2, lift = 6 })
	Kit.image("decor_holly", { Name = "Holly", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -6, 0, 4), Size = UDim2.fromOffset(46, 46), Rotation = 14, ZIndex = 12, Parent = panel.sign })
	if panel.decor then
		panel.decor.peekOnly = { "animal_Penguin" }
	end

	-- the lights: a green wire across the top with bulbs hanging from it, twinkling one after another
	local lights = Kit.frame({ Name = "Lights", Position = UDim2.fromOffset(10, 4), Size = UDim2.new(1, -20, 0, 32), ZIndex = 5, Parent = body })
	local wire = Kit.frame({ Name = "Wire", Position = UDim2.fromOffset(0, 7), Size = UDim2.new(1, 0, 0, 4), BackgroundColor3 = WIRE, ZIndex = 5, Parent = lights })
	Kit.round(wire)
	Kit.stroke(wire, 1.5)
	local bulbs: { Frame } = {}

	local grid = Kit.frame({ Name = "Doors", Position = UDim2.fromOffset(12, GRID_TOP), Size = UDim2.new(1, -24, 1, -GRID_TOP - 58), ZIndex = 5, Parent = body })
	-- snow falling over the doors (white flakes drifting down and swaying; still with Reduced Motion). Never input.
	local flurry = Kit.frame({ Name = "Snowfall", Position = UDim2.fromOffset(12, GRID_TOP - 30), Size = UDim2.new(1, -24, 1, -GRID_TOP + 30 - 58), ClipsDescendants = true, ZIndex = 15, Parent = body })
	local flakes: { { frame: Frame, x: number, speed: number, phase: number, sway: number } } = {}
	for i = 1, 26 do
		local size = 3 + (i * 5) % 5
		local flake = Kit.frame({ Name = "Flake", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(size, size), BackgroundColor3 = WHITE, BackgroundTransparency = 0.12 + 0.08 * (i % 4), ZIndex = 15, Parent = flurry })
		Kit.round(flake)
		flakes[i] = { frame = flake, x = ((i * 0.618) % 1), speed = 0.045 + 0.02 * ((i * 3) % 4) / 3, phase = (i * 0.37) % 1, sway = 0.6 + (i % 3) * 0.35 }
	end
	Motion.idle(flurry, function(t)
		local time = if Motion.reduced() then 0 else t
		for _, fl in flakes do
			local y = ((time * fl.speed + fl.phase) % 1.08) - 0.04
			local x = fl.x + 0.012 * math.sin(time * fl.sway + fl.phase * 6.28)
			fl.frame.Position = UDim2.fromScale(x, y)
		end
	end)

	-- the bar: the day and the rule on the left, the clock on the right (snow on it, holly on its end)
	local info = Kit.text({ Name = "Info", Text = "", Position = UDim2.new(0, 14, 1, -54), Size = UDim2.new(1, -290, 0, 48), TextSize = 18, Font = "Body", Stroke = 2, X = "left", Wrap = true, ZIndex = 6, Parent = body })
	local clock = Kit.frame({ Name = "Clock", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -12, 1, -10), Size = UDim2.fromOffset(252, 40), BackgroundColor3 = Theme.Color.Trench, BackgroundTransparency = 0.15, ZIndex = 6, Parent = body })
	Kit.round(clock)
	Kit.stroke(clock, 2.5)
	local clockText = Kit.text({ Name = "Text", Text = "", Position = UDim2.fromOffset(0, 2), TextSize = 19, Font = "Body", Color = WHITE, Stroke = 2, Rich = true, ZIndex = 7, Parent = clock })
	snowTop(clock, { radius = 20, depth = 7, z = 8, lumps = lumpsFor(252 - 20, 5), rise = 5, drips = 3, seed = 3 })
	-- holly on the pill's left end, above its words
	Kit.image("decor_holly", { Name = "Holly", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(12, -4), Size = UDim2.fromOffset(32, 32), Rotation = -16, ZIndex = 11, Parent = clock })

	local state: State? = nil
	local gridW, gridH = 0, 0
	local pending: number? = nil -- play(): the door to swing open on the next render

	local function buildLights(width: number)
		for _, b in bulbs do
			b:Destroy()
		end
		table.clear(bulbs)
		local n = math.max(math.floor(width / 40), 4)
		for i = 1, n do
			local x = (i - 0.5) / n
			local bulb = Kit.frame({ Name = "Bulb" .. i, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(x, 0, 0, 13), Size = UDim2.fromOffset(12, 16), BackgroundColor3 = BULBS[(i - 1) % #BULBS + 1], ZIndex = 6, Parent = lights })
			Kit.round(bulb)
			Kit.stroke(bulb, 1.5)
			local shine = Kit.frame({ Name = "Shine", Position = UDim2.fromOffset(3, 3), Size = UDim2.fromOffset(3, 6), BackgroundColor3 = WHITE, BackgroundTransparency = 0.25, ZIndex = 7, Parent = bulb })
			Kit.round(shine)
			-- its socket, part of the bulb (rebuilt with it)
			local cap = Kit.frame({ Name = "Cap", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0, 2), Size = UDim2.fromOffset(8, 6), BackgroundColor3 = WIRE:Lerp(INK, 0.4), ZIndex = 6, Parent = bulb })
			Kit.corner(cap, 2)
			table.insert(bulbs, bulb)
		end
	end
	-- the twinkle: each bulb dims and brightens on its own beat (all lit with Reduced Motion)
	Motion.idle(lights, function(t)
		local still = Motion.reduced()
		for i, b in bulbs do
			local glow = if still then 1 else 0.5 + 0.5 * math.sin(t * 2.6 + i * 1.9)
			b.BackgroundTransparency = 0.04 + 0.45 * (1 - glow)
		end
	end)

	-- a painted wooden door leaf: wood grain over its colour, planks, a top shine
	local function woodLeaf(parent: Instance, tone: Tone, z: number, grainTransparency: number): Frame
		local leaf = Kit.frame({ Name = "Door", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, ClipsDescendants = true, ZIndex = z, Parent = parent })
		Kit.corner(leaf, 12)
		Kit.gradient(leaf, tone.top, tone.bottom)
		local grain = Kit.tile("wood", 0, { Name = "Grain", TileSize = UDim2.fromOffset(140, 36), ImageTransparency = grainTransparency, ZIndex = z, Parent = leaf })
		Kit.corner(grain, 12)
		for _, x in { 0.34, 0.66 } do
			Kit.frame({ Name = "Plank", Position = UDim2.new(x, -1, 0, 6), Size = UDim2.new(0, 3, 1, -12), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.8, ZIndex = z, Parent = leaf })
		end
		local shine = Kit.frame({ Name = "Shine", Position = UDim2.fromOffset(8, 12), Size = UDim2.new(1, -16, 0, 3), BackgroundColor3 = WHITE, BackgroundTransparency = 0.55, ZIndex = z, Parent = leaf })
		Kit.round(shine)
		return leaf
	end

	local function door(d: Day, x: number, y: number, w: number, h: number, last: boolean, painted: Tone)
		local holder = Kit.frame({ Name = "Day" .. d.day, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), ZIndex = 6, Parent = grid })
		local pulse = Kit.new("UIScale", { Name = "Pulse", Parent = holder })
		-- the hole the door covers: dug-out dark earth with a shadow under its top edge
		local hole = Kit.frame({ Name = "Hole", Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, ClipsDescendants = true, ZIndex = 6, Parent = holder })
		Kit.corner(hole, 12)
		Kit.stroke(hole, 3)
		Kit.gradient(hole, Theme.Color.Trench, Theme.Color.BodyBottom:Lerp(Theme.Color.Trench, 0.4))
		local shade = Kit.frame({ Name = "Shade", Size = UDim2.new(1, 0, 0, 14), BackgroundColor3 = INK, BackgroundTransparency = 0.45, ZIndex = 6, Parent = hole })
		Kit.corner(shade, 12)
		-- what it gave (shown when open), under the lintel's snow
		local reward = Kit.frame({ Name = "Reward", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), ZIndex = 7, Visible = false, Parent = hole })
		local rewardScale = Kit.new("UIScale", { Name = "Pop", Parent = reward }) -- pops round its middle
		local art = math.min(w * 0.5, h * 0.5)
		if d.icon then
			Kit.image(d.icon, { Name = "Icon", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 6, 0, 12 + art / 2), Size = UDim2.fromOffset(art, art), ZIndex = 8, Parent = reward })
		end
		local amount = Kit.text({ Name = "Amount", Text = d.amount or "", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 6, 1, -5), Size = UDim2.new(1, -22, 0, 24), TextSize = 19, Font = "Body", Stroke = 2, ZIndex = 8, Parent = reward })
		amount.TextScaled = true
		Kit.new("UITextSizeConstraint", { MaxTextSize = 19, MinTextSize = 17, Parent = amount })
		local tick = Kit.frame({ Name = "Tick", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -4, 0, 10), Size = UDim2.fromOffset(26, 26), BackgroundColor3 = WHITE, ZIndex = 9, Parent = reward })
		Kit.round(tick)
		Kit.stroke(tick, 2)
		Kit.gradient(tick, Theme.Swatch.Green.top, Theme.Swatch.Green.bottom)
		Kit.image("icon_check", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(20, 20), ZIndex = 10, Parent = tick })

		-- the door
		local isToday = d.state == "today"
		local canOpen = isToday or d.state == "late"
		local missed = d.state == "missed"
		local tone = if missed then FROST elseif isToday then GOLD elseif last then PINE else painted
		local leafHolder = Kit.frame({ Name = "Leaf", Size = UDim2.fromScale(1, 1), ZIndex = 9, Parent = holder })
		local leaf = woodLeaf(leafHolder, tone, 9, if missed then 0.6 else 0.3)
		local edge = Kit.stroke(leaf, if isToday then 4 else 3)
		if isToday then
			edge.Color = WHITE
			local burst = Kit.image("sunburst", { Name = "Burst", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.4), Size = UDim2.fromOffset(w * 2.6, w * 2.6), ImageTransparency = 0.5, ZIndex = 9, Parent = leaf })
			Kit.spin(burst, Theme.Motion.sunburstSpeed)
		end
		-- today's number sits in a wreath at the top of the door (28 units); the others are 34
		local numberSize = if isToday and not last then 28 else 34
		local numberY = if isToday and not last then 0.32 elseif canOpen then 0.36 else 0.52
		if last and not missed then
			-- the last door: a Christmas tree, the number on a gold coin in its corner
			Kit.image("icon_tree", { Name = "Tree", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.4, if canOpen then 0.42 else 0.58), Size = UDim2.fromOffset(h * 0.8, h * 0.8), ZIndex = 10, Parent = leaf })
			local coin = Kit.frame({ Name = "Coin", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -5, 0, 13), Size = UDim2.fromOffset(36, 36), BackgroundColor3 = WHITE, ZIndex = 10, Parent = leaf })
			Kit.round(coin)
			Kit.stroke(coin, 2.5)
			Kit.gradient(coin, Theme.Swatch.Yellow.top, Theme.Swatch.Yellow.bottom)
			Kit.text({ Name = "Number", Text = tostring(d.day), Position = UDim2.fromOffset(0, 3), TextSize = 19, Font = "Display", Color = Theme.Color.PaperInk, Stroke = 0, ZIndex = 11, Parent = coin })
		else
			if isToday then
				-- a wreath round today's number, hung at the top of the door (the gold door has no snow: the wreath's bow
				-- shows); the ribbon may cover its lowest berries
				local ring = math.floor(math.min(h * 0.66, w * 0.6))
				Kit.image("icon_wreath", { Name = "Wreath", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, numberY, 0), Size = UDim2.fromOffset(ring, ring), ZIndex = 10, Parent = leaf })
			else
				-- the knob
				local knob = Kit.frame({ Name = "Knob", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -12, 0.58, 0), Size = UDim2.fromOffset(10, 10), BackgroundColor3 = Theme.Color.Coin, ZIndex = 10, Parent = leaf })
				Kit.round(knob)
				Kit.stroke(knob, 1.5)
			end
			local number = Kit.text({ Name = "Number", Text = tostring(d.day), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, numberY, math.floor(numberSize * Kit.DisplayLift + 0.5)), Size = UDim2.fromOffset(w, numberSize + 8), TextSize = numberSize, Font = "Display", Color = WHITE, Stroke = 3, ZIndex = 11, Parent = leaf })
			if missed then
				number.TextTransparency = 0.3
				Kit.text({ Name = "Missed", Text = "MISSED", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -4), Size = UDim2.new(1, -8, 0, 22), TextSize = 17, Font = "Display", Color = WHITE, Stroke = 2.5, ZIndex = 11, Parent = leaf })
			end
		end
		if canOpen then
			-- the whole door is the tap target; a green ribbon with white stripes says what it does
			local ribbon = Kit.frame({ Name = "Ribbon", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -5), Size = UDim2.new(1, -12, 0, 28), BackgroundColor3 = WHITE, ZIndex = 11, Parent = leaf })
			Kit.corner(ribbon, 9)
			Kit.stroke(ribbon, 2.5)
			Kit.gradient(ribbon, Theme.Swatch.Green.top, Theme.Swatch.Green.bottom)
			local stripes = Kit.tile("stripes", 18, { Name = "Stripes", ImageTransparency = 0.72, ZIndex = 11, Parent = ribbon })
			Kit.corner(stripes, 9)
			Kit.text({ Name = "Text", Text = "OPEN!", Position = UDim2.fromOffset(0, 3), TextSize = 19, Font = "Display", Stroke = 2.5, ZIndex = 12, Parent = ribbon })
			local tap = Kit.new("TextButton", { Name = "Open", Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 13, Parent = holder })
			Kit.pressable(tap, leafHolder)
			tap.Activated:Connect(function()
				opened:Fire(d.day)
			end)
		end
		if isToday then
			-- today's door breathes (1.4 s), so it is the first thing seen
			Motion.idle(holder, function(t)
				pulse.Scale = if Motion.reduced() then 1 else 1 + 0.035 * (0.5 - 0.5 * math.cos(t * math.pi * 2 / 1.4))
			end)
		end
		-- snow on the door's top (the lintel's, so it stays when the door opens), but not on today's gold door with its
		-- wreath; holly on a few doors
		if not (isToday and not last) then
			snowTop(holder, { radius = 12, depth = 10, z = 12, lumps = lumpsFor(w - 12, 7), rise = 7, drips = 2, seed = d.day })
		end
		if d.day % 5 == 3 and not isToday and not last then
			Kit.image("decor_holly", { Name = "Holly", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(9, 6), Size = UDim2.fromOffset(32, 32), Rotation = -14, ZIndex = 13, Parent = holder })
		end

		-- an open door: swung against the left side of its hole (a narrow, darker leaf), the reward showing
		local function setOpen(share: number)
			leaf.Size = UDim2.fromScale(share, 1)
			local dark = 1 - share
			for _, child in leaf:GetChildren() do
				if child:IsA("UIGradient") then
					child.Color = ColorSequence.new(tone.top:Lerp(Theme.Color.WoodLip, dark * 0.6), tone.bottom:Lerp(Theme.Color.WoodLip, dark * 0.6))
				elseif child:IsA("TextLabel") or (child:IsA("ImageLabel") and child.Name ~= "Grain") or child.Name == "Knob" or child.Name == "Coin" then
					child.Visible = share > 0.5
				end
			end
		end
		if d.state == "claimed" then
			reward.Visible = true
			if pending == d.day and not Motion.reduced() then
				-- play(): the door swings open (0.35 s Quad In), then the reward pops (0.3 s Back Out) and throws a few
				-- copies of its picture
				pending = nil
				setOpen(1)
				rewardScale.Scale = 0
				Motion.run(function(t)
					local a = math.clamp(t / 0.35, 0, 1)
					setOpen(1 - 0.86 * Motion.ease(a, Enum.EasingStyle.Quad, Enum.EasingDirection.In))
					local b = math.clamp((t - 0.3) / 0.3, 0, 1)
					rewardScale.Scale = Motion.ease(b, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
					if b >= 1 then
						if d.icon then
							Kit.iconBurst(holder, d.icon, math.min(w, h))
						end
						return true
					end
					return false
				end, holder)
			else
				setOpen(0.14)
			end
		end
	end

	local function render(s: State)
		state = s
		clear(grid)
		panel.title.Text = s.title or "ADVENT CALENDAR"
		local n = #s.days
		-- three rows; the columns follow from the number of days (8 for 24); red and green like a chequerboard
		local rows = 3
		local cols = math.max(math.ceil(n / rows), 1)
		local w = math.floor((gridW - (cols - 1) * GAP) / cols)
		local h = math.floor((gridH - (rows - 1) * GAP) / rows)
		for i, d in s.days do
			local col = (i - 1) % cols
			local row = math.floor((i - 1) / cols)
			door(d, col * (w + GAP), row * (h + GAP), w, h, i == n, if (col + row) % 2 == 0 then RED else GREEN)
		end
		local openToday = false
		for _, d in s.days do
			if d.state == "today" then
				openToday = true
			end
		end
		local gold = "#FFD648"
		local lead = if openToday then `Day {s.today} of {n}: open today's door!` else `Day {s.today} of {n}: come back tomorrow for door {math.min(s.today + 1, n)}!`
		info.Text = if s.note then `{lead} {s.note}` else lead
		if s.examples then
			info.Text = info.Text .. " (EXAMPLE REWARDS)"
		end
		clockText.Text = if s.today >= n then "THE LAST DOOR!" else `NEXT DOOR IN <font color="{gold}">{s.nextIn}</font>`
	end

	local function layout(p: Device.Profile)
		Kit.fitPanel(panel, p, gui, WIDTH, p.panelHeight or Theme.Size.panelHeight)
		-- winter: the grass edge's flowers, mushroom and tufts stay under the snow (Kit.layoutDecor shows them again)
		local decor = panel.decor
		if decor then
			decor.flower.Visible = false
			decor.mushroom.Visible = false
			for _, tuft in decor.tufts do
				tuft.image.Visible = false
			end
		end
		local width = panel.root.Size.X.Offset
		local height = panel.root.Size.Y.Offset
		-- the body (panel width minus 28; its height is the panel's minus the header's 58 and the 22 below)
		gridW = width - 28 - 24
		gridH = height - 58 - 22 - GRID_TOP - 58
		buildLights(width - 28 - 20)
		if state then
			render(state)
		end
	end

	return {
		root = panel.root,
		set = render,
		layout = layout,
		open = function()
			Kit.open(panel.root, panel.pop)
		end,
		close = function()
			Kit.close(panel.root, panel.pop)
		end,
		closeButton = panel.close.button,
		opened = opened,
		play = function(day: number)
			pending = day
			if state then
				render(state)
			end
		end,
	}
end

return Advent
