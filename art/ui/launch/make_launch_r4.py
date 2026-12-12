"""Dig for Animals launch art, round 4: drawn as code (SVG + HTML), no 3D renders.

Max (2026-12-12): "create similar thumbnails like the big games, don't use the 3d modelling" and make them with Claude
Design. So every picture here is vector art written by this script: blocky stud creatures and the avatar are pixel
grids drawn as extruded bricks (front face, top and right side, a bevel and a stud on each brick), the rest is SVG
(sky, sun rays, biome block steps, the dig hole, the throw arc, dirt cubes, sparkles). Words are HTML text in Luckiest
Guy (the game's display font, from Google Fonts) so they stay editable in Claude Design.

The genre study behind the layouts: art/ui/launch/AI_PROMPTS_R4.md.

    py art/ui/launch/make_launch_r4.py            -> out/r4/<name>.html (+ .png rendered with Edge headless)

Numbers come from GameConfig.Economy and roster_odds.csv (see INCOME below); biome 10's row is a draft.
"""
from __future__ import annotations

import math
import os
import random
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "out", "r4")
EDGE = r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
INK = "#22161e"
FONT_LINK = '<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Luckiest+Guy&amp;display=swap">'

# GameConfig.Economy on 2026-12-12 (layerIncome x rarityIncome, a plain animal) and roster_odds.csv
INCOME = {"Bunny": "+3/S", "Phoenix": "+5M/S", "StarWhale": "+322M/S", "AbyssElder": "+19.8B/S"}
ODDS = {"Phoenix": "1 IN 65K", "StarWhale": "1 IN 600K", "AbyssElder": "1 IN 4M"}


# ---------------------------------------------------------------- colour helpers

def hx(c) -> str:
    return "#%02x%02x%02x" % tuple(max(0, min(255, round(v))) for v in c)


def mix(a, b, t):
    return tuple(a[i] + (b[i] - a[i]) * t for i in range(3))


def light(c, t):
    return mix(c, (255, 255, 255), t)


def dark(c, t):
    return mix(c, (0, 0, 0), t)


# ---------------------------------------------------------------- pixel sprites

class Sprite:
    """A grid of coloured cells, painted with simple shapes. (0, 0) is the top-left cell."""

    def __init__(self, w: int, h: int):
        self.w, self.h = w, h
        self.c: dict[tuple[int, int], tuple] = {}

    def set(self, x, y, col):
        if 0 <= x < self.w and 0 <= y < self.h:
            if col is None:
                self.c.pop((x, y), None)
            else:
                self.c[(x, y)] = col

    def ellipse(self, cx, cy, rx, ry, col):
        for y in range(self.h):
            for x in range(self.w):
                if ((x + 0.5 - cx) / rx) ** 2 + ((y + 0.5 - cy) / ry) ** 2 <= 1:
                    self.set(x, y, col(x, y) if callable(col) else col)

    def rect(self, x0, y0, x1, y1, col):
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                self.set(x, y, col(x, y) if callable(col) else col)

    def poly(self, pts, col):
        for y in range(self.h):
            for x in range(self.w):
                if _inside(x + 0.5, y + 0.5, pts):
                    self.set(x, y, col(x, y) if callable(col) else col)

    def mirror_x(self, cx2: int):
        """Copy every cell left of the centre line onto the right (cx2 = twice the centre)."""
        for (x, y), col in list(self.c.items()):
            if 2 * x + 1 < cx2:
                self.set(cx2 - 1 - x, y, col)

    def recolour(self, f):
        for k, col in list(self.c.items()):
            self.c[k] = f(k[0], k[1], col)


def _inside(x, y, pts):
    n, j, ins = len(pts), len(pts) - 1, False
    for i in range(n):
        xi, yi = pts[i]
        xj, yj = pts[j]
        if (yi > y) != (yj > y) and x < (xj - xi) * (y - yi) / (yj - yi + 1e-9) + xi:
            ins = not ins
        j = i
    return ins


def bricks(sp: Sprite, x0: float, y0: float, cell: float, depth: float = 1.0, studs: bool = True, light_dir=True, bevel: bool = True,
           uid: str = "s", rim=None, glow=None, outline: float = 0.0) -> str:
    """The sprite as extruded bricks: right and top side faces, then front faces with bevel and studs, a soft light
    over the front, an ink outline round the whole (outline = px) and an optional coloured glow behind."""
    dx, dy = cell * depth * 0.62, cell * depth * 0.5
    side_r: dict[str, list[str]] = {}
    side_t: dict[str, list[str]] = {}
    front: dict[str, list[str]] = {}
    hi, sh, st_hi, st_sh = [], [], [], []
    union = []
    for (x, y), col in sorted(sp.c.items(), key=lambda kv: (kv[0][1], -kv[0][0])):
        px, py = x0 + x * cell, y0 + y * cell
        if (x + 1, y) not in sp.c:
            side_r.setdefault(hx(dark(col, 0.38)), []).append(
                f"M{px + cell:.1f} {py:.1f}l{dx:.1f} {-dy:.1f}v{cell:.1f}l{-dx:.1f} {dy:.1f}z")
        if (x, y - 1) not in sp.c:
            side_t.setdefault(hx(light(col, 0.22)), []).append(
                f"M{px:.1f} {py:.1f}l{dx:.1f} {-dy:.1f}h{cell:.1f}l{-dx:.1f} {dy:.1f}z")
        front.setdefault(hx(col), []).append(f"M{px:.1f} {py:.1f}h{cell:.1f}v{cell:.1f}h{-cell:.1f}z")
        union.append(f"M{px - 0.5:.1f} {py - 0.5:.1f}h{cell + 1:.1f}v{cell + 1:.1f}h{-cell - 1:.1f}z")
        b = max(1.2, cell * 0.09)
        hi.append(f"M{px:.1f} {py + cell:.1f}V{py:.1f}H{px + cell:.1f}")
        sh.append(f"M{px + cell:.1f} {py:.1f}V{py + cell:.1f}H{px:.1f}")
        if studs and cell >= 9:
            r = cell * 0.27
            cx, cy = px + cell / 2, py + cell / 2
            st_sh.append(f"M{cx - r:.1f} {cy:.1f}a{r:.1f} {r:.1f} 0 0 0 {2 * r:.1f} 0")
            st_hi.append(f"M{cx - r:.1f} {cy:.1f}a{r:.1f} {r:.1f} 0 0 1 {2 * r:.1f} 0")
    bw = max(1.2, cell * 0.09)
    out = [f'<g id="{uid}">']
    defs = []
    if glow:
        defs.append(f'<filter id="{uid}g" x="-40%" y="-40%" width="180%" height="180%"><feMorphology in="SourceAlpha" '
                    f'operator="dilate" radius="{cell * 0.9:.1f}"/><feGaussianBlur stdDeviation="{cell * 2.2:.1f}" result="b"/>'
                    f'<feFlood flood-color="{glow[0]}" flood-opacity="{glow[1]}"/><feComposite operator="in" in2="b"/>'
                    f'</filter>')
    if outline:
        defs.append(f'<filter id="{uid}o" x="-10%" y="-10%" width="120%" height="120%"><feMorphology in="SourceAlpha" '
                    f'operator="dilate" radius="{outline:.1f}" result="d"/><feFlood flood-color="{INK}"/>'
                    f'<feComposite operator="in" in2="d" result="o"/><feMerge><feMergeNode in="o"/>'
                    f'<feMergeNode in="SourceGraphic"/></feMerge></filter>')
    defs.append(f'<clipPath id="{uid}c"><path d="{"".join(union)}"/></clipPath>')
    defs.append(f'<radialGradient id="{uid}l" cx="0.3" cy="0.22" r="0.95"><stop offset="0" stop-color="#fff" '
                f'stop-opacity="0.38"/><stop offset="0.45" stop-color="#fff" stop-opacity="0"/><stop offset="0.8" '
                f'stop-color="#000" stop-opacity="0"/><stop offset="1" stop-color="#000" stop-opacity="0.32"/></radialGradient>')
    body = []
    for colour, d in side_r.items():
        body.append(f'<path fill="{colour}" d="{"".join(d)}"/>')
    for colour, d in side_t.items():
        body.append(f'<path fill="{colour}" d="{"".join(d)}"/>')
    for colour, d in front.items():
        body.append(f'<path fill="{colour}" d="{"".join(d)}"/>')
    if bevel:
        body.append(f'<path fill="none" stroke="#fff" stroke-opacity="0.28" stroke-width="{bw:.1f}" d="{"".join(hi)}"/>')
        body.append(f'<path fill="none" stroke="#000" stroke-opacity="0.22" stroke-width="{bw:.1f}" d="{"".join(sh)}"/>')
    if st_sh:
        body.append(f'<path fill="none" stroke="#000" stroke-opacity="0.25" stroke-width="{bw:.1f}" d="{"".join(st_sh)}"/>')
        body.append(f'<path fill="none" stroke="#fff" stroke-opacity="0.35" stroke-width="{bw:.1f}" d="{"".join(st_hi)}"/>')
    xs = [k[0] for k in sp.c]
    ys = [k[1] for k in sp.c]
    bx0, by0 = x0 + min(xs) * cell, y0 + min(ys) * cell
    bw_, bh_ = (max(xs) - min(xs) + 1) * cell, (max(ys) - min(ys) + 1) * cell
    if light_dir:
        body.append(f'<rect clip-path="url(#{uid}c)" x="{bx0:.0f}" y="{by0:.0f}" width="{bw_:.0f}" height="{bh_:.0f}" '
                    f'fill="url(#{uid}l)"/>')
    inner = "".join(body)
    if glow:
        out.append(f'<g filter="url(#{uid}g)">{inner}</g>')
    out.append(f'<g filter="url(#{uid}o)">{inner}</g>' if outline else inner)
    out.append("</g>")
    return "<defs>" + "".join(defs) + "</defs>" + "".join(out)


