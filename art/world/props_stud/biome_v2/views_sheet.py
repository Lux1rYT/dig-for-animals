"""Blind A/B sheets from views.py's renders: per prop one sheet with two columns (A and B) and the four views as rows.
Which kit is A is decided by a hash of the prop's name and the round (not shown on the sheet); the key goes to
<out>/views/blind_key.json for the coordinator only.

  py biome_v2/views_sheet.py <out dir> <baseline kit> <new kit> [round] [--names=A,B]
"""
import os
import sys
import json
import hashlib

from PIL import Image, ImageDraw, ImageFont
from far_tile import far_tile

pos = [a for a in sys.argv[1:] if not a.startswith('--')]
ONLY = next((a.split('=', 1)[1].split(',') for a in sys.argv[1:] if a.startswith('--names=')), None)
out, base, new = pos[0], pos[1], pos[2]
rnd = pos[3] if len(pos) > 3 else '1'
V = os.path.join(out, 'views')
ROWS = ['drop', 'stop', 'three', 'grey', 'top', 'sil', 'far100', 'far165']
TILE = 360
# far views: far_tile.py (the middle 120 x 120 of the 720 render shown 3x nearest, labelled x3, with a 1:1 inset)


def font(n):
    for f in ('segoeuib.ttf', 'arialbd.ttf', 'arial.ttf'):
        try:
            return ImageFont.truetype(f, n)
        except OSError:
            pass
    return ImageFont.load_default()


names = sorted({f.split('__')[0] for f in os.listdir(V) if f.endswith('.png') and '__' in f})
if ONLY:
    names = [n for n in names if n in ONLY]
key = {}
for name in names:
    flip = int(hashlib.sha256(f'{name}:{rnd}'.encode()).hexdigest(), 16) % 2 == 1
    a, b = (new, base) if flip else (base, new)
    key[name] = {'A': a, 'B': b}
    def tile(k, r):
        im = Image.open(os.path.join(V, f'{name}__{k}__{r}.png')).convert('RGB')
        if 'far' in r:
            im = far_tile(im, TILE)
        else:
            im = im.resize((TILE, TILE), Image.LANCZOS)
        return im
    rows_here = [r for r in ROWS if all(os.path.exists(os.path.join(V, f'{name}__{k}__{r}.png')) for k in (a, b))]
    tiles = [[tile(k, r) for k in (a, b)] for r in rows_here]
    w, h = tiles[0][0].size
    pad, head = 10, 56
    sheet = Image.new('RGB', (2 * w + 3 * pad, head + len(rows_here) * (h + pad) + pad), (24, 28, 36))
    d = ImageDraw.Draw(sheet)
    for i, lab in enumerate('AB'):
        d.text((pad + i * (w + pad) + w // 2 - 12, 8), lab, font=font(40), fill=(255, 255, 255))
    for r, row in enumerate(tiles):
        for i, im in enumerate(row):
            sheet.paste(im, (pad + i * (w + pad), head + r * (h + pad)))
    p = os.path.join(V, f'blind_{name}_r{rnd}.jpg')
    sheet.save(p, quality=88)
    print(p)
tag = '_'.join(names) if ONLY else 'all'
json.dump(key, open(os.path.join(V, f'blind_key_r{rnd}_{tag}.json'), 'w'), indent=1)
print('SHEETS_OK', len(names))
