"""Dig for Animals: every tunable number and colour of the brick kit (stands, landmarks, world pieces).

Units: 1 Blender unit = 1 Roblox stud = 1 brick stud. Front of a stand is -Y, up is +Z, the origin is the middle of
the footprint on the ground. Nothing in the builders is a bare number that Max might want to tune: it lives here.
"""

# ---------------------------------------------------------------- bricks and studs
STUD = {
    # Painted studs are the rule: the vault's measured advice is that real stud geometry (about 20 triangles a
    # stud) does not belong in game meshes. "real": True builds the showpiece version with modelled studs.
    "real": False,
    "pitch": 1.0,  # brick studs
    "radius": 0.30,  # stud diameter 0.6 of the pitch, the toy-brick ratio
    "height": 0.20,
    "sides": 8,  # sides of a real (geometry) stud; shaded round
    "sink": 0.02,  # a real stud starts this far inside its brick (no coplanar faces)
}
PLATE = 0.4  # thickness of a plate, a third of a brick
BEVEL = 0.06  # edge bevel of a brick (one segment)
BEVEL_SMALL = 0.03  # edge bevel of small prop boxes
SMOOTH_DEG = 50  # edges sharper than this stay hard
# Two faces of different shells that lie in one plane, face the same way and overlap flicker in Roblox (z-fighting);
# Blender's renders hide it, and the gate checks shells one by one. Where a part would end flush with another one's
# face, one of the two stops short of it or stands proud of it by "nudge" (brick studs: 0.02 Roblox studs on a stand).
# Parts packed inside a thin form, where the nudge would push them out of it (a gear's crossed teeth, a paw's toe rims,
# straws on a bale, the lines of a plan), step by "stagger" instead. concepts/coplanar_check.py finds such pairs
# (fixed on the stands, 2026-12-02).
COPLANAR = {"nudge": 0.03, "stagger": 0.012}

# ---------------------------------------------------------------- outline (the dark line of the concept sheets)
OUTLINE = {
    "width": 0.07,  # studs the outline shell stands out from the big forms (the sheets' line is about 0.08)
    "width_small": 0.045,  # for thin things: tool handles, vines, bones
    "colour": "#1E130B",
}

# ---------------------------------------------------------------- painted studs (drawn into the texture on upright faces)
DECAL = {
    "cap": 0.27,  # radius of the painted stud top
    "ring": 0.34,  # outer radius of the dark ring round it
    "ring_strength": 0.70,  # the ring is a deep shade of the brick's own colour, this strong
    "ring_gamma": 1.9,
    "shadow_shift": (0.045, -0.06),  # the drop shadow sits this far right and down of the stud
    "shadow_radius": 0.385,
    "shadow_strength": 0.34,
    "cap_lift": (1.30, 0.34),  # the painted top goes toward the brick's colour times this, this far
    "shine_inner": 0.13,  # the highlight arc on a painted stud: from, to (radius)
    "shine_outer": 0.21,
    "shine": (1.75, 0.5),  # it goes toward the colour times this, this far
    "grain_strength": 0.16,  # dark streaks on wood
    "grain_scale": (0.45, 7.0),  # noise scale along and across the grain
}

# ---------------------------------------------------------------- the painted texture (baked)
BAKE = {
    "size": 1024,  # the default; SIZES below can set another one per mesh
    "sizes": {"Frame": 1024, "Roof": 1024, "Counter": 1024, "Props": 1024},
    "samples": 48,
    "margin_px": 4,  # colour bleed round each UV island
    "island_margin": 0.004,  # gap between UV islands (share of the texture)
    "angle_limit": 66,
    "stud_strip": 0.09,  # share of the texture kept for the shared stamps of real studs
    "light": (-0.12, -0.30, 0.95),  # mostly from above, a little from the front left of the stand
    "shadow": (0.30, 0.56),  # light level where the shadow shade starts and ends
    "shadow_depth": 0.72,  # how far a face in shadow goes to the shadow shade (1 = all the way)
    "shadow_gamma": 1.55,  # shadows are the colour raised to this power: darker and richer, never grey
    "shadow_tint": (0.80, 0.74, 0.88),
    "shine": (0.86, 1.0, 0.22),  # light level where the highlight starts and ends, and its strength
    "shine_colour": (1.0, 0.97, 0.90),
    "ao_distance": 1.2,  # soft contact shadow
    "ao_dark": 0.60,
    "sky_distance": 12.0,  # how far the open sky is looked for (darkens the inside under the awning)
    "sky_dark": 0.70,
    "ink_distance": 0.30,  # creases closer than this get an ink line
    "ink_range": (0.50, 0.68),  # occlusion where the line is full and where it ends
    "ink_strength": 0.80,
    "ink_gamma": 2.3,  # the ink is the local colour raised to this power, mixed with the outline colour
    "ink_mix": 0.45,
    "ground": True,  # a ground plane takes part in the bake (contact shadow at the feet)
}
PREVIEW_GLOW = 0.45  # how much of the painted texture shows unlit in review renders (Roblox ambient is bright)

