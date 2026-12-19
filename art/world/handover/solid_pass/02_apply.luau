-- SolidPass, dev place: add the props' unseen collision boxes and check them (after 01). Re-running removes and
-- remakes only its own boxes. To undo: require(ServerStorage.WorldGen.SolidPass).clear(workspace.World.Surface).
local function ck(s: string): (number, number)
	s = s:gsub("\r\n", "\n")
	local k = 0
	for i = 1, #s do
		k = (k * 31 + string.byte(s, i)) % 2147483647
	end
	return #s, k
end
local SS = game:GetService("ServerStorage")
local m = SS.WorldGen:FindFirstChild("SolidPass")
assert(m, "no ServerStorage.WorldGen.SolidPass: run chunk 01 first")
local g, h = ck((m :: ModuleScript).Source)
assert(g == 19345 and h == 772865103, "WorldGen.SolidPass is " .. g .. "/" .. h .. ", not 19345/772865103: run chunk 01 again")
local fresh = (m :: ModuleScript):Clone()
fresh.Name = "SolidPass_run"
fresh.Parent = SS
local ok, S = pcall(require, fresh)
fresh:Destroy()
assert(ok, "require failed: " .. tostring(S))
local surface = workspace.World.Surface
local summary = S.apply(surface)
local faults, lines = S.check(surface)
local n = 0
for _, d in workspace.World:GetDescendants() do
	if d:IsA("BasePart") then
		n += 1
	end
end
return summary .. "\n" .. table.concat(lines, "\n") .. "\nparts in World " .. n .. "\n" .. (if faults == 0 then "SOLID PASS OK" else "SOLID PASS FAULTS")
