"""CliffShrine (biome 1, Blossom Valley), set batch A (roofs and light), 2026-12-07. Scratch candidate for
props_b01/CliffShrine.py. Out dir: out/b01s/A/CliffShrine (views, sheets, anchor, kit, var/ drafts, tools/preview.py).

Replaces today's rows (an 18 x 8 x 4 stoneDark plinth, a 14 x 6 x 4 stone plinth, a 6 x 2 x 2 step slab, a stoneLight
base, an 8 x 6 x 4 wall box with a roof-colour door strip and a glowNeon lamp strip, two pagodaRoof slabs 12 x 7 and
8 x 5, a 5 x 1 gold bar), which read as a layer cake on a heavy plinth: the plinth was 8 of the 19 studs and two thirds
of the mass, the house a small box high up, the step a slab lying on the plinth, the roof two stacked slabs.

The idea: a tiny hokora (wayside shrine) told by four reads that hold at 165 studs: a pagoda roof much wider than the
house with lifted front corners (the signature), a pale stone house with a dark doorway framed by dark corner posts,
four steps up to the door, and gold at the top (finial) and at the door (offering). The stone and roof language is the
approved StoneLantern's: a dark ground row, pale stone, a thin dark plum band under a lit stepped roof whose ends step
up, a small stepped knob on top.

Form, x -9.5..9.5, y -4..4, z 0..19 (today's box 18 x 8 x 19; only the roof uses the 0.5 x allowance). The back
(y -4, half a stud in front of the cliff) and the top (z 19, under the cliff cap's overhang) are today's, exactly.
Symmetric about x. z in studs, +Y = the pit side:
  foot    z 0-1    rock, x +-8.5, y -4..0, and under the steps x +-3.5 to y 4: the dark ground row; 1 stud wider than
                   the podium at the sides (a dark ledge in gdrop and gstop), the lowest step at the front.
  podium  z 1-4    stone, x +-7.5, y -4..0: the stone base the house stands on; 2-stud terraces beside the house.
  steps   z 1-4    stoneLight, 7 wide (x +-3.5), projecting y 0..4: risers at y 4, 3, 2, 1, each 1 stud, treads 1 deep
                   (tops z 1 rock, 2, 3, 4). Story detail 2: the way up to the door, the brightest band in gdrop.
  house   z 4-12   stoneLight, 11 wide x 3 deep (y -4..-1). Rock posts 1 x 1 at the two front corners, full height:
                   the dark verticals that make it a building, joining the dark foot to the dark band.
  doorway z 4-9    3 wide x 5 tall, a 1-stud recess with a dark back (roof, plum), on the floor at the top of the
                   steps. Story detail 1.
  offering z 4-5   gold, 2 x 1 x 1 on the top step (y -1..0) in front of the door; half a stud of doorway shows on
                   each side, so the doorway reads as reaching the floor. Story detail 3.
  band    z 12-13  roof (plum), x +-7.5, y -4..2: the eave's dark underside row; it stops 2 studs short of the eave
                   ends, so the eave's bottom line steps up 1 stud at both ends (the lantern's notched band, scaled).
  eave    z 13-14  pagodaRoof, x +-9.5, y -4..2: 19 wide over an 11-wide house (4 over each side, 3 over the front).
  tips    z 14-15  pagodaRoof, 1 x 2 at the front corners (|x| 8.5-9.5, y 0..2): the upturned corners (horns in
                   gstop, gyaw, gthree).
  tiers   z 14-17  pagodaRoof: 13 wide to y 1, 11 wide to y 0, 9 wide to y -1 (the ridge), all to the back: a 3-stud
                   brim then 1-stud steps, a concave pagoda profile.
  finial  z 17-19  gold: 2 x 2 x 1 (y -3..-1) and 1 x 1 x 1 on it, on the ridge.
Silhouette across (widths): roof 19 (brim) over a house 11 over a podium 15 on a foot 17, steps 7: wide, narrow,
wide, the lantern's rhythm.

Value steps (Oklab L; deck capCalm 0.801): roof top pagodaRoof 0.761 (lit, saturated pink), band roof 0.429 (the
darkest, a 1-stud row under the eave, not the top), house stoneLight 0.903 with rock posts 0.551 and a roof-plum door
0.429, steps stoneLight 0.903, podium stone 0.816, foot rock 0.551; gold 0.834 at the top and the door. Rule 11
measured (anchor_check, --biome=1): 42.9% of the drop outline is anchor (rock 34.6%, roof 8.3%); the pink roof
edge (40.7%) is not.

Why pagodaRoof, not the lantern's trimDark: ConfigB01 `colors` names pagodaRoof "the cliff shrines' roofs", chosen
0.168 Oklab from the cliff wall (cliffDeep, L 0.604, which stands half a stud behind this prop). trimDark (L 0.530) is
the cliff's own hue 0.07 darker: the roof would melt into the wall behind it. Render round 1 showed both on the lawn:
the pink read clearer at 1:1 and the trimDark roof as a heavy dark lid. The lantern's roof language is kept in form.

Why these numbers (measured): the drop camera (37.6 degrees down) hides 3 x tan(37.6) = 2.31 studs of the house front
under the 3-stud front overhang, so the front shows up to z 9.69; the door top at 9 leaves a 0.7-stud strip of wall
above it (round 1, with the door to the eave's line, the plum door ran into the plum band as one dark T). The group:
ShrineGroup's StoneLanterns stand at x +-12, y 2 (roof x 9.5+ at z 6-7, tray 10+): below z 5 nothing passes |x| 9,
z 5-8 nothing passes 8.5; the roof starts at z 12, so it may be 19 wide. The steps stop at y 4 (not 4.5) for today's
FlowerPatch at (6, 8). Rule 6: every top step is whole studs (3% smooth, the door recess floor and trims).

Render rounds (4 of 6; sheets r1_sheet.jpg, r3_sheet.jpg, mine_vs_today.jpg; flat previews in prev/ between rounds):
  1  trimDark roof with 4 tiers, door 3 x 5 to z 9, against the same with pagodaRoof (var/pink.py): pink kept; the
     door ran into the band in gdrop.
  2  pink roof, plum band, door top 8: the T gone, but in gstop a 3 x 4 door low in a 7-tall wall, a 3-wide gold box
     at its foot, read as a hatch with a sill.
  3  house 4-12 with a 5-tall door, roof brim + 3 tiers (fewer pink stripes, less cake), offering 2 wide; against a
     rock tie-beam across the facade (var/beam.py): the beam showed only in gstop, as a thin line; dropped.
  4  tips 1 x 2 instead of 1 x 1: horns in gyaw and gthree, no speck in gdrop.
Tried in previews and dropped: gold ridge-end ornaments (a crown in gdrop); a rock sill row under the house (a picture
frame); a stoneLight coping on the podium (a cream frosting band); a lit doorway (glowNeon: a golden door, merged
with the gold offering) and a glow strip at the door top (a drawer handle); full-depth rock posts (dark side walls);
a 2 x 2 x 2 finial (a bottle); 2-wide tips (a raised box end).

Rules: 240 triangles (budget 1,200); 6 tone meshes (cap 7): rock, stone, stoneLight, roof, pagodaRoof, gold; no new
colours; no Neon (today's glowNeon lamp strip is dropped: the group's two lit StoneLanterns flank the shrine);
smooth top share 3%; one piece, nothing floats; nothing thin or see-through above z 1.6 (the doorway is a 1-stud
recess with a dark back; posts are flush corners of the house; tips are solid 1 x 2 x 1 on the eave); 3 story details
on +Y. CHECK OK; GROUPS OK (the A kit folder run, 62 pairs); ANCHOR OK 42.9%.

Faults that remain: the roof's upper tiers are a stepped pyramid of studded stripes, a stacked roof more than a curved
one, from the drop camera; the house's side walls and the 3-stud wall over the door (gstop) are plain; the offering
is 2 x 1 x 1, a gold fleck at 165 studs, and the lifted tips (1 stud) vanish there; the shrine has no light of its
own; its roof colour is the world's shrine pink, not the approved lantern's trimDark, so beside the lanterns it is the
one pink roof (by design, see above); under the game grade (+0.22 saturation) pagodaRoof will read hot pink.

Axes: voxkit/Blender, X right, Y back (+Y = the pit side, where the camera is), Z up; origin = middle of the footprint
on the ground.
"""
import numpy as np

