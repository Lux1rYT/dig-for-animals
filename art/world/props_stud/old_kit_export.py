"""Read today's block-built hub props from gen/WorldConfig.luau (Hub.kit rows and the plot fence numbers) and write
them as JSON for the Studio preview, so the new kit can be shown beside what it replaces in the same light.

  py old_kit_export.py      -> out/studio/_old.json
Rows are { "Name", sx, sy, sz, x, y, z, "colour", { flags } } (Art.blocks: y is the block's bottom).
"""
import os
import re
import json

HERE = os.path.dirname(os.path.abspath(__file__))
CFG = os.path.join(HERE, '..', 'gen', 'WorldConfig.luau')
src = open(CFG, encoding='utf8').read()

colours = {}
cblock = src[src.index('\tcolors = {'):]
cblock = cblock[:cblock.index('\n\t},')]
for name, r, g, b in re.findall(r'(\w+) = Color3\.fromRGB\((\d+), (\d+), (\d+)\)', cblock):
    colours[name] = [int(r), int(g), int(b)]

kit = src[src.index('\tkit = {', src.index('-- Hub props (ReplicatedStorage.WorldKit.Surface)')):]
kit = kit[:kit.index('\n\t},\n\t-- What stands in each lawn')]
ROW = re.compile(r'\{\s*"(\w+)",\s*([-\d.]+),\s*([-\d.]+),\s*([-\d.]+),\s*([-\d.]+),\s*([-\d.]+),\s*([-\d.]+),\s*"(\w+)"\s*(?:,\s*\{([^}]*)\})?\s*\}')
WANT = ['TreeS', 'TreeM', 'TreeL', 'Bush', 'BushWide', 'FlowersA', 'FlowersB', 'Rock', 'Lamp', 'Bench', 'Signpost',
        'Crates', 'Barrel', 'CloudA', 'CloudB', 'CloudC']
props = {}
for name in WANT:
    m = re.search(r'\n\t\t' + name + r' = \{', kit)
    if not m:
        continue
    start = m.end()
    depth, i = 1, start
    while depth:
        depth += {'{': 1, '}': -1}.get(kit[i], 0)
        i += 1
    rows = []
    for r in ROW.findall(kit[start:i - 1]):
        n, sx, sy, sz, x, y, z, key, flags = r
        rows.append(dict(size=[float(sx), float(sy), float(sz)], pos=[float(x), float(y) + float(sy) / 2, float(z)],
                         color=colours.get(key, [255, 0, 255]), neon='neon' in flags,
                         rot=[float(a) for a in re.findall(r'rot = \{ ([-\d.]+), ([-\d.]+), ([-\d.]+)', flags)[0]] if 'rot' in flags else None))
    props[name] = rows

# the plot fence as the plot template builds it: posts every 8 studs, two rails, the gate trims and arch
plot = src[src.index('\tplot = {'):]
num = lambda k: [float(v) for v in re.search(k + r' = Vector3\.new\(([-\d.]+), ([-\d.]+), ([-\d.]+)\)', plot).groups()]
post, gate = num('fencePost'), num('gatePost')
rail = float(re.search(r'fenceRail = ([\d.]+)', plot).group(1))
heights = [float(v) for v in re.search(r'fenceRailHeights = \{ ([\d.]+), ([\d.]+) \}', plot).groups()]
wood, dark, cream = colours['wood'], colours['woodDark'], colours['cream']
props['FencePost'] = [dict(size=post, pos=[0, post[1] / 2, 0], color=wood, neon=False, rot=None)]
props['FenceRails'] = [dict(size=[8 - post[0], rail, rail], pos=[0, h + rail / 2, 0], color=dark, neon=False, rot=None) for h in heights]
props['FenceGate'] = [dict(size=gate, pos=[s * 6, gate[1] / 2, 0], color=cream, neon=False, rot=None) for s in (-1, 1)] + \
                     [dict(size=[12 + gate[0], 1.6, 1.6], pos=[0, gate[1] + 0.8, 0], color=cream, neon=False, rot=None)]
out = os.path.join(HERE, 'out', 'studio', '_old.json')
json.dump(props, open(out, 'w'))
print('OLD_OK', out, {k: len(v) for k, v in props.items()})
