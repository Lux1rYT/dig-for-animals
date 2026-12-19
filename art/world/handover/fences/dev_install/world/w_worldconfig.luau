-- Fence levels, the world place: patch ServerStorage.WorldGen.WorldConfig in place, 1 hunk(s) (97596/1218215252 becomes 97915/480618164).
-- Config.PLOT_EXPANSIONS_MARKED = 1: a hub rebuild marks only Expansion1 (the layout keeps PLOT_EXPANSIONS = 2).
local function ck(s: string): (number, number)
	s = s:gsub("\r\n", "\n")
	local k = 0
	for i = 1, #s do
		k = (k * 31 + string.byte(s, i)) % 2147483647
	end
	return #s, k
end

local m = game:GetService("ServerStorage"):FindFirstChild("WorldGen")
m = m and m:FindFirstChild("WorldConfig")
assert(m and m:IsA("ModuleScript"), "no ServerStorage.WorldGen.WorldConfig: stop and look")
local src = (m :: ModuleScript).Source:gsub("\r\n", "\n")
local c, d = ck(src)
if c == 97915 and d == 480618164 then
	return "ServerStorage.WorldGen.WorldConfig already patched: " .. c .. "/" .. d
end
assert(c == 97596 and d == 1218215252, "ServerStorage.WorldGen.WorldConfig is " .. c .. "/" .. d .. ", not 97596/1218215252: stop and ask")
for _, h in { { [==[
Config.PLOT_EXPANSIONS = 2
]==], [==[
Config.PLOT_EXPANSIONS = 2 -- the room the layout keeps behind each paddock
-- the expansion footprints marked in a plot (stakes, ropes, the PlotExpansion plate). Fence levels (Max, 2026-12-18):
-- a plot holds 20 animals at most, so only Expansion1 ever opens (GameConfig.Plot.expansionAt); Expansion2 is gone.
Config.PLOT_EXPANSIONS_MARKED = 1
]==] } } do
	local i, j = string.find(src, h[1], 1, true)
	assert(i and not string.find(src, h[1], j + 1, true), "a hunk is not there exactly once")
	src = src:sub(1, i - 1) .. h[2] .. src:sub(j + 1)
end
local e, f = ck(src)
assert(e == 97915 and f == 480618164, "the patched text is " .. e .. "/" .. f)
m.Source = src
local g, h = ck(m.Source)
return "ServerStorage.WorldGen.WorldConfig: " .. c .. "/" .. d .. " -> " .. g .. "/" .. h
