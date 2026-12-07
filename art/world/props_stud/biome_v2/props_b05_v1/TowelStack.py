"""TowelStack (Sudsy Springs, biome 5): final kit prop, from the blind panel's winner (TowelStack_silhouette) with the
runners-up's best ideas and the judges' critiques worked in. Pit side = +Y (voxkit/Blender axes, X right, Y back,
Z up; origin = middle of the footprint on the ground).

Primary: three squashed towel rolls along X, all whole-stud round profiles (rule 7). On the floor a softWhite roll on
the wall side (-Y) and a paleLilac roll on the pit side (+Y), both d6 [2,3,3,3,3,2]; on top a violet roll, squashed
d6 [2,3,3,3,2] (6 wide, 5 tall), sunk 1 stud into their groove (z 5-10 instead of resting at 6-11), so the stack sags.
Every roll has a 1-stud rounded end: the outer layer stops 1 stud short and the core pokes out, which rounds the plan
and gives the outline its capsule ears. The wall roll is 1 stud shorter at each end, so from the pit side the outline
pinches into a waist between the violet roll and the pit roll: two stacked roll capsules, not a column.

Signature: the violet roll's tail, 3 wide (x -1.5..1.5) and 1 stud thick, in popLit (the towel's paler loose end, a
value step off the pop roll, so tail and roll do not merge into one violet T). Its outer layer comes loose under the
lit crown (the crown stays a clean plate), runs 1 stud proud down the roll's +Y face, over the pit roll's shoulder as
a stair and down its +Y face to 1 stud above the floor, attached to a roll the whole way (dirt cut rule: nothing
free-standing).

Story: (1) a 2-stud softWhite hem band across the tail's end (+Y), with a 1-stud popShade end row under it (the
underside the gallery sees from below); (2) spiral ends on both ends of every roll: the outer layer recessed 1 stud,
the proud core as a shaded ring (lilacShade on the floor rolls, popShade on the violet roll) round an eye in the body
tone, so each end reads pale layer / shaded ring / eye; (3) the sag.

Colours (6 meshes): pop in 3 tones (popLit crown row and tail, pop body, popShade groove row, end rings and tail end),
paleLilac in 2 (paleLilac, lilacShade ground rows and end rings), softWhite 1 (wall roll, hem band).
"""
import numpy as np

NAME = 'TowelStack'
BOUNDS = ((-4.5, 4.5), (-6.5, 6.5), (0.0, 11.5))
SETUP = dict(collide=[], shadow=True, budget=1500, meshes=6)
COLOURS = {
    'popLit': (181, 111, 220, 'plastic'),      # pop lit: L +0.10, hue +9 deg toward yellow; 0.115 from biome 10
    'popShade': (101, 56, 184, 'plastic'),     # pop shadow: L -0.09, hue -9 deg toward blue; undersides, end rings
    'lilacShade': (160, 146, 200, 'plastic'),  # paleLilac shadow: L -0.20 (rule 8); ground rows, end rings
}

# whole-stud half-widths per 1-stud row, bottom to top (rule 7)
BOTTOM = [2, 3, 3, 3, 3, 2]       # d6 on the floor
TOP = [2, 3, 3, 3, 2]             # squashed d6 (6 wide, 5 tall)
WALL_Y, PIT_Y, TOP_Y = -3.5, 2.5, -0.5
TOP_Z = 5.0                       # resting on the pair would be z 6: sunk 1 stud into the groove
LONG = 3.5                        # outer layer half-length; the core pokes 1 stud further (9 long)
SHORT = 2.5                       # the wall roll, hidden inside the outline from the pit side
TAIL = (-1.5, 1.5)                # tail x range: 3 studs, centred
VIOLET = ['popShade', 'pop', 'pop', 'pop', 'popLit']    # violet roll tones per row, bottom to top (groove row shaded)
TAIL_TONE = 'popLit'              # the towel's paler loose end: a value step off the pop roll, so the tail reads as a
                                  # ribbon hanging off the roll, not one violet T with it


def roll_cells(g, cy, z0, hws, ring_x):
    """per-cell masks of one roll: all its cells, the end core (proud of the outer layer by 1 stud: the profile shrunk
    by one stud all round, d6 -> the d4 octagon [1, 2, 2, 1]) and the proud part of that core outside its eye (the
    spiral's shaded ring)"""
    hws = np.array(hws)
    n = len(hws)
    core_hw = np.array([0] + [min(hws[r - 1:r + 2]) - 1 for r in range(1, n - 1)] + [0])
    row = np.floor(g.Z - z0 + 1e-9).astype(int)
    col = np.floor(g.Y - cy + 1e-9).astype(int)
    ok = (row >= 0) & (row < n)
    rr = np.clip(row, 0, n - 1)
    a = np.abs(col + 0.5)                       # 0.5, 1.5, 2.5 studs from the axis
    dx = np.abs(g.X)
    body = ok & (a < hws[rr]) & (dx < ring_x)
    core = ok & (a < core_hw[rr]) & (dx < ring_x + 1)
    eye = core & (a < 1) & (np.abs(row - (n - 1) / 2) < 1)    # 2x2 on the d6, 2x1 on the 5-row roll
    line = core & ~eye & (dx > ring_x)
    return row, body | core, core & (dx > ring_x), line


def build(g):
    X, Y, Z = g.X, g.Y, g.Z

    # the two floor rolls: the short wall one softWhite, the long pit one paleLilac; a lilacShade ground row, and on
    # each end the proud core in lilacShade round a pale eye: pale outer layer, shaded ring, pale eye (a half-stud
    # ring kept the ears pale but made 23% of the top area smooth, rule 6)
    for cy, ring_x, tone in ((WALL_Y, SHORT, 'softWhite'), (PIT_Y, LONG, 'paleLilac')):
        row, m, poke, line = roll_cells(g, cy, 0.0, BOTTOM, ring_x)
        names = np.where(row == 0, 'lilacShade', tone).astype(object)
        names[line] = 'lilacShade'
        g.paint(m, names[m].astype(str))

    # the violet roll, sunk into the groove: popLit crown row, pop body, popShade groove row; on each end the proud
    # core in popShade round a pop eye (a popShade belly row was tried: it mottled the ends)
    row, m, poke, line = roll_cells(g, TOP_Y, TOP_Z, TOP, LONG)
    names = np.array(VIOLET, dtype=object)[np.clip(row, 0, len(TOP) - 1)]
    names[poke] = 'pop'
    names[line] = 'popShade'
    g.paint(m, names[m].astype(str))

    # the tail: the violet roll's outer layer comes loose under the crown (the crown stays a clean plate: a tail
    # flush with it notched the plate into a keyhole), runs down its face, across the pit roll's top and over its
    # shoulder as a stair, and down its +Y face to 1 stud off the floor, attached its full length; a 2-stud softWhite
    # hem band 1 stud from its end, the end row popShade
    tx = (X > TAIL[0]) & (X < TAIL[1])

    def rows(z0, z1, y0, y1):
        return tx & (Z > z0) & (Z < z1) & (Y > y0) & (Y < y1)
    tail = rows(6, 9, 2.5, 3.5) | rows(6, 7, 2.5, 5.5) | rows(5, 6, 4.5, 6.5) | rows(1, 5, 5.5, 6.5)
    names = np.full(X.shape, TAIL_TONE, dtype=object)
    names[(Z > 2) & (Z < 4)] = 'softWhite'
    names[Z < 2] = 'popShade'
    g.paint(tail, names[tail].astype(str))
