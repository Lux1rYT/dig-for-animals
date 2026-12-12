"""GreatBlossomTree (biome 1, Blossom Valley): the hero landmark, designer B (craft and story first).

Frame (TASK_D, agreed with the world chat 2026-12-07): origin = the trunk's foot on the lower terrace's floor (band 0)
at ConfigB01 `lead` angle 190, ring 86; x along the ring, +Y towards the pit, z = band height. Box x -50..48,
y -36..20, z 0..118 (2 studs under the ceiling); rings 70.0..123.0 from the pit's axis (hero_envelope.py: OK).

The story: the valley's sacred great tree, the ancestor of BlossomTreeM. A shrine rope round its trunk, paper lanterns
hung from its limbs, and a warm light living inside its canopy that shows through the gaps.

The form, bottom to top:
- Trunk: four stepped drums (12 x 12 at the foot to 12 x 10 at band 30, 1 x 1 corners cut) leaning 2 studs to -x, on a
  stepped root flare of five roots (stepping down to the deck, 7 studs tall at the trunk) whose flutes (ribs, 1 stud
  proud) climb the drums. The ground row (z 0-2) is trunkB, the grounding row; bark within 4 studs under the canopy
  is trunkB too.
- Fork: the main stem S-curves up and back to +x (radius 5.2 to 4.0, to band 66), the right limb (-x) leaves low (band
  26) and long, the left limb (+x) high (band 40) and short, so the fork is asymmetric, not a goblet; a trunkB web
  fills the V between the stem and the right limb, set back; a leader runs from the stem into the crown's foot. Limbs
  are capsule chains on 2-stud blocks, each ending inside its clump.
- Shimenawa (the story detail on the pit side): a gold rope band 2 studs tall round the trunk at band 18-20 (13 x 13)
  with five paper shide zigzags (four 2 x 1 steps, 4 studs long) hanging from it.
- Canopy: 11 clumps in three staggered tiers on 2 x 2 x 4-stud blocks (layer faces at 2 mod 4, the top at 118):
  low tier lowL / lowR / front / nestL / nestR (band 38-82) on the limbs, middle tier midL / midR (band 74-96), and
  the crown. Each clump is a superellipsoid (power 2.8 in plan: the family's rounded drums; 2.0 in height: its top and
  bottom layers step in, a rounded puff side-on, not a slab), leaning out at its top, with low-frequency lumps in plan
  (the wall scallops, the top rises and falls a layer) and drips under its middle (the underside hangs a layer lower
  in patches), then opened layer by layer with a 3 x 3-block square so nothing narrower than 6 studs is left (no
  teeth, no specks). Tones by height: leadLight on the sky-facing steps of each clump's top two layers (a cap per
  clump, not a rim on every step), leadBody, leadUnder on the 4 studs over each exposed underside in the clump's
  lower part. leadTop is not used (a white cap read as frosting on the approved three).
- Heart: an inner mass in leadUnder (four lobes, the clumps always win over it) that shows only in the gaps between
  the tiers, so the clumps read as separate puffs with shade between them, and the glow has a dark ground.
- Crown (the top stop's S compass piece): crownC to band 118 over crownL (to 108) and crownR (to 106) and a back lobe,
  set back: its lobe middles at y -13 to -27, its front at y +2 (crownC's at -5), its back at y -36. From the top stop
  (eye band 93 on the pit's axis) the part not hidden is 90 studs wide and 28 tall (band 90-118), 50 by 16 degrees
  (the live crown: 78 by 17.5, 48 by 10.6). A notch cut into its front between crownR and crownC (x -18..-4, from
  band 106 up) shows the heart, and a Neon core 6 x 5 x 4 glows in it (the top stop's warm glow).
- Glow inside the canopy: three Neon cores (6 x 5-6 x 4-5) in the heart's gaps, each 1.5+ studs out of the heart (the
  crown's notch; the gap between lowR, midR and the front clump; low at the front over the nests, where the bottom
  stop sees it), and the heart's lantern: a 2 x 2 twig out of the crown's foot over the dark window between the middle
  tier and the crown, a lantern on a 2-stud cord under its tip. SETUP carries today's point light.
- Lanterns: four paper lanterns (chochin) 10 studs tall on rope cords that start 2 studs inside the clump over them:
  a roof cap 4 x 4, a glowing body 4/6/4 wide and 6 tall, a roof base 4 x 4, a gold tassel; one hangs in front of the
  trunk's top on an 8-stud cord, one under lowL, two under the long right limb's clumps. Every edge on a whole stud.

Numbers: 5248 triangles (budget 9000), 10 tone meshes (cap 10): leadBody 1938, leadUnder 1214, trunkA 692, trunkB
364, leadLight 364, glowNeon 236, roof 158, paper 148, gold 96, rope 38. 0 smooth-for-size faces, smooth top 0%,
1 piece, no new colours. stud=False only on the Neon. ANCHOR 44.4% of the drop outline in anchor keys.

Rounds: r1 lobes as smooth drums (read as marshmallow cushions; Neon cores read as stickers; lanterns too small).
r2 lumps, the heart in the deep tone, the crown set back with its notch, the heart's lantern, bigger lanterns.
r3 drips under the clumps, the crown domed. r4 the clumps rounded side-on (height power 2), lit caps instead of a lit
rim on every step. r5 (final) the heart's lantern hung from a twig. Tried and dropped: glow pockets carved into the
canopy's front (read as dark drawer slots), lumps in height (ledges and specks on every wall), a lit tone on every
sky-facing step (rings round each clump), a lit tone only over cz + 0.55 rt (low clumps lost their caps).

Faults that remain: from the near-level stop the clumps' sides are still broad plain leadBody walls, so the canopy
reads in three tiers there; the fork is mostly hidden by the nest clumps (they close the see-through gaps between the
limbs, which the cut rule forbids); at 100 studs (gfar100) the tree overfills the phone frame and the crown's top is
cut off; the Neon renders as flat gold in Blender (it glows only in the game); the crown is wider and taller from the
top stop than the live one (90 x 28 against 78 x 17.5).
"""
import numpy as np

