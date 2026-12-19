--!strict
-- Dig for Animals: Gui/DropHud
-- Install: StarterPlayerScripts/Client/Gui/DropHud (ModuleScript)
--
-- The shovel drop's readouts (draft, GUI round 21, 2026-12-02). Max: "please begin creating a gui and ui when
-- digging", with a video of the game-code chat's block-out (DropController, GameConfig.Drop) as the "beginning
-- product". The block-out drew greybox readouts and left their look to this chat; this module draws them in the
-- dig-site style from data the controller hands over every frame. It decides nothing.
--   title    top centre: the biome's name and its level ("CRYSTAL FALLS II": Max's three levels per biome,
--            2026-12-02) over a segment per level that fills as the shovel goes through it. Phones: in Roblox's top
--            bar row, like the HUD's depth gauge; bigger screens: under it
--   luck     top right: a wooden card with the clover, the luck the animal rolls at (it climbs as the shovel slows and
--            freezes at the stop) and "UP TO EPIC", the rarest tier this biome can give, on a ribbon in its colour
--            (a tier, never an animal: the odds shown must be the real ones); it pops when a new biome begins.
--            Round 27: while a sky event runs, a dark tag hangs under it: the event's picture and its mutation with
--            the boost ("GOLDEN x4"). The event moves the mutation odds, not the luck, so the tag names the
--            mutation and the luck number stays as it is. With Lucky Boost at once, the two tags hang one under the
--            other (Lucky Boost's nearest the card) and the ladder steps down by the second tag. The tags keep out
--            of the ladder's column (the shovel rides up beside them at the rim): a wide one hangs left of the middle
--   ladder   the right edge: a glass tube of the open biomes' earth layers that light up down to the shovel as it
--            passes them, the shovel riding it, a gold notch at your record, each layer's name beside it
--   lines    a second ScreenGui with no insets (viewport points map 1:1): the depth on a line through the shovel
--            ("44.9 m"), and a gold line at your record ("BEST 135.1 m") until the shovel passes it; then NEW RECORD!
--            stamps in over the middle of the screen. 2026-12-17: an animal that lands at about the record depth put the
--            line behind its card and the BEST tag under NEW!; the line then goes until the card does (bestUnderCard)
--   SKIP     the controller shows it after GameConfig.Drop.skipAfter: left of Roblox's jump button on touch screens
--            (the drop leaves the touch controls up), the bottom right corner otherwise; `skipped` fires
--   card     ending A: the animal's card rises at the bottom: its name fills in (the controller's clock:
--            cardLetters), its rarity in words on a ribbon in its colour, its mutation, NEW! for a first find, the luck
--            it rolled at and what it earns. Round 27: a mutation rolled under its own sky event (the sky helped)
--            gets the event's picture as a badge on the mutation chip's top right corner; the income's words step
--            down (24 to 18) to keep clear of it and of the chip, and with no room even at 18 the badge stays off
-- Depths are metres (the controller converts studs). The level and how far through it the shovel is are the
-- game-code chat's rules (GameConfig owns them); this only draws them. Status: draft, run in the UI preview place
-- with a frozen clock; not wired in.

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)
local Motion = require(script.Parent.Motion)
local Assets = require(script.Parent.Assets)

local DropHud = {}

