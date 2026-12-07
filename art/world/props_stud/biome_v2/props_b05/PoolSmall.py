"""Adopted into the kit 2026-12-05 (fix round 2: won the blind panel 3-0 as r2_a, then the final A/B against it);
the fix-round-1 version is in props_b05_v3/, the original in props_b05_v2/.

PoolSmall, Sudsy Springs (biome 5): design round 2, polish of direction A (PoolSmall_r2_a).

A round foot-bath tub, 15 studs across. A thick white rim on a dark green base band holds teal water. The water
sits 1 stud below the rim. A bank of white suds rises over the back rim. On the camera side a white foam raft carries
a violet paw print.

Parts, bottom to top, and why:
- Base band: ledgeShade, z 0-1, the full footprint. It is the dark ground row that stands in for the missing shadow.
- Wall and rim: softWhite, z 1-3.5. The outer wall is a true circle (r 7.6) on the half-stud lattice. Every cell
  corner is at r 7.906 or less, so nothing reaches past r 8 and the square's corners stay empty. The rim top is
  softWhite and studded. It is no longer a lighter cap top on a softWhite wall, so rule 9 holds (FIX 1). The water's
  edge (R_IN 5.9) runs on whole studs, rows 11, 11, 11, 9, 9, 7 studs across. That keeps the rim at about 2 studs
  wide and leaves no half-stud slivers on its studded top. The stepped inner edge reads well at gdrop.
- Waterline: a 1-stud ledgeShade band (rule 13) on the rim's inner wall just above the water. (Inspection 4,
  REV-003: it was half a stud with the water 1 stud under the rim; the water now sits 1.5 under. No visible change
  in the game views: out/b05r2/pool_wl/wl_vs_merged.jpg.)
- Water: poolDeep, smooth, top at z 2.0 (1.5 studs under the rim). Two 2 x 1 stud ripple bars sit flush in it, in
  water. They are 2 studs long and 1 stud wide, as FIX 5 asks.
- Raft: a cap disc (centre -2.75, 2.75, r 3.4), front right, top at z 3.0. That is half a stud under the rim top, so
  the plate reads as separate from the rim (FIX 3). It stops inside the 1-stud outer band (7.6 / 6.65), so the round
  rim runs on unbroken across its front. Its water edge keeps the true circle. A foamShade skirt, half a stud deep,
  rings it flush with the water. Water cells pinched between the raft and the rim's inner edge join the raft, so
  there is no dark wedge or single-cell notch at the junction (the old gdrop gap cell). The outline is a disc cut by
  two circles, so it is symmetric about its own diameter. The raft is foam (cap), as PLAN's story gives it: "a paw
  print on the pit-side foam".
- Paw: pop (violet, the one accent), studded. It is embossed half a stud, so its top is flush with the rim top. It is
  5 x 5 studs, about the start's size.
  - Pad: a stepped rounded triangle, an apex half a stud high, then 2 studs wide, then 3 studs wide.
  - Toes: the two inner toes are 1 x 1 stud. The two outer toes are 1 x 1.5 studs and sit lower, so the four toes
    make an arc. The drop camera shortens Y by about 0.6, so the 1.5-stud outer toes read as slight ovals on screen.
  - Each part is whole studs on its own lattice, so only the apex row and the toe halves are smooth (2.5 stud2).
- Suds: six balls on the half-stud lattice. Each ball fills only empty cells, so it rests on the rim, the water or a
  bigger ball.
  - Sizes: 1 big (r 3, crest z 6.25, back left of centre), 2 medium (r 2.25, back right and on the left rim) and 3
    small (r 1.5: raised in the big ball's right crease, on the water at its left foot, and on the right rim).
  - Tones: one cap body. foamShade only on the bottom tier (cells resting on the tub or the water) and in the
    creases (a smaller ball's cells against a bigger ball) (FIX 4).
  - Rim studs a ball half covers are lapped over by foam (foamShade), as are rim scraps under 2 stud2 between
    balls. So the rim keeps whole studs and rule 6 holds.
  - No foam sits on the water in front of the pile: the start's front-centre dome (E) is gone (FIX 5). Across the
    centre the suds now end at y -3.25 against the start's -0.75, 2.5 studs further back, so the middle of the
    pool is open water.

Numbers (check_prop): 1284 triangles (budget 2000), 7 tone meshes (cap 7), 1 piece, CHECK OK.
Smooth top share: 12%, counted honestly WITH the rim. The plastic top is 48.75 stud2: softWhite 35 studded + 3.25
smooth, and pop 8 studded + 2.5 smooth. So 5.75 stud2 is smooth, 11.8%. The rim alone is 3.25 of 38.25 (8.5%).
Its smooth part is the outer circle's half-stud fringe. That fringe cannot be completed to whole studs without
passing r 8.
The raft's 23.75 stud2 cap top is exempt by kind, like all the foam. If it were counted as smooth plastic, the share
would be 29.5 of 72.5, 41%. So rule 6 holds only because the raft is foam (the start's ledge was cap too).
Water top: 45 stud2 (41 poolDeep + 4 ripple bars), against the start's 47. The open middle is larger, but the
whole-stud rim is a little wider and the raft is a little bigger.

FOR REVIEW:
- The raft is cap next to the softWhite rim. It is a foam body with a foamShade skirt, not a lit top on plastic, but
  a reviewer may read it as a lighter tone.
- The paw's pad comes within half a stud of the rim's front inner edge. At gdrop the pad's front face hides behind the
  rim, so the pad seems to touch the rim.
- The big ball shows thin half-stud terraces. They are rounder than the start's tiers, but still stepped.
- The rim's outer fringe is smooth: about 3 stud2 of half-stud cells on the true circle.

Tried and dropped (render rounds 1-6):
- A softWhite studded plate: it merged with the rim. The foam (cap) raft replaced it.
- A true-circle water edge: 21.7% smooth. The whole-stud edge replaced it.
- A raft reaching the outer wall: it broke the rim's front. The inset replaced it, at a cost of 1.75 stud2 of water.
- A whole-stud T pad: it read as a Tetris piece. 1 x 2 bar toes read as a crown at 1:1. A pad with a 1-stud apex
  merged with the toes into a blob. All-oval toes over a trapezoid pad read weaker.
- Tiny bubbles on the water by the raft (a 2-stud puck, then small balls): they read as debris and were dropped.
- Squashed, wider balls (height 0.8 x width): they showed contour-ring terraces like the cake tiers and cost 2.5
  stud2 of water.
- No ripple bars: the water read flat.
- A lilac edge on the raft's own top instead of the skirt: near identical; the skirt was kept.
- 1-stud courses on the big domes: they looked like cake tiers.
"""
import numpy as np

