"""Colour shares of the Pit Lantern in the back line-up (its cell only). Usage: py hues.py <ABSOLUTE out dir>"""
import colorsys
import os
import sys
from collections import Counter

from PIL import Image

im = Image.open(os.path.join(sys.argv[1], "lineup_back_1.png")).convert("RGB").crop((280, 40, 520, 720))
bg = im.getpixel((2, 2))
count = Counter()
for r, g, b in im.getdata():
    if abs(r - bg[0]) + abs(g - bg[1]) + abs(b - bg[2]) < 24:
        continue
    h, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
    h *= 360
    if v < 0.22:
        count["outline"] += 1
    elif 220 <= h <= 290:
        count["violet"] += 1
    elif v > 0.85 and s < 0.55 and 35 <= h <= 70:
        count["glow (light accent)"] += 1
    elif 33 <= h <= 60 and s > 0.55 and v > 0.6:
        count["gold"] += 1
    elif h < 40 or h > 340:
        count["wood brown"] += 1
    else:
        count["other"] += 1
total = sum(count.values())
inked = total - count["outline"]
for k, n in count.most_common():
    print(f"[hues] {k}: {100 * n / total:.1f}% of the tool, {100 * n / inked:.1f}% without the outline" if k != "outline" else f"[hues] outline: {100 * n / total:.1f}% of the tool")
