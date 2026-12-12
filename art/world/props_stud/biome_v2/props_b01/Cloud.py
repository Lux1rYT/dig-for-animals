"""Cloud (biome 1, Blossom Valley), set batch D, fix round 1: a white cartoon cumulus of three stepped puffs, the
middle one highest, on a flat pink underside.

The panel voted round 5 over today's three flat slabs 3-0 (judge/TALLY.md); that version is frozen in
out/b01s/D/judge/b01sD. This round fixes the panel's four shared faults and keeps the rest (place, box, SETUP, the
three-bump read, studs on every whole-stud face, underside and sides included: the owner's rule).

Form: a height map (TOPS), each whole-stud column standing from the flat underside to its top, drawn by hand so every
tier, tread and notch is placed on purpose. Box x -9..10, y -5..5, z 0..5.5 (19 x 10 x 5.5; the rows box is 19 x 10 x 5).
  - Middle puff (x -3..5, y -5..5): three chunky tiers, all with 1.5- to 2-stud risers and no half-stud steps:
    tier 1 to z 2.5 (8 x 10, round corners), tier 2 to 4.0 (6 x 7) and a crown to 5.5 (4 x 4 with its corners cut).
    The front treads are 2 studs deep (the tier-2 tread is 3 deep beside the crown) and the back ones 1, so the dome
    leans back and no thin ring ledge crosses its front. (Round 5 had four or five
    one-stud rings with half-stud risers, which read as cake or burger stripes.)
  - End puffs, left (-X, screen right; x -9..-3, y -3..4) and right (+X, screen left; x 5..10, y -4..3): stepped domes
    on round plans (6 x 7 and 5 x 7), an outer ring at z 2.0, a second ring at 3.0 and a crown at 4.0 (3 x 3 left,
    2 x 3 right); each ring is 1 stud wide with a 1-stud riser, so the top outer corner is off at both ends and no
    straight wall is taller than 2 studs anywhere (the outer walls run z 0.5 to 2.0).
  - Notches: the columns x -3 and x 4 stand at 2.5 between the puffs and stop one row short of the puffs' fronts, so
    the three bumps stay apart from the front and from below.
  - Bottom row: z 0 to 0.5 is the row above it pulled in by 1 stud on every side (ends, front and back), so the
    underside tapers instead of ending in straight walls.
  - Loose bits of round 5 removed: the 1-stud ledge slab at the front of the right puff and the one in the gap between
    it and the middle, the 1-stud spur on the left puff's outer end and the nub under the right puff.
Tones (2 meshes, existing keys only):
  - foam (240, 255, 252), the palest key in the palette (Oklab L 0.988), on every top and every side above the belly.
    Under the game light it renders near white: tops about (244, 245, 243) and shaded sides at luma about 191 against
    the haze's 195 (cloud's sides were 184, 11 under the haze). Tried: cloud (252, 238, 230) keeps the warm peach of
    round 5 (sides 184); paper (255, 240, 214) reads more yellow and is nearly the cream backdrop band back1.
  - blossomC (244, 192, 214) on the bottom stud (z 0 to 1, wherever another cell stands on it): the underside and the
    bottom band of the sides, one clear value step under the sides (Oklab L 0.860 against foam's 0.988; rendered from
    below luma about 161 against the sides' 191 and the haze's 195: round 5's belly was 179) and the coolest key at that
    step that suits a cloud (a magenta pink, hue 351; stone (214, 188, 182) is a warm brown-rose and read dirty,
    stoneLight and back3 are warmer still; fall and cap are cyan and lime). Tried: back5 (181, 132, 184), the only lilac key: cooler, but two and a half steps down (luma 118),
    it read as a plum storm belly and would sit close to the berry ceiling's value in game.
Numbers: 572 tris (foam 362, blossomC 210) of 900; 2 tone meshes of 5; smooth top 0%; 1 piece, 0 floating.

Render rounds: round 5 was the voted one. Fix round 1, round 1: three tone variants of this form (foam/blossomC,
cloud/blossomC, foam/back5) with the voted one in one views and one sky run; round 2: this module (crown one tier, no
half-stud shoulders) against the voted one, sheet out/b01s/D/Cloud/fix1/fix_vs_voted.jpg.

Faults that remain:
  - Seen from below the sides are lit by the ambient light alone, so the white sides stay a shade under the haze (191
    against 195); they read white by hue, not by value. The belly carries the read from the lower stops.
  - The belly is pink, the haze's own hue family, though one clear step darker and more saturated; a true lilac belly
    would need a new key (wished for: a pale lilac about (235, 211, 220), the art judge's suggestion).
  - The end puffs still read as stepped domes (1-stud rings with 1-stud risers); eight 1-stud top patches remain, all
    ring corners (six at z 2.0 on the end puffs, two at the back corners of tier 1). The middle reads as three chunky
    tiers, rounder than a cake but still stepped.
  - foam is the waterfall's key, used here for its value; the back of the cloud steps with 1-stud treads (not seen from
    the pit).
"""
import numpy as np

