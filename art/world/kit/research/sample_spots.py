"""Median colour in small windows of a concept sheet, and the brightest saturated colour near each spot.
  blender -b --factory-startup --python sample_spots.py -- <png> name:x:y ...
"""
import sys

import bpy
import numpy as np

argv = sys.argv[sys.argv.index("--") + 1:]
img = bpy.data.images.load(argv[0])
img.colorspace_settings.name = "Non-Color"
w, h = img.size
a = np.empty(w * h * 4, dtype=np.float32)
img.pixels.foreach_get(a)
a = a.reshape(h, w, 4)[::-1, :, :3].copy()
print("size", w, h)
for spec in argv[1:]:
    name, x, y = spec.split(":")
    x, y = int(x), int(y)
    win = a[max(y - 5, 0):y + 6, max(x - 5, 0):x + 6].reshape(-1, 3)
    med = np.median(win, 0)
    lum = win @ np.array([0.3, 0.59, 0.11])
    top = win[lum >= np.percentile(lum, 75)].mean(0)
    low = win[lum <= np.percentile(lum, 20)].mean(0)
    f = lambda c: "#%02X%02X%02X" % tuple((np.clip(c, 0, 1) * 255 + 0.5).astype(int))
    print("%-18s (%4d,%4d) median %s  light %s  dark %s" % (name, x, y, f(med), f(top), f(low)))
