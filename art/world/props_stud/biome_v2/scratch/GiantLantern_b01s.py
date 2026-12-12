"""GiantLantern (biome 1, Blossom Valley), set batch A (out/b01s/A/TASK_A.md), 2026-12-07; fix round 2
2026-12-08 (below). Scratch candidate for props_b01/GiantLantern.py. The landing's 36-stud stone lantern beside the arrival pavilion (ConfigB01 `giantLantern`:
angle 330, ring 112, yaw 180, its own kit model). Replaces today's rows (a 14 x 14 stoneDark base, a 10 x 10 base, a
6 x 6 x 14 stone post, a 14 x 14 tray, a 10 x 10 x 10 glowNeon cube and a flat 18 x 18 x 4 roof slab with an 8 x 8 cap),
which read as a table lamp on a column: a flat plum lid on a glowing cube on a plain pale post.

The idea: the approved StoneLantern's big brother. The same stack and the same keys (dark ground row, stone base, dark
neck, pale tray, a lit window in a stone frame, lintel, a stepped rose roof over a dark plum band with lifted lit
corners, a cream finial), drawn again on the whole-stud grid at 36 studs with more steps where the size allows: two
clean base tiers on an unbroken dark ground row, a long octagonal post, a capital, a two-row tray, 2 x 2 studded corner pillars, a band
whose bottom line steps up twice to each corner, upturned eave corners, a concave three-step crown and an onion jewel.
Not a scaled copy (a scaled StoneLantern was off the grid).

Form, 18 x 18 x 36 studs (x -9..9, y -9..9, z 0..36: the rows' box exactly), bottom to top, z in studs; four-fold
symmetric (the same from every side: the lantern is lit on all four):
  ground  z 0-1    rock, 14 x 14: the dark ground row, 1 stud out from the base all round (it replaces the shadow).
  base    z 1-2    stone, 12 x 12.
  plinth  z 2-3    stone, 8 x 8: the step from the base to the post.
  neck    z 3-12   rock, 6 x 6 less its 1 x 1 corners (an octagonal post), 9 tall: the dark waist.
  capital z 12-13  rock, 10 x 10: the post's head under the tray (hidden in gdrop; the tray's dark underside in gstop).
  tray    z 13-15  14 x 14, stone (z 13-14) under stoneLight (z 14-15): the lit tray. Its top is a 1-stud rim round the
                   pillars and a 2-stud pale sill in front of each window (the pale "U" round the window in gdrop).
  light   z 15-24  glowNeon, smooth, 10 x 10 less the four 1 x 1 corner columns the pillars take: ONE connected body (the
                   import names it "Light"), centre (0, 0, 19.5), faces at 5 studs, lit on all four sides. Biome01 puts
                   the point light 6 studs from its centre: 1 stud in front of whichever face, inside the pillars' line.
  pillars z 15-24  stone, 2 x 2 at the corners (4 < |x|, |y| < 6), studded, 1 stud proud of the light: each face is a lit
                   window 8 wide and 9 tall, recessed 1, in a frame 12 wide (the light box inside the roof line, the cut
                   rule's lantern exception).
  lintel  z 24-25  stone, 12 x 12: the top of the frame.
  band    z 25-27  roof (plum), 18 x 18: the eave's dark underside. Its bottom row is cut where |x| and |y| > 5, its top
                   row where both > 7, so the eave's bottom line runs at z 25 over the middle 10 studs of a side and steps
                   up to 26 and 27 over the last 4 studs to each corner (two 1-stud steps: a stepped curve).
  eave    z 27-28  trimDark, 18 x 18: the lit eave.
  upturn  z 28-29  trimDark, an L at each corner (|x| > 5 and |y| > 7, or the other way round): the eave's edge rises 1
                   stud over its last 4 studs to each corner. With the band's lift below, each corner is 2 studs thick
                   and lifted 2 studs: the warabite (upturned corners) at this size. A 1-stud channel keeps it apart
                   from the crown.
  crown   z 28-31  trimDark steps 12 x 12, 8 x 8, 6 x 6 (insets 3, 2, 1): concave, a broad flat brim and a steeper top.
  collar  z 31-32  stone, 4 x 4: the jewel's seat (a pale step under the cream jewel).
  jewel   z 32-36  stoneLight, half-stud circles of radius 2.0 / 2.6 / 2.0 / 1.2 (4, 5, 4, 2 wide): the hoju, an onion
                   with a point; it stands 5 studs over the crown so it clears the roof's back edge in the drop sil.
Story on +Y (the pit side): the lit window, 8 x 9, framed by the pillars over the pale sill (all four faces are lit, so
the pit always sees one). No other pit-side detail since fix round 2.
Silhouette front to back (widths): roof 18, frame 12 round a light 10, tray 14, post 6, base 12 on a ground row 14:
wide, narrow, wide, narrow, wide, the stone-lantern rhythm of the approved lantern.

Value steps under the flat light (Oklab L; deck capCalm 0.801): roof top trimDark 0.529 with the cream jewel 0.903 on
it, the band roof 0.429 under the lit eave (the darkest value, an underside, never the top), the glow (Neon), the
pillars and lintel stone 0.816, the tray's lit top stoneLight 0.903 over its stone row, the post rock 0.551, the base
stone 0.816 and the rock ground row 0.551: light and dark alternate down the lantern (lit roof, dark band, glow, pale
tray, dark post, pale base, dark foot).

Why these numbers (measured in the drop view, 37.6 degrees down, tan 0.77):
  - The post is 9 tall so it reads as a post, not a slot. The tray's front bottom edge (y 7, z 13) hides the post's
    face (y 3) down to z 9.9, so 6.9 of its 9 studs show, taller than its 6-stud width. With the approved lantern's
    proportion (a 6-stud neck on a 4-stud base, r1) only 3.9 showed and the dark notch under the tray read as a slot
    or a cup: the "dark slot that reads as a drawer" the judges found.
  - The glow: the band's front bottom edge (y 9, z 25) stands 4 studs in front of the window face, so it hides 3.1
    studs: 6.9 of the window's 9 studs show in gdrop (all 9 in gstop). Every stud the band comes down costs a stud of
    glow; the light was 10 tall until the post took 3 studs (r3).
  - Studs: every band is a whole stud of one key, so every side carries studs; the only smooth tops are the jewel's
    half-stud rings and the tray cells the pillars break (2% of the top area).
  - The rows' box is kept exactly (18 x 18 x 36): the roof and the ground row set it. Nothing else stands near the
    lantern (ConfigB01 places it outside the groups), so its fit is the box check only.

Design round (5 render rounds; variants, wrappers and sheets in out/b01s/A/GiantLantern/var and r1..r5; the
variants load this module and change its OPT):
  1  (r1a-c) the stack at the approved proportion (neck 6, light 10, a 10 x 10 plinth, roof 18 / 14 / 10 / 6): it read
     as a stone lantern at once. Faults: the neck showed as a dark cup under the tray in gdrop; a single 6 x 3 step
     read as a tongue; an offering ledge on the tray front read as a shelf or a drawer; 2 x 2 tips kicked up on the
     eave corners read as horns in gthree but as ears in gdrop.
  2  (r2a-c) the roof: 2 x 2 hip ridges at every step's corner (a crown of tabs, busy in gthree) against L upturns on
     the eave (the cleanest upturned corners). Kept: L upturns.
  3  (r3a-c) a 1-stud base and a 9-stud post (the post reads as a post in gdrop), the light 9 tall; a two-tread stair
     against the single step (the stair reads as steps in gdrop and gthree); octagonal against square post (kept
     octagonal: a rounder post in gthree and gstop).
  4  (r4a) tips kicked one more stud above the upturns (strong horns in gstop, battlement ears in gdrop) and a single
     bulb jewel (a drum). Both dropped.
  5  concave crown 12 / 8 / 6 against even 14 / 10 / 6: the upturned corners stand apart from the crown and the eave
     reads as a broad brim. Kept. A 2-tall top step (r5b) read as a box on the roof.

Blind vote A1 (out/b01s/A/judge): new over today's 3-0 (8-4, 7-4, 8-4), ship 3/3. Fix round 1 (a mid-stone square
post, 2-tall corner tips on a solid plate, two clean tiers; out/b01s/A/GiantLantern/var/fix1_module.py.txt, renders in
fix1/) lost the fix check 1-2 to the voted version (out/b01s/A/judge2): the voted dark post is what separates the window
from the base, and the voted 1-stud corner tips read sharper. Fix round 2 (this version, 1 render round, f3) starts from
the voted module (var/round1_shipped_snapshot.py.txt) and removes only the one-sided pit-side stair (two stone treads,
x -4..4 y 7..9 z 0-1 and x -3..3 y 6..8 z 1-2), named by 3 of 3 judges in round 1 and 2 of 3 in the fix check as a loose
tab or a small door with stairs. With it go the 1-stud notches it left at the base, and the rock ground row now runs
unbroken all round, so the base is two clean tiers (12 and 8 on the 14 ground row), the same on all four sides.
Everything else is the voted version: the dark rock post, the roof, its 1-stud L corners and the finial.

Rules: rule 2 pivot bottom middle, box 18 x 18 x 36 (the rows' box); rule 5 parts 1 stud or more (the jewel's rings
are half-stud trims of a round form, rule 7); rule 6 smooth top share 2%; rule 9 pale keys get no lighter tone, shades
go down, a rock ground row; rule 10 six tone meshes (cap 7: rock, stone, stoneLight, glowNeon, roof, trimDark), Neon on
the light only; rule 11 ANCHOR OK 68.9% of the drop outline (trimDark 38.0%, rock 26.4%, roof 4.4%); rule 17 the lit
window faces the pit (+Y); rule 19 nothing thin or see-through above z 1.6 except the light box inside the
roof line (the window recess is 1 stud). 648 triangles (budget 1,500). One piece, nothing floats.

Faults that remain: the pit side has no story detail beyond the lit window (the stair is gone, see fix round 2); in
gdrop the post's cut corners give its foot a stepped outline on the pale base top (the player judge read the old stair
plus this foot as a small door with stairs; the stair is gone, the cut corners are kept as voted); the base and plinth
are both stone, a pale field round the foot of the post inside the dark ground row; the two back upturned corners stand on the roof's top edge in gdrop as two
2-stud ears (pagoda corners to my eye, battlements to a strict judge); the jewel is a stack of half-stud rings with
smooth sides, a stepped bell close up and a cream knob at range; the window is a plain glow panel 8 x 9 per face with
no lattice; the band's lifted corners read in gstop and gthree, in gdrop only as notches at the two front corners; the
post carries the kit's side studs, a brick column close up; the roof top (trimDark 0.53) is still darker than the lawn.

Axes: voxkit/Blender, X right, Y back (+Y = the pit side, where the camera is), Z up; origin = middle of the footprint
on the ground.
"""
import numpy as np

