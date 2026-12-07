"""BathStoolViolet (biome 5, Sudsy Springs): the giant's violet bath stool. Design round 2, direction A ("skirt"),
2026-12-05. Scratch candidate for props_b05/BathStoolViolet.py; views and sheets in out/b05r2/stool_a/.

What the round-1 reviewers said about the kit version (5 to 5.5 of 10, do not ship) and what this form does about it:
  - "creature: wide cap = head, narrow waist = torso, two front feet with a gap = legs with toes, back feet = arms".
    There is no waist and there are no feet any more: one body, 6 studs across from the seat down to the deck. The
    legs are the body's own four corners, flush with its faces, so nothing sticks out beside or below the body.
  - "mushroom / pedestal: a 4-5 waist under an 8 seat, the seat thin". The body is 6 across (1 stud of overhang a
    side, taken in two half-stud steps) and the seat is 2 studs of one light mass.
  - "the side studs on the seat rim read as teeth". Studs are on the seat's top face only: the studded cells are the
    top half-row, whose side faces (0.5 tall) draw smooth.
  - "hairline seams on the waist, two value steps". Each body face is one flat 5-wide plane (the only steps are the
    half-stud notches at the four corners), and the values run lit seat / shade collar / mid body / shade feet.

Form, 8 x 8 x 8 studs (the rows' box), bottom to top, z in studs; 4-fold symmetric (same from any 90-degree yaw):
  legs    z 0-1.5    the four corners of the body: posts 1.5 x 1.5 studs (1.5 < |x|, |y| < 3) less the body's
                     half-stud corner notch. Ground row z 0-0.5 shade (rule 9: 0.5 on smooth parts), the rest mid.
  gap     z 0-1.5    the cross between the posts (|x| < 1.5 or |y| < 1.5) is open: on every face a leg opening 3
                     studs wide that shows the deck. Its top is at 1.5, under the 1.6 where the cut rule starts.
  body    z 1.5-5.5  SQUARE6: a 6 x 6 square with a half-stud notch at each corner, mid, smooth sides. Over each
                     leg opening the opening carries on as a painted recess: 3 wide, 0.5 deep, z 1.5-2.5, its back
                     face shade (the dark soffit of the arch; a recess, not a hole).
  collar  z 5.5-6    LIP7 in shade: the painted shadow line under the seat.
  seat    z 6-8      the lip z 6-6.5 (LIP7) under the top z 6.5-8 (CIRCLE8, a true circle on the half-stud lattice,
                     45 whole studs on top), both lit: one light mass 2 studs thick.
Why the collar sits on the lip's outline and not on the body's: the drop camera looks 37.6 degrees down, so a
half-stud overhang hides the top 0.39 stud of whatever is under it. A collar on the body under the lip would show
0.1 stud; on the lip's own outline all 0.5 of it shows, and it is the body's top 0.4 that hides.
LIP7 is the d7 round made half a stud fuller on the diagonals than the true circle (3.5, 3.5, 3.5, 3, 2.5, 2, 1.5),
so that it covers the body's corners: under the true circle they would poke out as eight smooth shoulders (rule 6).

What was tried and dropped (sheets r1_variants.jpg .. r4_variants.jpg, r2_pale.jpg .. r4_pale.jpg in the out dir):
  - The leg arch as a closed painted recess (no opening), the brief's first choice, on a round, a squircle and this
    square body, with and without depth: popShade on pop is too close to carry at range, so at 100 and 165 studs the
    violet stool is a lidded bin or a cup, and the pale twin (where the shade is strong) is a little oven with a door.
    Open below 1.5 the mint deck shows between the legs and both read as a stool at once. So the base strip is four
    foot strips, not one continuous ring.
  - A round body (r 3 circle): the open legs become thin wedges (1 x 1) and a recess takes the widest part of each
    face away. A squircle (3, 3, 3, 3, 2.5, 2): quarter-round legs whose bottoms draw as stair-steps (toes) in the
    drop view. The square with one corner notch gives posts with flat bottoms.
  - Opening 1 stud high: calmer, but the notch is 2-3 pixels at 165 studs. No recess over the opening: the legs look
    cut out of a box. Recess 1 stud deep: no visible change. Recess with a rounded top or up to z 3: the overhang
    hides the rounding in the drop view, and a taller dark arch makes the pale twin's legs long.
  - A grip slot in the seat: not built. On an 8-wide seat a centred slot on the stud lattice is 2 x 2 or 4 x 2 (a
    hole or a mouth), and the reviewers asked to keep the full stud grid.

Rules. Rule 19 (cut rule): above z 1.6 every slice is one piece, 6 across or more (the body with four 0.5 recesses,
then the d7 and the d8); the only opening is the gap, top at z 1.5. Rule 5: legs 1.5, gap 3, seat 2; half-stud only
for the collar, the foot strips, the recess depth and the corner notches. Rule 6: smooth top share 13% (the seat
rim's half-stud slivers); no other face looks up. Rule 7 (relaxed this round): the seat is a true circle; the body is
a notched square, FOR REVIEW (the brief asked for a round or a soft octagon; see "tried"). 484 triangles (budget 900).

Colours: one material, pop, three tones, 3 tone meshes (cap 4). popLit and popShade are the kit's shared pop ramp
(same keys and values as props_b05/TowelStack.py and props_b05/BathStoolViolet.py).
  popLit   (181, 111, 220)  the seat: top and lip
  pop      (143, 69, 216)   the body and the legs
  popShade (101, 56, 184)   the collar under the seat, the recess backs, the legs' ground row

shape(g, lit, mid, shade) keeps the props_b05 contract: props_b05/BathStool.py calls it with paleLilac / lilacMid /
lilacShade (tested with out/b05r2/stool_a/BathStool_r2_a_pale.py: the collar parts seat from body, the body and the
foot strips part from the deck).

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
CIRCLE8 = (4, 4, 4, 3.5, 3.5, 3, 2.5, 1.5)     # seat top: r 4, a true circle
LIP7 = (3.5, 3.5, 3.5, 3, 3, 2.5, 1.5)          # seat lip and collar: d7, half a stud fuller on the diagonals than a circle
SQUARE6 = (3, 3, 3, 3, 3, 2.5)                  # body: a 6 x 6 square with a half-stud notch at each corner

# heights (studs)
GAP_TOP = 1.5            # the leg openings are open from the deck to here (the cut rule starts at 1.6)
ARCH_TOP = 2.5           # ... and carry on as a painted recess up to here
FOOT = (0.0, 0.5)        # the legs' ground row, shade
BODY = (0.0, 5.5)        # legs and body, mid
COLLAR = (5.5, 6.0)      # the shadow line under the seat, shade
LIP = (6.0, 6.5)         # the seat's lip, lit
TOP = (6.5, 8.0)         # the seat's top, lit
STUDS = (7.5, 8.0)       # its top half-row: the only studded cells (their 0.5-tall side faces draw smooth)
# the leg opening on each face: half-width across the face, and how deep the recess above the gap goes
ARCH_HALF = 1.5
RECESS = 0.5
FACE = SQUARE6[0]        # the body's faces stand this far from the axis


def _conjugate(hw):
    units = [int(round(2 * h)) for h in hw]
    return tuple(sum(1 for u in units if u >= k) / 2 for k in range(1, len(units) + 1))


for _t in (CIRCLE8, LIP7, SQUARE6):
    assert tuple(float(h) for h in _t) == _conjugate(_t), f'outline {_t} is not the same along X and Y'
assert all(a >= b for a, b in zip(LIP7, SQUARE6)), 'the lip must cover the body (no shoulders under the seat)'
assert all(a >= b + 0.5 for a, b in zip(CIRCLE8, LIP7)), 'the seat top overhangs the lip by half a stud all round'
assert ARCH_HALF + 0.5 <= SQUARE6[int(2 * (FACE - RECESS))], 'the recess must lie within the flat of the face'


def disc(hw, X, Y):
    """an outline on the half-stud lattice: half-row j = floor(2|Y|) spans |X| < hw[j]"""
    j = np.floor(2 * np.abs(Y)).astype(int)
    lim = np.zeros_like(X)
    for i, h in enumerate(hw):
        lim = np.where(j == i, h, lim)
    return np.abs(X) < lim


def shape(g, lit, mid, shade):
    """the stool in three tones: lit (the seat: top and lip), mid (body, legs), shade (collar under the seat, the
    recess over each leg opening, the legs' ground row)"""
    X, Y, Z = g.X, g.Y, g.Z
    ax, ay = np.abs(X), np.abs(Y)

    def zb(z0, z1):
        return (Z > z0) & (Z < z1)

    # one body from the deck to the collar, its ground row shade
    body = disc(SQUARE6, X, Y)
    g.paint(body & zb(*BODY), mid, stud=False)
    g.paint(body & zb(*FOOT), shade, stud=False)
    # the leg opening on each of the four faces: open below GAP_TOP (the cross between the four corner posts) ...
    cross = (ax < ARCH_HALF) | (ay < ARCH_HALF)
    g.clear(cross & zb(0.0, GAP_TOP))
    # ... and above it a recess RECESS deep with a shade back, up to ARCH_TOP
    far, near = np.maximum(ax, ay), np.minimum(ax, ay)       # distance out along the face's normal, and across it
    arch = (near < ARCH_HALF) & zb(GAP_TOP, ARCH_TOP)
    g.clear(arch & (far > FACE - RECESS))
    g.paint(body & arch & (far > FACE - RECESS - 0.5) & (far < FACE - RECESS), shade, stud=False)
    # the collar (the painted shadow under the seat), then the seat: lip and top one lit mass, studs on the top only
    g.paint(disc(LIP7, X, Y) & zb(*COLLAR), shade, stud=False)
    g.paint(disc(LIP7, X, Y) & zb(*LIP), lit, stud=False)
    g.paint(disc(CIRCLE8, X, Y) & zb(*TOP), lit, stud=False)
    g.paint(disc(CIRCLE8, X, Y) & zb(*STUDS), lit)


def build(g):
    shape(g, **TONES)
