"""Plot fence levels (2026-12-18, Max through the master chat): "different upgrade styles for the fences (players plots).
For each upgrade they can equip 2 more pets. Max pets are 20 so level 1 is max 10 pets." Six levels, 10 to 20 pets.

STYLE SHEET STAGE: six looks for Max to pick from; nothing here is imported or wired. In the hub kit's look (props.py:
voxkit, half-stud grid, studs on every face that is whole studs both ways, one mesh per colour).

Every level keeps today's plot layout, so the generator places it as it places the hub v2 fence (gen/PropSwap.fence):
a post 2 x 2 on the ground every 8 studs, a bay 6 long between two posts' faces, 1 thick, its boards between 1 and 4
studs up (the colliding slab), and a gate with 12 studs clear between its posts (centred at +-7) whose rail stubs
reach x = +-9, where the next bay starts. Caps and ornaments may reach past a post's 2 x 2, never into the path
strip by more than half a stud.

Pieces per level n: Fence<n>Post, Fence<n>Bay, Fence<n>Gate (front -Y, the side that faces the ring path). Views for
the sheet: Fence<n>View, a gate between one bay and one post on each side, as the plot's front shows it.
"""
import numpy as np
import props as hub
from voxkit import CELL

PALETTE = dict(hub.PALETTE)
PALETTE.update({                                   # new keys (the world chat's OK before an import)
    'picket': (248, 244, 234, 'plastic'),          # L2 painted boards
    'picketShade': (206, 196, 182, 'plastic'),     # L2 rails, caps and feet
    'timber': (112, 76, 50, 'plastic'),            # L3 mine timbers
    'timberLight': (156, 108, 68, 'plastic'),      # L3 beams
    'ropeLight': (214, 184, 126, 'plastic'),       # L3 rope
    'lanternGlow': (255, 186, 84, 'neon'),         # L3 lantern glass
    'blossomA': (255, 150, 196, 'plastic'),        # L4 blossom hedge
    'blossomB': (255, 196, 222, 'plastic'),        # L4 blossom lit top
    'slate': (74, 82, 108, 'plastic'),             # L5 cave stone
    'slateLight': (112, 122, 152, 'plastic'),      # L5 cave stone, top course
    'crystal': (96, 220, 255, 'plastic'),          # L5 crystals
    'crystalGlow': (160, 240, 255, 'neon'),        # L5 crystal tips
    'gold': (255, 198, 62, 'plastic'),             # L6 gold
    'goldShade': (214, 146, 36, 'plastic'),        # L6 gold bands
    'ruby': (232, 38, 84, 'plastic'),              # L6 gems
    'emerald': (40, 204, 120, 'plastic'),          # L6 gems
    'diamond': (200, 246, 255, 'neon'),            # L6 the gate's crown gem
})

GATE_IN = 6        # inner face of a gate post (12 clear)
REACH = 9          # where the gate's stubs end and the first bay starts


def boards(g, x0, x1, colour, heights=(1, 3.5), tall=0.5, y=(-0.5, 0.5)):
    for z0 in heights:
        g.box(x0, x1, y[0], y[1], z0, z0 + tall, colour)


def stubs(g, colour, **kw):
    for sx in (-1, 1):
        boards(g, min(8 * sx, REACH * sx), max(8 * sx, REACH * sx), colour, **kw)


def gate_posts(g, colour, z1, w=2):
    for sx in (-1, 1):
        a, b = sorted((sx * GATE_IN, sx * (GATE_IN + w)))
        g.box(a, b, -w / 2, w / 2, 0, z1, colour)


# ------------------------------------------------------------------------------------------- L1 Ranch Rails (today's)
L1 = (hub.fence_post, hub.fence_rails, hub.fence_gate)


# ------------------------------------------------------------------------------------------- L2 Picket Paddock
def l2_post(g):
    g.box(-1, 1, -1, 1, 0, 0.5, 'picketShade')
    g.box(-1, 1, -1, 1, 0.5, 6, 'picket')
    g.box(-1, 1, -1, 1, 6, 6.5, 'picketShade')
    g.box(-0.5, 0.5, -0.5, 0.5, 6.5, 7, 'picketShade')


def l2_bay(g):
    boards(g, -3, 3, 'picketShade', heights=(1.5, 3.5), y=(0, 0.5))
    for x0, top in ((-2.5, 4.5), (-0.5, 5), (1.5, 4.5)):        # a small scallop
        g.box(x0, x0 + 1, -0.5, 0, 0.5, top, 'picket')


