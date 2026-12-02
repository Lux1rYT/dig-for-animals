"""Dig for Animals: builds the 24 shovels, checks them, renders them beside the references and packs them for import.

  blender -b --factory-startup --python build_shovels.py -- <out_dir> <refs_dir> [tier ...]

Writes <out_dir>/Shovels.glb (every shovel in a row, 1 unit = 1 stud), ShovelPalette.png, shovels.json (what each
mesh is and where the hand goes), renders/ and compare_band<N>.png (reference on top, model below).
"""
import glob
import json
import math
import os
import sys

import bpy
import numpy as np
from mathutils import Matrix, Vector

HERE = os.path.dirname(os.path.abspath(__file__))
LIHFOLK = r"C:\Users\Bruh\.claude\plugins\cache\lihfolk\lihfolk\2.5.0\skills\roblox-blender-modeling\scripts"
sys.path[:0] = [HERE, LIHFOLK]
import lihfolk_bpy as lf  # noqa: E402
import shovel_designs  # noqa: E402
import shovel_designs2  # noqa: E402
import shovel_kit as K  # noqa: E402

argv = sys.argv[sys.argv.index("--") + 1:]
OUT, REFS = argv[0], argv[1]
ONLY = {int(a) for a in argv[2:] if a.isdigit()}
BG = "#2B303B"
LEAN, YAW, TILT = 32, 20, -12  # grip up and to the right; the left edge and the tip end turned toward the viewer  # the pose of the reference sheets: grip up and to the right, blade turned a little
SPACING = 3.2  # studs between shovels in the import pack
PX = 16  # pixels per palette cell
PACK = "Shovels2"  # file name of the import pack; the importer names the model in Workspace after it
PREVIEW_GLOW = 0.5  # how much of the painted texture shows unlit in the review renders (Roblox ambient is bright)
# The painted look baked into every Body texture (the "cartoony" shading of the reference sheets).
BAKE = {
    "size": 512,
    "samples": 24,
    "light": (-0.5, -0.62, 0.6),  # from the top, left and front of the tool
    "centre": (0.0, 0.0, 1.7),  # the middle of a shovel, for the top-left to bottom-right gradient
    "gradient": 0.1,  # how much lighter the top left is than the bottom right
    "shadow": (0.3, 0.62),  # light level where the shadow shade starts and ends
    "shadow_gamma": 1.5,  # shadows are the colour raised to this power: darker and richer, never grey
    "shadow_tint": (0.8, 0.74, 0.86),
    "shine": (0.84, 1.0, 0.4),  # light level where the highlight starts and ends, and its strength
    "shine_colour": (1.0, 0.97, 0.9),
    "ao_distance": 0.4,
    "ao_dark": 0.62,  # how dark a deep crease gets
}


def lin(c):
    return tuple((v / 12.92) if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4 for v in c)


def node(tree, kind, new):
    found = next((n for n in tree.nodes if n.type == kind), None)
    return found or tree.nodes.new(new)


def make_material(name, img, kind):
    m = bpy.data.materials.new(name)
    try:
        m.use_nodes = True
    except Exception:
        pass
    m.use_backface_culling = True  # exported single-sided
    nt = m.node_tree
    bsdf = node(nt, "BSDF_PRINCIPLED", "ShaderNodeBsdfPrincipled")
    out = node(nt, "OUTPUT_MATERIAL", "ShaderNodeOutputMaterial")
    nt.links.new(bsdf.outputs[0], out.inputs[0])
    tex = nt.nodes.new("ShaderNodeTexImage")
    tex.image = img
    tex.interpolation = "Closest"
    nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    bsdf.inputs["Roughness"].default_value = 0.75
    try:
        bsdf.inputs["Specular IOR Level"].default_value = 0.25
    except Exception:
        pass
    if kind in ("glow", "gem"):
        nt.links.new(tex.outputs["Color"], bsdf.inputs["Emission Color"])
        bsdf.inputs["Emission Strength"].default_value = 0.85 if kind == "glow" else 0.55
    if kind == "gem":
        bsdf.inputs["Roughness"].default_value = 0.2
    if kind == "clear":
        nt.links.new(tex.outputs["Color"], bsdf.inputs["Emission Color"])
        bsdf.inputs["Emission Strength"].default_value = 0.7
        bsdf.inputs["Alpha"].default_value = 0.9
        bsdf.inputs["Roughness"].default_value = 0.15
        try:
            m.surface_render_method = "BLENDED"
        except Exception:
            m.blend_method = "BLEND"
    return m


