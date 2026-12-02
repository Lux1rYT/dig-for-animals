"""Lineup sheets: one 3/4 (or other) view per animal with its name, triangles and way of moving.
py lineup.py <out.png> [--view q34|front|side|back|pose] [--cols 4] Name Name ...   (no names = every built animal)"""
import sys, os, json, glob
from PIL import Image, ImageDraw, ImageFont
HERE = os.path.dirname(os.path.abspath(__file__))
args = sys.argv[1:]; view = 'q34'; cols = 4; cell = 440
if '--view' in args: i = args.index('--view'); view = args[i + 1]; del args[i:i + 2]
if '--cols' in args: i = args.index('--cols'); cols = int(args[i + 1]); del args[i:i + 2]
if '--cell' in args: i = args.index('--cell'); cell = int(args[i + 1]); del args[i:i + 2]
outp = args[0]; names = args[1:] or sorted(os.path.basename(os.path.dirname(p)) for p in glob.glob(os.path.join(HERE, 'out', '*', 'meta.json')))
try: font = ImageFont.truetype('arialbd.ttf', 20); small = ImageFont.truetype('arial.ttf', 16)
except Exception: font = small = ImageFont.load_default()
rows = (len(names) + cols - 1) // cols
sheet = Image.new('RGB', (cols * cell, rows * (cell + 52)), (28, 30, 36)); d = ImageDraw.Draw(sheet)
for i, n in enumerate(names):
    o = os.path.join(HERE, 'out', n); m = json.load(open(os.path.join(o, 'meta.json')))
    if view == 'pose': c = sorted(glob.glob(os.path.join(o, 'render', 'pose_*_ol.png')))
    else: c = [os.path.join(o, 'render', 'view_%s_ol.png' % view)]
    x, y = (i % cols) * cell, (i // cols) * (cell + 52)
    if c and os.path.exists(c[0]): sheet.paste(Image.open(c[0]).convert('RGB').resize((cell, cell), Image.LANCZOS), (x, y))
    over = m['tris'] > (1200 if m['tier'] == 'normal' else 3600)
    d.text((x + 8, y + cell + 4), m['title'], fill=(255, 255, 255), font=font)
    d.text((x + 8, y + cell + 28), '%d tris  %d boxes  %s  %s' % (m['tris'], m['boxes'], m['move'], m['rarity']), fill=(255, 120, 120) if over else (170, 200, 230), font=small)
os.makedirs(os.path.dirname(os.path.abspath(outp)), exist_ok=True); sheet.save(outp); print('LINEUP', outp, len(names))
