"""Dig for Animals: the store icons for the 3 game passes and the 12 Developer Products (2026-12-18).

Max: "I want u to study and create new icons for the gamepasses and also create for the remaining 12 gamepasses".
The study is in the vault: Research/Pass icon study 2026-12-18. These replace the pass icons of 2026-12-10
(make_pass_icons.py, pass_x2coins.png, pass_fastdig.png, pass_vip.png). Max uploads them himself on each item's page
on Roblox; they are not in the in-game upload pack.

One family: a 512 x 512 square, everything that matters inside the middle circle (Roblox's store crops pass icons to
a circle), a sunburst in the item's colour, an ink ring, and a mound of freshly dug soil with grass that the item
sits on, as if just dug up. The items are the game's own, drawn like the HUD icons (art/ui/icons2d: a thick ink
outline, flat cel shading lit from the top left). Ladders read three ways: the background climbs the game's rarity
colours (green, blue, purple, gold), the amount grows, and the tag and sparkles grow. Multipliers ("x2") are set in
FredokaOne (the Body font keeps the small x); words in Luckiest Guy (Display). No "FREE", no Robux symbol.

    py art/ui/passes/make_store_icons.py [Key ...]
        -> art/ui/passes/<Key>.png (DoubleCoins, FastDig, Vip), art/ui/products/<Key>.png (the 12 products),
           art/ui/passes/_store_icons_sheet.png (all 15 at full size and at 150 px)

Needs Microsoft Edge (headless) and the Roblox fonts LuckiestGuy and FredokaOne from the local Roblox install.
"""
import glob
import math
import os
import re
import shutil
import subprocess
import sys
import tempfile

from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
UI = os.path.dirname(HERE)
PRODUCTS = os.path.join(UI, "products")
sys.path.insert(0, os.path.join(UI, "icons2d"))
import build_icons2d as B  # noqa: E402  (the HUD icons' drawing helpers and items)

INK = B.INK
f = B.f


def _font(name):
    hits = sorted(glob.glob(os.path.join(os.environ.get("LOCALAPPDATA", ""), "Roblox", "Versions", "*", "content", "fonts", name)))
    if not hits:
        raise SystemExit(f"{name} not found in the local Roblox install")
    return hits[-1]


DISPLAY = _font("LuckiestGuy-Regular.ttf")
BODY = _font("FredokaOne-Regular.ttf")

# Theme.Swatch top / bottom / lip: the ladders climb the game's rarity colours (Theme.Rarity order)
TIER = {
    "green": ("#8CEE4A", "#36BA2A", "#1E7620"),
    "blue": ("#66CCFF", "#248AF0", "#1454AC"),
    "purple": ("#CE80FF", "#8E42E4", "#58229E"),
    "gold": ("#FFEE64", "#FFB420", "#C67E12"),
    "orange": ("#FFBE46", "#F4801E", "#B05010"),
}
RED_TAG = ("#FF5A48", "#D7322C", "#FF8F75")
WOOD = ("#E8AC6A", "#B8763F", "#F5C891")  # Kit.sign's wood
SOIL = ("#845837", "#5C3B27", "#A0704A")  # the panels' soil
GOLD = ("#FFC93B", "#ECA42A", "#FFE38A")


# ------------------------------------------------------------------ text, measured in the real fonts
def text_width(text, font, size):
    return ImageFont.truetype(font, 200).getlength(text) * size / 200


def label(x, y, text, size, family, fill="#FFFFFF", rot=0, stroke=None):
    """Words with a thick ink stroke under the fill; (x, y) is the middle of the text's cap height."""
    stroke = stroke or size * 0.17
    base = y + size * (0.36 if family == "DfaDisplay" else 0.35)
    t = f' transform="rotate({f(rot)} {f(x)} {f(y)})"' if rot else ""
    return (f'<text x="{f(x)}" y="{f(base)}" text-anchor="middle" font-family="{family}" font-size="{f(size)}" fill="{fill}" '
            f'stroke="{INK}" stroke-width="{f(stroke)}" paint-order="stroke" stroke-linejoin="round"{t}>{text}</text>')


def inside(cx, cy, w, h, rot, r=232):
    """True when the rounded box (corner radius 0.3 h), turned by rot about its centre, stays inside the circle of
    radius r round the icon's middle: Roblox's store crops pass icons to that circle."""
    k = h * 0.3 * (1 - 1 / math.sqrt(2))  # how far a rounded corner sits inside the square one
    for sx in (-1, 1):
        for sy in (-1, 1):
            vx, vy = B._rot(sx * (w / 2 - k), sy * (h / 2 - k), rot)
            if math.hypot(cx + vx - 256, cy + vy - 256) > r:
                return False
    return True


