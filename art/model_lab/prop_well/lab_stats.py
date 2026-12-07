"""Plain Python: the well's triangles per colour, size, loose pieces, smallest box. py lab_stats.py"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
KIT = os.path.join(HERE, '..', '..', 'world', 'props_stud')
sys.path.insert(0, HERE); sys.path.insert(0, KIT)
import numpy as np
from voxkit import Grid
import lab_props as L
for name, (fn, (x, y, z), setup) in L.PROPS.items():
    g = Grid(x, y, z); fn(g)
    quads, partial = g.quads()
    lo, hi = g.bounds()
    tot = 0
    for k, qs in quads.items():
        st = sum(q[3] for q in qs)
        print(f'  {name}_{k}: {2 * len(qs)} tris, {st} of {len(qs)} faces studded, cells {(g.key == g.k(k)).sum()}')
        tot += 2 * len(qs)
    print(name, 'tris', tot, 'colours', len([k for k in quads if quads[k]]), 'size', (hi - lo).tolist(), 'lo', lo.tolist(),
          'pieces/floating cells', g.floating(setup.get('float', ())), 'smooth-for-size faces', partial)
