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
from voxkit import leaf_tones, lattice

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
    'plankA': (204, 160, 108, 'plastic'),          # new (hub v2): the fence post's faces (the hub's own plankA)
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
    """leaf clumps, lowest first so a higher clump's dark underside shades the one below (v1; the hub's trees and
    bushes use crown() since hub v2)"""
    for (x, y, z, rx, ry, rz, seed) in sorted(spec, key=lambda c: c[2]):
        g.blob(x, y, z, rx, ry, rz, leaf_tones(z, rz, LEAF), grain=1.0, lumpy=lumpy, seed=seed)


def blocks(a, how):
    """a cell array (half-stud cells) to whole-stud blocks (2 x 2 x 2 cells); the grid must start on whole studs"""
    nx, ny, nz = (s // 2 for s in a.shape)
    b = a[:nx * 2, :ny * 2, :nz * 2].reshape(nx, 2, ny, 2, nz, 2)
    return b.any((1, 3, 5)) if how == 'any' else b.all((1, 3, 5))


def cells(b, shape):
    """whole-stud blocks back to half-stud cells"""
    c = np.repeat(np.repeat(np.repeat(b, 2, 0), 2, 1), 2, 2)
    out = np.zeros(shape, c.dtype)
    out[:c.shape[0], :c.shape[1], :c.shape[2]] = c
    return out


def crown(g, spec, power=2.2, under=-0.4, layer=2, odd=False):
    """hub v2 (2026-12-07; Max: the far crowns were busier than the old block ones): leaf lobes as ONE crown, filled
    with no lumps (v1's single-cell bumps) in layers `layer` studs tall (2: half as many steps as v1's 1-stud ones, as
    the biome kits' sakura crowns; odd puts the layer faces on odd heights), then coloured at once, by whole-stud
    blocks: each block belongs to the lobe it lies deepest in; the lobe's top layer is its lit cap (leafB), a block in
    the lobe's lower part (below `under` of its half-height) that has leaves over it is the shaded underside
    (leafShade), the rest the main tone (leafA). So every lobe gets one solid cap and one underside, and a higher lobe
    never paints its underside into a lower lobe's top (v1 painted lobe by lobe: dark single cells on the tops).
    spec: (cx, cy, cz, rx, ry, rz) per lobe; power above 2 makes a lobe a rounded block"""
    off = (1 if odd else 0) if layer == 2 else 0
    leaf = np.zeros(g.key.shape, bool)
    for (x, y, z, rx, ry, rz) in spec:
        leaf |= g.blob(x, y, z, rx, ry, rz, LEAF[1], grain=(1, 1, layer), offset=(0, 0, off), power=power)
    occ = blocks(g.key > 0, 'any')
    above = np.zeros_like(occ); above[:, :, :-1] = occ[:, :, 1:]
    lo = g.lo
    cx = lo[0] + np.arange(occ.shape[0]) + 0.5
    cy = lo[1] + np.arange(occ.shape[1]) + 0.5
    cz = lattice(lo[2] + np.arange(occ.shape[2]) + 0.5, layer, off)      # a layer is judged at its middle
    BX, BY, BZ = np.meshgrid(cx, cy, cz, indexing='ij')
    best = np.full(occ.shape, np.inf)
    t = np.zeros(occ.shape)
    cap = np.zeros(occ.shape, bool)
    for (x, y, z, rx, ry, rz) in spec:
        d = np.abs((BX - x) / rx) ** power + np.abs((BY - y) / ry) ** power + np.abs((BZ - z) / rz) ** power
        own = d < best
        best = np.where(own, d, best)
        t = np.where(own, (BZ - z) / rz, t)
        layers = np.unique(cz[np.abs((cz - z) / rz) < 1])                # the lobe's own layers, in its middle
        cap = np.where(own, BZ >= layers.max() - 1e-6, cap)
    tone = np.ones(occ.shape, np.int8)
    tone[(t < under) & above] = 0
    tone[cap] = 2
    tone = cells(tone, g.key.shape)
    for i, nm in enumerate(LEAF):
        g.paint(leaf & (tone == i), nm)
    return leaf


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
    """hub v2: one round crown and one low lobe for the lean (v1: four lumpy lobes)"""
    trunk(g, 2, 8, flare=1)
    crown(g, [(0.0, 0.0, 9.6, 5.6, 5.0, 4.0), (-3.4, 1.2, 8.2, 2.8, 2.6, 2.4), (0.8, 0.4, 12.6, 3.6, 3.4, 2.0)], power=2.0)


def tree_m(g):
    """hub v2: four lobes (v1 had six): two on the branches, the big round middle, a cap"""
    trunk(g, 3, 15, flare=1)
    capsule(g, (0, 0, 10), (-5, 1, 14), 0.8, 'trunkA')
    capsule(g, (0, 0, 11), (5, -1, 15), 0.8, 'trunkA')
    crown(g, [(-6.0, 1.0, 15.0, 4.4, 4.4, 3.0), (6.0, -1.0, 15.4, 4.4, 4.4, 3.0),
              (0.0, 0.0, 19.0, 6.6, 7.6, 4.6), (0.6, 0.3, 23.4, 4.0, 4.0, 2.6)])


def tree_l(g):
    """two tiers of clumps with the trunk showing between them: a different outline from TreeM's one round crown.
    hub v2: three lobes in the lower tier and two in the upper (v1: five and four)"""
    trunk(g, 4, 30, flare=1)
    capsule(g, (0, 0, 13), (-7, 2, 17), 1.0, 'trunkA')
    capsule(g, (0, 0, 14), (7, -2, 17.5), 1.0, 'trunkA')
    crown(g, [(-7.6, 1.5, 17.4, 4.4, 4.4, 2.8), (7.6, -1.5, 17.8, 4.4, 4.4, 2.8), (0.0, 0.0, 19.0, 8.8, 8.8, 3.6)])
    crown(g, [(0.0, 0.0, 27.6, 6.2, 6.0, 4.2), (0.6, 0.2, 31.6, 3.8, 3.6, 2.4)])


# ---------------------------------------------------------------------------------------------------------- plants
def bush(g):
    """hub v2: the same two lobes, one crown, no lumps (1-stud layers: a bush is too small for 2-stud ones)"""
    crown(g, [(0.0, 0.0, 2.2, 3.0, 3.0, 2.2), (0.8, 0.4, 3.6, 2.2, 2.2, 1.6)], layer=1)


def bush_wide(g):
    """hub v2: two lobes (v1: three, lumpy) as one crown, four blooms (v1: five, two side by side)"""
    crown(g, [(0.0, 0.0, 2.0, 4.8, 2.9, 2.0), (-1.2, 0.0, 3.4, 3.0, 2.2, 1.6)], layer=1)
    for (x, y, c) in ((-3, -1, 'flowerWhite'), (-1, 1, 'flowerYellow'), (1, -2, 'flowerPink'), (3, 0, 'flowerWhite')):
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


def slab(g, cx, cy, rx, ry, z0, z1, colour, p=2.6):
    """an upright slab with a rounded-rectangle footprint (power p) on the whole-stud grid, from z0 to z1"""
    return g.shape(lambda X, Y, Z: (np.abs((X - cx) / rx) ** p + np.abs((Y - cy) / ry) ** p < 1) & (Z > z0) & (Z < z1), colour)


def rock(g):
    """hub v2 (Max: heavier than the block rock): a smaller, lower boulder (8 x 4 x 3 studs; v1: 9 x 5 x 4, three lumpy
    blobs, each with its own dark foot band) that steps down 3, 2, 1 studs from its crown to a flat stone at its side.
    Two greys: the side grey (rock) on every side and on the foot (the first stud and the flat stone), the lit grey
    (rockTop) only as a half-stud skin on each tier's top (the cell under open sky, above the first stud), so it shows
    on the upward faces and as a half-stud lit edge on the sides; no dark grey (fix 1: v2 had all above the first stud
    in rockTop, which read near-white). Fix 2: the crown is a plain 4 x 2 block on the same centre (v2's rounded crown
    had a 2 x 1 bump at its front, and the two dark inner corners beside it read as a pair of eyes from afar), so the
    crown has no inner corner and a ledge of one or two studs all round"""
    m = slab(g, -0.5, 0.2, 3.2, 2.2, 0, 2, 'rock', p=2.0)
    m |= g.box(-3, 1, -1, 1, 2, 3, 'rock')
    m |= slab(g, 2.9, -0.6, 1.4, 1.3, 0, 1, 'rock', p=2.0)
    f = g.key > 0
    up = np.zeros_like(f)
    up[:, :, :-1] = f[:, :, 1:]
    g.paint(m & ~up & (g.Z > 1), 'rockTop')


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
    """hub v2 (Max: the water could not be seen from a player's camera; v1 had a 1-stud slot with the water half a stud
    under the rim): a basin twice as wide (2 studs) inside half-stud walls, filled to the brim, so the water's top lies
    flush with the rim (side by side on one plane, not overlapping, so it does not flicker) and shows from the drop
    look down to a near-level look. Same length and height; 3 studs across instead of 2, inside the prop's old box"""
    for x0 in (-3.0, 2.5):
        g.box(x0, x0 + 0.5, -1.5, 1.5, 0, 0.5, 'woodDark')
    g.box(-3.5, 3.5, -1.5, 1.5, 0.5, 2.5, 'wood')
    g.box(-3, 3, -1, 1, 1, 2.5, 'water', stud=False)


def hay(g):
    g.box(-2.5, 2.5, -1.5, 1.5, 0, 2, 'straw')
    for x0 in (-1.5, 0.5):
        g.box(x0, x0 + 1, -1.5, 1.5, 0, 2, 'rope')
    g.box(-1.5, 3.5, -1, 2, 2, 4, 'straw')
    for x0 in (-0.5, 1.5):
        g.box(x0, x0 + 1, -1, 2, 2, 4, 'rope')


# ---------------------------------------------------------------------------------------------------------- fences
# hub v2 (2026-12-07; Max: the kit's fence was heavier than the block one). Every box gen/PropSwap.measure reads is
# kept (post 2 x 6 x 2, bay 6 long and 1 thick from 1 to 4 studs up, the gate's reach, posts and stubs), and so are
# the colours that collide; the fence is lighter by its faces' tone and thinner boards inside the same slab. Fix 1
# (Max, Q1): studs on every face that is whole studs both ways, as in the approved look (half-stud faces stay smooth).
def fence_post(g):
    """the post's faces in a lighter wood (plankA, the hub's own plank colour), studded (v1: 'wood' with a 'woodLight'
    cap), on a half-stud foot band of 'wood'. Fix 2: the 2 x 2 studded cap over the whole top (z 5.5 to 6) is the
    other colliding colour, 'woodLight' (as light as plankA; fix 1's 'wood' cap read as a dark band at the top). Its
    core runs down the middle of the post to the ground, hidden but for its face on the ground, so the 'woodLight' mesh
    spans the whole post (2 x 2 x 6) and the post still collides as the same box (the foot's 'wood' box lies inside it)"""
    g.box(-1, 1, -1, 1, 0, 0.5, 'wood')
    g.box(-1, 1, -1, 1, 0.5, 5.5, 'plankA')
    g.box(-0.5, 0.5, -0.5, 0.5, 0, 5.5, 'woodLight')
    g.box(-1, 1, -1, 1, 5.5, 6, 'woodLight')


def fence_rails(g):
    """one 8-stud bay between two posts (posts centred at x = -4 and 4); rails meet the posts' faces.
    hub v2: each rail a board half a stud tall on one edge of the rails' slab (v1: two 1 x 1 rails), studs on its top;
    the bay still measures 6 long, 1 thick and 1 to 4 studs up, and collides as that slab"""
    for z0 in (1, 3.5):
        g.box(-3, 3, -0.5, 0.5, z0, z0 + 0.5, 'woodDark')


def fence_gate(g):
    """the plot's gate: two posts and a bar in the plot's colour (12 studs clear between the posts, as the hub's
    gateWidth) and rail stubs that reach the next bay's rails, which start one stud past the post at x = +-8.
    hub v2: the stubs are boards like the rails; fix 1: posts and bar studded on every face, as v1"""
    for x0 in (-8, 6):
        g.box(x0, x0 + 2, -1, 1, 0, 8, 'accent')
    g.box(-8, 8, -1, 1, 8, 10, 'accentBar')
    for sx in (-1, 1):
        for z0 in (1, 3.5):
            g.box(min(8 * sx, 9 * sx), max(8 * sx, 9 * sx), -0.5, 0.5, z0, z0 + 0.5, 'woodDark')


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
