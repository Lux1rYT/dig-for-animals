"""Planter (biome 1, Blossom Valley): a square stone basin with a pink blossom shrub, on the garden lawns. Design round
1, direction A (silhouette and shape language first), 2026-12-06; POLISH of the panel's winner (Planter_b01_a.py, ranked
first 3-0, ship 3/3), same day. Scratch candidate for props_b01/Planter.py.

The idea (kept): today's version (an 8 x 8 stoneDark box, a 6 x 6 stone box, a moss slab, a crossed-slab shrub and a
white cap) reads as a pink layer cake. This one is a vessel with a plant in it: a carved stone basin with a foot and an
overhanging rim, and a lumpy shrub that fills it and spills over one corner; green leaves show under the blossoms.

Form, 8.0 x 8.0 x 8.0 studs (today's box 8 x 8 x 7.5; within 0.5), bottom middle pivot, z in studs:
  foot   z 0-1    7 x 7, rock: the carved plinth and the dark ground row; 1 stud proud of the walls at front and back,
                  0.5 at the sides, and narrower than the rim, so the basin tapers to its foot like a pot.
  walls  z 1-4    6 x 5, rockLight, straight, studded: the body, 1 stud under the rim all round.
  lip    z 4-5    8 x 7, stone: the lit rim, the widest part of the basin (1 stud proud of the walls). The shrub keeps
                  off its front ring and, in front of y -0.5, off its side rings, so from the drop camera a pale ring
                  shows round the front and both sides (the back ring is hidden by the shrub from there anyway).
  shrub  z 5-8    a height map of whole-stud columns (TOPS): the main mass back and screen right of centre with an
                  off-centre crest at z 8 (7 studs); a lower lobe screen left whose edge drops to z 6; the plan rounds
                  off at the back corners; at the front a puff (screen right, z 7), a 2 x 2 lobe 1 tall that closes the
                  crown's front gap (z 6), and the SIGNATURE spill over the front-left (pit-side, +X +Y) corner: its root
                  z 5-7, over the rim's corner z 5-6 (3 wide, front and side ring), and a 2 x 1 x 2 clump hanging 1 stud
                  in front of the lip from z 4 (only x > 2: TeaGarden).
  story  +Y       the spill.
Tones of the shrub: body blossomA; UNDER blossomB, the lowest visible row of every shrub face at least 2 rows tall
(top hidden by the row above): under the spill's hanging clump, round the shrub's foot where a 7- or 8-tall column
meets the rim, where a lobe rises 2 rows from a lower one; a lone dark stud is turned back to body, so the dark tone
always comes as a row. LEAVES vine, 3 clusters of 2 x 1 in the base row: under the front puff, and one on each side at
the back half. No lit crown tone (blossomC is gone: see the polish round). Value steps, Oklab L (deck capCalm 0.801):
lip stone 0.816 (lit), walls rockLight 0.623, foot rock 0.551 (dark ground row); body blossomA 0.774, under blossomB
0.472, leaves vine 0.687.

TEA GARDEN: the BlossomLanternTree's paper lanterns hang 4.5 studs off the +Y face of one TeaGarden planter and the -Y
face of the other (roofs 3 x 3 at z 3.5-4.5 and 7.5-8.5 over x -2 .. 1). Above z 2.5 nothing in -3 < x < 2 reaches
past |y| 3.5 (CLEAR_*, asserted in build): the basin is 7 deep and the spill's hanging clump is at x 2-4, where it
reaches y 4.5. check_groups: GROUPS OK. Lantern tree gaps: solid 1.00 and 0.71 (baseline 1.00 and 0.00; the winner had
1.00 and 1.00: the foot's corner now comes within 0.71 of the second tree); NorthGarden BlossomTreeM soft 1.00 (needs
1.00), every other gap 2-3 studs.

Rules: 198 triangles (budget 900); 6 tone meshes (cap 6): rock, rockLight, stone, vine, blossomA, blossomB; no new
colours; smooth top share 6% (the foot's 0.5-stud side strips); 1 piece, nothing floats; no holes or thin parts above z
1.6 (the 1-stud waist under the rim is a recess, the wall behind it). Soft (CanCollide off, SETUP foliage): vine,
blossomA, blossomB; the stone is solid.

Design round 1 render rounds (out/b01r1/planter_a; flat previews between rounds were used to pick what to render):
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
  6  the spill wider and centred higher, so it drapes over the corner with a green underside: the winner.
Tried in previews and dropped: lobes as stacked rounded rectangles (3-wide layers lose their corners and become plus
shapes: a gift-box ribbon); rounded-box lobes (power 3: flat tops, a pale slab, icing); a 4-tall pot (the shrub
dominates again); a stoneLight lip (a cream layer between pot and shrub); a 7 x 6 pot with the shrub overhanging it
all round (a cupcake); blossomB undersides with no green (a pink mass reads as dessert).

Polish round (out/b01r1/planter_polish, 4 render rounds, sheets sheet_r1 .. sheet_r4_final, each against the winner at
the same scale). The panel's six points and what became of them:
  1  rim at the front: the shrub pulled back 1 stud at the front and off the side rings' front halves; the crown's
     front gap closed with a 2 x 2 lobe 1 tall; the spill kept as one clump (the hanging part moved to x 2-4, where
     TeaGarden allows y 4.5; at x 1-2 the keep-out had cut it to a lone 1 x 1 dangle).
  2  stronger rim: the lip stays stone (0.19 L over the walls) and now overhangs 1 stud, not 0.5: the walls narrowed
     to 6 x 5 so the foot could step out on whole studs (see 3).
  3  carved foot: a rock plinth stepped out from the walls. 0.5 all round (8 x 7 foot, 7 x 6 walls) puts the smooth top
     share at 19% (limit 15%), so the walls went to 6 x 5 and the foot to 7 x 7 (1 stud at front and back, 0.5 strips
     at the sides: 6%). A foot as wide as the rim (round 2, 3) made a straight-sided box and a layered read at 1:1; the
     narrower foot gives the pot its taper back.
  4  dark undersides: blossomB, one row, by the face rule above. It needs a 7th tone mesh, so blossomC (the lit crown
     and the fallen petals) went: the cap is 6 and the stone, the foot and the leaves are all asked for.
  5  leaves: the continuous vine base row and the 1 x 1 flecks are gone, also the fleck on the pot face and the pink
     studs dangling on the walls; 3 clusters of 2 x 1 instead.
  6  crown: the ceiling is z 8, so the crest stays at 8 and the edges drop: the lower lobe's edge, the back corners
     and the front lobe are at z 6, the rest at 7, the crest (7 studs, off-centre) at 8. Only 3 rows stand above the
     rim, so the dome is one step; without a lit tone the top reads by shape and the sun on the stud tops.
  Optional asks: the walls are straight (not taller: a taller pot leaves the shrub 2 rows); no trunk (it would be a
  7th tone mesh).
  Rounds: 1 shrub inset 1 stud all round on a 7 x 6 basin with an 8 x 8 foot: the rim and foot read, but the shrub
  shrank to a pink layer on a wide box (the outline narrowed upward: cake). 2 the shrub back over the rim's back and
  sides as a height map, foot 8 x 7 under 7 x 5 walls; a flat-topped variant beside a domed one: both a box with a
  pink lid, the domed one slightly better. 3 rounder plan; beside it a 4-tall pot with a 4-row shrub (more lobes and
  dark rows, but the pot read as a tray). 4 the tapered basin (6 x 5 walls, 7 x 7 foot): this version.

Faults that remain: the top is one pink tone (no lit crown), so at gfar165 1:1 the read is pink over a cream band over
mauve: a planter, but the three horizontal bands can still read as layers, more than the winner's round overhanging
bush with its pale crown; the spill's dark 2 x 1 bottom shows as a small magenta spot at gfar100; the silhouette is
flatter-sided than the winner's blob; the left leaf cluster sits in 1-tall columns, so its top shows instead of
tucking under; the rim overhang is 1 stud, not the 0.5 asked; the foot comes within 0.71 of a TeaGarden lantern tree
(allowed: today's gap is 0).

Axes: voxkit/Blender, X right, Y back (+Y = the pit side, where the camera is), Z up; origin = middle of the footprint
on the ground.
"""
import numpy as np

