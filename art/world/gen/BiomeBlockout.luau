--!strict
-- Greybox of one biome band (WORLD_BRIEF section 7): the slab with its trim ring, three terraces that step
-- back as they rise, the cliffs between them, the backdrop, and stand-ins for landmarks, flow features and
-- props so the scale can be judged. Used for the CP1 band-height tests. Every world dimension comes from WorldConfig
-- (Biome, HubParts, OtherFloor); v2 moved the last inline numbers there (values unchanged, checked part by part).
-- Shell parts answer view rays (query) but have no collision; nothing reaches inside PIT_RADIUS.
-- v3 (2026-11-29, reference image 12): with PIT_SHAPE "square" the rings are squares; stand-ins are placed where their
-- direction meets the square ring (Kit.ringOut), props run along each wall, and the test floors are square.
-- Status: run in Studio 2026-11-27; the square band 2026-11-29 (v3b's prop count rule gives the same 28 props per
-- band as the scenes built with v3; checked 2026-11-29).

local Kit = require(script.Parent.Kit)
local Layout = require(script.Parent.Layout)

local Blockout = {}

-- The stub of surface above the first band, so the pit has a mouth.
function Blockout.surfaceStub(cfg: any, parent: Instance)
	local G = cfg.Greybox
	local stub = Kit.folder(parent, "SurfaceStub")
	Kit.ringSolid(stub, cfg, "Ground", cfg.PIT_RADIUS, cfg.PIT_RADIUS + cfg.GALLERY_DEPTH + cfg.Biome.wallThickness, 0, cfg.SURFACE_THICKNESS, { color = G.ground, query = true })
end

