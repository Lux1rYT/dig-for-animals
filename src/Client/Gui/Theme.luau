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
}
Theme.RarityOrder = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret" }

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
}
Theme.SoundGain = { open = 0.8, close = 0.6, click = 0.7, reveal = 0.8, land = 0.7, dig = 0.8, strike = 0.9, perfect = 0.8 }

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

return Theme
