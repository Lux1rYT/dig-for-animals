"""The Christmas hub sample (2026-12-09, Max through the master chat: a snowy hub for the Christmas update on Dec 24).
A small sample for Max, in the hub kit's look (props.py: voxkit, half-stud grid, studs on every whole-stud face):
the tree, a gift pile, string lights for a fence bay, and a snow cap for each hub prop. Nothing in props.py changes.

Caps: `SnowCap_<Prop>` is made from the hub prop's own grid: the prop is built, the snow is laid on every top a
falling flake would reach (1 stud deep, half a stud at the rim, nothing narrower than 1 stud), then the prop's own
cells are cleared, so the cap is only the snow and sits exactly on its prop when it is placed at the prop's pivot
(and scale). Brief: out/xmas/TASK_xmas.md.

2026-12-11, Max (through the master chat): approved, "whole bowl white"; fix the tree's thin snow and the heavy dark
light wire, then this is the set for Dec 24 (tree, gift pile, fence lights, the 16 caps). The caps are made from the
hub v2 props (props.py since the remake); on the v1 props in the world today TreeM, TreeL, BushWide, Rock and Trough
differ, so the hub v2 swap goes first.
"""
import numpy as np
import props as hub
from voxkit import CELL

PALETTE = dict(hub.PALETTE)
PALETTE.update({                                   # new keys (the world chat's OK before an import)
    'xmasRed': (214, 40, 52, 'plastic'),           # baubles, wrapping, ribbon
    'bulbRed': (255, 70, 70, 'neon'),
    'bulbGold': (255, 196, 70, 'neon'),
    'bulbBlue': (90, 170, 255, 'neon'),
    'starGold': (255, 214, 90, 'neon'),
})
SNOW, SNOW_RIM = 'cloud', 'cloudShade'             # the hub's own cloud colours
PINE = ('leafShade', 'leafC')                      # underside, body (darker than the hub trees' leafA, so it reads as fir)
WIRE = 'leafShade'                                 # the light string: a dark green that reads light on snow


# ---------------------------------------------------------------------------------------------------------- snow
def snow_mask(g, depth=1.0, rim=0.5, min_width=2):
    """cells of snow on every top a flake reaches: for each column the cells right above its highest filled cell,
    `depth` deep, `rim` deep where a neighbouring column's top is lower (the rounded edge), and only where a
    min_width x min_width block of cells has snow (no strip narrower than 1 stud). Returns (snow, rimcells)."""
    full = g.key > 0
    nx, ny, nz = full.shape
    has = full.any(axis=2)
    top = np.where(has, nz - 1 - np.argmax(full[:, :, ::-1], axis=2), -1)          # index of the highest filled cell
    d, r = int(round(depth / CELL)), int(round(rim / CELL))
    # a column is a rim if a 4-neighbour is lower (or empty)
    pad = np.pad(top, 1, constant_values=-1)
    lower = np.zeros_like(has)
    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        lower |= pad[1 + dx:nx + 1 + dx, 1 + dy:ny + 1 + dy] < top
    thick = np.where(lower, r, d)
    # nothing narrower than min_width cells: keep a column only if it lies in a min_width-square of snowy columns
    # whose tops are within one cell of each other
    ok = np.zeros_like(has)
    w = min_width
    for i in range(nx - w + 1):
        for j in range(ny - w + 1):
            blk = top[i:i + w, j:j + w]
            if (blk >= 0).all() and blk.max() - blk.min() <= 1:
                ok[i:i + w, j:j + w] = True
    snow = np.zeros_like(full)
    rimc = np.zeros_like(full)
    for i, j in zip(*np.nonzero(has & ok)):
        t = top[i, j]
        z0, z1 = t + 1, min(nz, t + 1 + thick[i, j])
        snow[i, j, z0:z1] = True
        if lower[i, j]:
            rimc[i, j, z0:z1] = True
    snow &= ~full
    return snow, rimc & snow


THIN = {'FenceRails': 0.5}                         # depth of snow on a prop whose tops are half-stud boards


