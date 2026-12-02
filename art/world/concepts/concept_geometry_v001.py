"""Dig for Animals, layout concepts: what you can see and how far you walk (art brief, Phase 2).

Numbers before the Studio greyboxes exist. Everything is computed from plain geometry, so it is a prediction to be
checked in Studio with timed walks and screenshots, not a measurement.

Real scale (src/Shared/GameConfig.luau, Map): 7 layers x 64 studs = 448 studs deep, 12-stud shafts, 6 plots.
Walk speed 16 studs/s (Roblox default). Camera: 70 degrees vertical field of view; 16:9 gives about 102 degrees
across, a 19.5:9 phone about 113 (vault: lihfolk-worldbuilding, references/budgets.md).
Readable-size rule (vault, Level Design Principles): 3-5 degrees or more reads as a landmark; under 2 is a speck.

Run: python -I concept_geometry_v001.py
"""
import math

LAYER = 64
DEPTH = 7 * LAYER
SHAFT = 12
WALK = 16.0
EYE = 5.0  # studs above the ground


def deg(x):
    return math.degrees(x)


def band(d, top, bottom, eye=EYE):
    """Angular height (degrees) of a face band between two depths, seen from rim height at horizontal distance d."""
    return deg(math.atan2(bottom + eye, d) - math.atan2(top + eye, d))


def depression(d, depth, eye=EYE):
    return deg(math.atan2(depth + eye, d))


def face_report(name, d):
    l6 = band(d, 5 * LAYER, 6 * LAYER)
    l7 = band(d, 6 * LAYER, 7 * LAYER)
    l1 = band(d, 0, LAYER)
    # The default camera (pitch about -15 degrees, 70 degree field) shows down to about 50 degrees below level.
    seen_default = d * math.tan(math.radians(50)) - EYE
    return (f"  {name}: face {d:.0f} studs away -> Grass Roots {l1:4.1f} deg tall, Dino Valley {l6:3.1f}, Magma Core {l7:3.1f}; "
            f"look down {depression(d, 5 * LAYER):.0f}-{depression(d, DEPTH):.0f} deg for the two deepest; "
            f"a level camera sees {max(0, seen_default) / LAYER:.1f} layers")


def span(points, eye_xz):
    """Horizontal angle (degrees) needed to hold all the points, from a standing point."""
    angles = sorted(math.atan2(px - eye_xz[0], pz - eye_xz[1]) for px, pz in points)
    gaps = [angles[i + 1] - angles[i] for i in range(len(angles) - 1)] + [angles[0] + 2 * math.pi - angles[-1]]
    return deg(2 * math.pi - max(gaps))


def path(points):
    return sum(math.dist(points[i], points[i + 1]) for i in range(len(points) - 1))


def secs(studs):
    return studs / WALK


def frame(spread):
    return "one frame on 16:9" if spread <= 102 else ("one frame on a phone only" if spread <= 113 else "needs a turn")


print("=" * 100)
print("Why depth is hard to see from the top")
print("=" * 100)
for d in (46, 80, 100, 130, 166, 200, 300, 448):
    print(face_report("from rim height", d))
print("  Looking straight down a pit, each layer is a ring. Ring width in degrees, and the lava floor's width:")
for apothem in (64, 74, 83, 100):
    rings = [deg(math.atan2(apothem, i * LAYER) - math.atan2(apothem, (i + 1) * LAYER)) for i in range(7)]
    floor = 2 * deg(math.atan2(apothem, DEPTH))
    print(f"    pit wall {apothem} studs from the centre: " + ", ".join(f"L{i + 1} {w:4.1f}" for i, w in enumerate(rings)) + f"; lava floor {floor:.0f} deg across")

print()
print("=" * 100)
print("A. Ant Farm Cliff (the game today): one face along x, plots on top, hub behind them")
print("=" * 100)
plots_a = [(-100 + 40 * i, 7) for i in range(6)]
hub_a = (0, 80)
print(f"  spawn (on the plot, 10 studs behind the dig site) -> dig: {secs(10):.1f} s")
for i, p in enumerate(plots_a):
    print(f"  hub -> plot {i + 1}: {math.dist(hub_a, p):5.1f} studs, {secs(math.dist(hub_a, p)):.1f} s")
deck = (-100, -190)
walk_deck = path([hub_a, (-190, 60), (-190, -190), deck])
print(f"  hub -> viewing deck (around the side ridge): {walk_deck:.0f} studs, {secs(walk_deck):.0f} s")
print("  From the spawn and the hub the face is under your feet: no shaft and no layer is visible.")
print(face_report("from the deck", 190))
print(f"  all six shafts from the deck: {span([(x, 0) for x, _ in plots_a], deck):.0f} deg -> {frame(span([(x, 0) for x, _ in plots_a], deck))}")

