"""TowelStack (Sudsy Springs, biome 5): fix pass "rolls" (scratch). Pit side = +Y (voxkit/Blender axes, X right,
Y back, Z up; origin = middle of the footprint on the ground). Rows box 8 x 12 x 11; this is 8 x 13 x 11 (the flap
takes the 0.5-stud tolerance on both Y sides, as before).

The fault: in the drop view the stack read as a violet cushion on one pale block. The two floor rolls merged into
one slab, the round ends faced +-X so no spiral was ever seen, and the softWhite tail stood up like a post.

Kept: three d6 rolls along X (the rows' layout), the floor pair at y -3.5 (wall, softWhite) and 2.5 (pit side,
paleLilac), the violet roll in their groove sunk 1 stud (z 5-11), the half-stud D6 rows, the shared tone keys.

Changed:
  Rolls end round. The last stud of every roll is the next layer in (every half-width a stud less, the bottom and top
  stud rows gone), so each roll is a pill from above and its ends step down from the front. On the floor rolls the
  second-last stud also loses its crown and bottom half-rows, a second softer step. The violet roll is 6 long, not 8,
  so the wall roll's ends show behind it and the floor pair's ends stand apart: from above the three rolls are three
  pills with dark gaps between their ends instead of one slab.
  Spiral ends. Each end face carries a dark C, 1 stud wide and sunk half a stud, curling round a light 1-stud centre
  and open to +Y; the step round the end stud is the outer turn. lilacShade in the pale rolls, popShade in the violet
  one. The end studs keep the light body tone above their underside so the C reads. Seen in the 3/4 views (yaw 145
  shows the +X ends); from the drop view the ends are edge-on.
  The tail is now a flap. The violet roll's loose end comes out from under it (popShade where it is tucked, the
  crease line), lies 1 stud thick over the lilac roll's crown and shoulder and hangs a stud down its pit face: 3 wide
  (x 0-3), popLit/pop on top, a 2-stud softWhite hem band, a 1-stud popShade edge at the end, so the band is framed
  in violet and does not melt into the paleLilac face. The old 2-wide white strip down the violet face is gone.
  The crease between violet roll and lilac roll is the violet roll's popShade belly (1 stud, z 6.5-7.5 on its face).

Story (+Y): (1) the flap with its 2-stud hem band; (2) the spiral ends (3/4 views). No hem ring (it read as a seam),
no loose bits (optional per the brief).

Tones (6 meshes: pop 3 / paleLilac 2 / softWhite 1, as the brief):
  violet roll  popShade belly (z under 2.5 above its bottom; 1.5 on the end studs), pop face, popLit shoulder, crown
  lilac roll   lilacShade underside and ground row (z under 2.5; end studs 1.5), paleLilac above
  wall roll    lilacShade underside and ground row, softWhite above
  flap         popShade tucked root and end edge, popLit/pop on the crown, softWhite hem band
popLit, popShade and lilacShade carry the exact RGB of BathStoolViolet / BathStool (one palette per kit).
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

ROW = 0.5
D6 = [1, 2, 2, 3, 3, 3, 3, 3, 3, 2, 2, 1]       # whole-stud half-widths per half-stud row, bottom to top
B_Y, F_Y, T_Y = -3.5, 2.5, -0.5                 # roll axes: wall, front (pit side), top
T_Z = 5.0                                       # sunk 1 stud into the floor rolls' groove
B_X, F_X, T_X = (-4.0, 4.0), (-4.0, 4.0), (-3.0, 3.0)
FLAP_X = (0.0, 3.0)                             # 3 wide, off centre toward +X
FLAP_Z0 = 2.5                                   # the flap's lower edge: a stud above the lilac roll's ground row


def roll(g, cy, z0, x0, x1, tones, dark, end_tones, soft=True):
    """one roll along X on the D6 rows. The end stud at each end is the next layer in (every half-width a stud
    less, so the roll is round from the front and from above). Its end face carries the spiral: a dark C, 1 stud
    wide, sunk half a stud, curling round a light 1-stud centre and open to +Y; the step round the end stud is the
    outer turn."""
    hws = np.array(D6)
    n = len(hws)
    dz = g.Z - z0
    row = np.floor(dz / ROW + 1e-9).astype(int)
    rr = np.clip(row, 0, n - 1)
    u = g.Y - cy
    a = np.floor(np.abs(u) + 1e-9) + 0.5
    end = (g.X < x0 + 1) | (g.X > x1 - 1)
    near_end = ((g.X < x0 + 2) | (g.X > x1 - 2)) & ~end & soft
    lo_row = np.where(end, 2, np.where(near_end, 1, 0))
    hi_row = np.where(end, n - 3, np.where(near_end, n - 2, n - 1))
    m = (row >= lo_row) & (row <= hi_row) & (a < hws[rr] - end) & (g.X > x0) & (g.X < x1)
    names = np.where(end, end_tones(dz), tones(dz)).astype(object)
    cee = (((u > -1) & (u < 0) & (dz > 1.5) & (dz < 4.5)) |
           ((u > 0) & (u < 1) & (((dz > 1.5) & (dz < 2.5)) | ((dz > 3.5) & (dz < 4.5)))))
    skin = (g.X < x0 + 0.5) | (g.X > x1 - 0.5)
    names[m & cee & end & ~skin] = dark
    g.paint(m, names[m].astype(str))
    g.clear(m & cee & skin)
    return m & ~(cee & skin)


def tones_floor(body, ground=2.5):
    """lilacShade underside and ground row, the body above (the end studs: underside only, so the spiral reads)"""
    return lambda z: np.where(z < ground, 'lilacShade', body)


def tones_top(belly=2.5):
    """popShade belly, pop face, popLit shoulder and crown"""
    return lambda z: np.where(z < belly, 'popShade', np.where(z < 4.5, 'pop', 'popLit'))


def build(g):
    X, Y, Z = g.X, g.Y, g.Z
    bm = roll(g, B_Y, 0.0, *B_X, tones_floor('softWhite'), 'lilacShade', tones_floor('softWhite', 1.5))
    fm = roll(g, F_Y, 0.0, *F_X, tones_floor('paleLilac'), 'lilacShade', tones_floor('paleLilac', 1.5))
    tm = roll(g, T_Y, T_Z, *T_X, tones_top(), 'popShade', tones_top(1.5), soft=False)
    fm &= ~tm

    # the flap: the violet roll's loose end, the cells within 1 stud in front of / above the lilac roll (and the
    # violet roll's belly) that are still empty, so it follows the crown and shoulder steps and is attached throughout
    base = fm | (tm & (Z < 8))
    near = base.copy()
    for dy in (0, 1, 2):
        for dz in (0, 1, 2):
            if dy or dz:
                s = np.zeros_like(base)
                s[:, dy:, dz:] = base[:, :base.shape[1] - dy, :base.shape[2] - dz]
                near |= s
    fx = (X > FLAP_X[0]) & (X < FLAP_X[1])
    flap = fx & near & ~(g.key > 0) & (Y > T_Y + 3) & (Z > FLAP_Z0) & (Z < 8)
    dzf = Z - FLAP_Z0
    names = np.where((Z > 6) & (Y < T_Y + 4), 'popShade', 'popLit')     # tucked under the violet roll / on the crown
    names = np.where(dzf < 4, 'pop', names)
    names = np.where(dzf < 3, 'softWhite', names)                        # the 2-stud hem band
    names = np.where(dzf < 1, 'popShade', names)                         # the 1-stud edge
    g.paint(flap, names[flap])
