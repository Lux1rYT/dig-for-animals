"""Writes the dev-place install chunks for the Christmas hand-over (world chat, 2026-12-18).

Run from art/world:  python handover/xmas/dev_install/make_chunks.py <BiomeAmbience of the dev place, as LF text>
Each chunk is pasted whole into one execute_luau call (Edit data model) in the given order. A chunk that writes
checks the pasted text against the repo's checksum first, and stops if the place is not as expected.
The checksum is k = (k * 31 + byte) % 2147483647 over the source with LF line ends.
"""
import json, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
WORLD = os.path.abspath(os.path.join(HERE, '..', '..', '..'))


def read(rel):
    return open(os.path.join(WORLD, rel), 'rb').read().replace(b'\r\n', b'\n').decode('utf-8')


def ck(text):
    k = 0
    for x in text.encode('utf-8'):
        k = (k * 31 + x) % 2147483647
    return len(text.encode('utf-8')), k


def long(text):
    assert ']==]' not in text and '[==[' not in text
    return '[==[\n' + text + ']==]'  # the newline after [==[ is not part of the string


CK = '''local function ck(s: string): (number, number)
	s = s:gsub("\\r\\n", "\\n")
	local k = 0
	for i = 1, #s do
		k = (k * 31 + string.byte(s, i)) % 2147483647
	end
	return #s, k
end
'''

SIG = '''local function sig(root: Instance, skip: Instance?): string
	local n, s = 0, 0
	for _, d in root:GetDescendants() do
		if skip and (d == skip or d:IsDescendantOf(skip)) then
			continue
		end
		n += 1
		if d:IsA("BasePart") then
			local p = d.Position
			s += p.X * 0.37 + p.Y * 0.11 + p.Z * 0.53 + d.Size.X + d.Size.Y * 0.7 + d.Size.Z * 0.3 + d.Color.R * 3 + d.Color.G * 5 + d.Color.B * 7
		end
	end
	return string.format("%d/%.3f", n, s)
end
local function full(root: Instance): string
	local t, sh, col, at = 0, 0, 0, 0
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then
			t += d.Transparency
			if d.CastShadow then sh += 1 end
			if d.CanCollide then col += 1 end
		end
		for _ in d:GetAttributes() do at += 1 end
	end
	return string.format("T%.2f sh%d col%d attrs%d", t, sh, col, at)
end
local function parts(root: Instance): number
	local n = 0
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then n += 1 end
	end
	return n
end
'''


def module_chunk(name, parent_path, rel):
    src = read(rel)
    n, k = ck(src)
    return f'''-- Christmas hand-over, dev place: write {parent_path}.{name} from {rel} ({n} characters, checksum {k}).
local NAME, LEN, SUM = "{name}", {n}, {k}
local SOURCE = {long(src)}
{CK}
local a, b = ck(SOURCE)
assert(a == LEN and b == SUM, string.format("the pasted text is %d/%d, the repo's is %d/%d: paste again", a, b, LEN, SUM))
local parent = game:GetService("ServerStorage"):FindFirstChild("{parent_path.split('.')[-1]}")
assert(parent, "no {parent_path}: stop and look")
local old = parent:FindFirstChild(NAME)
if old then
	local c, d = ck((old :: ModuleScript).Source)
	assert(c == LEN and d == SUM, string.format("{parent_path}.%s is already there (%d/%d), not the repo's: stop and ask", NAME, c, d))
	return string.format("{parent_path}.%s already there, unchanged: %d/%d", NAME, c, d)
end
local m = Instance.new("ModuleScript")
m.Name = NAME
m.Source = SOURCE
m.Parent = parent
local c, d = ck(m.Source)
assert(c == LEN and d == SUM, "written but reads back differently")
return string.format("{parent_path}.%s written: %d/%d", NAME, c, d)
'''


