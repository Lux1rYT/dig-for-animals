--!strict
-- Dig for Animals: RareFxConfig
-- Install: ReplicatedStorage/Game/RareFxConfig (ModuleScript)
--
-- Every number for the rare-find effects and the shovel fanfare (client only, cosmetic; nothing here changes an
-- outcome). Learned on 2026-11-30 from eight showcase clips Max sent (aura reveals from RNG games, auras round a
-- character, a black hole, a fire burst, a fish-aura pass in a bright fishing game). Max: "the vfx arent supposed to
-- look like that because my game isnt an anime or fighting game". So the clips give the METHOD (a timeline of
-- layers, a ground circle, orbiting rings and bits, a light pillar, rising streaks, a title card, escalation by
-- rarity) and this game gives the LOOK (bright candy colours, voxel cubes, dark outlines, white cores).
--
--   Tiers     how rare a find must be ("1 in N") for each size of reveal and aura
--   Reveal    what each tier's reveal plays (Nice .. Impossible); the last two are short cinematics
--   Aura      what a rare animal wears while it is on show
--   Themes    colours and motifs; picked by mutation, then species, then rarity
--   Shovel    the equip burst, the gleam on a held shovel and the "NEW SHOVEL!" card (no dig effects: Max, 2026-11-26)
-- Colours are { r, g, b }. Times are seconds, sizes studs unless named otherwise.
-- Status: run in Studio 2026-11-30 (published place, Play, test stage tools/studio/rare_fx_lab.luau). Not wired into the game yet.

local C = {}

-- "Voxel": the effects are built from studded bricks, cube rings, pixel stars and square particles, to match the
-- stud/voxel animals (Max, 2026-11-30: "were going to remodel all animals to stud/voxel ... tweak the look first").
-- "Smooth": round 1's look (thin rings, smooth sparkles, round confetti).
-- Max, later on 2026-11-30: "The vfx shouldnt be voxel" -> Smooth. (The tiered reveals and auras of RareFx are
-- superseded by AnimalReveal; this switch still styles the shovel equip and purchase card.)
C.Look = "Smooth"

