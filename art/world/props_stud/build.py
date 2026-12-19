"""Build the world prop kit in headless Blender: meshes per colour, review renders, the GLB for Roblox's 3D Importer,
the manifest the Studio setup reads, and mesh data for previewing in Studio before any import.

  blender -b --factory-startup --python build.py -- <ABSOLUTE out dir> [Prop ...] [--no-render] [--no-export]

Out: <out>/render/<Prop>.png (3/4 view), <out>/render/lineup.png, <out>/PropKit.glb, <out>/manifest.json,
<out>/studio/<Prop>.json (Roblox axes), <out>/stats.json. Prints BUILD_OK at the end.
"""
import os
import sys
import json
import math

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import numpy as np
import bpy
from mathutils import Vector
from voxkit import Grid, srgb_to_linear
import kits

argv = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
flags = {a for a in argv if a.startswith('--')}
args = [a for a in argv if not a.startswith('--')]
OUT = args[0] if args else os.path.join(HERE, 'out')
assert os.path.isabs(OUT), 'give an absolute out dir (a relative one sends Blender files to the wrong place)'
KIT = next((a.split('=', 1)[1] for a in flags if a.startswith('--kit=')), 'hub')
PROPS, PALETTE, KITINFO = kits.get(KIT)
NAMES = args[1:] or list(PROPS)
STUD_PNG = os.path.join(HERE, 'StudOverlay.png')
GROUND = (118, 200, 88)       # the hub's grass
PLAYER = 5.5                  # studs, for the scale block

os.makedirs(os.path.join(OUT, 'render'), exist_ok=True)
os.makedirs(os.path.join(OUT, 'studio'), exist_ok=True)


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def lin(name):
    r, g, b = PALETTE[name][:3]
    return tuple(srgb_to_linear(np.array([r, g, b], float)).tolist()) + (1.0,)


_mats = {}


def render_material(name):
    """what the prop looks like in Roblox: the colour, with the stud overlay drawn over it (Overlay mode)"""
    if name in _mats:
        return _mats[name]
    kind = PALETTE[name][3]
    m = bpy.data.materials.new('R_' + name)
    if kind == 'glass':
        m.surface_render_method = 'BLENDED' if hasattr(m, 'surface_render_method') else m.blend_method
    m.use_nodes = True
    nt = m.node_tree
    bsdf = nt.nodes['Principled BSDF']
    bsdf.inputs['Roughness'].default_value = 0.6 if kind != 'water' else 0.25
    if 'Specular IOR Level' in bsdf.inputs:
        bsdf.inputs['Specular IOR Level'].default_value = 0.25
    if kind == 'neon':
        c = lin(name)
        bsdf.inputs['Base Color'].default_value = c
        bsdf.inputs['Emission Color'].default_value = c
        bsdf.inputs['Emission Strength'].default_value = 2.2
    else:
        tex = nt.nodes.new('ShaderNodeTexImage')
        tex.image = bpy.data.images.load(STUD_PNG, check_existing=True)
        tex.interpolation = 'Linear'
        uv = nt.nodes.new('ShaderNodeUVMap'); uv.uv_map = 'UVMap'
        nt.links.new(uv.outputs['UV'], tex.inputs['Vector'])
        mix = nt.nodes.new('ShaderNodeMix'); mix.data_type = 'RGBA'; mix.blend_type = 'MIX'
        mix.inputs['A'].default_value = lin(name)
        nt.links.new(tex.outputs['Alpha'], mix.inputs['Factor'])
        nt.links.new(tex.outputs['Color'], mix.inputs['B'])
        nt.links.new(mix.outputs['Result'], bsdf.inputs['Base Color'])
    _mats[name] = m
    return m


def prop_quads(fn, bounds):
    """the faces of one prop. A prop whose build has `subs` (pit_v1.Piece) is made of several grids, each moved by its
    own 4 x 4 matrix (Blender axes) before the faces are merged per colour: a shovel built upright and then leaned, a
    piece built on the half-stud grid and then shifted onto a pivot that is off it. Returns quads, partial, lo, hi."""
    subs = getattr(fn, 'subs', None)
    if not subs:
        g = Grid(*bounds)
        fn(g)
        quads, partial = g.quads()
        lo, hi = g.bounds()
        return quads, partial, lo, hi
    quads, partial = {}, 0
    for f, b, M in subs:
        g = Grid(*b)
        f(g)
        q, p = g.quads()
        partial += p
        L, t = (np.eye(3), np.zeros(3)) if M is None else (np.asarray(M, float)[:3, :3], np.asarray(M, float)[:3, 3])
        for key, qs in q.items():
            quads.setdefault(key, []).extend((c @ L.T + t, L @ np.asarray(n, float), uv, st) for c, n, uv, st in qs)
    V = np.concatenate([c for qs in quads.values() for c, _, _, _ in qs])
    return quads, partial, V.min(0), V.max(0)


