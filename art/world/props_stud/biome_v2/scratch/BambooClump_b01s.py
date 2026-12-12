"""BambooClump (biome 1, Blossom Valley), set batch C (wood and bamboo), 2026-12-08, fix round 2 (the last). Scratch
candidate for props_b01/BambooClump.py. History: the panel voted the first version (out/b01s/C/judge/b01sC; rounds in
out/b01s/C/BambooClump/var/r1..r6.py) over today's 3-0; fix 1 (out/b01s/C/judge2/b01sCf; out dir
out/b01s/C/BambooClump/fix1) beat it 2-1 on its separate canes with lawn between them, but all three judges saw a
pergola, a table on legs or a cage (a level leaf band on evenly spaced canes, two thin shoots with flat leaf pads).
Fix round 2 out dir: out/b01s/C/BambooClump/fix2 (kit = this module for the views, gkit / gkit4 = the group-check
folders, views, anchor, var = the drafts and each render round's module r1.py, r2.py, fix2_vs_fix1.jpg = the sheet,
fix2_vs_fix1_r1.jpg = round 1's, slits.log / gaps.log / gaps2.log = the coordinator's crack scans).

Today: six 2 x 2 canes of 12-22 on a 16 x 6 moss slab with flat leaf slabs on top: yellow pillars with green caps.

The idea: a bamboo clump of separate banded culms with lawn between them; the leaves are clusters on the culms at
different heights, not a roof: two short culms end in low leaf masses, the middle ones carry the canopy, and three
culms run up through it to different heights with a leaf tuft round each, so the vertical carries to the top (z 23)
and the outline climbs and falls instead of running level.

Form, 20 x 6 x 23 studs (x -10..10, y -3.5..2.5, z 0..23; today's box 19 x 7 x 23: back face y -3.5 and top z 23
kept exactly), bottom middle pivot, voxkit axes (+Y = the pit side; +x shows on the screen's left). Everything sits on
the whole-stud lattice (x edges on whole studs, y edges on the back face's half-stud grid), so every opening between
two parts is 0 or a whole number of studs: no half-stud crack anywhere.
  mound    a superellipse (power 2.5) 16 x 6 studs, 1 stud tall, centred y -0.7: top moss, the outer 1-stud ring
           ledgeShade (the stone ring, the dark ground row).
  canes    five straight culms, all 2 x 2, bamboo with 1-stud vine node bands every 3 studs (phases staggered), each
           foot (z 1-2) ledgeShade. Screen left to right, with the lawn gaps between them 2, 1, 3, 2 studs:
             P1  x 7..9,   y -3.5..-1.5, to z 10, ends inside the low left mass
             P2  x 3..5,   y -2.5..-0.5, to z 23, the tallest: through the canopy, tuft z 18-21, its tip 21-23
             P3  x 0..2,   y -3.5..-1.5, to z 20: through the canopy, tuft z 16-19, its tip 19-20
             P4  x -5..-3, y -1.5..0.5,  to z 12, a stud forward of the others, ends inside the centre-right mass
             P5  x -9..-7, y -3.5..-1.5, to z 17: past the low right mass, tuft z 13-16, its tip 16-17
  leaves   hanging teardrop masses on whole-stud blocks (SETUP foliage: moss, vine, ledgeShade are soft), toned by
           height per mass: its top stud moss, the body vine, the lowest 45% of its height ledgeShade:
             M1  low left, round P1's top, z 7-12, with a smaller lobe a step up on its outer side to z 14
             M2  left-centre, round P2 and P3, z 11-16
             M3  centre-right, round P4's top, z 9-14, with a smaller lobe a step up on its outer side to z 16
             M4  low right, round P5, z 6-11
             tufts round P2 (z 18-21, a stud out to +x), P3 (z 16-19, a stud out to -x), P5 (z 13-16, out to -x)
           Tops screen left to right: 12/14, P2's tuft 21 and tip 23, 16, P3's tuft 19 and tip 20, 14/16, P5's tuft
           16 and tip 17, 11. Mass bottoms (the tops of the lawn gaps): 7, 11, 9, 6. The leaves join into one piece
           with no hole; the only enclosed openings in the front view are the four lawn gaps between the 2 x 2 canes.
  petals   two 2 x 2 blossomC plates on the mound (half a stud thick, z 1-1.5): fallen petals, the story on +Y.
Value steps (Oklab L, deck capCalm 0.801): bamboo culms 0.790, moss tops 0.764, vine bands and leaf body 0.687,
ledgeShade leaf undersides, culm feet and ground ring 0.627.

Rules: 1010 triangles (budget 1500); 5 tone meshes (cap 6): bamboo, vine, moss, ledgeShade, blossomC; no new
colours; smooth top share 0%; 1 piece, nothing floats; lowest voxel z 0. check_prop: CHECK OK. Rule 19: every cane 2 x
2, every gap at least 1 stud; slits.py: SLITS NONE; gaps2.py: no lines; gaps.py: no sub-stud gaps above z 1.6.
Rule 11 (anchor_check, --biome=1): 28.7% of the drop outline is an anchor key (ledgeShade 28.7%; vine 30.8%, moss
21.4%, bamboo 19.1% are not). Group fit, BambooGroup: GROUPS OK in fix2/gkit (this module, the approved BlossomTreeM,
Planter, StoneLantern and the current FlowerPatch_b01s at scale 1, 77 pairs), fix2/gkit4 (the task's 4-module
command, 63 pairs) and this module alone (4 pairs). Gaps (gkit / alone): BoulderStack 3.00+ (today 2.43),
StoneLantern 1.12 / 1.22 (today 2.00; M4's low right mass reaches x -10 at z 6-11), FlowerPatch 1.94 / 1.70 (today
1.68) and 1.41 / 1.26 (today 1.26).

Fix round 2 (2 render rounds, both used; drafts a1-a4, b1-b5 in fix2/var, previewed flat between rounds):
  1  the level crown: the leaf band is now four masses at clearly different heights (bottoms 7, 11, 9, 6; tops 12,
     16, 14, 11, two of them with a smaller lobe a step up), so neither the top nor the underside runs level; no
     back wall any more (the masses close the canopy themselves).
  2  canes through the crown: P2, P3 and P5 run up through the leaves to z 23, 20 and 17, each with a tuft round it
     below its tip, so the leaves hang at three heights and the tallest culm carries the vertical to the top. The two
     thin shoots with flat leaf pads are gone, and so is the young shoot with its cap in front. Round 1 hung the tufts
     off one side of each cane (they read as flags or a giraffe's head in grey); round 2 wraps them round the canes.
  3  spacing: five culms with lawn gaps of 2, 1, 3 and 2 studs (no two the same in a row), P4 a stud forward of the
     rest; every cane 2 x 2.
  4  slits: every part on the whole-stud lattice (fix 1 had the canes on half-stud x positions, the source of its
     half-stud cracks); the leaf block that hung under the left end of the crown is gone; the canes are straight
     (no lean steps, so no stair-step kinks).
  optional: the petals are 2 x 2 (were 2 x 1 and 1 x 2).
  Kept: separate canes with lawn between them, mid-green leaves and gaps, the pink petals, the stone ring.

Faults that remain: the leaf masses and tufts are whole-stud teardrops, so up close they are stacked green blocks,
not feathery sprays; a tuft with a 1-2 stud cane tip above it can read as a cap on a post, and the right side (P5's
tuft over the low right mass) as a stacked column. The clump is sparser and less leafy than fix 1. M1, M2 and M3 all
sit between z 7 and 16, so a loose ring of leaves at mid height still shows from the drop camera. From the top it is
still a card about 6 studs deep. The StoneLantern gap is 1.12 against today's 2.00 (passes, needs 1.00).
"""
import numpy as np

