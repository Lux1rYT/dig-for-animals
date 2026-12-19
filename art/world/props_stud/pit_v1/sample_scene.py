"""The pit dressing sample: today's part heap and the mesh heap, the same spot, the same cameras (Plot 1's spawn and its
rim arrival), for the master chat to show Max.

  blender -b --factory-startup --python-exit-code 1 --python pit_v1/sample_scene.py -- <ABSOLUTE out dir>

Writes <out>/{parts,mesh}_{spawn,close}.png. The scene is a stand-in built from PitDressing v6's own numbers: the pit's
24 sides (apothem 64, a flat side facing each plot), the rim's planks, the yellow lip, the dark earth wall (84,58,40)
and the dirt floor (120,86,60). Frames: Blender x = PitDressing's x along the rim, Blender -y = its z outward, Blender
z = up; the plot's path runs out along -y."""
import math
import os
import sys

import bpy
import numpy as np
from mathutils import Matrix, Vector

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, HERE)
from voxkit import Grid, srgb_to_linear   # noqa: E402
import pit_v1                              # noqa: E402

OUT = sys.argv[sys.argv.index('--') + 1]
assert os.path.isabs(OUT)
os.makedirs(OUT, exist_ok=True)
STUD_PNG = os.path.join(HERE, 'StudOverlay.png')

APOTHEM, RIM_W, DEPTH = 64.0, 16.0, 12.0
COL = dict(grass=(118, 200, 88), plankA=(204, 160, 108), plankB=(184, 140, 92), lip=(240, 196, 60),
           wall=(84, 58, 40), floor=(120, 86, 60), sand=(238, 216, 152), stripe=(240, 90, 70),
           dirt1=(112, 74, 46), dirt2=(128, 86, 54), dirt3=(142, 97, 61), dirt4=(156, 108, 68), clod=(98, 64, 40),
           hole=(52, 36, 26), spillA=(125, 85, 55), spillB=(108, 72, 46), wood=(204, 142, 105), steel=(140, 145, 150))
SHOVEL_LIFT = 0.25   # the mesh shovel's tip sits this far up its axis from the part version's tip frame: about 1.5 studs
                     # of blade show above the heap (the part version's blade is buried), the grip ends ~15 above the rim
S = 1          # Plot 1's mast side: its big heap stands to the right of the path, seen from the spawn


def lin(rgb):
    return tuple(srgb_to_linear(np.array(rgb, float)).tolist()) + (1.0,)


_mats = {}


def flat_mat(name, rgb):
    if name in _mats:
        return _mats[name]
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = lin(rgb)
    b.inputs['Roughness'].default_value = 0.6
    if 'Specular IOR Level' in b.inputs:
        b.inputs['Specular IOR Level'].default_value = 0.25
    _mats[name] = m
    return m


def stud_mat(name, rgb):
    key = 'S_' + name
    if key in _mats:
        return _mats[key]
    m = bpy.data.materials.new(key)
    m.use_nodes = True
    nt = m.node_tree
    b = nt.nodes['Principled BSDF']
    b.inputs['Roughness'].default_value = 0.6
    if 'Specular IOR Level' in b.inputs:
        b.inputs['Specular IOR Level'].default_value = 0.25
    tex = nt.nodes.new('ShaderNodeTexImage')
    tex.image = bpy.data.images.load(STUD_PNG, check_existing=True)
    uv = nt.nodes.new('ShaderNodeUVMap'); uv.uv_map = 'UVMap'
    nt.links.new(uv.outputs['UV'], tex.inputs['Vector'])
    mix = nt.nodes.new('ShaderNodeMix'); mix.data_type = 'RGBA'; mix.blend_type = 'MIX'
    mix.inputs['A'].default_value = lin(rgb)
    nt.links.new(tex.outputs['Alpha'], mix.inputs['Factor'])
    nt.links.new(tex.outputs['Color'], mix.inputs['B'])
    nt.links.new(mix.outputs['Result'], b.inputs['Base Color'])
    _mats[key] = m
    return m


def mesh_obj(name, verts, faces, mat, coll, uvs=None):
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    me.update()
    if uvs is not None:
        uvl = me.uv_layers.new(name='UVMap')
        uvl.data.foreach_set('uv', [c for uv in uvs for c in uv])
    me.materials.append(mat)
    ob = bpy.data.objects.new(name, me)
    coll.objects.link(ob)
    return ob


