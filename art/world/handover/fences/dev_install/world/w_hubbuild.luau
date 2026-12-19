-- Fence levels, the world place: patch ServerStorage.WorldGen.HubBuild in place, 2 hunk(s) (57874/1054863030 becomes 58118/852830736).
-- a hub rebuild marks one expansion and tags today's fence PlotFence (PlotFences.tagTemplate).
local function ck(s: string): (number, number)
	s = s:gsub("\r\n", "\n")
	local k = 0
	for i = 1, #s do
		k = (k * 31 + string.byte(s, i)) % 2147483647
	end
	return #s, k
end

local m = game:GetService("ServerStorage"):FindFirstChild("WorldGen")
m = m and m:FindFirstChild("HubBuild")
assert(m and m:IsA("ModuleScript"), "no ServerStorage.WorldGen.HubBuild: stop and look")
local src = (m :: ModuleScript).Source:gsub("\r\n", "\n")
local c, d = ck(src)
if c == 58118 and d == 852830736 then
	return "ServerStorage.WorldGen.HubBuild already patched: " .. c .. "/" .. d
end
assert(c == 57874 and d == 1054863030, "ServerStorage.WorldGen.HubBuild is " .. c .. "/" .. d .. ", not 57874/1054863030: stop and ask")
for _, h in { { [==[
	-- two marked expansion footprints behind the paddock
	for e = 1, cfg.PLOT_EXPANSIONS do]==], [==[
	-- the marked expansion footprints behind the paddock (one since the fence levels, 2026-12-18)
	for e = 1, cfg.PLOT_EXPANSIONS_MARKED or cfg.PLOT_EXPANSIONS do]==] }, { [==[
	plots(root, cfg, L, kit)
	local stations = Kit.folder(root, "Stations")]==], [==[
	plots(root, cfg, L, kit)
	-- fence levels (2026-12-18): today's fence and its bunting tagged PlotFence, so game code can hide them under a level
	require(script.Parent.PlotFences).tagTemplate(root)
	local stations = Kit.folder(root, "Stations")]==] } } do
	local i, j = string.find(src, h[1], 1, true)
	assert(i and not string.find(src, h[1], j + 1, true), "a hunk is not there exactly once")
	src = src:sub(1, i - 1) .. h[2] .. src:sub(j + 1)
end
local e, f = ck(src)
assert(e == 58118 and f == 852830736, "the patched text is " .. e .. "/" .. f)
m.Source = src
local g, h = ck(m.Source)
return "ServerStorage.WorldGen.HubBuild: " .. c .. "/" .. d .. " -> " .. g .. "/" .. h
