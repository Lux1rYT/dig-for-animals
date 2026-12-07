"""TowelStack (Sudsy Springs, biome 5): kit prop, fix pass 2. Pit side = +Y (voxkit/Blender axes, X right, Y back,
Z up; origin = middle of the footprint on the ground). Rows box 8 x 12 x 11, kept exactly.

Kept from pass 1, the panel's reasons for preferring it: the violet roll on top as the anchor (it is the part still
seen over the gallery lip at level III), the dark-top / pale-base value structure, and a lighter tail as the signature.
Changed: violet now covers 39% of the drop view (pass 1: 68%), and the stack reads as three soft rolls, not a lid on a
block.

Primary: three equal towel rolls along X, all 8 long and 6 deep: a softWhite roll on the wall side (-Y) and a
paleLilac roll on the pit side (+Y) on the floor, and the violet roll sunk 1 stud into their groove (z 5-11, resting
would be 6-12). It sits inside the pair's outline, so nothing overhangs and nothing needs a bracket (rule 16), and the
plan is 8 x 6, not square. Cross-section: the d6's whole-stud half-widths (1, 2, 3 from the axis, rule 7) on
half-stud rows, [1,2,2,3,3,3,3,3,3,2,2,1] bottom to top. That gives a 2-wide crown lip, a 4-wide shoulder and a 3-stud
front face, uneven steps (0.5 / 1 / 3 tall) that read round instead of the even 1-1-1 tiers of the old ziggurat.
Every tone band starts and ends on a whole stud, so the studded faces stay whole: the 0.5-tall lips are the only
smooth faces, 6% of the top area (rule 6 allows 15%).
Ends: the rows narrower than 3 stop a stud short of each end, so every roll is a pill from the front: the outline
pinches between the two rolls instead of one rectangle. On the top and wall rolls the end stud is also a stud
narrower, so they are round from above and in 3/4. The front roll keeps its full width there: narrowed, its end showed
a white wedge in the drop view. What is left is the lit top of its -X end stud, a pale strip in perspective. Shading it
left a half-stud line or a cuff, so it stays. Each end face carries a 2x2 core in the roll's lighter tone, sunk half
a stud, so it shows as a light centre inside a shadow ring: popLit in the violet roll, softWhite in the lilac one,
paleLilac in the white one. No checkerboard, no dark eye, no ears: the end stud carries the body's own tone bands.

Signature: the violet roll's tail, softWhite (the accent, 0.44 Oklab from pop), 2 wide and 1 stud thick, a stud in
from the +X end (a loose end, not a nose). It comes over the crown's front half and over the round front lip (it
follows the shoulder steps, 1 stud out). Then it hangs flush down the violet roll's +Y face and rests on the lilac
roll's crown, so it is attached its whole length with one bend. Two tone bands: softWhite, then a 2-stud lilacShade
hem band at its end. It stops at the crease, not the floor: lower, it would cross the pale roll where white hardly
shows (0.07 Oklab), and proud on the lowest row it pokes out as a foot in the drop silhouette.

Story (+Y): (1) the tail's 2-stud hem band; (2) a 2-stud softWhite hem ring around the lilac roll (front face,
shoulder and crown), right of centre, across from the tail; (3) the sunk cores on all six ends. Two loose 1 x 2 bits
lie on the floor against the wall roll's ends at the back corners (rule 16), off the pit-side silhouette.

Tones (6 meshes, the brief's pop 3 / paleLilac 2 / softWhite 1), whole-stud bands lit over mid over shade:
  violet roll  popShade belly (z 5-7.5: the dark crease on the lilac roll, rule 9), pop face, popLit shoulder and lip
  lilac roll   lilacShade underside and ground row (z 0-2.5), paleLilac above
  white roll   lilacShade underside and ground row, softWhite above
Drop view (orthographic ray-march, scratch): paleLilac 31%, softWhite 22%, pop 17%, popLit 16%, lilacShade 8%,
popShade 6%. The pop tones are 48% of the silhouette edge, 71% with lilacShade (0.22 L under the deck; rule 11 asks
25%). The popLit / popShade / lilacShade values are shared with BathStoolViolet and BathStool (one palette per kit).
"""
import numpy as np

NAME = 'TowelStack'
BOUNDS = ((-4.5, 4.5), (-6.5, 6.5), (0.0, 11.5))
SETUP = dict(collide=[], shadow=True, budget=1500, meshes=6)
COLOURS = {
    'popLit': (181, 111, 220, 'plastic'),      # pop lit: L +0.10, hue +9 deg toward yellow; 0.115 from biome 10
    'popShade': (101, 56, 184, 'plastic'),     # pop shadow: L -0.09, hue -9 deg toward blue; undersides
    'lilacShade': (160, 146, 200, 'plastic'),  # paleLilac shadow: L -0.20 (rule 8); ground rows, hem band
}

