"""StoneLantern (biome 1, Blossom Valley), design round 1, designer A (angle: silhouette and shape language first),
2026-12-06, with the panel's polish round (see "Polish round" below). Scratch candidate for props_b01/StoneLantern.py.
Replaces the box stack of today's rows (a 3 x 3 base, a 1.4 post, a 3 x 3 tray, a 2.2 glowNeon box and a flat 4 x 4
roof slab with a cap), which reads as a table lamp or a mushroom. The unpolished winner is StoneLantern_b01_a.py.

The idea: a small Japanese stone lantern told by four stacked reads that survive at 165 studs: a stepped roof wider
than everything (the signature), a lit window framed in stone under it (the one warm accent), a pale tray under the
window, and a short stone stand. The light is no longer a glowing box (a bulb): it is a 2 x 2 light inside a stone
frame, so it reads as a lantern window from the drop camera and from the stop.

Form, 5 x 5 x 8.5 studs (the rows' box 4 x 4 x 8 plus the allowed 0.5), bottom to top, z in studs; symmetric about
X and Y except the base (see below):
  ground  z 0-0.5    rock, 3 across (X) by 4 deep (Y): the dark ground row (no shadows in this biome).
  base    z 0.5-1    stone, 3 x 4: a pale plinth top. Only 3 across because the Bridge group's pond stone stands
                     0.5 stud off the lantern's -X side below z 2 (today's gap); 4 deep so the step from the base to
                     the neck is a whole stud on the faces the camera sees (rule 6, see below).
  neck    z 1-2.5    rock, 2 x 2: the dark waist. It is painted dark (the darker row under the tray's overhang) so
                     that the pale tray and the pale base read as two masses with a gap between them at 1:1.
  tray    z 2.5-3    stoneLight, 4 x 4: the lit tray (chudai). It is the palest stone and frames the light from
                     the drop camera as a pale "U" round the window; its 1-stud rim round the light carries studs.
  light   z 3-5.5    glowNeon, 2 x 2, 2.5 tall, smooth: the only Neon. Four stone corner pillars (0.5 x 0.5,
                     half-stud trims, the cut-rule exception for this prop) stand at its corners, set 0.5 proud of
                     its faces, so every face is a lit window 2 wide in a frame 3 wide. Open on all four sides, so
                     the pit side (+Y) always shows the lit opening; nothing is see-through (the light fills the
                     frame, the recess between the pillars is 0.5 deep).
  lintel  z 5.5-6    stone, 3 x 3: the top of the window frame, so sill (tray), pillars and lintel close round the
                     light.
  band    z 6-6.5    roof, 5 x 5 less its four 1 x 1 corners: the eave's dark lower half and its underside, the dark
                     band under the lit roof. The corners are cut from it, so the eave's bottom line steps up 0.5 at
                     both ends of every side and the lifted corners show lit (trimDark) above the dark band.
  eave    z 6.5-7    trimDark, 5 x 5: the eave's lit upper half; its top ring is the roof top seen from the drop
                     camera.
  crown   z 7-7.5    trimDark, 3 x 3: the roof's upper step.
  knob    z 7.5-8.5  stoneLight, 1 x 1 x 1: the jewel knob (hoju), a cream block on the rose roof; it stands 1.5
                     above the eave top, so it clears the eave's back edge in the drop silhouette.
Silhouette front to back (widths): roof 5 (stepped 5 / 3 / 1), frame 3 round a light 2, tray 4, neck 2, base 3:
wide, narrow, wide, narrow, wide, the stone-lantern rhythm.

Value steps under the flat light (Oklab L; deck capCalm 0.80): the roof top trimDark 0.53 with the cream knob 0.90 on
it, the eave band roof 0.43 under it (the darkest value, a thin line now, not the top), the glow (Neon), the frame
stone 0.82, the tray 0.90 as the lit band, the neck rock 0.55, the base top stone 0.82 and the rock ground row 0.55:
light and dark alternate down the lantern (lit top, dark band, glow, pale tray, dark neck, pale base, dark foot).

Why these numbers (measured): rule 6 allows at most 15% of the top area smooth, and every half-stud step on a top
face is smooth. So the steps that face up are whole studs: roof 5 -> crown 3 -> knob 1, tray 4 round the light 2,
base 4 deep round the neck 2. The only smooth tops are the base's two 0.5 side strips and the tray cells the corner
pillars break (11% in all). A 3-wide light box on a 4-wide tray (a 0.5 rim) was 32%; a 5-wide tray hit the
Footbridge rails and the CliffShrine plinth (below z 6 the lantern may be only 4 across to keep 1 stud of air).
The glow seen from the drop camera is set by the eave's front bottom edge: 37.6 degrees down over a 1.5-stud
overhang hides the top 1.16 studs of the light's front face, so the eave bottom stays 3.0 above the light's bottom
(1.85 studs of glow in gdrop, as before the polish). Every 0.5 the eave comes down costs 0.5 of that glow.

Design round (6 render rounds; wrappers and sheets in out/b01r1/lantern_a; var/lantern_draft_options.py is the
draft with every option, r3-r6 run against it):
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

Polish round (2026-12-06, 4 render rounds; variants, sheets and pixel crops in out/b01r1/lantern_polish, the
variants run against var/polish_draft.py). A blind panel (player, art director, brick builder) ranked this design
first and would ship it; their shared polish list:
  1  roof value: the plum roof was the darkest thing on top and sat sour in the pink garden. Now the eave's upper
     half and the crown are trimDark (rose) and only the eave's lower half and underside stay roof (plum): a thin
     dark band under a lit top. The literal option (the whole 1-stud eave plum, only the crown rose, r1d) kept a dark
     16-stud ring as the biggest top shape. To stay at 6 tone meshes, stoneDark is dropped: rock now holds both the
     ground row and the neck.
  2  knob: was 1 x 1 x 0.5, 1.0 above the eave top, so its top lay below the eave's back edge in the drop silhouette
     (a 6 px bump in the 720 px sil). Now 1 x 1 x 1 cream on the crown, 1.5 above the eave top: a 70 x 33 px tab in
     the sil, a cream block 1 stud wide at gfar165. The whole roof came down 0.5 to pay for it (top kept at 8.5). A
     1 x 1 x 1.5 knob on a 0.5 neck (2.5 above the eave) would need the roof 0.5 lower again, which costs 0.5 of the
     glow or of the stand.
  3  waist: a pinch in the drop silhouette is not possible here: with a 4-deep tray and a 4-deep base the tray's
     bottom must stand 3.1 studs above the base top before the base's back edge drops below the tray's front edge
     on screen. So the waist is told by value: the old stoneDark bracket and stone post became one dark 2 x 2 neck
     between the pale tray and a pale stone base top, which separates tray and base in the 1:1 insets. The neck is
     not longer: the stand is 1.5 from base top to tray (the old one 2.0 including the bracket), the 0.5 went to the
     knob. Tried: a 2.0 neck with the light 0.5 shorter (r2e, r4d: the clearest waist, but the gdrop glow fell by a
     third and the window became a slot); a 0.5 base with a 2.0 neck, stone (r1a, r2a: the post read as the base
     block, tray and base merged at 1:1) or dark (r4b, r4e: tray and base separate, but neck and base read as one
     dark block).
  4  lifted corners: the step stays 0.5 (a 1-stud step needs the eave 0.5 thicker, so 0.5 off the glow or the
     stand); it now reads by value too, lit corners against the dark band in gdrop. Tried: the corner blocks kicked
     0.5 above the eave top (r1b: upturned ends in gstop and gthree, but battlements in gdrop and a crown of five tabs
     in the sil, as in design round 5) and a 2-stud band with 1.5-stud corners (r2a: read as a dark box under a lit
     lid).
  5  side studs: the eave rim's sides are now smooth because the rim is two half-stud rows of two keys (a face must
     be a whole number of studs to carry studs). Studs on the rim would need a 1-stud single-key rim, which brings
     back the dark top (r1d). The base's sides were already half-stud rows. The neck and the knob keep the kit's
     studs on their sides.
  6  1-stud corner posts and more glow: skipped (no change gave both).

Rules: rule 2 pivot bottom middle, box 5 x 5 x 8.5 (0.5 over the rows' box each way); rule 5 parts 1 stud or more
except the pillars (0.5, trims of the window frame); rule 6 smooth top share 11%; rule 9 pale keys (stoneLight,
stone) get no lighter tone, shades go down, rock ground row; rule 10 six tone meshes (cap 6: rock, stone,
stoneLight, glowNeon, roof, trimDark), Neon on the light only; rule 11 the roof is the anchor along the top of the
outline; rule 17 the lit window faces the pit (+Y); rule 19 nothing thin or see-through above z 1.6 except the light
box inside the roof line; budget 600 tris (220). Groups: GROUPS OK (9 groups, 40 pairs); the tightest gaps are
Bridge (pond stone 0.5, today's 0.5; Footbridge 1.0) and ShrineGroup (CliffShrine 1.0). Below z 2 nothing passes
|x| 1.5, from z 2 to 6 nothing passes |x| 2; only the roof (z 6 up) is 5 x 5.

Faults that remain: the drop silhouette is still a bell (the neck cannot show in it, see polish 3), and in gyaw the
tray and the base read as two stacked plates with a dark gap; the lifted corners are a half-stud step, so they read
close up and by value, not at 165 studs; the roof top (trimDark, L 0.53) is lighter than before but still darker than
the lawn; the base is 3 x 4, not square (the pond stone and rule 6 together), visible only in gyaw; the corner
pillars are half-stud trims and vanish at 165 studs, where the window reads as a yellow patch between the roof and
the tray; the knob and neck keep studs on their sides (the kit's convention), so close up the knob reads as a 1 x 1
brick.

Axes: voxkit/Blender, X right, Y back (+Y = the pit side, where the camera is), Z up; origin = middle of the footprint
on the ground.
"""
import numpy as np

