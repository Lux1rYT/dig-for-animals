"""BlossomTreeM (biome 1, Blossom Valley), design round 1, designer B (angle: craft and story), 2026-12-06.
Scratch candidate for props_b01/BlossomTreeM.py. Views and sheet: out/b01r1/tree_b (mine_vs_today.jpg).

The idea: a well-grown garden cherry (a Somei-yoshino as it stands in a Japanese garden), built in bricks. A short,
thick trunk on flared roots forks low into scaffold limbs; the blossom sits on them as four clustered lobes, each lit on
its own cap, with a deep magenta row under every overhang; no shared white cap. Petals have fallen toward the pit.

Form, 13 x 14 x 17 studs (x -7..6, y -7..7, z 0..17; today's box is x -8..7, y -8..8, z 0..17), bottom to top:
  roots   z 0-2    trunkB. A pinwheel of four 2 x 2 root buttresses round the trunk at z 0-1 (the dark ground row; the
                   +X one is 1 stud long, the others 2), three of them with a 1-stud shoulder at z 1-2: a 2-step flare.
  trunk   z 0-5    trunkA, 3 x 3, solid.
  limbs   z 4-10   2 x 2 steps that climb 2 studs per stud out. Two trunkA limbs fork in a V toward the pit (+Y), one to
                   each side, and a trunkB limb runs back (-Y) under the crest. The +X (screen-left) limb shows under
                   the crown in the drop view, climbing into the left lobe: story detail 1.
  crown   z 9-17   soft (every crown key is in SETUP foliage). Four lobes, each a stack of 2-stud layers that start on
                   odd z (M and XL step on odd heights, S and L on even, so two crowns of a grove never share a face
                   plane), whole-stud discs or ovals with a low-frequency wobble (3 bumps round, 6-8 %) so no lobe is a
                   perfect cylinder, each layer narrower than the one under or over it where it can be (a dome):
                     crest  (-1, -2.5) radii 3 / 4 / 2.5 at z 11 / 13 / 15, the high back-centre lobe (top z 17)
                     right  (-4.5, -2) 2 / 3 / 2 at z 9 / 11 / 13 (screen right)
                     left   (3, -0.5)  2 / 3 / 2 at z 9 / 11 / 13 (screen left)
                     front  (-2, 3)    ovals 3.5 x 3 / 2.5 x 2 at z 9 / 11, the low lobe toward the pit, set to
                                       screen right so the left limb and the trunk show beside it
                   Tones: blossomA body; blossomC on the top stud of each lobe's top layer (its lit cap and a 1-stud lip,
                   so each cluster reads apart); blossomB on the bottom stud of every overhang (the dark row that stands
                   in for the shadow, and the notches between lobes); one blossomTop highlight (5 cells) on the crest's
                   cap, toward the pit. The underside steps up from z 9 at the sides to z 11 under the crest.
  petals  z 0-0.5  four blossomC tiles (1 x 1 and 2 x 1 studs) trailing from the +Y root toward the pit, inside the box
                   and clear of every group neighbour: story detail 2. They are grounded pieces (5 pieces in all).

Why the sizes: check_groups decides the crown's reach. In GroveT2 BlossomTreeL stands at (8, 2) in this tree's frame
(trunk x 6..10, y 0..4, z 0..11, a branch to (3, 4, 11.5)) and its crown covers most of the +X half above z 10; in
GroveT2Five the S crowns stand at (-8, -2) and (8, -3); Garden and NorthGarden put lanterns, flower patches, a planter
and boulders round the foot below z 8. So the crown starts at z 9, and on the +X side and low on the -X side it stays
inside today's crown (only the back and the pit side may grow past it). The limbs (solid) keep out of every neighbour crown: hence the V toward the pit.

Value steps under the flat light, top to bottom: blossomTop highlight, blossomC caps, blossomA body, blossomB under
rows, trunkA trunk and limbs, trunkB roots (the ground row), blossomC petals on the sage deck.

Rules: 770 triangles (budget 1500), 6 tone meshes (cap 7), smooth top share 2 %, no new colours. Crown faces on odd z.
Trunk 3 x 3, limbs 2 x 2 (the cut rule's tree exception). check_prop: CHECK OK; check_groups --index=1: GROUPS OK.

Faults that remain: the lobes are still stacked discs, so up close they read as flat-topped pillows with striped walls
(lip, body, dark row) rather than soft clouds; the crown is narrower than today's (13 against 15, held in by the grove
neighbours), so at range it is a taller, narrower tree; the front lobe sits in the middle of the drop view as a second
cap; the crest highlight is a plus shape (a cross from straight above); the loose petal tiles can read as crumbs.

Axes: voxkit/Blender, X right, Y back (+Y = the pit side, where the camera is), Z up; origin = middle of the
footprint on the ground.
"""
import numpy as np

INDEX = 1
NAME = 'BlossomTreeM'
BOUNDS = ((-9, 8), (-9, 9), (0, 18))
CROWN = ('blossomB', 'blossomA', 'blossomC', 'blossomTop')   # deep underside, body, light, highlight
SETUP = dict(collide=[], foliage=list(CROWN), shadow=True, budget=1500, meshes=7)
COLOURS = {}

