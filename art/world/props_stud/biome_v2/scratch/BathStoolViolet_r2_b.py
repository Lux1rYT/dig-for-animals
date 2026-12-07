"""BathStoolViolet (biome 5, Sudsy Springs): the giant's violet bath stool. Design round 2, direction B (free),
2026-12-05. Scratch candidate for props_b05/BathStoolViolet.py; the pale twin (props_b05/BathStool.py) calls shape()
with paleLilac / lilacMid / lilacShade, so shape(g, lit, mid, shade) and build(g) = shape(g, **TONES) are kept.

The idea: a one-piece moulded stool as a child draws it: a thick seat slab on four straight corner legs. It is one
squat block with no neck, no waist and no feet, so nothing can be a head, a torso or a limb (the reviewers' blocker on
the current version: cap = head, waist = torso, feet = legs with toes, "mushroom walkers"). The figure and the ground
are the reverse of a skirt with painted arches: the legs are the lighter solid parts and the space between them is the
dark part.

Form, 8 x 8 x 8 studs (the rows' box), bottom to top, z in studs; 4-fold symmetric (the same from any 90-degree yaw):
  legs   z 0-5.5    four corner posts, 2 x 2 studs each (1.5 < |x|, |y| < 3.5, the one outer corner cell cut so no leg
                    shows past the seat's round corner), 7 studs across over all: 0.5 inside the seat's rim on every
                    side. mid, smooth. Their ground row z 0-0.5 is shade: the grounding strip (rule 9).
  gap    z 0-1.5    the cross between the legs (|x| < 1.5 or |y| < 1.5) is truly open: the deck shows through, 3 studs
                    wide on each face. This mint notch is the strongest contrast the prop has and is what still says
                    "legs" at 165 studs.
  core   z 1.5-5.5  above the gap the same cross is filled (cut rule 19) but set back 1 stud from the legs' faces and
                    painted shade: the dark space under the seat. It runs up to the seat with no apron, so each face
                    is two legs and one dark field, nothing else.
  seat   z 5.5-8    a rounded square, 8 across, corner radius 3, drawn on the half-stud lattice. Its own bottom
                    half-row (z 5.5-6) is shade: the shadow line under the seat. It sits on the seat's rim, not on the
                    legs, so the lip cannot hide it in the drop view, it follows the round outline and it is the line
                    that parts seat and legs on the pale twin (paleLilac and lilacMid are one small step apart).
                    z 6-8 is lit with smooth sides; only the top face carries studs (52 whole studs), so the rim has
                    no stud row (the "teeth" of the current version).
Value steps under the flat light, top to bottom: lit top, lit seat edge, shade line, mid legs beside the shade field,
the mint notch, the shade ground row.

Rules:
  rule 19 (cut rule): from z 1.5 to 5.5 every slice is one piece, 7 across (the square with four notches 3 wide and
          1 deep); from 5.5 to 8 it is the seat, 8 across. No hole, slot or separate leg above z 1.5; the only opening
          is the gap, whose top is at z 1.5. The recess is 1 stud deep (the limit).
  rule 7: the seat and the legs' outline are on the half-stud lattice (relaxed for this round); both outlines are
          their own transpose and monotonic.
  rule 6: smooth top share 7% (the four half-stud slivers on the seat's round corners). 354 triangles (budget 900).
  rule 10: 3 tone meshes (cap 4); the fourth was not needed.
  rule 8, FOR REVIEW: check_prop notes that popShade is darker than the darkest part colour and is meant for small
          undersides. Here it is the whole field between the legs: about a third of each side face (18 of 54 square
          studs: the field 12, the seat line 4, the ground row 2).

Colours: one material in three tones. popLit and popShade are the kit's shared pop ramp (same keys and values as
props_b05/TowelStack.py and props_b05/BathStoolViolet.py).
  lit    popLit   (181, 111, 220)  the seat slab above its shade line
  mid    pop      (143, 69, 216)   the four legs
  shade  popShade (101, 56, 184)   the core between the legs, the seat's bottom half-row, the legs' ground row

Render rounds (variant wrappers and sheets in out/b05r2/stool_b; the knob version of this module is
variants/_stool_knobs.py there). Round 3 was the first full view set and round 6 the final one.
  1  corner radius 2 against 3, a body flush with the seat, no open gap, a grip slot, two solid side panels.
     Radius 2 read as a square table top, the flush body as a crate, the shade field down to the ground as a cabinet
     door (the legs were gone at 100 studs), the slot as a coin slot (and it broke rule 6 at 21% on the round seat),
     the two-panel stool heavier at yaw with nothing gained in the drop view.
  2  legs with one cut corner cell in place of a 3-step round corner (fewer vertical lines at yaw); steps that round
     the top of the shade field (hidden under the lip in the drop view, a keyhole in the stop view: dropped).
  4  a shade row on the legs under the lip, 0.5 (hidden by the lip in the drop view, only two dark ticks at the
     corners) and 1.0 (dark blocks on the legs' shoulders); seat 1.5 thick (more table) and 2.5 (too heavy).
  5  the shade row moved onto the seat's own rim (kept); height 7.5 against 8 (8 kept: the lit edge stays 2 studs).
Blind naming test, two fresh judges, no context, drop + yaw + far tiles: this form "stool" first, "table" second, both
judges, violet and pale; the current version "mushroom", "mushroom guy", both judges.

Faults that remain: "table" is the second guess; one judge saw a molar in the yawed view (a fat top on four stubby
legs); the seat is only 0.5 wider than the legs, so the block is heavy; the round corners show as vertical steps at
yaw; the pale twin is low in contrast on the deck at 165 studs (its palette, not its form).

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
SEAT = (4, 4, 4, 4, 3.5, 3.5, 3, 2)            # rounded square, 8 across, corner radius 3
BODY = (3.5, 3.5, 3.5, 3.5, 3.5, 3.5, 3)       # square, 7 across, its corner cells cut to stay under the seat

# heights (studs)
LEG = (0.0, 5.5)         # the four legs
GROUND = (0.0, 0.5)      # their ground row, shade
CORE = (1.5, 5.5)        # the filled cross between the legs; below it the gap is open (rule 19: open only below 1.5)
RIM = (5.5, 6.0)         # the seat's bottom half-row, shade: the shadow line under the seat
SLAB = (6.0, 8.0)        # the seat above it, lit
TOP = (7.5, 8.0)         # its top half-row: the only studded cells (side faces 0.5 tall draw smooth)
GAP_HALF = 1.5           # half-width of the space between the legs on each face
RECESS = 1.0             # how far the core's faces sit back from the legs' faces (rule 19: 1 stud or less)


def _conjugate(hw):
    units = [int(round(2 * h)) for h in hw]
    return tuple(sum(1 for u in units if u >= k) / 2 for k in range(1, len(units) + 1))


for _t in (SEAT, BODY):
    assert tuple(float(h) for h in _t) == _conjugate(_t), f'outline {_t} is not the same along X and Y'


def outline(hw, X, Y):
    """a rounded outline on the half-stud lattice: half-row j = floor(2|Y|) spans |X| < hw[j]"""
    j = np.floor(2 * np.abs(Y)).astype(int)
    lim = np.zeros_like(X)
    for i, h in enumerate(hw):
        lim = np.where(j == i, h, lim)
    return np.abs(X) < lim


def shape(g, lit, mid, shade):
    """the stool in three tones: lit (the seat slab), mid (the four legs), shade (the core between the legs, the
    seat's bottom half-row, the legs' ground row)"""
    X, Y, Z = g.X, g.Y, g.Z
    ax, ay = np.abs(X), np.abs(Y)

    def zb(z0, z1):
        return (Z > z0) & (Z < z1)

    body = outline(BODY, X, Y)
    between = (ax < GAP_HALF) | (ay < GAP_HALF)          # the cross between the four legs
    back = max(BODY) - RECESS
    recess = ((ax < GAP_HALF) & (ay > back)) | ((ay < GAP_HALF) & (ax > back))
    # the four corner legs: smooth, a shade ground row
    legs = body & ~between
    g.paint(legs & zb(*LEG), mid, stud=False)
    g.paint(legs & zb(*GROUND), shade, stud=False)
    # the core: the cross between the legs, filled above the open gap, its four faces set back and dark
    g.paint(body & between & ~recess & zb(*CORE), shade, stud=False)
    # the seat: a lit slab with smooth sides and a studded top, its bottom half-row the shade line
    seat = outline(SEAT, X, Y)
    g.paint(seat & zb(*SLAB), lit, stud=False)
    g.paint(seat & zb(*TOP), lit)
    g.paint(seat & zb(*RIM), shade, stud=False)


def build(g):
    shape(g, **TONES)
