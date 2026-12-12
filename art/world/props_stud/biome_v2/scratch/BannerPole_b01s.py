"""BannerPole (biome 1, Blossom Valley), set batch A, 2026-12-07, fix round 1 2026-12-08. Scratch candidate for
props_b01/BannerPole.py.

Today's version (ConfigB01 kit rows: a woodDark 0.8 x 16 pole, a 4.4 arm, a roofLight 3.4 x 9 x 0.3 banner, a gold
strip under it) reads as a flat dark slab on a stick. This one is a festival nobori: a wooden pole on a dark stone-like
foot with a gold finial, a dark crossbar with a gold end cap, and under it a solid rose-plum banner with a pale header
band, a pale five-petal blossom with a gold heart on the pit side and a gold fringe along its bottom.

Form, 5 x 2 x 16 studs (today's box 4 x 1 x 16; 0.5 over on each side in x and y), bottom middle pivot, z in studs.
Voxkit axes: +Y the pit side; +X shows on the screen's LEFT from the drop camera, so the pole stands at the screen's
left as today's does:
  foot    z 0-1    woodDark, 3 x 2 (x -0.5..2.5, y -1..1), the pole in its middle across x: the dark ground row (no
                   shadows in this biome), one step darker than the pole. Its top shows a 3 x 1 strip in front of the
                   pole and one stud each side behind it, all whole studs, so it keeps its studs (rule 6).
  pole    z 1-15   wood, 1 x 1 (x 0.5..1.5, y -1..0): set in the back half, behind the banner's pole-side column, as a
                   nobori's sleeve wraps its pole. It shows for 3 studs under the banner and 1 stud over the bar from
                   the drop camera, and its whole length beside the banner in gyaw and gthree.
  finial  z 15-16  gold, 1 x 1 x 1 on the pole: the lit top.
  bar     z 13-14  woodDark, 4 x 1 (x -2.5..1.5, y 0..1), fixed to the pole's front face; its free end (x -2.5..-1.5)
                   is a gold 1 x 1 cap. A tone apart from the wood pole, so bar and pole no longer merge.
  banner  z 4-13   the board: 4 wide (x -2.5..1.5), 1 stud thick (y 0..1, the pit-side half), solid (rule 19), hung
                   from the bar. Painted through, so both faces carry the same pattern:
            header  z 11-13  blossomC, 2 studs: the lighter band, the banner's lit top row.
            field            roofLight, a rose plum from the stone lantern's roof family.
            blossom z 5.5-9.5  blossomC, 8 x 8 half-stud cells (4 x 4 studs, the banner's full width; map in FLOWER):
                             two petals up with a notch between them, two side petals, one petal down, with a gold
                             1 x 1 heart (x -1..0, z 7..8). The story detail on the pit side (+Y).
            fringe  z 4-5    gold, the whole width: the tassel row.
Silhouette from the drop camera: a 4-wide banner with a gold-capped bar, the pole showing above the bar and under the
banner down to a 3-wide dark foot; from gyaw and gthree, a pole with the banner hung beside it on a 3 x 2 base.

Value steps under the flat light (Oklab L; deck capCalm 0.801): finial and cap gold 0.834 (lit), bar woodDark 0.436,
header blossomC 0.860 (light band), field roofLight 0.471 (dark), blossom blossomC 0.860 round a gold heart, fringe gold
0.834, pole wood 0.560, foot woodDark 0.436 (the dark ground row). Rule 11, measured (biome_v2/anchor_check.py
--biome=1): see the numbers under Rules.

Design rounds (2026-12-07; sheets out/b01s/A/BannerPole/r1..r4/rN_sheet.jpg; variants in var/ against
var/BannerPole_draft_options.py): 1 a 4-wide trimDark banner on an L-foot (the L read as a boot, a swallowtail as two
legs); 2 a T-foot with a 3-wide banner, blossomB field, 2-stud header, 3-stud disc; 3 wood pole on a woodDark foot; 4
pointed and tasselled ends (a drip, a loose bit). The 3-wide blossomB version won the blind vote 3-0 (8-3, 8-3, 8-4).

Fix round 1 (2026-12-08; the judges' faults: the T foot reads as a sign stand or a loose plank that would tip over;
the crest is a plus or diamond and a pink smudge at 1:1; the magenta field is hotter than any approved maroon; the pole
and the crossbar merge into one brown). Sheets out/b01s/A/BannerPole/f1, f2 (fN_sheet.jpg); variants var/BannerPole_f*
against var/BannerPole_fix_options.py; blossom shapes tried first as flat previews:
  blossom  at 8 cells across, shapes with one petal up read as a little person (head, arms, legs); two petals up and
           one down (FLOWER) read most as a blossom. A 3-wide banner leaves 6 cells, too few for five petals, so the
           banner is 4 wide.
  F1  the pole behind the banner's edge on a centred 3 x 2 foot, the 8-cell blossom; (a) trimDark field, woodDark bar
      with a gold cap, (b) wood bar with the cap, (c) roofLight field, (d) a 2-tall foot. Kept: the layout, the woodDark
      bar with the cap (the wood bar still merged with the pole), roofLight (trimDark made the whole banner pink at 1:1,
      the blossom melted into it), the 1-tall foot (2 tall read as a chunky block).
  F2  (a) F1c against the pole beside a 4-wide banner, which keeps the pole's line in gdrop but puts the foot off the
      pole's middle (the box ends 1 stud past the pole): (b) 3 x 2 and (c) 2 x 2 feet read as an L or a boot with the
      pole on its corner in gyaw and gthree. Kept: (a).
  F3  this module, rendered as it is (out/b01s/A/BannerPole/views, mine_vs_today.jpg).
Why the pole stands behind the banner's edge: the box is 5 studs wide. A 4-wide banner beside a 1-wide pole puts the
pole at the box's edge, where no foot can be centred under it; a centred 3-wide foot beside the banner leaves 3 studs
for the banner and 6 cells for the blossom. With the pole behind the banner's pole-side column, the banner is 4 wide
and the foot is centred.

Rules: rule 2 pivot bottom middle, box 5 x 2 x 16 (x -2.5..2.5, y -1..1: 0.5 over today's box on each side; z as
today); rule 5 every part 1 stud or more (the pole 1 x 1, allowed; the blossom's half-stud cells are painted on the
board, not parts); rule 6 smooth top share 0% (the only tops, the foot, the bar, the cap and the finial, are whole
studs); studs on every whole-stud face (the owner's rule), so the field and the header are studded and the blossom's
half-stud cells are smooth; rule 9 nothing lighter than blossomC, shades go down; rule 10 five tone meshes (cap 5:
woodDark, wood, roofLight, blossomC, gold); rule 11 anchor 56.7% of the drop outline (woodDark 29.5%, roofLight 18.3%,
wood 8.9%; gold 27.6% and blossomC 15.7% are not anchors; the voted version had 73.6%); rule 17 the blossom faces the pit; rule 19 a solid board, no
hole, nothing thin above z 1.6 but the allowed 1 x 1 pole; 194 triangles (budget 400). Groups: GROUPS OK; in Tea the
BannerPole stands 3 studs or more (the checker's limit) from the TeaTable, both BambooFences and the StoneLantern.

Faults that remain: from the drop camera the banner hides the pole between z 4 and 13, so the pole shows as a stub over
the bar and a post under the banner: there it reads more as a banner on a post than the voted flag beside a pole (the
pole's line shows in gyaw and gthree); the foot is centred on the pole, so it stands 1 stud out past the banner's pole
side; at 8 cells the five petals are lobes with 1-cell notches, a blossom close up and at 1:1 a pale rosette with a gold
dot, not five separate petals, and the side petals touch both banner edges; the blossom's half-stud cells are smooth
in a studded field; the bar's top is woodDark, the darkest key, at the banner's top (the cap and the finial over it are
gold); the finial, the cap and the heart are 1 x 1 gold pieces; the pole shows only 1 stud over the bar.

Axes: voxkit/Blender, X right, Y back (+Y = the pit side, where the camera is), Z up; origin = middle of the footprint
on the ground.
"""
import numpy as np

