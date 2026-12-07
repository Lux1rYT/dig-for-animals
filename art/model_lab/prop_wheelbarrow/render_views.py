"""Review renders of the exported lab prop (what Roblox gets): side view, game-camera views at 25 and 80 studs at the
pixel size a 720p phone shows, and black silhouettes at 64 px. Reads out/<KEY>.glb + out/manifest.json, writes
out/review/*.png.

  blender -b --factory-startup --python-exit-code 1 --python render_views.py -- <ABS out dir> <ABS StudOverlay.png>
"""
import json
import math
import os
import sys

import bpy
from mathutils import Vector

argv = sys.argv[sys.argv.index('--') + 1:]
OUT, STUD = argv[0], argv[1]
assert os.path.isabs(OUT) and os.path.isfile(STUD)
REV = os.path.join(OUT, 'review')
os.makedirs(REV, exist_ok=True)
man = json.load(open(os.path.join(OUT, 'manifest.json')))
colours = {p['name']: p['color'] for prop in man['props'].values() for p in prop['parts']}


def lin(c):
    c = c / 255.0
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=os.path.join(OUT, man['glb']))
sc = bpy.context.scene
meshes = [o for o in sc.objects if o.type == 'MESH']
assert sorted(o.name for o in meshes) == sorted(colours), (sorted(o.name for o in meshes), sorted(colours))
pts = [o.matrix_world @ Vector(c) for o in meshes for c in o.bound_box]
lo = Vector([min(p[i] for p in pts) for i in range(3)])
hi = Vector([max(p[i] for p in pts) for i in range(3)])
mid = (lo + hi) / 2
print('REVIEW bounds', [round(v, 3) for v in lo], [round(v, 3) for v in hi], 'size', [round(v, 3) for v in hi - lo])

img = bpy.data.images.load(STUD)


def colour_mat(name, rgb):
    m = bpy.data.materials.new('R_' + name)
    m.use_nodes = True
    nt = m.node_tree
    bsdf = nt.nodes['Principled BSDF']
    bsdf.inputs['Roughness'].default_value = 0.6
    if 'Specular IOR Level' in bsdf.inputs:
        bsdf.inputs['Specular IOR Level'].default_value = 0.25
    tex = nt.nodes.new('ShaderNodeTexImage'); tex.image = img
    mix = nt.nodes.new('ShaderNodeMix'); mix.data_type = 'RGBA'; mix.blend_type = 'MIX'
    mix.inputs['A'].default_value = tuple(lin(c) for c in rgb) + (1.0,)
    nt.links.new(tex.outputs['Alpha'], mix.inputs['Factor'])
    nt.links.new(tex.outputs['Color'], mix.inputs['B'])
    nt.links.new(mix.outputs['Result'], bsdf.inputs['Base Color'])
    return m


black = bpy.data.materials.new('Black')
black.use_nodes = True
nb = black.node_tree.nodes['Principled BSDF']
nb.inputs['Base Color'].default_value = (0, 0, 0, 1)
nb.inputs['Roughness'].default_value = 1
if 'Specular IOR Level' in nb.inputs:
    nb.inputs['Specular IOR Level'].default_value = 0
cmat = {o.name: colour_mat(o.name, colours[o.name]) for o in meshes}


def paint(silhouette):
    for o in meshes:
        o.data.materials.clear()
        o.data.materials.append(black if silhouette else cmat[o.name])


for e in ('BLENDER_EEVEE', 'BLENDER_EEVEE_NEXT'):
    try:
        sc.render.engine = e
        break
    except TypeError:
        continue
sc.view_settings.view_transform = 'Standard'
sc.view_settings.look = 'None'
try:
    sc.eevee.use_shadows = True
    sc.eevee.taa_render_samples = 32
except AttributeError:
    pass
w = bpy.data.worlds.new('Sky'); sc.world = w; w.use_nodes = True
bg = w.node_tree.nodes['Background']
sun = bpy.data.objects.new('Sun', bpy.data.lights.new('Sun', 'SUN'))
sun.data.energy = 2.2
sun.data.angle = math.radians(3)
sun.rotation_euler = (math.radians(40), math.radians(10), math.radians(-30))
sc.collection.objects.link(sun)