def flat_material(name, colour):
    """One flat colour, single-sided: the outline shell."""
    m = bpy.data.materials.new(name)
    try:
        m.use_nodes = True
    except Exception:
        pass
    bsdf = node(m.node_tree, "BSDF_PRINCIPLED", "ShaderNodeBsdfPrincipled")
    rgb = (*lin(K.hex_rgb(colour)), 1.0)
    bsdf.inputs["Base Color"].default_value = rgb
    bsdf.inputs["Emission Color"].default_value = rgb
    bsdf.inputs["Emission Strength"].default_value = 0.6
    bsdf.inputs["Roughness"].default_value = 1.0
    m.use_backface_culling = True
    return m


def make_bake_material():
    """What gets baked into each Body texture: the flat face colour painted like the reference sheets. Shadows are a
    deeper, richer shade of the same colour (not grey), faces turned to the light get a soft highlight, creases
    where parts meet go darker, and the whole tool is a little lighter toward the top left."""
    m = bpy.data.materials.new("ShovelBake")
    try:
        m.use_nodes = True
    except Exception:
        pass
    nt = m.node_tree
    for n in list(nt.nodes):
        nt.nodes.remove(n)
    link = nt.links.new
    light = Vector(BAKE["light"]).normalized()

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
    offset = new("ShaderNodeVectorMath", operation="SUBTRACT")
    link(geo.outputs["Position"], offset.inputs[0])
    offset.inputs[1].default_value = BAKE["centre"]
    across = new("ShaderNodeVectorMath", operation="DOT_PRODUCT")
    link(offset.outputs["Vector"], across.inputs[0])
    across.inputs[1].default_value = light
    lift = ranged(across.outputs["Value"], -2, 2, -BAKE["gradient"], BAKE["gradient"], smooth=False)
    total = new("ShaderNodeMath", operation="ADD")
    link(half, total.inputs[0])
    link(lift, total.inputs[1])
    ao = new("ShaderNodeAmbientOcclusion", samples=16, only_local=True)
    ao.inputs["Distance"].default_value = BAKE["ao_distance"]
    crease = ranged(ao.outputs["AO"], 0.3, 1.0, BAKE["ao_dark"], 1.0)
    lit = new("ShaderNodeMath", operation="MULTIPLY")
    link(total.outputs[0], lit.inputs[0])
    link(crease, lit.inputs[1])
    deep = new("ShaderNodeGamma")
    link(paint, deep.inputs["Color"])
    deep.inputs["Gamma"].default_value = BAKE["shadow_gamma"]
    shade = new("ShaderNodeVectorMath", operation="MULTIPLY")
    link(deep.outputs["Color"], shade.inputs[0])
    shade.inputs[1].default_value = BAKE["shadow_tint"]
    base = mix(ranged(lit.outputs[0], BAKE["shadow"][0], BAKE["shadow"][1], 0, 1), shade.outputs["Vector"], paint)
    final = mix(ranged(lit.outputs[0], BAKE["shine"][0], BAKE["shine"][1], 0, BAKE["shine"][2]), base, BAKE["shine_colour"])
    em = new("ShaderNodeEmission")
    link(final, em.inputs["Color"])
    link(em.outputs[0], new("ShaderNodeOutputMaterial").inputs[0])
    new("ShaderNodeTexImage", name="BakeTarget")
    return m


