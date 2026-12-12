"""Checks the new biome props inside the world chat's story groups (gen/ConfigB0N.luau `groups`, N = --index): every
group is built with its configured offsets, yaw and scale, the new props (--kit, default b0Nv2) standing in for their
rows and every other member from the biome's baseline (biomes.baseline: round_rows.py for biome 5, biome_kits.py for
biomes 1-4), then for every pair with a new prop:
  - solid cells: no overlap, and at least min(1 stud, the baseline's own gap) of air (research rule 16);
  - soft cells (the colour keys in a prop's SETUP['foliage'], e.g. sakura crowns: CanCollide off, the trees of a grove
    stand in each other's crowns): soft against soft may overlap only INSIDE the region where the baseline's soft cells
    of the same pair overlap (27 interior sample points per soft cell of the new prop, each tested against both
    baseline crowns by lattice lookup: exact for lattice-aligned members, which every ConfigB01 grove is); where the
    baseline's crowns do not overlap, they keep min(1 stud, baseline gap) of air. Soft against solid counts as solid.
Prints GROUPS OK or GROUPS FAIL.

Distances are exact: every cell is a half-stud cube scaled by its member's scale and turned by its yaw about Z, and
the gap between two cells is the Euclidean distance between those two prisms (rotated squares in plan, intervals in
height; a separating-axis test for overlap, vertex-to-edge distances otherwise). No snapping to a lattice, so a turned
or scaled neighbour never shows more air than it has. Gaps are measured up to LIMIT studs (larger gaps print as LIMIT).

How a member is placed (gen/BiomeBuild.luau Biome.groups): Kit.frame(cfg, angle, ring + outward, floor, along) *
CFrame.Angles(0, yaw, 0), the frame's +Z pointing toward the pit. Relative to the group's first frame that is
Roblox (X, Z) = (along, -outward); in voxkit/Blender axes (x = -X, y = Z) it is (-along, -outward), and a Roblox yaw
turns the prop counterclockwise in Blender's x-y plane. The ring's curvature over a group (under 30 studs at rings
86-150) is ignored. Scale (the member's 5th field): a neighbour may be scaled (biome 1 has members at 0.7-0.9; its
cells are scaled about its pivot), but a NEW prop must stand at scale 1 wherever it is placed (studded props keep group
scale 1, research rule 15), else FAIL.

Names: every prop of the new kit must be a kit name of the baseline and stand in at least one group, and with
--expect=A,B,C every listed name must be in the new kit; else FAIL (a typo in a NAME must not pass by being skipped).
An empty kit fails unless --allow-empty.

Added 2026-12-07 for the biome 1 set (PLAN_b01_set.md, criterion 3), each FAIL-safe on a typo:
  --at-scale-1=A,B  the named new props stand at scale 1 where the config places them at another scale (the swap
                    would set that scale to 1, the world chat's edit); every gap is then measured at full size against
                    the baseline's gap at the configured scale. A name here must be in the new kit. Without the flag a
                    scaled placement of a new prop still FAILs.
  --ungrouped=A,B   the named props may stand in no group if the config places them elsewhere: quoted outside both
                    the `kit` and the `groups` tables of ConfigB0N.luau, or quoted in gen/Biome0N.luau's code (Cloud is
                    placed there); GreatBlossomTree stands for the config's `lead`. A name here must be a baseline kit
                    name; a listed prop that is placed nowhere else still FAILs. Their fit is the box check only.
  --where=Name      prints where the config places Name outside the groups (or that it does not) and exits.
  --overlap-pair=A:B  two props the config builds into each other (Bridge: the Footbridge stands in the Pond, both at
                    the same spot): their parts may overlap, but only inside the region where the baseline's same pair
                    already overlaps (27 sample points per cell of the new A that lies in the new B, each tested
                    against both baseline props by lattice lookup), and only if the baseline pair overlaps at all.
                    Both must be baseline kit names and one in the new kit. Any other solid overlap still FAILs.

  py biome_v2/check_groups.py [--index=5] [--kit=b05v2]
  py biome_v2/check_groups.py --index=1 --kit=b01v2 --expect=BlossomTreeM,Planter,StoneLantern
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, ROOT)
import re
import numpy as np
from voxkit import Grid
import biome_kits as BK
import kits
from biome_v2 import biomes

GAP = 1.0                      # studs of air a new prop keeps to a neighbour (rule 16), unless the baseline had less
LIMIT = 3.0                    # gaps are measured up to this many studs
CELL = 0.5                     # voxkit cell size (studs)
index = int(next((a.split('=', 1)[1] for a in sys.argv[1:] if a.startswith('--index=')), '5'))
newkit = next((a.split('=', 1)[1] for a in sys.argv[1:] if a.startswith('--kit=')), f'b{index:02d}v2')
expect = next((a.split('=', 1)[1].split(',') for a in sys.argv[1:] if a.startswith('--expect=')), [])
allow_empty = '--allow-empty' in sys.argv[1:]
at_scale_1 = next((a.split('=', 1)[1].split(',') for a in sys.argv[1:] if a.startswith('--at-scale-1=')), [])
ungrouped = next((a.split('=', 1)[1].split(',') for a in sys.argv[1:] if a.startswith('--ungrouped=')), [])
where = next((a.split('=', 1)[1] for a in sys.argv[1:] if a.startswith('--where=')), None)
overlap_pairs = [tuple(v.split(':')) for a in sys.argv[1:] if a.startswith('--overlap-pair=')
                 for v in a.split('=', 1)[1].split(',')]

text = open(biomes.config_path(index), encoding='utf8').read()
groups = BK.lua_value('{' + BK.table_at(text, r'\n\tgroups = \{') + '}')


def placed_elsewhere(name):
    """where the config places `name` outside its `groups` (and outside the `kit` table that defines it), else None"""
    if name == 'GreatBlossomTree':
        return f"the biome's `lead` ({biomes.config_file(index)} `lead = {{`)" if re.search(r'\n\tlead = \{', text) else None
    rest = text
    for header in (r'\n\tgroups = \{', r'\n\tkit = \{'):
        body = BK.table_at(rest, header)
        rest = rest.replace(body, '', 1)
    found = []
    for line in rest.split('\n'):
        if f'"{name}"' in line.split('--', 1)[0]:
            found.append(f'{biomes.config_file(index)} (outside kit and groups): {line.strip()[:90]}')
    code_path = os.path.join(os.path.dirname(biomes.config_path(index)), f'Biome{index:02d}.luau')
    if os.path.exists(code_path):
        for i, line in enumerate(open(code_path, encoding='utf8').read().split('\n'), 1):
            if f'"{name}"' in line.split('--', 1)[0]:
                found.append(f'Biome{index:02d}.luau line {i}: {line.strip()[:90]}')
    return '; '.join(found) if found else None


if where:
    print(f'{where}: {placed_elsewhere(where) or "not placed outside the groups"}')
    sys.exit(0)
base = biomes.baseline(index)[0]
new = kits.get(newkit)[0]
_cache = {}


def cells(props, name, tag):
    """cell centres (studs, voxkit axes) of a prop and a soft flag per cell (its colour key in SETUP['foliage'])"""
    key = (tag, name)
    if key not in _cache:
        fn, b, setup = props[name]
        g = Grid(*b)
        fn(g)
        occ = g.key > 0
        pts = np.stack([g.X[occ], g.Y[occ], g.Z[occ]], -1).astype(np.float64)
        soft_keys = set(setup.get('foliage', []) or [])
        soft_ids = [i + 1 for i, n in enumerate(g.names) if n in soft_keys]
        soft = np.isin(g.key[occ], soft_ids) if soft_ids else np.zeros(len(pts), bool)
        _cache[key] = (pts, soft)
    return _cache[key]


class Placed:
    """a member's cells in the group frame: centres, half size, yaw, soft flags"""

    def __init__(self, pts, soft, along, outward, yaw, scale):
        t = np.radians(yaw)
        c, s = np.cos(t), np.sin(t)
        p = pts * scale                                 # scaled about the pivot (bottom middle)
        x = p[:, 0] * c - p[:, 1] * s
        y = p[:, 0] * s + p[:, 1] * c
        self.c = np.stack([x - along, y - outward, p[:, 2]], -1)
        self.h = CELL / 2 * scale
        self.yaw = t
        self.soft = soft
        self.local, self.along, self.outward, self.scale = pts, along, outward, scale
        self.soft_keys = np.unique(_keys(pts[soft])) if soft.any() else np.zeros(0, np.int64)
        self.all_keys = np.unique(_keys(pts)) if len(pts) else np.zeros(0, np.int64)

    def subset(self, mask):
        o = object.__new__(Placed)
        o.c, o.h, o.yaw, o.soft = self.c[mask], self.h, self.yaw, self.soft[mask]
        return o


