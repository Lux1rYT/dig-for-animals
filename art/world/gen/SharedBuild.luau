--!strict
-- The shared vertical elements (WORLD_BRIEF 7.5) that are not part of one biome: the elevator rail in its notch at
-- north, from the Dig Tower down past every biome that is built, and the depth ruler beside it (a tick every 16
-- studs, a number plate every 64, text changeable). Also the dig volume marker of the surface section.
-- On the rail, over the last studs of every built band, a glowing panel in a Neon colour of the biome below it: the
-- next-biome marker (fix_b01_b02_spec_v002.md, P4; CP2 council: nothing said what lies deeper).
-- Each biome brings its own landing ledge, nameplates, pit boundary panels and dig volume (BiomeBuild.luau).
-- Everything here stays inside the notch or behind the pit wall's line: nothing is inside the dig cylinder, except the
-- pit's floor under the deepest built band (below).
-- Every stud and colour comes from WorldConfig.Shared, and the markers' colours from BiomePalette (generated).
-- 2026-12-02 (Max: "Yes, go ahead" on the world fixes, through the master chat), two more, each also callable alone
-- so the game-code chat can build them into its dev place:
--   Shared.notchBack(cfg)  a solid panel at the back of the notch over every built band, in the band's wall colour with
--                          its tile, CanQuery on, open over the landing's deck and door;
--   Shared.bottomCap(cfg)  the pit's floor under the deepest built band: a 24-sided-safe disc across the pit and the
--                          galleries, the next biome's crust, not yet broken (attribute PitFloor, tag BottomCap).
-- Status: run in Studio 2026-12-01 (Phase 3 fix round: built, every world check passes, 0 prop overlaps). The notch's
-- back and the bottom cap: run in Studio 2026-12-02 (built; every world check passes; the self-test finds 8 of 8).

local Kit = require(script.Parent.Kit)
local Art = require(script.Parent.Art)
local Layout = require(script.Parent.Layout)
local Palette = require(script.Parent.BiomePalette) :: any

local Shared = {}

-- The notch's back, one folder: per built band a low piece (from the band's bottom, or the top of its next-biome
-- marker, up to the landing deck's underside) and a high piece (from the top of the landing's door to the ceiling).
-- Above the ceiling the slab is solid behind the notch, and between the deck and the door top it stays open.
function Shared.notchBack(cfg: any): Folder
	local Sh = cfg.Shared
	local NB, NM = Sh.notchBack, Sh.nextMarker
	assert(NB, "WorldConfig.Shared.notchBack is missing")
	local R = cfg.PIT_RADIUS
	local out = R + Sh.notchDepth - NB.thickness / 2
	local folder = Kit.folder(nil, "NotchBack")
	for i = 1, cfg.BuiltBiomes do
		local band = Layout.band(cfg, i)
		local p = Palette[i]
		assert(p, `BiomePalette has no biome {i}`)
		local deckTop = band.ceiling - Sh.landingBelowCeiling
		local low = band.bottom + (if NM.neon[i + 1] and Palette[i + 1] then NM.size.Y else 0)
		local pieces = {
			{ "Low", low, deckTop - Sh.landingThickness },
			{ "High", deckTop + Sh.landingDoor, band.ceiling },
		}
		for _, piece in pieces do
			local name, y0, y1 = piece[1], piece[2], piece[3]
			assert(y1 > y0, `notch back {i} {name}: {y0} to {y1}`)
			local part = Kit.box(folder, `NotchBack{i}{name}`, Vector3.new(Sh.notchWidth, y1 - y0, NB.thickness), Kit.frame(cfg, 0, out, (y0 + y1) / 2), { color = p.cliff, query = true })
			Art.tile(cfg, part, "Back", p.tile == "strong") -- the face toward the pit (Kit.frame: -Z points away from it)
			part:SetAttribute("Band", i)
			Art.tag(part, "NotchBack")
		end
	end
	return folder
end

