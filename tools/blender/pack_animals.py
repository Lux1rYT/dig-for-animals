"""Dig for Animals: packs the built animals into GLB files for Roblox Studio's 3D Importer.

    blender -b --factory-startup --python pack_animals.py -- <out_root> <import_dir> [base_name] [spacing]

Writes <import_dir>/AllAnimals.glb (all 29 as separate named meshes, laid out in rows by layer) and one GLB per
layer as a fallback. Each mesh is named by its animal id, which is how the game finds its model.
"""
import bpy, sys, os, json

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE]
import critter_specs

argv = sys.argv[sys.argv.index("--") + 1:]
OUT, DEST = os.path.abspath(argv[0]), os.path.abspath(argv[1])
BASE = argv[2] if len(argv) > 2 else "AllAnimals"
SPACING = float(argv[3]) if len(argv) > 3 else 6.0
os.makedirs(DEST, exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.scene.name = BASE  # the importer names the model after the scene

placed = {}
missing = []
for row, (layer, fns) in enumerate(critter_specs.LAYERS):
    for col, fn in enumerate(fns):
        name = fn()["name"]
        path = os.path.join(OUT, name, name + ".glb")
        if not os.path.exists(path):
            missing.append(name)
            continue
        before = set(bpy.data.objects)
        bpy.ops.import_scene.gltf(filepath=path)
        new = [o for o in bpy.data.objects if o not in before]
        meshes = [o for o in new if o.type == "MESH"]
        assert len(meshes) == 1, (name, [o.name for o in new])
        ob = meshes[0]
        for o in new:
            if o is not ob:
                bpy.data.objects.remove(o, do_unlink=True)
        ob.name = name
        ob.data.name = name
        ob.location = (col * SPACING, row * SPACING, 0.0)
        placed.setdefault(layer, []).append(ob)


def export(objs, path):
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_apply=True,
                              export_yup=True, export_normals=True, export_draco_mesh_compression_enable=False)
    return os.path.getsize(path)


sizes = {}
everything = [o for objs in placed.values() for o in objs]
sizes[BASE + ".glb"] = export(everything, os.path.join(DEST, BASE + ".glb"))
for i, (layer, _) in enumerate(critter_specs.LAYERS):
    if layer in placed:
        fname = f"{i + 1}_{layer}.glb"
        sizes[fname] = export(placed[layer], os.path.join(DEST, fname))
print("PACK", json.dumps({"animals": len(everything), "missing": missing, "bytes": sizes}))
