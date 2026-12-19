"""Pit dressing as stud meshes: the kit (2026-12-18). Max through the master chat: "The digging stuff around the digging
site. Make the models in blender instead."; the sample (the big heap and its shovel) was approved with "Build the full
kit". Today the world chat builds the dressing from about 248 Parts (`art/world/gen/PitDressing.luau`, v6). This kit
keeps its silhouettes, sizes and spots and gives them the props' stud look. The world chat's spec, with the boxes, the
pivots and the hard limits: `art/world/handover/pit_dressing/MESH_SPEC.md`.

  blender -b --factory-startup --python-exit-code 1 --python build.py -- <ABSOLUTE out> --kit=pit

Seven pieces, each one Model of MeshParts (one per colour):
  PitHeapBig          the stepped heap with the shovel baked in, leaned as today
  PitHeapSmall        the smaller heap
  PitHole             the half-dug hole: a dark disc in a ring of clods, and a spoil lump
  PitSpill            the dirt down the wall below each plot's arrival, with two lumps on the lip
  PitWallSpillWide    the dirt down the other walls: 14 wide,
  PitWallSpillMedium  12 wide,
  PitWallSpillNarrow  and 7 wide, for the sides beside a stair

Frames. Blender: x right, y back, z up, front -y; Roblox gets (-x, z, y), so front -y is Roblox -Z, toward the pit, and
Roblox +X (along the rim) is Blender -x. Every piece's Blender origin IS its pivot in the spec (the template's pivot is
the identity, PropKitSetup), so the spec's table of positions and yaws places it unchanged:
- the heaps and the hole: the pivot of today's part version (its box's bottom centre on plot 1), on the rim top;
- PitSpill: the pivot of today's part version, 0.7 out from the wall face and at y -4.9 in the world;
- the WallSpills (no table, the swap places one per side): the bottom of the box, its middle along the wall, ON the wall
  face. Each piece is built on the half-stud grid and then moved onto that pivot (Piece, build.prop_quads).

Colours: the pit wall is dark earth (84, 58, 40) and the floor dirt (120, 86, 60); the heaps stand on the rim's planks
(204, 160, 108) and (184, 140, 92). The earth here is a warmer, more orange brown, a clear step above the wall and the
floor and below the planks; the light top tiers catch the eye from the spawn. The spills use the darker two tones, so
they read as earth on the wall from across the pit and stay quieter than the heaps."""
import numpy as np

COLOURS = {
    'spoilDark': (150, 86, 46, 'plastic'),     # the bottom tier, the clods, the spill's slabs
    'spoil': (174, 104, 56, 'plastic'),        # tier 2, the spill's slabs and top band
    'spoilLight': (198, 126, 70, 'plastic'),   # tier 3, the lumps on the lip
    'spoilTop': (220, 150, 88, 'plastic'),     # tier 4 and the cap
    'clodDark': (118, 68, 38, 'plastic'),      # loose clods
    'holeDark': (52, 36, 26, 'plastic'),       # the hole, as the part version
    'steel': (118, 124, 134, 'plastic'),       # the shovel's blade: a mid grey, so it stands off the sky (a pale one vanished)
    'steelLight': (190, 196, 204, 'plastic'),  # its edge, low on the blade (mostly in the heap)
    'handle': (204, 142, 105, 'plastic'),      # wood, as the part version
    'handleDark': (150, 98, 66, 'plastic'),    # the collar and the grip's band
}

SHOVEL_LIFT = 0.25     # the shovel's tip sits this far up its own axis from the part version's tip (as in the sample)


# ------------------------------------------------------------------------------------------------------ frames
class Piece:
    """a prop made of several grids, each moved by its own 4 x 4 matrix (Blender axes) before its faces join the
    others' (build.prop_quads). subs: (build, bounds, matrix or None)."""

    def __init__(self, *subs):
        self.subs = subs

    def __call__(self, g):
        raise RuntimeError('a Piece is built from its subs by build.prop_quads')


def T(x=0.0, y=0.0, z=0.0):
    M = np.eye(4)
    M[:3, 3] = (x, y, z)
    return M


RZ180 = np.diag([-1.0, -1.0, 1.0, 1.0])     # a half turn about z: the sample's frame onto the kit's
TO_BLENDER = np.array([[-1.0, 0, 0], [0, 0, 1], [0, 1, 0]])     # Roblox (X, Y, Z) <-> Blender (-X, Z, Y): its own inverse


