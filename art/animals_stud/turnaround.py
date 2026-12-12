"""py turnaround.py Name [--head VIEW:x0,y0,x1,y1] [--feature VIEW:x0,y0,x1,y1] [--feature-label TEXT]
-> out/Name/turnaround.png : a six-panel sheet like Max's reference sheets (front, side, back, 3/4, head detail,
feature detail) on a dark background, built from build.py's outlined renders, with a size strip under it: the side
view at the size the game builds it (TrueSize in roblox/StudAnimals/VariantConfig.luau, metres from real_sizes.csv)
beside the 1.5 m player (the blocky figure of sizechart.py and the Studio preview place).

The two detail panels are crops of a view, given as fractions of the animal's own bounding box in that view
(0,0 = top left of the silhouette, 1,1 = bottom right). Defaults: the head = the top front of the 3/4 view,
the feature = the whole 3/4 view."""
import sys, os, csv, json, re
from PIL import Image, ImageDraw, ImageFilter, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
BG = (27, 29, 36)
TILE = (560, 500)                      # each panel
LABEL_H = 64


def view(name, v):
    """the outlined render on the sheet's dark background (the mask, grown a little, keeps the outline)"""
    p = os.path.join(HERE, 'out', name, 'render', 'view_%s_ol.png' % v)
    im = Image.open(p).convert('RGB')
    m = Image.open(p.replace('_ol.png', '_mask.png')).getchannel('A')
    im = Image.composite(im, Image.new('RGB', im.size, BG), m.filter(ImageFilter.MaxFilter(9)))
    return im, m.getbbox()


