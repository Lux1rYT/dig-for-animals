-- Christmas hand-over, dev place: add Ambience.seasons.Winter to both BiomeAmbience copies
-- (ReplicatedStorage.WorldAmbience, which the game reads, and ServerStorage.WorldGen, the editor's copy). The only
-- change is one block (1528 characters, checksum 949382419) put before the last line, "return Ambience": 18580/585622705 becomes
-- 20108/1664663493, the repo's gen/BiomeAmbience.luau. The chunk then requires the old and the new text and compares every
-- value outside `seasons`, so the launch lighting is shown to be the same.
local BLOCK = [==[
-- Seasons: looks laid over the Surface preset at the hub only (the biomes keep their own light), as SkyLight's event
-- looks are; a key left out keeps the Surface value. The season in force is the `Season` attribute of
-- ReplicatedStorage.WorldAmbience (nil: none), which XmasHub.set sets. The game's AmbienceController reads it (game
-- code's port; the world chat's hand-over asks for it), and a running sky event's look mixes over the season's.
-- Winter (Christmas update, live 2026-12-24; world chat 2026-12-12): Max's whole-bowl snow is near white, so the
-- day light comes down and cools (exposure -0.2, a lower warm sun), a soft cool haze sets the hills back, and bloom
-- starts lower so the Christmas set's Neon bulbs and star glow. The Snowfall event's look (SkyLight.events.Snowfall)
-- goes over it during the event. Status: tuned by eye in the world place over the snowed hub (2026-12-12, desktop).
Ambience.seasons = {
	Winter = {
		lighting = {
			ClockTime = 14.6,
			Brightness = 2.4,
			Ambient = Color3.fromRGB(136, 144, 168),
			OutdoorAmbient = Color3.fromRGB(162, 172, 198),
			ColorShift_Top = Color3.fromRGB(255, 228, 198),
			ExposureCompensation = -0.2,
			ShadowSoftness = 0.3,
		},
		atmosphere = { Density = 0.3, Offset = 0.15, Color = Color3.fromRGB(206, 220, 240), Decay = Color3.fromRGB(140, 160, 205), Glare = 0.15, Haze = 0.6 },
		grade = { Contrast = 0.14, Saturation = 0.18, TintColor = Color3.fromRGB(246, 249, 255) },
		bloom = { Intensity = 0.55, Size = 26, Threshold = 1.2 },
	},
}

]==]
local function ck(s: string): (number, number)
	s = s:gsub("\r\n", "\n")
	local k = 0
	for i = 1, #s do
		k = (k * 31 + string.byte(s, i)) % 2147483647
	end
	return #s, k
end

local OLD_LEN, OLD_SUM, NEW_LEN, NEW_SUM = 18580, 585622705, 20108, 1664663493
local a, b = ck(BLOCK)
assert(a == 1528 and b == 949382419, "the pasted block is " .. a .. "/" .. b .. ": paste again")
local TAIL = "return Ambience\n"
local seen = {}
local function same(x: any, y: any, path: string, diffs: { string })
	if typeof(x) ~= typeof(y) then
		table.insert(diffs, path .. ": " .. typeof(x) .. " vs " .. typeof(y))
	elseif type(x) == "function" then
		return -- code: the text outside the block is unchanged (checked by the checksums)
	elseif type(x) == "table" then
		if seen[x] then return end
		seen[x] = true
		for k, v in x do same(v, y[k], path .. "." .. tostring(k), diffs) end
		for k in y do if x[k] == nil then table.insert(diffs, path .. "." .. tostring(k) .. ": new") end end
	elseif x ~= y then
		table.insert(diffs, path .. ": " .. tostring(x) .. " vs " .. tostring(y))
	end
end
local lines = {}
local SS, RS = game:GetService("ServerStorage"), game:GetService("ReplicatedStorage")
for _, m in { RS.WorldAmbience:FindFirstChild("BiomeAmbience"), SS.WorldGen:FindFirstChild("BiomeAmbience") } do
	assert(m and m:IsA("ModuleScript"), "a BiomeAmbience copy is missing: stop and look")
	local src = (m :: ModuleScript).Source:gsub("\r\n", "\n")
	local c, d = ck(src)
	if c == NEW_LEN and d == NEW_SUM then
		table.insert(lines, m:GetFullName() .. " already has the seasons: " .. c .. "/" .. d)
		continue
	end
	assert(c == OLD_LEN and d == OLD_SUM, m:GetFullName() .. " is " .. c .. "/" .. d .. ", not the copy of 2026-12-17: stop and ask")
	assert(src:sub(-#TAIL - 2) == "\n\n" .. TAIL, "the copy does not end with 'return Ambience'")
	local new = src:sub(1, #src - #TAIL) .. BLOCK .. TAIL
	local e, f = ck(new)
	assert(e == NEW_LEN and f == NEW_SUM, "the new text is " .. e .. "/" .. f)
	local oldCopy, newCopy = m:Clone(), m:Clone()
	newCopy.Source = new
	local A, B = require(oldCopy) :: any, require(newCopy) :: any
	assert(B.seasons and B.seasons.Winter and A.seasons == nil, "seasons.Winter not found in the new text")
	local diffs = {}
	for k, v in A do same(v, B[k], k, diffs) end
	for k in B do if A[k] == nil and k ~= "seasons" then table.insert(diffs, k .. ": new") end end
	assert(#diffs == 0, "values differ outside seasons: " .. table.concat(diffs, "; "))
	m.Source = new
	local g, h = ck(m.Source)
	table.insert(lines, m:GetFullName() .. ": " .. c .. "/" .. d .. " -> " .. g .. "/" .. h .. ", nothing else differs (all values compared)")
end
return table.concat(lines, "\n")
