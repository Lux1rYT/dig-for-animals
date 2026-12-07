"""TowelStack (Sudsy Springs, biome 5): design round 2, direction B (free): a pyramid of three rolled towels.
Started by one designer (render rounds 1-6) and finished by a second designer (rounds 7-8, this docstring).
Pit side = +Y (voxkit/Blender axes, X right, Y back, Z up; origin = middle of the footprint on the ground). The drop
camera looks from +Y, 37.6 degrees down, so world +X shows on the screen's left. Size 9 x 11 x 9.5 (rows box
8 x 12 x 11: inside it, 0.5 over in x as the current module).

Why rolls only: under the biome's flat light a folded towel is a slab (rounds 1 and 2 tried five folded stacks: they
read as books, a striped box, a layer cake, a label on a box). A roll's end is round in the outline itself, so the
form survives without shading.

Form:
- Two violet (pop) rolls lie side by side on the deck, axis along Y, 5 studs across and 11 long, axes at x = +-2,
  pressed flat against each other at x = 0 (1 stud of squash; a popShade crease on the pit face between them). They
  are the dark base that separates from the mint deck; their bottom half-stud row is the popShade contact strip.
- One pale lilac roll, 6 across and 9 long, lies in the groove between them, its bottom (z 3.5) 1.5 studs below
  their crowns, so the three are one solid mass (rule 19: no hole between the three circles, every slice above
  z 1.5 is one piece). It is the signature: the lightest and biggest end, on top, where the top light makes it
  lightest anyway.
- The top roll is flush with the floor rolls at the back and set back 2 studs from their pit ends (round 7). With the
  ends flush (round 6) the top disc hid the floor rolls' crowns and the two read as one violet base with two curl
  marks; set back, each floor roll shows its own crown in front of the top disc (two humps with a V between them,
  the dark crease running down from the V), so gyaw and gthree read as a pyramid of three rolls and the far views
  show two violet circles under the pale one. Set back 1 was too subtle, 3 made the base a long violet box.
- Every roll ends to the pit in a 1-stud end disc that is a true circle on the half-stud lattice (smooth face), with
  a half-stud spiral line in the roll's shade tone: one strip of cloth wound about 1.5 times (floor rolls: 1.25),
  the loose end running out at the rim low down. The spirals are drawn cell by cell (ART5, ART6), not from a
  formula, so they stay clean.
- The barrels behind the discs use whole-stud treads (half-widths 0.5 / 1.5 / 2.5 and 1 / 2 / 3 on half-stud rows),
  so the studs on every top face stay whole (rule 6); each barrel lies inside its disc's circle, so the outline from
  the pit and from the near-level stop is the true circle.
- Wrap bands go AROUND the rolls (a slice of the barrel, so they follow the steps and show as arcs from the drop
  camera: the one cue that says cylinder under flat light). Pale roll: two 2-stud lilacShade bands, one 1 stud in
  from the far end (it closes the pale roll's outline against the deck) and one 1 stud behind the end disc (it
  draws the disc's upper edge). Violet rolls: one 2-stud popShade band right behind each end disc (round 8): it
  darkens the floor crowns that show in front of the top roll, so it stands in for the shadow under the top roll
  the game does not draw, and the violet end discs stand out in front of it as the rolls' rims. Bands are tone on
  tone: a violet band on the pale roll joined the violet rolls beside it and turned the pale roll into pale blocks in
  a violet frame (round 5).

Tones (4 meshes): paleLilac + lilacShade (pale roll), pop + popShade (violet rolls). No softWhite (it vanishes on the
deck), no lit tones, no lengthwise lines on any top (the kit version's crest and grooves read as a lid and ribbon).
popShade and lilacShade are the kit's shared values. Smooth top share 14% (the end discs' half-stud rims).

Known faults: the pile is top heavy from the near-level stop (a 6 on two 5s; the box is only 9 wide); the spiral
lines are gone past about 100 studs, where the top reads as a pale disc with a faint mark (risk: a toilet roll);
the floor spirals (popShade on pop) are low contrast; from gthree the floor discs' half-stud rim reads a little like
wheels; in gdrop the bottom of the top disc shows as a small pale nub in the V between the floor crowns.
"""
import numpy as np

NAME = 'TowelStack'
BOUNDS = ((-4.5, 4.5), (-6.5, 6.5), (0.0, 11.5))
SETUP = dict(collide=[], shadow=True, budget=1500, meshes=6)
COLOURS = {
    'popShade': (101, 56, 184, 'plastic'),     # shared with BathStoolViolet
    'lilacShade': (160, 146, 200, 'plastic'),  # shared with BathStool
}

