"""TowelStack (Sudsy Springs, biome 5): polish of design round 2, direction A (2026-12-05). Started from
scratch/TowelStack_r2_a.py (one rolled violet towel with white end bands on a stack of folded towels), which won the
blind panel; this pass fixes the judges' notes in six render rounds and keeps what won: the clear "rolled towel on
folded towels" read, the white end bands, the dark ground row and a clean, symmetric roll circle.

Axes: X right, Y back, Z up; the pit and the camera are on +Y, so world +X shows on the screen's left. Origin = the
middle of the footprint on the ground. Box 9 x 13 x 11.5 (rows' box 8 x 12 x 11, each side within 0.5).

The stack (lower and wider than the start's: 4.5 high instead of 5.5, so the roll could grow):
  Three folded towels, each 1.5 thick and 9 wide, centred under the roll in X (the start's stack sat a stud off the
  roll). They are staggered in depth, one stud per towel in one direction: each pit front stands 1 stud behind the
  one below (fronts at y 6.5, 5.5, 4.5; backs flush at -6.5; so 13, 12 and 11 deep). From the pit each towel shows
  a 1-stud studded ledge and its front, so the three read as separate towels of different sizes, not one cake.
  bottom towel  lilacMid (a clean pale lilac; the start's grey-lilac lilacShade read dull), with a popShade ground
                row: its lowest half stud, all round, the contact line that replaces the shadow the biome does not
                draw.
  middle towel  pop (violet). Its lowest half-stud row is popShade (the crease under the fold) and its uncovered
                ledge row is popLit (the lit top of the fold), so lit ledge > violet face > dark crease paints the
                rounded fold edge that the flat light cannot shade.
  top towel     paleLilac (lilac-white, differs from the mint deck in hue), its lowest half-stud row lilacMid.
  Vertical towel sides are smooth (no studs below the top row): the studded sides read as waffle. Studs stay on
  every top face; all exposed tops are whole studs so rule 6 holds.
  The loose end: the top towel's corner, 2 studs wide at the +X front (the screen's left), 1 stud thick, lies on
  the middle towel's ledge and hangs down its front to z 2 (half a stud above the bottom towel's ledge, so it hangs
  and does not read as a strap). Its top-front cell is cut (the fold over the edge) and its lowest row is lilacMid
  (a hem). Solid and attached (rule 19: the gap under it is a recess against the middle towel, not a hole).

The roll (violet, the hero mass): 7 studs across (the start's was 6), 8 long (y -4.5 .. 3.5), axis along Y at x 0,
  lying on the top towel on a 3-stud foot; 1 stud of studded towel shows in front of it, 2 behind.
  End disc (half a stud thick): a true circle on the half-stud lattice, rows 6-8-10-12-12-14-14 cells, mirrored at
  the bottom: the cap steps one cell per side per row, so the disc reads round, not flattened (the start's 4-8 jump).
  Barrel behind it: the disc's rows except the second from top and bottom (6 cells instead of 8), so the crown's first
  tread is a whole stud; everywhere inside the disc, so nothing shows past the disc's rim from the pit.
  Tone by height: popShade belly (the two bottom rows), pop flanks, popLit crown (the two top rows, 3 studs wide
  from above).
  Hem bands: two paleLilac bands, 1 stud wide, 2 studs in from each end (lilacMid on the belly rows). Pulled in a
  stud from the start's, so no white sliver shows beside the end disc's rim.
  The pit end: a smooth pop face with a paleLilac spiral line, painted flush. Light on violet won the test against
  dark (popShade on a popLit face) in the 1:1 far insets: the light swirl still reads at 165 studs, the dark one
  turns into a darker disc. The line uses orthogonal runs only (no cells touching only at a corner): from the loose
  end on the rim at the lower left (screen) an outer turn 2 cells thick runs inside a 1-cell violet rim up, over,
  down and back along the bottom, then a 1-cell line climbs the inner square, crosses it and hooks into the middle:
  about 1.75 turns. The face's top row is a studded popLit crown cell, so the crown's studs run whole to the end.

Tones (5 meshes, cap 6): pop 3 (popLit, pop, popShade), paleLilac 2 (paleLilac, lilacMid). popLit, popShade and
lilacMid are the kit's shared values. 594 triangles (budget 1500). Rule 6: 13% of the top area is smooth (the disc
and barrel half-stud treads, the flap's rounded edge).

Tried and dropped: a barrel with whole-stud treads only (blocky, ribbed in gyaw); a half-stud rounded shoulder cut on
the towels' pit edges (read as a thin slot and pushed rule 6 over 15%; the painted lit ledge replaced it); towels
offset 1 stud left and right in turn (a pile outline, but not centred under the roll); a 3-wide flap in the middle
of the front (read as a box or a plug in the violet band); a 1-stud-thick end disc (a nub at its second row);
cap (foam white) bands or spiral line (no better at 1:1, a sixth mesh); a plain pop crown (darker roll top, louder
stripes); a 7-long roll (lower outline, but a stubby drum with crowded bands).
"""
import numpy as np

