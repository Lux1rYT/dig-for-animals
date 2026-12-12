"""COORDINATOR COPY (2026-12-09): fix round 2 as voted (D/judge6/hero/GreatBlossomTree_b01s_q.py, won 2-1 over the
polished tree, D/judge6/TALLY.md) plus one change with nothing visible: seal_pockets() fills the 8 air pockets sealed
inside the canopy (8 to 32 stud^3 each, walled by leadBody, leadUnder and leadLight; no line of sight from outside)
with leadBody. Their inward faces were the shared glb_checks' 4 "shell is inside out" FAILs in the b01v2 build. Same
kind of correction as the rule-19 one-cell fills: no re-vote, not a fix round. Everything below is the module's text.

GreatBlossomTree (biome 1, Blossom Valley): the hero, fix round 2 (the last) on the polished tree
(judge5/hero/GreatBlossomTree_b01s_p.py, copied unchanged beside this file); Max's work list of 2026-12-08, done
2026-12-09.

Frame: as the polish (and A). Origin = the trunk's foot on the deck (band 0) at ConfigB01 lead angle 190, ring 86;
x along the ring, +Y towards the pit (the axis at y 86), z = band height. Box x -46..48, y -40..16, z 0..118, the
polish's to the stud. INDEX, NAME, BOUNDS and SETUP unchanged; COLOURS stays {} (existing palette keys only).

Kept from the polish: separate stepped lobes, each with a light cap, a mid side and a dark underside; the V notches
between them; the crown's three domes rising from band 88 (their read from the top stop); the silhouette's size and
box; the trunk column, root flare and lean; glowing chochin lanterns; the shimenawa with paper shide.

What fix round 2 changed and why (Max's list):
1. Trunk and fork (A's slender old tree). The fork arms are chains of boxes on 2-stud steps, 8 studs square at the
   trunk tapering to 4 ((0, 40) -> (-28, 62) and (6, 42) -> (28, 66); polish: seven 4-stud steps, 10 -> 6), and the
   front leader limb ((4, 1, 42) -> (0, 3, 78), r 3.4) is gone, so the Y's crotch is open between its arms; the up-back
   limb stays, mostly inside the canopy. The front lobe is smaller and higher ((1, 8, 79), 13 x 8 x 9,
   bottom near band 70; polish (-2, 8, 75), 18 x 9 x 12, bottom 63), the arch over the fork is 2 wider and 4 higher
   (top 70) and lowR is smaller (13 x 12 x 10; polish 16 x 13 x 11), so from the drop and stop views the trunk shows
   from the deck to the crotch and both arms show up to the lobes. No lantern hangs in front of the crotch.
2. Dark seams. The crescent over the middle puff and the stair notch where crR meets midR were crown-dome underside
   blocks (leadUnder) over a 1-2 block V notch. Now a crown dome's underside is dark only over 3+ blocks of open air
   and a middle lobe's over 2+ blocks (OPEN 3 / 2); the heart in a crease is leadBody (polish: leadUnder within 1.8 of
   a lobe, which made dark '<' '>' pockets beside midC once the lobes moved); midC has no dark band; and 1-block slots
   between lobes are filled (an empty block of the lobes' and heart's union with filled blocks on two opposite sides,
   two passes). Undersides that overhang real air (the canopy's bottom, lowR, the crown's back skirt) stay dark.
3. Lobe sizes. x radii now 11-21 (polish 14-20): left 21 x 18 x 17, crC 20 x 17 x 14, midR 18 x 17 x 14,
   crR 15 x 14 x 11, lowR 13 x 12 x 10, front 13 x 8 x 9, crL 12 x 12 x 10, midC 11 x 11 x 9. The lower half of each
   middle and lower lobe is rounder and hangs deeper (an ellipse, exponent 2.0, 15% deeper than the top half;
   DROOP, PZ_LOW), so no lobe is flat-bottomed, and each has its own dark-band height (-0.40 lowR, -0.45 left,
   -0.50 midR, -0.55 front, none on midC), so the bands no longer line up like stacked discs.
4. Dusty grey-mauve rows. Cause: the cap's step risers. Every 1-block step of a cap shows a vertical leadLight face,
   and in the game light (ambient 214, 194, 196 plus an overhead sun, views.py) a vertical face gets ambient only:
   leadLight (255, 186, 220) renders (208, 138, 164) there, a grey mauve, while leadBody's sides stay a clean
   (208, 96, 145) and leadLight's tops (255, 181, 212). No shading row or key is wrong; about a third of a cap's
   visible area from the drop are risers. Fix within the palette: smaller caps (middle tier above 0.55 of the
   lobe's height, polish 0.40-0.42; crown above 0.35, polish 0.30), so fewer riser rows: leadLight side faces fall
   from 13.2% to 11.3% of the drop view and from 16.8% to 14.2% of the stop view (flat preview), the dusty pixels of
   the r1 drop render by about a quarter. Not cleared: see Faults.
5. Lanterns and shide. Seven lanterns (polish twelve), each 8 x 8 x 10 (polish 6 x 6 x 9): roof caps 6 x 6, paper
   rims 8 x 8, a glowNeon body 8 x 8 x 6 framed by four 1 x 1 paper corner posts, a 2 x 2 roof cord. As seen from the
   pit they sit at x 39, 26, 12, 0, -12, -27, -40, 12-15 apart (polish: two close at the front left, one far right):
   the front pair at y 8 beside the fork, one on each side (y -5, 2), three at the back under the heart (y -16..-22).
   Each hangs 2 studs under the lowest cell over its footprint, at band 43-66, with 5-10 studs of cord showing. The
   rope is 6 tall (band 14-20, polish 4) in three rows 18, 20 and 18 studs across; four shide (polish five), each
   three 2 x 3 steps offset 2 (4 x 9, polish 3 x 8): two on the pit face, one on each side. Paid for by fewer
   lanterns and smaller tone meshes: 7,038 triangles against the polish's 8,522.

Numbers: 7038 triangles (budget 9000): leadBody 2222, leadUnder 1918, leadLight 1056, trunkB 548, paper 434,
roof 268, trunkA 246, toriiGold 210, gold 80, glowNeon 56; 10 tone meshes (cap 10); 0 new colours; 0 smooth-for-size
quads; 1 piece, 0 floating cells; SLITS NONE; hero_envelope ENVELOPE OK; check_prop passes every line but the two box
lines, as the polish (the envelope replaces them for the hero). Neon is 1.7% of the drop view (rule 10: < 5%).

Render rounds: 2 (views.py, beside the polish at one scale). r1 (fix2/r1, sheet fix2/r1/r1_sheet.jpg): qa and qb,
both with items 1, 2, 3 and 5; qa also split each cap riser (top stud light, the rest body), qb kept whole-block caps
at 0.55 / 0.45. qa was least dusty but its caps read striped and the crown lost its light from the top stop; qb was
calmer but showed small dark pockets beside midC. r2, final (fix2/final, sheet fix2/q_vs_p.jpg): qb with the pockets
removed (no crease shade, no midC band, middle lobes dark only over 2+ blocks of air) and crown caps at 0.35.
From r2: the trunk shows from the deck to an open, slender Y (both arms) from the drop, three-quarter and stop
views; the crescent over the middle puff and the crR/midR stair are gone; the lanterns sit evenly under the rim and
read as gold boxes in the gfar165 1:1 inset; the crown's three domes read from the top stop as before.

Tried and dropped (flat previews, not render rounds): flatter lobe tops (exponent 2.3 and 2.6 above the centre: the
risers' share stays the same); lips of 0.5 or 1 stud on cap risers (striped caps); twelve lanterns, and six at the
front (bunched or in front of the fork); the front lobe at y 10 (box y 18, ring under 70) or smaller than 13 (the
heart showed as a dark window); OPEN 3 for every lobe with no crease shade at all (the middle tier fused into one
mass).

Faults that remain: the caps' riser rows still render grey mauve, fewer and thinner than the polish's but
not gone (they are the light key's vertical faces under ambient-only side light: a palette or lighting call, no new
colours here); from the near-level stop the middle tier reads more as one body with small light lids than the
polish's separate puffs (the dark crease shade that split them was also what made the seams); a small dark stair
remains where midR overhangs lowR from that stop; lowR reads as a separate small ball low on the right; the shide
read as zigzags only from the near stops (at 165 the rope and the lanterns read, the shide do not); the back is
still the heart wall; nothing glows from the top stop (the highest lantern ends at band 66); the Neon renders as
flat gold in Blender and is not yet seen glowing in Studio; leadBody unchanged (the world chat's call);
check_prop's two box lines fail, as the polish's (the envelope replaces them).
"""
import numpy as np
from voxkit import lattice

