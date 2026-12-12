"""BlossomTreeS (biome 1, Blossom Valley), set batch T: the approved BlossomTreeM's species, young. Scratch module.

Form (x -5..5, y -5..4, z 0..12, inside today's S box; 446 tris of 900, 5 tone meshes of 7, CHECK / GROUPS / ANCHOR OK):
  - a 2x2-stud trunk on a 1-stud dark root flare (a plus of 4x2 + 2x4 studs);
  - three domed puffs in M's lobe language (superellipsoids, POWER 2.4, on 1x1x2-stud blocks with faces on EVEN
    heights, the S/L parity), at three heights and with the corners knocked off by the superellipse: a top puff 8-12
    behind the trunk (7 wide, its 10-12 layer two thirds as wide), a left puff 6-10 and a low right puff 4-8, so the
    crown steps down from left to right like M's (fix round 1: replaces the flat square slab with a box on top);
    each puff is cz = its lower layer centre + 0.2 with rz 2.2, so its top layer is about two thirds as wide;
  - tones as M: each puff's top stud blossomC, the body blossomA, a 1-stud blossomB row over the exposed underside
    of each puff's own lowest layer (an overhang higher up a puff stays blossomA, so no stripe round a puff);
  - one 1-stud limb on +Y (the pit side) that steps up and out and ends UNDER the left puff's band, so no bark
    clips through a magenta underside (fix round 1); the old right stub is gone;
  - two petal tiles butted against the root flare's arm ends (+Y and +X), touching it (fix round 1).
Groups: the crown keeps inside today's S crown where neighbours stand; the left puff is held back from M's limb in
GroveT2Five (it reached x -4..-3, y 2..3 at z 6-8 when it sat further forward).
Faults left: at close range the domed puffs step in like small tiers; the crown is a little taller than wide in the
drop view; the 2-stud trunk is thin under the crown (not part of this fix).
"""
import numpy as np

INDEX = 1
NAME = 'BlossomTreeS'
BOUNDS = ((-7, 7), (-7, 7), (0, 14))
CROWN = ['blossomB', 'blossomA', 'blossomC']
SETUP = dict(collide=[], foliage=list(CROWN), shadow=True, budget=900, meshes=7)
COLOURS = {}

UNDER, BODY, LIT = CROWN          # deep underside, body, lit top
BARK, BARK_DARK = 'trunkA', 'trunkB'

# crown lobes: (cx, cy, cz, rx, ry, rz), studs, voxkit axes (+Y = the pit side); evaluated on 1 x 1 x 2-stud blocks
# whose horizontal faces lie on EVEN heights (the S / L parity)
LOBES = [
    (-0.5, -1.4, 9.2, 3.8, 3.5, 2.2),     # top puff, layers 8-12: the 10-12 layer two thirds as wide, so the lit top is a dome
    (-1.6, 0.0, 7.2, 3.1, 2.9, 2.2),      # left puff, 6-10, domed the same way, a little forward (the limb ends under it)
    (2.8, 0.9, 5.2, 2.7, 3.0, 2.2),       # right puff, 4-8, domed: the low side, so the crown steps down left to right like M
]
POWER = 2.4
LIT_ROWS = 2
TRUNK_HW = 1
TRUNK_TOP = 8.5
FLARE = [(-2, 2, -1, 1), (-1, 1, -2, 2)]
SHADE = 1.0
LIMBS = [
    ((-1.5, -0.5, 0, 1, 4, 5), (-2, -1, 0.5, 1.5, 4.5, 5.5), (-2.5, -1.5, 0.5, 1.5, 5, 6)),   # 1-stud limb up and out, ending under the left puff's band
]
PETALS = [(-0.5, 0.5, 2, 3), (2, 3, -0.5, 0.5)]


def _layer(Z):
    """centre of the 2-stud block a cell falls in, block faces on even heights"""
    return np.floor(Z / 2) * 2 + 1


def crown_tones(g):
    """M's crown function: the cells inside the lobes, and each cell's tone (by the lobe that owns it)"""
    X, Y, Z = g.X, g.Y, g.Z
    XL, YL, ZL = np.floor(X) + 0.5, np.floor(Y) + 0.5, _layer(Z)
    d = np.stack([np.abs((XL - cx) / rx) ** POWER + np.abs((YL - cy) / ry) ** POWER + np.abs((ZL - cz) / rz) ** POWER
                  for cx, cy, cz, rx, ry, rz in LOBES])
    inside = d.min(0) < 1
    owner = d.argmin(0)
    tone = np.full(X.shape, BODY, object)
    # each lobe's own top row takes the lit tone (puffs read apart; no shared cap)
    for i in range(len(LOBES)):
        mine = inside & (owner == i)
        if mine.any():
            top = Z[mine].max()
            tone[mine & (Z > top - LIT_ROWS * 0.5)] = LIT
    # a 1-stud deep row above every exposed underside
    below1 = np.zeros_like(inside); below1[:, :, 1:] = inside[:, :, :-1]
    below2 = np.zeros_like(inside); below2[:, :, 2:] = inside[:, :, :-2]
    exposed = inside & (~below1 | ~below2)
    # only in each puff's own lowest 2-stud layer: an overhang higher up a rounded puff (a dome wider in the middle)
    # stays body pink, so no dark stripe runs round the middle of a puff
    for i in range(len(LOBES)):
        mine = inside & (owner == i)
        if mine.any():
            tone[exposed & mine & (Z < Z[mine].min() + 2)] = UNDER
    return inside, tone


def trunk(g, crown_cells):
    h = TRUNK_HW
    for f in FLARE:                                  # root flare: the dark ground row; a 6-tuple is a higher step in bark
        x0, x1, y0, y1 = f[:4]
        z0, z1 = f[4:] if len(f) > 4 else (0, 1)
        g.box(x0, x1, y0, y1, z0, z1, BARK_DARK if z0 == 0 else BARK)
    bark = g.box(-h, h, -h, h, 1, TRUNK_TOP, BARK)
    for limb in LIMBS:
        for b in limb:
            bark |= g.box(*b, BARK)
    # the crown's shadow painted on: only the bark within SHADE studs under a crown cell is the dark tone, so the
    # limbs read as mid bark against the deep underside (M's whole upper fork in trunkB read as one brown block)
    n = int(round(SHADE / 0.5))
    shade = np.zeros_like(bark)
    for k in range(1, n + 1):
        shade[:, :, :-k] |= crown_cells[:, :, k:]
    g.paint(bark & ~crown_cells & shade, BARK_DARK)


def petals(g):
    for x0, x1, y0, y1 in PETALS:
        g.box(x0, x1, y0, y1, 0, 0.5, LIT)


def build(g):
    inside, tone = crown_tones(g)
    trunk(g, inside)
    for key in CROWN:                                # the crown after the bark: it covers the trunk's top and limb ends
        g.paint(inside & (tone == key), key)
    petals(g)
