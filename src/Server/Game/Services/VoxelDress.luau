--!strict
-- Dig for Animals: VoxelDress
-- Install: ServerScriptService/Game/Services/VoxelDress (ModuleScript)
--
-- Phase 3 art pass over the blockout: turns the greybox cliff into the voxel
-- brick/stud Ant Farm Cliff (decision Q14). It never moves or resizes a
-- gameplay part: shafts, collisions, names and attributes stay exactly as the
-- tested blockout built them. It only restyles those parts and adds
-- decoration that cannot be touched, queried or collided with.
--   * studded slabs in each layer's main shade, darker shaft backs
--   * raised bricks in the layer's other shades, jagged edges between layers
--   * one prop family per layer (roots, tunnels, stalactites, glowing algae,
--     crystals, ferns and amber, lava rivers)
--   * a grass lip along the top, a bright "ant farm" frame around the face,
--     a lava glow along the floor
--   * per plot: a stone rim and a winch over the shaft, a brick burrow arch,
--     a studded Boulder Smash pad
-- Everything is seeded (ArtConfig.Seed), so every server looks the same.
-- Status: run in Studio (Phase 3 and the Candy pass; on screen again 2026-11-26).

local VoxelDress = {}

type Plot = { index: number, model: Model, x: number, digSite: Vector3, spawn: CFrame, smash: Vector3, sign: TextLabel }

local STUDS = Enum.SurfaceType.Studs
local SMOOTH = Enum.SurfaceType.Smooth

local function rgb(c: { number }): Color3
	return Color3.fromRGB(c[1], c[2], c[3])
end

local decorFolder: Instance
local count = 0

-- A decoration brick: anchored, never collides, never blocks a raycast.
local function brick(size: Vector3, cframe: CFrame, color: Color3, parent: Instance?, neon: boolean?): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = neon ~= true and size.Z >= 0.9 -- raised bricks and props shade the face under a low sun
	part.Size = size
	part.CFrame = cframe
	part.Color = color
	part.Material = if neon then Enum.Material.Neon else Enum.Material.Plastic
	part.TopSurface = if neon then SMOOTH else STUDS
	part.BottomSurface = SMOOTH
	part.FrontSurface = if neon then SMOOTH else STUDS
	part.Parent = parent or decorFolder
	count += 1
	return part
end

local function studify(part: BasePart, color: Color3, faces: { Enum.NormalId })
	part.Material = Enum.Material.Plastic
	part.Color = color
	for _, face in faces do
		if face == Enum.NormalId.Front then
			part.FrontSurface = STUDS
		elseif face == Enum.NormalId.Top then
			part.TopSurface = STUDS
		elseif face == Enum.NormalId.Left then
			part.LeftSurface = STUDS
		elseif face == Enum.NormalId.Right then
			part.RightSurface = STUDS
		end
	end
end

-- Areas of the face that must stay clear: the shaft openings with their den
-- spots, and the burrow rooms beside each shaft (drawn by clients).
-- True where decoration must stay off the face: over a shaft, and over the strip its burrow rooms use
-- (ArtConfig.Rooms; BurrowController builds the rooms on each client).
local function blocked(x: number, y: number, halfW: number, plots: { Plot }, map: any, rooms: any): boolean
	local half = map.shaftSize / 2
	local stripLeft = half + rooms.fromShaft - 1
	local stripRight = stripLeft + rooms.perRow * (rooms.width + rooms.gapX) + 1
	local stripBottom = map.surfaceY - rooms.reserveDepth
	for _, plot in plots do
		if math.abs(x - plot.x) < half + 5 + halfW then
			return true
		end
		if x + halfW > plot.x + stripLeft and x - halfW < plot.x + stripRight and y > stripBottom then
			return true
		end
	end
	return false
end