INDEX = 1
NAME = 'BambooClump'
BOUNDS = ((-10, 10), (-3.5, 4), (0, 23))
LIT, BODY, UNDER = 'moss', 'vine', 'ledgeShade'
SETUP = dict(collide=[], foliage=[LIT, BODY, UNDER], shadow=True, budget=1500, meshes=6)
COLOURS = {}

CANE, NODE = 'bamboo', 'vine'
FOOT = 1.0   # studs of ledgeShade at each cane's foot, above the mound (z 1): the dark ground row
PETAL = 'blossomC'

# canes, all 2 x 2 on whole studs (x0 a whole stud, y0 on the back face's half-stud grid, so every opening is a whole
# number of studs): (x0, y0, z top, node band bottoms, {node index: dx}); a cane steps sideways by dx at the middle
# of that node's band. Gaps between neighbours, screen left to right: 2, 1, 3, 2 studs.
STEMS = [
    (7.0, -3.5, 10, [2, 5, 8], {}),                       # P1 left (+x), ends inside the low left mass
    (3.0, -2.5, 23, [3, 6, 9, 12, 15, 19, 22], {}),       # P2 the tallest: up through the crown to the top z 23
    (0.0, -3.5, 20, [4, 7, 10, 13, 16, 19], {}),          # P3 back middle: up through the crown to z 20
    (-5.0, -1.5, 12, [2, 5, 8, 11], {}),                  # P4 forward, ends inside the centre-right mass
    (-9.0, -3.5, 17, [3, 6, 9, 12, 16], {}),              # P5 right (-x): up past the low right mass to z 17
]
# leaf masses: (cx, cy, z top, z bottom, half width at the widest, half depth, shade share); hanging teardrops on
# whole-stud blocks, widest WIDE of the way down from the top, narrowing to TAPER at the bottom; tones by height per
# mass: the top stud moss, the body vine, the lowest `shade share` of the height ledgeShade
UNDER_T, UNDER_TUFT = 0.45, 0.45
MASSES = [
    (7.0, -2.0, 12.5, 7.0, 2.6, 2.0, UNDER_T),      # M1 low left, round P1's top: z 7-12
    (2.5, -1.5, 16.5, 11.0, 3.0, 2.0, UNDER_T),     # M2 left-centre, round P2 and P3: z 11-16
    (-3.0, -2.0, 14.5, 9.0, 3.0, 2.0, UNDER_T),     # M3 centre-right, round P4's top: z 9-14
    (-8.0, -2.0, 11.5, 6.0, 2.2, 2.0, UNDER_T),     # M4 low right, round P5: z 6-11
    (8.0, -2.0, 14.5, 11.0, 1.6, 1.6, 0.0),         # M1's smaller lobe, a step up on its outer side: z 11-14
    (-4.5, -2.0, 16.5, 13.0, 1.6, 1.6, 0.0),        # M3's smaller lobe, a step up on its outer side: z 13-16
    (4.5, -1.5, 21.0, 18.0, 2.2, 1.6, UNDER_TUFT),  # T2 tuft round P2, a stud out to +x: z 18-21, P2's tip above it
    (0.0, -2.5, 19.0, 16.0, 2.2, 1.6, UNDER_TUFT),  # T3 tuft round P3, a stud out to -x: z 16-19, P3's tip above it
    (-8.5, -2.5, 16.0, 13.0, 1.8, 1.6, UNDER_TUFT), # T5 tuft round P5, half a stud out to -x: z 13-16, P5's tip above it
]
WIDE, TAPER = 0.45, 0.45
TUFT_MID = BODY
TUFTS = []    # (x0, x1, y0, y1, z0, z1, key) box tufts (none since fix 2: the tufts are teardrop masses in MASSES)
SPRIGS = []   # (x0, x1, y0, y1, z0, z1, key) box sprigs (none)
BACKFILL = None   # (z bottom, z top within |x| 5, z top beyond) of a back wall closing the crown; None since fix 2
BACKFILL_SHADE = 1.0
PETALS = [(1.0, 3.0, 0.5, 2.5), (-3.0, -1.0, -0.5, 1.5)]   # fallen petals on the mound, 2 x 2, half a stud thick
MOUND = (7.6, 3.0, -0.7)   # the moss mound: half width, half depth, centre y; 1 stud tall


