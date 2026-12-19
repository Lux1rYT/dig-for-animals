"""Dig for Animals: Christmas promo samples (thumbnails and icons chat, 2026-12-18). Samples for Max; nothing uploaded.

The round 3 recipe (make_launch_r3.py, Max's launch pick) with the event's rarest animal, so the store page shows the
Christmas content when the event opens (Dec 24):
- thumbnail: the avatar throws, the Candy Cane Serpent climbs out of a glowing pit in the snow; LEGENDARY pill,
  CANDY CANE SERPENT, 1 IN 10K (tools/xmas2026/christmas-2026.patch: tier Legendary, oneIn 10000); a CHRISTMAS EVENT
  ribbon top right, nothing near the bottom edge (the player count covers it);
- icon (event only, Dec 24 to the event's end): the Serpent alone on a warm burst with snow, no words.

    py art/ui/launch/make_xmas_samples.py   -> art/ui/launch/out/xmas/xmas_t5_candy_cane_serpent.jpg, xmas_icon_serpent.png
"""

import os
import random

from PIL import Image, ImageDraw, ImageFilter

import make_genre_art as G
import make_launch_art as M
import make_launch_r3 as R

W, H = R.W, R.H
OUT = os.path.join(M.OUT, "xmas")
R.CATCH["CandyCaneSerpent"] = ("Candy Cane Serpent", 0, "Legendary", "1 in 10K")


def snow(img: Image.Image, n: int, seed: int, big: float = 1.0):
    """Falling snow: soft white dots, a few larger and blurred in front."""
    rnd = random.Random(seed)
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    for _ in range(n):
        x, y = rnd.uniform(0, img.width), rnd.uniform(0, img.height * 0.85)
        r = rnd.choice([3, 4, 5, 6, 8, 11]) * big
        d.ellipse((x - r, y - r, x + r, y + r), fill=(255, 255, 255, rnd.randint(150, 235)))
    img.alpha_composite(layer.filter(ImageFilter.GaussianBlur(1.2)))


def snow_cap(img: Image.Image, top: int, depth: int = 46, seed: int = 4):
    """A lumpy white snow band over the grass line, ink outline under it."""
    rnd = random.Random(seed)
    pts = [(0, top - depth)]
    x = 0
    while x < img.width:
        x += rnd.randint(60, 130)
        pts.append((x, top - depth + rnd.randint(-14, 10)))
    bottom = []
    x = img.width
    while x > 0:
        bottom.append((x, top + rnd.randint(4, 26)))
        x -= rnd.randint(70, 140)
    bottom.append((0, top + 14))
    d = ImageDraw.Draw(img)
    d.polygon(pts + [(img.width, top - depth)] + bottom, fill=(246, 250, 255), outline=R.INK, width=6)
    d.line([(p[0], p[1] + 10) for p in pts], fill=(206, 226, 246), width=8)


def ribbon(img: Image.Image, text: str, right: int, y: int, size: int):
    f = M.font("LuckiestGuy-Regular.ttf", size)
    p = M.pill(text, f, (236, 64, 60), (168, 22, 30))
    p = p.rotate(3, resample=Image.BICUBIC, expand=True)
    img.alpha_composite(p, (right - p.width, y))


def t5_candy_cane_serpent() -> Image.Image:
    cx = 1300
    img = G.sky(51, top=(22, 56, 150), bottom=(120, 182, 246), focus=(cx, 460), clouds=False)
    sb = M.sunburst(1300, (255, 226, 160), 0.85)
    img.alpha_composite(sb, (cx - sb.width // 2, 470 - sb.height // 2))
    snow(img, 130, 7)  # behind the catch, so no flake lands on its face
    R.ground(img, 860, ["BlossomValley", "CrystalFalls", "WaferCliffs"], 80)
    snow_cap(img, 866, depth=78)
    R.place_catch(img, "CandyCaneSerpent", cx, 880, 760, (255, 196, 120), 520, max_w=900, sink=120,
                  rim=(255, 255, 255), spread=0.75, dirt=12)
    R.thrower(img, 60, 870, 460, (cx - 230, 890), lift=200)
    R.sparkles(img, [(cx - 470, 260, 86), (cx + 420, 230, 76), (cx + 520, 600, 58)])
    R.big_label(img, "CandyCaneSerpent", 560, 150, 96, line="odds")
    ribbon(img, "CHRISTMAS EVENT!", W - 40, 40, 64)
    return img.convert("RGB")


def icon_serpent() -> Image.Image:
    img = R.icon_base((255, 240, 200), (150, 20, 36), ray_color=(255, 255, 255), ray_alpha=70)
    snow_cap(img, 884, depth=60, seed=9)
    R.place_catch(img, "CandyCaneSerpent", 512, 870, 800, (255, 150, 140), 460, max_w=760, sink=110,
                  rim=(255, 255, 255), spread=0.6, dirt=8)
    snow(img, 60, 3, big=1.3)
    R.sparkles(img, [(200, 260, 80), (840, 300, 70)])
    return img.resize((512, 512), Image.LANCZOS).convert("RGB")


def main():
    os.makedirs(OUT, exist_ok=True)
    t = t5_candy_cane_serpent()
    tp = os.path.join(OUT, "xmas_t5_candy_cane_serpent.jpg")
    t.save(tp, quality=92)
    # the finished upload file (Max picked the Serpent, 2026-12-18); goes live with the event, Dec 24
    fp = os.path.join(os.path.dirname(OUT), "..", "final", "05_thumb_xmas_candy_cane_serpent.jpg")
    t.save(os.path.normpath(fp), quality=92)
    i = icon_serpent()
    ip = os.path.join(OUT, "xmas_icon_serpent.png")
    i.save(ip)
    # review sheet: thumbnail, icon at 512 and at 150 (the size players see)
    sh = Image.new("RGB", (1920 + 40 + 512, 1080), (30, 24, 26))
    sh.paste(t, (0, 0))
    sh.paste(i, (1960, 0))
    sm = i.resize((150, 150), Image.LANCZOS)
    sh.paste(sm, (1960 + 181, 560))
    sp = os.path.join(OUT, "xmas_samples_sheet.jpg")
    sh.save(sp, quality=88)
    for p in (tp, os.path.normpath(fp), ip, sp):
        print(os.path.relpath(p, M.REPO), round(os.path.getsize(p) / 1024), "KB")


if __name__ == "__main__":
    main()
