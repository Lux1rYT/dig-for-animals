"""TeaTable (biome 1, Blossom Valley), set batch C, 2026-12-08, fix round 1 the same day. Scratch candidate for
props_b01/TeaTable.py. The version the blind panel voted for (3-0 over today's) is frozen in out/b01s/C/judge/b01sC/;
this module is that design after fix round 1 (see "Fix round 1" below).

Today's version (ConfigB01 kit rows: a 2 x 2 woodDark post, a 5 x 5 x 0.6 wood board on it, a 1.1 paper cube, four
1.8 x 1.8 cushions 4.2 out on the four sides) reads as a brown board with a sugar cube and four loose pale tiles round
it: no legs show under the board, the pot is a cube, and the cushions float apart as pickups. This one is a low tea
table set for two: a table on four legs with a dark apron, a round cream teapot with a lid and knob in profile (spout
one side, handle the other), two cups, and a flat pink cushion against each end of the table.

Form, 11 x 9 x 3.5 studs (today's box 10 x 10 x 3: 0.5 over in x and z, 1 under in y), pivot bottom middle, z in
studs. Voxkit axes: X right, Y back, Z up; +X shows on the screen's left from the drop camera (yaw 0).
  legs     z 0-1      woodDark, four 1 x 1 posts flush at the table's corners (|x| 2.5-3.5, |y| 3.5-4.5): the dark
                      ground contact; the lawn shows between them, so it reads as a table on legs, not a box.
  apron    z 0.5-1    woodDark, 6 x 8 under the top, set 0.5 in from its edge: the dark band under the top in gstop,
                      gthree and gyaw (from the drop camera the top's overhang hides it).
  top      z 1-1.5    wood, 7 x 9, studded: the lit top row; its 0.5 edge is the lit rim over the dark legs.
  teapot   in the middle of the top, so bare tabletop shows all round it: 2 studs beside it in x (under the spout
           and the handle, which stand off the top), 3 in y.
           body z 1.5-2.5  paper, 3 x 3 with its four corner columns cut 0.5 (round in plan), 1 tall.
           lid  z 2.5-3    paper, 2 x 2 on the body: the step that makes the top read as a lid, not a flat ring.
           knob z 3-3.5    woodDark, 1 x 1 on the lid, 1 stud above the body's top: a raised dark knob.
           spout           paper, 1 wide (|y| < 0.5): an arm 1 stud out of the body's upper half (x 1.5..2.5,
                           z 2-2.5) with its tip turned up (x 2..2.5, z 2.5-3), the two blocks joined face to face; it
                           ends at x 2.5, 1 stud inside the table's edge.
           handle          woodDark, 1 x 1 x 1 on the -X side (x -2.5..-1.5, z 2-3), from the body's middle to the
                           lid's top, dark like the knob (a cream one read as a third cup); solid, no loop (rule 19).
                           A 0.5 x 1 x 0.5 woodDark cell over the body's rim (x -1.5..-1.0, z 2.5-3) joins its top
                           half to the lid, so no crack shows through between handle and lid.
  cups     z 1.5-2.5  paper, 1 x 1 x 1, each 1 stud in from both table edges: at x 1.5..2.5, y 2.5..3.5 and at
                      x -2.5..-1.5, y -3.5..-2.5, one by each seat, 1 stud or more clear of the pot.
  cushions z 0-0.5    blossomC, 2 (x) x 3 (y) flat zabuton on the lawn at x 3.5..5.5 and -5.5..-3.5, against the
                      table's ends (they touch its footprint; the top's edge stands 0.5 over them), so at 1:1 the
                      table and the seats read as one set.

FACING: the Tea group places the table at yaw 180 (ConfigB01 groups.Tea), so the pit sees the module's -Y side there,
while the tea pavilion (Biome01 north(), Art.place at the pavilion's frame, no turn) shows the +Y side to the pit. So
the set is point-symmetric about the vertical axis (cups, cushions, legs and table are the same after a 180-degree
turn); only the teapot's spout and handle swap screen sides, and the pot shows its profile from both +Y and -Y. Story
on the pit side either way: the teapot in profile with a cup in front of it, by the near seat.

Value steps under the flat light (Oklab L; deck capCalm 0.801): teapot and cups paper 0.960 (the lit story), cushions
blossomC 0.860 (calm pink, rule: no pop cubes, B01-16), table top wood 0.560 (the lit top of the dark parts), legs,
apron, knob and handle woodDark 0.436 (the deep underside, the ground contact and the pot's fittings). Rule 11 anchor,
measured with anchor_check.py --biome=1 after fix round 1: 69.4% of the drop-view outline is an anchor key
(wood 50.7%, woodDark 14.6%, paper 4.1%); the cushions' blossomC edge (30.6%) is not.

Why these numbers: rule 6 allows 15% of the top area smooth, and a top face is studded only where it is whole studs
both ways, so an odd pot (3) sits on an odd table (7 x 9) with whole-stud margins; the smooth tops are the pot's
corner cuts, the body's and the lid's half-stud rings and the spout (10%). The table is 7 x 9 so that a 3-wide pot
keeps 2 studs of bare top beside it and a cup fits 1 stud from both the pot and the edge (on 7 x 7 the cup would touch
the pot). The height is the rows' 3 plus the allowed 0.5: legs 1 + top 0.5 leave 2 studs for the pot (body 1, lid 0.5,
knob 0.5).

Rules: 276 triangles (budget 700); 4 tone meshes (cap 6): woodDark, wood, paper, blossomC; no new colours; smooth top
share 10%; 3 pieces, all on the ground (the table set and the two cushions), nothing floats; nothing thin or
see-through above z 1.6 (the spout and handle are solid blocks of the pot; the only gaps are under the table, below
z 1). Groups: GROUPS OK; in the Tea group the table keeps 3 studs or more from the BannerPole, both BambooFences and
the StoneLantern (as today's).

Design rounds (out/b01s/C/TeaTable/r1..r5, variants in var/; sheets r*/sheet_r*.jpg):
  1  a 7 x 7 table at z 2 (6 x 6 failed rule 6 first), a 3 x 3 x 1 pot with a pop knob, 3 x 3 cushions tucked under
     the table's ends: the pot, spout, handle and cups merged into one pale cross with a red dot (a cake with a
     cherry), and the tucked cushions read as wings of one long plank. A table with cut corners read the same.
  2  5 x 7 table at z 1.5 on legs only, a 3 x 3 x 1.5 square pot; cushions with a 1-stud gap, tucked, or a 7 x 5 table
     with cushions against its ends: the gap read as two seats (kept then); the square pot read as a cream box.
  3  the pot's corners cut 0.5 (kept: a round teapot); a squat 1-stud pot on a taller table with a flush apron (a
     pudding); pink (blossomA) against dark (woodDark) knob.
  4  woodDark knob (kept), an inset apron (kept), the cushions' corners cut 0.5 (a 2-wide cushion becomes a plus:
     dropped), plump two-tone cushions.
  5  plump 1-stud cushions (two pink layers read as a cake slice: dropped), flat 0.5 cushions (kept), the apron flush
     with the top's edge (a bench with a half-stud lawn slot: dropped).
  6  the voted version's views, normal and as placed.

Fix round 1 (2026-12-08; the panel's shared faults, out/b01s/C/judge/TALLY.md; work in out/b01s/C/TeaTable/fix1):
  1  teapot too big for the table and a donut or cake from above (3/3): the table grew from 5 x 7 to 7 x 9 so 2-3
     studs of bare top show round the 3 x 3 body; the body is 1 tall (was 1.5) under a 2 x 2 lid, and the dark knob
     stands on the lid 1 stud above the body's top, so the top steps up as body, lid, knob instead of a flat cream
     ring round a dark square.
  2  a cup hung over a corner (3/3): both cups now stand 1 stud in from both edges (they stood flush on the corners).
  3  the spout ran past the table's edge as loose offset cubes (3/3): now two blocks joined face to face, an arm and
     an upturned tip, ending 1 stud inside the edge; no handle seen (art): the handle is a 1 x 1 x 1 woodDark block
     (was a 1 x 1 x 0.5 cream lug), dark like the knob.
  4  cushions pulled in against the table's ends (they stood 1 stud off), so the set reads as one unit at 1:1.
  Rule 19 fix (2026-12-08, the coordinator's see-through scan, no design change): a 0.5-stud crack showed through
  between the handle's top half and the lid at x -1.25, z 2.5-3; one woodDark cell (x -1.5..-1.0, |y| < 0.5,
  z 2.5-3) fills it, the handle stays visible, slits.py says SLITS NONE (268 -> 276 triangles).
  Tried and not kept (fix1/f1/sheet_f1.jpg): an all-cream lid and knob (the lid step vanishes in the flat light; the
  pot reads as a cream dome); the table in the stone lantern's roof family (trimDark top, roof legs, apron and knob):
  it matches the lantern but turns the table rose-mauve, a hue change rather than one step, and no existing key lies
  one step from wood toward the set's plum-brown, so the wood stays. A cream 1 x 1 x 1 handle read as a third cup.

Faults that remain: the table is now the biggest shape (7 x 9) and at 1:1 the set reads first as a brown table with a
cream pot and pink sides; the cushions sit half under the top's edge, so from the drop camera they show as pink tabs
at the table's sides more than as separate seats; the cups are 1 x 1 x 1 cream cubes that read as cups only beside the
teapot; the spout is a half-stud arm; the handle is a dark block, not a loop (rule 19); the knob is still a dark
square on the cream from straight above; the cushions are flat one-tone tiles.

Colour keys wished for: a mid tea-green or a cup glaze (a cup's inside), nearest none used; a warm lacquer brown one
step from wood toward plum, nearest wood (trimDark is a whole hue step).

Axes: voxkit/Blender, X right, Y back (+Y = the pit side at yaw 0), Z up; origin = middle of the footprint on the
ground.
"""
import numpy as np