def tag(text, cx, cy, size, rot=-8, colours=RED_TAG):
    """A multiplier or count: chunky white FredokaOne on a red cel-shaded tag (the shop cards' x2 tag). It moves left
    (then up) from (cx, cy) until it sits inside the store's circle."""
    w = text_width(text, BODY, size) + size * 0.95
    h = size * 1.08
    while not inside(cx, cy, w, h, rot) and cx > 256:
        cx -= 2
        if cx < 330:
            cy -= 2
    shape = f'<rect x="{f(cx - w / 2)}" y="{f(cy - h / 2)}" width="{f(w)}" height="{f(h)}" rx="{f(h * 0.3)}"/>'
    d, a = B.cel(shape, *colours, s=h * 0.12, l=h * 0.08, angle=rot)
    halo = (f'<rect x="{f(cx - w / 2)}" y="{f(cy - h / 2)}" width="{f(w)}" height="{f(h)}" rx="{f(h * 0.3)}" fill="{INK}" '
            f'stroke="{INK}" stroke-width="{f(size * 0.2)}" transform="rotate({f(rot)} {f(cx)} {f(cy)})"/>')
    art = halo + f'<g transform="rotate({f(rot)} {f(cx)} {f(cy)})">{a}</g>' + label(cx, cy, text, size, "DfaBody", rot=rot, stroke=size * 0.2)
    return d, art


def sign(text, cx, cy, size, rot=-3):
    """A wooden sign (Kit.sign: wood, a dark lip, two nails) with white Luckiest Guy words."""
    while True:  # the largest size up to `size` whose sign fits inside the store's circle
        w = text_width(text, DISPLAY, size) + size * 1.25
        h = size * 1.42
        if inside(cx, cy, w, h, rot) or size < 30:
            break
        size -= 1
    x0, y0 = cx - w / 2, cy - h / 2
    board = f'<rect x="{f(x0)}" y="{f(y0)}" width="{f(w)}" height="{f(h)}" rx="{f(h * 0.22)}"/>'
    d, a = B.cel(board, *WOOD, s=h * 0.1, l=h * 0.07, angle=rot)
    lip = (f'<rect x="{f(x0 + 6)}" y="{f(y0 + h - h * 0.2)}" width="{f(w - 12)}" height="{f(h * 0.14)}" rx="{f(h * 0.07)}" fill="#7A4826"/>'
           f'<path d="M {f(x0 + h * 0.3)} {f(y0 + h * 0.3)} L {f(x0 + w - h * 0.3)} {f(y0 + h * 0.3)}" stroke="#C98A4E" stroke-width="5" stroke-linecap="round"/>')
    nails = "".join(f'<circle cx="{f(x)}" cy="{f(cy - h * 0.06)}" r="{f(h * 0.075)}" fill="#9AA0AE" stroke="{INK}" stroke-width="5"/>'
                    for x in (x0 + h * 0.3, x0 + w - h * 0.3))
    halo = (f'<rect x="{f(x0)}" y="{f(y0)}" width="{f(w)}" height="{f(h)}" rx="{f(h * 0.22)}" fill="{INK}" stroke="{INK}" '
            f'stroke-width="{f(size * 0.22)}" transform="rotate({f(rot)} {f(cx)} {f(cy)})"/>')
    art = (halo + f'<g transform="rotate({f(rot)} {f(cx)} {f(cy)})">{a}{lip}{nails}</g>'
           + label(cx, cy - h * 0.06, text, size, "DfaDisplay", rot=rot, stroke=size * 0.2))
    return d, art


# ------------------------------------------------------------------ the frame every icon shares
def ground_y(x):
    return 548 - 176 * math.sqrt(max(0.0, 1 - ((x - 256) / 330) ** 2))


def sparkle(x, y, r, rot=0):
    q = r * 0.16
    d = (f"M 0 {f(-r)} Q {f(q)} {f(-q)} {f(r)} 0 Q {f(q)} {f(q)} 0 {f(r)} Q {f(-q)} {f(q)} {f(-r)} 0 Q {f(-q)} {f(-q)} 0 {f(-r)} Z")
    return (f'<path d="{d}" transform="translate({f(x)} {f(y)}) rotate({f(rot)})" fill="#FFFFFF" stroke="{INK}" '
            f'stroke-width="{f(max(4, r * 0.14))}" stroke-linejoin="round" paint-order="stroke"/>')


def frame_back(tier):
    top, bottom, lip = TIER[tier]
    rays = "".join(
        f'<path d="M 256 236 L {f(256 + 420 * math.cos(math.radians(a)))} {f(236 + 420 * math.sin(math.radians(a)))} '
        f'L {f(256 + 420 * math.cos(math.radians(a + 9)))} {f(236 + 420 * math.sin(math.radians(a + 9)))} Z"/>'
        for a in range(0, 360, 20))
    defs = (f'<radialGradient id="bgG" gradientUnits="userSpaceOnUse" cx="256" cy="228" r="262">'
            f'<stop offset="0" stop-color="#FFFFFF" stop-opacity="0.55"/><stop offset="0.22" stop-color="{top}"/>'
            f'<stop offset="1" stop-color="{bottom}"/></radialGradient>'
            f'<radialGradient id="bgC" gradientUnits="userSpaceOnUse" cx="256" cy="228" r="262">'
            f'<stop offset="0" stop-color="{top}"/><stop offset="1" stop-color="{top}"/></radialGradient>'
            '<clipPath id="disc"><circle cx="256" cy="256" r="243"/></clipPath>')
    art = (f'<rect width="512" height="512" fill="{lip}"/>'
           f'<circle cx="256" cy="256" r="243" fill="url(#bgC)"/><circle cx="256" cy="256" r="243" fill="url(#bgG)"/>'
           f'<g clip-path="url(#disc)" fill="#FFFFFF" opacity="0.17">{rays}</g>')
    return defs, art