INDEX = 1
NAME = 'CliffShrine'
BOUNDS = ((-10, 10), (-5, 5), (0, 20))
SETUP = dict(collide=[], shadow=True, budget=1200, meshes=7)
COLOURS = {}

BACK = -4.0                     # the back face, half a stud in front of the cliff (today's box, kept exactly)

# the stone podium and its steps
FOOT = 8.5, (0.0, 1.0)          # rock: half-width x, z; the dark ground row, 1 stud wider than the podium
POD = 7.5, 0.0, (1.0, 4.0)      # stone: half-width x, front y, z
STAIR_HW = 3.5                  # the steps: 7 wide, four 1-stud risers at y 4, 3, 2, 1 (the lowest is the ground row)
STAIR_FRONT = 4.0

# the house
BODY = 5.5, -1.0, (4.0, 12.0)   # stoneLight: half-width x, front y, z
POST = 4.5, 5.5, -2.0, -1.0     # rock posts at the front corners: |x| from, to; y from, to
DOOR_HW, DOOR_TOP = 1.5, 9.0    # the doorway: 3 wide, 5 tall, a 1-stud recess with a dark back
OFFER = (-1.0, 1.0, -1.0, 0.0, 4.0, 5.0)   # gold offering box on the top step, in front of the door

# the roof (z from, to)
EAVE_HW, EAVE_FRONT = 9.5, 2.0
ROOF, BAND_KEY = 'pagodaRoof', 'roof'
BAND = (12.0, 13.0)             # the eave's dark underside row, stopped at LIFT_HW so the ends show lifted
LIFT_HW = 7.5
EAVE = (13.0, 14.0)             # the eave's lit top
TIPS = 8.5, 0.0, (14.0, 15.0)   # the upturned front corners (|x| beyond, y beyond, z)
TIERS = [(14, 15, 6.5, 1.0), (15, 16, 5.5, 0.0), (16, 17, 4.5, -1.0)]   # z0, z1, half-width, front y
FINIAL = [(17, 18, 1.0, -3.0, -1.0), (18, 19, 0.5, -2.5, -1.5)]   # gold: z0, z1, half-width, y0, y1


