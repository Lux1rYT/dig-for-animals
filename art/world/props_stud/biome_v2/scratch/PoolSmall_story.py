"""PoolSmall, variant "story" (biome 5, Sudsy Springs): a chunky studded hot-pool rim; a lava-glow vent in the
middle with a cluster of big pearl suds bubbles rising from its ripple at the back; and on the pit side a foam
drift that carries an animal's paw print, overflows the rim and drips down the front wall.

Axes: voxkit/Blender, X right, Y back, Z up; the pit side (the camera) is +Y, so the story sits on +Y (front left)
and the signature rises at the back right, where it breaks the drop view's top outline; the two balance on the
diagonal and leave the vent and the left half of the waterline in view. Origin: middle of the footprint, ground.

Parts (rules of biome_v2/PLAN.md):
  primary    rim d16 outer, d13 hole, 3 high, standing on the ground: ledgeShade 1-stud skirting (the anchor along
             the drop view's lower edge, rule 11), softWhite body and studded top band
  waterline  a 4-connected 1-stud ledgeShade ring (d13 minus d10) flush with the rim top; water 0.5 below (rule 13)
  water      solid and smooth: poolWater d10, a raised poolDeep ripple ring d6, a glowNeon vent d4 (three steps)
  signature  three half-sunk suds bubbles d6 (top at the box's 6.5), d4, d2.5: cap body, a 1-stud poolWater
             mirror band and a foamShade underside (the d2.5 cap and shade only)
  foam       a 4-lobe drift (main lobe a flat-topped puck), its overflow band with 3 drips, a d4 dome at the front
             right and two collars where the bubbles meet the rim; cap with foamShade undersides, thickest on +Y
  story      the paw print (2x2 pad pressed 0.5 in, three 1x1 toes flush) and the overflow drips, the long one
             running over the green skirting
"""
import numpy as np

NAME = 'PoolSmall'
BOUNDS = ((-8.5, 8.5), (-8.5, 8.5), (0.0, 6.5))
SETUP = dict(collide=[], shadow=True, budget=2000, meshes=7)
COLOURS = {'poolDeep': (175, 217, 200, 'water')}

RIM_TOP = 3.0          # top of the rim and of the waterline ring
WATER = 2.5            # water surface: 0.5 under the rim top (rule 13)
R_OUT, R_IN, R_WATER = 8.0, 6.5, 5.0   # d16 rim, d13 hole, d10 water (d13 minus d10 is a 4-connected 1-stud ring)


def disk(r, cx=0.0, cy=0.0):
    return lambda X, Y: (X - cx) ** 2 + (Y - cy) ** 2 < r * r


def underside(m):
    """cells of a mass with none of the same mass under them but some above: its bottom half-stud and overhangs
    (a mass only half a stud thick stays cap, so no shade shows on a top)"""
    up = np.zeros_like(m)
    up[:, :, 1:] = m[:, :, :-1]
    down = np.zeros_like(m)
    down[:, :, :-1] = m[:, :, 1:]
    return m & ~up & down


def ball(g, cx, cy, cz, r, band=True):
    """a half-sunk suds bubble, pearl-toned: a cap body (the only top allowed to bloom), a foamShade underside
    half-stud where it meets the water, the rim or air, and above it a 1-stud poolWater band as if it mirrors the
    water (counted up each column from the ball's own bottom, so the band follows the curve and never breaks into
    single cells; off for the d2.5, too small for three tones). Drawn only into empty cells above the water so the
    rim keeps its own cells; smooth, so the half-stud grain only rounds it"""
    m = g.shape(lambda X, Y, Z: ((X - cx) ** 2 + (Y - cy) ** 2 + (Z - cz) ** 2 < r * r) & (Z > WATER),
                'cap', grain=0.5, stud=False, only_empty=True)
    rank = np.cumsum(m, axis=2) * m              # 1 = the column's lowest cell of this ball
    if band:
        g.paint(m & (rank >= 2) & (rank <= 3) & (g.Z < cz + 0.5), 'poolWater', stud=False)
    g.paint(underside(m), 'foamShade', stud=False)
    return m


def lobe_fn(lobes, seed, lumpy=0.18):
    """union of lumpy lobes [(cx, cy, cz, rx, ry, rz[, pz])]: round in plan, pz above 2 flattens the top (a puck
    with a rounded edge); the first lobe is the main one and the least lumpy"""
    def fn(X, Y, Z):
        m = np.zeros(X.shape, bool)
        for i, lb in enumerate(lobes):
            cx, cy, cz, rx, ry, rz = lb[:6]
            pz = lb[6] if len(lb) > 6 else 2.0
            d = ((X - cx) / rx) ** 2 + ((Y - cy) / ry) ** 2 + np.abs((Z - cz) / rz) ** pz
            n = np.sin(X * 1.7 + seed + i) * np.sin(Y * 1.3 + 2 * seed) * 0.5 + np.sin(Z * 2.1 + seed) * 0.5
            m |= d < 1 + (lumpy if i else lumpy * 0.3) * n
        return m
    return fn


def foam(g, lobes, seed, floor=WATER, lumpy=0.1):
    """a lumpy foam mass on whole-stud columns (so the studded rim top it covers stays whole studs), half-stud
    layers: cap, its underside half-stud foamShade (rule 9, smooth part)"""
    fn = lobe_fn(lobes, seed, lumpy)
    m = g.shape(lambda X, Y, Z: fn(X, Y, Z) & (Z > floor), 'cap', grain=(1, 1, 0.5), stud=False, only_empty=True)
    g.paint(underside(m), 'foamShade', stud=False)
    return m


