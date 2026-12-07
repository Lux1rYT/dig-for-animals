"""Judging views for biome props: the same props from two kits (the baseline and the new one) rendered from the same
cameras at the same scale, so a blind panel can compare them.

  blender -b --factory-startup --python biome_v2/views.py -- <ABSOLUTE out dir> --kits=biome5,b05v2 --names=A,B,C
      [--views=gdrop,gyaw,...] [--ground=r,g,b] [--ambient=r,g,b] [--sun=<strength>] [--biome=N]

Every PNG goes into the views/ folder INSIDE the out dir (made if missing), not into the out dir itself:
<out>/views/<Name>__<kit>__<view>.png per prop, kit and view (a file:<path> kit goes by its file name).
Light and ground (defaults: Sudsy Springs, biome 5): --ground the ground's colour (default the deck (194, 237, 220));
--ambient the game-light views' ambient (default BiomeAmbience.SudsySprings Ambient (212, 226, 222)); --sun their top
light's strength (default 1.1, BiomeAmbience.SudsySprings Brightness); --biome=N takes all three from biomes.light(N)
(the config's capTop colour and the BiomeAmbience preset), and an explicit flag still wins. Blossom Valley (biome 1):
--biome=1, or --ambient=214,194,196 --sun=1.3 --ground=180,198,152 (capCalm).
The pit side of a biome prop is voxkit +Y (Roblox +Z,
Kit.frame's "in"), so the views look from yaw 180 (from +Y) unless named otherwise:
  drop      the Shovel Drop's fall look: 37.6 degrees down (ConfigB05.luau's header), from the pit side
  stop      a near-level stop look: 10 degrees down, from the pit side
  three     a 3/4 view from the pit side, 25 degrees down, yaw 145
  grey      the 3/4 view with every colour one mid grey (form and studs only)
  top       straight down
  sil       the drop view as a black silhouette on white
  sil_<yaw>_<pitch>  silhouettes at yaw 170/180/190 and 10/37.6/50 degrees down, and sil_top
  far100, far165     the drop look from 100 and 165 studs with the phone's 70-degree vertical field of view
  gdrop, gyaw, gstop, gthree, gfar100, gfar165   GAME LIGHT (added 2026-12-05 after the first Studio captures): the
                     drop look, the drop look from 30 degrees off the pit axis (yaw 150), the near-level stop, the 3/4
                     view and the 100- and 165-stud shots under the biome's own light: no cast shadows (BiomeAmbience.SudsySprings has GlobalShadows = false,
                     as BlossomValley), a strong ambient (--ambient; cool white by default) and a top light (--sun). The sun views above ground a prop with a shadow the
                     game does not draw; thin legs, gaps and feet read differently without it, so judge these first
Close views take their distance from the biggest of the prop's kits' boxes, so both kits show at the same scale.
Then run `py biome_v2/views_sheet.py <out>` for the blind A/B sheets. Prints VIEWS_OK at the end.
"""
import os
import sys
import math

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, ROOT)
sys.path.insert(0, HERE)
import numpy as np
import bpy
from mathutils import Vector
from voxkit import Grid, srgb_to_linear
import kits

argv = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
flags = [a for a in argv if a.startswith('--')]
args = [a for a in argv if not a.startswith('--')]
OUT = args[0]
assert os.path.isabs(OUT), 'give an absolute out dir'
KITS = next(a.split('=', 1)[1] for a in flags if a.startswith('--kits=')).split(',')
NAMES = next(a.split('=', 1)[1] for a in flags if a.startswith('--names=')).split(',')
STUD_PNG = os.path.join(ROOT, 'StudOverlay.png')
GROUND = (194, 237, 220)      # Sudsy Springs' deck (BiomePalette[5] back3 #C2EDDC); --ground=r,g,b for another biome
GAME_AMBIENT = (212, 226, 222)   # BiomeAmbience.SudsySprings Ambient; the game-light views (gdrop, gyaw, gstop, gfar100)
SUN = 1.1                        # BiomeAmbience.SudsySprings Brightness: the game-light views' top light; --sun=<strength>
for a in flags:
    if a.startswith('--biome='):                 # all three from the game's files (biomes.light); explicit flags win
        from biome_v2 import biomes
        L = biomes.light(int(a.split('=', 1)[1]))
        GROUND, GAME_AMBIENT, SUN = L['ground'], L['ambient'], L['brightness']
for a in flags:
    if a.startswith('--ground='):
        GROUND = tuple(int(v) for v in a.split('=', 1)[1].split(','))
    elif a.startswith('--ambient='):
        GAME_AMBIENT = tuple(int(v) for v in a.split('=', 1)[1].split(','))
    elif a.startswith('--sun='):
        SUN = float(a.split('=', 1)[1])
