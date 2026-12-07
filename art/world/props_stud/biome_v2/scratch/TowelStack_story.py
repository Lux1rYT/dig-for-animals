"""TowelStack (Sudsy Springs, biome 5): three squashed towel rolls, the heavy violet one on top sunk into the groove,
its tail flopping down the pit face (+Y) with two white hem stripes. Story-led variant (label TowelStack_story).

Axes: voxkit/Blender, X right, Y back, Z up; the pit side (camera) is +Y. Origin: middle of the footprint, z0 = 0.
Rows box: x -4..4, y -6..6, z 0..11 (0.5 tolerance).

Primary: the three rolls (6 wide x 5 tall each above the groove, whole-stud capsule profiles); the bottom two are
pressed in at the groove, so the top one sits a stud lower than it would rest and its V underside fills 2 studs of
groove. Top roll 6 long on 8-long bottom rolls: the outline steps in like a stack. Signature: the top roll's tail,
3 wide and 1 stud thick, attached its full length: it starts on the crown, runs down the top roll's face, over the
front roll's shoulder (sliding a stud sideways, as cloth does) and down to the floor. Story: two softWhite hem stripes
across the tail (+Y), 2 studs on the drop and one wrapping the fold's edge (top and front); a spiral ring on all six
roll ends. Tones: pop lit/mid/shade on the top roll (crown, face, underside), paleLilac + lilacShade, softWhite.
"""
import numpy as np

NAME = 'TowelStack'
BOUNDS = ((-4.5, 4.5), (-6.5, 6.5), (0, 11.5))
SETUP = dict(collide=[], shadow=True, budget=1500, meshes=6)
COLOURS = {
    'popLit': (180, 112, 218, 'plastic'),      # pop lit step: Oklab L 0.66, hue +9 toward yellow
    'popShade': (98, 57, 186, 'plastic'),      # pop shadow step: L 0.47, hue -11 toward blue-violet
    'lilacShade': (159, 145, 203, 'plastic'),  # paleLilac shade: L 0.69 (clears #C9A6FF by 0.108)
}

# ---------------------------------------------------------------- shape parameters (studs)
LEN = (-4.0, 4.0)                    # bottom rolls along X
TOP_LEN = (-3.0, 3.0)                # top roll: 1-stud shoulders each side, the stack steps in
BACK_YC, FRONT_YC, TOP_YC = -3.5, 2.5, -0.5
# per 1-stud row from the bottom: (outer half-width, inner half-width); inner = toward the groove
BOTTOM_ROWS = [(2, 2), (3, 3), (3, 3), (3, 2), (2, 1)]          # z 0..5: inner shoulder pressed down
TOP_Z0 = 3
TOP_ROWS = [1, 2, 2, 3, 3, 3, 2]                                 # z 3..10: V bottom in the groove, 6 x 5 above it
TAIL_X = (-1.0, 2.0)                 # 3 wide on the top roll, a stud in from its +X end
DROP_X = (0.0, 3.0)                  # below the fold it has slid a stud toward +X, as cloth does


def _roll_mask(g, x0, x1, yc, z0, rows, outer_sign):
    """rows: list of (outer hw, inner hw) or hw; outer_sign: +1 if the outer side is +Y"""
    X, Y, Z = g.X, g.Y, g.Z
    m = np.zeros(g.key.shape, bool)
    for i, r in enumerate(rows):
        ho, hi = (r, r) if not isinstance(r, tuple) else r
        lo_y, hi_y = (yc - hi, yc + ho) if outer_sign > 0 else (yc - ho, yc + hi)
        m |= (X > x0) & (X < x1) & (Y > lo_y) & (Y < hi_y) & (Z > z0 + i) & (Z < z0 + i + 1)
    return m


def _covered(g, m):
    """cells of m whose top and both Y sides are covered: only their end face can show"""
    occ = g.key > 0
    up = np.zeros_like(occ); up[:, :, :-1] = occ[:, :, 1:]
    yp = np.zeros_like(occ); yp[:, :-1, :] = occ[:, 1:, :]
    ym = np.zeros_like(occ); ym[:, 1:, :] = occ[:, :-1, :]
    return m & up & yp & ym