INDEX = 1
NAME = 'GreatBlossomTree'
BOUNDS = ((-52, 52), (-44, 40), (0, 120))
LEAD = ['leadTop', 'leadLight', 'leadBody', 'leadUnder']
SETUP = dict(collide=[], foliage=list(LEAD), shadow=True, landmark=True, budget=9000, meshes=10,
             light=dict(range=40, brightness=1.2, at=[0, 100, 8], color=[255, 198, 90]))
COLOURS = {}

LIT, BODY, UNDER = 'leadLight', 'leadBody', 'leadUnder'
BARK, BARK_DARK = 'trunkA', 'trunkB'
GLOW = 'glowNeon'
OUT = 86.0            # ConfigB01 lead.out: the trunk's ring; the pit's axis is at y = +86

# ---------------------------------------------------------------------------------------------------------- the trunk
# drums: (z0, z1, x0, x1, y0, y1), whole-stud edges, corners cut; the trunk leans 2 studs towards -x (screen right)
DRUMS = [
    (0, 8, -6, 6, -6, 6),
    (8, 16, -7, 5, -5, 6),
    (16, 24, -7, 4, -5, 6),
    (24, 30, -8, 4, -5, 5),
]
# roots: boxes (x0, x1, y0, y1, top); the ground row z 0-2 is dark bark
ROOTS = [
    (6, 9, -2, 2, 7), (9, 12, -2, 2, 4), (12, 14, -2, 2, 2),           # +x
    (-9, -6, -1, 3, 7), (-12, -9, -1, 3, 4), (-14, -12, -1, 3, 2),     # -x
    (1, 5, 6, 9, 7), (1, 5, 9, 12, 4), (1, 5, 12, 14, 2),              # front left (+x +y)
    (-6, -2, 6, 9, 6), (-6, -2, 9, 11, 3),                             # front right
    (-3, 1, -9, -6, 5),                                                 # back (the riser at ring 96: y >= -10)
]
# the roots climb the trunk as flutes: ribs 1 stud proud of the drums over the four big roots, stepping in as they rise
RIBS = [
    (5, 7, -2, 2, 7, 12), (4, 6, -2, 1, 12, 15),         # +x
    (-8, -6, -1, 3, 7, 13), (-9, -7, -1, 2, 13, 17),     # -x
    (1, 5, 5, 7, 7, 11), (1, 4, 6, 7, 11, 14),            # front left
    (-6, -2, 5, 7, 6, 10),                                # front right
]
# stems and limbs: polylines of (x, y, z, radius), rasterised on 2-stud blocks
STEM_L = [(3, 1, 40, 3.8), (14, 2, 48, 3.4), (26, 3, 54, 3.0), (36, 4, 58, 2.6)]          # left limb (+x), high
STEM_R = [(-6, 1, 26, 4.4), (-16, 2, 36, 3.8), (-26, 3, 46, 3.4), (-36, 3, 54, 3.0)]       # right limb (-x), low
LIMBS = [
    [(-3, 0, 24, 5.2), (1, 1, 40, 4.8), (6, 0, 54, 4.4), (8, -4, 66, 4.0)],             # main stem, curving back to +x
    STEM_L, STEM_R,
    [(6, -2, 56, 4.2), (2, -12, 78, 3.8), (0, -18, 96, 3.0)],                          # the leader to the crown
]
CROTCH_Y = (-3, 1)
CROTCH_Z = (24, 42)   # the bottom of the V between the main stem and the right limb

