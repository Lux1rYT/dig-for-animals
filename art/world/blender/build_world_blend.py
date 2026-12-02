"""Dig for Animals: the reference world (Workspace.World of DigForAnimals_World.rbxl) rebuilt in Blender, part for
part, with the brick kit's modelled stands standing in their slots.

  blender -b --factory-startup --python build_world_blend.py -- <export_dir> <out.blend> [--stands <kit/out/game>]

<export_dir> holds what art/world/blender/export_world.luau wrote from Studio (parts_*.json, models.json,
world.json). Every BasePart becomes geometry in its exact place, size, colour and material; the parts of one Roblox
Model become one Blender object (origin at the model's pivot, nested models parented), loose parts become one object
per folder, and folders become collections. The checker tile is the same image with the same offsets as in Studio.
SurfaceGui texts become text objects, the stall icons (BillboardGuis) become cards that turn to the camera, and the
PointLights become point lights. Invisible parts (markers, colliders) go to a hidden collection.

With --stands, the kit's game GLBs (UpgradeHubStand, SellHubStand, RebirthLandmark) are placed in the five slots
the kit assigns them (Upgrade, Sell1, Sell2, Sell3, Rebirth), on the ground with their lift, front (the counter)
towards the ring path, with the station's short word on the boards, as IMPORT.md describes. The generated stall parts
they replace go to a hidden collection "Replaced by stands"; the prompt pads, the attendant marker, the foot props and
the icon stay.

Axes: Roblox (X east, Y up, Z south) becomes Blender (x east, y north, z up): (X, -Z, Y). 1 unit = 1 stud. The same
as the kit's build_hub_scene.py.
Not carried over: particle emitters (empties mark where they are), the ambience script's per-depth light, Atmosphere
fog, bloom and colour grading, UIStroke outlines on text, sound.
Status: run 2026-12-01 (Blender 5.2, build 9: 8,059 parts, 677 models, 998 objects in about 4 s), with the fixes of
two review rounds against the Studio captures (renders/v006).
"""
import json
import math
import os
import sys
import time

import bmesh
import bpy
from mathutils import Matrix, Vector

T0 = time.time()
EXPORT = OUT = STANDS = None  # set by main() from the command line
HERE = os.path.dirname(os.path.abspath(__file__))
WORLD_DIR = os.path.normpath(os.path.join(HERE, ".."))  # art/world
TEXTURES = os.path.join(WORLD_DIR, "textures")

# ------------------------------------------------------------------------------------------------ settings
P = {  # numbers of this conversion (render look), not world dimensions
    "invisible_at": 0.98,  # parts at least this transparent are hidden markers or colliders
    "cylinder_sides": 32,
    "ball_rings": 12,
    "neon_strength": 2.6,  # Neon shows its colour about 1.5x brighter (Hub.neonScale 0.65, measured chart): 1.54^2.2 in linear
    "icon_rim": 0.12,  # the white UIStroke round a stall icon, in studs
    "plastic_roughness": 0.55,
    "plastic_specular": 0.0,  # Roblox's presets have EnvironmentSpecularScale 0; a Blender sheen greyed dark floors seen at a grazing angle
    "sun_angle": 0.1,  # degrees. Roblox's shadow edge stays crisp at any distance; this keeps the penumbra under 0.6 stud at a 330-stud throw
    "text_lift": 0.02,  # text and its backing stand this far off the face
    "text_fill": 0.86,  # a scaled text fills at most this share of its box
    "gotham_width": 0.82,  # Gotham Bold's line width over Arial Black's at the same letter height (for Roblox's line breaks):
    # 0.78 to 0.85 give all eight breaks seen in the Studio captures (Coming Soon / Here, Pet Shop Here, ...), 0.82 the middle
    "cap_height": 0.70,  # Gotham's capital height as a share of TextSize (Roblox's line height)
    "light_energy_per_stud": 40.0,  # point light watts = brightness x range x this
    "text_font": r"C:\Windows\Fonts\ariblk.ttf",  # Arial Black, the nearest stock font to Gotham Black/Bold
    "sign_pad": 0.06,  # Art.sign's padding share, used for the stands' boards too
}
STAND_LIGHTS = {"lantern": (1.2, 12, "FFD27A"), "forge": (1.6, 14, "FF9A3C"), "brazier": (1.8, 18, "FF8A2A")}  # kit_config.STUDIO["lights"]
TILE_FILES = {  # Config.Tile asset ids -> the images uploaded from art/world/textures
    "127401899957214": "tile_overlay_v002.png",
    "112640579730049": "tile_overlay_strong_v002.png",
    "99323065963619": "tile_grey_v002.png",
    "124090025717687": "tile_grey_strong_v002.png",
}
STAND_SLOTS = {"Upgrade": "UpgradeHubStand", "Sell1": "SellHubStand", "Sell2": "SellHubStand", "Sell3": "SellHubStand", "Rebirth": "RebirthLandmark"}
KEEP_AT_STAND = ("PromptZonePath", "PromptZonePit", "NpcMarker")  # direct parts of a stall that stay beside a stand

# Roblox -> Blender: (X, Y, Z) -> (X, -Z, Y)
C = Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))
CI = C.inverted()


def log(*a):
    print("[world]", *a, flush=True)


def rb(f):
    """CFrame:GetComponents() -> 4x4 Roblox matrix."""
    x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = f
    return Matrix(((r00, r01, r02, x), (r10, r11, r12, y), (r20, r21, r22, z), (0, 0, 0, 1)))


def to_blender(m_rb):
    """A Roblox transform as a Blender transform (local z up, local -y = the Roblox -Z... see C)."""
    return C @ m_rb @ CI


def srgb_to_linear(c):
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def lin(rgb):
    return tuple(srgb_to_linear(max(0.0, min(1.0, v))) for v in rgb)


# ------------------------------------------------------------------------------------------------ the export
def load_export():
    parts = []
    k = 1
    while True:
        path = os.path.join(EXPORT, f"parts_{k:02d}.json")
        if not os.path.exists(path):
            break
        with open(path, encoding="utf-8") as f:
            data = json.load(f)
        parts.extend(data["parts"])
        k += 1
    with open(os.path.join(EXPORT, "models.json"), encoding="utf-8") as f:
        models = json.load(f)
    with open(os.path.join(EXPORT, "world.json"), encoding="utf-8") as f:
        world = json.load(f)
    if world.get("partCount") != len(parts):
        raise SystemExit(f"export incomplete: world.json says {world.get('partCount')} parts, files hold {len(parts)}")
    return parts, models, world


# ------------------------------------------------------------------------------------------------ faces
# Each face of a block in the part's own Roblox frame: normal, the direction "right" and "up" as seen from
# outside. Roblox lays a Texture from the face's top-left corner (seen from outside): U to the right, V down,
# both plus the offsets. Derived from the generator's own offsets (gen/Art.luau tileTop and tileWall, measured in
# Studio): the Top face's U runs to -X from the +X edge and its V to -Z from the +Z edge.
FACES = {
    "Right": (Vector((1, 0, 0)), Vector((0, 0, -1)), Vector((0, 1, 0))),
    "Left": (Vector((-1, 0, 0)), Vector((0, 0, 1)), Vector((0, 1, 0))),
    "Back": (Vector((0, 0, 1)), Vector((1, 0, 0)), Vector((0, 1, 0))),
    "Front": (Vector((0, 0, -1)), Vector((-1, 0, 0)), Vector((0, 1, 0))),
    "Top": (Vector((0, 1, 0)), Vector((-1, 0, 0)), Vector((0, 0, 1))),
    "Bottom": (Vector((0, -1, 0)), Vector((1, 0, 0)), Vector((0, 0, 1))),  # checked against WCP2_b01_bottom_raised_S (the ceiling slabs)
}


