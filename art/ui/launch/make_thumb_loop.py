"""Dig for Animals: thumbnail loop candidates (thumbnails chat, 2026-12-18). Plan: loop/THUMB_LOOP_PLAN.md (Codex
approved). Max: "Lets recreate the thumbnails till all the 5 sonnet subagents select our thumbnail".

Every number drawn is the game's own (plan, "Honest content"):
- Phoenix: Secret, base odds 1 in 65,000 (RosterOdds), base income 1400 x 3600 = 5,040,000/s -> "+5.04M/S".
- Bunny: Common, income 1 x 3 = 3/s -> "+3/S".

    py art/ui/launch/make_thumb_loop.py [round]   -> art/ui/launch/out/loop/rNN/<candidate>.jpg (default: every round)

None of this replaces the launch set in final/.
"""

import os
import sys

from PIL import Image, ImageDraw, ImageFilter

import make_genre_art as G
import make_launch_art as M
import make_launch_r3 as R
from make_thumb_ideas import arrow, word

W, H = R.W, R.H
INK = R.INK
OUT = os.path.join(M.OUT, "loop")
SAFE_BOTTOM = round(H * 0.88)  # keep key elements above this line (the player count covers the bottom)

PHOENIX_INCOME = "+5.04M/S"
BUNNY_INCOME = "+3/S"


