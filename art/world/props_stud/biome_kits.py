"""The built biomes' prop kits (gen/ConfigB01..B04.luau, `kit` and `kitLift`) in the stud voxel look.

Every block row of a kit model is voxelised onto the half-stud grid in its own colour (rotated rows too), so the
world session's designs keep their sizes, colours and placement pivots; faces that are whole studs carry studs.
The organic models are drawn again by hand in biome_organics.py (sakura and teal trees, shrubs, boulders, clouds) and
replace their converted versions.

  kit(1) -> (PROPS, PALETTE, info) for Blossom Valley; the same shape as props.py's registry.

Axes: a row is in Roblox model space (X right, Y up, front -Z; y is the block's bottom). The kit's Blender space is
X right, Y back, Z up, front -Y, so Blender (x, y, z) = Roblox (-x, z, y) mirrored back by the GLB and the importer.
A model's pivot is the bottom middle of its rows' bounding box, as Art.pivotBottom sets it for Art.place.
"""
import os
import re
import math
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
GEN = os.path.join(HERE, '..', 'gen')
BIOMES = {1: 'ConfigB01.luau', 2: 'ConfigB02.luau', 3: 'ConfigB03.luau', 4: 'ConfigB04.luau'}
WATERY = ('water', 'fall', 'foam', 'glass', 'ice')       # colour keys drawn smooth (no studs) when not Neon


# ------------------------------------------------------------------------------------------------------ parsing
def match_brace(text, i):
    """index just past the brace that closes the one at text[i]"""
    assert text[i] == '{'
    depth = 0
    j = i
    in_str = False
    while j < len(text):
        ch = text[j]
        if in_str:
            if ch == '"' and text[j - 1] != '\\':
                in_str = False
        elif ch == '"':
            in_str = True
        elif ch == '-' and text[j:j + 2] == '--':
            j = text.index('\n', j)
            continue
        elif ch == '{':
            depth += 1
        elif ch == '}':
            depth -= 1
            if depth == 0:
                return j + 1
        j += 1
    raise ValueError('unbalanced braces')


def table_at(text, header):
    """the body of `header = { ... }` (the first one)"""
    m = re.search(header, text)
    assert m, header
    i = text.index('{', m.end() - 1)
    return text[i + 1:match_brace(text, i) - 1]


def entries(body):
    """top-level `Name = { ... }` entries of a table body, in order"""
    out = []
    i = 0
    while True:
        m = re.compile(r'(?m)^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*\{').search(body, i)
        if not m:
            break
        start = body.index('{', m.end() - 1)
        end = match_brace(body, start)
        out.append((m.group(1), body[start + 1:end - 1]))
        i = end
    return out


NUM = r'(-?[\d.]+)'
ROW = re.compile(r'\{\s*"(\w+)",\s*' + r',\s*'.join([NUM] * 6) + r',\s*"(\w+)"')


def rows_of(body):
    rows = []
    i = 0
    while True:
        j = body.find('{ "', i)
        if j < 0:
            break
        end = match_brace(body, j)
        text = body[j:end]
        m = ROW.match(text)
        assert m, text
        name, sx, sy, sz, x, y, z, key = m.groups()
        flags = text[m.end():]
        rot = re.search(r'rot = \{ ' + r',\s*'.join([NUM] * 3), flags)
        t = re.search(r'\bt = ([\d.]+)', flags)
        rows.append(dict(name=name, size=[float(sx), float(sy), float(sz)], at=[float(x), float(y), float(z)], key=key,
                         neon='neon = true' in flags, soft='soft = true' in flags, collide='collide = true' in flags,
                         shadow='shadow = true' in flags, t=float(t.group(1)) if t else 0.0,
                         rot=[float(a) for a in rot.groups()] if rot else None))
        i = end
    return rows


def colours_of(body):
    c = {}
    for k, r, g, b in re.findall(r'(\w+) = Color3\.fromRGB\((\d+), (\d+), (\d+)\)', body):
        c[k] = (int(r), int(g), int(b))
    for k, r, g, b in re.findall(r'(\w+) = Color3\.new\(([\d.]+), ([\d.]+), ([\d.]+)\)', body):
        c[k] = tuple(int(round(float(v) * 255)) for v in (r, g, b))
    return c


