"""One-page roster and odds sheet for Max's sign-off, readable on a phone (one tall column, 1080 px wide).
py roster_sheet.py  ->  out/roster_sheet/roster_odds_sheet.png
Reads roster_odds.csv (every animal: biome, tier, 1 in N), rare_sizes.csv and the size and mutation rows of
src/Shared/GameConfig.luau (chance = weight %, income multiplier). The five rows the blind review moved (2026-12-07)
are listed in MOVED below with what changed. Nothing here changes the game."""
import os, csv, re, math
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
OUT = os.path.join(HERE, 'out', 'roster_sheet')
FONTS = r'C:\Windows\Fonts'
F = lambda name, size: ImageFont.truetype(os.path.join(FONTS, name), size)
REG, BOLD, SEMI = 'segoeui.ttf', 'segoeuib.ttf', 'seguisb.ttf'

W, M = 1080, 36                                         # width, side margin
BG, INK, SOFT, LINE = (24, 26, 33), (240, 242, 247), (160, 166, 180), (48, 52, 64)
MARK_BG, MARK_INK = (66, 58, 24), (255, 214, 90)
NEW_BG, NEW_INK = (22, 60, 58), (110, 240, 215)
TIER = {                                                # GameConfig.Rarities colours
    'Common': (190, 190, 190), 'Uncommon': (96, 200, 96), 'Rare': (80, 150, 240), 'Epic': (170, 100, 240),
    'Legendary': (250, 180, 50), 'Mythic': (240, 70, 90), 'Secret': (30, 30, 30), 'Divine': (255, 240, 160),
    'Celestial': (120, 220, 255)}
ORDER = list(TIER)
NEW = {'GarnetCentipede', 'CaramelCamel', 'SoapWalrus', 'SunfrillLizard', 'OrbitChameleon', 'NebulaRam', 'MoonTardigrade',
       'RoverTortoise', 'AbyssAmmonite'}            # imaginary animals added 2026-12-07 (Max let the animals chat pick)
MOVED = {                                               # the blind review's five moves (Master Tracker, 2026-12-07)
    'Ghost': 'Secret to Uncommon',
    'BurrowWyrm': "made Cheddar Moon's Secret",
    'VoidPup': 'Celestial to Epic',
    'Narwhal': 'swapped tiers with Plesiosaurus (now Epic)',
    'Plesiosaurus': 'swapped tiers with Narwhal (now Rare)'}
BIOME_TINT = [(232, 120, 170), (110, 200, 230), (226, 170, 100), (120, 230, 200), (120, 190, 255),
              (255, 120, 70), (200, 170, 110), (150, 130, 255), (250, 200, 80), (110, 140, 255)]


def config_rows(table):
    """the { id = ..., weight = ..., income = ... } rows of GameConfig.<table>"""
    src = open(os.path.join(REPO, 'src', 'Shared', 'GameConfig.luau'), encoding='utf-8').read()
    body = src[src.index('GameConfig.%s = {' % table):]
    body = body[:body.index('\n}')]
    rows = []
    for m in re.finditer(r'\{ id = "(\w+)".*?weight = ([\d.]+), income = ([\d.]+)(?:, scale = ([\d.]+))?', body):
        rows.append(dict(id=m.group(1), weight=float(m.group(2)), income=float(m.group(3)), scale=m.group(4)))
    return rows


def one_in(pct):
    return '1 in {:,}'.format(int(round(100.0 / pct)))


def star(d, cx, cy, r, fill):
    pts = [(cx + (r if i % 2 == 0 else r * 0.45) * math.sin(math.pi * i / 5), cy - (r if i % 2 == 0 else r * 0.45) * math.cos(math.pi * i / 5)) for i in range(10)]
    d.polygon(pts, fill=fill)


def new_tag(d, x, cy):
    f = ImageFont.truetype(os.path.join(FONTS, BOLD), 20)
    d.rounded_rectangle((x, cy - 15, x + 72, cy + 15), radius=15, fill=NEW_INK)
    d.text((x + 36, cy), 'NEW', font=f, fill=(16, 40, 38), anchor='mm')


