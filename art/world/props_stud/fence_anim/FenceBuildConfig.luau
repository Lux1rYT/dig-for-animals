--!strict
-- Dig for Animals: FenceBuildConfig
-- Install: fold into GameConfig.Plot.fences.build (game code's call), or ReplicatedStorage/Game/FenceBuildConfig.
--
-- Every tunable of FenceBuild, the build-in that plays when a plot's fence goes up a level (Max, 2026-12-18: "Create
-- an animation like these when the fences get upgraded", after the TikTok fence study). Times are seconds from the
-- click; the hit (T) is when the gate slams down. Sizes are studs. Colours are { r, g, b }.
-- Status: reviewed, run in a test copy only (2026-12-18).

return {
	-- How pieces are hidden before they rise: "LocalTransparencyModifier" in the game (client only, the server's
	-- Transparency untouched); "Transparency" only for a test place where the first does not draw.
	hideWith = "LocalTransparencyModifier",

	-- Beat 1, anticipation (0 - 0.45 s): dust runs round the plot, the old fence sinks (only if the server keeps it
	-- that long: README), the gate shivers.
	dust = { at = 0.02, perSide = 8 },
	sink = { from = 0, seconds = 0.35 },
	shiver = { from = 0.15, to = 0.45, amp = 0.12, hz = 22 },

	-- Beat 2, the build (0.45 - 2.67 s): every piece rises out of the ground in turn, from the gate round both sides to
	-- the back middle, mirrored. A piece starts at from + key * span (key 0 at the gate, 1 at the back middle), rises
	-- its own height + `below` with an overshoot over `rise` seconds, and pops at `popAt` of its rise.
	-- `cluster`: parts whose centres lie this close (studs, seen from above) rise as one piece (a post's or a corner
	-- landmark's meshes; bays stand 4 studs from posts, so they stay apart);
	-- `groupTol`: pieces this close in angle (radians) round the plot's middle share one beat (a mirrored pair).
	build = {
		from = 0.45,
		span = 2.0,
		rise = 0.22,
		below = 0.5,
		popAt = 0.45,
		sparks = 4,
		dust = 2,
		pool = 8,
		cluster = 2.5,
		groupTol = 0.03,
	},

	-- Beat 3, the hit: the plot's gate hops up and slams down (T = hop.hit). A fence with its own gate piece (a name
	-- containing "Gate") drops that piece from `heroDrop` studs above instead, landing at T.
	hop = { up = 2.55, top = 2.8, hit = 2.92, height = 1.4 },
	heroDrop = 8,
	flash = { fill = 0.45, outline = 0.1, seconds = 0.35 },
	column = { needles = 14, glow = true, glowUp = 18, glowSize = 6, glowSquash = 1.6 },
	-- the ring starts at the fence line (as in the clip, where it is born round the whole plot) and runs out past it
	ring = { r0 = 22, r1 = 62, seconds = 0.7, lift = 0.08 },
	-- a flat pool of light over the whole paddock for the hit's first moment (the clip's white flash over the plot)
	pool = { size = 34, seconds = 0.35 },
	sparkle = { perSide = 10 },
	gateDust = 10,

	-- Beat 4, settle: everything home and cleaned up at `done`.
	done = 4.4,

	-- Particle sizes (Size = half the drawn width), from the player's camera about 60 studs from the plot: the frame
	-- is about 84 studs tall there, so a 2.4 sparkle is about 6% of the frame (1.3 read as specks in the first test run).
	sizes = { spark = 2.4, sparkHot = 1.6, dust = 2.6, sideSpark = 2.6, needle = 2.8, gateDust = 3.2 },

	-- Colours. Each level's `main` is the ring, the column and half the sparkles; `ink` adds a dark edge under the
	-- ring (cool colours only: a dark ring under a warm light reads as dirt). A level not listed uses `default`.
	hot = { 255, 250, 235 },
	dustColor = { 250, 244, 228 },
	default = { main = { 255, 210, 80 } },
	levels = {
		[2] = { main = { 255, 210, 80 } }, -- sunny yellow
		[3] = { main = { 255, 150, 50 } }, -- lantern orange
		[4] = { main = { 255, 120, 190 } }, -- blossom pink
		[5] = { main = { 70, 210, 255 }, ink = { 10, 60, 120 } }, -- crystal cyan
		[6] = { main = { 255, 196, 50 } }, -- gold
	},

	-- Texture names in ReplicatedStorage.Game.VfxTextures (or raw rbxassetid strings).
	textures = { spark = "star4", dust = "puff", glow = "glow", ringShock = "ringShock", ringGlow = "ringGlow" },
}
