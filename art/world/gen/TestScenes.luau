--!strict
-- Test scenes for CP1 that are not part of the world (edit time only, never gameplay):
--   neonChart      every glow and ore colour on Neon blocks at several brightness scales, to read back how Neon
--                  renders each one (research/render_check_v001.md, "What the Neon chart showed")
--   twoPlayerMock  two dummies on their own dig floors 40 studs apart, the upper floor drawn as another player's
--                  floor (WorldConfig.OtherFloor), to show what the lower player sees (CP1_TESTS.md)
--   strata         the world seen from outside as a layered block (reference image 12): a hub on top and one stratum
--                  per biome under it, in the bible's colours, with a cap line and a name sign per side
--   paletteBand    one biome band in its own colours with the tile, landmarks on the walls, glowing columns in the
--                  corners and first-sight stand-ins: what a digger sees in a square pit (asked for by the council)
-- Layout numbers here are test-scene values, not world dimensions; world dimensions come from WorldConfig.
-- Status: neonChart and twoPlayerMock run in Studio 2026-11-27 (see CP1_TESTS.md); strata and paletteBand run 2026-11-29.

local Kit = require(script.Parent.Kit)
local Biome = require(script.Parent.BiomeBlockout)
local Layout = require(script.Parent.Layout)
local Swatch = require(script.Parent.Swatch)

local TestScenes = {}

TestScenes.NEON_SCALES = { 1.0, 0.8, 0.65, 0.5 }
local CHART = { block = 4, step = 6, rowStep = 7, backdrop = Vector3.new(130, 34, 1), backdropGrey = 128 }