def half_along(size, axis):
    return abs(axis.x) * size[0] / 2 + abs(axis.y) * size[1] / 2 + abs(axis.z) * size[2] / 2


def face_uv(point, face, size, tex):
    """UV of a point (part frame) on a face carrying the Texture `tex` (Blender UV: v up, so V is negated)."""
    n, right, up = FACES[face]
    hr, hu = half_along(size, right), half_along(size, up)
    d_right = point.dot(right) + hr  # from the left edge
    d_down = hu - point.dot(up)  # from the top edge
    u = (d_right + tex["ou"]) / tex["su"]
    v = (d_down + tex["ov"]) / tex["sv"]
    return (u, -v)


def classify_face(normal):
    """The NormalId whose direction is closest to a face normal (part frame)."""
    best, name = -2.0, "Top"
    for k, (n, _, _) in FACES.items():
        d = normal.dot(n)
        if d > best:
            best, name = d, k
    return name


def shape_faces(shape, size):
    """Polygons of a shape in its own Roblox frame: [(verts, normal_id, smooth)], each polygon counter-clockwise
    seen from outside."""
    hx, hy, hz = size[0] / 2, size[1] / 2, size[2] / 2
    out = []
    if shape in ("Block", "Truss", "Mesh", "Union", "MeshPart", "UnionOperation"):
        for name, (n, r, u) in FACES.items():
            hn, hr, hu = half_along(size, n), half_along(size, r), half_along(size, u)
            c = n * hn
            quad = [c - r * hr - u * hu, c + r * hr - u * hu, c + r * hr + u * hu, c - r * hr + u * hu]
            out.append((quad, name, False))
    elif shape == "Wedge":
        # right angle at -Y, +Z (gen/Kit.luau, measured in Studio): the slope runs from the bottom front edge to the
        # top back edge
        a, b = Vector((-hx, -hy, -hz)), Vector((hx, -hy, -hz))
        c_, d = Vector((hx, -hy, hz)), Vector((-hx, -hy, hz))
        e, f = Vector((hx, hy, hz)), Vector((-hx, hy, hz))
        out.append(([a, b, c_, d], "Bottom", False))
        out.append(([d, c_, e, f], "Back", False))
        out.append(([b, e, c_], "Right", False))
        out.append(([a, d, f], "Left", False))
        out.append(([a, f, e, b], "Top", False))  # the slope; Roblox calls a wedge's slope its Top
    elif shape == "CornerWedge":
        # peak above the +X, -Z corner? not used by the generators; drawn as a block if it ever appears
        return shape_faces("Block", size)
    elif shape == "Cylinder":
        n = P["cylinder_sides"]
        r_y, r_z = size[1] / 2, size[2] / 2
        rad = min(r_y, r_z)
        ring = [(math.cos(2 * math.pi * k / n) * rad, math.sin(2 * math.pi * k / n) * rad) for k in range(n)]
        left = [Vector((-hx, y, z)) for (y, z) in ring]
        right = [Vector((hx, y, z)) for (y, z) in ring]
        out.append((list(reversed(left)), "Left", False))
        out.append((right, "Right", False))
        for k in range(n):
            k2 = (k + 1) % n
            mid = (Vector((0, ring[k][0], ring[k][1])) + Vector((0, ring[k2][0], ring[k2][1]))) / 2
            out.append(([left[k], left[k2], right[k2], right[k]], classify_face(mid.normalized()), True))
    elif shape == "Ball":
        rad = min(size) / 2
        rings, segs = P["ball_rings"], P["ball_rings"] * 2
        pts = []
        for i in range(rings + 1):
            th = math.pi * i / rings
            row = []
            for j in range(segs):
                ph = 2 * math.pi * j / segs
                row.append(Vector((math.sin(th) * math.cos(ph) * rad, math.cos(th) * rad, math.sin(th) * math.sin(ph) * rad)))
            pts.append(row)
        for i in range(rings):
            for j in range(segs):
                j2 = (j + 1) % segs
                poly = [pts[i][j], pts[i][j2], pts[i + 1][j2], pts[i + 1][j]]
                if i == 0:
                    poly = [pts[i][j], pts[i + 1][j2], pts[i + 1][j]]
                elif i == rings - 1:
                    poly = [pts[i][j], pts[i][j2], pts[i + 1][j]]
                mid = sum(poly, Vector()) / len(poly)
                out.append((poly, classify_face(mid.normalized()), True))
    else:
        return shape_faces("Block", size)
    return out


# ------------------------------------------------------------------------------------------------ materials
def socket(node, name, kind=None, out=False):
    for s in (node.outputs if out else node.inputs):
        if s.name == name and (kind is None or s.type == kind):
            return s
    raise KeyError(f"{node.bl_idname} has no {'output' if out else 'input'} {name} ({kind})")


def set_input(node, names, value):
    for name in names:
        if name in node.inputs:
            node.inputs[name].default_value = value
            return True
    return False


IMAGES = {}


def tile_image(asset):
    key = asset.replace("rbxassetid://", "").strip()
    if key not in TILE_FILES:
        return None
    if key not in IMAGES:
        path = os.path.join(TEXTURES, TILE_FILES[key])
        img = bpy.data.images.load(path, check_existing=True)
        img.colorspace_settings.name = "Non-Color"  # raw sRGB values: mixed over the raw part colour, then decoded
        img.pack()
        IMAGES[key] = img
    return IMAGES[key]


MATERIALS = {}


def math_node(nt, op, a, b):
    n = nt.nodes.new("ShaderNodeMath")
    n.operation = op
    for i, v in enumerate((a, b)):
        if isinstance(v, (int, float)):
            n.inputs[i].default_value = v
        else:
            nt.links.new(v, n.inputs[i])
    return n.outputs[0]


def srgb_to_linear_node(nt, color_out):
    """The exact sRGB decoding of a colour socket, channel by channel, from math nodes."""
    sep = nt.nodes.new("ShaderNodeSeparateColor")
    nt.links.new(color_out, sep.inputs[0])
    comb = nt.nodes.new("ShaderNodeCombineColor")
    for k in range(3):
        c = sep.outputs[k]
        low = math_node(nt, "DIVIDE", c, 12.92)
        high = math_node(nt, "POWER", math_node(nt, "DIVIDE", math_node(nt, "ADD", c, 0.055), 1.055), 2.4)
        is_low = math_node(nt, "LESS_THAN", c, 0.04045)
        nt.links.new(math_node(nt, "ADD", high, math_node(nt, "MULTIPLY", is_low, math_node(nt, "SUBTRACT", low, high))), comb.inputs[k])
    return comb.outputs[0]