INDEX = 1
NAME = 'GreatBlossomTree'
BOUNDS = ((-52, 52), (-44, 20), (0, 120))
UNDER, BODY, LIT, TOP = 'leadUnder', 'leadBody', 'leadLight', 'leadTop'
SETUP = dict(collide=[], foliage=[UNDER, BODY, LIT, TOP], shadow=True, landmark=True, budget=9000, meshes=10,
             light=dict(range=40, brightness=1.2, at=[0, 100, -8], color=[255, 198, 90]))
# light at: PropKitSetup puts the anchor at Studio z = -at[3]. This tree's pit side is voxkit +Y = Studio +Z (it stands
# at yaw 0 in Kit.frame, whose +Z faces the pit), so -8 puts the light 8 studs on the pit side at band 100, in air,
# as Biome01's LeadLight (ConfigB01 lead.light at 100, out 8). +8 put it inside the canopy (inspection F2, 2026-12-09).
COLOURS = {}
BARK, BARK_DARK = 'trunkA', 'trunkB'
CORD, PAPER, CAP, GLOW, STRAW, STRAW_LIT = 'roof', 'paper', 'roof', 'glowNeon', 'toriiGold', 'gold'

B = 2.0
P = 2.3
PZ = 1.8
DROOP, PZ_LOW = 1.15, 2.0   # the middle and lower lobes' undersides: 15% deeper, an ellipse
# lobes: (name, cx, cy, cz, rx, ry, rz)
LOBES = [
    ('lowR', -33, 3, 67, 13, 12, 10),
    ('midR', -24, -6, 83, 18, 17, 14),
    ('front', 1, 8, 79, 13, 8, 9),
    ('left', 27, -5, 79, 21, 18, 17),
    ('midC', 2, -1, 91, 11, 11, 9),
    ('crR', -26, -16, 102, 15, 14, 11),
    ('crC', 2, -19, 104, 20, 17, 14),
    ('crL', 32, -14, 99, 12, 12, 10),
]
SKIRT = 0.22
RISE = {'crR': 88, 'crC': 88, 'crL': 88}
HEART = (0, -10, 80, 42, 22, 18)
ARCH = (2, 4, 58, 22, 26, 12)
NOTCH_K, NOTCH_D0, NOTCH_OUT = 1.3, 0.6, 1.35
HEART_SHADE = 0.0      # the heart in a crease: body (the polish: leadUnder within 1.8)
OPEN = 3               # a dark underside only over this many blocks of open air
CAP_T = {'midC': 0.55, 'lowR': 0.55, 'midR': 0.55, 'front': 0.55, 'left': 0.55, 'crR': 0.35, 'crC': 0.35, 'crL': 0.35}
UNDER_T = -0.2
BAND_T = {'lowR': -0.4, 'midR': -0.5, 'front': -0.55, 'left': -0.45}
CLOSE = True          # fill 1-block slots between lobes (an empty block with filled blocks on two opposite sides)

