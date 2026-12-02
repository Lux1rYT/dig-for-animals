"""Dig for Animals: stud-animal kit (box rig on the LihFolk stud-voxel pack's studlib.py).

Units in this kit are STUDS (studlib gets metres: x U). Front = -Y, left = +X, Z up.
Every animal is an Animal(): palette tones with fixed jobs, bones with SHARED NAMES (so one clip per
way of moving fits every animal that moves that way), and boxes by ranges.

    A = Animal('Fox', move='trot', rarity='Uncommon')
    A.tones('F', 'e8792e')                     # F1 main, F2 light tops, F3 side steps, F4 dark underside
    A.loaf(-2, 2, 1.4, 1.4, 3.4, 'F')          # stepped body
    A.legs('leg.%', 1.0, -1.4, 1.6, key='F1')  # bones + column + paw + toe grooves, both sides
    ...
    globals().update(A.module())               # NAME, STUDS, PALETTE, GLOW, BONES, build, CLIPS, PREVIEW for studlib

Shared bone names: root, body, head, jaw, ear.L/R, leg.L/R (front legs, or a biped's legs), hind.L/R,
arm.L/R, tail1..n, wing.L/R (+ wingtip.L/R), fin.L/R, neck1..n, seg1..n, claw.L/R, tent1..n, antenna.L/R.
"""
import math, colorsys

U = 0.2                                         # one stud in metres (studlib STUDS = 5)
SIDES = ((1, 'L'), (-1, 'R'))
BUDGET = dict(normal=1200, showpiece=3600)      # triangles a model may have (12 per box)
# small face details are never studded (a cut stud on a 0.3-stud nose reads as dirt)
DETAIL = ('EY', 'IR', 'WH', 'SH', 'PU', 'NS', 'BL', 'MO', 'DK', 'CL', 'TG')
MOVES = ('trot', 'hop', 'waddle', 'stride', 'crawl', 'slither', 'swim', 'float', 'flap', 'scuttle')


def _rgb(h): return tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))
def _hex(r, g, b): return '%02x%02x%02x' % tuple(max(0, min(255, round(c * 255))) for c in (r, g, b))


def shift(hexcol, dh=0.0, ds=1.0, dv=1.0, add_v=0.0):
    h, s, v = colorsys.rgb_to_hsv(*_rgb(hexcol))
    return _hex(*colorsys.hsv_to_rgb((h + dh) % 1.0, max(0, min(1, s * ds)), max(0, min(1, v * dv + add_v))))


def tones(base):
    """One hue in 4 tones with FIXED JOBS: 1 main (~70%), 2 light tops, 3 side steps, 4 dark underside.
    Shadows shift hue (warm colours toward red, cool ones toward blue); near-whites get cool grey shadows."""
    h, s, v = colorsys.rgb_to_hsv(*_rgb(base))
    if s < 0.12 and v > 0.6:                                   # white / pale: cool shadows (the pack's fox)
        return (base, _hex(*colorsys.hsv_to_rgb(h, s * 0.4, min(1, v + 0.05))),      # shadows keep the hue: blue-grey read as dirt
                _hex(*colorsys.hsv_to_rgb(h, min(1, s + 0.035), v * 0.92)), _hex(*colorsys.hsv_to_rgb(h, min(1, s + 0.07), v * 0.82)))
    if v < 0.30:                                               # black / very dark: lift the tops so shapes read
        return (base, _hex(*colorsys.hsv_to_rgb(h, s * 0.85, v + 0.13)),
                _hex(*colorsys.hsv_to_rgb(h, s, v * 0.80)), _hex(*colorsys.hsv_to_rgb(h, min(1, s * 1.1), v * 0.58)))
    d = -0.014 if (h < 0.20 or h > 0.90) else 0.014
    return (base, shift(base, -d, 0.70, 1.0, 0.10 if v < 0.88 else 0.05), shift(base, d, 1.06, 0.89), shift(base, 2 * d, 1.12, 0.72))


def _cross(a, b): return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])
def _norm(a):
    L = math.sqrt(sum(c * c for c in a)) or 1.0
    return tuple(c / L for c in a)


def _frame(a, c):
    """same frame as studlib.frame: local z along a->c"""
    z = _norm(tuple(c[i] - a[i] for i in range(3)))
    up = (0, 0, 1) if abs(z[2]) < 0.95 else (0, 1, 0)
    x = _norm(_cross(up, z))
    return x, _cross(z, x), z