NAME = 'PoolSmall'
BOUNDS = ((-8, 8), (-8, 8), (0, 6.5))
SETUP = dict(collide=[], shadow=True, budget=2000, meshes=7)
COLOURS = {'poolDeep': (130, 205, 190, 'water')}   # hue 168, poolWater 156: a 12-degree tone step (rule 8)

R_OUT = 7.6            # outer wall: a true circle on the half-stud lattice, every cell corner inside r 8
R_IN = 5.9             # the water's edge: a 2-stud rim (whole-stud rows 11, 11, 11, 9, 9, 7 across)
R_BAND = 6.65          # the 1-stud outer band kept in front of the raft (7.6 / 6.65 is whole studs)
BASE = 1.0             # top of the dark base band
WATER = 2.0            # water surface: 1.5 studs under the rim top, so the waterline band is 1 stud (rule 13)
RIM_TOP = 3.5
RAFT = (-2.75, 2.75, 3.4)     # the paw's foam raft: centre x, y and radius of its disc
RAFT_TOP = 3.0         # half a stud under the rim top
RAFT_INSET = True      # True: the raft stops inside the outer band, so the rim runs on round its front
RAFT_KEY = 'cap'       # the raft's top (foam)
LIP_KEY = 'foamShade'  # the foam's bottom tier round the raft
LIP = 'skirt'          # 'skirt': a half-stud lilac ring flush with the water round the raft; 'edge': the raft's own
                       # edge cells over the water lilac; None: no lip
WHOLE = True           # the water's edge and the raft in whole studs (see plan())
CLOSE = 1.0            # water cells this close to both the raft and the rim join the raft: no notch
LAP = True             # foam laps over rim studs it half covers, and over small rim scraps (rule 6)
PAW_UP = True          # the paw stands half a stud proud of the raft (top flush with the rim top)

