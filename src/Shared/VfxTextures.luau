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
-- Status: run in Studio (2026-11-26). The 29 textures only the shovel effects used were removed 2026-12-07 with that
-- code (Max: "No shovel VFX").

local function id(n: number): string
	return "rbxassetid://" .. tostring(n)
end

local VfxTextures = {
	-- impact shapes
	burstRing = { id = id(12363668164) },
	star8 = { id = id(17426572844) },
	star4 = { id = id(15214318786) }, hotStar = { id = id(11037530290), alpha = false },
	-- rings and ground marks
	ringArc = { id = id(15814661677) },
	rays = { id = id(15773612675) },
	-- the shovel drop's landing crack: art/vfx/drop_crack.png (white on clean alpha, one image), uploaded 2026-12-02 as
	-- Decal 83985837695588; this is the image inside it (particles and Decals need the image id)
	dropCrack = { id = id(129621164326508) },
	-- big ground cracks (our own art, art/vfx/cracks/, drawn by oneshot-vfx scripts/cracks/; uploaded by Max under
	-- SlopLab as Images 2026-12-03). Use the ink (Color dark, LightEmission 0, ZOffset 0.3) over its glow copy
	-- (additive, ZOffset 0.25) at ONE fixed rotation; tested in the vortex crater at 18-30 Size.
	craterNetwork = { id = id(77871678725808) }, craterNetworkGlow = { id = id(138608281286961) },
	craterCrack = { id = id(113827915999917) }, craterCrackGlow = { id = id(109239400989904) },
	-- lightning
	boltFine = { id = id(7216850022) }, boltCurl = { id = id(13580365233) },
	zigzag = { id = id(79859337113979) },
	-- fire
	flameTall = { id = id(12363831334) }, flameBush = { id = id(12363833404) }, flameLow = { id = id(12363829856) },
	flameDrop = { id = id(12363834464) }, fireCloud = { id = id(7032949469) },
	-- smoke
	puff = { id = id(109358537449853) }, puffStar = { id = id(101031505642501) },
	-- solid bits
	rocks = { id = id(126792616514885), grid = "4x4", lift = 2.6 }, rock = { id = id(14052938411) }, crystal = { id = id(115802455144982), lift = 1.7 }, shard = { id = id(12907658987) },
	leaf = { id = id(73999252840073) }, petal = { id = id(6602413638) }, snow = { id = id(13405484559) },
	bubble = { id = id(12363678475) }, drop = { id = id(7216853129) },
	wings = { id = id(76757201649203) },
	-- light
	beam = { id = id(119237127898216) }, glow = { id = id(12189101933), alpha = false },
}

-- OUR ring images for the reveal (Max, 2026-12-11: "I dont want rings from the roblox studio. Use the images u created
-- in the VFX chat"). Drawn by us, so ours to ship: dig-for-animals/art/vfx/rings/<file>. Max uploads each PNG under the
-- group SlopLab; paste the IMAGE id (the image inside the upload, not the Decal id) in place of the 0. An entry left at
-- 0 is skipped, and the reveal keeps its old rings until burst, glow, shock, lines and scrap are all in (pool is
-- optional: the Divine/Celestial light pool).
local OUR_RINGS: { [string]: { file: string, image: number, grid: string? } } = {
	ringBurst = { file = "ring_burst.png", image = 99035855249241 },
	ringGlow = { file = "ring_glow.png", image = 135999819482840 },
	ringShock = { file = "ring_shock.png", image = 103987539983822 },
	ringLines = { file = "ring_lines.png", image = 113523086813358 },
	domeScrap = { file = "dome_scrap.png", image = 118434562129288, grid = "2x2" },
	groundPool = { file = "ground_pool.png", image = 95235573447438 },
}
for name, ring in OUR_RINGS do
	if ring.image > 0 then
		(VfxTextures :: any)[name] = { id = id(ring.image), grid = ring.grid }
	end
end

return VfxTextures
