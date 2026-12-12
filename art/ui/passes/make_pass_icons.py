"""Dig for Animals: the game pass page icons (launch, 2026-12-10). Max uploads these when he creates the passes on
Roblox (they are not in the in-game upload pack; the shop's PASSES cards use icon_x2coins / icon_fastdig / icon_vip from
atlas_icons). Roblox shows a pass image cropped to a circle, so everything sits inside the middle circle: a burst in the
pass's swatch colour (Theme.Swatch, as its shop card) and the same drawing as the shop card (art/ui/icons2d).

    py art/ui/passes/make_pass_icons.py  -> art/ui/passes/pass_<id>.png (512 x 512)
"""
import math
import os

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
ICONS = os.path.join(HERE, "..", "icons2d", "out")
PASSES = [  # id, icon, swatch top, swatch bottom
    ("x2coins", "icon_x2coins", (255, 190, 70), (244, 128, 30)),
    ("fastdig", "icon_fastdig", (102, 204, 255), (36, 138, 240)),
    ("vip", "icon_vip", (206, 128, 255), (142, 66, 228)),
]


def make(icon: str, top, bottom) -> Image.Image:
    S = 1024
    img = Image.new("RGBA", (S, S))
    d = ImageDraw.Draw(img)
    for y in range(S):  # the swatch's gradient, top to bottom
        t = y / (S - 1)
        d.line((0, y, S, y), fill=tuple(round(top[i] + (bottom[i] - top[i]) * t) for i in range(3)) + (255,))
    rays = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    rd = ImageDraw.Draw(rays)
    for i in range(20):
        a0 = i / 20 * 2 * math.pi
        a1 = a0 + 0.16
        rd.polygon([(S / 2, S / 2), (S / 2 + 1500 * math.cos(a0), S / 2 + 1500 * math.sin(a0)), (S / 2 + 1500 * math.cos(a1), S / 2 + 1500 * math.sin(a1))], fill=(255, 255, 255, 52))
    img.alpha_composite(rays)
    art = Image.open(os.path.join(ICONS, icon + ".png")).convert("RGBA")
    art = art.crop(art.getchannel("A").getbbox())
    art.thumbnail((int(S * 0.66), int(S * 0.66)), Image.LANCZOS)  # inside the circle Roblox crops to
    img.alpha_composite(art, ((S - art.width) // 2, (S - art.height) // 2))
    return img.resize((512, 512), Image.LANCZOS)


if __name__ == "__main__":
    for pid, icon, top, bottom in PASSES:
        p = os.path.join(HERE, f"pass_{pid}.png")
        make(icon, top, bottom).convert("RGB").save(p)
        print(p)
