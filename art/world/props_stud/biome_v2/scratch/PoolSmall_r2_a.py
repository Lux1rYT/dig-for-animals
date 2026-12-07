"""PoolSmall, Sudsy Springs (biome 5): design round 2, direction A (the consensus fix), a candidate for the kit prop.

Two designers. The first set the direction in render round 1 (one true-circle tub, the water sunk a stud, suds as
round domes instead of slabs, a pop paw instead of the lilac dots) and stopped on a usage limit; a second designer
finished it in render rounds 2-7: every cell brought inside r 8, the suds re-laid and re-toned, the raised paw pad
replaced by a flush round ledge, the paw given four toes, and this docstring.

Axes: voxkit/Blender, X right, Y back, Z up; the pit side (the camera) is +Y, so in the drop view +X shows on the
left. Origin: middle of the footprint on the ground (z 0). Grid box 16 x 16 x 6.5; the prop is 15 x 15 x 6.5 and
every cell lies inside the radius-8 circle (largest cell-corner radius 7.91), so the square's corners stay empty for
the group neighbours (stools near (14, 2) and (10, -9), a towel near (-12, 3)).

Form (z in studs):
  tub     one true circle on the half-stud lattice (r 7.7 by cell centre, 15 across on the axes), symmetric in all 8
          octants, 3.5 tall: a 1-stud ledgeShade base band z 0-1, flush with the wall and unbroken all round (the
          dark anchor along the whole bottom edge of the drop view); a studded softWhite wall z 1-3; a cap top course
          z 3-3.5, studded on its whole-stud blocks, the circle's half-stud fringe smooth (the lit top tone, see FOR
          REVIEW). The opening is a concentric true circle r 5.7, so the rim is 2 studs wide all round.
  water   solid poolDeep, smooth, surface at z 2.5: one stud under the rim top, so the tub reads as a vessel, not a
          lid. The inner wall carries a 0.5 ledgeShade waterline course (z 2.5-3) under the cap lip, all round. The
          one bright accent is off centre at the front left (+X, +Y): two short diagonal glint streaks in `water`,
          flush. No centred disc or ring. Open teal water toward the camera is about 6 x 5 studs.
  suds    five overlapping domes, each a true ball cut in half-stud courses on a straight skirt, clustered at the
          back and clipped to the outer circle: A r 3 straddling the back rim left of centre (the tallest, peak 6.5);
          B r 2.25 on its right (peak 5.75); C and D r 2.25 sunk 0.75 into the left and right rim (peak 5, so every
          course steps in and they read as domes, not pucks); E a flat foam raft r 2.25 on the water in front of
          the pile (peak 3.75). Two tones: cap bodies; foamShade on each dome's skirt over the water, on the course
          that rests on the rim or the water, and on every cell where two domes touch (the seams keep the bubbles
          apart under the flat light, and keep the foam off the rim's white).
  story   a pop paw print, 4.5 x 5 studs, the one saturated colour: four 1 x 1 toes in an arc (the inner two on
          top, the outer two a stud lower) with half-stud gaps, over a 3.5 x 2 pad with clipped corners; toes away
          from the camera, studded. It lies flush in a round ledge where the rim swells into the water at the front
          right (-X, +Y): a true circle r 3.1 centred at (-3.25, 3.0), smooth cap top, the waterline course round its
          water edge, no square tile and nothing past the outer circle.

Value steps: light cap (rim top, suds, ledge) and softWhite (wall); mid poolDeep (water) and foamShade (suds shade);
dark ledgeShade (base band, waterline); accent pop. 1550 triangles (budget 2000); 7 tone meshes (softWhite,
ledgeShade, cap, poolDeep, water, foamShade, pop: cap 7; glowNeon and poolWater are not used); check_prop smooth top
share 10%. Rule 19: above z 1.6 the slices are the solid tub disc, then (z 2.5-3.5) the rim round the 1-stud water
recess (a recess, not a hole), then the dome slices (balls).

FOR REVIEW:
  - Rules 6 and 9: the rim's top course is cap, the foam key, over the softWhite wall. check_prop counts cap as foam
    and leaves it out of the smooth share; measured alone, the rim top showing in the drop view is 28 stud^2
    studded and 17 smooth (the true circle's half-stud fringe). With a softWhite top course check_prop fails
    (about 33% smooth with the ledge left in cap, 48% with the ledge in softWhite too). Cap is lighter than
    softWhite, a lighter tone rule 9 does not give softWhite, and in Studio the cap top may pass the 1.45 top
    brightness that foam is excepted from.
  - The waterline is a vertical course on the inner wall: a flat ring on the water would be smooth ledgeShade top
    area and fail rule 6. The pile covers the back inner wall, so in the drop view it shows only as a short dark
    stepped line at the back right, much weaker than the current kit's flat ring.
  - Footprint 15 across (the rows box is 16): the radius-8 rule keeps every cell corner inside r 8.
Tried and dropped: a half-stud toe-kick under the wall (the dark band vanished under the overhang from the drop
camera); the water 1.5 under the rim (no visible gain, the pile hides the back wall); the paw ledge raised half a
stud as a foam pad with a foamShade side (read as a soap dish / tile); three toes on an r 2.6 ledge (read as a paw,
four toes read as the icon at 100 studs); a 1.5-stud rim (more water but a spotty stud ring); small r 1.25-1.75
bubbles on the rim and the water at their full height (read as boxes and pucks); a narrower pile leaving the back
right open to show the waterline (the pile read thin and the line stayed small).
"""
import numpy as np