def join_edges(snow, solid):
    """fill air so no two snow cells touch along an edge only (a mesh edge shared by four faces, which the GLB check
    fails as wound opposite ways): in every 2 x 2 square of every axis plane holding two diagonal snow cells and two
    empty ones, the upper empty cell (else the other) that is not `solid` becomes snow. Repeats until none is left."""
    snow = snow.copy()
    for _ in range(8):
        added = 0
        for a, b in ((0, 2), (1, 2), (0, 1)):                # xz, yz, xy planes
            def sh(m, da, db):
                out = np.zeros_like(m)
                sl_src = [slice(None)] * 3; sl_dst = [slice(None)] * 3
                for ax, d in ((a, da), (b, db)):
                    if d:
                        sl_src[ax] = slice(0, -d); sl_dst[ax] = slice(d, None)
                out[tuple(sl_dst)] = m[tuple(sl_src)]
                return out
            # square corners relative to its low corner p: p, p+a, p+b, p+a+b (shift back so all live at p)
            def at(m, da, db):
                out = np.zeros_like(m)
                sl_src = [slice(None)] * 3; sl_dst = [slice(None)] * 3
                for ax, d in ((a, da), (b, db)):
                    if d:
                        sl_src[ax] = slice(d, None); sl_dst[ax] = slice(0, -d)
                out[tuple(sl_dst)] = m[tuple(sl_src)]
                return out
            s00, s10, s01, s11 = snow, at(snow, 1, 0), at(snow, 0, 1), at(snow, 1, 1)
            free = ~snow & ~solid
            f10, f01 = at(free, 1, 0), at(free, 0, 1)
            # diagonal 00-11 with 10, 01 empty: fill 01 (the upper one in xz/yz; in xy either), else 10
            d1 = s00 & s11 & ~s10 & ~s01
            fill01 = d1 & f01
            fill10 = d1 & ~f01 & at(free, 1, 0)
            # diagonal 10-01 with 00, 11 empty: fill 11 (upper), else 00
            d2 = s10 & s01 & ~s00 & ~s11
            f11 = at(free, 1, 1)
            fill11 = d2 & f11
            fill00 = d2 & ~f11 & free
            new = sh(fill01, 0, 1) | sh(fill10, 1, 0) | sh(fill11, 1, 1) | fill00
            new &= ~snow
            added += int(new.sum())
            snow |= new
        if not added:
            break
    return snow


def snow_cap(name):
    """the build function and bounds of SnowCap_<name>: the hub prop's grid, 1.5 studs taller, snow laid, prop cleared.
    On a crown (foliage) snow lies only on patches at least 2 x 2 studs: on 1-stud terrace edges it read as polka dots"""
    fn, ((x0, x1), (y0, y1), (z0, z1)), setup = hub.PROPS[name]
    depth = THIN.get(name, 1.0)
    width = 4 if setup.get('foliage') else 2

    def build(g):
        fn(g)
        prop = g.key > 0
        snow, rim = snow_mask(g, depth=depth, rim=depth, min_width=width)   # one even depth: no rim step, fewer faces
        snow = join_edges(snow, prop)
        g.clear(prop)
        g.paint(snow, SNOW)
    foliage = setup.get('foliage')
    cap_setup = dict(collide=[], shadow=False, cap_of=name, float=[SNOW])           # it rests on its prop, not the ground
    if foliage:
        cap_setup['foliage'] = [SNOW]
    return build, ((x0, x1), (y0, y1), (z0, z1 + 1.5)), cap_setup


CAPPED = ('TreeS', 'TreeM', 'TreeL', 'Bush', 'BushWide', 'Rock', 'Lamp', 'Bench', 'Signpost', 'Crates', 'Barrel',
          'Hay', 'Trough', 'FencePost', 'FenceRails', 'FenceGate')


# ---------------------------------------------------------------------------------------------------------- tree
def tier(g, z0, h, r0, r1, colour):
    """a stepped cone frustum: 1-stud layers from radius r0 at z0 to r1 at z0 + h (half-stud circles)"""
    X, Y, Z = g.X, g.Y, g.Z
    rr = np.sqrt(X ** 2 + Y ** 2)
    m = np.zeros(g.key.shape, bool)
    for k in range(int(h)):
        r = r0 + (r1 - r0) * k / max(1, h - 1)
        m |= (Z > z0 + k) & (Z < z0 + k + 1) & (rr <= r)
    return m


