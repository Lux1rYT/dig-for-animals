"""Dig for Animals: the dig-site GUI art (round 13, 2026-12-02). Our own art, all drawn in this file.

Max asked for GUIs that look more "dig": a slice of ground round every panel, decor round it and
more life. His references (two shop videos, a rebirth panel, biome index banners) gave the
conventions only: themed decor that hugs the panel, a burst on open, a banner per biome with
silhouette cards. Nothing here is traced or copied; the colours of the ten biome banners come from
our own world palettes (art/world/biome_palettes.json).

make_all() returns key -> PIL image:
  soil            tileable 128 px: pebbles and specks on a see-through ground, laid over a soil gradient
  wood            tileable 256 x 64: wood grain on a see-through ground, laid over a plank gradient
  turf            192 x 56 strip that tiles left to right: grass with an ink edge, the top of every panel
  decor_*         small decor for the atlas: tufts, a flower, a mushroom, five gems, a sparkle, dirt
                  clods, a dirt pile, two rocks, a fossil bone, roots for the screen corners
  banner_<Biome>  320 x 90 pixel-art cross-sections of the ten biomes: sky, surface, soil layers,
                  burrows (one with eyes in the dark); drawn crisp, shown with ResampleMode Pixelated

Run through make_ui_textures.py (it imports this module), not on its own.
"""
from __future__ import annotations

import json
import math
import os
import random

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageOps

HERE = os.path.dirname(os.path.abspath(__file__))
ART = os.path.dirname(HERE)
PALETTES = os.path.join(ART, "world", "biome_palettes.json")

INK = (34, 22, 30)

# the ten biomes in world order (Theme.Biomes ids); since bible v003 (2026-12-02) all ten have real palettes
BIOME_IDS = [
    "BlossomValley", "CrystalFalls", "WaferCliffs", "GlowCircuit", "SudsySprings",
    "EmberCore", "UpsideOutback", "StarSide", "CheddarMoon", "VoidIsles",
]
BIOME_KIND = ["blossom", "crystal", "wafer", "circuit", "suds", "ember", "upside", "stars", "cheese", "void"]


# ---------------------------------------------------------------- helpers

def hexrgb(h: str):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def shade(c, k):
    return tuple(max(0, min(255, int(int(v) * k))) for v in c[:3])


def mix(a, b, t):
    return tuple(max(0, min(255, int(int(a[i]) + (int(b[i]) - int(a[i])) * t))) for i in range(3))


def outlined(img: Image.Image, px: float, color=INK) -> Image.Image:
    """Puts an even ink outline round everything drawn on img (by growing its alpha)."""
    a = img.getchannel("A")
    mask = a.point(lambda v: 255 if v > 90 else 0)
    size = int(round(px)) * 2 + 1
    grown = mask.filter(ImageFilter.MaxFilter(size))
    # round the grown edge a little
    grown = grown.filter(ImageFilter.GaussianBlur(px * 0.18)).point(lambda v: 255 if v > 110 else 0)
    ink = Image.new("RGBA", img.size, color + (0,))
    ink.putalpha(grown)
    ink.alpha_composite(img)
    return ink


def ss(size, draw_fn, factor=4, outline=0.0):
    """Draws at factor x, adds the outline at that size, then scales down (anti-aliasing)."""
    w, h = size
    big = Image.new("RGBA", (w * factor, h * factor), (0, 0, 0, 0))
    draw_fn(big, factor)
    if outline > 0:
        big = outlined(big, outline * factor)
    return big.resize((w, h), Image.LANCZOS)


def clip_to(layer: Image.Image, mask_src: Image.Image) -> Image.Image:
    """Keeps layer only where mask_src is drawn."""
    a = np.asarray(layer).copy()
    m = np.asarray(mask_src.getchannel("A")).astype(np.float32) / 255
    a[..., 3] = (a[..., 3].astype(np.float32) * m).astype(np.uint8)
    return Image.fromarray(a, "RGBA")


# ---------------------------------------------------------------- tiling textures

def make_soil(size=128, seed=3):
    """Pebbles and specks, see-through between them; wraps on all four edges."""
    rnd = random.Random(seed)
    f = 4
    S = size * f
    big = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(big)
    offs = [(ox, oy) for ox in (-S, 0, S) for oy in (-S, 0, S)]
    for _ in range(240):
        x, y = rnd.uniform(0, S), rnd.uniform(0, S)
        r = rnd.uniform(0.9, 2.3) * f
        dark = rnd.random() < 0.62
        col = (38, 22, 14, rnd.randint(70, 130)) if dark else (226, 182, 128, rnd.randint(50, 100))
        for ox, oy in offs:
            d.ellipse([x + ox - r, y + oy - r, x + ox + r, y + oy + r], fill=col)
    for _ in range(5):
        cx, cy = rnd.uniform(0, S), rnd.uniform(0, S)
        rx = rnd.uniform(3.5, 10) * f
        ry = rx * rnd.uniform(0.58, 0.82)
        base = rnd.choice([(152, 138, 122), (128, 116, 106), (178, 162, 140), (146, 112, 86)])
        lit = shade(base, 1.2)
        for ox, oy in offs:
            px, py = cx + ox, cy + oy
            if -3 * rx < px < S + 3 * rx and -3 * ry < py < S + 3 * ry:
                e = 1.6 * f
                d.ellipse([px - rx - e, py - ry - e, px + rx + e, py + ry + e], fill=INK + (170,))
                d.ellipse([px - rx, py - ry, px + rx, py + ry], fill=base + (255,))
                d.ellipse([px - rx * 0.78, py - ry * 0.82, px + rx * 0.3, py + ry * 0.02], fill=lit + (255,))
                d.ellipse([px - rx * 0.5, py - ry * 0.62, px - rx * 0.12, py - ry * 0.34], fill=(255, 255, 255, 140))
    return big.resize((size, size), Image.LANCZOS)


