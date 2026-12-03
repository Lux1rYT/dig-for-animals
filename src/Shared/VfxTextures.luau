--!strict
-- Dig for Animals: VfxTextures
-- Install: ReplicatedStorage/Game/VfxTextures (ModuleScript)
--
-- Effect textures by name. Every id was read on 2026-11-26 from the texture library of the "VFX Studio" plugin
-- that Max installed in Studio (its window lists 9,178 textures; these were picked from contact sheets). They are
-- other creators' public images, offered by that plugin for use in effects. If one is ever taken down its layer
-- simply draws nothing: swap the id here. Our own (drawn by us, uploaded by Max under SlopLab): `dropCrack` and the
-- four crater crack textures.
--   alpha = false  the image has a black background: only for glowing (additive) layers
--   grid           flipbook layout, for sheets that hold several pictures
--   lift           the picture is dark grey: its colour is brightened by this much so a tint still shows
-- Status: run in Studio (2026-11-26, through ShovelFx's auras and strikes).

local function id(n: number): string
	return "rbxassetid://" .. tostring(n)
end

local VfxTextures = {
	-- impact shapes
	burst = { id = id(12362669248) }, burstStar = { id = id(12363669361) }, burstSpin = { id = id(12363670656) }, burstRing = { id = id(12363668164) },
	gear = { id = id(12363669800) }, impactRing = { id = id(12363667534) }, star8 = { id = id(17426572844) }, starHalftone = { id = id(124781299247336) },
	star4 = { id = id(15214318786) }, hotStar = { id = id(11037530290), alpha = false }, hotBurst = { id = id(11037533922), alpha = false },
	-- rings and ground marks
	ringThin = { id = id(100035775651006) }, ringSpiral = { id = id(12362687183) }, ringSmoke = { id = id(10372847108) }, ringArc = { id = id(15814661677) },
	cracks = { id = id(13530570401) }, rays = { id = id(15773612675) }, rainbowRing = { id = id(103830849790057) },
	-- the shovel drop's landing crack: art/vfx/drop_crack.png (white on clean alpha, one image), uploaded 2026-12-02 as
	-- Decal 83985837695588; this is the image inside it (particles and Decals need the image id)
	dropCrack = { id = id(129621164326508) },
	-- big ground cracks (our own art, art/vfx/cracks/, drawn by oneshot-vfx scripts/cracks/; uploaded by Max under
	-- SlopLab as Images 2026-12-03). Use the ink (Color dark, LightEmission 0, ZOffset 0.3) over its glow copy
	-- (additive, ZOffset 0.25) at ONE fixed rotation; tested in the vortex crater at 18-30 Size.
	craterNetwork = { id = id(77871678725808) }, craterNetworkGlow = { id = id(138608281286961) },
	craterCrack = { id = id(113827915999917) }, craterCrackGlow = { id = id(109239400989904) },
	-- slashes
	slash = { id = id(125684208797806) }, slashThin = { id = id(14734941171) }, slashSoft = { id = id(88807999398470) }, slashSmall = { id = id(124078039022858) },
	-- lightning
	bolt = { id = id(16892384522) }, boltThin = { id = id(13477491866) }, boltFine = { id = id(7216850022) }, boltCurl = { id = id(13580365233) },
	boltBranch = { id = id(84662118023491) }, arcs = { id = id(85741801855420), grid = "2x2" }, zigzag = { id = id(79859337113979) },
	-- fire
	flameSpike = { id = id(12363831817) }, flameTall = { id = id(12363831334) }, flameBush = { id = id(12363833404) }, flameLow = { id = id(12363829856) },
	flameDrop = { id = id(12363834464) }, flameSmall = { id = id(12363830393) }, flames = { id = id(70830661404557), grid = "2x2" }, fireCloud = { id = id(7032949469) },
	-- smoke
	puff = { id = id(109358537449853) }, puffStar = { id = id(101031505642501) }, cloudRing = { id = id(8538769350) }, cloud = { id = id(13279976915) },
	-- solid bits
	rocks = { id = id(126792616514885), grid = "4x4", lift = 2.6 }, rock = { id = id(14052938411) }, crystal = { id = id(115802455144982), lift = 1.7 }, shard = { id = id(12907658987) },
	leaf = { id = id(73999252840073) }, petal = { id = id(6602413638) }, snow = { id = id(13405484559) },
	bubble = { id = id(12363678475) }, bubbleRing = { id = id(12363676882) }, sphere = { id = id(12363686103) }, drop = { id = id(7216853129) },
	fangs = { id = id(103556185467863) }, wings = { id = id(76757201649203) },
	-- light
	cone = { id = id(12363860289) }, beam = { id = id(119237127898216) }, glow = { id = id(12189101933), alpha = false },
}

return VfxTextures