TRUNK = [(0, 2, -14, 14, -8, 12, 4), (2, 4, -12, 12, -8, 10, 3), (4, 8, -10, 10, -8, 8, 2),
         (8, 20, -8, 8, -8, 8, 2), (20, 32, -6, 8, -6, 6, 2), (32, 46, -4, 8, -6, 6, 2)]
ROOTS = [(0, 1, 3, [18, 15, 12]), (0, -1, 3, [18, 15, 12]), (1, 1, 3, [14, 12, 10])]
# fork arms: chains of boxes on the 2-stud lattice, one box per 2-stud step, (x0, z0) -> (x1, z1), half size h0 -> h1
ARMS = [((0, 40), (-28, 62), 4, 2),
        ((6, 42), (28, 66), 4, 2)]
LIMBS = [((4, -2, 42), (0, -18, 86), 3.6)]
SHADE_Z = 32
# lanterns: (x, y, cord); hung under whatever is over their footprint (canopy or a fork arm), above band 30
LANTERNS = [(39, -5, 3), (12, 8, 2), (-12, 8, 2), (-40, 2, 3),
            (26, -16, 3), (0, -22, 3), (-27, -16, 3)]
LW = 4                # lantern half width: 8 x 8
ROPE = (14, 20, 10)
ROPE_BACK = 9
SHIDE_N, SHIDE_H = 3, 3     # three zigzag steps 2 wide and 3 tall, offset 2: 4 x 9
SHIDE = [(-7, 8, 'y'), (3, 8, 'y'), (-2, -8, '-x'), (-2, 8, 'x')]


