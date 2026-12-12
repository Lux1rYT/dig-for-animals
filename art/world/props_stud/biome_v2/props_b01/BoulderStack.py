"""BoulderStack (biome 1, Blossom Valley), set round b01s, batch B. Scratch candidate for props_b01/BoulderStack.py.
Voted 3-0 over today's rows (out/b01s/B/judge, frozen copy b01sB/), then FIX ROUND 1 (2026-12-08, this version) on the
faults 2-3 judges named; out dir out/b01s/B/BoulderStack/fix1 (fix_vs_voted.jpg, asplaced_fix_vs_voted.jpg).

Today's rows read as stacked pale sugar cubes with a green lid. This is a big weathered boulder with a smaller stone
sitting in one corner of it and a moss cap on top: each stone one mid tone on its sides, lit (stone) on its exposed
top faces, the dark (rock) only in the ground row. ConfigB01 places it at yaw 110, 160, 200 and 250 (never 0), so the
pit mostly sees its -Y face and its sides: the boulder's lit ledge shows on -Y and +X, the moss reads from every side.

Form, x -3.5..3.5, y -2.5..2.5, z 0..7 (today's rows box x -3..5, y -2..2, z 0..7; within 0.5), bottom-middle pivot,
whole-stud columns on the integer lattice (plans in LAYERS: rows y = -2 (back) .. +2 (pit side), columns x = +4
(screen left from +Y) .. -3), z in studs:
  boulder  z 0-1  rock, 7 x 5 rounded (rows 5,7,7,7,5), set back half a stud by build(): the dark ground row.
           z 1-2  rockLight, 7 x 5 rounded: the body (one mid tone all round).
           z 2-3  rockLight, the domed top layer (rows 3,6,6,6,4): one stud in on +X (a ledge, the shoulder seen at
                  yaw 110) and at the back corners; straight up on -X and +Y, where the top stone stands.
           z 3-3.5 stone, a half-stud lit plate on the boulder's top wherever the top stone leaves it bare: a band
                  in front of the stone on -Y (x 1..-1), on +X (x 2..1), and single cells at (-3,-1) and (1,2).
  stone    x 1..-3, y -1..2 (rows 3,5,5,3), in the boulder's -X +Y corner: z 3-5 stoneDark (one step lighter than
           the boulder's rockLight), a rounded top layer z 5-6 (stoneDark) with half-stud stone plates on the two cells
           it steps in from, and a lit plate z 6-6.5 (stone) on its top where the moss leaves it bare (the +Y -X rim).
  moss     a cap plate z 6-6.5 over 9 cells of the stone's top (about 3 x 3: y -1 x 0..-1, y 0 x 1..-2, y 1 x 1..-1),
           a 2 x 2 lump z 6.5-7 on it (x 0..-1, y 0..1), and three single drips under the cap's edge: (0,-1) z 5-6 on
           the -Y face (the face the pit sees at yaw 160-200), (1,0) z 5.5-6 on +X and (-2,0) z 5.5-6 on -X. No green
           column, no pit in the cap. Story: the moss cap and its drips, on top and on three faces.
Value steps (Oklab L, deck capCalm 0.801): stone 0.816 (lit tops), stoneDark 0.685 (the top stone's sides),
rockLight 0.623 (the boulder's sides), rock 0.551 (ground row only); moss 0.764.

Fix round 1, the faults and what changed (voted version: out/b01s/B/judge/b01sB/BoulderStack_b01s.py):
  1 moss as a green column / hook down the front with a 1-stud pit in its cap (3 judges): the vine trail and the
    3-high moss cells are gone; moss is a plate on the top stone's top with a flat 2 x 2 lump and three short drips.
  2 the front-right 2 x 2 slab with a seam and a C-bite (3): the slab is now part of the boulder's 7 x 5 ground row
    and body (x -3 at y -1..1, x -2 at y 2), in the same rock / rockLight rows as its neighbours; the silhouette is
    one closed outline.
  3 side faces checkering brick by brick, a bite under the top tier on the right (art, craft): the diamond shoulder
    layer, the stone-coloured crown band and the rock seat under the top stone are gone; sides are rockLight (boulder)
    and stoneDark (stone), lit stone only as half-stud plates on top faces, rock only in the ground row. The top
    stone no longer overhangs: it stands on the boulder with nothing under it open.
Render rounds (fix1): 1 (r1/) the voted geometry recoloured, top stone flush with the boulder's front and back: from the
placed yaws its back read as a flat 6-stud wall; 2 this version, the top stone moved into the -X +Y corner so the lit
ledge shows on -Y and +X (flat previews p1..p12 in fix1/ chose it).

Rules: 280 triangles (budget 600); 5 tone meshes (cap 6): rock, rockLight, stoneDark, stone, moss; no new colours;
smooth top share 0%; 1 piece, nothing floats, no slot or overhang. check_prop: CHECK OK. Rule 11 (anchor_check,
--biome=1): ANCHOR OK, 47.9% of the drop outline is an anchor key (rockLight 28.8%, rock 19.1%). Groups (fix1/kit:
this module and the three approved ones, --at-scale-1=BoulderStack): GROUPS OK, 69 pairs; tightest NorthGarden
FlowerPatch 2.18, Garden FlowerPatch 2.51, BambooGroup BambooClump 2.70; with the fixed FlowerPatch too (fix1/kit_both)
GROUPS OK, 79 pairs, 3.00+ between the two.

Faults that remain: from +Y (gdrop at yaw 0) and in gstop the top stone's +Y and -X faces run straight down into the
boulder's, so on those sides the pair is one 6-stud wall and the outline reads as a boot or an armchair; the two
stones' side tones are close (0.623 / 0.685), so the stack separates mainly by the lit ledge, not by value; the domed
top layer still makes a few single-stud corner steps (lit top over mid side) in gyaw; the outline is rounder and
plainer than the voted lumpy pile; studs on every whole-stud face (the owner's rule) say brick more than rock.

Axes: voxkit/Blender, X right, Y back (+Y = the pit side of the drop camera), Z up; origin = middle of the footprint on
the ground. +X shows on the drop camera's LEFT, so the plans are drawn with x = +4 on the left.
"""
import numpy as np

