"""TowelStack (Sudsy Springs, biome 5), fix pass "ends to the camera". Pit side = +Y (voxkit/Blender axes, X right,
Y back, Z up; origin = middle of the footprint on the ground). Rows box 8 x 12 x 11 (built 8 x 12 x 10.5).

The fault this fixes: the old rolls ran along X, so their round ends faced +-X and the drop camera (from +Y) saw two
pale slabs and a violet cushion, never a spiral. Here all three rolls run along Y, so every spiral end faces the camera.

Primary: the spa pyramid, two paleLilac rolls side by side on the floor and the violet roll in their groove. The floor
rolls are 4 wide and 5 tall (half-widths [1, 2, 1] rows 1 / 3 / 1 stud; the drop view's 37.6 degree look shortens
their ends to about 4 x 4, so they read round where it matters) and 12 long. The violet roll is the rule-7 d6 on
half-stud rows [1,2,2,3,3,3,3,3,3,2,2,1] (6 x 6), 10 long, its back flush with theirs, so their crowns show 2 studs in
front of it, and its bottom lip sits half a stud down in their groove (z 4.5-10.5). The two floor rolls only touch
along a 3-stud seam; the notches above and below it are dark popShade creases, filled a stud in (no tunnels), and the
seam itself is a 1-stud slot a stud deep with a popShade back, so one dark line runs from the floor to the violet
roll's belly between the two floor ends.

Signature: the violet roll's end, 1.5x the others: a pop outer ring, a rounded popShade ring and a popLit 2x2 core
sunk half a stud, the dark line running out through the top-left corner to the -X shoulder (the towel's loose edge),
so it reads as a spiral, not a target. Story (+Y, 2 studs): the two floor ends, each a lilacShade ring around a
softWhite 2x3 core sunk half a stud (the 1-stud ring also shows as a hem on their crowns); and a 2-stud softWhite
hem band around the violet roll, 2 studs behind its end. No tail: on +Y it would cover a spiral (the old one read as
a white post).

Tones (6 meshes, the brief's pop 3 / paleLilac 2 / softWhite 1): violet roll popShade belly row (the dark crease on
the floor rolls), pop sides and shoulders, popLit on the 2-wide crown only (a narrow highlight reads round from
above); floor rolls lilacShade ground row and end ring, paleLilac above; softWhite only on the floor cores and the
hem band. popLit / popShade / lilacShade are copied from the current kit (one palette).
"""
import numpy as np

NAME = 'TowelStack'
BOUNDS = ((-4.5, 4.5), (-6.5, 6.5), (0.0, 11.5))
SETUP = dict(collide=[], shadow=True, budget=1500, meshes=6)
COLOURS = {
    'popLit': (181, 111, 220, 'plastic'),      # pop lit: L +0.10, hue +9 deg toward yellow; 0.115 from biome 10
    'popShade': (101, 56, 184, 'plastic'),     # pop shadow: L -0.09, hue -9 deg toward blue; undersides, creases
    'lilacShade': (160, 146, 200, 'plastic'),  # paleLilac shadow: L -0.20 (rule 8); ground rows, end rings
}

BACK = -6.0                                     # every roll's back end (the wall side, unseen)
ROW = 0.5
FLOOR = [1, 1, 2, 2, 2, 2, 2, 2, 1, 1]          # floor roll half-widths per half-stud row: 4 wide, 5 tall
TOP = [1, 2, 2, 3, 3, 3, 3, 3, 3, 2, 2, 1]      # d6 (rule 7) on half-stud rows: 6 wide, 6 tall
FLOOR_X, FLOOR_Y1 = (-2.0, 2.0), 6.0            # floor roll axes, front end
TOP_Z, TOP_Y1 = 4.5, 4.0                        # violet roll bottom (its lip half a stud into the groove), front end
HEM_Y = (0.0, 2.0)                              # the violet roll's hem band, 2 studs behind its end
SINK = 0.5                                      # core recess


