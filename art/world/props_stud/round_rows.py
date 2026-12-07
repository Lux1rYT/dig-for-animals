"""Biome kits written in ROUND rows (gen/ConfigB05.luau onward) in the stud voxel look, converted the same way
biome_kits.py converts the block rows of biomes 1-4. This is "today's method": every row voxelised onto the
half-stud grid in its own colour, studs on faces that are whole studs both ways. It is the baseline the new,
hand-designed biome models (biome_v2/) are judged against.
  kit(5) -> (PROPS, PALETTE, info) for Sudsy Springs; the same shape as props.py's registry.

A round row (ConfigB05's header): { name, shape, a, b, c, x, y, z, colour key, options }
  box   a x b x c (Roblox X, Y, Z), (x, z) its centre, y its bottom
  ball  diameter a, (x, z) its centre, y its bottom
  cyl   length a along its axis, diameter b; options.axis "y" (upright, the default), "x" or "z"; y its bottom
  options.neon = true: a Neon part
as gen/Biome05.luau builds them (rows(), roundKit()); a model's pivot is the bottom middle of its rows' box
(Art.pivotBottom). Axes as biome_kits.py: Blender (x, y, z) = Roblox (-x, z, y).
"""
import os
import re
import numpy as np

import biome_kits as BK

CONFIGS = {5: 'ConfigB05.luau'}


def load(index):
    text = open(os.path.join(BK.GEN, CONFIGS[index]), encoding='utf8').read()
    key = re.search(r'\tkey = "(\w+)"', text).group(1)
    name = re.search(r'\tname = "([^"]+)"', text).group(1)
    colours = BK.colours_of(BK.table_at(text, r'\n\tcolors = \{'))
    colours.update(BK.palette_of(index))
    raw = BK.lua_value('{' + BK.table_at(text, r'\n\tkit = \{') + '}')
    kit = {}
    for model, rows in raw.items():
        out = []
        for r in rows:
            assert isinstance(r, list) and len(r) >= 9, (model, r)
            opts = r[9] if len(r) > 9 and isinstance(r[9], dict) else {}
            out.append(dict(name=r[0], shape=r[1], a=r[2], b=r[3], c=r[4], x=r[5], y=r[6], z=r[7], key=r[8],
                            axis=opts.get('axis', 'y'), neon=bool(opts.get('neon', False))))
        kit[model] = out
    return dict(index=index, key=key, name=name, colours=colours, kit=kit)


def frame(r):
    """(centre, half extents) of a row in Roblox model space, as Biome05's rows() places it"""
    s, a, b, c = r['shape'], r['a'], r['b'], r['c']
    if s == 'ball':
        return np.array([r['x'], r['y'] + a / 2, r['z']]), np.array([a / 2] * 3)
    if s == 'cyl':
        if r['axis'] == 'y':
            return np.array([r['x'], r['y'] + a / 2, r['z']]), np.array([b / 2, a / 2, b / 2])
        if r['axis'] == 'x':
            return np.array([r['x'], r['y'] + b / 2, r['z']]), np.array([a / 2, b / 2, b / 2])
        return np.array([r['x'], r['y'] + b / 2, r['z']]), np.array([b / 2, b / 2, a / 2])
    assert s == 'box', r
    return np.array([r['x'], r['y'] + b / 2, r['z']]), np.array([a / 2, b / 2, c / 2])


def key_name(r):
    k = r['key']
    return (k if k.endswith('Neon') else k + 'Neon') if r['neon'] else k


def watery(r):
    return any(w in r['key'].lower() for w in BK.WATERY)


def paint_rows(g, rows, shift):
    PX, PY, PZ = -g.X, g.Z, g.Y                       # cell centres in Roblox space
    for r in rows:
        c, h = frame(r)
        c = c - shift
        d = np.stack([PX - c[0], PY - c[1], PZ - c[2]], -1)
        hh = np.maximum(h, 0.2501)                    # thinner than a cell: keep the cell its middle lies in
        if r['shape'] == 'ball':
            m = np.linalg.norm(d, axis=-1) <= hh[0] + 1e-6
        elif r['shape'] == 'cyl':
            ax = {'x': 0, 'y': 1, 'z': 2}[r['axis']]
            rad = [i for i in range(3) if i != ax]
            radial = np.sqrt(d[..., rad[0]] ** 2 + d[..., rad[1]] ** 2)
            m = (np.abs(d[..., ax]) <= hh[ax] + 1e-6) & (radial <= hh[rad[0]] + 1e-6)
        else:
            m = (np.abs(d[..., 0]) <= hh[0] + 1e-6) & (np.abs(d[..., 1]) <= hh[1] + 1e-6) & (np.abs(d[..., 2]) <= hh[2] + 1e-6)
        g.paint(m, key_name(r), not r['neon'] and not watery(r))


def converted(rows):
    lo, hi = np.full(3, np.inf), np.full(3, -np.inf)
    for r in rows:
        c, h = frame(r)
        lo, hi = np.minimum(lo, c - h), np.maximum(hi, c + h)
    shift = np.array([(lo[0] + hi[0]) / 2, lo[1], (lo[2] + hi[2]) / 2])
    lo, hi = lo - shift, hi - shift
    gx = (BK.snap_out(-hi[0], True), BK.snap_out(-lo[0], False))
    gy = (BK.snap_out(lo[2], True), BK.snap_out(hi[2], False))
    gz = (0.0, BK.snap_out(hi[1], False))

    def build(g):
        paint_rows(g, rows, shift)
    return build, (gx, gy, gz), dict(collide=[], shadow=True)


def kit(index):
    B = load(index)
    palette, props = {}, {}
    for name, rows in B['kit'].items():
        props[name] = converted(rows)
        for r in rows:
            k = key_name(r)
            if k not in palette:
                rgb = B['colours'].get(r['key'])
                assert rgb, f'{B["name"]}: no colour {r["key"]} for {name}'
                palette[k] = rgb + ('neon' if r['neon'] else ('water' if watery(r) else 'plastic'),)
    return props, palette, dict(key=B['key'], name=B['name'], index=index)
