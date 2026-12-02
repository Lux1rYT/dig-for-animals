"""Dig for Animals: which props stand where on each stand (the set dressing of concept sheets 13 and 14).

One line per prop: (prop, anchor, x, y, options). x and y are Roblox studs in the stand's own frame: x to the
right, y to the back, the origin in the middle of the footprint; props face the front (-Y) unless turned.
Anchors: "ground", "counter" (the cloth on the counter), "shelf_low", "shelf_high" (y is measured from the
shelf's middle), "wall_top_left", "wall_top_right" (the top of a side wall; x and y from its middle),
"wall_right" (stuck on the right wall's outer face: x runs along the wall toward the back, y is the height).
Options: yaw, tilt, roll (degrees), size (1 = as drawn on the sheet), z (studs added to the anchor's height),
args (keyword arguments of the prop), cls (another mesh class), outline (False: no dark line of its own),
extra (True: a prop the light version of the stand leaves out).

Everything keeps inside the hub's 16 x 16 stall footprint (kit_config.SLOT; the build's slot check names any prop
that crosses it): the hub generator puts its own props round each stall's foot (Hub.stationFoot, about 10.5 studs
out at the corners) and checks the footprint against the plot paths (HubTests.stallsInPaths). The sheets put the
vise's table, the brazier and the wheelbarrow beside the stall, 6 to 12 studs outside it; here the vise stands on
the left wall, the brazier behind the right wall on its bench and the wheelbarrow, with the dig's finds in it, at
the front right in the 3.3 studs between the counter and the footprint's edge.
"""
import kit_config as C

CRATE_X_TOP = 3.33 * 2 / 3  # top of a closed crate (props_common.crate_x)
CRATE_FILL = (2.6 - 0.45) * 2 / 3  # where an open crate's load stands (props_common.crate_slat)
U = C.BRICK  # a prop's own measures (args) are brick studs; layout positions are Roblox studs
PIT_RISER = C.STALL["pit_riser"]  # the risers on the pit counter, Roblox studs
PIT_RISER_LOOK = {"colour": "crate2", "lid": "crate", "buckles": 0, "planks": 1}  # display boxes in crate wood, not the rusty toolbox colours; one plank body each keeps Sell inside its triangle budget (two put it at 17,042 of 17,000)

COMMON_FRONT = [
    # the crossed pickaxes on the counter's front, under the cloth's tip
    ("pickaxe", "ground", 0.75, -5.25, {"roll": -42, "tilt": -7, "yaw": 0}),
    ("pickaxe", "ground", -0.75, -5.35, {"roll": 42, "tilt": -7, "yaw": 0}),
    # the shovel on the counter's right end
    ("shovel", "ground", 2.87, -5.15, {"roll": 0, "tilt": -11, "yaw": 8, "args": {"grip": "beam", "length": 6.6}, "extra": True}),  # game builds: left out (round 5: it read as passing through the barrow)
    ("grass", "ground", 7.25, -4.95, {"args": {"seed": 4}}),
    ("grass", "ground", -7.25, -7.25, {"args": {"seed": 7, "blades": 4}}),
    ("grass", "ground", -2.1, -7.15, {"args": {"seed": 9, "blades": 4}, "size": 0.85, "extra": True}),
    ("grass", "ground", 7.15, 3.9, {"args": {"seed": 12}, "extra": True}),
    ("grass", "ground", -7.2, 4.6, {"args": {"seed": 15, "blades": 6}, "extra": True}),
    ("ribcage", "ground", 1.7, -6.9, {"yaw": -10, "outline": False, "extra": True}),
    # the front left: a closed crate, an open one with a skull
    ("crate_x", "ground", -6.38, -6.0, {"yaw": -4}),
    ("crate_slat", "ground", -3.79, -6.4, {"yaw": 6, "size": 0.85}),
    ("skull", "ground", -4.26, -6.4, {"z": CRATE_FILL * 0.85, "yaw": 25}),
    ("bone", "ground", -3.22, -6.2, {"z": CRATE_FILL * 0.85, "yaw": 40, "tilt": 12}),
    # the front right: the wheelbarrow with the dig's finds (dirt, bones, a skull, two gem eggs), inside the footprint
    ("wheelbarrow", "ground", 4.9, -6.3, {"yaw": 100, "size": 0.66, "args": {"gems": ("pink", "teal")}}),  # inside the side wall's line, so from the pit it hides behind the stall (council round 12)
    # the right wall's fossils and its plaque
    ("fossil_bone", "wall_right", -0.75, 2.05, {"args": {"angle": 18}, "size": 0.9}),
    ("fossil_bone", "wall_right", 0.55, 0.95, {"args": {"angle": -24}, "size": 0.9}),
    ("fossil_paw", "wall_right", 0.75, 2.0, {"size": 0.85}),
    ("fossil_paw", "wall_right", -0.9, 0.85, {"size": 0.85}),
    ("loose_brick", "ground", 6.95, 5.0, {"yaw": 35, "extra": True}),
    ("dirt_pile", "ground", 6.5, 3.5, {"yaw": 90, "args": {"seed": 6, "w": 3.4, "d": 2.0, "h": 1.1, "pebbles": 2}, "extra": True}),
]

