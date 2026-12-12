"""BambooFence (biome 1, Blossom Valley), set batch C, fix round 1 (2026-12-08): a solid bamboo screen, grooved.

ConfigB01 places it at yaw 180 twice in Tea and yaw 160 in PondSide, so the pit sees the -Y face; both faces carry
the same canes, grooves, node rings and rail. The redesign (after its rule 19 crack fix, frozen in
out/b01s/C/judge3/b01sCr) beat today's fence 2-1; this fix round answers the panel's shared faults: the near-black
web (3/3), the muddy, uneven node bands butting the rails (3/3), the purple-ribbon rails (player, art) and the
battlement top (player).

The form:
1. Five canes, 1 wide x 2 deep (x -3 .. 3 on a 1.5 pitch, y -1 .. 1), in a solid panel: between each two canes a
   0.5-wide vertical groove on both faces, cut back to a 0.5-thick web (y -0.5 .. 0), 0.5 deep on the -Y (pit) face
   and 1.0 deep on the back. The web runs from the ground up to the lower neighbour's top at every groove: no hole,
   no crack (rule 19; slits.py SLITS NONE).
2. One green family stepped by height: cap tops (L 0.851, the cut cane ends, studded 1 x 2), moss cane sides
   (0.764), a rope ground row (0.461, z 0 .. 0.5). The web and groove floors are ledgeShade (0.627): one clear step
   under the moss, so the grooves read as shade lines between the canes, not black slots.
3. The tops rise in a gentle arc, 4.5, 5.0, 5.5, 5.0, 4.5 (x -3 .. 3): each cane end steps 0.5 up from the
   next one towards the middle, no tall-short-tall. Box z stays 0 .. 5.5.
4. One rail in trunkA (0.474, hue 30: the set's rose-brown, the blossom trees' trunk colour), 0.5 tall at
   z 2.5 .. 3.0, a ring round every cane (both faces) and across every groove on the web, ending at the end canes
   (x -3.5 .. 3.5), where it wraps the end canes' outer sides as the lashing.
5. One rope node ring per cane, 0.5 tall, alternating two heights: z 1.5 on the end canes and the middle one
   (x -3, 0, 3) and z 3.5 on the other two (x -1.5, 1.5). Each node is 0.5 clear of the rail and of the cap (1.0 clear of the ground row).

What changed from the voted version, per fix:
- Fix 1, the dark web: web and groove floors rope -> ledgeShade. Tried: ledgeShade only (the brief's own pick; vine
  at 0.687 is only 0.077 under moss, and in round 2 of the redesign it vanished at gdrop).
- Fix 2, node rings: ledgeShade bands at five heights (1.0, 3.5, 2.0, 3.5, 2.5), each touching a rail -> one rope
  ring per cane at two alternating heights, clear of the rail. Keys tried: rope (fa, fb: kept; with the lighter web it
  is the darkest green and does not merge with the grooves) and cap, light rings (fc: they read as more stripes of
  the cap, not as nodes, and the brief asks for a darker ring).
- Fix 3, rails: roof (hue 350, plum) -> trunkA (hue 30, rose-brown). Tried trunkA (fa) and trimDark (fb, 0.529,
  hue 1: it reads as a pink-rose ribbon); trunkA reads as a warm rope or cane rail. The lower rail is gone: one rail at
  2.5 .. 3.0, wrapped round both end canes, still reads as a lashed fence; two rails left no height for a node ring
  0.5 clear of both.
- Fix 4, top: 4.0, 5.5, 4.5, 5.5, 4.0 -> 4.5, 5.0, 5.5, 5.0, 4.5.
- Family tie (pink or paper): not added. The five meshes are cap, moss, ledgeShade (web), rope (nodes and ground)
  and trunkA (rail); fix 2 makes no colour redundant (the old node colour, ledgeShade, became the web). fc freed a
  slot by painting the ground row in ledgeShade and the nodes in cap, and put blossomA on the rail where it wraps the
  end canes: the pink ties read, but the light nodes broke fix 2 and the ground row lost its dark step. The rose-brown
  rail is the warm tie to the set (the blossom trees' trunks) instead.

Why the geometry is as it is (measured): grooves on both faces of a 1-deep panel leave nothing between them, so the
canes are 2 deep; a 1-deep web's 0.5-wide tops put 16.7% of the top area smooth (rule 6 allows 15%), the 0.5 web
gives 9%. Relief alone does not read in this shadowless light (the redesign's round 1), so the groove floor carries
a colour step (rule 9: crevices as colour), now a mid one.

Numbers: 468 triangles (budget 500; check_prop: moss 168, rope 122, trunkA 72, cap 58, ledgeShade 48; 42 studded
quads, 192 smooth-for-size), 5 tone meshes (cap 5), 0 new colours, smooth top share 9%, 1 piece. Box x -3.5 .. 3.5,
y -1 .. 1, z 0 .. 5.5 (today's -3.5 .. 3.5, -0.5 .. 0.5, 0 .. 5: within the 0.5 tolerance). Studs on every face that
is whole studs both ways (the voxkit default, by the owner's rule of 2026-12-07); the 0.5 bands are smooth by size.
Anchor (rule 11, anchor_check, biome 1): 43.6% of the drop-view outline (rope 32.1%, ledgeShade 8.9%, trunkA 2.6%;
the cap tops 39.2% and the moss 17.2% are not anchors).

Rounds: redesign 1-3 (out/b01s/C/BambooFence/redo), the rule 19 crack fix (checked with previews), then fix round 1:
render 1 (fix1/r1/r1_sheet.jpg) fa / fb / fc against the voted version, render 2 the fixed-vs-voted sheet.

Faults that remain:
- Still a closed wall, 2 deep: in gthree and grey a block of five posts, not an open fence (rule 19 and the solid
  panel brief rule out gaps).
- The groove floors sit 0.5 behind the pit face, so the sil and the drop view show small notches between the cane
  feet, and the rail jogs a little at each groove from a high camera.
- The node rhythm (low, high, low, high, low) reads at gdrop as a zigzag of dark rings; at 1:1 the nodes merge into
  a dark speckle under the rail.
- No pink or cream (see the family tie above).
"""
import numpy as np