def cube(name, size, matrix, rgb, coll):
    sx, sy, sz = (v / 2 for v in size)
    v = [(-sx, -sy, -sz), (sx, -sy, -sz), (sx, sy, -sz), (-sx, sy, -sz), (-sx, -sy, sz), (sx, -sy, sz), (sx, sy, sz), (-sx, sy, sz)]
    f = [(0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)]
    ob = mesh_obj(name, v, f, flat_mat('F_' + name.split('.')[0] + str(rgb), rgb), coll)
    ob.matrix_world = matrix
    return ob


def at_angle(phi_deg, r, z=0.0):
    """a frame on the rim: phi = -(PitDressing's angle offset), so +phi is toward smaller angles (its +x)"""
    p = math.radians(phi_deg)
    return Matrix.Translation((r * math.sin(p), -r * math.cos(p), z)) @ Matrix.Rotation(p, 4, 'Z')


def rbx(x, y, z):
    """PitDressing's local (x along the rim, y up, z outward) to Blender's"""
    return Vector((x, -z, y))


def rbx_size(x, y, z):
    return (x, z, y)


# ------------------------------------------------------------------------------------------------ the stand-in world
def world(coll):
    n = 24
    half = math.radians(180 / n)
    ring_in = APOTHEM / math.cos(half)
    ring_out = (APOTHEM + RIM_W) / math.cos(half)
    for i in range(n):
        a0 = math.radians(-90 + i * 360 / n) - half
        a1 = a0 + 2 * half
        c0, c1 = Vector((math.cos(a0), math.sin(a0), 0)), Vector((math.cos(a1), math.sin(a1), 0))
        rgb = COL['plankA'] if i % 2 == 0 else COL['plankB']
        mesh_obj(f'Rim{i}', [c0 * ring_in, c1 * ring_in, c1 * ring_out, c0 * ring_out], [(0, 1, 2, 3)], flat_mat(f'rim{i % 2}', rgb), coll)
        lo = Vector((0, 0, -DEPTH))
        mesh_obj(f'Wall{i}', [c0 * ring_in + lo, c1 * ring_in + lo, c1 * ring_in, c0 * ring_in], [(0, 1, 2, 3)], flat_mat('wall', COL['wall']), coll)
        li = (APOTHEM + 0.8) / math.cos(half)
        up = Vector((0, 0, 0.35))
        mesh_obj(f'Lip{i}', [c0 * ring_in + up, c1 * ring_in + up, c1 * li + up, c0 * li + up], [(0, 1, 2, 3)], flat_mat('lip', COL['lip']), coll)
        mesh_obj(f'LipFace{i}', [c0 * ring_in, c1 * ring_in, c1 * ring_in + up, c0 * ring_in + up], [(0, 1, 2, 3)], flat_mat('lip', COL['lip']), coll)
    fl = [Vector((math.cos(math.radians(-90 + i * 15) - half), math.sin(math.radians(-90 + i * 15) - half), 0)) * ring_in + Vector((0, 0, -DEPTH)) for i in range(n)]
    mesh_obj('Floor', fl, [tuple(range(n))], flat_mat('floor', COL['floor']), coll)
    far = 700 / math.cos(half)
    for i in range(n):                                   # the grass round the rim (not over the pit)
        a0 = math.radians(-90 + i * 360 / n) - half
        a1 = a0 + 2 * half
        c0, c1 = Vector((math.cos(a0), math.sin(a0), -0.05)), Vector((math.cos(a1), math.sin(a1), -0.05))
        mesh_obj(f'Grass{i}', [Vector((c0.x * ring_out, c0.y * ring_out, -0.05)), Vector((c1.x * ring_out, c1.y * ring_out, -0.05)),
                               Vector((c1.x * far, c1.y * far, -0.05)), Vector((c0.x * far, c0.y * far, -0.05))], [(0, 1, 2, 3)],
                 flat_mat('grass', COL['grass']), coll)
    # Plot 1's path out from the rim, sand with the red stripe
    mesh_obj('Path', [(-4, -APOTHEM - RIM_W, 0.02), (4, -APOTHEM - RIM_W, 0.02), (4, -150, 0.02), (-4, -150, 0.02)], [(0, 1, 2, 3)], flat_mat('sand', COL['sand']), coll)
    mesh_obj('Stripe', [(-1, -APOTHEM - 1, 0.04), (1, -APOTHEM - 1, 0.04), (1, -150, 0.04), (-1, -150, 0.04)], [(0, 1, 2, 3)], flat_mat('stripe', COL['stripe']), coll)