-- The pit's floor under the deepest built band. Its top is that band's bottom, so the band's dig volume ends on it.
function Shared.bottomCap(cfg: any): Model
	local BC, H = cfg.Shared.bottomCap, cfg.Hub
	assert(BC, "WorldConfig.Shared.bottomCap is missing")
	local top = -cfg.SURFACE_THICKNESS - cfg.BuiltBiomes * cfg.BIOME_HEIGHT
	local nextIndex = cfg.BuiltBiomes + 1
	local model = Instance.new("Model")
	model.Name = "BottomCap"
	model:SetAttribute("PitFloor", true)
	model:SetAttribute("Top", top)
	model:SetAttribute("Bottom", top - BC.thickness)
	-- the darker dirt with the dig floor's fine squares: with the wall's 4-stud squares and the light dirt it read as a
	-- waffle in the first capture (2026-12-02)
	local crust = Kit.cylinder(model, cfg, "Crust", BC.radius, top, BC.thickness, { color = H.colors.dirtDark, collide = true })
	local period = cfg.Tile.digSquare * 2
	Art.tile(cfg, crust, "Right", true, period, nil, nil, period) -- Kit.cylinder lays the part on its side: +X ("Right") points up
	Art.tag(crust, "LF_Ground")
	local nextBiome = Palette[nextIndex]
	if nextBiome then
		model:SetAttribute("NextBiome", nextIndex)
		local K = BC.crack
		local y = cfg.ORIGIN.Y + top + K.rise - K.height / 2 -- a world height: the segments are placed with CFrame.lookAt
		local function segment(name: string, a: Vector3, b: Vector3)
			local mid = (a + b) / 2
			local length = (b - a).Magnitude
			local cf = CFrame.lookAt(Vector3.new(mid.X, y, mid.Z), Vector3.new(b.X, y, b.Z))
			Kit.box(model, name, Vector3.new(K.width, K.height, length + K.width), cf, { color = nextBiome.glowPart, material = Enum.Material.Neon })
		end
		for n, c in BC.cracks do
			local angle, inner, bend, outer, turn = c[1], c[2], c[3], c[4], c[5]
			local p0 = Kit.at(cfg, angle, inner, 0)
			local p1 = Kit.at(cfg, angle, bend, 0)
			local p2 = Kit.at(cfg, angle + turn, outer, 0)
			segment(`Crack{n}a`, p0, p1)
			segment(`Crack{n}b`, p1, p2)
		end
	end
	Art.pivotBottom(model, CFrame.new(cfg.ORIGIN + Vector3.new(0, top - BC.thickness, 0))) -- auditWorld: pivots at the bottom centre
	Art.tag(model, "BottomCap")
	return model
end

