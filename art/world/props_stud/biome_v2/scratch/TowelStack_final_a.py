"""TowelStack (Sudsy Springs, biome 5), final candidate A: the judges' winner (TowelStack_fix_free) with fixes (1) and
(2) only. Pit side = +Y (voxkit/Blender axes, X right, Y back, Z up; origin = middle of the footprint on the ground).

Kept from the winner: three folded towels flat, paleLilac / pop / softWhite bottom to top, each 10 deep and 2 tall
with a rounded fold; a violet d6 roll on top (the [1,2,2,3,3,3,3,3,3,2,2,1] half-row profile), axis along Y, sunk 1
into the white towel, its +Y end to the pit 1 stud behind the white towel's fold; body tones by height (popShade
belly, pop face, popLit crown); the 2-stud popLit border band across the violet towel's fold, right of centre.

Fix (1), the roll end: the square key spiral is gone. The end is now concentric rings drawn on stepped circles at
half-stud resolution: a 1-stud popLit rim, a 1-stud popShade groove ring recessed half a stud, and a 2-stud popLit
octagon core. One ring only, centred, so nothing pairs up into eyes.
Fix (2), the tiers: the towels narrow 9, 8, 7 wide, each stepping in 1 stud on alternate sides (violet in on -X,
white in on +X, the roll in on -X again), so the outline shows a shoulder at every towel instead of one smooth bell.
Each towel's shade row is now a lip flush with its fold band (not tucked in under it), so from the 37.6-degree drop
look every crease reads as a lit ledge over a dark line: the gap line between towels, and the light-over-dark shading
of a round fold edge. The crown row stays set in 1 stud, corners stepped, so the fold stays round on top.
Tones (6 meshes): pop 3 (popLit, pop, popShade), paleLilac 2 (paleLilac, lilacShade), softWhite 1. popLit, popShade
and lilacShade are the kit's shared values.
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

# folded towels: z0, x0, x1, y0, y1, body, lip (the dark row under the fold). 9, 8 and 7 wide: each towel steps in
# 1 stud on one side, alternating, so the outline steps at every towel (a straight 9/9/9 stack smears into one bell
# at 37.6 degrees: each 10-deep towel spans 7.7 studs of screen height, so only a narrowing stack can show its tiers)
TOWELS = [
    (0.0, -4.5, 4.5, -5.0, 5.0, 'paleLilac', 'lilacShade'),
    (2.0, -3.5, 4.5, -5.0, 5.0, 'pop', 'popShade'),
    (4.0, -3.5, 3.5, -5.0, 5.0, 'softWhite', 'lilacShade'),
]
BORDER_X = (1.5, 3.5)                            # 2-stud popLit border band across the violet towel's fold
D6 = [1, 2, 2, 3, 3, 3, 3, 3, 3, 2, 2, 1]        # roll half-widths per half-stud row, bottom to top
R_Z = 5.0                                        # roll bottom: sunk 1 into the top towel
R_X = 0.5                                        # roll axis: on the white towel's half-stud grid, shoulders go L, R, L
R_Y = (-3.5, 4.0)                                # roll ends; the +Y end (the rings) 1 behind the white fold (7 studded + the smooth end layer)
RINGS = [(1.0, 2.0)]                             # groove ring radii on the end (studs from the roll's axis)


def towel(g, z0, x0, x1, y0, y1, body, lip):
    X, Y, Z = g.X, g.Y, g.Z
    outer = (X > x0) & (X < x1) & (Y > y0) & (Y < y1)
    ocorner = ((X < x0 + 1) | (X > x1 - 1)) & ((Y < y0 + 1) | (Y > y1 - 1))
    inner = (X > x0 + 1) & (X < x1 - 1) & (Y > y0 + 1) & (Y < y1 - 1)
    icorner = ((X < x0 + 2) | (X > x1 - 2)) & ((Y < y0 + 2) | (Y > y1 - 2))
    ring = outer & ~ocorner
    g.paint(ring & (Z > z0) & (Z < z0 + 0.5), lip)                    # dark lip, flush with the fold: the gap line
    g.paint(ring & (Z > z0 + 0.5) & (Z < z0 + 1.5), body)             # the fold band
    g.paint(inner & ~icorner & (Z > z0 + 1.5) & (Z < z0 + 2.0), body)  # round crown, set in 1
    return ring & (Z > z0) & (Z < z0 + 1.5)


def roll(g):
    X, Y, Z = g.X, g.Y, g.Z
    hws = np.array(D6)
    dz = Z - R_Z
    row = np.floor(dz / 0.5 + 1e-9).astype(int)
    rr = np.clip(row, 0, len(hws) - 1)
    m = (row >= 0) & (row < len(hws)) & (np.abs(X - R_X) < hws[rr]) & (Y > R_Y[0]) & (Y < R_Y[1])
    names = np.where(dz < 2.5, 'popShade', np.where(dz < 4.5, 'pop', 'popLit')).astype(object)
    g.paint(m, names[m].astype(str))
    # the +Y end: a smooth popLit face with the groove ring recessed half a stud in popShade
    r = np.hypot(X - R_X, dz - len(D6) * 0.25)
    groove = np.zeros_like(m)
    for lo, hi in RINGS:
        groove |= (r >= lo) & (r < hi)
    front = m & (Y > R_Y[1] - 0.5)
    g.paint(front & ~groove, 'popLit', stud=False)
    g.paint(m & groove & (Y > R_Y[1] - 1.0) & (Y < R_Y[1] - 0.5), 'popShade', stud=False)
    g.clear(front & groove)
    return m


def build(g):
    X, Y, Z = g.X, g.Y, g.Z
    ms = [towel(g, *t) for t in TOWELS]
    z0 = TOWELS[1][0]
    border = ms[1] & (Z > z0 + 0.5) & (X > BORDER_X[0]) & (X < BORDER_X[1]) & (Y > TOWELS[1][4] - 2)
    g.paint(border, 'popLit')
    roll(g)
