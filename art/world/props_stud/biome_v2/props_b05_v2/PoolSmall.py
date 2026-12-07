"""PoolSmall, Sudsy Springs (biome 5): the final kit prop, hero of the PoolCorner group.

Fix pass 2 of the panel's winner. Pass 1 cleaned the rim (no bullnose notches, no pits, no lone cube) but turned the
suds into flat-topped stacked boxes and left a pale water disc that the dome's shadow cut into a crescent. This pass
keeps pass 1's clean rim and the panel's reasons for the winner (three value steps, the green ledgeShade anchor, the
suds signature) and rebuilds the suds as stepped domes whose side profile turns over, the water as one clearly blue,
saturated tone, the green waterline as one unbroken ring, and the paw with toes a whole stud wide.

Axes: voxkit/Blender, X right, Y back, Z up; the pit side (the camera) is +Y, so in the drop view +X shows on the
left. Origin: middle of the footprint on the ground (z 0). Box 16 x 16 x 6.5, round footprint, square corners empty
(group neighbours: stools at (14, 2) and (10, -9), a towel at (-12, 3)). The rim and every suds lobe are rule-7 discs
of whole-stud rows centred on a whole stud, so their edges seen from the top lie on the stud lattice; only the flat
water rings use the half-scale rows; heights step in half studs.

  value steps  light: softWhite rim, cap suds, poolWater ripple, glowNeon well (Oklab L 0.92-0.98)
               mid:   poolDeep water (L 0.79), the foamShade paw (L 0.86)
               dark:  ledgeShade ground row and waterline (L 0.71), the anchor
  primary      a hollow d16 drum, 3.5 tall: a 1-stud ledgeShade ground row (the anchor along the whole bottom edge
               of the drop view) and a studded softWhite wall up to one flat studded top band, unbroken all along
               the +Y half. The wall keeps the rule-7 d16 rows [8,8,8,7,7,6,5,3] (monotonic, symmetric): the 6-stud
               flats on the axes and the 1-stud steps are what the rule gives at this size
  waterline    a 1-stud studded ledgeShade ring flush with the rim top, round the d10 water. Its outer edge is the
               d10 grown by a stud in all 8 directions ([6,6,6,5,5,3]), so the ring is 4-connected all round; the
               rule-7 d12 left its stair corners touching only at a point, which the top view showed as green dashes
  water        solid and smooth, 0.5 under the rim top: poolDeep (this prop's key: a deeper teal, 12 degrees of hue
               from poolWater as rule 8's tone step allows, darker than poolWater) from d10 to d5; a 1-stud poolWater
               ripple crest (d5 to d3) standing 0.5 proud; a d3 glowNeon well in the middle, flush. Only the ripple
               crest's own half-stud shade touches the well: it stays a full disc in top and drop
  signature    one suds cluster along the back, four overlapping lobes (rule 14), all cap; on the +Y half only the
               low paw raft R on the front-right rim (the story, rule 17), most of the water left open to the camera:
               A, the big dome on the back rim: d8 to 5.0, d6 to 6.0, a 4-wide crown to 6.5. These are the steps of a
               d8 ball sunk half a stud, so the side profile turns over (tall foot, quick shoulders) and crests over
               the far rim in every pit-side silhouette. Its back half stands inside the wall's back flat; its crown
               is the back half of a 4 x 4, so its front riser is one straight bar (the d4's narrower front row left
               a centred U on top that read as a smile at 100 studs). A sits 1.5 studs behind the ripple, and the sun
               (from -Y) throws its shadow on the far water only.
               B, a small dome on A's left (+X) flank: d6 to 4.0, d4 to 5.0.
               R, the low paw raft on the pit-side rim, front right (-X, +Y), a d6 centred at (-5, 5) on the rim
               band, 1 stud proud of the water, clipped to the drum; and C, a d4 flank lobe on A's right foot.
               A holds 68 stud^3, over twice B (28 outside A) or R and C together (27)
  story        a 3 x 4-stud foamShade paw print flush on R's top: three toes of 2 x 2 cells (a whole stud each)
               over a 3 x 1.5-stud rounded pad, toes away from the camera (upright in the drop view), half a stud of
               cap round every edge, so no paw cell shows on a side
  note         glowNeon is a Neon part (biome_v2/b05.py types it so). poolDeep is a new key: agree it with the world
               chat before the biome's kit uses it (rule 8)
Colours: softWhite, ledgeShade, poolDeep, poolWater, glowNeon, cap, foamShade (7 tone meshes).
"""
import numpy as np

NAME = 'PoolSmall'
BOUNDS = ((-8, 8), (-8, 8), (0, 6.5))
SETUP = dict(collide=[], shadow=True, budget=2000, meshes=7)
COLOURS = {'poolDeep': (130, 205, 190, 'water')}   # hue 168, poolWater 156: a 12-degree tone step (rule 8)

# rule 7: whole-stud half-widths per row from the axis
D16 = [8, 8, 8, 7, 7, 6, 5, 3]
D10 = [5, 5, 4, 4, 2]
D8 = [4, 4, 3, 2]
D6 = [3, 3, 2]
D4 = [2, 1]
OPENING = [6, 6, 6, 5, 5, 3]   # the rim's inner edge: d10 grown by one stud in all 8 directions, so the waterline
                               # ring between it and the d10 water is one stud wide and 4-connected all round (the
                               # rule-7 d12 would leave its stair corners touching only at a point: green dashes)

