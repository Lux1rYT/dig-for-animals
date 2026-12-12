"""BlossomTreeXL (biome 1, Blossom Valley), set batch T: the approved BlossomTreeM's species, old. Scratch module.

Form (x -12..12, y -10..9, z 0..25, today's box width; 1348 tris of 2400, 5 tone meshes of 7, CHECK / GROUPS /
ANCHOR OK):
  - a 4x4-stud trunk (z 1..15.5) on a solid stepped root flare: a 7x7 dark ground step with the corners cut and a
    5x5 bark step above it (fix round 1: replaces the flat 1-stud root plates that read as feet);
  - seven puffs (superellipsoids, POWER 2.4, on 1x1x2-stud blocks with faces on ODD heights, the M/XL parity): a
    round summit 19-25 (widest at 21-23, about four fifths as wide under and on top: the peak), a left outer puff
    19-25 and a right outer puff 21-25 that reach x -12 / +12 at 21-23 and meet the summit's top layer, so no window
    shows between them (fix round 1: widened from x -10..9), a back puff
    19-23, a front-right puff 17-21, a core 15-19 that holds the trunk top, and a LOW pit-side puff 13-17 over +Y
    that hides the upper trunk from the drop camera, so the crown is about twice the visible trunk there;
  - tones as M; the blossomB row only under each puff's own lowest layer;
  - one stepped limb on +Y from z 9 that ends under the low pit puff's band (its middle step reaches z 13, closing
    the side window in the fork); the right limb is gone (GroveT3: it
    came within 1 stud of the L crown at x 4-7, z 13-16); no stray light trunk cell under the crown;
  - three petal tiles butted against the flare.
GroveT3 limits: below z 21 the L crowns at +-12 along keep the XL crown within about x -10..+9 (the right outer puff
starts at 21, the left one's 19-21 layer is narrow), so the full +-12 reach is the 21-23 layer only.
Faults left: the 21-25 top now reads as one broad flat canopy, an umbrella or table top in the level view
(gstop), over the lower puffs; the outer puffs are rounded bumps at the rim rather than full puffs.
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
    (-0.4, -0.6, 22.0, 7.0, 6.4, 2.8),   # summit, layers 19-25: widest at 21-23, two thirds as wide under and on top: a round peak
    (-8.0, -0.6, 22.0, 3.9, 4.6, 2.2),    # left outer, 19-25: a round puff, widest at 21-23 (above the L crowns), small under and cap
    (8.2, 0.2, 22.4, 3.8, 4.4, 2.2),      # right outer, 21-25: widest at 21-23, inset top (below 21 GroveT3's L crowns)
    (0.0, -6.2, 19.6, 6.0, 3.4, 2.4),     # back, 19-23, inset top
    (-2.6, 5.0, 14.6, 3.6, 3.2, 2.4),     # pit side, low: 13-17, inset top; hides the upper trunk from the drop camera
    (4.0, 6.0, 18.6, 3.6, 3.2, 2.4),      # front right, 17-21, inset top
    (0.0, -1.0, 16.6, 5.2, 5.0, 2.4),     # core, 15-19, inset top: holds the trunk top
]
POWER = 2.4
LIT_ROWS = 2
TRUNK_HW = 2
TRUNK_TOP = 15.5
FLARE = [(-3.5, 3.5, -2, 2), (-2, 2, -3.5, 3.5), (-3, 3, -3, 3), (-2.5, 2.5, -2.5, 2.5, 1, 2)]
SHADE = 1.0
LIMBS = [
    ((-3, 0, 1, 4, 9, 11), (-4, -1, 2, 5, 10, 13), (-4.5, -1.5, 3, 6, 11, 13)),          # to the low pit puff, ending under its band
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
