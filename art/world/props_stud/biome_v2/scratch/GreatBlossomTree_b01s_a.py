"""GreatBlossomTree (biome 1, Blossom Valley): the hero. Set batch D, designer A (silhouette first), 2026-12-08.

Frame: origin = the trunk's foot on the deck (band 0) at ConfigB01 lead angle 190, ring 86; x along the ring,
+Y towards the pit (the axis at y 86), z = band height. Box x -46..48, y -40..16, z 0..118 (rings 70.0..126.4).
The outline came first, from the three pit stops (the stop's dirt hides what is under its floor) and the black
silhouette; tones after.

Parts and why:
- Trunk: a thick column, 20 x 16 at band 4-8, 16 x 16 to band 20, 14 x 12 to band 32, 12 x 12 to band 46, its
  middle moving 2 studs towards +x as it rises (the lean, towards the big left mass). Stepped root flare on the
  deck, 32 x 22 over two rows with notched corners. trunkA from band 2 to 32; trunkB on the ground row and above
  band 32, where the crown shades it. At band 38-42 it forks into four capsule limbs (r 3.4-4, on the 2-stud
  lattice): to the right shoulder, to the left shoulder, back up into the crown, and the leader into the front lobe.
  Why: the bottom stop sees the trunk and the fork against the undersides; a great ancestor of BlossomTreeM, not
  today's pole.
- Canopy: seven big lobes in two tiers, built of 2 x 2 x 2-stud blocks with faces on even coordinates (every face
  whole studs, so studded everywhere). Mid tier of four: a long low right shoulder (screen right from the pit, down
  to band 58), the right mass, a pit-side lobe over the fork, the big left mass. Crown of three domes on top, set
  back behind the trunk. Lobes are superellipsoids (power 2.3 across, 1.8 up: domed, not cushions); each block
  belongs to the nearest lobe. An inner heart ellipsoid closes every gap between the lobes (no ceiling shows from
  the bottom stop), with an arch cut from its underside so the fork shows under the front lobe. The crown domes
  rise out of the mid tier from band 88 with a skirt that widens 22% per lobe-height downwards (mounds, not drums).
  Canopy x -46..48 (94 wide), bands 58..118.
- What each stop sees: bottom stop, one dense lobed mass with deep leadUnder undersides, the trunk's top third
  hidden, four lanterns and two glow cores under it; middle stop, the upper canopy and the crown; top stop, the
  crown alone as a wide hump of three domes. Crown from the top stop: above the floor at band 100 it is 86 wide
  (x -42..44) and 18 tall (100..118); above band 93, 90 wide and 25 tall. Its front is at y -2, its mass spans
  y -40..-2 and is centred at y -17.6: set back behind the trunk (live crown: 78 wide, 17.5 tall, y -9..-39).
- Tones (game light is flat, so the form is in the values; the four lead keys only): leadUnder on every block that
  overhangs air in a lobe's lower part (one more row in its deepest part) and on the heart's underside; leadLight
  on each lobe's top layer and on the crown domes above 0.4 of their height; leadBody elsewhere. leadTop is unused.
- Glow (glowNeon, stud=False as Neon): two 6 x 4 x 4 cores in the notches between the tiers by the fork (bands
  62-66 and 66-70), standing 4-5 studs out of the canopy. The crown's glow, 6 x 5 x 5 (x -18..-12, band 96-101),
  sits in a stepped V cut into the crown's front between the summit and the right shoulder (rows 8, 12, 16 studs
  wide, cleared in front of y -8); the V's back wall and sides in its two lower rows are leadUnder, so the glow sits
  in a dark hollow and stands 3 studs out of its back wall.
- Lanterns: four, paper 5 x 5 x 6 between roof caps 3 x 3 x 1, on 1 x 1 rope cords that start 2 studs inside the
  clump over them; two under the right shoulder (paper bands 48-54 and 50-56), two under the left mass (59-65 and
  55-61). Centred on half studs so every ring is whole studs (0 smooth faces).
Numbers: 6116 triangles (budget 9000), 9 tone meshes (cap 10), 0 new colours, 0 smooth-for-size quads.

Tried and dropped: separate pads on limbs (pillows on sticks, today's read); tones by height bands (stripes);
power-2.0 lobes (a thin mass with specks); one big body ellipsoid (a cushion, a mushroom); a long low arm to a flat
pad (a pillow on a stick); a leadTop cap on the summit (frosting on a cake); a rectangular glow in a square notch (a
sticker, a window); the underside as a height band (dark smiles across the crown's front); straight-sided crown domes
(drums from the top stop); a dark V a full three rows tall (a funnel); a bigger glow in a straight notch (a window).

Faults that remain: from the drop and the kit views the canopy is a heap of round puffs (cauliflower) more than a
cherry tree's sprays; each lobe's lit top layer leaves thin pale lines where it just shows behind a neighbour; the
right shoulder still reads a little like a ball hung on the side in the level kit view; the crown glow reads as a
lit niche, not light through leaves; check_prop's two box lines fail (they do not apply to the hero: the envelope
replaces them).
"""
import numpy as np
from voxkit import lattice