-- Returns the Shared folder's contents and the surface's marker folder (for World._Markers), not parented.
function Shared.build(cfg: any): (Folder, Folder)
	local Sh, H = cfg.Shared, cfg.Hub
	local R = cfg.PIT_RADIUS
	local root = Kit.folder(nil, "Shared")
	-- with the Dig Tower gone (Hub.tower.use off, 2026-12-19) the rail ends just under the notch's LiftPlate
	local top = H.rimRise + (if H.tower.use then Sh.railTop else Sh.railTopNoTower)
	local bottom = -cfg.SURFACE_THICKNESS - cfg.BuiltBiomes * cfg.BIOME_HEIGHT
	local length = top - bottom
	local mid = (top + bottom) / 2
	local RC, UC = Sh.railColors, Sh.rulerColors
	-- the rail: two rails, a toothed strip between them and ties behind
	local rail = Art.model("ElevatorRail", "elevator_rail")
	rail:SetAttribute("LF_AllowFloat", true) -- it hangs in the notch from the Dig Tower
	rail:SetAttribute("Top", top)
	rail:SetAttribute("Bottom", bottom)
	for _, sx in { -1, 1 } do
		Kit.box(rail, "Rail", Vector3.new(Sh.railSize, length, Sh.railSize), Kit.frame(cfg, 0, R + Sh.railOut, mid, sx * Sh.railX), { color = RC.rail })
	end
	Kit.box(rail, "Rack", Vector3.new(Sh.rack.X, length, Sh.rack.Z), Kit.frame(cfg, 0, R + Sh.railOut + Sh.railSize / 2 - Sh.rack.Z / 2, mid), { color = RC.rack })
	local y = -Sh.tieEvery / 2
	while y > bottom do
		Kit.box(rail, "Tie", Sh.tie, Kit.frame(cfg, 0, R + Sh.railOut + Sh.railSize / 2 + Sh.tie.Z / 2, y), { color = RC.tie })
		y -= Sh.tieEvery
	end
	-- the next biome's marker: over the last studs of every built band, a glowing panel in a Neon colour of the biome
	-- below it, behind the ties, where it also backs the notch's open slot. A player on the bottom floor sees it when
	-- the next biome is about to open. Shared.nextMarker.neon[i] is { palette key, scale } for biome i: a biome without
	-- an entry (its palette is a placeholder) gets no marker, and the surface section never does.
	local NM = Sh.nextMarker
	assert(NM, "WorldConfig.Shared.nextMarker is missing (see research/phase3/impl/shared_config.luau)")
	for i = 2, cfg.BuiltBiomes + 1 do
		local p, neon = Palette[i], NM.neon[i]
		if p and neon then
			local g: Color3, k: number = p[neon[1]], neon[2]
			assert(g, `Shared.nextMarker: the palette of biome {i} has no colour '{neon[1]}'`)
			local border = -cfg.SURFACE_THICKNESS - (i - 1) * cfg.BIOME_HEIGHT -- the top of biome i
			local panel = Kit.box(rail, `NextMarker{i}`, NM.size, Kit.frame(cfg, 0, R + NM.out, border + NM.size.Y / 2), { color = Color3.new(g.R * k, g.G * k, g.B * k), material = Enum.Material.Neon })
			panel:SetAttribute("NextBiome", i)
		end
	end
	Art.pivotBottom(rail, Kit.frame(cfg, 0, R + Sh.railOut, bottom))
	rail.Parent = root
	-- the depth ruler: a mast in the notch with a dark tick every tickEvery studs, and number plates beside the notch
	local ruler = Art.model("DepthRuler", "depth_ruler")
	ruler:SetAttribute("LF_AllowFloat", true)
	local mastOut = R + Sh.rulerOut
	Kit.box(ruler, "Mast", Vector3.new(Sh.rulerStrip.X, -bottom, Sh.rulerStrip.Z), Kit.frame(cfg, 0, mastOut, bottom / 2, Sh.rulerSide), { color = UC.strip })
	local depth = Sh.tickEvery
	while -depth > bottom do
		Kit.box(ruler, "Tick", Sh.tick, Kit.frame(cfg, 0, mastOut, -depth, Sh.rulerSide), { color = UC.tick })
		if depth % Sh.plateEvery == 0 then
			local plate = Kit.box(ruler, `DepthPlate{depth}`, Sh.plate, Kit.frame(cfg, 0, R + Sh.plateOut, -depth, Sh.rulerSide + Sh.plateSide), { color = UC.plate })
			Art.sign(plate, "Back", string.format(Sh.plateText, depth), { color = UC.plateText, font = Enum.Font.GothamBlack, pad = 0.1, name = "Plate" })
			plate:SetAttribute("Depth", depth)
			Art.tag(plate, "DepthPlate")
		end
		depth += Sh.tickEvery
	end
	Art.pivotBottom(ruler, Kit.frame(cfg, 0, mastOut, bottom, Sh.rulerSide))
	ruler.Parent = root
	-- the notch's back and the pit's floor under the deepest built band (2026-12-02)
	Shared.notchBack(cfg).Parent = root
	Shared.bottomCap(cfg).Parent = root
	-- markers: the dig volume of the surface section (from where the dig floor starts down to the first biome)
	local markers = Kit.folder(nil, "Surface")
	markers:SetAttribute("Biome", 0)
	local volume = Kit.cylinder(markers, cfg, "DigVolume", R, -cfg.DIG_START_DEPTH, cfg.SURFACE_THICKNESS - cfg.DIG_START_DEPTH, { color = H.colors.dirt, transparency = 1 })
	volume:SetAttribute("Biome", 0)
	volume:SetAttribute("BiomeName", "Surface")
	volume:SetAttribute("Top", -cfg.DIG_START_DEPTH)
	volume:SetAttribute("Bottom", -cfg.SURFACE_THICKNESS)
	volume:SetAttribute("Radius", R)
	volume:SetAttribute("Sides", cfg.PIT_SIDES)
	Art.tag(volume, "DigVolume")
	return root, markers
end

return Shared
