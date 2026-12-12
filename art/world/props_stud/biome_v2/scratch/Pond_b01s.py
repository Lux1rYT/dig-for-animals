"""Pond (biome 1, Blossom Valley), set round b01s, batch B, fix round 1 (voted 3-0; this fixes the panel's faults).

Facing. The Bridge group places the Pond at yaw 180 (ConfigB01 Bridge row; Biome01 turns it), so the pit-side camera
sees the module's -Y side. The plan maps below are drawn in a pit frame (their +Y is the front, the side the player
sees) and build() turns them 180 degrees about z (PIT_TURN): a turn, not a mirror. The Footbridge is symmetric under
the turn. Below, "front/back/left/right" are as the player sees the placed pond; x, y are plan-frame studs.

The form. Solid water (z 0 .. 0.5, no studs) on a whole-stud plan x -7 .. 7, y -4 .. 5 (front bay rows y 3 .. 5 and back row y -4 .. -3 narrowed,
rows -3 .. 2 full width), a waterDeep ellipse in the middle (0, -0.3, radii 5.2 x 2.4), ringed by ten separate stones:
- Every cell next to the water (8 neighbours) belongs to a named stone: no 1-stud filler cubes (asserted in plan()).
- Every stone has a rock foot (z 0 .. 0.5, the only dark row). Above it its sides and shoulders are stoneDark (one
  mid tone); only the top layer of each stone's highest columns (its crown) is lit stone. Two whole stones (c front,
  G back) are stoneDark above the foot, so lit and mid alternate stone by stone, never cube by cube.
- Front: two corner boulders (A, D: 1.0 with a 2 x 2 crown at 1.5), a lit 1.0 slab (b) and a mid 1.0 stone (c).
- Ends: the bridge landings W and E, one lit run each at x -8 .. -7 and 7 .. 8 over y -3 .. 3, all at 1.0, flat, no
  corner boulder in |y| < 3. The water runs right up to them (the old corner lip cells sat in the deck zone).
- Back: the mid corner stone G (1.0), the medium boulder M (crown 1.5, x -4 .. -1), the lit slab k (1.0) and the hero
  J (2.0, a 2 x 2 crown, back left as seen): three heights, two protrusions of different size, no battlements.
- Every column next to the water stands 1.0, 0.5 over the water (rule 13, asserted).
Story (front, the pit side): three lily pads (half-stud discs with a slot, 0.5 thick on the water) and a lotus in open
water: a 3 x 3 blossomTop rosette at x -2.5 .. 0.5, y 0.5 .. 3.5, z 0.5 .. 1.0 (each corner stud keeps only its inner
half-cell) round a 1 x 1 warm heart (stone), water on all four sides. Two fallen petals (1 x 1 blossomTop) lie flush in
the top layer of the two front pads. Studs on every whole-stud face except the water (the stud rule of 2026-12-07):
the petals are inlays flush with the pad top, so they keep their stud and do not read as bricks.

Fix round 1, panel faults and what changed:
1. Landings: the 1-stud end walls of mixed heights are now one 1.0 lit run per end (W, E above). The Footbridge's
   limits hold: nothing above 0.5 at 3 <= |x| <= 7 and nothing above 1.0 at |x| < 3 in |y| < 3; the end runs stand
   where today's end stones stood (x 7 .. 8, 1.0), so the outline and height at the feet are the voted ones.
2. Lotus: moved off the front pad into open water, petals blossomTop (248, 226, 234; the voted cup was blossomC), heart
   stone. Gold for the heart would be an 8th tone mesh (cap 7), so the heart is the warm stone key.
3. Rim: ten larger stones instead of many small mixed ones; filler cubes gone; tones lit-top / mid-side / dark-foot.
4. Petals: the three loose cubes on the water are gone; the two petals lie flat in the pads' top layer.
5. Koi (optional): not added. The only keys inside the 7-mesh cap are pale pink and stone, which would read as the
   stray petals the panel faulted; an orange or gold koi needs an 8th mesh.

Numbers (check_prop, check_groups, anchor_check):
- CHECK OK: 506 triangles (budget 900); 7 tone meshes (rock 66, stoneDark 106, stone 68, water 90, waterDeep 28,
  lily 76, blossomTop 72); smooth top share 6%; no new colours; box 16 x 12 x 2.0 (today 16 x 11 x 1.5).
- GROUPS OK (kit folder out/b01s/B/Pond/fix1/kit, --overlap-pair=Pond:Footbridge, 63 pairs): Bridge Pond-Footbridge
  5184 sample points, 0 outside today's overlap; Pond-StoneLantern 0.50 (baseline 0.50); Pond-BlossomTreeS 1.00
  (baseline 1.00); Pond-SteppingStones 2.00 (baseline 3.00).
- ANCHOR OK: rock 41.0% of 1612 outline px (stone 31.8, stoneDark 27.2).
Render: fix round 1 (out/b01s/asplaced_views.py --turn=180), sheet out/b01s/B/Pond/fix1/fix_vs_voted.jpg.

Faults that remain:
- Under today's flat Footbridge the centre deck (|x| < 3, z 1 .. 2) covers most of the lotus in game; it shows fully
  only under an arched bridge (the new Footbridge draft).
- The water's long sides are straight (the bridge forces a rectangle); the rim still reads as stepped studded stones
  more than rounded rocks.
- The heart (stone) is only a small step darker than the petals; a gold heart needs a mesh the cap does not allow.
"""
import numpy as np