NAME = 'PoolSmall'
BOUNDS = ((-8, 8), (-8, 8), (0, 6.5))
SETUP = dict(collide=[], shadow=True, budget=2000, meshes=7)
COLOURS = {'poolDeep': (130, 205, 190, 'water')}   # hue 168, poolWater 156: a 12-degree tone step (rule 8)

R_OUT = 7.7            # outer wall: a true circle on the half-stud lattice whose cells all lie inside r 8 (15 across)
R_IN = 5.7             # inner wall = the water's edge: the rim 2 studs wide all round
BASE = 1.0             # top of the dark base band
WATER = 2.5            # water surface: 1 stud under the rim top
RIM_TOP = 3.5
LINE = 0.5             # height of the dark waterline course on the inner wall, from the water up
RIM_KEY = 'cap'        # the rim's top course: the lit top tone over the softWhite wall
KICK = 0.0             # the base band stands this far inside the wall (0: flush)

# the suds: (centre x, centre y, radius, equator height), painted in this order (first wins where they overlap)
DOMES = [(2.0, -6.0, 3.0, RIM_TOP),        # A, the big dome straddling the back rim, left of centre: peak 6.5
         (-2.5, -5.75, 2.25, RIM_TOP),     # B, the middle dome on its right: peak 5.75
         (5.5, -3.0, 2.25, RIM_TOP - 0.75),     # C, a low one sunk in the left rim, in front of A: peak 5.0
         (-5.25, -2.75, 2.25, RIM_TOP - 0.75),  # D, a low one sunk in the right rim: peak 5.0
         (0.75, -2.5, 2.25, WATER - 1.0)]  # E, a flat foam raft on the water in front of the pile: peak 3.75
SHADE_UP = 0.0         # every dome: foamShade below this height above its equator (the skirt over the water)
LEDGE = (-3.25, 3.0, 3.1)   # the paw ledge: centre x, y, radius; a round swell of the rim into the water, front right
LEDGE_TOP = RIM_TOP    # its top (RIM_TOP: flush with the rim top; higher: a raised foam pad)
GLINT = 'water'
GLINTS = [(3.0, 5.0, 1.5, 2.0), (2.5, 4.5, 2.0, 2.5), (1.5, 2.5, 3.0, 3.5), (1.0, 2.0, 3.5, 4.0)]   # x0, x1, y0, y1

