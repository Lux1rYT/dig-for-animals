"""BlossomTreeM (biome 1, Blossom Valley), design round 1, designer A: silhouette and shape language first.
Scratch candidate for biome_v2/props_b01/BlossomTreeM.py. The sakura is the biome's identity; S, L and XL will share
this shape function later (S and L stepping on even heights, M and XL on odd).

The idea: a cartoon cherry tree read from its outline. A long, visible trunk that forks under the crown, and a crown
of a few separate puffs with clear notches between them, each puff toned by its own height (lit top row, pink body,
deep underside row), so no shared pale cap sits on the crown (today's version reads as a frosted cupcake).

Form, x -7..6, y -8..7, z 0..17 (today's box x -8..7, y -8..8, z 0..17), pivot bottom middle (footprint middle
(-0.5, -0.5)). Voxkit axes, +Y = the pit side, where the camera is.
  trunk   2 x 2 bark post (trunkA) from z 1 to 10 on a plus-shaped root flare 4 studs across, z 0-1, trunkB: the dark
          ground row that replaces the missing shadow. The bark above z 8 is trunkB: the crown's shadow painted on.
  fork    two 2 x 2 limbs stepping out of the trunk from z 6: one up and out to the pit-side puff (to x -3, y 5,
          z 11), one short and thick into the right puff. The pit-side limb is story detail 1 on +Y: it shows under
          the lifted pit-side puff in gstop, gyaw and gthree, and as a dark block beside the trunk in gdrop.
  crown   six lobes on 1 x 1 x 2-stud blocks whose horizontal faces all lie on odd heights (grain (1, 1, 2), offset
          1, as biome_organics.sakura(odd=True)), soft (SETUP foliage), z 9..17:
            summit      x -5..2,  top z 17, the highest puff, a little left of and behind the trunk
            left        x -7..-2, top z 15
            back        y down to -8, top z 15 (gives the drop view's top edge its second bump)
            right       x 0..6,   z 9..13, the low shoulder: the step from the summit down to it is the right notch
            pit side    x -5..0, y 1..6, z 11..15: lifted, so the fork and the trunk show under it
            core        round the trunk's top, z 9..13, fills the middle so nothing is see-through
          The front-centre notch (between the pit-side puff and the right puff, over the trunk) is what lets the
          trunk read from the drop camera.
  tones   per lobe, by the lobe that owns each cell (nearest by normalised distance): its top 1-stud row blossomC
          (lit top), the rest blossomA (body), and a 1-stud blossomB row over every exposed underside (the deep
          underside under each puff, which also separates the puffs in the flat light). No blossomTop anywhere.
  petals  three loose blossomC bits, half a stud thick, on the lawn at the foot on the pit side (2 x 1, 1 x 2 and
          1 x 1 studs; grounded, so check_prop does not count them as floating). Story detail 2.
Value steps under the flat light, top to bottom: lit top rows, pink body, deep underside rows, dark bark under the
crown, mid bark trunk, dark ground row; pale petals on the lawn.

Why the crown has this outline (group fit, check_groups): the neighbours box it in. In GroveT2 BlossomTreeL's
trunk (x 6..10, y 0..4, z 0..11 in this frame) and its branch end (about x 3..6, y 2..5, z 9..12) stand at the front
right, and L's crown covers the upper right (x > 2 above z 11), where this crown may only stay inside today's crown.
In GroveT2Five BlossomTreeS crowns stand at the left (x < -4, y -7..3, z 6..12) and the right (x > 5, y < 1), with the
same rule; L's crown at the far left needs 1 stud of air (x >= -7 for y > -2); the lanterns and flower patches of
Garden and NorthGarden fence the foot (so the petals stay within x -4..3, y 3..7). So the crown is 13 wide, not 15:
it widens only where the neighbours leave room (left at z 11-15, right at z 9-13). It never touches L's trunk or
branch, and its soft cells overlap other crowns only where today's crowns already did.

Numbers: 614 triangles (budget 1500), 5 tone meshes (cap 7), smooth top share 0%, no see-through hole from the
front or the side (the limbs fill the corners the crown caps), GROUPS OK (17 pairs).

Faults that remain: the crown is narrower than today's (13 v 15 studs, forced by the groves), so in the drop view it
is about as tall as it is wide rather than spreading; the puffs have straight 4-stud sides and read as drums near
level (gstop); the limbs and the core's underside make one heavy dark block under the crown's left in gdrop, and near
level the fork reads as a thick upper trunk more than a Y; the petals' top faces sit at z 0.5 (not an odd height, but
no crown reaches the lawn).
"""
import numpy as np