def frame_ground():
    mound = '<ellipse cx="256" cy="548" rx="330" ry="176"/>'
    d, a = B.cel(mound, *SOIL, s=22, l=14)
    pebbles = "".join(f'<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{ry}" fill="#6B4730" stroke="{INK}" stroke-width="5"/>'
                      for x, y, rx, ry in ((132, 452, 15, 10), (372, 470, 18, 11), (238, 486, 12, 8), (430, 420, 10, 7)))
    tufts = ""
    for x, s in ((92, 0.9), (168, 0.75), (348, 0.8), (424, 0.95)):
        gy = ground_y(x) + 4
        blades = [(-16 * s, -30 * s, -8), (0, -44 * s, 0), (16 * s, -32 * s, 8)]
        for dx, h, lean in blades:
            pts = [(x + dx - 7 * s, gy), (x + dx + lean * s + 0.0, gy + h), (x + dx + 7 * s, gy)]
            tufts += f'<path d="{B.poly(pts)}" fill="#5BC748" stroke="{INK}" stroke-width="6" stroke-linejoin="round"/>'
    art = (f'<g clip-path="url(#disc)">{a}'
           f'<path d="M -20 {f(ground_y(-20) + 26)} Q 256 {f(ground_y(256) + 2)} 532 {f(ground_y(532) + 26)}" fill="none" '
           f'stroke="#A0704A" stroke-width="0"/>{pebbles}{tufts}</g>')
    return d, art


def frame_ring():
    return (f'<circle cx="256" cy="256" r="243" fill="none" stroke="{INK}" stroke-width="14"/>'
            '<circle cx="256" cy="256" r="233" fill="none" stroke="#FFFFFF" stroke-opacity="0.32" stroke-width="5"/>')


# ------------------------------------------------------------------ putting the game's items in
_EMBED = [0]


def embed(doc, cx, cy, size, rot=0):
    """Another 512 x 512 icon document (its own ids prefixed) centred at (cx, cy), `size` units across."""
    _EMBED[0] += 1
    p = f"e{_EMBED[0]}_"
    inner = re.sub(r"^.*?<svg[^>]*>", "", doc, count=1, flags=re.S).replace("</svg>", "")
    ids = set(re.findall(r'id="([^"]+)"', inner))
    inner = re.sub(r'(id="|href="#|url\(#)([^")]+)', lambda m: m.group(1) + (p + m.group(2) if m.group(2) in ids else m.group(2)), inner)
    return f'<g transform="translate({f(cx)} {f(cy)}) rotate({f(rot)}) scale({f(size / 512)}) translate(-256 -256)">{inner}</g>'


SPADE = ('<rect x="-12" y="-118" width="24" height="132" rx="12"/>'
         '<rect x="-46" y="-152" width="92" height="36" rx="16"/>'
         '<path d="M -52 0 L 52 0 L 52 56 Q 52 98 0 122 Q -52 98 -52 56 Z"/>')


def gcoin(cx, cy, R):
    """The game's coin (icon_coin: a spade stamped in the middle) at any size: (defs, silhouette, art)."""
    k = R / 178
    T = 32 * k
    face = f'<circle cx="{f(cx)}" cy="{f(cy)}" r="{f(R)}"/>'
    d, a = B.cel(face, *GOLD, s=24 * k, l=14 * k)
    ridges = "".join(
        f'<path d="M {f(cx + R * math.cos(math.radians(t)))} {f(cy + R * math.sin(math.radians(t)))} l 0 {f(T)}" '
        f'stroke="#A86F10" stroke-width="{f(7 * k)}" stroke-linecap="round"/>' for t in range(20, 161, 12))
    stamp = (f'<g transform="translate({f(cx)} {f(cy + 6 * k)}) rotate(-30) scale({f(0.78 * k)})">'
             f'<g fill="#FFEAA8" transform="translate(-7 -7)">{SPADE}</g><g fill="#D98C16">{SPADE}</g></g>')
    art = (f'<circle cx="{f(cx)}" cy="{f(cy + T)}" r="{f(R)}" fill="#D8901A" stroke="{INK}" stroke-width="{f(max(6, 10 * k))}"/>'
           f'{ridges}{a}<circle cx="{f(cx)}" cy="{f(cy)}" r="{f(R - 30 * k)}" fill="none" stroke="#E6A124" stroke-width="{f(12 * k)}"/>'
           f'{stamp}' + B.hl(B.arc(cx, cy, R - 44 * k, 200, 238), max(5, 11 * k), 0.95))
    return d, face + f'<circle cx="{f(cx)}" cy="{f(cy + T)}" r="{f(R)}"/>', art


