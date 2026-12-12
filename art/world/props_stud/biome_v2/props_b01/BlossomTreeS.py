"""BlossomTreeS (biome 1, Blossom Valley), set batch T: the approved BlossomTreeM's species, young. Scratch module.

Form (x -5..5, y -5..4, z 0..12, within today's S box; 398 tris of 900, 5 tone meshes of 7, CHECK / GROUPS / ANCHOR OK):
  - a 2x2-stud trunk (z 1..7) on a 1-stud dark root flare (a plus of 4x2 + 2x4 studs);
  - five superellipsoid puffs (POWER 2.4) on 1x1x2-stud blocks with faces on EVEN heights (S/L parity):
    summit 8-12 left of and behind the trunk, left shoulder 6-10, back 6-10, a one-layer right puff 6-8 (the right
    side steps down, so the outline is lopsided like M's and not a cube) and a lifted pit-side puff 8-10 over +Y;
    no core lobe, so notches stay between the puffs;
  - each puff's own top stud is blossomC (the bright top, per puff, no shared cap), the body blossomA, and a
    1-stud blossomB row over every exposed underside (the anchor colour: 20% of the drop outline);
  - two 1-stud limbs, not 2x2 blocks: one steps up and out to the pit puff (the story on +Y), a short stub runs
    into the right puff; only the bark within 1 stud under the crown is trunkB, so no brown block under the crown;
  - two petal tiles (z 0..0.5) tucked against the flare corners on +Y, not loose plates out on the deck.
Groups: the crown stays inside today's S crown on the neighbour-facing sides (GroveT2, GroveT2Five, PondSide,
Bridge), the limbs go forward (+Y) because the neighbours sit at +-X, the left petal keeps 1 stud from the Pond.
Faults left: at gfar the tiers read a little like a parasol (flat-bottomed layers); the one-layer right puff is a
thin shelf in the level view; the bare trunk is long for the crown in the drop view.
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
    (-0.8, -0.8, 10.0, 2.4, 2.4, 2.0),    # summit, layers 8-12, a little left of and behind the trunk
    (-3.0, -0.4, 8.0, 2.0, 2.6, 2.0),     # left shoulder, 6-10
    (-0.2, -3.0, 8.0, 2.6, 2.0, 2.0),     # back, 6-10
    (2.6, -0.6, 7.0, 2.2, 2.4, 1.2),      # right, low: one layer, 6-8, so the right side steps down
    (-1.2, 2.6, 9.0, 2.0, 1.8, 1.2),      # pit side, lifted: 8-10 only, so the fork shows under it
]
POWER = 2.4
LIT_ROWS = 2
TRUNK_HW = 1
TRUNK_TOP = 7
FLARE = [(-2, 2, -1, 1), (-1, 1, -2, 2)]
SHADE = 1.0
LIMBS = [
    ((-1.5, -0.5, 0.5, 1.5, 5, 6.5), (-2, -1, 1, 2, 6, 7.5), (-2.5, -1.5, 1.5, 2.5, 7, 9)),   # 1-stud limb, up and out to the pit lobe
    ((0.5, 1.5, -0.5, 0.5, 5.5, 6.5), (1, 2, -0.5, 0.5, 6, 7)),                              # short stub into the low right lobe
]
PETALS = [(1, 2.5, 1, 2), (-2, -1, 1, 2.5)]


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
    tone[inside & (~below1 | ~below2)] = UNDER
    return inside, tone


def trunk(g, crown_cells):
    h = TRUNK_HW
    for x0, x1, y0, y1 in FLARE:                     # root flare: the dark ground row
        g.box(x0, x1, y0, y1, 0, 1, BARK_DARK)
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
