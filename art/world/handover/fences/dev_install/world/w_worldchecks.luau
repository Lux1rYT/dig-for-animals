-- Fence levels, the world place: patch ServerStorage.WorldGen.WorldChecks in place, 1 hunk(s) (22280/2113638066 becomes 22280/155093611).
-- Expansion2 is gone from the plots (plot space tops out at 20), so each plot has one PlotExpansion marker.
local function ck(s: string): (number, number)
	s = s:gsub("\r\n", "\n")
	local k = 0
	for i = 1, #s do
		k = (k * 31 + string.byte(s, i)) % 2147483647
	end
	return #s, k
end

local m = game:GetService("ServerStorage"):FindFirstChild("WorldGen")
m = m and m:FindFirstChild("WorldChecks")
assert(m and m:IsA("ModuleScript"), "no ServerStorage.WorldGen.WorldChecks: stop and look")
local src = (m :: ModuleScript).Source:gsub("\r\n", "\n")
local c, d = ck(src)
if c == 22280 and d == 155093611 then
	return "ServerStorage.WorldGen.WorldChecks already patched: " .. c .. "/" .. d
end
assert(c == 22280 and d == 2113638066, "ServerStorage.WorldGen.WorldChecks is " .. c .. "/" .. d .. ", not 22280/2113638066: stop and ask")
for _, h in { { [==[
PlotSpawn = 1, PlotExpansion = 2 },]==], [==[
PlotSpawn = 1, PlotExpansion = 1 },]==] } } do
	local i, j = string.find(src, h[1], 1, true)
	assert(i and not string.find(src, h[1], j + 1, true), "a hunk is not there exactly once")
	src = src:sub(1, i - 1) .. h[2] .. src:sub(j + 1)
end
local e, f = ck(src)
assert(e == 22280 and f == 155093611, "the patched text is " .. e .. "/" .. f)
m.Source = src
local g, h = ck(m.Source)
return "ServerStorage.WorldGen.WorldChecks: " .. c .. "/" .. d .. " -> " .. g .. "/" .. h
