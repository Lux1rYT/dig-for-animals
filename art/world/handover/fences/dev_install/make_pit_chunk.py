# Writes 09_pitdressing.luau: puts gen/PitDressing.luau into ServerStorage.WorldGen.PitDressing (checksum-checked),
# builds World.Surface.PitDressing from a fresh copy of the module (no require cache) and returns its check.
import pathlib, sys
here = pathlib.Path(__file__).resolve().parent
src = (here / "../../../gen/PitDressing.luau").resolve().read_text(encoding="utf-8").replace("\r\n", "\n")
assert "]==]" not in src
def ck(s):
    k = 0
    for b in s.encode("utf-8"):
        k = (k * 31 + b) % 2147483647
    return len(s.encode("utf-8")), k
n, k = ck(src)
chunk = f'''-- Pit dressing (2026-12-18): ServerStorage.WorldGen.PitDressing ({n}/{k}), then build World.Surface.PitDressing and check it.
-- Visual only (no collision, no query, no touch, no scripts, no tags). Re-running replaces only its own folder.
local function ck(s: string): (number, number)
	s = s:gsub("\\r\\n", "\\n")
	local k = 0
	for i = 1, #s do
		k = (k * 31 + string.byte(s, i)) % 2147483647
	end
	return #s, k
end
local SRC = [==[{src}]==]
local a, b = ck(SRC)
assert(a == {n} and b == {k}, "the pasted source is " .. a .. "/" .. b .. ", not {n}/{k}")
local wg = game:GetService("ServerStorage"):FindFirstChild("WorldGen")
assert(wg, "no ServerStorage.WorldGen: stop and look")
local m = wg:FindFirstChild("PitDressing")
local note
if m then
	local c, d = ck((m :: ModuleScript).Source)
	assert(c == {n} and d == {k}, "ServerStorage.WorldGen.PitDressing is " .. c .. "/" .. d .. ", not {n}/{k}: stop and ask")
	note = "module already there"
else
	m = Instance.new("ModuleScript")
	m.Name = "PitDressing"
	m.Source = SRC
	m.Parent = wg
	note = "module written"
end
local g, h = ck((m :: ModuleScript).Source)
local fresh = (m :: ModuleScript):Clone()
fresh.Name = "PitDressing_run"
fresh.Parent = game:GetService("ServerStorage")
local ok, P = pcall(require, fresh)
fresh:Destroy()
assert(ok, "require failed: " .. tostring(P))
local built = P.build(workspace:FindFirstChild("World"))
local lines, faults = P.check(workspace:FindFirstChild("World"))
local out = {{ "ServerStorage.WorldGen.PitDressing " .. g .. "/" .. h .. " (" .. note .. ")", built }}
for _, l in lines do
	table.insert(out, l)
end
table.insert(out, #faults == 0 and "PIT DRESSING OK" or ("FAULTS:\\n" .. table.concat(faults, "\\n")))
return table.concat(out, "\\n")
'''
(here / "09_pitdressing.luau").write_text(chunk, encoding="utf-8", newline="\n")
cn, ckk = ck(chunk)
print("module", n, k, "chunk 09_pitdressing", cn, ckk)
