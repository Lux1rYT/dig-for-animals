"""Dig for Animals: genre-style launch art (the thumbnail loop, round 1+; the GUI chat, 2026-12-09).

Max sent six live "X for Animals" games to study (Snipe For Animals and five more; the findings are in the loop's
LOOP.md). The genre's thumbnails show a Roblox avatar, the game's verb, one BIG creature with its NAME and a huge
number (income per second), bright sky with speed lines, and often a row of coloured biome blocks. This builder makes
our versions from our own material only:
- the avatar is Roblox's default blocky avatar posed in Studio (art/ui/launch/src/avatar_cheer_green.jpg, keyed out);
- the layered ground is our ten biome banners (the Index's pixel art) stacked as the world's layers, deeper = rarer;
- the shovel is a spear shovel render, the animals their stud renders; the numbers are the game's real income per
  second (GameConfig.Economy: layerIncome[biome] x rarityIncome[rarity]; no mutation or size counted).

    py art/ui/launch/make_genre_art.py   -> art/ui/launch/out/g*.jpg
"""

import math
import os
import random

from PIL import Image, ImageDraw, ImageFilter

import make_launch_art as M

HERE = M.HERE
OUT = M.OUT
SRC = os.path.join(HERE, "src")
BANNERS = os.path.join(M.ART, "ui", "textures", "dig")
ICON_COIN = os.path.join(M.ART, "ui", "textures", "icons", "icon_coin.png")
W, H = 1920, 1080
INK = M.INK
YELLOW = (255, 214, 64)

# the real income per second (GameConfig.Economy), base animal
INCOME = {"Bunny": 3, "Kitsune": 75, "Unicorn": 5280, "AlbinoCrocodile": 81000, "Kraken": 324000, "StarWhale": 322500000}
LAYERS = ["BlossomValley", "CrystalFalls", "WaferCliffs", "GlowCircuit", "SudsySprings", "EmberCore", "UpsideOutback", "StarSide"]


def short(n: float) -> str:
    for div, suf in ((1e12, "T"), (1e9, "B"), (1e6, "M"), (1e3, "K")):
        if n >= div:
            v = n / div
            t = f"{v:.1f}" if v < 100 else f"{v:.0f}"
            return t.rstrip("0").rstrip(".") + suf
    return str(int(n))


def avatar(height: int, pose: str = "cheer") -> Image.Image:
    """The Studio capture of the default blocky avatar on green, keyed out, cropped, ink outline."""
    im = Image.open(os.path.join(SRC, f"avatar_{pose}_green.jpg")).convert("RGBA")
    px = im.load()
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, _ = px[x, y]
            if g > 200 and r < 110 and b < 110:
                px[x, y] = (0, 0, 0, 0)
    a = im.getchannel("A").filter(ImageFilter.MinFilter(3))
    im.putalpha(a)
    im = im.crop(a.getbbox())
    s = height / im.height
    im = im.resize((round(im.width * s), round(im.height * s)), Image.LANCZOS)
    return M.outline(im, max(5, round(height * 0.014)))


def sky(seed: int = 1, top=(36, 140, 236), bottom=(150, 214, 255), focus=(1300, 420), clouds: bool = True) -> Image.Image:
    img = M.gradient((W, H), top, bottom)
    # radial speed lines from the focus (the genre's burst), white and see-through
    rays = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(rays)
    rnd = random.Random(seed)
    cx, cy = focus
    n = 28
    for i in range(n):
        a0 = (i / n) * 2 * math.pi + rnd.uniform(-0.03, 0.03)
        a1 = a0 + rnd.uniform(0.05, 0.11)
        R = 2600
        d.polygon([(cx, cy), (cx + R * math.cos(a0), cy + R * math.sin(a0)), (cx + R * math.cos(a1), cy + R * math.sin(a1))], fill=(255, 255, 255, 46))
    img.alpha_composite(rays)
    # a few puffy clouds
    for (x, y, s) in (((170, 120, 1.0), (760, 70, 0.8), (1650, 150, 1.1)) if clouds else ()):
        c = Image.new("RGBA", (int(360 * s), int(150 * s)), (0, 0, 0, 0))
        cd = ImageDraw.Draw(c)
        for (ex, ey, er) in ((0.25, 0.6, 0.22), (0.45, 0.45, 0.28), (0.68, 0.58, 0.22), (0.5, 0.7, 0.3)):
            r = er * c.width
            cd.ellipse((ex * c.width - r, ey * c.height - r * 0.8, ex * c.width + r, ey * c.height + r * 0.8), fill=(255, 255, 255, 235))
        img.alpha_composite(c, (int(x - c.width / 2), int(y - c.height / 2)))
    return img


