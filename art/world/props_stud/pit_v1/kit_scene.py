"""The pit kit in place: today's part dressing and the mesh kit on all six plots and the 18 other walls, from the world
chat's two cameras (MESH_SPEC.md: Plot 1's spawn view and its pit-edge view), for the master chat to show Max.

  blender -b --factory-startup --python-exit-code 1 --python pit_v1/kit_scene.py -- <ABSOLUTE out dir>

Writes <out>/{parts,mesh}_{spawn,pitedge,close}.png. It reuses the stand-in world of sample_scene.py (its helpers are read
from that file up to its render loop), with the spec's heights: the lip's top 1.0 above the rim top and 2 deep, the
floor 9 below the rim top (y -8). Scene frame: Blender x along Plot 1's rim (PitDressing's +x), -y out along Plot 1's
path, z = 0 on the rim top (world y 0.5). The wall spills' sizes cycle wide, medium, narrow round the pit (the swap
picks them per side; this is a stand-in for the look, not the layout)."""
import math
import os
import sys

HERE_PIT = os.path.dirname(os.path.abspath(__file__))
_src = open(os.path.join(HERE_PIT, 'sample_scene.py'), encoding='utf-8').read()
exec(compile(_src[:_src.index('CAMS = {')], os.path.join(HERE_PIT, 'sample_scene.py'), 'exec'))   # noqa: S102

DEPTH = 8.5           # the floor at world y -8
LIP_UP, LIP_W = 1.0, 2.0
RZ = Matrix.Rotation(math.pi, 4, 'Z')


def world_kit(coll):
    """sample_scene.world with the spec's lip and floor"""
    n = 24
    half = math.radians(180 / n)
    ring_in = APOTHEM / math.cos(half)
    ring_out = (APOTHEM + RIM_W) / math.cos(half)
    li = (APOTHEM + LIP_W) / math.cos(half)
    up = Vector((0, 0, LIP_UP))
    for i in range(n):
        a0 = math.radians(-90 + i * 360 / n) - half
        a1 = a0 + 2 * half
        c0, c1 = Vector((math.cos(a0), math.sin(a0), 0)), Vector((math.cos(a1), math.sin(a1), 0))
        rgb = COL['plankA'] if i % 2 == 0 else COL['plankB']
        mesh_obj(f'Rim{i}', [c0 * li, c1 * li, c1 * ring_out, c0 * ring_out], [(0, 1, 2, 3)], flat_mat(f'rim{i % 2}', rgb), coll)
        lo = Vector((0, 0, -DEPTH))
        mesh_obj(f'Wall{i}', [c0 * ring_in + lo, c1 * ring_in + lo, c1 * ring_in, c0 * ring_in], [(0, 1, 2, 3)], flat_mat('wall', COL['wall']), coll)
        mesh_obj(f'Lip{i}', [c0 * ring_in + up, c1 * ring_in + up, c1 * li + up, c0 * li + up], [(0, 1, 2, 3)], flat_mat('lip', COL['lip']), coll)
        mesh_obj(f'LipFace{i}', [c0 * ring_in, c1 * ring_in, c1 * ring_in + up, c0 * ring_in + up], [(0, 1, 2, 3)], flat_mat('lip', COL['lip']), coll)
        mesh_obj(f'LipBack{i}', [c1 * li, c0 * li, c0 * li + up, c1 * li + up], [(0, 1, 2, 3)], flat_mat('lip', COL['lip']), coll)
    fl = [Vector((math.cos(math.radians(-90 + i * 15) - half), math.sin(math.radians(-90 + i * 15) - half), 0)) * ring_in + Vector((0, 0, -DEPTH)) for i in range(n)]
    mesh_obj('Floor', fl, [tuple(range(n))], flat_mat('floor', COL['floor']), coll)
    far = 700 / math.cos(half)
    for i in range(n):
        a0 = math.radians(-90 + i * 360 / n) - half
        a1 = a0 + 2 * half
        c0, c1 = Vector((math.cos(a0), math.sin(a0), 0)), Vector((math.cos(a1), math.sin(a1), 0))
        mesh_obj(f'Grass{i}', [Vector((c0.x * ring_out, c0.y * ring_out, -0.05)), Vector((c1.x * ring_out, c1.y * ring_out, -0.05)),
                               Vector((c1.x * far, c1.y * far, -0.05)), Vector((c0.x * far, c0.y * far, -0.05))], [(0, 1, 2, 3)],
                 flat_mat('grass', COL['grass']), coll)
    mesh_obj('Path', [(-4, -APOTHEM - RIM_W, 0.02), (4, -APOTHEM - RIM_W, 0.02), (4, -150, 0.02), (-4, -150, 0.02)], [(0, 1, 2, 3)], flat_mat('sand', COL['sand']), coll)
    mesh_obj('Stripe', [(-1, -APOTHEM - 1, 0.04), (1, -APOTHEM - 1, 0.04), (1, -150, 0.04), (-1, -150, 0.04)], [(0, 1, 2, 3)], flat_mat('stripe', COL['stripe']), coll)