def christmas_tree(g):
    """the hub's centrepiece: a trunk, four pine tiers (each a stepped cone whose lower rim overhangs the tier below),
    snow on every tier's top, baubles hung under the rims, Neon bulbs on the rims, a crossed gold star on top"""
    g.box(-1.5, 1.5, -1.5, 1.5, 0, 5, 'trunkB')
    g.box(-2.5, 2.5, -2.5, 2.5, 0, 1, 'trunkB')
    tiers = [(4, 7, 8.0, 4.5), (10, 6, 6.5, 3.5), (15, 6, 5.0, 2.5), (20, 6, 3.5, 1.0)]
    pine = np.zeros(g.key.shape, bool)
    for z0, h, r0, r1 in tiers:
        pine |= tier(g, z0, h, r0, r1, PINE[1])
    # underside of each tier: the bottom layer of a tier where nothing of the tree is right below and it overhangs
    below = np.zeros_like(pine)
    below[:, :, 1:] = pine[:, :, :-1]
    g.paint(pine, PINE[1])
    under = pine & ~below
    lay = np.zeros_like(pine)
    for z0, h, r0, r1 in tiers:
        lay |= (g.Z > z0) & (g.Z < z0 + 1)
    g.paint(pine & lay & under, PINE[0])
    # snow (Max's fix, 2026-12-11: the half-stud rings on every step were barely seen from the lawn): a 1-stud collar
    # of snow on each tier's rim (1 stud tall, the rim's outer stud) and drips down the rim's face between the bulbs,
    # plus the top layer under the star. The collar sits where a level camera sees it: on the widest edge
    rr = np.sqrt(g.X ** 2 + g.Y ** 2)
    snow = np.zeros_like(pine)
    for t, (z0, h, r0, r1) in enumerate(tiers):
        snow |= (g.Z > z0 + 1) & (g.Z < z0 + 2) & (rr <= r0) & (rr > r0 - 1)
    top_z0, top_h = tiers[-1][0], tiers[-1][1]
    snow |= pine & (g.Z > top_z0 + top_h - 1)
    g.paint(snow, SNOW)
    for t, (z0, h, r0, r1) in enumerate(tiers):
        for n in range(8):
            a = np.radians(45 * n + 22.5 * (t % 2) + 22.5)            # between the baubles and bulbs
            x, y = np.round((r0 - 0.5) * np.cos(a) * 2) / 2, np.round((r0 - 0.5) * np.sin(a) * 2) / 2
            g.box(x - 0.5, x + 0.5, y - 0.5, y + 0.5, z0, z0 + 1, SNOW)
    # baubles under each tier's rim and bulbs on the rim, in turn around the tree (fixed angles, so it is the same
    # every build); a bauble is 1 x 1 x 1 hung right under the rim's lowest layer
    rng = [0, 45, 90, 135, 180, 225, 270, 315]
    bulbs = ('bulbRed', 'bulbGold', 'bulbBlue')
    for t, (z0, h, r0, r1) in enumerate(tiers[:3]):
        for n, a in enumerate(rng):
            a = np.radians(a + 22.5 * (t % 2))
            r = r0 - 1.0
            x, y = np.round(r * np.cos(a) * 2) / 2, np.round(r * np.sin(a) * 2) / 2
            if n % 2 == 0:
                g.box(x - 0.5, x + 0.5, y - 0.5, y + 0.5, z0 - 1, z0, 'xmasRed' if (n // 2 + t) % 2 else 'flowerYellow')
            else:
                rb = r0 - 0.5
                x, y = np.round(rb * np.cos(a) * 2) / 2, np.round(rb * np.sin(a) * 2) / 2
                g.box(x - 0.5, x + 0.5, y - 0.5, y + 0.5, z0 + 1, z0 + 2, bulbs[(n // 2 + t) % 3], stud=False)
    # the star: two crossed 1-stud plates (a plus with a filled middle and short diagonals), on a stem
    top = 26
    g.box(-0.5, 0.5, -0.5, 0.5, top, top + 1, 'starGold', stud=False)
    for (ax, ay) in ((1, 0), (0, 1)):
        hw = 0.5
        g.box(-hw if ax == 0 else -2.5, hw if ax == 0 else 2.5, -hw if ay == 0 else -2.5, hw if ay == 0 else 2.5,
              top + 2, top + 3, 'starGold', stud=False)
        g.box(-hw if ax == 0 else -1.5, hw if ax == 0 else 1.5, -hw if ay == 0 else -1.5, hw if ay == 0 else 1.5,
              top + 1, top + 4, 'starGold', stud=False)
    g.box(-0.5, 0.5, -0.5, 0.5, top + 1, top + 5, 'starGold', stud=False)


# ---------------------------------------------------------------------------------------------------------- gifts
def gift(g, x0, y0, z0, sx, sy, sz, wrap, ribbon, bow=True):
    """a wrapped box: the wrap, a 1-stud ribbon band round it each way (over the top and down the sides), a bow on
    top (two 1-stud loops and a knot)"""
    g.box(x0, x0 + sx, y0, y0 + sy, z0, z0 + sz, wrap)
    cx, cy = x0 + sx / 2, y0 + sy / 2
    g.box(cx - 0.5, cx + 0.5, y0, y0 + sy, z0, z0 + sz, ribbon)
    g.box(x0, x0 + sx, cy - 0.5, cy + 0.5, z0, z0 + sz, ribbon)
    top = z0 + sz
    if not bow:
        return
    g.box(cx - 0.5, cx + 0.5, cy - 0.5, cy + 0.5, top, top + 0.5, ribbon)            # knot
    g.box(cx - 1.5, cx - 0.5, cy - 0.5, cy + 0.5, top, top + 1, ribbon)              # loops
    g.box(cx + 0.5, cx + 1.5, cy - 0.5, cy + 0.5, top, top + 1, ribbon)


def gift_pile(g):
    """three wrapped boxes: a big red one, a green one beside it, a small white one on the big one"""
    gift(g, -4, -2.5, 0, 4, 4, 3, 'xmasRed', 'flowerYellow', bow=False)     # the small box stands where its bow was
    gift(g, 0.5, -2, 0, 3, 3, 3, 'leafC', 'cloud')
    gift(g, -3.5, -2, 3, 3, 3, 2, 'cloud', 'xmasRed')


# ---------------------------------------------------------------------------------------------------------- lights
def fence_lights(g):
    """string lights for one FenceRails bay, laid on the rail's snow (Max's fix, 2026-12-11: the sample's dark wire
    sagging between the posts read as a heavy line across the plots' bunting, and its bulbs cut into the top rail).
    A green half-stud string on the front half of SnowCap_FenceRails' snow (top rail at 4, snow 4 to 4.5), from post
    face to post face (x -3 to 3), and three upright 1-stud Neon bulbs (red, gold, blue) on half-stud sockets of the
    string's green. Place it with SnowCap_FenceRails, at the rail's pivot: without the cap it floats half a stud"""
    g.box(-3, 3, -0.5, 0, 4.5, 5, WIRE, stud=False)
    for x0, bulb in ((-2.5, 'bulbRed'), (-0.5, 'bulbGold'), (1.5, 'bulbBlue')):
        g.box(x0, x0 + 1, -0.5, 0.5, 4.5, 5, WIRE, stud=False)                  # socket, on the string
        g.box(x0, x0 + 1, -0.5, 0.5, 5, 6, bulb, stud=False)


PROPS = {
    'ChristmasTree': (christmas_tree, ((-9, 9), (-9, 9), (0, 32)), dict(collide=[], shadow=True,
                                                                           foliage=[PINE[0], PINE[1], SNOW],
                                                                           budget=4500)),   # stats.py's tree budget
    'GiftPile': (gift_pile, ((-5, 5), (-3.5, 3.5), (0, 6.5)), dict(collide=[], shadow=True, budget=700)),
    'FenceLights': (fence_lights, ((-3, 3), (-1, 1), (0, 6)), dict(collide=[], shadow=False,
                                                                    float=[WIRE, 'bulbRed', 'bulbGold', 'bulbBlue'],
                                                                    budget=400)),
}
for _n in CAPPED:
    _b, _bounds, _s = snow_cap(_n)
    _s['budget'] = 1500 if _n in ('TreeL', 'TreeM') else 800
    PROPS['SnowCap_' + _n] = (_b, _bounds, _s)


# ---------------------------------------------------------------------------------------------------------- views only
def _snowy(name):
    """the hub prop with its cap on, for the render sheets only (kit `xmasview`; never built into a GLB)"""
    fn = hub.PROPS[name][0]
    cap_fn, bounds, _ = snow_cap(name)

    def build(g):
        fn(g)
        prop = g.key.copy()
        cap = g.__class__(*[tuple(b) for b in bounds])
        cap_fn(cap)
        g.paint(cap.key > 0, SNOW)
    return build, bounds, dict(hub.PROPS[name][2])


VIEW_PROPS = {'Snowy_' + n: _snowy(n) for n in CAPPED}
VIEW_PROPS.update({k: PROPS[k] for k in ('ChristmasTree', 'GiftPile', 'FenceLights')})


def _place(g, fn, dx, colour=None):
    """views only: build `fn` in a scratch grid with g's bounds and copy it into g shifted dx studs along x"""
    hi = g.lo + np.array(g.n) * CELL
    tmp = g.__class__(*[(float(a), float(b)) for a, b in zip(g.lo, hi)])
    fn(tmp)
    k = int(round(dx / CELL))
    key, stud = np.roll(tmp.key, k, axis=0), np.roll(tmp.stud, k, axis=0)
    for idx in np.unique(key[key > 0]):
        m = key == idx
        g.paint(m, colour or tmp.names[idx - 1])
        g.stud[m] = stud[m]


def _lit_fence(g):
    """views only: a bay as placed for Christmas: two capped posts, the capped rails and the lights"""
    for cx in (-4, 4):
        _place(g, hub.PROPS['FencePost'][0], cx)
        _place(g, PROPS['SnowCap_FencePost'][0], cx, SNOW)
    _place(g, hub.PROPS['FenceRails'][0], 0)
    _place(g, PROPS['SnowCap_FenceRails'][0], 0, SNOW)
    _place(g, fence_lights, 0)


VIEW_PROPS['LitFence'] = (_lit_fence, ((-5, 5), (-1.5, 1.5), (0, 8)), dict(collide=[], shadow=True))
