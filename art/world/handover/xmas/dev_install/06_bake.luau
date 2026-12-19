-- Christmas hand-over, dev place: bake the set (caps, fence lights, tree, gifts, roof snow) into
-- ServerStorage.WorldXmas._Christmas with the switch off, and install the switch as ServerStorage.WorldXmas.XmasHub.
-- Expected (world place, 2026-12-18): "baked and parked: 449 caps, 156 lights, 4 placed (2432 instances); roof snow:
-- 12 roofs, 57 faces, 189 parts, 259 instances", no FAULTS; _Christmas 2432/25110.698, without Roofs 2173/20375.746;
-- ROOF SNOW OK: 11 stations and the tower, 189 parts, 57 stud textures; installed XmasHub 10688/469182456.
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
assert(W:GetAttribute("Christmas") == nil, "the switch is on: stop and look")
local before = sig(W.Surface)
local XmasHub = require(SS.WorldGen.XmasHub) :: any
local report = XmasHub.bake({ hubData = require(SS.PropKitCode.PropKitData_HubV2) })
local inst = XmasHub.install()
local X = SS.WorldXmas._Christmas
local check = (require(SS.WorldGen.XmasRoofs) :: any).check(X, W.Surface)
local a, b = ck((SS.WorldXmas.XmasHub :: ModuleScript).Source)
return table.concat({
	report,
	inst .. ": " .. a .. "/" .. b .. "  (want 10688/469182456)",
	"_Christmas " .. sig(X) .. "  (want 2432/25110.698)",
	"without Roofs " .. sig(X, X:FindFirstChild("Roofs")) .. "  (want 2173/20375.746)",
	check,
	"Surface unchanged by the bake: " .. tostring(sig(W.Surface) == before) .. " (" .. sig(W.Surface) .. ")",
}, "\n")