def palette_of(index):
    """the bible palette's keys as Biome.colors maps them (BiomeBuild.luau)"""
    text = open(os.path.join(GEN, 'BiomePalette.luau'), encoding='utf8').read()
    body = text[text.index('return {') + 8:]
    blocks = []
    i = 0
    while len(blocks) < index:
        j = body.index('{', i)
        end = match_brace(body, j)
        blocks.append(body[j + 1:end - 1])
        i = end
    b = blocks[index - 1]
    raw = colours_of(b)
    p = dict(cliff=raw['cliff'], cap=raw['cap'], pop=raw['accent'], glow=raw['glow'], glowNeon=raw['glowPart'],
             second=raw['second'], digBase=raw['digBase'], digAlternate=raw['digAlternate'], oreNeon=raw['orePart'])
    back = re.search(r'backdrop = \{(.*?)\}', b, re.S)
    for n, (r, g, bl) in enumerate(re.findall(r'Color3\.fromRGB\((\d+), (\d+), (\d+)\)', back.group(1)), 1):
        p[f'back{n}'] = (int(r), int(g), int(bl))
    return p


def load(index):
    text = open(os.path.join(GEN, BIOMES[index]), encoding='utf8').read()
    key = re.search(r'\tkey = "(\w+)"', text).group(1)
    name = re.search(r'\tname = "([^"]+)"', text).group(1)
    colours = colours_of(table_at(text, r'\n\tcolors = \{'))
    colours.update(palette_of(index))
    kit = {n: rows_of(b) for n, b in entries(table_at(text, r'\n\tkit = \{'))}
    if re.search(r'\n\tkitLift = \{', text):
        for n, b in entries(table_at(text, r'\n\tkitLift = \{')):
            m = re.match(r'\s*"(\w+)",\s*' + NUM + r',\s*', b)
            src, lift = m.group(1), float(m.group(2))
            extra = rows_of(b[m.end():])
            lifted = [dict(r, at=[r['at'][0], r['at'][1] + lift, r['at'][2]]) for r in kit[src]]
            kit[n] = extra + lifted
    return dict(index=index, key=key, name=name, colours=colours, kit=kit)


# ------------------------------------------------------------------------------------------------------ geometry
def rot_matrix(deg):
    """CFrame.Angles(rx, ry, rz) in Roblox: Rx * Ry * Rz"""
    rx, ry, rz = (math.radians(a) for a in deg)
    X = np.array([[1, 0, 0], [0, math.cos(rx), -math.sin(rx)], [0, math.sin(rx), math.cos(rx)]])
    Y = np.array([[math.cos(ry), 0, math.sin(ry)], [0, 1, 0], [-math.sin(ry), 0, math.cos(ry)]])
    Z = np.array([[math.cos(rz), -math.sin(rz), 0], [math.sin(rz), math.cos(rz), 0], [0, 0, 1]])
    return X @ Y @ Z


def row_box(r):
    c = np.array([r['at'][0], r['at'][1] + r['size'][1] / 2, r['at'][2]])
    R = rot_matrix(r['rot']) if r['rot'] else np.eye(3)
    return c, np.array(r['size']), R


def bounds_roblox(rows):
    lo, hi = np.full(3, np.inf), np.full(3, -np.inf)
    for r in rows:
        c, s, R = row_box(r)
        for sx in (-1, 1):
            for sy in (-1, 1):
                for sz in (-1, 1):
                    p = c + R @ (s / 2 * np.array([sx, sy, sz]))
                    lo, hi = np.minimum(lo, p), np.maximum(hi, p)
    return lo, hi


def key_name(r):
    k = r['key']
    if r['neon']:
        return k if k.endswith('Neon') else k + 'Neon'
    if r['t'] > 0:
        return f'{k}T{int(round(r["t"] * 100))}'
    return k


def snap_out(v, lo):
    return (math.floor(v * 2) / 2 - 0.5) if lo else (math.ceil(v * 2) / 2 + 0.5)


def paint_rows(g, rows, shift):
    """voxelise rows (Roblox space, shifted so the pivot is the origin) into the Blender-space grid"""
    PX, PY, PZ = -g.X, g.Z, g.Y                       # cell centres in Roblox space
    for r in rows:
        c, s, R = row_box(r)
        c = c - shift
        h = np.maximum(s / 2, 0.2501)                 # thinner than a cell: keep the cell its middle lies in
        d = np.stack([PX - c[0], PY - c[1], PZ - c[2]], -1)
        local = d @ R                                 # R^T d, row by row
        m = (np.abs(local[..., 0]) <= h[0] + 1e-6) & (np.abs(local[..., 1]) <= h[1] + 1e-6) & (np.abs(local[..., 2]) <= h[2] + 1e-6)
        k = key_name(r)
        stud = not r['neon'] and r['t'] == 0 and not any(w in r['key'].lower() for w in WATERY)
        g.paint(m, k, stud)


