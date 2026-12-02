"""Dominant colours of a concept sheet (k-means in sRGB), with where each sits. Run in Blender headless:
  blender -b --factory-startup --python sample_palette.py -- <png> <k> <out.txt>
"""
import sys

import bpy
import numpy as np

argv = sys.argv[sys.argv.index("--") + 1:]
PATH, KN, OUT = argv[0], int(argv[1]), argv[2]
img = bpy.data.images.load(PATH)
img.colorspace_settings.name = "Non-Color"  # keep the file's sRGB numbers as they are
w, h = img.size
a = np.empty(w * h * 4, dtype=np.float32)
img.pixels.foreach_get(a)
a = a.reshape(h, w, 4)[::-1, :, :3].copy()  # row 0 = top
ys, xs = np.mgrid[0:h, 0:w]
px = a.reshape(-1, 3)
pos = np.stack([xs.ravel(), ys.ravel()], 1)
# drop the viewport background: mid greys with almost no colour
mx, mn = px.max(1), px.min(1)
keep = ~((mx - mn < 0.035) & (mx > 0.2) & (mx < 0.46))
px, pos = px[keep], pos[keep]
rng = np.random.default_rng(7)
cent = px[rng.choice(len(px), KN, replace=False)]
for it in range(30):
    d = ((px[:, None, :] - cent[None]) ** 2).sum(2) if len(px) < 200000 else None
    if d is None:
        lab = np.empty(len(px), dtype=np.int32)
        for s in range(0, len(px), 100000):
            lab[s:s + 100000] = ((px[s:s + 100000, None, :] - cent[None]) ** 2).sum(2).argmin(1)
    else:
        lab = d.argmin(1)
    new = np.array([px[lab == k].mean(0) if (lab == k).any() else cent[k] for k in range(KN)])
    if np.abs(new - cent).max() < 1e-4:
        break
    cent = new
lines = []
order = np.argsort(-np.bincount(lab, minlength=KN))
for k in order:
    m = lab == k
    if not m.any():
        continue
    c = (cent[k] * 255 + 0.5).astype(int)
    p = pos[m]
    med = np.median(p, 0).astype(int)
    lines.append("#%02X%02X%02X  share %5.2f%%  median xy (%4d,%4d)  x %4d-%4d  y %4d-%4d" % (
        c[0], c[1], c[2], 100 * m.mean(), med[0], med[1], np.percentile(p[:, 0], 5), np.percentile(p[:, 0], 95), np.percentile(p[:, 1], 5), np.percentile(p[:, 1], 95)))
open(OUT, "w").write("\n".join(lines) + "\n")
print("\n".join(lines))
