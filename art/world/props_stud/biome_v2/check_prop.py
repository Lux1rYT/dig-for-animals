"""Checks one new biome prop (a props_b05, props_b01 or scratch module) against the phase-1 rules that can be
measured: triangles within its budget, no floating pieces, every colour in the palette, the pivot at the middle of the
footprint on the ground, and the footprint and height within TOLERANCE studs of the same prop in the biome's baseline
(the world chat's rows converted: round_rows.py for biome 5, biome_kits.py for biomes 1-4), so the world's group
offsets still place it. The biome is --index, else the module's INDEX, else 5; its colour rules (rule 8: the other
biomes' accents, the pink band, the darkest part colour; rule 6's smooth keys) come from biomes.py. Prints CHECK OK
or CHECK FAIL.

  py biome_v2/check_prop.py <path to module .py> [--index=N]
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, ROOT)
import numpy as np
from voxkit import Grid
from biome_v2 import b05, biomes

TOLERANCE = 0.5          # studs a new prop may stand outside its rows' box, any direction (smaller is fine)
SMOOTH_TOP = 0.15        # research rule 6: at most this share of a prop's studded-colour top area smooth for size
MESHES = (6, 9)          # research rule 10: tone meshes on a repeated prop, on a hero (SETUP['meshes'] overrides)
ACCENT_GAP = 0.10        # research rule 8: a new key's Oklab distance from every other biome's accent (biomes.rule8)
MIN_TRIS, MAX_TRIS = 200, 2000   # a repeated prop's budget unless SETUP['budget'] says otherwise (hero: up to 10,000)

path = [a for a in sys.argv[1:] if not a.startswith('--')][0]
index = next((int(a.split('=', 1)[1]) for a in sys.argv[1:] if a.startswith('--index=')), None)
props, pal, info = b05.from_modules([path], index)      # no --index: the module's INDEX (default 5)
index = info['index']
WATERY = biomes.smooth_exempt(index)                    # rule 6 leaves these keys out of the smooth-top share
(name, (fn, bounds, setup)), = props.items()

g = Grid(*bounds)
fn(g)
quads, partial = g.quads()
tris = sum(2 * len(v) for v in quads.values())
per = {k: 2 * len(v) for k, v in quads.items() if v}
pieces, floating = g.floating(allow=list(setup.get('float', [])))
lo, hi = g.bounds()
unknown = [k for k in g.names if k not in pal]
studded = sum(1 for v in quads.values() for q in v if q[3])

import math


def oklab(rgb):
    def lin(c):
        c = c / 255
        return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
    r, g_, b = (lin(v) for v in rgb[:3])
    l = 0.4122214708 * r + 0.5363325363 * g_ + 0.0514459929 * b
    m = 0.2119034982 * r + 0.6806995451 * g_ + 0.1073969566 * b
    s = 0.0883024619 * r + 0.2817188376 * g_ + 0.6299787005 * b
    l, m, s = (math.copysign(abs(v) ** (1 / 3), v) for v in (l, m, s))
    return (0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
            1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
            0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s)


def luminance(rgb):
    def lin(c):
        c = c / 255
        return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
    r, g_, b = (lin(v) for v in rgb[:3])
    return 0.2126 * r + 0.7152 * g_ + 0.0722 * b


base = biomes.baseline(index)[0]
fails, notes = [], []
budget = setup.get('budget') or MAX_TRIS
if tris > budget:
    fails.append(f'{tris} triangles over the budget {budget}')
if budget > 10000:
    fails.append(f'budget {budget} over the hero ceiling 10000')
if tris < MIN_TRIS and not setup.get('budget'):
    notes.append(f'{tris} triangles: under {MIN_TRIS}, check it is not too plain')
if floating:
    fails.append(f'{floating} floating cells')
if unknown:
    fails.append(f'colours not in the palette: {unknown}')
if abs(lo[2]) > 1e-6:
    fails.append(f'the bottom is at z = {lo[2]}, not 0')
mid = (lo[:2] + hi[:2]) / 2
if np.abs(mid).max() > 0.5 + 1e-6:
    fails.append(f'the footprint middle is at {mid.tolist()}, more than 0.5 from the origin')
if name in base:
    bfn, bb, _ = base[name]
    bg = Grid(*bb)
    bfn(bg)
    blo, bhi = bg.bounds()
    over = np.maximum(blo - lo, hi - bhi)
    if over.max() > TOLERANCE + 1e-6:
        fails.append(f'outside the rows box by {over.round(2).tolist()} (x, y, z); rows box {blo.tolist()} .. {bhi.tolist()}, new {lo.tolist()} .. {hi.tolist()}')
    notes.append(f'rows box size {(bhi - blo).tolist()}, new size {(hi - lo).tolist()}')
else:
    # a NAME that is not one of the game's kit names (a typo) must not pass: the swap clones by name
    fails.append(f'{name} is not a kit name in the baseline ({biomes.config_file(index)}): no such prop to replace')
# rule 6: smooth-for-size share of the top area on studded colours
top_s = top_all = 0.0
for k, qs in quads.items():
    if any(w in k.lower() for w in WATERY) or pal.get(k, (0, 0, 0, 'plastic'))[3] != 'plastic' or k in setup.get('smooth', []):
        continue
    for corners, normal, uv, st in qs:
        if normal[2] > 0.5:
            a = float(np.linalg.norm(np.cross(corners[1] - corners[0], corners[3] - corners[0])))
            top_all += a
            if not st:
                top_s += a
share = top_s / top_all if top_all else 0.0
if share > SMOOTH_TOP + 1e-9:
    fails.append(f'{share:.0%} of the studded-colour top area is smooth for size (rule 6: at most {SMOOTH_TOP:.0%})')
# rule 10: tone meshes
cap = setup.get('meshes') or (MESHES[1] if budget > 2000 else MESHES[0])
if len(per) > cap:
    fails.append(f'{len(per)} tone meshes, over {cap} (rule 10)')
# rule 8: new colours against every other biome's accent (biome 5: and Crystal Falls' #C9A6FF), the pink band (not on
# biome 1, whose own hue it is) and near-black; the values per biome come from biomes.rule8
mod = b05.load_module(path)
R8 = biomes.rule8(index)
accents = R8['others']
band = R8['pink_band']
dark = R8['dark']
for k, v in mod.COLOURS.items():
    L, A, B_ = oklab(v)
    C = math.hypot(A, B_)
    hue = math.degrees(math.atan2(B_, A)) % 360
    near = min(((math.dist(oklab(v), oklab(a)), n) for n, a in accents.items()), default=(9, ''))
    if near[0] < ACCENT_GAP:
        fails.append(f'new colour {k} {v[:3]} is {near[0]:.3f} Oklab from {near[1]} (rule 8: at least {ACCENT_GAP})')
    if band and C >= band[2] and (hue >= band[0] or hue <= band[1]):
        fails.append(f'new colour {k} is in the pink band (hue {hue:.0f}, C {C:.3f}; rule 8)')
    if luminance(v) < dark['limit'] and v[3] != 'neon':
        notes.append(f'new colour {k} luminance {luminance(v):.3f}: darker than the darkest part colour ({dark["name"]} {dark["lum"]:.3f}); only small undersides (rule 8)')
notes.append(f'smooth top share {share:.0%}, {len(per)} tone meshes (cap {cap}), {len(mod.COLOURS)} new colours')
print(f'{name}: {tris} triangles (budget {budget}), {len(per)} colours {per}, {studded} studded quads, {partial} smooth-for-size, {pieces} pieces')
for n in notes:
    print('  note:', n)
for f in fails:
    print('  FAIL:', f)
print('CHECK', 'FAIL' if fails else 'OK', name)
sys.exit(1 if fails else 0)
