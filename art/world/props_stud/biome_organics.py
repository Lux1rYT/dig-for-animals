"""Hand-drawn stud voxel versions of the biomes' organic kit models: they replace the converted block rows of the
same name (biome_kits.kit). Same sizes, colours and pivots as the world session's models (gen/ConfigB0N.luau).

Blossom Valley's sakura trees keep the world session's rule against flicker in a grove: the S and L crowns put their
layer faces on even heights, the M and XL crowns on odd ones (2-stud layers), so two crowns that stand in each other
never share a horizontal face plane. Each spec(B) returns (build, grid bounds in Blender axes, setup).
"""
import numpy as np

SAKURA = ('blossomB', 'blossomA', 'blossomC', 'blossomTop')      # underside, body, light, white-pink top
TEAL = ('leafC', 'leafA', 'leafLight')                          # Crystal Falls: dark under, body, light top


def tones(cz, rz, names, cuts):
    names = np.array(names)

    def f(X, Y, Z):
        return names[np.digitize((Z - cz) / rz, cuts)]
    return f


def capsule(g, a, b, r, colour, grain=1.0):
    a = np.array(a, float); b = np.array(b, float); ab = b - a

    def fn(X, Y, Z):
        t = np.clip(((X - a[0]) * ab[0] + (Y - a[1]) * ab[1] + (Z - a[2]) * ab[2]) / ab.dot(ab), 0, 1)
        return (X - a[0] - ab[0] * t) ** 2 + (Y - a[1] - ab[1] * t) ** 2 + (Z - a[2] - ab[2] * t) ** 2 < r * r
    return g.shape(fn, colour, grain)


def bounds_for(clumps, extra=0.0, top=None):
    r = max(max(abs(x) + rx, abs(y) + ry) for (x, y, z, rx, ry, rz, s) in clumps) + 1 + extra
    r = np.ceil(r * 2) / 2
    h = top if top is not None else max(z + rz for (x, y, z, rx, ry, rz, s) in clumps) + 2
    return ((-r, r), (-r, r), (0, np.ceil(h)))


def trunk(g, w, h, a='trunkA', b='trunkB'):
    hw = w / 2
    g.box(-hw, hw, -hw, hw, 0, h, a)
    g.box(-hw - 1, hw + 1, -hw, hw, 0, 1, b)
    g.box(-hw, hw, -hw - 1, hw + 1, 0, 1, b)


# ------------------------------------------------------------------------------------------------------ Blossom Valley
def sakura(trunk_w, trunk_h, clumps, odd, branches=(), lanterns=None):
    def spec(B):
        def build(g):
            trunk(g, trunk_w, trunk_h)
            for a, b, r in branches:
                capsule(g, a, b, r, 'trunkB')
            # each clump keeps its own dark underside (so the clumps read apart), while the light and white-pink tones
            # follow the whole crown's height (per-clump tops put white tufts on the side lobes; whole-crown bands
            # alone stacked the crown into flat rings)
            lo = min(z - rz for (x, y, z, rx, ry, rz, s) in clumps)
            hi = max(z + rz for (x, y, z, rx, ry, rz, s) in clumps)
            gc, gr = (lo + hi) / 2, (hi - lo) / 2
            names = np.array(SAKURA)

            def shade(cz, rz):
                def f(X, Y, Z):
                    t_local = (Z - cz) / rz
                    t_crown = (Z - gc) / gr
                    idx = np.where(t_local < -0.45, 0, np.digitize(t_crown, [0.25, 0.65]) + 1)
                    return names[idx]
                return f
            for (x, y, z, rx, ry, rz, seed) in sorted(clumps, key=lambda c: c[2]):
                g.blob(x, y, z, rx, ry, rz, shade(z, rz), grain=(1, 1, 2), offset=(0, 0, 1 if odd else 0), lumpy=0.12, seed=seed)
            for lx in (lanterns or ()):
                # a paper lantern under the crown's edge (BlossomLanternTree's rows, on the grid)
                g.box(lx - 0.5, lx + 0.5, -0.5, 0.5, 8.5, 13, 'rope')       # the rope runs up into the crown
                g.box(lx - 1.5, lx + 1.5, -1.5, 1.5, 7.5, 8.5, 'roof')
                g.box(lx - 1, lx + 1, -1, 1, 4.5, 7.5, 'glowNeon', stud=False)
                g.box(lx - 1.5, lx + 1.5, -1.5, 1.5, 3.5, 4.5, 'roof')
                g.box(lx - 0.5, lx + 0.5, -0.5, 0.5, 2.5, 3.5, 'pop')
        setup = dict(collide=[], foliage=list(SAKURA), shadow=True)
        return build, bounds_for(clumps), setup
    return spec


