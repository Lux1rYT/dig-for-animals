"""BathStoolViolet, story variant (biome 5, Sudsy Springs): a squat giant's bath stool in the biome's violet.

Primary: a fat d8 seat (3 studs), bullnose by steps and tone (a d7 shade collar under it, a shade underside row, the
pop band, a lit 1-stud rim and lit top) with a half-stud d4 dimple on top.
Signature: the pedestal pinched to d6 under the seat and flared into a d8 foot of four stubby splayed legs on the
diagonals (2 studs tall); the 2-wide gaps between them are 1-deep recesses down to the neck's own face, shaded:
no hole, slot or lid, every slice round or 8 across (cut rule).
Story (pit side +Y): somebody just got up - a lumpy pile of lather left on the seat, filling the dimple and spreading
to the pit-side rim (three notched lobes, stepped on whole studs), and a flat lather puddle on the deck in the
front-right corner by the legs (one more back-left, for the other yaws).
Colours: popShade / pop / popLit on the hard body, cap for the lather (4 tone meshes).
Axes: voxkit/Blender, X right, Y back (+Y = pit side, the camera), Z up; origin = middle of the footprint.
Seen from the pit side, -X is the viewer's right (and the lit side: shadows fall to +X).
"""
import numpy as np

NAME = 'BathStoolViolet'
BOUNDS = ((-4.5, 4.5), (-4.5, 4.5), (0, 8.5))
SETUP = dict(collide=[], shadow=True, budget=900, meshes=4)
COLOURS = {
    'popShade': (104, 50, 188, 'plastic'),   # pop's shadow step, toward violet (hue -8, L -0.09)
    'popLit': (178, 108, 226, 'plastic'),    # pop's lit step, toward warm (hue +7, L +0.10)
}

# rule 7 whole-stud half-widths per 1-stud row out from the axis
D8 = (4, 4, 3, 2)
D6 = (3, 3, 2)
D4 = (2, 1)
D7 = (3.5, 3.5, 2.5, 1.5)   # odd: rows centred on the axis (only under the seat, where its rings face down)

FOOT = 2.0          # the legs (toes out to the d8 circle) from the ground to here
NECK_TOP = 4.0      # the pinched d6 neck from the ground to here (shows 2 studs above the legs)
SEAT_HI = 7.0       # the seat top (3 studs thick); the dimple floor is 0.5 lower; the lather rises to 8.5
DISH = D4           # a dimple, not a bowl (a d6 dish read as a bowl or tray): the seat must read as a seat


def disc(prof, cx=0.0, cy=0.0):
    """footprint mask of a round profile: half-widths per 1-stud row out from the axis (odd profiles: rows centred)"""
    odd = abs(prof[0] - round(prof[0])) > 1e-6
    prof = np.array(tuple(prof) + (0,), float)

    def m(X, Y):
        d = np.abs(Y - cy)
        r = np.floor(d + 0.5).astype(int) if odd else np.floor(d).astype(int)
        r = np.minimum(r, len(prof) - 1)
        return np.abs(X - cx) < prof[r]
    return m


def layer(g, prof, z0, z1, colour, stud=True):
    m = disc(prof)(g.X, g.Y) & (g.Z > z0) & (g.Z < z1)
    g.paint(m, colour, stud)
    return m


def lather(g, lobes, top, colour='cap'):
    """a soft lump of lobes (cx, cy, r, h): ellipsoids centred on a top, drawn in whole-stud columns and half-stud
    layers, so it steps cleanly (half-stud cells made 0.5-stud jaggies and white cubes) and every studded top it
    covers keeps whole studs (rule 6). Integer centres give even widths (r 1.2: 2x2), half-integer ones odd (r 1.45:
    3x3, r 1.4: the 3x3 octagon)"""
    def f(X, Y, Z):
        m = np.zeros(X.shape, bool)
        for cx, cy, r, h in lobes:
            m |= ((X - cx) / r) ** 2 + ((Y - cy) / r) ** 2 + ((Z - top) / h) ** 2 < 1
        return m & (Z > top - 0.5)
    g.shape(f, colour, grain=(1, 1, 0.5), stud=False, only_empty=True)


def build(g):
    X, Y, Z = g.X, g.Y, g.Z
    ax, ay = np.abs(X), np.abs(Y)
    # ---- signature: the pinched d6 neck, flared into four splayed legs on the diagonals
    layer(g, D6, 0, NECK_TOP, 'pop')
    toes = disc(D8)(X, Y) & ~((ax < 1) | (ay < 1))           # the d8 circle less 2-wide gaps on the axes
    g.paint(toes & (Z < FOOT) & (g.key == 0), 'pop')
    g.paint((g.key > 0) & (Z < 0.5), 'popShade')                       # ground row (rule 9)
    gap = ((ax < 1) | (ay < 1)) & (np.maximum(ax, ay) > 2.5) & (Z < FOOT) & (g.key > 0)
    g.paint(gap, 'popShade')                                            # the dark between the legs
    # ---- primary: the d8 seat, bullnose by steps and tone
    collar = (disc(D7)(X, Y) | disc(D6)(X, Y)) & (Z > NECK_TOP) & (Z < NECK_TOP + 0.5)
    g.paint(collar, 'popShade')                                         # collar / rounded underside
    layer(g, D8, NECK_TOP + 0.5, NECK_TOP + 1.0, 'popShade')            # shade underside row
    layer(g, D8, NECK_TOP + 1.0, SEAT_HI - 1.0, 'pop')                  # the band
    layer(g, D8, SEAT_HI - 1.0, SEAT_HI, 'popLit')                      # lit rim and top
    g.clear(disc(DISH)(X, Y) & (Z > SEAT_HI - 0.5))                     # the half-stud dish

    # ---- story: somebody just got up - lather left on the seat: it fills the dimple and heaps toward the pit-side
    # rim in three notched lobes (about 1 / 0.7 / 0.5); a flat puddle of it on the deck by the front-right legs
    g.paint(disc(DISH)(X, Y) & (Z > SEAT_HI - 0.5) & (Z < SEAT_HI), 'cap', stud=False)   # lather fills the dimple
    lather(g, [(-0.5, 0.5, 1.45, 1.5), (-1.5, 2.5, 1.4, 1.0), (1.0, 2.0, 1.2, 0.75)], SEAT_HI)
    lather(g, [(-3.0, 3.0, 1.3, 0.6), (3.0, -3.0, 1.3, 0.6)], 0.0)      # puddles, front-right and back-left corners
