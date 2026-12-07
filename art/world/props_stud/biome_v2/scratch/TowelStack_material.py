"""TowelStack (Sudsy Springs, biome 5), design angle: value and colour structure first.

Three squashed towel rolls along X with capsule-shaped flat ends: a softWhite roll at the wall side, a paleLilac roll
at the pit side (they press 0.5 stud into each other), and the violet hero roll sunk 1 stud into the groove between
them. The hero's loose end (the signature) peels off its front, follows the pale roll's chamfered shoulder and hangs
down the pit face, 1 stud thick and attached all the way, ending 1 stud above the deck. Story: two 2-stud softWhite
hem stripes on the +Y faces (high along the hero roll, near the tail's end) and a spiral on every roll end.

Value plan (Oklab L), three steps: light = paleLilac 0.90 / softWhite 0.93 (pale roll, hems), mid = popLit 0.67 /
lilacShade 0.68 (lit top, ground rows, spirals), dark = pop 0.56 / popShade 0.46 (hero belly, tail, undersides).
The violet hero is the anchor: it holds the whole top of the drop-view outline (the part still seen over the gallery
lip) and its violet belly flows into the tail. Shades go down on the pale keys; the only lit tone is on pop.
"""
import numpy as np

NAME = 'TowelStack'
BOUNDS = ((-5, 5), (-7, 7), (0, 12))
SETUP = dict(collide=[], shadow=True, budget=1500, meshes=6)
COLOURS = {
    'popLit': (172, 116, 236, 'plastic'),      # pop lit step: L 0.668, 0.120 from biome 10's accent
    'popShade': (108, 46, 180, 'plastic'),     # pop shadow step toward violet: L 0.463
    'lilacShade': (160, 140, 200, 'plastic'),  # paleLilac shade, L -0.22: 0.116 from #C9A6FF
}

HALF = 4                       # half length of a roll along X (8 long)
BOT = [2, 3, 3, 3, 2]          # squashed bottom rolls: half-widths per 1-stud row, 6 wide x 5 tall
BOTX = [3, 4, 4, 4, 3]         # and their half-lengths per row: capsule ends, round from the pit too
TOP = [2, 3, 3, 3, 3, 2]       # the hero roll: d6, sunk 1 stud into the groove
TOPX = [2, 3, 4, 4, 4, 3]      # capsule ends; the belly rounds in two steps so the outline pinches into a 2-row
                               # waist over the base (a second step on top made it a ziggurat)
Y_BACK, Y_FRONT, Y_TOP = -3.0, 2.5, -0.5
Z_TOP = 4                      # resting would be z 5: sunk 1 stud

# spiral ends: rows from the top down, columns y = axis-3 .. axis+3 (1 stud each); S = the line between layers,
# B = body, '.' = no cell. Only the end plate (the rows that reach the end) is drawn: its top row and pit-side (+Y)
# edge stay body, so the line never shows on the top or the front; it may run out on the hidden wall side (-Y).
SPIRAL_BOT = ['.BBBB.',        # z4: shortened (the waist)
              'SSSBBB',        # z3: the line only where the hero roll's end overhangs it
              'SBBBBB',        # z2
              'SSSBBB',        # z1
              '.BBBB.']        # z0: shortened
SPIRAL_TOP = ['.BBBB.',        # z9: shortened
              'BBBBBB',        # z8: top row of the end plate
              'SSSSSB',        # z7
              'SBBBSB',        # z6: the plate's bottom row
              'SBSSSB',        # z5: shortened belly row (shaded), the line in popLit shows on it
              '.BBBB.']        # z4: in the groove


def roll(g, ay, z0, prof, lens, tones):
    """a roll along X: half-widths prof and half-lengths lens per 1-stud row. Its flat ends have the squashed
    profile's outline (a capsule); the shorter top and bottom rows round it from the pit too, and where the hero roll
    meets the base the outline pinches into a waist that shows the stack"""
    for i, (hw, h) in enumerate(zip(prof, lens)):
        z = z0 + i
        g.box(-h, h, ay - hw, ay + hw, z, z + 1, tones[i])


def spiral(g, ay, z0, prof, lens, pattern, line):
    """the line on each end: drawn on the outermost stud of every row (the end plate, or the shortened rows' ends)"""
    n = len(prof)
    for r, row in enumerate(pattern):
        i = n - 1 - r
        z = z0 + i
        h = lens[i]
        for ci, ch in enumerate(row):
            if ch != 'S':
                continue
            c = ci - 3
            m = ((np.abs(g.X) > h - 1) & (g.Y > ay + c) & (g.Y < ay + c + 1) & (g.Z > z) & (g.Z < z + 1) & (g.key > 0))
            g.paint(m, line)


def build(g):
    # wall side: softWhite roll, pit side: paleLilac roll; the ground rows in lilacShade (shade goes down)
    roll(g, Y_BACK, 0, BOT, BOTX, ['lilacShade'] + ['softWhite'] * 4)
    roll(g, Y_FRONT, 0, BOT, BOTX, ['lilacShade'] + ['paleLilac'] * 4)
    # the violet hero roll sunk into the groove: shadow underside, mid body, lit top
    roll(g, Y_TOP, Z_TOP, TOP, TOPX, ['popShade', 'popShade', 'pop', 'pop', 'pop', 'popLit'])
    # its hem stripe: 2 studs of softWhite along the pit face (the towel's border on the outer layer), high on the
    # front so the violet belly flows straight into the tail (a band just above the tail cut the tail off as a stem)
    g.paint((g.Y > Y_TOP + 2) & (g.Z > Z_TOP + 3) & (g.Z < Z_TOP + 5) & (g.key > 0), 'softWhite')
    # the tail: peels off the hero roll's front, follows the pale roll's chamfered shoulder and hangs
    # down the pit face, 1 stud thick and attached all the way; it stops 1 stud above the deck so the pale roll's
    # shaded base runs unbroken under it (a tail to the ground read as a leg holding up the violet roll), and its hem
    # sits between violet so it reads as a stripe on the tail, not as a gap
    tx0, tx1 = -1, 3
    yf = Y_FRONT
    g.box(tx0, tx1, Y_TOP + 3, yf + 2, 5, 6, 'pop')           # lying on the pale roll's top
    g.box(tx0, tx1, yf + 2, yf + 3, 4, 5, 'pop')              # the shoulder, hugging the roll's chamfer
    g.box(tx0, tx1, yf + 3, yf + 4, 2, 4, 'softWhite')        # 2-stud hem stripe near the end
    g.box(tx0, tx1, yf + 3, yf + 4, 1, 2, 'pop')              # the end
    # spiral ends
    spiral(g, Y_BACK, 0, BOT, BOTX, SPIRAL_BOT, 'lilacShade')
    spiral(g, Y_FRONT, 0, BOT, BOTX, SPIRAL_BOT, 'lilacShade')
    spiral(g, Y_TOP, Z_TOP, TOP, TOPX, SPIRAL_TOP, 'popLit')   # a lit layer edge: shows on the shaded end
