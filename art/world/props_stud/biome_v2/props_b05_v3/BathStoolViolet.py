"""BathStoolViolet (biome 5, Sudsy Springs): the giant's violet bath stool. Kit prop, fix round 2026-12-05 (Max: "Fix
sample first"). The previous kit version (whole-stud d8 seat [4,4,3,2], read as a plus from above, and studded dark
recesses that read as a window) is kept in props_b05_v2/. History: scratch/BathStoolViolet_fix_round.py and _fix_free.py
tied blind panel 1; scratch/BathStoolViolet_final_a.py won panel 2 (3 of 3); this polish (scratch/
BathStoolViolet_polish.py) won panel 3 (3 of 3; the previous kit version last with every judge) and a feet A/B against
whole-stud d8-quarter feet (2 of 3; those also failed rule 6 at 16%).
RULE-7 EXCEPTION FOR REVIEW: the seat, waist and neck are drawn on the half-stud lattice (true circles), not rule 7's
whole-stud rows; rule 5 allows half-stud trims and lips, and rule 6 still passes (14%).

Polish of final candidate A
(BathStoolViolet_final_a.py, which won the judge2 panel 3 of 3). Kept from A: the round half-stud d8 seat with its
studded top, the calm smooth d6 waist, four feet with leg gaps on the four axis faces, one material in three tones,
4-fold symmetry, no story detail and no loose bits.

Panel notes this answers (judge2, all three judges): "the feet are lumpy stepped clusters (the FOOT8 staircase) that
read as paws, molars or rubble in the 3/4, grey and drop views"; "rebuild each foot as one clean pad, studs on its top
face only"; "make the leg gap taller and cleaner so the feet do not merge into one blob at far165". Secondary: "the
seat is thick and top-heavy (mushroom / pedestal)"; "the body violet is close to the shadow tone, so seat vs body
contrast is weak at range".
  - Feet: each foot is one pad, 2 studs tall: a 3 x 3 stud block (1 < |x|, |y| < 4) with its outer 1 x 1 corner cut
    off, so its outline is a quarter-round with one clean step. The pad's sides are smooth (no side studs); only its
    top half-row carries studs, so the studs sit on the top face alone. Its ground row is a 0.5 popShade band (rule 9:
    0.5 on smooth parts). The old feet were the FOOT8 ring split by the channels: half-stud stairs, two tone rows and
    studs on every riser. Render round 4 tried a plain 3 x 3 block (no step): cleanest in the drop view, but the stool's
    base turned into a square box at far165 and the corner of the pad nearest the camera stuck out about 1.4 studs past
    the seat's rim in the 3/4 view (0.8 with the step), so the step stays.
  - Leg gap: under the waist the cross between the pads (|x| < 1 or |y| < 1) is open from the deck to z 1.5, so each
    axis face has a gap 2 studs wide that shows the deck through it. Above z 1.5 it carries on as the old 2-wide
    smooth channel in the waist (back 2 studs from the axis), up to the seat. In the drop view the gap is a deck-coloured
    notch between the two front feet; at 100 and 165 studs it still splits them (in A the gap was violet, the same as
    the feet, and the feet merged).
  - Seat: thinner and lighter. The top row (z 7-8, d8, studded) and a half-stud bullnose under it (z 6.5-7, d7) are
    both popLit, so the whole seat edge is the one light mass. A had a 2-stud seat (popLit top over a pop band) on a
    1-stud shade neck: 3 studs of seat-ish mass, and its pop band merged with the pop body. Now the seat edge is 1.5
    studs and a 0.5 popShade neck (the waist's top half-row) sits under it as its shadow, so lit seat / dark line /
    mid body read as three steps at range. Render round 2 tried the bullnose in popShade (a 1-stud seat): the seat read
    as a thin table top at the near-level stop, so the bullnose is lit.

Form, 8 x 8 x 8 studs (the rows' box), bottom to top, z in studs; 4-fold symmetric (same from any 90-degree yaw):
  feet   z 0-2      four pads (above); popShade z 0-0.5, pop z 0.5-2; studs on the exposed top only.
  gap    z 0-1.5    the open cross between the pads, 2 wide, under the waist.
  waist  z 1.5-6    CIRCLE6 (r 3), pop, smooth; it stands on the inner corners of the four pads. Four channels on the
                    +-X and +-Y faces, 2 wide (|across| < 1), back 2 studs from the axis (0.5-1 deep), z 1.5-6.5.
  neck   z 6-6.5    the same outline in popShade: the shadow under the seat.
  seat   z 6.5-8    bullnose CIRCLE7 (z 6.5-7) under the top row CIRCLE8 (z 7-8, 45 whole studs on top), popLit.
Rule 19 (cut rule): from z 1.6 to 2 the slice is the four pads joined by the waist (one piece, 8 across); from 2 to
6.5 it is the d6 with four shallow flats (a solid 4 x 4 core, 5 across the box, 6.4 corner to corner; the same slice
as A, FOR REVIEW: read as "round"); above that the d7 and d8. No hole, slot or thin leg above z 1.5: the only opening is
the gap under the waist, whose top is at z 1.5, below the 1.6 the rule starts at.
Rule 6: smooth top share 14% (the seat rim's half-stud slivers, 7 square studs, as in A, and a half-stud sliver beside
the waist on each pad, 4 in all). 562 triangles (budget 900).

Colours: one material, pop, three tones (rule 8), 3 tone meshes (cap 4). popLit and popShade are the kit's shared pop
ramp (same keys and values as props_b05/TowelStack.py and props_b05/BathStoolViolet.py).
  popLit   (181, 111, 220)  the seat: top row and bullnose
  pop      (143, 69, 216)   the waist and its channels, the pads
  popShade (101, 56, 184)   the neck under the seat, the pads' ground row

shape(g, lit, mid, shade) keeps the props_b05 contract: props_b05/BathStool.py calls it with paleLilac / lilacMid /
lilacShade (rule 9: for the pale twin the lit tone is paleLilac itself, here the whole seat).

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

# outlines: half-widths (studs) per half-stud row out from the axis; each is its own transpose (same along X and Y)
CIRCLE8 = (4, 4, 4, 3.5, 3.5, 3, 2.5, 1.5)     # seat top row: r 4
CIRCLE7 = (3.5, 3.5, 3.5, 3, 2.5, 2, 1.5)       # seat bullnose: r 3.5
CIRCLE6 = (3, 3, 2.5, 2.5, 2, 1)               # waist and neck: r 3

# heights (studs)
PAD = (0.0, 2.0)         # the four feet
PAD_GROUND = (0.0, 0.5)  # their ground row, shade (0.5: the pads' sides are smooth)
PAD_TOP = (1.5, 2.0)     # their top half-row: the only studded cells of a foot (side faces 0.5 tall draw smooth)
WAIST = (1.5, 6.0)       # the waist, mid; its bottom is the top of the leg gap (below the cut rule's 1.6)
NECK = (6.0, 6.5)        # the waist's top half-row under the seat, shade
LIP = (6.5, 7.0)         # the seat's bullnose, lit
TOP = (7.0, 8.0)         # the seat's top row, lit
# each foot: the block 1 < |x|, |y| < 4 minus its outer corner |x|, |y| > 3 (a quarter-round with one clean step);
# the cross |x| < 1 or |y| < 1 between the feet is the leg gap
FOOT_IN, FOOT_OUT, FOOT_STEP = 1.0, 4.0, 3.0
CHANNEL = (1.0, 2.0)     # each leg channel up the waist: half-width across the face, back (distance from the axis)


def _conjugate(hw):
    units = [int(round(2 * h)) for h in hw]
    return tuple(sum(1 for u in units if u >= k) / 2 for k in range(1, len(units) + 1))


for _t in (CIRCLE8, CIRCLE7, CIRCLE6):
    assert tuple(float(h) for h in _t) == _conjugate(_t), f'outline {_t} is not the same along X and Y'


def disc(hw, X, Y):
    """a round on the half-stud lattice: half-row j = floor(2|Y|) spans |X| < hw[j]"""
    j = np.floor(2 * np.abs(Y)).astype(int)
    lim = np.zeros_like(X)
    for i, h in enumerate(hw):
        lim = np.where(j == i, h, lim)
    return np.abs(X) < lim


def shape(g, lit, mid, shade):
    """the stool in three tones: lit (the seat: top row and bullnose), mid (waist, feet), shade (neck under the seat,
    the feet's ground row)"""
    X, Y, Z = g.X, g.Y, g.Z
    ax, ay = np.abs(X), np.abs(Y)

    def zb(z0, z1):
        return (Z > z0) & (Z < z1)

    # the four feet: smooth pads, studs only on the top half-row, a half-stud shade ground row
    foot = (ax > FOOT_IN) & (ax < FOOT_OUT) & (ay > FOOT_IN) & (ay < FOOT_OUT) & ~((ax > FOOT_STEP) & (ay > FOOT_STEP))
    g.paint(foot & zb(*PAD), mid, stud=False)
    g.paint(foot & zb(*PAD_TOP), mid)
    g.paint(foot & zb(*PAD_GROUND), shade, stud=False)
    # the waist (with its four channels) from the top of the leg gap to the seat, its top half-row the shade neck
    half, back = CHANNEL
    strip = ((ax < half) & (ay > back)) | ((ay < half) & (ax > back))
    body = disc(CIRCLE6, X, Y) & ~strip
    g.paint(body & zb(*WAIST), mid, stud=False)
    g.paint(body & zb(*NECK), shade, stud=False)
    # the seat: a lit bullnose under the lit, studded top row
    g.paint(disc(CIRCLE7, X, Y) & zb(*LIP), lit, stud=False)
    g.paint(disc(CIRCLE8, X, Y) & zb(*TOP), lit)


def build(g):
    shape(g, **TONES)