def shovel_matrix(tip, lean_out=8.0, lean_along=-20.0):
    """the shovel, built upright with its tip at the origin, leaned as PitDressing leans the part shovel:
    tip * CFrame.Angles(rad(8), 0, rad(-20)) on plot 1. `tip` is in Roblox axes, in the piece's pivot frame. The
    shovel's own axes map to Roblox as in the approved sample (x, z, -y): its blade faces the plot's spawn."""
    a, b = np.radians(lean_out), np.radians(lean_along)
    Rx = np.array([[1, 0, 0], [0, np.cos(a), -np.sin(a)], [0, np.sin(a), np.cos(a)]])
    Rz = np.array([[np.cos(b), -np.sin(b), 0], [np.sin(b), np.cos(b), 0], [0, 0, 1]])
    R = Rx @ Rz                                          # CFrame.Angles(x, y, z) = Rx * Ry * Rz
    own = np.array([[1.0, 0, 0], [0, 0, 1], [0, -1, 0]])
    M = np.eye(4)
    M[:3, :3] = TO_BLENDER @ R @ own
    M[:3, 3] = TO_BLENDER @ (np.asarray(tip, float) + R @ np.array([0, SHOVEL_LIFT, 0]))
    return M


# ------------------------------------------------------------------------------------------------------ building blocks
def tier(g, rx, ry, z0, z1, colour, cx=0.0, cy=0.0, yaw=0.0, seed=0, lumpy=0.18):
    """a rounded, lumpy slab of earth: a superellipse footprint rx x ry (half sizes) from z0 to z1. Studs on its top
    only: the body is smooth and a half-stud top layer carries the studs (a face half a stud tall is drawn smooth, so
    the studs never run down the sides)."""
    c, s = np.cos(np.radians(yaw)), np.sin(np.radians(yaw))

    def foot(X, Y):
        u = (X - cx) * c + (Y - cy) * s
        v = -(X - cx) * s + (Y - cy) * c
        d = np.abs(u / rx) ** 2.6 + np.abs(v / ry) ** 2.6
        n = np.sin(u * 1.3 + seed) * np.sin(v * 1.1 + 2 * seed)
        return d < 1 + lumpy * n
    g.shape(lambda X, Y, Z: foot(X, Y) & (Z > z0) & (Z < z1 - 0.5), colour, grain=(1, 1, 0.5), stud=False)
    g.shape(lambda X, Y, Z: foot(X, Y) & (Z > z1 - 0.5) & (Z < z1), colour, grain=(1, 1, 0.5))


def clod(g, x, y, z, w, d, h, colour='clodDark'):
    """a chunk of earth; give x, y as a corner-aligned centre (edges land on the half-stud grid)"""
    g.box(x - w / 2, x + w / 2, y - d / 2, y + d / 2, z, z + h, colour, stud=False)


def drip(g, x0, x1, z0, z1, colour, seed=0, y0=-0.5, y1=0.0):
    """a strip of earth hanging down the pit wall from z1 to z0 (x0..x1 on the half-stud grid): full width over its
    top 40%, then stepping in by half a stud at a time, one side and then the other, to a blunt tip at least a stud
    wide. It lies on the wall face (y = 0) and stands 0.5 out of it; the hard limit below the rim top is 0.55. `seed`
    picks which side steps first."""
    h, w = z1 - z0, x1 - x0
    steps = max(0, min(4, int((w - 1.0) / 0.5)))             # how many half-stud steps fit before the tip is a stud wide
    first = seed % 2

    def fn(X, Y, Z):
        t = np.clip((z1 - Z) / h, 0, 1)                      # 0 at the top, 1 at the tip
        k = np.floor(np.clip((t - 0.4) / 0.6, 0, 0.999) * (steps + 1))   # steps taken at this depth
        left = x0 + 0.5 * np.floor((k + 1 - first) / 2)
        right = x1 - 0.5 * np.floor((k + first) / 2)
        return (X > left) & (X < right) & (Z > z0) & (Z < z1) & (Y > y0) & (Y < y1)
    g.shape(fn, colour, grain=0.5, stud=False)