INDEX = 1
NAME = 'Planter'
BOUNDS = ((-5, 5), (-5, 5), (0, 9))
LEAF, BODY, UNDER = 'vine', 'blossomA', 'blossomB'
SETUP = dict(collide=[], foliage=[LEAF, BODY, UNDER], shadow=True, budget=900, meshes=6)
COLOURS = {}

# the basin (studs): half-widths x, y; z; colour
PLINTH = 3.5, 3.5, (0.0, 1.0), 'rock'        # the carved foot: 1 proud of the walls at front and back, 0.5 at the sides
WALL = 3.0, 2.5, (1.0, 4.0), 'rockLight'     # the body, straight, 1 under the lip all round
LIP = 4.0, 3.5, (4.0, 5.0), 'stone'          # the lit rim, the widest part of the basin
# TeaGarden: above CLEAR_Z nothing with CLEAR_X[0] < x < CLEAR_X[1] reaches past |y| CLEAR_Y (1 stud from the lanterns)
CLEAR_X = (-3.0, 2.0)
CLEAR_Y = 3.5
CLEAR_Z = 2.5

SOIL = 5.0                 # the shrub grows from the lip's top
# The shrub as a height map on whole studs, one character per stud column: x from +3.5 (screen LEFT in the drop view)
# to -3.5 (screen right), rows from y +4 (front, the pit side) to y -3 (back); the digit is the column's top z, '.'
# empty. Columns stand on the lip (z 5), the row in front of the lip from HANG_Z. The lip's front ring (y +3) and, in
# front of y -0.5, its side rings stay clear except at the spill. Above z 2.5 nothing in -3 < x < 2 passes |y| 3.5.
TOPS = (
    '66......',   # y +4  the spill's clump, hanging in front of the lip from z 4
    '666.....',   # y +3  the spill over the rim's front-left corner
    '6776677.',   # y +2  spill root | a 2 x 2 lobe, 1 tall (closes the crown's front gap) | puff
    '.776677.',   # y +1
    '.677887.',   # y  0  the crest (z 8): the main mass, screen right of centre
    '67788876',   # y -1  (the widest row)
    '67778877',   # y -2
    '..6776..',   # y -3  over the back ring: the plan rounds off
)
HANG_Z = 4.0
# leaf clusters (vine), 2 x 1 studs in the shrub's base row under the canopy edge: (x0, x1, y0, y1)
LEAVES = (
    (-3.0, -1.0, 1.5, 2.5),    # front, under the puff
    (-4.0, -3.0, -2.5, -0.5),  # screen right side, under the main mass
    (3.0, 4.0, -2.5, -0.5),    # screen left side, the lower lobe's edge (1 tall there, so their tops show)
)


