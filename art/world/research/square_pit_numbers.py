"""A square pit against the 24-sided round pit (reference image 12, 2026-11-29). COMPUTED numbers only: geometry
from gen/WorldConfig.luau, shortest walking routes on a visibility graph. Nothing here is a measurement; the
walks in Studio are in CP1_TESTS.md.

What it prints:
  1. dig cells: how many 4-stud cells the pit wall cuts (round) or none (square)
  2. shell pieces per ring, tile squares per wall
  3. the brief's three walk targets (6.6) for round hubs (radius 48, 64 and 80) and for square hubs of several sizes,
     with 6 and 8 plots, from either side of a stall and from the path side only, and the best three slots for the
     sell stands; layout faults the geometry shows (a stall in a plot path, masts that meet) are flagged on the row

Walking model: a walker's centre stays BODY studs (2) away from the stalls and the tower's legs, PLOT_GROW (1) from
the plot fences and PIT_MARGIN (1) from the stair band. Obstacles: the pit out to the end of the stair band (so nobody
is routed over a stairway), the 12 stalls (their 16 x 16 platforms), the four legs of the Dig Tower (its base is open
between them) and the fenced plots. A route ends at the centre of a stall's prompt zone, on the path side or the pit
side, whichever is nearer. Speed is WALK_SPEED. The round hub's stalls are placed by the same rules as
gen/Layout.luau (the tower's sector gets no stalls when its two flanking stalls would come within towerClearance of
the tower), so they follow the radius and the plot count.

v2 (2026-11-29, after the claim check of CP1 v4):
  - a cell that only touches the wall is no longer counted as cut (v1 said 132 of 880; a cell is cut when part of
    its area is inside the pit and part outside)
  - the nearer side of a stall is chosen by comparing like with like (in v1 the pit side won when it was up to
    1.5 studs longer)
  - the round stalls follow Layout.luau's rules instead of a fixed list (at radius 48 the list was wrong: the
    generator leaves the tower's sector empty there)
  - the path-side-only pass and radius 48 and 80 are printed here, so every Computed number can be made again
The v1 output and its route files (square_pit_numbers_v001.txt, *_routes_v001.json) are kept: the play-mode walks
of 2026-11-29 followed those routes.

Run:  python -I square_pit_numbers.py <world folder> [routes.json]      Status: run 2026-11-29 (CP1 v5).
"""

import heapq
import io
import itertools
import json
import math
import re
import sys

WORLD = sys.argv[1] if len(sys.argv) > 1 else "."
SRC = io.open(WORLD + "/gen/WorldConfig.luau", encoding="utf-8").read()


def cfg(name):
    m = re.search(r"^\s*(?:Config\.)?" + re.escape(name) + r"\s*=\s*(-?[\d.]+)", SRC, re.M)
    if not m:
        sys.exit("WorldConfig has no number called " + name)
    return float(m.group(1))


def cfg_vec(name):
    m = re.search(r"^\s*" + re.escape(name) + r"\s*=\s*Vector[23]\.new\(([^)]*)\)", SRC, re.M)
    if not m:
        sys.exit("WorldConfig has no vector called " + name)
    return [float(x) for x in m.group(1).split(",")]


