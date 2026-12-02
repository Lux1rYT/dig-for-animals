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
-- Status: run in Studio 2026-11-30 (published place, Play, test stage). Not wired into the game yet.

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
}
C.MoveByRarity = { Common = "rise", Uncommon = "hop", Rare = "spin", Epic = "charge", Legendary = "leap", Mythic = "soar", Secret = "loom" }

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

C.RareRarities = { Legendary = true, Mythic = true, Secret = true }

-- The rarity's own flash and sparkles (like the references: gold for Legendary, pink for Mythic).
C.Rarity = {
	Legendary = { main = { 255, 196, 50 }, hot = { 255, 248, 215 }, dark = { 130, 72, 10 }, accent = { 255, 140, 60 }, screen = 0.4 },
	Mythic = { main = { 255, 86, 150 }, hot = { 255, 232, 244 }, dark = { 120, 20, 70 }, accent = { 255, 205, 90 }, screen = 0.45 },
	Secret = { main = { 150, 80, 255 }, hot = { 245, 235, 255 }, dark = { 30, 14, 60 }, accent = { 255, 90, 170 }, screen = 0.5 },
}
C.Sparkles = { count = 18, speed = { 6, 12 }, life = { 0.5, 0.9 } }

-- Per animal. A layer is one burst of particles at the impact beat:
--   texture (VfxTextures name), color (one or more { r, g, b }), count, life {a, b}, speed {a, b}, spread (degrees,
--   180 = all round), up (studs per second squared: + rises, - falls), drag, size {start, peak, end} as shares of the
--   animal's height, spin {a, b}, glow (0..1 LightEmission), y (share of height above the feet where it starts)
-- ring: a thin ring at the impact (flat on the ground, or standing = facing the camera); shake: camera shake 0..1.
-- Speeds and pulls are for a 3-stud animal and grow with the square root of its height (round 1 grew them with the
-- height itself and a big dragon's flames flew off before they could be seen). Seen 2026-11-30: pale layers vanish
-- on the bright floor, so water is blue, crystal cyan, and every layer is big enough to read.
C.Vfx = {
	AlbinoCrocodile = { -- Legendary, Hidden Lake: a splash with a white crown, drops and bubbles
		layers = {
			{ texture = "puff", color = { { 235, 248, 255 }, { 170, 220, 255 } }, count = 6, life = { 0.4, 0.6 }, speed = { 3, 6 }, spread = 50, up = -6, drag = 3, size = { 0.2, 0.36, 0.42 }, spin = { -40, 40 }, glow = 0.1, y = 0.05 },
			{ texture = "drop", color = { { 90, 190, 255 }, { 200, 240, 255 } }, count = 24, life = { 0.55, 0.85 }, speed = { 10, 16 }, spread = 32, up = -40, drag = 0.5, size = { 0.12, 0.18, 0.08 }, spin = { 0, 0 }, glow = 0.15, y = 0.05 },
			{ texture = "bubble", color = { { 150, 225, 255 } }, count = 12, life = { 0.9, 1.4 }, speed = { 1, 3 }, spread = 180, up = 5, drag = 1, size = { 0.06, 0.13, 0.1 }, spin = { -30, 30 }, glow = 0.3, y = 0.35 },
		},
		ring = { color = { 90, 190, 255 }, from = 0.4, to = 1.6, seconds = 0.6, flat = true },
	},
	DiamondRhino = { -- Legendary, Crystal Caverns: crystal shards burst out and glints sparkle round it
		layers = {
			{ texture = "crystal", color = { { 110, 220, 255 }, { 220, 250, 255 } }, count = 16, life = { 0.7, 1 }, speed = { 8, 13 }, spread = 70, up = -30, drag = 1, size = { 0.14, 0.24, 0.12 }, spin = { -200, 200 }, glow = 0.35, y = 0.1 },
			{ texture = "star4", color = { { 255, 255, 255 } }, count = 9, life = { 0.45, 0.7 }, speed = { 1, 3 }, spread = 180, up = 0, drag = 2, size = { 0, 0.26, 0 }, spin = { 90, 140 }, glow = 0.9, y = 0.6 },
		},
		ring = { color = { 90, 210, 255 }, from = 0.3, to = 1.3, seconds = 0.45, flat = true },
	},
	TRex = { -- Legendary, Dino Valley: the stomp raises dust and stones, the roar rings out
		layers = {
			{ texture = "puff", color = { { 214, 186, 140 }, { 170, 140, 100 } }, count = 12, life = { 0.6, 0.9 }, speed = { 4, 7 }, spread = 85, up = 2, drag = 3, size = { 0.14, 0.28, 0.34 }, spin = { -40, 40 }, glow = 0, y = 0.02 },
			{ texture = "rocks", color = { { 150, 120, 90 } }, count = 9, life = { 0.6, 0.9 }, speed = { 8, 13 }, spread = 60, up = -40, drag = 0.5, size = { 0.08, 0.1, 0.08 }, spin = { -300, 300 }, glow = 0, y = 0.05 },
		},
		ring = { color = { 255, 200, 110 }, from = 0.4, to = 1.5, seconds = 0.5, flat = false },
		shake = 0.3,
	},
	Phoenix = { -- Mythic, Magma Core: it flares up in flames at the top of its rise and sheds embers
		layers = {
			{ texture = "flameTall", color = { { 255, 225, 120 }, { 255, 110, 40 } }, count = 12, life = { 0.5, 0.75 }, speed = { 2, 4 }, spread = 50, up = 8, drag = 1, size = { 0.25, 0.46, 0.15 }, spin = { -20, 20 }, glow = 0.4, y = 0.25 },
			{ texture = "glow", color = { { 255, 200, 90 }, { 255, 90, 30 } }, count = 26, life = { 0.8, 1.4 }, speed = { 3, 7 }, spread = 180, up = 5, drag = 1.5, size = { 0.05, 0.06, 0 }, spin = { 0, 0 }, glow = 1, y = 0.5 },
		},
		ring = { color = { 255, 150, 50 }, from = 0.3, to = 1.4, seconds = 0.45, flat = false },
	},
	CoreDragon = { -- Secret, Magma Core: lava flames rise round it, dark smoke rolls, embers fly
		layers = {
			{ texture = "flameBush", color = { { 255, 180, 70 }, { 230, 60, 20 } }, count = 14, life = { 0.6, 0.9 }, speed = { 2, 4 }, spread = 50, up = 6, drag = 1, size = { 0.22, 0.42, 0.15 }, spin = { -30, 30 }, glow = 0.35, y = 0.05 },
			{ texture = "puff", color = { { 95, 65, 75 }, { 55, 40, 50 } }, count = 9, life = { 0.9, 1.3 }, speed = { 1.5, 3 }, spread = 70, up = 3, drag = 2, size = { 0.25, 0.42, 0.5 }, spin = { -30, 30 }, glow = 0, y = 0.15 },
			{ texture = "glow", color = { { 255, 170, 60 }, { 255, 60, 20 } }, count = 26, life = { 0.8, 1.3 }, speed = { 3, 7 }, spread = 180, up = 4, drag = 1.2, size = { 0.05, 0.06, 0 }, spin = { 0, 0 }, glow = 1, y = 0.45 },
		},
		ring = { color = { 255, 90, 40 }, from = 0.4, to = 1.7, seconds = 0.55, flat = true },
		shake = 0.4,
	},
}
C.FlashSize = 0.4 -- the rarity's flash star, as a share of the animal's height (capped at 3 studs), ahead of its face
C.LayerPoints = 6 -- each layer bursts from this many points round the animal's outline
C.LayerRadius = 0.9 -- how far out those points are, as a share of half the animal's widest side

return C