os.makedirs(os.path.join(OUT, 'views'), exist_ok=True)

LOADED = {k: kits.get(k) for k in KITS}


def lin(rgb):
    return tuple(srgb_to_linear(np.array(rgb[:3], float)).tolist()) + (1.0,)


_mats = {}


def material(kit, key, mode):
    tag = (kit, key, mode)
    if tag in _mats:
        return _mats[tag]
    P = LOADED[kit][1]
    kind = P[key][3]
    m = bpy.data.materials.new(f'{kit}_{key}_{mode}')
    m.use_nodes = True
    nt = m.node_tree
    bsdf = nt.nodes['Principled BSDF']
    if mode == 'sil':
        out = nt.nodes['Material Output']
        em = nt.nodes.new('ShaderNodeEmission')
        em.inputs['Color'].default_value = (0, 0, 0, 1)
        nt.links.new(em.outputs['Emission'], out.inputs['Surface'])
        _mats[tag] = m
        return m
    bsdf.inputs['Roughness'].default_value = 0.6 if kind != 'water' else 0.25
    if 'Specular IOR Level' in bsdf.inputs:
        bsdf.inputs['Specular IOR Level'].default_value = 0.25
    colour = lin((150, 150, 150)) if mode == 'grey' else lin(P[key])
    if kind == 'neon' and mode != 'grey':
        bsdf.inputs['Base Color'].default_value = colour
        bsdf.inputs['Emission Color'].default_value = colour
        bsdf.inputs['Emission Strength'].default_value = 2.2
    else:
        tex = nt.nodes.new('ShaderNodeTexImage')
        tex.image = bpy.data.images.load(STUD_PNG, check_existing=True)
        uv = nt.nodes.new('ShaderNodeUVMap'); uv.uv_map = 'UVMap'
        nt.links.new(uv.outputs['UV'], tex.inputs['Vector'])
        mix = nt.nodes.new('ShaderNodeMix'); mix.data_type = 'RGBA'; mix.blend_type = 'MIX'
        mix.inputs['A'].default_value = colour
        nt.links.new(tex.outputs['Alpha'], mix.inputs['Factor'])
        nt.links.new(tex.outputs['Color'], mix.inputs['B'])
        nt.links.new(mix.outputs['Result'], bsdf.inputs['Base Color'])
    _mats[tag] = m
    return m


def build(kit, name, mode):
    fn, (x, y, z), setup = LOADED[kit][0][name]
    g = Grid(x, y, z)
    fn(g)
    quads, _ = g.quads()
    root = bpy.data.objects.new(f'{kit}_{name}', None)
    bpy.context.scene.collection.objects.link(root)
    for key, qs in quads.items():
        if not qs:
            continue
        verts, faces, uvs = [], [], []
        for corners, normal, uv, st in qs:
            b = len(verts)
            verts.extend(corners.tolist())
            faces.append((b, b + 1, b + 2, b + 3))
            uvs.extend(uv.tolist())
        me = bpy.data.meshes.new(f'{name}_{key}')
        me.from_pydata(verts, [], faces)
        me.update()
        uvl = me.uv_layers.new(name='UVMap')
        uvl.data.foreach_set('uv', [c for u in uvs for c in u])
        me.materials.append(material(kit, key, mode))
        ob = bpy.data.objects.new(f'{name}_{key}', me)
        ob.parent = root
        bpy.context.scene.collection.objects.link(ob)
    lo, hi = g.bounds()
    return root, np.array(lo), np.array(hi)


