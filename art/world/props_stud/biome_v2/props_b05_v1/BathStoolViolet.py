"""BathStoolViolet (biome 5, Sudsy Springs): the giant's violet bath stool. Final version, built from the blind
panel's winner (scratch/BathStoolViolet_material.py) with the runners-up's best ideas and the judges' critiques.

Form, 8 x 8 x 8 studs (the rows' box), bottom to top, z in studs:
  foot      z 0-2, a d8 ring [4,4,3,2]: the flare, 2 rows tall so it reads as the legs widening onto the deck, not a
            plinth. Ground row (z 0-1) in shade (rule 9), flare row (z 1-2) in the legs' mid tone.
  pedestal  z 0-5.5, a d6 [3,3,2]: the pinch. In the silhouette the stool is one clean 8 / 6 / 8 spool (the
            silhouette runner-up's strength) without its over-pinched d5 waist. The legs show 3 studs (z 2-5) between
            the foot and the seat's shadow, 1 more than the winner's.
  arches    four, one on each axis face, 2 wide: 0.5 deep in the d6 above the foot (z 2-5) and a 0.5 notch in the foot
            ring below (z 0-2), so each dark arch runs from the seat's shadow to the deck and the legs stand on their
            own flared feet from every 90-degree yaw. The ring stays whole behind the notches: no 1-stud toes, no loose
            nubs, one continuous bottom edge (the judges' "jagged foot" and "stubby toes"). The arch narrows to 1 wide
            for its top stud (z 4-5): half-stud shoulders, a bracket under the seat, so it reads as an arch between
            legs rather than a gap between posts.
  neck      z 5-5.5, the d6 in shade, and
  bevel     z 5.5-6, the d8 inset half a stud and joined to the d6, in shade: together one 1-stud dark band, the seat's
            shadow and the bullnose's underside (half-stud trims, hidden top-down).
  seat      z 6-8, d8: a mid band under a lit top row; the light-over-mid-over-dark reads as a bullnose.
  dish      a d6 sunk 0.5 into the lit top, leaving a 1-stud lit rim.

Colours: one material, pop, in three tones from one integer-RGB ramp (rule 8), 3 tone meshes (cap 4). popLit and
popShade are the biome's shared pop ramp: the same keys and values as props_b05/TowelStack.py, because the kit has one
palette (b05.from_modules refuses a key with two values) and rule 8 wants one table per material. If that ramp
changes, change it here too.
  popLit   (181, 111, 220)  L 0.661, hue +9 (toward warm), 0.115 Oklab from biome 10's accent: the seat top, top row
  pop      (143, 69, 216)   L 0.558, base key: the seat band, the legs, the foot's flare row
  popShade (101, 56, 184)   L 0.470, hue -9 (toward violet), nearest accent 0.18: the neck, the bevel, the arch backs
                            and floors, the ground row. Lighter than the winner's (90, 48, 170) and on less of the
                            drop view, so the lower half is less heavy at 100 studs (a judges' note).
Drop view (ray-marched, orthographic): popLit 47%, pop 34%, popShade 19% (the winner: 51 / 23 / 26). Every tone is
0.15+ Oklab L from the deck, so the anchor runs the whole drop-view silhouette edge (rule 11).

Cut rule (rule 19): no hole, slot or lid. Every horizontal slice is one solid round, at least a d6 notched 0.5 on its
axis faces. No story detail and no loose ground bits: a small, much-repeated hard prop (10 of 22 placed with
BathStool), and the panel read the story variant's lather and deck chips as smudges and broken pieces.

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

# heights (studs)
FOOT = 2.0           # the foot ring: ground row z 0-1, flare row z 1-2
ARCH_TOP = 5.0       # the arches run from the deck up to the neck
BRACKET = 1.0        # the arch's top stud is 1 wide (half-stud shoulders each side)
NECK = (5.0, 5.5)    # the pinch under the seat, in its shadow
BEVEL = (5.5, 6.0)   # the bullnose underside: the d8 inset half a stud
BAND = (6.0, 7.0)    # the seat band, mid
TOP = (7.0, 8.0)     # the seat's top row and top, lit
DISH = 0.5           # dish depth
NOTCH = 0.5          # the arch's depth, in the d6 and in the foot ring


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


def shape(g, lit, mid, shade):
    """the stool in three tones: lit (seat top), mid (seat band, legs, flare), shade (undersides, arches, ground row)"""
    X, Y, Z = g.X, g.Y, g.Z
    ax, ay = np.abs(X), np.abs(Y)

    def zb(z0, z1):
        return (Z > z0) & (Z < z1)

    def axial(half, r0, r1):
        """the four arch strips (|across| < half) between r0 and r1 out from the axis, on the +-Y and +-X faces"""
        return ((ax < half) & (ay > r0) & (ay < r1)) | ((ay < half) & (ax > r0) & (ax < r1))

    d6, d8 = disc(D6, X, Y), disc(D8, X, Y)

    # pedestal and foot: the d6 column to the seat on a 2-row d8 ring, ground row in shade
    g.paint(d6 & zb(0, BEVEL[0]), mid)
    g.paint(d8 & zb(0, FOOT), mid)
    g.paint(d8 & zb(0, 1), shade)

    # arches, 2 wide and 0.5 deep, backs in shade: in the d6 above the foot ...
    g.clear(axial(1, 3 - NOTCH, 9) & zb(FOOT, ARCH_TOP))
    g.paint(axial(1, 2.5 - NOTCH, 3 - NOTCH) & zb(FOOT, ARCH_TOP) & (g.key > 0), shade)
    # ... with half-stud shoulders under the neck (the arch's top stud is 1 wide) ...
    g.paint(axial(1, 3 - NOTCH, 3) & ~axial(BRACKET / 2, 0, 9) & zb(ARCH_TOP - 1, ARCH_TOP), mid)
    # ... and as a notch in the foot ring, which stays whole behind it; the foot top inside the arch is its floor
    g.clear(axial(1, 4 - NOTCH, 9) & zb(0, FOOT))
    g.paint(axial(1, 3.5 - NOTCH, 4 - NOTCH) & zb(0, FOOT) & (g.key > 0), shade)
    g.paint(axial(1, 3 - NOTCH, 4 - NOTCH) & zb(FOOT - 0.5, FOOT) & (g.key > 0), shade)

    # the pinch in the seat's shadow, then the bullnose: dark bevel, mid band, lit top row and top
    g.paint(d6 & zb(*NECK), shade)
    g.paint((disc7(X, Y) | d6) & zb(*BEVEL), shade)
    g.paint(d8 & zb(*BAND), mid)
    g.paint(d8 & zb(*TOP), lit)
    # the dish: a d6 sunk half a stud into the lit top, leaving a 1-stud lit rim
    g.clear(d6 & zb(TOP[1] - DISH, TOP[1]))


def build(g):
    shape(g, **TONES)