NAME = 'TowelStack'
BOUNDS = ((-4.5, 4.5), (-6.5, 6.5), (0.0, 11.5))
SETUP = dict(collide=[], shadow=True, budget=1500, meshes=6)
COLOURS = {
    'popLit': (181, 111, 220, 'plastic'),      # shared with BathStoolViolet (one palette per kit)
    'popShade': (101, 56, 184, 'plastic'),     # shared with BathStoolViolet
    'lilacMid': (212, 204, 240, 'plastic'),    # paleLilac's mid step: L -0.036, hue -9 (toward violet)
}

# folded towels, bottom to top: z0, thickness, x0, x1, y0, y1, body, the tone of its lowest half-stud row (all round)
TOWELS = [
    (0.0, 1.5, -4.5, 4.5, -6.5, 6.5, 'lilacMid', 'popShade'),
    (1.5, 1.5, -4.5, 4.5, -6.5, 5.5, 'pop', 'popShade'),
    (3.0, 1.5, -4.5, 4.5, -6.5, 4.5, 'paleLilac', 'lilacMid'),
]
LIT = {1: 'popLit'}                              # towels whose uncovered top row (the ledge) is lit: a rounded fold
SHOULDERS = ()                                   # towels with a half-stud shoulder cut on the pit edge (tried: off)
CORNER = 1.0                                     # the shoulder's soft front corners: cut this far from each side
SMOOTH_SIDES = True                              # vertical towel sides without studs (studs on the tops only)
FLAP = (2.5, 4.5, 2.0)                           # the top towel's hanging end: x0, x1, bottom z (1 stud thick)

# the roll: half-widths per half-stud row, top row to the middle (the lower half mirrors them)
DISC = [1.5, 2.0, 2.5, 3.0, 3.0, 3.5, 3.5]       # the end disc: a true circle, 1 cell per side per step at the cap
BARREL = [1.5, 1.5, 2.5, 3.0, 3.0, 3.5, 3.5]     # behind the disc: the disc's rows but the second (a whole tread)
R_X = 0.0
R_Z = 4.5                                        # roll bottom = the top towel's top
R_Y = (-4.5, 3.5)                                # roll ends; the last stud on +Y is the end disc
DISC_T = 0.5                                     # the end disc's thickness
BELLY = 2                                        # rows from the bottom in the shade tone
CROWN = 2                                        # rows from the top in the lit tone
BANDS = [(2.0, 3.0)]                             # hem bands, studs in from each end
BAND, BAND_BELLY = 'paleLilac', 'lilacMid'

# the roll's end as the pit sees it (left = world +X), one character per half-stud cell, top row first
END = ['    ......    ',
       '   .######.   ',
       '  .########.  ',
       ' .##......##. ',
       ' .##.####.##. ',
       '.##..#..#..##.',
       '.##..#..#..##.',
       '.##..#.##..##.',
       '.##..#.....##.',
       ' .##.#....##. ',
       ' .##.#....##. ',
       '  ##.######.  ',
       '   ..#####.   ',
       '    ......    ']
FACE, LINE = 'pop', 'paleLilac'


