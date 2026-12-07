"""Dig for Animals: our own GUI icons (round 4, 2026-12-01).

Replaces every placeholder from the vault icon pack (no licence) with art drawn here, so all GUI art
is ours and can be uploaded under the group. Style: the "sticker" look of the genre and of the
approved drafts: flat saturated colour, a thick dark outline round every part, a bevel (darker band
lower right, lighter band upper left) and a white shine.

Usage: imported by make_ui_textures.py (make_all), or run alone to write a contact sheet:
    py make_icons.py <out.png>
"""
from __future__ import annotations

import math
import sys

from PIL import Image, ImageChops, ImageDraw

SS = 4  # supersampling
INK = (34, 22, 30)

GOLD = (255, 194, 38)
GREEN = (110, 214, 70)
BLUE = (96, 172, 245)
RED = (238, 74, 74)
PURPLE = (172, 96, 242)
PINK = (245, 110, 190)
ORANGE = (252, 146, 40)
WOOD = (206, 118, 58)
STEEL = (186, 196, 214)
CREAM = (252, 240, 214)
WHITE = (255, 255, 255)


def shade(c, k):
    return tuple(max(0, min(255, int(v * k))) for v in c[:3])


def mix(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


# ---------------------------------------------------------------- shapes
# A shape draws itself onto an ImageDraw: f(draw, fill, grow, ox, oy, S). Coordinates are 0..1.

def E(cx, cy, rx, ry):
    def f(d, fill, g, ox, oy, S):
        d.ellipse([(cx - rx) * S - g + ox, (cy - ry) * S - g + oy, (cx + rx) * S + g + ox, (cy + ry) * S + g + oy], fill=fill)
    return f


def rot(pts, ang_deg, cx=0.5, cy=0.5):
    a = math.radians(ang_deg)
    ca, sa = math.cos(a), math.sin(a)
    return [(cx + (x - cx) * ca - (y - cy) * sa, cy + (x - cx) * sa + (y - cy) * ca) for x, y in pts]


def Poly(pts):
    def f(d, fill, g, ox, oy, S):
        P = [(x * S + ox, y * S + oy) for x, y in pts]
        if g > 0:
            d.line(P + [P[0]], fill=fill, width=max(1, int(2 * g)), joint="curve")
            for x, y in P:
                d.ellipse([x - g, y - g, x + g, y + g], fill=fill)
        d.polygon(P, fill=fill)
    return f


def EPoly(cx, cy, rx, ry, ang=0.0, n=56):
    pts = [(cx + math.cos(2 * math.pi * i / n) * rx, cy + math.sin(2 * math.pi * i / n) * ry) for i in range(n)]
    return Poly(rot(pts, ang, cx, cy))


def RR(x0, y0, x1, y1, r):
    def f(d, fill, g, ox, oy, S):
        d.rounded_rectangle([x0 * S - g + ox, y0 * S - g + oy, x1 * S + g + ox, y1 * S + g + oy], radius=max(0, r * S + g), fill=fill)
    return f


def Stroke(pts, w):
    def f(d, fill, g, ox, oy, S):
        P = [(x * S + ox, y * S + oy) for x, y in pts]
        W = w * S + 2 * g
        d.line(P, fill=fill, width=max(1, int(W)), joint="curve")
        for x, y in (P[0], P[-1]):
            d.ellipse([x - W / 2, y - W / 2, x + W / 2, y + W / 2], fill=fill)
        if len(P) > 2:
            for x, y in P[1:-1]:
                d.ellipse([x - W / 2, y - W / 2, x + W / 2, y + W / 2], fill=fill)
    return f


def Union(*shapes):
    def f(d, fill, g, ox, oy, S):
        for s in shapes:
            s(d, fill, g, ox, oy, S)
    return f


def arc_pts(cx, cy, r, a0, a1, n=40):
    return [(cx + math.cos(math.radians(a0 + (a1 - a0) * i / n)) * r, cy + math.sin(math.radians(a0 + (a1 - a0) * i / n)) * r) for i in range(n + 1)]


def star_pts(cx, cy, R, r, points=5, ang=-90):
    out = []
    for i in range(points * 2):
        rr = R if i % 2 == 0 else r
        a = math.radians(ang + 180 * i / points)
        out.append((cx + math.cos(a) * rr, cy + math.sin(a) * rr))
    return out


def sparkle(cx, cy, R):
    return Poly(star_pts(cx, cy, R, R * 0.3, 4, -90))


# ---------------------------------------------------------------- painter

class Painter:
    def __init__(self, size=256, outline=0.042):
        self.size = size
        self.S = size * SS
        self.img = Image.new("RGBA", (self.S, self.S), (0, 0, 0, 0))
        self.g = outline * self.S

    def _mask(self, shape, grow=0.0, ox=0.0, oy=0.0):
        m = Image.new("L", (self.S, self.S), 0)
        shape(ImageDraw.Draw(m), 255, grow, ox, oy, self.S)
        return m

    def _fill(self, color, mask, alpha=255):
        layer = Image.new("RGBA", (self.S, self.S), tuple(color[:3]) + (alpha,))
        if alpha != 255:
            mask = mask.point(lambda v: v * alpha // 255)
        self.img.paste(layer, (0, 0), mask)

    def part(self, shape, color, ink=1.0, bevel=0.032, dark=0.74, light=1.2, clip=None):
        """One piece of the icon: ink outline, colour, bevel bands. clip limits the bevel and fill to
        another shape (for pieces that sit inside a bigger one)."""
        if ink:
            self._fill(INK, self._mask(shape, self.g * ink))
        base = self._mask(shape)
        if clip is not None:
            base = ImageChops.multiply(base, self._mask(clip))
        self._fill(color, base)
        if bevel:
            k = bevel * self.S
            up = self._mask(shape, 0, -k, -k)
            self._fill(shade(color, dark), ImageChops.subtract(base, up))
            down = self._mask(shape, 0, k * 0.8, k * 0.8)
            self._fill(shade(color, light), ImageChops.subtract(base, down))

    def flat(self, shape, color, alpha=255, clip=None):
        m = self._mask(shape)
        if clip is not None:
            m = ImageChops.multiply(m, self._mask(clip))
        self._fill(color, m, alpha)

    def shine(self, cx, cy, rx, ry, ang=-35, alpha=210):
        self.flat(EPoly(cx, cy, rx, ry, ang), WHITE, alpha)

    def done(self, rotate=0.0):
        img = self.img
        if rotate:
            img = img.rotate(rotate, resample=Image.BICUBIC)
        return img.resize((self.size, self.size), Image.LANCZOS)


# ---------------------------------------------------------------- icons

def spade_shape(cx, cy, s):
    blade = Poly([(cx - 0.11 * s, cy), (cx + 0.11 * s, cy), (cx + 0.10 * s, cy + 0.14 * s), (cx, cy + 0.23 * s), (cx - 0.10 * s, cy + 0.14 * s)])
    shaft = Stroke([(cx, cy + 0.02 * s), (cx, cy - 0.15 * s)], 0.055 * s)
    grip = Stroke([(cx - 0.065 * s, cy - 0.17 * s), (cx + 0.065 * s, cy - 0.17 * s)], 0.05 * s)
    return Union(blade, shaft, grip)


def icon_coin():
    p = Painter()
    p.part(E(0.5, 0.5, 0.40, 0.40), GOLD, bevel=0.04)
    p.part(E(0.5, 0.5, 0.285, 0.285), shade(GOLD, 0.93), ink=0.45, bevel=0.025, dark=1.16, light=0.78)
    p.part(spade_shape(0.5, 0.47, 1.0), (255, 232, 140), ink=0.0, bevel=0.014, dark=0.8)
    p.shine(0.33, 0.30, 0.075, 0.04)
    return p.done()


def heart_leaf(cx, cy, ang_deg, dist, size):
    pts = []
    for i in range(60):
        t = 2 * math.pi * i / 60
        hx = 16 * math.sin(t) ** 3
        hy = -(13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t))
        pts.append((hx * size / 16, (hy - 1.5) * size / 16))
    a = math.radians(ang_deg)
    lx, ly = cx + math.cos(a) * dist, cy + math.sin(a) * dist
    th = a + math.pi / 2
    c, s = math.cos(th), math.sin(th)
    return Poly([(lx + x * c - y * s, ly + x * s + y * c) for x, y in pts])


def icon_clover():
    p = Painter()
    p.part(Stroke([(0.54, 0.56), (0.60, 0.74), (0.72, 0.88)], 0.06), (64, 160, 62), bevel=0.012)
    for ang in (-135, -45, 45, 135):
        p.part(heart_leaf(0.5, 0.47, ang, 0.155, 0.175), GREEN, bevel=0.028)
    for ang in (-135, -45, 45, 135):
        a = math.radians(ang)
        p.flat(Stroke([(0.5 + math.cos(a) * 0.05, 0.47 + math.sin(a) * 0.05), (0.5 + math.cos(a) * 0.2, 0.47 + math.sin(a) * 0.2)], 0.016), shade(GREEN, 0.72))
    p.shine(0.34, 0.30, 0.06, 0.035)
    p.shine(0.63, 0.29, 0.045, 0.028, ang=30)
    return p.done()


def icon_gear():
    p = Painter()
    n, ro, ri = 8, 0.43, 0.33
    pts = []
    for i in range(n):
        a = 2 * math.pi * i / n
        for da, r in ((-0.27, ri), (-0.17, ro), (0.17, ro), (0.27, ri)):
            pts.append((0.5 + math.cos(a + da) * r, 0.5 + math.sin(a + da) * r))
    p.part(Poly(pts), BLUE, bevel=0.034)
    p.part(E(0.5, 0.5, 0.17, 0.17), shade(BLUE, 0.86), ink=0.45, bevel=0.02, dark=1.15, light=0.8)
    p.part(E(0.5, 0.5, 0.085, 0.085), (44, 50, 82), ink=0.8, bevel=0)
    p.shine(0.36, 0.28, 0.07, 0.035, ang=-30)
    return p.done()


def icon_lock():
    p = Painter()
    shackle = arc_pts(0.5, 0.40, 0.165, 180, 360, 30)
    shackle = [(0.335, 0.52)] + shackle + [(0.665, 0.52)]
    p.part(Stroke(shackle, 0.085), STEEL, bevel=0.018)
    p.part(RR(0.21, 0.44, 0.79, 0.87, 0.08), GOLD, bevel=0.04)
    p.flat(Union(E(0.5, 0.60, 0.058, 0.058), Poly([(0.47, 0.62), (0.53, 0.62), (0.555, 0.76), (0.445, 0.76)])), (72, 44, 26))
    p.shine(0.30, 0.51, 0.06, 0.03, ang=0)
    return p.done()


def icon_check():
    p = Painter()
    p.part(Stroke([(0.20, 0.53), (0.41, 0.73), (0.80, 0.28)], 0.17), GREEN, bevel=0.03)
    p.shine(0.66, 0.36, 0.06, 0.025, ang=-48)
    return p.done()


def icon_magnifier():
    p = Painter()
    p.part(Stroke([(0.62, 0.62), (0.84, 0.84)], 0.15), (226, 82, 70), bevel=0.02)
    p.part(E(0.42, 0.42, 0.29, 0.29), ORANGE, bevel=0.034)
    p.part(E(0.42, 0.42, 0.195, 0.195), (178, 228, 255), ink=0.7, bevel=0.024, dark=0.86, light=1.08)
    p.flat(Stroke(arc_pts(0.42, 0.42, 0.13, 195, 265, 16), 0.04), WHITE, 230)
    return p.done()


def icon_hammer():
    p = Painter()
    p.part(Stroke([(0.28, 0.84), (0.60, 0.42)], 0.11), (214, 138, 72), bevel=0.018)
    hx, hy = 0.625, 0.36
    ux, uy = 0.785, 0.62  # along the head
    vx, vy = 0.62, -0.785  # along the handle
    L, W = 0.25, 0.12
    corners = [(hx - ux * L - vx * W, hy - uy * L - vy * W), (hx + ux * L - vx * W, hy + uy * L - vy * W), (hx + ux * L + vx * W, hy + uy * L + vy * W), (hx - ux * L + vx * W, hy - uy * L + vy * W)]
    p.part(Poly(corners), STEEL, bevel=0.03)
    for side in (-1, 1):
        cx, cy = hx + ux * L * 0.72 * side, hy + uy * L * 0.72 * side
        p.flat(Stroke([(cx - vx * W * 0.95, cy - vy * W * 0.95), (cx + vx * W * 0.95, cy + vy * W * 0.95)], 0.03), shade(STEEL, 0.7))
    p.shine(0.52, 0.27, 0.06, 0.025, ang=38)
    return p.done()


def icon_shovel():
    """Round 17 (2026-12-02): a chunky shovel for the DIG button, made to read at 40 px (the long
    shovels' renders are thin and lose their shape there). Drawn upright, then turned so the blade
    digs down to the left: a wooden D-grip and handle, a steel collar, a steel spade with a bevel and
    a shine, and dirt on its tip."""
    k = 0.9

    def P(x, y):
        return (0.5 + (x - 0.5) * k, 0.5 + (y - 0.5) * k)

    p = Painter()
    WOOD_LIGHT = (226, 150, 82)
    # the handle and its D-grip (a long handle, like the game's long shovels)
    p.part(Stroke([P(0.5, 0.64), P(0.5, 0.16)], 0.095 * k), WOOD_LIGHT, bevel=0.02)
    p.part(Stroke([P(0.5, 0.18), P(0.35, 0.035), P(0.65, 0.035), P(0.5, 0.18)], 0.065 * k), WOOD_LIGHT, bevel=0.016)
    # the collar where the handle meets the blade
    p.part(RR(*P(0.435, 0.55), *P(0.565, 0.67), 0.03 * k), shade(STEEL, 0.82), bevel=0.016)
    # the spade
    blade = Poly([P(0.32, 0.64), P(0.68, 0.64), P(0.7, 0.7), P(0.67, 0.84), P(0.5, 0.98), P(0.33, 0.84), P(0.3, 0.7)])
    p.part(blade, STEEL, bevel=0.03)
    # dirt on the tip (inside the blade), and a crumb falling off it
    p.flat(EPoly(*P(0.5, 0.93), 0.16 * k, 0.09 * k), (124, 80, 50), clip=blade)
    p.flat(EPoly(*P(0.44, 0.9), 0.045 * k, 0.022 * k), (160, 108, 68), clip=blade)
    p.part(E(*P(0.63, 1.0), 0.032 * k, 0.028 * k), (124, 80, 50), bevel=0.0)
    # the shine down the blade's lit side
    p.shine(*P(0.41, 0.74), 0.028 * k, 0.08 * k, ang=8)
    return p.done(rotate=-38)


def paw_shape(cx, cy, s):
    return [
        E(cx, cy + 0.10 * s, 0.20 * s, 0.16 * s),
        EPoly(cx - 0.215 * s, cy - 0.10 * s, 0.075 * s, 0.095 * s, -25),
        EPoly(cx - 0.085 * s, cy - 0.22 * s, 0.08 * s, 0.10 * s, -8),
        EPoly(cx + 0.085 * s, cy - 0.22 * s, 0.08 * s, 0.10 * s, 8),
        EPoly(cx + 0.215 * s, cy - 0.10 * s, 0.075 * s, 0.095 * s, 25),
    ]


def icon_paw():
    p = Painter()
    for shape in paw_shape(0.5, 0.54, 1.0):
        p.part(shape, (244, 150, 72), bevel=0.026)
    p.shine(0.42, 0.58, 0.06, 0.03, ang=-20)
    return p.done()


def icon_book():
    p = Painter()
    p.part(RR(0.60, 0.18, 0.86, 0.80, 0.04), CREAM, bevel=0.02, dark=0.85)
    for y in (0.30, 0.42, 0.54, 0.66):
        p.flat(Stroke([(0.78, y), (0.84, y)], 0.012), shade(CREAM, 0.78))
    p.part(Poly([(0.55, 0.70), (0.65, 0.70), (0.65, 0.96), (0.60, 0.91), (0.55, 0.96)]), RED, bevel=0.012)
    p.part(RR(0.14, 0.13, 0.76, 0.86, 0.07), (226, 124, 50), bevel=0.036)
    p.flat(RR(0.14, 0.13, 0.25, 0.86, 0.07), (192, 96, 40), clip=RR(0.14, 0.13, 0.76, 0.86, 0.07))
    p.flat(Stroke([(0.255, 0.16), (0.255, 0.83)], 0.012), shade((192, 96, 40), 0.7))
    for shape in paw_shape(0.505, 0.50, 0.62):
        p.part(shape, (252, 226, 170), ink=0.0, bevel=0.012, dark=0.86)
    p.shine(0.34, 0.22, 0.07, 0.03, ang=0)
    return p.done(rotate=6)


def dome_y(x, x0=0.12, x1=0.88, top=0.34, h=0.14):
    cx, rx = (x0 + x1) / 2, (x1 - x0) / 2
    t = max(0.0, 1 - ((x - cx) / rx) ** 2)
    return top - h * math.sqrt(t)


def chest(body_c, lid_c, band_c, plate_c, gem=None):
    p = Painter()
    p.part(RR(0.12, 0.47, 0.88, 0.86, 0.06), body_c, bevel=0.034)
    lid = [(0.12, 0.50)] + [(x, dome_y(x)) for x in [0.12 + 0.76 * i / 30 for i in range(31)]] + [(0.88, 0.50)]
    p.part(Poly(lid), lid_c, bevel=0.03)
    for bx in (0.29, 0.71):
        x0, x1 = bx - 0.05, bx + 0.05
        top = [(x, dome_y(x)) for x in (x0, bx, x1)]
        band = Poly([top[0], top[1], top[2], (x1, 0.86), (x0, 0.86)])
        p.part(band, band_c, ink=0.55, bevel=0.012, clip=Union(Poly(lid), RR(0.12, 0.47, 0.88, 0.86, 0.06)))
    p.flat(Stroke([(0.13, 0.50), (0.87, 0.50)], 0.016), INK)
    p.part(RR(0.42, 0.42, 0.58, 0.62, 0.03), plate_c, ink=0.6, bevel=0.016)
    if gem:
        p.part(Poly(rot(star_pts(0.5, 0.52, 0.055, 0.055, 3, -90), 0, 0.5, 0.52)), gem, ink=0.45, bevel=0.01)
    else:
        p.flat(Union(E(0.5, 0.505, 0.022, 0.022), Poly([(0.49, 0.51), (0.51, 0.51), (0.52, 0.57), (0.48, 0.57)])), (70, 40, 24))
    p.shine(0.27, 0.30, 0.07, 0.025, ang=-12)
    return p


def icon_chest():
    return chest(WOOD, (226, 138, 66), GOLD, GOLD).done()


def icon_box():
    p = chest((248, 186, 40), (255, 210, 70), (160, 90, 238), (160, 90, 238), gem=(255, 255, 255))
    for cx, cy, r in ((0.12, 0.20, 0.07), (0.86, 0.16, 0.06), (0.92, 0.42, 0.04)):
        p.part(sparkle(cx, cy, r), WHITE, ink=0.5, bevel=0)
    return p.done()


def icon_rebirth():
    p = Painter()

    def arrow(a0, a1, color):
        pts = arc_pts(0.5, 0.5, 0.27, a0, a1, 30)
        ex, ey = pts[-1]
        a = math.radians(a1)
        tx, ty = -math.sin(a), math.cos(a)  # travel direction (clockwise on screen)
        nx, ny = math.cos(a), math.sin(a)
        head = Poly([(ex + tx * 0.17, ey + ty * 0.17), (ex + nx * 0.15, ey + ny * 0.15), (ex - nx * 0.15, ey - ny * 0.15)])
        p.part(Union(Stroke(pts[:-2], 0.13), head), color, bevel=0.026)

    arrow(200, 318, PURPLE)
    arrow(20, 138, PINK)
    p.shine(0.33, 0.27, 0.055, 0.025, ang=-40)
    return p.done()


def icon_upgrade():
    p = Painter()
    p.part(Poly([(0.5, 0.12), (0.86, 0.50), (0.645, 0.50), (0.645, 0.88), (0.355, 0.88), (0.355, 0.50), (0.14, 0.50)]), GOLD, bevel=0.036)
    p.shine(0.40, 0.33, 0.06, 0.025, ang=-45)
    return p.done()


def icon_calendar():
    p = Painter()
    page = RR(0.13, 0.20, 0.87, 0.88, 0.07)
    p.part(page, (250, 250, 252), bevel=0.03, dark=0.84)
    header = Union(RR(0.13, 0.20, 0.87, 0.42, 0.07), RR(0.13, 0.30, 0.87, 0.42, 0.0))
    p.part(header, (236, 76, 66), ink=0.7, bevel=0.022)
    for x in (0.34, 0.66):
        p.part(RR(x - 0.04, 0.11, x + 0.04, 0.30, 0.04), STEEL, ink=0.8, bevel=0.014)
    p.part(Poly(star_pts(0.5, 0.655, 0.165, 0.072)), GOLD, ink=0.7, bevel=0.022)
    p.shine(0.27, 0.27, 0.06, 0.025, ang=0)
    return p.done()


def icon_gift():
    p = Painter()
    p.part(RR(0.18, 0.46, 0.82, 0.88, 0.04), (238, 72, 84), bevel=0.032)
    p.part(RR(0.44, 0.46, 0.56, 0.88, 0.0), GOLD, ink=0.5, bevel=0.012)
    p.part(RR(0.12, 0.33, 0.88, 0.50, 0.04), (250, 98, 104), bevel=0.026)
    p.part(RR(0.435, 0.33, 0.565, 0.50, 0.0), GOLD, ink=0.5, bevel=0.012)
    p.part(EPoly(0.37, 0.25, 0.135, 0.075, -24), GOLD, bevel=0.018)
    p.part(EPoly(0.63, 0.25, 0.135, 0.075, 24), GOLD, bevel=0.018)
    p.part(E(0.5, 0.30, 0.058, 0.058), shade(GOLD, 0.95), bevel=0.012)
    p.shine(0.26, 0.38, 0.06, 0.022, ang=0)
    return p.done()


def icon_lantern():
    """The dig lantern (round 5): a brass frame, a glowing flame behind glass, a handle ring."""
    p = Painter()
    brass = (236, 176, 60)
    p.part(Stroke(arc_pts(0.5, 0.20, 0.085, 180, 360, 20), 0.045), brass, bevel=0.01)
    p.part(RR(0.30, 0.20, 0.70, 0.30, 0.04), brass, bevel=0.018)
    p.part(RR(0.30, 0.74, 0.70, 0.86, 0.04), brass, bevel=0.018)
    p.part(RR(0.33, 0.29, 0.67, 0.76, 0.05), (255, 226, 140), ink=0.8, bevel=0.0)
    p.flat(E(0.5, 0.53, 0.20, 0.22), (255, 246, 200), 200)
    p.part(Poly([(0.5, 0.36), (0.58, 0.52), (0.55, 0.64), (0.45, 0.64), (0.42, 0.52)]), (255, 150, 40), ink=0.0, bevel=0.0)
    p.flat(Poly([(0.5, 0.45), (0.54, 0.55), (0.52, 0.62), (0.48, 0.62), (0.46, 0.55)]), (255, 236, 120))
    for x in (0.36, 0.64):
        p.part(Stroke([(x, 0.30), (x, 0.75)], 0.03), shade(brass, 0.9), ink=0.6, bevel=0.0)
    p.shine(0.40, 0.40, 0.03, 0.07, ang=0, alpha=170)
    return p.done()


def icon_rope():
    """Pull up (round 5): a hanging rope on a steel hook, a loop at its end, and a gold up arrow."""
    p = Painter()
    rope = (232, 190, 122)
    p.part(Stroke(arc_pts(0.40, 0.20, 0.075, 180, 360, 20) + [(0.475, 0.27)], 0.045), STEEL, bevel=0.01)
    p.part(Stroke(arc_pts(0.40, 0.80, 0.09, -60, 240, 30), 0.06), rope, bevel=0.012)
    p.part(Stroke([(0.40, 0.24), (0.40, 0.72)], 0.095), rope, bevel=0.016)
    for y in [0.30 + 0.07 * i for i in range(6)]:
        p.flat(Stroke([(0.37, y), (0.43, y + 0.035)], 0.014), shade(rope, 0.68))
    arrow = Poly([(0.72, 0.22), (0.88, 0.42), (0.78, 0.42), (0.78, 0.66), (0.66, 0.66), (0.66, 0.42), (0.56, 0.42)])
    p.part(arrow, GOLD, bevel=0.022)
    p.shine(0.37, 0.40, 0.012, 0.06, ang=0, alpha=150)
    return p.done()


def icon_cage():
    """The cage (round 5): a rounded crate cage with bars and a paw tag."""
    p = Painter()
    wood = (214, 140, 70)
    p.part(RR(0.16, 0.24, 0.84, 0.86, 0.08), wood, bevel=0.03)
    p.part(RR(0.24, 0.32, 0.76, 0.78, 0.04), (92, 62, 46), ink=0.6, bevel=0.0)
    for x in (0.32, 0.44, 0.56, 0.68):
        p.part(Stroke([(x, 0.30), (x, 0.80)], 0.035), STEEL, ink=0.5, bevel=0.008)
    p.part(RR(0.36, 0.14, 0.64, 0.26, 0.05), STEEL, bevel=0.014)
    for shape in paw_shape(0.74, 0.76, 0.42):
        p.part(shape, GOLD, ink=0.5, bevel=0.01)
    p.shine(0.27, 0.30, 0.05, 0.02, ang=0)
    return p.done()


def icon_scroll():
    """Quests (round 11): a parchment scroll, rolled at both ends, a few written lines and a big green tick."""
    p = Painter()
    roll = (236, 206, 150)
    ink = (176, 132, 92)
    p.part(RR(0.23, 0.17, 0.77, 0.83, 0.03), CREAM, bevel=0.02, dark=0.86)
    for y in (0.34, 0.44):
        p.flat(Stroke([(0.33, y), (0.60, y)], 0.022), ink)
    p.flat(Stroke([(0.33, 0.54), (0.46, 0.54)], 0.022), ink)
    for y0, y1 in ((0.10, 0.25), (0.75, 0.90)):
        p.part(RR(0.13, y0, 0.87, y1, 0.07), roll, bevel=0.022)
        p.flat(Stroke([(0.20, (y0 + y1) / 2), (0.80, (y0 + y1) / 2)], 0.012), shade(roll, 0.8))
    p.part(Stroke([(0.46, 0.62), (0.60, 0.75), (0.86, 0.44)], 0.115), GREEN, bevel=0.022)
    p.shine(0.24, 0.15, 0.07, 0.02, ang=0, alpha=170)
    return p.done(rotate=6)


def icon_hand():
    """The guide's tapping hand (round 30, redrawn 2026-12-05; round 7's side-view glove was only rotated, so it drew
    upside down whenever it pointed right, and its inner lines merged into a lump at phone size). The back of a right
    glove seen 3/4: the index finger points straight DOWN (its axis vertical, the tip lowest), the thumb wraps its left
    side, three curled fingers of different lengths sit on the right, and a gold cuff (Theme.Color.Section) ties the
    glove to the guide's rings. The silhouette gets the full ink outline, the inner parts a thin one; only hard
    highlights (no white-on-white shine), at most two stitches of different lengths. Guide.luau turns it to point any
    way from -120 to +120 degrees, never up (one raised finger reads as a rude gesture), and keeps its fingertip on the
    button: hand_tip() measures the tip for Guide's HAND_TIP (run this file with --hand)."""
    p = Painter(outline=0.046)
    s = 0.84  # the drawing is scaled about (0.55, 0.49) onto the canvas's centre: an 8 % margin round the outline

    def P(x, y):
        return (0.5 + (x - 0.55) * s, 0.5 + (y - 0.49) * s)

    def L(v):
        return v * s

    glove = (250, 250, 255)
    cuff = (255, 204, 70)
    fx = 0.455  # the finger's axis
    fw = 0.18
    tip = 0.93
    cuff_box = RR(*P(0.37, 0.05), *P(0.79, 0.21), L(0.06))
    rim = Stroke([P(0.36, 0.215), P(0.80, 0.215)], L(0.07))
    palm = EPoly(*P(0.575, 0.40), L(0.215), L(0.175), ang=-8)
    curls = [Stroke([P(0.60, y), P(x1, y + 0.01)], L(0.085)) for y, x1 in ((0.47, 0.77), (0.545, 0.735), (0.615, 0.69))]
    thumb = EPoly(*P(0.355, 0.43), L(0.075), L(0.13), ang=24)
    finger = Stroke([P(fx, 0.46), P(fx, tip - fw / 2)], L(fw))
    # 1. the silhouette: the full ink outline round the whole glove, one flat fill
    p.part(Union(cuff_box, rim, palm, *curls, thumb, finger), glove, ink=1.0, bevel=0)
    # 2. the parts back to front, with a thin inner ink
    p.part(cuff_box, cuff, ink=0.35, bevel=0.03, dark=0.82)
    p.part(rim, shade(cuff, 1.05), ink=0.35, bevel=0.016, dark=0.82)
    p.part(palm, glove, ink=0.35, bevel=0.035, dark=0.84)
    for c in curls:
        p.part(c, glove, ink=0.35, bevel=0.02, dark=0.84)
    p.part(thumb, glove, ink=0.35, bevel=0.028, dark=0.84)
    p.part(finger, glove, ink=0.35, bevel=0.03, dark=0.84)
    # two stitches on the back (different lengths) and the knuckle crease
    stitch = shade(glove, 0.72)
    p.flat(Stroke([P(0.555, 0.30), P(0.56, 0.395)], L(0.014)), stitch)
    p.flat(Stroke([P(0.615, 0.315), P(0.62, 0.37)], L(0.014)), stitch)
    p.flat(Stroke([P(fx - 0.035, 0.665), P(fx + 0.035, 0.66)], L(0.014)), stitch)
    # hard highlights: a bar on the finger's lit (left) side, one on the cuff
    p.shine(*P(fx - 0.055, 0.63), L(0.013), L(0.075), ang=0, alpha=255)
    p.shine(*P(0.47, 0.10), L(0.06), L(0.013), ang=0, alpha=255)
    return p.done()


def hand_tip(img=None):
    """The fingertip of icon_hand as (u, v) of the image (0..1), the finger's axis in degrees (90 = straight down, as
    atan2 on the screen) and the opaque box (u0, v0, u1, v1)."""
    img = img or icon_hand()
    a = img.getchannel("A")
    w, h = img.size
    px = a.load()
    rows = [y for y in range(h) if any(px[x, y] > 127 for x in range(w))]
    bottom = rows[-1]
    xs = [x for x in range(w) if px[x, bottom] > 127]
    tip = ((sum(xs) / len(xs) + 0.5) / w, (bottom + 1) / h)

    def mid(y):
        xs = [x for x in range(w) if px[x, y] > 127]
        return sum(xs) / len(xs)

    y1, y0 = bottom - int(0.08 * h), bottom - int(0.22 * h)  # two rows up the finger (below the palm)
    axis = math.degrees(math.atan2(y1 - y0, mid(y1) - mid(y0)))
    box = a.point(lambda v: 255 if v > 127 else 0).getbbox()
    return tip, axis, (box[0] / w, box[1] / h, box[2] / w, box[3] / h)


def icon_fence():
    """Your plot (round 6): a stretch of the plot's chunky wooden fence on a grass mound."""
    p = Painter()
    wood = (214, 140, 70)
    p.part(EPoly(0.5, 0.80, 0.44, 0.12), (120, 206, 74), bevel=0.02)
    for x0, x1 in ((0.16, 0.30), (0.43, 0.57), (0.70, 0.84)):
        xc = (x0 + x1) / 2
        p.part(Poly([(x0, 0.84), (x0, 0.30), (xc, 0.19), (x1, 0.30), (x1, 0.84)]), wood, bevel=0.022)
    for y in (0.38, 0.60):
        p.part(RR(0.09, y, 0.91, y + 0.10, 0.03), shade(wood, 1.1), bevel=0.018)
    p.shine(0.21, 0.34, 0.018, 0.05, ang=0, alpha=170)
    return p.done()


# ---------------------------------------------------------------- snacks

def snack_Carrot():
    p = Painter()
    for cx, cy, rx, ry, a in ((0.50, 0.19, 0.06, 0.15, 0), (0.39, 0.23, 0.055, 0.13, -32), (0.61, 0.23, 0.055, 0.13, 32)):
        p.part(EPoly(cx, cy, rx, ry, a), GREEN, bevel=0.016)
    body = Poly([(0.34, 0.37), (0.40, 0.30), (0.60, 0.30), (0.66, 0.37), (0.57, 0.68), (0.50, 0.92), (0.43, 0.68)])
    p.part(body, ORANGE, bevel=0.03)
    for y, x0, x1 in ((0.45, 0.39, 0.47), (0.55, 0.53, 0.60), (0.66, 0.45, 0.51)):
        p.flat(Stroke([(x0, y), (x1, y + 0.01)], 0.018), shade(ORANGE, 0.72))
    p.shine(0.43, 0.40, 0.05, 0.03, ang=-60)
    return p.done(rotate=-30)


def snack_Berries():
    p = Painter()
    p.part(EPoly(0.70, 0.22, 0.14, 0.065, -35), GREEN, bevel=0.014)
    blue = (88, 118, 236)
    for cx, cy in ((0.50, 0.37), (0.34, 0.60), (0.66, 0.60)):
        p.part(E(cx, cy, 0.175, 0.175), blue, bevel=0.03)
        p.flat(Poly(star_pts(cx, cy - 0.105, 0.04, 0.018, 5)), shade(blue, 0.55))
        p.shine(cx - 0.07, cy - 0.04, 0.04, 0.025, ang=-40)
    return p.done()


def snack_BugMix():
    p = Painter()
    tan = (216, 176, 116)
    for cx, cy, rx, ry, a in ((0.39, 0.24, 0.05, 0.08, -24), (0.61, 0.24, 0.05, 0.08, 24), (0.50, 0.21, 0.055, 0.09, 0)):
        p.part(EPoly(cx, cy, rx, ry, a), tan, ink=0.8, bevel=0.01)
    p.part(Union(EPoly(0.5, 0.62, 0.32, 0.27), Poly([(0.36, 0.42), (0.64, 0.42), (0.62, 0.27), (0.38, 0.27)])), tan, bevel=0.03)
    p.part(Stroke([(0.36, 0.33), (0.64, 0.33)], 0.045), (214, 70, 64), ink=0.7, bevel=0.01)
    bug = (82, 190, 96)
    for side in (-1, 1):
        for i, dy in enumerate((0.60, 0.67, 0.74)):
            p.flat(Stroke([(0.5 + side * 0.07, dy), (0.5 + side * 0.14, dy + 0.02 + i * 0.01)], 0.016), INK)
    p.part(E(0.5, 0.54, 0.05, 0.045), shade(bug, 0.6), ink=0.6, bevel=0)
    p.part(E(0.5, 0.67, 0.105, 0.115), bug, ink=0.7, bevel=0.016)
    p.flat(Stroke([(0.5, 0.57), (0.5, 0.78)], 0.012), INK)
    for cx, cy in ((0.46, 0.64), (0.545, 0.70)):
        p.flat(E(cx, cy, 0.018, 0.018), shade(bug, 0.55))
    p.shine(0.30, 0.48, 0.05, 0.03, ang=-60)
    return p.done()


def snack_Steak():
    p = Painter()
    bone = (250, 244, 232)
    p.part(Union(Stroke([(0.58, 0.58), (0.79, 0.79)], 0.09), E(0.86, 0.77, 0.062, 0.062), E(0.77, 0.86, 0.062, 0.062)), bone, bevel=0.016, dark=0.82)
    p.part(EPoly(0.42, 0.42, 0.31, 0.255, -45), (206, 96, 60), bevel=0.036)
    p.flat(EPoly(0.36, 0.36, 0.13, 0.08, -45), (226, 128, 86), 255)
    p.shine(0.30, 0.27, 0.06, 0.03, ang=-45)
    return p.done()


def snack_CrystalCandy():
    p = Painter()
    wrap = (255, 156, 206)
    p.part(Poly([(0.33, 0.50), (0.09, 0.32), (0.15, 0.50), (0.09, 0.68)]), wrap, bevel=0.016)
    p.part(Poly([(0.67, 0.50), (0.91, 0.32), (0.85, 0.50), (0.91, 0.68)]), wrap, bevel=0.016)
    hexagon = [(0.5 + math.cos(math.radians(60 * i + 30)) * 0.225, 0.5 + math.sin(math.radians(60 * i + 30)) * 0.225) for i in range(6)]
    p.part(Poly(hexagon), (176, 98, 250), bevel=0.03)
    p.flat(Poly([(0.5, 0.31), (0.67, 0.40), (0.5, 0.47), (0.33, 0.40)]), (216, 168, 255))
    p.flat(Poly([(0.33, 0.40), (0.5, 0.47), (0.5, 0.69), (0.33, 0.61)]), (150, 76, 226))
    p.shine(0.42, 0.37, 0.05, 0.02, ang=-25)
    return p.done(rotate=-12)


def snack_GoldenTruffle():
    p = Painter()
    gold = (242, 182, 46)
    p.part(Union(E(0.5, 0.58, 0.28, 0.25), E(0.34, 0.44, 0.13, 0.12), E(0.55, 0.36, 0.14, 0.13), E(0.70, 0.50, 0.13, 0.12)), gold, bevel=0.034)
    for cx, cy in ((0.42, 0.56), (0.58, 0.62), (0.50, 0.46), (0.64, 0.48), (0.38, 0.68)):
        p.flat(E(cx, cy, 0.016, 0.016), shade(gold, 0.66))
    for cx, cy, r in ((0.15, 0.24, 0.065), (0.84, 0.20, 0.055), (0.86, 0.74, 0.045)):
        p.part(sparkle(cx, cy, r), WHITE, ink=0.5, bevel=0)
    p.shine(0.42, 0.33, 0.06, 0.03, ang=-30)
    return p.done()


ICONS = {
    "icon_coin": icon_coin,
    "icon_clover": icon_clover,
    "icon_gear": icon_gear,
    "icon_lock": icon_lock,
    "icon_check": icon_check,
    "icon_magnifier": icon_magnifier,
    "icon_hammer": icon_hammer,
    "icon_shovel": icon_shovel,  # round 17: the DIG button
    "icon_paw": icon_paw,
    "icon_book": icon_book,
    "icon_chest": icon_chest,
    "icon_box": icon_box,
    "icon_rebirth": icon_rebirth,
    "icon_upgrade": icon_upgrade,
    "icon_calendar": icon_calendar,
    "icon_gift": icon_gift,
    "icon_lantern": icon_lantern,
    "icon_rope": icon_rope,
    "icon_cage": icon_cage,
    "icon_fence": icon_fence,
    "icon_hand": icon_hand,
    "icon_scroll": icon_scroll,
    "snack_Carrot": snack_Carrot,
    "snack_Berries": snack_Berries,
    "snack_BugMix": snack_BugMix,
    "snack_Steak": snack_Steak,
    "snack_CrystalCandy": snack_CrystalCandy,
    "snack_GoldenTruffle": snack_GoldenTruffle,
}


def make_all():
    return {name: fn() for name, fn in ICONS.items()}


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "--hand":
        t, ax, box = hand_tip()
        print(f"HAND_TIP = Vector2.new({t[0]:.3f}, {t[1]:.3f})  HAND_AXIS = {ax:.1f}  opaque box {tuple(round(v, 3) for v in box)}")
        sys.exit()
    out = sys.argv[1] if len(sys.argv) > 1 else "icons_sheet.png"
    icons = make_all()
    cell, cols = 150, 7
    rows = (len(icons) + cols - 1) // cols
    sheet = Image.new("RGBA", (cols * cell, rows * cell * 2), (0, 0, 0, 255))
    d = ImageDraw.Draw(sheet)
    for i, (name, img) in enumerate(icons.items()):
        x, y = (i % cols) * cell, (i // cols) * cell
        for row, bg in ((0, (40, 46, 86)), (1, (120, 200, 90))):
            yy = y + row * rows * cell
            d.rectangle([x, yy, x + cell - 1, yy + cell - 1], fill=bg + (255,))
            big = img.copy()
            big.thumbnail((112, 112))
            sheet.alpha_composite(big, (x + 19, yy + 4))
            small = img.copy()
            small.thumbnail((34, 34))
            sheet.alpha_composite(small, (x + 4, yy + cell - 38))
            d.text((x + 42, yy + cell - 16), name.split("_", 1)[1], fill=(255, 255, 255, 255))
    sheet.save(out)
    print(out, sheet.size)
