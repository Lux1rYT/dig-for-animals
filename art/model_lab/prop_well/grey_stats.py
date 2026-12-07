"""Grey-value proof, step 2 (plain Python + PIL): the grey value of each part in review/hero_grey.png, read through
measure_grey.py's ID mask (edge pixels dropped: a pixel counts only if its 3x3 neighbours carry the same id).

  py -B grey_stats.py <out dir>

Prints, per group: median, 10th-90th percentile, pixel count, and the median of each face direction the hero view
sees (top, front -Y, left -X).
"""
import json
import os
import sys
import numpy as np
from PIL import Image

out = sys.argv[1]
R = os.path.join(out, 'review')
legend = {int(k): v for k, v in json.load(open(os.path.join(R, 'hero_mask.json'))).items()}
mask = np.asarray(Image.open(os.path.join(R, 'hero_mask.png')).convert('RGB')).astype(int)
grey = np.asarray(Image.open(os.path.join(R, 'hero_grey.png')).convert('L')).astype(int)
ids = np.zeros(mask.shape[:2], int)
for i, v in legend.items():
    ids[(np.abs(mask - np.array(v['rgb'])) <= 8).all(-1)] = i
ok = ids > 0
for dy in (-1, 0, 1):
    for dx in (-1, 0, 1):
        ok &= np.roll(np.roll(ids, dy, 0), dx, 1) == ids
groups = []
for v in legend.values():
    if v['group'] not in groups:
        groups.append(v['group'])
rows = {}
for gname in ['ring', 'water', 'posts', 'roof', 'bucket', 'rope']:
    if gname not in groups:
        continue
    sel = ok & np.isin(ids, [i for i, v in legend.items() if v['group'] == gname])
    px = grey[sel]
    if not px.size:
        continue
    faces = {}
    for i, v in legend.items():
        if v['group'] == gname:
            f = grey[ok & (ids == i)]
            if f.size >= 20:
                faces[v['face']] = int(np.median(f))
    rows[gname] = dict(median=int(np.median(px)), p10=int(np.percentile(px, 10)), p90=int(np.percentile(px, 90)), pixels=int(px.size), faces=faces)
    print('%-7s median %3d  p10-p90 %3d-%3d  pixels %6d  faces %s' % (gname, rows[gname]['median'], rows[gname]['p10'],
                                                                     rows[gname]['p90'], px.size, faces))
bg = grey[ids == 0]
print('background (ground) median %d' % int(np.median(bg)))
json.dump(rows, open(os.path.join(R, 'hero_grey_values.json'), 'w'), indent=1)
