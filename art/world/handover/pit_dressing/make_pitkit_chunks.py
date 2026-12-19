# Makes the pit dressing swap's chunks 12-14 (world chat, 2026-12-18). Run from art/world:
#   py -B handover/pit_dressing/make_pitkit_chunks.py
# 12_kit_data.luau  writes ServerStorage.PropKitCode.PropKitData_PitKit (props_stud/studio/PropKitData_PitKit.luau)
# 13_kit.luau       makes ServerStorage.PropKit.PitKit from the SlopLab ids (asset_ids.json, block "pit"), then checks it
# 14_build.luau     builds World.Surface.PitDressing from the kit with WorldGen.PitDressing v7.1, then checks it
# Chunk 11 (PitDressing v6 -> v7.1) comes from make_pitmesh_chunk.py. Order: 00, 12, 13, 11, 14, then 06, 06b, the walks.
import json
import os

HERE = os.path.dirname(os.path.abspath(__file__))
WORLD = os.path.normpath(os.path.join(HERE, "..", ".."))


def read(rel):
    return open(os.path.join(WORLD, rel), "rb").read().replace(b"\r\n", b"\n").decode("utf-8")


def ck(text):
    k = 0
    b = text.encode("utf-8")
    for x in b:
        k = (k * 31 + x) % 2147483647
    return len(b), k


def long(text):
    assert "]==]" not in text and "[==[" not in text
    return "[==[\n" + text + "]==]"


CK = """local function ck(s: string): (number, number)
	s = s:gsub("\\r\\n", "\\n")
	local k = 0
	for i = 1, #s do
		k = (k * 31 + string.byte(s, i)) % 2147483647
	end
	return #s, k
end
"""

V7 = ck(read("gen/PitDressing.luau"))


def write(name, text):
    p = os.path.join(HERE, name)
    open(p, "w", encoding="utf-8", newline="\n").write(text)
    n, s = ck(text)
    print(f"{name}: {n}/{s}")


def main():
    data = read("props_stud/studio/PropKitData_PitKit.luau")
    dn, ds = ck(data)
    write("12_kit_data.luau", f"""-- Pit dressing meshes: write ServerStorage.PropKitCode.PropKitData_PitKit ({dn} characters, checksum {ds}).
local NAME, LEN, SUM = "PropKitData_PitKit", {dn}, {ds}
local SOURCE = {long(data)}
{CK}
local a, b = ck(SOURCE)
assert(a == LEN and b == SUM, string.format("the pasted text is %d/%d, the repo's is %d/%d: paste again", a, b, LEN, SUM))
local parent = game:GetService("ServerStorage"):FindFirstChild("PropKitCode")
assert(parent, "no ServerStorage.PropKitCode: stop and look")
local old = parent:FindFirstChild(NAME)
if old then
	local c, d = ck((old :: ModuleScript).Source)
	assert(c == LEN and d == SUM, string.format("ServerStorage.PropKitCode.%s is already there (%d/%d), not the repo's: stop and ask", NAME, c, d))
	return string.format("ServerStorage.PropKitCode.%s already there, unchanged: %d/%d", NAME, c, d)
end
local m = Instance.new("ModuleScript")
m.Name = NAME
m.Source = SOURCE
m.Parent = parent
local c, d = ck(m.Source)
assert(c == LEN and d == SUM, "written but reads back differently")
return string.format("ServerStorage.PropKitCode.%s written: %d/%d", NAME, c, d)
""")

    block = json.load(open(os.path.join(WORLD, "props_stud/studio/asset_ids.json"), encoding="utf-8"))["pit"]
    ids, image = block["kits"]["PitKit"], block["image"]
    rows = "\n".join(f'\t{k} = "{v}",' for k, v in sorted(ids.items()))
    ni, si = ck("".join(f"{k}={v}\n" for k, v in sorted(ids.items())) + image)
    write("13_kit.luau", f"""-- Pit dressing meshes: make ServerStorage.PropKit.PitKit ({len(ids)} meshes, 7 models) from the SlopLab ids
-- (props_stud/studio/asset_ids.json, block pit). AssetService fetches the meshes (no HTTP setting needed). Run again if it
-- stops part way: it keeps what it made.
local IDS = {{
{rows}
}}
local IMAGE = "{image}"
{CK}local names = {{}}
for k in IDS do
	table.insert(names, k)
end
table.sort(names)
local lines = {{}}
for _, k in names do
	table.insert(lines, k .. "=" .. IDS[k] .. "\\n")
end
local c, d = ck(table.concat(lines) .. IMAGE)
assert(#names == {len(ids)} and c == {ni} and d == {si}, "the pasted ids are " .. #names .. " " .. c .. "/" .. d .. ", not {len(ids)} {ni}/{si}: paste again")
local SS = game:GetService("ServerStorage")
local S = require(SS.PropKitCode.PropKitSetup) :: any
local data = require(SS.PropKitCode.PropKitData_PitKit)
local r
for _ = 1, 20 do
	r = S.fromAssets({{ ids = IDS, image = IMAGE, data = data, kit = "PitKit", seconds = 40 }})
	if r.done then
		break
	end
end
assert(r.done, "the kit is not finished: run this chunk again")
local check = S.check({{ data = data, kit = "PitKit" }})
return string.format("kit done: %s templates in %s\\ncheck: %s", tostring(r.templates), tostring(r.store), if check == "" then "clean" else check)
""")

    n7, s7 = V7
    write("14_build.luau", f"""-- Pit dressing meshes: build World.Surface.PitDressing from ServerStorage.PropKit.PitKit with WorldGen.PitDressing v7.1
-- ({n7}/{s7}, chunk 11), then check it. Re-running replaces only its own folder. To put the part version back:
-- PitDressing.build(world, {{ parts = true }}).
{CK}
local SS = game:GetService("ServerStorage")
local m = SS.WorldGen:FindFirstChild("PitDressing")
assert(m, "no ServerStorage.WorldGen.PitDressing: stop and look")
local g, h = ck((m :: ModuleScript).Source)
assert(g == {n7} and h == {s7}, "WorldGen.PitDressing is " .. g .. "/" .. h .. ", not v7.1 {n7}/{s7}: run chunk 11 first")
assert(SS:FindFirstChild("PropKit") and SS.PropKit:FindFirstChild("PitKit"), "no ServerStorage.PropKit.PitKit: run chunk 13 first")
local fresh = (m :: ModuleScript):Clone()
fresh.Name = "PitDressing_run"
fresh.Parent = SS
local ok, P = pcall(require, fresh)
fresh:Destroy()
assert(ok, "require failed: " .. tostring(P))
local world = workspace:FindFirstChild("World")
local built = P.build(world)
assert(string.find(built, "meshes from ServerStorage.PropKit.PitKit", 1, true), "did not build from the kit: " .. built)
local lines, faults = P.check(world)
local out = {{ "ServerStorage.WorldGen.PitDressing " .. g .. "/" .. h, built }}
for _, l in lines do
	table.insert(out, l)
end
table.insert(out, #faults == 0 and "PIT DRESSING OK" or ("FAULTS:\\n" .. table.concat(faults, "\\n")))
return table.concat(out, "\\n")
""")


main()
