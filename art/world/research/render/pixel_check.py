"""Compares rendered colours (Studio capture, sampled per point) with the colour rules of palette_check.py."""
import csv, io, json, statistics, sys
sys.path.insert(0, sys.argv[1])
import palette_check as pc

def hexrgb(r, g, b):
    return "#%02X%02X%02X" % (r, g, b)

def med(rows):
    return tuple(int(statistics.median(int(r[k]) for r in rows)) for k in ("r", "g", "b"))

pal = json.load(io.open(sys.argv[1] + "/biome_palettes.json", encoding="utf-8"))
rows = []
for path in sys.argv[2:]:
    rows += list(csv.DictReader(io.open(path, encoding="ascii")))
by = {}
for r in rows:
    by.setdefault(int(r["biome"]), {}).setdefault(r["kind"], []).append(r)
print(f"{'biome':<15} {'tile':<6} {'step model':>10} {'step render':>11} {'w0/w1 n':>8} | {'floor-wall':>10} {'model':>6} | {'base-alt':>8} | {'ore-floor':>9} | {'cap-wall dL':>11} {'model':>6}")
for i in sorted(by):
    d = by[i]
    p = pal[i - 1]
    tile = p["tile"]
    w0, w1 = d.get("w0", []), d.get("w1", [])
    if not (w0 and w1):
        continue
    c0, c1 = hexrgb(*med(w0)), hexrgb(*med(w1))
    L0, L1 = pc.lch(c0)[0], pc.lch(c1)[0]
    light, dark = (c0, c1) if L0 >= L1 else (c1, c0)
    step_r = abs(L0 - L1)
    step_m = pc.lch(p["cliff"])[0] - pc.lch(pc.tiled(p["cliff"], tile))[0]
    wall_mean = hexrgb(*med(w0 + w1))
    fb, fa = d.get("b", []), d.get("a", [])
    floor = hexrgb(*med(fb + fa)) if (fb + fa) else None
    fl_r = pc.dist(floor, wall_mean) if floor else float("nan")
    fl_m = pc.dist(p["dig"]["base"], p["cliff"])
    ba = pc.dist(hexrgb(*med(fb)), hexrgb(*med(fa))) if (fb and fa) else float("nan")
    ore = d.get("o", [])
    ore_r = pc.dist(hexrgb(*med(ore)), floor) if (ore and floor) else float("nan")
    cap = d.get("c", [])
    cap_r = (pc.lch(hexrgb(*med(cap)))[0] - pc.lch(wall_mean)[0]) if cap else float("nan")
    cap_m = pc.lch(p["cap"])[0] - pc.lch(p["cliff"])[0]
    flags = []
    if step_r < 0.06: flags.append("STEP<0.06")
    if fl_r < 0.10: flags.append("FLOOR<0.10")
    if ore_r < 0.20: flags.append("ORE<0.20")
    if cap_r < 0.05: flags.append("CAP<+0.05")
    print(f"{p['name']:<15} {tile:<6} {step_m:>10.3f} {step_r:>11.3f} {len(w0):>3}/{len(w1):<4} | {fl_r:>10.2f} {fl_m:>6.2f} | {ba:>8.3f} | {ore_r:>9.2f} | {cap_r:>+11.3f} {cap_m:>+6.3f}  {' '.join(flags)}")
    print(f"{'':<15} rendered wall light {light} dark {dark}, floor {floor}, part colour {p['cliff']}")
