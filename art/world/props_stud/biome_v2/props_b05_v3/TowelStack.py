"""TowelStack (Sudsy Springs, biome 5): kit prop, fix round 2026-12-05 (Max: "Fix sample first"). The previous kit
version (three rolls along X; read as a violet cushion on one pale block) is kept in props_b05_v2/. History: design
variant scratch/TowelStack_fix_free.py won blind panel 1 (3 of 3), scratch/TowelStack_final_a.py panel 2, and this
polish (scratch/TowelStack_polish.py) panel 3 (3 of 3; the previous kit version last with every judge).

Polish of TowelStack_final_a (the panel-2 winner): the judges' two
must-fixes only, everything else kept. Pit side = +Y (voxkit/Blender axes, X right, Y back, Z up; origin = middle of
the footprint on the ground). The drop camera looks from +Y, so world +X shows on the screen's left.

Kept from final_a: three folded towels flat, paleLilac / pop / softWhite bottom to top, each 10 deep and 2 tall with a
rounded fold (1-stud stepped corners, crown set in 1); they narrow 9, 8, 7 wide, each stepping in 1 stud on
alternate sides (violet in on -X, white in on +X, the roll in on -X again) so the outline shows a shoulder at every
towel; each towel's shade row is a dark lip flush with its fold band (a lit ledge over a dark gap line); the 2-stud
popLit border band across the violet towel's fold, right of centre. On top a violet d6 roll (the
[1,2,2,3,3,3,3,3,3,2,2,1] half-row profile), axis along Y, sunk 1 into the white towel, its +Y end to the pit 1 stud
behind the white fold, toned by height (popShade belly, pop face, popLit crown).

Fix (1), the roll end reads as rolled cloth, not a tube, porthole or eye: the closed groove ring is now a spiral.
The end is a smooth popLit face with a 1-stud popShade groove recessed half a stud, drawn on stepped circles at
half-stud resolution. The groove's inner end sits at the end's upper +X side (the pit's left), stepping out from
radius 1.2 to 1.5 so it hooks toward the middle; from there it runs down the +X side, under the bottom and up the -X
side at radius 1-2 (anticlockwise as the pit sees it), and at the top it leaves the ring and runs straight up through
the outer turn to the edge (the run-out, x 0.5..1.5, 1 stud wide). Between the inner end and the run-out the ring
is open, so the light core flows out into the outer turn: one light strip of cloth wound about 1.25 times, with the
dark gap between the turns. Turns stay 1 stud thick so the swirl still reads at 100-165 studs.
Fix (2), the roll's top gets one towel cue: the cloth's loose end. The run-out continues along the roll's top as its
outer edge for the full length: the crown row is cleared over the run-out's column (x 0.5..1.5), so the crown -X
of it (x -0.5..0.5) stands half a stud proud as the outermost layer's lip, and the row under the cleared cells is
popShade, studded, the full length: a lit lip over a dark line, the same fold language as the towels, and one solid
straight shape from the drop camera that joins the end's run-out, so the spiral and the edge read as one cloth.
Not changed: the secondary note (the offset stack's right edge, world -X, reads jagged: the white and lilac towels
show as 1-stud strips beside the layer above, each ending in its notched front corner). The cheap fixes either
mirror the jag to the other side or drop the 9/8/7 stepping the judges kept, so the stack is as in final_a.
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
R_Y = (-3.5, 4.0)                                # roll ends; the +Y end (the spiral) 1 behind the white fold (7 studded + the smooth end layer)
SEAM_U = (0.0, 1.0)                              # the loose end's column, studs +X of the roll's axis
SPIRAL_START = 25.0                              # the groove's inner end, degrees about the axis (0 = +X, 90 = up)
SPIRAL = [(0.0, 1.2), (60.0, 1.5), (360.0, 1.5)]  # groove centre radius (studs) by clockwise sweep from the inner end
SPIRAL_SWEEP = 300.0                             # groove ends just past the top; from here to the start the ring is open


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
    u, v = X - R_X, dz - len(D6) * 0.25           # end-face coordinates about the roll's axis
    seam = (u > SEAM_U[0]) & (u < SEAM_U[1])      # the loose end's column: x 0.5..1.5, +X of the axis
    top_row = row == len(hws) - 1
    m &= ~(seam & top_row)                        # the step: the crown over the loose end's column is one layer lower
    names = np.where(dz < 2.5, 'popShade', np.where(dz < 4.5, 'pop', 'popLit')).astype(object)
    g.paint(m, names[m].astype(str))
    # the loose end along the top: the row under the cleared crown cells, dark, the full length (a lit lip over a
    # dark line, the same fold language as the towels)
    edge_line = m & seam & (row == len(hws) - 2)
    g.paint(edge_line, 'popShade')
    # the +Y end: a smooth popLit face with a spiral groove recessed half a stud in popShade
    r = np.hypot(u, v)
    th = np.degrees(np.arctan2(v, u))
    psi = (SPIRAL_START - th) % 360.0             # clockwise sweep from the groove's inner end
    rc = np.interp(psi, [a for a, b in SPIRAL], [b for a, b in SPIRAL])
    groove = (np.abs(r - rc) < 0.5) & (psi <= SPIRAL_SWEEP)
    groove |= seam & (v > 1.0)                    # the run-out: up through the outer turn to the edge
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
