"""Dig for Animals: textures and card art for the GUI (2026-12-01).

Everything written here is our own: procedural textures drawn in this file, icons drawn by
make_icons.py, rocks and a fish drawn here, and cut-outs of our own Blender renders (since round 16
the long cartoon shovels from art/shovels_long/out/renders; voxel animals from
art/out_voxel/<id>/<id>_lit_three_quarter.png until round 16; since then the accepted stud animals,
art/animals_stud/out/<id>/render/view_q34.png with its mask).
Since round 4 no placeholder from the vault icon pack is used anywhere.

Writes:
  art/ui/textures/          every image on its own (textures, icons, cards)
  art/ui/upload/            the upload pack: 8 whole textures and 4 atlas sheets (dfa_ui_*.png)
                            plus manifest.json; Max uploads these under the group SlopLab
  src/Client/Gui/AssetMap.luau  generated: which sheet each image is on, and its rectangle
  <serve_dir>/              <key>.hex files and manifest.json for the Studio preview, which
                            reads them over localhost into EditableImages (nothing uploaded)

Usage: py make_ui_textures.py <serve_dir> [--recut]
"""
from __future__ import annotations

import json
import math
import os
import random
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
ART = os.path.dirname(HERE)
OUT = os.path.join(HERE, "textures")
CARDS = os.path.join(OUT, "cards")

# Round 16 (2026-12-02): the 24 long cartoon shovels of GameConfig.Shovels (the shovel session's ladder,
# luck x1 to x10), cut out of their renders in art/shovels_long/out/renders. Same order as the config.
SHOVEL_IDS = [
    "RustySpade", "SandboxScoop", "CarrotDigger", "BoneDigger", "DuckBill", "MoleClaw",
    "TurtleShell", "BeaverPaddle", "FieldSpade", "BumbleDipper", "Flamingo", "SharkBite",
    "PandaBamboo", "StagAntler", "LionsMane", "UnicornHorn", "MammothTusk", "FrostFang",
    "TreasureChomper", "GriffinWing", "KrakensGrasp", "Thunderbird", "DragonsHoard", "WildCrown",
]
# Round 16 (2026-12-02): every accepted stud animal (the animals session's roster, the same list its
# pack_roblox.py packs), portraits cut from their three-quarter renders with their own masks.
STUD = os.path.join(ART, "animals_stud")


def stud_roster() -> list:
    with open(os.path.join(STUD, "roster.txt"), encoding="utf-8") as fh:
        return [line.strip() for line in fh if line.strip() and not line.startswith("#")]


ANIMAL_IDS = stud_roster()


def event_animals() -> dict:
    """Christmas 2026 (the animals chat, 2026-12-10): event animals are not on the roster; art/animals_stud/events.csv
    lists them (id, title, event, ...). They get a sheet of their own per event, uploaded apart from the launch pack."""
    import csv
    path = os.path.join(STUD, "events.csv")
    if not os.path.exists(path):
        return {}
    with open(path, encoding="utf-8", newline="") as fh:
        return {row["id"]: row["event"] for row in csv.DictReader(fh)}


EVENT_ANIMALS = event_animals()
# an event's sheet and the folder it is uploaded from (the launch pack in UPLOAD stays as it is)
EVENT_SHEETS = {"Christmas2026": "atlas_xmas"}

REPO = os.path.dirname(ART)
UPLOAD = os.path.join(HERE, "upload")
UPLOAD_EVENT = os.path.join(HERE, "upload_xmas")  # Christmas 2026: its own upload, after the launch pack
ASSET_MAP = os.path.join(REPO, "src", "Client", "Gui", "AssetMap.luau")

# Whole images in the upload pack: the tiled ones must stay whole (ScaleType.Tile draws the whole
# image), the big ones are not worth packing.
WHOLE = ["stud", "paper", "stripes", "pattern_dig", "stitch", "sunburst", "glow", "tape", "soil", "wood", "turf", "grass_blades", "grass_drips"]
# Atlas sheets: cell size in pixels (or (w, h)), the prefix (or list) of keys on each, and the
# padding inside a cell (0 keeps pixel art at its exact size; it is drawn with Pixelated).
SHEETS = [
    # Christmas 2026: the event animals' exact keys, before the roster's "animal_" prefix so they land here; since
    # 2026-12-18 also the Snowfall sky picture and the Index section's banner (exact keys, before "sky_" and "banner_").
    # Cells 330 x 170 so the 320 x 90 pixel-art banner keeps its exact size (the portraits and the picture fit as before)
    ("atlas_xmas", (330, 170), [f"animal_{aid}" for aid, ev in EVENT_ANIMALS.items() if ev == "Christmas2026"]
     + ["sky_Snowfall", "banner_Christmas2026"], 4),
    ("atlas_icons", 128, ["icon_", "snack_", "sky_", "rivet", "ring"], 4),  # round 27: sky_<event id>
    ("atlas_animals", 160, ["animal_"], 4),  # round 16: 115 stud animals, split over several sheets
    ("atlas_shovels", 192, ["shovel_"], 4),
    ("atlas_boulders", 160, ["boulder_"], 4),
    ("atlas_decor", 128, ["decor_"], 4),  # round 13: the dig-site decor
    ("atlas_banners", (320, 90), ["banner_"], 0),  # round 13: the ten biome cross-sections
]