LAYOUT = {
    "Upgrade": COMMON_FRONT + [
        ("plaque", "wall_right", -1.55, 2.0, {"args": {"icon": "pick"}, "size": 0.72}),
        # on the counter: anvil, plan, hammer, forge
        ("anvil", "counter", -3.2, -3.25, {"yaw": 0, "size": 1.15, "light_args": {"metal": ("steel", "iron_light", "steel2")}}),  # the sheet's dark iron; light steel on the game build (council round 13)
        ("blueprint", "counter", 0.2, -3.4, {"yaw": 82}),
        ("hammer", "counter", 2.0, -4.1, {"yaw": 18}),
        ("forge", "counter", 3.75, -3.2, {"yaw": 0, "size": 0.94}),
        # the back shelves
        ("toolbox", "shelf_low", -3.4, 0.0, {"yaw": 4}),
        ("gears", "shelf_low", -0.6, 0.0, {"size": 1.3}),
        ("plates_stack", "shelf_low", 1.4, 0.0, {"yaw": 10, "extra": True}),
        ("blueprint_roll", "shelf_low", 2.7, 0.1, {"tilt": 5, "extra": True}),
        ("blueprint_roll", "shelf_low", 3.4, -0.1, {"roll": -7}),
        ("pet_carrier", "shelf_high", -3.4, 0.0, {"yaw": 90, "size": 0.84, "extra": True}),
        ("plush_bunny", "shelf_high", -0.9, 0.0, {"yaw": 0, "extra": True}),
        ("crystals", "shelf_high", 0.8, 0.0, {}),
        ("crystal_purple", "shelf_high", 1.75, 0.15, {}),
        ("wire_cage", "shelf_high", 3.5, 0.0, {"size": 0.9, "args": {"d": 2.2}}),
        # the tops of the side walls
        ("vise", "wall_top_left", 0.0, -0.3, {"yaw": -90}),
        ("bottle", "wall_top_left", 0.3, 1.4, {"extra": True}),
        ("lantern", "wall_top_right", 0.0, -1.0, {"size": 0.9}),
        # the pit-side counter (game builds): the lower shelf hangs over it, about 2 studs above its top. In the game camera
        # behind the pit pad the player's character covers the counter from about -2.2 to 2.2 and up to about 3.5 studs, so
        # every good stands outside that band, the low ones on risers above it (the fix council, 2026-12-01); the middle
        # stays clear for the attendant behind the window
        ("riser_box", "pit_counter", -3.55, 0.0, {"args": {"w": 4.2, "d": 2.2, "h": PIT_RISER / U, **PIT_RISER_LOOK}, "pit": True}),
        ("anvil", "pit_counter", -3.55, 0.0, {"z": PIT_RISER, "yaw": 180, "size": 0.95, "args": {"metal": ("steel", "iron_light", "steel2")}, "pit": True}),  # the pit side's own anvil on its block, in the roof emblem's light steel
        ("riser_box", "pit_counter", 3.25, 0.0, {"args": {"w": 3.0, "d": 2.2, "h": PIT_RISER / U, **PIT_RISER_LOOK}, "pit": True}),
        ("hammer", "pit_counter", 3.25, -0.05, {"z": PIT_RISER, "yaw": -15, "size": 1.25, "pit": True}),
        ("blueprint_roll", "pit_counter", 4.62, 0.0, {"size": 1.2, "pit": True}),  # a bright accent, standing; too tall for a riser under the shelf
        # behind the stall: the brazier on its bench, the water bucket, a roll of wire mesh, two crates
        ("brazier", "ground", 6.6, 4.4, {"args": {"bench": True}, "size": 0.75}),  # in the back-right corner, clear of the pit counter
        ("bucket", "ground", 3.6, 6.55, {"yaw": 30, "extra": True}),
        ("wire_roll", "ground", 1.2, 6.4, {"yaw": 80, "extra": True}),
        ("crate_x", "ground", -5.4, 6.0, {"yaw": 4, "extra": True}),
        ("crate_slat", "ground", -2.4, 6.4, {"yaw": -9, "size": 0.85, "extra": True}),
    ],
    "Sell": COMMON_FRONT + [
        ("plaque", "wall_right", -1.55, 2.0, {"args": {"icon": "paw"}, "size": 0.72}),
        ("plush_bear", "ground", -6.38, -6.1, {"z": CRATE_X_TOP, "yaw": 12, "size": 1.3, "args": {"scarf": "orange_cloth"}}),
        # on the counter: a carrier on its box, a treat and a bowl, a lantern; one more lantern hangs from the front beam
        ("riser_box", "counter", -3.1, -3.1, {"size": 0.92}),
        ("pet_carrier", "counter", -3.1, -3.3, {"z": 1.4 * 2 / 3 * 0.92, "yaw": 0, "size": 0.92}),
        ("coin_stack", "counter", 0.3, -3.6, {"size": 1.2}),
        ("coin_stack", "counter", 0.9, -3.0, {"size": 1.0, "args": {"coins": 3}}),
        ("plush_bunny", "counter", 2.0, -3.35, {"yaw": -12, "size": 1.25}),  # an animal where players look
        ("lantern", "counter", 4.1, -3.5, {}),
        ("lantern", "ground", -3.9, -4.3, {"z": 7.3, "args": {"hang": 2.2}, "size": 0.95, "extra": True}),
        # the back shelves
        ("pet_carrier", "shelf_low", -3.2, 0.0, {"yaw": 90, "size": 0.84, "args": {"lid": "carrier2", "tub": "plank2"}}),
        ("hay_bale", "shelf_low", 0.3, 0.0, {"size": 0.62}),
        ("food_bowl", "shelf_low", 2.0, -0.1, {"extra": True}),
        ("treat", "shelf_low", 3.4, 0.0, {"yaw": -30, "extra": True}),
        ("wire_cage", "shelf_high", 3.3, 0.0, {"size": 1.0, "args": {"d": 2.2}}),
        ("plush_bunny", "shelf_high", -0.3, 0.0, {"yaw": 15, "size": 1.1}),
        # the tops of the side walls
        ("lantern", "wall_top_right", 0.0, -1.0, {"size": 0.9, "extra": True}),
        ("food_bowl", "wall_top_left", 0.0, 0.6, {"extra": True}),
        # the pit-side counter (game builds): every good outside the band the player's character covers in the game camera
        # (about -2.2 to 2.2, up to about 3.5 studs), the low ones on risers above it (the fix council, 2026-12-01)
        ("riser_box", "pit_counter", -3.6, 0.0, {"args": {"w": 4.0, "d": 2.3, "h": PIT_RISER / U, **PIT_RISER_LOOK}, "pit": True}),
        ("coin_stack", "pit_counter", -4.2, 0.1, {"z": PIT_RISER, "size": 1.45, "pit": True}),  # coins, what animals are sold for
        ("coin_stack", "pit_counter", -2.85, 0.12, {"z": PIT_RISER, "size": 1.2, "args": {"coins": 3}, "pit": True}),
        ("plush_bunny", "pit_counter", 2.85, 0.0, {"yaw": 8, "size": 1.15, "pit": True}),  # an animal on the pit side, its ears just under the shelf: too tall for a riser
        ("riser_box", "pit_counter", 4.25, 0.0, {"args": {"w": 2.1, "d": 2.1, "h": PIT_RISER / U, **PIT_RISER_LOOK}, "pit": True}),
        ("food_bowl", "pit_counter", 4.25, 0.0, {"z": PIT_RISER, "size": 1.5, "pit": True}),
        # behind the stall: a hay bale, a crate with a bunny on it
        ("hay_bale", "ground", 6.2, 4.85, {"yaw": 90}),  # along the side behind the back-right post, clear of the pit counter
        ("crate_x", "ground", -5.0, 6.0, {"yaw": 5, "extra": True}),
        ("plush_bunny", "ground", -5.0, 6.0, {"z": CRATE_X_TOP, "yaw": 200, "extra": True}),
        ("crate_slat", "ground", 1.4, 6.4, {"yaw": -8, "size": 0.85, "extra": True}),
    ],
}

