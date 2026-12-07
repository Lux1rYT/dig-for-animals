"""StoneLantern (biome 1, Blossom Valley): design round 1, designer B (angle: craft and story), 2026-12-06.
Scratch candidate for props_b01/StoneLantern.py.

The idea: a small carved Japanese garden lantern (a squat kasuga-doro) built in bricks, read from the pit side. Every
part a real lantern has, each at least 1 stud wide: a footed base, a post with a collar, a platform, a fire box with
one lit window to the pit, a broad stepped roof with lifted corners, a finial. Today's version (stacked boxes: a flat
slab roof on a neon box on a thin stick) reads as a table lamp or a mushroom.

Form, bottom to top (z in studs; x right, y back, +Y = the pit side; 4-fold symmetric except the window and the step):
  foot      z 0-0.5    3 x 3, stoneDark: the dark ground row (it stands in for the shadow the game does not draw).
  step      z 0-0.5    2 x 1 in front of the foot (+Y), stoneDark, 2 studs on top: the flat stone you stand on to
                       light the lantern. Story detail 2 on the pit side; it also makes the foot read as a foot.
  base      z 0.5-1    3 x 3, stoneLight: the lit top row of the base.
  post      z 1-3      2 x 2, stone, smooth (carved, not studded).
  collar    z 3-3.5    3 x 3, stoneDark: the dark band where the post meets the platform (the junction collar and the
                       darker row under the platform's overhang).
  platform  z 3.5-4    4 x 4, stoneLight: the lit tray the fire box stands on; its four corners show as studded
                       1 x 1 ledges beside the fire box.
  fire box  z 4-6      an octagon in whole studs (4 across, each corner cut 1 x 1, a plus in plan), stone, smooth.
                       The front arm (2 wide, 1 deep) is the lit window, glowNeon, flush, facing the pit: story detail
                       1. The side and back arms carry a painted 1 x 1 stoneDark window (the unlit windows). The cut
                       corners let the platform show at yaw and leave air under the roof's corners.
  eave      z 6-7      5 x 5 (the widest part, the signature), 1 stud thick. Lower half-row roof (the dark underline,
                       the eave's shadowed edge), upper half-row trimDark (its lit top, studded). The four corner
                       1 x 1 cells have no lower half-row (their underside is lifted 0.5, over the fire box's cut
                       corners), so the dark underline stops short of each corner and the corners read as turned up.
  hip       z 7-7.5    3 x 3, trimDark, studded: the roof's second step.
  finial    z 7.5-8.5  1 x 1, trimDark: the peak, so the roof reads as one stepped pyramid (5, 3, 1).
Value steps in the flat game light: dark foot and step, lit base top, mid post, dark collar, lit platform, mid fire box
with the bright window and dark side windows, dark eave underline under a lit roof.

Why these widths (measured, out/b01r1/lantern_b/tools/envelope.py): in the groups every lantern stands at yaw 180 with
its local -x side toward a neighbour. Below z 2 nothing may pass x = -1.5 (Bridge's Pond keeps today's 0.5 gap; the
Footbridge and CliffShrine sit close), from z 2 to 6 nothing may pass x = -2 (Footbridge, CliffShrine), and only from
z 6 up is the whole 5 x 5 free. Hence a 3-wide base, a 4-wide platform and fire box, and the 5-wide roof starting at
z 6. Rule 6 (smooth top share at most 15%) rules out the 3-wide fire box on the 4-wide platform (a 0.5 ledge all
round); the whole-stud octagon keeps every ledge 1 stud.

Rules: check_prop CHECK OK, 236 triangles (budget 600), 6 tone meshes (cap 6), smooth top share 14% (the 0.5 ring of
the base round the post, 5 of 36 square studs), no new colours; check_groups GROUPS OK (40 pairs, 9 groups). Box
5 x 5 x 8.5 (today 4 x 4 x 8, within the 0.5 tolerance), pivot bottom middle, one piece, nothing floats. Neon only on
the window. Cut rule: above z 1.6 the narrowest part is the 2 x 2 post; no holes (the fire box is solid, its cut
corners are open notches, the lifted corners are air under the eave). Half-stud parts only as trims and lips (foot
and step rows, base top, collar, platform, the eave's two half-rows, the hip, the corner lift). Colours: stone ramp
(stoneLight lit, stone body, stoneDark shade) and the roof pair (roof shade, trimDark lit: L 0.43 / 0.53, hue 350 /
1, the lit step warmer), glowNeon the only accent.

Render rounds (variant wrappers and sheets in out/b01r1/lantern_b; 6 rounds):
  1  a 4 x 4 square fire box with pillars and recessed sides, roof with corner horns or a thick eave: a goblet or
     trophy; the fire box and platform read as one block, the horns as a crown. Dropped.
  2  the octagon fire box (kept), eave with lifted corners (kept) against horns (crown again, dropped); a version
     without the step and side windows (plainer).
  3  finial roofLight against a pale stoneLight cube (the pale cube read as a chimney; roof-coloured kept), dark
     painted flanks beside the window (muddy at yaw, dropped), a taller post with a 1.5 fire box (smaller window at
     range, dropped).
  4  two-tone eave: roofLight top (too close to roof, L +0.04) against trimDark top (kept: the underline and the
     lifted corners read).
  5  the 0.5 chamfer on the base corners removed (a sub-stud detail; no loss), the finial pale again (a notch at
     165 studs, dropped), the step pale against dark (dark kept: calmer, reads as the foot).
  6  a 1-stud hip with a 0.5 finial cap (better step read in gdrop but stacked boxes in gstop and a sub-stud
     finial; dropped), a dark eave top with a lit hip (eave reads as a flat slab in gstop; dropped).

Faults that remain: squat (8.5 tall on a 5 roof) because the envelope and the 8.5 ceiling leave the post 2 studs; in
gdrop the 0.5 hip shows only as a thin step line, so from straight above the roof is mostly one studded square; the
lifted corners are a half-stud lift, plain at yaw, faint in the front views; the fire box and the platform are the
same width face-on (only the octagon's cut corners separate them at yaw); the finial is a 1 x 1 block, not a jewel.

Axes: voxkit/Blender, X right, Y back (+Y = the pit side, where the camera is), Z up; origin = middle of the footprint
on the ground.
"""
import numpy as np

