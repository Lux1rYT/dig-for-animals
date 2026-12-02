--!strict
-- Greybox of the surface hub (WORLD_BRIEF section 6): pit rim, stairways, 12 station slots, ring path,
-- plots with their markers, the Dig Tower stand-in and the boundary. Every world dimension comes from WorldConfig
-- (Surface, HubParts, Greybox); the only numbers left inline are halves and the luminance weights (v4; the stair
-- riser moved to Surface.stairRiser in v4b).
-- v2 (after the CP1 council review): stalls differ by group (colour, roof shape, floating icon) and serve
-- from both sides; plots get a tall flag, a gate arch and a stripe in the plot colour from the gate to the
-- rim; the Dig Tower's biome map has four faces; the pit's top 8 studs show the first biome's colour.
-- v3: rim masts and bunting; a chunkier Dig Tower. v4: the biome map stands in front of the legs, the ties clear
-- of it; masts off the path line and the stair band; small part sizes moved to WorldConfig.HubParts.
-- v5 (2026-11-29, reference image 12): the same hub round a square pit when the config says PIT_SHAPE "square"
-- (Layout places everything by side; stairways are stretches of the rim; the test dig floor is a square).
-- v6 (2026-11-30, Max chose the round pit): a stairway can go down either way along its side; the round hub's
-- western stairways are the mirror images of its eastern ones (Layout v6).
-- Status: v1 to v4 run in Studio 2026-11-27, v5 on 2026-11-29, v6 on 2026-11-30 (see CP1_TESTS.md).

local Kit = require(script.Parent.Kit)
local Layout = require(script.Parent.Layout)

local Blockout = {}

-- Puts a model's pivot at the bottom centre of its bounding box, turned like `facing` (the worldbuilding
-- toolkit's convention; a script-made Model otherwise keeps its pivot at the world origin).
function Blockout.pivotBottom(model: Model, facing: CFrame)
	model.WorldPivot = facing
	local box, size = model:GetBoundingBox()
	model.WorldPivot = CFrame.new(box.Position - facing.UpVector * (size.Y / 2)) * facing.Rotation
end

-- A floating icon: a coloured disc with a short word, a fixed size on screen (BillboardGui in pixels).
local function icon(part: BasePart, cfg: any, text: string, color: Color3, studsUp: number)
	local S, H = cfg.Surface, cfg.HubParts
	local gui = Instance.new("BillboardGui")
	gui.Name = "Icon"
	gui.Size = UDim2.fromOffset(S.iconPixels * H.iconAspect, S.iconPixels)
	gui.StudsOffsetWorldSpace = Vector3.new(0, studsUp, 0)
	gui.MaxDistance = S.iconDistance
	gui.LightInfluence = 0
	gui.Adornee = part
	local disc = Instance.new("Frame")
	disc.Size = UDim2.fromScale(1, 1)
	disc.BackgroundColor3 = color
	disc.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(H.iconCorner, 0)
	corner.Parent = disc
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.new(1, 1, 1)
	stroke.Thickness = H.iconStroke
	stroke.Parent = disc
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(H.iconTextSize.X, H.iconTextSize.Y)
	label.Position = UDim2.fromScale(H.iconTextPosition.X, H.iconTextPosition.Y)
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = H.iconTextStroke
	label.TextScaled = true
	label.Font = Enum.Font.GothamBlack
	label.Text = text
	label.Parent = disc
	gui.Parent = part
end