def material(kind, image_key=None, alpha=False):
    """kind: plastic | neon | glass. image_key: a tile id or None. One material per combination; the colour comes
    from the face-corner attribute Col (linear RGBA, A = 1 - Transparency). A tiled face mixes the tile (times its
    tint, TileTint) over the raw sRGB colour ColRaw, as Roblox does, and decodes the result to linear."""
    key = (kind, image_key, alpha)
    if key in MATERIALS:
        return MATERIALS[key]
    name = f"rbx_{kind}" + (f"_tile_{TILE_FILES[image_key].replace('.png', '')}" if image_key else "") + ("_alpha" if alpha else "")
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    col = nt.nodes.new("ShaderNodeAttribute")
    col.attribute_name = "Col"
    base = socket(col, "Color", out=True)
    alpha_out = socket(col, "Alpha", out=True)
    if image_key:
        raw = nt.nodes.new("ShaderNodeAttribute")
        raw.attribute_name = "ColRaw"
        uv = nt.nodes.new("ShaderNodeUVMap")
        uv.uv_map = "TileUV"
        img = nt.nodes.new("ShaderNodeTexImage")
        img.image = IMAGES[image_key]
        img.extension = "REPEAT"
        img.interpolation = "Linear"
        nt.links.new(socket(uv, "UV", out=True), socket(img, "Vector"))
        tint = nt.nodes.new("ShaderNodeAttribute")
        tint.attribute_name = "TileTint"
        tinted = nt.nodes.new("ShaderNodeMix")
        tinted.data_type = "RGBA"
        tinted.blend_type = "MULTIPLY"
        socket(tinted, "Factor", "VALUE").default_value = 1.0
        nt.links.new(socket(img, "Color", out=True), socket(tinted, "A", "RGBA"))
        nt.links.new(socket(tint, "Color", out=True), socket(tinted, "B", "RGBA"))
        fac = nt.nodes.new("ShaderNodeMath")
        fac.operation = "MULTIPLY"
        nt.links.new(socket(img, "Alpha", out=True), fac.inputs[0])
        nt.links.new(socket(tint, "Alpha", out=True), fac.inputs[1])
        over = nt.nodes.new("ShaderNodeMix")
        over.data_type = "RGBA"
        over.blend_type = "MIX"
        nt.links.new(socket(fac, "Value", out=True), socket(over, "Factor", "VALUE"))
        nt.links.new(socket(raw, "Color", out=True), socket(over, "A", "RGBA"))
        nt.links.new(socket(tinted, "Result", "RGBA", out=True), socket(over, "B", "RGBA"))
        base = srgb_to_linear_node(nt, socket(over, "Result", "RGBA", out=True))
    if kind == "neon":
        em = nt.nodes.new("ShaderNodeEmission")
        nt.links.new(base, socket(em, "Color"))
        socket(em, "Strength").default_value = P["neon_strength"]
        shader = socket(em, "Emission", out=True)
        if alpha:
            mix = nt.nodes.new("ShaderNodeMixShader")
            transp = nt.nodes.new("ShaderNodeBsdfTransparent")
            nt.links.new(alpha_out, mix.inputs[0])
            nt.links.new(socket(transp, "BSDF", out=True), mix.inputs[1])
            nt.links.new(shader, mix.inputs[2])
            shader = mix.outputs[0]
    else:
        bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
        nt.links.new(base, socket(bsdf, "Base Color"))
        set_input(bsdf, ["Roughness"], 0.15 if kind == "glass" else P["plastic_roughness"])
        set_input(bsdf, ["Specular IOR Level", "Specular"], 0.5 if kind == "glass" else P["plastic_specular"])
        if alpha:
            nt.links.new(alpha_out, socket(bsdf, "Alpha"))
        shader = socket(bsdf, "BSDF", out=True)
    nt.links.new(shader, socket(out, "Surface"))
    if alpha:
        if hasattr(m, "surface_render_method"):
            m.surface_render_method = "BLENDED"
        elif hasattr(m, "blend_method"):
            m.blend_method = "BLEND"
        m.use_backface_culling = True
        if hasattr(m, "use_transparency_overlap"):
            m.use_transparency_overlap = False
    MATERIALS[key] = m
    return m


def material_kind(rbx_material):
    if rbx_material == "Neon":
        return "neon"
    if rbx_material in ("Glass", "ForceField"):
        return "glass"
    return "plastic"


def flat_material(name, rgb, emission=0.0, alpha=1.0):
    """A one-colour material for texts, icons and their cards (unlit like a SurfaceGui with LightInfluence 0)."""
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    em = nt.nodes.new("ShaderNodeEmission")
    socket(em, "Color").default_value = (*lin(rgb), 1.0)
    socket(em, "Strength").default_value = 1.0 if emission <= 0 else emission
    shader = socket(em, "Emission", out=True)
    if alpha < 1.0:
        mix = nt.nodes.new("ShaderNodeMixShader")
        mix.inputs[0].default_value = alpha
        transp = nt.nodes.new("ShaderNodeBsdfTransparent")
        nt.links.new(socket(transp, "BSDF", out=True), mix.inputs[1])
        nt.links.new(shader, mix.inputs[2])
        shader = mix.outputs[0]
        if hasattr(m, "surface_render_method"):
            m.surface_render_method = "BLENDED"
    nt.links.new(shader, socket(out, "Surface"))
    return m


# ------------------------------------------------------------------------------------------------ mesh builder
class MeshBuilder:
    """Collects polygons for one Blender object: positions in the object's frame, a material slot, colours and
    the tile UV per corner."""

    def __init__(self):
        self.verts, self.faces, self.mats, self.cols, self.raws, self.tints, self.uvs, self.smooth = [], [], [], [], [], [], [], []
        self.slots = {}

    def slot(self, mat):
        if mat.name not in self.slots:
            self.slots[mat.name] = (len(self.slots), mat)
        return self.slots[mat.name][0]

    def add_part(self, part, to_object):
        """to_object: Roblox part frame -> Blender object frame (4x4)."""
        size = part["s"]
        shape = part["sh"]
        colour = (*lin(part["col"]), 1.0 - min(1.0, part["t"]))
        raw_colour = (*part["col"], 1.0 - min(1.0, part["t"]))
        textures = {t["face"]: t for t in part.get("tex", [])}
        kind = material_kind(part["m"])
        alpha = part["t"] > 0.001
        rot = to_object.to_3x3()
        for poly, face, smooth in shape_faces(shape, size):
            tex = textures.get(face)
            image_key = None
            if tex:
                key = tex["id"].replace("rbxassetid://", "").strip()
                if tile_image(tex["id"]) is not None:
                    image_key = key
            mat = material(kind, image_key, alpha)
            base = len(self.verts)
            for p in poly:
                self.verts.append(to_object @ p)
                self.cols.append(colour)
                self.raws.append(raw_colour)
                if tex and image_key:
                    self.uvs.append(face_uv(p, face, size, tex))
                    self.tints.append((*tex["col"], 1.0 - min(1.0, tex["t"])))
                else:
                    self.uvs.append((0.0, 0.0))
                    self.tints.append((1.0, 1.0, 1.0, 0.0))
            self.faces.append(tuple(range(base, base + len(poly))))
            self.mats.append(self.slot(mat))
            self.smooth.append(smooth)
        del rot

    def build(self, name):
        me = bpy.data.meshes.new(name)
        me.from_pydata([tuple(v) for v in self.verts], [], self.faces)
        for _, (index, mat) in sorted(self.slots.items(), key=lambda kv: kv[1][0]):
            me.materials.append(mat)
        me.polygons.foreach_set("material_index", self.mats)
        me.polygons.foreach_set("use_smooth", self.smooth)
        n_loops = len(me.loops)
        # from_pydata keeps the corner order of each face, so loop i belongs to vertex i
        loop_verts = [0] * n_loops
        me.loops.foreach_get("vertex_index", loop_verts)
        col = me.color_attributes.new("Col", "FLOAT_COLOR", "CORNER")
        raw = me.color_attributes.new("ColRaw", "FLOAT_COLOR", "CORNER")
        tint = me.color_attributes.new("TileTint", "FLOAT_COLOR", "CORNER")
        uv = me.uv_layers.new(name="TileUV")
        flat_col, flat_raw, flat_tint, flat_uv = [], [], [], []
        for vi in loop_verts:
            flat_col.extend(self.cols[vi])
            flat_raw.extend(self.raws[vi])
            flat_tint.extend(self.tints[vi])
            flat_uv.extend(self.uvs[vi])
        col.data.foreach_set("color", flat_col)
        raw.data.foreach_set("color", flat_raw)
        tint.data.foreach_set("color", flat_tint)
        uv.data.foreach_set("uv", flat_uv)
        me.validate(clean_customdata=False)
        me.update()
        return me