# ---------------------------------------------------------------- the hub's stall slot (from gen/WorldConfig.luau)
SLOT = {
    "half_width": 8.0,  # Surface.stationSize is 16 x 16: nothing of a stand may reach further sideways
    "half_depth": 8.0,  # ... nor further to the front or back: the generator's own props stand round each stall's foot (Hub.stationFoot) and HubTests.stallsInPaths checks the footprint
    "margin": 0.25,  # studs kept clear inside every limit above, the outline shell counted (council round 5: 0.02 was too close)
    "max_height": 21.0,  # the generated stall's sign tops out about 21 studs up; higher hides the Dig Tower's biome map from plots (HubTests.mapSight)
    "prompt_out": 13.0,  # Surface.stationPromptOut: the prompt pad's middle, studs in front of the stall's middle
    "prompt_pad": (8.0, 5.0),  # stall.promptPad: its width and depth
    "prompt_out_pit": 11.0,  # stall.promptOutPit: the pit-side pad's middle, studs behind the stall's middle (stalls serve both sides)
    "npc": (0.0, -2.15),  # HubBuild.station's NpcMarker (the attendant, tag StationNPC), kit frame: halfway between the two counters (z -4.5 and 5), one shelf depth (2.4) toward the path
    "npc_size": 2.0,  # HubParts.npcMarker is 2 x 2 studs
    "npc_height": 5.5,  # the attendant's height: check_glb counts the model's vertices in the marker's square up to this
    "icon_height": 25.5,  # Hub.icon.height: the floating icon's centre above the grass (measured in Studio, 2026-11-30)
    "tolerance": 0.02,
}

# A model may reach further sideways than the stall slot where the hub has the room and Max chose it (half widths, the
# margin still applies): the leaderboards, three full-size boards in a shallow U, about 22.5 studs across (Max,
# 2026-12-02: "B: full size, 30°", over a version that kept the 16-stud slot with 6-stud boards). The hub's Station7 has
# that room with the built 6 plots (about 5 studs clear of plot 4's path, kit/research/leaderboard_hub_slot_v001.md);
# with 8 plots it would be tight. The hub's own tests decide at the swap.
SLOT_HALF_WIDTH = {"LeaderboardStand": 11.75}

# How many hub slots each game model would fill (gen/WorldConfig.luau, Config.Stations: Sell1 to Sell3, Upgrade,
# Rebirth); make_import_notes.py counts the hub's unique meshes with it (the hub's budget check warns above half).
HUB_USES = {"SellHubStand": 3, "UpgradeHubStand": 1, "RebirthLandmark": 1, "LeaderboardStand": 1}  # the leaderboards joined the hub (Station7) on 2026-12-02

# The manifests that build_landmark.py writes into a build folder, one per landmark model (its MANIFEST): the rebirth
# ring's and the leaderboards'. make_studio_data.py and make_import_notes.py read each one that is there.
LANDMARK_MANIFESTS = ("landmark.json", "leaderboard.json")

# The two mark cubes (<Model>_MarkO at the origin, <Model>_MarkF this far in front): check_glb.py fails a file whose
# marks are off by more than the tolerance, and StandSetup refuses an import whose marks are (a wrong Scale unit).
MARKS = {"front": 2.0, "tolerance": 0.01}

# ---------------------------------------------------------------- Studio (written into studio/StandData.luau)
STUDIO = {
    "tint": 0.85,  # MeshPart.Color of the painted meshes: below 1 keeps the texture from washing out in sunlight (the shovels needed 0.74)
    "neon_value": 0.8,  # Neon shows brighter and yellower than its Color (measured on the shovels)
    # a PointLight per prop that glows: brightness, range in studs, colour. Dimmed at Max's choice (2026-12-01, after the
    # goods council, all three seats for it): at 1.2-1.8 and 12-18 studs they washed the Upgrade stand's pit side orange,
    # bleached its awning and left a warm pool on the grass by day; the Neon glow meshes still glow on their own.
    "lights": {"lantern": (0.9, 8, "#FFD27A"), "forge": (0.9, 8, "#FF9A3C"), "brazier": (0.9, 8, "#FF8A2A")},
    # The hub's floating test (gen/LihFolkWorld.luau, auditWorld) casts its rays from 0.05 studs above a unit's lowest
    # point. The outline shell dips below a model's origin, so on the grass those rays would start inside the ground
    # and miss it: the stall reads as floating (Phase 2 code review, 2026-11-30). StandSetup lifts each model so its
    # lowest vertex (measured on the GLB by check_glb.py) sits this far above the ground; the pivot stays on the ground.
    "ground_clearance": 0.02,
    # The invisible part that carries the sockets: this size, no shadow (the hub's budget check warns on small parts
    # that cast one), its bottom on the model's origin plane so it never reaches below the ground.
    "root_size": 0.2,
    # Text on the boards (the roof sign, the back panel's plate): SurfaceGui PixelsPerStud. The boards are small (a
    # 7.3-stud sign), so twice the generator's 20 keeps a short word crisp (the vault: 20 to 50 for a shop sign).
    "sign_pixels": 40,
    # The ring's ProximityPrompt.MaxActivationDistance: the pad's far corners are 12.2 studs from its button, and the
    # Studio test's council asked a margin for touch players (2026-12-01).
    "prompt_reach": 14,
}

# ---------------------------------------------------------------- export
EXPORT = {
    "strip_buried": True,  # the GLB leaves out faces nobody can see (buried in another shell, on the ground)
    "strip_max_diff": 0.0015,  # the stripped model may differ from the whole one by at most this (mean, 0 to 1) in any review view
    "strip_max_pixels": 0.0005,  # and at most this share of a view's pixels may change clearly (a hole shows as a patch)
}

