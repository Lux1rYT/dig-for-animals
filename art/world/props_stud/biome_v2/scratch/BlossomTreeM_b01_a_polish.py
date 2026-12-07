"""BlossomTreeM (biome 1), polish of design A (BlossomTreeM_b01_a.py). WORK IN PROGRESS: docstring rewritten at the end.
"""
import numpy as np

INDEX = 1
NAME = 'BlossomTreeM'
BOUNDS = ((-9, 8), (-9, 9), (0, 18))
CROWN = ['blossomB', 'blossomA', 'blossomC', 'blossomTop']
SETUP = dict(collide=[], foliage=list(CROWN), shadow=True, budget=1500, meshes=7)
COLOURS = {}

UNDER, BODY, LIT, GLOW = CROWN    # deep underside, body, lit top, the summit's lit patch
BARK, BARK_DARK = 'trunkA', 'trunkB'

# crown lobes: {block bottom z: [(cx, cy, rx, ry), ...]} discs on whole-stud columns; every block is 2 studs tall and
# starts on an odd z, so every crown face lies on an odd height (the M / XL parity). lit: the lobe's top 1-stud row
# takes LIT (the core, hidden over the fork, has none).
LOBES = [
    ('summit', {13: [(-1.0, -2.0, 3.6, 3.2)], 15: [(-1.0, -2.5, 2.8, 2.5)]}, True),
    ('left',   {11: [(-3.8, 0.0, 2.6, 3.0), (-5.0, -1.8, 2.3, 1.6)], 13: [(-4.0, -0.8, 2.3, 2.5)]}, True),
    ('right',  {11: [(3.0, 0.0, 3.0, 2.9)], 13: [(2.7, -0.3, 2.4, 2.3)]}, True),
    ('core',   {9: [(-0.5, -0.5, 2.6, 2.6)], 11: [(-0.5, -1.0, 2.8, 2.6)]}, False),
]
PATCH = (-1, 1, -4, -1)           # (x0, x1, y0, y1): the summit's off-centre lit patch, 2 x 3 studs, its top stud only

# wood, all on the whole-stud lattice: boxes (x0, x1, y0, y1, z0, z1)
FLARE = [   # trunkB: a root flare in two steps, the dark ground row that stands in for the missing shadow
    (-3, 2, -2, 1, 0, 2), (-2, 1, -3, 2, 0, 2),                          # z 0-2: a plus, 1 stud out from the trunk
    (-1, 1, 1, 3, 0, 1), (-4, -2, -1, 1, 0, 1), (-2, 0, -4, -2, 0, 1), (1, 3, -2, 0, 0, 1),   # z 0-1: four roots
]
TRUNK = (-2, 1, -2, 1, 2, 6)      # 3 x 3 trunkA up to the fork
LEADER = [(-2, 1, -2, 0, 6, 7), (-2, 1, -2, 1, 7, 9)]   # trunkB: the dark crotch between the limbs, up to the crown's
                                  # core; it closes the fork seen from the front or the side (no see-through hole)
LIMBS = [   # 2 x 2 trunkA limbs climbing about 2 up for 1 out, toward the pit (+Y), each step a box
    [(0, 2, 0, 2, 5, 7), (1, 3, 1, 3, 7, 9), (2, 4, 1, 3, 9, 11)],        # to the right lobe (+X, screen left)
    [(-3, -1, 0, 2, 5, 7), (-4, -2, 1, 3, 7, 9), (-5, -3, 1, 3, 9, 11)],  # to the left lobe (-X, screen right)
]
PETALS = [(-2, 1, 3, 5, 0, 1)]    # fallen petals: one 3 x 2 patch against the pit-side root


def crown(g):
    X, Y, Z = g.X, g.Y, g.Z
    cx, cy = np.floor(X) + 0.5, np.floor(Y) + 0.5
    zb = np.floor((Z - 1) / 2) * 2 + 1                   # bottom of the 2-stud block a cell falls in
    d = np.full((len(LOBES),) + X.shape, np.inf)
    for i, (_, blocks, _) in enumerate(LOBES):
        for b, discs in blocks.items():
            m = zb == b
            dd = np.min([((cx - x) / rx) ** 2 + ((cy - y) / ry) ** 2 for x, y, rx, ry in discs], 0)
            d[i][m] = dd[m]
    inside = d.min(0) < 1
    owner = d.argmin(0)
    tone = np.full(X.shape, BODY, object)
    for i, (_, blocks, lit) in enumerate(LOBES):
        if lit:
            top = max(blocks) + 2
            tone[inside & (owner == i) & (Z > top - 1)] = LIT
    s = LOBES.index(next(l for l in LOBES if l[0] == 'summit'))
    x0, x1, y0, y1 = PATCH
    tone[inside & (owner == s) & (Z > 16) & (X > x0) & (X < x1) & (Y > y0) & (Y < y1)] = GLOW
    below1 = np.zeros_like(inside); below1[:, :, 1:] = inside[:, :, :-1]
    below2 = np.zeros_like(inside); below2[:, :, 2:] = inside[:, :, :-2]
    tone[inside & ~(below1 & below2)] = UNDER           # a 1-stud deep row over every exposed underside
    for key in CROWN:
        g.paint(inside & (tone == key), key)
    return inside


def wood(g):
    for b in FLARE:
        g.box(*b, BARK_DARK)
    g.box(*TRUNK, BARK)
    for b in LEADER:
        g.box(*b, BARK_DARK)
    for limb in LIMBS:
        for b in limb:
            g.box(*b, BARK)


def build(g):
    wood(g)
    crown(g)          # after the wood: the crown takes the limbs' ends
    for b in PETALS:
        g.box(*b, LIT)
