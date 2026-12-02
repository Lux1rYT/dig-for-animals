"""Checks the biome colour chain and draws it as one strip (WORLD_BRIEF 8.3; vault "Zone and Biome Art Direction").

v3 (after the rendered check): soft tile 0.15, and the glow rules use the measured Neon render (`glow_neon.rendered`)
when there is one. v2 (after the CP1 council review). Reads biome_palettes.json: a list of biomes, top to bottom, each with
  cliff     the wall colour (the part's own colour)
  tile      "soft" or "strong": which strength of our tile goes over it. The tile darkens every other square,
            so the checker's second shade is computed here, not picked by hand.
  cap, accent, glow, backdrop (4 to 6 bands, top first), dig {base, ore}, motif (optional: glow lines,
  cracks or specks on walls too dark for the tile alone)

Checks, each with where its number comes from:
  1. Checker step: the tile's dark square must be at least 0.06 lighter-to-darker in Oklab L than the wall
     (council: "at least 0.06 lightness"). Model: the tile multiplies the colour by (1 - darkness) in sRGB,
     soft 0.15 (0.115 before v3) and strong 0.26 (make_tile.py). A model; research/render_check_v001.md checks it on rendered pixels.
  2. Wall brightness for the tile: soft tile needs luminance >= 0.06 (vault "Environment Art Styles",
     measured); the strong tile read clearly at 0.040 in our dark-wall swatch (measured 2026-11-27), so 0.035.
  3. Floor against wall: the dig blocks must stand out from the wall, Oklab distance >= 0.10 (council: the
     floor 10 to 15 % darker or more saturated). Ore against floor: >= 0.20.
  4. Cap against wall: the cap is the brighter layer, L at least 0.05 above the wall (WORLD_BRIEF 9.1).
  5. Borders: every neighbour pair differs in brightness (dL >= 0.15, our bright/dark alternation) and in
     at least two of brightness, hue (>= 30 degrees, both chromatic) and saturation (dC >= 0.05) (vault rule:
     two of three); main colours at least 0.20 apart.
  6. Accents (council: no accent borrowed from a neighbour; vault: one accent per zone). With ten biomes and
     pink reserved, ten accents 30 degrees apart did not fit next to the neighbours' walls, so a hue family may
     come back three or more biomes later if it is clearly lighter or darker:
       neighbours: hue gap >= 30 degrees and Oklab distance >= 0.20
       two apart:  hue gap >= 25 degrees and distance >= 0.15 (vault small-signal threshold)
       any two:    distance >= 0.10
       each accent >= 0.15 from its neighbours' cap and glow, >= 0.10 from their walls, >= 0.20 from its own wall.
  7. Pink and magenta (hue 330 to 25 degrees, chroma >= 0.08) only in the first biome's wall, accent and glow
     (council; widened from 345 after the second review, which found a magenta accent passing).
 10. Glows of biomes within two places: hue gap >= 30 degrees or distance >= 0.15 (second review: cyan glows
     recurred two places apart).
  8. Warm and cool: no three warm or three cool biomes in a row (vault; neutral breaks a run).
  9. Near-duplicate walls: within two positions, main hues >= 25 degrees apart unless dL >= 0.30.

Run:  python -I palette_check.py         Status: v3 run 2026-11-27. Colours are picked in a colour picker and checked
here as a model; research/render_check_v001.md checks them on rendered pixels.
"""

import json
import math
import os
import struct
import sys
import zlib

HERE = os.path.dirname(os.path.abspath(__file__))
TILE = {"soft": 0.15, "strong": 0.26}  # soft was 0.115 until the rendered check (make_tile.py v002)
LUM_MIN = {"soft": 0.06, "strong": 0.035}


def rgb(hexcode):
    h = hexcode.lstrip("#")
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def hexof(c):
    return "#%02X%02X%02X" % tuple(max(0, min(255, round(v))) for v in c)


def lin(c):
    c /= 255.0
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def luminance(hexcode):
    r, g, b = (lin(c) for c in rgb(hexcode))
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def oklab(hexcode):
    r, g, b = (lin(c) for c in rgb(hexcode))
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
    return math.dist(oklab(h1), oklab(h2))


def hue_gap(a, b):
    d = abs(a - b) % 360
    return min(d, 360 - d)


def scaled(hexcode, k):
    """The colour times k in sRGB: a Neon part colour (v3)."""
    return hexof(tuple(round(v * k) for v in rgb(hexcode)))


def seen_glow(b):
    """What a glow looks like on screen: the measured Neon render when there is one, else the colour itself (v3)."""
    return (b.get("glow_neon") or {}).get("rendered", b["glow"])


