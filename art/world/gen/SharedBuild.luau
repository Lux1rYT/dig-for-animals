--!strict
-- The shared vertical elements (WORLD_BRIEF 7.5) that are not part of one biome: the elevator rail in its notch at
-- north, from the Dig Tower down past every biome that is built, and the depth ruler beside it (a tick every 16
-- studs, a number plate every 64, text changeable). Also the dig volume marker of the surface section.
-- On the rail, over the last studs of every built band, a glowing panel in a Neon colour of the biome below it: the
-- next-biome marker (fix_b01_b02_spec_v002.md, P4; CP2 council: nothing said what lies deeper).
-- Each biome brings its own landing ledge, nameplates, pit boundary panels and dig volume (BiomeBuild.luau).
-- Everything here stays inside the notch or behind the pit wall's line: nothing is inside the dig cylinder.
-- Every stud and colour comes from WorldConfig.Shared, and the markers' colours from BiomePalette (generated).
-- Status: run in Studio 2026-12-01 (Phase 3 fix round: built, every world check passes, 0 prop overlaps).

local Kit = require(script.Parent.Kit)
local Art = require(script.Parent.Art)
local Palette = require(script.Parent.BiomePalette) :: any

local Shared = {}

-- Returns the Shared folder's contents and the surface's marker folder (for World._Markers), not parented.
function Shared.build(cfg: any): (Folder, Folder)
	local Sh, H = cfg.Shared, cfg.Hub
	local R = cfg.PIT_RADIUS
	local root = Kit.folder(nil, "Shared")
	local top = H.rimRise + Sh.railTop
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
