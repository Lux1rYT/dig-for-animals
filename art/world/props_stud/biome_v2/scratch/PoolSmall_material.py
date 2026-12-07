"""PoolSmall, Sudsy Springs (biome 5), variant "material": value and colour structure first.

Design (Blender axes, pit side +Y, origin = middle of the footprint on the ground):
  value steps  light: softWhite rim, cap foam and bubbles, poolWater ripple, glowNeon well (L 0.92-0.98)
               mid:   poolDeep water, foamShade undersides (L 0.82-0.86)
               dark:  ledgeShade ground row and waterline (L 0.71), the anchor
  primary      a hollow chunky rim, d16 outside, d12 inside, 3.5 tall: a 1-stud ledgeShade ground row (anchor along
               the whole bottom edge of the drop view), a studded softWhite wall, a bullnose top (outer stud ring
               0.5 lower than the inner top band), both studded
  water        solid, 0.5 under the rim top, behind a 1-stud studded ledgeShade waterline ring; poolDeep (new key,
               the shade of poolWater 11 degrees toward violet, L 0.82: the mid step) fills the pool, a 1-stud
               poolWater ripple ring (d6-d8) is raised 0.5, and a d4 glowNeon well in the middle is raised 0.5
  signature    a cluster of three half-sunk foam bubbles (d6, d4, and d3 for the d2.5 slot: 2.5 across came out as a
               cube) at the back, breaking the far rim's outline in the drop view; cap with a foamShade lower band
               (rule 9) and two stretched foam collars where they meet the water
  story        a 3-lobe foam raft on the pit side with a 3 x 3-stud foamShade paw print stamped flush on it (toes
               away from the camera; a recessed print and a 2.5-stud one both read as a face), and two small bubbles
               escaped onto the deck at the rim's foot (loose ground bits in the free +X +Y corner)
  foam blobs   raft + 2 lobes + 2 collars + 2 ground bubbles = 7, thickest on +Y
  note         glowNeon is 'plastic' in the base palette, so views.py renders it unlit; it glows only as Neon in Studio
Colours: softWhite, ledgeShade, poolDeep, poolWater, glowNeon, cap, foamShade (7 tone meshes).
"""
import math
import numpy as np

NAME = 'PoolSmall'
BOUNDS = ((-8, 8), (-8, 8), (0, 6.5))
SETUP = dict(collide=[], shadow=True, budget=2000, meshes=7)
COLOURS = {'poolDeep': (163, 207, 197, 'water')}

# r^2 thresholds on the whole-stud lattice that give rule 7's half-width tables
D4, D6, D8, D10, D12, D14, D16 = 3.5, 10, 16, 25.5, 34, 52, 63
RIM_TOP = 3.5          # inner top band
STEP_TOP = 3.0         # outer stud ring (bullnose step)
WATER = 3.0            # water surface, 0.5 under the rim top
G = (1, 1, 0.5)        # whole studs across, half studs up
F = 0.5                # fine grain for the smooth foam


def r2(X, Y, cx=0.0, cy=0.0):
    return (X - cx) ** 2 + (Y - cy) ** 2


def foam_tone(under):
    """cap above `under`, foamShade below (the shade row of a smooth mass)"""
    def f(X, Y, Z):
        return np.where(Z < under, 'foamShade', 'cap')
    return f


def bubble(g, cx, cy, cz, rad, band, base=WATER):
    """a half-sunk foam ball: only the part above `base` (the water, or the deck), foamShade up to `band` above it"""
    def fn(X, Y, Z):
        return (r2(X, Y, cx, cy) + (Z - cz) ** 2 < rad * rad) & (Z > base)
    g.shape(fn, foam_tone(base + band), grain=F, stud=False)


def foam(g, cx, cy, rx, ry, rz, seed, base=WATER):
    """a lumpy foam blob sitting on `base`: a foamShade bottom row, cap above"""
    g.blob(cx, cy, base, rx, ry, rz, foam_tone(base + 0.5), grain=F, lumpy=0.15, seed=seed, stud=False, flat=base)