INDEX = 1
NAME = 'TeaTable'
BOUNDS = ((-6, 6), (-6, 6), (0, 4))
SETUP = dict(collide=[], shadow=True, budget=700, meshes=6)
COLOURS = {}

# the table (studs)
TABLE_HX, TABLE_HY = 3.5, 4.5   # the top's half widths (7 x 9: 2 studs of bare top beside the pot in x, 3 in y)
TOP = (1.0, 1.5)                # the lit top row
APRON = (0.5, 1.0, 0.5)         # (z0, z1, inset): a dark band under the top (None: no apron)
LEG = (0.0, 1.0)                # 1 x 1 legs flush at the corners
TOP_KEY, DARK = 'wood', 'woodDark'

# the teapot in the middle of the top, its spout along +X, its handle along -X (a profile from both +Y and -Y);
# heights over the table top
POT_HW = 1.5                    # body 3 x 3 ...
POT_NOTCH = 0.5                 # ... with its four corner columns cut by this (round in plan)
POT_H = 1.0                     # body height
LID_HW, LID_H = 1.0, 0.5        # a 2 x 2 lid on the body
KNOB_H = 0.5                    # a 1 x 1 knob on the lid
POT_KEY, LID_KEY, KNOB_KEY, HANDLE_KEY = 'paper', 'paper', 'woodDark', 'woodDark'
# spout and handle cells (x0, x1, dz0, dz1), |y| < 0.5: the spout an arm out of the body's upper half with its tip
# turned up (joined face to face), ending 1 stud inside the table's edge; the handle a 1 x 1 x 1 block from the body's
# middle to the lid's top, dark like the knob (a cream one read as a third cup beside the pot), with a 0.5 x 1 x 0.5
# cell over the body's rim joining its top half to the lid (rule 19 fix, 2026-12-08: without it a 0.5-stud crack
# between handle and lid showed through at x -1.25, z 2.5-3)
SPOUT = [(1.5, 2.5, 0.5, 1.0), (2.0, 2.5, 1.0, 1.5)]
HANDLE = [(-2.5, -1.5, 0.5, 1.5), (-1.5, -1.0, 1.0, 1.5)]

