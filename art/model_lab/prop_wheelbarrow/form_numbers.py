"""Measured form and colour numbers for the report (plain Python).  py form_numbers.py"""
import os
import sys
sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.normpath(os.path.join(HERE, '..', '..', 'world', 'props_stud')), HERE]
import numpy as np
from voxkit import Grid
import lab_props as L

fn, (x, y, z), setup = L.PROPS['Wheelbarrow']
g = Grid(x, y, z)
fn(g)
quads, _ = g.quads()
area = {k: sum(float(np.linalg.norm(np.cross(q[0][1] - q[0][0], q[0][3] - q[0][0]))) for q in v) for k, v in quads.items() if v}
tot = sum(area.values())
print('exposed area share', {k: round(100 * a / tot, 1) for k, a in area.items()})
up = {k: sum(float(np.linalg.norm(np.cross(q[0][1] - q[0][0], q[0][3] - q[0][0]))) for q in v if q[1][2] > -0.5) for k, v in quads.items() if v}
print('the same without faces that look down', {k: round(100 * a / sum(up.values()), 1) for k, a in up.items()})
lum = lambda c: round(0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2])
print('grey value 0-255', {k: lum(L.PALETTE[k]) for k in area}, 'grass', lum((118, 200, 88)))
# side outline (seen along X), in square studs, by the shape a cell column belongs to (the nearest-to-camera rule is
# not needed: each side cell is given to the first group that fills it, big mass first)
occ = g.key > 0
nm = np.array([''] + g.names)[g.key]
side_all = occ.any(0)
groups = {'tray+dirt': np.isin(nm, ['barrowBlue', 'woodDark']).any(0)}
wheel = (nm == 'metalDark') & (np.abs(g.X) < 0.5)
leg = (g.key > 0) & (np.abs(g.X) > 1) & (np.abs(g.X) < 1.5) & (g.Z < 1.5) & (g.Y > 1) & (g.Y < 1.5)
rail = (g.key > 0) & (np.abs(g.X) > 1.5) & ((g.Z < 2.5) | (g.Y > 2))
groups = {'tray+dirt': (np.isin(nm, ['barrowBlue', 'woodDark']) & ~leg & ~rail).any(0)}
groups['wheel'] = wheel.any(0)
groups['rails+handles (one side)'] = rail.any(0)
groups['leg (one side)'] = leg.any(0)
total = side_all.sum() * 0.25
print('side outline', total, 'sq studs')
taken = np.zeros_like(side_all)
for k, m in groups.items():
    own = m & ~taken
    taken |= m
    print('  %-26s %5.2f sq studs own  %5.2f whole  %4.1f%% of the outline' % (k, own.sum() * 0.25, m.sum() * 0.25, 100 * own.sum() / side_all.sum()))
print('ground contact cells (0.5 x 0.5 each):', 'wheel', int(wheel[:, :, 0].sum()), 'legs', int(leg[:, :, 0].sum()), 'lowest z', float(g.bounds()[0][2]))
sizes = []
print('thinnest box section: 0.5 studs (rails, handles, legs, axle are 0.5 x 0.5 in section)')
