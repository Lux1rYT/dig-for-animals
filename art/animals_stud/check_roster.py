"""Check the roster table (roster_odds.csv) and the rare sizes table (rare_sizes.csv) before they go to the game.

The roster is the review copy of where every stud animal lives and how rare it is; the game-code chat imports it into
GameConfig (tools/roster_odds.py -> src/Shared/RosterOdds.luau). This script reads only; it changes nothing.

FAIL = the game-code chat's import or the D3 roll would be wrong. WARN = the table is valid, but something about the
model or the game today does not match it (a look question, not a data error). INFO = numbers for the review.

Rules, from the game-code chat's format (2026-12-02) and the odds note (Dig for Animals - Odds and Rarity):
  columns           id,title,biome,biome_name,tier,odds_n,odds,min_level,fallback,moved,why
  ids               every name on roster.txt once, each with a Data module, a Catalog row and a real_sizes.csv row
  title             the Catalog's title
  biome, name       1 to 10, the name in art/world/bible_data_v003.json
  odds_n            an integer written in full (digits only); odds = "1 in " + odds_n with thousands commas
  fallback          exactly one per biome, a Common, odds_n 2
  min_level         blank (= 1) or 1 to 3
  tiers             every biome has each tier from Common up to its rarest (no gaps); odds_n rises strictly with tier
                    and inside a tier; Common to Epic inside their tier's band (Legendary and up have none since real
                    odds); a tier first appears in its first biome
  real odds         (Max, 2026-12-07) 1 in N is the real chance at the top of the animal's own biome with a plain shovel
                    (depth luck restarts at x1 in every biome): nothing rarer than 1 in 10,000,000 (the cap), 1 in a
                    million or rarer only in biomes 9 and 10 (since the biome 7-10 speed-up, same day)
  rarest            each biome's rarest animal at the real-odds number, rising biome by biome
  moved             for the game's 29 animals, what changed from GameConfig's ANIMAL_ROWS ("B05 to B02, Common to
                    Uncommon"); blank for the others
  rare sizes        Massive, Colossal, Titan; odds_n 200 / 2,000 / 20,000; the same odds, income and scale as
                    GameConfig.Sizes

Usage: py check_roster.py   (exit code 1 if anything FAILs)
"""
import csv
import io
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
ROSTER = os.path.join(HERE, 'roster_odds.csv')
SIZES = os.path.join(HERE, 'rare_sizes.csv')
ROSTER_TXT = os.path.join(HERE, 'roster.txt')
REAL = os.path.join(HERE, 'real_sizes.csv')
PKG = os.path.join(HERE, 'roblox', 'StudAnimals')
BIBLE = os.path.join(REPO, 'art', 'world', 'bible_data_v003.json')
GAMECONFIG = os.path.join(REPO, 'src', 'Shared', 'GameConfig.luau')

COLUMNS = ['id', 'title', 'biome', 'biome_name', 'tier', 'odds_n', 'odds', 'min_level', 'fallback', 'moved', 'why']
SIZE_COLUMNS = ['id', 'name', 'odds_n', 'odds', 'income_mult', 'scale', 'look']
TIERS = ['Common', 'Uncommon', 'Rare', 'Epic', 'Legendary', 'Mythic', 'Secret', 'Divine', 'Celestial']
# The odds note's bands (base 1 in N at x1 luck) and the biome each tier first appears in. Since real odds
# (2026-12-07) only Common to Epic keep a band: the rarer tiers are spread up to each biome's rarest.
BANDS = {'Common': (2, 2), 'Uncommon': (4, 20), 'Rare': (25, 300), 'Epic': (500, 5000)}
CAP = 10000000                       # nothing rarer than 1 in 10,000,000
MILLION_FROM = 9                     # 1 in a million or rarer only from biome 9 (biome 7-10 speed-up, 2026-12-07)
FIRST_BIOME = {'Legendary': 2, 'Mythic': 4, 'Secret': 6, 'Divine': 8, 'Celestial': 10}
# Each biome's rarest, 1 in N: real odds (Max, 2026-12-07, through the master chat; biome 1 unchanged), biomes 7-10 made
# a bit faster the same day ("make it a bit faster for the 7-10": 250k / 1M / 3M / 10M became these)
RAREST = {1: 2000, 2: 10000, 3: 20000, 4: 35000, 5: 60000, 6: 120000, 7: 200000,
          8: 600000, 9: 1500000, 10: 4000000}
