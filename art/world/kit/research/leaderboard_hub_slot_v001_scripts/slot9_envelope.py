# Height envelope (lowest sight ray over each 2-stud cell of the 16 x 16 footprint) for a given slot, kit frame:
# kit x = viewer's right seen from the ring path = -(stall x), kit y = toward the pit = stall z.
import sys, math
import numpy as np
from slot_sight import rays, slot_cross, at, t_, d_, stationRadius, STATIONS

N = int(sys.argv[1]); slot = int(sys.argv[2])
R_, plots, angles = rays(N)
a = angles[slot - 1]
c = at(a, stationRadius); tx = t_(a); tz = -d_(a)
allc, cnt = {}, {}
for (k, where, eye, row, ang, E, P) in R_:
    s = slot_cross(E, P, a)
    if not s: continue
    ts = np.linspace(s[0], s[1], 800)
    pts = E[None, :] + ts[:, None] * 1.002 * (P - E)[None, :]
    xl = (pts - c) @ tx; zl = (pts - c) @ tz
    for x, z, y in zip(xl, zl, pts[:, 1]):
        kx, ky = -x, z
        ci, cj = min(7, max(0, int(math.floor((kx + 8) / 2)))), min(7, max(0, int(math.floor((ky + 8) / 2))))
        allc[(ci, cj)] = min(allc.get((ci, cj), 1e9), y)
        if ang <= 60:
            cnt[(ci, cj)] = min(cnt.get((ci, cj), 1e9), y)
print(f"N={N} slot {slot} {STATIONS[slot-1]} at {a}: lowest ray per 2-stud cell (kit frame; all cast rays / rays to faces <= 60 deg)")
print("kit y (to pit) rows top = back; kit x columns -8..8 (viewer's right positive)")
for cj in range(7, -1, -1):
    r = []
    for ci in range(8):
        v = allc.get((ci, cj)); w = cnt.get((ci, cj))
        r.append(("  .  " if v is None else f"{v:5.1f}") + "/" + ("  .  " if w is None else f"{w:5.1f}"))
    print(f" y {cj*2-8:+3d}..{cj*2-6:+3d} " + " ".join(r))
