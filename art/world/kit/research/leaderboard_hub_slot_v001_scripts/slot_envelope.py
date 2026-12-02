# Which mapSight rays cross each stall slot's 16 x 16 footprint (round hub, 6 and 8 plots), the lowest such ray per
# slot, and for the Leaderboards slot the nearest ray and a 2-stud height envelope. Uses slot_sight.py's geometry,
# which reproduces the measured CP2 mapSight lines exactly.
import math
import numpy as np
from slot_sight import rays, slot_cross, plan_gap, at, t_, d_, stationRadius, STATIONS

def local(a, p):
    c = at(a, stationRadius)
    return float((p - c) @ t_(a)), float((p - c) @ (-d_(a)))

for N in (6, 8):
    R_, plots, angles = rays(N)
    print(f"=== N={N}: {len(R_)} rays cast")
    for i, a in enumerate(angles, 1):
        hits = []
        for (k, where, eye, row, ang, E, P) in R_:
            s = slot_cross(E, P, a)
            if s:
                y0 = E[1] + s[0] * 1.002 * (P[1] - E[1])
                hits.append((y0, k, where, eye, row, ang))
        if hits:
            counting = [h for h in hits if h[5] <= 60]
            lo = min(hits); loC = min(counting) if counting else None
            pl = sorted({(h[1], h[2], h[3]) for h in hits})
            print(f"  slot {i} {STATIONS[i-1]} @ {a:.2f}: {len(hits)} rays cross; lowest {lo[0]:.2f} (plot {lo[1]} {lo[2]} {lo[3]} -> {lo[4]}, {lo[5]:.0f} deg)"
                  + (f"; lowest of faces <= 60 deg {loC[0]:.2f} (plot {loC[1]} {loC[2]} {loC[3]} -> {loC[4]})" if loC else "") + f"; from {pl}")
        else:
            print(f"  slot {i} {STATIONS[i-1]} @ {a:.2f}: no ray crosses")
    # the Leaderboards slot: nearest rays
    a7 = angles[6]
    best = []
    for (k, where, eye, row, ang, E, P) in R_:
        g = plan_gap(E, P, a7)
        best.append((g, k, where, eye, row, ang, E, P))
    best.sort(key=lambda b: b[0])
    print(f"  Leaderboards slot 7 @ {a7:.2f}: nearest rays (L-inf gap outside the 16 x 16 square, slot frame):")
    seen = set()
    for g, k, where, eye, row, ang, E, P in best:
        key = (k, where, eye)
        if key in seen: continue
        seen.add(key)
        # closest approach point: sample the segment, take the point with the smallest L-inf distance to the square
        ts = np.linspace(0, 1.002, 20001)
        pts = E[None, :] + ts[:, None] * (P - E)[None, :]
        c = at(a7, stationRadius); tx = t_(a7); tz = -d_(a7)
        xl = (pts - c) @ tx; zl = (pts - c) @ tz
        dist = np.maximum(np.abs(xl) - 8, np.abs(zl) - 8)
        j = int(np.argmin(dist))
        print(f"    plot {k} {where} {eye} -> {row} ({ang:.0f} deg): gap {g:.2f}; closest at stall x {xl[j]:.2f}, z {zl[j]:.2f} (kit x {-xl[j]:.2f}, y {zl[j]:.2f}), ray height there {pts[j][1]:.2f}")
        if len(seen) >= 6: break
    # envelope on a wider square round slot 7: the lowest ray over each 2-stud cell from -16 to 16 (slot frame)
    print("  lowest ray height over 2-stud cells, slot frame x (clockwise) -16..16, z (to the pit) -16..16; '.' = no ray")
    cells = {}
    c = at(a7, stationRadius); tx = t_(a7); tz = -d_(a7)
    for (k, where, eye, row, ang, E, P) in R_:
        s = slot_cross(E, P, a7, 8, 8)
        if not s: continue
        ts = np.linspace(s[0], s[1], 400)
        pts = E[None, :] + ts[:, None] * 1.002 * (P - E)[None, :]
        xl = (pts - c) @ tx; zl = (pts - c) @ tz
        for x, z, y in zip(xl, zl, pts[:, 1]):
            ci, cj = int(math.floor(x / 2)), int(math.floor(z / 2))
            if -8 <= ci < 8 and -8 <= cj < 8:
                cells[(ci, cj)] = min(cells.get((ci, cj), 1e9), y)
    for cj in range(7, -9, -1):
        row = []
        for ci in range(-8, 8):
            v = cells.get((ci, cj))
            row.append(f"{v:5.1f}" if v is not None else "    .")
        print(f"   z {cj*2:+3d}..{cj*2+2:+3d} " + " ".join(row))