# ---------------------------------------------------------------------------------------------------------- the canopy
ZG, ZOFF = 4, 2       # layer faces at 2 mod 4: ..., 46, 50, ..., 114, 118
# lobes: (name, cx, cy, cz, rx, ry, rz_top, rz_bottom, tilt x, tilt y): the lobe's layers shift by the tilt at its
# top (an outer puff leans out), so no lobe is a concentric target
LOBES = [
    # the crown (the top stop's S piece): three lobes and a back lobe, set back behind the trunk
    ('crownC', -2, -18, 106, 19, 13, 12, 10, 0, 0),
    ('crownL', 27, -13, 100, 16, 14, 8, 8, 3, 0),
    ('crownR', -29, -14, 98, 16, 14, 8, 8, -3, 0),
    ('crownBack', 0, -27, 96, 26, 9, 10, 10, 0, 0),
    # the middle tier, in front of the crown's foot
    ('midL', 21, 0, 88, 17, 13, 8, 10, 3, 0),
    ('midR', -20, -2, 82, 18, 13, 8, 8, -3, 0),
    # the low tier on the limbs
    ('lowL', 30, 6, 68, 18, 13, 12, 12, 5, 2),
    ('lowR', -30, 4, 58, 18, 12, 12, 12, -6, 2),
    ('front', 2, 6, 70, 15, 9, 12, 12, 3, 0),
    ('nestR', -12, 1, 48, 14, 8, 8, 10, -2, 0),
    ('nestL', 12, 6, 54, 10, 7, 8, 10, 2, 0),
    # the heart: the inner mass, deep tone, that shows only in the gaps between the tiers
    ('back', 0, -20, 76, 28, 14, 18, 12, 0, 0),
    ('inner', -4, -8, 64, 33, 10, 18, 14, 0, 0),
    ('heartHi', 0, -12, 90, 30, 11, 10, 8, 0, 0),
    ('heartTop', -6, -18, 106, 16, 10, 10, 8, 0, 0),
]
INNER = ('back', 'inner', 'heartHi', 'heartTop')
# notches: (x0, x1, y0, z0): the lobes (not the heart) are cut away where x0 < x < x1, y > y0 and z > z0, open to the
# front and the sky; the heart fills the back of the notch in the deep tone
NOTCHES = [(-18, -4, -12, 106)]
POWER = 2.8          # in plan: rounded squares, the family's drums
ZPOWER = 2.0         # in height: each puff's top and bottom layers step in, a rounded puff side-on, not a slab
LUMP = 0.30          # lump depth, a share of the lobe's radius
DRIP = 1.3           # drip depth under a puff's middle (1.3: about one 4-stud layer on a 12-stud underside)
LIT_DEPTH = 2.0      # studs of each sky-facing step that take the lit tone
LIT_LAYERS = 1       # only the sky-facing steps in each puff's top two layers: a lit cap per puff, not a lit rim
                     # on every step down its side (no rings)