ROW = 0.5                                       # row height, studs
D6 = [1, 2, 2, 3, 3, 3, 3, 3, 3, 2, 2, 1]       # whole-stud half-widths per half-stud row, bottom to top
PILL = [1 if h < 3 else 0 for h in D6]          # rows narrower than the full 3 stop a stud short of each end
CORE = (2.0, 4.0)                               # the 2x2 core on each end face: z above the roll's bottom
B_Y, F_Y, T_Y = -3.5, 2.5, -0.5                 # roll axes: wall, front (pit side), top
T_Z = 5.0                                       # resting on the pair would be z 6: sunk 1 stud into the groove
B_X = F_X = T_X = (-4.0, 4.0)
TAIL_X = (1.0, 3.0)                             # 2 wide, a stud in from the +X end
RING_X = (-2.0, 0.0)                            # the lilac roll's hem ring, across from the tail
BITS = [(-4.0, -3.0, -6.0, -4.0, 0.0, 1.0, 'lilacShade'), (3.0, 4.0, -6.0, -4.0, 0.0, 1.0, 'paleLilac')]


def tones_floor(body):
    """a floor roll: lilacShade underside and ground row (the lowest stud of its face), the body above"""
    return lambda z: np.where(z < 2.5, 'lilacShade', body)


def tones_top(z):
    """the violet roll: popShade belly, pop face, popLit shoulder and lip (z above its bottom)"""
    return np.where(z < 2.5, 'popShade', np.where(z < 4.5, 'pop', 'popLit'))


def roll(g, cy, z0, x0, x1, tones, core, narrow=True):
    """one roll along X: the d6 on half-stud rows; rows narrower than 3 stop a stud short of each end; with narrow,
    the end stud is a stud narrower too. A 2x2 core in the core tone on each end face, sunk half a stud."""
    hws, ins = np.array(D6), np.array(PILL, float)
    n = len(hws)
    dz = g.Z - z0
    row = np.floor(dz / ROW + 1e-9).astype(int)
    rr = np.clip(row, 0, n - 1)
    a = np.floor(np.abs(g.Y - cy) + 1e-9) + 0.5             # 0.5, 1.5, 2.5 studs from the axis
    end = (g.X < x0 + 1) | (g.X > x1 - 1)
    m = (row >= 0) & (row < n) & (a < hws[rr] - (end & narrow)) & (g.X > x0 + ins[rr]) & (g.X < x1 - ins[rr])
    names = tones(dz).astype(object)
    core_m = m & end & (a < 1) & (dz > CORE[0]) & (dz < CORE[1])
    names[core_m] = core
    g.paint(m, names[m].astype(str))
    g.clear(core_m & ((g.X < x0 + 0.5) | (g.X > x1 - 0.5)))
    return m


def outer(m):
    """the cells of m with nothing of m one stud in front (+Y) or one stud above: its pit-side and top skin"""
    ahead = np.zeros_like(m)
    ahead[:, :-2, :] = m[:, 2:, :]
    above = np.zeros_like(m)
    above[:, :, :-2] = m[:, :, 2:]
    return m & (~ahead | ~above)


def build(g):
    X, Y, Z = g.X, g.Y, g.Z
    roll(g, B_Y, 0.0, *B_X, tones_floor('softWhite'), 'paleLilac')
    fm = roll(g, F_Y, 0.0, *F_X, tones_floor('paleLilac'), 'softWhite', narrow=False)
    tm = roll(g, T_Y, T_Z, *T_X, tones_top, 'popLit')
    fm &= ~tm

    # the lilac roll's hem ring: its skin, 2 studs wide, above the ground row
    rx = (X > RING_X[0]) & (X < RING_X[1])
    g.paint(rx & outer(fm) & (Z > 1.5), 'softWhite')

    # the tail: the cells within 1 stud in front of / above the violet roll (so it follows the round shoulder), no
    # higher than its crown, down to the lilac roll's crown; plus the crown lip's front edge it comes out of
    tx = (X > TAIL_X[0]) & (X < TAIL_X[1])
    top = T_Z + len(D6) * ROW
    near = tm.copy()
    for dy in (0, 1, 2):
        for dz in (0, 1, 2):
            if dy or dz:
                s = np.zeros_like(tm)
                s[:, dy:, dz:] = tm[:, :tm.shape[1] - dy, :tm.shape[2] - dz]
                near |= s
    tail = tx & near & ~tm & (Y > T_Y + 0.5) & (Z < top) & (Z > T_Z + 1)
    tail |= tx & tm & (Z > top - 0.5) & (Y > T_Y + 0.5)
    names = np.where(Z < T_Z + 3, 'lilacShade', 'softWhite')
    g.paint(tail, names[tail])

    for (x0, x1, y0, y1, z0, z1, col) in BITS:
        g.box(x0, x1, y0, y1, z0, z1, col)