def eyes(x0, y0, cell, pts, r, iris="#1b1220", white="#ffffff") -> str:
    """Big glossy cartoon eyes over a sprite, at cell coordinates pts, radius r cells."""
    out = []
    for ex, ey in pts:
        cx, cy, rr = x0 + ex * cell, y0 + ey * cell, r * cell
        out.append(f'<ellipse cx="{cx:.1f}" cy="{cy:.1f}" rx="{rr:.1f}" ry="{rr * 1.15:.1f}" fill="{white}" stroke="{INK}" stroke-width="{max(3, cell * 0.35):.1f}"/>'
                   f'<ellipse cx="{cx + rr * 0.12:.1f}" cy="{cy + rr * 0.15:.1f}" rx="{rr * 0.62:.1f}" ry="{rr * 0.75:.1f}" fill="{iris}"/>'
                   f'<circle cx="{cx + rr * 0.35:.1f}" cy="{cy - rr * 0.25:.1f}" r="{rr * 0.28:.1f}" fill="#fff"/>'
                   f'<circle cx="{cx - rr * 0.15:.1f}" cy="{cy + rr * 0.45:.1f}" r="{rr * 0.12:.1f}" fill="#fff"/>')
    return "".join(out)


def sprite_size(sp: Sprite, cell: float):
    xs = [k[0] for k in sp.c]
    ys = [k[1] for k in sp.c]
    return (max(xs) + 1) * cell, (max(ys) + 1) * cell


# ---------------------------------------------------------------- the creatures (drawn, not rendered)

RED, DRED, ORANGE, YELLOW, PALE, GOLD = (226, 46, 38), (150, 22, 30), (255, 132, 28), (255, 206, 48), (255, 244, 190), (255, 184, 30)


def phoenix() -> Sprite:
    """The Phoenix (Ember Core, Secret): wings spread, fire from red at the body to pale yellow at the tips."""
    W, H = 64, 50
    s = Sprite(W, H)
    cx, cy = 32, 26

    def fire(x, y):
        d = math.hypot((x + 0.5 - cx) / 30, (y + 0.5 - cy) / 26)
        return RED if d < 0.34 else ORANGE if d < 0.6 else YELLOW if d < 0.82 else PALE

    # left wing (mirrored), feathered edge
    s.poly([(29, 22), (20, 12), (11, 5), (2, 1), (1, 6), (6, 9), (0, 12), (5, 15), (1, 19), (8, 21), (4, 26), (12, 27),
            (9, 32), (18, 31), (24, 33), (30, 30)], fire)
    s.mirror_x(64)
    # tail feathers
    for tip in ((22, 49), (32, 50), (42, 49)):
        s.poly([(28, 34), (36, 34), (tip[0] + 2, tip[1]), (tip[0] - 2, tip[1])], lambda x, y: ORANGE if y < 41 else YELLOW if y < 47 else PALE)
    # body and belly
    s.ellipse(32, 28, 7.5, 10, RED)
    s.ellipse(32, 31, 4.2, 6.5, lambda x, y: ORANGE if y < 32 else YELLOW)
    # head, crest
    s.ellipse(32, 16, 6, 5.5, RED)
    for pts in ([(28, 12), (24, 2), (30, 10)], [(31, 11), (32, 0), (34, 11)], [(35, 12), (40, 2), (36, 10)]):
        s.poly(pts, lambda x, y: YELLOW if y < 6 else ORANGE)
    # eyes (big, friendly), beak
    s.rect(31, 18, 32, 19, GOLD)
    s.set(31, 20, GOLD)
    s.set(32, 20, dark(GOLD, 0.2))
    # cheeks
    s.set(27, 18, (255, 150, 150))
    s.set(36, 18, (255, 150, 150))
    # legs
    s.rect(29, 37, 30, 39, GOLD)
    s.rect(33, 37, 34, 39, GOLD)
    return s


TEAL, DTEAL, CYAN, BONE, STONE = (58, 150, 140), (34, 98, 96), (120, 244, 255), (236, 230, 205), (200, 186, 150)


