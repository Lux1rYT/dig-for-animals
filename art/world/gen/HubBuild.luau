--!strict
-- The REAL surface hub (WORLD_BRIEF section 6, Phase 2): a bright dig-site park round the pit. It keeps the layout
-- that was measured at CP1 (Layout.surface: rings, 12 stall slots, plots, six mirrored stairways, the Dig Tower at
-- north) and the names the hub checks look for (Ground, PitRim with Masts, Lip* and Stair* parts, PlotPaths with
-- Path<n> and PathStripe<n>, Plots, Stations, DigTower with its Leg parts and towersign rows, Boundary), so
-- HubTests.check, HubTests.mapSight and Checks.digCylinder run on it unchanged. The greybox generator
-- (SurfaceBlockout.luau) stays as the record of what was measured.
-- Every stud and colour comes from WorldConfig (Surface, HubParts, Hub, Shared, StationGroups, Stations).
-- Folders: Ground, PitRim, PlotPaths, Plots, Stations, DigTower, Boundary, Decor.
-- 2026-12-19 (Max): Config.Hub.tower.use false (the default now) builds no DigTower: the cage floor stays as
-- PitRim.LiftPlate and Decor.TowerPark (Config.Hub.towerSpot) stands in its place; HubTests.mapSight needs the tower.
-- 2026-12-19 (Max, Task C): Config.Hub.stands.cleanup leaves the removed stations unbuilt and cleans every kept stand
-- (cleanStand below; Hub.cleanStations does the same to a live hub).
-- Placement fractions of a part's own size (halves, quarters) stay in code; every other stud comes from the config.
-- Status: run in Studio 2026-11-30 (Phase 2, with the CP2 review fixes). The modelled stands (Config.Hub.stands,
-- standStall below): run in Studio 2026-12-01 on a throwaway hub copy (the kit's IMPORT.md, "The hub swap"), then the
-- real hub rebuilt with it the same day (Max: "Yes, rebuild the hub"; all world checks and walks pass).

local Kit = require(script.Parent.Kit)
local Layout = require(script.Parent.Layout)
local Art = require(script.Parent.Art)

local Hub = {}

-- The Blender prop kit's swap (Config.Hub.props, gen/PropSwap.luau), or nil while it is off. Required here and not at
-- the top of the file: the module is only needed, and only has to be loaded, while the swap is on.
local function propSwap(cfg: any): any
	local Pr = cfg.Hub.props
	if not (Pr and Pr.use) then
		return nil
	end
	local module = (script.Parent :: Instance):FindFirstChild("PropSwap")
	assert(module and module:IsA("ModuleScript"), "Config.Hub.props.use is on, but there is no PropSwap module beside HubBuild: load art/world/gen/PropSwap.luau (Dev.MODULES)")
	return (require :: any)(module)
end

local function angleGap(a: number, b: number): number
	return math.abs((a - b + 540) % 360 - 180)
end

local band = Art.band

-- What each side of the pit's rim is used for: the elevator notch (north), a stairway, the end of a plot path,
-- a side beside the tower's legs, a diving board, or a stretch of low rail.
local function sideRoles(cfg: any, L: any): { [number]: string }
	local H, S = cfg.Hub, cfg.Surface
	local n = cfg.PIT_SIDES
	local step = 360 / n
	local reach = step / 2 + math.deg((S.plotPathWidth / 2) / cfg.PIT_RADIUS)
	local roles: { [number]: string } = {}
	for i = 0, n - 1 do
		local a = Kit.sideAngle(cfg, i)
		local role = "free"
		if i == 0 then
			role = "notch"
		elseif L.stairSides[i] then
			role = "stair"
		else
			for _, plot in L.plots do
				if angleGap(a, plot.angle) < reach - 0.01 then
					role = "path"
				end
			end
			if role == "free" and (i <= H.railSkipBesideTower or i >= n - H.railSkipBesideTower) then
				role = "tower"
			end
		end
		roles[i] = role
	end
	for _, want in H.boardAngles do
		local best: number?, bestGap: number? = nil, nil
		for i = 0, n - 1 do
			if roles[i] == "free" then
				local gap = angleGap(Kit.sideAngle(cfg, i), want)
				if gap <= step and (bestGap == nil or gap < bestGap) then
					best, bestGap = i, gap
				end
			end
		end
		if best then
			roles[best] = "board"
		end
	end
	for i = 0, n - 1 do
		if roles[i] == "free" then
			roles[i] = "rail"
		end
	end
	return roles
end
Hub.sideRoles = sideRoles

local function accentOf(cfg: any, index: number): Color3
	local list = cfg.Greybox.plotAccents
	return list[(index - 1) % #list + 1]
end

-- ---------------------------------------------------------------------------------------------------------- ground

local function ground(root: Instance, cfg: any, L: any)
	local H, C = cfg.Hub, cfg.Hub.colors
	local folder = Kit.folder(root, "Ground")
	local n = H.groundHalf / H.grassCell
	local grass = Art.greedy(n, function(i: number, j: number): boolean
		return Art.cellNear(i, j, H.grassCell) >= H.holeRadius
	end)
	Art.mosaic(cfg, folder, "Grass", grass, H.grassCell, 0, H.groundThickness, { color = C.grass, collide = true })
	local m = math.ceil(L.pathOuter / H.pathCell) + 1
	local path = Art.greedy(m, function(i: number, j: number): boolean
		local x, z = (i + 0.5) * H.pathCell, (j + 0.5) * H.pathCell
		local r = math.sqrt(x * x + z * z)
		return r >= L.pathInner and r < L.pathOuter
	end)
	Art.mosaic(cfg, folder, "RingPath", path, H.pathCell, H.pathLift, H.pathThickness, { color = C.sand, collide = true })
end

-- ---------------------------------------------------------------------------------------------------------- rim

local function rim(root: Instance, cfg: any, L: any, roles: { [number]: string }, kit: Instance)
	local H, S, C, Sh, HP = cfg.Hub, cfg.Surface, cfg.Hub.colors, cfg.Shared, cfg.HubParts
	local R = cfg.PIT_RADIUS
	local folder = Kit.folder(root, "PitRim")
	local top = H.rimRise
	local th = H.rimTopThickness
	local bodyTop = top - th
	local bottom = -cfg.SURFACE_THICKNESS
	local bodyH = bodyTop - bottom
	local half = Kit.halfSide(cfg, R)
	local notch = { { -Sh.notchWidth / 2, Sh.notchWidth / 2 } }
	local stairOuter = R + S.stairWidth
	local notchBack = R + Sh.notchDepth
	local blush = { color = C.pitWall or C.teaser, collide = true }
	local function only(role: string, value: any): (number) -> any
		return function(i: number): any
			return if roles[i] == role then value else "skip"
		end
	end
	local function plain(i: number): any
		return if roles[i] ~= "stair" and roles[i] ~= "notch" then "full" else "skip"
	end
	-- (the bands at a stairway are called "Well", not "Stair": the hub checks take every part with "Stair" in its
	-- name for a step)
	-- the walkway's top layer: a boardwalk of planks that run towards the pit, in two close wood tones
	local plankA = { color = C.plankA, collide = true }
	local plankB = { color = C.plankB, collide = true }
	band(folder, cfg, "RimTop", R, L.rimOuter, top, th, plankA, plain, H.rimPlanks, plankB)
	band(folder, cfg, "RimTopWellIn", R, stairOuter, top, th, plankA, only("stair", "corners"))
	band(folder, cfg, "RimTopWellOut", stairOuter, L.rimOuter, top, th, plankA, only("stair", "full"), H.rimPlanks, plankB)
	band(folder, cfg, "RimTopNotchIn", R, notchBack, top, th, plankA, only("notch", notch))
	band(folder, cfg, "RimTopNotchOut", notchBack, L.rimOuter, top, th, plankA, only("notch", "full"), H.rimPlanks, plankB)
	-- the pit wall under it, in dark earth (pitWall; the first biome's teaser colour before 2026-12-18), with our tile
	local u = Art.ringTileU(cfg, R)
	for _, e in band(folder, cfg, "RimWall", R, stairOuter, bodyTop, bodyH, blush, plain) do
		Art.tileWall(cfg, e.part, "Back", false, u, e.from + half)
	end
	band(folder, cfg, "RimWallWellIn", R, stairOuter, bodyTop, bodyH, blush, only("stair", "corners"))
	for _, e in band(folder, cfg, "RimWallWellOut", stairOuter, L.rimOuter, bodyTop, bodyH, blush, only("stair", "full")) do
		Art.tileWall(cfg, e.part, "Back", false, Art.ringTileU(cfg, stairOuter))
	end
	for _, e in band(folder, cfg, "RimWallNotchIn", R, notchBack, bodyTop, bodyH, blush, only("notch", notch)) do
		Art.tileWall(cfg, e.part, "Back", false, u, e.from + half)
		Art.tileWall(cfg, e.part, if e.from < 0 then "Right" else "Left", false) -- the notch's cheeks
	end
	for _, e in band(folder, cfg, "RimWallNotchBack", notchBack, stairOuter, bodyTop, bodyH, blush, only("notch", "full")) do
		Art.tileWall(cfg, e.part, "Back", false, u, e.from + half)
	end
	-- the raised, hazard-striped lip
	band(folder, cfg, "Lip", R, R + S.rimLipWidth, top + S.rimLipHeight, S.rimLipHeight, { color = C.hazard, collide = true }, function(i: number): any
		if roles[i] == "stair" then
			return "corners"
		elseif roles[i] == "notch" then
			return notch
		end
		return "full"
	end, H.lipStripes, { color = C.hazardDark, collide = true })
	-- stairways: one side each, down to the dig floor's start; a mirrored one goes down the other way
	local steps = math.ceil((cfg.DIG_START_DEPTH + top) / S.stairRiser - 1e-6)
	local riser = (cfg.DIG_START_DEPTH + top) / steps
	local run = half * 2 / steps
	for side in L.stairSides do
		local angle = Kit.sideAngle(cfg, side)
		local reversed = L.stairReversed ~= nil and L.stairReversed[side] == true
		for j = 1, steps do
			local y = top - j * riser
			local along = if reversed then half - (j - 0.5) * run else -half + (j - 0.5) * run
			Kit.box(folder, `Stair{side}_Step{j}`, Vector3.new(run, y - bottom, S.stairWidth), Kit.frame(cfg, angle, R + S.stairWidth / 2, (y + bottom) / 2, along),
				{ color = if j % 2 == 1 then C.plankA else C.plankB, collide = true }) -- the rim walk's planks (pale stone was the brightest thing in the pit)
		end
		-- two striped barriers along the stairway's open outer edge
		for _, sgn in { -1, 1 } do
			local m = Art.place(kit, "Barrier", Kit.frame(cfg, angle, stairOuter + H.barrierBehind, top, sgn * H.barrierApart), folder)
			m.Name = `Barrier{side}_{if sgn < 0 then "A" else "B"}`
		end
		-- a prop on the rim just past the stairway's low end (wheelbarrows of dirt: one of the hub's story moments)
		local prop = H.stairProps[side]
		if prop then
			local past = (360 / cfg.PIT_SIDES / 2 + H.stairPropPast) * (if reversed then -1 else 1)
			local cf = Kit.frame(cfg, angle + past, R + H.stairPropOut, top) * CFrame.Angles(0, math.rad(if reversed then H.stairPropYaw else -H.stairPropYaw), 0)
			Art.place(kit, prop, cf, folder).Name = `StairProp{side}`
		end
	end
	-- low rails with wide gaps, and diving boards
	for i = 0, cfg.PIT_SIDES - 1 do
		local angle = Kit.sideAngle(cfg, i)
		if roles[i] == "rail" then
			local m = Art.model(`Rail{i}`, "rim_rail")
			local out = R + H.railOut
			for _, sgn in { -1, 1 } do
				local post = Kit.box(m, "Post", H.railPost, Kit.frame(cfg, angle, out, top + H.railPost.Y / 2, sgn * (H.railBar.X - H.railPost.X) / 2), { color = C.cream, collide = true })
				post:SetAttribute("LF_Collide", true)
			end
			Kit.box(m, "Bar", H.railBar, Kit.frame(cfg, angle, out, top + H.railBarHeight + H.railBar.Y / 2), { color = C.towerRed, collide = true })
			Art.pivotBottom(m, Kit.frame(cfg, angle, out, top))
			m.Parent = folder
		elseif roles[i] == "board" then
			local m = Art.model(`DivingBoard{i}`, "diving_board")
			local plank, base, tip = H.boardPlank, H.boardBase, H.boardTip
			local baseOut = R + S.rimLipWidth + base.Z / 2
			Kit.box(m, "Base", base, Kit.frame(cfg, angle, baseOut, top + base.Y / 2), { color = C.metalDark, collide = true })
			local plankOut = R - H.boardOver + plank.Z / 2
			local y = top + S.rimLipHeight + (base.Y - S.rimLipHeight) + plank.Y / 2
			Kit.box(m, "Plank", plank, Kit.frame(cfg, angle, plankOut, y), { color = C.water, collide = true }) -- blue: a white plank blew out in the sun
			Kit.box(m, "Tip", tip, Kit.frame(cfg, angle, R - H.boardOver + tip.Z / 2, y), { color = C.hazard })
			Art.pivotBottom(m, Kit.frame(cfg, angle, baseOut, top))
			m:SetAttribute("LF_AllowBury", true) -- on purpose: the plank lies across the raised lip, which counts as ground
			m.Parent = folder
		end
	end
	-- masts at the end of each plot path, flying the plot's colour, on the side of the path away from the Dig Tower
	local masts = Kit.folder(folder, "Masts")
	for _, spot in L.plots do
		local accent = accentOf(cfg, spot.index)
		local out = L.rimInner + S.stairWidth + S.mastOut
		local sign = if spot.angle < 180 then 1 else -1
		local base = Kit.frame(cfg, spot.angle, out, top, sign * S.mastSide)
		local mt = HP.mastThickness
		Kit.box(masts, `Mast{spot.index}`, Vector3.new(mt, S.mastHeight, mt), base * CFrame.new(0, S.mastHeight / 2, 0), { color = C.cream, shadow = true, kit = "rim_mast" })
		local foot = Kit.box(masts, `MastFoot{spot.index}`, H.mastFoot, base * CFrame.new(0, H.mastFoot.Y / 2, 0), { color = C.stoneDark, kit = "rim_mast" })
		foot:SetAttribute("LF_AllowOverlap", true)
		local flag = Kit.box(masts, `MastFlag{spot.index}`, Vector3.new(S.mastFlag.X, S.mastFlag.Y, HP.mastFlagThickness), base * CFrame.new(sign * (S.mastFlag.X / 2 + mt / 2), S.mastHeight - S.mastFlag.Y / 2 - HP.mastFlagTopGap, 0), { color = accent, kit = "rim_mast" })
		flag:SetAttribute("LF_AllowFloat", true)
		flag:SetAttribute("Plot", spot.index)
	end
end

-- ---------------------------------------------------------------------------------------------------------- paths

local function paths(root: Instance, cfg: any, L: any, kit: Instance)
	local H, S, C = cfg.Hub, cfg.Surface, cfg.Hub.colors
	local folder = Kit.folder(root, "PlotPaths")
	local length = L.plotInner - L.rimOuter
	local mid = (L.plotInner + L.rimOuter) / 2
	local lipOuter = L.rimInner + S.rimLipWidth
	local pawRows = H.kit.Paw
	for _, spot in L.plots do
		local accent = accentOf(cfg, spot.index)
		local slab = Kit.box(folder, `Path{spot.index}`, Vector3.new(S.plotPathWidth, H.plotPathThickness, length), Kit.frame(cfg, spot.angle, mid, H.plotPathLift - H.plotPathThickness / 2, spot.lateral), { color = C.sand, collide = true })
		Art.tile(cfg, slab, "Top")
		-- the stripe in the plot's colour, gate to lip. One part carries the whole run for the path checks; on the
		-- raised rim a second, visible piece lies on top.
		local stripeY = H.plotPathLift + H.stripeLift + H.stripeThickness / 2
		local stripe = Kit.box(folder, `PathStripe{spot.index}`, Vector3.new(S.pathStripe, H.stripeThickness, L.plotInner - lipOuter), Kit.frame(cfg, spot.angle, (L.plotInner + lipOuter) / 2, stripeY, spot.lateral), { color = accent })
		stripe:SetAttribute("Plot", spot.index)
		local rimStripe = Kit.box(folder, `RimStripe{spot.index}`, Vector3.new(S.pathStripe, H.stripeThickness, L.rimOuter - lipOuter), Kit.frame(cfg, spot.angle, (L.rimOuter + lipOuter) / 2, H.rimRise + H.stripeLift + H.stripeThickness / 2, spot.lateral), { color = accent })
		rimStripe:SetAttribute("Plot", spot.index)
		-- muddy paw prints from the rim to the gate, left and right of the stripe in turn
		local paws = Art.model(`Paws{spot.index}`, "paw_prints")
		local count = math.floor((length - H.pawEvery) / H.pawEvery)
		for k = 1, count do
			local out = L.rimOuter + k * H.pawEvery
			local side = if k % 2 == 0 then H.pawSide else -H.pawSide
			local base = Kit.frame(cfg, spot.angle, out, H.plotPathLift, (spot.lateral or 0) + side)
			Art.blocks(cfg, paws, base, pawRows, C)
		end
		Art.pivotBottom(paws, Kit.frame(cfg, spot.angle, mid, H.plotPathLift, spot.lateral))
		paws.Parent = folder
	end
end

-- ---------------------------------------------------------------------------------------------------------- plots

-- The one plot everything is cloned from: its frame is the gate's middle on the ground, -Z towards the pit.
local function plotTemplate(cfg: any, kit: Instance): Model
	local S, HP, H, P, C = cfg.Surface, cfg.HubParts, cfg.Hub, cfg.Hub.plot, cfg.Hub.colors
	local w, d = cfg.PLOT_WIDTH, cfg.PLOT_DEPTH
	local m = Art.model("PlotTemplate", "plot")
	local accent = C.cream
	local function box(name: string, size: Vector3, x: number, y: number, z: number, look: any): Part
		return Kit.box(m, name, size, CFrame.new(x, y + size.Y / 2, z), look)
	end
	local function mark(part: BasePart, how: string)
		part:SetAttribute("Accent", how)
	end
	local g = P.grassThickness
	local grass = box("Grass", Vector3.new(w, g, d), 0, 0, d / 2, { color = C.plotGrass, collide = true })
	Art.tile(cfg, grass, "Top")
	-- the chunky fence: posts every few studs, two rails; then the gate arch in the plot's colour. With Config.Hub.props
	-- on, the Blender kit's fence and gate instead (PropSwap.fence), and the kit's own measures for what hangs on them
	local post, rail = P.fencePost, P.fenceRail
	local swap = propSwap(cfg)
	local postTop, gateShoulder = post.Y, Vector3.new(S.gateWidth / 2, P.gatePost.Y, 0) -- the bunting's two ends, on one side
	local signOut, signPostOut = HP.ownerSignOut, HP.ownerSignPostOut
	if swap then
		local Pr = H.props
		swap.fence(cfg, m)
		rail, postTop, gateShoulder = Pr.fence.rail, Pr.fence.post.Y, Pr.fence.gateShoulder
		signOut, signPostOut = Pr.ownerSignOut, Pr.ownerSignPostOut
	else
		local wood = { color = C.wood, collide = true, shadow = true }
		local dark = { color = C.woodDark, collide = true }
		local function posts(x0: number, z0: number, x1: number, z1: number, skipFirst: boolean?, skipLast: boolean?)
			local len = math.sqrt((x1 - x0) ^ 2 + (z1 - z0) ^ 2)
			local count = math.round(len / P.fencePostEvery)
			for k = (if skipFirst then 1 else 0), (if skipLast then count - 1 else count) do
				local f = k / count
				box("FencePost", post, x0 + (x1 - x0) * f, 0, z0 + (z1 - z0) * f, wood)
			end
		end
		local function rails(name: string, x0: number, z0: number, x1: number, z1: number)
			local alongX = math.abs(x1 - x0) > math.abs(z1 - z0)
			local len = if alongX then math.abs(x1 - x0) else math.abs(z1 - z0)
			for _, y in P.fenceRailHeights do
				box(name, if alongX then Vector3.new(len, rail, rail) else Vector3.new(rail, rail, len), (x0 + x1) / 2, y, (z0 + z1) / 2, dark)
			end
		end
		local gateEdge = S.gateWidth / 2 + P.gatePost.X / 2
		posts(-w / 2, d, w / 2, d)
		posts(-w / 2, 0, -w / 2, d, false, true)
		posts(w / 2, 0, w / 2, d, false, true)
		posts(-w / 2, 0, -gateEdge - (w / 2 - gateEdge) % P.fencePostEvery, 0, true, false)
		posts(w / 2, 0, gateEdge + (w / 2 - gateEdge) % P.fencePostEvery, 0, true, false)
		rails("FenceBack", -w / 2, d, w / 2, d)
		rails("FenceLeft", -w / 2, 0, -w / 2, d)
		rails("FenceRight", w / 2, 0, w / 2, d)
		rails("FenceFrontLeft", -w / 2, 0, -gateEdge, 0)
		rails("FenceFrontRight", gateEdge, 0, w / 2, 0)
		-- the gate arch in the plot's colour
		for _, sgn in { -1, 1 } do
			mark(box(if sgn < 0 then "GateTrimLeft" else "GateTrimRight", P.gatePost, sgn * S.gateWidth / 2, 0, 0, { color = accent, collide = true, shadow = true }), "plain")
		end
		mark(box("GateArch", Vector3.new(S.gateWidth + P.gatePost.X, P.gateBar, P.gateBar), 0, P.gatePost.Y, 0, { color = accent, shadow = true }), "plain")
	end
	-- the tall flag
	local poleX = S.gateWidth / 2 + HP.flagPoleSide
	local poleZ = P.poleBase.Z / 2 + rail / 2 -- just inside the fence, so the pole never stands in front of the owner sign
	box("FlagPoleBase", P.poleBase, poleX, 0, poleZ, { color = C.stoneDark })
	box("FlagPole", Vector3.new(HP.flagPoleThickness, S.flagPole, HP.flagPoleThickness), poleX, 0, poleZ, { color = C.cream, shadow = true })
	mark(box("Flag", Vector3.new(S.flagSize.X, S.flagSize.Y, HP.flagThickness), poleX + S.flagSize.X / 2 + HP.flagPoleThickness / 2, S.flagPole - S.flagSize.Y - HP.flagTopGap, poleZ, { color = accent }), "plain")
	-- claim pad and spawn pad, on the path in front of the gate
	local pathTop = H.plotPathLift
	box("ClaimPadBorder", Vector3.new(S.claimPadSize + P.padBorder * 2, HP.claimPadThickness / 2, S.claimPadSize + P.padBorder * 2), 0, pathTop, -S.claimPadOut, { color = C.hazardDark })
	box("ClaimPad", Vector3.new(S.claimPadSize, HP.claimPadThickness, S.claimPadSize), 0, pathTop, -S.claimPadOut, { color = C.padNeon, material = Enum.Material.Neon })
	mark(box("Spawn", HP.spawnPad, 0, pathTop, -S.spawnOut, { color = accent }), "plain")
	box("SpawnArrow", P.spawnInner, 0, pathTop + HP.spawnPad.Y, -S.spawnOut, { color = C.cream })
	-- the owner sign, framed in the plot's colour
	local sign = box("OwnerSign", HP.ownerSign, S.signSide, HP.ownerSignHeight - HP.ownerSign.Y / 2, -signOut, { color = C.cream })
	Art.sign(sign, "Front", "Unclaimed", { color = C.signText })
	local of = P.signFrame
	mark(box("OwnerSignFrame", Vector3.new(HP.ownerSign.X + of * 2, HP.ownerSign.Y + of * 2, HP.ownerSign.Z / 2), S.signSide, HP.ownerSignHeight - HP.ownerSign.Y / 2 - of, -signOut + HP.ownerSign.Z / 2, { color = accent }), "plain")
	box("OwnerSignPost", HP.ownerSignPost, S.signSide, 0, -signPostOut, { color = C.woodDark })
	-- our own display podium, left of the gate
	local podiumBase = CFrame.new(-S.podiumSide, 0, -S.podiumSize.Z / 2 - HP.podiumGap)
	for _, part in Art.blocks(cfg, m, podiumBase, P.podium, C, { accent = accent }) do
		part.Name = "Podium" .. part.Name
	end
	-- 12 animal spots on a grid, the middle kept clear
	for row = 1, S.animalRows do
		for col = 1, S.animalColumns do
			local x = (col - (S.animalColumns + 1) / 2) * S.animalSpacing.X
			local z = d / 2 + (row - (S.animalRows + 1) / 2) * S.animalSpacing.Y
			box(`AnimalSpot{(row - 1) * S.animalColumns + col}`, P.spotPad, x, g, z, { color = C.mown })
		end
	end
	-- light decor at the edges: a trough, hay, a small pond and a shade tree
	for _, name in { "trough", "hay", "pond" } do
		local item = P[name]
		local model = if swap then H.props.plot[name] else nil -- the kit's template for it, with the swap on
		if model then
			swap.set(cfg, m, model, CFrame.new(item.at + Vector3.new(0, g, 0)))
		else
			for _, part in Art.blocks(cfg, m, CFrame.new(item.at + Vector3.new(0, g, 0)), item.rows, C) do
				part.Name = string.upper(string.sub(name, 1, 1)) .. string.sub(name, 2) .. part.Name
			end
		end
	end
	local tree = Art.place(kit, P.tree, CFrame.new(P.treeAt + Vector3.new(0, g, 0)) * CFrame.Angles(0, math.rad(P.treeYaw), 0), m)
	tree.Name = "ShadeTree"
	-- the marked expansion footprints behind the paddock (one since the fence levels, 2026-12-18)
	for e = 1, cfg.PLOT_EXPANSIONS_MARKED or cfg.PLOT_EXPANSIONS do
		local z = d + (e - 0.5) * cfg.PLOT_EXPANSION_DEPTH
		local depth = cfg.PLOT_EXPANSION_DEPTH - HP.expansionGap
		-- the plate is the PlotExpansion marker and is not drawn: a tiled plate on the grass clashed with the ground's
		-- checker (CP2 review); the stakes and ropes mark the land
		box(`Expansion{e}`, Vector3.new(w, P.expansionPlate, depth), 0, 0, z, { color = C.mown, transparency = 1 })
		local stake = P.expansionStake
		for _, sx in { -1, 1 } do
			for _, sz in { -1, 1 } do
				box(`Expansion{e}Stake`, stake, sx * (w / 2 - stake.X / 2), 0, z + sz * (depth / 2 - stake.Z / 2), { color = C.woodLight })
			end
			box(`Expansion{e}Rope`, Vector3.new(P.expansionRope, P.expansionRope, depth - stake.Z), sx * (w / 2 - stake.X / 2), P.expansionRopeHeight, z, { color = C.hazard })
		end
		for _, sz in { -1, 1 } do
			box(`Expansion{e}Rope`, Vector3.new(w - stake.X, P.expansionRope, P.expansionRope), 0, P.expansionRopeHeight, z + sz * (depth / 2 - stake.Z / 2), { color = C.hazard })
		end
	end
	-- bunting along the front fence: it hangs between the corner posts and the gate, behind anyone looking at the pit,
	-- so it can never stand between a viewer and the biome map
	local pennants = { C.pennantA, C.pennantB, C.pennantC }
	for _, sgn in { -1, 1 } do
		local a = Vector3.new(sgn * w / 2, postTop, 0)
		local b = Vector3.new(sgn * gateShoulder.X, gateShoulder.Y, 0)
		Kit.box(m, "BuntingLine", Vector3.new(HP.buntingLine, HP.buntingLine, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), { color = C.rope })
		for f = 1, H.buntingPennants do
			local pos = a:Lerp(b, f / (H.buntingPennants + 1))
			Kit.box(m, "Pennant", HP.pennant, CFrame.new(pos + Vector3.new(0, -H.buntingDrop, 0)) * CFrame.Angles(0, 0, math.rad(HP.pennantTurn)), { color = pennants[(f - 1) % #pennants + 1] })
		end
	end
	Art.pivotBottom(m, CFrame.identity)
	m.Parent = kit
	return m
end

local PLOT_TAGS = { ClaimPad = "PlotClaimPad", OwnerSign = "PlotOwnerSign", PodiumTop = "PlotDisplay", Spawn = "PlotSpawn" }

local function plots(root: Instance, cfg: any, L: any, kit: Instance)
	local H = cfg.Hub
	local folder = Kit.folder(root, "Plots")
	local template = kit:FindFirstChild("PlotTemplate")
	assert(template and template:IsA("Model"), "the hub kit has no PlotTemplate: run Hub.kit first")
	local rel = template:GetPivot() -- the template was built with its gate frame at the identity
	for _, spot in L.plots do
		local accent = accentOf(cfg, spot.index)
		local m = template:Clone()
		m.Name = `Plot{spot.index}`
		m:SetAttribute("Accent", accent)
		m:SetAttribute("Plot", spot.index)
		for _, d in m:GetDescendants() do
			if d:IsA("BasePart") then
				local how = d:GetAttribute("Accent")
				if how == "plain" then
					d.Color = accent
				elseif how == "neon" then
					d.Color = Color3.new(accent.R * H.neonScale, accent.G * H.neonScale, accent.B * H.neonScale)
				end
				local tag = PLOT_TAGS[d.Name]
				if tag then
					Art.tag(d, tag)
					d:SetAttribute("Plot", spot.index)
				elseif string.match(d.Name, "^AnimalSpot%d+$") then
					Art.tag(d, "PlotAnimalSpot")
					d:SetAttribute("Plot", spot.index)
				elseif string.match(d.Name, "^Expansion%d+$") then
					Art.tag(d, "PlotExpansion")
					d:SetAttribute("Plot", spot.index)
				elseif d.Name == "Grass" then
					Art.tag(d, "LF_Ground")
				end
			end
		end
		m:PivotTo(spot.cframe * rel)
		m.Parent = folder
	end
end

-- ---------------------------------------------------------------------------------------------------------- stations

-- A floating icon: a coloured disc with a short word. CP1 sized it in pixels (fixed on screen); the real build sizes
-- it in studs (Hub.icon), so it shrinks with distance and a phone's sky is not crowded with them (CP2 review).
local function icon(part: BasePart, cfg: any, text: string, color: Color3, studsUp: number)
	local S, HP = cfg.Surface, cfg.HubParts
	local gui = Instance.new("BillboardGui")
	gui.Name = "Icon"
	local studs = cfg.Hub.icon.studs
	gui.Size = UDim2.new(studs * HP.iconAspect, 0, studs, 0)
	gui.StudsOffsetWorldSpace = Vector3.new(0, studsUp, 0)
	gui.MaxDistance = S.iconDistance
	gui.LightInfluence = 0
	gui.Adornee = part
	local disc = Instance.new("Frame")
	disc.Size = UDim2.fromScale(1, 1)
	disc.BackgroundColor3 = color
	disc.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(HP.iconCorner, 0)
	corner.Parent = disc
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.new(1, 1, 1)
	stroke.Thickness = HP.iconStroke
	stroke.Parent = disc
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(HP.iconTextSize.X, HP.iconTextSize.Y)
	label.Position = UDim2.fromScale(HP.iconTextPosition.X, HP.iconTextPosition.Y)
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = HP.iconTextStroke
	label.TextScaled = true
	label.Font = Enum.Font.GothamBlack
	label.Text = text
	label.Parent = disc
	gui.Parent = part
end

-- station()'s own part maker: a box on the slot, its bottom `y` above the grass (x along the stall, z towards the pit).
type BoxMaker = (name: string, size: Vector3, x: number, y: number, z: number, look: any) -> Part

-- The two prompt pads every stall has, on the ring-path side and the pit side (the scripting session's prompt zones).
local function promptPads(cfg: any, spot: any, slot: any, box: BoxMaker)
	local S, T = cfg.Surface, cfg.Hub.stall
	for side, z in { Path = -1, Pit = 1 } do
		local out = if side == "Pit" then T.promptOutPit else S.stationPromptOut
		local prompt = box(`PromptZone{side}`, T.promptPad, 0, T.promptLift, z * out, { color = T.promptColor })
		prompt:SetAttribute("Station", spot.index)
		prompt:SetAttribute("StationId", slot.id)
		prompt:SetAttribute("Side", side)
		prompt:SetAttribute("LF_AllowOverlap", true)
		Art.tag(prompt, "StationPrompt")
	end
end

-- The attendant's marker (invisible; the scripting session puts the stall's NPC there).
local function npcMarker(cfg: any, spot: any, slot: any, box: BoxMaker, x: number, y: number, z: number)
	local npc = box("NpcMarker", cfg.HubParts.npcMarker, x, y, z, { color = cfg.Hub.colors.hazard, transparency = 1 })
	npc:SetAttribute("Station", spot.index)
	npc:SetAttribute("StationId", slot.id)
	Art.tag(npc, "StationNPC")
end

-- Kit props round a stall's foot (Hub.stationFoot).
local function footProps(model: Model, cfg: any, cf: CFrame, kit: Instance, dressKey: string)
	local H = cfg.Hub
	for _, item in H.stationFoot[dressKey] or H.stationFoot.Default do
		local m = Art.place(kit, item[1], cf * CFrame.new(item[2], 0, item[3]) * CFrame.Angles(0, math.rad(item[4]), 0), model, item[5])
		m.Name = "Foot" .. item[1]
	end
end

-- Where the set-up stands are kept (Hub.stands.store: a service, then folder names), or nil while the stands are off.
-- Stops the build when they are on and the store is missing: a half-swapped hub must not be built quietly.
local function standStore(cfg: any): Instance?
	local St = cfg.Hub.stands
	if not (St and St.use) then
		return nil
	end
	local node: Instance? = game:GetService(St.store[1])
	for i = 2, #St.store do
		node = if node then node:FindFirstChild(St.store[i]) else nil
	end
	assert(node, `Hub.stands.use is on but there is no stand store at {table.concat(St.store, ".")}: make it with the kit's StandSetup.makeTemplates`)
	return node
end

-- A modelled stand in place of the generated stall (Hub.stands; art/world/kit IMPORT.md, "What the swap ... will
-- need"). The set-up model from the store stands on the slot's middle, nested in the station model: its pivot is the
-- middle of its footprint on the grass and its front faces the ring path, like cf, so it needs no turn (the geometry
-- stands the stand's lift above the pivot). The station keeps its two prompt pads. The attendant's marker stands on
-- the grass at the stand's Attendant socket (or the kind's npcAt), the boards get their words on invisible carriers,
-- and the floating icon hangs on an invisible anchor at the board's middle (or the kind's iconSocket), its centre
-- still Hub.icon.height above the grass.
local function standStall(model: Model, cfg: any, spot: any, slot: any, look: any, cf: CFrame, box: BoxMaker, kit: Instance, store: Instance, kind: any, dressKey: string)
	local H, C = cfg.Hub, cfg.Hub.colors
	local St = H.stands
	local stand = Art.place(store, kind.model, cf, model)
	model:SetAttribute("Stand", kind.model)
	local root = stand:FindFirstChild("Root")
	assert(root and root:IsA("BasePart"), `{kind.model} in {store:GetFullName()} has no Root part: make the store with StandSetup.makeTemplates`)
	-- a socket's frame in the world, from the Root's CFrame (the hub is built outside the DataModel)
	local function socket(name: string): CFrame?
		local a = root:FindFirstChild(name)
		return if a and a:IsA("Attachment") then root.CFrame * a.CFrame else nil
	end
	promptPads(cfg, spot, slot, box)
	local at: Vector3
	if kind.npcAt then
		at = Vector3.new(kind.npcAt[1], 0, kind.npcAt[2])
	else
		local attendant = socket("Attendant")
		assert(attendant, `{kind.model} has no Attendant socket: give Hub.stands.kinds.{dressKey} an npcAt`)
		at = cf:PointToObjectSpace(attendant.Position)
	end
	npcMarker(cfg, spot, slot, box, at.X, St.npcLift, at.Z)
	-- the words on the boards, on invisible carriers just off each board's face
	local style = { color = C.signText, pixels = stand:GetAttribute("SignPixels") }
	for _, b in St.boards do
		assert(b[4] == "Front" or b[4] == "Back", `Hub.stands.boards: a board's face is "Front" (toward the ring path) or "Back" (toward the pit), not {tostring(b[4])}`)
		local face = socket(b[2])
		if face then
			local size = stand:GetAttribute(b[3])
			assert(typeof(size) == "Vector3", `{kind.model} has a {b[2]} socket but no {b[3]} attribute: make the store with StandSetup.makeTemplates`)
			local d = St.textDepth
			local out = (if b[4] == "Front" then -1 else 1) * (St.textGap + d / 2)
			local carrier = Kit.box(model, b[1], Vector3.new(size.X, size.Z, d), face * CFrame.new(0, 0, out), { color = C.cream, transparency = 1 })
			Art.sign(carrier, b[4], slot[b[5]], style)
		end
	end
	-- the floating icon
	local anchorAt: Vector3
	if kind.iconSocket then
		local s = socket(kind.iconSocket)
		assert(s, `{kind.model} has no {kind.iconSocket} socket for its icon`)
		anchorAt = s.Position
	else
		local front, back = socket("SignFace"), socket("SignBack")
		assert(front and back, `{kind.model} has no SignFace and SignBack sockets: give Hub.stands.kinds.{dressKey} an iconSocket`)
		anchorAt = (front.Position + back.Position) / 2
	end
	local anchor = Kit.box(model, "IconAnchor", Vector3.one * St.iconAnchor, CFrame.new(anchorAt) * cf.Rotation, { color = C.cream, transparency = 1 })
	icon(anchor, cfg, slot.icon, look.color, H.icon.height - cf:PointToObjectSpace(anchorAt).Y)
	if St.footProps then
		footProps(model, cfg, cf, kit, dressKey)
	end
	if St.cleanup and St.cleanup.use then
		Hub.cleanStand(model, cfg, slot, kind, cf)
	end
end

-- True when Hub.stands.cleanup removes this station (its slot is left as grass).
local function removedStation(cfg: any, slot: any): boolean
	local Cl = cfg.Hub.stands and cfg.Hub.stands.cleanup
	return Cl ~= nil and Cl.use == true and Cl.remove[slot.id] == true
end
Hub.removedStation = removedStation

-- Task C, one kept stand (Config.Hub.stands.cleanup; Max via the master chat, 2026-12-19: "Yes, your picks"). Runs
-- on a stand just built by standStall and on a live hub's stand (Hub.cleanStations), so both give the same parts:
-- the ground pads go, the prompt point, the walls, the covers, the name board and the line are added, the back
-- texts are removed. A station already cleaned (attribute Cleaned) is left alone. cf is the station's frame (its
-- pivot: -Z faces the ring path).
function Hub.cleanStand(model: Model, cfg: any, slot: any, kind: any, cf: CFrame)
	local Cl = cfg.Hub.stands.cleanup
	local K = Cl.kinds[kind.model]
	if not K or model:GetAttribute("Cleaned") then
		return
	end
	local StandSign = require(script.Parent.StandSign) :: any
	local C = cfg.Hub.colors
	local stand = model:FindFirstChild(kind.model)
	assert(stand and stand:IsA("Model"), `{model.Name} has no {kind.model}`)
	local root = stand:FindFirstChild("Root")
	assert(root and root:IsA("BasePart"), `{model.Name}.{kind.model} has no Root part`)
	local function socket(name: string): CFrame
		local a = root:FindFirstChild(name)
		assert(a and a:IsA("Attachment"), `{kind.model} has no {name} socket`)
		return root.CFrame * a.CFrame
	end
	-- the two ground pads go
	for _, name in { "PromptZonePath", "PromptZonePit" } do
		local pad = model:FindFirstChild(name)
		if pad then
			pad:Destroy()
		end
	end
	-- the prompt point: hidden, not solid, at anchorUp above the grass, `out` in front of the socket
	if K.prompt then
		local at = cf:PointToObjectSpace(socket(K.prompt.socket).Position)
		local a = Kit.box(model, "PromptAnchor", Vector3.one * Cl.anchorSize, cf * CFrame.new(at.X, Cl.anchorUp, at.Z - K.prompt.out), { color = C.cream, transparency = 1 })
		a:SetAttribute("Station", model:GetAttribute("Station"))
		a:SetAttribute("StationId", slot.id)
		a:SetAttribute("Reach", Cl.reach)
		a:SetAttribute("LF_AllowOverlap", true)
		Art.tag(a, "StationPrompt")
		local point = Instance.new("Attachment")
		point.Name = "PromptPoint"
		point.Parent = a
	end
	-- unseen walls, in the stand with its own Collide_ boxes
	for _, w in K.walls or {} do
		local lo, hi = w[2], w[3]
		Kit.box(stand, w[1], hi - lo, cf * CFrame.new((lo + hi) / 2), { color = C.cream, transparency = 1, collide = true })
	end
	-- the back texts go; plain wood boards cover their white plates
	for _, name in K.cut or {} do
		local c = model:FindFirstChild(name)
		if c then
			c:Destroy()
		end
	end
	for _, c in K.covers or {} do
		Kit.box(model, c[1], Vector3.new(c[3].X, c[3].Y, Cl.coverDepth), socket(c[2]) * CFrame.new(0, 0, c[4]), { color = Cl.coverColor })
	end
	-- the name board towards the ring path
	if K.nameBoard then
		local nb = K.nameBoard
		local board = Kit.box(model, "NameBoard", nb.size, socket(nb.socket) * CFrame.new(0, nb.up, -nb.out), { color = Cl.coverColor })
		StandSign.sign(board, Enum.NormalId.Front, slot.title, nil, nil)
	end
	-- the one line on the front plate (its old words go)
	if K.line then
		local carrier = model:FindFirstChild(K.line)
		assert(carrier and carrier:IsA("BasePart"), `{model.Name} has no {K.line}`)
		for _, g in carrier:GetChildren() do
			if g:IsA("SurfaceGui") then
				g:Destroy()
			end
		end
		StandSign.sign(carrier, Enum.NormalId.Front, nil, slot.line, StandSign.ACCENT[(string.gsub(slot.id, "%d+$", ""))])
	end
	model:SetAttribute("Cleaned", true)
end

-- Task C on a live hub (the in-place run): removes the stations in Hub.stands.cleanup.remove and cleans every kept
-- stand, exactly as a rebuild would. Returns a line per change.
function Hub.cleanStations(stations: Instance, cfg: any): { string }
	local St = cfg.Hub.stands
	assert(St and St.use and St.cleanup and St.cleanup.use, "Hub.stands.cleanup is off")
	local byId = {}
	for _, s in cfg.Stations do
		byId[s.id] = s
	end
	local lines = {}
	for _, st in stations:GetChildren() do
		local id = st:GetAttribute("StationId")
		local slot = if type(id) == "string" then byId[id] else nil
		if st:IsA("Model") and slot then
			if removedStation(cfg, slot) then
				table.insert(lines, `removed {st.Name}`)
				st:Destroy()
			else
				local kind = St.kinds[(string.gsub(slot.id, "%d+$", ""))]
				if kind and not st:GetAttribute("Cleaned") then
					Hub.cleanStand(st, cfg, slot, kind, st:GetPivot())
					table.insert(lines, `cleaned {st.Name}`)
				end
			end
		end
	end
	table.sort(lines)
	return lines
end

-- One stall slot, after Max's concept pictures 13 and 14 (2026-11-30): four thick wooden posts, a lean-to awning
-- of five stripes in the group's colour and white with a valance at its low front edge, a counter with a cloth
-- towards the ring path and a plank counter towards the pit (stalls serve on both sides), a shelf between them,
-- vines on two posts, and the station's own things on the counters, the shelf and round its foot. The slot is
-- identical for every station; groups differ by stripe colour, things, sign and icon (the roof shapes of CP1 are
-- gone: Max chose one build for all 12). With the modelled stands on (`stands` is their store), a stall of a kind in
-- Hub.stands.kinds gets the stand instead (standStall).
local function station(parent: Instance, cfg: any, spot: any, kit: Instance, stands: Instance?)
	local S, HP, H, C, T = cfg.Surface, cfg.HubParts, cfg.Hub, cfg.Hub.colors, cfg.Hub.stall
	local size = S.stationSize
	local slot = spot.station or cfg.Stations[spot.index]
	local look = cfg.StationGroups[slot.group]
	local dressKey = (string.gsub(slot.id, "%d+$", ""))
	local unfinished = dressKey == "Spare"
	local model = Art.model(`Station{spot.index}_{slot.id}`, "stall")
	model:SetAttribute("Station", spot.index)
	model:SetAttribute("StationId", slot.id)
	model:SetAttribute("Group", slot.group)
	local cf: CFrame = spot.cframe -- -Z faces the ring path (the stall's front), +Z faces the pit
	local function box(name: string, sz: Vector3, x: number, y: number, z: number, lk: any): Part
		return Kit.box(model, name, sz, cf * CFrame.new(x, y + sz.Y / 2, z), lk)
	end
	local kind = if stands then H.stands.kinds[dressKey] else nil
	if kind then
		standStall(model, cfg, spot, slot, look, cf, box, kit, stands :: Instance, kind, dressKey)
		Art.pivotBottom(model, cf)
		model.Parent = parent
		return
	end
	local platform = box("Platform", Vector3.new(size.X, S.stallPlatform, size.Z), 0, 0, 0, { color = C.wood, collide = true })
	Art.tile(cfg, platform, "Top")
	-- four thick posts, the pit-side pair taller; a darker cap on each
	local px, pz = size.X / 2 - T.post / 2, size.Z / 2 - T.post / 2
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			local h = if sz < 0 then T.postFront else T.postBack
			box("Post", Vector3.new(T.post, h, T.post), sx * px, 0, sz * pz, { color = C.woodDark, collide = true, shadow = true })
			box("PostBand", Vector3.new(T.post + T.band, T.bandHeight, T.post + T.band), sx * px, h * T.bandAt, sz * pz, { color = C.wood })
			box("PostCap", T.postCap, sx * px, h, sz * pz, { color = C.trunkB })
		end
	end
	-- beams under the awning, front and back
	box("BeamFront", Vector3.new(size.X, T.beam, T.beam), 0, T.postFront - T.beam, -pz, { color = C.wood, shadow = true })
	box("BeamBack", Vector3.new(size.X, T.beam, T.beam), 0, T.postBack - T.beam, pz, { color = C.wood, shadow = true })
	-- the lean-to awning: stripes in the group's colour and white, low towards the ring path
	local A = T.awning
	local rise = T.postBack - T.postFront
	local slope = math.atan2(rise, pz * 2)
	local z0, z1 = -pz - A.overFront, pz + A.overBack
	local zMid = (z0 + z1) / 2
	local yMid = T.postFront + (zMid + pz) * rise / (pz * 2) + A.thickness / 2 + T.postCap.Y
	local length = (z1 - z0) / math.cos(slope)
	local width = (size.X + A.overSide * 2) / A.stripes
	local laid = if unfinished then A.unfinished else A.stripes
	for i = 1, laid do
		local x = (i - (A.stripes + 1) / 2) * width
		local color = if i % 2 == 1 then look.color else look.second
		Kit.box(model, "Awning", Vector3.new(width, A.thickness, length), cf * CFrame.new(x, yMid, zMid) * CFrame.Angles(-slope, 0, 0), { color = color, shadow = true })
		local eave = T.postFront + (z0 + pz) * rise / (pz * 2) + T.postCap.Y
		box("Valance", Vector3.new(width, T.valance.Y, T.valance.Z), x, eave - T.valance.Y, z0 + T.valance.Z / 2, { color = color })
	end
	-- the counter towards the ring path, with a cloth in the group's colour and a stepped, pointed hem
	local counter = T.counter
	local cz = -(size.Z / 2 - T.post - counter.Z / 2)
	box("CounterPath", counter, 0, S.stallPlatform, cz, { color = C.woodDark, collide = true })
	local top = S.stallPlatform + counter.Y
	if not unfinished then
		box("Cloth", Vector3.new(counter.X + T.clothOver * 2, T.cloth, counter.Z + T.clothOver * 2), 0, top, cz, { color = look.color })
		local y = top
		for _, d in T.drape do
			y -= d[2]
			box("ClothHem", Vector3.new(d[1], d[2], T.clothOver), 0, y, cz - counter.Z / 2 - T.clothOver / 2, { color = look.color })
		end
	end
	-- the plank counter towards the pit, and a shelf between the two
	local back = T.backCounter
	local bz = size.Z / 2 - T.post - back.Z / 2
	box("CounterPit", back, 0, S.stallPlatform, bz, { color = C.wood, collide = true })
	box("CounterPitTop", Vector3.new(back.X + T.clothOver * 2, T.cloth, back.Z + T.clothOver * 2), 0, S.stallPlatform + back.Y, bz, { color = C.woodLight })
	for _, sx in { -1, 1 } do
		box("ShelfPost", Vector3.new(T.shelfPost, T.shelfHeight - S.stallPlatform, T.shelfPost), sx * (T.shelf.X / 2 - T.shelfPost / 2), S.stallPlatform, 0, { color = C.woodDark })
	end
	box("Shelf", T.shelf, 0, T.shelfHeight, 0, { color = C.wood })
	-- prompt pads on both sides and the attendant's marker
	promptPads(cfg, spot, slot, box)
	npcMarker(cfg, spot, slot, box, 0, S.stallPlatform, (cz + bz) / 2 - T.shelf.Z)
	-- the sign stands above the awning's high edge on two posts, text on both faces; the icon floats above it
	local signBottom = T.postBack + T.postCap.Y + A.thickness + T.signRise
	for _, sx in { -1, 1 } do
		box("SignPost", Vector3.new(T.signPost, signBottom - T.postBack + T.signPost, T.signPost), sx * px, T.postBack, pz, { color = C.woodDark })
	end
	local sign = box("Sign", Vector3.new(size.X, S.stationSignHeight, HP.stationSignDepth), 0, signBottom, pz, { color = C.cream, shadow = true })
	local f = T.signFrame
	box("SignFrame", Vector3.new(size.X + f * 2, S.stationSignHeight + f * 2, T.signFrameDepth), 0, signBottom - f, pz, { color = look.color })
	Art.sign(sign, "Front", slot.label, { color = C.signText })
	Art.sign(sign, "Back", slot.label, { color = C.signText })
	icon(sign, cfg, slot.icon, look.color, H.icon.height - (signBottom + S.stationSignHeight / 2))
	-- vines up two posts
	local V = T.vine
	for _, corner in { { -1, -1 }, { 1, 1 } } do
		local h = if corner[2] < 0 then T.postFront else T.postBack
		local vx, vz = corner[1] * (px + T.post / 2 + V.strip / 2), corner[2] * pz
		box("Vine", Vector3.new(V.strip, h * V.reach, V.strip * 2), vx, 0, vz, { color = C.leafC })
		local y = V.every
		local n = 0
		while y < h * V.reach do
			n += 1
			box("VineLeaf", V.leaf, vx + corner[1] * V.leaf.X / 4, y, vz + (if n % 2 == 0 then 1 else -1) * V.leaf.Z, { color = if n % 2 == 0 then C.leafA else C.leafB })
			y += V.every
		end
	end
	-- the station's own things: on the counters, on the shelf and round its foot
	local opts = { accent = look.color, second = look.second }
	Art.blocks(cfg, model, cf, H.stationDress[dressKey] or {}, C, opts)
	footProps(model, cfg, cf, kit, dressKey)
	if unfinished then
		-- the half-built stall: scaffolding on both sides (one of the hub's story moments)
		local sc = H.scaffold
		for _, sx in { -1, 1 } do
			local x = sx * (size.X / 2 - sc.out)
			for _, sz in { -1, 1 } do
				box("ScaffoldPole", sc.pole, x, S.stallPlatform, sz * (size.Z / 2 - T.post * 2), { color = C.metal })
			end
			for _, y in sc.boardHeights do
				box("ScaffoldBoard", Vector3.new(sc.board.Z, sc.board.Y, size.Z - T.post * 4), x, y, 0, { color = C.woodLight })
			end
		end
	end
	Art.pivotBottom(model, cf)
	model.Parent = parent
end

-- ---------------------------------------------------------------------------------------------------------- tower

local function tower(root: Instance, cfg: any, L: any)
	local S, HP, H, C, T, Sh = cfg.Surface, cfg.HubParts, cfg.Hub, cfg.Hub.colors, cfg.Hub.tower, cfg.Shared
	local R = cfg.PIT_RADIUS
	if not T.use then
		-- no tower (Max, 2026-12-19): the parked cage's floor stays over the notch as a walkable plate in PitRim, with
		-- the same size, place, colour, attribute and tags as the cage floor below
		local cage = T.cage
		local cageOut = R + (Sh.notchDepth - cage.Z) / 2 + cage.Z / 2
		local cageBase = Kit.frame(cfg, 0, cageOut, H.rimRise)
		local plate = Kit.box(root:FindFirstChild("PitRim"), "LiftPlate", Vector3.new(cage.X, T.cageFloor, cage.Z), cageBase * CFrame.new(0, -T.cageFloor / 2, 0), { color = C.metalDark, collide = true })
		plate:SetAttribute("Biome", 0)
		Art.tag(plate, "ElevatorStop")
		Art.tag(plate, "BiomeLanding")
		return
	end
	local model = Art.model("DigTower", "dig_tower")
	local inner, outer = R + S.rimLipWidth + S.towerLeg / 2, R + S.rimLipWidth + S.towerDepth - S.towerLeg / 2
	local mid = (inner + outer) / 2
	local legX = (S.towerWidth - S.towerLeg) / 2
	local red = { color = C.towerRed, collide = true, shadow = true }
	local trim = { color = C.towerRedDark, shadow = true }
	for _, out in { inner, outer } do
		local y0 = if out < L.rimOuter then H.rimRise else 0
		for _, side in { -1, 1 } do
			Kit.box(model, "Leg", Vector3.new(S.towerLeg, S.towerHeight - y0, S.towerLeg), Kit.frame(cfg, 0, out, (S.towerHeight + y0) / 2, side * legX), red)
			-- two striped bands near the foot of every leg
			for n, y in T.hazardBands do
				local w = S.towerLeg + T.hazardProud * 2
				Kit.box(model, "LegBand", Vector3.new(w, T.hazardBand, w), Kit.frame(cfg, 0, out, y0 + y + T.hazardBand / 2, side * legX), { color = if n % 2 == 1 then C.hazard else C.hazardDark })
			end
		end
	end
	-- ties between the legs, clear of the map (30 to 90)
	local tie = S.towerBraceSize
	for k, y in S.towerBraces do
		Kit.box(model, "Brace" .. k, Vector3.new(S.towerWidth, tie, tie), Kit.frame(cfg, 0, inner, y), trim)
		Kit.box(model, "BraceBack" .. k, Vector3.new(S.towerWidth, tie, tie), Kit.frame(cfg, 0, outer, y), trim)
		for _, side in { -1, 1 } do
			Kit.box(model, "BraceSide" .. k, Vector3.new(tie, tie, outer - inner), Kit.frame(cfg, 0, mid, y, side * legX), trim)
		end
	end
	-- the head, with a trim band and a lamp under each corner
	local over = S.towerHeadOverhang
	local headW, headD = S.towerWidth + 2 * over, S.towerDepth + 2 * over
	Kit.box(model, "Head", Vector3.new(headW, S.towerHeadHeight, headD), Kit.frame(cfg, 0, mid, S.towerHeight + S.towerHeadHeight / 2), { color = C.towerRed, shadow = true })
	Kit.box(model, "HeadTrim", Vector3.new(headW + T.headTrimOver * 2, T.headTrim, headD + T.headTrimOver * 2), Kit.frame(cfg, 0, mid, S.towerHeight + S.towerHeadHeight - T.headTrim / 2), { color = C.cream })
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			Kit.box(model, "HeadLamp", Vector3.new(T.lamp, T.lamp, T.lamp), Kit.frame(cfg, 0, mid + sz * (headD / 2 - T.lamp), S.towerHeight - T.lamp / 2, sx * (headW / 2 - T.lamp)), { color = C.lampGlow, material = Enum.Material.Neon })
		end
	end
	-- the winch wheel faces the pit: a blocky ring with spokes, on two posts
	local wheel = S.towerWheel
	local wy = S.towerHeight + S.towerWheelRise
	local wOut = inner + S.towerWheelOut
	local r, rim = wheel.X / 2, T.wheelRim
	local centre = Kit.frame(cfg, 0, wOut, wy)
	local yellow = { color = C.hazard, shadow = true }
	local span = r * 2 - rim * 2 - T.wheelCorner
	for _, s in { -1, 1 } do
		Kit.box(model, "WheelRim", Vector3.new(span, rim, wheel.Y), centre * CFrame.new(0, s * (r - rim / 2), 0), yellow)
		Kit.box(model, "WheelRim", Vector3.new(rim, span, wheel.Y), centre * CFrame.new(s * (r - rim / 2), 0, 0), yellow)
		for _, s2 in { -1, 1 } do
			Kit.box(model, "WheelRim", Vector3.new(T.wheelCorner, T.wheelCorner, wheel.Y), centre * CFrame.new(s * (r - rim - T.wheelCorner / 2 + T.wheelCornerOut), s2 * (r - rim - T.wheelCorner / 2 + T.wheelCornerOut), 0), yellow)
		end
	end
	Kit.box(model, "WheelSpoke", Vector3.new(r * 2 - rim * 2, T.wheelSpoke, T.spokeDepth), centre, { color = C.cream })
	Kit.box(model, "WheelSpoke", Vector3.new(T.wheelSpoke, r * 2 - rim * 2, T.spokeDepth), centre, { color = C.cream })
	Kit.box(model, "WheelHub", S.towerHub, centre, { color = C.towerRedDark })
	local headTop = S.towerHeight + S.towerHeadHeight
	for _, s in { -1, 1 } do
		Kit.box(model, "WheelPost", Vector3.new(tie, wy - headTop, tie), Kit.frame(cfg, 0, wOut + s * (wheel.Y / 2 + tie), (wy + headTop) / 2), trim)
	end
	Kit.box(model, "WheelAxle", Vector3.new(tie, tie, T.axle), centre, trim)
	local beacon = S.towerBeacon
	Kit.box(model, "Beacon", Vector3.new(beacon, beacon, beacon), Kit.frame(cfg, 0, mid + T.beaconBack, headTop + beacon / 2), { color = C.padNeon, material = Enum.Material.Neon })
	-- a ladder up the north-east leg
	local rung = T.rungs
	for y = rung.from, rung.to, rung.every do
		Kit.box(model, "Rung", rung.size, Kit.frame(cfg, 0, outer + S.towerLeg / 2 + rung.size.Z / 2, y, legX), { color = C.cream })
	end
	-- the parked elevator cage in the notch between the inner legs, hung on two cables from the head
	local cage = T.cage
	local cageOut = R + (Sh.notchDepth - cage.Z) / 2 + cage.Z / 2
	local cageBase = Kit.frame(cfg, 0, cageOut, H.rimRise)
	local floor = Kit.box(model, "CageFloor", Vector3.new(cage.X, T.cageFloor, cage.Z), cageBase * CFrame.new(0, -T.cageFloor / 2, 0), { color = C.metalDark, collide = true })
	floor:SetAttribute("Biome", 0)
	Art.tag(floor, "ElevatorStop")
	Art.tag(floor, "BiomeLanding")
	Kit.box(model, "CageRoof", Vector3.new(cage.X, T.cageRoof, cage.Z), cageBase * CFrame.new(0, cage.Y - T.cageRoof / 2, 0), { color = C.hazard })
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			Kit.box(model, "CagePost", Vector3.new(T.cagePost, cage.Y - T.cageRoof, T.cagePost), cageBase * CFrame.new(sx * (cage.X / 2 - T.cagePost / 2), (cage.Y - T.cageRoof) / 2, sz * (cage.Z / 2 - T.cagePost / 2)), { color = C.metal })
		end
		Kit.box(model, "Cable", Vector3.new(T.cable, S.towerHeight - cage.Y - H.rimRise, T.cable), Kit.frame(cfg, 0, cageOut, (S.towerHeight + cage.Y + H.rimRise) / 2, sx * cage.X / 4), { color = C.cable })
	end
	-- the biome map: every band is a core slab (front and back faces, as wide as the gap between the legs) and two
	-- wings (the side faces); every face stands a little in front of the legs (measured at CP1: the legs hid letters)
	local gapX, gapZ = S.towerWidth - 2 * S.towerLeg, S.towerDepth - 2 * S.towerLeg
	local proud = S.towerSignProud
	local wingW = (S.towerWidth + 2 * proud - gapX) / 2
	local signH, header = S.towerSignHeight, S.towerSignHeader
	local signCentre = Kit.frame(cfg, 0, mid, S.towerSignBase + signH / 2)
	local function row(name: string, height: number, y: number, color: Color3, text: string, biome: number?)
		local core = Kit.box(model, name, Vector3.new(gapX, height, S.towerDepth + 2 * proud), signCentre * CFrame.new(0, y, 0), { color = color, query = true, shadow = true })
		local faces: { any } = { { core, "Front" }, { core, "Back" } }
		for _, side in { -1, 1 } do
			local wing = Kit.box(model, name .. (if side < 0 then "_L" else "_R"), Vector3.new(wingW, height, gapZ), signCentre * CFrame.new(side * (gapX + wingW) / 2, y, 0), { color = color, query = true })
			table.insert(faces, { wing, if side < 0 then "Left" else "Right" })
		end
		for _, f in faces do
			local part: BasePart = f[1]
			part:SetAttribute("Element", "towersign")
			if biome then
				part:SetAttribute("Biome", biome)
				Art.tag(part, "BiomeMapRow")
			end
			-- one big word per row (CP2 review); dark text on light rows, white text with a dark stroke on dark ones (white
			-- on the light rows turned to mush at a distance, measured on the capture after the review)
			local light = (color.R * 0.3 + color.G * 0.59 + color.B * 0.11) > HP.mapTextDarkAbove
			Art.sign(part, f[2], text, { color = if light then HP.signDarkText else H.mapText, stroke = if light then nil else H.mapStroke, name = "Sign_" .. f[2] })
		end
	end
	row("BiomeMapSign", header, signH / 2 - header / 2, C.cream, "BIOME MAP")
	local rows = H.mapRows
	local bandH = (signH - header) / #rows
	for i, r in rows do
		local known = r.discovered == true or H.mapShowAll
		row(`MapBand{i}`, bandH, signH / 2 - header - (i - 0.5) * bandH, r.color, if known then r.short else H.mapUnknown, i)
	end
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and d:GetAttribute("Biome") ~= nil and d:GetAttribute("Element") == "towersign" then
			local i = d:GetAttribute("Biome") :: number
			d:SetAttribute("BiomeName", rows[i].name)
			d:SetAttribute("Discovered", rows[i].discovered == true)
		end
	end
	Art.pivotBottom(model, Kit.frame(cfg, 0, mid, 0))
	model.Parent = root
end

-- ---------------------------------------------------------------------------------------------------------- boundary

local function boundary(root: Instance, cfg: any, L: any, kit: Instance, rng: Random)
	local H, S, C = cfg.Hub, cfg.Surface, cfg.Hub.colors
	local folder = Kit.folder(root, "Boundary")
	local top = S.boundaryHeight
	-- the low checkered cliff
	local uCliff = Art.ringTileU(cfg, L.boundary)
	for _, p in Kit.ringWall(folder, cfg, "Cliff", L.boundary, top, top, S.boundaryThickness, { color = C.cliff, collide = true }) do
		Art.tileWall(cfg, p, "Back", false, uCliff)
	end
	-- its grass cap, a little over the face, with an uneven lip
	local capFolder = Kit.folder(folder, "Cap")
	local capInner = L.boundary - H.capOverhang
	Kit.ringSolid(capFolder, cfg, "Cap", capInner, L.boundary + S.boundaryThickness, top + H.capThickness, H.capThickness, { color = C.cap, query = true })
	local uCap = Art.ringTileU(cfg, capInner)
	for _, p in capFolder:GetChildren() do
		if p:IsA("Part") then
			Art.tileWall(cfg, p, "Back", false, uCap)
		end
	end
	local half = Kit.halfSide(cfg, L.boundary)
	local n = 0
	for i = 0, cfg.PIT_SIDES - 1 do
		local angle = Kit.sideAngle(cfg, i)
		for k = 1, H.lipPerSide do
			n += 1
			local shape = H.lipBlocks[(n - 1) % #H.lipBlocks + 1]
			local slot = half * 2 / H.lipPerSide
			local lateral = -half + (k - 0.5) * slot + rng:NextNumber(-1, 1) * (slot - shape[1]) / 2
			Kit.box(capFolder, `LipDrop{i}_{k}`, Vector3.new(shape[1], shape[2], H.lipProud), Kit.frame(cfg, angle, L.boundary - H.lipProud / 2, top - shape[2] / 2, lateral), { color = C.cap })
		end
	end
	-- the invisible wall above the cliff face
	local wall = Kit.folder(folder, "InvisibleWall")
	wall:SetAttribute("Note", "Keeps players inside the hub. Its own collision group is the scripting session's choice.")
	Kit.ringWall(wall, cfg, "Wall", L.boundary - H.wallThickness / 8, H.wallHeight, H.wallHeight, H.wallThickness, { color = C.cream, transparency = 1, collide = true })
	-- the land behind the cliff: a plateau at the cap's height, cut round the hub like the grass round the pit
	local plateau = Kit.folder(folder, "Plateau")
	local pn = H.plateauHalf / H.plateauCell
	local rects = Art.greedy(pn, function(i: number, j: number): boolean
		return Art.cellNear(i, j, H.plateauCell) >= H.plateauInner
	end)
	Art.mosaic(cfg, plateau, "Plateau", rects, H.plateauCell, top + H.capThickness - H.plateauDrop, H.plateauThickness, { color = C.grass, query = true })
	-- stepped hills on it
	local hills = Kit.folder(folder, "Hills")
	local hc = H.hills
	local tones = { C.hill1, C.hill2, C.hill3 }
	local plateauTop = top + H.capThickness - H.plateauDrop
	for k = 1, hc.count do
		local angle = (k - 0.5) * 360 / hc.count + rng:NextNumber(-hc.jitter, hc.jitter)
		local radius = rng:NextNumber(hc.radius[1], hc.radius[2])
		local width = rng:NextNumber(hc.width[1], hc.width[2])
		local height = rng:NextNumber(hc.height[1], hc.height[2])
		local m = Art.model(`Hill{k}`, "hill")
		local base = Kit.frame(cfg, angle, radius, plateauTop)
		local y, w = 0, width
		for s = 1, hc.steps do
			local h = height / hc.steps
			Kit.box(m, "Step" .. s, Vector3.new(w, h, w * hc.depthShare), base * CFrame.new(0, y + h / 2, 0), { color = tones[math.min(s, #tones)] })
			y += h
			w *= hc.shrink
		end
		Art.pivotBottom(m, base)
		m.Parent = hills
	end
	-- trees on the cap
	local trees = Kit.folder(folder, "CapTrees")
	local kinds = { "TreeM", "TreeL", "TreeS" }
	local count = math.floor(360 / H.capTreeEvery)
	for k = 1, count do
		local angle = (k - 0.5) * H.capTreeEvery + rng:NextNumber(-1, 1) * H.capTreeJitter.X
		local cf = Kit.frame(cfg, angle, H.capTreeRing + rng:NextNumber(-1, 1) * H.capTreeJitter.Y, top + H.capThickness) * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0)
		Art.place(kit, kinds[(k - 1) % #kinds + 1], cf, trees, rng:NextNumber(H.scale.tree[1], H.scale.tree[2]))
	end
end

-- ---------------------------------------------------------------------------------------------------------- decor

local function cluster(cfg: any, kit: Instance, parent: Instance, list: { any }, angle: number, radius: number)
	for _, item in list do
		local name: string, lateral: number, outward: number, yaw: number, scale: number = item[1], item[2], item[3], item[4], item[5]
		local cf = Kit.frame(cfg, angle, radius + outward, 0, lateral) * CFrame.Angles(0, math.rad(yaw), 0)
		Art.place(kit, name, cf, parent, scale)
	end
end

local function decor(root: Instance, cfg: any, L: any, kit: Instance, rng: Random)
	local H = cfg.Hub
	local folder = Kit.folder(root, "Decor")
	-- the lawns between neighbouring plots: one story group near the ring path, one further back
	local lawns = Kit.folder(folder, "Lawns")
	local sector = 360 / cfg.PLOT_COUNT
	if cfg.PIT_SHAPE ~= "square" then
		for k = 1, cfg.PLOT_COUNT - 1 do
			cluster(cfg, kit, lawns, H.clusters.LawnFront, k * sector, H.lawnRadii[1])
			cluster(cfg, kit, lawns, H.clusters.LawnBack, k * sector, H.lawnRadii[2])
		end
		-- the park behind the Dig Tower
		cluster(cfg, kit, Kit.folder(folder, "NorthPark"), H.clusters.North, 0, H.northAnchor)
		-- where the Dig Tower stood, with the tower off (Max, 2026-12-19)
		if not H.tower.use then
			cluster(cfg, kit, Kit.folder(folder, "TowerPark"), H.towerSpot, 0, H.towerSpotAnchor)
		end
	end
	-- trees on the park ring between the expansions and the boundary cliff
	local park = Kit.folder(folder, "ParkRing")
	local kinds = { "TreeL", "TreeM", "TreeM", "TreeS" }
	local extras = { "Bush", "BushWide", "FlowersA", "FlowersB", "Rock" }
	local count = math.floor(360 / H.parkEvery)
	for k = 1, count do
		local angle = (k - 0.5) * H.parkEvery + rng:NextNumber(-1, 1) * H.parkJitter.X
		local radius = H.parkRing + rng:NextNumber(-1, 1) * H.parkJitter.Y
		local yaw = rng:NextNumber(0, math.pi * 2)
		Art.place(kit, kinds[rng:NextInteger(1, #kinds)], Kit.frame(cfg, angle, radius, 0) * CFrame.Angles(0, yaw, 0), park, rng:NextNumber(H.scale.tree[1], H.scale.tree[2]))
		if k % 2 == 0 then
			local extra = extras[rng:NextInteger(1, #extras)]
			local e = H.parkExtra
			Art.place(kit, extra, Kit.frame(cfg, angle + rng:NextNumber(e.ahead[1], e.ahead[2]), radius - rng:NextNumber(e.inward[1], e.inward[2]), 0) * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0), park, rng:NextNumber(H.scale.extra[1], H.scale.extra[2]))
		end
	end
	-- lamp posts in front of every plot, either side of its gate
	local lamps = Kit.folder(folder, "Lamps")
	for _, spot in L.plots do
		for _, sgn in { -1, 1 } do
			Art.place(kit, "Lamp", Kit.frame(cfg, spot.angle, H.lampRing, 0, (spot.lateral or 0) + sgn * H.lampSide), lamps)
		end
	end
	-- blocky clouds in the sky, clear of the pit and of every view of the biome map
	local clouds = Kit.folder(folder, "Clouds")
	local shapes = { "CloudA", "CloudB", "CloudC" }
	for k = 1, H.cloudCount do
		local angle = (k - 0.5) * 360 / H.cloudCount + rng:NextNumber(-H.cloudJitter, H.cloudJitter)
		local radius = rng:NextNumber(H.cloudRadius[1], H.cloudRadius[2])
		local height = rng:NextNumber(H.cloudHeight[1], H.cloudHeight[2])
		local cf = CFrame.new(Kit.at(cfg, angle, radius, height)) * CFrame.Angles(0, math.rad(90 * rng:NextInteger(0, 3)), 0)
		local m = Art.place(kit, shapes[(k - 1) % #shapes + 1], cf, clouds, rng:NextNumber(H.scale.cloud[1], H.scale.cloud[2]))
		m:SetAttribute("LF_AllowFloat", true)
	end
end

-- ---------------------------------------------------------------------------------------------------------- build

-- The hub's prop kit (ReplicatedStorage.WorldKit.Surface), the plot template included.
function Hub.kit(cfg: any): Folder
	local kit = Art.buildKit(cfg, "Surface", cfg.Hub.kit, cfg.Hub.colors)
	local swap = propSwap(cfg)
	if swap then
		swap.kit(cfg, kit) -- the Blender kit's models in place of the block-built ones (Config.Hub.props.kit)
	end
	plotTemplate(cfg, kit)
	return kit
end

-- A copy of `cfg` with the modelled stands switched on or off, for a throwaway hub copy; the shared config is not
-- touched (Config.with copies only the top level, so setting cfg.Hub.stands.use on a copy would change everyone's).
function Hub.withStands(cfg: any, use: boolean): any
	local copy = table.clone(cfg)
	copy.Hub = table.clone(cfg.Hub)
	copy.Hub.stands = table.clone(cfg.Hub.stands)
	copy.Hub.stands.use = use
	return copy
end

-- The same for the Blender prop kit (Config.Hub.props): a copy of `cfg` with the swap on or off.
function Hub.withProps(cfg: any, use: boolean): any
	local copy = table.clone(cfg)
	copy.Hub = table.clone(cfg.Hub)
	copy.Hub.props = table.clone(cfg.Hub.props)
	copy.Hub.props.use = use
	return copy
end

-- Builds the whole hub into a new folder and returns it (deploy it with Art.deploy). The kit must exist, and with
-- Config.Hub.stands.use on, so must the stand store.
function Hub.build(cfg: any, kit: Instance): Folder
	local swap = propSwap(cfg)
	if swap then
		cfg = swap.config(cfg) -- from here on the hub is built from the swap's own placement numbers (Config.Hub.props.hub)
	end
	local L = Layout.surface(cfg)
	local roles = sideRoles(cfg, L)
	local rng = Random.new(cfg.Hub.seed)
	local stands = standStore(cfg)
	local root = Kit.folder(nil, "Surface")
	root:SetAttribute("PitRadius", cfg.PIT_RADIUS)
	root:SetAttribute("PlotCount", cfg.PLOT_COUNT)
	root:SetAttribute("Origin", cfg.ORIGIN)
	ground(root, cfg, L)
	rim(root, cfg, L, roles, kit)
	paths(root, cfg, L, kit)
	plots(root, cfg, L, kit)
	-- fence levels (2026-12-18): today's fence and its bunting tagged PlotFence, so game code can hide them under a level
	require(script.Parent.PlotFences).tagTemplate(root)
	local stations = Kit.folder(root, "Stations")
	for _, spot in L.stations do
		if not removedStation(cfg, spot.station or cfg.Stations[spot.index]) then
			station(stations, cfg, spot, kit, stands)
		end
	end
	tower(root, cfg, L)
	boundary(root, cfg, L, kit, rng)
	decor(root, cfg, L, kit, rng)
	-- walkable ground, for the toolkit's audit: every loose part of the ground, the rim, the plot paths and the boundary
	for _, name in { "Ground", "PitRim", "PlotPaths", "Boundary" } do
		local folder = root:FindFirstChild(name)
		if folder then
			for _, d in folder:GetDescendants() do
				if d:IsA("BasePart") and not d:FindFirstAncestorWhichIsA("Model") and not d:FindFirstAncestor("Masts") then
					Art.tag(d, "LF_Ground")
				end
			end
		end
	end
	return root
end

return Hub