CELL = cfg("CELL")
WALK = cfg("WALK_SPEED")
ROUND_R = cfg("PIT_RADIUS")
ROUND_SIDES = int(cfg("PIT_SIDES"))
PLOT_W, PLOT_D = cfg("PLOT_WIDTH"), cfg("PLOT_DEPTH")
RIM, LIP, STAIR = cfg("rimWidth"), cfg("rimLipWidth"), cfg("stairWidth")
STATION_BAND, RING_PATH, PLOT_GAP = cfg("stationBand"), cfg("ringPathWidth"), cfg("plotGap")
PLOT_PATH = cfg("plotPathWidth")
PROMPT_OUT = cfg("stationPromptOut")
STALL = cfg_vec("stationSize")[0]
STALL_COUNT = int(cfg("stationCount"))
TOWER_W, TOWER_D, TOWER_LEG, TOWER_CLEAR = cfg("towerWidth"), cfg("towerDepth"), cfg("towerLeg"), cfg("towerClearance")
MAST_OUT, MAST_SIDE, MAST_THICK = cfg("mastOut"), cfg("mastSide"), cfg("mastThickness")
SQ_PLOT_OFFSET = cfg("plotOffset")  # Config.Square
SQ_STALL_OFFSET = cfg("stallOffset")
# Model numbers of this script, not world dimensions:
BODY = 2.0  # studs kept between a walker's centre and a stall or a tower leg
PLOT_GROW = 1.0  # studs kept from a plot's fence
PIT_MARGIN = 1.0  # studs kept from the stair band
GATE_STEP = 1.5  # a route's first node is this far in front of the gate line; the step is added back to its length
# Station ids in slot order: the round hub uses Config.Stations as written, the square hub Config.Square.stationOrder
ROUND_ORDER = re.findall(r'\{ id = "(\w+)"', SRC)
SQUARE_ORDER = re.findall(r'"(\w+)"', re.search(r"stationOrder\s*=\s*\{([^}]*)\}", SRC).group(1))
assert len(ROUND_ORDER) == 12 and sorted(ROUND_ORDER) == sorted(SQUARE_ORDER), (ROUND_ORDER, SQUARE_ORDER)
# Walks in play mode on 2026-11-29 along the routes of v1 of this script (CP1_TESTS.md section 4), for comparison
WALKED = {
    ("round", 64, 6): "farthest 15.90 s (17.00 s from the path side only); nearest sell 6.02 s by the pit side, the route v1 chose; the straight path-side line was walked in v3 at 5.90 s",
    ("round", 64, 8): "farthest 16.20 s, nearest sell 7.03 s",
    ("round", 80, 6): "farthest 18.62 s",
    ("square", 56, 6): "farthest 17.57 s, nearest sell 4.73 s",
    ("square", 56, 8): "farthest 17.53 s, nearest sell 6.57 s",
    ("square", 64, 6): "farthest 19.20 s, nearest sell 4.72 s",
}


def sells(order):
    return [i for i, name in enumerate(order) if name.startswith("Sell")]


def d(angle):  # 0 = north (-z), clockwise; x east, z south
    a = math.radians(angle)
    return (math.sin(a), -math.cos(a))


def t(angle):
    a = math.radians(angle)
    return (math.cos(a), math.sin(a))


def at(angle, out, side=0.0):
    dx, dz = d(angle)
    tx, tz = t(angle)
    return (dx * out + tx * side, dz * out + tz * side)


def rect(angle, out, side, half_w, depth_in, depth_out):
    """A rectangle whose middle is at (angle, out, side): half_w each way along the tangent, from out - depth_in
    to out + depth_out along the outward direction."""
    return [at(angle, out - depth_in, side - half_w), at(angle, out - depth_in, side + half_w),
            at(angle, out + depth_out, side + half_w), at(angle, out + depth_out, side - half_w)]


def polygon(sides, apothem):
    r = apothem / math.cos(math.pi / sides)
    return [(d((i + 0.5) * 360 / sides)[0] * r, d((i + 0.5) * 360 / sides)[1] * r) for i in range(sides)]


def area2(p):
    return sum(p[i][0] * p[(i + 1) % len(p)][1] - p[(i + 1) % len(p)][0] * p[i][1] for i in range(len(p)))


def ccw(p):
    return p if area2(p) > 0 else p[::-1]


def blocked(a, b, poly, eps=1e-7):
    """Does the segment a-b pass through the inside of the convex polygon (counter-clockwise)? Touching is allowed."""
    t0, t1 = 0.0, 1.0
    dx, dz = b[0] - a[0], b[1] - a[1]
    n = len(poly)
    for i in range(n):
        p, q = poly[i], poly[(i + 1) % n]
        ex, ez = q[0] - p[0], q[1] - p[1]
        nx, nz = ez, -ex  # outward normal of a counter-clockwise polygon
        num = nx * (p[0] - a[0]) + nz * (p[1] - a[1])
        den = nx * dx + nz * dz
        if abs(den) < 1e-12:
            if num <= eps:  # parallel and on or outside this edge
                return False
            continue
        s = num / den
        if den < 0:
            t0 = max(t0, s)
        else:
            t1 = min(t1, s)
        if t1 - t0 <= 1e-9:
            return False
    seg = math.hypot(dx, dz)
    return (t1 - t0) * seg > 1e-6


