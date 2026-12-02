"""Which kit a build or a check works on: `hub` (props.py, the surface hub) or `biome1` .. `biome4` (the built
biomes' kits, biome_kits.py). Every kit gives PROPS {name: (build, bounds, setup)}, PALETTE {key: (r, g, b, kind[, t])}
and info {key, name}."""


def get(name='hub'):
    if name == 'hub':
        import props
        return props.PROPS, props.PALETTE, dict(key='Hub', name='Surface hub', glb='PropKit.glb')
    if name.startswith('biome'):
        import biome_kits
        P, C, info = biome_kits.kit(int(name[5:]))
        info['glb'] = info['key'] + '.glb'
        return P, C, info
    raise ValueError('unknown kit ' + name)