def make_wood(w=256, h=64, seed=5):
    """Grain lines and two knots, see-through between; wraps on all four edges."""
    rnd = random.Random(seed)
    f = 4
    W, H = w * f, h * f
    big = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(big)
    for _ in range(11):
        y0 = rnd.uniform(0, H)
        amp = rnd.uniform(1.0, 3.2) * f
        waves = rnd.choice([1, 2, 3])
        phase = rnd.uniform(0, math.tau)
        width = int(rnd.uniform(1.0, 2.4) * f)
        light = rnd.random() < 0.25
        col = (255, 236, 200, rnd.randint(40, 70)) if light else (96, 52, 24, rnd.randint(55, 105))
        pts = [(x, y0 + math.sin(phase + waves * math.tau * x / W) * amp) for x in np.linspace(0, W, 96)]
        for oy in (-H, 0, H):
            d.line([(x, y + oy) for x, y in pts], fill=col, width=width)
    for _ in range(2):
        kx, ky = rnd.uniform(0, W), rnd.uniform(0, H)
        for ox in (-W, 0, W):
            for oy in (-H, 0, H):
                for i, (rx, a) in enumerate([(7, 120), (4.6, 90), (2.4, 150)]):
                    r = rx * f
                    d.ellipse([kx + ox - r * 1.6, ky + oy - r, kx + ox + r * 1.6, ky + oy + r], outline=(90, 46, 20, a), width=int(1.4 * f))
    return big.resize((w, h), Image.LANCZOS)


def make_turf(w=192, h=56, seed=8):
    """Grass along a panel's top edge: blades above, drips below, ink round it all. Tiles in x."""
    rnd = random.Random(seed)
    f = 4
    W, H = w * f, h * f
    canvas_w = W * 3
    shape = Image.new("RGBA", (canvas_w, H), (0, 0, 0, 0))
    ds = ImageDraw.Draw(shape)
    mid, lit, dark, tip = (98, 184, 58), (150, 224, 88), (58, 136, 44), (188, 242, 112)
    top, low = 17 * f, 37 * f
    blades = []
    x = 0.0
    while x < W:
        blades.append((x, rnd.uniform(5, 15) * f, rnd.uniform(-0.35, 0.35), rnd.uniform(4.0, 7.0) * f))
        x += rnd.uniform(6, 13) * f
    drips = []
    x = rnd.uniform(0, 10) * f
    while x < W - 6 * f:
        drips.append((x, rnd.uniform(7, 16) * f, rnd.uniform(4, 12) * f))
        x += rnd.uniform(14, 30) * f
    for k in range(3):
        o = k * W
        ds.rectangle([o, top, o + W, low], fill=mid + (255,))
        for bx, bh, lean, bw in blades:
            tipx = o + bx + lean * bh
            ds.polygon([(o + bx - bw / 2, top + 3 * f), (tipx, top - bh), (o + bx + bw / 2, top + 3 * f)], fill=mid + (255,))
        for dx, dw, dd in drips:
            ds.rounded_rectangle([o + dx, low - 4 * f, o + dx + dw, low + dd], radius=dw / 2, fill=mid + (255,))
    # shading, kept inside the shape
    sh = Image.new("RGBA", (canvas_w, H), (0, 0, 0, 0))
    dsh = ImageDraw.Draw(sh)
    for k in range(3):
        o = k * W
        dsh.rectangle([o, low - 7 * f, o + W, H], fill=dark + (255,))
        for dx, dw, dd in drips:
            dsh.rounded_rectangle([o + dx + dw * 0.45, low - 4 * f, o + dx + dw, low + dd], radius=dw / 2, fill=shade(dark, 0.85) + (255,))
        dsh.rectangle([o, top, o + W, top + 4 * f], fill=lit + (255,))
        for bx, bh, lean, bw in blades:
            tipx = o + bx + lean * bh
            dsh.polygon([(o + bx - bw / 2, top + 3 * f), (tipx, top - bh), (o + bx, top + 3 * f)], fill=lit + (255,))
            dsh.ellipse([tipx - 1.2 * f, top - bh, tipx + 1.2 * f, top - bh + 3 * f], fill=tip + (255,))
    # specks of soil showing through the lower grass
    for _ in range(30):
        sx, sy = rnd.uniform(0, W), rnd.uniform(low - 5 * f, low + 2 * f)
        for k in range(3):
            dsh.ellipse([k * W + sx - 1.4 * f, sy - 1.0 * f, k * W + sx + 1.4 * f, sy + 1.0 * f], fill=(46, 104, 36, 255))
    body = shape.copy()
    body.alpha_composite(clip_to(sh, shape))
    full = outlined(body, 2.6 * f)
    tile = full.crop((W, 0, 2 * W, H))
    return tile.resize((w, h), Image.LANCZOS)


def make_grass_blades(w=128, h=40, seed=11):
    """Round 18: grass blades only, growing up out of the tile's bottom edge (no outline along that edge: the blades
    stand on a button's green band). Tiles left to right. Max: the old strip ran straight past the rounded corners."""
    rnd = random.Random(seed)
    f = 4
    W, H = w * f, h * f
    shape = Image.new("RGBA", (W * 3, H + 12 * f), (0, 0, 0, 0))
    ds = ImageDraw.Draw(shape)
    mid, lit, tip = (98, 184, 58), (150, 224, 88), (188, 242, 112)
    blades = []
    x = 0.0
    while x < W:
        blades.append((x, rnd.uniform(0.4, 0.92) * H, rnd.uniform(-0.28, 0.28), rnd.uniform(7.0, 10.0) * f))
        x += rnd.uniform(4.5, 7.5) * f
    base = H + 12 * f  # the blades run on below the tile, so the cut edge has no outline
    for k in range(3):
        o = k * W
        for bx, bh, lean, bw in blades:
            tipx = o + bx + lean * bh
            ds.polygon([(o + bx - bw / 2, base), (tipx, H - bh), (o + bx + bw / 2, base)], fill=mid + (255,))
    lights = Image.new("RGBA", shape.size, (0, 0, 0, 0))
    dl = ImageDraw.Draw(lights)
    for k in range(3):
        o = k * W
        for bx, bh, lean, bw in blades:
            tipx = o + bx + lean * bh
            dl.polygon([(o + bx - bw / 2, base), (tipx, H - bh), (o + bx, base)], fill=lit + (255,))
            dl.ellipse([tipx - 1.2 * f, H - bh, tipx + 1.2 * f, H - bh + 3 * f], fill=tip + (255,))
    body = shape.copy()
    body.alpha_composite(clip_to(lights, shape))
    full = outlined(body, 2.6 * f)
    tile = full.crop((W, 0, 2 * W, H))
    return tile.resize((w, h), Image.LANCZOS)


