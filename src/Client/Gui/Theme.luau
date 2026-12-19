--!strict
-- Dig for Animals: Gui/Theme
-- Install: StarterPlayerScripts/Client/Gui/Theme (ModuleScript)
--
-- Every colour, font, size and timing of the GUI drafts (2026-12-01). Screens read
-- from here; nothing in a screen hard-codes a colour.
--
-- Style: the "dig journal" look. Max's references (2026-12-01): a field-journal index
-- (parchment notebook, taped labels, found stamps, locked silhouettes) and a shop with an
-- orange header, a dark body and bright product cards. Conventions only: our own names,
-- layouts and ornaments (gold stud rivets, paw-and-spade pattern, the ten biome colours).
-- Button anatomy, outlines and motion follow the vault's UI Style and Build Guide and
-- UI Motion and Interaction notes; phone rules (12 px text, 44 px taps, 8 px gaps) follow
-- "Responsive UI for Phone Tablet Console and PC".
-- Round 13 (2026-12-02): the "dig site" look Max asked for ("more dig themed", decor round the
-- panels, more life). Every panel is a slice of ground: grass on top, soil round the edge, a dark
-- dug-out tunnel for a body, a wooden sign for the title, gems in the bottom layer. The dark body
-- colours (BodyTop, BodyBottom, BodyCard) turned from navy to tunnel brown, so the HUD's dark plates
-- follow. Motion numbers for the open ("dig up"), close ("sink") and the idle decor are below.
-- Status: drafts, built and captured in the UI preview place only; not in the game.

local Theme = {}

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

-- One dark ink for every outline: warm enough for the orange crate, dark enough for navy.
Theme.Ink = rgb(34, 22, 30)
Theme.White = rgb(255, 255, 255)

