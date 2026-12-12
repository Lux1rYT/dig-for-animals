"""BannerPole (biome 1, Blossom Valley), set batch A, 2026-12-07. Scratch candidate for props_b01/BannerPole.py.

Today's version (ConfigB01 kit rows: a woodDark 0.8 x 16 pole, a 4.4 arm, a roofLight 3.4 x 9 x 0.3 banner, a gold
strip under it) reads as a flat dark slab on a stick: one plum board with studs all over, no foot, nothing on its face,
the pole and the board the same dark. This one is a festival nobori: a wooden pole on a dark T-foot with a gold finial,
a crossbar, and under it a solid deep-magenta banner with a pale header band, a pale blossom with a gold heart on the
pit side and a gold fringe along its bottom.

Form, 5 x 1 x 16 studs (today's box 4 x 1 x 16; 0.5 over on each side in x only), bottom middle pivot, z in studs.
Voxkit axes: +Y the pit side; +X shows on the screen's LEFT from the drop camera, so the pole stands at the screen's
left as today's does:
  foot    z 0-1    woodDark, 3 x 1 (x -0.5..2.5), the pole in its middle: the dark ground row (no shadows in this
                   biome). Its top shows one whole stud each side of the pole, so it keeps its studs (a 2-wide foot
                   round a 1-wide pole leaves half-stud strips, smooth for rule 6).
  pole    z 1-15   wood, 1 x 1 (x 0.5..1.5): a mid brown, a value step over the foot and a hue apart from the banner.
  finial  z 15-16  gold, 1 x 1 x 1 on the pole: the lit top.
  bar     z 13-14  wood, 3 x 1 (x -2.5..0.5): the crossbar, from the pole to the banner's free edge.
  banner  z 4-13   the board: 3 wide (x -2.5..0.5), 1 stud thick, solid (rule 19), flush against the pole under the bar
                   (a nobori is laced to its pole). Painted through, so both faces carry the same pattern:
            header  z 11-13  blossomC, 2 studs: the lighter band, the banner's lit top row.
            body             blossomB, the deep magenta: dark enough to anchor, a hue apart from the brown pole.
            mark    z 7-10   blossomC disc 3 studs across (a half-stud circle, rows of 2/4/6/6/4/2 cells) with a gold
                             1 x 1 heart (z 8-9): the blossom, the story detail on the pit side (+Y).
            fringe  z 4-5    gold, the whole width: the tassel row.
  air     z 1-4 under the banner: 3 studs of bare pole, so the banner hangs (it is not a board on legs).
Silhouette from the drop camera: a tall pole with a gold tip, a flag hung from its upper half to one side, an inverted
T at its foot.

Value steps under the flat light (Oklab L; deck capCalm 0.801): finial gold 0.834 (lit top), bar and pole wood 0.560,
header blossomC 0.860 (light band), body blossomB 0.472 (dark), disc blossomC 0.860 round a gold heart, fringe gold
0.834, foot woodDark 0.436 (the darkest, on the ground): light and dark alternate down the prop, and the darkest value
is the ground row, not the top. Rule 11, measured (biome_v2/anchor_check.py --biome=1): 73.6% of the drop outline is an
anchor key (wood 46.4%, woodDark 16.8%, blossomB 10.3%); gold 19.3% and blossomC 7.1% are not.

Design rounds (2026-12-07; sheets out/b01s/A/BannerPole/r1..r4/rN_sheet.jpg; the variants in var/ run against
var/BannerPole_draft_options.py, the draft with every option):
  1  a 4-wide trimDark banner beside a pole at the box's edge on a 2 x 1 L-foot: (a) flat with a gold fringe,
     (b) roofLight body, (c) a swallowtail with gold tips, (d) a 3-wide banner with the bar 1 stud past it and a gold
     end cap. Every one beat today's, but the L-foot read as a boot, the swallowtail as two legs, and trimDark and
     roofLight merged with the woodDark pole.
  2  the T-foot (the pole in the middle of a 3-wide foot, so the banner is 3 wide) against the 4-wide banner on the
     L-foot; trimDark against blossomB; a 1-stud header and a bottom band framing a 2-stud blossom. Kept: the T-foot,
     blossomB (the banner parts from the pole by hue), the 2-stud header (at gfar165 1:1 a 1-stud header is a thin
     line), the 3-stud disc (the 2-stud one vanished at 1:1).
  3  a gold cap on the bar's end; a wood pole and bar on a woodDark foot against woodDark on rock. Kept: wood on a
     woodDark foot (the pole steps lighter than its foot, the bar top is no longer the darkest value); no cap (a 1 x 1
     gold speck at 1:1).
  4  a pointed gold end in place of the fringe (read as a drip), a 1 x 1 gold tassel under the fringe (a loose 1 x 1
     bit at range), a 1-stud header with the disc a stud higher (a thin line at 165). Kept: round 3's version.
  5  this module, rendered as it is (out/b01s/A/BannerPole/views, mine_vs_today.jpg).

Rules: rule 2 pivot bottom middle, box 5 x 1 x 16 (x -2.5..2.5, 0.5 over today's -2..2 each side; y and z as today);
rule 5 every part 1 stud or more (the pole 1 x 1, allowed); rule 6 smooth top share 0% (the only tops, the foot, the bar
and the finial, are whole studs); rule 9 nothing lighter than blossomC (no key lighter than blossomTop), shades go down;
rule 10 five tone meshes (cap 5: woodDark, wood, blossomB, blossomC, gold); rule 11 anchor 73.6%; rule 17 the mark faces
the pit; rule 19 a solid board, no hole, nothing thin above z 1.6 but the allowed 1 x 1 pole; 142 triangles (budget
400). Groups: GROUPS OK; in Tea the BannerPole stands 3 studs or more (the checker's limit) from the TeaTable, both
BambooFences and the StoneLantern.

Faults that remain: the disc is as wide as the banner (3 studs on a 3-stud board), so its middle rows touch both edges,
and at 6 cells across it is a stepped rosette, not a five-petal blossom; the banner is 3 wide, narrower than today's 3.4
(the box's 5 studs hold the 3-wide foot round the pole and the banner beside it), and the bar cannot run past it (the box
ends at its free edge), so "hung from a crossbar" reads from the bar's brown over the pale header, not from the outline;
the board is studded like the rest of the kit, so close up it reads as a studded panel more than cloth; three of the
gold pieces are small (the 1 x 1 finial and heart); the foot is only 1 stud deep (the box), a thin T in gyaw and gthree;
the fringe is a light row at the bottom of the banner, not a deep one; blossomB over a large flat face will be strongly
saturated under the game's grade (+0.22), not seen in these renders.

Axes: voxkit/Blender, X right, Y back (+Y = the pit side, where the camera is), Z up; origin = middle of the footprint
on the ground.
"""
import numpy as np

