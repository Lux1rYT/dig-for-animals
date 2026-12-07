"""BathStoolViolet (biome 5, Sudsy Springs), final candidate B: the giant's violet bath stool read as a STOOL WITH FOUR
LEGS. From the fix-round candidate Y (BathStoolViolet_fix_free.py: round seat, dark band under it, leg recesses), with
the panel's grafts from W (BathStoolViolet_fix_round.py): W's round waist and round foot for a clear waist break in the
drop silhouette, and the recesses redrawn as clean, smooth leg gaps that run from the dark band down to the ground.

Panel notes this answers (fix1 sheet, column Y): "its studded dark recess reads as a window, grille or door", "it shreds
the cylinder in 3/4", "its body flares like a bell (no waist pinch in the sil)"; keep the clean circular seat; the
seat top the only light mass; studs only on whole flat faces.
  - Window -> leg gap: a window is framed on four sides. Each gap here is open at the bottom (cut through the foot to
    the deck) and runs up into the dark band, so it is the dark space between two legs, not a hole in a wall. Back and
    walls are smooth (no studs inside) and one tone (popShade), so the gap is one clean dark slot.
  - Bell -> waist break: Y's octagon foot (4 studs wide at x 3.5-4 studs out) and square-ish d6 [3,3,2] body filled
    the side notch of the drop silhouette. Now the body is W's round d6 and the foot W's round d8 (the d6 grown by
    1 stud, so the ledge between them is a whole-stud ring), and the seat has a lip: its band is the d7 under a d8 top
    row, so the top overhangs by half a stud. At 37.6 degrees down the seat's underside at the sides sits a stud
    higher, and the sil shows a clear waist under the seat and two feet at the bottom.
  - Value: popLit only on the seat's top row (top face and lip). Everything below it is pop or popShade; the foot top
    is pop (one value step under the seat top).

Form, 8 x 8 x 8 studs (the rows' box), bottom to top, z in studs; 4-fold symmetric (same from any 90-degree yaw):
  foot      z 0-2   FOOT8 (r 4): ground row popShade (rule 9), top row pop. Four 2-wide gaps split it into four feet
                    under the four legs.
  legs      z 2-4   CIRCLE6 (r 3), pop. The four gaps (on the +-X and +-Y faces, 2 wide, back 2 studs from the axis,
                    1 stud deep at the middle) leave four legs on the diagonals.
  band      z 4-6   CIRCLE6, popShade: Y's 2-stud dark band, the seat's shadow; the gaps run 1 stud up into it.
  seat      z 6-8   band CIRCLE7 (pop) under a top row CIRCLE8 (popLit, 45 whole studs on top): the lip.
Rule 19 (cut rule): every slice above 1.6 is one solid piece with no hole and no thin leg (the legs are fake: one
solid body): from z 1.6 to 5 the d6 with four 2-wide flats (a solid 4 x 4 core, 4 studs between gap backs, 5 across
the box, 6.4 corner to corner), above it the d6, d7 and d8. FOR REVIEW: read as "round", not "6+ across" (the box is
5; Y's d6 [3,3,2] kept the box at 6 but is what filled the silhouette's waist). Studs: whole faces only (voxkit draws
other faces smooth); gap backs and walls smooth by choice; the foot's top cells keep their studs so the whole-stud
ledge stays studded (rule 6: smooth top share 11%).

Colours: one material, pop, three tones (rule 8), 3 tone meshes (cap 4). popLit and popShade are the kit's shared pop
ramp (same keys and values as props_b05/TowelStack.py and props_b05/BathStoolViolet.py).
  popLit   (181, 111, 220)  the seat's top row
  pop      (143, 69, 216)   the seat band, the legs, the foot's top row
  popShade (101, 56, 184)   the 2-stud band, the gap backs and walls, the foot's ground row
No story detail, no loose ground bits: a small, much-repeated prop, kept calm.

shape(g, lit, mid, shade) keeps the props_b05 contract: props_b05/BathStool.py calls it with paleLilac / lilacMid /
lilacShade (rule 9: for the pale twin the lit tone is paleLilac itself, used only on the seat's top row).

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
CIRCLE7 = (3.5, 3.5, 3.5, 3, 2.5, 2, 1.5)       # seat band: r 3.5, half a stud under the top row (the lip)
CIRCLE6 = (3, 3, 2.5, 2.5, 2, 1)               # legs and dark band: r 3
FOOT8 = (4, 4, 3.5, 3.5, 3, 3, 2, 1)           # foot: CIRCLE6 grown by 1 stud on every row (whole-stud ledge)

# heights (studs)
GROUND = (0.0, 1.0)  # the foot's ground row, shade
FOOT = (0.0, 2.0)    # the foot
LEGS = (2.0, 4.0)    # the legs, mid
BAND = (4.0, 6.0)    # the 2-stud dark band
SEAT = (6.0, 7.0)    # the seat band, mid
TOP = (7.0, 8.0)     # the seat's top row, lit
GAP = (1.0, 2.0, (0.0, 5.0))   # each leg gap: half-width across the face, back (distance from the axis), z span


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


def _beside(m):
    """cells next to m along X or Y"""
    out = np.zeros_like(m)
    for ax in (0, 1):
        for s in (1, -1):
            out |= np.roll(m, s, ax)
    return out


def shape(g, lit, mid, shade):
    """the stool in three tones: lit (seat top row), mid (seat band, legs, foot top row), shade (dark band, leg gaps,
    ground row)"""
    X, Y, Z = g.X, g.Y, g.Z
    ax, ay = np.abs(X), np.abs(Y)

    def zb(z0, z1):
        return (Z > z0) & (Z < z1)

    foot = disc(FOOT8, X, Y)
    g.paint(foot & zb(*FOOT), mid)
    g.paint(foot & zb(*GROUND), shade)
    g.paint(disc(CIRCLE6, X, Y) & zb(*LEGS), mid)
    g.paint(disc(CIRCLE6, X, Y) & zb(*BAND), shade)
    g.paint(disc(CIRCLE7, X, Y) & zb(*SEAT), mid)
    g.paint(disc(CIRCLE8, X, Y) & zb(*TOP), lit)
    # the four leg gaps: cleared from the deck up into the dark band; every cell that faces a gap sideways and has a
    # cell above it turns popShade and smooth (the top cells of the feet keep their studs and tone: the ledge)
    half, back, (z0, z1) = GAP
    gap = ((ax < half) & (ay > back)) | ((ay < half) & (ax > back))
    cut = gap & zb(z0, z1) & (g.key > 0)
    g.clear(cut)
    wall = _beside(cut) & (g.key > 0) & np.roll(g.key > 0, -1, 2)
    g.paint(wall, shade, stud=False)


def build(g):
    shape(g, **TONES)