def scene(mode):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    _mats.clear()
    sc = bpy.context.scene
    for e in ('BLENDER_EEVEE', 'BLENDER_EEVEE_NEXT'):
        try:
            sc.render.engine = e
            break
        except TypeError:
            continue
    sc.view_settings.view_transform = 'Standard'
    sc.render.resolution_x = sc.render.resolution_y = 720
    try:
        sc.eevee.use_shadows = True
        sc.eevee.taa_render_samples = 32
    except AttributeError:
        pass
    w = bpy.data.worlds.new('Sky'); sc.world = w; w.use_nodes = True
    bg = w.node_tree.nodes['Background']
    if mode == 'sil':
        bg.inputs['Color'].default_value = (1, 1, 1, 1)
        bg.inputs['Strength'].default_value = 1.0
    else:
        sun = bpy.data.objects.new('Sun', bpy.data.lights.new('Sun', 'SUN'))
        if mode == 'game':
            # the biome's light (default BiomeAmbience.SudsySprings): ambient (212, 226, 222) on every face, a top light
            # from nearly overhead (ClockTime 12) at Brightness 1.1, no cast shadows; --ambient and --sun set them
            bg.inputs['Color'].default_value = lin(GAME_AMBIENT)
            bg.inputs['Strength'].default_value = 0.95
            sun.data.energy = SUN
            sun.data.angle = math.radians(3)
            sun.data.use_shadow = False
            sun.rotation_euler = (math.radians(12), 0, 0)
            try:
                sc.eevee.use_shadows = False
            except AttributeError:
                pass
        else:
            bg.inputs['Color'].default_value = (0.62, 0.78, 0.86, 1)
            bg.inputs['Strength'].default_value = 0.6
            sun.data.energy = 2.4
            sun.data.angle = math.radians(3)
            sun.rotation_euler = (math.radians(40), math.radians(10), math.radians(-30))
        sc.collection.objects.link(sun)
        ground = bpy.data.objects.new('Ground', bpy.data.meshes.new('Ground'))
        s = 400
        ground.data.from_pydata([(-s, -s, 0), (s, -s, 0), (s, s, 0), (-s, s, 0)], [], [(0, 1, 2, 3)])
        gm = bpy.data.materials.new('GroundMat'); gm.use_nodes = True
        gb = gm.node_tree.nodes['Principled BSDF']
        gb.inputs['Base Color'].default_value = lin(GROUND) if mode != 'grey' else lin((205, 205, 205))
        gb.inputs['Roughness'].default_value = 0.9
        ground.data.materials.append(gm)
        sc.collection.objects.link(ground)
    cam = bpy.data.objects.new('Cam', bpy.data.cameras.new('Cam'))
    cam.data.lens = 50
    cam.data.clip_end = 3000
    sc.collection.objects.link(cam)
    sc.camera = cam
    return sc, cam


VIEWS = {'drop': (180, 37.6, 'colour', None), 'stop': (180, 10, 'colour', None), 'three': (145, 25, 'colour', None),
         'grey': (145, 25, 'grey', None), 'top': (180, 89.9, 'colour', None), 'sil': (180, 37.6, 'sil', None),
         'far100': (180, 37.6, 'colour', 100), 'far165': (180, 37.6, 'colour', 165),
         'gdrop': (180, 37.6, 'game', None), 'gyaw': (150, 37.6, 'game', None), 'gstop': (180, 10, 'game', None),
         'gthree': (145, 25, 'game', None), 'gfar100': (180, 37.6, 'game', 100), 'gfar165': (180, 37.6, 'game', 165)}
for yaw in (170, 180, 190):
    for pitch in (10, 37.6, 50):
        VIEWS[f'sil_{yaw}_{pitch}'] = (yaw, pitch, 'sil', None)
VIEWS['sil_top'] = (180, 89.9, 'sil', None)
ONLY = next((a.split('=', 1)[1].split(',') for a in flags if a.startswith('--views=')), None)
if ONLY:
    VIEWS = {k: v for k, v in VIEWS.items() if k in ONLY}


def size_of(name):
    """the biggest box of the prop across the kits that have it (Grid bounds, no Blender)"""
    lo, hi = np.full(3, np.inf), np.full(3, -np.inf)
    for k in KITS:
        if name in LOADED[k][0]:
            fn, (x, y, z), _ = LOADED[k][0][name]
            g = Grid(x, y, z)
            fn(g)
            a, b = g.bounds()
            lo, hi = np.minimum(lo, a), np.maximum(hi, b)
    return lo, hi


def label(kit):
    """the kit's name in file names: a variant module (file:<path>) goes by its file name"""
    if kit.startswith('file:'):
        return os.path.splitext(os.path.basename(kit[5:]))[0]
    return kit


done = 0
for name in NAMES:
    lo, hi = size_of(name)
    centre = Vector(((lo + hi) / 2).tolist())
    radius = float(np.linalg.norm(hi - lo)) / 2
    dist = radius / math.sin(math.radians(39.6) / 2) * 1.05
    for k in KITS:
        if name not in LOADED[k][0]:
            print('MISSING', k, name)
            continue
        for view, (yaw, pitch, mode, far) in VIEWS.items():
            sc, cam = scene('sil' if mode == 'sil' else mode)
            build(k, name, 'sil' if mode == 'sil' else mode)
            d = Vector((math.sin(math.radians(yaw)) * math.cos(math.radians(pitch)),
                        -math.cos(math.radians(yaw)) * math.cos(math.radians(pitch)),
                        math.sin(math.radians(pitch))))
            if far:
                cam.data.sensor_fit = 'VERTICAL'
                cam.data.angle = math.radians(70)
            cam.location = centre + d * (far or dist)
            cam.rotation_euler = (centre - cam.location).to_track_quat('-Z', 'Y').to_euler()
            sc.render.filepath = os.path.join(OUT, 'views', f'{name}__{label(k)}__{view}.png')
            bpy.ops.render.render(write_still=True)
            done += 1
print('VIEWS_OK', done, 'renders in', os.path.join(OUT, 'views'))
