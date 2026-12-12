"""COORDINATOR COPY (2026-12-08): fix 1 (out/b01s/T/judge2/b01sTf) plus two one-cell fills that close half-stud
see-through slivers (rule 19; owner OK through the master chat: no re-vote, not a fix round). Nothing else changed.

BlossomLanternTree (biome 1, Blossom Valley), set batch T, designer 2, 2026-12-07; fix round 1 2026-12-08. Scratch
candidate for props_b01/BlossomLanternTree.py: the tea garden's centrepiece at the north landing, where every player
arrives.

Today's version (biome_organics.sakura, the BlossomTreeL shape, plus the kit's two lantern rows) reads as a frosted
cupcake on a 4 x 4 post, its two lanterns hidden under the crown's sides. This one is the approved BlossomTreeM's
family at the L size (stepped puffs toned by height, a 2 x 2 trunk forking into limbs, bark in the crown's shade, a dark
ground row, grounded petal tiles) with three paper lanterns hung under its crown where the drop camera sees them.
A blind panel preferred it 3-0 over today's (blind vote T1); fix round 1 answers the faults two or three judges named:
the front lantern twice the others' size, hanging to the ground before the trunk (a second leg, a two-legged walker in
grey and sil); lanterns that read as barrels or honey pots (smooth chamfered capsules off the stud grid); a crown of
7-8 near-equal puffs (cauliflower at 1:1) with pointed or plus-shaped tops and a lone magenta 1 x 1 between them.

Form, x -10..10.5, y -8..8, z 0..20 (today's box -10..10, -10..10, 0..20; within 0.5), pivot bottom middle. Voxkit
axes, +Y = the pit side, where the camera is; +X shows on the screen's left.
  trunk    2 x 2 bark post (trunkA) from z 1 to 12 on a plus-shaped root flare 4 studs across, z 0-1, trunkB: the dark
           ground row. Bark above z 9 is trunkB: the crown's shadow painted on (as M).
  limbs    two 2 x 2 stairs out of the trunk from z 7, each step one stud out and up: one to +X behind the two +X
           lanterns (y -2..0, out to x 7 at z 10-13, ending inside the left puff), one to -X (out to x -7 at z 10-13,
           ending in the right puff's tuck). The first steps are 3 studs tall so the corner between trunk, limb and
           crown is filled: no see-through hole from the front or the side (measured on the voxel projections).
           In gstop they make the Y fork under the crown; in gdrop the crown covers most of them.
  crown    five lobes, each a stepped dome of 2-stud layers with faces on even heights (the L parity), footprints
           superellipses (power 2.4) on the whole-stud lattice, so every top is a rounded square or a full rectangle,
           never a plus or a point. Four puffs of different sizes and heights (plan areas about 1.0 / 0.6 / 0.4 /
           0.3) and a hidden core:
             summit  (0, -2.5)   8 x 7 (z 12-14), 10 x 9, 12 x 11 (z 16-18), top 8 x 7 (z 18-20): the big mass
             right   (-5.5, -0.5) a 5 x 4 tuck (z 10-12), 9 x 9 (z 12-14), top 7 x 7 (z 14-16): screen right, low
             left    (7, -1.5)   6 x 7 (z 12-16), top 4 x 5 (z 16-18): screen left, set back so its front edge
                                 (y 2) stays behind the two +X lanterns and both hang fully clear of it in gdrop
             pit     (-2, 4.5)   6 x 5 (z 12-14), 8 x 7, top 6 x 5 (z 16-18): the front puff, lifted so the trunk
                                 shows under it
             core    (0, 0)      a 4 x 6 tuck (z 10-12) and 8 x 8 (z 12-14), inside the others, no lit tone
  tones    per puff, by the lobe that owns each cell (the one it lies deepest in): the top 1-stud row blossomC (lit),
           the rest blossomA (body), a 1-stud blossomB row over each puff's exposed underside and over ledges that
           overhang air or another puff; a 1-stud dome step inside one puff stays body (a dark row under every step
           striped the crown). The tucks and the core's lowest layer are wholly blossomB: the deep shade under the
           crown in one piece (a body band between two dark rows striped it in render round 1). No blossomB cell has
           an open top face (the lone magenta 1 x 1 is gone), no blossomTop anywhere.
  lanterns three paper lanterns of stepped boxes on the half-stud grid, all the same size, 3 x 3 x 6.5: a 2 x 2 x 1
           roof cap (StoneLantern's roof tone, studded: its faces are whole studs), a 3 x 3 x 3.5 glowNeon body
           (smooth, the only Neon), a 2 x 2 x 1 roof base (studded) and a 1 x 1 x 1 pop tassel, each on a 1 x 1 rope
           (rope key) from the crown's underside at z 12. Cap 2 on body 3 on base 2: the narrow dark rings of a
           chochin with a 0.5 glowing shoulder round the cap seen from above.
             hero   (9, 1.5)   cap top z 10, rope 2 tall, tassel z 3.5-4.5 (clears the ground by 3.5). On the +X side,
                               off every camera's trunk line: 6.5 studs left of the trunk in the yaw-145 views (grey,
                               gthree), 7 in gyaw, 9 in gdrop, and far enough back that its foot projects about 1
                               stud above the trunk's foot in grey (before: on the foot line), so it hangs.
             middle (5, 2)     cap top z 11, rope 1, tassel z 4.5-5.5: between the hero and the trunk, a step higher.
             side   (-8.5, 0)  cap top z 10.5, rope 1.5, tassel z 4-5: under the right puff's edge.
           Story on the pit side (+Y): in the drop view the hero and the middle lantern hang fully clear of the crown
           (caps, ropes and tassels all visible); the side lantern shows from its body down.
  petals   a 2 x 2 and a 1 x 2 blossomC tile, half a stud thick, on the lawn against the root flare's pit-side arms.
Value steps, top to bottom: lit puff tops (blossomC), pink body, deep underside rows, dark bark under the crown, mid
bark trunk, the dark ground row; the warm glow of the lanterns with their dark caps under the crown; pale petals.

TEA GARDEN (ConfigB01 groups): the tree stands at (-24, 0), the planters at tree-local (8, -6) (behind, screen left)
and (-7, 6) (in front, screen right), the stone lanterns 19 and 29 studs away. Nothing solid comes within 1 stud of a
planter: the +X lanterns keep to y >= 0 over the back planter (whose wall reaches y -2 below z 6), and by the front
one (x <= -3, y >= 2.5) the middle lantern keeps to x >= 3.5 and the side one to y <= 1.5; the crown's bottom is z 10
or more over both planters (their shrubs top out at z 8). check_groups in out/b01s/T/kit_tea (this module with the
three approved ones): GROUPS OK, 60 pairs; the tree's gaps: back planter solid 1.73 (today 1.00), soft 3.00 (today
2.50, needs 1.00); front planter solid 1.41 (today 0.00), soft 2.83 (today 2.92, needs 1.00); stone lanterns 3.00 (the
measuring limit).

Numbers: 908 triangles (budget 2400), 9 tone meshes (cap 10: trunkA, trunkB, blossomB, blossomA, blossomC, rope,
roof, glowNeon, pop), smooth top share 4%, one piece, no new colours. Rule 11 (anchor_check, --biome=1): 58.8% of the
drop-view outline is an anchor colour (glowNeon 23.3%, blossomB 9.1%, trunkA 7.7%, trunkB 7.1%, roof 5.7%, pop 4.1%,
rope 1.7%; 35.5% from keys other than the glow). Rule 10: Neon only on the lanterns' lights (exempt). Cut rule: ropes
1 x 1, lanterns 3 x 3 x 6.5, limbs and trunk 2 x 2; nothing else thin above z 1.6, no see-through hole.

Design rounds before the vote (out/b01s/T/BlossomLanternTree; r3, r4, r5 keep those rounds' views and sheets): six
rounds from M's lobes scaled up to eight power-2.0 lobes and three round (chamfered) lanterns, the biggest low in
front at (5, 6). The pre-fix module is kept as fix1/var/BlossomLanternTree_before_fix1.py.txt.
Fix round 1 (out/b01s/T/BlossomLanternTree/fix1; r1, r2 keep those rounds, the final views and sheet are in fix1):
  1  five explicit stepped-dome lobes; box lanterns; the hero moved to the +X front corner (9, 4.5): four clear puffs,
     but the middle lantern's cap sat inside the left puff with no rope, a lit 1 x 1 of the core showed between the
     puffs, stripes under the pit puff in gstop, three see-through slits at the limb forks.
  2  tucks moved off the lanterns, a deep core, taller limb steps, the middle lantern under the crown: no holes, but in
     grey the hero and the middle lantern made one block reaching the trunk's foot line (still a leg).
  3  the hero moved back to (9, 1.5) and made the others' size, the left puff set back and lifted to z 18 so both +X
     lanterns hang fully clear, the core's tuck narrowed to 4: this version. Between rounds a flat voxel preview
     (orthographic splats of the same grid) and a voxel check for holes, ropes and lanterns seen from above picked
     the variants (fix1/var).

Faults that remain: two lanterns hang side by side on the screen's left and one on the right, a pair more than a
staggered chandelier (their heights differ by only 0.5-1 stud); the lanterns are plain glowing 3 x 3 boxes with dark
rings, which read as box lanterns (andon) more than round chochin, and in the render the Neon is mustard (in the game it
glows warm yellow); the side lantern's cap is under the right puff's edge in gdrop; seen straight from above about half
of the two +X lanterns' tops show past the crown's front-left edge; the puffs keep the family's straight-sided drums,
and at screen right the pit puff's lit top and the summit's ring meet at z 18, so a 1-stud summit corner stands up
between them in gdrop; in gstop the deep row under the pit puff and the core's tuck make one dark band about 2.5 studs
tall across the crown's middle; the rope is dark green and reads as a stem on the cap close up; the crown is 16 deep
(18 before the fix); the petals are two small pale tiles at the foot.
"""
import numpy as np

