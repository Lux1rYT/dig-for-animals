"""SteppingStones (biome 1, Blossom Valley), set design b01s, fix round 1 (voted 3-0; this fixes the panel's faults).

Form: a path of four flat stones across the lawn, x -7..7, y -2.5..2.5, z 0..1 (rows box 13 x 4 x 0.5). Each stone
is one half-stud mask drawn in STONES (rows from +Y, the pit side): a dark rock edge row (z 0..0.5) under a lit stone
top (z 0.5..1) with exactly the same outline, so the dark row is a flush lip on every side, never stepped in. Studs
on every whole-stud face (the stud rule of 2026-12-07; the edge row has no stud=False any more); half-stud trims are
smooth by themselves. Stones, +X to -X (screen left to right from the drop camera):
  1. x 4..7, y -2.5..1.5: a 3 x 4 oval across the path (middle rows 3 studs, end rows 2, half-stud cut corners).
  2. x -1..3, y -1.5..2.5: the big 4 x 4 round stone, two-step stairs on all four corners.
  3. x -4.5..-2, y -0.5..2.5: a 2.5 x 3 worn oval, both front corners cut and its back-left side cut back.
  4. x -7..-5, y -2.5..0: a 2 x 2.5 pebble, rounded on its front end, tucked under stone 3's cut back-left corner.
Path: stone centres at y -0.5, +0.5, +1.0, -1.4, a curve that rises toward the middle and drops at the end; lawn
between stones at least 1 stud (cell-box distance, asserted in build(): 1.0 between 1-2 and 2-3, 1.0 diagonal 3-4).
Moss (vine): single-stud tufts on top faces only, each with stone on all four sides (asserted), so no green reaches a
side face: two on stone 2 (x 0..1, y 0.5..1.5 and x 1..2, y -0.5..0.5, diagonal, each one stud inside the rim) and one
on stone 1 just inside its back rim (x 5..6, y -2..-1).

Fix round 1, panel faults and what changed:
1. Moss: the 3-cell stepped band whose green ran down a side is now three 1 x 1 vine tufts on top faces only (above).
2. Stone 1: the 2 x 4 sole with 1-stud nubs is now a 3 x 4 oval (rows 2, 3, 3, 3, 3, 3, 3, 2 studs wide in half rows).
3. Stone 3: the 2 x 3 cross (2 x 2 core with smooth tabs) is now 2.5 x 3 with its corners cut; it reads as a worn
   rounded block, not a plus.
4. Dark row: flush on every stone (one mask for both layers); the old corner undercut was perspective, none is left.
5. Curve: centres -0.5 / +0.5 / +1.0 / -1.4 (the voted -0.5 / +0.5 / +0.5 / -0.5 read as a straight row).

Why the small stones are blocky: the box gives 11 studs of stone along x after three 1-stud gaps; stone 1 now takes 3
and the big stone keeps 4, so stones 3 and 4 share 4.5 (stone 4 tucks 0.5 under stone 3's corner). Rule 6 (at most
15% smooth top) and the 300-triangle budget leave about 5 square studs of half-stud trim and one stone with two-step
stairs (stone 2, 118 triangles). The combos were searched exhaustively for these boxes (out/b01s/B/SteppingStones/
fix1/full.py); this is the roundest that passes both.

Numbers (check_prop, index 1): CHECK OK, 284 triangles of 300 (rock 134, stone 144, vine 6); 3 tone meshes of 4; 0 new
colours; smooth top share 5.00 / 35.00 square studs = 14.3%; box 14 x 5 x 1.0; 4 pieces.
Rule 11 (anchor_check): ANCHOR OK, rock 49.2% of 1927 outline px, dL -0.250 (stone 50.8%).
Group run (kit + BlossomTreeM, Planter, StoneLantern, mine at scale 1): GROUPS OK, 64 pairs; nearest Bridge Pond 2.06,
LipGarden FlowerPatch 2.00, others 3.00.
Render: fix round 1 (2 of 2 render rounds), sheet out/b01s/B/SteppingStones/fix1/fix_vs_voted.jpg.

Faults that remain:
- Stones 3 and 4 read as worn rounded blocks more than ovals; stone 4 has square back corners and a front tab.
- Stone 2's tufts sit one stud inside its rim (its half-stud circle has no interior stud next to the edge), so they
  read as moss spots on the stone more than moss at the lawn line; at gfar 1:1 they are two green flecks.
- At gfar 1:1 all four tops are one pale tone and the dark lip is a thin underline (palette: stone reads pink).
"""
import numpy as np

