--!strict
-- Dig for Animals: Gui/DigCharge
-- Install: StarterPlayerScripts/Client/Gui/DigCharge (ModuleScript)
--
-- The dig bar (round 15, 2026-12-02). Max: at the pit a DIG button pops up; pressing it starts the
-- character's wind-up with the shovel and a bar that charges; the moment of the second press
-- decides how good the first strike is (PERFECT, GOOD, BAD; GREAT! suggested as a fourth), then the
-- dig starts. GUI only: the character's animation and what each result gives are not this module's.
-- From his references (two games' throw and cast bars, two videos): a tall capsule, red at the
-- bottom to green at the top, a white marker that swings up and down (about 1 s each way, slower
-- at the ends), a number beside the marker, "TAP TO ..." under the bar, the result word in its
-- colour on the press. Conventions only; the look is ours:
--   the tube   a core sample of the ground: its layers in the zone colours under a pebble grain,
--              glass shine, grass growing out of the top, planted in a dirt mound
--   marker     a white pill with a shovel pointing into the tube, the bonus beside it ("+12 m")
--   entrance   the mound pops, the tube rises out of it, the grass pops, TAP TO DIG! appears;
--              the marker starts once the tube stands (presses before that are ignored)
--   press      the marker takes the zone's colour and pops, a ring flashes, the word pops in its
--              colour; PERFECT! throws gems and sweeps a shine up the tube, BAD shakes
--   exit       the tube sinks back into its mound
-- Optional: a soil wipe across the whole screen (wipe()) to hide the camera moving behind the
-- digger, after the fade in Max's throw video.
-- Every result still starts the dig. Round 16 (2026-12-02, asked by the scripting session): the zone
-- edges, what each zone gives and the bar's timing are gameplay numbers in GameConfig.DigBar and come
-- in through start(); Theme keeps only the words and colours (Theme.DigZoneStyles). Max's rule: PERFECT
-- gives a head start into the target biome (never past its floor), BAD gives nothing; so the number
-- beside the marker is the head start of the zone under it, and none shows where a zone gives nothing.
-- The marker's height is a pure function of time (DigCharge.heightAt: always from the bottom, no
-- random phase), so the server judges the press with the same function and a latency allowance.
-- Round 22 (2026-12-02, the throw loop's rules, Max: "Yes, all six"): the snack chip beside the bar. A round button left
-- of the tube with the snack the player would use (the equipped one while any are left, else the first owned: the
-- game picks), how many are left and its luck. A tap while the bar charges arms one for this throw (snackPressed: the
-- game asks the server, Gear.ArmSnack); armed it turns green, says READY! and glows; a second tap disarms. On the press
-- an armed snack hops into the throw, otherwise the chip just shrinks away. With none left it is grey (NO SNACKS).
-- setSnack(nil) hides it. Tapping it never counts as the press (a GUI button sinks the tap).
-- Round 22b (Max: "make it so u can only dig up one animal, but make some more changes and make it better and a lot
-- cooler, maybe some animations will top it off"; he had read the "X3" badge as a triple dig): the count is a dark pill
-- across the button's foot ("3 LEFT"); the snack hops on its button while it waits (crouch, jump, squash, like the DIG
-- button's spade); arming throws it, spinning in an arc, onto the shovel on the marker, where it rides and wiggles
-- (disarming throws it back); the throw bursts it into bits and its luck pops up from the shovel ("x1.3 LUCK!"); the
-- chip drops in with the bar. The animations follow the server's state: setSnack with a new `armed` starts the flight.
-- Status: draft, run in the UI preview place with a frozen clock; input written but not tried by hand.

local UserInputService = game:GetService("UserInputService")

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)
local Assets = require(script.Parent.Assets)
local Motion = require(script.Parent.Motion)

local DigCharge = {}

-- one zone as GameConfig.DigBar.zones has it (the server judges the press with these numbers)
export type ZoneConfig = { id: string, from: number, headStart: number? }
-- a zone as drawn: the config's numbers with Theme.DigZoneStyles' words and colours
export type Zone = { id: string, word: string, from: number, headStart: number, color: Color3, low: Color3, high: Color3 }
export type Opts = {
	zones: { ZoneConfig }, -- GameConfig.DigBar.zones, weakest first (the first from 0)
	swing: number, -- GameConfig.DigBar: seconds for the marker's whole swing, bottom to top and back
	startDelay: number, -- GameConfig.DigBar: seconds from start() until the marker moves (presses before are ignored)
	auto: number?, -- GameConfig.DigBar: seconds of swinging before it presses itself (nil or 0: never)
	heightAt: ((t: number) -> number)?, -- the shared function the server judges with (default DigCharge.heightAt)
	format: ((headStart: number) -> string)?, -- a head start as text (default "+N m"); 0 or less shows nothing
	caption: string?, -- what the head start is, shown as it floats up ("HEAD START")
	input: string?, -- "touch" | "mouse" | "gamepad": the prompt's words (default: the device's)
	hold: number?, -- seconds the result stays up before the bar sinks
	shovel: string?, -- round 16: the player's shovel on the marker (an Assets name; a Field Spade when nil)
}
export type Result = { zone: Zone, height: number, value: number, text: string, t: number } -- t: seconds the marker had moved
-- round 22: the snack chip. count 0: none left (grey). icon: an Assets name ("snack_Carrot")
export type Snack = { icon: string?, count: number, armed: boolean?, luck: number? }
export type DigCharge = {
	root: Frame,
	start: (Opts?) -> (),
	press: () -> Result?,
	hide: () -> (),
	wipe: ((() -> ())?) -> (),
	layout: (Device.Profile, { GuiObject }?) -> (),
	bindButton: (GuiButton) -> (),
	charging: () -> boolean,
	pressed: BindableEvent, -- (Result) on the press: the game tells the server
	finished: BindableEvent, -- the bar has sunk: the dig starts
	heightAt: (number) -> number, -- marker height (0 to 1) t seconds after it starts moving
	timeFor: (number) -> number, -- the first time it reaches a height
	setSnack: (Snack?) -> (), -- round 22: the snack chip's state (nil hides it)
	snackPressed: BindableEvent, -- round 22: the chip was tapped while the bar charges with snacks left (arm or disarm)
}

local WHITE = Color3.new(1, 1, 1)
local INK = Theme.Ink

