"""Writes 01_solidpass_module.luau: a chunk that puts art/world/gen/SolidPass.luau into ServerStorage.WorldGen.SolidPass
with a length/checksum assert (the same form as the pit dressing chunks). Run from art/world/handover/solid_pass."""
import pathlib

here = pathlib.Path(__file__).parent
src = (here / "../../gen/SolidPass.luau").read_bytes().replace(b"\r\n", b"\n").decode("utf-8")
k = 0
for b in src.encode("utf-8"):
    k = (k * 31 + b) % 2147483647
n = len(src.encode("utf-8"))
assert "]====]" not in src
chunk = f'''-- SolidPass: write ServerStorage.WorldGen.SolidPass ({n} characters, checksum {k}). Made by make_module_chunk.py.
local NAME, LEN, SUM = "SolidPass", {n}, {k}
local SOURCE = [====[
{src}]====]
local function ck(s: string): (number, number)
	s = s:gsub("\\r\\n", "\\n")
	local k = 0
	for i = 1, #s do
		k = (k * 31 + string.byte(s, i)) % 2147483647
	end
	return #s, k
end
local a, b = ck(SOURCE)
assert(a == LEN and b == SUM, string.format("the pasted text is %d/%d, the repo's is %d/%d: paste again", a, b, LEN, SUM))
local gen = game:GetService("ServerStorage"):FindFirstChild("WorldGen")
assert(gen, "no ServerStorage.WorldGen: stop and look")
local old = gen:FindFirstChild(NAME)
if old then
	old:Destroy()
end
local m = Instance.new("ModuleScript")
m.Name = NAME
m.Source = SOURCE
m.Parent = gen
local c, d = ck(m.Source)
assert(c == LEN and d == SUM, "written but reads back differently")
return string.format("ServerStorage.WorldGen.%s written: %d/%d", NAME, c, d)
'''
(here / "01_solidpass_module.luau").write_text(chunk, encoding="utf-8", newline="\n")
print(n, k)
