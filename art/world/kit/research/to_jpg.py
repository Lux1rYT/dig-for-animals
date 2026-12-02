"""Saves pictures as JPEG (for the notes vault).
  blender -b --factory-startup --python to_jpg.py -- <quality> <src.png>=<dst.jpg> ...
"""
import sys

import bpy

argv = sys.argv[sys.argv.index("--") + 1:]
quality = int(argv[0])
sc = bpy.context.scene
sc.render.image_settings.file_format = "JPEG"
sc.render.image_settings.quality = quality
sc.view_settings.view_transform = "Standard"
for pair in argv[1:]:
    src, dst = pair.split("=")
    img = bpy.data.images.load(src)
    img.save_render(dst, scene=sc)
    print("saved", dst)
