"""Flat concept drawings of the long shovels (SVG), for Max's design OK before any modelling.

Units: 1 stud = S pixels. Local coordinates: x = 0 is the pole axis, y = 0 is the blade tip, y goes up.
The blade is drawn down, as the shovel is held. Hand at y = 3.75 (the grip wrap); nothing there is wider
than the bare pole. Drawn by code so every shape can be built later in the shovel kit.
"""
import math

S = 70.0
OUT = "#170f22"
SW = 3.2


def hx(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def th(c):
    return "#%02x%02x%02x" % tuple(max(0, min(255, int(round(v)))) for v in c)


def mix(a, b, t):
    A, B = hx(a), hx(b)
    return th([A[i] + (B[i] - A[i]) * t for i in range(3)])


def lt(h, t):
    return mix(h, "#ffffff", t)


def dk(h, t):
    return mix(h, "#000000", t)


def X(x):
    return x * S


def Y(y):
    return -y * S


def P(x, y):
    return f"{X(x):.1f},{Y(y):.1f}"


class Defs:
    def __init__(self):
        self.items = ['<filter id="glow" x="-2" y="-2" width="5" height="5"><feGaussianBlur stdDeviation="7"/></filter>',
                      '<filter id="glowS" x="-2" y="-2" width="5" height="5"><feGaussianBlur stdDeviation="3.5"/></filter>',
                      '<filter id="sil"><feFlood flood-color="#15121c"/><feComposite in2="SourceAlpha" operator="in"/></filter>']
        self.n = 0

    def gid(self, p="g"):
        self.n += 1
        return f"{p}{self.n}"


D = Defs()


def lin(stops, x1=0, y1=0, x2=1, y2=0, user=False):
    i = D.gid()
    s = ""
    for st in stops:
        o, c = st[0], st[1]
        a = f' stop-opacity="{st[2]}"' if len(st) > 2 else ""
        s += f'<stop offset="{o}" stop-color="{c}"{a}/>'
    units = ' gradientUnits="userSpaceOnUse"' if user else ""
    D.items.append(f'<linearGradient id="{i}" x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}"{units}>{s}</linearGradient>')
    return f"url(#{i})"


def cylg(c):
    return lin([(0, dk(c, .35)), (0.27, lt(c, .32)), (0.5, c), (1, dk(c, .45))])


def bladeg(c, l=.30, d=.32):
    return lin([(0, lt(c, l)), (0.55, c), (1, dk(c, d))], 0, 0, 1, 1)


def vg(c, l=.25, d=.30):
    return lin([(0, lt(c, l)), (1, dk(c, d))], 0, 0, 0, 1)


def smooth(pts, closed=True):
    """pts: (x, y) or (x, y, 'c') for a sharp corner. Catmull-Rom through the points."""
    n = len(pts)
    xy = [(p[0], p[1]) for p in pts]
    corner = [len(p) > 2 for p in pts]

    def tan(i):
        if corner[i]:
            return (0.0, 0.0)
        if not closed and (i == 0 or i == n - 1):
            return (0.0, 0.0)
        a, b = xy[(i - 1) % n], xy[(i + 1) % n]
        return ((b[0] - a[0]) / 6, (b[1] - a[1]) / 6)

    d = f"M{P(*xy[0])}"
    segs = n if closed else n - 1
    for i in range(segs):
        j = (i + 1) % n
        t1, t2 = tan(i), tan(j)
        c1 = (xy[i][0] + t1[0], xy[i][1] + t1[1])
        c2 = (xy[j][0] - t2[0], xy[j][1] - t2[1])
        d += f" C{P(*c1)} {P(*c2)} {P(*xy[j])}"
    return d + (" Z" if closed else "")


def poly(pts):
    return "M" + " L".join(P(p[0], p[1]) for p in pts) + " Z"


def mirror(half):
    """half: from the top centre down the right side to the bottom centre. Returns the closed outline."""
    left = [(-p[0], p[1]) + tuple(p[2:]) for p in reversed(half[1:-1])]
    return list(half) + left


def scale_pts(pts, k, cx, cy):
    return [((p[0] - cx) * k + cx, (p[1] - cy) * k + cy) + tuple(p[2:]) for p in pts]


class Sh:
    """One shovel drawing. Layers are kept in order; glows are tagged so the silhouette can drop them."""

    def __init__(self, num, name, rarity):
        self.num, self.name, self.rarity = num, name, rarity
        self.e = []

    def add(self, svg, fx=False):
        self.e.append((fx, svg))

    def shape(self, d, fill, sw=SW, stroke=OUT, extra=""):
        self.add(f'<path d="{d}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}" stroke-linejoin="round" {extra}/>')

    def glow(self, d, c, op=.9, small=False):
        f = "glowS" if small else "glow"
        self.add(f'<path d="{d}" fill="{c}" opacity="{op}" filter="url(#{f})"/>', fx=True)

    def line(self, pts, c, w, op=1.0, cap="round"):
        d = "M" + " L".join(P(*p) for p in pts)
        self.add(f'<path d="{d}" fill="none" stroke="{c}" stroke-width="{w}" stroke-linecap="{cap}" stroke-linejoin="round" opacity="{op}"/>')

    def curve(self, pts, c, w, op=1.0):
        self.add(f'<path d="{smooth(pts, closed=False)}" fill="none" stroke="{c}" stroke-width="{w}" stroke-linecap="round" opacity="{op}"/>')

    def tube(self, pts, w, c, smooth_it=True, hi=True):
        """A round cord or branch: dark outline stroke, colour stroke, thin light stroke."""
        d = smooth(pts, closed=False) if smooth_it else "M" + " L".join(P(*p) for p in pts)
        px = w * S
        self.add(f'<path d="{d}" fill="none" stroke="{OUT}" stroke-width="{px + 2 * SW:.1f}" stroke-linecap="round" stroke-linejoin="round"/>')
        self.add(f'<path d="{d}" fill="none" stroke="{c}" stroke-width="{px:.1f}" stroke-linecap="round" stroke-linejoin="round"/>')
        if hi:
            self.add(f'<path d="{d}" fill="none" stroke="{lt(c, .45)}" stroke-width="{px * .28:.1f}" stroke-linecap="round" stroke-linejoin="round" opacity=".8" transform="translate({-px * .18:.1f},{-px * .12:.1f})"/>')

    def rect(self, x0, y0, x1, y1, fill, sw=SW, rx=0.0):
        self.add(f'<rect x="{X(x0):.1f}" y="{Y(y1):.1f}" width="{X(x1 - x0):.1f}" height="{(y1 - y0) * S:.1f}" rx="{rx * S:.1f}" fill="{fill}" stroke="{OUT}" stroke-width="{sw}"/>')

    def shine(self, x0, y0, x1, y1, op=.30):
        self.add(f'<rect x="{X(x0):.1f}" y="{Y(y1):.1f}" width="{X(x1 - x0):.1f}" height="{(y1 - y0) * S:.1f}" rx="{(x1 - x0) * S / 2:.1f}" fill="#ffffff" opacity="{op}"/>')

    def pole(self, y0, y1, r, c):
        self.rect(-r, y0, r, y1, cylg(c), rx=0.05)
        self.shine(-r * .62, y0 + .06, -r * .36, y1 - .06)

    def band(self, y, h, r, c):
        self.rect(-r, y - h / 2, r, y + h / 2, cylg(c), sw=2.6, rx=0.035)

    def wrap(self, y0, y1, r, c1, c2, pitch=0.3, width=0.12, sw=2.0):
        """A spiral wrap seen from the front: diagonal stripes of c1 over c2, never wider than the pole."""
        cid = D.gid("c")
        D.items.append(f'<clipPath id="{cid}"><rect x="{X(-r):.1f}" y="{Y(y1):.1f}" width="{X(2 * r):.1f}" height="{(y1 - y0) * S:.1f}"/></clipPath>')
        self.rect(-r, y0, r, y1, cylg(c2), sw=0)
        g = cylg(c1)
        rise = pitch * 0.5
        y = y0 - rise - width
        parts = []
        while y < y1 + width:
            pts = [(-r, y), (r, y + rise), (r, y + rise + width), (-r, y + width)]
            parts.append(f'<path d="{poly(pts)}" fill="{g}" stroke="{OUT}" stroke-width="{sw}" stroke-linejoin="round"/>')
            y += pitch
        self.add(f'<g clip-path="url(#{cid})">{"".join(parts)}</g>')
        self.add(f'<rect x="{X(-r):.1f}" y="{Y(y1):.1f}" width="{X(2 * r):.1f}" height="{(y1 - y0) * S:.1f}" fill="none" stroke="{OUT}" stroke-width="{SW}"/>')
        self.shine(-r * .62, y0 + .04, -r * .40, y1 - .04, op=.18)

    def zigzag_wrap(self, y0, y1, r, c, step=0.32, w=0.075):
        pts, y, s = [], y0, -1
        while y <= y1 + 1e-6:
            pts.append((s * r * 0.82, y))
            s, y = -s, y + step
        self.tube(pts, w, c, smooth_it=False, hi=False)

    def leaf(self, x, y, ang, L, W, c, rib=True, fill=None, sw=SW, op=1.0):
        a = math.radians(ang)
        ux, uy = math.cos(a), math.sin(a)
        nx, ny = -uy, ux
        m1 = (x + ux * L * .45 + nx * W / 2, y + uy * L * .45 + ny * W / 2)
        m2 = (x + ux * L * .45 - nx * W / 2, y + uy * L * .45 - ny * W / 2)
        tip = (x + ux * L, y + uy * L, "c")
        d = smooth([(x, y, "c"), m1, tip, m2])
        extra = f'opacity="{op}"' if op < 1 else ""
        self.shape(d, fill or vg(c, .2, .25), sw=sw, extra=extra)
        if rib:
            self.line([(x + ux * L * .08, y + uy * L * .08), (x + ux * L * .8, y + uy * L * .8)], dk(c, .35), 2.0, op=.8)
        return d

    def star(self, x, y, R, r, n, c, rot=90, sw=SW, glow=None):
        pts = []
        for k in range(2 * n):
            a = math.radians(rot + k * 180 / n)
            rr = R if k % 2 == 0 else r
            pts.append((x + rr * math.cos(a), y + rr * math.sin(a)))
        d = poly(pts)
        if glow:
            self.glow(d, glow, small=True)
        self.shape(d, vg(c, .35, .25), sw=sw)
        return d

    def gem(self, x, y, w, h, c, glow=None, sw=SW):
        top, rgt, bot, lft = (x, y + h / 2), (x + w / 2, y), (x, y - h / 2), (x - w / 2, y)
        d = poly([top, rgt, bot, lft])
        if glow:
            self.glow(d, glow, small=True)
        self.shape(d, c, sw=sw)
        self.add(f'<path d="{poly([top, (x, y), lft])}" fill="{lt(c, .45)}"/>')
        self.add(f'<path d="{poly([rgt, (x, y), bot])}" fill="{dk(c, .3)}"/>')
        self.shape(d, "none", sw=sw)
        return d

    def body(self, fx=True):
        return "".join(s for f, s in self.e if fx or not f)


def strap(s, y_top, y_bot, w_top, w_bot, c, rivet=None):
    """The socket strap: a metal tongue from the collar onto the plate, the cue that says 'shovel'."""
    d = smooth([(-w_top / 2, y_top, "c"), (w_top / 2, y_top, "c"), (w_bot / 2, y_bot + w_bot * .5), (0, y_bot, "c"), (-w_bot / 2, y_bot + w_bot * .5)])
    s.shape(d, cylg(c), sw=2.6)
    s.add(f'<circle cx="0" cy="{Y(y_bot + w_bot * .55):.1f}" r="{w_bot * .26 * S:.1f}" fill="{rivet or lt(c, .45)}" stroke="{OUT}" stroke-width="2"/>')


def clipped(s, outline_d, inner_svg):
    cid = D.gid("c")
    D.items.append(f'<clipPath id="{cid}"><path d="{outline_d}"/></clipPath>')
    s.add(f'<g clip-path="url(#{cid})">{inner_svg}</g>')


def dish(s, half, c, k=.78, cy=1.25, op=.5):
    s.add(f'<path d="{smooth(scale_pts(mirror(half), k, 0, cy))}" fill="{lt(c, .14)}" opacity="{op}"/>')


SHADE = None


def shade_over(s, d):
    s.add(f'<path d="{d}" fill="{lin([(0, "#ffffff", .32), (0.5, "#ffffff", 0), (1, "#000000", .30)], 0, 0, 1, 1)}"/>')