PAW = ['..XX.XX..',
       '..XX.XX..',
       '.........',
       'XX.....XX',
       'XX.....XX',
       '.........',
       '..XXXXX..',
       '.XXXXXXX.',
       '.XXXXXXX.',
       '..XXXXX..']    # half-stud cells, row 0 toward -Y (away from the camera): four 1 x 1 toes in an arc over a
                       # 3.5 x 2 pad with clipped corners, half-stud gaps; 4.5 x 5 studs
PAW_KEY = 'pop'


def disc(g, cx, cy, r):
    return (g.X - cx) ** 2 + (g.Y - cy) ** 2 < r * r


def zr(g, z0, z1):
    return (g.Z > z0) & (g.Z < z1)


def grow(m):
    """the mask grown by one cell in the six face directions"""
    out = m.copy()
    out[1:] |= m[:-1]; out[:-1] |= m[1:]
    out[:, 1:] |= m[:, :-1]; out[:, :-1] |= m[:, 1:]
    out[:, :, 1:] |= m[:, :, :-1]; out[:, :, :-1] |= m[:, :, 1:]
    return out


def grow_xy(m):
    out = m.copy()
    out[1:] |= m[:-1]; out[:-1] |= m[1:]
    out[:, 1:] |= m[:, :-1]; out[:, :-1] |= m[:, 1:]
    return out


def dome_cells(g, cx, cy, r, eq):
    """a half ball on a straight skirt: no undercut, every slice a disc"""
    d2 = (g.X - cx) ** 2 + (g.Y - cy) ** 2
    dz = g.Z - eq
    return ((d2 + dz * dz < r * r) & (dz >= 0)) | ((d2 < r * r) & (dz < 0))


def build(g, flags=None):
    f = dict(rimtop=RIM_KEY, kick=KICK, line=LINE, water=WATER, ledge_top=LEDGE_TOP, domes=DOMES, shade_up=SHADE_UP,
             ledge=LEDGE, paw=PAW, r_in=R_IN)
    f.update(flags or {})
    W = f['water']
    foot = disc(g, 0, 0, R_OUT)
    ledge = disc(g, *f['ledge']) & foot
    pool = disc(g, 0, 0, f['r_in']) & ~ledge
    rim = foot & ~pool

    # ---- the tub: dark base band, white wall, water sunk 1 stud under the rim top
    g.paint(disc(g, 0, 0, R_OUT - f['kick']) & zr(g, 0, BASE), 'ledgeShade')
    g.paint(rim & zr(g, BASE, RIM_TOP), 'softWhite')
    g.paint(rim & zr(g, RIM_TOP - 0.5, RIM_TOP), f['rimtop'])
    g.paint(ledge & zr(g, RIM_TOP - 0.5, RIM_TOP), f['rimtop'], stud=False)   # the paw's ledge: a smooth pad
    g.paint(pool & zr(g, BASE, W), 'poolDeep', stud=False)
    inner = rim & grow_xy(pool)                                  # the rim cells that face the water
    g.paint(inner & zr(g, W, W + f['line']), 'ledgeShade')        # waterline course on the inner wall
    if f['ledge_top'] > RIM_TOP:                                 # a raised pad: foamShade foot, cap top course
        g.paint(ledge & zr(g, RIM_TOP, f['ledge_top'] - 0.5), 'foamShade', stud=False)
        g.paint(ledge & zr(g, f['ledge_top'] - 0.5, f['ledge_top']), 'cap', stud=False)

    # ---- glints, flush in the water
    for x0, x1, y0, y1 in GLINTS:
        m = (g.X > x0) & (g.X < x1) & (g.Y > y0) & (g.Y < y1) & pool & zr(g, W - 0.5, W)
        g.paint(m, GLINT, stud=False)
    tub = g.key > 0

    # ---- suds: domes, two tones (cap tops, a foamShade foot course and seams where domes meet)
    foam = np.zeros(g.X.shape, bool)
    for cx, cy, r, eq in f['domes']:
        eq = eq if eq >= RIM_TOP else W + (eq - WATER)
        m = dome_cells(g, cx, cy, r, eq) & foot & (g.key == 0)
        shade = g.Z - eq < f['shade_up']
        g.paint(m & ~shade, 'cap', stud=False)
        g.paint(m & shade, 'foamShade', stud=False)
        if foam.any():
            g.paint(m & grow(foam), 'foamShade', stud=False)
            g.paint(foam & grow(m), 'foamShade', stud=False)
        foam |= m
    under = np.zeros_like(tub)
    under[:, :, 1:] = tub[:, :, :-1]
    g.paint(foam & under, 'foamShade', stud=False)          # the course that touches the rim or the water

    # ---- the paw print, flush in the ledge's top course, toes away from the camera
    cx, cy, r = f['ledge']
    paw = f['paw']
    px0 = cx - len(paw[0]) * 0.25 + 0.25
    py0 = cy - len(paw) * 0.25 + 0.25
    top = zr(g, f['ledge_top'] - 0.5, f['ledge_top'])
    for j, row in enumerate(paw):
        for i, ch in enumerate(row):
            if ch == 'X':
                cell = (np.abs(g.X - (px0 + 0.5 * i)) < 0.2) & (np.abs(g.Y - (py0 + 0.5 * j)) < 0.2) & top
                g.paint(cell, PAW_KEY, stud=True)
    return dict(rim=rim & ~ledge, ledge=f['ledge'])


