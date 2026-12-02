"""Dig for Animals: the hub as a Blender scene, laid out from the same numbers as the Studio generators.

  blender -b --factory-startup --python build_hub_scene.py -- <out_dir> [--art <a.blend>,<b.blend>] [--plots 6]

--art names the .blend files whose model collections (UpgradeStand, SellStand, RebirthLandmark ...) are placed in
their slots.

It reads gen/WorldConfig.luau through research/square_pit_numbers.py (the layout model that was checked against
the built hub at CP1), so the stall slots, plots and tower stand where the generators put them. The ground, the
pit, the plots and the tower are plain blocks in the greybox colours: in the game they stay Parts made by the
generators. What Blender adds is the art that is modelled here (the stands, the rebirth landmark) standing in
its real slots, for scale and for renders.

Blender: x east, y north, z up, 1 unit = 1 stud. The model: x east, z south. Writes <out_dir>/world_hub.blend and
renders/hub_*.png.
"""
import json
import math
import os
import re
import sys

import bmesh
import bpy
from mathutils import Matrix, Vector

HERE = os.path.dirname(os.path.abspath(__file__))
WORLD = os.path.normpath(os.path.join(HERE, ".."))
argv = sys.argv[sys.argv.index("--") + 1:]
OUT = os.path.abspath(argv[0])  # absolute: Blender resolves a relative image or render path against its own folder, not this one (a relative out_dir sent the bakes to C:\out and the GLBs lost their textures, 2026-12-01)
ART = [p for p in (argv[argv.index("--art") + 1].split(",") if "--art" in argv else []) if p]
PLOTS = int(argv[argv.index("--plots") + 1]) if "--plots" in argv else 6
keep_argv = sys.argv
sys.argv = ["layout", WORLD]
sys.path[:0] = [HERE, os.path.join(WORLD, "research")]
import square_pit_numbers as N  # noqa: E402
sys.argv = keep_argv
import brickkit as BK  # noqa: E402
import kit_config as C  # noqa: E402

SRC = N.SRC
COLOURS = {}
for name, r, g, b in re.findall(r"(\w+) = Color3\.fromRGB\((\d+), (\d+), (\d+)\)", SRC):
    COLOURS.setdefault(name, (int(r) / 255, int(g) / 255, int(b) / 255))
HUB = {  # numbers of this preview only (not world dimensions)
    "radius": 285.0,  # the hub is about 570 studs across (WORLD_DESIGN.md)
    "ground_thick": 4.0,
    "platform": N.cfg("stallPlatform"),
    "tower_height": N.cfg("towerHeight"),
    "biome_height": N.cfg("BIOME_HEIGHT"),
    "biome_count": int(N.cfg("BIOME_COUNT")),
    "gallery": N.cfg("GALLERY_DEPTH"),
    "avatar": 5.0,
    "fence": 3.0,
    "label_height": 19.0,
    "label_size": 3.2,
    "stand_faces": "path",  # "path": a stand's counter faces outward, to the ring path and the plots; "pit": inward
}
_pad = re.search(r"promptPad = Vector3\.new\(([^)]*)\)", SRC)
_pad_col = re.search(r"promptColor = Color3\.fromRGB\((\d+), (\d+), (\d+)\)", SRC)
_pw, _ph, _pd = (float(v) for v in _pad.group(1).split(","))
PAD = {"out": N.PROMPT_OUT, "size": (_pw, _ph, _pd), "lift": N.cfg("promptLift"),
       "colour": tuple(int(v) / 255 for v in _pad_col.groups())}  # all from gen/WorldConfig.luau
# Which modelled art stands in which slot: the stands in CP1's group colours (Max's choice for the game)
PLACE = {"Upgrade": "UpgradeHubStand", "Sell1": "SellHubStand", "Sell2": "SellHubStand", "Sell3": "SellHubStand", "Rebirth": "RebirthLandmark"}


def colour(name, fallback=(0.6, 0.6, 0.6)):
    return COLOURS.get(name, fallback)