def make_grass_drips(w=128, h=32, seed=12):
    """Round 18: drips of grass hanging from the tile's top edge (no outline along it: they hang from a green band).
    Tiles left to right."""
    rnd = random.Random(seed)
    f = 4
    W, H = w * f, h * f
    top = -10 * f
    shape = Image.new("RGBA", (W * 3, H), (0, 0, 0, 0))
    ds = ImageDraw.Draw(shape)
    mid, dark = (98, 184, 58), (58, 136, 44)
    drips = []
    x = rnd.uniform(4, 12) * f
    while x < W - 8 * f:
        drips.append((x, rnd.uniform(8, 15) * f, rnd.uniform(7, 19) * f))
        x += rnd.uniform(18, 34) * f
    for k in range(3):
        o = k * W
        for dx, dw, dd in drips:
            ds.rounded_rectangle([o + dx, top, o + dx + dw, dd], radius=dw / 2, fill=dark + (255,))
    shading = Image.new("RGBA", shape.size, (0, 0, 0, 0))
    dsh = ImageDraw.Draw(shading)
    for k in range(3):
        o = k * W
        for dx, dw, dd in drips:
            dsh.rounded_rectangle([o + dx, top, o + dx + dw * 0.5, dd - 2 * f], radius=dw / 4, fill=mid + (255,))
    body = shape.copy()
    body.alpha_composite(clip_to(shading, shape))
    full = outlined(body, 2.6 * f)
    # the top edge: drips hang from it, so no outline there
    full = full.crop((W, 0, 2 * W, H))
    a = np.asarray(full).copy()
    a[: int(2.8 * f)] = np.where(a[: int(2.8 * f), :, 3:4] > 0, np.array([*dark, 255], np.uint8), a[: int(2.8 * f)])
    return Image.fromarray(a, "RGBA").resize((w, h), Image.LANCZOS)


# ---------------------------------------------------------------- decor

def _blade(d, base, tip, width, fill):
    bx, by = base
    tx, ty = tip
    nx, ny = (ty - by), -(tx - bx)
    ln = math.hypot(nx, ny) or 1
    nx, ny = nx / ln * width / 2, ny / ln * width / 2
    mx, my = (bx + tx) / 2 + nx * 0.2, (by + ty) / 2 + ny * 0.2
    d.polygon([(bx - nx, by - ny), (mx - nx * 0.45, my - ny * 0.45), (tx, ty), (mx + nx * 0.45, my + ny * 0.45), (bx + nx, by + ny)], fill=fill)


def make_tuft(seed, size=128):
    rnd = random.Random(seed)

    def draw(img, f):
        d = ImageDraw.Draw(img)
        S = size * f
        base_y = S * 0.9
        n = rnd.randint(5, 7)
        for i in range(n):
            t = (i - (n - 1) / 2) / ((n - 1) / 2)
            ang = t * rnd.uniform(0.45, 0.7) + rnd.uniform(-0.08, 0.08)
            ln = S * rnd.uniform(0.48, 0.78) * (1 - abs(t) * 0.35)
            bx = S / 2 + t * S * 0.16
            tip = (bx + math.sin(ang) * ln, base_y - math.cos(ang) * ln)
            w = S * rnd.uniform(0.1, 0.14)
            _blade(d, (bx, base_y), tip, w, (96, 180, 58, 255))
            # lit half
            _blade(d, (bx - w * 0.18, base_y), (tip[0] - w * 0.05, tip[1]), w * 0.55, (150, 224, 88, 255))
        d.ellipse([S * 0.3, base_y - S * 0.06, S * 0.7, base_y + S * 0.05], fill=(70, 150, 48, 255))
    return ss((size, size), draw, outline=5.5)


def make_flower(size=128):
    def draw(img, f):
        d = ImageDraw.Draw(img)
        S = size * f
        d.line([(S * 0.5, S * 0.95), (S * 0.47, S * 0.62), (S * 0.52, S * 0.42)], fill=(76, 158, 52, 255), width=int(S * 0.07), joint="curve")
        d.ellipse([S * 0.5, S * 0.66, S * 0.74, S * 0.78], fill=(110, 196, 66, 255))
        d.ellipse([S * 0.26, S * 0.72, S * 0.48, S * 0.83], fill=(96, 180, 58, 255))
        cx, cy, r = S * 0.52, S * 0.33, S * 0.13
        for k in range(5):
            a = -math.pi / 2 + k * math.tau / 5
            px, py = cx + math.cos(a) * r * 1.25, cy + math.sin(a) * r * 1.25
            d.ellipse([px - r, py - r, px + r, py + r], fill=(255, 150, 196, 255))
            d.ellipse([px - r * 0.62, py - r * 0.75, px + r * 0.2, py - r * 0.05], fill=(255, 208, 228, 255))
        d.ellipse([cx - r * 0.75, cy - r * 0.75, cx + r * 0.75, cy + r * 0.75], fill=(255, 206, 64, 255))
        d.ellipse([cx - r * 0.45, cy - r * 0.5, cx - r * 0.05, cy - r * 0.1], fill=(255, 246, 200, 255))
    return ss((size, size), draw, outline=5.5)


def make_mushroom(size=128):
    def draw(img, f):
        d = ImageDraw.Draw(img)
        S = size * f
        d.rounded_rectangle([S * 0.38, S * 0.5, S * 0.62, S * 0.94], radius=S * 0.09, fill=(242, 228, 198, 255))
        d.rounded_rectangle([S * 0.52, S * 0.52, S * 0.62, S * 0.94], radius=S * 0.05, fill=(214, 194, 158, 255))
        d.pieslice([S * 0.12, S * 0.16, S * 0.88, S * 0.86], 180, 360, fill=(226, 62, 54, 255))
        d.chord([S * 0.12, S * 0.44, S * 0.88, S * 0.6], 0, 180, fill=(176, 40, 40, 255))
        d.pieslice([S * 0.2, S * 0.2, S * 0.7, S * 0.7], 200, 280, fill=(250, 110, 96, 255))
        for sx, sy, sr in [(0.36, 0.3, 0.07), (0.6, 0.27, 0.055), (0.73, 0.43, 0.05), (0.27, 0.45, 0.045)]:
            d.ellipse([S * (sx - sr), S * (sy - sr), S * (sx + sr), S * (sy + sr)], fill=(255, 248, 236, 255))
    return ss((size, size), draw, outline=5.5)


GEMS = {
    "blue": (84, 168, 255),
    "green": (84, 222, 134),
    "purple": (182, 114, 255),
    "gold": (255, 204, 64),
    "red": (255, 92, 112),
}


