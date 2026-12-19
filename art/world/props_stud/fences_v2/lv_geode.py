"""Fence level draft: Geode Cave. Rough rock pillars crowned with amethyst, low rubble walls with crystals poking out,
a split-open geode on each corner. Prototype (2026-12-18)."""
import numpy as np

NAME = 'Geode Cave'
COLOURS = {
    'amethyst': (164, 104, 255, 'plastic'),
    'amethystLight': (204, 166, 255, 'plastic'),
    'amethystGlow': (176, 120, 255, 'neon'),
}


def spike(g, x, y, z0, h, lean=0.0, w=1.0, colour='amethyst', tip='amethystLight'):
    """a crystal: w wide, leaning lean studs per stud of height along x, a lighter tip"""
    def fn(X, Y, Z, part):
        cx = x + lean * (Z - z0)
        m = (Z > z0) & (np.abs(X - cx) < w / 2 + 0.01) & (np.abs(Y - y) < w / 2 + 0.01)
        return m & ((Z < z0 + h - 1) if part == 0 else (Z >= z0 + h - 1) & (Z < z0 + h))
    g.shape(lambda X, Y, Z: fn(X, Y, Z, 0), colour, grain=0.5, stud=False)
    g.shape(lambda X, Y, Z: fn(X, Y, Z, 1), tip, grain=0.5, stud=False)


def rubble(g, x0, x1, z1, seed=0):
    g.box(x0, x1, -0.75, 0.75, 0, z1 - 0.5, 'rock')
    g.box(x0, x1, -0.75, 0.75, z1 - 0.5, z1, 'rockTop')
    g.box(x0, x1, -1.0, 1.0, 0, 0.5, 'rockShade', stud=False)


def post(g):
    g.box(-1.25, 1.25, -1.25, 1.25, 0, 0.5, 'rockShade', stud=False)
    g.box(-1, 1, -1, 1, 0.5, 5, 'rock')
    g.box(-1.25, 1.25, -1.25, 1.25, 5, 5.5, 'rockTop', stud=False)
    spike(g, 0, 0, 5.5, 3.0)
    spike(g, -0.75, 0, 5.5, 2.0, lean=-0.35)
    spike(g, 0.75, 0, 5.5, 2.0, lean=0.35)


def bay_a(g):
    rubble(g, -3, 3, 2.0)
    spike(g, -1.5, 0, 2.0, 2.0, lean=-0.3)
    spike(g, 1.0, 0, 2.0, 2.5, lean=0.25)


def bay_b(g):
    rubble(g, -3, 3, 1.5)
    spike(g, 0, 0, 1.5, 3.5, w=2)
    spike(g, -1.25, 0, 1.5, 2.0, lean=-0.4)
    spike(g, 1.25, 0, 1.5, 2.0, lean=0.4)


def corner(g):
    """a geode split open toward the path: a rock shell, an amethyst lining, a hollow with glowing crystals"""
    g.box(-2, 2, -2, 2, 0, 3, 'rock')
    g.box(-2.5, 2.5, -2.5, 2.5, 0, 0.5, 'rockShade', stud=False)
    cz = 6.0
    d = lambda X, Y, Z: np.sqrt((X / 1.0) ** 2 + (Y / 1.0) ** 2 + ((Z - cz) / 1.05) ** 2)
    g.shape(lambda X, Y, Z: d(X, Y, Z) < 3.3, lambda X, Y, Z: np.where(Z > cz + 1.5, 'rockTop', 'rock'), grain=0.5, stud=False)
    g.shape(lambda X, Y, Z: (d(X, Y, Z) < 2.5) & (Y < 0.5), 'amethyst', grain=0.5, stud=False)
    g.cut(-4, 4, -4, -0.5, cz - 4, cz + 4)                                          # the front half, split off
    g.cut(-1.5, 1.5, -1, 1.0, cz - 1.5, cz + 1.5)                                    # the hollow
    for x, z, h in ((-0.75, cz - 1.5, 1.5), (0.5, cz - 1.5, 2.0), (0, cz + 1.5 - 1.0, 1.0)):
        g.box(x - 0.5, x + 0.5, 0.0, 1.0, z, z + h, 'amethystGlow', stud=False)


# the colours whose meshes collide (as Box), so each piece blocks players about where today's post or rails do
COLLIDE = {'post': ['rock'], 'corner': ['rock'], 'bayA': ['rock'], 'bayB': ['rock']}

PIECES = dict(post=post, corner=corner, bayA=bay_a, bayB=bay_b)