# ------------------------------------------------------------------------------------------------ scene structure
def new_collection(name, parent):
    c = bpy.data.collections.new(name)
    parent.children.link(c)
    return c


def unique_name(base, used):
    name = base[:60]
    k = 2
    while name in used:
        name = f"{base[:55]}~{k}"
        k += 1
    used.add(name)
    return name


def main():
    global EXPORT, OUT, STANDS
    argv = sys.argv[sys.argv.index("--") + 1:]
    EXPORT = os.path.abspath(argv[0])
    OUT = os.path.abspath(argv[1])
    STANDS = os.path.abspath(argv[argv.index("--stands") + 1]) if "--stands" in argv else None
    parts, models_data, world = load_export()
    models = {m["id"]: m for m in models_data["models"]}  # by id: paths repeat (kit clones share names)
    log(f"export: {len(parts)} parts, {len(models)} models, {len(world.get('lights', []))} lights, "
        f"{len(world.get('billboards', []))} billboards, {len(world.get('emitters', []))} emitters")

    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.name = "DigForAnimals_World"
    scene.unit_settings.system = "NONE"
    root = new_collection("World", scene.collection)
    hidden_root = new_collection("Hidden", scene.collection)
    invisible_coll = new_collection("Invisible parts (markers, colliders)", hidden_root)
    replaced_coll = new_collection("Replaced by stands (generated stall parts)", hidden_root)
    emitter_coll = new_collection("Particle emitters (not simulated)", hidden_root)
    kit_coll = new_collection("Stand kit (sources of the instances)", hidden_root)

    # collections for folders, by Roblox path
    coll_by_path = {"": root}
    used_coll_names = {c.name for c in bpy.data.collections}

    def folder_collection(path):
        if path in coll_by_path:
            return coll_by_path[path]
        parent_path = path.rsplit("/", 1)[0] if "/" in path else ""
        parent = folder_collection(parent_path)
        short = path.rsplit("/", 1)[-1]
        name = short if short not in used_coll_names else f"{short} [{parent_path.rsplit('/', 1)[-1] or 'World'}]"
        name = unique_name(name, used_coll_names)
        c = new_collection(name, parent)
        c["rbx_path"] = path
        coll_by_path[path] = c
        return c

    # which stall models make way for a stand
    stand_models = {}
    if STANDS:
        for mid, m in models.items():
            sid = (m.get("at") or {}).get("StationId")
            if sid in STAND_SLOTS and m.get("fp", "").endswith("Stations"):
                stand_models[mid] = sid

    # group the parts: key = (owner, bucket), owner ("model", model id) or ("folder", folder path)
    groups = {}
    for part in parts:
        invisible = part["t"] >= P["invisible_at"]
        mid = part.get("mi")
        key = ("model", mid) if mid else ("folder", part.get("fp", ""))
        bucket = "invisible" if invisible else ("visible" if part.get("cs", True) else "noshadow")
        name = part["p"].rsplit("/", 1)[-1]
        if not invisible and mid in stand_models and part["p"].rsplit("/", 1)[0] == models[mid]["path"]:
            if name not in KEEP_AT_STAND:
                bucket = "replaced"
        groups.setdefault((key, bucket), []).append(part)

    used_names = set()
    model_objects = {}  # model id -> Blender object (visible owner)
    model_world = {mid: to_blender(rb(m["pivot"])) for mid, m in models.items()}  # pivot, Blender world

    def owner_object(key, bucket, plist):
        kind, ident = key
        if kind == "model":
            frame_b = model_world[ident]
            label = models[ident]["name"]
            path = models[ident]["path"]
        else:
            frame_b = Matrix.Identity(4)
            path = ident
            label = (path.rsplit("/", 1)[-1] or "World") + " parts"
        suffix = {"visible": "", "noshadow": " (no shadow)", "invisible": " (invisible)", "replaced": " (replaced by stand)"}[bucket]
        name = unique_name(label + suffix, used_names)
        builder = MeshBuilder()
        inv = frame_b.inverted()
        for part in plist:
            to_object = inv @ C @ rb(part["f"])
            builder.add_part(part, to_object)
        me = builder.build(name)
        ob = bpy.data.objects.new(name, me)
        ob.matrix_world = frame_b
        ob["rbx_path"] = path or "World"
        ob["rbx_parts"] = len(plist)
        if kind == "model":
            info = models[ident]
            for k, v in (info.get("at") or {}).items():
                ob[f"rbx_attr_{k}"] = v
            if info.get("tg"):
                ob["rbx_tags"] = ",".join(info["tg"])
        if bucket == "invisible":
            invisible_coll.objects.link(ob)
            ob.display_type = "WIRE"
        elif bucket == "replaced":
            replaced_coll.objects.link(ob)
        else:
            if bucket == "noshadow":
                ob.visible_shadow = False  # CastShadow false in Studio
            folder_collection(models[ident].get("fp", "") if kind == "model" else path).objects.link(ob)
        return ob

    built = 0
    noshadow_objects = {}
    for (key, bucket), plist in sorted(groups.items(), key=lambda kv: (str(kv[0][0][1]), kv[0][1])):
        ob = owner_object(key, bucket, plist)
        built += 1
        if key[0] == "model" and bucket == "visible":
            model_objects[key[1]] = ob
        elif key[0] == "model" and bucket == "noshadow":
            noshadow_objects[key[1]] = ob
    # a model's non-casting parts hang under its casting object (or stand for the model if it has nothing else)
    for mid, ob in noshadow_objects.items():
        if mid not in model_objects:
            model_objects[mid] = ob
        else:
            ob.parent = model_objects[mid]
            ob.matrix_parent_inverse = model_world[mid].inverted()
            ob.matrix_basis = model_world[mid]

    # models with no visible parts of their own (only sub-models) get an empty, so children can hang under them
    for mid, m in models.items():
        if mid not in model_objects:
            em = bpy.data.objects.new(unique_name(m["name"], used_names), None)
            em.empty_display_size = 1.0
            em.matrix_world = model_world[mid]
            em["rbx_path"] = m["path"]
            folder_collection(m.get("fp", "")).objects.link(em)
            model_objects[mid] = em

    # parenting: a model under its parent model, keeping its world placement
    for mid, ob in model_objects.items():
        parent = models[mid].get("parent")
        if parent and parent in model_objects:
            ob.parent = model_objects[parent]
            ob.matrix_parent_inverse = model_world[parent].inverted()
            ob.matrix_basis = model_world[mid]
    log(f"objects: {built} part groups, {len(model_objects)} models, {round(time.time() - T0, 1)} s")

    # ---- texts on parts (SurfaceGui TextLabels)
    font = bpy.data.fonts.load(P["text_font"]) if os.path.exists(P["text_font"]) else None
    text_coll = new_collection("Texts (SurfaceGuis)", root)
    text_count = 0
    part_by_id = {p["i"]: p for p in parts}
    for part in parts:
        mid = part.get("mi")
        replaced = (mid in stand_models and part["t"] < P["invisible_at"] and part["p"].rsplit("/", 1)[0] == models[mid]["path"]
                    and part["p"].rsplit("/", 1)[-1] not in KEEP_AT_STAND)
        for gui in part.get("sg", []):
            if not gui.get("enabled", True):
                continue
            text_count += place_gui_texts(part, gui, replaced_coll if replaced else text_coll, font, used_names)
    log(f"texts: {text_count}")

    # ---- the stall icons (BillboardGuis): cards that turn to the camera
    cam_data = bpy.data.cameras.new("ShotCamera")
    cam = bpy.data.objects.new("ShotCamera", cam_data)
    scene.collection.objects.link(cam)
    scene.camera = cam
    icon_coll = new_collection("Icons (BillboardGuis)", root)
    icons = 0
    for bb in world.get("billboards", []):
        if bb.get("at"):
            icons += place_billboard(bb, icon_coll, font, cam, used_names)
    log(f"icons: {icons}")

    # ---- lights and emitter marks
    light_coll = new_collection("Lights (PointLights)", root)
    for li in world.get("lights", []):
        if not li.get("at") or not li.get("enabled", True):
            continue
        data = bpy.data.lights.new(unique_name(li["name"], used_names), "POINT" if li["class"] == "PointLight" else "SPOT")
        data.color = lin(li["color"])
        data.energy = li["brightness"] * li["range"] * P["light_energy_per_stud"]
        data.use_shadow = bool(li.get("shadows"))
        data.shadow_soft_size = 1.5  # a lamp, not a point: softens the hot spots on nearby walls
        if hasattr(data, "use_custom_distance"):
            data.use_custom_distance = True
            data.cutoff_distance = li["range"]
        ob = bpy.data.objects.new(data.name, data)
        ob.matrix_world = Matrix.Translation(to_blender(rb(li["at"])).to_translation())
        ob["rbx_path"] = li["path"]
        ob["rbx_range"] = li["range"]
        light_coll.objects.link(ob)
    for e in world.get("emitters", []):
        if not e.get("at"):
            continue
        em = bpy.data.objects.new(unique_name("Emitter " + e["path"].rsplit("/", 2)[-2], used_names), None)
        em.empty_display_type = "SPHERE"
        em.matrix_world = Matrix.Translation(to_blender(rb(e["at"])).to_translation())
        em["rbx_path"] = e["path"]
        em["rbx_rate"] = e["rate"]
        emitter_coll.objects.link(em)

    # ---- sun and sky from the Surface preset
    setup_lighting(scene, world)

    # ---- the stands
    if STANDS:
        place_stands(scene, models, parts, stand_models, kit_coll, root, used_names, font, world)

    # ---- hide the hidden collections
    for c in hidden_root.children:
        lc = find_layer_collection(bpy.context.view_layer.layer_collection, c.name)
        if lc:
            lc.exclude = True
    # render settings
    scene.render.engine = "BLENDER_EEVEE"
    scene.render.resolution_x, scene.render.resolution_y = 1358, 753
    scene.view_settings.view_transform = "Standard"
    cam_data.sensor_fit = "VERTICAL"
    cam_data.angle_y = math.radians(70)  # Roblox's FieldOfView is vertical
    cam_data.clip_start, cam_data.clip_end = 0.5, 20000
    put_camera(cam, world, (-67.5, 7.7, 117), (-17.65, 1.56, 30.53))  # shot 1: plot 4's gate looking at the pit

    scene["rbx_export"] = json.dumps({"source": world.get("source"), "exported": world.get("exported"), "parts": len(parts), "models": len(models)})
    scene["rbx_presets"] = json.dumps(world.get("presets", {}))
    # images go inside the file (the tile and the stands' painted textures); the font stays a link to Windows' own
    for img in bpy.data.images:
        if img.source == "FILE" and not img.packed_file and img.filepath:
            img.pack()
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    bpy.ops.wm.save_as_mainfile(filepath=OUT, compress=True)
    log(f"saved {OUT} in {round(time.time() - T0, 1)} s")
    summary(parts, models, stand_models)


