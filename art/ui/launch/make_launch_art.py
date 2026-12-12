"""Dig for Animals: launch art drafts (the GUI chat, 2026-12-09, for the Christmas launch plan).

Builds the game icon options (512 x 512) and the store thumbnails (1920 x 1080) from the game's own material only:
- the backgrounds are real Studio captures of the biomes (the world chat's art/world/screens), not paintings;
- the animals are the stud animals' own three-quarter renders (art/animals_stud/out/<id>/render), cut with their masks
  and given the GUI's ink outline;
- the words are the game's fonts (Luckiest Guy and Fredoka One, Studio's own copies) in the GUI's look: the wooden
  title sign, rarity chips in Theme.Rarity, luck tags in Theme.Swatch, the "1 in N" odds as the catch card writes them
  (GameConfig.Roll's final table, 2026-12-08);
- the sunburst is the GUI's own (art/ui/upload/dfa_ui_sunburst.png).
So each thumbnail shows a real catch: the biome, its rarest animal, the rarity and the odds the game shows for it.
Distinct from Dig for Pets (avatar with a metal detector on sand, a capybara; a crystal egg in a dirt pit) and Dig for
Dinos! (first-person arms and pickaxe, a crystal skeleton in a dark blue cave): bright layered biomes, stud animals, no
avatar, no cave, no egg.

    py art/ui/launch/make_launch_art.py      -> art/ui/launch/out/
"""

import glob
import math
import os

from PIL import Image, ImageDraw, ImageFilter, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
ART = os.path.join(REPO, "art")
SHOTS = os.path.join(ART, "world", "screens")
OUT = os.path.join(HERE, "out")

INK = (34, 22, 30)
WHITE = (255, 255, 255)
RARITY = {  # Theme.Rarity
    "Common": (190, 190, 190), "Uncommon": (96, 200, 96), "Rare": (80, 150, 240), "Epic": (170, 100, 240),
    "Legendary": (250, 180, 50), "Mythic": (240, 70, 90), "Secret": (30, 30, 30), "Divine": (255, 240, 160),
    "Celestial": (120, 220, 255),
}
SWATCH = {  # Theme.Swatch: top, bottom
    "Green": ((140, 238, 74), (54, 186, 42)), "Blue": ((102, 204, 255), (36, 138, 240)),
    "Purple": ((206, 128, 255), (142, 66, 228)), "Yellow": ((255, 238, 100), (255, 196, 40)),
}
TAG_SWATCH = {"LUCKY!": "Green", "SUPER LUCKY!": "Blue", "INSANE!": "Purple", "IMPOSSIBLE!": "Yellow"}  # Theme.LuckTags
WOOD_TOP, WOOD_BOTTOM, WOOD_LIP = (232, 172, 106), (184, 118, 64), (122, 72, 38)
BIOME = {  # Theme.Biomes chips
    "BlossomValley": (240, 106, 154), "CrystalFalls": (47, 184, 160), "WaferCliffs": (232, 168, 90),
    "GlowCircuit": (42, 155, 232), "SudsySprings": (134, 227, 184), "EmberCore": (240, 96, 42),
}


def font(name: str, size: int) -> ImageFont.FreeTypeFont:
    for path in glob.glob(os.path.join(os.environ.get("LOCALAPPDATA", ""), "Roblox", "Versions", "*", "content", "fonts", name)):
        return ImageFont.truetype(path, size)
    raise SystemExit("font not found (Roblox Studio's content/fonts): " + name)


def gradient(size, top, bottom) -> Image.Image:
    w, h = size
    col = Image.new("RGBA", (1, h))
    for y in range(h):
        t = y / max(1, h - 1)
        col.putpixel((0, y), tuple(round(top[i] + (bottom[i] - top[i]) * t) for i in range(3)) + (255,))
    return col.resize((w, h))


def rounded(size, radius) -> Image.Image:
    m = Image.new("L", size, 0)
    ImageDraw.Draw(m).rounded_rectangle((0, 0, size[0] - 1, size[1] - 1), radius=radius, fill=255)
    return m


def outline(img: Image.Image, t: int) -> Image.Image:
    """The GUI's ink outline round a cut-out (a dilated alpha in ink under the picture)."""
    pad = t + 4
    c = Image.new("RGBA", (img.width + 2 * pad, img.height + 2 * pad), (0, 0, 0, 0))
    c.alpha_composite(img, (pad, pad))
    a = c.getchannel("A").point(lambda v: 255 if v > 40 else 0)
    grown = a.filter(ImageFilter.MaxFilter(2 * t + 1)).filter(ImageFilter.GaussianBlur(0.8))
    ink = Image.new("RGBA", c.size, INK + (255,))
    ink.putalpha(grown)
    ink.alpha_composite(c)
    return ink