def make_gem(color, size=128):
    def draw(img, f):
        d = ImageDraw.Draw(img)
        S = size * f
        top, ul, ll, bot, lr, ur = (S * 0.5, S * 0.08), (S * 0.2, S * 0.34), (S * 0.28, S * 0.74), (S * 0.5, S * 0.94), (S * 0.72, S * 0.74), (S * 0.8, S * 0.34)
        c1 = (S * 0.5, S * 0.42)
        d.polygon([top, ul, ll, bot, lr, ur], fill=color + (255,))
        d.polygon([top, ul, c1], fill=mix(color, (255, 255, 255), 0.55) + (255,))
        d.polygon([top, ur, c1], fill=mix(color, (255, 255, 255), 0.25) + (255,))
        d.polygon([ul, ll, c1], fill=mix(color, (255, 255, 255), 0.12) + (255,))
        d.polygon([ur, lr, c1], fill=shade(color, 0.78) + (255,))
        d.polygon([ll, bot, c1], fill=shade(color, 0.9) + (255,))
        d.polygon([lr, bot, c1], fill=shade(color, 0.62) + (255,))
        # specular streak along the lit edge and a glint at the tip
        d.polygon([(S * 0.46, S * 0.14), (S * 0.25, S * 0.35), (S * 0.3, S * 0.37), (S * 0.47, S * 0.2)], fill=(255, 255, 255, 230))
        d.ellipse([S * 0.44, S * 0.1, S * 0.54, S * 0.2], fill=(255, 255, 255, 255))
    return ss((size, size), draw, outline=6)


def make_sparkle(size=64):
    def draw(img, f):
        d = ImageDraw.Draw(img)
        S = size * f
        c = S / 2
        for ang, ln, w in [(0, 0.48, 0.09), (math.pi / 2, 0.48, 0.09), (math.pi / 4, 0.26, 0.06), (-math.pi / 4, 0.26, 0.06)]:
            for sgn in (1, -1):
                dx, dy = math.cos(ang) * S * ln * sgn, math.sin(ang) * S * ln * sgn
                nx, ny = -math.sin(ang) * S * w, math.cos(ang) * S * w
                d.polygon([(c + nx, c + ny), (c + dx, c + dy), (c - nx, c - ny)], fill=(255, 255, 255, 255))
        d.ellipse([c - S * 0.1, c - S * 0.1, c + S * 0.1, c + S * 0.1], fill=(255, 255, 255, 255))
    img = ss((size, size), draw)
    glow = img.filter(ImageFilter.GaussianBlur(3))
    out = Image.new("RGBA", img.size, (0, 0, 0, 0))
    out.alpha_composite(glow)
    out.alpha_composite(img)
    return out


def _blob_points(cx, cy, rx, ry, seed, n=8, jag=0.22):
    rnd = random.Random(seed)
    pts = []
    for i in range(n):
        a = math.tau * i / n + rnd.uniform(-0.2, 0.2)
        r = rnd.uniform(1 - jag, 1.0)
        pts.append((cx + math.cos(a) * rx * r, cy + math.sin(a) * ry * r))
    return pts


def make_clod(seed, size=128, color=(124, 80, 50)):
    def draw(img, f):
        d = ImageDraw.Draw(img)
        S = size * f
        pts = _blob_points(S / 2, S / 2, S * 0.36, S * 0.3, seed)
        d.polygon(pts, fill=color + (255,))
        lit = _blob_points(S * 0.44, S * 0.42, S * 0.24, S * 0.17, seed + 1, jag=0.15)
        d.polygon(lit, fill=shade(color, 1.28) + (255,))
        rnd = random.Random(seed + 9)
        for _ in range(6):
            x, y, r = rnd.uniform(0.3, 0.7) * S, rnd.uniform(0.35, 0.68) * S, rnd.uniform(0.018, 0.035) * S
            d.ellipse([x - r, y - r, x + r, y + r], fill=shade(color, 0.7) + (255,))
        d.ellipse([S * 0.33, S * 0.3, S * 0.43, S * 0.37], fill=(255, 236, 206, 200))
    img = ss((size, size), draw, outline=7)
    # a darker underside, kept inside the clod
    sh = Image.new("RGBA", img.size, (0, 0, 0, 0))
    ImageDraw.Draw(sh).rectangle([0, int(size * 0.6), size, size], fill=(0, 0, 0, 60))
    img.alpha_composite(clip_to(sh, img))
    return img


def make_pile(w=128, h=64, seed=12):
    """A mound of dug-up dirt (a shovel stands in it), pebbles in it, ink round it."""
    rnd = random.Random(seed)

    def draw(img, f):
        d = ImageDraw.Draw(img)
        W, H = w * f, h * f
        pts = [(W * 0.03, H * 0.95)]
        for i in range(17):
            t = i / 16
            x = W * (0.05 + 0.9 * t)
            y = H * (0.95 - 0.78 * math.sin(math.pi * t) ** 0.8) + math.sin(t * 31) * H * 0.035
            pts.append((x, y))
        pts.append((W * 0.97, H * 0.95))
        d.polygon(pts, fill=(124, 80, 50, 255))
        lit = [(x * 0.92 + W * 0.03, y + (H * 0.95 - y) * 0.35) for x, y in pts[:12]]
        d.polygon(lit + [(W * 0.6, H * 0.9), (W * 0.1, H * 0.92)], fill=(152, 102, 64, 255))
        for _ in range(9):
            x, y = rnd.uniform(0.2, 0.8) * W, rnd.uniform(0.45, 0.88) * H
            r = rnd.uniform(0.025, 0.045) * W
            d.ellipse([x - r, y - r * 0.7, x + r, y + r * 0.7], fill=rnd.choice([(160, 146, 128, 255), (96, 60, 38, 255), (186, 170, 146, 255)]))
        d.rectangle([0, H * 0.93, W, H], fill=(0, 0, 0, 0))
    return ss((w, h), draw, outline=4.5)