INDEX = 1
NAME = 'Pond'
BOUNDS = ((-9, 9), (-7, 7), (0, 3))
SETUP = dict(collide=[], shadow=False, budget=900, meshes=7)
COLOURS = {}

LIT, MID, FOOT = 'stone', 'stoneDark', 'rock'
WATER, DEEP = 'water', 'waterDeep'
PAD, PETAL = 'lily', 'blossomTop'
HEART = 'stone'                  # the flower's warm centre (no gold: an 8th tone mesh would pass the cap of 7)

WATER_TOP = 0.5
# The plan below is drawn in the pit frame: its +Y (rows first, the front) is the side that must face the pit. build()
# turns it 180 degrees about z (the Bridge group places the Pond at yaw 180): see the docstring.
PIT_TURN = 180
NX, NY = 16, 12                  # the plan: whole-stud columns x -8 .. 8, y -6 .. 6
# the water: per row of whole studs (the row's low edge y), its x range; rows -3 .. 2 not listed are water from -7 to 7
# (the Footbridge's side decks stand on x 3..7 and -7..-3, y -3..3: nothing of the pond above z 0.5 there)
WATER_ROWS = {4: (-3, 3), 3: (-4, 4), -4: (-4, 3)}
WATER_X = (-7, 7)
# the rim, drawn on the whole-stud plan: columns x = -8 .. 7 (each column's low edge), rows y = 5 .. -6 (front first);
# '~' is water, '.' lawn, a letter a stone. Every cell next to the water (8 neighbours) is stone: no filler holes.
STONES = [
    '..AAAbbbcccDDD..',   # y 5   front: corner boulder A, the low slab b, the mid stone c, corner boulder D
    '.AAAA~~~~~~DDDD.',   # y 4
    'AAAA~~~~~~~~DDDD',   # y 3
    'W~~~~~~~~~~~~~~E',   # y 2   the ends W and E (x -8 and x 7, y -3 .. 3): flat landings for the bridge's feet
    'W~~~~~~~~~~~~~~E',   # y 1
    'W~~~~~~~~~~~~~~E',   # y 0
    'W~~~~~~~~~~~~~~E',   # y -1
    'W~~~~~~~~~~~~~~E',   # y -2
    'W~~~~~~~~~~~~~~E',   # y -3
    'GGGG~~~~~~~JJJJJ',   # y -4  back: the low mid corner stone G, the medium boulder M (2.5 off centre), the low
    '.GGGMMMkkkkJJJJJ',   # y -5  slab k and the hero boulder J
    '....MMM....JJJJ.',   # y -6
]
# each stone column's top in half studs (2 = 1.0, 3 = 1.5, 4 = 2.0). Every column next to the water (4 neighbours)
# stands 1.0, 0.5 over the water (rule 13).
HEIGHTS = [
    '..332222222233..',   # y 5
    '.2332~~~~~~2332.',   # y 4
    '2222~~~~~~~~2222',   # y 3
    '2~~~~~~~~~~~~~~2',   # y 2
    '2~~~~~~~~~~~~~~2',   # y 1
    '2~~~~~~~~~~~~~~2',   # y 0
    '2~~~~~~~~~~~~~~2',   # y -1
    '2~~~~~~~~~~~~~~2',   # y -2
    '2~~~~~~~~~~~~~~2',   # y -3
    '2222~~~~~~~22222',   # y -4
    '.222222222234432',   # y -5
    '....333....3443.',   # y -6
]
# tones: every stone has a rock foot (z 0 .. 0.5, the dark ground row); above it, the top layer of the stone's highest
# columns (its crown) is lit stone, every other cell stoneDark (shoulders and sides: one mid tone). A stone of one
# height (a slab, a landing) is lit on top all over. Stones in MID_STONES are stoneDark above the foot: whole mid
# stones between lit ones (no 1-stud fillers).
MID_STONES = 'cG'
# deep water: an ellipse (cx, cy, rx, ry) inside the water
DEEP_E = (0.0, -0.3, 5.2, 2.4)
# lily pads: (cx, cy, r, notch, slot half-width), half-stud discs on the water, 0.5 thick, each with a slot from its
# middle to its edge (notch: the axis and side)
PADS = [(2.0, 3.75, 1.25, 'x-', 0.25), (-3.0, 4.0, 1.0, 'y+', 0.25), (1.0, -3.75, 1.25, 'x+', 0.25)]
# the lotus: an open flower floating on the water (z 0.5 .. 1.0; under the Footbridge's middle deck nothing of the pond
# may stand above 1.0), a 3 x 3 rosette (each corner stud keeps only its inner half-cell) around a 1 x 1 warm heart.
# (x0, y0): its low corner. Water all round it.
LOTUS = (-2.5, 0.5)
# fallen petals: (x0, x1, y0, y1, where): 'pad' lies in the pad's top layer, 'water' in the water's top layer (flush)
PETALS = [(1.5, 2.5, 4.0, 5.0, 'pad'), (-3.5, -2.5, 3.0, 4.0, 'pad')]