INDEX = 1
NAME = 'GiantLantern'
BOUNDS = ((-10, 10), (-10, 10), (0, 37))
SETUP = dict(collide=[], shadow=True, budget=1500, meshes=7)
COLOURS = {}                    # existing ConfigB01 keys only

OPT = dict(
    ground=(0, 1, 7, 'rock'),             # z0, z1, half-width, key
    base=(1, 2, 6, 'stone'),
    plinth=(2, 3, 4, 'stone'),
    neck=(3, 12, 3, 'rock'), neck_cut=1.0,
    capital=(12, 13, 5, 'rock'),
    tray=((13, 14, 7, 'stone'), (14, 15, 7, 'stoneLight')),
    light=(15, 24, 5), pillar=(4, 6, 'stone'),
    lintel=((24, 25, 6, 'stone'),),
    band=(25, 27, 9, 'roof'), lift=((25, 26, 5), (26, 27, 7)),     # (z0, z1, corner start): cut where |x|,|y| > start
    eave=(27, 28, 9, 'trimDark'),
    upturn=(28, 29, 5, 7, 'trimDark'),    # z0, z1, along, across: the eave edge rises over its last 4 studs to each corner
    steps=((28, 29, 6, 'trimDark'), (29, 30, 4, 'trimDark'), (30, 31, 3, 'trimDark')),
    collar=(31, 32, 2, 'stone'),
    jewel=((32, 33, 2.0), (33, 34, 2.6), (34, 35, 2.0), (35, 36, 1.2)),   # z0, z1, radius (half-stud circles)
    jewel_key='stoneLight',
    boxes=(),                             # pit-side boxes (x0, x1, y0, y1, z0, z1, key): none since fix round 2
)


