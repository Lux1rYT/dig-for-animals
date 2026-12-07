"""BathStoolViolet (biome 5, Sudsy Springs): the giant's violet bath stool. Fix pass 2, angle "rounded square":
the fix pass 1 hourglass and its lit / mid / dark bullnose are kept; the d8 rounds [4,4,3,2] are gone. At 8 studs the
d8's two 1-stud steps per corner read as a plus / cross from above and as a stepped octagon in the drop view. Real
plastic bath stools are soft squares, so every slice is now one rounded square on the whole-stud lattice: a square
with its four corners notched by one stud, rows [4,4,4,3] at 8 studs. Top-down that is a cushioned square, and from the
pit side the seat face is one 6-stud front with a single 1-stud step at each end.

One outline family, each part the seat's outline offset inward, so the hourglass stays one shape:
  seat and foot   8 x 8, rows [4,4,4,3]: corners notched 1 x 1
  bevel           7 x 7 on the half-stud lattice, the seat offset 0.5 in (a trim under the seat, never seen from above)
  waist and neck  6 x 6, rows [3,3,2] (the d6 already is a 6-stud square notched 1 x 1)

Form, 8 x 8 x 8 studs (the rows' box), bottom to top, z in studs. Every profile is monotonic: 8 / 6 / 7 / 8.
  foot      z 0-2, the 8-stud rounded square, whole and flat on the deck: no notches, toes or lobes. Ground row
            (z 0-1) in shade (rule 9), top row (z 1-2) in the body's mid tone, so it reads as the body widening onto
            the deck, not a plinth. One whole-stud ledge up to the waist (1 stud on the axes, 2 at the corners), all
            whole studs, so the ledge is studded.
  waist     z 2-5, the 6-stud rounded square: the pinch.
  recesses  four, one on each axis face, plain rectangles 2 wide, 0.5 deep, the full waist height, backs and floors in
            shade. The waist's 4-stud axis face keeps a 1-stud jamb each side, so the corners read as four legs.
            0.5 deep, the waist stays solid and 6 across (rule 19).
  neck      z 5-5.5, the waist outline in shade, and
  bevel     z 5.5-6, the 7-stud rounded square, in shade: one 1-stud dark band, the bullnose's underside.
  seat      z 6-8, the 8-stud rounded square, solid and flat: a mid band under a lit top row, studs over the whole
            top. No dish, rim, slot or lid.

Colours: one material, pop, in three tones from one integer-RGB ramp (rule 8), 3 tone meshes (cap 4). popLit and
popShade are the biome's shared pop ramp, the same keys and values as props_b05/TowelStack.py and
props_b05/BathStoolViolet.py (the kit has one palette; b05.from_modules refuses a key with two values).
  popLit   (181, 111, 220)  the seat top and top row
  pop      (143, 69, 216)   base key: the seat band, the waist and legs, the foot's top row
  popShade (101, 56, 184)   the neck, the bevel, the recess backs and floors, the ground row

Cut rule (rule 19): no hole, slot or lid; every slice at least the 6-stud square, notched 0.5 on its axis faces. No
story detail and no loose ground bits: a small, much-repeated hard prop (10 of 22 placed with BathStool), kept calm.

BathStool (paleLilac) is the same model: props_b05/BathStool.py calls shape() with its own three tones.

Axes: voxkit/Blender, X right, Y back (+Y = the pit side, where the camera is), Z up; origin = middle of the
footprint on the ground. The prop is 4-fold symmetric, so it reads the same from any 90-degree group yaw.
"""
import numpy as np

NAME = 'BathStoolViolet'
BOUNDS = ((-5, 5), (-5, 5), (0, 9))
SETUP = dict(collide=[], shadow=True, budget=900, meshes=4)
COLOURS = {
    'popLit': (181, 111, 220, 'plastic'),     # pop's lit step; shared with TowelStack and BathStoolViolet
    'popShade': (101, 56, 184, 'plastic'),    # pop's shadow step; shared with TowelStack and BathStoolViolet
}
TONES = dict(lit='popLit', mid='pop', shade='popShade')

