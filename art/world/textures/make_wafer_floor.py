"""Draws the Wafer Cliffs dig floor: a seamless wafer-biscuit grid for a MaterialVariant (world chat, 2026-12-05).

Max (through the master chat, 2026-12-05): "wafer cliffs should resemble wafer instead of sand but every other biome is
good." The master chat asked for a tileable square wafer grid (raised squares, small pits between them) in the biscuit
and cocoa palette, readable at the stop camera and on the crusts the shovel drills through, with the near-black cracks
still showing on it.

One 512 px tile holds 4 x 4 wafer squares (128 px each). Every map is built from one height field on a wrapped grid,
so the tile repeats with no seam:
  raised square    a rounded square (half 0.39 of a cell, corner radius 0.10) with a 0.07 bevel and a faint dome
  groove           the flat channel between the squares
  pit              a small round bowl where four squares meet
  bake             fine wrapped noise, a toasted (darker) bevel and a small per-square shade change

Writes into textures/wafer_floor/:
  wafer_floor_color_v001.png      light grey (the part colour tints it): the map to use
  wafer_floor_baked_v001.png      the same in biscuit and cocoa colours, for a white part (preview or fallback)
  wafer_floor_normal_v001.png     OpenGL tangent space (flat = 128, 128, 255; bumps light on their upper edge)
  wafer_floor_roughness_v001.png  matte: tops 0.82, bevels 0.86, grooves 0.92, pits 0.95
  wafer_floor_height_v001.png     the height field (reference only)
  wafer_floor_preview_v001.png    3 x 3 tiles of the baked map with a near-black crack drawn over (seam and crack check)
and the RGBA bytes as hex into gen/_tiles/ (Studio previews them through EditableImages before any upload).

Run:  python -I make_wafer_floor.py        Status: run 2026-12-05.
"""

import os

import numpy as np
from PIL import Image, ImageDraw

SIZE = 512
CELLS = 4  # wafer squares per tile side
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "wafer_floor")
HEX_DIR = os.path.join(HERE, "..", "gen", "_tiles")
VERSION = "v001"

HALF = 0.39  # raised square's half size, in cells
RADIUS = 0.10  # its corner radius
BEVEL = 0.07  # the bevel's width
DOME = 0.06  # extra height at the square's middle
PIT_R = 0.085  # the pit's radius where four squares meet
PIT_DEPTH = 0.35
NORMAL_STRENGTH = 7.0  # height units per pixel slope: the bevel comes out at about 38 degrees

# grey albedo (the part colour multiplies it)
TOP, EDGE, GROOVE, PIT = 0.93, 0.80, 0.66, 0.50
# baked colours for the same levels (a white part)
BAKED = [(PIT, (112, 74, 46)), (GROOVE, (152, 104, 66)), (EDGE, (202, 148, 90)), (TOP, (234, 188, 126))]

rng = np.random.default_rng(2612)


def smoothstep(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0), 0.0, 1.0)
    return t * t * (3 - 2 * t)


def wrapped_noise(scale_px, amount=1.0):
    """White noise low-passed in the frequency domain: periodic over the tile by construction, zero mean, unit spread."""
    w = rng.standard_normal((SIZE, SIZE))
    f = np.fft.fftfreq(SIZE)
    fx, fy = np.meshgrid(f, f)
    k = np.exp(-((fx ** 2 + fy ** 2) * (scale_px ** 2)) * 2.0)
    n = np.real(np.fft.ifft2(np.fft.fft2(w) * k))
    return (n - n.mean()) / (n.std() + 1e-9) * amount


# cell-local coordinates for every pixel centre
p = (np.arange(SIZE) + 0.5) / SIZE * CELLS
X, Y = np.meshgrid(p, p)
cx, cy = np.floor(X).astype(int), np.floor(Y).astype(int)
u, v = X - cx - 0.5, Y - cy - 0.5

# rounded-square signed distance (< 0 inside the raised square)
qx, qy = np.abs(u) - (HALF - RADIUS), np.abs(v) - (HALF - RADIUS)
sd = np.hypot(np.maximum(qx, 0), np.maximum(qy, 0)) + np.minimum(np.maximum(qx, qy), 0) - RADIUS

plateau = 1.0 - smoothstep(-BEVEL, 0.0, sd)  # 1 on the top, 0 in the groove
dome = DOME * np.clip(1 - 2 * (u ** 2 + v ** 2), 0, 1) * plateau
dc = np.hypot(np.abs(u) - 0.5, np.abs(v) - 0.5)  # distance to the nearest corner (where four squares meet)
pit = 1.0 - smoothstep(PIT_R * 0.35, PIT_R, dc)  # 1 in the pit's bottom
bake_h = wrapped_noise(2.0, 0.018) + wrapped_noise(8.0, 0.012)
height = plateau + dome - PIT_DEPTH * pit + bake_h

