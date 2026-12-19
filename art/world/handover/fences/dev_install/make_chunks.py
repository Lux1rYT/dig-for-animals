"""Writes the dev-place install chunks for the plot fence levels (world chat, 2026-12-18; launch on Dec 20).

Run from art/world:
  python handover/fences/dev_install/make_chunks.py <dev dir> <world dir>
      [--data <PropKitData_FenceLevelsKit.luau>] [--ids <asset_ids.json> --block <block>]
<dev dir> and <world dir> hold each place's WorldChecks, WorldConfig, HubBuild and Dev as <Name>.dev.luau (LF text, read
from the place files with art/world/studio's list_scripts).
The kit data chunk (01) is written from the props chat's round 2 kit data (props_stud/studio/PropKitData_FenceLevelsKit.luau,
the default); the kit chunk (02) only when Max's asset ids are given.
Each chunk is pasted whole into one execute_luau call, in DEV_INSTALL.md's order. A chunk that writes checks the
pasted text against the repo's checksum first, and stops if the place is not as expected.
The checksum is k = (k * 31 + byte) % 2147483647 over the source with LF line ends.
Files under world/ are the same steps for the world chat's own place (they may replace what is there).
"""
import argparse, json, os

HERE = os.path.dirname(os.path.abspath(__file__))
WORLD = os.path.abspath(os.path.join(HERE, '..', '..', '..'))


def read(path):
    p = path if os.path.isabs(path) else os.path.join(WORLD, path)
    return open(p, 'rb').read().replace(b'\r\n', b'\n').decode('utf-8')


def ck(text):
    k = 0
    for x in text.encode('utf-8'):
        k = (k * 31 + x) % 2147483647
    return len(text.encode('utf-8')), k


def long(text):
    assert ']==]' not in text and '[==[' not in text
    return '[==[\n' + text + ']==]'


CK = '''local function ck(s: string): (number, number)
	s = s:gsub("\\r\\n", "\\n")
	local k = 0
	for i = 1, #s do
		k = (k * 31 + string.byte(s, i)) % 2147483647
	end
	return #s, k
end
'''

SIG = '''local function sig(root: Instance): string
	local n, s = 0, 0
	for _, d in root:GetDescendants() do
		n += 1
		if d:IsA("BasePart") then
			local p = d.Position
			s += p.X * 0.37 + p.Y * 0.11 + p.Z * 0.53 + d.Size.X + d.Size.Y * 0.7 + d.Size.Z * 0.3 + d.Color.R * 3 + d.Color.G * 5 + d.Color.B * 7
		end
	end
	return string.format("%d/%.3f", n, s)
end
local function parts(root: Instance): number
	local n = 0
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then n += 1 end
	end
	return n
end
'''


def write_module(where, name, text, replace):
    n, s = ck(text)
    guard = ('''	old:Destroy()
''' if replace else f'''	local c, d = ck((old :: ModuleScript).Source)
	assert(c == LEN and d == SUM, string.format("{where}.%s is already there (%d/%d), not the repo's: stop and ask", NAME, c, d))
	return string.format("{where}.%s already there, unchanged: %d/%d", NAME, c, d)
''')
    svc, folder = where.split('.')
    return f'''-- Fence levels, {'the world place' if replace else 'dev place'}: write {where}.{name} ({n} characters, checksum {s}).
local NAME, LEN, SUM = "{name}", {n}, {s}
local SOURCE = {long(text)}
{CK}
local a, b = ck(SOURCE)
assert(a == LEN and b == SUM, string.format("the pasted text is %d/%d, the repo's is %d/%d: paste again", a, b, LEN, SUM))
local parent = game:GetService("{svc}"):FindFirstChild("{folder}")
assert(parent, "no {where}: stop and look")
local old = parent:FindFirstChild(NAME)
if old then
{guard}end
local m = Instance.new("ModuleScript")
m.Name = NAME
m.Source = SOURCE
m.Parent = parent
local c, d = ck(m.Source)
assert(c == LEN and d == SUM, "written but reads back differently")
return string.format("{where}.%s written: %d/%d", NAME, c, d)
'''


