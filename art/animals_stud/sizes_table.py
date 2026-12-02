"""A Markdown table of every accepted animal's real-life size and how big the game builds it.
py sizes_table.py [--sizes real_sizes.csv] > table.md      (the same rule as Variants.trueSize; numbers from VariantConfig)"""
import sys, os, json, glob, csv, re
HERE = os.path.dirname(os.path.abspath(__file__))
args = sys.argv[1:]
sizes_path = args[args.index('--sizes') + 1] if '--sizes' in args else os.path.join(HERE, 'real_sizes.csv')
cfg = open(os.path.join(HERE, 'roblox', 'StudAnimals', 'VariantConfig.luau'), encoding='utf8').read()
block = cfg[cfg.index('TrueSize = {'):]
def num(key): return eval(re.search(r'\b%s\s*=\s*([0-9./ ]+)' % key, block).group(1))
SPM, MINS, BLEND, WITHIN = num('studsPerMetre'), num('minStuds'), num('blend'), num('trueWithin')
real = {}
for r in csv.DictReader(open(sizes_path, encoding='utf-8-sig')):
    try: real[r['name'].strip()] = dict(metres=float(r['metres']), measure=r['measure'].strip().lower(), kind=r['kind'].strip().lower(), based=r.get('based_on', '').strip(), source=r.get('source', '').strip(), note=r.get('note', '').strip())
    except (ValueError, KeyError): pass
roster = None; rp = os.path.join(HERE, 'roster.txt')
if os.path.exists(rp): roster = [l.strip() for l in open(rp, encoding='utf8') if l.strip() and not l.startswith('#')]
rows = []
for p in glob.glob(os.path.join(HERE, 'out', '*', 'meta.json')):
    m = json.load(open(p))
    if not m.get('ok') or (roster is not None and m['name'] not in roster) or m['name'] not in real: continue
    r = real[m['name']]; s = m['size']
    dim = s['height'] if r['measure'] == 'height' else s['width'] if r['measure'] in ('wingspan', 'width') else s['length']
    true = r['metres'] * SPM
    longest = max(s['width'], s['length'], s['height']) * true / dim      # the minimum is for the longest side
    studs = true * (longest ** BLEND + MINS ** BLEND) ** (1 / BLEND) / longest if MINS > 0 else true; k = studs / dim
    rows.append((max(s['width'], s['length'], s['height']) * k, m, r, k, studs, studs <= true * (1 + WITHIN)))
rows.sort(key=lambda t: -t[0])
word = {'length': 'long', 'height': 'tall', 'wingspan': 'wingspan', 'width': 'wide'}
out = ['| Animal | Sized as | Real size | In the game (length x width x height) | What is true |', '|---|---|---|---|---|']
for longest, m, r, k, studs, exact in rows:
    s = m['size']
    based = r['based'] if r['kind'] != 'invented' or r['based'].lower() not in ('', 'none') else 'invented'
    if r['kind'] == 'invented' and based != 'invented': based = 'invented (like a %s)' % based
    out.append('| %s | %s | %.3g m %s | %.0f x %.0f x %.0f studs | %s |' % (
        m['title'], based, r['metres'], word[r['measure']], s['length'] * k, s['width'] * k, s['height'] * k,
        {'length': 'its length', 'height': 'its height', 'wingspan': 'its wingspan', 'width': 'its width'}[r['measure']] if exact else 'shown bigger: %.2g m' % (studs / SPM)))
sys.stdout.reconfigure(encoding='utf8')
print('\n'.join(out))
print('\n%d animals; %d exactly true to life, %d shown bigger than life.' % (len(rows), sum(1 for t in rows if t[5]), sum(1 for t in rows if not t[5])), file=sys.stderr)
