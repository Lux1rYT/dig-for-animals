"""Planter (biome 1, Blossom Valley): a square stone basin with a pink blossom shrub, on the garden lawns. Design round
1, direction A (silhouette and shape language first), 2026-12-06. Scratch candidate for props_b01/Planter.py.

The idea: today's version (an 8 x 8 stoneDark box, a 6 x 6 stone box, a moss slab, a crossed-slab shrub and a white
cap) reads as a pink layer cake: tiers that narrow upward, a flat top, a white "icing" cap. This one is a vessel with a
plant in it: ONE straight-walled stone basin with a lip, and a lumpy shrub that fills it and spills over one corner.
Nothing narrows upward in steps, there is no cap, and green leaves show under the blossoms, so nothing reads as cake.

Form, 8.0 x 7.5 x 8.0 studs (today's box 8 x 8 x 7.5; within 0.5), bottom middle pivot, z in studs:
  foot   z 0-1    6 x 5, rock: set back 0.5 under the walls, the dark ground row (it replaces the shadow).
  walls  z 1-4    7 x 6, rockLight, studded: the basin's body, the mid-dark value under the lip.
  lip    z 4-5    8 x 7, stone, overhangs the walls by 0.5: the lit rim; its top shows as a pale ring round the
                  shrub in the drop view. The basin is 7 deep, not 8: see TEA GARDEN below.
  shrub  z 5-8    four overlapping lobes on the whole-stud grid (sizes about 1.0 / 0.6 / 0.6 / 0.3), each cell owned
                  by the lobe it is deepest inside: the main mass (screen right of centre, crown at z 8), a lower lobe
                  (screen left, top z 7), a small puff on the front rim (screen right) and the SIGNATURE, a clump that
                  spills over the front-left (pit-side, +X +Y) corner of the rim and hangs down the wall face to z 3.
  story  +Y       the spill, and two fallen blossoms (1 x 1 x 0.5, blossomC) on the front of the lip.
Tones of the shrub, by height: the base row where each lobe sits on the lip (and the spill's hanging bottom row) is
leaves (vine), the body blossomA, the main lobe's crown (its top layer, inner cells) blossomC. The leaves show as a
broken green row under the pink, partly hidden under the lobes' bulge: the "darker row under an overhang" and the cue
that this is a plant. Value steps, Oklab L (deck capCalm 0.801): lip stone 0.816 (lit), walls rockLight 0.623 (mid),
foot rock 0.551 (dark ground row); crown blossomC 0.860, body blossomA 0.774, leaves vine 0.687. Rule 11 anchor:
rockLight (0.18 under the deck) and rock (0.25) make the pot's sides and bottom edge of the drop silhouette.
Measured 2026-12-07 with biome_v2/anchor_check.py (--biome=1): 30.7% of the drop-view outline is an anchor key
(recess 17.9%, rockLight 12.8%); the shrub's blossomA edge (50.6%) is not. Today's planter: 0.0% (its stoneDark is
only 0.116 under the deck).

TEA GARDEN: the BlossomLanternTree's paper lanterns hang 4.5 studs off the +Y face of one TeaGarden planter and the -Y
face of the other (roofs 3 x 3 at z 3.5-4.5 and 7.5-8.5 over x -2 .. 1). Today's planters keep 1 stud from them, so
above z 2.5 nothing in -3 < x < 2 reaches past |y| 3.5 (CLEAR_*): the basin is 7 deep and the spill hangs at x 2-4,
where it may reach y 4. check_groups: GROUPS OK, every gap at or above today's.

Rules: 272 triangles (budget 900); 6 tone meshes (cap 6): rock, rockLight, stone, vine, blossomA, blossomC; no new
colours; smooth top share 14% (the half-stud lip ring and petals); 1 piece, nothing floats; no holes or thin parts
above z 1.6 (the foot recess is 0.5 deep, below it). Soft (CanCollide off, SETUP foliage): vine, blossomA, blossomC;
the stone is solid.

Render rounds (out/b01r1/planter_a; flat previews between rounds were used to pick what to render):
  1  8 x 8 basin 4 tall, one big lumpy shrub with blossomC top: the shrub swallowed the pot; two fallen blossoms on
     the lawn read as feet in the silhouette.
  2  basin 5 tall, 8 x 7 (TeaGarden), four ellipsoid lobes with blossomB undersides: the shrub read as one block with
     a flat pale top, a cake again.
  3  green leaf core showing in the creases between lobes: first "plant" read, but at gfar165 the green crease in the
     middle of the top made a donut, and the lawn petals read as sugar cubes (dropped).
  4  leaves only in each lobe's base row, lit only on the main crown; vine against ledgeShade side by side (vine kept:
     ledgeShade melts into the pink at range).
  5  walls stoneDark -> rockLight (pot contrast at 1:1, rule 11 anchor); a longer, narrower spill read as a column on
     the corner (reverted).
  6  the spill wider and centred higher, so it drapes over the corner with a green underside: this version.
Tried in previews and dropped: lobes as stacked rounded rectangles (3-wide layers lose their corners and become plus
shapes: a gift-box ribbon); rounded-box lobes (power 3: flat tops, a pale slab, icing); a 4-tall pot (the shrub
dominates again); a stoneLight lip (a cream layer between pot and shrub); a 7 x 6 pot with the shrub overhanging it
all round (a cupcake); blossomB undersides with no green (a pink mass reads as dessert).

Faults that remain: the shrub is blocky (whole-stud ellipsoids terrace into 1-stud ledges that show as faint
horizontal stripes at 1:1); the lip-ring corners and the petals are half-stud slivers (smooth); the green base row is
continuous across the back and can still read as a layer from a near-level stop; the main crown's lit patch is small
and may vanish under the game grade; at gfar165 1:1 it reads as "pink plant in a pot" mainly by colour (pink over
brown with a green fleck), the lobes do not separate at that size.

Axes: voxkit/Blender, X right, Y back (+Y = the pit side, where the camera is), Z up; origin = middle of the footprint
on the ground.

Micro-fix (coordinator, 2026-12-06), after the final A/B: the polish (Planter_b01_a_polish.py) lost 1-2 to this design
(out/b01r1/final_planter). Three faults that all three judges named on this design were fixed and nothing else: the two
fallen petals on the front lip (read as loose pale blocks or icing) are gone; the spill stops at the lip's bottom (z 4)
and its bottom row there is the leaf tone, so the lone leaf cell on the pot wall below it is gone and the green sits
under the blossom; the foot is recess instead of rock (a darker ground row, art judge). Shrub, lobes and basin unchanged.
This version goes to a blind A/B against Planter_b01_a.py before it may replace it.
"""
import numpy as np

