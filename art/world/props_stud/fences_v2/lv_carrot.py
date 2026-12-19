"""Fence level draft: Carrot Patch. Giant carrots for posts, a woven wattle panel, carrot tops growing in the B bays,
the biggest carrot on each corner. Prototype (2026-12-18)."""
import numpy as np

NAME = 'Carrot Patch'
COLOURS = {
    'carrot': (255, 140, 50, 'plastic'),
    'carrotShade': (214, 100, 36, 'plastic'),
    'soil': (132, 92, 60, 'plastic'),
}


def carrot(g, x, y, z0, h, top_w, leaf_h=3.0, spread=1.2):
    """a carrot standing in the soil, its wide shoulder up: top_w wide at the top, one stud narrower at the bottom, a
    darker line every 1.5 studs, a rounded shoulder and a tuft of three leaves"""
    def body(X, Y, Z):
        t = np.clip((Z - z0) / h, 0, 1)
        r = top_w / 2 - 0.5 + 0.5 * t + 0.01
        return (Z > z0) & (Z < z0 + h) & (np.abs(X - x) < r) & (np.abs(Y - y) < r)
    g.shape(body, lambda X, Y, Z: np.where(((Z - z0) % 1.5) < 0.5, 'carrotShade', 'carrot'), grain=0.5)
    w = top_w / 2 - 0.5
    g.box(x - w, x + w, y - w, y + w, z0 + h, z0 + h + 0.5, 'carrot')
    zt = z0 + h + 0.5
    # five thin blades (half a stud square) fanned out, so the top reads as carrot leaves and not as one green block
    for dx, dy, f, colour in ((-spread, 0, 0.8, 'leafA'), (-spread / 2, -0.5, 1.0, 'leafB'), (0, 0.5, 1.1, 'leafA'),
                              (spread / 2, -0.5, 1.0, 'leafB'), (spread, 0, 0.8, 'leafA')):
        # each blade starts a little apart from the others and leans out, so the gaps between them show
        g.shape(lambda X, Y, Z, dx=dx, dy=dy, f=f: (Z > zt - 0.5) & (Z < zt + leaf_h * f) &
                (np.abs(X - x - dx * (0.35 + (Z - zt) / leaf_h)) < 0.3) & (np.abs(Y - y - dy * (Z - zt) / leaf_h) < 0.3),
                colour, grain=0.5, stud=False)


def post(g):
    g.box(-1.5, 1.5, -1.5, 1.5, 0, 0.5, 'soil')
    carrot(g, 0, 0, 0.5, 5, 2, spread=1.6)


def corner(g):
    g.box(-2.5, 2.5, -2.5, 2.5, 0, 0.5, 'soil')
    g.box(-2, 2, -2, 2, 0.5, 1, 'soil')
    carrot(g, 0, 0, 1, 7, 3, leaf_h=4.5, spread=2.2)


def bay_a(g):
    """a woven wattle panel: rows of straw in two tones, two stakes poking out above it"""
    for i, z in enumerate(np.arange(0.5, 3, 0.5)):
        g.box(-3, 3, -0.5, 0.5, z, z + 0.5, 'straw' if i % 2 == 0 else 'plankA', stud=False)
    for x in (-1.5, 1.5):
        g.box(x - 0.5, x + 0.5, -0.5, 0.5, 0, 3.5, 'woodDark')
        g.box(x - 0.25, x + 0.25, -0.25, 0.25, 3.5, 4.0, 'woodDark', stud=False)


def bay_b(g):
    """a low wattle with two carrot tops growing in the row"""
    g.box(-3, 3, -0.5, 0.5, 0.5, 1.5, 'straw')
    g.box(-3, 3, -0.5, 0.5, 0, 0.5, 'soil')
    for x in (-1.5, 1.5):
        carrot(g, x, 0, 1.5, 1.0, 2, leaf_h=2.5, spread=1.4)


# the colours whose meshes collide (as Box), so each piece blocks players about where today's post or rails do
COLLIDE = {'post': ['carrot', 'carrotShade'], 'corner': ['carrot', 'carrotShade'], 'bayA': ['straw', 'plankA'], 'bayB': ['straw', 'leafA', 'leafB']}

PIECES = dict(post=post, corner=corner, bayA=bay_a, bayB=bay_b)