def abyss_elder() -> Sprite:
    """The Abyss Elder (Void Isles, Celestial): a stud kaiju, lighter teal than the 3D model so it reads small,
    glowing cyan studs, a bone-white tentacle beard, stone shoulder plates, big yellow eyes."""
    W, H = 52, 54
    s = Sprite(W, H)
    s.rect(15, 20, 36, 44, TEAL)                      # body
    s.rect(17, 6, 34, 21, TEAL)                       # head
    s.rect(17, 6, 34, 8, DTEAL)                       # brow
    for fx, fy, h in ((19, 1, 5), (24, 0, 6), (29, 1, 5)):
        s.rect(fx, fy, fx + 2, fy + h, DTEAL)         # head fins
    s.rect(9, 17, 17, 23, STONE)                      # shoulder plates
    s.rect(34, 17, 42, 23, STONE)
    for kx in (11, 14, 36, 39):
        s.set(kx, 16, light(STONE, 0.2))
    s.rect(9, 23, 14, 37, TEAL)                       # arms
    s.rect(37, 23, 42, 37, TEAL)
    for x in range(9, 15, 2):
        s.rect(x, 38, x, 40, BONE)                    # claws
    for x in range(37, 43, 2):
        s.rect(x, 38, x, 40, BONE)
    s.rect(17, 45, 23, 50, TEAL)                      # legs
    s.rect(28, 45, 34, 50, TEAL)
    for x in (17, 19, 21, 23, 28, 30, 32, 34):
        s.set(x, 51, BONE)
    # eyes: big, round-ish, yellow with a dark pupil and a white glint
    # tentacle beard
    for i, tx in enumerate(range(19, 33, 3)):
        ln = 9 + (i % 2) * 3
        s.rect(tx, 17, tx + 1, 17 + ln, BONE)
        s.set(tx + (1 if i % 2 else 0), 17 + ln + 1, light(BONE, 0.1))
    # glowing studs
    rnd = random.Random(4)
    for _ in range(26):
        x, y = rnd.randint(15, 36), rnd.randint(21, 44)
        if (x, y) in s.c and s.c[(x, y)] == TEAL and not (18 <= x <= 33 and y < 30):
            s.set(x, y, CYAN)
    for x, y in ((10, 26), (11, 31), (40, 27), (39, 33), (20, 4), (31, 4)):
        s.set(x, y, CYAN)
    return s


NAVY, LAV, PINK = (44, 62, 140), (196, 184, 245), (246, 140, 196)


def star_whale() -> Sprite:
    """The Star Whale (Star Side, Divine): navy body, lavender belly, pink back stripe, white star marks, a gold
    starfish on its head, a big cute eye and a pink cheek."""
    W, H = 70, 40
    s = Sprite(W, H)
    s.ellipse(38, 23, 28, 13.5, NAVY)
    s.poly([(13, 22), (3, 9), (1, 13), (7, 21), (0, 29), (4, 32), (14, 26)], NAVY)        # tail
    s.ellipse(40, 31, 23, 6.5, lambda x, y: LAV if (x, y) in s.c else None)
    for (x, y), col in list(s.c.items()):
        if col is None:
            s.c.pop((x, y))
    for x in range(16, 60):                                                              # back stripe
        top = min((yy for (xx, yy) in s.c if xx == x), default=None)
        if top is not None:
            s.set(x, top + 2, PINK)
            s.set(x, top + 3, PINK)
    for sx, sy in ((26, 17), (36, 22), (46, 15), (20, 24)):                             # star marks
        for ddx, ddy in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)):
            s.set(sx + ddx, sy + ddy, (255, 255, 255))
    s.rect(58, 26, 59, 26, (255, 160, 190))                                              # cheek
    s.rect(60, 28, 62, 28, (30, 30, 60))                                                 # smile
    s.set(63, 27, (30, 30, 60))
    s.poly([(36, 33), (30, 40), (42, 35)], dark(NAVY, 0.15))                            # fin
    star = []
    for k in range(10):
        a = -math.pi / 2 + k * math.pi / 5
        r = 6.5 if k % 2 == 0 else 2.8
        star.append((47 + r * math.cos(a), 6.5 + r * math.sin(a)))
    s.poly(star, GOLD)                                                                   # starfish
    s.set(47, 6, light(GOLD, 0.4))
    return s


def bunny() -> Sprite:
    W, H = 22, 30
    s = Sprite(W, H)
    white, pinkish = (250, 246, 240), (255, 170, 196)
    s.rect(6, 0, 8, 10, white)
    s.rect(13, 0, 15, 10, white)
    s.rect(7, 2, 7, 9, pinkish)
    s.rect(14, 2, 14, 9, pinkish)
    s.ellipse(11, 15, 7.5, 6.5, white)
    s.ellipse(11, 24, 7, 6, white)
    for ex in (7, 14):
        s.rect(ex, 13, ex, 15, (30, 24, 30))
    s.rect(10, 17, 11, 17, pinkish)
    s.set(5, 17, (255, 190, 200))
    s.set(16, 17, (255, 190, 200))
    return s


def avatar(pose: str = "throw") -> Sprite:
    """A blocky player avatar in the genre's look (brown swoop hair, black suit, white shirt, blue tie)."""
    W, H = 16, 30
    s = Sprite(W, H)
    skin, hair, suit, shirt, tie, pants, shoe = (255, 206, 160), (122, 70, 34), (34, 34, 42), (245, 245, 250), (40, 96, 226), (46, 46, 58), (24, 24, 30)
    s.rect(4, 20, 6, 28, pants)
    s.rect(7, 20, 9, 28, pants)
    s.rect(4, 28, 6, 29, shoe)
    s.rect(7, 28, 9, 29, shoe)
    s.rect(3, 12, 10, 19, suit)
    s.rect(6, 12, 7, 15, shirt)
    s.rect(6, 13, 7, 17, tie)
    s.rect(4, 4, 9, 11, skin)                         # head
    s.rect(3, 2, 10, 4, hair)
    s.rect(3, 4, 4, 7, hair)
    s.rect(9, 4, 10, 5, hair)
    s.set(5, 5, hair)
    if pose == "throw":
        s.rect(1, 12, 2, 18, suit)                    # left arm down-forward
        s.rect(1, 19, 2, 20, skin)
        s.rect(11, 4, 12, 12, suit)                   # right arm raised
        s.rect(11, 2, 12, 3, skin)
    elif pose == "dig":
        s.rect(11, 12, 12, 18, suit)
        s.rect(11, 19, 12, 20, skin)
        s.rect(1, 12, 2, 18, suit)
        s.rect(1, 19, 2, 20, skin)
    else:                                             # cheer: both arms up
        s.rect(1, 4, 2, 12, suit)
        s.rect(1, 2, 2, 3, skin)
        s.rect(11, 4, 12, 12, suit)
        s.rect(11, 2, 12, 3, skin)
    return s


