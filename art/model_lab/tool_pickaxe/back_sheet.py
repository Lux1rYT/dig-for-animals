"""The pick's cell of the back line-up as one sheet: colour, grey, black silhouette, and the silhouette at 64 px.
  python back_sheet.py   (after the build; reads out/lineup_back_1.png, writes out/Pick01_back_sheet.png and
  out/Pick01_back_silhouette.png)"""
import os

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
src = Image.open(os.path.join(HERE, "out", "lineup_back_1.png")).convert("RGB")
cell = src.crop((300, 60, 600, 720))  # the second cell: the first holds the old set's shovel, for scale
bg = cell.getpixel((2, 2))
mask = Image.new("L", cell.size, 255)
px, mp = cell.load(), mask.load()
for y in range(cell.height):
    for x in range(cell.width):
        if sum(abs(a - b) for a, b in zip(px[x, y], bg)) > 9:
            mp[x, y] = 0
sil = Image.merge("RGB", (mask, mask, mask))
small = sil.resize((round(64 * cell.width / cell.height), 64), Image.LANCZOS)
sheet = Image.new("RGB", (cell.width * 3 + small.width + 60, cell.height), "white")
sheet.paste(cell, (0, 0))
sheet.paste(cell.convert("L").convert("RGB"), (cell.width, 0))
sheet.paste(sil, (cell.width * 2, 0))
sheet.paste(small, (cell.width * 3 + 30, 30))
sheet.save(os.path.join(HERE, "out", "Pick01_back_sheet.png"))
sil.save(os.path.join(HERE, "out", "Pick01_back_silhouette.png"))
box = mask.point(lambda v: 255 - v).getbbox()
print("silhouette box px", box, "= studs", round((box[2] - box[0]) * 3.4 / 300, 2), "x", round((box[3] - box[1]) * 3.4 / 300, 2))

# colour shares of the back view (by hue of each model pixel) and the grey value of the emblem against its plate
import colorsys

count = {"wood and cord": 0, "stone and slate": 0, "teal": 0, "chalk": 0, "outline": 0}
for y in range(cell.height):
    for x in range(cell.width):
        if mp[x, y]:
            continue
        r, g, b = (v / 255 for v in px[x, y])
        h, s, v = colorsys.rgb_to_hsv(r, g, b)
        if v < 0.24:
            count["outline"] += 1
        elif s < 0.2 and v > 0.75:
            count["chalk"] += 1
        elif s > 0.3 and 0.38 < h < 0.6:
            count["teal"] += 1
        elif s > 0.3 and h < 0.15:
            count["wood and cord"] += 1
        else:
            count["stone and slate"] += 1
body = sum(n for k, n in count.items() if k != "outline")
print("shares without outline:", {k: f"{100 * n / body:.0f}%" for k, n in count.items() if k != "outline"}, "outline px", count["outline"])
grey = cell.convert("L")
print("grey: chalk", grey.getpixel((150, 104)), "plate", grey.getpixel((150, 140)), "stone", grey.getpixel((60, 100)), "wood", grey.getpixel((150, 450)), "teal", grey.getpixel((150, 300)))
