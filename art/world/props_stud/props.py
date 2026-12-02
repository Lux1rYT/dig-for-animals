"""The world prop kit in the stud voxel look: what each prop is made of. Shapes only (see voxkit.py for the kit).

Every prop replaces a block-built model the hub generator makes today (`gen/WorldConfig.luau`: `Hub.kit`, `Hub.plot`)
and keeps its name, so a later swap can clone these where `Art.place` clones the old ones. Sizes follow the old
models (a little chunkier: the stud grid wants whole studs). Colours use the hub's own palette names
(`WorldConfig.Hub.colors`); the two new ones are marked.

Per prop: `build(g)`, the grid's bounds, and how Studio should set it up: which colours collide (`collide`), which are
canopy (`foliage`: CanCollide off, the hub's `Foliage` attribute), which take the plot's colour (`accent`), whether
the prop casts shadows, and which colours may float (rails between posts).
"""
import numpy as np
from voxkit import leaf_tones

# name: (r, g, b, kind). kind: plastic (studs where the faces allow), neon (smooth, Material Neon), water (smooth)
PALETTE = {
    'leafA': (86, 178, 82, 'plastic'),
    'leafB': (108, 200, 96, 'plastic'),
    'leafC': (64, 156, 74, 'plastic'),
    'leafShade': (46, 128, 62, 'plastic'),        # new: the dark underside of a leaf clump (leafC was too close to leafA)
    'trunkA': (152, 102, 64, 'plastic'),
    'trunkB': (128, 84, 52, 'plastic'),
    'wood': (172, 122, 78, 'plastic'),
    'woodDark': (128, 84, 52, 'plastic'),
    'woodLight': (206, 160, 110, 'plastic'),
    'stone': (226, 214, 190, 'plastic'),
    'stoneDark': (176, 160, 136, 'plastic'),
    'stoneShade': (142, 128, 110, 'plastic'),      # new: the shaded foot of a rock
    'rockTop': (214, 210, 200, 'plastic'),         # new: a boulder's lit top (the hub's cream stone read as sugar cubes)
    'rock': (176, 172, 164, 'plastic'),            # new: a boulder's sides
    'rockShade': (132, 128, 124, 'plastic'),       # new: a boulder's foot
    'metalDark': (84, 90, 102, 'plastic'),
    'lampGlow': (140, 118, 60, 'neon'),
    'flowerWhite': (255, 255, 255, 'plastic'),
    'flowerYellow': (255, 221, 84, 'plastic'),
    'flowerOrange': (255, 150, 60, 'plastic'),
    'flowerPink': (255, 138, 178, 'plastic'),      # new: a fourth flower colour
    'crate': (196, 150, 96, 'plastic'),
    'crateDark': (160, 116, 72, 'plastic'),
    'straw': (236, 200, 96, 'plastic'),
    'rope': (120, 96, 70, 'plastic'),
    'water': (84, 196, 232, 'water'),
    'cream': (250, 246, 235, 'plastic'),
    'accent': (250, 246, 235, 'plastic'),          # new name: the gate's posts, recoloured per plot (cream until then)
    'accentBar': (250, 246, 235, 'plastic'),       # new name: the gate's top bar, the same colour, its own mesh (no collision)
    'cloud': (250, 252, 255, 'plastic'),
    'cloudShade': (226, 236, 250, 'plastic'),
}
LEAF = ('leafShade', 'leafA', 'leafB')             # underside, main, lit top
BARK_ROW = 3                                       # studs per bark band


# ---------------------------------------------------------------------------------------------------------- helpers
def bark(X, Y, Z):
    return np.where((np.floor(Z / BARK_ROW) % 2) == 0, 'trunkA', 'trunkB')


def capsule(g, a, b, r, colour, grain=1.0):
    a = np.array(a, float); b = np.array(b, float); ab = b - a

    def fn(X, Y, Z):
        t = np.clip(((X - a[0]) * ab[0] + (Y - a[1]) * ab[1] + (Z - a[2]) * ab[2]) / ab.dot(ab), 0, 1)
        return (X - a[0] - ab[0] * t) ** 2 + (Y - a[1] - ab[1] * t) ** 2 + (Z - a[2] - ab[2] * t) ** 2 < r * r
    return g.shape(fn, colour, grain)