def band(g, x0, x1, z0, z1, colour, seed=0, y0=-0.5, y1=0.0):
    """the earth along the wall's top edge, in front of the lip's face, which the strips hang from: its ends ragged.
    Its top is flush with the lip's top, so the yellow lip still runs round the pit as today (the part slabs end 0.1
    above it); half a stud deep, so it carries no studs."""
    def fn(X, Y, Z):
        end_l = x0 + 0.5 * (np.sin(Y * 2.3 + seed) > 0.3)
        end_r = x1 - 0.5 * (np.sin(Y * 1.7 + seed + 2.0) > 0.3)
        return (X > end_l) & (X < end_r) & (Y > y0) & (Y < y1) & (Z > z0) & (Z < z1)
    g.shape(fn, colour, grain=0.5, stud=False)


# ------------------------------------------------------------------------------------------------------ the heaps
# The heaps and the hole are built in the sample's frame (x along the rim as the part version's x, y = minus its outward
# z, centred on the part version's own origin) and turned a half turn onto the kit's frame, then moved onto the pivot.
def heap_big(g):
    """HEAP_BIG of PitDressing v6: four tiers and a cap (9.5 x 8 at the bottom, 8 high), three clods round it. The part
    version's centres are kept (x along the rim, its outward z as -y here); the tiers are rounded and lumpy, and two
    chunks hang over each tier's edge so it reads as dug earth, not a cake. The approved sample: do not change it."""
    tier(g, 4.9, 4.1, 0, 2, 'spoilDark', seed=1, lumpy=0.1)
    tier(g, 3.8, 3.2, 2, 4, 'spoil', cx=-0.5, cy=-0.3, yaw=6, seed=2, lumpy=0.1)
    tier(g, 2.8, 2.3, 4, 6, 'spoilLight', cx=0.4, cy=0.1, yaw=-7, seed=3, lumpy=0.08)
    tier(g, 1.9, 1.6, 6, 7, 'spoilTop', cx=-0.2, cy=-0.2, yaw=10, seed=4, lumpy=0.06)
    g.box(-1.5, 0.5, -1, 1, 7, 7.5, 'spoilTop', stud=False)                 # the cap, 8 high like the part version's,
    g.box(-1.5, 0.5, -1, 1, 7.5, 8, 'spoilTop')                             # a stud left of it so the blade shows
    # chunks slumped over the tiers' edges, one tone darker than the tier they lie on
    for x, y, z, w, d, h, col in ((3.0, -2.75, 2, 2, 1.5, 1, 'spoilDark'), (-2.5, -1.5, 4, 1, 1, 1, 'spoil')):
        clod(g, x, y, z, w, d, h, col)
    # the three loose clods of the part version, on the rim round the heap
    clod(g, 4.2, -3.0, 0, 1.5, 1, 1)
    clod(g, -5.0, 1.2, 0, 1, 1, 1)
    clod(g, 1.5, 4.6, 0, 1, 1, 1)


def shovel(g):
    """the shovel stuck in the heap, built upright and leaned by shovel_matrix: 20 degrees along the rim and 8 away
    from the pit, toward the plot's own spawn, as today. Origin at the blade's tip; 9.5 long like the part version
    (blade 2.2, handle 7, grip at 8.3), made a little bolder to read from a spawn 70 studs away: blade 3 x 3 and half a
    stud thick (on the handle's front), handle 1 stud thick, a D grip 3 wide. The approved sample: do not change it."""
    # the blade: a spade, pointed at the bottom, a lighter edge round its lower half
    def spade(X, Y, Z):
        half = np.where(Z < 1.25, 0.5 + Z * 0.8, 1.5)          # narrows to the tip
        return (np.abs(X) < half) & (np.abs(Y + 0.25) < 0.2) & (Z > 0) & (Z < 3)
    g.shape(spade, 'steel', grain=0.5, stud=False)
    g.shape(lambda X, Y, Z: spade(X, Y, Z) & (Z < 1), 'steelLight', grain=0.5, stud=False)   # the worn tip, in the heap
    g.box(-0.5, 0.5, -0.5, 0.5, 2.5, 3.5, 'handleDark', stud=False)          # the collar
    g.box(-0.5, 0.5, -0.5, 0.5, 3.5, 8.0, 'handle', stud=False)              # the handle
    g.box(-1.5, 1.5, -0.5, 0.0, 8.0, 8.5, 'handleDark', stud=False)         # the D grip
    g.box(-1.5, -1.0, -0.5, 0.0, 8.5, 9.5, 'handleDark', stud=False)
    g.box(1.0, 1.5, -0.5, 0.0, 8.5, 9.5, 'handleDark', stud=False)
    g.box(-1.5, 1.5, -0.5, 0.0, 9.5, 10.0, 'handle', stud=False)