def coins_doc(coins):
    defs = sil = art = ""
    for cx, cy, R in coins:
        d, s, a = gcoin(cx, cy, R)
        defs, sil, art = defs + d, sil + s, art + a
    return B.svg(defs, sil, art)


def gem(cx, cy, r, colours):
    """A cut gem (the panels' decor gems): a crown and a pavilion, faceted."""
    pts = [(cx - r, cy - r * 0.25), (cx - r * 0.55, cy - r * 0.8), (cx + r * 0.55, cy - r * 0.8), (cx + r, cy - r * 0.25), (cx, cy + r)]
    base, dark, light = colours
    shape = f'<path d="{B.poly(pts)}"/>'
    d, a = B.cel(shape, base, dark, light, s=r * 0.2, l=r * 0.14)
    facets = (f'<path d="M {f(cx - r)} {f(cy - r * 0.25)} L {f(cx + r)} {f(cy - r * 0.25)} M {f(cx - r * 0.3)} {f(cy - r * 0.25)} '
              f'L {f(cx)} {f(cy + r)} L {f(cx + r * 0.3)} {f(cy - r * 0.25)}" fill="none" stroke="{INK}" stroke-width="5" stroke-linejoin="round"/>')
    return d, shape, a + facets + B.hl(f"M {f(cx - r * 0.5)} {f(cy - r * 0.55)} L {f(cx - r * 0.2)} {f(cy - r * 0.55)}", 6, 0.95)


RUBY = ("#FF4F6E", "#C8284A", "#FF9AAE")
SAPPHIRE = ("#3FB8FF", "#1F78D0", "#A6E2FF")
EMERALD = ("#57E07A", "#2C9E4C", "#B2F5C2")


def sack_doc():
    """A burlap sack of coins: tied neck, the mouth heaped with coins, a spade stamped on it, two coins spilt."""
    body = "M 150 214 C 92 262 70 360 106 418 C 132 462 380 462 406 418 C 442 360 420 262 362 214 Z"
    flare = "M 176 212 C 146 176 156 132 196 136 L 316 136 C 356 132 366 176 336 212 Z"
    rope = '<rect x="168" y="196" width="176" height="34" rx="16"/>'
    bd, ba = B.cel(f'<path d="{body}"/>', "#D2AA6E", "#A57D47", "#E8C996", s=24, l=14)
    fd, fa = B.cel(f'<path d="{flare}"/>', "#D2AA6E", "#A57D47", "#E8C996", s=14, l=8)
    rd, ra = B.cel(rope, "#8A5A2E", "#5E3A1A", "#B07A44", s=8, l=5)
    heap = [(214, 118, 50), (300, 112, 54), (256, 86, 52)]
    defs, sil, art_heap = bd + fd + rd, "", ""
    for c in heap:
        d, s, a = gcoin(*c)
        defs, sil, art_heap = defs + d, sil + s, art_heap + a
    spill = [(112, 430, 50), (402, 438, 54)]
    art_spill = ""
    for c in spill:
        d, s, a = gcoin(*c)
        defs, sil, art_spill = defs + d, sil + s, art_spill + a
    stamp = f'<g transform="translate(262 346) rotate(-14) scale(0.62)" fill="#9C7442">{SPADE}</g>'
    folds = ('<path d="M 160 300 Q 176 360 168 420 M 352 296 Q 336 356 346 420" fill="none" stroke="#A57D47" stroke-width="7" stroke-linecap="round"/>'
             '<path d="M 124 404 Q 256 440 388 404" fill="none" stroke="#A57D47" stroke-width="6" stroke-dasharray="14 12" stroke-linecap="round"/>')
    mouth = f'<ellipse cx="256" cy="140" rx="84" ry="20" fill="#5A3A1E" stroke="{INK}" stroke-width="8"/>'
    art = (fa + mouth + art_heap + ba + folds + stamp + ra
           + f'<path d="M 196 212 L 186 240 M 318 212 L 330 242" stroke="#8A5A2E" stroke-width="9" stroke-linecap="round"/>'
           + art_spill + B.hl("M 126 330 Q 128 286 150 258", 11, 0.85))
    sil = f'<path d="{body}"/><path d="{flare}"/>{rope}' + sil
    return B.svg(defs, sil, art)


