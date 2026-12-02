-- Photo scenes at true size for the vault note: rebuilt from scratch every run (Workspace.PhotoSet is only this).
return function()
	local SS = game:GetService("ServerStorage")
	local src = game:GetService("ReplicatedStorage").StudAnimals
	local oldTmp = SS:FindFirstChild("_StudAnimalsTmp"); if oldTmp then oldTmp:Destroy() end
	local tmp = src:Clone(); tmp.Name = "_StudAnimalsTmp"; tmp.Parent = SS
	local Variants = require(tmp.Variants)
	for _, n in { "PhotoSet", "VariantsDemo" } do
		local o = workspace:FindFirstChild(n)
		if o then o:Destroy() end
	end
	task.wait()
	local set = Instance.new("Folder"); set.Name = "PhotoSet"; set.Parent = workspace
	local FACES = { "TopSurface", "BottomSurface", "FrontSurface", "BackSurface", "LeftSurface", "RightSurface" }
	local function block(name, size, cf, color, material)
		local b = Instance.new("Part"); b.Name = name; b.Anchored = true; b.Size = size; b.CFrame = cf; b.Color = color
		b.Material = material or Enum.Material.SmoothPlastic
		for _, f in FACES do (b :: any)[f] = Enum.SurfaceType.Smooth end
		b.CanCollide, b.CanQuery, b.CanTouch = false, false, false
		b.Parent = set
		return b
	end
	local function label(text, pos, size, maxDistance, color)
		local a = block("Label", Vector3.one * 0.2, CFrame.new(pos), Color3.new(1, 1, 1)); a.Transparency = 1
		local g = Instance.new("BillboardGui"); g.Size = UDim2.fromOffset(420, 70); g.MaxDistance = maxDistance or 400; g.LightInfluence = 0
		local t = Instance.new("TextLabel"); t.BackgroundTransparency = 1; t.Size = UDim2.fromScale(1, 1); t.Text = text
		t.TextColor3 = color or Color3.new(1, 1, 1); t.TextStrokeTransparency = 0; t.TextStrokeColor3 = Color3.fromRGB(24, 28, 40)
		t.FontFace = Font.new("rbxasset://fonts/families/FredokaOne.json"); t.TextSize = size or 20; t.Parent = g
		g.Parent = a
	end
	-- a blocky player 5.5 studs tall; cf = where it stands and which way it looks (LookVector)
	local function player(cf, withLabel)
		local fig = Instance.new("Model"); fig.Name = "PlayerSize"
		local function part(name, size, pos, color)
			local b = block(name, size, cf * CFrame.new(pos), color); b.Parent = fig
		end
		local skin, shirt, trousers, ink = Color3.fromRGB(245, 205, 48), Color3.fromRGB(13, 105, 172), Color3.fromRGB(75, 151, 75), Color3.fromRGB(30, 30, 36)
		part("LegL", Vector3.new(1.05, 2.2, 1.05), Vector3.new(-0.55, 1.1, 0), trousers)
		part("LegR", Vector3.new(1.05, 2.2, 1.05), Vector3.new(0.55, 1.1, 0), trousers)
		part("Torso", Vector3.new(2.15, 2.1, 1.1), Vector3.new(0, 3.25, 0), shirt)
		part("ArmL", Vector3.new(1.0, 2.1, 1.0), Vector3.new(-1.6, 3.25, 0), skin)
		part("ArmR", Vector3.new(1.0, 2.1, 1.0), Vector3.new(1.6, 3.25, 0), skin)
		part("Head", Vector3.new(1.3, 1.2, 1.3), Vector3.new(0, 4.9, 0), skin)
		part("EyeL", Vector3.new(0.18, 0.3, 0.06), Vector3.new(-0.28, 5.02, -0.66), ink)
		part("EyeR", Vector3.new(0.18, 0.3, 0.06), Vector3.new(0.28, 5.02, -0.66), ink)
		part("Mouth", Vector3.new(0.6, 0.1, 0.06), Vector3.new(0, 4.62, -0.66), ink)
		fig.Parent = set
		if withLabel ~= false then label("Player\n1.5 m", cf.Position + Vector3.new(0, 6.8, 0), 17, 400, Color3.fromRGB(255, 226, 120)) end
	end
	local built, fails = 0, {}
	-- an animal standing at pos, looking along `look` (a flat direction); returns its size
	local function animal(name, pos, look, o, caption)
		local data = require(tmp.Data[name])
		local cf = CFrame.lookAt(pos, pos + look)
		local ok, m = pcall(Variants.build, data, cf, name, o or {})
		if not ok then table.insert(fails, name .. ": " .. tostring(m)); return Vector3.zero end
		m.Parent = set
		built += 1
		local box, size = m:GetBoundingBox()
		if o and o.centre then
			m:PivotTo(m:GetPivot() + Vector3.new(pos.X - box.Position.X, 0, pos.Z - box.Position.Z))
		end
		if caption ~= false then
			local t = Variants.trueSize(data)
			local text = caption or (Variants.describe(m) .. "\n" .. Variants.realSizeText(data))
			label(text, pos + Vector3.new(0, size.Y + 1.5 + size.Y * 0.06, 0), 18, 400)
		end
		return size
	end
	block("Backdrop", Vector3.new(1, 90, 520), CFrame.new(215, 45, -20), Color3.fromRGB(96, 170, 226))

	-- A) hero: the T-Rex in profile at its true size, a player and two small animals by its feet. Camera from -x.
	animal("TRex", Vector3.new(192, 0, -150), Vector3.new(0, 0, -1), {}, "T-Rex\n12 m long, true size")
	player(CFrame.lookAt(Vector3.new(180, 0, -158), Vector3.new(120, 0, -158)))
	animal("Fox", Vector3.new(179, 0, -151), Vector3.new(-1, 0, -0.3))
	animal("Bunny", Vector3.new(178.5, 0, -164), Vector3.new(-1, 0, 0.3))

	-- B) one fox in the four size tiers of the game, at true size
	local z = -92
	player(CFrame.lookAt(Vector3.new(190, 0, z), Vector3.new(120, 0, z)))
	z += 7
	for _, tier in { { "Tiny", "Tiny Fox\nx0.6" }, { "Normal", "Fox\nNormal" }, { "Big", "Big Fox\nx1.4" }, { "Huge", "Huge Fox\nx2" } } do
		local s = animal("Fox", Vector3.new(190, 0, z), Vector3.new(-1, 0, 0), { size = tier[1] }, tier[2])
		z += math.max(s.X, s.Z) * 0.5 + 6
	end

	-- C) one fox in every mutation, at true size
	z = -40
	player(CFrame.lookAt(Vector3.new(190, 0, z), Vector3.new(120, 0, z)))
	z += 6
	for _, mu in { "None", "Muddy", "Frozen", "Golden", "Neon", "Diamond", "Rainbow" } do
		animal("Fox", Vector3.new(190, 0, z), Vector3.new(-1, 0, 0), { mutation = mu }, mu == "None" and "Fox" or mu)
		z += 6
	end
	-- ... and three bigger animals in a mutation each
	z += 6
	animal("Tiger", Vector3.new(190, 0, z), Vector3.new(-1, 0, 0), { mutation = "Golden" }); z += 14
	animal("Mammoth", Vector3.new(186, 0, z), Vector3.new(-1, 0, 0), { mutation = "Frozen" }); z += 20
	animal("Triceratops", Vector3.new(182, 0, z), Vector3.new(-1, 0, 0), { mutation = "Diamond" }); z += 22

	-- D) a plot of the game (64 x 48 studs inside its fence) with a true-size T-Rex on it, and a second one with a Huge T-Rex
	local function plot(cx, cz, text)
		block("Plot", Vector3.new(64, 0.3, 48), CFrame.new(cx, 0.15, cz), Color3.fromRGB(226, 196, 132))
		for _, e in { { 0, -24.5, 66, 1 }, { 0, 24.5, 66, 1 }, { -32.5, 0, 1, 48 }, { 32.5, 0, 1, 48 } } do
			block("Fence", Vector3.new(e[3], 2.2, e[4]), CFrame.new(cx + e[1], 1.1, cz + e[2]), Color3.fromRGB(250, 250, 250))
		end
		label(text, Vector3.new(cx, 3.5, cz + 31), 20, 600, Color3.fromRGB(255, 226, 120))
	end
	plot(-120, -150, "One plot: 64 x 48 studs")
	animal("TRex", Vector3.new(-120, 0.3, -146), Vector3.new(-1, 0, 0), { centre = true }, "T-Rex, true size\n43 studs long")
	player(CFrame.lookAt(Vector3.new(-138, 0.3, -136), Vector3.new(-138, 0.3, 300)), false)
	animal("Fox", Vector3.new(-132, 0.3, -134), Vector3.new(0, 0, 1), {}, false)
	plot(-20, -150, "The same plot")
	animal("TRex", Vector3.new(-20, 0.3, -146), Vector3.new(-1, 0, 0), { size = "Huge", centre = true }, "Huge T-Rex (x2)\n90 studs long")
	player(CFrame.lookAt(Vector3.new(-44, 0.3, -131), Vector3.new(-44, 0.3, 300)), false)

	-- E) the smallest animals at their minimum size, beside a player (real size on each label)
	z = 104
	player(CFrame.lookAt(Vector3.new(190, 0, z), Vector3.new(120, 0, z)))
	z += 5
	for _, name in { "Bee", "Hummingbird", "MoonMouse", "GoldenHamster", "Seahorse", "Hedgehog", "Bunny", "BlackCat", "Fox" } do
		local data = require(tmp.Data[name])
		local s = animal(name, Vector3.new(190, 0, z), Vector3.new(-1, 0, 0), { centre = true }, (data.Title or name) .. "\n" .. (string.match(Variants.realSizeText(data), "^(.-) %a+ in real life") or Variants.realSizeText(data)) .. " in life")
		z += math.max(s.Z, 3) + 2.6
	end

	tmp:Destroy()
	return string.format("photo set: %d animals built | fails: %s", built, #fails > 0 and table.concat(fails, " | ") or "none")
end
