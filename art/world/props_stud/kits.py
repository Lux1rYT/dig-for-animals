"""Which kit a build or a check works on: `hub` (props.py, the surface hub) or `biome1` .. `biome4` (the built
biomes' kits, biome_kits.py; biome5 onward from round rows, round_rows.py); `b05v2` and `b01v2` (the new hand-designed
props of biome 5 and biome 1, biome_v2/props_b05 and props_b01); `file:<path>` (one prop module, in the biome its INDEX
names, default 5). Every kit gives PROPS {name: (build, bounds, setup)}, PALETTE {key: (r, g, b, kind[, t])}
and info {key, name}."""


def get(name='hub'):
    if name == 'hub':
        import props
        return props.PROPS, props.PALETTE, dict(key='Hub', name='Surface hub', glb='PropKit.glb')
    if name == 'b05v2':                       # biome 5's new hand-designed props (biome_v2/props_b05)
        from biome_v2 import b05
        P, C, info = b05.kit()
        info['glb'] = info['key'] + '.glb'
        return P, C, info
    if name == 'b01v2':                       # biome 1's new hand-designed props (biome_v2/props_b01)
        from biome_v2 import b01
        P, C, info = b01.kit()
        info['glb'] = info['key'] + '.glb'
        return P, C, info
    if name == 'xmas':                         # the Christmas hub sample (xmas.py): tree, gifts, lights, snow caps
        import xmas
        return xmas.PROPS, xmas.PALETTE, dict(key='Xmas', name='Christmas hub', glb='XmasKit.glb')
    if name == 'xmasview':                     # the same, with each snow cap shown on its hub prop (render sheets only)
        import xmas
        return xmas.VIEW_PROPS, xmas.PALETTE, dict(key='XmasView', name='Christmas hub (views)', glb='XmasView.glb')
    if name == 'fences':                       # the plot fence levels (fences.py): post, bay and gate per level
        import fences
        return fences.PROPS, fences.PALETTE, dict(key='Fences', name='Plot fence levels', glb='FenceLevels.glb')
    if name == 'fencesview':                   # the same, each level as the plot's front shows it (sheets only)
        import fences
        return fences.VIEW_PROPS, fences.VIEW_PALETTE, dict(key='FencesView', name='Plot fence levels (views)', glb='FenceViews.glb')
    if name.startswith('fences2'):            # plot fence levels, round 2 (fences_v2): fences2[view][:lv_a,lv_b,...]
        import fences_v2
        base, _, names = name.partition(':')
        P, C = fences_v2.kit(names.split(',') if names else None, view=base == 'fences2view', import_only=base == 'fences2kit')
        key = {'fences2view': 'FencesV2View', 'fences2kit': 'FenceLevelsKit'}.get(base, 'FencesV2')
        return P, C, dict(key=key, name='Plot fence levels v2', glb=key + '.glb')
    if name == 'pit':                          # the pit dressing (pit_v1): heaps, hole, spills, for PitDressing's swap
        import pit_v1
        P, C = pit_v1.kit()
        return P, C, dict(key='PitKit', name='Pit dressing', glb='PitKit.glb')
    if name.startswith('file:'):              # one prop module, for design variants: file:<path to .py>
        from biome_v2 import b05              # or file:<folder>: every module in it (a batch checked together)
        import os
        path = name[5:]
        paths = b05.module_paths(path) if os.path.isdir(path) else [path]
        assert paths, f'no prop modules in {path}'
        P, C, info = b05.from_modules(paths)      # its biome: the modules' INDEX (default 5)
        info['key'] = 'Variant'
        info['glb'] = 'Variant.glb'
        return P, C, info
    if name.startswith('biome') and int(name[5:]) >= 5:
        import round_rows                      # biomes 5+: round rows (box, ball, cyl), today's method
        P, C, info = round_rows.kit(int(name[5:]))
        info['glb'] = info['key'] + '.glb'
        return P, C, info
    if name.startswith('biome'):
        import biome_kits
        P, C, info = biome_kits.kit(int(name[5:]))
        info['glb'] = info['key'] + '.glb'
        return P, C, info
    raise ValueError('unknown kit ' + name)