INDEX = 1
NAME = 'Cloud'
BOUNDS = ((-11, 12), (-7, 7), (0, 7))
TOP, BELLY = 'foam', 'blossomC'
SETUP = dict(collide=[], foliage=[], shadow=False, sky=True, budget=900, meshes=5)
COLOURS = {}

# The cloud is a height map: each whole-stud column stands from the flat underside up to its top. TOPS gives every
# column's top in half studs (hex: 4 = 2.0 studs, 5 = 2.5, 8 = 4.0, B = 5.5), drawn as the pit sees it from above:
# screen left = +X (column x 9..10 first, x -9..-8 last), the back (y -5..-4) on the first row, the pit side (y 4..5)
# on the last.
X0, Y0 = 9, -5
TOPS = """
. . . . . . . 5 5 5 5 . . . . . . . .
. . 4 4 . . 5 8 8 8 8 5 . . . . . . .
. 4 6 6 4 5 8 8 B B 8 8 5 4 4 4 4 . .
4 6 8 8 6 5 8 B B B B 8 5 6 6 6 6 4 .
4 6 8 8 6 5 8 B B B B 8 5 6 8 8 8 6 4
4 6 8 8 6 5 8 8 B B 8 8 5 6 8 8 8 6 4
. 4 6 6 4 5 8 8 8 8 8 8 5 6 8 8 8 6 4
. . 4 4 . . 5 8 8 8 8 5 5 6 6 6 6 4 .
. . . . . . 5 5 5 5 5 5 . 4 4 4 4 . .
. . . . . . . 5 5 5 5 . . . . . . . .
"""
BELLY_Z = 1.0        # below this height: the underside tone


def tops():
    t = {}
    for j, r in enumerate(TOPS.strip().splitlines()):
        for i, c in enumerate(r.split()):
            if c != '.':
                t[(X0 - i, Y0 + j)] = int(c, 16) * 0.5
    return t


def build(g):
    X = np.floor(g.X) + 0.5
    Y = np.floor(g.Y) + 0.5
    Z = g.Z
    top = np.zeros(X.shape)
    for (x, y), h in tops().items():
        top[(X == x + 0.5) & (Y == y + 0.5)] = h
    inside = (Z > 0) & (Z < top)
    # the bottom row: the row above it pulled in by one stud on every side (a cell stays if the cells one stud
    # away in x and in y all stand in the row above)
    k1 = int(round((0.75 - g.lo[2]) / 0.5 - 0.5))
    row = inside[:, :, k1]
    s = 2                                            # one stud = two cells
    keep = row.copy()
    keep[s:, :] &= row[:-s, :]
    keep[:-s, :] &= row[s:, :]
    keep[:, s:] &= row[:, :-s]
    keep[:, :-s] &= row[:, s:]
    keep[:s, :] = keep[-s:, :] = False
    keep[:, :s] = keep[:, -s:] = False
    inside[:, :, k1 - 1] = keep
    above = np.zeros_like(inside)
    above[:, :, :-1] = inside[:, :, 1:]
    under = (g.Z < BELLY_Z) & above                   # the bottom stud, except where it is a top (open sky over it)
    g.paint(inside & ~under, TOP)
    g.paint(inside & under, BELLY)