def bake_body(sc, ob, bake_mat):
    """Unwraps a Body and bakes its painted texture. Returns the material that uses it."""
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0.02)
    bpy.ops.object.mode_set(mode="OBJECT")
    img = bpy.data.images.new(ob.name, BAKE["size"], BAKE["size"], alpha=False)
    target = bake_mat.node_tree.nodes["BakeTarget"]
    target.image = img
    bake_mat.node_tree.nodes.active = target
    ob.data.materials.clear()
    ob.data.materials.append(bake_mat)
    sc.render.engine = "CYCLES"
    sc.cycles.samples = BAKE["samples"]
    sc.render.bake.margin = 8
    bpy.ops.object.bake(type="EMIT")
    os.makedirs(os.path.join(OUT, "tex"), exist_ok=True)
    img.filepath_raw = os.path.join(OUT, "tex", ob.name + ".png")
    img.file_format = "PNG"
    img.save()
    m = bpy.data.materials.new(ob.name)
    try:
        m.use_nodes = True
    except Exception:
        pass
    bsdf = node(m.node_tree, "BSDF_PRINCIPLED", "ShaderNodeBsdfPrincipled")
    tex = m.node_tree.nodes.new("ShaderNodeTexImage")
    tex.image = img
    m.node_tree.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    m.node_tree.links.new(tex.outputs["Color"], bsdf.inputs["Emission Color"])
    bsdf.inputs["Emission Strength"].default_value = PREVIEW_GLOW  # set to 0 before export
    bsdf.inputs["Roughness"].default_value = 0.8
    try:
        bsdf.inputs["Specular IOR Level"].default_value = 0.25
    except Exception:
        pass
    m.use_backface_culling = True
    ob.data.materials.clear()
    ob.data.materials.append(m)
    sc.render.engine = "BLENDER_EEVEE"


def fill_palette(img):
    n = K.GRID * PX
    a = np.zeros((n, n, 4), dtype=np.float32)
    a[..., :3] = 0.5
    a[..., 3] = 1
    for i, h in enumerate(K.PALETTE):
        cx, cy = i % K.GRID, i // K.GRID
        a[cy * PX:(cy + 1) * PX, cx * PX:(cx + 1) * PX, :3] = K.hex_rgb(h)
    img.pixels.foreach_set(a[::-1].ravel())  # row 0 of the array is the top of the image
    img.filepath_raw = os.path.join(OUT, "ShovelPalette.png")
    img.file_format = "PNG"
    img.save()


def setup_render():
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_EEVEE"
    try:
        sc.eevee.taa_render_samples = 24
    except Exception:
        pass
    sc.view_settings.view_transform = "Standard"
    sc.view_settings.look = "None"
    sc.render.film_transparent = False
    sc.render.image_settings.file_format = "PNG"
    world = bpy.data.worlds.new("ShovelWorld")
    sc.world = world
    try:
        world.use_nodes = True
    except Exception:
        pass
    bg = node(world.node_tree, "BACKGROUND", "ShaderNodeBackground")
    wout = node(world.node_tree, "OUTPUT_WORLD", "ShaderNodeOutputWorld")
    world.node_tree.links.new(bg.outputs[0], wout.inputs[0])
    bg.inputs[0].default_value = (*lin(K.hex_rgb(BG)), 1.0)
    bg.inputs[1].default_value = 1.0
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
    cam.data.type = "ORTHO"
    cam.data.clip_end = 200
    cam.location = (0, -40, 0)
    cam.rotation_euler = (math.radians(90), 0, 0)
    sc.collection.objects.link(cam)
    sc.camera = cam
    for name, energy, euler, shadow in (("Key", 1.6, (50, 0, -40), True), ("Fill", 0.5, (74, 0, 50), False), ("Rim", 0.4, (118, 0, 150), False)):
        sun = bpy.data.objects.new(name, bpy.data.lights.new(name, "SUN"))
        sun.data.energy = energy
        sun.data.use_shadow = shadow
        sun.rotation_euler = tuple(math.radians(a) for a in euler)
        sc.collection.objects.link(sun)
    return sc, cam


def render(sc, cam, objs, everything, path, pose, w=460, h=384, margin=1.08):
    pts = [pose @ (ob.matrix_world @ Vector(c)) for ob in objs for c in ob.bound_box]
    lo = Vector([min(p[i] for p in pts) for i in range(3)])
    hi = Vector([max(p[i] for p in pts) for i in range(3)])
    shift = Matrix.Translation(-(lo + hi) / 2) @ pose
    keep = {ob: ob.matrix_world.copy() for ob in objs}
    for ob in everything:
        ob.hide_render = ob not in keep
    for ob in objs:
        ob.matrix_world = shift @ keep[ob]
    cam.data.ortho_scale = max(hi.x - lo.x, (hi.z - lo.z) * w / h) * margin
    sc.render.resolution_x, sc.render.resolution_y = w, h
    sc.render.filepath = path
    bpy.ops.render.render(write_still=True)
    for ob in objs:
        ob.matrix_world = keep[ob]