def lobes(r_main, z_main, rz_main, r_lobe, z_lobe, rz_lobe, spread, top_r, top_z, top_rz, lift=0.0):
    """a main crown, four lobes round its lower edge, and a smaller top. lift raises every other lobe, so the outline
    is lumpy rather than a stack of rings"""
    out = [(0.0, 0.0, z_main, r_main, r_main, rz_main, 1)]
    for k, (sx, sy) in enumerate(((1, 0.45), (-1, -0.45), (0.45, -1), (-0.45, 1))):
        up = lift if k % 2 else 0.0
        s = spread                     # (no wider: the groves are spaced so trunks clear the crowns beside them)
        out.append((sx * s, sy * s, z_lobe + up, r_lobe, r_lobe, rz_lobe, k + 2))
    out.append((0.5, 0.3, top_z, top_r, top_r, top_rz, 9))
    return out


def boulder_stack(B):
    def build(g):
        g.blob(0, 0, 2.0, 2.7, 2.4, 2.0, tones(2.0, 2.0, ('stoneDark', 'stone'), [-0.3]), lumpy=0.15, seed=1)
        g.blob(0.6, 0.2, 4.6, 1.9, 1.7, 1.5, tones(4.6, 1.5, ('stoneDark', 'stone'), [0.0]), lumpy=0.15, seed=2)
        g.blob(0.6, 0.2, 6.1, 1.7, 1.5, 0.7, 'moss', lumpy=0.0, seed=3)
        g.blob(3.4, -1.4, 0.8, 1.3, 1.1, 0.9, 'stoneDark', lumpy=0.1, seed=4)
    return build, ((-5, 5), (-4, 4), (0, 8)), dict(collide=[], foliage=[], shadow=True)


def cloud(colour):
    def spec(B):
        def build(g):
            g.blob(0, 0, 1.6, 9.0, 4.5, 1.6, colour, lumpy=0.05, seed=1, stud=False, flat=0)
            g.blob(-4.0, 1.0, 3.4, 5.5, 3.5, 1.5, colour, lumpy=0.05, seed=2, stud=False)
            g.blob(6.0, -1.0, 2.6, 4.5, 3.0, 1.2, colour, lumpy=0.05, seed=3, stud=False)
        return build, ((-11, 11), (-6, 6), (0, 6)), dict(collide=[], foliage=[], shadow=False, sky=True)
    return spec


# ------------------------------------------------------------------------------------------------------ Crystal Falls
def teal_tree(trunk_w, trunk_h, clumps, fruits):
    def spec(B):
        def build(g):
            trunk(g, trunk_w, trunk_h)
            for (x, y, z, rx, ry, rz, seed) in sorted(clumps, key=lambda c: c[2]):
                g.blob(x, y, z, rx, ry, rz, tones(z, rz, TEAL, [-0.5, 0.35]), lumpy=0.12, seed=seed)   # a thin dark underside
            for (x, y, z, key) in fruits:
                g.box(x + 0.5, x + 1, y + 0.5, y + 1, z + 1, z + 7, 'trunkB', stud=False)
                g.box(x, x + 1, y, y + 1, z, z + 1, key, stud=False)          # a glowing fruit under the canopy
        return build, bounds_for(clumps), dict(collide=[], foliage=list(TEAL), shadow=True)
    return spec


def crystal(g, x, y, z0, w, h, key, tip=None, lean=(0.0, 0.0)):
    """an upright crystal: a w x w prism on the half-stud grid whose top steps in to a point (smooth: crystal reads as
    its own material against the studded rock). lean shifts each step of the point sideways, so a cluster does not
    stand stiffly upright. tip: a Neon colour for the point's top two steps (the glow sits in the crystal itself)"""
    hw = w / 2
    steps = []
    s = w
    while s > 1 + 1e-6:                  # down to a 1-stud point (a half-stud step cannot be centred on the grid)
        s -= 1.0 if s > 1.5 else 0.5
        steps.append(s)
    step_h = 1.0 if w >= 2 else 0.5      # a whole stud per step, so the point reads as a point
    body_top = z0 + h - len(steps) * step_h
    g.box(x - hw, x + hw, y - hw, y + hw, z0, body_top, key, stud=False)
    z = body_top
    ox = oy = 0.0
    for i, s in enumerate(steps):
        ox += lean[0]; oy += lean[1]
        k = tip if tip and i >= len(steps) - 2 else key
        hs = s / 2
        g.box(x + ox - hs, x + ox + hs, y + oy - hs, y + oy + hs, z, z + step_h, k, stud=False)
        z += step_h