def build_prop(name, collection, offset=(0, 0, 0)):
    fn, bounds, setup = PROPS[name]
    quads, partial, plo, phi = prop_quads(fn, bounds)
    root = bpy.data.objects.new(name, None)
    root.empty_display_size = 1
    root.location = offset
    collection.objects.link(root)
    parts = []
    for key, qs in quads.items():
        if not qs:
            continue
        verts, faces, uvs = [], [], []
        studded = 0
        for corners, normal, uv, st in qs:
            b = len(verts)
            verts.extend(corners.tolist())
            faces.append((b, b + 1, b + 2, b + 3))
            uvs.extend(uv.tolist())
            studded += st
        me = bpy.data.meshes.new(f'{name}_{key}')
        me.from_pydata(verts, [], faces)
        me.update()
        uvl = me.uv_layers.new(name='UVMap')
        uvl.data.foreach_set('uv', [c for uv in uvs for c in uv])
        me.materials.append(render_material(key))
        ob = bpy.data.objects.new(f'{name}_{key}', me)
        ob.parent = root
        collection.objects.link(ob)
        V = np.array(verts)
        lo, hi = V.min(0), V.max(0)
        parts.append(dict(name=f'{name}_{key}', key=key, quads=len(qs), tris=2 * len(qs), studded=int(studded),
                          lo=lo.tolist(), hi=hi.tolist(), verts=V, faces=faces, uvs=np.array(uvs),
                          normals=np.array([q[1] for q in qs])))
    return root, parts, dict(lo=np.asarray(plo).tolist(), hi=np.asarray(phi).tolist(), partial=partial, setup=setup)


# ------------------------------------------------------------------------------------------------------ rendering
def scene_setup():
    sc = bpy.context.scene
    for e in ('BLENDER_EEVEE', 'BLENDER_EEVEE_NEXT'):
        try:
            sc.render.engine = e
            break
        except TypeError:
            continue
    sc.view_settings.view_transform = 'Standard'
    sc.view_settings.look = 'None'
    sc.render.resolution_x = sc.render.resolution_y = 640
    sc.render.film_transparent = False
    try:
        sc.eevee.use_shadows = True
        sc.eevee.taa_render_samples = 32
    except AttributeError:
        pass
    w = bpy.data.worlds.new('Sky'); sc.world = w; w.use_nodes = True
    bg = w.node_tree.nodes['Background']
    bg.inputs['Color'].default_value = (0.60, 0.75, 0.92, 1)
    bg.inputs['Strength'].default_value = 0.6
    sun = bpy.data.objects.new('Sun', bpy.data.lights.new('Sun', 'SUN'))
    sun.data.energy = 2.2
    sun.data.angle = math.radians(3)
    sun.rotation_euler = (math.radians(40), math.radians(10), math.radians(-30))
    sc.collection.objects.link(sun)
    ground = bpy.data.objects.new('Ground', bpy.data.meshes.new('Ground'))
    s = 400
    ground.data.from_pydata([(-s, -s, 0), (s, -s, 0), (s, s, 0), (-s, s, 0)], [], [(0, 1, 2, 3)])
    gm = bpy.data.materials.new('GroundMat'); gm.use_nodes = True
    gb = gm.node_tree.nodes['Principled BSDF']
    gb.inputs['Base Color'].default_value = tuple(srgb_to_linear(np.array(GROUND, float)).tolist()) + (1,)
    gb.inputs['Roughness'].default_value = 0.9
    ground.data.materials.append(gm)
    sc.collection.objects.link(ground)
    cam = bpy.data.objects.new('Cam', bpy.data.cameras.new('Cam'))
    cam.data.lens = 50
    cam.data.clip_end = 3000
    sc.collection.objects.link(cam)
    sc.camera = cam
    return sc, cam, ground


def aim(cam, target, yaw, pitch, dist):
    t = Vector(target)
    d = Vector((math.sin(math.radians(yaw)) * math.cos(math.radians(pitch)),
                -math.cos(math.radians(yaw)) * math.cos(math.radians(pitch)),
                math.sin(math.radians(pitch))))
    cam.location = t + d * dist
    cam.rotation_euler = (t - cam.location).to_track_quat('-Z', 'Y').to_euler()


def frame_dist(lo, hi, fov_deg=39.6, margin=0.98):
    r = (Vector(hi) - Vector(lo)).length / 2
    return r / math.sin(math.radians(fov_deg) / 2) * margin


