"""True-scale size chart: every accepted animal's side view at its REAL-LIFE size (as the game builds it), smallest
to biggest, all at the same pixels per stud, beside a player block.
py sizechart.py <out.png> [px_per_stud=12] [--sizes real_sizes.csv] [--design] [--min STUDS] [--max STUDS]
  --design       draw the models at their design size instead (the chart of 2026-12-01)
  --min / --max  only animals whose longest shown side lies in that range (for a zoomed chart of the small ones)
The size rule is read from roblox/StudAnimals/VariantConfig.luau (TrueSize), the metres from real_sizes.csv."""
import sys, os, json, glob, csv, re
from PIL import Image, ImageDraw, ImageFont, ImageFilter
HERE = os.path.dirname(os.path.abspath(__file__))
args = sys.argv[1:]
def opt(flag, default=None):
    if flag in args:
        i = args.index(flag); v = args[i + 1]; del args[i:i + 2]; return v
    return default
sizes_path = opt('--sizes', os.path.join(HERE, 'real_sizes.csv'))
lo = float(opt('--min', 0)); hi = float(opt('--max', 1e9))
design = '--design' in args
if design: args.remove('--design')
outp = args[0]; PPS = float(args[1]) if len(args) > 1 else 12.0

cfg = open(os.path.join(HERE, 'roblox', 'StudAnimals', 'VariantConfig.luau'), encoding='utf8').read()
block = cfg[cfg.index('TrueSize = {'):]
def num(key):
    m = re.search(r'\b%s\s*=\s*([0-9./ ]+)' % key, block); return eval(m.group(1))
SPM, MINS, BLEND, WITHIN = num('studsPerMetre'), num('minStuds'), num('blend'), num('trueWithin')
real = {}
if os.path.exists(sizes_path) and not design:
    for r in csv.DictReader(open(sizes_path, encoding='utf-8-sig')):
        try: real[r['name'].strip()] = (float(r['metres']), r['measure'].strip().lower())
        except (ValueError, KeyError): pass
roster = None; rp = os.path.join(HERE, 'roster.txt')
if os.path.exists(rp): roster = [l.strip() for l in open(rp, encoding='utf8') if l.strip() and not l.startswith('#')]

def true_scale(m):
    s = m['size']
    if m['name'] not in real: return 1.0, None, True, 'length'
    metres, measure = real[m['name']]
    dim = s['height'] if measure == 'height' else s['width'] if measure in ('wingspan', 'width') else s['length']
    true = metres * SPM
    longest = max(s['width'], s['length'], s['height']) * true / dim      # the minimum is for the longest side
    studs = true * (longest ** BLEND + MINS ** BLEND) ** (1 / BLEND) / longest if MINS > 0 else true
    return studs / dim, metres, studs <= true * (1 + WITHIN), measure

metas = [json.load(open(p)) for p in glob.glob(os.path.join(HERE, 'out', '*', 'meta.json'))]
metas = [m for m in metas if m.get('ok') and (roster is None or m['name'] in roster)]
items = []
for m in metas:
    k, metres, exact, measure = true_scale(m); s = m['size']; m['measure'] = measure
    longest = max(s['width'], s['length'], s['height']) * k
    if lo <= longest <= hi: items.append((longest, m, k, metres, exact))
items.sort(key=lambda t: t[0])
try: font = ImageFont.truetype('arialbd.ttf', 15); small = ImageFont.truetype('arial.ttf', 13); big = ImageFont.truetype('arialbd.ttf', 26)
except Exception: font = small = big = ImageFont.load_default()
cuts = []
for longest, m, k, metres, exact in items:
    s = m['size']; ext = max(s['width'], s['length'], s['height']); src_pps = 900 / (ext * 1.15 + 1.3)
    p = os.path.join(HERE, 'out', m['name'], 'render', 'view_side_ol.png')
    im = Image.open(p).convert('RGB'); mask = Image.open(p.replace('_ol.png', '_mask.png')).getchannel('A').point(lambda v: 255 if v > 128 else 0)
    a = mask.filter(ImageFilter.MaxFilter(9)); bb = a.getbbox()
    rgba = im.convert('RGBA'); rgba.putalpha(a); c = rgba.crop(bb); z = PPS * k / src_pps
    c = c.resize((max(1, round(c.width * z)), max(1, round(c.height * z))), Image.LANCZOS)
    cuts.append((m, c, k, metres, exact))