UNDER_DEPTH = 4.0    # studs over an exposed underside that take the deep tone

# glow cores: (x0, x1, y0, y1, z0, z1): Neon blocks in the dark gaps between the tiers, each standing 1.5 studs or more
# out of the heart (gapmap.py in the out dir's tools shows where the heart is the first thing seen from the pit)
CORES = [
    (-13, -7, -9, -4, 107, 111),     # the crown's notch: out of the heart at its back (the top stop's glow)
    (-24, -18, -1, 5, 67, 72),        # the gap between lowR, midR and the front puff, 3+ studs out of the heart
    (-10, -4, 0, 6, 53, 57),          # low at the front, between the front puff and the nests: the bottom stop sees it
]
# the heart's lantern: (x, y, twig y0, twig z0): a 2 x 2 twig from inside the crown's foot out over the window between
# the middle tier and the crown, the lantern on a 2-stud cord under its tip
INNER_LANTERNS = [(-4, 1, -10, 98)]
# lanterns: (x, y, cord under the clump above): (x, y) a whole stud, so every edge is a whole stud
LANTERNS = [(42, 8, 4), (6, 12, 8), (-40, 6, 6), (-22, 10, 2)]
# the sacred rope (shimenawa) round the trunk and its paper streamers (shide)
ROPE = (-8, 5, -6, 7, 18, 20)
SHIDE = [(-6, 6, 'y'), (-2, 6, 'y'), (1, 6, 'y'), (4, -1, 'x'), (-7, 0, '-x')]


def _axes(g):
    return g.X[:, 0, 0], g.Y[0, :, 0], g.Z[0, 0, :]


def _lat(c, grain, off=0.0):
    return np.floor((c - off) / grain) * grain + grain / 2 + off


def _sl(a, lo, hi):
    return slice(int(np.searchsorted(a, lo)), int(np.searchsorted(a, hi, side='right')))


def despeck(g, inside):
    """Opens the canopy layer by layer on its 2 x 2-stud blocks (an erosion, then a dilation, with a 3 x 3-block square):
    every part narrower than 6 studs goes (a lone tooth on a top, a sliver under a bottom, a 1-block lump on a wall),
    every part 6 studs wide or more stays as it was. So the lumps leave clumps, never specks or teeth."""
    z0 = int(round((ZOFF - (g.Z[0, 0, 0] - 0.25)) / 0.5))          # first cell of the first whole layer
    nz = (inside.shape[2] - z0) // (2 * ZG)
    c = inside[::4, ::4, z0:z0 + nz * 2 * ZG:2 * ZG].copy()       # one sample per block

    def shift_all(a, op):
        out = a.copy()
        p = np.pad(a, ((1, 1), (1, 1), (0, 0)), constant_values=(op == 'or') * 0 + (op == 'and') * 0)
        for dx in (0, 1, 2):
            for dy in (0, 1, 2):
                v = p[dx:dx + a.shape[0], dy:dy + a.shape[1]]
                out = (out & v) if op == 'and' else (out | v)
        return out
    e = shift_all(c, 'and')
    o = shift_all(e, 'or') & c
    full = np.repeat(np.repeat(np.repeat(o, 4, 0), 4, 1), 2 * ZG, 2)
    keep = np.ones_like(inside)
    keep[:, :, z0:z0 + nz * 2 * ZG] = full[:inside.shape[0], :inside.shape[1]]
    return inside & keep