# ---------------------------------------------------------------- review renders
RENDER = {
    "background": "#5E5A54",  # the grey of the concept sheets
    "panel": (600, 448),  # one panel of a concept sheet, pixels
    "hero": (1600, 1200),
    "samples": 32,
    "sun": (("Key", 2.2, (48, 0, -38), True), ("Fill", 0.7, (72, 0, 52), False), ("Rim", 0.45, (118, 0, 150), False)),
    "ambient": 0.55,
}

# ---------------------------------------------------------------- colours (lit colours; the bake paints the shadows)
# Sampled from the two concept sheets (research/palette_*_kmeans_v001.txt and sample_spots.py), then lifted toward
# the game's bright look: the sheets are drawn dark, like a viewport.
PALETTE = {
    "ink": "#1E130B",
    # wood and brick
    "post": "#6F5636",
    "post2": "#644C2F",
    "post3": "#7A6140",
    "beam": "#5E4629",
    "cap": "#76593A",
    "plinth": "#4A3521",
    "plinth2": "#403019",
    "plinth3": "#553D26",
    "plank": "#7B6242",
    "plank2": "#6E5638",
    "plank_light": "#CEA06E",  # WorldConfig Hub.colors.woodLight: the generated stall's pit-counter top
    "plank_light2": "#BE9262",
    "plank_mid": "#A98054",  # between the dark crate wood and the light counter top: the pit side's panel
    "parchment": "#EFE3C4",  # the sign boards' plain faces (props_signs.sign_board) and the back panel's word plate
    "crate": "#8A6C45",
    "crate2": "#75593A",
    "crate_dark": "#5A4329",
    "handle": "#8C6A40",
    "handle_red": "#A8432B",
    # awning and cloth
    "white": "#E6E4DB",
    "white2": "#D2D0C6",
    "green": "#49B62F",
    "green2": "#3FA428",
    "green_cloth": "#3A9E27",
    "red": "#C23D33",
    "red2": "#AD332B",
    "red_cloth": "#96302A",
    "purple": "#965AE1",  # WorldConfig.StationGroups.power
    "purple2": "#8048C8",
    "purple_cloth": "#7A45BE",
    "yellow": "#F2BE28",  # WorldConfig.StationGroups.sell
    "yellow2": "#DCA51E",
    "yellow_cloth": "#D99B1E",
    "cream": "#FFFCF0",  # WorldConfig.StationGroups.sell.second
    "lavender": "#F0E6FF",  # WorldConfig.StationGroups.power.second
    "amber": "#E1A014",  # the sell stall's awning: a deeper yellow than the group's greybox 242,190,40
    "amber2": "#C98C10",
    "white_cool": "#E4E7EA",
    "orange_cloth": "#B8461E",
    "mud": "#8A6238",
    "mud2": "#7A552F",
    "cloth_edge": "#C9C6B8",
    # ground things
    "dirt": "#6F5840",
    "dirt2": "#5E4932",
    "dirt_light": "#8A7052",
    "grass": "#62A845",
    "grass2": "#4C8F37",
    "leaf": "#4F9A3A",
    "leaf2": "#3F8030",
    "vine": "#4E3B22",
    "stone": "#8A8378",
    "stone2": "#746E65",
    "bone": "#E0D6C2",
    "bone2": "#C9BDA6",
    # metal
    "iron": "#4A4E52",
    "iron2": "#3A3D41",
    "iron_light": "#70757A",
    "steel": "#8C9197",
    "steel2": "#A7ACB1",
    "tray": "#7F7B74",
    "tray2": "#6A665F",
    "rubber": "#2A2826",
    "wire": "#8E9296",
    "brass": "#C79A3E",
    # upgrade workshop
    "forge": "#84766A",
    "forge2": "#6D6157",
    "forge_dark": "#2B2019",
    "toolbox": "#8A4A2A",
    "toolbox2": "#73391F",
    "blueprint": "#5C82C4",
    "blueprint_line": "#DCE8F7",
    "blueprint_dark": "#3F62A0",
    "water": "#62A0DC",
    "water2": "#4C86C2",
    "crystal_green": "#7FE7A6",
    "crystal_green2": "#3FB878",
    "crystal_purple": "#C596E6",
    "crystal_purple2": "#8E62B8",
    # sell stand
    "carrier": "#B5A58C",
    "carrier2": "#9C8C74",
    "carrier_door": "#5A5650",
    "hay": "#D6B45E",
    "hay2": "#BD9A48",
    "bunny": "#E3C2B6",
    "bunny2": "#F2E6DE",
    "bunny_ear": "#E59A9A",
    "bear": "#A97C4F",
    "bear2": "#D2AA7A",
    "treat": "#C9A36A",
    "paw": "#D9CDBA",
    "lantern": "#33302B",
    "sign": "#9A7B50",
    "sign_text": "#3B2A18",
    # colours the props files brought (merged by merge_colours.py)
    "gem_pink": "#E8679A",  # props_dig.py
    "gem_pink2": "#B5477C",  # props_dig.py
    "gem_teal": "#5FD3C4",  # props_dig.py
    "gem_teal2": "#36A093",  # props_dig.py
    "tray_rim": "#A8A297",  # props_dig.py
    # glow (these become Neon parts in Roblox: one colour per mesh)
    "glow_orange": "#FF8A2A",
    "glow_yellow": "#FFD95A",
}

