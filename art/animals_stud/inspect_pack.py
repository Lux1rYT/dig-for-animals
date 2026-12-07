"""py inspect_pack.py Name [Neighbour ...]
-> out/Name/inspect/silhouettes_40px.png : black silhouettes of the four views (front, side, back, 3/4), each scaled to
   40 pixels tall as the modelling guide's silhouette test asks, for the animal (top row) and its neighbours, then
   blown up 3 times with no smoothing so a reviewer can see the 40-pixel shapes.
-> out/Name/inspect/grey_sheet.png : build.py's render sheet in greyscale, for the value check (rule 15).
Uses only build.py's renders (out/<Name>/render/view_*_mask.png and out/<Name>/sheet.png); changes nothing else."""
import sys, os
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
VIEWS = ('front', 'side', 'back', 'q34')
H, PAD, K = 40, 8, 3


def sil(name, v):
    m = Image.open(os.path.join(HERE, 'out', name, 'render', 'view_%s_mask.png' % v)).getchannel('A')
    m = m.crop(m.getbbox())
    w = max(1, round(m.width * H / m.height))
    m = m.resize((w, H), Image.BILINEAR).point(lambda a: 255 if a > 127 else 0)
    im = Image.new('L', m.size, 255); im.paste(0, mask=m)
    return im


def main():
    names = sys.argv[1:]
    out = os.path.join(HERE, 'out', names[0], 'inspect'); os.makedirs(out, exist_ok=True)
    rows = [[sil(n, v) for v in VIEWS] for n in names]
    colw = [max(r[i].width for r in rows) for i in range(len(VIEWS))]
    lab = 90
    W = lab + sum(colw) + PAD * (len(VIEWS) + 1); Ht = len(rows) * (H + PAD) + PAD
    sheet = Image.new('L', (W, Ht), 255)
    for j, r in enumerate(rows):
        x = lab + PAD
        for i, im in enumerate(r):
            sheet.paste(im, (x, PAD + j * (H + PAD))); x += colw[i] + PAD
    sheet = sheet.resize((W * K, Ht * K), Image.NEAREST).convert('RGB')
    d = ImageDraw.Draw(sheet)
    try: f = ImageFont.truetype('arial.ttf', 22)
    except OSError: f = ImageFont.load_default()
    for j, n in enumerate(names):
        d.text((6, (PAD + j * (H + PAD)) * K + 40), n, fill=(200, 30, 30), font=f)
    p = os.path.join(out, 'silhouettes_40px.png'); sheet.save(p); print(p)
    g = Image.open(os.path.join(HERE, 'out', names[0], 'sheet.png')).convert('L')
    p = os.path.join(out, 'grey_sheet.png'); g.save(p); print(p)


if __name__ == '__main__':
    main()
