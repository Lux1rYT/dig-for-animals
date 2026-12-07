"""PoolSmall, Sudsy Springs (biome 5): design round 2, direction B.

Started by a first designer (round-1 state: the module layout, the rim-stud rule and the piece labeller) and finished
by a second designer, who rebuilt the foam, the paw and the water level after the round-1 render.

Form: a low, wide, truly round foam bath (16 x 16 x 6.5 footprint, the tub itself 15 across and 3.5 high). A heap of
suds piles over the back and left rim and spills down the left wall; the teal water is sunk inside a thin white rim;
a paw print, teal through a paw-shaped white foam raft, floats at the front left. Every part, and why:

- Tub: one true circle on the half-stud lattice, outer radius 7.6 (d15), opening radius 6.65, so the rim is one
  stud wide all round and its top takes whole studs (the round, thin, even rim the reviewers liked). No lip: a lip
  left the wall one cell thick and showed the inner waterline on the outside. Nothing lies further out than
  radius 7.75 at a cell centre (cell + 0.25 <= 8, measured max 7.97), so the square's corners stay empty for the
  neighbours (stools, towel).
- Foot: ledgeShade z 0-1, a continuous dark ground row in place of the shadow. Wall and rim: softWhite, studded.
- Water: poolDeep (declared as the current module does), smooth, top at z 2.0, 1.5 studs under the rim top: the
  water sits down in the tub and no longer reads as a printed lid.
- Waterline: a 'teal' band on the inner wall from the water up to z 3.0, under the white rim top; it shows one stud
  above the water. It is vertical only, because any horizontal plastic waterline ring breaks rule 6.
- Foam (the signature): eleven balls. L1-L5 pile over the back rim and the left (+X) rim; S1-S3 roll over the left
  rim and down the outer wall (flush with it: there is no room outside radius 7.6 inside the radius-8 footprint);
  F1-F2 are foot lobes on the water in front of the heap; E1 is a single bubble trailing off it at the back right.
  Foam tops are cap (smooth, water kind). Each ball's bottom one or two cells and the creases where two balls meet
  are foamShade, so the heap reads as many rounded domes, not cake tiers fused white.
- Rim-stud rule: where foam touches a rim stud it takes the whole stud (a half-stud lap of foam on it), and rim
  scraps under two studs join the foam, so the rim top that shows is whole studs (smooth top share 11%).
- Story: a paw-shaped raft (the paw grown by 0.75 stud and closed into one rounded outline: foamShade lower half, cap
  top, 0.5 under the rim top) floats at the front left. The paw is cut through it in poolDeep, so the teal water
  shows through the white: three oval toes in an arc (the middle one highest) over a rounded pad. It survives the
  gfar 1:1 views as teal dots in a paw arrangement.
- Open water: the right half and a strip in front stay clear (largest clear rectangle 4.5 x 5.5 studs).
- Colours: ledgeShade, softWhite, teal, poolDeep, cap, foamShade = 6 tone meshes (cap 7). No violet: a pop paw or
  mat on top is plastic and its sub-stud tops break rule 6, so the paw is teal through white instead.
"""
import numpy as np

NAME = 'PoolSmall'
BOUNDS = ((-8, 8), (-8, 8), (0, 6.5))
SETUP = dict(collide=[], shadow=True, budget=2000, meshes=7)
COLOURS = {'poolDeep': (130, 205, 190, 'water')}   # as the current module declares it

R_LIM = 7.75      # no cell centre further out: cell centre + 0.25 stays inside the radius-8 footprint
R_OUT = 7.6       # the rim's outer edge, a d15 circle on the half-stud lattice
R_IN = 6.65       # the opening: the rim between them is one stud wide all round, and its top takes whole studs
R_WALL = 7.6      # the wall and foot (no lip)
RIM_TOP = 3.5
WATER = 2.0       # water top, 1.5 studs under the rim top: the inner wall shows a 1-stud dark band above it