# ---------------------------------------------------------------- the stall frame both stands share
# Counted on the concept sheets (research/crops): the awning is 21 brick studs wide in 7 stripes of 3, the posts are
# 2 x 2. The hub's stall slot is 16 x 16 x 14 Roblox studs with a 12 x 3.5 x 2 counter, so one brick stud of a stand
# is 2/3 of a Roblox stud: the awning comes to 14 studs, the posts to 1.33. Every length below is in BRICK studs.
BRICK = 2.0 / 3.0  # Roblox studs per brick stud of a stand
STALL = {
    "slot": (16, 16, 14),  # Roblox studs: width, depth, height (WorldConfig.Surface.stationSize)
    "post": 2,  # posts are 2 x 2
    "post_x": 8.5,  # middle of a post from the middle of the stall
    "front_y": -5.0,  # middle of the front posts
    "back_y": 3.5,  # middle of the back posts
    "wall": ((5, 5, 5, 5), (4, 6, 6, 4)),  # the dark wall under the counter: brick lengths, course by course
    "wall_course": 2,  # height of one of those courses
    "wall_depth": 3,
    "band": (7, 7, 7),  # the course on top of it, which stands out a little: brick lengths
    "band_depth": 4,
    "side_wall": 6,  # length of the side walls behind the front wall
    "counter_top": 0.4,  # the wooden top between the front posts
    "counter_planks": 3,
    # The pit-side counter (game stands: the hub's stalls serve the ring path and the pit). It stands under the back
    # shelves between the back posts, as deep as the shelves, its top as high as the front counter's.
    "pit_wall": ((5, 5, 5), (4, 7, 4)),  # its wall: brick lengths, course by course (15 between the posts)
    "pit_wall_inset": 0.3,  # the wall stands this far behind the band on the pit side
    "pit_wall_course": 1.5,  # its wall courses are this high (the front's are 2): its top at 2.9 studs, so the window over it is 2.2 studs (council round 12)
    "pit_kick": (0.6, 0.25, "plank_light2"),  # a light plank strip along its foot: height, depth, colour, so the base separates from the posts from behind
    "panel_emblem_size": 1.0,  # the emblem on the back panel's pit face (look "panel_emblem": kind and colour), in the framed panel's upper half (1.25 when it filled the panel alone)
    # A plain parchment plate across the framed panel's lower half, right above the pit window: Studio writes the
    # station's word on it (sockets PanelWord, PanelWordSize), so the pit side says what the stall is (the Studio test's
    # council, 2026-12-01). Width, height (brick studs), colour; the gap it keeps from the frame's bottom bar and from
    # the emblem above.
    "panel_word": (12.4, 2.4, "parchment"),
    "panel_word_gap": 0.25,
    # A name board on the middle of the awning's front flap, facing the ring path: Studio writes the station's 3-8 word
    # label on it (sockets LabelPlate, LabelPlateSize), as the back panel's plate carries it toward the pit (Max,
    # 2026-12-01: "Word plus label plate", then "Yes, with the re-upload"). Its parchment face (width, height, brick
    # studs, the same as the pit plate's, so the label is as big), its colour, the dark board behind it (border round
    # the face, thickness, colour), and how far in front of the flap it hangs. Two plain boxes and one outline: 36
    # triangles (Sell had 46 left of its 17,000).
    "label_board": (12.4, 2.4, "parchment", 0.35, 0.5, "beam", 0.05),
    # The low goods on the pit counter stand on wooden risers this high (Roblox studs): in the game camera behind the pit
    # pad the player's character hides the counter up to about 3.5 studs within about 2.2 studs of its middle; on the
    # risers the goods' tops clear that line and stay under the lower shelf (about 5.1) (the fix council, 2026-12-01).
    "pit_riser": 0.5,
    "pit_drape_drop": 2.6,  # how far its cloth hangs below the lip, at its point: the same pointed drape as the front's (council round 10)
    "back_panel": (0.2, 17.0, "plank_mid"),  # light wood: a dark panel made the back view one brown slab and the shelf goods low-contrast (council round 11)
    "back_panel_trim": 1.0,
    "back_panel_frame": (0.35, 0.8, "beam"),  # a dark frame inset on the panel's pit face: bar width, inset from its edges, colour; it reads as a sign board, not a slab (council round 13)
    "pit_awning": (1.2, 0.3, 12.0, 3.0),
    "pit_awning_lift": 0.4,  # its hinge this far above the lower shelf's top, so the goods' heads clear its edge from the pit camera (council round 14)  # a short striped awning over the pit window: depth, thickness, tilt down (degrees), stripe width; short and high enough not to hide the window from a third-person camera  # a band in the stall's roof colour along the panel's top, so the back carries the stall's colour  # game stands: a plank panel behind the shelves, from the lower shelf up to this height (thickness, top, colour), so from the pit the counter stands against a wall and from the front the goods against a backdrop
    "pit_lip": (0.8, 0.35),  # a light lip along its pit edge, height and depth: the counter's edge reads from any side (council round 9)
    "pit_top_overhang": 0.5,  # its light plank top reaches this far past the posts on the pit side, so it reads as a counter (council round 8)
    "front_post": (3, 3, 3, 3),  # heights of the bricks of a front post (it stands on the band; its top ends inside the awning)
    "back_post": (4, 3, 3, 4, 4, 4),  # and of a back post (it stands on the ground)
    "awning_width": 21,  # 7 stripes of 3
    "stripe": 3,
    "stripes": "ABABABA",  # A the stand's colour, B white
    "tiers": (4, 4, 4),  # the awning steps up in tiers: depth of each, front to back
    "tier_step": 0.6,  # each tier sits this much higher than the one in front
    "tier_thick": 2,  # the awning's bricks are two studs thick: the front tier's face is the hanging flap
    "awning_pitch": 12.0,  # degrees: low at the front
    "awning_front": (-7.5, 15.9),  # y and z of the awning's lower front edge (15.9 brick studs = 10.6 studs): 8.5 above the counter, the sheet has 9.2
    # mud on the awning: (tier, middle x, middle y on the tier, half width, half depth, seed)
    "mud": ((1, -8.3, 2.2, 1.7, 1.1, 3), (0, 7.2, 2.3, 2.3, 1.2, 5), (0, 2.8, 3.2, 1.0, 0.45, 8)),
    "mud_thick": 0.12,
    "mud_flap": (9.2, 0.55, 0.85, 0.6, 9),  # a blob on the flap's lower right: x, z above its lower edge, half width, half height, seed
    "fringe_stripes": (3, 5),  # the stripes whose flap ends in torn cloth
    "fringe": (0.25, 0.9),  # shortest and longest tear
    "fringe_step": 0.6,
    "panel": (2.4, 2.0, 2.2, 0.22, 0.16),  # two framed panels on the front wall: width, height, from each end, frame width, how far it stands out
    "cap": (2, 1),  # the brick on top of a back post: width, height
    "collar": (2.6, 0.3),  # the wider plate under it
    "beam": (1, 2),  # side beams: thickness, height
    "beam_z": 14.5,  # their underside
    "beam_y": (-7.0, 5.5),  # they run from here to here
    "front_beam_z": 14.8,
    "back_beam_z": 17.0,
    "brace": (0.7, 3.6),  # the slanted braces at the back: thickness, length
    "shelf_z": (8.1, 11.3),  # tops of the two back shelves: the sheets' 2.55 and 5.8 above the counter top (5.5); at 10.0 and 13.2 the awning hid the upper one (audit, council round 4)
    "shelf_depth": 2.6,
    "shelf_thick": 0.4,
    "drape_inset": 0.2,  # the cloth stops this far from the posts
    "drape_drop": 3.0,  # how far its tip hangs below the counter's top
    "drape_notch": (2.4, 0.55),  # a small cut right of the middle: where, how deep
    "drape_thick": 0.14,
    "sign": (12.0, 3.6),  # the sign board on the roof: width, height (brick studs); its face is left plain for Studio
    "sign_in": 1.6,  # the board stands this far in from the roof's back edge ...
    "sign_sink": 0.14,  # ... and this far down into the top tier (the slope across its thickness)
    "jitter": 0.06,  # how far a post brick sits off its neighbour (handmade look)
    "jitter_yaw": 1.6,  # degrees
    "seed": 11,
}