def animal(aid: str, height: int) -> Image.Image:
    d = os.path.join(ART, "animals_stud", "out", aid, "render")
    rgb = Image.open(os.path.join(d, "view_q34.png")).convert("RGBA")
    alpha = Image.open(os.path.join(d, "view_q34_mask.png")).convert("RGBA").getchannel("A")
    rgb.putalpha(alpha)
    box = alpha.point(lambda v: 255 if v > 24 else 0).getbbox()
    if box:
        rgb = rgb.crop(box)
    s = height / rgb.height
    rgb = rgb.resize((round(rgb.width * s), round(rgb.height * s)), Image.LANCZOS)
    return outline(rgb, max(6, round(height * 0.013)))


def text_img(text: str, f: ImageFont.FreeTypeFont, fill, stroke: int, stroke_fill=INK, lift: float = 0.0) -> Image.Image:
    l, t, r, b = f.getbbox(text, stroke_width=stroke)
    img = Image.new("RGBA", (r - l + 4, b - t + 4), (0, 0, 0, 0))
    ImageDraw.Draw(img).text((2 - l, 2 - t), text, font=f, fill=fill, stroke_width=stroke, stroke_fill=stroke_fill)
    return img


def sign(text: str, size: int) -> Image.Image:
    """The GUI's wooden title sign (Kit.sign): two boards on a darker lip, grain, an ink edge, a nail at each end."""
    f = font("LuckiestGuy-Regular.ttf", size)
    words = text_img(text, f, WHITE, max(4, round(size * 0.11)))
    w, h = words.width + round(size * 1.1), round(size * 1.45)
    edge = max(4, round(size * 0.07))
    lip = round(size * 0.12)
    img = Image.new("RGBA", (w + 2 * edge, h + lip + 2 * edge), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    r = round(h * 0.24)
    d.rounded_rectangle((0, lip, w + 2 * edge - 1, h + lip + 2 * edge - 1), radius=r + edge, fill=INK)
    d.rounded_rectangle((edge, lip + edge, w + edge - 1, h + lip + edge - 1), radius=r, fill=WOOD_LIP)
    face = gradient((w, h), WOOD_TOP, WOOD_BOTTOM)
    fm = rounded((w, h), r)
    img.paste(face, (edge, edge), fm)
    d.rounded_rectangle((0, 0, w + 2 * edge - 1, h + 2 * edge - 1), radius=r + edge, outline=INK, width=edge)
    # the seam between the two boards and a little grain
    d.line((edge + r, edge + h // 2, w + edge - r, edge + h // 2), fill=(150, 92, 48), width=max(2, edge // 2))
    for gy, gx0, gx1 in ((0.25, 0.12, 0.38), (0.72, 0.55, 0.86), (0.33, 0.66, 0.9), (0.8, 0.1, 0.3)):
        d.line((edge + w * gx0, edge + h * gy, edge + w * gx1, edge + h * gy), fill=(204, 140, 80), width=max(2, edge // 2))
    nail = max(6, round(size * 0.1))
    for nx in (edge + nail * 1.6, w + edge - nail * 1.6):
        d.ellipse((nx - nail, edge + h / 2 - nail, nx + nail, edge + h / 2 + nail), fill=(120, 110, 104), outline=INK, width=max(2, edge // 2))
    img.alpha_composite(words, ((img.width - words.width) // 2, edge + (h - words.height) // 2 + round(size * 0.06)))
    return img


def pill(text: str, f: ImageFont.FreeTypeFont, top, bottom, text_fill=WHITE, stroke=None, edge=6) -> Image.Image:
    st = stroke if stroke is not None else max(3, round(f.size * 0.09))
    words = text_img(text, f, text_fill, st)
    w, h = words.width + round(f.size * 0.9), round(f.size * 1.4)
    img = Image.new("RGBA", (w + 2 * edge, h + 2 * edge), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.rounded_rectangle((0, 0, img.width - 1, img.height - 1), radius=(h + 2 * edge) // 2, fill=INK)
    img.paste(gradient((w, h), top, bottom), (edge, edge), rounded((w, h), h // 2))
    img.alpha_composite(words, ((img.width - words.width) // 2, (img.height - words.height) // 2 + round(f.size * 0.04)))
    return img


def tag(text: str, size: int) -> Image.Image:
    """A luck tag sticker (Kit.tag): the level's swatch, tilted; a yellow one has dark red words (no stroke)."""
    sw = TAG_SWATCH[text]
    top, bottom = SWATCH[sw]
    f = font("LuckiestGuy-Regular.ttf", size)
    if sw == "Yellow":
        img = pill(text, f, top, bottom, text_fill=(150, 40, 30), stroke=0)
    else:
        img = pill(text, f, top, bottom)
    return img.rotate(-6, resample=Image.BICUBIC, expand=True)


def lighter(c, k=0.35):
    return tuple(round(v + (255 - v) * k) for v in c)


def background(path: str, cut_bottom: float = 0.0) -> Image.Image:
    im = Image.open(os.path.join(SHOTS, path)).convert("RGB")
    W, H = im.size
    h = H * (1 - cut_bottom)
    w = h * 16 / 9
    if w > W:
        w, h = W, W * 9 / 16
    x0 = (W - w) / 2
    im = im.crop((round(x0), 0, round(x0 + w), round(h))).resize((1920, 1080), Image.LANCZOS)
    return im.filter(ImageFilter.UnsharpMask(radius=2, percent=55, threshold=2)).convert("RGBA")


def sunburst(size: int, color, alpha: float) -> Image.Image:
    sb = Image.open(os.path.join(ART, "ui", "upload", "dfa_ui_sunburst.png")).convert("RGBA").resize((size, size), Image.LANCZOS)
    a = sb.getchannel("A").point(lambda v: round(v * alpha))
    out = Image.new("RGBA", sb.size, color + (255,))
    out.putalpha(a)
    return out


def shade_left(img: Image.Image, strength: float):
    """A soft dark wash from the left edge, so the words read on bright biomes."""
    w, h = img.size
    col = Image.new("L", (w, 1))
    for x in range(w):
        t = x / w
        col.putpixel((x, 0), round(255 * strength * max(0.0, 1 - t / 0.55) ** 1.4))
    m = col.resize((w, h))
    ink = Image.new("RGBA", (w, h), INK + (255,))
    ink.putalpha(m)
    img.alpha_composite(ink)


THUMBS = [
    # name, background, cut, animal, rarity, odds (the catch card's form), tag, animal centre x, feet y, height
    ("thumb1_blossom_kitsune", "b01_cap_v001/B01_fall80_TODAY.jpg", 0.0, "Kitsune", "Epic", "1 in 2,000", "LUCKY!", 1350, 960, 700),
    ("thumb2_wafer_unicorn", "reveal_v001/WREV_b03_dive_050_v001.jpg", 0.0, "Unicorn", "Legendary", "1 in 20K", "SUPER LUCKY!", 1340, 980, 760),
    ("thumb3_sudsy_kraken", "drop_b05_v002/DROP_b05_pass_shovel95.jpg", 0.0, "Kraken", "Mythic", "1 in 60K", "SUPER LUCKY!", 1330, 990, 720),
    ("thumb4_starside_starwhale", "drop_b08_v001/DROP_b08_stopII_60.jpg", 0.0, "StarWhale", "Divine", "1 in 600K", "INSANE!", 1180, 960, 660),
]


def thumbnail(spec) -> Image.Image:
    name, bg, cut, aid, rarity, odds, tg, cx, feet, height = spec
    img = background(bg, cut)
    shade_left(img, 0.55)
    col = RARITY[rarity]
    sb = sunburst(1300, lighter(col, 0.25), 0.55)
    img.alpha_composite(sb, (cx - sb.width // 2, feet - height // 2 - sb.height // 2))
    a = animal(aid, height)
    # a soft shadow under the animal
    pad = 50
    sh = Image.new("RGBA", (round(a.width * 0.8) + 2 * pad, 70 + 2 * pad), (0, 0, 0, 0))
    ImageDraw.Draw(sh).ellipse((pad, pad, sh.width - 1 - pad, sh.height - 1 - pad), fill=(0, 0, 0, 120))
    sh = sh.filter(ImageFilter.GaussianBlur(16))
    img.alpha_composite(sh, (cx - sh.width // 2, feet - 40 - pad))
    img.alpha_composite(a, (cx - a.width // 2, feet - a.height + 10))
    # the title sign, top left
    logo = sign("DIG FOR ANIMALS", 96)
    img.alpha_composite(logo, (48, 40))
    # rarity, odds and the luck tag: the catch card's words, left of the animal and clear of the bottom 15 %
    rf = font("LuckiestGuy-Regular.ttf", 118)
    rp = pill(rarity.upper(), rf, lighter(col, 0.3), col, edge=8) if rarity != "Divine" else pill(rarity.upper(), rf, (255, 252, 214), col, edge=8)
    of = font("FredokaOne-Regular.ttf", 92)
    op = pill(odds, of, (70, 56, 50), (40, 30, 28), edge=7)
    tp = tag(tg, 64)
    y = 430
    img.alpha_composite(tp, (96, y - tp.height + 22))
    img.alpha_composite(rp, (80, y + 20))
    img.alpha_composite(op, (96, y + 20 + rp.height + 18))
    return img.convert("RGB")


def spear(sid: str, height: int) -> Image.Image:
    """A spear shovel's render (art/shovels_long/out/spear_all/renders), its flat backdrop keyed out from the corners."""
    src = Image.open(os.path.join(ART, "shovels_long", "out", "spear_all", "renders", sid + ".png")).convert("RGB")
    key = (255, 0, 255)
    work = src.copy()
    for xy in ((0, 0), (work.width - 1, 0), (0, work.height - 1), (work.width - 1, work.height - 1)):
        ImageDraw.floodfill(work, xy, key, thresh=22)
    alpha = Image.eval(Image.eval(work.convert("L"), lambda v: v), lambda v: 255)
    px, al = work.load(), alpha.load()
    for y in range(work.height):
        for x in range(work.width):
            if px[x, y] == key:
                al[x, y] = 0
    out = src.convert("RGBA")
    out.putalpha(alpha)
    out = out.crop(alpha.getbbox())
    s_ = height / out.height
    return out.resize((round(out.width * s_), round(out.height * s_)), Image.LANCZOS)


def icon(aid: str, biomes, ground_y: float = 0.68, animal_h: float = 0.6, shovel: str = "Spear01_RustySpade") -> Image.Image:
    """One stud animal standing on the layered ground (a band per biome, the game's deep world), a sunburst behind."""
    S = 1024
    # a deeper sky than the game's, so the white stud animals stand out at 150 px
    img = gradient((S, S), (58, 156, 232), (150, 214, 250))
    sb = sunburst(1500, (255, 246, 200), 0.6)
    img.alpha_composite(sb, (S // 2 - sb.width // 2, round(S * 0.42) - sb.height // 2))
    gy = round(S * ground_y)
    # the shovel first: thrown into the ground behind the animal, the ground drawn over its buried blade
    sp = spear(shovel, round(S * 0.66))
    img.alpha_composite(sp, (round(S * 0.07), gy + round(S * 0.17) - sp.height))
    d = ImageDraw.Draw(img)
    band = (S - gy) / len(biomes)
    for i, b in enumerate(biomes):
        c = BIOME[b]
        y0, y1 = round(gy + i * band), round(gy + (i + 1) * band)
        d.rectangle((0, y0, S, y1), fill=c)
        d.rectangle((0, y1 - round(band * 0.22), S, y1), fill=tuple(round(v * 0.78) for v in c))
        d.line((0, y0, S, y0), fill=INK, width=8)
    # the grass edge on top of the ground
    d.rectangle((0, gy - 26, S, gy + 4), fill=(110, 200, 70))
    for x in range(0, S, 48):
        d.polygon([(x, gy - 24), (x + 24, gy - 58), (x + 48, gy - 24)], fill=(110, 200, 70))
    d.line((0, gy + 4, S, gy + 4), fill=INK, width=8)
    a = animal(aid, round(S * animal_h))
    img.alpha_composite(a, (round(S * 0.56) - a.width // 2, gy + 40 - a.height))
    # no frame: Roblox rounds an icon's corners itself (nothing important near them)
    return img.resize((512, 512), Image.LANCZOS).convert("RGB")


def main():
    os.makedirs(OUT, exist_ok=True)
    made = []
    for aid, tag_ in (("Kitsune", "a_kitsune"), ("Unicorn", "b_unicorn")):
        im = icon(aid, ["BlossomValley", "CrystalFalls", "WaferCliffs", "GlowCircuit"])
        p = os.path.join(OUT, f"icon_{tag_}.png")
        im.save(p)
        made.append(p)
    for spec in THUMBS:
        im = thumbnail(spec)
        p = os.path.join(OUT, spec[0] + ".jpg")
        im.save(p, quality=92)
        made.append(p)
    for p in made:
        print(os.path.relpath(p, REPO), Image.open(p).size, round(os.path.getsize(p) / 1024), "KB")


if __name__ == "__main__":
    main()
