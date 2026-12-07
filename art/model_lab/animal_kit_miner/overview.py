"""Three overview images from the previews (system Python + Pillow; reads and writes only ./out):
  out/hero_miner_kit.png   the four preview animals in the kit, three-quarter view, bare below (the Bunny is the held-out test)
  out/far_plot80.png       the four at 80 studs in the game (crop, enlarged where small), kit above, bare below
  out/silhouettes.png      black silhouettes at 64 px, kit above, bare below"""
import os, json
from PIL import Image, ImageDraw
import sheet as S
names = ['Fox', 'Mole', 'TRex', 'Bunny']; T = 520
hero = Image.new('RGB', (len(names) * T, 2 * T), S.BG)
far = Image.new('RGB', (len(names) * 400, 2 * 300), S.BG)
sil = Image.new('RGB', (len(names) * 220, 2 * 110), 'white')
for i, n in enumerate(names):
    meta = json.load(open(os.path.join(S.OUT, n + '_miner', 'plot.json')))
    for r, v in enumerate(('_miner', '_plain')):
        hero.paste(S.label(S.tile(S.view(n + v, 'view_q34'), T, T), '%s  %s' % (n, 'Miner kit' if r == 0 else 'bare')), (i * T, r * T))
        c, f, _ = S.crop_plot(n + v, '80', meta)
        far.paste(S.label(c, '%s  80 studs, %s  (x%.1f)' % (n, 'kit' if r == 0 else 'bare', f)), (i * 400, r * 300))
        s, _ = S.silhouette(n + v, 'view_q34', 64); sil.paste(s, (i * 220 + 10, r * 110 + 30))
        ImageDraw.Draw(sil).text((i * 220 + 10, r * 110 + 8), '%s %s, 64 px' % (n, 'kit' if r == 0 else 'bare'), fill=(0, 0, 0))
for im, f in ((hero, 'hero_miner_kit.png'), (far, 'far_plot80.png'), (sil, 'silhouettes.png')):
    im.save(os.path.join(S.OUT, f)); print('WROTE', os.path.join(S.OUT, f), im.size)