# One entry per stand: which colours go on the shared frame, and whose props it gets (stand_layouts.LAYOUT).
# Upgrade and Sell carry the colours of Max's concept sheets (green and red): the reference builds, compared with
# the sheets. The Hub entries are the same stands in CP1's group colours (WorldConfig.StationGroups: power purple
# with lavender, sell yellow with cream). Max chose one stall build for all 12 stations in those colours (recorded
# by the Phase 2 session, ART_LOG.md, 2026-11-30): the Hub entries are the ones for the game.
STANDS = {
    "Upgrade": {"awning": ("green", "green2"), "white": ("white", "white2"), "drape": "green_cloth", "fringe": ("cloth_edge", "green2"), "layout": "Upgrade"},
    "Sell": {"awning": ("red", "red2"), "white": ("white", "white2"), "drape": "red_cloth", "fringe": ("cloth_edge", "red2"), "layout": "Sell"},
    # The game builds also carry a sign board with an emblem and the lighter dressing (the council review of
    # 2026-11-30: from 30 to 60 studs the stalls did not say what they do, and the front was cluttered). The Sell
    # awning is a deeper amber than the group's greybox yellow, with white stripes and an orange cloth: in the
    # group's own yellow and cream the stall was one yellow mass against the sand path (all three seats).
    "UpgradeHub": {"awning": ("purple", "purple2"), "white": ("lavender", "white2"), "drape": "purple_cloth", "fringe": ("cloth_edge", "purple2"), "layout": "Upgrade",
                   "sign": True, "emblem": "anvil", "light": True, "pit_counter": True, "back_panel": True, "panel_emblem": ("anvil", "purple"),
                   "label_board": True},
    "SellHub": {"awning": ("amber", "amber2"), "white": ("white_cool", "white2"), "drape": "orange_cloth", "fringe": ("cloth_edge", "amber2"), "layout": "Sell",
                "sign": True, "emblem": "coin", "light": True, "pit_counter": True, "back_panel": True, "panel_emblem": ("paw", "orange_cloth"),
                "label_board": True},
}
DEFAULT_STANDS = ("Upgrade", "Sell")