INDEX = 1
NAME = 'StoneLantern'
BOUNDS = ((-3, 3), (-3, 3), (0, 9))
SETUP = dict(collide=[], shadow=True, budget=600, meshes=6)
COLOURS = {}             # palette keys only (ConfigB01 colors): stone, stoneLight, stoneDark, roof, trimDark, glowNeon

STONE, LIT, SHADE = 'stone', 'stoneLight', 'stoneDark'
ROOF, ROOF_LIT = 'roof', 'trimDark'
GLOW = 'glowNeon'

# heights (studs)
FOOT = (0.0, 0.5)
BASE = (0.5, 1.0)
POST = (1.0, 3.0)
COLLAR = (3.0, 3.5)
PLATFORM = (3.5, 4.0)
BOX = (4.0, 6.0)
WINDOW_DARK = (4.5, 5.5)     # the painted unlit windows on the side and back arms
EAVE = (6.0, 7.0)            # lower half-row roof (underline), upper half-row trimDark (lit top)
HIP = (7.0, 7.5)
FINIAL = (7.5, 8.5)


def build(g):
    X, Y, Z = g.X, g.Y, g.Z
    ax, ay = np.abs(X), np.abs(Y)

    def zb(z):
        return (Z > z[0]) & (Z < z[1])

    def sq(h):
        return (ax < h) & (ay < h)

    # foot and the lighting stone in front of it (+Y)
    g.paint(sq(1.5) & zb(FOOT), SHADE)
    g.paint((ax < 1) & (Y > 1.5) & (Y < 2.5) & zb(FOOT), SHADE)
    # base, its lit top row
    g.paint(sq(1.5) & zb(BASE), LIT)
    # post, carved smooth
    g.paint(sq(1) & zb(POST), STONE, stud=False)
    # collar under the platform
    g.paint(sq(1.5) & zb(COLLAR), SHADE, stud=False)
    # platform
    g.paint(sq(2) & zb(PLATFORM), LIT)
    # fire box: 4 across, corners cut 1 x 1 (an octagon in whole studs)
    arms = sq(2) & ~((ax > 1) & (ay > 1))
    g.paint(arms & zb(BOX), STONE, stud=False)
    g.paint((ax < 1) & (Y > 1) & (Y < 2) & zb(BOX), GLOW, stud=False)            # the lit window, facing the pit
    g.paint((ay < 0.5) & (ax > 1.5) & (ax < 2) & zb(WINDOW_DARK), SHADE, stud=False)    # side windows, unlit
    g.paint((ax < 0.5) & (Y < -1.5) & (Y > -2) & zb(WINDOW_DARK), SHADE, stud=False)    # back window, unlit
    # eave: 5 x 5, its four corners' underside lifted half a stud
    eave = sq(2.5) & zb(EAVE) & ~((ax > 1.5) & (ay > 1.5) & (Z < EAVE[0] + 0.5))
    g.paint(eave & (Z < EAVE[0] + 0.5), ROOF, stud=False)
    g.paint(eave & (Z > EAVE[0] + 0.5), ROOF_LIT)
    # hip and finial
    g.paint(sq(1.5) & zb(HIP), ROOF_LIT)
    g.paint(sq(0.5) & zb(FINIAL), ROOF_LIT)
