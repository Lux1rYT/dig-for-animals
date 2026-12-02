"""Dig for Animals: the HUD button pictures, modelled and rendered in Blender (round 18, 2026-12-02).

Max (2026-12-02): "i dont like the current images of the different buttons ... make new images for the buttons".
The flat sticker icons of rounds 4 to 17 sat beside one 3D shovel render and looked cheap next to it. These are
small 3D models built with the shovels' own kit (tools/blender/shovel_kit.py: tubes, plates, boxes, balls) and
painted with the same cartoon shading the long shovels were baked with (shadows a richer shade of the colour, a soft
highlight, darker creases, a top-left light, a dark outline shell), so every picture matches the approved shovels.

  blender -b --factory-startup --python art/ui/icons3d/build_icons.py -- <out_dir> [name ...]

Writes <out_dir>/<name>.png: 512 x 512 renders on a transparent background. make_ui_textures.py crops them, adds
the GUI's ink outline and puts them on the icon sheet under the same names as the flat icons they replace.
"""
import math
import os
import sys

import bpy
from mathutils import Matrix, Vector

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
LIHFOLK = r"C:\Users\Bruh\.claude\plugins\cache\lihfolk\lihfolk\2.5.0\skills\roblox-blender-modeling\scripts"
sys.path[:0] = [os.path.join(ROOT, "tools", "blender"), LIHFOLK]
import shovel_kit as K  # noqa: E402  (used as is; the shovels' kit)

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OUT = argv[0] if argv else os.path.join(HERE, "out")
ONLY = set(argv[1:])
SIZE = 512
INK = "#22161E"  # Theme.Ink: every outline of the GUI
K.OUTLINE = 0.035

# The painted look (the long shovels' bake values, read live instead of baked: no texture to export here)
PAINT = {
    "light": (-0.5, -0.62, 0.6),  # from the top, left and front
    "gradient": 0.1,
    "shadow": (0.3, 0.62),
    "shadow_gamma": 1.5,
    "shadow_tint": (0.8, 0.74, 0.86),
    "shine": (0.9, 1.05, 0.32),  # only faces turned right at the light shine (from 0.8 the book's cover went pale)
    "shine_colour": (1.0, 0.97, 0.9),
    "ao_distance": 0.4,
    "ao_dark": 0.62,
}

# colours
GOLD, GOLD_DARK = "#FFC83A", "#E39A1E"
WOOD, WOOD_DARK = "#C9874B", "#9A5A2C"
STEEL, STEEL_DARK = "#B9C6D8", "#7F8CA2"
CREAM = "#FFF2D6"
RED, RED_LIGHT = "#EE4452", "#FF6370"
GREEN, GREEN_LIGHT = "#55C844", "#7BE05A"
PURPLE, PURPLE_LIGHT = "#A85CF2", "#C68BFF"
BLUE_GLASS = "#A7E6FF"
DIRT, DIRT_LIGHT = "#7A4D2E", "#9A6640"
LEATHER, LEATHER_DARK = "#D9632A", "#A8461B"
WHITE = "#FFFFFF"


def lin(c):
    return tuple((v / 12.92) if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4 for v in c)


def rot(axis, deg):
    return Matrix.Rotation(math.radians(deg), 4, axis)


def circle(cx, cz, r, n=28, rz=None):
    rz = rz if rz is not None else r
    return [(cx + math.cos(2 * math.pi * i / n) * r, cz + math.sin(2 * math.pi * i / n) * rz) for i in range(n)]


def star(cx, cz, R, r, points=5, ang=90):
    out = []
    for i in range(points * 2):
        rr = R if i % 2 == 0 else r
        a = math.radians(ang + 180 * i / points)
        out.append((cx + math.cos(a) * rr, cz + math.sin(a) * rr))
    return out


# ---------------------------------------------------------------- the pictures
# Every builder works in the kit's frame: x right, z up, the camera looking along +y (front = -y). It returns the
# pose: the turn that shows the model at its best three-quarter angle.

