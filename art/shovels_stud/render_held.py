"""A shovel in a character's hand, at true scale (headless Blender; previews only).

  blender -b --factory-startup --python render_held.py -- <shovels.json> <outdir> <Id> [<Id> ...]

The hold is the game's own, measured on a stock R15 rig in Studio on 2026-12-02 (ShovelController with
ArtConfig.Shovels.holdPitch 14 and holdShift 0.25): the shovel's grip point sits 3.80 studs above the ground, 1.47 to
the character's right and 1.81 in front, and the shovel leans 14 degrees, top forward. The character is 5.46 tall.
Writes <Id>_held_front.png (3/4 view) and <Id>_held_back.png (from behind and above, like the game's camera).
"""
import json
import math
import os
import sys

import bmesh
import bpy
from mathutils import Matrix, Vector

argv = sys.argv[sys.argv.index('--') + 1:]
SRC, OUT, IDS = os.path.abspath(argv[0]), os.path.abspath(argv[1]), argv[2:]
HERE = os.path.dirname(os.path.abspath(__file__))
STUD_PNG = os.environ.get('STUD_PNG') or os.path.join(os.path.expanduser('~'), '.claude', 'skills', 'lihfolk-stud-voxel', 'assets', 'roblox_square_studs.png')
GRIP = Vector((-1.47, -1.81, 3.80))      # design axes: the character faces -Y, so its right hand is at -X
LEAN = math.radians(14)

data = {S['id']: S for S in json.load(open(SRC, encoding='utf8'))}
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
for e in ('BLENDER_EEVEE', 'BLENDER_EEVEE_NEXT'):
    try:
        sc.render.engine = e
        break
    except TypeError:
        pass
sc.render.resolution_x, sc.render.resolution_y = 760, 900
sc.view_settings.view_transform = 'Standard'
w = bpy.data.worlds.new('W')
sc.world = w
w.use_nodes = True
w.node_tree.nodes['Background'].inputs['Color'].default_value = (0.55, 0.78, 0.95, 1)
w.node_tree.nodes['Background'].inputs['Strength'].default_value = 0.75
for nm, en, r in (('Sun', 1.6, (38, 10, -30)), ('Fill', 0.5, (60, 0, 150))):
    L = bpy.data.objects.new(nm, bpy.data.lights.new(nm, 'SUN'))
    sc.collection.objects.link(L)
    L.data.energy = en
    L.rotation_euler = [math.radians(a) for a in r]


def flat(name, rgb):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    m.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (*rgb, 1)
    m.node_tree.nodes['Principled BSDF'].inputs['Roughness'].default_value = 0.7
    return m


def shovel_mat(name, stud):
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
        s8.inputs['Scale'].default_value = 1 / 8
        nt.links.new(uv.outputs['UV'], s8.inputs[0])
        tx = nt.nodes.new('ShaderNodeTexImage')
        tx.image = bpy.data.images.load(STUD_PNG, check_existing=True)
        tx.image.colorspace_settings.name = 'Non-Color'
        nt.links.new(s8.outputs['Vector'], tx.inputs['Vector'])
        x2 = nt.nodes.new('ShaderNodeVectorMath')
        x2.operation = 'SCALE'
        x2.inputs['Scale'].default_value = 2.0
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


MATS = [shovel_mat('Plain', False), shovel_mat('Stud', True)]

# the ground: the game's lime checker, two greens
gm = bmesh.new()
for ix in range(-10, 10):
    for iy in range(-10, 10):
        vs = [gm.verts.new((ix * 4 + dx, iy * 4 + dy, 0)) for dx, dy in ((0, 0), (4, 0), (4, 4), (0, 4))]
        f = gm.faces.new(vs)
        f.material_index = (ix + iy) % 2
gme = bpy.data.meshes.new('Ground')
gm.to_mesh(gme)
gm.free()
gme.materials.append(flat('G1', (0.27, 0.62, 0.10)))
gme.materials.append(flat('G2', (0.33, 0.72, 0.13)))
sc.collection.objects.link(bpy.data.objects.new('Ground', gme))

# the character: plain blocks, right arm raised forward as in the stock tool pose
dm = bmesh.new()
blocks = [((-0.5, 0, 1.0), (0.96, 0.96, 2.0)), ((0.5, 0, 1.0), (0.96, 0.96, 2.0)), ((0, 0, 3.0), (2.0, 1.0, 2.0)),
          ((0, 0, 4.86), (1.2, 1.2, 1.2)), ((1.5, 0, 3.0), (0.96, 0.96, 2.0)), ((-1.47, -1.05, 4.04), (0.96, 2.1, 0.96))]
for c, s in blocks:
    bmesh.ops.create_cube(dm, size=1.0, matrix=Matrix.Translation(c) @ Matrix.Diagonal((*s, 1)))
dme = bpy.data.meshes.new('Dummy')
dm.to_mesh(dme)
dm.free()
dme.materials.append(flat('Skin', (0.62, 0.64, 0.70)))
sc.collection.objects.link(bpy.data.objects.new('Dummy', dme))

cam = bpy.data.objects.new('Cam', bpy.data.cameras.new('Cam'))
sc.collection.objects.link(cam)
sc.camera = cam


def srgb(h):
    return tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)) + (1.0,)


def build(S):
    bm = bmesh.new()
    col = bm.loops.layers.color.new('Col')
    glow = bm.loops.layers.color.new('Glow')
    uvl = bm.loops.layers.uv.new('UVMap')
    R = Matrix.Rotation(LEAN, 3, 'X')
    g = Vector((0, 0, S['grip_z']))
    for p in S['parts']:
        c = srgb(p['color'])
        gl = (1, 1, 1, 1) if p['mat'] == 'neon' else (0, 0, 0, 1)
        for f in p['faces']:
            vs = [bm.verts.new(GRIP + R @ (Vector(q) - g)) for q in f['pts']]
            face = bm.faces.new(vs)
            face.material_index = 1 if f['studs'] else 0
            for i, l in enumerate(face.loops):
                l[col] = c
                l[glow] = gl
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


def look(pos, target, ortho=None, fov=None):
    cam.location = pos
    cam.rotation_euler = (Vector(target) - Vector(pos)).to_track_quat('-Z', 'Y').to_euler()
    if ortho:
        cam.data.type = 'ORTHO'
        cam.data.ortho_scale = ortho
    else:
        cam.data.type = 'PERSP'
        cam.data.sensor_fit = 'VERTICAL'
        cam.data.angle_y = math.radians(fov)
    cam.data.clip_end = 400


os.makedirs(OUT, exist_ok=True)
for i in IDS:
    ob = build(data[i])
    look((-22, -30, 9), (-0.6, -0.6, 3.9), ortho=10.5)
    sc.render.filepath = os.path.join(OUT, i + '_held_front.png')
    bpy.ops.render.render(write_still=True)
    look((3.0, 11.5, 8.5), (-0.5, -1.0, 3.6), fov=58)
    sc.render.filepath = os.path.join(OUT, i + '_held_back.png')
    bpy.ops.render.render(write_still=True)
    bpy.data.objects.remove(ob, do_unlink=True)
print('HELD_RENDER done', len(IDS))
