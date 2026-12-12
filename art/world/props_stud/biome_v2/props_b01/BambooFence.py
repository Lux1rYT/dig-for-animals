"""FIX ROUND 2 (coordinator, 2026-12-08), from the voted redesign (out/b01s/C/judge3/b01sCr, which beat fix 1 3-0 in
C/judge4): two changes only, for the faults all three fix-check judges named in the voted version.
- Rails roof (plum, L* 33) -> leadUnder (the set's berry pink, L* 50): plum sat on the rope gaps' value (L* 38), so at
  1:1 rails and gaps merged into one dark grid; berry pink sits halfway between rope and moss (74) and stays a pink rail.
- Node rings removed (NODES = {}): the ledgeShade rings read as grey-olive dirt patches (3 of 3 judges) and vanish at
  1:1; rope rings join the rope grooves into dark blocks and cap rings read as pale patches (variants f2b, f2c in
  C/BambooFence/fix2, rendered beside this one as placed). 418 triangles (moss 138, rope 130, leadUnder 92, cap 58),
  4 tone meshes, 0 new colours, CHECK OK, SLITS NONE. Everything below is the voted version's own text.

BambooFence (biome 1, Blossom Valley), set batch C, redesign round (2026-12-08): a solid bamboo panel, grooved.

ConfigB01 places it at yaw 180 twice in Tea and yaw 160 in PondSide, so the pit sees the -Y face; both faces carry
the same canes, grooves and nodes, and the rails run across the pit face (on the back they show in the grooves, as
a rail tied on the far side). The voted version (out/b01s/C/judge/b01sC) lost 2-1 to today's open picket as a
two-green checkerboard crate with no node rings, overhanging rails and a dark base strip; this redo answers those.

The form:
1. Five canes, 1 wide x 2 deep (x -3 .. 3 on a 1.5 pitch, y -1 .. 1), standing in a solid panel: between each two
   canes a 0.5-wide vertical groove on both faces, cut back to a 0.5-thick web (y -0.5 .. 0). The grooves are 0.5
   deep on the -Y (pit) face and 1.0 deep on the +Y face. No hole and no crack anywhere: the web runs from the
   ground up to the lower neighbour's top at every groove.
2. One green family stepped by height: a cap top row (L 0.851, the cut cane ends, studded 1 x 2 tops), moss cane
   sides (0.764), a rope ground row (0.461, z 0 .. 0.5). The grooves' web is rope too: the crevice colour.
3. The tops step 4.0, 5.5, 4.5, 5.5, 4.0 (x -3 .. 3). Each cane end steps up from its neighbour's top; the web's
   rope top sits flush with the lower cap, a dark seam between the lit cut ends.
4. Two rails in roof (the set's plum, 0.429), 0.5 tall at z 1.5 .. 2.0 and 3.0 .. 3.5, flush with the pit face:
   the front half of each cane (y -1 .. 0) and the web across every groove, ending at the end canes
   (x -3.5 .. 3.5): no overhang.
5. One node ring per cane, 0.5 tall, in ledgeShade (0.627, a darker grey-green), staggered at z 1.0, 3.5, 2.0, 3.5,
   2.5 (x -3 .. 3). Each sits against a rail, which reads as the node the rail is tied above or below.

Why it is built this way (measured, check_prop and the renders):
- Grooves on both faces of a 1-deep panel leave nothing between them, so the canes are 2 deep. The web is 0.5
  thick, not 1: its tops are 0.5 wide and smooth, and a 1-deep web puts 16.7% of the top area smooth (rule 6 allows
  15%); the 0.5 web gives 9%. So the grooves are 0.5 deep on the pit face and 1.0 deep on the back.
- Relief alone does not read in this light (flat ambient, no shadows): round 1's moss-floored grooves (ra) left
  the panel one green slab in gdrop and gstop. Rule 9 says crevices as colour, so the groove floor is rope. The
  canes then read as separate rounded posts, and their tops still step.
- The 5th tone mesh is the node colour. Rope nodes join the rope grooves into dark horizontal rungs, and vine
  nodes (0.687, 0.077 under moss) vanish at gdrop (round 2, r2b). ledgeShade is the darkest existing green that is
  still clearly lighter than rope. Meshes: cap, moss, ledgeShade, rope, roof.
- Rule 19 fix (coordinator's see-through scan, 2026-12-08): the first final stopped the web 1 stud under the lower
  neighbour's top and left 0.5 cracks you could see through between the cane ends (x +-0.75 and +-2.25, z 3.75 and
  4.25). The web now rises to the lower neighbour's top (slits.py: SLITS NONE). That splits each groove side of the
  2-deep canes into a front and a back strip up its full height, which costs faces, not saves them: 536 triangles
  with full rail rings. So the rails are the front half of each cane, not a ring; the back strips and the back
  faces lose their rail bands (486). The nodes stay full rings.
- The nodes sit against the rails because each free moss band costs about 16 triangles.
- No blossom-pink tie knot: it would be a 6th mesh, and the brief allows 5 only for a node or rail colour.

Numbers: 486 triangles (budget 500; check_prop: moss 150, rope 130, ledgeShade 56, roof 92, cap 58; 44 studded
quads, 199 smooth-for-size), 5 tone meshes (cap 5), 0 new colours, smooth top share 9%, 1 piece. Box x -3.5 .. 3.5,
y -1 .. 1, z 0 .. 5.5 (today's -3.5 .. 3.5, -0.5 .. 0.5, 0 .. 5: within the 0.5 tolerance; the depth is the 2-deep
canes). Studs on every face that is whole studs both ways (the voxkit default, by the owner's decision of
2026-12-07): the cap tops, the 1-stud moss cells on the cane faces and the 2-stud cane sides above the lower neighbour; the 0.5
bands (ground, rails, nodes, caps' sides) are smooth by size.
Anchor (rule 11, anchor_check, biome 1): 38.2% of the drop-view outline (rope 35.8%, ledgeShade 2.3%; the cap tops
41.5% and the moss 20.3% are not anchors), with no rail overhang.

Rounds (redo, as placed with asplaced_views.py --turn=180, each against today's in the same run):
1. ra relief only (moss grooves, rope nodes): one slab. rb/rc/rd rope grooves with vine or ledgeShade nodes, open
   foot slits or solid: the canes separate; rd over budget with a 0.5 web drop.
2. r2a rails as rings on the canes only (452 tris): the rails break at every groove into a plum-and-rope plaid.
   r2b rails carried across the web, vine nodes: the fence reads, the nodes do not. r2c = r2b with ledgeShade
   nodes: chosen.
3. The final as-placed run and the Mine/Today sheet (out/b01s/C/BambooFence/redo/final, before the rule 19 fix).
Then the rule 19 fix above, checked with previews (redo/preview/c1_front.png, c1_back.png), not re-rendered.

Faults that remain:
- It is still a closed wall, 2 deep, so in gthree and grey it is a block of five posts, heavier than today's
  airy picket; rule 19 and the solid-panel brief rule out the gaps that make today's light.
- At 1:1 (gfar100, gfar165) it is a dark green grid (rope grooves x plum rails) under light cane tops: it reads as
  a fence more than a crate, but darker than today's, and the nodes are lost at that size.
- The rails on the web sit 0.5 behind the cane faces on the pit side, so at a high camera they jog a little at
  each groove. On the back the canes carry no rail: the rail shows only as plum squares in the grooves, and on the
  end canes' outer sides it stops halfway back.
- Every node touches a rail, so on the end canes a node and a rail read as one 1-stud dark band.
- No pink: the optional tie knot needs a 6th mesh.
"""
import numpy as np

