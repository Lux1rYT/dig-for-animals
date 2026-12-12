"""Dig for Animals: launch art, round 3 (the GUI chat, 2026-12-12). Drafts for Max; nothing is uploaded.

Max asked on 2026-12-09 for AI-made thumbnails and icons (prompts in AI_PROMPTS.md); no AI images came, and the switch is
on 2026-12-20, so this round redraws the round 2 winner from our own art with what the player test asked for:
- ONE big creature with its NAME and a huge income number, the Roblox avatar beside it (round 2's winner);
- the genre's glow: a bright aura and a burst behind the creature, a glowing pit it bursts out of, dirt cubes;
- the deepest chases now that all ten biomes ship: Abyss Elder (Void Isles, Celestial) and Phoenix (Ember Core, Secret);
- a cutaway that says the loop in one picture: throw the shovel, dig through the layers, rarer animals deeper.

Numbers are the game's own (GameConfig.Economy on 2026-12-12: income = layerIncome[biome] x rarityIncome[rarity], a
plain animal, no mutation or size). Biome 10's layerIncome (330,000) is game code's draft of 2026-12-12: recheck it
before Max uploads.

After the six-player click test the first draft was fixed (see NOTES at the bottom).

    py art/ui/launch/make_launch_r3.py   -> art/ui/launch/out/r3_*.jpg, r3_icon_*.png, launch_r3_sheet.jpg
"""

import math
import os
import random
import textwrap

from PIL import Image, ImageDraw, ImageEnhance, ImageFilter

import make_genre_art as G
import make_launch_art as M

OUT = M.OUT
W, H = 1920, 1080
INK = M.INK
DIG = os.path.join(M.ART, "ui", "textures", "dig")

LAYER_INCOME = {1: 1, 5: 360, 6: 1400, 8: 21500, 10: 330000}  # GameConfig.Economy.layerIncome (biome -> coins/s)
RARITY_INCOME = {"Common": 3, "Epic": 75, "Mythic": 900, "Secret": 3600, "Divine": 15000, "Celestial": 60000}
CATCH = {  # id: (name, biome, rarity, odds as the game shows them)
    "AbyssElder": ("Abyss Elder", 10, "Celestial", "1 in 4M"),
    "Phoenix": ("Phoenix", 6, "Secret", "1 in 65K"),
    "StarWhale": ("Star Whale", 8, "Divine", "1 in 600K"),
    "Bunny": ("Bunny", 1, "Common", "1 in 2"),
}
LAYERS10 = ["BlossomValley", "CrystalFalls", "WaferCliffs", "GlowCircuit", "SudsySprings", "EmberCore", "UpsideOutback",
            "StarSide", "CheddarMoon", "VoidIsles"]


def income(aid: str) -> int:
    _, biome, rarity, _ = CATCH[aid]
    return LAYER_INCOME[biome] * RARITY_INCOME[rarity]


# ---------------------------------------------------------------- pieces

