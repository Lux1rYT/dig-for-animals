-- The check of the five new mutations (2026-12-02): every animal of the Catalog in Lava, Toxic, Electric, Shadow and
-- Cosmic at all 7 sizes (Tiny to Titan): no build fails, no part below the ground, and no added piece covering more
-- than a quarter of an eye part (EY, IR, WH, SH, PU; orbiting cubes left out, they pass by). Run in two halves, as
-- each takes about 15 s: require(game.ServerStorage.CheckNewMutations:Clone())(1, 58), then (59, 115).
return function(FROM, TO)
	local SS = game:GetService("ServerStorage")
	local old = SS:FindFirstChild("_StudAnimalsTmp"); if old then old:Destroy() end
	local tmp = game:GetService("ReplicatedStorage").StudAnimals:Clone(); tmp.Name = "_StudAnimalsTmp"; tmp.Parent = SS
	local Variants = require(tmp.Variants)
	local catalog = require(tmp.Catalog)
	local names = {}
	for n in catalog do table.insert(names, n) end
	table.sort(names)
	local EYE = { EY = true, IR = true, WH = true, SH = true, PU = true }
	local muts = { "Lava", "Toxic", "Electric", "Shadow", "Cosmic" }
	local sizes = { "Tiny", "Normal", "Big", "Huge", "Massive", "Colossal", "Titan" }
	local builds, fails, under, eyes, t0 = 0, {}, {}, {}, os.clock()
	for i = FROM, math.min(TO, #names) do
		local name = names[i]
		local data = require(tmp.Data[name])
		for _, mu in muts do
			for _, sz in sizes do
				local ok, m = pcall(Variants.build, data, CFrame.new(0, 0, 0), name, { mutation = mu, size = sz })
				builds += 1
				if not ok then table.insert(fails, name .. "/" .. mu .. "/" .. sz .. ": " .. tostring(m)) else
					local eyeParts = {}
					for _, p in m:GetChildren() do if p:IsA("BasePart") and EYE[p.Name] then table.insert(eyeParts, p) end end
					local low, lowName, cover = math.huge, nil, nil
					for _, p in m:GetChildren() do
						if p:IsA("BasePart") and p.Transparency < 1 and not p:GetAttribute("Aura") then
							local cf, s = p.CFrame, p.Size / 2
							local l = cf.Position.Y - (math.abs(cf.XVector.Y) * s.X + math.abs(cf.YVector.Y) * s.Y + math.abs(cf.ZVector.Y) * s.Z)
							if l < low then low, lowName = l, p.Name end
							if not cover and p:GetAttribute("Addon") and p.Name ~= "Orbiter" then
								for _, f in eyeParts do
									local rel = f.CFrame:ToObjectSpace(cf)
									local hx = math.abs(rel.XVector.X) * s.X + math.abs(rel.YVector.X) * s.Y + math.abs(rel.ZVector.X) * s.Z
									local hy = math.abs(rel.XVector.Y) * s.X + math.abs(rel.YVector.Y) * s.Y + math.abs(rel.ZVector.Y) * s.Z
									local hz = math.abs(rel.XVector.Z) * s.X + math.abs(rel.YVector.Z) * s.Y + math.abs(rel.ZVector.Z) * s.Z
									local e = f.Size / 2
									local ox = math.min(rel.X + hx, e.X) - math.max(rel.X - hx, -e.X)
									local oy = math.min(rel.Y + hy, e.Y) - math.max(rel.Y - hy, -e.Y)
									local oz = math.min(rel.Z + hz, e.Z) - math.max(rel.Z - hz, -e.Z)
									if ox > 0 and oy > 0 and oz > 0 and ox * oy * oz > 0.25 * f.Size.X * f.Size.Y * f.Size.Z then
										cover = string.format("%s %s (%.1fx%.1fx%.1f)", p.Name, p.Material.Name, p.Size.X, p.Size.Y, p.Size.Z)
										break
									end
								end
							end
						end
					end
					if low < -0.06 then table.insert(under, string.format("%s/%s/%s %s %.2f", name, mu, sz, tostring(lowName), low)) end
					if cover then table.insert(eyes, name .. "/" .. mu .. "/" .. sz .. ": " .. cover) end
					m:Destroy()
				end
			end
		end
		task.wait()
	end
	tmp:Destroy()
	local out = { string.format("animals %d-%d: %d builds in %.1f s: %d failed, %d with a part under the ground, %d with an added part covering an eye", FROM, math.min(TO, #names), builds, os.clock() - t0, #fails, #under, #eyes) }
	for i, f in fails do if i <= 10 then table.insert(out, "FAIL " .. f) end end
	for i, u in under do if i <= 20 then table.insert(out, "UNDER " .. u) end end
	for i, e in eyes do if i <= 30 then table.insert(out, "EYE " .. e) end end
	return table.concat(out, "\n")
end
