"""Review sheets from render_extra.py's and lineup_true_scale.py's pictures (plain Python + PIL): py sheet.py <out dir>
  review/hero_grey.png         the kit's 3/4 hero render in grey
  review/sheet_silhouette.png  top: the 64 px silhouettes, each framed to its own size (as an icon), at 1x and 4x, the well
                               beside Lamp, Barrel, Signpost; below: the true-scale line-up (one ground, 25 degrees down)
                               in colour and in black silhouette
  review/sheet_far.png         the 80 and 25 stud game views, and the well cut out of the 80 stud view at 6x
  review/sheet_views.png       hero in grey, then front, side, back 3/4 and high 3/4 in colour
"""
import json
import os
import sys
from PIL import Image, ImageDraw, ImageFont
out = sys.argv[1]
R = os.path.join(out, 'review')
INK = (20, 20, 28)


def font(size):
    try:
        return ImageFont.load_default(size=size)
    except TypeError:
        return ImageFont.load_default()


hero = os.path.join(out, 'render', 'Well.png')
if os.path.exists(hero):
    Image.open(hero).convert('L').save(os.path.join(R, 'hero_grey.png'))

# --- silhouettes: icons (own frame each) on top, the true-scale line-up below
names = ['Well_front', 'Well_side', 'Well_q34', 'Well_high', 'Well_top', 'Lamp_front', 'Lamp_q34', 'Barrel_front', 'Barrel_q34', 'Signpost_front', 'Signpost_q34']
ims = [Image.open(os.path.join(R, 'sil_%s.png' % n)).convert('RGB') for n in names]
W = len(ims) * (256 + 8) + 8
HEAD = 30
top_h = HEAD + 8 + 64 + 8 + 256 + 8
band = None
lj = os.path.join(R, 'lineup_true_scale.json')
if os.path.exists(lj):
    meta = json.load(open(lj))
    col = Image.open(os.path.join(R, 'lineup_true_scale.png')).convert('RGB')
    sil = Image.open(os.path.join(R, 'lineup_true_scale_sil.png')).convert('RGB')
    w = (W - 3 * 8) // 2
    k = w / col.size[0]
    h = int(round(col.size[1] * k))
    band = (meta, col.resize((w, h), Image.LANCZOS), sil.resize((w, h), Image.LANCZOS), w, h, k)
H = top_h + ((8 + 34 + band[4] + 36 + 8) if band else 0)
sh = Image.new('RGB', (W, H), (200, 200, 210))
dr = ImageDraw.Draw(sh)
dr.text((8, 6), '64 px icons, each prop framed to its own size (NOT to scale): ' + ', '.join(names), fill=INK, font=font(18))
for i, im in enumerate(ims):
    x = 8 + i * 264
    sh.paste(im, (x + 96, HEAD + 8))
    sh.paste(im.resize((256, 256), Image.NEAREST), (x, HEAD + 80))
if band:
    meta, col, sil, w, h, k = band
    y = top_h + 8
    p = meta['props']
    sizes = ', '.join('%s %s' % (n, ' x '.join('%g' % v for v in p[n]['size'])) for n in p)
    dr.text((8, y + 4), 'TRUE SCALE, one ground, orthographic, %g degrees down, yaw %g. Size in studs (w x d x h): %s' % (
        meta['pitch'], meta['yaw'], sizes), fill=INK, font=font(22))
    for j, im in enumerate((col, sil)):
        x = 8 + j * (w + 8)
        sh.paste(im, (x, y + 34))
        for n, v in p.items():
            label = '%s, %g high' % (n, v['size'][2])
            tw = dr.textlength(label, font=font(22))
            dr.text((x + v['px_x'] * k - tw / 2, y + 34 + h + 6), label, fill=INK, font=font(22))
sh.save(os.path.join(R, 'sheet_silhouette.png'))

# --- far views
f80 = Image.open(os.path.join(R, 'far_80.png')).convert('RGB')
f25 = Image.open(os.path.join(R, 'far_25.png')).convert('RGB')
w, h = f80.size
crop = f80.crop((w // 2 - 70, h // 2 - 45, w // 2 + 70, h // 2 + 45)).resize((840, 540), Image.NEAREST)
sh = Image.new('RGB', (w + 8 + 840, max(2 * h + 8, 540)), (40, 40, 48))
sh.paste(f80, (0, 0)); sh.paste(f25, (0, h + 8)); sh.paste(crop, (w + 8, 0))
sh.save(os.path.join(R, 'sheet_far.png'))

# --- views: grey hero, then the colour views, 400 px each
views = ['hero_grey', 'views_front', 'views_side', 'views_back34', 'views_high34']
sh = Image.new('RGB', (400 * len(views), 400), (40, 40, 48))
for i, n in enumerate(views):
    sh.paste(Image.open(os.path.join(R, n + '.png')).convert('RGB').resize((400, 400), Image.LANCZOS), (400 * i, 0))
sh.save(os.path.join(R, 'sheet_views.png'))
print('SHEET_OK')
