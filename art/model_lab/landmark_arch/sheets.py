"""Review sheets for the dig site arch, made from the build's own renders (no Blender):
  py sheets.py <ABSOLUTE out dir>
Writes <out>/review/DigSiteArch_silhouette_64.png (the black front silhouette, 64 px on its longer side),
DigSiteArch_silhouette_sheet.png (the same beside an 8x copy) and DigSiteArch_far_sheet.png (the player view at the
size it has on a 1080 px high screen with a 70 degree field of view from 80, 200 and 400 studs, in colour and grey).
"""
import json
import math
import os
import sys

import numpy as np
from PIL import Image

OUT = os.path.abspath(sys.argv[1])
NAME = "DigSiteArch"
with open(os.path.join(OUT, "arch.json"), encoding="utf-8") as f:
    HEIGHT = json.load(f)["sockets"]["Top"][2]  # studs, the model without its outline (21.94 since round 3, was 22.45)
WIDTH = 26.14  # studs, the outline counted: the front render's box is this wide
BG = np.array([0x5E, 0x5A, 0x54])  # kit_config.RENDER["background"]


def cut(path):
    """The render cropped to the model, and the model's mask."""
    img = Image.open(path).convert("RGB")
    a = np.asarray(img).astype(int)
    mask = np.abs(a - BG).max(axis=2) > 14
    ys, xs = np.where(mask)
    box = (xs.min(), ys.min(), xs.max() + 1, ys.max() + 1)
    return img.crop(box), Image.fromarray((mask * 255).astype(np.uint8)).crop(box)


def measure():
    """Front view, counted in pixels of the painted render: each colour's share of the model, and the front area in
    square studs of the bone and of each secondary shape (by colour and place)."""
    import colorsys
    img, mask = cut(os.path.join(OUT, "renders", f"{NAME}_front_big.png"))
    a = np.asarray(img).astype(float) / 255
    m = np.asarray(mask) > 0
    h, w = m.shape
    per = w / WIDTH  # pixels per stud
    hsv = np.array([colorsys.rgb_to_hsv(*px) for px in a.reshape(-1, 3)]).reshape(h, w, 3)
    hue, sat, val = hsv[..., 0] * 360, hsv[..., 1], hsv[..., 2]
    x = (np.arange(w)[None, :] + 0.5) / per - WIDTH / 2 + np.zeros((h, 1))
    z = (h - np.arange(h)[:, None] - 0.5) / per - 0.07 + np.zeros((1, w))
    # the plinths' brown (round 3) is as dark as the outline's anti-aliased edge, so they are found by place: the
    # plinths' front faces (z 0 to 2.67, 6.33 to 13 from the middle), and the outline is the dark rest
    plinth = m & (z > 0.0) & (z < 8 * 2 / 3 / 2) & (np.abs(x) > 9.5 * 2 / 3) & (np.abs(x) < 13.0)
    line = m & (val < 0.3) & ~plinth
    brown = plinth & ~line
    cream = m & ~line & ~brown & (sat < 0.3)
    teal = m & ~line & ~brown & ~cream & (hue > 150) & (hue < 215)
    yellow = m & ~line & ~brown & ~cream & (hue >= 36) & (hue < 70)
    orange = m & ~line & ~brown & ~cream & ~teal & ~yellow
    body = m & ~line
    area = lambda k: float(k.sum()) / per ** 2
    share = lambda k: 100 * float(k.sum()) / float(body.sum())
    print(f"[sheets] front view, {per:.1f} px per stud: orange {share(orange):.0f} %, yellow {share(yellow):.0f} %, teal {share(teal):.0f} %, brown {share(brown):.0f} %, cream {share(cream):.0f} % of the painted pixels (outline {100 * float(line.sum()) / float(m.sum()):.0f} % of all)")
    parts = {"bone": cream, "arch ring (both halves)": yellow, "arch ring, one half": yellow & (x > 0), "one plinth": brown & (x > 0),
             "one capital": teal & (x > 5), "keystone": teal & (np.abs(x) < 3)}
    bone = area(cream)
    for name, k in parts.items():
        print(f"[sheets]   {name}: {area(k):.1f} square studs" + ("" if name == "bone" else f", the bone is {bone / area(k):.2f} times that"))
    grey = np.asarray(img.convert("L")).astype(float)
    print("[sheets] grey value (0 to 255): " + ", ".join(f"{n} {grey[k].mean():.0f}" for n, k in (("cream", cream), ("yellow", yellow), ("orange", orange), ("teal", teal), ("brown", brown))))
    # round 3: the orange runs of each pillar's shaft below and above the teal capital, in pixel rows of the front view
    for side, xs in (("left", (x < -7.5) & (x > -12)), ("right", (x > 7.5) & (x < 12))):
        rows_o = np.where((orange & xs).any(axis=1))[0]
        rows_t = np.where((teal & xs).any(axis=1))[0]
        below = int(((rows_o > rows_t.max())).sum())
        above = int(((rows_o < rows_t.min())).sum())
        print(f"[sheets] {side} pillar: orange {below} px below the capital, {above} px above it ({below / above:.2f} : 1), capital {rows_t.max() - rows_t.min() + 1} px")
    # round 3: background under the lower knobs. Per pixel column across a knob: from the knob's lowest pixel (above
    # z 15.5, so the anti-aliased edge under the ring is not taken for cream) down to the span or pillar, is there
    # any background? Reports the columns with none, and the contact: the unbroken run of such columns round the
    # knob's middle (a ball on a flat top always leaves a thin wedge of background beside its contact).
    knobby = m & ~line & (z > 15.5) & (sat < 0.35)
    for side in (-1, 1):
        cols = [c for c in range(w) if 4.0 < side * x[0, c] < 7.2 and knobby[:, c].any()]
        ok = {}
        for c in cols:
            r = np.where(knobby[:, c])[0].max()
            below = m[r + 1:, c]
            body = np.where(~line[r + 1:, c] & below)[0]
            first_body = int(body[0]) if len(body) else len(below)
            gap = ~below[:first_body]
            ok[c] = not bool((gap[1:] & gap[:-1]).any())  # two background pixels in a row: one alone is the outline's anti-aliased edge (102, 91, 71 is within 14 of the grey)
        centre = min(cols, key=lambda c: abs(side * x[0, c] - 5.6))
        lo = hi = centre
        while lo - 1 in ok and ok[lo - 1]:
            lo -= 1
        while hi + 1 in ok and ok[hi + 1]:
            hi += 1
        run = (hi - lo + 1) / per if ok[centre] else 0.0
        print(f"[sheets] {'left' if side < 0 else 'right'} lower knob: {sum(ok.values())} of {len(cols)} columns run from the knob into the span or pillar with no background; unbroken contact {run:.2f} studs wide round its middle (x {side * 5.6:+.1f})")


