"""Review sheets for the Miner kit previews (system Python + Pillow; reads and writes only ./out).

  py -B sheet.py [Fox Mole TRex Bunny]

Per animal -> out/sheet_<Name>.png:
  row 1  front and side, with the kit and bare (the pipeline's own ortho views)
  row 2  three-quarter with the kit and bare, back with the kit, black silhouettes at 64 px
  row 3  plot distance: 25 studs and 80 studs in the game (70 degree camera, 1280 x 720 frame), with the kit and bare.
         A crop round the animal, enlarged; the factor is printed on the tile
  row 4  80 studs from behind with the kit; the 80-stud crops at 1:1 (what one screen pixel shows); the 80-stud silhouettes
"""
import os, sys, json
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(HERE, 'out')
T = 400; TH3 = 300; BG = (245, 243, 238)


def view(stem, v):
    return Image.open(os.path.join(OUT, stem, 'render', v + '.png')).convert('RGB')


def label(im, text):
    d = ImageDraw.Draw(im); d.rectangle((0, 0, 8 + 6.2 * len(text), 15), fill=(20, 20, 24)); d.text((4, 2), text, fill=(255, 255, 255))
    return im


def silhouette(stem, v, height):
    m = Image.open(os.path.join(OUT, stem, 'render', v + '_mask.png')).convert('RGBA')
    box = m.getchannel('A').getbbox()
    if not box: return Image.new('RGB', (height, height), 'white'), (0, 0)
    m = m.crop(box); a = m.getchannel('A').point(lambda p: 255 if p > 96 else 0)
    black = Image.new('RGB', m.size, 'white'); black.paste((0, 0, 0), mask=a)
    native = black.size
    if height: black = black.resize((max(1, round(m.width * height / m.height)), height), Image.LANCZOS)
    return black, native


def crop_plot(stem, tag, meta, w=T, h=TH3):
    im = view(stem, 'plot_' + tag); shot = next(s for s in meta['shots'] if s['tag'] == tag)
    ext = max(meta['size_game']) * shot['px_per_game_stud']                # the animal's longest side in pixels
    cw = int(min(im.width, max(100, ext * 1.7))); ch = int(cw * h / w)
    cx, cy = im.width // 2, im.height // 2
    box = (cx - cw // 2, cy - ch // 2, cx - cw // 2 + cw, cy - ch // 2 + ch)
    c = im.crop(box); k = w / cw
    return c.resize((w, h), Image.NEAREST if k >= 2 else Image.LANCZOS), k, c


def tile(im, w=T, h=T):
    t = Image.new('RGB', (w, h), BG); im = im.copy(); im.thumbnail((w, h), Image.LANCZOS)
    t.paste(im, ((w - im.width) // 2, (h - im.height) // 2)); return t


for name in ((sys.argv[1:] or ['Fox', 'Mole', 'TRex', 'Bunny']) if __name__ == '__main__' else []):
    k, p = name + '_miner', name + '_plain'
    meta = json.load(open(os.path.join(OUT, k, 'plot.json')))
    sheet = Image.new('RGB', (4 * T, 2 * T + 2 * TH3), BG)
    row1 = [(k, 'view_front', 'front, kit'), (p, 'view_front', 'front, bare'), (k, 'view_side', 'side, kit'), (p, 'view_side', 'side, bare')]
    row2 = [(k, 'view_q34', 'three-quarter, kit'), (p, 'view_q34', 'three-quarter, bare'), (k, 'view_back', 'back, kit')]
    for r, row in enumerate((row1, row2)):
        for i, (stem, v, text) in enumerate(row):
            sheet.paste(label(tile(view(stem, v)), '%s  %s' % (name, text)), (i * T, r * T))
    sil = Image.new('RGB', (T, T), 'white'); x = 10
    for stem, text in ((k, 'kit'), (p, 'bare')):
        s64, _ = silhouette(stem, 'view_q34', 64); s64s, _ = silhouette(stem, 'view_side', 64)
        yy = 30 if stem == k else 220
        sil.paste(s64, (10, yy)); sil.paste(s64s, (20 + s64.width, yy))
        s128, _ = silhouette(stem, 'view_q34', 128); sil.paste(s128, (40 + s64.width + s64s.width, yy))
        ImageDraw.Draw(sil).text((10, yy - 14), 'silhouette, %s: 3/4 and side at 64 px, 3/4 at 128 px' % text, fill=(0, 0, 0))
    sheet.paste(sil, (3 * T, T))
    natives = []
    for i, (stem, tag, text) in enumerate(((k, '25', '25 studs, kit'), (p, '25', '25 studs, bare'), (k, '80', '80 studs, kit'), (p, '80', '80 studs, bare'))):
        c, f, raw = crop_plot(stem, tag, meta)
        sheet.paste(label(c, '%s  plot view, %s  (x%.1f)' % (name, text, f)), (i * T, 2 * T))
        if tag == '80': natives.append(raw)
    c, f, _ = crop_plot(k, '80_behind', meta)
    sheet.paste(label(c, '%s  80 studs from behind, kit  (x%.1f)' % (name, f)), (0, 2 * T + TH3))
    nat = Image.new('RGB', (2 * T, TH3), (60, 62, 68)); x = 12
    for raw, text in zip(natives, ('kit', 'bare')):
        raw = raw.copy(); raw.thumbnail((T - 24, TH3 - 40)) if raw.width > T - 24 else None
        nat.paste(raw, (x, 28)); ImageDraw.Draw(nat).text((x, 8), '80 studs at 1:1 of a 1280 x 720 frame, %s' % text, fill=(255, 255, 255)); x += T
    sheet.paste(nat, (T, 2 * T + TH3))
    s2 = Image.new('RGB', (T, TH3), 'white'); x = 10
    for stem, text in ((k, 'kit'), (p, 'bare')):
        s, native = silhouette(stem, 'plot_80', 0)
        big = s.resize((max(1, s.width * 100 // max(s.height, 1)), 100), Image.NEAREST) if s.height < 100 else s
        if big.width > T - 20 or big.height > 110: big.thumbnail((T - 20, 110))
        yy = 30 if stem == k else 170
        s2.paste(big, (10, yy)); ImageDraw.Draw(s2).text((10, yy - 14), '80-stud silhouette, %s: %d x %d px on screen' % (text, native[0], native[1]), fill=(0, 0, 0))
    sheet.paste(s2, (3 * T, 2 * T + TH3))
    path = os.path.join(OUT, 'sheet_%s.png' % name); sheet.save(path); print('SHEET', path, sheet.size)