# Boulders as GameConfig.Smash.boulders lists them: id and colour.
BOULDERS = [
    ("Clod", (140, 100, 70)), ("Pebbles", (165, 155, 140)), ("Chalk", (235, 230, 215)),
    ("Granite", (150, 150, 155)), ("Marble", (235, 228, 240)), ("Basalt", (70, 72, 85)),
    ("Obsidian", (40, 30, 50)), ("Jade", (70, 190, 130)), ("Meteorite", (120, 60, 160)),
    ("Comet", (170, 220, 255)), ("Starfall", (255, 215, 110)), ("Nebula", (190, 90, 255)),
    # launch (2026-12-10): the two boulders for biomes 7-8 (GameConfig.Smash.boulders: Quasar Rock, Supernova)
    ("Quasar", (80, 230, 220)), ("Supernova", (255, 120, 70)),
    # launch (2026-12-11, Max through the master chat): row 9 Cheddar Moon's two boulders, Moon Rock (+2,900 a smash) and
    # Moon Cheese (+5,200); ids MoonRock and MoonCheese (GameConfig gets them from the game-code chat)
    ("MoonRock", (215, 205, 120)), ("MoonCheese", (250, 175, 40)),
    # launch (2026-12-12, Max through the master chat): biome 10's two boulders, 17 Amethyst (+9,400 a smash; crystals) and
    # 18 Void Heart (+16,900; a glowing void core)
    ("Amethyst", (217, 60, 255)), ("VoidHeart", (78, 46, 124)),
]


# ---------------------------------------------------------------- helpers

def save(img: Image.Image, *parts: str) -> str:
    path = os.path.join(OUT, *parts)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.save(path)
    return path


def supersample(size, draw_fn, factor=4):
    """Draw at factor x and downsample: cheap anti-aliasing for Pillow shapes."""
    w, h = size
    big = Image.new("RGBA", (w * factor, h * factor), (0, 0, 0, 0))
    draw_fn(big, factor)
    return big.resize((w, h), Image.LANCZOS)


def tileable_noise(size: int, cells: int, seed: int) -> np.ndarray:
    """Smooth value noise that wraps at the edges (0..1)."""
    rng = np.random.default_rng(seed)
    grid = rng.random((cells, cells))
    xs = np.linspace(0, cells, size, endpoint=False)
    x0 = np.floor(xs).astype(int)
    t = xs - x0
    t = t * t * (3 - 2 * t)
    x1 = (x0 + 1) % cells
    rows = grid[:, x0] * (1 - t) + grid[:, x1] * t  # cells x size
    out = rows[x0, :] * (1 - t)[:, None] + rows[x1, :] * t[:, None]
    return out


# ---------------------------------------------------------------- procedural textures

def make_stud(size=64):
    def draw(img, f):
        d = ImageDraw.Draw(img)
        s = size * f
        c = s / 2
        r = s * 0.31
        # soft drop shadow down-right
        d.ellipse([c - r + 0.06 * s, c - r + 0.08 * s, c + r + 0.06 * s, c + r + 0.08 * s], fill=(0, 0, 0, 70))
        # stud face
        d.ellipse([c - r, c - r, c + r, c + r], fill=(255, 255, 255, 60))
        # rim shade (lower right)
        d.arc([c - r, c - r, c + r, c + r], 20, 160, fill=(0, 0, 0, 90), width=int(0.05 * s))
        # highlight crescent (upper left)
        d.arc([c - r * 0.82, c - r * 0.82, c + r * 0.82, c + r * 0.82], 190, 290, fill=(255, 255, 255, 190), width=int(0.06 * s))
    return supersample((size, size), draw)


def make_paper(size=256):
    n1 = tileable_noise(size, 8, 11)
    n2 = tileable_noise(size, 32, 12)
    n3 = tileable_noise(size, 96, 13)
    v = 0.55 * n1 + 0.3 * n2 + 0.15 * n3
    v = (v - v.min()) / (v.max() - v.min())
    base = np.array([251, 238, 210], np.float32)
    dark = np.array([233, 210, 168], np.float32)
    rgb = base[None, None, :] * (1 - v[..., None] * 0.85) + dark[None, None, :] * (v[..., None] * 0.85)
    # fibres: short faint strokes, wrapped
    img = Image.fromarray(rgb.clip(0, 255).astype(np.uint8), "RGB").convert("RGBA")
    d = ImageDraw.Draw(img)
    rnd = random.Random(7)
    for _ in range(140):
        x, y = rnd.uniform(0, size), rnd.uniform(0, size)
        ang = rnd.uniform(0, math.pi)
        ln = rnd.uniform(4, 12)
        col = (200, 170, 120, rnd.randint(25, 60))
        for ox in (-size, 0, size):
            for oy in (-size, 0, size):
                d.line([x + ox, y + oy, x + ox + math.cos(ang) * ln, y + oy + math.sin(ang) * ln], fill=col, width=1)
    return img


def make_sunburst(size=512, rays=18):
    def draw(img, f):
        d = ImageDraw.Draw(img)
        s = size * f
        c = s / 2
        R = s * 0.75
        for i in range(rays):
            a0 = (i / rays) * 2 * math.pi
            a1 = a0 + (0.5 / rays) * 2 * math.pi
            d.polygon([(c, c), (c + math.cos(a0) * R, c + math.sin(a0) * R), (c + math.cos(a1) * R, c + math.sin(a1) * R)], fill=(255, 255, 255, 255))
    img = supersample((size, size), draw, 2)
    # radial fade so the rays melt into the card
    yy, xx = np.mgrid[0:size, 0:size]
    rr = np.sqrt((xx - size / 2) ** 2 + (yy - size / 2) ** 2) / (size / 2)
    fade = np.clip(1.15 - rr, 0, 1) ** 1.2
    a = np.asarray(img).astype(np.float32)
    a[..., 3] *= fade
    return Image.fromarray(a.astype(np.uint8), "RGBA")


def make_glow(size=256):
    yy, xx = np.mgrid[0:size, 0:size]
    rr = np.sqrt((xx - size / 2) ** 2 + (yy - size / 2) ** 2) / (size / 2)
    alpha = np.clip(1 - rr, 0, 1) ** 2.2 * 255
    out = np.zeros((size, size, 4), np.uint8)
    out[..., :3] = 255
    out[..., 3] = alpha.astype(np.uint8)
    return Image.fromarray(out, "RGBA")