RIM_TOP = 3.5          # rim top band and waterline
WATER = 3.0            # water surface, 0.5 under the rim top


def disc(g, cx, cy, prof, grain=1.0):
    """cells inside a round disc whose rows (grain thick, counted from the axis) have the given half-widths (in
    grain units); centre on the grain's lattice lines so the disc is symmetric"""
    dx = np.abs(g.X - cx)
    dy = np.abs(g.Y - cy)
    k = np.floor(dy / grain + 1e-9).astype(int)
    hw = np.zeros(g.X.shape)
    for i, h in enumerate(prof):
        hw[k == i] = h * grain
    return dx < hw


def zr(g, z0, z1):
    return (g.Z > z0) & (g.Z < z1)


def dome(g, cx, cy, tiers, foot):
    """a half-sunk suds dome of whole-stud discs: tiers [(profile, top)] stacked from the water up, each inset a
    stud, so the side profile turns over. All cap. Clipped to the drum's outline (`foot`)"""
    m = np.zeros(g.X.shape, bool)
    z0 = WATER
    for prof, z1 in tiers:
        m |= disc(g, cx, cy, prof) & zr(g, z0, z1)
        z0 = z1
    m &= foot
    g.paint(m, 'cap', stud=False)
    return m


PAW = ['..XX..',
       '..XX..',
       'XX..XX',
       'XX..XX',
       '......',
       '.XXXX.',
       'XXXXXX',
       '.XXXX.']      # half-stud cells, row 0 toward -Y: toes away from the camera, as a paw icon reads upright;
                      # three toes of 2 x 2 cells (a whole stud each) over a 3 x 1.5-stud rounded pad

# the suds cluster: (centre x, centre y, [(profile, top), ...]) per lobe, painted in this order
CROWN = [2, 2]         # A's crown, 4 wide: its front riser is one straight bar (the d4's narrower front row would
                       # leave a centred U-shaped riser on the dome's top, which reads as a smile)
LOBES = [(-5, 5, [(D6, 4.0)]),                            # R, the paw raft on the pit-side rim, front right, flat top
         (-3, -6, [(D4, 4.0)]),                           # C, a flank lobe on the big dome's right foot
         (5, -5, [(D6, 4.0), (D4, 5.0)]),                 # B, the small dome on the left (+X)
         (0, -8, [(D8, 5.0), (D6, 6.0), (CROWN, 6.5)])]   # A, the big dome on the back rim
PAW_AT = (-6.5, 3.0)   # the paw's -X, -Y corner: centred on R (3 x 4 studs round (-5, 5))


def build(g):
    foot = disc(g, 0, 0, D16)
    opening = disc(g, 0, 0, OPENING)
    pool = disc(g, 0, 0, D10)

    # ---- primary: the rim, a solid d16 drum (the water below its surface layer is hidden)
    g.paint(foot & zr(g, 0, 1), 'ledgeShade')                              # anchor ground row
    g.paint(foot & zr(g, 1, RIM_TOP), 'softWhite')                         # wall and the flat studded top band
    g.paint(opening & ~pool & zr(g, WATER - 0.5, RIM_TOP), 'ledgeShade')   # waterline, flush with the rim top
    g.clear(pool & zr(g, WATER, RIM_TOP))

    # ---- water: poolDeep from d10 to d5, a raised poolWater ripple crest d5-d3, the glowNeon well d3; the ripple
    # and well are rule-7 discs at half scale (rounder than whole-stud octagons, which read as a plus)
    g.paint(pool & zr(g, WATER - 0.5, WATER), 'poolDeep', stud=False)
    well = disc(g, 0, 0, D6, 0.5)                       # d3
    ripple = disc(g, 0, 0, D10, 0.5) & ~well            # d5 - d3, 4-connected
    g.paint(ripple & zr(g, WATER - 0.5, WATER + 0.5), 'poolWater', stud=False)
    g.paint(well & zr(g, WATER - 0.5, WATER), 'glowNeon', stud=False)

    # ---- signature: one suds cluster along the back, overlapping lobes (rule 14)
    for cx, cy, tiers in LOBES:
        dome(g, cx, cy, tiers, foot)

    # ---- story: the paw print flush on the raft's top, toes away from the camera, half a stud of cap round it
    occ = g.key > 0
    above = np.zeros_like(occ)
    above[:, :, :-1] = occ[:, :, 1:]
    surface = occ & ~above & zr(g, WATER + 0.5, WATER + 1.0)
    px0, py0 = PAW_AT[0] + 0.25, PAW_AT[1] + 0.25      # cell centre of the paw's row 0, column 0; rows run toward +Y
    for j, row in enumerate(PAW):
        for i, ch in enumerate(row):
            if ch != 'X':
                continue
            cell = (np.abs(g.X - (px0 + 0.5 * i)) < 0.2) & (np.abs(g.Y - (py0 + 0.5 * j)) < 0.2)
            g.paint(cell & surface, 'foamShade', stud=False)