# The gen edits of 2026-12-18 (fence levels), the same hunks as in the repo; each place's copy is patched with them.
EDITS = {
    'WorldChecks': [('PlotSpawn = 1, PlotExpansion = 2 },', 'PlotSpawn = 1, PlotExpansion = 1 },')],
    'WorldConfig': [('Config.PLOT_EXPANSIONS = 2\n', 'Config.PLOT_EXPANSIONS = 2 -- the room the layout keeps behind each paddock\n'
                     '-- the expansion footprints marked in a plot (stakes, ropes, the PlotExpansion plate). Fence levels (Max, 2026-12-18):\n'
                     '-- a plot holds 20 animals at most, so only Expansion1 ever opens (GameConfig.Plot.expansionAt); Expansion2 is gone.\n'
                     'Config.PLOT_EXPANSIONS_MARKED = 1\n')],
    'HubBuild': [('\t-- two marked expansion footprints behind the paddock\n\tfor e = 1, cfg.PLOT_EXPANSIONS do',
                  '\t-- the marked expansion footprints behind the paddock (one since the fence levels, 2026-12-18)\n'
                  '\tfor e = 1, cfg.PLOT_EXPANSIONS_MARKED or cfg.PLOT_EXPANSIONS do'),
                 ('\tplots(root, cfg, L, kit)\n\tlocal stations = Kit.folder(root, "Stations")',
                  '\tplots(root, cfg, L, kit)\n'
                  '\t-- fence levels (2026-12-18): today\'s fence and its bunting tagged PlotFence, so game code can hide them under a level\n'
                  '\trequire(script.Parent.PlotFences).tagTemplate(root)\n'
                  '\tlocal stations = Kit.folder(root, "Stations")')],
    'Dev': [('"XmasDressing", "XmasHub", "Dev" }', '"XmasDressing", "XmasRoofs", "XmasHub", "PlotFences", "Dev" }')],
}
WHY = {
    'WorldChecks': 'Expansion2 is gone from the plots (plot space tops out at 20), so each plot has one PlotExpansion marker.',
    'WorldConfig': 'Config.PLOT_EXPANSIONS_MARKED = 1: a hub rebuild marks only Expansion1 (the layout keeps PLOT_EXPANSIONS = 2).',
    'HubBuild': 'a hub rebuild marks one expansion and tags today\'s fence PlotFence (PlotFences.tagTemplate).',
    'Dev': 'PlotFences (and XmasRoofs, missing since the roof snow) join the module list the file server loads.',
}


