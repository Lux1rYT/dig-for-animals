# Sight rays of HubTests.mapSight against the hub's stall slots, from WorldConfig numbers (round hub).
# Reproduces Layout.surface (round), HubBuild.tower's map rows, HubBuild.station's generated stall (Phase 2)
# and HubTests.mapSight's eyes, samples and clear rule. Pure geometry; nothing is read from Studio.
import math, sys
import numpy as np

# ---- WorldConfig numbers
R = 64; rimWidth = 16; stationBand = 28; ringPathWidth = 24; plotGap = 4
SX, SZ = 16, 16
spawnOut = 13; rimLipWidth = 2; towerDepth = 22; towerWidth = 26; towerLeg = 5; towerClearance = 1
towerHeight = 96; towerSignBase = 30; signH = 60; header = 6; proud = 0.5
towerBraces = (12, 22, 93); tie = 2; headOver = 3; headH = 8
stairWidth = 8; mastOut = 1; mastSide = 8; mastHeight = 26; mastT = 1.2; mastFlag = (6, 4); rimRise = 0.5
stationCount = 12
# HubTests.PARAMS
headHeight = 4.5; cameraBack = 12; cameraUp = 4
sampleU = (-0.8, -0.4, 0, 0.4, 0.8); sampleV = (-0.6, 0, 0.6); sampleProud = 0.05
clearShare = 0.9; clearAngle = 60; hitTol = 0.3; rimOut = 12
NROWS = 10

rimInner = R; rimOuter = R + rimWidth
stationRadius = (rimOuter + rimOuter + stationBand) / 2
pathOuter = rimOuter + stationBand + ringPathWidth
plotInner = pathOuter + plotGap
UP = np.array([0.0, 1.0, 0.0])

def d_(a):
    a = math.radians(a); return np.array([math.sin(a), 0.0, -math.cos(a)])
def t_(a):
    a = math.radians(a); return np.array([math.cos(a), 0.0, math.sin(a)])
def at(a, out, y=0.0, side=0.0):
    return d_(a) * out + t_(a) * side + UP * y

def rects_touch(a, b, gap):
    def corners(r):
        ax = r['axis']; ac = np.array([-ax[2], 0, ax[0]])
        return [r['c'] + ax * (s1 * r['hw']) + ac * (s2 * r['hd']) for s1, s2 in ((1, 1), (1, -1), (-1, 1), (-1, -1))]
    ca, cb = corners(a), corners(b)
    for r in (a, b):
        for axis in (r['axis'], np.array([-r['axis'][2], 0, r['axis'][0]])):
            pa = [p @ axis for p in ca]; pb = [p @ axis for p in cb]
            if max(pa) + gap <= min(pb) or max(pb) + gap <= min(pa):
                return False
    return True

def layout(N):
    sector = 360 / N
    plots = [(k, (k - 0.5) * sector) for k in range(1, N + 1)]
    tower = {'c': at(0, R + rimLipWidth + towerDepth / 2), 'axis': t_(0), 'hw': towerWidth / 2, 'hd': towerDepth / 2}
    flank = sector / 4
    fr = {'c': at(flank, stationRadius), 'axis': t_(flank), 'hw': SX / 2, 'hd': SZ / 2}
    north = not rects_touch(tower, fr, towerClearance)
    sectors = list(range(0 if north else 1, N))
    per = stationCount // len(sectors); extra = stationCount - per * len(sectors)
    angles = []
    for k, j in enumerate(sectors, 1):
        n = per + (1 if ((k - 1) * extra) % len(sectors) < extra else 0)
        for s in range(1, n + 1):
            off = 0 if n == 1 else (s - (n + 1) / 2) * sector / n
            angles.append((j * sector + off) % 360)
    angles.sort()
    return plots, angles, north

STATIONS = ["Index", "Sell1", "Gear", "Codes", "Upgrade", "Sell2", "Leaderboards", "Pets", "Event", "Sell3", "Spare", "Rebirth"]