def build(g):
    # ---- rim: solid d16 body (the water is solid too: everything under the surface is hidden)
    g.shape(lambda X, Y, Z: (r2(X, Y) < D16) & (Z < STEP_TOP), 'softWhite', grain=G)
    g.shape(lambda X, Y, Z: (r2(X, Y) < D16) & (Z < 1.0), 'ledgeShade', grain=G)          # anchor ground row
    g.shape(lambda X, Y, Z: (r2(X, Y) < D14) & (r2(X, Y) >= D12) & (Z > STEP_TOP) & (Z < RIM_TOP),
            'softWhite', grain=G)                                                          # inner top band

    # ---- water surface layer (0.5 thick on the solid body)
    def layer(lo, hi, z1=WATER):
        return lambda X, Y, Z: (r2(X, Y) >= lo) & (r2(X, Y) < hi) & (Z > WATER - 0.5) & (Z < z1)
    g.shape(layer(D10, D12), 'ledgeShade', grain=G)                                        # waterline ring
    g.shape(layer(0, D10), 'poolDeep', grain=G, stud=False)                                # the mid value step
    g.shape(layer(D6, D8, WATER + 0.5), 'poolWater', grain=G, stud=False)                 # ripple crest, raised
    g.shape(layer(0, D4, WATER + 0.5), 'glowNeon', grain=G, stud=False)                   # glowing well, raised

    # ---- signature: three half-sunk bubbles at the back
    bubble(g, 1.5, -4.25, 3.5, 3.0, 1.5)       # d6, lifted 0.5 so it still reads half-sunk from the pit side
    bubble(g, -2.75, -3.75, 3.0, 2.0, 1.0)     # d4
    bubble(g, 4.0, -1.5, 3.0, 1.55, 0.5)       # the d2.5 slot, 3 across (centred on a cell corner)
    # foam collars where the bubbles meet the water
    foam(g, -1.25, -1.75, 1.5, 0.8, 1.0, 3)       # hugs the d4 and d6 where they meet
    foam(g, 2.75, -1.25, 1.4, 0.8, 1.0, 7)        # hugs the d6 and d2.5

    # ---- story: the pit-side foam raft (3 lobes, about 1.0 / 0.6 / 0.3) with a paw print stamped on it
    rcx, rcy = -0.5, 4.0                # on cell corners, so the 6 x 6-cell paw centres on the raft
    raft = lambda X, Y, Z: ((np.abs((X - rcx) / 2.1) ** 3 + np.abs((Y - rcy) / 1.9) ** 3) < 1) & (Z > WATER) & (Z < WATER + 1.0)
    g.shape(raft, foam_tone(WATER + 0.5), grain=F, stud=False)
    foam(g, 1.85, 4.5, 1.1, 1.0, 1.0, 2)          # lobe 0.6, overlapping the raft
    foam(g, -2.85, 3.25, 0.9, 0.9, 1.0, 4)        # lobe 0.3
    paw = ['.X..X.',
           '.X..X.',
           'X....X',
           '..XX..',
           '.XXXX.',
           '.XXXX.']                    # toes away from the camera, as a paw icon reads
    px0, py0 = rcx - 1.25, rcy - 1.25   # cell centre of row 0, column 0; rows run toward +Y
    for j, row in enumerate(paw):
        for i, ch in enumerate(row):
            if ch != 'X':
                continue
            cell = (np.abs(g.X - (px0 + 0.5 * i)) < 0.2) & (np.abs(g.Y - (py0 + 0.5 * j)) < 0.2)
            g.paint(cell & (g.Z > WATER + 0.5) & (g.Z < WATER + 1.0) & (g.key > 0), 'foamShade', stud=False)

    # ---- two small bubbles escaped onto the deck at the rim's foot (loose ground bits, the signature's echo); the
    # square corner toward +X +Y is free of group neighbours
    bubble(g, 5.5, 5.0, 0.0, 1.55, 0.5, base=0.0)      # d3
    bubble(g, 6.5, 3.75, 0.0, 1.3, 0.5, base=0.0)      # 3 x 2.5
