"""FlowerPatch (biome 1, Blossom Valley), set round b01s, batch B. Scratch candidate for props_b01/FlowerPatch.py.
Voted 3-0 over today's rows (out/b01s/B/judge, frozen copy b01sB/), then FIX ROUND 1 (2026-12-08, this version) on the
faults the judges named; out dir out/b01s/B/FlowerPatch/fix1 (fix_vs_voted.jpg, asplaced_fix_vs_voted.jpg).

Today's rows: a moss slab with five pastel cubes (a board with dice). This is a small leafy bed on a dark mauve foot
with two flat flowers (a plus of petals round a centre) at two heights and two single buds, in the Planter's family:
vine leaves, blossomA and blossomC blooms, the recess mauve as the dark ground row. It is placed at yaws 0 to 200 and
is round enough to read the same from every side (as-placed set: fix1/asplaced_fix_vs_voted.jpg).

Form, 6 x 5 x 2 studs, box x -3..3, y -2.5..2.5, z 0..2 (today's rows box 5 x 5 x 1.5; within 0.5), bottom-middle
pivot, 22 whole-stud columns (plan in LEAVES: rows y = -2 (back) .. +2 (pit side), columns x = +2.5 (screen left
from +Y) .. -2.5). Filled columns per row:
            y -2.5 .. -1.5   x -1 .. 2     (3)
            y -1.5 .. -0.5   x -2 .. 3     (5)
            y -0.5 ..  0.5   x -3 .. 3     (6)
            y  0.5 ..  1.5   x -3 .. 2     (5)
            y  1.5 ..  2.5   x -3 .. 0     (3)
  edge    z 0-0.5    recess on every outer face: the dark ground row (the Planter's foot tone) and the rule 11 anchor.
  leaves  vine, top 1.0, with a tuft at 1.5 at the back (x 0.5 and -0.5 at y -2, x -0.5 at y -1).
  pink    blossomA, centre (1.5, -1), the low flower: four petal plates z 1.0-1.5 lying straight on the leaves (0.5
          over them; under each plate is leaf, vine), toriiGold centre z 0.5-1.5 flush with the petals.
  blush   blossomC, centre (-1.5, 0), the high flower: four petal plates z 1.5-2.0 on a blossomA half-stud underside
          z 1.0-1.5 (one step darker, the petals' side), 1.0 over the leaves; toriiGold centre z 1.0-2.0 flush.
          A leaf row stands in front of it on +Y, so no petal is on the pit-side edge row.
  buds    blossomC 1 x 1 half-stud plates: (-0.5, -2) z 1.5-2.0 on the back tuft, (0.5, 1) z 1.0-1.5 on the
          front leaves. Neither touches a petal side (each meets one at a corner only).
Value steps (Oklab L, deck capCalm 0.801): blossomC 0.860 (the lit top), blossomA 0.774, toriiGold 0.709 (C 0.120, a
deep amber gold), vine 0.687, recess 0.504 (the dark ground row).

Fix round 1, the faults and what changed (voted version: out/b01s/B/judge/b01sB/FlowerPatch_b01s.py):
  1 two flowers on a bare bed: kept both, added the two blossomC buds above. The only other leaf cells not beside a
    petal are the front row's ends (-0.5, 2) and (-2.5, 2); they stay leaf, so the pit-side row is a green band in
    front of the blush flower.
  2 the flowers at one height, the cream flower's front petal a 1-stud pillar on the ground row, 1 x 1 x 1 petal
    cubes: the petals are half-stud plates (a flat plus with the centre flush); the pink flower is low (plates on
    the leaves at 1.0-1.5), the blush flower high (1.5-2.0 on its blossomA underside); the blush flower moved from
    (-1.5, 1) to (-1.5, 0), so a leaf row covers the edge in front of it and no petal stands on the ground row.
  3 hard gold centres a raised cube: gold (0.834) -> toriiGold (0.709), flush with the petals. The lantern's amber
    is glowNeon, and Neon stays on the lantern light only (PLAN_b01), so not that key.
  4 the front 1-stud leaf tail: the front row ('...22.', 2 cells in the middle) is now 3 cells, x -0.5..-2.5, flush
    with the row behind it on -X; a 4th cell at (0.5, 2) left only 0.81 to the BambooClump (needs 1.00).
  5 family: cream paper -> blossomC (the Planter's blush crown), the olive ledgeShade edge -> recess (the Planter's
    mauve foot recess); leaves stay vine (the Planter's leaf green). The drop outline is now recess 36.4%, blossomC
    24.7%, vine 21.8%, blossomA 17.0%, toriiGold 0.1%: more pink and mauve, less green.
Render rounds (fix1): 1 (r1/) pink flower on recess undersides, blush flower at the voted front spot (-1.5, 1),
moon centres: the blush front petal read as a pink pillar on the ground row, the moon centres almost vanished and the
dark undersides read as stacked layers; 2 this version (var/h2.py; flat previews p1..p4 and var/ chose it).

Rules: 222 triangles (budget 400); 5 tone meshes (cap 5): recess, vine, blossomA, blossomC, toriiGold; no new
colours; smooth top share 0%; 1 piece, nothing floats. check_prop: CHECK OK. Rule 11 (anchor_check, --biome=1):
ANCHOR OK, 36.4% of the drop outline is an anchor key (recess). Groups (fix1/kit: this module and the approved
BlossomTreeM, Planter, StoneLantern; --at-scale-1=FlowerPatch): GROUPS OK, 76 pairs. Gaps to the near neighbours:
ShrineGroup CliffShrine 1.31 and 1.65, BambooGroup BambooClump 1.15 and 1.94, LipGarden StoneLantern 1.12 (was 1.41:
the wider front row), Garden and NorthGarden BlossomTreeM 1.60.

Faults that remain: at eye level (gstop) the plus shapes do not show: the blush flower reads as a 1-stud pink block
on the leaves and the pink flower as a flat pink layer; the pink flower's petals have no darker side (a half-stud
plate is one colour, the step under it is leaf); blossomA and blossomC are only 0.086 apart in L, so at gfar 1:1 the
two flowers merge into one pink mass (the voted cream and gold had more contrast at range) and the toriiGold centres
(0.709, near the leaves' 0.687) read by hue only and vanish at 1:1; the buds meet petals at a corner, so from gdrop
they read partly as extra petals; the plan is still asymmetric (set by the neighbours); studs on every whole-stud
face (the owner's rule).

Axes: voxkit/Blender, X right, Y back (+Y = the pit side of the drop camera), Z up; origin = middle of the footprint on
the ground. +X shows on the drop camera's LEFT, so the plans are drawn with x = +2.5 on the left.
"""
import numpy as np