def find_layer_collection(lc, name):
    if lc.collection.name == name:
        return lc
    for child in lc.children:
        found = find_layer_collection(child, name)
        if found:
            return found
    return None


# ------------------------------------------------------------------------------------------------ texts
def roblox_wrap(words, box_w, box_h, width_of, cap1, fixed_size=None):
    """The line breaks Roblox gives a TextWrapped label: at the biggest TextSize where the whole text fits the box
    (or at its fixed TextSize when it is not TextScaled), each word goes on the current line if it fits, else on the
    next one (greedy). width_of(s) is Arial Black's width at text size 1; Gotham Bold at the same letter height is
    narrower (P gotham_width), and a line is TextSize tall, its capitals P cap_height of that."""
    k = P["gotham_width"] * P["cap_height"] / cap1  # Gotham's width per stud of TextSize, per unit of width_of
    ts = fixed_size or box_h
    while ts > box_h * 0.02:
        limit = box_w / (k * ts)  # the widest line allowed, in width_of's units
        lines, cur, ok = [], [], True
        for w in words:
            if cur and width_of(" ".join(cur + [w])) <= limit:
                cur = cur + [w]
                continue
            if cur:
                lines.append(cur)
            if width_of(w) > limit and not fixed_size:
                ok = False  # a word alone is too wide: Roblox shrinks the text rather than break the word
                break
            cur = [w]
        if ok:
            lines.append(cur)
            if fixed_size or len(lines) * ts <= box_h:
                return chr(10).join(" ".join(line) for line in lines)  # chr(10): a line break
        ts *= 0.98
    return " ".join(words)


_CAP1 = {}