def water_plan():
    cx, cy = np.meshgrid(np.arange(NX) - NX / 2 + 0.5, np.arange(NY) - NY / 2 + 0.5, indexing='ij')
    water = np.zeros(cx.shape, bool)
    for j in range(NY):
        row = int(np.floor(cy[0, j]))
        x0, x1 = WATER_ROWS.get(row, WATER_X if -3 <= row < 3 else (0, 0))
        water[:, j] = (cx[:, j] > x0) & (cx[:, j] < x1)
    return water


def plan():
    """whole-stud plan (NX x NY): water mask, stone letters ('.' none) and column heights (0 = none)"""
    water = water_plan()
    chars = np.array([list(r) for r in STONES]).T[:, ::-1]          # [x column, y row from -6]
    hts = np.array([list(r.ljust(NX, '.')) for r in HEIGHTS]).T[:, ::-1]
    assert chars.shape == (NX, NY) and hts.shape == (NX, NY)
    assert np.all((chars == '~') == water) and np.all((hts == '~') == water), 'the maps and WATER_ROWS disagree'
    stone = ~np.isin(chars, list('~.'))
    height = np.where(np.isin(hts, list('~.')), '0', hts).astype(int) * 0.5
    assert np.all(stone == (height > 0)), 'STONES and HEIGHTS disagree'
    wp = np.pad(water, 1)
    near8 = np.zeros_like(water)
    for di in (-1, 0, 1):
        for dj in (-1, 0, 1):
            near8 |= wp[1 + di:1 + di + NX, 1 + dj:1 + dj + NY]
    near4 = np.zeros_like(water)
    for di, dj in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        near4 |= np.roll(wp, (di, dj), (0, 1))[1:-1, 1:-1]
    assert np.all(stone[near8 & ~water]), 'a cell next to the water is not stone (a filler hole)'
    assert np.all(height[near4 & ~water] <= 1.0), 'a stone column next to the water stands over 1.0 (rule 13)'
    return water, np.where(stone, chars, '.'), height