def canopy(g):
    x, y, z = _axes(g)
    best = np.full(g.key.shape, np.inf, np.float32)
    owner = np.full(g.key.shape, -1, np.int16)
    for i, (nm, cx, cy, cz, rx, ry, rt, rb, tx, ty) in enumerate(LOBES):
        sx, sy, sz = _sl(x, cx - rx - 2, cx + rx + 2), _sl(y, cy - ry - 2, cy + ry + 2), _sl(z, cz - rb - 4, cz + rt + 4)
        X = _lat(x[sx], 2)[:, None, None]
        Y = _lat(y[sy], 2)[None, :, None]
        Z = _lat(z[sz], ZG, ZOFF)[None, None, :]
        rz = np.where(Z > cz, rt, rb)
        up = np.clip((Z - cz) / rt, 0, 1)
        cx, cy = cx + tx * up, cy + ty * up
        d = (np.abs((X - cx) / rx) ** POWER + np.abs((Y - cy) / ry) ** POWER
             + np.abs((Z - cz) / rz) ** ZPOWER).astype(np.float32)
        if nm not in INNER:
            for nx0, nx1, ny0, nz0 in NOTCHES:
                d = np.where((X > nx0) & (X < nx1) & (Y > ny0) & (Z > nz0), np.inf, d)
        if LUMP and nm not in INNER:
            # low-frequency lumps in plan (8-10 studs across): the wall scallops and the top rises and falls a layer,
            # clumps of blossom, not a machined cushion
            sd = 1.7 * i + 0.4
            n = np.sin(X * 0.36 + sd) * np.sin(Y * 0.42 + 2 * sd)
            d = (d - LUMP * n).astype(np.float32)
            # drips: under its middle a puff hangs a layer lower in patches 6+ studs wide, so no underside is one flat
            # line across the tree (the family's notched deep row)
            n2 = np.maximum(np.sin(X * 0.5 + 2.3 * sd) * np.sin(Y * 0.55 + 0.7 * sd), 0)
            w = np.clip((cz - Z) / rb, 0, None) ** 2
            d = (d - DRIP * n2 * w).astype(np.float32)
        # ranks: a lobe's inside (0-1) beats the heart's inside (10-11), which beats anything outside (100+)
        if nm in INNER:
            d = np.where(d < 1, d + 10, np.inf).astype(np.float32)
        else:
            d = np.where(d < 1, d, d + 100).astype(np.float32)
        b = best[sx, sy, sz]             # views: writing into them writes into best and owner
        o = owner[sx, sy, sz]
        take = d < b
        b[take] = d[take]
        o[take] = i
    inside = (best < 1) | ((best >= 10) & (best < 11))
    # the lead's place in the shell (out/b01s/D/hero_envelope.py): trim any foliage nearer the pit's axis than ring
    # 70.5, so the rounded drums never poke past it
    bx, by = _lat(g.X, 2), _lat(g.Y, 2)          # per 2-stud block, so the trim's faces stay whole studs
    near = np.hypot(OUT - (by + 1), np.maximum(np.abs(bx) - 1, 0))
    inside &= near >= 70.0
    inside = despeck(g, inside)
    owner[~inside] = -1
    tone = np.zeros(g.key.shape, np.int8)       # 0 body, 1 lit, 2 under
    Z = g.Z

    def open_within(depth, up):
        # cells with no canopy cell within `depth` studs above (up) or below
        n = int(round(depth / 0.5))
        out = np.zeros_like(inside)
        for k in range(1, n + 1):
            nb = np.zeros_like(inside)
            if up:
                nb[:, :, :-k] = inside[:, :, k:]
            else:
                nb[:, :, k:] = inside[:, :, :-k]
            out |= ~nb
        return out
    # lit: the sky-facing cells of each puff's top two layers, to LIT_DEPTH (its cap and the lumps on it)
    sky = open_within(LIT_DEPTH, True)
    upper = np.zeros_like(inside)
    low = np.zeros_like(inside)
    ZL = _lat(Z, ZG, ZOFF)          # by whole layers, so no tone edge cuts a layer's side at a half stud
    for i, (nm, cx, cy, cz, rx, ry, rt, rb, tx, ty) in enumerate(LOBES):
        if nm in INNER:
            continue
        mine = owner == i
        if mine.any():
            upper |= mine & (ZL >= ZL[mine].max() - LIT_LAYERS * ZG + 0.1)
        # the deep tone only on the lower part of each puff: a step half-way down stays body pink, so no dark slot
        # crosses a puff's face
        low |= mine & (ZL < cz - 0.4 * rb)
    tone[inside & sky & upper] = 1
    exposed = open_within(UNDER_DEPTH, False)
    tone[inside & exposed & low] = 2
    for i, L in enumerate(LOBES):
        if L[0] in INNER:
            tone[owner == i] = 2
    return inside, tone, owner


