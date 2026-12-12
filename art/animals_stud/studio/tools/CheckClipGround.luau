-- Clip ground check (launch job, 2026-12-09): builds every Catalog animal at its true size in every size tier (Normal and
-- the six others), plays both clips (Idle, Move) frame by frame and measures how far the lowest visible part goes below
-- the GROUND (the build's place, y = 0), not below the animal's own rest pose: a floating or flying animal may dip as long
-- as it stays above the ground. The pose is worked out here, because Edit mode does not apply Motor6D.Transform.
-- Returns a summary and one line per animal and size that goes under: "name|size|clip|studs below|frame|scale".
-- require(ServerStorage.CheckClipGround:Clone())(limit, mutation) ; limit = studs below the ground that count (default
-- 0.05); mutation = build every animal with that mutation too (its added parts: crests, orbit cubes), default none
return function(limit: number?, mutation: string?)
	local LIMIT = limit or 0.05
	local SS = game:GetService("ServerStorage")
	local src = game:GetService("ReplicatedStorage").StudAnimals
	local old = SS:FindFirstChild("_ClipGroundTmp"); if old then old:Destroy() end
	local tmp = src:Clone(); tmp.Name = "_ClipGroundTmp"; tmp.Parent = SS
	local Variants = require(tmp.Variants)
	local Animator = require(tmp.ModelAnimator)
	local catalog = require(tmp.Catalog)
	local names = {}
	for name in catalog do table.insert(names, name) end
	table.sort(names)
	local sizes = { "Normal", "Tiny", "Big", "Huge", "Massive", "Colossal", "Titan" }
	local function lowest(model)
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
	local rows, animalsUnder, worstBySize, fails = {}, {}, {}, {}
	local t0 = os.clock()
	for i, name in names do
		local data = require(tmp.Data[name])
		local clips = require(tmp.Clips[name])
		for _, sz in sizes do
			local ok, m = pcall(Variants.build, data, CFrame.new(0, 0, 0), name, { size = if sz == "Normal" then nil else sz, mutation = mutation })
			if not ok then
				table.insert(fails, name .. "/" .. sz .. ": " .. tostring(m))
			else
				local okc, err = pcall(function()
					local anim = Animator.new(m, data, clips)
					local worst, wClip, wFrame = 0, "", 0
					for _, clip in { "Idle", "Move" } do
						local c = clips.Clips[clip]
						if c then
							anim:Play(clip, true, 0)
							for f = 1, c.Length do
								anim:Step(1 / 30)
								local low = lowest(m)
								if low < worst then worst, wClip, wFrame = low, clip, f end
							end
						end
					end
					if worst < -LIMIT then
						table.insert(rows, string.format("%s|%s|%s|%.2f|%d|%.3f", name, sz, wClip, -worst, wFrame, m:GetAttribute("Scale") or 0))
						animalsUnder[name] = true
						worstBySize[sz] = math.max(worstBySize[sz] or 0, -worst)
					end
				end)
				if not okc then table.insert(fails, name .. "/" .. sz .. " clip: " .. tostring(err)) end
				m:Destroy()
			end
		end
		task.wait()
	end
	tmp:Destroy()
	local n = 0
	for _ in animalsUnder do n += 1 end
	local bySize = {}
	for _, sz in sizes do table.insert(bySize, string.format("%s %.2f", sz, worstBySize[sz] or 0)) end
	local out = { string.format("%d animals x %d sizes in %.1f s: %d animals go more than %.2f studs under the ground in a clip (%d animal-size pairs); %d errors | worst by size: %s",
		#names, #sizes, os.clock() - t0, n, LIMIT, #rows, #fails, table.concat(bySize, ", ")) }
	for _, f in fails do table.insert(out, "ERROR " .. f) end
	for _, r in rows do table.insert(out, r) end
	return table.concat(out, "\n")
end