def material(name, rgb, glow=0.25):
    key = "Hub_" + name
    if key in bpy.data.materials:
        return bpy.data.materials[key]
    m = bpy.data.materials.new(key)
    nt = BK._nodes(m)
    bsdf = BK._find(nt, "BSDF_PRINCIPLED", "ShaderNodeBsdfPrincipled")
    lin = (*BK.lin(rgb), 1.0)
    bsdf.inputs["Base Color"].default_value = lin
    bsdf.inputs["Emission Color"].default_value = lin
    bsdf.inputs["Emission Strength"].default_value = glow
    bsdf.inputs["Roughness"].default_value = 0.9
    return m


def to_blender(p):
    """Model point (x east, z south) -> Blender (x, y)."""
    return (p[0], -p[1])


def add(coll, name, bm, mat):
    me = bpy.data.meshes.new(name)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    bm.to_mesh(me)
    bm.free()
    me.materials.append(mat)
    ob = bpy.data.objects.new(name, me)
    coll.objects.link(ob)
    return ob


def box(bm, centre, size, yaw=0.0):
    m = Matrix.Translation(centre) @ Matrix.Rotation(yaw, 4, "Z") @ Matrix.Diagonal((size[0], size[1], size[2], 1.0))
    bmesh.ops.create_cube(bm, size=1.0, matrix=m)


def ring(bm, r0, r1, z0, z1, sides, apothem=True):
    """A flat ring (or a tube wall when r0 == r1) of `sides` sides; radii are apothems when apothem is set."""
    k = 1.0 / math.cos(math.pi / sides) if apothem else 1.0
    def pts(r, z):
        return [bm.verts.new((math.sin((i + 0.5) * 2 * math.pi / sides) * r * k, math.cos((i + 0.5) * 2 * math.pi / sides) * r * k, z)) for i in range(sides)]
    a0, a1, b0, b1 = pts(r0, z1), pts(r1, z1), pts(r0, z0), pts(r1, z0)
    for i in range(sides):
        j = (i + 1) % sides
        bm.faces.new((a0[i], a0[j], a1[j], a1[i]))  # top
        bm.faces.new((b0[j], b0[i], b1[i], b1[j]))  # bottom
        bm.faces.new((a1[i], a1[j], b1[j], b1[i]))  # outer wall
        bm.faces.new((a0[j], a0[i], b0[i], b0[j]))  # inner wall


def half_ring(bm, r0, r1, z0, z1, sides, a0=-90.0, a1=90.0):
    """A closed sector of a flat ring (the far half by default: y > 0), radii as apothems of the hub's polygon,
    with end caps: the cut faces of a cutaway."""
    k = 1.0 / math.cos(math.pi / sides)
    steps = max(2, int(round((a1 - a0) / (360.0 / sides))))
    def pts(r, z):
        out = []
        for i in range(steps + 1):
            a = math.radians(a0 + (a1 - a0) * i / steps)
            out.append(bm.verts.new((math.sin(a) * r * k, math.cos(a) * r * k, z)))
        return out
    it, ot, ib, ob = pts(r0, z1), pts(r1, z1), pts(r0, z0), pts(r1, z0)
    for i in range(steps):
        j = i + 1
        bm.faces.new((it[i], it[j], ot[j], ot[i]))
        bm.faces.new((ib[j], ib[i], ob[i], ob[j]))
        bm.faces.new((ot[i], ot[j], ob[j], ob[i]))
        bm.faces.new((it[j], it[i], ib[i], ib[j]))
    bm.faces.new((it[0], ot[0], ob[0], ib[0]))
    bm.faces.new((ot[-1], it[-1], ib[-1], ob[-1]))


def biome_set():
    """The launch set of ten biomes in order: (name, cliff colour, floor colour, palette made?). The three swaps
    Max decided at CP1 have no palette yet: their two backlog colours stand in."""
    palettes = json.load(open(os.path.join(WORLD, "biome_palettes.json"), encoding="utf-8"))
    bible = json.load(open(os.path.join(WORLD, "bible_data_v002.json"), encoding="utf-8"))
    backlog = {b["name"]: b for b in bible["backlog"]}
    swaps = {5: "Sudsy Springs", 7: "Upside Outback", 9: "Cheddar Moon"}  # WORLD_DESIGN.md v8, decision 4
    out = []
    for k, pal in enumerate(palettes, 1):
        if k in swaps and swaps[k] in backlog:
            cols = re.findall(r"#[0-9A-Fa-f]{6}", str(backlog[swaps[k]].get("colours", "")))
            cliff = cols[1] if len(cols) > 1 else "#A0A0A0"
            floor = cols[0] if cols else "#808080"
            out.append((swaps[k], cliff, floor, False))
        else:
            out.append((pal["name"], pal["cliff"], pal["dig"]["base"], True))
    return out


