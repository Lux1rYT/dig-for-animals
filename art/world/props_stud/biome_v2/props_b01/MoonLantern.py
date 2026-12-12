"""MoonLantern (biome 1, Blossom Valley), set batch A, 2026-12-07; fix round 1 2026-12-08. Scratch candidate for
props_b01/MoonLantern.py.

The Moon Gate falls' big paper lantern, hung from the ceiling (ConfigB01 `ceilingClusters`, kind "MoonLantern", on a
6-stud rope of 1 x 1; Biome01.ceiling places the model bottom first, its top under the rope). Players see it from the
side (the top floor) and from below, so it is judged in gstop, gthree and gyaw as much as gdrop, plus three hanging
views with no lawn and the rope drawn (out/b01s/A/MoonLantern/hang_views.py: hside, hthree, hbelow).

Today's rows (crossed slabs: a 2 x 2 tassel, 4 x 4 caps, a paper body of two crossed slab pairs and a glow band at
z 7) read as a cream box or layer cake with a thin yellow line; the 4 x 4 caps are specks and the tassel vanishes.
This one is a Japanese paper lantern (chochin): a round plain paper body truncated by dark lacquer rings at both ends,
two thin ribs, a lit band round its widest part, a collar where the rope meets it and a gold tassel hanging under it.

Form, 12 x 12 x 14.5 studs (today's box 12 x 12 x 14 plus the allowed 0.5), pivot bottom middle (the tassel's foot),
the same from the four axis yaws, bottom to top, z in studs. Every row is oct(A), a chamfered square on whole-stud
blocks (A half-width at the axes, corners cut at 45 degrees: A 6 = [6,6,5,4,3,2], A 5 = [5,5,4,3,2], A 4 =
[4,4,3,2]), so a row one size smaller is the bigger row moved in by exactly 1 stud on every side:
  tassel  z 0-3      gold 2 x 2, 3 long: a fringe (z 0-2), a dark trimDark wrap (z 2-2.5) and a head (z 2.5-3)
  neck    z 3-4      gold 1 x 1, centred: the cord between the tassel and the lantern, so the tassel hangs
  ring    z 4-5      roof, A 4 (8 across), flush with the paper's last row: the bottom lacquer ring and the lantern's
                     dark "ground row"; from below it frames the tassel
  body    z 5-13     paper (code contract: part "Body"), eight 1-stud rows, A 4, 5, 6, 6, [glow], 6, 5, 4: the profile
                     steps out and back in by 1 stud a row, a straight 4-row barrel (z 7-11) in the middle, ends flat
                     against the rings (a chochin, not an onion)
  ribs    z 6.5-7, 11-11.5   stone, half a stud: the two shoulder rows' halves next to the barrel, one under it and
                     one over it; the rest of the body is plain paper
  glow    z 8-9      glowNeon (code contract: part "Glow"), the one 1-stud band (1/14.5 of the height, under the
                     sixth), a barrel row, flush with the paper above and below it: nothing proud, no lip, no sliver
                     from below; one connected ring, smooth (Neon)
  ring    z 13-14    A 4: roof (dark) lower half under a trimDark (lit) upper half, the approved lantern's eave trick,
                     so the top is not the darkest value
  collar  z 14-14.5  trimDark 2 x 2, centred: where the 1 x 1 rope meets the lantern (rule 16: a collar at the
                     junction)
Value steps (Oklab L; deck capCalm 0.801): top ring trimDark 0.529 over roof 0.429, paper 0.960 (the lightest thing on
the body), ribs stone 0.816, the band (Neon), the bottom ring roof 0.429, the tassel gold 0.834 with a trimDark wrap.
Paper gets no lighter tone (rule 9): its form comes from the even steps, the two ribs and the dark rings at both ends.

Numbers: 844 triangles (budget 900), 6 tone meshes (cap 7): paper 448, roof 104, stone 112, trimDark 74, glowNeon 72,
gold 34; smooth top share 3% (the half-stud parts are the top ring's and collar's sides, the tassel's wrap and the
2 x 2's top round the 1 x 1 neck); one piece, nothing floats; no new colours. Rule 11 (anchor_check --biome=1): 94% of
the drop outline is an anchor colour (paper 43%, trimDark 28%, roof 20%, glowNeon 3%; gold 6% is not). check_groups:
MoonLantern stands in no group (ConfigB01 hangs it in `ceilingClusters`), GROUPS OK with the approved three. Cut rule:
nothing thin or open; the rope is the game's, not the model's.

Render rounds (out/b01s/A/MoonLantern/r1 .. r6 keep each round's views and sheets; var/ and fix1/var/ the variant
wrappers; preview.py is a flat no-Blender preview used to pick each round's variants):
  1  a 12-across sphere with 6-across caps, plain or with stone ribs: rounder than today, the ribs read as a
     chochin in the hanging side view; the narrow caps made the ends pointed (an onion, a bauble), the tassel a stub
  2  stepped caps (6 / 4 / 2 on top), a taller 10-row body, ribs near the ends: in gstop an onion over a peg (a
     spinning top); ribs near the ends read as shading, not ribs
  3  rings flush with 8-across paper ends (the truncated sphere): a chochin in gstop and hside. A fuller 8 (R 4.5)
     looked square from above; blossomC (pink) ribs read as candy stripes or an Easter egg at 1:1. Kept: R 4, stone
  4  tassels: a flared gold skirt under a 2 x 2 head, a toriiGold knot over a 3 x 3 skirt; a 4-across crown on top
  5  in gdrop the crown's three stepped front faces read as a smiling face on the lid
  6  the crown back to a 2 x 2 collar. The judged version (r6/): won the blind vote 3-0, all three would ship it
Fix round 1 (the judges' three faults; fix1/ keeps the judged module and the previews):
  - too many stripes, a ragged outline: round 6 had whole-stud circle rows R 4, 5, 6, 6.5, 6.5 ... (half-stud
    stagger between R 6 and R 6.5) and two whole stone rows. Now the oct(A) rows step by exactly 1 stud a row, no
    half-stud stagger, and the ribs are two half-stud lines: most of the body is plain paper
  - the tassel read as a 4 x 4 plug filling the bottom ring: now a 2 x 2, 3 long, on a 1 x 1 neck, with a wrap
  - the band stood 0.5 to 1 proud (13 across), a Saturn ring or hat brim from hthree: now flush (0 proud)
  Previewed and dropped: blossomC ribs (pink candy stripes); the band 0.5 proud all round (972 triangles, over the
  budget, and a gold ring round the top view); K 2 chamfer (squarer, a box from gyaw); ribs on the barrel's edges or
  framing the band (932 triangles, over the budget, and stripier); no ribs at all (clean but no lantern ribs).

Faults that remain: from the drop view the top ring (8 across, rose) is the biggest shape on top, so at a glance it can
read as a stepped jar with a lid until the band and the tassel say lantern; the even steps make shelves, so in gdrop
and gyaw the shoulders read as two lit tiers (the price of stepping 1 stud a row); the 45-degree chamfer steps make the
band and the ribs zigzag across the corners in hthree and hbelow; on the lawn (the judging views) the tassel stands
like a small gold post; there is no separate story detail on the pit side; at gfar165 1:1 it reads as a cream ball
with a rose lid and a yellow belt, the ribs gone; the band renders mustard here (Neon glows warm yellow in the game);
the top ring's sides are smooth (two half-stud rows of two keys); stone is a pink grey, not a warm paper shade (a
warmer rib key, say paperShade (232, 214, 196), L 0.886, would read more as paper).

Axes: voxkit/Blender, X right, Y back (+Y = the pit side), Z up; origin = middle of the footprint on the ground (the
tassel's foot). Rope contract: the model's top (z 14.5) is the 2 x 2 collar at x = y = 0, under the 1 x 1 rope.
"""
import numpy as np