# ---------------------------------------------------------------- the rebirth landmark: the Go-Again Ring (Roblox studs)
# The judging panel's pick (research/rebirth_panel_v001.json: all three seats, 120 of 150): a giant "go again"
# arrow of ten bricks standing on a dug-in plinth, a fat gold up-arrow inside the loop. One brick's inlay lights
# per rebirth (ten Neon meshes GlowStep01..10); at ten the loop closes and a star stands on top (GlowMax).
REBIRTH = {
    "ring": (7.5, 4.9),  # the ring's outer and inner radius
    "ring_depth": 3.0,
    "ring_y": 1.8,  # the middle of its thickness, studs back from the middle of the slot
    "ring_sink": 0.2,  # it sits this deep in the plinth
    "steps": 10,  # ten bricks ...
    "step_arc": 30.0,  # ... of 30 degrees: the loop runs clockwise from 3 o'clock round to 1 o'clock, seen from the front
    "arc_pieces": 3,  # straight pieces per brick
    "chamfer": 0.2,
    "rib": (1.2, 0.08),  # a bone rib in every joint: degrees it covers, how far it stands out
    "head": (5.2, 3.5),  # the loop's arrowhead at 1 o'clock: across the band, along the loop
    "track": (6.2, 1.1, 24.0, 0.2, 0.13),  # the count track on the front: middle radius, width, degrees per inlay, thickness, how far an inlay stands out
    "arrow": (2.0, 3.0, 5.0, 4.2, 2.0, 0.8),  # the up-arrow inside the loop, a thick cut-out: shaft width, shaft height, head width, head height, thickness, gap above the ring's inner bottom
    "end_pieces": 10,  # the half-round end of the loop's open tail: how many pieces round it
    "head_taper": 0.4,  # the loop's arrowhead thins toward its tip by this share, so it reads as a point from every side
    "plinth": ((14, 7, 3), (10, 6, 2)),  # two bricks, brick studs: lower, upper
    "chock": (3, 6, 2),  # the two bricks that wedge the ring, brick studs
    "chock_x": 3.7,
    "mound": (15.2, 8.9, 2.9),  # the dirt the plinth is dug into: width, depth, height (8.9 keeps its back inside the footprint's margin)
    "mound_y": 2.9,
    "post": (4, 4, 3),  # the button's post, brick studs: low, so the button reads as a button, not a pillar
    "post_y": -3.6,  # in front of the plinth, so nothing hides the button and it does not cover the inlays (council, 2026-11-30)
    "button": (1.6, 0.8, 20.0),  # the button: radius, height, tilt toward the player in degrees
    # The player stands on the hub's own prompt pad (SLOT.prompt_out in front of the slot's middle), as at every station.
    "star": (1.3, 0.5),  # the star at ten rebirths: radius, thickness
    "stakes": ((-6.95, -2.6), (6.95, -2.6), (-6.95, 7.0), (6.95, 7.0)),  # inside the footprint's margin (kit_config.SLOT)
    # A plaque on two stakes in front of the base, on the Dig Tower's side (the attendant stands on the other side):
    # Studio writes the station's 3-8 word label on it (sockets LabelPlate, LabelPlateSize), as on the stands' name
    # boards (Max, 2026-12-01). Middle x, y (studs), the parchment face's width and height, its lower edge above the
    # ground, the frame round it, the board's thickness, the stakes' radius. Its right edge stays 0.5 clear of the
    # button's post; the fence's front stake stands behind it. Raised and made as tall as the stands' plates after the
    # plate council (2026-12-01: at 1.0 to 2.9 it sat below the button, small from the path); its top at 3.6 stays
    # under the sight line from the player's camera to the ring's lowest inlays (about 4.9 at the plaque).
    "plaque": (-4.6, -5.2, 5.0, 1.6, 1.5, 0.25, 0.3, 0.16),
    "stake": (0.27, 3.0),
    "rope_z": 2.4,
    "shovel": (6.3, 3.3, 0.9, 0.9),  # x, y, z of the blade's tip and size
    "colours": {"ring": "#965AE1", "ring2": "#8A4FD6", "rib": "#ECE0C6", "track": "#5E4C8E", "gold": "#FFC428", "gold2": "#F0B020",
                "arrow": "#C07A14", "arrow2": "#A86A12",
                "plinth": "#6B4A2E", "plinth2": "#7A5736", "mound": "#8B5E3C", "mound2": "#B07C4E", "bank": "#9A6B42", "bank2": "#B88A56",
                "stake": "#8C6A40", "rope": "#E0D6C2", "bone": "#E0D6C2", "button": "#E89A18", "inlay": "#E89A18"},  # one warm gold for everything that is earned or pressed (council round 3)
}