def blocks(coll, base, rows, s=S):
    for i, (name, size, at, yaw, colour) in enumerate(rows):
        m = base @ Matrix.Translation(rbx(at[0] * s, at[1], at[2])) @ Matrix.Rotation(math.radians(yaw * s), 4, 'Z')
        cube(f'{name}.{i}', rbx_size(*size), m, COL[colour], coll)


HEAP_BIG = [('Tier1', (9.5, 1.8, 8), (0, 0.9, 0), 0, 'dirt1'), ('Tier2', (7.4, 1.8, 6.2), (-0.5, 2.7, 0.3), 6, 'dirt2'),
            ('Tier3', (5.4, 1.8, 4.4), (0.4, 4.5, -0.1), -7, 'dirt3'), ('Tier4', (3.6, 1.6, 3), (-0.2, 6.2, 0.2), 10, 'dirt4'),
            ('Cap', (2, 1, 1.6), (0.3, 7.5, 0), -12, 'dirt4'), ('Clod', (1.2, 1, 1.1), (4.2, 0.5, 3), 20, 'clod'),
            ('Clod', (0.9, 0.8, 1), (-5, 0.4, -1.2), -15, 'clod'), ('Clod', (1, 0.9, 0.9), (1.5, 0.45, -4.6), 35, 'clod')]
HEAP_SMALL = [('Tier1', (6.6, 1.6, 5.6), (0, 0.8, 0), 0, 'dirt1'), ('Tier2', (4.8, 1.6, 3.8), (0.3, 2.4, -0.2), -7, 'dirt2'),
              ('Tier3', (3, 1.4, 2.4), (-0.2, 3.9, 0.2), 10, 'dirt3'), ('Clod', (1, 0.8, 0.9), (-3.6, 0.4, 1.6), 25, 'clod'),
              ('Clod', (0.8, 0.7, 0.8), (2.9, 0.35, 2.6), -20, 'clod')]
SPILL = [(-6.0, 3.0, 4.0), (-2.6, 3.6, 6.5), (0.6, 2.4, 3.0), (3.4, 3.2, 5.5), (6.4, 2.2, 2.5)]


def heap_big_frame():
    return at_angle(6.2 * S, 71)


def shovel_tip(base):
    return base @ Matrix.Translation(rbx(1.0 * S, 5.6, 0.2)) @ Matrix.Rotation(math.radians(8), 4, 'X') @ Matrix.Rotation(math.radians(20 * S), 4, 'Y')


def part_heap_big(coll):
    base = heap_big_frame()
    blocks(coll, base, HEAP_BIG)
    tip = shovel_tip(base)
    cube('ShovelBlade', (2.2, 0.35, 2.2), tip @ Matrix.Translation((0, 0, 0.6)), COL['steel'], coll)
    cube('ShovelHandle', (0.6, 0.6, 7), tip @ Matrix.Translation((0, 0, 4.8)), COL['wood'], coll)
    cube('ShovelGrip', (1.9, 0.5, 0.5), tip @ Matrix.Translation((0, 0, 8.3)), COL['wood'], coll)


def the_rest(coll):
    """the pieces the sample leaves as parts, in both pictures: the small heap, the hole, the spill below the arrival"""
    blocks(coll, at_angle(-7.6 * S, 68.3), HEAP_SMALL)
    hb = at_angle(14 * S, 76.5)
    disc = bpy.data.meshes.new('HoleDisc')
    pts = [(2.1 * math.cos(t), 2.1 * math.sin(t), 0.12) for t in np.linspace(0, 2 * math.pi, 24, endpoint=False)]
    disc.from_pydata(pts, [], [tuple(range(24))]); disc.materials.append(flat_mat('hole', COL['hole']))
    ob = bpy.data.objects.new('Hole', disc); coll.objects.link(ob); ob.matrix_world = hb
    for k in range(7):
        t = math.radians(k * 360 / 7 + 10)
        w = 0.9 + ((k * 37) % 5) * 0.1
        h = 0.6 + ((k * 53) % 4) * 0.1
        m = hb @ Matrix.Translation(rbx(math.cos(t) * 2.5, h / 2, math.sin(t) * 2.5)) @ Matrix.Rotation(t + k, 4, 'Z')
        cube(f'HoleClod.{k}', rbx_size(w, h, w * 0.9), m, COL['clod'] if k % 2 == 0 else COL['dirt2'], coll)
    for k, (u, w, d) in enumerate(SPILL, start=1):
        m = at_angle(0, APOTHEM - 0.05, 0.1 - d / 2) @ Matrix.Translation((u * S, 0, 0))
        cube(f'Spill.{k}', (w, 0.9, d), m, COL['spillB'] if k % 2 == 0 else COL['spillA'], coll)