INDEX = 1
NAME = 'BoulderStack'
BOUNDS = ((-5, 6), (-4, 4), (0, 9))
SETUP = dict(collide=[], shadow=True, budget=600, meshes=6)
COLOURS = {}

KEYS = {'R': 'rock', 'r': 'rockLight', 'd': 'stoneDark', 's': 'stone', 'L': 'stoneLight', 'M': 'moss', 'v': 'vine'}
# The plan of every 1-stud layer, drawn as the drop camera sees it: rows from the back (y = -2) to the pit side
# (y = +2), columns from screen left (x = +4) to screen right (x = -3); one character per whole-stud block (block
# centres on integers; this prop spans x -3.5..3.5, y -2.5..2.5), '.' empty. Layers are (z0, z1, rows): later layers
# paint over earlier ones.
X_LEFT, Y_BACK = 4, -2
LAYERS = (
    # the boulder: ground row (set back half a stud by build()), body, a domed top layer, its lit plate round the stone
    (0, 1, ('..RRRRR.', '.RRRRRRR', '.RRRRRRR', '.RRRRRRR', '..RRRRR.')),
    (1, 2, ('..rrrrr.', '.rrrrrrr', '.rrrrrrr', '.rrrrrrr', '..rrrrr.')),
    (2, 3, ('...rrr..', '..rrrrrr', '..rrrrrr', '..rrrrrr', '...rrrr.')),
    (3, 3.5, ('...sss..', '..ss...s', '..s.....', '..s.....', '...s....')),
    # the top stone in the boulder's -X +Y corner: body, a rounded top layer, lit plates on its exposed tops
    (3, 5, ('........', '....ddd.', '...ddddd', '...ddddd', '....ddd.')),
    (5, 6, ('........', '....ddd.', '...dddd.', '...ddddd', '.....dd.')),
    (5, 5.5, ('........', '........', '.......s', '........', '....s...')),
    (6, 6.5, ('........', '....sss.', '...ssss.', '...sssss', '.....ss.')),
    # the moss: a cap plate on the top stone, a 2 x 2 lump on it, three drips (-Y, +X and -X faces)
    (6, 6.5, ('........', '....MM..', '...MMMM.', '...MMM..', '........')),
    (6.5, 7, ('........', '........', '....MM..', '....MM..', '........')),
    (5, 6, ('........', '....M...', '........', '........', '........')),
    (5.5, 6, ('........', '........', '...M....', '........', '........')),
    (5.5, 6, ('........', '........', '......M.', '........', '........')),
)
FOOT_SETBACK = True     # the ground layer is set back half a stud under the one above (the dark ground row)


def build(g):
    X, Y, Z = g.X, g.Y, g.Z
    bx, by = np.round(X).astype(int), np.round(Y).astype(int)     # block centres on the integer lattice
    for k, (z0, z1, rows) in enumerate(LAYERS):
        zb = (Z > z0) & (Z < z1)
        tone = np.full(X.shape, '', object)
        for j, row in enumerate(rows):
            for i, ch in enumerate(row):
                if ch != '.':
                    tone[zb & (bx == X_LEFT - i) & (by == Y_BACK + j)] = KEYS[ch]
        m = tone != ''
        if k == 0 and FOOT_SETBACK:
            # the ground layer: keep only the cells whose four half-stud neighbours are in it too (set back 0.5)
            keep = m.copy()
            for ax_, d in ((0, 1), (0, -1), (1, 1), (1, -1)):
                keep &= np.roll(m, d, ax_)
            m = keep
        g.paint(m, tone[m])
