"""Dig for Animals: labelled review sheets for the long shovels, from the renders build.py wrote.

  python art/shovels_long/sheet.py <out_dir> <sheet name>

Writes <out_dir>/<name>_heroes.png (every shovel in the first set's three-quarter pose, with tier, name, rarity,
luck, triangles and height), <out_dir>/<name>_lineup.png (the line-up rows at one scale, each row from the front and
from behind; the first cell of the first row is the first set's Gilded Miner) and <out_dir>/<name>_silhouettes.png
(the modelling skill's thumbnail test: every shovel as a black shape at 64 and 128 px, and the line-up rows as shapes).
"""
import glob
import json
import os
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFont

OUT, NAME = sys.argv[1], sys.argv[2]
RARITY = {"Common": (190, 190, 190), "Uncommon": (96, 200, 96), "Rare": (80, 150, 240), "Epic": (170, 100, 240),
          "Legendary": (250, 180, 50), "Mythic": (240, 70, 90), "Secret": (255, 120, 220)}
BG = (43, 48, 59)
CELL = 300  # px per line-up cell (build.py renders 3.4 studs per 300 px)


def font(size, bold=True):
    for path in (r"C:\Windows\Fonts\arialbd.ttf" if bold else r"C:\Windows\Fonts\arial.ttf", r"C:\Windows\Fonts\segoeui.ttf"):
        if os.path.exists(path):
            return ImageFont.truetype(path, size)
    return ImageFont.load_default()


def number(v):
    return f"{v:g}" if v < 1000 else f"{v:,.0f}".replace(",", " ")


data = json.load(open(os.path.join(OUT, "shovels.json"), encoding="utf-8"))
shovels = data["shovels"]
labels = ["first set"] + [f"{s['tier']} {s['name']}" for s in shovels]  # one per line-up cell, in order

# --- heroes
W, H, PAD, LABEL = 460, 384, 8, 74
cols = 4
nrows = (len(shovels) + cols - 1) // cols
sheet = Image.new("RGB", (cols * (W + PAD) + PAD, nrows * (H + LABEL + PAD) + PAD), (24, 27, 34))
draw = ImageDraw.Draw(sheet)
for i, s in enumerate(shovels):
    x, y = PAD + (i % cols) * (W + PAD), PAD + (i // cols) * (H + LABEL + PAD)
    shot = Image.open(os.path.join(OUT, "renders", f"{s['id']}_{s['key']}.png")).convert("RGB")
    sheet.paste(shot, (x, y))
    draw.rectangle([x, y + H, x + W, y + H + LABEL], fill=BG)
    draw.rectangle([x, y + H, x + 8, y + H + LABEL], fill=RARITY[s["rarity"]])
    draw.text((x + 18, y + H + 6), f"{s['tier']}  {s['name']}", font=font(26), fill=(255, 255, 255))
    draw.text((x + 18, y + H + 40), f"{s['rarity']}   x{number(s['luck'])} luck   {s['tris']} tris   {s['height']:.1f} studs",
              font=font(18, False), fill=RARITY[s["rarity"]])
sheet.save(os.path.join(OUT, NAME + "_heroes.png"))

# --- line-up rows: front, then back, for each row
rows = sorted(glob.glob(os.path.join(OUT, "lineup_front_*.png")), key=lambda p: int(p.rsplit("_", 1)[1].split(".")[0]))
per = None
parts = []
for k, path in enumerate(rows):
    front = Image.open(path).convert("RGB")
    back = Image.open(path.replace("lineup_front_", "lineup_back_")).convert("RGB")
    per = front.width // CELL
    names = labels[k * per:(k + 1) * per]
    for view, im in (("front", front), ("from behind (what the player sees in the hand)", back)):
        band = Image.new("RGB", (im.width, 44), BG)
        d = ImageDraw.Draw(band)
        d.text((16, 10), f"Row {k + 1}, {view}", font=font(22), fill=(255, 255, 255))
        tagged = im.copy()  # each shovel is turned round where it stands, so the order is the same from behind
        dt = ImageDraw.Draw(tagged)
        for n, name in enumerate(names):
            if name:
                dt.text((n * CELL + 10, 8), name, font=font(17), fill=(220, 224, 235))
        parts += [band, tagged]
width = max(p.width for p in parts)
both = Image.new("RGB", (width, sum(p.height for p in parts)), BG)
y = 0
for p in parts:
    both.paste(p, (0, y))
    y += p.height
both.save(os.path.join(OUT, NAME + "_lineup.png"))
print("wrote", NAME + "_heroes.png", sheet.size, "and", NAME + "_lineup.png", both.size)


def silhouettes():
    """The skill's V1 test: every shovel as a solid black shape at thumbnail size (64 and 128 px), from the review
    renders build.py made with lf.render_review, plus the line-up rows as shapes, each shovel about 64 px tall."""
    review = os.path.join(OUT, "review")
    cell, pad, per_row = 150, 10, 12
    blocks = []
    for size in (64, 128):
        for r0 in range(0, len(shovels), per_row):
            chunk = shovels[r0:r0 + per_row]
            row = Image.new("RGB", (per_row * (cell + pad) + pad, size + 2 * pad), (255, 255, 255))
            for i, s in enumerate(chunk):
                path = os.path.join(review, f"Review_{s['id']}_silhouette.png")
                if os.path.exists(path):
                    im = Image.open(path).convert("RGB").resize((size, size), Image.LANCZOS)
                    row.paste(im, (pad + i * (cell + pad) + (cell - size) // 2, pad))
            blocks.append((f"three-quarter view, {size} px: tiers {chunk[0]['tier']} to {chunk[-1]['tier']}", row))
    for k, path in enumerate(rows):
        for view, p in (("front", path), ("back", path.replace("lineup_front_", "lineup_back_"))):
            im = np.asarray(Image.open(p).convert("RGB")).astype(int)
            shape = (np.abs(im - np.array(BG)).sum(axis=2) > 40)
            mask = Image.fromarray(np.where(shape, 0, 255).astype("uint8")).convert("RGB")
            tall = 74
            blocks.append((f"line-up row {k + 1}, {view}, each shovel about 64 px tall" + (" (first cell: the first set's shovel)" if k == 0 and view == "front" else ""),
                           mask.resize((int(mask.width * tall / mask.height), tall), Image.LANCZOS)))
    width = max(r.width for _, r in blocks)
    sheet2 = Image.new("RGB", (width, sum(r.height for _, r in blocks) + 30 * len(blocks)), (255, 255, 255))
    d2, y2 = ImageDraw.Draw(sheet2), 0
    for label, r in blocks:
        d2.text((8, y2 + 6), label, font=font(16), fill=(0, 0, 0))
        sheet2.paste(r, (0, y2 + 30))
        y2 += r.height + 30
    sheet2.save(os.path.join(OUT, NAME + "_silhouettes.png"))
    print("wrote", NAME + "_silhouettes.png", sheet2.size)


silhouettes()