def face(x0, y0, cell, mood="grin") -> str:
    """A cartoon face on the avatar's head front (head cells x 4..9, y 4..11)."""
    hx0, hy0 = x0 + 4 * cell, y0 + 4 * cell
    w = 6 * cell
    ex1, ex2, ey = hx0 + w * 0.3, hx0 + w * 0.7, hy0 + cell * 2.6
    r = cell * 0.62
    eyes = "".join(f'<ellipse cx="{ex:.1f}" cy="{ey:.1f}" rx="{r:.1f}" ry="{r * 1.25:.1f}" fill="#1b1220"/>'
                   f'<circle cx="{ex + r * 0.3:.1f}" cy="{ey - r * 0.45:.1f}" r="{r * 0.36:.1f}" fill="#fff"/>' for ex in (ex1, ex2))
    brows = "".join(f'<path d="M{ex - r * 1.2:.1f} {ey - r * 2.2:.1f}q{r * 1.2:.1f} {-r * 0.9:.1f} {r * 2.4:.1f} 0" '
                    f'stroke="#5a3418" stroke-width="{cell * 0.35:.1f}" fill="none" stroke-linecap="round"/>' for ex in (ex1, ex2))
    mx, my = hx0 + w * 0.5, hy0 + cell * 4.5
    if mood == "shock":
        mouth = (f'<ellipse cx="{mx:.1f}" cy="{my + cell * 0.6:.1f}" rx="{cell * 1.0:.1f}" ry="{cell * 1.3:.1f}" fill="#5a1020" '
                 f'stroke="#1b1220" stroke-width="{cell * 0.25:.1f}"/>')
    else:
        mouth = (f'<path d="M{mx - cell * 1.9:.1f} {my:.1f}q{cell * 1.9:.1f} {cell * 3.2:.1f} {cell * 3.8:.1f} 0z" fill="#5a1020" '
                 f'stroke="#1b1220" stroke-width="{cell * 0.25:.1f}" stroke-linejoin="round"/>'
                 f'<path d="M{mx - cell * 1.5:.1f} {my + cell * 0.1:.1f}h{cell * 3:.1f}v{cell * 0.5:.1f}h{-cell * 3:.1f}z" fill="#fff"/>'
                 f'<ellipse cx="{mx:.1f}" cy="{my + cell * 1.3:.1f}" rx="{cell * 0.8:.1f}" ry="{cell * 0.4:.1f}" fill="#ff6f86"/>')
    return eyes + brows + mouth


# ---------------------------------------------------------------- scenery

BIOMES = {  # top, front, deco
    "grass": ((110, 214, 64), (150, 100, 58), None),
    "blossom": ((255, 160, 200), (196, 110, 140), "petal"),
    "crystal": ((90, 222, 214), (60, 130, 150), "crystal"),
    "ember": ((255, 150, 40), (150, 52, 30), "lava"),
    "void": ((140, 90, 230), (58, 30, 110), "star"),
}


def block(x, y, w, h, biome, depth=60, uid="b") -> str:
    """One biome block: front face, top face (seen from above), right side, ink edges, a little deco."""
    top, front, deco = BIOMES[biome]
    dx, dy = depth * 0.62, depth * 0.5
    sw = 6
    parts = [
        f'<path d="M{x + w} {y}l{dx} {-dy}v{h}l{-dx} {dy}z" fill="{hx(dark(front, 0.35))}" stroke="{INK}" stroke-width="{sw}" stroke-linejoin="round"/>',
        f'<path d="M{x} {y}l{dx} {-dy}h{w}l{-dx} {dy}z" fill="{hx(top)}" stroke="{INK}" stroke-width="{sw}" stroke-linejoin="round"/>',
        f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="{hx(front)}" stroke="{INK}" stroke-width="{sw}"/>',
        f'<rect x="{x + 3}" y="{y + 3}" width="{w - 6}" height="{min(h - 6, 26)}" fill="{hx(top)}"/>',
    ]
    if biome == "grass":
        tufts = "".join(f'<path d="M{x + 3 + i * 22} {y + 29}l11 18l11 -18z" fill="{hx(top)}"/>' for i in range(int((w - 6) / 22)))
        parts.append(tufts)
    rnd = random.Random(hash((x, y, biome)) & 0xffff)
    for _ in range(int(w * h / 26000) + 2):
        px, py = x + rnd.uniform(16, w - 30), y + rnd.uniform(46, max(50, h - 26))
        if deco == "star":
            parts.append(_star4(px, py, rnd.uniform(5, 10), "#fff", 0.9))
        elif deco == "crystal":
            parts.append(f'<path d="M{px:.0f} {py + 20:.0f}l9 -34l9 34z" fill="#c8fff8" stroke="{INK}" stroke-width="4"/><path d="M{px + 5:.0f} {py + 16:.0f}l4 -22l1 22z" fill="#fff"/>')
        elif deco == "lava":
            parts.append(f'<ellipse cx="{px:.0f}" cy="{py:.0f}" rx="{rnd.uniform(14, 26):.0f}" ry="8" fill="#ffcf3a" stroke="#ff7a1a" stroke-width="4"/>')
        elif deco == "petal":
            parts.append(f'<ellipse cx="{px:.0f}" cy="{py:.0f}" rx="7" ry="4" fill="#ffe0ee" transform="rotate({rnd.randint(0, 180)} {px:.0f} {py:.0f})"/>')
        else:
            parts.append(f'<rect x="{px:.0f}" y="{py:.0f}" width="12" height="12" fill="{hx(dark(front, 0.18))}"/>')
    return "".join(parts)


def _star4(x, y, r, col, op=1.0) -> str:
    k = r * 0.28
    return (f'<path d="M{x:.1f} {y - r:.1f}Q{x + k:.1f} {y - k:.1f} {x + r:.1f} {y:.1f}Q{x + k:.1f} {y + k:.1f} {x:.1f} {y + r:.1f}'
            f'Q{x - k:.1f} {y + k:.1f} {x - r:.1f} {y:.1f}Q{x - k:.1f} {y - k:.1f} {x:.1f} {y - r:.1f}z" fill="{col}" opacity="{op}"/>')


def sparkles(pts) -> str:
    return "".join(_star4(x, y, r, "#fff") + f'<circle cx="{x}" cy="{y}" r="{r * 0.18:.1f}" fill="#fff"/>' for x, y, r in pts)


def rays(cx, cy, n, col, op, W, H, seed=1) -> str:
    rnd = random.Random(seed)
    out = []
    L = math.hypot(W, H) * 1.2
    for i in range(n):
        a0 = i * 2 * math.pi / n + rnd.uniform(-0.03, 0.03)
        a1 = a0 + math.pi / n * rnd.uniform(0.55, 0.85)
        out.append(f'M{cx} {cy}L{cx + L * math.cos(a0):.0f} {cy + L * math.sin(a0):.0f}L{cx + L * math.cos(a1):.0f} {cy + L * math.sin(a1):.0f}z')
    return f'<path d="{"".join(out)}" fill="{col}" opacity="{op}"/>'


def cloud(x, y, s) -> str:
    bumps = [(0, 0, 1.0), (0.9, -0.35, 1.15), (1.9, 0, 0.95), (2.6, 0.15, 0.7), (-0.8, 0.15, 0.7)]
    base = "".join(f'<circle cx="{x + bx * s:.0f}" cy="{y + by * s:.0f}" r="{br * s:.0f}"/>' for bx, by, br in bumps)
    return (f'<g fill="#cfe8ff" transform="translate(0 {s * 0.18:.0f})">{base}</g><g fill="#fff">{base}</g>')


