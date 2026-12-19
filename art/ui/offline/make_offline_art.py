"""Dig for Animals: the leaderboard columns, the leave banner and the welcome-back popup, a sample for Max (the GUI chat,
2026-12-18). Nothing is uploaded or wired.

Max: "Lets improve this leaderboard. Now it only says "Coins" add something else like playtime or rebirths also. Also
add the second image when players decide to leave the game, a pop up that says something like "YOU EARN MONEY WHILE
OFFLINE", add an offline earning when the players join the game after being offline for a while so they know how much
they earned."

    py art/ui/offline/make_offline_art.py
        -> art/ui/offline/sample_offline.jpg (three frames at the Galaxy A16's 780 x 360, drawn at 2x)

Drawn with PIL in the house style (Theme's colours and fonts, the stand-ins from art/ui/loading/make_loading_art.py)
over a capture of our hub (read in place from the vault, not copied). The player list and the Roblox menu are drawn by
Roblox: they show here as plain grey stand-ins, only to place our parts.
"""
import os
import sys

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
UI = os.path.dirname(HERE)
sys.path.insert(0, os.path.join(UI, "loading"))
import make_loading_art as L  # noqa: E402

FW, FH = L.FW, L.FH
INK, GOLD = L.INK, L.GOLD
DISPLAY, BODY = L.DISPLAY, L.BODY
CAPTURES = os.path.join("D:" + os.sep, "roblox obs", "roblox", "Projects", "Dig for Animals", "Captures")
HUB = os.path.join(CAPTURES, "2026-12-12 hub v2 in play - overview.jpg")
TUNNEL = ((66, 47, 37), (41, 29, 24))
GREY = (200, 204, 212)


