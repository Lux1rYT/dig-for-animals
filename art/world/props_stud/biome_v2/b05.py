"""Sudsy Springs (biome 5): the new, hand-designed props (biome_v2, phase 1 sample), as kit `b05v2`; and the loader
every biome's new props share (b01.py uses it for Blossom Valley's `b01v2`; kits.py for `file:<module>`).

Every prop is one module in biome_v2/props_b05/<Name>.py (props_b01/ for biome 1) with:
  NAME     the game's kit name (gen/ConfigB0N.luau `kit`), kept
  BOUNDS   ((x0, x1), (y0, y1), (z0, z1)): the voxkit grid in Blender axes (X right, Y back, Z up, front -Y),
           origin at the middle of the footprint on the ground
  SETUP    as props.py: collide, shadow, no_shadow, foliage, float, budget (triangles)
  COLOURS  new palette keys this prop adds: {key: (r, g, b, kind)}, kind plastic | water | neon | glass
  build(g) draws the prop into a voxkit Grid
  INDEX    optional: the biome it belongs to (default 5); from_modules takes the index from the first module when not
           given one, and refuses a module whose INDEX is another biome's
The base palette is the biome's own (ConfigB0N `colors` + BiomePalette[N], as round_rows.load reads it for N >= 5 and
biome_kits.load for N < 5); a prop may only add keys, never change a base colour (the world chat owns them).
  kit() -> (PROPS, PALETTE, info), the shape kits.get returns.
"""
import os
import importlib.util

HERE = os.path.dirname(os.path.abspath(__file__))
DEFAULT_INDEX = 5


def base_palette(index=DEFAULT_INDEX):
    import biome_kits
    from biome_v2 import biomes
    B = biomes.load(index)
    pal = {}
    for k, rgb in B['colours'].items():
        if k.endswith('Neon'):
            kind = 'neon'                      # glowNeon: a Neon part (BiomeBuild draws the palette's glowPart as Neon)
        elif any(w in k.lower() for w in biome_kits.WATERY):
            kind = 'water'
        else:
            kind = 'plastic'
        pal[k] = tuple(rgb) + (kind,)
    return pal, B


def load_module(path):
    name = 'b05prop_' + os.path.splitext(os.path.basename(path))[0].replace('-', '_').replace('.', '_')
    spec = importlib.util.spec_from_file_location(name, path)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    for attr in ('NAME', 'BOUNDS', 'SETUP', 'COLOURS', 'build'):
        assert hasattr(mod, attr), f'{path}: no {attr}'
    return mod


def module_paths(folder):
    """the prop modules in a folder, sorted (none if the folder is missing)"""
    if not os.path.isdir(folder):
        return []
    return sorted(os.path.join(folder, f) for f in os.listdir(folder) if f.endswith('.py') and not f.startswith('_'))


def from_modules(paths, index=None):
    mods = [load_module(p) for p in paths]
    if index is None:
        index = getattr(mods[0], 'INDEX', DEFAULT_INDEX) if mods else DEFAULT_INDEX
    for p, m in zip(paths, mods):
        assert getattr(m, 'INDEX', index) == index, f'{p}: INDEX {m.INDEX}, but this kit is biome {index}'
    pal, B = base_palette(index)
    props = {}
    for p, m in zip(paths, mods):
        for k, v in m.COLOURS.items():
            assert k not in pal or tuple(pal[k]) == tuple(v), f'{p}: {k} changes a palette colour {pal.get(k)} -> {v}'
            pal[k] = tuple(v)
        props[m.NAME] = (m.build, m.BOUNDS, dict(m.SETUP))
    return props, pal, dict(key=B['key'], name=B['name'], index=index)


def kit():
    props, pal, info = from_modules(module_paths(os.path.join(HERE, 'props_b05')), index=5)
    info['key'] = 'SudsySpringsV2'
    return props, pal, info
