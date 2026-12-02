"""Checks the biome colour chain and draws it as one strip (WORLD_BRIEF 8.3; vault "Zone and Biome Art Direction").

Reads biome_palettes.json: a list of biomes, top to bottom, each with hex colours for
  cliffA, cliffB (the two checker shades), cap, accent, glow, and backdrop (a list of 4 to 6 bands, top first).

For every border between neighbours it prints how far apart the two biomes are in Oklab:
  lightness step, hue step and chroma step of their main colour (cliffA), and the distance between the two
  main colours. Vault thresholds (rule of thumb, note "Colour-Blind Safe Design"): 0.08 for large patches
  side by side, 0.15 for small or separated signals, 0.20 for critical reads; a lightness gap of 0.15 or more
  survives total colour blindness.
It also checks that no two biomes share an accent hue (within 25 degrees) and writes biome_chain_strip_v001.png:
one column per biome showing, top to bottom, the backdrop bands, the cap, the checker cliff, the accent and the glow.

Run:  python -I palette_check.py        Status: run 2026-11-27. Colours are picked in a colour picker, not yet
sampled under game lighting, so treat the result as a first pass.
"""

import json
import math
import os
import struct
import sys
import zlib

HERE = os.path.dirname(os.path.abspath(__file__))


def srgb_to_linear(c):
    c /= 255.0
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def rgb(hexcode):
    h = hexcode.lstrip("#")
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def oklab(hexcode):
    r, g, b = (srgb_to_linear(c) for c in rgb(hexcode))
    l = 0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b
    m = 0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b
    s = 0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b
    l, m, s = l ** (1 / 3), m ** (1 / 3), s ** (1 / 3)
    return (0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
            1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
            0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s)


def lch(hexcode):
    L, a, b = oklab(hexcode)
    return L, math.hypot(a, b), math.degrees(math.atan2(b, a)) % 360


def dist(h1, h2):
    a, b = oklab(h1), oklab(h2)
    return math.dist(a, b)


def hue_gap(a, b):
    d = abs(a - b) % 360
    return min(d, 360 - d)


def luminance(hexcode):
    r, g, b = (srgb_to_linear(c) for c in rgb(hexcode))
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def png(path, width, height, pixels):
    raw = bytearray()
    for y in range(height):
        raw.append(0)
        raw.extend(pixels[y * width * 3:(y + 1) * width * 3])

    def chunk(kind, data):
        body = kind + data
        return struct.pack(">I", len(data)) + body + struct.pack(">I", zlib.crc32(body) & 0xFFFFFFFF)

    with open(path, "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n")
        f.write(chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0)))
        f.write(chunk(b"IDAT", zlib.compress(bytes(raw), 9)))
        f.write(chunk(b"IEND", b""))


def strip(biomes, path):
    col, gap = 96, 8
    rows = [("backdrop", 120), ("cap", 20), ("cliff", 120), ("accent", 28), ("glow", 28)]
    width = len(biomes) * (col + gap) + gap
    height = sum(h for _, h in rows) + gap * 2
    px = bytearray([24, 26, 32] * (width * height))

    def fill(x0, y0, w, h, colour_at):
        for y in range(y0, y0 + h):
            for x in range(x0, x0 + w):
                i = (y * width + x) * 3
                px[i:i + 3] = bytes(colour_at(x - x0, y - y0))

    for n, b in enumerate(biomes):
        x0 = gap + n * (col + gap)
        y = gap
        bands = b["backdrop"]
        for name, h in rows:
            if name == "backdrop":
                fill(x0, y, col, h, lambda x, yy, bands=bands, h=h: rgb(bands[min(len(bands) - 1, yy * len(bands) // h)]))
            elif name == "cliff":
                fill(x0, y, col, h, lambda x, yy, b=b: rgb(b["cliffA"] if ((x // 12) + (yy // 12)) % 2 == 0 else b["cliffB"]))
            else:
                fill(x0, y, col, h, lambda x, yy, c=b[name]: rgb(c))
            y += h
    png(path, width, height, px)


def main():
    with open(os.path.join(HERE, "biome_palettes.json"), encoding="utf-8") as f:
        biomes = json.load(f)
    print(f"{'#':<3}{'biome':<20}{'main L':>7}{'chroma':>8}{'hue':>6}  {'key':<7}{'temp':<8}{'cliff luminance':>16}")
    for n, b in enumerate(biomes, 1):
        L, C, H = lch(b["cliffA"])
        key = "bright" if L >= 0.72 else ("dark" if L <= 0.45 else "mid")
        temp = "warm" if (H < 110 or H > 330) else "cool"
        darkest = min(luminance(c) for c in [b["cliffA"], b["cliffB"]])
        print(f"{n:<3}{b['name']:<20}{L:>7.2f}{C:>8.2f}{H:>6.0f}  {key:<7}{temp:<8}{darkest:>12.3f}{'  (below 0.06: the tile will be faint)' if darkest < 0.06 else ''}")
    print()
    print("Borders (upper -> lower): lightness step, hue step, chroma step, Oklab distance of the main colours; how many of the three differ clearly")
    for a, b in zip(biomes, biomes[1:]):
        La, Ca, Ha = lch(a["cliffA"])
        Lb, Cb, Hb = lch(b["cliffA"])
        dL, dH, dC = abs(La - Lb), hue_gap(Ha, Hb), abs(Ca - Cb)
        d = dist(a["cliffA"], b["cliffA"])
        strong = sum([dL >= 0.15, dH >= 45 and min(Ca, Cb) >= 0.04, dC >= 0.06])
        verdict = "ok" if strong >= 2 and d >= 0.20 else ("weak" if strong >= 1 and d >= 0.15 else "TOO CLOSE")
        print(f"  {a['name']:<18} -> {b['name']:<18} dL {dL:.2f}  dHue {dH:>3.0f}  dChroma {dC:.2f}  distance {d:.2f}  differ in {strong} of 3  {verdict}")
    print()
    print("Accent hues (no two biomes should share one; within 25 degrees counts as shared)")
    acc = [(b["name"], lch(b["accent"])[2], lch(b["accent"])[1]) for b in biomes]
    clash = 0
    for i in range(len(acc)):
        for j in range(i + 1, len(acc)):
            if hue_gap(acc[i][1], acc[j][1]) < 25 and min(acc[i][2], acc[j][2]) > 0.05:
                clash += 1
                print(f"  shared: {acc[i][0]} ({acc[i][1]:.0f}) and {acc[j][0]} ({acc[j][1]:.0f})")
    print(f"  {clash} shared accent hues")
    out = os.path.join(HERE, "biome_chain_strip_v001.png")
    strip(biomes, out)
    print("wrote", out)


if __name__ == "__main__":
    sys.exit(main())