def icon_book(s):
    # INDEX: the Animal Index, a chunky leather book with a gold paw on its cover and a red bookmark
    s.box((0.06, 0.0, 0.0), (1.56, 0.44, 1.94), CREAM, bevel=0.03)  # the pages
    for y in (-0.255, 0.255):
        s.box((0.0, y, 0.0), (1.74, 0.1, 2.14), LEATHER, bevel=0.035)
    s.box((-0.84, 0.0, 0.0), (0.16, 0.6, 2.14), LEATHER_DARK, bevel=0.05)  # the spine
    for z in (0.72, -0.72):  # two raised bands across the spine
        s.box((-0.9, 0.0, z), (0.06, 0.62, 0.12), GOLD_DARK, bevel=0.02)
    # the paw: a pad and four toes, raised gold
    s.ball((0.06, -0.31, -0.22), (0.36, 0.07, 0.3), GOLD)
    for x, z, r in ((-0.36, 0.2, 0.14), (-0.13, 0.44, 0.15), (0.2, 0.44, 0.15), (0.45, 0.2, 0.14)):
        s.ball((x + 0.04, -0.31, z), (r, 0.065, r * 1.15), GOLD)
    # gold corner caps on the cover's open side
    for z in (1.0, -1.0):
        s.box((0.8, -0.27, z), (0.2, 0.1, 0.2), GOLD, bevel=0.03)
    s.box((0.36, 0.05, -1.16), (0.2, 0.05, 0.4), RED, bevel=0.015)  # the bookmark ribbon
    return rot("Z", -24) @ rot("X", -14) @ rot("Y", -6)


def shovel_parts(s, dirt):
    blade = [(-0.6, 1.22), (0.6, 1.22), (0.66, 0.9), (0.58, 0.46), (0.34, 0.12), (0.0, 0.0), (-0.34, 0.12), (-0.58, 0.46), (-0.66, 0.9)]
    s.plate(blade, 0.13, STEEL, bevel=0.05, fn=K.dish(0.18))
    s.tube([(0, 0, 1.12), (0, 0, 1.52)], 0.15, STEEL_DARK, n=14)  # the collar
    s.ring((0, 0, 1.2), 0.15, 0.035, GOLD_DARK, axis="Z", n=6, m=16)
    s.tube([(0, 0, 1.45), (0, 0, 3.0)], 0.095, WOOD, n=12)  # the handle
    s.tube([(-0.34, 0, 3.4), (0.34, 0, 3.4)], 0.08, WOOD, n=10)  # the D-grip
    for side in (-1, 1):
        s.tube([(side * 0.34, 0, 3.4), (side * 0.1, 0, 2.98)], 0.075, WOOD, n=10)
    if dirt:
        s.ball((0.02, -0.09, 0.4), (0.42, 0.13, 0.27), DIRT)
        s.ball((-0.22, -0.13, 0.55), (0.17, 0.09, 0.14), DIRT_LIGHT)
        s.ball((0.25, -0.12, 0.6), (0.13, 0.08, 0.11), DIRT_LIGHT)
        s.ball((0.5, -0.1, -0.12), (0.12, 0.1, 0.11), DIRT)  # a crumb falling off the tip
    return rot("Z", -22) @ rot("Y", 42)


def icon_shovel(s):
    # SHOVELS: a chunky shovel, shiny and new
    return shovel_parts(s, False)


def icon_dig(s):
    # DIG: the same shovel, a scoop of dirt on its blade
    return shovel_parts(s, True)


def lid_profile(w, h, n=10):
    # a half ellipse in (y, z): the chest lid's arch, as an outline for a plate turned to run along x
    pts = [(-w / 2, 0.0)]
    for i in range(1, n):
        a = math.pi * (1 - i / n)
        pts.append((math.cos(a) * w / 2, math.sin(a) * h))
    pts.append((w / 2, 0.0))
    return pts


def icon_chest(s):
    # SHOP: a treasure chest with gold bands, a lock and coins in front
    s.box((0, 0, -0.18), (2.0, 1.24, 1.02), WOOD, bevel=0.05)
    turn = rot("Z", 90)
    s.plate(lid_profile(1.28, 0.62), 2.04, WOOD_DARK, bevel=0.05, mat=Matrix.Translation((0, 0, 0.32)) @ turn)
    for x in (-0.66, 0.66):
        s.box((x, 0, -0.18), (0.2, 1.3, 1.08), GOLD, bevel=0.03)
        s.plate(lid_profile(1.36, 0.68), 0.21, GOLD, bevel=0.04, y=0.0, mat=Matrix.Translation((x, 0, 0.3)) @ turn)
    s.box((0, 0, 0.32), (2.06, 1.3, 0.14), GOLD_DARK, bevel=0.03)  # the band where the lid closes
    s.box((0, -0.66, 0.2), (0.42, 0.1, 0.5), GOLD, bevel=0.04)  # the lock plate
    s.box((0, -0.72, 0.16), (0.08, 0.04, 0.2), "#3A2412", bevel=0.01)  # its keyhole
    s.ball((0, -0.72, 0.28), (0.07, 0.03, 0.07), "#3A2412")
    for x, z, k in ((0.82, -0.62, 0), (0.6, -0.72, 1), (1.02, -0.74, 2)):  # coins in front
        s.tube([(x, -0.95, z - 0.035), (x, -0.95, z + 0.035)], 0.22, GOLD if k != 1 else GOLD_DARK, n=18)
    return rot("Z", -26) @ rot("X", -16) @ rot("Y", -4)