INDEX = 1
NAME = 'BambooFence'
BOUNDS = ((-4.5, 4.5), (-1.5, 1.5), (0, 6))
SETUP = dict(collide=[], shadow=True, budget=500, meshes=5)
COLOURS = {}

TOP, BODY, GROUND_KEY, CREVICE, RAIL, NODE = 'cap', 'moss', 'rope', 'ledgeShade', 'trunkA', 'rope'

CANES = [(-3.0, 4.5), (-1.5, 5.0), (0.0, 5.5), (1.5, 5.0), (3.0, 4.5)]   # (x centre, top z); 1 wide, a gentle arc
CANE_Y = (-1.0, 1.0)             # 2 deep, so both faces can be grooved
WEB_Y = (-0.5, 0.0)              # the groove floor: 0.5 behind the -Y (pit) face, 1.0 behind the +Y face
CAP = 0.5                        # the lit cut end of each cane
GROUND = 0.5                     # the dark ground row
RAILS = [(2.5, 3.0)]             # one rail: a ring round every cane, carried across every groove on the web
NODES = {0: [1.5], 1: [3.5], 2: [1.5], 3: [3.5], 4: [1.5]}   # cane index: node ring bottom (0.5 tall), alternating


def build(g):
    X, Y, Z = g.X, g.Y, g.Z

    def inside(x, y, z):
        return (X > x[0]) & (X < x[1]) & (Y > y[0]) & (Y < y[1]) & (Z > z[0]) & (Z < z[1])

    for i, (xc, top) in enumerate(CANES):
        xs = (xc - 0.5, xc + 0.5)
        g.paint(inside(xs, CANE_Y, (0, top)), BODY)
        g.paint(inside(xs, CANE_Y, (0, GROUND)), GROUND_KEY)
        for z0 in NODES.get(i, []):
            g.paint(inside(xs, CANE_Y, (z0, z0 + 0.5)), NODE)
        for z0, z1 in RAILS:
            g.paint(inside(xs, CANE_Y, (z0, z1)), RAIL)
        g.paint(inside(xs, CANE_Y, (top - CAP, top)), TOP)
    for (xa, ta), (xb, tb) in zip(CANES, CANES[1:]):
        xs = (xa + 0.5, xb - 0.5)
        # the web rises to the lower neighbour's top: no see-through crack between the cane ends (rule 19)
        g.paint(inside(xs, WEB_Y, (0, min(ta, tb))), CREVICE)
        for z0, z1 in RAILS:
            g.paint(inside(xs, WEB_Y, (z0, z1)), RAIL)
