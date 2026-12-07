"""PoolSmall, Sudsy Springs (biome 5): the final kit prop, hero of the PoolCorner group.

Built from the blind panel's winner (scratch/PoolSmall_material.py: three value steps, the stepped bullnose rim, the
legible paw) with the runners-up's best ideas (scratch/PoolSmall_silhouette.py: round balls from rule-7 layers on
the half-stud grid, foam that never hides the water; scratch/PoolSmall_story.py: the story on the diagonal opposite
the bubbles, a green waterline flush with the rim top) and the judges' critiques (clean concentric water instead of
a checker, the paw raft off the middle of the water, no lilac smear on the wall, more foam on the pit side).

Axes: voxkit/Blender, X right, Y back, Z up; the pit side (the camera) is +Y, so in the drop view +X shows on the
left. Origin: middle of the footprint on the ground (z 0). Box 16 x 16 x 6.5, round footprint, square corners empty
(group neighbours: stools at (14, 2) and (10, -9), a towel at (-12, 3)). No loose deck bubbles: the panel read the
winner's as a stain on the wall, and alone in the corner one is a stray bump in the drop silhouette; the rim's own
ledgeShade ground row grounds the prop.

  value steps  light: softWhite rim, cap foam and bubbles, poolWater ripple, glowNeon well (Oklab L 0.92-0.98)
               mid:   poolDeep water, foamShade undersides (L 0.82-0.86)
               dark:  ledgeShade ground row and waterline (L 0.71), the anchor
  primary      a hollow chunky rim, d16 outside, d12 inside, 3.5 tall: a 1-stud ledgeShade ground row (the anchor
               along the whole bottom edge of the drop view), a studded softWhite wall, and a bullnose top: an outer
               stud ring (d16 to d14) 0.5 lower than the inner studded top band (d14 to d12). d14 is [7,7,6,6,5,4,2],
               the rule-7 series continued, which keeps the outer ring 4-connected (no corner-only steps)
  waterline    a 1-stud studded ledgeShade ring (d12 to d10) flush with the rim top, so the white band and the green
               ring make one 2-stud top; the water sits 0.5 below it (rule 13)
  water        solid and smooth, three clean concentric steps: poolDeep (new key, poolWater shaded 11 degrees toward
               violet, L 0.82) 2 studs wide from d10 to d6; a 1-stud poolWater ripple crest (d6 to d4, 4-connected)
               standing 0.5 proud; a d4 glowNeon well in the middle, flush
  signature    three half-sunk suds balls at the back (d6 lifted 0.5 to the box top, d4, d3 for the d2.5 slot), each
               a stack of rule-7 discs at half scale (the d6 is the d12 rows on the half-stud grid), smooth; cap with
               a foamShade lower band on their sides only (no lilac specks on tops); the d6 crests over the far rim
               in every pit-side silhouette; two foam collars where they meet the water
  story        a 3-lobe foam raft at the front right (seen from the pit), on the diagonal opposite the balls, half on
               the rim and half on the water, flat-topped with a flush 3 x 3-stud foamShade paw print, toes away
               from the camera; a 3-lobe foam puff overflowing the front-left lip
  foam blobs   raft (3 lobes) + lip puff (3) + 2 water collars + 2 rim collars = 6 blobs, 10 lobes, thickest on +Y
  note         glowNeon is 'plastic' in the base palette, so views.py renders it unlit; it glows only as Neon in Studio
Colours: softWhite, ledgeShade, poolDeep, poolWater, glowNeon, cap, foamShade (7 tone meshes).
"""
import numpy as np

NAME = 'PoolSmall'
BOUNDS = ((-8, 8), (-8, 8), (0, 6.5))
SETUP = dict(collide=[], shadow=True, budget=2000, meshes=7)
COLOURS = {'poolDeep': (163, 207, 197, 'water')}

