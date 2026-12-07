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
-- Round 22c (Max: "make a bar for the snacks somewhere that fits. And ofcourse if u only have carrots theres only carrots
-- in the bar. Then put some rainbow 100x luck also in their with an option to buy with robux and if u have some rainbow
-- 100x luck snack u dont have to pay robux"; his toss reference has a "100x LUCK / TAP TO USE 1 / 2 LEFT" card at the
-- throw): the chip became a snack bar, a tray of round slots where the chip was. setSnacks({ snacks, armed, rainbow })
-- replaces setSnack: only owned snacks show (strongest first, three at most), and the Robux snack on top with a turning
-- rainbow ring and its "x100"; with none left it shows Roblox's price and a tap fires buyPressed (the game shows the
-- purchase, with the luck before and after and ODDS, before Roblox's prompt). snackPressed fires the tapped id (the
-- armed one again: disarm). The Robux snack bursts bigger, in rainbow gems, and its luck pops in its rainbow.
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
	-- round 30 (Max: "improve the tutorial"): the guided first throw. The prompt says when to press ("TAP AT THE
	-- TOP!"), and a gold ring pings round the marker each time it passes the top going up. forgive: a press in the
	-- weakest zone does not count (no `pressed`); the prompt says NOT YET! and the bar keeps swinging. The auto press
	-- is never forgiven. GUI only: the server never hears of a forgiven press.
	coach: { forgive: boolean? }?,
}
export type Result = { zone: Zone, height: number, value: number, text: string, t: number } -- t: seconds the marker had moved
-- round 22c: the snack bar's data. Only snacks the player owns (count > 0), and the Robux snack
export type SnackSlot = {
	id: string, -- GameConfig.Snacks id ("Carrot")
	icon: string, -- "snack_Carrot"
	count: number, -- how many are left
	luck: number, -- GameConfig.Snacks[id].luck
}
export type RainbowSnack = {
	id: string, -- the Robux rainbow snack: "RainbowCake" (Max's pick; never "Rainbow": that is the mutation's and its
	-- sky event's id)
	icon: string, -- "snack_RainbowCake"
	count: number, -- owned; 0 shows its Robux price
	luck: number, -- 100
	price: number?, -- Roblox's price at runtime (GetProductInfoAsync); nil: the pill says BUY
	restricted: boolean?, -- PolicyService (paid random items): no Robux path, so the slot shows only while owned
	maxBar: boolean?, -- round 22c (Max: "max digging on the digging bar"): armed, the bar fills to the top by itself
}
export type SnackBar = { snacks: { SnackSlot }, armed: string?, rainbow: RainbowSnack? }
export type DigCharge = {
	root: Frame,
	start: (Opts?) -> (),
	press: () -> Result?,
	hide: () -> (),
	cancel: () -> (), -- round 22c: sink the bar without `finished` (the game drops the throw), as BUY does
	wipe: ((() -> ())?) -> (),
	layout: (Device.Profile, { GuiObject }?) -> (),
	bindButton: (GuiButton) -> (),
	charging: () -> boolean,
	pressed: BindableEvent, -- (Result) on the press: the game tells the server
	finished: BindableEvent, -- the bar has sunk: the dig starts
	heightAt: (number) -> number, -- marker height (0 to 1) t seconds after it starts moving
	timeFor: (number) -> number, -- the first time it reaches a height
	elapsed: () -> number?, -- round 30: seconds since the marker started moving (negative while the tube rises), nil when not charging
	setSnacks: (SnackBar?) -> (), -- round 22c: the snack bar's state (nil hides it)
	snackPressed: BindableEvent, -- Fire(id): an owned snack tapped while the bar charges (the armed one: disarm it)
	buyPressed: BindableEvent, -- Fire(id): the Robux snack tapped with none left (not restricted). The bar has already
	-- sunk like a cancel (no auto press, no `finished`): the game drops the throw (Dive.Surface) and shows the purchase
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
local SNACK_W = 124 -- the bar's footprint (its words are wider than the tray)
local SNACK_GAP = 10 -- from the root's left edge
local SNACK_Y = 190 -- its centre (the root's middle)
local SNACK_ICON = 56 -- a flying snack's size as it leaves a slot
-- round 22c: the snack bar's slots. 64-unit round buttons 12 apart (8 px between taps on the Galaxy A16), four at
-- most (the Robux snack and the three strongest owned), so the column fits a phone's height beside the stick
local SLOT, SLOT_PIC, SLOT_GAP, SLOTS_MAX = 64, 48, 12, 4
local TRAY_W, TRAY_PAD = SLOT + 20, 10
local MAX_CLIMB = 0.45 -- round 22c: seconds the marker takes to climb to the top when the max-digging snack is armed
local STICK_CLEAR = 160 -- px from the left on phones: Roblox's thumbstick area (about 150) and 8 px more for taps
local RAINBOW_ROOM = 10 -- extra room under the Robux slot for its price pill
local RAINBOW = Theme.Rainbow -- round 22c: one rainbow for the game
local ROBUX = utf8.char(0xE002)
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
	return Kit.luckText(luck) -- round 22c: one rule (whole numbers with commas from x100)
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

local function promptFor(input: string, coach: boolean?): string
	if coach then
		-- round 30: when to press, not only what (on desktop E, the key the guide's line names)
		if input == "mouse" then
			return "PRESS E AT THE TOP!"
		elseif input == "gamepad" then
			return "PRESS X AT THE TOP!"
		end
		return "TAP AT THE TOP!"
	end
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
	local buyPressed = Instance.new("BindableEvent")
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
	-- round 30: the coach's ping, a gold ring with ink edges that grows out of the marker as it passes the top
	local pingInk = Kit.frame({ Name = "PingInk", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(CX, 0), Size = UDim2.fromOffset(TUBE_W + 34, 22), Visible = false, ZIndex = 7, Parent = markerRow })
	local pingGold = Kit.frame({ Name = "Ping", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(CX, 0), Size = UDim2.fromOffset(TUBE_W + 37, 25), Visible = false, ZIndex = 7, Parent = markerRow })
	Kit.round(pingInk)
	Kit.round(pingGold)
	local pingInkStroke = Kit.stroke(pingInk, 6, INK)
	local pingGoldStroke = Kit.stroke(pingGold, 3, Theme.Color.Guide)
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

	-------------------------------------------------------------------- the snack bar (round 22c)
	-- Round 22 drew one snack chip; 22b made it move; 22c (Max: "make a bar for the snacks somewhere that fits ... if u
	-- only have carrots theres only carrots in the bar. Then put some rainbow 100x luck also in their with an option to
	-- buy with robux"): a column of round snack buttons in a dug-out tray where the chip was, left of the tube. The Robux
	-- snack on top (a turning rainbow ring, "x100", its price while you have none), then the snacks you own, strongest
	-- first. A tap arms that one: it flies onto the shovel. Two words under the tray say what is armed.
	local snackBox = Kit.frame({ Name = "Snacks", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromOffset(-SNACK_GAP, SNACK_Y), Size = UDim2.fromOffset(SNACK_W, 200), Visible = false, ZIndex = 13, Parent = root })
	local snackPop = Kit.new("UIScale", { Name = "Pop", Parent = snackBox })
	local snackInner = Kit.frame({ Name = "Inner", Size = UDim2.fromScale(1, 1), ZIndex = 13, Parent = snackBox })
	local tray = Kit.frame({ Name = "Tray", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(SNACK_W / 2, 0), Size = UDim2.fromOffset(TRAY_W, 100), BackgroundColor3 = Theme.Color.Trench, BackgroundTransparency = 0.12, ZIndex = 13, Parent = snackInner })
	Kit.corner(tray, 24)
	Kit.stroke(tray, 3)
	local trayRim = Kit.frame({ Name = "Rim", Position = UDim2.fromOffset(3, 3), Size = UDim2.new(1, -6, 1, -6), ZIndex = 13, Parent = tray })
	Kit.corner(trayRim, 21)
	Kit.stroke(trayRim, 2, WHITE, 0.82)
	-- the armed slot's ring: one ring, placed on the armed slot
	local snackRing = Kit.frame({ Name = "Ring", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(SLOT, SLOT), Visible = false, ZIndex = 14, Parent = snackInner })
	Kit.round(snackRing)
	local snackRingStroke = Kit.stroke(snackRing, 4, Theme.Color.Luck, 0.3)
	local snackWord = Kit.text({ Name = "Word", Text = "", AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(SNACK_W, 26), TextSize = 19, Font = "Display", Stroke = 3, ZIndex = 14, Parent = snackInner })
	local snackLuck = Kit.text({ Name = "Luck", Text = "", AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(SNACK_W, 22), TextSize = 18, Font = "Body", Color = Theme.Color.Luck, Stroke = 2.5, ZIndex = 14, Parent = snackInner })
	-- the Robux snack's words are in its rainbow
	local wordRainbow = Kit.new("UIGradient", { Name = "Rainbow", Color = RAINBOW, Enabled = false, Parent = snackWord })
	local luckRainbow = Kit.new("UIGradient", { Name = "Rainbow", Color = RAINBOW, Enabled = false, Parent = snackLuck })
	-- round 22b: the armed snack rides the shovel on the marker; a copy flies between its slot and the shovel; its luck
	-- pops up from the shovel on the throw
	local snackRide = Kit.image("snack_Carrot", { Name = "SnackRide", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromOffset(RIDE_X, RIDE_BOTTOM), Size = UDim2.fromOffset(RIDE_SIZE, RIDE_SIZE), Visible = false, ZIndex = 10, Parent = markerRow })
	local snackFly = Kit.image("snack_Carrot", { Name = "SnackFly", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(SNACK_ICON, SNACK_ICON), Visible = false, ZIndex = 15, Parent = root })
	-- Body, not Display: Luckiest Guy is all caps and "X1.3" reads as a multiplier of animals (round 22b)
	local luckPop = Kit.text({ Name = "LuckPop", Text = "", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(220, 40), TextSize = 28, Font = "Body", Color = Theme.Color.Luck, Stroke = 3, Visible = false, ZIndex = 22, Parent = root }) -- over the burst (Fx, 20)
	local luckPopScale = Kit.new("UIScale", { Name = "Pop", Parent = luckPop })
	local luckPopRainbow = Kit.new("UIGradient", { Name = "Rainbow", Color = RAINBOW, Enabled = false, Parent = luckPop })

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
	local press: (boolean?) -> Result?
	local hide: (boolean?) -> ()
	-- round 30: the coach
	local COACH_TOP = 0.97 -- the ping's height (the guide's hand touches DIG as the marker passes it: Theme.Motion.guide.contactH)
	local PING_TIME, PING_OUT = 0.30, 12
	local pingAt = -math.huge -- Motion clock: the last ping
	local lastH = 0
	local notYetIntent = 0
	local coachWords = "" -- the prompt's words for this throw, put back after NOT YET! (a second early tap must not keep NOT YET!)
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
	-- round 22c: the snack bar's state
	type SlotUi = { id: string, order: number, rainbow: boolean, y: number, button: any, pic: ImageLabel, count: Frame, countText: TextLabel, price: Frame?, priceText: TextLabel?, ringGradient: UIGradient? }
	local bar: SnackBar? = nil
	local slotList: { SlotUi } = {} -- top to bottom
	local slotById: { [string]: SlotUi } = {}
	local slotKey = "" -- the ids (and whether the Robux snack is owned) the slots were built for
	local blockH = 200
	local wasArmed: string? = nil -- the armed id last drawn (a change while the bar charges flies a snack)
	local maxLevel = 0 -- round 22c: 0..1, how far the max-digging snack has pulled the marker to the top
	local maxLocked = false -- the marker has reached the top (its shine has swept)
	local wasArmedIcon = "snack_Carrot"
	local flyIntent = 0
	local rideLandedAt = -10 -- Motion clock: the ride's landing pop

	-- the slots to show: the Robux snack (unless restricted with none), then the strongest owned snacks
	local function shownSlots(b: SnackBar): { { id: string, icon: string, count: number, luck: number, rainbow: boolean } }
		local out = {}
		local r = b.rainbow
		if r and (r.count > 0 or not r.restricted) then
			table.insert(out, { id = r.id, icon = r.icon, count = r.count, luck = r.luck, rainbow = true })
		end
		local owned = {}
		for _, sn in b.snacks do
			if sn.count > 0 then
				table.insert(owned, sn)
			end
		end
		table.sort(owned, function(x, y)
			return x.luck > y.luck
		end)
		for _, sn in owned do
			if #out >= SLOTS_MAX then
				break
			end
			table.insert(out, { id = sn.id, icon = sn.icon, count = sn.count, luck = sn.luck, rainbow = false })
		end
		return out
	end

	local function armedEntry(): any
		local b = bar
		if not b or not b.armed then
			return nil
		end
		if b.rainbow and b.rainbow.id == b.armed and b.rainbow.count > 0 then
			return b.rainbow
		end
		for _, sn in b.snacks do
			if sn.id == b.armed and sn.count > 0 then
				return sn
			end
		end
		return nil
	end

	local function armedIcon(): string
		local e = armedEntry()
		return if e then e.icon else "snack_Carrot"
	end

	-- round 22c (Max: "another rainbow snack that gives 100x luck and max digging on the digging bar"; the master chat
	-- reads max digging as a PERFECT without the timing, which the game-code chat is confirming): while the rainbow
	-- snack with maxBar is armed, the marker climbs to the top by itself and stays; every press is the best zone
	local function maxArmed(): boolean
		local b, e = bar, armedEntry()
		return e ~= nil and b ~= nil and b.rainbow ~= nil and e.id == b.rainbow.id and b.rainbow.maxBar == true
	end

	-- where the riding snack's centre is, in root units (the marker row sits in the lift, the lift in the clip at -40)
	local function rideCentre(): Vector2
		local y = markerRow.Position.Y.Offset + lift.Position.Y.Offset - 40
		return Vector2.new(RIDE_X, y + RIDE_BOTTOM - RIDE_SIZE / 2)
	end

	-- a slot's centre, in root units (the bar hangs left of the root by its right middle)
	local function slotCentre(id: string?): Vector2
		local slot = if id then slotById[id] else nil
		local y = if slot then slot.y else blockH / 2
		return Vector2.new(-SNACK_GAP - SNACK_W / 2, SNACK_Y - blockH / 2 + y)
	end

	-- round 22b/c: arming throws a copy of the snack, spinning, in an arc from its slot onto the shovel (where it rides);
	-- disarming throws it back. Reduced Motion: it just appears or goes.
	local function fly(toShovel: boolean, id: string, icon: string)
		flyIntent += 1
		local mine = flyIntent
		snackRide.Visible = false
		Assets.Apply(snackFly, icon)
		Assets.Apply(snackRide, icon)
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
			local from, to = slotCentre(id), rideCentre()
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

	local function clearSlots()
		for _, slot in slotList do
			slot.button.button:Destroy()
			if slot.price then
				slot.price:Destroy()
			end
			local ring = snackInner:FindFirstChild("RainbowRing_" .. slot.id)
			if ring then
				ring:Destroy()
			end
			local tag = snackInner:FindFirstChild("Tag_" .. slot.id)
			if tag then
				tag:Destroy()
			end
		end
		table.clear(slotList)
		table.clear(slotById)
	end

	-- builds the slots for this list (only when the ids change: a new count or the armed one just repaints)
	local function buildSlots(list: { any })
		clearSlots()
		local y = TRAY_PAD
		for i, entry in list do
			local cy = y + SLOT / 2
			local b = Kit.button({ Name = "Slot_" .. entry.id, Swatch = "Purple", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(SNACK_W / 2, cy), Size = UDim2.fromOffset(SLOT, SLOT), Corner = SLOT / 2, Lip = 5, Studs = false, ZIndex = 15, Parent = snackInner })
			local pic = Kit.image(entry.icon, { Name = "Snack", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0.5, SLOT_PIC / 2 - 2), Size = UDim2.fromOffset(SLOT_PIC, SLOT_PIC), ZIndex = 16, Parent = b.face })
			-- how many are left: a plain number on a dark tag at the slot's foot (no "x": round 22b)
			local count = Kit.frame({ Name = "Count", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, 8, 1, 6), Size = UDim2.fromOffset(30, 24), BackgroundColor3 = Theme.Ink, BackgroundTransparency = 0.05, ZIndex = 20, Parent = b.visual })
			Kit.round(count)
			Kit.stroke(count, 2, WHITE, 0.55)
			local countText = Kit.text({ Name = "Text", Text = "", Size = UDim2.fromScale(1, 1), TextSize = 18, Font = "Body", Stroke = 0, ZIndex = 21, Parent = count })
			local slot: SlotUi = { id = entry.id, order = i, rainbow = entry.rainbow, y = cy, button = b, pic = pic, count = count, countText = countText }
			if entry.rainbow then
				-- a turning rainbow ring round it, its "x100" on a rainbow tag, its price under it while you have none
				local ring = Kit.frame({ Name = "RainbowRing_" .. entry.id, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(SNACK_W / 2, cy), Size = UDim2.fromOffset(SLOT + 12, SLOT + 12), ZIndex = 14, Parent = snackInner })
				Kit.round(ring)
				local ringStroke = Kit.stroke(ring, 5, WHITE, 0)
				slot.ringGradient = Kit.new("UIGradient", { Color = RAINBOW, Parent = ringStroke })
				local tagText = `x{math.floor(entry.luck + 0.5)}`
				local tagW = math.ceil(Kit.textWidth(tagText, 18, "Body")) + 18
				local tag = Kit.frame({ Name = "Tag_" .. entry.id, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(SNACK_W / 2 + 30, cy - 30), Size = UDim2.fromOffset(tagW, 26), Rotation = 10, BackgroundColor3 = WHITE, ZIndex = 22, Parent = snackInner })
				Kit.corner(tag, 8)
				Kit.stroke(tag, 2.5)
				Kit.new("UIGradient", { Color = RAINBOW, Parent = tag })
				Kit.text({ Name = "Text", Text = tagText, Size = UDim2.fromScale(1, 1), TextSize = 18, Font = "Body", Stroke = 2, ZIndex = 23, Parent = tag })
				local price = Kit.frame({ Name = "Price_" .. entry.id, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(SNACK_W / 2, cy + SLOT / 2 + 2), Size = UDim2.fromOffset(70, 26), BackgroundColor3 = WHITE, Visible = false, ZIndex = 22, Parent = snackInner })
				Kit.round(price)
				Kit.stroke(price, 2.5)
				Kit.gradient(price, Theme.Swatch.Green.top, Theme.Swatch.Green.bottom)
				slot.price = price
				slot.priceText = Kit.text({ Name = "Text", Text = "", Size = UDim2.fromScale(1, 1), TextSize = 18, Font = "Body", Stroke = 2, ZIndex = 23, Parent = price })
				y += RAINBOW_ROOM
			end
			local id = entry.id
			b.button.Activated:Connect(function()
				local now = bar
				if not now or not isCharging then
					return
				end
				local r = now.rainbow
				if r and r.id == id and r.count <= 0 then
					if not r.restricted then
						-- the game-code chat: the server strikes by itself after DigBar.timeoutSeconds, and a purchase
						-- prompt cannot pause that, so BUY drops this throw: the bar sinks like a cancel (no auto press,
						-- no `finished`), the game sends Dive.Surface and opens the purchase
						hide(true)
						buyPressed:Fire(id)
					end
					return
				end
				snackPressed:Fire(id)
			end)
			table.insert(slotList, slot)
			slotById[entry.id] = slot
			y += SLOT + SLOT_GAP
		end
		local trayH = y - SLOT_GAP + TRAY_PAD
		tray.Size = UDim2.fromOffset(TRAY_W, trayH)
		snackWord.Position = UDim2.fromOffset(SNACK_W / 2, trayH + 8)
		snackLuck.Position = UDim2.fromOffset(SNACK_W / 2, trayH + 34)
		blockH = trayH + 58
		snackBox.Size = UDim2.fromOffset(SNACK_W, blockH)
	end

	-- the bar from its state: purple slots, the armed one green with a ring, the words under the tray
	local function drawSnack()
		local b = bar
		snackBox.Visible = b ~= nil
		if not b then
			snackRide.Visible = false
			wasArmed = nil
			return
		end
		local list = shownSlots(b)
		local key = ""
		for _, e in list do
			key ..= e.id .. (if e.rainbow and e.count > 0 then "+" else "") .. ","
		end
		if key ~= slotKey then
			slotKey = key
			buildSlots(list)
		end
		local armed = armedEntry()
		local armedId = if armed then armed.id else nil
		for _, e in list do
			local slot = slotById[e.id]
			if slot then
				local isArmed = e.id == armedId
				Kit.setSwatch(slot.button, if isArmed then "Green" else "Purple")
				Assets.Apply(slot.pic, e.icon)
				local owned = e.count > 0
				slot.count.Visible = owned
				slot.countText.Text = tostring(e.count)
				slot.count.Size = UDim2.fromOffset(math.max(30, math.ceil(Kit.textWidth(tostring(e.count), 18, "Body")) + 16), 24)
				if slot.price and slot.priceText then
					local r = b.rainbow
					slot.price.Visible = not owned and r ~= nil and not r.restricted
					local text = if r and r.price then `{ROBUX} {r.price}` else "BUY"
					slot.priceText.Text = text
					slot.price.Size = UDim2.fromOffset(math.ceil(Kit.textWidth(text, 18, "Body")) + 26, 26)
				end
			end
		end
		-- the ring on the armed slot
		local armedSlot = if armedId then slotById[armedId] else nil
		snackRing.Visible = armedSlot ~= nil
		if armedSlot then
			snackRing.Position = UDim2.fromOffset(SNACK_W / 2, armedSlot.y)
		end
		-- the words: what is armed, or what to do
		local rainbowArmed = armed ~= nil and b.rainbow ~= nil and armed.id == b.rainbow.id
		wordRainbow.Enabled = rainbowArmed
		luckRainbow.Enabled = rainbowArmed
		if armed then
			snackWord.Text = "READY!"
			snackWord.TextColor3 = if rainbowArmed then WHITE else Theme.Color.Luck
			snackLuck.Text = `{luckText(armed.luck)} LUCK`
			snackLuck.TextColor3 = if rainbowArmed then WHITE else Theme.Color.Luck
		elseif #b.snacks > 0 or (b.rainbow and b.rainbow.count > 0) then
			snackWord.Text = "TAP A SNACK"
			snackWord.TextColor3 = WHITE
			snackLuck.Text = ""
		else
			snackWord.Text = "NO SNACKS"
			snackWord.TextColor3 = Color3.fromRGB(215, 215, 225)
			snackLuck.Text = ""
		end
		snackLuck.Visible = snackLuck.Text ~= ""
		-- a change of the armed snack while the bar charges throws it onto the shovel (or back)
		if armedId ~= wasArmed then
			local old, oldIcon = wasArmed, wasArmedIcon
			wasArmed = armedId
			wasArmedIcon = if armed then armed.icon else "snack_Carrot"
			if isCharging then
				if armedId and armed then
					fly(true, armedId, armed.icon)
				elseif old then
					fly(false, old, oldIcon)
				end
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
					press(false)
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
		prompt.Text = promptFor(opts.input or deviceInput(), opts.coach ~= nil)
		prompt.TextSize = if Kit.textWidth(prompt.Text, 34, "Display") > W - 4 then 28 else 34
		coachWords = prompt.Text
		prompt.Rotation = 0
		notYetIntent += 1
		pingAt, lastH = -math.huge, 0
		pingInk.Visible, pingGold.Visible = false, false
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
		local startArmed = armedEntry()
		maxLevel, maxLocked = 0, false
		wasArmed = if startArmed then startArmed.id else nil
		wasArmedIcon = if startArmed then startArmed.icon else "snack_Carrot"
		drawSnack()
		Assets.Apply(snackRide, armedIcon())
		snackRide.Size = UDim2.fromOffset(RIDE_SIZE, RIDE_SIZE)
		snackRide.Visible = startArmed ~= nil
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
		Motion.run(function(_, dt)
			if intent ~= mine or not isCharging then
				return true
			end
			local t = Motion.now() - startedAt
			-- round 22c: the max-digging snack pulls the marker to the top (and lets it go when disarmed)
			local target = if maxArmed() then 1 else 0
			if reduced then
				maxLevel = target
			elseif t >= 0 then
				local step = (dt or 0) / MAX_CLIMB
				maxLevel = if target > maxLevel then math.min(maxLevel + step, 1) else math.max(maxLevel - step, 0)
			end
			if t < 0 then
				placeMarker(0)
				return false
			end
			local h = hAt(t)
			if maxLevel > 0 then
				h += (1 - h) * Motion.ease(maxLevel, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			end
			if maxLevel >= 1 and not maxLocked then
				maxLocked = true
				if not reduced then
					-- it locks at the top: a shine sweeps up the tube once
					Motion.run(function(st)
						if intent ~= mine then
							sweepGradient.Offset = Vector2.new(0, 1)
							return true
						end
						local a = math.clamp(st / 0.45, 0, 1)
						sweepGradient.Offset = Vector2.new(0, 1 - 2 * Motion.ease(a, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut))
						return a >= 1
					end, root)
				end
			elseif maxLevel < 1 then
				maxLocked = false
			end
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
			-- round 30: the coach's ping as the marker passes the top going up
			if opts.coach and not reduced then
				if h >= COACH_TOP and lastH < COACH_TOP and t > 0 then
					pingAt = Motion.now()
				end
				local since = Motion.now() - pingAt
				if since < PING_TIME then
					local a = since / PING_TIME
					local pad = PING_OUT * Motion.ease(a, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
					pingInk.Size = UDim2.fromOffset(TUBE_W + 34 + 2 * pad, 22 + 2 * pad)
					pingGold.Size = UDim2.fromOffset(TUBE_W + 37 + 2 * pad, 25 + 2 * pad)
					pingInkStroke.Transparency, pingGoldStroke.Transparency = a, a
					pingInk.Visible, pingGold.Visible = true, true
				else
					pingInk.Visible, pingGold.Visible = false, false
				end
			end
			lastH = h
			local auto = opts.auto or 0
			if auto > 0 and t >= auto then
				press(true)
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

	-- round 22: on the press the snacks go. Round 22b: an armed snack, riding the shovel, bursts into bits as it is
	-- thrown and its luck pops up from the shovel ("x1.3 LUCK!"); the bar shrinks away. Round 22c: the Robux snack bursts
	-- bigger, in rainbow gems, and its luck pops in its rainbow
	local function snackExit()
		flyIntent += 1
		snackFly.Visible = false
		if not snackBox.Visible then
			return
		end
		local mine = intent
		local armed = armedEntry()
		local b = bar
		local rainbow = armed ~= nil and b ~= nil and b.rainbow ~= nil and armed.id == b.rainbow.id
		local reduced = Motion.reduced()
		local at = rideCentre()
		if armed then
			snackRide.Visible = false
			if rainbow then
				Motion.burst(fx, at, { count = 14, spread = 50, up = 430, side = 300, size = 26, life = 0.7, puffs = 0, zIndex = 21, images = { armed.icon, "decor_gem_red", "decor_gem_gold", "decor_gem_green", "decor_gem_blue", "decor_gem_purple" } })
			else
				Motion.burst(fx, at, { count = 8, spread = 36, up = 330, side = 240, size = 24, life = 0.62, puffs = 0, zIndex = 21, images = { armed.icon } })
			end
			luckPop.Text = `{luckText(armed.luck)} LUCK!`
			luckPop.TextSize = if rainbow then 34 else 28
			luckPop.TextColor3 = if rainbow then WHITE else Theme.Color.Luck
			luckPopRainbow.Enabled = rainbow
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
				local pop = Motion.ease(t / 0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				luckPopScale.Scale = (0.5 + 0.5 * pop) * (if rainbow then 1.08 else 1)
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

	press = function(auto: boolean?): Result?
		if not isCharging then
			return nil
		end
		local t = Motion.now() - startedAt
		if t < 0 then
			return nil -- the tube is still rising: too early to count
		end
		-- round 22c: with the max-digging snack armed the press is always the best zone
		local h = if maxArmed() then 1 else hAt(t)
		local coach = opts.coach
		if coach and coach.forgive and not auto and zoneAt(h).id == zones[1].id then
			-- round 30: a too-early (or too-late) press on the guided first throw does not count: NOT YET!, a
			-- wobble, and the bar keeps swinging
			notYetIntent += 1
			local mine, said = notYetIntent, coachWords
			prompt.Text = "NOT YET!"
			local reduced = Motion.reduced()
			Motion.run(function(tt)
				if notYetIntent ~= mine or not isCharging then
					prompt.Rotation = 0
					return true
				end
				prompt.Rotation = if reduced then 0 else 5 * math.sin(tt * math.pi * 2 / 0.16) * (1 - math.clamp(tt / 0.5, 0, 1))
				if tt >= 0.5 then
					prompt.Text = said
					prompt.Rotation = 0
					return true
				end
				return false
			end, root)
			return nil
		end
		isCharging = false
		notYetIntent += 1
		prompt.Rotation = 0
		pingInk.Visible, pingGold.Visible = false, false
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
	-- cancelled (round 22c): the bar sinks without `finished` (no dig starts); the game drops the throw itself
	hide = function(cancelled: boolean?)
		intent += 1
		local mine = intent
		isCharging = false
		listen(false)
		flyIntent += 1
		snackFly.Visible = false
		if Motion.reduced() or not root.Visible then
			root.Visible = false
			if not cancelled then
				finished:Fire()
			end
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
				if not cancelled then
					finished:Fire()
				end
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
		-- round 22b/c: the snacks hop on their buttons while they wait, one after another down the bar (like the DIG
		-- button's spade); the armed one rests (it is on the shovel); the Robux snack's rainbow ring turns
		local b = bar
		local still = Motion.reduced()
		local armedNow = armedEntry()
		for _, slot in slotList do
			local hop = snackBox.Visible and not still and b ~= nil and (armedNow == nil or armedNow.id ~= slot.id)
			if hop then
				local hopY, squash, tilt = snackHop((t - (slot.order - 1) * 0.22) % SNACK_HOP.period)
				slot.pic.Position = UDim2.new(0.5, 0, 0.5, SLOT_PIC / 2 - 2 + hopY * 0.8)
				slot.pic.Size = UDim2.fromOffset(SLOT_PIC * (1 + squash), SLOT_PIC * (1 - squash))
				slot.pic.Rotation = tilt
			else
				slot.pic.Position = UDim2.new(0.5, 0, 0.5, SLOT_PIC / 2 - 2)
				slot.pic.Size = UDim2.fromOffset(SLOT_PIC, SLOT_PIC)
				slot.pic.Rotation = 0
			end
			if slot.ringGradient then
				slot.ringGradient.Rotation = if still then 45 else (t * 120) % 360
			end
		end
		-- the armed slot: a ring pings out of it every 1.1 s (a still ring with Reduced Motion)
		if snackRing.Visible then
			if still then
				snackRing.Size = UDim2.fromOffset(SLOT + 14, SLOT + 14)
				snackRingStroke.Transparency = 0.3
			else
				local u = (t % 1.1) / 1.1
				local grow = SLOT + 4 + 26 * Motion.ease(u, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				snackRing.Size = UDim2.fromOffset(grow, grow)
				snackRingStroke.Transparency = 0.15 + 0.85 * u
			end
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
		local maxRight = area.X - 8
		for _, g in avoid or {} do
			if g.Visible and g.AbsoluteSize.X > 0 then
				maxRight = math.min(maxRight, g.AbsolutePosition.X - 12)
			end
		end
		local u = math.min(p.hud, (room - 16) / H)
		-- round 22c: the snack bar's slots (their left edge SLOTS_LEFT units left of the root) keep clear of the move
		-- stick on phones (Roblox's thumb area ends about 150 px from the left; taps keep 8 px from it). On a narrow
		-- phone (the iPhone 7) the stick and DIG leave too little room, so the whole dig bar draws a little smaller.
		local slotsLeft = if bar ~= nil then SNACK_GAP + SNACK_W / 2 + SLOT / 2 else 0
		local leftLimit = if bar ~= nil and p.touch and p.kind == "phone" then STICK_CLEAR else 8
		if bar ~= nil then
			u = math.min(u, (maxRight - leftLimit) / (W + slotsLeft))
		end
		fit.Scale = u
		local half = W * u / 2
		local cx = area.X * (if p.kind == "phone" then 0.55 else 0.6)
		-- room for the snack bar on the left: its slots clear of the stick, its words on the screen
		local leftRoom = math.max(slotsLeft * u + leftLimit, if bar ~= nil then (SNACK_GAP + SNACK_W) * u + 8 else 8)
		cx = math.max(math.min(cx, maxRight - half), half + leftRoom)
		root.Position = UDim2.fromOffset(cx, top + room / 2)
	end

	local function setSnacks(b: SnackBar?)
		bar = b
		drawSnack()
		if lastProfile then
			layout(lastProfile, lastAvoid)
		end
	end

	return {
		root = root,
		start = start,
		press = function()
			return press(false)
		end,
		hide = function()
			hide()
		end,
		cancel = function()
			hide(true)
		end,
		wipe = wipe,
		layout = layout,
		bindButton = function(button: GuiButton)
			button.Activated:Connect(function()
				if isCharging then
					press(false)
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
		elapsed = function(): number?
			return if isCharging then Motion.now() - startedAt else nil
		end,
		setSnacks = setSnacks,
		snackPressed = snackPressed,
		buyPressed = buyPressed,
	}
end

return DigCharge