def make_ring(w=56, h=112):
    """A binder ring seen from the front: a tall loop, silver, dark ink edge."""
    def draw(img, f):
        d = ImageDraw.Draw(img)
        W, H = w * f, h * f
        ink = (34, 22, 30, 255)
        box = [W * 0.14, H * 0.06, W * 0.86, H * 0.94]
        d.rounded_rectangle(box, radius=W * 0.36, outline=ink, width=int(W * 0.30))
        inner = [box[0] + W * 0.05, box[1] + W * 0.05, box[2] - W * 0.05, box[3] - W * 0.05]
        d.rounded_rectangle(inner, radius=W * 0.31, outline=(196, 204, 214, 255), width=int(W * 0.20))
        hl = [inner[0] + W * 0.02, inner[1] + W * 0.02, inner[2] - W * 0.10, inner[3] - W * 0.10]
        d.rounded_rectangle(hl, radius=W * 0.28, outline=(250, 252, 255, 255), width=int(W * 0.06))
        # hole the ring goes through: cut away the bottom part so only the top arc shows over the page
    return supersample((w, h), draw)


def make_tape(w=160, h=44):
    def draw(img, f):
        d = ImageDraw.Draw(img)
        W, H = w * f, h * f
        teeth = 6
        pts = []
        for i in range(teeth + 1):  # left zigzag edge
            y = H * i / teeth
            x = (W * 0.035) if i % 2 == 0 else 0
            pts.append((x, y))
        for i in range(teeth, -1, -1):  # right zigzag edge
            y = H * i / teeth
            x = W - ((W * 0.035) if i % 2 == 0 else 0)
            pts.append((x, y))
        d.polygon(pts, fill=(255, 232, 140, 200))
        for i in range(8):
            x = W * (0.1 + 0.11 * i)
            d.line([x, 0, x + W * 0.04, H], fill=(255, 250, 220, 50), width=int(f * 3))
    return supersample((w, h), draw)


def make_pattern_dig(size=128):
    """Tiny paw prints and spades, white, for header bands (used at low opacity)."""
    def paw(d, cx, cy, s, ang):
        def rot(x, y):
            ca, sa = math.cos(ang), math.sin(ang)
            return cx + x * ca - y * sa, cy + x * sa + y * ca
        px, py = rot(0, s * 0.25)
        d.ellipse([px - s * 0.42, py - s * 0.34, px + s * 0.42, py + s * 0.34], fill=(255, 255, 255, 255))
        for tx, ty in ((-0.46, -0.28), (-0.17, -0.55), (0.17, -0.55), (0.46, -0.28)):
            x, y = rot(tx * s, ty * s)
            d.ellipse([x - s * 0.15, y - s * 0.18, x + s * 0.15, y + s * 0.18], fill=(255, 255, 255, 255))

    def spade(d, cx, cy, s, ang):
        def rot(x, y):
            ca, sa = math.cos(ang), math.sin(ang)
            return cx + x * ca - y * sa, cy + x * sa + y * ca
        blade = [rot(-0.32 * s, 0.05 * s), rot(0.32 * s, 0.05 * s), rot(0.26 * s, 0.45 * s), rot(0, 0.7 * s), rot(-0.26 * s, 0.45 * s)]
        d.polygon(blade, fill=(255, 255, 255, 255))
        a, b = rot(-0.06 * s, 0.05 * s), rot(0.06 * s, -0.75 * s)
        d.line([rot(0, 0.05 * s), rot(0, -0.62 * s)], fill=(255, 255, 255, 255), width=max(1, int(s * 0.14)))
        g0, g1 = rot(-0.2 * s, -0.66 * s), rot(0.2 * s, -0.66 * s)
        d.line([g0, g1], fill=(255, 255, 255, 255), width=max(1, int(s * 0.14)))

    def draw(img, f):
        d = ImageDraw.Draw(img)
        S = size * f
        u = S / 4
        for i in range(4):
            for j in range(4):
                cx = (i + 0.5 + (0.5 if j % 2 else 0)) * u % S
                cy = (j + 0.5) * u
                ang = math.radians(-24 if (i + j) % 2 else 18)
                if (i + j) % 2 == 0:
                    paw(d, cx, cy, u * 0.36, ang)
                else:
                    spade(d, cx, cy, u * 0.34, ang)
    return supersample((size, size), draw)


def make_stripes(size=64):
    def draw(img, f):
        d = ImageDraw.Draw(img)
        S = size * f
        w = S * 0.25
        for k in range(-2, 4):
            x0 = k * S / 2
            d.polygon([(x0, S), (x0 + w, S), (x0 + w + S, 0), (x0 + S, 0)], fill=(255, 255, 255, 255))
    return supersample((size, size), draw)


def make_stitch(w=32, h=8):
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([2, 2, w * 0.62, h - 2], radius=2, fill=(255, 236, 200, 255))
    return img


def make_rivet(size=64):
    def draw(img, f):
        d = ImageDraw.Draw(img)
        S = size * f
        ink = (34, 22, 30, 255)
        d.ellipse([S * 0.06, S * 0.06, S * 0.94, S * 0.94], fill=ink)
        d.ellipse([S * 0.14, S * 0.14, S * 0.86, S * 0.86], fill=(205, 128, 28, 255))
        d.ellipse([S * 0.18, S * 0.14, S * 0.82, S * 0.76], fill=(255, 205, 64, 255))
        d.ellipse([S * 0.28, S * 0.22, S * 0.58, S * 0.44], fill=(255, 246, 196, 255))
    return supersample((size, size), draw)