Theme.Font = {
	Display = Font.new("rbxasset://fonts/families/LuckiestGuy.json"), -- titles, buttons, stamps
	Body = Font.new("rbxasset://fonts/families/FredokaOne.json"), -- labels and numbers (the game's font since Phase 3)
	Hand = Font.new("rbxasset://fonts/families/PatrickHand.json"), -- notes written in the journal
}

-- A face colour pair (top and bottom of the gradient) plus the darker lip a brick button stands on.
export type Swatch = { top: Color3, bottom: Color3, lip: Color3 }

Theme.Swatch = {
	Green = { top = rgb(140, 238, 74), bottom = rgb(54, 186, 42), lip = rgb(30, 118, 32) },
	Red = { top = rgb(255, 110, 96), bottom = rgb(228, 50, 50), lip = rgb(150, 26, 34) },
	Blue = { top = rgb(102, 204, 255), bottom = rgb(36, 138, 240), lip = rgb(20, 84, 172) },
	Purple = { top = rgb(206, 128, 255), bottom = rgb(142, 66, 228), lip = rgb(88, 34, 158) },
	Yellow = { top = rgb(255, 238, 100), bottom = rgb(255, 196, 40), lip = rgb(198, 128, 18) },
	Orange = { top = rgb(255, 190, 70), bottom = rgb(244, 128, 30), lip = rgb(176, 80, 16) },
	Grey = { top = rgb(184, 188, 198), bottom = rgb(132, 136, 150), lip = rgb(84, 88, 102) },
	Dark = { top = rgb(70, 76, 108), bottom = rgb(46, 50, 78), lip = rgb(26, 28, 48) },
} :: { [string]: Swatch }

Theme.Color = {
	-- the crate frame round every panel
	CrateTop = rgb(255, 186, 66),
	CrateBottom = rgb(240, 126, 30),
	CrateRim = rgb(178, 84, 20),
	-- the dark body of the shop and other lists: a dug-out tunnel (navy until round 12)
	BodyTop = rgb(66, 47, 37),
	BodyBottom = rgb(41, 29, 24),
	BodyCard = rgb(88, 64, 50),
	Section = rgb(255, 204, 70),
	-- round 13: the dig site round every panel
	SoilTop = rgb(132, 88, 55),
	SoilBottom = rgb(92, 59, 39),
	Topsoil = rgb(70, 44, 29), -- the darker band behind the title sign
	WoodTop = rgb(232, 172, 106),
	WoodBottom = rgb(184, 118, 64),
	WoodLip = rgb(122, 72, 38),
	Nail = rgb(96, 92, 104),
	Rope = rgb(214, 178, 118),
	Lantern = rgb(255, 196, 92),
	Trench = rgb(30, 21, 17), -- progress tracks and wells dug into the body
	-- the journal
	LeatherTop = rgb(222, 126, 50),
	LeatherBottom = rgb(170, 82, 30),
	Paper = rgb(252, 240, 214),
	PaperLine = rgb(226, 204, 166),
	PaperInk = rgb(88, 58, 40),
	PaperFaint = rgb(150, 120, 90),
	Tape = rgb(255, 232, 140),
	Stamp = rgb(222, 52, 52),
	-- HUD
	Coin = rgb(255, 214, 72),
	Income = rgb(120, 230, 90),
	Luck = rgb(120, 230, 90),
	Power = rgb(255, 160, 70),
	Locked = rgb(58, 48, 54),
}

-- Rarity colours: the game's own (GameConfig.Rarities), repeated here so the GUI drafts run
-- without the game modules. Secret is near black in the game; its chips get a rainbow edge.
Theme.Rarity = {
	Common = rgb(190, 190, 190),
	Uncommon = rgb(96, 200, 96),
	Rare = rgb(80, 150, 240),
	Epic = rgb(170, 100, 240),
	Legendary = rgb(250, 180, 50),
	Mythic = rgb(240, 70, 90),
	Secret = rgb(30, 30, 30),
	-- round 25 (D3, 2026-12-05): the two tiers above Secret (GameConfig.Rarities)
	Divine = rgb(255, 240, 160),
	Celestial = rgb(120, 220, 255),
}
Theme.RarityOrder = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret", "Divine", "Celestial" }

-- Round 25: the three rarest tiers get an edge of their own, a gradient on a white stroke: Secret's rainbow (as
-- before), Divine's gold and white, Celestial's sky, white and violet.
Theme.RarityEdge = {
	Secret = ColorSequence.new({
		ColorSequenceKeypoint.new(0, rgb(255, 90, 90)),
		ColorSequenceKeypoint.new(0.33, rgb(255, 220, 80)),
		ColorSequenceKeypoint.new(0.66, rgb(90, 220, 255)),
		ColorSequenceKeypoint.new(1, rgb(220, 110, 255)),
	}),
	Divine = ColorSequence.new({
		ColorSequenceKeypoint.new(0, rgb(255, 196, 56)),
		ColorSequenceKeypoint.new(0.3, rgb(255, 252, 226)),
		ColorSequenceKeypoint.new(0.62, rgb(255, 170, 40)),
		ColorSequenceKeypoint.new(1, rgb(255, 246, 190)),
	}),
	Celestial = ColorSequence.new({
		ColorSequenceKeypoint.new(0, rgb(80, 214, 255)),
		ColorSequenceKeypoint.new(0.35, rgb(255, 255, 255)),
		ColorSequenceKeypoint.new(0.68, rgb(150, 120, 255)),
		ColorSequenceKeypoint.new(1, rgb(90, 240, 220)),
	}),
} :: { [string]: ColorSequence }
-- ... and a card body of their own (top, bottom): Secret's dark violet, Divine's gold, Celestial's sky into night
Theme.RarityBody = {
	Secret = { rgb(86, 66, 112), rgb(30, 22, 42) },
	Divine = { rgb(255, 222, 110), rgb(160, 98, 28) },
	Celestial = { rgb(112, 204, 255), rgb(36, 42, 108) },
} :: { [string]: { Color3 } }