def grow(poly, by):
    """A convex polygon grown outward by `by` (mitred corners)."""
    p = ccw(poly)
    n = len(p)
    out = []
    for i in range(n):
        a, b, c = p[i - 1], p[i], p[(i + 1) % n]

        def normal(u, v):
            ex, ez = v[0] - u[0], v[1] - u[1]
            length = math.hypot(ex, ez)
            return (ez / length, -ex / length)
        n1, n2 = normal(a, b), normal(b, c)
        mx, mz = n1[0] + n2[0], n1[1] + n2[1]
        scale = by / (1 + n1[0] * n2[0] + n1[1] * n2[1])
        out.append((b[0] + mx * scale, b[1] + mz * scale))
    return out


def clip(subject, clipper):
    """The part of a polygon inside a convex polygon (both counter-clockwise): Sutherland-Hodgman."""
    out = subject
    n = len(clipper)
    for i in range(n):
        a, b = clipper[i], clipper[(i + 1) % n]

        def side(p):
            return (b[0] - a[0]) * (p[1] - a[1]) - (b[1] - a[1]) * (p[0] - a[0])
        inp, out = out, []
        for j in range(len(inp)):
            p, q = inp[j], inp[(j + 1) % len(inp)]
            sp, sq = side(p), side(q)
            if sp >= 0:
                out.append(p)
            if (sp > 0 and sq < 0) or (sp < 0 and sq > 0):
                u = sp / (sp - sq)
                out.append((p[0] + (q[0] - p[0]) * u, p[1] + (q[1] - p[1]) * u))
        if not out:
            return []
    return out


def rects_touch(a, b, gap):
    """Layout.luau's rectsTouch: do two rectangles (centre, lateral axis, half width, half depth) come closer than gap?"""
    def corners(r):
        ax, az = r["axis"]
        px, pz = -az, ax
        return [(r["centre"][0] + ax * s1 * r["halfW"] + px * s2 * r["halfD"], r["centre"][1] + az * s1 * r["halfW"] + pz * s2 * r["halfD"])
                for s1, s2 in ((1, 1), (1, -1), (-1, 1), (-1, -1))]
    ca, cb = corners(a), corners(b)
    for r in (a, b):
        ax, az = r["axis"]
        for axis in ((ax, az), (-az, ax)):
            pa = [p[0] * axis[0] + p[1] * axis[1] for p in ca]
            pb = [p[0] * axis[0] + p[1] * axis[1] for p in cb]
            if max(pa) + gap <= min(pb) or max(pb) + gap <= min(pa):
                return False
    return True


def round_stalls(radius, plots):
    """Stall angles of the round hub, by the rules of gen/Layout.luau v4. Returns (angles, north sector has stalls)."""
    station_r = radius + RIM + STATION_BAND / 2
    sector = 360 / plots
    tower = {"centre": at(0, radius + LIP + TOWER_D / 2), "axis": t(0), "halfW": TOWER_W / 2, "halfD": TOWER_D / 2}
    flank = sector / 4
    stall = {"centre": at(flank, station_r), "axis": t(flank), "halfW": STALL / 2, "halfD": STALL / 2}
    north = not rects_touch(tower, stall, TOWER_CLEAR)
    sectors = list(range(0 if north else 1, plots))
    per = STALL_COUNT // len(sectors)
    extra = STALL_COUNT - per * len(sectors)
    angles = []
    for k, j in enumerate(sectors, 1):
        n = per + (1 if ((k - 1) * extra) % len(sectors) < extra else 0)
        for s in range(1, n + 1):
            offset = 0 if n == 1 else (s - (n + 1) / 2) * sector / n
            angles.append((j * sector + offset) % 360)
    return sorted(angles), north