INDEX = 1
NAME = 'BannerPole'
BOUNDS = ((-3, 3), (-1, 1), (0, 17))
SETUP = dict(collide=[], shadow=True, budget=400, meshes=5)
COLOURS = {}                    # existing ConfigB01 keys only

WOOD = 'wood'                   # the pole and the crossbar
FOOT_KEY = 'woodDark'           # the dark ground foot
BODY = 'blossomB'               # the banner's body
LIGHT = 'blossomC'              # the banner's header band and its blossom
GOLD = 'gold'                   # finial, fringe, the blossom's heart

DEPTH = (-0.5, 0.5)             # y: the whole prop is one stud deep (today's box)
# boxes (x0, x1, z0, z1), studs
FOOT = (-0.5, 2.5, 0.0, 1.0)    # 3 wide, the pole in its middle: the dark ground row, one whole stud each side
POLE = (0.5, 1.5, 1.0, 15.0)    # 1 x 1
FINIAL = (0.5, 1.5, 15.0, 16.0)  # gold knob on the pole
BAR = (-2.5, 0.5, 13.0, 14.0)   # the crossbar, from the pole to the banner's free edge
BANNER = (-2.5, 0.5, 4.0, 13.0)  # the board, 3 wide, flush against the pole, hung from the bar
HEADER = (11.0, 13.0)           # blossomC band under the bar
FRINGE = (4.0, 5.0)             # gold band along the bottom
MARK = (-1.0, 8.5, 1.45)        # blossomC disc (centre x, centre z, radius): 3 studs across, x -2.5..0.5, z 7..10
HEART = (-1.5, -0.5, 8.0, 9.0)  # gold 1 x 1 heart in the disc's middle


def build(g):
    X, Y, Z = g.X, g.Y, g.Z
    deep = (Y > DEPTH[0]) & (Y < DEPTH[1])

    def box(b):
        x0, x1, z0, z1 = b
        return deep & (X > x0) & (X < x1) & (Z > z0) & (Z < z1)

    # the stand: foot, pole, finial, crossbar
    g.paint(box(FOOT), FOOT_KEY)
    g.paint(box(POLE), WOOD)
    g.paint(box(FINIAL), GOLD)
    g.paint(box(BAR), WOOD)
    # the banner: body, header band, fringe, then the blossom and its heart on top
    banner = box(BANNER)
    g.paint(banner, BODY)
    g.paint(banner & (Z > HEADER[0]) & (Z < HEADER[1]), LIGHT)
    g.paint(banner & (Z > FRINGE[0]) & (Z < FRINGE[1]), GOLD)
    mx, mz, r = MARK
    g.paint(banner & ((X - mx) ** 2 + (Z - mz) ** 2 < r * r), LIGHT)
    g.paint(box(HEART), GOLD)