def make_text(name, text, box_w, box_h, wrapped, rgb, font, coll, used, scaled=True, max_size=None, caps_fit=False):
    """A centred text object that fills a box like TextScaled, broken into lines like TextWrapped (roblox_wrap).
    Its size fills P text_fill of the box with the text's own outline (the hub's signs, checked against Studio). With
    caps_fit (one line, for the stands' short words) it is sized as Roblox sizes it instead: TextSize as big as the
    box allows, capitals P cap_height of it. Its local x reads to the right, y is up, z faces the viewer. Texts cast no
    shadow (a GUI does not)."""
    cu = bpy.data.curves.new("text", "FONT")
    if font:
        cu.font = font
    cu.align_x, cu.align_y = "CENTER", "CENTER"
    cu.size = 1.0
    ob = bpy.data.objects.new(unique_name(name, used), cu)
    coll.objects.link(ob)
    widths = {}

    def width_of(s):
        if s not in widths:
            cu.body = s
            bpy.context.view_layer.update()
            widths[s] = ob.dimensions.x
        return widths[s]

    if "cap" not in _CAP1:
        cu.body = "H"
        bpy.context.view_layer.update()
        _CAP1["cap"] = ob.dimensions.y or 0.72
    cap1 = _CAP1["cap"]
    words = text.split()
    body = text
    if wrapped and len(words) > 1 and chr(10) not in text and not caps_fit:
        body = roblox_wrap(words, box_w, box_h, width_of, cap1, None if scaled else max_size)
    cu.body = body
    bpy.context.view_layer.update()
    dims = ob.dimensions
    if dims.x <= 0 or dims.y <= 0:
        size = 0.01
    elif caps_fit:
        k = P["gotham_width"] * P["cap_height"] / cap1
        ts = min(box_h, box_w / (k * dims.x))  # Roblox's TextSize for one line
        size = min(P["cap_height"] * ts / cap1, box_w / dims.x)  # same capitals, but Arial Black kept inside the box
    else:
        best_size = min(box_w * P["text_fill"] / dims.x, box_h * P["text_fill"] / dims.y)
        size = best_size if scaled else min(best_size, max_size or best_size)
    cu.size = max(size, 0.01)
    if wrapped and chr(10) in body:
        log(f"wrap {text!r} box {box_w:.4f} x {box_h:.4f} -> {body!r}")
    ob.data.materials.append(flat_material("text", rgb))
    ob.visible_shadow = False
    return ob


def place_gui_texts(part, gui, coll, font, used):
    """Text objects for the TextLabels of one SurfaceGui, laid on the part's face."""
    face = gui["face"]
    if face not in FACES:
        return 0
    n, right, up = FACES[face]
    size = part["s"]
    hn, hr, hu = half_along(size, n), half_along(size, right), half_along(size, up)
    face_w, face_h = hr * 2, hu * 2
    if gui.get("sizing") == "PixelsPerStud":
        px_w, px_h = face_w * gui["pps"], face_h * gui["pps"]
    else:
        px_w, px_h = gui["canvas"][0], gui["canvas"][1]
    part_b = C @ rb(part["f"])
    made = 0
    for item in flatten_items(gui["items"], (0.0, 0.0, px_w, px_h)):
        rect, it = item
        x0, y0, w, h = rect
        if not it.get("visible", True) or w <= 0 or h <= 0:
            continue
        cx = (x0 + w / 2) / px_w * face_w - hr  # from the face centre, to the right
        cy = hr * 0 + hu - (y0 + h / 2) / px_h * face_h  # up
        sw, sh = w / px_w * face_w, h / px_h * face_h
        centre = n * (hn + P["text_lift"]) + right * cx + up * cy
        # the text's own frame: x = right, y = up, z = out of the face (all in the part frame), then to Blender
        basis = Matrix((
            (right.x, up.x, n.x, centre.x),
            (right.y, up.y, n.y, centre.y),
            (right.z, up.z, n.z, centre.z),
            (0.0, 0.0, 0.0, 1.0),
        ))
        world_m = part_b @ basis
        if it.get("bgT", 1) < 0.99:
            me = bpy.data.meshes.new("card")
            me.from_pydata([(-sw / 2, -sh / 2, -0.005), (sw / 2, -sh / 2, -0.005), (sw / 2, sh / 2, -0.005), (-sw / 2, sh / 2, -0.005)], [], [(0, 1, 2, 3)])
            me.materials.append(flat_material("card", it["bg"], alpha=1 - it["bgT"]))
            card = bpy.data.objects.new(unique_name("Card " + part["p"].rsplit("/", 1)[-1], used), me)
            card.visible_shadow = False
            card.matrix_world = world_m
            coll.objects.link(card)
        text = (it.get("text") or "").strip()
        if not text:
            continue
        ob = make_text("Text " + text[:24], text, sw, sh, it.get("wrapped", False), it.get("color", (0.15, 0.14, 0.12)), font, coll, used,
                       scaled=it.get("scaled", True), max_size=it.get("textSize", 14) / px_h * face_h)
        ob.matrix_world = world_m
        ob["rbx_path"] = part["p"]
        made += 1
    return made


def flatten_items(items, parent_rect):
    """(rect in pixels, item) for every GUI item, with its Size and Position resolved against its parent."""
    out = []
    px, py, pw, ph = parent_rect
    for it in items:
        sx, ox, sy, oy = it["size"]
        qx, qox, qy, qoy = it["pos"]
        w, h = sx * pw + ox, sy * ph + oy
        ax, ay = it.get("anchor", (0, 0))
        x = px + qx * pw + qox - ax * w
        y = py + qy * ph + qoy - ay * h
        out.append(((x, y, w, h), it))
        out.extend(flatten_items(it.get("items", []), (x, y, w, h)))
    return out


# ------------------------------------------------------------------------------------------------ icons
def place_billboard(bb, coll, font, cam, used):
    """A card that always faces the camera, like a BillboardGui; its size in studs is the gui's Size scale."""
    host = to_blender(rb(bb["at"]))
    off = Vector(bb.get("offsetWorld", (0, 0, 0)))
    centre = host.to_translation() + C.to_3x3() @ off
    w, h = bb["size"][0], bb["size"][2]
    if w <= 0 or h <= 0:
        return 0
    pivot = bpy.data.objects.new(unique_name("Icon " + bb["path"].split("/")[-3] if bb["path"].count("/") >= 2 else "Icon", used), None)
    pivot.empty_display_size = 0.5
    pivot.location = centre
    pivot["rbx_path"] = bb["path"]
    pivot["rbx_max_distance"] = bb.get("maxDistance", -1)
    pivot["rbx_adornee"] = tuple(host.to_translation())  # the part it hangs on: Studio culls by this point's depth
    coll.objects.link(pivot)
    face = pivot.constraints.new("COPY_ROTATION")  # a BillboardGui faces the camera's plane, upright on screen
    face.target = cam
    made = 0
    for rect, it in flatten_items(bb.get("items", []), (0.0, 0.0, w, h)):
        x0, y0, rw, rh = rect
        cx, cy = x0 + rw / 2 - w / 2, h / 2 - (y0 + rh / 2)
        if it.get("bgT", 1) < 0.99 and it["class"] == "Frame":
            corner = it.get("corner")
            radius = (min(rw, rh) * corner[0] + corner[1] / 100.0) if corner else 0.0
            rim = P["icon_rim"]
            for kind, w_, h_, r_, z_, rgb in (("rim", rw + 2 * rim, rh + 2 * rim, radius + rim, -0.01, (1, 1, 1)), ("card", rw, rh, radius, 0.0, it["bg"])):
                card = bpy.data.objects.new(unique_name(f"Icon{kind}", used), rounded_card(w_, h_, r_))
                card.data.materials.append(flat_material("icon_" + kind, rgb, alpha=1 - it["bgT"]))
                card.visible_shadow = False
                card["icon_part"], card["card_w"], card["card_h"], card["rim0"] = kind, rw, rh, rim
                card.parent = pivot
                card.location = (cx, cy, z_)
                coll.objects.link(card)
            made += 1
        text = (it.get("text") or "").strip()
        if text:
            ob = make_text("IconText " + text[:16], text, rw, rh, it.get("wrapped", False), it.get("color", (1, 1, 1)), font, coll, used)
            ob.parent = pivot
            ob.location = (cx, cy, 0.02)
    return 1