INDEX = 1
NAME = 'GreatBlossomTree'
BOUNDS = ((-52, 52), (-44, 20), (0, 120))
UNDER, BODY, LIT, TOP = 'leadUnder', 'leadBody', 'leadLight', 'leadTop'
SETUP = dict(collide=[], foliage=[UNDER, BODY, LIT, TOP], shadow=True, landmark=True, budget=9000, meshes=10,
             light=dict(range=40, brightness=1.2, at=[0, 100, 8], color=[255, 198, 90]))
COLOURS = {}
BARK, BARK_DARK = 'trunkA', 'trunkB'
ROPE, PAPER, CAP, GLOW = 'rope', 'paper', 'roof', 'glowNeon'

B = 2.0                      # the canopy's block: 2 x 2 x 2 studs, faces on even coordinates
P = 2.3                      # superellipsoid power of the lobes across
PZ = 1.8                     # ... and up the lobe: a domed top, not a cushion's flat one
UNDER_T, LIT_T = -0.45, 9.0  # a lobe's height fractions: below UNDER_T deep underside, above LIT_T lit top
# lobes: (name, cx, cy, cz, rx, ry, rz)
LOBES = [
    ('lowR', -30, 2, 68, 16, 13, 11),     # the long arm's low shoulder, screen right (-x), hangs lowest
    ('midR', -24, -6, 82, 18, 17, 14),
    ('front', -2, 8, 75, 18, 9, 12),      # the pit-side lobe over the fork
    ('left', 28, -5, 79, 20, 18, 16),     # the big left mass, the side the trunk leans to
    ('crR', -26, -16, 102, 15, 14, 11),   # the crown: two shoulders and the summit, set back behind the trunk
    ('crC', 2, -19, 104, 19, 17, 14),
    ('crL', 30, -14, 99, 14, 13, 11),
]
CROWN_LIT_T = 0.4
SKIRT = 0.22          # how much a crown dome widens per lobe-height below its middle
RISE = {'crR': 88, 'crC': 88, 'crL': 88}    # crown domes rise from this height (inside the tier under them)
HEART = (0, -10, 80, 42, 22, 18)           # the inner mass that closes every gap between the lobes
ARCH = (2, 4, 56, 20, 26, 10)             # cut out of the heart's underside: the fork shows under it
# trunk slabs (z0, z1, x0, x1, y0, y1, corner cut)
TRUNK = [(0, 2, -12, 12, -8, 10, 4), (0, 2, -16, 16, -4, 4, 0), (0, 2, -4, 4, -8, 14, 0),
         (2, 4, -10, 10, -8, 10, 2), (2, 4, -14, 14, -2, 2, 0), (2, 4, -2, 2, -8, 12, 0),
         (4, 8, -10, 10, -8, 8, 2), (8, 20, -8, 8, -8, 8, 2), (20, 32, -6, 8, -6, 6, 2), (32, 46, -4, 8, -6, 6, 2)]
# limbs: capsules (a, b, r) on the 2-stud lattice
LIMBS = [((2, 0, 38), (-28, 2, 60), 4.0),        # to the right shoulder
         ((6, 0, 40), (26, 0, 68), 3.8),         # to the left shoulder
         ((4, -2, 42), (0, -18, 86), 3.6),       # up and back into the crown
         ((4, 1, 42), (0, 3, 78), 3.4)]          # the leader into the front lobe
SHADE_Z = 32
# lanterns: (x, y, cord, pad) hung under the pads; the cord starts 2 studs inside the pad's underside
LANTERNS = [(-41.5, 6.5, 5), (-25.5, 8.5, 3), (21.5, 9.5, 4), (37.5, 5.5, 6)]
# Neon cores (x0, x1, y0, y1, z0, z1): in the notches between the tiers, standing out of the canopy
CORES = [(-17, -11, 9, 13, 62, 66), (13, 19, 8, 12, 66, 70)]
# the crown's glow: in the V between the right shoulder and the summit at the crown's front, on the mid tier's top
CROWN_GLOW = (-18, -12, -10, -5, 96, 101)
# the V the glow peeks from: (z0, z1, x0, x1) rows cleared in front of y V_BACK, widening upwards
V_ROWS = [(96, 100, -19, -11), (100, 104, -21, -9), (104, 108, -23, -7)]
V_BACK = -8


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