def strata(img: Image.Image, top: int, layers, band: int, shaft_x: int | None = None, shaft_w: int = 150):
    """The world's layers under a grass edge: each biome a band of its own banner art (pixel art), ink lines between."""
    d = ImageDraw.Draw(img)
    for i, bid in enumerate(layers):
        src = Image.open(os.path.join(BANNERS, f"banner_{bid}.png")).convert("RGBA")
        s = W / src.width
        big = src.resize((W, round(src.height * s)), Image.NEAREST)
        y0 = round(big.height * 0.42)
        strip = big.crop((0, y0, W, y0 + band))
        tint = Image.new("RGBA", strip.size, M.BIOME.get(bid, (200, 160, 110)) + (255,))
        strip = Image.blend(strip, tint, 0.3)
        img.alpha_composite(strip, (0, top + i * band))
        d.line((0, top + i * band, W, top + i * band), fill=INK, width=6)
    # the shaft the shovel drops down (a dark hole through every layer)
    if shaft_x is not None:
        d.rectangle((shaft_x - shaft_w // 2, top - 10, shaft_x + shaft_w // 2, H), fill=(32, 20, 16))
        d.line((shaft_x - shaft_w // 2, top - 10, shaft_x - shaft_w // 2, H), fill=INK, width=6)
        d.line((shaft_x + shaft_w // 2, top - 10, shaft_x + shaft_w // 2, H), fill=INK, width=6)
    # the grass edge
    g = (106, 196, 66)
    d.rectangle((0, top - 34, W, top + 4), fill=g)
    for x in range(0, W, 54):
        d.polygon([(x, top - 32), (x + 27, top - 70), (x + 54, top - 32)], fill=g)
    if shaft_x is not None:
        d.rectangle((shaft_x - shaft_w // 2, top - 74, shaft_x + shaft_w // 2, top + 6), fill=(32, 20, 16))
    d.line((0, top + 4, W, top + 4), fill=INK, width=7)


def label(img: Image.Image, name: str, income: float, cx: int, y: int, size: int = 120):
    """The creature's NAME over its income per second, the genre's two lines (our coin icon, the game's +N/s)."""
    f = M.font("LuckiestGuy-Regular.ttf", size)
    nm = M.text_img(name.upper(), f, (255, 255, 255), max(6, size // 9))
    img.alpha_composite(nm, (cx - nm.width // 2, y))
    f2 = M.font("LuckiestGuy-Regular.ttf", round(size * 1.05))
    num = M.text_img(f"+{short(income)}/S", f2, YELLOW, max(6, size // 9))
    coin = Image.open(ICON_COIN).convert("RGBA")
    ch = round(num.height * 0.95)
    coin = coin.resize((ch, ch), Image.LANCZOS)
    total = coin.width + 12 + num.width
    x0 = cx - total // 2
    yy = y + nm.height + 6
    img.alpha_composite(coin, (x0, yy + (num.height - ch) // 2))
    img.alpha_composite(num, (x0 + coin.width + 12, yy))


def shovel_dive(img: Image.Image, x: int, y: int, height: int, angle: float = 200):
    """A spear shovel flying down, a speed streak behind it."""
    sp = M.spear("Spear01_RustySpade", height)
    sp = sp.rotate(angle - 180 + 30, resample=Image.BICUBIC, expand=True)
    streak = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    sd = ImageDraw.Draw(streak)
    for k, (wd, al) in enumerate(((70, 60), (40, 110), (18, 180))):
        sd.line((x, y - height * 1.3, x, y - height * 0.25), fill=(255, 255, 255, al), width=wd)
    img.alpha_composite(streak.filter(ImageFilter.GaussianBlur(6)))
    img.alpha_composite(sp, (x - sp.width // 2, y - sp.height // 2))


def g1_throw_catch() -> Image.Image:
    """The loop of the game in one frame: the avatar at the rim, the shovel diving through the layers, a big catch."""
    img = sky(1, focus=(1380, 380))
    top = 560
    strata(img, top, LAYERS[:5], 110, shaft_x=520, shaft_w=120)
    shovel_dive(img, 520, 800, 420)
    av = avatar(330)
    img.alpha_composite(av, (170, top - av.height + 20))
    sb = M.sunburst(1250, (255, 236, 160), 0.8)
    img.alpha_composite(sb, (1380 - sb.width // 2, 470 - sb.height // 2))
    an = M.animal("Kraken", 640)
    img.alpha_composite(an, (1380 - an.width // 2, 900 - an.height))
    label(img, "Kraken", INCOME["Kraken"], 1380, 40, 112)
    return img.convert("RGB")


def g2_deepest() -> Image.Image:
    """The deepest catch: a huge Star Whale, its name and +322M/S; the avatar cheering beside it."""
    img = sky(2, top=(70, 52, 170), bottom=(40, 120, 230), focus=(1150, 520))
    top = 900
    strata(img, top, ["StarSide", "CheddarMoon"], 110)
    sb = M.sunburst(1500, (255, 240, 170), 0.85)
    img.alpha_composite(sb, (1150 - sb.width // 2, 560 - sb.height // 2))
    an = M.animal("StarWhale", 700)
    img.alpha_composite(an, (1150 - an.width // 2, 930 - an.height))
    av = avatar(360)
    img.alpha_composite(av, (90, top - av.height + 30))
    label(img, "Star Whale", INCOME["StarWhale"], 1150, 36, 120)
    tagi = M.tag("INSANE!", 70)
    img.alpha_composite(tagi, (1520, 330))
    return img.convert("RGB")


def g3_depth_vs() -> Image.Image:
    """The genre's 'LVL 1 vs LVL 9999': biome 1's Bunny at +3/S against the deep Star Whale at +322M/S."""
    img = sky(3, focus=(960, 400))
    top = 860
    strata(img, top, ["BlossomValley", "StarSide"], 110)
    d = ImageDraw.Draw(img)
    # left: the first catch
    a1 = M.animal("Bunny", 330)
    img.alpha_composite(a1, (420 - a1.width // 2, top + 10 - a1.height))
    label(img, "Biome 1", INCOME["Bunny"], 420, 140, 96)
    # right: the deep catch
    sb = M.sunburst(1200, (255, 240, 170), 0.8)
    img.alpha_composite(sb, (1440 - sb.width // 2, 560 - sb.height // 2))
    a2 = M.animal("StarWhale", 560)
    img.alpha_composite(a2, (1440 - a2.width // 2, top + 20 - a2.height))
    label(img, "Biome 8", INCOME["StarWhale"], 1440, 60, 110)
    # the arrow between them
    ax, ay = 900, 520
    pts = [(ax - 150, ay - 38), (ax + 40, ay - 38), (ax + 40, ay - 95), (ax + 170, ay), (ax + 40, ay + 95), (ax + 40, ay + 38), (ax - 150, ay + 38)]
    d.polygon(pts, fill=INK)
    inner = [(px - 0.06 * (px - ax), py - 0.12 * (py - ay)) for px, py in pts]
    d.polygon([(x + 4, y) for x, y in inner], fill=(255, 92, 70))
    av = avatar(250)
    img.alpha_composite(av, (760, top + 20 - av.height))
    return img.convert("RGB")


# ---------------------------------------------------------------- round 2 (the critic and the players' picks)

def blocks(img: Image.Image, y_top: int, items, size: int = 150, x0: int = 0, pit: int | None = None):
    """A row of voxel blocks, one a biome (the genre's coloured zone blocks; ours are the world's layers), a grass cap on
    the first; `pit` is the block with the hole the shovel goes down. Returns the pit's opening centre."""
    d = ImageDraw.Draw(img)
    depth = round(size * 0.32)
    hole = None
    for i, bid in enumerate(items):
        c = M.BIOME.get(bid, (200, 160, 110))
        x = x0 + i * size
        top = tuple(min(255, round(v * 1.18 + 20)) for v in c)
        side = tuple(round(v * 0.72) for v in c)
        # front face with the biome's banner texture, the top face lighter
        src = Image.open(os.path.join(BANNERS, f"banner_{bid}.png")).convert("RGBA")
        tex = src.crop((40, 30, 40 + 70, 30 + 70)).resize((size, size), Image.NEAREST)
        tex = Image.blend(tex, Image.new("RGBA", tex.size, c + (255,)), 0.45)
        img.alpha_composite(tex, (x, y_top + depth))
        d.polygon([(x, y_top + depth), (x + depth, y_top), (x + size + depth, y_top), (x + size, y_top + depth)], fill=top, outline=INK)
        d.rectangle((x, y_top + depth, x + size, y_top + depth + size), outline=INK, width=5)
        if i == pit:
            cx, cy = x + size // 2 + depth // 2, y_top + depth // 2
            d.ellipse((cx - size * 0.34, cy - depth * 0.36, cx + size * 0.34, cy + depth * 0.36), fill=(30, 18, 14), outline=INK, width=4)
            hole = (cx, cy)
    d.line((x0, y_top + depth, x0 + len(items) * size, y_top + depth), fill=INK, width=5)
    return hole


def arc(img: Image.Image, p0, p1, lift: int = 260):
    """The throw's bright arc from the hand to the pit (a curve with a glow), the genre's motion trail."""
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    (x0, y0), (x1, y1) = p0, p1
    mx, my = (x0 + x1) / 2, min(y0, y1) - lift
    pts = []
    for k in range(41):
        t = k / 40
        x = (1 - t) ** 2 * x0 + 2 * (1 - t) * t * mx + t ** 2 * x1
        y = (1 - t) ** 2 * y0 + 2 * (1 - t) * t * my + t ** 2 * y1
        pts.append((x, y))
    for wd, col in ((46, (255, 210, 60, 120)), (26, (255, 236, 140, 220)), (10, (255, 255, 255, 255))):
        d.line(pts, fill=col, width=wd, joint="curve")
    img.alpha_composite(layer.filter(ImageFilter.GaussianBlur(2)))
    return pts


def dirt_burst(img: Image.Image, cx: int, cy: int, scale: float = 1.0, seed: int = 4):
    rnd = random.Random(seed)
    d = ImageDraw.Draw(img)
    for _ in range(26):
        a = rnd.uniform(math.pi * 1.05, math.pi * 1.95)
        r = rnd.uniform(60, 220) * scale
        x, y = cx + math.cos(a) * r, cy + math.sin(a) * r * 0.8
        s_ = rnd.uniform(14, 30) * scale
        col = rnd.choice([(122, 84, 52), (150, 104, 64), (96, 64, 40)])
        d.rectangle((x - s_, y - s_, x + s_, y + s_), fill=col, outline=INK, width=3)


def cosmic(seed: int = 5) -> Image.Image:
    img = M.gradient((W, H), (40, 14, 90), (24, 70, 190))
    rnd = random.Random(seed)
    d = ImageDraw.Draw(img)
    for _ in range(140):
        x, y, r = rnd.uniform(0, W), rnd.uniform(0, H * 0.75), rnd.choice((2, 2, 3, 4))
        d.ellipse((x - r, y - r, x + r, y + r), fill=(255, 255, 255, 230))
    neb = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    nd = ImageDraw.Draw(neb)
    nd.ellipse((900, 80, 1900, 820), fill=(255, 90, 220, 90))
    nd.ellipse((1050, 180, 1750, 720), fill=(120, 220, 255, 90))
    img.alpha_composite(neb.filter(ImageFilter.GaussianBlur(90)))
    rays = sky(seed, top=(0, 0, 0), bottom=(0, 0, 0), focus=(1380, 440), clouds=False)
    a = rays.convert("L").point(lambda v: min(255, v * 2))
    w = Image.new("RGBA", (W, H), (255, 255, 255, 255))
    w.putalpha(a.point(lambda v: v // 3))
    img.alpha_composite(w)
    return img


def r2_catch(animal_id: str, name: str, income: float, bg: str = "sky", shovel_id: str = "Spear01_RustySpade") -> Image.Image:
    img = sky(7, focus=(1380, 430)) if bg == "sky" else cosmic(7)
    cx = 1390
    sb = M.sunburst(1300, (255, 238, 150), 0.85)
    img.alpha_composite(sb, (cx - sb.width // 2, 470 - sb.height // 2))
    # the ground under the block row (soil down to the bottom edge)
    gd = ImageDraw.Draw(img)
    gd.rectangle((0, 840, W, H), fill=(92, 60, 40))
    gd.rectangle((0, 980, W, H), fill=(70, 44, 30))
    hole = blocks(img, 700, ["BlossomValley", "CrystalFalls", "WaferCliffs", "GlowCircuit", "SudsySprings", "EmberCore", "UpsideOutback", "StarSide", "CheddarMoon", "VoidIsles", "BlossomValley", "CrystalFalls", "WaferCliffs"], 150, x0=-40, pit=4)
    # the catch rises out of the ground beside the pit (ending A: the animal bursts out where the shovel stops)
    an = M.animal(animal_id, 600)
    dirt_burst(img, cx, 760, 1.2)
    img.alpha_composite(an, (cx - an.width // 2, 800 - an.height))
    # the avatar on the left, mid-throw: the arc from its raised hand into the pit, the shovel diving in
    av = avatar(560, "throw")
    ax, ay = 40, 760 - av.height
    img.alpha_composite(av, (ax, ay))
    hand = (ax + round(av.width * 0.2), ay + round(av.height * 0.12))
    arc(img, hand, (hole[0], hole[1] - 20), lift=230)
    # the shovel diving blade first into the pit (the render's blade points down-left: turn it 45 degrees to point down)
    sp = M.spear(shovel_id, 330).rotate(45, resample=Image.BICUBIC, expand=True)
    sp = sp.crop(sp.getchannel("A").getbbox())
    img.alpha_composite(sp, (hole[0] - sp.width // 2, hole[1] + 18 - sp.height))
    label(img, name, income, cx, 34, 118)
    return img.convert("RGB")


def icon_hero(animal_id: str, burst_top, burst_bottom, shovel: str = "Spear01_RustySpade", with_avatar: bool = False) -> Image.Image:
    S = 1024
    img = M.gradient((S, S), burst_top, burst_bottom)
    rays = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(rays)
    cx, cy = S // 2, round(S * 0.45)
    for i in range(24):
        a0 = i / 24 * 2 * math.pi
        a1 = a0 + 0.13
        d.polygon([(cx, cy), (cx + 1600 * math.cos(a0), cy + 1600 * math.sin(a0)), (cx + 1600 * math.cos(a1), cy + 1600 * math.sin(a1))], fill=(255, 255, 255, 60))
    img.alpha_composite(rays)
    sp = M.spear(shovel, round(S * 0.7)).rotate(-20, resample=Image.BICUBIC, expand=True)
    img.alpha_composite(sp, (round(S * 0.02), round(S * 0.18)))
    an = M.animal(animal_id, round(S * (0.62 if with_avatar else 0.74)))
    fit = S * (0.72 if with_avatar else 0.94)
    if an.width > fit:
        k = fit / an.width
        an = an.resize((round(an.width * k), round(an.height * k)), Image.LANCZOS)
    ax = S - an.width - round(S * 0.02) if with_avatar else (S - an.width) // 2 + round(S * 0.06)
    img.alpha_composite(an, (ax, S - an.height - round(S * 0.08)))
    if with_avatar:
        av = avatar(round(S * 0.5), "cheer")
        img.alpha_composite(av, (round(S * 0.02), S - av.height - round(S * 0.06)))
    return img.resize((512, 512), Image.LANCZOS).convert("RGB")


def main():
    os.makedirs(OUT, exist_ok=True)
    r2 = (("r2a_starwhale_sky", lambda: r2_catch("StarWhale", "Star Whale", INCOME["StarWhale"])),
          ("r2b_kraken_sky", lambda: r2_catch("Kraken", "Kraken", INCOME["Kraken"])),
          ("r2c_starwhale_cosmic", lambda: r2_catch("StarWhale", "Star Whale", INCOME["StarWhale"], bg="cosmic")))
    for name, fn in r2:
        p = os.path.join(OUT, name + ".jpg")
        fn().save(p, quality=92)
        print(os.path.relpath(p, M.REPO), round(os.path.getsize(p) / 1024), "KB")
    for name, fn in (("icon_i1_starwhale", lambda: icon_hero("StarWhale", (150, 60, 230), (60, 20, 140))),
                     ("icon_i2_kraken", lambda: icon_hero("Kraken", (255, 160, 40), (230, 70, 30))),
                     ("icon_i3_avatar_starwhale", lambda: icon_hero("StarWhale", (40, 150, 240), (20, 80, 200), with_avatar=True))):
        p = os.path.join(OUT, name + ".png")
        fn().save(p)
        print(os.path.relpath(p, M.REPO))


def main_r1():
    os.makedirs(OUT, exist_ok=True)
    for name, fn in (("g1_throw_catch", g1_throw_catch), ("g2_deepest", g2_deepest), ("g3_depth_vs", g3_depth_vs)):
        p = os.path.join(OUT, name + ".jpg")
        fn().save(p, quality=92)
        print(os.path.relpath(p, M.REPO), round(os.path.getsize(p) / 1024), "KB")


if __name__ == "__main__":
    main()
