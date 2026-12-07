"""The neighbour test at true scale (Blender): the well beside the hub kit's Lamp, Barrel and Signpost, every prop at
its real size on one ground, seen from the game's plot camera pitch (25 degrees down, yaw -30 as far_80/far_25).
Orthographic, so no prop looks bigger for standing nearer the camera; the props stand in a row across the view,
2.5 studs apart on screen, framed so all four fit.

  blender -b --factory-startup --python lineup_true_scale.py -- <ABSOLUTE out dir>

Geometry comes from the exported GLBs: the kit props from art/world/props_stud/out/PropKit.glb (imported read-only,
nothing is saved), the well from <out>/LabWell.glb. Colours from the two manifests (part name -> colour, kind),
the stud overlay drawn as build.py draws it.
Writes <out>/review/lineup_true_scale.png (colour), <out>/review/lineup_true_scale_sil.png (black on white) and
<out>/review/lineup_true_scale.json (where each prop stands in the picture, for sheet.py's labels).
"""
import sys
sys.dont_write_bytecode = True
import json
import math
import os

import bpy
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
KIT = os.path.abspath(os.path.join(HERE, '..', '..', 'world', 'props_stud'))
PROPKIT = os.path.join(KIT, 'out', 'PropKit.glb')
STUD_PNG = os.path.join(KIT, 'StudOverlay.png')
OUT = sys.argv[sys.argv.index('--') + 1]
assert os.path.isabs(OUT)
os.makedirs(os.path.join(OUT, 'review'), exist_ok=True)
ORDER = ['Well', 'Lamp', 'Barrel', 'Signpost']
YAW, PITCH, GAP = -30.0, 25.0, 2.5

bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
for e in ('BLENDER_EEVEE', 'BLENDER_EEVEE_NEXT'):
    try:
        sc.render.engine = e
        break
    except TypeError:
        continue
sc.view_settings.view_transform = 'Standard'
sc.view_settings.look = 'None'
try:
    sc.eevee.taa_render_samples = 32
except AttributeError:
    pass

# part colours: the kit's manifest and the well's own
PART = {}
for man in (os.path.join(KIT, 'out', 'manifest.json'), os.path.join(OUT, 'manifest.json')):
    for prop, info in json.load(open(man))['props'].items():
        for p in info['parts']:
            PART[p['name']] = (p['color'], p['kind'])


def srgb_to_linear(c):
    c = c / 255.0
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


_mats = {}


def colour_material(rgb, kind):
    key = (tuple(rgb), kind)
    if key in _mats:
        return _mats[key]
    lin = tuple(srgb_to_linear(v) for v in rgb) + (1.0,)
    m = bpy.data.materials.new('C_%d_%d_%d_%s' % (rgb[0], rgb[1], rgb[2], kind))
    m.use_nodes = True
    nt = m.node_tree
    b = nt.nodes['Principled BSDF']
    b.inputs['Roughness'].default_value = 0.25 if kind == 'water' else 0.6
    if 'Specular IOR Level' in b.inputs:
        b.inputs['Specular IOR Level'].default_value = 0.25
    if kind == 'neon':
        b.inputs['Base Color'].default_value = lin
        b.inputs['Emission Color'].default_value = lin
        b.inputs['Emission Strength'].default_value = 2.2
    else:
        tex = nt.nodes.new('ShaderNodeTexImage')
        tex.image = bpy.data.images.load(STUD_PNG, check_existing=True)
        mix = nt.nodes.new('ShaderNodeMix'); mix.data_type = 'RGBA'; mix.blend_type = 'MIX'
        mix.inputs['A'].default_value = lin
        nt.links.new(tex.outputs['Alpha'], mix.inputs['Factor'])
        nt.links.new(tex.outputs['Color'], mix.inputs['B'])
        nt.links.new(mix.outputs['Result'], b.inputs['Base Color'])
    _mats[key] = m
    return m


BLACK = bpy.data.materials.new('Black')        # a plain black emission: no light, no reflection of the white sky
BLACK.use_nodes = True
_nt = BLACK.node_tree
_nt.nodes.remove(_nt.nodes['Principled BSDF'])
_em = _nt.nodes.new('ShaderNodeEmission')
_em.inputs['Color'].default_value = (0, 0, 0, 1)
_nt.links.new(_em.outputs['Emission'], _nt.nodes['Material Output'].inputs['Surface'])


def base(name):
    return name.split('.')[0]


# import: kit first (read-only), keep Lamp, Barrel, Signpost; then the well
bpy.ops.import_scene.gltf(filepath=PROPKIT)
keep = {'Lamp', 'Barrel', 'Signpost'}
for ob in list(sc.objects):
    root = ob
    while root.parent:
        root = root.parent
    if base(root.name) not in keep:
        bpy.data.objects.remove(ob, do_unlink=True)
bpy.ops.import_scene.gltf(filepath=os.path.join(OUT, 'LabWell.glb'))
roots = {}
for ob in sc.objects:
    if ob.parent is None and base(ob.name) in ORDER:
        roots[base(ob.name)] = ob
assert set(roots) == set(ORDER), roots.keys()

yaw, pitch = math.radians(YAW), math.radians(PITCH)
d = Vector((math.sin(yaw) * math.cos(pitch), -math.cos(yaw) * math.cos(pitch), math.sin(pitch)))   # towards the camera
right = Vector((math.cos(yaw), math.sin(yaw), 0.0))
up = d.cross(right)


