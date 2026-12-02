"""Darker, calmer floor options (the search as run on 2026-11-27; it found #AA5569, #C26846 and #B0742E). Response curves (part -> rendered, per channel, close player view) fitted on BOTH
measured datasets with their true part colours: before the change (old floors, soft tile 0.115) and after it
(new floors, soft tile 0.15). Then a search for floors that are darker and no more saturated than the original,
with a predicted rendered gap of at least MARGIN from the wall."""
import csv, io, json, math, statistics, sys
WORLD = sys.argv[1]
sys.path.insert(0, WORLD)
import palette_check as pc
R = WORLD + "/research/render"
data = json.load(io.open(WORLD + "/bible_data_v002.json", encoding="utf-8"))
biomes = data["biomes"]
OLD_FLOOR = {"Blossom Valley": "#B8707F", "Wafer Cliffs": "#C98F52", "Nebula Nest": "#E3B47A"}
# Nebula Nest's wall when the search ran (it went one step darker afterwards, to #E8CBA2, for its cap)
WALL_AT_SEARCH = {"Nebula Nest": "#EED2A8"}
# the "after" close captures were taken with the first (loud) fix of those three floors
LOUD_FLOOR = {"Blossom Valley": "#C55669", "Wafer Cliffs": "#D67313", "Nebula Nest": "#F4AF33"}
NEAR_WALL_NEBULA = "#FFE2B8"  # both close datasets were captured with Nebula Nest's old wall
def tiled_with(h, k):
    return "#%02X%02X%02X" % tuple(round(v * (1 - k)) for v in pc.rgb(h))
def med(rs):
    return tuple(int(statistics.median(int(r[k]) for r in rs)) for k in ("r", "g", "b"))
wallpts, toppts = [], []
for tag, ksoft in (("before", 0.115), ("after", 0.15)):
    for i, b in enumerate(biomes, 1):
        d = {}
        for r in csv.DictReader(io.open(f"{R}/near_{tag}_{i}.csv", encoding="ascii")):
            d.setdefault(r["kind"], []).append(r)
        k = ksoft if b["palette"]["tile"] == "soft" else 0.26
        cliff = NEAR_WALL_NEBULA if b["name"] == "Nebula Nest" else b["palette"]["cliff"]
        floor = OLD_FLOOR.get(b["name"], b["dig_blocks"]["base"]) if tag == "before" else LOUD_FLOOR.get(b["name"], b["dig_blocks"]["base"])
        m0, m1 = med(d["w0"]), med(d["w1"])
        light, dark = (m0, m1) if sum(m0) >= sum(m1) else (m1, m0)
        wallpts += [(pc.rgb(cliff), light), (pc.rgb(tiled_with(cliff, k)), dark)]
        toppts += [(pc.rgb(floor), med(d["b"])), (pc.rgb(tiled_with(floor, k)), med(d["a"]))]
def lin(v):
    v = v / 255
    return v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4
def curve(points, ch):
    # per-channel, monotone, in linear light: sort by part value, running max, average duplicates
    xs = sorted((lin(a[ch]), lin(b[ch])) for a, b in points)
    out, best = [(0.0, 0.0)], 0.0
    for x, y in xs:
        best = max(best, y)
        out.append((x, best))
    out.append((1.0, max(best, 1.0)))
    return out
def interp(c, x):
    for (x0, y0), (x1, y1) in zip(c, c[1:]):
        if x0 <= x <= x1:
            return y0 if x1 == x0 else y0 + (y1 - y0) * (x - x0) / (x1 - x0)
    return c[-1][1]
WALL = [curve(wallpts, ch) for ch in range(3)]
TOP = [curve(toppts, ch) for ch in range(3)]
def render(h, curves):
    out = []
    for ch, v in enumerate(pc.rgb(h)):
        y = min(max(interp(curves[ch], lin(v)), 0), 1)
        out.append(round((12.92 * y if y <= 0.0031308 else 1.055 * y ** (1 / 2.4) - 0.055) * 255))
    return "#%02X%02X%02X" % tuple(out)