# rule 7: whole-stud half-widths per row from the axis
D16 = [8, 8, 8, 7, 7, 6, 5, 3]
D14 = [7, 7, 6, 6, 5, 4, 2]
D12 = [6, 6, 5, 5, 4, 2]
D10 = [5, 5, 4, 4, 2]
D8 = [4, 4, 3, 2]
D6 = [3, 3, 2]
D4 = [2, 1]
TABLE = {8: D16, 7: D14, 6: D12, 5: D10, 4: D8, 3: D6, 2: D4, 1: [1]}

RIM_TOP = 3.5          # inner top band and waterline
STEP_TOP = 3.0         # outer stud ring (the bullnose step)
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


def ball(g, cx, cy, zc, P, floor, band):
    """a half-sunk suds ball: P = half-widths (in half-stud cells) of the layers above the centre zc, each a rule-7
    disc at half scale; below zc the layers mirror down to `floor`. Cap, with foamShade on the cells below
    zc + band that have more ball above them (the side of the lower band, never a top)"""
    m = np.zeros(g.X.shape, bool)
    for i, hw in enumerate(P):
        d = disc(g, cx, cy, TABLE[hw], 0.5)
        m |= d & zr(g, zc + 0.5 * i, zc + 0.5 * (i + 1))
        if zc - 0.5 * (i + 1) >= floor - 1e-9:
            m |= d & zr(g, zc - 0.5 * (i + 1), zc - 0.5 * i)
    m &= g.Z > floor
    g.paint(m, 'cap', stud=False)
    above = np.zeros_like(m)
    above[:, :, :-1] = m[:, :, 1:]
    g.paint(m & above & (g.Z < zc + band), 'foamShade', stud=False)
    return m


def foam(g, lobes, seed, floor, shade=0.5, top=None, lumpy=0.12):
    """a soft foam mass from overlapping lumpy lobes [(cx, cy, cz, rx, ry, rz[, pz])] on the half-stud grid,
    sitting on `floor` (flat bottom), cut flat at `top` if given; pz above 2 flattens a lobe's top into a puck with
    a rounded edge (the raft that carries the paw). Cap, with a foamShade bottom row `shade` tall on its sides
    (cells with foam above them)"""
    def fn(X, Y, Z):
        m = np.zeros(X.shape, bool)
        for i, lb in enumerate(lobes):
            cx, cy, cz, rx, ry, rz = lb[:6]
            pz = lb[6] if len(lb) > 6 else 2.0
            d = ((X - cx) / rx) ** 2 + ((Y - cy) / ry) ** 2 + np.abs((Z - cz) / rz) ** pz
            n = np.sin(X * 1.7 + seed + i) * np.sin(Y * 1.3 + 2 * seed) if lumpy else 0
            m |= d < 1 + (lumpy if i else lumpy * 0.3) * n
        m &= Z > floor
        if top is not None:
            m &= Z < top
        return m
    m = g.shape(fn, 'cap', grain=0.5, stud=False)
    above = np.zeros_like(m)
    above[:, :, :-1] = m[:, :, 1:]
    g.paint(m & above & (g.Z < floor + shade), 'foamShade', stud=False)
    return m


PAW = ['.X..X.',
       '.X..X.',
       'X....X',
       '..XX..',
       '.XXXX.',
       '.XXXX.']      # row 0 toward -Y: toes away from the camera, as a paw icon reads upright


