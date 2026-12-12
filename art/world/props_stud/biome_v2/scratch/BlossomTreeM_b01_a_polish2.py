"""BlossomTreeM (biome 1), polish 2 of design A (BlossomTreeM_b01_a.py, the panel winner). DID NOT SHIP.

Result (2026-12-07): passed check_prop and check_groups after two fixes (left lobe pulled back to cz 13, right limb
back at A's y 0..2, trunk raised to z 10 to close a see-through hole at the fork), then lost the blind final A/B to A
0-3 (out/b01r1/final_tree, PANELS.md): the judges read the slim trunk as a lollipop or stick and the blossomTop patch
as frosting. A ships as props_b01/BlossomTreeM.py; no third polish (two-round limit). Kept for the record.

Polish 1 (BlossomTreeM_b01_a_polish.py) was cut off by the usage limit on 2026-12-05 after two render rounds and never
judged; its 3 x 3 trunk, filled crotch and limbs made one brown cone under the crown, the fault all three panel judges
named on A. Polish 2 starts again from A and changes only what the panel asked for:
  - the brown block under the crown -> a slim 2 x 2 trunk that forks into two 2 x 2 limbs spreading sideways (a Y in
    the drop view), bark mid-brown up to one stud under the crown;
  - one pink shade, no bright spot -> a small off-centre blossomTop patch on the summit (not a cap, not a cross);
  - crown as tall as wide -> a shallower back lobe, the side lobes dropped and pushed out where the groves allow;
  - loose petal specks -> one petal patch touching the root flare on the pit side.
"""
import numpy as np

INDEX = 1
NAME = 'BlossomTreeM'
BOUNDS = ((-9, 8), (-9, 9), (0, 18))
CROWN = ['blossomB', 'blossomA', 'blossomC', 'blossomTop']
SETUP = dict(collide=[], foliage=list(CROWN), shadow=True, budget=1500, meshes=7)
COLOURS = {}

UNDER, BODY, LIT, SPARK = CROWN   # deep underside, body, lit top, the summit's sparkle patch
BARK, BARK_DARK = 'trunkA', 'trunkB'

# crown lobes: (cx, cy, cz, rx, ry, rz), studs, voxkit axes (+Y = the pit side); evaluated on 1 x 1 x 2-stud blocks
# whose horizontal faces lie on odd heights (the M / XL parity)
LOBES = [
    (-1.5, -1.5, 15.0, 3.6, 3.2, 2.2),    # summit
    (-4.6, -1.8, 13.0, 2.8, 2.9, 2.0),    # left
    (-0.8, -4.4, 12.6, 3.2, 2.4, 2.0),    # back, shallower
    (3.2, -0.4, 11.4, 3.0, 2.6, 2.0),     # right, low
    (-2.2, 3.4, 13.0, 2.8, 2.8, 2.0),     # pit side, lifted so the fork shows under it
    (-0.8, -0.8, 11.6, 3.0, 3.0, 1.8),    # core under the summit
]
POWER = 2.4          # superellipsoid exponent: above 2 the puffs fill their corners a little (rounded drums)
LIT_ROWS = 2         # half-stud rows of each lobe's top that take the lit tone (2 = its top 1-stud row)
SPARK_BOX = (-3, -1, -3, 0)       # (x0, x1, y0, y1): the sparkle patch on the summit's top row, 2 x 3, off-centre

TRUNK = (-1, 1, -1, 1, 1, 10)     # 2 x 2 trunkA post, up into the crown's core (closes the fork: no see-through hole)
FLARE = [(-2, 2, -1, 1, 0, 1), (-1, 1, -2, 2, 0, 1)]   # trunkB: a plus 4 across, the dark ground row
# limbs: 2 x 2 boxes stepping one stud out per stud up, sideways, into the left and right lobes
LIMBS = [
    [(-2, 0, -1, 1, 7, 9), (-3, -1, -1, 1, 8, 11)],
    [(1, 3, 0, 2, 7, 9), (2, 4, 0, 2, 8, 9)],
]
SHADE_Z = 9.5        # bark above this height is in the crown's shadow (trunkB): only the limbs' ends
PETALS = [(-1, 2, 2, 3), (0, 1, 3, 4)]   # (x0, x1, y0, y1) one patch at the pit-side foot, half a stud thick


def _layer(Z):
    """centre of the 2-stud block a cell falls in, block faces on odd heights"""
    return np.floor((Z - 1) / 2) * 2 + 2


def crown(g):
    X, Y, Z = g.X, g.Y, g.Z
    XL, YL, ZL = np.floor(X) + 0.5, np.floor(Y) + 0.5, _layer(Z)
    d = np.stack([np.abs((XL - cx) / rx) ** POWER + np.abs((YL - cy) / ry) ** POWER + np.abs((ZL - cz) / rz) ** POWER
                  for cx, cy, cz, rx, ry, rz in LOBES])
    inside = d.min(0) < 1
    owner = d.argmin(0)
    tone = np.full(X.shape, BODY, object)
    for i in range(len(LOBES)):
        mine = inside & (owner == i)
        if mine.any():
            top = Z[mine].max()
            tone[mine & (Z > top - LIT_ROWS * 0.5)] = LIT
    below1 = np.zeros_like(inside); below1[:, :, 1:] = inside[:, :, :-1]
    below2 = np.zeros_like(inside); below2[:, :, 2:] = inside[:, :, :-2]
    tone[inside & (~below1 | ~below2)] = UNDER
    x0, x1, y0, y1 = SPARK_BOX
    top = Z[inside].max()
    tone[inside & (owner == 0) & (Z > top - 0.5) & (X > x0) & (X < x1) & (Y > y0) & (Y < y1)] = SPARK
    for key in CROWN:
        g.paint(inside & (tone == key), key)
    return inside


def trunk(g):
    for b in FLARE:
        g.box(*b, BARK_DARK)
    bark = g.box(*TRUNK, BARK)
    for limb in LIMBS:
        for b in limb:
            bark |= g.box(*b, BARK)
    g.paint(bark & (g.Z > SHADE_Z), BARK_DARK)


def petals(g):
    for x0, x1, y0, y1 in PETALS:
        g.box(x0, x1, y0, y1, 0, 0.5, LIT)


def build(g):
    trunk(g)
    crown(g)
    petals(g)