def stem_dx(stem, z):
    x0, y0, top, nodes, shifts = stem
    return sum(sx for i, sx in shifts.items() if z > nodes[i] + 0.5)


def stems(g):
    X, Y, Z = g.X, g.Y, g.Z
    for st in STEMS:
        x0, y0, top, nodes, shifts = st
        dx = np.zeros_like(X)
        for i, sx in shifts.items():
            dx = dx + np.where(Z > nodes[i] + 0.5, sx, 0.0)
        m = (X - dx > x0) & (X - dx < x0 + 2) & (Y > y0) & (Y < y0 + 2) & (Z < top)
        g.paint(m, CANE)
        band = np.zeros_like(m)
        for z in nodes:
            band |= (Z > z) & (Z < z + 1)
        g.paint(m & band, NODE)
        g.paint(m & (Z < 1 + FOOT), UNDER)          # the dark ground row: each cane's foot in shade


def masses(g):
    X, Y, Z = g.X, g.Y, g.Z
    XL, YL, ZL = np.floor(X) + 0.5, np.floor(Y - 0.5) + 1.0, np.floor(Z) + 0.5   # whole-stud blocks, y edges on the back face's half-stud grid
    ds, ts = [], []
    for cx, cy, zt, zb, rx, ry, under in MASSES:
        t = (ZL - zb) / (zt - zb)                         # 0 at the bottom, 1 at the top
        u = 1 - t                                         # 0 at the top
        prof = np.where(u < WIDE, np.sqrt(np.clip(1 - ((WIDE - u) / WIDE) ** 2, 0, 1)),
                        TAPER + (1 - TAPER) * np.clip((1 - u) / (1 - WIDE), 0, 1))
        ok = (t > 0) & (t < 1) & (prof > 0.05)
        d = np.where(ok, ((XL - cx) / (rx * prof + 1e-6)) ** 2 + ((YL - cy) / (ry * np.maximum(prof, 0.7))) ** 2, 9.0)
        ds.append(d); ts.append(t - under)
    d = np.stack(ds); t = np.stack(ts)
    inside = d.min(0) < 1
    owner = d.argmin(0)
    tt = np.take_along_axis(t, owner[None], 0)[0]
    tone = np.full(X.shape, BODY, object)
    tone[tt < 0] = UNDER
    for i in range(len(MASSES)):
        mine = inside & (owner == i)
        if mine.any():
            top = Z[mine].max()
            tone[mine & (Z > top - 1)] = LIT
    for key in (LIT, BODY, UNDER):
        g.paint(inside & (tone == key), key)
    for x0, x1, y0, y1, z0, z1, key in SPRIGS:
        g.box(x0, x1, y0, y1, z0, z1, key)
    for x0, x1, y0, y1, z0, z1, key in TUFTS:
        g.box(x0, x1, y0, y1, z0, z1, TUFT_MID if key == 'MID' else key)


