"""COORDINATOR COPY (2026-12-08): the voted version (out/b01s/B/judge/b01sB) with stud=False removed from fill(),
so the flower and leaf columns carry studs on every whole-stud face (owner rule Q1, 2026-12-07). Nothing else changed;
the docstring below describes the voted version and its smooth sides.

FlowerPatch (biome 1, Blossom Valley), set batch B (stone and water), 2026-12-08. Scratch candidate for
props_b01/FlowerPatch.py; out dir out/b01s/B/FlowerPatch (views, anchor, kit, var = the rendered variants).

Today: a 4.6 x 4.6 moss slab 0.3 thick with five pastel 0.9 cubes on it. In the game light it reads as a board with
pastel dice (studs on every face of the cubes), and at 1:1 as a green tile with pink specks. It also stands 0.80 studs
from the CliffShrine and 0.30-0.98 from it and the BambooClump wherever it is placed at 0.7-0.9 and set to scale 1.

The idea: a small leafy bed with two big daisies in it, the flowers told by the one shape every child reads as a
flower: four petals round a raised gold centre. The petals and centres are 1 x 1 x 1 stud cells with smooth sides and
a studded top (only each column's top half-stud row carries studs), so no flower cell shows a whole studded side face
and nothing reads as a die. The leaves are a low mound under and round the daisies with a dark lawn-edge row, so the
flowers stand above the leaves and the bed stands off the pale lawn.

Form, 6 x 5 x 2 studs (today's box 5 x 5 x 1.5; x 0.5 over each side, z 0.5 over: within the 0.5 tolerance), bottom
middle pivot, voxkit axes (x right, y toward the pit = +Y = the camera side, z up), whole-stud columns:
  plan    21 whole-stud columns, a tilted oval (rows, y from the back to the pit side):
            y -2.5 .. -1.5   x -1 .. 2
            y -1.5 .. -0.5   x -2 .. 3
            y -0.5 ..  0.5   x -3 .. 3
            y  0.5 ..  1.5   x -3 .. 2
            y  1.5 ..  2.5   x -2 .. 0
          It leans toward +X at the back and -X at the front because the neighbours that were too close cut two
          opposite corners of a 6 x 6 square: the CliffShrine plinth and the BambooClump's mound and canes (yaw 20,
          40 and 200 placements) stand off the +X+Y and the -X-Y corners, the LipGarden StoneLantern off x < -3, the
          NorthGarden BlossomTreeM off the +X-Y corner. A round 5 x 5 (rows 3, 5, 5, 5, 3) does not fit (its corners reach
          about 2.9 studs along the shrine's normal, about 2.5 is the limit for 1 stud of air); this oval keeps 1.15
          or more everywhere.
  edge    z 0-0.5    ledgeShade on every outer face: the dark lawn-edge row (no cast shadows in this biome); the
                     rule 11 anchor along the bottom and sides of the drop outline.
  leaves  z 0.5-1.0  vine, the body of the mound; 11 leaf columns, top 1.0, except a 3-stud tuft (x 1..3, y -1.5..0.5
                     L-shape) at 1.5 beside the pink daisy on the +X side, so the mound rises on one side and is
                     not one flat plateau.
  daisy 1 pink (blossomA), at the back, centred (0.5, -1): petals z 0.5-1.5 (0.5 above the leaves), centre gold
                     z 1.0-2.0 (0.5 above its petals).
  daisy 2 cream (paper), at the front, centred (-1.5, 1): the same build. Story on the pit side (+Y): the cream daisy
                     sits on the bed's pit-side edge facing the camera, its front petal on the edge row (3 studs).
Value steps (Oklab L, deck capCalm 0.801): paper petals 0.960 and gold centres 0.834 (the lit top), blossomA petals
0.774, vine leaves 0.687, ledgeShade edge 0.627 (the dark ground row). Every flower cell touches the leaves or another
flower cell (1 piece, nothing floats); no loose 1 x 1 bit: the gold cells are daisy centres.

Rules: 222 triangles (budget 400); 5 tone meshes (cap 5): ledgeShade, vine, blossomA, paper, gold; no new colours;
smooth top share 0% (every top is a whole 1 x 1 stud face); nothing thin or see-through; solid (no soft keys).
check_prop: CHECK OK. Rule 11 (anchor_check, --biome=1): 50.7% of the drop outline is an anchor key (ledgeShade
38.4%, paper 12.3%). Group fit at scale 1 (out/b01s/B/FlowerPatch/kit: this module and the approved BlossomTreeM,
Planter, StoneLantern; --at-scale-1=FlowerPatch): GROUPS OK, 76 pairs. Gaps to the neighbours that were too close:
  ShrineGroup  CliffShrine  1.31 (the patch at along -6, outward -8, yaw 20; today 0.80)
                            1.65 (along 6, outward -8, yaw 200, config scale 0.8; today 1.44 at 0.8)
  BambooGroup  BambooClump  1.94 (along 4, outward -7, yaw 40, config 0.8; today 1.68 at 0.8)
                            1.15 (along -5, outward -6, yaw 200, config 0.7; today 1.26 at 0.7)
  tightest elsewhere: LipGarden StoneLantern 1.41, NorthGarden BlossomTreeM 1.60, Garden BlossomTreeM 1.66.

Render rounds (5 of 6; flat previews between rounds picked what to render; variants in out/b01s/B/FlowerPatch/var):
  1  1 x 1 x 1 heads (pink, cream, gold) half sunk in a stepped leaf mound, 6 x 5 oval or a 1-stud dark ring: read
     as green studded bricks with dice; the dark ring made a ziggurat plinth. Dropped the loose-head idea.
  2  two daisies (plus of petals round a raised gold centre) on a flat 1.0 leaf bed: the first "flowers" read;
     studded sides (r2b) brought the dice back, so sides are smooth; leaves rising behind (r2c) sank the pink daisy.
  3  colour pairs: pink + cream (kept), pink + light pink (blossomC: the two flowers merge at 1:1), light pink back
     with pink front (a pink blob at range); a 3-stud leaf tuft beside the pink daisy (kept).
  4  the tuft grown into a 5-stud leafy lobe (r4a), and the back leaves raised to 1.5 (r4b): more mound, but the lobe
     reads as a green box in gyaw and gstop and the raised back leaves level the pink petals; dropped.
  5  the final module (round 3's r3a; hidden cells under the petals are vine, not edge colour: same look, fewer tris).
Tried in previews and dropped: a pink bud cube at the back (a stray cube); low dark leaf tips at the front (read as
holes); tilted daisies facing the pit (the centres became columns); a flat raised pink daisy (a pink plus sign).

Faults that remain: the leaves are a flat, terraced studded mat (the grey view is a slab with steps), so near level
(gstop) the bed reads as flowers lying on a mat, with little volume; the daisies are big 3 x 3 pluses on a 6 x 5 bed
(chunky, "pixel flowers"); the cream daisy's front petal shows a 1-stud cream face on the pit-side edge, a block at
the front in gdrop; the plan is asymmetric and 6 wide (one stud wider than today's in x, set by the neighbours); the
leaf top is one green (vine): a lit leaf tone (moss) would be a 6th tone mesh over the cap of 5; at gfar165 1:1 it is a
pink-cream-gold dot with green, the daisy shapes do not survive at that size.
"""
import numpy as np