# ---------------------------------------------------------------- the Coilstone, the second rebirth option (Roblox studs)
# A giant spiral fossil shell stood on edge at a dig: ten chambers along its outer coil, each bigger than the
# last. The game shows one more band per rebirth (ten Neon meshes, hidden until earned).
COILSTONE = {
    "centre_y": 1.0,  # the coil stands this far back from the middle of the slot (its x and height are measured from its own outline)
    "mouth_radius": 6.1,  # the coil's centre line at its outer end, studs from the middle
    "mouth_angle": 62.0,  # where the coil ends, degrees anticlockwise from the right as seen from the front
    "growth": 2.0,  # the coil is this many times wider after one full turn
    "turns": 2.2,
    "bar": 0.40,  # the bar's radius as a share of its distance from the middle (0.33 would leave gaps between the turns)
    "flat": 0.92,  # the bar's thickness front to back, as a share of its width
    "stations_per_turn": 18,
    "sides": 10,
    "chambers": 10,
    "chamber_arc": 45.0,  # degrees of coil per chamber: ten of them cover the last one and a quarter turns
    "joint_pinch": 0.16,  # the bar narrows this much at each chamber joint
    "rib_arc": 3.2,  # a rib at each joint: degrees of coil it covers
    "rib_size": 0.97,  # and its radius as a share of the bar's (it fills the pinch and stands a little proud of it)
    "band_arc": 20.0,  # a band covers this much of its chamber
    "band_proud": 0.14,  # and stands this far off the shell
    "heart": (1.15, 2.6),  # the crystal in the middle: radius, length (it points at the player; a twin points back)
    "dais": ((10, 8, 1), (8, 6, 1)),  # the stepped base in brick studs: (width, depth, height) of each step, bottom first... times 2 x 2 bricks
    "dais_y": 1.0,  # the dais's middle, studs back from the middle of the slot
    "sink": 0.9,  # the shell sits this deep in the dirt bed
    "bed": (11.0, 6.4, 2.4),  # the dirt bed on the dais: width, depth, height
    "pad": (2.2, 0.4, -6.2),  # the standing pad: radius, height, y of its middle
    "stakes": ((-7.2, -3.2), (7.2, -3.2), (-7.2, 5.4), (7.2, 5.4)),  # the dig fence's posts (x, y)
    "stake": (0.28, 3.1),  # their radius and height
    "rope_z": 2.5,
    "colours": {"shell": "#E6DCC6", "shell_joint": "#C9BDA6", "band": "#FFC428", "heart": "#965AE1", "lip": "#F2C230", "mouth": "#33245A",
                "pad": "#D9CDB8", "pad_ring": "#965AE1", "dais": "#6B4F36", "dais2": "#7A5B3E", "bed": "#8A7052", "bed2": "#6F5840",
                "stake": "#8C6A40", "rope": "#E0D6C2", "flag": "#965AE1", "chock": "#968476"},
}

