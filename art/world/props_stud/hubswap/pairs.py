"""Side-by-side before/after sheets of the hub prop swap from the captures in out/review/hubswap.
py hubswap/pairs.py            (run from art/world/props_stud)
Before = the generator's block props (Hub.props.use = false); after = the Blender stud props (use = true).
Same place, same camera, same light, one rebuild apart."""
import os
import sys

from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, '..', 'out', 'review', 'hubswap')
VIEWS = [('A_overview', 'The whole hub'), ('B_plot', 'A plot: fence, gate, lamps'), ('C_lawn', 'A lawn: tree, bushes, rock, bench, flowers'),
         ('D_northpark', 'The north park'), ('E_player', "From inside a plot, a player's height")]


def font(size):
    for name in ('segoeuib.ttf', 'arialbd.ttf', 'arial.ttf'):
        try:
            return ImageFont.truetype(name, size)
        except OSError:
            pass
    return ImageFont.load_default()


def label(img, text):
    d = ImageDraw.Draw(img)
    f = font(30)
    box = d.textbbox((0, 0), text, font=f)
    w, h = box[2] - box[0], box[3] - box[1]
    d.rectangle((14, 14, 14 + w + 24, 14 + h + 22), fill=(20, 24, 32))
    d.text((26, 20), text, font=f, fill=(255, 255, 255))


def pair(key, title):
    a = Image.open(os.path.join(SRC, key + '_before.jpg')).convert('RGB')
    b = Image.open(os.path.join(SRC, key + '_after.jpg')).convert('RGB')
    assert a.size == b.size, (key, a.size, b.size)
    label(a, 'Before: block props')
    label(b, 'After: Blender stud props')
    gap = 12
    sheet = Image.new('RGB', (a.width * 2 + gap, a.height), (20, 24, 32))
    sheet.paste(a, (0, 0))
    sheet.paste(b, (a.width + gap, 0))
    out = os.path.join(SRC, 'pair_' + key + '.jpg')
    sheet.save(out, quality=90)
    return out, sheet


def main():
    made = []
    for key, title in VIEWS:
        out, sheet = pair(key, title)
        made.append((out, sheet))
        print(out, sheet.size)
    # one tall sheet of three views for a quick look
    pick = [made[1][1], made[2][1], made[4][1]]
    w = pick[0].width // 2
    rows = [p.resize((w, p.height // 2), Image.LANCZOS) for p in pick]
    tall = Image.new('RGB', (w, sum(r.height for r in rows) + 12 * (len(rows) - 1)), (20, 24, 32))
    y = 0
    for r in rows:
        tall.paste(r, (0, y))
        y += r.height + 12
    out = os.path.join(SRC, 'pairs_three_views.jpg')
    tall.save(out, quality=90)
    print(out, tall.size)


if __name__ == '__main__':
    sys.exit(main())
