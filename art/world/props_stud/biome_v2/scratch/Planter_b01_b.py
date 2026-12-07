"""Planter (biome 1, Blossom Valley), design round 1, direction B (craft and story), 2026-12-06. Scratch candidate for
the kit's Planter (today: two stacked square stone boxes, a moss slab and a crossed-slab pink shrub with a white top,
which reads as a pink layer cake).

The idea: a real Japanese garden stone planter, built in bricks. An oval carved stone basin (foot, set-back body,
proud rim) holds dark soil and a full blossom shrub of four overlapping lobes; the shrub spills over the pit-side rim at
the front-right corner, and a few blossoms have fallen on the rim and the lawn. The basin is wider than it is tall and
its foot and rim both stand proud of the body, so it reads as a vessel, not as tiers stepping in.

Form, 8 x 7 x 7.5 studs (today 8 x 8 x 7.5; the depth is 7 so the +Y and -Y faces keep the TeaGarden lanterns' 1 stud),
bottom to top, z in studs. Plan shapes are ovals of whole-stud blocks (8 across in X on blocks [k, k+1], 7 deep in Y on
blocks [k - 0.5, k + 0.5]), so every visible top is whole studs:
  foot    z 0-1      the oval 8 x 7 (rows 4-6-8-8-8-6-4 across, y -3 .. 3): a 0.5 rock ground row (the dark line
                     that stands in for the shadow) under a 0.5 stoneLight band, the carved foot moulding.
  body    z 1-3.5    a true ellipse 7.5 x 6.5 on the half-stud lattice, half a stud inside the foot and the rim,
                     stoneDark, smooth sides; its top row z 3-3.5 is rock: the painted shadow under the rim's overhang.
  rim     z 3.5-4.5  the oval 8 x 7 again, stoneLight, a 1-stud ring (4 wide at front and back) with a studded top.
  soil    z 3.5-4    rock, inside the rim (rows 4-6-6-6-4), half a stud under the rim's top, so a dark band shows
                     between the pale rim and the shrub.
  shrub   z 4-7.5    four ellipsoid lobes on whole-stud blocks in plan and half-stud layers (rounder steps than 1-stud
                     layers), soft (SETUP foliage):
                       1.0  main mound (-0.4, -0.7, 5.3), 6.6 x 5.2 x 4.4, set back so the front rim and soil show;
                       0.6  the spill (2.5, 2.0, 4.1) on the front-right (+X, +Y) rim, hanging down outside the basin's
                            corner to z 2.5 (the oval's corner leaves whole blocks clear of the body there);
                       0.6  a left lobe (-2.7, 0.7, 4.9) over the -X rim;
                       0.3  a small high bump (1.4, -1.5, 6.6), back right, so the top is not one dome.
                     Toned by height in 1-stud bands, per lobe: its bottom band blossomB (the dark underside that parts
                     the lobes), blossomA body, and blossomC only in the top band (z 6.5-7.5), so there is no pale cap.
  story   (+Y, the pit side) the spill over the front rim (3 studs wide, the signature), one fallen blossom (a 1 x 1
          blossomA plate) on the front rim and two on the lawn by the front-left foot (blossomA, blossomC); the lawn
          ones touch the foot, so the prop is one piece.

Colours (existing keys only, 6 tone meshes): stoneLight (rim, foot band), stoneDark (body), rock (ground row, the row
under the rim, soil), blossomB / blossomA / blossomC (shrub, fallen blossoms). Value steps under the flat light: the
pale rim and foot band frame the mid body; dark lines under the rim, at the ground and in the soil.

Room for the neighbours (check_groups, built into build()): the shrub stays within 3.5 of the X axis (the TeaGarden
lanterns hang 1 stud off the +Y face of the planter at along -32 and the -Y face of the one at along -17), within 4 of
the Y axis, and out of the front-left top corner (x < -1, y > 2.5, z > 6), 1 stud under the NorthGarden tree's crown.

Rules: 548 triangles (budget 900), 6 tone meshes (cap 6), smooth top share 13% (the half-stud ring of the foot band
round the set-back body), 1 piece, CHECK OK, GROUPS OK (11 pairs).

Render rounds (out/b01r1/planter_b; 6 of 6):
  1  round basin (half-stud circles) with a 3-tier shrub: the shrub hid the rim, the body read as a brown stump.
  2  octagon basin 7 across on whole-stud blocks (studded tops), pale stone body, shrub set back: the rim and soil read,
     but the 1-stud-layer lobes were boxes and the main mound floated over the soil.
  3  oval basin 8 x 7 (the width back to today's 8), half-stud-layer lobes overflowing the rim: a planter at last, but
     blossomC tops on every lobe made the shrub pale and frosted.
  4  1-stud layers again with the light only on top: cleaner tones, boxier lobes (dropped the 1-stud layers).
  5  half-stud layers with 1-stud tone bands and the light only in the top band: kept.
  6  pale foot band + stoneDark body (this module) against round 5's rock foot + pale stone body (wrapper
     Planter_b01_b_r5stone.py): the pale foot and rim framing a mid body read as carved mouldings in gstop and gyaw
     and give more value contrast at range; kept.

Faults that remain: the lobes are still blocky up close (at 8 studs wide a lobe is 3-6 blocks across); the main mound's
front is a flat pink wall over a straight dark slit (the soil), which is a horizontal line; the stoneDark body is 0.115
Oklab L under the deck (rule 11 asks 0.15 for the anchor; the rock lines are thin); the foot band's half-stud ring and
the oval's stair corners show as small jags at yaw; at the gfar165 1:1 size it is a pink puff on a small pale-banded
base, which could be read as a cupcake on a saucer by a viewer who does not know the kit.

Axes: voxkit/Blender, X right, Y back (+Y = the pit side, where the camera is), Z up; origin = middle of the footprint
on the ground.
"""
import numpy as np

