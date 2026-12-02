"""Contact sheet of the per-prop renders: py sheet.py <out dir> [columns] -> <out>/render/sheet.png"""
import os
import sys
import json
from PIL import Image, ImageDraw, ImageFont

out = sys.argv[1]
cols = int(sys.argv[2]) if len(sys.argv) > 2 else 6
stats = json.load(open(os.path.join(out, 'stats.json')))
names = list(stats)
tile = 320
rows = (len(names) + cols - 1) // cols
sheet = Image.new('RGB', (cols * tile, rows * (tile + 34)), (34, 36, 40))
try:
    font = ImageFont.truetype('arial.ttf', 18)
except OSError:
    font = ImageFont.load_default()
d = ImageDraw.Draw(sheet)
for i, n in enumerate(names):
    p = os.path.join(out, 'render', n + '.png')
    if not os.path.exists(p):
        continue
    im = Image.open(p).convert('RGB').resize((tile, tile), Image.LANCZOS)
    x, y = (i % cols) * tile, (i // cols) * (tile + 34)
    sheet.paste(im, (x, y))
    s = stats[n]
    d.text((x + 8, y + tile + 7), f"{n}  {s['tris']} tris  {s['size'][0]:g} x {s['size'][1]:g} x {s['size'][2]:g}", fill=(235, 235, 235), font=font)
path = os.path.join(out, 'render', 'sheet.png')
sheet.save(path)
print('SHEET_OK', path)