INDEX = 1
NAME = 'BlossomLanternTree'
BOUNDS = ((-11, 11), (-11, 11), (0, 21))
CROWN = ['blossomB', 'blossomA', 'blossomC']
SETUP = dict(collide=[], foliage=list(CROWN), shadow=True, budget=2400, meshes=10)
COLOURS = {}

UNDER, BODY, LIT = CROWN          # deep underside, body, lit top
BARK, BARK_DARK = 'trunkA', 'trunkB'

# crown lobes, each a stepped dome of 2-stud layers whose faces lie on even heights (the S / L parity):
# (name, cx, cy, lit, [(z0, half-width x, half-width y[, dx, dy, deep]), ...] bottom layer first). A layer's footprint
# is a superellipse (power P_XY) on the whole-stud lattice centred at (cx + dx, cy + dy), so a top of 5 x 6 or more is
# a rounded square, never a plus. deep: the whole layer takes the deep underside tone (a tuck under a puff, the core).
P_XY = 2.4
LOBES = [
    ('summit', 0.0, -2.5, True, [(12, 4, 4), (14, 5.5, 5), (16, 6, 5.5), (18, 4, 3.5)]),
    ('right', -5.5, -0.5, True, [(10, 2.5, 2.5, 1, -0.5, True), (12, 4.5, 4.5), (14, 3.5, 3.5)]),
    ('left', 7.0, -1.5, True, [(12, 3, 3.5), (14, 3.5, 4), (16, 2.5, 3)]),
    ('pit', -2.0, 4.5, True, [(12, 3.5, 3), (14, 4, 3.5), (16, 3, 2.5)]),
    ('core', 0.0, 0.0, False, [(10, 2, 3, 0, 0, True), (12, 4, 4)]),
]
TRUNK_TOP = 12
SHADE_Z = 9
LIMBS = [
    # to the +X lobe, behind the two +X lanterns, ending inside the lobe
    ((1, 3, -1, 1, 7, 10), (2, 4, -2, 0, 8, 12), (3, 5, -2, 0, 9, 12), (4, 7, -2, 0, 10, 13)),
    # to the -X lobe, ending inside it
    ((-2, 0, -1, 1, 7, 10), (-3, -1, -1, 1, 8, 11), (-4, -2, -1, 1, 9, 12), (-7, -3, -1, 1, 10, 13)),
]
# lanterns: (cx, cy, top of the cap, body height); 2 x 2 x 1 roof cap, 3 x 3 glowNeon body, 2 x 2 x 1 roof base,
# 1 x 1 x 1 pop tassel, hung on a 1 x 1 rope up to the first solid cell above
LANTERNS = [(9.0, 1.5, 10.0, 3.5), (-8.5, 0.0, 10.5, 3.5), (5.0, 2.0, 11.0, 3.5)]
PETALS = [(0, 2, 2, 4), (-2, -1, 1, 3)]
LIT_ROWS = 2