INDEX = 1
NAME = 'Planter'
BOUNDS = ((-5, 5), (-5, 5), (0, 9))
SHRUB = ('blossomB', 'blossomA', 'blossomC')          # deep underside, body, light top
SETUP = dict(collide=[], foliage=list(SHRUB), shadow=True, budget=900, meshes=6)
COLOURS = {}


def BX(c):
    """the whole-stud block a cell lies in along X: blocks [k, k+1] (even widths: the oval is 8 across)"""
    return np.floor(c) + 0.5


def BY(c):
    """... and along Y: blocks [k - 0.5, k + 0.5] (odd widths: 7 deep, so the +Y face stays 3.5 from the axis)"""
    return np.floor(c + 0.5)


def oval(X, Y, a, b):
    """an oval of whole-stud blocks, a and b the half-axes tested at the block centres"""
    return (BX(X) / a) ** 2 + (BY(Y) / b) ** 2 < 1


def ellipse(X, Y, a, b):
    """a true ellipse on the half-stud lattice (smooth-sided parts)"""
    return (X / a) ** 2 + (Y / b) ** 2 < 1


OUTER = (4.0, 3.5)      # foot and lip: rows 4-6-8-8-8-6-4 studs across (y = -3 .. 3), 8 x 7
INNER = (3.0, 2.5)      # the soil inside the rim: rows 4-6-6-6-4, so the rim is a 1-stud ring (4 wide front and back)
BODY_AB = (3.75, 3.25)  # the body, half a stud inside the foot and the lip
# the stone's tones: a pale rim and a pale foot band frame a mid body (the light catching the carved mouldings), a dark
# ground row under the foot and a dark row under the rim's overhang stand in for the shadows the game does not draw
STONE = dict(foot=((0.0, 0.5, 'rock'), (0.5, 1.0, 'stoneLight')), body='stoneDark', shadow='rock', lip='stoneLight',
             soil='rock')