def make_rock(seed, size=128, color=(150, 146, 140)):
    def draw(img, f):
        d = ImageDraw.Draw(img)
        S = size * f
        pts = _blob_points(S / 2, S * 0.56, S * 0.4, S * 0.3, seed, n=9, jag=0.12)
        pts = [(x, min(y, S * 0.82)) for x, y in pts]
        d.polygon(pts, fill=color + (255,))
        top = [(x, y) for x, y in pts if y < S * 0.56]
        if len(top) >= 3:
            d.polygon(top + [(S * 0.62, S * 0.52), (S * 0.3, S * 0.55)], fill=shade(color, 1.22) + (255,))
        d.polygon([(S * 0.55, S * 0.82), (S * 0.86, S * 0.6), (S * 0.9, S * 0.78)], fill=shade(color, 0.74) + (255,))
        d.ellipse([S * 0.3, S * 0.36, S * 0.42, S * 0.43], fill=(255, 255, 255, 190))
    return ss((size, size), draw, outline=6)


def make_bone(size=128):
    def draw(img, f):
        layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
        d = ImageDraw.Draw(layer)
        S = size * f
        cream, shd = (246, 236, 210, 255), (212, 194, 156, 255)
        d.rounded_rectangle([S * 0.24, S * 0.42, S * 0.76, S * 0.58], radius=S * 0.06, fill=cream)
        for cx in (0.2, 0.8):
            for cy in (0.38, 0.62):
                d.ellipse([S * (cx - 0.1), S * (cy - 0.1), S * (cx + 0.1), S * (cy + 0.1)], fill=cream)
        d.rounded_rectangle([S * 0.24, S * 0.52, S * 0.76, S * 0.58], radius=S * 0.03, fill=shd)
        d.ellipse([S * 0.13, S * 0.3, S * 0.2, S * 0.36], fill=(255, 255, 255, 255))
        img.alpha_composite(layer.rotate(24, resample=Image.BICUBIC, center=(S / 2, S / 2)))
    return ss((size, size), draw, outline=5.5)


def make_roots(size=128, seed=21):
    """Roots creeping from a screen's top-left corner (mirrored for the right)."""
    rnd = random.Random(seed)

    def draw(img, f):
        d = ImageDraw.Draw(img)
        S = size * f

        def root(x, y, ang, ln, w, depth):
            pts = [(x, y)]
            for _ in range(9):
                ang += rnd.uniform(-0.28, 0.28)
                step = ln / 9
                x += math.cos(ang) * step
                y += math.sin(ang) * step
                pts.append((x, y))
            for i in range(len(pts) - 1):
                t = i / (len(pts) - 1)
                ww = max(1.5 * f, w * (1 - t))
                d.line([pts[i], pts[i + 1]], fill=(112, 72, 44, 255), width=int(ww))
                d.ellipse([pts[i + 1][0] - ww / 2, pts[i + 1][1] - ww / 2, pts[i + 1][0] + ww / 2, pts[i + 1][1] + ww / 2], fill=(112, 72, 44, 255))
            if depth > 0:
                for k in (3, 6):
                    bx, by = pts[k]
                    root(bx, by, ang + rnd.choice([-1, 1]) * rnd.uniform(0.5, 0.9), ln * 0.45, w * 0.5, depth - 1)

        root(-S * 0.05, S * 0.08, 0.55, S * 0.95, S * 0.09, 1)
        root(S * 0.1, -S * 0.05, 1.15, S * 0.85, S * 0.075, 1)
        root(S * 0.35, -S * 0.04, 1.35, S * 0.55, S * 0.05, 1)
    return ss((size, size), draw, outline=3)


# ---------------------------------------------------------------- biome banners (pixel art)

def _px(img, x, y, c):
    if 0 <= x < img.shape[1] and 0 <= y < img.shape[0]:
        img[y, x] = c


def _rect(img, x0, y0, x1, y1, c):
    x0, x1 = max(0, int(x0)), min(img.shape[1], int(x1))
    y0, y1 = max(0, int(y0)), min(img.shape[0], int(y1))
    if x1 > x0 and y1 > y0:
        img[y0:y1, x0:x1] = c


def _disc(img, cx, cy, r, c, ry=None):
    ry = ry or r
    for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
        for x in range(int(cx - r) - 1, int(cx + r) + 2):
            if ((x - cx) / r) ** 2 + ((y - cy) / ry) ** 2 <= 1:
                _px(img, x, y, c)