def aura(img: Image.Image, cut: Image.Image, x: int, y: int, color, grow: int, blur: int, alpha: float):
    """A soft coloured glow the shape of the cut-out, behind it (the genre's glowing creature)."""
    pad = grow + blur * 3
    a = Image.new("L", (cut.width + 2 * pad, cut.height + 2 * pad), 0)
    a.paste(cut.getchannel("A"), (pad, pad))
    a = a.filter(ImageFilter.MaxFilter(2 * (grow // 2) + 1)).filter(ImageFilter.GaussianBlur(blur))
    g = Image.new("RGBA", a.size, color + (255,))
    g.putalpha(a.point(lambda v: round(v * alpha)))
    img.alpha_composite(g, (x - pad, y - pad))


def radial(size, inner, outer, center, radius) -> Image.Image:
    """A radial gradient (bright middle, deep edges)."""
    w, h = size
    small = Image.new("RGBA", (w // 8, h // 8))
    px = small.load()
    cx, cy = center[0] / 8, center[1] / 8
    r = radius / 8
    for yy in range(small.height):
        for xx in range(small.width):
            t = min(1.0, math.hypot(xx - cx, yy - cy) / r) ** 0.9
            px[xx, yy] = tuple(round(inner[i] + (outer[i] - inner[i]) * t) for i in range(3)) + (255,)
    return small.resize(size, Image.BICUBIC)


def rays(img: Image.Image, center, n: int, color, alpha: int, seed: int = 3, length: int = 2600):
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    rnd = random.Random(seed)
    cx, cy = center
    for i in range(n):
        a0 = i / n * 2 * math.pi + rnd.uniform(-0.02, 0.02)
        a1 = a0 + rnd.uniform(0.06, 0.12)
        d.polygon([(cx, cy), (cx + length * math.cos(a0), cy + length * math.sin(a0)),
                   (cx + length * math.cos(a1), cy + length * math.sin(a1))], fill=color + (alpha,))
    img.alpha_composite(layer.filter(ImageFilter.GaussianBlur(1.5)))


def stars(img: Image.Image, n: int, seed: int, ymax: float = 0.8):
    rnd = random.Random(seed)
    d = ImageDraw.Draw(img)
    w, h = img.size
    for _ in range(n):
        x, y, r = rnd.uniform(0, w), rnd.uniform(0, h * ymax), rnd.choice((2, 2, 3, 4))
        d.ellipse((x - r, y - r, x + r, y + r), fill=(255, 255, 255, 220))


def sparkles(img: Image.Image, spots, seed: int = 9):
    sp = Image.open(os.path.join(DIG, "decor_sparkle.png")).convert("RGBA")
    rnd = random.Random(seed)
    for (x, y, s) in spots:
        k = sp.resize((s, s), Image.LANCZOS).rotate(rnd.uniform(-20, 20), resample=Image.BICUBIC, expand=True)
        img.alpha_composite(k, (round(x - k.width / 2), round(y - k.height / 2)))


def embers(img: Image.Image, n: int, seed: int, box, colors):
    rnd = random.Random(seed)
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    x0, y0, x1, y1 = box
    for _ in range(n):
        x, y = rnd.uniform(x0, x1), rnd.uniform(y0, y1)
        s = rnd.uniform(5, 14)
        d.rectangle((x - s, y - s, x + s, y + s), fill=rnd.choice(colors) + (235,))
    img.alpha_composite(layer.filter(ImageFilter.GaussianBlur(0.6)))


def pit(img: Image.Image, cx: int, cy: int, w: int, glow, depth: float = 0.28):
    """The glowing pit in the ground (back half): a dark hole, a bright rim and a beam of light upwards."""
    h = round(w * depth)
    beam = Image.new("RGBA", img.size, (0, 0, 0, 0))
    bd = ImageDraw.Draw(beam)
    bd.polygon([(cx - w * 0.42, cy), (cx + w * 0.42, cy), (cx + w * 0.75, cy - 900), (cx - w * 0.75, cy - 900)], fill=glow + (70,))
    img.alpha_composite(beam.filter(ImageFilter.GaussianBlur(40)))
    rim = Image.new("RGBA", img.size, (0, 0, 0, 0))
    rd = ImageDraw.Draw(rim)
    rd.ellipse((cx - w / 2 - 30, cy - h / 2 - 18, cx + w / 2 + 30, cy + h / 2 + 18), fill=glow + (210,))
    img.alpha_composite(rim.filter(ImageFilter.GaussianBlur(18)))
    d = ImageDraw.Draw(img)
    d.ellipse((cx - w / 2, cy - h / 2, cx + w / 2, cy + h / 2), fill=(26, 16, 14), outline=INK, width=6)
    inner = M.lighter(glow, 0.5)
    d.ellipse((cx - w * 0.36, cy - h * 0.3, cx + w * 0.36, cy + h * 0.3), fill=inner + (255,))


def emerge(img: Image.Image, cut: Image.Image, x: int, y: int, cx: int, cy: int, w: int, depth: float = 0.28):
    """Composite the creature so the pit's near rim hides what is below it: it reads as climbing out of the hole."""
    h = round(w * depth)
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    layer.alpha_composite(cut, (x, y))
    keep = Image.new("L", img.size, 255)
    kd = ImageDraw.Draw(keep)
    near = [(cx + (w / 2) * math.cos(math.pi * k / 40), cy + (h / 2) * math.sin(math.pi * k / 40)) for k in range(41)]
    near = near[::-1]  # left to right along the near (lower) half of the rim
    kd.polygon(near + [(img.width, cy), (img.width, img.height), (0, img.height), (0, cy)], fill=0)
    layer.putalpha(Image.composite(layer.getchannel("A"), Image.new("L", img.size, 0), keep))
    img.alpha_composite(layer)
    d = ImageDraw.Draw(img)
    d.arc((cx - w / 2, cy - h / 2, cx + w / 2, cy + h / 2), 0, 180, fill=INK, width=8)


def dirt_fly(img: Image.Image, cx: int, cy: int, w: int, seed: int = 2, n: int = 14, spread: float = 0.8):
    """Dirt cubes thrown out to both sides of the pit (never over the creature's middle)."""
    rnd = random.Random(seed)
    d = ImageDraw.Draw(img)
    for i in range(n):
        side = -1 if i % 2 == 0 else 1
        x = cx + side * rnd.uniform(w * 0.45, w * spread)
        y = cy - rnd.uniform(20, w * 0.5)
        s_ = rnd.uniform(12, 26) * w / 600
        a0 = rnd.uniform(0, 1.5)
        poly = [(x + s_ * 1.4 * math.cos(a0 + k * math.pi / 2), y + s_ * 1.4 * math.sin(a0 + k * math.pi / 2)) for k in range(4)]
        d.polygon(poly, fill=rnd.choice([(150, 104, 64), (122, 84, 52), (176, 126, 80)]), outline=INK, width=3)


def ground(img: Image.Image, top: int, layers, band: int):
    G.strata(img, top, layers, band)


def brighten(cut: Image.Image, k: float) -> Image.Image:
    """Lift a dark creature's colours (the test: the Abyss Elder read as a murky blob at feed size)."""
    a = cut.getchannel("A")
    out = ImageEnhance.Brightness(cut.convert("RGB")).enhance(k).convert("RGBA")
    out.putalpha(a)
    return out


def rarity_pill(rarity: str, size: int) -> Image.Image:
    """The rarity word as a big pill (the collectors read it first). Secret is black with a red ring; Celestial runs
    cyan to violet."""
    f = M.font("LuckiestGuy-Regular.ttf", size)
    looks = {"Celestial": ((150, 232, 255), (140, 80, 255)), "Divine": ((255, 246, 180), (245, 190, 60)),
             "Secret": ((58, 58, 66), (14, 14, 18))}
    top, bottom = looks.get(rarity, (M.RARITY[rarity], tuple(round(v * 0.7) for v in M.RARITY[rarity])))
    p = M.pill(rarity.upper(), f, top, bottom)
    if rarity == "Secret":
        ring = Image.new("RGBA", (p.width + 16, p.height + 16), (0, 0, 0, 0))
        ImageDraw.Draw(ring).rounded_rectangle((0, 0, ring.width - 1, ring.height - 1), radius=ring.height // 2, fill=(236, 50, 50))
        ring.alpha_composite(p, (8, 8))
        p = ring
    return p.rotate(-4, resample=Image.BICUBIC, expand=True)


def big_label(img: Image.Image, aid: str, cx: int, y: int, size: int, line: str = "income"):
    """NAME over its income (or its odds), the rarity pill above the name's left end."""
    name, _, rarity, odds = CATCH[aid]
    if line == "income":
        G.label(img, name, income(aid), cx, y, size)
    else:
        f = M.font("LuckiestGuy-Regular.ttf", size)
        nm = M.text_img(name.upper(), f, (255, 255, 255), max(6, size // 9))
        img.alpha_composite(nm, (cx - nm.width // 2, y))
        f2 = M.font("LuckiestGuy-Regular.ttf", round(size * 1.05))
        od = M.text_img(odds.upper(), f2, G.YELLOW, max(6, size // 9))
        img.alpha_composite(od, (cx - od.width // 2, y + nm.height + 6))
    p = rarity_pill(rarity, round(size * 0.62))
    img.alpha_composite(p, (cx - round(size * 1.25) - p.width // 2, y - round(p.height * 0.95)))


def place_catch(img: Image.Image, aid: str, cx: int, base_y: int, height: int, glow, pit_w: int, max_w: int = 1100,
                sink: int = 110, boost: float = 1.0, rim=None, spread: float = 0.8, dirt: int = 14):
    an = M.animal(aid, height)
    if an.width > max_w:
        k = max_w / an.width
        an = an.resize((round(an.width * k), round(an.height * k)), Image.LANCZOS)
    if boost != 1.0:
        an = brighten(an, boost)
    pit(img, cx, base_y, pit_w, glow)
    x, y = cx - an.width // 2, base_y + sink - an.height
    aura(img, an, x, y, M.lighter(glow, 0.35), 50, 46, 0.95)
    if rim:
        aura(img, an, x, y, rim, 20, 6, 1.0)
    aura(img, an, x, y, (255, 255, 255), 14, 10, 0.85)
    emerge(img, an, x, y, cx, base_y, pit_w)
    dirt_fly(img, cx, base_y, pit_w, n=dirt, spread=spread)
    return an, (x, y)


def thrower(img: Image.Image, x: int, foot_y: int, height: int, target, lift: int = 240, shovel: str = "Spear01_RustySpade",
            stuck: bool = True):
    av = G.avatar(height, "throw")
    ay = foot_y - av.height
    img.alpha_composite(av, (x, ay))
    hand = (x + round(av.width * 0.2), ay + round(av.height * 0.12))
    G.arc(img, hand, target, lift=lift)
    if stuck:
        sp = M.spear(shovel, round(height * 0.6)).rotate(45, resample=Image.BICUBIC, expand=True)
        sp = sp.crop(sp.getchannel("A").getbbox())
        img.alpha_composite(sp, (target[0] - sp.width // 2, target[1] + 10 - sp.height))


# ---------------------------------------------------------------- thumbnails (1920 x 1080)

def t1_abyss_elder() -> Image.Image:
    """The top chase: Abyss Elder (Void Isles, Celestial, 1 in 4M) bursting out of a glowing pit, a white-hot core of
    light behind it; the creature lifted 30 % and rim-lit in cyan so it reads at feed size."""
    cx = 1330
    img = radial((W, H), (240, 252, 255), (70, 24, 140), (cx, 470), 1250)
    rays(img, (cx, 470), 30, (255, 255, 255), 52, seed=11)
    stars(img, 90, 12, 0.7)
    ground(img, 860, ["VoidIsles", "CheddarMoon", "StarSide"], 80)
    place_catch(img, "AbyssElder", cx, 860, 800, (120, 220, 255), 640, max_w=980, boost=1.32, rim=(150, 240, 255))
    thrower(img, 70, 860, 460, (cx - 270, 870), lift=200)
    embers(img, 40, 13, (cx - 600, 120, cx + 560, 820), [(120, 220, 255), (255, 255, 255), (200, 150, 255)])
    sparkles(img, [(cx - 480, 230, 90), (cx + 470, 300, 70), (cx + 540, 640, 60), (cx - 580, 620, 56)])
    big_label(img, "AbyssElder", 560, 130, 112)
    return img.convert("RGB")


def t2_phoenix() -> Image.Image:
    """The study's winner (a fire bird glowing over the dark), with our Phoenix: Ember Core, Secret, 1 in 65K. Its own
    income (+5M/s) looked weak next to the others in the test, so its hook is the odds."""
    cx = 1270
    img = radial((W, H), (255, 214, 96), (34, 14, 70), (cx, 450), 1100)
    rays(img, (cx, 450), 26, (255, 236, 170), 60, seed=21)
    ground(img, 860, ["EmberCore", "SudsySprings", "GlowCircuit"], 80)
    place_catch(img, "Phoenix", cx, 860, 720, (255, 170, 40), 560, max_w=1180)
    thrower(img, 60, 860, 460, (cx - 250, 870), lift=200)
    embers(img, 70, 23, (cx - 700, 80, cx + 650, 840), [(255, 200, 60), (255, 120, 30), (255, 240, 170)])
    big_label(img, "Phoenix", 520, 130, 124, line="odds")
    return img.convert("RGB")


def t4_star_whale() -> Image.Image:
    """The cute pick (3 of 6 players clicked round 2's whale): the Star Whale (Star Side, Divine, 1 in 600K) climbing out
    of a gold pit on a bright sky, fixed as the players asked: whole in frame, no stand, the name clear of it."""
    cx = 1300
    img = G.sky(41, top=(40, 150, 240), bottom=(170, 222, 255), focus=(cx, 520))
    sb = M.sunburst(1400, (255, 236, 150), 0.9)
    img.alpha_composite(sb, (cx - sb.width // 2, 520 - sb.height // 2))
    ground(img, 860, ["BlossomValley", "CrystalFalls", "WaferCliffs"], 80)
    place_catch(img, "StarWhale", cx, 860, 470, (255, 214, 64), 760, max_w=1060, sink=90)
    thrower(img, 60, 860, 460, (cx - 330, 870), lift=200)
    sparkles(img, [(cx - 560, 300, 90), (cx + 520, 250, 80), (cx + 600, 600, 60), (cx - 620, 640, 56)])
    big_label(img, "StarWhale", 580, 130, 112)
    return img.convert("RGB")


def _income_only(img: Image.Image, value: float, right: int, y: int, size: int):
    f2 = M.font("LuckiestGuy-Regular.ttf", size)
    num = M.text_img(f"+{G.short(value)}/S", f2, G.YELLOW, max(5, size // 9))
    coin = Image.open(G.ICON_COIN).convert("RGBA")
    ch = round(num.height * 0.95)
    coin = coin.resize((ch, ch), Image.LANCZOS)
    x0 = right - (coin.width + 10 + num.width)
    img.alpha_composite(coin, (x0, y + (num.height - ch) // 2))
    img.alpha_composite(num, (x0 + coin.width + 10, y))


def pocket(img: Image.Image, box, inner, outer):
    """A glowing hollow in a layer (an ellipse lit from inside, ink edge)."""
    x0, y0, x1, y1 = box
    w, h = x1 - x0, y1 - y0
    g = radial((w, h), inner, outer, (w // 2, round(h * 0.55)), round(max(w, h) * 0.55))
    m = Image.new("L", (w, h), 0)
    ImageDraw.Draw(m).ellipse((0, 0, w - 1, h - 1), fill=255)
    g.putalpha(m)
    img.alpha_composite(g, (x0, y0))
    ImageDraw.Draw(img).ellipse(box, outline=INK, width=7)


def t3_dig_deeper() -> Image.Image:
    """The loop as a ladder: the avatar throws the shovel down a shaft; each layer deeper holds a rarer animal with a
    bigger number: Bunny +3/S, Phoenix +5M/S, Star Whale +322M/S, Abyss Elder +19.8B/S. Four thick layers (the test:
    ten thin stripes were noise at feed size)."""
    img = G.sky(31, top=(36, 140, 236), bottom=(150, 214, 255), focus=(1380, 140))
    top, band = 300, 170
    shaft, sw = 800, 116
    layers = ["BlossomValley", "EmberCore", "StarSide", "VoidIsles"]
    G.strata(img, top, layers, band)
    d = ImageDraw.Draw(img)
    d.rectangle((0, top + 4 * band, W, H), fill=(26, 16, 30))
    d.line((0, top + 4 * band, W, top + 4 * band), fill=INK, width=6)
    # the pockets, one a layer, stepping right and growing as they go down
    rows = [  # (animal, pocket box, inner light, animal height, max width)
        ("Bunny", (shaft + 40, top + 22, shaft + 330, top + band - 12), (255, 250, 236), 118, 220),
        ("Phoenix", (shaft + 40, top + band + 14, shaft + 470, top + 2 * band - 8), (255, 216, 120), 142, 380),
        ("StarWhale", (shaft + 40, top + 2 * band + 14, shaft + 560, top + 3 * band - 8), (255, 236, 170), 136, 440),
    ]
    for aid, box, light, h_, mw in rows:
        pocket(img, box, light, (40, 24, 30))
        an = M.animal(aid, h_)
        if an.width > mw:
            k = mw / an.width
            an = an.resize((round(an.width * k), round(an.height * k)), Image.LANCZOS)
        ax = (box[0] + box[2]) // 2 - an.width // 2 + 20
        ay = box[3] - 14 - an.height
        aura(img, an, ax, ay, M.lighter(light, 0.3), 16, 14, 0.9)
        img.alpha_composite(an, (ax, ay))
    # the deepest: a big cave with the Abyss Elder
    cbox = (shaft + 30, top + 3 * band + 6, shaft + 1080, 1150)
    pocket(img, cbox, (220, 250, 255), (22, 12, 40))
    el = brighten(M.animal("AbyssElder", 380), 1.3)
    ex, ey = (cbox[0] + cbox[2]) // 2 - el.width // 2 + 60, 1068 - el.height
    aura(img, el, ex, ey, (150, 235, 255), 40, 34, 0.95)
    aura(img, el, ex, ey, (150, 240, 255), 16, 5, 1.0)
    aura(img, el, ex, ey, (255, 255, 255), 10, 8, 0.8)
    img.alpha_composite(el, (ex, ey))
    embers(img, 24, 33, (cbox[0] + 120, cbox[1] + 60, cbox[2] - 120, 1040), [(120, 220, 255), (255, 255, 255)])
    # the shaft: a dirt tunnel with chunky edges and light where it meets the cave
    d = ImageDraw.Draw(img)
    d.rectangle((shaft - sw // 2, top - 30, shaft + sw // 2, cbox[1] + 60), fill=(34, 22, 18))
    rnd = random.Random(8)
    for yy in range(top, cbox[1] + 40, 34):
        for side in (-1, 1):
            s_ = rnd.randint(14, 24)
            xx = shaft + side * (sw // 2) + side * rnd.randint(-10, 4)
            d.rectangle((xx - s_, yy, xx + s_, yy + s_ * 1.3), fill=rnd.choice([(120, 82, 52), (98, 66, 42), (140, 98, 62)]), outline=INK, width=3)
    glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(glow).ellipse((shaft - 120, cbox[1] - 60, shaft + 120, cbox[1] + 120), fill=(170, 240, 255, 200))
    img.alpha_composite(glow.filter(ImageFilter.GaussianBlur(30)))
    G.shovel_dive(img, shaft, top + 300, 200, angle=200)
    # the avatar on the grass, the throw's arc into the shaft
    av = G.avatar(230, "throw")
    ax0, ay0 = 380, top - 34 - av.height + 8
    img.alpha_composite(av, (ax0, ay0))
    G.arc(img, (ax0 + round(av.width * 0.2), ay0 + round(av.height * 0.12)), (shaft, top - 20), lift=120)
    # the ladder of numbers down the left, growing with depth
    for i, (aid, size) in enumerate((("Bunny", 62), ("Phoenix", 80), ("StarWhale", 96))):
        _income_only(img, income(aid), shaft - sw // 2 - 26, top + i * band + (band - size) // 2 - 6, size)
    _income_only(img, income("AbyssElder"), shaft - sw // 2 - 26, top + 3 * band + 30, 118)
    f = M.font("LuckiestGuy-Regular.ttf", 150)
    t = M.text_img("DIG DEEPER!", f, (255, 230, 80), 14)
    img.alpha_composite(t, (W - t.width - 60, 50))
    return img.convert("RGB")


# ---------------------------------------------------------------- icons (built at 1024, saved at 512; no words)

def icon_base(inner, outer, ray_color=(255, 255, 255), ray_alpha=64, center=(512, 470)) -> Image.Image:
    S = 1024
    img = radial((S, S), inner, outer, center, 760)
    rays(img, center, 22, ray_color, ray_alpha, seed=5, length=1500)
    return img


def icon_a_abyss() -> Image.Image:
    img = icon_base((244, 253, 255), (78, 26, 150))
    stars(img, 40, 4, 0.6)
    place_catch(img, "AbyssElder", 512, 860, 780, (120, 220, 255), 600, max_w=820, sink=90, boost=1.32,
                rim=(150, 240, 255), spread=0.6, dirt=10)
    sparkles(img, [(190, 290, 90), (840, 250, 70), (870, 600, 60)])
    return img.resize((512, 512), Image.LANCZOS).convert("RGB")


def icon_b_phoenix() -> Image.Image:
    img = icon_base((255, 220, 110), (40, 14, 80), ray_color=(255, 240, 180), ray_alpha=70)
    place_catch(img, "Phoenix", 512, 860, 660, (255, 170, 40), 600, max_w=900, sink=90, spread=0.6, dirt=10)
    embers(img, 40, 7, (120, 120, 900, 760), [(255, 200, 60), (255, 120, 30)])
    return img.resize((512, 512), Image.LANCZOS).convert("RGB")


def icon_c_star_whale() -> Image.Image:
    """The cute pick: the Star Whale alone, big, on a warm gold burst (the players: drop the avatar, fill the frame)."""
    img = icon_base((255, 246, 200), (240, 120, 40), ray_color=(255, 255, 255), ray_alpha=70)
    place_catch(img, "StarWhale", 512, 840, 560, (255, 236, 120), 700, max_w=900, sink=80, spread=0.55, dirt=8)
    sparkles(img, [(200, 250, 90), (830, 230, 80), (880, 520, 56)])
    return img.resize((512, 512), Image.LANCZOS).convert("RGB")


# ---------------------------------------------------------------- the review sheet

def sheet(thumbs, icons, notes) -> Image.Image:
    SW = 2000
    bg = (30, 25, 22)
    img = Image.new("RGBA", (SW, 2740), bg + (255,))
    d = ImageDraw.Draw(img)
    fh = M.font("BuilderSans-Bold.otf", 40)
    fs = M.font("BuilderSans-Medium.otf", 28)
    gold = (236, 178, 70)
    d.text((24, 18), "GAME ICON (512 x 512): three options, each also at 150 px (the size players see)", font=fh, fill=gold)
    x = 24
    for (name, cap, im) in icons:
        img.alpha_composite(_round(im, 512, 90).convert("RGBA"), (x, 80))
        small = im.resize((150, 150), Image.LANCZOS)
        img.alpha_composite(_round(small, 150, 26).convert("RGBA"), (x + 512 - 150, 80 + 512 + 16))
        d.text((x, 80 + 512 + 18), name, font=fh, fill=(255, 255, 255))
        for k, line in enumerate(textwrap.wrap(cap, 22)):
            d.text((x, 80 + 512 + 70 + k * 34), line, font=fs, fill=(220, 210, 200))
        x += 660
    y = 830
    d.text((24, y), "STORE THUMBNAILS (1920 x 1080): one big catch, its name and its number; the order is a suggestion", font=fh, fill=gold)
    y += 60
    pos = [(24, y), (1010, y), (24, y + 640), (1010, y + 640)]
    for (name, cap, im), (px, py) in zip(thumbs, pos):
        img.alpha_composite(im.resize((966, 543), Image.LANCZOS).convert("RGBA"), (px, py))
        d.text((px, py + 548), name, font=fs, fill=(255, 255, 255))
        d.text((px, py + 582), cap, font=fs, fill=(200, 190, 180))
    ny = y + 1290
    for i, line in enumerate(textwrap.wrap(" ".join(notes), 118)):
        d.text((24, ny + i * 38), line, font=fs, fill=(220, 210, 200))
    return img.convert("RGB")


def _round(im: Image.Image, size: int, r: int) -> Image.Image:
    out = im.convert("RGBA").resize((size, size), Image.LANCZOS)
    out.putalpha(M.rounded((size, size), r))
    return out


NOTES = [
    "Round 3 (2026-12-12), drawn from our own art because Max's AI images never came: round 2's winner (avatar + one big",
    "catch + NAME + number) with the genre's glow, a pit the catch climbs out of, the rarity word, and the deepest chases",
    "now that all ten biomes ship. A six-player click test (kid 8, girl 10, grinder 11, collector 13, skeptic 16, a",
    "thumbnail designer) ran on the first draft: Phoenix was clicked by 6 of 6 and its icon ranked first by 4 of 6; the",
    "Abyss Elder by the three rarity hunters, round 2's cute whale by the three others, DIG DEEPER by none. Fixed after it:",
    "the Elder brighter and rim-lit, bigger rarity pills (SECRET black with a red ring), no muddy rings behind the Phoenix",
    "(its hook is now its odds, since +5M/S looked weak next to the others), the whale back as a cute pick without its",
    "stand, DIG DEEPER redone as a four-layer ladder of animals and numbers, icon C the whale alone on gold.",
    "Numbers: GameConfig.Economy on 2026-12-12 for a plain animal (layerIncome x rarityIncome): Abyss Elder 330,000 x",
    "60,000 = +19.8B/S, Star Whale 21,500 x 15,000 = +322M/S, Phoenix 1,400 x 3,600 = +5M/S, Bunny +3/S. Biome 10's",
    "330,000 is game code's draft: recheck before upload. Icons have no words and keep the corners clear. Max uploads",
    "under SlopLab; nothing is uploaded or wired.",
]


def main():
    os.makedirs(OUT, exist_ok=True)
    thumbs = []
    for name, cap, fn in (("r3_t1_abyss_elder", "1  Abyss Elder: Void Isles, Celestial, 1 in 4M, +19.8B/S", t1_abyss_elder),
                          ("r3_t2_phoenix", "2  Phoenix: Ember Core, Secret, 1 in 65K", t2_phoenix),
                          ("r3_t4_star_whale", "3  Star Whale: Star Side, Divine, 1 in 600K, +322M/S (the cute pick)", t4_star_whale),
                          ("r3_t3_dig_deeper", "4  DIG DEEPER!: deeper layer, rarer animal, bigger number", t3_dig_deeper)):
        im = fn()
        p = os.path.join(OUT, name + ".jpg")
        im.save(p, quality=92)
        print(os.path.relpath(p, M.REPO), round(os.path.getsize(p) / 1024), "KB")
        thumbs.append((name, cap, im))
    icons = []
    for name, label, cap, fn in (("r3_icon_a_abyss", "A  Abyss Elder", "the top chase, white-hot light", icon_a_abyss),
                                 ("r3_icon_b_phoenix", "B  Phoenix", "fire bird on a gold burst (players' pick)", icon_b_phoenix),
                                 ("r3_icon_c_star_whale", "C  Star Whale", "the cute pick, on gold", icon_c_star_whale)):
        im = fn()
        p = os.path.join(OUT, name + ".png")
        im.save(p)
        print(os.path.relpath(p, M.REPO))
        icons.append((label, cap, im))
    sp = os.path.join(OUT, "launch_r3_sheet.jpg")
    sheet(thumbs, icons, NOTES).save(sp, quality=88)
    print(os.path.relpath(sp, M.REPO), round(os.path.getsize(sp) / 1024), "KB")


if __name__ == "__main__":
    main()