INDEX = 1
NAME = 'SteppingStones'
BOUNDS = ((-8, 8), (-3, 3), (0, 2))
SETUP = dict(collide=[], shadow=True, budget=300, meshes=4)
COLOURS = {}

TOP, EDGE, MOSS = 'stone', 'rock', 'vine'
EDGE_Z = 0.5          # the dark edge row: z 0 .. EDGE_Z, the same outline as the top (flush: never stepped in)
TOP_Z = 1.0           # the lit top: EDGE_Z .. TOP_Z

# stones, drawn in half-stud cells: (x0, y1, rows): x0 the left (-X) edge, y1 the top (+Y, pit side) edge, rows from
# +Y down, each character one half-stud cell from -X to +X: '#' stone, 'm' a moss tuft (stone whose top cell is vine),
# '.' lawn. Listed -X to +X (the drop camera, looking from +Y, sees them right to left).
STONES = [
    (-7.0, 0.0, ['.##.',
                 '####',
                 '####',
                 '####',
                 '####']),                       # 4: a 2 x 2.5 pebble, rounded on its front end
    (-4.5, 2.5, ['.###.',
                 '#####',
                 '#####',
                 '#####',
                 '.####',
                 '.####']),                      # 3: a 2.5 x 3 worn oval, both front corners cut, back-left cut
    (-1.0, 2.5, ['..####..',
                 '.######.',
                 '##mm####',
                 '##mm####',
                 '####mm##',
                 '####mm##',
                 '.######.',
                 '..####..']),                   # 2: the big 4 x 4 round stone (two-step stairs), two moss tufts
    (4.0, 1.5, ['.####.',
                '######',
                '######',
                '######',
                '######',
                '##mm##',
                '##mm##',
                '.####.']),                      # 1: a 3 x 4 oval across the path, a moss tuft at its back rim
]
GAP = 1.0             # lawn between stones, checked in build()


def stone_masks(g):
    """per stone: (stone mask, moss mask) over the grid's x-y plane cells (any z)"""
    out = []
    for x0, y1, rows in STONES:
        st = np.zeros(g.n, bool)
        ms = np.zeros(g.n, bool)
        for j, row in enumerate(rows):
            for i, c in enumerate(row):
                if c == '.':
                    continue
                cell = (np.abs(g.X - (x0 + 0.25 + 0.5 * i)) < 0.1) & (np.abs(g.Y - (y1 - 0.25 - 0.5 * j)) < 0.1)
                st |= cell
                if c == 'm':
                    ms |= cell
        out.append((st, ms))
    return out


def build(g):
    X, Y, Z = g.X, g.Y, g.Z
    sm = stone_masks(g)
    masks = [m for m, _ in sm]
    for a in range(len(masks)):                      # at least GAP of lawn between stones (cell-box distance)
        for b in range(a + 1, len(masks)):
            pa = np.c_[X[masks[a]], Y[masks[a]]]
            pb = np.c_[X[masks[b]], Y[masks[b]]]
            d = np.abs(pa[:, None, :] - pb[None, :, :]) - 0.5
            assert np.min(np.hypot(*np.clip(d, 0, None).transpose(2, 0, 1))) >= GAP - 1e-6, f'stones {a} and {b} closer than {GAP}'
    lay = (Z > EDGE_Z) & (Z < TOP_Z)
    for m, moss in sm:
        g.paint(m & (Z < EDGE_Z), EDGE)                     # the dark edge row, the same outline as the top
        g.paint(m & lay, TOP)
        g.paint(moss & lay, MOSS)
        # every moss cell's four neighbours are stone or moss: the green stays on the top face
        for dx, dy in ((0.5, 0), (-0.5, 0), (0, 0.5), (0, -0.5)):
            for x, y in zip(X[moss & lay], Y[moss & lay]):
                nb = (np.abs(X - x - dx) < 0.1) & (np.abs(Y - y - dy) < 0.1) & lay
                assert np.all(m[nb]), f'moss at {x, y} sits on the stone edge: green would show on a side'