def make_banner(index: int, pal: dict, w=320, h=90, kind=None) -> Image.Image:
    # Christmas 2026: `kind` names an event's banner ("xmas"), drawn like a biome's; `index` seeds it (10 and up)
    kind = kind or BIOME_KIND[index]
    rnd = random.Random(100 + index * 7)
    img = np.zeros((h, w, 3), np.uint8)
    sky = [hexrgb(c) for c in pal["backdrop"]]
    cap, cliff, accent, glow = hexrgb(pal["cap"]), hexrgb(pal["cliff"]), hexrgb(pal["accent"]), hexrgb(pal["glow"])
    base, ore = hexrgb(pal["dig"]["base"]), hexrgb(pal["dig"]["ore"])
    # a night or space sky gets stars, a day sky clouds (300: Cheddar Moon's lifted navy space counts as dark)
    dark_sky = sum(sky[0]) < 300
    # the surface line: a gentle wave, lower on the left where the scene is
    surf = [int(27 + 2.5 * math.sin(x / 21 + index) + 1.5 * math.sin(x / 8.5 + index * 2)) for x in range(w)]
    # sky in five flat bands (pixel-art banding), the lowest stop near the ground
    for y in range(h):
        t = min(0.999, y / 30)
        c = sky[min(4, int(t * 5))]
        img[y, :] = c
    # stars or clouds
    if dark_sky:
        for _ in range(46):
            x, y = rnd.randrange(w), rnd.randrange(0, 24)
            img[y, x] = mix(sky[0], (255, 255, 255), rnd.uniform(0.45, 1))
            if rnd.random() < 0.15:
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    _px(img, x + dx, y + dy, mix(sky[1], (255, 255, 255), 0.4))
    else:
        for cx in (rnd.randint(30, 110), rnd.randint(170, 290)):
            cy = rnd.randint(5, 11)
            for k, (ox, oy, r) in enumerate([(0, 2, 5), (5, 0, 6), (11, 2, 5), (5, 3, 6)]):
                _disc(img, cx + ox, cy + oy, r, (255, 255, 255), ry=r * 0.55)
            _rect(img, cx - 4, cy + 4, cx + 16, cy + 5, mix(sky[2], (255, 255, 255), 0.5))
    # ground layers
    lower1 = [surf[x] + 9 + int(2 * math.sin(x / 13 + index)) for x in range(w)]
    lower2 = [lower1[x] + 16 + int(3 * math.sin(x / 17 + 2 * index)) for x in range(w)]
    lower3 = [lower2[x] + 18 + int(2 * math.sin(x / 11 + 3 * index)) for x in range(w)]
    deep = shade(base, 0.82)
    deeper = shade(base, 0.64)
    for x in range(w):
        s = surf[x]
        for y in range(s, h):
            if y < s + 4:
                c = cap
            elif y < lower1[x]:
                c = cliff
            elif y < lower2[x]:
                c = mix(cliff, base, 0.55)
            elif y < lower3[x]:
                c = base
            else:
                c = deep if y < lower3[x] + 10 else deeper
            img[y, x] = c
        img[s, x] = shade(cap, 1.15) if sum(cap) < 640 else cap
        img[s + 4, x] = shade(cap, 0.7)
        img[lower1[x], x] = shade(cliff, 0.78)
        img[min(h - 1, lower2[x]), x] = shade(base, 1.12)
    # dither specks and pebbles
    for _ in range(520):
        x, y = rnd.randrange(w), rnd.randrange(30, h)
        if y > surf[x] + 5:
            img[y, x] = shade(img[y, x], rnd.choice([0.82, 1.14]))
    for _ in range(26):
        x, y = rnd.randrange(w), rnd.randrange(40, h - 2)
        if y > lower1[x] + 2:
            pc = mix(img[y, x], (200, 196, 186), 0.45)
            _rect(img, x, y, x + rnd.choice([2, 3]), y + 2, pc)
            _rect(img, x, y + 2, x + 3, y + 3, shade(img[min(h - 1, y + 3), x], 0.7))
    # roots from the surface
    for _ in range(9):
        x = rnd.randrange(w)
        y = surf[x] + 5
        for _k in range(rnd.randint(5, 11)):
            _px(img, x, y, shade(cliff, 0.62))
            y += 1
            x += rnd.choice([-1, 0, 0, 1])
    # ore specks in the deep layers
    for _ in range(14):
        x, y = rnd.randrange(w), rnd.randrange(55, h - 3)
        if y > lower2[x] + 2:
            _rect(img, x, y, x + 2, y + 2, ore)
            _px(img, x, y, mix(ore, (255, 255, 255), 0.7))
            _px(img, x + 2, y + 2, shade(ore, 0.5))
    # burrows: dens with tunnels up to the surface; one has eyes in the dark
    dens = [(rnd.randint(40, 70), rnd.randint(62, 70)), (rnd.randint(105, 135), rnd.randint(52, 60)), (rnd.randint(230, 290), rnd.randint(60, 72))]
    for i, (dx, dy) in enumerate(dens):
        hole = shade(base, 0.26)
        rim = shade(base, 0.52)
        x, y = dx + rnd.randint(-6, 6), dy
        tx = dx + rnd.randint(-22, 22)
        path = []
        while y > surf[max(0, min(w - 1, x))] + 1:
            path.append((x, y))
            y -= 1
            if rnd.random() < 0.45:
                x += 1 if x < tx else -1
        for px_, py_ in path:
            _rect(img, px_ - 3, py_ - 1, px_ + 4, py_ + 1, rim)
        for px_, py_ in path:
            _rect(img, px_ - 2, py_ - 1, px_ + 3, py_ + 1, hole)
        ex = max(3, min(w - 4, x))
        _rect(img, ex - 3, surf[ex] - 1, ex + 4, surf[ex] + 2, hole)
        _rect(img, ex + 4, surf[ex] - 2, ex + 9, surf[ex], shade(cap, 0.85))  # a little dug-up mound
        _rect(img, ex + 5, surf[ex] - 3, ex + 8, surf[ex] - 2, shade(cap, 0.85))
        _disc(img, dx, dy, 12, rim, ry=7)
        _disc(img, dx, dy, 10.5, hole, ry=5.8)
        _rect(img, dx - 8, dy + 3, dx + 9, dy + 5, shade(base, 0.62))  # the den's floor, a little lit
        _rect(img, dx - 6, dy + 3, dx + 7, dy + 4, shade(base, 0.8))
        if i == 0:
            eye = glow if sum(glow) > 300 else (255, 236, 140)
            for ex2 in (dx - 3, dx + 2):
                _rect(img, ex2, dy - 1, ex2 + 2, dy + 1, eye)
                _px(img, ex2, dy - 1, (255, 255, 255))
    # the biome's own surface things (mostly on the left, where no cards cover the art)
    _props(img, kind, surf, rnd, cap, cliff, accent, glow, sky)
    out = Image.fromarray(img, "RGB").convert("RGBA")
    return out


