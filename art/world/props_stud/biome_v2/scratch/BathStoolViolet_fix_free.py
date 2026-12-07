"""BathStoolViolet (biome 5, Sudsy Springs): the giant's violet bath stool. Fix pass 2 (wildcard: silhouette and value
first), from props_b05/BathStoolViolet.py. Kept: the hourglass (seat, pinched d6 waist, flared foot), the
lit-over-mid-over-dark bullnose, one material in three tones, 4-fold symmetry, no story detail, no loose bits.

The fault it fixes: the d8 seat drawn with whole-stud rows [4,4,3,2] read as a PLUS from above and as a blocky stepped
octagon at the drop view. At 8 studs a 1-stud corner step is an eighth of the width, so two of them per corner read as
notches, not as a curve.

Form, 8 x 8 x 8 studs (the rows' box), bottom to top, z in studs:
  seat      z 6-8, a radius-4 circle on the half-stud lattice: half-widths per half-stud row out from the axis
            (4, 4, 4, 3.5, 3.5, 3, 2.5, 1.5), symmetric in X and Y. Its corner steps are half studs, so from above and
            at 100 studs it reads as a disc. The top carries 45 whole studs; the half-stud fringe at the rim is
            drawn smooth (about 7 of 52 square studs, inside rule 6's 15% with the rest of the prop). Lit top row
            (z 7-8, top face and the side), mid band (z 6-7): the bullnose the judges liked.
  bevel     z 5.5-6, the d7 between the waist and the seat, in shade: the bullnose's underside (a half-stud trim).
  shadow    z 4-5.5, the d6 in shade: the waist's top row plus the neck. With the bevel, a 2-stud dark band under the
            seat (was 1), so the seat floats over its own shadow and the legs start below it: the deeper overhang
            shadow that separates seat from base at the drop view and at 100 studs.
  waist     z 2-4, the d6 [3,3,2] (whole studs, studded sides) in mid: the pinch.
  recesses  four, one on each axis face, 3 wide and 1 deep, the full waist height (z 2-5), backs and floors in shade.
            They run up into the dark band, so each face reads as two legs under a dark lintel (a stool, not a
            column). 1 deep, not 0.5: the floors and side walls are whole studs (studded, not smooth slivers) and the
            shadow reads at distance. Every slice keeps a solid 4 x 4 core and spans 6 studs (rule 19).
  foot      z 0-2, a 45-degree chamfered octagon on the half-stud lattice (4, 4, 4, 4, 3.5, 3, 2.5, 2), whole and
            flat on the deck, one continuous bottom edge from every yaw. Smoother than the old [4,4,3,2] foot at the
            drop view, and its ledge round the d6 waist is almost all whole studs (a radius-4 circle here would leave
            the ledge half smooth and fail rule 6). Ground row (z 0-1) in shade (rule 9), top row in mid.

Colours: one material, pop, in three tones from one integer-RGB ramp (rule 8), 3 tone meshes (cap 4). popLit and
popShade are the biome's shared pop ramp: the same keys and values as props_b05/TowelStack.py and the current
props_b05/BathStoolViolet.py (the kit has one palette). If that ramp changes, change it here too.
  popLit   (181, 111, 220)  the seat's top face and top row
  pop      (143, 69, 216)   the seat band, the legs (waist z 2-4), the foot's top row
  popShade (101, 56, 184)   the bevel, the 2-stud shadow band, the recess backs and floors, the ground row

BathStool (paleLilac) is the same model: props_b05/BathStool.py calls shape() with its own three tones.

Axes: voxkit/Blender, X right, Y back (+Y = the pit side, where the camera is), Z up; origin = middle of the footprint
on the ground. 4-fold symmetric, so it reads the same from any 90-degree group yaw.
"""
import numpy as np

NAME = 'BathStoolViolet'
BOUNDS = ((-5, 5), (-5, 5), (0, 9))
SETUP = dict(collide=[], shadow=True, budget=900, meshes=4)
COLOURS = {
    'popLit': (181, 111, 220, 'plastic'),     # pop's lit step: L +0.10, hue +9 (toward warm); shared with TowelStack
    'popShade': (101, 56, 184, 'plastic'),    # pop's shadow step: L -0.09, hue -9 (toward violet); shared with TowelStack
}
TONES = dict(lit='popLit', mid='pop', shade='popShade')

