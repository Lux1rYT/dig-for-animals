"""Fence level draft: Fossil Dig. Vertebra posts, cartoon-bone rails, rib bays, a big skull on each corner.
Prototype (2026-12-18), not yet in the ladder."""
import numpy as np

NAME = 'Fossil Dig'
COLOURS = {
    'bone': (250, 242, 214, 'plastic'),
    'boneShade': (214, 196, 160, 'plastic'),
    'boneDark': (150, 128, 96, 'plastic'),
    'soil': (132, 92, 60, 'plastic'),
}


def bone(g, x0, x1, z, y=0.0, colour='bone'):
    """a cartoon bone lying along x, its ends at x0 and x1, the shaft 1 thick with its middle at height z: each end is
    two round lobes (1.5 x 1.5) side by side in height with a notch between them at the tip"""
    g.box(x0 + 1, x1 - 1, y - 0.5, y + 0.5, z - 0.5, z + 0.5, colour)
    for xe, s in ((x0, 1), (x1, -1)):
        for dz in (-0.75, 0.75):
            g.box(min(xe, xe + s * 1.5), max(xe, xe + s * 1.5), y - 0.75, y + 0.75, z + dz - 0.75, z + dz + 0.75, colour)
        g.cut(min(xe, xe + s * 0.5), max(xe, xe + s * 0.5), y - 1, y + 1, z - 0.25, z + 0.25)          # the notch
        for dz in (-1.25, 1.25):                                                                        # round the lobes' outer corners
            g.cut(min(xe, xe + s * 0.5), max(xe, xe + s * 0.5), y - 1, y + 1, z + dz - 0.25, z + dz + 0.25)


def post(g):
    g.box(-1.25, 1.25, -1.25, 1.25, 0, 0.5, 'soil')
    for i, z in enumerate((0.5, 2.0, 3.5, 5.0)):                      # stacked vertebrae, discs with a gap line
        g.box(-1, 1, -1, 1, z, z + 1.25, 'bone')
        g.box(-0.75, 0.75, -0.75, 0.75, z + 1.25, z + 1.5, 'boneShade')
        g.box(-1.5, 1.5, -0.5, 0.5, z + 0.25, z + 0.75, 'boneShade')     # side spurs
    g.box(-0.5, 0.5, -0.5, 0.5, 6.25, 7.25, 'bone', stud=False)                # the spine's tip


def dig(g):
    """the bay's ground, half dug: a low heap of soil the bones stand in"""
    g.blob(0, 0, 0, 3.0, 1.2, 0.9, 'soil', grain=0.5, lumpy=0.2, seed=3, flat=0, stud=False)


def bay_a(g):
    bone(g, -3, 3, 3.5)
    dig(g)
    g.box(-2.5, -1.5, -0.25, 0.75, 0.5, 1.5, 'boneShade', stud=False)          # a bone end sticking out of the heap


def bay_b(g):
    """two ribs curving out toward the path, between a low bone"""
    dig(g)
    def rib(X, Y, Z, x0):
        # a rib: rises from x0 at the ground, bows out to y -1.5 at mid height, tip at 6.5
        t = np.clip(Z / 6.5, 0, 1)
        yc = -1.6 * np.sin(np.pi * t * 0.9)
        return (np.abs(X - x0) < 0.5) & (np.abs(Y - yc) < 0.5) & (Z > 0) & (Z < 6.5)
    for x0 in (-1.5, 1.5):
        g.shape(lambda X, Y, Z, x0=x0: rib(X, Y, Z, x0), 'bone', grain=0.5)


def crossed_bones(g, zc, L=3.2):
    """two big bones crossed in an X, facing the path"""
    for a in (np.pi / 4, -np.pi / 4):
        c, s = np.cos(a), np.sin(a)
        def fn(X, Y, Z, c=c, s=s):
            u = X * c + (Z - zc) * s
            v = -X * s + (Z - zc) * c
            shaft = (np.abs(u) < L - 0.8) & (np.abs(v) < 0.55)
            knobs = np.zeros(X.shape, bool)
            for ue in (-L, L):
                for ve in (-0.65, 0.65):
                    knobs |= (u - ue) ** 2 + (v - ve) ** 2 < 0.8 ** 2
            return (shaft | knobs) & (np.abs(Y) < 0.75)
        g.shape(fn, 'bone', grain=0.5, stud=False)


def corner(g):
    """crossed bones over a vertebra stack: the level's landmark, readable from across the hub"""
    post(g)
    g.box(-1.5, 1.5, -1.5, 1.5, 6.25, 6.75, 'boneShade', stud=False)
    crossed_bones(g, 9.5)


def corner_skull(g):
    """(not used: read as a hammer from the side) a big toothy dinosaur skull on a vertebra stack, its long snout out over the path: the level's landmark"""
    post(g)
    g.box(-1.5, 1.5, -1.5, 1.5, 6.25, 6.75, 'boneShade', stud=False)
    g.box(-2.0, 2.0, -0.5, 3.0, 6.75, 10.5, 'bone')                               # the back of the skull
    g.box(-1.5, 1.5, -4.0, -0.5, 8.0, 10.0, 'bone')                               # the upper jaw, long
    g.box(-1.25, 1.25, -3.5, -0.5, 6.75, 7.5, 'boneShade')                         # the lower jaw
    for x in (-1.25, 1.25):                                                        # teeth down both sides of the jaw
        for y in (-3.5, -2.5, -1.5):
            g.box(x - 0.25, x + 0.25, y - 0.25, y + 0.25, 7.5, 8.0, 'bone', stud=False)
    for sx in (-1, 1):
        g.box(sx * 1.25 - 0.5, sx * 1.25 + 0.5, -0.75, 0.75, 9.0, 10.0, 'boneDark', stud=False)   # eye sockets, on top
        g.box(sx * 2.0 - 0.25, sx * 2.0 + 0.25, 0.5, 2.0, 7.5, 9.5, 'boneDark', stud=False)       # the holes behind them
    g.box(-1.0, 1.0, -4.25, -4.0, 8.5, 9.5, 'boneDark', stud=False)                # the nose's tip
    g.box(-1.0, 1.0, 0.0, 2.5, 10.5, 11.0, 'boneShade', stud=False)                 # a crest


# the colours whose meshes collide (as Box), so each piece blocks players about where today's post or rails do
COLLIDE = {'post': ['bone'], 'corner': ['bone'], 'bayA': ['bone'], 'bayB': ['bone']}

PIECES = dict(post=post, corner=corner, bayA=bay_a, bayB=bay_b)