def converted(rows):
    """(build, grid bounds in Blender axes, setup) for a kit model given as rows"""
    lo, hi = bounds_roblox(rows)
    shift = np.array([(lo[0] + hi[0]) / 2, lo[1], (lo[2] + hi[2]) / 2])
    lo, hi = lo - shift, hi - shift
    # Blender bounds: x = -X, y = Z, z = Y
    gx = (snap_out(-hi[0], True), snap_out(-lo[0], False))
    gy = (snap_out(lo[2], True), snap_out(hi[2], False))
    gz = (0.0, snap_out(hi[1], False))

    def build(g):
        paint_rows(g, rows, shift)
    setup = dict(collide=sorted({key_name(r) for r in rows if r['collide']}),
                 foliage=sorted({key_name(r) for r in rows if r['soft']}),
                 shadow=any(r['shadow'] for r in rows))
    return build, (gx, gy, gz), setup


# Small edits where snapping to the half-stud grid changes how rows meet (each with its reason)
def _footbridge(rows):
    # the raised middle deck overlapped the side decks by 0.2 studs; on the grid it only touched them along an edge
    return [dict(r, size=[7.0, r['size'][1], r['size'][2]]) if r['name'] == 'Deck' and r['at'][1] == 1 else r for r in rows]


ROW_EDITS = {1: {'Footbridge': _footbridge}}


def kit(index):
    """PROPS and PALETTE for one built biome: its rows converted, then the hand-drawn organics on top"""
    import biome_organics
    B = load(index)
    for name, edit in ROW_EDITS.get(index, {}).items():
        B['kit'][name] = edit(B['kit'][name])
    palette = {}
    props = {}
    for name, rows in B['kit'].items():
        props[name] = converted(rows)
        for r in rows:
            k = key_name(r)
            if k not in palette:
                rgb = B['colours'].get(r['key'])
                assert rgb, f'{B["name"]}: no colour {r["key"]} for {name}'
                kind = 'neon' if r['neon'] else ('glass' if r['t'] > 0 else ('water' if any(w in r['key'].lower() for w in WATERY) else 'plastic'))
                palette[k] = rgb + (kind,) + ((r['t'],) if r['t'] > 0 else ())
    for name, spec in biome_organics.ORGANICS.get(index, {}).items():
        props[name] = spec(B)
    for name in biome_organics.ORGANICS.get(index, {}):
        for k in biome_organics.KEYS.get(index, []):
            if k not in palette and k in B['colours']:
                palette[k] = B['colours'][k] + ('plastic',)
    for k, v in biome_organics.EXTRA.get(index, {}).items():
        palette.setdefault(k, v)
    return props, palette, dict(key=B['key'], name=B['name'], index=index)


# ------------------------------------------------------------------------------------------------------ Lua tables
def lua_value(text):
    """a small reader for the config's Lua tables: numbers, strings, booleans, nested tables and Vector3.new(...);
    a table with only positional items becomes a list, otherwise a dict (positional items under 1, 2, ...)"""
    text = re.sub(r'--[^\n]*', '', text)
    toks = re.findall(r'"[^"]*"|Vector3\.new|Color3\.fromRGB|[A-Za-z_][A-Za-z0-9_]*|-?\d+\.?\d*(?:e-?\d+)?|[{}()=,\[\]]', text)
    toks = [t for t in toks if not t.startswith('--')]
    pos = [0]

    def peek():
        return toks[pos[0]] if pos[0] < len(toks) else None

    def take():
        t = toks[pos[0]]
        pos[0] += 1
        return t

    def value():
        t = take()
        if t == '{':
            items, keyed = [], {}
            while peek() != '}':
                if re.match(r'[A-Za-z_]\w*$', peek() or '') and toks[pos[0] + 1] == '=':
                    k = take(); take()
                    keyed[k] = value()
                else:
                    items.append(value())
                if peek() == ',':
                    take()
            take()
            if keyed:
                for i, v in enumerate(items, 1):
                    keyed[i] = v
                return keyed
            return items
        if t in ('Vector3.new', 'Color3.fromRGB'):
            take()
            out = []
            while peek() != ')':
                out.append(float(take()))
                if peek() == ',':
                    take()
            take()
            return tuple(out)
        if t.startswith('"'):
            return t[1:-1]
        if t in ('true', 'false'):
            return t == 'true'
        return float(t)
    return value()


def config_table(index, name):
    text = open(os.path.join(GEN, BIOMES[index]), encoding='utf8').read()
    m = re.search(r'\n\t' + name + r' = \{', text)
    i = text.index('{', m.end() - 1)
    return lua_value(text[i:match_brace(text, i)])