INDEX = 1
NAME = 'StoneLantern'
BOUNDS = ((-3, 3), (-3, 3), (0, 9))
SETUP = dict(collide=[], shadow=True, budget=600, meshes=6)
COLOURS = {}                    # existing ConfigB01 keys only

# heights (studs)
GROUND = (0.0, 0.5)             # rock, 3 (X) x 4 (Y): the dark ground row
BASE = (0.5, 1.0)               # stone, 3 x 4: the pale plinth top
NECK = (1.0, 2.5)               # rock, 2 x 2: the dark waist
TRAY = (2.5, 3.0)               # stoneLight, 4 x 4
LIGHT = (3.0, 5.5)              # glowNeon 2 x 2, with four 0.5 x 0.5 stone corner pillars
LINTEL = (5.5, 6.0)             # stone, 3 x 3
BAND = (6.0, 6.5)               # roof, 5 x 5 less the 1 x 1 corners: the eave's dark lower half
EAVE = (6.5, 7.0)               # trimDark, 5 x 5: the eave's lit upper half
CROWN = (7.0, 7.5)              # trimDark, 3 x 3
KNOB = (7.5, 8.5)               # stoneLight, 1 x 1 x 1

# half-widths (studs)
BASE_HW = (1.5, 2.0)            # X, Y: 1.5 keeps today's 0.5 to the Bridge pond stone; 2.0 makes the neck step a whole stud
NECK_HW = 1.0
TRAY_HW = 2.0                   # below z 6 nothing wider than 4: 1 stud of air to the Footbridge rails and the shrine plinth
LIGHT_HW = 1.0
FRAME_HW = 1.5                  # the pillars stand between LIGHT_HW and FRAME_HW at the light's corners
EAVE_HW = 2.5
CROWN_HW = 1.5
CORNER = 1.5                    # the eave's corners: |x| and |y| both beyond this
KNOB_HW = 0.5


