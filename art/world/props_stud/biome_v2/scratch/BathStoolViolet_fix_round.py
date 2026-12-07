"""BathStoolViolet (biome 5, Sudsy Springs), fix pass 2, angle "round enough": the giant's violet bath stool, the same
hourglass as props_b05/BathStoolViolet.py (seat, pinched waist, flared foot; lit-over-mid-over-dark bullnose), with
the seat redrawn as a true circle on the half-stud lattice.

The fault fixed: the d8 seat on whole-stud rows [4,4,3,2] has 4-stud flats and 1-stud corner steps, so from above it
read as a plus / cross and in the drop view as a blocky stepped octagon. A d8 is too small for 1-stud steps to round.

RULE-7 EXCEPTION, FOR REVIEW: rule 7 asks for whole-stud half-widths per row (d8 [4,4,3,2]). Here every outline
(seat, bevel, waist and neck, foot) steps by half studs. Rule 5 allows half-stud trims and lips, and rule 6 still holds: the
studs stay on whole-stud squares (voxkit draws a face smooth unless it is whole studs both ways), and the half-stud
fringe is 10% of the top area (check_prop, at most 15%). The fringe budget decides the outlines: every up-facing step
with a half-stud outline is smooth for size, so only ~11 square studs of fringe fit. The seat's lip takes 7 (the main
read from every view). The foot is the round waist grown by exactly 1 stud, so the ledge between them is a 1-stud
ring that tiles with whole studs all the way round and costs nothing; a true-circle foot over any round waist leaves
half-stud slivers on that ledge (18-25% in all), so the foot is a little squarer than the seat at 45 degrees.

Form, 8 x 8 x 8 studs (the rows' box), bottom to top, z in studs; every slice is solid, 4-fold symmetric and
monotonic out from the waist (8 / 6 / 7 / 8). Outlines are half-widths per half-stud row out from the axis:
  foot    z 0-2, FOOT8 [4,4,3.5,3.5,3,3,2,1]: CIRCLE6 plus 1 stud, a d8 round with a studded 1-stud ledge ring round
          the waist; flat and whole on the deck, no toes or notches. Ground row (z 0-1) in shade (rule 9), top row
          (z 1-2) and its ledge in lit: the seat's light-over-dark mirrored, so the flare reads. With the top row in
          mid (render round 2, out/b05fix/stool_round/r2) waist and foot ran together into one mid mass in the drop
          view and the pinch, the signature, showed only as two 1-stud notches in the side outline. For review: mid
          here is the calmer choice (one word), lit the clearer hourglass at 100 studs.
  waist   z 2-5, CIRCLE6 [3,3,2.5,2.5,2,1] (r 3) in mid: the pinch, round like the seat (the whole-stud d6 [3,3,2]
          has 4-stud flats and read as a square post under a round seat). No recesses any more: on a round stool
          they read as a dark door in the front face at the drop view, and their 0.5-wide floors are smooth top area
          the round seat needs. Calm, one solid column (rule 19: round, 6 across).
  neck    z 5-5.5, CIRCLE6 in shade, and
  bevel   z 5.5-6, CIRCLE7 (r 3.5 on the half-stud lattice) in shade: one 1-stud dark band, the seat's shadow and
          the bullnose underside (ledges face down, so they cost no top area).
  seat    z 6-8, CIRCLE8 [4,4,4,3.5,3.5,3,2.5,1.5] (r 4, every cell centre inside): a mid band (z 6-7) under a lit
          top row (z 7-8), flat, studs over its whole-stud inside; the 0.5-stud fringe round its edge is the lip. Side
          faces 3 studs wide on the axes and 1 stud wide on the 1.5-2.5 runs carry studs; the half-stud risers between
          them are smooth trims.

Colours: one material, pop, three tones (rule 8), 3 tone meshes (cap 4). popLit and popShade are the biome's shared pop
ramp, the same keys and values as props_b05/TowelStack.py and props_b05/BathStoolViolet.py (the kit has one palette).
  popLit   (181, 111, 220)  the seat's top row and top, the foot's top row and ledge
  pop      (143, 69, 216)   base key: the seat band, the waist
  popShade (101, 56, 184)   the neck, the bevel, the foot's ground row

No story detail and no loose ground bits: a small, much-repeated hard prop (10 of 22 placed with BathStool), kept calm.
BathStool (paleLilac) is the same model: props_b05/BathStool.py calls shape() with its own three tones.

Axes: voxkit/Blender, X right, Y back (+Y = the pit side, where the camera is), Z up; origin = middle of the footprint
on the ground.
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

# half-widths (studs) per half-stud row out from the axis: row j spans |Y| in [j/2, j/2 + 0.5). Each table is its
# own transpose (self-conjugate), so the outline is the same along X and Y and across the diagonals.
CIRCLE8 = (4, 4, 4, 3.5, 3.5, 3, 2.5, 1.5)        # seat: r 4, every half-cell centre inside x^2 + y^2 < 16
CIRCLE7 = (3.5, 3.5, 3.5, 3, 2.5, 2, 1.5)          # bevel: r 3.5, the same test; between CIRCLE6 and CIRCLE8
CIRCLE6 = (3, 3, 2.5, 2.5, 2, 1)                  # waist and neck: r 3, the same test
FOOT8 = (4, 4, 3.5, 3.5, 3, 3, 2, 1)              # foot: CIRCLE6 grown by 1 stud (2 half-cells) on every row

# heights (studs)
FOOT = 2.0           # the foot: ground row z 0-1 (shade), top row z 1-2 (mid)
NECK = (5.0, 5.5)    # the pinch under the seat, in its shadow
BEVEL = (5.5, 6.0)   # the bullnose underside
BAND = (6.0, 7.0)    # the seat band, mid
TOP = (7.0, 8.0)     # the seat's top row and top, lit


def _conjugate(hw):
    units = [int(round(2 * h)) for h in hw]
    return tuple(sum(1 for u in units if u >= k) / 2 for k in range(1, len(units) + 1))


for _t in (CIRCLE8, CIRCLE7, CIRCLE6, FOOT8):
    assert tuple(float(h) for h in _t) == _conjugate(_t), f'outline {_t} is not the same along X and Y'


def disc(hw, X, Y):
    """a round on the half-stud lattice: half-row j = floor(2|Y|) spans |X| < hw[j]"""
    j = np.floor(2 * np.abs(Y)).astype(int)
    lim = np.zeros_like(X)
    for i, h in enumerate(hw):
        lim = np.where(j == i, h, lim)
    return np.abs(X) < lim


def shape(g, lit, mid, shade):
    """the stool in three tones: lit (seat top row, foot top row), mid (seat band, waist), shade (neck, bevel,
    ground row)"""
    X, Y, Z = g.X, g.Y, g.Z

    def zb(z0, z1):
        return (Z > z0) & (Z < z1)

    d6 = disc(CIRCLE6, X, Y)
    g.paint(disc(FOOT8, X, Y) & zb(0, FOOT), lit)
    g.paint(disc(FOOT8, X, Y) & zb(0, 1), shade)
    g.paint(d6 & zb(FOOT, NECK[0]), mid)
    g.paint(d6 & zb(*NECK), shade)
    g.paint(disc(CIRCLE7, X, Y) & zb(*BEVEL), shade)
    g.paint(disc(CIRCLE8, X, Y) & zb(*BAND), mid)
    g.paint(disc(CIRCLE8, X, Y) & zb(*TOP), lit)


def build(g):
    shape(g, **TONES)
