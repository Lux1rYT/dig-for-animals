"""TowelStack (Sudsy Springs, biome 5): design round 2, direction A "stack first" (2026-12-05). A redesign of
props_b05/TowelStack.py after the ship review (6 of 10: the roll was a box with a painted spiral, the folded towels
thin plates, the pale layers dissolved into the mint deck). Kept: the concept (one rolled towel on folded towels, the
roll's spiral end to the pit as the one signature), violet against the mint deck, a pale towel between the roll and
the stack, a wider grounded bottom towel, the envelope, studs on tops, a stud-free end face.

Axes: X right, Y back, Z up; the pit and the camera are on +Y, so world +X shows on the screen's left. Origin = the
middle of the footprint on the ground. Box 9 x 12.5 x 11.5 (rows' box 8 x 12 x 11, each side within 0.5).

The stack (the primary mass, 5.5 high, three plain colour bands, no lines between the towels):
  bottom towel  lilacShade, 9 x 12.5 x 2. Its lowest half stud is a popShade strip all round: the contact line that
                replaces the shadow the biome does not draw. It stands 1 stud proud of the others on the pit side, so
                its studded top shows as a ledge (the wider grounded layer).
  middle towel  pop (violet), 9 x 11.5 x 2, flush with the bottom towel on both sides and at the back.
  top towel     paleLilac (lilac-white: differs from the mint deck in hue, softWhite did not), 8 x 11.5 x 1.5, one
                stud narrower on +X, so one stud of the violet towel's top frames it on the pit's left (the pale
                towel no longer meets the deck there). Its pit front is a soft fold: the top-front half-stud row is
                cut away (a real shoulder: a lit ledge under the deck edge).
  All three have soft front corners: over the last stud at each end the pit front steps back half a stud.
  One jog per towel, each one clean stud, on two different sides: no pyramid, no zigzag.

The roll (violet, the signature): a true circle 6 studs across on the half-stud lattice (rows 4, 8, 10, 10, 12, 12,
  12, 12, 10, 10, 8, 4 cells: the same both ways), axis along Y, 9 long, lying on the top towel on its 2-stud foot:
  no cradle, the whole end circle shows. It sits 1 stud in from the pale towel's -X edge and 1 stud in on +X, its pit
  end 1.5 studs behind the pale towel's front (1 stud of studded deck plus the shoulder), 1 stud short of the back.
  Tone by height, because the light does not shade it: popShade belly (the two rows under the bulge), pop flanks,
  popLit crown (the two top rows: 4 studs wide from above).
  Hem bands: two paleLilac bands, 1 stud wide, 1 stud in from each end, wrapping over the top and down both sides
  (lilacShade on the belly rows): bands go round a roll, nothing runs along it.
  The pit end: a smooth popLit face with the gap between the layers of cloth as one pop line (one tone step under the
  face), half a stud wide, painted flush (a half-stud groove hides behind its own lip at 37.6 degrees), wound about
  1.75 turns from the middle out to the rim at the pit's lower left, where its last cell is cut out: a half-stud step
  in the rim, the towel's loose end. The end layer's top row and the two cells each side of it in the next row are
  studded cells in the crown's tone, so the crown's studs run whole to the end; their pit faces are half a stud high
  and stay smooth like the rest of the face.

Tones (5 meshes): pop 3 (popLit, pop, popShade), paleLilac 2 (paleLilac, lilacShade). popLit, popShade and lilacShade
are the kit's shared values. Rule 6: 14.7% of the top area is smooth (the round roll's half-stud steps, the shoulder).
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

# folded towels, bottom to top: z0, thickness, x0, x1, y0, y1, body, base strip (or None), shoulder on the pit front
TOWELS = [
    (0.0, 2.0, -4.5, 4.5, -6.0, 6.5, 'lilacShade', 'popShade', False),
    (2.0, 2.0, -4.5, 4.5, -6.0, 5.5, 'pop', None, False),
    (4.0, 1.5, -4.5, 3.5, -6.0, 5.5, 'paleLilac', None, True),
]
CORNER = 1.0                                     # soft front corners: the front steps back half a stud over this length

D6 = [4, 8, 10, 10, 12, 12, 12, 12, 10, 10, 8, 4]   # the roll: cells per half-stud row, bottom to top (a true circle)
R_X = -0.5                                       # roll axis: its 2-stud foot sits on the top towel's stud lattice
R_Z = 5.5                                        # roll bottom = the top towel's top
R_Y = (-5.0, 4.0)                                # roll ends; the last half stud on +Y is the smooth end face
BELLY = 2                                        # rows from the bottom in the shade tone
CROWN = 2                                        # rows from the top in the lit tone
BAND = 1.0                                       # hem band width, and its distance in from each end

# the roll's end as the pit sees it (left = world +X), one character per half-stud cell: '#' = the gap between the
# layers of cloth, wound from the middle out to the rim at the lower left
END = ['    ....    ',
       '  ........  ',
       ' ...####... ',
       ' ..#....#.. ',
       '..#..#...#..',
       '.#..#.#..#..',
       '.#.#..#..#..',
       '.#..#...#...',
       ' #...###... ',
       ' .......... ',
       '  ........  ',
       '    ....    ']
TAIL = (8, 1)                                    # the line's last cell (row, column of END), on the rim: cut out
FACE, LINE = 'popLit', 'pop'


def towel(g, z0, th, x0, x1, y0, y1, body, strip, shoulder):
    X, Y, Z = g.X, g.Y, g.Z
    m = (X > x0) & (X < x1) & (Y > y0) & (Y < y1) & (Z > z0) & (Z < z0 + th)
    g.paint(m, body)
    if strip:
        g.paint(m & (Z < z0 + 0.5), strip)                  # the dark base strip all round: the contact line
    g.clear(m & (Y > y1 - 0.5) & ((X > x1 - CORNER) | (X < x0 + CORNER)))   # soft front corners
    if shoulder:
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
    # the pit end: a smooth face with the spiral line, painted flush
    front = m & (Y > y1 - 0.5)
    col = np.floor((R_X + n * 0.25 - X) / 0.5 + 1e-9).astype(int)   # screen column: 0 = world +X = the pit's left
    art = np.array([[ch == '#' for ch in r] for r in END])
    ri = np.clip(n - 1 - row, 0, n - 1)
    ci = np.clip(col, 0, n - 1)
    sp = art[ri, ci]
    g.paint(front & ~sp, FACE, stud=False)
    g.paint(front & sp, LINE, stud=False)
    # the end layer's cells that show from above stay studded cells in the crown's tone, so the crown's studs run
    # whole to the roll's end (their pit faces are half a stud high: smooth)
    g.paint(front & (row == n - 1), 'popLit')
    g.paint(front & (row == n - 2) & (np.abs(X - R_X) > rows[n - 1] * 0.25), 'popLit')
    g.clear(front & (ri == TAIL[0]) & (ci == TAIL[1]))       # the loose end: a half-stud step in the rim


def build(g):
    for t in TOWELS:
        towel(g, *t)
    roll(g)
