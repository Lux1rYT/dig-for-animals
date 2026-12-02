"""Draws our own surface tile for the blocky checkered look (WORLD_BRIEF 9.2). No image library needed.

One image holds 2 x 2 checker squares. Each square carries an inset rounded-square outline with a faint
lighter panel inside it. Two versions of the same drawing:

  tile_overlay_v001.png   transparent overlay: darker squares and lines over whatever colour the part has
                          (for Texture instances)
  tile_grey_v001.png      the same drawn on light grey, opaque (for a MaterialVariant colour map, which the
                          part's colour then tints)
  tile_overlay_strong_v001.png, tile_grey_strong_v001.png
                          a stronger version (darker squares, heavier lines) for mid and dark colours, where
                          the soft one cannot be seen. Added after the CP1 council review.

Also writes the raw RGBA pixels as hex text next to the generators, so Studio can preview the exact same
pixels through an EditableImage before anything is uploaded.

v002 (2026-11-27, rendered check): the soft tile's darker squares go from 0.115 to 0.15. Sampled from Studio
captures under the hub lighting, the soft tile gave a checker step of only 0.049 to 0.058 (Oklab L) on the five
bright walls, under the 0.06 rule; the colour model had predicted 0.062 to 0.081. Files are now *_v002.png.

Run:  python -I make_tile.py            Status: run 2026-11-27; the look is a first draft for CP1.
"""

import math
import os
import struct
import sys
import zlib

SIZE = 512  # pixels; the image spans 2 squares, so 256 px per square
HERE = os.path.dirname(os.path.abspath(__file__))
HEX_DIR = os.path.join(HERE, "..", "gen", "_tiles")

# the drawing, in shares of one square
INSET = 0.105  # outline distance from the square's edge
RADIUS = 0.15  # corner radius of the outline
LINE = 0.030  # outline width
DARK_SQUARE = 0.15  # how much darker the alternate squares are (black, alpha)
LINE_ALPHA = 0.16  # the outline (black, alpha)
PANEL_ALPHA = 0.07  # the lighter panel inside the outline (white, alpha)
SHINE_ALPHA = 0.20  # a thin light line under the top edge of the outline (white, alpha)
GREY_BASE = 236  # base value of the opaque version (leaves room for the lighter panel)


def smooth(edge0, edge1, x):
    t = min(1.0, max(0.0, (x - edge0) / (edge1 - edge0)))
    return t * t * (3 - 2 * t)


def layers(px, py):
    """The layers at one pixel, bottom first: (grey value 0 or 1, alpha)."""
    cell = SIZE / 2
    cx, cy = int(px // cell), int(py // cell)
    u, v = (px + 0.5) / cell - cx - 0.5, (py + 0.5) / cell - cy - 0.5
    half = 0.5 - INSET
    qx, qy = abs(u) - (half - RADIUS), abs(v) - (half - RADIUS)
    sd = math.hypot(max(qx, 0.0), max(qy, 0.0)) + min(max(qx, qy), 0.0) - RADIUS  # < 0 inside the outline shape
    aa = 1.0 / cell
    out = []
    if (cx + cy) % 2 == 1:
        out.append((0.0, DARK_SQUARE))
    inside = 1.0 - smooth(-aa, aa, sd + LINE / 2)
    if inside > 0:
        out.append((1.0, PANEL_ALPHA * inside))
    line = 1.0 - smooth(LINE / 2 - aa, LINE / 2 + aa, abs(sd))
    if line > 0:
        out.append((0.0, LINE_ALPHA * line))
    # a light line just inside the outline, on its upper side only
    shine = (1.0 - smooth(LINE * 0.35 - aa, LINE * 0.35 + aa, abs(sd + LINE * 0.95))) * smooth(0.05, 0.30, -v)
    if shine > 0:
        out.append((1.0, SHINE_ALPHA * shine))
    return out


def pixel_overlay(px, py):
    grey, alpha = 0.0, 0.0
    for g, a in layers(px, py):
        na = a + alpha * (1 - a)
        if na > 0:
            grey = (g * a + grey * alpha * (1 - a)) / na
        alpha = na
    c = round(grey * 255)
    return c, c, c, round(alpha * 255)


def pixel_grey(px, py):
    grey = GREY_BASE / 255
    for g, a in layers(px, py):
        grey = g * a + grey * (1 - a)
    c = round(grey * 255)
    return c, c, c, 255


def png(path, pixels):
    raw = bytearray()
    for y in range(SIZE):
        raw.append(0)
        raw.extend(pixels[y * SIZE * 4:(y + 1) * SIZE * 4])

    def chunk(kind, data):
        body = kind + data
        return struct.pack(">I", len(data)) + body + struct.pack(">I", zlib.crc32(body) & 0xFFFFFFFF)

    with open(path, "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n")
        f.write(chunk(b"IHDR", struct.pack(">IIBBBBB", SIZE, SIZE, 8, 6, 0, 0, 0)))
        f.write(chunk(b"IDAT", zlib.compress(bytes(raw), 9)))
        f.write(chunk(b"IEND", b""))


STRENGTHS = {
    # name suffix: (darker squares, outline, panel, shine)
    "": (0.15, 0.16, 0.07, 0.20),  # v002: 0.115 rendered too faint on bright walls
    "_strong": (0.26, 0.34, 0.10, 0.28),
}


def main():
    global DARK_SQUARE, LINE_ALPHA, PANEL_ALPHA, SHINE_ALPHA
    os.makedirs(HEX_DIR, exist_ok=True)
    for suffix, (DARK_SQUARE, LINE_ALPHA, PANEL_ALPHA, SHINE_ALPHA) in STRENGTHS.items():
        for name, fn in (("overlay", pixel_overlay), ("grey", pixel_grey)):
            pixels = bytearray(SIZE * SIZE * 4)
            i = 0
            for y in range(SIZE):
                for x in range(SIZE):
                    pixels[i:i + 4] = bytes(fn(x, y))
                    i += 4
            png(os.path.join(HERE, f"tile_{name}{suffix}_v002.png"), pixels)
            with open(os.path.join(HEX_DIR, f"tile_{name}{suffix}_{SIZE}.hex"), "w", newline="") as f:
                f.write(pixels.hex())
            alphas = sorted(set(pixels[3::4]))
            greys = sorted(set(pixels[0::4]))
            print(f"{name}{suffix}: {SIZE}x{SIZE}, grey values {greys[0]}..{greys[-1]}, alpha values {alphas[0]}..{alphas[-1]}")


if __name__ == "__main__":
    sys.exit(main())