def crystal_cluster(base, crystals, bounds):
    """a studded rock base and smooth crystals: base = (x0, x1, y0, y1, height, colour)"""
    def spec(B):
        def build(g):
            x0, x1, y0, y1, h, key = base
            g.box(x0, x1, y0, y1, 0, h, key)
            for c in crystals:
                crystal(g, *c[:6], **(c[6] if len(c) > 6 else {}))
        return build, bounds, dict(collide=[], foliage=[], shadow=True)
    return spec


def teal_fern(B):
    """a stem and five fronds that arch out and droop, half-stud cubes in two greens"""
    def build(g):
        g.box(-0.5, 0.5, -0.5, 0.5, 0, 2.5, 'leafC', stud=False)
        for n, (dx, dy) in enumerate(((1, 0), (-1, 0.5), (0.5, 1), (-0.5, -1), (0.6, -0.8))):
            norm = (dx * dx + dy * dy) ** 0.5
            dx, dy = dx / norm, dy / norm
            for i in range(1, 7):
                d = i * 0.5
                z = 2.0 + 1.1 * np.sin(np.pi * d / 3.4)
                x, y = np.floor(dx * d * 2) / 2, np.floor(dy * d * 2) / 2
                key = 'leafA' if (i + n) % 2 else 'leafB'
                g.box(x - 0.5, x + 0.5, y - 0.5, y + 0.5, np.floor(z * 2) / 2, np.floor(z * 2) / 2 + 0.5, key, stud=False)
    return build, ((-4, 4), (-4, 4), (0, 4)), dict(collide=[], foliage=['leafA', 'leafB'], shadow=False)