def render(path):
    bpy.context.scene.render.filepath = path
    bpy.ops.render.render(write_still=True)


# ------------------------------------------------------------------------------------------------------ export
def to_roblox(v):
    """Blender (x right, y back, z up, front -y) -> Roblox (x, y up, z; front = -z = LookVector).
    The same as the glTF exporter (x, z, -y) followed by the 3D Importer's half turn about Y."""
    v = np.asarray(v, float)
    return np.stack([-v[..., 0], v[..., 2], v[..., 1]], -1)


def studio_json(name, parts, info):
    out = dict(name=name, setup=info['setup'], parts=[])
    for p in parts:
        V = to_roblox(p['verts'])
        lo, hi = V.min(0), V.max(0)
        centre = (lo + hi) / 2
        Vc = V - centre
        tris = []
        for f in p['faces']:
            tris.append([f[0], f[1], f[2]]); tris.append([f[0], f[2], f[3]])
        uv = p['uvs'].copy(); uv[:, 1] = 1 - uv[:, 1]
        N = to_roblox(p['normals'])
        r, g, b, kind = PALETTE[p['key']][:4]
        out['parts'].append(dict(name=p['name'], key=p['key'], color=[r, g, b], kind=kind, studded=p['studded'] > 0,
                                 transparency=PALETTE[p['key']][4] if len(PALETTE[p['key']]) > 4 else 0,
                                 centre=[round(c, 4) for c in centre.tolist()], size=[round(s, 4) for s in (hi - lo).tolist()],
                                 v=[round(c, 4) for c in Vc.reshape(-1).tolist()], t=[i for t in tris for i in t],
                                 uv=[round(c, 4) for c in uv.reshape(-1).tolist()],
                                 n=[int(round(c)) if abs(c - round(c)) < 1e-6 else round(c, 4)   # a leaned sub-grid's
                                    for c in N.reshape(-1).tolist()]))                           # normals are not whole
    json.dump(out, open(os.path.join(OUT, 'studio', name + '.json'), 'w'))


def export_material():
    m = bpy.data.materials.new('PropStuds')
    m.use_nodes = True
    nt = m.node_tree
    bsdf = nt.nodes['Principled BSDF']
    tex = nt.nodes.new('ShaderNodeTexImage')
    tex.image = bpy.data.images.load(STUD_PNG, check_existing=True)
    nt.links.new(tex.outputs['Color'], bsdf.inputs['Base Color'])
    bsdf.inputs['Roughness'].default_value = 0.6
    return m


def export_glb(roots, path):
    mat = export_material()
    for root in roots:
        for ob in root.children:
            ob.data.materials.clear()
            ob.data.materials.append(mat)
            for attr in list(ob.data.color_attributes):
                ob.data.color_attributes.remove(attr)
    bpy.ops.object.select_all(action='DESELECT')
    for root in roots:
        root.select_set(True)
        for ob in root.children:
            ob.select_set(True)
    kw = dict(filepath=path, export_format='GLB', use_selection=True, export_apply=True, export_yup=True,
              export_texcoords=True, export_normals=True, export_materials='EXPORT', export_extras=False)
    errors = []
    for extra in (dict(export_vertex_color='NONE'), dict(export_colors=False), {}):
        try:
            bpy.ops.export_scene.gltf(**kw, **extra)
            break
        except TypeError as e:
            errors.append(str(e))
    assert os.path.exists(path), 'GLB export failed: ' + ' | '.join(errors)


# ------------------------------------------------------------------------------------------------------ main
reset()
sc, cam, ground = scene_setup()
col = bpy.data.collections.new('PropKit')
sc.collection.children.link(col)
results = {}
roots = []
x_cursor = 0.0
row_y = 0.0
for name in NAMES:
    lo0 = PROPS[name][1]
    width = lo0[0][1] - lo0[0][0]
    root, parts, info = build_prop(name, col)
    results[name] = (root, parts, info)
    roots.append(root)