def income_tag(img, text, x, y, size, anchor="l"):
    """Coin icon + yellow income text, the game's own '+N/s' (DropHud draws the coin and the text the same way)."""
    f = M.font("LuckiestGuy-Regular.ttf", size)
    num = M.text_img(text, f, G.YELLOW, max(5, size // 9))
    coin = Image.open(G.ICON_COIN).convert("RGBA")
    ch = round(num.height * 0.95)
    coin = coin.resize((ch, ch), Image.LANCZOS)
    total = coin.width + 10 + num.width
    x0 = {"l": x, "c": x - total // 2, "r": x - total}[anchor]
    img.alpha_composite(coin, (x0, y + (num.height - ch) // 2))
    img.alpha_composite(num, (x0 + coin.width + 10, y))
    return total, num.height


def odds_block(img, x, y, size):
    """SECRET pill over '1 IN 65K' (the Index's base odds)."""
    p = R.rarity_pill("Secret", round(size * 0.62))
    img.alpha_composite(p, (x, y))
    f = M.font("LuckiestGuy-Regular.ttf", size)
    od = M.text_img("1 IN 65K", f, (255, 255, 255), max(6, size // 9))
    img.alpha_composite(od, (x, y + p.height + 6))
    return max(p.width, od.width), p.height + 6 + od.height


def deep_shaft(img, cx, top, bottom, w, glow):
    """A cut-away shaft from the grass down into the glowing Ember Core layer: shows the dig is deep."""
    d = ImageDraw.Draw(img)
    d.rectangle((cx - w // 2, top, cx + w // 2, bottom), fill=(30, 18, 16))
    lit = Image.new("RGBA", img.size, (0, 0, 0, 0))
    ImageDraw.Draw(lit).ellipse((cx - w, bottom - w * 0.7, cx + w, bottom + w * 0.5), fill=glow + (230,))
    img.alpha_composite(lit.filter(ImageFilter.GaussianBlur(40)))
    d.line((cx - w // 2, top, cx - w // 2, bottom), fill=INK, width=8)
    d.line((cx + w // 2, top, cx + w // 2, bottom), fill=INK, width=8)


# ---------------------------------------------------------------- round 1

def r1_L1_small_to_huge():
    """'Small to huge' (Evolve A Pet won its grid with it): a tiny Bunny from a shallow hole on the left, a red arrow,
    a huge Secret Phoenix bursting from a deep glowing pit on the right; the real incomes +3/S and +5.04M/S."""
    img = G.sky(31, top=(36, 140, 236), bottom=(160, 220, 255), focus=(1300, 360), clouds=True)
    sb = M.sunburst(1500, (255, 214, 120), 0.85)
    img.alpha_composite(sb, (1290 - sb.width // 2, 420 - sb.height // 2))
    R.ground(img, 800, ["BlossomValley", "CrystalFalls", "EmberCore"], 95)
    # left: avatar and a small hole with the Bunny
    av = G.avatar(330, "cheer")
    img.alpha_composite(av, (40, 812 - av.height))
    R.place_catch(img, "Bunny", 420, 800, 190, (255, 255, 255), 200, max_w=230, sink=30, dirt=4, spread=0.6)
    income_tag(img, BUNNY_INCOME, 420, 520, 64, anchor="c")
    # right: the deep pit and the Phoenix
    R.place_catch(img, "Phoenix", 1300, 800, 700, (255, 170, 40), 640, max_w=980, sink=120, dirt=14, spread=0.9)
    R.embers(img, 50, 23, (800, 120, 1880, 780), [(255, 200, 60), (255, 120, 30), (255, 240, 170)])
    arrow(img, (540, 480), (790, 420), bend=-150, width=40)
    tw, th = income_tag(img, PHOENIX_INCOME, 1880, 40, 150, anchor="r")
    odds_block(img, 60, 40, 120)
    return img.convert("RGB")


def r1_L2_i4_plus():
    """I4 (rainbow Secret hero, odds) plus the real income and a pit you can see into."""
    cx = 1250
    img = R.radial((W, H), (255, 240, 200), (30, 10, 60), (cx, 450), 1150)
    R.rays(img, (cx, 450), 34, (255, 255, 255), 54, seed=8)
    halo = Image.new("RGBA", img.size, (0, 0, 0, 0))
    hd = ImageDraw.Draw(halo)
    cols = [(255, 80, 80), (255, 170, 60), (255, 240, 80), (90, 230, 120), (80, 180, 255), (170, 110, 255)]
    for i, c in enumerate(cols):
        r = 520 - i * 34
        hd.ellipse((cx - r, 440 - r, cx + r, 440 + r), outline=c + (210,), width=30)
    img.alpha_composite(halo.filter(ImageFilter.GaussianBlur(6)))
    R.ground(img, 820, ["BlossomValley", "EmberCore"], 110)
    R.place_catch(img, "Phoenix", cx, 820, 740, (255, 200, 80), 640, max_w=1150, sink=150, dirt=16, rim=(255, 255, 255))
    R.thrower(img, 50, 820, 330, (cx - 280, 830), lift=170)
    R.sparkles(img, [(cx - 560, 190, 90), (cx + 560, 170, 80), (cx + 620, 600, 66), (cx, 70, 66)])
    w_, h_ = odds_block(img, 60, 30, 130)
    income_tag(img, PHOENIX_INCOME, 60, 30 + h_ + 10, 96)
    return img.convert("RGB")


# ---------------------------------------------------------------- round 3 (confirm 1 said: busy, tiny text at the bottom row)

def _small_to_huge_clean(with_avatar: bool):
    img = G.sky(31, top=(36, 140, 236), bottom=(160, 220, 255), focus=(1250, 380), clouds=False)
    sb = M.sunburst(1700, (255, 214, 120), 0.9)
    img.alpha_composite(sb, (1250 - sb.width // 2, 470 - sb.height // 2))
    R.ground(img, 830, ["BlossomValley", "EmberCore"], 125)
    bx = 360 if with_avatar else 300
    if with_avatar:
        av = G.avatar(300, "cheer")
        img.alpha_composite(av, (10, 842 - av.height))
    R.place_catch(img, "Bunny", bx, 830, 260, (255, 255, 255), 260, max_w=300, sink=34, dirt=0, spread=0.5)
    income_tag(img, BUNNY_INCOME, bx, 470, 92, anchor="c")
    R.place_catch(img, "Phoenix", 1270, 830, 780, (255, 170, 40), 700, max_w=1120, sink=130, dirt=0, spread=0.9)
    arrow(img, (bx + 150, 640), (bx + 470, 560), bend=-130, width=56)
    income_tag(img, PHOENIX_INCOME, 1890, 30, 170, anchor="r")
    odds_block(img, 40, 30, 150)
    return img.convert("RGB")


def r3_L1b_clean():
    """L1, simpler: no flying dirt or embers, no clouds, a bigger Bunny, bigger text, a fatter arrow; avatar kept."""
    return _small_to_huge_clean(True)


def r3_L1c_no_avatar():
    """L1b without the avatar: only the two animals, the arrow and the numbers."""
    return _small_to_huge_clean(False)


# ---------------------------------------------------------------- round 4 (the casual player: "small bunny, confusing", "egg was clearer")

def _two_groups(dark: bool):
    """Two clear groups, no avatar: left the Bunny (bigger) with +3/S over it; right the Phoenix with ALL its words
    (income, SECRET, 1 IN 65K) stacked over it. One fat arrow between. Plain ground, nothing else."""
    if dark:
        img = R.radial((W, H), (255, 214, 120), (40, 14, 70), (1300, 470), 1150)
        R.rays(img, (1300, 470), 28, (255, 240, 190), 60, seed=5)
    else:
        img = G.sky(31, top=(36, 140, 236), bottom=(160, 220, 255), focus=(1300, 420), clouds=False)
        sb = M.sunburst(1800, (255, 214, 120), 0.9)
        img.alpha_composite(sb, (1300 - sb.width // 2, 520 - sb.height // 2))
    R.ground(img, 860, ["BlossomValley", "EmberCore"], 110)
    bx = 300
    R.place_catch(img, "Bunny", bx, 860, 340, (255, 255, 255), 330, max_w=380, sink=40, dirt=0, spread=0.5)
    income_tag(img, BUNNY_INCOME, bx, 360, 110, anchor="c")
    R.place_catch(img, "Phoenix", 1330, 860, 700, (255, 170, 40), 700, max_w=1060, sink=120, dirt=0, spread=0.9)
    arrow(img, (bx + 210, 620), (bx + 560, 560), bend=-120, width=64)
    # the Phoenix's words, one block top right: income on top, SECRET 1 IN 65K under it
    tw, th = income_tag(img, PHOENIX_INCOME, 1890, 24, 150, anchor="r")
    f = M.font("LuckiestGuy-Regular.ttf", 124)
    od = M.text_img("1 IN 65K", f, (255, 255, 255), 14)
    pill = R.rarity_pill("Secret", 80)
    rowh = max(od.height, pill.height)
    x1 = 1890 - od.width
    x0 = x1 - 16 - pill.width
    y = 24 + th + 6
    img.alpha_composite(pill, (x0, y + (rowh - pill.height) // 2))
    img.alpha_composite(od, (x1, y + (rowh - od.height) // 2))
    return img.convert("RGB")


def r4_L1d_groups_sky():
    return _two_groups(False)


def r4_L1e_groups_dark():
    return _two_groups(True)


ROUNDS = {
    1: [("L1_small_to_huge", r1_L1_small_to_huge), ("L2_i4_plus", r1_L2_i4_plus)],
    3: [("L1b_clean", r3_L1b_clean), ("L1c_no_avatar", r3_L1c_no_avatar)],
    4: [("L1d_groups_sky", r4_L1d_groups_sky), ("L1e_groups_dark", r4_L1e_groups_dark)],
}


def check(path):
    im = Image.open(path)
    size = os.path.getsize(path)
    ok = im.size == (1920, 1080) and im.mode == "RGB" and size < 3 * 1024 * 1024
    print(f"  {os.path.relpath(path, M.REPO)}  {im.size[0]}x{im.size[1]} {im.mode} {round(size / 1024)} KB  {'OK' if ok else 'FAIL'}")
    if not ok:
        raise SystemExit("candidate fails the size check")


def main():
    rounds = [int(a) for a in sys.argv[1:]] or sorted(ROUNDS)
    for r in rounds:
        d = os.path.join(OUT, f"r{r:02d}")
        os.makedirs(d, exist_ok=True)
        print(f"round {r}")
        for name, fn in ROUNDS[r]:
            p = os.path.join(d, name + ".jpg")
            fn().save(p, quality=92)
            check(p)


if __name__ == "__main__":
    main()