W = 2400; pad = 22; rows = []; row = []; x = 120
for it in cuts:
    c = it[1]; w = max(c.width, 118)
    if row and x + w + pad > W: rows.append(row); row = []; x = 120
    row.append(it + (x,)); x += w + pad
if row: rows.append(row)
HEAD = 74
heights = [max(c.height for _, c, _, _, _, _ in r) + 66 for r in rows]
sheet = Image.new('RGB', (W, HEAD + sum(heights) + 16), (236, 240, 246)); d = ImageDraw.Draw(sheet)
title = 'Design sizes' if design else 'Real-life sizes, as the game builds them (1 stud = %.2f m)' % (1 / SPM)
d.text((20, 12), title, fill=(20, 24, 36), font=big)
if not design:
    d.text((20, 46), 'Bold = the size named under it is true to life (the other sides follow the stylised model). Grey = a small animal shown bigger than life so it can be seen (nothing is smaller than %g studs); its real size is in brackets.' % MINS, fill=(70, 76, 96), font=small)
y = HEAD
for r, h in zip(rows, heights):
    base = y + h - 50
    d.rectangle((0, base, W, base + 6), fill=(120, 200, 96))
    # a blocky player 5.5 studs tall, front view (the same figure as in the Studio preview place)
    u = PPS; cx = 34 + 2.1 * u; ink = (40, 40, 50)
    def blk(x0, y0, x1, y1, col):  # studs from the figure's centre line and the ground
        d.rectangle((round(cx + x0 * u), round(base - y1 * u), round(cx + x1 * u), round(base - y0 * u)), fill=col, outline=ink, width=1)
    blk(-1.05, 0, -0.02, 2.2, (75, 151, 75)); blk(0.02, 0, 1.05, 2.2, (75, 151, 75))             # legs
    blk(-1.08, 2.2, 1.08, 4.3, (13, 105, 172))                                                  # torso
    blk(-2.1, 2.2, -1.1, 4.3, (245, 205, 48)); blk(1.1, 2.2, 2.1, 4.3, (245, 205, 48))           # arms
    blk(-0.65, 4.3, 0.65, 5.5, (245, 205, 48))                                                  # head
    d.text((20, base + 10), 'player', fill=(60, 60, 70), font=small)
    d.text((20, base + 25), '%.1f m' % (5.5 / SPM), fill=(90, 90, 110), font=small)
    for m, c, k, metres, exact, x in r:
        sheet.paste(c, (x, base - c.height), c)
        d.text((x, base + 9), m['title'], fill=(30, 30, 40) if exact or design else (96, 100, 116), font=font)
        s = m['size']
        if design or metres is None: line = '%.0f x %.0f studs' % (s['length'] * k, s['height'] * k)
        elif exact:
            word, dim = {'height': ('tall', s['height']), 'wingspan': ('wingspan', s['width']), 'width': ('wide', s['width'])}.get(m['measure'], ('long', s['length']))
            line = '%.3g m %s  (%.0f studs)' % (metres, word, dim * k)
        else: line = '%.0f studs  (real %.2g m)' % (max(s['width'], s['length'], s['height']) * k, metres)
        d.text((x, base + 27), line, fill=(60, 64, 84), font=small)
    y += h
os.makedirs(os.path.dirname(os.path.abspath(outp)), exist_ok=True)
sheet.save(outp); print('SIZECHART', outp, sheet.size, len(cuts), 'animals; studs per metre %.3f, floor %.1f studs, blend %.1f' % (SPM, MINS, BLEND))