def make_grass_edge(w=128, h=40):
    """A strip of grass with stepped drips hanging down, ink outline; tiles left to right."""
    def draw(img, f):
        d = ImageDraw.Draw(img)
        W, H = w * f, h * f
        ink = (34, 22, 30, 255)
        top = H * 0.42
        steps = [0.55, 0.85, 0.55, 0.7, 1.0, 0.62, 0.8, 0.5]
        cell = W / len(steps)
        poly = [(0, 0), (W, 0)]
        for i in range(len(steps) - 1, -1, -1):
            y = top + (H * 0.95 - top) * steps[i] * 0.85
            poly.append((cell * (i + 1), y))
            poly.append((cell * i, y))
        d.polygon(poly, fill=ink)
        inset = f * 3
        poly2 = [(0, 0), (W, 0)]
        for i in range(len(steps) - 1, -1, -1):
            y = top + (H * 0.95 - top) * steps[i] * 0.85 - inset
            poly2.append((cell * (i + 1) - inset * 0.5, y))
            poly2.append((cell * i + inset * 0.5, y))
        d.polygon(poly2, fill=(110, 205, 70, 255))
        d.rectangle([0, 0, W, top * 0.5], fill=(150, 228, 92, 255))
    return supersample((w, h), draw)


# ---------------------------------------------------------------- boulders and a fish (round 3)

INK = (34, 22, 30, 255)


def _shade(c, k):
    return tuple(max(0, min(255, int(v * k))) for v in c[:3]) + (255,)


def _rock_points(cx, cy, rx, ry, seed, n=9):
    rnd = random.Random(seed)
    pts = []
    for i in range(n):
        a = math.pi * 2 * i / n - math.pi / 2 + rnd.uniform(-0.18, 0.18)
        r = rnd.uniform(0.86, 1.0)
        y = cy + math.sin(a) * ry * r
        pts.append((cx + math.cos(a) * rx * r, min(y, cy + ry * 0.92)))  # flatter bottom
    return pts


def _draw_rock(img, f, pts, color, seed):
    """One faceted rock: ink edge, base colour, a lit top-left facet, a shaded lower-right facet, a shine."""
    d = ImageDraw.Draw(img)
    s = f
    d.polygon(pts, fill=INK)
    # shrink for the coloured body (the ink edge stays visible round it)
    cx = sum(p[0] for p in pts) / len(pts)
    cy = sum(p[1] for p in pts) / len(pts)
    inner = [(cx + (x - cx) * 0.9, cy + (y - cy) * 0.9) for x, y in pts]
    mask = Image.new("L", img.size, 0)
    ImageDraw.Draw(mask).polygon(inner, fill=255)
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    ld = ImageDraw.Draw(layer)
    ld.polygon(inner, fill=_shade(color, 0.92))
    w = max(p[0] for p in inner) - min(p[0] for p in inner)
    h = max(p[1] for p in inner) - min(p[1] for p in inner)
    # lit facet (top-left) and shaded facet (bottom-right)
    ld.polygon([(cx - w * 0.6, cy - h * 0.7), (cx + w * 0.25, cy - h * 0.7), (cx + w * 0.05, cy - h * 0.05), (cx - w * 0.6, cy + h * 0.1)], fill=_shade(color, 1.18))
    ld.polygon([(cx + w * 0.05, cy - h * 0.05), (cx + w * 0.7, cy - h * 0.25), (cx + w * 0.7, cy + h * 0.7), (cx - w * 0.2, cy + h * 0.7)], fill=_shade(color, 0.72))
    # facet edges, a darker line between faces
    ld.line([(cx - w * 0.6, cy + h * 0.1), (cx + w * 0.05, cy - h * 0.05), (cx + w * 0.7, cy - h * 0.25)], fill=_shade(color, 0.55), width=int(3 * s))
    ld.line([(cx + w * 0.05, cy - h * 0.05), (cx - w * 0.2, cy + h * 0.7)], fill=_shade(color, 0.55), width=int(3 * s))
    # shine
    ld.polygon([(cx - w * 0.38, cy - h * 0.5), (cx - w * 0.16, cy - h * 0.56), (cx - w * 0.3, cy - h * 0.3)], fill=(255, 255, 255, 170))
    clipped = Image.composite(layer, Image.new("RGBA", img.size, (0, 0, 0, 0)), mask)
    img.alpha_composite(clipped)
    return cx, cy, w, h, mask


