"""What Roblox should see: for every shovel, where rays fired at its front hit, worked out from the design geometry.

  py verify_expected.py        writes out/verify/<Id>.json and out/verify/index.json

verify_studio.luau then builds each shovel with ShovelBuild in Studio, fires the same rays and compares. A wrong wedge
turn, a mirrored piece or a misplaced part shows up as rays that land somewhere else. The rays run along Roblox +Z
(from in front of the blade toward its back), on a grid chosen to stay off the 1/8 stud lines the parts sit on.
Coordinates are Roblox's, relative to the grip point.
"""
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import kit  # noqa: E402
import roster  # noqa: E402

OUT = os.path.join(HERE, 'out', 'verify')
# Step 5/32 and an offset of 0.015 keep every ray at least 0.015 studs from the 1/16 lines that part edges sit on
# (a first grid had one row 0.0001 from an edge: 26 rays tied there, at a height where a float cannot tell).
X0, DXY, NX = -3.4225, 0.15625, 44
Y0, NY = -3.985, 54
MISS = -99.0


def planes(S):
    """Each part as a list of (point, outward normal) in Roblox coordinates relative to the grip."""
    g = (0.0, 0.0, S.grip_z)
    out = []
    for p in S.parts:
        fs = []
        for pts, n, _ in kit.faces(p):
            fs.append((kit._rbx(kit.vsub(pts[0], g)), kit._rbx(n)))
        out.append(fs)
    return out


def cast(parts, ox, oy):
    """First hit of the ray from (ox, oy, -50) along +Z: returns z, or MISS."""
    best = None
    for fs in parts:
        t_in, t_out = -1e9, 1e9
        ok = True
        for (px, py, pz), (nx, ny, nz) in fs:
            dist = (px - ox) * nx + (py - oy) * ny + (pz + 50.0) * nz      # (p - o) . n
            if abs(nz) < 1e-9:
                if dist < 0:            # the ray runs outside this face's half-space
                    ok = False
                    break
                continue
            t = dist / nz
            if nz < 0:
                t_in = max(t_in, t)
            else:
                t_out = min(t_out, t)
        if ok and t_in <= t_out - 1e-9 and t_out > 0:
            if best is None or t_in < best:
                best = t_in
    return MISS if best is None else best - 50.0


def main():
    os.makedirs(OUT, exist_ok=True)
    shovels, _ = roster.load()
    index = []
    for S in shovels:
        P = planes(S)
        hits = []
        n_hit = 0
        for j in range(NY):
            for i in range(NX):
                z = cast(P, X0 + i * DXY, Y0 + j * DXY)
                n_hit += z != MISS
                hits.append(round(z, 3))
        json.dump(dict(id=S.id, x0=X0, y0=Y0, d=DXY, nx=NX, ny=NY, miss=MISS, z=hits, parts=len(S.parts), tris=S.tris(),
                       floats=sum(1 for p in S.parts if p['float']), wedges=sum(1 for p in S.parts if p['shape'] == 'W'),
                       studded=sum(len(p['studs']) for p in S.parts), neon=sum(1 for p in S.parts if p['mat'] == 'neon')),
                  open(os.path.join(OUT, S.id + '.json'), 'w', encoding='utf8'), separators=(',', ':'))
        index.append(S.id)
        print('%-18s rays that hit: %4d of %d' % (S.id, n_hit, NX * NY))
    json.dump(index, open(os.path.join(OUT, 'index.json'), 'w', encoding='utf8'))


if __name__ == '__main__':
    main()
