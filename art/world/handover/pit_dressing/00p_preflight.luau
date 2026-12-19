-- Pit dressing meshes, dev place: READ ONLY. Run first; it changes nothing. Run it again after the save.
local function ck(s: string): (number, number)
	s = s:gsub("\r\n", "\n")
	local k = 0
	for i = 1, #s do
		k = (k * 31 + string.byte(s, i)) % 2147483647
	end
	return #s, k
end
local function sig(root: Instance): string
	local n, s = 0, 0
	for _, d in root:GetDescendants() do
		n += 1
		if d:IsA("BasePart") then
			local p = d.Position
			s += p.X * 0.37 + p.Y * 0.11 + p.Z * 0.53 + d.Size.X + d.Size.Y * 0.7 + d.Size.Z * 0.3 + d.Color.R * 3 + d.Color.G * 5 + d.Color.B * 7
		end
	end
	return string.format("%d/%.3f", n, s)
end
local SS = game:GetService("ServerStorage")
local W = workspace:FindFirstChild("World")
assert(W and W:FindFirstChild("Surface"), "no Workspace.World.Surface: wrong place?")
local out = {}
local function src(m: Instance?): string
	if not m then
		return "missing"
	end
	local a, b = ck((m :: ModuleScript).Source)
	return a .. "/" .. b
end
local nParts = 0
for _, d in W:GetDescendants() do
	if d:IsA("BasePart") then
		nParts += 1
	end
end
table.insert(out, "Surface " .. sig(W.Surface) .. ", parts in World " .. nParts)
local f = W.Surface:FindFirstChild("PitDressing")
if f then
	local p, e, mp = 0, 0, 0
	for _, d in f:GetDescendants() do
		if d:IsA("BasePart") then
			p += 1
			if d:IsA("MeshPart") then
				mp += 1
			end
		elseif d:IsA("ParticleEmitter") then
			e += 1
		end
	end
	table.insert(out, string.format("PitDressing folder: %s, %s, %d parts (%d meshes), %d emitters", tostring(f:GetAttribute("Version")), tostring(f:GetAttribute("Source") or "parts"), p, mp, e))
else
	table.insert(out, "PitDressing folder: missing")
end
local wg = SS:FindFirstChild("WorldGen")
table.insert(out, "WorldGen.PitDressing " .. src(wg and wg:FindFirstChild("PitDressing")) .. "  (v6 21663/466460595, v7.1 32129/781085962)")
table.insert(out, "WorldGen.WorldConfig " .. src(wg and wg:FindFirstChild("WorldConfig")) .. ", HubBuild " .. src(wg and wg:FindFirstChild("HubBuild")) .. ", WorldChecks " .. src(wg and wg:FindFirstChild("WorldChecks")))
local pc = SS:FindFirstChild("PropKitCode")
table.insert(out, "PropKitCode.PropKitData_PitKit " .. src(pc and pc:FindFirstChild("PropKitData_PitKit")) .. "  (7770/135639273), PropKitSetup " .. src(pc and pc:FindFirstChild("PropKitSetup")))
local pk = SS:FindFirstChild("PropKit")
local kits = {}
if pk then
	for _, c in pk:GetChildren() do
		table.insert(kits, c.Name .. "(" .. #c:GetChildren() .. ")")
	end
end
table.insert(out, "PropKit: " .. table.concat(kits, ", "))
local stray = {}
for _, c in SS:GetChildren() do
	if c.Name == "PitDressing_run" or c.Name:sub(1, 1) == "_" then
		table.insert(stray, c.Name)
	end
end
table.insert(out, "leftovers in ServerStorage: " .. (if #stray > 0 then table.concat(stray, ", ") else "none") .. "; World._Test " .. tostring(W:FindFirstChild("_Test") ~= nil))
table.insert(out, "HttpEnabled " .. tostring(game:GetService("HttpService").HttpEnabled) .. " (leave it as it is)")
return table.concat(out, "\n")
