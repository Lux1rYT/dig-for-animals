"""Review sheets from the per-shovel renders (Pillow).

  py sheet.py lineup [out.png]            every rendered shovel, 3/4 view, one row per rarity, same scale
  py sheet.py wide                        the same in ladder order, six to a row, plus its black-shape twin
  py sheet.py turn <Id> [<Id> ...]        front, 3/4, side and back of the named shovels
  py sheet.py silhouette [out.png]        the lineup as black shapes (the thumbnail test)
"""
import json
import os
import sys

from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, 'out')
RARITY_COLOR = {'Common': (190, 190, 190), 'Uncommon': (96, 200, 96), 'Rare': (80, 150, 240), 'Epic': (170, 100, 240),
                'Legendary': (250, 180, 50), 'Mythic': (240, 70, 90), 'Secret': (40, 40, 48)}   # GameConfig.Rarities
BG = (196, 226, 244)          # a soft sky blue: close to what the shovels stand against in the game
ORDER = ['Common', 'Uncommon', 'Rare', 'Epic', 'Legendary', 'Mythic', 'Secret']


def font(size, bold=True):
    for name in (('arialbd.ttf', 'segoeuib.ttf') if bold else ('arial.ttf', 'segoeui.ttf')):
        try:
            return ImageFont.truetype(name, size)
        except OSError:
            pass
    return ImageFont.load_default()


def _luck(x):
    return ('x%.2f' % x).rstrip('0').rstrip('.')


def _crop_box(paths, pad=14):
    """One box that holds every picture's visible part, so all cells keep the same scale."""
    box = None
    for p in paths:
        if not os.path.exists(p):
            continue
        b = Image.open(p).convert('RGBA').split()[3].getbbox()
        if b:
            box = b if box is None else (min(box[0], b[0]), min(box[1], b[1]), max(box[2], b[2]), max(box[3], b[3]))
    if box is None:
        return None
    w, h = Image.open(paths[0]).size if os.path.exists(paths[0]) else (720, 900)
    return (max(0, box[0] - pad), max(0, box[1] - pad), min(w, box[2] + pad), min(h, box[3] + pad))


def lineup(src, render_dir, out, view='q34', silhouette=False, cell=None, bg=BG, height=470, per_row=None):
    data = json.load(open(src, encoding='utf8'))
    box = _crop_box([os.path.join(render_dir, '%s_%s.png' % (S['id'], view)) for S in data])
    if cell is None:
        bw, bh = (box[2] - box[0], box[3] - box[1]) if box else (720, 900)
        cell = (max(250, int(height * bw / bh)), height)
    if per_row:
        rows = [data[i:i + per_row] for i in range(0, len(data), per_row)]
        per = per_row
    else:
        rows = [[S for S in data if S['rarity'] == r] for r in ORDER]
        rows = [r for r in rows if r]
        per = max(len(r) for r in rows)
        # Mythic and Secret share a row when both are short
        if len(rows) >= 2 and len(rows[-1]) + len(rows[-2]) <= per:
            rows[-2] = rows[-2] + rows[-1]
            rows.pop()
    cw, ch = cell
    label = 64
    W, H = per * cw + 40, len(rows) * (ch + label) + 40
    img = Image.new('RGB', (W, H), (16, 18, 24) if silhouette else bg)
    d = ImageDraw.Draw(img)
    f1, f2 = font(22), font(17, False)
    for ri, row in enumerate(rows):
        x0 = 20 + (per - len(row)) * cw // 2
        for ci, S in enumerate(row):
            p = os.path.join(render_dir, '%s_%s.png' % (S['id'], view))
            x, y = x0 + ci * cw, 20 + ri * (ch + label)
            if os.path.exists(p):
                im = Image.open(p).convert('RGBA')
                if box:
                    im = im.crop(box)
                im.thumbnail((cw, ch), Image.LANCZOS)
                pad = Image.new('RGBA', (cw, ch), (0, 0, 0, 0))
                pad.paste(im, ((cw - im.width) // 2, ch - im.height))
                im = pad
                if silhouette:
                    a = im.split()[3]
                    im = Image.merge('RGBA', (Image.new('L', im.size, 235),) * 3 + (a,))
                img.paste(im, (x, y), im)
            if not silhouette:
                rc = RARITY_COLOR[S['rarity']]
                d.rounded_rectangle((x + 14, y + ch + 4, x + cw - 14, y + ch + label - 8), 10, fill=rc)
                ink = (255, 255, 255) if S['rarity'] in ('Secret', 'Epic', 'Mythic', 'Rare') else (24, 24, 28)
                d.text((x + cw / 2, y + ch + 18), '%d  %s' % (S['tier'], S['name']), font=f1, fill=ink, anchor='mm')
                d.text((x + cw / 2, y + ch + 42), '%s luck   %d tris   %.1f studs' % (_luck(S['luck']), S['tris'], S['hi'][2] - S['lo'][2]), font=f2, fill=ink, anchor='mm')
    img.save(out)
    return out


def turn(src, render_dir, ids, out, cell=(432, 540)):
    data = {S['id']: S for S in json.load(open(src, encoding='utf8'))}
    views = ['front', 'q34', 'side', 'back']
    cw, ch = cell
    img = Image.new('RGB', (len(views) * cw + 40, len(ids) * (ch + 40) + 20), BG)
    d = ImageDraw.Draw(img)
    f1 = font(24)
    for ri, i in enumerate(ids):
        S = data[i]
        y = 20 + ri * (ch + 40)
        box = _crop_box([os.path.join(render_dir, '%s_%s.png' % (i, v)) for v in views])
        for ci, v in enumerate(views):
            p = os.path.join(render_dir, '%s_%s.png' % (i, v))
            if os.path.exists(p):
                im = Image.open(p).convert('RGBA')
                if box:
                    im = im.crop(box)
                im.thumbnail((cw - 10, ch - 40), Image.LANCZOS)
                img.paste(im, (20 + ci * cw + (cw - im.width) // 2, y + 40 + (ch - 40 - im.height)), im)
        d.text((30, y + 6), '%d %s  (%s, %s luck, %d tris, %d parts)' % (S['tier'], S['name'], S['rarity'], _luck(S['luck']), S['tris'], S['parts_n']), font=f1, fill=(20, 24, 40))
    img.save(out)
    return out


if __name__ == '__main__':
    src, rd = os.path.join(OUT, 'shovels.json'), os.path.join(OUT, 'render')
    cmd = sys.argv[1] if len(sys.argv) > 1 else 'lineup'
    if cmd == 'lineup':
        print(lineup(src, rd, sys.argv[2] if len(sys.argv) > 2 else os.path.join(OUT, 'lineup.png')))
    elif cmd == 'wide':
        print(lineup(src, rd, sys.argv[2] if len(sys.argv) > 2 else os.path.join(OUT, 'lineup_wide.png'), per_row=6, height=400))
        print(lineup(src, rd, os.path.join(OUT, 'silhouette_wide.png'), per_row=6, height=400, silhouette=True))
    elif cmd == 'silhouette':
        print(lineup(src, rd, sys.argv[2] if len(sys.argv) > 2 else os.path.join(OUT, 'silhouette.png'), silhouette=True))
    elif cmd == 'turn':
        ids = sys.argv[2:]
        print(turn(src, rd, ids, os.path.join(OUT, 'turn_%s.png' % '_'.join(ids)[:60])))