def overflow(g):
    """the foam spilling over the pit-side rim edge, icing-style: a band at the top of the wall (wrapping the step
    of the round wall) and three drips of different lengths, 1 stud apart; the long one runs over the green
    skirting. Shade on the band's lower edge and the drip tips (underside)"""
    boxes = [(-0.5, 3, 8, 8.5, 2.5, 3.5), (3, 3.5, 7.5, 8.5, 2.5, 3.5), (3, 5, 7, 7.5, 2.5, 3.5),   # band
             (-0.5, 0.5, 8, 8.5, 1.5, 2.5), (1.5, 2.5, 8, 8.5, 0.5, 2.5), (3.5, 4.5, 7, 7.5, 1.0, 2.5)]  # drips
    m = np.zeros(g.key.shape, bool)
    for x0, x1, y0, y1, z0, z1 in boxes:
        m |= (g.X > x0) & (g.X < x1) & (g.Y > y0) & (g.Y < y1) & (g.Z > z0) & (g.Z < z1)
    m &= g.key == 0
    g.paint(m, 'cap', stud=False)
    g.paint(underside(m), 'foamShade', stud=False)


def build(g):
    # --- primary: the rim, standing on the ground (the rows' version floated 1 stud)
    g.shape(lambda X, Y, Z: disk(R_OUT)(X, Y) & (Z < 1), 'ledgeShade')                       # skirting, anchor
    hole = disk(R_IN)
    g.shape(lambda X, Y, Z: disk(R_OUT)(X, Y) & ~hole(X, Y) & (Z > 1) & (Z < RIM_TOP), 'softWhite')   # body, top band
    g.shape(lambda X, Y, Z: hole(X, Y) & ~disk(R_WATER)(X, Y) & (Z > 1) & (Z < RIM_TOP), 'ledgeShade')   # waterline
    # --- water: solid, 0.5 under the rim top: poolWater, a raised poolDeep ripple ring d6, the glowNeon vent d4
    wz = (1, 1, 0.5)
    g.shape(lambda X, Y, Z: disk(R_WATER)(X, Y) & (Z > 1) & (Z < WATER), 'poolWater', grain=wz, stud=False)
    g.shape(lambda X, Y, Z: disk(3.0)(X, Y) & ~disk(2.0)(X, Y) & (Z > 1) & (Z < WATER + 0.5), 'poolDeep',
            grain=wz, stud=False)
    g.shape(lambda X, Y, Z: disk(2.0)(X, Y) & (Z > 1) & (Z < WATER), 'glowNeon', grain=wz, stud=False)

    # --- signature: the suds bubble cluster, half-sunk at the back, falling to the right (-X) as seen from the pit
    ball(g, -3.0, -4.0, 3.5, 3.0)                 # d6, sits across the rim, rises to the box top
    ball(g, 1.0, -4.0, 3.0, 2.0)                  # d4
    ball(g, -5.25, -1.25, 3.25, 1.25, band=False)  # d2.5

    # --- story, front left (diagonal to the bubbles): a round foam drift across the pit-side rim, flat-topped for
    # the paw print, with notched side lobes; it overflows the rim edge and drips down the pit-side wall
    drift = [(3.0, 5.75, 3.25, 2.75, 2.4, 1.25, 4.0), (0.0, 6.75, 3.25, 1.4, 1.2, 0.8),
             (5.75, 3.25, 3.1, 1.2, 1.2, 0.7), (1.25, 3.5, 2.9, 0.8, 0.8, 0.5)]
    foam(g, drift, 1)
    overflow(g)
    # the other foam blobs, domed (a flat lump reads as a brick): thickest at the front, collars where the
    # bubbles meet the water; the left half of the waterline stays bare so the green ring frames the water
    # small blobs as stepped domes, no noise (centre on a stud middle and r 1.5: a 3x3 base and a plus on top;
    # centre on a stud corner and r 2: a d4 octagon and a 2x2 cap), placed off the waterline the camera sees
    foam(g, [(-5.0, 4.0, 2.75, 2.0, 2.0, 1.4)], 3, lumpy=0)                                     # front right
    foam(g, [(3.5, -3.5, 2.9, 1.5, 1.5, 1.2)], 6, lumpy=0)                                      # collar, d4 and rim
    foam(g, [(-6.5, -3.5, 3.0, 1.5, 1.5, 1.1)], 7, lumpy=0)                                     # collar, d6 and d2.5

    paw(g, 3.0, 6.5)


def paw(g, px, py):
    """a paw print on the top of the front foam: a 2x2 pad pressed half a stud in (so it shows in form too) and
    three 1x1 toes flush (a half-stud pocket shows only a third of a 1-stud toe from 37.6 degrees), all foamShade,
    toes away from the camera (-Y) so it reads upright in the drop view"""
    X, Y = g.X[:, :, 0], g.Y[:, :, 0]
    pad = (np.abs(X - px) < 1.0) & (np.abs(Y - py) < 1.0) & ~((np.abs(X - px) > 0.5) & (np.abs(Y - py) > 0.5))
    toes = np.zeros_like(pad)
    for tx, ty in ((-1.5, -1.5), (0.0, -2.0), (1.5, -1.5)):
        toes |= (np.abs(X - px - tx) < 0.5) & (np.abs(Y - py - ty) < 0.5)
    occ = g.key > 0
    cap = g.k('cap')
    for i, j in zip(*np.nonzero(pad | toes)):
        col = np.nonzero(occ[i, j])[0]
        if not len(col) or g.key[i, j, col.max()] != cap:
            continue
        top = col.max()
        if pad[i, j] and top > 0 and g.key[i, j, top - 1] == cap:
            g.key[i, j, top] = 0
            top -= 1
        g.key[i, j, top] = g.k('foamShade')
        g.stud[i, j, top] = False