def make_boulder(kind, color, size=256):
    def draw(img, f):
        S = size * f
        rnd = random.Random(sum(map(ord, kind)))  # str hash() changes per run; this does not
        d = ImageDraw.Draw(img)
        if kind == "Pebbles":
            for i, (ox, oy, r) in enumerate([(-0.2, 0.12, 0.22), (0.22, 0.14, 0.2), (0.0, -0.08, 0.24)]):
                pts = _rock_points(S * (0.5 + ox), S * (0.55 + oy), S * r * 1.15, S * r, 40 + i, 8)
                _draw_rock(img, f, pts, _shade(color, 1.0 - 0.08 * i), 40 + i)
            return
        rx, ry = S * 0.40, S * 0.32
        if kind == "Clod":
            rx, ry = S * 0.42, S * 0.28
        if kind == "Amethyst":
            # launch: three crystal points behind the rock's top edge (the rock covers their feet), the middle one
            # tallest, leaning apart; each lit on its left face
            import math
            for (bx, bw, bh, ang) in [(0.34, 0.14, 0.30, -22), (0.64, 0.13, 0.27, 20), (0.49, 0.17, 0.37, 2)]:
                x0, y0, cw, ch = S * bx, S * 0.43, S * bw, S * bh
                a = math.radians(ang)
                def at(px, py):
                    return (x0 + px * math.cos(a) - py * math.sin(a), y0 + px * math.sin(a) + py * math.cos(a))
                left = [at(-cw / 2, 0), at(-cw / 2, -ch * 0.72), at(0, -ch), at(0, 0)]
                right = [at(0, 0), at(0, -ch), at(cw / 2, -ch * 0.72), at(cw / 2, 0)]
                d.polygon(left, fill=_shade((255, 150, 255), 1.0))
                d.polygon(right, fill=_shade(color, 0.85))
                d.polygon([at(-cw * 0.36, -ch * 0.05), at(-cw * 0.36, -ch * 0.66), at(-cw * 0.2, -ch * 0.78), at(-cw * 0.2, -ch * 0.05)], fill=(255, 255, 255, 190))
                outline = [at(-cw / 2, 0), at(-cw / 2, -ch * 0.72), at(0, -ch), at(cw / 2, -ch * 0.72), at(cw / 2, 0)]
                d.line(outline + [outline[0]], fill=INK, width=int(5 * f), joint="curve")
        pts = _rock_points(S * 0.5, S * 0.56, rx, ry, len(kind) * 7 + 3, 10 if kind != "Basalt" else 6)
        cx, cy, w, h, mask = _draw_rock(img, f, pts, color, 1)
        over = Image.new("RGBA", img.size, (0, 0, 0, 0))
        od = ImageDraw.Draw(over)
        if kind in ("Granite", "Nebula", "Clod"):
            spk = (255, 255, 255, 140) if kind != "Clod" else (90, 60, 40, 200)
            if kind == "Nebula":
                spk = (255, 140, 230, 230)
            for _ in range(26):
                x, y = rnd.uniform(cx - w * 0.45, cx + w * 0.45), rnd.uniform(cy - h * 0.4, cy + h * 0.45)
                r = rnd.uniform(1.5, 3.5) * f
                od.ellipse([x - r, y - r, x + r, y + r], fill=spk if rnd.random() > 0.3 or kind != "Nebula" else (120, 230, 255, 230))
        if kind in ("Marble", "Chalk"):
            for _ in range(3 if kind == "Marble" else 4):
                x0 = rnd.uniform(cx - w * 0.4, cx)
                y0 = rnd.uniform(cy - h * 0.4, cy + h * 0.2)
                pts2 = [(x0, y0)]
                for _k in range(4):
                    x0 += rnd.uniform(w * 0.06, w * 0.14)
                    y0 += rnd.uniform(-h * 0.1, h * 0.12)
                    pts2.append((x0, y0))
                od.line(pts2, fill=(150, 140, 170, 200) if kind == "Marble" else (200, 190, 170, 200), width=int(2.5 * f))
        if kind in ("Meteorite", "Obsidian"):
            glow = (255, 140, 40, 255) if kind == "Meteorite" else (190, 120, 255, 220)
            x0, y0 = cx - w * 0.3, cy - h * 0.1
            pts2 = [(x0, y0)]
            for _k in range(5):
                x0 += rnd.uniform(w * 0.08, w * 0.14)
                y0 += rnd.uniform(-h * 0.14, h * 0.16)
                pts2.append((x0, y0))
            od.line(pts2, fill=glow, width=int(5 * f))
            od.line(pts2, fill=(255, 240, 200, 255) if kind == "Meteorite" else (240, 220, 255, 255), width=int(2 * f))
        if kind in ("Comet", "Starfall", "Nebula", "Jade"):
            for (sx, sy, sr) in [(0.74, 0.22, 0.07), (0.2, 0.3, 0.05), (0.82, 0.62, 0.045)]:
                x, y, r = S * sx, S * sy, S * sr
                star = [(x, y - r), (x + r * 0.28, y - r * 0.28), (x + r, y), (x + r * 0.28, y + r * 0.28), (x, y + r), (x - r * 0.28, y + r * 0.28), (x - r, y), (x - r * 0.28, y - r * 0.28)]
                d2 = ImageDraw.Draw(img)
                d2.polygon(star, fill=(255, 255, 255, 255) if kind != "Starfall" else (255, 250, 210, 255))
        if kind == "VoidHeart":
            # launch: a black void core in the rock's middle with a glowing lilac ring and a faint halo, a swirl inside
            x, y, r = cx - w * 0.02, cy - h * 0.04, w * 0.16
            od.ellipse([x - r * 1.5, y - r * 1.5, x + r * 1.5, y + r * 1.5], fill=(170, 110, 255, 90))
            od.ellipse([x - r * 1.14, y - r * 1.14, x + r * 1.14, y + r * 1.14], fill=(222, 180, 255, 255))
            od.ellipse([x - r, y - r, x + r, y + r], fill=(14, 6, 26, 255))
            od.arc([x - r * 0.62, y - r * 0.62, x + r * 0.62, y + r * 0.62], 200, 330, fill=(150, 100, 230, 255), width=int(3 * f))
            od.ellipse([x - r * 0.98, y - r * 1.02, x - r * 0.62, y - r * 0.66], fill=(255, 255, 255, 230))
        if kind in ("MoonRock", "MoonCheese"):
            # launch (2026-12-11): Cheddar Moon's boulders read as moon pieces: craters on the rock, round holes in the
            # cheese. Each a dark pit with its lit lower-right wall (light from the top left), sizes mixed, not a grid
            def tone(k, a=255):
                return (int(color[0] * k), int(color[1] * k), int(color[2] * k), a)
            spots = [(-0.2, -0.06, 0.12), (0.21, 0.16, 0.085), (0.1, -0.27, 0.06), (-0.31, 0.24, 0.05)] if kind == "MoonRock"                 else [(-0.22, -0.13, 0.13), (0.19, 0.04, 0.095), (-0.04, 0.27, 0.07), (0.3, -0.24, 0.05), (-0.36, 0.16, 0.04)]
            pit, wall = (0.5, 0.74) if kind == "MoonRock" else (0.62, 0.84)
            for (sx, sy, sr) in spots:
                x, y, r = cx + w * sx, cy + h * sy, w * sr
                od.ellipse([x - r, y - r, x + r, y + r], fill=tone(pit), outline=tone(pit * 0.7), width=int(2 * f))
                o, r2 = r * 0.24, r * 0.72
                od.ellipse([x + o - r2, y + o - r2, x + o + r2, y + o + r2], fill=tone(wall))
                if kind == "MoonRock":  # a crater's raised rim catches the light on its top-left
                    od.arc([x - r * 1.18, y - r * 1.18, x + r * 1.18, y + r * 1.18], 190, 290, fill=tone(1.18), width=int(3 * f))
        clipped = Image.composite(over, Image.new("RGBA", img.size, (0, 0, 0, 0)), mask)
        img.alpha_composite(clipped)
    return supersample((size, size), draw, 3)