INDEX = 1
NAME = 'MoonLantern'
BOUNDS = ((-7, 7), (-7, 7), (0, 15))
SETUP = dict(collide=[], shadow=True, budget=900, meshes=7)
COLOURS = {}                    # existing ConfigB01 keys only

PAPER, GLOW = 'paper', 'glowNeon'          # code contract: paper -> part "Body", glowNeon -> part "Glow"
RIB = 'stone'                              # the ribs: a shade down from paper (rule 9: paper gets no lighter tone)
CAP_DARK, CAP_LIT = 'roof', 'trimDark'
TASSEL = 'gold'

# Every row of the lantern is a chamfered square on whole-stud blocks, oct(A): A half-width at the axes, the corners
# cut at 45 degrees so that row j from the axis (block centre j + 0.5) is min(A, A + K - j) half-wide. With one K for
# all rows, oct(A - 1) is oct(A) moved in by exactly 1 stud on every row and every side: the profile steps evenly.
# K 1: A 6 = 12 across [6,6,5,4,3,2], A 5 = 10 [5,5,4,3,2], A 4 = 8 [4,4,3,2], A 1 = 2 x 2, A 0.5 = 1 x 1.
K = 1
# the paper body, 1-stud rows bottom to top: (z0, z1, A)
BODY = [(5, 6, 4), (6, 7, 5), (7, 8, 6), (8, 9, 6), (9, 10, 6), (10, 11, 6), (11, 12, 5), (12, 13, 4)]
GLOW_ROW = (8, 9)               # the one glowNeon band, 1 stud, flush with the paper rows above and below it
GLOW_PROUD = False              # True: the band 0.5 proud all round
RIBS = [(6.5, 7.0), (11.0, 11.5)]          # thin ribs (z ranges): half a stud, on the two shoulder rows
# rings, collar, neck and tassel: (z0, z1, A, key)
LAYERS = [
    (0.0, 2.0, 1, TASSEL),          # the tassel's fringe, 2 x 2
    (2.0, 2.5, 1, CAP_LIT),         # its wrap, a dark band round the 2 x 2
    (2.5, 3.0, 1, TASSEL),          # its head, 2 x 2: fringe, wrap and head are 3 long
    (3.0, 4.0, 0.5, TASSEL),        # its neck, 1 x 1, under the bottom ring
    (4.0, 5.0, 4, CAP_DARK),        # the bottom ring, flush with the paper's last row: the dark "ground row"
    (13.0, 13.5, 4, CAP_DARK),      # the top ring's dark lower half
    (13.5, 14.0, 4, CAP_LIT),       # the top ring's lit upper half
    (14.0, 14.5, 1, CAP_LIT),       # the collar, 2 x 2, where the 1 x 1 rope meets the lantern
]