# Props that get no outline of their own: small things, and things that lie flat on a wall or in a crate. Their
# dark line costs as many triangles again and is hardly seen. A layout line can overrule this with "outline".
NO_OUTLINE = {"bone", "gem_egg", "fossil_paw", "fossil_bone", "treat", "food_bowl", "hammer", "plates_stack", "bottle", "gears", "gear",
              "loose_brick", "blueprint_roll", "crystal_purple", "wire_coil", "skull", "plaque", "crystals"}

# Props that should carry a light in the game: where the light sits in the prop's own frame (brick studs).
# dress() writes each one into the manifest as a socket "Light_<prop>_<n>".
LIGHTS = {"lantern": (0.0, 0.0, 1.15), "forge": (0.0, -1.7, 1.7), "brazier": (0.0, 0.0, 6.3)}

# Vines: (post, turns, leaves, seed, first and last height as shares of the post, where round the post it starts)
VINES = {
    "Upgrade": [("front_left", 1.3, 8, 3, 0.05, 0.98, 200.0), ("back_right", 1.8, 9, 8, 0.02, 0.86, 20.0)],
    "Sell": [("front_left", 1.3, 9, 4, 0.05, 0.98, 200.0), ("back_right", 1.6, 8, 9, 0.30, 0.88, 40.0)],
}