-- Design units (Fit UIScale = the HUD scale, capped so the whole bar fits the screen's height)
local W, H = 300, 380
local TUBE_W, TUBE_H = 60, 250
local CX = 150 -- the tube's centre line
local TUBE_TOP = 34
local CLIP_BOTTOM = 276 -- the tube rises out of the mound: hidden below this line
-- the marker travels between these lines (root units), above the mound so it always shows; the
-- tube's zone colours use the same scale, so the colour under the marker is the zone it reports
local Y_TOP, Y_BOTTOM = 50, 250
local TRAVEL = Y_BOTTOM - Y_TOP
local MOUND_BOTTOM = 318
local WORD_Y = 348 -- centre of TAP TO DIG! and the result word

-- round 22: the snack chip, left of the root (the shovel on the marker swings through the tube's left side), at the
-- tube's middle height: clear of the move stick on phones
local SNACK_W, SNACK_H = 124, 150
local SNACK_GAP = 10 -- from the root's left edge
local SNACK_Y = 150 -- its centre
local SNACK_BUTTON = 76
local SNACK_ICON = 56 -- the snack's picture on the button
-- round 22b: the armed snack rides the shovel on the marker (marker-row units: on the blade, left of the tube)
local RIDE_X, RIDE_BOTTOM, RIDE_SIZE = CX - TUBE_W / 2 - 36, -6, 42
-- round 22b: the snack's hop while it waits (like the DIG button's spade): crouch, rise, fall, land (seconds), then rest
local SNACK_HOP = { period = 2.4, crouch = 0.08, rise = 0.18, fall = 0.16, land = 0.12, height = 16, squash = 0.16, tilt = 8 }

local GEMS = { "decor_gem_green", "decor_clod1", "decor_gem_gold", "decor_clod2", "decor_gem_blue", "decor_clod3", "decor_gem_purple" }

local function heightAt(swing: number, t: number): number
	return (1 - math.cos(2 * math.pi * t / swing)) / 2
end

-- Pure (round 16, for the server too): the marker's height, 0 at the bottom and 1 at the top, t
-- seconds after it starts moving. It always starts at the bottom, going up; no random phase.
--   h(t) = (1 - cos(2 pi t / swing)) / 2
function DigCharge.heightAt(t: number, swing: number): number
	return heightAt(swing, t)
end

-- Pure: the zone a height falls in: the one with the highest `from` at or under it (zones weakest first).
function DigCharge.zoneAt(h: number, zones: { any }): any
	local pick = zones[1]
	for _, z in zones do
		if h >= z.from then
			pick = z
		end
	end
	return pick
end

-- Merges GameConfig.DigBar.zones with Theme.DigZoneStyles (an id with no style draws grey).
local GREY = { word = "", color = Color3.fromRGB(190, 190, 200), low = Color3.fromRGB(150, 150, 160), high = Color3.fromRGB(210, 210, 220) }
local function merge(configZones: { ZoneConfig }): { Zone }
	local out: { Zone } = {}
	for _, c in configZones do
		local style = (Theme.DigZoneStyles :: any)[c.id] or GREY
		table.insert(out, {
			id = c.id,
			word = if style.word ~= "" then style.word else string.upper(c.id),
			from = c.from,
			headStart = c.headStart or 0,
			color = style.color,
			low = style.low,
			high = style.high,
		})
	end
	table.sort(out, function(a, b)
		return a.from < b.from
	end)
	return out
end

local function defaultFormat(headStart: number): string
	return `+{math.floor(headStart + 0.5)} m`
end

local function luckText(luck: number): string
	local text = string.format("%.2f", math.floor(luck * 100 + 1e-6) / 100)
	return "x" .. (text:gsub("0+$", ""):gsub("%.$", ""))
end

-- round 22b: the waiting snack's hop at u seconds into its period: its lift (units, negative is up), its squash (+ wide
-- and short, - tall and thin) and its tilt (degrees). It crouches, jumps stretched, falls, lands squashed, rests.
local function snackHop(u: number): (number, number, number)
	local H = SNACK_HOP
	local t1 = H.crouch
	local t2 = t1 + H.rise
	local t3 = t2 + H.fall
	local t4 = t3 + H.land
	if u < t1 then
		return 0, H.squash * 0.7 * math.sin(math.pi / 2 * u / t1), 0
	elseif u < t2 then
		local a = (u - t1) / H.rise
		return -H.height * Motion.ease(a, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), -H.squash * 0.6 * (1 - a), H.tilt * a
	elseif u < t3 then
		local a = (u - t2) / H.fall
		return -H.height * (1 - Motion.ease(a, Enum.EasingStyle.Quad, Enum.EasingDirection.In)), -H.squash * 0.3 * a, H.tilt * (1 - 2 * a)
	elseif u < t4 then
		local a = (u - t3) / H.land
		return 0, H.squash * Motion.hump(a), -H.tilt * 0.5 * (1 - a)
	end
	return 0, 0, 0
end

local function timeFor(swing: number, h: number): number
	return swing / (2 * math.pi) * math.acos(1 - 2 * math.clamp(h, 0, 1))
end

local function promptFor(input: string): string
	if input == "mouse" then
		return "CLICK TO DIG!"
	elseif input == "gamepad" then
		return "PRESS X TO DIG!"
	end
	return "TAP TO DIG!"
end

local function deviceInput(): string
	local pref = UserInputService.PreferredInput
	if pref == Enum.PreferredInput.KeyboardAndMouse then
		return "mouse"
	elseif pref == Enum.PreferredInput.Gamepad then
		return "gamepad"
	end
	return "touch"
end

-- Where a marker height (0 bottom, 1 top) falls on the tube, as a share of the tube from its top.
local function tOf(h: number): number
	return (Y_BOTTOM - h * TRAVEL - TUBE_TOP) / TUBE_H
end

-- A colour sequence with hard edges between the zones (bottom = 0): one smooth band per zone.
local function zoneSequence(zones: { Zone }): ColorSequence
	local points: { ColorSequenceKeypoint } = {}
	-- UIGradient at Rotation 90 runs from the top (0) to the bottom (1): walk the zones top first
	for i = #zones, 1, -1 do
		local z = zones[i]
		local tTop = if i == #zones then 0 else tOf(zones[i + 1].from)
		local tBottom = if i == 1 then 1 else tOf(z.from)
		local first = #points == 0
		table.insert(points, ColorSequenceKeypoint.new(if first then 0 else tTop + 0.002, z.high))
		table.insert(points, ColorSequenceKeypoint.new(if i == 1 then 1 else tBottom - 0.002, z.low))
	end
	return ColorSequence.new(points)
end

