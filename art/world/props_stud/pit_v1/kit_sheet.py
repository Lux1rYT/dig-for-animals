"""Compose the pit kit's contact sheet: today's part dressing and the stud mesh kit in place, from the world chat's two
cameras (Plot 1's spawn, cropped round the pit and enlarged; the pit edge, cropped to the far wall), the sample's close
view, and the seven pieces with their sizes and triangles.

  py -B pit_v1/kit_sheet.py <kit out dir>        (the build's out dir; kit_scene.py wrote <out>/scene)"""
import json
import os
import sys
from PIL import Image, ImageDraw, ImageFont

D = sys.argv[1]
S = os.path.join(D, 'scene')
W = 1358
F = ImageFont.truetype('arialbd.ttf', 26)
f = ImageFont.truetype('arial.ttf', 20)
s16 = ImageFont.truetype('arial.ttf', 16)
INK, SOFT = (40, 30, 20), (90, 80, 70)
SPAWN_CROP = (260, 255, 1100, 435)      # round the pit in the spawn view (1358 x 764)
EDGE_CROP = (0, 250, 1358, 470)         # the far wall in the pit-edge view

stats = json.load(open(os.path.join(D, 'stats.json')))
manifest = json.load(open(os.path.join(D, 'manifest.json')))
rows = []


def band(label, ims):
    rows.append(('label', label))
    rows.extend(('image', im) for im in ims)


def spawn(version):
    im = Image.open(os.path.join(S, f'{version}_spawn.png')).convert('RGB').crop(SPAWN_CROP)
    return im.resize((W, round(W * im.height / im.width)), Image.LANCZOS)


def edge(version):
    return Image.open(os.path.join(S, f'{version}_pitedge.png')).convert('RGB').crop(EDGE_CROP)


def pair(view):
    half = W // 2
    out = Image.new('RGB', (W, 382), (250, 247, 240))
    for col, version in enumerate(('parts', 'mesh')):
        im = Image.open(os.path.join(S, f'{version}_{view}.png')).convert('RGB')
        out.paste(im.resize((half - 4, round((half - 4) * im.height / im.width)), Image.LANCZOS), (col * half + 2, 0))
    return out


def pieces():
    names = list(stats)
    cell = W // len(names)
    out = Image.new('RGB', (W, cell + 62), (250, 247, 240))
    d = ImageDraw.Draw(out)
    for i, n in enumerate(names):
        im = Image.open(os.path.join(D, 'render', n + '.png')).convert('RGB').resize((cell - 6, cell - 6), Image.LANCZOS)
        out.paste(im, (i * cell + 3, 0))
        lo, hi = manifest['props'][n]['lo'], manifest['props'][n]['hi']
        size = (hi[0] - lo[0], hi[2] - lo[2], hi[1] - lo[1])            # Roblox X, Y, Z
        d.text((i * cell + 4, cell), n.replace('Pit', ''), font=ImageFont.truetype('arialbd.ttf', 16), fill=INK)
        d.text((i * cell + 4, cell + 20), ' x '.join(f'{v:g}' for v in (round(s, 1) for s in size)), font=s16, fill=SOFT)
        d.text((i * cell + 4, cell + 40), f"{stats[n]['tris']} triangles", font=s16, fill=SOFT)
    return out


band("From Plot 1's spawn (the spec's camera, about 130 studs from the far wall), cropped round the pit: today's parts, then the meshes",
     [spawn('parts'), spawn('mesh')])
band('From the path near the rim: today (left) and the meshes (right)', [pair('close')])
band("From the pit edge at Plot 1's arrival, across to Plot 4's spill and the wall spills: today's parts, then the meshes",
     [edge('parts'), edge('mesh')])
total = sum(v['tris'] for v in stats.values())
band(f'The seven pieces (Roblox size X x Y x Z in studs). In the world: 6 of each plot piece and 18 wall spills, about 9,500 triangles in all',
     [pieces()])

H = 60 + sum(34 if k == 'label' else v.height + 8 for k, v in rows) + 10
sheet = Image.new('RGB', (W, H), (250, 247, 240))
d = ImageDraw.Draw(sheet)
d.text((16, 14), "Pit dressing kit: PitDressing v6's parts, and the stud mesh kit in their place (Plot 1)", font=F, fill=INK)
y = 60
for kind, v in rows:
    if kind == 'label':
        d.text((16, y + 4), v, font=f, fill=(60, 50, 40))
        y += 34
    else:
        sheet.paste(v, (0, y))
        y += v.height + 8
p = os.path.join(D, 'pit_kit_sheet.png')
sheet.save(p)
print(p, sheet.size, total, 'triangles in the kit')
