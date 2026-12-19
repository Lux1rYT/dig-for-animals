"""Plot fence levels, second round (2026-12-18, Max: "Create new fences and make them more unique. Look at the other
games fences in my genre and compare them."). Each level is a module with NAME, COLOURS and PIECES {post, corner, bayA,
bayB}; the gate is today's (game code: the gate stays the same on every level). Sheet views: a segment (corner, bays,
posts, the gate) and the whole plot (fence_plot).

Kit names: `--kit=fences2` (the pieces), `--kit=fences2view` (the sheet's views)."""
import importlib
import props as hub
import fence_plot as fp

ORDER = ['lv_carrot', 'lv_fossil', 'lv_toadstool', 'lv_geode', 'lv_golden']   # level 2 to 6 (level 1 is today's fence)

POST_B = ((-3, 3), (-3.5, 3.5), (0, 14))
BAY_B = ((-3, 3), (-3, 3), (0, 10))
CORNER_B = ((-4, 4), (-4, 4), (0, 20))
GATE_B = ((-10, 10), (-2.5, 2.5), (0, 12))
BOUNDS = dict(post=POST_B, corner=CORNER_B, bayA=BAY_B, bayB=BAY_B, gate=GATE_B)

PALETTE = dict(hub.PALETTE)
SHEET_ACCENT = (46, 196, 196)                  # the sheet shows the gate in one plot's colour (teal)
VIEW_PALETTE = None


def levels(names=None):
    """[(module name, module)] in ladder order, level 1 (today's) first"""
    out = [('lv_ranch', importlib.import_module('fences_v2.lv_ranch'))]
    for n in (names or ORDER):
        out.append((n, importlib.import_module('fences_v2.' + n)))
    return out


def kit(names=None, view=False, import_only=False):
    """import_only: levels 2 to 6 only (level 1 is the plot template's own fence, already in the place)"""
    global VIEW_PALETTE
    P, C = {}, dict(PALETTE)
    for i, (mod_name, m) in enumerate(levels(names), start=1):
        if import_only and i == 1:
            C.update(m.COLOURS)
            continue
        C.update(m.COLOURS)
        pieces = dict(m.PIECES)
        pieces.setdefault('gate', hub.fence_gate)
        key = f'Fence{i}'
        if view:
            P[f'{key}Plot'] = (fp.plot(pieces, BOUNDS), fp.PLOT_BOUNDS, dict(collide=[], shadow=True, order=i))
        else:
            for kind in ('post', 'corner', 'bayA', 'bayB'):
                if kind in m.PIECES:
                    P[f'{key}{kind[0].upper()}{kind[1:]}'] = (m.PIECES[kind], BOUNDS[kind],
                                                              dict(collide=list(m.COLLIDE.get(kind, [])), shadow=True))
    if view:
        C['accent'] = SHEET_ACCENT + ('plastic',)
        C['accentBar'] = SHEET_ACCENT + ('plastic',)
    return P, C