BODY = (1.0, 3.5)       # the body (STONE['body']), smooth; the foot's bands are in STONE['foot']
SHADOW = (3.0, 3.5)     # the body's top row (STONE['shadow']): the painted shadow under the rim's overhang
LIP = (3.5, 4.5)        # the rim (STONE['lip']), studded top
SOIL = (3.5, 4.0)       # the soil (STONE['soil']), half a stud under the rim's top

# shrub lobes: (x, y, z, rx, ry, rz) on whole-stud blocks in plan and half-stud layers; each lobe keeps its own dark
# underside and light top (1-stud tone bands), so the lobes read apart
LOBES = (
    (-0.4, -0.7, 5.3, 3.3, 2.6, 2.2),    # 1.0 the main mound, set back so the front rim and some soil show
    (2.5, 2.0, 4.1, 1.9, 1.7, 1.8),      # 0.6 the spill: over the front-right (+X) rim and down its corner
    (-2.7, 0.7, 4.9, 1.7, 1.7, 1.3),     # 0.6 a left lobe over the -X rim
    (1.4, -1.5, 6.6, 1.3, 1.3, 1.0),     # 0.3 a small high bump, back right
)
TOP = 7.5
LIGHT_FROM = 6.5       # only the top layer is the light tone (no pale cap over the whole shrub)

# fallen blossoms (block x0, y centre; z0, z1; colour): 1 x 1 stud plates
FALLEN = (
    (-2.0, 3.0, 4.5, 5.0, 'blossomA'),     # one on the front rim
    (-3.0, 3.0, 0.0, 0.5, 'blossomA'),     # two on the lawn by the foot
    (-4.0, 2.0, 0.0, 0.5, 'blossomC'),
)


def build(g):
    X, Y, Z = g.X, g.Y, g.Z

    def zb(z0, z1):
        return (Z > z0) & (Z < z1)

    bx, by = BX(X), BY(Y)
    names = np.array(SHRUB)
    for (cx, cy, cz, rx, ry, rz) in LOBES:
        def tone(Xs, Ys, Zs, cz=cz, rz=rz):
            band = np.floor(Zs - 0.5) + 1.0               # 1-stud tone bands, faces on half-studs (... 5.5, 6.5, 7.5)
            t = (band - cz) / rz
            return names[np.where(t < -0.3, 0, np.where(band > LIGHT_FROM, 2, 1))]
        g.blob(cx, cy, cz, rx, ry, rz, tone, grain=(1, 1, 0.5), offset=(0, 0.5, 0))
    # room the neighbours need (check_groups): the TeaGarden lanterns 1 stud off the +Y and -Y faces, the NorthGarden
    # tree's crown over the front-left corner; and the rows' box (shrub cells only: the stone is painted after)
    g.clear((np.abs(by) > 3) | (np.abs(bx) > 4) | (Z > TOP))
    g.clear((by >= 3) & (X < -1) & (Z > 6.0))
    # below the rim the shrub keeps only whole blocks clear of the body (no half-stud slivers beside the stone)
    near = np.zeros_like(X, bool)
    for dx in (-0.25, 0.25):
        for dy in (-0.25, 0.25):
            near |= ellipse(bx + dx, by + dy, *BODY_AB)
    g.clear(near & (Z < LIP[0]))

    outer = oval(X, Y, *OUTER)
    inner = oval(X, Y, *INNER)
    body = ellipse(X, Y, *BODY_AB)
    for (z0, z1, key) in STONE['foot']:
        g.paint(outer & zb(z0, z1), key, stud=True)
    g.paint(body & zb(*BODY), STONE['body'], stud=False)
    g.paint(body & zb(*SHADOW), STONE['shadow'], stud=False)
    g.paint(outer & ~inner & zb(*LIP), STONE['lip'], stud=True)
    g.paint(inner & zb(*SOIL), STONE['soil'], stud=True)

    for (x0, y, z0, z1, key) in FALLEN:
        g.box(x0, x0 + 1, y - 0.5, y + 0.5, z0, z1, key)