def build(g):
    X, Y, Z = g.X, g.Y, g.Z
    ax, ay = np.abs(X), np.abs(Y)

    def zb(z):
        return (Z > z[0]) & (Z < z[1])

    def sq(h):
        return (ax < h) & (ay < h)

    # the stand: the rock ground row, the pale base top, the dark neck, the lit tray
    base = (ax < BASE_HW[0]) & (ay < BASE_HW[1])
    g.paint(base & zb(GROUND), 'rock')
    g.paint(base & zb(BASE), 'stone')
    g.paint(sq(NECK_HW) & zb(NECK), 'rock')
    g.paint(sq(TRAY_HW) & zb(TRAY), 'stoneLight')
    # the window: the light, its four corner pillars and the lintel
    g.paint(sq(LIGHT_HW) & zb(LIGHT), 'glowNeon', stud=False)
    pillars = (ax > LIGHT_HW) & (ay > LIGHT_HW) & sq(FRAME_HW)
    g.paint(pillars & zb(LIGHT), 'stone', stud=False)
    g.paint(sq(FRAME_HW) & zb(LINTEL), 'stone')
    # the roof: the dark band (corners cut, so they show lifted), the lit eave top, the crown, the knob
    roof = sq(EAVE_HW)
    corners = roof & (ax > CORNER) & (ay > CORNER)
    g.paint(roof & ~corners & zb(BAND), 'roof')
    g.paint(roof & zb(EAVE), 'trimDark')
    g.paint(sq(CROWN_HW) & zb(CROWN), 'trimDark')
    g.paint(sq(KNOB_HW) & zb(KNOB), 'stoneLight')
