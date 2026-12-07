"""Build every prop in plain Python and print what Blender will get: triangles per prop and per colour, faces drawn
smooth because they are not whole studs, loose pieces, size. Fails (exit 1) on a budget or a floating piece.

  py stats.py                 # all props
  py stats.py TreeM Lamp      # some
"""
import sys
import time
import json
from voxkit import Grid
import kits
KIT = next((a.split('=', 1)[1] for a in sys.argv[1:] if a.startswith('--kit=')), 'hub')
PROPS, PALETTE, KITINFO = kits.get(KIT)

# triangle budgets per prop (the LihFolk modelling skill: tree 2,000 target / 5,000 ceiling, small 600 / 1,500)
BUDGET = {'TreeS': 1600, 'TreeM': 3200, 'TreeL': 4500, 'Bush': 900, 'BushWide': 1100, 'Rock': 900,
          'CloudA': 3000, 'CloudB': 2500, 'CloudC': 3500, 'GreatBlossomTree': 20000}
DEFAULT_BUDGET = 1500


def build(name):
    fn, (x, y, z), setup = PROPS[name]
    g = Grid(x, y, z)
    fn(g)
    return g, setup


def measure(name):
    t0 = time.time()
    g, setup = build(name)
    quads, partial = g.quads()
    pieces, floating = g.floating(allow=list(setup.get('float', [])) + (['cloud', 'cloudShade'] if setup.get('sky') else []))
    lo, hi = g.bounds()
    per = {k: 2 * len(v) for k, v in quads.items() if v}
    studded = sum(1 for v in quads.values() for q in v if q[3])
    unknown = [k for k in g.names if k not in PALETTE]
    return dict(name=name, tris=sum(per.values()), per=per, partial=partial, studded=studded, pieces=pieces,
                floating=floating, lo=lo.tolist(), hi=hi.tolist(), unknown=unknown, secs=round(time.time() - t0, 2))


if __name__ == '__main__':
    names = [a for a in sys.argv[1:] if not a.startswith('--')] or list(PROPS)
    bad = []
    rows = []
    for n in names:
        r = measure(n)
        rows.append(r)
        budget = PROPS[n][2].get('budget') or BUDGET.get(n, 4500 if 'Tree' in n else DEFAULT_BUDGET)
        size = [round(h - l, 1) for l, h in zip(r['lo'], r['hi'])]
        flag = []
        if r['tris'] > budget:
            flag.append(f'OVER BUDGET {budget}')
        if r['floating']:
            flag.append(f'FLOATING {r["floating"]} cells')
        if r['unknown']:
            flag.append(f'NO COLOUR {r["unknown"]}')
        print('%-10s %5d tris (budget %5d)  %3d studded quads  %3d smooth-for-size  size %s  %s %.1fs' % (
            n, r['tris'], budget, r['studded'], r['partial'], size, ' '.join(flag), r['secs']))
        print('           ' + '  '.join(f'{k} {v}' for k, v in sorted(r['per'].items(), key=lambda kv: -kv[1])))
        if flag:
            bad.append(n)
    json.dump(rows, open('stats_%s.json' % ('variant' if KIT.startswith('file:') else KIT), 'w'), indent=1)
    print('STATS', 'FAIL ' + ' '.join(bad) if bad else 'OK', sum(r['tris'] for r in rows), 'tris in', len(rows), 'props')
    sys.exit(1 if bad else 0)
