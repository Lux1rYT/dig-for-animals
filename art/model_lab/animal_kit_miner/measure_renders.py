"""The round-4 numbers that need the renders (system Python + Pillow; reads ./out and the other folder's out, writes
only ./out/render_measures.json), for the before/after table in out/numbers_print.txt:

  py -B measure_renders.py <folder holding the round-3 out/> [Fox Mole TRex Bunny]

  hat_px_80, hat_w_80, hat_h_80   the hat at 80 studs (plot_80.png, 1280 x 720, 70 degree camera): the pixels that differ
                                  from the bare render (same framing) AND have the hat's colour, and their bounding box
  peaks_kit, peaks_bare           the 3/4 silhouette at 64 px high (as sheet.py / overview.py draw it): the peaks of its
                                  top outline at least 2 px proud (ears, horns, crown points stay visible = same count)
  purple_q34                      the Mole only: the share of the animal's pixels in view_q34 with the kit that are its
                                  body purple (hue 250-290 degrees, saturation >= 0.10, value >= 0.25; see purple());
                                  purple_q34_strict: hue 250-335, saturation >= 0.18, for the record"""
import sys
sys.dont_write_bytecode = True
import os, json, colorsys
from PIL import Image, ImageChops
HERE = os.path.dirname(os.path.abspath(__file__))


def load(out, stem, v):
    return Image.open(os.path.join(out, stem, 'render', v + '.png'))


def hat_pixels(out, name, hat_hex):
    k = load(out, name + '_miner', 'plot_80').convert('RGB'); p = load(out, name + '_plain', 'plot_80').convert('RGB')
    r, g, b = (int(hat_hex[i:i + 2], 16) / 255 for i in (0, 2, 4)); hh, hs, hv = colorsys.rgb_to_hsv(r, g, b)
    diff = ImageChops.difference(k, p).convert('L').point(lambda x: 255 if x > 20 else 0)
    px = k.load(); dm = diff.load(); xs, ys = [], []
    for y in range(k.height):
        for x in range(k.width):
            if not dm[x, y]: continue
            c = px[x, y]; h, s, v = colorsys.rgb_to_hsv(c[0] / 255, c[1] / 255, c[2] / 255)
            if hs > 0.3: ok = min(abs(h - hh), 1 - abs(h - hh)) < 0.045 and s > 0.35 and v > 0.3
            else: ok = s < 0.2 and v > 0.62
            if ok: xs.append(x); ys.append(y)
    if not xs: return 0, 0, 0
    return len(xs), max(xs) - min(xs) + 1, max(ys) - min(ys) + 1


def peaks(out, stem, height=64, prom=2):
    m = load(out, stem, 'view_q34_mask').convert('RGBA').getchannel('A')
    m = m.crop(m.getbbox()).point(lambda a: 255 if a > 96 else 0)
    m = m.resize((max(1, round(m.width * height / m.height)), height), Image.LANCZOS).point(lambda a: 255 if a > 127 else 0)
    px = m.load(); top = []
    for x in range(m.width):
        col = [y for y in range(m.height) if px[x, y]]
        top.append(height - min(col) if col else 0)
    n = 0
    for i in range(len(top)):
        h = top[i]
        if h == 0 or (i > 0 and top[i - 1] > h) or (i + 1 < len(top) and top[i + 1] > h): continue
        if i > 0 and top[i - 1] == h: continue                      # a flat top counts once (its first column)
        L = i
        while L > 0 and top[L - 1] <= h: L -= 1
        R = i
        while R + 1 < len(top) and top[R + 1] <= h: R += 1
        lo = max(min(top[L:i + 1]), min(top[i:R + 1]))
        if h - lo >= prom: n += 1
    return n


def purple(out, stem):
    """-> (share, strict share). share: the Mole's purple family as rendered - its palette's F1-F4 are hue 262-278
    degrees, saturation 0.20-0.32, and lit or shaded faces keep the hue but drop to saturation ~0.10 - so hue 250-290,
    saturation >= 0.10, value >= 0.25 (leaves out greys, near-whites and the 0.19-dark nose and claws). strict: the
    first rule of this round (hue 250-335, saturation >= 0.18), kept for the record: it counts only 0.43 of the BARE
    Mole as purple, under the 0.45 target with no kit at all, so it cannot be the measure that target was set on."""
    im = load(out, stem, 'view_q34').convert('RGB'); m = load(out, stem, 'view_q34_mask').convert('RGBA').getchannel('A')
    px, mk = im.load(), m.load(); tot = pur = strict = 0
    for y in range(im.height):
        for x in range(im.width):
            if mk[x, y] <= 96: continue
            tot += 1; c = px[x, y]; h, s, v = colorsys.rgb_to_hsv(c[0] / 255, c[1] / 255, c[2] / 255)
            pur += 250 / 360 <= h <= 290 / 360 and s >= 0.10 and v >= 0.25
            strict += 250 / 360 <= h <= 335 / 360 and s >= 0.18
    return (round(pur / tot, 3), round(strict / tot, 3)) if tot else (None, None)


if __name__ == '__main__':
    other = sys.argv[1]; names = sys.argv[2:] or ['Fox', 'Mole', 'TRex', 'Bunny']; res = {}
    for tag, folder in (('before', os.path.join(other, 'out')), ('after', os.path.join(HERE, 'out'))):
        nums = json.load(open(os.path.join(folder, 'miner_kit_numbers.json')))
        res[tag] = {}
        for n in names:
            hat = nums[n]['colours']['hat']; c, w, h = hat_pixels(folder, n, hat)
            r = dict(hat=hat, hat_px_80=c, hat_w_80=w, hat_h_80=h, peaks_kit=peaks(folder, n + '_miner'), peaks_bare=peaks(folder, n + '_plain'))
            if n == 'Mole':      # F3 is a Mole target in the task; the measure itself reads only colours
                (r['purple_q34'], r['purple_q34_strict']), (r['purple_q34_bare'], r['purple_q34_bare_strict']) = purple(folder, n + '_miner'), purple(folder, n + '_plain')
            res[tag][n] = r; print(tag, n, r)
    json.dump(res, open(os.path.join(HERE, 'out', 'render_measures.json'), 'w'), indent=1)
    print('WROTE', os.path.join(HERE, 'out', 'render_measures.json'))