def capsule_chain(g, pts, grain=2.0):
    x, y, z = _axes(g)
    m = np.zeros(g.key.shape, bool)
    for (ax_, ay, az, ar), (bx, by, bz, br) in zip(pts[:-1], pts[1:]):
        r = max(ar, br)
        sx = _sl(x, min(ax_, bx) - r - 2, max(ax_, bx) + r + 2)
        sy = _sl(y, min(ay, by) - r - 2, max(ay, by) + r + 2)
        sz = _sl(z, min(az, bz) - r - 2, max(az, bz) + r + 2)
        X = _lat(x[sx], grain)[:, None, None]
        Y = _lat(y[sy], grain)[None, :, None]
        Z = _lat(z[sz], grain)[None, None, :]
        a = np.array([ax_, ay, az], float); b = np.array([bx, by, bz], float); ab = b - a
        t = np.clip(((X - a[0]) * ab[0] + (Y - a[1]) * ab[1] + (Z - a[2]) * ab[2]) / ab.dot(ab), 0, 1)
        rr = ar + (br - ar) * t
        d2 = (X - a[0] - ab[0] * t) ** 2 + (Y - a[1] - ab[1] * t) ** 2 + (Z - a[2] - ab[2] * t) ** 2
        m[sx, sy, sz] |= d2 < rr * rr
    return m


def box(g, x0, x1, y0, y1, z0, z1):
    return (g.X > x0) & (g.X < x1) & (g.Y > y0) & (g.Y < y1) & (g.Z > z0) & (g.Z < z1)


def trunk(g):
    bark = np.zeros(g.key.shape, bool)
    for z0, z1, x0, x1, y0, y1 in DRUMS:
        cx = (g.X < x0 + 1) | (g.X > x1 - 1)
        cy = (g.Y < y0 + 1) | (g.Y > y1 - 1)
        bark |= box(g, x0, x1, y0, y1, z0, z1) & ~(cx & cy)
    for x0, x1, y0, y1, top in ROOTS:
        bark |= box(g, x0, x1, y0, y1, 0, top)
    for b in RIBS:
        bark |= box(g, *b)
    for pts in LIMBS:
        bark |= capsule_chain(g, pts)
    # the V between the stems' axes, set back
    zc = np.clip(_lat(g.Z, 2), CROTCH_Z[0], CROTCH_Z[1])      # on 2-stud blocks, as the limbs
    def axis_x(st):
        xs = np.interp(zc, [p[2] for p in st], [p[0] for p in st])
        return xs
    bxc = _lat(g.X, 2)
    crotch = ((bxc < axis_x(LIMBS[0])) & (bxc > axis_x(STEM_R)) & (g.Y > CROTCH_Y[0]) & (g.Y < CROTCH_Y[1])
              & (g.Z > CROTCH_Z[0]) & (g.Z < CROTCH_Z[1]))
    bark |= crotch
    g.paint(bark, BARK)
    g.paint(bark & (g.Z < 2), BARK_DARK)
    g.paint(crotch, BARK_DARK)
    return bark


