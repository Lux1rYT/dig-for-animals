"""Dig for Animals: thumbnail and icon IDEAS (thumbnails chat, 2026-12-18). Samples for Max to pick from; none
replaces the launch set in final/.

Max: "Keep on studying and then making different references/ideas." Each idea tests one lesson from the oddblockstudios
"front page test" video (its winning tile: the mechanic in one picture, one outlined word, no avatar; its fix: make
the hero look rarer) and from the competitor tiles seen in that video (every one shows an avatar doing one action,
at most two words). All animals, rarities and odds are the game's own (make_launch_r3.CATCH).

    py art/ui/launch/make_thumb_ideas.py  -> art/ui/launch/out/ideas/i1..i5 *.jpg, i6 icon *.png, ideas_sheet.jpg
"""

import math
import os

from PIL import Image, ImageDraw, ImageFilter

import make_genre_art as G
import make_launch_art as M
import make_launch_r3 as R

W, H = R.W, R.H
INK = R.INK
OUT = os.path.join(M.OUT, "ideas")


def word(img, text, x, y, size, rot=6, fill=(255, 255, 255)):
    """One big outlined word, tilted like the genre's (MERGE!)."""
    f = M.font("LuckiestGuy-Regular.ttf", size)
    t = M.text_img(text, f, fill, max(8, size // 8))
    sh = Image.new("RGBA", (t.width + 24, t.height + 24), (0, 0, 0, 0))
    sh.alpha_composite(M.text_img(text, f, INK, max(8, size // 8), stroke_fill=INK), (14, 18))
    sh.alpha_composite(t, (0, 0))
    sh = sh.rotate(rot, resample=Image.BICUBIC, expand=True)
    img.alpha_composite(sh, (x, y))
    return sh.size


def arrow(img, p0, p1, bend=-160, width=44, color=(236, 52, 48)):
    """A fat curved arrow with an ink edge (the genre's 'this becomes that')."""
    (x0, y0), (x1, y1) = p0, p1
    mx, my = (x0 + x1) / 2, (y0 + y1) / 2 + bend
    pts = [((1 - t) ** 2 * x0 + 2 * (1 - t) * t * mx + t * t * x1, (1 - t) ** 2 * y0 + 2 * (1 - t) * t * my + t * t * y1)
           for t in [k / 30 for k in range(31)]]
    end = pts[-4]
    ang = math.atan2(y1 - end[1], x1 - end[0])
    L = width * 1.6
    head = [(x1 + math.cos(ang) * L * 0.4, y1 + math.sin(ang) * L * 0.4),
            (x1 + math.cos(ang + 2.4) * L, y1 + math.sin(ang + 2.4) * L),
            (x1 + math.cos(ang - 2.4) * L, y1 + math.sin(ang - 2.4) * L)]
    d = ImageDraw.Draw(img)
    d.line(pts[:-2], fill=INK, width=width + 16, joint="curve")
    d.polygon(head, fill=INK, outline=INK, width=16)
    d.line(pts[:-2], fill=color, width=width, joint="curve")
    d.polygon(head, fill=color)


def warm_bg(cx, cy=450):
    img = R.radial((W, H), (255, 214, 96), (34, 14, 70), (cx, cy), 1100)
    R.rays(img, (cx, cy), 26, (255, 236, 170), 60, seed=21)
    return img


def i1_no_avatar():
    """Only the hero, huge, no avatar, no words: the video's grid had exactly one tile without an avatar, and it
    stood out because of that."""
    cx = 960
    img = warm_bg(cx, 420)
    R.ground(img, 900, ["EmberCore", "SudsySprings"], 90)
    R.place_catch(img, "Phoenix", cx, 900, 980, (255, 170, 40), 760, max_w=1700, sink=150, dirt=18, spread=0.9)
    R.embers(img, 80, 23, (80, 60, 1840, 860), [(255, 200, 60), (255, 120, 30), (255, 240, 170)])
    return img.convert("RGB")


def i2_one_word():
    """The launch Phoenix scene with one word instead of name + odds: the competitor tiles use two words at most."""
    cx = 1270
    img = warm_bg(cx)
    R.ground(img, 860, ["EmberCore", "SudsySprings", "GlowCircuit"], 80)
    R.place_catch(img, "Phoenix", cx, 860, 760, (255, 170, 40), 560, max_w=1180)
    R.thrower(img, 60, 860, 460, (cx - 250, 870), lift=200)
    R.embers(img, 60, 23, (cx - 700, 80, cx + 650, 840), [(255, 200, 60), (255, 120, 30), (255, 240, 170)])
    word(img, "DIG!", 90, 40, 260, rot=8)
    return img.convert("RGB")


def i3_mechanic():
    """The mechanic in one picture, like the video's MERGE! tile: a tiny Common Bunny from a small hole, a red
    arrow, a huge Secret Phoenix from a deep glowing pit. One word."""
    img = G.sky(31, top=(30, 120, 230), bottom=(150, 214, 255), focus=(1350, 430), clouds=True)
    sb = M.sunburst(1300, (255, 214, 120), 0.8)
    img.alpha_composite(sb, (1350 - sb.width // 2, 470 - sb.height // 2))
    R.ground(img, 880, ["BlossomValley", "EmberCore"], 100)
    R.place_catch(img, "Bunny", 330, 880, 230, (255, 255, 255), 230, max_w=260, sink=40, dirt=4, spread=0.7)
    R.place_catch(img, "Phoenix", 1360, 880, 840, (255, 170, 40), 620, max_w=1100, sink=130, dirt=12)
    arrow(img, (470, 600), (830, 560), bend=-200)
    word(img, "DEEPER!", 60, 40, 170, rot=6)
    R.sparkles(img, [(1880 - 120, 120, 80), (900, 230, 60)])
    return img.convert("RGB")


def i4_rarer_hero():
    """The video's fix: no new text, the hero just looks rarer. The Phoenix gets a rainbow 'Secret' halo and a light
    pillar; the only words are the odds, the number collectors read first."""
    cx = 1250
    img = R.radial((W, H), (255, 240, 200), (30, 10, 60), (cx, 450), 1150)
    R.rays(img, (cx, 450), 34, (255, 255, 255), 54, seed=8)
    # rainbow halo behind the hero
    halo = Image.new("RGBA", img.size, (0, 0, 0, 0))
    hd = ImageDraw.Draw(halo)
    cols = [(255, 80, 80), (255, 170, 60), (255, 240, 80), (90, 230, 120), (80, 180, 255), (170, 110, 255)]
    for i, c in enumerate(cols):
        r = 520 - i * 34
        hd.ellipse((cx - r, 460 - r, cx + r, 460 + r), outline=c + (210,), width=30)
    img.alpha_composite(halo.filter(ImageFilter.GaussianBlur(6)))
    pillar = Image.new("RGBA", img.size, (0, 0, 0, 0))
    ImageDraw.Draw(pillar).rectangle((cx - 170, 0, cx + 170, 900), fill=(255, 255, 230, 120))
    img.alpha_composite(pillar.filter(ImageFilter.GaussianBlur(50)))
    R.ground(img, 880, ["EmberCore", "SudsySprings"], 100)
    R.place_catch(img, "Phoenix", cx, 880, 780, (255, 200, 80), 580, max_w=1200, rim=(255, 255, 255))
    R.thrower(img, 50, 880, 430, (cx - 260, 890), lift=190)
    R.sparkles(img, [(cx - 560, 200, 96), (cx + 560, 180, 84), (cx + 620, 620, 70), (cx - 640, 640, 64), (cx, 80, 70)])
    f = M.font("LuckiestGuy-Regular.ttf", 170)
    od = M.text_img("1 IN 65K", f, G.YELLOW, 18)
    img.alpha_composite(od, (70, 70))
    p = R.rarity_pill("Secret", 100)
    img.alpha_composite(p, (80, 70 + od.height + 10))
    return img.convert("RGB")


def i5_collect():
    """Variety, the collector's hook: five animals from small to huge, each out of its own hole, Common to Secret
    left to right. Two words."""
    img = G.sky(44, top=(40, 130, 236), bottom=(160, 220, 255), focus=(1500, 380), clouds=True)
    R.ground(img, 900, ["BlossomValley", "CrystalFalls"], 90)
    row = [("Bunny", 140, 150, (255, 255, 255)), ("Fox", 380, 240, (150, 230, 120)), ("Kitsune", 690, 340, (120, 180, 255)),
           ("Griffin", 1070, 440, (200, 140, 255)), ("Phoenix", 1580, 620, (255, 170, 40))]
    for aid, x, h, glow in row:
        R.place_catch(img, aid, x, 900, h, glow, round(h * 0.75), max_w=round(h * (1.05 if aid != "Phoenix" else 1.15)), sink=round(h * 0.14),
                      dirt=4, spread=0.6)
    word(img, "DIG THEM ALL!", 50, 40, 150, rot=4)
    return img.convert("RGB")


def i6_icon_face():
    """Icon idea: the Phoenix's head and chest close up, filling the square. Faces read best at 150 px, the size
    players see; the launch icon shows the whole bird smaller."""
    img = R.icon_base((255, 220, 110), (40, 14, 80), ray_color=(255, 240, 180), ray_alpha=70)
    an = M.animal("Phoenix", 1500)
    bb = an.getchannel("A").getbbox()
    # keep the upper body: the head sits in the upper right of the q34 view
    bw, bh = bb[2] - bb[0], bb[3] - bb[1]
    crop = an.crop((bb[0] + round(bw * 0.42), bb[1], bb[0] + round(bw * 0.86), bb[1] + round(bh * 0.66)))
    k = 1000 / max(crop.width, crop.height)
    crop = crop.resize((round(crop.width * k), round(crop.height * k)), Image.LANCZOS)
    x, y = 512 - crop.width // 2, 1024 - crop.height + 40
    R.aura(img, crop, x, y, (255, 200, 80), 40, 40, 0.95)
    R.aura(img, crop, x, y, (255, 255, 255), 14, 10, 0.85)
    img.alpha_composite(crop, (x, y))
    R.embers(img, 30, 7, (60, 60, 960, 700), [(255, 200, 60), (255, 120, 30)])
    return img.resize((512, 512), Image.LANCZOS).convert("RGB")


IDEAS = [
    ("i1_no_avatar", i1_no_avatar, "I1 NO AVATAR, NO WORDS - vote: last 5/5"),
    ("i2_one_word", i2_one_word, "I2 ONE WORD DIG! - vote: 1 first, avg 3.2"),
    ("i3_mechanic", i3_mechanic, "I3 BUNNY -> PHOENIX, DEEPER! - 1 first, avg 3.8"),
    ("i4_rarer_hero", i4_rarer_hero, "I4 RARER HERO + ODDS - vote: 2 firsts, avg 2.0"),
    ("i5_collect", i5_collect, "I5 DIG THEM ALL! - vote: 0 firsts, avg 3.8"),
]


def main():
    os.makedirs(OUT, exist_ok=True)
    thumbs = []
    for name, fn, cap in IDEAS:
        t = fn()
        p = os.path.join(OUT, name + ".jpg")
        t.save(p, quality=92)
        thumbs.append((t, cap))
        print(os.path.relpath(p, M.REPO), round(os.path.getsize(p) / 1024), "KB")
    icon = i6_icon_face()
    ip = os.path.join(OUT, "i6_icon_face.png")
    icon.save(ip)
    print(os.path.relpath(ip, M.REPO), round(os.path.getsize(ip) / 1024), "KB")
    # sheet: 3 x 2 at 640 wide, captions under each; the icon in the last cell at 512 and at 150 with the launch icon
    cw, ch = 640, 360
    f = M.font("LuckiestGuy-Regular.ttf", 26)
    sheet = Image.new("RGB", (cw * 3 + 40, (ch + 50) * 2 + 20), (30, 24, 26))
    d = ImageDraw.Draw(sheet)
    for i, (t, cap) in enumerate(thumbs):
        x, y = 10 + (i % 3) * (cw + 10), 10 + (i // 3) * (ch + 50)
        sheet.paste(t.resize((cw, ch), Image.LANCZOS), (x, y))
        d.text((x + 4, y + ch + 8), cap, fill=(255, 255, 255), font=f)
    x, y = 10 + 2 * (cw + 10), 10 + (ch + 50)
    sheet.paste(icon.resize((300, 300), Image.LANCZOS), (x, y))
    launch = Image.open(os.path.join(os.path.dirname(OUT), "..", "final", "00_icon_phoenix.png")).convert("RGB")
    sheet.paste(icon.resize((150, 150), Image.LANCZOS), (x + 320, y))
    sheet.paste(launch.resize((150, 150), Image.LANCZOS), (x + 480, y))
    d.text((x + 320, y + 158), "I6 at 150", fill=(255, 255, 255), font=M.font("LuckiestGuy-Regular.ttf", 20))
    d.text((x + 480, y + 158), "launch at 150", fill=(255, 255, 255), font=M.font("LuckiestGuy-Regular.ttf", 20))
    d.text((x + 4, y + ch + 8), "I6 ICON: face close-up", fill=(255, 255, 255), font=f)
    sp = os.path.join(OUT, "ideas_sheet.jpg")
    sheet.save(sp, quality=88)
    print(os.path.relpath(sp, M.REPO))


if __name__ == "__main__":
    main()