-- Round 25: the catch's luck tags, in GameConfig.Roll.tags' order (LUCKY!, SUPER LUCKY!, INSANE!, IMPOSSIBLE!): the
-- swatch of each level (the last: gold with a rainbow edge) and the level of the four default texts (Kit.luckTag).
Theme.LuckTags = { "Green", "Blue", "Purple", "Yellow" }
Theme.LuckTagLevel = { ["LUCKY!"] = 1, ["SUPER LUCKY!"] = 2, ["INSANE!"] = 3, ["IMPOSSIBLE!"] = 4 } :: { [string]: number }

-- Round 25: the rare sizes' colours (GameConfig.Sizes: Massive, Colossal, Titan), for the Odds panel and tags.
-- Round 26: named SizeColor (as Theme.Size the table below replaced it, so the colours were nil).
Theme.SizeColor = {
	Massive = rgb(255, 150, 60),
	Colossal = rgb(240, 84, 84),
	Titan = rgb(178, 112, 255),
} :: { [string]: Color3 }

-- The ten biomes of the world brief (decision W4 names). chip = the colour of its tab and
-- banner, picked from its palette in art/world/biome_palettes.json. 5, 7 and 9 had placeholders
-- until bible v003 (2026-12-02) gave them real palettes; their chips are now their walls' colours.
Theme.Biomes = {
	{ id = "BlossomValley", name = "Blossom Valley", chip = rgb(240, 106, 154) },
	{ id = "CrystalFalls", name = "Crystal Falls", chip = rgb(47, 184, 160) },
	{ id = "WaferCliffs", name = "Wafer Cliffs", chip = rgb(232, 168, 90) },
	{ id = "GlowCircuit", name = "Glow Circuit", chip = rgb(42, 155, 232) },
	{ id = "SudsySprings", name = "Sudsy Springs", chip = rgb(134, 227, 184) }, -- mint wall #86E3B8
	{ id = "EmberCore", name = "Ember Core", chip = rgb(240, 96, 42) },
	{ id = "UpsideOutback", name = "Upside Outback", chip = rgb(238, 166, 124) }, -- sandstone wall #EEA67C
	{ id = "StarSide", name = "Star Side", chip = rgb(91, 107, 214) },
	{ id = "CheddarMoon", name = "Cheddar Moon", chip = rgb(255, 207, 63) }, -- cheese wall #FFCF3F
	{ id = "VoidIsles", name = "Void Isles", chip = rgb(155, 72, 214) },
}

-- Shovel bands: three shovels per band, eight bands; a card takes its band's colour.
Theme.ShovelBands = {
	{ name = "Garden", top = rgb(150, 230, 110), bottom = rgb(60, 170, 70) },
	{ name = "Clay", top = rgb(255, 170, 110), bottom = rgb(210, 96, 50) },
	{ name = "Stone", top = rgb(190, 200, 214), bottom = rgb(110, 122, 142) },
	{ name = "Lake", top = rgb(110, 210, 255), bottom = rgb(36, 120, 220) },
	{ name = "Crystal", top = rgb(214, 150, 255), bottom = rgb(126, 64, 220) },
	{ name = "Dino", top = rgb(255, 214, 96), bottom = rgb(214, 136, 30) },
	{ name = "Magma", top = rgb(255, 130, 70), bottom = rgb(190, 34, 34) },
	{ name = "Star", top = rgb(255, 150, 230), bottom = rgb(120, 80, 255) },
}

