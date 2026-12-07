"""One review sheet from out/render and out/review (plain Python + PIL).  py sheet.py <ABS out dir>"""
import os
import sys
from PIL import Image, ImageDraw, ImageOps

out = sys.argv[1]
rev = os.path.join(out, 'review')
L = lambda p: Image.open(p).convert('RGB')
hero = L(os.path.join(out, 'render', 'Wheelbarrow.png')).resize((480, 480), Image.LANCZOS)
side = L(os.path.join(rev, 'side_colour.png')).resize((480, 300), Image.LANCZOS)
back = L(os.path.join(rev, 'back_colour.png')).resize((480, 300), Image.LANCZOS)
W, H = 1700, 1240
sheet = Image.new('RGB', (W, H), (40, 42, 48))
d = ImageDraw.Draw(sheet)


def put(im, x, y, label):
    sheet.paste(im, (x, y))
    d.text((x + 4, y + im.size[1] + 2), label, fill=(235, 235, 235))


put(hero, 10, 10, 'kit render (3/4 front-left)')
put(side, 500, 10, 'side, ortho')
put(back, 500, 340, 'back, ortho')
put(ImageOps.grayscale(hero).convert('RGB').resize((300, 300)), 990, 10, 'grey')
put(ImageOps.grayscale(side).convert('RGB').resize((300, 188)), 990, 340, 'side grey')
# silhouettes: native 64 px and x4
x = 10
for nm in ('side', 'front', 'q34', 'high34', 'top'):
    s = L(os.path.join(rev, f'sil64_{nm}.png'))
    put(s, x, 680, f'{nm} 64px')
    put(s.resize((256, 256), Image.NEAREST), x + 70, 680, f'{nm} x4')
    x += 336
# far views: native and x3 (80 studs), native and x1.5 (25 studs)
x = 10
for nm, g in (('frontleft', 'grass'), ('side', 'grass'), ('backright', 'grass'), ('backright', 'dirt')):
    f80 = L(os.path.join(rev, f'far80_{nm}_{g}.png'))
    put(f80, x, 970, f'80 studs {nm} native')
    put(f80.resize((256, 256), Image.NEAREST), x + 134, 970, 'x2')
    x += 410
sheet2 = Image.new('RGB', (1100, 580), (40, 42, 48))
d2 = ImageDraw.Draw(sheet2)
x = 10
for nm, g in (('frontleft', 'grass'), ('side', 'grass'), ('backright', 'grass'), ('backright', 'dirt')):
    f25 = L(os.path.join(rev, f'far25_{nm}_{g}.png'))
    sheet2.paste(f25, (x, 10)); d2.text((x + 4, 270), f'25 studs {nm} {g}', fill=(235, 235, 235))
    sheet2.paste(ImageOps.grayscale(f25).convert('RGB'), (x, 300)); d2.text((x + 4, 560), 'grey', fill=(235, 235, 235))
    x += 270
sheet.save(os.path.join(rev, 'sheet.png'))
sheet2.save(os.path.join(rev, 'sheet_25.png'))
print('SHEET_OK', os.path.join(rev, 'sheet.png'))