# ---------------------------------------------------------------- the leaderboards: "The Dig Cup" (Roblox studs; _u = brick studs)
# Max asked for boards for top money, top playtime and top diggers, built like the stands (2026-12-01). Four designers
# blocked out concepts (concepts/) and three blind judges picked "The Dig Cup" (research/leaderboard_panel_v001.json):
# three boards in a U that opens to the ring path, a cup of studded gold bricks behind the middle one, for the hub's
# Leaderboards slot (Station7). Grafted as the judges asked: the stands' stepped, fringed, muddy awning over each board;
# a chunky cup with no modelled word (the hub's floating icon already says TOP; socket Cup is its anchor); the diggers
# board in the pit rim's hazard yellow with dark stripes instead of navy (too near the shop's blue). No text is
# modelled: each board's list face and title plate are plain parchment that Studio covers with a SurfaceGui, fed by the
# server (sockets Board<Key>, Board<Key>Size, Board<Key>Aim and the same with Title; the wings are turned, and sockets
# carry no turn, so the Aim point says where a face looks).
LEADERBOARD = {
    "y0": 0.4,  # the middle board's face, studs behind the slot's middle; the U's two joints lie on this line
    "board_u": 12,  # the middle board is 12 brick studs wide (8.0 studs): its list face 7.5 wide, rows about 0.43 studs
    "wing_u": 12,  # and each wing
    "thick": 0.45,  # its plank back
    "turn": 30.0,  # degrees the two wings turn in. Max, 2026-12-02: "more straight" (at 66.5 the 8-stud boards fitted the 16-stud slot,
                   # but the side boards faced each other); at 30 the three boards read as one row from the path and the set is
                   # about 22.5 studs wide (SLOT_HALF_WIDTH)
    "wing_dz": 0.04,  # the wings stand this much higher than the middle board: no two faces in one plane at the joints
    "plinth_u": 2,  # the studded plinth under each board: 2 brick studs high and deep (a ledge in front of the face)
    "kick": 0.6,  # a wide frame bar on the plinth under the face: the last rows clear a reader's own avatar (the concept panel)
    "frame_bar": 0.25,  # the wooden bars round the face
    "face_h": 9.0,  # the list face's height (10 rows, a footer)
    "band": 1.9,  # the trim band over the face, in the board's dark colour
    "title": (6.9, 1.25, 0.73),  # the parchment title plate on it: width, height, its middle above the band's foot (low on the band: seen from above, the awning's flap must not cover it; the model council, 2026-12-01)
    # the awning over each board (brick studs): stripes across (colour, white, colour, white, colour), the tiers front to
    # back (depth, thickness), how much higher the back tier steps, its pitch (degrees), its flap's lower edge below the
    # band's top (studs). The ends are cut on the mitre at the U's joints, so the three awnings meet as one canopy.
    "stripes_u": {12: (2, 2, 4, 2, 2), 11: (2, 2, 3, 2, 2), 10: (2, 2, 2, 2, 2), 9: (1, 2, 3, 2, 1), 8: (1, 2, 2, 2, 1)},  # by board width
    "tiers_u": ((1, 2), (1, 2)),  # 1.33 studs deep: at 2.0 the flap hid the title plates from any camera more than 15 degrees above them (the model council)
    "tier_step_u": 0.6,
    "pitch": 9.0,
    "flap_drop": 0.05,
    "fringe": ((0, 4), (0.1, 0.22), 0.5),  # torn cloth under these stripes, shortest and longest tear, spacing: clear of the title plate
    "mud": ((0, 0.9, 0.7, 1.1, 0.45, 51), (1, -1.6, 0.5, 0.8, 0.35, 52)),  # (tier, middle x, middle y on the tier, half width, half depth, seed), brick studs
    "mud_flap": (2.6, 0.6, 0.55, 0.38, 53),  # a blob on the flap: x, z above its lower edge, half width, half height, seed (brick studs)
    "posts_u": (4, 3, 4, 3, 4, 3, 2),  # the 2 x 2 brick posts behind the U's joints (bottom first), with a collar and a cap
    "post_back": 0.95,  # their middles stand this far behind the joints
    # the boards: key -> (awning colour, its second stripe, trim band, side: -1 left wing, 0 middle, 1 right wing, the
    # board's own colour for its pennant). Money ruby with gold coins (not green, no "$"); Playtime teal (not purple);
    # Diggers the pit rim's hazard stripes, dark first: with yellow first its wide middle stripe ran into the gold cup
    # above it from the path pad (first build), and the judges had asked that the cup not swallow the middle board.
    "boards": {"Money": ("#C7303C", "white_cool", "#98222D", -1, "#C7303C"), "Diggers": ("#3B2F25", "#F2BE28", "#3B2F25", 0, "#F2BE28"),
               "Playtime": ("#14968C", "white_cool", "#0D7068", 1, "#14968C")},
    "back": "plank_mid",  # the boards' plank backs: light wood
    "brace": (0.3, 0.16),  # battens and a brace on the wings' backs, which face the neighbouring stalls: width, depth
    # the pedestal behind the middle board and the cup on it
    "pedestal_u": (8, 5, (5, 4, 4, 4, 4)),  # width, depth, courses: its top at 14 studs, hidden behind the middle awning
    "pedestal_colours": ("#6B4A2E", "#7A5736"),  # the ring's plinth browns
    "cup_u": 5,  # the cup's thickness, brick studs (3.33 studs, the pedestal's depth): at 4 its mouth was a slot from above (the model council)
    "cup": {"foot": (5.8, 0.5, 3.1), "stem": (1.6, 0.8), "knot": (2.7, 0.45), "bowl": (8.2, 4.55, 1.9), "handle": 0.6, "rim_u": 13},  # the foot and stem hide behind the middle awning from the path, so the bowl takes their height (the model council: bigger from afar)  # foot: width, height, top width; stem: width, height; knot: width, height; bowl: top width, height, flat bottom
    "cup_colours": {"gold": "#F4C430", "gold2": "#E3A41E", "dark": "#C38A1A", "inlay": "#A8701A", "rib": "#ECE0C6", "inside": "#8C5A12"},
    "shovels": (3.5, 33.0, 0.07),  # the crossed shovels on the bowl, front and back: length, lean from upright (degrees), how far they stand out
    # the emblems on the wings' awnings: (size, how far back on the awning, yaw toward the ring path as a share of the turn)
    "hoard": (1.1, 0.15, 0.7),
    "hourglass": (1.2, 0.15, 0.7),
    "emblem_out": 1.3,  # the emblems stand this far from a wing's middle toward its outer end: off the middle title in a high diagonal view, and clear of the cup (the re-check, 2026-12-01)
    "glow_sand": "#FFD27A",  # the hourglass's falling sand, a Neon thread (GlowSand): the one light on the stand
    # the pit side: the label plate on the pedestal's back (PanelWord: the hub writes the station's label), the rope
    # fence (stakes: left, back left, back right, right), the mound the pedestal is dug into, the attendant's spot (the
    # hub keeps one per station; behind the right wing, out of the readers' way)
    "panel_word": (4.8, 1.5, 7.2),
    "pit_emblem": (2.6, 10.2, "#ECE0C6"),  # crossed shovels on the pedestal's back over the label: length, middle height, colour (the pit side was bare)
    "stakes": ((-6.9, 1.9), (-6.9, 7.0), (6.9, 7.0), (6.9, 1.9)),
    "stake": (0.27, 3.0),
    "rope_z": 2.4,
    "mound": ((0.0, 4.0, 0.0), (9.0, 6.0, 1.4)),
    "attendant": (5.3, 4.6),
    # the floor of the U: a patch of dug light dirt with a bone, and a heap at each wing's foot
    "patch": (0.0, -3.4, 4.3, 2.4, 61),
}

# ---------------------------------------------------------------- triangle budgets (target, ceiling) per mesh of a stand
BUDGET = {
    "Frame": ("building", 6000, 10000),
    "Roof": ("building", 6000, 10000),
    "Counter": ("medium", 2000, 4000),
    "Props": ("hero", 10000, 20000),
    "Glow": ("small", 600, 1500),
    "Outline": ("building", 6000, 10000),
    "stand_total": 17000,  # everything Roblox gets of one stand, outline included, after the unseen faces are left out (the vault's own dressed stand: about 10,000 without an outline)
}
