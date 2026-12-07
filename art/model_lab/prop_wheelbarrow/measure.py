"""Plain Python: triangles per colour, size, loose pieces and a side silhouette of the lab prop, before any Blender
run. Reads the stud prop kit (read only, no bytecode written there).  py measure.py"""
import os
import sys
sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
KIT = os.path.normpath(os.path.join(HERE, '..', '..', 'world', 'props_stud'))
sys.path[:0] = [KIT, HERE]
import numpy as np
from voxkit import Grid
import lab_props as L

for name, (fn, (x, y, z), setup) in L.PROPS.items():
    g = Grid(x, y, z)
    fn(g)
    quads, partial = g.quads()
    pieces, floating = g.floating()
    lo, hi = g.bounds()
    per = {k: 2 * len(v) for k, v in quads.items() if v}
    studded = {k: sum(1 for q in v if q[3]) for k, v in quads.items() if v}
    print(name, 'tris', sum(per.values()), per, 'studded quads', studded, 'smooth-for-size', partial)
    print(' size', (hi - lo).tolist(), 'lo', lo.tolist(), 'hi', hi.tolist(), 'pieces', pieces, 'floating cells', floating)
    print(' unknown colours', [k for k in g.names if k not in L.PALETTE])
    occ = g.key > 0
    cells = {nm: int((g.key == i + 1).sum()) for i, nm in enumerate(g.names)}
    print(' cells per colour', cells, 'ground cells', int(occ[:, :, 0].sum()))
    side = occ.any(axis=0)          # (y, z)
    for k in range(side.shape[1] - 1, -1, -1):
        print('  ' + ''.join('#' if side[j, k] else '.' for j in range(side.shape[0])))
    front = occ.any(axis=1)         # (x, z)
    print()
    for k in range(front.shape[1] - 1, -1, -1):
        print('  ' + ''.join('#' if front[i, k] else '.' for i in range(front.shape[0])))
