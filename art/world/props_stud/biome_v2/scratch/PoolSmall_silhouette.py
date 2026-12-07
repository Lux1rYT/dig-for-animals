"""PoolSmall, silhouette-led variant (biome 5, Sudsy Springs).

Primary: a hollow chunky d16 rim (inner d12) on the ground: a studded 1-stud coping whose lip overhangs a recessed
wall by 0.5 (the bullnose shadow line) and a 1-stud ledgeShade toe (the ground row, and the anchor along the bottom of
the drop-view outline). Signature: three half-sunk suds bubbles (d6, d4, d3, smooth cap with a foamShade foot) stepping
down from the back rim round the right side; the d6 crests over the back rim, so every pit-side outline gets its one
bump. Water: solid, 0.5 under the rim top behind a 1-stud ledgeShade waterline; three steps: poolDeep water, a 1-stud
poolWater ripple ring standing 0.5 proud round the bubbles' waterline (their collar) and a d4 glowNeon middle. Foam:
six soft puffs seated on the coping, thickest on the pit side, the biggest carrying a foamShade paw print.

Round forms: whole-stud rule-7 profiles for the rim and every footprint that meets a studded top; the bubbles and puffs
are rule-7 profiles at half scale (d6 = the d12 rows on the half-stud grid), drawn smooth.

Axes: voxkit/Blender, X right, Y back, Z up; the pit side (camera) is +Y. Origin: middle of the footprint, z = 0.
"""
import numpy as np

NAME = 'PoolSmall'
BOUNDS = ((-8, 8), (-8, 8), (0, 7))
SETUP = dict(collide=[], shadow=True, budget=2000, meshes=7)
COLOURS = {'poolDeep': (158, 204, 194, 'water')}   # poolWater's shade: Oklab L 0.81, hue +11 toward violet

# whole-stud half-widths per row from the axis (research rule 7)
D16 = [8, 8, 8, 7, 7, 6, 5, 3]
D12 = [6, 6, 5, 5, 4, 2]
D10 = [5, 5, 4, 4, 2]
D8 = [4, 4, 3, 2]
D6 = [3, 3, 2]
D4 = [2, 1]
D2 = [1]

RIM_TOP = 3.0          # coping top
WATER = 2.5            # water top: 0.5 under the rim top
WALL = 2.0             # coping underside / water slab bottom


def disc(g, cx, cy, prof, grain=1.0):
    """cells inside a round disc whose rows (grain thick, counted from the axis) have the given half-widths"""
    dx = np.abs(g.X - cx)
    dy = np.abs(g.Y - cy)
    k = np.floor(dy / grain + 1e-9).astype(int)
    hw = np.zeros(g.X.shape)
    for i, h in enumerate(prof):
        hw[k == i] = h * grain
    return dx < hw


def zr(g, z0, z1):
    return (g.Z > z0) & (g.Z < z1)


def shift(m, dx, dy):
    out = np.zeros_like(m)
    nx, ny = m.shape[0], m.shape[1]
    xs = slice(max(dx, 0), nx + min(dx, 0)); xd = slice(max(-dx, 0), nx + min(-dx, 0))
    ys = slice(max(dy, 0), ny + min(dy, 0)); yd = slice(max(-dy, 0), ny + min(-dy, 0))
    out[xd, yd] = m[xs, ys]
    return out


def erode(m, n=1):
    for _ in range(n):
        e = m.copy()
        for a in (-1, 0, 1):
            for b in (-1, 0, 1):
                e &= shift(m, a, b)
        m = e
    return m


def dilate(m, n=1):
    for _ in range(n):
        e = m.copy()
        for a in (-1, 0, 1):
            for b in (-1, 0, 1):
                e |= shift(m, a, b)
        m = e
    return m


PROF = {8: D16, 6: D12, 5: D10, 4: D8, 3: D6, 2: D4, 1: D2}


