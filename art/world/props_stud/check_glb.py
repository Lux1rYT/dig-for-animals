"""Re-open the exported GLB (plain Python, no Blender) and check what Roblox's 3D Importer will get:
every manifest part present as a mesh with its prop as parent node, positions + normals + UVs, no vertex colours
(Roblox multiplies them in), one material whose base colour texture is the stud overlay with its alpha kept, and the
triangle counts. Writes glb_check.json beside the GLB. Exit 1 on any FAIL.

  py check_glb.py <out dir>
"""
import io
import os
import sys
import json
import struct
from PIL import Image

out = sys.argv[1]
manifest = json.load(open(os.path.join(out, 'manifest.json')))
path = os.path.join(out, manifest.get('glb', 'PropKit.glb'))
data = open(path, 'rb').read()
magic, version, length = struct.unpack_from('<III', data, 0)
assert magic == 0x46546C67 and length == len(data), 'not a GLB'
off = 12
chunks = []
while off < len(data):
    clen, ctype = struct.unpack_from('<II', data, off)
    chunks.append((ctype, data[off + 8: off + 8 + clen]))
    off += 8 + clen
gltf = json.loads(chunks[0][1])
binary = chunks[1][1] if len(chunks) > 1 else b''
fails, notes = [], []

nodes = gltf['nodes']
meshes = gltf['meshes']
parent = {}
for i, n in enumerate(nodes):
    for c in n.get('children', []):
        parent[c] = i
by_name = {n['name']: i for i, n in enumerate(nodes)}
tris_total = 0
for prop, info in manifest['props'].items():
    if prop not in by_name:
        fails.append(f'no node for prop {prop}')
        continue
    for part in info['parts']:
        nid = by_name.get(part['name'])
        if nid is None:
            fails.append(f'no node {part["name"]}')
            continue
        if parent.get(nid) != by_name[prop]:
            fails.append(f'{part["name"]} is not under {prop}')
        mesh = meshes[nodes[nid]['mesh']]
        tris = 0
        for prim in mesh['primitives']:
            attrs = prim['attributes']
            for need in ('POSITION', 'NORMAL', 'TEXCOORD_0'):
                if need not in attrs:
                    fails.append(f'{part["name"]}: no {need}')
            if any(a.startswith('COLOR_') for a in attrs):
                fails.append(f'{part["name"]}: vertex colours in the file')
            idx = gltf['accessors'][prim['indices']]
            tris += idx['count'] // 3
        tris_total += tris
        if tris != part['tris']:
            fails.append(f'{part["name"]}: {tris} triangles, manifest says {part["tris"]}')

mats = gltf.get('materials', [])
if len(mats) != 1:
    fails.append(f'{len(mats)} materials (want one shared)')
else:
    pbr = mats[0].get('pbrMetallicRoughness', {})
    tex = pbr.get('baseColorTexture')
    if not tex:
        fails.append('the material has no base colour texture')
    else:
        img = gltf['images'][gltf['textures'][tex['index']]['source']]
        view = gltf['bufferViews'][img['bufferView']]
        raw = binary[view.get('byteOffset', 0): view.get('byteOffset', 0) + view['byteLength']]
        im = Image.open(io.BytesIO(raw))
        notes.append(f'texture {img.get("mimeType")} {im.size} {im.mode}')
        if im.mode != 'RGBA':
            fails.append(f'texture lost its alpha ({im.mode})')
        else:
            a = im.getchannel('A')
            if a.getextrema()[1] == 0 or a.getextrema()[0] != 0:
                fails.append(f'texture alpha range {a.getextrema()} (want clear pixels and visible ones)')
    if mats[0].get('alphaMode', 'OPAQUE') != 'OPAQUE':
        fails.append(f'alphaMode {mats[0].get("alphaMode")} (the importer may make parts see-through)')
    if mats[0].get('emissiveTexture') or any(mats[0].get('emissiveFactor', [0, 0, 0])):
        fails.append('emission in the material')

report = dict(file=path, bytes=len(data), meshes=len(meshes), nodes=len(nodes), tris=tris_total, notes=notes, fails=fails)
json.dump(report, open(os.path.join(out, 'glb_check.json'), 'w'), indent=1)
for n in notes:
    print('NOTE', n)
for f in fails:
    print('FAIL', f)
print('GLB_CHECK', 'FAIL' if fails else 'OK', f'{len(meshes)} meshes, {tris_total} triangles, {len(data)} bytes')
sys.exit(1 if fails else 0)