FLOOR_Y = (-5.5, 5.5)                   # the floor rolls' far end and pit end; the end disc is the last stud
TOP_Y = (-5.5, 3.5)                     # the top roll's: flush at the back, set back 2 studs from the floor ends
# half-widths per half-stud row, top to middle (the lower half mirrors them)
B5, C5 = [0.5, 1.5, 1.5, 2.5, 2.5], [1.0, 2.0, 2.0, 2.5, 2.5]            # floor rolls: barrel, end disc
B6, C6 = [1.0, 2.0, 2.0, 3.0, 3.0, 3.0], [1.0, 2.0, 2.5, 3.0, 3.0, 3.0]  # top roll: barrel, end disc
FLOOR_X = 2.0                           # floor rolls' axes at +-2: 1 stud of squash where they meet
TOP_Z = 3.5                             # top roll's bottom: every tread it leaves bare on the floor rolls is 1 stud
TOP_BANDS = [(1, 3), (-3, -1)]         # 2-stud wrap bands, (from, to) studs from the far end (+) or the pit end (-)
FLOOR_BANDS = [(-3, -1)]
TOP_BAND_TONE = 'lilacShade'
FLAT_BOTTOM = False                     # True (tried in the last round, rejected: a blockier base): the floor rolls'
                                        # bottom row as wide as the row above
# the spiral lines on the end discs, one character per half-stud cell, top row first, column 0 at the roll's -X side
ART6 = ['    oooo    ',
        '  oooooooo  ',
        ' ooo####ooo ',
        'ooo#oooo#ooo',
        'oo#oooooo#oo',
        'oo#oo##oo#oo',
        'oo#ooo#oo#oo',
        'ooo####oo#oo',
        'oooooooo#ooo',
        ' oooooo#ooo ',
        '  #####ooo  ',
        '    oooo    ']
ART5 = ['   oooo   ',
        ' oooooooo ',
        ' ooo##ooo ',
        'ooo#oo#ooo',
        'oo#oooo#oo',
        'oo#oo#o#oo',
        'ooo##oo#oo',
        ' ooooo#oo ',
        ' #####ooo ',
        '   oooo   ']


def roll(g, cx, z0, ys, barrel, disc, body, shade, band, bands, art, side=0, contact=False):
    """one rolled towel, axis along Y, its spiral end to the pit (+Y). side -1 / +1: cut flat at x = 0 (the two
    floor rolls press against each other there). contact: the bottom half-stud row in popShade."""
    X, Y, Z = g.X, g.Y, g.Z
    Y0, Y1 = ys
    hb = np.array(barrel + barrel[::-1], float)[::-1]      # bottom to top
    hd = np.array(disc + disc[::-1], float)[::-1]
    if FLAT_BOTTOM and contact:
        hb[0], hd[0] = hb[1], hd[1]
    n = len(hb)
    r = n * 0.25
    row = np.floor((Z - z0) / 0.5 + 1e-9).astype(int)
    rr = np.clip(row, 0, n - 1)
    ok = (row >= 0) & (row < n)
    if side:
        ok &= (X * side > 0)
    mb = ok & (np.abs(X - cx) < hb[rr]) & (Y > Y0) & (Y < Y1 - 1)
    md = ok & (np.abs(X - cx) < hd[rr]) & (Y > Y1 - 1) & (Y < Y1)
    g.paint(mb | md, body)
    for a, b in bands:
        a, b = (Y0 + a, Y0 + b) if a >= 0 else (Y1 + a, Y1 + b)
        g.paint(mb & (Y > a) & (Y < b), band)
    face = md & (Y > Y1 - 0.5)
    g.paint(face, body, stud=False)                        # the end face is smooth: the spiral is its only mark
    col = np.floor((X - (cx - r)) / 0.5 + 1e-9).astype(int)
    top = n - 1 - row
    for j, line in enumerate(art):
        for i, ch in enumerate(line):
            if ch == '#':
                g.paint(face & (col == i) & (top == j), shade, stud=False)
    if contact:
        g.paint((mb | md) & (row == 0), 'popShade', stud=False)
    return mb | md


def build(g):
    X, Y = g.X, g.Y
    a = roll(g, FLOOR_X, 0.0, FLOOR_Y, B5, C5, 'pop', 'popShade', 'popShade', FLOOR_BANDS, ART5, side=1, contact=True)
    b = roll(g, -FLOOR_X, 0.0, FLOOR_Y, B5, C5, 'pop', 'popShade', 'popShade', FLOOR_BANDS, ART5, side=-1,
             contact=True)
    g.paint((a | b) & (np.abs(X) < 0.5) & (Y > FLOOR_Y[1] - 0.5), 'popShade', stud=False)   # the crease between them
    roll(g, 0.0, TOP_Z, TOP_Y, B6, C6, 'paleLilac', 'lilacShade', TOP_BAND_TONE, TOP_BANDS, ART6)