def tiled(hexcode, tile):
    k = 1 - TILE[tile]
    return hexof(tuple(c * k for c in rgb(hexcode)))


def temperature(hexcode):
    _, C, H = lch(hexcode)
    if C < 0.035:
        return "neutral"
    return "warm" if (H >= 330 or H < 115) else "cool"


def key(L):
    return "bright" if L >= 0.72 else ("dark" if L <= 0.45 else "mid")


def check(biomes):
    problems = []
    lines = []
    w = lines.append
    w(f"{'#':<3}{'biome':<18}{'wall':>8} {'L':>5} {'C':>5} {'hue':>4}  {'key':<6} {'temp':<7} {'tile':<6} {'step':>5} {'lum':>6} {'floor':>6} {'ore':>5} {'cap+':>5}")
    for n, b in enumerate(biomes, 1):
        L, C, H = lch(b["cliff"])
        second = tiled(b["cliff"], b["tile"])
        step = L - lch(second)[0]
        lum = luminance(b["cliff"])
        fl = dist(b["dig"]["base"], b["cliff"])
        ore = dist(b["dig"]["ore"], b["dig"]["base"])
        capup = lch(b["cap"])[0] - L
        b["_second"] = second
        w(f"{n:<3}{b['name']:<18}{b['cliff']:>8} {L:>5.2f} {C:>5.2f} {H:>4.0f}  {key(L):<6} {temperature(b['cliff']):<7} {b['tile']:<6} {step:>5.3f} {lum:>6.3f} {fl:>6.2f} {ore:>5.2f} {capup:>+5.2f}")
        if step < 0.06:
            problems.append(f"{b['name']}: checker step {step:.3f} < 0.06 (tile {b['tile']})")
        if lum < LUM_MIN[b["tile"]]:
            problems.append(f"{b['name']}: wall luminance {lum:.3f} below {LUM_MIN[b['tile']]} for the {b['tile']} tile" + (f" (motif: {b['motif']})" if b.get("motif") else ""))
        if fl < 0.10:
            problems.append(f"{b['name']}: floor only {fl:.2f} from the wall (needs 0.10)")
        if ore < 0.20:
            problems.append(f"{b['name']}: ore only {ore:.2f} from the floor (needs 0.20)")
        if capup < 0.05:
            problems.append(f"{b['name']}: cap only {capup:+.2f} lighter than the wall (needs +0.05)")
    w("")
    w("Borders (upper -> lower): dL, hue gap, chroma step, distance of the walls; how many of the three differ")
    for a, b in zip(biomes, biomes[1:]):
        La, Ca, Ha = lch(a["cliff"])
        Lb, Cb, Hb = lch(b["cliff"])
        dL, dH, dC = abs(La - Lb), hue_gap(Ha, Hb), abs(Ca - Cb)
        d = dist(a["cliff"], b["cliff"])
        n = sum([dL >= 0.15, dH >= 30 and min(Ca, Cb) >= 0.04, dC >= 0.05])
        ok = dL >= 0.15 and n >= 2 and d >= 0.20
        w(f"  {a['name']:<16} -> {b['name']:<16} dL {dL:.2f}  hue {dH:>3.0f}  dC {dC:.2f}  dist {d:.2f}  {n} of 3  {'ok' if ok else 'FAIL'}")
        if not ok:
            problems.append(f"border {a['name']} -> {b['name']}: dL {dL:.2f}, {n} of 3, distance {d:.2f}")
    w("")
    w("Accents: hue; the nearest accent by hue within two places; distance to neighbours' colours and own wall")
    for i, b in enumerate(biomes):
        L, C, H = lch(b["accent"])
        near = []
        for j, o in enumerate(biomes):
            if j == i:
                continue
            gap, d = hue_gap(H, lch(o["accent"])[2]), dist(b["accent"], o["accent"])
            sep = abs(i - j)
            if sep == 1 and (gap < 30 or d < 0.20):
                problems.append(f"accent {b['name']} vs neighbour {o['name']}: hue gap {gap:.0f}, distance {d:.2f} (needs 30 and 0.20)")
            elif sep == 2 and (gap < 25 or d < 0.15):
                problems.append(f"accent {b['name']} vs {o['name']} (two apart): hue gap {gap:.0f}, distance {d:.2f} (needs 25 and 0.15)")
            elif sep >= 3 and d < 0.10 and i < j:
                problems.append(f"accent {b['name']} vs {o['name']}: distance {d:.2f} (needs 0.10)")
            if sep <= 2:
                near.append((gap, o["name"]))
        neigh = []
        for j in (i - 1, i + 1):
            if 0 <= j < len(biomes):
                for role, need in (("cliff", 0.10), ("cap", 0.15), ("glow", 0.15)):
                    other = seen_glow(biomes[j]) if role == "glow" else biomes[j][role]
                    neigh.append((dist(b["accent"], other) - need, dist(b["accent"], other), f"{biomes[j]['name']} {role}"))
        worst = min(neigh) if neigh else (9, 9, "-")
        own = dist(b["accent"], b["cliff"])
        n0 = min(near) if near else (999, "-")
        w(f"  {b['name']:<16} {b['accent']}  hue {H:>4.0f}  nearest within two {n0[0]:>3.0f} ({n0[1]})  tightest neighbour colour {worst[1]:.2f} ({worst[2]})  own wall {own:.2f}")
        if worst[0] < 0:
            problems.append(f"accent {b['name']} only {worst[1]:.2f} from {worst[2]}")
        if own < 0.20:
            problems.append(f"accent {b['name']} only {own:.2f} from its own wall (needs 0.20)")
    w("")
    for i, b in enumerate(biomes):
        if i == 0:
            continue
        for role in ("cliff", "accent", "glow"):
            colour = seen_glow(b) if role == "glow" else b[role]
            L, C, H = lch(colour)
            if C >= 0.08 and (H >= 330 or H <= 25):
                problems.append(f"pink in {b['name']} {role} ({colour}, hue {H:.0f}): pink belongs to the first biome")
    for i in range(len(biomes)):
        for j in range(i + 1, min(len(biomes), i + 3)):
            gi, gj = seen_glow(biomes[i]), seen_glow(biomes[j])
            Li, Ci, Hi = lch(gi)
            Lj, Cj, Hj = lch(gj)
            gap = hue_gap(Hi, Hj) if min(Ci, Cj) >= 0.05 else 180
            if gap < 30 and dist(gi, gj) < 0.15:
                problems.append(f"glows too alike: {biomes[i]['name']} {gi} and {biomes[j]['name']} {gj} (hue gap {gap:.0f}, distance {dist(gi, gj):.2f})")
    temps = [temperature(b["cliff"]) for b in biomes]
    w("Temperatures: " + " ".join(f"{b['name'].split()[0]}={t}" for b, t in zip(biomes, temps)))
    for i in range(len(temps) - 2):
        if temps[i] == temps[i + 1] == temps[i + 2] != "neutral":
            problems.append(f"three {temps[i]} biomes in a row: {biomes[i]['name']}, {biomes[i + 1]['name']}, {biomes[i + 2]['name']}")
    for i in range(len(biomes)):
        for j in range(i + 1, min(len(biomes), i + 3)):
            Li, Ci, Hi = lch(biomes[i]["cliff"])
            Lj, Cj, Hj = lch(biomes[j]["cliff"])
            if min(Ci, Cj) >= 0.04 and hue_gap(Hi, Hj) < 25 and abs(Li - Lj) < 0.30:
                problems.append(f"near-duplicate walls: {biomes[i]['name']} and {biomes[j]['name']} (hue gap {hue_gap(Hi, Hj):.0f}, dL {abs(Li - Lj):.2f})")
    w("")
    w(f"{len(problems)} problem(s)")
    for p in problems:
        w("  - " + p)
    return lines, problems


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
    rows = [("backdrop", 110), ("cap", 18), ("cliff", 110), ("floor", 34), ("accent", 24), ("glow", 24)]
    width = len(biomes) * (col + gap) + gap
    height = sum(h for _, h in rows) + gap * 2
    px = bytearray([24, 26, 32] * (width * height))

    def fill(x0, y0, wdt, hgt, colour_at):
        for y in range(y0, y0 + hgt):
            for x in range(x0, x0 + wdt):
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
                fill(x0, y, col, h, lambda x, yy, b=b: rgb(b["cliff"] if ((x // 12) + (yy // 12)) % 2 == 0 else b["_second"]))
            elif name == "floor":
                fill(x0, y, col, h, lambda x, yy, b=b: rgb(b["dig"]["ore"] if (34 <= x < 48 and 10 <= yy < 24) else b["dig"]["base"]))
            else:
                fill(x0, y, col, h, lambda x, yy, c=b[name]: rgb(c))
            y += h
    png(path, width, height, px)


def main():
    src = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "biome_palettes.json")
    out = sys.argv[2] if len(sys.argv) > 2 else os.path.join(HERE, "biome_chain_strip_v002.png")
    with open(src, encoding="utf-8") as f:
        biomes = json.load(f)
    lines, problems = check(biomes)
    print("\n".join(lines))
    strip(biomes, out)
    print("wrote", out)
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