class Hub:
    def __init__(self, shape, size, plots):
        """shape 'round' (size = radius, the 24-sided ring) or 'square' (size = half the side)."""
        self.shape, self.a, self.n = shape, size, plots
        a = size
        self.station_r = a + RIM + STATION_BAND / 2
        self.plot_inner = a + RIM + STATION_BAND + RING_PATH + PLOT_GAP
        self.plots, self.stalls = [], []  # plots: (angle, side); stalls: (angle, out, side, facing angle)
        self.north_stalls = True
        if shape == "round":
            for k in range(plots):
                self.plots.append(((k + 0.5) * 360 / plots, 0.0))
            angles, self.north_stalls = round_stalls(a, plots)
            for ang in angles:
                self.stalls.append((ang, self.station_r, 0.0, ang))
            pit = polygon(ROUND_SIDES, a + STAIR + PIT_MARGIN)
        else:
            sides = [90, 180, 270] if plots == 6 else [0, 90, 180, 270]
            order = []
            for s in sides:
                order += [(s, -SQ_PLOT_OFFSET), (s, SQ_PLOT_OFFSET)]
            # clockwise from the first plot east of north
            order.sort(key=lambda p: math.degrees(math.atan2(at(p[0], self.plot_inner, p[1])[0], -at(p[0], self.plot_inner, p[1])[1])) % 360)
            self.plots = order
            for s in (0, 90, 180, 270):
                self.stalls.append((s, self.station_r, SQ_STALL_OFFSET, s))
                self.stalls.append((s + 45, self.station_r * math.sqrt(2), 0.0, s + 45))
                self.stalls.append((s + 90, self.station_r, -SQ_STALL_OFFSET, s + 90))
            pit = polygon(4, a + STAIR + PIT_MARGIN)
        self.obstacles = [ccw(pit)]
        self.platforms = []
        for (ang, out, side, face) in self.stalls:
            c = at(ang, out, side)
            fx, fz = d(face)
            tx, tz = t(face)
            h = STALL / 2
            sq = [(c[0] + fx * i * h + tx * j * h, c[1] + fz * i * h + tz * j * h) for i, j in ((-1, -1), (-1, 1), (1, 1), (1, -1))]
            self.platforms.append(ccw(sq))
            self.obstacles.append(grow(sq, BODY))
        for out in (a + LIP + TOWER_LEG / 2, a + LIP + TOWER_D - TOWER_LEG / 2):
            for side in (-(TOWER_W - TOWER_LEG) / 2, (TOWER_W - TOWER_LEG) / 2):
                self.obstacles.append(grow(rect(0, out, side, TOWER_LEG / 2, TOWER_LEG / 2, TOWER_LEG / 2), BODY))
        for (ang, side) in self.plots:
            self.obstacles.append(grow(rect(ang, self.plot_inner, side, PLOT_W / 2, 0, PLOT_D), PLOT_GROW))
        self.starts = [at(ang, self.plot_inner - GATE_STEP, side) for (ang, side) in self.plots]
        self.gates = [at(ang, self.plot_inner, side) for (ang, side) in self.plots]
        self.goals = []  # per stall: (path-side prompt, pit-side prompt)
        for (ang, out, side, face) in self.stalls:
            c = at(ang, out, side)
            fx, fz = d(face)
            self.goals.append(((c[0] + fx * PROMPT_OUT, c[1] + fz * PROMPT_OUT), (c[0] - fx * PROMPT_OUT, c[1] - fz * PROMPT_OUT)))
        self._graph()

    def paths_blocked(self):
        """Stalls whose platform reaches into a plot path (plotPathWidth wide, from the rim to the gate):
        (slot, plot, studs the platform reaches in from the path's edge)."""
        half = PLOT_PATH / 2
        length = self.plot_inner - (self.a + RIM)
        hits = []
        for k, (ang, side) in enumerate(self.plots):
            path = ccw(rect(ang, self.a + RIM + length / 2, side, half, length / 2, length / 2))
            tx, tz = t(ang)
            for s, platform in enumerate(self.platforms):
                inside = clip(platform, path)
                if len(inside) >= 3 and abs(area2(inside)) / 2 > 1e-6:
                    lats = [p[0] * tx + p[1] * tz - side for p in inside]
                    if min(lats) < 0 < max(lats):
                        reach = half + min(max(lats), -min(lats))
                    else:
                        reach = half - min(abs(v) for v in lats)
                    hits.append((s + 1, k + 1, reach))
        return hits

    def mast_gap(self):
        """Square hub: the smallest distance between two plot masts' centres. A mast stands at the rim end of its
        plot path, mastSide beside the path's centre line, on the side farther from the Dig Tower (Layout.luau)."""
        tower = at(0, self.a + LIP + TOWER_D / 2)
        out = self.a + STAIR + MAST_OUT
        masts = []
        for (ang, side) in self.plots:
            plus, minus = at(ang, out, side + MAST_SIDE), at(ang, out, side - MAST_SIDE)
            far = plus if math.dist(plus, tower) >= math.dist(minus, tower) else minus
            masts.append(far)
        return min(math.dist(p, q) for i, p in enumerate(masts) for q in masts[i + 1:])

    def _graph(self):
        nodes = list(self.starts)
        for g in self.goals:
            nodes += list(g)
        for ob in self.obstacles:
            nodes += ob
        test = [grow(ob, -0.01) for ob in self.obstacles]
        n = len(nodes)
        adj = [[] for _ in range(n)]
        for i in range(n):
            for j in range(i + 1, n):
                a, b = nodes[i], nodes[j]
                if any(blocked(a, b, ob) for ob in test):
                    continue
                w = math.hypot(a[0] - b[0], a[1] - b[1])
                adj[i].append((j, w))
                adj[j].append((i, w))
        self.nodes, self.adj = nodes, adj

    def from_plot(self, k, path_only=False):
        """Shortest routes from plot k (0-based) to every stall: (length from the gate, side, waypoints)."""
        dist = [math.inf] * len(self.nodes)
        prev = [-1] * len(self.nodes)
        dist[k] = 0.0
        heap = [(0.0, k)]
        while heap:
            du, u = heapq.heappop(heap)
            if du > dist[u]:
                continue
            for v, w in self.adj[u]:
                if du + w < dist[v]:
                    dist[v] = du + w
                    prev[v] = u
                    heapq.heappush(heap, (dist[v], v))
        out = []
        base = len(self.starts)
        for s in range(len(self.stalls)):
            best = None
            for which, name in ((0, "path side"), (1, "pit side")):
                if path_only and which == 1:
                    continue
                node = base + 2 * s + which
                length = dist[node] + GATE_STEP  # from the gate centre
                if dist[node] < math.inf and (best is None or length < best[0]):
                    path, u = [], node
                    while u != -1:
                        path.append(self.nodes[u])
                        u = prev[u]
                    best = (length, name, [self.gates[k]] + path[::-1])
            out.append(best)
        return out