def rounded_card(w, h, radius, segments=10):
    """A flat card w x h in its XY plane with rounded corners (UICorner), as one outline polygon."""
    r = max(0.0, min(radius, min(w, h) / 2))
    pts = []
    if r < 0.01:
        pts = [(-w / 2, -h / 2), (w / 2, -h / 2), (w / 2, h / 2), (-w / 2, h / 2)]
    else:
        corners = ((w / 2 - r, -h / 2 + r, -90.0), (w / 2 - r, h / 2 - r, 0.0), (-w / 2 + r, h / 2 - r, 90.0), (-w / 2 + r, -h / 2 + r, 180.0))
        for cx, cy, a0 in corners:
            for k in range(segments + 1):
                a = math.radians(a0 + 90.0 * k / segments)
                pt = (cx + math.cos(a) * r, cy + math.sin(a) * r)
                if not pts or (abs(pt[0] - pts[-1][0]) > 1e-5 or abs(pt[1] - pts[-1][1]) > 1e-5):
                    pts.append(pt)
        if abs(pts[0][0] - pts[-1][0]) < 1e-5 and abs(pts[0][1] - pts[-1][1]) < 1e-5:
            pts.pop()
    me = bpy.data.meshes.new("card")
    me.from_pydata([(x, y, 0.0) for x, y in pts], [], [tuple(range(len(pts)))])
    me.update()
    return me


# ------------------------------------------------------------------------------------------------ light
def setup_lighting(scene, world):
    pre = (world.get("presets") or {}).get("Surface") or world.get("lightingSaved") or {}
    sun_dir = Vector(pre.get("sunDirection", (0.3, 0.8, 0.5)))
    s_b = (C.to_3x3() @ sun_dir).normalized()
    sun = bpy.data.lights.new("Sun", "SUN")
    sun.energy = 1.6 * pre.get("brightness", 2.0)
    sun.angle = math.radians(P["sun_angle"])
    ob = bpy.data.objects.new("Sun", sun)
    ob.rotation_euler = s_b.to_track_quat("Z", "Y").to_euler()
    scene.collection.objects.link(ob)
    w = bpy.data.worlds.new("Roblox sky")
    w.use_nodes = True
    nt = w.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputWorld")
    sky = nt.nodes.new("ShaderNodeBackground")
    # what the camera sees: a sky light at the horizon, deeper overhead (Roblox's default sky, roughly)
    coord = nt.nodes.new("ShaderNodeTexCoord")
    sep = nt.nodes.new("ShaderNodeSeparateXYZ")
    nt.links.new(socket(coord, "Generated", out=True), socket(sep, "Vector"))
    grad = nt.nodes.new("ShaderNodeMix")
    grad.data_type = "RGBA"
    grad.clamp_factor = True
    nt.links.new(socket(sep, "Z", out=True), socket(grad, "Factor", "VALUE"))
    socket(grad, "A", "RGBA").default_value = (*lin((0.78, 0.88, 0.98)), 1.0)
    socket(grad, "B", "RGBA").default_value = (*lin((0.33, 0.60, 0.92)), 1.0)
    nt.links.new(socket(grad, "Result", "RGBA", out=True), socket(sky, "Color"))
    amb = nt.nodes.new("ShaderNodeBackground")
    socket(amb, "Color").default_value = (*lin(pre.get("outdoorAmbient", (0.6, 0.6, 0.65))), 1.0)
    socket(amb, "Strength").default_value = 1.0
    path = nt.nodes.new("ShaderNodeLightPath")
    mix = nt.nodes.new("ShaderNodeMixShader")
    nt.links.new(socket(path, "Is Camera Ray", out=True), mix.inputs[0])
    nt.links.new(socket(amb, "Background", out=True), mix.inputs[1])
    nt.links.new(socket(sky, "Background", out=True), mix.inputs[2])
    nt.links.new(mix.outputs[0], socket(out, "Surface"))
    scene.world = w


def put_camera(cam, world, camera_rel, look_rel):
    """A camera from shots.json values (studs relative to ORIGIN = 0, 0, 0)."""
    p = C.to_3x3() @ Vector(camera_rel)
    q = C.to_3x3() @ Vector(look_rel)
    cam.location = p
    cam.rotation_euler = (q - p).to_track_quat("-Z", "Y").to_euler()


# ------------------------------------------------------------------------------------------------ stands
def stand_sockets():
    """Named points of the kit's game models (stands.json, landmark.json), in model space (front -y, z up)."""
    out = {}
    for name in ("stands.json", "landmark.json"):
        path = os.path.join(STANDS, name)
        if not os.path.exists(path):
            continue
        with open(path, encoding="utf-8") as f:
            data = json.load(f)
        entries = data.get("stands", {}) if "stands" in data else {data.get("model", "RebirthLandmark"): data}
        for key, m in entries.items():
            model = m.get("model") if isinstance(m.get("model"), str) else None
            out[model or (key + "Stand")] = m.get("sockets", {})
    return out