# two cups (x0, y0), 1 x 1 x CUP_H, each 1 stud in from the table's edges, point-symmetric so the set reads the same at
# yaw 0 and yaw 180
CUPS = [(1.5, 2.5), (-2.5, -3.5)]
CUP_H = 1.0
CUP_KEY = 'paper'

# two flat cushions on the lawn against the table's ends (x0, x1, y0, y1, key)
CUSHIONS = [(3.5, 5.5, -1.5, 1.5, 'blossomC'), (-5.5, -3.5, -1.5, 1.5, 'blossomC')]
CUSHION_H = 0.5


def build(g):
    X, Y, Z = g.X, g.Y, g.Z
    ax, ay = np.abs(X), np.abs(Y)

    def zb(z0, z1):
        return (Z > z0) & (Z < z1)

    # the table: legs, the dark apron, the lit top
    legs = (ax > TABLE_HX - 1) & (ax < TABLE_HX) & (ay > TABLE_HY - 1) & (ay < TABLE_HY)
    g.paint(legs & zb(*LEG), DARK)
    if APRON:
        z0, z1, inset = APRON
        g.paint((ax < TABLE_HX - inset) & (ay < TABLE_HY - inset) & zb(z0, z1), DARK)
    g.paint((ax < TABLE_HX) & (ay < TABLE_HY) & zb(*TOP), TOP_KEY)
    t = TOP[1]
    # the cushions on the lawn
    for x0, x1, y0, y1, key in CUSHIONS:
        g.box(x0, x1, y0, y1, 0, CUSHION_H, key)
    # the teapot: body, lid, knob, spout, handle
    body = (ax < POT_HW) & (ay < POT_HW)
    if POT_NOTCH:
        body &= ~((ax > POT_HW - POT_NOTCH) & (ay > POT_HW - POT_NOTCH))
    g.paint(body & zb(t, t + POT_H), POT_KEY)
    g.paint((ax < LID_HW) & (ay < LID_HW) & zb(t + POT_H, t + POT_H + LID_H), LID_KEY)
    top = t + POT_H + LID_H
    g.paint((ax < 0.5) & (ay < 0.5) & zb(top, top + KNOB_H), KNOB_KEY)
    for part, key in ((SPOUT, POT_KEY), (HANDLE, HANDLE_KEY)):
        for x0, x1, z0, z1 in part:
            g.paint((X > x0) & (X < x1) & (ay < 0.5) & zb(t + z0, t + z1), key)
    # the cups
    for x0, y0 in CUPS:
        g.box(x0, x0 + 1, y0, y0 + 1, t, t + CUP_H, CUP_KEY)