local function plot(parent: Instance, cfg: any, spot: any)
	local S, G, H = cfg.Surface, cfg.Greybox, cfg.HubParts
	local w, d = cfg.PLOT_WIDTH, cfg.PLOT_DEPTH
	local accent = G.plotAccents[(spot.index - 1) % #G.plotAccents + 1]
	local model = Instance.new("Model")
	model.Name = `Plot{spot.index}`
	model:SetAttribute("Accent", accent)
	local cf: CFrame = spot.cframe
	local function at(x: number, y: number, z: number): CFrame
		return cf * CFrame.new(x, y, z)
	end
	Kit.box(model, "Grass", Vector3.new(w, H.grassThickness, d), at(0, H.grassThickness / 2, d / 2), { color = G.plot })
	local fence = { color = G.fence, collide = true }
	local h, t = S.fenceHeight, S.fenceThickness
	Kit.box(model, "FenceBack", Vector3.new(w, h, t), at(0, h / 2, d), fence)
	Kit.box(model, "FenceLeft", Vector3.new(t, h, d), at(-w / 2, h / 2, d / 2), fence)
	Kit.box(model, "FenceRight", Vector3.new(t, h, d), at(w / 2, h / 2, d / 2), fence)
	local seg = (w - S.gateWidth) / 2
	Kit.box(model, "FenceFrontLeft", Vector3.new(seg, h, t), at(-(S.gateWidth + seg) / 2, h / 2, 0), fence)
	Kit.box(model, "FenceFrontRight", Vector3.new(seg, h, t), at((S.gateWidth + seg) / 2, h / 2, 0), fence)
	-- gate arch in the plot colour
	local trim = H.gateTrim
	Kit.box(model, "GateTrimLeft", Vector3.new(trim, S.gateArch, trim), at(-S.gateWidth / 2, S.gateArch / 2, 0), { color = accent, collide = true })
	Kit.box(model, "GateTrimRight", Vector3.new(trim, S.gateArch, trim), at(S.gateWidth / 2, S.gateArch / 2, 0), { color = accent, collide = true })
	Kit.box(model, "GateArch", Vector3.new(S.gateWidth + trim, trim, trim), at(0, S.gateArch + trim / 2, 0), { color = accent })
	-- tall flag
	local poleT = H.flagPoleThickness
	local pole = Kit.box(model, "FlagPole", Vector3.new(poleT, S.flagPole, poleT), at(S.gateWidth / 2 + H.flagPoleSide, S.flagPole / 2, 0), { color = G.stationSign })
	Kit.box(model, "Flag", Vector3.new(S.flagSize.X, S.flagSize.Y, H.flagThickness), at(S.gateWidth / 2 + H.flagPoleSide + S.flagSize.X / 2, S.flagPole - S.flagSize.Y / 2 - H.flagTopGap, 0), { color = accent })
	local pad = Kit.box(model, "ClaimPad", Vector3.new(S.claimPadSize, H.claimPadThickness, S.claimPadSize), at(0, H.claimPadThickness / 2, -S.claimPadOut), { color = G.marker, material = Enum.Material.Neon })
	Kit.tag(pad, "PlotClaimPad")
	local sign = Kit.box(model, "OwnerSign", H.ownerSign, at(S.signSide, H.ownerSignHeight, -H.ownerSignOut), { color = G.stationSign })
	Kit.sign(sign, "Unclaimed")
	Kit.tag(sign, "PlotOwnerSign")
	Kit.box(model, "OwnerSignPost", H.ownerSignPost, at(S.signSide, H.ownerSignPost.Y / 2, -H.ownerSignPostOut), { color = G.fence })
	local podium = Kit.box(model, "DisplayPodium", S.podiumSize, at(-S.podiumSide, S.podiumSize.Y / 2, -S.podiumSize.Z / 2 - H.podiumGap), { color = G.podium })
	Kit.tag(podium, "PlotDisplay")
	local spawn = Kit.box(model, "Spawn", H.spawnPad, at(0, H.spawnPad.Y / 2, -S.spawnOut), { color = accent, material = Enum.Material.Neon })
	Kit.tag(spawn, "PlotSpawn")
	for row = 1, S.animalRows do
		for col = 1, S.animalColumns do
			local x = (col - (S.animalColumns + 1) / 2) * S.animalSpacing.X
			local z = d / 2 + (row - (S.animalRows + 1) / 2) * S.animalSpacing.Y
			local m = Kit.box(model, `AnimalSpot{(row - 1) * S.animalColumns + col}`, H.animalSpot, at(x, H.grassThickness + H.animalSpot.Y / 2, z), { color = G.marker })
			Kit.tag(m, "PlotAnimalSpot")
		end
	end
	-- the biggest animal, as a cube, on the back-left spot
	local hx = -(S.animalColumns - 1) / 2 * S.animalSpacing.X + S.hugeAnimal / 2 - H.hugeInset
	Kit.box(model, "HugeAnimalPlaceholder", Vector3.new(S.hugeAnimal, S.hugeAnimal, S.hugeAnimal), at(hx, S.hugeAnimal / 2 + H.hugeLift, d - S.hugeAnimal / 2 - H.hugeBack), { color = G.huge, transparency = H.hugeTransparency })
	for e = 1, cfg.PLOT_EXPANSIONS do
		local z = d + (e - 0.5) * cfg.PLOT_EXPANSION_DEPTH
		local plate = Kit.box(model, `Expansion{e}`, Vector3.new(w, H.grassThickness, cfg.PLOT_EXPANSION_DEPTH - H.expansionGap), at(0, H.grassThickness / 2, z), { color = G.expansion, transparency = H.expansionTransparency })
		Kit.tag(plate, "PlotExpansion")
	end
	Kit.label(pole, `Plot {spot.index}`, S.flagPole / 2 + H.plotLabelRise, H.plotLabelWidth)
	Blockout.pivotBottom(model, cf)
	model.Parent = parent
end

-- Height of a roof's top above the stall's roof base, from the same HubParts numbers the roof is built from.
local function roofHeight(look: any, H: any): number
	if look.roof == "awning" then
		return 2 * H.awningLayer
	elseif look.roof == "gable" then
		return #H.gableDepths * H.gableLayer
	elseif look.roof == "stepped" then
		return #H.steppedWidths * H.steppedLayer
	elseif look.roof == "board" then
		return H.boardLayer
	elseif look.roof == "tent" then
		return #H.tentWidths * H.tentLayer
	end
	return 2 * H.awningLayer
end

local function roof(model: Model, cfg: any, cf: CFrame, look: any)
	local S, H = cfg.Surface, cfg.HubParts
	local size = S.stationSize
	local y0 = S.stallRoofBase
	local over = H.roofOverhang
	local main = { color = look.color }
	local light = { color = look.second }
	if look.roof == "awning" then
		-- striped awning: alternating strips, slightly overhanging both counters
		local strips, t = H.awningStrips, H.awningLayer
		for i = 1, strips do
			local x = (i - (strips + 1) / 2) * (size.X + over) / strips
			Kit.box(model, "Awning", Vector3.new((size.X + over) / strips, t, size.Z + H.awningOverhangZ), cf * CFrame.new(x, y0 + t / 2, 0), if i % 2 == 0 then light else main)
		end
		Kit.box(model, "AwningTop", Vector3.new(size.X + over, t, size.Z - H.awningTopInset), cf * CFrame.new(0, y0 + t * 1.5, 0), main)
	elseif look.roof == "gable" then
		local t = H.gableLayer
		for i, dz in H.gableDepths do
			local name = ({ "Roof", "Roof2", "Ridge" })[i] or ("Roof" .. i)
			Kit.box(model, name, Vector3.new(size.X + over, t, size.Z + dz), cf * CFrame.new(0, y0 + (i - 0.5) * t, 0), if i == #H.gableDepths then light else main)
		end
	elseif look.roof == "stepped" then
		local t = H.steppedLayer
		for i, dw in H.steppedWidths do
			local w = size.X + dw
			Kit.box(model, "Step" .. i, Vector3.new(w, t, w), cf * CFrame.new(0, y0 + (i - 0.5) * t, 0), if i == #H.steppedWidths then light else main)
		end
		Kit.box(model, "Gem", Vector3.new(H.gem, H.gem, H.gem), cf * CFrame.new(size.X / 2 - H.gemInset, y0 + H.gemRise, size.Z / 2 - H.gemInset), { color = look.second, material = Enum.Material.Neon })
	elseif look.roof == "board" then
		local t = H.boardLayer
		Kit.box(model, "Roof", Vector3.new(size.X + over, t, size.Z + over), cf * CFrame.new(0, y0 + t / 2, 0), main)
		local post = H.boardPost
		Kit.box(model, "BoardPostL", post, cf * CFrame.new(-size.X / 2 + H.boardPostInset, y0 + t + post.Y / 2, 0), main)
		Kit.box(model, "BoardPostR", post, cf * CFrame.new(size.X / 2 - H.boardPostInset, y0 + t + post.Y / 2, 0), main)
	else -- tent
		local t = H.tentLayer
		for i, dw in H.tentWidths do
			local w = size.X + dw
			Kit.box(model, "Tent" .. i, Vector3.new(w, t, w), cf * CFrame.new(0, y0 + (i - 0.5) * t, 0), if i % 2 == 0 then light else main)
		end
		Kit.box(model, "TentFlag", H.tentFlag, cf * CFrame.new(size.X / 2 - H.tentFlagInset, y0 + H.tentFlagRise, size.Z / 2 - H.tentFlagInset), main)
	end
end

local function station(parent: Instance, cfg: any, spot: any)
	local S, G, H = cfg.Surface, cfg.Greybox, cfg.HubParts
	local size = S.stationSize
	local slot = spot.station or (cfg.Stations and cfg.Stations[spot.index])
	local look = slot and cfg.StationGroups[slot.group] or { roof = "board", color = G.station, second = G.stationSign }
	local model = Instance.new("Model")
	model.Name = if slot then `Station{spot.index}_{slot.id}` else `Station{spot.index}`
	model:SetAttribute("Station", spot.index)
	if slot then
		model:SetAttribute("StationId", slot.id)
		model:SetAttribute("Group", slot.group)
	end
	local cf: CFrame = spot.cframe -- -Z faces the ring path, +Z faces the pit
	Kit.box(model, "Platform", Vector3.new(size.X, S.stallPlatform, size.Z), cf * CFrame.new(0, S.stallPlatform / 2, 0), { color = G.station, collide = true })
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do
			Kit.box(model, "Post", Vector3.new(S.stallPost, S.stallRoofBase, S.stallPost), cf * CFrame.new(x * (size.X / 2 - H.stallPostInset), S.stallRoofBase / 2, z * (size.Z / 2 - H.stallPostInset)), { color = look.color, collide = true })
		end
	end
	local counter = S.stallCounter
	for side, z in { Path = -1, Pit = 1 } do
		local cz = z * (size.Z / 2 - counter.Z / 2 - H.counterInset)
		local topT, topO = H.counterTopThickness, H.counterTopOverhang
		Kit.box(model, `Counter{side}`, counter, cf * CFrame.new(0, S.stallPlatform + counter.Y / 2, cz), { color = look.second, collide = true })
		Kit.box(model, `CounterTop{side}`, Vector3.new(counter.X + topO, topT, counter.Z + topO), cf * CFrame.new(0, S.stallPlatform + counter.Y + topT / 2, cz), { color = look.color })
		local prompt = Kit.box(model, `PromptZone{side}`, H.promptZone, cf * CFrame.new(0, H.promptZone.Y / 2, z * S.stationPromptOut), { color = G.marker, transparency = H.promptTransparency })
		prompt:SetAttribute("Station", spot.index)
		prompt:SetAttribute("Side", side)
		Kit.tag(prompt, "StationPrompt")
	end
	local npc = Kit.box(model, "NpcMarker", H.npcMarker, cf * CFrame.new(0, S.stallPlatform + H.npcMarker.Y / 2, 0), { color = G.marker })
	npc:SetAttribute("Station", spot.index)
	Kit.tag(npc, "StationNPC")
	roof(model, cfg, cf, look)
	-- the sign sits just above the roof (measured: a sign that overlapped the gable ridge lost its second line)
	local signY = S.stallRoofBase + roofHeight(look, H) + H.stationSignGap + S.stationSignHeight / 2
	local sign = Kit.box(model, "Sign", Vector3.new(size.X, S.stationSignHeight, H.stationSignDepth), cf * CFrame.new(0, signY, 0), { color = G.stationSign })
	local text = if slot then slot.label else `STATION {spot.index}`
	Kit.sign(sign, text)
	Kit.sign(sign, text, Enum.NormalId.Back)
	icon(sign, cfg, if slot then slot.icon else tostring(spot.index), look.color, S.iconHeight - signY)
	Blockout.pivotBottom(model, cf)
	model.Parent = parent
end

-- Steps down along the wall of side `side`, from `from` to `from + length` along that side (clockwise).
-- `label` names the parts (Stair<label>_Step<n>). With `reversed` the steps go down the other way: step 1, the
-- highest, is at the clockwise end (v6, for the mirrored stairways of the round hub).
local function stairRun(parent: Instance, cfg: any, side: number, from: number, length: number, label: string, reversed: boolean?)
	local S, G = cfg.Surface, cfg.Greybox
	local R = cfg.PIT_RADIUS
	local angle = Kit.sideAngle(cfg, side)
	local riser = S.stairRiser
	local steps = math.round(cfg.DIG_START_DEPTH / riser)
	local run = length / steps
	for j = 1, steps do
		local top = -j * riser
		local height = S.wallDepth + top
		local along = if reversed then from + length - (j - 0.5) * run else from + (j - 0.5) * run
		local cf = Kit.frame(cfg, angle, R + S.stairWidth / 2, top - height / 2, along)
		Kit.box(parent, `Stair{label}_Step{j}`, Vector3.new(run, height, S.stairWidth), cf, { color = G.stair, collide = true })
	end
end

-- A stairway that takes one whole side of the round pit's polygon.
local function stairway(parent: Instance, cfg: any, side: number, reversed: boolean?)
	local half = Kit.halfSide(cfg, cfg.PIT_RADIUS)
	stairRun(parent, cfg, side, -half, half * 2, tostring(side), reversed)
end

-- A ring band like Kit.ringSolid, but with stretches left open: `gaps[side]` lists { from, to } along that side.
-- The corners are the same exact triangles; each side is cut into boxes round its gaps.
local function bandWithGaps(parent: Instance, cfg: any, name: string, inner: number, outer: number, yTop: number, height: number, look: any, gaps: { [number]: { { number } } })
	local all = {}
	for i = 0, cfg.PIT_SIDES - 1 do
		all[i] = true
	end
	Kit.ringSolid(parent, cfg, name, inner, outer, yTop, height, look, nil, all)
	local half = Kit.halfSide(cfg, inner)
	for i = 0, cfg.PIT_SIDES - 1 do
		local angle = Kit.sideAngle(cfg, i)
		local cuts = table.clone(gaps[i] or {})
		table.sort(cuts, function(a, b)
			return a[1] < b[1]
		end)
		local from, n = -half, 0
		local function piece(a: number, b: number)
			if b - a > 0.001 then
				n += 1
				Kit.box(parent, `{name}_{i}_{n}`, Vector3.new(b - a, height, outer - inner), Kit.frame(cfg, angle, (inner + outer) / 2, yTop - height / 2, (a + b) / 2), look)
			end
		end
		for _, cut in cuts do
			piece(from, cut[1])
			from = cut[2]
		end
		piece(from, half)
	end
end

-- `strip` (optional): a list of { name, color } for the biome map, top to bottom.
local function tower(parent: Instance, cfg: any, strip: { any }?)
	local S, G = cfg.Surface, cfg.Greybox
	local R = cfg.PIT_RADIUS
	local model = Instance.new("Model")
	model.Name = "DigTower"
	local inner, outer = R + S.rimLipWidth + S.towerLeg / 2, R + S.rimLipWidth + S.towerDepth - S.towerLeg / 2
	local look = { color = G.tower, collide = true }
	for _, out in { inner, outer } do
		for _, side in { -1, 1 } do
			Kit.box(model, "Leg", Vector3.new(S.towerLeg, S.towerHeight, S.towerLeg), Kit.frame(cfg, 0, out, S.towerHeight / 2, side * (S.towerWidth - S.towerLeg) / 2), look)
		end
	end
	local over, mid = S.towerHeadOverhang, (inner + outer) / 2
	Kit.box(model, "Head", Vector3.new(S.towerWidth + 2 * over, S.towerHeadHeight, S.towerDepth + 2 * over), Kit.frame(cfg, 0, mid, S.towerHeight + S.towerHeadHeight / 2), { color = G.tower })
	local tie = S.towerBraceSize
	for k, y in S.towerBraces do
		Kit.box(model, "Brace" .. k, Vector3.new(S.towerWidth, tie, tie), Kit.frame(cfg, 0, inner, y), { color = G.tower })
		Kit.box(model, "BraceBack" .. k, Vector3.new(S.towerWidth, tie, tie), Kit.frame(cfg, 0, outer, y), { color = G.tower })
	end
	local wheel = S.towerWheel
	Kit.box(model, "Wheel", Vector3.new(wheel.Y, wheel.X, wheel.X), Kit.frame(cfg, 0, inner + S.towerWheelOut, S.towerHeight + S.towerWheelRise), { color = G.lip })
	Kit.box(model, "WheelHub", S.towerHub, Kit.frame(cfg, 0, inner + S.towerWheelOut, S.towerHeight + S.towerWheelRise), { color = G.tower })
	local beacon = S.towerBeacon
	Kit.box(model, "Beacon", Vector3.new(beacon, beacon, beacon), Kit.frame(cfg, 0, mid, S.towerHeight + S.towerBeaconRise), { color = G.lip, material = Enum.Material.Neon })
	-- the biome map (v4): each band is a core slab (front and back faces, as wide as the gap between the legs)
	-- and two wings (the side faces, as wide as the other gap); every face stands in front of the legs
	local gapX, gapZ = S.towerWidth - 2 * S.towerLeg, S.towerDepth - 2 * S.towerLeg
	local proud = S.towerSignProud
	local wingW = (S.towerWidth + 2 * proud - gapX) / 2
	local signH, header = S.towerSignHeight, S.towerSignHeader
	local centre = Kit.frame(cfg, 0, mid, S.towerSignBase + signH / 2)
	local function band(name: string, height: number, y: number, color: Color3, text: string?)
		local core = Kit.box(model, name, Vector3.new(gapX, height, S.towerDepth + 2 * proud), centre * CFrame.new(0, y, 0), { color = color, query = true })
		local faces = { { core, Enum.NormalId.Front }, { core, Enum.NormalId.Back } }
		for _, side in { -1, 1 } do
			local wing = Kit.box(model, name .. (if side < 0 then "_L" else "_R"), Vector3.new(wingW, height, gapZ), centre * CFrame.new(side * (gapX + wingW) / 2, y, 0), { color = color, query = true })
			table.insert(faces, { wing, if side < 0 then Enum.NormalId.Left else Enum.NormalId.Right })
		end
		for _, f in faces do
			local part, face = f[1], f[2]
			part:SetAttribute("Element", "towersign")
			if text then
				Kit.sign(part, text, face)
				local gui = part:FindFirstChild("Sign")
				if gui and gui:IsA("SurfaceGui") then
					gui.Name = "Sign_" .. face.Name
					local label = gui:FindFirstChildOfClass("TextLabel")
					if label then
						local H = cfg.HubParts
						label.TextColor3 = if (color.R * 0.3 + color.G * 0.59 + color.B * 0.11) > H.mapTextDarkAbove then H.signDarkText else Color3.new(1, 1, 1)
					end
				end
			end
		end
	end
	band("BiomeMapSign", header, signH / 2 - header / 2, G.towerSign, "BIOME MAP")
	local rows = strip or {}
	local n = math.max(1, #rows)
	local bandH = (signH - header) / n
	for i = 1, n do
		local row = rows[i]
		band(`MapBand{i}`, bandH, signH / 2 - header - (i - 0.5) * bandH, if row then row.color else G.towerSign, if row then row.name else nil)
	end
	Blockout.pivotBottom(model, Kit.frame(cfg, 0, (inner + outer) / 2, 0))
	model.Parent = parent
end

-- Builds the whole greybox hub into a new folder and returns it (parent it yourself).
-- `strip` (optional): the biome map rows, top to bottom, as { name, color }.
function Blockout.build(cfg: any, name: string, strip: { any }?): Folder
	local S, G, H = cfg.Surface, cfg.Greybox, cfg.HubParts
	local L = Layout.surface(cfg)
	local root = Kit.folder(nil, name)
	root:SetAttribute("PitRadius", cfg.PIT_RADIUS)

	if cfg.PIT_SHAPE == "square" then
		root:SetAttribute("PitShape", "square")
	end

	local ground = Kit.folder(root, "Ground")
	local walk = { color = G.rim, collide = true }
	local teaser = { color = G.rimTeaser or G.rim, collide = true }
	local top = S.rimTop or 0
	-- stairways that take only a stretch of a side (the square pit): the rim's inner band is cut round them
	local stairGaps: { [number]: { { number } } }? = nil
	if L.stairs then
		stairGaps = {}
		for _, stair in L.stairs do
			stairGaps[stair.side] = stairGaps[stair.side] or {}
			table.insert(stairGaps[stair.side], { stair.from, stair.to })
		end
	end
	if stairGaps then
		if top > 0 then
			bandWithGaps(ground, cfg, "RimInnerTop", L.rimInner, L.rimInner + S.stairWidth, 0, top, walk, stairGaps)
			bandWithGaps(ground, cfg, "RimInnerWall", L.rimInner, L.rimInner + S.stairWidth, -top, S.wallDepth - top, teaser, stairGaps)
		else
			bandWithGaps(ground, cfg, "RimInner", L.rimInner, L.rimInner + S.stairWidth, 0, S.wallDepth, walk, stairGaps)
		end
	elseif top > 0 then
		Kit.ringSolid(ground, cfg, "RimInnerTop", L.rimInner, L.rimInner + S.stairWidth, 0, top, walk, nil, L.stairSides)
		Kit.ringSolid(ground, cfg, "RimInnerWall", L.rimInner, L.rimInner + S.stairWidth, -top, S.wallDepth - top, teaser, nil, L.stairSides)
	else
		Kit.ringSolid(ground, cfg, "RimInner", L.rimInner, L.rimInner + S.stairWidth, 0, S.wallDepth, walk, nil, L.stairSides)
	end
	Kit.ringSolid(ground, cfg, "RimOuter", L.rimInner + S.stairWidth, L.rimOuter, 0, S.wallDepth, walk)
	Kit.ringSolid(ground, cfg, "StationBand", L.stationInner, L.stationOuter, 0, S.groundThickness, { color = G.stationBand, collide = true })
	Kit.ringSolid(ground, cfg, "RingPath", L.pathInner, L.pathOuter, 0, S.groundThickness, { color = G.ringPath, collide = true })
	Kit.ringSolid(ground, cfg, "Outer", L.pathOuter, L.boundary, 0, S.groundThickness, { color = G.ground, collide = true })

	local rim = Kit.folder(root, "PitRim")
	if stairGaps and L.stairs then
		bandWithGaps(rim, cfg, "Lip", L.rimInner, L.rimInner + S.rimLipWidth, S.rimLipHeight, S.rimLipHeight, { color = G.lip, collide = true }, stairGaps)
		for _, stair in L.stairs do
			stairRun(rim, cfg, stair.side, stair.from, stair.to - stair.from, stair.label)
		end
	else
		Kit.ringSolid(rim, cfg, "Lip", L.rimInner, L.rimInner + S.rimLipWidth, S.rimLipHeight, S.rimLipHeight, { color = G.lip, collide = true }, L.stairSides)
		for side in L.stairSides do
			stairway(rim, cfg, side, L.stairReversed ~= nil and L.stairReversed[side] == true)
		end
	end
	local floorDisc = Kit.pitFloor(rim, cfg, "DigFloor_Test", H.digFloorInset, -cfg.DIG_START_DEPTH, H.digFloorThickness, { color = G.digFloor, collide = true })
	floorDisc:SetAttribute("TestOnly", true)
	-- masts at the end of each plot path, flying the plot's colour, with bunting across the pit (v3)
	if S.mastHeight then
		local masts = Kit.folder(rim, "Masts")
		local tops = {}
		-- the round hub has one mast per plot, on the side of its path away from the Dig Tower (north), so it never
		-- stands in its own plot's view of the map; the square hub's layout lists its masts itself
		local mastSpots = L.masts
		if not mastSpots then
			mastSpots = {}
			for _, spot in L.plots do
				table.insert(mastSpots, { index = spot.index, angle = spot.angle, lateral = 0, sign = if spot.angle < 180 then 1 else -1, plot = spot.index })
			end
		end
		for _, spot in mastSpots do
			local accent = if spot.plot then G.plotAccents[(spot.plot - 1) % #G.plotAccents + 1] else G.stationSign
			local out = L.rimInner + S.stairWidth + S.mastOut
			local side = spot.lateral + spot.sign * S.mastSide
			local flagDir = spot.sign
			local base = Kit.frame(cfg, spot.angle, out, 0, side)
			local mt = H.mastThickness
			Kit.box(masts, `Mast{spot.index}`, Vector3.new(mt, S.mastHeight, mt), base * CFrame.new(0, S.mastHeight / 2, 0), { color = G.stationSign, kit = "rim_mast" })
			local flag = Kit.box(masts, `MastFlag{spot.index}`, Vector3.new(S.mastFlag.X, S.mastFlag.Y, H.mastFlagThickness), base * CFrame.new(flagDir * (S.mastFlag.X / 2 + mt / 2), S.mastHeight - S.mastFlag.Y / 2 - H.mastFlagTopGap, 0), { color = accent, kit = "rim_mast" })
			flag:SetAttribute("LF_AllowFloat", true)
			tops[spot.index] = Kit.at(cfg, spot.angle, out, L.buntingHeight or S.buntingHeight, side)
		end
		local n = #mastSpots
		local colours = { G.lip, G.stationSign, G.tower }
		-- bunting joins opposite masts across the pit unless the layout lists its own pairs
		local joins = L.buntingPairs
		if not joins then
			joins = {}
			for k = 1, n // 2 do
				table.insert(joins, { k, k + n // 2 })
			end
		end
		for k, join in joins do
			local a, b = tops[join[1]], tops[join[2]]
			if a and b then
				local len = (b - a).Magnitude
				local line = Kit.box(masts, `Bunting{k}`, Vector3.new(H.buntingLine, H.buntingLine, len), CFrame.lookAt((a + b) / 2, b), { color = G.fence, kit = "bunting" })
				line:SetAttribute("LF_AllowFloat", true)
				local count = math.floor(len / S.buntingFlagEvery)
				for f = 1, count - 1 do
					local pos = a:Lerp(b, f / count)
					local pennant = Kit.box(masts, `Pennant{k}_{f}`, H.pennant, CFrame.lookAt(pos, pos + (b - a).Unit:Cross(Vector3.yAxis)) * CFrame.new(0, -H.pennantDrop, 0) * CFrame.Angles(0, 0, math.rad(H.pennantTurn)), { color = colours[(f + k) % #colours + 1], kit = "bunting" })
					pennant:SetAttribute("LF_AllowFloat", true)
				end
			end
		end
	end

	local paths = Kit.folder(root, "PlotPaths")
	local plots = Kit.folder(root, "Plots")
	for _, spot in L.plots do
		local length = L.plotInner - L.rimOuter
		local mid = (L.plotInner + L.rimOuter) / 2
		Kit.box(paths, `Path{spot.index}`, Vector3.new(S.plotPathWidth, H.pathThickness, length), Kit.frame(cfg, spot.angle, mid, H.pathThickness / 2, spot.lateral), { color = G.plotPath })
		if S.pathStripe and S.pathStripe > 0 then
			local accent = G.plotAccents[(spot.index - 1) % #G.plotAccents + 1]
			Kit.box(paths, `PathStripe{spot.index}`, Vector3.new(S.pathStripe, H.stripeThickness, length + (L.rimOuter - L.rimInner) - S.rimLipWidth), Kit.frame(cfg, spot.angle, (L.plotInner + L.rimInner + S.rimLipWidth) / 2, H.stripeHeight, spot.lateral), { color = accent })
		end
		plot(plots, cfg, spot)
	end

	local stations = Kit.folder(root, "Stations")
	for _, spot in L.stations do
		station(stations, cfg, spot)
	end

	tower(root, cfg, strip)

	local boundary = Kit.folder(root, "Boundary")
	Kit.ringSolid(boundary, cfg, "Cliff", L.boundary, L.boundary + S.boundaryThickness, S.boundaryHeight, S.boundaryHeight + S.groundThickness, { color = G.boundary, collide = true })
	return root
end

return Blockout