# the suds: balls (centre x, y, z, radius, course height[, height / width]), first = biggest; each ball fills only
# empty cells, so it rests on the rim, the water or a bigger ball. 1 big, 2 medium, 3 small, all at the back
LOBES = [(1.25, -5.75, 3.25, 3.0, 0.5),    # big, over the back rim left of centre: crest 6.25
         (-3.0, -5.25, 3.0, 2.25, 0.5),    # medium, back right
         (5.25, -3.0, 3.0, 2.25, 0.5),     # medium, on the left rim
         (-1.0, -4.5, 4.0, 1.5, 0.5),      # small, in the crease between the big and the right medium, raised
         (3.5, -3.75, 2.75, 1.5, 0.5),     # small, on the water at the foot of the big and the left medium
         (-5.75, -2.0, 3.25, 1.5, 0.5),    # small, on the right rim
         ]
GLINT = 'water'
GLINTS = [(2.0, 4.0, 0.0, 1.0), (3.0, 5.0, 2.0, 3.0)]    # x0, x1, y0, y1: 2 x 1 stud ripple bars, flush

PAW = ['..XX..XX..',     # inner toes: 1 x 1 stud
       '..XX..XX..',
       '..........',
       'XX......XX',     # outer toes: 1 x 1.5 studs, lower: the four toes make an arc
       'XX......XX',
       'XX..XX..XX',     # the pad: a stepped rounded triangle, apex half a stud, then 2 and 3 studs wide
       '...XXXX...',
       '...XXXX...',
       '..XXXXXX..',
       '..XXXXXX..']     # 5 x 5 studs, rows from the back (toes) to the camera side (pad)
PAW_AT = (0.25, -0.25)     # the paw's centre, from the raft's centre
PAW_KEY = 'pop'


def zr(g, z0, z1):
    return (g.Z > z0) & (g.Z < z1)


def offsets(rad):
    k = int(np.ceil(rad / 0.5))
    return [(i, j) for i in range(-k, k + 1) for j in range(-k, k + 1) if (i * 0.5) ** 2 + (j * 0.5) ** 2 <= rad * rad + 1e-9]


def shift(m, i, j):
    out = np.zeros_like(m)
    H, W = m.shape
    out[max(i, 0):H + min(i, 0), max(j, 0):W + min(j, 0)] = m[max(-i, 0):H + min(-i, 0), max(-j, 0):W + min(-j, 0)]
    return out


def dilate(m, rad):
    out = np.zeros_like(m)
    for i, j in offsets(rad):
        out |= shift(m, i, j)
    return out


def erode(m, rad):
    return ~dilate(~m, rad)


def grow2(m):
    """a plan mask grown by one cell in the four directions"""
    return m | shift(m, 1, 0) | shift(m, -1, 0) | shift(m, 0, 1) | shift(m, 0, -1)


def components(m):
    """the 4-connected pieces of a plan mask"""
    lab = np.zeros(m.shape, int)
    out = []
    for i, j in zip(*np.nonzero(m)):
        if lab[i, j]:
            continue
        lab[i, j] = len(out) + 1
        stack = [(i, j)]
        while stack:
            a, b = stack.pop()
            for c, d in ((a + 1, b), (a - 1, b), (a, b + 1), (a, b - 1)):
                if 0 <= c < m.shape[0] and 0 <= d < m.shape[1] and m[c, d] and not lab[c, d]:
                    lab[c, d] = lab[i, j]
                    stack.append((c, d))
        out.append(lab == lab[i, j])
    return out


def grow6(m):
    out = m.copy()
    out[1:] |= m[:-1]; out[:-1] |= m[1:]
    out[:, 1:] |= m[:, :-1]; out[:, :-1] |= m[:, 1:]
    out[:, :, 1:] |= m[:, :, :-1]; out[:, :, :-1] |= m[:, :, 1:]
    return out


def stud_of(c):
    """the centre of the whole stud a cell lies in (stud edges on half-integers, like the 7.6 circle's edge)"""
    return np.floor(c - 0.5) + 1.0