def dirt_cubes(cx, cy, spread, n, seed=3, size=(16, 30), avoid=None) -> str:
    rnd = random.Random(seed)
    out = []
    cols = [(150, 100, 58), (122, 80, 46), (178, 126, 76)]
    for i in range(n):
        side = -1 if i % 2 == 0 else 1
        x = cx + side * rnd.uniform(spread * 0.45, spread)
        y = cy - rnd.uniform(10, spread * 0.8)
        s = rnd.uniform(*size)
        c = rnd.choice(cols)
        a = rnd.uniform(-35, 35)
        out.append(f'<g transform="rotate({a:.0f} {x:.0f} {y:.0f})"><path d="M{x + s:.0f} {y:.0f}l{s * 0.4:.0f} {-s * 0.3:.0f}v{s:.0f}l{-s * 0.4:.0f} {s * 0.3:.0f}z" '
                   f'fill="{hx(dark(c, 0.35))}" stroke="{INK}" stroke-width="3"/><path d="M{x:.0f} {y:.0f}l{s * 0.4:.0f} {-s * 0.3:.0f}h{s:.0f}l{-s * 0.4:.0f} {s * 0.3:.0f}z" '
                   f'fill="{hx(light(c, 0.2))}" stroke="{INK}" stroke-width="3"/><rect x="{x:.0f}" y="{y:.0f}" width="{s:.0f}" height="{s:.0f}" fill="{hx(c)}" stroke="{INK}" stroke-width="3"/></g>')
    return "".join(out)


def hole(cx, cy, rx, glow_col) -> str:
    return (f'<ellipse cx="{cx}" cy="{cy}" rx="{rx * 1.25:.0f}" ry="{rx * 0.32:.0f}" fill="{glow_col}" opacity="0.55" filter="url(#blur18)"/>'
            f'<ellipse cx="{cx}" cy="{cy}" rx="{rx}" ry="{rx * 0.24:.0f}" fill="#1a0f14" stroke="{INK}" stroke-width="6"/>'
            f'<ellipse cx="{cx}" cy="{cy + rx * 0.05:.0f}" rx="{rx * 0.8:.0f}" ry="{rx * 0.15:.0f}" fill="{glow_col}" opacity="0.85" filter="url(#blur8)"/>')


def shovel(tx, ty, length, angle) -> str:
    """The long spear shovel stuck in the ground at (tx, ty), tilted by angle degrees."""
    L = length
    return (f'<g transform="rotate({angle} {tx} {ty})">'
            f'<rect x="{tx - 9}" y="{ty - L}" width="18" height="{L - 60}" rx="8" fill="#b9773e" stroke="{INK}" stroke-width="6"/>'
            f'<rect x="{tx - 9}" y="{ty - L}" width="7" height="{L - 60}" rx="3" fill="#dc9c5c"/>'
            f'<rect x="{tx - 16}" y="{ty - L - 26}" width="32" height="30" rx="8" fill="#6e7b8c" stroke="{INK}" stroke-width="6"/>'
            f'<path d="M{tx - 30} {ty - 80}h60l-10 70l-20 26l-20 -26z" fill="#d8642c" stroke="{INK}" stroke-width="6" stroke-linejoin="round"/>'
            f'<path d="M{tx - 20} {ty - 74}h14l-4 56l-8 -10z" fill="#ff9a5c"/>'
            f'</g>')


def arc(x0, y0, x1, y1, lift, rainbow=False) -> str:
    mx, my = (x0 + x1) / 2, min(y0, y1) - lift
    d = f"M{x0} {y0}Q{mx:.0f} {my:.0f} {x1} {y1}"
    if rainbow:
        cols = ["#ff4d6d", "#ffb02e", "#ffe14d", "#4cd964", "#3fb6ff", "#9b6bff"]
        bands = "".join(f'<path d="{d}" stroke="{c}" stroke-width="{40 - i * 6}" fill="none" stroke-linecap="round"/>' for i, c in enumerate(cols))
        return f'<path d="{d}" stroke="{INK}" stroke-width="52" fill="none" stroke-linecap="round"/>' + bands
    return (f'<path d="{d}" stroke="#ffd23a" stroke-width="60" fill="none" stroke-linecap="round" opacity="0.5" filter="url(#blur18)"/>'
            f'<path d="{d}" stroke="{INK}" stroke-width="40" fill="none" stroke-linecap="round"/>'
            f'<path d="{d}" stroke="#ffd23a" stroke-width="28" fill="none" stroke-linecap="round"/>'
            f'<path d="{d}" stroke="#fff6c8" stroke-width="9" fill="none" stroke-linecap="round"/>')


COMMON_DEFS = ('<defs><filter id="blur8" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="8"/></filter>'
               '<filter id="blur18" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="18"/></filter>'
               '<filter id="blur40" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="40"/></filter></defs>')


