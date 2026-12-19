"""A whole plot's fence as one view (review sheets only): the pieces of one fence level put round the 64 x 48 paddock
the way the plot template places the hub fence (gen/PropSwap.fence): a post every 8 studs, a bay between two posts,
the gate at the front middle. Corners can take their own piece, and bays can alternate A/B, so a level can have a
rhythm instead of one bay repeated 26 times.

Frame: Blender axes, the gate's middle at the origin, the paddock behind it (+y), the ring path in front (-y). Every
piece is modelled facing -y (its front to the path); here each one is turned so its front faces OUT of the plot.
Counts per plot: 21 posts, 4 corners, 26 bays (13 A, 13 B when a B is given), 1 gate.
"""
import numpy as np
from voxkit import CELL

W, D, EVERY, GATE_REACH = 64, 48, 8, 9


def layout():
    """[(kind, x, y, quarter turns CCW)]: kind in post, corner, bayA, bayB, gate"""
    out = []
    # the back row (front faces +y: a half turn)
    for k in range(9):                                 # the corners all face the path (-y), like the gate: their
        out.append(('corner', -W / 2 + k * EVERY, D, 0) if k in (0, 8) else ('post', -W / 2 + k * EVERY, D, 2))  # landmark is seen across the plot
    for k in range(1, 9):
        out.append(('bayA' if k % 2 else 'bayB', -W / 2 + (k - 0.5) * EVERY, D, 2))
    for sgn in (-1, 1):
        turn = 3 if sgn < 0 else 1                     # left side faces -x (a quarter turn clockwise), right +x
        for k in range(6):
            out.append(('corner', sgn * W / 2, 0, 0) if k == 0 else ('post', sgn * W / 2, k * EVERY, turn))
        for k in range(1, 7):
            out.append(('bayA' if k % 2 else 'bayB', sgn * W / 2, (k - 0.5) * EVERY, turn))
        # the front, from the corner inward (PropSwap.fence: posts at 24 and 16, bays at 28, 20 and 12)
        for x in (24, 16):
            out.append(('post', sgn * x, 0, 0))
        for i, x in enumerate((28, 20, 12)):
            out.append(('bayA' if i % 2 == 0 else 'bayB', sgn * x, 0, 0))
    out.append(('gate', 0, 0, 0))
    return out


def counts():
    c = {}
    for kind, *_ in layout():
        c[kind] = c.get(kind, 0) + 1
    return c


def _stamp(g, fn, bounds, x, y, turn):
    """build fn in its own grid (bounds), turn it `turn` quarter turns counter-clockwise about z, and paint it into g
    with its origin at (x, y)"""
    (x0, x1), (y0, y1), (z0, z1) = bounds
    tmp = g.__class__((x0, x1), (y0, y1), (z0, z1))
    fn(tmp)
    key, stud = np.rot90(tmp.key, turn, axes=(0, 1)), np.rot90(tmp.stud, turn, axes=(0, 1))
    # the turned grid's low corner: CCW (x, y) -> (-y, x)
    lo = {0: (x0, y0), 1: (-y1, x0), 2: (-x1, -y1), 3: (y0, -x1)}[turn % 4]
    i0 = int(round((x + lo[0] - g.lo[0]) / CELL))
    j0 = int(round((y + lo[1] - g.lo[1]) / CELL))
    k0 = int(round((z0 - g.lo[2]) / CELL))
    ni, nj, nk = key.shape
    assert i0 >= 0 and j0 >= 0 and k0 >= 0 and i0 + ni <= g.n[0] and j0 + nj <= g.n[1] and k0 + nk <= g.n[2], 'piece outside the plot grid'
    sub = (slice(i0, i0 + ni), slice(j0, j0 + nj), slice(k0, k0 + nk))
    for idx in np.unique(key[key > 0]):
        m = key == idx
        gk = g.k(tmp.names[idx - 1])
        g.key[sub][m] = gk
        g.stud[sub][m] = stud[m]


PLOT_BOUNDS = ((-38, 38), (-6, 54), (0, 24))


def plot(pieces, bounds):
    """pieces: {kind: build fn} (corner defaults to post, bayB to bayA); bounds: {kind: grid bounds}. A build fn for
    a sheet prop that draws the whole fence."""
    def build(g):
        for kind, x, y, turn in layout():
            k = kind if kind in pieces else {'corner': 'post', 'bayB': 'bayA'}.get(kind, kind)
            _stamp(g, pieces[k], bounds[k], x, y, turn)
    return build
