"""BlossomTreeL (biome 1, Blossom Valley), set batch T: the approved BlossomTreeM's species, grown. Scratch module.

Form (x -9..10, y -9..8, z 0..20, inside today's L box; 808 tris of 1800, 5 tone meshes of 7, CHECK / GROUPS /
ANCHOR OK):
  - a 3x3-stud trunk (z 1..12.5) on a dark root flare (5x3 + 3x5 studs);
  - six puffs (superellipsoids, POWER 2.4, on 1x1x2-stud blocks with faces on EVEN heights) of different sizes and
    heights (fix round 1: they were near-identical pancakes): a summit dome 14-20 (widest at 16-18, its 18-20 top
    about 2 studs in), a left shoulder 12-16, a raised back puff 14-18 that makes the crown stand taller, a low wide
    right puff 10-14 (the widest reach, to x 10), the smallest pit-side puff 12-16 over +Y, and a thin core 12-14 set
    back behind the trunk that now reaches into the right puff (no see-through gap between them and the limb);
    the shoulder/right/pit/back puffs have inset tops (two layers, the upper narrower);
  - tones as M; the blossomB row only under each puff's own lowest layer, so the summit dome has no mid stripe;
  - a V fork of two stepped 2x2 limbs from z 7, both ending under their puff's band, with one bridging block
    (x -2.5..-0.5, y 2.5..4, z 10.5..12) in the crotch: no see-through gap between the right puff, the crown and the
    limbs from the grey / side views (fix round 1); no bark shows from the top view any more (the right limb end
    that poked out at x 2-4, y 3-4 is trimmed);
  - two petal tiles butted against the flare's arm ends.
Size (fix round 1): from 16 x 15 to 19 x 17 studs. It cannot grow more: the GroveT3 XL crown and the GroveT2 M crown
stop the left shoulder at x -9 (its 14-16 layer at x -9..-8 left both baseline overlaps), and above z 16 the GroveT3
XL baseline crown keeps L inside today's L dome.
Faults left: the puffs read a little as separate pads at close range; the fork is a broad brown wedge in gstop.
"""
import numpy as np

INDEX = 1
NAME = 'BlossomTreeL'
BOUNDS = ((-12, 12), (-12, 12), (0, 22))
CROWN = ['blossomB', 'blossomA', 'blossomC']
SETUP = dict(collide=[], foliage=list(CROWN), shadow=True, budget=1800, meshes=7)
COLOURS = {}

UNDER, BODY, LIT = CROWN          # deep underside, body, lit top
BARK, BARK_DARK = 'trunkA', 'trunkB'

# crown lobes: (cx, cy, cz, rx, ry, rz), studs, voxkit axes (+Y = the pit side); evaluated on 1 x 1 x 2-stud blocks
# whose horizontal faces lie on EVEN heights (the S / L parity)
LOBES = [
    (0.0, -0.6, 16.6, 4.6, 4.4, 2.8),     # summit dome, layers 14-20: widest at 16-18, 14-16 a little narrower, 18-20 inset ~2 studs
    (-5.4, -1.0, 13.4, 3.6, 3.8, 2.4),    # left shoulder, 12-16, its 14-16 top inset ~1 stud
    (0.4, -6.0, 15.6, 4.4, 3.4, 2.4),     # back, raised: 14-18, so the crown stands taller behind the summit
    (5.4, 0.8, 11.6, 4.2, 3.0, 2.4),      # right, low and the widest reach: 10-14, inset top
    (-2.4, 5.0, 13.6, 2.8, 2.8, 2.4),     # pit side, the smallest: 12-16, inset top, the fork shows under it
    (0.6, -1.0, 13.0, 4.2, 3.4, 1.2),     # core, 12-14 only, set back; reaches the right puff so no see-through gap
]
POWER = 2.4
LIT_ROWS = 2
TRUNK_HW = 1.5
TRUNK_TOP = 12.5
FLARE = [(-2.5, 2.5, -1.5, 1.5), (-1.5, 1.5, -2.5, 2.5)]
SHADE = 1.0
LIMBS = [
    ((-2.5, -0.5, 0.5, 2.5, 7, 9), (-3.5, -1.5, 1.5, 3.5, 8, 10), (-3.5, -1.5, 2.5, 4.5, 9, 11), (-3.5, -1.5, 3.5, 5.5, 10, 12), (-2.5, -0.5, 2.5, 4, 10.5, 12)),   # to the pit puff, ending under its band
    ((0.5, 2.5, 0.5, 2.5, 7, 9), (1.5, 3.5, 1, 3, 8, 10), (2.5, 4.5, 1, 3, 9, 11)),                                              # to the low right puff, ending under its band
]
PETALS = [(-0.5, 1, 2.5, 3.5), (2.5, 3.5, -1, 0.5)]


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