def build(g):
    s = -1 if PIT_TURN == 180 else 1
    X, Y, Z = s * g.X, s * g.Y, g.Z            # plan (pit frame) coordinates of every cell

    def inbox(x0, x1, y0, y1):                 # a plan-frame rectangle, as a cell mask
        return (X > x0) & (X < x1) & (Y > y0) & (Y < y1)

    water2, chars2, height2 = plan()
    inside = (X > -NX / 2) & (X < NX / 2) & (Y > -NY / 2) & (Y < NY / 2)
    ix = np.clip(np.floor(X + NX / 2).astype(int), 0, NX - 1)
    iy = np.clip(np.floor(Y + NY / 2).astype(int), 0, NY - 1)
    water = inside & water2[ix, iy]
    height = np.where(inside, height2[ix, iy], 0.0)
    label = np.where(inside, chars2[ix, iy], '.')
    stone = height > 0
    top = {k: height2[chars2 == k].max() for k in np.unique(chars2[chars2 != '.'])}
    crown = np.zeros_like(stone)
    for k, h in top.items():
        if k not in MID_STONES:
            crown |= (label == k) & (height == h)
    g.paint(stone & (Z < WATER_TOP), FOOT)                           # the dark ground row
    g.paint(stone & (Z > WATER_TOP) & (Z < height), MID)              # shoulders, sides, the mid stones
    g.paint(crown & (Z > height - 0.5) & (Z < height) & (Z > WATER_TOP), LIT)   # each stone's lit crown
    ex, ey, rx, ry = DEEP_E
    deep = ((X - ex) / rx) ** 2 + ((Y - ey) / ry) ** 2 < 1
    g.paint(water & (Z < WATER_TOP) & ~deep, WATER, stud=False)
    g.paint(water & (Z < WATER_TOP) & deep, DEEP, stud=False)
    layer = water & (Z > WATER_TOP) & (Z < WATER_TOP + 0.5)          # the half-stud layer on the water
    pads = np.zeros_like(layer)
    for (px, py, r, notch, slot) in PADS:
        m = (np.hypot(X - px, Y - py) < r) & layer
        u, v = (X - px, Y - py) if notch[0] == 'x' else (Y - py, X - px)
        m &= ~((np.abs(v) < slot) & ((u > 0) if notch[1] == '+' else (u < 0)))
        pads |= m
    g.paint(pads, PAD)
    lx, ly = LOTUS
    rose = layer & inbox(lx, lx + 3, ly, ly + 3)
    cxl, cyl = lx + 1.5, ly + 1.5
    corner = (np.abs(X - cxl) > 0.5) & (np.abs(Y - cyl) > 0.5)               # the four corner studs
    inner_half = (np.abs(X - cxl) < 1.0) & (np.abs(Y - cyl) < 1.0)           # each corner's inner half-cell
    rose &= ~corner | inner_half
    g.paint(rose, PETAL)
    g.paint(layer & inbox(cxl - 0.5, cxl + 0.5, cyl - 0.5, cyl + 0.5), HEART)
    for x0, x1, y0, y1, where in PETALS:
        if where == 'pad':
            g.paint(pads & inbox(x0, x1, y0, y1), PETAL)
        else:
            g.paint(water & (Z < WATER_TOP) & inbox(x0, x1, y0, y1), PETAL)
