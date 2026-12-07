"""Per-biome facts for the biome_v2 tools (b05.py / b01.py, check_prop.py, check_groups.py, views.py), so one tool
works for Blossom Valley (biome 1) as well as Sudsy Springs (biome 5). Read from the game's files under art/world/gen
(READ ONLY: the world chat owns them) wherever they say it; the rest is hard-coded with its source named.

  config_file(n)    'ConfigB0n.luau' (gen/), config_path(n) its absolute path
  load(n)           the baseline loader's biome dict (index, key, name, colours, kit rows): round_rows.load for n >= 5,
                    biome_kits.load for n < 5
  baseline(n)       the biome's baseline kit (PROPS, PALETTE, info), what the new props are judged against:
                    round_rows.kit for n >= 5 (round rows), biome_kits.kit for n < 5 (block rows + biome_organics.py)
  colours(n)        the biome's colours as gen/BiomeBuild.luau Biome.colors gives them: config `colors`, then
                    BiomePalette[n] on top (so `pop` is always the palette's accent, BiomeBuild line `c.pop = p.accent`)
  light(n)          the game light for views.py's game-light views: preset, ambient RGB, brightness (the sun strength),
                    ground RGB and its key (the config's capTop colour: the terrace top a prop stands on)
  rule8(n)          check_prop.py's new-colour rule (research rule 8): accent (own), others {label: rgb} (a new key keeps
                    ACCENT_GAP Oklab from each), pink_band (hue from, hue to, min chroma) or None, dark (name, lum, limit)
  smooth_exempt(n)  colour-key words check_prop.py's rule 6 leaves out of the smooth-top share

Biome 5's values are kept exactly as the tools had them before this file (2026-12-05), so its checks print the same.
"""
import os
import re
import math
import functools

import biome_kits as BK            # props_stud/ must be on sys.path (every caller puts it there)

ROUND_ROWS_FROM = 5        # biomes 5+ are written in round rows (round_rows.py); 1-4 in block rows (biome_kits.py)
PINK_BAND = (330, 25, 0.08)   # research rule 8 (PLAN.md 8; b05 spec v002 "the pink band"): hue 330-25 at Oklab C 0.08+
CRYSTAL_FALLS_ACCENT = (201, 166, 255)   # #C9A6FF, Crystal Falls' accent (b05 spec v002 section 6; PLAN.md rule 8)
WATERY = ('water', 'fall', 'foam', 'glass', 'ice', 'neon', 'glow')   # keys drawn smooth on purpose (check_prop rule 6)


def config_file(n):
    return f'ConfigB{n:02d}.luau'


def config_path(n):
    return os.path.join(BK.GEN, config_file(n))


def _config_text(n):
    return open(config_path(n), encoding='utf8').read()


def load(n):
    """the baseline loader's biome dict (a fresh one each call: callers may change it)"""
    if n >= ROUND_ROWS_FROM:
        import round_rows
        return round_rows.load(n)
    return BK.load(n)


@functools.lru_cache(maxsize=None)
def baseline(n):
    """(PROPS, PALETTE, info) of the biome's baseline kit (cached: do not change what it returns)"""
    if n >= ROUND_ROWS_FROM:
        import round_rows
        return round_rows.kit(n)
    return BK.kit(n)


def colours(n):
    c = BK.colours_of(BK.table_at(_config_text(n), r'\n\tcolors = \{'))
    c.update(BK.palette_of(n))
    return c


def other_biomes(n):
    """every built biome but n: those with a gen/ConfigB0N.luau"""
    return [i for i in range(1, 100) if i != n and os.path.exists(config_path(i))]


# ------------------------------------------------------------------------------------------------------ light
def light(n):
    """gen/BiomeAmbience.luau: Ambience.order names the preset (biome i is order[i + 1] in Lua, Surface first); its
    `lighting` gives Ambient and Brightness. The ground is the config's capTop colour (biome 1: capCalm (180, 198, 152);
    biome 5: back3 (194, 237, 220), the deck views.py has always used)."""
    text = open(os.path.join(BK.GEN, 'BiomeAmbience.luau'), encoding='utf8').read()
    order = re.findall(r'"(\w+)"', re.search(r'Ambience\.order = \{([^}]*)\}', text).group(1))
    preset = order[n]
    body = BK.table_at(text, r'\n\t' + preset + r' = \{')
    lighting = BK.table_at(body, r'\blighting = \{')
    amb = re.search(r'\bAmbient = Color3\.fromRGB\((\d+), (\d+), (\d+)\)', lighting)
    bri = re.search(r'\bBrightness = ([\d.]+)', lighting)
    assert amb and bri, f'BiomeAmbience.{preset}: no Ambient or Brightness'
    key = re.search(r'\n\tcapTop = "(\w+)"', _config_text(n)).group(1)
    ground = colours(n)[key]
    return dict(preset=preset, ambient=tuple(int(v) for v in amb.groups()), brightness=float(bri.group(1)),
                ground=tuple(ground), ground_key=key)


# ------------------------------------------------------------------------------------------------------ colour rules
def luminance(rgb):
    def lin(c):
        c = c / 255
        return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
    r, g, b = (lin(v) for v in rgb[:3])
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def darkest_part(n):
    """the darkest plastic colour of the biome's baseline kit: (key, luminance)"""
    pal = baseline(n)[1]
    return min(((k, luminance(v)) for k, v in pal.items() if v[3] == 'plastic'), key=lambda kv: kv[1])


def rule8(n):
    """values for check_prop.py's rule 8 (new colours)"""
    own = colours(n)['pop']
    if n == 5:
        # kept exactly as check_prop.py had them: Crystal Falls' #C9A6FF and BiomePalette's accent of biomes 1-10 but 5;
        # the pink band; the darkest part colour is pop, "violet", luminance 0.1505 (limit 0.15)
        others = {'CrystalFallsAccent': CRYSTAL_FALLS_ACCENT}
        for i in range(1, 11):
            if i == n:
                continue
            try:
                others[f'biome{i}.accent'] = BK.palette_of(i)['pop']
            except Exception:
                pass
        return dict(accent=own, others=others, pink_band=PINK_BAND, dark=dict(name='violet', lum=0.151, limit=0.15))
    # every other built biome's own accent (its `pop`, as Biome.colors gives it); pink is Blossom Valley's own hue, so
    # biome 1 has no pink band (the band keeps the other biomes off biome 1's hue)
    others = {f'biome{i}.accent': colours(i)['pop'] for i in other_biomes(n)}
    key, lum = darkest_part(n)
    return dict(accent=own, others=others, pink_band=None if n == 1 else PINK_BAND,
                dark=dict(name=key, lum=lum, limit=math.floor(lum * 100) / 100))


def smooth_exempt(n):
    """rule 6's exempt words: the watery keys, and on Sudsy Springs `cap` (its cap is the foam-white rim; on Blossom
    Valley the cap and capCalm are studded terrace tops)"""
    return WATERY + (('cap',) if n == 5 else ())