function VoxelDress.dress(root: Instance, plots: { Plot }, map: any, layers: { any }, art: any): number
	count = 0
	local rng = Random.new(art.Seed)
	local cliff = root:FindFirstChild("Cliff") :: Model
	local top = map.surfaceY
	local step = map.layerStuds
	local width = map.plotCount * map.plotSpacing + 80
	local left, right = -width / 2, width / 2
	local bottom = top - #layers * step
	local B = art.Brick

	local decor = Instance.new("Model")
	decor.Name = "Decor"
	decor.ModelStreamingMode = Enum.ModelStreamingMode.Persistent -- seen from the whole map, like the cliff
	decorFolder = decor

	-- 1. Restyle the blockout's own parts (colour and surfaces only).
	for _, part in cliff:GetChildren() do
		if part:IsA("BasePart") then
			local layerId = part.Name:match("^Face_(.-)_%d+$")
			local backId = part.Name:match("^Back_(.+)$")
			if layerId and art.Layers[layerId] then
				studify(part, rgb(art.Layers[layerId].shades[1]), { Enum.NormalId.Front, Enum.NormalId.Left, Enum.NormalId.Right })
			elseif backId and art.Layers[backId] then
				studify(part, rgb(art.Layers[backId].back), { Enum.NormalId.Front })
			elseif part.Name:match("^Turf_") or part.Name == "Plateau" then
				studify(part, rgb(art.Grass.top), { Enum.NormalId.Top })
			elseif part.Name == "Floor" then
				studify(part, rgb(art.Floor.color), { Enum.NormalId.Top })
			end
		end
	end

	-- 2. Raised bricks, row by row, staggered like a wall.
	for index, layer in layers do
		local style = art.Layers[layer.id]
		if style then
			local yTop = top - (index - 1) * step
			local rows = math.floor(step / B.height)
			for row = 0, rows - 1 do
				local y = yTop - row * B.height - B.height / 2
				local offset = if row % 2 == 0 then 0 else B.width / 2
				local x = left + offset + B.width / 2
				while x + B.width / 2 <= right do
					if rng:NextNumber() < B.density and not blocked(x, y, B.width / 2, plots, map, art.Rooms) then
						local shade = style.shades[rng:NextInteger(1, #style.shades)]
						brick(Vector3.new(B.width, B.height, B.relief), CFrame.new(x, y, -B.relief / 2), rgb(shade))
					end
					x += B.width
				end
			end
		end
	end

	-- 3. Jagged edges: each boundary gets bricks of the lower layer reaching up
	-- and of the upper layer reaching down, as thin plates on the face.
	for index = 1, #layers - 1 do
		local upper, lower = art.Layers[layers[index].id], art.Layers[layers[index + 1].id]
		if upper and lower then
			local yEdge = top - index * step
			local x = left + B.width / 2
			while x + B.width / 2 <= right do
				if not blocked(x, yEdge, B.width / 2, plots, map, art.Rooms) then
					local up = rng:NextInteger(0, B.edgeSteps)
					for r = 1, up do
						brick(Vector3.new(B.width, B.height, 0.3), CFrame.new(x, yEdge + (r - 0.5) * B.height, -0.15), rgb(lower.shades[rng:NextInteger(1, #lower.shades)]))
					end
					if up == 0 and rng:NextNumber() < 0.5 then
						brick(Vector3.new(B.width, B.height, 0.3), CFrame.new(x, yEdge - B.height / 2, -0.15), rgb(upper.shades[rng:NextInteger(1, #upper.shades)]))
					end
				end
				x += B.width
			end
		end
	end

	-- 4. One prop family per layer.
	local function spot(index: number, margin: number, halfW: number): (number?, number?)
		local yTop = top - (index - 1) * step
		for _ = 1, 30 do
			local x = rng:NextNumber(left + 6 + halfW, right - 6 - halfW)
			local y = rng:NextNumber(yTop - step + margin, yTop - margin)
			if not blocked(x, y, halfW, plots, map, art.Rooms) then
				return x, y
			end
		end
		return nil, nil
	end

	for index, layer in layers do
		local style = art.Layers[layer.id]
		if style then
			local accent = rgb(style.accent)
			local yTop = top - (index - 1) * step
			for _ = 1, style.count do
				if style.props == "Roots" then
					local x, _ = spot(index, 2, 1)
					if x then
						local length = rng:NextInteger(4, 14)
						local y0 = yTop - (if rng:NextNumber() < 0.6 then 0 else rng:NextInteger(8, 30))
						brick(Vector3.new(1, length, 1), CFrame.new(x, y0 - length / 2, -0.5), accent)
						brick(Vector3.new(3, 1, 1), CFrame.new(x + rng:NextInteger(-1, 1), y0 - length * 0.6, -0.5), accent)
					end
				elseif style.props == "Tunnels" then
					local x, y = spot(index, 6, 5)
					if x and y then
						local w = rng:NextInteger(3, 5) * 2
						brick(Vector3.new(w, 4, 0.2), CFrame.new(x, y, -0.1), rgb(style.back), nil, false)
						brick(Vector3.new(w + 2, 1, 1), CFrame.new(x, y + 2.5, -0.5), rgb(style.shades[3]))
						brick(Vector3.new(w + 2, 1, 1), CFrame.new(x, y - 2.5, -0.5), rgb(style.shades[2]))
					end
				elseif style.props == "Stalactites" then
					local x, y = spot(index, 8, 2)
					if x and y then
						brick(Vector3.new(4, 2, 1), CFrame.new(x, y, -0.5), accent)
						brick(Vector3.new(2, 2, 1), CFrame.new(x, y - 2, -0.5), accent)
						brick(Vector3.new(1, 2, 1), CFrame.new(x, y - 4, -0.5), rgb(style.shades[2]))
					end
				elseif style.props == "Algae" then
					local x, y = spot(index, 4, 3)
					if x and y then
						for _ = 1, rng:NextInteger(3, 5) do
							brick(Vector3.new(1, 1, 0.6), CFrame.new(x + rng:NextInteger(-3, 3), y + rng:NextInteger(-2, 2), -0.3), accent, nil, true)
						end
						if rng:NextNumber() < 0.15 then
							local pool = brick(Vector3.new(10, 3, 0.4), CFrame.new(x, y - 4, -0.2), Color3.fromRGB(80, 170, 255), nil, true)
							pool.Transparency = 0.35
						end
					end
				elseif style.props == "Crystals" then
					local x, y = spot(index, 6, 3)
					if x and y then
						local colour = if rng:NextNumber() < 0.5 then accent else rgb(style.accent2)
						for k = -1, 1 do
							local h = rng:NextInteger(3, 7)
							brick(Vector3.new(1.4, h, 1), CFrame.new(x + k * 1.5, y + h / 2, -0.5) * CFrame.Angles(0, 0, math.rad(-k * 18)), colour, nil, true)
						end
					end
				elseif style.props == "Ferns" then
					local x, y = spot(index, 8, 4)
					if x and y then
						if rng:NextNumber() < 0.3 then
							brick(Vector3.new(2, 2, 1), CFrame.new(x, y, -0.5), accent, nil, true) -- amber
							brick(Vector3.new(0.6, 0.6, 0.2), CFrame.new(x, y, -1.05), Color3.fromRGB(90, 50, 20))
						else
							local leaf = rgb(style.shades[3]):Lerp(Color3.fromRGB(150, 220, 90), 0.5)
							brick(Vector3.new(1, 6, 1), CFrame.new(x, y, -0.5), rgb(style.shades[2]))
							for k = 0, 2 do
								brick(Vector3.new(4 - k, 1, 1), CFrame.new(x - 2 + k * 0.5, y + 1 + k * 2, -0.5) * CFrame.Angles(0, 0, math.rad(15)), leaf)
								brick(Vector3.new(4 - k, 1, 1), CFrame.new(x + 2 - k * 0.5, y + 1 + k * 2, -0.5) * CFrame.Angles(0, 0, math.rad(-15)), leaf)
							end
						end
					end
				elseif style.props == "Lava" then
					local x, y = spot(index, 8, 20)
					if x and y then
						local ry = y
						for k = 0, rng:NextInteger(4, 7) do
							ry += rng:NextInteger(-1, 1) * 2
							brick(Vector3.new(8, 2, 0.6), CFrame.new(x - 20 + k * 7, ry, -0.3), accent, nil, true)
						end
					end
				end
			end
		end
	end

	-- 5. Grass lip along the top edge, with tufts.
	do
		local x = left + 4
		while x + 4 <= right do
			local overShaft = false
			for _, plot in plots do
				if math.abs(x - plot.x) < map.shaftSize / 2 + 4 then
					overShaft = true
				end
			end
			if not overShaft then
				brick(Vector3.new(8, 2, art.Grass.lip + 1), CFrame.new(x, top - 1, -art.Grass.lip / 2 + 0.5), rgb(art.Grass.side))
				-- A painted contact shadow under the lip (art.Canyon.lipShade): depth that survives a phone with no shadows.
				local topStyle = layers[1] and art.Layers[layers[1].id]
				if topStyle and art.Canyon.lipShade > 0 then
					brick(Vector3.new(8, 2, 0.4), CFrame.new(x, top - 3, -0.2), rgb(topStyle.shades[2]):Lerp(Color3.new(0, 0, 0), art.Canyon.lipShade))
				end
				-- Stepped teeth of grass hanging from the lip (art.Drip). One row only above a burrow strip, so a
				-- tooth never covers the top of a room.
				if art.Drip.chance > 0 then
					for half = 0, 1 do
						if rng:NextNumber() < art.Drip.chance then
							local tx = x - 2 + half * 4
							local rows = if blocked(tx, top - 5, 2, plots, map, art.Rooms) then 1 else rng:NextInteger(1, art.Drip.maxRows)
							brick(Vector3.new(4, 2 * rows, art.Grass.lip + 1), CFrame.new(tx, top - 2 - rows, -art.Grass.lip / 2 + 0.5), rgb(art.Grass.side))
						end
					end
				end
				if rng:NextNumber() < art.Grass.tuftChance then
					brick(Vector3.new(2, 2, 2), CFrame.new(x + rng:NextInteger(-2, 2), top + 1, rng:NextInteger(2, 8) + map.shaftSize + 1), rgb(art.Grass.top):Lerp(Color3.new(1, 1, 0.6), 0.15))
				end
			end
			x += 8
		end
	end

	-- 6. The ant-farm frame: both sides and the bottom, standing out of the face.
	local F = art.Frame
	local frameColour = rgb(F.color)
	local height = top - bottom
	brick(Vector3.new(F.thickness, height + F.thickness, F.depth), CFrame.new(left - F.thickness / 2, bottom + height / 2 - F.thickness / 2, -F.depth / 2 + 1), frameColour)
	brick(Vector3.new(F.thickness, height + F.thickness, F.depth), CFrame.new(right + F.thickness / 2, bottom + height / 2 - F.thickness / 2, -F.depth / 2 + 1), frameColour)
	brick(Vector3.new(width + 2 * F.thickness, F.thickness, F.depth), CFrame.new(0, bottom - F.thickness / 2, -F.depth / 2 + 1), frameColour)
	-- Lava glow along the floor of the case.
	brick(Vector3.new(width, 2, 0.6), CFrame.new(0, bottom + 1, -0.3), rgb(art.Floor.glow), nil, true)

	decor.Parent = root

	-- 7. Plots: rim, winch, burrow arch, smash pad, sign post.
	local P = art.Plot
	for _, plot in plots do
		local model = plot.model
		local x, half = plot.x, map.shaftSize / 2
		local z0, z1 = 1, 1 + map.shaftSize
		-- Stone rim on three sides of the shaft mouth (the cliff side is open air).
		brick(Vector3.new(2, 1, map.shaftSize + 2), CFrame.new(x - half - 1, top + 0.5, (z0 + z1) / 2 + 1), rgb(P.rim), model)
		brick(Vector3.new(2, 1, map.shaftSize + 2), CFrame.new(x + half + 1, top + 0.5, (z0 + z1) / 2 + 1), rgb(P.rim), model)
		brick(Vector3.new(map.shaftSize + 4, 1, 2), CFrame.new(x, top + 0.5, z1 + 1), rgb(P.rim), model)
		-- A winch over the shaft: two posts, a crossbar, a drum and the rope.
		local wood = rgb(P.winch)
		brick(Vector3.new(1, 10, 1), CFrame.new(x - half - 1, top + 5, (z0 + z1) / 2), wood, model)
		brick(Vector3.new(1, 10, 1), CFrame.new(x + half + 1, top + 5, (z0 + z1) / 2), wood, model)
		brick(Vector3.new(map.shaftSize + 4, 1, 1), CFrame.new(x, top + 10.5, (z0 + z1) / 2), wood, model)
		brick(Vector3.new(4, 2, 2), CFrame.new(x, top + 9, (z0 + z1) / 2), wood:Lerp(Color3.new(0, 0, 0), 0.25), model)
		brick(Vector3.new(0.3, 5, 0.3), CFrame.new(x, top + 5.5, (z0 + z1) / 2), rgb(P.rope), model).TopSurface = SMOOTH
		-- Burrow entrance arch around the hole.
		local hole = model:FindFirstChild("BurrowHole")
		if hole and hole:IsA("BasePart") then
			studify(hole, rgb(P.burrow):Lerp(Color3.new(0, 0, 0), 0.5), {})
			local c = hole.Position
			brick(Vector3.new(1, 4, 1), CFrame.new(c.X - 2.5, top + 2, c.Z), rgb(P.burrow), model)
			brick(Vector3.new(1, 4, 1), CFrame.new(c.X + 2.5, top + 2, c.Z), rgb(P.burrow), model)
			brick(Vector3.new(6, 1, 1), CFrame.new(c.X, top + 4.5, c.Z), rgb(P.burrow), model)
		end
		local pad = model:FindFirstChild("SmashPad")
		if pad and pad:IsA("BasePart") then
			studify(pad, rgb(P.smashPad), { Enum.NormalId.Top })
		end
		for _, name in { "Sign", "SmashSign" } do
			local post = model:FindFirstChild(name)
			if post and post:IsA("BasePart") then
				studify(post, rgb(P.sign), { Enum.NormalId.Front })
			end
		end
	end
	return count
end

return VoxelDress