def plan(g, f):
    """plan masks (x, y): foot, solid, raft, rim, pool. The rim (plastic) meets the water and the raft only along
    whole-stud edges when whole=True, so its studded top has no half-stud slivers there; the raft (foam) keeps its
    true circle where it meets the water"""
    X, Y = g.X[:, :, 0], g.Y[:, :, 0]
    r = np.hypot(X, Y)
    foot = r < R_OUT
    px, py, pr = f['raft']
    qx, qy = stud_of(X), stud_of(Y)
    rq = np.hypot(qx, qy)
    ring = foot & ((rq >= f['r_in']) if f['whole'] else (r >= f['r_in']))
    fine = (np.hypot(X - px, Y - py) < pr) & foot
    if f['whole']:
        raft = (fine & ~ring) | (ring & (np.hypot(qx - px, qy - py) < pr))
    else:
        raft = fine
    if f['inset']:
        raft &= (rq < R_BAND) if f['whole'] else (r < R_BAND)
    if f['whole']:            # no lone stud of raft in the rim
        for _ in range(2):
            n = sum(shift(raft, i, j).astype(int) for i, j in ((2, 0), (-2, 0), (0, 2), (0, -2)))
            raft &= ~ring | (n >= 2)
    if f['close']:            # fill the notches where the raft meets the rim's inner edge: no thin water wedge
        near = dilate(raft, f['close'] + 0.5)
        raft |= foot & ~ring & dilate(raft, f['close']) & dilate(ring, f['close'])
        for _ in range(4):    # any water cell held on three sides, or on two opposite sides, near the raft
            solid = ring | raft
            sh = [shift(solid, i, j) for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))]
            n = sum(m.astype(int) for m in sh)
            opp = (sh[0] & sh[1]) | (sh[2] & sh[3])
            raft |= foot & ~solid & ((n >= 3) | opp) & near
    solid = ring | raft
    return foot, solid, raft, solid & ~raft, foot & ~solid


def build(g, flags=None):
    f = dict(r_in=R_IN, raft=RAFT, raft_top=RAFT_TOP, inset=RAFT_INSET, raft_key=RAFT_KEY, lip_key=LIP_KEY, lip=LIP,
             close=CLOSE, paw_up=PAW_UP, lobes=LOBES, lap=LAP, glints=GLINTS,
             paw=PAW, paw_at=PAW_AT, whole=WHOLE)
    f.update(flags or {})
    foot2, solid2, raft2, rim2, pool2 = plan(g, f)
    col = lambda m: np.repeat(m[:, :, None], g.n[2], 2)
    foot, raft, rim, pool = col(foot2), col(raft2), col(rim2), col(pool2)
    RT = f['raft_top']
    touch = lambda m: shift(m, 1, 0) | shift(m, -1, 0) | shift(m, 0, 1) | shift(m, 0, -1)

    # ---- the tub: dark base band, white wall, studded white rim top, sunk water, dark waterline course
    g.paint(foot & zr(g, 0, BASE), 'ledgeShade')
    g.paint(rim & zr(g, BASE, RIM_TOP), 'softWhite')
    g.paint(raft & zr(g, BASE, RT - 0.5), 'softWhite')
    g.paint(pool & zr(g, BASE, WATER), 'poolDeep', stud=False)
    g.paint(col(rim2 & touch(pool2)) & zr(g, WATER, RIM_TOP - 0.5), 'ledgeShade')   # waterline course, inner wall

    # ---- the foam raft inside the rim at the front right: cap top half a stud under the rim, lilac water edge
    g.paint(raft & zr(g, RT - 0.5, RT), f['raft_key'], stud=False)
    if f['lip'] == 'edge':
        g.paint(col(raft2 & touch(pool2)) & zr(g, RT - 0.5, RT), f['lip_key'], stud=False)
    elif f['lip'] == 'skirt':
        g.paint(col(pool2 & touch(raft2)) & zr(g, WATER - 0.5, WATER), f['lip_key'], stud=False)

    # ---- ripple bars on the water
    for x0, x1, y0, y1 in f['glints']:
        m = (g.X > x0) & (g.X < x1) & (g.Y > y0) & (g.Y < y1) & pool & zr(g, WATER - 0.5, WATER)
        g.paint(m, GLINT, stud=False)
    tub = g.key > 0

    # ---- suds: balls, one white body, lilac on the bottom tier (cells resting on the tub or the water) and in the
    #      creases (a smaller ball's cells against a bigger ball)
    lobes = f['lobes']
    n = len(lobes)
    inside = np.zeros((n,) + g.X.shape, bool)
    for i, lobe in enumerate(lobes):
        cx, cy, cz, rr, step = lobe[:5]
        sq = lobe[5] if len(lobe) > 5 else 1.0      # height / width: under 1 a wider, lower ball
        zq = cz + (np.floor((g.Z - cz) / step) + 0.5) * step if step > 0.5 else g.Z
        inside[i] = ((g.X - cx) ** 2 + (g.Y - cy) ** 2 + ((zq - cz) / sq) ** 2 < rr * rr) & foot & ~tub
    owner = np.where(inside.any(0), inside.argmax(0), -1)      # the first (bigger) ball wins where they overlap
    foam = owner >= 0
    crease = np.zeros_like(foam)
    for i in range(1, n):
        crease |= (owner == i) & grow6(foam & (owner >= 0) & (owner < i))
    if f['lap']:              # the rim keeps whole studs: where foam covers part of a rim stud it laps over the rest of
        k0 = int(round(RIM_TOP / 0.5)) - 1      # it, and rim scraps smaller than two studs between the balls go under foam
        top = np.zeros(g.n[:2], bool)
        top[:] = (g.key[:, :, k0] > 0) & rim2
        covered = top & foam[:, :, k0 + 1]
        bare = top & ~covered
        sid = stud_of(g.X[:, :, 0]) * 100 + stud_of(g.Y[:, :, 0])
        part = np.isin(sid, np.unique(sid[covered])) & bare
        lap = part.copy()
        for piece in components(bare & ~part):
            if piece.sum() < 8 and (grow2(piece) & covered).any():
                lap |= piece
        foam[:, :, k0 + 1] |= lap
        crease[:, :, k0 + 1] |= lap
    below = np.zeros_like(foam)
    below[:, :, 1:] = tub[:, :, :-1]
    shade = foam & (below | crease)
    g.paint(foam & ~shade, 'cap', stud=False)
    g.paint(shade, 'foamShade', stud=False)

    # ---- the paw print standing on the raft, toes away from the camera
    px, py, _ = f['raft']
    paw = f['paw']
    x0 = px + f['paw_at'][0] - len(paw[0]) * 0.25 + 0.25
    y0 = py + f['paw_at'][1] - len(paw) * 0.25 + 0.25
    x0, y0 = (np.floor(x0 / 0.5) + 0.5) * 0.5, (np.floor(y0 / 0.5) + 0.5) * 0.5   # odd sizes: onto cell centres
    z = zr(g, RT, RT + 0.5) if f['paw_up'] else zr(g, RT - 0.5, RT)
    for j, row in enumerate(paw):
        for i, ch in enumerate(row):
            if ch == 'X':
                cell = (np.abs(g.X - (x0 + 0.5 * i)) < 0.2) & (np.abs(g.Y - (y0 + 0.5 * j)) < 0.2) & z
                g.paint(cell, PAW_KEY, stud=True)
    return dict(raft=raft2, rim=rim2, pool=pool2)


