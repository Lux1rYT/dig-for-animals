"""Shared clips for the stud animals: one Idle for everything and one Move per way of moving, written against the
kit's shared bone names, so they fit every animal that moves that way. PLACEHOLDERS that prove the rig bends in the
right places; the real per-animal animation pass comes after the models are approved.

Pose = {bone: (rx, ry, rz) world-axis degrees, 'root_loc': (x, y, z) metres}.  30 fps.
rx + : a head nods down, a leg swings back, a tail lifts.  rz : yaw (a tail wags).  ry : roll (a left wing drops)."""
import math
S, C, TAU, PI = math.sin, math.cos, math.tau, math.pi
EASE = lambda u: u * u * (3 - 2 * u)
U = 0.2


def make_clips(A):
    names = [b[0] for b in A.bones]; has = set(names)
    def fam(prefix):   # numbered chain members in order: tail1, tail2 ...
        m = [n for n in names if n.startswith(prefix) and n[len(prefix):].isdigit()]
        return sorted(m, key=lambda n: int(n[len(prefix):]))
    tails, necks, segs, tents = fam('tail'), fam('neck'), fam('seg'), fam('tent')
    multi = [n for n in names if n.startswith('leg') and n[3:4].isdigit()]          # leg1.L ... (crabs, beetles, spiders)
    side = lambda n: 1 if n.endswith('.L') else -1
    airborne = A.move in ('float', 'flap', 'swim')

    def put(p, bone, rot):
        if bone in has:
            o = p.get(bone, (0, 0, 0)); p[bone] = (o[0] + rot[0], o[1] + rot[1], o[2] + rot[2])

    def idle(f):
        ph = TAU * f / 90; p = {}
        put(p, 'body', (1.2 * S(ph), 0, 0))
        put(p, 'head', (-1.8 * S(ph + .6), 0, 6 * S(ph)))
        tw = max(0, S(TAU * f / 45) - 0.8) * 5                    # a quick ear twitch now and then
        put(p, 'ear.L', (0, -14 * tw, 0)); put(p, 'ear.R', (0, 3 * S(ph * 2), 0))
        put(p, 'gill.L', (0, -6 * S(ph * 2), 5 * S(ph))); put(p, 'gill.R', (0, 6 * S(ph * 2), -5 * S(ph)))
        for i, t in enumerate(tails): put(p, t, (0, 0, (6 + 2 * i) * S(ph - .6 * i)))
        for i, t in enumerate(necks): put(p, t, (1.5 * S(ph - .4 * i), 0, 2 * S(ph - .5 * i)))
        for i, t in enumerate(segs): put(p, t, (0, 0, 5 * S(ph - .8 * i)))
        for i, t in enumerate(tents): put(p, t, (5 * S(ph - .7 * i), 0, 4 * S(ph * 2 - i)))
        a = (10 if airborne else 3) * S(ph * (2 if airborne else 1))
        put(p, 'wing.L', (0, -a, 0)); put(p, 'wing.R', (0, a, 0))
        put(p, 'wingtip.L', (0, -a * .6, 0)); put(p, 'wingtip.R', (0, a * .6, 0))
        put(p, 'fin.L', (0, -8 * S(ph * 2), 0)); put(p, 'fin.R', (0, 8 * S(ph * 2), 0))
        put(p, 'arm.L', (3 * S(ph), 0, 0)); put(p, 'arm.R', (-3 * S(ph), 0, 0))
        put(p, 'antenna.L', (4 * S(ph * 2), 0, 0)); put(p, 'antenna.R', (4 * S(ph * 2 + 1), 0, 0))
        put(p, 'claw.L', (0, 0, 4 * S(ph * 2))); put(p, 'claw.R', (0, 0, -4 * S(ph * 2)))
        if airborne: p['root_loc'] = (0, 0, 0.35 * U * S(ph))
        return p

    def trot(f):   # diagonal pairs, body bob, head steady, tail swings late
        ph = TAU * f / 20; c = C(ph); a = 26 * S(ph); p = {}
        put(p, 'leg.L', (-a, 0, 0)); put(p, 'hind.R', (-a, 0, 0)); put(p, 'leg.R', (a, 0, 0)); put(p, 'hind.L', (a, 0, 0))
        put(p, 'body', (0, 2.5 * c, 2 * S(ph))); put(p, 'head', (-3 * abs(S(ph)), -2.5 * c, -2 * S(ph)))
        put(p, 'ear.L', (5 * abs(c), 0, 0)); put(p, 'ear.R', (5 * abs(c), 0, 0))
        for i, t in enumerate(tails): put(p, t, (4 if i == 0 else 0, 0, (9 + 2 * i) * S(ph - .8 - .6 * i)))
        for i, t in enumerate(necks): put(p, t, (2 * S(ph * 2 - .5 * i), 0, 0))
        put(p, 'wing.L', (0, -4 * abs(c), 0)); put(p, 'wing.R', (0, 4 * abs(c), 0))
        p['root_loc'] = (0, 0, 0.2 * U * abs(S(ph)))
        return p

    def hop(f):    # crouch -> leap with the hind legs -> land and settle
        u = f / 24; p = {}
        if u < .25: cr, up = EASE(u / .25), 0
        elif u < .75: v = (u - .25) / .5; cr, up = 1 - EASE(min(v * 2, 1)), S(PI * v)
        else: cr, up = S(PI * (u - .75) / .25) * .6, 0
        put(p, 'body', (6 * cr - 10 * up, 0, 0)); put(p, 'head', (-5 * cr + 8 * up, 0, 0))
        for s in 'LR':
            put(p, 'leg.' + s, (-32 * up + 8 * cr, 0, 0)); put(p, 'hind.' + s, (30 * up - 10 * cr, 0, 0))
            put(p, 'ear.' + s, (14 * up - 10 * cr, 0, 0)); put(p, 'arm.' + s, (-20 * up, 0, 0))
        for i, t in enumerate(tails): put(p, t, (-12 * up + 8 * cr, 0, 0))
        p['root_loc'] = (0, 0, (1.6 * up - 0.3 * cr) * U)
        return p

    def waddle(f):  # biped bird: roll + yaw from the root, legs alternate, wings lag
        ph = TAU * f / 20; c = C(ph); a = 26 * S(ph); p = {}
        put(p, 'leg.L', (-a, 0, 0)); put(p, 'leg.R', (a, 0, 0))
        put(p, 'body', (0, 8 * S(ph), 5 * c)); put(p, 'head', (-2 * abs(S(ph)), -6 * S(ph), -4 * c))
        put(p, 'wing.L', (0, -6 - 6 * S(ph - .8), 0)); put(p, 'wing.R', (0, 6 - 6 * S(ph - .8), 0))
        put(p, 'arm.L', (a * .6, 0, 0)); put(p, 'arm.R', (-a * .6, 0, 0))
        for i, t in enumerate(tails): put(p, t, (0, 0, (8 + 2 * i) * S(ph - .8 - .5 * i)))
        p['root_loc'] = (0, 0, 0.15 * U * abs(S(ph)))
        return p

    def stride(f):  # biped runner (raptor, rex, ostrich): big leg swings, tail counters the body, small arms
        ph = TAU * f / 20; c = C(ph); a = 30 * S(ph); p = {}
        put(p, 'leg.L', (-a, 0, 0)); put(p, 'leg.R', (a, 0, 0))
        put(p, 'body', (2 * abs(S(ph)), 2 * c, 3 * S(ph))); put(p, 'head', (-3 * abs(S(ph)), 0, -3 * S(ph)))
        put(p, 'arm.L', (a * .4, 0, 0)); put(p, 'arm.R', (-a * .4, 0, 0))
        for i, t in enumerate(tails): put(p, t, (0, 0, -(5 + 2 * i) * S(ph - .5 * i)))
        for i, t in enumerate(necks): put(p, t, (2 * S(ph * 2 - .5 * i), 0, 0))
        p['root_loc'] = (0, 0, 0.3 * U * abs(S(ph)))
        return p

    def crawl(f):   # low walker (lizard, crocodile, tortoise, mole): diagonal pairs + a sideways body wave
        ph = TAU * f / 24; a = 20 * S(ph); p = {}
        put(p, 'leg.L', (-a, 0, -a * .5)); put(p, 'hind.R', (-a, 0, a * .5)); put(p, 'leg.R', (a, 0, -a * .5)); put(p, 'hind.L', (a, 0, a * .5))
        put(p, 'body', (0, 0, 4 * S(ph + .5))); put(p, 'head', (0, 0, -5 * S(ph + .5)))
        for i, t in enumerate(tails): put(p, t, (0, 0, (8 + 3 * i) * S(ph - .7 * i)))
        p['root_loc'] = (0, 0, 0.08 * U * abs(S(ph)))
        return p

    def slither(f):  # a wave travels down the body
        ph = TAU * f / 30; p = {}
        for i, t in enumerate(segs): put(p, t, (0, 0, 18 * S(ph - .9 * i)))
        for i, t in enumerate(tails): put(p, t, (0, 0, 18 * S(ph - .9 * (i + len(segs)))))
        put(p, 'head', (0, 0, -10 * S(ph + .6))); put(p, 'body', (0, 0, 6 * S(ph)))
        return p

    def swim(f):    # tail beats side to side, fins paddle, body counters
        ph = TAU * f / 24; p = {}
        put(p, 'body', (0, 0, -5 * S(ph))); put(p, 'head', (0, 0, 3 * S(ph)))
        for i, t in enumerate(tails): put(p, t, (0, 0, (14 + 6 * i) * S(ph - .7 * (i + 1))))
        put(p, 'fin.L', (0, -14 * S(ph * 2), 6 * S(ph))); put(p, 'fin.R', (0, 14 * S(ph * 2), 6 * S(ph)))
        put(p, 'wing.L', (0, -18 * S(ph), 0)); put(p, 'wing.R', (0, 18 * S(ph), 0))                 # rays, mantas
        put(p, 'wingtip.L', (0, -14 * S(ph - .9), 0)); put(p, 'wingtip.R', (0, 14 * S(ph - .9), 0))
        p['root_loc'] = (0, 0, 0.2 * U * S(ph * 2))
        return p

    def floaty(f):  # jellyfish, spirits: slow bob, tentacles trail
        ph = TAU * f / 60; p = {}
        put(p, 'body', (3 * S(ph), 0, 0)); put(p, 'head', (-2 * S(ph), 0, 0))
        for i, t in enumerate(tents): put(p, t, (9 * S(ph * 2 - .8 * i), 0, 5 * S(ph - i)))
        for i, t in enumerate(tails): put(p, t, (6 * S(ph * 2 - .7 * i), 0, 6 * S(ph - .6 * i)))
        put(p, 'wing.L', (0, -10 * S(ph * 2), 0)); put(p, 'wing.R', (0, 10 * S(ph * 2), 0))
        put(p, 'arm.L', (0, -8 * S(ph * 2), 0)); put(p, 'arm.R', (0, 8 * S(ph * 2), 0))
        p['root_loc'] = (0, 0, 0.5 * U * S(ph * 2))
        return p

    def flap(f):    # wings beat, body bobs against them, legs hang, tail trails
        ph = TAU * f / 16; a = 38 * S(ph); p = {}
        put(p, 'wing.L', (0, -a, 0)); put(p, 'wing.R', (0, a, 0))
        put(p, 'wingtip.L', (0, -24 * S(ph - .9), 0)); put(p, 'wingtip.R', (0, 24 * S(ph - .9), 0))
        put(p, 'body', (4 + 2 * S(ph), 0, 0)); put(p, 'head', (-4 - 2 * S(ph), 0, 0))
        for s in 'LR':
            put(p, 'leg.' + s, (14 + 4 * S(ph - 1), 0, 0)); put(p, 'hind.' + s, (16 + 4 * S(ph - 1), 0, 0)); put(p, 'ear.' + s, (4 * S(ph - .5), 0, 0))
        for i, t in enumerate(tails): put(p, t, (-6 * S(ph - .8 - .5 * i), 0, 0))
        p['root_loc'] = (0, 0, -0.35 * U * S(ph))
        return p

    def scuttle(f):  # many legs in alternating sets, body rocks, claws open a little
        ph = TAU * f / 12; p = {}
        for n in multi:
            i = int(n[3]); a = 16 * S(ph + PI * (i % 2)) * side(n)
            put(p, n, (0, 6 * abs(S(ph + PI * (i % 2))) * -side(n), a))
        for n, k in (('leg.L', 0), ('hind.R', 0), ('leg.R', 1), ('hind.L', 1)):
            put(p, n, (-18 * S(ph + PI * k), 0, 0))
        put(p, 'body', (0, 3 * S(ph), 0)); put(p, 'claw.L', (0, 0, 6 * S(ph * .5))); put(p, 'claw.R', (0, 0, -6 * S(ph * .5)))
        put(p, 'antenna.L', (6 * S(ph), 0, 0)); put(p, 'antenna.R', (6 * S(ph + 1), 0, 0))
        for i, t in enumerate(tails): put(p, t, (4 * S(ph - .6 * i), 0, 0))
        p['root_loc'] = (0, 0, 0.1 * U * abs(S(ph)))
        return p

    table = dict(trot=(20, trot), hop=(24, hop), waddle=(20, waddle), stride=(20, stride), crawl=(24, crawl), slither=(30, slither),
                 swim=(24, swim), float=(60, floaty), flap=(16, flap), scuttle=(12, scuttle))
    L, fn = table[A.move]
    shot = {'hop': 12, 'float': 15, 'flap': 4, 'slither': 8}.get(A.move, L // 4)
    return {'Idle': (90, idle), 'Move': (L, fn)}, [('Move', shot)], 'Move'