def mean(a, b):
    return "#%02X%02X%02X" % tuple((x + y) // 2 for x, y in zip(pc.rgb(a), pc.rgb(b)))
def gap(cliff, floor, k):
    return pc.dist(mean(render(floor, TOP), render(tiled_with(floor, k), TOP)), mean(render(cliff, WALL), render(tiled_with(cliff, k), WALL)))
# leave-one-out style sanity: how well do the curves reproduce each measured gap (in-sample)?
meas = {}
errs = []
for tag, ksoft in (("before", 0.115), ("after", 0.15)):
    for i, b in enumerate(biomes, 1):
        d = {}
        for r in csv.DictReader(io.open(f"{R}/near_{tag}_{i}.csv", encoding="ascii")):
            d.setdefault(r["kind"], []).append(r)
        k = ksoft if b["palette"]["tile"] == "soft" else 0.26
        cliff = NEAR_WALL_NEBULA if b["name"] == "Nebula Nest" else b["palette"]["cliff"]
        floor = OLD_FLOOR.get(b["name"], b["dig_blocks"]["base"]) if tag == "before" else LOUD_FLOOR.get(b["name"], b["dig_blocks"]["base"])
        w = "#%02X%02X%02X" % med(d["w0"] + d["w1"]); f = "#%02X%02X%02X" % med(d["b"] + d["a"])
        m = pc.dist(f, w)
        errs.append(abs(gap(cliff, floor, k) - m))
print("curves reproduce the 20 measured gaps: median error %.3f, max %.3f (in-sample)" % (statistics.median(errs), max(errs)))
def oklch_to_hex(L, C, H):
    a, b = C * math.cos(math.radians(H)), C * math.sin(math.radians(H))
    l_ = L + 0.3963377774 * a + 0.2158037573 * b
    m_ = L - 0.1055613458 * a - 0.0638541728 * b
    s_ = L - 0.0894841775 * a - 1.2914855480 * b
    l, m, s = l_ ** 3, m_ ** 3, s_ ** 3
    rgbv = (4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s, -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s, -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s)
    out = []
    for v in rgbv:
        if v < -0.001 or v > 1.001:
            return None
        v = min(max(v, 0), 1)
        out.append(round((12.92 * v if v <= 0.0031308 else 1.055 * v ** (1 / 2.4) - 0.055) * 255))
    return "#%02X%02X%02X" % tuple(out)
MARGIN = float(sys.argv[2]) if len(sys.argv) > 2 else 0.15
res = {}
for b in biomes:
    if b["name"] not in OLD_FLOOR:
        continue
    cliff, ore = WALL_AT_SEARCH.get(b["name"], b["palette"]["cliff"]), b["dig_blocks"]["ore"]
    orig = OLD_FLOOR[b["name"]]
    L0, C0, H0 = pc.lch(orig)
    best = None
    for dL in [x / 100 for x in range(-2, -36, -1)]:
        for dC in [x / 100 for x in range(-6, 3)]:
            for dH in range(-25, 26, 5):
                h = oklch_to_hex(L0 + dL, max(0, C0 + dC), (H0 + dH) % 360)
                if not h:
                    continue
                g = gap(cliff, h, 0.15)
                if g >= MARGIN and pc.dist(h, cliff) >= 0.10 and pc.dist(ore, h) >= 0.20:
                    ch = pc.dist(h, orig)
                    if best is None or ch < best[0]:
                        best = (ch, h, g)
    loud = LOUD_FLOOR[b["name"]]
    print(f"{b['name']}: original {orig} (L {L0:.2f}, C {C0:.3f}); current loud {loud} predicted gap {gap(cliff, loud, 0.15):.2f}", end=" | ")
    if best:
        L1, C1, H1 = pc.lch(best[1])
        print(f"darker {best[1]} (L {L1:.2f}, C {C1:.3f}, change from original {best[0]:.2f}) predicted gap {best[2]:.2f}")
        res[b["name"]] = best[1]
    else:
        print("no darker candidate")
json.dump(res, io.open(sys.argv[3] if len(sys.argv) > 3 else "darker_floors.json", "w"))