# foam balls: (x, y, z of the centre, radius, shade course in cells, may leave the tub's wall line)
BALLS = [(1.8, -5.3, 3.0, 2.75, 2, True),     # L1, the main lobe over the back rim, left of centre
         (-1.7, -5.7, 3.0, 2.25, 2, True),    # L2, the second lobe, back right of centre
         (0.2, -5.6, 4.9, 1.6, 1, True),      # L3, a lobe piled on L1 and L2: the crest
         (3.4, -6.4, 4.5, 1.5, 1, True),      # L4, a lobe piled on L1's back
         (4.7, -3.5, 3.4, 2.0, 1, True),      # L5, over the left rim
         (-0.4, -2.9, WATER, 1.4, 1, False),  # F1, the foot lobes on the water, in front
         (2.9, -2.5, WATER, 1.3, 1, False),   # F2
         (6.5, -1.6, 3.2, 1.5, 1, True),      # S1, the overflow over the left rim
         (7.2, 0.0, 2.4, 1.25, 1, True),      # S2, rolling down the outer wall
         (7.0, 1.5, 1.6, 1.0, 1, True),       # S3, the last lobe, above the dark foot
         (-4.3, -3.4, WATER, 1.3, 1, False)]  # E1, a single bubble trailing off the heap

# the paw, pressed into the foam raft: rows of half-stud cells from -Y (toes, away from the camera) to +Y
PAW = ['.....X.....',
       '....XXX....',
       '.X..XXX..X.',
       'XXX..X..XXX',
       'XXX.....XXX',
       '.X.......X.',
       '...XXXXX...',
       '..XXXXXXX..',
       '..XXXXXXX..',
       '...XXXXX...']
PAW_AT = (-1.0, -0.5)    # the -X, -Y corner of the paw's box (on the half-stud lattice)
RAFT_PAD = 0.75          # the raft: the paw grown by this much
RAFT = []                # extra raft discs (x, y, radius): none in the final form


def zr(g, z0, z1):
    return (g.Z > z0) & (g.Z < z1)


def grow(m):
    """a plan mask grown by one cell in the four directions"""
    out = m.copy()
    out[1:] |= m[:-1]; out[:-1] |= m[1:]
    out[:, 1:] |= m[:, :-1]; out[:, :-1] |= m[:, 1:]
    return out


def shrink(m):
    return ~grow(~m)


def pieces(mask):
    """the 4-connected pieces of a plan mask, one mask each"""
    lab = np.zeros(mask.shape, int)
    out = []
    for i, j in zip(*np.nonzero(mask)):
        if lab[i, j]:
            continue
        n = len(out) + 1
        lab[i, j] = n
        stack = [(i, j)]
        while stack:
            a, b = stack.pop()
            for da, db in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                c, d = a + da, b + db
                if 0 <= c < mask.shape[0] and 0 <= d < mask.shape[1] and mask[c, d] and not lab[c, d]:
                    lab[c, d] = n
                    stack.append((c, d))
        out.append(lab == n)
    return out