---------------------------------------------------------------------------------------------------------------------
-- How rare a find is. "1 in N" = 1 / (the species' chance at the digger's luck: the number on the reveal card)
--   x 1 / (the mutation's chance), when the animal has a mutation
--   x 1 / (the size's chance), when its size is listed here
-- A plain Secret Core Dragon is about 1 in 333; a Rainbow one about 1 in 166,667; a Huge Rainbow one 1 in 5.5 million.
---------------------------------------------------------------------------------------------------------------------
C.TraitSizes = { Big = true, Huge = true }
-- true: the species' chance is its BASE chance in its layer (no luck), so the same animal always gets the same
-- reveal, however lucky the digger is (the way RNG games show an aura's rarity). false: the chance at the digger's
-- luck, as on the reveal card. Claude's default; Max's call.
C.TierFromBaseOdds = true
-- A rarity never gets less than this tier, whatever its "1 in N" (a plain Secret is only about 1 in 333).
C.MinTierByRarity = { Legendary = "Great", Mythic = "Great", Secret = "Amazing" }

-- Rarest last. from = the smallest "1 in N" that reaches the tier. word = the banner word.
C.Tiers = {
	{ id = "Nice", from = 50, word = "NICE FIND!" },
	{ id = "Great", from = 500, word = "GREAT FIND!" },
	{ id = "Amazing", from = 5000, word = "AMAZING FIND!" },
	{ id = "Incredible", from = 50000, word = "INCREDIBLE FIND!" },
	{ id = "Impossible", from = 1000000, word = "IMPOSSIBLE FIND!" },
}

---------------------------------------------------------------------------------------------------------------------
-- Reveals. Each tier lists its layers; a missing key = that layer is off. Sizes scale with `scale`.
--   burst      sparkle stars thrown out at the den            shock      expanding rings (count)
--   circle     a ground circle that draws in and spins         streaks    seconds of rising light streaks
--   pillar     seconds of a light pillar from above            rim        outline on the animal in the theme colour
--   shake      camera shake strength (0..1)                     edge       a glow round the screen's edge
--   cinematic  the reveal becomes a short cut-scene (below)    aura       the animal keeps this aura level after
---------------------------------------------------------------------------------------------------------------------
C.Reveal = {
	Nice = { scale = 1, burst = 10, shock = 1 },
	Great = { scale = 1.15, burst = 16, shock = 1, circle = 2.2, streaks = 1.4, rim = true, aura = "Great" },
	Amazing = { scale = 1.35, burst = 24, shock = 2, circle = 2.8, streaks = 2, pillar = 2.4, rim = true, shake = 0.25, edge = true, aura = "Amazing" },
	Incredible = { scale = 1.6, burst = 32, shock = 2, circle = 3.4, streaks = 2.6, pillar = 3.2, rim = true, shake = 0.4, edge = true, cinematic = true, aura = "Incredible" },
	Impossible = { scale = 1.9, burst = 44, shock = 3, circle = 4, streaks = 3.4, pillar = 4.2, rim = true, shake = 0.55, edge = true, cinematic = true, rainbowTitle = true, aura = "Impossible" },
}

-- The cut-scene of the two top tiers. Times from the start of the reveal.
C.Cinematic = {
	gather = 1.15, -- the build-up before the hit: bits pulled in, the circle draws itself, a core swells
	hold = { Incredible = 2.1, Impossible = 2.8 }, -- the title stays this long after the hit
	outro = 0.45, -- bars, colour and camera go back
	bars = 0.11, -- letterbox bar height, share of the screen
	grade = { brightness = -0.12, contrast = 0.12, saturation = -0.45 }, -- the world dims and greys; effects stay bright
	cameraSpan = { 3.6, 14, 30 }, -- the camera moves to this many times the animal's size away (min, max studs)
	cameraIn = 0.55, -- seconds to move in
	cameraOut = 0.45, -- seconds to hand the camera back
	flash = 0.12, -- the white frame on the hit
	titleIn = 0.3,
	raysSpin = 22, -- degrees per second behind the title
	skipKeys = { "E", "Space", "ButtonX", "ButtonR2" }, -- or a click or tap: jump to the hit, then a short hold
	skipHold = 0.6,
	hideHud = true, -- the game's other screens are hidden during the cut-scene and come back after it
}

---------------------------------------------------------------------------------------------------------------------
-- Auras: what a rare animal wears while it is on show (the reveal, and later the burrow or plot).
--   circle   ground circle radius as a share of the animal's footprint     star    points of the star drawn in it
--   orbit    thin rings round the animal (gyroscope)                       cubes   voxel cubes orbiting it
--   motes    the theme's particles per second                              sparkle twinkles per second
--   streaks  rising light streaks per second                               motif   the theme's centrepiece on/off
--   pillar   a soft light pillar above                                     rim     outline in the theme colour
-- Vault "Auras, Shields and Status Effects": low rates, about 15 particles alive, a rim not a wash, no light,
-- asleep beyond `sleepBeyond`.
---------------------------------------------------------------------------------------------------------------------
C.Aura = {
	Great = { circle = 0.9, star = 0, orbit = 0, cubes = 0, motes = 0, sparkle = 3, streaks = 0, motif = false, pillar = false, rim = false },
	Amazing = { circle = 1, star = 5, orbit = 2, cubes = 0, motes = 3, sparkle = 4, streaks = 2, motif = false, pillar = false, rim = true },
	Incredible = { circle = 1.15, star = 6, orbit = 3, cubes = 4, motes = 5, sparkle = 5, streaks = 3, motif = true, pillar = false, rim = true },
	Impossible = { circle = 1.35, star = 8, orbit = 3, cubes = 6, motes = 7, sparkle = 6, streaks = 4, motif = true, pillar = true, rim = true },
}
C.AuraLimits = {
	sleepBeyond = 160, -- studs from the camera: the aura stops drawing
	wakeWithin = 136,
	maxRims = 12, -- Highlights this module may hold at once (the engine draws at most 31 in all)
	minFootprint = 2.2, -- studs: the circle never gets smaller than this radius
	maxFootprint = 9,
	spin = { circle = 14, star = -20, ticks = 32, orbit = 40 }, -- degrees per second
	breathe = 2.2, -- radians per second for the pulsing layers
	cubeSize = { 0.32, 0.5 },
	-- The circle lies on the ground when the camera looks down at least `groundAt` degrees, stands behind the animal
	-- (facing the camera) below `groundFrom` (the dive camera looks across at about 5 degrees), and tilts in between.
	-- A short in-between: half-tilted circles read as glass domes (seen 2026-11-30).
	groundFrom = 10,
	groundAt = 16,
}

---------------------------------------------------------------------------------------------------------------------
-- Themes. main = body colour, hot = white-hot core, dark = outline and contrast (never grey: vault "VFX
-- Readability and Value"), accent = a second hue used sparingly. mote = a VfxTextures name. motif = the centrepiece:
--   halo    a ring of light above with short rays                  wings   two voxel wings that beat slowly
--   shards  crystal shards circling and bobbing                    planets small ringed worlds orbiting
--   bolts   little lightning arcs jumping round the animal         rainbow cubes in every colour of the rainbow
---------------------------------------------------------------------------------------------------------------------
C.Themes = {
	Sky = { main = { 90, 170, 255 }, hot = { 235, 248, 255 }, dark = { 28, 52, 120 }, accent = { 255, 225, 90 }, mote = "bubble", motif = "halo" },
	Arcane = { main = { 176, 104, 255 }, hot = { 246, 230, 255 }, dark = { 56, 24, 110 }, accent = { 120, 240, 255 }, mote = "star8", motif = "shards" },
	Sun = { main = { 255, 196, 44 }, hot = { 255, 250, 220 }, dark = { 122, 64, 10 }, accent = { 255, 120, 60 }, mote = "star4", motif = "halo" },
	Blaze = { main = { 255, 110, 40 }, hot = { 255, 236, 170 }, dark = { 110, 24, 16 }, accent = { 255, 210, 60 }, mote = "flameDrop", motif = "wings" },
	Cosmic = { main = { 120, 90, 255 }, hot = { 240, 240, 255 }, dark = { 22, 16, 64 }, accent = { 255, 110, 200 }, mote = "star4", motif = "planets" },
	Frost = { main = { 150, 220, 255 }, hot = { 250, 254, 255 }, dark = { 30, 76, 140 }, accent = { 200, 170, 255 }, mote = "snow", motif = "shards" },
	Crystal = { main = { 120, 235, 255 }, hot = { 255, 255, 255 }, dark = { 20, 70, 120 }, accent = { 255, 150, 230 }, mote = "star4", motif = "shards" },
	Prism = { main = { 255, 120, 200 }, hot = { 255, 255, 255 }, dark = { 60, 30, 110 }, accent = { 90, 230, 255 }, mote = "star4", motif = "rainbow", rainbow = true },
	Neon = { main = { 70, 255, 150 }, hot = { 235, 255, 240 }, dark = { 10, 80, 50 }, accent = { 230, 255, 80 }, mote = "star4", motif = "bolts" },
	Earth = { main = { 200, 150, 80 }, hot = { 255, 240, 200 }, dark = { 80, 48, 20 }, accent = { 130, 200, 90 }, mote = "leaf", motif = "halo" },
	-- Ready for the new imaginary animals (Max, 2026-11-30): assign them in ThemeBySpecies once they exist.
	Dream = { main = { 250, 150, 220 }, hot = { 255, 245, 255 }, dark = { 90, 50, 130 }, accent = { 140, 210, 255 }, mote = "bubble", motif = "planets" },
	Celestial = { main = { 255, 225, 120 }, hot = { 255, 255, 245 }, dark = { 70, 60, 140 }, accent = { 150, 200, 255 }, mote = "star4", motif = "wings" },
	Spirit = { main = { 110, 245, 210 }, hot = { 240, 255, 250 }, dark = { 20, 80, 90 }, accent = { 200, 160, 255 }, mote = "puffStar", motif = "shards" },
	Candy = { main = { 255, 120, 170 }, hot = { 255, 250, 240 }, dark = { 120, 40, 80 }, accent = { 120, 230, 200 }, mote = "star4", motif = "rainbow" },
}
C.Rainbow = { { 255, 90, 120 }, { 255, 170, 60 }, { 255, 230, 80 }, { 90, 230, 130 }, { 80, 190, 255 }, { 170, 120, 255 } }

-- Which theme a find gets: its mutation's, else its species', else its rarity's. A new animal needs no code: add
-- `NewSpecies = "Dream"` (or any theme above) to ThemeBySpecies, or nothing and it uses its rarity's theme.
C.ThemeByMutation = { Golden = "Sun", Diamond = "Crystal", Rainbow = "Prism", Neon = "Neon", Frozen = "Frost", Muddy = "Earth" }
C.ThemeBySpecies = { Phoenix = "Blaze", CoreDragon = "Cosmic", DiamondRhino = "Crystal", AlbinoCrocodile = "Frost" }
C.ThemeByRarity = { Common = "Sky", Uncommon = "Sky", Rare = "Sky", Epic = "Arcane", Legendary = "Sun", Mythic = "Blaze", Secret = "Cosmic" }

---------------------------------------------------------------------------------------------------------------------
-- Extra textures (besides VfxTextures), from the vfxmith kit's tested list (kit/TEXTURES.md, 1.0.0-alpha8): public
-- images from open-source pro effects that loaded from another account. Nothing here was uploaded by us. alpha =
-- false: made for pure glow (additive) only.
---------------------------------------------------------------------------------------------------------------------
C.Textures = {
	lensStar = { id = "rbxassetid://14590086212", alpha = false }, -- thin sharp cross star
	sparkStreak = { id = "rbxassetid://8030734851", alpha = false }, -- one soft streak (VelocityParallel + Squash)
	softGlow = { id = "rbxassetid://867619398" }, -- big soft blob
	flashDot = { id = "rbxassetid://16879789169", alpha = false }, -- small soft dot, used very big
	spikeBurst = { id = "rbxassetid://17296456452", alpha = false }, -- crisp starburst
	thinRing = { id = "rbxassetid://18682826321" }, -- clean thin ring
	toonSmoke = { id = "rbxassetid://16867483883", grid = "4x4" }, -- solid white cartoon cloud breaking up
}

---------------------------------------------------------------------------------------------------------------------
-- The building blocks (FxKit). Glow layers use SurfaceGui / adornment brightness, so they read in the sunlit world.
---------------------------------------------------------------------------------------------------------------------
C.Kit = {
	circleCanvas = 512, -- pixels across a ground circle's drawing
	circleBrightness = 2.2, -- SurfaceGui.Brightness: above 1 it blooms
	circleLift = 0.08, -- studs above the floor
	ringHeight = 0.06, -- thickness of a flat ring adornment
	streakTexture = "sparkStreak",
	sparkleTexture = "star4",
	flashTexture = "hotStar",
	burstTexture = "star4",
	maxEffects = 10, -- one-shot effects alive at once; more are skipped (auras do not count)
	shakeFalloff = 0.35, -- seconds for a shake to settle
}

---------------------------------------------------------------------------------------------------------------------
-- The voxel pieces (FxVoxel), used when Look = "Voxel". Sizes in studs; a tile is one stud-ish plate.
---------------------------------------------------------------------------------------------------------------------
C.Voxel = {
	studShare = 0.62, -- a stud's diameter as a share of its cell
	tile = 0.8, -- edge of a tile in a tile ring
	minTiles = 12,
	popSeconds = 0.45, -- a tile ring rises tile by tile over this long
	chaseSpeed = 9, -- tiles per second the chase lights move
	chaseGap = 4, -- every this-many-th tile is lit
	starSeconds = 0.45, -- a pixel star's life
	brickScale = 0.45, -- a burst brick is this many studs per stud of a real brick (1 x 0.6 x 1)
	burstSpeed = { 9, 17 },
	burstLife = 1.7,
	gravity = 46,
	bounce = 0.42, -- share of the speed kept on each bounce
	shockCubes = 16,
	-- Cubes in each hoop round an aura, and their edge (times the aura's scale). In the voxel look the hoops ARE the
	-- cubes: an aura's free-orbiting cubes (Aura.cubes) are not drawn (seen 2026-11-30: both together made a cloud of
	-- cubes that hid the animal).
	hoopCubes = { 8, 9, 7 },
	hoopCube = 0.27,
	stars = { 1.3, 2.2 }, -- seconds between pixel stars round an aura (one is born at random in this window)
}

---------------------------------------------------------------------------------------------------------------------
-- Shovels: no effect on digging (Max, 2026-11-26). Only equip, a gleam while held, and the purchase card.
---------------------------------------------------------------------------------------------------------------------
C.Shovel = {
	equip = { circle = 2.4, burst = 10, grow = 0.04 }, -- grow: size bonus per tier
	gleamEvery = { 3.2, 5.5 }, -- seconds between glints running up the blade
	gleamFrom = 1, -- tier from which the held shovel gleams
	rimFrom = 13, -- tier from which the held shovel has an outline in its colour
	rimTransparency = 0.45,
	card = { seconds = 2.8, spin = 70, confetti = 28, rays = 18 }, -- spin and rays in degrees per second
}

return C
