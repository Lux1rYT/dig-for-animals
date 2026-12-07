"""StoneLantern (biome 1, Blossom Valley), design round 1, designer A (angle: silhouette and shape language first),
2026-12-06. Scratch candidate for props_b01/StoneLantern.py. Replaces the box stack of today's rows (a 3 x 3 base, a
1.4 post, a 3 x 3 tray, a 2.2 glowNeon box and a flat 4 x 4 roof slab with a cap), which reads as a table lamp or a
mushroom.

The idea: a small Japanese stone lantern told by four stacked reads that survive at 165 studs: a dark stepped roof
wider than everything (the signature), a lit window framed in stone under it (the one warm accent), a pale tray under
the window, and a short stone stand. The light is no longer a glowing box (a bulb): it is a 2 x 2 light inside a
stone frame, so it reads as a lantern window from the drop camera and from the stop.

Form, 5 x 5 x 8.5 studs (the rows' box 4 x 4 x 8 plus the allowed 0.5), bottom to top, z in studs; symmetric about
X and Y except the base (see below):
  ground  z 0-0.5    the base's bottom row, rock: the dark ground row (no shadows in this biome).
  base    z 0.5-1    stoneDark, 3 across (X) by 4 deep (Y). Only 3 across because the Bridge group's pond stone
                     stands 0.5 stud off the lantern's -X side below z 2 (today's gap); 4 deep so the step from
                     the base to the post is a whole stud on the faces the camera sees (rule 6, see below).
  post    z 1-2.5    stone, 2 x 2, studded faces (not today's 1.4: the named fault "thin post"); kept short so the
                     light can be tall.
  bracket z 2.5-3    stoneDark, a 3-across rounded slab (half-stud circle): the dark row under the tray's overhang.
  tray    z 3-3.5    stoneLight, 4 x 4: the lit tray (chudai). It is the palest stone and frames the light from
                     the drop camera as a pale "U" round the window; its 1-stud rim round the light carries studs.
  light   z 3.5-6    glowNeon, 2 x 2, 2.5 tall, smooth: the only Neon. Four stone corner pillars (0.5 x 0.5,
                     half-stud trims, the cut-rule exception for this prop) stand at its corners, set 0.5 proud of
                     its faces, so every face is a lit window 2 wide in a frame 3 wide. Open on all four sides, so
                     the pit side (+Y) always shows the lit opening; nothing is see-through (the light fills the
                     frame, the recess between the pillars is 0.5 deep).
  lintel  z 6-6.5    stone, 3 x 3: the top of the window frame, so sill (tray), pillars and lintel close round the
                     light. Stone, not stoneDark: a dark lintel merged into the roof in the stop view and the roof
                     read too heavy.
  eave    z 6.5-7.5  roof, 5 x 5, 1 stud thick, the lower half of its four 1 x 1 corners cut away: the eave edge
                     is 1 stud deep along each side and 0.5 at the corners, so the corners read lifted (the bottom
                     line steps up at both ends in the drop and stop views) without blocks rising from the top.
  crown   z 7.5-8    roof, 3 x 3: the roof's upper step.
  finial  z 8-8.5    stoneLight, 1 x 1: the jewel knob (hoju), a pale pip on the dark roof, so the top is a roof
                     with a knob, not a mushroom cap.
Silhouette front to back (widths): roof 5 (stepped 5 / 3 / 1), frame 3 round a light 2, tray 4, bracket 3, post 2,
base 3: wide, narrow, wide, narrow, wide, the stone-lantern rhythm.

Value steps under the flat light (Oklab L; deck capCalm 0.80): roof 0.43 on top (the anchor, the whole top of the
outline), the finial 0.90 as a pip on it, the glow (Neon) under it, the tray 0.90 as the lit band, the bracket 0.69
as the dark row under the tray, the post and frame 0.82, the base 0.69 and the rock ground row 0.55.

Why these numbers (measured): rule 6 allows at most 15% of the top area smooth, and every half-stud step on a top
face is smooth. So the steps that face up are whole studs: roof 5 -> crown 3 -> finial 1, tray 4 round the light 2,
base 4 deep round the post 2. The only smooth tops are the base's two 0.5 side strips and the tray cells the corner
pillars break (11% in all). A 3-wide light box on a 4-wide tray (a 0.5 rim) was 32%; a 5-wide tray hit the
Footbridge rails and the CliffShrine plinth (below z 6 the lantern may be only 4 across to keep 1 stud of air).
The light is 2.5 tall because the 5-wide eave hides the top 1.16 studs of a 2-wide light from the drop camera
(37.6 degrees down, 1.5 studs of overhang): 1.8 studs of glow show in gdrop (today's: about 1.3).

Render rounds (6; wrappers and sheets in out/b01r1/lantern_a; var/lantern_draft_options.py is the draft with every
option, r3-r6 run against it):
  1  a 3 x 3 stone light box with recessed windows on a 4 x 4 tray, post 2.5: the roof hid the window in gdrop and
     the box and tray made one blob; 4-sided and front/back windows read the same. Dropped.
  2  an open 2 x 2 light with no frame, square or cross tray: the light shows; the roof's 1 x 1 corner tips read as
     battlements in gdrop.
  3  roof without tips, with tips, with a cross (octagon) eave; post 2 against 1.5. Kept: post 1.5 (the taller light
     reads better in gdrop and gfar). The cross eave read as a plus sign in gdrop.
  4  framing: a stoneDark lintel alone; corner pillars with no base (post into the ground) or the 3 x 4 base; a
     valance under the front eave (it hid the light). Kept: pillars and the 3 x 4 base (the frame is what makes it a
     stone lantern in gyaw, gstop and gthree).
  5  lifted corners: 1 x 1 tips on the eave against the notched 1-stud eave. Tips read best in gyaw (pagoda horns)
     but as a crenellated top in gdrop; the notched eave reads as upturned eave ends in gdrop and gstop. Kept:
     notched.
  6  the lintel stoneDark against stone. Kept: stone.

Rules: rule 2 pivot bottom middle, box 5 x 5 x 8.5 (0.5 over the rows' box each way); rule 5 parts 1 stud or more
except the pillars (0.5, trims of the window frame); rule 6 smooth top share 11%; rule 9 pale keys (stoneLight,
stone) get no lighter tone, shades go down, rock ground row; rule 10 six tone meshes (cap 6), Neon on the light only;
rule 11 the roof is the anchor along the top of the outline; rule 17 the lit window faces the pit (+Y); rule 19
nothing thin or see-through above z 1.6 except the light box inside the roof line; budget 600 tris (about 270).
Groups: GROUPS OK (9 groups); the tightest gaps are Bridge (pond stone 0.5, today's 0.5; Footbridge 1.0) and
ShrineGroup (CliffShrine 1.0).

Faults that remain: from the drop camera the roof's top area is the biggest single shape (a dark stepped square);
the lifted corners are a half-stud step, so they read close up and in the stop view, not at 165 studs; the base is
3 x 4, not square (the pond stone and rule 6 together), visible only in gyaw; the post is mostly hidden behind the
tray in gdrop, so the stand reads as tray plus base; the corner pillars are half-stud trims and vanish at 165 studs,
where the window reads as a yellow patch between the roof and the tray.

Axes: voxkit/Blender, X right, Y back (+Y = the pit side, where the camera is), Z up; origin = middle of the footprint
on the ground.
"""
import numpy as np

