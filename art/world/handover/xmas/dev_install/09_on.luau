-- Christmas hand-over, dev place: the switch on, with the expected report, cost and a repeat call.
-- Expected: "christmas on: 262 ground parts, 72 bunting parts, dressing in (449 caps, 156 lights, 4 placed, 189 roof
-- parts), season Winter"; the second call reports 0 ground parts and 0 bunting parts; World parts +1,284.
local function ck(s: string): (number, number)
	s = s:gsub("\r\n", "\n")
	local k = 0
	for i = 1, #s do
		k = (k * 31 + string.byte(s, i)) % 2147483647
	end
	return #s, k
end
local function sig(root: Instance, skip: Instance?): string
	local n, s = 0, 0
	for _, d in root:GetDescendants() do
		if skip and (d == skip or d:IsDescendantOf(skip)) then
			continue
		end
		n += 1
		if d:IsA("BasePart") then
			local p = d.Position
			s += p.X * 0.37 + p.Y * 0.11 + p.Z * 0.53 + d.Size.X + d.Size.Y * 0.7 + d.Size.Z * 0.3 + d.Color.R * 3 + d.Color.G * 5 + d.Color.B * 7
		end
	end
	return string.format("%d/%.3f", n, s)
end
local function full(root: Instance): string
	local t, sh, col, at = 0, 0, 0, 0
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then
			t += d.Transparency
			if d.CastShadow then sh += 1 end
			if d.CanCollide then col += 1 end
		end
		for _ in d:GetAttributes() do at += 1 end
	end
	return string.format("T%.2f sh%d col%d attrs%d", t, sh, col, at)
end
local function parts(root: Instance): number
	local n = 0
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then n += 1 end
	end
	return n
end

local SS = game:GetService("ServerStorage")
local W = workspace.World
local before = parts(W)
local hub = require(SS.WorldXmas.XmasHub) :: any
local on1 = hub.set(true)
local on2 = hub.set(true)
local after = parts(W)
local roofs = W._Christmas:FindFirstChild("Roofs")
return table.concat({ on1, "again: " .. on2, string.format("World parts %d -> %d (+%d, want +1284); roof parts %d", before, after, after - before, roofs and parts(roofs) or 0) }, "\n")