PLOTS = [((k - 1) * 60.0, 1 if k <= 3 else -1) for k in range(1, 7)]      # (angle from Plot 1, mast side s)
AT = dict(heapBig=(-6.2, 71.0), heapSmall=(7.6, 68.3), hole=(-14.0, 76.5))
WALL_SPILL = [[(-5.5, 3.4, 3.5), (-1.2, 3.0, 5.0), (2.6, 3.6, 3.0), (6.2, 2.4, 4.2)],
              [(-6.2, 2.6, 4.5), (-2.8, 3.2, 2.8), (1.0, 3.4, 4.8), (5.4, 3.0, 2.6)],
              [(-4.8, 4.0, 3.0), (-0.4, 2.8, 4.4), (3.6, 3.8, 3.4)]]
LUMPS = [(-2.6, (2.6, 0.8, 1.8)), (3.4, (2.2, 0.7, 1.6))]
WALL_SIDES = [j for j in range(24) if j % 4]


def base(plot_deg, s, da, r, z=0.0):
    return at_angle(-(plot_deg + da * s), r, z)


# ------------------------------------------------------------------------------------------------ today's parts
def parts(coll):
    for plot_deg, s in PLOTS:
        b = base(plot_deg, s, *AT['heapBig'])
        blocks(coll, b, HEAP_BIG, s)
        tip = b @ Matrix.Translation(rbx(1.0 * s, 5.6, 0.2)) @ Matrix.Rotation(math.radians(8), 4, 'X') @ Matrix.Rotation(math.radians(20 * s), 4, 'Y')
        cube('ShovelBlade', (2.2, 0.35, 2.2), tip @ Matrix.Translation((0, 0, 0.6)), COL['steel'], coll)
        cube('ShovelHandle', (0.6, 0.6, 7), tip @ Matrix.Translation((0, 0, 4.8)), COL['wood'], coll)
        cube('ShovelGrip', (1.9, 0.5, 0.5), tip @ Matrix.Translation((0, 0, 8.3)), COL['wood'], coll)
        blocks(coll, base(plot_deg, s, *AT['heapSmall']), HEAP_SMALL, s)
        hb = base(plot_deg, s, *AT['hole'])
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
        cube('Spoil', rbx_size(2.2, 0.9, 1.8), hb @ Matrix.Translation(rbx(3.8 * s, 0.45, 0.8)) @ Matrix.Rotation(math.radians(15 * s), 4, 'Z'), COL['dirt2'], coll)
        for k, (u, w, d) in enumerate(SPILL, start=1):
            m = base(plot_deg, s, 0, APOTHEM - 0.05, LIP_UP + 0.1 - d / 2) @ Matrix.Translation((u * s, 0, 0))
            cube(f'Spill.{k}', (w, 0.9, d), m, COL['spillB'] if k % 2 == 0 else COL['spillA'], coll)
        for u, size in LUMPS:
            m = base(plot_deg, s, 0, APOTHEM + 1.0, LIP_UP + size[1] / 2) @ Matrix.Translation((u * s, 0, 0))
            cube('Lump', rbx_size(*size), m, COL['spillA'], coll)
    for n, j in enumerate(WALL_SIDES):
        for i, (u, w, d) in enumerate(WALL_SPILL[n % 3]):
            m = at_angle(-j * 15, APOTHEM - 0.05, LIP_UP + 0.1 - d / 2) @ Matrix.Translation((u, 0, 0))
            cube(f'WallSlab.{n}.{i}', (w, 0.9, d), m, COL['spillB'] if (i + n) % 2 == 0 else COL['spillA'], coll)