def meshes(root):
    return [c for c in root.children_recursive if c.type == 'MESH']


def corners(root):
    """every vertex of the prop, relative to its origin (the root), in world axes"""
    bpy.context.view_layer.update()
    o = root.matrix_world.translation.copy()
    pts = []
    for ob in meshes(root):
        mw = ob.matrix_world
        pts.extend([mw @ v.co - o for v in ob.data.vertices])
    return pts


info = {}
s = 0.0
prev_hi = None
for name in ORDER:
    root = roots[name]
    pts = corners(root)
    lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    umin, umax = min(p.dot(right) for p in pts), max(p.dot(right) for p in pts)
    if prev_hi is not None:
        s += prev_hi - umin + GAP
    prev_hi = umax
    root.location = right * s
    info[name] = dict(size=[round(v, 3) for v in (hi - lo)], ground=round(lo.z, 3), origin=list(root.location))
    for ob in meshes(root):
        key = base(ob.name)
        rgb, kind = PART[key]
        ob.data.materials.clear()
        ob.data.materials.append(colour_material(rgb, kind))
    print('PLACED', name, 'size', info[name]['size'], 'lowest z', info[name]['ground'])

# frame all four
bpy.context.view_layer.update()
allp = []
for name in ORDER:
    o = roots[name].matrix_world.translation
    allp.extend([o + p for p in corners(roots[name])])
us = [p.dot(right) for p in allp]
vs = [p.dot(up) for p in allp]
u0, u1, v0, v1 = min(us), max(us), min(vs), max(vs)
W, H = (u1 - u0) * 1.08, (v1 - v0) * 1.16
RES_X = 1800
RES_Y = int(round(RES_X * H / W / 2)) * 2
cam = bpy.data.objects.new('Cam', bpy.data.cameras.new('Cam'))
cam.data.type = 'ORTHO'
cam.data.ortho_scale = W
cam.data.clip_end = 3000
sc.collection.objects.link(cam)
sc.camera = cam
centre = right * ((u0 + u1) / 2) + up * ((v0 + v1) / 2)
cam.location = centre + d * 300
cam.rotation_euler = (-d).to_track_quat('-Z', 'Y').to_euler()
sc.render.resolution_x, sc.render.resolution_y = RES_X, RES_Y
sc.render.resolution_percentage = 100

# where each prop stands in the picture (for the sheet's labels): x of its middle, y of its top, in pixels
px_per_stud = RES_X / W
for name in ORDER:
    o = roots[name].matrix_world.translation
    pts = [o + p for p in corners(roots[name])]
    pu = [p.dot(right) for p in pts]
    pv = [p.dot(up) for p in pts]
    info[name]['px_x'] = int(round(((min(pu) + max(pu)) / 2 - (centre.dot(right) - W / 2)) * px_per_stud))
    info[name]['px_top'] = int(round((centre.dot(up) + RES_Y / px_per_stud / 2 - max(pv)) * px_per_stud))
    info[name]['px_bottom'] = int(round((centre.dot(up) + RES_Y / px_per_stud / 2 - min(pv)) * px_per_stud))

world = bpy.data.worlds.new('Sky'); sc.world = world; world.use_nodes = True
bg = world.node_tree.nodes['Background']
bg.inputs['Color'].default_value = (0.60, 0.75, 0.92, 1)
bg.inputs['Strength'].default_value = 0.6
sun = bpy.data.objects.new('Sun', bpy.data.lights.new('Sun', 'SUN'))
sun.data.energy = 2.2
sun.data.angle = math.radians(3)
sun.rotation_euler = (math.radians(40), math.radians(10), math.radians(-30))
sc.collection.objects.link(sun)
ground = bpy.data.objects.new('Ground', bpy.data.meshes.new('Ground'))
g = 400
ground.data.from_pydata([(-g, -g, 0), (g, -g, 0), (g, g, 0), (-g, g, 0)], [], [(0, 1, 2, 3)])
gm = bpy.data.materials.new('Grass'); gm.use_nodes = True
gm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = tuple(srgb_to_linear(v) for v in (118, 200, 88)) + (1,)
gm.node_tree.nodes['Principled BSDF'].inputs['Roughness'].default_value = 0.9
ground.data.materials.append(gm)
sc.collection.objects.link(ground)


def render(name):
    sc.render.filepath = os.path.join(OUT, 'review', name + '.png')
    bpy.ops.render.render(write_still=True)


render('lineup_true_scale')

# black silhouettes on white: same camera, no ground, no light
ground.hide_render = True
sun.hide_render = True
bg.inputs['Color'].default_value = (1, 1, 1, 1)
bg.inputs['Strength'].default_value = 1.0
for name in ORDER:
    for ob in meshes(roots[name]):
        ob.data.materials.clear()
        ob.data.materials.append(BLACK)
render('lineup_true_scale_sil')
json.dump(dict(yaw=YAW, pitch=PITCH, ortho_scale_studs=round(W, 3), px_per_stud=round(px_per_stud, 3),
               size=[RES_X, RES_Y], props=info), open(os.path.join(OUT, 'review', 'lineup_true_scale.json'), 'w'), indent=1)
print('LINEUP_OK', RES_X, RES_Y, 'px per stud %.2f' % px_per_stud)