# outlines as half-widths per row out from the axis
SEAT = (4, 4, 4, 3.5, 3.5, 3, 2.5, 1.5)     # half-stud rows: a radius-4 circle (X/Y symmetric)
FOOT = (4, 4, 4, 4, 3.5, 3, 2.5, 2)          # half-stud rows: an octagon chamfered at 45 degrees by half studs
D6 = (3, 3, 2)                               # whole-stud rows: the waist (research rule 7)
# the bevel's d7 as (row end, half-width) out from the axis, between the d6 and the seat on the half-stud lattice
D7 = ((2.0, 3.5), (2.5, 3.0), (3.0, 2.5), (3.5, 2.0))

# heights (studs)
GROUND = (0.0, 1.0)  # the foot's ground row, shade
FOOT_TOP = 2.0       # the foot's top row z 1-2, mid
LEGS = (2.0, 4.0)    # the waist below the shadow, mid
SHADOW = (4.0, 5.5)  # the waist's top row and the neck, shade
BEVEL = (5.5, 6.0)   # the bullnose underside: the d7, shade
BAND = (6.0, 7.0)    # the seat band, mid
TOP = (7.0, 8.0)     # the seat's top row and top, lit
RECESS = (1.5, 1.0, (2.0, 5.0))   # each recess: half-width across the face, depth into the d6, z span


def rows(hw, X, Y, step):
    """a round from half-widths per row: row j = floor(|Y| / step) spans |X| < hw[j] (step 1 = whole-stud rows,
    0.5 = half-stud rows)"""
    j = np.floor(np.abs(Y) / step + 1e-9).astype(int)
    lim = np.zeros_like(X)
    for i, h in enumerate(hw):
        lim = np.where(j == i, h, lim)
    return np.abs(X) < lim


def disc7(X, Y):
    """the d7 on the half-stud lattice: contains the d6, inside the seat, symmetric in X and Y"""
    ay = np.abs(Y)
    lim = np.zeros_like(X)
    for y1, h in reversed(D7):
        lim = np.where(ay < y1, h, lim)
    return np.abs(X) < lim


def shape(g, lit, mid, shade):
    """the stool in three tones: lit (seat top and top row), mid (seat band, legs, foot top row), shade (bevel,
    shadow band, recesses, ground row)"""
    X, Y, Z = g.X, g.Y, g.Z
    ax, ay = np.abs(X), np.abs(Y)

    def zb(z0, z1):
        return (Z > z0) & (Z < z1)

    def axial(half, r0, r1):
        """the four strips (|across| < half) between r0 and r1 out from the axis, on the +-Y and +-X faces"""
        return ((ax < half) & (ay > r0) & (ay < r1)) | ((ay < half) & (ax > r0) & (ax < r1))

    d6 = rows(D6, X, Y, 1.0)
    seat = rows(SEAT, X, Y, 0.5)
    foot = rows(FOOT, X, Y, 0.5)
    half, depth, (r_z0, r_z1) = RECESS
    face = 3.0           # the d6's axis faces stand 3 studs out (its |across| < 2 row)
    back = face - depth

    # foot: a whole chamfered octagon 2 rows tall, ground row in shade
    g.paint(foot & zb(GROUND[0], FOOT_TOP), mid)
    g.paint(foot & zb(*GROUND), shade)
    # waist: legs in mid, then the shadow band (waist top row and neck) in shade
    g.paint(d6 & zb(*LEGS), mid)
    g.paint(d6 & zb(*SHADOW), shade)
    # recesses, 3 wide and 1 deep, up into the shadow band: backs in shade, floors (the foot top under each) in shade
    g.clear(axial(half, back, 9) & zb(r_z0, r_z1))
    g.paint(axial(half, back - 0.5, back) & zb(r_z0, r_z1), shade)
    g.paint(axial(half, back, face) & zb(FOOT_TOP - 0.5, FOOT_TOP), shade)
    # the bullnose: dark bevel, mid band, lit top row and flat studded top
    g.paint(disc7(X, Y) & zb(*BEVEL), shade)
    g.paint(seat & zb(*BAND), mid)
    g.paint(seat & zb(*TOP), lit)


def build(g):
    shape(g, **TONES)