# ------------------------------------------------------------------------------------------------------ the lead tree
def great_blossom_tree(B):
    """The Great Blossom Tree, Blossom Valley's lead landmark (gen/ConfigB01 `lead`, built by Biome01.lead), as one
    stud voxel model: the same trunk, fork, branches, limbs, 16 clumps round the Heart, lanterns under the clumps and
    on twigs, and the Neon cores in the canopy. Every number comes from the config. Origin: the trunk's foot on its
    terrace; front (-Y here, LookVector in Roblox) is the side that faces the pit."""
    import biome_kits
    T = biome_kits.config_table(1, 'lead')
    foot = biome_kits.config_table(1, 'terraces')[int(T['terrace']) - 1]['floor']
    P = biome_kits.config_table(1, 'lanterns')
    layers = T['layers']
    tones4 = ('leadUnder', 'leadBody', 'leadLight', 'leadTop')

    def h_of(key):
        return sum(l[1] for l in layers[key])

    def clump_tones(c):
        L = layers[c[6]]
        H = h_of(c[6])
        cuts = np.cumsum([l[1] for l in L])[:-1] / H * 2 - 1      # layer edges in t = -1 .. 1
        names = np.array([l[3] for l in L])
        cz, rz = c[2] - foot + H / 2, H / 2
        return lambda X, Y, Z: names[np.digitize((Z - cz) / rz, cuts)]

    def lantern(g, x, y, top, cord):
        s = P['string'] / 2
        g.box(x - s, x + s, y - s, y + s, top - cord, top, 'rope')
        z = top - cord
        # the config's lantern changes under us (2026-12-05: `tassel` gone, a `base` under the body instead), so the
        # base falls back to the cap's size and the tassel is drawn only while the config still has one
        cap, body = P['cap'], P['body']
        base, tassel = P.get('base', cap), P.get('tassel')
        g.box(x - cap[0] / 2, x + cap[0] / 2, y - cap[2] / 2, y + cap[2] / 2, z - cap[1], z, 'roof')
        z -= cap[1]
        g.box(x - body[0] / 2, x + body[0] / 2, y - body[2] / 2, y + body[2] / 2, z - body[1], z, 'glowNeon', stud=False)
        z -= body[1]
        g.box(x - base[0] / 2, x + base[0] / 2, y - base[2] / 2, y + base[2] / 2, z - base[1], z, 'roof')
        z -= base[1]
        if tassel:
            g.box(x - tassel[0] / 2, x + tassel[0] / 2, y - tassel[2] / 2, y + tassel[2] / 2, z - tassel[1], z, 'pop')

    def build(g):
        rf = T['rootFlare']
        g.box(-rf[0] / 2, rf[0] / 2, -rf[2] / 2, rf[2] / 2, 0, rf[1], 'trunkB')
        seg = T['trunk']
        k = 0
        while foot + k * seg[1] < T['trunkTop']:
            z0 = k * seg[1]
            z1 = min(z0 + seg[1], T['trunkTop'] - foot)
            g.box(-seg[0] / 2, seg[0] / 2, -seg[2] / 2, seg[2] / 2, z0, z1, 'trunkA' if k % 2 == 0 else 'trunkB')
            k += 1
        br = T['branch']
        for along, bottom, length, tp in T.get('branches', []):
            g.box(along - length / 2, along + length / 2, -tp - br / 2, -tp + br / 2, bottom - foot, bottom - foot + br, 'trunkB')
        for along, bottom, tp, size in T.get('limbs', []):
            g.box(along - size[0] / 2, along + size[0] / 2, -tp - size[2] / 2, -tp + size[2] / 2, bottom - foot, bottom - foot + size[1], 'trunkB')
        by_name = {}
        for c in T['clumps']:
            name, along, bottom, tp, width, depth, key = c
            H = h_of(key)
            g.blob(along, -tp, bottom - foot + H / 2, width / 2, depth / 2, H / 2, clump_tones(c), grain=(1, 1, 2), lumpy=0.05,
                   seed=len(by_name) + 1, power=3.0)
            by_name[name] = c
        for cname, along, tp, cord in T.get('lanterns', []):
            c = by_name[cname]
            top = c[2] - foot
            s = P['string'] / 2
            g.box(along - s, along + s, -tp - s, -tp + s, top, top + h_of(c[6]) / 2, 'rope')   # the rope runs up into its clump
            lantern(g, along, -tp, top, cord)
        # the twig lanterns are optional: the world chat removed `twigLanterns` and `twig` from `lead` on 2026-12-05
        tw = T.get('twig')
        for along, bottom, front, cord in T.get('twigLanterns', []):
            g.box(along - tw[0] / 2, along + tw[0] / 2, -(front + tw[2]), -front + 6, bottom - foot, bottom - foot + tw[1], 'trunkB')  # into the canopy
            lantern(g, along, -(front + tw[2] - tw[0] / 2), bottom - foot, cord)
        for along, bottom, tp, size in T.get('cores', []):
            g.box(along - size[0] / 2, along + size[0] / 2, -tp - size[2] / 2, -tp + size[2] / 2, bottom - foot, bottom - foot + size[1], 'glowNeon', stud=False)

    xs = [c[1] - c[4] / 2 for c in T['clumps']] + [c[1] + c[4] / 2 for c in T['clumps']]
    ys = [-c[3] - c[5] / 2 for c in T['clumps']] + [-c[3] + c[5] / 2 for c in T['clumps']] + [-(t[2] + 8) for t in T.get('twigLanterns', [])]
    top = max(c[2] + h_of(c[6]) for c in T['clumps']) - foot
    bounds = ((np.floor(min(xs)) - 4, np.ceil(max(xs)) + 4), (np.floor(min(ys)) - 4, np.ceil(max(ys)) + 4), (0, np.ceil(top) + 2))
    setup = dict(collide=[], foliage=list(tones4), shadow=True, landmark=True,
                 light=dict(range=T['light']['range'], brightness=T['light']['brightness'],
                            at=[0, T['light']['at'] - foot, T['light']['out']], color=list(B['colours']['glow'])))
    return build, bounds, setup