def crate_doc():
    """A wooden crate heaped with coins, one coin spilt."""
    box = '<rect x="88" y="246" width="336" height="204" rx="14"/>'
    xd, xa = B.cel(box, "#D08A47", "#A9652C", "#EDB27A", s=22, l=12)
    posts = "".join(f'<rect x="{x}" y="246" width="40" height="204" fill="#B5703A" stroke="{INK}" stroke-width="8"/>' for x in (88, 384))
    planks = ('<path d="M 128 314 L 384 314 M 128 382 L 384 382" stroke="#8E5428" stroke-width="7"/>'
              '<path d="M 128 314 L 384 382" stroke="#8E5428" stroke-width="10"/>')
    nails = "".join(f'<circle cx="{x}" cy="{y}" r="6" fill="#7C4A22"/>' for x in (108, 404) for y in (270, 346, 424))
    heap = [(138, 236, 56), (374, 232, 58), (196, 196, 62), (318, 192, 62), (256, 220, 64), (226, 136, 56), (300, 132, 54)]
    defs, sil, art_heap = xd, "", ""
    for c in heap:
        d, s, a = gcoin(*c)
        defs, sil, art_heap = defs + d, sil + s, art_heap + a
    sd, ss, sa = gcoin(424, 438, 50)
    defs, sil = defs + sd, sil + ss
    art = (art_heap + xa + posts + planks + nails
           + f'<rect x="88" y="246" width="336" height="204" rx="14" fill="none" stroke="{INK}" stroke-width="{B.LINE}"/>'
           + sa + B.hl("M 140 262 L 360 262", 9, 0.7))
    return B.svg(defs, box + sil, art)


def chest_doc():
    """The treasure chest wide open, coins and gems heaped over its rim, light rising out of it, coins spilt."""
    lid = "M 96 250 L 74 118 Q 256 60 438 118 L 416 250 Z"
    inside = "M 112 248 L 96 140 Q 256 92 416 140 L 400 248 Z"
    body = '<rect x="70" y="250" width="372" height="196" rx="20"/>'
    ld, la = B.cel(f'<path d="{lid}"/>', "#D8823E", "#B05F26", "#F0A35C", s=18, l=10)
    kd, ka = B.cel(body, "#D8823E", "#B05F26", "#F0A35C", s=24, l=14)
    straps = "".join(
        f'<rect x="{x}" y="250" width="40" height="196" fill="#F6B12A" stroke="{INK}" stroke-width="8"/>'
        f'<rect x="{x + 26}" y="254" width="12" height="188" fill="#E39A1E"/>'
        for x in (118, 354))
    rim = f'<rect x="62" y="238" width="388" height="34" rx="10" fill="#F6B12A" stroke="{INK}" stroke-width="{B.LINE}"/>'
    lock = (f'<rect x="230" y="286" width="52" height="62" rx="10" fill="#FFD84A" stroke="{INK}" stroke-width="8"/>'
            f'<circle cx="256" cy="310" r="8" fill="{INK}"/><rect x="252" y="312" width="8" height="20" fill="{INK}"/>')
    heap = [(132, 230, 54), (380, 228, 56), (190, 196, 60), (322, 192, 60), (256, 214, 62), (224, 150, 54), (294, 146, 56), (258, 112, 50)]
    defs, sil, art_heap = ld + kd, "", ""
    for c in heap:
        d, s, a = gcoin(*c)
        defs, sil, art_heap = defs + d, sil + s, art_heap + a
    gems = ""
    for cx, cy, r, col in ((168, 176, 30, SAPPHIRE), (348, 172, 32, EMERALD), (258, 84, 36, RUBY)):
        d, s, a = gem(cx, cy, r, col)
        defs, sil, gems = defs + d, sil + s, gems + a
    spill = ""
    for c in ((92, 446, 46), (430, 440, 50)):
        d, s, a = gcoin(*c)
        defs, sil, spill = defs + d, sil + s, spill + a
    glow = ('<radialGradient id="chestGlow" cx="0.5" cy="0.62" r="0.5"><stop offset="0" stop-color="#FFF6C0" stop-opacity="0.95"/>'
            '<stop offset="1" stop-color="#FFF6C0" stop-opacity="0"/></radialGradient>')
    art = (la + f'<path d="{inside}" fill="#6E3416"/>'
           + f'<path d="M 112 248 L 96 140 Q 256 92 416 140 L 400 248 Z" fill="url(#chestGlow)" opacity="0.8"/>'
           + art_heap + gems + ka + straps + rim + lock + spill
           + B.hl("M 96 300 L 96 400", 10, 0.75))
    return B.svg(glow + defs, f'<path d="{lid}"/>{body}<rect x="62" y="238" width="388" height="34" rx="10"/>' + sil, art)