-- Builds the chart under `parent` at `origin` (centre of the backdrop). One column per colour (the glows of all biomes,
-- then their ores), one row per scale. Each block's part colour is the colour times the scale, as exact floats.
function TestScenes.neonChart(parent: Instance, origin: Vector3, palette: { any }): Folder
	local root = Kit.folder(parent, "NeonCalibration")
	root:SetAttribute("Note", "Neon calibration chart for CP1: each glow and ore colour at several brightness scales. Test only.")
	local grey = CHART.backdropGrey / 255
	Kit.box(root, "Backdrop", CHART.backdrop, CFrame.new(origin + Vector3.new(0, 0, -2)), { color = Color3.new(grey, grey, grey) })
	local colours = {}
	for i, p in palette do table.insert(colours, { "g" .. i, p.glow }) end
	for i, p in palette do table.insert(colours, { "o" .. i, p.ore }) end
	local half = (#colours + 1) / 2
	for c, item in colours do
		for s, k in TestScenes.NEON_SCALES do
			local col = item[2]
			local x = (c - half) * CHART.step
			local y = ((#TestScenes.NEON_SCALES + 1) / 2 - s) * CHART.rowStep
			Kit.box(root, item[1] .. "_" .. s, Vector3.new(CHART.block, CHART.block, 1), CFrame.new(origin + Vector3.new(x, y, 0)), { color = Color3.new(col.R * k, col.G * k, col.B * k), material = Enum.Material.Neon })
		end
	end
	return root
end

local MOCK = { aAngle = 200, aRadius = 26, bAngle = 20, bRadius = 24, footLift = 3.01, colourA = Color3.fromRGB(40, 110, 230), colourB = Color3.fromRGB(240, 120, 30) }

-- Builds the two-player mock: a surface stub and two bands in palette colours (with first-sight stand-ins), player A's
-- own floor at yA, player B's floor at yB drawn as another player's floor, and two dummies (from `dummyTemplate`).
function TestScenes.twoPlayerMock(cfg: any, parent: Instance, palette: { any }, dummyTemplate: Model, yA: number, yB: number): Folder
	local root = Kit.folder(nil, "TwoPlayerMock")
	root:SetAttribute("Note", "Static mock for CP1: per-player dig floors. A stands on its own floor; B's floor is drawn as A's client would show another player's floor. Test only.")
	Biome.surfaceStub(cfg, root)
	for i = 1, 2 do
		local p = palette[i]
		local band = Biome.band(cfg, root, i, { cliff = p.cliff, floor = p.cap, back = p.backdrop[1] })
		Biome.firstSight(cfg, band, i)
	end
	local own = Biome.testFloor(cfg, root, yA)
	own.Name = "OwnFloor_A"
	Biome.otherFloor(cfg, root, yB, "OtherFloor_B")
	local o = cfg.ORIGIN
	local function place(name: string, pos: Vector3, face: Vector3, colour: Color3)
		local d = dummyTemplate:Clone()
		d.Name = name
		d:PivotTo(CFrame.lookAt(pos, Vector3.new(face.X, pos.Y, face.Z)))
		for _, part in d:GetDescendants() do
			if part:IsA("BasePart") and (string.find(part.Name, "Torso") or string.find(part.Name, "Arm")) then part.Color = colour end
		end
		d.Parent = root
	end
	local aPos = o + Kit.dir(MOCK.aAngle) * MOCK.aRadius + Vector3.new(0, yA + MOCK.footLift, 0)
	local bPos = o + Kit.dir(MOCK.bAngle) * MOCK.bRadius + Vector3.new(0, yB + MOCK.footLift, 0)
	place("PlayerA", aPos, o + Kit.dir(MOCK.bAngle) * MOCK.bRadius, MOCK.colourA)
	place("PlayerB", bPos, o + Kit.dir(MOCK.aAngle) * MOCK.aRadius, MOCK.colourB)
	root.Parent = parent
	return root
end

local STRATA = {
	capProud = 1.5, -- the cap line stands this far out from the stratum
	sign = Vector3.new(300, 56, 2), -- name plate on each side
	signDistance = 20000, -- a SurfaceGui is not drawn beyond its MaxDistance (1,000 studs by default)
	tileStuds = 64, -- the tile image covers this many studs: squares of 32, so the checker reads from far away
	signColor = Color3.fromRGB(92, 62, 40),
	soil = Color3.fromRGB(150, 106, 70), -- the surface layer between the grass and the first biome
	grass = Color3.fromRGB(140, 218, 96),
	grassThickness = 3,
	blocksPerSide = 6, -- accent and glow blocks on each side of a stratum, so its second and third colours show
	blockSizes = { 24, 32, 40 },
	blockDepth = 4,
	seed = 12,
}

-- Builds the layered block under a hub that already stands at cfg.ORIGIN. `tile` puts the checker tile on every
-- stratum (Swatch.loadTiles must work: the tile preview is not saved with the place). Each stratum is one solid
-- block as wide as the hub, so this is a look at the outside only: nothing here is the real biome gallery.
function TestScenes.strata(cfg: any, parent: Instance, palette: { any }, tile: boolean): Folder
	local root = Kit.folder(nil, "StrataMock")
	root:SetAttribute("Note", "The world's outside as a layered block (reference image 12): a look test for CP1. Test only.")
	local S = cfg.Surface
	local L = Layout.surface(cfg)
	local half = L.boundary + S.boundaryThickness -- the hub's outer edge
	local o = cfg.ORIGIN
	local sides = { Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right }
	local rng = Random.new(STRATA.seed)
	-- the surface layer: soil under the hub's ground, and a grass cap on the boundary cliff
	Kit.box(root, "Soil", Vector3.new(half * 2, cfg.SURFACE_THICKNESS - S.groundThickness, half * 2), CFrame.new(o + Vector3.new(0, -(cfg.SURFACE_THICKNESS + S.groundThickness) / 2, 0)), { color = STRATA.soil })
	Kit.ringSolid(root, cfg, "GrassCap", L.boundary - STRATA.capProud, half + STRATA.capProud, S.boundaryHeight + STRATA.grassThickness, STRATA.grassThickness, { color = STRATA.grass })
	for i, p in palette do
		local top = -cfg.SURFACE_THICKNESS - (i - 1) * cfg.BIOME_HEIGHT
		local body = cfg.BIOME_HEIGHT - cfg.TRANSITION_HEIGHT
		local block = Kit.box(root, `Stratum{i}`, Vector3.new(half * 2, body, half * 2), CFrame.new(o + Vector3.new(0, top - cfg.TRANSITION_HEIGHT - body / 2, 0)), { color = p.cliff })
		block:SetAttribute("Biome", p.name)
		local capSide = (half + STRATA.capProud) * 2
		local cap = Kit.box(root, `Cap{i}`, Vector3.new(capSide, cfg.TRANSITION_HEIGHT, capSide), CFrame.new(o + Vector3.new(0, top - cfg.TRANSITION_HEIGHT / 2, 0)), { color = p.cap })
		if tile then
			for _, face in sides do
				Swatch.texture(block, face, STRATA.tileStuds, STRATA.tileStuds, nil, nil, p.tile == "strong")
				Swatch.texture(cap, face, STRATA.tileStuds, STRATA.tileStuds, nil, nil, p.tile == "strong")
			end
		end
		local middle = top - cfg.TRANSITION_HEIGHT - body / 2
		for n = 0, 3 do
			local angle = n * 90
			local plate = Kit.box(root, `Sign{i}_{n}`, STRATA.sign, Kit.frame(cfg, angle, half + STRATA.sign.Z / 2, middle), { color = STRATA.signColor })
			Kit.sign(plate, p.name, Enum.NormalId.Front)
			local gui = plate:FindFirstChild("Sign")
			if gui and gui:IsA("SurfaceGui") then
				gui.MaxDistance = STRATA.signDistance
				gui.PixelsPerStud = 2 -- a plate this big needs few pixels per stud (scaled text stops growing at 100 pixels)
				local label = gui:FindFirstChildOfClass("TextLabel")
				if label then
					label.TextColor3 = Color3.new(1, 1, 1)
				end
			end
			-- accent and glow blocks either side of the plate, on a coarse grid, seeded
			for k = 1, STRATA.blocksPerSide do
				local size = STRATA.blockSizes[rng:NextInteger(1, #STRATA.blockSizes)]
				local reach = half - size
				local lateral = rng:NextNumber(STRATA.sign.X / 2 + size, reach) * (if k % 2 == 0 then 1 else -1)
				local y = middle + rng:NextNumber(-(body - size) / 2 + 4, (body - size) / 2 - 4)
				local glow = k % 3 == 0
				Kit.box(root, `Block{i}_{n}_{k}`, Vector3.new(size, size, STRATA.blockDepth), Kit.frame(cfg, angle, half + STRATA.blockDepth / 2, y, lateral),
					{ color = if glow then (p.glowPart or p.glow) else p.accent, material = if glow then Enum.Material.Neon else nil })
			end
		end
	end
	root.Parent = parent
	return root
end

local PALETTE_BAND = {
	wallLandmarks = { 0, 90, 180, 270 }, -- one landmark stand-in on the middle of each wall
	column = 6, -- side of the glowing corner columns
}

-- Biome `index` as one band in its own colours under a surface stub. Landmark stand-ins stand on the middle of each
-- wall; a glowing column stands in every corner of the two upper cliffs (never in the pit's own corners, which are
-- dig volume); the first-sight stand-ins hang and float as in the first-sight test. Stand-ins take palette colours:
-- landmarks, the lead and hanging pieces the accent, floating slabs and props the cap, columns the glow.
function TestScenes.paletteBand(cfg: any, parent: Instance, palette: { any }, index: number, name: string, tile: boolean): Folder
	local biome = table.clone(cfg.Biome)
	biome.heroAngles = PALETTE_BAND.wallLandmarks
	biome.flowAngles = {}
	local c = table.clone(cfg)
	c.Biome = biome
	local p = palette[index]
	local root = Kit.folder(nil, name)
	root:SetAttribute("Note", "One biome band in palette colours on a square or round pit: a look test for CP1. Test only.")
	root:SetAttribute("Biome", p.name)
	Biome.surfaceStub(c, root)
	local band = Biome.band(c, root, index, { cliff = p.cliff, floor = p.cap, back = p.backdrop[1] })
	Biome.firstSight(c, band, index)
	local layout = Layout.band(c, index)
	local columns = Kit.folder(band, "CornerColumns")
	for i = 2, #layout.terraces do
		local t, lower = layout.terraces[i], layout.terraces[i - 1]
		local drop = t.floor - lower.floor
		local out = t.inner - PALETTE_BAND.column / 2
		for side = 0, c.PIT_SIDES - 1 do
			-- the corner clockwise of this side: as far along the side as the wall behind it is out
			local col = Kit.box(columns, `Column{i}_{side}`, Vector3.new(PALETTE_BAND.column, drop, PALETTE_BAND.column),
				Kit.frame(c, Kit.sideAngle(c, side), out, lower.floor + drop / 2, Kit.halfSide(c, out)), { color = p.glowPart or p.glow, material = Enum.Material.Neon, query = true })
			col:SetAttribute("Element", "column")
		end
	end
	for _, d in band:GetDescendants() do
		if d:IsA("BasePart") then
			local element = d:GetAttribute("Element")
			if element == "hero" or element == "lead" or element == "hanging" then
				d.Color = p.accent
			elseif element == "floating" or element == "prop" then
				d.Color = p.cap
			end
		end
	end
	if tile then
		Swatch.dressBand("Texture", band)
	end
	root.Parent = parent
	return root
end

return TestScenes
