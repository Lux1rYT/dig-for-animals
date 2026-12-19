-- Christmas hand-over, dev place: READ ONLY. Run first; it changes nothing.
-- Expected (dev place file of 2026-12-17 15:31 and the world place): Surface 5379/83377.355; both BiomeAmbience
-- copies 18580/585622705; PropKitSetup 16374/987753994 and PropKitData_HubV2 19499/1870148592 in PropKitCode; no WorldXmas,
-- no PropKit.Xmas, no Xmas modules in WorldGen; World's Christmas attribute nil. Anything else: stop and look.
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
local out = {}
local W = workspace:FindFirstChild("World")
assert(W and W:FindFirstChild("Surface"), "no Workspace.World.Surface: wrong place?")
local function src(m: Instance?): string
	if not m then return "missing" end
	local a, b = ck((m :: ModuleScript).Source)
	return a .. "/" .. b
end
table.insert(out, "Surface " .. sig(W.Surface) .. " " .. full(W.Surface) .. "  (want 5379/83377.355)")
table.insert(out, "parts in World " .. parts(W) .. ", Christmas attribute " .. tostring(W:GetAttribute("Christmas")))
local wa = RS:FindFirstChild("WorldAmbience")
table.insert(out, "WorldAmbience.BiomeAmbience " .. src(wa and wa:FindFirstChild("BiomeAmbience")) .. ", Season " .. tostring(wa and wa:GetAttribute("Season")) .. "  (want 18580/585622705, nil)")
local wg = SS:FindFirstChild("WorldGen")
table.insert(out, "WorldGen.BiomeAmbience " .. src(wg and wg:FindFirstChild("BiomeAmbience")) .. "  (want 18580/585622705)")
table.insert(out, "WorldGen Xmas modules: " .. src(wg and wg:FindFirstChild("XmasDressing")) .. ", " .. src(wg and wg:FindFirstChild("XmasRoofs")) .. ", " .. src(wg and wg:FindFirstChild("XmasHub")) .. "  (want missing x3)")
local pc = SS:FindFirstChild("PropKitCode")
table.insert(out, "PropKitCode: PropKitSetup " .. src(pc and pc:FindFirstChild("PropKitSetup")) .. ", PropKitData_HubV2 " .. src(pc and pc:FindFirstChild("PropKitData_HubV2")) .. ", PropKitData_Xmas " .. src(pc and pc:FindFirstChild("PropKitData_Xmas")))
local pk = SS:FindFirstChild("PropKit")
local kits = {}
if pk then for _, c in pk:GetChildren() do table.insert(kits, c.Name .. "(" .. #c:GetChildren() .. ")") end end
table.insert(out, "PropKit: " .. table.concat(kits, ", ") .. "  (want no Xmas)")
table.insert(out, "WorldXmas " .. tostring(SS:FindFirstChild("WorldXmas") ~= nil) .. "  (want false)")
table.insert(out, "HttpEnabled " .. tostring(game:GetService("HttpService").HttpEnabled) .. " (leave it as it is)")
return table.concat(out, "\n")