def _blocks(g):
    n = tuple(int(v) // 4 for v in g.n)
    ax = [g.lo[i] + (np.arange(n[i]) + 0.5) * B for i in range(3)]
    X, Y, Z = np.meshgrid(*ax, indexing='ij')
    return X, Y, Z, n


def _up(mask):
    return np.repeat(np.repeat(np.repeat(mask, 4, 0), 4, 1), 4, 2)


def _ell(X, Y, Z, c, p=2.0):
    cx, cy, cz, rx, ry, rz = c
    return np.abs((X - cx) / rx) ** p + np.abs((Y - cy) / ry) ** p + np.abs((Z - cz) / rz) ** p


def lobe_d(X, Y, Z, L):
    cx, cy, cz, rx, ry, rz = L[1:]
    dz = np.abs((Z - cz) / rz) ** PZ
    if L[0] not in RISE:                        # the lower half hangs a little deeper and rounder
        dz = np.where(Z < cz, np.abs((Z - cz) / (rz * DROOP)) ** PZ_LOW, dz)
    sx = sy = 1.0
    if L[0] in RISE:
        low = Z < cz
        dz = np.where(low, np.where(Z > RISE[L[0]], 0.0, 9.0), dz)
        grow = 1 + SKIRT * np.clip((cz - Z) / rz, 0, None)
        sx = np.where(low, grow, 1.0); sy = sx
    return (np.abs((X - cx) / (rx * sx)) ** P + np.abs((Y - cy) / (ry * sy)) ** P + dz).astype(np.float32)


def _shift(m, dx, dy, dz):
    out = np.zeros_like(m)
    src = tuple(slice(max(0, -d), m.shape[a] - max(0, d)) for a, d in enumerate((dx, dy, dz)))
    dst = tuple(slice(max(0, d), m.shape[a] - max(0, -d)) for a, d in enumerate((dx, dy, dz)))
    out[dst] = m[src]
    return out


def _erode(m):
    e = m.copy()
    for a in range(3):
        for s in (1, -1):
            d = [0, 0, 0]; d[a] = s
            e &= _shift(m, *d)
    return e


def _despeck(tone, surf, rounds=2):
    offs = [(a, b, c) for a in (-1, 0, 1) for b in (-1, 0, 1) for c in (-1, 0, 1) if (a, b, c) != (0, 0, 0)]
    for _ in range(rounds):
        cnt = np.stack([sum(_shift(surf & (tone == t), *o).astype(np.int8) for o in offs) for t in range(4)])
        own = np.take_along_axis(cnt, np.clip(tone, 0, 3)[None].astype(np.int64), 0)[0]
        lone = surf & (own <= 1)
        tone = np.where(lone, np.argmax(cnt, 0).astype(np.int8), tone)
    return tone


def _reach(full, X, Y, Z):
    seed = np.zeros_like(full)
    seed[np.unravel_index(np.argmin((X - HEART[0]) ** 2 + (Y - HEART[1]) ** 2 + (Z - HEART[2]) ** 2), full.shape)] = True
    seed &= full
    while True:
        grow = seed.copy()
        for a in range(3):
            for s_ in (1, -1):
                d = [0, 0, 0]; d[a] = s_
                grow |= _shift(seed, *d)
        grow &= full
        if grow.sum() == seed.sum():
            return seed
        seed = grow


def _close(full, cand):
    """fill the candidate blocks that sit in a 1-block slot: filled on both sides along some axis"""
    add = np.zeros_like(full)
    for a in range(3):
        d = [0, 0, 0]; d[a] = 1
        p = _shift(full, *d); d[a] = -1
        q = _shift(full, *d)
        add |= p & q
    return full | (add & cand)


def canopy(g):
    X, Y, Z, n = _blocks(g)
    D = np.stack([lobe_d(X, Y, Z, L) for L in LOBES])
    order = np.argsort(D, axis=0)
    owner = order[0]
    d1 = np.take_along_axis(D, order[:1], 0)[0]
    d2 = np.take_along_axis(D, order[1:2], 0)[0]
    inside = d1 < 1
    heart = (_ell(X, Y, Z, HEART) < 1) & ~(_ell(X, Y, Z, ARCH) < 1)
    full0 = inside | heart
    notch = (d2 - d1 < NOTCH_K * (d1 - NOTCH_D0)) & (d1 > NOTCH_D0) & (d1 < NOTCH_OUT)
    full = full0 & ~notch
    if CLOSE:
        for _ in range(2):
            full = _close(full, full0)
    full = _reach(full, X, Y, Z)
    inside &= full
    tone = np.full(n, 1, np.int8)
    tz = np.zeros(n, np.float32)
    capt = np.zeros(n, np.float32)
    band = np.full(n, -9.0, np.float32)
    for i, L in enumerate(LOBES):
        mine = inside & (owner == i)
        tz[mine] = (Z[mine] - L[3]) / (L[6] * np.where((Z[mine] < L[3]) & (L[0] not in RISE), DROOP, 1.0))
        capt[mine] = CAP_T[L[0]]
        band[mine] = BAND_T.get(L[0], -9.0)
    tone[inside & (tz > capt)] = 2
    for i in range(len(LOBES)):
        mine = inside & (owner == i)
        if mine.any():
            tone[mine & (Z > Z[mine].max() - B)] = 2
    air = ~full
    open2 = air & _shift(air, 0, 0, 1)        # this block and the one under it are air
    openk = open2.copy()
    for k in range(2, OPEN):
        openk &= _shift(air, 0, 0, k)          # this block and the OPEN - 1 under it are air
    cr = np.array([L[0] in RISE for L in LOBES])
    crown1, crown2 = cr[owner], cr[order[1]]
    below = np.zeros_like(full); below[:, :, 1:] = full[:, :, :-1]
    # a crown dome's underside is dark only over open air (OPEN blocks), not in the crease over a middle lobe
    over = full & ~below & ((tz < UNDER_T) | ~inside) & np.where(crown1, _shift(openk, 0, 0, 1), _shift(open2, 0, 0, 1))
    up1 = np.zeros_like(over); up1[:, :, 1:] = over[:, :, :-1]
    tone[over | (up1 & full & (tz < UNDER_T))] = 0
    tone[full & ~inside & (d1 < HEART_SHADE) & ~crown1 & ~crown2] = 0
    surf = full & ~_erode(full)
    tone[surf & inside & (tz < band)] = 0
    tone = _despeck(tone, surf)
    cells = {t: _up(full & (tone == t)) for t in range(4)}
    for t, key in enumerate([UNDER, BODY, LIT, TOP]):
        if cells[t].any():
            g.paint(cells[t], key)
    return full, X, Y, Z


def _wedge(g, axis, sgn, hw, reach):
    X, Y, Z = g.X, g.Y, g.Z
    a, o = (X, Y) if axis == 0 else (Y, X)
    m = np.zeros(g.n, bool)
    for k, r in enumerate(reach):
        m |= (Z > 2 * k) & (Z < 2 * k + 2) & (np.abs(o) < hw) & (sgn * a > 0) & (sgn * a < r)
    return m


def trunk(g):
    X, Y, Z = g.X, g.Y, g.Z
    Xs, Ys = np.floor(X) + 0.5, np.floor(Y) + 0.5
    bark = np.zeros(g.n, bool)
    for z0, z1, x0, x1, y0, y1, cut in TRUNK:
        m = (X > x0) & (X < x1) & (Y > y0) & (Y < y1) & (Z > z0) & (Z < z1)
        if cut:
            dx = np.minimum(Xs - x0, x1 - Xs)
            dy = np.minimum(Ys - y0, y1 - Ys)
            m &= ~((dx < cut) & (dy < cut))
        bark |= m
    for r in ROOTS:
        bark |= _wedge(g, *r)
    for (x0, z0), (x1, z1), h0, h1 in ARMS:
        nb = int(max(abs(x1 - x0), abs(z1 - z0)) // 2) + 1
        for k in range(nb):
            t = k / (nb - 1)
            cx = round((x0 + (x1 - x0) * t) / 2) * 2
            cz = round((z0 + (z1 - z0) * t) / 2) * 2
            h = int(round(h0 + (h1 - h0) * t))
            bark |= (np.abs(X - cx) < h) & (np.abs(Z - cz) < h) & (np.abs(Y) < h)
    Xl, Yl, Zl = (lattice(c, B) for c in (X, Y, Z))
    for a, b, r in LIMBS:
        a = np.array(a, float); b = np.array(b, float); ab = b - a
        t = np.clip(((Xl - a[0]) * ab[0] + (Yl - a[1]) * ab[1] + (Zl - a[2]) * ab[2]) / ab.dot(ab), 0, 1)
        bark |= (Xl - a[0] - ab[0] * t) ** 2 + (Yl - a[1] - ab[1] * t) ** 2 + (Zl - a[2] - ab[2] * t) ** 2 < r * r
    g.paint(bark, BARK)
    g.paint(bark & (Z > SHADE_Z), BARK_DARK)
    g.paint(bark & (Z < 2), BARK_DARK)


def lantern_body(g, x, y, z):
    """a chochin (2 LW) x (2 LW) x (2 LW + 2) under the height z: roof caps, paper rims, a glowNeon body framed by four
    paper corner posts"""
    w = LW
    h = 2 * w - 2                                  # the glow's height
    g.box(x - w + 1, x + w - 1, y - w + 1, y + w - 1, z - 1, z, CAP)
    g.box(x - w, x + w, y - w, y + w, z - 2, z - 1, PAPER)
    g.box(x - w, x + w, y - w, y + w, z - 2 - h, z - 2, GLOW, stud=False)
    for sx in (-w, w - 1):
        for sy in (-w, w - 1):
            g.box(x + sx, x + sx + 1, y + sy, y + sy + 1, z - 2 - h, z - 2, PAPER)
    g.box(x - w, x + w, y - w, y + w, z - 3 - h, z - 2 - h, PAPER)
    g.box(x - w + 1, x + w - 1, y - w + 1, y + w - 1, z - 4 - h, z - 3 - h, CAP)


def lanterns(g):
    occ = g.key > 0
    zc = g.Z[0, 0, :]
    for x, y, cord in LANTERNS:
        fp = (np.abs(g.X[:, 0, 0] - x) < LW), (np.abs(g.Y[0, :, 0] - y) < LW)
        sub = occ[np.ix_(fp[0], fp[1], zc > 30)]
        zs = zc[zc > 30]
        cols = sub.any(2)
        assert cols.any(), f'lantern {x}, {y}: nothing over it'
        lows = [zs[np.argmax(sub[i, j])] - 0.25 for i, j in zip(*np.nonzero(cols))]
        low = min(lows)
        cc = (np.abs(g.X[:, 0, 0] - x) < 1), (np.abs(g.Y[0, :, 0] - y) < 1)
        csub = occ[np.ix_(cc[0], cc[1], zc > 30)]
        assert csub.any(2).all(), f'lantern {x}, {y}: no support over its cord'
        top = max(zs[np.argmax(csub[i, j])] for i in range(csub.shape[0]) for j in range(csub.shape[1])) - 0.25 + 2
        z = low - cord
        g.box(x - 1, x + 1, y - 1, y + 1, z, top, CORD)
        lantern_body(g, x, y, z)


def shimenawa(g):
    z0, z1, hw = ROPE
    X, Y, Z = g.X, g.Y, g.Z
    Xs, Ys = np.floor(X) + 0.5, np.floor(Y) + 0.5
    for zz0, zz1, w, cut, key in ((z0, z0 + 1, hw - 1, 3, STRAW), (z0 + 1, z1 - 1, hw, 4, STRAW),
                                  (z1 - 1, z1, hw - 1, 3, STRAW_LIT)):
        m = (np.abs(X) < w) & (Y < w) & (Y > -ROPE_BACK) & (Z > zz0) & (Z < zz1)
        m &= ~((w - np.abs(Xs) < cut) & (w - np.abs(Ys) < cut) & (2 * w - np.abs(Xs) - np.abs(Ys) < cut + 1))
        g.paint(m, key)
    for a, face, axis in SHIDE:
        for k in range(SHIDE_N):
            o = a + 2 * (k % 2)
            zt = z0 - SHIDE_H * k
            if axis == 'y':
                g.box(o, o + 2, face, face + 1, zt - SHIDE_H, zt, PAPER)
            elif axis == 'x':
                g.box(face, face + 1, o, o + 2, zt - SHIDE_H, zt, PAPER)
            else:
                g.box(face - 1, face, o, o + 2, zt - SHIDE_H, zt, PAPER)


def build(g):
    trunk(g)
    full, X, Y, Z = canopy(g)
    shimenawa(g)
    lanterns(g)
    seal_pockets(g)   # coordinator, 2026-12-09: sealed canopy pockets filled (nothing visible changes)


def seal_pockets(g, key='leadBody'):
    """Fill empty cells that cannot be reached from outside the grid (6-connected): sealed pockets inside the
    canopy, which no camera sees and whose faces would point inward."""
    air = g.key == 0
    reach = np.zeros_like(air)
    for sl in ((0, slice(None), slice(None)), (-1, slice(None), slice(None)), (slice(None), 0, slice(None)),
               (slice(None), -1, slice(None)), (slice(None), slice(None), 0), (slice(None), slice(None), -1)):
        reach[sl] = air[sl]
    while True:
        d = reach.copy()
        d[1:] |= reach[:-1]; d[:-1] |= reach[1:]
        d[:, 1:] |= reach[:, :-1]; d[:, :-1] |= reach[:, 1:]
        d[:, :, 1:] |= reach[:, :, :-1]; d[:, :, :-1] |= reach[:, :, 1:]
        d &= air
        if np.array_equal(d, reach):
            break
        reach = d
    sealed = air & ~reach
    if sealed.any():
        g.paint(sealed, key)