def report(g, info):
    sym = {'softWhite': 'W', 'ledgeShade': 'g', 'poolDeep': '~', 'poolWater': '=', 'water': '-', 'cap': 'o',
           'foamShade': ':', 'pop': '#', 'popShade': '%', 'glowNeon': '*', 'teal': 'G'}
    occ = g.key > 0
    nz = g.n[2]
    top = np.where(occ.any(2), nz - 1 - np.argmax(occ[:, :, ::-1], 2), -1)
    print('top view (screen as the drop camera sees it: +X left, -Y up); key then height')
    for j in range(g.n[1]):
        a, b = '', ''
        for i in range(g.n[0] - 1, -1, -1):
            t = top[i, j]
            if t < 0:
                a += ' '; b += ' '
            else:
                a += sym.get(g.names[g.key[i, j, t] - 1], '?')
                b += '0123456789ABCDEF'[t + 1]
        print(a, ' ', b)
    rr = np.sqrt(g.X ** 2 + g.Y ** 2)
    corner = np.sqrt((np.abs(g.X) + 0.25) ** 2 + (np.abs(g.Y) + 0.25) ** 2)
    print('max cell-centre radius', round(float(rr[occ].max()), 3),
          ' max cell-corner radius', round(float(corner[occ].max()), 3),
          ' cells with centre radius + 0.25 beyond 8:', int(((rr + 0.25) > 8.0 + 1e-9)[occ].sum()),
          ' cells with a corner beyond 8:', int((corner > 8.0 + 1e-9)[occ].sum()))
    q, _ = g.quads()
    area = {True: 0.0, False: 0.0}
    for corners, normal, uv, studded in q['cap']:
        if normal[2] > 0.5 and abs(corners[0][2] - RIM_TOP) < 1e-6:
            c = corners[:, :2].mean(0)
            if not disc(g, *info['ledge'])[int((c[0] - g.lo[0]) / 0.5), int((c[1] - g.lo[1]) / 0.5), 0]:
                area[studded] += float(np.linalg.norm(np.cross(corners[1] - corners[0], corners[3] - corners[0])))
    print(f"rim top showing (cap, ledge left out): studded {area[True]} stud^2, smooth {area[False]} stud^2")


if __name__ == '__main__':
    import os
    import sys
    sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
    from voxkit import Grid
    g = Grid(*BOUNDS)
    report(g, build(g))
