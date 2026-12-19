"""Fence level draft: Golden Dig. Golden shovels planted blade-down for posts, walls of gold bars, a heap of coins with
a gem in the B bays, an open treasure chest on each corner. Prototype (2026-12-18)."""
import numpy as np

NAME = 'Golden Dig'
COLOURS = {
    'gold': (255, 198, 62, 'plastic'),
    'goldShade': (214, 146, 36, 'plastic'),
    'ruby': (232, 38, 84, 'plastic'),
    'emerald': (40, 204, 120, 'plastic'),
    'rubyLight': (255, 120, 150, 'plastic'),
}


def shovel(g, x, y, scale=1.0):
    """a shovel planted blade-down: the top of the blade, a collar, the handle and a D grip"""
    s = scale
    g.box(x - 1.5, x + 1.5, y - 0.5, y + 0.5, 0, 3.5, 'gold')                       # the blade's top, 3 wide
    g.box(x - 1.0, x + 1.0, y - 0.5, y + 0.5, 3.5, 4.0, 'gold')                     # its shoulders
    g.box(x - 0.75, x + 0.75, y - 0.75, y + 0.75, 4.0, 5.0, 'goldShade', stud=False)  # the collar
    g.box(x - 0.5, x + 0.5, y - 0.5, y + 0.5, 5.0, 8.0, 'woodLight')
    g.box(x - 1.5, x + 1.5, y - 0.5, y + 0.5, 8.0, 10.5, 'gold')                     # a big D grip
    g.cut(x - 0.75, x + 0.75, y - 1, y + 1, 8.5, 10.0)
    g.box(x - 0.5, x + 0.5, y - 0.75, y - 0.5, 1.5, 2.5, 'ruby', stud=False)         # a gem set in the blade


def post(g):
    g.box(-1.5, 1.5, -1.5, 1.5, 0, 0.5, 'goldShade', stud=False)
    shovel(g, 0, 0)


def bars(g, z0, offset):
    for i, x in enumerate(np.arange(-3 + offset, 3, 2)):
        x0, x1 = max(x, -3), min(x + 2, 3)
        if x1 - x0 > 0.4:
            g.box(x0, x1, -0.75, 0.75, z0, z0 + 1, 'gold' if i % 2 == 0 else 'goldShade', stud=False)


def bay_a(g):
    bars(g, 0, 0)
    bars(g, 1, -1)
    g.box(-3, 3, -0.5, 0.5, 3.5, 4.0, 'gold')
    g.box(-0.5, 0.5, -0.75, 0.75, 3.25, 4.25, 'emerald', stud=False)


def bay_b(g):
    g.blob(0, 0, 0, 2.9, 1.0, 2.4, lambda X, Y, Z: np.where(Z > 1.2, 'gold', 'goldShade'), grain=0.5, lumpy=0.15, seed=4, flat=0, stud=False)
    g.box(-0.5, 0.5, -0.5, 0.5, 2.4, 3.4, 'ruby', stud=False)
    g.box(-3, 3, -0.5, 0.5, 3.5, 4.0, 'gold')


def corner(g):
    """an open treasure chest full of coins, a big ruby on top"""
    g.box(-3, 3, -2, 2, 0, 3, 'woodDark')
    for x in (-3, 2.5):
        g.box(x, x + 0.5, -2.25, 2.25, 0, 3, 'goldShade', stud=False)               # gold corner bands
    g.box(-0.5, 0.5, -2.25, -2, 1.5, 2.5, 'gold', stud=False)                       # the lock
    g.box(-3, 3, 2, 2.75, 3, 6.5, 'woodDark')                                        # the open lid
    g.box(-3, 3, 2, 2.75, 6.5, 7, 'goldShade', stud=False)
    g.blob(0, 0, 3, 2.8, 1.8, 1.8, lambda X, Y, Z: np.where(Z > 3.8, 'gold', 'goldShade'), grain=0.5, lumpy=0.15, seed=2, flat=3, stud=False)
    # a big cut gem on its point: a pointed bottom, a wide girdle, a flat table on top, in two tones
    zg = 6.0
    gem = lambda X, Y, Z: np.where(Z < zg, np.abs(X) + np.abs(Y) < (Z - 3.75) * 0.9, (np.abs(X) < 1.6) & (np.abs(Y) < 1.6) & (np.abs(X) + np.abs(Y) < 2.3 - (Z - zg) * 0.8) & (Z < zg + 1.5))
    g.shape(gem, lambda X, Y, Z: np.where(Z > zg + 0.9, 'rubyLight', 'ruby'), grain=0.5, stud=False)


# the colours whose meshes collide (as Box), so each piece blocks players about where today's post or rails do
COLLIDE = {'post': ['gold'], 'corner': ['woodDark'], 'bayA': ['gold', 'goldShade'], 'bayB': ['gold', 'goldShade']}

PIECES = dict(post=post, corner=corner, bayA=bay_a, bayB=bay_b)
