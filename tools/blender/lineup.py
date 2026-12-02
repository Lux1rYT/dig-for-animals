"""Dig for Animals: a size-true line-up render of voxel animals (normal ones next to the showpieces).

    blender -b --factory-startup --python lineup.py -- <voxel_out_root> <image.png> Name:studs [Name:studs ...]
Each animal is scaled so its longest side is the given number of studs (the in-game size), then stood in a row.
"""
import bpy, sys, os
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, r"C:\Users\Bruh\.claude\plugins\cache\lihfolk\lihfolk\2.5.0\skills\roblox-blender-modeling\scripts"]
import lihfolk_bpy as lf
import lihfolk_creature as lcr

argv = sys.argv[sys.argv.index("--") + 1:]
root, image = os.path.abspath(argv[0]), os.path.abspath(argv[1])
bpy.ops.wm.read_factory_settings(use_empty=True)
lf.setup_scene()
x = 0.0
objs = []
for item in argv[2:]:
    name, _, studs = item.partition(":")
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=os.path.join(root, name, name + ".glb"))
    ob = [o for o in bpy.data.objects if o not in before and o.type == "MESH"][0]
    for mat in ob.data.materials:  # crisp voxel texels in the render
        for node in mat.node_tree.nodes:
            if node.type == "TEX_IMAGE":
                node.interpolation = "Closest"
    s = float(studs) / max(ob.dimensions)
    ob.scale = (s, s, s)
    bpy.context.view_layer.update()
    w = ob.dimensions.x
    ob.location = (x + w / 2, 0, 0)
    x += w + 1.2
    objs.append(ob)
bpy.context.view_layer.update()
sc = bpy.context.scene
sc.render.engine = "BLENDER_EEVEE"
sc.view_settings.view_transform = "Standard"
lo, hi = lcr._bounds_world(objs)
ctr = (lo + hi) / 2
bpy.ops.mesh.primitive_plane_add(size=400, location=(ctr.x, 0, 0))
ground = bpy.context.active_object
gm = bpy.data.materials.new("ground")
gm.use_nodes = True
gm.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.20, 0.23, 0.30, 1)
gm.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.9
ground.data.materials.append(gm)
lcr._world(sc, "#59627A", "#343A4A", 1.0)
lcr._light(sc, "SUN", ctr + Vector((-6, -10, 14)), ctr, 2.8, (1.0, 0.97, 0.92))
lcr._light(sc, "AREA", ctr + Vector((10, -8, 6)), ctr, 600, (1, 1, 1), 12.0)
span = hi.x - lo.x
cam = lcr._cam(sc, ctr + Vector((0, 0, -0.5)), (0.12, -1, 0.28), span * 1.62, lens=50)
lcr._render(sc, image, (1800, 760))
print("LINEUP", image)