def build(g):
    r = np.sqrt(g.X ** 2 + g.Y ** 2)
    lim = r <= R_LIM
    wall = r < R_OUT
    opening = r < R_IN
    ring = wall & ~opening

    # ---- primary: the tub
    body = r < R_WALL
    g.paint(body & zr(g, 0, 1), 'ledgeShade')
    g.paint(body & zr(g, 1, RIM_TOP), 'softWhite')
    g.paint(wall & zr(g, RIM_TOP - 0.5, RIM_TOP), 'softWhite')
    g.clear(opening & (g.Z > WATER))
    g.paint(opening & zr(g, WATER - 0.5, WATER), 'poolDeep', stud=False)
    inner = ring & grow(opening)
    g.paint(inner & zr(g, WATER - 0.5, RIM_TOP - 0.5), 'teal')     # the waterline: a dark band on the inner wall

    # ---- the raft (part of the foam field below) and the paw in it
    paw2 = np.zeros(g.X.shape[:2], bool)
    for j, row in enumerate(PAW):
        for i, ch in enumerate(row):
            if ch == 'X':
                x, y = PAW_AT[0] + 0.25 + 0.5 * i, PAW_AT[1] + 0.25 + 0.5 * j
                paw2 |= (np.abs(g.X[:, :, 0] - x) < 0.2) & (np.abs(g.Y[:, :, 0] - y) < 0.2)
    px, py = g.X[:, :, 0][paw2], g.Y[:, :, 0][paw2]
    X2, Y2 = g.X[:, :, 0], g.Y[:, :, 0]
    near = np.full(X2.shape, 99.0)
    for x, y in zip(px, py):
        near = np.minimum(near, np.hypot(X2 - x, Y2 - y))
    fat = near < RAFT_PAD + 1.5                       # the paw grown by the margin and 1.5 more ...
    raft2 = fat.copy()
    ox, oy = X2[~fat], Y2[~fat]
    for x, y in zip(ox, oy):                          # ... and shrunk by 1.5 again: a closed, rounded outline
        raft2 &= np.hypot(X2 - x, Y2 - y) > 1.5
    for cx, cy, rr in RAFT:
        raft2 |= (g.X[:, :, 0] - cx) ** 2 + (g.Y[:, :, 0] - cy) ** 2 < rr ** 2
    raft2 &= r[:, :, 0] < R_IN - 1.0
    top2 = raft2

    # ---- signature: the foam
    tub = g.key > 0
    best = np.full(g.X.shape, -9.0)
    second = np.full(g.X.shape, -9.0)
    owner = np.full(g.X.shape, -1, int)
    for i, (cx, cy, cz, rad, sh, over) in enumerate(BALLS):
        d = rad - np.sqrt((g.X - cx) ** 2 + (g.Y - cy) ** 2 + (g.Z - cz) ** 2)
        ok = (lim & (g.Z > 1.0) & ~opening | ~tub) if over else ~tub
        ok &= lim
        d = np.where(ok, d, -9.0)
        up = d > best
        second = np.where(up, best, np.maximum(second, d))
        owner[up] = i
        best = np.where(up, d, best)
    foam = best > 0
    foam &= ~(opening & (g.Z < WATER))
    # the rim keeps whole studs: where foam touches a rim stud it takes the whole stud (a half-stud lap of foam on
    # it), and rim scraps under two studs join the foam
    k0 = int(round(RIM_TOP / 0.5))
    ring2 = ring[:, :, 0]
    ident = (np.floor(g.X[:, :, 0] + 0.5) + 50) * 1000 + np.floor(g.Y[:, :, 0] + 0.5) + 50
    on = (foam[:, :, k0] | foam[:, :, k0 - 1]) & ring2
    foam[:, :, k0] |= ring2 & np.isin(ident, np.unique(ident[on]))
    for lab in pieces(ring2 & ~foam[:, :, k0]):
        if lab.sum() < 8:
            foam[:, :, k0] |= lab
    run = np.zeros(g.X.shape, int)
    for k in range(g.n[2]):
        below = run[:, :, k - 1] if k else 0
        run[:, :, k] = (below + 1) * foam[:, :, k]
    course = np.array([b[4] for b in BALLS])[np.maximum(owner, 0)]
    crease = foam & (best - second < 0.4) & (best < 1.2) & (second > -0.6)
    shade = foam & ((run <= course) | crease)
    raft_lo = raft2[:, :, None] & zr(g, WATER, WATER + 0.5) & ~foam
    raft_hi = top2[:, :, None] & zr(g, WATER + 0.5, WATER + 1.0) & ~foam
    g.paint(foam & ~shade, 'cap', stud=False)
    g.paint(shade | raft_lo, 'foamShade', stud=False)
    g.paint(raft_hi, 'cap', stud=False)

    # ---- story: the paw print pressed through the raft, the teal water showing in it
    for j, row in enumerate(PAW):
        for i, ch in enumerate(row):
            if ch == 'X':
                x, y = PAW_AT[0] + 0.25 + 0.5 * i, PAW_AT[1] + 0.25 + 0.5 * j
                cell = (np.abs(g.X - x) < 0.2) & (np.abs(g.Y - y) < 0.2) & zr(g, WATER, WATER + 1.0) & (g.key > 0)
                g.paint(cell, 'poolDeep', stud=False)
