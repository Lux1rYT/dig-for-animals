"""CliffShrine (biome 1, Blossom Valley), set batch A (roofs and light), 2026-12-07; fix round 1 2026-12-08 (after the
blind vote: 3-0 over today's, 8-4 from every judge). Scratch candidate for props_b01/CliffShrine.py. Out dir:
out/b01s/A/CliffShrine (views, sheets, anchor, kit, cliff/ contrast renders, var/ drafts, tools/).

Replaces today's rows (an 18 x 8 x 4 stoneDark plinth, a 14 x 6 x 4 stone plinth, a 6 x 2 x 2 step slab, a stoneLight
base, an 8 x 6 x 4 wall box with a roof-colour door strip and a glowNeon lamp strip, two pagodaRoof slabs 12 x 7 and
8 x 5, a 5 x 1 gold bar), which read as a layer cake on a heavy plinth: the plinth was 8 of the 19 studs and two thirds
of the mass, the house a small box high up, the step a slab lying on the plinth, the roof two stacked slabs.

The idea: a tiny hokora (wayside shrine) told by four reads that hold at 165 studs: a pagoda roof much wider than the
house with lifted front corners (the signature), a pale stone house with a dark doorway framed by dark corner posts,
four steps up to the door, and gold at the top (finial) and at the door (offering box). The stone and roof language is
the approved StoneLantern's: a dark ground row, pale stone, a thin dark plum band under a lit stepped roof whose ends
step up, a stepped knob on top. The roof's colours are the approved BlossomTreeM's and Planter's pair (body, lit top).

Form, x -9.5..9.5, y -4..4, z 0..19 (today's box 18 x 8 x 19; only the roof uses the 0.5 x allowance). The back
(y -4, half a stud in front of the cliff) and the top (z 19, under the cliff cap's overhang) are today's, exactly.
Symmetric about x. z in studs, +Y = the pit side:
  foot     z 0-1    rock, x +-8.5, y -4..0, and under the steps x +-3.5 to y 4: the dark ground row; 1 stud wider
                    than the podium at the sides (a dark ledge in gdrop and gstop), the lowest step at the front.
  podium   z 1-4    stone, x +-7.5, y -4..0: the stone base the house stands on; 2-stud terraces beside the house.
  steps    z 1-4    stoneLight, 7 wide (x +-3.5), projecting y 0..4: risers at y 4, 3, 2, 1, each 1 stud, treads 1
                    deep (tops z 1 rock, 2, 3, 4). Story detail 2: the way up to the door, the brightest band in gdrop.
  house    z 4-12   stoneLight, 11 wide x 3 deep (y -4..-1). Rock posts 1 x 1 at the two front corners, full height:
                    the dark verticals that make it a building, joining the dark foot to the dark band.
  doorway  z 4-9    3 wide x 5 tall, a 1-stud recess with a dark back (roof, plum), on the floor at the top of the
                    steps. Story detail 1.
  offering z 4-6    gold box 3 x 1 x 2 (x +-1.5) on the top step's tread (y 0..1), its front on the step's front edge,
                    1 stud clear of the door (the stone landing y -1..0 between); a dark slot (roof plum) 2 x 0.5 x 0.5
                    flush in the front half of its top (x +-1, y 0.5..1, z 5.5..6): a saisen-bako, open-mouthed
                    from the drop camera, a notch at the top of its face from gstop. Story detail 3.
  band     z 12-13  roof (plum), x +-7.5, y -4..2: the eave's dark underside row; it stops 2 studs short of the eave
                    ends, so the eave's bottom line steps up 1 stud at both ends (the lantern's notched band, scaled).
  eave     z 13-14  x +-9.5, y -4..2: 19 wide over an 11-wide house (4 over each side, 3 over the front).
  tips     z 14-16  1 x 2 x 2 at the front corners (|x| 8.5-9.5, y 0..2): the upturned corners, 2 studs above the eave.
  tiers    z 14-16  13 wide to y 1, then 9 wide to y 0 (the ridge, 9 x 4), both to the back: a 3-stud brim, a 2-stud
                    side step and 1-stud front steps. Each tier is one continuous step (no centre spine).
  finial   z 16-19  gold, stepped 3 x 3 x 1 (y -4..-1), 2 x 2 x 1 (y -4..-2), 1 x 1 x 1 (y -3.5..-2.5): 3 studs tall,
                    at the back of the ridge (why: see "the spine" below).
  roof colours      blossomA (the body: the eave's lower half, the risers' lower halves, the tips' sides) and blossomC
                    (the lit top row: the top half-stud of every roof cell open to the sky, i.e. every tier top, the
                    eave top and the tips' tops), over the plum band. The approved tree's and planter's own pair.
Silhouette across (widths): roof 19 (brim) over a house 11 over a podium 15 on a foot 17, steps 7: wide, narrow,
wide, the lantern's rhythm.

Value steps (Oklab L; deck capCalm 0.801): roof lit top blossomC 0.860, roof body blossomA 0.774, band roof 0.429 (the
darkest, a 1-stud row under the eave, not the top), house stoneLight 0.903 with rock posts 0.551 and a roof-plum door
0.429, steps stoneLight 0.903, podium stone 0.816, foot rock 0.551; gold 0.834 at the top and the door. Rule 11
measured (anchor_check, --biome=1): 41.8% of the drop outline is anchor (rock 33.8%, roof 8.1%); the pink roof edge
is not (both pinks are within 0.08 L of the deck).

The roof colour (fix round 1). All three judges named the round-4 roof (pagodaRoof, HSV S 0.49 as a key) the loudest
colour in the set, about twice the approved blossom pinks. The roof is now the approved BlossomTreeM/Planter pair, no
new keys, and pagodaRoof is no longer used. It still has to stand off the cliff wall (cliffDeep, which stands half a
stud behind the prop), which was the reason for pagodaRoof. Measured in renders: tools/cliff_view.py renders the views.py
biome-1 game light with a studded cliffDeep wall at y -4.5 plus a flat-ID pass; tools/cliff_stats.py masks each key and
compares its median lit colour with the wall's (rendered (148, 77, 92), L 0.511). Roof by area, Oklab dE from the wall
and HSV S (sheet cliff_contrast.jpg; stats in cliff/stats_CliffShrine.json):
                         gdrop         gstop         gthree        gfar165
  round 4 (pagodaRoof)   0.209 / 0.48  0.137 / 0.53  0.143 / 0.51  0.215 / 0.50
  F1 (blossomA + lip)    0.249 / 0.40  0.137 / 0.44  0.141 / 0.42  0.235 / 0.40
  final (blossomA + C)   0.302 / 0.28  0.167 / 0.36  0.253 / 0.30  0.289 / 0.28
Per key in the final gdrop: blossomC tops dE 0.342 (dL +0.340, S 0.25), blossomA risers dE 0.136 (dL +0.133, S 0.42).
The approved BlossomTreeM in the same gdrop: S 0.33 by area (blossomC 0.25, blossomA 0.42, blossomB 0.69). As keys,
unlit: blossomC 0.260 from cliffDeep, blossomA 0.172, pagodaRoof 0.168. So the roof now stands off the wall more in every
view than the voted one, by lightness, and its saturation is the tree's.

The spine (fix round 1). The 1-stud "spine" down the roof's centre in the grey, top and drop views was the round-4
finial's cast shadow: those views have a sun travelling toward (0.206, 0.623, -0.754), so a part's shadow runs
0.826 stud toward +Y per stud of height and fell from the finial (front y -1, top z 19) down every tier. The tiers
themselves were continuous. The finial now stands at the back of the ridge: its shadow reaches y -0.17 (the 3 x 3),
-0.35 (the 2 x 2) and -0.02 (the tip) on the ridge, whose front is y 0, so no shadow crosses a tier line. A 3-tall
finial under the z 19 top needs z 16-19, so the roof has two tiers above the eave (the round-4 11-wide middle tier is
gone; the 13 and 9 widths stay, so the outline is the voted one).

Why these numbers (measured): the drop camera (37.6 degrees down) hides 3 x tan(37.6) = 2.31 studs of the house front
under the 3-stud front overhang, so the front shows up to z 9.69; the door top at 9 leaves a 0.7-stud strip of wall
above it (round 1, with the door to the eave's line, the plum door ran into the plum band as one dark T). The group:
ShrineGroup's StoneLanterns stand at x +-12, y 2 (roof x 9.5+ at z 6-7, tray 10+): below z 5 nothing passes |x| 9,
z 5-8 nothing passes 8.5; the roof starts at z 12, so it may be 19 wide. The steps stop at y 4 (not 4.5) for today's
FlowerPatch at (6, 8). Rule 6: every top step is whole studs (4% smooth: the door recess floor, the slot and trims).

Render rounds (design 4 of 6, fix round 3 of 3; sheets r1_sheet.jpg, r3_sheet.jpg, views_r4/mine_vs_today_r4.jpg,
mine_vs_today.jpg, cliff_contrast.jpg; flat previews in prev/ between rounds):
  1  trimDark roof with 4 tiers, door 3 x 5 to z 9, against the same with pagodaRoof (var/pink.py): pink kept; the
     door ran into the band in gdrop.
  2  pink roof, plum band, door top 8: the T gone, but in gstop a 3 x 4 door low in a 7-tall wall, a 3-wide gold box
     at its foot, read as a hatch with a sill.
  3  house 4-12 with a 5-tall door, roof brim + 3 tiers (fewer pink stripes, less cake), offering 2 wide; against a
     rock tie-beam across the facade (var/beam.py): the beam showed only in gstop, as a thin line; dropped.
  4  tips 1 x 2 instead of 1 x 1: horns in gyaw and gthree, no speck in gdrop. Voted (var/r4_voted.py).
  F1 blossomA roof with pagodaRoof kept on the eave's lower half (var/f1_blossomA.py), tips 2 tall, the stepped finial
     at the back of the ridge, the 3 x 1 x 2 slotted box: spine gone, roof softer but S 0.40, above the tree's 0.33.
  F2 blossomC lit top on a blossomA body (var/fTopC.py), cliff view only: S 0.28, wall contrast up; kept.
  F3 the final: all views, the cliff view against round 4 and F1, ANCHOR.
Tried in previews and dropped: gold ridge-end ornaments (a crown in gdrop); a rock sill row under the house (a picture
frame); a stoneLight coping on the podium (a cream frosting band); a lit doorway (glowNeon: a golden door, merged
with the gold offering) and a glow strip at the door top (a drawer handle); full-depth rock posts (dark side walls);
a 2 x 2 x 2 finial (a bottle; again in the fix round as 2 x 2 x 2 + 1 x 1 x 1, var/fFc.py); 2-wide tips (a raised box
end); pagodaRoof on every riser's lower half (var/fA.py: hot/soft half-stud candy stripes in gstop); a 2-wide box
(var/fO4.py) and a 1.5-deep box with an inset slot (var/fO2.py: a plain block face-on).

Rules: 322 triangles (budget 1,200); 7 tone meshes (cap 7): rock, stone, stoneLight, roof, gold, blossomA, blossomC;
no new colours; no Neon (today's glowNeon lamp strip is dropped: the group's two lit StoneLanterns flank the shrine);
smooth top share 4%; one piece, nothing floats; nothing thin or see-through above z 1.6 (the doorway is a 1-stud
recess with a dark back; posts are flush corners of the house; tips are solid 1 x 2 x 2 on the eave); 3 story details
on +Y. CHECK OK; GROUPS OK (the A kit folder run, 62 pairs; shrine to StoneLantern 2.00, to FlowerPatch 1.28 and
2.61); ANCHOR OK 41.8%.

Faults that remain: the offering box is exactly the door's width, so face-on (gdrop, gstop) it covers the door's
lowest 1-2 studs and the door reads 3 x 3.5 over a gold box; the 1-stud gap shows only in gyaw and gthree. Each roof
riser is two half-stud bands (blossomA under the blossomC top row), so the eave edge in gstop is thin pale/mid stripes
and the risers carry no studs. The pale roof top (L 0.86) is close to the deck (0.80) in value and stands off the lawn
by hue only (it stands off the cliff wall by 0.30). pagodaRoof, the key ConfigB01 names for the shrine roofs, is no
longer used. The finial is set back to the cliff side of the ridge, a stepped block leaning back in gthree. The 2-tall
tips read as upright posts (a tray's ends) in gstop rather than curved horns. The house's side walls and the wall over
the door are plain; the shrine has no light of its own. Under the game grade (+0.22 saturation) the roof will read
somewhat pinker than these renders.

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
OFFER = 1.5, (0.0, 1.0), (4.0, 6.0)        # gold offering box: half-width x, y, z (3 x 1 x 2 on the top step's tread)
SLOT = 1.0, (0.5, 1.0), (5.5, 6.0)         # its dark slot (roof plum), flush in the box top: half-width x, y, z

# the roof (z from, to)
EAVE_HW, EAVE_FRONT = 9.5, 2.0
ROOF, TOP, BAND_KEY = 'blossomA', 'blossomC', 'roof'   # roof body, its lit top row (the approved tree's pair), band
BAND = (12.0, 13.0)             # the eave's dark underside row, stopped at LIFT_HW so the ends show lifted
LIFT_HW = 7.5
EAVE = (13.0, 14.0)             # the eave
TIPS = 8.5, 0.0, (14.0, 16.0)   # the upturned front corners (|x| beyond, y beyond, z)
TIERS = [(14, 15, 6.5, 1.0), (15, 16, 4.5, 0.0)]   # z0, z1, half-width, front y
FINIAL = [(16, 17, 1.5, -4.0, -1.0), (17, 18, 1.0, -4.0, -2.0), (18, 19, 0.5, -3.5, -2.5)]   # gold: z0, z1, half-width, y0, y1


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
    g.box(-OFFER[0], OFFER[0], *OFFER[1], *OFFER[2], 'gold')
    if SLOT:
        g.box(-SLOT[0], SLOT[0], *SLOT[1], *SLOT[2], BAND_KEY)
    # the roof
    eave = (ax < EAVE_HW) & (Y > BACK) & (Y < EAVE_FRONT)
    g.paint(eave & (ax < LIFT_HW) & zb(BAND), BAND_KEY)
    g.paint(eave & zb(EAVE), ROOF)
    g.paint(eave & (ax > TIPS[0]) & (Y > TIPS[1]) & zb(TIPS[2]), ROOF)
    for z0, z1, hw, fy in TIERS:
        g.paint((ax < hw) & (Y > BACK) & (Y < fy) & (Z > z0) & (Z < z1), ROOF)
    for z0, z1, hw, y0, y1 in FINIAL:
        g.paint((ax < hw) & (Y > y0) & (Y < y1) & (Z > z0) & (Z < z1), 'gold')
    # the lit top row: every roof cell open to the sky (the top half of each tier, the eave and the tips)
    roof = g.key == g.k(ROOF)
    open_above = np.ones_like(roof)
    open_above[:, :, :-1] = g.key[:, :, 1:] == 0
    g.paint(roof & open_above, TOP)