def cutaway(root, R, sides):
    """The world in section: the hub's ground and the ten biome bands under it, the near half cut away."""
    coll = collection("World_Cutaway", root)
    t, bh, g = HUB["ground_thick"], HUB["biome_height"], HUB["gallery"]
    edges = [R, R + N.RIM, R + N.RIM + N.STATION_BAND, R + N.RIM + N.STATION_BAND + N.RING_PATH, HUB["radius"]]
    for (r0, r1), key in zip(zip(edges, edges[1:]), ("rim", "stationBand", "ringPath", "grass")):
        bm = bmesh.new()
        half_ring(bm, r0, r1, -t, 0.0, sides)
        add(coll, "Cut_Ground_" + key, bm, material(key, colour(key, (0.45, 0.7, 0.4))))
    earth = material("cut_earth", (0.36, 0.27, 0.2))
    labels = []
    for k, (name, cliff, floor, made) in enumerate(biome_set(), 1):
        z1 = -t - (k - 1) * bh
        z0 = z1 - bh
        bm = bmesh.new()
        half_ring(bm, R + g, HUB["radius"], z0, z1, sides)  # the earth behind the gallery
        add(coll, f"Cut_Biome{k:02d}_Earth", bm, earth)
        bm = bmesh.new()
        half_ring(bm, R + g - 8, R + g, z0, z1, sides)  # the gallery's outer wall
        add(coll, f"Cut_Biome{k:02d}_Wall", bm, material(f"cut_wall{k}", BK.K.hex_rgb(cliff)))
        bm = bmesh.new()
        half_ring(bm, R, R + g - 8, z0, z0 + 4, sides)  # its floor
        add(coll, f"Cut_Biome{k:02d}_Floor", bm, material(f"cut_floor{k}", BK.K.hex_rgb(floor)))
        bm = bmesh.new()
        half_ring(bm, R, R + g, z1 - 8, z1, sides)  # the transition band at its top
        add(coll, f"Cut_Biome{k:02d}_Band", bm, material(f"cut_band{k}", tuple(c * 0.8 for c in BK.K.hex_rgb(cliff))))
        text = f"{k}  {name}" + ("" if made else "  (palette to come)")
        labels.append(label(coll, text, (-(HUB["radius"] + 20), 0.0, (z0 + z1) / 2 - 5), 0.0, 14.0))
        labels[-1].data.align_x = "RIGHT"
    return coll


def collection(name, parent):
    c = bpy.data.collections.new(name)
    parent.children.link(c)
    return c


def label(coll, text, at, yaw, size):
    cu = bpy.data.curves.new("Label_" + text, "FONT")
    cu.body = text
    cu.align_x = "CENTER"
    cu.size = size
    cu.extrude = 0.08
    ob = bpy.data.objects.new("Label_" + text, cu)
    ob.location = at
    ob.rotation_euler = (math.radians(90), 0, yaw)
    cu.materials.append(material("label", (1.0, 0.98, 0.9), glow=0.9))
    coll.objects.link(ob)
    return ob


def dummy(coll, at, yaw):
    """A 5-stud blocky figure for scale."""
    bm = bmesh.new()
    h = HUB["avatar"]
    m = Matrix.Translation(at) @ Matrix.Rotation(yaw, 4, "Z")
    for c, s in (((-0.5, 0, 1.0), (0.95, 1.0, 2.0)), ((0.5, 0, 1.0), (0.95, 1.0, 2.0)), ((0, 0, 3.0), (2.0, 1.0, 2.0)), ((-1.5, 0, 3.0), (0.95, 1.0, 2.0)), ((1.5, 0, 3.0), (0.95, 1.0, 2.0)), ((0, 0, 4.0 + (h - 4.0) / 2), (1.2, 1.2, h - 4.0))):
        bmesh.ops.create_cube(bm, size=1.0, matrix=m @ Matrix.Translation(c) @ Matrix.Diagonal((*s, 1.0)))
    return add(coll, "Avatar_5_studs", bm, material("avatar", (0.95, 0.8, 0.25)))