def build(g):
    X, Y, Z = g.X, g.Y, g.Z
    ax, ay = np.abs(X), np.abs(Y)

    def sq(hx, hy, z, colour):
        g.paint((ax < hx) & (ay < hy) & (Z > z[0]) & (Z < z[1]), colour)
    sq(*PLINTH)
    sq(*WALL)
    sq(*LIP)

    # the shrub: whole-stud columns from the height map
    shrub = np.zeros(X.shape, bool)
    for j, row in enumerate(TOPS):
        y = 4 - j
        for i, ch in enumerate(row):
            if ch in '.':
                continue
            x = 3.5 - i
            z0 = HANG_Z if y > 3 else SOIL
            shrub |= (np.abs(X - x) < 0.5) & (np.abs(Y - y) < 0.5) & (Z > z0) & (Z < int(ch))
    mid = (X > CLEAR_X[0]) & (X < CLEAR_X[1]) & (Z > CLEAR_Z)
    assert not (shrub & mid & (np.abs(Y) > CLEAR_Y)).any(), 'TeaGarden keep-out'

    occ = (g.key > 0) | shrub

    def shift(a, d, axis, fill):
        """a[cell + d cells along axis]"""
        out = np.full_like(a, fill)
        sl_o = [slice(None)] * 3
        sl_i = [slice(None)] * 3
        if d > 0:
            sl_o[axis], sl_i[axis] = slice(0, -d), slice(d, None)
        else:
            sl_o[axis], sl_i[axis] = slice(-d, None), slice(0, d)
        out[tuple(sl_o)] = a[tuple(sl_i)]
        return out
    # under: the lowest visible row of every shrub face at least 2 rows tall (its top is hidden by the row above):
    # where the shrub sits on the lip, where a lobe rises from a lower one, and the spill's hanging bottom
    covered = shift(occ, 2, 2, False)
    below_shrub = shift(shrub, -2, 2, False)
    under = np.zeros_like(shrub)
    for axis in (0, 1):
        for d in (2, -2):
            open_ = ~shift(occ, d, axis, False)                         # this face shows
            open_below = shift(open_, -2, 2, False) & below_shrub       # ... and the face one row down shows too
            under |= open_ & ~open_below
    under &= shrub & covered
    # no lone dark studs: a dark cell needs a dark neighbour beside it (a row, not a stain)
    mate = np.zeros_like(under)
    for axis in (0, 1):
        for d in (2, -2):
            mate |= shift(under, d, axis, False)
    under &= mate
    side = np.zeros_like(shrub)
    for axis in (0, 1):
        for d in (2, -2):
            side |= ~shift(occ, d, axis, False)
    leaf = np.zeros_like(shrub)
    for (x0, x1, y0, y1) in LEAVES:
        leaf |= (X > x0) & (X < x1) & (Y > y0) & (Y < y1) & (Z > SOIL) & (Z < SOIL + 1)
    leaf &= shrub & side
    tone = np.where(leaf, 0, np.where(under, 2, 1))
    g.paint(shrub, np.array([LEAF, BODY, UNDER])[tone[shrub]])