def l2_gate(g):
    for sx in (-1, 1):
        a, b = sorted((sx * GATE_IN, sx * (GATE_IN + 2)))
        g.box(a, b, -1, 1, 0, 0.5, 'picketShade')
        g.box(a, b, -1, 1, 0.5, 8, 'picket')
        g.box(a, b, -1, 1, 8, 8.5, 'picketShade')
        c = (a + b) / 2
        g.box(c - 0.5, c + 0.5, -0.5, 0.5, 8.5, 10.5, 'picketShade')
    g.box(-6, 6, -0.5, 0.5, 8, 9, 'accentBar')                   # the plot's colour, a gently arched sign bar
    g.box(-4, 4, -0.5, 0.5, 9, 9.5, 'accentBar')
    stubs(g, 'picketShade', heights=(1.5, 3.5), y=(0, 0.5))
    for sx in (-1, 1):
        x0 = 8 if sx > 0 else -9
        g.box(x0, x0 + 1, -0.5, 0, 0.5, 4.5, 'picket')


# ------------------------------------------------------------------------------------------- L3 Dig Site
def lantern(g, x, y, z):
    """a hanging lantern 1 x 1 x 1.5 (glass) under a 1 x 1 cap, hung from z + 2"""
    g.box(x - 0.5, x + 0.5, y - 0.5, y + 0.5, z, z + 1.5, 'lanternGlow', stud=False)
    g.box(x - 0.5, x + 0.5, y - 0.5, y + 0.5, z + 1.5, z + 2, 'metalDark')


def l3_post(g):
    g.box(-1, 1, -1, 1, 0, 7, 'timber')
    g.box(-1.5, 1.5, -1.5, 1.5, 7, 7.5, 'timberLight')                # a flat cap block
    g.box(-0.5, 0.5, -1.5, -1, 5.5, 6, 'metalDark')                   # the hook on the path side
    lantern(g, 0, -1.5, 3.5)


def l3_bay(g):
    boards(g, -3, 3, 'timberLight', heights=(1, 3), tall=1)
    for x0, x1, z in ((-3, -2, 6.5), (-2, -1, 6), (-1, 1, 5.5), (1, 2, 6), (2, 3, 6.5)):
        g.box(x0, x1, -0.5, 0, z, z + 0.5, 'ropeLight', stud=False)      # the rope's sag, post top to post top


def l3_gate(g):
    gate_posts(g, 'timber', 11)
    g.box(-9, 9, -1, 1, 11, 13, 'timberLight')                         # the lintel
    for sx in (-1, 1):                                                 # knee braces, stepped
        for i in range(3):
            x0 = sx * (GATE_IN - i)
            a, b = sorted((x0, x0 - sx))
            g.box(a, b, -0.5, 0.5, 10 - i, 11, 'timber')
    g.box(-4, 4, -0.5, 0.5, 13, 16, 'accent')                           # the plot's sign over the entrance
    # a shovel crossed with a pick on the sign's face (path side), whole studs: the dig site's mark
    for (x, z) in ((-2, 13.5), (-1, 14), (0, 14.5), (1, 15), (2, 15.5)):
        g.box(x - 0.5, x + 0.5, -1, -0.5, z - 0.5, z + 0.5, 'metalDark')
    for (x, z) in ((2, 13.5), (1, 14), (-1, 15), (-2, 15.5)):
        g.box(x - 0.5, x + 0.5, -1, -0.5, z - 0.5, z + 0.5, 'timberLight')
    for sx in (-1, 1):                                                 # two lanterns hung under the lintel
        lantern(g, sx * 4.5, 0, 8.5)
        g.box(sx * 4.5 - 0.5, sx * 4.5 + 0.5, -0.5, 0.5, 10.5, 11, 'metalDark')
    stubs(g, 'timberLight', heights=(1, 3), tall=1)


# ------------------------------------------------------------------------------------------- L4 Blossom Wall
def blossom(g, cx, cy, cz, rx, ry, rz, seed=0):
    g.blob(cx, cy, cz, rx, ry, rz, lambda X, Y, Z: np.where(Z > cz + rz * 0.35, 'blossomB', 'blossomA'),
           grain=1.0, lumpy=0.12, seed=seed, power=2.6)


def l4_post(g):
    g.box(-1, 1, -1, 1, 0, 5.5, 'stone')
    g.box(-1.5, 1.5, -1.5, 1.5, 5.5, 6, 'stoneDark')
    blossom(g, 0, 0, 7, 1.6, 1.6, 1.2, seed=2)


def l4_bay(g):
    g.box(-3, 3, -0.5, 0.5, 0, 2.5, 'stone')
    g.box(-3, 3, -0.5, 0.5, 2.5, 3, 'stoneDark')
    for x, cz, seed in ((-2, 4.4, 1), (0.5, 4.8, 2), (2.5, 4.3, 3)):        # three clumps, so the hedge reads as one
        blossom(g, x, 0, cz, 1.8, 1.3, 1.6, seed=seed)
    g.cut(-9, -3, -3, 3, 0, 9)
    g.cut(3, 9, -3, 3, 0, 9)