# ---- boxes: centre, 3x3 axes (columns), half sizes, name, owner
class Box:
    def __init__(s, name, owner, c, axes, size, visible=True):
        s.name, s.owner, s.c, s.A, s.h, s.visible = name, owner, np.array(c, float), np.array(axes, float), np.array(size, float) / 2, visible
    def hit(s, o, d):  # smallest t in (0, 1] of the ray o + t d entering the box, or None
        tmin, tmax = 0.0, 1.0
        p = s.c - o
        for i in range(3):
            ax = s.A[:, i]; e = ax @ p; f = ax @ d
            if abs(f) > 1e-12:
                t1, t2 = (e + s.h[i]) / f, (e - s.h[i]) / f
                if t1 > t2: t1, t2 = t2, t1
                tmin, tmax = max(tmin, t1), min(tmax, t2)
                if tmin > tmax: return None
            elif -e - s.h[i] > 0 or -e + s.h[i] < 0:
                return None
        return tmin if tmin > 1e-9 else None

def frame_axes(a):
    return np.column_stack([t_(a), UP, -d_(a)])

def tower_boxes():
    B = []
    I = np.eye(3)
    inner, outer = R + rimLipWidth + towerLeg / 2, R + rimLipWidth + towerDepth - towerLeg / 2
    mid = (inner + outer) / 2; legX = (towerWidth - towerLeg) / 2
    for out in (inner, outer):
        y0 = rimRise if out < rimOuter else 0
        for side in (-1, 1):
            B.append(Box("Leg", "DigTower", at(0, out, (towerHeight + y0) / 2, side * legX), I, (towerLeg, towerHeight - y0, towerLeg)))
    for k, y in enumerate(towerBraces, 1):
        B.append(Box(f"Brace{k}", "DigTower", at(0, inner, y), I, (towerWidth, tie, tie)))
        B.append(Box(f"BraceBack{k}", "DigTower", at(0, outer, y), I, (towerWidth, tie, tie)))
        for side in (-1, 1):
            B.append(Box(f"BraceSide{k}", "DigTower", at(0, mid, y, side * legX), I, (tie, tie, outer - inner)))
    B.append(Box("Head", "DigTower", at(0, mid, towerHeight + headH / 2), I, (towerWidth + 2 * headOver, headH, towerDepth + 2 * headOver)))
    # map rows: core (Front/Back faces) and two wings (Left/Right faces)
    gapX, gapZ = towerWidth - 2 * towerLeg, towerDepth - 2 * towerLeg
    wingW = (towerWidth + 2 * proud - gapX) / 2
    centre = at(0, mid, towerSignBase + signH / 2)
    rows = [("BiomeMapSign", header, signH / 2 - header / 2)]
    bandH = (signH - header) / NROWS
    for i in range(1, NROWS + 1):
        rows.append((f"MapBand{i}", bandH, signH / 2 - header - (i - 0.5) * bandH))
    faces = []
    for name, h, y in rows:
        core = Box(name, "DigTower", centre + UP * y, I, (gapX, h, towerDepth + 2 * proud))
        B.append(core)
        faces.append((name, core, np.array([0, 0, -1.0])))   # Front (-Z, away from the pit)
        faces.append((name, core, np.array([0, 0, 1.0])))    # Back (+Z, toward the pit)
        for side in (-1, 1):
            w = Box(name + ("_L" if side < 0 else "_R"), "DigTower", centre + UP * y + np.array([side * (gapX + wingW) / 2, 0, 0]), I, (wingW, h, gapZ))
            B.append(w)
            faces.append((name, w, np.array([float(side), 0, 0])))
    return B, faces, [r[0] for r in rows]

def samples(part, n):
    s = part.h * 2
    if abs(n[2]) > 0.5:
        u, w = np.array([1.0, 0, 0]), s[0]
    else:
        u, w = np.array([0, 0, 1.0]), s[2]
    pts = []
    for a in sampleU:
        for b in sampleV:
            pts.append(part.c + n * s / 2 + n * sampleProud + u * (a * w / 2) + UP * (b * s[1] / 2))
    return pts

