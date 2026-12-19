-- Fence levels, dev place: READ ONLY. Run first; it changes nothing. Run it again after the save.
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
local function parts(root: Instance): number
	local n = 0
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then n += 1 end
	end
	return n
end

local CS = game:GetService("CollectionService")
local SS = game:GetService("ServerStorage")
local W = workspace:FindFirstChild("World")
assert(W and W:FindFirstChild("Surface"), "no Workspace.World.Surface: wrong place?")
local out = {}
local function src(m: Instance?): string
	if not m then return "missing" end
	local a, b = ck((m :: ModuleScript).Source)
	return a .. "/" .. b
end
table.insert(out, "Surface " .. sig(W.Surface) .. ", parts in World " .. parts(W) .. ", Christmas " .. tostring(W:GetAttribute("Christmas")))
for _, plot in W.Surface.Plots:GetChildren() do
	local tagged, posts, bays, exp, ropes, stakes = 0, 0, 0, {}, 0, 0
	for _, d in plot:GetDescendants() do
		if CS:HasTag(d, "PlotFence") then tagged += 1 end
		if d:GetAttribute("Prop") == "FencePost" then posts += 1 elseif d:GetAttribute("Prop") == "FenceRails" then bays += 1 end
		local e = string.match(d.Name, "^Expansion(%d+)$")
		if e then exp[#exp + 1] = e end
		if string.match(d.Name, "^Expansion%d+Rope") then ropes += 1 end
		if string.match(d.Name, "^Expansion%d+Stake") then stakes += 1 end
	end
	table.sort(exp)
	table.insert(out, string.format("%s: fence parts %d post / %d bay, PlotFence tagged %d, expansions {%s}, ropes %d, stakes %d, FenceLevel %s",
		plot.Name, posts, bays, tagged, table.concat(exp, ","), ropes, stakes, tostring(plot:FindFirstChild("FenceLevel") ~= nil)))
end
local wg = SS:FindFirstChild("WorldGen")
table.insert(out, "WorldGen.PlotFences " .. src(wg and wg:FindFirstChild("PlotFences")) .. "  (after: 30284/1405185123)")
table.insert(out, "WorldGen.WorldChecks " .. src(wg and wg:FindFirstChild("WorldChecks")) .. "  (before: 21105/231143933, after: 21105/1524075366)")
table.insert(out, "WorldGen.WorldConfig " .. src(wg and wg:FindFirstChild("WorldConfig")) .. "  (before: 97540/1523554092, after: 97859/902614940)")
table.insert(out, "WorldGen.HubBuild " .. src(wg and wg:FindFirstChild("HubBuild")) .. "  (before: 57874/1054863030, after: 58118/852830736)")
local pc = SS:FindFirstChild("PropKitCode")
table.insert(out, "PropKitCode.PropKitData_FenceLevelsKit " .. src(pc and pc:FindFirstChild("PropKitData_FenceLevelsKit")) .. "  (after: 21809/1592398559), PropKitSetup " .. src(pc and pc:FindFirstChild("PropKitSetup")))
local pk = SS:FindFirstChild("PropKit")
local kits = {}
if pk then for _, c in pk:GetChildren() do table.insert(kits, c.Name .. "(" .. #c:GetChildren() .. ")") end end
table.insert(out, "PropKit: " .. table.concat(kits, ", "))
local pf = SS:FindFirstChild("PlotFences")
local lv = {}
if pf then for _, c in pf:GetChildren() do table.insert(lv, c.Name .. (c:GetAttribute("StandIn") and "(STAND-IN)" or "")) end end
table.sort(lv)
table.insert(out, "PlotFences " .. (if pf then "{" .. table.concat(lv, ", ") .. "}" else "missing"))
table.insert(out, "HttpEnabled " .. tostring(game:GetService("HttpService").HttpEnabled) .. " (leave it as it is)")
return table.concat(out, "\n")