-- Sizes are design units: one unit is one pixel at scale 1. Device.luau picks the scale.
Theme.Size = {
	stroke = 3, -- ink outline on buttons and cards
	strokeHeavy = 4, -- panel frames
	textStroke = 2.5, -- outline round white text
	corner = 12,
	lip = 6, -- how far a brick button's face stands above its lip
	minText = 12, -- smallest drawn text in pixels, after scaling (phone rule)
	minTap = 44, -- smallest drawn tap target in pixels (48 for HUD buttons)
	panelHeight = 430, -- every panel is designed at this height and scaled to the screen
	-- round 20 (Max's reference: the main action as a big button in the bottom middle, with its key): DIG in the
	-- hub and at the pit is 268 x 92 in the bottom centre. While digging, at the boulder and during the dig bar it
	-- is the compact 132 x 88 at the bottom right of rounds 17-19, so those screens keep their approved places.
	digW = 268,
	digH = 92,
	digSmallW = 132,
	digSmallH = 88,
}

Theme.Motion = {
	hoverScale = 1.06,
	pressScale = 0.93,
	pressTime = 0.07,
	releaseTime = 0.16,
	-- round 13: a panel rises out of the ground (scale and a short climb, Back Out) with a burst of
	-- dirt from its bottom edge, and sinks back on close (faster, Quad In, no overshoot)
	openFrom = 0.86,
	openTime = 0.30,
	openRise = 36, -- units the panel climbs while it opens
	closeTo = 0.92,
	closeTime = 0.14,
	closeSink = 22,
	-- 2026-12-18 (Max: "they just spawn in"): the dim and the hole's walls behind a panel fade in as it opens and out
	-- as it closes (Kit.backdrop)
	dimIn = 0.18,
	dimOut = 0.14,
	blur = 12, -- background blur while a panel is open
	sunburstSpeed = 18, -- degrees per second behind featured cards
	badgeRock = 8, -- degrees a notification badge rocks either way
	-- idle decor (runs only while the panel is on screen; off under Reduced Motion)
	decorPop = 0.22, -- grass tufts pop up after the panel lands
	stagger = 0.04,
	tuftSway = 4, -- degrees either way
	tuftPeriod = 2.4,
	lanternSwing = 5, -- degrees either way at rest
	lanternKick = 14, -- extra swing right after the panel lands, dying away
	lanternPeriod = 2.6,
	glintEvery = 3.2, -- a gem in the bottom layer sparkles this often
	peekEvery = 7.5, -- an animal pops out of the grass this often (screens with room above)
	shineEvery = 3.6, -- a shine sweeps across a featured button
	burstCount = 12,
	burstLife = 0.65,
	-- round 13, part 2 (RobloxDev UI library): shop art floats (Jump's HoverBob 6 px over a 1.4 s
	-- half-cycle; Break's 2.5 degree sway over 4.6 s), only while its card is in view
	floatAmp = 5,
	floatPeriod = 2.8,
	floatSway = 2.5,
	floatSwayPeriod = 4.6,
}

-- UI sound slots (round 13, part 2), each played once at the moment it names. No ids yet: our own
-- or licensed sounds come with the wiring. Test stand-ins from the RobloxDev UI library are listed
-- in the vault note (GUI Drafts, round 13); they belong to other places and never ship.
--   open, close   a panel rises or sinks         click     a button is pressed
--   reveal        the reward bursts out           land      a reward lands on its counter (pitch
--                                                           1.00, +0.12 a landing, up to 2.20)
Theme.Sounds = {
	open = nil :: string?,
	close = nil :: string?,
	click = nil :: string?,
	reveal = nil :: string?,
	land = nil :: string?,
	dig = nil :: string?, -- round 14: the DIG button's press (a spade into soil)
	strike = nil :: string?, -- round 15: the dig bar is pressed (the first shovel strike)
	perfect = nil :: string?, -- round 15: a PERFECT! strike
	guideDone = nil :: string?, -- round 30: a guide step is done (the check stamp)
	guideEnd = nil :: string?, -- round 30: the guide's last line
	banner = nil :: string?, -- launch: a server announcement drops in (Announce: a rare find, a breakthrough, a sky event)
}
Theme.SoundGain = { open = 0.8, close = 0.6, click = 0.7, reveal = 0.8, land = 0.7, dig = 0.8, strike = 0.9, perfect = 0.8, guideDone = 0.7, guideEnd = 0.8, banner = 0.8 }

-- Round 15: how the dig bar's results look (words and colours), by zone id. The zone edges, what each
-- result gives and the bar's timing are gameplay numbers (the server judges the press): they live in
-- GameConfig.DigBar (the scripting session's, 2026-12-02) and reach DigCharge through start(). Max asked
-- for Perfect, Good and Bad; GREAT! is the suggested fourth. An id with no style here draws grey.
Theme.DigZoneStyles = {
	Bad = { word = "BAD", color = rgb(255, 96, 76), low = rgb(232, 60, 52), high = rgb(255, 128, 64) },
	Good = { word = "GOOD!", color = rgb(255, 204, 64), low = rgb(255, 160, 54), high = rgb(255, 214, 70) },
	Great = { word = "GREAT!", color = rgb(176, 236, 72), low = rgb(204, 232, 74), high = rgb(150, 228, 76) },
	Perfect = { word = "PERFECT!", color = rgb(80, 230, 112), low = rgb(104, 226, 100), high = rgb(70, 214, 120) },
}

-- Round 15: the dig bar's own motion (seconds), presentation only
Theme.Motion.digRise = 0.30 -- the bar rises out of its mound
Theme.Motion.digHold = 0.75 -- the result stays up this long before the bar sinks

-- Round 30: the first-minute guide (Guide.luau). Its gold is the section yellow (the glove's cuff is the same), and a
-- finished step's ring is the green button's top. Every guide ring has an ink edge: gold alone is 1.0-1.8:1 on the
-- orange DIG and the green and yellow buttons; with the ink it is 6.6:1 or more.
Theme.Color.Guide = Theme.Color.Section
Theme.Color.GuideDone = Theme.Swatch.Green.top
Theme.Color.GuideDim = Color3.fromRGB(12, 8, 6) -- round 30: the spotlight's dim (the panels' backdrop dim)
-- The tap: one press a beat (the DIG ring's rhythm), in units and seconds. On the dig bar the beat is the bar's own
-- swing instead, and the contact lands as the marker reaches contactH (inside PERFECT).
Theme.Motion.guide = {
	beat = 1.6, -- one press every beat
	approach = 0.30, -- Back In from `travel` out to the button (its dip is the wind-up)
	travel = 18, -- units between the fingertip at rest and on the button
	hold = 0.10, -- the press is held this long
	release = 0.16, -- the squash springs back (Back Out)
	lift = 0.32, -- Sine Out back to rest
	squashAlong = 0.90, -- the glove's size along the finger at the contact (set at once, no tween)
	squashAcross = 1.06,
	ringFrom = 4, -- the ring born on the contact: units round the target's box
	ringTo = 30,
	ringTime = 0.50,
	halo = 5, -- the still outline round the target
	splashFrom = 10, -- the fingertip's splash (units across)
	splashTo = 32,
	splashTime = 0.24,
	enterFrom = 0.6, -- the hand's entrance: scale, and units further out
	enterOut = 40,
	exitTo = 0.85,
	exitOut = 16,
	glideMin = 0.2, -- a new target: the hand glides over (seconds, by the distance)
	glideMax = 0.4,
	settle = 0.3, -- a better spot must stay better this long before the hand moves there
	better = 1.0, -- by this much (the spot search's cost)
	searchHz = 4,
	contactH = 0.97, -- the dig bar: the hand touches DIG as the marker reaches this height
	size = 88, -- the glove (units; times the HUD fit)
	panelSize = 80, -- on a panel's button
	-- round 30 (Max: "make the screen a little faded and cut out the faded part for where the players should press"):
	-- the spotlight. The dim's transparency at full, its fade in and out (seconds), and how long the hole takes to
	-- glide to a new target
	dim = 0.5,
	dimIn = 0.25,
	dimOut = 0.14,
	spotGlide = 0.2,
}

-- Christmas 2026 (2026-12-18): a season's look, by its id in GameConfig.Seasons. The Odds panel draws a season's event
-- animals under a sign with this name, each row with a striped band (base under stripe) and an edge in `stripe`; the
-- Index's event section uses the name. A season without a row here gets Default.
Theme.Season = {
	Christmas2026 = { name = "CHRISTMAS 2026", base = rgb(255, 255, 255), stripe = rgb(214, 18, 40) },
	Default = { name = "EVENT ANIMALS", base = rgb(255, 236, 170), stripe = rgb(240, 150, 30) },
} :: { [string]: { name: string, base: Color3, stripe: Color3 } }

-- Round 22c: the rainbow, one sequence for the Rainbow mutation's chips and coins and the Robux rainbow snack.
Theme.Rainbow = ColorSequence.new({
	ColorSequenceKeypoint.new(0, rgb(240, 72, 72)),
	ColorSequenceKeypoint.new(0.2, rgb(255, 154, 46)),
	ColorSequenceKeypoint.new(0.4, rgb(255, 216, 58)),
	ColorSequenceKeypoint.new(0.6, rgb(95, 208, 74)),
	ColorSequenceKeypoint.new(0.8, rgb(63, 140, 240)),
	ColorSequenceKeypoint.new(1, rgb(163, 91, 232)),
})
-- Mutations drawn in a gradient instead of their one config colour, by upper-case name (the game-code chat,
-- 2026-12-02: Neon became hot pink (255, 40, 200), next to Rainbow's pink fallback (255, 90, 200), so Rainbow is drawn
-- as a rainbow; its config colour stays only as a fallback).
Theme.MutationGradients = {
	RAINBOW = Theme.Rainbow,
} :: { [string]: ColorSequence }

-- Round 27 (sky events): how a chip (Kit.chip, Kit.chipEdge) keeps its shape and its words on every surface it sits on
-- (the tunnel body, the brown cards, the wooden cards, paper, the rarity plates, the catch cards). Its fill is its colour
-- shaded from white at the top to `shade` at the bottom (the gradient multiplies). "Luminance" is the colour's relative
-- luminance (sRGB, 0 black to 1 white); a rainbow is judged by its darkest and its palest keypoint.
--   dark fill   luminance under rimBelow (Muddy 0.093, Shadow 0.045): on the tunnel body, the brown cards and the
--               Secret catch card the ink edge does not show and the fill melts into the surface, so a light rim,
--               `rim` units, runs inside the ink edge, in the chip's own colour lifted (Kit.mutationText: Shadow's
--               rim (168, 120, 240), Muddy's (240, 174, 109)). Only on the mutation chips (`mutations`, by upper-case
--               name): a dark rarity, queue or state chip (Secret, the Shop's darkened rarities, Plot Full's
--               "1 OF n") keeps its approved look unless its screen passes Rim = true. Cosmic (0.21, 0.136 at its
--               shaded bottom) needs none: on a brown card it is close in luminance (1.70) but a vivid violet on brown
--               (colour difference 91 in CIELAB) and its ink edge stands 3.1 against its fill
--   pale fill   luminance over paleAbove (Frozen 0.67, Golden 0.63, Toxic 0.62, Electric 0.78, Diamond 0.81, the
--               rainbow's yellow 0.71; also the Divine and Celestial chips): the white words read by their ink edge
--               alone, so it is the house's 2.5 (Theme.Size.textStroke) instead of 2
-- The colour itself never changes: it is the mutation's identity.
Theme.Chip = {
	shade = rgb(205, 205, 215), -- the bottom of the fill's gradient (multiplies the colour)
	rimBelow = 0.12,
	paleAbove = 0.58,
	rim = 2, -- the rim's thickness in units, inside the chip's 2-unit ink edge
	rimTransparency = 0.15,
	stroke = 2, -- the words' ink stroke
	paleStroke = Theme.Size.textStroke, -- ... on a pale fill
	minText = 17, -- the words' size when the caller gives none, at least (the panel minimum; a HUD chip passes 18 or more)
	-- the chips that may get the rim: the eleven mutations (GameConfig.Mutations), by upper-case name; since 2026-12-18
	-- also Christmas 2026's Peppermint (214, 18, 40), which rolls only under the Snowfall sky event (luminance 0.15, over
	-- rimBelow: no rim, like Lava; listed so it is known as a mutation chip)
	mutations = {
		MUDDY = true,
		FROZEN = true,
		GOLDEN = true,
		LAVA = true,
		TOXIC = true,
		NEON = true,
		ELECTRIC = true,
		DIAMOND = true,
		SHADOW = true,
		RAINBOW = true,
		COSMIC = true,
		PEPPERMINT = true,
	} :: { [string]: boolean },
}

return Theme
