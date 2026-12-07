-- CheckAnimals for the imaginary-animal sample: builds each animal in ReplicatedStorage.StudAnimals_Sample with the place's
-- own StudAnimals (Variants, ModelAnimator, VariantConfig) in every mutation and size, looks for parts under the ground,
-- and steps both clips (the pose is worked out here, because Edit mode does not apply Motor6D.Transform). Same lists and
-- limits as CheckAnimals. Changes nothing in the place: the builds and the temporary module copies are destroyed.
return function()
	local SS = game:GetService("ServerStorage")
	local RS = game:GetService("ReplicatedStorage")
	local old = SS:FindFirstChild("_StudSampleTmp"); if old then old:Destroy() end
	local tmp = RS.StudAnimals:Clone(); tmp.Name = "_StudSampleTmp"; tmp.Parent = SS
	local sample = RS.StudAnimals_Sample:Clone(); sample.Name = "Sample"; sample.Parent = tmp
	local Variants = require(tmp.Variants)
	local Animator = require(tmp.ModelAnimator)
	local catalog = require(sample.Catalog)
	local names = {}
	for name in catalog do table.insert(names, name) end
	table.sort(names)
	local muts = { "None", "Muddy", "Frozen", "Golden", "Neon", "Diamond", "Rainbow", "Lava", "Toxic", "Electric", "Shadow", "Cosmic", "Silver", "Ruby" }
	local sizes = { "Tiny", "Big", "Huge", "Massive", "Colossal", "Titan" }
	local function lows(model)
		local body, added, worst = math.huge, math.huge, nil
		for _, p in model:GetDescendants() do
			if p:IsA("BasePart") and p.Transparency < 1 and not p:GetAttribute("Aura") then
				local cf, s = p.CFrame, p.Size / 2
				local low = cf.Position.Y - (math.abs(cf.XVector.Y) * s.X + math.abs(cf.YVector.Y) * s.Y + math.abs(cf.ZVector.Y) * s.Z)
				if p:GetAttribute("Addon") or p:GetAttribute("Glint") or p:GetAttribute("Tier") then
					if low < added then added = low; worst = p.Name end
				else
					body = math.min(body, low)
				end
			end
		end
		return body, added, worst
	end
	local function posed(model)
		local world = { [model.PrimaryPart] = model.PrimaryPart.CFrame }
		local motors = model.Joints:GetChildren()
		local left, guard = #motors, 0
		while left > 0 and guard < 64 do
			guard += 1
			for _, m in motors do
				if not world[m.Part1] and world[m.Part0] then
					world[m.Part1] = world[m.Part0] * m.C0 * m.Transform * m.C1:Inverse()
					left -= 1
				end
			end
		end
		local function cfOf(p, depth)
			if world[p] then return world[p] end
			local w = p:FindFirstChildOfClass("Weld")
			if not w or not w.Part0 or depth > 8 then return p.CFrame end
			local cf = cfOf(w.Part0, depth + 1) * w.C0 * w.C1:Inverse()
			world[p] = cf
			return cf
		end
		local low = math.huge
		for _, p in model:GetChildren() do
			if p:IsA("BasePart") and p.Transparency < 1 and not p:GetAttribute("Aura") then
				local cf, s = cfOf(p, 0), p.Size / 2
				low = math.min(low, cf.Position.Y - (math.abs(cf.XVector.Y) * s.X + math.abs(cf.YVector.Y) * s.Y + math.abs(cf.ZVector.Y) * s.Z))
			end
		end
		return low
	end
	local builds, fails, under, bodyUnder, clipErrors, sink = 0, {}, {}, {}, {}, {}
	local steps, stepTime, longestOver, info = 0, 0, {}, {}
	local maxStuds = require(tmp.VariantConfig).TrueSize.maxStuds
	local t0 = os.clock()
	for _, name in names do
		local data = require(sample.Data[name])
		local parts, neon, partsMax = 0, 0, 0
		for _, mu in muts do
			local ok, m = pcall(Variants.build, data, CFrame.new(0, 0, 0), name, { mutation = mu })
			builds += 1
			if not ok then table.insert(fails, name .. "/" .. mu .. ": " .. tostring(m)) else
				local b, a, w = lows(m)
				if b < -0.06 then table.insert(bodyUnder, string.format("%s/%s %.2f", name, mu, b)) end
				if a < -0.06 then table.insert(under, string.format("%s/%s %s %.2f", name, mu, tostring(w), a)) end
				local n = 0
				for _, p in m:GetDescendants() do if p:IsA("BasePart") and p.Transparency < 1 then n += 1 end end
				partsMax = math.max(partsMax, n)
				if mu == "None" then
					for _, p in m:GetChildren() do
						if p:IsA("BasePart") and p.Transparency < 1 then
							parts += 1
							if p.Material == Enum.Material.Neon then neon += 1 end
						end
					end
					local okc, err = pcall(function()
						local anim = Animator.new(m, data, require(sample.Clips[name]))
						local rest, worst = posed(m), 0
						for _, clip in { "Idle", "Move" } do
							anim:Play(clip, true, 0)
							for _ = 1, 30 do
								local c0 = os.clock()
								anim:Step(1 / 20)
								stepTime += os.clock() - c0; steps += 1
								worst = math.min(worst, posed(m) - rest)
							end
						end
						if worst < -0.15 then table.insert(sink, { name, worst }) end
					end)
					if not okc then table.insert(clipErrors, name .. ": " .. tostring(err)) end
				end
				m:Destroy()
			end
		end
		local szText = {}
		for _, sz in sizes do
			local ok, m = pcall(Variants.build, data, CFrame.new(0, 0, 0), name, { size = sz })
			builds += 1
			if not ok then table.insert(fails, name .. "/" .. sz .. ": " .. tostring(m)) else
				local b, a, w = lows(m)
				if b < -0.06 then table.insert(bodyUnder, string.format("%s/%s %.2f", name, sz, b)) end
				if a < -0.06 then table.insert(under, string.format("%s/%s %s %.2f", name, sz, tostring(w), a)) end
				local s = data.Size * m:GetAttribute("Scale")
				local longest = math.max(s.X, s.Y, s.Z)
				local t = Variants.trueSize(data)
				local trueLongest = math.max(data.Size.X, data.Size.Y, data.Size.Z) * t.scale
				if maxStuds and longest > math.max(maxStuds, trueLongest) + 0.01 then table.insert(longestOver, string.format("%s/%s %.1f", name, sz, longest)) end
				table.insert(szText, string.format("%s %.1f", sz, longest))
				m:Destroy()
			end
		end
		local t = Variants.trueSize(data)
		table.insert(info, string.format("%s: %d visible parts at Normal (%d Neon), most in any look %d | true scale %.3f, longest %.1f studs | %s",
			name, parts, neon, partsMax, t.scale, math.max(data.Size.X, data.Size.Y, data.Size.Z) * t.scale, table.concat(szText, ", ")))
		task.wait()
	end
	tmp:Destroy()
	table.sort(sink, function(a, b) return a[2] < b[2] end)
	local worst = {}
	for i = 1, math.min(6, #sink) do table.insert(worst, string.format("%s %.2f", sink[i][1], sink[i][2])) end
	local out = { string.format("%d animals, %d builds in %.1f s: %d failed, %d body under ground, %d added part under ground, %d over the size limit",
			#names, builds, os.clock() - t0, #fails, #bodyUnder, #under, #longestOver),
		string.format("clips: %d animator steps, %.3f ms a step, %d errors, %d animals sink more than 0.15 studs (worst: %s)",
			steps, 1000 * stepTime / math.max(steps, 1), #clipErrors, #sink, table.concat(worst, ", ")) }
	for _, l in info do table.insert(out, l) end
	for _, f in fails do table.insert(out, "FAIL " .. f) end
	for _, f in clipErrors do table.insert(out, "CLIP " .. f) end
	for i, u in bodyUnder do if i <= 20 then table.insert(out, "BODY " .. u) end end
	for i, u in under do if i <= 30 then table.insert(out, "ADDED " .. u) end end
	for i, u in longestOver do if i <= 20 then table.insert(out, "OVER " .. u) end end
	return table.concat(out, "\n")
end