RARE_SIZES = [('Massive', 200), ('Colossal', 2000), ('Titan', 20000)]

fails, warns, infos = [], [], []


def fail(msg):
    fails.append(msg)


def warn(msg):
    warns.append(msg)


def info(msg):
    infos.append(msg)


def read_csv(path):
    with io.open(path, encoding='utf-8', newline='') as handle:
        reader = csv.DictReader(handle)
        return reader.fieldnames, list(reader)


def odds_text(n):
    return '1 in {:,}'.format(n)


def catalog():
    """id -> {title, rarity, tier} from the packed Catalog.luau."""
    out = {}
    text = io.open(os.path.join(PKG, 'Catalog.luau'), encoding='utf-8').read()
    for m in re.finditer(r'^\s*(\w+) = \{ title = "([^"]*)", rarity = "(\w+)", tier = "(\w+)"', text, re.M):
        out[m.group(1)] = {'title': m.group(2), 'rarity': m.group(3), 'tier': m.group(4)}
    return out


def glow_keys(name):
    """The model's Neon colour keys, from its Data module."""
    text = io.open(os.path.join(PKG, 'Data', name + '.luau'), encoding='utf-8').read()
    m = re.search(r'^\s*Glow = \{([^}]*)\}', text, re.M)
    return re.findall(r'(\w+) = true', m.group(1)) if m else []


def game_rows():
    """GameConfig's ANIMAL_ROWS (the game's 29 today): id -> (layer, rarity); Roll.oneIn; the Sizes rows."""
    text = io.open(GAMECONFIG, encoding='utf-8').read()
    block = text[text.index('local ANIMAL_ROWS'):text.index('GameConfig.Animals = {}')]
    rows = {m.group(1): (int(m.group(2)), m.group(3))
            for m in re.finditer(r'\{ "(\w+)", "[^"]*", (\d+), "(\w+)"', block)}
    roll = text[text.index('GameConfig.Roll = {'):]
    roll = roll[roll.index('oneIn = {'):]
    roll = roll[:roll.index('\n\t},')]
    one_in = {m.group(1): int(m.group(2)) for m in re.finditer(r'(\w+) = (\d+)', roll)}
    sizes_block = text[text.index('GameConfig.Sizes = {'):]
    sizes_block = sizes_block[:sizes_block.index('\n}')]
    sizes = {}
    for m in re.finditer(r'id = "(\w+)".*?weight = ([\d.]+), income = ([\d.]+), scale = ([\d.]+)', sizes_block):
        sizes[m.group(1)] = (float(m.group(2)), float(m.group(3)), float(m.group(4)))
    return rows, one_in, sizes