def glow_disc(cx, cy, r, inner, outer) -> str:
    gid = f"gd{cx}{cy}{r}".replace(".", "")
    return (f'<defs><radialGradient id="{gid}"><stop offset="0" stop-color="{inner}"/><stop offset="0.35" stop-color="{inner}" stop-opacity="0.9"/>'
            f'<stop offset="1" stop-color="{outer}" stop-opacity="0"/></radialGradient></defs>'
            f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="url(#{gid})"/>')


def sky(W, H, inner, outer, focus) -> str:
    return (f'<defs><radialGradient id="sky" cx="{focus[0] / W:.3f}" cy="{focus[1] / H:.3f}" r="0.95" gradientUnits="objectBoundingBox">'
            f'<stop offset="0" stop-color="{inner}"/><stop offset="1" stop-color="{outer}"/></radialGradient></defs>'
            f'<rect width="{W}" height="{H}" fill="url(#sky)"/>')


CREATURES = {  # sprite, eye centres (cells), eye radius (cells), iris, white
    "Phoenix": (lambda: phoenix(), [(29.0, 15.3), (35.0, 15.3)], 1.7, "#1b1220", "#ffffff"),
    "AbyssElder": (lambda: abyss_elder(), [(21.0, 12.0), (31.0, 12.0)], 2.1, "#1b1220", "#ffe35a"),
    "StarWhale": (lambda: star_whale(), [(56.0, 21.5)], 2.3, "#2a4fb8", "#ffffff"),
    "Bunny": (lambda: bunny(), [], 0, "", ""),
}


def put_c(kind, cx, base_y, height, uid, silhouette=False, **kw):
    make, pts, r, iris, white = CREATURES[kind]
    sp = make()
    if silhouette:
        sp.recolour(lambda x, y, c: (18, 12, 22))
        kw.setdefault("studs", False)
        kw.setdefault("light_dir", False)
    sv, x0, y0, cell = put(sp, cx, base_y, height, uid, **kw)
    if pts and not silhouette:
        sv += eyes(x0, y0, cell, pts, r, iris, white)
    return sv, x0, y0, cell


def put_avatar(pose, cx, base_y, height, uid, mood="grin"):
    sp = avatar(pose)
    sv, x0, y0, cell = put(sp, cx, base_y, height, uid, outline=6, studs=False, bevel=False, depth=0.7)
    return sv + face(x0, y0, cell, mood), x0, y0, cell


def put(sp: Sprite, cx: float, base_y: float, height: float, uid: str, **kw):
    """Place a sprite by its bottom centre and height in px; returns (svg, x0, y0, cell)."""
    xs = [k[0] for k in sp.c]
    ys = [k[1] for k in sp.c]
    rows = max(ys) - min(ys) + 1
    cols = max(xs) - min(xs) + 1
    cell = height / rows
    x0 = cx - (min(xs) + cols / 2) * cell
    y0 = base_y - (max(ys) + 1) * cell
    return bricks(sp, x0, y0, cell, uid=uid, **kw), x0, y0, cell


# ---------------------------------------------------------------- words (HTML, editable in Claude Design)

def words(items) -> str:
    """items: (text, x, y, size, colour, extra css). Luckiest Guy with a thick ink stroke and a drop shadow."""
    out = []
    for text, x, y, size, col, extra in items:
        sw = max(8, round(size * 0.16))
        out.append(f'<div style="position: absolute; left: {x}px; top: {y}px; font-family: \'Luckiest Guy\', sans-serif; '
                   f'font-size: {size}px; line-height: 1; color: {col}; -webkit-text-stroke: {sw}px {INK}; paint-order: stroke fill; '
                   f'text-shadow: 0 {round(size * 0.07)}px 0 {INK}; white-space: nowrap; letter-spacing: 1px; {extra}">{text}</div>')
    return "".join(out)


def pill(text, x, y, size, top, bottom, tilt=-5) -> str:
    return (f'<div style="position: absolute; left: {x}px; top: {y}px; transform: rotate({tilt}deg); padding: {round(size * 0.22)}px '
            f'{round(size * 0.55)}px {round(size * 0.12)}px; border-radius: 999px; background: linear-gradient(180deg, {top}, {bottom}); '
            f'border: {max(5, round(size * 0.12))}px solid {INK}; box-shadow: 0 {round(size * 0.12)}px 0 {INK}; font-family: \'Luckiest Guy\', sans-serif; '
            f'font-size: {size}px; line-height: 1; color: #fff; -webkit-text-stroke: {max(5, round(size * 0.13))}px {INK}; '
            f'paint-order: stroke fill; white-space: nowrap">{text}</div>')


# ---------------------------------------------------------------- the scenes

def steps_row(x0, base, specs, depth=70):
    """Biome blocks left to right: specs = [(biome, width, height)], bottoms on `base`. Returns svg and tops."""
    out, tops, x = [], [], x0
    for biome, w, h in specs:
        out.append(block(x, base - h, w, h + 40, biome, depth))
        tops.append((x, x + w, base - h))
        x += w
    return "".join(out), tops


def t1_phoenix(W=1920, H=1080):
    art = [COMMON_DEFS, sky(W, H, "#fff7c2", "#5b1f8c", (1290, 430))]
    art.append(rays(1290, 430, 28, "#fff", 0.16, W, H, seed=2))
    art.append(glow_disc(1290, 470, 640, "#fffbe0", "#ffb52e"))
    steps, tops = steps_row(-20, 1110, [("grass", 520, 250), ("blossom", 300, 300), ("crystal", 300, 340), ("ember", 880, 380)])
    art.append(steps)
    gx = 1290
    art.append(hole(gx, tops[3][2] + 18, 250, "#ffd96a"))
    sv, x0, y0, cell = put_c("Phoenix", gx, tops[3][2] + 40, 720, "ph", outline=7, glow=("#ffcf4a", 0.9))
    art.append(sv)
    art.append(dirt_cubes(gx, tops[3][2] - 20, 380, 14, seed=5))
    sva, ax0, ay0, acell = put_avatar("throw", 250, tops[0][2] + 6, 420, "av")
    art.append(sva)
    hand = (ax0 + 11.5 * acell, ay0 + 2 * acell)
    art.append(arc(hand[0], hand[1], gx - 330, tops[3][2] + 10, 110))
    art.append(shovel(gx - 330, tops[3][2] + 14, 300, 32))
    art.append(sparkles([(1780, 150, 46), (1820, 560, 34), (760, 300, 30), (1660, 760, 28)]))
    text = (pill("SECRET", 70, 40, 64, "#3a3a44", "#0e0e12", -5) + words([
        ("PHOENIX", 60, 130, 150, "#ffffff", ""),
        ("1 IN 65K", 66, 292, 120, "#ffd84a", ""),
    ]))
    return "".join(art), text, W, H


def t2_abyss(W=1920, H=1080):
    art = [COMMON_DEFS, sky(W, H, "#e9fbff", "#2a0c5c", (1300, 420))]
    art.append(rays(1300, 420, 30, "#fff", 0.14, W, H, seed=7))
    rnd = random.Random(9)
    art.append("".join(_star4(rnd.uniform(0, W), rnd.uniform(0, 700), rnd.uniform(4, 11), "#fff", rnd.uniform(0.4, 0.9)) for _ in range(60)))
    art.append(glow_disc(1300, 480, 600, "#ffffff", "#7ee8ff"))
    steps, tops = steps_row(-20, 1110, [("grass", 480, 240), ("crystal", 280, 290), ("ember", 280, 330), ("void", 920, 380)])
    art.append(steps)
    gx = 1330
    art.append(hole(gx, tops[3][2] + 18, 270, "#9ff3ff"))
    sv, *_ = put_c("AbyssElder", gx, tops[3][2] + 40, 760, "ae", outline=7, glow=("#9ff3ff", 0.95))
    art.append(sv)
    art.append(dirt_cubes(gx, tops[3][2] - 20, 400, 14, seed=8))
    sva, ax0, ay0, acell = put_avatar("throw", 240, tops[0][2] + 6, 420, "av")
    art.append(sva)
    art.append(arc(ax0 + 11.5 * acell, ay0 + 2 * acell, gx - 360, tops[3][2] + 10, 110))
    art.append(shovel(gx - 360, tops[3][2] + 14, 300, 32))
    art.append(sparkles([(1800, 170, 44), (1830, 600, 34), (820, 330, 30), (1700, 780, 28)]))
    text = (pill("CELESTIAL", 70, 40, 62, "#9ef0ff", "#8a5cff", -5) + words([
        ("ABYSS ELDER", 60, 128, 132, "#ffffff", ""),
        ("+19.8B/S", 66, 272, 140, "#ffd84a", ""),
    ]))
    return "".join(art), text, W, H


def t3_dig_deeper(W=1920, H=1080):
    """The loop as a ladder: each layer deeper holds a rarer animal and a bigger number."""
    art = [COMMON_DEFS, sky(W, H, "#bfe8ff", "#2f8fe6", (1400, 60))]
    art.append(rays(1400, 40, 24, "#fff", 0.18, W, H, seed=3))
    art.append(cloud(1650, 150, 40) + cloud(120, 80, 30))
    top = 300
    layers = [("grass", 150), ("blossom", 150), ("ember", 150), ("void", 400)]
    y = top
    ys = []
    for b_, h in layers:
        t, f, _ = BIOMES[b_]
        art.append(f'<rect x="-10" y="{y}" width="{W + 20}" height="{h}" fill="{hx(f)}" stroke="{INK}" stroke-width="6"/>')
        art.append(f'<rect x="-10" y="{y + 3}" width="{W + 20}" height="18" fill="{hx(t)}" opacity="0.8"/>')
        rnd = random.Random(y)
        for _ in range(10):
            px, py = rnd.uniform(0, W), rnd.uniform(y + 30, y + h - 20)
            if b_ == "void":
                art.append(_star4(px, py, rnd.uniform(5, 10), "#fff", 0.8))
            else:
                art.append(f'<rect x="{px:.0f}" y="{py:.0f}" width="14" height="14" fill="{hx(dark(f, 0.16))}"/>')
        ys.append((y, h))
        y += h
    art.append(f'<path d="M-10 {top}' + "".join("l22 -26l22 26" for _ in range(46)) + f'z" fill="#6ed640" stroke="{INK}" stroke-width="5"/>')
    sx, sw = 560, 110
    # the cave at the bottom, then the shaft into it with chunky dirt edges
    cave = (sx - 20, ys[3][0] + 20, 1880, 1160)
    art.append(f'<ellipse cx="{(cave[0] + cave[2]) / 2:.0f}" cy="{cave[3] - 60:.0f}" rx="{(cave[2] - cave[0]) / 2:.0f}" ry="{(cave[3] - cave[1]) * 0.62:.0f}" '
               f'fill="#120a24" stroke="{INK}" stroke-width="8"/>')
    art.append(glow_disc(1500, 960, 520, "#e8fdff", "#5ad8ff"))
    art.append(f'<rect x="{sx - sw / 2}" y="{top - 6}" width="{sw}" height="{ys[3][0] + 60 - top}" fill="#2a1a14" stroke="{INK}" stroke-width="6"/>')
    rnd = random.Random(8)
    for yy in range(top + 20, ys[3][0] + 40, 34):
        for side in (-1, 1):
            k = rnd.randint(14, 22)
            xx = sx + side * sw / 2 + side * rnd.randint(-8, 4)
            art.append(f'<rect x="{xx - k:.0f}" y="{yy}" width="{2 * k}" height="{k * 1.3:.0f}" fill="{hx(rnd.choice([(120, 82, 52), (98, 66, 42), (140, 98, 62)]))}" stroke="{INK}" stroke-width="3"/>')
    art.append(f'<rect x="{sx - sw / 2 + 8}" y="{top}" width="{sw - 16}" height="{ys[3][0] + 50 - top}" fill="url(#shaftglow)"/>'
               f'<defs><linearGradient id="shaftglow" x1="0" y1="0" x2="0" y2="1"><stop offset="0.45" stop-color="#9ff3ff" stop-opacity="0"/>'
               f'<stop offset="1" stop-color="#9ff3ff" stop-opacity="0.85"/></linearGradient></defs>')
    # one pocket a layer, stepping right, each with its animal and its number
    pockets = [("Bunny", 0, 860, 108, (255, 248, 230), "+3/S", 62), ("Phoenix", 1, 980, 128, (255, 214, 120), "+5M/S", 76),
               ("StarWhale", 2, 1110, 120, (255, 236, 170), "+322M/S", 90)]
    text = []
    for aid, li, px, h, glowc, num, size in pockets:
        ly, lh = ys[li]
        cy = ly + lh / 2 + 6
        rx = h * (1.55 if aid == "StarWhale" else 1.05)
        art.append(f'<ellipse cx="{px}" cy="{cy:.0f}" rx="{rx:.0f}" ry="{lh * 0.4:.0f}" fill="{hx(glowc)}" stroke="{INK}" stroke-width="6"/>')
        sv, *_ = put_c(aid, px, cy + lh * 0.32, h * (0.62 if aid == "StarWhale" else 0.95), "p" + aid, outline=4, studs=False)
        art.append(sv)
        text.append((num, px + rx + 24, cy - size * 0.55, size, "#ffffff", ""))
    sv, *_ = put_c("AbyssElder", 1520, 1068, 310, "aeb", outline=6, glow=("#9ff3ff", 0.9))
    art.append(sv)
    text.append(("+19.8B/S", 700, ys[3][0] + 110, 124, "#ffd84a", ""))
    # the avatar digging at the shaft's mouth
    sva, ax0, ay0, acell = put_avatar("dig", sx - 190, top - 2, 230, "avd")
    art.append(sva)
    art.append(shovel(sx - 10, top + 130, 260, -16))
    art.append(dirt_cubes(sx + 150, top - 30, 120, 8, seed=11, size=(14, 24)))
    # the arrow down the left
    art.append(f'<path d="M170 {top + 60}v400h-70l130 140l130 -140h-70v-400z" fill="#ffd23a" stroke="{INK}" stroke-width="10" stroke-linejoin="round"/>')
    text = words([("DIG DEEPER!", 900, 46, 140, "#ffd84a", "")] + text)
    return "".join(art), text, W, H


def t4_mystery(W=1920, H=1080):
    art = [COMMON_DEFS, sky(W, H, "#e8f6ff", "#3a8ff0", (1300, 380))]
    art.append(rays(1300, 380, 28, "#fff", 0.2, W, H, seed=12))
    art.append(cloud(260, 130, 44) + cloud(980, 90, 34))
    steps, tops = steps_row(-20, 1110, [("grass", 520, 250), ("blossom", 300, 300), ("crystal", 300, 340), ("void", 880, 380)])
    art.append(steps)
    gx = 1320
    art.append(hole(gx, tops[3][2] + 18, 260, "#ffffff"))
    sv, x0, y0, cell = put_c("Phoenix", gx, tops[3][2] + 40, 720, "sil", silhouette=True, outline=6, glow=("#ffffff", 0.9))
    art.append(sv)
    art.append(dirt_cubes(gx, tops[3][2] - 20, 400, 14, seed=13))
    sva, ax0, ay0, acell = put_avatar("throw", 250, tops[0][2] + 6, 420, "avm", mood="shock")
    art.append(sva)
    art.append(arc(ax0 + 11.5 * acell, ay0 + 2 * acell, gx - 340, tops[3][2] + 10, 280, rainbow=True))
    art.append(shovel(gx - 340, tops[3][2] + 14, 300, 32))
    text = words([
        ("?", gx - 62, 300, 260, "#ffffff", ""),
        ("!!", 1640, 140, 200, "#ff3b3b", "transform: rotate(10deg);"),
    ])
    return "".join(art), text, W, H


# icons: built at 1024, Roblox shows them at 150 px and rounds the corners

def i1_phoenix(S=1024):
    art = [COMMON_DEFS, sky(S, S, "#fff6c0", "#ff7a1a", (560, 420))]
    art.append(rays(560, 420, 22, "#fff", 0.22, S, S, seed=4))
    art.append(glow_disc(560, 440, 420, "#fffbe0", "#ffcc40"))
    art.append(dirt_cubes(560, 880, 380, 10, seed=6, size=(22, 40)))
    sv, *_ = put_c("Phoenix", 580, 960, 760, "iph", outline=8, glow=("#fff1a0", 0.9))
    art.append(sv)
    sva, ax0, ay0, acell = put_avatar("cheer", 200, 1090, 470, "iav", mood="shock")
    art.append(sva)
    art.append(sparkles([(880, 140, 50), (150, 170, 40), (900, 560, 34)]))
    return "".join(art), "", S, S


def i2_whale(S=1024):
    art = [COMMON_DEFS, sky(S, S, "#fff4c4", "#7a3fd8", (520, 520))]
    art.append(rays(520, 520, 22, "#fff", 0.22, S, S, seed=8))
    art.append(f'<rect x="-10" y="640" width="{S + 20}" height="400" fill="#96643a" stroke="{INK}" stroke-width="8"/>')
    art.append(f'<rect x="-10" y="640" width="{S + 20}" height="26" fill="#6ed640"/>')
    art.append(glow_disc(520, 560, 430, "#fffbe0", "#ffd24a"))
    sv, *_ = put_c("StarWhale", 520, 760, 470, "iwh", outline=8, glow=("#fff0a0", 0.9))
    art.append(sv)
    art.append(dirt_cubes(520, 640, 440, 12, seed=9, size=(24, 40)))
    art.append(shovel(170, 880, 420, -14))
    art.append(sparkles([(860, 160, 52), (170, 210, 40), (900, 480, 34)]))
    return "".join(art), "", S, S


def i3_mystery(S=1024):
    art = [COMMON_DEFS, sky(S, S, "#ffffff", "#2f7fe6", (512, 470))]
    art.append(rays(512, 470, 22, "#fff", 0.25, S, S, seed=10))
    art.append(f'<rect x="-10" y="760" width="{S + 20}" height="300" fill="#96643a" stroke="{INK}" stroke-width="8"/>')
    art.append(f'<rect x="-10" y="760" width="{S + 20}" height="26" fill="#6ed640"/>')
    sv, *_ = put_c("Phoenix", 520, 860, 700, "isil", silhouette=True, outline=7, glow=("#ffffff", 0.95))
    art.append(sv)
    art.append(dirt_cubes(520, 770, 420, 12, seed=14, size=(24, 40)))
    text = words([("?", 448, 330, 230, "#ffffff", ""), ("!!", 760, 120, 190, "#ff3b3b", "transform: rotate(12deg);")])
    return "".join(art), text, S, S


SCENES = {
    "r4_t1_phoenix": t1_phoenix, "r4_t2_abyss_elder": t2_abyss, "r4_t3_dig_deeper": t3_dig_deeper, "r4_t4_mystery": t4_mystery,
    "r4_i1_phoenix": i1_phoenix, "r4_i2_star_whale": i2_whale, "r4_i3_mystery": i3_mystery,
}


def artboard_inner(art: str, text: str, W: int, H: int) -> str:
    return (f'<div style="width: {W}px; height: {H}px; position: relative; overflow: hidden; background: #000">'
            f'<svg style="position: absolute; inset: 0" width="{W}" height="{H}" viewBox="0 0 {W} {H}" aria-hidden="true">{art}</svg>'
            f'{text}</div>')


def page(art, text, W, H) -> str:
    return (f'<!doctype html><html><head><meta charset="utf-8">{FONT_LINK}<style>body{{margin:0}}</style></head>'
            f'<body>{artboard_inner(art, text, W, H)}</body></html>')


def render(name: str, W: int, H: int):
    src = os.path.join(OUT, name + ".html")
    png = os.path.join(OUT, name + ".png")
    subprocess.run([EDGE, "--headless=new", "--disable-gpu", "--hide-scrollbars", "--force-device-scale-factor=1",
                    f"--window-size={W},{H}", "--virtual-time-budget=8000", f"--screenshot={png}", "file:///" + src.replace("\\", "/")],
                   check=True, capture_output=True, timeout=120)
    return png


# Claude Design canvas: one .dc.html artboard per picture, ids prefixed so the artboards never share one

BOARDS = [  # canvas file, scene, title, x, y
    ("Main.dc.html", "r4_t1_phoenix", "Thumbnail 1: Phoenix", 0, 0),
    ("T2_AbyssElder.dc.html", "r4_t2_abyss_elder", "Thumbnail 2: Abyss Elder", 2000, 0),
    ("T3_DigDeeper.dc.html", "r4_t3_dig_deeper", "Thumbnail 3: Dig deeper", 0, 1200),
    ("T4_Mystery.dc.html", "r4_t4_mystery", "Thumbnail 4: Mystery", 2000, 1200),
    ("I1_Phoenix.dc.html", "r4_i1_phoenix", "Icon 1: Phoenix", 0, 2400),
    ("I2_StarWhale.dc.html", "r4_i2_star_whale", "Icon 2: Star Whale", 1104, 2400),
    ("I3_Mystery.dc.html", "r4_i3_mystery", "Icon 3: Mystery", 2208, 2400),
]


def dc_page(title, art, text, W, H, prefix) -> str:
    import re
    body = artboard_inner(art, text, W, H)
    body = re.sub(r'id="([^"]+)"', lambda m: f'id="{prefix}{m.group(1)}"', body)
    body = body.replace("url(#", "url(#" + prefix)
    props = '{"$preview":{"width":%d,"height":%d}}' % (W, H)
    return ("<!doctype html>\n<html lang=\"en\">\n<head>\n<meta charset=\"utf-8\">\n"
            f"<title>{title}</title>\n<script src=\"./support.js\"></script>\n</head>\n<body>\n<x-dc>\n<helmet>\n"
            f"{FONT_LINK}\n<style>\nbody{{margin:0}}\n</style>\n</helmet>\n{body}\n</x-dc>\n"
            f"<script type=\"text/x-dc\" data-dc-script data-props='{props}'>\n"
            "class Component extends DCLogic {\nrenderVals() {\nreturn {};\n}\n}\n</script>\n</body>\n</html>\n")


def export_design(root: str, at: str):
    import json
    proj = os.path.join(root, "project")
    os.makedirs(proj, exist_ok=True)
    boards, order = {}, []
    for i, (fname, scene, title, x, y) in enumerate(BOARDS):
        art, text, W, H = SCENES[scene]()
        if "{{" in art + text:
            raise SystemExit("a {{ in " + scene)
        with open(os.path.join(proj, fname), "w", encoding="utf-8", newline="\n") as f:
            f.write(dc_page(title, art, text, W, H, f"a{i}"))
        boards[fname] = {"x": x, "y": y, "w": W, "h": H, "title": title}
        order.append(fname)
    index = {"v": 3, "createdOnFiles": {"v": 1, "at": at}, "title": "Dig for Animals launch art", "launch": {"view": "canvas"},
             "pages": [], "boards": boards, "order": order,
             "notes": {"title": {"x": 0, "y": -300, "text": "Dig for Animals launch art, round 4 (drawn, no 3D renders)",
                                 "kind": "title1", "maxW": 3920}},
             "designSystems": []}
    with open(os.path.join(proj, "canvas.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(index, f, indent=1)
    for fname in order:
        print(fname, os.path.getsize(os.path.join(proj, fname)) // 1024, "KB")


def main(names=None):
    os.makedirs(OUT, exist_ok=True)
    for name, fn in SCENES.items():
        if names and name not in names:
            continue
        art, text, W, H = fn()
        with open(os.path.join(OUT, name + ".html"), "w", encoding="utf-8") as f:
            f.write(page(art, text, W, H))
        png = render(name, W, H)
        print(name, W, H, os.path.getsize(png) // 1024, "KB")


if __name__ == "__main__":
    if sys.argv[1:2] == ["design"]:
        export_design(sys.argv[2], sys.argv[3])
    else:
        main(sys.argv[1:] or None)
