"""Lab prop kit: the Wheelbarrow (a wheelbarrow full of dirt) for the surface hub and the dig sites.

Built with the stud prop kit (art/world/props_stud: voxkit.py, build.py) through the lab runner:
  blender -b --factory-startup --python-exit-code 1 --python art/model_lab/run_kit.py --
      <repo>/art/world/props_stud/build.py <this folder> --prop-kit lab_props -- <ABS out dir> --kit=lab

Size 4 x 9 x 4.5 studs (w x d x h; a player is 5.5). Origin: the middle of the footprint on the ground. Front (-Y)
is the wheel end, the handles point to +Y. Seen from 25 to 80 studs (Play band: nothing under 0.5 studs).

Form: ONE big mass (the tray, five steps of slope up to the nose lip, with its dirt heap), 5 medium shapes (the
wheel, the two fork rails with their handles, two legs). Focal feature: the wheel (2.5 studs, dark) with the one
small detail, a light hub nut, at its centre.
Colours (4 meshes, 4 draw calls; measured shares in form_numbers.py): barrowBlue (tray and its painted frame: fork
rails, legs), metalDark (wheel, axle), woodDark (dirt), woodLight (handles and hub nuts, the light accent).
Hues: blue + brown, a neutral dark, one light accent.
"""
import props                                   # the hub's kit (read only): its palette's names and values

PALETTE = dict(props.PALETTE)                  # our own copy
# new: the tray. The hub palette has no saturated plastic colour besides the leaf greens (they vanish on the grass),
# the flower colours and browns/oranges (one hue with the dirt and the wood). Blue is the dirt's opposite and reads
# on grass (hub) and on brown ground (dig sites).
PALETTE['barrowBlue'] = (60, 150, 250, 'plastic')

KEY = 'LabWheelbarrow'                         # the GLB's name
NAME = 'Lab: wheelbarrow'

TRAY, DIRT, METAL, WOODL = 'barrowBlue', 'woodDark', 'metalDark', 'woodLight'


def wheelbarrow(g):
    # --- the wheel: an octagon 2.5 studs across, 1 thick, smooth tyre, on the ground in front of the tray
    g.box(-0.5, 0.5, -4.5, -2.0, 0.5, 2.0, METAL, stud=False)
    g.box(-0.5, 0.5, -4.0, -2.5, 0.0, 2.5, METAL, stud=False)
    g.box(-1.5, 1.5, -3.5, -3.0, 1.0, 1.5, METAL, stud=False)            # the axle, through the wheel's centre
    for s in (-1, 1):
        x0, x1 = sorted((1.5 * s, 2.0 * s))
        # the fork rail (painted like the tray): from the axle's end up in steps and under the tray's rim
        g.box(x0, x1, -3.5, -2.0, 1.0, 1.5, TRAY, stud=False)
        g.box(x0, x1, -2.5, -1.0, 1.5, 2.0, TRAY, stud=False)
        g.box(x0, x1, -1.5, -0.5, 2.0, 2.5, TRAY, stud=False)
        g.box(x0, x1, -3.5, -3.0, 1.0, 1.5, WOODL, stud=False)           # hub nut: the rail's end on the axle
        # the handle: out behind the tray, up to the rim's height at the grip
        g.box(x0, x1, 2.0, 3.5, 2.5, 3.0, WOODL, stud=False)
        g.box(x0, x1, 3.0, 4.5, 3.0, 3.5, WOODL, stud=False)
        x0, x1 = sorted((1.0 * s, 1.5 * s))
        g.box(x0, x1, 1.0, 1.5, 0.0, 1.5, TRAY, stud=False)              # leg: stands on the ground
    # --- the tray: five steps slope up to the nose lip over the wheel, the back wall is steep
    g.box(-1.0, 1.0, -0.5, 1.5, 1.0, 1.5, TRAY)
    g.box(-1.5, 1.5, -1.0, 2.0, 1.5, 2.0, TRAY)
    g.box(-1.5, 1.5, -1.5, 2.0, 2.0, 2.5, TRAY)
    g.box(-2.0, 2.0, -2.0, 2.0, 2.5, 3.0, TRAY)
    g.box(-2.0, 2.0, -3.0, 2.0, 3.0, 3.5, TRAY)
    # --- the dirt heap: half a stud inside the rim
    g.box(-1.5, 1.5, -2.5, 1.5, 3.5, 4.0, DIRT)
    g.box(-1.0, 1.0, -2.0, 1.0, 4.0, 4.5, DIRT)


PROPS = {
    # name: (build, grid bounds (x, y, z), setup)
    'Wheelbarrow': (wheelbarrow, ((-2.5, 2.5), (-5, 5), (0, 5)), dict(collide=[], shadow=True)),
}