def main():
    out = HERE
    chunks = {}
    gen_amb = read('gen/BiomeAmbience.luau')
    dev_amb = open(sys.argv[1], 'rb').read().replace(b'\r\n', b'\n').decode('utf-8')
    tail = 'return Ambience\n'
    assert dev_amb.endswith('\n\n' + tail) and gen_amb.endswith('\n\n' + tail)
    block = gen_amb[len(dev_amb) - len(tail):len(gen_amb) - len(tail)]
    assert dev_amb[:-len(tail)] + block + tail == gen_amb, 'the gen copy is not the dev copy plus one block'
    dn, dk = ck(dev_amb)
    gn, gk = ck(gen_amb)
    bn, bk = ck(block)
    ids = json.load(open(os.path.join(WORLD, 'props_stud/studio/asset_ids.json')))['v2']
    xmas_ids = ids['kits']['Xmas']
    image = ids['image']
    hub = read('gen/XmasHub.luau')
    hn, hk = ck(hub)
    roofs_n, roofs_k = ck(read('gen/XmasRoofs.luau'))
    dress_n, dress_k = ck(read('gen/XmasDressing.luau'))
    data_n, data_k = ck(read('props_stud/out/xmas/build/PropKitData_Xmas.luau'))

    chunks['00_preflight'] = f'''-- Christmas hand-over, dev place: READ ONLY. Run first; it changes nothing.
-- Expected (dev place file of 2026-12-17 15:31 and the world place): Surface 5379/83377.355; both BiomeAmbience
-- copies {dn}/{dk}; PropKitSetup 16374/987753994 and PropKitData_HubV2 19499/1870148592 in PropKitCode; no WorldXmas,
-- no PropKit.Xmas, no Xmas modules in WorldGen; World's Christmas attribute nil. Anything else: stop and look.
{CK}{SIG}
local SS, RS = game:GetService("ServerStorage"), game:GetService("ReplicatedStorage")
local out = {{}}
local W = workspace:FindFirstChild("World")
assert(W and W:FindFirstChild("Surface"), "no Workspace.World.Surface: wrong place?")
local function src(m: Instance?): string
	if not m then return "missing" end
	local a, b = ck((m :: ModuleScript).Source)
	return a .. "/" .. b
end
table.insert(out, "Surface " .. sig(W.Surface) .. " " .. full(W.Surface) .. "  (want 5379/83377.355)")
table.insert(out, "parts in World " .. parts(W) .. ", Christmas attribute " .. tostring(W:GetAttribute("Christmas")))
local wa = RS:FindFirstChild("WorldAmbience")
table.insert(out, "WorldAmbience.BiomeAmbience " .. src(wa and wa:FindFirstChild("BiomeAmbience")) .. ", Season " .. tostring(wa and wa:GetAttribute("Season")) .. "  (want {dn}/{dk}, nil)")
local wg = SS:FindFirstChild("WorldGen")
table.insert(out, "WorldGen.BiomeAmbience " .. src(wg and wg:FindFirstChild("BiomeAmbience")) .. "  (want {dn}/{dk})")
table.insert(out, "WorldGen Xmas modules: " .. src(wg and wg:FindFirstChild("XmasDressing")) .. ", " .. src(wg and wg:FindFirstChild("XmasRoofs")) .. ", " .. src(wg and wg:FindFirstChild("XmasHub")) .. "  (want missing x3)")
local pc = SS:FindFirstChild("PropKitCode")
table.insert(out, "PropKitCode: PropKitSetup " .. src(pc and pc:FindFirstChild("PropKitSetup")) .. ", PropKitData_HubV2 " .. src(pc and pc:FindFirstChild("PropKitData_HubV2")) .. ", PropKitData_Xmas " .. src(pc and pc:FindFirstChild("PropKitData_Xmas")))
local pk = SS:FindFirstChild("PropKit")
local kits = {{}}
if pk then for _, c in pk:GetChildren() do table.insert(kits, c.Name .. "(" .. #c:GetChildren() .. ")") end end
table.insert(out, "PropKit: " .. table.concat(kits, ", ") .. "  (want no Xmas)")
table.insert(out, "WorldXmas " .. tostring(SS:FindFirstChild("WorldXmas") ~= nil) .. "  (want false)")
table.insert(out, "HttpEnabled " .. tostring(game:GetService("HttpService").HttpEnabled) .. " (leave it as it is)")
return table.concat(out, "\\n")
'''

    chunks['01_kit_data'] = module_chunk('PropKitData_Xmas', 'ServerStorage.PropKitCode', 'props_stud/out/xmas/build/PropKitData_Xmas.luau')

    ids_lua = '\n'.join(f'\t{k} = "{v}",' for k, v in sorted(xmas_ids.items()))
    chunks['02_kit'] = f'''-- Christmas hand-over, dev place: make ServerStorage.PropKit.Xmas (19 props, 34 meshes) from the SlopLab ids
-- (props_stud/studio/asset_ids.json, block v2), as the hub kit v2 was made here on 2026-12-12. AssetService fetches the
-- meshes (no HTTP setting needed). Run again if it stops part way: it keeps what it made.
local IDS = {{
{ids_lua}
}}
local IMAGE = "{image}"
local SS = game:GetService("ServerStorage")
local S = require(SS.PropKitCode.PropKitSetup) :: any
local data = require(SS.PropKitCode.PropKitData_Xmas)
local r
for _ = 1, 20 do
	r = S.fromAssets({{ ids = IDS, image = IMAGE, data = data, kit = "Xmas", seconds = 40 }})
	if r.done then break end
end
assert(r.done, "the kit is not finished: run this chunk again")
local check = S.check({{ data = data, kit = "Xmas" }})
return string.format("kit done: %s templates in %s\\ncheck: %s", tostring(r.templates), tostring(r.store), if check == "" then "clean" else check)
'''

    chunks['03_xmasdressing'] = module_chunk('XmasDressing', 'ServerStorage.WorldGen', 'gen/XmasDressing.luau')
    chunks['04_xmasroofs'] = module_chunk('XmasRoofs', 'ServerStorage.WorldGen', 'gen/XmasRoofs.luau')
    chunks['05_xmashub'] = module_chunk('XmasHub', 'ServerStorage.WorldGen', 'gen/XmasHub.luau')

    chunks['06_bake'] = f'''-- Christmas hand-over, dev place: bake the set (caps, fence lights, tree, gifts, roof snow) into
-- ServerStorage.WorldXmas._Christmas with the switch off, and install the switch as ServerStorage.WorldXmas.XmasHub.
-- Expected (world place, 2026-12-18): "baked and parked: 449 caps, 156 lights, 4 placed (2432 instances); roof snow:
-- 12 roofs, 57 faces, 189 parts, 259 instances", no FAULTS; _Christmas 2432/25110.698, without Roofs 2173/20375.746;
-- ROOF SNOW OK: 11 stations and the tower, 189 parts, 57 stud textures; installed XmasHub {hn}/{hk}.
{CK}{SIG}
local SS = game:GetService("ServerStorage")
local W = workspace.World
assert(W:GetAttribute("Christmas") == nil, "the switch is on: stop and look")
local before = sig(W.Surface)
local XmasHub = require(SS.WorldGen.XmasHub) :: any
local report = XmasHub.bake({{ hubData = require(SS.PropKitCode.PropKitData_HubV2) }})
local inst = XmasHub.install()
local X = SS.WorldXmas._Christmas
local check = (require(SS.WorldGen.XmasRoofs) :: any).check(X, W.Surface)
local a, b = ck((SS.WorldXmas.XmasHub :: ModuleScript).Source)
return table.concat({{
	report,
	inst .. ": " .. a .. "/" .. b .. "  (want {hn}/{hk})",
	"_Christmas " .. sig(X) .. "  (want 2432/25110.698)",
	"without Roofs " .. sig(X, X:FindFirstChild("Roofs")) .. "  (want 2173/20375.746)",
	check,
	"Surface unchanged by the bake: " .. tostring(sig(W.Surface) == before) .. " (" .. sig(W.Surface) .. ")",
}}, "\\n")
'''

    chunks['07_ambience'] = f'''-- Christmas hand-over, dev place: add Ambience.seasons.Winter to both BiomeAmbience copies
-- (ReplicatedStorage.WorldAmbience, which the game reads, and ServerStorage.WorldGen, the editor's copy). The only
-- change is one block ({bn} characters, checksum {bk}) put before the last line, "return Ambience": {dn}/{dk} becomes
-- {gn}/{gk}, the repo's gen/BiomeAmbience.luau. The chunk then requires the old and the new text and compares every
-- value outside `seasons`, so the launch lighting is shown to be the same.
local BLOCK = {long(block)}
{CK}
local OLD_LEN, OLD_SUM, NEW_LEN, NEW_SUM = {dn}, {dk}, {gn}, {gk}
local a, b = ck(BLOCK)
assert(a == {bn} and b == {bk}, "the pasted block is " .. a .. "/" .. b .. ": paste again")
local TAIL = "return Ambience\\n"
local seen = {{}}
local function same(x: any, y: any, path: string, diffs: {{ string }})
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
local lines = {{}}
local SS, RS = game:GetService("ServerStorage"), game:GetService("ReplicatedStorage")
for _, m in {{ RS.WorldAmbience:FindFirstChild("BiomeAmbience"), SS.WorldGen:FindFirstChild("BiomeAmbience") }} do
	assert(m and m:IsA("ModuleScript"), "a BiomeAmbience copy is missing: stop and look")
	local src = (m :: ModuleScript).Source:gsub("\\r\\n", "\\n")
	local c, d = ck(src)
	if c == NEW_LEN and d == NEW_SUM then
		table.insert(lines, m:GetFullName() .. " already has the seasons: " .. c .. "/" .. d)
		continue
	end
	assert(c == OLD_LEN and d == OLD_SUM, m:GetFullName() .. " is " .. c .. "/" .. d .. ", not the copy of 2026-12-17: stop and ask")
	assert(src:sub(-#TAIL - 2) == "\\n\\n" .. TAIL, "the copy does not end with 'return Ambience'")
	local new = src:sub(1, #src - #TAIL) .. BLOCK .. TAIL
	local e, f = ck(new)
	assert(e == NEW_LEN and f == NEW_SUM, "the new text is " .. e .. "/" .. f)
	local oldCopy, newCopy = m:Clone(), m:Clone()
	newCopy.Source = new
	local A, B = require(oldCopy) :: any, require(newCopy) :: any
	assert(B.seasons and B.seasons.Winter and A.seasons == nil, "seasons.Winter not found in the new text")
	local diffs = {{}}
	for k, v in A do same(v, B[k], k, diffs) end
	for k in B do if A[k] == nil and k ~= "seasons" then table.insert(diffs, k .. ": new") end end
	assert(#diffs == 0, "values differ outside seasons: " .. table.concat(diffs, "; "))
	m.Source = new
	local g, h = ck(m.Source)
	table.insert(lines, m:GetFullName() .. ": " .. c .. "/" .. d .. " -> " .. g .. "/" .. h .. ", nothing else differs (all values compared)")
end
return table.concat(lines, "\\n")
'''

    contract = read('handover/launch/hub_contract_check.luau')
    contract_body = contract.replace('print(report)\nreturn report\n', 'return report\n')
    tail = 'table.insert(lines, 1, faults == 0'
    assert contract_body.count(tail) == 1
    contract_body = contract_body.replace(tail, '''-- the Christmas set carries no tags (game code counts tags in the World)
local xmas = world:FindFirstChild("_Christmas")
local xmasTags = 0
if xmas then
	for _, d in ipairs(xmas:GetDescendants()) do
		xmasTags += #CollectionService:GetTags(d)
	end
end
check(xmas ~= nil and xmasTags == 0, string.format("_Christmas in the World, tags inside it: %d (want 0)", xmasTags))

''' + tail)
    chunks['08_contract'] = '-- Christmas hand-over, dev place: the hub contract check (handover/launch/hub_contract_check.luau), read only.\n-- Run with the switch on (chunk 09 turns it on and leaves it on until chunk 10).\n' + contract_body

    chunks['09_on'] = f'''-- Christmas hand-over, dev place: the switch on, with the expected report, cost and a repeat call.
-- Expected: "christmas on: 262 ground parts, 72 bunting parts, dressing in (449 caps, 156 lights, 4 placed, 189 roof
-- parts), season Winter"; the second call reports 0 ground parts and 0 bunting parts; World parts +1,284.
{CK}{SIG}
local SS = game:GetService("ServerStorage")
local W = workspace.World
local before = parts(W)
local hub = require(SS.WorldXmas.XmasHub) :: any
local on1 = hub.set(true)
local on2 = hub.set(true)
local after = parts(W)
local roofs = W._Christmas:FindFirstChild("Roofs")
return table.concat({{ on1, "again: " .. on2, string.format("World parts %d -> %d (+%d, want +1284); roof parts %d", before, after, after - before, roofs and parts(roofs) or 0) }}, "\\n")
'''

    chunks['10_off'] = f'''-- Christmas hand-over, dev place: the switch off, and the hub must be as it was (chunk 00's Surface signature and
-- counts), with nothing left in the world. Then save the place with the switch off.
{CK}{SIG}
local SS, RS = game:GetService("ServerStorage"), game:GetService("ReplicatedStorage")
local W = workspace.World
local hub = require(SS.WorldXmas.XmasHub) :: any
local off1 = hub.set(false)
local off2 = hub.set(false)
local left = 0
for _, d in W:GetDescendants() do
	if d.Name:match("^Snow_") or d.Name == "Roofs" or d.Name == "_Christmas" or d.Name == "_Test" then left += 1 end
end
return table.concat({{
	off1, "again: " .. off2,
	"Surface " .. sig(W.Surface) .. " " .. full(W.Surface) .. "  (want chunk 00's values)",
	"World parts " .. parts(W) .. ", left behind " .. left .. ", Christmas attribute " .. tostring(W:GetAttribute("Christmas")) .. ", Season " .. tostring(RS.WorldAmbience:GetAttribute("Season")),
	"_Christmas parked " .. sig(SS.WorldXmas._Christmas) .. "  (want 2432/25110.698)",
}}, "\\n")
'''

    chunks['08b_worldchecks'] = '''-- Christmas hand-over, dev place: WorldChecks with the switch on (the dev place's own Dev and WorldChecks), with
-- the self-test. Expected: ALL CHECKS PASS and every planted fault FOUND. Only the summary and any line that is not a
-- PASS come back.
local Dev = require(game:GetService("ServerStorage").WorldGen.Dev) :: any
local text = Dev.actions.checks(true)
local pass, found, other = 0, 0, {}
for line in text:gmatch("[^\\n]+") do
	if line:match("^PASS") then
		pass += 1
	elseif line:match("^FOUND") then
		found += 1
	else
		table.insert(other, line)
	end
end
return string.format("PASS lines %d, self-test FOUND %d\\n%s", pass, found, table.concat(other, "\\n"))
'''

    chunks['11_walks_start'] = '''-- Christmas hand-over, dev place, IN PLAY on the Server data model: the switch on, then the 18 walks
-- (gen/PlayTests, the dev place's copy). Game code's clock may turn the switch off during Play; chunk 12 reports
-- whether it stayed on. Nothing done in Play is kept. The walks put their movable dig floor in Workspace.World._Test,
-- which the dev place does not have (rehearsal 2026-12-18): the chunk makes that folder in the Play server only, so it
-- is thrown away when Play stops. Make it before the walks start: a failed start leaves PlayTests marked running
-- until Play stops.
local SS = game:GetService("ServerStorage")
assert(game:GetService("RunService"):IsRunning(), "run this in Play, on the Server data model")
local W = workspace.World
if not W:FindFirstChild("_Test") then
	local f = Instance.new("Folder")
	f.Name = "_Test"
	f:SetAttribute("Note", "Play only: the walk rig's dig floor (thrown away when Play stops).")
	f.Parent = W
end
local on = (require(SS.WorldXmas.XmasHub) :: any).set(true)
local P = require(SS.WorldGen.PlayTests) :: any
return on .. "\\n" .. P.startWalks(require(SS.WorldGen.WorldConfig))
'''

    chunks['12_walks_results'] = '''-- Christmas hand-over, dev place, IN PLAY on the Server data model: waits for the walks (up to about 4 minutes)
-- and returns them. Expected: 18 of 18 PASS.
local P = require(game:GetService("ServerStorage").WorldGen.PlayTests) :: any
for _ = 1, 48 do
	if P.results():sub(1, 4) == "DONE" then break end
	task.wait(5)
end
local r = P.results()
local pass, fail = 0, 0
for line in r:gmatch("[^\\n]+") do
	if line:match("^PASS") then pass += 1 elseif line:match("^FAIL") then fail += 1 end
end
return string.format("%s\\nPASS %d FAIL %d, switch still on: %s", r, pass, fail, tostring(workspace.World:GetAttribute("Christmas") == true))
'''

    for name, text in chunks.items():
        with open(os.path.join(out, name + '.luau'), 'w', encoding='utf-8', newline='\n') as f:
            f.write(text)
        n, k = ck(text)
        print(f'{name}.luau {n} {k}')


main()
