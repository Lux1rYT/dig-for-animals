--!strict
-- Dig for Animals: ShovelFxConfig
-- Install: ReplicatedStorage/Game/ShovelFxConfig (ModuleScript)
--
-- Every shovel's own effects (client only, cosmetic): what it wears while carried (aura), what happens where its
-- blade hits the ground on every dig (hit), and what its power strike adds (strike). Built from drawn textures
-- (VfxTextures) in the style Max asked for on 2026-11-26: layered, timed, three tones, themed to the shovel.
-- The client module ShovelFx turns these tables into ParticleEmitters; nothing here changes an outcome.
-- The hit and strike recipes are kept but not used while ArtConfig.DigFx has them off (Max, 2026-11-26: no
-- effects when digging); the aura is still drawn.
--
-- A layer is one emitter:  kind, texture, colour role, count, size (studs), then optional overrides.
--   colour roles   "main", "hot", "dark", "accent" of the shovel's palette, "a>b" for a fade from a to b, "rainbow"
--   d              seconds after the blade lands          y / x      studs above the ground / to the side
--   rot, spin      degrees, degrees per second            g          gravity (negative = floats up)
--   rep, gap       play it rep times, gap seconds apart   at         aura only: "Blade", "Tip" or "@PartName"
-- Status: run in Studio (2026-11-26).

type Layer = { [string]: any }

local C = {}

C.hitBeyond = 110 -- studs from the camera: other players' dig hits are not drawn past this
C.hitScale = { 1.3, 0.03 } -- a hit's size = first + tier * second
C.bladeBox = { 1.5, 1.7, 0.6 } -- studs: the box round the blade that aura layers at "Blade" are born in
-- Auras grow with the tier, so a top shovel is plainly busier than a starter one: size and rate are multiplied by
-- 1 + tier * these. Fire layers ("flame") are sized by hand and left alone.
C.auraGrow = { size = 0.035, rate = 0.07 }
C.swingBurst = 0.7 -- on a dig swing each aura layer bursts this share of its per-second rate
C.lightFrom = 10 -- shovels from this tier carry a small light in their main colour
C.light = { range = 8, brightness = 0.9 }
C.trailFrom = 10 -- and leave a streak when swung
C.trailSeconds = 0.26

-- How each colour role is drawn. le = LightEmission (1 = pure glow, 0 = solid paint), bright = Brightness.
-- Solid paint is what stays visible against the sunlit cliff; glow is for cores and sparks.
C.Roles = {
	hot = { le = 0.6, bright = 1.8 },
	main = { le = 0.1, bright = 1.05 }, -- brighter than this washes a tint out to yellow-white (measured)
	accent = { le = 0.1, bright = 1.05 },
	dark = { le = 0, bright = 1 },
	rainbow = { le = 0.3, bright = 1.3 },
}
C.Rainbow = { { 255, 90, 190 }, { 255, 215, 70 }, { 80, 235, 170 }, { 90, 170, 255 }, { 190, 120, 255 } }