INDEX = 1
NAME = 'BlossomTreeM'
BOUNDS = ((-9, 8), (-9, 9), (0, 18))
CROWN = ['blossomB', 'blossomA', 'blossomC']
SETUP = dict(collide=[], foliage=list(CROWN), shadow=True, budget=1500, meshes=7)
COLOURS = {}

UNDER, BODY, LIT = CROWN          # deep underside, body, lit top
BARK, BARK_DARK = 'trunkA', 'trunkB'

# crown lobes: (cx, cy, cz, rx, ry, rz), studs, voxkit axes (+Y = the pit side); evaluated on 1 x 1 x 2-stud blocks
# whose horizontal faces lie on odd heights (the M / XL parity)
LOBES = [
    (-1.5, -1.5, 15.0, 3.6, 3.4, 2.2),    # summit
    (-4.6, -2.0, 13.0, 2.8, 3.0, 2.2),    # left
    (-0.8, -5.0, 12.6, 3.4, 2.8, 2.2),    # back
    (3.2, -0.4, 11.6, 3.0, 2.6, 2.2),     # right, low
    (-2.4, 3.6, 13.0, 2.8, 3.0, 2.0),     # pit side, lifted so the fork shows under it
    (-1.0, -1.0, 11.6, 3.0, 3.0, 1.8),    # core under the summit
]
POWER = 2.4          # superellipsoid exponent: above 2 the puffs fill their corners a little (rounded drums)
TRUNK_TOP = 10       # the trunk's top, inside the core (stays under BlossomTreeL's crown in GroveT2)
SHADE_Z = 8          # bark above this height is in the crown's shadow (trunkB)
# limbs: boxes (x0, x1, y0, y1, z0, z1), 2 x 2 stairs out of the trunk, each step one stud further out and up; the
# taller boxes fill the corners the crown would otherwise cap into see-through holes
LIMBS = [
    ((-2, 0, 0, 2, 6, 8), (-3, -1, 1, 3, 7, 9), (-3, -1, 2, 4, 8, 11), (-3, -1, 3, 5, 9, 11)),   # to the pit-side lobe
    ((1, 3, 0, 2, 6, 10), (2, 4, 0, 2, 7, 9)),                                                   # to the right lobe
]
PETALS = [(1, 3, 3, 4), (-2, -1, 5, 7), (-4, -3, 3, 4)]      # (x0, x1, y0, y1) on the lawn, half a stud thick
LIT_ROWS = 2         # half-stud rows of each lobe's top that take the lit tone (2 = its top 1-stud row)


def _layer(Z):
    """centre of the 2-stud block a cell falls in, block faces on odd heights"""
    return np.floor((Z - 1) / 2) * 2 + 2


def crown(g):
    X, Y, Z = g.X, g.Y, g.Z
    XL, YL, ZL = np.floor(X) + 0.5, np.floor(Y) + 0.5, _layer(Z)
    d = np.stack([np.abs((XL - cx) / rx) ** POWER + np.abs((YL - cy) / ry) ** POWER + np.abs((ZL - cz) / rz) ** POWER
                  for cx, cy, cz, rx, ry, rz in LOBES])
    inside = d.min(0) < 1
    owner = d.argmin(0)
    tone = np.full(X.shape, BODY, object)
    # each lobe's own top row takes the lit tone (puffs read apart; no shared cap)
    for i in range(len(LOBES)):
        mine = inside & (owner == i)
        if mine.any():
            top = Z[mine].max()
            tone[mine & (Z > top - LIT_ROWS * 0.5)] = LIT
    # a 1-stud deep row above every exposed underside
    below1 = np.zeros_like(inside); below1[:, :, 1:] = inside[:, :, :-1]
    below2 = np.zeros_like(inside); below2[:, :, 2:] = inside[:, :, :-2]
    tone[inside & (~below1 | ~below2)] = UNDER
    for key in CROWN:
        g.paint(inside & (tone == key), key)
    return inside


def trunk(g):
    # root flare: the dark ground row, a plus 4 studs across
    g.box(-2, 2, -1, 1, 0, 1, BARK_DARK)
    g.box(-1, 1, -2, 2, 0, 1, BARK_DARK)
    bark = g.box(-1, 1, -1, 1, 1, TRUNK_TOP, BARK)
    for limb in LIMBS:
        for b in limb:
            bark |= g.box(*b, BARK)
    # the crown's shadow painted on: the bark above SHADE_Z is the dark tone
    g.paint(bark & (g.Z > SHADE_Z), BARK_DARK)


def petals(g):
    for x0, x1, y0, y1 in PETALS:
        g.box(x0, x1, y0, y1, 0, 0.5, LIT)


def build(g):
    trunk(g)
    crown(g)        # after the trunk: the crown covers the trunk's top and the limbs' ends
    petals(g)
