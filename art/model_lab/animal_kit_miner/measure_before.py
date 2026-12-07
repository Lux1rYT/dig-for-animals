"""The round-4 measurements (miner_kit.measure_all: H1-H7 and the budgets) run on ANOTHER version of the kit, for the
before/after table in out/numbers_print.txt (system Python; reads the other folder, writes only ./out/before_r3.json).

  py -B measure_before.py <folder holding the round-3 miner_kit.py> [Fox Mole TRex Bunny]

The other version's miner_kit.py is read as text and run with its PIPE pointed at art/animals_stud (a copy outside the
art tree would not find kit.py otherwise); nothing else in it is changed. Python bytecode stays off."""
import sys
sys.dont_write_bytecode = True
import os, json, types
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import miner_kit as MK

src_dir = sys.argv[1]; names = sys.argv[2:] or ['Fox', 'Mole', 'TRex', 'Bunny']
src = open(os.path.join(src_dir, 'miner_kit.py'), encoding='utf8').read()
old = "PIPE = os.path.normpath(os.path.join(HERE, '..', '..', 'animals_stud'))"
assert old in src, 'the other version does not set PIPE the expected way'
src = src.replace(old, 'PIPE = %r' % MK.PIPE)
other = types.ModuleType('miner_kit_before'); other.__file__ = os.path.join(src_dir, 'miner_kit.py')
exec(compile(src, other.__file__, 'exec'), other.__dict__)
out = {}
for n in names:
    A, info = other.wear(n)
    first = len(A.recs) - info['boxes_added']
    out[n] = MK.measure_all(A, first, [p['piece'] for p in info['pieces']], info['game_scale'], info['qa_before'])
    out[n]['colours'] = info['colours']
    print(n, {k: out[n][k] for k in ('H1a', 'H1b', 'H1c', 'H1d', 'H1f', 'H2_colour', 'H2_space', 'H3', 'F1', 'F4', 'F5', 'H7', 'budget')})
os.makedirs(os.path.join(HERE, 'out'), exist_ok=True)
json.dump(out, open(os.path.join(HERE, 'out', 'before_r3.json'), 'w'), indent=1, default=str)
print('WROTE', os.path.join(HERE, 'out', 'before_r3.json'))