def build(g):
    foot = disc(g, 0, 0, D16)
    band = disc(g, 0, 0, D14)
    opening = disc(g, 0, 0, D12)
    pool = disc(g, 0, 0, D10)

    # ---- primary: the rim (solid; the water below its surface layer is hidden)
    g.paint(foot & zr(g, 0, 1), 'ledgeShade')                              # anchor ground row
    g.paint(foot & zr(g, 1, STEP_TOP), 'softWhite')                        # wall and outer stud ring
    g.paint(band & ~opening & zr(g, STEP_TOP, RIM_TOP), 'softWhite')       # inner top band (bullnose)
    g.paint(opening & ~pool & zr(g, WATER - 0.5, RIM_TOP), 'ledgeShade')   # waterline, flush with the rim top

    # ---- water: poolDeep from d10 to d6, a raised poolWater ripple crest d6-d4, the glowNeon well d4; the smooth
    # ring and well are rule-7 discs at half scale (rounder than whole-stud octagons, which read as a plus)
    g.paint(pool & zr(g, WATER - 0.5, WATER), 'poolDeep', stud=False)
    well = disc(g, 0, 0, D8, 0.5)                       # d4
    ripple = disc(g, 0, 0, D12, 0.5) & ~well            # d6 - d4, 4-connected
    g.paint(ripple & zr(g, WATER - 0.5, WATER + 0.5), 'poolWater', stud=False)
    g.paint(well & zr(g, WATER - 0.5, WATER), 'glowNeon', stud=False)

    # ---- signature: three half-sunk suds balls at the back, stepping down to the left (+X) as seen from the pit
    ball(g, 1.0, -5.0, 3.5, [6, 6, 5, 5, 4, 2], WATER, 1.0)     # d6, lifted 0.5: top 6.5, leans on the far rim
    ball(g, -3.0, -3.5, 3.0, [4, 4, 3, 2], WATER, 0.5)          # d4, top 5.0
    ball(g, 4.0, -1.5, 3.0, [3, 3, 2], WATER, 0.5)              # d3 (the d2.5 slot), top 4.5
    # collars where the balls meet the water and the rim (rule 16)
    foam(g, [(-1.25, -2.0, WATER, 1.5, 0.8, 0.9)], 3, WATER)    # between the d4 and the d6, on the water
    foam(g, [(2.75, -1.75, WATER, 1.3, 0.8, 0.9)], 7, WATER)    # between the d6 and the d3, on the water
    foam(g, [(5.5, -2.5, RIM_TOP, 0.9, 1.1, 0.8)], 4, RIM_TOP)  # the d3 against the left rim
    foam(g, [(-5.0, -4.5, RIM_TOP, 1.1, 0.9, 0.8)], 6, RIM_TOP)  # the d4 against the right rim

    # ---- story: the 3-lobe raft at the front right (-X +Y), half on the rim and half on the water, flat-topped
    rcx, rcy = -3.0, 4.5                # on a cell corner, so the 6 x 6-cell paw centres on it
    foam(g, [(rcx, rcy, WATER, 2.0, 1.9, 1.6, 6),        # main lobe 1.0, a flat puck
             (rcx - 2.0, rcy + 0.9, WATER, 1.1, 1.1, 1.2),   # lobe 0.6 over the rim
             (rcx + 2.0, rcy - 0.5, WATER, 0.8, 0.8, 0.9)],  # lobe 0.3 on the water
         2, WATER, top=4.5)
    occ = g.key > 0
    above = np.zeros_like(occ)
    above[:, :, :-1] = occ[:, :, 1:]
    surface = occ & ~above
    px0, py0 = rcx - 1.25, rcy - 1.25   # cell centre of row 0, column 0; rows run toward +Y
    for j, row in enumerate(PAW):
        for i, ch in enumerate(row):
            if ch != 'X':
                continue
            cell = (np.abs(g.X - (px0 + 0.5 * i)) < 0.2) & (np.abs(g.Y - (py0 + 0.5 * j)) < 0.2)
            g.paint(cell & surface & zr(g, 4.0, 4.5), 'foamShade', stud=False)

    # ---- a foam puff on the front-left lip (the suds overflowing toward the pit)
    foam(g, [(4.5, 5.0, STEP_TOP, 1.3, 1.2, 1.2),        # lobe 1.0
             (5.5, 3.5, STEP_TOP, 0.8, 0.8, 0.8),        # lobe 0.6
             (3.25, 6.25, STEP_TOP, 0.6, 0.6, 0.6)],     # lobe 0.3, toward the pit
         5, STEP_TOP)