def heap_small(g):
    """HEAP_SMALL of PitDressing v6: three tiers (6.6 x 5.6 at the bottom, 4.6 high) and two clods, in the big heap's
    look: 1.5-stud tiers, dark to light, chunks slumped over the bottom tier's edge, a stepped top"""
    tier(g, 3.5, 3.0, 0, 1.5, 'spoilDark', seed=5, lumpy=0.2)
    tier(g, 2.6, 2.1, 1.5, 3.0, 'spoil', cx=0.4, cy=0.2, yaw=-7, seed=6, lumpy=0.2)
    g.box(-1.5, 0.5, -1.0, 1.0, 3.0, 3.5, 'spoilLight', stud=False)          # the top: a 2 x 2 with a step beside it
    g.box(-1.5, 0.5, -1.0, 1.0, 3.5, 4.0, 'spoilLight')
    g.box(0.5, 1.5, -1.0, 0.0, 3.0, 3.5, 'spoilLight')
    g.box(-1.5, -0.5, -1.0, 0.0, 4.0, 4.5, 'spoilTop', stud=False)          # a clod on the very top
    clod(g, 2.5, 1.25, 1.5, 1, 1.5, 0.5, 'spoilDark')
    clod(g, -2.0, 1.5, 1.5, 1, 1, 0.5, 'spoil')
    clod(g, -3.5, -1.5, 0, 1, 1, 1)
    clod(g, 3.0, -2.5, 0, 1, 1, 0.5)


def hole_disc(g):
    """the hole itself: a dark disc 4.2 across, as the part version (it is moved 0.3 down into the rim top)"""
    g.shape(lambda X, Y, Z: (X ** 2 + Y ** 2 < 2.1 ** 2) & (Z < 0.5), 'holeDark', grain=0.5, stud=False)


def hole_ring(g):
    """the dug earth round the hole: a low lumpy ring, seven clods on it (the part version's ring of radius 2.5) and
    the spoil lump beside it. Moved 0.1 down: at most 0.9 above the rim top, the spec's limit."""
    def ring(X, Y, Z):
        r = np.sqrt(X ** 2 + Y ** 2)
        a = np.arctan2(Y, X)
        outer = 3.1 + 0.3 * np.sin(3 * a + 0.7)
        return (r > 1.9) & (r < outer) & (Z < 0.5)
    g.shape(ring, 'spoilDark', grain=0.5, stud=False)
    for k in range(7):
        t = np.radians(k * 360 / 7 + 10)
        x, y = round(np.cos(t) * 2.5 * 2) / 2, round(-np.sin(t) * 2.5 * 2) / 2   # on the half-stud grid
        clod(g, x, y, 0.5, 1, 1, 0.5, 'clodDark' if k % 2 == 0 else 'spoil')
    tier(g, 1.3, 1.0, 0, 1.0, 'spoil', cx=3.8, cy=-0.8, yaw=15, seed=8, lumpy=0.1)


# ------------------------------------------------------------------------------------------------------ the spills
# Built in the wall's frame: x along the wall (Blender x = minus the part version's x), y out from the wall face (0),
# z up. PitSpill: z = world y + 5.0, so the rim top is z 5.5 and the lip's top z 6.5.
SPILL_SLABS = (                     # x0, x1, bottom (z), colour, seed: SPILL of PitDressing v6 (x = minus its x)
    (4.5, 7.5, 2.5, 'spoil', 1),
    (1.0, 4.5, 0.0, 'spoilDark', 2),
    (-2.0, 0.5, 3.5, 'spoil', 3),
    (-5.0, -2.0, 1.0, 'spoilDark', 4),
    (-7.5, -5.5, 4.0, 'spoil', 5),
)


def spill(g):
    """SPILL of PitDressing v6: five strips of earth down the wall below the plot's arrival (the deepest 6.5 below the
    lip's top, at x 2.6: the Dust attachment's spot), a band of earth along the wall's top edge, and two lumps on the lip
    (LUMPS). The strips take the two darker tones in turn, so the bank reads as earth from across the pit."""
    for x0, x1, z0, colour, seed in SPILL_SLABS:
        drip(g, x0, x1, z0, 6.5, colour, seed)
    band(g, -7.5, 7.5, 5.5, 6.5, 'spoil', seed=1)
    tier(g, 1.4, 1.0, 6.5, 7.5, 'spoilLight', cx=2.75, cy=1.0, seed=2, lumpy=0.1)     # the lumps on the lip
    tier(g, 1.2, 0.9, 6.5, 7.5, 'spoilLight', cx=-3.5, cy=1.0, seed=3, lumpy=0.1)


