"""Adopted into the kit 2026-12-05 (fix round 2: the blind 3-way final tied 3-3-3; taken as the player judge's pick,
flagged for Max); the fix-round-1 version is in props_b05_v3/.

TowelStack (Sudsy Springs, biome 5): polish 2 of design round 2, direction A (2026-12-05). A narrow pass on
scratch/TowelStack_r2_a.py, which beat the first polish in the blind final (2-1). The judges liked its spa-towel read
(three colour bands, the drape, the fold lip, the white end bands, a fabric-like tone-on-tone spiral) but all three
said its 1-cell dark-on-violet spiral vanishes at range, so the roll turned into a can, coin or toilet roll at the
far 1:1 insets. The first polish lost by overcorrecting (a white square Greek-key spiral read as candy, a white base
lost the stack). This pass changes only the end face, the studs on vertical faces and the stack's corners.

Axes: X right, Y back, Z up; the pit and the camera are on +Y, so world +X shows on the screen's left. Origin = the
middle of the footprint on the ground. Box 9 x 12.5 x 11.5 (rows' box 8 x 12 x 11, each side within 0.5).

The stack (kept from the start in colours, sizes and offsets; 5.5 high, three plain colour bands):
  bottom towel  lilacShade, 9 x 12.5 x 2, its lowest half stud a popShade strip all round (the contact line that
                replaces the shadow the biome does not draw). It stands 1 stud proud of the others on the pit side,
                so its studded top shows as a ledge. lilacShade is already the kit's clean cool mid lilac (not the
                grey foamShade); lilacMid was tried and dropped: the base went pale against the deck and the stack
                lost its value step (pale, violet, pale).
  middle towel  pop (violet), 9 x 11.5 x 2, flush with the bottom towel on both sides and at the back.
  top towel     paleLilac, 8 x 11.5 x 1.5, one stud narrower on +X, so one stud of the violet towel's studded top
                runs beside it on the pit's left (the side drape). Its pit front is the fold lip: the top-front
                half-stud row is cut away, a lit half-stud ledge.
  Changed: square front corners. The start stepped every towel's front back half a stud over the last stud at each
  end; at the offset corners those steps read as single-cell notches (gyaw, gthree). One back corner is trimmed
  instead: the violet strip on +X is 11.5 long, so its back half stud (x 3.5..4.5, y -6..-5.5, wall side, never
  seen from the pit) is cut through the two lower towels to the ground, so the strip carries whole studs to the end
  and rule 6 holds.
  Changed: studs only on top faces. Every cell with a filled cell above it is smooth, so the towels' sides and fronts
  (and the roll's flanks and the sides of its bands) are plain colour bands; a top row's side face is half a stud
  high and smooth by size. Tops keep their studs.

The roll (kept: violet, a true circle 6 studs across on the half-stud lattice, rows 4, 8, 10, 10, 12, 12, 12, 12,
  10, 10, 8, 4 cells, axis along Y, 9 long, on the top towel on its 2-stud foot; popShade belly, pop flanks, popLit
  crown; two paleLilac hem bands 1 stud wide, 1 stud in from each end, lilacShade on the belly rows).
  Changed: the pit end. A smooth pop face (one step darker than the old popLit face) with:
    the outer wrap  a 1-cell popLit ring all round (the orthogonally connected outline of the disc), so the end
                    reads as the lit edge of a rolled towel and is cut off from the pop flanks, not a flat lid. Its
                    top cells are the crown's own studded popLit cells, so the ring and the crown are one tone and
                    the crown's studs still run whole to the end. paleLilac and lilacMid rings were tried and
                    dropped: in the drop view the disc's lower half sits on the pale top towel, so a pale ring
                    vanished there and the disc shrank to a violet cog.
    the curl        a lilacShade line (mid lilac, about two value steps over pop, desaturated: reads as cloth, not
                    as white-on-violet candy). It leaves the ring at the lower left (the towel's loose end, the line
                    touching the outer wrap there), runs up the left, over the top, down the right and back along
                    the bottom 2 cells thick (1 cell at the two upper diagonals, so nothing meets at a single-cell
                    corner), then rises into the middle and hooks right: about 1.3 turns. Orthogonal runs only;
                    stair-stepped to follow the circle; a 1-cell pop gap between the curl and the ring and between
                    the turns, so the dark gap winds as a spiral too. Painted flush on the half-stud end layer.
  Lines tried: popLit (one step) read close up but faded to a plain disc at the 1:1 insets; popShade on a popLit
  face read as a dark blob at range; lilacShade with no ring read best at range but the pop face merged with the pop
  flanks in gyaw.

Tones (5 meshes, cap 6): pop 3 (popLit, pop, popShade), paleLilac 2 (paleLilac, lilacShade). popLit, popShade and
lilacShade are the kit's shared values. 562 triangles (budget 1500). Rule 6: 14.9% of the top area is smooth (the
round roll's half-stud treads, the fold lip).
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

# folded towels, bottom to top: z0, thickness, x0, x1, y0, y1, body, base strip (or None), fold lip on the pit front
TOWELS = [
    (0.0, 2.0, -4.5, 4.5, -6.0, 6.5, 'lilacShade', 'popShade', False),
    (2.0, 2.0, -4.5, 4.5, -6.0, 5.5, 'pop', None, False),
    (4.0, 1.5, -4.5, 3.5, -6.0, 5.5, 'paleLilac', None, True),
]

D6 = [4, 8, 10, 10, 12, 12, 12, 12, 10, 10, 8, 4]   # the roll: cells per half-stud row, bottom to top (a true circle)
R_X = -0.5                                       # roll axis: its 2-stud foot sits on the top towel's stud lattice
R_Z = 5.5                                        # roll bottom = the top towel's top
R_Y = (-5.0, 4.0)                                # roll ends; the last half stud on +Y is the smooth end face
BELLY = 2                                        # rows from the bottom in the shade tone
CROWN = 2                                        # rows from the top in the lit tone
BAND = 1.0                                       # hem band width, and its distance in from each end

# the roll's end as the pit sees it (left = world +X), one character per half-stud cell, top row first:
# 'o' = the outer wrap (ring), '#' = the curl, '.' = the face (the gap between the layers of cloth)
END = ['    oooo    ',
       '  ooo..ooo  ',
       ' oo..##..oo ',
       ' o.######.o ',
       'oo.#....#.oo',
       'o.##.##.##.o',
       'o.##.#..##.o',
       'oo##.#.##.oo',
       ' o#..####.o ',
       ' oo..##..oo ',
       '  ooo..ooo  ',
       '    oooo    ']
FACE, LINE, RING = 'pop', 'lilacShade', 'popLit'


def towel(g, z0, th, x0, x1, y0, y1, body, strip, lip):
    X, Y, Z = g.X, g.Y, g.Z
    m = (X > x0) & (X < x1) & (Y > y0) & (Y < y1) & (Z > z0) & (Z < z0 + th)
    g.paint(m, body)
    if strip:
        g.paint(m & (Z < z0 + 0.5), strip)                  # the dark base strip all round: the contact line
    if lip:
        g.clear(m & (Z > z0 + th - 0.5) & (Y > y1 - 0.5))   # the fold's rounded shoulder on the pit side


def roll(g):
    X, Y, Z = g.X, g.Y, g.Z
    rows = np.array(D6)
    n = len(rows)
    y0, y1 = R_Y
    row = np.floor((Z - R_Z) / 0.5 + 1e-9).astype(int)
    rr = np.clip(row, 0, n - 1)
    m = (row >= 0) & (row < n) & (np.abs(X - R_X) < rows[rr] * 0.25) & (Y > y0) & (Y < y1)
    # tone by height: a dark belly under the bulge, mid flanks, a lit crown
    belly = row < BELLY
    names = np.where(row >= n - CROWN, 'popLit', np.where(belly, 'popShade', 'pop')).astype(object)
    g.paint(m, names[m].astype(str))
    # hem bands: over the top and down both sides, a little in from each end
    band = m & (((Y > y0 + BAND) & (Y < y0 + 2 * BAND)) | ((Y > y1 - 2 * BAND) & (Y < y1 - BAND)))
    bn = np.where(belly, 'lilacShade', 'paleLilac').astype(object)
    g.paint(band, bn[band].astype(str))
    # the pit end: a smooth face with the curl and the outer wrap, painted flush
    front = m & (Y > y1 - 0.5)
    col = np.floor((R_X + n * 0.25 - X) / 0.5 + 1e-9).astype(int)   # screen column: 0 = world +X = the pit's left
    ri = np.clip(n - 1 - row, 0, n - 1)
    ci = np.clip(col, 0, n - 1)
    ch = np.array([list(r) for r in END])[ri, ci]
    g.paint(front, FACE, stud=False)
    g.paint(front & (ch == '#'), LINE, stud=False)
    g.paint(front & (ch == 'o'), RING, stud=False)
    # the end layer's cells that show from above are studded crown cells (the ring's tone), so the crown's studs run
    # whole to the roll's end
    g.paint(front & ((row == n - 1) | ((row == n - 2) & (np.abs(X - R_X) > rows[n - 1] * 0.25))), 'popLit')


def studs_on_tops(g):
    """studs only where a cell's top shows: every cell with a filled cell above it goes smooth, so the vertical
    faces carry no studs (a top cell's side face is half a stud high and smooth by size)"""
    filled = g.key > 0
    covered = filled.copy()
    covered[:, :, :-1] &= filled[:, :, 1:]
    covered[:, :, -1] = False
    names = np.array(g.names, dtype=object)[g.key[covered] - 1]
    g.paint(covered, names.astype(str), stud=False)


def build(g):
    for t in TOWELS:
        towel(g, *t)
    # the violet towel's uncovered strip on +X is 11.5 long: its back half stud (the wall side) is cut through the two
    # lower towels to the ground, so the strip carries whole studs to its end (rule 6)
    g.clear((g.X > TOWELS[2][3]) & (g.Y < TOWELS[1][4] + 0.5) & (g.Z < TOWELS[2][0]))
    roll(g)
    studs_on_tops(g)