ORGANICS = {
    1: {
        'BlossomTreeS': sakura(2, 8, lobes(4.4, 8.6, 2.8, 2.5, 6.8, 1.8, 2.8, 2.8, 10.6, 1.6, lift=1.0), odd=False),
        'BlossomTreeM': sakura(2, 10, lobes(6.0, 12.2, 3.4, 3.4, 10.0, 2.2, 4.2, 3.8, 15.0, 1.9, lift=1.5), odd=True,
                               branches=[((0, 0, 7), (-3.5, 1.5, 10), 0.7), ((0, 0, 8), (3.5, -1.5, 10.5), 0.7)]),
        'BlossomTreeL': sakura(4, 11, lobes(7.6, 14.2, 3.8, 4.2, 11.6, 2.4, 5.6, 4.8, 17.8, 2.0, lift=1.5), odd=False,
                               branches=[((0, 0, 8), (-5, 2, 11.5), 1.0), ((0, 0, 9), (5, -2, 12), 1.0)]),
        'BlossomTreeXL': sakura(4, 16, lobes(9.6, 19.0, 4.4, 5.2, 16.0, 2.8, 7.0, 5.8, 23.0, 2.2, lift=2.0), odd=True,
                                branches=[((0, 0, 12), (-6.5, 2.5, 16), 1.2), ((0, 0, 13), (6.5, -2.5, 17), 1.2)]),
        'BlossomLanternTree': sakura(4, 11, lobes(7.6, 14.2, 3.8, 4.2, 11.6, 2.4, 5.6, 4.8, 17.8, 2.0, lift=1.5), odd=False,
                                     branches=[((0, 0, 8), (-5, 2, 11.5), 1.0), ((0, 0, 9), (5, -2, 12), 1.0)],
                                     lanterns=(-7.5, 7.5)),
        'BoulderStack': boulder_stack,
        'Cloud': cloud('cloud'),
        'GreatBlossomTree': great_blossom_tree,
    },
    2: {
        # crystals: (x, y, z0, width, height, colour[, {tip, lean}])
        'CrystalSmall': crystal_cluster((-2, 2, -2, 2, 1, 'rockDark'), [
            (0.0, 0.0, 1, 2, 5.5, 'lilac', dict(lean=(0.0, 0.5))), (1.5, 1.0, 1, 1, 3.5, 'aqua', dict(lean=(0.5, 0.0))),
            (-1.5, -1.0, 1, 1, 2.5, 'orchid')], ((-3, 3), (-3, 3), (0, 8))),
        'CrystalLarge': crystal_cluster((-4, 4, -3.5, 3.5, 1, 'rockDark'), [
            (0.0, 0.0, 1, 3, 13.5, 'aqua', dict(tip='glowNeon', lean=(0.0, 0.5))), (2.5, 1.5, 1, 2, 9.5, 'lilac', dict(lean=(0.5, 0.0))),
            (-2.5, -1.0, 1, 2, 7.0, 'ice', dict(lean=(-0.5, 0.0))), (1.0, -2.5, 1, 1, 5.0, 'orchid'),
            (-1.5, 2.5, 1, 1, 4.0, 'lilacDark')], ((-5, 5), (-5, 5), (0, 16))),
        'CrystalBeacon': crystal_cluster((-6, 6, -6, 6, 2, 'rockDark'), [
            (0.0, 0.0, 2, 6, 20.0, 'lilac', dict(tip='oreNeon')), (4.5, 2.0, 2, 4, 10.0, 'aqua', dict(tip='glowNeon', lean=(0.5, 0.0))),
            (-4.0, -1.5, 2, 4, 8.0, 'orchid', dict(tip='oreNeon', lean=(-0.5, 0.0))), (1.0, -4.5, 2, 4, 6.0, 'ice', dict(tip='glowNeon')),
            (-1.5, 4.5, 2, 2, 6.0, 'aquaDark')], ((-8, 8), (-8, 8), (0, 24))),
        'TealFern': teal_fern,
        'GlowTree': teal_tree(2, 12, lobes(5.8, 14.6, 4.0, 3.0, 12.6, 2.8, 3.4, 3.2, 18.2, 2.2, lift=1.0),
                              fruits=[(-4.5, 2.5, 10, 'glowNeon'), (3.0, -4.5, 10, 'oreNeon')]),
        'TealTreeM': teal_tree(3, 18, lobes(7.0, 21.6, 4.8, 3.8, 19.0, 3.2, 5.0, 4.0, 26.0, 2.4, lift=1.5),
                               fruits=[(-5.5, 3.5, 17, 'glowNeon'), (4.0, -5.5, 17, 'oreNeon')]),
        'TealTreeL': teal_tree(4, 28, lobes(9.4, 32.0, 5.6, 5.0, 29.0, 3.8, 7.0, 5.0, 37.2, 2.8, lift=2.0),
                               fruits=[(-7.5, -6.5, 27, 'glowNeon'), (5.5, 6.5, 27, 'oreNeon')]),
    },
}
# colour keys the organics use that the converted rows may not (taken from the biome's own colours)
KEYS = {1: list(SAKURA) + ['trunkA', 'trunkB', 'rope', 'roof', 'pop', 'stone', 'stoneDark', 'moss', 'cloud',
            'leadUnder', 'leadBody', 'leadLight', 'leadTop'],
        2: list(TEAL) + ['trunkA', 'trunkB', 'leafA', 'leafB', 'leafC', 'rockDark', 'lilac', 'lilacDark', 'aqua', 'aquaDark',
            'orchid', 'ice']}
EXTRA = {1: {}, 2: {}}
