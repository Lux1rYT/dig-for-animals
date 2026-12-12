--!strict
-- Dig for Animals: AnimalRevealConfig
-- Install: ReplicatedStorage/Game/AnimalRevealConfig (ModuleScript)
--
-- How a caught animal shows itself (client only, cosmetic; nothing here changes an outcome). Max, 2026-11-30, with
-- three recordings of another game's catch reveal: every animal comes out with its own move (a Raptor rises and
-- stretches, a T-Rex leaps at the camera and lands, a Kitsune fans out its tails), and "I would only like basic vfx
-- for the legendary, mythic and secret animals. A vfx that represents them and matches."
--   Moves     each animal's move: emerge (pop out of a white puff), the move, then a soft idle
--   Vfx       basic effects for Legendary, Mythic and Secret animals only: the rarity's flash and sparkles plus a
--             few layers that show the animal (water for the crocodile, fire for the phoenix, ...)
-- A new animal needs no code: give it a move in MoveBySpecies (or it uses its rarity's), and if it is Legendary,
-- Mythic or Secret an entry in Vfx (or it gets only the rarity's flash and sparkles).
-- Colours are { r, g, b }; times seconds; sizes are shares of the animal's height unless named.
-- Status: run in Studio 2026-11-30 (published place, Play, test stage). Wired by the scripting chat (DropController).
-- 2026-12-07: Divine and Celestial added (C.Rarity, C.Tier, C.MoveByRarity), approved by Max from the VFX chat's
-- captures; the sparkles and flash star now grow with giant animals (C.Sparkles.knee, C.FlashSize).
-- 2026-12-09 (launch S4): every Legendary-and-up animal of the final roster has its own C.Vfx entry (30 new, drafted
-- by the VFX chat, not yet seen by Max), and 17 of them a move of their own in MoveBySpecies.

local C = {}

---------------------------------------------------------------------------------------------------------------------
-- Moves
---------------------------------------------------------------------------------------------------------------------

-- The move each animal does. Missing species use their rarity's move.
C.MoveBySpecies = {
	Bunny = "hop", Mole = "rise", Hedgehog = "spin", GoldenHamster = "hop",
	Meerkat = "rise", Fox = "spin", Armadillo = "spin", HoneyBadger = "charge",
	Bat = "wiggle", Raccoon = "hop", Pangolin = "spin", CaveBear = "charge",
	CaveFrog = "hop", Axolotl = "wiggle", Platypus = "wiggle", AlbinoCrocodile = "snap",
	QuartzLizard = "wiggle", GemTortoise = "rise", CrystalDeer = "hop", DiamondRhino = "charge",
	Raptor = "rise", Stegosaurus = "rise", Triceratops = "charge", TRex = "leap",
	LavaSalamander = "wiggle", EmberFox = "spin", MagmaBear = "charge", Phoenix = "soar", CoreDragon = "loom",
	-- the final roster's rare animals whose rarity's move did not fit them (2026-12-09): the giants and sea animals no
	-- longer fly up (Mythic soar), the flyers soar instead of climbing out (Secret loom) or leaping (Legendary leap)
	CrystalGolem = "rise", Mimic = "hop", Silverback = "charge", Mammoth = "charge", SoapWalrus = "wiggle",
	Cerberus = "charge", Pteranodon = "soar", Therizinosaurus = "rise", StarMoth = "soar", PeacockDeer = "spin",
	Brachiosaurus = "loom", Kraken = "loom", Mosasaurus = "leap", Spinosaurus = "snap", NebulaRam = "charge",
	Thunderbird = "soar", WingedLion = "soar",
}
C.MoveByRarity = {
	Common = "rise", Uncommon = "hop", Rare = "spin", Epic = "charge", Legendary = "leap", Mythic = "soar", Secret = "loom",
	-- the two tiers above Secret (2026-12-07): until each animal has its own move
	Divine = "soar", Celestial = "loom",
}

-- Seconds of each move (the emerge is inside it), and the beat where its effect lands (seconds from the start).
C.Moves = {
	rise = { seconds = 1.0, impact = 0.35 }, -- pops up low, stretches tall, settles (the reference's Raptor)
	hop = { seconds = 1.0, impact = 0.3, height = 0.45 }, -- two happy hops
	spin = { seconds = 1.1, impact = 0.85 }, -- one full turn, a little hop to finish
	wiggle = { seconds = 1.0, impact = 0.3 }, -- side to side
	charge = { seconds = 1.2, impact = 0.8, distance = 0.45 }, -- steps back, charges at the camera, skids, stomps
	snap = { seconds = 1.1, impact = 0.45, distance = 0.3 }, -- two quick lunges with the jaws (crocodile)
	leap = { seconds = 1.3, impact = 0.95, distance = 0.35, height = 0.45 }, -- crouches, leaps at the camera, lands hard
	soar = { seconds = 1.9, impact = 0.9, height = 0.7 }, -- rises into the air turning, flares, floats down
	loom = { seconds = 2.0, impact = 1.2 }, -- climbs slowly out of the ground, rears up, roars
}

C.Emerge = {
	seconds = 0.32, -- the pop out of the puff
	puff = { count = 9, size = { 0.5, 0.9 }, life = { 0.35, 0.55 } }, -- white puff (sizes: shares of the height)
	ring = { from = 0.3, to = 1.1, seconds = 0.4 }, -- a thin white ring on the ground (shares of the height)
}

C.Idle = {
	breathe = 0.03, -- share of height the body rises and falls
	rate = 2.2, -- radians per second
	sway = 4, -- degrees it turns left and right
	swayRate = 0.8,
}

---------------------------------------------------------------------------------------------------------------------
-- Basic effects for the really rare animals (Legendary, Mythic, Secret)
---------------------------------------------------------------------------------------------------------------------

C.RareRarities = { Legendary = true, Mythic = true, Secret = true, Divine = true, Celestial = true }

-- The rarity's own flash and sparkles (like the references: gold for Legendary, pink for Mythic).
--   screen  strength of the one full-screen flash (off when the player turns FLASHING EFFECTS off)
--   flash   how much bigger the flash is (the flash star grows by half of it); sparkles: how many (default C.Sparkles.count)
-- 2026-12-07 (Max: "Go with your picks", approved from the captures): Divine and Celestial get their own colours (the GUI's round 25 card
-- colours: Divine gold and white, Celestial sky, white and violet) and a bigger flash than Secret.
C.Rarity = {
	Legendary = { main = { 255, 196, 50 }, hot = { 255, 248, 215 }, dark = { 130, 72, 10 }, accent = { 255, 140, 60 }, screen = 0.4 },
	Mythic = { main = { 255, 86, 150 }, hot = { 255, 232, 244 }, dark = { 120, 20, 70 }, accent = { 255, 205, 90 }, screen = 0.45 },
	Secret = { main = { 150, 80, 255 }, hot = { 245, 235, 255 }, dark = { 30, 14, 60 }, accent = { 255, 90, 170 }, screen = 0.5 },
	Divine = { main = { 255, 206, 70 }, hot = { 255, 252, 232 }, dark = { 160, 98, 28 }, accent = { 255, 246, 190 }, screen = 0.6, flash = 1.35, sparkles = 28 },
	Celestial = { main = { 80, 205, 255 }, hot = { 240, 252, 255 }, dark = { 36, 42, 108 }, accent = { 160, 125, 255 }, screen = 0.7, flash = 1.6, sparkles = 34 },
}
-- knee: the sparkles' scale grows with the square root of the animal's height (1 at 3 studs tall) up to this, then in
-- step with its height, so a giant's sparkles keep the share of its body that a 7.7-stud animal's have (Max,
-- 2026-12-07: "raise the caps"; it was capped at 1.6, so a real-size whale threw specks). Animals under 7.7 studs tall
-- are unchanged.
C.Sparkles = { count = 18, speed = { 6, 12 }, life = { 0.5, 0.9 }, knee = 1.6 }

-- The tier's own effect on the beat (2026-12-07), on top of the flash and sparkles (and of the animal's own C.Vfx
-- entry, when it gets one). Sizes are shares of the animal's height, times C.TierGrow for long animals.
--   rays       a sunburst behind the animal (camera-facing, pushed back by its depth)
--   stars      big four-point stars that pop one after another on an arc over its head
--   motes      small lights that float up through a box round the body (box: width, height, depth as shares of the size)
--   layers     as in C.Vfx (bursts from points round the outline)
--   ring       a soft ring spreading on the ground (our ring_shock / ring_glow textures)
C.Tier = {
	Divine = { -- heaven's light: a gold sunburst behind it, light motes rising round it
		rays = { color = { { 255, 244, 200 }, { 255, 196, 60 } }, dark = { 200, 120, 30 }, size = { 0.45, 1.55, 1.8 }, life = 1.0, spin = 18, glow = 0.55 },
		motes = { texture = "glow", color = { { 255, 244, 190 }, { 255, 196, 60 } }, count = 40, life = { 1.1, 1.7 }, speed = { 1, 2.5 }, up = 3, drag = 0.6, size = { 0, 0.1, 0 }, glow = 1, box = { 1.5, 1.0, 0.5 } },
		ring = { color = { 255, 206, 70 }, from = 0.3, to = 1.5, seconds = 0.55 },
	},
	Celestial = { -- the night sky: a crown of stars pops over its head, stardust spirals up round it
		stars = { count = 5, colors = { { 240, 252, 255 }, { 120, 225, 255 }, { 180, 150, 255 } }, arc = 1.45, gap = 0.5, size = 0.34, every = 0.07, life = 1.0, glow = 0.5 },
		motes = { texture = "star4", color = { { 230, 250, 255 }, { 120, 220, 255 }, { 170, 140, 255 } }, count = 40, life = { 1.2, 1.9 }, speed = { 1, 2.5 }, up = 2.4, drag = 0.5, size = { 0, 0.08, 0 }, spin = { 120, 260 }, glow = 0.8, box = { 1.6, 1.1, 0.5 } },
		ring = { color = { 80, 205, 255 }, accent = { 160, 125, 255 }, from = 0.3, to = 1.6, seconds = 0.6 },
	},
}
C.TierGrow = 0.5 -- a long animal (a whale) counts as at least this share of its longest side tall, for tier sizes
-- Our drawn ring images (art/vfx/rings: ring_burst.png, ring_glow.png, ring_shock.png, ring_lines.png, dome_scrap.png),
-- as VfxTextures names. Every reveal ring (the pop ring, each animal's ring, the tier ring) is drawn with them once all
-- five names are in VfxTextures with the ids of Max's upload (pending; ring_burst and ring_lines drawn 2026-12-11 after
-- Max asked for image rings in place of Roblox circles); until then the pop and animal rings stay the old adornment
-- rings and the tier ring is left out. domeScrap is a 2x2 sheet: its VfxTextures entry needs grid = "2x2".
-- groundPool (optional): a soft light pool under the Divine and Celestial tier ring.
C.RingTextures = { burst = "ringBurst", glow = "ringGlow", shock = "ringShock", lines = "ringLines", scrap = "domeScrap", pool = "groundPool" }

-- Per animal. A layer is one burst of particles at the impact beat:
--   texture (VfxTextures name), color (one or more { r, g, b }), count, life {a, b}, speed {a, b}, spread (degrees,
--   180 = all round), up (studs per second squared: + rises, - falls), drag, size {start, peak, end} as shares of the
--   animal's height, spin {a, b}, glow (0..1 LightEmission), y (share of height above the feet where it starts)
-- ring: a thin ring at the impact (flat on the ground, or standing = facing the camera); shake: camera shake 0..1.
-- Speeds and pulls are for a 3-stud animal and grow with the square root of its height (round 1 grew them with the
-- height itself and a big dragon's flames flew off before they could be seen). Seen 2026-11-30: pale layers vanish
-- on the bright floor, so water is blue, crystal cyan, and every layer is big enough to read.
C.Vfx = {
	AlbinoCrocodile = { -- Mythic, Glow Circuit (the old game's Hidden Lake): a splash with a white crown, drops and bubbles
		layers = {
			{ texture = "puff", color = { { 235, 248, 255 }, { 170, 220, 255 } }, count = 6, life = { 0.4, 0.6 }, speed = { 3, 6 }, spread = 50, up = -6, drag = 3, size = { 0.2, 0.36, 0.42 }, spin = { -40, 40 }, glow = 0.1, y = 0.05 },
			{ texture = "drop", color = { { 90, 190, 255 }, { 200, 240, 255 } }, count = 24, life = { 0.55, 0.85 }, speed = { 10, 16 }, spread = 32, up = -40, drag = 0.5, size = { 0.12, 0.18, 0.08 }, spin = { 0, 0 }, glow = 0.15, y = 0.05 },
			{ texture = "bubble", color = { { 150, 225, 255 } }, count = 12, life = { 0.9, 1.4 }, speed = { 1, 3 }, spread = 180, up = 5, drag = 1, size = { 0.06, 0.13, 0.1 }, spin = { -30, 30 }, glow = 0.3, y = 0.35 },
		},
		ring = { color = { 90, 190, 255 }, from = 0.4, to = 1.6, seconds = 0.6, flat = true },
	},
	DiamondRhino = { -- Legendary, Crystal Falls: crystal shards burst out and glints sparkle round it
		layers = {
			{ texture = "crystal", color = { { 110, 220, 255 }, { 220, 250, 255 } }, count = 16, life = { 0.7, 1 }, speed = { 8, 13 }, spread = 70, up = -30, drag = 1, size = { 0.14, 0.24, 0.12 }, spin = { -200, 200 }, glow = 0.35, y = 0.1 },
			{ texture = "star4", color = { { 255, 255, 255 } }, count = 9, life = { 0.45, 0.7 }, speed = { 1, 3 }, spread = 180, up = 0, drag = 2, size = { 0, 0.26, 0 }, spin = { 90, 140 }, glow = 0.9, y = 0.6 },
		},
		ring = { color = { 90, 210, 255 }, from = 0.3, to = 1.3, seconds = 0.45, flat = true },
	},
	TRex = { -- Mythic, Ember Core: the stomp raises dust and stones, the roar rings out
		layers = {
			{ texture = "puff", color = { { 214, 186, 140 }, { 170, 140, 100 } }, count = 12, life = { 0.6, 0.9 }, speed = { 4, 7 }, spread = 85, up = 2, drag = 3, size = { 0.14, 0.28, 0.34 }, spin = { -40, 40 }, glow = 0, y = 0.02 },
			{ texture = "rocks", color = { { 150, 120, 90 } }, count = 9, life = { 0.6, 0.9 }, speed = { 8, 13 }, spread = 60, up = -40, drag = 0.5, size = { 0.08, 0.1, 0.08 }, spin = { -300, 300 }, glow = 0, y = 0.05 },
		},
		ring = { color = { 255, 200, 110 }, from = 0.4, to = 1.5, seconds = 0.5, flat = false },
		shake = 0.3,
	},
	Phoenix = { -- Secret, Ember Core: it flares up in flames at the top of its rise and sheds embers
		layers = {
			{ texture = "flameTall", color = { { 255, 225, 120 }, { 255, 110, 40 } }, count = 12, life = { 0.5, 0.75 }, speed = { 2, 4 }, spread = 50, up = 8, drag = 1, size = { 0.25, 0.46, 0.15 }, spin = { -20, 20 }, glow = 0.4, y = 0.25 },
			{ texture = "glow", color = { { 255, 200, 90 }, { 255, 90, 30 } }, count = 26, life = { 0.8, 1.4 }, speed = { 3, 7 }, spread = 180, up = 5, drag = 1.5, size = { 0.05, 0.06, 0 }, spin = { 0, 0 }, glow = 1, y = 0.5 },
		},
		ring = { color = { 255, 150, 50 }, from = 0.3, to = 1.4, seconds = 0.45, flat = false },
	},
	CoreDragon = { -- Secret, Ember Core: lava flames rise round it, dark smoke rolls, embers fly
		layers = {
			{ texture = "flameBush", color = { { 255, 180, 70 }, { 230, 60, 20 } }, count = 14, life = { 0.6, 0.9 }, speed = { 2, 4 }, spread = 50, up = 6, drag = 1, size = { 0.22, 0.42, 0.15 }, spin = { -30, 30 }, glow = 0.35, y = 0.05 },
			{ texture = "puff", color = { { 95, 65, 75 }, { 55, 40, 50 } }, count = 9, life = { 0.9, 1.3 }, speed = { 1.5, 3 }, spread = 70, up = 3, drag = 2, size = { 0.25, 0.42, 0.5 }, spin = { -30, 30 }, glow = 0, y = 0.15 },
			{ texture = "glow", color = { { 255, 170, 60 }, { 255, 60, 20 } }, count = 26, life = { 0.8, 1.3 }, speed = { 3, 7 }, spread = 180, up = 4, drag = 1.2, size = { 0.05, 0.06, 0 }, spin = { 0, 0 }, glow = 1, y = 0.45 },
		},
		ring = { color = { 255, 90, 40 }, from = 0.4, to = 1.7, seconds = 0.55, flat = true },
		shake = 0.4,
	},

	-----------------------------------------------------------------------------------------------------------------
	-- The final roster's other rare animals (2026-12-09, for the launch's S4; the master chat: "the newer rare stud
	-- animals get effects, not only the 5 old species"). Each one a few layers that show the animal in its biome's
	-- look, from the same textures. Divine and Celestial animals get one or two layers and a shake on top of their
	-- tier's effect (C.Tier), so their hit lands at least as hard as a Secret's.
	-----------------------------------------------------------------------------------------------------------------
	-- Crystal Falls (slate floor)
	CrystalGolem = { -- Legendary: a heavy step throws slate chunks and crystal shards, glints round it
		layers = {
			{ texture = "rocks", color = { { 96, 140, 150 }, { 72, 112, 124 } }, count = 10, life = { 0.6, 0.9 }, speed = { 8, 12 }, spread = 60, up = -40, drag = 0.5, size = { 0.09, 0.11, 0.09 }, spin = { -300, 300 }, glow = 0, y = 0.05 },
			{ texture = "crystal", color = { { 120, 225, 255 }, { 190, 170, 255 } }, count = 14, life = { 0.7, 1 }, speed = { 7, 12 }, spread = 70, up = -30, drag = 1, size = { 0.13, 0.22, 0.11 }, spin = { -200, 200 }, glow = 0.35, y = 0.1 },
			{ texture = "star4", color = { { 255, 255, 255 } }, count = 8, life = { 0.45, 0.7 }, speed = { 1, 3 }, spread = 180, up = 0, drag = 2, size = { 0, 0.24, 0 }, spin = { 90, 140 }, glow = 0.9, y = 0.6 },
		},
		ring = { color = { 90, 210, 255 }, from = 0.4, to = 1.5, seconds = 0.5, flat = true },
		shake = 0.3,
	},
	-- Wafer Cliffs (wafer floor)
	Unicorn = { -- Legendary: rainbow stars burst round it, pastel lights hang in the air
		layers = {
			-- one layer per colour: a layer's colours are a gradient over each particle's life, so one layer of six showed one
			-- colour at a time (seen 2026-12-09)
			{ texture = "star4", color = { { 255, 110, 170 } }, count = 6, life = { 0.7, 1 }, speed = { 5, 9 }, spread = 180, up = -2, drag = 1.5, size = { 0, 0.26, 0 }, spin = { 90, 160 }, glow = 0.35, y = 0.6 },
			{ texture = "star4", color = { { 100, 200, 255 } }, count = 6, life = { 0.7, 1 }, speed = { 5, 9 }, spread = 180, up = -2, drag = 1.5, size = { 0, 0.26, 0 }, spin = { 90, 160 }, glow = 0.35, y = 0.6 },
			{ texture = "star4", color = { { 120, 230, 140 } }, count = 6, life = { 0.7, 1 }, speed = { 5, 9 }, spread = 180, up = -2, drag = 1.5, size = { 0, 0.26, 0 }, spin = { 90, 160 }, glow = 0.35, y = 0.6 },
			{ texture = "star4", color = { { 180, 140, 255 } }, count = 6, life = { 0.7, 1 }, speed = { 5, 9 }, spread = 180, up = -2, drag = 1.5, size = { 0, 0.26, 0 }, spin = { 90, 160 }, glow = 0.35, y = 0.6 },
			{ texture = "glow", color = { { 255, 170, 220 }, { 170, 220, 255 }, { 255, 245, 190 } }, count = 24, life = { 0.9, 1.4 }, speed = { 2, 5 }, spread = 180, up = 2, drag = 1.5, size = { 0.05, 0.07, 0 }, spin = { 0, 0 }, glow = 1, y = 0.5 },
			{ texture = "puff", color = { { 255, 200, 230 }, { 230, 210, 255 } }, count = 6, life = { 0.6, 0.9 }, speed = { 2, 4 }, spread = 60, up = 1, drag = 3, size = { 0.18, 0.32, 0.38 }, spin = { -40, 40 }, glow = 0.3, y = 0.02 },
		},
		ring = { color = { 255, 150, 220 }, from = 0.3, to = 1.4, seconds = 0.5, flat = true },
	},
	PeacockDeer = { -- Legendary: jewel feathers fan out and drift down, gold eyes glint
		layers = {
			{ texture = "leaf", color = { { 30, 180, 160 }, { 50, 110, 220 }, { 110, 200, 80 } }, count = 18, life = { 1, 1.5 }, speed = { 5, 9 }, spread = 70, up = -4, drag = 2, size = { 0.1, 0.17, 0.13 }, spin = { -160, 160 }, glow = 0.15, y = 0.6 },
			{ texture = "star4", color = { { 255, 210, 80 }, { 255, 245, 200 } }, count = 10, life = { 0.5, 0.8 }, speed = { 1, 3 }, spread = 180, up = 0, drag = 2, size = { 0, 0.22, 0 }, spin = { 90, 140 }, glow = 0.9, y = 0.7 },
		},
		ring = { color = { 40, 190, 170 }, from = 0.3, to = 1.4, seconds = 0.5, flat = true },
	},
	-- Glow Circuit (navy basalt floor)
	Mimic = { -- Legendary: the chest snaps open in a shower of gold glints and circuit sparks
		layers = {
			{ texture = "star8", color = { { 255, 215, 80 }, { 255, 245, 190 } }, count = 14, life = { 0.6, 0.9 }, speed = { 6, 10 }, spread = 50, up = -20, drag = 1, size = { 0.06, 0.12, 0.04 }, spin = { -200, 200 }, glow = 0.7, y = 0.5 },
			{ texture = "glow", color = { { 80, 240, 255 }, { 255, 90, 220 } }, count = 24, life = { 0.5, 0.9 }, speed = { 6, 11 }, spread = 180, up = -8, drag = 1.5, size = { 0.04, 0.05, 0 }, spin = { 0, 0 }, glow = 1, y = 0.4 },
			{ texture = "zigzag", color = { { 120, 245, 255 }, { 255, 255, 255 } }, count = 6, life = { 0.18, 0.3 }, speed = { 0, 1 }, spread = 180, up = 0, drag = 0, size = { 0.2, 0.28, 0.2 }, spin = { 0, 0 }, glow = 0.9, y = 0.4 },
		},
		ring = { color = { 255, 210, 80 }, from = 0.3, to = 1.3, seconds = 0.45, flat = false },
	},
	Silverback = { -- Legendary: it beats its chest: a shock ring, a blast of dust and electric sparks off the floor
		layers = {
			{ texture = "puff", color = { { 170, 185, 215 }, { 130, 145, 180 } }, count = 10, life = { 0.6, 0.9 }, speed = { 4, 7 }, spread = 85, up = 2, drag = 3, size = { 0.14, 0.28, 0.34 }, spin = { -40, 40 }, glow = 0, y = 0.02 },
			{ texture = "glow", color = { { 90, 235, 255 }, { 200, 250, 255 } }, count = 26, life = { 0.4, 0.8 }, speed = { 8, 13 }, spread = 60, up = -25, drag = 1, size = { 0.04, 0.05, 0 }, spin = { 0, 0 }, glow = 1, y = 0.05 },
			{ texture = "zigzag", color = { { 120, 245, 255 } }, count = 6, life = { 0.18, 0.3 }, speed = { 0, 1 }, spread = 180, up = 0, drag = 0, size = { 0.22, 0.3, 0.2 }, spin = { 0, 0 }, glow = 0.9, y = 0.3 },
		},
		ring = { color = { 90, 230, 255 }, from = 0.4, to = 1.6, seconds = 0.45, flat = false },
		shake = 0.35,
	},
	-- Sudsy Springs (mint limestone floor)
	Mammoth = { -- Legendary: the stomp kicks up a snow cloud, snow and stones fly
		layers = {
			{ texture = "puff", color = { { 235, 245, 255 }, { 195, 215, 235 } }, count = 12, life = { 0.7, 1 }, speed = { 4, 7 }, spread = 85, up = 1, drag = 3, size = { 0.16, 0.3, 0.38 }, spin = { -40, 40 }, glow = 0.35, y = 0.02 },
			{ texture = "snow", color = { { 255, 255, 255 }, { 200, 230, 255 } }, count = 30, life = { 1, 1.6 }, speed = { 5, 9 }, spread = 70, up = -6, drag = 1.5, size = { 0.06, 0.1, 0.07 }, spin = { -120, 120 }, glow = 0.2, y = 0.1 },
			{ texture = "rocks", color = { { 140, 150, 160 } }, count = 8, life = { 0.6, 0.9 }, speed = { 8, 12 }, spread = 60, up = -40, drag = 0.5, size = { 0.07, 0.09, 0.07 }, spin = { -300, 300 }, glow = 0, y = 0.05 },
		},
		ring = { color = { 170, 220, 255 }, from = 0.4, to = 1.5, seconds = 0.5, flat = true },
		shake = 0.3,
	},
	Yeti = { -- Legendary: a blizzard roar: snow whirls round it, ice shards burst out
		layers = {
			{ texture = "snow", color = { { 255, 255, 255 }, { 210, 235, 255 } }, count = 36, life = { 1.1, 1.7 }, speed = { 3, 7 }, spread = 180, up = -2, drag = 1, size = { 0.04, 0.07, 0.05 }, spin = { -160, 160 }, glow = 0.25, y = 0.5 },
			{ texture = "crystal", color = { { 190, 235, 255 }, { 140, 205, 255 } }, count = 12, life = { 0.6, 0.9 }, speed = { 8, 12 }, spread = 70, up = -30, drag = 1, size = { 0.1, 0.18, 0.08 }, spin = { -200, 200 }, glow = 0.3, y = 0.1 },
			{ texture = "puff", color = { { 240, 248, 255 } }, count = 6, life = { 0.6, 0.9 }, speed = { 3, 5 }, spread = 70, up = 1, drag = 3, size = { 0.16, 0.28, 0.34 }, spin = { -40, 40 }, glow = 0.35, y = 0.02 },
		},
		ring = { color = { 160, 215, 255 }, from = 0.3, to = 1.5, seconds = 0.5, flat = false },
		shake = 0.25,
	},
	SoapWalrus = { -- Legendary: a foam splash and a cloud of rainbow soap bubbles
		layers = {
			{ texture = "puff", color = { { 255, 255, 255 }, { 225, 240, 255 } }, count = 8, life = { 0.6, 0.9 }, speed = { 2, 4 }, spread = 60, up = 1, drag = 3, size = { 0.2, 0.34, 0.4 }, spin = { -40, 40 }, glow = 0.35, y = 0.02 },
			{ texture = "bubble", color = { { 190, 240, 255 }, { 255, 200, 240 }, { 210, 255, 220 } }, count = 36, life = { 1, 1.6 }, speed = { 2, 5 }, spread = 180, up = 4, drag = 1, size = { 0.09, 0.22, 0.16 }, spin = { -30, 30 }, glow = 0.35, y = 0.25 },
			{ texture = "drop", color = { { 120, 210, 255 } }, count = 12, life = { 0.5, 0.8 }, speed = { 8, 12 }, spread = 35, up = -40, drag = 0.5, size = { 0.08, 0.13, 0.06 }, spin = { 0, 0 }, glow = 0.15, y = 0.05 },
		},
		ring = { color = { 150, 220, 255 }, from = 0.4, to = 1.5, seconds = 0.55, flat = true },
	},
	Kraken = { -- Mythic: a tall splash, a cloud of ink and bubbles
		layers = {
			{ texture = "drop", color = { { 60, 180, 210 }, { 180, 240, 255 } }, count = 30, life = { 0.6, 0.9 }, speed = { 11, 17 }, spread = 30, up = -40, drag = 0.5, size = { 0.12, 0.2, 0.08 }, spin = { 0, 0 }, glow = 0.15, y = 0.05 },
			{ texture = "puff", color = { { 80, 45, 120 }, { 45, 28, 75 } }, count = 9, life = { 0.9, 1.3 }, speed = { 1.5, 3 }, spread = 70, up = 1, drag = 2, size = { 0.25, 0.42, 0.5 }, spin = { -30, 30 }, glow = 0, y = 0.15 },
			{ texture = "bubble", color = { { 200, 240, 255 } }, count = 14, life = { 0.9, 1.4 }, speed = { 1, 3 }, spread = 180, up = 5, drag = 1, size = { 0.06, 0.13, 0.1 }, spin = { -30, 30 }, glow = 0.3, y = 0.4 },
		},
		ring = { color = { 120, 90, 220 }, from = 0.4, to = 1.7, seconds = 0.6, flat = true },
		shake = 0.3,
	},
	-- Ember Core (ash basalt floor)
	Cerberus = { -- Legendary: a ring of fire round its paws, smoke and embers from its three heads
		layers = {
			{ texture = "flameLow", color = { { 255, 200, 90 }, { 240, 80, 20 } }, count = 14, life = { 0.5, 0.8 }, speed = { 1.5, 3 }, spread = 40, up = 5, drag = 1, size = { 0.18, 0.32, 0.12 }, spin = { -20, 20 }, glow = 0.4, y = 0.02 },
			{ texture = "puff", color = { { 90, 70, 75 }, { 55, 42, 48 } }, count = 6, life = { 0.9, 1.3 }, speed = { 1.5, 3 }, spread = 60, up = 3, drag = 2, size = { 0.2, 0.34, 0.42 }, spin = { -30, 30 }, glow = 0, y = 0.6 },
			{ texture = "glow", color = { { 255, 190, 80 }, { 255, 80, 20 } }, count = 24, life = { 0.8, 1.3 }, speed = { 3, 7 }, spread = 180, up = 4, drag = 1.2, size = { 0.05, 0.06, 0 }, spin = { 0, 0 }, glow = 1, y = 0.6 },
		},
		ring = { color = { 255, 110, 40 }, from = 0.4, to = 1.5, seconds = 0.5, flat = true },
		shake = 0.25,
	},
	Triceratops = { -- Legendary: the charge ends in a stomp: ash dust, stones and a few embers
		layers = {
			{ texture = "puff", color = { { 175, 160, 155 }, { 130, 118, 115 } }, count = 12, life = { 0.6, 0.9 }, speed = { 4, 7 }, spread = 85, up = 2, drag = 3, size = { 0.14, 0.28, 0.34 }, spin = { -40, 40 }, glow = 0, y = 0.02 },
			{ texture = "rocks", color = { { 110, 100, 98 } }, count = 9, life = { 0.6, 0.9 }, speed = { 8, 13 }, spread = 60, up = -40, drag = 0.5, size = { 0.08, 0.1, 0.08 }, spin = { -300, 300 }, glow = 0, y = 0.05 },
			{ texture = "glow", color = { { 255, 170, 60 }, { 255, 90, 30 } }, count = 14, life = { 0.6, 1 }, speed = { 4, 8 }, spread = 70, up = -10, drag = 1, size = { 0.04, 0.05, 0 }, spin = { 0, 0 }, glow = 1, y = 0.05 },
		},
		ring = { color = { 255, 150, 60 }, from = 0.4, to = 1.5, seconds = 0.5, flat = true },
		shake = 0.3,
	},
	Spinosaurus = { -- Mythic: it snaps out of a lava pool: glowing lava drops, black stones, smoke
		layers = {
			{ texture = "drop", color = { { 255, 120, 30 }, { 255, 180, 70 } }, count = 26, life = { 0.6, 0.9 }, speed = { 10, 16 }, spread = 35, up = -40, drag = 0.5, size = { 0.12, 0.2, 0.08 }, spin = { 0, 0 }, glow = 0.45, y = 0.05 },
			{ texture = "rocks", color = { { 70, 60, 60 } }, count = 9, life = { 0.6, 0.9 }, speed = { 8, 13 }, spread = 60, up = -40, drag = 0.5, size = { 0.08, 0.1, 0.08 }, spin = { -300, 300 }, glow = 0, y = 0.05 },
			{ texture = "puff", color = { { 95, 75, 78 }, { 60, 46, 50 } }, count = 7, life = { 0.9, 1.3 }, speed = { 1.5, 3 }, spread = 70, up = 3, drag = 2, size = { 0.22, 0.38, 0.46 }, spin = { -30, 30 }, glow = 0, y = 0.1 },
		},
		ring = { color = { 255, 100, 30 }, from = 0.4, to = 1.7, seconds = 0.55, flat = true },
		shake = 0.35,
	},
	-- Upside Outback (red sand floor)
	Pteranodon = { -- Legendary: a wing beat: a pale gust off its wings and a few feathers
		layers = {
			{ texture = "puff", color = { { 250, 225, 195 }, { 225, 180, 140 } }, count = 8, life = { 0.5, 0.8 }, speed = { 7, 11 }, spread = 80, up = 0, drag = 3, size = { 0.14, 0.26, 0.34 }, spin = { -40, 40 }, glow = 0.25, y = 0.02 },
			{ texture = "leaf", color = { { 245, 225, 195 }, { 200, 160, 120 } }, count = 12, life = { 1, 1.5 }, speed = { 3, 6 }, spread = 180, up = -3, drag = 2, size = { 0.1, 0.16, 0.13 }, spin = { -160, 160 }, glow = 0.1, y = 0.5 },
		},
		ring = { color = { 255, 210, 160 }, from = 0.3, to = 1.4, seconds = 0.45, flat = false },
	},
	Therizinosaurus = { -- Legendary: it rears and slashes: leaves fly, red dust rolls
		layers = {
			{ texture = "leaf", color = { { 100, 175, 70 }, { 160, 205, 80 } }, count = 18, life = { 0.9, 1.4 }, speed = { 5, 9 }, spread = 80, up = -6, drag = 1.5, size = { 0.07, 0.11, 0.09 }, spin = { -180, 180 }, glow = 0.1, y = 0.6 },
			{ texture = "puff", color = { { 215, 140, 95 }, { 175, 105, 72 } }, count = 10, life = { 0.6, 0.9 }, speed = { 4, 7 }, spread = 85, up = 2, drag = 3, size = { 0.14, 0.26, 0.32 }, spin = { -40, 40 }, glow = 0, y = 0.02 },
		},
		ring = { color = { 240, 170, 100 }, from = 0.4, to = 1.5, seconds = 0.5, flat = true },
		shake = 0.2,
	},
	Brachiosaurus = { -- Mythic: the ground shakes under it: a wall of red dust, stones, leaves raining from its head
		layers = {
			{ texture = "puff", color = { { 215, 140, 95 }, { 175, 105, 72 } }, count = 14, life = { 0.8, 1.2 }, speed = { 4, 8 }, spread = 85, up = 1.5, drag = 3, size = { 0.12, 0.22, 0.28 }, spin = { -40, 40 }, glow = 0, y = 0.02 },
			{ texture = "rocks", color = { { 150, 84, 58 } }, count = 10, life = { 0.6, 0.9 }, speed = { 8, 13 }, spread = 60, up = -40, drag = 0.5, size = { 0.05, 0.07, 0.05 }, spin = { -300, 300 }, glow = 0, y = 0.02 },
			{ texture = "leaf", color = { { 100, 175, 70 }, { 160, 205, 80 } }, count = 18, life = { 1.2, 1.8 }, speed = { 2, 4 }, spread = 180, up = -4, drag = 1.5, size = { 0.04, 0.06, 0.05 }, spin = { -180, 180 }, glow = 0.1, y = 0.9 },
		},
		ring = { color = { 240, 170, 100 }, from = 0.3, to = 1.2, seconds = 0.6, flat = true },
		shake = 0.45,
	},
	Thunderbird = { -- Secret: storm wings: bolts crack round it under a dark cloud, sparks rain down
		layers = {
			{ texture = "puff", color = { { 80, 85, 110 }, { 120, 125, 150 } }, count = 8, life = { 0.9, 1.3 }, speed = { 1.5, 3 }, spread = 70, up = 2, drag = 2, size = { 0.24, 0.4, 0.48 }, spin = { -30, 30 }, glow = 0, y = 0.7 },
			{ texture = "boltFine", color = { { 200, 235, 255 }, { 255, 255, 255 } }, count = 8, life = { 0.18, 0.3 }, speed = { 0, 1 }, spread = 180, up = 0, drag = 0, size = { 0.3, 0.42, 0.3 }, spin = { 0, 0 }, glow = 1, y = 0.5 },
			{ texture = "glow", color = { { 150, 220, 255 }, { 255, 255, 255 } }, count = 26, life = { 0.6, 1 }, speed = { 5, 9 }, spread = 180, up = -10, drag = 1.2, size = { 0.04, 0.05, 0 }, spin = { 0, 0 }, glow = 1, y = 0.6 },
		},
		ring = { color = { 150, 210, 255 }, from = 0.3, to = 1.6, seconds = 0.45, flat = false },
		shake = 0.4,
	},
	-- Star Side (the ground look)
	CometKitten = { -- Legendary: comet stars streak out round it and fall with glowing tails
		layers = {
			{ texture = "star4", color = { { 255, 240, 200 }, { 150, 220, 255 } }, count = 12, life = { 0.5, 0.8 }, speed = { 8, 13 }, spread = 70, up = -12, drag = 1, size = { 0.06, 0.16, 0 }, spin = { 200, 320 }, glow = 0.9, y = 0.5 },
			{ texture = "glow", color = { { 255, 210, 130 }, { 160, 210, 255 } }, count = 24, life = { 0.6, 1 }, speed = { 6, 10 }, spread = 70, up = -10, drag = 1, size = { 0.04, 0.05, 0 }, spin = { 0, 0 }, glow = 1, y = 0.5 },
			{ texture = "puffStar", color = { { 200, 190, 255 } }, count = 6, life = { 0.6, 0.9 }, speed = { 2, 4 }, spread = 60, up = 1, drag = 3, size = { 0.16, 0.28, 0.34 }, spin = { -40, 40 }, glow = 0.3, y = 0.02 },
		},
		ring = { color = { 150, 200, 255 }, from = 0.3, to = 1.3, seconds = 0.45, flat = false },
	},
	Griffin = { -- Mythic: a wing beat: gold and white feathers fly, gold glints
		layers = {
			{ texture = "leaf", color = { { 255, 245, 220 }, { 235, 185, 90 } }, count = 22, life = { 1, 1.6 }, speed = { 4, 8 }, spread = 180, up = -3, drag = 2, size = { 0.1, 0.16, 0.13 }, spin = { -140, 140 }, glow = 0.1, y = 0.6 },
			{ texture = "star4", color = { { 255, 215, 90 }, { 255, 250, 220 } }, count = 9, life = { 0.45, 0.7 }, speed = { 1, 3 }, spread = 180, up = 0, drag = 2, size = { 0, 0.24, 0 }, spin = { 90, 140 }, glow = 0.9, y = 0.7 },
		},
		ring = { color = { 255, 215, 120 }, from = 0.3, to = 1.5, seconds = 0.45, flat = false },
	},
	NebulaRam = { -- Mythic: it charges out of a pink and violet nebula, stars glinting in it
		layers = {
			{ texture = "puff", color = { { 255, 120, 220 }, { 140, 90, 255 } }, count = 10, life = { 1, 1.5 }, speed = { 1.5, 3 }, spread = 90, up = 1, drag = 2, size = { 0.2, 0.34, 0.42 }, spin = { -30, 30 }, glow = 0.35, y = 0.08 },
			{ texture = "star4", color = { { 255, 255, 255 }, { 170, 230, 255 } }, count = 12, life = { 0.5, 0.8 }, speed = { 2, 5 }, spread = 180, up = 0, drag = 2, size = { 0, 0.2, 0 }, spin = { 90, 140 }, glow = 0.9, y = 0.6 },
			{ texture = "glow", color = { { 255, 160, 240 }, { 170, 140, 255 } }, count = 20, life = { 0.8, 1.3 }, speed = { 2, 5 }, spread = 180, up = 2, drag = 1.5, size = { 0.04, 0.06, 0 }, spin = { 0, 0 }, glow = 1, y = 0.5 },
		},
		ring = { color = { 200, 120, 255 }, from = 0.4, to = 1.6, seconds = 0.5, flat = true },
		shake = 0.3,
	},
	WingedLion = { -- Secret: golden wings flare: a storm of gold feathers, gold flares, sparks of light
		layers = {
			{ texture = "leaf", color = { { 255, 230, 150 }, { 255, 250, 230 } }, count = 22, life = { 1.1, 1.7 }, speed = { 5, 9 }, spread = 180, up = -3, drag = 2, size = { 0.1, 0.16, 0.13 }, spin = { -140, 140 }, glow = 0.25, y = 0.7 },
			{ texture = "star8", color = { { 255, 220, 110 } }, count = 6, life = { 0.4, 0.6 }, speed = { 0, 1 }, spread = 180, up = 0, drag = 2, size = { 0, 0.4, 0 }, spin = { 40, 80 }, glow = 0.8, y = 0.6 },
			{ texture = "glow", color = { { 255, 220, 120 }, { 255, 170, 60 } }, count = 26, life = { 0.9, 1.4 }, speed = { 2, 6 }, spread = 180, up = 3, drag = 1.2, size = { 0.04, 0.06, 0 }, spin = { 0, 0 }, glow = 1, y = 0.5 },
		},
		ring = { color = { 255, 200, 90 }, from = 0.4, to = 1.7, seconds = 0.55, flat = true },
		shake = 0.35,
	},
	StarWhale = { -- Divine (over its tier's gold sunburst): stardust sprays up round it, the floor shakes
		layers = {
			{ texture = "star4", color = { { 255, 250, 225 }, { 170, 225, 255 } }, count = 18, life = { 0.8, 1.2 }, speed = { 10, 15 }, spread = 30, up = -12, drag = 1, size = { 0, 0.1, 0 }, spin = { 120, 220 }, glow = 0.9, y = 0.3 },
		},
		shake = 0.45,
	},
	-- Cheddar Moon (the ground look)
	StarMoth = { -- Legendary: its wings shed glowing moon dust and tiny stars
		layers = {
			{ texture = "glow", color = { { 255, 245, 190 }, { 255, 210, 120 } }, count = 30, life = { 1, 1.6 }, speed = { 1, 3 }, spread = 180, up = 1.5, drag = 1, size = { 0.08, 0.12, 0 }, spin = { 0, 0 }, glow = 1, y = 0.5 },
			{ texture = "star4", color = { { 255, 250, 220 }, { 200, 230, 255 } }, count = 10, life = { 0.6, 0.9 }, speed = { 1, 3 }, spread = 180, up = 0, drag = 2, size = { 0, 0.26, 0 }, spin = { 90, 140 }, glow = 0.9, y = 0.6 },
		},
		ring = { color = { 255, 220, 130 }, from = 0.3, to = 1.3, seconds = 0.5, flat = false },
	},
	ThornWyvern = { -- Mythic: thorns burst out of the ground round it, leaves whirl, a sour green glow
		layers = {
			{ texture = "shard", color = { { 70, 130, 60 }, { 140, 190, 80 } }, count = 16, life = { 0.7, 1 }, speed = { 8, 13 }, spread = 60, up = -30, drag = 1, size = { 0.14, 0.24, 0.12 }, spin = { -200, 200 }, glow = 0.1, y = 0.05 },
			{ texture = "leaf", color = { { 110, 170, 60 }, { 70, 120, 50 } }, count = 14, life = { 1, 1.5 }, speed = { 3, 6 }, spread = 180, up = -3, drag = 2, size = { 0.1, 0.15, 0.12 }, spin = { -180, 180 }, glow = 0.1, y = 0.6 },
			{ texture = "glow", color = { { 190, 255, 110 }, { 120, 220, 90 } }, count = 18, life = { 0.8, 1.2 }, speed = { 2, 5 }, spread = 180, up = 2, drag = 1.5, size = { 0.04, 0.06, 0 }, spin = { 0, 0 }, glow = 1, y = 0.4 },
		},
		ring = { color = { 140, 210, 80 }, from = 0.4, to = 1.6, seconds = 0.5, flat = true },
		shake = 0.3,
	},
	BurrowWyrm = { -- Secret: it bursts out of the moon's crust: cheese-yellow rock and dust, pale moonlight motes
		layers = {
			{ texture = "rocks", color = { { 240, 200, 90 }, { 200, 160, 70 } }, count = 16, life = { 0.7, 1 }, speed = { 10, 15 }, spread = 55, up = -40, drag = 0.5, size = { 0.08, 0.11, 0.08 }, spin = { -300, 300 }, glow = 0, y = 0.05 },
			{ texture = "puff", color = { { 255, 235, 150 }, { 235, 205, 120 } }, count = 12, life = { 0.9, 1.3 }, speed = { 3, 6 }, spread = 75, up = 2, drag = 2.5, size = { 0.2, 0.36, 0.44 }, spin = { -40, 40 }, glow = 0.15, y = 0.02 },
			{ texture = "glow", color = { { 255, 245, 180 }, { 255, 220, 120 } }, count = 22, life = { 0.9, 1.4 }, speed = { 3, 6 }, spread = 180, up = 3, drag = 1.2, size = { 0.04, 0.06, 0 }, spin = { 0, 0 }, glow = 1, y = 0.4 },
		},
		ring = { color = { 255, 210, 90 }, from = 0.4, to = 1.8, seconds = 0.6, flat = true },
		shake = 0.45,
	},
	DawnDragon = { -- Divine (over its tier's gold sunburst): dawn flames, rose and gold, rise round it
		layers = {
			{ texture = "flameTall", color = { { 255, 205, 120 }, { 255, 110, 90 } }, count = 14, life = { 0.6, 0.9 }, speed = { 2, 4 }, spread = 45, up = 7, drag = 1, size = { 0.16, 0.3, 0.1 }, spin = { -20, 20 }, glow = 0.25, y = 0.05 },
		},
		shake = 0.45,
	},
	-- Void Isles (the ground look)
	Orca = { -- Legendary: it breaches: a white splash crown, deep blue spray, bubbles
		layers = {
			{ texture = "puff", color = { { 240, 250, 255 }, { 190, 225, 255 } }, count = 6, life = { 0.45, 0.65 }, speed = { 3, 6 }, spread = 50, up = -6, drag = 3, size = { 0.2, 0.36, 0.42 }, spin = { -40, 40 }, glow = 0.3, y = 0.05 },
			{ texture = "drop", color = { { 40, 120, 230 }, { 170, 220, 255 } }, count = 26, life = { 0.55, 0.85 }, speed = { 10, 16 }, spread = 32, up = -40, drag = 0.5, size = { 0.12, 0.18, 0.08 }, spin = { 0, 0 }, glow = 0.15, y = 0.05 },
			{ texture = "bubble", color = { { 140, 210, 255 } }, count = 12, life = { 0.9, 1.4 }, speed = { 1, 3 }, spread = 180, up = 5, drag = 1, size = { 0.06, 0.13, 0.1 }, spin = { -30, 30 }, glow = 0.3, y = 0.35 },
		},
		ring = { color = { 60, 150, 255 }, from = 0.4, to = 1.6, seconds = 0.55, flat = true },
	},
	Mosasaurus = { -- Mythic: a huge breach: tall dark spray, a burst of deep water, bubbles; the floor shakes
		layers = {
			{ texture = "drop", color = { { 30, 90, 170 }, { 120, 200, 240 } }, count = 32, life = { 0.6, 0.95 }, speed = { 12, 18 }, spread = 28, up = -40, drag = 0.5, size = { 0.12, 0.2, 0.08 }, spin = { 0, 0 }, glow = 0.15, y = 0.05 },
			{ texture = "puff", color = { { 90, 150, 210 }, { 60, 110, 170 } }, count = 8, life = { 0.8, 1.2 }, speed = { 2, 4 }, spread = 60, up = 1, drag = 2.5, size = { 0.22, 0.38, 0.46 }, spin = { -30, 30 }, glow = 0.15, y = 0.05 },
			{ texture = "bubble", color = { { 140, 210, 255 } }, count = 14, life = { 0.9, 1.4 }, speed = { 1, 3 }, spread = 180, up = 5, drag = 1, size = { 0.06, 0.13, 0.1 }, spin = { -30, 30 }, glow = 0.3, y = 0.4 },
		},
		ring = { color = { 40, 120, 220 }, from = 0.4, to = 1.8, seconds = 0.6, flat = true },
		shake = 0.35,
	},
	SeaSerpent = { -- Secret: deep-sea water whirls up round its coils with glowing teal lights and bubbles
		layers = {
			{ texture = "drop", color = { { 40, 170, 170 }, { 150, 240, 230 } }, count = 26, life = { 0.6, 0.9 }, speed = { 9, 14 }, spread = 45, up = -30, drag = 0.6, size = { 0.1, 0.17, 0.07 }, spin = { 0, 0 }, glow = 0.2, y = 0.1 },
			{ texture = "glow", color = { { 90, 255, 220 }, { 60, 200, 255 } }, count = 26, life = { 1, 1.5 }, speed = { 2, 5 }, spread = 180, up = 3, drag = 1.2, size = { 0.04, 0.06, 0 }, spin = { 0, 0 }, glow = 1, y = 0.4 },
			{ texture = "bubble", color = { { 170, 245, 240 } }, count = 14, life = { 1, 1.5 }, speed = { 1, 3 }, spread = 180, up = 5, drag = 1, size = { 0.06, 0.13, 0.1 }, spin = { -30, 30 }, glow = 0.3, y = 0.4 },
		},
		ring = { color = { 60, 210, 200 }, from = 0.4, to = 1.8, seconds = 0.6, flat = true },
		shake = 0.4,
	},
	Gulper = { -- Divine (over its tier's gold sunburst): an abyss gulp: a rush of bubbles round it
		layers = {
			{ texture = "bubble", color = { { 150, 220, 255 }, { 255, 240, 190 } }, count = 30, life = { 1, 1.6 }, speed = { 2, 5 }, spread = 180, up = 5, drag = 1, size = { 0.07, 0.14, 0.1 }, spin = { -30, 30 }, glow = 0.35, y = 0.3 },
		},
		shake = 0.5,
	},
	AbyssElder = { -- Celestial (over its tier's crown of stars): the void opens: violet dark rolls out, deep lights rise
		layers = {
			{ texture = "puff", color = { { 60, 40, 110 }, { 30, 22, 70 } }, count = 8, life = { 1, 1.5 }, speed = { 2, 4 }, spread = 70, up = 1, drag = 2, size = { 0.2, 0.34, 0.42 }, spin = { -30, 30 }, glow = 0, y = 0.05 },
			{ texture = "glow", color = { { 120, 220, 255 }, { 170, 130, 255 } }, count = 24, life = { 1, 1.6 }, speed = { 2, 5 }, spread = 180, up = 3, drag = 1.2, size = { 0.04, 0.06, 0 }, spin = { 0, 0 }, glow = 1, y = 0.4 },
		},
		shake = 0.5,
	},
}
C.FlashSize = 0.4 -- the rarity's flash star, as a share of the animal's height, ahead of its face (no cap since 2026-12-07)
C.LayerPoints = 6 -- each layer bursts from this many points round the animal's outline
C.LayerRadius = 0.9 -- how far out those points are, as a share of half the animal's widest side

return C