def bubble(g, cx, cy, zc, P, z_from, base_top=None):
    """a smooth ball on the half-stud grid: P = half-widths (cells) of the layers above the centre, each layer a clean
    rule-7 disc (the d6 ball is the d12 profile at half scale); below the centre the layers mirror down to z_from.
    Layers that end at or under base_top stand on the whole-stud footprint, so a studded top they cover keeps whole
    studs round them"""
    m = np.zeros(g.X.shape, bool)
    for i, hw in enumerate(P):
        d = disc(g, cx, cy, PROF[hw], 0.5)
        for z0 in [zc + 0.5 * i] + ([zc - 0.5 * (i + 1)] if zc - 0.5 * (i + 1) >= z_from - 1e-9 else []):
            dd = disc(g, cx, cy, PROF[(hw + 1) // 2], 1.0) if base_top is not None and z0 + 0.5 <= base_top + 1e-9 else d
            m |= dd & zr(g, z0, z0 + 0.5)
    return m


def prune(m2):
    """drop cells of a 2D mask with fewer than two 4-neighbours (no lone nubs)"""
    while True:
        n = sum(shift(m2, a, b).astype(int) for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)))
        bad = m2 & (n < 2)
        if not bad.any():
            return m2
        m2 = m2 & ~bad


def puff(g, cx, cy, z0, P, n_base=1):
    """a soft foam puff: the lowest n_base half-stud layers on a whole-stud rule-7 footprint (so a studded top it sits
    on keeps whole studs round it), the layers above on the half-stud grid and never wider than that footprint"""
    base = disc(g, cx, cy, PROF[P[0] // 2], 1.0)
    m = np.zeros(g.X.shape, bool)
    for i, hw in enumerate(P):
        d = base if i < n_base else disc(g, cx, cy, PROF[hw], 0.5) & base
        m |= d & zr(g, z0 + 0.5 * i, z0 + 0.5 * (i + 1))
    return m


def build(g):
    foot = disc(g, 0, 0, D16)
    inner = disc(g, 0, 0, D12)
    pool = disc(g, 0, 0, D10)
    # ---- rim: ledgeShade toe and a softWhite wall, both 0.5 under the coping's lip, then the studded coping
    tucked = erode(foot)
    g.paint(tucked & zr(g, 0, 1), 'ledgeShade')
    g.paint(tucked & zr(g, 1, WALL), 'softWhite')
    g.paint(foot & ~inner & zr(g, WALL, RIM_TOP), 'softWhite')
    # ---- waterline and water (solid), flush at WATER: deep water round a d4 glowing middle
    g.paint(inner & ~pool & zr(g, WALL, WATER), 'ledgeShade')
    g.paint(pool & zr(g, WALL, WATER), 'poolDeep', stud=False)
    tx, ty = 2, 1
    g.paint(disc(g, tx, ty, D4) & zr(g, WALL, WATER), 'glowNeon', stud=False)
    # ---- signature: three half-sunk suds bubbles (d6, d4, d3) rising behind the glow and over the back rim
    big = bubble(g, 1, -5, 3.5, [6, 6, 5, 5, 4, 2], WATER, base_top=3.5)     # top 6.5, leans on the back coping
    mid = bubble(g, -3, -3, 3.0, [4, 4, 3, 2], WATER, base_top=3.5)          # top 5.0
    small = bubble(g, -3.5, 0, 2.5, [3, 3, 2], WATER)                        # top 4.0, in the water
    g.paint(big | mid | small, 'cap', stud=False)
    # ---- ripple ring: 1 stud of pale poolWater, 0.5 proud, round the bubbles where they meet the water (their collar)
    meet = (big | mid | small)[:, :, int(round((WATER + 0.25 - g.lo[2]) / 0.5))]
    blocks = meet.reshape(meet.shape[0] // 2, 2, meet.shape[1] // 2, 2).any(axis=(1, 3))      # whole studs it touches
    grown = dilate(blocks, 1).repeat(2, 0).repeat(2, 1)                                       # one stud out, whole studs
    glow2 = g.key[:, :, int(round((WATER - 0.25 - g.lo[2]) / 0.5))] == g.k('glowNeon')
    ring2 = prune(grown & ~meet & pool[:, :, 0] & ~glow2)
    ring = ring2[:, :, None] & zr(g, WATER - 0.5, WATER + 0.5) & ~(g.key == g.k('cap'))
    g.paint(ring, 'poolWater', stud=False)
    # ---- foam: six soft puffs seated on the coping (none over the water, so the camera keeps the water), sizes
    # stepping down from the pit side (+Y): the d6 pillow with a flat d5 top for the paw print, a d4, then d2s
    puffs = [  # (x, y, z0, layer half-widths in half-stud cells, whole-stud base layers)
        (-2, 6, 2.5, [6, 6, 5], 2),                  # the pillow
        (3, 7, 2.5, [4, 4, 4, 3], 2),                # a d4 on the front coping, down to the water at its inner edge
    ]
    dollops = [(6, 4), (-6, 4), (7, 0), (-7, -1)]   # flat 2 x 2 dabs round the coping, all cap (too small for a shade)
    foam = np.zeros(g.X.shape, bool)
    for (x, y, z0, P, nb) in puffs:
        foam |= puff(g, x, y, z0, P, nb)
    foam &= foot & (g.Z > WATER) & (g.key == 0)
    g.paint(foam, 'cap', stud=False)
    # ---- paw print on the pillow's top, toes toward the wall (-Y)
    px, py = -2.0, 6.0
    paw = np.zeros(g.X.shape, bool)
    for (x0, x1, y0, y1) in [(-1, 1, 0.5, 2.0),                       # pad 2 x 1.5
                             (-2, -1, -1.0, 0.0), (1, 2, -1.0, 0.0),  # side toes
                             (-0.5, 0.5, -1.5, -0.5)]:                # middle toe
        paw |= (g.X > px + x0) & (g.X < px + x1) & (g.Y > py + y0) & (g.Y < py + y1)
    capk = g.k('cap')
    occ = g.key > 0
    above = np.zeros_like(occ); above[:, :, :-1] = occ[:, :, 1:]
    top_cap = (g.key == capk) & ~above
    # ---- foamShade undersides: every cap cell that sits on something else and carries more cap (a lone
    # one-layer column stays cap, so no lobe turns all lilac)
    iscap = g.key == capk
    below = np.zeros_like(occ); below[:, :, 1:] = iscap[:, :, :-1]
    capabove = np.zeros_like(occ); capabove[:, :, :-1] = iscap[:, :, 1:]
    g.paint(iscap & ~below & capabove, 'foamShade', stud=False)
    dab = np.zeros(g.X.shape, bool)
    for (x, y) in dollops:
        dab |= puff(g, x, y, RIM_TOP, [2, 2], 1)
    g.paint(dab & foot & (g.key == 0), 'cap', stud=False)
    g.paint(top_cap & paw & zr(g, 3.5, 4.0), 'foamShade', stud=False)
    tidy_water(g)


def tidy_water(g):
    """fold water cells that show alone from above (slivers between the bubbles, the ring, the glow and the waterline)
    into the water tone their settled neighbours show; a sliver with no water beside it becomes the bubble's foot"""
    wet = [g.k(n) for n in ('poolDeep', 'poolWater', 'glowNeon')]
    capk = g.k('cap')
    lo_i = int(round((WALL - g.lo[2]) / 0.5)); hi_i = int(round((WATER + 0.5 - g.lo[2]) / 0.5))
    N4 = ((1, 0), (-1, 0), (0, 1), (0, -1))
    for _ in range(6):
        occ = g.key > 0
        nz = occ.shape[2]
        top = np.where(occ.any(2), nz - 1 - np.argmax(occ[:, :, ::-1], axis=2), -1)
        col = np.take_along_axis(g.key, np.maximum(top, 0)[:, :, None], 2)[:, :, 0] * (top >= 0)
        W, H = col.shape

        def nbs(x, y):
            return [(x + a, y + b) for a, b in N4 if 0 <= x + a < W and 0 <= y + b < H]
        lone = {(x, y) for x, y in zip(*np.nonzero(np.isin(col, wet)))
                if sum(1 for p in nbs(x, y) if col[p] == col[x, y]) < 2}
        if not lone:
            return
        for x, y in sorted(lone):
            votes = [col[p] for p in nbs(x, y) if p not in lone and col[p] in wet and col[p] != col[x, y]]
            g.key[x, y, lo_i:hi_i] = 0
            g.stud[x, y, lo_i:hi_i] = False
            if votes:
                c = max(set(votes), key=votes.count)
                up = hi_i if c == g.k('poolWater') else hi_i - 1      # the ripple ring stands 0.5 proud
                g.key[x, y, lo_i:up] = c
            elif any(col[p] == capk for p in nbs(x, y)):
                g.key[x, y, lo_i:hi_i] = capk
            else:                                            # nothing to fold into: put it back
                g.key[x, y, lo_i:hi_i if col[x, y] == g.k('poolWater') else hi_i - 1] = col[x, y]
