"""Makes 10_pitwall.luau: the pit's wall under the rim in dark earth (world chat, 2026-12-18).

Max, through the master chat: "Which ever they want" for the pit's inner walls; the world chat picked picture B (dark
earth (84,58,40) with the tile). The chunk patches ServerStorage.WorldGen.WorldConfig (the new Hub.colors.pitWall key)
and WorldGen.HubBuild (the RimWall bands read it), so a hub rebuild keeps the colour, then recolours the RimWall parts
in World.Surface.PitRim in place (no rebuild). The same chunk runs in the world place and in the dev place: each module
must be one of the known texts before, and becomes the matching text after.

Run from art/world:  python handover/fences/dev_install/make_wall_chunk.py <scratchpad>/devread
"""
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
WORLD = os.path.normpath(os.path.join(HERE, '..', '..', '..'))  # art/world


def ck(s):
    s = s.replace('\r\n', '\n')
    k = 0
    for b in s.encode('utf-8'):
        k = (k * 31 + b) % 2147483647
    return len(s.encode('utf-8')), k


def read(p):
    with open(p, encoding='utf-8', newline='') as f:
        return f.read().replace('\r\n', '\n')


def apply(text, hunks):
    for old, new in hunks:
        assert text.count(old) == 1, 'hunk not there exactly once: ' + old[:60]
        text = text.replace(old, new)
    return text


def chunk_hunks(path):
    """The hunks of one of make_chunks.py's patch chunks, as Luau reads them (the first newline of a long string is dropped)."""
    src = read(path)
    out = []
    for a, b in re.findall(r'\{ \[==\[(.*?)\]==\], \[==\[(.*?)\]==\] \}', src, re.S):
        out.append((a[1:] if a.startswith('\n') else a, b[1:] if b.startswith('\n') else b))
    return out


TEASER = '\t\tteaser = Color3.fromRGB(230, 169, 182), -- Blossom Valley\'s wall: the pit\'s top 16 studs hint at what is below\n'
HUNKS = {
    'WorldConfig': [(TEASER, TEASER
                     + '\t\t-- the pit\'s wall under the rim (HubBuild\'s RimWall bands), dark earth since 2026-12-18 (Max, through the master\n'
                     + '\t\t-- chat: "Which ever they want"; picture B, with the tile): a clear step under the dirt floor and the dressing\n'
                     + '\t\tpitWall = Color3.fromRGB(84, 58, 40),\n')],
    'HubBuild': [
        ('\tlocal blush = { color = C.teaser, collide = true }', '\tlocal blush = { color = C.pitWall or C.teaser, collide = true }'),
        ('\t-- the pit wall under it, in the first biome\'s colour, with our tile',
         '\t-- the pit wall under it, in dark earth (pitWall; the first biome\'s teaser colour before 2026-12-18), with our tile'),
    ],
}