def _shift(a, dx, dy, dz):
    """a shifted by (dx, dy, dz) cells: out[i] = a[i + d] (zero outside)"""
    out = np.zeros_like(a)
    src, dst = [], []
    for d, n in zip((dx, dy, dz), a.shape):
        if d >= 0:
            src.append(slice(d, n)); dst.append(slice(0, n - d))
        else:
            src.append(slice(0, n + d)); dst.append(slice(-d, n))
    out[tuple(dst)] = a[tuple(src)]
    return out


def crown(g):
    X, Y, Z = g.X, g.Y, g.Z
    XL, YL = np.floor(X) + 0.5, np.floor(Y) + 0.5
    n = len(LOBES)
    depth = np.full((n,) + X.shape, np.inf)          # how far out a cell sits in each lobe (0 centre, 1 edge)
    deep = np.zeros(X.shape, bool)
    for i, (_, cx, cy, lit, layers) in enumerate(LOBES):
        for z0, hx, hy, *rest in layers:
            dx, dy, dp = (list(rest) + [0, 0, False])[:3]
            d = (np.abs(XL - cx - dx) / hx) ** P_XY + (np.abs(YL - cy - dy) / hy) ** P_XY
            m = (Z > z0) & (Z < z0 + 2) & (d < 1)
            depth[i][m] = np.minimum(depth[i][m], d[m])
            if dp:
                deep |= m
    inside = np.isfinite(depth).any(0)
    owner = depth.argmin(0)
    tone = np.full(X.shape, BODY, object)
    below1 = _shift(inside, 0, 0, -1)
    below2 = _shift(inside, 0, 0, -2)
    exposed = inside & (~below1 | ~below2)
    for i, (_, cx, cy, lit, layers) in enumerate(LOBES):
        mine = inside & (owner == i)
        if not mine.any():
            continue
        top, bottom = layers[-1][0] + 2, layers[0][0]
        if lit:
            tone[mine & (Z > top - LIT_ROWS * 0.5)] = LIT
        # a ledge whose own lobe continues 2 studs down within 1 stud sideways is a dome step: it stays body (a dark
        # row under every step stripes the crown); the lobe's bottom layer and ledges over air or another lobe go deep
        down = _shift(mine, 0, 0, -4)
        near = np.zeros_like(down)
        for dx in (-2, 0, 2):
            for dy in (-2, 0, 2):
                near |= _shift(down, dx, dy, 0)
        tone[mine & exposed & ((Z < bottom + 1) | ~near)] = UNDER
    tone[inside & deep] = UNDER
    for key in CROWN:
        g.paint(inside & (tone == key), key)
    return inside


