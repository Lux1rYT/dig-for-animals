#!/usr/bin/env python3
"""make_ground_cracks.py - bold ground-crack images for the shovel drop's stop (Dig for Animals).

    python -I make_ground_cracks.py            the images and a contact sheet
    python -I make_ground_cracks.py --seed 9   another seed family

Max, 2026-12-05: the cracks at the stop should be an image, in several versions, not the same one every time. The
stop camera sits about 2 studs over the ground (GameConfig.Drop.camera.landTilt), so a flat image is squashed hard:
thin lines vanish. These are drawn bold (main strokes about 3.5-4.5% of the image wide, like drop_crack.png) so they
still read at that angle at 22-27 studs across.

Writes white RGB on alpha, 1024 x 1024, nothing within 12 px of the border, into this folder:
    ground_crack_star.png     7-9 thick wandering rays with forks
    ground_crack_split.png    one long fault through the middle, short side rays
    ground_crack_plates.png   rays tied by broken rings (the crater geometry, drawn thick)
    ground_crack_web.png      a net of crossing cracks (the hairline net, drawn thick)
    ground_crack_burst.png    many short rays round a shattered middle
    contact.png               all five on a floor colour, top view
Max uploads them under SlopLab as Images; their image ids go into Shared/VfxTextures and their names into
GameConfig.Drop.cracks.images.

The geometry helpers come from the oneshot-vfx skill's scripts/cracks/make_cracks.py (vectors with a width per
vertex, midpoint-displaced, rasterised at 4x and box-downsampled).
"""
import argparse
import math
import os
import sys

import numpy as np
from PIL import Image, ImageDraw

sys.path.insert(0, r"C:\Users\Bruh\.claude\skills\oneshot-vfx\scripts\cracks")
import make_cracks as mc  # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))
C = mc.C
RMAX = 440


def rays(rng, strokes, polys, angs, lengths, w0, r_in=10.0, rough=0.16, branch=(1, 3), depth=2):
    out = []
    for a, L in zip(angs, lengths):
        start = np.array([C + r_in * math.cos(a), C + r_in * math.sin(a)])
        ctrl = mc.walk_ctrl(start, a, L, rng, step=(50, 90), drift=0.12, pull=0.3)
        path = mc.clip_radius(mc.jag_path(ctrl, rng, rough, 2.4), RMAX)
        if len(path) < 5:
            continue
        w = mc.taper(path, rng.uniform(*w0), 2.0, rng, power=0.75, wob=0.2)
        st = mc.Stroke(path, w, "ray")
        strokes.append(st)
        out.append(st)
        mc.add_chips(st, rng, polys, density=1 / 40, minw=6)
    for st in out:
        mc.branch_from(st, rng, strokes, polys, 0, depth, RMAX, branch, (22, 48), (0.35, 0.7), 0.6, "branch")
    return out


def pit(rng, polys, r):
    k = 11
    a0 = rng.uniform(0, 2 * math.pi)
    polys.append([np.array([C, C]) + r * rng.uniform(0.7, 1.15) *
                  np.array([math.cos(a0 + j * 2 * math.pi / k), math.sin(a0 + j * 2 * math.pi / k)]) for j in range(k)])


def star(seed):
    rng = np.random.default_rng(seed)
    strokes, polys = [], []
    n = int(rng.integers(7, 10))
    angs = (np.arange(n) * 2 * math.pi / n + rng.uniform(0, 2 * math.pi) + rng.uniform(-0.3, 0.3, n)) % (2 * math.pi)
    lengths = rng.uniform(0.65, 1.0, n) * (RMAX - 20)
    rays(rng, strokes, polys, angs, lengths, (36, 44))
    pit(rng, polys, 26)
    return strokes, polys