def _spiral_end(g, mask, x_face, sign, yc, z_lo, gap, shade):
    """the rolled-up end: a 1-stud shade ring (4 x 3 studs outside, a 2 x 1 core) inside a 1-stud outer layer, one
    corner left out so it reads as a spiral rather than a ring. gap = (dy, dz) of that corner from (yc, z_lo). The end
    face is drawn smooth (cut cloth); the cells whose tops or sides show keep their studs."""
    X, Y, Z = g.X, g.Y, g.Z
    layer0 = (np.abs(X - (x_face - sign * 0.25)) < 0.1) & mask
    face = _covered(g, layer0)
    g.stud[face] = False
    v, w = Y - yc, Z - z_lo
    outside = (v > -2) & (v < 2) & (w > 1) & (w < 4)
    core = (v > -1) & (v < 1) & (w > 2) & (w < 3)
    corner = (np.abs(v - gap[0]) < 0.5) & (np.abs(w - gap[1]) < 0.5)
    g.paint(face & outside & ~core & ~corner, shade, stud=False)


def build(g):
    X, Y, Z = g.X, g.Y, g.Z
    # ---- bottom rolls (painted first; the top roll only fills what is left, so it sinks into them)
    back = _roll_mask(g, *LEN, BACK_YC, 0, BOTTOM_ROWS, -1)
    front = _roll_mask(g, *LEN, FRONT_YC, 0, BOTTOM_ROWS, +1)
    g.paint(back, 'softWhite')
    g.paint(front, 'paleLilac')
    g.paint((back | front) & (Z < 1) & (np.abs(X) < 3.5), 'lilacShade')     # 1-stud ground row (not on the ends)
    # ---- top roll: shade on its underside and lower face, mid, lit on its crown (the mid-tone tail crosses all three)
    top = _roll_mask(g, *TOP_LEN, TOP_YC, TOP_Z0, TOP_ROWS, +1) & (g.key == 0)
    g.paint(top & (Z < 7), 'popShade')
    g.paint(top & (Z > 7) & (Z < 8), 'pop')
    g.paint(top & (Z > 8), 'popLit')
    ends = (np.abs(X - TOP_LEN[0]) < 0.5) | (np.abs(X - TOP_LEN[1]) < 0.5)
    g.paint(_covered(g, top & ends & (Z > 5) & (Z < 9)), 'pop')   # the cut ends: one mid tone under the crown row
    # ---- the tail: the top roll's outer layer, peeling off its crown and flopping down the pit face
    tail = np.zeros(g.key.shape, bool)
    for (x0, x1), (y0, y1, z0, z1) in ((TAIL_X, (1.5, 2.5, 9, 10)),     # on the crown's front edge
                                       (TAIL_X, (2.5, 3.5, 5, 9)),      # down the top roll's face
                                       (TAIL_X, (3.5, 4.5, 5, 6)),      # across the front roll's top
                                       (DROP_X, (4.5, 5.5, 4, 6)),      # over its shoulder, sliding sideways
                                       (DROP_X, (5.5, 6.5, 0, 5))):     # hanging to the floor
        tail |= (X > x0) & (X < x1) & (Y > y0) & (Y < y1) & (Z > z0) & (Z < z1)
    g.paint(tail, 'pop')
    g.paint(tail & (Z < 1), 'popShade')                                    # the end hem on the floor
    g.paint(tail & (Y > 5.5) & (Z > 2) & (Z < 4), 'softWhite')            # hem stripe near the end
    g.paint(tail & (Y > 4.5) & (Y < 5.5), 'softWhite')                     # second stripe, wrapping the fold's edge
    # ---- spiral ends on all six roll ends; a bottom roll's ring opens at the corner the top roll presses, the top
    #      roll's at its front crown, where the tail peels off
    for (x0, x1), yc, z_lo, msk, gap, shade in (
            (LEN, BACK_YC, 0, back, (1.5, 3.5), 'paleLilac'),
            (LEN, FRONT_YC, 0, front, (-1.5, 3.5), 'lilacShade'),
            (TOP_LEN, TOP_YC, 5, top, (1.5, 3.5), 'popShade')):
        for xf, s in ((x1, 1), (x0, -1)):
            _spiral_end(g, msk & (g.key > 0), xf, s, yc, z_lo, gap, shade)