def main():
    devread = sys.argv[1]
    pre = {n: read(os.path.join(WORLD, 'versions', f'{n}_pre_pitwall_2026-12-18.luau')) for n in HUNKS}
    now = {n: read(os.path.join(WORLD, 'gen', f'{n}.luau')) for n in HUNKS}
    # the dev place's texts today: WorldConfig is its first read plus chunk 04b; HubBuild is the world's (chunk 04c made it so)
    dev_wc = apply(read(os.path.join(devread, 'WorldConfig.dev.luau')), chunk_hunks(os.path.join(HERE, '04b_worldconfig.luau')))
    assert ck(dev_wc) == (97859, 902614940), ck(dev_wc)
    assert ck(pre['HubBuild']) == (58118, 852830736), ck(pre['HubBuild'])
    texts = {'WorldConfig': {'world': pre['WorldConfig'], 'dev': dev_wc}, 'HubBuild': {'world': pre['HubBuild']}}
    pairs = {}
    for n, by in texts.items():
        assert apply(pre[n], HUNKS[n]) == now[n], n + ': the hunks do not give gen/' + n + '.luau'
        pairs[n] = []
        for where, t in by.items():
            pairs[n].append((where, ck(t), ck(apply(t, HUNKS[n]))))
    lua = []
    w = lua.append
    w('-- Pit wall in dark earth (world chat, 2026-12-18; made by make_wall_chunk.py). Max, through the master chat: "Which ever')
    w('-- they want"; picture B: dark earth (84,58,40) with the tile. Patches WorldGen.WorldConfig (Hub.colors.pitWall) and')
    w('-- WorldGen.HubBuild (the RimWall bands read it), so a hub rebuild keeps the colour, then recolours the RimWall parts')
    w('-- of World.Surface.PitRim in place. Colour only: no part is added, moved, renamed or re-tagged; the tile stays.')
    w('-- Can run again: a module already patched and a part already dark earth are left as they are.')
    w('local function ck(s: string): (number, number)')
    w('\ts = s:gsub("\\r\\n", "\\n")')
    w('\tlocal k = 0')
    w('\tfor i = 1, #s do')
    w('\t\tk = (k * 31 + string.byte(s, i)) % 2147483647')
    w('\tend')
    w('\treturn #s, k')
    w('end')
    w('local wg = game:GetService("ServerStorage"):FindFirstChild("WorldGen")')
    w('assert(wg, "no ServerStorage.WorldGen: stop and look")')
    w('local out = {}')
    w('local PATCH = {')
    for n in HUNKS:
        w(f'\t{{ name = "{n}", pairs = {{')
        for where, (a, b), (c, d) in pairs[n]:
            w(f'\t\t{{ {a}, {b}, {c}, {d} }}, -- {where}')
        w('\t}, hunks = {')
        for old, new in HUNKS[n]:
            assert ']==]' not in old + new
            w(f'\t\t{{ [==[\n{old}]==], [==[\n{new}]==] }},')
        w('\t} },')
    w('}')
    w('for _, p in PATCH do')
    w('\tlocal m = wg:FindFirstChild(p.name)')
    w('\tassert(m and m:IsA("ModuleScript"), "no ServerStorage.WorldGen." .. p.name .. ": stop and look")')
    w('\tlocal src = (m :: ModuleScript).Source:gsub("\\r\\n", "\\n")')
    w('\tlocal c, d = ck(src)')
    w('\tlocal pair')
    w('\tfor _, q in p.pairs do')
    w('\t\tif (c == q[1] and d == q[2]) or (c == q[3] and d == q[4]) then pair = q end')
    w('\tend')
    w('\tassert(pair, "ServerStorage.WorldGen." .. p.name .. " is " .. c .. "/" .. d .. ", not a known text: stop and ask")')
    w('\tif c == pair[3] and d == pair[4] then')
    w('\t\ttable.insert(out, p.name .. " already patched: " .. c .. "/" .. d)')
    w('\telse')
    w('\t\tfor _, h in p.hunks do')
    w('\t\t\tlocal i, j = string.find(src, h[1], 1, true)')
    w('\t\t\tassert(i and not string.find(src, h[1], j + 1, true), p.name .. ": a hunk is not there exactly once")')
    w('\t\t\tsrc = src:sub(1, i - 1) .. h[2] .. src:sub(j + 1)')
    w('\t\tend')
    w('\t\tlocal e, f = ck(src)')
    w('\t\tassert(e == pair[3] and f == pair[4], p.name .. ": the patched text is " .. e .. "/" .. f)')
    w('\t\tm.Source = src')
    w('\t\tlocal g, h = ck((m :: ModuleScript).Source)')
    w('\t\ttable.insert(out, p.name .. ": " .. c .. "/" .. d .. " -> " .. g .. "/" .. h)')
    w('\tend')
    w('end')
    w('-- the config the hub is built from now gives the new colour (a fresh copy, as require caches a module per session)')
    w('local fresh = wg.WorldConfig:Clone()')
    w('fresh.Name = "WorldConfig_pitwall_check"')
    w('fresh.Parent = wg')
    w('local okc, cfg = pcall(require, fresh)')
    w('fresh:Destroy()')
    w('assert(okc, "WorldConfig does not load: " .. tostring(cfg))')
    w('local EARTH, PINK = Color3.fromRGB(84, 58, 40), Color3.fromRGB(230, 169, 182)')
    w('assert(cfg.Hub.colors.pitWall == EARTH, "Hub.colors.pitWall is not (84,58,40)")')
    w('-- the parts: every RimWall band of the pit rim, pink today')
    w('local rim = workspace:FindFirstChild("World") and workspace.World:FindFirstChild("Surface") and workspace.World.Surface:FindFirstChild("PitRim")')
    w('assert(rim, "no Workspace.World.Surface.PitRim: stop and look")')
    w('local wall, changed, already, tex = {}, 0, 0, 0')
    w('for _, q in rim:GetChildren() do')
    w('\tif q:IsA("BasePart") and q.Name:match("^RimWall") then')
    w('\t\tassert(q.Color == PINK or q.Color == EARTH, q:GetFullName() .. " is neither pink nor dark earth: stop and ask")')
    w('\t\ttable.insert(wall, q)')
    w('\t\tfor _, t in q:GetChildren() do')
    w('\t\t\tif t:IsA("Texture") then tex += 1 end')
    w('\t\tend')
    w('\tend')
    w('end')
    w('assert(#wall == 88, "RimWall parts: " .. #wall .. ", not 88: stop and look")')
    w('for _, q in wall do')
    w('\tif q.Color == PINK then')
    w('\t\tq.Color = EARTH')
    w('\t\tchanged += 1')
    w('\telse')
    w('\t\talready += 1')
    w('\tend')
    w('end')
    w('table.insert(out, string.format("RimWall parts %d: %d made dark earth, %d already; the tile kept on %d panels", #wall, changed, already, tex))')
    w('table.insert(out, "PIT WALL OK")')
    w('return table.concat(out, "\\n")')
    text = '\n'.join(lua) + '\n'
    path = os.path.join(HERE, '10_pitwall.luau')
    with open(path, 'w', encoding='utf-8', newline='\n') as f:
        f.write(text)
    for n in pairs:
        for where, b, a in pairs[n]:
            print(n, where, b, '->', a)
    print('10_pitwall.luau', ck(text))


if __name__ == '__main__':
    main()