INDEX = 1
NAME = 'Planter'
BOUNDS = ((-5, 5), (-5, 5), (0, 9))
LEAF, BODY, LIT = 'vine', 'blossomA', 'blossomC'
SETUP = dict(collide=[], foliage=[LEAF, BODY, LIT], shadow=True, budget=900, meshes=6)
COLOURS = {}

# the basin (studs): half-widths x, y; z; colour
FOOT = 3.0, 2.5, (0.0, 1.0), 'recess'        # set back 0.5 under the walls: the dark ground row (micro-fix: was rock,
                                             # L 0.163; recess L 0.121, a clear step under rockLight 0.235)
WALL = 3.5, 3.0, (1.0, 4.0), 'rockLight'     # the body
LIP = 4.0, 3.5, (4.0, 5.0), 'stone'          # the lit rim, 0.5 proud of the walls
# TeaGarden: above CLEAR_Z nothing with CLEAR_X[0] < x < CLEAR_X[1] reaches past |y| CLEAR_Y (1 stud from the lanterns)
CLEAR_X = (-3.0, 2.0)
CLEAR_Y = 3.5
CLEAR_Z = 2.5

SOIL = 5.0         # the shrub grows from the lip's top; only cells in front (y > FRONT) hang lower
FRONT = 2.5
SHRUB_HX = 4.0     # the shrub stays within |x| < this (the lip)
# the shrub's lobes (x, y, z, rx, ry, rz, lit crown) on the whole-stud grid; a cell belongs to the lobe it is deepest
# inside. A lobe centred below SOIL hangs (the spill).
LOBES = (
    (-1.0, -1.0, 6.0, 2.7, 2.6, 2.0, True),     # 1.0 main mass, crown at z 8, screen right of centre
    (2.0, -0.5, 5.8, 1.9, 1.9, 1.7, False),     # 0.6 a lower lobe, screen left, top z 7
    (2.4, 2.2, 4.6, 2.1, 1.8, 1.8, False),      # 0.6 the spill over the front-left corner, down to z 3
    (-2.5, 1.5, 6.0, 1.5, 1.3, 1.3, False),     # 0.3 a small puff on the front rim, screen right
)
LIT_T, LIT_DEPTH = 0.45, 0.12   # lit: above this fraction of the lobe's height and this deep inside it (crown only)
HANG_UNDER = -0.4               # a hanging lobe's leaves: its bottom cells below this fraction of its height
# fallen blossoms on the front of the lip (x0, y0, z0), 1 x 1 x 0.5
PETALS = []        # micro-fix: the two petals on the front lip read as loose pale blocks or icing (all three judges)
HANG_FLOOR = 4.0   # micro-fix: the spill stops at the lip's bottom; below it hung a lone leaf cell on the pot wall