def trunk(g):
    g.box(-2, 2, -1, 1, 0, 1, BARK_DARK)
    g.box(-1, 1, -2, 2, 0, 1, BARK_DARK)
    bark = g.box(-1, 1, -1, 1, 1, TRUNK_TOP, BARK)
    for limb in LIMBS:
        for b in limb:
            bark |= g.box(*b, BARK)
    g.paint(bark & (g.Z > SHADE_Z), BARK_DARK)


def lantern(g, cx, cy, top, body):
    """a paper lantern of stepped boxes: rope, 2 x 2 roof cap (1), 3 x 3 glowNeon body, 2 x 2 roof base (1), pop
    tassel (1 x 1 x 1)"""
    X, Y, Z = g.X, g.Y, g.Z
    ax, ay = np.abs(X - cx), np.abs(Y - cy)
    occ = g.key > 0
    col = (ax < 0.5) & (ay < 0.5)
    zs = Z[col & occ & (Z > top)]
    assert zs.size, f'lantern at ({cx}, {cy}) has nothing above it to hang from'
    rope_top = zs.min()
    g.paint(col & (Z > top) & (Z < rope_top) & ~occ, 'rope')
    sq = lambda h: (ax < h) & (ay < h)
    rows = ((1.0, sq(1), 'roof'), (body, sq(1.5), 'glowNeon'), (1.0, sq(1), 'roof'), (1.0, sq(0.5), 'pop'))
    z = top
    for h, shape, key in rows:
        g.paint(shape & (Z < z) & (Z > z - h), key, stud=key != 'glowNeon')
        z -= h


def petals(g):
    for x0, x1, y0, y1 in PETALS:
        g.box(x0, x1, y0, y1, 0, 0.5, LIT)


def build(g):
    trunk(g)
    crown(g)
    for cx, cy, top, body in LANTERNS:
        lantern(g, cx, cy, top, body)
    petals(g)
    # rule 19 (coordinator, 2026-12-08): two half-stud see-through slivers closed, one cell each
    g.box(3.0, 3.5, 0.5, 1.0, 7.0, 8.0, 'trunkA')       # between the +X lantern and its limb
    g.box(-7.5, -7.0, 0.0, 0.5, 10.0, 10.5, 'blossomB')  # between the -X lantern's roof and the puff
