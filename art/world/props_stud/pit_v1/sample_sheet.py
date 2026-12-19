"""Compose the pit sample sheet: the part heap and the mesh heap side by side, from Plot 1's spawn (cropped round the
heap and enlarged, nearest pixels, so it shows what a phone shows) and from the rim, plus the colour steps.

  py -B pit_v1/sample_sheet.py <out dir of sample_scene.py>"""
import os
import sys
from PIL import Image, ImageDraw, ImageFont

D = sys.argv[1]
W = 1358
CROP = (560, 250, 900, 430)                     # round the heaps in the spawn view (1358 x 764)
F = ImageFont.truetype('arialbd.ttf', 26)
f = ImageFont.truetype('arial.ttf', 20)


def lum(c):
    return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]


sheet = Image.new('RGB', (2 * W // 2 * 2 // 2 * 1 + W, 60 + 2 * 382 + 2 * 382 + 230), (250, 247, 240))
sheet = Image.new('RGB', (W, 60 + 382 + 40 + 382 + 40 + 230), (250, 247, 240))
d = ImageDraw.Draw(sheet)
d.text((16, 14), 'Pit dressing, big heap and shovel: today\'s parts (left) and the stud mesh sample (right)', font=F, fill=(40, 30, 20))
y = 60
half = W // 2
for row, (view, label) in enumerate((('spawn', 'From Plot 1\'s spawn (about 65 studs), cropped round the heaps and enlarged 2x'),
                                     ('close', 'From the path near the rim'))):
    d.text((16, y), label, font=f, fill=(60, 50, 40))
    y += 28
    for col, version in enumerate(('parts', 'mesh')):
        im = Image.open(os.path.join(D, f'{version}_{view}.png')).convert('RGB')
        if view == 'spawn':
            im = im.crop(CROP).resize((half - 8, round((half - 8) * (CROP[3] - CROP[1]) / (CROP[2] - CROP[0]))), Image.NEAREST)
        else:
            im = im.resize((half - 8, round((half - 8) * im.height / im.width)), Image.LANCZOS)
        im = im.crop((0, 0, im.width, min(im.height, 382 - 28)))
        sheet.paste(im, (col * half + 4, y))
    y += 382 - 28 + 40
# the colour steps: what the heap stands against
sw = [('pit wall', (84, 58, 40)), ('floor (coming)', (120, 86, 60)), ('rim plank B', (184, 140, 92)), ('rim plank A', (204, 160, 108)),
      ('old tier 1', (112, 74, 46)), ('old tier 4', (156, 108, 68)), ('new tier 1', (150, 86, 46)), ('new tier 2', (174, 104, 56)),
      ('new tier 3', (198, 126, 70)), ('new top', (220, 150, 88))]
d.text((16, y - 10), 'Colours (grey value in brackets): the new tiers sit 30-90 above the wall, 10-80 above the floor and below the planks', font=f, fill=(60, 50, 40))
x = 16
for name, c in sw:
    d.rectangle((x, y + 22, x + 120, y + 112), fill=c)
    d.text((x, y + 118), name, font=ImageFont.truetype('arial.ttf', 16), fill=(40, 30, 20))
    d.text((x, y + 138), f'({lum(c):.0f})', font=ImageFont.truetype('arial.ttf', 16), fill=(90, 80, 70))
    x += 134
sheet = sheet.crop((0, 0, W, y + 170))
p = os.path.join(D, 'pit_sample_sheet.png')
sheet.save(p)
print(p, sheet.size)
