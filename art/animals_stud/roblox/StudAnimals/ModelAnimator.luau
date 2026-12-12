-- ModelAnimator: plays the Blender clips (<Name>Clips) on a model built by ModelBuild. Client side: call :Step(dt) every frame.
-- Clip key = { frame, {qx,qy,qz,qw per bone..., rootX, rootY, rootZ}, {sx,sy,sz per bone}? }
-- The third table (scale) is optional: Shark "Inflate" and every Kraken clip use it. Scale is inherited down the bone
-- chain (like Blender / three.js): Motor6D.C0 offsets, Weld offsets and Part sizes are multiplied by the accumulated scale.
local Animator = {}
Animator.__index = Animator

-- GROUND LOCK (launch fix, 2026-12-09). The placeholder clips (art/animals_stud/clips.py) pitch bodies, bob roots and
-- swing limbs without looking at the ground, so about 60 animals pushed feet, tails or wings under it; the size tiers
-- (longer wings, tails and tentacles at Huge and up) pushed more. On the first build of a species at a size and mutation,
-- every key of every clip is posed on that very model and its lowest visible part measured (also half-way to each
-- neighbouring key, because keys are blended); Step then lifts the root by just enough that nothing goes below the
-- floor: the ground under the model, or its rest pose's own lowest point if it was designed lower. A floating or flying
-- animal keeps its bob as long as it stays above the ground. Clip scale tables (the Shark's Inflate) are not measured.
-- Animator.GroundLock = false turns it off (to compare). The table is cached per clips module, size, mutation and scale.
Animator.GroundLock = true
local LIFTS = setmetatable({}, { __mode = "k" })

-- the chain of joints (parents first) with their fixed offsets, and every visible part as the joint part it rides on
-- (through its welds) plus its fixed offset from it, so that posing a part is one multiply
local function rig(self, model: Model)
	local joints, onJoint = {}, { [model.PrimaryPart] = true }
	for _, bone in self.Order do
		local m = self.Motors[bone]
		if m then
			table.insert(joints, { bone, m.Part0, m.Part1, m.C0, m.C1:Inverse() })
			onJoint[m.Part1] = true
		end
	end
	local parts = {}
	for _, p in model:GetChildren() do
		if p:IsA("BasePart") and p ~= model.PrimaryPart and p.Transparency < 1 and not p:GetAttribute("Aura") then
			local off, q, depth = CFrame.identity, p, 0
			while q and not onJoint[q] do
				local w = q:FindFirstChildOfClass("Weld")
				depth += 1
				if not w or not w.Part0 or depth > 8 then
					q = nil
				else
					off = w.C0 * w.C1:Inverse() * off
					q = w.Part0
				end
			end
			if q then
				table.insert(parts, { q, off, p.Size / 2 })
			end
		end
	end
	return joints, parts
end

-- the lowest visible part (Y in the Root part's space) with the bones turned by pose (bone -> Transform)
local function lowestPart(root: BasePart, joints, parts, pose)
	local world = { [root] = CFrame.identity }
	for _, j in joints do
		local p0 = world[j[2]]
		if p0 then
			world[j[3]] = p0 * j[4] * (pose[j[1]] or CFrame.identity) * j[5]
		end
	end
	local low = math.huge
	for _, r in parts do
		local base = world[r[1]]
		if base then
			local cf, s = base * r[2], r[3]
			local y = cf.Y - (math.abs(cf.XVector.Y) * s.X + math.abs(cf.YVector.Y) * s.Y + math.abs(cf.ZVector.Y) * s.Z)
			if y < low then
				low = y
			end
		end
	end
	return low
end

local function blend(a, b, u)
	local pose = {}
	for bone, cf in a do
		pose[bone] = cf:Lerp(b[bone], u)
	end
	return pose
end

-- lift per key per clip for this model: how far the root must rise so the lowest part stays on the floor
local function groundLifts(self, model: Model, clips, size: number)
	local byClips = LIFTS[clips]
	if not byClips then
		byClips = {}
		LIFTS[clips] = byClips
	end
	local key = string.format("%s|%s|%.4f", tostring(model:GetAttribute("Size")), tostring(model:GetAttribute("Mutation")), size)
	if byClips[key] then
		return byClips[key]
	end
	local root = model.PrimaryPart
	local joints, parts = rig(self, model)
	local floor = math.min(0, lowestPart(root, joints, parts, {}))
	local out = {}
	for name, clip in self.Clips do
		local keys, low = clip.Keys, {}
		for i, k in keys do
			low[i] = lowestPart(root, joints, parts, k[2])
		end
		local mid = {} -- half-way between key i and i + 1 (keys are blended, so the low point can fall between them)
		for i = 1, #keys - 1 do
			mid[i] = lowestPart(root, joints, parts, blend(keys[i][2], keys[i + 1][2], 0.5))
		end
		local lifts = {}
		for i in keys do
			local worst = math.min(low[i], mid[i - 1] or math.huge, mid[i] or math.huge)
			lifts[i] = math.max(0, floor - worst)
		end
		out[name] = lifts
	end
	byClips[key] = out
	return out
end

function Animator.new(model: Model, data, clips)
	local self = setmetatable({}, Animator)
	self.Fps = data.Fps or 30
	self.Motors, self.Parent, self.Welds = {}, {}, {}
	for _, m in model:WaitForChild("Joints"):GetChildren() do
		self.Motors[m.Name] = m
		local par = m:GetAttribute("Parent")
		self.Parent[m.Name] = (par ~= "" and par) or nil
	end
	-- welds per bone (to scale parts). Parts added by a mutation or a size tier are welded to another part, not to a
	-- bone part ("B_..."), and are left alone here; they follow the part they sit on.
	for _, p in model:GetChildren() do
		local w = p:IsA("BasePart") and p:FindFirstChildOfClass("Weld")
		if w and w.Part0 and string.sub(w.Part0.Name, 1, 2) == "B_" then
			local bone = string.sub(w.Part0.Name, 3)
			self.Welds[bone] = self.Welds[bone] or {}
			table.insert(self.Welds[bone], w)
		end
	end
	-- parts a mutation or a size tier added (crystals, crowns, tufts), by the body part they sit on, so they grow and
	-- move with that part when a clip scales it (Kraken, the Shark's Inflate). Turning hubs are left to Variants.update.
	self.Riders = {}
	for _, p in model:GetChildren() do
		local w = p:IsA("BasePart") and p:FindFirstChildOfClass("Weld")
		if w and w.Part0 and w.Part0 ~= model.PrimaryPart and string.sub(w.Part0.Name, 1, 2) ~= "B_" and p:GetAttribute("Speed") == nil then
			self.Riders[w.Part0] = self.Riders[w.Part0] or {}
			table.insert(self.Riders[w.Part0], { weld = w, c0 = w.C0, size = p.Size })
		end
	end
	self.Order = clips.Bones -- parents before children
	local n = #self.Order
	-- The clips move the root in studs of the animal at scale 1. A bigger or smaller build (ModelBuild sets Scale)
	-- hops and steps that much further, or a Huge animal would barely leave the ground and a Tiny one would fly.
	local size = model:GetAttribute("Scale") or 1
	self.Clips = {}
	for name, clip in clips.Clips do
		local keys = {}
		for i, k in clip.Keys do
			local v, sc, pose, scale = k[2], k[3], {}, nil
			for b, bone in self.Order do
				local o = (b - 1) * 4
				pose[bone] = CFrame.new(0, 0, 0, v[o + 1], v[o + 2], v[o + 3], v[o + 4])
			end
			local r = n * 4
			pose[self.Order[1]] = CFrame.new(v[r + 1] * size, v[r + 2] * size, v[r + 3] * size) * pose[self.Order[1]] -- root carries translation
			if sc then
				scale = {}
				for b, bone in self.Order do
					local o = (b - 1) * 3
					scale[bone] = Vector3.new(sc[o + 1], sc[o + 2], sc[o + 3])
				end
			end
			keys[i] = { k[1], pose, scale }
		end
		self.Clips[name] = { Length = clip.Length, Keys = keys }
	end
	self.Time, self.Speed = 0, 1
	self.Scale = {} -- current local scale per bone
	self.Applied = {} -- last accumulated scale written to parts
	-- ground lock: the lift per key, and "up" in the root joint's Transform space
	self.Lift, self.Lifts = 0, nil
	if Animator.GroundLock and self.Motors[self.Order[1]] then
		self.Lifts = groundLifts(self, model, clips, size)
		self.Up = self.Motors[self.Order[1]].C0.Rotation:Inverse() * Vector3.yAxis
	end
	return self
end

local function sample(keys, frame)
	for i = 1, #keys - 1 do
		local a, b = keys[i], keys[i + 1]
		if frame <= b[1] then
			return a, b, math.clamp((frame - a[1]) / (b[1] - a[1]), 0, 1), i, i + 1
		end
	end
	local last = keys[#keys]
	return last, last, 0, #keys, #keys
end

-- returns the clip duration in seconds
function Animator:Play(name: string, loop: boolean, fade: number?)
	local snap, snapS = {}, {}
	for bone, m in self.Motors do
		snap[bone] = m.Transform
		snapS[bone] = self.Scale[bone] or Vector3.one
	end
	self.From, self.FromS, self.Fade, self.FadeT = snap, snapS, fade or 0.2, 0
	self.FromLift = self.Lift or 0
	self.Name, self.Clip, self.Loop, self.Time = name, self.Clips[name], loop, 0
	return self.Clip.Length / self.Fps
end

function Animator:Frame()
	return self.Time * self.Fps
end

function Animator:_applyScale()
	local acc = {}
	for _, bone in self.Order do
		local par = self.Parent[bone]
		local pacc = par and acc[par] or Vector3.one
		acc[bone] = pacc * (self.Scale[bone] or Vector3.one)
		local last = self.Applied[bone]
		if not last or (last - acc[bone]).Magnitude > 1e-3 then
			self.Applied[bone] = acc[bone]
			local m = self.Motors[bone]
			m.C0 = CFrame.new(m:GetAttribute("BaseC0") * pacc)
			for _, w in self.Welds[bone] or {} do
				local p = w.Part1
				w.C0 = CFrame.new(w:GetAttribute("BaseOffset") * acc[bone]) * w.C0.Rotation
				p.Size = p:GetAttribute("BaseSize") * acc[bone] -- exact for uniform scale (all clips use uniform or axis-aligned)
				local riders = self.Riders[p]
				if riders then
					local k = (acc[bone].X + acc[bone].Y + acc[bone].Z) / 3
					for _, r in riders do
						r.weld.C0 = CFrame.new(r.c0.Position * k) * r.c0.Rotation
						r.weld.Part1.Size = r.size * k
					end
				end
			end
		end
	end
end

function Animator:Step(dt: number)
	local clip = self.Clip
	if not clip then
		return
	end
	self.Time += dt * self.Speed
	local frame = self.Time * self.Fps
	if frame >= clip.Length then
		if self.Loop then
			frame %= clip.Length
			self.Time = frame / self.Fps
		else
			frame = clip.Length
		end
	end
	local a, b, u, ia, ib = sample(clip.Keys, frame)
	self.FadeT += dt
	local f = if self.Fade > 0 then math.min(self.FadeT / self.Fade, 1) else 1
	local scaled = false
	for bone, m in self.Motors do
		local cf = a[2][bone]:Lerp(b[2][bone], u)
		m.Transform = if f < 1 then self.From[bone]:Lerp(cf, f) else cf
		local s = Vector3.one
		if a[3] and b[3] then
			s = a[3][bone]:Lerp(b[3][bone], u)
		end
		if f < 1 then
			s = self.FromS[bone]:Lerp(s, f)
		end
		if (s - (self.Scale[bone] or Vector3.one)).Magnitude > 1e-4 then
			scaled = true
		end
		self.Scale[bone] = s
	end
	if scaled then
		self:_applyScale()
	end
	-- ground lock: raise the root by the keys' lift, blended like the pose
	local lifts = self.Lifts and self.Lifts[self.Name]
	if lifts then
		local lift =(lifts[ia] or 0) + ((lifts[ib] or 0) - (lifts[ia] or 0)) * u
		if f < 1 then
			lift = self.FromLift + (lift - self.FromLift) * f
		end
		self.Lift = lift
		if lift > 0 then
			local root = self.Motors[self.Order[1]]
			root.Transform = CFrame.new(self.Up * lift) * root.Transform
		end
	end
end

return Animator