def build(g):
    X, Y, Z = g.X, g.Y, g.Z
    ax, ay = np.abs(X), np.abs(Y)
    o = OPT

    def zb(z0, z1):
        return (Z > z0) & (Z < z1)

    def sq(h, cut=0.0):
        m = (ax < h) & (ay < h)
        if cut:
            m &= ~((ax > h - cut) & (ay > h - cut))
        return m

    def slab(z0, z1, h, key, cut=0.0, stud=True):
        g.paint(sq(h, cut) & zb(z0, z1), key, stud=stud)

    slab(*o['ground'])
    slab(*o['base'])
    if o['plinth']:
        slab(*o['plinth'])
    z0, z1, h, key = o['neck']
    slab(z0, z1, h, key, cut=o['neck_cut'])
    if o['capital']:
        slab(*o['capital'])
    for t in o['tray']:
        slab(*t)
    # the window: one glowNeon body, four stone corner pillars, the lintel
    z0, z1, h = o['light']
    p0, p1, pkey = o['pillar']
    g.paint(sq(h) & zb(z0, z1), 'glowNeon', stud=False)
    pillars = (ax > p0) & (ay > p0) & sq(p1)
    g.paint(pillars & zb(z0, z1), pkey)
    for t in o['lintel']:
        slab(*t)
    # the roof: the dark band with its corners lifted in steps, the lit eave, the steps, the finial
    z0, z1, h, key = o['band']
    roof = sq(h) & zb(z0, z1)
    for c0, c1, start in o['lift']:
        roof &= ~(zb(c0, c1) & (ax > start) & (ay > start))
    g.paint(roof, key)
    slab(*o['eave'])
    if o['upturn']:
        z0, z1, along, across, key = o['upturn']
        g.paint(((ax > along) & (ay > across) | (ax > across) & (ay > along)) & sq(o['eave'][2]) & zb(z0, z1), key)
    for t in o['steps']:
        slab(*t)
    if o['collar']:
        slab(*o['collar'])
    for z0, z1, r in o['jewel']:
        g.paint((X ** 2 + Y ** 2 < r ** 2) & zb(z0, z1), o['jewel_key'])
    for x0, x1, y0, y1, z0, z1, key in o['boxes']:
        g.box(x0, x1, y0, y1, z0, z1, key)