def stall_boxes(a, owner):
    """HubBuild.station's generated stall (Phase 2), visible parts above the platform that can stop a ray."""
    c0 = at(a, stationRadius); F = frame_axes(a)
    B = []
    def box(name, size, x, y, z, axes=None):
        p = c0 + F @ np.array([x, y + size[1] / 2, z])
        B.append(Box(name, owner, p, F if axes is None else axes, size))
    post, postFront, postBack, cap, beam = 2, 9, 13.5, (2.5, 0.8, 2.5), 1.2
    px, pz = SX / 2 - post / 2, SZ / 2 - post / 2
    box("Platform", (SX, 1, SZ), 0, 0, 0)
    for sx in (-1, 1):
        for sz in (-1, 1):
            h = postFront if sz < 0 else postBack
            box("Post", (post, h, post), sx * px, 0, sz * pz)
            box("PostCap", cap, sx * px, h, sz * pz)
    box("BeamFront", (SX, beam, beam), 0, postFront - beam, -pz)
    box("BeamBack", (SX, beam, beam), 0, postBack - beam, pz)
    th, overFront, overBack, overSide, stripes = 0.9, 2.5, 1, 1, 5
    rise = postBack - postFront; slope = math.atan2(rise, pz * 2)
    z0, z1 = -pz - overFront, pz + overBack; zMid = (z0 + z1) / 2
    yMid = postFront + (zMid + pz) * rise / (pz * 2) + th / 2 + cap[1]
    length = (z1 - z0) / math.cos(slope); width = (SX + overSide * 2) / stripes
    c, s = math.cos(-slope), math.sin(-slope)
    Rx = np.array([[1, 0, 0], [0, c, -s], [0, s, c]])
    for i in range(1, stripes + 1):
        x = (i - (stripes + 1) / 2) * width
        B.append(Box("Awning", owner, c0 + F @ np.array([x, yMid, zMid]), F @ Rx, (width, th, length)))
        eave = postFront + (z0 + pz) * rise / (pz * 2) + cap[1]
        box("Valance", (width, 2, 0.5), x, eave - 2, z0 + 0.25)
    box("CounterPath", (12, 4, 3), 0, 1, -4.5)
    box("CounterPit", (12, 3.4, 2), 0, 1, 5)
    box("Shelf", (11, 0.5, 2.4), 0, 7.2, 0)
    signBottom = postBack + cap[1] + th + 0.8
    for sx in (-1, 1):
        box("SignPost", (0.8, signBottom - postBack + 0.8, 0.8), sx * px, postBack, pz)
    box("Sign", (SX, 5, 0.6), 0, signBottom, pz)
    box("SignFrame", (SX + 1, 5 + 1, 0.3), 0, signBottom - 0.5, pz)
    return B, signBottom

def mast_boxes(plots):
    B = []
    out = rimInner + stairWidth + mastOut
    for k, a in plots:
        sign = 1 if a < 180 else -1
        base = at(a, out, rimRise, sign * mastSide); F = frame_axes(a)
        B.append(Box(f"Mast{k}", "Masts", base + UP * mastHeight / 2, F, (mastT, mastHeight, mastT)))
        fc = base + F @ np.array([sign * (mastFlag[0] / 2 + mastT / 2), mastHeight - mastFlag[1] / 2 - 0.5, 0])
        B.append(Box(f"MastFlag{k}", "Masts", fc, F, (mastFlag[0], mastFlag[1], 0.3)))
    return B

def eyes(plots):
    out = []
    for k, a in plots:
        for where, g in (("spawn", at(a, plotInner - spawnOut)), ("rim", at(a, rimInner + rimOut))):
            head = g + UP * headHeight
            toPit = -d_(a)
            cam = head - toPit * cameraBack + UP * cameraUp
            out.append((k, a, where, "head", head))
            out.append((k, a, where, "camera", cam))
    return out