def check_roster():
    fields, rows = read_csv(ROSTER)
    if fields != COLUMNS:
        fail('roster columns are %s, expected %s' % (fields, COLUMNS))
        return rows
    accepted = [l.strip() for l in io.open(ROSTER_TXT, encoding='utf-8')
                if l.strip() and not l.lstrip().startswith('#')]
    cat = catalog()
    _, real = read_csv(REAL)
    real_ids = {r['name'] for r in real}
    bible = json.load(io.open(BIBLE, encoding='utf-8'))
    names = {i + 1: b['name'] for i, b in enumerate(bible['biomes'])}
    game, game_one_in, _ = game_rows()

    seen = {}
    for i, r in enumerate(rows, start=2):
        rid = r['id']
        where = 'line %d (%s)' % (i, rid)
        if rid in seen:
            fail('%s: id repeated (first on line %d)' % (where, seen[rid]))
        seen[rid] = i
        if rid not in accepted:
            fail('%s: not on roster.txt' % where)
        if not os.path.exists(os.path.join(PKG, 'Data', rid + '.luau')):
            fail('%s: no Data module in roblox/StudAnimals/Data' % where)
        if rid not in cat:
            fail('%s: no Catalog row' % where)
        elif cat[rid]['title'] != r['title']:
            fail('%s: title "%s", the Catalog says "%s"' % (where, r['title'], cat[rid]['title']))
        if rid not in real_ids:
            fail('%s: no row in real_sizes.csv' % where)
        if not r['biome'].isdigit() or not 1 <= int(r['biome']) <= 10:
            fail('%s: biome "%s" is not 1 to 10' % (where, r['biome']))
            continue
        b = int(r['biome'])
        if r['biome_name'] != names.get(b):
            fail('%s: biome_name "%s", the bible says "%s"' % (where, r['biome_name'], names.get(b)))
        if r['tier'] not in TIERS:
            fail('%s: tier "%s" is not one of %s' % (where, r['tier'], TIERS))
            continue
        if not re.fullmatch(r'[1-9][0-9]*', r['odds_n']):
            fail('%s: odds_n "%s" is not an integer written in full' % (where, r['odds_n']))
            continue
        n = int(r['odds_n'])
        r['_n'] = n
        if r['odds'] != odds_text(n):
            fail('%s: odds "%s", odds_n gives "%s"' % (where, r['odds'], odds_text(n)))
        if r['min_level'] not in ('', '1', '2', '3'):
            fail('%s: min_level "%s" is not blank or 1 to 3' % (where, r['min_level']))
        if r['fallback'] not in ('true', 'false'):
            fail('%s: fallback "%s" is not true or false' % (where, r['fallback']))
        if r['tier'] in BANDS:
            lo, hi = BANDS[r['tier']]
            if n < lo or (hi is not None and n > hi):
                fail('%s: %s at %s is outside the band %s to %s' % (
                    where, r['tier'], odds_text(n), '{:,}'.format(lo), '{:,}'.format(hi) if hi else 'up'))
        if n > CAP:
            fail('%s: %s is rarer than the cap, %s' % (where, odds_text(n), odds_text(CAP)))
        if n >= 1000000 and b < MILLION_FROM:
            fail('%s: %s in biome %d, a million or rarer only from biome %d' % (where, odds_text(n), b, MILLION_FROM))
        if b < FIRST_BIOME.get(r['tier'], 1):
            fail('%s: %s in biome %d, the note has it from biome %d' % (where, r['tier'], b, FIRST_BIOME[r['tier']]))
        if not r['why'].strip():
            fail('%s: no why' % where)
        # moved: against the game's ANIMAL_ROWS
        if rid in game:
            layer, rarity = game[rid]
            parts = []
            if layer != b:
                parts.append('B%02d to B%02d' % (layer, b))
            if rarity != r['tier']:
                parts.append('%s to %s' % (rarity, r['tier']))
            expect = ', '.join(parts)
            if r['moved'] != expect:
                fail('%s: moved "%s", GameConfig gives "%s"' % (where, r['moved'], expect))
            if rid in game_one_in and game_one_in[rid] != n:
                warn('%s: GameConfig.Roll.oneIn has %s, the table %s (the game-code chat re-imports)' % (
                    where, '{:,}'.format(game_one_in[rid]), '{:,}'.format(n)))
        elif r['moved']:
            fail('%s: moved is set, but it is not one of the game\'s 29' % where)
        # the model against its place in the table (a look question, not a data error)
        if rid in cat:
            built = cat[rid]['rarity']
            glow = glow_keys(rid)
            if glow and TIERS.index(r['tier']) < TIERS.index('Rare'):
                warn('%s: the model glows (%s) but the table puts it at %s (the set glows from Rare up)' % (
                    where, ', '.join(glow), r['tier']))
            showpiece = cat[rid]['tier'] == 'showpiece'
            high = TIERS.index(r['tier']) >= TIERS.index('Legendary')
            if showpiece and not high:
                info('%s: a showpiece model (built as %s) placed at %s' % (where, built, r['tier']))
            if high and not showpiece:
                info('%s: a normal-size model (built as %s) placed at %s' % (where, built, r['tier']))

    for name in accepted:
        if name not in seen:
            fail('%s is on roster.txt but not in the table' % name)

    good = [r for r in rows if '_n' in r and r['tier'] in TIERS and r['biome'].isdigit()]
    for b in range(1, 11):
        mine = sorted((r for r in good if int(r['biome']) == b), key=lambda r: (TIERS.index(r['tier']), r['_n']))
        if not mine:
            fail('biome %d has no animals' % b)
            continue
        falls = [r for r in mine if r['fallback'] == 'true']
        if len(falls) != 1:
            fail('biome %d has %d fallbacks, needs exactly 1' % (b, len(falls)))
        for r in falls:
            if r['tier'] != 'Common' or r['_n'] != 2:
                fail('biome %d: the fallback %s is %s at %s, needs Common at 1 in 2' % (b, r['id'], r['tier'], r['odds']))
        commons = [r['id'] for r in mine if r['tier'] == 'Common']
        if len(commons) != 1:
            fail('biome %d has %d Commons (%s); the rarest-first roll needs only the fallback' % (
                b, len(commons), ', '.join(commons)))
        top = TIERS.index(mine[-1]['tier'])
        have = {r['tier'] for r in mine}
        gaps = [t for t in TIERS[:top + 1] if t not in have]
        if gaps:
            fail('biome %d skips %s below its rarest tier %s' % (b, ', '.join(gaps), mine[-1]['tier']))
        for prev, cur in zip(mine, mine[1:]):
            if cur['_n'] <= prev['_n']:
                fail('biome %d: %s (%s, %s) is not rarer than %s (%s, %s)' % (
                    b, cur['id'], cur['tier'], cur['odds'], prev['id'], prev['tier'], prev['odds']))
        rarest = mine[-1]
        if rarest['_n'] != RAREST[b]:
            fail('biome %d: its rarest %s is %s, the note has %s' % (b, rarest['id'], rarest['odds'], odds_text(RAREST[b])))
        info('biome %d %s: %d animals, %s; rarest %s %s %s' % (
            b, mine[0]['biome_name'], len(mine),
            ', '.join('%s %d' % (t, sum(1 for r in mine if r['tier'] == t)) for t in TIERS if t in have),
            rarest['id'], rarest['tier'], rarest['odds']))
    for t in TIERS:
        count = sum(1 for r in good if r['tier'] == t)
        info('%s: %d animals' % (t, count))
    return rows