INDEX = 1
NAME = 'StoneLantern'
BOUNDS = ((-3, 3), (-3, 3), (0, 9))
SETUP = dict(collide=[], shadow=True, budget=600, meshes=6)
COLOURS = {}                    # existing ConfigB01 keys only

R15 = (1.5, 1.5, 1.0)           # a 3-across circle on the half-stud lattice: half-widths per half-stud row out from the axis

# heights (studs)
GROUND = (0.0, 0.5)             # rock ground row of the base
BASE = (0.0, 1.0)               # stoneDark, 3 (X) x 4 (Y)
POST = (1.0, 2.5)               # stone, 2 x 2
BRACKET = (2.5, 3.0)            # stoneDark, R15
TRAY = (3.0, 3.5)               # stoneLight, 4 x 4
LIGHT = (3.5, 6.0)              # glowNeon 2 x 2, with four 0.5 x 0.5 stone corner pillars
LINTEL = (6.0, 6.5)             # stone, 3 x 3
EAVE = (6.5, 7.5)               # roof, 5 x 5, the lower half of each 1 x 1 corner cut away
CROWN = (7.5, 8.0)              # roof, 3 x 3
FINIAL = (8.0, 8.5)             # stoneLight, 1 x 1

# half-widths (studs)
BASE_HW = (1.5, 2.0)            # X, Y: 1.5 keeps today's 0.5 to the Bridge pond stone; 2.0 makes the post step a whole stud
POST_HW = 1.0
TRAY_HW = 2.0                   # below z 6 nothing wider than 4: 1 stud of air to the Footbridge rails and the shrine plinth
LIGHT_HW = 1.0
FRAME_HW = 1.5                  # the pillars stand between LIGHT_HW and FRAME_HW at the light's corners
EAVE_HW = 2.5
CROWN_HW = 1.5
CORNER = 1.5                    # the eave's corners: |x| and |y| both beyond this


def outline(hw, X, Y):
    """a rounded outline on the half-stud lattice: half-row j = floor(2|Y|) spans |X| < hw[j]"""
    j = np.floor(2 * np.abs(Y)).astype(int)
    lim = np.zeros_like(X)
    for i, h in enumerate(hw):
        lim = np.where(j == i, h, lim)
    return np.abs(X) < lim


def build(g):
    X, Y, Z = g.X, g.Y, g.Z
    ax, ay = np.abs(X), np.abs(Y)

    def zb(z):
        return (Z > z[0]) & (Z < z[1])

    def sq(h):
        return (ax < h) & (ay < h)

    # the stand: base with its dark ground row, the post, the dark bracket under the tray, the lit tray
    base = (ax < BASE_HW[0]) & (ay < BASE_HW[1])
    g.paint(base & zb(BASE), 'stoneDark')
    g.paint(base & zb(GROUND), 'rock')
    g.paint(sq(POST_HW) & zb(POST), 'stone')
    g.paint(outline(R15, X, Y) & zb(BRACKET), 'stoneDark')
    g.paint(sq(TRAY_HW) & zb(TRAY), 'stoneLight')
    # the window: the light, its four corner pillars and the lintel
    g.paint(sq(LIGHT_HW) & zb(LIGHT), 'glowNeon', stud=False)
    pillars = (ax > LIGHT_HW) & (ay > LIGHT_HW) & sq(FRAME_HW)
    g.paint(pillars & zb(LIGHT), 'stone', stud=False)
    g.paint(sq(FRAME_HW) & zb(LINTEL), 'stone')
    # the roof: the notched eave (corners only in its upper half), the crown, the finial
    corners = (ax > CORNER) & (ay > CORNER)
    lower = (EAVE[0], (EAVE[0] + EAVE[1]) / 2)
    upper = ((EAVE[0] + EAVE[1]) / 2, EAVE[1])
    g.paint(sq(EAVE_HW) & ~corners & zb(lower), 'roof')
    g.paint(sq(EAVE_HW) & zb(upper), 'roof')
    g.paint(sq(CROWN_HW) & zb(CROWN), 'roof')
    g.paint(sq(0.5) & zb(FINIAL), 'stoneLight')
