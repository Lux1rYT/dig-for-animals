-- The size ladder scene (2026-12-07, Q3): the Fox (small), the Tiger (medium) and the T-Rex (showpiece) at their
-- true size in Normal, Huge, Massive, Colossal and Titan, each row with a player figure and a name over every
-- animal, on a ground plate of its own east of the rest of the preview place (x 400 to 1000), so nothing else moves.
-- Usage: local cams, fails = require(game.ServerStorage.BuildSizeLadder:Clone())()   -- rebuilds Workspace.SizeLadder
-- cams: { [name] = { cam = {x, y, z}, look = {x, y, z} } } for screen_capture. The animals face +X; cameras stand on
-- the +X side, a little to -Z (a 3/4 view), at a player's camera height or higher for the giants.
return function(rows)
	local SS = game:GetService("ServerStorage")
	local old = SS:FindFirstChild("_StudAnimalsTmp")
	if old then
		old:Destroy()
	end
	local tmp = game:GetService("ReplicatedStorage").StudAnimals:Clone()
	tmp.Name = "_StudAnimalsTmp"
	tmp.Parent = SS
	local Variants = require(tmp.Variants)
	local prev = workspace:FindFirstChild("SizeLadder")
	if prev then
		prev:Destroy()
	end
	local set = Instance.new("Folder")
	set.Name = "SizeLadder"
	local ground = workspace.PreviewGround:Clone()
	ground.Name = "LadderGround"
	ground.Size = Vector3.new(600, 2, 900)
	ground.CFrame = CFrame.new(700, -1, 100)
	ground.Parent = set
	local FACES = { "TopSurface", "BottomSurface", "FrontSurface", "BackSurface", "LeftSurface", "RightSurface" }
	local function block(parent, size, cf, color)
		local b = Instance.new("Part")
		b.Anchored, b.Size, b.CFrame, b.Color, b.Material = true, size, cf, color, Enum.Material.SmoothPlastic
		for _, f in FACES do
			(b :: any)[f] = Enum.SurfaceType.Smooth
		end
		b.CanCollide, b.CanQuery, b.CanTouch = false, false, false
		b.Parent = parent
		return b
	end
	local function player(x, z)
		local fig = Instance.new("Model")
		fig.Name = "PlayerSize"
		local cf = CFrame.lookAt(Vector3.new(x, 0, z), Vector3.new(x + 1, 0, z))
		local skin, shirt, trousers = Color3.fromRGB(245, 205, 48), Color3.fromRGB(13, 105, 172), Color3.fromRGB(75, 151, 75)
		block(fig, Vector3.new(1.05, 2.2, 1.05), cf * CFrame.new(-0.55, 1.1, 0), trousers)
		block(fig, Vector3.new(1.05, 2.2, 1.05), cf * CFrame.new(0.55, 1.1, 0), trousers)
		block(fig, Vector3.new(2.15, 2.1, 1.1), cf * CFrame.new(0, 3.25, 0), shirt)
		block(fig, Vector3.new(1.0, 2.1, 1.0), cf * CFrame.new(-1.6, 3.25, 0), skin)
		block(fig, Vector3.new(1.0, 2.1, 1.0), cf * CFrame.new(1.6, 3.25, 0), skin)
		block(fig, Vector3.new(1.3, 1.2, 1.3), cf * CFrame.new(0, 4.9, 0), skin)
		fig.Parent = set
	end
	local function label(text, pos)
		local a = block(set, Vector3.one * 0.2, CFrame.new(pos), Color3.new(1, 1, 1))
		a.Name, a.Transparency = "Label", 1
		local g = Instance.new("BillboardGui")
		g.Size, g.MaxDistance, g.LightInfluence = UDim2.fromOffset(160, 30), 2000, 0
		local tl = Instance.new("TextLabel")
		tl.BackgroundTransparency, tl.Size, tl.Text = 1, UDim2.fromScale(1, 1), text
		tl.TextColor3, tl.TextStrokeTransparency, tl.TextStrokeColor3 = Color3.new(1, 1, 1), 0, Color3.fromRGB(24, 28, 40)
		tl.FontFace, tl.TextSize = Font.new("rbxasset://fonts/families/FredokaOne.json"), 20
		tl.Parent = g
		g.Parent = a
	end
	local ROWS = rows or {
		{ name = "Fox", x = 900, sizes = { "Normal", "Huge", "Massive", "Colossal", "Titan" } },
		{ name = "Tiger", x = 780, sizes = { "Normal", "Huge", "Massive", "Colossal", "Titan" } },
		{ name = "TRex", x = 560, sizes = { "Normal", "Huge", "Titan" } },
	}
	local cams, fails = {}, {}
	for _, row in ROWS do
		local data = require(tmp.Data[row.name])
		local z, first, last, tallest, widest = -250, nil, nil, 0, 0
		player(row.x, z)
		z += 4
		for _, sz in row.sizes do
			local ok, m = pcall(Variants.build, data, CFrame.lookAt(Vector3.new(row.x, 0, 0), Vector3.new(row.x + 1, 0, 0)), row.name, { size = sz })
			if not ok then
				table.insert(fails, row.name .. "/" .. sz .. ": " .. tostring(m))
				continue
			end
			-- the aura reaches past the body: give each animal room for its rings
			local box, size = m:GetBoundingBox()
			local ringed = Variants.scaleOf(sz) >= 2
			local half = math.max(size.X, size.Z) * 0.5 * (if ringed then 1.75 else 1.1) + 2
			z += half
			m:PivotTo(m:GetPivot() + Vector3.new(row.x - box.Position.X, 0, z - box.Position.Z))
			m.Parent = set
			local body = 0
			for _, p in m:GetDescendants() do
				if p:IsA("BasePart") and not p:GetAttribute("Aura") and p.Transparency < 1 then
					body = math.max(body, p.Position.Y + p.Size.Magnitude * 0.3)
				end
			end
			label((if sz == "Normal" then "Normal" else sz) .. " " .. (data.Title or row.name), Vector3.new(row.x, math.min(body, size.Y) + 2, z))
			first = first or z
			last = z
			tallest = math.max(tallest, size.Y)
			widest = half
			z += half
		end
		if first then
			local mid = (first - 6 + last) / 2
			local span = (last - first) + widest * 2 + 8
			local dist = math.max(span * 0.85, tallest * 1.4, 30)
			local dir = Vector3.new(math.cos(math.rad(22)), 0, -math.sin(math.rad(22)))
			local camPos = Vector3.new(row.x, 0, mid) + dir * dist + Vector3.new(0, math.max(12, tallest * 0.45), 0)
			cams[row.name] = { cam = { camPos.X, camPos.Y, camPos.Z }, look = { row.x, tallest * 0.3, mid } }
		end
	end
	set.Parent = workspace
	tmp:Destroy()
	return cams, fails
end