def build(g):
    X, Y, Z = g.X, g.Y, g.Z
    ax = np.abs(X)

    def zb(z):
        return (Z > z[0]) & (Z < z[1])

    # podium: the dark foot, the stone block, the steps
    g.paint((ax < FOOT[0]) & (Y > BACK) & (Y < POD[1]) & zb(FOOT[1]), 'rock')
    g.paint((ax < POD[0]) & (Y > BACK) & (Y < POD[1]) & zb(POD[2]), 'stone')
    g.box(-STAIR_HW, STAIR_HW, POD[1], STAIR_FRONT, 0, 1, 'rock')
    for i in range(1, int(POD[2][1])):
        g.box(-STAIR_HW, STAIR_HW, POD[1], STAIR_FRONT - i, i, i + 1, 'stoneLight')
    # the house
    body = (ax < BODY[0]) & (Y > BACK) & (Y < BODY[1]) & zb(BODY[2])
    g.paint(body, 'stoneLight')
    g.paint(body & (ax > POST[0]) & (ax < POST[1]) & (Y > POST[2]) & (Y < POST[3]), 'rock')
    g.cut(-DOOR_HW, DOOR_HW, BODY[1] - 1, BODY[1], BODY[2][0], DOOR_TOP)
    g.box(-DOOR_HW, DOOR_HW, BODY[1] - 1.5, BODY[1] - 1, BODY[2][0], DOOR_TOP, 'roof')
    g.box(*OFFER, 'gold')
    # the roof
    eave = (ax < EAVE_HW) & (Y > BACK) & (Y < EAVE_FRONT)
    g.paint(eave & (ax < LIFT_HW) & zb(BAND), BAND_KEY)
    g.paint(eave & zb(EAVE), ROOF)
    g.paint(eave & (ax > TIPS[0]) & (Y > TIPS[1]) & zb(TIPS[2]), ROOF)
    for z0, z1, hw, fy in TIERS:
        g.paint((ax < hw) & (Y > BACK) & (Y < fy) & (Z > z0) & (Z < z1), ROOF)
    for z0, z1, hw, y0, y1 in FINIAL:
        g.paint((ax < hw) & (Y > y0) & (Y < y1) & (Z > z0) & (Z < z1), 'gold')
