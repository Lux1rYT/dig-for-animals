return function()
	local SS = game:GetService("ServerStorage")
	local src = game:GetService("ReplicatedStorage").StudAnimals
	local oldTmp = SS:FindFirstChild("_StudAnimalsTmp"); if oldTmp then oldTmp:Destroy() end
	local tmp = src:Clone(); tmp.Name = "_StudAnimalsTmp"; tmp.Parent = SS
	local Variants = require(tmp.Variants)
	local catalog = require(tmp.Catalog)
	for _, n in { "StudAnimals", "Labels" } do
		local o = workspace:FindFirstChild(n)
		if o then o:Destroy() end
	end
	task.wait()
	local models = Instance.new("Folder"); models.Name = "StudAnimals"; models.Parent = workspace
	local labels = Instance.new("Folder"); labels.Name = "Labels"; labels.Parent = workspace
	local FACES = { "TopSurface", "BottomSurface", "FrontSurface", "BackSurface", "LeftSurface", "RightSurface" }
	local items = {}
	for name, c in catalog do
		local data = require(tmp.Data[name])
		local t = Variants.trueSize(data)
		local s = data.Size * t.scale
		table.insert(items, { name = name, c = c, data = data, t = t, s = s, longest = math.max(s.X, s.Y, s.Z) })
	end
	table.sort(items, function(a, b) if a.longest ~= b.longest then return a.longest < b.longest end return a.name < b.name end)
	local function aabb(model)
		local mn, mx = Vector3.one * math.huge, Vector3.one * -math.huge
		for _, p in model:GetChildren() do
			if p:IsA("BasePart") and p.Transparency < 1 then
				local cf, s = p.CFrame, p.Size / 2
				local e = Vector3.new(
					math.abs(cf.XVector.X) * s.X + math.abs(cf.YVector.X) * s.Y + math.abs(cf.ZVector.X) * s.Z,
					math.abs(cf.XVector.Y) * s.X + math.abs(cf.YVector.Y) * s.Y + math.abs(cf.ZVector.Y) * s.Z,
					math.abs(cf.XVector.Z) * s.X + math.abs(cf.YVector.Z) * s.Y + math.abs(cf.ZVector.Z) * s.Z)
				mn = mn:Min(cf.Position - e); mx = mx:Max(cf.Position + e)
			end
		end
		return mn, mx
	end
	local function label(lines, pos, maxDistance, name)
		local a = Instance.new("Part"); a.Name = name; a.Anchored = true; a.Transparency = 1; a.Size = Vector3.one * 0.2
		a.CanCollide, a.CanQuery, a.CanTouch = false, false, false
		a.CFrame = CFrame.new(pos)
		local g = Instance.new("BillboardGui"); g.Size = UDim2.fromOffset(300, 58); g.MaxDistance = maxDistance; g.LightInfluence = 0
		local t = Instance.new("TextLabel"); t.BackgroundTransparency = 1; t.Size = UDim2.fromScale(1, 1); t.Text = lines
		t.TextColor3 = Color3.new(1, 1, 1); t.TextStrokeTransparency = 0; t.TextStrokeColor3 = Color3.fromRGB(24, 28, 40)
		t.FontFace = Font.new("rbxasset://fonts/families/FredokaOne.json"); t.TextSize = 17; t.Parent = g
		g.Parent = a; a.Parent = labels
	end
	-- a blocky player figure 5.5 studs tall (an R15 avatar is about that), facing the same way as the animals
	local function playerBlock(x, z)
		local fig = Instance.new("Model"); fig.Name = "PlayerSize"
		local function part(name, size, pos, color)
			local b = Instance.new("Part"); b.Name = name; b.Anchored = true; b.Size = size
			b.CFrame = CFrame.new(x + pos.X, pos.Y, z + pos.Z); b.Color = color; b.Material = Enum.Material.SmoothPlastic
			for _, f in FACES do (b :: any)[f] = Enum.SurfaceType.Smooth end
			b.CanCollide, b.CanQuery, b.CanTouch = false, false, false
			b.Parent = fig
			return b
		end
		local skin, shirt, trousers = Color3.fromRGB(245, 205, 48), Color3.fromRGB(13, 105, 172), Color3.fromRGB(75, 151, 75)
		part("LegL", Vector3.new(1.05, 2.2, 1.05), Vector3.new(-0.55, 1.1, 0), trousers)
		part("LegR", Vector3.new(1.05, 2.2, 1.05), Vector3.new(0.55, 1.1, 0), trousers)
		part("Torso", Vector3.new(2.15, 2.1, 1.1), Vector3.new(0, 3.25, 0), shirt)
		part("ArmL", Vector3.new(1.0, 2.1, 1.0), Vector3.new(-1.6, 3.25, 0), skin)
		part("ArmR", Vector3.new(1.0, 2.1, 1.0), Vector3.new(1.6, 3.25, 0), skin)
		part("Head", Vector3.new(1.3, 1.2, 1.3), Vector3.new(0, 4.9, 0), skin)
		part("EyeL", Vector3.new(0.18, 0.3, 0.06), Vector3.new(-0.28, 5.02, -0.66), Color3.fromRGB(30, 30, 36))
		part("EyeR", Vector3.new(0.18, 0.3, 0.06), Vector3.new(0.28, 5.02, -0.66), Color3.fromRGB(30, 30, 36))
		part("Mouth", Vector3.new(0.6, 0.1, 0.06), Vector3.new(0, 4.62, -0.66), Color3.fromRGB(30, 30, 36))
		fig.Parent = labels
		local a = Instance.new("Part"); a.Name = "PlayerLabel"; a.Anchored = true; a.Transparency = 1; a.Size = Vector3.one * 0.2
		a.CanCollide, a.CanQuery, a.CanTouch = false, false, false
		a.CFrame = CFrame.new(x, 6.6, z)
		local g = Instance.new("BillboardGui"); g.Size = UDim2.fromOffset(220, 40); g.MaxDistance = 120; g.LightInfluence = 0
		local t = Instance.new("TextLabel"); t.BackgroundTransparency = 1; t.Size = UDim2.fromScale(1, 1); t.Text = "Player\n1.5 m"
		t.TextColor3 = Color3.fromRGB(255, 226, 120); t.TextStrokeTransparency = 0; t.TextStrokeColor3 = Color3.fromRGB(24, 28, 40)
		t.FontFace = Font.new("rbxasset://fonts/families/FredokaOne.json"); t.TextSize = 16; t.Parent = g
		g.Parent = a; a.Parent = labels
	end
	local X0, X1, Z0 = -150, 150, 60
	local x, z, depth = X0, Z0, 0
	local rows, parts, neon, tris, fails = 1, 0, 0, 0, {}
	playerBlock(X0 - 6, z + 1)
	for i, it in items do
		local gap = math.clamp(it.longest * 0.25, 2.5, 12)
		if x + it.s.X > X1 and x > X0 then
			z += depth + math.clamp(depth * 0.35, 5, 22); x = X0; depth = 0; rows += 1
			playerBlock(X0 - 6, z + 1)
		end
		local ok, m = pcall(Variants.build, it.data, CFrame.new(0, 0, 0), it.name, {})
		if not ok then table.insert(fails, it.name .. ": " .. tostring(m)); continue end
		local mn, mx = aabb(m)
		m:PivotTo(m:GetPivot() + Vector3.new(x - mn.X, 0, z - mn.Z))
		mn, mx = aabb(m)
		m.Parent = models
		local t = it.t
		local kind = it.data.Real and it.data.Real.kind
		local line2 = if t.metres == nil then "design size" else Variants.realSizeText(it.data) .. (if not t.exact then "" elseif kind == "invented" then " · story size" else " · true size")
		label(it.c.title .. "\n" .. line2, Vector3.new((mn.X + mx.X) / 2, mx.Y + 1.2 + 0.05 * (mx.Y - mn.Y), (mn.Z + mx.Z) / 2), 50 + 7 * it.longest, it.name)
		for _, p in m:GetChildren() do
			if p:IsA("BasePart") and p.Transparency < 1 then
				parts += 1
				if p.Material == Enum.Material.Neon then neon += 1 end
			end
		end
		tris += it.c.tris
		x = mx.X + gap; depth = math.max(depth, mx.Z - mn.Z)
		if i % 6 == 0 then task.wait() end
	end
	local zMax = z + depth
	local ground = workspace:FindFirstChild("PreviewGround")
	if ground then
		local zMin = -260
		ground.Size = Vector3.new(560, 2, zMax + 60 - zMin)
		ground.CFrame = CFrame.new(20, -1, (zMin + zMax + 60) / 2)
	end
	tmp:Destroy()
	return string.format("true-size parade: %d models in %d rows, z %d..%d | %d parts, %d neon, %d triangles | smallest %s %.1f studs, biggest %s %.1f studs | fails: %s",
		#models:GetChildren(), rows, Z0, zMax, parts, neon, tris, items[1].name, items[1].longest, items[#items].name, items[#items].longest, #fails > 0 and table.concat(fails, " | ") or "none")
end
