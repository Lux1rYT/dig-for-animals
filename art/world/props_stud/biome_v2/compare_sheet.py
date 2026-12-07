"""A blind ranking sheet for design variants: one column per candidate (the design variants and the baseline),
labelled W, X, Y, Z ... in an order shuffled by a hash of the prop and the round, rows = views. The key (label ->
candidate) is printed as JSON on the last line and written next to the sheet; judges get only the sheet.

  py biome_v2/compare_sheet.py <out sheet.jpg> <round> <view dir 1>:<kit label 1> <view dir 2>:<kit label 2> ... --name=PoolSmall
     [--rows=gdrop,gyaw,...] [--labels=Today,New]
A view dir is views.py's <out>/views folder; files are <name>__<kit label>__<view>.png. --rows picks the views (the
order and the key depend only on the prop, the round and the kit labels, so two sheets of one round with different rows
share their columns). --labels turns the blind letters off: the columns keep the order given and carry these names (for
a labelled critique sheet, not for a blind panel). Each row carries its view's name at the left edge.
"""
import os
import sys
import json
import hashlib

from PIL import Image, ImageDraw, ImageFont
from far_tile import far_tile

ROWS = ['gdrop', 'gyaw', 'gstop', 'gthree', 'grey', 'top', 'sil', 'gfar100', 'gfar165']   # game light first (the truth)
for _a in sys.argv[1:]:
    if _a.startswith('--rows='):
        ROWS = _a.split('=', 1)[1].split(',')
NAMES_SHOWN = next((a.split('=', 1)[1].split(',') for a in sys.argv[1:] if a.startswith('--labels=')), None)
TILE = 300        # far views: far_tile.py (3x crop labelled x3, with a 1:1 inset)
pos = [a for a in sys.argv[1:] if not a.startswith('--')]
name = next(a.split('=', 1)[1] for a in sys.argv[1:] if a.startswith('--name='))
out, rnd, cands = pos[0], pos[1], pos[2:]
cands = [c.rsplit(':', 1) for c in cands]          # (dir, kit label); a Windows drive's ':' stays in the dir
order = sorted(range(len(cands)), key=lambda i: hashlib.sha256(f'{name}:{rnd}:{cands[i][1]}'.encode()).hexdigest())
labels = 'WXYZVU'[:len(cands)]
if NAMES_SHOWN:
    assert len(NAMES_SHOWN) == len(cands), 'one label per candidate'
    order, labels = list(range(len(cands))), NAMES_SHOWN
key = {labels[j]: cands[i][1] for j, i in enumerate(order)}


def font(n):
    for f in ('segoeuib.ttf', 'arialbd.ttf', 'arial.ttf'):
        try:
            return ImageFont.truetype(f, n)
        except OSError:
            pass
    return ImageFont.load_default()


def tile(d, k, r):
    p = os.path.join(d, f'{name}__{k}__{r}.png')
    if not os.path.exists(p):
        return Image.new('RGB', (TILE, TILE), (60, 60, 60))
    im = Image.open(p).convert('RGB')
    if 'far' in r:
        return far_tile(im, TILE)
    return im.resize((TILE, TILE), Image.LANCZOS)


pad, head, left = 8, 50, 96
n = len(cands)
sheet = Image.new('RGB', (left + n * TILE + (n + 1) * pad, head + len(ROWS) * (TILE + pad) + pad), (24, 28, 36))
dr = ImageDraw.Draw(sheet)
for r, row in enumerate(ROWS):
    dr.text((6, head + r * (TILE + pad) + TILE // 2 - 10), row, font=font(18), fill=(255, 255, 255))
for j, i in enumerate(order):
    d, k = cands[i]
    dr.text((left + pad + j * (TILE + pad) + TILE // 2 - 6 * len(labels[j]), 6), labels[j], font=font(36 if len(labels[j]) < 3 else 28), fill=(255, 255, 255))
    for r, row in enumerate(ROWS):
        sheet.paste(tile(d, k, row), (left + pad + j * (TILE + pad), head + r * (TILE + pad)))
sheet.save(out, quality=88)
json.dump(key, open(os.path.splitext(out)[0] + '_key.json', 'w'), indent=1)
print('SHEET_OK', out)
print(json.dumps(key))
