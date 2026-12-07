"""A labelled before/after overview of the new biome props: one row per prop, columns today (rows) and new from the
game camera, new 3/4, new top and new at 100 studs (far_tile.py: a 3x crop labelled x3, with a 1:1 inset).

  py biome_v2/overview_sheet.py <views dir> <out.jpg> <baseline kit> <new kit> Name1 Name2 ... [--game]

--game uses the game-light views (gdrop, gthree, gfar100: no cast shadows, the biome's flat ambient; fix round 2) in
place of the sun-lit ones; the top view stays as it is.
"""
import os
import sys

from PIL import Image, ImageDraw, ImageFont
from far_tile import far_tile

GAME = '--game' in sys.argv[1:]
_pos = [a for a in sys.argv[1:] if not a.startswith('--')]
V, out, base, new = _pos[:4]
names = _pos[4:]
COLS = [('Today: drop', base, 'drop'), ('New: drop', new, 'drop'), ('New: 3/4', new, 'three'), ('New: top', new, 'top'),
        ('New: 100 studs (x3)', new, 'far100'), ('Today: 100 studs (x3)', base, 'far100')]
if GAME:
    COLS = [(lab, kit, view if view == 'top' else 'g' + view) for lab, kit, view in COLS]
T, PAD, HEAD, LEFT = 300, 8, 44, 170


def font(n):
    for f in ('segoeuib.ttf', 'arialbd.ttf', 'arial.ttf'):
        try:
            return ImageFont.truetype(f, n)
        except OSError:
            pass
    return ImageFont.load_default()


def tile(kit, name, view):
    im = Image.open(os.path.join(V, f'{name}__{kit}__{view}.png')).convert('RGB')
    if 'far' in view:
        return far_tile(im, T)
    return im.resize((T, T), Image.LANCZOS)


W = LEFT + len(COLS) * (T + PAD) + PAD
H = HEAD + len(names) * (T + PAD) + PAD
sheet = Image.new('RGB', (W, H), (24, 28, 36))
d = ImageDraw.Draw(sheet)
for j, (lab, _, _) in enumerate(COLS):
    d.text((LEFT + PAD + j * (T + PAD) + 8, 10), lab, font=font(22), fill=(255, 255, 255))
for i, n in enumerate(names):
    y = HEAD + i * (T + PAD)
    d.text((10, y + T // 2 - 12), n, font=font(20), fill=(255, 255, 255))
    for j, (_, kit, view) in enumerate(COLS):
        sheet.paste(tile(kit, n, view), (LEFT + PAD + j * (T + PAD), y))
sheet.save(out, quality=90)
print('OVERVIEW_OK', out)
