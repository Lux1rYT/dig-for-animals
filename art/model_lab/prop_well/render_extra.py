"""Review renders for the lab well (my own, the kit's build only writes the 3/4 hero):
  far_80.png / far_25.png   the game's view: 70 degree camera, 25 degrees down, 80 and 25 studs away, phone height 390 px
  sil_<Prop>_<view>.png     black silhouettes at 64 px (Well, and the kit's Lamp, Barrel, Signpost for the neighbour test)
  views_<view>.png          the well in colour from front, side, back 3/4 and high 3/4

  blender -b --factory-startup --python render_extra.py -- <ABSOLUTE out dir>
"""
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
KIT = os.path.abspath(os.path.join(HERE, '..', '..', 'world', 'props_stud'))
for p in (HERE, KIT):
    sys.path.insert(0, p)
import numpy as np
import bpy
from mathutils import Vector
from voxkit import Grid, srgb_to_linear
import props
import lab_props

OUT = sys.argv[sys.argv.index('--') + 1]
assert os.path.isabs(OUT)
os.makedirs(os.path.join(OUT, 'review'), exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
for e in ('BLENDER_EEVEE', 'BLENDER_EEVEE_NEXT'):
    try:
        sc.render.engine = e
        break
    except TypeError:
        continue
sc.view_settings.view_transform = 'Standard'


def mat(name, rgb, emit=False):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes['Principled BSDF']
    c = tuple(srgb_to_linear(np.array(rgb, float)).tolist()) + (1.0,)
    b.inputs['Base Color'].default_value = c
    b.inputs['Roughness'].default_value = 0.7
    if emit:
        b.inputs['Base Color'].default_value = (0, 0, 0, 1)
        b.inputs['Emission Color'].default_value = c
        b.inputs['Emission Strength'].default_value = 1.0
        if 'Specular IOR Level' in b.inputs:
            b.inputs['Specular IOR Level'].default_value = 0
    return m


BLACK = mat('Black', (0, 0, 0), emit=True)


def make(name, PROPS, PALETTE):
    fn, (x, y, z), setup = PROPS[name]
    g = Grid(x, y, z)
    fn(g)
    quads, _ = g.quads()
    obs = []
    for key, qs in quads.items():
        if not qs:
            continue
        verts, faces = [], []
        for corners, normal, uv, st in qs:
            b = len(verts)
            verts.extend(corners.tolist())
            faces.append((b, b + 1, b + 2, b + 3))
        me = bpy.data.meshes.new(name + '_' + key)
        me.from_pydata(verts, [], faces)
        me.update()
        me.materials.append(mat('C_' + name + key, PALETTE[key][:3]))
        me.materials.append(BLACK)
        ob = bpy.data.objects.new(name + '_' + key, me)
        sc.collection.objects.link(ob)
        obs.append(ob)
    lo, hi = g.bounds()
    return obs, lo, hi


MODELS = {'Well': make('Well', lab_props.PROPS, lab_props.PALETTE)}
for n in ('Lamp', 'Barrel', 'Signpost'):
    MODELS[n] = make(n, props.PROPS, props.PALETTE)

world = bpy.data.worlds.new('W'); sc.world = world; world.use_nodes = True
bg = world.node_tree.nodes['Background']
sun = bpy.data.objects.new('Sun', bpy.data.lights.new('Sun', 'SUN'))
sun.data.energy = 2.2
sun.rotation_euler = (math.radians(40), math.radians(10), math.radians(-30))
sc.collection.objects.link(sun)
ground = bpy.data.objects.new('Ground', bpy.data.meshes.new('Ground'))
s = 600
ground.data.from_pydata([(-s, -s, 0), (s, -s, 0), (s, s, 0), (-s, s, 0)], [], [(0, 1, 2, 3)])
ground.data.materials.append(mat('Grass', (118, 200, 88)))
sc.collection.objects.link(ground)
player = bpy.data.objects.new('Player', bpy.data.meshes.new('Player'))
bx = 7
player.data.from_pydata([(bx - 1, -0.5, 0), (bx + 1, -0.5, 0), (bx + 1, 0.5, 0), (bx - 1, 0.5, 0),
                         (bx - 1, -0.5, 5.5), (bx + 1, -0.5, 5.5), (bx + 1, 0.5, 5.5), (bx - 1, 0.5, 5.5)], [],
                        [(0, 1, 2, 3), (4, 7, 6, 5), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)])
player.data.materials.append(mat('PlayerGrey', (90, 90, 98)))
sc.collection.objects.link(player)
cam = bpy.data.objects.new('Cam', bpy.data.cameras.new('Cam'))
cam.data.clip_end = 3000
sc.collection.objects.link(cam)
sc.camera = cam


def show(only):
    for n, (obs, lo, hi) in MODELS.items():
        for ob in obs:
            ob.hide_render = n != only


def black(on):
    for n, (obs, lo, hi) in MODELS.items():
        for ob in obs:
            for poly in ob.data.polygons:
                poly.material_index = 1 if on else 0


def aim(target, yaw, pitch, dist):
    t = Vector(target)
    d = Vector((math.sin(math.radians(yaw)) * math.cos(math.radians(pitch)),
                -math.cos(math.radians(yaw)) * math.cos(math.radians(pitch)),
                math.sin(math.radians(pitch))))
    cam.location = t + d * dist
    cam.rotation_euler = (t - cam.location).to_track_quat('-Z', 'Y').to_euler()


def render(name, w, h):
    sc.render.resolution_x, sc.render.resolution_y = w, h
    sc.render.resolution_percentage = 100
    sc.render.filepath = os.path.join(OUT, 'review', name + '.png')
    bpy.ops.render.render(write_still=True)


# --- colour views of the well, the player block beside it
show('Well'); black(False)
bg.inputs['Color'].default_value = (0.60, 0.75, 0.92, 1); bg.inputs['Strength'].default_value = 0.6
ground.hide_render = False; player.hide_render = False
cam.data.type = 'PERSP'; cam.data.sensor_fit = 'VERTICAL'; cam.data.angle_y = math.radians(70)
for d in (80, 25):
    aim((0, 0, 5.5), -30, 25, d)             # Roblox's default 70 degree field of view, a phone 390 px high
    render('far_%d' % d, 844, 390)
cam.data.angle_y = math.radians(30)
for nm, yaw, pitch in (('front', 0, 8), ('side', 90, 8), ('back34', 145, 24), ('high34', -35, 50)):
    aim((1.5, 0, 5.5), yaw, pitch, 36)
    render('views_' + nm, 480, 480)

# --- black silhouettes, 64 px, each prop framed to its own height (as a 64 px icon would be)
ground.hide_render = True; player.hide_render = True; sun.hide_render = True
bg.inputs['Color'].default_value = (1, 1, 1, 1); bg.inputs['Strength'].default_value = 1.0
black(True)
cam.data.type = 'ORTHO'
for n, (obs, lo, hi) in MODELS.items():
    show(n)
    c = ((lo[0] + hi[0]) / 2, (lo[1] + hi[1]) / 2, (lo[2] + hi[2]) / 2)
    views = (('front', 0, 0), ('q34', -35, 24)) if n != 'Well' else (('front', 0, 0), ('side', 90, 0), ('q34', -35, 24), ('high', -35, 50), ('top', 0, 80))
    for nm, yaw, pitch in views:
        cam.data.ortho_scale = max(hi[2] - lo[2], hi[0] - lo[0], hi[1] - lo[1]) * 1.25
        aim(c, yaw, pitch, 200)
        render('sil_%s_%s' % (n, nm), 64, 64)
print('EXTRA_OK')
