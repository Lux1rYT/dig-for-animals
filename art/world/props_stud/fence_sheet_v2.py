"""The second-round fence-level sheet for Max: py -B fence_sheet_v2.py <out/fences2 dir> -> <dir>/fence_levels_v2_sheet.png

Six tiles (3 x 2), one per level: the whole plot from above at an angle (the view players get from the path), the four
pieces under it (post, corner, bay A, bay B), the name, the pets it allows, one line on what makes it unique and how
it differs from the genre, and the parts one plot's fence takes (one part per colour of each piece; the gate is
today's on every level and is not counted). A strip along the top compares the ladder with the genre's usual one."""
import os
import sys
import json
from PIL import Image, ImageDraw, ImageFont
import fences_v2
import fence_plot as fp

root = sys.argv[1]
stats = json.load(open(os.path.join(root, 'pieces', 'stats.json')))
NOTES = {
    1: "Today's plot fence, unchanged: plank posts and two rails.",
    2: 'Giant carrots for posts, a woven wattle panel, carrot tops growing in every other bay; the biggest carrot on each corner.',
    3: 'Half-dug fossils: vertebra posts, bone rails, ribs rising out of soil heaps, crossed bones on each corner.',
    4: 'Spotted toadstools for posts, mossy log rails with little mushrooms under them; a toadstool house on each corner.',
    5: 'Rough rock pillars crowned with amethyst, rubble walls with crystals poking out; a split-open geode on each corner.',
    6: 'Golden shovels planted blade-down, walls of gold bars, coin heaps with rubies; an open treasure chest on each corner.',
}
GENRE = ('The genre\'s usual ladder (Grow a Garden\'s level rewards): wood, picket, silver, metal, jail bars, gold; '
         'shops add lanterns, flowers, vines, crystal, candy. Round 1 matched five of those. Round 2 is a ladder of '
         'what you dig up: carrots, fossils, toadstools, geodes, treasure. Every level changes the outline (not just '
         'the colour), and every corner is a landmark of its own.')
counts = fp.counts()


def parts(n):
    k = f'Fence{n}'
    get = lambda kind, fallback: stats.get(f'{k}{kind}', stats.get(f'{k}{fallback}'))['parts']
    return (counts['post'] * get('Post', 'Post') + counts['corner'] * get('Corner', 'Post') +
            counts['bayA'] * get('BayA', 'BayA') + counts['bayB'] * get('BayB', 'BayA'))


W, PAD = 620, 14
PLOT_H, PIECE = 400, W // 4
TXT = 150
font_b = ImageFont.truetype('segoeuib.ttf', 30)
font_m = ImageFont.truetype('segoeuib.ttf', 21)
font = ImageFont.truetype('arial.ttf', 19)


def wrap(d, text, f, width):
    lines, line = [], ''
    for w in text.split():
        t = (line + ' ' + w).strip()
        if d.textlength(t, font=f) > width:
            lines.append(line)
            line = w
        else:
            line = t
    return lines + [line]


def crop_plot(im):
    """the plot render, cut to its rows with content"""
    px = im.load()
    bg = px[im.width // 2, im.height - 3]
    rows = [y for y in range(im.height) if any(sum(abs(a - b) for a, b in zip(px[x, y], bg)) > 40 for x in range(0, im.width, 6))]
    y0, y1 = max(0, rows[0] - 10), min(im.height, rows[-1] + 10)
    return im.crop((0, y0, im.width, y1))


levels = fences_v2.levels()
sw = 3 * W + 4 * PAD
probe = ImageDraw.Draw(Image.new('RGB', (10, 10)))
genre_lines = wrap(probe, GENRE, font, sw - 2 * PAD)
top = 70 + len(genre_lines) * 25 + 16
tile_h = PLOT_H + PIECE + TXT
sheet = Image.new('RGB', (sw, top + 2 * (tile_h + PAD) + 10), (30, 32, 38))
d = ImageDraw.Draw(sheet)
d.text((PAD, 14), 'Plot fence levels, round 2: six looks, 10 to 20 pets (style sheet, nothing imported)', fill=(255, 255, 255), font=font_b)
for j, line in enumerate(genre_lines):
    d.text((PAD, 62 + j * 25), line, fill=(214, 220, 232), font=font)
today = parts(1)
for i, (mod_name, m) in enumerate(levels):
    n = i + 1
    x0 = PAD + (i % 3) * (W + PAD)
    y0 = top + (i // 3) * (tile_h + PAD)
    plot = crop_plot(Image.open(os.path.join(root, 'views', 'render', f'Fence{n}Plot.png')).convert('RGB'))
    s = min(W / plot.width, PLOT_H / plot.height)
    plot = plot.resize((int(plot.width * s), int(plot.height * s)), Image.LANCZOS)
    d.rectangle((x0, y0, x0 + W, y0 + PLOT_H), fill=plot.getpixel((2, plot.height - 2)))
    sheet.paste(plot, (x0 + (W - plot.width) // 2, y0 + (PLOT_H - plot.height) // 2))
    kinds = ('Post', 'Corner', 'BayA', 'BayB')
    for k, kind in enumerate(kinds):
        p = os.path.join(root, 'pieces', 'render', f'Fence{n}{kind}.png')
        if not os.path.exists(p):
            p = os.path.join(root, 'pieces', 'render', f'Fence{n}{"Post" if kind == "Corner" else "BayA"}.png')
        im = Image.open(p).convert('RGB').resize((PIECE, PIECE), Image.LANCZOS)
        sheet.paste(im, (x0 + k * PIECE, y0 + PLOT_H))
    ty = y0 + PLOT_H + PIECE + 8
    d.text((x0 + 4, ty), f'{n}  {m.NAME}', fill=(255, 255, 255), font=font_m)
    d.text((x0 + W - 4, ty + 2), f'{8 + 2 * n} pets', fill=(255, 214, 102), font=font_m, anchor='ra')
    for j, line in enumerate(wrap(d, NOTES[n], font, W - 8)[:3]):
        d.text((x0 + 4, ty + 32 + j * 23), line, fill=(214, 220, 232), font=font)
    pc = parts(n)
    d.text((x0 + 4, ty + 32 + 3 * 23 + 2), f'{pc} parts a plot ({pc / today:.1f} x today), gate unchanged',
           fill=(150, 160, 178), font=font)
out = os.path.join(root, 'fence_levels_v2_sheet.png')
sheet.save(out)
print('SHEET', out, sheet.size, {n + 1: parts(n + 1) for n in range(len(levels))})