def l4_gate(g):
    for sx in (-1, 1):
        a, b = sorted((sx * GATE_IN, sx * (GATE_IN + 2)))
        g.box(a, b, -1, 1, 0, 8.5, 'stone')
        g.box(a - 0.5, b + 0.5, -1.5, 1.5, 8.5, 9, 'stoneDark')
    # the blossom arch: a stepped half ring over the opening, 2 thick, from post top to post top
    def ring(X, Y, Z):
        r = np.sqrt(X ** 2 + (Z - 9) ** 2)
        return (r > 5.5) & (r < 8.2) & (Z > 9) & (np.abs(Y) < 1.2)
    g.shape(ring, lambda X, Y, Z: np.where(Z > 9 + 0.55 * np.sqrt(np.maximum(0, 49 - X ** 2)), 'blossomB', 'blossomA'))
    g.box(-2, 2, -1.5, -1, 12, 15.5, 'accent')                         # the plot's banner, hung on the arch's face
    for sx in (-1, 1):
        x0 = 8 if sx > 0 else -9
        g.box(x0, x0 + 1, -0.5, 0.5, 0, 2.5, 'stone')
        g.box(x0, x0 + 1, -0.5, 0.5, 2.5, 3, 'stoneDark')


# ------------------------------------------------------------------------------------------- L5 Crystal Cavern
def shard(g, x, y, z0, h, w=2):
    """a crystal: w x w for most of its height, a 1 x 1 glowing tip"""
    h0 = max(1.0, h - 1.5)
    g.box(x - w / 2, x + w / 2, y - w / 2, y + w / 2, z0, z0 + h0, 'crystal')
    g.box(x - 0.5, x + 0.5, y - 0.5, y + 0.5, z0 + h0, z0 + h, 'crystalGlow', stud=False)


def l5_post(g):
    g.box(-1, 1, -1, 1, 0, 6.5, 'slate')
    g.box(-1.5, 1.5, -1.5, 1.5, 6.5, 7, 'slateLight')
    shard(g, 0, 0, 7, 3)


def l5_bay(g):
    g.box(-3, 3, -0.5, 0.5, 0, 1.5, 'slate')
    g.box(-3, 3, -0.5, 0.5, 4, 4.5, 'slateLight')
    for x, h in ((-2, 2.5), (0, 2.5), (2, 2.5)):
        g.box(x - 0.5, x + 0.5, -0.5, 0.5, 1.5, 4, 'crystal')
    g.box(-0.5, 0.5, -0.5, 0.5, 4.5, 5.5, 'crystalGlow', stud=False)


def l5_gate(g):
    for sx in (-1, 1):
        c = sx * (GATE_IN + 1)
        g.box(c - 1.5, c + 1.5, -1.5, 1.5, 0, 2, 'slate')
        g.box(c - 1, c + 1, -1, 1, 2, 11, 'crystal')
        g.box(c - 0.5, c + 0.5, -0.5, 0.5, 11, 13, 'crystalGlow', stud=False)
        g.box(c + sx * 1, c + sx * 2, -0.5, 0.5, 2, 6, 'crystal')            # a smaller shard on the outer side
    g.box(-8, 8, -1, 1, 9, 10.5, 'slate')                                       # the lintel between the crystals
    g.box(-8, 8, -1, 1, 10.5, 11, 'slateLight')
    shard(g, 0, 0, 11, 5)
    g.box(-2, 2, -1.5, -1, 8, 10.5, 'accent')                                    # the plot's banner, on the lintel's face
    stubs(g, 'slateLight', heights=(4,), tall=0.5)
    for sx in (-1, 1):
        x0 = 8 if sx > 0 else -9
        g.box(x0, x0 + 1, -0.5, 0.5, 0, 1.5, 'slate')


# ------------------------------------------------------------------------------------------- L6 Gem Hoard
def gem(g, x, y, z, colour, big=False):
    """a cut gem on its point: 1 x 1, 2 x 2, 1 x 1 (big: 2, 3 wide... kept on the half-stud grid as 2 x 2, 3 x 3)"""
    if big:
        g.box(x - 1, x + 1, y - 1, y + 1, z, z + 1, colour, stud=False)
        g.box(x - 1.5, x + 1.5, y - 1.5, y + 1.5, z + 1, z + 2.5, colour, stud=False)
        g.box(x - 1, x + 1, y - 1, y + 1, z + 2.5, z + 3.5, colour, stud=False)
    else:
        g.box(x - 0.5, x + 0.5, y - 0.5, y + 0.5, z, z + 0.5, colour, stud=False)
        g.box(x - 1, x + 1, y - 1, y + 1, z + 0.5, z + 1.5, colour, stud=False)
        g.box(x - 0.5, x + 0.5, y - 0.5, y + 0.5, z + 1.5, z + 2, colour, stud=False)


