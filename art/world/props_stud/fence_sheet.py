"""The fence-level style sheet for Max: py fence_sheet.py <views out dir> <pieces out dir> -> <views>/render/fence_levels_sheet.png

Six tiles (3 x 2), one per level: the render of the plot's front (a gate between a bay and a post on each side), the
name, the pets it allows, one line on the look and the parts and triangles one plot's whole fence takes. Under them
the six side by side, front-on, at one scale with a player-sized block. Counts: a plot's fence is 25 posts, 26 bays
and the gate, plus the 4 unseen collision boxes the hub's swap puts on the gate (gen/PropSwap.fence)."""
import os
import sys
import json
from PIL import Image, ImageDraw, ImageFont
import fences

views, pieces = sys.argv[1], sys.argv[2]
stats = json.load(open(os.path.join(pieces, 'stats.json')))
NOTES = {
    1: "Today's plot fence, unchanged: plank posts, two rails, the gate in the plot's colour.",
    2: 'Painted white pickets in a small scallop; an arched bar in the plot colour over the gate.',
    3: 'Mine timbers, a sagging rope and hanging lanterns; the gate is a mine entrance with a shovel-and-pick sign.',
    4: 'Cream stone wall under a pink blossom hedge, a blossom arch over the gate (Blossom Valley).',
    5: 'Dark cave stone with glowing crystal shards; two crystal pillars at the gate (Crystal Falls).',
    6: 'Gold balusters, ruby-topped posts, an emerald in each bay, a diamond on the golden arch.',
}
TODAY = 25 * stats['Fence1Post']['parts'] + 26 * stats['Fence1Bay']['parts'] + stats['Fence1Gate']['parts'] + 4
W, H, PAD, TXT = 620, 470, 14, 116
font_b = ImageFont.truetype('segoeuib.ttf', 30)
font = ImageFont.truetype('arial.ttf', 19)
font_s = ImageFont.truetype('arial.ttf', 17)
lineup = Image.open(os.path.join(views, 'render', 'lineup.png')).convert('RGB')
px = lineup.load()
bg = px[5, 5]
rows = [y for y in range(lineup.height) if any(sum(abs(a - b) for a, b in zip(px[x, y], bg)) > 30 for x in range(0, lineup.width, 4))]
lineup = lineup.crop((0, max(0, rows[0] - 30), lineup.width, min(lineup.height, rows[-1] + 30)))   # only the props' rows
lw = 3 * W + 4 * PAD
lineup = lineup.resize((lw, int(lineup.height * lw / lineup.width)), Image.LANCZOS)
top = 74
sheet = Image.new('RGB', (lw, top + 2 * (H + TXT + PAD) + lineup.height + 60), (30, 32, 38))
d = ImageDraw.Draw(sheet)
d.text((PAD, 16), 'Plot fence levels: six looks, 10 to 20 pets (style sheet, nothing imported)', fill=(255, 255, 255), font=font_b)
for i, n in enumerate(sorted(fences.LEVELS)):
    name = fences.LEVELS[n][0]
    im = Image.open(os.path.join(views, 'render', f'Fence{n}View.png')).convert('RGB')
    im = im.crop((0, 85, 640, 85 + int(640 * H / W))).resize((W, H), Image.LANCZOS)
    x, y = PAD + (i % 3) * (W + PAD), top + (i // 3) * (H + TXT + PAD)
    sheet.paste(im, (x, y))
    p, b, g = (stats[f'Fence{n}{k}'] for k in ('Post', 'Bay', 'Gate'))
    parts = 25 * p['parts'] + 26 * b['parts'] + g['parts'] + 4
    tris = 25 * p['tris'] + 26 * b['tris'] + g['tris']
    d.text((x + 6, y + H + 6), f'Lv {n}  {name}  ({8 + 2 * n} pets)', fill=(255, 230, 120), font=font_b)
    words, lines = NOTES[n].split(), ['']
    for w in words:
        trial = (lines[-1] + ' ' + w).strip()
        if d.textlength(trial, font=font_s) > W - 12:
            lines.append(w)
        else:
            lines[-1] = trial
    for k, line in enumerate(lines[:2]):
        d.text((x + 6, y + H + 44 + 20 * k), line, fill=(230, 230, 230), font=font_s)
    d.text((x + 6, y + H + 88), f'One plot: {parts} parts ({parts / TODAY:.1f}x today), {tris:,} triangles; six plots: {6 * parts:,} parts',
           fill=(170, 210, 255), font=font_s)
y = top + 2 * (H + TXT + PAD)
d.text((PAD, y + 6), 'Front-on, one scale, levels 1 to 6 left to right; the grey block is a player (5.5 studs). The gate shows one plot colour (teal).',
       fill=(220, 220, 220), font=font)
sheet.paste(lineup, (0, y + 40))
path = os.path.join(views, 'render', 'fence_levels_sheet.png')
sheet.save(path)
print('SHEET_OK', path, sheet.size)