def _corners(c, h, t):
    """the four plan corners of rotated squares: c (n, 2) -> (n, 4, 2)"""
    u = np.array([np.cos(t), np.sin(t)]) * h
    v = np.array([-np.sin(t), np.cos(t)]) * h
    offs = np.stack([u + v, -u + v, -u - v, u - v])     # counterclockwise
    return c[:, None, :] + offs[None]


def _seg_dist(p, a, b):
    """distance from points p (n, k, 2) to segments a-b (n, m, 2) -> (n, k, m)"""
    ab = b - a
    ap = p[:, :, None, :] - a[:, None, :, :]
    t = np.clip((ap * ab[:, None]).sum(-1) / (ab * ab).sum(-1)[:, None], 0, 1)
    q = a[:, None] + t[..., None] * ab[:, None]
    return np.linalg.norm(p[:, :, None, :] - q, axis=-1)


def pair_gaps(A, B):
    """exact gaps for candidate cell pairs: returns the smallest gap (negative = overlap), capped at LIMIT"""
    if len(A.c) == 0 or len(B.c) == 0:
        return np.inf
    reach = LIMIT + (A.h + B.h) * np.sqrt(3)
    lo, hi = B.c.min(0) - reach, B.c.max(0) + reach
    a = A.c[np.all((A.c >= lo) & (A.c <= hi), 1)]
    lo, hi = A.c.min(0) - reach, A.c.max(0) + reach
    b = B.c[np.all((B.c >= lo) & (B.c <= hi), 1)]
    if len(a) == 0 or len(b) == 0:
        return LIMIT
    best = LIMIT
    ca_all = _corners(a[:, :2], A.h, A.yaw)
    cb_all = _corners(b[:, :2], B.h, B.yaw)
    axes = np.array([[np.cos(A.yaw), np.sin(A.yaw)], [-np.sin(A.yaw), np.cos(A.yaw)],
                     [np.cos(B.yaw), np.sin(B.yaw)], [-np.sin(B.yaw), np.cos(B.yaw)]])
    step = max(1, 2_000_000 // max(1, len(b)))
    for i0 in range(0, len(a), step):
        aa = a[i0:i0 + step]
        d = np.abs(aa[:, None, :] - b[None, :, :])
        near = np.argwhere(d.max(-1) <= reach)
        if len(near) == 0:
            continue
        ia, ib = near[:, 0] + i0, near[:, 1]
        dz = np.maximum(0.0, np.abs(a[ia, 2] - b[ib, 2]) - (A.h + B.h))
        z_overlap = np.abs(a[ia, 2] - b[ib, 2]) < (A.h + B.h) - 1e-9
        ca, cb = ca_all[ia], cb_all[ib]
        # separating axis test in plan (strict: touching squares do not intersect)
        sep = np.zeros(len(ia), bool)
        for ax in axes:
            pa, pb = ca @ ax, cb @ ax
            sep |= (pa.max(1) <= pb.min(1) + 1e-9) | (pb.max(1) <= pa.min(1) + 1e-9)
        dxy = np.zeros(len(ia))
        s = np.where(sep)[0]
        if len(s):
            ea, eb = np.roll(ca[s], -1, 1), np.roll(cb[s], -1, 1)
            d1 = _seg_dist(ca[s], cb[s], eb).min((1, 2))
            d2 = _seg_dist(cb[s], ca[s], ea).min((1, 2))
            dxy[s] = np.minimum(d1, d2)
        gap = np.sqrt(dxy ** 2 + dz ** 2)
        if np.any(~sep & z_overlap):
            return -1.0                                 # the prisms share volume: overlap
        best = min(best, float(gap.min()))
    return best


def _keys(local):
    """lattice keys of points in a member's own frame (its cells' edges lie on multiples of CELL)"""
    k = np.floor(local / CELL).astype(np.int64) + 4096
    return (k[:, 0] << 26) | (k[:, 1] << 13) | k[:, 2]


def _to_local(P, pts):
    """group-frame points into a member's own (unscaled, unturned) frame"""
    x, y, z = pts[:, 0] + P.along, pts[:, 1] + P.outward, pts[:, 2]
    c, s = np.cos(P.yaw), np.sin(P.yaw)
    lx, ly = x * c + y * s, -x * s + y * c
    return np.stack([lx, ly, z], -1) / P.scale


def _inside_soft(P, pts):
    """whether group-frame points lie inside the member's soft cells"""
    if not len(pts) or not P.soft.any():
        return np.zeros(len(pts), bool)
    return np.isin(_keys(_to_local(P, pts)), P.soft_keys)


SAMPLES = np.array([(a, b, c) for a in (-0.2, 0, 0.2) for b in (-0.2, 0, 0.2) for c in (-0.2, 0, 0.2)]) * CELL / 0.5


def soft_overlap_outside(Pn, Qn, Pb, Qb):
    """sample points where the NEW soft parts of two members intersect, and count those outside the BASELINE's soft
    intersection (inside both baseline crowns). 27 interior points per soft cell of Pn: exact for lattice-aligned
    members (every ConfigB01 grove: yaw 0, scale 1, whole-stud offsets), a close sample otherwise."""
    if not Pn.soft.any() or not Qn.soft.any():
        return 0, 0
    loc = Pn.local[Pn.soft]
    pts_local = (loc[:, None, :] + SAMPLES[None]).reshape(-1, 3)
    t = Pn.yaw
    c, s = np.cos(t), np.sin(t)
    p = pts_local * Pn.scale
    pts = np.stack([p[:, 0] * c - p[:, 1] * s - Pn.along, p[:, 0] * s + p[:, 1] * c - Pn.outward, p[:, 2]], -1)
    hit = _inside_soft(Qn, pts)
    if not hit.any():
        return 0, 0
    q = pts[hit]
    ok = _inside_soft(Pb, q) & _inside_soft(Qb, q)
    return int(hit.sum()), int((~ok).sum())


def _inside_any(P, pts):
    """whether group-frame points lie inside any cell of the member"""
    if not len(pts) or not len(P.all_keys):
        return np.zeros(len(pts), bool)
    return np.isin(_keys(_to_local(P, pts)), P.all_keys)


def overlap_outside(Pn, Qn, Pb, Qb):
    """--overlap-pair: sample points where the NEW members' cells intersect, and how many lie outside the BASELINE
    pair's intersection (inside both baseline members)"""
    loc = Pn.local
    pts_local = (loc[:, None, :] + SAMPLES[None]).reshape(-1, 3)
    c, s = np.cos(Pn.yaw), np.sin(Pn.yaw)
    p = pts_local * Pn.scale
    pts = np.stack([p[:, 0] * c - p[:, 1] * s - Pn.along, p[:, 0] * s + p[:, 1] * c - Pn.outward, p[:, 2]], -1)
    hit = _inside_any(Qn, pts)
    if not hit.any():
        return 0, 0
    q = pts[hit]
    ok = _inside_any(Pb, q) & _inside_any(Qb, q)
    return int(hit.sum()), int((~ok).sum())


def gaps(P, Q):
    """(solid gap, soft-soft gap) between two placed members; soft against solid counts as solid"""
    solid = min(pair_gaps(P.subset(~P.soft), Q), pair_gaps(P.subset(P.soft), Q.subset(~Q.soft)))
    soft = pair_gaps(P.subset(P.soft), Q.subset(Q.soft))
    return solid, soft


fails, lines, notes = [], [], []
in_groups = {m[0] for ms in groups.values() if isinstance(ms, list) for m in ms}
if not new:
    (notes if allow_empty else fails).append(f'kit {newkit} has no props')
for n in sorted(new):
    if n not in base:
        fails.append(f'{n} is not a kit name in the baseline ({biomes.config_file(index)})')
    elif n not in in_groups:
        if n in ungrouped:
            at = placed_elsewhere(n)
            if at:
                notes.append(f'{n} stands in no group; placed by {at} (fit: the box check only)')
            else:
                fails.append(f'{n} is listed in --ungrouped but the config places it nowhere outside the groups')
        else:
            fails.append(f'{n} stands in no {biomes.config_file(index)} group: nothing would check its fit')
for n in ungrouped:
    if n not in base:
        fails.append(f'--ungrouped name {n} is not a kit name in the baseline')
    elif n in in_groups:
        notes.append(f'--ungrouped name {n} stands in a group and is checked there')
for pair in overlap_pairs:
    for n in pair:
        if n not in base:
            fails.append(f'--overlap-pair name {n} is not a kit name in the baseline')
    if not any(n in new for n in pair):
        fails.append(f'--overlap-pair {pair[0]}:{pair[1]} has no prop in kit {newkit}')
for n in at_scale_1:
    if n not in new:
        fails.append(f'--at-scale-1 name {n} is not in kit {newkit}')
for n in expect:
    if n not in new:
        fails.append(f'expected prop {n} is not in kit {newkit}')


def tag(g):
    return 'overlap' if g < 0 else ('-' if g == np.inf else f'{g:.2f}')


for gname, members in groups.items():
    if not isinstance(members, list):
        continue
    names = [m[0] for m in members]
    if not any(n in new for n in names):
        continue
    P_base, P_new = [], []
    for m in members:
        n, along, outward, yaw = m[0], m[1], m[2], m[3]
        scale = m[4] if len(m) > 4 else 1
        new_scale = scale
        if n in new and scale != 1:
            if n in at_scale_1:
                new_scale = 1
                notes.append(f'{gname}: new {n} measured at scale 1 (the config has {scale}: the swap sets it to 1)')
            else:
                fails.append(f'{gname}: new prop {n} at scale {scale} (a new studded prop must stand at scale 1 wherever it is placed)')
        P_base.append(Placed(*cells(base, n, 'base'), along, outward, yaw, scale))
        src, t = (new, 'new') if n in new else (base, 'base')
        P_new.append(Placed(*cells(src, n, t), along, outward, yaw, new_scale))
    for i in range(len(members)):
        for j in range(i + 1, len(members)):
            ni, nj = names[i], names[j]
            if ni not in new and nj not in new:
                continue
            b_solid, b_soft = gaps(P_base[i], P_base[j])
            n_solid, n_soft = gaps(P_new[i], P_new[j])
            need = min(GAP, max(b_solid, 0.0))
            line = f'{gname}: {ni} - {nj}: solid {tag(n_solid)} (baseline {tag(b_solid)}, needs {need:.2f})'
            paired = (ni, nj) in overlap_pairs or (nj, ni) in overlap_pairs
            if paired and n_solid < 0:
                if b_solid >= 0:
                    fails.append(f'{gname}: {ni} overlaps {nj}, and the baseline pair does not overlap (--overlap-pair)')
                else:
                    n_pts, outside = overlap_outside(P_new[i], P_new[j], P_base[i], P_base[j])
                    line += (f'; paired overlap (baseline overlaps too): {n_pts} sample points, '
                             f'{outside} outside the baseline overlap')
                    if outside:
                        fails.append(f'{gname}: {ni} - {nj} overlap outside the region where the baseline pair '
                                     f'overlaps ({outside} of {n_pts} sample points)')
            elif n_solid < 0:
                fails.append(f'{gname}: {ni} overlaps {nj} (solid)')
            elif n_solid + 1e-9 < need:
                fails.append(f'{gname}: {ni} - {nj} only {n_solid:.2f} studs apart (needs {need:.2f})')
            if n_soft != np.inf or b_soft != np.inf:
                if b_soft < 0:
                    # allowed only inside the region where the baseline's crowns already overlap
                    n_pts, outside = soft_overlap_outside(P_new[i], P_new[j], P_base[i], P_base[j])
                    line += (f'; soft {tag(n_soft)} (baseline crowns overlap; new overlap {n_pts} sample points, '
                             f'{outside} outside the baseline overlap)')
                    if outside:
                        fails.append(f'{gname}: {ni} - {nj} soft parts overlap outside the region where the baseline\'s '
                                     f'crowns overlap ({outside} of {n_pts} sample points)')
                else:
                    need_s = min(GAP, max(b_soft, 0.0)) if b_soft != np.inf else GAP
                    line += f'; soft {tag(n_soft)} (baseline {tag(b_soft)}, needs {need_s:.2f})'
                    if n_soft < 0:
                        fails.append(f'{gname}: {ni} soft parts overlap {nj}\'s (the baseline\'s do not)')
                    elif n_soft + 1e-9 < need_s:
                        fails.append(f'{gname}: {ni} - {nj} soft parts only {n_soft:.2f} studs apart (needs {need_s:.2f})')
            lines.append(line)
for l in lines:
    print(l)
for n in notes:
    print('  note:', n)
for f in fails:
    print('  FAIL:', f)
print('GROUPS', 'FAIL' if fails else 'OK', f'({len(lines)} pairs with a new prop)')
sys.exit(1 if fails else 0)
