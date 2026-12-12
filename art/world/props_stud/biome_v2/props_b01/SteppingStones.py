"""COORDINATOR COPY (2026-12-08): the voted version (out/b01s/B/judge/b01sB) with stud=False removed from the edge-row
paint (owner rule Q1, 2026-12-07). Nothing else changed.

SteppingStones (biome 1, Blossom Valley), set design b01s.

Form: a path of four flat stones across the lawn, x -7..7, y -2.5..2.5, z 0..1 (rows box was 13 x 4 x 0.5).
Each stone is a rounded slab built from half-stud rows: a dark rock edge row (z 0..0.5, no studs) under a
lit stone top (z 0.5..1, studded), the same outline in both, so the dark row shows on every side from the
drop camera. Stones, +X to -X (screen left to right from the drop camera):
  - 2 x 4 oval across the path (x 5..7, y -2.5..1.5), half-stud cut corners
  - 4 x 4 half-stud circle, the big stone (x 0..4, y -1.5..2.5): two-step stair on three corners, a whole-stud
    worn notch on its back-left corner (keeps the smooth top share under 15%)
  - 2 x 3 oval (x -3..-1, y -1..2), half-stud cut corners
  - 3 x 3 circle (x -7..-4, y -2..1), half-stud cut corners
Different sizes, y-centres -0.5 / +0.5 / +0.5 / -0.5 make a gentle arch; exactly 1 stud of lawn between stones.
Story (+Y, the pit side): a vine-green moss crescent on the big stone's +X pit-side rim (screen left from the
drop camera), painted into its top row where two boxes (2 x 1 and 1 x 1 studs) meet the stone: a stepped band
spanning 2 x 2 studs, 2.25 square studs of moss (moss grows on the damp, shaded pit side).
Why: today's version is four square tiles in alternating tones; the set brief asks for worn rounded stones with a
dark anchor edge and a lit top, like the approved Planter and StoneLantern stone.

Numbers (check_prop, index 1): 284 triangles of 300 (rock 136, stone 130, vine 18); 3 tone meshes of 4; 0 new
colours; smooth top share 4.75 / 32.75 = 14.5% (prints 15%, passes); 4 pieces.
Rule 11 (anchor_check): rock is the anchor, 48.4% of 1903 outline px, L 0.551, dL -0.250 from the deck
(stone 49.1% dL +0.015, vine 2.4% dL -0.114). stoneDark (dL 0.116) would not count, so rock is used.
Group run (kit + BlossomTreeM, Planter, StoneLantern, mine at scale 1): GROUPS OK, 64 pairs; nearest
LipGarden FlowerPatch 2.00, Bridge Pond 2.50, others 3.00.

Story key: moss vs vine rendered side by side in round 5; vine (L 0.687) separates from both the pale stone
and the lawn better than moss (L 0.764, close to the lawn's 0.801), so vine is used. Wished-for key: a lichen
green between vine and ledgeShade for stone moss, and a neutral warm-grey stone top (stone reads pink).

Tried and dropped (6 render rounds): blossomC petal pairs on the stones (read as pink specks), a 3 x 3 chamfer
(read as a plus sign), 3 x 4 rounded rectangles and skewed stones (read as tiles), one 5 x 4 landing stone with
three 2-wide stones (slats), a set-back rock foot (the dark row hid under the top: 0.09 units visible from the
drop camera), all-circle stones (over budget at 104 triangles each).

Faults that remain: the 2 x 3 oval still reads slightly cross-like (its half-stud end tabs); the half-stud
fringe cells are smooth while the rest is studded, a cracker look on the small stones; at gfar 1:1 the dark
row is a thin underline and all four stones are one pale tone, so there is less alternation than today's
pale/mauve tiles; smooth share 14.5% sits just under the 15% limit; the moss is a stepped L, not a soft curve;
the stone key is pinkish (palette).
"""
import numpy as np

INDEX = 1
NAME = 'SteppingStones'
BOUNDS = ((-8, 8), (-3, 3), (0, 2))
SETUP = dict(collide=[], shadow=True, budget=300, meshes=4)
COLOURS = {}

TOP, EDGE = 'stone', 'rock'
EDGE_Z = 0.5          # the dark edge row: z 0 .. EDGE_Z
TOP_Z = 1.0           # the lit top: EDGE_Z .. TOP_Z

# corner profiles: insets (studs) of the outermost half-rows at a corner, outermost first
SQ = ()
ROUND = (1.0, 0.5)    # the 4-stud circle's corner: a two-step half-stud stair
CUT = (0.5,)          # the 3-stud circle's and the 2-stud ovals' corner: one half-stud cell
NOTCH = (1.0, 1.0)    # a whole-stud notch: one worn corner of the big stone

# stones: x0, x1, y0, y1 (studs), corners (back-left, back-right, front-left, front-right); front = +Y, the pit side
STONES = [
    (-7.0, -4.0, -2.0, 1.0, (CUT, CUT, CUT, CUT)),          # 3 x 3 circle
    (-3.0, -1.0, -1.0, 2.0, (CUT, CUT, CUT, CUT)),          # 2 x 3 oval
    (0.0, 4.0, -1.5, 2.5, (NOTCH, ROUND, ROUND, ROUND)),    # 4 x 4 circle with one worn corner, the big stone
    (5.0, 7.0, -2.5, 1.5, (CUT, CUT, CUT, CUT)),            # 2 x 4 oval, across the path
]
# the story on the pit side: boxes (x0, x1, y0, y1, key) painted into the stones' top row where a stone is
STORY = [(2.0, 4.0, 1.5, 2.5, 'vine'), (3.0, 4.0, 0.5, 1.5, 'vine')]


def _inset(profile, k):
    """inset (studs) of the k-th half-row from a corner's edge (k counts from 0 at the edge; 0 past the profile)"""
    lut = np.array(tuple(profile) + (0.0,))
    return lut[np.clip(k, 0, len(profile))]


def stone_mask(g, x0, x1, y0, y1, corners):
    X, Y = g.X, g.Y
    bl, br, fl, fr = corners
    kb = np.floor((Y - y0) / 0.5).astype(int)       # half-row index from the back edge
    kf = np.floor((y1 - Y) / 0.5).astype(int)       # from the front edge
    inside = (X > x0) & (X < x1) & (Y > y0) & (Y < y1)
    left = np.maximum(_inset(bl, kb), _inset(fl, kf))
    right = np.maximum(_inset(br, kb), _inset(fr, kf))
    return inside & (X > x0 + left) & (X < x1 - right)


def build(g):
    X, Y, Z = g.X, g.Y, g.Z
    tops = np.zeros(g.n, bool)
    for x0, x1, y0, y1, corners in STONES:
        m = stone_mask(g, x0, x1, y0, y1, corners)
        g.paint(m & (Z < EDGE_Z), EDGE)
        g.paint(m & (Z > EDGE_Z) & (Z < TOP_Z), TOP)
        tops |= m & (Z > EDGE_Z) & (Z < TOP_Z)
    for x0, x1, y0, y1, key in STORY:
        g.paint(tops & (X > x0) & (X < x1) & (Y > y0) & (Y < y1), key)
