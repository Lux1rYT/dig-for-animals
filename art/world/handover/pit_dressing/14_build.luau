-- Pit dressing meshes: build World.Surface.PitDressing from ServerStorage.PropKit.PitKit with WorldGen.PitDressing v7.1
-- (32129/781085962, chunk 11), then check it. Re-running replaces only its own folder. To put the part version back:
-- PitDressing.build(world, { parts = true }).
local function ck(s: string): (number, number)
	s = s:gsub("\r\n", "\n")
	local k = 0
	for i = 1, #s do
		k = (k * 31 + string.byte(s, i)) % 2147483647
	end
	return #s, k
end

local SS = game:GetService("ServerStorage")
local m = SS.WorldGen:FindFirstChild("PitDressing")
assert(m, "no ServerStorage.WorldGen.PitDressing: stop and look")
local g, h = ck((m :: ModuleScript).Source)
assert(g == 32129 and h == 781085962, "WorldGen.PitDressing is " .. g .. "/" .. h .. ", not v7.1 32129/781085962: run chunk 11 first")
assert(SS:FindFirstChild("PropKit") and SS.PropKit:FindFirstChild("PitKit"), "no ServerStorage.PropKit.PitKit: run chunk 13 first")
local fresh = (m :: ModuleScript):Clone()
fresh.Name = "PitDressing_run"
fresh.Parent = SS
local ok, P = pcall(require, fresh)
fresh:Destroy()
assert(ok, "require failed: " .. tostring(P))
local world = workspace:FindFirstChild("World")
local built = P.build(world)
assert(string.find(built, "meshes from ServerStorage.PropKit.PitKit", 1, true), "did not build from the kit: " .. built)
local lines, faults = P.check(world)
local out = { "ServerStorage.WorldGen.PitDressing " .. g .. "/" .. h, built }
for _, l in lines do
	table.insert(out, l)
end
table.insert(out, #faults == 0 and "PIT DRESSING OK" or ("FAULTS:\n" .. table.concat(faults, "\n")))
return table.concat(out, "\n")
