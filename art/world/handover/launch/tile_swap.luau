--!strict
-- Wall tiles onto the group's image ids (world chat, 2026-12-12).
-- Status: run 2026-12-12 with Max's group ids (soft 117411626774989, strong 133616514301746), game code's go given.
--   Dev place: dry run, then apply: 2,154 textures (World soft 1,471, strong 665; WorldKit soft 18), 2 config strings,
--   0 left on an old id under World and WorldKit; 1 left alone (ServerStorage.DevCopy_WorldTest). WorldChecks after:
--   ALL CHECKS PASS, self-test 8/8. Saved.
--   World place: 2,155 textures (World soft 1,472), 2 config strings, 0 left. Saved.
--
-- Why: the wall tiles' two images were uploaded on 2026-11-30 to Max's own account. A game owned by the group SlopLab
-- may not show them, so every Texture that uses them must point at the group's re-upload before staging.
--
-- Where it runs: the Studio command bar (or execute_luau), Edit mode, in the dev place
-- build/DigForAnimalsDev-World.rbxl. Only with game code's go: it is the dev place's only writer.
-- The same script also runs in the world place art/world/studio/DigForAnimals_World.rbxl.
--
-- How:
--   1. Put Max's two image ids (not decal ids) in NEW_SOFT and NEW_STRONG.
--      Soft is tile_overlay_v002.png. Strong is tile_overlay_strong_v002.png.
--   2. Run once with APPLY = false (a dry run). It prints what it would change, and changes nothing.
--   3. Run again with APPLY = true. It records one undo step ("Wall tiles to SlopLab ids").
--   4. Then: Dev.run("checks", true), and save the place.
--
-- What it changes, with APPLY = true:
--   - Texture and Decal instances under Workspace.World and ReplicatedStorage.WorldKit (counted 2026-12-12 in the dev
--     place: soft 1,471 in World and 18 in WorldKit; strong 665 in World; 2,154 in all). Only the image id changes.
--   - The two id strings in ServerStorage.WorldGen.WorldConfig's source (Config.Tile.soft and .strong), so a later
--     Dev.run builds with the group's ids. The repo's art/world/gen/WorldConfig.luau gets the same two lines.
-- What it leaves alone, and only reports:
--   - every other place that holds an old id (game code's GameConfig.FloorLooks overlay fallback and its spec are game
--     code's files; ServerStorage.DevCopy_WorldTest is a dev copy).

local NEW_SOFT = 0 -- image id of tile_overlay_v002.png under SlopLab
local NEW_STRONG = 0 -- image id of tile_overlay_strong_v002.png under SlopLab
local APPLY = false

local OLD_SOFT = "127401899957214"
local OLD_STRONG = "112640579730049"

local ChangeHistoryService = game:GetService("ChangeHistoryService")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

assert(NEW_SOFT > 0 and NEW_STRONG > 0, "put both new image ids in NEW_SOFT and NEW_STRONG first")
assert(NEW_SOFT ~= NEW_STRONG, "the two new ids are the same: one of them is wrong")
assert(
	tostring(NEW_SOFT) ~= OLD_SOFT and tostring(NEW_STRONG) ~= OLD_STRONG,
	"a new id equals an old one: nothing to swap"
)

local map = {
	[OLD_SOFT] = "rbxassetid://" .. tostring(NEW_SOFT),
	[OLD_STRONG] = "rbxassetid://" .. tostring(NEW_STRONG),
}

local function oldIdOf(image: string): string?
	local digits = string.match(image, "(%d+)%s*$")
	if digits and map[digits] then
		return digits
	end
	return nil
end

local roots = {}
local world = workspace:FindFirstChild("World")
assert(world, "no Workspace.World: wrong place?")
table.insert(roots, world)
local kit = ReplicatedStorage:FindFirstChild("WorldKit")
if kit then
	table.insert(roots, kit)
end

-- 1. Find the textures to change.
local todo: { Instance } = {}
local counts: { [string]: number } = {}
for _, root in ipairs(roots) do
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("Texture") or d:IsA("Decal") then
			local old = oldIdOf((d :: any).Texture)
			if old then
				table.insert(todo, d)
				local key = root.Name .. " " .. (old == OLD_SOFT and "soft" or "strong")
				counts[key] = (counts[key] or 0) + 1
			end
		end
	end
end

-- 2. The config module's two lines.
local worldGen = ServerStorage:FindFirstChild("WorldGen")
local configModule = worldGen and worldGen:FindFirstChild("WorldConfig")
local configHits = 0
if configModule and configModule:IsA("ModuleScript") then
	for old in pairs(map) do
		local _, n = string.gsub(configModule.Source, "rbxassetid://" .. old, "")
		configHits += n
	end
end

-- 3. Everything else that still holds an old id (reported, never changed).
local elsewhere: { string } = {}
local inRoots: { [Instance]: boolean } = {}
for _, d in ipairs(todo) do
	inRoots[d] = true
end
for _, d in ipairs(game:GetDescendants()) do
	local ok, hit = pcall(function()
		if d:IsA("Texture") or d:IsA("Decal") then
			return not inRoots[d] and oldIdOf((d :: any).Texture) ~= nil
		elseif d:IsA("LuaSourceContainer") and d ~= configModule then
			local src = (d :: any).Source :: string
			return string.find(src, OLD_SOFT, 1, true) ~= nil or string.find(src, OLD_STRONG, 1, true) ~= nil
		end
		return false
	end)
	if ok and hit then
		table.insert(elsewhere, d:GetFullName())
	end
end

local lines = { APPLY and "TILE SWAP (apply)" or "TILE SWAP (dry run, nothing changed)" }
for key, n in pairs(counts) do
	table.insert(lines, string.format("  %s: %d", key, n))
end
table.insert(lines, string.format("  textures in all: %d", #todo))
table.insert(lines, string.format("  WorldGen.WorldConfig id strings: %d (expect 2)", configHits))
table.insert(lines, string.format("  left alone, still on an old id: %d", #elsewhere))
for i = 1, math.min(#elsewhere, 20) do
	table.insert(lines, "    " .. elsewhere[i])
end

if APPLY then
	local recording = ChangeHistoryService:TryBeginRecording("Wall tiles to SlopLab ids")
	for i, d in ipairs(todo) do
		local old = oldIdOf((d :: any).Texture) :: string
		(d :: any).Texture = map[old]
		if i % 1000 == 0 then
			task.wait()
		end
	end
	if configModule and configModule:IsA("ModuleScript") then
		local src = configModule.Source
		for old, new in pairs(map) do
			src = string.gsub(src, "rbxassetid://" .. old, new)
		end
		configModule.Source = src
	end
	if recording then
		ChangeHistoryService:FinishRecording(recording, Enum.FinishRecordingOperation.Commit)
	end
	-- Check: nothing under the roots is left on an old id.
	local left = 0
	for _, root in ipairs(roots) do
		for _, d in ipairs(root:GetDescendants()) do
			if (d:IsA("Texture") or d:IsA("Decal")) and oldIdOf((d :: any).Texture) then
				left += 1
			end
		end
	end
	table.insert(lines, string.format("  after: textures still on an old id under World and WorldKit: %d (expect 0)", left))
end

local report = table.concat(lines, "\n")
print(report)
return report