# per-square shade (seeded; every square of the tile gets its own)
cell_shade = rng.uniform(-0.035, 0.035, (CELLS, CELLS))[cy, cx]

# grey albedo
toast = smoothstep(-BEVEL - 0.05, -0.01, sd) * plateau  # 0 on the open top, 1 at the bevel's outer rim
top = TOP + cell_shade
grey = GROOVE + (top - GROOVE) * plateau
grey = grey + (EDGE - TOP) * toast
grey = grey + (PIT - GROOVE) * pit * (1 - plateau)
speck = wrapped_noise(1.2, 0.022) + wrapped_noise(5.0, 0.015)
dark_speck = (wrapped_noise(1.0) > 2.6) * -0.07  # a few toasted specks
grey = np.clip(grey + speck + dark_speck, 0, 1)

# roughness
rough = 0.92 + (0.82 - 0.92) * plateau + (0.86 - 0.82) * toast + (0.95 - 0.92) * pit * (1 - plateau)
rough = np.clip(rough + wrapped_noise(3.0, 0.02), 0, 1)

# normal (OpenGL): n = normalize(-dH/dx, +dH/drow, 1) with wrapped central differences
dhx = (np.roll(height, -1, axis=1) - np.roll(height, 1, axis=1)) / 2.0
dhy = (np.roll(height, -1, axis=0) - np.roll(height, 1, axis=0)) / 2.0
nx, ny, nz = -dhx * NORMAL_STRENGTH, dhy * NORMAL_STRENGTH, np.ones_like(height)
ln = np.sqrt(nx ** 2 + ny ** 2 + nz ** 2)
normal = np.stack([nx / ln, ny / ln, nz / ln], axis=-1)
normal_rgb = np.clip(np.round((normal * 0.5 + 0.5) * 255), 0, 255).astype(np.uint8)

# baked colour: piecewise-linear from the grey levels
levels = np.array([l for l, _ in BAKED])
cols = np.array([c for _, c in BAKED], dtype=float)
baked = np.stack([np.interp(grey, levels, cols[:, i]) for i in range(3)], axis=-1)
baked = np.clip(np.round(baked), 0, 255).astype(np.uint8)


def to8(a):
    return np.clip(np.round(a * 255), 0, 255).astype(np.uint8)


os.makedirs(OUT, exist_ok=True)
os.makedirs(HEX_DIR, exist_ok=True)
images = {
    "color": Image.fromarray(np.stack([to8(grey)] * 3, axis=-1), "RGB"),
    "baked": Image.fromarray(baked, "RGB"),
    "normal": Image.fromarray(normal_rgb, "RGB"),
    "roughness": Image.fromarray(to8(rough), "L"),
    "height": Image.fromarray(to8((height - height.min()) / (height.max() - height.min())), "L"),
}
for name, im in images.items():
    im.save(os.path.join(OUT, f"wafer_floor_{name}_{VERSION}.png"))
    if name in ("color", "baked", "normal", "roughness"):
        rgba = im.convert("RGBA")
        with open(os.path.join(HEX_DIR, f"wafer_floor_{name}_{SIZE}.hex"), "w", newline="") as f:
            f.write(rgba.tobytes().hex())

# preview: 3 x 3 baked tiles, a near-black crack across them (the seams fall at 512 and 1024)
prev = Image.new("RGB", (SIZE * 3, SIZE * 3))
for i in range(3):
    for j in range(3):
        prev.paste(images["baked"], (i * SIZE, j * SIZE))
d = ImageDraw.Draw(prev)
crack = [(80, 300), (380, 520), (560, 600), (760, 820), (900, 830), (1100, 1040), (1300, 1110), (1500, 1300)]
d.line(crack, fill=(26, 18, 12), width=9)
d.line([(560, 600), (640, 420), (700, 300)], fill=(26, 18, 12), width=6)
prev.save(os.path.join(OUT, f"wafer_floor_preview_{VERSION}.png"))

# seam check: the wrap-around difference must look like any neighbouring pixel difference
for name in ("color", "normal", "roughness"):
    a = np.asarray(images[name]).astype(int)
    edge = np.abs(a[0] - a[-1]).mean() + np.abs(a[:, 0] - a[:, -1]).mean()
    inner = np.abs(a[1] - a[0]).mean() + np.abs(a[:, 1] - a[:, 0]).mean()
    print(f"{name}: wrap step {edge / 2:.2f}, inner step {inner / 2:.2f}")
print("grey levels: top", round(float(np.median(grey[plateau > 0.99])), 3), "groove",
      round(float(np.median(grey[(plateau < 0.01) & (pit < 0.01)])), 3), "pit", round(float(grey[pit > 0.99].mean()), 3))
