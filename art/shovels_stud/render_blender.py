"""Preview renderer for the stud shovels (headless Blender only; it starts from an empty scene).

  blender -b --factory-startup --python render_blender.py -- <shovels.json> <outdir> [--views q34,front] [ids...]

Writes <outdir>/<Id>_<view>.png with a transparent background, every shovel at the same scale. The colours are
stored as sRGB so a preview shows the palette colour Roblox shows (same fix as art/animals_stud/studlib_dfa.py).
The stud picture comes from the lihfolk-stud-voxel skill and is used for previews only.
"""
import json
import math
import os
import sys

import bmesh
import bpy
from mathutils import Vector

argv = sys.argv[sys.argv.index('--') + 1:]
SRC, OUT = os.path.abspath(argv[0]), os.path.abspath(argv[1])
rest = argv[2:]
VIEWS = ['q34', 'front', 'side', 'back']
if '--views' in rest:
    i = rest.index('--views')
    VIEWS = rest[i + 1].split(',')
    rest = rest[:i] + rest[i + 2:]
RES = (720, 900)
if '--res' in rest:
    i = rest.index('--res')
    RES = tuple(int(v) for v in rest[i + 1].split('x'))
    rest = rest[:i] + rest[i + 2:]
ONLY = set(rest)
STUD_PNG = os.environ.get('STUD_PNG') or os.path.join(os.path.expanduser('~'), '.claude', 'skills', 'lihfolk-stud-voxel', 'assets', 'roblox_square_studs.png')
ORTHO = 9.2                       # studs across the taller side of the picture
TARGET = Vector((0, 0, 3.75))
YAW = {'q34': -35, 'front': 0, 'side': -90, 'back': 180, 'q34b': 145}

data = json.load(open(SRC, encoding='utf8'))
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
for e in ('BLENDER_EEVEE', 'BLENDER_EEVEE_NEXT'):
    try:
        sc.render.engine = e
        break
    except TypeError:
        pass
sc.render.resolution_x, sc.render.resolution_y = RES
sc.render.film_transparent = True
sc.view_settings.view_transform = 'Standard'
try:
    sc.eevee.taa_render_samples = 16
except Exception:
    pass
w = bpy.data.worlds.new('W')
sc.world = w
w.use_nodes = True
w.node_tree.nodes['Background'].inputs['Color'].default_value = (1.0, 0.98, 0.95, 1)
w.node_tree.nodes['Background'].inputs['Strength'].default_value = 0.62
for nm, en, r in (('Sun', 1.05, (30, 15, -35)), ('Fill', 0.42, (60, 0, 150))):
    L = bpy.data.objects.new(nm, bpy.data.lights.new(nm, 'SUN'))
    sc.collection.objects.link(L)
    L.data.energy = en
    L.rotation_euler = [math.radians(a) for a in r]
cam = bpy.data.objects.new('Cam', bpy.data.cameras.new('Cam'))
sc.collection.objects.link(cam)
sc.camera = cam
cam.data.type = 'ORTHO'
cam.data.ortho_scale = ORTHO
cam.data.clip_end = 200


def material(name, stud):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nt = mat.node_tree
    P = nt.nodes['Principled BSDF']
    P.inputs['Roughness'].default_value = 0.55
    vc = nt.nodes.new('ShaderNodeVertexColor')
    vc.layer_name = 'Col'
    if stud:
        uv = nt.nodes.new('ShaderNodeUVMap')
        uv.uv_map = 'UVMap'
        s8 = nt.nodes.new('ShaderNodeVectorMath')
        s8.operation = 'SCALE'
        s8.inputs['Scale'].default_value = 1 / 8          # the picture holds 8 x 8 studs
        nt.links.new(uv.outputs['UV'], s8.inputs[0])
        tx = nt.nodes.new('ShaderNodeTexImage')
        tx.image = bpy.data.images.load(STUD_PNG)
        tx.image.colorspace_settings.name = 'Non-Color'
        nt.links.new(s8.outputs['Vector'], tx.inputs['Vector'])
        x2 = nt.nodes.new('ShaderNodeVectorMath')
        x2.operation = 'SCALE'
        x2.inputs['Scale'].default_value = 2.0             # 0.5 grey leaves the colour unchanged
        nt.links.new(tx.outputs['Color'], x2.inputs[0])
        mx = nt.nodes.new('ShaderNodeMix')
        mx.data_type = 'RGBA'
        mx.blend_type = 'MULTIPLY'
        mx.inputs['Factor'].default_value = 1
        nt.links.new(vc.outputs['Color'], mx.inputs[6])
        nt.links.new(x2.outputs['Vector'], mx.inputs[7])
        nt.links.new(mx.outputs[2], P.inputs['Base Color'])
    else:
        nt.links.new(vc.outputs['Color'], P.inputs['Base Color'])
    gl = nt.nodes.new('ShaderNodeVertexColor')
    gl.layer_name = 'Glow'
    m = nt.nodes.new('ShaderNodeMath')
    m.operation = 'MULTIPLY'
    m.inputs[1].default_value = 2.5
    nt.links.new(gl.outputs['Color'], m.inputs[0])
    nt.links.new(m.outputs[0], P.inputs['Emission Strength'])
    nt.links.new(vc.outputs['Color'], P.inputs['Emission Color'])
    return mat


MATS = [material('Plain', False), material('Stud', True)]


def srgb(h):
    return tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)) + (1.0,)


def build(S):
    bm = bmesh.new()
    col = bm.loops.layers.color.new('Col')
    glow = bm.loops.layers.color.new('Glow')
    uvl = bm.loops.layers.uv.new('UVMap')
    for p in S['parts']:
        c = srgb(p['color'])
        g = (1, 1, 1, 1) if p['mat'] == 'neon' else (0, 0, 0, 1)
        if p['mat'] == 'glass':                      # a preview hint only: glass reads a little lighter
            c = tuple(min(1.0, v * 0.85 + 0.15) for v in c[:3]) + (1.0,)
        for f in p['faces']:
            vs = [bm.verts.new(q) for q in f['pts']]
            face = bm.faces.new(vs)
            face.material_index = 1 if f['studs'] else 0
            for i, l in enumerate(face.loops):
                l[col] = c
                l[glow] = g
                l[uvl].uv = f['uv'][i] if f['uv'] else (0, 0)
    me = bpy.data.meshes.new(S['id'])
    bm.normal_update()
    bm.to_mesh(me)
    bm.free()
    for m in MATS:
        me.materials.append(m)
    ob = bpy.data.objects.new(S['id'], me)
    sc.collection.objects.link(ob)
    return ob


def shoot(path, yaw, pitch=10):
    d = Vector((math.sin(math.radians(yaw)) * math.cos(math.radians(pitch)),
                -math.cos(math.radians(yaw)) * math.cos(math.radians(pitch)), math.sin(math.radians(pitch))))
    cam.location = TARGET + d * 60
    cam.rotation_euler = (-d).to_track_quat('-Z', 'Y').to_euler()
    sc.render.filepath = path
    bpy.ops.render.render(write_still=True)


os.makedirs(OUT, exist_ok=True)
done = 0
for S in data:
    if ONLY and S['id'] not in ONLY:
        continue
    ob = build(S)
    for v in VIEWS:
        shoot(os.path.join(OUT, '%s_%s.png' % (S['id'], v)), YAW[v], 0 if v in ('front', 'side', 'back') else 10)
    bpy.data.objects.remove(ob, do_unlink=True)
    done += 1
print('SHOVEL_RENDER done', done, 'views', ','.join(VIEWS), 'out=' + OUT)