export type Biome = { name: string, chip: Color3, from: number, to: number } -- metres below the pit's rim
export type Start = { biomes: { Biome }, maxDepth: number, record: number? }
-- round 27: a sky event (GameConfig.SkyEvents) as the luck card's tag shows it; SkyBanner.Event's shape
export type SkyEvent = {
	id: string, -- GameConfig.SkyEvents.events' id: the picture is "sky_" .. id
	name: string, -- "Golden Hour"
	mutation: string, -- "Golden"
	color: Color3, -- GameConfig.Mutations' colour
	boost: number?, -- GameConfig.SkyEvents.boost (4)
}
export type Reading = {
	depth: number, -- metres: the shovel (or the animal on its way home)
	biome: number, -- index into Start.biomes
	level: number, -- 1 .. levels, within that biome
	levels: number?, -- default 3 (Max, 2026-12-02)
	through: number, -- 0 .. 1: how far through that level
	luck: number, -- what the animal rolls at (min(luck x depth factor, cap)); frozen by the controller at the stop
	tier: string?, -- the rarest tier this biome can give ("Epic")
	focus: Vector2?, -- the shovel's viewport point (nil: no depth line)
	recordY: number?, -- the record depth's viewport y (nil: off screen, behind, or passed)
	boost: string?, -- round 23: a running luck boost's tag under the luck card ("LUCKY BOOST x2"); the luck includes it
	event: SkyEvent?, -- round 27: the sky event running (a tag under the luck card, under Lucky Boost's: "GOLDEN x4"); the
	-- luck does not include it (it moves the mutation odds); nil: none runs
}
export type Card = {
	name: string,
	rarity: string,
	mutation: { name: string, color: Color3 }?,
	new: boolean?, -- a first find (the Index's NEW!)
	luck: number, -- the luck it was rolled at
	income: string?, -- "+90/s"
	goes: string?, -- round 22: "plot" | "pack" (the strike reply's goes); "pack" shows a TO BACKPACK tag
	oneIn: string?, -- round 25 (D3): the catch's odds, "1 in 1,200"; since Max's real odds (2026-12-07) the animal's own 1 in N,
	-- never multiplied by the mutation's or the size's chance (those show as the mutation chip and the size in the name);
	-- nil: no odds bar
	tag: string?, -- round 25: the catch's luck tag from GameConfig.Roll.tags ("SUPER LUCKY!"); nil: none
	tagLevel: number?, -- round 25: that tag's index in GameConfig.Roll.tags (its colour); nil: by the default four texts
	event: { id: string, name: string, mutation: string }?, -- round 27: the sky event the mutation was rolled under (the
	-- strike reply's drop.event); when it is the catch's mutation, its picture badges the mutation chip; nil: none ran
}
export type DropHud = {
	start: (Start) -> (),
	update: (Reading) -> (),
	newRecord: () -> (),
	setSkip: (boolean) -> (),
	skipped: BindableEvent,
	card: (Card?) -> (),
	cardLetters: (number) -> (), -- how much of the name shows (-1: all)
	stop: () -> (),
	layout: (Device.Profile) -> (),
}

local WHITE = Color3.new(1, 1, 1)
local DARK = Theme.Color.Trench
local NUMERALS = { "I", "II", "III", "IV", "V", "VI" }
local TOPBAR = 58 -- px: Roblox's top bar row (a DeviceSafeInsets gui keeps it)
local TITLE_W, TITLE_H = 340, 74
local LUCK_W, LUCK_H = 220, 112
local LADDER_W, TUBE_W = 200, 32
local NAME_W = LADDER_W - TUBE_W - 24 -- a layer's name beside the tube
local SKIP_W, SKIP_H = 150, 64
local CATCH_W, CATCH_H = 480, 132
local CARD_OVER = 40 -- 2026-12-17: how far the stickers reach over the card's edge (NEW! tilted and rocking, TO BACKPACK)
-- round 25 (D3): the catch's odds bar under the facts; a card with odds is ODDS_ADD taller
local ODDS_BAR, ODDS_ADD = 40, 44
local KNOB = 52 -- the shovel riding the tube (it overhangs the tube's ends by half)
-- round 27: the tags under the luck card (round 23's Lucky Boost tag, a sky event's): TAG_H tall, the first TAG_TOP under
-- the card, the next TAG_GAP under that one (their ink edges 3 units apart). The ladder is laid out for one tag, as
-- round 23 measured it; a second moves it down
local TAG_H, TAG_TOP, TAG_GAP = 30, 2, 8
-- round 27: the tags' right ends keep TAG_CLEAR in from the card's right edge, out of the ladder's column: the shovel knob
-- (KNOB wide, centred on the tube; the ladder's right edge is the card's) overhangs the tube's top by half and at the rim
-- rides up beside the tags; with their 2.5 ink edge they clear its box by 3.5
local TAG_CLEAR = KNOB + 6
local SKY_PIC = 32 -- the event's picture on the sky tag's round left end (a unit over the pill's top and bottom)
local SKY_TEXT = SKY_PIC + 5 -- where the tag's words start
local SKY_BADGE = 28 -- the catch card's badge on the mutation chip (a round tunnel-brown plate, the picture on it)

local function roman(n: number): string
	return NUMERALS[n] or tostring(n)
end

local function hex(c: Color3): string
	return string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end

local function luckText(luck: number): string
	return Kit.luckText(luck) -- round 22c: one rule (whole numbers with commas from x100)
end

local function metres(d: number): string
	return string.format("%.1f m", math.max(d, 0))
end

-- The HUD's wooden sign (Hud.luau's stat cards): boards on a darker lip, grain, an ink edge, two nails.
local function woodCard(parent: Instance, w: number, h: number, radius: number, z: number): Frame
	local lip = Kit.frame({ Name = "Lip", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Color.WoodLip, ZIndex = z, Parent = parent })
	Kit.corner(lip, radius)
	Kit.stroke(lip, 3)
	local face = Kit.frame({ Name = "Face", Size = UDim2.new(1, 0, 1, -5), BackgroundColor3 = WHITE, ZIndex = z, Parent = lip })
	Kit.corner(face, radius)
	Kit.gradient(face, Theme.Color.WoodTop, Theme.Color.WoodBottom)
	local grain = Kit.tile("wood", 0, { Name = "Grain", TileSize = UDim2.fromOffset(h * 3.2, h * 0.8), ImageTransparency = 0.08, ZIndex = z, Parent = face })
	Kit.corner(grain, radius)
	local shine = Kit.frame({ Name = "Shine", Position = UDim2.fromOffset(radius * 0.7, 4), Size = UDim2.new(1, -radius * 1.4, 0, 3), BackgroundColor3 = WHITE, BackgroundTransparency = 0.55, ZIndex = z, Parent = face })
	Kit.round(shine)
	for _, side in { 0, 1 } do
		local nail = Kit.frame({ Name = "Nail", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(side, if side == 0 then 9 else -9, 0, 9), Size = UDim2.fromOffset(8, 8), BackgroundColor3 = Theme.Color.Nail, ZIndex = z + 1, Parent = lip })
		Kit.round(nail)
		Kit.stroke(nail, 1.5)
	end
	local _ = w
	return face
end

-- A frame that scales round its centre (UIScale "Pop") inside a cluster that has the device scale ("Fit").
local function popper(parent: Instance, z: number): (Frame, UIScale)
	local f = Kit.frame({ Name = "Pop", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), ZIndex = z, Parent = parent })
	local s = Kit.new("UIScale", { Name = "Pop", Parent = f })
	return f, s
end

function DropHud.new(gui: ScreenGui, lines: ScreenGui): DropHud
	local skipped = Instance.new("BindableEvent")
	-- the entrance: each readout slides in from its own edge (0.3 s Back Out) when a drop starts. Its own, not Kit.hider:
	-- the readouts start hidden, and Kit.hider measures where to slide only when it hides from shown
	local homes: { [GuiObject]: UDim2 } = {}
	local aways: { [GuiObject]: Vector2 } = {}
	local entering = 0
	local function cluster(name: string, w: number, h: number, anchor: Vector2): (Frame, UIScale)
		local f = Kit.frame({ Name = name, AnchorPoint = anchor, Size = UDim2.fromOffset(w, h), Parent = gui })
		local fit = Kit.new("UIScale", { Name = "Fit", Parent = f })
		return f, fit
	end

	-------------------------------------------------------------------- title: the biome, its level
	-- the HUD's depth gauge look: soil under a grass edge, the name in big letters, a trench of level segments
	local title, titleFit = cluster("Title", TITLE_W, TITLE_H, Vector2.new(0.5, 0))
	Kit.shadow(title, 4, 16, 0.6)
	local plate = Kit.frame({ Name = "Plate", Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, ZIndex = 1, Parent = title })
	Kit.corner(plate, 16)
	Kit.stroke(plate, 3)
	Kit.gradient(plate, Theme.Color.SoilTop:Lerp(Theme.Color.BodyTop, 0.45), Theme.Color.BodyBottom)
	local soil = Kit.tile("soil", 0, { Name = "Soil", TileSize = UDim2.fromOffset(72, 72), ImageTransparency = 0.35, ZIndex = 1, Parent = plate })
	Kit.corner(soil, 16)
	Kit.grassTop(plate, { radius = 16, band = 9, z = 1, fringe = 9 })
	-- Luckiest Guy sits 0.145 of its size high in its box (Kit.DisplayLift): the label is nudged down
	local nameLabel = Kit.text({ Name = "Name", Text = "", Position = UDim2.fromOffset(10, 9), Size = UDim2.new(1, -20, 0, 34), TextSize = 28, Font = "Display", Stroke = 3, Rich = true, ZIndex = 3, Parent = title })
	local trench = Kit.frame({ Name = "Levels", Position = UDim2.new(0, 16, 1, -25), Size = UDim2.new(1, -32, 0, 16), BackgroundTransparency = 1, ZIndex = 2, Parent = title })
	Kit.list(trench, true, 6)
	local segs: { { back: Frame, fill: Frame, flash: Frame } } = {}
	local function buildSegments(n: number)
		for _, s in segs do
			s.back:Destroy()
		end
		table.clear(segs)
		for i = 1, n do
			local back = Kit.frame({ Name = "Level" .. i, Size = UDim2.new(1 / n, -6 * (n - 1) / n, 1, 0), BackgroundColor3 = DARK, LayoutOrder = i, ZIndex = 3, Parent = trench })
			Kit.round(back)
			Kit.stroke(back, 2)
			local fill = Kit.frame({ Name = "Fill", Size = UDim2.fromScale(0, 1), BackgroundColor3 = WHITE, ZIndex = 4, Parent = back })
			Kit.round(fill)
			local shine = Kit.frame({ Name = "Shine", Position = UDim2.new(0, 4, 0, 2), Size = UDim2.new(1, -8, 0, 3), BackgroundColor3 = WHITE, BackgroundTransparency = 0.45, ZIndex = 5, Parent = fill })
			Kit.round(shine)
			-- a level just completed flashes white
			local flash = Kit.frame({ Name = "Flash", Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 1, ZIndex = 6, Parent = back })
			Kit.round(flash)
			segs[i] = { back = back, fill = fill, flash = flash }
		end
	end

	-------------------------------------------------------------------- luck: the luck card
	local luck, luckFit = cluster("Luck", LUCK_W, LUCK_H, Vector2.new(1, 0))
	Kit.shadow(luck, 4, 14, 0.6)
	local luckPopFrame, luckPop = popper(luck, 2)
	local luckFace = woodCard(luckPopFrame, LUCK_W, LUCK_H, 14, 2)
	Kit.image("icon_clover", { Name = "Clover", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(36, 32), Size = UDim2.fromOffset(54, 54), ZIndex = 4, Parent = luckFace })
	local valueHolder = Kit.frame({ Name = "Value", Position = UDim2.fromOffset(66, 6), Size = UDim2.new(1, -74, 0, 52), ZIndex = 4, Parent = luckFace })
	local _valueFrame, valuePop = popper(valueHolder, 4)
	local luckValue = Kit.text({ Name = "Text", Text = "x1", Size = UDim2.fromScale(1, 1), TextSize = 40, Font = "Body", Color = Theme.Color.Luck, Stroke = 3, X = "left", Rich = true, ZIndex = 5, Parent = _valueFrame })
	-- the rarest tier on a ribbon in its colour
	local ribbon = Kit.frame({ Name = "Tier", Position = UDim2.new(0, 10, 1, -46), Size = UDim2.new(1, -20, 0, 36), BackgroundColor3 = WHITE, ZIndex = 4, Parent = luckFace })
	Kit.round(ribbon)
	Kit.stroke(ribbon, 2.5)
	local ribbonGradient = Kit.gradient(ribbon, WHITE, WHITE)
	local tierText = Kit.text({ Name = "Text", Text = "", Position = UDim2.fromOffset(0, 3), TextSize = 20, Font = "Display", Stroke = 2.5, ZIndex = 5, Parent = ribbon })
	-- round 23: Lucky Boost's tag hangs under the card while it runs (gold, dark text; Body, so "x2" keeps its small x)
	local boostTag = Kit.frame({ Name = "Boost", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, TAG_TOP), Size = UDim2.fromOffset(160, TAG_H), BackgroundColor3 = WHITE, Visible = false, ZIndex = 6, Parent = luckPopFrame })
	Kit.round(boostTag)
	Kit.stroke(boostTag, 2.5)
	Kit.gradient(boostTag, Theme.Swatch.Yellow.top, Theme.Swatch.Yellow.bottom)
	local boostText = Kit.text({ Name = "Text", Text = "", TextSize = 18, Font = "Body", Color = Color3.fromRGB(120, 50, 20), Stroke = 0, ZIndex = 7, Parent = boostTag })
	-- round 27: a sky event's tag hangs under the card while one runs (under Lucky Boost's when both run): the event's
	-- picture on the round left end, the mutation in its colour (Display; Kit.mutationText, the rainbow as a gradient) and
	-- the boost (Body, so "x4" keeps its small x) on a dark tunnel-brown pill with an ink edge (the yellow is Lucky Boost's)
	local skyTag = Kit.frame({ Name = "Sky", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, TAG_TOP), Size = UDim2.fromOffset(150, TAG_H), BackgroundColor3 = WHITE, Visible = false, ZIndex = 6, Parent = luckPopFrame })
	Kit.round(skyTag)
	Kit.stroke(skyTag, 2.5)
	Kit.gradient(skyTag, Theme.Color.BodyTop, Theme.Color.BodyBottom)
	local skyTagPop = Kit.new("UIScale", { Name = "Pop", Parent = skyTag })
	local skyPicture = Kit.image("sky_GoldenHour", { Name = "Picture", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, SKY_PIC / 2 + 1, 0.5, 0), Size = UDim2.fromOffset(SKY_PIC, SKY_PIC), ZIndex = 8, Parent = skyTag })
	-- Luckiest Guy sits high in its box (Kit.DisplayLift): the mutation's label is nudged down
	local skyName = Kit.text({ Name = "Mutation", Text = "", Position = UDim2.fromOffset(SKY_TEXT, math.floor(18 * Kit.DisplayLift + 0.5)), Size = UDim2.fromOffset(60, TAG_H), TextSize = 18, Font = "Display", Stroke = 2.5, X = "left", ZIndex = 7, Parent = skyTag })
	local skyNameGradient = Kit.new("UIGradient", { Name = "Special", Enabled = false, Parent = skyName })
	local skyBoost = Kit.text({ Name = "Boost", Text = "", Size = UDim2.fromOffset(24, TAG_H), TextSize = 18, Font = "Body", Stroke = 2, X = "left", ZIndex = 7, Parent = skyTag })

	-------------------------------------------------------------------- ladder: the biomes' layers
	local ladder, ladderFit = cluster("Ladder", LADDER_W, 300, Vector2.new(1, 0))
	local tube = Kit.frame({ Name = "Tube", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 0), Size = UDim2.new(0, TUBE_W, 1, 0), BackgroundColor3 = WHITE, ZIndex = 2, Parent = ladder })
	Kit.round(tube)
	Kit.stroke(tube, 3)
	local darkBands = Kit.new("UIGradient", { Rotation = 90, Parent = tube })
	-- the layers the shovel has passed, lit in their colour (one gradient with hard stops, so the round ends stay round:
	-- round 15's lesson)
	local lit = Kit.frame({ Name = "Lit", Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, ZIndex = 3, Parent = tube })
	Kit.round(lit)
	local litBands = Kit.new("UIGradient", { Rotation = 90, Parent = lit })
	local glass = Kit.frame({ Name = "Glass", Position = UDim2.new(0, 6, 0, 12), Size = UDim2.new(0, 5, 1, -24), BackgroundColor3 = WHITE, BackgroundTransparency = 0.5, ZIndex = 5, Parent = tube })
	Kit.round(glass)
	local bestNotch = Kit.frame({ Name = "Best", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(1, 16, 0, 8), BackgroundColor3 = Theme.Color.Coin, Visible = false, ZIndex = 6, Parent = tube })
	Kit.round(bestNotch)
	Kit.stroke(bestNotch, 2)
	local knob = Kit.image("icon_shovel", { Name = "Shovel", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(KNOB, KNOB), ZIndex = 8, Parent = tube })
	local names: { { label: TextLabel, fits: boolean } } = {}

	-------------------------------------------------------------------- SKIP
	local skip, skipFit = cluster("Skip", SKIP_W, SKIP_H, Vector2.new(1, 1))
	local skipButton = Kit.button({ Name = "SkipButton", Swatch = "Dark", Size = UDim2.fromScale(1, 1), Text = "SKIP", TextSize = 26, Icon = "icon_next", IconSize = 30, Corner = 14, Lip = 6, Parent = skip })
	if skipButton.icon then
		skipButton.icon.LayoutOrder = 3 -- the arrow after the word
	end
	skip.Visible = false
	skipButton.button.Activated:Connect(function()
		skipped:Fire()
	end)

	-------------------------------------------------------------------- NEW RECORD!
	-- the frame is the plate's size; the sunburst and sparkles overflow it (decoration over nothing tappable)
	local record, recordFit = cluster("NewRecord", 420, 80, Vector2.new(0.5, 0.5))
	local recordPopFrame, recordPop = popper(record, 20)
	local recordBurst = Kit.image("sunburst", { Name = "Burst", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(360, 360), ImageColor3 = Theme.Color.Coin, ImageTransparency = 0.35, ZIndex = 20, Parent = recordPopFrame })
	local recordPlate = Kit.frame({ Name = "Plate", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(420, 80), Rotation = -4, BackgroundColor3 = WHITE, ZIndex = 21, Parent = recordPopFrame })
	Kit.corner(recordPlate, 16)
	Kit.stroke(recordPlate, 4)
	Kit.gradient(recordPlate, Theme.Swatch.Orange.top, Theme.Swatch.Orange.bottom)
	local recordWord = Kit.text({ Name = "Word", Text = "NEW RECORD!", Position = UDim2.fromOffset(0, 7), TextSize = 50, Font = "Display", Stroke = 4, ZIndex = 22, Parent = recordPlate })
	local sparkles: { ImageLabel } = {}
	for i, at in { Vector2.new(-0.42, -0.36), Vector2.new(0.44, -0.3), Vector2.new(0.38, 0.4), Vector2.new(-0.36, 0.42) } do
		sparkles[i] = Kit.image("decor_sparkle", { Name = "Sparkle", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5 + at.X, 0.5 + at.Y), Size = UDim2.fromOffset(34, 34), ImageTransparency = 1, ZIndex = 23, Parent = recordPopFrame })
	end
	record.Visible = false
	local recordSpin: Kit.Spinner? = nil
	local recordStrokes: { { stroke: UIStroke, base: number } } = {}
	for _, d in record:GetDescendants() do
		if d:IsA("UIStroke") then
			table.insert(recordStrokes, { stroke = d, base = d.Transparency })
		end
	end

	-------------------------------------------------------------------- card: ending A's animal
	local catch, catchFit = cluster("Catch", CATCH_W, CATCH_H, Vector2.new(0.5, 1))
	local catchPopFrame, catchPop = popper(catch, 2)
	Kit.shadow(catchPopFrame, 5, 16, 0.5)
	local catchFace = Kit.frame({ Name = "Face", Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, ClipsDescendants = true, ZIndex = 2, Parent = catchPopFrame })
	Kit.corner(catchFace, 16)
	local catchStroke = Kit.stroke(catchFace, 3)
	local catchGradient = Kit.gradient(catchFace, WHITE, WHITE)
	local catchBurst = Kit.image("sunburst", { Name = "Burst", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -78, 0, CATCH_H / 2), Size = UDim2.fromOffset(320, 320), ImageTransparency = 0.6, ZIndex = 2, Parent = catchFace })
	local catchStuds = Kit.tile("stud", 26, { Name = "Studs", ImageTransparency = 0.88, ZIndex = 2, Parent = catchFace })
	Kit.corner(catchStuds, 16)
	local catchShine = Kit.frame({ Name = "Shine", Position = UDim2.fromOffset(8, 5), Size = UDim2.new(1, -16, 0, 26), BackgroundColor3 = WHITE, BackgroundTransparency = 0.8, ZIndex = 2, Parent = catchFace })
	Kit.corner(catchShine, 10)
	local catchName = Kit.text({ Name = "Name", Text = "", Position = UDim2.fromOffset(22, 14), Size = UDim2.new(1, -200, 0, 48), TextSize = 38, Font = "Display", Stroke = 3.5, X = "left", ZIndex = 4, Parent = catchFace })
	local facts = Kit.frame({ Name = "Facts", Position = UDim2.fromOffset(22, 74), Size = UDim2.new(1, -200, 0, 38), ZIndex = 4, Parent = catchFace })
	Kit.list(facts, true, 8)
	local rarityPill = Kit.frame({ Name = "Rarity", Size = UDim2.fromOffset(0, 36), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = WHITE, LayoutOrder = 1, ZIndex = 5, Parent = facts })
	Kit.round(rarityPill)
	Kit.stroke(rarityPill, 2.5)
	local rarityGradient = Kit.gradient(rarityPill, WHITE, WHITE)
	Kit.padding(rarityPill, 14, 0, 14, 0)
	local rarityText = Kit.text({ Name = "Text", Text = "", Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 21, Font = "Display", Stroke = 2.5, ZIndex = 6, Parent = rarityPill })
	rarityText.Position = UDim2.fromOffset(0, 3)
	local mutationChip: Frame? = nil
	-- the right column: the luck it rolled at, what it earns
	local stats = Kit.frame({ Name = "Stats", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 16), Size = UDim2.fromOffset(160, 100), ZIndex = 4, Parent = catchFace })
	local luckPill = Kit.frame({ Name = "Luck", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 2), Size = UDim2.fromOffset(0, 44), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Theme.Ink, BackgroundTransparency = 0.3, ZIndex = 5, Parent = stats })
	Kit.round(luckPill)
	Kit.padding(luckPill, 8, 0, 14, 0)
	Kit.list(luckPill, true, 4)
	Kit.image("icon_clover", { Size = UDim2.fromOffset(34, 34), LayoutOrder = 1, ZIndex = 6, Parent = luckPill })
	local catchLuck = Kit.text({ Name = "Text", Text = "", Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 26, Font = "Body", Color = Theme.Color.Luck, Stroke = 2.5, LayoutOrder = 2, ZIndex = 6, Parent = luckPill })
	local incomePill = Kit.frame({ Name = "Income", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 54), Size = UDim2.fromOffset(0, 40), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Theme.Ink, BackgroundTransparency = 0.3, ZIndex = 5, Parent = stats })
	Kit.round(incomePill)
	Kit.padding(incomePill, 8, 0, 14, 0)
	Kit.list(incomePill, true, 4)
	Kit.image("icon_coin", { Size = UDim2.fromOffset(30, 30), LayoutOrder = 1, ZIndex = 6, Parent = incomePill })
	local catchIncome = Kit.text({ Name = "Text", Text = "", Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 24, Font = "Body", Color = Theme.Color.Coin, Stroke = 2.5, LayoutOrder = 2, ZIndex = 6, Parent = incomePill })
	local newTag = Kit.tag({ Text = "NEW!", Swatch = "Yellow", Position = UDim2.new(0, 16, 0, -4), Rotation = -10, TextSize = 21, Height = 32, ZIndex = 9, Parent = catchPopFrame })
	Kit.rock(newTag, 7, 1.3)
	-- round 22 (the game-code chat: "to your backpack" after the income overran the pill and covered the mutation chip):
	-- a blue tag on the top right corner, opposite NEW!, when the animal goes to the backpack (the plot needs no tag)
	local PACK_TEXT = "TO BACKPACK"
	local PACK_SIZE = 20 -- 18 drew 11.5 px on the iPhone 7 (the card's scale there is 0.64)
	local packTextW = math.ceil(Kit.textWidth(PACK_TEXT, PACK_SIZE, "Display")) + 4
	local packTag = Kit.frame({ Name = "PackTag", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0, -10), Size = UDim2.fromOffset(30 + 5 + packTextW + 22, 36), Rotation = 5, BackgroundColor3 = WHITE, Visible = false, ZIndex = 9, Parent = catchPopFrame })
	Kit.corner(packTag, 8)
	Kit.stroke(packTag, 2.5)
	Kit.gradient(packTag, Theme.Swatch.Blue.top, Theme.Swatch.Blue.bottom)
	Kit.list(packTag, true, 5, "center")
	Kit.image("icon_backpack", { Name = "Icon", Size = UDim2.fromOffset(30, 30), LayoutOrder = 1, ZIndex = 10, Parent = packTag })
	local packLabel = Kit.text({ Name = "Text", Text = PACK_TEXT, Size = UDim2.fromOffset(packTextW, 36), TextSize = PACK_SIZE, Font = "Display", Stroke = 2, LayoutOrder = 2, ZIndex = 10, Parent = packTag })
	-- Luckiest Guy sits high in its box (Kit.DisplayLift)
	Kit.padding(packLabel, 0, math.floor(PACK_SIZE * Kit.DisplayLift + 0.5), 0, 0)
	-- round 25 (D3): the catch's odds (since 2026-12-07 the animal's own 1 in N) in a dark bar along the card's bottom, with
	-- the ODDS button's magnifier. Body font: Luckiest Guy has capitals only ("1 in" would read "1 IN")
	local oddsBar = Kit.frame({ Name = "Odds", Position = UDim2.fromOffset(12, CATCH_H - 6), Size = UDim2.new(1, -24, 0, ODDS_BAR), BackgroundColor3 = Theme.Ink, BackgroundTransparency = 0.3, Visible = false, ZIndex = 5, Parent = catchFace })
	Kit.corner(oddsBar, 12)
	Kit.image("icon_magnifier", { Name = "Icon", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 8, 0.5, 0), Size = UDim2.fromOffset(32, 32), ZIndex = 6, Parent = oddsBar })
	local oddsText = Kit.text({ Name = "Text", Text = "", Position = UDim2.fromOffset(46, 0), Size = UDim2.new(1, -54, 1, 0), TextSize = 30, Font = "Body", Stroke = 2.5, X = "left", ZIndex = 6, Parent = oddsBar })
	local luckTag: Frame? = nil
	local luckTagIntent = 0
	local skyBadge: Frame? = nil -- round 27: the sky event's badge on the mutation chip
	catch.Visible = false

	-------------------------------------------------------------------- lines (the viewport gui)
	local depthLine = Kit.frame({ Name = "DepthLine", AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = WHITE, BackgroundTransparency = 0.4, Visible = false, ZIndex = 2, Parent = lines })
	-- the two tags have measured widths (sized automatically under a UIScale, the BEST tag cut its last letter)
	local depthTag = Kit.frame({ Name = "Tag", AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.fromOffset(100, 36), BackgroundColor3 = Theme.Ink, BackgroundTransparency = 0.2, ZIndex = 3, Parent = depthLine })
	Kit.round(depthTag)
	Kit.stroke(depthTag, 2, WHITE, 0.55)
	local depthFit = Kit.new("UIScale", { Name = "Fit", Parent = depthTag })
	local depthText = Kit.text({ Name = "Text", Text = "", TextSize = 22, Font = "Body", Stroke = 2, ZIndex = 4, Parent = depthTag })
	local recordLine = Kit.frame({ Name = "RecordLine", AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.new(1, 0, 0, 3), BackgroundColor3 = Theme.Color.Coin, BackgroundTransparency = 0.1, Visible = false, ZIndex = 2, Parent = lines })
	local bestTag = Kit.frame({ Name = "Best", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 14, 0.5, 0), Size = UDim2.fromOffset(120, 34), BackgroundColor3 = WHITE, ZIndex = 3, Parent = recordLine })
	Kit.corner(bestTag, 8)
	Kit.stroke(bestTag, 2.5)
	Kit.gradient(bestTag, Theme.Swatch.Yellow.top, Theme.Swatch.Yellow.bottom)
	local bestText = Kit.text({ Name = "Text", Text = "BEST", Position = UDim2.fromOffset(0, 3), TextSize = 20, Font = "Display", Color = Color3.fromRGB(150, 40, 30), Stroke = 0, ZIndex = 4, Parent = bestTag })
	local bestFit = Kit.new("UIScale", { Name = "Fit", Parent = bestTag })

	-------------------------------------------------------------------- state
	local biomes: { Biome } = {}
	local maxDepth = 1
	local recordDepth: number? = nil
	local u = 1
	local touchUi = false
	local lastFocusY: number? = nil -- the shovel's tag, in this gui's pixels (NEW RECORD! keeps off it)
	local recordHome = 0 -- NEW RECORD!'s resting centre (layout)
	local recordIntent = 0 -- a newer stamp ends an older one's run (it would hide the new one when its time is up)
	local catchIntent = 0
	local recordTop = 0 -- the highest its top may go: under the title
	-- 2026-12-17: the gold line met the animal's card: it stays off until the card goes (the ladder's gold notch still
	-- shows the record), so a line at the card's edge does not blink while the camera sways
	local bestCovered = false
	local shown = { biome = 0, level = 0, levels = 0, luck = "", tier = "-", name = "" }
	local lastPulse = -1
	local cardName = ""
	-- round 27: the sky tag shown ("" none), the first reading of a drop (the tag pops only when an event starts during
	-- the drop), how far the tags under the luck card reach below it (units), and the ladder as layout() placed it
	local shownSky = ""
	local fresh = true
	local tagsUnits = 0
	local laidOut = false
	local ladderX, ladderTop, ladderBottom = 0, 0, 0
	local skyPopRun: Motion.Handle? = nil -- round 27: the sky tag's pop while it runs

	local function bandSequence(bright: boolean): ColorSequence
		local keys = {}
		local n = #biomes
		for i, b in biomes do
			local c = if bright then b.chip else b.chip:Lerp(DARK, 0.62)
			local t0 = if i == 1 then 0 else math.clamp(b.from / maxDepth + 0.001, 0, 1)
			local t1 = if i == n then 1 else math.clamp(b.to / maxDepth - 0.001, t0 + 0.0005, 1)
			table.insert(keys, ColorSequenceKeypoint.new(t0, c))
			table.insert(keys, ColorSequenceKeypoint.new(t1, c))
		end
		if #keys == 0 then
			return ColorSequence.new(DARK)
		end
		return ColorSequence.new(keys)
	end

	local function litTo(share: number)
		if share <= 0.003 then
			lit.Visible = false
			return
		end
		lit.Visible = true
		if share >= 0.997 then
			litBands.Transparency = NumberSequence.new(0)
			return
		end
		litBands.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(share - 0.002, 0),
			NumberSequenceKeypoint.new(share + 0.002, 1),
			NumberSequenceKeypoint.new(1, 1),
		})
	end

	-- the layers' names beside the tube: each where its layer is; one too thin to hold a name shows it only while
	-- the shovel is in it (laid out again whenever the ladder's height changes)
	local function placeNames(ladderUnits: number)
		for i, entry in names do
			local b = biomes[i]
			entry.fits = (b.to - b.from) / maxDepth * ladderUnits >= 26
			entry.label.Visible = entry.fits or i == shown.biome
		end
	end

	local function setTier(tier: string?)
		local key = tier or ""
		if key == shown.tier then
			return
		end
		shown.tier = key
		ribbon.Visible = tier ~= nil
		if tier then
			local rc = Theme.Rarity[tier] or Theme.Rarity.Common
			-- Secret is near black in the game: a deep violet ribbon
			local top = if tier == "Secret" then Color3.fromRGB(110, 80, 150) else rc:Lerp(WHITE, 0.1)
			local bottom = if tier == "Secret" then Color3.fromRGB(40, 28, 60) else rc:Lerp(DARK, 0.35)
			ribbonGradient.Color = ColorSequence.new(top, bottom)
			tierText.Text = `UP TO {string.upper(tier)}`
		end
	end

	local function pop(scale: UIScale, from: number, seconds: number)
		if Motion.reduced() then
			scale.Scale = 1
			return
		end
		Motion.run(function(t)
			local a = math.clamp(t / seconds, 0, 1)
			scale.Scale = from + (1 - from) * Motion.ease(a, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			return a >= 1
		end, scale)
	end

	local function flash(f: Frame)
		if Motion.reduced() then
			return
		end
		Motion.run(function(t)
			local a = math.clamp(t / 0.35, 0, 1)
			f.BackgroundTransparency = 0.15 + 0.85 * a
			return a >= 1
		end, f)
	end

	-- round 27: the sky tag's words and picture, measured (sized automatically under a UIScale, tags cut their last letter)
	local function paintSky(e: SkyEvent)
		local name = string.upper(e.mutation)
		local times = `x{e.boost or 4}`
		local nameW = math.ceil(Kit.textWidth(name, 18, "Display"))
		local timesW = math.ceil(Kit.textWidth(times, 18, "Body"))
		Assets.Apply(skyPicture, if Assets.Has("sky_" .. e.id) then "sky_" .. e.id else "sky_GoldenHour")
		skyName.Text = name
		skyName.Size = UDim2.fromOffset(nameW + 2, TAG_H)
		local special = Theme.MutationGradients[name]
		skyNameGradient.Enabled = special ~= nil
		if special then
			skyNameGradient.Color = special
			skyName.TextColor3 = WHITE
		else
			skyName.TextColor3 = Kit.mutationText(e.color)
		end
		skyBoost.Text = times
		skyBoost.Position = UDim2.fromOffset(SKY_TEXT + nameW + 5, 0)
		skyBoost.Size = UDim2.fromOffset(timesW + 2, TAG_H)
		skyTag.Size = UDim2.fromOffset(SKY_TEXT + nameW + 5 + timesW + 12, TAG_H)
	end

	-- round 27: the ladder under the luck card's tags. layout() places it for one tag at most, as round 23 measured it
	-- (the tube clears the yellow tag by 6 to 9 px); a second tag (Lucky Boost and a sky event at once) moves its top down
	-- by that tag and its gap, so the tube clears the lower tag the same way, and the ladder ends where it did. During
	-- the entrance only the height and the top move (the slide owns x)
	local function placeLadder(atHome: boolean)
		if not laidOut then
			return
		end
		local top = ladderTop + math.max(tagsUnits - (TAG_TOP + TAG_H), 0) * u
		local units = math.max((ladderBottom - top) / u, 80)
		ladder.Size = UDim2.fromOffset(LADDER_W, units)
		ladder.Position = UDim2.fromOffset(if atHome then ladderX else ladder.Position.X.Offset, top)
		homes[ladder] = UDim2.fromOffset(ladderX, top)
		placeNames(units)
	end

	local function start(s: Start)
		biomes = s.biomes
		maxDepth = math.max(s.maxDepth, 1)
		recordDepth = s.record
		darkBands.Color = bandSequence(false)
		litBands.Color = bandSequence(true)
		for _, entry in names do
			entry.label:Destroy()
		end
		table.clear(names)
		for i, b in biomes do
			local label = Kit.text({ Name = "Name" .. i, Text = b.name, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -(TUBE_W + 22), (b.from + b.to) / 2 / maxDepth, 0), Size = UDim2.fromOffset(NAME_W, 24), TextSize = 19, Font = "Body", Stroke = 2.5, X = "right", ZIndex = 4, Parent = ladder })
			names[i] = { label = label, fits = true }
		end
		placeNames(ladder.Size.Y.Offset)
		bestNotch.Visible = recordDepth ~= nil and recordDepth > 0 and recordDepth <= maxDepth
		if recordDepth then
			bestNotch.Position = UDim2.fromScale(0.5, math.clamp(recordDepth / maxDepth, 0, 1))
			bestText.Text = `BEST {metres(recordDepth)}`
			bestTag.Size = UDim2.fromOffset(Kit.textWidth(bestText.Text, 20, "Display") + 28, 34)
		end
		shown = { biome = 0, level = 0, levels = 0, luck = "", tier = "-", name = "" }
		shownSky = ""
		fresh = true
		bestCovered = false
		-- round 27: the last drop's sky tag comes down with its pop (the first update() puts it up again while an event
		-- runs, and lays the tags and the ladder out for what it shows)
		skyTag.Visible = false
		if skyPopRun then
			skyPopRun.stop()
			skyPopRun = nil
		end
		skyTagPop.Scale = 1
		record.Visible = false
		catch.Visible = false
		skip.Visible = false
		lit.Visible = false
		gui.Enabled = true
		lines.Enabled = true
		entering += 1
		local mine = entering
		if Motion.reduced() then
			for f, h in homes do
				f.Position = h
			end
			return
		end
		Motion.run(function(t)
			if entering ~= mine then
				return true
			end
			local a = math.clamp(t / 0.3, 0, 1)
			local k = 1 - Motion.ease(a, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			for f, h in homes do
				local v = aways[f] or Vector2.zero
				f.Position = h + UDim2.fromOffset(v.X * k, v.Y * k)
			end
			return a >= 1
		end, gui)
	end

	-- 2026-12-17: whether the BEST tag on a line at viewport y would touch the animal's card or a sticker on its top edge.
	-- The card is centred on the bottom of this gui and grows upwards (layout); the lines gui is the whole viewport
	local function bestUnderCard(y: number): boolean
		if not catch.Visible then
			return false
		end
		local offset = lines.AbsolutePosition - gui.AbsolutePosition
		local k = catchFit.Scale
		local halfW = (catch.Size.X.Offset / 2 + CARD_OVER) * k
		local bottom = catch.Position.Y.Offset
		local top = bottom - (catch.Size.Y.Offset + CARD_OVER) * k
		local tagX = bestTag.Position.X.Offset + offset.X
		local tagY = y + offset.Y
		local tagHalf = (bestTag.Size.Y.Offset / 2 + 3) * u
		local middle = catch.Position.X.Offset
		return tagX + bestTag.Size.X.Offset * u > middle - halfW and tagX < middle + halfW and tagY + tagHalf > top and tagY - tagHalf < bottom
	end

	local function update(r: Reading)
		local levels = math.max(r.levels or 3, 1)
		if levels ~= shown.levels then
			buildSegments(levels)
			shown.levels = levels
			shown.biome = 0
		end
		local b = biomes[r.biome]
		local level = math.clamp(r.level, 1, levels)
		if b and r.biome ~= shown.biome then
			local first = shown.biome == 0
			shown.biome = r.biome
			for _, s in segs do
				s.back.BackgroundColor3 = b.chip:Lerp(DARK, 0.7)
				s.fill.BackgroundColor3 = b.chip:Lerp(WHITE, 0.12)
			end
			for i, entry in names do
				local here = i == r.biome
				entry.label.FontFace = if here then (Theme.Font :: any).Display else (Theme.Font :: any).Body
				entry.label.TextColor3 = if here then biomes[i].chip:Lerp(WHITE, 0.55) else Color3.fromRGB(236, 226, 212)
				-- the layer you are in gets the Display font at 21, stepped down to 18 for a long name (BLOSSOM VALLEY is 170
				-- at 21 against the 144-unit slot); one still too wide at 18 grows left past the slot by the few units it needs
				local size = if here then Kit.fitName(biomes[i].name, NAME_W - 3, 21, 18) else 19
				entry.label.TextSize = size
				entry.label.Size = UDim2.fromOffset(if here then math.max(NAME_W, math.ceil(Kit.textWidth(biomes[i].name, size, "Display")) + 3) else NAME_W, 24)
				entry.label.Visible = entry.fits or here
			end
			if not first then
				-- a new biome: the card "upgrades" with a pop
				pop(luckPop, 1.18, 0.4)
			end
		end
		-- the name and the level
		local text = if b then `{string.upper(b.name)}  <font color="{hex(Theme.Color.Coin)}">{roman(level)}</font>` else ""
		if text ~= shown.name then
			if shown.level ~= 0 and level > shown.level and segs[shown.level] then
				flash(segs[shown.level].flash)
			end
			shown.name = text
			shown.level = level
			nameLabel.Text = text
			-- as big as fits (28 units down to 20)
			local plain = if b then `{string.upper(b.name)}  {roman(level)}` else ""
			local size = 28
			while size > 20 and Kit.textWidth(plain, size, "Display") > TITLE_W - 24 do
				size -= 1
			end
			nameLabel.TextSize = size
		end
		for i, s in segs do
			local share = if i < level then 1 elseif i == level then math.clamp(r.through, 0, 1) else 0
			s.fill.Size = UDim2.fromScale(share, 1)
			s.fill.Visible = share > 0.02
		end
		-- round 23: a running boost's tag
		local boostLabel = r.boost
		boostTag.Visible = boostLabel ~= nil
		if boostLabel and boostText.Text ~= boostLabel then
			boostText.Text = boostLabel
			boostTag.Size = UDim2.fromOffset(math.ceil(Kit.textWidth(boostLabel, 18, "Body")) + 28, TAG_H)
		end
		-- round 27: a running sky event's tag, under Lucky Boost's when both run; it pops (0.3 s Back Out from 1.14, as the
		-- HUD's sky pill) when the event starts during the drop
		local ev = r.event
		local skyKey = if ev then `{ev.id}|{ev.mutation}|{ev.boost or 4}` else ""
		if skyKey ~= shownSky then
			local starts = ev ~= nil and shownSky == "" and not fresh
			shownSky = skyKey
			skyTag.Visible = ev ~= nil
			if ev then
				paintSky(ev)
			end
			if skyPopRun then
				skyPopRun.stop()
				skyPopRun = nil
			end
			if starts and not Motion.reduced() then
				skyPopRun = Motion.run(function(t)
					local a = math.min(t / 0.3, 1)
					skyTagPop.Scale = 1.14 - 0.14 * Motion.ease(a, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
					return a >= 1
				end, skyTag)
			else
				skyTagPop.Scale = 1
			end
		end
		-- round 27: both tags hang on one axis under the card: its middle, unless the widest tag would reach into the
		-- ladder's column (TAG_CLEAR); then the axis moves left just enough (Lucky Boost's 182-unit tag then overhangs the
		-- card's left edge by 20)
		local widest = math.max(if boostTag.Visible then boostTag.Size.X.Offset else 0, if skyTag.Visible then skyTag.Size.X.Offset else 0)
		local axis = math.ceil(math.max(LUCK_W / 2, TAG_CLEAR + widest / 2))
		boostTag.Position = UDim2.new(1, -axis, 1, TAG_TOP)
		skyTag.Position = UDim2.new(1, -axis, 1, TAG_TOP + (if boostTag.Visible then TAG_H + TAG_GAP else 0))
		local tags = (if boostTag.Visible then 1 else 0) + (if skyTag.Visible then 1 else 0)
		local reach = if tags == 0 then 0 else TAG_TOP + tags * TAG_H + (tags - 1) * TAG_GAP
		if reach ~= tagsUnits then
			tagsUnits = reach
			placeLadder(false)
		end
		fresh = false
		-- the luck: a small bump each time the number grows (at most every 0.12 s)
		local lt = luckText(r.luck)
		if lt ~= shown.luck then
			shown.luck = lt
			-- round 22c: a long number (the rainbow snack's x2,000) steps down so it stays on the card
			local size = 40
			while size > 28 and Kit.textWidth(lt, size, "Body") + Kit.textWidth(" LUCK", 22, "Body") > LUCK_W - 80 do
				size -= 2
			end
			luckValue.TextSize = size
			luckValue.Text = `{lt}<font size="22"> LUCK</font>`
			local now = Motion.now()
			if now - lastPulse > 0.12 then
				lastPulse = now
				pop(valuePop, 1.12, 0.14)
			end
		end
		setTier(r.tier)
		-- the ladder
		local share = math.clamp(r.depth / maxDepth, 0, 1)
		litTo(share)
		knob.Position = UDim2.fromScale(0.5, share)
		-- the lines
		lastFocusY = if r.focus then r.focus.Y + lines.AbsolutePosition.Y - gui.AbsolutePosition.Y else nil
		if r.focus then
			depthLine.Visible = true
			depthLine.Position = UDim2.fromOffset(0, r.focus.Y)
			local dt = metres(r.depth)
			if dt ~= depthText.Text then
				depthText.Text = dt
				depthTag.Size = UDim2.fromOffset(Kit.textWidth(dt, 22, "Body") + 30, 36)
			end
			local w = depthTag.Size.X.Offset * u
			local x = r.focus.X + 40 * u
			if x + w > lines.AbsoluteSize.X - 8 then
				x = r.focus.X - 40 * u - w -- no room right of the shovel: left of it
			end
			depthTag.Position = UDim2.new(0, x, 0.5, 0)
		else
			depthLine.Visible = false
		end
		if r.recordY then
			recordLine.Position = UDim2.fromOffset(0, r.recordY)
			-- on touch screens a line low on the screen puts its tag right of the move stick's corner
			local low = r.recordY > lines.AbsoluteSize.Y * 0.5
			bestTag.Position = UDim2.new(0, if touchUi and low then 170 else 14, 0.5, 0)
			bestCovered = bestCovered or bestUnderCard(r.recordY)
		end
		recordLine.Visible = r.recordY ~= nil and recordDepth ~= nil and not bestCovered
	end

	-- NEW RECORD! keeps off the shovel's depth tag (the shovel can be anywhere on the screen): above it when there is
	-- room under the title, else just below it
	local function placeRecord()
		local h = 80 * recordFit.Scale
		local y = recordHome
		local fy = lastFocusY
		if fy then
			local half = 18 * u + 6
			if y + h / 2 > fy - half and y - h / 2 < fy + half then
				local above = fy - half - h / 2 - 6
				-- below, it also clears the shovel's blade under its tag (about 40 units)
				y = if above - h / 2 >= recordTop then above else fy + half + h / 2 + 40 * u
			end
		end
		record.Position = UDim2.fromOffset(record.Position.X.Offset, y)
	end

	-- NEW RECORD!: stamps in (0.32 s Back Out from 0.4), stays, fades after 1.6 s; the gold line goes with it
	local function newRecord()
		placeRecord()
		recordIntent += 1
		local mine = recordIntent
		recordLine.Visible = false
		bestNotch.Visible = false
		record.Visible = true
		if recordSpin then
			recordSpin:Disconnect()
		end
		recordSpin = Kit.spin(recordBurst, Theme.Motion.sunburstSpeed * 1.6)
		if Motion.reduced() then
			recordPop.Scale = 1
			task.delay(1.6, function()
				if recordIntent == mine then
					record.Visible = false
				end
			end)
			return
		end
		Motion.run(function(t)
			if recordIntent ~= mine then
				return true
			end
			recordPop.Scale = 0.4 + 0.6 * Motion.ease(t / 0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			for i, sp in sparkles do
				local w = math.clamp((t - 0.12 - i * 0.07) / 0.5, 0, 1)
				local hump = Motion.hump(w)
				sp.ImageTransparency = 1 - hump
				sp.Size = UDim2.fromOffset(10 + 30 * hump, 10 + 30 * hump)
				sp.Rotation = w * 120
			end
			local fade = math.clamp((t - 1.6) / 0.25, 0, 1)
			recordPlate.BackgroundTransparency = fade
			recordWord.TextTransparency = fade
			recordBurst.ImageTransparency = 0.35 + 0.65 * fade
			for _, s in recordStrokes do
				s.stroke.Transparency = s.base + (1 - s.base) * fade
			end
			if fade >= 1 then
				record.Visible = false
				recordPlate.BackgroundTransparency = 0
				recordWord.TextTransparency = 0
				recordBurst.ImageTransparency = 0.35
				for _, s in recordStrokes do
					s.stroke.Transparency = s.base
				end
				return true
			end
			return false
		end, record)
	end

	local function card(c: Card?)
		bestCovered = false
		if not c then
			catch.Visible = false
			return
		end
		local rc = Theme.Rarity[c.rarity] or Theme.Rarity.Common
		local secret = c.rarity == "Secret"
		-- round 25 (D3): Secret, Divine and Celestial have a body and an edge of their own (Theme.RarityBody, RarityEdge)
		local special = Theme.RarityEdge[c.rarity]
		local body = Theme.RarityBody[c.rarity]
		local top = if body then body[1] else rc:Lerp(WHITE, 0.22)
		local bottom = if body then body[2] else rc:Lerp(Color3.fromRGB(30, 30, 50), 0.32)
		catchGradient.Color = ColorSequence.new(top, bottom)
		catchStroke.Color = if special then WHITE else Theme.Ink
		catchStroke.Thickness = if special then 4 else 3
		local old = catchStroke:FindFirstChildOfClass("UIGradient")
		if old then
			old:Destroy()
		end
		if special then
			Kit.new("UIGradient", { Color = special, Rotation = 45, Parent = catchStroke })
		end
		catchBurst.ImageColor3 = if special then WHITE else rc:Lerp(WHITE, 0.5)
		-- the name, as big as fits on one line (38 units down to 24). Round 25 (D3): the rare sizes make long names
		-- ("TITAN ALBINO CROCODILE" was cut at 24), so a name too long for one line goes on two (26 units down to 20)
		cardName = string.upper(c.name)
		local nameRoom = CATCH_W - 230
		local size = 38
		while size > 24 and Kit.textWidth(cardName, size, "Display") > nameRoom do
			size -= 1
		end
		local twoLines = Kit.textWidth(cardName, size, "Display") > nameRoom
		if twoLines then
			size = 26
			while size > 20 and Kit.textWidth(cardName, size, "Display") > nameRoom * 1.7 do
				size -= 1
			end
		end
		catchName.TextWrapped = twoLines
		catchName.TextSize = size
		catchName.Text = cardName
		catchName.Size = UDim2.new(1, -200, 0, if twoLines then 60 else 48)
		catchName.Position = UDim2.fromOffset(22, (if twoLines then 8 else 14) + math.floor(size * Kit.DisplayLift * 0.5 + 0.5))
		catchName.MaxVisibleGraphemes = -1
		-- the rarity in words on a ribbon in its colour
		local rtop = if secret then Color3.fromRGB(110, 80, 150) else rc:Lerp(WHITE, 0.08)
		local rbottom = if secret then Color3.fromRGB(40, 28, 60) else rc:Lerp(DARK, 0.4)
		rarityGradient.Color = ColorSequence.new(rtop, rbottom)
		rarityText.Text = string.upper(c.rarity)
		if mutationChip then
			mutationChip:Destroy()
			mutationChip = nil
		end
		if c.mutation then
			mutationChip = Kit.chip({ Parent = facts, Text = string.upper(c.mutation.name), Color = c.mutation.color, Height = 36, TextSize = 20, LayoutOrder = 2, ZIndex = 6 })
		end
		-- round 27: the sky helped: a catch whose mutation is the sky event's (the strike reply's drop.event) gets the
		-- event's picture on a small tunnel-brown badge over the mutation chip's top right corner. It overhangs only the
		-- chip's rounded end: the chip's words, the rarity ribbon, the name above, NEW! and the odds bar stay clear.
		-- Where it sits is worked out from the facts row (the chips size themselves, a frame later): the row starts at
		-- the facts frame, the rarity ribbon pads its word 14 a side, the row's gap is 8, Kit.chip pads 0.42 of its height
		-- a side, and the 36-unit chips are centred in the 38-unit row. Its centre is 4 right of the chip's end and 5
		-- under its top: its ink edge then clears the outline of the chip's last letter (that letter's 2 or 2.5 ink stroke
		-- counted) by 1.7 units or more and the luck pill above by 2; it reaches 20 past the chip's end
		if skyBadge then
			skyBadge:Destroy()
			skyBadge = nil
		end
		local ev = c.event
		local mutation = c.mutation
		-- round 27: the income pill (56 units and its words) grows leftwards from the stats column, at y 70 to 110 beside
		-- the facts row's 75 to 111, so its words step down from 24 to 18 (the HUD minimum) until it keeps 4 units clear of
		-- the row's right end: the badge's ink edge when the badge shows, else the chip's (round 25's cards could already
		-- meet the chip: Uncommon, Diamond, "+223.02K/s"). With no room for the badge even at 18 it stays off; the luck
		-- card's sky tag still names the event at the stop
		local incomeText = c.income or ""
		local rowRight = facts.Position.X.Offset + math.ceil(Kit.textWidth(string.upper(c.rarity), 21, "Display")) + 28
		if mutation then
			rowRight += 8 + math.ceil(Kit.textWidth(string.upper(mutation.name), 20, "Body")) + 2 * math.floor(36 * 0.42)
		end
		local badgeRight = rowRight + 4 + SKY_BADGE / 2 + 2
		local function incomeClears(right: number, size: number): boolean
			return incomeText == "" or CATCH_W - 16 - 56 - Kit.textWidth(incomeText, size, "Body") >= right + 4
		end
		local function incomeSize(right: number): number
			local s = 24
			while s > 18 and not incomeClears(right, s) do
				s -= 1
			end
			return s
		end
		local helped = mutation ~= nil and ev ~= nil and string.upper(mutation.name) == string.upper(ev.mutation)
		local incomeAt = incomeSize(if helped then badgeRight else rowRight)
		if helped and not incomeClears(badgeRight, incomeAt) then
			helped = false
			incomeAt = incomeSize(rowRight)
		end
		catchIncome.TextSize = incomeAt
		if helped and ev then
			local chipTop = facts.Position.Y.Offset + 1
			local badge = Kit.frame({ Name = "SkyBadge", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(rowRight + 4, chipTop + 5), Size = UDim2.fromOffset(SKY_BADGE, SKY_BADGE), BackgroundColor3 = WHITE, ZIndex = 8, Parent = catchFace })
			Kit.round(badge)
			Kit.stroke(badge, 2)
			Kit.gradient(badge, Theme.Color.BodyTop, Theme.Color.BodyBottom)
			Kit.image(if Assets.Has("sky_" .. ev.id) then "sky_" .. ev.id else "sky_GoldenHour", { Name = "Picture", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(SKY_BADGE, SKY_BADGE), ZIndex = 9, Parent = badge })
			skyBadge = badge
			if not Motion.reduced() then
				-- it stamps on as the card lands (0.2 s Back Out from 1.6), before the luck tag
				local stamp = Kit.new("UIScale", { Name = "Stamp", Parent = badge })
				badge.Visible = false
				Motion.run(function(t)
					-- the next card() destroys this badge, which ends its run
					if not badge.Parent then
						return true
					end
					local k = (t - 0.24) / 0.2
					if k < 0 then
						return false
					end
					badge.Visible = true
					stamp.Scale = 1.6 - 0.6 * Motion.ease(math.clamp(k, 0, 1), Enum.EasingStyle.Back, Enum.EasingDirection.Out)
					return k >= 1
				end, catch)
			end
		end
		catchLuck.Text = `{luckText(c.luck)} LUCK`
		catchLuck.TextSize = if c.luck >= 1000 then 22 else 26 -- round 22c: "x2,000 LUCK" keeps clear of the chips
		incomePill.Visible = c.income ~= nil
		catchIncome.Text = c.income or ""
		newTag.Visible = c.new == true
		packTag.Visible = c.goes == "pack"
		-- round 25 (D3): the odds bar, and the luck tag stamped on its right end
		luckTagIntent += 1
		if luckTag then
			luckTag:Destroy()
			luckTag = nil
		end
		local odds = c.oneIn or ""
		local hasOdds = odds ~= ""
		catch.Size = UDim2.fromOffset(CATCH_W, if hasOdds then CATCH_H + ODDS_ADD else CATCH_H)
		oddsBar.Visible = hasOdds
		if hasOdds then
			local tagW = 0
			local tagText = c.tag or ""
			if tagText ~= "" then
				-- Kit.luckTag: the level's colour (Theme.LuckTags), a measured width
				local tag, w, level = Kit.luckTag({ Text = tagText, Level = c.tagLevel, Position = UDim2.new(), Parent = catchPopFrame, ZIndex = 9 })
				tagW = w
				tag.Position = UDim2.new(1, 8 - tagW / 2, 0, CATCH_H - 6 + ODDS_BAR / 2)
				local stamp = Kit.new("UIScale", { Name = "Stamp", Parent = tag })
				luckTag = tag
				if not Motion.reduced() then
					-- it stamps on after the card has landed (0.22 s Back Out from 1.9), then the two rarest rock
					local mine = luckTagIntent
					tag.Visible = false
					Motion.run(function(t)
						if luckTagIntent ~= mine or not tag.Parent then
							return true
						end
						local k = (t - 0.34) / 0.22
						if k < 0 then
							return false
						end
						tag.Visible = true
						stamp.Scale = 1.9 - 0.9 * Motion.ease(math.clamp(k, 0, 1), Enum.EasingStyle.Back, Enum.EasingDirection.Out)
						if k >= 1 and level >= 3 then
							Kit.rock(tag, 4, 1.5)
						end
						return k >= 1
					end, catch)
				end
			end
			oddsText.Text = odds
			oddsText.TextColor3 = if tagW > 0 then Theme.Color.Coin else WHITE
			-- as big as fits beside the tag (30 units down to 22)
			local room = CATCH_W - 24 - 46 - 8 - (if tagW > 0 then tagW - 8 + 10 else 0)
			local osize = 30
			while osize > 22 and Kit.textWidth(odds, osize, "Body") > room do
				osize -= 1
			end
			oddsText.TextSize = osize
		end
		skip.Visible = false
		catch.Visible = true
		if recordLine.Visible and bestUnderCard(recordLine.Position.Y.Offset) then
			bestCovered = true
			recordLine.Visible = false
		end
		if Motion.reduced() then
			catchPop.Scale = 1
			catchPopFrame.Position = UDim2.fromScale(0.5, 0.5)
			return
		end
		-- it rises out of the bottom and pops (0.32 s Back Out)
		catchIntent += 1
		local mine = catchIntent
		Motion.run(function(t)
			if catchIntent ~= mine then
				return true
			end
			local e = Motion.ease(t / 0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			catchPop.Scale = 0.82 + 0.18 * e
			catchPopFrame.Position = UDim2.new(0.5, 0, 0.5, 60 * (1 - math.clamp(t / 0.32, 0, 1)))
			return t >= 0.32
		end, catch)
	end

	local function cardLetters(n: number)
		catchName.MaxVisibleGraphemes = if n < 0 or n >= #cardName then -1 else math.max(n, 0)
	end

	local function stop()
		gui.Enabled = false
		lines.Enabled = false
		record.Visible = false
		catch.Visible = false
		skip.Visible = false
		depthLine.Visible = false
		recordLine.Visible = false
		if recordSpin then
			recordSpin:Disconnect()
			recordSpin = nil
		end
		entering += 1
		recordIntent += 1
		catchIntent += 1
	end

	-------------------------------------------------------------------- layout
	local function layout(p: Device.Profile)
		u = p.hud
		touchUi = p.touch
		local area = gui.AbsoluteSize
		local edge = math.floor(10 * math.max(u, 1))
		local phone = p.kind == "phone"
		local small = math.min(p.viewport.X, p.viewport.Y) <= 500
		-- the title: phones in the top bar row's free middle (54 px of it); bigger screens under the row
		if phone then
			titleFit.Scale = math.min(u, (TOPBAR - 4) / TITLE_H)
			title.Position = UDim2.fromOffset(area.X / 2, 2)
		else
			titleFit.Scale = u
			title.Position = UDim2.fromOffset(area.X / 2, TOPBAR + 6)
		end
		-- the luck card: the top right corner (phones: in the top bar row's right end, which Roblox leaves free)
		luckFit.Scale = u
		local luckTop = if phone then 6 else TOPBAR + 6
		luck.Position = UDim2.fromOffset(area.X - edge, luckTop)
		-- the ladder: under the luck card down to above the jump button (touch) or SKIP (mouse); the shovel knob
		-- overhangs the tube's ends by half its size
		local top = luckTop + LUCK_H * u + 14 + KNOB / 2 * u
		local bottom: number
		if p.touch then
			local jumpTop = area.Y - (if small then 90 else 210)
			bottom = jumpTop - 14 - KNOB / 2 * u
		else
			bottom = area.Y - edge - SKIP_H * u - 16 - KNOB / 2 * u
		end
		ladderFit.Scale = u
		-- round 27: placeLadder sizes it (a second tag under the luck card moves its top down)
		ladderX, ladderTop, ladderBottom = area.X - edge, top, bottom
		laidOut = true
		placeLadder(true)
		-- SKIP: left of the jump button on touch screens (where the compact DIG sits), else the bottom right corner
		skipFit.Scale = u
		if p.touch then
			local jumpRight, jumpBottom, jumpSize = if small then 95 else 170, if small then 90 else 210, if small then 70 else 120
			skip.Position = UDim2.fromOffset(area.X - (jumpRight + 16), area.Y - (jumpBottom - jumpSize))
		else
			skip.Position = UDim2.fromOffset(area.X - edge, area.Y - edge)
		end
		-- NEW RECORD! over the upper middle; the card at the bottom middle (between the move stick and the jump button)
		-- no wider than the room between the luck card and its mirror on the left (the iPhone 7 reached the card)
		recordFit.Scale = math.min(u, (area.X - 2 * (LUCK_W * u + edge + 12)) / 420)
		-- under the title, above where the fall camera keeps the shovel (at 0.32 it covered the shovel's depth tag)
		recordHome = math.max(area.Y * 0.24, (if phone then TOPBAR else TOPBAR + 6 + TITLE_H * u) + 60 * u)
		recordTop = (if phone then 2 + TITLE_H * titleFit.Scale else TOPBAR + 6 + TITLE_H * u) + 6
		record.Position = UDim2.fromOffset(area.X / 2, recordHome)
		placeRecord()
		-- touch screens: no wider than the room between the move stick's corner and the jump button (the iPhone 7's HUD
		-- scale drew it 7 px into the stick's corner)
		local room = area.X
		if p.touch then
			local side = math.max(if small then 150 else 220, if small then 95 else 170)
			room = area.X - 2 * (side + 12)
		end
		-- and clear of the ladder (its names reach in from the right edge: the biggest phone's card met them)
		room = math.min(room, 2 * (area.X - edge - LADDER_W * u - 12 - area.X / 2))
		catchFit.Scale = math.min(u, room / CATCH_W)
		catch.Position = UDim2.fromOffset(area.X / 2, area.Y - edge - 6 * u)
		depthFit.Scale = u
		bestFit.Scale = u
		-- where each readout rests, and where it slides in from: the title from above, the card and the ladder from the
		-- right edge
		homes[title] = title.Position
		homes[luck] = luck.Position
		homes[ladder] = ladder.Position
		aways[title] = Vector2.new(0, -(TITLE_H * titleFit.Scale + 24))
		aways[luck] = Vector2.new(LUCK_W * u + edge + 24, 0)
		aways[ladder] = Vector2.new(LADDER_W * u + edge + 24, 0)
	end

	buildSegments(3)
	gui.Enabled = false
	lines.Enabled = false

	return {
		start = start,
		update = update,
		newRecord = newRecord,
		setSkip = function(on: boolean)
			skip.Visible = on
		end,
		skipped = skipped,
		card = card,
		cardLetters = cardLetters,
		stop = stop,
		layout = layout,
	}
end

return DropHud
