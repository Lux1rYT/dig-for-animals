-- Pit wall in dark earth (world chat, 2026-12-18; made by make_wall_chunk.py). Max, through the master chat: "Which ever
-- they want"; picture B: dark earth (84,58,40) with the tile. Patches WorldGen.WorldConfig (Hub.colors.pitWall) and
-- WorldGen.HubBuild (the RimWall bands read it), so a hub rebuild keeps the colour, then recolours the RimWall parts
-- of World.Surface.PitRim in place. Colour only: no part is added, moved, renamed or re-tagged; the tile stays.
-- Can run again: a module already patched and a part already dark earth are left as they are.
local function ck(s: string): (number, number)
	s = s:gsub("\r\n", "\n")
	local k = 0
	for i = 1, #s do
		k = (k * 31 + string.byte(s, i)) % 2147483647
	end
	return #s, k
end
local wg = game:GetService("ServerStorage"):FindFirstChild("WorldGen")
assert(wg, "no ServerStorage.WorldGen: stop and look")
local out = {}
local PATCH = {
	{ name = "WorldConfig", pairs = {
		{ 97915, 480618164, 98183, 394984118 }, -- world
		{ 97859, 902614940, 98127, 1861082745 }, -- dev
	}, hunks = {
		{ [==[
		teaser = Color3.fromRGB(230, 169, 182), -- Blossom Valley's wall: the pit's top 16 studs hint at what is below
]==], [==[
		teaser = Color3.fromRGB(230, 169, 182), -- Blossom Valley's wall: the pit's top 16 studs hint at what is below
		-- the pit's wall under the rim (HubBuild's RimWall bands), dark earth since 2026-12-18 (Max, through the master
		-- chat: "Which ever they want"; picture B, with the tile): a clear step under the dirt floor and the dressing
		pitWall = Color3.fromRGB(84, 58, 40),
]==] },
	} },
	{ name = "HubBuild", pairs = {
		{ 58118, 852830736, 58178, 1846930091 }, -- world
	}, hunks = {
		{ [==[
	local blush = { color = C.teaser, collide = true }]==], [==[
	local blush = { color = C.pitWall or C.teaser, collide = true }]==] },
		{ [==[
	-- the pit wall under it, in the first biome's colour, with our tile]==], [==[
	-- the pit wall under it, in dark earth (pitWall; the first biome's teaser colour before 2026-12-18), with our tile]==] },
	} },
}
for _, p in PATCH do
	local m = wg:FindFirstChild(p.name)
	assert(m and m:IsA("ModuleScript"), "no ServerStorage.WorldGen." .. p.name .. ": stop and look")
	local src = (m :: ModuleScript).Source:gsub("\r\n", "\n")
	local c, d = ck(src)
	local pair
	for _, q in p.pairs do
		if (c == q[1] and d == q[2]) or (c == q[3] and d == q[4]) then pair = q end
	end
	assert(pair, "ServerStorage.WorldGen." .. p.name .. " is " .. c .. "/" .. d .. ", not a known text: stop and ask")
	if c == pair[3] and d == pair[4] then
		table.insert(out, p.name .. " already patched: " .. c .. "/" .. d)
	else
		for _, h in p.hunks do
			local i, j = string.find(src, h[1], 1, true)
			assert(i and not string.find(src, h[1], j + 1, true), p.name .. ": a hunk is not there exactly once")
			src = src:sub(1, i - 1) .. h[2] .. src:sub(j + 1)
		end
		local e, f = ck(src)
		assert(e == pair[3] and f == pair[4], p.name .. ": the patched text is " .. e .. "/" .. f)
		m.Source = src
		local g, h = ck((m :: ModuleScript).Source)
		table.insert(out, p.name .. ": " .. c .. "/" .. d .. " -> " .. g .. "/" .. h)
	end
end
-- the config the hub is built from now gives the new colour (a fresh copy, as require caches a module per session)
local fresh = wg.WorldConfig:Clone()
fresh.Name = "WorldConfig_pitwall_check"
fresh.Parent = wg
local okc, cfg = pcall(require, fresh)
fresh:Destroy()
assert(okc, "WorldConfig does not load: " .. tostring(cfg))
local EARTH, PINK = Color3.fromRGB(84, 58, 40), Color3.fromRGB(230, 169, 182)
assert(cfg.Hub.colors.pitWall == EARTH, "Hub.colors.pitWall is not (84,58,40)")
-- the parts: every RimWall band of the pit rim, pink today
local rim = workspace:FindFirstChild("World") and workspace.World:FindFirstChild("Surface") and workspace.World.Surface:FindFirstChild("PitRim")
assert(rim, "no Workspace.World.Surface.PitRim: stop and look")
local wall, changed, already, tex = {}, 0, 0, 0
for _, q in rim:GetChildren() do
	if q:IsA("BasePart") and q.Name:match("^RimWall") then
		assert(q.Color == PINK or q.Color == EARTH, q:GetFullName() .. " is neither pink nor dark earth: stop and ask")
		table.insert(wall, q)
		for _, t in q:GetChildren() do
			if t:IsA("Texture") then tex += 1 end
		end
	end
end
assert(#wall == 88, "RimWall parts: " .. #wall .. ", not 88: stop and look")
for _, q in wall do
	if q.Color == PINK then
		q.Color = EARTH
		changed += 1
	else
		already += 1
	end
end
table.insert(out, string.format("RimWall parts %d: %d made dark earth, %d already; the tile kept on %d panels", #wall, changed, already, tex))
table.insert(out, "PIT WALL OK")
return table.concat(out, "\n")
