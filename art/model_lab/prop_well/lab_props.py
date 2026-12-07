"""Lab prop kit: a stone well with a little roof and a bucket, for the surface hub (stud prop look, world/props_stud).

Served to the stud prop build as the kit "lab" by art/model_lab/run_kit.py (--prop-kit lab_props --kit=lab):
PROPS, PALETTE, KEY (the GLB's name) and NAME, as props.py gives them.

Size: 8 x 8 studs on the ground, 11 high (a player is 5.5). Origin: the middle of the footprint on the ground,
front -Y. Seen in the Play band (25-80 studs): no shape under 0.5 studs.

Form: one big mass (the stone ring, 8 across, 3 high, a 2-stud wall), four medium shapes (two posts, the roof, the
bucket on its rope, the water) and ONE focal feature: the stepped hip roof (8 x 6, ridge from post to post), the
only red in the hub's prop kit. The posts stand on the wall's outer edge, 6 studs apart, and the bucket hangs low:
round 1 had them 4 apart round a higher bucket and the black 3/4 silhouette closed into one lump.
Colours (6 meshes): stone + stoneDark (one hue: the ring, light with a shaded foot), woodDark + rope (one hue: the
posts, the bucket and its rope in woodDark, the bucket's rim in rope), water (blue), roofRed (the accent, on the focal
feature).
Grey view (fix round): the posts, bucket and rope were 'wood', grey 104-106 in the hero render, level with the roof's
114, so the roof was no value group of its own. In woodDark they make a dark frame, and the grey view has three groups:
the light ring, the red roof in the middle, the dark frame round it.
"""
import props

PALETTE = dict(props.PALETTE)                      # the hub's own colour names
PALETTE['roofRed'] = (228, 76, 68, 'plastic')      # new: the well's roof. The hub kit has no red; orange and tan are the wood's hue

KEY = 'LabWell'
NAME = 'Lab well'

RING_TOP = 3        # the wall's height
WATER_TOP = 2.5     # half a stud under the rim
POST_TOP = 8        # the roof sits on the posts
BUCKET = (3.5, 5.5) # the bucket hangs half a stud over the rim's plane, 2.5 studs of rope above it


def well(g):
    # the ring: a circle of radius 4 on the whole-stud grid (every face whole studs), a shaded foot course
    for hx, hy in ((4, 2), (3, 3), (2, 4)):
        g.box(-hx, hx, -hy, hy, 0, RING_TOP, 'stone')
    g.paint((g.key > 0) & (g.Z < 1), 'stoneDark')
    # the shaft: a circle of radius 2, filled with water to half a stud under the rim
    for hx, hy in ((2, 1), (1, 2)):
        g.cut(-hx, hx, -hy, hy, 0, RING_TOP)
        g.box(-hx, hx, -hy, hy, 0, WATER_TOP, 'water', stud=False)
    # two posts on the wall, left and right of the shaft
    for x0 in (-4, 3):
        g.box(x0, x0 + 1, -0.5, 0.5, RING_TOP, POST_TOP, 'woodDark')
    # the roof (the focal feature): a stepped hip roof, 8 x 6 at the eaves, the ridge runs from post to post
    for i, (hx, hy) in enumerate(((4, 3), (3, 2), (2, 1))):
        g.box(-hx, hx, -hy, hy, POST_TOP + i, POST_TOP + i + 1, 'roofRed')
    # the bucket on its rope, under the roof's middle
    z0, z1 = BUCKET
    g.box(-1, 1, -1, 1, z0, z1, 'woodDark')
    g.paint((g.key > 0) & (abs(g.X) < 1) & (abs(g.Y) < 1) & (g.Z > z1 - 0.5) & (g.Z < z1), 'rope', stud=False)
    g.box(-0.5, 0, -0.5, 0, z1, POST_TOP, 'woodDark', stud=False)


PROPS = {
    # name: (build, grid bounds (x, y, z), setup). Decor: no collision, as the hub's other town props.
    'Well': (well, ((-4.5, 4.5), (-4.5, 4.5), (0, 11.5)), dict(collide=[], shadow=True, no_shadow=['water', 'rope'])),
}