def load_px(path):
    img = bpy.data.images.load(path)
    w, h = img.size
    a = np.empty(w * h * 4, dtype=np.float32)
    img.pixels.foreach_get(a)
    bpy.data.images.remove(img)
    return a.reshape(h, w, 4)[::-1].copy()


def resize(a, w, h):
    ys = ((np.arange(h) + 0.5) * a.shape[0] / h).astype(int)
    xs = ((np.arange(w) + 0.5) * a.shape[1] / w).astype(int)
    return a[ys][:, xs]


def save_px(a, path):
    h, w = a.shape[:2]
    img = bpy.data.images.new("sheet", w, h, alpha=True)
    img.pixels.foreach_set(np.ascontiguousarray(a[::-1]).ravel())
    img.filepath_raw = path
    img.file_format = "PNG"
    img.save()
    bpy.data.images.remove(img)


def compare_sheet(band, tiers, shots, w=460, h=384):
    found = glob.glob(os.path.join(REFS, f"band{band}.*"))
    if not found:
        return
    ref = load_px(found[0])
    H, W = ref.shape[:2]
    canvas = np.zeros((h * 2, w * 3, 4), np.float32)
    canvas[..., 3] = 1
    for k, tier in enumerate(tiers):
        canvas[0:h, k * w:(k + 1) * w] = resize(ref[0:H // 2, k * W // 3:(k + 1) * W // 3], w, h)
        if tier in shots:
            canvas[h:2 * h, k * w:(k + 1) * w] = load_px(shots[tier])
    save_px(canvas, os.path.join(OUT, f"compare_band{band}.png"))


def main():
    os.makedirs(os.path.join(OUT, "renders"), exist_ok=True)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    lf.setup_scene()
    sc, cam = setup_render()
    img = bpy.data.images.new("ShovelPalette", K.GRID * PX, K.GRID * PX, alpha=False)
    mats = {kind: make_material("Shovel" + kind.capitalize(), img, kind) for kind in ("body", "glow", "clear", "gem")}
    mats["mark"] = mats["body"]
    bake_mat = make_bake_material()
    outline_mats = {}

    def material_for(s):
        def pick(cls):
            if K.kind_of(cls) == "outline":
                if s.outline not in outline_mats:
                    outline_mats[s.outline] = flat_material("ShovelOutline" + s.outline.lstrip("#"), s.outline)
                return outline_mats[s.outline]
            return mats[K.kind_of(cls)]
        return pick

    built, everything, marks, failures = [], [], [], []
    for fn in shovel_designs.DESIGNS + shovel_designs2.DESIGNS:
        s = fn()
        if ONLY and s.tier not in ONLY:
            continue
        objs = s.objects(sc.collection, material_for(s))
        mark = [ob for ob in objs if ob.name.endswith("_Mark")]
        objs = [ob for ob in objs if ob not in mark]
        for ob in mark:
            ob.hide_render = True
        marks += mark
        built.append((s, objs + mark))
        everything += objs
    fill_palette(img)
    bpy.context.view_layer.update()
    for s, objs in built:
        for ob in objs:
            if K.kind_of(ob.name.split("_", 1)[1]) == "body":  # Body and the opaque floating pieces
                bake_body(sc, ob, bake_mat)
    pose = K.rot("Y", LEAN) @ K.rot("X", TILT) @ K.rot("Z", YAW)
    manifest, shots = [], {}
    for s, objs in built:
        meshes, tris = [], 0
        mark = [ob for ob in objs if ob.name.endswith("_Mark")]
        objs = [ob for ob in objs if ob not in mark]
        for ob in mark:
            ok, fails, report = lf.gate(ob, "tiny")
            if not ok:
                failures.append(f"{ob.name}: {'; '.join(fails)}")
            meshes.append({"name": ob.name, "class": "Mark", "kind": "mark", "float": False, "color": None, "alpha": None, "tris": report["tris"]})
        for ob in objs:
            cls = ob.name.split("_", 1)[1]
            if cls == "Outline":  # an inside-out shell by design: it would fail the gate's normal checks
                count = sum(len(p.vertices) - 2 for p in ob.data.polygons)
                tris += count
                meshes.append({"name": ob.name, "class": cls, "kind": "outline", "float": False, "color": s.outline, "alpha": None, "tris": count})
                continue
            sym = "X" if (s.symmetric and not cls.startswith("Float")) else None
            ok, fails, report = lf.gate(ob, "hero" if cls == "Body" else "weapon", symmetric=sym)
            if not ok:
                failures.append(f"{ob.name}: {'; '.join(fails)}")
            tris += report["tris"]
            meta = s.meta.get(cls, {})
            meshes.append({"name": ob.name, "class": cls, "kind": K.kind_of(cls), "float": cls.startswith("Float"),
                           "color": meta.get("color"), "alpha": meta.get("alpha"), "tris": report["tris"]})
        zs = [(ob.matrix_world @ Vector(c)).z for ob in objs for c in ob.bound_box]
        xs = [(ob.matrix_world @ Vector(c)).x for ob in objs for c in ob.bound_box]
        manifest.append({"tier": s.tier, "id": s.id, "key": s.key, "name": s.name, "band": s.band, "tris": tris,
                         "height": round(max(zs) - min(zs), 3), "width": round(max(xs) - min(xs), 3),
                         "gripFromTop": round(max(zs) - s.grip_z, 3), "gripZ": round(s.grip_z, 3), "tipZ": round(s.tip_z, 3), "meshes": meshes})
        shots[s.tier] = os.path.join(OUT, "renders", f"{s.id}_{s.key}.png")
        render(sc, cam, objs, everything, shots[s.tier], pose)
        print(f"[shovel] T{s.tier:02d} {s.name}: {tris} tris, {len(objs)} meshes, height {manifest[-1]['height']}")
    for band in range(1, 9):
        tiers = [band * 3 - 2, band * 3 - 1, band * 3]
        if any(t in shots for t in tiers):
            compare_sheet(band, tiers, shots)
    # The import pack: every shovel in a row, standing upright, positions baked into the meshes.
    first = min(s.tier for s, _ in built)
    count = len(built)
    for n, (s, objs) in enumerate(built):
        for ob in objs:
            ob.data.transform(Matrix.Translation(((n - (count - 1) / 2) * SPACING, 0, 0)))
    bpy.context.view_layer.update()
    for ob in everything:
        ob.hide_render = False
    render(sc, cam, everything, everything, os.path.join(OUT, "lineup.png"), Matrix.Identity(4), w=2400, h=420, margin=1.04)
    if not ONLY:
        for mat in bpy.data.materials:  # the preview glow is for the renders only: Roblox must not get it as a glow map
            if mat.node_tree and not mat.name.startswith("ShovelGlow"):
                for n in mat.node_tree.nodes:
                    if n.type == "BSDF_PRINCIPLED":
                        for link in list(n.inputs["Emission Color"].links):
                            mat.node_tree.links.remove(link)
                        n.inputs["Emission Strength"].default_value = 0.0
        # No colour attributes in the file: Roblox multiplies vertex colours into every part (measured in Studio:
        # the first import came out dark and red). The "paint" layer was only the base for the baked textures.
        for ob in everything + marks:
            for attr in list(ob.data.color_attributes):
                ob.data.color_attributes.remove(attr)
        bpy.ops.object.select_all(action="DESELECT")
        for ob in everything + marks:
            ob.select_set(True)
        bpy.context.view_layer.objects.active = everything[0]
        bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, PACK + ".glb"), export_format="GLB", use_selection=True, export_apply=True,
                                  export_yup=True, export_normals=True, export_draco_mesh_compression_enable=False, export_vertex_color="NONE")
        with open(os.path.join(OUT, "shovels.json"), "w", encoding="utf-8") as f:
            json.dump({"pack": PACK, "spacing": SPACING, "mark": K.MARK, "markFront": K.MARK_FRONT, "palette": K.PALETTE, "shovels": manifest}, f, indent=1)
    print(f"[shovel] built {count} (first tier {first}), palette colours {len(K.PALETTE)}, total tris {sum(m['tris'] for m in manifest)}")
    print(f"[shovel] gate failures: {len(failures)}")
    for line in failures:
        print("  FAIL " + line)


if __name__ == "__main__":  # art/shovels_long/build.py imports this file for its materials, bake and render helpers
    main()