# one view per prop, the others hidden
if '--no-render' not in flags:
    for name, (root, parts, info) in results.items():
        for other, (r2, _, _) in results.items():
            hide = other != name
            r2.hide_render = hide
            for ob in r2.children:
                ob.hide_render = hide
        lo, hi = info['lo'], info['hi']
        target = ((lo[0] + hi[0]) / 2, (lo[1] + hi[1]) / 2, (lo[2] + hi[2]) / 2)
        sky = info['setup'].get('sky')
        ground.hide_render = bool(sky)
        aim(cam, target, -35, 12 if sky else 24, frame_dist(lo, hi))
        render(os.path.join(OUT, 'render', name + '.png'))
    ground.hide_render = False

    # the lineup: every ground prop in a row by height, with a player-sized block
    ground_props = [n for n in results if not results[n][2]['setup'].get('sky')]
    ground_props.sort(key=lambda n: (results[n][2]['setup'].get('order', 0), results[n][2]['hi'][2]))   # a kit may fix the order
    x = 0.0
    placed = []
    for name in ground_props:
        root, parts, info = results[name]
        lo, hi = info['lo'], info['hi']
        x -= lo[0]
        root.location = (x, 0, 0)
        placed.append((name, x))
        x += hi[0] + 3
        root.hide_render = False
        for ob in root.children:
            ob.hide_render = False
    for name in results:
        if results[name][2]['setup'].get('sky'):
            for ob in results[name][0].children:
                ob.hide_render = True
    blk = bpy.data.objects.new('Player', bpy.data.meshes.new('Player'))
    bx = -3
    blk.data.from_pydata([(bx - 1, -0.5, 0), (bx + 1, -0.5, 0), (bx + 1, 0.5, 0), (bx - 1, 0.5, 0),
                          (bx - 1, -0.5, PLAYER), (bx + 1, -0.5, PLAYER), (bx + 1, 0.5, PLAYER), (bx - 1, 0.5, PLAYER)], [],
                         [(0, 1, 2, 3), (4, 7, 6, 5), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)])
    pm = bpy.data.materials.new('PlayerMat'); pm.use_nodes = True
    pm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (0.35, 0.35, 0.38, 1)
    blk.data.materials.append(pm)
    sc.collection.objects.link(blk)
    sc.render.resolution_x, sc.render.resolution_y = 2000, 640
    cam.data.type = 'ORTHO'
    span = x + 6
    cam.data.ortho_scale = span
    cam.location = (x / 2 - 3, -200, 9 + 200 * math.tan(math.radians(8)))
    cam.rotation_euler = (math.radians(90 - 8), 0, 0)
    render(os.path.join(OUT, 'render', 'lineup.png'))
    cam.data.type = 'PERSP'
    sc.render.resolution_x = sc.render.resolution_y = 640
    for name in results:
        results[name][0].location = (0, 0, 0)
    bpy.data.objects.remove(blk)

stats = {}
manifest = dict(note='World prop kit (art/world/props_stud). Blender axes in lo/hi; centre/size in Roblox axes.',
                kit=KIT, key=KITINFO['key'], name=KITINFO['name'], glb=KITINFO['glb'], stud_texture='StudOverlay.png', props={})
for name, (root, parts, info) in results.items():
    lo, hi = info['lo'], info['hi']
    manifest['props'][name] = dict(setup=info['setup'], lo=lo, hi=hi, parts=[])
    for p in parts:
        V = to_roblox(p['verts'])
        plo, phi = V.min(0), V.max(0)
        r, g, b, kind = PALETTE[p['key']][:4]
        manifest['props'][name]['parts'].append(dict(
            name=p['name'], key=p['key'], color=[r, g, b], kind=kind, tris=p['tris'], studded=p['studded'] > 0,
            transparency=PALETTE[p['key']][4] if len(PALETTE[p['key']]) > 4 else 0,
            centre=[round(c, 4) for c in ((plo + phi) / 2).tolist()], size=[round(c, 4) for c in (phi - plo).tolist()]))
    stats[name] = dict(tris=sum(p['tris'] for p in parts), parts=len(parts), smooth_for_size=info['partial'],
                       size=[round(h - l, 2) for l, h in zip(lo, hi)])
    if '--no-export' not in flags:
        studio_json(name, parts, info)
json.dump(manifest, open(os.path.join(OUT, 'manifest.json'), 'w'), indent=1)
json.dump(stats, open(os.path.join(OUT, 'stats.json'), 'w'), indent=1)

if '--no-export' not in flags:
    # lay the props out in rows so the import is easy to look at; the setup script finds each prop by its parts
    x = y = 0.0
    row_h = 0.0
    for name, (root, parts, info) in results.items():
        lo, hi = info['lo'], info['hi']
        w = hi[0] - lo[0]
        if x + w > 140:
            x = 0.0; y += row_h + 6; row_h = 0.0
        root.location = (x - lo[0], y - lo[1], 0)
        x += w + 6
        row_h = max(row_h, hi[1] - lo[1])
    export_glb(roots, os.path.join(OUT, KITINFO['glb']))
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, KITINFO['glb'].replace('.glb', '.blend')))

print('BUILD_OK', len(results), 'props', sum(s['tris'] for s in stats.values()), 'tris', 'out=' + OUT)