def mesh_piece(coll, name, fn, bounds, matrix):
    g = Grid(*bounds)
    fn(g)
    quads, _ = g.quads()
    for key, qs in quads.items():
        if not qs:
            continue
        verts, faces, uvs = [], [], []
        for corners, normal, uv, st in qs:
            b = len(verts)
            verts.extend(corners.tolist())
            faces.append((b, b + 1, b + 2, b + 3))
            uvs.extend(uv.tolist())
        ob = mesh_obj(f'{name}_{key}', verts, faces, stud_mat(key, pit_v1.COLOURS[key][:3]), coll, uvs)
        ob.matrix_world = matrix


def mesh_heap_big(coll):
    base = heap_big_frame()
    # mirror for the other mast side is PitDressing's job (it scales x by s); plot 1 has s = 1
    mesh_piece(coll, 'PitHeapBig', pit_v1.heap_big, pit_v1.BOUNDS['heap_big'], base)
    mesh_piece(coll, 'PitShovel', pit_v1.shovel, pit_v1.BOUNDS['shovel'], shovel_tip(base) @ Matrix.Translation((0, 0, SHOVEL_LIFT)))


# ------------------------------------------------------------------------------------------------ render
def setup():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    _mats.clear()                                  # the reset removed them
    sc = bpy.context.scene
    for e in ('BLENDER_EEVEE', 'BLENDER_EEVEE_NEXT'):
        try:
            sc.render.engine = e
            break
        except TypeError:
            continue
    sc.view_settings.view_transform = 'Standard'
    sc.view_settings.look = 'None'
    sc.render.resolution_x, sc.render.resolution_y = 1358, 764
    try:
        sc.eevee.use_shadows = True
        sc.eevee.taa_render_samples = 32
    except AttributeError:
        pass
    w = bpy.data.worlds.new('Sky'); sc.world = w; w.use_nodes = True
    bg = w.node_tree.nodes['Background']
    bg.inputs['Color'].default_value = (0.42, 0.66, 0.92, 1)
    bg.inputs['Strength'].default_value = 0.7
    sun = bpy.data.objects.new('Sun', bpy.data.lights.new('Sun', 'SUN'))
    sun.data.energy = 2.4
    sun.data.angle = math.radians(3)
    sun.rotation_euler = (math.radians(42), 0, math.radians(-30))   # from behind the spawn's left, as in the dev pictures
    sc.collection.objects.link(sun)
    cam = bpy.data.objects.new('Cam', bpy.data.cameras.new('Cam'))
    cam.data.sensor_fit = 'VERTICAL'
    cam.data.angle_y = math.radians(70)          # Roblox's FieldOfView is vertical
    cam.data.clip_end = 2000
    sc.collection.objects.link(cam)
    sc.camera = cam
    return sc, cam


def look(cam, eye, target):
    cam.location = Vector(eye)
    cam.rotation_euler = (Vector(target) - Vector(eye)).to_track_quat('-Z', 'Y').to_euler()


CAMS = {
    'spawn': ((0, -136, 7.5), (0, 0, -3)),       # Plot 1's spawn, about 65 studs out from the rim, eye height
    'close': ((-1.5, -90, 7.0), (2.5, 0, -6)),    # on the path near the rim, as dev_after_plot1_close.jpg
}

for version in ('parts', 'mesh'):
    sc, cam = setup()
    coll = bpy.data.collections.new('Scene'); sc.collection.children.link(coll)
    world(coll)
    the_rest(coll)
    (part_heap_big if version == 'parts' else mesh_heap_big)(coll)
    for view, (eye, target) in CAMS.items():
        look(cam, eye, target)
        sc.render.filepath = os.path.join(OUT, f'{version}_{view}.png')
        bpy.ops.render.render(write_still=True)
print('[pit sample] done')