def map_sight(N, stall_angles_boxes=True):
    plots, angles, north = layout(N)
    TB, faces, order = tower_boxes()
    boxes = list(TB) + mast_boxes(plots)
    for i, a in enumerate(angles, 1):
        b, _ = stall_boxes(a, f"Station{i}_{STATIONS[i-1]}")
        boxes += b
    lines = []
    for k, a, where, eye_name, E in eyes(plots):
        clear = 0; blockers = {}
        for band in order:
            ok = False
            for name, part, n in faces:
                if name != band: continue
                fc = part.c + n * part.h
                ang = math.degrees(math.acos(max(-1, min(1, n @ ((E - fc) / np.linalg.norm(E - fc))))))
                seen = 0
                for pt in samples(part, n):
                    to = pt - E
                    if n @ (-to) > 0:
                        d = to * 1.002
                        best, bb = None, None
                        for bx in boxes:
                            t = bx.hit(E, d)
                            if t is not None and (best is None or t < best):
                                best, bb = t, bx
                        if best is None or bb is part or np.linalg.norm(E + d * best - pt) < hitTol:
                            seen += 1
                        else:
                            key = bb.owner + "." + bb.name
                            blockers[key] = blockers.get(key, 0) + 1
                share = seen / 15
                if share >= clearShare and ang <= clearAngle:
                    ok = True
            clear += ok
        top = max(blockers.items(), key=lambda kv: kv[1])[0] if blockers else ""
        lines.append(f"{where} of plot {k}, {eye_name}: {clear} of {len(order)} rows clear{', main blocker ' + top if top else ''}")
    return lines

def rays(N):
    """Every ray mapSight casts (eye to a sample point on a face that faces the eye), with its face's angle."""
    plots, angles, north = layout(N)
    TB, faces, order = tower_boxes()
    out = []
    for k, a, where, eye_name, E in eyes(plots):
        for name, part, n in faces:
            fc = part.c + n * part.h
            ang = math.degrees(math.acos(max(-1, min(1, n @ ((E - fc) / np.linalg.norm(E - fc))))))
            for pt in samples(part, n):
                to = pt - E
                if n @ (-to) > 0:
                    out.append((k, where, eye_name, name, ang, E, pt))
    return out, plots, angles

def slot_cross(E, P, a, half=8.0, ext=0.0):
    """Plan crossing of segment E->P with a slot's footprint (half-size + ext). Returns (s0, s1) or None."""
    c = at(a, stationRadius); tx = t_(a); tz = -d_(a)
    d = (P - E) * 1.002
    s0, s1 = 0.0, 1.0
    for ax in (tx, tz):
        e = (E - c) @ ax; f = d @ ax; h = half + ext
        if abs(f) < 1e-12:
            if abs(e) > h: return None
            continue
        t1, t2 = (-h - e) / f, (h - e) / f
        if t1 > t2: t1, t2 = t2, t1
        s0, s1 = max(s0, t1), min(s1, t2)
        if s0 > s1: return None
    return s0, s1

def plan_gap(E, P, a, half=8.0):
    """Smallest plan distance between segment E->P and the slot's square footprint (0 if they cross)."""
    if slot_cross(E, P, a, half) is not None:
        return 0.0
    lo, hi = 0.0, 60.0
    for _ in range(40):
        m = (lo + hi) / 2
        if slot_cross(E, P, a, half, m) is not None: hi = m
        else: lo = m
    return hi  # an L-infinity distance in the slot's frame (a square grown by m)

if __name__ == "__main__":
    mode = sys.argv[1] if len(sys.argv) > 1 else "all"
    if mode in ("all", "layout"):
        for N in (6, 8):
            plots, angles, north = layout(N)
            print(f"N={N} plots", [a for _, a in plots], "north stalls", north)
            print("  slots", [(i, STATIONS[i-1], round(a, 2)) for i, a in enumerate(angles, 1)])
    if mode in ("all", "validate"):
        for line in map_sight(6):
            print(line)