def check_sizes():
    if not os.path.exists(SIZES):
        fail('rare_sizes.csv is missing')
        return
    fields, rows = read_csv(SIZES)
    if fields != SIZE_COLUMNS:
        fail('rare_sizes columns are %s, expected %s' % (fields, SIZE_COLUMNS))
        return
    _, _, sizes = game_rows()
    if [r['id'] for r in rows] != [s for s, _ in RARE_SIZES]:
        fail('rare_sizes ids are %s, expected %s' % ([r['id'] for r in rows], [s for s, _ in RARE_SIZES]))
    last_scale, last_income = 2.0, 3.0  # Huge
    for r, (sid, n_expect) in zip(rows, RARE_SIZES):
        where = 'rare size %s' % r['id']
        if not re.fullmatch(r'[1-9][0-9]*', r['odds_n']):
            fail('%s: odds_n "%s" is not an integer written in full' % (where, r['odds_n']))
            continue
        n = int(r['odds_n'])
        if n != n_expect:
            fail('%s: odds_n %d, agreed %d' % (where, n, n_expect))
        if r['odds'] != odds_text(n):
            fail('%s: odds "%s", odds_n gives "%s"' % (where, r['odds'], odds_text(n)))
        income, scale = float(r['income_mult']), float(r['scale'])
        if income <= last_income or scale <= last_scale:
            fail('%s: income x%g and scale x%g must rise above the tier below (x%g, x%g)' % (
                where, income, scale, last_income, last_scale))
        last_income, last_scale = income, scale
        if not r['look'].strip():
            fail('%s: no look' % where)
        if sid in sizes:
            weight, g_income, g_scale = sizes[sid]
            if abs(100.0 / weight - n) > 0.5:
                warn('%s: GameConfig.Sizes weight %g%% is 1 in %g, the table 1 in %d' % (where, weight, 100 / weight, n))
            if g_income != income:
                warn('%s: GameConfig income x%g, the table x%g' % (where, g_income, income))
            if g_scale != scale:
                warn('%s: GameConfig scale x%g, the table x%g' % (where, g_scale, scale))
        else:
            warn('%s: not in GameConfig.Sizes' % where)
        info('%s: %s, income x%g, scale x%g' % (where, r['odds'], income, scale))


def main():
    rows = check_roster()
    check_sizes()
    for title, items in (('INFO', infos), ('WARN', warns), ('FAIL', fails)):
        for m in items:
            print('%s  %s' % (title, m))
    print('\n%d animals; %d FAIL, %d WARN' % (len(rows), len(fails), len(warns)))
    return 1 if fails else 0


if __name__ == '__main__':
    sys.exit(main())
