--!strict
-- Dig for Animals: ArtConfig
-- Install: ReplicatedStorage/Game/ArtConfig (ModuleScript)
--
-- Every number and colour for the LOOK of the world (Phase 3). Gameplay
-- numbers stay in GameConfig; nothing here changes an outcome.
-- Style (decision Q14, 2026-11-25): a voxel brick/stud world, soft cartoon
-- animals. Bricks use the engine's built-in Studs surface, so no texture ids
-- are needed. Each layer has one dominant hue (three shades for variation)
-- and one accent no other layer uses (vault: World Composition and Set
-- Dressing; palette discipline from the lihfolk-worldbuilding skill).
-- Status: run in Studio (Phase 3 and the Candy look; 2026-11-26: DigFx off while digging, Hints, Shaft and SmashFx). Boulder looks past Pebble Pile and Chalk Rock not seen.
-- Values added or changed by the fixes of 2026-11-26 (Shaft recordZ, recordLabelGap, labelOut, labelDistance; Camera; Coax; Held; Odds; Hints markerOffset from the top, markerSize, refusalSeconds, rechargeFrom, diveBannerSeconds; SmashFx floatFrom, labelGap; Animals portraitWarmFrames): run in Studio on desktop the same evening. The phone-tuned ones (Hints markerOffset and markerSize, the Held countdown line, Camera.exitFrom's side) not seen on a phone; Shaft.labelDistance (still 400) not seen from the deck.

local ArtConfig = {}

ArtConfig.Seed = 20261125 -- the cliff dressing is the same in every server

-- Raised bricks on the cliff face: a grid of brick cells; each cell gets a
-- raised brick with this chance. Studs, so sizes are whole studs.
ArtConfig.Brick = {
	width = 8,
	height = 4,
	relief = 1, -- how far a raised brick stands out of the face
	density = 0.16,
	edgeSteps = 3, -- jagged layer edges: up to this many brick rows of the lower layer reach up
}

-- One entry per GameConfig layer id. shades: base colours (slabs use the
-- first, raised bricks pick any); accent: this layer's own glow or detail.
ArtConfig.Layers = {
	GrassRoots = { shades = { { 122, 86, 56 }, { 108, 75, 48 }, { 138, 98, 64 } }, back = { 62, 44, 30 }, accent = { 160, 118, 76 }, props = "Roots", count = 22 },
	ClayBurrows = { shades = { { 212, 122, 62 }, { 196, 110, 54 }, { 226, 140, 80 } }, back = { 110, 60, 30 }, accent = { 92, 46, 24 }, props = "Tunnels", count = 14 },
	StoneCaves = { shades = { { 132, 136, 142 }, { 116, 120, 126 }, { 150, 154, 160 } }, back = { 66, 68, 74 }, accent = { 92, 94, 100 }, props = "Stalactites", count = 18 },
	HiddenLake = { shades = { { 54, 104, 168 }, { 46, 92, 152 }, { 66, 122, 186 } }, back = { 24, 46, 84 }, accent = { 90, 240, 220 }, props = "Algae", count = 40 },
	CrystalCaverns = { shades = { { 112, 76, 166 }, { 98, 66, 150 }, { 130, 92, 184 } }, back = { 50, 32, 84 }, accent = { 130, 255, 235 }, accent2 = { 245, 140, 255 }, props = "Crystals", count = 16 },
	DinoValley = { shades = { { 64, 122, 70 }, { 54, 108, 62 }, { 78, 138, 84 } }, back = { 30, 60, 34 }, accent = { 255, 176, 40 }, props = "Ferns", count = 16 },
	MagmaCore = { shades = { { 128, 40, 30 }, { 108, 32, 26 }, { 150, 52, 36 } }, back = { 52, 18, 16 }, accent = { 255, 140, 40 }, props = "Lava", count = 12 },
}

ArtConfig.Grass = {
	top = { 92, 160, 80 }, -- muted: saturation belongs on the cliff and interactables, not the ground
	side = { 76, 140, 66 },
	lip = 2, -- studs the grass edge hangs over the cliff face
	tuftChance = 0.35,
}

-- The ant-farm case: a thick, bright frame around the whole cliff face, so the
-- cross-section reads as a display case from far away (the hero landmark).
ArtConfig.Frame = {
	color = { 250, 196, 64 },
	thickness = 8,
	depth = 4,
}

ArtConfig.Floor = { color = { 30, 14, 12 }, glow = { 255, 96, 24 } }

-- Plots on the plateau.
ArtConfig.Plot = {
	rim = { 150, 150, 158 }, -- stone ring around the shaft mouth
	winch = { 140, 96, 60 },
	rope = { 230, 210, 160 },
	smashPad = { 120, 120, 128 },
	sign = { 150, 104, 66 },
	burrow = { 90, 60, 40 },
}

-- The setting around the cliff (WorldDress): canyon walls on both sides so the
-- face sits inside a bigger cliff, a canyon floor below, a viewing deck in
-- front reached by a bridge, and the hub on the plateau behind the plots.
ArtConfig.Canyon = {
	wallWidth = 100, -- studs each side wall reaches out past the frame
	setBack = 6, -- side walls sit this far behind the face, so the frame stands out
	floorColor = { 70, 128, 72 },
	groundSize = 2000,
	hills = 9,
	rock = { 96, 88, 86 },
	-- Round 2 of the art review: the face read as a flat slab on a plane. The side walls now fade towards rock
	-- (so the framed face is the brightest, most saturated thing in view) and step forward and down in buttresses.
	wallFade = 0.5, -- 0 = wall keeps the layer colours, 1 = plain rock
	buttresses = 3,
	buttressForward = 28, -- studs each buttress steps towards the viewer
	buttressDrop = 26, -- studs each buttress top sits below the one behind it
	apron = { 150, 116, 82 }, -- packed-dirt floor in front of the face
	apronDepth = 150,
	layerSign = { width = 21, height = 6, down = 9, board = { 52, 40, 36 } }, -- one name board per layer, each side of the frame
	lipShade = 0.4, -- how dark the strip under the grass lip is (a painted contact shadow; phones draw no shadows)
}

-- Burrow rooms on the cliff face, to the right of each shaft. One wide gallery per row with a lane per animal,
-- so animals never overlap (round 2 of the art review: three 4-stud animals did not fit a 12-stud room).
ArtConfig.Rooms = {
	width = 24, -- studs; shaft edge + fromShaft + width must stay short of the next shaft (plot spacing 40, shaft 12)
	height = 7,
	perRow = 1,
	gapX = 1,
	gapY = 2,
	fromShaft = 3,
	fromTop = 9, -- studs from the surface down to the centre of the first row
	reserveDepth = 130, -- studs below the surface kept clear of cliff decoration, for rooms and halls
	hallHeight = 12, -- a row that holds showpieces is this tall
	hallPerRow = 2, -- showpieces side by side in a hall
	hall = { wall = { 92, 70, 84 }, trim = { 250, 196, 64 }, floor = { 70, 56, 66 } },
	laneMargin = 0.3,
	labelDistance = 90, -- name and income labels show inside this range; the halo carries rarity further out
	haloFrom = 3, -- rarity rank (3 = Rare) that gets a halo
	haloScale = 1.15,
	haloTransparency = 0.5,
}

ArtConfig.Deck = {
	z = -190, -- in front of the face: far enough out to see several layers at once
	width = 140,
	depth = 24,
	bridgeX = -200, -- the bridge runs along the top of the left canyon wall, then out
	bridgeWidth = 10,
	plank = { 196, 150, 96 },
	rail = { 150, 104, 66 },
}

ArtConfig.Hub = {
	z = 80, -- centre of the hub, behind the plots
	stations = {
		{ id = "Gear", title = "GEAR SHOP", x = -55, size = { 18, 12, 14 }, wall = { 90, 150, 230 }, roof = { 240, 90, 70 }, opens = "Shop" },
		{ id = "Snacks", title = "SNACK STAND", x = 0, size = { 14, 9, 10 }, wall = { 250, 220, 120 }, roof = { 250, 120, 60 }, opens = "Shop" },
		{ id = "Rebirth", title = "REBIRTH SHRINE", x = 55, size = { 16, 14, 16 }, wall = { 160, 100, 220 }, roof = { 255, 220, 90 }, opens = "Rebirth" },
	},
	boards = {
		{ title = "TOP DIGGERS", note = "Leaderboards arrive in Phase 4", x = -30 },
		{ title = "CODES", note = "Codes arrive in Phase 5", x = 30 },
	},
	boardZ = 115,
	promptDistance = 12,
	path = { 214, 196, 160 }, -- light paths from the plots to the plaza
	plazaRadius = 34,
	bushes = 18,
	flowers = { { 255, 120, 140 }, { 255, 220, 90 }, { 150, 190, 255 } },
}

-- The animals (soft cartoon models made in Blender, decision Q14). One MeshPart per animal id lives in
-- ReplicatedStorage.<folder>; clients clone them. Until a model exists the game draws a plain cube instead.
ArtConfig.Animals = {
	folder = "AnimalModels", -- the soft cartoon set (decision Q14, superseded)
	-- The first folder that exists in ReplicatedStorage wins: the voxel set (Max's direction of 2026-11-25) once
	-- it is imported, the soft set until then.
	folders = { "VoxelAnimals", "AnimalModels" },
	-- Showpieces: the really rare animals are big voxel sculptures, not scaled-up pets. Longest side in studs at
	-- Normal size. They stand in halls (ArtConfig.Rooms), facing out of the cliff.
	showpieces = { AlbinoCrocodile = 11, DiamondRhino = 10, TRex = 11, Phoenix = 10, CoreDragon = 13 },
	showpieceMax = 15, -- with a Big or Huge size roll
	popMax = 6, -- a caught animal pops out of its den no bigger than this (the shaft is 12 studs wide)
	breathe = 0.12, -- studs a showpiece rises and falls as it stands
	size = 3.4, -- studs: a Common's longest side is scaled to this (2.7 read as too small in the council review)
	rarityScale = { Common = 1, Uncommon = 1.06, Rare = 1.12, Epic = 1.2, Legendary = 1.32, Mythic = 1.45, Secret = 1.6 },
	maxSize = 5.6, -- nothing grows past this (burrow rooms are 7 studs tall)
	yaw = 0, -- degrees: turns a model so its face points the way it walks. 0 = the imported models face Roblox's front (-Z), measured after the first import
	towardViewer = 0.55, -- 0 = animals walk in pure side view, 1 = always face the viewer
	hopHeight = 0.45,
	hopsPerSecond = 2.2,
	revealSpin = 50, -- degrees per second in the reveal card
	popSeconds = 0.9, -- how long a caught animal shows at its den before it goes into the cage
	-- The reveal portrait stays see-through until its model's content has loaded and it has drawn this many frames,
	-- so it never pops in empty, then grey, then coloured (seen 2026-11-26).
	portraitWarmFrames = 2,
	-- How each mutation looks (its colour comes from GameConfig.Mutations). "tint" keeps the painted texture and
	-- multiplies it, so the face stays; a material drops the texture and turns the animal into a statue of that
	-- material. Measured in Studio: light-blue tints over warm animals go muddy, so ice and diamond use materials.
	mutationLooks = {
		Muddy = { tint = true },
		Frozen = { material = "Ice", reflectance = 0.1 },
		Golden = { material = "Foil", reflectance = 0.25 },
		Neon = { material = "Neon" },
		Diamond = { material = "Glass", transparency = 0.2, reflectance = 0.35 },
		Rainbow = { tint = true },
	},
}

-- The ground under everything: checker tiles laid over the big ground parts (the base part is one colour, thin
-- plates of a darker shade cover every other cell). 0 = no tiles.
ArtConfig.Ground = {
	tile = 0, -- studs: plateau, canyon wall tops and the apron
	farTile = 0, -- studs: the green beyond the apron
	farWidth = 960, -- studs of far ground that get tiles (whole tiles are used)
	farDepth = 480,
	shade = 0.1, -- how much darker the second tile colour is
}

-- Stepped teeth of grass hanging from every grass edge. chance 0 = none.
ArtConfig.Drip = { chance = 0, maxRows = 2, width = 4 }

-- Block trees: a trunk and three stacked slabs. Counts per place; 0 = none.
ArtConfig.Trees = {
	wings = 0, -- on top of each canyon wall
	buttress = 0, -- on each buttress step
	floor = 0, -- on the far ground, each side of the apron
	plateau = 0, -- along the side edges of the hub
	trunk = { 124, 78, 46 },
	leaves = { { 70, 190, 60 }, { 56, 170, 52 }, { 96, 210, 72 } },
	floorScale = { 1.6, 2.6 }, -- far trees are bigger so they read from the deck
}

-- Flat block clouds behind the cliff. count 0 = none.
ArtConfig.Clouds = { count = 0, above = 70, spread = 160, color = { 255, 255, 255 } }

-- The lighting recipe, applied by the server when the world is built (vault: Stylized Lighting Recipes, "recipes
-- as data"). These base values are the Phase 3 round-2 look.
ArtConfig.Lighting = {
	clockTime = 15,
	latitude = -20,
	brightness = 2.7,
	ambient = { 96, 98, 122 },
	outdoorAmbient = { 132, 138, 166 },
	shadowSoftness = 0.15,
	atmosphere = { density = 0.17, offset = 0.15, haze = 0.6, glare = 0.1, color = { 214, 222, 236 }, decay = { 176, 196, 224 } },
	grade = { contrast = 0.08, saturation = 0.15, brightness = 0.02 },
	bloom = { intensity = 0.5, size = 24, threshold = 1.6 },
}

-- The shovel in every player's right hand (client only). Angles in degrees.
ArtConfig.Shovels = {
	-- The models are the stud shovels of 2026-12-02 (art/shovels_stud): each client builds the ones it needs from
	-- ReplicatedStorage.<package> (ShovelBuild and one Data module per GameConfig.Shovels id) and keeps them in
	-- ReplicatedStorage.<folder>. A model already in that folder under the shovel's id is used as it is.
	package = "StudShovels",
	folder = "ShovelTemplates",
	-- The per-tier auras in ShovelFxConfig were made for the old shovels (flames on tiers 19 to 21 and so on) and
	-- do not fit the new ones. Off until new effects are made (Max, 2026-12-02: "just the models ... vfx later").
	auras = false,
	-- Carried upright in front of the body, the arm raised by the character's own stock "tool held" pose.
	holdPitch = 14, -- how far the blade leans forward
	holdShift = 0.25, -- studs the hand sits above the model's grip point (toward the top of the handle)
	-- Fallback when a character has no such pose (arm hanging): blade down beside the leg.
	hangPitch = 28,
	hangShift = 0.35,
	-- A character's own Animate script stops every playing animation when it starts, which can be just after the
	-- shovel was put in the hand: the arm pose is checked this often (seconds) and raised again when it is gone.
	poseCheck = 0.2,
	-- Characters come in many sizes and the shovels are long. When the tip would sit lower than this many studs above
	-- the feet (a small character's hand is lower: measured 0.2 studs under the ground at height scale 0.9), the
	-- shovel slides up through the hand until it clears, so the hand holds the handle a little lower.
	tipClear = 0.1,
	fitSlide = 2.2, -- the most it may slide, in studs
	swingSeconds = 0.22,
	-- How far the shovel turns at the top of a dig swing, in degrees. Below zero the blade swings out in front of the
	-- player; above zero it is pulled back under the body. It was 38 for the short shovels of 2026-11-26. With a long
	-- shovel that drags the blade back through the right leg (measured: tip 0.6 studs behind the body's middle), so
	-- the blade now goes forward.
	swingPitch = -30,
	swingLift = 0.6, -- studs the shovel rises, then drops, in a swing
	swingEmit = 0.5, -- each effect on the shovel bursts this fraction of its per-second rate on a swing (when it has no EmitCount)
	floatSpin = 0.9, -- radians per second the floating pieces circle the handle
	floatBob = 0.08, -- studs they bob up and down
}

-- Effects that a DIG triggers. Max, 2026-11-26: "remove all vfx when digging because that will be annoying", so
-- every one is off. The code and recipes stay (ShovelFx, ShovelStrike, ShovelFxConfig), so any of them can come back
-- by flipping one line. Not affected: the shovel's look in the hand (its idle aura), the swing animation, the dig
-- sound, the layer banner and its sounds, and the catch and reveal celebrations.
ArtConfig.DigFx = {
	groundHits = false, -- each shovel's own hit where the blade lands (ShovelFxConfig .hit)
	powerStrikes = false, -- every Nth swing a big strike with a pillar, flash and camera shake (ArtConfig.Strikes)
	swingBurst = false, -- the shovel's aura particles burst on each swing
	swingTrail = false, -- a streak behind the blade while it swings
	swingShake = false, -- a small camera shake on every swing (0.3 studs for 0.07 s, up to 4 times a second)
	debris = false, -- dirt chunks thrown up from the shaft floor on each swing
	layerBreakFx = false, -- screen flash and sparkle on digging into a new layer (its banner and sound stay)
}

-- The dirt in every shaft (ShaftController) and the line that marks how deep the owner may dig.
ArtConfig.Shaft = {
	plugSpeed = 40, -- studs per second the dirt surface slides down while digging
	plugUpFactor = 6, -- it slides up this many times faster (the shaft refilling after a dive)
	-- A downward Depth jump bigger than this snaps the dirt at once: the ride down to a chosen layer. Every ride is
	-- at least one layer (64 studs); digging moves at most about 0.5 studs a swing (1.5 for a burst of 3).
	snapStuds = 8,
	rideWaitSeconds = 1, -- the longest the client waits for the server's Depth before the ride animation starts
	limit = { color = { 72, 72, 84 }, height = 1.2, labelGap = 9 }, -- the Dig Limit line at the floor of the deepest open layer
	-- The Personal Record rod stands this far out of the face (z), in front of the Dig Limit bar (z -0.3), so the two
	-- never share a face when the record equals the limit (bug 11, seen 2026-11-26).
	recordZ = -0.7,
	recordLabelGap = 9, -- studs from the shaft's edge to the Record label (right of the shaft, seen from the front)
	-- Both cliff labels are offset in world space and pulled this far out of the face toward the viewer, so a turned
	-- camera no longer pushes them into the cliff. More than Brick.relief, so raised bricks never cover them.
	labelOut = 1.5,
	-- The Record and Dig Limit labels show within this many studs. From the viewing deck (about 205 studs) a turned
	-- camera still dips the far edge of a label into the face; a value under about 200 hides them there (Max's call).
	labelDistance = 400,
}

-- The normal camera after a dive (DiveController). Without a set angle it inherits the dive camera's direction and
-- sits inside the winch frame, behind the post (seen 2026-11-26).
ArtConfig.Camera = {
	diveZ = -46, -- the dive camera's z: out in front of the cliff face, looking at the shaft side-on
	restoreZoom = 16, -- studs behind the character when the normal camera returns
	-- Where the camera starts, from the character, when the normal camera returns: to its left (+x, the burrow-arch
	-- side), up and toward the cliff. The character is set down facing the plateau and its boulder (+z), so the view
	-- looks past its shoulder. Not -x: there the plot sign's name label sat in front of the head on phones.
	exitFrom = { 12, 5, -8 },
}

-- The coax ring (DiveController): a circle shrinking onto the snack. Inside the timing window it turns green and
-- thick, so "now" reads from its shape as well as its colour. It is drawn above the snack, so the late half of the
-- window shows too. fill = the circle's background transparency.
ArtConfig.Coax = {
	ring = { color = { 255, 255, 255 }, thickness = 5, fill = 0.85 },
	now = { color = { 90, 235, 110 }, thickness = 10, fill = 0.7 },
	snack = { 255, 150, 40 },
	snackNow = { 255, 236, 120 }, -- the snack brightens to this inside the window
}

-- The burrow-full panel (BurrowController). Animals from a haul that did not fit wait GameConfig.Burrow.heldSeconds
-- for a choice; the panel counts down from the deadline the server sends.
ArtConfig.Held = {
	warnFrom = 10, -- seconds left: the countdown turns red
	timerColor = { 235, 235, 245 },
	warnColor = { 255, 110, 100 },
	refreshSeconds = 0.2, -- how often the countdown line is redrawn (text only)
	expiredBannerSeconds = 3, -- "Time's up! The <animal> was let go: +N coins" (several at once: a running total)
	expiredColor = { 255, 220, 90 },
	rowHeight = 34, -- pixels per choice row
	rowGap = 4,
	textSize = 16,
	scrollBar = 6, -- pixels
}

-- The odds panel (HudController). A rarity colour too dark to read on the panel (Secret is near-black) gets a light
-- outline; minContrast is the WCAG contrast ratio against the panel below which that happens.
ArtConfig.Odds = {
	minContrast = 3,
	darkRowStroke = { color = { 235, 235, 245 }, thickness = 1 }, -- about 7 % of the 15 px rows (vault: UIStroke on Text)
}

-- Training feedback (not digging, so not covered by DigFx).
ArtConfig.TrainFx = {
	layerOpenSparkle = true, -- one sparkle at your boulder when Dig Power opens a new layer (no flash, no shake)
	sparkleChips = 16,
}

-- Onboarding hints for the "train to dig deeper" rule.
ArtConfig.Hints = {
	-- Studs above the TOP of your boulder for the TRAIN marker, and its size in pixels. Together they keep it clear of
	-- the name label (SmashFx.labelGap) through the bob and, on a phone, below the Dig Power bar at the top of the
	-- screen (a higher marker slid under that bar; the old 140 x 44 box touched the name label).
	markerOffset = 4.5,
	markerSize = { 120, 32 },
	bobStuds = 0.5,
	bobSeconds = 1,
	flashSeconds = 2, -- how long the picker shows "train to N Dig Power" after pressing ">" at the deepest open layer
	etaRoundSeconds = 5, -- the boulder's "opens in about N s" rounds up to this
	etaMinutesFrom = 60, -- from this many seconds on, it says minutes
	etaOverSeconds = 1800, -- from this many seconds on, it says "over N min"
	autoHintSessions = 3, -- "Smashing by itself! Press E to stop" for this many smashing sessions a visit
	betterBoulderFrom = 300, -- an ETA longer than this (seconds) adds "a better boulder makes it faster" when one is affordable
	refusalSeconds = 2, -- a refused dive start ("Catch your breath first.") stays on the prompt this long; presses wait too
	-- Seconds: a longer wait than this is the early-rope lock, shown as "Lantern recharging: N s". Keep it above the
	-- normal wait after a dive (about GameConfig.Dive.cooldownSeconds + 0.3 s once the client is back to Idle).
	rechargeFrom = 2,
	diveBannerSeconds = 1.5, -- "Diving to <layer>  -  using your <snack>"
}

-- The boulder at each Boulder Smash station, by GameConfig.Smash.boulders id (looks only; restyle freely in the art
-- pass). Sizes stop at 6.4 studs so a player standing on top stays inside the 10-stud station radius.
ArtConfig.Boulders = {
	Clod = { material = "Ground", size = 5.0 },
	Pebbles = { material = "Pebble", size = 5.1 },
	Chalk = { material = "Limestone", size = 5.2 },
	Granite = { material = "Granite", size = 5.3 },
	Marble = { material = "Marble", size = 5.4 },
	Basalt = { material = "Basalt", size = 5.5 },
	Obsidian = { material = "Glass", size = 5.6 },
	Jade = { material = "Ice", size = 5.7 },
	Meteorite = { material = "Metal", size = 5.8, light = 10 },
	Comet = { material = "Foil", size = 6.0, light = 12 },
	Starfall = { material = "Neon", size = 6.2, light = 14 },
	Nebula = { material = "Neon", size = 6.4, light = 16 },
}

-- Boulder Smash feedback (training, not digging, so DigFx does not cover it). Your own smashes: chunks, a shake of
-- the rock and a quieter sound; other players' smashes: fewer chunks and no sound. No camera shake.
ArtConfig.SmashFx = {
	chunks = 2, -- chunks per smash of your own boulder
	otherChunks = 1, -- per smash of another player's boulder
	crackChunks = 10,
	otherCrackChunks = 6,
	chunkLife = 0.9, -- seconds
	shakeSeconds = 0.08,
	shakeStuds = 0.3,
	regrowPerSecond = 12, -- studs per second a cracked boulder grows back
	maxChunks = 48, -- chunks alive at once, all boulders together
	fxBeyond = 140, -- other players' smash effects are skipped this far from the camera
	soundScale = 0.6, -- your smash sound's volume, x the Smash sound
	floatSeconds = 0.5, -- the "+N" over your boulder
	-- It starts floatFrom studs above the rock's top (negative = on the rock's upper face) and rises floatRise. Keep
	-- floatFrom + floatRise at or below 0, so it never reaches the name label labelGap studs above the top (bug 2).
	floatFrom = -2,
	floatRise = 2,
	labelGap = 2, -- studs from the rock's top to the "<name>'s <boulder>" label
	popFrom = 0.6, -- a new boulder grows from this share of its size...
	popSeconds = 0.35, -- ...over this long
	sparkleChips = 14,
	lightBrightness = 1.5, -- for boulders with a light
	labelDistance = 45, -- the "<name>'s <boulder>" sign over each station shows within this many studs
	haloScale = 1.3, -- the hold-to-start halo grows to this size
	noteSeconds = 1.5, -- short notes ("Keep holding to start smashing")
	pendingSeconds = 2, -- how long the button trusts its own start/stop before the server's state arrives
	upgradeFlash = 0.25,
}

-- The power strike (client only, cosmetic): every Nth dig swing is a big hit in the style of an anime ability.
-- Off while ArtConfig.DigFx.powerStrikes is false (then `every` below has no effect).
-- Each band of shovels has its own recipe; tiers 1-9 get a plain heavy earth hit. Colours are { r, g, b }.
--   main / hot / dark   the element colour, its white-hot core, and a saturated dark for contrast
--   pillar              the column that shoots up the shaft
--   bolts               lightning arcs;  rings  shock rings;  pool  a glowing disc on the floor
--   rocks / chunks      the ring of rocks that erupts, and the bits thrown out (rockGlow = some of them glow)
--   spikes              crystal, bone or star-metal blades that erupt;  shards  dark blades that spin away
--   puffs               toon smoke balls, going from puffFrom to puffTo
--   flames, embers, drops, glitter   particle bursts
ArtConfig.Strikes = {
	every = 8, -- every Nth swing is a power swing; 0 = never
	contact = 0.5, -- the strike lands this far through the swing (0-1)
	swingBoost = 1.7, -- a power swing lifts and leans this much more than a normal one
	shake = { seconds = 0.32, studs = 0.8 }, -- camera shake for the player who struck
	flash = 0.16, -- strength of the screen flash for the player who struck
	sound = "Smash",
	life = 2, -- seconds until everything is cleaned up
	rise = 0.09, -- seconds the pillar takes to shoot up
	gravity = 70, -- studs per second squared on flying chunks
	lightRange = 14,
	lightBrightness = 2.2,
	popSize = 5, -- studs across of the white-hot ball on the contact frame
	streaks = 7, -- thin lines that race up round the pillar
	boltWidth = 0.55,
	boltSegments = 5,
	boltSway = 0.17, -- how jagged an arc is, as a fraction of its length
	boltFrame = 0.05, -- seconds between re-draws of an arc
	boltFlickers = 4,
	tierStep = 0.12, -- each shovel in a band strikes this much bigger than the one before
	rainbowTier = 24,
	maxFull = 3, -- more strikes than this at once play the lite version
	liteBeyond = 110, -- studs from the camera: lite version (pillar, rings, arcs, light)
	cullBeyond = 320, -- studs from the camera: nothing
	earthScale = { 0.62, 0.035 }, -- tiers 1-9: size = first + tier * second
	-- The 3D layers of a strike, per band. Smoke, fire, sparks and lightning are drawn by ShovelFx (ShovelFxConfig)
	-- in each shovel's own colours; main / hot / dark here are only used when a caller passes no palette.
	earth = {
		main = { 255, 240, 200 }, hot = { 255, 255, 255 }, dark = { 96, 64, 40 },
		rings = 1, rocks = 7, chunks = 7,
	},
	bands = {
		[4] = { -- Hidden Lake: a water spout
			main = { 40, 205, 225 }, hot = { 232, 255, 255 }, dark = { 14, 62, 128 },
			pillar = { height = 15, radius = 1.15 }, rings = 3, pool = true, rocks = 5, chunks = 4,
		},
		[5] = { -- Crystal Caverns: crystals erupt
			main = { 172, 108, 246 }, hot = { 236, 255, 250 }, dark = { 54, 24, 112 },
			pillar = { height = 13, radius = 1 }, rings = 2, rocks = 4, chunks = 8, rockColor = { 150, 92, 226 }, rockGlow = true,
			spikes = 9, spikeColors = { { 172, 108, 246 }, { 240, 150, 255 }, { 120, 76, 214 } }, spikeNeon = true,
		},
		[6] = { -- Dino Valley: amber and bone
			main = { 255, 122, 10 }, hot = { 255, 242, 190 }, dark = { 92, 50, 16 },
			pillar = { height = 12, radius = 1.1 }, rings = 2, pool = true, rocks = 7, chunks = 8,
			spikes = 6, spikeColors = { { 238, 230, 208 }, { 214, 202, 172 } }, spikeNeon = false,
		},
		[7] = { -- Magma Core: a pillar of fire
			main = { 255, 106, 16 }, hot = { 255, 238, 170 }, dark = { 74, 16, 8 },
			pillar = { height = 18, radius = 1.5 }, rings = 3, pool = true,
			rocks = 9, chunks = 10, rockColor = { 46, 38, 42 }, rockGlow = true, shards = 7,
		},
		[8] = { -- Beyond the Core: star light
			main = { 255, 240, 170 }, hot = { 255, 255, 255 }, dark = { 30, 42, 124 },
			pillar = { height = 22, radius = 1.3 }, rings = 4, pool = true, rocks = 5, chunks = 6, rockColor = { 34, 46, 110 }, shards = 7,
			spikes = 6, spikeColors = { { 30, 42, 124 }, { 240, 230, 204 } }, spikeNeon = true,
		},
	},
}

-- LOOKS. "Earthy" is everything above, unchanged (Phase 3, round 2). "Candy" is the bright stud simulator look
-- Max asked for on 2026-11-25 (see the style study in the vault): saturated ground and layers, checker tiles,
-- grass drips, block trees and clouds, brighter light. A look only overrides values; switch back with this one line.
ArtConfig.Look = "Candy"

local LOOKS: { [string]: { [string]: any } } = {
	Earthy = {},
	Candy = {
		Grass = { top = { 98, 212, 64 }, side = { 74, 178, 52 } },
		Ground = { tile = 16, farTile = 32 },
		Drip = { chance = 0.55 },
		Trees = { wings = 7, buttress = 2, floor = 9, plateau = 5 },
		Clouds = { count = 9 },
		Canyon = { floorColor = { 92, 206, 66 }, rock = { 150, 98, 62 }, wallFade = 0.45, apron = { 226, 182, 116 } },
		Layers = {
			GrassRoots = { shades = { { 156, 104, 60 }, { 138, 90, 50 }, { 176, 120, 72 } }, back = { 84, 54, 32 } },
			ClayBurrows = { shades = { { 242, 142, 62 }, { 226, 124, 48 }, { 252, 164, 88 } }, back = { 140, 72, 30 } },
			StoneCaves = { shades = { { 150, 160, 180 }, { 132, 142, 164 }, { 172, 182, 202 } }, back = { 78, 84, 100 } },
			HiddenLake = { shades = { { 44, 130, 228 }, { 36, 112, 204 }, { 70, 156, 244 } }, back = { 22, 56, 120 } },
			CrystalCaverns = { shades = { { 152, 88, 232 }, { 132, 72, 208 }, { 174, 112, 246 } }, back = { 66, 36, 120 } },
			DinoValley = { shades = { { 56, 178, 88 }, { 44, 156, 74 }, { 78, 200, 108 } }, back = { 26, 84, 42 } },
			MagmaCore = { shades = { { 216, 56, 42 }, { 190, 42, 34 }, { 238, 80, 52 } }, back = { 84, 22, 18 } },
		},
		Lighting = {
			clockTime = 14,
			brightness = 3,
			ambient = { 120, 124, 150 },
			outdoorAmbient = { 160, 166, 190 },
			atmosphere = { density = 0.1, offset = 0.1, haze = 0.2, glare = 0, color = { 214, 226, 240 }, decay = { 180, 200, 230 } },
			grade = { contrast = 0.1, saturation = 0.28, brightness = 0.03 },
			bloom = { intensity = 0.6, size = 24, threshold = 1.5 },
		},
	},
}

-- Named keys merge; lists (colours, shade lists) are replaced whole.
local function merge(into: any, from: any)
	for key, value in from do
		if type(value) == "table" and type(into[key]) == "table" and #value == 0 then
			merge(into[key], value)
		else
			into[key] = value
		end
	end
end
merge(ArtConfig, LOOKS[ArtConfig.Look] or {})

return ArtConfig