def main():
    folder = os.path.join(OUT, "review")
    os.makedirs(folder, exist_ok=True)
    # the black silhouette from the front
    _, mask = cut(os.path.join(OUT, "renders", f"{NAME}_front_big.png"))
    w, h = mask.size
    k = 64 / max(w, h)
    small = mask.resize((max(1, round(w * k)), max(1, round(h * k))), Image.LANCZOS)
    sil = Image.fromarray(np.where(np.asarray(small) > 127, 0, 255).astype(np.uint8))
    sil.save(os.path.join(folder, f"{NAME}_silhouette_64.png"))
    big = sil.resize((sil.width * 8, sil.height * 8), Image.NEAREST)
    sheet = Image.new("L", (big.width + sil.width + 60, big.height + 40), 255)
    sheet.paste(sil, (20, 20))
    sheet.paste(big, (40 + sil.width, 20))
    sheet.save(os.path.join(folder, f"{NAME}_silhouette_sheet.png"))
    print(f"[sheets] silhouette {sil.width} x {sil.height} px, filled {float((np.asarray(sil) == 0).mean()):.2f} of its box")
    # the far views
    model, _ = cut(os.path.join(OUT, "renders", f"{NAME}_player_big.png"))
    per_stud = 1080 / (2 * math.tan(math.radians(35)))  # pixels per stud at a distance of 1 stud
    sizes = [(d, per_stud / d * HEIGHT) for d in (80, 200, 400)]
    cells = []
    for d, px in sizes:
        s = px / model.height
        im = model.resize((max(1, round(model.width * s)), max(1, round(px))), Image.LANCZOS)
        cells.append((d, im))
    zoom = cells[-1][1].resize((cells[-1][1].width * 4, cells[-1][1].height * 4), Image.NEAREST)
    width = sum(im.width for _, im in cells) + zoom.width + 150
    height = max(max(im.height for _, im in cells), zoom.height) + 40
    far = Image.new("RGB", (width, height * 2), tuple(BG))
    for row, grey in enumerate((False, True)):
        x = 30
        for im in [im for _, im in cells] + [zoom]:
            tile = im.convert("L").convert("RGB") if grey else im
            far.paste(tile, (x, row * height + height - 20 - im.height))
            x += im.width + 30
    far.save(os.path.join(folder, f"{NAME}_far_sheet.png"))
    print("[sheets] far views: " + ", ".join(f"{d} studs = {px:.0f} px high" for d, px in sizes) + "; then 400 studs 4x")


main()
measure()
