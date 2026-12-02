"""Crops of a picture, enlarged (nearest neighbour), for a close look.
  blender -b --factory-startup --python crop.py -- <png> <out_dir> name:x0:y0:x1:y1:scale ...
"""
import os
import sys

import bpy
import numpy as np

argv = sys.argv[sys.argv.index("--") + 1:]
img = bpy.data.images.load(argv[0])
w, h = img.size
a = np.empty(w * h * 4, dtype=np.float32)
img.pixels.foreach_get(a)
a = a.reshape(h, w, 4)[::-1].copy()
os.makedirs(argv[1], exist_ok=True)
for spec in argv[2:]:
    name, x0, y0, x1, y1, k = spec.split(":")
    x0, y0, x1, y1, k = int(x0), int(y0), int(x1), int(y1), int(k)
    c = np.repeat(np.repeat(a[y0:y1, x0:x1], k, axis=0), k, axis=1)
    out = bpy.data.images.new(name, c.shape[1], c.shape[0], alpha=True)
    out.pixels.foreach_set(np.ascontiguousarray(c[::-1]).ravel())
    out.filepath_raw = os.path.join(argv[1], name + ".png")
    out.file_format = "PNG"
    out.save()
    print("wrote", name, c.shape[1], c.shape[0])