def canopy(g):
    X, Y, Z, n = _blocks(g)
    best = np.full(n, np.inf, np.float32)
    owner = np.full(n, -1, np.int16)
    for i, L in enumerate(LOBES):
        cx, cy, cz, rx, ry, rz = L[1:]
        dz = np.abs((Z - cz) / rz) ** PZ
        sx = sy = 1.0
        if L[0] in RISE:                        # a crown dome: below its middle a skirt that widens down into the
            low = Z < cz                        # tier under it (a mound, not a drum)
            dz = np.where(low, np.where(Z > RISE[L[0]], 0.0, 9.0), dz)
            grow = 1 + SKIRT * np.clip((cz - Z) / rz, 0, None)
            sx = np.where(low, grow, 1.0); sy = sx
        d = (np.abs((X - cx) / (rx * sx)) ** P + np.abs((Y - cy) / (ry * sy)) ** P + dz).astype(np.float32)
        m = d < best
        best[m] = d[m]; owner[m] = i
    inside = best < 1
    heart = (_ell(X, Y, Z, HEART) < 1) & ~(_ell(X, Y, Z, ARCH) < 1)
    full = inside | heart
    tone = np.full(n, 1, np.int8)           # 0 under, 1 body, 2 lit, 3 top
    tz = np.zeros(n, np.float32)            # height within the owning lobe, -1 .. 1
    for i, L in enumerate(LOBES):
        mine = inside & (owner == i)
        tz[mine] = (Z[mine] - L[3]) / L[6]
    tone[inside & (tz > LIT_T)] = 2
    for i, L in enumerate(LOBES):               # the crown domes are lit further down: the lightest piece on top
        if L[0] in RISE:
            tone[inside & (owner == i) & (tz > CROWN_LIT_T)] = 2
    for i in range(len(LOBES)):                 # each lobe's own top layer is lit
        mine = inside & (owner == i)
        if mine.any():
            tone[mine & (Z > Z[mine].max() - B)] = 2
    # the deep underside: every block that overhangs air (no block under it) in a lobe's lower part or the heart,
    # and the block above it while still in the lobe's lower band (a 2-block row on the big lobes' bellies)
    below = np.zeros_like(full); below[:, :, 1:] = full[:, :, :-1]
    over = full & ~below & ((tz < 0.2) | ~inside)
    tone[over] = 0
    up1 = np.zeros_like(over); up1[:, :, 1:] = over[:, :, :-1]
    tone[up1 & full & inside & (tz < UNDER_T)] = 0
    vee = np.zeros_like(full)
    for z0, z1, x0, x1 in V_ROWS:
        vee |= (Z > z0) & (Z < z1) & (X > x0) & (X < x1) & (Y > V_BACK)
    near = np.zeros_like(vee)                   # the V's back wall and sides are its shade: the glow sits in a hollow
    near[:, :-1, :] |= vee[:, 1:, :]
    near[1:, :, :] |= vee[:-1, :, :]; near[:-1, :, :] |= vee[1:, :, :]
    full &= ~vee
    tone[full & near & (Z < 104)] = 0
    for t, key in enumerate([UNDER, BODY, LIT, TOP]):
        m = full & (tone == t)
        if m.any():
            g.paint(_up(m), key)
    return full, X, Y, Z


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
        g.paint(m, BARK)
        bark |= m
    Xl, Yl, Zl = (lattice(c, B) for c in (X, Y, Z))
    for a, b, r in LIMBS:
        a = np.array(a, float); b = np.array(b, float); ab = b - a
        t = np.clip(((Xl - a[0]) * ab[0] + (Yl - a[1]) * ab[1] + (Zl - a[2]) * ab[2]) / ab.dot(ab), 0, 1)
        m = (Xl - a[0] - ab[0] * t) ** 2 + (Yl - a[1] - ab[1] * t) ** 2 + (Zl - a[2] - ab[2] * t) ** 2 < r * r
        g.paint(m, BARK)
        bark |= m
    g.paint(bark & (Z > SHADE_Z), BARK_DARK)
    g.paint(bark & (Z < 2), BARK_DARK)


def lanterns(g, full, X, Y, Z):
    for x, y, cord in LANTERNS:
        # the canopy's underside over the lantern
        i = int((x - g.lo[0]) // B); j = int((y - g.lo[1]) // B)
        col = full[i, j]
        bottom = Z[i, j][col].min() - B / 2
        top = bottom + 2
        z = bottom - cord
        g.box(x - 0.5, x + 0.5, y - 0.5, y + 0.5, z, top, ROPE)
        g.box(x - 1.5, x + 1.5, y - 1.5, y + 1.5, z - 1, z, CAP)
        g.box(x - 2.5, x + 2.5, y - 2.5, y + 2.5, z - 7, z - 1, PAPER)
        g.box(x - 1.5, x + 1.5, y - 1.5, y + 1.5, z - 8, z - 7, CAP)


def build(g):
    trunk(g)
    full, X, Y, Z = canopy(g)
    lanterns(g, full, X, Y, Z)
    for c in CORES + [CROWN_GLOW]:
        g.box(*c, GLOW, stud=False)