function Blockout.band(cfg: any, parent: Instance, index: number, tint: any): Folder
	local B, G = cfg.Biome, cfg.Greybox
	local band = Layout.band(cfg, index)
	local root = Kit.folder(parent, `Band{index}`)
	root:SetAttribute("Top", band.top)
	root:SetAttribute("Bottom", band.bottom)
	local shell = Kit.folder(root, "Shell")
	local terraces = Kit.folder(root, "Terraces")
	local standins = Kit.folder(root, "StandIns")

	-- the slab: its pit edge is the trim ring, its underside is this band's ceiling
	Kit.ringSolid(shell, cfg, "Slab", cfg.PIT_RADIUS, band.back + B.wallThickness, band.top, cfg.TRANSITION_HEIGHT, { color = G.trim, query = true })

	local below = band.bottom
	for i, t in band.terraces do
		local capTop = t.floor
		Kit.ringSolid(terraces, cfg, `Cap{i}`, t.inner, t.outer, capTop, B.floorThickness, { color = tint.floor, query = true })
		local cliffTop = capTop - B.floorThickness
		local cliff = Kit.ringWall(shell, cfg, `Cliff{i}`, t.inner, cliffTop, cliffTop - below, B.wallThickness, { color = tint.cliff, query = true })
		for _, p in cliff do
			p:SetAttribute("Element", `cliff{i}`)
		end
		below = capTop - B.floorThickness
	end
	local last = band.terraces[#band.terraces]
	local back = Kit.ringWall(shell, cfg, "Backdrop", band.back, band.ceiling, band.ceiling - last.floor, B.wallThickness, { color = tint.back, query = true })
	for _, p in back do
		p:SetAttribute("Element", "backdrop")
	end

	-- stand-ins
	local upper = band.terraces[#band.terraces]
	for n, angle in B.heroAngles do
		local height = math.min(B.heroSize.Y, band.ceiling - upper.floor - B.heroCeilingGap)
		local size = Vector3.new(B.heroSize.X, height, B.heroSize.Z)
		local hero = Kit.box(standins, `Hero{n}`, size, Kit.frame(cfg, angle, Kit.ringOut(cfg, angle, (upper.inner + upper.outer) / 2), upper.floor + height / 2), { color = G.hero, query = true })
		hero:SetAttribute("Element", "hero")
	end
	for n, angle in B.flowAngles do
		for i = 2, #band.terraces do
			local t, lower = band.terraces[i], band.terraces[i - 1]
			local drop = t.floor - lower.floor
			local flow = Kit.box(standins, `Flow{n}_{i}`, Vector3.new(B.flowWidth, drop, B.flowThickness), Kit.frame(cfg, angle, Kit.ringOut(cfg, angle, t.inner - B.flowInset), lower.floor + drop / 2), { color = G.flow, material = Enum.Material.Neon, query = true })
			flow:SetAttribute("Element", "flow")
		end
	end
	local lowest = band.terraces[1]
	if cfg.PIT_SHAPE == "square" then
		-- along each wall of the square, props propEvery studs apart, centred on the wall's middle, the outer ones
		-- more than half a spacing from the corners (so two walls' props never crowd a corner): on the 128-stud
		-- prop line of the side-112 band that is 7 per wall. v3b: the count no longer hangs on float rounding
		-- (v3 took floor(wall / every); the wall came out as 127.99999999999999, which also gave 7).
		local half = Kit.halfSide(cfg, lowest.inner + B.propOut)
		local every = cfg.Square.propEvery
		local count = math.max(1, math.ceil(half * 2 / every - 1e-6) - 1)
		for i = 0, cfg.PIT_SIDES - 1 do
			for j = 1, count do
				local lateral = (j - (count + 1) / 2) * every
				local prop = Kit.box(standins, `Prop{i}_{j}`, B.propSize, Kit.frame(cfg, Kit.sideAngle(cfg, i), lowest.inner + B.propOut, lowest.floor + B.propSize.Y / 2, lateral), { color = G.prop, query = true })
				prop:SetAttribute("Element", "prop")
			end
		end
		return root
	end
	for i = 0, cfg.PIT_SIDES - 1 do
		local prop = Kit.box(standins, `Prop{i}`, B.propSize, Kit.frame(cfg, Kit.sideAngle(cfg, i), lowest.inner + B.propOut, lowest.floor + B.propSize.Y / 2), { color = G.prop, query = true })
		prop:SetAttribute("Element", "prop")
	end
	return root
end

-- Stand-ins for a band's first sight: things hanging from the ceiling, slabs floating high in the gallery,
-- and one lead landmark that runs from the middle terrace to just under the ceiling.
function Blockout.firstSight(cfg: any, bandFolder: Instance, index: number)
	local B, G = cfg.Biome, cfg.Greybox
	local F = B.firstSight
	local band = Layout.band(cfg, index)
	local folder = Kit.folder(bandFolder, "FirstSight")
	local n = 0
	for angle = 0, 359, F.hangEvery do
		n += 1
		local length = F.hangLengths[(n - 1) % #F.hangLengths + 1]
		local radius = F.hangRadii[(n - 1) % #F.hangRadii + 1]
		local part = Kit.box(folder, `Hang{n}`, Vector3.new(F.hangWidth, length, F.hangWidth), Kit.frame(cfg, angle + F.hangOffset, Kit.ringOut(cfg, angle + F.hangOffset, radius), band.ceiling - length / 2), { color = G.hang, query = true })
		part:SetAttribute("Element", "hanging")
		part:SetAttribute("LF_AllowFloat", true)
	end
	n = 0
	for angle = 0, 359, F.floatEvery do
		n += 1
		local below = F.floatBelowCeiling[(n - 1) % #F.floatBelowCeiling + 1]
		local part = Kit.box(folder, `Float{n}`, F.floatSize, Kit.frame(cfg, angle + F.floatOffset, Kit.ringOut(cfg, angle + F.floatOffset, F.floatRadius), band.ceiling - below), { color = G.float, query = true })
		part:SetAttribute("Element", "floating")
		part:SetAttribute("LF_AllowFloat", true)
	end
	local middle = band.terraces[math.min(2, #band.terraces)]
	local height = band.ceiling - F.leadCeilingGap - middle.floor
	local lead = Kit.box(folder, "Lead", Vector3.new(F.leadWidth, height, F.leadWidth), Kit.frame(cfg, F.leadAngle, Kit.ringOut(cfg, F.leadAngle, (middle.inner + middle.outer) / 2), middle.floor + height / 2), { color = G.lead, query = true })
	lead:SetAttribute("Element", "lead")
end

-- A stack of dummy bands under a surface stub, for the band-height test.
function Blockout.stack(cfg: any, name: string, count: number): Folder
	local root = Kit.folder(nil, name)
	root:SetAttribute("BiomeHeight", cfg.BIOME_HEIGHT)
	root:SetAttribute("PitRadius", cfg.PIT_RADIUS)
	Blockout.surfaceStub(cfg, root)
	for index = 1, count do
		local tints = cfg.Greybox.bands
		Blockout.band(cfg, root, index, tints[(index - 1) % #tints + 1])
	end
	return root
end

-- The movable disc a digging player stands on. `y` is the height of its top, relative to ORIGIN.
function Blockout.testFloor(cfg: any, parent: Instance, y: number): Part
	local old = parent:FindFirstChild("TestFloor")
	if old then
		old:Destroy()
	end
	local H = cfg.HubParts
	local disc = Kit.pitFloor(parent, cfg, "TestFloor", H.digFloorInset, y, H.digFloorThickness, { color = cfg.Greybox.digFloor, collide = true })
	disc:SetAttribute("TestOnly", true)
	return disc
end

-- How another player's floor looks to this client (Config.OtherFloor): a glass disc with a lighter edge.
-- For the two-player mock only; the scripting session owns the real floors.
function Blockout.otherFloor(cfg: any, parent: Instance, y: number, name: string?): Folder
	local O = cfg.OtherFloor
	local folder = Kit.folder(parent, name or "OtherFloor")
	local H = cfg.HubParts
	local disc = Kit.pitFloor(folder, cfg, "Disc", H.digFloorInset, y, H.digFloorThickness, { color = cfg.Greybox.digFloor, transparency = O.transparency })
	disc:SetAttribute("TestOnly", true)
	Kit.ringSolid(folder, cfg, "Edge", cfg.PIT_RADIUS - O.edgeWidth, cfg.PIT_RADIUS - H.digFloorInset, y + O.edgeLift, O.edgeThickness, { color = O.edgeColor, transparency = O.edgeTransparency })
	return folder
end

return Blockout