INDEX = 1
NAME = 'BambooFence'
BOUNDS = ((-4.5, 4.5), (-1.5, 1.5), (0, 6))
SETUP = dict(collide=[], shadow=True, budget=500, meshes=5)
COLOURS = {}

TOP, BODY, GROUND_KEY, CREVICE, RAIL, NODE = 'cap', 'moss', 'rope', 'rope', 'leadUnder', 'rope'

CANES = [(-3.0, 4.0), (-1.5, 5.5), (0.0, 4.5), (1.5, 5.5), (3.0, 4.0)]   # (x centre, top z); 1 wide
CANE_Y = (-1.0, 1.0)             # 2 deep, so both faces can be grooved
WEB_Y = (-0.5, 0.0)              # the groove floor: 0.5 behind the -Y (pit) face, 1.0 behind the +Y face
CAP = 0.5                        # the lit cut end of each cane
GROUND = 0.5                     # the dark ground row
RAILS = [(1.5, 2.0), (3.0, 3.5)] # flush with the pit face, carried across every groove on the web
RAIL_Y = (-1.0, 0.0)             # on each cane the rail is the front half, from the pit face back to the web
NODES = {}   # cane index: node ring bottoms (0.5 tall), staggered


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
            g.paint(inside(xs, RAIL_Y, (z0, z1)), RAIL)
        g.paint(inside(xs, CANE_Y, (top - CAP, top)), TOP)
    for (xa, ta), (xb, tb) in zip(CANES, CANES[1:]):
        xs = (xa + 0.5, xb - 0.5)
        # the web rises to the lower neighbour's top: no see-through crack between the cane ends (rule 19)
        g.paint(inside(xs, WEB_Y, (0, min(ta, tb))), CREVICE)
        for z0, z1 in RAILS:
            g.paint(inside(xs, WEB_Y, (z0, z1)), RAIL)