def shimenawa(g):
    g.paint(box(g, *ROPE), 'gold')
    for a, face, axis in SHIDE:
        for k in range(4):
            o = a + (k % 2)
            z1 = ROPE[4] - k
            if axis == 'y':
                g.box(o, o + 2, face, face + 1, z1 - 1, z1, 'paper')
            elif axis == 'x':
                g.box(face, face + 1, o, o + 2, z1 - 1, z1, 'paper')
            else:
                g.box(face - 1, face, o, o + 2, z1 - 1, z1, 'paper')


def lantern_body(g, x, y, z):
    """A paper lantern (chochin) under the stud z: a roof cap 4 x 4, the glowing body 4/6/4 wide and 6 tall, a bottom
    cap and a gold tassel, 10 studs in all. (x, y) is a whole stud, so every edge is a whole stud; the 1 x 1 cord and
    tassel stand on the stud square north-east of the middle."""
    g.box(x - 2, x + 2, y - 2, y + 2, z - 1, z, 'roof'); z -= 1
    g.box(x - 2, x + 2, y - 2, y + 2, z - 1, z, GLOW, stud=False); z -= 1
    g.box(x - 3, x + 3, y - 3, y + 3, z - 4, z, GLOW, stud=False); z -= 4
    g.box(x - 2, x + 2, y - 2, y + 2, z - 1, z, GLOW, stud=False); z -= 1
    g.box(x - 2, x + 2, y - 2, y + 2, z - 1, z, 'roof'); z -= 1
    g.box(x, x + 1, y, y + 1, z - 2, z, 'gold')


def lantern(g, inside, x, y, cord):
    """A lantern on a rope cord that starts 2 studs inside the clump over it."""
    i = np.argmin(np.abs(g.X[:, 0, 0] - (x + 0.25))); j = np.argmin(np.abs(g.Y[0, :, 0] - (y + 0.25)))
    col = inside[i, j, :] & (g.Z[0, 0, :] > 20)
    bottom = g.Z[0, 0, :][col].min() - 0.25          # the clump's underside over the lantern
    cord_top, cap_top = bottom + 2, bottom - cord
    g.box(x, x + 1, y, y + 1, cap_top, cord_top, 'rope')
    lantern_body(g, x, y, cap_top)


def inner_lantern(g, x, y, y0, z0):
    """The heart's lantern: a twig (bark, 2 x 2) out of the crown's foot over the window between the tiers, and a lantern
    on a 2-stud cord under its tip, its back 1.5 studs or more out of the heart."""
    g.box(x - 1, x + 1, y0, y + 1, z0, z0 + 2, BARK)
    g.box(x, x + 1, y, y + 1, z0 - 2, z0, 'rope')
    lantern_body(g, x, y, z0 - 2)


def build(g):
    bark = trunk(g)
    inside, tone, owner = canopy(g)
    # the canopy's shade on the bark: bark within 4 studs under a canopy cell is the dark tone
    shade = np.zeros_like(bark)
    for k in range(1, 9):
        shade[:, :, :-k] |= inside[:, :, k:]
    g.paint(bark & ~inside & shade, BARK_DARK)
    for t, key in ((0, BODY), (1, LIT), (2, UNDER)):
        g.paint(inside & (tone == t), key)
    shimenawa(g)
    for x0, x1, y0, y1, z0, z1 in CORES:
        g.box(x0, x1, y0, y1, z0, z1, GLOW, stud=False)
    for L in LANTERNS:
        lantern(g, inside, *L)
    for L in INNER_LANTERNS:
        inner_lantern(g, *L)