def chip(d, x_right, y, h, tier, font):
    tw = d.textlength(tier, font=font); pad = 14; x0 = x_right - tw - 2 * pad
    col = TIER[tier]; ink = (255, 255, 255) if tier in ('Secret', 'Epic', 'Rare', 'Mythic') else (20, 22, 28)
    d.rounded_rectangle((x0, y, x_right, y + h), radius=h // 2, fill=col, outline=(90, 94, 108) if tier == 'Secret' else None, width=2)
    d.text((x0 + pad, y + h / 2), tier, font=font, fill=ink, anchor='lm')


def build():
    roster = list(csv.DictReader(open(os.path.join(HERE, 'roster_odds.csv'), encoding='utf-8-sig')))
    for r in roster:
        assert r['tier'] in TIER, r
    for k in MOVED:
        assert any(r['id'] == k for r in roster), k
    sizes, muts = config_rows('Sizes'), config_rows('Mutations')
    rare = {r['id']: r for r in csv.DictReader(open(os.path.join(HERE, 'rare_sizes.csv'), encoding='utf-8-sig'))}
    biomes = sorted({(int(r['biome']), r['biome_name']) for r in roster})

    f_title, f_sub, f_head = F(BOLD, 50), F(REG, 27), F(BOLD, 34)
    f_name, f_odds, f_chip, f_note, f_small = F(SEMI, 30), F(SEMI, 29), F(SEMI, 22), F(REG, 22), F(REG, 24)
    RH, NOTE, HH, CH = 46, 30, 64, 32
    CHIP_R = W - M - 16 - 345                           # the chips' right edge: room for 1 in 5,000,000,000,000

    # height first, then draw
    h = 250 + 70 + 70
    for b, _ in biomes:
        rs = [r for r in roster if int(r['biome']) == b]
        h += HH + len(rs) * RH + sum(NOTE for r in rs if r['id'] in MOVED) + 18
    h += 90 + 64 + len(sizes) * 58 + 40 + 90 + 64 + 2 * 50 + 120
    im = Image.new('RGB', (W, h), BG); d = ImageDraw.Draw(im)

    y = 34
    d.text((M, y), 'Dig for Animals: roster and odds', font=f_title, fill=INK); y += 70
    d.text((M, y), '%d animals in %d biomes, real odds (Max, 2026-12-07).' % (len(roster), len(biomes)), font=f_sub, fill=SOFT); y += 38
    d.text((M, y), '"1 in N" = the real chance at the top of its biome, plain shovel;', font=f_sub, fill=SOFT); y += 36
    d.text((M, y), "nothing rarer than 1 in 10 million; each Common is the fallback.", font=f_sub, fill=SOFT); y += 50
    d.rounded_rectangle((M, y, W - M, y + 52), radius=12, fill=MARK_BG)
    star(d, M + 34, y + 26, 15, MARK_INK)
    d.text((M + 60, y + 26), '= moved by the blind review (5 rows)', font=f_name, fill=MARK_INK, anchor='lm'); y += 70
    d.rounded_rectangle((M, y, W - M, y + 52), radius=12, fill=NEW_BG)
    new_tag(d, M + 16, y + 26)
    d.text((M + 100, y + 26), '= new imaginary animal (%d rows)' % sum(r['id'] in NEW for r in roster), font=f_name, fill=NEW_INK, anchor='lm'); y += 70
    x = M                                                # tier legend, two lines of chips
    for t in ORDER:
        tw = d.textlength(t, font=f_chip) + 28 + 10
        if x + tw > W - M: x = M; y += CH + 10
        chip(d, x + tw - 10, y, CH, t, f_chip); x += tw
    y += CH + 26

    for b, name in biomes:
        rs = sorted([r for r in roster if int(r['biome']) == b], key=lambda r: float(r['odds_n']))
        tint = BIOME_TINT[(b - 1) % len(BIOME_TINT)]
        d.rounded_rectangle((M, y, W - M, y + HH - 10), radius=12, fill=tuple(int(c * 0.35 + 30) for c in tint))
        d.rectangle((M, y, M + 10, y + HH - 10), fill=tint)
        d.text((M + 26, y + (HH - 10) / 2), '%d  %s' % (b, name), font=f_head, fill=INK, anchor='lm')
        d.text((W - M - 20, y + (HH - 10) / 2), '%d animals' % len(rs), font=f_small, fill=INK, anchor='rm')
        y += HH
        for i, r in enumerate(rs):
            moved = r['id'] in MOVED; rh = RH + (NOTE if moved else 0)
            new = r['id'] in NEW
            if moved:
                d.rounded_rectangle((M, y, W - M, y + rh - 4), radius=10, fill=MARK_BG)
            elif new:
                d.rounded_rectangle((M, y, W - M, y + rh - 4), radius=10, fill=NEW_BG)
            elif i % 2:
                d.rectangle((M, y, W - M, y + rh - 4), fill=(30, 33, 41))
            label = r['title'] + ('  (fallback)' if r['fallback'] == 'true' else '')
            cy = y + RH / 2 - 2
            if moved:
                star(d, M + 30, cy, 13, MARK_INK)
            if new:
                new_tag(d, M + 12, cy)
            d.text((M + (52 if moved else 96 if new else 16), cy), label, font=f_name, fill=MARK_INK if moved else NEW_INK if new else INK, anchor='lm')
            d.text((W - M - 16, cy), r['odds'], font=f_odds, fill=INK, anchor='rm')
            chip(d, CHIP_R, cy - CH / 2, CH, r['tier'], f_chip)
            if moved:
                d.text((M + 52, y + RH + NOTE / 2 - 6), 'blind review: ' + MOVED[r['id']], font=f_note, fill=MARK_INK, anchor='lm')
            y += rh
        y += 18

    # ---- sizes ----
    y += 30
    d.text((M, y), 'Sizes (every animal can roll one)', font=f_head, fill=INK); y += 52
    cols = (M + 16, M + 300, M + 600, M + 830)
    for cx, t in zip(cols, ('Size', 'Chance', 'Income', 'Scale')):
        d.text((cx, y), t, font=f_small, fill=SOFT)
    y += 40; d.line((M, y, W - M, y), fill=LINE, width=2); y += 8
    for s in sizes:
        new = s['id'] in rare
        if new:
            d.rounded_rectangle((M, y, W - M, y + 50), radius=10, fill=(40, 46, 66))
        d.text((cols[0], y + 25), s['id'] + ('  (rare)' if new else ''), font=f_name, fill=INK, anchor='lm')
        d.text((cols[1], y + 25), '%g%%' % round(s['weight'], 1) if s['id'] == 'Normal' else '%g%% (%s)' % (s['weight'], one_in(s['weight'])), font=f_odds, fill=INK, anchor='lm')
        d.text((cols[2], y + 25), 'x%g' % s['income'], font=f_odds, fill=INK, anchor='lm')
        d.text((cols[3], y + 25), 'x%g' % float(s['scale']), font=f_odds, fill=INK, anchor='lm')
        y += 58
    d.text((M, y + 4), 'Rare sizes add rings, hovering cubes and (Titan) a light beam; looks approved 2026-12-07.', font=f_note, fill=SOFT)
    y += 50

    # ---- the two new mutations ----
    y += 30
    d.text((M, y), 'New mutations (your numbers, 2026-12-07)', font=f_head, fill=INK); y += 52
    for cx, t in zip(cols, ('Mutation', 'Chance', 'Income', '')):
        d.text((cx, y), t, font=f_small, fill=SOFT)
    y += 40; d.line((M, y, W - M, y), fill=LINE, width=2); y += 8
    for m in muts:
        if m['id'] in ('Silver', 'Ruby'):
            d.text((cols[0], y + 22), m['id'], font=f_name, fill=INK, anchor='lm')
            d.text((cols[1], y + 22), '%g%% (%s)' % (m['weight'], one_in(m['weight'])), font=f_odds, fill=INK, anchor='lm')
            d.text((cols[2], y + 22), 'x%g' % m['income'], font=f_odds, fill=INK, anchor='lm')
            y += 50
    y += 20
    d.text((M, y), 'Source: art/animals_stud/roster_odds.csv and src/Shared/GameConfig.luau', font=f_note, fill=SOFT)
    y += 60
    im = im.crop((0, 0, W, y))
    os.makedirs(OUT, exist_ok=True); p = os.path.join(OUT, 'roster_odds_sheet.png'); im.save(p, optimize=True)
    print(p, im.size)


if __name__ == '__main__':
    build()
