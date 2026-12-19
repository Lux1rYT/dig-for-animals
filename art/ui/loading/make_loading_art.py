"""Dig for Animals: the first minute's look, a sample for Max (the GUI chat, 2026-12-18). Nothing is uploaded or wired.

Max: "Lets improve the tutorial on the first bit. The players just see an arrow pointing towards the dig site. Make it
better by improving everything like adding text on what the players should do. Loading screen would be great also and
make the players feel welcomed because when i load in it just spawns me in and then an arrow."

The idea: the loading screen does the welcoming. While the game loads, the player's shovel digs down a shaft through
the world's layers past a Bunny, a Phoenix and a Star Whale to the Abyss Elder (the loop in one picture, as on the
store's DIG DEEPER thumbnail), and a HOW TO PLAY board says the loop in three lines. When it is ready: WELCOME, <name>!
and PLAY!. In the world each first step then has a coach card: the step, one big instruction and one short reason.

    py art/ui/loading/make_loading_art.py
        -> art/ui/loading/loading_backdrop.png   (the backdrop, 1920 x 1080: the one image the screen would need)
           art/ui/loading/sample_first_minute.jpg (three frames at the Galaxy A16's 780 x 360, drawn at 2x)

The frames are drawn here with PIL in the house style (Theme's colours and fonts) to show the look before building
the Roblox screens; the backdrop is the real image the screen would use.
"""
import os
import random
import sys

from PIL import Image, ImageDraw, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
UI = os.path.dirname(HERE)
sys.path.insert(0, os.path.join(UI, "launch"))
import make_genre_art as G  # noqa: E402
import make_launch_art as M  # noqa: E402
import make_launch_r3 as R  # noqa: E402

INK = (34, 22, 30)
PAPER, PAPER_INK = (252, 240, 214), (88, 58, 40)
SOIL = ((132, 88, 55), (92, 59, 39))
TOPSOIL, TRENCH = (70, 44, 29), (30, 21, 17)
WOOD, WOOD_LIP = ((232, 172, 106), (184, 118, 64)), (122, 72, 38)
GREEN = ((140, 238, 74), (54, 186, 42), (30, 118, 32))
GOLD = (255, 204, 70)
FW, FH = 1560, 720  # the Galaxy A16 (780 x 360) at 2x
ICONS = os.path.join(UI, "icons2d", "out")
CAPTURE = os.path.join("D:" + os.sep, "roblox obs", "roblox", "Projects", "Dig for Animals", "Captures", "guide-dim-smoke-2026-12-06.jpg")
DISPLAY, BODY = "LuckiestGuy-Regular.ttf", "FredokaOne-Regular.ttf"


# ------------------------------------------------------------------ the backdrop (1920 x 1080)
TOP, BAND, SHAFT, SW = 330, 170, 1231, 104


