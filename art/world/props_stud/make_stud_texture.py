"""The stud overlay for the world prop kit: one square stud per image, drawn here (no third-party pixels).

  py make_stud_texture.py            -> StudOverlay.png (128 x 128 RGBA) and StudOverlay.hex (for Studio previews)

How it is used (measured in Studio on 2026-12-02): a SurfaceAppearance with AlphaMode = Overlay and this image as its
ColorMap, on MeshParts whose UVs run one unit per stud. Clear pixels show the MeshPart's Color, black pixels with alpha
darken it, white ones lighten it, so one image serves every colour. MeshPart.TextureID with the same image does NOT
work (clear pixels render black and Color is ignored).

The look copies Roblox's own square stud as it renders in Studio: a rounded square about 44% of a stud across, a lit
upper and right bevel, a darker lower and left bevel and a soft shadow under its lower left. Every number is below.
"""
import os
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
SIZE = 128            # pixels per stud
HALF = 0.22           # half the stud's width, in studs
CORNER = 0.07         # corner radius of the stud's square
BEVEL = 0.055         # width of the sloped rim
HEIGHT = 0.022        # how high the stud stands (studs): sets how strong the bevels shade
LIGHT = (0.55, 0.65, 0.52)  # light direction in the image (x right, y up, z out of the face)
LIT_GAIN = 0.9        # how much of the lit side's brightening shows (white alpha)
LIT_MAX = 0.5         # the strongest white alpha
SHADE_GAIN = 0.85     # how much of the shaded side's darkening shows (black alpha)
SHADE_MAX = 0.55      # the strongest black alpha (Roblox's own stud darkens its rim to about 0.45 of the face)
SHADOW = (0.04, 0.22, 0.05)  # drop shadow: offset (studs, toward lower left), strength, softness
TOP_LIFT = 0.04       # the stud's flat top a touch lighter than the face around it


def rounded_square_sdf(u, v, half, corner):
    qx = np.abs(u) - (half - corner)
    qy = np.abs(v) - (half - corner)
    outside = np.sqrt(np.maximum(qx, 0) ** 2 + np.maximum(qy, 0) ** 2)
    inside = np.minimum(np.maximum(qx, qy), 0)
    return outside + inside - corner


def make():
    n = SIZE
    y, x = np.mgrid[0:n, 0:n] + 0.5
    u, v = x / n - 0.5, 0.5 - y / n                       # studs from the cell's middle, v up
    d = rounded_square_sdf(u, v, HALF, CORNER)           # < 0 inside the stud
    rise = np.clip(-d / BEVEL, 0, 1)
    rise = rise * rise * (3 - 2 * rise)                  # smooth shoulder
    h = rise * HEIGHT
    gy, gx = np.gradient(h, 1.0 / n)                     # gy along image rows (down)
    nx, ny, nz = -gx, gy, np.ones_like(h)                # v runs up, rows run down
    norm = np.sqrt(nx * nx + ny * ny + nz * nz)
    L = np.array(LIGHT, float); L /= np.linalg.norm(L)
    shade = (nx * L[0] + ny * L[1] + nz * L[2]) / norm / L[2]   # 1 on any flat part
    f = 1 + (shade - 1) * np.where(shade > 1, LIT_GAIN, SHADE_GAIN)
    f = f + TOP_LIFT * (rise > 0.999)
    # soft shadow on the face below and left of the stud (only outside it)
    ds = rounded_square_sdf(u + SHADOW[0], v + SHADOW[0], HALF, CORNER)
    cast = np.clip(0.5 - ds / SHADOW[2], 0, 1) * (d > 0)
    f = f * (1 - SHADOW[1] * cast)
    rgba = np.zeros((n, n, 4))
    lit = f > 1
    rgba[..., :3] = np.where(lit[..., None], 255.0, 0.0)
    alpha = np.where(lit, f - 1, 1 - f)
    alpha[np.abs(f - 1) < 0.004] = 0                     # the flat face stays fully clear
    alpha = np.where(lit, np.minimum(alpha, LIT_MAX), np.minimum(alpha, SHADE_MAX))
    rgba[..., 3] = np.clip(alpha, 0, 1) * 255
    return rgba.astype(np.uint8)


if __name__ == '__main__':
    img = make()
    png = os.path.join(HERE, 'StudOverlay.png')
    Image.fromarray(img, 'RGBA').save(png)
    with open(os.path.join(HERE, 'StudOverlay.hex'), 'w') as fh:
        fh.write(f'{img.shape[1]} {img.shape[0]}\n' + img.tobytes().hex())
    a = img[..., 3]
    corner = img[:6, :6, 3].max()
    print('STUD_OK', png, 'alpha max', int(a.max()), 'clear share %.3f' % (a == 0).mean(), 'corner alpha', int(corner))