def patch(where, name, old_text, label):
    pairs = EDITS[name]
    new_text = old_text
    for a, b in pairs:
        assert new_text.count(a) == 1, (label, name, 'hunk not found once', a[:50])
        new_text = new_text.replace(a, b)
    on, os_ = ck(old_text)
    nn, ns = ck(new_text)
    hunks = ', '.join('{ %s, %s }' % (long(a), long(b)) for a, b in pairs)
    svc, folder = where.split('.')
    return f'''-- Fence levels, {label}: patch {where}.{name} in place, {len(pairs)} hunk(s) ({on}/{os_} becomes {nn}/{ns}).
-- {WHY[name]}
{CK}
local m = game:GetService("{svc}"):FindFirstChild("{folder}")
m = m and m:FindFirstChild("{name}")
assert(m and m:IsA("ModuleScript"), "no {where}.{name}: stop and look")
local src = (m :: ModuleScript).Source:gsub("\\r\\n", "\\n")
local c, d = ck(src)
if c == {nn} and d == {ns} then
	return "{where}.{name} already patched: " .. c .. "/" .. d
end
assert(c == {on} and d == {os_}, "{where}.{name} is " .. c .. "/" .. d .. ", not {on}/{os_}: stop and ask")
for _, h in {{ {hunks} }} do
	local i, j = string.find(src, h[1], 1, true)
	assert(i and not string.find(src, h[1], j + 1, true), "a hunk is not there exactly once")
	src = src:sub(1, i - 1) .. h[2] .. src:sub(j + 1)
end
local e, f = ck(src)
assert(e == {nn} and f == {ns}, "the patched text is " .. e .. "/" .. f)
m.Source = src
local g, h = ck(m.Source)
return "{where}.{name}: " .. c .. "/" .. d .. " -> " .. g .. "/" .. h
'''


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('dev_dir')
    ap.add_argument('world_dir')
    ap.add_argument('--data', default='props_stud/studio/PropKitData_FenceLevelsKit.luau')
    ap.add_argument('--ids')
    ap.add_argument('--block', default='fences')
    a = ap.parse_args()
    chunks, world = {}, {}
    mod = read('gen/PlotFences.luau')
    n_mod, s_mod = ck(mod)

    def text(d, n):
        return read(os.path.join(d, n + '.dev.luau'))

    def after(n):
        w = text(a.dev_dir, n)
        for x, y in EDITS[n]:
            w = w.replace(x, y)
        return '%d/%d' % ck(w)

    chunks['00_preflight'] = f'''-- Fence levels, dev place: READ ONLY. Run first; it changes nothing. Run it again after the save.
{CK}{SIG}
local CS = game:GetService("CollectionService")
local SS = game:GetService("ServerStorage")
local W = workspace:FindFirstChild("World")
assert(W and W:FindFirstChild("Surface"), "no Workspace.World.Surface: wrong place?")
local out = {{}}
local function src(m: Instance?): string
	if not m then return "missing" end
	local a, b = ck((m :: ModuleScript).Source)
	return a .. "/" .. b
end
table.insert(out, "Surface " .. sig(W.Surface) .. ", parts in World " .. parts(W) .. ", Christmas " .. tostring(W:GetAttribute("Christmas")))
for _, plot in W.Surface.Plots:GetChildren() do
	local tagged, posts, bays, exp, ropes, stakes = 0, 0, 0, {{}}, 0, 0
	for _, d in plot:GetDescendants() do
		if CS:HasTag(d, "PlotFence") then tagged += 1 end
		if d:GetAttribute("Prop") == "FencePost" then posts += 1 elseif d:GetAttribute("Prop") == "FenceRails" then bays += 1 end
		local e = string.match(d.Name, "^Expansion(%d+)$")
		if e then exp[#exp + 1] = e end
		if string.match(d.Name, "^Expansion%d+Rope") then ropes += 1 end
		if string.match(d.Name, "^Expansion%d+Stake") then stakes += 1 end
	end
	table.sort(exp)
	table.insert(out, string.format("%s: fence parts %d post / %d bay, PlotFence tagged %d, expansions {{%s}}, ropes %d, stakes %d, FenceLevel %s",
		plot.Name, posts, bays, tagged, table.concat(exp, ","), ropes, stakes, tostring(plot:FindFirstChild("FenceLevel") ~= nil)))
end
local wg = SS:FindFirstChild("WorldGen")
table.insert(out, "WorldGen.PlotFences " .. src(wg and wg:FindFirstChild("PlotFences")) .. "  (after: {n_mod}/{s_mod})")
table.insert(out, "WorldGen.WorldChecks " .. src(wg and wg:FindFirstChild("WorldChecks")) .. "  (before: {'%d/%d' % ck(text(a.dev_dir, 'WorldChecks'))}, after: {after('WorldChecks')})")
table.insert(out, "WorldGen.WorldConfig " .. src(wg and wg:FindFirstChild("WorldConfig")) .. "  (before: {'%d/%d' % ck(text(a.dev_dir, 'WorldConfig'))}, after: {after('WorldConfig')})")
table.insert(out, "WorldGen.HubBuild " .. src(wg and wg:FindFirstChild("HubBuild")) .. "  (before: {'%d/%d' % ck(text(a.dev_dir, 'HubBuild'))}, after: {after('HubBuild')})")
local pc = SS:FindFirstChild("PropKitCode")
table.insert(out, "PropKitCode.PropKitData_FenceLevelsKit " .. src(pc and pc:FindFirstChild("PropKitData_FenceLevelsKit")) .. "  (after: {'%d/%d' % ck(read(a.data))}), PropKitSetup " .. src(pc and pc:FindFirstChild("PropKitSetup")))
local pk = SS:FindFirstChild("PropKit")
local kits = {{}}
if pk then for _, c in pk:GetChildren() do table.insert(kits, c.Name .. "(" .. #c:GetChildren() .. ")") end end
table.insert(out, "PropKit: " .. table.concat(kits, ", "))
local pf = SS:FindFirstChild("PlotFences")
local lv = {{}}
if pf then for _, c in pf:GetChildren() do table.insert(lv, c.Name .. (c:GetAttribute("StandIn") and "(STAND-IN)" or "")) end end
table.sort(lv)
table.insert(out, "PlotFences " .. (if pf then "{{" .. table.concat(lv, ", ") .. "}}" else "missing"))
table.insert(out, "HttpEnabled " .. tostring(game:GetService("HttpService").HttpEnabled) .. " (leave it as it is)")
return table.concat(out, "\\n")
'''

    chunks['03_plotfences'] = write_module('ServerStorage.WorldGen', 'PlotFences', mod, False)
    world['w_plotfences'] = write_module('ServerStorage.WorldGen', 'PlotFences', mod, True)
    chunks['04_worldchecks'] = patch('ServerStorage.WorldGen', 'WorldChecks', text(a.dev_dir, 'WorldChecks'), 'dev place')
    chunks['04b_worldconfig'] = patch('ServerStorage.WorldGen', 'WorldConfig', text(a.dev_dir, 'WorldConfig'), 'dev place')
    chunks['04c_hubbuild'] = patch('ServerStorage.WorldGen', 'HubBuild', text(a.dev_dir, 'HubBuild'), 'dev place')
    for n in ('WorldChecks', 'WorldConfig', 'HubBuild', 'Dev'):
        world['w_' + n.lower()] = patch('ServerStorage.WorldGen', n, text(a.world_dir, n), 'the world place')
    # the repo's copies must equal the world place's with the same hunks (the world place is built from the repo)
    for n in ('WorldChecks', 'WorldConfig', 'HubBuild', 'Dev'):
        w = text(a.world_dir, n)
        for x, y in EDITS[n]:
            w = w.replace(x, y)
        assert ck(w) == ck(read('gen/' + n + '.luau')), n + ': the repo copy is not the world place copy plus the hunks'

    chunks['05_fences'] = '''-- Fence levels, dev place: build ServerStorage.PlotFences.Level1 to Level6 from the kit, tag today's fence PlotFence,
-- remove Expansion2 from every plot, then check. The switch for Christmas must be off.
local SS = game:GetService("ServerStorage")
local W = workspace.World
assert(W:GetAttribute("Christmas") == nil, "the Christmas switch is on: stop and look")
local F = require(SS.WorldGen.PlotFences) :: any
local built = F.build()
local tagged = F.tagTemplate(W.Surface)
local gone = F.dropExpansions(W.Surface)
return table.concat({ built, "tagged PlotFence: " .. tagged .. " parts", "expansion markers removed: " .. gone .. " instances", F.check() }, "\\n")
'''
    chunks['05r_fences_standin_REHEARSAL'] = chunks['05_fences'].replace('dev place:', 'REHEARSAL ONLY (a copy of the dev place, before the kit is in), STAND-INS:').replace('F.build()', 'F.build({ standIn = true })').replace('F.check()', 'F.check({ allowStandIn = true })')
    world['w_fences_standin'] = chunks['05_fences'].replace('dev place', 'the world place, STAND-INS').replace('F.build()', 'F.build({ standIn = true })').replace('F.check()', 'F.check({ allowStandIn = true })')

    contract = read('handover/launch/hub_contract_check.luau').replace('print(report)\nreturn report\n', 'return report\n')
    chunks['06_contract'] = '-- Fence levels, dev place: the hub contract check (handover/launch/hub_contract_check.luau, baseline of 2026-12-18), read only.\n' + contract

    chunks['06b_worldchecks'] = '''-- Fence levels, dev place: WorldChecks (the dev place's own Dev and WorldChecks, patched by chunk 04) with the
-- self-test, and the fence levels' own check. Only the summary and any line that is not a PASS come back.
local SS = game:GetService("ServerStorage")
local Dev = require(SS.WorldGen.Dev) :: any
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
return string.format("PASS lines %d, self-test FOUND %d\\n%s\\n%s", pass, found, table.concat(other, "\\n"), (require(SS.WorldGen.PlotFences) :: any).check())
'''

    chunks['07_walks_start'] = '''-- Fence levels, dev place, IN PLAY on the Server data model: every plot shows Level4 (the walks' worst case: the
-- widest fence, its corner caps 8 x 8), then the 18 walks. The dev place has no Workspace.World._Test for the walks' dig floor: made here in
-- the Play server only. Nothing done in Play is kept.
local SS = game:GetService("ServerStorage")
assert(game:GetService("RunService"):IsRunning(), "run this in Play, on the Server data model")
local W = workspace.World
if not W:FindFirstChild("_Test") then
	local f = Instance.new("Folder")
	f.Name = "_Test"
	f:SetAttribute("Note", "Play only: the walk rig's dig floor (thrown away when Play stops).")
	f.Parent = W
end
local shown = (require(SS.WorldGen.PlotFences) :: any).preview(4)
local P = require(SS.WorldGen.PlayTests) :: any
return shown .. "\\n" .. P.startWalks(require(SS.WorldGen.WorldConfig))
'''
    chunks['08_walks_results'] = '''-- Fence levels, dev place, IN PLAY on the Server data model: waits for the walks (up to about 4 minutes).
-- Expected: 18 of 18 PASS with Level4 on every plot.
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
local levels = 0
for _, plot in workspace.World.Surface.Plots:GetChildren() do
	if plot:FindFirstChild("FenceLevel") then levels += 1 end
end
return string.format("%s\\nPASS %d FAIL %d, plots showing a level %d", r, pass, fail, levels)
'''

    data = read(a.data)
    data_name = os.path.splitext(os.path.basename(a.data))[0]
    chunks['01_kit_data'] = write_module('ServerStorage.PropKitCode', data_name, data, False)
    world['w_kit_data'] = write_module('ServerStorage.PropKitCode', data_name, data, True)
    blocks = chunks['05_fences'].replace('dev place:', 'REHEARSAL ONLY (a copy of the dev place, before the import), the kit as BLOCKS from its data:').replace(
        'F.build()', f'F.build({{ blocks = require(SS.PropKitCode.{data_name}) }})').replace('F.check()', 'F.check({ allowStandIn = true })')
    chunks['05r_fences_blocks_REHEARSAL'] = blocks
    world['w_fences_blocks'] = blocks.replace('REHEARSAL ONLY (a copy of the dev place, before the import)', 'the world place')
    if a.ids:
        ids = json.load(open(a.ids, encoding='utf-8'))[a.block]
        kit_ids, image = ids['kits']['FenceLevelsKit'], ids['image']
        rows = '\n'.join(f'\t{k} = "{v}",' for k, v in sorted(kit_ids.items()))
        # the pasted ids check themselves: sorted "name=id" lines, then the image, through ck
        n_ids, s_ids = ck(''.join(f'{k}={v}\n' for k, v in sorted(kit_ids.items())) + image)
        chunks['02_kit'] = f'''-- Fence levels, dev place: make ServerStorage.PropKit.FenceLevelsKit ({len(kit_ids)} meshes) from the SlopLab ids
-- (props_stud/studio/asset_ids.json, block {a.block}). AssetService fetches the meshes (no HTTP setting needed). Run
-- again if it stops part way: it keeps what it made.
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
assert(#names == {len(kit_ids)} and c == {n_ids} and d == {s_ids}, "the pasted ids are " .. #names .. " " .. c .. "/" .. d .. ", not {len(kit_ids)} {n_ids}/{s_ids}: paste again")
local SS = game:GetService("ServerStorage")
local S = require(SS.PropKitCode.PropKitSetup) :: any
local data = require(SS.PropKitCode.{data_name})
local r
for _ = 1, 20 do
	r = S.fromAssets({{ ids = IDS, image = IMAGE, data = data, kit = "FenceLevelsKit", seconds = 40 }})
	if r.done then break end
end
assert(r.done, "the kit is not finished: run this chunk again")
local check = S.check({{ data = data, kit = "FenceLevelsKit" }})
return string.format("kit done: %s templates in %s\\ncheck: %s", tostring(r.templates), tostring(r.store), if check == "" then "clean" else check)
'''
    else:
        print('kit chunk 02 not written: no --ids yet (Max\'s import of FenceLevelsKit.glb under SlopLab)')

    os.makedirs(os.path.join(HERE, 'world'), exist_ok=True)
    for name in sorted(os.listdir(HERE)):
        if name.endswith('.luau') and name[:-5] not in chunks and not name.startswith(('09_', '10_')):  # 09 is make_pit_chunk.py's, 10 make_wall_chunk.py's
            os.remove(os.path.join(HERE, name))
    for name, text in sorted(chunks.items()):
        open(os.path.join(HERE, name + '.luau'), 'w', encoding='utf-8', newline='\n').write(text)
        print(name + '.luau', *ck(text))
    for name, text in sorted(world.items()):
        open(os.path.join(HERE, 'world', name + '.luau'), 'w', encoding='utf-8', newline='\n').write(text)
        print('world/' + name + '.luau', *ck(text))


main()