# ------------------------------------------------------------------------------------------------ the mesh kit
_meshes = {}


def kit_meshes(name):
    """the piece's meshes, one per colour, built as build.prop_quads builds them (made once, then shared)"""
    if name in _meshes:
        return _meshes[name]
    piece, _ = pit_v1.PIECES[name]
    quads = {}
    for f, b, M in piece.subs:
        g = Grid(*b)
        f(g)
        q, _ = g.quads()
        L, t = (np.eye(3), np.zeros(3)) if M is None else (np.asarray(M)[:3, :3], np.asarray(M)[:3, 3])
        for key, qs in q.items():
            quads.setdefault(key, []).extend((c @ L.T + t, uv) for c, _, uv, _ in qs)
    out = []
    for key, qs in quads.items():
        if not qs:
            continue
        verts, faces, uvs = [], [], []
        for corners, uv in qs:
            b0 = len(verts)
            verts.extend(corners.tolist())
            faces.append((b0, b0 + 1, b0 + 2, b0 + 3))
            uvs.extend(uv.tolist())
        me = bpy.data.meshes.new(f'{name}_{key}')
        me.from_pydata(verts, [], faces)
        me.update()
        uvl = me.uv_layers.new(name='UVMap')
        uvl.data.foreach_set('uv', [c for uv in uvs for c in uv])
        me.materials.append(stud_mat(key, pit_v1.COLOURS[key][:3]))
        out.append(me)
    _meshes[name] = out
    return out


def place(coll, name, matrix):
    for me in kit_meshes(name):
        ob = bpy.data.objects.new(me.name, me)
        coll.objects.link(ob)
        ob.matrix_world = matrix


def meshes(coll):
    piv = dict(heapBig=pit_v1.HEAP_BIG_PIVOT, heapSmall=pit_v1.HEAP_SMALL_PIVOT, hole=pit_v1.HOLE_PIVOT)
    names = dict(heapBig='PitHeapBig', heapSmall='PitHeapSmall', hole='PitHole')
    for plot_deg, s in PLOTS:
        for k, (px, pz) in piv.items():
            frame = base(plot_deg, s, *AT[k]) @ Matrix.Translation(rbx(-px * s, 0, -pz)) @ RZ
            place(coll, names[k], frame)
        place(coll, 'PitSpill', base(plot_deg, s, 0, APOTHEM + 0.7, -5.4) @ RZ)
    sizes = ('Wide', 'Medium', 'Narrow')
    for n, j in enumerate(WALL_SIDES):
        size = sizes[n % 3]
        h = pit_v1.WALL_SLABS[size.lower()][1]
        place(coll, 'PitWallSpill' + size, at_angle(-j * 15, APOTHEM, LIP_UP - h) @ RZ)


# MESH_SPEC's cameras, from world axes into the scene's (Plot 1 at world angle -60)
def to_scene(p):
    t = math.radians(-60)
    x, y, z = p
    along = x * math.sin(t) - z * math.cos(t)
    out = x * math.cos(t) + z * math.sin(t)
    return (along, -out, y - 0.5)


KIT_CAMS = {'spawn': ((66.5, 12, -115.2), (0, -6, 0)), 'pitedge': ((30, 9, -56), (-25, -5, 40))}
SCENE_CAMS = {'close': ((-1.5, -90, 7.0), (2.5, 0, -6))}     # the sample's close view, on Plot 1's path near the rim

for version in ('parts', 'mesh'):
    sc, cam = setup()
    _meshes.clear()
    coll = bpy.data.collections.new('Scene'); sc.collection.children.link(coll)
    world_kit(coll)
    (parts if version == 'parts' else meshes)(coll)
    for view, (eye, target) in KIT_CAMS.items():
        look(cam, to_scene(eye), to_scene(target))
        sc.render.filepath = os.path.join(OUT, f'{version}_{view}.png')
        bpy.ops.render.render(write_still=True)
    for view, (eye, target) in SCENE_CAMS.items():
        look(cam, eye, target)
        sc.render.filepath = os.path.join(OUT, f'{version}_{view}.png')
        bpy.ops.render.render(write_still=True)
print('[pit kit scene] done')
