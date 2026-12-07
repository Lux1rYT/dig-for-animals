"""BathStoolViolet, design variant "material": value and colour structure first.

Form: a d8 seat (7.5 studs tall overall, inside the rows' 8 x 8 x 8 box) with a bullnose edge and a half-stud d6 dish
on top, on a pedestal pinched to d6 under the seat that flares back out to a d8 foot ring in the ground row (an
hourglass that mirrors the seat). Arch recesses 2 wide and 0.5 deep on the four axis faces run from the foot up into
the shadow under the seat and fake four legs; the legs thicken onto the foot on the diagonals. The pit-side (+Y) and
wall-side arches cut through the foot ring, so from the camera the two front legs stand on their own feet; the side
arches stop on the ring, so the side flare stays one clean line in the drop silhouette.

Value: one material (pop) in three tones from one integer-RGB ramp, three steps in greyscale (about 50/25/25 of the
drop view): popLit (L +0.125, hue +6 toward yellow) on the seat top and its top row, the light step; pop on the seat
band and the legs, the mid step; popShade (L -0.122, hue -10 toward violet) on the dark bullnose bevel, the neck under
the seat, the arch backs and the ground row, the dark step. The bullnose reads light/mid/dark top to bottom; every
tone row on a studded face is a whole stud. All three tones are 0.15+ Oklab L from the deck, so the anchor runs the
whole drop-view silhouette edge. 3 tone meshes (cap 4).

Cut rule: no hole, slot or lid; above the ground row every horizontal slice is a d6 (notched 0.5 by the arches),
the d7/d6 bevel or a d8 round. The bevel trim (the d8 inset half a stud, joined to the d6 neck) steps in half studs
on the diagonals, but only under the seat, hidden top-down.

Axes: voxkit/Blender, X right, Y back (+Y = the pit side, where the camera is), Z up; origin = middle of the
footprint on the ground.
"""
import numpy as np

NAME = 'BathStoolViolet'
BOUNDS = ((-5, 5), (-5, 5), (0, 9))
SETUP = dict(collide=[], shadow=True, budget=900, meshes=4)
COLOURS = {
    'popLit': (184, 120, 230, 'plastic'),     # pop lit step: L +0.125, hue +6 (toward yellow), 0.115 from #C9A6FF
    'popShade': (90, 48, 170, 'plastic'),     # pop shadow step: L -0.122, hue -10 (toward violet)
}

# whole-stud half-widths per row from the axis (research rule 7)
D8 = (4, 4, 3, 2)
D6 = (3, 3, 2)

# heights (studs)
ARCH_TOP = 4.0       # arches run from the ground up into the neck's shadow
NECK = (4.0, 5.0)    # the pinch under the seat, in shadow
BEVEL = (5.0, 5.5)   # bullnose underside: the d8 inset half a stud
BAND = (5.5, 6.5)    # seat band, mid
TOP = (6.5, 7.5)     # seat top row and top, lit
DISH = 0.5           # dish depth


def disc(hw, X, Y):
    """a round on the whole-stud lattice: row j = floor(|Y|) spans |X| < hw[j]"""
    j = np.floor(np.abs(Y)).astype(int)
    lim = np.zeros_like(X)
    for i, h in enumerate(hw):
        lim = np.where(j == i, h, lim)
    return np.abs(X) < lim


def disc7(X, Y):
    """the d8 inset by half a stud (a d7 on the half-stud lattice): the bullnose trim under the seat"""
    ay = np.abs(Y)
    lim = np.where(ay < 1.5, 3.5, np.where(ay < 2.5, 2.5, np.where(ay < 3.5, 1.5, 0)))
    return np.abs(X) < lim


def build(g):
    X, Y, Z = g.X, g.Y, g.Z

    def zb(z0, z1):
        return (Z > z0) & (Z < z1)

    d6, d8 = disc(D6, X, Y), disc(D8, X, Y)
    strip_y = np.abs(X) < 1          # the +Y / -Y arches, 2 wide
    strip_x = np.abs(Y) < 1          # the +X / -X arches
    diag = (np.abs(X) > 2) & (np.abs(X) < 3) & (np.abs(Y) > 2) & (np.abs(Y) < 3)   # the d8 cell on each diagonal

    # pedestal: a d6 column from the ground to the seat, mid tone
    g.paint(d6 & zb(0, NECK[1]), 'pop')
    # the foot: a d8 ring in the ground row (the flare, mirroring the seat), the legs thickening onto it on the
    # diagonals; ground row and the neck in shadow
    g.paint(d8 & zb(0, 1), 'popShade')
    g.paint(diag & zb(1, 2), 'pop')
    g.paint(d6 & zb(*NECK), 'popShade')

    # arch recesses half a stud deep from the foot ring up into the neck; the back of each recess is shadow
    ax, ay = np.abs(X), np.abs(Y)
    face = (strip_y & (ay > 2.5)) | (strip_x & (ax > 2.5))
    back = (strip_y & (ay > 2) & (ay < 2.5)) | (strip_x & (ax > 2) & (ax < 2.5))
    g.clear(face & zb(1, ARCH_TOP))
    g.paint(back & zb(1, ARCH_TOP) & (g.key > 0), 'popShade')
    # the pit-side and wall-side arches run down through the foot ring, so from the camera the two front legs
    # stand on their own flared feet; the side arches stop on the ring, keeping the side flare one clean line
    g.clear(strip_y & (ay > 2.5) & zb(0, 1))

    # seat: the bullnose in three values, dark bevel under, mid band, lit top row and top
    g.paint((disc7(X, Y) | d6) & zb(*BEVEL), 'popShade')
    g.paint(d8 & zb(*BAND), 'pop')
    g.paint(d8 & zb(*TOP), 'popLit')
    # the dish: a d6 sunk half a stud into the lit top, leaving a 1-stud lit rim (the bullnose's crown)
    g.clear(d6 & zb(TOP[1] - DISH, TOP[1]))
