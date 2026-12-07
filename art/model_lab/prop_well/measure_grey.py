"""Grey-value proof, step 1 (Blender): an ID mask of the kit build's own 3/4 hero view, so grey_stats.py can read
review/hero_grey.png part by part. Same camera as props_stud/build.py (lens 50, 640 px, yaw -35, 24 degrees down,
frame_dist of the prop's box); flat Workbench colours, no anti-aliasing, no dither.

  blender -b --factory-startup --python measure_grey.py -- <ABSOLUTE out dir>

Writes <out>/review/hero_mask.png and <out>/review/hero_mask.json (id colour -> part group and face direction).
Groups: ring (stone, stoneDark), water, posts, roof, bucket (body and rim), rope (the column above the bucket).
"""
import sys
sys.dont_write_bytecode = True
import json
import math
import os

HERE = os.path.dirname(os.path.abspath(__file__))
KIT = os.path.abspath(os.path.join(HERE, '..', '..', 'world', 'props_stud'))
for p in (HERE, KIT):
    sys.path.insert(0, p)
import numpy as np
import bpy
from mathutils import Vector
from voxkit import Grid
import lab_props as L

OUT = sys.argv[sys.argv.index('--') + 1]
assert os.path.isabs(OUT)
os.makedirs(os.path.join(OUT, 'review'), exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
sc.render.engine = 'BLENDER_WORKBENCH'
sc.display.shading.light = 'FLAT'
sc.display.shading.color_type = 'MATERIAL'
for attr in ('show_object_outline', 'show_specular_highlight', 'show_cavity', 'show_shadows', 'show_xray'):
    if hasattr(sc.display.shading, attr):
        setattr(sc.display.shading, attr, False)
sc.display.render_aa = 'OFF'
sc.render.dither_intensity = 0.0
sc.view_settings.view_transform = 'Standard'
sc.view_settings.look = 'None'
w = bpy.data.worlds.new('Black'); w.color = (0, 0, 0); sc.world = w
sc.render.film_transparent = False
sc.render.resolution_x = sc.render.resolution_y = 640
sc.render.resolution_percentage = 100

GROUPS = ['ring', 'water', 'posts', 'roof', 'bucket', 'rope']
FACES = ['top', 'front', 'left', 'other']
LEVELS = (0.0, 0.2, 1.0)          # linear; Standard view gives sRGB bytes 0, 124, 255


def id_colour(i):
    return (LEVELS[i // 9 % 3], LEVELS[i // 3 % 3], LEVELS[i % 3])


def group_of(key, c):
    if key in ('stone', 'stoneDark'):
        return 'ring'
    if key == 'water':
        return 'water'
    if key == 'roofRed':
        return 'roof'
    if abs(c[0]) > 2:
        return 'posts'
    return 'rope' if c[2] > 5.5 + 1e-6 else 'bucket'


def face_of(n):
    if n[2] > 0.5:
        return 'top'
    if n[1] < -0.5:
        return 'front'
    if n[0] < -0.5:
        return 'left'
    return 'other'


fn, (bx, by, bz), setup = L.PROPS['Well']
g = Grid(bx, by, bz)
fn(g)
quads, _ = g.quads()
mats, legend = {}, {}
verts, faces, mi = [], [], []
for key, qs in quads.items():
    for corners, normal, uv, st in qs:
        c = corners.mean(0)
        grp, fc = group_of(key, c), face_of(normal)
        i = GROUPS.index(grp) * len(FACES) + FACES.index(fc) + 1
        if i not in mats:
            m = bpy.data.materials.new('ID%d' % i)
            m.diffuse_color = id_colour(i) + (1.0,)
            mats[i] = len(mats)
            rgb = [int(round(255 * (v if v in (0.0, 1.0) else 0.4845))) for v in id_colour(i)]
            legend[i] = dict(group=grp, face=fc, rgb=rgb)
        b = len(verts)
        verts.extend(corners.tolist())
        faces.append((b, b + 1, b + 2, b + 3))
        mi.append(mats[i])
me = bpy.data.meshes.new('WellID')
me.from_pydata(verts, [], faces)
me.update()
order = sorted(mats, key=lambda i: mats[i])
for i in order:
    me.materials.append(bpy.data.materials['ID%d' % i])
me.polygons.foreach_set('material_index', mi)
ob = bpy.data.objects.new('WellID', me)
sc.collection.objects.link(ob)

# the hero camera of props_stud/build.py
cam = bpy.data.objects.new('Cam', bpy.data.cameras.new('Cam'))
cam.data.lens = 50
cam.data.clip_end = 3000
sc.collection.objects.link(cam)
sc.camera = cam
lo, hi = g.bounds()
lo, hi = lo.tolist(), hi.tolist()
r = (Vector(hi) - Vector(lo)).length / 2
dist = r / math.sin(math.radians(39.6) / 2) * 0.98
t = Vector(((lo[0] + hi[0]) / 2, (lo[1] + hi[1]) / 2, (lo[2] + hi[2]) / 2))
yaw, pitch = math.radians(-35), math.radians(24)
d = Vector((math.sin(yaw) * math.cos(pitch), -math.cos(yaw) * math.cos(pitch), math.sin(pitch)))
cam.location = t + d * dist
cam.rotation_euler = (t - cam.location).to_track_quat('-Z', 'Y').to_euler()
sc.render.filepath = os.path.join(OUT, 'review', 'hero_mask.png')
bpy.ops.render.render(write_still=True)
json.dump(legend, open(os.path.join(OUT, 'review', 'hero_mask.json'), 'w'), indent=1)
print('MASK_OK', len(legend), 'ids')
