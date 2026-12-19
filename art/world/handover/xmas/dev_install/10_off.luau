-- Christmas hand-over, dev place: the switch off, and the hub must be as it was (chunk 00's Surface signature and
-- counts), with nothing left in the world. Then save the place with the switch off.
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

local SS, RS = game:GetService("ServerStorage"), game:GetService("ReplicatedStorage")
local W = workspace.World
local hub = require(SS.WorldXmas.XmasHub) :: any
local off1 = hub.set(false)
local off2 = hub.set(false)
local left = 0
for _, d in W:GetDescendants() do
	if d.Name:match("^Snow_") or d.Name == "Roofs" or d.Name == "_Christmas" or d.Name == "_Test" then left += 1 end
end
return table.concat({
	off1, "again: " .. off2,
	"Surface " .. sig(W.Surface) .. " " .. full(W.Surface) .. "  (want chunk 00's values)",
	"World parts " .. parts(W) .. ", left behind " .. left .. ", Christmas attribute " .. tostring(W:GetAttribute("Christmas")) .. ", Season " .. tostring(RS.WorldAmbience:GetAttribute("Season")),
	"_Christmas parked " .. sig(SS.WorldXmas._Christmas) .. "  (want 2432/25110.698)",
}, "\n")
