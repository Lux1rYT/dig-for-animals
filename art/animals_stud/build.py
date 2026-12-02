"""Build stud animals: QA -> headless Blender (studlib.py) -> outline / sheet / gif -> Data.luau patch -> meta.json.
py build.py Fox Bunny      |  py build.py all  [--mode all|render|export] [-j 6]"""
import sys, os, json, subprocess, glob, importlib.util, re, time
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
SKILL = os.path.join(os.path.expanduser('~'), '.claude', 'skills', 'lihfolk-stud-voxel')
STUDLIB = os.path.join(HERE, 'studlib_dfa.py'); POST = os.path.join(SKILL, 'scripts', 'post.py')
BLENDER = os.environ.get('BLENDER_EXE') or sorted(glob.glob(r'C:\Program Files\Blender Foundation\*\blender.exe'))[-1]
sys.path.insert(0, HERE)


def load(name):
    path = os.path.join(HERE, 'animals', name + '.py')
    spec = importlib.util.spec_from_file_location('animal_' + name, path); m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
    return path, m


def one(name, mode):
    t0 = time.time(); path, m = load(name); A = m.ANIMAL; out = os.path.join(HERE, 'out', A.name)
    qa = A.qa()
    if mode == 'qa':
        w, l, h = A.size()
        return name, True, dict(name=A.name, boxes=A.count(), tris=A.tris(), bones=len(A.bones), size=dict(width=w, length=l, height=h), qa=qa, move=A.move, tier=A.tier), [], time.time() - t0
    r = subprocess.run([BLENDER, '-b', '--factory-startup', '--python', STUDLIB, '--', path, mode, out], capture_output=True, text=True, encoding='utf8', errors='replace')
    log = [l for l in (r.stdout + r.stderr).splitlines() if re.search(r'STUD_RESULT|WARNING|Traceback|Error|line \d+', l)]
    ok = any('STUD_RESULT' in l for l in log)
    if ok and mode != 'export':
        p = subprocess.run([sys.executable, POST, out], capture_output=True, text=True)
        if 'POST_OK' not in p.stdout: log.append('POST FAILED ' + (p.stderr or p.stdout)[-300:])
    w, l, h = A.size()
    meta = dict(name=A.name, title=A.title, move=A.move, tier=A.tier, rarity=A.rarity, boxes=A.count(), tris=A.tris(), bones=len(A.bones),
                size=dict(width=w, length=l, height=h), qa=qa, ok=ok, note=A.note, bone_names=[b[0] for b in A.bones])
    os.makedirs(out, exist_ok=True); json.dump(meta, open(os.path.join(out, 'meta.json'), 'w'), indent=1)
    return name, ok, meta, log, time.time() - t0


if __name__ == '__main__':
    args = sys.argv[1:]; mode = 'all'; jobs = 6
    if '--mode' in args: i = args.index('--mode'); mode = args[i + 1]; del args[i:i + 2]
    if '-j' in args: i = args.index('-j'); jobs = int(args[i + 1]); del args[i:i + 2]
    names = args
    if names == ['all']: names = sorted(os.path.basename(p)[:-3] for p in glob.glob(os.path.join(HERE, 'animals', '*.py')))
    with ThreadPoolExecutor(jobs) as ex:
        for name, ok, meta, log, dt in ex.map(lambda n: one(n, mode), names):
            s = meta['size']
            print('%-18s %s %3d boxes %5d tris %2d bones  %4.1fw x %4.1fl x %4.1fh studs  %-7s %-9s %4.1fs' % (
                name, 'OK ' if ok else 'FAIL', meta['boxes'], meta['tris'], meta['bones'], s['width'], s['length'], s['height'], meta['move'], meta['tier'], dt))
            for q in meta['qa']: print('    QA:', q)
            if not ok:
                for l in log[-12:]: print('    ', l)