print()
print("=" * 100)
print("B. Twin Canyon: two faces, 3 plots a rim, hub platform in the middle on six bridges")
print("=" * 100)
for W in (120, 160, 200):
    half = W / 2
    xs = (-70, 0, 70)
    side = 16  # a bridge lands this far beside the dig site, so it never crosses the shaft's dive camera
    worst = 0
    for x in xs:
        landing = (x + side, half)
        dig = (x, half + 7)
        d = path([(0, 0), landing, dig])
        worst = max(worst, d)
    print(f"  canyon {W} wide: hub -> farthest dig site {worst:.0f} studs ({secs(worst):.1f} s)")
    print(face_report("    from your plot, the opposite face", W))
    print(face_report("    from the hub platform, either face", half))
    pts = [(x, half) for x in xs] + [(x, -half) for x in xs]
    print(f"    all six shafts from the hub: {span(pts, (0, 0)):.0f} deg -> {frame(span(pts, (0, 0)))}; the three opposite ones from a rim plot: {span([(x, -half) for x in xs], (0, half)):.0f} deg")
    print(f"    lava river from the hub, straight down: {2 * deg(math.atan2(half, DEPTH)):.0f} deg across")

print()
print("=" * 100)
print("C. Hex Well: six-sided pit, one face a plot, glass hub in the middle on six bridges")
print("=" * 100)
for R in (85, 96, 110):
    ap = R * math.cos(math.pi / 6)
    side = 18
    d = path([(0, 0), (side, ap), (0, ap + 7)])
    print(f"  pit corner radius {R} (each face {R} wide, {ap:.0f} from the centre): hub -> any dig site {d:.0f} studs ({secs(d):.1f} s); next plot along the rim {R + 14:.0f} studs ({secs(R + 14):.1f} s); opposite plot through the hub {2 * d:.0f} studs ({secs(2 * d):.1f} s)")
    print(face_report("    from your plot, the opposite face", 2 * ap))
    print(face_report("    from the hub, every face", ap))
    rings = [deg(math.atan2(ap, i * LAYER) - math.atan2(ap, (i + 1) * LAYER)) for i in range(7)]
    print(f"    straight down from the hub: rings " + ", ".join(f"L{i + 1} {w:.1f}" for i, w in enumerate(rings)) + f" deg wide; lava floor {2 * deg(math.atan2(ap, DEPTH)):.0f} deg across. All six shafts show as six lines running toward the centre.")

print()
print("=" * 100)
print("D. Amphitheatre: one curved face, six plots on the arc, hub on a rock spire at its centre point")
print("=" * 100)
for r, pitch in ((110, 40), (120, 40), (120, 36)):
    step = pitch / r
    angles = [(i - 2.5) * step for i in range(6)]
    pts = [(r * math.sin(a), r * math.cos(a)) for a in angles]
    d = r + 7
    arc = deg(5 * step)
    print(f"  arc radius {r}, plots {pitch} apart: hub -> any dig site {d:.0f} studs ({secs(d):.1f} s); the six shafts span {arc:.0f} deg from the hub -> {frame(arc + deg(SHAFT / r))}")
    print(face_report("    from the hub, every shaft", r))

print()
print("=" * 100)
print("E. Facing Gallery: today's row of six, plus a wall and terrace across a narrow canyon, three bridges")
print("=" * 100)
for W in (90, 110):
    plots = [(-100 + 40 * i, 7) for i in range(6)]
    gallery = (0, -W - 12)
    print(f"  canyon {W} wide: spawn stays on the plot ({secs(10):.1f} s to dig); hub stays behind the row ({secs(math.dist((0, 80), plots[0])):.1f} s to the far plots)")
    walk = path([(0, 60), (0, 0), (0, -W), gallery])
    print(f"    hub -> gallery (middle bridge): {walk:.0f} studs, {secs(walk):.1f} s; far plot -> gallery (end bridge at x 80): {path([plots[5], (80, 0), (80, -W), gallery]):.0f} studs")
    print(face_report("    from the gallery, the dig face", W + 12))
    print(f"    all six shafts from the gallery: {span([(x, 0) for x, _ in plots], gallery):.0f} deg -> {frame(span([(x, 0) for x, _ in plots], gallery))}")
    print(face_report("    from your plot, the gallery wall (layers only, no shafts)", W))