def l6_post(g):
    g.box(-1, 1, -1, 1, 0, 0.5, 'goldShade')
    g.box(-1, 1, -1, 1, 0.5, 6.5, 'gold')
    g.box(-1.5, 1.5, -1.5, 1.5, 6.5, 7, 'goldShade')
    g.box(-0.5, 0.5, -0.5, 0.5, 7, 7.5, 'gold')
    gem(g, 0, 0, 7.5, 'ruby')


def l6_bay(g):
    g.box(-3, 3, -0.5, 0.5, 1, 1.5, 'goldShade')
    g.box(-3, 3, -0.5, 0.5, 3.5, 4.5, 'gold')
    for x in (-2, 2):
        g.box(x - 0.5, x + 0.5, -0.5, 0.5, 1.5, 3.5, 'gold')                     # balusters
    g.box(-1, 1, -0.5, 0.5, 1.5, 3.5, 'emerald', stud=False)                    # a gem set in the middle


def l6_gate(g):
    for sx in (-1, 1):
        a, b = sorted((sx * GATE_IN, sx * (GATE_IN + 2)))
        g.box(a, b, -1, 1, 0, 0.5, 'goldShade')
        g.box(a, b, -1, 1, 0.5, 10, 'gold')
        g.box(a - 0.5, b + 0.5, -1.5, 1.5, 10, 10.5, 'goldShade')
        gem(g, (a + b) / 2, 0, 10.5, 'emerald')
    def ring(X, Y, Z):                                                           # a golden arch
        r = np.sqrt(X ** 2 + (Z - 10) ** 2)
        return (r > 6) & (r < 7.6) & (Z > 10) & (np.abs(Y) < 0.6)
    g.shape(ring, 'gold')
    gem(g, 0, 0, 16.5, 'diamond', big=True)
    g.box(-2, 2, -1, -0.5, 14, 16.5, 'accent')                                   # the plot's plaque, on the arch's face
    stubs(g, 'gold', heights=(3.5,), tall=1)
    for sx in (-1, 1):
        x0 = 8 if sx > 0 else -9
        g.box(x0, x0 + 1, -0.5, 0.5, 1, 1.5, 'goldShade')


LEVELS = {
    1: ('Ranch Rails', L1),
    2: ('Picket Paddock', (l2_post, l2_bay, l2_gate)),
    3: ('Dig Site', (l3_post, l3_bay, l3_gate)),
    4: ('Blossom Wall', (l4_post, l4_bay, l4_gate)),
    5: ('Crystal Cavern', (l5_post, l5_bay, l5_gate)),
    6: ('Gem Hoard', (l6_post, l6_bay, l6_gate)),
}

POST_B = ((-2, 2), (-2.5, 2.5), (0, 11))
BAY_B = ((-3, 3), (-2, 2), (0, 8))
GATE_B = ((-10, 10), (-2.5, 2.5), (0, 21))

PROPS = {}
for n, (_, (post, bay, gate)) in LEVELS.items():
    PROPS[f'Fence{n}Post'] = (post, POST_B, dict(collide=[], shadow=True))
    PROPS[f'Fence{n}Bay'] = (bay, BAY_B, dict(collide=[], shadow=True))
    PROPS[f'Fence{n}Gate'] = (gate, GATE_B, dict(collide=[], accent=['accent', 'accentBar'], shadow=True))


def _place(g, fn, dx):
    hi = g.lo + np.array(g.n) * CELL
    tmp = g.__class__(*[(float(a), float(b)) for a, b in zip(g.lo, hi)])
    fn(tmp)
    k = int(round(dx / CELL))
    assert not tmp.key[:max(0, -k)].any() and not tmp.key[tmp.key.shape[0] - max(0, k):].any(), 'a piece would wrap'
    key, stud = np.roll(tmp.key, k, axis=0), np.roll(tmp.stud, k, axis=0)
    for idx in np.unique(key[key > 0]):
        m = key == idx
        g.paint(m, tmp.names[idx - 1])
        g.stud[m] = stud[m]


def _view(post, bay, gate):
    def build(g):
        _place(g, gate, 0)
        for sx in (-1, 1):
            _place(g, bay, sx * 12)
            _place(g, post, sx * 16)
    return build


SHEET_ACCENT = (46, 196, 196)                     # the sheet shows the gate in one plot's colour (WorldConfig plotAccents: teal)
VIEW_PALETTE = dict(PALETTE, accent=SHEET_ACCENT + ('plastic',), accentBar=SHEET_ACCENT + ('plastic',))

VIEW_PROPS = {}
for n, (_, (post, bay, gate)) in LEVELS.items():
    VIEW_PROPS[f'Fence{n}View'] = (_view(post, bay, gate), ((-18.5, 18.5), (-3, 3), (0, 21)), dict(collide=[], shadow=True, order=n))
