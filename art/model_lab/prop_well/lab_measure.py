"""Plain Python measurements for the report: py lab_measure.py [out dir]
  1. each part's share of the picture (front, and the 3/4 game view: yaw -35, 24 degrees down), nearest part wins
  2. the see-through window in the black silhouette (holes inside the outline), in square studs
  3. the smallest box edge of every colour's pieces
  4. the exported GLB: every triangle's winding against its stored normal, and which way the shaft's wall faces
"""
import json, math, os, struct, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE); sys.path.insert(0, os.path.join(HERE, '..', '..', 'world', 'props_stud'))
import numpy as np
from voxkit import Grid
import lab_props as L

fn, (bx, by, bz), setup = L.PROPS['Well']
g = Grid(bx, by, bz); fn(g)
GROUP = {'stone': 'ring', 'stoneDark': 'ring', 'water': 'water', 'woodDark': None, 'roofRed': 'roof', 'rope': 'bucket+rope'}
names = np.array(['-'] + g.names)
occ = g.key > 0
grp = np.empty(g.key.shape, object)
for nm in g.names:
    grp[g.key == g.k(nm)] = GROUP[nm]
wood = g.key == g.k('woodDark')
grp[wood & (np.abs(g.X) > 2)] = 'posts'
grp[wood & (np.abs(g.X) < 2)] = 'bucket+rope'
groups = ['ring', 'water', 'posts', 'roof', 'bucket+rope']
gid = np.zeros(g.key.shape, int)
for i, k in enumerate(groups):
    gid[grp == k] = i + 1
print('solid volume (cubic studs):', {k: float((gid == i + 1).sum()) / 8 for i, k in enumerate(groups)})

sub = np.array([-0.1875, -0.0625, 0.0625, 0.1875])
P = np.stack([g.X[occ], g.Y[occ], g.Z[occ]], 1)
ids = gid[occ]
off = np.stack(np.meshgrid(sub, sub, sub, indexing='ij'), -1).reshape(-1, 3)
pts = (P[:, None, :] + off[None]).reshape(-1, 3)
pid = np.repeat(ids, len(off))
PX = 0.125
for label, yaw, pitch in (('front', 0, 0), ('3/4 game view', -35, 24)):
    y, p = math.radians(yaw), math.radians(pitch)
    d = np.array([math.sin(y) * math.cos(p), -math.cos(y) * math.cos(p), math.sin(p)])     # towards the camera
    right = np.array([math.cos(y), math.sin(y), 0.0])
    up = np.cross(d, right) * -1
    u = pts @ right; v = pts @ up; depth = pts @ d
    iu = np.floor((u - u.min()) / PX).astype(int); iv = np.floor((v - v.min()) / PX).astype(int)
    W, H = iu.max() + 1, iv.max() + 1
    order = np.argsort(depth)                    # far first, near overwrites
    img = np.zeros((W, H), int)
    img[iu[order], iv[order]] = pid[order]
    tot = (img > 0).sum()
    share = {k: round(100 * (img == i + 1).sum() / tot, 1) for i, k in enumerate(groups)}
    # holes: empty pixels not connected to the picture's border
    empty = img == 0
    seen = np.zeros_like(empty)
    stack = [(a, b) for a in range(W) for b in (0, H - 1)] + [(a, b) for b in range(H) for a in (0, W - 1)]
    while stack:
        a, b = stack.pop()
        if 0 <= a < W and 0 <= b < H and empty[a, b] and not seen[a, b]:
            seen[a, b] = True
            stack += [(a + 1, b), (a - 1, b), (a, b + 1), (a, b - 1)]
    holes = (empty & ~seen).sum() * PX * PX
    print(f'{label}: filled {tot * PX * PX:.1f} sq studs, share % {share}, see-through window {holes:.2f} sq studs')

# smallest box edge per colour (runs of cells along each axis)
for nm in g.names:
    M = g.key == g.k(nm)
    best = 99
    for ax in range(3):
        A = np.moveaxis(M, ax, 0)
        run = np.zeros(A.shape[1:], int); mn = 99
        for i in range(A.shape[0]):
            ended = (~A[i]) & (run > 0)
            if ended.any():
                mn = min(mn, run[ended].min())
            run = np.where(A[i], run + 1, 0)
        if (run > 0).any():
            mn = min(mn, run[run > 0].min())
        best = min(best, mn)
    print(f'smallest run of {nm}: {best * 0.5} studs')

out = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, 'out')
data = open(os.path.join(out, L.KEY + '.glb'), 'rb').read()
off0 = 12; chunks = []
while off0 < len(data):
    n, t = struct.unpack_from('<II', data, off0); chunks.append(data[off0 + 8: off0 + 8 + n]); off0 += 8 + n
gl = json.loads(chunks[0]); B = chunks[1]


def acc(i):
    a = gl['accessors'][i]; bv = gl['bufferViews'][a['bufferView']]
    comp = {5126: 'f4', 5123: 'u2', 5125: 'u4', 5121: 'u1'}[a['componentType']]
    n = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3}[a['type']]
    arr = np.frombuffer(B, comp, a['count'] * n, bv.get('byteOffset', 0) + a.get('byteOffset', 0))
    return arr.reshape(-1, n) if n > 1 else arr


bad = 0; total = 0; shaft = [0, 0]
for node in gl['nodes']:
    if 'mesh' not in node:
        continue
    for prim in gl['meshes'][node['mesh']]['primitives']:
        V = acc(prim['attributes']['POSITION']).astype(float); N = acc(prim['attributes']['NORMAL']).astype(float)
        I = acc(prim['indices']).astype(int).reshape(-1, 3)
        fn_ = np.cross(V[I[:, 1]] - V[I[:, 0]], V[I[:, 2]] - V[I[:, 0]])
        dots = (fn_ * N[I[:, 0]]).sum(1)
        bad += int((dots <= 0).sum()); total += len(I)
        if node['name'] == 'Well_stone':                       # glTF axes: y up; mesh positions are local to the prop
            c = V[I].mean(1)
            m = (c[:, 1] > 2.5) & (np.abs(fn_[:, 1]) < 1e-6) & (np.hypot(c[:, 0], c[:, 2]) < 2.6)
            inward = ((fn_[m][:, [0, 2]] * c[m][:, [0, 2]]).sum(1) < 0)
            shaft = [int(inward.sum()), int(m.sum())]
print(f'GLB winding: {bad} of {total} triangles wound against their normal; shaft wall above the water: {shaft[0]} of {shaft[1]} triangles face the shaft')