def report(g):
    """a top view, the outer radius and the top area of each key (studded / smooth), as check_prop counts it"""
    sym = {'softWhite': 'W', 'ledgeShade': 'g', 'poolDeep': '~', 'water': '-', 'cap': 'o', 'foamShade': ':',
           'pop': '#'}
    occ = g.key > 0
    nz = g.n[2]
    top = np.where(occ.any(2), nz - 1 - np.argmax(occ[:, :, ::-1], 2), -1)
    print('top view (as the drop camera sees it: +X left, -Y up); key then height')
    for j in range(g.n[1]):
        a, b = '', ''
        for i in range(g.n[0] - 1, -1, -1):
            t = top[i, j]
            if t < 0:
                a += ' '; b += ' '
            else:
                a += sym.get(g.names[g.key[i, j, t] - 1], '?')
                b += '0123456789ABCDEF'[t + 1]
        print(a, ' ', b)
    corner = np.sqrt((np.abs(g.X) + 0.25) ** 2 + (np.abs(g.Y) + 0.25) ** 2)
    print('max cell-corner radius', round(float(corner[occ].max()), 3))
    q, _ = g.quads()
    tot = {}
    for k, qs in q.items():
        for corners, normal, uv, st in qs:
            if normal[2] > 0.5:
                a = float(np.linalg.norm(np.cross(corners[1] - corners[0], corners[3] - corners[0])))
                tot.setdefault(k, [0.0, 0.0])[0 if st else 1] += a
    plastic = [k for k in tot if k in ('softWhite', 'ledgeShade', 'pop', 'teal')]
    s = sum(tot[k][1] for k in plastic)
    a = sum(sum(tot[k]) for k in plastic)
    for k, (st, sm) in tot.items():
        print(f'  {k:10s} top studded {st:6.2f}  smooth {sm:6.2f}')
    print(f'plastic top: smooth {s:.2f} of {a:.2f} = {s / a:.1%}')


if __name__ == '__main__':
    import os
    import sys
    sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
    from voxkit import Grid
    g = Grid(*BOUNDS)
    build(g)
    report(g)