def _props(img, kind, surf, rnd, cap, cliff, accent, glow, sky):
    h, w = img.shape[:2]
    trunk = (110, 70, 44)
    if kind == "blossom":
        for tx, size in ((16, 13), (62, 10), (104, 8)):
            s = surf[tx]
            _rect(img, tx - 1, s - 12, tx + 2, s, trunk)
            _px(img, tx + 2, s - 7, trunk)
            for ox, oy, r in ((0, -16, size), (-6, -12, size * 0.7), (6, -12, size * 0.7)):
                _disc(img, tx + ox, s + oy, r, shade(accent, 1.25) if accent[0] > 200 else (240, 140, 180), ry=r * 0.8)
            for _ in range(12):
                _px(img, tx + rnd.randint(-size, size), s - 16 + rnd.randint(-size + 2, size - 2), (255, 226, 236))
        for _ in range(30):
            x = rnd.randrange(w)
            _px(img, x, surf[x] - 1, rnd.choice([(255, 255, 255), (255, 170, 205), accent]))
    elif kind == "crystal":
        for cx, ht in ((14, 20), (26, 12), (96, 15), (112, 9)):
            s = surf[cx]
            for y in range(ht):
                half = max(1, int((ht - y) * 0.28) + 1)
                _rect(img, cx - half, s - y, cx + half, s - y + 1, mix(accent, (255, 255, 255), 0.25 if y % 3 else 0.5))
                _px(img, cx - half, s - y, mix(accent, (255, 255, 255), 0.7))
        wx = 66  # a waterfall off a rock column into a pool
        top = 7
        _rect(img, wx - 12, top, wx, surf[wx], shade(cliff, 1.25))
        _rect(img, wx - 12, top, wx - 10, surf[wx], shade(cliff, 1.5))
        _rect(img, wx - 13, top - 2, wx + 1, top, cap)
        for y in range(top, surf[wx] + 1):
            _rect(img, wx, y, wx + 5, y + 1, (190, 240, 255) if (y // 2) % 2 else (130, 210, 240))
        _rect(img, wx - 4, surf[wx], wx + 14, surf[wx] + 3, glow)
        _rect(img, wx - 2, surf[wx], wx + 12, surf[wx] + 1, mix(glow, (255, 255, 255), 0.5))
    elif kind == "wafer":
        for bx, by, bw, bh in ((6, -16, 34, 16), (32, -9, 30, 9), (126, -12, 26, 12)):
            s = surf[bx]
            _rect(img, bx, s + by, bx + bw, s, cliff)
            for yy in range(s + by, s, 4):
                _rect(img, bx, yy, bx + bw, yy + 1, shade(cliff, 0.78))
            for xx in range(bx, bx + bw, 5):
                _rect(img, xx, s + by, xx + 1, s, shade(cliff, 0.86))
            _rect(img, bx, s + by - 2, bx + bw, s + by, cap)
            _rect(img, bx, s + by - 3, bx + bw, s + by - 2, shade(cap, 0.85))
    elif kind == "circuit":
        for tx, th, tw in ((10, 22, 12), (28, 15, 9), (88, 18, 10), (160, 11, 8)):
            s = surf[tx]
            _rect(img, tx, s - th, tx + tw, s, cliff)
            _rect(img, tx, s - th, tx + 1, s, glow)
            _rect(img, tx + tw - 1, s - th, tx + tw, s, glow)
            _rect(img, tx, s - th, tx + tw, s - th + 1, glow)
            for wy in range(s - th + 3, s - 2, 4):
                for wx in range(tx + 2, tx + tw - 2, 3):
                    if rnd.random() < 0.6:
                        _px(img, wx, wy, accent)
        for x in range(w):  # glowing line along the ground
            if (x // 6) % 2 == 0:
                _px(img, x, surf[x] + 4, glow)
    elif kind == "suds":
        for _ in range(16):
            cx, cy, r = rnd.randrange(4, 200), rnd.randrange(4, 24), rnd.choice([2, 3, 3, 4, 5])
            for a in range(0, 360, 12):
                _px(img, int(cx + math.cos(math.radians(a)) * r), int(cy + math.sin(math.radians(a)) * r), (240, 255, 255))
            _px(img, cx - r // 2, cy - r // 2, (255, 255, 255))
        for px0 in (12, 70):
            s = surf[px0]
            _rect(img, px0, s - 1, px0 + 22, s + 2, (150, 230, 250))
            _rect(img, px0 + 2, s - 2, px0 + 20, s - 1, (230, 255, 255))
    elif kind == "ember":
        for lx, lw in ((14, 22), (90, 16)):
            s = surf[lx]
            _rect(img, lx, s, lx + lw, s + 3, glow)
            _rect(img, lx + 2, s, lx + lw - 2, s + 1, (255, 220, 120))
        for _ in range(7):  # glowing stepped cracks
            x, y = rnd.randrange(w), rnd.randrange(40, h - 6)
            for _k in range(rnd.randint(4, 9)):
                _px(img, x, y, accent)
                if rnd.random() < 0.5:
                    x += 1
                else:
                    y += 1
        _rect(img, 40, surf[40] - 10, 56, surf[40], shade(cliff, 1.1))
        _rect(img, 45, surf[40] - 14, 51, surf[40] - 10, shade(cliff, 1.2))
        _rect(img, 47, surf[40] - 15, 49, surf[40] - 13, glow)
    elif kind == "upside":
        for hx, hw, hh in ((20, 26, 9), (120, 20, 6), (230, 30, 8)):
            _rect(img, hx, 0, hx + hw, hh, shade(cliff, 0.85))
            for k in range(3):
                _rect(img, hx + 4 + k * 7, hh, hx + 7 + k * 7, hh + 3 + k % 2 * 2, shade(cliff, 0.7))
            _rect(img, hx, hh - 1, hx + hw, hh, cap)
        for mx, mw, mh in ((50, 24, 9),):
            s = surf[mx]
            _rect(img, mx, s - mh, mx + mw, s, mix(cliff, (230, 140, 60), 0.5))
            _rect(img, mx, s - mh, mx + mw, s - mh + 1, shade(cap, 1.0))
    elif kind == "stars":
        for sx, sy in ((30, 6), (140, 10), (250, 5)):
            _px(img, sx, sy, (255, 250, 210))
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                _px(img, sx + dx, sy + dy, accent)
        _disc(img, 290, 9, 6, (240, 236, 214))
        _disc(img, 292, 8, 6, sky[0])
        for cx in (18, 64, 112):
            s = surf[cx]
            _rect(img, cx - 5, s, cx + 6, s + 2, shade(cap, 0.75))
        for cx in (40, 90):
            s = surf[cx]
            for k in range(5):
                _rect(img, cx - k // 2, s - 5 + k, cx + 1 + k // 2, s - 4 + k, accent if k < 3 else shade(accent, 0.8))
    elif kind == "cheese":
        for _ in range(26):
            x, y = rnd.randrange(w), rnd.randrange(32, h - 3)
            if y > surf[x] + 4:
                _disc(img, x, y, rnd.choice([1.6, 2.2, 3.0]), shade(img[y, x], 0.72))
        _disc(img, 280, 10, 7, (255, 236, 150))
        for cx in (24, 70):
            s = surf[cx]
            _rect(img, cx, s - 8, cx + 14, s, (250, 206, 70))
            _rect(img, cx, s - 8, cx + 14, s - 7, (255, 236, 150))
            _disc(img, cx + 5, s - 4, 1.6, (200, 150, 40))
    elif kind == "xmas":
        _xmas_props(img, surf, rnd, cap, accent, glow)
    elif kind == "void":
        for ix, iy, iw in ((14, 6, 26), (96, 12, 18), (200, 4, 22)):
            _rect(img, ix, iy, ix + iw, iy + 3, cap)
            for k in range(4):
                _rect(img, ix + 2 + k * 2, iy + 3 + k, ix + iw - 2 - k * 2, iy + 4 + k, shade(cliff, 0.9 - k * 0.1))
        for ox in (26, 104):
            s = surf[ox]
            _rect(img, ox, s - 14, ox + 4, s, shade(cliff, 0.7))
            for k in range(0, 14, 3):
                _px(img, ox + 1 + k % 2, s - 13 + k, accent)
        for _ in range(28):
            x, y = rnd.randrange(w), rnd.randrange(30, h)
            if y > surf[x] + 5:
                _px(img, x, y, accent)


# Christmas 2026 (2026-12-18): the Index's "Christmas 2026" section banner, a snowy night over the dig site. Our own
# palette and props (pines with lights, presents, a candy cane, falling snow); drawn like the biome banners.
XMAS_PALETTE = {
    "cliff": "#7A5A48", "cap": "#F4F8FF", "accent": "#D6122A", "glow": "#FFD36A",
    "backdrop": ["#0B1433", "#122050", "#1B2E6A", "#284184", "#3B5AA0"],
    "dig": {"base": "#4A3A34", "ore": "#3FBF5A"},
}


def _xmas_props(img, surf, rnd, cap, accent, glow):
    h, w = img.shape[:2]
    snow = (244, 248, 255)
    # falling snow over the sky (fat two-pixel flakes and specks), none on the ground
    for _ in range(70):
        x, y = rnd.randrange(w), rnd.randrange(0, 27)
        if y < surf[x] - 2:
            _px(img, x, y, snow)
            if rnd.random() < 0.35:
                _px(img, x + 1, y, (210, 222, 245))
                _px(img, x, y + 1, (210, 222, 245))
    # a moon at the top right (the cards cover most of the right, its top edge shows)
    _disc(img, 300, 9, 6, (250, 244, 214))
    _disc(img, 302, 8, 5, (255, 252, 236))
    # three pines with snow on their tiers and coloured lights, left of the middle: a phone crops about 25 px off each
    # side and the Index's cards cover the right, so the props sit between x 30 and 170
    lights = [accent, glow, (90, 200, 255), (110, 220, 110)]
    for tx, ht in ((36, 18), (60, 16), (138, 19)):
        s = surf[tx]
        _rect(img, tx - 1, s - 4, tx + 2, s, (96, 62, 40))
        for k in range(3):
            top = s - 4 - ht + k * ht // 3
            half = 3 + (k + 1) * ht // 9
            for y in range(top, top + ht // 3 + 2):
                hw = max(1, int(half * (y - top + 1) / (ht // 3 + 2)))
                _rect(img, tx - hw, y, tx + hw + 1, y + 1, (34, 120, 70) if (y + tx) % 5 else (26, 96, 56))
            _rect(img, tx - half // 2, top + ht // 3, tx + half // 2 + 1, top + ht // 3 + 1, snow)  # snow on the tier's edge
            for j in range(2):
                lx = tx + rnd.randint(-half + 2, half - 2)
                _px(img, lx, top + ht // 3 - 1 - j * 2, lights[(k + j + tx) % 4])
        _px(img, tx, s - 5 - ht, glow)  # the star on top
        for dx, dy in ((1, 0), (-1, 0), (0, -1)):
            _px(img, tx + dx, s - 5 - ht + dy, glow)
    # presents in the snow, each with a ribbon
    for gx, gw, gh, gc, rc in ((74, 9, 7, accent, glow), (85, 7, 5, (60, 140, 220), snow), (152, 8, 6, (110, 200, 90), accent)):
        s = surf[gx]
        _rect(img, gx, s - gh, gx + gw, s + 1, gc)
        _rect(img, gx, s - gh, gx + gw, s - gh + 1, tuple(min(255, int(c * 1.25)) for c in gc))
        _rect(img, gx + gw // 2, s - gh, gx + gw // 2 + 1, s + 1, rc)
        _rect(img, gx, s - gh // 2, gx + gw, s - gh // 2 + 1, rc)
        _px(img, gx + gw // 2 - 1, s - gh - 1, rc)
        _px(img, gx + gw // 2 + 1, s - gh - 1, rc)
    # a candy cane stuck in the snow
    cx = 110
    s = surf[cx]
    for k, y in enumerate(range(s - 16, s + 1)):
        _rect(img, cx, y, cx + 2, y + 1, accent if (k // 2) % 2 else snow)
    for k, (dx, dy) in enumerate(((1, -17), (2, -18), (3, -18), (4, -17), (5, -16), (5, -15))):
        _rect(img, cx + dx - 1, s + dy, cx + dx + 1, s + dy + 1, accent if k % 2 else snow)
    # soft drifts on the surface
    for dx0, dw in ((24, 14), (96, 10), (160, 16)):
        s = surf[dx0]
        _rect(img, dx0, s - 2, dx0 + dw, s, cap)
        _rect(img, dx0 + 2, s - 3, dx0 + dw - 2, s - 2, cap)


def make_xmas_banner() -> Image.Image:
    return make_banner(10, XMAS_PALETTE, kind="xmas")


def load_palettes():
    with open(PALETTES, encoding="utf-8") as fh:
        return json.load(fh)


# ---------------------------------------------------------------- all of it

def make_all() -> dict:
    out = {
        "soil": make_soil(),
        "wood": make_wood(),
        "turf": make_turf(),
        "grass_blades": make_grass_blades(),
        "grass_drips": make_grass_drips(),
        "decor_tuft1": make_tuft(31),
        "decor_tuft2": make_tuft(32),
        "decor_tuft3": make_tuft(33),
        "decor_flower": make_flower(),
        "decor_mushroom": make_mushroom(),
        "decor_sparkle": make_sparkle(),
        "decor_clod1": make_clod(41),
        "decor_clod2": make_clod(42, color=(108, 70, 44)),
        "decor_clod3": make_clod(43, color=(140, 94, 58)),
        "decor_pile": make_pile(),
        "decor_rock1": make_rock(51),
        "decor_rock2": make_rock(52, color=(132, 124, 116)),
        "decor_bone": make_bone(),
        "decor_roots_l": make_roots(),
    }
    out["decor_roots_r"] = ImageOps.mirror(out["decor_roots_l"])
    for name, color in GEMS.items():
        out["decor_gem_" + name] = make_gem(color)
    for i, pal in enumerate(load_palettes()):
        out["banner_" + BIOME_IDS[i]] = make_banner(i, pal)
    out["banner_Christmas2026"] = make_xmas_banner()  # Christmas 2026: on the Christmas sheet (atlas_xmas)
    return out


if __name__ == "__main__":
    import sys

    dest = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "textures", "dig")
    os.makedirs(dest, exist_ok=True)
    for key, im in make_all().items():
        im.save(os.path.join(dest, key + ".png"))
    print("wrote", dest)