def plane(name, rgb, s=600):
    ob = bpy.data.objects.new(name, bpy.data.meshes.new(name))
    ob.data.from_pydata([(-s, -s, 0), (s, -s, 0), (s, s, 0), (-s, s, 0)], [], [(0, 1, 2, 3)])
    m = bpy.data.materials.new(name); m.use_nodes = True
    b = m.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = tuple(lin(c) for c in rgb) + (1,)
    b.inputs['Roughness'].default_value = 0.9
    ob.data.materials.append(m)
    sc.collection.objects.link(ob)
    return ob


grass = plane('Grass', (118, 200, 88))
dirt = plane('Dirt', (150, 104, 66))          # a guess at a dig site's ground, only to test the read on brown
# a player-sized block (2 x 1 x 5.5) beside the handles, for scale in the far views
blk = bpy.data.objects.new('Player', bpy.data.meshes.new('Player'))
bx, by = hi.x + 3, mid.y
blk.data.from_pydata([(bx - 1, by - 0.5, 0), (bx + 1, by - 0.5, 0), (bx + 1, by + 0.5, 0), (bx - 1, by + 0.5, 0),
                      (bx - 1, by - 0.5, 5.5), (bx + 1, by - 0.5, 5.5), (bx + 1, by + 0.5, 5.5), (bx - 1, by + 0.5, 5.5)], [],
                     [(0, 1, 2, 3), (4, 7, 6, 5), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)])
pm = bpy.data.materials.new('PlayerMat'); pm.use_nodes = True
pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (0.35, 0.35, 0.38, 1)
blk.data.materials.append(pm)
sc.collection.objects.link(blk)

cam = bpy.data.objects.new('Cam', bpy.data.cameras.new('Cam'))
cam.data.clip_end = 3000
sc.collection.objects.link(cam)
sc.camera = cam


def aim(target, yaw, pitch, dist):
    t = Vector(target)
    d = Vector((math.sin(math.radians(yaw)) * math.cos(math.radians(pitch)),
                -math.cos(math.radians(yaw)) * math.cos(math.radians(pitch)),
                math.sin(math.radians(pitch))))
    cam.location = t + d * dist
    cam.rotation_euler = (t - cam.location).to_track_quat('-Z', 'Y').to_euler()


def shot(name, px, silhouette=False, ground='grass', player=False):
    paint(silhouette)
    grass.hide_render = silhouette or ground != 'grass'
    dirt.hide_render = silhouette or ground != 'dirt'
    blk.hide_render = not player
    sun.hide_render = silhouette
    bg.inputs['Color'].default_value = (1, 1, 1, 1) if silhouette else (0.60, 0.75, 0.92, 1)
    bg.inputs['Strength'].default_value = 1.0 if silhouette else 0.6
    sc.render.resolution_x, sc.render.resolution_y = px
    sc.render.filepath = os.path.join(REV, name + '.png')
    bpy.ops.render.render(write_still=True)


size = hi - lo
# 1. side views in colour (ortho), 2. silhouettes at 64 px: side, front, 3/4, high 3/4, near top-down
cam.data.type = 'ORTHO'
cam.data.ortho_scale = size.y * 1.12
aim(mid, 90, 0, 200); shot('side_colour', (640, 400))
aim(mid, 180, 0, 200); cam.data.ortho_scale = size.y * 1.12; shot('back_colour', (640, 400))
VIEWS = (('side', 90, 0), ('front', 0, 0), ('q34', -35, 24), ('high34', 145, 50), ('top', 90, 80))
for nm, yaw, pitch in VIEWS:
    cam.data.ortho_scale = max(size) * 1.12
    aim(mid, yaw, pitch, 200)
    shot('sil64_' + nm, (64, 64), silhouette=True)
# 3. the game camera: perspective, pitched 25 degrees down, at 25 and 80 studs, at the pixel size a 720p screen with
#    a 70 degree vertical field of view gives (a crop of that frame: same perspective, narrow lens)
cam.data.type = 'PERSP'
cam.data.sensor_fit = 'VERTICAL'
PXPER = lambda d: 720 / (2 * d * math.tan(math.radians(35)))
for d, crop in ((80, 128), (25, 256)):
    span = crop / PXPER(d)                     # studs across the crop at the prop's distance
    cam.data.angle_y = 2 * math.atan(span / 2 / d)
    for nm, yaw in (('frontleft', -35), ('side', 90), ('backright', 145)):
        for gname in ('grass', 'dirt'):
            if gname == 'dirt' and nm != 'backright':
                continue
            aim((mid.x + 1.5, mid.y, mid.z), yaw, 25, d)
            shot(f'far{d}_{nm}_{gname}', (crop, crop), ground=gname, player=True)
print('REVIEW_OK', REV)