def _oct(g, A):
    if A < 1:                                       # a 1 x 1 on the axis
        return (np.abs(g.X) < A) & (np.abs(g.Y) < A)
    bx, by = np.abs(np.floor(g.X) + 0.5), np.abs(np.floor(g.Y) + 0.5)
    return (bx < A) & (by < A) & (bx + by < A + K + 1)


def _zb(g, z0, z1):
    return (g.Z > z0) & (g.Z < z1)


def _grow(m):
    """the mask grown by one half-stud cell in x and y (8 neighbours): a half-stud lip round it"""
    out = m.copy()
    for dx in (-1, 0, 1):
        for dy in (-1, 0, 1):
            out |= np.roll(np.roll(m, dx, 0), dy, 1)
    return out


def build(g):
    for z0, z1, A in BODY:
        row = _oct(g, A) & _zb(g, z0, z1)
        if (z0, z1) == tuple(GLOW_ROW):
            g.paint(_grow(row) if GLOW_PROUD else row, GLOW, stud=False)
            continue
        g.paint(row, PAPER)
        for r0, r1 in RIBS:
            g.paint(row & _zb(g, r0, r1), RIB)
    for z0, z1, A, key in LAYERS:
        g.paint(_oct(g, A) & _zb(g, z0, z1), key)
