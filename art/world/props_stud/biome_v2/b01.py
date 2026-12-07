"""Blossom Valley (biome 1): the new, hand-designed props (biome_v2), as kit `b01v2`.

Every prop is one module in biome_v2/props_b01/<Name>.py, in the same format as biome 5's (see b05.py: NAME, BOUNDS,
SETUP, COLOURS, build(g)), with INDEX = 1 (optional inside this folder: the kit is biome 1 either way). The base
palette is biome 1's own (gen/ConfigB01.luau `colors` + BiomePalette[1], as biome_kits.load reads it); a prop may only
add keys. Judge them with check_prop.py (biome 1's baseline: biome_kits.py) and check_groups.py --index=1 --kit=b01v2.
  kit() -> (PROPS, PALETTE, info), the shape kits.get returns (no props while props_b01 holds no modules).
"""
import os

from biome_v2 import b05

HERE = os.path.dirname(os.path.abspath(__file__))
INDEX = 1


def kit():
    props, pal, info = b05.from_modules(b05.module_paths(os.path.join(HERE, 'props_b01')), index=INDEX)
    info['key'] = 'BlossomValleyV2'
    return props, pal, info
