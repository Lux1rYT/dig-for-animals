# Extra checks for the Leaderboards slot (round hub): plot-path clearance, rim side roles behind it, distance to the
# map, and a control run of mapSight with a 16 x 16 x 60 solid block on the slot (6 and 8 plots).
import math
import numpy as np
import slot_sight as S
from slot_sight import at, t_, d_, layout, rects_touch, stationRadius, R, rimOuter, plotInner, STATIONS

for N in (6, 8):
    plots, angles, north = layout(N)
    a7 = angles[6]
    stall = {'c': at(a7, stationRadius), 'axis': t_(a7), 'hw': 8, 'hd': 8}
    gaps = []
    for k, a in plots:
        path = {'c': at(a, (plotInner + rimOuter) / 2), 'axis': t_(a), 'hw': 6, 'hd': (plotInner - rimOuter) / 2}
        lo, hi = 0.0, 100.0
        if rects_touch(path, stall, 0):
            gaps.append((k, a, 0.0)); continue
        for _ in range(50):
            m = (lo + hi) / 2
            if rects_touch(path, stall, m): hi = m
            else: lo = m
        gaps.append((k, a, lo))
    gaps.sort(key=lambda g: g[2])
    print(f"N={N}: slot 7 at {a7}: nearest plot paths (SAT gap in studs):", [(k, a, round(g, 2)) for k, a, g in gaps[:2]])
    # rim side roles (HubBuild.sideRoles) near the slot
    n = 24; step = 15; reach = step / 2 + math.degrees(6 / R)
    stair = {3, 7, 11} if N == 6 else {3, 6, 9}
    stair = stair | {24 - s for s in stair}
    roles = {}
    for i in range(n):
        a = i * step; role = "free"
        if i == 0: role = "notch"
        elif i in stair: role = "stair"
        else:
            for k, pa in plots:
                if abs((a - pa + 540) % 360 - 180) < reach - 0.01: role = "path"
            if role == "free" and (i <= 1 or i >= n - 1): role = "tower"
        roles[i] = role
    for want in (60, 180, 300):
        best, bg = None, None
        for i in range(n):
            if roles[i] == "free":
                g = abs((i * step - want + 540) % 360 - 180)
                if g <= step and (bg is None or g < bg): best, bg = i, g
        if best is not None: roles[best] = "board"
    for i in range(n):
        if roles[i] == "free": roles[i] = "rail"
    print("   rim sides 11..15:", [(i, i * 15, roles[i]) for i in range(11, 16)])
    c = at(a7, stationRadius)
    print("   slot centre", np.round(c, 2), "front faces bearing", a7, "back faces bearing", (a7 + 180) % 360,
          "; to the map's pit face centre (0, 60, -65.5):", round(float(np.linalg.norm(np.array([0, 0, -65.5]) - np.array([c[0], 0, c[2]]))), 1), "studs in plan")
    # the pads in world radius terms
    print("   path pad radius", stationRadius + 13 - 2.5, "to", stationRadius + 13 + 2.5, "; pit pad radius", stationRadius - 11 - 2.5, "to", stationRadius - 11 + 2.5,
          "; ring path starts at", rimOuter + 28, "; rim walkway ends at", rimOuter)

# control: mapSight with the generated stalls, and with slot 7 replaced by a 16 x 16 x 60 solid block
orig = S.stall_boxes
def patched(a, owner):
    if owner.startswith("Station7_"):
        c0 = at(a, stationRadius)
        return [S.Box("Block60", owner, c0 + np.array([0, 30, 0]), S.frame_axes(a), (16, 60, 16))], 0
    return orig(a, owner)
for N in (6, 8):
    base = S.map_sight(N)
    S.stall_boxes = patched
    test = S.map_sight(N)
    S.stall_boxes = orig
    diff = [(b, t) for b, t in zip(base, test) if b != t]
    print(f"N={N}: mapSight lines with a 16x16x60 block on slot 7 that differ from the generated stall: {len(diff)}")
    for b, t in diff: print("   ", b, "|", t)
    if N == 8:
        for line in base: print("   8-plot baseline:", line)
