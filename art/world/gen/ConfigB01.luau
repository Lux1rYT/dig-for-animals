--!strict
-- Config.B01, Blossom Valley: biome 1's part of WorldConfig (its banner comment stays in WorldConfig.luau).
-- Moved out of WorldConfig.luau on 2026-12-01 unchanged: a ModuleScript's Source holds at most 200,000 characters
-- and WorldConfig reached 201,945 with four biomes. WorldConfig requires this module as Config.B01.
-- Fix round 2 (2026-12-01, research/phase3/impl/FIX2_BRIEF.md; the cp3 review's B01 findings and XB-01, XB-03, XB-09,
-- XB-11): round 1's value ladder made the band dusty mauve and its blossoms paler than its wall. Now the blossoms are
-- the most saturated pink in the band (white-pink tops, saturated bodies, deep magenta undersides), the ceiling is warm
-- peach and the backdrop the bible's cream-to-pink bands with three rows of silhouettes; the lead's crown is one dense
-- lobed canopy; blossom trees line the ledges in groves; the north is a place; the terrace tops are a calm sage
-- checker (the shared capTop keys). The haze is research/phase3/impl/fix2_b01_ambience.luau.
-- Its code review's second pass (fix2_problems_b01.json): no two faces of different colours in one uncovered plane (the
-- lead's Heart on half studs, kit tree crowns on even or odd heights, the lip foam, the moon bridge on the grid), groves
-- on the middle lip at north (348, 20), trunks solid, the giant lantern and the balcony's XL trees as kit models on the
-- grid, the mill house clear of its niche, the gate's niche open where the fall's sheet runs, the north-east puff off
-- the landing's rail, calm flowers, three calmer cliff houses, fitted far silhouettes, the lead's petals in the open.
-- Fix round 3 (2026-12-02, research/phase3/impl/FIX3_BRIEF.md; the cp3a council: no landmark in the top floor's first
-- view, four look-alike directions, flat pink on pink, crowded lanterns):
--   Rule 1, a compass piece per direction in the top floor's strip (`compass`, and the lead's `crown`): S the Great
--     Blossom Tree's crown, moved back to ring 83-126 and up to band 119; E the pagoda lantern (the pagoda's roof tiers
--     hung from the ceiling at 90); N the golden gate, a torii on the balcony beside the landing; W the waterwheel, the
--     mill's wheel raised onto the balcony under a flume from a spring rock. They replace the round-2 identity pieces
--     there (the Pagoda Hill, Mill Falls and north-east ceiling clusters, the root mass at 90, the balcony groves at 16
--     and 269, a lantern tree and a planter of the tea garden, two far silhouettes behind the wheel).
--   The value step: the cliffs (`wallColor`, over the palette's cliff) and the ceiling a deep calm rose and berry, a
--     clear step under the tree; the kit's blossoms calmer than the lead's; the pagoda's roofs the tree's light pink.
--   The lanterns: 38 hanging paper lanterns down to 16, smaller, each a glowing box between a cap and a base on a cord
--     (no tassel, no wide discs), on shorter ropes.
--   Rule 2: three story groups on the bare middle cliff (a shrine at 90 and 345, a bamboo clump at 210).
--   The review of the first build (world session, 2026-12-02): the cords vanished against the berry ceiling (0.04 to
--     0.09 Oklab), so hung pieces read as floating: the ceiling is lifted to (186, 112, 136) (still 0.13 under the tree's
--     body; its checker step 0.070) and every cord is a dark green vine (60, 100, 56), 0.19 or more from both ceiling
--     squares and 0.36 or more from every backdrop band behind it. The golden gate went behind the north plate in the real
--     top-level camera: it is 2 studs lower and stands at ring 136, its tie beam 26 long, clear of the pavilion in plan.
--     The pagoda's roofs are the tree's light pink, 0.17 from the wall (E keeps a crimson of its own); the kit trees'
--     undersides and the cliff houses' roofs are 0.15 and 0.16 from the wall; the mill's own wheel is smaller (16), so
--     the compass wheel is the only big one.
-- Status: run in Studio 2026-12-02 (fix round 3 with its review's fixes: biome 1 rebuilt from this file by 08:38: 2,877 parts; every world check passes, self-test 7 of 7; compass pieces measured from the capture camera).
-- Ran before: fix round 3's first version, built by the world session on 2026-12-02 (2,877 parts, every B01 check
-- passes); in Studio 2026-12-01 (fix round 2: biome 1 rebuilt from these values at 23:53; every world check passes).

return {
	index = 1,
	key = "BlossomValley",
	name = "Blossom Valley",
	folder = "B01_BlossomValley",
	seed = 101,
	strongTile = false, -- the soft tile, for a bright wall
	ceilingTile = true, -- the slab's underside gets our tile (CP2 review: a flat ceiling read as a void)
	wallColor = "cliffDeep", -- fix round 3: the colour key every cliff of the shell takes over the palette's cliff (Biome01.deepWall), a clear value step under the tree
	terraces = {
		{ floor = 0.4, inner = 64, outer = 96 }, -- (2026-12-19, flicker fix: was 0, its cap top shared the plane of the next biome's ceiling slab and z-fought; 0.4 as in B05-B10) (2026-12-05, Max's floor edge: was 8; on the level line, so the stop's dirt covers it, see gen/FloorEdges.luau) lower terrace: ponds, footbridges, lanterns. At +8, not the bible's +12 (Max, 2026-12-01, option A of the Phase 3 fix spec): the bottom floor faces a 4-stud ledge and the close view sees across this terrace
		{ floor = 42.667, inner = 96, outer = 128 }, -- (2026-12-05, Max's floor edge with the final stop depths: was 36, a 3-7 stud step over level III's shallowest stops +28.7..+32.7 once intoStuds went back to 10; on the level line +42.667 it is a wall over level III and under level II's dirt) middle terrace: the landmarks' feet, the groves at its lip and the tea garden
		{ floor = 85.333, inner = 128, outer = 160 }, -- (2026-12-05, Max's floor edge: was 88; on the level line +85.333) balcony: groves at its lip, the tea pavilion at north, the waterfalls' sources
	},
	-- the backdrop: the bible's own bands again (back1 to back4, cream to peach to pink, 8 studs each from the ceiling
	-- down to the balcony): round 1's darker haze bands read as dusty mauve (B01-05)
	backdrop = { ring = 160, bands = 4 },
	-- the transition band, top first: { height, colour }. CP2's orange ring rendered #E68F00 (Oklab C 0.159), 2 studs
	-- tall round the whole pit in every top-floor look: the most saturated shape in view. Now a 1-stud glow under a
	-- 1-stud dark line (glowNeon is the palette's glow at x0.5, on the Neon chart); BiomeBuild builds the lowest
	-- stripe as an exact band, so its corners close.
	trim = { { 2, "trimDark" }, { 4, "trimMid", tile = true }, { 1, "trimDark" }, { 1, "glowNeon", neon = true } },
	nameSides = { 6, 12, 18 }, -- nameplates at east, south and west (north's is the landing's sign)
	-- The terrace tops (XB-01: flat lime, the lightest large surface in the band): a calm sage top with our tile on
	-- every terrace, and the palette's bright cap only as a lip along each cap's pit edge (BiomeBuild, fix round 2's
	-- shared keys); a shaded band under each cap's front, so every ledge reads as a step (B01-07)
	capTop = "capCalm",
	capLip = 2,
	capTopTile = { 1, 2, 3 },
	ledgeShade = { height = 2, color = "ledgeShade" },
	-- Colours (Oklab L and chroma C in brackets). Saturation is on the blossoms, the lanterns and the rewards; the
	-- wall, the ceiling and the floors are calmer but not grey. Nothing is near-black (luminance 0.07 or more).
	-- Fix round 3 (the cp3a council: "flat pink on pink, nothing sets the focal points apart"): round 2's wall (the
	-- palette's #E6A9B6, L 0.795) and peach ceiling (0.888) were as light as the tree's body (0.763). The cliffs and the
	-- ceiling are now a clear value step under the tree and calmer than it, a deep rose and a berry (C about 0.1, not dusty
	-- or grey: calm is not pale), so every crown reads lighter than the wall behind it; the kit's blossoms are calmer than
	-- the lead's (body C 0.116 against 0.170), so the lightest and most saturated pinks stay on the tree, the pagoda's
	-- roofs and the compass pieces.
	colors = {
		ceiling = Color3.fromRGB(186, 112, 136), -- [0.632, C 0.098, hue 359] a calm berry rose, 0.13 under the tree's body and 0.33 under its top; its tile's darker squares 0.070 under it (review: the first build's (156, 86, 110) hid the cords and its checker step was 0.059; round 2's peach (242, 212, 186), 0.888, was lighter than the tree)
		cliffDeep = Color3.fromRGB(180, 102, 122), -- [0.604, C 0.102, hue 4] the cliffs (wallColor), over the palette's cliff (230, 169, 182) at 0.795: a deep calm rose a clear step under the tree's body (0.763)
		pagodaRoof = Color3.fromRGB(255, 130, 180), -- [0.761, C 0.160, hue 356] the Lantern Pagoda's and the cliff shrines' roofs: the tree's light pink (the brief keeps it for the tree and the pagoda's roofs), 0.168 Oklab from the wall (review: the crimson was 0.128, darker than the wall)
		lanternRoof = Color3.fromRGB(150, 30, 72), -- [0.459, C 0.171, hue 6, luminance 0.079] the pagoda lantern's roofs (compass E): a deep crimson, so E keeps a colour of its own beside the tree's pink (S); 0.19 from the ceiling it hangs against
		toriiGold = Color3.fromRGB(204, 150, 64), -- [0.709, C 0.120, hue 76] the golden gate (compass N): a deep gold, a step under the backdrop's cream behind it
		wheelWood = Color3.fromRGB(160, 88, 56), -- [0.538, C 0.105, hue 44] the waterwheel's rim (compass W): a rich cedar, more saturated than the mill's `wood` (C 0.077), 0.17 under the gate's gold and 32 degrees of hue from it
		rock = Color3.fromRGB(136, 104, 110), -- [0.551, C 0.042] the rock buttresses: quiet, a step darker and greyer than the deep wall ...
		rockLight = Color3.fromRGB(160, 124, 130), -- [0.623] ... and their lighter block
		trimDark = Color3.fromRGB(150, 84, 104),
		trimMid = Color3.fromRGB(170, 198, 150), -- [0.793] the trim's middle stripe (it was the lime cap, C 0.148)
		plate = Color3.fromRGB(124, 66, 92), -- still a dark plate, lifted over the near-black line (was 86, 44, 66: luminance 0.042, now 0.090); text contrast 6.7:1
		plateText = Color3.fromRGB(255, 241, 207),
		leadTop = Color3.fromRGB(255, 236, 246), -- [0.961] the four lead keys are the Great Blossom Tree's alone: white-pink tops ...
		leadLight = Color3.fromRGB(255, 186, 220), -- [0.862]
		leadBody = Color3.fromRGB(255, 128, 194), -- [0.763, C 0.170] ... the most saturated large pink in the band (XB-09 asked for #FF8CC6 or hotter) ...
		leadUnder = Color3.fromRGB(206, 58, 136), -- [0.590, C 0.197] ... and deep magenta undersides (B01-01)
		blossomTop = Color3.fromRGB(248, 226, 234), -- [0.933] the kit trees' and the hanging blossom's white-pink tops (fix round 3: under the lead's 0.961) ...
		blossomC = Color3.fromRGB(244, 192, 214), -- [0.860, C 0.066] ... their light layer ...
		blossomA = Color3.fromRGB(238, 150, 190), -- [0.774, C 0.116] ... their body (also the puffs and the vines' blossoms), calmer than the lead's (C 0.170) ...
		blossomB = Color3.fromRGB(150, 40, 110), -- [0.472, C 0.162] ... and their deep magenta undersides, darker and calmer than the lead's (0.590, C 0.197): 0.150 Oklab from the wall and 0.175 from the ceiling, so a crown's underside and a hanging ball's read against both (review: (196, 96, 146) was 0.051 from the wall)
		paper = Color3.fromRGB(255, 240, 214), -- [0.960] paper windows, the big lanterns' bodies, rails: 0.33 over the ceiling, so the lanterns read against it
		trunkA = Color3.fromRGB(124, 78, 70), -- [0.474] the trunks' two browns
		trunkB = Color3.fromRGB(106, 64, 60), -- roots, branches, twigs (luminance 0.071)
		rope = Color3.fromRGB(60, 100, 56), -- [0.461, C 0.083, hue 142, luminance 0.104] the cord every hanging piece hangs on (B01-09), a dark green vine: 0.24 and 0.19 Oklab from the ceiling's two squares and 0.36 or more from the backdrop bands (back1 0.50, back4 0.36), so no hung piece reads as floating (review: the maroon rope was 0.04 to 0.09 from the berry ceiling)
		stone = Color3.fromRGB(214, 188, 182), -- [0.816] a warm blush stone: buttresses, rocks, frames
		stoneDark = Color3.fromRGB(172, 146, 150), -- [0.685]
		stoneLight = Color3.fromRGB(236, 220, 204), -- [0.903] the gate's towers and the pavilion's platform: 0.11 over the wall, so the secondary heroes read from across the pit (lesson 5)
		roof = Color3.fromRGB(112, 60, 86), -- lantern caps, roofs, bridge posts (luminance 0.073)
		roofLight = Color3.fromRGB(128, 70, 92), -- roof ridges and banners
		houseRoof = Color3.fromRGB(104, 78, 92), -- [0.456, C 0.041] the cliff houses' roofs and banners: a calm deep plum, so the heroes keep the saturated colours (B01-08), 0.162 Oklab from the wall (review: (150, 116, 128) was 0.058)
		wall = Color3.fromRGB(250, 236, 214), -- [0.948] the pagoda's, the mill's and the cliff houses' walls: 0.15 over the cliff wall (lesson 5)
		wood = Color3.fromRGB(156, 100, 84),
		woodDark = Color3.fromRGB(112, 68, 62), -- [0.436] the mill's wheel and flume
		gold = Color3.fromRGB(242, 192, 92),
		water = Color3.fromRGB(64, 208, 200),
		waterDeep = Color3.fromRGB(40, 176, 180),
		fall = Color3.fromRGB(140, 232, 226),
		foam = Color3.fromRGB(240, 255, 252),
		lily = Color3.fromRGB(96, 184, 110),
		vine = Color3.fromRGB(96, 176, 100),
		bamboo = Color3.fromRGB(170, 200, 110),
		moss = Color3.fromRGB(128, 200, 112),
		recess = Color3.fromRGB(134, 82, 104), -- [0.504] a step under the deep wall (0.604), so an alcove reads as a recess; its lamp keeps it lit (round 2's (150, 96, 116) was 0.554)
		niche = Color3.fromRGB(132, 80, 102), -- [0.498] the recessed panel behind each secondary hero: their light bodies read against it (B01-07)
		moon = Color3.fromRGB(244, 224, 182), -- [0.913] the cream step round the moon gate's open ring
		cloud = Color3.fromRGB(252, 238, 230), -- [0.958] warm white
		capCalm = Color3.fromRGB(180, 198, 152), -- [0.79, C 0.06] the calm sage terrace top (XB-01: soft sage); its tile's darker squares about (153, 168, 129); the palette's lime cap stays as the lip
		ledgeShade = Color3.fromRGB(118, 146, 104), -- [0.565, luminance 0.25] the cap's lower half in shade: every ledge's front reads as a lit strip over a dark band (B01-07)
		farBack = Color3.fromRGB(226, 170, 172), -- [0.790, hue 16] the backdrop's silhouettes, back row: tallest, lightest and warmest ...
		farMid = Color3.fromRGB(166, 104, 130), -- [0.592] ... middle row ...
		farFront = Color3.fromRGB(112, 62, 94), -- [0.436, luminance 0.077] ... front row: lowest, deep plum (XB-03: #6B3A5A, lifted over the near-black line)
	},
	-- The prop kit (ReplicatedStorage.WorldKit.BlossomValley). "pop" is the biome's own accent, "glowNeon" its glow as
	-- a Neon part colour, "cap" its cap colour. Block rows: { name, sx, sy, sz, x, y (bottom), z, colour, options }.
	kit = {
		-- Blossom trees (fix round 2, B01-03): a trunk and a crown of stepped layers, each two crossed slabs with cut
		-- corners (round from every side): deep pink underneath, a saturated body, a light layer and a white-pink top.
		-- The crowns are soft (Foliage): the trees of one grove stand in each other's crowns. The trunks are solid, so the
		-- props check still sees a trunk inside anything else, and each grove is spaced so its trunks clear the crowns
		-- beside them. Every size is whole even studs (no scaled trees). Where two crowns of a grove meet, their layers
		-- must not share a face plane (two faces of different pinks in one plane flicker): the S and L crowns step on even
		-- heights, the M and XL crowns on odd ones, and every grove sets an M or XL beside each S or L.
		BlossomTreeS = { -- 12 tall, crown 10 across (even heights)
			{ "Trunk", 2, 8, 2, 0, 0, 0, "trunkA" },
			{ "Crown", 6, 2, 2, 0, 4, 0, "blossomB", { soft = true } }, { "Crown", 2, 2, 6, 0, 4, 0, "blossomB", { soft = true } },
			{ "Crown", 10, 4, 6, 0, 6, 0, "blossomA", { soft = true } }, { "Crown", 6, 4, 10, 0, 6, 0, "blossomA", { soft = true } },
			{ "Crown", 6, 2, 2, 0, 10, 0, "blossomTop", { soft = true } }, { "Crown", 2, 2, 6, 0, 10, 0, "blossomTop", { soft = true } },
		},
		BlossomTreeM = { -- 17 tall, crown 14 across (odd heights)
			{ "Trunk", 2, 8, 2, 0, 0, 0, "trunkA" },
			{ "Crown", 10, 2, 6, 0, 7, 0, "blossomB", { soft = true } }, { "Crown", 6, 2, 10, 0, 7, 0, "blossomB", { soft = true } },
			{ "Crown", 14, 4, 10, 0, 9, 0, "blossomA", { soft = true } }, { "Crown", 10, 4, 14, 0, 9, 0, "blossomA", { soft = true } },
			{ "Crown", 12, 2, 8, 0, 13, 0, "blossomC", { soft = true } }, { "Crown", 8, 2, 12, 0, 13, 0, "blossomC", { soft = true } },
			{ "Crown", 8, 2, 4, 0, 15, 0, "blossomTop", { soft = true } }, { "Crown", 4, 2, 8, 0, 15, 0, "blossomTop", { soft = true } },
		},
		BlossomTreeXL = { -- 25 tall, crown 22 across (odd heights): the middle of each balcony grove, its crown in the top floor's view (B01-02)
			{ "Trunk", 4, 14, 4, 0, 0, 0, "trunkA" },
			{ "Crown", 14, 2, 10, 0, 13, 0, "blossomB", { soft = true } }, { "Crown", 10, 2, 14, 0, 13, 0, "blossomB", { soft = true } },
			{ "Crown", 22, 4, 14, 0, 15, 0, "blossomA", { soft = true } }, { "Crown", 14, 4, 22, 0, 15, 0, "blossomA", { soft = true } },
			{ "Crown", 20, 2, 12, 0, 19, 0, "blossomA", { soft = true } }, { "Crown", 12, 2, 20, 0, 19, 0, "blossomA", { soft = true } },
			{ "Crown", 16, 2, 10, 0, 21, 0, "blossomC", { soft = true } }, { "Crown", 10, 2, 16, 0, 21, 0, "blossomC", { soft = true } },
			{ "Crown", 8, 2, 6, 0, 23, 0, "blossomTop", { soft = true } }, { "Crown", 6, 2, 8, 0, 23, 0, "blossomTop", { soft = true } },
		},
		BlossomTreeL = { -- 20 tall, crown 18 across (even heights)
			{ "Trunk", 4, 9, 4, 0, 0, 0, "trunkA" },
			{ "Crown", 12, 2, 8, 0, 8, 0, "blossomB", { soft = true } }, { "Crown", 8, 2, 12, 0, 8, 0, "blossomB", { soft = true } },
			{ "Crown", 18, 4, 12, 0, 10, 0, "blossomA", { soft = true } }, { "Crown", 12, 4, 18, 0, 10, 0, "blossomA", { soft = true } },
			{ "Crown", 16, 2, 10, 0, 14, 0, "blossomA", { soft = true } }, { "Crown", 10, 2, 16, 0, 14, 0, "blossomA", { soft = true } },
			{ "Crown", 12, 2, 8, 0, 16, 0, "blossomC", { soft = true } }, { "Crown", 8, 2, 12, 0, 16, 0, "blossomC", { soft = true } },
			{ "Crown", 6, 2, 4, 0, 18, 0, "blossomTop", { soft = true } }, { "Crown", 4, 2, 6, 0, 18, 0, "blossomTop", { soft = true } },
		},
		BlossomLanternTree = { -- BlossomTreeL with a paper lantern hung under each side of its crown (XB-11: the landing's view); fix round 3: the lanterns' new shape (B01.lanterns), a glowing box between a cap and a base on a 2-stud cord, no tassel
			{ "Trunk", 4, 9, 4, 0, 0, 0, "trunkA" },
			{ "Crown", 12, 2, 8, 0, 8, 0, "blossomB", { soft = true } }, { "Crown", 8, 2, 12, 0, 8, 0, "blossomB", { soft = true } },
			{ "Crown", 18, 4, 12, 0, 10, 0, "blossomA", { soft = true } }, { "Crown", 12, 4, 18, 0, 10, 0, "blossomA", { soft = true } },
			{ "Crown", 16, 2, 10, 0, 14, 0, "blossomA", { soft = true } }, { "Crown", 10, 2, 16, 0, 14, 0, "blossomA", { soft = true } },
			{ "Crown", 12, 2, 8, 0, 16, 0, "blossomC", { soft = true } }, { "Crown", 8, 2, 12, 0, 16, 0, "blossomC", { soft = true } },
			{ "Crown", 6, 2, 4, 0, 18, 0, "blossomTop", { soft = true } }, { "Crown", 4, 2, 6, 0, 18, 0, "blossomTop", { soft = true } },
			{ "Rope", 1, 2, 1, 7.5, 8, 0, "rope" }, { "LanternCap", 1.6, 0.6, 1.6, 7.5, 7.4, 0, "roof" }, { "Lantern", 2.4, 3, 2.4, 7.5, 4.4, 0, "glowNeon", { neon = true } },
			{ "LanternBase", 1.6, 0.6, 1.6, 7.5, 3.8, 0, "roof" },
			{ "Rope", 1, 2, 1, -7.5, 8, 0, "rope" }, { "LanternCap", 1.6, 0.6, 1.6, -7.5, 7.4, 0, "roof" }, { "Lantern", 2.4, 3, 2.4, -7.5, 4.4, 0, "glowNeon", { neon = true } },
			{ "LanternBase", 1.6, 0.6, 1.6, -7.5, 3.8, 0, "roof" },
		},
		-- Fix round 3, Rule 2 (the bare middle cliff, rings 96, bands 8 to 32): the big pieces of two story groups against
		-- it, built on the lower terrace with their backs to the wall (their pivots at the bottom middle, -Z the wall)
		CliffShrine = { -- a stepped stone plinth with a small roofed shrine on it: a lit door strip, crimson roofs (the pagoda's). 19 tall, 18 wide, 8 deep
			{ "Plinth", 18, 4, 8, 0, 0, 0, "stoneDark" }, { "Plinth", 14, 4, 6, 0, 4, -1, "stone" }, { "Step", 6, 2, 2, 0, 4, 3, "stone" },
			{ "ShrineBase", 10, 1, 5, 0, 8, -1.5, "stoneLight" }, { "ShrineBody", 8, 6, 4, 0, 9, -1.5, "wall" },
			{ "ShrineDoor", 3, 4, 0.4, 0, 9, 0.7, "roof" }, { "ShrineLamp", 2, 1, 0.4, 0, 13.6, 0.7, "glowNeon", { neon = true } },
			{ "ShrineRoof", 12, 1.5, 7, 0, 15, -0.5, "pagodaRoof" }, { "ShrineRoof", 8, 1.5, 5, 0, 16.5, -1.5, "pagodaRoof" },
			{ "ShrineRidge", 5, 1, 2, 0, 18, -1.5, "gold" },
		},
		BambooClump = { -- six canes of 12 to 22 on a mossy mound, leaf tufts on quarter-stud planes so no face meets a cane's in one plane. 23 tall, 19 wide, 7 deep
			{ "Mound", 16, 1, 6, 0, 0, -1, "moss" },
			{ "Cane", 2, 12, 2, -8, 1, 1, "bamboo" }, { "Cane", 2, 18, 2, -5, 1, -2, "bamboo" }, { "Cane", 2, 22, 2, -2, 1, 0, "bamboo" },
			{ "Cane", 2, 16, 2, 1, 1, -2, "bamboo" }, { "Cane", 2, 20, 2, 4, 1, 1, "bamboo" }, { "Cane", 2, 14, 2, 7, 1, -1, "bamboo" },
			{ "Leaves", 6, 2.5, 4, -4.25, 15.5, -1.25, "moss", { soft = true } }, { "Leaves", 6, 2.5, 4, 2.75, 17.5, -0.25, "vine", { soft = true } },
			{ "Leaves", 4, 2.5, 4, -2.25, 19.5, 0.25, "moss", { soft = true } }, { "Leaves", 4, 2.5, 4, -8.25, 9.5, 0.75, "vine", { soft = true } },
			{ "Leaves", 4, 2.5, 4, 6.75, 11.5, -0.75, "moss", { soft = true } },
		},
		Planter = { -- a stepped stone planter with a blossom shrub (the north lawn, B01-04)
			{ "Box", 8, 2, 8, 0, 0, 0, "stoneDark" }, { "Box", 6, 2, 6, 0, 2, 0, "stone" }, { "Soil", 5, 0.4, 5, 0, 4, 0, "moss" },
			{ "Shrub", 5, 2, 3, 0, 4.4, 0, "blossomA", { soft = true } }, { "Shrub", 3, 2, 5, 0, 4.4, 0, "blossomA", { soft = true } },
			{ "ShrubTop", 3, 1, 3, 0, 6.4, 0, "blossomTop", { soft = true } },
		},
		StoneLantern = {
			{ "Base", 3, 1, 3, 0, 0, 0, "stoneDark" }, { "Post", 1.4, 3, 1.4, 0, 1, 0, "stone" }, { "Tray", 3, 0.5, 3, 0, 4, 0, "stone" },
			{ "Light", 2.2, 2, 2.2, 0, 4.5, 0, "glowNeon", { neon = true } }, { "Roof", 4, 0.8, 4, 0, 6.5, 0, "roof" }, { "Cap", 1.6, 0.8, 1.6, 0, 7.3, 0, "roofLight" },
		},
		GiantLantern = { -- the north-west's 36-stud stone lantern beside the elevator (B01-04), built on the grid (not a scaled StoneLantern); Biome01.north lights its "Light"
			{ "Base", 14, 2, 14, 0, 0, 0, "stoneDark" }, { "Base", 10, 2, 10, 0, 2, 0, "stone" }, { "Post", 6, 14, 6, 0, 4, 0, "stone" },
			{ "Tray", 14, 2, 14, 0, 18, 0, "stone" }, { "Light", 10, 10, 10, 0, 20, 0, "glowNeon", { neon = true } },
			{ "Roof", 18, 4, 18, 0, 30, 0, "roof" }, { "Cap", 8, 2, 8, 0, 34, 0, "roofLight" },
		},
		Footbridge = { -- it stands in a pond on purpose: every part may overlap. Rails 1 stud thick in cream on maroon posts (B01-16: thin hot-pink rails outshone the heroes)
			{ "Deck", 4.4, 1, 6, -5, 0, 0, "wood", { overlap = true } }, { "Deck", 6, 1, 6, 0, 1, 0, "wood", { overlap = true } }, { "Deck", 4.4, 1, 6, 5, 0, 0, "wood", { overlap = true } },
			{ "Post", 1, 3, 1, -6.6, 1, -2.5, "roof", { overlap = true } }, { "Post", 1, 3, 1, 6.6, 1, -2.5, "roof", { overlap = true } },
			{ "Post", 1, 3, 1, -6.6, 1, 2.5, "roof", { overlap = true } }, { "Post", 1, 3, 1, 6.6, 1, 2.5, "roof", { overlap = true } },
			{ "Rail", 14.2, 1, 1, 0, 4, -2.5, "paper" }, { "Rail", 14.2, 1, 1, 0, 4, 2.5, "paper" },
		},
		Pond = {
			{ "Water", 14, 0.4, 10, 0, 0, 0, "water" }, { "Deep", 8, 0.5, 5, 0.6, 0, 0.2, "waterDeep" }, -- the deep water 0.1 over the pond (0.05 is within flicker distance)
			{ "Stone", 3, 1.6, 2.6, -6.6, 0, -4, "stone" }, { "Stone", 2.2, 1.1, 2, 6.8, 0, 3.8, "stoneDark" }, { "Stone", 2.4, 1.3, 1.8, 5.6, 0, -4.6, "stone" },
			{ "Lily", 2.4, 0.2, 2.4, -3, 0.4, 3.4, "lily" }, { "LilyFlower", 0.8, 0.7, 0.8, -3, 0.6, 3.4, "blossomC" }, { "Lily", 2, 0.2, 2, 2.6, 0.4, -3.6, "lily" },
		},
		BambooFence = {
			{ "Cane", 0.8, 4.2, 0.8, -3.2, 0, 0, "bamboo" }, { "Cane", 0.8, 5, 0.8, -1.6, 0, 0, "bamboo" }, { "Cane", 0.8, 4.4, 0.8, 0, 0, 0, "bamboo" },
			{ "Cane", 0.8, 5.2, 0.8, 1.6, 0, 0, "bamboo" }, { "Cane", 0.8, 4, 0.8, 3.2, 0, 0, "bamboo" }, { "Tie", 7.4, 0.4, 0.5, 0, 2.6, 0, "woodDark" },
		},
		TeaTable = { -- cushions in calm pink and cream (B01-16: loose hot-pink and yellow cubes read as pickups)
			{ "Leg", 2, 1.4, 2, 0, 0, 0, "woodDark" }, { "Top", 5, 0.6, 5, 0, 1.4, 0, "wood" }, { "Pot", 1.1, 1.1, 1.1, 0.4, 2, -0.3, "paper" },
			{ "Cushion", 1.8, 0.6, 1.8, -4.2, 0, 0, "blossomC" }, { "Cushion", 1.8, 0.6, 1.8, 4.2, 0, 0, "paper" },
			{ "Cushion", 1.8, 0.6, 1.8, 0, 0, -4.2, "paper" }, { "Cushion", 1.8, 0.6, 1.8, 0, 0, 4.2, "blossomC" },
		},
		BannerPole = { -- the banner in roofLight: the accent only on small pops (fix spec P5)
			{ "Pole", 0.8, 16, 0.8, 0, 0, 0, "woodDark" }, { "Arm", 4.4, 0.6, 0.6, 1.8, 14.6, 0, "woodDark" },
			{ "Banner", 3.4, 9, 0.3, 2.2, 5.4, 0, "roofLight" }, { "BannerTip", 3.4, 1, 0.32, 2.2, 4.4, 0, "gold" },
		},
		BoulderStack = {
			{ "Rock", 5, 4, 4.6, 0, 0, 0, "stone" }, { "Rock", 3.4, 3, 3, 0.6, 4, -0.2, "stoneDark" }, { "Moss", 3.8, 0.7, 3.4, 0.6, 7, -0.2, "moss" },
			{ "Rock", 2.2, 1.6, 2, -3.4, 0, 1.4, "stoneDark" },
		},
		SteppingStones = {
			{ "Stone", 2.6, 0.5, 2.6, -5, 0, 0.6, "stone" }, { "Stone", 2.4, 0.5, 2.4, -1.6, 0, -0.5, "stoneDark" },
			{ "Stone", 2.6, 0.5, 2.6, 1.8, 0, 0.4, "stone" }, { "Stone", 2.4, 0.5, 2.4, 5.2, 0, -0.6, "stoneDark" },
		},
		FlowerPatch = { -- flowers in the calm pinks and cream only, Oklab C 0.03 to 0.07 (B01-16: saturated 1-stud cubes read as pickups; blossomA and blossomB, C 0.12 and 0.14, are the trees' pinks)
			{ "Bed", 4.6, 0.3, 4.6, 0, 0, 0, "moss" }, { "Flower", 0.9, 1, 0.9, -1.3, 0.3, -1, "blossomC" }, { "Flower", 0.9, 1.4, 0.9, 1, 0.3, -1.2, "blossomTop" },
			{ "Flower", 0.9, 1.1, 0.9, 0.1, 0.3, 0.4, "blossomC" }, { "Flower", 0.9, 0.9, 0.9, -1.4, 0.3, 1.3, "paper" }, { "Flower", 0.9, 1.3, 0.9, 1.4, 0.3, 1.2, "blossomC" },
		},
		Cloud = { { "Cloud", 18, 3, 9, 0, 0, 0, "cloud" }, { "Cloud", 11, 2.6, 7, 4, 2.6, 1, "cloud" }, { "Cloud", 9, 2, 6, -6, 1.6, -1, "cloud" } },
		-- the Moon Gate place's big ceiling lantern (hung by Biome01.ceiling, bottom first). Its "Body" and "Glow" parts
		-- count as hanging for BandTests; the glow is one 1-stud band, under a sixth of the lantern. (Fix round 3: Pagoda
		-- Hill's and Mill Falls' kit lanterns are gone with their clusters; the compass pieces E and W stand there now.)
		MoonLantern = { -- round and stepped, 12 across (layers of two crossed slabs): Moon Gate Falls. 14 tall
			{ "Tassel", 2, 1, 2, 0, 0, 0, "gold" }, { "Cap", 4, 1, 4, 0, 1, 0, "roof" },
			{ "Body", 8, 2, 4, 0, 2, 0, "paper" }, { "Body", 4, 2, 8, 0, 2, 0, "paper" },
			{ "Body", 12, 3, 6, 0, 4, 0, "paper" }, { "Body", 6, 3, 12, 0, 4, 0, "paper" },
			{ "Glow", 12, 1, 6, 0, 7, 0, "glowNeon", { neon = true } }, { "Glow", 6, 1, 12, 0, 7, 0, "glowNeon", { neon = true } },
			{ "Body", 12, 3, 6, 0, 8, 0, "paper" }, { "Body", 6, 3, 12, 0, 8, 0, "paper" },
			{ "Body", 8, 2, 4, 0, 11, 0, "paper" }, { "Body", 4, 2, 8, 0, 11, 0, "paper" }, { "Cap", 4, 1, 4, 0, 13, 0, "roof" },
		},
	},
	-- Hero landmarks. Each: where it stands (angle, ring, which terrace) and its own sizes.
	-- The Great Blossom Tree (fix round 2, B01-01, B01-10, XB-03, XB-09): a trunk from the lower terrace that forks under
	-- one dense, lobed canopy of rounded clumps (sixteen lobes round an inner heart) from band 42 to 119, with no ceiling
	-- showing between them, paper lanterns under the clumps, and a warm glow inside the canopy (Neon cores and the light),
	-- not on a slab over it. Heights are studs above the BAND's bottom; x along the ring, z towards the pit.
	-- Fix round 3 (FIX3_BRIEF Rule 1, S): the crown, the four lobes the top floor sees, is the S compass piece
	-- (Element "compass", Direction "S"; the canopy under it stays "lead"). It moved out from ring 86 to rings 83-126
	-- (area-weighted 102) and up to band 119, a stud under the ceiling: from the top floor 78 studs wide and 17.5 tall
	-- (101.2 to 118.8), 48 by 10.6 degrees, 85% not hidden (16.8% of the old lead showed). A Neon glow peeks from the notch
	-- between its left and middle lobes; the four twig lanterns in front of it are gone, and four of the eight lanterns
	-- under the clumps.
	-- No two faces of different colours lie in one plane where nothing covers them (they flicker: the code review found
	-- 470 studs2 of them round the Heart). The lobes, branches, limbs, cores and trunk stand on whole-stud planes, the
	-- Heart on half-stud planes between them; a branch or limb ends inside a clump or a stud clear of a face, and each
	-- core stands at least 1.5 studs out of the Heart into a gap between the tiers. The offline check tests every pair.
	-- The Blender prop kit v2 in place of the block-built `kit` and `lead` (art/world/props_stud/b01swap; the sets Max
	-- chose by 2026-12-09). Off: the biome builds part for part as before, and gen/BiomeProps.luau is not even loaded.
	-- On: every model named in `kit` is a clone of the template of that name in `store` (PropKitSetup.fromAssets, ids in
	-- props_stud/studio/asset_ids.json, v2), and the lead is the template `lead.template` at lead.angle and lead.out.
	props = {
		use = false,
		store = { "ServerStorage", "PropKit", "BlossomValleyV2" }, -- a service, then folders: where the set-up props are kept
		kit = { "BlossomTreeS", "BlossomTreeM", "BlossomTreeL", "BlossomTreeXL", "BlossomLanternTree", "CliffShrine", "BambooClump", "Planter", "StoneLantern", "GiantLantern", "Footbridge", "Pond", "BambooFence", "TeaTable", "BannerPole", "BoulderStack", "SteppingStones", "FlowerPatch", "Cloud", "MoonLantern" },
		scaleOne = { "BambooFence", "BoulderStack", "FlowerPatch", "SteppingStones" }, -- placed at their modelled size: the groups' 0.7 to 0.9 were for the block-built ones, and a scaled model is off the stud grid
		parts = { GiantLantern = { Light = "GiantLantern_glowNeon" } }, -- the names the generator looks for, and the template's parts they are
		hanging = { "MoonLantern" }, -- every part of these counts as "hanging" for the sight tests
		meets = { { "Footbridge", "Pond" } }, -- these two stand in each other on purpose
		moves = { LipGarden = { SteppingStones = { -6.5, 2 }, StoneLantern = { 6, -1.5 } } }, -- the stone lantern (was 6, 1) is clear of the lead's root at lead.out below: the nearest spot that is clear at all four LipGardens, to ring 66.1. The stones: group, prop (it must stand once in the group), its new { along, outward }; was -7, 2. At scale 1 the stones sank 0.35 into the Bridge group's lantern at 166 (since LipGarden stands at 181) and 0.25 into the Garden group's tree at 42. The only place near by that is clear at all four LipGardens: at -6 they meet the Garden group's lantern
		tolerance = 0.2, -- studs two of the kit's props may sink into each other before BiomeProps.check names them
		lead = {
			template = "GreatBlossomTree",
			out = 83, -- instead of the block-built lead's 86: there a low lantern of this tree hung 0.33 studs over terrace 2's lip and seemed to stand on it; here it hangs in front of the ledge (to ring 95.7; the lip is at 96)
			overLedge = 4, -- no block of the lead may be nearer than this above a higher terrace's floor, where it reaches in over it (BiomeProps.check)
			elements = { trunkA = "leadTrunk", trunkB = "leadTrunk", leadUnder = "lead", leadBody = "lead", leadLight = "lead", toriiGold = "leadTrunk", gold = "leadTrunk", paper = "hanging", roof = "hanging", glowNeon = "hanging" }, -- colour key -> Element for the sight tests
			compass = { "leadBody", "leadLight" }, direction = "S", -- the crown is the S compass piece; it is part of these two meshes, so they carry the Direction and stay "lead"
		},
		lights = { "LeadLight", "GiantLanternLight" }, -- these shine in the open: BiomeProps.check stops on one inside a prop
		test = { probe = "StoneLantern", inTrunk = Vector3.new(0, 20, 0), inAir = Vector3.new(20, 20, 0), thin = "SteppingStones" }, -- BiomeProps.selfTest: a probe in the lead's trunk, and one in the air inside its meshes' boxes; a prop thinner than the world checks look at
	},
	lead = {
		angle = 190, out = 86, terrace = 1,
		trunk = Vector3.new(10, 8, 10), -- one trunk segment; segments alternate two browns from the terrace up to trunkTop
		trunkTop = 101, -- the fork's foot (inside the fork's limbs, a stud over UpperFront's top)
		rootFlare = Vector3.new(16, 4, 16),
		branch = 4, -- a branch's thickness
		branches = { -- { along, bottom, length, towards the pit }: each from the trunk's face to under its clump (the two long ones end 1 stud short of the lanterns under MidLeftHigh and MidRightHigh)
			{ -12.5, 38, 15, 0 }, { 12.5, 46, 15, 0 }, { -17.5, 58, 25, 2 }, { 17.5, 62, 25, 0 }, { -13.5, 70, 17, 4 }, { 13.5, 74, 17, 2 },
			{ -20.5, 79, 31, 0 }, { 20, 83, 30, 0 }, { -17.5, 92, 25, 2 }, { 17.5, 95, 25, -1 },
		},
		limbs = { -- { along, bottom, towards the pit, size }: the fork at the trunk's top (dark under the crown at the top floor's eye line, XB-03), then the limbs to the clumps behind and in front of the trunk
			{ -5, 100, 0, Vector3.new(4, 6, 6) }, { 5, 100, 0, Vector3.new(4, 6, 6) },
			{ 0, 58, 9, Vector3.new(4, 4, 8) }, { 0, 74, 9, Vector3.new(4, 4, 8) }, { 0, 86, 9, Vector3.new(4, 4, 8) },
			{ 0, 78, -11, Vector3.new(4, 4, 12) }, { -4, 94, -13, Vector3.new(4, 4, 16) },
		},
		layers = { -- a clump's layers, bottom first: { inset, height, corner cut, colour key }
			L10 = { { 4, 2, 4, "leadUnder" }, { 0, 4, 4, "leadBody" }, { 2, 2, 4, "leadLight" }, { 6, 2, 3, "leadTop" } },
			L12 = { { 4, 2, 4, "leadUnder" }, { 0, 4, 5, "leadBody" }, { 2, 2, 5, "leadBody" }, { 4, 2, 4, "leadLight" }, { 6, 2, 3, "leadTop" } },
			L14 = { { 4, 2, 4, "leadUnder" }, { 0, 6, 5, "leadBody" }, { 2, 2, 5, "leadBody" }, { 4, 2, 4, "leadLight" }, { 6, 2, 3, "leadTop" } },
			Heart = { { 6, 2, 6, "leadUnder" }, { 2, 21, 8, "leadBody" } }, -- the canopy's inner mass: whatever shows between the lobes from below is blossom. Its faces lie on half studs (its clump row), none in a lobe's plane
		},
		clumps = { -- { name, along, bottom, towards the pit, width along the ring, depth across it, layers }; none nearer the axis than ring 70
			{ "Heart", -2, 74.5, -4, 49, 35, "Heart" }, -- inside the lobes, band 74.5 to 97.5, its sides at x -24.5/20.5 and -16.5/12.5, z -11.5/3.5 and -19.5/11.5
			{ "LowClump", -15, 42, 0, 26, 24, "L10" }, -- two low branches either side of the trunk, so its middle is not a bare pole
			{ "LowRightBranch", 16, 50, 0, 22, 20, "L10" },
			{ "LowLeft", -28, 62, 2, 22, 20, "L14" }, -- the canopy proper, from band 62: three tiers of 14-stud clumps that overlap in height and plan, so no ceiling shows between them from the pit floor (B01-01)
			{ "LowFront", 0, 62, 6, 20, 20, "L10" },
			{ "LowRight", 27, 66, 0, 20, 20, "L14" },
			{ "MidLeft", -18, 74, 4, 26, 24, "L14" },
			{ "MidFront", 0, 78, 6, 22, 20, "L14" },
			{ "MidRight", 17, 78, 2, 24, 24, "L14" },
			{ "MidBack", -2, 82, -16, 28, 20, "L14" },
			{ "MidLeftHigh", -36, 84, 0, 20, 20, "L14" },
			{ "MidRightHigh", 35, 88, 0, 20, 20, "L14" },
			{ "UpperFront", 0, 90, 6, 20, 20, "L10" }, -- under the fork's foot (100): the fork stays open over it
		},
		crown = { -- the compass piece S (clump rows as above): a middle lobe to band 119 over two shoulders to 113 and a back lobe, all set back 9 to 12 studs from round 2's crown (rings 83 to 126), so the crown stands at ring 96 to 112 where the top floor sees it whole. The offline check finds no new face of one lobe in another's plane uncovered
			{ "CrownLeft", -27, 99, -9, 26, 26, "L14" },
			{ "CrownBack", -2, 98, -28, 30, 22, "L14" },
			{ "CrownRight", 27, 99, -9, 24, 26, "L14" },
			{ "CrownCentre", 0, 105, -12, 34, 30, "L14" },
		},
		crownGlow = { -15.5, 106, 0, Vector3.new(5, 4, 6) }, -- { along, bottom, towards the pit, size }: the crown's Neon accent, 4 studs out of CrownLeft's front in the notch beside CrownCentre (in the middle of the top floor's S look)
		lanterns = { -- { clump, along, towards the pit, cord }: paper lanterns hung under the clumps, each cord inside its clump's lowest layer (fix round 3: four of round 2's eight)
			{ "LowClump", -21, 2, 4 }, { "LowRightBranch", 20, 2, 4 }, { "MidLeftHigh", -40, 2, 3 }, { "MidRightHigh", 39, 2, 3 },
		},
		cores = { -- { along, bottom, towards the pit, size }: the glow inside the canopy, Neon blocks in the gaps between its tiers (B01-10: no slab over the crown), each 1.5 studs or more out of the Heart: two under the crown lobes, one low at the front under MidFront, where the bottom floor sees it
			{ -13, 90, 10, Vector3.new(6, 4, 6) }, { 14, 95, 10, Vector3.new(6, 4, 6) }, { 0, 73, 13, Vector3.new(6, 4, 6) },
		},
		light = { range = 40, brightness = 1.2, at = 100, out = 8 }, -- band y, studs in front of the trunk's middle: under the crown, in front of the fork
	},
	pagoda = { -- the Lantern Pagoda: five stacked square roofs, each smaller than the one below. 72 tall (band 36 to 108): its spire rises into the top floor's view (B01-02) and the lead (110) stays 1.5 times taller (the bible's rule)
		angle = 55, out = 110, terrace = 2, -- base and eaves from ring 95 to 125, clear of the niche behind it
		base = Vector3.new(30, 4, 30),
		tiers = { 22, 19, 16, 13, 10 }, -- body width of each tier: 30 across at the eaves, 15% of the E raised view's frame (lesson 5)
		body = 10, -- body height
		roofOver = 4, -- a roof reaches this far past its body on every side
		roof = 2, -- roof thickness
		roofColor = "pagodaRoof", -- fix round 3: a saturated crimson (was the maroon `roof`), shared with the pagoda lantern (compass E)
		tip = Vector3.new(2.4, 1.4, 2.4), -- the turned-up corner blocks of each roof
		lantern = Vector3.new(1.6, 2, 1.6),
		lanternTiers = { 1, 3, 5 },
		door = Vector3.new(5, 7, 0.6),
		window = Vector3.new(3, 4, 0.4), -- a lit window on every tier above the door
		spire = { Vector3.new(4, 4, 4), Vector3.new(2, 4, 2) },
		light = { range = 40, brightness = 0.8, at = 20, out = 3 },
	},
	gate = { -- the Moon Bridge Gate: two rock towers with a stepped arch over an open moon ring, and a stepped moon bridge in front of it over the east fall's stream
		angle = 125, out = 113, terrace = 2,
		towerSide = 17, -- each tower's middle, studs either side
		tower = { Vector3.new(14, 18, 14), Vector3.new(12, 16, 12), Vector3.new(10, 12, 10) }, -- stacked, bottom first, in stoneLight and stone (lighter than the wall, lesson 5); our tile on every side
		towerCap = Vector3.new(11.5, 1.6, 11.5),
		towerLamp = { body = Vector3.new(4, 4, 4), roof = Vector3.new(6, 1.6, 6) }, -- a lit block on each tower: the gate's Neon accent from across the pit (lesson 5)
		arch = { -- { studs along the ring (middle), width, height of its underside above the terrace, thickness }
			{ -9.5, 5, 26, 4 }, { -5, 6, 29, 4 }, { 0, 8, 31, 4 }, { 5, 6, 29, 4 }, { 9.5, 5, 26, 4 },
		},
		archDepth = 7,
		railPost = Vector3.new(1, 3, 1),
		moonAt = 18, -- the moon ring's middle above the terrace: it spans 8 to 28 between the towers, under the arch, 7.5 studs over the stream
		-- the moon (B01-06: a cream disc with a cross read as a wheel or a porthole beside the waterwheel): an open ring, 4
		-- thick, in maroon, with a cream step round its opening, and nothing inside, so the fall's sheet and the glow show
		-- through it. Blocks are { along, up from moonAt, width, height }; the step is shallower than the ring, its back
		-- flush with the ring's, so it reads as a step inside the opening
		ring = {
			depth = 3,
			outer = { { 0, 8, 8, 4 }, { 0, -8, 8, 4 }, { -8, 0, 4, 8 }, { 8, 0, 4, 8 }, { -6, 6, 4, 4 }, { 6, 6, 4, 4 }, { -6, -6, 4, 4 }, { 6, -6, 4, 4 } },
			step = { { 0, 5.5, 8, 1 }, { 0, -5.5, 8, 1 }, { -5.5, 0, 1, 8 }, { 5.5, 0, 1, 8 } },
			stepDepth = 2,
		},
		-- a stepped moon bridge in front of the gate over the stream (B01-06), its arch facing the pit: deck steps
		-- { along, bottom, width } on the grid, cream rails railUp over each step, and maroon posts `post` thick at the
		-- steps' joints and ends, { along, height }, each from the terrace (the inner two stand in the stream) to a stud over
		-- the rails it holds. Rails and posts share a line each side, the posts' outer faces postIn inside the deck's edge,
		-- and every rail ends inside a post, so no two of these faces lie in one plane (z-fighting)
		bridge = {
			out = 12, depth = 8, deck = 2, rail = 1, railUp = 2, post = Vector3.new(2, 0, 2), postIn = 1,
			steps = { { -11, 0, 4 }, { -7, 2, 4 }, { 0, 4, 10 }, { 7, 2, 4 }, { 11, 0, 4 } }, -- the middle step as wide as the stream, so the inner posts hold the stream's sides
			posts = { { -13, 6 }, { -9, 8 }, { -5, 10 }, { 5, 10 }, { 9, 8 }, { 13, 6 } },
		},
		light = { range = 36, brightness = 1, at = 28, out = 3 }, -- under the arch, over the ring
	},
	mill = { -- the Waterwheel House: a house on the west fall's middle terrace with its wheel beside it over the fall's stream (B01-12)
		angle = 290, out = 108, terrace = 2, -- the house is turned to the fall (its frame is the fall's): at 108 its first roof's back corner stays clear of the mill niche's panel and pilasters (at 110 it ran through the panel)
		side = -24, -- the house's middle stands this far along the ring from the fall's line, so its wheel (wheelSide further on) is over the stream
		base = Vector3.new(24, 6, 20), -- 1.5 times round 1's house
		body = Vector3.new(20, 24, 16),
		roof = { Vector3.new(28, 4, 24), Vector3.new(20, 4, 16), Vector3.new(12, 4, 8) }, -- a deep maroon overhang
		window = Vector3.new(4, 5, 0.5),
		windows = { { 4, 4 }, { -5, 13 }, { 4, 13 } }, -- lit windows: { studs along the house's front, height above the body's foot }
		door = Vector3.new(6, 8, 0.5),
		doorAt = -5, -- studs along the front; the door stands on the base
		wheel = 16, -- the wheel's size across (fix round 3's review: 22 matched the compass waterwheel above it (24); smaller, so that one is the only big wheel in the W look)
		wheelRim = 2.4,
		wheelDepth = 4,
		wheelCorner = 3.2, -- the corner blocks that round the wheel off
		wheelCornerOut = 0.6,
		spoke = 1.2,
		wheelSide = 24, -- its middle, studs along from the house's middle: beside the fall-side wall, the front stays clear (B01-12); the side paddles 1.5 clear of the first roof's edge
		wheelOut = 2, -- ... and studs towards the pit from the house's middle
		wheelAt = 14, -- its middle above the terrace (its top paddle 7.5 under the first roof)
		paddle = Vector3.new(3.4, 1, 5), -- deeper than the wheel (4), so no paddle face lies in a rim face's plane
		pier = Vector3.new(4, 0, 4), -- a stone pier behind the wheel holds its axle and the spout (its height is the spout's)
		pierBack = 6, -- the pier's middle, studs behind the wheel's middle
		beam = 2, -- a beam from the house's side to the pier, at the axle's height
		-- the spout (B01-12: the water must land on the paddles): a flume from the fall's upper sheet to over the wheel's
		-- top (`gap` studs short of the sheet, its middle `side` studs past the wheel's middle, the water on it narrower
		-- by `wall` each side), `drop` studs over the top paddle, with a sheet falling onto it; a sheet as wide runs from
		-- under the lowest paddle to the stream
		flume = { width = 4, height = 2, wall = 1, water = 0.5, side = 0.6, gap = 0.5, drop = 3 }, -- gap: 0.1 clear of the foam streaks in front of the sheet; side: the falling water (2 wide) lands on the top paddle (3.4 wide)
		light = { range = 30, brightness = 0.7, at = 14, out = 3 },
	},
	-- Fix round 3, Rule 1 (FIX3_BRIEF): one compass piece per direction in the top floor's strip. The top floor is at band
	-- 104 and BandTests' eye 4.5 over it; at ring r the floor's edge hides everything under band 108.5 - 4.5 r / 64 (101.8
	-- at ring 96, 99.5 at 128, 97.9 at 150; the brief's camera eye at 7.74 sees 3.2 studs further down at 128), and the
	-- ceiling is at 120. Every part of a piece carries Element "compass" and its Direction; S is the lead's crown
	-- (lead.crown). Each has its own silhouette, dominant colour and one Neon accent. Measured by the world session on the
	-- first build from the real top-level cameras (Shots.pose "centre": 12.07 behind and 3.24 over the head), every opaque
	-- part blocking, tall x wide in degrees and the share seen; N is the review's lowered gate in the offline model of
	-- that camera (which read the first gate at 7.3 x 14.9, 69.5%, against the session's 7.0 x 15.3, 67%):
	--   S the tree's crown   190, rings 83-126   10.9 x 43.5   90%  leadTop/leadBody pinks, the lightest and largest
	--   E the pagoda lantern  90, ring 112        9.6 x 14.5   99%  crimson roofs on paper bodies
	--   N the golden gate     12, ring 136        6.45 x 14.45 71%  deep gold (the landing's right hang post hides 14%)
	--   W the waterwheel     270, ring 148        8.6 x 13.4   70%  cedar wood, teal water
	-- N stands beside the landing: the rail's line and the deck stay clear, the landing's right posts fall in its opening,
	-- and in the real N camera the whole gate stays 0.46 degrees or more under the north plate's bottom edge (the window
	-- between the floor's edge and 0.3 degrees under the plate is 6.46 degrees tall at any ring, so the gate fills it).
	compass = {
		E = { -- the Lantern Pagoda's roof tiers raised into the strip as a big lantern hung from the ceiling over the quiet gap at east, between Pagoda Hill (55) and Moon Gate Falls (125): rings 98 to 126, band 99 to 117
			angle = 90, ring = 112,
			hang = 3, rope = 2, -- its top 3 studs under the ceiling, on a rope 2 thick
			tiers = { -- bottom first, square and centred: { name, width, height, colour key, tips = true on a roof with turned-up tips }
				{ "Base", 12, 1, "lanternRoof" }, { "Body", 14, 3, "paper" }, { "Roof", 28, 2, "lanternRoof", tips = true }, { "Body", 11, 4, "paper" },
				{ "Roof", 22, 2, "lanternRoof", tips = true }, { "Body", 8, 2, "paper" }, { "Roof", 16, 2, "lanternRoof", tips = true }, { "Finial", 2, 2, "roofLight" },
			}, -- (its roofs a deep crimson of their own: the pagoda's are the tree's pink now, and E must not share S's colour)
			tip = Vector3.new(2.4, 1.4, 2.4), tipColor = "paper", -- the turned-up tips on a roof's corners
			glow = { tier = 4, height = 1.2, proud = 0.2 }, -- the Neon accent: a band round the middle of this tier (the second body), proud of its faces
		},
		N = { -- a torii on the balcony east of the pavilion, beside the landing (the planter and lantern tree there gave way): band 88 to 113, 0.46 degrees under the north plate in the real N camera (review: at 115 it ran under and behind the plate)
			angle = 12, ring = 136, terrace = 3,
			post = Vector3.new(2, 20, 2), postAt = 11, -- its two posts, this far either side of its middle: the west one 2.3 studs clear of the pavilion's roof
			nuki = Vector3.new(26, 2, 2), nukiAt = 14, -- the tie beam through the posts, its foot this far over the balcony: 1.35 clear of the pavilion's roof tip in plan (review: it sat over the tip)
			strut = Vector3.new(2, 0, 1), -- the middle strut from the tie beam up to the lintel (its height follows)
			shimaki = Vector3.new(34, 1, 2), -- the lintel on the posts' tops, in Neon: the gate's accent
			kasagi = Vector3.new(38, 3, 3), -- the top beam ...
			tip = Vector3.new(3, 1, 3), -- ... and its turned-up ends
			color = "toriiGold",
		},
		W = { -- the mill's wheel raised onto the balcony over Mill Falls and enlarged (the mill's is 16): band 88 to 119.5, under a flume from a spring rock; the water drops down its pit side into a pool
			angle = 270, ring = 148, terrace = 3,
			wheelAt = 4, wheelUp = 17, -- the wheel's middle: studs along from the frame's middle, and over the balcony (band 105)
			wheel = 24, wheelRim = 3, wheelDepth = 4, wheelCorner = 4, wheelCornerOut = 0.8, spoke = 1.6, -- as the mill's (Biome01.wheel) ...
			rimColor = "wheelWood", -- ... its rim in a richer wood than the mill's; spokes, paddles, axle, spout and flume woodDark
			paddle = Vector3.new(4.6, 1, 5),
			hub = Vector3.new(3, 3, 1.2), -- the Neon accent: a lit hub on the spokes' front, 0.2 proud of the rim
			pier = Vector3.new(3, 0, 3), pierBack = 6, axle = 1.6, -- a stone pier behind the wheel, up to the axle's top (the whole axle meets it), and the axle into the hub
			rockAt = -16, rockBack = -2, rocks = { { 8, 10, 6 }, { 6, 12, 5 }, { 5, 9.5, 4 } }, -- the spring rock beside the wheel, { width, height, depth } stacked bottom first, to half a stud under the ceiling
			flume = { height = 1.5, width = 3, reach = 13 }, -- from the rock's top block over the top paddle to `reach` past the wheel's middle ...
			spill = { width = 3, thick = 1.2, at = 11.5, gap = 0.1 }, -- ... where a spout turns the water out over the wheel's pit side: a sheet `at` past the middle, `gap` in front of the paddles, from the spout down to the pool
			pool = Vector3.new(34, 0.5, 10), poolBack = -1, -- the pool on the balcony under the wheel
		},
	},
	-- Flow features: three waterfalls from the balcony's lip down the back wall, across the middle terrace and down to a
	-- pond on the lower terrace (the east one runs through the Moon Bridge Gate, the mill's one comes from a rock cleft
	-- high on the backdrop); and one curtain of flowering vines down the back wall.
	falls = { 125, 235, 290 }, -- (the east fall was at 90)
	fall = {
		dropInset = 1, -- the unseen plate that drops the water is this much narrower than the sheet
		width = 10,
		sheet = 1.2, -- thickness
		foam = Vector3.new(12, 2.4, 3),
		source = Vector3.new(14, 0.5, 11), -- the pool on the balcony at the lip
		stream = 0.5, -- thickness of the stream across the middle terrace
		pond = Vector3.new(22, 0.5, 19), -- the pond on the lower terrace
		pondOut = 85.5,
		deepShare = 0.6, -- the darker middle of the pond, as a share of its size ...
		deepLift = 0.1, -- ... and how far it stands above the pond (0.04 left its top within flicker distance of the pond's)
		rock = Vector3.new(3.4, 2.2, 3),
		rockBack = 1.5, -- the rocks beside a sheet's top stand this far behind the lip: on the cap (a fall's line is 2.5 degrees from a corner of the polygon, where the cap's edge is 1 stud further out), out of the source pool's front plane
		dropPlate = 0.4, -- the unseen plates the drops fall from
		streak = Vector3.new(1, 0, 0.4), -- two foam streaks in front of every sheet, as tall as the sheet: { width, -, depth } ...
		streaks = { -2.5, 2 }, -- ... and where they run, studs along the sheet (CP2 review R4:108: plain sheets did not read as water)
		-- the mill's fall leaves a rock cleft high on the backdrop (B01-14: the wooden sluice read as a framed glass door):
		-- at these angles a stone lip (`spring`) over a sheet `width` wide between stacked rocks, `rocks` { height, width,
		-- depth } bottom first on the left and top first on the right, from the balcony up to the lip at `top` (band y)
		high = { angles = { 290 }, top = 112, width = 14, spring = Vector3.new(18, 4, 4), springFoam = Vector3.new(14, 2, 2),
			rocks = { { 8, 4, 4 }, { 10, 4, 2 }, { 6, 6, 4 } } },
		-- where the upper sheet lands on the middle terrace, a low stone basin round its foam (two sides and a front with a
		-- gap for the stream, `frontAt` studs along either side); where the stream goes over the middle terrace's lip, a
		-- foam cap (B01-14)
		basin = { rim = Vector3.new(2, 2, 6), front = Vector3.new(3, 1.6, 2), frontAt = 6.5 },
		lipFoam = Vector3.new(12, 1, 2), -- wider than the stream, so the stream's sides end inside it
		lipFoamProud = 0.1, -- the foam's front and underside stand this far out of the stream's (in one plane they flickered)
		-- motion without scripts (ParticleEmitters): mist where the water lands, drops down the sheets. sizeJitter: each
		-- particle's size varies by this share (BiomeBuild.emitter), so the drops stop reading as even dashes
		mist = { rate = 5, lifetime = { 2, 3.2 }, speed = { 2, 4 }, size = { 3, 6.5 }, sizeJitter = 0.3, transparency = { 0.55, 0.9 }, fade = 0.15, spread = 35, accel = Vector3.new(0, 1.5, 0), spin = 40 },
		drops = { rate = 7, lifetime = { 0.85, 1 }, speed = { 13, 20 }, size = { 0.7, 0.5 }, sizeJitter = 0.35, transparency = { 0.1, 0.4 }, fade = 0.05, spread = 10, spin = 30 }, -- lifetime: shares of the time a drop takes to fall its whole sheet (Biome01.drops)
	},
	vines = { angle = 160, strips = 5, strip = Vector3.new(2.2, 0, 0.8), gap = 3.2, proud = 0.6, blossom = Vector3.new(1.4, 1.4, 0.5), blossomEvery = 7, ragged = 2.5 },
	-- The back wall's set pieces (B01-08: single windows, banners and boxes read as confetti; B01-07: three identical
	-- rings). Every flat piece is fitted to the polygon wall (Biome01.flatOut), `proud` studs in front of it.
	-- A cliff house beside three places' heroes: a stone foundation from the middle terrace (its lip hides the wall's foot
	-- from the bottom floor), a cream front with a door and three lit windows in a row, a calm plum roof (houseRoof) and a
	-- plain banner either side hung from the roof's ends: the heroes keep the maroon and gold, and B01-08 asked for two or
	-- three set pieces. { angle } on the back wall. Sizes on the grid. (The Landing's house at 348 is gone: the middle
	-- lip's grove at 348 stands in front of it and hid it from the bottom and middle floors.)
	houses = { 42, 108, 300 }, -- Pagoda Hill, Moon Gate Falls, Mill Falls
	house = {
		foundation = Vector3.new(18, 8, 4),
		front = Vector3.new(18, 14, 2),
		door = Vector3.new(4, 8, 0.4),
		windows = { -6, 0, 6 }, window = Vector3.new(4, 4, 0.4), windowAt = 9, -- studs along the front; their foot this far over the front's foot
		roof = Vector3.new(22, 2, 4), ridge = Vector3.new(14, 2, 2),
		banner = Vector3.new(2, 10, 0.4), bannerAt = 10, -- studs along from the house's middle: under the roof's ends, beside the front
		proud = 0.1,
	},
	-- A recessed niche behind each secondary hero (B01-07: a change of tone behind the hero): a dark panel between two
	-- stone pilasters under a lintel. { angle, half width, from, to (band y) }.
	niches = { { 55, 12, 52.667, 81 }, { 125, 14, 50.667, 81 }, { 278, 14, 46.667, 81 } }, -- behind the pagoda, the gate (the fall's sheet in front of it) and the mill house (2026-12-05, final stop depths: their feet were 46, 44 and 40, now the same 10, 8 and 4 over the middle terrace at 42.667; tops kept)
	niche = { proud = 0.3, depth = 0.6, pilaster = Vector3.new(2, 0, 1.2), lintel = 3, lintelDepth = 0.6, lintelOver = 1 }, -- at the gate (125) the niche fitted to the wall stands inside the east fall's upper sheet (rings 125.8 to 127): its panel and lintel leave the sheet's width open (Biome01.wallDetail)
	-- Rock buttresses in the gaps between places (B01-07): stepped blocks against a cliff, bottom first { width, height,
	-- depth, colour }, from that cliff's foot to 4 studs over the cap above it, with a moss slab on top. { angle,
	-- terrace whose cliff it stands against }, each at the middle of a side of the wall.
	buttresses = { { 90, 3 }, { 150, 3 }, { 225, 3 }, { 315, 3 }, { 30, 2 }, { 315, 2 } },
	buttress = {
		[3] = { { 22, 12, 6, "rock" }, { 18, 12, 6, "rock" }, { 14, 10, 4, "rockLight" }, { 10, 8, 4, "rock" } }, -- mostly the darker rock: quiet, a step darker and greyer than the deep wall (fix round 3: the stone of round 2 is lighter than it)
		[2] = { { 18, 14, 6, "rock" }, { 14, 14, 4, "rockLight" }, { 10, 14, 4, "rock" } },
		-- (2026-12-05, Max's floor edge with the final stop depths: [3] was 16/16/14/10 (56, from the middle terrace at 36 to
		-- 4 over the balcony at 88) and [2] 12/12/8 (32, from the deck at 8 to 4 over 36). Each is now 42 plus the moss, from
		-- its foot to 0.3 over the cap above (85.667 and 43.0 with the moss): a top in a gap between two levels' stops, so the
		-- dirt never ends a few studs under a buttress's top. At the old heights [3] stood 13 studs into the balcony's groves.)
		moss = 1,
	},
	alcoves = { -- { angle, which terrace's cliff it is cut into (2 = middle cliff, 3 = back wall), height above that cliff's foot }: beside the cliff houses and heroes, one height on the back wall
		{ 33, 3, 12 }, { 99, 3, 12 }, { 141, 3, 12 }, { 205, 3, 12 }, { 244, 3, 12 }, { 333, 3, 12 }, { 50, 2, 6 }, { 270, 2, 6 },
	},
	alcove = { recess = Vector3.new(8, 7, 0.6), ledge = Vector3.new(9.4, 1, 3.2), arch = Vector3.new(9.4, 1.4, 1), spot = Vector3.new(3, 0.3, 3),
		lamp = Vector3.new(2, 2, 2), lampAt = 2.8 }, -- a glowing lamp on each ledge, this far along from the spot (CP2 review R5:127: dark recesses read as dark windows)
	wallStairs = { { angle = 70, from = 4, steps = 8 }, { angle = 255, from = 6, steps = 8 } }, -- stepped stairs up the back wall
	wallStair = { step = Vector3.new(4.6, 2.6, 3.6), rise = 2.6, run = 4.6 }, -- solid steps that touch each other (thin gapped ones read as loose bricks)
	-- The ceiling (B01-02, B01-09): clusters hung on visible 1-stud maroon ropes, a big lantern or a big blossom ball with
	-- puffs and paper lanterns at staggered drops, and root masses that break the ceiling's radial strips. Fix round 3
	-- (the cp3a council: the lanterns crowd the ceiling and read as "upside-down spinning tops or stray sticks"): the
	-- compass pieces carry the four looks now, so four clusters of seven are left (Pagoda Hill's, Mill Falls' and the
	-- north-east's gave way to the compass pieces E, W and N), with seven paper lanterns of fifteen, on ropes of 5 to 6
	-- studs (were 4 to 11), and the root mass at 90 gave way to E.
	-- A paper lantern (fix round 3): a glowing box body, its widest part, between a smaller cap and base, on a cord
	-- `string` thick; no wide discs and no tassel (round 2's 6-stud caps over a 4-stud body and a tassel read as a
	-- spinning top), and about half round 2's size (it was 6 across and 8 tall, larger than the avatar's body).
	lanterns = { string = 1, cap = Vector3.new(1.6, 0.6, 1.6), body = Vector3.new(2.4, 3, 2.4), base = Vector3.new(1.6, 0.6, 1.6) }, -- here and on the lead: 2.4 across, 4.2 tall
	smallLanterns = { string = 1, cap = Vector3.new(1.2, 0.5, 1.2), body = Vector3.new(1.8, 2.4, 1.8), base = Vector3.new(1.2, 0.5, 1.2) }, -- under the pavilion's eaves
	puff = { size = Vector3.new(8, 4, 8), cut = 2, color = "blossomA", under = "blossomB", underInset = 1, underHeight = 2 }, -- a blossom puff: a saturated body over a deep pink underside
	ball = { width = 14, layers = { { 3, 2, 2, "blossomB" }, { 0, 4, 3, "blossomA" }, { 2, 2, 2, "blossomC" }, { 4, 2, 1, "blossomTop" } } }, -- a big blossom ball, 10 tall (layers as the lead's: { inset, height, corner cut, colour }, bottom first)
	ceilingClusters = { -- { place, angle, ring, items { kind, studs along, studs outward, rope } }; a kind is a kit lantern, "ball", "puff" or "lantern"; items 1 stud apart or more in plan. Ropes stay short enough that every lantern, puff and ball shows from the top floor (a rope whose lantern hangs under the floor's sightline reads as a bare pole there)
		{ "MoonGate", 125, 78, { { "MoonLantern", 0, 0, 6 }, { "puff", -15, 2, 6 }, { "lantern", 10, -9, 6 } } },
		{ "NorthWest", 312, 78, { { "ball", 0, 0, 6 }, { "lantern", -12, -6, 6 }, { "lantern", 11, 8, 5 }, { "puff", 15, -7, 6 } } },
		{ "SouthEast", 152, 80, { { "ball", 0, 0, 6 }, { "lantern", -11, 6, 5 }, { "lantern", 11, -7, 6 } } },
		{ "SouthWest", 226, 80, { { "ball", 0, 0, 6 }, { "lantern", 11, 6, 5 }, { "lantern", -11, -7, 6 } } },
	},
	ceilingRoots = { { 228, 122 }, { 315, 122 } }, -- { angle, ring }: in the gaps between places, over the rock buttresses
	ceilingRoot = { plate = Vector3.new(14, 2, 10), strands = { { -4, -2, 10 }, { 1, 2, 14 }, { 5, -1, 7 }, { -2, 3, 5 } }, strand = 2 }, -- a root plate on the ceiling and root strands under it { along, outward, length }, `strand` thick: the roots of the garden above
	-- The north place (B01-04, XB-11): a lantern-lit tea pavilion on the balcony, in the middle of the landing's view, with
	-- stepping stones from the balcony's lip; lantern trees and planters beside it (the TeaGarden group); a giant stone
	-- lantern on the middle terrace at north-west beside the elevator; groves on the middle terrace's lip either side of
	-- the NorthGarden group.
	pavilion = {
		angle = 0, out = 142, terrace = 3,
		platform = Vector3.new(24, 2, 18),
		floor = Vector3.new(20, 1, 14),
		post = Vector3.new(2, 8, 2), postAt = Vector2.new(9, 6), -- the four posts' middles: { along, across }
		roofs = { Vector3.new(28, 2, 22), Vector3.new(20, 2, 16), Vector3.new(12, 2, 9) }, -- stacked, bottom first
		tip = Vector3.new(3, 1.4, 3), -- turned-up tips on the bottom roof's corners ...
		knob = Vector3.new(2, 2, 2),
		lanternCord = 2,
		lanternCorners = { { -1, 1 }, { 1, 1 } }, -- ... a small lantern under these corners { along, across } only: the two towards the pit and the landing (fix round 3: half of round 2's four)
		path = { { 0, 11 }, { 1, 13.5 } }, pathStone = Vector3.new(4, 0.6, 3), -- stepping stones: { along, towards the pit } from the pavilion's middle
		light = { range = 30, brightness = 0.8, at = 6 }, -- over the floor
	},
	giantLantern = { angle = 330, out = 112, terrace = 2, kit = "GiantLantern", yaw = 180, light = { range = 34, brightness = 0.9, out = 6 } }, -- 36 tall, its own kit model (a scaled StoneLantern was off the grid)
	-- Props on the terraces, as story groups: { kit model, studs along the ring, studs outward from the group's
	-- anchor, yaw, scale }. Yaw 180 faces the pit. Three, five or seven props per group.
	groups = {
		PondSide = { { "StoneLantern", -9, 2, 180, 1 }, { "BoulderStack", 10, 4, 200, 1 }, { "FlowerPatch", -4, -5, 20, 1 }, { "BlossomTreeS", -1, 9, 0, 1 }, { "BambooFence", 12, -4, 160, 0.8 } },
		Garden = { { "BlossomTreeM", 0, 3, 0, 1 }, { "StoneLantern", 7, -3, 180, 1 }, { "FlowerPatch", -7, -4, 60, 1 }, { "BoulderStack", -10, 5, 110, 0.8 }, { "FlowerPatch", 10, 4, 200, 0.9 } },
		Bridge = { { "Pond", 0, 0, 180, 1 }, { "Footbridge", 0, 0, 180, 1 }, { "StoneLantern", 10, -4, 180, 1 }, { "BlossomTreeS", -11, 5, 0, 1 }, { "SteppingStones", 0, -10, 180, 1 } },
		Tea = { { "TeaTable", 0, -4, 180, 1 }, { "BannerPole", -9, 3, 180, 1 }, { "BambooFence", 8, 6, 180, 1 }, { "BambooFence", -2, 8, 180, 1 }, { "StoneLantern", 10, -5, 180, 1 } },
		LipGarden = { { "FlowerPatch", 0, 0, 0, 1 }, { "StoneLantern", 6, 1, 180, 1 }, { "SteppingStones", -7, 2, 90, 0.8 } }, -- option A (+8): at the lower terrace's lip; nothing nearer the axis than ring 65.8
		-- groves lining the ledges (B01-03): trunks at the lip, so the crowns overhang it and break the green cap line
		-- seen from the pit floor; the balcony's have an XL tree in the middle, so their crowns rise into the top floor's
		-- view. Beside an S or L tree (even heights) stands an M or XL (odd heights): see the kit's blossom trees
		GroveT2 = { { "BlossomTreeS", -7, 3, 0, 1 }, { "BlossomTreeL", 0, 0, 0, 1 }, { "BlossomTreeM", 8, 2, 0, 1 } },
		GroveT2Five = { { "BlossomTreeM", -16, 2, 0, 1 }, { "BlossomTreeS", -8, 4, 0, 1 }, { "BlossomTreeL", 0, 0, 0, 1 }, { "BlossomTreeS", 8, 4, 0, 1 }, { "BlossomTreeM", 16, 1, 0, 1 } },
		GroveT3 = { { "BlossomTreeL", -12, 2, 0, 1 }, { "BlossomTreeXL", 0, 0, 0, 1 }, { "BlossomTreeL", 12, 2, 0, 1 } }, -- trunks 1 stud clear of the next crown
		-- the north place: a lantern tree west of the pavilion, stone lanterns at its path, planters on the lawn (the second
		-- in front of the pavilion's west side, where the landing view sees it: behind the pavilion it was hidden and its
		-- base reached 1 stud into the backdrop). Fix round 3: the golden gate (compass N) stands east of the pavilion
		-- where the east lantern tree and planter stood
		TeaGarden = { { "BlossomLanternTree", -24, 0, 0, 1 }, { "StoneLantern", -5, -12, 180, 1 }, { "StoneLantern", 5, -12, 180, 1 },
			{ "Planter", -32, 6, 0, 1 }, { "Planter", -17, -6, 0, 1 } },
		NorthGarden = { { "BlossomTreeM", 0, 4, 0, 1 }, { "StoneLantern", -7, -4, 180, 1 }, { "FlowerPatch", 7, -3, 30, 1 }, { "Planter", -8, 7, 0, 1 }, { "BoulderStack", 9, 6, 250, 0.8 } },
		-- Fix round 3, Rule 2: story groups on the lower terrace against the bare middle cliff (ring 96, bands 8 to 32, bare
		-- tile in every bottom raised view), one big piece, two middle and two small; the big piece's back half a stud in
		-- front of the cliff, within one flat side of it, and under its cap's overhang (band 32)
		ShrineGroup = { { "CliffShrine", 0, 0, 0, 1 }, { "StoneLantern", -12, -2, 180, 1 }, { "StoneLantern", 12, -2, 180, 1 }, { "FlowerPatch", -6, -8, 20, 1 }, { "FlowerPatch", 6, -8, 200, 0.8 } }, -- every piece a stud or more clear of the next
		BambooGroup = { { "BambooClump", 0, 0, 0, 1 }, { "BoulderStack", -15, -1, 160, 1 }, { "StoneLantern", 13, -2, 180, 1 }, { "FlowerPatch", 4, -7, 40, 0.8 }, { "FlowerPatch", -5, -6, 200, 0.7 } },
	},
	-- Where the groups go: { group, angle, ring, terrace }. Five places, each with its hero and its groves, quieter ground
	-- between them (CP2 council: the even rhythm made every direction look the same). On the balcony the gaps between the
	-- places' groves are about 24-32, 77-102, 148-158, 223-239 and 277-332 (the rock buttresses stand in them).
	-- The middle lip's groves at north (B01-03: bottom_raised_N showed a bare middle ledge): five trees at 348, 7.6 studs
	-- clear of the giant lantern and of NorthGarden, and three at 20, 3.4 clear of NorthGarden's tree and of the middle
	-- cliff's buttress at 30. Not at 50: the Lantern Pagoda's base covers 47 to 63 degrees at ring 98.
	-- Fix round 3: the balcony groves at 16 and 269 gave way to the golden gate (N) and the waterwheel (W); the Rule 2
	-- groups stand on the lower terrace at the middles of the middle cliff's sides at 90, 210 and 345 (the shrine's back
	-- half a stud in front of the cliff at ring 96, the bamboo's 0.6), clear of the alcoves (50, 270), the buttresses (30,
	-- 315), the falls' ponds (125, 235, 290) and the lead's root (184 to 196).
	placements = {
		{ "TeaGarden", 0, 142, 3 }, { "GroveT3", 340, 130, 3 }, { "NorthGarden", 10, 112, 2 }, -- the Landing (with the pavilion, the giant lantern and the golden gate)
		{ "GroveT2Five", 348, 98, 2 }, { "GroveT2", 20, 98, 2 }, { "ShrineGroup", 345, 91.5, 1 },
		{ "Garden", 42, 81, 1 }, { "LipGarden", 50, 70, 1 }, { "GroveT2", 75, 98, 2 }, { "GroveT3", 40, 130, 3 }, { "GroveT3", 69, 130, 3 }, -- Pagoda Hill
		{ "ShrineGroup", 90, 91.5, 1 }, -- the gap at east (the pagoda lantern over it)
		{ "PondSide", 142, 80, 1 }, { "LipGarden", 118, 70, 1 }, { "GroveT2", 102, 98, 2 }, { "GroveT2", 147, 98, 2 }, { "GroveT3", 110, 130, 3 }, { "GroveT3", 140, 130, 3 }, -- Moon Gate Falls
		{ "Bridge", 166, 80, 1 }, { "Tea", 174, 113, 2 }, { "LipGarden", 181, 70, 1 }, { "GroveT2", 223, 98, 2 }, { "GroveT3", 166, 130, 3 }, { "GroveT3", 215, 130, 3 }, -- Great Blossom Tree
		{ "BambooGroup", 213, 92, 1 }, -- Max, 2026-12-11 "Move the three": LipGarden 182 -> 181, GroveT2 213 -> 223 and this
		-- 210 -> 213 clear the props chat's voted Great Blossom Tree by a stud (its numbers, b01v2_checks/inspection)
		{ "Bridge", 262, 80, 1 }, { "LipGarden", 279, 70, 1 }, { "GroveT2Five", 251, 98, 2 }, { "GroveT3", 247, 130, 3 }, -- Mill Falls
	},
	animalSpots = { 30, 130, 225, 330 }, -- four more animal spots on the lower terrace, at these angles ...
	animalSpotOut = 72, -- ... this far from the pit's axis
	-- Silhouettes on the backdrop in three rows (B01-05, XB-03): the front row lowest and deep plum, the back row tallest,
	-- lightest and warmest, so the backdrop reads in layers. None behind the lead tree or the pavilion. A row's shapes
	-- stand at its ring or a little nearer (fitted to the polygon backdrop), so none of a row may overlap another of it.
	far = {
		thickness = 1,
		proud = 0.1, -- every shape's back stays this far in front of the polygon backdrop (Biome01.far fits it with flatOut)
		rows = { { 159.4, "farBack" }, { 156.8, "farMid" }, { 155.2, "farFront" } }, -- { ring, colour }: a 40-stud back-row hill between two sides' middles comes in to 158.15, so the middle row stands 2.6 in front of the back row's ring
		hill = { steps = 3, shrink = 0.62 }, -- a stepped hill: each step this share of the one below, equal heights
		pagoda = { tiers = 3, bodyShare = 0.6, roofOver = 1.4 }, -- a far pagoda: tiers of a body and a wider roof, each narrower
		tree = { trunkWidth = 0.2, trunkHeight = 0.3, layers = { 0.7, 1, 0.8, 0.45 } }, -- a far blossom tree: a trunk and a rounded crown (shares of the shape's width and height)
		shapes = { -- { row, kind, angle, width, height above the balcony }
			{ 1, "hill", 26, 30, 22 }, { 2, "tree", 22, 12, 16 }, { 2, "tree", 31, 10, 13 }, { 3, "hill", 25, 20, 11 }, -- north-east
			{ 1, "hill", 44, 34, 24 }, { 1, "pagoda", 62, 12, 22 }, { 1, "hill", 77, 30, 20 }, -- Pagoda Hill
			{ 2, "tree", 39, 12, 16 }, { 2, "hill", 52, 24, 16 }, { 2, "tree", 71, 12, 16 },
			{ 3, "hill", 47, 22, 11 }, { 3, "hill", 66, 22, 10 }, { 3, "tree", 80, 9, 11 },
			{ 1, "hill", 113, 38, 22 }, { 1, "hill", 138, 34, 24 }, -- Moon Gate Falls
			{ 2, "tree", 108, 12, 15 }, { 2, "pagoda", 125, 10, 18 }, { 2, "tree", 144, 12, 16 },
			{ 3, "hill", 118, 24, 11 }, { 3, "hill", 133, 22, 10 },
			{ 1, "hill", 236, 34, 22 }, -- Mill Falls (the cleft at 290 stays clear; fix round 3: none behind the waterwheel, 262 to 278)
			{ 2, "pagoda", 248, 12, 20 }, { 2, "tree", 260, 12, 16 }, { 2, "tree", 280, 12, 15 },
			{ 3, "hill", 242, 24, 11 }, { 3, "hill", 258, 20, 10 },
			{ 1, "hill", 308, 34, 22 }, { 1, "hill", 333, 28, 20 }, -- north-west
			{ 2, "tree", 316, 12, 16 }, { 2, "pagoda", 326, 10, 16 },
			{ 3, "hill", 320, 24, 11 }, { 3, "tree", 337, 9, 11 },
		},
	},
	clouds = { { 95, 108, 84 }, { 222, 110, 92 }, { 322, 106, 96 } }, -- small cloud blocks in the open air, one per gap between places: { angle, ring, height above the band's bottom }
	petals = { -- slow falling petals: an unseen emitter plate over two places and one under the tree's canopy
		plates = { { 55, 90, 114, Vector3.new(50, 1, 40) }, { 190, 69, 61, Vector3.new(20, 1, 4) }, { 272, 90, 114, Vector3.new(50, 1, 40) } }, -- { angle, ring, band y, size }: the lead's in the open under its canopy's front (inside the crown the clumps hid its petals)
		rate = 5, lifetime = { 12, 15 }, speed = { 0.8, 2.6 }, size = { 0.9, 0.9 }, sizeJitter = 0.4, transparency = { 0, 0 }, fade = 0.08, spread = 25, accel = Vector3.new(0.6, -0.4, 0.3), spin = 80,
		colorA = Color3.fromRGB(255, 170, 210), colorB = Color3.fromRGB(255, 222, 236),
	},
	texture = { square = "rbxasset://textures/particles/SquareParticle.png", smoke = "rbxasset://textures/particles/smoke_main.dds", sparkle = "rbxasset://textures/particles/sparkles_main.dds" },
}