def profile(g, cx, z0, y1, hws):
    hws = np.array(hws)
    n = len(hws)
    dz = g.Z - z0
    row = np.floor(dz / ROW + 1e-9).astype(int)
    a = np.floor(np.abs(g.X - cx) + 1e-9) + 0.5           # 0.5, 1.5, 2.5 studs from the axis
    m = (row >= 0) & (row < n) & (a < hws[np.clip(row, 0, n - 1)]) & (g.Y > BACK) & (g.Y < y1)
    return m, dz, a


def floor_roll(g, cx):
    m, dz, a = profile(g, cx, 0.0, FLOOR_Y1, FLOOR)
    names = np.where(dz < 1, 'lilacShade', 'paleLilac').astype(object)
    end = g.Y > FLOOR_Y1 - 1
    core = m & (a < 1) & (dz > 1) & (dz < 4)                # 2 wide, 3 tall: a 1-stud ring all round
    names[m & end] = 'lilacShade'
    names[core] = 'softWhite'
    g.paint(m, names[m].astype(str))
    g.clear(core & (g.Y > FLOOR_Y1 - SINK))
    # the seam with the other floor roll: a half-stud slot a stud deep, so a dark line splits the two ends
    seam = m & (np.abs(g.X) < 0.5) & (dz > 1) & (dz < 4)
    g.paint(seam & (g.Y > FLOOR_Y1 - 1.5), 'popShade')
    g.clear(seam & (g.Y > FLOOR_Y1 - 1))
    return m


def top_roll(g):
    m, dz, a = profile(g, 0.0, TOP_Z, TOP_Y1, TOP)
    X, Y = g.X, g.Y
    names = np.where(dz < 1, 'popShade', np.where(dz < 5.5, 'pop', 'popLit')).astype(object)   # popLit: the 2-wide crown
    end = Y > TOP_Y1 - 1
    core = m & (a < 1) & (dz > 2) & (dz < 4)
    ring = ((a < 1) & (((dz > 1) & (dz < 2)) | ((dz > 4) & (dz < 5)))) | ((a > 1) & (a < 2) & (dz > 2) & (dz < 4))
    # the dark line runs on out through the top-left corner to the shoulder: the towel's loose edge
    spiral = (X < 0) & (((a > 1) & (a < 2) & (dz > 4) & (dz < 5)) | ((a > 2) & (dz > 3.5) & (dz < 4.5)))
    names[m & end & (ring | spiral)] = 'popShade'
    names[core] = 'popLit'
    g.paint(m, names[m].astype(str))
    g.clear(core & (Y > TOP_Y1 - SINK))
    return m


def skin(m):
    """the cells of m with an empty 4-neighbour in X or Z: its outer layer, one cell deep"""
    inner = m.copy()
    inner[1:, :, :] &= m[:-1, :, :]
    inner[:-1, :, :] &= m[1:, :, :]
    inner[:, :, 1:] &= m[:, :, :-1]
    inner[:, :, :-1] &= m[:, :, 1:]
    inner[0, :, :] = inner[-1, :, :] = False
    inner[:, :, 0] = inner[:, :, -1] = False
    return m & ~inner


def build(g):
    X, Y, Z = g.X, g.Y, g.Z
    # creases: the notches between the floor rolls, below their seam and under the violet roll's lip, a stud in
    g.box(-1, 1, BACK, FLOOR_Y1 - 1, 0, 1, 'popShade')
    g.box(-1, 1, BACK, TOP_Y1 - 1, 4, TOP_Z, 'popShade')
    for cx in FLOOR_X:
        floor_roll(g, cx)
    tm = top_roll(g)
    # hem band: the violet roll's outer layer (two cells deep on the sides), 2 studs wide, above its belly
    sk = skin(tm)
    sk |= skin(tm & ~sk)
    g.paint(sk & (Y > HEM_Y[0]) & (Y < HEM_Y[1]) & (Z > TOP_Z + 1), 'softWhite')
