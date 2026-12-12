"""Rule 11 measured: how much of a prop's drop-view outline is an anchor colour.

  blender -b --factory-startup --python biome_v2/anchor_check.py -- <ABSOLUTE out dir> --kits=b01v2 --names=A,B,C
      [--biome=N | --deck=r,g,b] [--min-share=0.25] [--min-dl=0.15]

Rule 11 (research note, PLAN_b01.md): an anchor colour along 25% or more of the drop-view outline, at least 0.15
Oklab L from the deck. This renders the drop view (yaw 180, 37.6 degrees down, the framing of views.py) with every
colour key as one flat ID colour (emission, no light, no anti-aliasing, no stud overlay), takes the outline as the
prop's pixels that touch the empty background (4-neighbour), and counts the outline pixels whose key is at least
--min-dl Oklab L from the deck. The deck is the biome's ground (biomes.light(N)['ground']; capCalm for biome 1).
Prints one line per prop, the keys on the outline with their share and Oklab L, and ANCHOR OK / ANCHOR FAIL.
A requested name missing from a kit is a failure (ANCHOR FAIL ... MISSING), and so is a run that measures nothing;
any failure exits Blender with code 1 (fix for Codex inspection finding B01-R3, 2026-12-07).
Writes <out>/anchor/<name>__<kit>.png, the outline painted green (anchor) or red (not), for a look.
Added 2026-12-07 after the Codex inspection of the biome 1 sample (finding B01-R1: rule 11 was estimated, not measured).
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


def flag(name, default=None):
    return next((a.split('=', 1)[1] for a in flags if a.startswith(f'--{name}=')), default)


KITS = flag('kits').split(',')
NAMES = flag('names').split(',')
MIN_SHARE = float(flag('min-share', '0.25'))
MIN_DL = float(flag('min-dl', '0.15'))
DECK = (194, 237, 220)                      # biome 5's deck by default, as views.py
if flag('biome'):
    from biome_v2 import biomes
    DECK = tuple(biomes.light(int(flag('biome')))['ground'])
if flag('deck'):
    DECK = tuple(int(v) for v in flag('deck').split(','))
RES = 720
os.makedirs(os.path.join(OUT, 'anchor'), exist_ok=True)


def oklab_l(rgb):
    c = np.array(rgb[:3], float) / 255.0
    c = np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
    l = 0.4122214708 * c[0] + 0.5363325363 * c[1] + 0.0514459929 * c[2]
    m = 0.2119034982 * c[0] + 0.6806995451 * c[1] + 0.1073969566 * c[2]
    s = 0.0883024619 * c[0] + 0.2817188376 * c[1] + 0.6299787005 * c[2]
    l_, m_, s_ = np.cbrt(l), np.cbrt(m), np.cbrt(s)
    return float(0.2104542553 * l_ + 0.7936177850 * m_ - 0.0040720468 * s_)


DECK_L = oklab_l(DECK)


def id_colour(i):
    """key i -> an sRGB red value 10 * (i + 1); green and blue 0; the background is white"""
    return (float(srgb_to_linear(np.array([10.0 * (i + 1)]))[0]), 0.0, 0.0, 1.0)


def scene():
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
    sc.render.resolution_x = sc.render.resolution_y = RES
    sc.render.filter_size = 0.0
    try:
        sc.eevee.taa_render_samples = 1
    except AttributeError:
        pass
    sc.render.film_transparent = False
    sc.render.image_settings.file_format = 'PNG'
    sc.render.image_settings.color_mode = 'RGB'
    sc.render.image_settings.color_depth = '8'
    w = bpy.data.worlds.new('Sky'); sc.world = w; w.use_nodes = True
    bg = w.node_tree.nodes['Background']
    bg.inputs['Color'].default_value = (1, 1, 1, 1)
    bg.inputs['Strength'].default_value = 1.0
    cam = bpy.data.objects.new('Cam', bpy.data.cameras.new('Cam'))
    cam.data.lens = 50
    cam.data.clip_end = 3000
    sc.collection.objects.link(cam)
    sc.camera = cam
    return sc, cam


def build(kit, name):
    mods, P = kits.get(kit)[0], kits.get(kit)[1]
    fn, (x, y, z), _ = mods[name]
    g = Grid(x, y, z)
    fn(g)
    quads, _ = g.quads()
    keys = [k for k, qs in quads.items() if qs]
    for i, key in enumerate(keys):
        verts, faces = [], []
        for corners, normal, uv, st in quads[key]:
            b = len(verts)
            verts.extend(corners.tolist())
            faces.append((b, b + 1, b + 2, b + 3))
        me = bpy.data.meshes.new(f'{name}_{key}')
        me.from_pydata(verts, [], faces)
        me.update()
        m = bpy.data.materials.new(f'id_{key}')
        m.use_nodes = True
        nt = m.node_tree
        out = nt.nodes['Material Output']
        em = nt.nodes.new('ShaderNodeEmission')
        em.inputs['Color'].default_value = id_colour(i)
        em.inputs['Strength'].default_value = 1.0
        nt.links.new(em.outputs['Emission'], out.inputs['Surface'])
        me.materials.append(m)
        ob = bpy.data.objects.new(f'{name}_{key}', me)
        bpy.context.scene.collection.objects.link(ob)
    lo, hi = g.bounds()
    return keys, P, np.array(lo), np.array(hi)


def measure(path, keys, P):
    img = bpy.data.images.load(path)
    px = np.array(img.pixels[:], float).reshape(RES, RES, img.channels)[::-1]
    bpy.data.images.remove(img)
    r8 = np.round(px[:, :, 0] * 255.0)
    bgm = (px[:, :, 1] > 0.5) & (px[:, :, 2] > 0.5)            # white background (props are pure red IDs)
    idx = np.clip(np.round(r8 / 10.0).astype(int) - 1, 0, len(keys) - 1)
    pad = np.pad(bgm, 1, constant_values=True)
    touch = pad[:-2, 1:-1] | pad[2:, 1:-1] | pad[1:-1, :-2] | pad[1:-1, 2:]
    edge = (~bgm) & touch
    count = {}
    for i in idx[edge]:
        count[keys[i]] = count.get(keys[i], 0) + 1
    total = int(edge.sum())
    lum = {k: oklab_l(P[k]) for k in keys}
    anchor = {k for k in keys if abs(lum[k] - DECK_L) >= MIN_DL}
    share = sum(v for k, v in count.items() if k in anchor) / max(total, 1)
    look = np.ones((RES, RES, 3)) * 0.92
    look[~bgm] = 0.75
    isa = np.vectorize(lambda i: keys[i] in anchor)(idx) if len(keys) else np.zeros_like(edge)
    look[edge & isa] = (0.1, 0.7, 0.2)
    look[edge & ~isa] = (0.9, 0.15, 0.15)
    return share, total, count, lum, anchor, look


def save_look(look, path):
    im = bpy.data.images.new('look', RES, RES)
    rgba = np.concatenate([look[::-1], np.ones((RES, RES, 1))], axis=2)
    im.pixels.foreach_set(rgba.astype(np.float32).ravel())
    im.filepath_raw = path
    im.file_format = 'PNG'
    im.save()
    bpy.data.images.remove(im)


fails = 0
measured = 0
for name in NAMES:
    for k in KITS:
        mods = kits.get(k)[0]
        if name not in mods:
            print(f'ANCHOR FAIL {name} [{k}] MISSING: no prop of that name in the kit')
            fails += 1
            continue
        sc, cam = scene()
        keys, P, lo, hi = build(k, name)
        assert len(keys) < 25, 'more keys than ID colours'
        centre = Vector(((lo + hi) / 2).tolist())
        radius = float(np.linalg.norm(hi - lo)) / 2
        dist = radius / math.sin(math.radians(39.6) / 2) * 1.05
        yaw, pitch = 180, 37.6
        d = Vector((math.sin(math.radians(yaw)) * math.cos(math.radians(pitch)),
                    -math.cos(math.radians(yaw)) * math.cos(math.radians(pitch)),
                    math.sin(math.radians(pitch))))
        cam.location = centre + d * dist
        cam.rotation_euler = (centre - cam.location).to_track_quat('-Z', 'Y').to_euler()
        tag = os.path.splitext(os.path.basename(k[5:]))[0] if k.startswith('file:') else k
        idpath = os.path.join(OUT, 'anchor', f'{name}__{tag}__id.png')
        sc.render.filepath = idpath
        bpy.ops.render.render(write_still=True)
        share, total, count, lum, anchor, look = measure(idpath, keys, P)
        save_look(look, os.path.join(OUT, 'anchor', f'{name}__{tag}.png'))
        measured += 1
        ok = share >= MIN_SHARE
        fails += 0 if ok else 1
        print(f'ANCHOR {"OK" if ok else "FAIL"} {name} [{tag}] {share * 100:.1f}% of {total} outline px '
              f'(need {MIN_SHARE * 100:.0f}%, |dL| >= {MIN_DL} from deck {DECK} L {DECK_L:.3f})')
        for key, v in sorted(count.items(), key=lambda kv: -kv[1]):
            print(f'    {key:14s} {v / max(total, 1) * 100:5.1f}%  L {lum[key]:.3f}  dL {lum[key] - DECK_L:+.3f}'
                  f'{"  anchor" if key in anchor else ""}')
if measured == 0:
    print('ANCHOR FAIL nothing measured')
    fails += 1
print('ANCHOR_DONE', 'measured', measured, 'fails', fails)
if fails:
    sys.exit(1)
