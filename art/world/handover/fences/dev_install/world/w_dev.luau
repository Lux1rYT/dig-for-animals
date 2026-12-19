-- Fence levels, the world place: patch ServerStorage.WorldGen.Dev in place, 1 hunk(s) (21270/217678825 becomes 21297/1992649195).
-- PlotFences (and XmasRoofs, missing since the roof snow) join the module list the file server loads.
local function ck(s: string): (number, number)
	s = s:gsub("\r\n", "\n")
	local k = 0
	for i = 1, #s do
		k = (k * 31 + string.byte(s, i)) % 2147483647
	end
	return #s, k
end

local m = game:GetService("ServerStorage"):FindFirstChild("WorldGen")
m = m and m:FindFirstChild("Dev")
assert(m and m:IsA("ModuleScript"), "no ServerStorage.WorldGen.Dev: stop and look")
local src = (m :: ModuleScript).Source:gsub("\r\n", "\n")
local c, d = ck(src)
if c == 21297 and d == 1992649195 then
	return "ServerStorage.WorldGen.Dev already patched: " .. c .. "/" .. d
end
assert(c == 21270 and d == 217678825, "ServerStorage.WorldGen.Dev is " .. c .. "/" .. d .. ", not 21270/217678825: stop and ask")
for _, h in { { [==[
"XmasDressing", "XmasHub", "Dev" }]==], [==[
"XmasDressing", "XmasRoofs", "XmasHub", "PlotFences", "Dev" }]==] } } do
	local i, j = string.find(src, h[1], 1, true)
	assert(i and not string.find(src, h[1], j + 1, true), "a hunk is not there exactly once")
	src = src:sub(1, i - 1) .. h[2] .. src:sub(j + 1)
end
local e, f = ck(src)
assert(e == 21297 and f == 1992649195, "the patched text is " .. e .. "/" .. f)
m.Source = src
local g, h = ck(m.Source)
return "ServerStorage.WorldGen.Dev: " .. c .. "/" .. d .. " -> " .. g .. "/" .. h