def arrow_arc(s, a0, a1, R, r, col):
    s.ring((0, 0, 0), R, r, col, axis="Y", n=10, m=40, arc=(a0, a1))
    a = math.radians(a1)
    p = Vector((math.cos(a) * R, math.sin(a) * R))
    t = Vector((-math.sin(a), math.cos(a)))  # the way the arc runs at its end
    nrm = Vector((math.cos(a), math.sin(a)))
    tip = p + t * 0.46
    head = [tuple(p + nrm * 0.36), tuple(tip), tuple(p - nrm * 0.36)]
    s.plate(head, r * 2.1, col, bevel=0.05)


def icon_rebirth(s):
    # REBIRTH: two arrows chasing round a gold star
    arrow_arc(s, 28, 160, 0.98, 0.19, PURPLE)
    arrow_arc(s, 208, 340, 0.98, 0.19, PURPLE)
    s.plate(star(0, 0, 0.5, 0.22), 0.26, GOLD, bevel=0.06)
    return rot("Z", -14) @ rot("X", -12)


def icon_scroll(s):
    # QUESTS: a scroll with lines on it and a big green tick
    paper = [(-0.82, -0.95), (0.82, -0.95), (0.82, 0.95), (-0.82, 0.95)]
    s.plate(paper, 0.06, CREAM, bevel=0.02, fn=K.dish(0.1))
    for z in (0.98, -0.98):
        s.tube([(-0.95, 0, z), (0.95, 0, z)], 0.17, "#EBCB92", n=14)
        for x in (-1.04, 1.04):
            s.ball((x, 0, z), (0.11, 0.13, 0.13), WOOD_DARK)
    for z, w in ((0.52, 1.1), (0.24, 0.9), (-0.04, 1.0)):
        s.box((-0.24 + (w - 1.0) * 0.5 - 0.08, -0.06, z), (w, 0.02, 0.1), "#C9A36E", bevel=0.01)
    s.tube([(-0.42, -0.14, -0.16), (-0.12, -0.14, -0.5), (0.58, -0.14, 0.36)], 0.15, GREEN, n=14)
    return rot("Z", -16) @ rot("X", -10) @ rot("Y", -5)


def icon_magnifier(s):
    # ODDS: a magnifying glass over a four-leaf clover (luck)
    c = (0, 0, 0.32)
    s.plate(circle(c[0], c[2], 0.6, 32), 0.06, BLUE_GLASS, bevel=0.02)
    for dx, dz in ((-0.14, 0.14), (0.14, 0.14), (-0.14, -0.14), (0.14, -0.14)):
        s.ball((c[0] + dx, -0.06, c[2] + dz), (0.15, 0.045, 0.15), GREEN)
    s.tube([(0.0, -0.06, c[2] - 0.05), (0.06, -0.06, c[2] - 0.34)], 0.035, "#2F8F2A", n=8)
    s.ring(c, 0.64, 0.12, GOLD, axis="Y", n=10, m=36)
    s.plate(circle(-0.22, c[2] + 0.24, 0.11, 16, 0.07), 0.02, WHITE, bevel=0.0, y=-0.05)  # a glint on the glass
    s.tube([(0.44, 0, c[2] - 0.44), (0.6, 0, c[2] - 0.6)], 0.12, GOLD_DARK, n=12)  # the collar
    s.tube([(0.6, 0, c[2] - 0.6), (1.08, 0, c[2] - 1.08)], 0.13, "#B4472C", n=12)  # the handle
    s.ball((1.1, 0, c[2] - 1.1), (0.15, 0.15, 0.15), GOLD)
    return rot("Z", -18) @ rot("X", -8)


