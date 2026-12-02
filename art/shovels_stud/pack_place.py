"""Builds a preview place of the stud shovels without opening Studio.

  py pack_place.py        writes roblox/place/Lineup.model.json and builds studio/StudShovels_Preview.rbxl with Rojo

The place holds ReplicatedStorage.StudShovels (ShovelBuild, Catalog, Data) and, in Workspace.ShovelLineup, every shovel
standing on a stepped stand under the game's Candy lighting (numbers from ArtConfig.Lighting), with a name sign and a
player-sized block. The standing copies are plain anchored Parts written straight from the same data ShovelBuild
reads, with the same look numbers, so they show what ShovelBuild makes; the game itself should use ShovelBuild.
"""
import colorsys
import json
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import kit  # noqa: E402
import roster  # noqa: E402

ROJO = os.path.join(HERE, '..', '..', '.tools', 'rojo', 'rojo.exe')
PLACE_DIR = os.path.join(HERE, 'roblox', 'place')
OUT = os.path.join(HERE, 'studio', 'StudShovels_Preview.rbxl')
# the same look numbers as ShovelBuild.Look
NEON_S, NEON_V, GLASS_T, GLASS_R = 1.15, 0.78, 0.25, 0.06
RARITY = {'Common': (190, 190, 190), 'Uncommon': (96, 200, 96), 'Rare': (80, 150, 240), 'Epic': (170, 100, 240),
          'Legendary': (250, 180, 50), 'Mythic': (240, 70, 90), 'Secret': (40, 40, 48)}     # GameConfig.Rarities
FACE_PROPS = ['RightSurface', 'LeftSurface', 'TopSurface', 'BottomSurface', 'BackSurface', 'FrontSurface']
MATERIAL = {'plastic': 'Plastic', 'smooth': 'SmoothPlastic', 'neon': 'Neon', 'glass': 'Glass'}
PER_ROW, DX, DZ, STEP = 6, 7.0, 7.0, 2.5


def rgb(hex_):
    return [int(hex_[i:i + 2], 16) / 255 for i in (0, 2, 4)]


def r4(x):
    return round(x, 4) + 0.0


def part(name, size, pos, color, material='SmoothPlastic', studs_top=False, cframe=None, extra=None, cls='Part'):
    props = {'Size': [r4(v) for v in size], 'CFrame': cframe or [r4(pos[0]), r4(pos[1]), r4(pos[2]), 1, 0, 0, 0, 1, 0, 0, 0, 1],
             'Color': [round(c, 4) for c in color], 'Material': material, 'Anchored': True}
    for f in FACE_PROPS:
        props[f] = 'Studs' if (studs_top and f == 'TopSurface') else 'Smooth'
    props.update(extra or {})
    return {'Name': name, 'ClassName': cls, 'Properties': props}


def shovel_model(S, base):
    """The shovel as anchored Parts, its tip standing on `base` (x, y, z)."""
    g = (0.0, 0.0, S.grip_z)
    children = []
    for p in S.parts:
        pos = kit._rbx(kit.vsub(p['pos'], g))
        cx, cy, cz = (kit._rbx(c) for c in kit.mcols(p['R']))
        w = (base[0] + pos[0], base[1] + S.grip_z + pos[1], base[2] + pos[2])
        cf = [r4(w[0]), r4(w[1]), r4(w[2]), r4(cx[0]), r4(cy[0]), r4(cz[0]), r4(cx[1]), r4(cy[1]), r4(cz[1]), r4(cx[2]), r4(cy[2]), r4(cz[2])]
        c = rgb(S.pal[p['key']])
        extra = {'CanCollide': False, 'CastShadow': p['mat'] != 'neon'}
        if p['mat'] == 'neon':
            h, s, v = colorsys.rgb_to_hsv(*c)
            c = list(colorsys.hsv_to_rgb(h, min(1.0, s * NEON_S), v * NEON_V))
        elif p['mat'] == 'glass':
            extra.update(Transparency=GLASS_T, Reflectance=GLASS_R)
        d = part(p['name'], p['size'], w, c, MATERIAL[p['mat']], cframe=cf, extra=extra, cls='WedgePart' if p['shape'] == 'W' else 'Part')
        for f, prop in zip(kit.FACES, FACE_PROPS):
            d['Properties'][prop] = 'Studs' if f in p['studs'] else 'Smooth'
        children.append(d)
    return {'Name': S.id, 'ClassName': 'Model', 'Children': children}


def sign(S, pos):
    luck = ('x%.2f' % S.luck).rstrip('0').rstrip('.')
    label = {'Name': 'Label', 'ClassName': 'TextLabel', 'Properties': {
        'Size': {'UDim2': [[1, 0], [1, 0]]}, 'BackgroundTransparency': 1, 'Text': '%d  %s\n%s luck' % (S.tier, S.name, luck),
        'TextScaled': True, 'Font': 'FredokaOne', 'TextColor3': [1, 1, 1], 'TextStrokeTransparency': 0,
        'TextStrokeColor3': [0.08, 0.08, 0.12]}}
    gui = {'Name': 'Gui', 'ClassName': 'SurfaceGui', 'Properties': {'Face': 'Front', 'SizingMode': 'PixelsPerStud', 'PixelsPerStud': 40, 'LightInfluence': 0},
           'Children': [label]}
    # the sign lies back like a plaque at the shovel's foot, so it never hides the blade (turned 50 degrees about X)
    c50, s50 = 0.6428, 0.766
    cf = [r4(pos[0]), r4(pos[1]), r4(pos[2]), 1, 0, 0, 0, c50, -s50, 0, s50, c50]
    d = part('Sign_' + S.id, (5.0, 1.5, 0.25), pos, [c / 255 for c in RARITY[S.rarity]], cframe=cf, extra={'CanCollide': False})
    d['Children'] = [gui]
    return d