def whole_cake_doc():
    """A whole Rainbow Cake on a wooden board: its side in the six rainbow layers, cream on top dripping down,
    three cherries."""
    side = "M 104 214 L 104 388 A 152 40 0 0 0 408 388 L 408 214 Z"
    top = '<ellipse cx="256" cy="214" rx="152" ry="42"/>'
    board = '<ellipse cx="256" cy="400" rx="206" ry="52"/>'
    grad = ('<linearGradient id="wholeLayers" x1="0" y1="0" x2="0" y2="1">' + B.rainbow_stops() + "</linearGradient>")
    od, oa = B.cel(board, "#C98A4E", "#9A6232", "#E3AD72", s=12, l=8)
    sd, sa = B.cel(f'<path d="{side}"/>', "url(#wholeLayers)", *B.RAINBOW_SHADE, s=26, l=12)
    td, ta = B.cel(top, "#FFF4E2", "#EBD7BE", "#FFFFFF", s=10, l=6)
    drips = ("M 104 214 A 152 42 0 0 0 408 214 L 408 250 Q 396 266 384 250 Q 372 236 360 258 Q 346 290 332 262 "
             "Q 320 244 300 262 Q 286 274 268 264 Q 254 300 238 268 Q 224 252 204 266 Q 188 276 172 258 Q 158 286 142 256 "
             "Q 128 240 116 258 Q 108 266 104 256 Z")
    dd, da = B.cel(f'<path d="{drips}"/>', "#FFF4E2", "#EBD7BE", "#FFFFFF", s=8, l=6)
    cherries = [(190, 196, 30), (256, 182, 32), (322, 196, 30)]
    cdefs = cart = csil = ""
    for x, y, r in cherries:
        d, a = B.cel(f'<circle cx="{x}" cy="{y}" r="{r}"/>', "#E8343C", "#B0202A", "#FF7A7E", s=10, l=7)
        cdefs += d
        cart += (f'<path d="M {x + 4} {y - r + 4} Q {x + 10} {y - r - 34} {x + 38} {y - r - 50}" fill="none" stroke="#4C7A2C" stroke-width="8" stroke-linecap="round"/>'
                 + a + f'<ellipse cx="{x - r * 0.4}" cy="{y - r * 0.4}" rx="8" ry="5" transform="rotate(-30 {x - r * 0.4} {y - r * 0.4})" fill="#FFFFFF" opacity="0.95"/>')
        csil += f'<circle cx="{x}" cy="{y}" r="{r}"/><path d="M {x + 4} {y - r + 4} Q {x + 10} {y - r - 34} {x + 38} {y - r - 50}" stroke="black" stroke-width="26" fill="none" stroke-linecap="round"/>'
    sprinkles = "".join(f'<rect x="{x}" y="{y}" width="16" height="6" rx="3" fill="{c}" transform="rotate({r} {x} {y})"/>'
                        for x, y, r, c in ((150, 216, 20, "#3F8CF0"), (214, 232, -30, "#F04848"), (300, 230, 40, "#5FD04A"),
                                           (358, 214, -15, "#FFD83A"), (228, 206, 60, "#A35BE8"), (286, 204, -50, "#FF9A2E")))
    art = (oa + sa + f'<path d="{side}" fill="none" stroke="{INK}" stroke-width="{B.LINE}" stroke-linejoin="round"/>'
           + ta + da + sprinkles + cart + B.hl("M 128 290 L 128 360", 10, 0.8))
    return B.svg(grad + od + sd + td + dd + cdefs, board + f'<path d="{side}"/>' + top + csil, art)


def stopwatch_doc():
    """A stopwatch: a quarter of the dial marked (a short boost, not an hour of it)."""
    cx, cy, R = 256, 284, 170
    rim = f'<circle cx="{cx}" cy="{cy}" r="{R}"/>'
    rd, ra = B.cel(rim, "#B8C5D8", "#8796AE", "#E7EEF6", s=22, l=12)
    crown = '<rect x="224" y="62" width="64" height="40" rx="10"/><rect x="242" y="96" width="28" height="30"/>'
    kd, ka = B.cel(crown, "#B8C5D8", "#8796AE", "#E7EEF6", s=8, l=5)
    wedge = f"M {cx} {cy} L {cx} {cy - 132} A 132 132 0 0 1 {cx + 132} {cy} Z"
    ticks = "".join(
        f'<path d="M {f(cx + 132 * math.cos(math.radians(a)))} {f(cy + 132 * math.sin(math.radians(a)))} '
        f'L {f(cx + 112 * math.cos(math.radians(a)))} {f(cy + 112 * math.sin(math.radians(a)))}" stroke="{INK}" stroke-width="10" stroke-linecap="round"/>'
        for a in range(0, 360, 30))
    art = (ka + ra + f'<circle cx="{cx}" cy="{cy}" r="138" fill="#FFFDF4" stroke="{INK}" stroke-width="{B.LINE}"/>'
           + f'<path d="{wedge}" fill="#7EE06A"/>' + ticks
           + f'<path d="M {cx} {cy} L {cx + 96} {cy}" stroke="{INK}" stroke-width="16" stroke-linecap="round"/>'
           + f'<path d="M {cx} {cy} L {cx} {cy - 110}" stroke="{INK}" stroke-width="11" stroke-linecap="round"/>'
           + f'<circle cx="{cx}" cy="{cy}" r="15" fill="#E8343C" stroke="{INK}" stroke-width="6"/>'
           + B.hl(B.arc(cx, cy, R - 20, 196, 244), 12, 0.95))
    return B.svg(rd + kd, rim + crown, art)


def bolt_doc():
    bolt = B.poly([(300, 40), (150, 290), (246, 290), (190, 472), (382, 206), (284, 206), (356, 40)])
    d, a = B.cel(f'<path d="{bolt}"/>', "#FFD23F", "#F0A81E", "#FFF09A", s=18, l=10)
    return B.svg(d, f'<path d="{bolt}"/>', a + B.hl("M 300 70 L 236 196", 12, 0.95))


