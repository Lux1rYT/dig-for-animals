"""TowelStack (Sudsy Springs, biome 5), silhouette-led variant.

Three squashed towel rolls along X: a softWhite roll on the wall side (-Y) and a paleLilac roll on the pit side (+Y)
on the floor, and a violet roll sunk 1 stud into their groove (the anchor: violet along about half of the drop-view
outline). Each roll is a whole-stud round profile (rule 7) with a 1-stud rounded end: the outer layer stops 1 stud
short and the core pokes out, so the ends read as rolled cloth and the outline gets ears. The wall roll is 1 stud
shorter at each end, so from the pit side the outline pinches between the violet roll and the pit roll: two stacked
rolls, not a column. Signature: the violet roll's tail, 1 stud thick and 3 wide, peels off its pit-side shoulder, runs
down its face, over the pit roll and down its +Y face to 1 stud off the floor, attached its full length. Story: a
2-stud softWhite hem band across the tail's end on the +Y face (rule 17); a dark spiral eye on every roll end. Hem
bands on the rolls themselves were tried and dropped: around the violet roll they turned it white, along the +Y
faces the centred tail cut them into 2-stud squares that read as eyes. Pit side = +Y.

Colours: pop in 3 tones (popLit / pop / popShade), paleLilac in 2 (paleLilac / lilacShade), softWhite 1: 6 meshes.
"""
import numpy as np

NAME = 'TowelStack'
BOUNDS = ((-4.5, 4.5), (-6.5, 6.5), (0.0, 11.5))
SETUP = dict(collide=[], shadow=True, budget=1500, meshes=6)
COLOURS = {
    'popLit': (181, 111, 220, 'plastic'),      # pop lit: L +0.10, hue +9 deg toward yellow; 0.115 from biome 10
    'popShade': (101, 56, 184, 'plastic'),     # pop shadow: L -0.09, hue -9 deg toward blue; undersides only
    'lilacShade': (160, 146, 200, 'plastic'),  # paleLilac shadow: L -0.20 (rule 8); ground row and roll eyes
}

# whole-stud half-widths per row, bottom to top (rule 7)
BOTTOM = [2, 3, 3, 3, 3, 2]       # d6 on the floor
TOP = [2, 3, 3, 3, 2]             # squashed d6 (6 wide, 5 tall)
WALL_Y, PIT_Y, TOP_Y = -3.5, 2.5, -0.5
TOP_Z = 5.0                       # resting on the pair would be z 6: sunk 1 stud into the groove
LONG = (3.5, 4.5)                 # outer layer and core half-lengths: 9 long with a 1-stud rounded end
SHORT = (2.5, 3.5)                # the wall roll, hidden inside the outline from the pit side
TAIL = (-1.5, 1.5)                # tail x range: 3 studs, centred


def core_of(hws):
    """the profile shrunk by one stud all round (8-neighbour erosion): d6 -> the d4 octagon [1, 2, 2, 1]"""
    c = [0] * len(hws)
    for r in range(1, len(hws) - 1):
        c[r] = min(hws[r - 1:r + 2]) - 1
    return c


def roll_cells(g, cy, z0, hws, length):
    """per-cell row and column (whole studs from the roll axis), ring mask, core mask, end-layer mask"""
    ring_x, core_x = length
    hws = np.array(hws)
    core = np.array(core_of(list(hws)))
    n = len(hws)
    row = np.floor(g.Z - z0 + 1e-9).astype(int)
    col = np.floor(g.Y - cy + 1e-9).astype(int)
    ok = (row >= 0) & (row < n)
    rr = np.clip(row, 0, n - 1)
    a = np.abs(col + 0.5)
    dx = np.abs(g.X)
    ring = ok & (a < hws[rr]) & (dx < ring_x)
    cor = ok & (a < core[rr]) & (dx < core_x)
    end = (cor & (dx > core_x - 1)) | (ring & ~cor & (dx > ring_x - 1))
    return row, col, ring, cor, end


def build(g):
    X, Y, Z = g.X, g.Y, g.Z

    # the two floor rolls: the short wall one softWhite, the pit one paleLilac; a lilacShade ground row and a
    # lilacShade 2x2 eye on each end (the spiral's centre)
    for cy, length, body in ((WALL_Y, SHORT, 'softWhite'), (PIT_Y, LONG, 'paleLilac')):
        row, col, ring, cor, end = roll_cells(g, cy, 0.0, BOTTOM, length)
        m = ring | cor
        names = np.where(row == 0, 'lilacShade', body).astype(object)
        names[end & cor & np.isin(row, (2, 3)) & np.isin(col, (-1, 0))] = 'lilacShade'
        g.paint(m, names[m].astype(str))

    # the violet roll, sunk into the groove: lit top row, pop body, shaded bottom row (in the groove) and a 2x1
    # popShade eye in the middle of each end
    row, col, ring, cor, end = roll_cells(g, TOP_Y, TOP_Z, TOP, LONG)
    m = ring | cor
    names = np.full(X.shape, 'pop', dtype=object)
    names[row == len(TOP) - 1] = 'popLit'
    names[row == 0] = 'popShade'
    names[end & cor & (row == 2) & np.isin(col, (-1, 0))] = 'popShade'
    g.paint(m, names[m].astype(str))

    # the tail: the violet roll's outer layer comes loose at its pit shoulder, runs down its face, across the pit
    # roll's top and down its +Y face to 1 stud off the floor, attached its full length; a 2-stud softWhite hem
    # band 1 stud from its end, the end row popShade (its underside is what the gallery sees from below)
    tx = (X > TAIL[0]) & (X < TAIL[1])

    def rows(z0, z1, y0, y1):
        return tx & (Z > z0) & (Z < z1) & (Y > y0) & (Y < y1)
    tail = (rows(9, 10, 1.5, 3.5) | rows(6, 9, 2.5, 3.5) | rows(6, 7, 2.5, 5.5) | rows(5, 6, 4.5, 6.5)
            | rows(1, 5, 5.5, 6.5))
    names = np.full(X.shape, 'pop', dtype=object)
    names[Z > 9] = 'popLit'
    names[(Z > 2) & (Z < 4)] = 'softWhite'
    names[Z < 2] = 'popShade'
    g.paint(tail, names[tail].astype(str))