def fit(im, box, pad=0.06):
    """crop box (pixels) from im with a margin, scaled to fill a panel"""
    x0, y0, x1, y1 = box
    w, h = x1 - x0, y1 - y0; px, py = w * pad, h * pad
    c = im.crop((max(0, int(x0 - px)), max(0, int(y0 - py)), min(im.width, int(x1 + px)), min(im.height, int(y1 + py))))
    k = min(TILE[0] / c.width, TILE[1] / c.height)
    c = c.resize((max(1, int(c.width * k)), max(1, int(c.height * k))), Image.LANCZOS)
    tile = Image.new('RGB', TILE, BG); tile.paste(c, ((TILE[0] - c.width) // 2, (TILE[1] - c.height) // 2))
    return tile


def detail(name, spec):
    v, nums = spec.split(':'); f = [float(t) for t in nums.split(',')]
    im, bb = view(name, v); W, H = bb[2] - bb[0], bb[3] - bb[1]
    return fit(im, (bb[0] + f[0] * W, bb[1] + f[1] * H, bb[0] + f[2] * W, bb[1] + f[3] * H), pad=0.02)


def font(size):
    for f in ('arialbd.ttf', 'arial.ttf', 'DejaVuSans-Bold.ttf'):
        try: return ImageFont.truetype(f, size)
        except OSError: pass
    return ImageFont.load_default()


def true_k(name):
    """shown studs per model stud in the game, by the same rule as sizechart.py; None if the animal has no real size"""
    cfg = open(os.path.join(HERE, 'roblox', 'StudAnimals', 'VariantConfig.luau'), encoding='utf8').read()
    block = cfg[cfg.index('TrueSize = {'):]
    num = lambda key: eval(re.search(r'\b%s\s*=\s*([0-9./ ]+)' % key, block).group(1))
    SPM, MINS, BLEND = num('studsPerMetre'), num('minStuds'), num('blend')
    s = json.load(open(os.path.join(HERE, 'out', name, 'meta.json')))['size']
    rows = list(csv.DictReader(open(os.path.join(HERE, 'real_sizes.csv'), encoding='utf-8-sig')))
    if os.path.exists(os.path.join(HERE, 'sample_sizes.csv')):     # animals in a sample, not yet on the roster
        rows += list(csv.DictReader(open(os.path.join(HERE, 'sample_sizes.csv'), encoding='utf-8-sig')))
    for r in rows:
        if r['name'].strip() == name:
            metres, measure = float(r['metres']), r['measure'].strip().lower(); break
    else:
        return None, None, None
    dim = s['height'] if measure == 'height' else s['width'] if measure in ('wingspan', 'width') else s['length']
    true = metres * SPM; longest = max(s.values()) * true / dim
    studs = true * (longest ** BLEND + MINS ** BLEND) ** (1 / BLEND) / longest if MINS > 0 else true
    return studs / dim, metres, measure


def size_strip(name, W, H=300):
    """the side view at its in-game size beside the 5.5-stud (1.5 m) player, on one ground line"""
    k, metres, measure = true_k(name)
    strip = Image.new('RGB', (W, H), BG); d = ImageDraw.Draw(strip)
    if k is None:
        return strip
    s = json.load(open(os.path.join(HERE, 'out', name, 'meta.json')))['size']
    src_pps = 900 / (max(s.values()) * 1.15 + 1.3)                      # the renders' pixels per model stud
    im, bb = view(name, 'side'); c = im.crop(bb)
    aw, ah = c.width / src_pps * k, c.height / src_pps * k              # shown studs
    ground, top, left = H - 54, 24, 60
    pps = min((ground - top) / max(5.5, ah), (W - 2 * left) / (4.2 + 1.5 + aw))
    d.rectangle((0, ground, W, ground + 5), fill=(92, 150, 80))
    cx = left + 2.1 * pps; ink = (20, 20, 26)
    def blk(x0, y0, x1, y1, col):
        d.rectangle((round(cx + x0 * pps), round(ground - y1 * pps), round(cx + x1 * pps), round(ground - y0 * pps)), fill=col, outline=ink, width=2)
    blk(-1.05, 0, -0.02, 2.2, (75, 151, 75)); blk(0.02, 0, 1.05, 2.2, (75, 151, 75))           # legs
    blk(-1.08, 2.2, 1.08, 4.3, (13, 105, 172))                                                # torso
    blk(-2.1, 2.2, -1.1, 4.3, (245, 205, 48)); blk(1.1, 2.2, 2.1, 4.3, (245, 205, 48))         # arms
    blk(-0.65, 4.3, 0.65, 5.5, (245, 205, 48))                                                # head
    z = pps * k / src_pps; c = c.resize((max(1, round(c.width * z)), max(1, round(c.height * z))), Image.LANCZOS)
    strip.paste(c, (round(cx + (2.1 + 1.5) * pps), ground - c.height))
    f = font(24); word = {'height': 'tall', 'wingspan': 'wingspan', 'width': 'wide'}.get(measure, 'long')
    d.text((left, ground + 14), 'player 1.5 m', fill=(236, 236, 240), font=f)
    true = metres / 0.28; shown = k * {'height': s['height'], 'wingspan': s['width'], 'width': s['width']}.get(measure, s['length'])
    if shown > true * 1.05: t = 'SIZE IN GAME: real %g m %s, shown at %.1f studs (the game minimum)' % (metres, word, shown)
    else: t = 'SIZE IN GAME: %g m %s (%.1f studs)' % (metres, word, shown)
    d.text((round(cx + (2.1 + 1.5) * pps), ground + 14), t, fill=(236, 236, 240), font=f)
    return strip


def main():
    a = sys.argv[1:]; name = a[0]
    opt = {a[i]: a[i + 1] for i in range(1, len(a) - 1, 2)}
    panels = []
    for v, lab in (('front', 'FRONT VIEW'), ('side', 'SIDE VIEW'), ('back', 'BACK VIEW'), ('q34', '3/4 VIEW')):
        im, bb = view(name, v); panels.append((fit(im, bb), lab))
    panels.append((detail(name, opt.get('--head', 'q34:0,0,0.55,0.55')), 'HEAD DETAIL'))
    panels.append((detail(name, opt.get('--feature', 'q34:0,0,1,1')), opt.get('--feature-label', 'FEATURE DETAIL').upper()))
    STRIP = 300
    sheet = Image.new('RGB', (TILE[0] * 3, (TILE[1] + LABEL_H) * 2 + STRIP), BG)
    sheet.paste(size_strip(name, TILE[0] * 3, STRIP), (0, (TILE[1] + LABEL_H) * 2))
    d = ImageDraw.Draw(sheet); f = font(30)
    for i, (t, lab) in enumerate(panels):
        x, y = (i % 3) * TILE[0], (i // 3) * (TILE[1] + LABEL_H)
        sheet.paste(t, (x, y))
        w = d.textlength(lab, font=f); d.text((x + (TILE[0] - w) / 2, y + TILE[1] + 14), lab, fill=(236, 236, 240), font=f)
    out = os.path.join(HERE, 'out', name, 'turnaround.png'); sheet.save(out); print(out)


if __name__ == '__main__':
    main()
