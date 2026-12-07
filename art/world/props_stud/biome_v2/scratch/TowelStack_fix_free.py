"""TowelStack (Sudsy Springs, biome 5): fix pass, wildcard angle. Pit side = +Y (voxkit/Blender axes, X right, Y back,
Z up; origin = middle of the footprint on the ground).

Fault fixed: the old floor rolls (white behind lilac) merged into one pale slab, their round ends faced +-X so the
drop camera never saw a spiral, and the white tail read as a post.

Primary: three folded towels flat, paleLilac / pop / softWhite bottom to top, each 8 x 10 x 2. Each has a rounded fold
all round: a 1-stud band (studded faces, whole studs) between two half-stud rows set in 1 stud, so the stack shows a
lit ledge and a shadow crease between every towel and the outline notches at each crease (the "pile of soft layers"
read at 100 studs). The violet towel sits between the two pale ones, so they never touch.
Signature: a violet d6 roll on top (half-stud rows, the old [1,2,2,3,3,3,3,3,3,2,2,1] profile), 7 long, axis along Y,
sunk 1 into the white towel, its +Y end facing the pit. Body tones by height: popShade belly, pop face, popLit crown.
Story (+Y): (1) the roll's end is a popLit disc (a half-stud front layer) with a whole-stud square spiral recessed half
a stud in popShade, 1.25 turns from the centre out to the rim (L 0.66 vs 0.47, it holds at 100 studs); (2) a 2-stud
popLit border band across the violet towel's fold, right of centre.
Tones (6 meshes: pop 3, paleLilac 2 with lilacShade, softWhite 1; lilacShade also under the white towel). popLit,
popShade and lilacShade are the kit's shared values (BathStoolViolet, BathStool). No loose bits (rule 16: optional).
"""
import numpy as np

NAME = 'TowelStack'
BOUNDS = ((-4.5, 4.5), (-6.5, 6.5), (0.0, 11.5))
SETUP = dict(collide=[], shadow=True, budget=1500, meshes=6)
COLOURS = {
    'popLit': (181, 111, 220, 'plastic'),      # shared with BathStoolViolet (one palette per kit)
    'popShade': (101, 56, 184, 'plastic'),     # shared with BathStoolViolet
    'lilacShade': (160, 146, 200, 'plastic'),  # shared with BathStool
}

# folded towels: z0, x0, x1, y0, y1, body, shade (bottom half-row)
TOWELS = [
    (0.0, -4.0, 4.0, -5.0, 5.0, 'paleLilac', 'lilacShade'),
    (2.0, -4.0, 4.0, -5.0, 5.0, 'pop', 'popShade'),
    (4.0, -4.0, 4.0, -5.0, 5.0, 'softWhite', 'lilacShade'),
]
D6 = [1, 2, 2, 3, 3, 3, 3, 3, 3, 2, 2, 1]        # roll half-widths per half-stud row, bottom to top
R_Z = 5.0                                        # roll bottom: sunk 1 into the top towel
R_Y = (-3.0, 4.0)                                # roll ends; +Y end = the spiral face
# spiral line on the +Y end, whole-stud cells: (column from x -3, row from the roll bottom); from the centre out
SPIRAL = [(3, 2), (4, 2), (4, 3), (4, 4), (3, 4), (2, 4), (1, 4), (1, 3), (1, 2), (1, 1), (0, 1)]
HEM_X = (1.0, 3.0)                               # 2-stud popLit border band across the violet towel's fold


def towel(g, z0, x0, x1, y0, y1, body, shade):
    X, Y, Z = g.X, g.Y, g.Z
    inner = (X > x0 + 1) & (X < x1 - 1) & (Y > y0 + 1) & (Y < y1 - 1)
    outer = (X > x0) & (X < x1) & (Y > y0) & (Y < y1)
    corner = ((X < x0 + 1) | (X > x1 - 1)) & ((Y < y0 + 1) | (Y > y1 - 1))
    g.paint(inner & (Z > z0) & (Z < z0 + 0.5), shade)
    g.paint(outer & ~corner & (Z > z0 + 0.5) & (Z < z0 + 1.5), body)
    g.paint(inner & (Z > z0 + 1.5) & (Z < z0 + 2.0), body)
    return outer & (Z > z0) & (Z < z0 + 2)


def roll(g):
    X, Y, Z = g.X, g.Y, g.Z
    hws = np.array(D6)
    dz = Z - R_Z
    row = np.floor(dz / 0.5 + 1e-9).astype(int)
    rr = np.clip(row, 0, len(hws) - 1)
    m = (row >= 0) & (row < len(hws)) & (np.abs(X) < hws[rr]) & (Y > R_Y[0]) & (Y < R_Y[1])
    names = np.where(dz < 2.5, 'popShade', np.where(dz < 4.5, 'pop', 'popLit')).astype(object)
    g.paint(m, names[m].astype(str))
    # the +Y end: a flat popLit face (the lit cut edges of the layers), the spiral line recessed half a stud in popShade
    col = np.floor(X + 3).astype(int)
    srow = np.floor(dz).astype(int)
    line = np.zeros_like(m)
    for a, b in SPIRAL:
        line |= (col == a) & (srow == b)
    front = m & (Y > R_Y[1] - 0.5)
    g.paint(front & ~line, 'popLit')
    g.paint(m & line & (Y > R_Y[1] - 1.0) & (Y < R_Y[1] - 0.5), 'popShade')
    g.clear(front & line)
    return m


def build(g):
    X, Y, Z = g.X, g.Y, g.Z
    ms = [towel(g, *t) for t in TOWELS]
    hem = (g.key > 0) & ms[1] & (X > HEM_X[0]) & (X < HEM_X[1]) & (Y > TOWELS[1][4] - 2)
    g.paint(hem, 'popLit')
    roll(g)