def ground(g):
    X, Y, Z = g.X, g.Y, g.Z
    XL, YL = np.floor(X) + 0.5, np.floor(Y - 0.5) + 1.0
    hx, hy, cy = MOUND
    mound = ((np.abs(XL / hx) ** 2.5 + np.abs((YL - cy) / hy) ** 2.5) < 1) & (Z < 1)
    g.paint(mound, LIT)
    edge = np.zeros_like(mound)
    for ax in (0, 1):
        for s in (1, -1):
            edge |= ~np.roll(mound, 2 * s, ax)     # one whole stud in from the edge
    g.paint(mound & edge, UNDER)
    for x0, x1, y0, y1 in PETALS:
        g.box(x0, x1, y0, y1, 1.0, 1.5, PETAL)


def backfill(g):
    # the leafy interior at the back (y -3.5..-2.5) between the middles of the two leaning stems, from BACKFILL[0] up
    # into the crown: closes the crown (no holes) while the lower stems stand free with air between them
    X, Y, Z = g.X, g.Y, g.Z
    z0, z1, z1_out = BACKFILL
    lo = np.zeros_like(X); hi = np.zeros_like(X)
    for z in np.unique(Z):
        lo[Z == z] = STEMS[4][0] + stem_dx(STEMS[4], z) + 1
        hi[Z == z] = STEMS[3][0] + stem_dx(STEMS[3], z) + 1
    top = np.where(np.abs(X) < 5, z1, z1_out)
    m = (X > lo) & (X < hi) & (Y > -3.5) & (Y < -2.5) & (Z > z0) & (Z < top)
    g.paint(m, BODY)
    g.paint(m & (Z < z0 + BACKFILL_SHADE), UNDER)


def build(g):
    ground(g)
    if BACKFILL:
        backfill(g)
    stems(g)
    masses(g)