def trunk(g, w, h, flare=1):
    """a square trunk w studs wide (centred), bark bands, a stepped root flare"""
    hw = w / 2
    g.box(-hw, hw, -hw, hw, 0, h, 'trunkA')
    m = (np.abs(g.X) < hw) & (np.abs(g.Y) < hw) & (g.Z < h)
    g.paint(m, bark(g.X[m], g.Y[m], g.Z[m]))
    for step in range(flare):
        o = step + 1
        top = flare - step
        g.box(-hw - o, hw + o, -hw, hw, 0, top, 'trunkB')
        g.box(-hw, hw, -hw - o, hw + o, 0, top, 'trunkB')


def clumps(g, spec, lumpy=0.08):
    """leaf clumps, lowest first so a higher clump's dark underside shades the one below"""
    for (x, y, z, rx, ry, rz, seed) in sorted(spec, key=lambda c: c[2]):
        g.blob(x, y, z, rx, ry, rz, leaf_tones(z, rz, LEAF), grain=1.0, lumpy=lumpy, seed=seed)


def top_z(g, x, y):
    """the height of the highest filled cell above (x, y), or None"""
    i = int(round((x - g.lo[0]) / 0.5)); j = int(round((y - g.lo[1]) / 0.5))
    col = np.nonzero(g.key[i, j, :])[0]
    return None if len(col) == 0 else g.lo[2] + (col.max() + 1) * 0.5


def flower(g, x, y, h, petal, centre):
    """a thin stem and a bloom of whole-stud cubes: four petals round a centre, one stud above the stem's top.
    (x, y) is the bloom centre's corner on the whole-stud grid; h is the stem's height above the bed"""
    g.box(x, x + 0.5, y + 0.5, y + 1, 0.5, 0.5 + h, 'leafA', stud=False)        # thin stem (the half-stud grid)
    z = 0.5 + h
    for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
        g.box(x + dx, x + dx + 1, y + dy, y + dy + 1, z, z + 1, petal)
    g.box(x, x + 1, y, y + 1, z, z + 1, centre)
    g.box(x, x + 1, y, y + 1, z + 1, z + 1.5, centre, stud=False)               # the centre stands a little proud


def crate(g, x0, y0, z0, s, body, frame):
    """a crate s studs on a side: plank panels with studs, a darker frame strip on every edge"""
    m = g.box(x0, x0 + s, y0, y0 + s, z0, z0 + s, body)
    nx = (g.X < x0 + 0.5) | (g.X > x0 + s - 0.5)
    ny = (g.Y < y0 + 0.5) | (g.Y > y0 + s - 0.5)
    nz = (g.Z < z0 + 0.5) | (g.Z > z0 + s - 0.5)
    g.paint(m & ((nx & ny) | (nx & nz) | (ny & nz)), frame)


# ---------------------------------------------------------------------------------------------------------- trees
def tree_s(g):
    trunk(g, 2, 8, flare=1)
    clumps(g, [(-3.0, 1.0, 8.0, 3.0, 3.0, 2.2, 2), (3.0, -1.0, 8.5, 3.0, 3.0, 2.2, 3),
               (0.0, 0.0, 9.8, 4.5, 4.5, 2.8, 1), (0.5, 0.3, 12.3, 3.0, 3.0, 1.9, 4)])


def tree_m(g):
    trunk(g, 3, 15, flare=1)
    capsule(g, (0, 0, 10), (-5, 1, 14), 0.8, 'trunkA')
    capsule(g, (0, 0, 11), (5, -1, 15), 0.8, 'trunkA')
    clumps(g, [(-6.0, 1.0, 14.5, 4.0, 4.0, 3.0, 2), (6.0, -1.0, 15.5, 4.0, 4.0, 3.0, 3),
               (1.0, 6.0, 16.0, 3.6, 3.6, 2.8, 5), (-1.0, -6.0, 15.5, 3.6, 3.6, 2.8, 6),
               (0.0, 0.0, 19.0, 6.0, 6.0, 3.8, 1), (0.5, 0.0, 23.2, 3.8, 3.8, 2.4, 4)], lumpy=0.08)


def tree_l(g):
    """two tiers of clumps with the trunk showing between them: a different outline from TreeM's one round crown"""
    trunk(g, 4, 30, flare=1)
    capsule(g, (0, 0, 13), (-7, 2, 17), 1.0, 'trunkA')
    capsule(g, (0, 0, 14), (7, -2, 17.5), 1.0, 'trunkA')
    clumps(g, [(-7.0, 1.5, 17.0, 4.6, 4.6, 2.6, 2), (7.0, -1.5, 17.5, 4.6, 4.6, 2.6, 3),
               (1.5, 7.0, 17.5, 4.2, 4.2, 2.5, 5), (-1.5, -7.0, 17.0, 4.2, 4.2, 2.5, 6),
               (0.0, 0.0, 18.5, 8.5, 8.5, 3.0, 1)], lumpy=0.06)
    clumps(g, [(-3.5, 1.5, 26.5, 3.6, 3.6, 2.6, 7), (3.5, -1.5, 27.0, 3.6, 3.6, 2.6, 8),
               (0.0, 0.0, 28.0, 5.8, 5.8, 3.2, 9), (0.5, 0.0, 31.8, 3.4, 3.4, 2.1, 4)], lumpy=0.06)