def main():
    shovels, _ = roster.load()
    rows = [shovels[i:i + PER_ROW] for i in range(0, len(shovels), PER_ROW)]
    kids = []
    width = PER_ROW * DX + 4
    kids.append(part('Ground', (width + 60, 2, len(rows) * DZ + 60), (0, -1, (len(rows) - 1) * DZ / 2), [0.33, 0.78, 0.20], 'Plastic', studs_top=True))
    for r, row in enumerate(rows):
        z = r * DZ
        h = r * STEP
        if h > 0:
            kids.append(part('Step%d' % (r + 1), (width, h, DZ), (0, h / 2, z), [0.86, 0.80, 0.66], 'Plastic', studs_top=True))
        for i, S in enumerate(row):
            x = -(i - (len(row) - 1) / 2) * DX          # tier 1 on the left for someone looking from the front (-Z)
            kids.append(shovel_model(S, (x, h, z)))
            kids.append(sign(S, (x, h + 0.5, z - DZ / 2 + 0.5)))
    # a player-sized block for scale (an R15 character is about 5.5 studs tall and 2 wide)
    kids.append(part('PlayerSize', (2, 5.5, 1), (width / 2 + 3, 2.75, -1), [0.6, 0.62, 0.7]))
    os.makedirs(PLACE_DIR, exist_ok=True)
    json.dump({'ClassName': 'Folder', 'Children': kids}, open(os.path.join(PLACE_DIR, 'ShovelLineup.model.json'), 'w', encoding='utf8'), separators=(',', ':'))
    cam = (0.0, 14.0, -34.0)
    look = (0.0, 6.5, (len(rows) - 1) * DZ / 2)
    import math
    f = tuple(look[i] - cam[i] for i in range(3))
    n = math.sqrt(sum(v * v for v in f))
    back = tuple(-v / n for v in f)                               # the camera's Z axis points backward
    right = kit.vnorm(kit.cross((0, 1, 0), back))
    up = kit.cross(back, right)
    cam_cf = [cam[0], cam[1], cam[2], r4(right[0]), r4(up[0]), r4(back[0]), r4(right[1]), r4(up[1]), r4(back[1]), r4(right[2]), r4(up[2]), r4(back[2])]
    project = {
        'name': 'StudShovels_Preview',
        'tree': {
            '$className': 'DataModel',
            'ReplicatedStorage': {'StudShovels': {'$path': 'roblox/StudShovels'}},
            'Workspace': {
                '$className': 'Workspace',
                'ShovelLineup': {'$path': 'roblox/place/ShovelLineup.model.json'},
                'Camera': {'$className': 'Camera', '$properties': {'CFrame': cam_cf, 'Focus': [look[0], look[1], look[2], 1, 0, 0, 0, 1, 0, 0, 0, 1], 'FieldOfView': 60}},
            },
            # the game's Candy lighting (ArtConfig.Lighting, read 2026-12-02)
            'Lighting': {
                '$className': 'Lighting',
                '$properties': {'ClockTime': 15, 'GeographicLatitude': -20, 'Brightness': 2.7, 'Ambient': [96 / 255, 98 / 255, 122 / 255],
                                'OutdoorAmbient': [132 / 255, 138 / 255, 166 / 255], 'ShadowSoftness': 0.15, 'GlobalShadows': True},
                'Atmosphere': {'$className': 'Atmosphere', '$properties': {'Density': 0.17, 'Offset': 0.15, 'Haze': 0.6, 'Glare': 0.1,
                                                                             'Color': [214 / 255, 222 / 255, 236 / 255], 'Decay': [176 / 255, 196 / 255, 224 / 255]}},
                'Grade': {'$className': 'ColorCorrectionEffect', '$properties': {'Contrast': 0.08, 'Saturation': 0.15, 'Brightness': 0.02}},
                'Bloom': {'$className': 'BloomEffect', '$properties': {'Intensity': 0.5, 'Size': 24, 'Threshold': 1.6}},
            },
        },
    }
    json.dump(project, open(os.path.join(HERE, 'preview.project.json'), 'w', encoding='utf8'), indent=2)
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    r = subprocess.run([ROJO, 'build', os.path.join(HERE, 'preview.project.json'), '-o', OUT], capture_output=True, text=True)
    print((r.stdout + r.stderr).strip()[-600:])
    if r.returncode != 0:
        sys.exit('rojo build failed')
    print('parts in the lineup:', sum(len(k.get('Children', [])) for k in kids if k['ClassName'] == 'Model'), '| place:', OUT, os.path.getsize(OUT), 'bytes')


if __name__ == '__main__':
    main()