def icon_gift(s):
    # DAILY: a red gift box with a gold ribbon and bow
    s.box((0, 0, -0.2), (1.5, 1.5, 1.14), RED, bevel=0.05)
    s.box((0, 0, 0.46), (1.66, 1.66, 0.34), RED_LIGHT, bevel=0.05)
    s.box((0, 0, 0.08), (0.32, 1.7, 1.66), GOLD, bevel=0.03)
    s.box((0, 0, 0.08), (1.7, 0.32, 1.66), GOLD, bevel=0.03)
    for side in (-1, 1):
        s.ring((side * 0.3, 0, 0.88), 0.27, 0.09, GOLD, axis="Y", n=8, m=20, mat=rot("Z", side * 20))
    s.ball((0, 0, 0.72), (0.17, 0.17, 0.14), GOLD_DARK)
    return rot("Z", -30) @ rot("X", -18)


def icon_gear(s):
    # SETTINGS: a steel gear
    teeth, R, r = 8, 1.0, 0.76
    pts = []
    for i in range(teeth):
        a = 2 * math.pi * i / teeth
        w = math.pi / teeth
        for da, rad in ((-w * 0.95, r), (-w * 0.45, R), (w * 0.45, R), (w * 0.95, r)):
            pts.append((math.cos(a + da) * rad, math.sin(a + da) * rad))
    s.plate(pts, 0.36, STEEL, bevel=0.06)
    s.ring((0, 0, 0), 0.34, 0.1, STEEL_DARK, axis="Y", n=8, m=28)
    s.plate(circle(0, 0, 0.3, 24), 0.4, "#3B4459", bevel=0.02)
    return rot("Z", -18) @ rot("X", -10)


ICONS = {
    "icon_book": icon_book,
    "icon_shovel": icon_shovel,
    "icon_dig": icon_dig,
    "icon_chest": icon_chest,
    "icon_rebirth": icon_rebirth,
    "icon_scroll": icon_scroll,
    "icon_magnifier": icon_magnifier,
    "icon_gift": icon_gift,
    "icon_gear": icon_gear,
}


# ---------------------------------------------------------------- the painted material, live

def painted_material():
    m = bpy.data.materials.new("IconPaint")
    m.use_nodes = True
    nt = m.node_tree
    for n in list(nt.nodes):
        nt.nodes.remove(n)
    link = nt.links.new
    light = Vector(PAINT["light"]).normalized()

    def new(kind, **props):
        n = nt.nodes.new(kind)
        for key, value in props.items():
            setattr(n, key, value)
        return n

    def ranged(value, a, b, c, d, smooth=True):
        n = new("ShaderNodeMapRange", clamp=True, interpolation_type="SMOOTHSTEP" if smooth else "LINEAR")
        link(value, n.inputs["Value"])
        for name, v in (("From Min", a), ("From Max", b), ("To Min", c), ("To Max", d)):
            n.inputs[name].default_value = v
        return n.outputs["Result"]

    def mix(fac, a, b):
        n = new("ShaderNodeMix", data_type="RGBA", clamp_factor=True)
        ins = [i for i in n.inputs if i.enabled]
        outs = [o for o in n.outputs if o.enabled]
        link(fac, ins[0])
        for socket, value in ((ins[1], a), (ins[2], b)):
            if isinstance(value, tuple):
                socket.default_value = (*value, 1.0)
            else:
                link(value, socket)
        return outs[0]

    paint = new("ShaderNodeAttribute", attribute_name="paint").outputs["Color"]
    geo = new("ShaderNodeNewGeometry")
    facing = new("ShaderNodeVectorMath", operation="DOT_PRODUCT")
    link(geo.outputs["Normal"], facing.inputs[0])
    facing.inputs[1].default_value = light
    half = ranged(facing.outputs["Value"], -1, 1, 0, 1, smooth=False)
    across = new("ShaderNodeVectorMath", operation="DOT_PRODUCT")
    link(geo.outputs["Position"], across.inputs[0])
    across.inputs[1].default_value = light
    lift = ranged(across.outputs["Value"], -2, 2, -PAINT["gradient"], PAINT["gradient"], smooth=False)
    total = new("ShaderNodeMath", operation="ADD")
    link(half, total.inputs[0])
    link(lift, total.inputs[1])
    ao = new("ShaderNodeAmbientOcclusion", samples=16, only_local=True)
    ao.inputs["Distance"].default_value = PAINT["ao_distance"]
    crease = ranged(ao.outputs["AO"], 0.3, 1.0, PAINT["ao_dark"], 1.0)
    lit = new("ShaderNodeMath", operation="MULTIPLY")
    link(total.outputs[0], lit.inputs[0])
    link(crease, lit.inputs[1])
    deep = new("ShaderNodeGamma")
    link(paint, deep.inputs["Color"])
    deep.inputs["Gamma"].default_value = PAINT["shadow_gamma"]
    shade = new("ShaderNodeVectorMath", operation="MULTIPLY")
    link(deep.outputs["Color"], shade.inputs[0])
    shade.inputs[1].default_value = PAINT["shadow_tint"]
    base = mix(ranged(lit.outputs[0], PAINT["shadow"][0], PAINT["shadow"][1], 0, 1), shade.outputs["Vector"], paint)
    final = mix(ranged(lit.outputs[0], PAINT["shine"][0], PAINT["shine"][1], 0, PAINT["shine"][2]), base, PAINT["shine_colour"])
    em = new("ShaderNodeEmission")
    link(final, em.inputs["Color"])
    link(em.outputs[0], new("ShaderNodeOutputMaterial").inputs[0])
    return m