-- The kinds of layer. grow = size over life as multiples of the layer's size; alpha = transparency over life.
C.Kinds = {
	-- ground hits and strikes
	pop = { life = { 0.26, 0.34 }, y = 0.7, z = 1, grow = { { 0, 0.35 }, { 0.25, 1 }, { 1, 1.15 } }, alpha = { { 0, 0 }, { 0.45, 0 }, { 1, 1 } } },
	flat = { life = { 0.38, 0.46 }, y = 0.08, speed = { 0.01, 0.01 }, flat = true, grow = { { 0, 0.3 }, { 0.35, 0.85 }, { 1, 1 } }, alpha = { { 0, 0.05 }, { 0.5, 0.35 }, { 1, 1 } } },
	spray = { life = { 0.45, 0.7 }, y = 0.3, speed = { 9, 17 }, spread = 55, g = 48, drag = 1, spin = { -260, 260 }, grow = { { 0, 1 }, { 0.7, 0.85 }, { 1, 0 } }, alpha = { { 0, 0 }, { 0.8, 0 }, { 1, 0.6 } } },
	rise = { life = { 0.45, 0.75 }, y = 0.3, speed = { 2, 5 }, spread = 28, g = -5, drag = 1.5, rot = { -15, 15 }, spin = { -40, 40 }, grow = { { 0, 0.45 }, { 0.3, 1 }, { 1, 0.6 } }, alpha = { { 0, 0 }, { 0.55, 0.1 }, { 1, 1 } } },
	slash = { life = { 0.22, 0.28 }, y = 1.2, z = 0.6, grow = { { 0, 0.55 }, { 0.3, 1 }, { 1, 1.12 } }, alpha = { { 0, 0 }, { 0.4, 0 }, { 1, 1 } } },
	bolt = { life = { 0.07, 0.11 }, y = 0.45, tall = true, z = 0.8, rot = { -12, 12 }, squash = 0.9, rep = 3, gap = 0.05, grow = { { 0, 1 }, { 1, 1 } }, alpha = { { 0, 0 }, { 0.7, 0 }, { 1, 1 } } },
	glow = { life = { 0.28, 0.36 }, y = 0.6, z = -0.5, grow = { { 0, 0.5 }, { 0.2, 1 }, { 1, 1.2 } }, alpha = { { 0, 0.35 }, { 1, 1 } } },
	-- auras (on the shovel)
	twinkle = { life = { 0.5, 0.9 }, spin = { 60, 120 }, locked = true, z = 0.4, grow = { { 0, 0 }, { 0.3, 1 }, { 1, 0 } }, alpha = { { 0, 0 }, { 1, 0 } } },
	drift = { life = { 1.2, 2 }, speed = { 0.4, 1.1 }, spread = 180, g = -0.7, spin = { -90, 90 }, grow = { { 0, 0 }, { 0.25, 1 }, { 1, 0 } }, alpha = { { 0, 0 }, { 1, 0 } } },
	fall = { life = { 1, 1.6 }, speed = { 0.3, 0.8 }, spread = 180, g = 6, spin = { -120, 120 }, grow = { { 0, 1 }, { 0.8, 1 }, { 1, 0 } }, alpha = { { 0, 0 }, { 1, 0 } } },
	flame = { life = { 0.45, 0.75 }, speed = { 0.3, 0.9 }, spread = 180, g = -15, le = 0.45, bright = 1.6, rot = { -12, 12 }, spin = { -30, 30 }, z = 0.2, grow = { { 0, 0.5 }, { 0.3, 1 }, { 1, 0.3 } }, alpha = { { 0, 0.1 }, { 0.6, 0.25 }, { 1, 1 } } },
	wisp = { life = { 0.9, 1.4 }, speed = { 0.3, 0.7 }, spread = 180, g = -3, spin = { -30, 30 }, z = -0.3, grow = { { 0, 0.5 }, { 1, 1.2 } }, alpha = { { 0, 1 }, { 0.25, 0.4 }, { 1, 1 } } },
	arc = { life = { 0.07, 0.13 }, locked = true, z = 0.5, grow = { { 0, 1 }, { 1, 1 } }, alpha = { { 0, 0 }, { 0.7, 0 }, { 1, 1 } } },
}

local function layer(k: string, t: string, c: any, n: number, s: number, x: Layer?): Layer
	local l: Layer = { k = k, t = t, c = c, n = n, s = s }
	if x then
		for key, value in x do
			l[key] = value
		end
	end
	return l
end
-- ground layers
local function pop(t: string, c: any, s: number, x: Layer?): Layer
	return layer("pop", t, c, 1, s, x)
end
local function flat(t: string, c: any, s: number, x: Layer?): Layer
	return layer("flat", t, c, 1, s, x)
end
local function spray(t: string, c: any, n: number, s: number, x: Layer?): Layer
	return layer("spray", t, c, n, s, x)
end
local function rise(t: string, c: any, n: number, s: number, x: Layer?): Layer
	return layer("rise", t, c, n, s, x)