WALL_SLABS = {                      # width, height, strips (x0, x1, bottom z): WALL_SPILL of PitDressing v6, on the grid
    'wide': (14, 5.0, ((-7.0, -4.5, 1.0), (-4.0, -0.5, 2.0), (0.0, 3.0, 0.0), (3.5, 7.0, 1.5))),
    'medium': (12, 4.5, ((-6.0, -2.5, 1.0), (-2.0, 2.0, 0.0), (2.5, 6.0, 1.5))),
    'narrow': (7, 4.5, ((-3.5, 0.0, 0.0), (0.5, 3.5, 1.0))),
}


def wall_spill(size):
    """a lighter spill for the walls with no plot: strips and the band along the top edge, no lumps. Its top is
    flush with the lip's top (the world's y 1.5), so its bottom is at 1.5 minus its height; its back lies on the wall
    face (the pivot), as MESH_SPEC asks."""
    width, height, strips = WALL_SLABS[size]

    def build(g):
        for k, (x0, x1, z0) in enumerate(strips):
            drip(g, x0, x1, z0, height, 'spoilDark' if k % 2 == 0 else 'spoil', seed=k + 7)
        band(g, -width / 2, width / 2, height - 1.0, height, 'spoil', seed=len(strips))
    return build


# ------------------------------------------------------------------------------------------------------ the kit
HEAP_BIG_PIVOT = (0.31, 0.63)       # Roblox X, Z of the part version's pivot from its own origin (MESH_SPEC, plot 1)
HEAP_SMALL_PIVOT = (0.42, -0.16)
HOLE_PIVOT = (-1.02, -0.09)


def onto_pivot(pivot, dz=0.0):
    """the sample's frame (x = the part version's X, y = minus its Z) onto the kit's, then onto the pivot"""
    return T(-pivot[0], pivot[1], dz) @ RZ180


BOUNDS = dict(heap_big=((-6, 6), (-5.5, 5.5), (0, 9)), shovel=((-2, 2), (-1, 1), (0, 10.5)),
              heap_small=((-4.5, 4.5), (-4, 4), (0, 5)), hole_disc=((-2.5, 2.5), (-2.5, 2.5), (0, 0.5)),
              hole_ring=((-4, 5.5), (-4, 4), (0, 1.5)), spill=((-8, 8), (-1, 2.5), (0, 8)))

PIECES = {
    'PitHeapBig': (Piece((heap_big, BOUNDS['heap_big'], onto_pivot(HEAP_BIG_PIVOT)),
                         (shovel, BOUNDS['shovel'], shovel_matrix((1.0 + HEAP_BIG_PIVOT[0], 5.6, 0.2 + HEAP_BIG_PIVOT[1])))),
                   True),
    'PitHeapSmall': (Piece((heap_small, BOUNDS['heap_small'], onto_pivot(HEAP_SMALL_PIVOT))), True),
    'PitHole': (Piece((hole_disc, BOUNDS['hole_disc'], onto_pivot(HOLE_PIVOT, -0.3)),
                      (hole_ring, BOUNDS['hole_ring'], onto_pivot(HOLE_PIVOT, -0.1))), False),
    'PitSpill': (Piece((spill, BOUNDS['spill'], T(0, -0.7, -0.1))), False),       # wall face 0.7 in front of the pivot
}
for _size in ('wide', 'medium', 'narrow'):
    _w, _h, _ = WALL_SLABS[_size]
    PIECES['PitWallSpill' + _size.capitalize()] = (
        Piece((wall_spill(_size), ((-_w / 2 - 0.5, _w / 2 + 0.5), (-1, 1), (0, _h)), None)), False)

# Where the world chat may hang its emitters, in Roblox axes in each piece's pivot frame (MESH_SPEC asks for Pop and Dust)
ATTACH = {'PitHeapBig': ('Pop', (-0.19, 8.0, 0.63)), 'PitSpill': ('Dust', (-2.75, -1.6, -2.55))}


def kit():
    import props as hub
    P = {name: (piece, piece.subs[0][1], dict(collide=[], shadow=shadow)) for name, (piece, shadow) in PIECES.items()}
    C = dict(hub.PALETTE)
    C.update(COLOURS)
    return P, C
