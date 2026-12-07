"""BathStoolViolet (biome 5, Sudsy Springs): the giant's violet bath stool. Built from the blind panel's winner
(scratch/BathStoolViolet_material.py), then fix pass 1: the panel kept its value structure, anchor colour and
bullnose seat but read the foot as rubble, the seat as a tray and the side as a rook. Now one clean hourglass.

Form, 8 x 8 x 8 studs (the rows' box), bottom to top, z in studs. Every horizontal slice is one solid round on the
whole-stud lattice (rule 7), and every profile is monotonic: 8 / 6 / 7 / 8, out from the waist both ways.
  foot      z 0-2, a d8 ring [4,4,3,2], whole and flat on the deck: no notches, toes or lobes, one continuous bottom
            edge from every yaw. Ground row (z 0-1) in shade (rule 9), top row (z 1-2) in the body's mid tone, so the
            ring reads as the body widening onto the deck, not a plinth. It steps straight to the d6 waist in one
            whole-stud ledge: a half-stud d7 row between them (the panel's d6 / d7 / d8 flare) turns that ledge into
            two half-stud strips, 32% of the top area smooth for size by check_prop (rule 6 allows 15%).
  waist     z 2-5, a d6 [3,3,2]: the pinch, 3 studs of it between the foot and the seat's shadow.
  recesses  four, one on each axis face, plain rectangles: 2 wide, 0.5 deep, the full waist height (z 2-5), backs
            and floors in shade. The d6's 4-stud axis face keeps a 1-stud jamb each side, so the corners read as
            four legs and each recess runs up into the dark band under the seat. Faced square to the view they do not
            change the side silhouette; 0.5 deep, the d6 stays solid (rule 19).
  neck      z 5-5.5, the d6 in shade, and
  bevel     z 5.5-6, a d7 between the d6 and the d8 (straight runs 3.5, corners stepped by half studs), in shade:
            together one 1-stud dark band, the seat's shadow and the bullnose's underside (half-stud trims, their
            ledges face down).
  seat      z 6-8, d8, solid and flat: a mid band under a lit top row, studs over the whole top; the
            light-over-mid-over-dark reads as a bullnose. No dish, rim, slot or lid.

Colours: one material, pop, in three tones from one integer-RGB ramp (rule 8), 3 tone meshes (cap 4). popLit and
popShade are the biome's shared pop ramp: the same keys and values as props_b05/TowelStack.py, because the kit has one
palette (b05.from_modules refuses a key with two values) and rule 8 wants one table per material. If that ramp
changes, change it here too.
  popLit   (181, 111, 220)  L 0.661, hue +9 (toward warm), 0.115 Oklab from biome 10's accent: the seat top, top row
  pop      (143, 69, 216)   L 0.558, base key: the seat band, the waist and legs, the foot's top row
  popShade (101, 56, 184)   L 0.470, hue -9 (toward violet), nearest accent 0.18: the neck, the bevel, the recess
                            backs and floors, the ground row.
Drop view (ray-marched, orthographic): popLit 47%, pop 37%, popShade 16% (before fix pass 1: 47 / 34 / 19). Every
tone is 0.15+ Oklab L from the deck, so the anchor runs the whole drop-view silhouette edge (rule 11).

Cut rule (rule 19): no hole, slot or lid; every slice at least a d6 notched 0.5 on its axis faces. No story detail and
no loose ground bits: a small, much-repeated hard prop (10 of 22 placed with BathStool), kept calm.

BathStool (paleLilac) is the same model: props_b05/BathStool.py calls shape() below with its own three tones.

Axes: voxkit/Blender, X right, Y back (+Y = the pit side, where the camera is), Z up; origin = middle of the
footprint on the ground. The prop is 4-fold symmetric, so it reads the same from any 90-degree group yaw.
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

# whole-stud half-widths per 1-stud row out from the axis (research rule 7)
D8 = (4, 4, 3, 2)
D6 = (3, 3, 2)
# the bevel's d7 as (row end, half-width) out from the axis: |Y| < 2 spans |X| < 3.5, |Y| 2-2.5 spans 3, and so on;
# between the d6 and the d8 on the half-stud lattice, its corners stepped by half studs
D7 = ((2.0, 3.5), (2.5, 3.0), (3.0, 2.5), (3.5, 2.0))

# heights (studs)
FOOT = 2.0           # the foot ring: ground row z 0-1, top row z 1-2
WAIST = (2.0, 5.0)   # the d6 pinch, recessed on its axis faces
NECK = (5.0, 5.5)    # the pinch under the seat, in its shadow
BEVEL = (5.5, 6.0)   # the bullnose underside: the d7
BAND = (6.0, 7.0)    # the seat band, mid
TOP = (7.0, 8.0)     # the seat's top row and top, lit
RECESS = (1.0, 0.5)  # each recess: half-width across the face, depth into the d6


def disc(hw, X, Y):
    """a round on the whole-stud lattice: row j = floor(|Y|) spans |X| < hw[j]"""
    j = np.floor(np.abs(Y)).astype(int)
    lim = np.zeros_like(X)
    for i, h in enumerate(hw):
        lim = np.where(j == i, h, lim)
    return np.abs(X) < lim


def disc7(X, Y):
    """the d7 on the half-stud lattice: contains the d6, inside the d8, symmetric in X and Y"""
    ay = np.abs(Y)
    lim = np.zeros_like(X)
    for y1, h in reversed(D7):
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

    d6, d8 = disc(D6, X, Y), disc(D8, X, Y)
    half, depth = RECESS
    face = 2.0 + 1.0     # the d6's axis faces stand 3 studs out (its |across| < 2 row)

    # foot ring and waist: a whole d8 ring 2 rows tall, ground row in shade, under the d6 column
    g.paint(d8 & zb(0, FOOT), mid)
    g.paint(d8 & zb(0, 1), shade)
    g.paint(d6 & zb(FOOT, NECK[0]), mid)

    # recesses, 2 wide and 0.5 deep, the full waist height: backs in shade, and the foot top under each in shade
    g.clear(axial(half, face - depth, 9) & zb(*WAIST))
    g.paint(axial(half, face - depth - 0.5, face - depth) & zb(*WAIST), shade)
    g.paint(axial(half, face - depth, face) & zb(FOOT - 0.5, FOOT), shade)

    # the pinch in the seat's shadow, then the bullnose: dark bevel, mid band, lit top row and flat top
    g.paint(d6 & zb(*NECK), shade)
    g.paint(disc7(X, Y) & zb(*BEVEL), shade)
    g.paint(d8 & zb(*BAND), mid)
    g.paint(d8 & zb(*TOP), lit)


def build(g):
    shape(g, **TONES)