end
local function slash(t: string, c: any, s: number, angle: number, x: Layer?): Layer
	local l = layer("slash", t, c, 1, s, x)
	l.rot = { angle - 6, angle + 6 }
	return l
end
local function bolt(t: string, c: any, s: number, x: Layer?): Layer
	return layer("bolt", t, c, 1, s, x)
end
-- aura layers: k = kind, rate = particles per second, at = where on the shovel
local function aura(k: string, t: string, c: any, rate: number, s: number, at: string, x: Layer?): Layer
	local l = layer(k, t, c, 0, s, x)
	l.rate = rate
	l.at = at
	return l
end

local UPRIGHT = { 0, 0 } -- rot for shapes that must stand up (tufts, spikes, fangs)
local SOIL, TAN = { 110, 74, 46 }, { 214, 178, 132 }

-- The power strike: the shovel's own hit, this much bigger and busier, plus these layers in its palette.
C.Strike = {
	scale = 1.7, -- the shovel's own hit layers are this much bigger in a strike
	count = 2, -- and throw this many times more bits
	commonScale = 0.9, -- size of the layers below (their sizes are in studs for a mid-size strike)
	common = {
		pop("gear", "hot", 5.4),
		pop("starHalftone", "accent", 6.6, { d = 0.03, life = { 0.14, 0.18 } }),
		pop("hotBurst", "hot", 5.5, { life = { 0.1, 0.14 } }),
		flat("rays", "hot", 11, { life = { 0.26, 0.32 } }),
		flat("cloudRing", "dark", 12, { life = { 0.5, 0.62 }, d = 0.04 }),
		flat("cracks", "dark", 9, { life = { 0.9, 1.2 }, alpha = { { 0, 0.1 }, { 0.7, 0.3 }, { 1, 1 } } }),
		rise("puff", "main>dark", 8, 2.7, { spread = 85, speed = { 5, 11 }, life = { 0.5, 0.85 }, d = 0.03 }),
		rise("puffStar", "hot>main", 6, 2.2, { spread = 70, speed = { 4, 9 }, life = { 0.45, 0.75 }, d = 0.06 }),
	},
	fire = {
		rise("flameTall", "hot>main", 9, 3.2, { spread = 35, speed = { 6, 14 }, life = { 0.35, 0.6 } }),
		rise("flames", "main", 6, 2.8, { spread = 50, speed = { 3, 8 }, fps = 10, d = 0.05 }),
		spray("flameDrop", "hot", 14, 0.55, { speed = { 12, 26 }, g = 26 }),
	},
	bolts = { -- drawn lightning, flickering; a shovel's "bolts" number scales how many
		bolt("bolt", "main", 9, { x = -1.6, rep = 4 }),
		bolt("boltThin", "hot", 8, { x = 1.4, rep = 4, d = 0.03 }),
		bolt("boltBranch", "main", 7, { x = 0.3, rep = 3, d = 0.06 }),
	},
}