def clods(points):
    """Dirt clods flying from a hit."""
    out = ""
    for x, y, r in points:
        out += f'<path d="{B.clod(x, y, r, 1)}" fill="#A8693A" stroke="{INK}" stroke-width="7" stroke-linejoin="round"/>' if hasattr(B, "clod") else \
            f'<circle cx="{x}" cy="{y}" r="{r}" fill="#A8693A" stroke="{INK}" stroke-width="7"/>'
    return out


def glow(cx, cy, r, opacity=0.75):
    return (f'<radialGradient id="glow{int(cx)}{int(cy)}" gradientUnits="userSpaceOnUse" cx="{cx}" cy="{cy}" r="{r}">'
            f'<stop offset="0" stop-color="#FFFFFF" stop-opacity="{opacity}"/><stop offset="1" stop-color="#FFFFFF" stop-opacity="0"/>'
            f'</radialGradient>', f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="url(#glow{int(cx)}{int(cy)})"/>')


# ------------------------------------------------------------------ the 15 icons
def icon(tier, subject, extras_back="", extras_front="", tags=(), defs_extra="", sparkles=()):
    bd, back = frame_back(tier)
    gd, ground = frame_ground()
    tdefs = tart = ""
    for t in tags:
        tdefs += t[0]
        tart += t[1]
    style = ("<style>"
             f"@font-face {{ font-family: DfaDisplay; src: url('file:///{DISPLAY.replace(os.sep, '/')}'); }}"
             f"@font-face {{ font-family: DfaBody; src: url('file:///{BODY.replace(os.sep, '/')}'); }}"
             "</style>")
    spark = "".join(sparkle(*s) for s in sparkles)
    return ('<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">'
            f"{style}<defs>{bd}{gd}{tdefs}{defs_extra}</defs>"
            f"{back}{extras_back}{ground}{subject}{extras_front}{spark}{tart}{frame_ring()}</svg>")


SPARKS = {  # more sparkles up the ladder
    1: ((92, 150, 20, 0), (420, 118, 16, 10)),
    2: ((92, 150, 22, 0), (420, 118, 18, 10), (402, 300, 14, 0)),
    3: ((90, 150, 24, 0), (420, 112, 20, 10), (404, 300, 16, 0), (148, 74, 14, 20)),
    4: ((88, 148, 26, 0), (424, 110, 22, 10), (406, 298, 18, 0), (146, 72, 16, 20), (330, 56, 13, 0)),
}


def training(step, tier, n):
    hammer = B.icon_hammer()
    back = front = defs = ""
    if n >= 3:  # x8, x16: lightning behind the hammer
        back += embed(bolt_doc(), 380, 190, 230, 14)
    if n >= 4:  # x16: the hammer glows
        gdefs, gart = glow(240, 210, 200, 0.85)
        defs += gdefs
        back = gart + back
    if n >= 2:  # the hit: dirt flying off the mound
        front += clods(((104, 330, 18), (140, 290, 13), (390, 318, 15)) + (((80, 258, 11), (424, 270, 11)) if n >= 3 else ()))
    subject = embed(hammer, 226, 208, 296 + 20 * n, 6)
    size = 90 + 8 * n
    t = tag(f"x{step}", 376, 416, size)
    return icon(tier, subject, back, front, (t,), defs, SPARKS[n])


def cake(count, tier, n):
    defs = back = ""
    if count == 1:
        subject = embed(B.snack_RainbowCake(), 252, 250, 352, -4)
    elif count == 3:
        subject = (embed(B.snack_RainbowCake(), 162, 196, 236, -14) + embed(B.snack_RainbowCake(), 334, 176, 236, 10)
                   + embed(B.snack_RainbowCake(), 236, 282, 292, -3))
    else:
        gdefs, gart = glow(256, 230, 210, 0.8)
        defs, back = gdefs, gart
        subject = embed(whole_cake_doc(), 244, 228, 356, 0)
    tags = () if count == 1 else (tag(str(count), 384, 418, 92 + 6 * n),)
    return icon(tier, subject, back, "", tags, defs, SPARKS[n])


def coins(text, tier, n):
    defs = back = ""
    if n == 1:
        subject = embed(coins_doc([(178, 266, 108), (338, 254, 104), (258, 318, 128)]), 256, 214, 356)
    elif n == 2:
        subject = embed(sack_doc(), 256, 206, 350)
    elif n == 3:
        subject = embed(crate_doc(), 256, 204, 370)
    else:
        gdefs, gart = glow(256, 190, 220, 0.9)
        defs, back = gdefs, gart
        subject = embed(chest_doc(), 256, 200, 392)
    s = sign(text, 256, 396, 70)
    return icon(tier, subject, back, "", (s,), defs, SPARKS[n])


def lucky_hour():
    subject = embed(stopwatch_doc(), 366, 146, 160, 12) + embed(B.icon_clover(), 206, 220, 320, -8)
    return icon("green", subject, "", "", (tag("x2", 378, 418, 104),), "", SPARKS[2])


def double_coins():
    subject = embed(coins_doc([(330, 196, 138), (204, 292, 158)]), 236, 214, 350, 0)
    return icon("orange", subject, "", "", (tag("x2", 378, 418, 112),), "", SPARKS[3])


def fast_dig():
    front = clods(((96, 336, 20), (136, 300, 14), (70, 288, 11)))
    subject = embed(B.icon_fastdig(), 262, 222, 400, 0)
    return icon("blue", subject, "", front, (), "", SPARKS[3])


def vip():
    gdefs, gart = glow(256, 220, 210, 0.7)
    subject = embed(B.icon_vip(), 256, 236, 400, 0)
    return icon("purple", subject, gart, "", (), gdefs, SPARKS[3])


ICONS = {  # key -> (folder, builder)
    "DoubleCoins": ("passes", double_coins),
    "FastDig": ("passes", fast_dig),
    "Vip": ("passes", vip),
    "Training2": ("products", lambda: training(2, "green", 1)),
    "Training4": ("products", lambda: training(4, "blue", 2)),
    "Training8": ("products", lambda: training(8, "purple", 3)),
    "Training16": ("products", lambda: training(16, "gold", 4)),
    "RainbowCake": ("products", lambda: cake(1, "blue", 2)),
    "RainbowCake3": ("products", lambda: cake(3, "purple", 3)),
    "RainbowCake10": ("products", lambda: cake(10, "gold", 4)),
    "LuckyHour": ("products", lucky_hour),
    "Coins1h": ("products", lambda: coins("1 HOUR", "green", 1)),
    "Coins5h": ("products", lambda: coins("5 HOURS", "blue", 2)),
    "Coins15h": ("products", lambda: coins("15 HOURS", "purple", 3)),
    "Coins48h": ("products", lambda: coins("2 DAYS", "gold", 4)),
}


def render(svg_text, out_png, profile, work):
    src = os.path.join(work, os.path.basename(out_png).replace(".png", ".svg"))
    with open(src, "w", encoding="utf-8", newline="\n") as fh:
        fh.write(svg_text)
    shot = os.path.join(work, "shot.png")
    if os.path.exists(shot):
        os.remove(shot)
    cmd = [B.EDGE, "--headless=new", "--disable-gpu", "--hide-scrollbars", "--no-first-run", "--no-default-browser-check",
           f"--user-data-dir={profile}", "--allow-file-access-from-files", "--force-device-scale-factor=2",
           "--window-size=512,512", "--virtual-time-budget=3000", f"--screenshot={shot}", "file:///" + src.replace("\\", "/")]
    subprocess.run(cmd, timeout=120, capture_output=True)
    if not os.path.exists(shot):
        raise RuntimeError(f"{out_png}: Edge wrote no screenshot")
    Image.open(shot).convert("RGB").resize((512, 512), Image.LANCZOS).save(out_png)


def contact_sheet(keys):
    """All 15 at full size (512) and at the store's 150 px, square and in the store's circle."""
    cols = 5
    cell_w, cell_h = 512 + 24, 512 + 24 + 170
    rows = math.ceil(len(keys) / cols)
    img = Image.new("RGB", (cols * cell_w + 24, rows * cell_h + 24), (34, 22, 30))
    d = ImageDraw.Draw(img)
    name_font = ImageFont.truetype(BODY, 26)
    for i, key in enumerate(keys):
        folder = ICONS[key][0]
        src = Image.open(os.path.join(UI, folder, key + ".png")).convert("RGB")
        x0, y0 = 24 + (i % cols) * cell_w, 24 + (i // cols) * cell_h
        img.paste(src, (x0, y0))
        small = src.resize((150, 150), Image.LANCZOS)
        img.paste(small, (x0, y0 + 524))
        mask = Image.new("L", (150, 150), 0)
        ImageDraw.Draw(mask).ellipse((0, 0, 149, 149), fill=255)
        img.paste(small, (x0 + 166, y0 + 524), mask)
        tiny = src.resize((75, 75), Image.LANCZOS)
        img.paste(tiny, (x0 + 332, y0 + 524 + 75))
        d.text((x0 + 332, y0 + 530), key, font=name_font, fill=(255, 236, 200))
    out = os.path.join(HERE, "_store_icons_sheet.png")
    img.save(out)
    return out


def main(argv):
    keys = argv or list(ICONS)
    os.makedirs(PRODUCTS, exist_ok=True)
    profile = tempfile.mkdtemp(prefix="dfa_store_icons_edge_")
    work = tempfile.mkdtemp(prefix="dfa_store_icons_svg_")
    try:
        for key in keys:
            folder, build = ICONS[key]
            out = os.path.join(UI, folder, key + ".png")
            render(build(), out, profile, work)
            print(out)
    finally:
        shutil.rmtree(profile, ignore_errors=True)
        shutil.rmtree(work, ignore_errors=True)
    print("sheet:", contact_sheet([k for k in ICONS if os.path.exists(os.path.join(UI, ICONS[k][0], k + ".png"))]))


if __name__ == "__main__":
    main(sys.argv[1:])