def backdrop() -> Image.Image:
    img = G.sky(17, top=(36, 140, 236), bottom=(150, 214, 255), focus=(1480, 160))
    G.strata(img, TOP, ["BlossomValley", "EmberCore", "StarSide", "VoidIsles"], BAND)
    d = ImageDraw.Draw(img)
    d.rectangle((0, TOP + 4 * BAND, 1920, 1080), fill=(26, 16, 30))
    rows = [("Bunny", 0, (255, 250, 236), 120, 230), ("Phoenix", 1, (255, 216, 120), 140, 330),
            ("StarWhale", 2, (255, 236, 170), 132, 300)]
    for aid, i, light, h_, mw in rows:
        y0 = TOP + i * BAND
        box = (SHAFT + 70, y0 + 16, SHAFT + 70 + mw + 80, y0 + BAND - 10)
        R.pocket(img, box, light, (40, 24, 30))
        an = M.animal(aid, h_)
        if an.width > mw:
            k = mw / an.width
            an = an.resize((round(an.width * k), round(an.height * k)), Image.LANCZOS)
        ax, ay = (box[0] + box[2]) // 2 - an.width // 2, box[3] - 12 - an.height
        R.aura(img, an, ax, ay, M.lighter(light, 0.3), 16, 14, 0.9)
        img.alpha_composite(an, (ax, ay))
    cbox = (SHAFT + 40, TOP + 3 * BAND + 8, 1960, 1180)
    R.pocket(img, cbox, (220, 250, 255), (22, 12, 40))
    # the deepest animal stays a secret: a black silhouette with "???" (as the Index shows an animal not yet found)
    el = M.animal("AbyssElder", 210)
    sil = Image.new("RGBA", el.size, (18, 10, 24, 255))
    sil.putalpha(el.getchannel("A"))
    ex, ey = 1920 - 40 - el.width, 1000 - el.height
    R.aura(img, el, ex, ey, (150, 235, 255), 30, 26, 0.9)
    img.alpha_composite(sil, (ex, ey))
    q = M.text_img("???", M.font("LuckiestGuy-Regular.ttf", 64), (255, 255, 255), 8)
    img.alpha_composite(q, (ex + el.width // 2 - q.width // 2, ey + el.height // 2 - q.height // 2))
    R.embers(img, 20, 33, (cbox[0] + 100, cbox[1] + 50, 1900, 1040), [(120, 220, 255), (255, 255, 255)])
    return img


def shaft(img: Image.Image, progress: float):
    """The shovel's tunnel, dug to `progress` of the way down to the cave (the loading bar in the picture)."""
    bottom = TOP + round((4 * BAND - 20) * progress)
    d = ImageDraw.Draw(img)
    d.rectangle((SHAFT - SW // 2, TOP - 26, SHAFT + SW // 2, bottom), fill=(34, 22, 18))
    rnd = random.Random(8)
    for yy in range(TOP, bottom - 10, 32):
        for side in (-1, 1):
            s_ = rnd.randint(12, 20)
            xx = SHAFT + side * (SW // 2) + side * rnd.randint(-8, 4)
            d.rectangle((xx - s_, yy, xx + s_, yy + s_ * 1.3), fill=rnd.choice([(120, 82, 52), (98, 66, 42), (140, 98, 62)]),
                        outline=INK, width=3)
    G.shovel_dive(img, SHAFT, bottom - 40, 170, angle=200)
    R.dirt_fly(img, SHAFT, bottom - 10, 120, seed=4, n=10, spread=0.7)


def frame_bg(progress: float, base: Image.Image) -> Image.Image:
    img = base.copy()
    shaft(img, progress)
    img = img.crop((0, 120, 1920, 120 + 886))  # the phone's wider frame
    return img.resize((FW, FH), Image.LANCZOS)


# ------------------------------------------------------------------ house-style pieces (PIL stand-ins for Kit)
def vgrad(size, top, bottom) -> Image.Image:
    return M.gradient(size, top, bottom)


def rbox(img: Image.Image, box, r, top, bottom=None, ink=6):
    """A rounded box: a top-to-bottom gradient with an ink edge."""
    x0, y0, x1, y1 = [round(v) for v in box]
    w, h = x1 - x0, y1 - y0
    g = vgrad((w, h), top, bottom or top).convert("RGBA")
    m = Image.new("L", (w, h), 0)
    ImageDraw.Draw(m).rounded_rectangle((0, 0, w - 1, h - 1), r, fill=255)
    g.putalpha(m)
    img.alpha_composite(g, (x0, y0))
    if ink:
        ImageDraw.Draw(img).rounded_rectangle((x0, y0, x1, y1), r, outline=INK, width=ink)


def shadow(img: Image.Image, box, r, blur=10, alpha=110, dy=6):
    x0, y0, x1, y1 = box
    s = Image.new("RGBA", img.size, (0, 0, 0, 0))
    ImageDraw.Draw(s).rounded_rectangle((x0, y0 + dy, x1, y1 + dy), r, fill=(20, 10, 15, alpha))
    img.alpha_composite(s.filter(ImageFilter.GaussianBlur(blur)))


def text(img: Image.Image, xy, s, family, size, fill=(255, 255, 255), stroke=0, anchor="la"):
    f = M.font(family, size)
    d = ImageDraw.Draw(img)
    d.text(xy, s, font=f, fill=fill, stroke_width=stroke, stroke_fill=INK, anchor=anchor)
    return d.textlength(s, font=f)


def icon(img: Image.Image, name: str, cx, cy, size):
    ic = Image.open(os.path.join(ICONS, name + ".png")).convert("RGBA").resize((size, size), Image.LANCZOS)
    img.alpha_composite(ic, (round(cx - size / 2), round(cy - size / 2)))


def button(img: Image.Image, box, label: str, size: int):
    x0, y0, x1, y1 = box
    lip = 12
    shadow(img, box, 22)
    rbox(img, (x0, y0 + lip, x1, y1 + lip), 22, GREEN[2], ink=0)
    rbox(img, (x0, y0, x1, y1), 22, GREEN[0], GREEN[1], ink=0)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle((x0, y0, x1, y1 + lip), 22, outline=INK, width=7)
    d.rounded_rectangle((x0 + 16, y0 + 10, x1 - 16, y0 + 22), 6, fill=(200, 255, 160))
    text(img, ((x0 + x1) / 2, (y0 + y1) / 2 + 4), label, DISPLAY, size, stroke=6, anchor="mm")


def sign(img: Image.Image, cx, cy, label: str, size: int):
    w = ImageDraw.Draw(img).textlength(label, font=M.font(DISPLAY, size)) + size * 1.6
    h = size * 1.55
    box = (cx - w / 2, cy - h / 2, cx + w / 2, cy + h / 2)
    shadow(img, box, 14, blur=6, dy=4)
    rbox(img, (box[0], box[1] + 8, box[2], box[3] + 8), 14, WOOD_LIP, ink=0)
    rbox(img, box, 14, *WOOD, ink=0)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle((box[0], box[1], box[2], box[3] + 8), 14, outline=INK, width=6)
    for nx in (box[0] + 18, box[2] - 18):
        d.ellipse((nx - 7, cy - 7, nx + 7, cy + 7), fill=(154, 160, 174), outline=INK, width=3)
    text(img, (cx, cy + 3), label, DISPLAY, size, stroke=5, anchor="mm")


def panel(img: Image.Image, box):
    """The ground panel: soil, a topsoil band and a grass edge."""
    x0, y0, x1, y1 = box
    shadow(img, box, 26, blur=14, alpha=130, dy=8)
    rbox(img, box, 26, *SOIL, ink=0)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle((x0, y0, x1, y0 + 34), 26, fill=TOPSOIL)
    d.rectangle((x0, y0 + 18, x1, y0 + 34), fill=TOPSOIL)
    rnd = random.Random(5)
    x = x0 + 6
    while x < x1 - 10:  # grass tufts over the top edge
        h = rnd.randint(14, 24)
        d.polygon([(x, y0 + 4), (x + 9, y0 - h), (x + 18, y0 + 4)], fill=(91, 199, 72), outline=INK)
        x += rnd.randint(16, 26)
    d.rounded_rectangle((x0, y0 + 6, x1, y0 + 18), 6, fill=(91, 199, 72))
    d.rounded_rectangle(box, 26, outline=INK, width=8)


# ------------------------------------------------------------------ the frames
STEPS = [  # (icon, big word, short line)
    ("icon_shovel", "THROW", "your shovel into the pit"),
    ("icon_animals", "DIG UP", "animals hiding underground"),
    ("icon_coin", "TAKE THEM HOME", "they earn coins for you"),
]


def how_to_play(img: Image.Image):
    box = (36, 150, 740, 560)
    panel(img, box)
    sign(img, (box[0] + box[2]) / 2, box[1] + 4, "HOW TO PLAY", 40)
    for i, (ic, word, line) in enumerate(STEPS):
        y = 250 + i * 104
        d = ImageDraw.Draw(img)
        d.rounded_rectangle((56, y - 46, 720, y + 46), 18, fill=(88, 64, 50), outline=INK, width=5)
        d.ellipse((66, y - 40, 146, y + 40), fill=(66, 47, 37), outline=INK, width=4)
        icon(img, ic, 106, y, 76)
        text(img, (166, y - 30), str(i + 1), BODY, 26, fill=GOLD, stroke=4)
        text(img, (196, y - 34), word, DISPLAY, 44, stroke=5)
        text(img, (166, y + 8), line, BODY, 30, fill=(255, 236, 200), stroke=0)
    # an arrow between the steps' numbers reads as an order without words
    return box


def title(img: Image.Image):
    t = M.text_img("DIG FOR ANIMALS", M.font(DISPLAY, 82), (255, 222, 70), 10)
    img.alpha_composite(t, (1170 - t.width // 2, 18))


def loading_frame(base, progress: float, name: str) -> Image.Image:
    img = frame_bg(progress, base).convert("RGBA")
    title(img)
    how_to_play(img)
    # the bar: a trench the shovel digs along, and a tip
    d = ImageDraw.Draw(img)
    x0, y0, x1, y1 = 36, 596, 740, 648
    rbox(img, (x0, y0, x1, y1), 24, TRENCH, ink=6)
    rbox(img, (x0 + 6, y0 + 6, x0 + 6 + (x1 - x0 - 12) * progress, y1 - 6), 18, GOLD, (236, 164, 42), ink=0)
    text(img, ((x0 + x1) / 2, (y0 + y1) / 2 + 2), f"DIGGING IN... {round(progress * 100)}%", DISPLAY, 32, stroke=5, anchor="mm")
    text(img, (388, 684), "Tip: the deeper you dig, the rarer the animals!", BODY, 28, fill=(255, 255, 255), stroke=4, anchor="mm")
    return img


def ready_frame(base, name: str) -> Image.Image:
    img = frame_bg(1.0, base).convert("RGBA")
    title(img)
    how_to_play(img)
    text(img, (40, 586), f"WELCOME, {name.upper()}!", DISPLAY, 46, fill=GOLD, stroke=6)
    text(img, (42, 646), "Your first dig is ready.", BODY, 30, stroke=4)
    button(img, (444, 584, 740, 680), "PLAY!", 62)
    return img


def coach_frame() -> Image.Image:
    cap = Image.open(CAPTURE).convert("RGB")
    h = round(cap.width * FH / FW)
    cap = cap.crop((0, 60, cap.width, 60 + h)).resize((FW, FH), Image.LANCZOS)
    img = cap.convert("RGBA")
    box = (404, 26, 1156, 210)
    shadow(img, box, 26, blur=12, alpha=140, dy=8)
    rbox(img, box, 26, PAPER, ink=7)
    d = ImageDraw.Draw(img)
    # the guide: the player's first animal, the Bunny, on a round plate
    d.ellipse((424, 46, 564, 186), fill=(170, 220, 120), outline=INK, width=6)
    bunny = M.animal("Bunny", 118)
    img.alpha_composite(bunny, (494 - bunny.width // 2, 172 - bunny.height))
    text(img, (588, 44), "STEP 2 OF 3", BODY, 26, fill=PAPER_INK)
    for i in range(3):  # paws as step pips
        cx = 790 + i * 34
        d.ellipse((cx - 12, 46, cx + 12, 70), fill=GOLD if i < 2 else (214, 196, 160), outline=INK, width=3)
    text(img, (586, 80), "PRESS E TO DIG!", DISPLAY, 58, stroke=7)
    text(img, (588, 150), "Dig down to find your first animal!", BODY, 28, fill=PAPER_INK)
    return img


def label(img: Image.Image, s: str) -> Image.Image:
    out = Image.new("RGBA", (img.width, img.height + 56), (34, 22, 30, 255))
    out.alpha_composite(img, (0, 56))
    text(out, (18, 12), s, BODY, 30, fill=(255, 236, 200))
    return out


def main():
    base = backdrop()
    base.convert("RGB").save(os.path.join(HERE, "loading_backdrop.png"))
    # the upload file: Roblox keeps 1024 px at most, so the loading screen's picture goes up at 1024 x 576
    base.convert("RGB").resize((1024, 576), Image.LANCZOS).save(os.path.join(HERE, "loading_backdrop_upload.png"))
    frames = [
        label(loading_frame(base, 0.64, "soes"), "1  Loading: the shovel digs down while the game loads; HOW TO PLAY in three lines"),
        label(ready_frame(base, "soes"), "2  Ready: WELCOME, <name>! and PLAY! (returning players: WELCOME BACK and a tip)"),
        label(coach_frame(), "3  In the world: a coach card for each first step (step, instruction, why) with the arrow"),
    ]
    sheet = Image.new("RGBA", (FW, sum(f.height for f in frames) + 20 * (len(frames) - 1)), (20, 12, 18, 255))
    y = 0
    for f in frames:
        sheet.alpha_composite(f, (0, y))
        y += f.height + 20
    out = os.path.join(HERE, "sample_first_minute.jpg")
    sheet.convert("RGB").save(out, quality=90)
    print(out)


if __name__ == "__main__":
    main()