def points(route):
    return [[round(x, 2), round(z, 2)] for x, z in route[2]]


def study(shape, size, plots, routes, label):
    hub = Hub(shape, size, plots)
    table = [hub.from_plot(k) for k in range(plots)]
    one_sided = [hub.from_plot(k, path_only=True) for k in range(plots)]
    unreachable = sum(1 for row in table for cell in row if cell is None)
    far = max((cell[0], k, s) for k, row in enumerate(table) for s, cell in enumerate(row) if cell)
    far1 = max((cell[0], k, s) for k, row in enumerate(one_sided) for s, cell in enumerate(row) if cell)

    def worst_sell(slots):
        return max((min((table[k][s][0], s) for s in slots) + (k,)) for k in range(plots))
    config_sells = sells(ROUND_ORDER if shape == "round" else SQUARE_ORDER)
    cfg_worst = worst_sell(config_sells)
    best = min((worst_sell(c)[0], c) for c in itertools.combinations(range(12), 3))
    best_worst = worst_sell(best[1])
    gate_rim = hub.plot_inner - (hub.a + LIP + 1)
    notes = []
    if unreachable:
        notes.append(f"{unreachable} unreachable")
    if shape == "round" and not hub.north_stalls:
        notes.append("the tower's sector has no stalls")
    blocked_paths = hub.paths_blocked()
    if blocked_paths:
        notes.append("FAULT, stalls in plot paths: " + ", ".join(f"slot {s} reaches {r:.2f} studs into plot {p}'s path" for s, p, r in blocked_paths))
    if shape == "square":
        gap = hub.mast_gap()
        if gap < MAST_THICK + 1:
            notes.append(f"FAULT, masts meet: two plot masts stand {gap:.2f} studs apart (the plot paths end at the pit's corners; plotOffset {SQ_PLOT_OFFSET:.0f} needs a side of at least {2 * (SQ_PLOT_OFFSET + PLOT_PATH / 2):.0f})")
    walked = WALKED.get((shape, int(size), plots))
    if walked:
        notes.append("walked on v1's routes: " + walked)
    print(f"{label:<18} {plots} plots | gate to rim {gate_rim / WALK:4.2f} s | farthest stall {far[0] / WALK:5.2f} s "
          f"({far[0]:.1f} studs, plot {far[1] + 1} to slot {far[2] + 1}, {table[far[1]][far[2]][1]}) | "
          f"from the path side only {far1[0] / WALK:5.2f} s (plot {far1[1] + 1} to slot {far1[2] + 1}) | "
          f"nearest sell, sells in the config's slots {[s + 1 for s in config_sells]}: {cfg_worst[0] / WALK:5.2f} s (plot {cfg_worst[2] + 1} to slot {cfg_worst[1] + 1}, {table[cfg_worst[2]][cfg_worst[1]][1]}) | "
          f"best three slots {[s + 1 for s in best[1]]}: {best_worst[0] / WALK:5.2f} s (plot {best_worst[2] + 1})"
          + "".join(" | " + n for n in notes))

    def entry(rows, plot, slot):
        r = rows[plot][slot]
        return {"plot": plot + 1, "slot": slot + 1, "studs": round(r[0], 1), "side": r[1], "points": points(r)}
    key = f"{shape}{int(size)}_{plots}"
    routes[key] = {
        "shape": shape, "size": size, "plots": plots,
        "stalls_deg": [round(math.degrees(math.atan2(at(a_, o_, s_)[0], -at(a_, o_, s_)[1])) % 360, 2) for (a_, o_, s_, f_) in hub.stalls],
        "farthest": entry(table, far[1], far[2]),
        "farthest_path_side_only": entry(one_sided, far1[1], far1[2]),
        "sell_best": dict(entry(table, best_worst[2], best_worst[1]), slots=[s + 1 for s in best[1]]),
        "sell_config": dict(entry(table, cfg_worst[2], cfg_worst[1]), slots=[s + 1 for s in config_sells]),
    }
    return hub, table