INDEX = 1
NAME = 'BannerPole'
BOUNDS = ((-3, 3), (-1.5, 1.5), (0, 17))
SETUP = dict(collide=[], shadow=True, budget=400, meshes=5)
COLOURS = {}                    # existing ConfigB01 keys only

WOOD = 'wood'                   # the pole
DARK = 'woodDark'               # the foot (dark ground row) and the crossbar
BODY = 'roofLight'              # the banner's field
LIGHT = 'blossomC'              # the banner's header band and its blossom
GOLD = 'gold'                   # finial, the bar's end cap, the blossom's heart, the fringe

# boxes (x0, x1, y0, y1, z0, z1), studs
FOOT = (-0.5, 2.5, -1.0, 1.0, 0.0, 1.0)     # 3 x 2, the pole in its middle across x
POLE = (0.5, 1.5, -1.0, 0.0, 1.0, 15.0)     # 1 x 1, behind the banner's pole-side column
FINIAL = (0.5, 1.5, -1.0, 0.0, 15.0, 16.0)  # gold knob on the pole
BAR = (-2.5, 1.5, 0.0, 1.0, 13.0, 14.0)     # the crossbar, on the pole's front face
BAR_CAP = (-2.5, -1.5)                      # x: the gold cap on the bar's free end
BANNER = (-2.5, 1.5, 0.0, 1.0, 4.0, 13.0)   # the board, 4 wide, in the pit-side half
HEADER = (11.0, 13.0)                       # z: blossomC band under the bar
FRINGE = (4.0, 5.0)                         # z: gold band along the bottom
# the blossom on half-stud cells, top row first: '#' blossomC, 'o' gold heart (a whole stud: x -1..0, z 7..8)
FLOWER = ('.##..##.',
          '########',
          '.######.',
          '.##oo##.',
          '###oo###',
          '########',
          '..####..',
          '...##...')
FLOWER_AT = (-2.5, 9.5)                     # x of its left edge, z of its top


def build(g):
    X, Y, Z = g.X, g.Y, g.Z

    def box(b):
        x0, x1, y0, y1, z0, z1 = b
        return (X > x0) & (X < x1) & (Y > y0) & (Y < y1) & (Z > z0) & (Z < z1)

    # the stand: foot, pole, finial, crossbar with its gold end cap
    g.paint(box(FOOT), DARK)
    g.paint(box(POLE), WOOD)
    g.paint(box(FINIAL), GOLD)
    g.paint(box(BAR), DARK)
    g.paint(box((BAR_CAP[0], BAR_CAP[1]) + BAR[2:]), GOLD)
    # the banner: field, header band, fringe, then the blossom and its heart cell by cell
    banner = box(BANNER)
    g.paint(banner, BODY)
    g.paint(banner & (Z > HEADER[0]) & (Z < HEADER[1]), LIGHT)
    g.paint(banner & (Z > FRINGE[0]) & (Z < FRINGE[1]), GOLD)
    x0, ztop = FLOWER_AT
    for r, row in enumerate(FLOWER):
        for c, ch in enumerate(row):
            if ch == '.':
                continue
            cx, cz = x0 + 0.5 * c + 0.25, ztop - 0.5 * r - 0.25
            cell = banner & (np.abs(X - cx) < 0.1) & (np.abs(Z - cz) < 0.1)
            g.paint(cell, GOLD if ch == 'o' else LIGHT)