# ---------------------------------------------------------------------------------------------------------- plants
def bush(g):
    clumps(g, [(0.0, 0.0, 2.2, 3.0, 3.0, 2.2, 1), (0.8, 0.4, 3.6, 2.2, 2.2, 1.6, 2)])


def bush_wide(g):
    clumps(g, [(0.0, 0.0, 2.0, 4.6, 2.8, 2.0, 1), (-1.8, 0.0, 3.3, 2.5, 2.0, 1.5, 2), (2.2, -0.3, 3.0, 2.0, 1.8, 1.3, 3)])
    for (x, y, c) in ((-3, -1, 'flowerWhite'), (-1, 1, 'flowerYellow'), (1, -2, 'flowerPink'), (3, 0, 'flowerWhite'), (0, -1, 'flowerYellow')):
        z = top_z(g, x + 0.5, y + 0.5)
        if z is not None:
            g.box(x, x + 1, y, y + 1, z, z + 1, c)


def flowers_a(g):
    g.box(-2.5, 2.5, -2.5, 2.5, 0, 0.5, 'leafC')
    for (x, y, h, petal, centre) in ((-2, -2, 1.5, 'flowerWhite', 'flowerYellow'), (1, -1, 2.5, 'flowerPink', 'flowerYellow'),
                                     (-1, 1, 2.0, 'flowerYellow', 'flowerOrange')):
        flower(g, x, y, h, petal, centre)


def flowers_b(g):
    g.box(-3.5, 3.5, -1.5, 1.5, 0, 0.5, 'leafC')
    for (x, y, h, petal, centre) in ((-3, -1, 1.5, 'flowerOrange', 'flowerYellow'), (0, 0, 2.5, 'flowerWhite', 'flowerYellow'),
                                     (2, -1, 2.0, 'flowerPink', 'flowerYellow')):
        flower(g, x, y, h, petal, centre)


def rock(g):
    def tone(cz, rz):
        return lambda X, Y, Z: np.array(('rockShade', 'rock', 'rockTop'))[np.digitize((Z - cz) / rz, [-0.4, 0.35])]
    g.blob(0.0, 0.0, 1.6, 3.0, 2.5, 2.5, tone(1.6, 2.5), lumpy=0.2, seed=1)
    g.blob(2.9, 1.0, 1.1, 1.8, 1.6, 1.7, tone(1.1, 1.7), lumpy=0.2, seed=2)
    g.blob(-2.9, -1.2, 0.6, 1.3, 1.2, 1.1, tone(0.6, 1.1), lumpy=0.1, seed=3)


# ---------------------------------------------------------------------------------------------------------- town
def lamp(g):
    g.box(-1.5, 1.5, -1.5, 1.5, 0, 1, 'metalDark')
    g.box(-1, 1, -1, 1, 1, 2, 'metalDark')
    g.box(-0.5, 0.5, -0.5, 0.5, 2, 9, 'metalDark')
    g.box(-1.5, 1.5, -1.5, 1.5, 9, 9.5, 'metalDark')
    for sx in (-1.5, 1.0):
        for sy in (-1.5, 1.0):
            g.box(sx, sx + 0.5, sy, sy + 0.5, 9.5, 11.5, 'metalDark')
    g.box(-1, 1, -1, 1, 9.5, 11.5, 'lampGlow', stud=False)
    g.box(-1.5, 1.5, -1.5, 1.5, 11.5, 12, 'metalDark')
    g.box(-1, 1, -1, 1, 12, 12.5, 'metalDark')
    g.box(-0.5, 0.5, -0.5, 0.5, 12.5, 13.5, 'metalDark')


def bench(g):
    for x0 in (-2.5, 2.0):
        g.box(x0, x0 + 0.5, -1, 1, 0, 1.5, 'woodDark')
        g.box(x0, x0 + 0.5, 0.5, 1, 1.5, 4, 'woodDark')
    g.box(-3, 3, -1, 0, 1.5, 2, 'wood')
    g.box(-3, 3, 0, 1, 1.5, 2, 'woodLight')
    g.box(-3, 3, 0.5, 1, 2.5, 3.5, 'wood')