def _euler(rot):
    rx, ry, rz = (math.radians(a) for a in rot)
    cx, sx, cy, sy, cz, sz = math.cos(rx), math.sin(rx), math.cos(ry), math.sin(ry), math.cos(rz), math.sin(rz)
    # Rz * Ry * Rx (Blender Euler XYZ), columns = local axes
    m = ((cy * cz, sx * sy * cz - cx * sz, cx * sy * cz + sx * sz),
         (cy * sz, sx * sy * sz + cx * cz, cx * sy * sz - sx * cz),
         (-sy, sx * cy, cx * cy))
    return tuple(tuple(m[r][c] for r in range(3)) for c in range(3))      # 3 axis vectors


class Animal:
    def __init__(self, name, move='trot', tier='normal', rarity='Common', title=None, note='', scale=1.0):
        assert move in MOVES, move
        self.name, self.move, self.tier, self.rarity, self.title, self.note = name, move, tier, rarity, title or name, note
        self.scale = scale            # the whole model, larger or smaller; studs stay one stud, so a bigger model shows more of them
        self.head = None              # (scale, pivot, bones): studlib's HEAD, a bigger head on the same neck
        self._tilt = []               # stack of (pivot, rx): boxes built while it is set are turned about the X axis (an open jaw, a raised head)
        self.palette = dict(EY='1c1a22', WH='ffffff', BL='ff9eb0', NS='2b2430', MO='8a2c3c', DK='2b2430', CL='f2ecdc', TG='fffaf0', PK='ffb3c4', IR='7a4a2a')
        self.glow, self.nostud = set(), set(DETAIL)
        self.bones = [('root', (0, 0, 0), (0, 0, 1.5), None), ('body', (0, 0, 2.5), (0, 0, 4.0), 'root')]
        self.ops, self.recs = [], []
        self.target = None

    # ---------- palette ----------
    def pal(self, **kw):
        self.palette.update(kw); return self

    def tones(self, prefix, base):
        for i, c in enumerate(tones(base)): self.palette[prefix + str(i + 1)] = c
        return self

    def glows(self, **kw):
        """glow colours (Neon in Roblox): only eyes, cores, lures, small accents"""
        self.palette.update(kw); self.glow.update(kw); self.nostud.update(kw); return self

    def smooth(self, *keys):
        self.nostud.update(keys); return self

    # ---------- bones ----------
    def body(self, y, z):
        self.bones[1] = ('body', (0, y, z), (0, y, z + 1.5), 'root'); return self

    def bone(self, name, head, tail=None, parent='body'):
        if any(b[0] == name for b in self.bones): return self
        tail = tail or (head[0], head[1], head[2] + 1.0)
        assert tuple(tail) != tuple(head), name
        assert any(b[0] == parent for b in self.bones), 'parent %s of %s missing' % (parent, name)
        self.bones.append((name, tuple(head), tuple(tail), parent)); return self

    def bone_lr(self, name, head, tail=None, parent='body'):
        for sx, s in SIDES:
            t = None if tail is None else (tail[0] * sx, tail[1], tail[2])
            self.bone(name.replace('%', s), (head[0] * sx, head[1], head[2]), t, parent.replace('%', s))
        return self

    def chain(self, prefix, points, parent='body'):
        """bone chain through points [(x,y,z), ...]: prefix1 .. prefixN (N = len(points) - 1)"""
        for i in range(len(points) - 1):
            self.bone('%s%d' % (prefix, i + 1), points[i], points[i + 1], parent if i == 0 else '%s%d' % (prefix, i))
        return self

    # ---------- bind-pose helpers ----------
    def head_scale(self, k, pivot, bones=('head', 'jaw')):
        """Make the head (the boxes on these bones) k times bigger about the neck pivot. Showpieces: a bigger head reads from far."""
        self.head = (k, tuple(pivot), tuple(bones)); return self

    def tilt(self, pivot, rx):
        """Boxes made with b() / s() from here on are turned rx degrees about the X axis through pivot (+ = the front tips
        down: an open jaw; - = the front lifts: a raised head). Tilts nest: the last one set is applied first. End with untilt()."""
        self._tilt.append((tuple(pivot), rx)); return self

    def untilt(self):
        self._tilt.pop(); return self

    def tp(self, p):
        """a point carried through the current tilts (for a bone that sits inside a tilted group)"""
        x, y, z = p
        for (px, py, pz), rx in reversed(self._tilt):
            a = math.radians(rx); dy, dz = y - py, z - pz
            y, z = py + dy * math.cos(a) - dz * math.sin(a), pz + dy * math.sin(a) + dz * math.cos(a)
        return (x, y, z)

    # ---------- boxes ----------
    def _rec(self, aabb, key, bone, aligned=True, n=1):
        assert key in self.palette, 'colour key %s missing in %s' % (key, self.name)
        assert any(b[0] == bone for b in self.bones), 'bone %s missing in %s' % (bone, self.name)
        self.recs.append(dict(aabb=aabb, key=key, bone=bone, aligned=aligned, n=n))

    def b(self, y0, y1, x0, x1, z0, z1, key, bone='body'):
        """box by ranges, (y, x, z) order like studlib.span: creatures are built in front-to-back slices"""
        x0, x1 = min(x0, x1), max(x0, x1); y0, y1 = min(y0, y1), max(y0, y1); z0, z1 = min(z0, z1), max(z0, z1)
        assert x1 - x0 > 1e-6 and y1 - y0 > 1e-6 and z1 - z0 > 1e-6, 'empty box in %s' % self.name
        if self._tilt:
            c = self.tp(((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2))
            return self.rb(c, (x1 - x0, y1 - y0, z1 - z0), key, bone, rot=(sum(t[1] for t in self._tilt), 0, 0))
        self._rec((x0, x1, y0, y1, z0, z1), key, bone)
        self.ops.append(('span', (y0 * U, y1 * U, x0 * U, x1 * U, z0 * U, z1 * U, key, bone)))
        return self

    def s(self, y0, y1, x0, x1, z0, z1, key, bone='body'):
        """mirrored pair; '%' in the bone name becomes L / R"""
        for sx, s in SIDES: self.b(y0, y1, x0 * sx, x1 * sx, z0, z1, key, bone.replace('%', s))
        return self

    def rb(self, c, size, key, bone='body', rot=(0, 0, 0)):
        """rotated box: centre (x,y,z), size (x,y,z), rot = Euler XYZ degrees (x pitch, y roll, z yaw)"""
        ax = _euler(rot); h = [sum(abs(ax[i][k]) * size[i] / 2 for i in range(3)) for k in range(3)]
        self._rec((c[0] - h[0], c[0] + h[0], c[1] - h[1], c[1] + h[1], c[2] - h[2], c[2] + h[2]), key, bone, aligned=(tuple(rot) == (0, 0, 0)))
        self.ops.append(('box', (tuple(a * U for a in c), tuple(a * U for a in size), key, bone, tuple(rot))))
        return self

    def rbs(self, c, size, key, bone='body', rot=(0, 0, 0)):
        """mirrored rotated boxes (roll and yaw flip sign on the right side)"""
        for sx, s in SIDES:
            self.rb((c[0] * sx, c[1], c[2]), size, key, bone.replace('%', s), (rot[0], rot[1] * sx, rot[2] * sx))
        return self

    def limb(self, a, c, w, d, key, bone='body', extend=0.0):
        """box from point a to point c (x,y,z); w = width across (horizontal), d = the other side. Tails, necks, wings, horns."""
        x, y, z = _frame(a, c); L = math.dist(a, c) + extend; ctr = [(a[i] + c[i]) / 2 for i in range(3)]
        h = [abs(x[k]) * w / 2 + abs(y[k]) * d / 2 + abs(z[k]) * L / 2 for k in range(3)]
        self._rec((ctr[0] - h[0], ctr[0] + h[0], ctr[1] - h[1], ctr[1] + h[1], ctr[2] - h[2], ctr[2] + h[2]), key, bone, aligned=False)
        self.ops.append(('limb', (tuple(v * U for v in a), tuple(v * U for v in c), w * U, d * U, key, bone, extend * U)))
        return self

    def limbs(self, a, c, w, d, key, bone='body', extend=0.0):
        for sx, s in SIDES:
            self.limb((a[0] * sx, a[1], a[2]), (c[0] * sx, c[1], c[2]), w, d, key, bone.replace('%', s), extend)
        return self

    def spike(self, base, d, L, w, key, tip=None, bone='body'):
        """tapering spike / horn / claw: 3 boxes 1 / .66 / .36 wide, tip colour on the last"""
        d = _norm(d); c = tuple(base[i] + d[i] * L for i in range(3))
        x, y, z = _frame(base, c); ctr = [(base[i] + c[i]) / 2 for i in range(3)]
        h = [abs(x[k]) * w / 2 + abs(y[k]) * w / 2 + abs(z[k]) * L / 2 for k in range(3)]
        self._rec((ctr[0] - h[0], ctr[0] + h[0], ctr[1] - h[1], ctr[1] + h[1], ctr[2] - h[2], ctr[2] + h[2]), key, bone, aligned=False, n=3)
        if tip: assert tip in self.palette, tip
        self.ops.append(('spike', (tuple(v * U for v in base), d, L * U, w * U, key, tip or key, bone)))
        return self

    def spikes(self, base, d, L, w, key, tip=None, bone='body'):
        for sx, s in SIDES:
            self.spike((base[0] * sx, base[1], base[2]), (d[0] * sx, d[1], d[2]), L, w, key, tip, bone.replace('%', s))
        return self

    # ---------- shapes every animal shares ----------
    def loaf(self, y0, y1, hw, z0, z1, T, bone='body', belly=0.3, cap=0.3, side=0.3, front=0.3, back=0.3,
             belly_key=None, cap_key=None, side_key=None, inset=0.45, cap2=0.0):
        """Stepped rounded block (body or skull): core + belly plate + top cap + side steps + front / back steps.
        T = tone prefix. Set a step to 0 to leave that face flat (a face that carries eyes: front=0)."""
        self.b(y0, y1, -hw, hw, z0 + belly, z1 - cap, T + '1', bone)
        if belly: self.b(y0 + inset, y1 - inset, -hw + inset, hw - inset, z0, z0 + belly, belly_key or T + '4', bone)
        if cap: self.b(y0 + inset, y1 - inset, -hw + inset, hw - inset, z1 - cap, z1, cap_key or T + '2', bone)
        if cap2: self.b(y0 + 2 * inset, y1 - 2 * inset, -hw + 2 * inset, hw - 2 * inset, z1, z1 + cap2, cap_key or T + '2', bone)   # second top step: a rounder back
        if side: self.s(y0 + inset, y1 - inset, hw, hw + side, z0 + belly + .3, z1 - cap - .3, side_key or T + '3', bone)
        if front: self.b(y0 - front, y0, -hw + inset, hw - inset, z0 + belly + .3, z1 - cap - .3, T + '1', bone)
        if back: self.b(y1, y1 + back, -hw + inset, hw - inset, z0 + belly + .3, z1 - cap - .3, T + '1', bone)
        return self

    def legs(self, name, x, y, h, w=1.0, d=1.0, key='F1', paw=None, paw_h=0.4, toes=3, parent='body', grow=0.1, fwd=0.25,
             pivot=None, claw=None):
        """Leg pair: bone at the hip, column from the paw to z = h, a wider paw, dark toe grooves (or light claws).
        x, y = the leg's centre. name like 'leg.%' / 'hind.%'."""
        for sx, s in SIDES:
            bn = name.replace('%', s)
            self.bone(bn, (x * sx, y, pivot if pivot is not None else h - 0.2), (x * sx, y, 0), parent)
            x0, x1 = x - w / 2, x + w / 2
            self.b(y - d / 2, y + d / 2, x0 * sx, x1 * sx, paw_h, h, key, bn)
            self.b(y - d / 2 - fwd, y + d / 2 + grow, (x0 - grow) * sx, (x1 + grow) * sx, 0, paw_h, paw or key, bn)
            fy = y - d / 2 - fwd
            for i in range(toes - 1 if not claw else 0):
                gx = x0 - grow + (w + 2 * grow) * (i + 1) / toes
                self.b(fy - .04, fy, (gx - .045) * sx, (gx + .045) * sx, 0, paw_h * .8, 'DK', bn)
            for i in range(toes if claw else 0):
                gx = x0 - grow + (w + 2 * grow) * (i + .5) / toes
                self.b(fy - .22, fy, (gx - .1) * sx, (gx + .1) * sx, 0, paw_h * .55, claw, bn)
        return self

    def _eye(self, put, w, h, z, style, iris, shine, brow, proud):
        """put(u0, u1, d0, d1, z0, z1, key): u runs along the face from the eye's inner (nose-side) edge, d = out of the face"""
        if style == 'white':      # white eye with a dark pupil toward the nose (dark-furred animals, birds, fish)
            put(0, w, 0, proud, z, z + h, 'WH'); put(.10 * w, .62 * w, proud, proud + .04, z + .08 * h, z + .70 * h, 'EY')
            put(.34 * w, .54 * w, proud + .04, proud + .07, z + .42 * h, z + .62 * h, 'WH')
        elif style == 'dot':      # small bead eye with one shine
            put(0, w, 0, proud, z, z + h, 'EY'); put(.50 * w, .86 * w, proud, proud + .05, z + .50 * h, z + .86 * h, 'WH')
        else:                     # cute: dark block + iris + 2 white shines
            put(0, w, 0, proud, z, z + h, 'EY')
            if iris: put(.14 * w, .80 * w, proud, proud + .03, z + .07 * h, z + .46 * h, iris)
            if shine:
                put(.50 * w, .86 * w, proud, proud + .06, z + .60 * h, z + .90 * h, 'WH')
                put(.19 * w, .36 * w, proud, proud + .06, z + .16 * h, z + .34 * h, 'WH')
        if brow:                  # angry brow: two steps, low at the nose, high at the temple
            put(-.1, .55 * w, 0, proud + .05, z + h - .12, z + h + .14, brow); put(.55 * w, w + .1, 0, proud + .05, z + h + .02, z + h + .28, brow)

    def eyes(self, y, x, z, w=0.95, h=1.0, bone='head', iris='IR', shine=True, blush='BL', proud=0.08, brow=None, style='cute', bw=0.45):
        """Front-facing eyes on the face plane y. x = inner edge from the centre line, z = bottom edge.
        style: 'cute' (dark block + iris + 2 shines), 'white' (white eye, dark pupil), 'dot' (bead)."""
        for sx, _ in SIDES:
            self._eye(lambda u0, u1, d0, d1, z0, z1, k: self.b(y - d1, y - d0, (x + u0) * sx, (x + u1) * sx, z0, z1, k, bone), w, h, z, style, iris, shine, brow, proud)
            if blush: self.b(y - .05, y, (x + w + .05) * sx, (x + w + .05 + bw) * sx, z - .50, z - .12, blush, bone)
        return self

    def eyes_side(self, x, y, z, d=0.85, h=0.9, bone='head', iris='IR', shine=True, proud=0.08, brow=None, style='cute'):
        """Eyes on the left / right faces of the head (fish, reptiles, dinosaurs, birds). x = the side face plane,
        y = the eye's front edge, z = bottom edge."""
        for sx, _ in SIDES:
            self._eye(lambda u0, u1, d0, d1, z0, z1, k: self.b(y + u0, y + u1, (x + d0) * sx, (x + d1) * sx, z0, z1, k, bone), d, h, z, style, iris, shine, brow, proud)
        return self

    def eyes_glow(self, y, x, z, w=1.0, h=0.7, key='GL', bone='head', proud=0.06, brow='DK', side=None):
        """Fierce glowing eyes: dark socket + ONE flat glow colour as a stepped slit (outer corner high) + brow.
        side = x of a side face to put them on the head's sides instead (then y = front edge)."""
        for sx, _ in SIDES:
            if side is None:
                self.b(y - proud, y, (x - .08) * sx, (x + w + .08) * sx, z - .08, z + h + .08, 'EY', bone)
                self.b(y - proud - .04, y - proud, x * sx, (x + .55 * w) * sx, z, z + .62 * h, key, bone)
                self.b(y - proud - .04, y - proud, (x + .55 * w) * sx, (x + w) * sx, z + .28 * h, z + h, key, bone)
                if brow:
                    self.b(y - proud - .1, y, (x - .15) * sx, (x + .55 * w) * sx, z + .62 * h, z + h + .2, brow, bone)
                    self.b(y - proud - .1, y, (x + .55 * w) * sx, (x + w + .15) * sx, z + h, z + h + .32, brow, bone)
            else:
                X = side
                self.b(y - .08, y + w + .08, X * sx, (X + proud) * sx, z - .08, z + h + .08, 'EY', bone)
                self.b(y, y + .55 * w, (X + proud) * sx, (X + proud + .04) * sx, z, z + .62 * h, key, bone)
                self.b(y + .55 * w, y + w, (X + proud) * sx, (X + proud + .04) * sx, z + .28 * h, z + h, key, bone)
                if brow:
                    self.b(y - .15, y + .55 * w, X * sx, (X + proud + .1) * sx, z + .62 * h, z + h + .2, brow, bone)
                    self.b(y + .55 * w, y + w + .15, X * sx, (X + proud + .1) * sx, z + h, z + h + .32, brow, bone)
        return self

    def ears_tri(self, x0, x1, y0, y1, z0, h, key='F1', inner='PK', tip=None, steps=4, bone='ear.%', parent='head'):
        """Stepped triangle ears: outer edge near vertical, inner edge stepping outward, colour panel on the front.
        x0..x1 = base (inner, outer edge from the centre line), y0..y1 = thickness, z0 = base, h = height."""
        wt = [steps - j * 0.6 for j in range(steps)]; tot = sum(wt)
        for sx, s in SIDES:
            bn = bone.replace('%', s)
            self.bone(bn, ((x0 + x1) / 2 * sx, (y0 + y1) / 2, z0), ((x0 + x1) / 2 * sx, (y0 + y1) / 2, z0 + h), parent)
            z = z0
            for i in range(steps):
                t = i / steps; hi = h * wt[i] / tot
                xa = x0 + (x1 - x0) * t * 0.80; xb = x1 - (x1 - x0) * t * 0.06
                self.b(y0, y1, xa * sx, xb * sx, z, z + hi, (tip or key) if i == steps - 1 else key, bn)
                m = 0.2 * (x1 - x0)
                if inner and i < steps - 1 and xb - xa - 1.6 * m > 0.12:
                    self.b(y0 - .05, y0, (xa + m) * sx, (xb - m * .6) * sx, z + (.15 if i == 0 else 0), z + hi, inner, bn)
                z += hi
        return self

    def ears_round(self, x, y0, y1, z0, w=1.2, h=1.0, key='F1', inner='PK', bone='ear.%', parent='head'):
        """Round ears (bear, mouse, panda): a block with a narrower top step and a colour panel on the front. x = centre."""
        for sx, s in SIDES:
            bn = bone.replace('%', s)
            self.bone(bn, (x * sx, (y0 + y1) / 2, z0), (x * sx, (y0 + y1) / 2, z0 + h), parent)
            self.b(y0, y1, (x - w / 2) * sx, (x + w / 2) * sx, z0, z0 + h * .7, key, bn)
            self.b(y0, y1, (x - w / 2 + .2) * sx, (x + w / 2 - .2) * sx, z0 + h * .7, z0 + h, key, bn)
            if inner: self.b(y0 - .05, y0, (x - w / 2 + .25) * sx, (x + w / 2 - .25) * sx, z0 + .15, z0 + h * .7, inner, bn)
        return self

    def row(self, pts, fn):
        """call fn(i, (x, y, z)) for each point: rows of plates, quills, spots"""
        for i, p in enumerate(pts): fn(i, p)
        return self

    # ---------- numbers ----------
    def count(self): return sum(r['n'] for r in self.recs)
    def tris(self): return 12 * self.count()

    def _aabb(self, r):
        a = r['aabb']
        if self.head and r['bone'] in self.head[2]:
            k, p = self.head[0], self.head[1]
            a = tuple(p[i // 2] + (a[i] - p[i // 2]) * k for i in range(6))
        return tuple(v * self.scale for v in a)

    def bounds(self):
        a = [self._aabb(r) for r in self.recs]
        return tuple(f(v[i] for v in a) for i, f in ((0, min), (1, max), (2, min), (3, max), (4, min), (5, max)))

    def size(self):
        b = self.bounds(); return (round(b[1] - b[0], 2), round(b[3] - b[2], 2), round(b[5] - b[4], 2))   # width, length, height

    def qa(self):
        """Checks that need no render. Returns a list of problem strings (empty = clean)."""
        out = []; R = self.recs; n = len(R); eps = 1e-4
        if self.tris() > BUDGET[self.tier]: out.append('OVER BUDGET %d tris > %d' % (self.tris(), BUDGET[self.tier]))
        used = {r['bone'] for r in R}
        for bn in self.bones:
            if bn[0] not in used and bn[0] != 'root' and not any(p[3] == bn[0] for p in self.bones):
                out.append('bone %s has no boxes and no children' % bn[0])
        if self.bounds()[4] < -0.01: out.append('below the ground: z min %.2f' % self.bounds()[4])
        if self.bounds()[4] > 0.05 and self.move not in ('float', 'flap', 'swim'): out.append('floats above the ground: z min %.2f' % self.bounds()[4])
        # z-fight in the engine: two different-coloured boxes with faces on the SAME plane, facing the same way, overlapping
        for i in range(n):
            a = R[i]
            if not a['aligned']: continue
            for j in range(i + 1, n):
                b = R[j]
                if not b['aligned'] or a['key'] == b['key']: continue
                A_, B_ = a['aabb'], b['aabb']
                for ax in range(3):
                    o = [k for k in range(3) if k != ax]
                    ov = [min(A_[2 * k + 1], B_[2 * k + 1]) - max(A_[2 * k], B_[2 * k]) for k in o]
                    if ov[0] <= eps or ov[1] <= eps: continue
                    for side in (0, 1):
                        if abs(A_[2 * ax + side] - B_[2 * ax + side]) < eps:
                            if ax == 2 and side == 0 and abs(A_[4]) < eps: continue      # undersides resting on the ground are never seen
                            # a shared plane only shows if nothing covers it: test the middle of the overlap, just outside
                            pt = [0, 0, 0]; pt[ax] = A_[2 * ax + side] + (0.004 if side else -0.004)
                            for k in o: pt[k] = (max(A_[2 * k], B_[2 * k]) + min(A_[2 * k + 1], B_[2 * k + 1])) / 2
                            if any(c['aligned'] and all(c['aabb'][2 * k] < pt[k] < c['aabb'][2 * k + 1] for k in range(3)) for c in R): continue
                            if min(ov) < 0.035: continue          # a sliver thinner than 0.035 studs
                            out.append('z-fight %s/%s on %s%s at %.3f (%s %s)' % (a['key'], b['key'], '-+'[side], 'xyz'[ax], A_[2 * ax + side], a['bone'], b['bone']))
        # nothing floats: every box touches the rest (AABB touch within 0.03)
        def touch(p, q, t=0.03):
            return all(min(p[2 * k + 1], q[2 * k + 1]) - max(p[2 * k], q[2 * k]) >= -t for k in range(3))
        seen = {0}; stack = [0]
        while stack:
            i = stack.pop()
            for j in range(n):
                if j not in seen and touch(R[i]['aabb'], R[j]['aabb']): seen.add(j); stack.append(j)
        for j in range(n):
            if j not in seen: out.append('floating box %s on %s at %s' % (R[j]['key'], R[j]['bone'], tuple(round(v, 2) for v in R[j]['aabb'])))
        return out

    # ---------- studlib module ----------
    def build(self, K):
        s = self.scale; v = lambda t: tuple(a * s for a in t)
        for name, args in self.ops:
            if name == 'span': K.span(*(a * s for a in args[:6]), *args[6:])
            elif name == 'box': K.box(v(args[0]), v(args[1]), args[2], args[3], rot=args[4])
            elif name == 'limb': K.limb(v(args[0]), v(args[1]), args[2] * s, args[3] * s, args[4], args[5], args[6] * s)
            elif name == 'spike': K.spike(v(args[0]), args[1], args[2] * s, args[3] * s, args[4], args[5], args[6])

    def module(self):
        from clips import make_clips
        x0, x1, y0, y1, z0, z1 = self.bounds()
        ext = max(x1 - x0, y1 - y0, z1 - z0)
        clips, shots, loop = make_clips(self)
        tgt = self.target or (0, (y0 + y1) / 2, (z0 + z1) / 2)
        return dict(NAME=self.name, STUDS=1 / U, PALETTE=dict(self.palette), GLOW=set(self.glow), NOSTUD=set(self.nostud), DETAIL=set(d for d in DETAIL if d in self.palette),
                    BONES=[(n, tuple(v * U * self.scale for v in h), tuple(v * U * self.scale for v in t), p) for n, h, t, p in self.bones],
                    HEAD=(dict(scale=self.head[0], pivot=tuple(v * U * self.scale for v in self.head[1]), bones=self.head[2]) if self.head else None),
                    build=self.build, CLIPS=clips, ANIMAL=self,
                    PREVIEW=dict(target=tuple(v * U for v in tgt), ortho=(ext * 1.15 + 1.3) * U, pitch=16, shots=shots, loop=loop))
