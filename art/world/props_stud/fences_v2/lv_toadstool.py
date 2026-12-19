"""Fence level draft: Toadstool Grove. Spotted red toadstools for posts, mossy log rails, a toadstool house on each
corner. Prototype (2026-12-18)."""
import numpy as np

NAME = 'Toadstool Grove'
COLOURS = {
    'mushRed': (232, 64, 64, 'plastic'),
    'mushRedShade': (186, 44, 56, 'plastic'),
}


def toadstool(g, x, y, z0, stem_h, stem_w, cap_w, cap_h, spots=True):
    s, c = stem_w / 2, cap_w / 2
    g.box(x - s, x + s, y - s, y + s, z0, z0 + stem_h, 'cream')
    zc = z0 + stem_h
    g.box(x - c, x + c, y - c, y + c, zc, zc + 0.5, 'mushRedShade', stud=False)          # the cap's rim
    g.blob(x, y, zc + 0.5, c, c, cap_h, 'mushRed', grain=0.5, flat=zc + 0.5, power=2.4)
    if spots:
        for dx, dy in ((-0.4, -0.55), (0.45, -0.2), (-0.1, 0.5)):
            sx, sy = x + dx * c, y + dy * c
            g.box(sx - 0.5, sx + 0.5, sy - 0.5, sy + 0.5, zc + 0.5, zc + cap_h * 0.85 + 0.25, 'cream', stud=False)


def post(g):
    toadstool(g, 0, 0, 0, 5, 2, 5, 2.0)


def corner(g):
    """a toadstool house: a fat stem with a round door and a window, a wide cap"""
    toadstool(g, 0, 0, 0, 7.5, 4, 8, 3.0)
    g.box(-1, 1, -2.25, -1.75, 0, 2.5, 'woodDark', stud=False)                     # the door
    g.box(-0.5, 0.5, -2.25, -1.75, 2.5, 3.0, 'woodDark', stud=False)
    g.box(0.75, 1.25, -2.25, -1.75, 1.0, 1.5, 'flowerYellow', stud=False)           # the knob
    g.box(-0.75, 0.75, -2.25, -1.75, 4.5, 6.0, 'lampGlow', stud=False)              # a lit window
    g.box(-2.5, 2.5, -2.5, 2.5, 0, 0.5, 'leafC')                                    # moss round its foot


def log_rail(g, z):
    """a round log lying between the posts, its cut ends lighter, moss along its top"""
    zc = z + 0.75
    g.shape(lambda X, Y, Z: (np.abs(X) < 3) & (Y ** 2 + (Z - zc) ** 2 < 0.95 ** 2), 'trunkA', grain=0.5, stud=False)
    g.shape(lambda X, Y, Z: (np.abs(X) > 2.5) & (np.abs(X) < 3) & (Y ** 2 + (Z - zc) ** 2 < 0.6 ** 2), 'woodLight', grain=0.5, stud=False)
    g.shape(lambda X, Y, Z: (np.abs(X) < 2.5) & (np.abs(Y) < 0.5) & (Z > zc + 0.5) & (Z < zc + 1.25), 'leafC', grain=0.5, stud=False)


def bay_a(g):
    log_rail(g, 1.5)
    for x, h in ((-1.75, 1.0), (1.25, 1.5)):                                        # small toadstools under the log
        toadstool(g, x, -0.25, 0, h - 0.5, 1, 2, 0.75, spots=False)


def bay_b(g):
    g.box(-3, 3, -0.5, 0.5, 0, 0.5, 'leafC')
    for x, sh, cw in ((-2, 1.5, 2), (0, 2.5, 3), (2, 1.0, 2)):
        toadstool(g, x, 0, 0.5, sh, 1, cw, 1.0, spots=cw > 2)


# the colours whose meshes collide (as Box), so each piece blocks players about where today's post or rails do
COLLIDE = {'post': ['cream'], 'corner': ['cream'], 'bayA': ['trunkA'], 'bayB': ['cream', 'mushRed']}

PIECES = dict(post=post, corner=corner, bayA=bay_a, bayB=bay_b)