def cells():
    print("== 1. Dig cells of 4 studs (grid lines through the pit centre) ==")
    poly = ccw(polygon(ROUND_SIDES, ROUND_R))
    whole = cut = 0
    cut_area = 0.0
    full = CELL * CELL
    reach = int(ROUND_R / math.cos(math.pi / ROUND_SIDES) // CELL) + 2
    for i in range(-reach, reach):
        for j in range(-reach, reach):
            cell = [(i * CELL, j * CELL), ((i + 1) * CELL, j * CELL), ((i + 1) * CELL, (j + 1) * CELL), (i * CELL, (j + 1) * CELL)]
            inside = clip(ccw(cell), poly)
            part = abs(area2(inside)) / 2 if len(inside) >= 3 else 0.0
            if part > full - 1e-6:
                whole += 1
            elif part > 1e-6:  # a cell that only touches the wall has no area inside and is not cut
                cut += 1
                cut_area += part
    area = abs(area2(poly)) / 2
    print(f"round, 24 sides, radius {ROUND_R:.0f}: area {area:,.0f} sq studs; {whole} whole cells ({whole * full:,.0f} sq studs, {whole * full / area * 100:.1f}%) and {cut} cells cut by the wall"
          f" ({cut / (whole + cut) * 100:.1f}% of the {whole + cut} cells on a layer; the cut cells hold {cut_area:,.0f} sq studs of the pit, {cut_area / cut:.1f} of 16 each on average)")
    for side in (96, 112, 120, 128):
        n = side / CELL
        print(f"square, side {side}: area {side * side:,} sq studs ({side * side / area * 100:.0f}% of the round pit); {n:.0f} x {n:.0f} = {n * n:.0f} whole cells, 0 cut;"
              f" rim length {4 * side} studs ({4 * side / (2 * ROUND_SIDES * ROUND_R * math.tan(math.pi / ROUND_SIDES)) * 100:.0f}% of the round rim); wall to wall {side}, corner to corner {side * math.sqrt(2):.0f}")
    print()
    print("== 2. Shell pieces per ring and tile fit ==")
    print(f"round: a wall ring is {ROUND_SIDES} boxes; a floor, cap or trim ring is {ROUND_SIDES} boxes and {2 * ROUND_SIDES} wedges; the tile is 4.213 studs wide on the rings where it fits a side a whole number of times"
          " (apothems at multiples of 16: 64, 80, 96, ...), and the checker closes round the ring by itself only where that number is even (64, 96, 128, 160) (CP1_TESTS.md, 'The ring joint')")
    print("square: a wall ring is 4 boxes; a floor, cap or trim ring is 4 boxes and 8 wedges; the tile is 4 studs wide on any wall that stands on the 4-stud grid, whose length is then a whole number of squares")
    for side in (96, 112, 120, 128):
        n = side / CELL
        print(f"  side {side}: {n:.0f} squares per wall ({'even' if n % 2 == 0 else 'odd'}); the checker continues round a corner by itself when the count is even")
    print()


def main():
    cells()
    routes = {}
    print("== 3. Walk targets (brief 6.6: gate to rim 5 s, nearest sell stand 8 s, farthest station 20 s), computed ==")
    print(f"Margins: {BODY:.0f} studs from stalls and tower legs, {PLOT_GROW:.0f} from plot fences, {PIT_MARGIN:.0f} from the stair band. 'walked' = the v1 routes in play mode, 2026-11-29.")
    print("Round hubs (stalls by Layout.luau's rules):")
    for radius in (48, 64, 80):
        for plots in (6, 8):
            study("round", radius, plots, routes, f"round, radius {radius}")
    print("Square hubs (same bands as the round hub: rim 16, stalls 28, ring path 24; plots two per side):")
    for side in (96, 112, 120, 128):
        tables = {}
        for plots in (6, 8):
            tables[plots] = study("square", side / 2, plots, routes, f"square, side {side}")[1]

        # one set of three sell slots for both plot counts: the smallest worst case over 6 and 8 plots
        def worst(combo):
            return max(min(tables[n][k][s][0] for s in combo) for n in (6, 8) for k in range(n))
        best = min((worst(c), c) for c in itertools.combinations(range(12), 3))
        ties = [c for c in itertools.combinations(range(12), 3) if worst(c) <= best[0] + 0.5]

        def six(c):
            return max(min(tables[6][k][s][0] for s in c) for k in range(6))
        pick = min(ties, key=six)
        print(f"   one choice for both plot counts: slots {[s + 1 for s in pick]}: worst {worst(pick) / WALK:.2f} s with 8 plots, {six(pick) / WALK:.2f} s with 6"
              f" (the smallest worst case over both is {best[0] / WALK:.2f} s; {len(ties)} choices come within 0.5 studs of it)")
    if len(sys.argv) > 2:
        with io.open(sys.argv[2], "w", encoding="utf-8", newline="\n") as f:
            json.dump(routes, f, indent=1)
        print(f"\nwrote {sys.argv[2]} (the worst routes as waypoints, x east and z south of the pit centre)")


if __name__ == "__main__":
    main()
