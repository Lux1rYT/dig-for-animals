"""BlossomTreeXL (biome 1, Blossom Valley), set batch T: the approved BlossomTreeM's species, old. Scratch module.
Fix round 2 (the fix-1 module is kept as out/b01s/T/BlossomTreeXL/fix1_XL.py.txt).

Form (x -12..12, y -9..9, z 0..25, today's box width; 1382 tris of 2400, 5 tone meshes of 7, CHECK / GROUPS /
ANCHOR OK):
  - a thick trunk, 4.5 x 5 studs (z 1..16.5), on a solid stepped root flare (a 7x7 dark ground step with the corners
    cut, a 6x6 bark step); it is not a full 5x5 because GroveT3's L crown sits half a stud off a 5x5 trunk at -x;
  - the canopy is broken into puffs (fix round 2: the 21-25 top was one flat light slab, a lid): a raised summit dome
    21-25 (its 23-25 top two thirds as wide, 2 studs over the rim) and five rim puffs at 19-23 (+-x reaching x 12 at
    21-23, back, front right, front left), each with its own lit top and a half-width 19-21 bottom carrying its
    blossomB underside, so the top has value steps;
  - under the rim, two lower puffs 15-19 balance left and right (x -9 and +9): the +x one holds up the +x overhang;
    a core 15-19 and an upper core 19-21 close the side windows under the summit; a low central pit-side puff 13-17
    hides the upper trunk from the drop camera;
  - tones as M; the blossomB row under each puff's own lowest layer;
  - three stepped limbs, each ending under a puff's band: one on +Y to the low pit puff, one up and out to each lower
    puff (they link the trunk to the canopy); three petal tiles butted against the flare.
GroveT3 limits: below z 21 the L crowns at +-12 along keep the XL crown within about x -10..+9, so the full +-12 reach
is the 21-23 layer only; limbs keep 1 stud off the L crowns (x within about +-4.5 at z 14-17).
Faults left: in the level view (gstop) the canopy is still a broad, fairly flat-topped crown, now in puffs; the summit
stands only 2 studs over the rim (the box top is 25).
"""
import numpy as np

INDEX = 1
NAME = 'BlossomTreeXL'
BOUNDS = ((-14, 14), (-14, 14), (0, 27))
CROWN = ['blossomB', 'blossomA', 'blossomC']
SETUP = dict(collide=[], foliage=list(CROWN), shadow=True, budget=2400, meshes=7)
COLOURS = {}

UNDER, BODY, LIT = CROWN          # deep underside, body, lit top
BARK, BARK_DARK = 'trunkA', 'trunkB'

# crown lobes: (cx, cy, cz, rx, ry, rz), studs, voxkit axes (+Y = the pit side); evaluated on 1 x 1 x 2-stud blocks
# whose horizontal faces lie on ODD heights (the M / XL parity)
LOBES = [
    (-0.4, -1.0, 22.2, 5.2, 4.8, 2.2),    # summit dome, layers 21-25: its 23-25 top two thirds as wide, 2 studs over the rim
    (-8.2, -0.4, 21.8, 3.8, 4.2, 1.96),   # rim, -x: 21-23 reaches x -12, a half-width 19-21 bottom (rounded under)
    (8.3, 0.6, 21.8, 3.7, 4.0, 1.96),     # rim, +x: 21-23 reaches x +12, a half-width 19-21 bottom
    (-0.4, -6.4, 21.8, 5.8, 3.0, 1.96),   # rim, back
    (3.6, 5.6, 21.8, 3.8, 3.0, 1.96),     # rim, front right
    (-4.6, 4.4, 21.8, 3.2, 2.8, 1.96),    # rim, front left
    (5.8, 1.2, 17.8, 3.4, 3.6, 2.2),      # lower +x: 15-19, under the +x rim (holds up the overhang)
    (-5.8, 0.8, 17.8, 3.4, 3.6, 2.2),     # lower -x: 15-19, balances it
    (0.0, -1.6, 17.8, 4.4, 4.0, 2.2),     # core, 15-19, set back: holds the trunk top
    (0.4, -1.0, 19.8, 6.4, 4.9, 2.2),     # upper core, 19-21 (17-19 narrower): fills under the summit and the rim, no side windows
    (-0.8, 5.2, 14.6, 3.2, 2.8, 2.4),     # pit side, low and central: 13-17, hides the upper trunk from the drop camera
]
POWER = 2.4
LIT_ROWS = 2
TRUNK_HW = 2
TRUNK_TOP = 16.5
FLARE = [(-3.5, 3.5, -2, 2), (-2, 2, -3.5, 3.5), (-3, 3, -3, 3), (-3, 3, -3, 3, 1, 2)]
SHADE = 1.0
LIMBS = [
    ((-2, 2.5, -2.5, 2.5, 1, 16.5),),                                                    # the trunk thickened to 4.5 x 5 (GroveT3: an L crown sits 0.5 stud off a 5x5 at -x)
    ((-2.5, 0, 1, 3.5, 9, 11), (-3, -0.5, 2, 4.5, 10, 13), (-3, -0.5, 3, 5.5, 11, 13)),    # to the low pit puff, ending under its band
    ((-3, -1, -0.5, 2, 12, 15), (-4.5, -2, 0, 2.5, 14, 16)),                              # up and out to the lower -x puff
    ((1, 3, -0.5, 2, 12, 15.5), (2, 4.5, 0, 2.5, 14.5, 17)),                              # up and out to the lower +x puff
]
PETALS = [(-1, 0.5, 3.5, 4.5), (3.5, 4.5, -1, 0.5), (-4.5, -3.5, 0, 1.5)]


def _layer(Z):
    """centre of the 2-stud block a cell falls in, block faces on odd heights"""
    return np.floor((Z - 1) / 2) * 2 + 2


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