INDEX = 1
NAME = 'FlowerPatch'
BOUNDS = ((-3.5, 3.5), (-3.5, 3.5), (0, 3))
EDGE, LEAF = 'recess', 'vine'
SETUP = dict(collide=[], foliage=[], shadow=True, budget=400, meshes=5)
COLOURS = {}

# The bed as the drop camera sees it: rows from the back (-Y) to the pit side (+Y), columns from +X (screen left) to
# -X (screen right); one character per whole-stud column. Column c is centred at x = X0 - c, row r at y = Y0 + r.
X0, Y0 = 2.5, -2.0
# LEAVES: the leaves' top in half studs ('.' = no column); a flower or bud column is filled with leaves up to its
# lowest part.
LEAVES = (
    '.333..',
    '22232.',
    '222222',
    '.22222',
    '...222',
)
# FLOWERS: (x, y of the centre, top, petal top key, petal underside key, centre key). Four petals round the centre,
# each a half-stud plate (top - 0.5 .. top) on a half-stud underside (top - 1 .. top - 0.5); the centre is a 1 x 1
# column flush with the petals (top - 1 .. top), so the flower is a flat plus. The pink flower is low: its underside
# is leaf (vine), so its plates lie on the leaves; the blush flower is high: its underside is blossomA, one step
# darker than its blossomC plates, and shows as the petals' side, 1.0 over the leaves.
FLOWERS = (
    (1.5, -1.0, 1.5, 'blossomA', 'vine', 'toriiGold'),
    (-1.5, 0.0, 2.0, 'blossomC', 'blossomA', 'toriiGold'),
)
# BUDS: (x, y, key, z0, z1): 1 x 1 half-stud plates on the leaves, not beside a petal (a corner only)
BUDS = (
    (-0.5, -2.0, 'blossomC', 1.5, 2.0),   # on the back tuft (leaf top 1.5)
    (0.5, 1.0, 'blossomC', 1.0, 1.5),     # on the front leaves (leaf top 1.0), between the two flowers
)
EDGE_TOP = 0.5    # the dark lawn-edge row: z 0 .. EDGE_TOP on the bed's outer faces


def build(g):
    X, Y, Z = g.X, g.Y, g.Z

    def col(x, y):
        return (np.abs(X - x) < 0.5) & (np.abs(Y - y) < 0.5)
    parts = []                                    # (x, y, z0, z1, key)
    for (cx, cy, top, k_top, k_under, k_mid) in FLOWERS:
        parts.append((cx, cy, top - 1.0, top, k_mid))
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            parts.append((cx + dx, cy + dy, top - 1.0, top - 0.5, k_under))
            parts.append((cx + dx, cy + dy, top - 0.5, top, k_top))
    parts.extend((x, y, z0, z1, k) for (x, y, k, z0, z1) in BUDS)
    leaf = {}
    for r, row in enumerate(LEAVES):
        for c, ch in enumerate(row):
            if ch != '.':
                leaf[(X0 - c, Y0 + r)] = int(ch) * 0.5
    for (x, y, z0, z1, k) in parts:
        assert (x, y) in leaf, ('a part off the bed', x, y)
        leaf[(x, y)] = min(leaf[(x, y)], z0)
    for (x, y), top in leaf.items():
        g.paint(col(x, y) & (Z < top), LEAF)
    for (x, y, z0, z1, k) in parts:
        g.paint(col(x, y) & (Z > z0) & (Z < z1), k)
    # the dark lawn-edge row: the bottom half-stud row of every outer face
    occ = g.key > 0
    out = np.zeros_like(occ)
    for ax in (0, 1):
        for sgn in (1, -1):
            out |= ~np.roll(occ, sgn, ax)
    g.paint(occ & out & (Z < EDGE_TOP), EDGE)