def towel(g, i, z0, th, x0, x1, y0, y1, body, under):
    X, Y, Z = g.X, g.Y, g.Z
    m = (X > x0) & (X < x1) & (Y > y0) & (Y < y1) & (Z > z0) & (Z < z0 + th)
    side = m & ((X < x0 + 0.5) | (X > x1 - 0.5) | (Y < y0 + 0.5) | (Y > y1 - 0.5)) & (Z < z0 + th - 0.5)
    g.paint(m, body)
    if SMOOTH_SIDES:
        g.paint(side, body, stud=False)
    if under:
        g.paint(m & (Z < z0 + 0.5), under, stud=not SMOOTH_SIDES)
    if i in SHOULDERS:
        front = m & (Y > y1 - 0.5)
        g.clear(front & (Z > z0 + th - 0.5))                                  # the fold's rounded shoulder
        g.clear(front & ((X < x0 + CORNER) | (X > x1 - CORNER)))             # soft front corners


def flap(g):
    """the top towel's loose end, 1 stud thick: it lies on the middle towel's ledge and hangs down its pit front"""
    X, Y, Z = g.X, g.Y, g.Z
    z0, th, tx0, tx1, ty0, ty1, body, _ = TOWELS[-1]
    x0, x1, zb = FLAP
    top = z0 + th
    xs = (X > x0) & (X < x1)
    on = xs & (Y > ty1) & (Y < ty1 + 1.0) & (Z > z0) & (Z < top)
    down = xs & (Y > ty1 + 1.0) & (Y < ty1 + 2.0) & (Z > zb) & (Z < top)
    g.paint(on | down, body, stud=True)
    g.paint(down & (Z < top - 0.5), body, stud=not SMOOTH_SIDES)
    g.paint(down & (Z < zb + 0.5), TOWELS[-1][7], stud=not SMOOTH_SIDES)   # its hem: the towel's under tone
    g.clear(down & (Y > ty1 + 1.5) & (Z > top - 0.5))      # its fold over the edge is rounded


def roll(g):
    X, Y, Z = g.X, g.Y, g.Z
    hd = np.array(DISC + DISC[::-1], float)[::-1]       # bottom to top
    hb = np.array(BARREL + BARREL[::-1], float)[::-1]
    n = len(hd)
    y0, y1 = R_Y
    row = np.floor((Z - R_Z) / 0.5 + 1e-9).astype(int)
    rr = np.clip(row, 0, n - 1)
    ok = (row >= 0) & (row < n)
    mb = ok & (np.abs(X - R_X) < hb[rr]) & (Y > y0) & (Y < y1 - DISC_T)
    md = ok & (np.abs(X - R_X) < hd[rr]) & (Y > y1 - DISC_T) & (Y < y1)
    m = mb | md
    belly = row < BELLY
    names = np.where(row >= n - CROWN, 'popLit', np.where(belly, 'popShade', 'pop')).astype(object)
    g.paint(m, names[m].astype(str))
    for a, b in BANDS:
        band = mb & (((Y > y0 + a) & (Y < y0 + b)) | ((Y > y1 - b) & (Y < y1 - a)))
        bn = np.where(belly, BAND_BELLY, BAND).astype(object)
        g.paint(band, bn[band].astype(str))
    # the pit end: a smooth face with the spiral line, painted flush
    front = md & (Y > y1 - 0.5)
    col = np.floor((R_X + n * 0.25 - X) / 0.5 + 1e-9).astype(int)   # screen column: 0 = world +X = the pit's left
    art = np.array([[ch == '#' for ch in r] for r in END])
    ri = np.clip(n - 1 - row, 0, n - 1)
    ci = np.clip(col, 0, n - 1)
    sp = art[ri, ci]
    g.paint(front & ~sp, FACE, stud=False)
    g.paint(front & sp, LINE, stud=False)
    # the face's top row stays a studded crown cell, so the crown's studs run whole to the roll's end
    g.paint(front & (row == n - 1), 'popLit')


def build(g):
    for i, t in enumerate(TOWELS):
        towel(g, i, *t)
    X, Y, Z = g.X, g.Y, g.Z
    for i, tone in LIT.items():
        z0, th, x0, x1, y0, y1, body, under = TOWELS[i]
        nz0, nth, nx0, nx1, ny0, ny1 = TOWELS[i + 1][:6]
        ledge = (g.key > 0) & (X > x0) & (X < x1) & (Y > y0) & (Y < y1) & (Z > z0 + th - 0.5) & (Z < z0 + th)
        ledge &= ~((X > nx0) & (X < nx1) & (Y > ny0) & (Y < ny1))
        g.paint(ledge, tone)
    if FLAP:
        flap(g)
    roll(g)