def make_fish(size=256):
    def draw(img, f):
        d = ImageDraw.Draw(img)
        S = size * f
        body = [S * 0.18, S * 0.30, S * 0.74, S * 0.72]
        tail = [(S * 0.66, S * 0.51), (S * 0.92, S * 0.30), (S * 0.86, S * 0.51), (S * 0.92, S * 0.72)]
        grow = 0.045 * S
        d.polygon([(x + (grow if x > S * 0.8 else 0), y) for x, y in tail], fill=INK)
        d.ellipse([body[0] - grow, body[1] - grow, body[2] + grow, body[3] + grow], fill=INK)
        d.polygon(tail, fill=(255, 150, 60, 255))
        d.ellipse(body, fill=(80, 170, 240, 255))
        d.chord([body[0], body[1], body[2], body[3]], 20, 160, fill=(210, 235, 255, 255))
        d.ellipse([S * 0.28, S * 0.40, S * 0.38, S * 0.50], fill=(255, 255, 255, 255))
        d.ellipse([S * 0.305, S * 0.425, S * 0.355, S * 0.475], fill=INK)
        d.arc([S * 0.42, S * 0.36, S * 0.62, S * 0.66], 300, 60, fill=(40, 110, 190, 255), width=int(5 * f))
        d.polygon([(S * 0.40, S * 0.31), (S * 0.56, S * 0.20), (S * 0.58, S * 0.32)], fill=(255, 150, 60, 255))
        d.ellipse([S * 0.24, S * 0.34, S * 0.40, S * 0.40], fill=(255, 255, 255, 150))
    return supersample((size, size), draw, 3)


# ---------------------------------------------------------------- cut-outs of our renders

def key_out(path: str, step_tol=14.0, bg_tol=22.0, max_side=256, feather=True) -> Image.Image:
    img = Image.open(path).convert("RGB")
    a = np.asarray(img).astype(np.float32)
    h, w, _ = a.shape
    # background per row: mean of the outermost columns (handles the vertical gradient on the animal renders)
    row_bg = (a[:, :3, :].mean(axis=1) + a[:, -3:, :].mean(axis=1)) / 2
    dist = np.sqrt(((a - row_bg[:, None, :]) ** 2).sum(axis=2))
    cand = dist < bg_tol
    # flood from the border through candidate pixels with small colour steps
    bg = np.zeros((h, w), bool)
    bg[0, :] = cand[0, :]
    bg[-1, :] = cand[-1, :]
    bg[:, 0] |= cand[:, 0]
    bg[:, -1] |= cand[:, -1]
    while True:
        grown = bg.copy()
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            shifted = np.roll(bg, (dy, dx), axis=(0, 1))
            src = np.roll(a, (dy, dx), axis=(0, 1))
            step = np.abs(a - src).max(axis=2) < step_tol
            grown |= shifted & cand & step
        if (grown == bg).all():
            break
        bg = grown
    alpha = (~bg).astype(np.float32)
    if feather:
        # one-pixel soft edge
        im_a = Image.fromarray((alpha * 255).astype(np.uint8), "L").filter(ImageFilter.GaussianBlur(0.6))
        alpha = np.minimum(alpha, np.asarray(im_a).astype(np.float32) / 255 * 1.6)
    rgba = np.dstack([a, alpha * 255]).clip(0, 255).astype(np.uint8)
    out = Image.fromarray(rgba, "RGBA")
    bbox = out.split()[3].point(lambda v: 255 if v > 8 else 0).getbbox()
    if bbox:
        pad = 4
        bbox = (max(0, bbox[0] - pad), max(0, bbox[1] - pad), min(w, bbox[2] + pad), min(h, bbox[3] + pad))
        out = out.crop(bbox)
    out.thumbnail((max_side, max_side), Image.LANCZOS)
    return out


# ---------------------------------------------------------------- serving

SHIPPED: dict = {}  # key -> the image as served and shipped (after max_side)


def write_hex(serve_dir: str, key: str, img: Image.Image, manifest: dict, max_side: int | None = None):
    img = img.convert("RGBA")
    if max_side and max(img.size) > max_side:
        img = img.copy()
        img.thumbnail((max_side, max_side), Image.LANCZOS)
    w, h = img.size
    data = img.tobytes()
    with open(os.path.join(serve_dir, key + ".hex"), "w", encoding="ascii") as fh:
        fh.write(f"{w} {h}\n")
        fh.write(data.hex())
    manifest[key] = [w, h]
    SHIPPED[key] = img


def sheet_of(key: str):
    for name, cell, prefixes, _pad in SHEETS:
        for prefix in prefixes:
            if key == prefix or (prefix.endswith("_") and key.startswith(prefix)):
                return name, cell
    return None, None