# ------------------------------------------------------------------------------------------------ the crown
# every layer is 2 studs tall and starts on an odd z (M and XL step on odd heights, S and L on even, so two crowns of a
# grove never share a face plane); radii are tested on whole-stud column centres, so studs land on every top
LOBES = [  # (name, x, y, {layer bottom z: radius or (rx, ry)}, lumpiness (amplitude, phase))
    ('crest', -1.0, -2.5, {11: 3.0, 13: 4.0, 15: 2.5}, (0.08, 0.5)),
    ('right', -4.5, -2.0, {9: 2.0, 11: 3.0, 13: 2.0}, (0.08, 2.0)),
    ('left', 3.0, -0.5, {9: 2.0, 11: 3.0, 13: 2.0}, (0.08, 6.0)),
    ('front', -2.0, 3.0, {9: (3.5, 3.0), 11: (2.5, 2.0)}, (0.06, 1.0)),
]
HIGHLIGHT = [('crest', 0.5, 1.0, 1.2)]   # (lobe, dx, dy, radius): a blossomTop patch on its top

# ------------------------------------------------------------------------------------------------ the wood
TRUNK = (-1.5, 1.5, -1.5, 1.5, 0, 5)           # 3 x 3 up to the fork
ROOTS = [  # (x0, x1, y0, y1, z0, z1): a pinwheel of root buttresses, the ground row and a 1-stud shoulder
    (1.5, 2.5, -1.5, 0.5, 0, 1), (-3.5, -1.5, -0.5, 1.5, 0, 1), (-0.5, 1.5, 1.5, 3.5, 0, 1), (-1.5, 0.5, -3.5, -1.5, 0, 1),
    (-2.5, -1.5, -0.5, 1.5, 1, 2), (-0.5, 1.5, 1.5, 2.5, 1, 2), (-1.5, 0.5, -2.5, -1.5, 1, 2),
]
LIMBS = {  # 2 x 2 limbs that climb 2 studs per stud out: (x, y, z0, z1) centres of each step, colour
    'frontright': ([(-1.5, 0.5, 5, 7), (-2.0, 1.5, 7, 9)], 'trunkA'),
    'frontleft': ([(1.5, 0.5, 5, 7), (2.5, 1.0, 7, 9)], 'trunkA'),
    'back': ([(0.0, -2.0, 4, 6), (0.5, -3.0, 6, 8), (0.5, -4.0, 8, 10)], 'trunkB'),
}
PETALS = [(-2.5, -1.5, 3.0, 4.0), (-0.5, 1.5, 4.0, 5.0), (2.0, 3.0, 2.5, 3.5), (0.5, 1.5, 6.0, 7.0)]   # fallen petals, +Y


def col(c):
    """the whole-stud column centre a cell centre falls in"""
    return np.floor(c) + 0.5


def build(g):
    X, Y, Z = g.X, g.Y, g.Z
    cx, cy = col(X), col(Y)
    # crown occupancy, and which cells sit in some lobe's top layer
    crown = np.zeros(g.n, bool)
    toplayer = np.zeros(g.n, bool)
    lobe_top = {}
    for name, x, y, layers, (amp, ph) in LOBES:
        top = max(layers)
        lobe_top[name] = (x, y, top + 2)
        wob = 1 + amp * np.sin(3 * np.arctan2(cy - y, cx - x) + ph)
        for z0, r in layers.items():
            rx, ry = (r, r) if np.isscalar(r) else r
            m = (((cx - x) / rx) ** 2 + ((cy - y) / ry) ** 2 < wob ** 2) & (Z > z0) & (Z < z0 + 2)
            crown |= m
            if z0 == top:
                toplayer |= m & (Z > z0 + 1)      # the top stud of the lobe's top layer: its lit cap
    # the bottom stud of every overhang (crown only, so the dark row runs on round the limbs)
    below1 = np.zeros_like(crown); below1[:, :, 1:] = crown[:, :, :-1]
    below2 = np.zeros_like(crown); below2[:, :, 2:] = crown[:, :, :-2]
    under = crown & ~(below1 & below2)
    g.paint(crown, 'blossomA')
    g.paint(crown & toplayer, 'blossomC')
    for name, dx, dy, r in HIGHLIGHT:
        x, y, ztop = lobe_top[name]
        m = crown & ((cx - x - dx) ** 2 + (cy - y - dy) ** 2 < r * r) & (Z > ztop - 1) & (Z < ztop)
        g.paint(m, 'blossomTop')
    g.paint(under, 'blossomB')
    # trunk, roots and limbs
    g.box(*TRUNK, 'trunkA')
    for b in ROOTS:
        g.box(*b, 'trunkB')
    for steps, key in LIMBS.values():
        for x, y, z0, z1 in steps:
            g.box(x - 1, x + 1, y - 1, y + 1, z0, z1, key)
    for x0, x1, y0, y1 in PETALS:
        g.box(x0, x1, y0, y1, 0, 0.5, 'blossomC')