INDEX = 1
NAME = 'FlowerPatch'
BOUNDS = ((-3.5, 3.5), (-3.5, 3.5), (0, 3))
EDGE, LEAF = 'ledgeShade', 'vine'
FLOWERS = {'p': 'blossomA', 'c': 'paper', 'g': 'gold'}
SETUP = dict(collide=[], foliage=[], shadow=True, budget=400, meshes=5)
COLOURS = {}

# The bed as the drop camera sees it: rows from the back (-Y) to the pit side (+Y), columns from +X (screen left) to
# -X (screen right); one character per whole-stud column. Column c is centred at x = X0 - c, row r at y = Y0 + r.
X0, Y0 = 2.5, -2.0
# LEAVES: the leaves' top in half studs ('.' = no column).
LEAVES = (
    '.222..',
    '32222.',
    '332222',
    '.22222',
    '...22.',
)
# HEADS: a flower cell (FLOWERS key) in that column; HTOP its top in half studs. A flower cell is HEAD_H tall and the
# leaves under it fill up to its bottom. Two daisies: four petals round a gold centre that stands half a stud higher.
HEADS = (
    '..p...',
    '.pgp..',
    '..p.c.',
    '...cgc',
    '....c.',
)
HTOP = (
    '..3...',
    '.343..',
    '..3.3.',
    '...343',
    '....3.',
)
HEAD_H = 1.0      # every flower cell is 1 x 1 x 1
EDGE_TOP = 0.5    # the dark lawn-edge row: z 0 .. EDGE_TOP on the bed's outer faces


def build(g):
    X, Y, Z = g.X, g.Y, g.Z

    def fill(col, z0, z1, colour, top=True):
        """a column part: smooth sides, only its top half-stud row carries studs (so a top is studded and no side
        face is a whole stud tall: the petals and centres never read as dice); top=False: all smooth (hidden)"""
        g.paint(col & (Z > z0) & (Z < z1), colour)
        if top:
            g.paint(col & (Z > z1 - 0.5) & (Z < z1), colour)

    for r in range(len(LEAVES)):
        for c in range(len(LEAVES[r])):
            if LEAVES[r][c] == '.':
                continue
            col = (np.abs(X - (X0 - c)) < 0.5) & (np.abs(Y - (Y0 + r)) < 0.5)
            if HEADS[r][c] == '.':
                fill(col, 0.0, int(LEAVES[r][c]) * 0.5, LEAF)
            else:
                top = int(HTOP[r][c]) * 0.5
                fill(col, 0.0, top - HEAD_H, LEAF, top=False)
                fill(col, top - HEAD_H, top, FLOWERS[HEADS[r][c]])
    # the dark lawn-edge row: the bottom half-stud row of every outer face (its sides are half a stud tall: smooth)
    occ = g.key > 0
    out = np.zeros_like(occ)
    for ax in (0, 1):
        for s in (1, -1):
            out |= ~np.roll(occ, s, ax)
    edge = occ & out & (Z < EDGE_TOP)
    keep = g.stud.copy()
    g.paint(edge, EDGE)
    g.stud[:] = keep