def build_upload_pack():
    """Packs the shipped images into whole files and atlas sheets, and writes AssetMap.luau."""
    os.makedirs(UPLOAD, exist_ok=True)
    for old in os.listdir(UPLOAD):
        if old.startswith("dfa_ui_") and old.endswith(".png"):
            os.remove(os.path.join(UPLOAD, old))
    entries: dict = {}
    files: dict = {}
    event_files: dict = {}
    os.makedirs(UPLOAD_EVENT, exist_ok=True)
    for key in WHOLE:
        img = SHIPPED[key]
        fname = f"dfa_ui_{key}.png"
        img.save(os.path.join(UPLOAD, fname))
        files[key] = {"file": fname, "size": list(img.size)}
        entries[key] = {"sheet": key}
    for name, cell, _prefixes, pad in SHEETS:
        keys = sorted(k for k in SHIPPED if sheet_of(k)[0] == name)
        if not keys:
            continue
        cw, ch = cell if isinstance(cell, tuple) else (cell, cell)
        cols = max(1, 1024 // cw)
        per_sheet = cols * max(1, 1024 // ch)
        # round 16: more images than one 1024 sheet holds go on numbered sheets (atlas_animals_1, _2, ...)
        parts = [keys[i:i + per_sheet] for i in range(0, len(keys), per_sheet)]
        for part_index, part in enumerate(parts, start=1):
            part_name = name if len(parts) == 1 else f"{name}_{part_index}"
            rows = (len(part) + cols - 1) // cols
            sheet = Image.new("RGBA", (cols * cw if len(part) >= cols else len(part) * cw, rows * ch), (0, 0, 0, 0))
            assert sheet.size[0] <= 1024 and sheet.size[1] <= 1024, (part_name, sheet.size)
            for i, key in enumerate(part):
                img = SHIPPED[key].copy()
                img.thumbnail((cw - pad, ch - pad), Image.LANCZOS)
                cx, cy = (i % cols) * cw, (i // cols) * ch
                ox, oy = cx + (cw - img.size[0]) // 2, cy + (ch - img.size[1]) // 2
                sheet.alpha_composite(img, (ox, oy))
                # the image's own rectangle, so Fit draws it exactly like the whole image
                entries[key] = {"sheet": part_name, "x": ox, "y": oy, "w": img.size[0], "h": img.size[1]}
            fname = f"dfa_ui_{part_name}.png"
            if name in EVENT_SHEETS.values():
                sheet.save(os.path.join(UPLOAD_EVENT, fname))
                event_files[part_name] = {"file": fname, "size": list(sheet.size), "images": len(part)}
            else:
                sheet.save(os.path.join(UPLOAD, fname))
                files[part_name] = {"file": fname, "size": list(sheet.size), "images": len(part)}
    event_sheets = set(event_files)
    with open(os.path.join(UPLOAD, "manifest.json"), "w", encoding="ascii") as fh:
        json.dump({"files": files, "images": {k: v for k, v in entries.items() if v["sheet"] not in event_sheets}}, fh, indent=1, sort_keys=True)
    if event_files:
        with open(os.path.join(UPLOAD_EVENT, "manifest.json"), "w", encoding="ascii") as fh:
            json.dump({"files": event_files, "images": {k: v for k, v in entries.items() if v["sheet"] in event_sheets}}, fh, indent=1, sort_keys=True)
    all_files = dict(files)
    all_files.update(event_files)
    lines = [
        "--!strict",
        "-- Dig for Animals: Gui/AssetMap",
        "-- GENERATED by art/ui/make_ui_textures.py: do not edit by hand, run the script again.",
        "-- Where each GUI image lives in the upload pack (art/ui/upload/dfa_ui_<sheet>.png): a whole",
        "-- sheet, or a rectangle (pixels) on an atlas sheet. Assets.Ids maps sheet names to uploaded ids.",
        "",
        "export type Entry = { sheet: string, x: number?, y: number?, w: number?, h: number? }",
        "",
        "local AssetMap = {}",
        "",
        "AssetMap.Sheets = { " + ", ".join(f'"{k}"' for k in sorted(all_files)) + " }",
        "",
        "AssetMap.Images = {",
    ]
    for key in sorted(entries):
        e = entries[key]
        if "x" in e:
            lines.append(f'\t{key} = {{ sheet = "{e["sheet"]}", x = {e["x"]}, y = {e["y"]}, w = {e["w"]}, h = {e["h"]} }},')
        else:
            lines.append(f'\t{key} = {{ sheet = "{e["sheet"]}" }},')
    lines += ["} :: { [string]: Entry }", "", "return AssetMap", ""]
    with open(ASSET_MAP, "w", encoding="utf-8", newline="\n") as fh:
        fh.write("\n".join(lines))
    return files


def icon_from_render(path: str, outlined) -> Image.Image:
    """Round 18: an icon render (transparent) cropped, squared and made 256 px. `outlined` adds the GUI's ink
    outline (the 3D renders); None keeps the picture as drawn (the graphic icons carry their own outline)."""
    img = Image.open(path).convert("RGBA")
    box = img.getchannel("A").point(lambda v: 255 if v > 12 else 0).getbbox()
    if box:
        img = img.crop(box)
    side = max(img.size)
    pad = int(side * 0.07)
    canvas = Image.new("RGBA", (side + pad * 2, side + pad * 2), (0, 0, 0, 0))
    canvas.alpha_composite(img, ((canvas.width - img.width) // 2, (canvas.height - img.height) // 2))
    canvas.thumbnail((360, 360), Image.LANCZOS)  # the outline filter is slow on big images
    if outlined:
        canvas = outlined(canvas, max(4, round(canvas.width * 0.02)))
    canvas.thumbnail((256, 256), Image.LANCZOS)
    return canvas


def trim_grey_base(rgb: Image.Image, from_frac: float = 0.66, max_sat: float = 0.2) -> Image.Image:
    """Launch (2026-12-10, the master chat): Nebula Ram's render stands on a grey slab no other animal has. Clear the
    grey (low-saturation) pixels in the bottom part of the silhouette; the legs (navy) and hoof bands (gold) keep."""
    import colorsys
    a = rgb.getchannel("A")
    box = a.point(lambda v: 255 if v > 24 else 0).getbbox()
    if not box:
        return rgb
    y0 = round(box[1] + (box[3] - box[1]) * from_frac)
    px = rgb.load()
    for y in range(y0, rgb.height):
        for x in range(rgb.width):
            r, g, b, al = px[x, y]
            if al and colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)[1] < max_sat:
                px[x, y] = (r, g, b, 0)
    return rgb


PORTRAIT_FIXES = {"NebulaRam": trim_grey_base}


def stud_portrait(render: str, mask: str, outlined, fix=None) -> Image.Image:
    """A stud animal's three-quarter render cut out with its own mask, cropped, an ink outline round it."""
    rgb = Image.open(render).convert("RGBA")
    alpha = Image.open(mask).convert("RGBA").getchannel("A")
    rgb.putalpha(alpha)
    if fix:
        rgb = fix(rgb)
        alpha = rgb.getchannel("A")
    box = alpha.point(lambda v: 255 if v > 24 else 0).getbbox()
    if box:
        rgb = rgb.crop(box)
    # work at 360 px (the outline filter is slow on the 900 px renders), then pad for the outline
    rgb.thumbnail((360, 360), Image.LANCZOS)
    pad = 14
    canvas = Image.new("RGBA", (rgb.width + pad * 2, rgb.height + pad * 2), (0, 0, 0, 0))
    canvas.alpha_composite(rgb, (pad, pad))
    canvas = outlined(canvas, 5)
    canvas.thumbnail((256, 256), Image.LANCZOS)
    return canvas


def main():
    args = sys.argv[1:]
    if not args:
        print(__doc__)
        sys.exit(1)
    serve_dir = args[0]
    os.makedirs(serve_dir, exist_ok=True)
    for old in os.listdir(serve_dir):
        if old.endswith(".hex"):
            os.remove(os.path.join(serve_dir, old))
    manifest: dict = {}

    procedural = {
        "stud": make_stud(),
        "paper": make_paper(),
        "sunburst": make_sunburst(),
        "glow": make_glow(),
        "ring": make_ring(),
        "tape": make_tape(),
        "pattern_dig": make_pattern_dig(),
        "stripes": make_stripes(),
        "stitch": make_stitch(),
        "rivet": make_rivet(),
    }
    for key, img in procedural.items():
        save(img, key + ".png")
        write_hex(serve_dir, key, img, manifest)

    # cut-outs are slow (about 3 minutes in all): reuse the ones already made unless --recut
    recut = "--recut" in args

    def cutout(src: str, out: str, **kw) -> Image.Image:
        if not recut and os.path.exists(out):
            return Image.open(out).convert("RGBA")
        img = key_out(src, **kw)
        os.makedirs(os.path.dirname(out), exist_ok=True)
        img.save(out)
        return img

    for i, sid in enumerate(SHOVEL_IDS, start=1):
        src = os.path.join(ART, "shovels_long", "out", "renders", f"Long{i:02d}_{sid}.png")
        if not os.path.exists(src):
            print("missing", src)
            continue
        img = cutout(src, os.path.join(CARDS, "shovels_long", sid + ".png"), step_tol=18.0, bg_tol=16.0, max_side=256)
        write_hex(serve_dir, "shovel_" + sid, img, manifest, max_side=192)

    # round 16: the stud animals' three-quarter renders, cut out with their own masks, an ink outline
    sys.path.insert(0, HERE)
    import make_dig_art  # noqa: E402

    for aid in ANIMAL_IDS + [a for a in EVENT_ANIMALS if a not in ANIMAL_IDS]:
        out = os.path.join(CARDS, "animals_stud", aid + ".png")
        render = os.path.join(STUD, "out", aid, "render", "view_q34.png")
        mask = os.path.join(STUD, "out", aid, "render", "view_q34_mask.png")
        if not recut and os.path.exists(out):
            img = Image.open(out).convert("RGBA")
        elif os.path.exists(render) and os.path.exists(mask):
            img = stud_portrait(render, mask, make_dig_art.outlined, PORTRAIT_FIXES.get(aid))
            os.makedirs(os.path.dirname(out), exist_ok=True)
            img.save(out)
        else:
            print("missing", render)
            continue
        write_hex(serve_dir, "animal_" + aid, img, manifest, max_side=160)

    # round 3: our own boulders and a fish
    for bid, color in BOULDERS:
        img = make_boulder(bid, color)
        save(img, "cards", "boulders", bid + ".png")
        write_hex(serve_dir, "boulder_" + bid, img, manifest, max_side=160)
    fish = make_fish()
    save(fish, "cards", "snacks", "Fish.png")
    write_hex(serve_dir, "snack_Fish", fish, manifest, max_side=128)

    # round 4: our own icons (make_icons.py) replace the vault-pack placeholders
    sys.path.insert(0, HERE)
    import make_icons  # noqa: E402

    # round 18: the HUD button pictures replace the flat icon of the same name everywhere. Max turned down the 3D
    # renders (art/ui/icons3d/build_icons.py, kept but unused) and asked for graphic images: the SVG drawings of
    # art/ui/icons2d/build_icons2d.py, which carry their own ink outline
    sys.path.insert(0, HERE)
    import make_dig_art  # noqa: E402

    renders = os.path.join(HERE, "icons2d", "out")
    icons = make_icons.make_all()
    if os.path.isdir(renders):
        for fname in sorted(os.listdir(renders)):
            if fname.endswith(".png") and not fname.startswith("_"):
                icons[fname[:-4]] = icon_from_render(os.path.join(renders, fname), None)
    for key, img in icons.items():
        save(img, "icons", key + ".png")
        write_hex(serve_dir, key, img, manifest, max_side=128)

    # round 13: the dig-site art (make_dig_art.py): soil, wood and turf textures, decor, biome banners
    import make_dig_art  # noqa: E402

    for key, img in make_dig_art.make_all().items():
        save(img, "dig", key + ".png")
        write_hex(serve_dir, key, img, manifest, max_side=None if key.startswith("banner_") or key in ("soil", "wood", "turf") else 128)

    with open(os.path.join(serve_dir, "manifest.json"), "w", encoding="ascii") as fh:
        json.dump(manifest, fh)
    total = sum(os.path.getsize(os.path.join(serve_dir, k + ".hex")) for k in manifest)
    print(f"{len(manifest)} images, {total / 1e6:.1f} MB of hex in {serve_dir}")
    files = build_upload_pack()
    print(f"upload pack: {len(files)} files in {UPLOAD}")
    for key, info in sorted(files.items()):
        print(f"  {info['file']}  {info['size'][0]}x{info['size'][1]}" + (f"  ({info['images']} images)" if "images" in info else ""))


if __name__ == "__main__":
    main()