SIGN_FACE = Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))  # text faces -y (the front)
SIGN_BACK = Matrix(((-1, 0, 0, 0), (0, 0, 1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))  # text faces +y (the pit side)


def place_stands(scene, models, parts, stand_models, kit_coll, root, used, font, world):
    """Import each game GLB once into a source collection, then place a collection instance in each slot, with the
    station's short word on its board and word plate and its lanterns lit (sockets from the kit's manifests)."""
    sources = {}
    sockets_by_model = stand_sockets()
    sign_colour = {}  # stall model id -> the text colour of the generated sign it replaces (the hub's signText)
    for p in parts:
        if p.get("mi") in stand_models and p["p"].endswith("/Sign") and p.get("sg"):
            items = p["sg"][0].get("items", [])
            if items and items[0].get("text"):
                sign_colour[p["mi"]] = items[0].get("color", (0.16, 0.14, 0.12))
    # the kit's boards carry the station's short word, the generated icon's ("SELL", "UPGRADE": Config.Stations[i].icon),
    # not the long label: kit/IMPORT.md "Signs", studio/StandTestArea.luau generatedSign
    icon_words = {}
    for bb in world.get("billboards", []):
        if bb["path"].endswith("/Sign/Icon"):
            for _, it in flatten_items(bb.get("items", []), (0.0, 0.0, 1.0, 1.0)):
                if it.get("class") == "TextLabel" and (it.get("text") or "").strip():
                    icon_words[bb["path"][:-len("/Sign/Icon")]] = it["text"].strip()
                    break
    stand_coll = new_collection("Stands (brick kit)", root)
    glb_check = {}
    check_path = os.path.join(STANDS, "glb_check.json")
    if os.path.exists(check_path):
        with open(check_path, encoding="utf-8") as f:
            glb_check = json.load(f)
    for model_name in sorted(set(STAND_SLOTS.values())):
        path = os.path.join(STANDS, model_name + ".glb")
        if not os.path.exists(path):
            log(f"stand missing: {path}")
            continue
        src = new_collection(model_name, kit_coll)
        lc = find_layer_collection(bpy.context.view_layer.layer_collection, src.name)
        bpy.context.view_layer.active_layer_collection = lc
        before = set(bpy.data.objects)
        bpy.ops.import_scene.gltf(filepath=path)
        new = [o for o in bpy.data.objects if o not in before]
        for o in new:
            for c in list(o.users_collection):
                if c != src:
                    c.objects.unlink(o)
            if src not in o.users_collection:
                src.objects.link(o)
        marks = {o.name.split("_")[-1]: o for o in new if o.name.endswith("_MarkO") or o.name.endswith("_MarkF")}
        mo, mf = marks.get("MarkO"), marks.get("MarkF")
        front = None
        if mo and mf:
            bpy.context.view_layer.update()

            def centre(o):  # a mark's place is its little cube, wherever the object's origin is
                if o.type == "MESH" and len(o.data.vertices):
                    return sum((o.matrix_world @ v.co for v in o.data.vertices), Vector()) / len(o.data.vertices)
                return o.matrix_world.translation.copy()

            front = centre(mf) - centre(mo)
            log(f"{model_name} marks: MarkO {tuple(round(v, 3) for v in centre(mo))}, MarkF {tuple(round(v, 3) for v in centre(mf))}")
            for o in (mo, mf):
                o.hide_render = True
                o.hide_set(True)
        # the inside-out outline draws only with backface culling; it and the Neon glow meshes cast no shadow
        # (StandSetup turns CastShadow off for both kinds)
        for o in new:
            if o.type == "MESH":
                for slot in o.material_slots:
                    if slot.material and o.name.endswith("_Outline"):
                        slot.material.use_backface_culling = True
                        if hasattr(slot.material, "use_backface_culling_shadow"):
                            slot.material.use_backface_culling_shadow = True
                if (o.name.endswith("_Outline") or "_Glow" in o.name) and hasattr(o, "visible_shadow"):
                    o.visible_shadow = False
        sources[model_name] = (src, front, (glb_check.get(model_name) or {}).get("lift", 0.0))
        log(f"stand {model_name}: {len(new)} objects, front {tuple(round(v, 3) for v in front) if front else None}, lift {sources[model_name][2]}")

    platforms = {p["mi"]: p for p in parts if p.get("mi") in stand_models and p["p"].endswith("/Platform")}
    for mid, sid in sorted(stand_models.items(), key=lambda kv: kv[1]):
        model_name = STAND_SLOTS[sid]
        if model_name not in sources:
            continue
        src, front, lift = sources[model_name]
        path = models[mid]["path"]
        platform = platforms.get(mid)
        if not platform:
            log(f"no Platform in {path}; stand skipped")
            continue
        # spot.cframe: the platform's frame, its centre half a stud up (Surface.stallPlatform = 1)
        spot = rb(platform["f"]) @ Matrix.Translation((0, -platform["s"][1] / 2, 0))
        slot_b = to_blender(spot)  # local +y = the slot's front (the ring path), +z = up
        turn = Matrix.Rotation(math.pi, 4, "Z")  # the model's front is -y
        if front is not None and front.length > 1e-6:
            f = front.normalized()
            # turn so the model's own front lands on local +y (whatever the importer did to its axes)
            yaw = math.atan2(f.x, -f.y)
            turn = Matrix.Rotation(math.pi - yaw, 4, "Z") if abs(yaw) > 1e-4 else turn
        inst = bpy.data.objects.new(unique_name(f"Stand {sid} ({model_name})", used), None)
        inst.instance_type = "COLLECTION"
        inst.instance_collection = src
        inst.matrix_world = slot_b @ turn @ Matrix.Translation((0, 0, lift))
        inst["rbx_slot"] = path
        inst["kit_model"] = model_name
        inst["lift"] = lift
        stand_coll.objects.link(inst)
        sockets = sockets_by_model.get(model_name, {})
        word = icon_words.get(path)
        if word:
            pad = 1 - 2 * P["sign_pad"]
            # the sign board's two faces, and (kit after 2026-12-01) the word plate on the back panel's pit face
            for sock, size_sock, rot, normal in (("SignFace", "SignSize", SIGN_FACE, -1.0), ("SignBack", "SignSize", SIGN_BACK, 1.0),
                                                 ("PanelWord", "PanelWordSize", SIGN_BACK, 1.0)):
                if sock not in sockets or size_sock not in sockets:
                    continue
                board_w, board_h = sockets[size_sock][0], sockets[size_sock][2]
                x, y, z = sockets[sock]
                ob = make_text(f"StandSign {sid}", word, board_w * pad, board_h * pad, True, sign_colour.get(mid, (0.16, 0.14, 0.12)),
                               font, stand_coll, used, caps_fit=True)
                bpy.context.view_layer.update()
                ys = [v[1] for v in ob.bound_box]
                mid_y = (min(ys) + max(ys)) / 2  # centre the capitals on the board (Blender centres a line lower)
                ob.parent = inst
                ob.matrix_parent_inverse = Matrix.Identity(4)
                ob.matrix_basis = Matrix.Translation((x, y + normal * P["text_lift"], z)) @ rot @ Matrix.Translation((0, -mid_y, 0))
                ob["rbx_slot"] = path
        else:
            log(f"no icon word for {path}: its stand has no sign text")
        for sock, (x, y, z) in sockets.items():
            if not sock.startswith("Light_"):
                continue
            kind = sock.split("_")[1]
            if kind not in STAND_LIGHTS:
                continue
            brightness, rng, hexcol = STAND_LIGHTS[kind]
            rgb = tuple(int(hexcol[i:i + 2], 16) / 255 for i in (0, 2, 4))
            data = bpy.data.lights.new(unique_name(f"StandLight {sid} {kind}", used), "POINT")
            data.color = lin(rgb)
            data.energy = brightness * rng * P["light_energy_per_stud"]
            data.use_shadow = False
            data.shadow_soft_size = 1.0
            if hasattr(data, "use_custom_distance"):
                data.use_custom_distance = True
                data.cutoff_distance = rng
            lo = bpy.data.objects.new(data.name, data)
            lo.parent = inst
            lo.matrix_parent_inverse = Matrix.Identity(4)
            lo.location = (x, y, z)
            stand_coll.objects.link(lo)
        log(f"placed {model_name} in {path} at {tuple(round(v, 2) for v in inst.matrix_world.translation)}")


def summary(parts, models, stand_models):
    shapes, mats, faces = {}, {}, {}
    for p in parts:
        shapes[p["sh"]] = shapes.get(p["sh"], 0) + 1
        mats[p["m"]] = mats.get(p["m"], 0) + 1
        for t in p.get("tex", []):
            k = f"{p['sh']}:{t['face']}"
            faces[k] = faces.get(k, 0) + 1
    log("shapes", shapes)
    log("materials", mats)
    log("textured faces", faces)
    log("stand slots", stand_models)
    log("objects in file", len(bpy.data.objects), "meshes", len(bpy.data.meshes), "materials", len(bpy.data.materials))


if __name__ == "__main__":
    main()
