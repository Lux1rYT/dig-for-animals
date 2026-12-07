"""BathStoolViolet (biome 5, Sudsy Springs), final candidate A: the giant's violet bath stool as W's calm round spool
(BathStoolViolet_fix_round.py) with a stool cue. Kept: the clean circular seat, the round pinched waist (the signature),
the round flared foot (now split into four feet), one material in three tones, 4-fold symmetry, no story detail, no loose bits.

Panel notes this answers (fix1 sheet, column W): "reads as a spool/bobbin: no stool cue", "its lit foot ring competes
with the seat (two bright bands)", "foot edge sawtooths in drop and 3/4"; grafts asked for: the seat top the only light
mass (foot top one value step down), a stool cue as clean smooth leg gaps (never a dark studded panel), studs only on
whole flat faces, and W's deep waist pinch / seat undercut kept in the silhouette.
  - Stool cue: four shallow leg channels, one on each axis face, 2 studs wide, from the deck up to the seat's shadow.
    They cut through the foot ring, so the flared foot becomes four feet under four legs (the drop silhouette shows two
    feet and the gap between them; that is what still reads as a stool at 100 and 165 studs). Their backs and walls are
    smooth and the SAME tone as the waist (pop; the 1-stud ground row stays popShade), so they read as legs in relief,
    not as dark holes (no window, door or grille, no dark studded panel). Render round 4 tried the channels stopping
    on the foot ledge (the ring unbroken, the pure W spool outline): at drop, 100 and 165 studs it still read as a
    spool, the old fault, so the channels go to the ground.
  - One light mass: popLit only on the seat's top row. The foot's top row is pop now (was popLit in W).
  - Seat undercut: the seat has a lip (its band is the d7 under the d8 top row), so the top row overhangs by half a
    stud and the drop silhouette's waist notch reaches higher under the seat than W's.
  - Foot edge: the foot keeps W's outline (CIRCLE6 grown by 1 stud: its ledge is a whole-stud ring, rule 6); with
    the foot's top row in pop instead of popLit the stepped edge no longer flickers light/dark. A rounder foot
    (CIRCLE8) leaves half-stud slivers on the ledge (rule 6 fail) and the rounder foot that tiles,
    (4,4,4,3.5,3.5,2.5,2.5,1.5) over a fatter waist, fills the silhouette notch, so the outline stays W's.

Form, 8 x 8 x 8 studs (the rows' box), bottom to top, z in studs; 4-fold symmetric (same from any 90-degree yaw):
  foot      z 0-2    FOOT8 (r 4): ground row popShade (rule 9), top row pop; a whole-stud 1-stud ledge, split by
                     the channels into four feet.
  waist     z 2-5    CIRCLE6 (r 3), pop: the pinch. Four channels on the +-X and +-Y faces, z 0-5: 2 wide
                     (|across| < 1), back 2 studs from the axis (1 stud in from the round's front, walls 0.5 deep), smooth.
  neck      z 5-5.5  CIRCLE6, popShade, and
  bevel     z 5.5-6  CIRCLE7, popShade: one stud of shadow under the seat.
  seat      z 6-8    band CIRCLE7 (pop) under a top row CIRCLE8 (popLit, 45 whole studs on top): the lip.
Rule 19 (cut rule): every slice above 1.6 is one solid piece with no hole: from z 1.6 to 5 the d6 with four shallow
flats (a solid 4 x 4 core, 4 studs between channel backs, 5 across the box, 6.4 corner to corner), above it the d6,
d7 and d8. FOR REVIEW: read as "round", not "6+ across" (the box is 5); 1-wide channels keep the box at 6 but did not
read (render round 4). Rule 6: smooth top share 11% (the foot's top cells beside the channels keep their studs).

Colours: one material, pop, three tones (rule 8), 3 tone meshes (cap 4). popLit and popShade are the kit's shared pop
ramp (same keys and values as props_b05/TowelStack.py and props_b05/BathStoolViolet.py).
  popLit   (181, 111, 220)  the seat's top row
  pop      (143, 69, 216)   the seat band, the waist and its channels, the foot's top row
  popShade (101, 56, 184)   the neck and bevel, the foot's ground row (and the channels' bottom stud)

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
CIRCLE7 = (3.5, 3.5, 3.5, 3, 2.5, 2, 1.5)       # seat band and bevel: r 3.5 (the lip)
CIRCLE6 = (3, 3, 2.5, 2.5, 2, 1)               # waist and neck: r 3
FOOT8 = (4, 4, 3.5, 3.5, 3, 3, 2, 1)           # foot: CIRCLE6 grown by 1 stud on every row (whole-stud ledge)

# heights (studs)
GROUND = (0.0, 1.0)  # the foot's ground row, shade
FOOT = (0.0, 2.0)    # the foot
WAIST = (2.0, 5.0)   # the waist, mid
NECK = (5.0, 5.5)    # the pinch under the seat, shade
BEVEL = (5.5, 6.0)   # the seat's underside, shade
SEAT = (6.0, 7.0)    # the seat band, mid
TOP = (7.0, 8.0)     # the seat's top row, lit
CHANNEL = (1.0, 2.0, (0.0, 5.0))   # each leg channel: half-width across the face, back (distance from the axis), z span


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
    """the stool in three tones: lit (seat top row), mid (seat band, waist, foot top row), shade (neck, bevel, ground
    row)"""
    X, Y, Z = g.X, g.Y, g.Z
    ax, ay = np.abs(X), np.abs(Y)

    def zb(z0, z1):
        return (Z > z0) & (Z < z1)

    foot = disc(FOOT8, X, Y)
    d6 = disc(CIRCLE6, X, Y)
    g.paint(foot & zb(*FOOT), mid)
    g.paint(foot & zb(*GROUND), shade)
    g.paint(d6 & zb(*WAIST), mid)
    g.paint(d6 & zb(*NECK), shade)
    g.paint(disc(CIRCLE7, X, Y) & zb(*BEVEL), shade)
    g.paint(disc(CIRCLE7, X, Y) & zb(*SEAT), mid)
    g.paint(disc(CIRCLE8, X, Y) & zb(*TOP), lit)
    # the four leg channels: cleared from the deck up to the neck; every cell that faces a channel sideways and has a
    # cell above it turns smooth in its own tone (no studs inside); the foot's top cells keep their studs (the ledge)
    half, back, (z0, z1) = CHANNEL
    strip = ((ax < half) & (ay > back)) | ((ay < half) & (ax > back))
    cut = strip & zb(z0, z1) & (g.key > 0)
    g.clear(cut)
    wall = _beside(cut) & (g.key > 0) & np.roll(g.key > 0, -1, 2)
    for t in (mid, shade):
        g.paint(wall & (g.key == g.k(t)), t, stud=False)


def build(g):
    shape(g, **TONES)