def world(dim: float) -> Image.Image:
    cap = Image.open(HUB).convert("RGB")
    h = round(cap.width * FH / FW)
    cap = cap.crop((0, (cap.height - h) // 2, cap.width, (cap.height - h) // 2 + h)).resize((FW, FH), Image.LANCZOS)
    img = cap.convert("RGBA")
    if dim > 0:
        img.alpha_composite(Image.new("RGBA", img.size, (8, 6, 10, round(255 * dim))))
    return img


def fit_text(s: str, family: str, size: int, width: int) -> int:
    d = ImageDraw.Draw(Image.new("RGBA", (4, 4)))
    while size > 10 and d.textlength(s, font=L.M.font(family, size)) > width:
        size -= 1
    return size


def gold_text(img: Image.Image, cx, cy, s: str, size: int, stroke: int):
    """Display words in the title's gold (light at the top, orange at the foot) with an ink edge."""
    t = L.M.text_img(s, L.M.font(DISPLAY, size), (255, 222, 70), stroke)
    shade = L.M.gradient(t.size, (255, 240, 130), (255, 168, 36)).convert("RGBA")
    # keep the ink edge: recolour only the fill (pixels near the text's own gold)
    px, sh = t.load(), shade.load()
    for y in range(t.height):
        for x in range(t.width):
            r, g, b, a = px[x, y]
            if a > 0 and r > 200 and g > 150:
                sr, sg, sb, _ = sh[x, y]
                px[x, y] = (sr, sg, sb, a)
    img.alpha_composite(t, (round(cx - t.width / 2), round(cy - t.height / 2)))


def burst(img: Image.Image, cx, cy, r, rays=16, alpha=70):
    import math
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    for i in range(rays):
        a0 = (i / rays) * 2 * math.pi
        a1 = a0 + math.pi / rays
        d.polygon([(cx, cy), (cx + r * math.cos(a0), cy + r * math.sin(a0)), (cx + r * math.cos(a1), cy + r * math.sin(a1))], fill=(255, 214, 72, alpha))
    img.alpha_composite(layer)


# ------------------------------------------------------------------ 1  the player list's columns
def list_frame() -> Image.Image:
    img = world(0.15)
    d = ImageDraw.Draw(img)
    box = (930, 14, 1546, 168)
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    ImageDraw.Draw(layer).rounded_rectangle(box, 18, fill=(24, 26, 30, 205))
    img.alpha_composite(layer)
    cols = [("Coins", "3,362"), ("Rebirths", "2"), ("Time", "1h 24m")]
    L.text(img, (962, 32), "People", BODY, 24, fill=GREY)
    for i, (head, value) in enumerate(cols):
        cx = 1236 + i * 118
        L.text(img, (cx, 46), head, BODY, 24, fill=GREY, anchor="mm")
        L.text(img, (cx, 118), value, BODY, 30, fill=(255, 255, 255), anchor="mm")
    d.ellipse((958, 96, 998, 136), fill=(90, 96, 108))
    L.text(img, (1012, 118), "soes", BODY, 30, fill=(255, 255, 255), anchor="lm")
    L.text(img, (1546, 206), "Roblox draws the list; we add Rebirths and Time", BODY, 26, fill=(255, 255, 255), stroke=4, anchor="rm")
    return img


# ------------------------------------------------------------------ 2  the leave banner (over the Roblox menu)
def leave_frame() -> Image.Image:
    img = world(0.55)
    # the Roblox menu (a stand-in: Roblox draws it, over the game)
    box = (420, 126, 1140, 594)
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    ld = ImageDraw.Draw(layer)
    ld.rounded_rectangle(box, 16, fill=(30, 32, 38, 235))
    for i, word in enumerate(["Leave", "Respawn", "Resume"]):
        x0 = box[0] + 20 + i * 232
        ld.rounded_rectangle((x0, box[3] - 80, x0 + 216, box[3] - 24), 10, fill=(52, 56, 64, 255))
    img.alpha_composite(layer)
    for i, word in enumerate(["Leave", "Respawn", "Resume"]):
        L.text(img, (box[0] + 128 + i * 232, box[3] - 52), word, BODY, 26, fill=GREY, anchor="mm")
    L.text(img, ((box[0] + box[2]) / 2, (box[1] + box[3]) / 2 - 30), "the Roblox menu", BODY, 30, fill=(120, 126, 138), anchor="mm")
    # ours: the line at the top, coins either side, and the honest small print on a wood board at the foot
    line = "YOU EARN COINS WHILE OFFLINE!"
    size = fit_text(line, DISPLAY, 66, FW - 300)
    gold_text(img, FW / 2, 66, line, size, 9)
    for cx, rot in ((70, -14), (FW - 70, 14)):
        coin = Image.open(os.path.join(L.ICONS, "icon_coin.png")).convert("RGBA").resize((104, 104), Image.LANCZOS).rotate(rot, expand=True)
        img.alpha_composite(coin, (round(cx - coin.width / 2), round(66 - coin.height / 2)))
    sub = "Your animals keep earning for up to 2 hours. Come back to collect!"
    w = ImageDraw.Draw(img).textlength(sub, font=L.M.font(BODY, 30)) + 64
    board = (FW / 2 - w / 2, 622, FW / 2 + w / 2, 690)
    L.shadow(img, board, 16, blur=6, dy=4)
    L.rbox(img, (board[0], board[1] + 8, board[2], board[3] + 8), 16, L.WOOD_LIP, ink=0)
    L.rbox(img, board, 16, *L.WOOD, ink=0)
    ImageDraw.Draw(img).rounded_rectangle((board[0], board[1], board[2], board[3] + 8), 16, outline=INK, width=6)
    L.text(img, (FW / 2, (board[1] + board[3]) / 2 + 2), sub, BODY, 30, stroke=4, anchor="mm")
    return img


# ------------------------------------------------------------------ 3  welcome back
def welcome_frame() -> Image.Image:
    img = world(0.5)
    box = (400, 74, 1160, 694)
    L.panel(img, box)
    body = (424, 128, 1136, 670)
    L.rbox(img, body, 20, *TUNNEL, ink=5)
    L.sign(img, (box[0] + box[2]) / 2, box[1] + 4, "WELCOME BACK!", 42)
    cx = (box[0] + box[2]) / 2
    gold_text(img, cx, 184, "OFFLINE EARNINGS", 46, 7)
    burst(img, cx, 320, 170)
    for dx, dy, s, rot in ((-74, 330, 112, -16), (74, 336, 104, 18), (0, 300, 142, -4)):
        coin = Image.open(os.path.join(L.ICONS, "icon_coin.png")).convert("RGBA").resize((s, s), Image.LANCZOS).rotate(rot, expand=True)
        img.alpha_composite(coin, (round(cx + dx - coin.width / 2), round(dy - coin.height / 2)))
    gold_text(img, cx, 452, "+4,320", 84, 9)
    L.text(img, (cx, 514), "Your animals earned this in 1 h 12 min.", BODY, 28, stroke=4, anchor="mm")
    L.button(img, (cx - 170, 552, cx + 170, 636), "CLAIM!", 54)
    return img


def main():
    frames = [
        L.label(list_frame(), "1  The player list: Coins, Rebirths and Time (play time), all three from the server"),
        L.label(leave_frame(), "2  The Roblox menu opens (the player may leave): our line at the top, the small print at the foot"),
        L.label(welcome_frame(), "3  Joining after an absence: what the animals earned; CLAIM! sends the coins to the counter"),
    ]
    sheet = Image.new("RGBA", (FW, sum(f.height for f in frames) + 20 * (len(frames) - 1)), (20, 12, 18, 255))
    y = 0
    for f in frames:
        sheet.alpha_composite(f, (0, y))
        y += f.height + 20
    out = os.path.join(HERE, "sample_offline.jpg")
    sheet.convert("RGB").save(out, quality=90)
    print(out)


if __name__ == "__main__":
    main()