# whole-stud half-widths per 1-stud row out from the axis: rounded squares, each corner notched by one stud
SQ8 = (4, 4, 4, 3)   # the seat and the foot
SQ6 = (3, 3, 2)      # the waist and the neck
# the bevel as (row end, half-width) out from the axis, on the half-stud lattice: the seat offset 0.5 inward,
# |Y| < 2.5 spans |X| < 3.5, |Y| 2.5-3.5 spans 2.5 (its corner notched by one stud, like the seat's)
SQ7 = ((2.5, 3.5), (3.5, 2.5))

# heights (studs)
FOOT = 2.0           # the foot: ground row z 0-1, top row z 1-2
WAIST = (2.0, 5.0)   # the pinch, recessed on its axis faces
NECK = (5.0, 5.5)    # the pinch under the seat, in its shadow
BEVEL = (5.5, 6.0)   # the bullnose underside
BAND = (6.0, 7.0)    # the seat band, mid
TOP = (7.0, 8.0)     # the seat's top row and top, lit
RECESS = (1.0, 0.5)  # each recess: half-width across the face, depth into the waist


def disc(hw, X, Y):
    """a round on the whole-stud lattice: row j = floor(|Y|) spans |X| < hw[j]"""
    j = np.floor(np.abs(Y)).astype(int)
    lim = np.zeros_like(X)
    for i, h in enumerate(hw):
        lim = np.where(j == i, h, lim)
    return np.abs(X) < lim


def bevel(X, Y):
    """the 7-stud rounded square on the half-stud lattice: contains the waist, inside the seat, symmetric in X and Y"""
    ay = np.abs(Y)
    lim = np.zeros_like(X)
    for y1, h in reversed(SQ7):
        lim = np.where(ay < y1, h, lim)
    return np.abs(X) < lim


def shape(g, lit, mid, shade):
    """the stool in three tones: lit (seat top), mid (seat band, waist, foot top row), shade (undersides, recesses,
    ground row)"""
    X, Y, Z = g.X, g.Y, g.Z
    ax, ay = np.abs(X), np.abs(Y)

    def zb(z0, z1):
        return (Z > z0) & (Z < z1)

    def axial(half, r0, r1):
        """the four strips (|across| < half) between r0 and r1 out from the axis, on the +-Y and +-X faces"""
        return ((ax < half) & (ay > r0) & (ay < r1)) | ((ay < half) & (ax > r0) & (ax < r1))

    sq6, sq8 = disc(SQ6, X, Y), disc(SQ8, X, Y)
    half, depth = RECESS
    face = 3.0           # the waist's axis faces stand 3 studs out

    # foot and waist: the 8-stud square 2 rows tall, ground row in shade, under the 6-stud column
    g.paint(sq8 & zb(0, FOOT), mid)
    g.paint(sq8 & zb(0, 1), shade)
    g.paint(sq6 & zb(FOOT, NECK[0]), mid)

    # recesses, 2 wide and 0.5 deep, the full waist height: backs in shade, and the foot top under each in shade
    g.clear(axial(half, face - depth, 9) & zb(*WAIST))
    g.paint(axial(half, face - depth - 0.5, face - depth) & zb(*WAIST), shade)
    g.paint(axial(half, face - depth, face) & zb(FOOT - 0.5, FOOT), shade)

    # the pinch in the seat's shadow, then the bullnose: dark bevel, mid band, lit top row and flat top
    g.paint(sq6 & zb(*NECK), shade)
    g.paint(bevel(X, Y) & zb(*BEVEL), shade)
    g.paint(sq8 & zb(*BAND), mid)
    g.paint(sq8 & zb(*TOP), lit)


def build(g):
    shape(g, **TONES)