def signpost(g):
    g.box(-0.5, 0.5, -0.5, 0.5, 0, 7, 'woodDark')
    g.box(-1, 1, -1, 1, 7, 7.5, 'woodDark')
    g.box(0.5, 4.5, -0.5, 0.5, 4.5, 6.5, 'cream')
    g.box(4.5, 5, -0.5, 0.5, 5, 6, 'cream')
    g.box(-4.5, -0.5, -0.5, 0.5, 2.5, 4.5, 'woodLight')
    g.box(-5, -4.5, -0.5, 0.5, 3, 4, 'woodLight')


def crates(g):
    crate(g, -3.0, -1.5, 0, 3, 'crate', 'crateDark')
    crate(g, 0.5, -1.0, 0, 3, 'crateDark', 'crate')
    crate(g, -1.0, -1.0, 3, 2, 'crate', 'crateDark')


def barrel(g):
    """an octagonal barrel on the whole-stud grid (4 across, corners cut) so every face carries whole studs:
    staves, two dark hoops, a dark lid inset on top"""
    g.box(-2, 2, -1, 1, 0, 5, 'wood')
    g.box(-1, 1, -2, 2, 0, 5, 'wood')
    for z0 in (1, 3):
        m = (g.Z > z0) & (g.Z < z0 + 1) & (g.key > 0)
        g.paint(m, 'metalDark')
    g.paint((g.Z > 4.5) & (np.abs(g.X) < 1) & (np.abs(g.Y) < 1) & (g.key > 0), 'woodDark')


def trough(g):
    for x0 in (-3.0, 2.5):
        g.box(x0, x0 + 0.5, -1, 1, 0, 0.5, 'woodDark')
    g.box(-3.5, 3.5, -1, 1, 0.5, 2.5, 'wood')
    g.cut(-3, 3, -0.5, 0.5, 1, 2.5)
    g.box(-3, 3, -0.5, 0.5, 1, 2, 'water', stud=False)


def hay(g):
    g.box(-2.5, 2.5, -1.5, 1.5, 0, 2, 'straw')
    for x0 in (-1.5, 0.5):
        g.box(x0, x0 + 1, -1.5, 1.5, 0, 2, 'rope')
    g.box(-1.5, 3.5, -1, 2, 2, 4, 'straw')
    for x0 in (-0.5, 1.5):
        g.box(x0, x0 + 1, -1, 2, 2, 4, 'rope')


# ---------------------------------------------------------------------------------------------------------- fences
def fence_post(g):
    g.box(-1, 1, -1, 1, 0, 5, 'wood')
    g.box(-1, 1, -1, 1, 5, 6, 'woodLight')


def fence_rails(g):
    """one 8-stud bay between two posts (posts centred at x = -4 and 4); rails meet the posts' faces"""
    for z0 in (1, 3):
        g.box(-3, 3, -0.5, 0.5, z0, z0 + 1, 'woodDark')


def fence_gate(g):
    """the plot's gate: two posts and a bar in the plot's colour (12 studs clear between the posts, as the hub's
    gateWidth) and rail stubs that reach the next bay's rails, which start one stud past the post at x = +-8"""
    for x0 in (-8, 6):
        g.box(x0, x0 + 2, -1, 1, 0, 8, 'accent')
    g.box(-8, 8, -1, 1, 8, 10, 'accentBar')
    for sx in (-1, 1):
        for z0 in (1, 3):
            g.box(min(8 * sx, 9 * sx), max(8 * sx, 9 * sx), -0.5, 0.5, z0, z0 + 1, 'woodDark')


# ---------------------------------------------------------------------------------------------------------- sky
def cloud_tone(X, Y, Z):
    return np.where(Z < 3, 'cloudShade', 'cloud')


def cloud(g, spec):
    for (x, y, z, rx, ry, rz, seed) in spec:
        g.blob(x, y, z, rx, ry, rz, cloud_tone, grain=2.0, lumpy=0.06, seed=seed, stud=False, flat=0)


def cloud_a(g):
    cloud(g, [(0, 0, 5, 17, 10, 5, 1), (11, 2, 8, 11, 7, 4.5, 2), (-13, -2, 7, 10, 7, 4, 3), (3, -3, 10, 8, 6, 3.5, 4)])


def cloud_b(g):
    cloud(g, [(0, 0, 4.5, 14, 9, 4.5, 1), (-9, 2, 7, 9, 6, 3.5, 2), (11, -2, 6, 8, 6, 3.5, 3)])