def outline_material():
    m = bpy.data.materials.new("IconInk")
    m.use_nodes = True
    nt = m.node_tree
    for n in list(nt.nodes):
        nt.nodes.remove(n)
    em = nt.nodes.new("ShaderNodeEmission")
    em.inputs["Color"].default_value = (*lin(K.hex_rgb(INK)), 1.0)
    nt.links.new(em.outputs[0], nt.nodes.new("ShaderNodeOutputMaterial").inputs[0])
    m.use_backface_culling = True
    return m


def setup():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_EEVEE"
    try:
        sc.eevee.taa_render_samples = 32
    except Exception:
        pass
    sc.view_settings.view_transform = "Standard"
    sc.view_settings.look = "None"
    sc.render.film_transparent = True
    sc.render.image_settings.file_format = "PNG"
    sc.render.image_settings.color_mode = "RGBA"
    sc.render.resolution_x = sc.render.resolution_y = SIZE
    world = bpy.data.worlds.new("IconWorld")
    sc.world = world
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
    cam.data.type = "ORTHO"
    cam.data.clip_end = 200
    cam.location = (0, -40, 0)
    cam.rotation_euler = (math.radians(90), 0, 0)
    sc.collection.objects.link(cam)
    sc.camera = cam
    return sc, cam


def build(sc, cam, name, fn, paint, ink):
    for ob in list(sc.collection.objects):
        if ob.type == "MESH":
            bpy.data.objects.remove(ob, do_unlink=True)
    for me in list(bpy.data.meshes):  # so the next picture's meshes keep their plain names
        if me.users == 0:
            bpy.data.meshes.remove(me)
    s = K.Shovel(0, name, name, "")
    s.outline = INK
    pose = fn(s)

    def material_for(cls):
        return ink if K.kind_of(cls) == "outline" else paint

    objs = s.objects(sc.collection, material_for)
    for ob in list(objs):
        if "_Mark" in ob.name:  # the kit's grip markers (for Roblox tools, not pictures); a later copy is "_Mark.001"
            objs.remove(ob)
            bpy.data.objects.remove(ob, do_unlink=True)
    for ob in objs:
        ob.matrix_world = pose @ ob.matrix_world
    bpy.context.view_layer.update()
    pts = [ob.matrix_world @ Vector(c) for ob in objs for c in ob.bound_box]
    lo = Vector([min(p[i] for p in pts) for i in range(3)])
    hi = Vector([max(p[i] for p in pts) for i in range(3)])
    centre = (lo + hi) / 2
    for ob in objs:
        ob.matrix_world = Matrix.Translation(-centre) @ ob.matrix_world
    cam.data.ortho_scale = max(hi.x - lo.x, hi.z - lo.z) * 1.12
    sc.render.filepath = os.path.join(OUT, name + ".png")
    bpy.ops.render.render(write_still=True)
    print("rendered", name)


def main():
    os.makedirs(OUT, exist_ok=True)
    sc, cam = setup()
    paint, ink = painted_material(), outline_material()
    for name, fn in ICONS.items():
        if ONLY and name not in ONLY:
            continue
        build(sc, cam, name, fn, paint, ink)


main()