def main():
    os.makedirs(os.path.join(OUT, "renders"), exist_ok=True)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    sc.unit_settings.system = "NONE"
    sc, cam = BK.setup_render()
    hub = N.Hub("round", N.ROUND_R, PLOTS)
    R, sides = N.ROUND_R, N.ROUND_SIDES
    root = collection("DFA_Hub", sc.collection)
    # ---- ground rings: rim, station band, ring path, park
    g = collection("Hub_Ground", root)
    t = HUB["ground_thick"]
    edges = [R, R + N.RIM, R + N.RIM + N.STATION_BAND, R + N.RIM + N.STATION_BAND + N.RING_PATH, HUB["radius"]]
    for (r0, r1), key in zip(zip(edges, edges[1:]), ("rim", "stationBand", "ringPath", "grass")):
        bm = bmesh.new()
        ring(bm, r0, r1, -t, 0.0, sides)
        add(g, "Ground_" + key, bm, material(key, colour(key, (0.45, 0.7, 0.4))))
    # ---- the pit's shaft and the biomes round it (plain rings in each biome's cliff colour)
    pit = collection("Hub_Biomes", root)
    palettes = json.load(open(os.path.join(WORLD, "biome_palettes.json"), encoding="utf-8"))
    bh = HUB["biome_height"]
    for k in range(HUB["biome_count"]):
        pal = palettes[k % len(palettes)]
        z1 = -t - k * bh
        bm = bmesh.new()
        ring(bm, R + HUB["gallery"], R + HUB["gallery"] + 8, z1 - bh, z1, sides)  # the outer wall of the gallery
        add(pit, f"Biome{k + 1:02d}_Wall", bm, material(f"biome{k + 1}_cliff", BK.K.hex_rgb(pal["cliff"])))
        bm = bmesh.new()
        ring(bm, R, R + HUB["gallery"], z1 - bh, z1 - bh + 4, sides)  # its floor
        add(pit, f"Biome{k + 1:02d}_Floor", bm, material(f"biome{k + 1}_floor", BK.K.hex_rgb(pal["dig"]["base"])))
        bm = bmesh.new()
        ring(bm, R - 0.01, R + 2, z1 - 6, z1, sides)  # the cap band at the pit's edge
        add(pit, f"Biome{k + 1:02d}_Cap", bm, material(f"biome{k + 1}_cap", BK.K.hex_rgb(pal["cap"])))
    # ---- plots
    pl = collection("Hub_Plots", root)
    for k, (ang, side) in enumerate(hub.plots):
        c = N.at(ang, hub.plot_inner + N.PLOT_D / 2, side)
        yaw = math.radians(-ang)
        bm = bmesh.new()
        box(bm, (*to_blender(c), 0.1), (N.PLOT_W, N.PLOT_D, 0.2), yaw)
        add(pl, f"Plot{k + 1}_Grass", bm, material("plotGrass", colour("plotGrass", colour("leafB", (0.42, 0.78, 0.38)))))
        bm = bmesh.new()
        f = HUB["fence"]
        for sx, sy, w, d in ((0, 0.5, N.PLOT_W, 0.5), (-0.5, 0, 0.5, N.PLOT_D), (0.5, 0, 0.5, N.PLOT_D)):
            p = N.at(ang, hub.plot_inner + N.PLOT_D / 2 + sy * N.PLOT_D, side + sx * N.PLOT_W)
            box(bm, (*to_blender(p), f / 2), (w, d, f), yaw)
        add(pl, f"Plot{k + 1}_Fence", bm, material("fence", colour("fence", (0.62, 0.45, 0.28))))
    # ---- the Dig Tower as blocks
    tw = collection("Hub_Tower", root)
    th, leg = HUB["tower_height"], N.TOWER_LEG
    bm = bmesh.new()
    for out in (R + N.LIP + leg / 2, R + N.LIP + N.TOWER_D - leg / 2):
        for side in (-(N.TOWER_W - leg) / 2, (N.TOWER_W - leg) / 2):
            box(bm, (*to_blender(N.at(0, out, side)), th / 2), (leg, leg, th))
    mid = N.at(0, R + N.LIP + N.TOWER_D / 2)
    for z in (12, 22, 93):
        box(bm, (*to_blender(mid), z), (N.TOWER_W, 2, 2))
        box(bm, (*to_blender(mid), z), (2, N.TOWER_D, 2))
    box(bm, (*to_blender(mid), th + 4), (N.TOWER_W + 6, N.TOWER_D + 6, 8))
    add(tw, "Tower_Frame", bm, material("towerRed", colour("towerRed", (0.86, 0.24, 0.2))))
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, segments=24, radius1=13, radius2=13, depth=4, matrix=Matrix.Translation((*to_blender(N.at(0, R + N.LIP + 1)), th + 21)) @ Matrix.Rotation(math.radians(90), 4, "X"))
    add(tw, "Tower_Wheel", bm, material("towerRedDark", colour("towerRedDark", (0.66, 0.16, 0.16))))
    bm = bmesh.new()
    box(bm, (*to_blender(N.at(0, R + N.LIP - 0.3)), 60), (N.TOWER_W - 2 * leg, 0.6, 60))
    add(tw, "Tower_BiomeMap", bm, material("towerSign", colour("towerSign", (0.98, 0.96, 0.92))))
    # ---- station slots: a platform and a name each; the modelled stands stand in theirs
    st = collection("Hub_Stations", root)
    lab = collection("Hub_Labels", root)
    art = collection("Hub_Art", root)
    library = {}
    for path in ART:
        if not os.path.exists(path):
            print("[hub] not found:", path)
            continue
        with bpy.data.libraries.load(path, link=False) as (src, dst):
            dst.collections = [c for c in src.collections if c in set(PLACE.values())]
        for c in dst.collections:
            if c is None:
                continue
            library[c.name] = c
            for ob in c.objects:
                if "_Mark" in ob.name:
                    ob.hide_render = True
                    ob.hide_viewport = True
    ph = HUB["platform"]
    slots = {}
    for k, (ang, out, side, face) in enumerate(hub.stalls):
        ident = N.ROUND_ORDER[k]
        c = to_blender(N.at(ang, out, side))
        yaw_slot = math.radians(-ang)
        if PLACE.get(ident) not in library:  # a modelled stand brings its own ground dressing: no platform under it
            bm = bmesh.new()
            box(bm, (*c, ph / 2), (N.STALL, N.STALL, ph), yaw_slot)
            add(st, f"Slot{k + 1:02d}_{ident}", bm, material("platform", colour("platform", (0.7, 0.72, 0.68))))
        # a stand's front is -Y: turn it to look outward (to the path) or inward (to the pit)
        yaw_art = math.radians(180 - ang) if HUB["stand_faces"] == "path" else math.radians(-ang)
        slots[ident] = (c, yaw_art)
        # the hub's prompt pad, where a player stands to use the station (Surface.stationPromptOut, stall.promptPad)
        front = Vector((math.sin(yaw_art), -math.cos(yaw_art), 0))
        pw, ph_, pd = PAD["size"]
        q = Vector((c[0], c[1], 0)) + front * PAD["out"]
        bm = bmesh.new()
        box(bm, (q.x, q.y, PAD["lift"] + ph_ / 2), (pw, pd, ph_), yaw_art)
        add(st, f"Pad{k + 1:02d}_{ident}", bm, material("promptPad", PAD["colour"], glow=0.4))
        outward = Vector((math.sin(math.radians(ang)), math.cos(math.radians(ang)), 0))
        name_tag = label(lab, ident, (c[0] + outward.x * 9, c[1] + outward.y * 9, HUB["label_height"]), math.radians(180 - ang), HUB["label_size"])
        # the name turns to the camera in every shot, so it never reads mirrored from across the pit
        aim = name_tag.constraints.new("TRACK_TO")
        aim.target, aim.track_axis, aim.up_axis = cam, "TRACK_Z", "UP_Y"
        if PLACE.get(ident) in library:
            inst = bpy.data.objects.new(f"{ident}_{PLACE[ident]}", None)
            inst.instance_type = "COLLECTION"
            inst.instance_collection = library[PLACE[ident]]
            inst.location = (*c, 0.0)
            inst.rotation_euler = (0, 0, yaw_art)
            art.objects.link(inst)
    # ---- a 5-stud figure in front of the upgrade stand, for scale
    if "Upgrade" in slots:
        c, yaw = slots["Upgrade"]
        front = Vector((math.sin(yaw), -math.cos(yaw), 0))  # the stand's -Y, turned
        dummy(root, (c[0] + front.x * 9.5, c[1] + front.y * 9.5, 0), yaw)
    cut = cutaway(root, R, sides)
    for o in cut.objects:
        o.hide_render = True
    bpy.context.view_layer.update()
    blend = os.path.join(OUT, "world_hub.blend")
    bpy.ops.wm.save_as_mainfile(filepath=blend, check_existing=False)
    # ---- renders
    cam.data.clip_end = 5000
    meshes = [o for o in sc.objects if o.type in ("MESH", "FONT", "EMPTY")]

    def shot(name, location, target, lens=35, res=(1920, 1080), ortho=None):
        cam.data.type = "ORTHO" if ortho else "PERSP"
        if ortho:
            cam.data.ortho_scale = ortho
        cam.data.lens = lens
        cam.location = location
        cam.rotation_euler = (Vector(target) - Vector(location)).to_track_quat("-Z", "Y").to_euler()
        sc.render.resolution_x, sc.render.resolution_y = res
        sc.render.filepath = os.path.join(OUT, "renders", name + ".png")
        bpy.ops.render.render(write_still=True)

    for o in bpy.data.collections["Hub_Biomes"].objects:
        o.hide_render = True  # they lie under the ground; the plan and the hub views do not need them
    shot("hub_plan", (0, -0.01, 900), (0, 0, 0), ortho=620, res=(1600, 1600))
    shot("hub_overview", (330, -330, 260), (0, 20, 20), lens=40)
    for ident in ("Upgrade", "Sell1", "Rebirth"):
        if ident in slots:
            c, yaw = slots[ident]
            front = Vector((math.sin(yaw), -math.cos(yaw), 0))
            side = Vector((front.y, -front.x, 0))
            eye = Vector((c[0], c[1], 0)) + front * 34 + side * 13 + Vector((0, 0, 8.5))
            shot(f"hub_{ident.lower()}_approach", eye, (c[0], c[1], 7.5), lens=32)
    # the world in section: the cutaway on, the full ground rings and everything in the near half off
    keep = {o: o.hide_render for o in sc.objects}
    for o in sc.objects:
        o.hide_render = True
    for o in cut.objects:
        o.hide_render = False
    for name in ("Hub_Tower", "Hub_Plots", "Hub_Stations", "Hub_Art"):
        for o in bpy.data.collections[name].objects:
            bb = [o.matrix_world @ Vector(c) for c in o.bound_box] if o.type == "MESH" else [o.matrix_world.translation]
            o.hide_render = sum(q.y for q in bb) / len(bb) < -2.0
    depth = HUB["biome_count"] * HUB["biome_height"] + HUB["ground_thick"]
    top = HUB["tower_height"] + 40
    shot("world_section", (0, -4000, (top - depth) / 2), (0, 0, (top - depth) / 2), ortho=(top + depth) * 1.08, res=(1300, 1900))
    shot("world_section_persp", (520, -1500, 260), (0, 0, -depth * 0.42), lens=28, res=(1400, 1800))
    for o, state in keep.items():
        o.hide_render = state
    print("[hub] slots:", {k: (round(v[0][0], 1), round(v[0][1], 1), round(math.degrees(v[1]), 1)) for k, v in slots.items()})
    print("[hub] wrote", blend)


main()