def cloud_c(g):
    cloud(g, [(0, 0, 5, 24, 11, 5, 1), (-12, -2, 9, 14, 8, 4.5, 2), (15, 4, 8, 12, 8, 4, 3), (25, -4, 5, 9, 7, 3.5, 4), (-25, 5, 4.5, 9, 7, 3.5, 5)])


# ---------------------------------------------------------------------------------------------------------- registry
# Collision keeps today's hub: the block-built props do not collide (Art.blocks: only rows flagged collide do), the
# plot's fence posts, rails and gate posts do. The hub's walk tests were measured that way.
PROPS = {
    # name: (build, grid bounds (x, y, z), setup)
    'TreeS': (tree_s, ((-7, 7), (-7, 7), (0, 16)), dict(collide=[], foliage=list(LEAF), shadow=True)),
    'TreeM': (tree_m, ((-11, 11), (-11, 11), (0, 28)), dict(collide=[], foliage=list(LEAF), shadow=True)),
    'TreeL': (tree_l, ((-14, 14), (-14, 14), (0, 36)), dict(collide=[], foliage=list(LEAF), shadow=True)),
    'Bush': (bush, ((-4, 4), (-4, 4), (0, 6)), dict(collide=[], foliage=list(LEAF), shadow=True)),
    'BushWide': (bush_wide, ((-6, 6), (-4, 4), (0, 6)), dict(collide=[], foliage=list(LEAF), shadow=True)),
    'FlowersA': (flowers_a, ((-3.5, 3.5), (-3.5, 3.5), (0, 5)), dict(collide=[], shadow=False)),
    'FlowersB': (flowers_b, ((-4.5, 4.5), (-2.5, 2.5), (0, 5)), dict(collide=[], shadow=False)),
    'Rock': (rock, ((-5, 5), (-4, 4), (0, 4)), dict(collide=[], shadow=True)),
    'Lamp': (lamp, ((-2, 2), (-2, 2), (0, 14)), dict(collide=[], shadow=True)),
    'Bench': (bench, ((-3.5, 3.5), (-1.5, 1.5), (0, 4.5)), dict(collide=[], shadow=True)),
    'Signpost': (signpost, ((-5.5, 5.5), (-1, 1), (0, 8)), dict(collide=[], shadow=True)),
    'Crates': (crates, ((-3.5, 4), (-2, 2.5), (0, 5.5)), dict(collide=[], shadow=True)),
    'Barrel': (barrel, ((-2.5, 2.5), (-2.5, 2.5), (0, 5.5)), dict(collide=[], shadow=True)),
    # the trough stands on two feet, half a stud off the grass: without a shadow it reads as floating
    'Trough': (trough, ((-4, 4), (-1.5, 1.5), (0, 3)), dict(collide=[], shadow=True, no_shadow=['water'])),
    'Hay': (hay, ((-3, 4), (-2, 2.5), (0, 4.5)), dict(collide=[], shadow=True)),
    # Shadows as the block fence had them: the posts cast one, the rails do not (156 bays in the hub). A post's cap
    # leaves it to the post: its shadow lies inside the post's own.
    'FencePost': (fence_post, ((-1, 1), (-1, 1), (0, 6)), dict(collide=['wood', 'woodLight'], shadow=True, no_shadow=['woodLight'])),
    'FenceRails': (fence_rails, ((-4, 4), (-1, 1), (0, 5)), dict(collide=['woodDark'], shadow=False, float=['woodDark'])),
    # The gate's meshes do not collide: its two posts are ONE mesh (a box round it would close the opening, and precise
    # collision trips the hub's budget warning), and so are its four rail stubs. The hub's swap (gen/PropSwap.luau)
    # puts an unseen box on each post instead (Hub.props.fence.gatePost), as the old gate's trims were boxes.
    'FenceGate': (fence_gate, ((-9.5, 9.5), (-1, 1), (0, 10.5)), dict(collide=[], accent=['accent', 'accentBar'], shadow=True, no_shadow=['woodDark'])),
    'CloudA': (cloud_a, ((-28, 28), (-14, 14), (0, 16)), dict(collide=[], shadow=False, sky=True)),
    'CloudB': (cloud_b, ((-22, 22), (-12, 12), (0, 12)), dict(collide=[], shadow=False, sky=True)),
    'CloudC': (cloud_c, ((-36, 36), (-16, 16), (0, 16)), dict(collide=[], shadow=False, sky=True)),
}
