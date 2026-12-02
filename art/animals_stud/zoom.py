"""py zoom.py Name [view=q34] -> out/Name/zoom_<view>.png : the animal cropped to its silhouette and scaled up"""
import sys, os
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__))
name = sys.argv[1]; views = sys.argv[2:] or ['q34']
tiles = []
for v in views:
    p = os.path.join(HERE, 'out', name, 'render', 'view_%s_ol.png' % v if not v.startswith('pose') else v + '_ol.png')
    im = Image.open(p).convert('RGB'); m = Image.open(p.replace('_ol.png', '_mask.png')).getchannel('A')
    bb = m.getbbox(); pad = 24
    bb = (max(0, bb[0] - pad), max(0, bb[1] - pad), min(im.width, bb[2] + pad), min(im.height, bb[3] + pad))
    c = im.crop(bb); k = min(900 / c.width, 700 / c.height); tiles.append(c.resize((int(c.width * k), int(c.height * k)), Image.LANCZOS))
W = sum(t.width for t in tiles); H = max(t.height for t in tiles)
s = Image.new('RGB', (W, H), (30, 30, 36)); x = 0
for t in tiles: s.paste(t, (x, 0)); x += t.width
out = os.path.join(HERE, 'out', name, 'zoom_%s.png' % '_'.join(views)); s.save(out); print(out)