def build(g):
    X, Y, Z = g.X, g.Y, g.Z
    ax, ay = np.abs(X), np.abs(Y)

    def sq(hx, hy, z, colour):
        g.paint((ax < hx) & (ay < hy) & (Z > z[0]) & (Z < z[1]), colour)
    sq(*FOOT)
    sq(*WALL)
    sq(*LIP)

    # the shrub, evaluated on whole-stud blocks
    bx, by, bz = (np.floor(c) + 0.5 for c in (X, Y, Z))
    depth = np.stack([1 - (((bx - x) / rx) ** 2 + ((by - y) / ry) ** 2 + ((bz - z) / rz) ** 2)
                      for (x, y, z, rx, ry, rz, lit) in LOBES])         # > 0 inside a lobe
    t = np.stack([(bz - L[2]) / L[5] for L in LOBES])                   # height within the lobe, -1 .. 1
    own = np.argmax(depth, 0)
    d1 = np.take_along_axis(depth, own[None], 0)[0]
    t1 = np.take_along_axis(t, own[None], 0)[0]
    shrub = (d1 > 0) & ((bz > SOIL) | ((by > FRONT) & (bz > HANG_FLOOR))) & (np.abs(bx) < SHRUB_HX)
    mid = (bx > CLEAR_X[0]) & (bx < CLEAR_X[1]) & (bz + 0.5 > CLEAR_Z)
    shrub &= ~(mid & (np.abs(by) + 0.5 > CLEAR_Y))
    # leaves: the shrub's bottom surface (no shrub one stud below) in the base row on the lip, and a hanging lobe's
    # bottom row
    bottom = np.ones_like(shrub)
    bottom[:, :, 2:] = ~shrub[:, :, :-2]
    hanging = np.array([L[2] < SOIL for L in LOBES])[own]
    # micro-fix: a hanging lobe's leaves are its bottom row at rim height (under the blossom, not on the pot wall)
    leaf = bottom & np.where(hanging, bz < SOIL, bz < SOIL + 1)
    lit = (t1 > LIT_T) & (d1 > LIT_DEPTH) & np.array([L[6] for L in LOBES])[own]
    tone = np.where(leaf, 0, np.where(lit, 2, 1))
    g.paint(shrub, np.array([LEAF, BODY, LIT])[tone[shrub]])
    for (x0, y0, z0) in PETALS:
        g.box(x0, x0 + 1, y0, y0 + 1, z0, z0 + 0.5, LIT)