C.Shovels = {
	-- GRASS ROOTS: wood, tin and iron; leaves and soil ---------------------------------------------------------------
	[1] = { -- Twig Scoop: splinters and leaves
		pal = { main = { 127, 178, 74 }, hot = { 240, 246, 200 }, dark = { 96, 62, 34 }, accent = { 196, 128, 66 } },
		aura = { aura("fall", "leaf", "main", 0.7, 0.32, "Blade") },
		hit = {
			pop("burstStar", "hot", 1.8),
			spray("shard", "accent", 5, 0.5, { squash = 1.2 }),
			spray("leaf", "main", 4, 0.42, { g = 14, drag = 2.5 }),
			rise("puff", TAN, 2, 1.3),
		},
	},
	[2] = { -- Sprout Trowel: a tuft sprouts where it lands
		pal = { main = { 109, 176, 58 }, hot = { 226, 255, 170 }, dark = SOIL, accent = { 147, 168, 158 } },
		aura = { aura("twinkle", "star4", "hot", 1, 0.3, "Blade") },
		hit = {
			pop("flameSmall", "main", 2.1, { rot = UPRIGHT, y = 0.8 }),
			spray("leaf", "main", 5, 0.4, { g = 14, drag = 2.5 }),
			spray("rocks", "dark", 4, 0.4),
			flat("ringThin", "hot", 3),
		},
	},
	[3] = { -- Garden Spade: clods and grass blades
		pal = { main = { 150, 156, 168 }, hot = { 255, 255, 255 }, dark = SOIL, accent = { 127, 178, 74 } },
		aura = { aura("fall", "rocks", "dark", 0.5, 0.2, "Tip") },
		hit = {
			pop("burst", "hot", 2),
			pop("flameSpike", "accent", 1.9, { rot = UPRIGHT, y = 0.8, d = 0.02 }),
			spray("rocks", "dark", 6, 0.5),
			rise("puff", TAN, 2, 1.4),
		},
	},
	-- CLAY BURROWS: copper and terracotta ------------------------------------------------------------------------------
	[4] = { -- Copper Spade: copper sparks
		pal = { main = { 226, 147, 106 }, hot = { 255, 236, 200 }, dark = { 122, 46, 42 }, accent = { 224, 106, 60 } },
		aura = { aura("twinkle", "star4", "hot", 1.2, 0.35, "Blade") },
		hit = {
			pop("burstSpin", "hot", 2.2),
			spray("star4", "accent", 6, 0.36, { speed = { 12, 22 }, g = 30 }),
			spray("rocks", "dark", 4, 0.42),
			flat("ringThin", "main", 3.4),
			rise("puff", "accent", 2, 1.4),
		},
	},
	[5] = { -- Clay Scoop: a wet clay splat
		pal = { main = { 217, 98, 58 }, hot = { 255, 214, 170 }, dark = { 122, 46, 42 }, accent = { 241, 227, 192 } },
		aura = { aura("fall", "sphere", "main", 0.7, 0.16, "Tip", { g = 10 }) },
		hit = {
			flat("burst", "main", 3.4, { life = { 0.5, 0.6 } }),
			spray("sphere", "main", 7, 0.3),
			pop("burstStar", "hot", 1.8),
			rise("puff", "accent", 2, 1.4),
		},
	},
	[6] = { -- Clay Cutter: a saw cut with gold sparks
		pal = { main = { 222, 138, 92 }, hot = { 255, 230, 150 }, dark = { 122, 46, 42 }, accent = { 217, 169, 58 } },
		aura = { aura("twinkle", "star4", "accent", 1.5, 0.35, "Blade") },
		hit = {
			slash("slash", "hot", 3.4, -20),
			slash("slashThin", "accent", 3.8, -20, { d = 0.03 }),
			spray("star4", "accent", 7, 0.36, { speed = { 12, 22 }, g = 30 }),
			spray("rocks", "dark", 3, 0.4),
			rise("puff", "main", 2, 1.4),
		},
	},
	-- STONE CAVES: steel and gold --------------------------------------------------------------------------------------
	[7] = { -- Rivet Shovel: a hard steel clang
		pal = { main = { 142, 155, 176 }, hot = { 255, 250, 220 }, dark = { 62, 70, 86 }, accent = { 242, 194, 48 } },
		aura = { aura("twinkle", "star4", "hot", 1.2, 0.35, "Blade") },
		hit = {
			pop("gear", "hot", 2.4),
			pop("hotStar", "accent", 1.7, { d = 0.02 }),
			spray("rocks", "main", 6, 0.45),
			spray("star4", "accent", 5, 0.34, { speed = { 12, 22 }, g = 30 }),
			rise("puff", "main", 2, 1.4),
		},
	},
	[8] = { -- Quarry Splitter: the rock splits
		pal = { main = { 154, 166, 186 }, hot = { 255, 255, 255 }, dark = { 62, 70, 86 }, accent = { 242, 194, 48 } },
		aura = { aura("fall", "rocks", "main", 0.8, 0.2, "Tip") },
		hit = {
			flat("cracks", "dark", 4.6, { life = { 0.7, 0.85 } }),
			pop("burst", "hot", 2.6),
			slash("slash", "hot", 3, 40),
			slash("slash", "hot", 3, -40, { d = 0.02 }),
			spray("rocks", "main", 9, 0.6),
			rise("puff", "main", 3, 1.7),
		},
	},
	[9] = { -- Gilded Miner: a shower of gold
		pal = { main = { 232, 185, 58 }, hot = { 255, 250, 210 }, dark = { 150, 100, 20 }, accent = { 185, 196, 214 } },
		aura = { aura("twinkle", "star4", "hot", 2.5, 0.45, "Blade"), aura("drift", "star4", "main", 1.5, 0.25, "Blade") },
		hit = {
			pop("star8", "main", 2.8),
			pop("hotStar", "hot", 2, { d = 0.02 }),
			spray("star4", "main", 8, 0.4, { speed = { 10, 20 }, g = 30 }),
			spray("sphere", "main", 5, 0.22),
			flat("ringThin", "hot", 3.6),
		},
	},
	-- HIDDEN LAKE: water ---------------------------------------------------------------------------------------------------
	[10] = { -- Lily Pad Spade: ripples on a pond
		pal = { main = { 40, 205, 225 }, hot = { 232, 255, 255 }, dark = { 22, 70, 150 }, accent = { 57, 224, 216 } },
		aura = { aura("drift", "bubbleRing", "hot", 2.2, 0.3, "Blade", { g = -2 }), aura("fall", "drop", "hot", 1.5, 0.3, "Tip", { g = 12, rot = { 180, 180 }, spin = { 0, 0 } }) },
		hit = {
			flat("ringThin", "hot", 3.6),
			flat("ringThin", "main", 5.2, { d = 0.08 }),
			pop("burstStar", "hot", 1.8),
			spray("drop", "hot", 8, 0.42, { rot = { 180, 180 }, spin = { 0, 0 } }),
			rise("bubbleRing", "hot", 4, 0.4, { spread = 60 }),
		},
	},
	[11] = { -- Tail Fin: a tail slap
		pal = { main = { 50, 140, 235 }, hot = { 220, 250, 255 }, dark = { 26, 50, 130 }, accent = { 47, 203, 174 } },
		aura = { aura("drift", "bubbleRing", "hot", 3, 0.3, "Blade", { g = -2 }), aura("drift", "bubble", "accent", 1, 0.4, "Blade", { g = -2 }) },
		hit = {
			slash("slash", "hot", 3.8, 200),
			slash("slashSoft", "main", 4.2, 200, { d = 0.02 }),
			spray("drop", "hot", 9, 0.42, { rot = { 180, 180 }, spin = { 0, 0 } }),
			flat("ringThin", "hot", 4),
			rise("bubbleRing", "hot", 5, 0.4, { spread = 60 }),
		},
	},
	[12] = { -- Stillwater Spade: a burst of frost
		pal = { main = { 130, 230, 235 }, hot = { 255, 255, 255 }, dark = { 40, 90, 150 }, accent = { 75, 227, 138 } },
		aura = { aura("fall", "snow", "hot", 2, 0.3, "Blade", { g = 2.5, spin = { -40, 40 } }), aura("wisp", "cloud", "hot", 1.2, 1, "Blade", { g = 1 }) },
		hit = {
			pop("impactRing", "hot", 2.6),
			spray("shard", "main", 8, 0.5),
			spray("snow", "hot", 5, 0.4, { g = 20, drag = 2 }),
			rise("cloud", "hot", 3, 1.6, { g = 0 }),
			flat("ringSmoke", "hot", 4.2),
		},
	},
	-- CRYSTAL CAVERNS: amethyst --------------------------------------------------------------------------------------------
	[13] = { -- Amethyst Edge: a clean crystal cut
		pal = { main = { 172, 108, 246 }, hot = { 244, 226, 255 }, dark = { 58, 26, 118 }, accent = { 95, 235, 205 } },
		aura = { aura("drift", "shard", "main", 1.6, 0.3, "Blade"), aura("twinkle", "star4", "accent", 1.5, 0.4, "Blade") },
		hit = {
			slash("slash", "main", 3.6, -30),
			pop("star4", "hot", 2.2, { rot = UPRIGHT }),
			spray("shard", "main", 8, 0.5),
			spray("star4", "accent", 4, 0.3, { g = 30 }),
			flat("ringThin", "hot", 3.6),
		},
	},
	[14] = { -- Shard Spade: the shard cracks with mint lightning
		pal = { main = { 172, 108, 246 }, hot = { 220, 255, 246 }, dark = { 58, 26, 118 }, accent = { 95, 235, 205 } },
		bolts = 1,
		aura = { aura("twinkle", "star4", "accent", 2.5, 0.4, "Blade"), aura("drift", "shard", "main", 1.2, 0.3, "Blade"), aura("arc", "arcs", "accent", 1.5, 1.3, "Blade") },
		hit = {
			pop("burst", "main", 2.6),
			bolt("bolt", "accent", 3.2, { rep = 2 }),
			spray("shard", "main", 8, 0.5),
			spray("crystal", "main", 3, 0.55),
			pop("star4", "hot", 2, { rot = UPRIGHT, d = 0.02 }),
		},
	},
	[15] = { -- Geode Cluster: crystals erupt from the ground
		pal = { main = { 186, 120, 250 }, hot = { 255, 255, 255 }, dark = { 58, 26, 118 }, accent = { 245, 150, 255 } },
		bolts = 1,
		aura = { aura("drift", "shard", "accent", 2, 0.32, "Blade"), aura("twinkle", "star4", "hot", 3, 0.45, "Blade"), aura("arc", "arcs", "accent", 1.5, 1.4, "Blade") },
		hit = {
			pop("flameSpike", "main", 3.4, { rot = UPRIGHT, y = 1.1 }),
			pop("flameSpike", "accent", 2.4, { rot = { -30, 30 }, y = 0.9, d = 0.03 }),
			spray("shard", "accent", 10, 0.5),
			spray("star4", "hot", 6, 0.32, { g = 30 }),
			flat("ringSpiral", "hot", 4, { spin = { 200, 300 } }),
		},
	},
	-- DINO VALLEY: bone and amber ------------------------------------------------------------------------------------------
	[16] = { -- Jawbone: a bite
		pal = { main = { 238, 230, 208 }, hot = { 255, 222, 140 }, dark = { 90, 70, 50 }, accent = { 255, 138, 30 } },
		fire = true,
		aura = { aura("flame", "flameTall", "accent", 5, 1, "@GlowA"), aura("flame", "flameDrop", "hot", 3, 0.45, "@GlowA"), aura("fall", "rocks", "main", 0.6, 0.18, "Tip") },
		hit = {
			pop("fangs", "main", 2.9, { rot = UPRIGHT, y = 1.1, life = { 0.22, 0.28 } }),
			slash("slash", "accent", 3.4, 180, { d = 0.02 }),
			spray("rocks", "main", 6, 0.42),
			spray("flameDrop", "accent", 5, 0.42, { g = 20 }),
			rise("puff", "dark", 2, 1.4),
		},
	},
	[17] = { -- Amber Leaf: a whirl of leaves
		pal = { main = { 245, 166, 35 }, hot = { 255, 240, 180 }, dark = { 110, 72, 20 }, accent = { 95, 190, 82 } },
		aura = { aura("fall", "leaf", "accent", 2, 0.35, "Blade", { g = 3 }), aura("twinkle", "star4", "hot", 2, 0.4, "Blade") },
		hit = {
			flat("ringSpiral", "main", 4.2, { spin = { 260, 340 } }),
			pop("burstSpin", "hot", 2.6),
			spray("leaf", "accent", 8, 0.5, { g = 12, drag = 2.2, spin = { -420, 420 } }),
			spray("leaf", "main", 4, 0.42, { g = 12, drag = 2.2, spin = { -420, 420 } }),
			rise("star4", "hot", 5, 0.4, { spread = 70 }),
		},
	},
	[18] = { -- Ribclaw: three claw marks
		pal = { main = { 255, 138, 30 }, hot = { 255, 236, 170 }, dark = { 70, 46, 26 }, accent = { 238, 230, 208 } },
		fire = true,
		aura = { aura("flame", "flameTall", "main>accent", 9, 1.6, "@GlowA"), aura("flame", "flameDrop", "hot", 4, 0.5, "@GlowA"), aura("twinkle", "star4", "hot", 1.5, 0.4, "Blade") },
		hit = {
			slash("slashSmall", "dark", 3.8, -35, { x = -0.8 }),
			slash("slashSmall", "main", 3.8, -35, { d = 0.02 }),
			slash("slashSmall", "hot", 3.8, -35, { x = 0.8, d = 0.04 }),
			pop("flameBush", "main", 2.2, { rot = UPRIGHT, y = 0.8 }),
			spray("flameDrop", "hot", 6, 0.42, { g = 20 }),
			spray("rocks", "accent", 4, 0.4),
		},
	},
	-- MAGMA CORE: fire ---------------------------------------------------------------------------------------------------------
	[19] = { -- Crackstone: the ground cracks and glows
		pal = { main = { 255, 110, 20 }, hot = { 255, 226, 130 }, dark = { 40, 34, 38 }, accent = { 214, 46, 22 } },
		fire = true,
		aura = { aura("flame", "flameTall", "main>accent", 9, 1.6, "@GlowA"), aura("flame", "flameDrop", "hot", 6, 0.5, "@GlowA"), aura("wisp", "puff", "accent>dark", 1.5, 1, "Blade") },
		hit = {
			flat("cracks", "dark", 5.2, { life = { 0.8, 0.95 } }),
			flat("cracks", "hot>main", 4.6, { life = { 0.7, 0.85 }, le = 0.8, bright = 4 }),
			pop("burst", "hot", 2),
			spray("flameDrop", "hot", 8, 0.42, { g = 20 }),
			spray("rocks", "dark", 6, 0.48),
			rise("flameTall", "hot>main", 3, 1.8, { spread = 30 }),
			rise("puff", "accent>dark", 3, 1.6),
		},
	},
	[20] = { -- Magma Fin: a blade of flame
		pal = { main = { 255, 110, 20 }, hot = { 255, 226, 130 }, dark = { 40, 34, 38 }, accent = { 226, 44, 18 } },
		fire = true,
		bolts = 1,
		aura = { aura("flame", "flameTall", "main>accent", 13, 2, "@GlowA"), aura("flame", "flames", "hot>main", 6, 1.5, "@GlowA", { fps = 10 }), aura("flame", "flameDrop", "hot", 6, 0.45, "@GlowA"), aura("wisp", "puff", "accent>dark", 1.8, 1.1, "Blade") },
		hit = {
			slash("slash", "main", 4.2, -25),
			slash("slashSoft", "hot", 3.6, -25, { d = 0.02 }),
			pop("flameBush", "hot>main", 2.8, { rot = UPRIGHT, y = 0.9 }),
			spray("flameDrop", "hot", 8, 0.45, { g = 20 }),
			spray("sphere", "main", 5, 0.25),
			rise("flameTall", "hot>main", 4, 2, { spread = 30 }),
			rise("puff", "accent>dark", 2, 1.5),
		},
	},
	[21] = { -- Molten Heart: a small eruption
		pal = { main = { 255, 110, 20 }, hot = { 255, 244, 200 }, dark = { 40, 34, 38 }, accent = { 226, 44, 18 } },
		fire = true,
		bolts = 2,
		aura = { aura("flame", "flameTall", "main>accent", 16, 2.4, "@GlowA"), aura("flame", "flames", "hot>main", 8, 1.8, "@GlowB", { fps = 10 }), aura("flame", "flameDrop", "hot", 8, 0.5, "@GlowA"), aura("wisp", "puff", "accent>dark", 2.2, 1.2, "Blade") },
		hit = {
			pop("flameSpike", "main", 4, { rot = UPRIGHT, y = 1.3 }),
			pop("flameBush", "hot", 3.2, { rot = UPRIGHT, y = 1, d = 0.02 }),
			pop("gear", "hot", 2.6),
			flat("cloudRing", "dark", 5.4, { life = { 0.45, 0.55 } }),
			flat("cracks", "hot>main", 4.4, { life = { 0.7, 0.85 }, le = 0.8, bright = 4 }),
			spray("rocks", "dark", 7, 0.55),
			spray("flameDrop", "hot", 10, 0.45, { g = 20 }),
			rise("flames", "hot>main", 5, 2.2, { spread = 40, fps = 10 }),
			rise("puff", "accent>dark", 3, 1.7, { d = 0.05 }),
		},
	},
	-- BEYOND THE CORE: stars and light ---------------------------------------------------------------------------------------
	[22] = { -- Star Metal: a falling star lands
		pal = { main = { 120, 150, 255 }, hot = { 255, 255, 255 }, dark = { 26, 36, 110 }, accent = { 255, 243, 176 } },
		bolts = 2,
		aura = { aura("twinkle", "star4", "hot", 4, 0.5, "Blade"), aura("drift", "star4", "accent", 2, 0.3, "Blade"), aura("arc", "arcs", "main", 1.5, 1.4, "Blade") },
		hit = {
			pop("star8", "accent", 3.2),
			pop("hotStar", "hot", 2.4, { d = 0.02 }),
			bolt("boltThin", "hot", 3, { rep = 2 }),
			spray("star4", "accent", 9, 0.42, { g = 26 }),
			spray("crystal", "dark", 4, 0.5),
			flat("ringSpiral", "main", 4.4, { spin = { 200, 300 } }),
		},
	},
	[23] = { -- Dawn Blade: a cut of sunlight
		pal = { main = { 255, 226, 120 }, hot = { 255, 255, 255 }, dark = { 30, 42, 124 }, accent = { 255, 186, 60 } },
		bolts = 2,
		aura = { aura("flame", "cone", "main", 2.2, 2.4, "@GlowA", { g = -2, life = { 0.7, 1 } }), aura("twinkle", "star4", "hot", 5, 0.5, "Blade") },
		hit = {
			slash("slash", "hot", 4.4, -15),
			slash("slashThin", "accent", 5, -15, { d = 0.03 }),
			flat("rays", "main", 5.6, { spin = { 60, 90 } }),
			pop("cone", "hot", 4.2, { rot = UPRIGHT, y = 2.2, life = { 0.25, 0.32 } }),
			spray("star4", "accent", 8, 0.4, { g = 26 }),
		},
	},
	[24] = { -- Prism Crown: light splits into every colour
		pal = { main = { 255, 255, 255 }, hot = { 255, 255, 255 }, dark = { 30, 42, 124 }, accent = { 255, 243, 176 } },
		bolts = 3,
		aura = { aura("twinkle", "star4", "rainbow", 6, 0.5, "Blade"), aura("drift", "shard", "rainbow", 3, 0.32, "Blade"), aura("arc", "arcs", "rainbow", 1.5, 1.5, "Blade") },
		hit = {
			flat("rainbowRing", "hot", 5.2, { le = 0.6, bright = 3 }),
			flat("rays", "rainbow", 6, { spin = { 60, 90 } }),
			pop("star8", "rainbow", 3.4),
			pop("hotStar", "hot", 2.6, { d = 0.02 }),
			spray("shard", "rainbow", 10, 0.5),
			spray("star4", "rainbow", 8, 0.42, { g = 26 }),
		},
	},
}

return C
