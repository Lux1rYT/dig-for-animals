"""Adopted into the kit 2026-12-05 (fix round 2: won the blind final 3-0, ship 3/3); the fix-round-1 version is in
props_b05_v3/, the original in props_b05_v2/.

BathStoolViolet (biome 5, Sudsy Springs): the giant's violet bath stool. Polish of design round 2, direction B
(BathStoolViolet_r2_b.py, which won the blind panel), 2026-12-05. Scratch candidate for props_b05/BathStoolViolet.py.

PALE TWIN TONES (props_b05/BathStool.py should call shape() with these; existing keys and values only):
  lit    paleLilac  (229, 214, 249)  the seat slab (unchanged)
  mid    lilacShade (160, 146, 200)  the four legs (was lilacMid (212, 204, 240): too close to the seat)
  shade  popShade   (101, 56, 184)   the dark band under the seat, the field between the legs, the legs' ground row
                                     (was lilacShade)
  so BathStool.py's COLOURS become {'lilacShade': (160, 146, 200, 'plastic'), 'popShade': (101, 56, 184, 'plastic')}
  (lilacMid is no longer used by the stool). Oklab L: deck 0.911, paleLilac 0.899, lilacShade 0.692, popShade 0.470:
  the seat is the lightest, the legs one step (-0.21) darker, the band and field another step (-0.22) darker, and
  the legs and the field are 0.22 and 0.44 under the deck, so the twin no longer melts into the deck at 165 studs.
  Tested with out/b05r2/stool_polish/BathStool_polish_pale.py.

The idea (kept from direction B): a one-piece moulded stool as a child draws it, a seat on four straight corner legs,
with the space between the legs the dark part and the legs the lighter solid parts. One squat mass with no neck, no
waist and no feet, so nothing can be a head, a torso or a limb.

Form, 8 x 8 x 8 studs (the rows' box), bottom to top, z in studs; 4-fold symmetric (the same from any 90-degree yaw):
  legs   z 0-5.5    four straight square posts, 1.5 x 1.5 studs (1.5 < |x|, |y| < 3), no cut corner and no step from
                    the deck to the seat, mid, smooth. Their ground row z 0-0.5 is shade (rule 9: 0.5 on smooth parts).
                    6 studs across over all, so the seat overhangs them by 1 stud on every face.
  gap    z 0-1.5    the cross between the legs (|x| < 1.5 or |y| < 1.5) is open: the mint deck shows through a notch
                    3 studs wide on each face. This is what still says "legs" at 165 studs.
  core   z 1.5-5.5  above the gap the same cross is filled (cut rule 19), its faces set back 1 stud from the legs'
                    faces and painted shade: the dark field under the seat, so each face is two legs and one dark field.
  band   z 5.5-6.5  the seat's bottom row, 1 stud, shade, on the seat's own outline: the dark line under the seat.
                    It sits on the overhanging rim, so nothing hides it in the drop view, and it follows the round
                    outline. In the drop view it joins the dark field in the middle of the face and runs on as a line
                    over the legs and round the sides.
  seat   z 6.5-8    a true circle of radius 4 on the half-stud lattice (4, 4, 4, 3.5, 3.5, 3, 2.5, 1.5: the
                    roundest self-transposed outline in 8 x 8), lit, 1.5 studs thick with smooth straight sides; only
                    the top carries studs (44 whole studs), so the rim has no stud row. It covers the legs in the top
                    view (the legs' outer corner at (3, 3) sits under the circle's 3-wide half-row; shape() asserts it).
Value steps under the flat light, top to bottom: lit top, lit seat side, the shade band, mid legs beside the shade
field, the mint notch, the shade ground row.

What changed from the start (r2_b) and why (the panel's notes):
  1  seat outline: the rounded square (4, 4, 4, 4, 3.5, 3.5, 3, 2) read as an octagon with a bevelled rim at yaw; the
     true circle has more, shorter stair runs. To stay over the legs under the circle the legs moved inward half a
     stud (outer faces at 3, not 3.5).
  2  legs: 2 x 2 posts with one outer corner cell cut (a second vertical line and a notch in the ground row, read as
     knees or kinks) became straight 1.5 x 1.5 square posts. 1.5 kept over 2 x 2 (tested as 2 x 2 at 1 < |x| < 3,
     a 2-wide gap): the 2 x 2 legs read boxier and more like a table in gstop and gthree, the gap narrower at 165.
  3  seat: 2 studs lit over a half-row shade line (the line was thin and only showed over the legs) became 1.5 lit
     over a 1-stud shade band: a lighter slab (the craft judge found it heavy), a 1-stud overhang (was 0.5) and a dark
     line that reads in gdrop, gyaw and gthree and at the gfar100 1:1 size.
  4  pale twin: see PALE TWIN TONES above.

Render rounds (variant wrappers and sheets in out/b05r2/stool_polish; 4 rounds of 6):
  1  circle seat with 1.5 legs or 2 x 2 legs (moved in), seat 1.5 + 0.5 line against 2 + 0.5 line; pale tones
     lilacMid / lilacShade (as before) against lilacShade / popShade. Kept: circle, 1.5 legs, lilacShade / popShade.
     The 2-thick seat with a half-row line looked the same as the start's at range (the line vanishes).
  2  the shade line 1 stud (z 5.5-6.5) against 0.5, on both leg widths. Kept: the 1-stud band.
  3  recess 0.5 (the field closer to the legs' faces: the legs stop reading as posts in front of it at yaw), the
     superellipse (4, 4, 4, 4, 3.5, 3, 2.5, 2) (reads as an octagon again, the 45-degree stair), a 2-stud lit seat
     over the 1-stud band with 5-stud legs (heavier, more pedestal). All dropped.
  4  the final module and pale wrapper: mine_vs_current.jpg and pale_mine_vs_start.jpg.

Rules:
  rule 19 (cut rule): from z 1.5 to 5.5 every slice is one piece, 6 across (the square with four notches 3 wide and
          1 deep); from 5.5 to 8 it is the circle, 8 across. The only opening is the gap, top at z 1.5; the recess is
          1 stud deep (the limit).
  rule 5: legs 1.5, gap 3, band 1, seat 1.5; half-stud only for the ground row and the seat's round steps.
  rule 6: smooth top share 13% (the half-stud slivers round the circle). Rule 7 (relaxed this round): true circle.
  rule 10: 3 tone meshes (cap 4). 364 triangles (budget 900).
  rule 8, FOR REVIEW (as in the start): check_prop notes that popShade is darker than the darkest part colour and is
          meant for small undersides. Here it is the band, the field between the legs and the ground row, on both
          twins.

Colours: one material in three tones. popLit and popShade are the kit's shared pop ramp (same keys and values as
props_b05/TowelStack.py and props_b05/BathStoolViolet.py).
  lit    popLit   (181, 111, 220)  the seat slab above the band
  mid    pop      (143, 69, 216)   the four legs
  shade  popShade (101, 56, 184)   the band under the seat, the core between the legs, the legs' ground row

Faults that remain: the circle's stair runs still show as thin vertical lines on the seat side at yaw (any round on
the half-stud lattice does); in the drop view the band merges with the dark field in the middle of the face, so the
"line" is only a line over the legs; on the pale twin the popShade band and field are a strong violet on a pale stool
(it reads as a two-tone stool rather than a pale one); 1.5-stud legs are under rule 5's 2 studs for parts that must
read alone (they read as a set, with the 3-stud gap).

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

# the seat's outline: half-widths (studs) per half-stud row out from the axis; its own transpose (same along X and Y)
SEAT = (4, 4, 4, 3.5, 3.5, 3, 2.5, 1.5)        # a true circle of radius 4 on the half-stud lattice

# the legs: four straight square posts, LEG_IN < |x|, |y| < LEG_OUT
LEG_IN = 1.5             # their inner faces = the half-width of the gap between them on each face
LEG_OUT = 3.0            # their outer faces

# heights (studs)
GROUND = (0.0, 0.5)      # the legs' ground row, shade
GAP_TOP = 1.5            # the cross between the legs is open from the deck to here (rule 19: open only below 1.5)
RIM = (5.5, 6.5)         # the seat's bottom row, 1 stud, shade: the dark band under the seat; legs and core end at RIM[0]
SLAB = (6.5, 8.0)        # the seat above it, lit
TOP = (7.5, 8.0)         # its top half-row: the only studded cells (side faces 0.5 tall draw smooth)
RECESS = 1.0             # how far the core's faces sit back from the legs' outer faces (rule 19: 1 stud or less)


def _conjugate(hw):
    units = [int(round(2 * h)) for h in hw]
    return tuple(sum(1 for u in units if u >= k) / 2 for k in range(1, len(units) + 1))


def outline(hw, X, Y):
    """a rounded outline on the half-stud lattice: half-row j = floor(2|Y|) spans |X| < hw[j]"""
    j = np.floor(2 * np.abs(Y)).astype(int)
    lim = np.zeros_like(X)
    for i, h in enumerate(hw):
        lim = np.where(j == i, h, lim)
    return np.abs(X) < lim


def _check():
    assert tuple(float(h) for h in SEAT) == _conjugate(SEAT), f'outline {SEAT} is not the same along X and Y'
    c = np.arange(-4.75, 5, 0.5)
    X, Y = np.meshgrid(c, c, indexing='ij')
    legs = (np.abs(X) < LEG_OUT) & (np.abs(Y) < LEG_OUT)
    assert not (legs & ~outline(SEAT, X, Y)).any(), 'the seat must cover the legs in the top view'


def shape(g, lit, mid, shade):
    """the stool in three tones: lit (the seat slab), mid (the four legs), shade (the core between the legs, the
    seat's bottom half-row, the legs' ground row)"""
    _check()
    X, Y, Z = g.X, g.Y, g.Z
    ax, ay = np.abs(X), np.abs(Y)

    def zb(z0, z1):
        return (Z > z0) & (Z < z1)

    body = (ax < LEG_OUT) & (ay < LEG_OUT)
    between = (ax < LEG_IN) | (ay < LEG_IN)              # the cross between the four legs
    back = LEG_OUT - RECESS
    recess = ((ax < LEG_IN) & (ay > back)) | ((ay < LEG_IN) & (ax > back))
    # the four corner legs: straight square posts, smooth, a shade ground row
    legs = body & ~between
    g.paint(legs & zb(0.0, RIM[0]), mid, stud=False)
    g.paint(legs & zb(*GROUND), shade, stud=False)
    # the core: the cross between the legs, filled above the open gap, its four faces set back and dark
    g.paint(body & between & ~recess & zb(GAP_TOP, RIM[0]), shade, stud=False)
    # the seat: a lit slab with smooth sides and a studded top, its bottom half-row the shade line
    seat = outline(SEAT, X, Y)
    g.paint(seat & zb(*SLAB), lit, stud=False)
    g.paint(seat & zb(*TOP), lit)
    g.paint(seat & zb(*RIM), shade, stud=False)


def build(g):
    shape(g, **TONES)