def split(seed):
    rng = np.random.default_rng(seed)
    strokes, polys = [], []
    a = rng.uniform(0, math.pi)
    # the fault: two long rays leaving the middle in opposite directions
    rays(rng, strokes, polys, [a, a + math.pi + rng.uniform(-0.25, 0.25)], [RMAX - 15, RMAX - 30], (34, 40),
         branch=(2, 4))
    # short side rays
    m = int(rng.integers(3, 6))
    side = [a + rng.choice([-1, 1]) * rng.uniform(0.9, 2.2) for _ in range(m)]
    rays(rng, strokes, polys, side, rng.uniform(0.25, 0.5, m) * RMAX, (26, 34), branch=(0, 2), depth=1)
    pit(rng, polys, 22)
    return strokes, polys


def plates(seed):
    strokes, polys = mc.crater(seed, rmax=RMAX - 10)
    return strokes, polys


def web(seed):
    strokes, polys = mc.hairline(seed, rmax=RMAX - 10)
    return strokes, polys


def burst(seed):
    rng = np.random.default_rng(seed)
    strokes, polys = [], []
    n = int(rng.integers(12, 16))
    angs = (np.arange(n) * 2 * math.pi / n + rng.uniform(0, 2 * math.pi) + rng.uniform(-0.15, 0.15, n)) % (2 * math.pi)
    lengths = rng.uniform(0.3, 0.62, n) * RMAX
    order = rng.permutation(n)
    lengths[order[:3]] = rng.uniform(0.8, 0.95, 3) * RMAX
    rays(rng, strokes, polys, angs, lengths, (30, 38), r_in=34, branch=(0, 2), depth=1)
    # the shattered middle: a broken ring and spokes
    ring = [np.array([C + 34 * rng.uniform(0.85, 1.12) * math.cos(j * math.pi / 5),
                      C + 34 * rng.uniform(0.85, 1.12) * math.sin(j * math.pi / 5)]) for j in range(11)]
    ring[10] = ring[0]
    for j in range(10):
        if rng.random() < 0.2:
            continue
        path = mc.jag_path([ring[j], ring[j + 1]], rng, 0.14, 1.8)
        strokes.append(mc.Stroke(path, np.full(len(path), rng.uniform(9, 12)), "centre"))
    pit(rng, polys, 18)
    return strokes, polys


# name, builder, width multiplier (the crater and hairline geometry is drawn for a top view: thicken it)
KINDS = [("star", star, 1.0), ("split", split, 1.0), ("plates", plates, 2.4), ("web", web, 3.2), ("burst", burst, 1.0)]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--seed", type=int, default=3)
    args = ap.parse_args()
    files = []
    for k, (name, build, wmul) in enumerate(KINDS):
        strokes, polys = build(args.seed * 100 + k)
        big = mc.render_big(strokes, polys, wmul=wmul)
        a = mc.down(big)
        path = mc.save_rgba(os.path.join(HERE, f"ground_crack_{name}.png"), 1.0, a)
        m = mc.border_ok(path)
        print(f"{os.path.basename(path):28s} border max alpha {m}  {'OK' if m == 0 else 'TOUCHES BORDER'}")
        files.append(path)
    # contact sheet: each on a floor colour, top view, with drop_crack.png for scale
    cell = 360
    sheet = Image.new("RGB", (cell * (len(files) + 1) + 10 * len(files), cell + 28), (16, 16, 20))
    d = ImageDraw.Draw(sheet)
    for i, f in enumerate([os.path.join(HERE, "..", "..", "drop_crack.png")] + files):
        im = Image.open(f).convert("RGBA").resize((cell, cell), Image.LANCZOS)
        floor = Image.new("RGBA", (cell, cell), (98, 104, 102, 255))
        ink = Image.new("RGBA", (cell, cell), (22, 20, 18, 255))
        floor.paste(ink, (0, 0), im.split()[3])
        x = i * (cell + 10)
        sheet.paste(floor.convert("RGB"), (x, 28))
        d.text((x + 6, 8), os.path.basename(f).replace(".png", ""), fill=(235, 235, 240))
    out = os.path.join(HERE, "contact.png")
    sheet.save(out)
    print(out)


if __name__ == "__main__":
    main()