function DigCharge.new(gui: ScreenGui, wipeGui: ScreenGui?): DigCharge
	local pressed = Instance.new("BindableEvent")
	local finished = Instance.new("BindableEvent")
	local snackPressed = Instance.new("BindableEvent")
	local zones: { Zone } = merge({ { id = "Bad", from = 0 } })
	local M = Theme.Motion

	local root = Kit.frame({ Name = "DigBar", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.6, 0.5), Size = UDim2.fromOffset(W, H), Visible = false, Parent = gui })
	local fit = Kit.new("UIScale", { Name = "Fit", Parent = root })
	local shakeFrame = Kit.frame({ Name = "Shake", Size = UDim2.fromScale(1, 1), Parent = root })

	-------------------------------------------------------------------- the tube, clipped at the mound
	local clip = Kit.frame({ Name = "Clip", Position = UDim2.fromOffset(0, -40), Size = UDim2.fromOffset(W, CLIP_BOTTOM + 40), ClipsDescendants = true, ZIndex = 2, Parent = shakeFrame })
	local lift = Kit.frame({ Name = "Lift", Size = UDim2.fromOffset(W, CLIP_BOTTOM + 40), ZIndex = 2, Parent = clip })
	-- a soft glow behind the top that grows as the marker nears it
	local topGlow = Kit.image("glow", { Name = "TopGlow", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(CX, 40 + TUBE_TOP + 20), Size = UDim2.fromOffset(170, 170), ImageColor3 = (Theme.DigZoneStyles :: any).Perfect.color, ImageTransparency = 1, ZIndex = 2, Parent = lift })
	local tube = Kit.frame({ Name = "Tube", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(CX, 40 + TUBE_TOP), Size = UDim2.fromOffset(TUBE_W, TUBE_H), BackgroundColor3 = WHITE, ZIndex = 3, Parent = lift })
	Kit.round(tube)
	Kit.stroke(tube, 4.5)
	local tubeGradient = Kit.new("UIGradient", { Rotation = 90, Color = zoneSequence(zones), Parent = tube })
	local grain = Kit.tile("soil", 0, { Name = "Grain", TileSize = UDim2.fromOffset(60, 60), ImageTransparency = 0.6, ZIndex = 3, Parent = tube })
	Kit.round(grain)
	-- the right side in shade, the left lit: a rounded glass tube
	local shade = Kit.frame({ Name = "Shade", Size = UDim2.fromScale(1, 1), BackgroundColor3 = INK, ZIndex = 3, Parent = tube })
	Kit.round(shade)
	Kit.new("UIGradient", { Rotation = 0, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.6, 1), NumberSequenceKeypoint.new(1, 0.62) }), Parent = shade })
	-- strata: a faint line every tenth, a strong one at every zone edge
	for i = 1, 9 do
		Kit.frame({ Name = "Stratum", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, tOf(i / 10), 0), Size = UDim2.new(1, -12, 0, 2), BackgroundColor3 = INK, BackgroundTransparency = 0.86, ZIndex = 3, Parent = tube })
	end
	-- a strong line at every zone edge (made in start(), from the zones it is given)
	local edges: { Frame } = {}
	local shine = Kit.frame({ Name = "Shine", Position = UDim2.new(0, 9, 0, 22), Size = UDim2.new(0, 9, 1, -48), BackgroundColor3 = WHITE, BackgroundTransparency = 0.45, ZIndex = 4, Parent = tube })
	Kit.round(shine)
	local dot = Kit.frame({ Name = "Glint", Position = UDim2.fromOffset(8, 9), Size = UDim2.fromOffset(10, 8), BackgroundColor3 = WHITE, BackgroundTransparency = 0.2, ZIndex = 4, Parent = tube })
	Kit.round(dot)
	-- a shine that sweeps up the tube on a PERFECT strike
	local sweep = Kit.frame({ Name = "Sweep", Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, ZIndex = 4, Parent = tube })
	Kit.round(sweep)
	local sweepGradient = Kit.new("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 1), NumberSequenceKeypoint.new(0.5, 0.25), NumberSequenceKeypoint.new(0.6, 1), NumberSequenceKeypoint.new(1, 1) }),
		Offset = Vector2.new(0, 1),
		Parent = sweep,
	})
	-- grass growing out of the top, a flower among it; a sparkle marks the best zone
	local tufts = {}
	for i, spec in { { "decor_tuft2", -18, 34, -10 }, { "decor_tuft1", 0, 42, 0 }, { "decor_tuft3", 18, 34, 10 } } do
		local tuft = Kit.image(spec[1], { Name = "Tuft", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromOffset(CX + spec[2], 40 + TUBE_TOP + 12), Size = UDim2.fromOffset(spec[3], spec[3]), Rotation = spec[4], ZIndex = 5, Parent = lift })
		tufts[i] = { image = tuft, pop = Kit.new("UIScale", { Name = "Pop", Parent = tuft }), base = spec[4], phase = i * 1.3 }
	end
	local flower = Kit.image("decor_flower", { Name = "Flower", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromOffset(CX + 28, 40 + TUBE_TOP + 16), Size = UDim2.fromOffset(28, 28), ZIndex = 5, Parent = lift })
	local flowerPop = Kit.new("UIScale", { Name = "Pop", Parent = flower })
	local sparkle = Kit.image("decor_sparkle", { Name = "Sparkle", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(CX + TUBE_W / 2 + 4, 40 + TUBE_TOP + 22), Size = UDim2.fromOffset(26, 26), ImageTransparency = 1, ZIndex = 6, Parent = lift })

	-------------------------------------------------------------------- the marker (inside the lift, so it rises with the tube)
	local markerRow = Kit.frame({ Name = "Marker", Size = UDim2.fromOffset(W, 0), Position = UDim2.fromOffset(0, 40 + TUBE_TOP + TUBE_H), ZIndex = 7, Parent = lift })
	local pill = Kit.frame({ Name = "Pill", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(CX, 0), Size = UDim2.fromOffset(TUBE_W + 34, 22), BackgroundColor3 = WHITE, ZIndex = 8, Parent = markerRow })
	Kit.round(pill)
	Kit.stroke(pill, 3)
	local pillGradient = Kit.gradient(pill, WHITE, Color3.fromRGB(214, 214, 224))
	local pillPop = Kit.new("UIScale", { Name = "Pop", Parent = pill })
	-- the shovel lies level on the marker's left end, its blade pointing into the tube. Round 16: the
	-- player's own shovel (opts.shovel); the long shovels' renders lean 45 degrees (blade down left),
	-- so -135 turns the blade to point right
	local SHOVEL_TURN = -135
	-- 82 units: a long thin shovel lying level spans about 98 units (its render runs corner to corner)
	local shovel = Kit.image("shovel_FieldSpade", { Name = "Shovel", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(CX - TUBE_W / 2 - 52, 0), Size = UDim2.fromOffset(82, 82), Rotation = SHOVEL_TURN, ZIndex = 9, Parent = markerRow })
	local valueText = Kit.text({ Name = "Value", Text = "+1 m", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(CX + TUBE_W / 2 + 24, 0), Size = UDim2.fromOffset(W - CX - TUBE_W / 2 - 24, 36), TextSize = 32, Font = "Display", Stroke = 3, X = "left", ZIndex = 9, Parent = markerRow })
	local valuePop = Kit.new("UIScale", { Name = "Pop", Parent = valueText })

	-------------------------------------------------------------------- the mound, the words, effects
	local mound = Kit.image("decor_pile", { Name = "Mound", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromOffset(CX, MOUND_BOTTOM), Size = UDim2.fromOffset(124, 62), ZIndex = 6, Parent = shakeFrame })
	local moundPop = Kit.new("UIScale", { Name = "Pop", Parent = mound })
	local pebble = Kit.image("decor_rock2", { Name = "Pebble", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromOffset(CX + 58, MOUND_BOTTOM + 2), Size = UDim2.fromOffset(28, 28), ZIndex = 6, Parent = shakeFrame })
	local prompt = Kit.text({ Name = "Prompt", Text = "TAP TO DIG!", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(CX, WORD_Y), Size = UDim2.fromOffset(W, 42), TextSize = 34, Font = "Display", Stroke = 3.5, ZIndex = 10, Parent = root })
	local promptPop = Kit.new("UIScale", { Name = "Pop", Parent = prompt })
	local word = Kit.text({ Name = "Word", Text = "", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(CX, WORD_Y), Size = UDim2.fromOffset(W, 56), TextSize = 46, Font = "Display", Stroke = 4.5, ZIndex = 11, Parent = root })
	local wordPop = Kit.new("UIScale", { Name = "Pop", Parent = word })
	local floater = Kit.text({ Name = "Floater", Text = "", AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.fromOffset(W, 30), TextSize = 22, Font = "Display", Stroke = 3, X = "left", ZIndex = 12, Parent = root })
	local ring = Kit.frame({ Name = "Flash", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(30, 30), ZIndex = 8, Parent = root })
	Kit.round(ring)
	local ringStroke = Kit.stroke(ring, 4, WHITE, 1)
	local wordSparkles = {}
	for i, at in { Vector2.new(-112, -26), Vector2.new(116, -20), Vector2.new(-90, 22), Vector2.new(96, 24) } do
		wordSparkles[i] = Kit.image("decor_sparkle", { Name = "WordSparkle", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(CX + at.X, WORD_Y + at.Y), Size = UDim2.fromOffset(28, 28), ImageTransparency = 1, ZIndex = 12, Parent = root })
	end
	local fx = Kit.frame({ Name = "Fx", Size = UDim2.fromScale(1, 1), ZIndex = 20, Parent = root })

	-------------------------------------------------------------------- the snack chip (round 22)
	-- a round brick button like the HUD's MY ANIMALS, the snack's picture hopping on it, how many are left on a dark pill
	-- across its foot (round 22b: Max read the old "X3" badge as digging up three animals), two words under it
	local snackBox = Kit.frame({ Name = "Snack", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromOffset(-SNACK_GAP, SNACK_Y), Size = UDim2.fromOffset(SNACK_W, SNACK_H), Visible = false, ZIndex = 13, Parent = root })
	local snackPop = Kit.new("UIScale", { Name = "Pop", Parent = snackBox })
	local snackInner = Kit.frame({ Name = "Inner", Size = UDim2.fromScale(1, 1), ZIndex = 13, Parent = snackBox })
	local snackPulse = Kit.new("UIScale", { Name = "Pulse", Parent = snackInner })
	-- armed: a crisp ring in the luck colour pings out of the button (a soft glow read as nothing on the capture)
	local snackRing = Kit.frame({ Name = "Ring", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(SNACK_W / 2, 4 + SNACK_BUTTON / 2), Size = UDim2.fromOffset(SNACK_BUTTON, SNACK_BUTTON), Visible = false, ZIndex = 13, Parent = snackInner })
	Kit.round(snackRing)
	local snackRingStroke = Kit.stroke(snackRing, 4, Theme.Color.Luck, 0.3)
	local snackButton = Kit.button({ Name = "SnackButton", Swatch = "Purple", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(SNACK_W / 2, 4), Size = UDim2.fromOffset(SNACK_BUTTON, SNACK_BUTTON), Corner = SNACK_BUTTON / 2, Lip = 5, Studs = false, ZIndex = 14, Parent = snackInner })
	-- the picture stands on the face's floor (anchored at its feet) so it can hop and squash
	local PIC_FEET = SNACK_ICON / 2 - 2 -- from the face's centre
	local snackPic = Kit.image("snack_Carrot", { Name = "Snack", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0.5, PIC_FEET), Size = UDim2.fromOffset(SNACK_ICON, SNACK_ICON), ZIndex = 15, Parent = snackButton.face })
	local snackLeft = Kit.frame({ Name = "Left", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(SNACK_W / 2, 4 + SNACK_BUTTON - 2), Size = UDim2.fromOffset(72, 26), BackgroundColor3 = Theme.Ink, BackgroundTransparency = 0.08, ZIndex = 16, Parent = snackInner })
	Kit.round(snackLeft)
	Kit.stroke(snackLeft, 2, WHITE, 0.55)
	local snackLeftText = Kit.text({ Name = "Text", Text = "", Size = UDim2.fromScale(1, 1), TextSize = 18, Font = "Body", Stroke = 0, ZIndex = 17, Parent = snackLeft })
	local snackWord = Kit.text({ Name = "Word", Text = "USE SNACK", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(SNACK_W / 2, 96), Size = UDim2.fromOffset(SNACK_W, 26), TextSize = 19, Font = "Display", Stroke = 3, ZIndex = 14, Parent = snackInner })
	local snackLuck = Kit.text({ Name = "Luck", Text = "", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(SNACK_W / 2, 122), Size = UDim2.fromOffset(SNACK_W, 22), TextSize = 18, Font = "Body", Color = Theme.Color.Luck, Stroke = 2.5, ZIndex = 14, Parent = snackInner })
	-- round 22b: the armed snack rides the shovel on the marker; a copy flies between the chip and the shovel; its luck
	-- pops up from the shovel on the throw
	local snackRide = Kit.image("snack_Carrot", { Name = "SnackRide", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromOffset(RIDE_X, RIDE_BOTTOM), Size = UDim2.fromOffset(RIDE_SIZE, RIDE_SIZE), Visible = false, ZIndex = 10, Parent = markerRow })
	local snackFly = Kit.image("snack_Carrot", { Name = "SnackFly", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(SNACK_ICON, SNACK_ICON), Visible = false, ZIndex = 15, Parent = root })
	-- Body, not Display: Luckiest Guy is all caps and "X1.3" reads as a multiplier of animals (round 22b)
	local luckPop = Kit.text({ Name = "LuckPop", Text = "", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(190, 34), TextSize = 28, Font = "Body", Color = Theme.Color.Luck, Stroke = 3, Visible = false, ZIndex = 12, Parent = root })
	local luckPopScale = Kit.new("UIScale", { Name = "Pop", Parent = luckPop })

	-------------------------------------------------------------------- the soil wipe (optional, full screen)
	local cover: Frame? = nil
	if wipeGui then
		local c = Kit.frame({ Name = "SoilWipe", Position = UDim2.fromScale(0, 1.05), Size = UDim2.new(1, 0, 1, 40), BackgroundColor3 = WHITE, Visible = false, ZIndex = 1, Parent = wipeGui })
		Kit.gradient(c, Theme.Color.SoilTop, Theme.Color.BodyBottom)
		Kit.tile("soil", 0, { Name = "Soil", TileSize = UDim2.fromOffset(120, 120), ImageTransparency = 0.1, ZIndex = 1, Parent = c })
		Kit.tile("turf", 0, { Name = "Turf", TileSize = UDim2.fromOffset(150, 44), Position = UDim2.fromOffset(0, -30), Size = UDim2.new(1, 0, 0, 44), ZIndex = 2, Parent = c })
		cover = c
	end

	-------------------------------------------------------------------- state
	local press: () -> Result?
	local hide: () -> ()
	local layout: (Device.Profile, { GuiObject }?) -> ()
	local opts: Opts = { zones = {}, swing = 1, startDelay = 0 }
	local swing = 1
	local startDelay = 0
	local hAt: (number) -> number = function(t)
		return heightAt(swing, t)
	end
	local format: (number) -> string = defaultFormat
	local isCharging = false
	local startedAt = 0 -- Motion clock when the marker starts moving
	local heightNow = 0
	local intent = 0
	local inputConn: RBXScriptConnection? = nil
	local lastProfile: Device.Profile? = nil
	local lastAvoid: { GuiObject }? = nil
	local snack: Snack? = nil
	local wasArmed = false -- the armed state last drawn (a change while the bar charges flies the snack)
	local flyIntent = 0
	local rideLandedAt = -10 -- Motion clock: the ride's landing pop

	local function snackArmed(): boolean
		local sn = snack
		return sn ~= nil and sn.count > 0 and sn.armed == true
	end

	local function snackIcon(): string
		local sn = snack
		return if sn and sn.icon then sn.icon else "snack_Carrot"
	end

	-- where the riding snack's centre is, in root units (the marker row sits in the lift, the lift in the clip at -40)
	local function rideCentre(): Vector2
		local y = markerRow.Position.Y.Offset + lift.Position.Y.Offset - 40
		return Vector2.new(RIDE_X, y + RIDE_BOTTOM - RIDE_SIZE / 2)
	end

	-- the chip's picture centre, in root units (the chip hangs left of the root by its right middle)
	local function chipCentre(): Vector2
		return Vector2.new(-SNACK_GAP - SNACK_W / 2, SNACK_Y - SNACK_H / 2 + 4 + SNACK_BUTTON / 2 - 4)
	end

	-- round 22b: arming throws a copy of the snack, spinning, in an arc onto the shovel (where it rides); disarming
	-- throws it back. Reduced Motion: it just appears or goes.
	local function fly(toShovel: boolean)
		flyIntent += 1
		local mine = flyIntent
		snackRide.Visible = false
		Assets.Apply(snackFly, snackIcon())
		Assets.Apply(snackRide, snackIcon())
		if Motion.reduced() then
			snackFly.Visible = false
			snackRide.Visible = toShovel
			return
		end
		snackFly.Visible = true
		local DURATION = 0.42
		Motion.run(function(t)
			if flyIntent ~= mine then
				return true
			end
			local u = math.clamp(t / DURATION, 0, 1)
			local from, to = chipCentre(), rideCentre()
			if not toShovel then
				from, to = to, from
			end
			local e = Motion.ease(u, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
			local p = from:Lerp(to, e)
			snackFly.Position = UDim2.fromOffset(p.X, p.Y - 76 * 4 * u * (1 - u))
			local size = if toShovel then SNACK_ICON + (RIDE_SIZE - SNACK_ICON) * e else RIDE_SIZE + (SNACK_ICON - RIDE_SIZE) * e
			snackFly.Size = UDim2.fromOffset(size, size)
			snackFly.Rotation = (if toShovel then 360 else -360) * e
			if u >= 1 then
				snackFly.Visible = false
				if toShovel then
					snackRide.Visible = true
					rideLandedAt = Motion.now()
					Motion.burst(fx, to, { count = 5, spread = 24, up = 150, side = 110, size = 14, life = 0.4, puffs = 0, zIndex = 21 })
				end
				return true
			end
			return false
		end, snackFly)
	end

	-- the chip from its state: purple with snacks, green armed, grey with none left
	local function drawSnack()
		local sn = snack
		snackBox.Visible = sn ~= nil
		if not sn then
			snackRide.Visible = false
			return
		end
		local has = sn.count > 0
		local armed = snackArmed()
		Kit.setSwatch(snackButton, if armed then "Green" elseif has then "Purple" else "Grey")
		Assets.Apply(snackPic, snackIcon())
		snackPic.ImageColor3 = if has then WHITE else Color3.fromRGB(120, 120, 130)
		snackPic.ImageTransparency = if has then 0 else 0.35
		snackLeft.Visible = has
		local left = `{sn.count} LEFT`
		snackLeftText.Text = left
		snackLeft.Size = UDim2.fromOffset(math.ceil(Kit.textWidth(left, 18, "Body")) + 22, 26)
		snackWord.Text = if armed then "READY!" elseif has then "USE SNACK" else "NO SNACKS"
		snackWord.Position = UDim2.fromOffset(SNACK_W / 2, if has then 96 else 86) -- no count pill: closer to the button
		snackWord.TextColor3 = if armed then Theme.Color.Luck elseif has then WHITE else Color3.fromRGB(215, 215, 225)
		snackLuck.Text = if has and sn.luck then `{luckText(sn.luck)} LUCK` else ""
		snackLuck.Visible = snackLuck.Text ~= ""
		-- a change of the armed state while the bar charges throws the snack onto the shovel or back
		if armed ~= wasArmed then
			wasArmed = armed
			if isCharging then
				fly(armed)
			else
				snackRide.Visible = false
			end
		end
	end

	local function zoneAt(h: number): Zone
		return DigCharge.zoneAt(h, zones)
	end

	-- the head start of the zone under the marker, as text ("" where the zone gives nothing)
	local function labelOf(z: Zone): string
		return if z.headStart > 0 then format(z.headStart) else ""
	end

	local function placeMarker(h: number)
		heightNow = h
		markerRow.Position = UDim2.fromOffset(0, 40 + Y_BOTTOM - h * TRAVEL)
		local label = labelOf(zoneAt(h))
		valueText.Text = label
		valueText.Visible = label ~= ""
	end

	local function listen(on: boolean)
		if inputConn then
			inputConn:Disconnect()
			inputConn = nil
		end
		if on then
			inputConn = UserInputService.InputBegan:Connect(function(input, processed)
				if processed then
					return
				end
				local kind = input.UserInputType
				local key = input.KeyCode
				if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch or key == Enum.KeyCode.E or key == Enum.KeyCode.Space or key == Enum.KeyCode.ButtonX or key == Enum.KeyCode.ButtonR2 then
					press()
				end
			end)
		end
	end

	local function setTransparency(label: TextLabel, a: number)
		label.TextTransparency = a
		local s = label:FindFirstChildOfClass("UIStroke")
		if s then
			s.Transparency = a
		end
	end

	-------------------------------------------------------------------- start
	local function start(o: Opts)
		assert(o and o.zones and #o.zones > 0 and o.swing and o.startDelay, "DigCharge.start: pass zones, swing and startDelay from GameConfig.DigBar")
		opts = o
		zones = merge(o.zones)
		tubeGradient.Color = zoneSequence(zones)
		for _, edge in edges do
			edge:Destroy()
		end
		table.clear(edges)
		for i = 2, #zones do
			table.insert(edges, Kit.frame({ Name = "Edge_" .. zones[i].id, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, tOf(zones[i].from), 0), Size = UDim2.new(1, -2, 0, 4), BackgroundColor3 = INK, BackgroundTransparency = 0.12, ZIndex = 4, Parent = tube }))
		end
		swing = o.swing
		startDelay = o.startDelay
		local shared = o.heightAt
		hAt = if shared then shared else function(t: number): number
			return heightAt(swing, t)
		end
		format = o.format or defaultFormat
		intent += 1
		local mine = intent
		root.Visible = true
		if lastProfile then
			layout(lastProfile, lastAvoid)
		end
		prompt.Text = promptFor(opts.input or deviceInput())
		Assets.Apply(shovel, opts.shovel or "shovel_FieldSpade")
		shovel.Rotation = SHOVEL_TURN
		prompt.Visible = true
		word.Visible = false
		floater.Visible = false
		ringStroke.Transparency = 1
		pillGradient.Color = ColorSequence.new(WHITE, Color3.fromRGB(214, 214, 224))
		valueText.TextColor3 = WHITE
		pillPop.Scale, valuePop.Scale, wordPop.Scale = 1, 1, 1
		shakeFrame.Position = UDim2.new()
		sweepGradient.Offset = Vector2.new(0, 1)
		for _, sp in wordSparkles do
			sp.ImageTransparency = 1
		end
		placeMarker(0)
		isCharging = true
		snackBox.Position = UDim2.fromOffset(-SNACK_GAP, SNACK_Y)
		snackPop.Scale = 0
		-- an armed snack is already on the shovel when the bar comes up (no flight)
		flyIntent += 1
		snackFly.Visible = false
		luckPop.Visible = false
		wasArmed = snackArmed()
		drawSnack()
		Assets.Apply(snackRide, snackIcon())
		snackRide.Size = UDim2.fromOffset(RIDE_SIZE, RIDE_SIZE)
		snackRide.Visible = wasArmed
		local reduced = Motion.reduced()
		-- the entrance: the mound pops, the tube rises out of it, the grass pops, the prompt appears
		Motion.run(function(t)
			if intent ~= mine then
				return true
			end
			if reduced then
				moundPop.Scale, promptPop.Scale, flowerPop.Scale = 1, 1, 1
				lift.Position = UDim2.new()
				for _, tf in tufts do
					tf.pop.Scale = 1
				end
				markerRow.Visible = true
				snackPop.Scale = 1
				return true
			end
			moundPop.Scale = 0.35 + 0.65 * Motion.ease(t / 0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			-- round 22b: the chip drops in from above and bounces as the tube stands
			local drop = Motion.ease((t - 0.28) / 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			snackPop.Scale = if t < 0.28 then 0 else 0.6 + 0.4 * drop
			snackBox.Position = UDim2.fromOffset(-SNACK_GAP, SNACK_Y - 46 * (1 - drop))
			local rise = Motion.ease((t - 0.06) / M.digRise, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			lift.Position = UDim2.fromOffset(0, (TUBE_H + 70) * (1 - rise))
			for i, tf in tufts do
				tf.pop.Scale = Motion.ease((t - 0.22 - i * 0.04) / 0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			end
			flowerPop.Scale = Motion.ease((t - 0.34) / 0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			promptPop.Scale = Motion.ease((t - 0.26) / 0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			markerRow.Visible = t >= startDelay - 0.08
			return t >= 0.6
		end, root)
		if not reduced then
			Motion.burst(fx, Vector2.new(CX, MOUND_BOTTOM - 44), { count = 9, spread = 90, up = 360, side = 260, size = 26, life = 0.55, puffs = 2, zIndex = 21 })
		end
		-- the marker swings from the bottom once the tube stands
		startedAt = Motion.now() + startDelay
		Motion.run(function()
			if intent ~= mine or not isCharging then
				return true
			end
			local t = Motion.now() - startedAt
			if t < 0 then
				placeMarker(0)
				return false
			end
			local h = hAt(t)
			placeMarker(h)
			local nearTop = math.clamp((h - 0.72) / 0.22, 0, 1)
			topGlow.ImageTransparency = 1 - 0.55 * nearTop
			-- round 22b: the snack riding the shovel wiggles with it and pops when it lands
			if snackRide.Visible then
				local since = Motion.now() - rideLandedAt
				local bump = if since < 0.22 and not reduced then 0.4 * Motion.hump(since / 0.22) else 0
				snackRide.Size = UDim2.fromOffset(RIDE_SIZE * (1 + bump), RIDE_SIZE * (1 - 0.4 * bump))
				snackRide.Rotation = if reduced then 0 else 9 * math.sin(t * math.pi * 2 / 0.5 + 1.2)
			end
			if not reduced then
				shovel.Rotation = SHOVEL_TURN + 6 * math.sin(t * math.pi * 2 / 0.5)
				promptPop.Scale = if t > 0.1 then 1 + 0.05 * math.sin(t * math.pi * 2 / 1.1) else promptPop.Scale
			end
			local auto = opts.auto or 0
			if auto > 0 and t >= auto then
				press()
				return true
			end
			return false
		end, root)
		listen(true)
	end

	-------------------------------------------------------------------- press and the result
	local function showResult(r: Result)
		local mine = intent
		local z = r.zone
		local reduced = Motion.reduced()
		listen(false)
		Kit.sound("strike")
		pillGradient.Color = ColorSequence.new(z.color:Lerp(WHITE, 0.35), z.color)
		valueText.TextColor3 = z.color:Lerp(WHITE, 0.25)
		prompt.Visible = false
		word.Text = z.word
		word.TextColor3 = z.color
		word.Visible = true
		-- the head start floats up; a zone that gives nothing floats nothing (Max: BAD gives nothing)
		floater.Text = if r.text == "" then "" elseif opts.caption then `{r.text} {opts.caption}` else r.text
		floater.TextColor3 = z.color:Lerp(WHITE, 0.2)
		floater.Visible = r.text ~= ""
		local markerY = Y_BOTTOM - r.height * TRAVEL + lift.Position.Y.Offset
		ring.Position = UDim2.fromOffset(CX, markerY)
		topGlow.ImageTransparency = if z.id == zones[#zones].id then 0.35 else 1
		local best = z.id == zones[#zones].id
		local worst = z.id == zones[1].id
		if best then
			Kit.sound("perfect")
		end
		if reduced then
			wordPop.Scale = 1
			floater.Position = UDim2.fromOffset(CX + TUBE_W / 2 + 24, markerY - 34)
			setTransparency(floater, 0)
			return
		end
		if best then
			Motion.burst(fx, Vector2.new(CX, MOUND_BOTTOM - 44), { count = 18, spread = 110, up = 520, side = 320, size = 30, life = 0.75, puffs = 2, zIndex = 21, images = GEMS })
		elseif not worst then
			Motion.burst(fx, Vector2.new(CX, MOUND_BOTTOM - 44), { count = if z.id == "Great" then 9 else 6, spread = 80, up = 380, side = 240, size = 24, life = 0.55, puffs = 1, zIndex = 21 })
		end
		local SHAKE = { 8, -8, 5, -5, 2, 0 }
		Motion.run(function(t)
			if intent ~= mine then
				return true
			end
			-- the marker pops; a ring flashes out of it
			pillPop.Scale = 1 + 0.35 * (1 - Motion.ease(t / 0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
			valuePop.Scale = 1 + 0.3 * (1 - Motion.ease(t / 0.26, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
			local f = math.clamp(t / 0.36, 0, 1)
			local size = 40 + 150 * Motion.ease(f, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			ring.Size = UDim2.fromOffset(size, size)
			ringStroke.Transparency = f
			ringStroke.Color = z.color:Lerp(WHITE, 0.5)
			-- the word pops in; BAD shakes instead of bouncing
			if worst then
				wordPop.Scale = Motion.ease(t / 0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				local step = math.floor(t / 0.04) + 1
				local dx = if step <= #SHAKE then SHAKE[step] else 0
				word.Position = UDim2.fromOffset(CX + dx, WORD_Y)
				shakeFrame.Position = UDim2.fromOffset(dx * 0.5, 0)
			else
				wordPop.Scale = Motion.ease(t / 0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out) * (if best then 1.08 else 1)
				word.Rotation = -8 * (1 - Motion.ease(t / 0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
			end
			-- the bonus floats up beside the marker and fades
			local up = Motion.ease(t / 0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			floater.Position = UDim2.fromOffset(CX + TUBE_W / 2 + 24, markerY - 30 - 46 * up)
			setTransparency(floater, math.clamp((t - 0.55) / 0.35, 0, 1))
			-- PERFECT: a shine sweeps up the tube and sparkles round the word
			if best then
				local s = math.clamp((t - 0.05) / 0.45, 0, 1)
				sweepGradient.Offset = Vector2.new(0, 1 - 2 * Motion.ease(s, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut))
				for i, sp in wordSparkles do
					local u = ((t + i * 0.13) % 0.7) / 0.5
					if u < 1 and t > 0.1 then
						local b = Motion.hump(u)
						sp.ImageTransparency = 1 - b
						sp.Size = UDim2.fromOffset(10 + 26 * b, 10 + 26 * b)
						sp.Rotation = u * 90
					else
						sp.ImageTransparency = 1
					end
				end
			end
			return t >= 1.2
		end, root)
	end

	-- round 22: on the press the chip goes. Round 22b: an armed snack, riding the shovel, bursts into bits as it is
	-- thrown and its luck pops up from the shovel ("x1.3 LUCK!"); the chip shrinks away
	local function snackExit()
		flyIntent += 1
		snackFly.Visible = false
		if not snackBox.Visible then
			return
		end
		local mine = intent
		local armed = snackArmed()
		local reduced = Motion.reduced()
		local at = rideCentre()
		if armed then
			snackRide.Visible = false
			Motion.burst(fx, at, { count = 8, spread = 36, up = 330, side = 240, size = 24, life = 0.62, puffs = 0, zIndex = 21, images = { snackIcon() } })
			local sn = snack
			luckPop.Text = `{luckText(if sn and sn.luck then sn.luck else 1)} LUCK!`
			luckPop.Position = UDim2.fromOffset(at.X, at.Y - 30)
			luckPopScale.Scale = if reduced then 1 else 0.5
			setTransparency(luckPop, 0)
			luckPop.Visible = true
		end
		if reduced then
			snackPop.Scale = 0
			snackBox.Visible = false
		end
		Motion.run(function(t)
			if intent ~= mine then
				luckPop.Visible = false
				return true
			end
			if not reduced then
				snackPop.Scale = 1 - Motion.ease(t / 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
				if t >= 0.2 then
					snackBox.Visible = false -- gone until the next start()
				end
			end
			if not armed then
				return t >= 0.2
			end
			if not reduced then
				luckPopScale.Scale = 0.5 + 0.5 * Motion.ease(t / 0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				luckPop.Position = UDim2.fromOffset(at.X, at.Y - 30 - 50 * Motion.ease(t / 0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
			end
			-- gone by 0.7 s: the bar starts sinking at Theme.Motion.digHold (0.75)
			setTransparency(luckPop, math.clamp((t - 0.45) / 0.25, 0, 1))
			if t >= 0.7 then
				luckPop.Visible = false
				return true
			end
			return false
		end, root)
	end

	press = function(): Result?
		if not isCharging then
			return nil
		end
		local t = Motion.now() - startedAt
		if t < 0 then
			return nil -- the tube is still rising: too early to count
		end
		isCharging = false
		local h = hAt(t)
		placeMarker(h)
		local zone = zoneAt(h)
		-- the zone's head start (what the server will give, if it agrees with the press time)
		local result: Result = { zone = zone, height = h, value = zone.headStart, text = labelOf(zone), t = t }
		showResult(result)
		snackExit()
		pressed:Fire(result)
		-- the result stays up, then the bar sinks back into its mound
		local mine = intent
		local hold = opts.hold or M.digHold
		Motion.run(function(tt)
			if intent ~= mine then
				return true
			end
			if tt >= hold then
				hide()
				return true
			end
			return false
		end, root)
		return result
	end

	-------------------------------------------------------------------- hide
	hide = function()
		intent += 1
		local mine = intent
		isCharging = false
		listen(false)
		flyIntent += 1
		snackFly.Visible = false
		if Motion.reduced() or not root.Visible then
			root.Visible = false
			finished:Fire()
			return
		end
		local y0 = lift.Position.Y.Offset
		Motion.run(function(t)
			if intent ~= mine then
				return true
			end
			local a = math.clamp(t / 0.22, 0, 1)
			local e = Motion.ease(a, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			lift.Position = UDim2.fromOffset(0, y0 + (TUBE_H + 70 - y0) * e)
			moundPop.Scale = 1 - 0.7 * Motion.ease((t - 0.12) / 0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			word.Position = UDim2.fromOffset(CX, WORD_Y - 30 * e)
			setTransparency(word, e)
			setTransparency(prompt, e)
			if t >= 0.27 then
				root.Visible = false
				setTransparency(word, 0)
				setTransparency(prompt, 0)
				word.Position = UDim2.fromOffset(CX, WORD_Y)
				finished:Fire()
				return true
			end
			return false
		end, root)
	end

	-------------------------------------------------------------------- the wipe
	local function wipe(midpoint: (() -> ())?)
		local c = cover
		if not c then
			if midpoint then
				midpoint()
			end
			return
		end
		local cv = c :: Frame
		cv.Visible = true
		if Motion.reduced() then
			-- a quick dip instead of a sweep
			cv.Position = UDim2.new()
			if midpoint then
				midpoint()
			end
			cv.Visible = false
			return
		end
		local called = false
		Motion.run(function(t)
			if t < 0.22 then
				cv.Position = UDim2.new(0, 0, 1.05 - 1.05 * Motion.ease(t / 0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), 0)
			elseif t < 0.3 then
				cv.Position = UDim2.new()
				if not called then
					called = true
					if midpoint then
						midpoint()
					end
				end
			else
				local e = Motion.ease((t - 0.3) / 0.26, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
				cv.Position = UDim2.new(0, 0, -1.15 * e, -40 * e)
				if t >= 0.56 then
					cv.Visible = false
					cv.Position = UDim2.fromScale(0, 1.05)
					return true
				end
			end
			return false
		end, cv)
	end

	-------------------------------------------------------------------- idle: the grass sways, the best zone twinkles
	Motion.idle(root, function(t)
		-- round 22b: the snack hops on its button while it waits to be used (like the DIG button's spade)
		local waiting = snack
		if snackBox.Visible and waiting and waiting.count > 0 and not snackArmed() and not Motion.reduced() then
			local hopY, squash, tilt = snackHop(t % SNACK_HOP.period)
			snackPic.Position = UDim2.new(0.5, 0, 0.5, PIC_FEET + hopY)
			snackPic.Size = UDim2.fromOffset(SNACK_ICON * (1 + squash), SNACK_ICON * (1 - squash))
			snackPic.Rotation = tilt
		else
			snackPic.Position = UDim2.new(0.5, 0, 0.5, PIC_FEET)
			snackPic.Size = UDim2.fromOffset(SNACK_ICON, SNACK_ICON)
			snackPic.Rotation = 0
		end
		-- round 22: an armed snack breathes and a ring pings out of it every 1.1 s (a still ring with Reduced Motion)
		if snackBox.Visible and snackArmed() then
			snackRing.Visible = true
			if Motion.reduced() then
				snackRing.Size = UDim2.fromOffset(SNACK_BUTTON + 14, SNACK_BUTTON + 14)
				snackRingStroke.Transparency = 0.3
				snackPulse.Scale = 1
			else
				local u = (t % 1.1) / 1.1
				local grow = SNACK_BUTTON + 4 + 30 * Motion.ease(u, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				snackRing.Size = UDim2.fromOffset(grow, grow)
				snackRingStroke.Transparency = 0.15 + 0.85 * u
				snackPulse.Scale = 1 + 0.04 * math.sin(t * math.pi * 2 / 1.1)
			end
		else
			snackRing.Visible = false
			snackPulse.Scale = 1
		end
		if Motion.reduced() then
			sparkle.ImageTransparency = 1
			return
		end
		for _, tf in tufts do
			tf.image.Rotation = tf.base + 5 * math.sin(t * math.pi * 2 / 2.2 + tf.phase)
		end
		flower.Rotation = 4 * math.sin(t * math.pi * 2 / 2.9)
		local u = (t % 1.4) / 0.6
		if u < 1 then
			local b = Motion.hump(u)
			sparkle.ImageTransparency = 1 - b
			sparkle.Size = UDim2.fromOffset(8 + 22 * b, 8 + 22 * b)
			sparkle.Rotation = u * 90
		else
			sparkle.ImageTransparency = 1
		end
	end)

	-------------------------------------------------------------------- layout
	-- Right of the screen's middle (the camera puts the digger left of it), as high as the screen
	-- allows, and clear of `avoid` (the DIG button) by 12 px.
	layout = function(p: Device.Profile, avoid: { GuiObject }?)
		lastProfile, lastAvoid = p, avoid
		local area = gui.AbsoluteSize
		local top = p.insetTop or 0
		local room = area.Y - top
		local u = math.min(p.hud, (room - 16) / H)
		fit.Scale = u
		local half = W * u / 2
		local cx = area.X * (if p.kind == "phone" then 0.55 else 0.6)
		local maxRight = area.X - 8
		for _, g in avoid or {} do
			if g.Visible and g.AbsoluteSize.X > 0 then
				maxRight = math.min(maxRight, g.AbsolutePosition.X - 12)
			end
		end
		-- round 22: room for the snack chip on the left
		local leftRoom = if snack ~= nil then (SNACK_GAP + SNACK_W) * u else 0
		cx = math.max(math.min(cx, maxRight - half), half + leftRoom + 8)
		root.Position = UDim2.fromOffset(cx, top + room / 2)
	end

	snackButton.button.Activated:Connect(function()
		local sn = snack
		if isCharging and sn and sn.count > 0 then
			snackPressed:Fire()
		end
	end)

	local function setSnack(sn: Snack?)
		snack = sn
		drawSnack()
		if lastProfile then
			layout(lastProfile, lastAvoid)
		end
	end

	return {
		root = root,
		start = start,
		press = function()
			return press()
		end,
		hide = hide,
		wipe = wipe,
		layout = layout,
		bindButton = function(button: GuiButton)
			button.Activated:Connect(function()
				if isCharging then
					press()
				end
			end)
		end,
		charging = function()
			return isCharging
		end,
		pressed = pressed,
		finished = finished,
		heightAt = function(t: number)
			return hAt(t)
		end,
		timeFor = function(h: number)
			return timeFor(swing, h)
		end,
		setSnack = setSnack,
		snackPressed = snackPressed,
	}
end

return DigCharge
