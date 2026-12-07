"""Miner kit for the stud animals of Dig for Animals: a look proposal, built in art/model_lab.

A hard hat with a lamp, a neckerchief and a pack with a bedroll that any box-rig animal can wear. Nothing here is
modelled per animal: every piece is placed from the animal's own boxes, the way roblox/StudAnimals/Addons.luau
places a crown or a snow cap (the same "head" and "back" anchors, the same rule for what counts as a limb).

This file imports the animals pipeline's kit.py and its animals/<Name>.py READ-ONLY and never writes into
art/animals_stud (it also switches Python's .pyc cache off before importing them).

    A, info = miner_kit.wear('Fox')        # the pipeline's Animal with the kit's boxes added, and the numbers
    A, info = miner_kit.wear('Fox', kit=False)
    py -B miner_kit.py Fox Mole TRex Bunny # prints the numbers, writes out/miner_kit_numbers.json, out/numbers_print.txt, counts.txt

Units: design studs of the animal's own model file, AFTER its scale and head scale (what kit.Animal._aabb gives).
Front = -Y, left = +X, up = +Z. "In game" = times the animal's true-size scale (Variants.trueSize, Normal tier).

THE KIT AS DATA: PIECES (below). Each row: the piece, the anchor it is placed from, its colour role, and its size
and offset as shares of the anchor box. ROLES gives each role its colour, whether its faces carry studs and from
which rarity it is Neon. COMPACT says what a low or small animal leaves out. THE RULES that size and place each
piece on an animal are place_hat / place_neckerchief / place_pack; they take every number from PIECES.

ROUND 3 (fix round after a blind review, 2026-12-05). Every fix is a rule driven by the animal's boxes, keys, size
and rarity, never by its name:
  F1 ears: the dome never stands on a tall head feature (an ear, a horn): it fits between them if the gap leaves it
     at least as wide as it is tall, else it moves in front of them or behind them; and it is never so tall that a
     feature's tip stands less than 0.55 game studs (0.5 + a 0.05 margin) above the hat's top (then it is lowered
     and has no ridge). The brim is lifted above the eyes only where it would reach over one, so it sits on the head
     and the hat stays low.
  F2 ornaments: a head piece in another colour family than the head (a gold crown, a crest) or with a glow key is an
     ornament: nothing of the hat covers it (the dome, the brim and the lamp all keep clear of it).
  F3 compact animals (trunk lower above the ground than it is wide, or under 3.5 studs long in the game) wear a
     smaller hat (dome 0.70 x W, brim 0.03 past the head) and only a slim collar band (0.14 x L, half way down the
     flank): the drape, the pack and all that hangs on it are left out.
  F4 eyes: the brim reaches over an eye only if every sight line from that eye to a camera up to 35 degrees above it
     passes the brim's edge first; else it stops 0.05 short of that face of the head. When eyes look out of the head's
     front face, the lamp and its lens stay behind that face and the dome steps back to make room.
  F5 the lamp lens is Neon only from Rare up (the house rule); below that it is the same pale colour, SmoothPlastic.
"""
import sys
sys.dont_write_bytecode = True                  # no __pycache__ writes in the pipeline's folder
import os, math, csv, importlib.util

HERE = os.path.dirname(os.path.abspath(__file__))
PIPE = os.path.normpath(os.path.join(HERE, '..', '..', 'animals_stud'))          # read-only
if PIPE not in sys.path: sys.path.insert(0, PIPE)
import kit as K                                  # the pipeline's kit (Animal, shift, _frame, _euler)

BUDGET_BOXES = 24                                # boxes the kit may add to one animal (12 triangles each)
EYE_KEYS = ('EY', 'IR', 'WH', 'SH', 'PU')        # Variants.luau EYE_KEYS
LIMBS = ('head', 'leg', 'hind', 'arm', 'tail', 'wing', 'fin', 'ear', 'claw', 'antenna', 'gill', 'tent', 'jaw')   # Addons.luau LIMBS
FLOOR = dict(shape=0.25, mark=0.4)               # MODELLING_GUIDE rule 19, design studs: nothing that matters under 0.25, marks 0.4
SINK = 0.05                                      # README: attach by sinking 0.05 into the parent, never two faces in one plane
RARITY_ORDER = ('Common', 'Uncommon', 'Rare', 'Epic', 'Legendary', 'Mythic', 'Secret', 'Divine', 'Celestial')   # GameConfig.RarityOrder
NEON_FROM = 'Rare'                               # README / house style: glow (Neon) only from Rare upwards
SIGHT = (16, 35)                                 # camera pitches (degrees) of the plot cameras; the eyes stay clear of the kit in this range
# A COMPACT animal: its trunk (the back anchor) stands lower above the ground than `low` x its width, or its longest
# side in the game at the Normal tier is under `small` studs. It leaves out the pieces in leave_out, and the pieces
# in `set` take these numbers instead. (Round 3: on the Mole the kit covered most of the purple body; measured on the
# Mole's view_q34: the hat alone costs about 0.11 of the body colour's share and even a small pack 0.06 to 0.07, so a
# compact animal wears a smaller hat and a slim collar band only, no pack.)
COMPACT = dict(low=1.0, small=3.5,
               leave_out=('drape', 'drape_tip', 'pack', 'pocket_side', 'pocket_rear', 'bedroll', 'bedroll_strap', 'girth'),
               set=dict(hat_dome=dict(w=0.70, d=0.70, h=0.16),
                        hat_brim=dict(side=0.03, back=0.03, t=0.06),
                        collar=dict(len=0.14, down=0.35)))

# ---------------------------------------------------------------------------------------------------------------
# COLOUR BY ROLE. options = the first colour that differs from the part it sits on by min_change or more, else the
# one that differs most (the pipeline's minChange + alts idea: a red neckerchief on an orange fox turns blue).
# shade_of = a darker tone of another role's colour (not a new hue). Kit hues: yellow, cloth (red or blue),
# pack (leather, mid or dark; slate only if both are too close); light accent = the lens; the lamp body and the
# straps are dark neutrals. (Round 1: the fox's pack was slate under a blue bedroll and the two read as one blob.)
# whole_bone = compare with every body colour on the anchor's bone that covers 2% or more of that bone's boxes, not only
# with the anchor box. (Round 2: a red neckerchief and bedroll sat among the T-Rex's own red back plates and read as plates.)
# neon_from = the rarity from which this role is Neon; below it, the same colour as SmoothPlastic (round 3: the house rule).
# ---------------------------------------------------------------------------------------------------------------
ROLES = {
    'hat':    dict(key='KH', studded=True,  options=('ffcc1f', 'f4f1ea'), against='head', min_change=0.15),
    'trim':   dict(key='KT', studded=False, shade_of='hat', shade=0.86),
    'lamp':   dict(key='KL', studded=False, options=('343a46',)),
    'lens':   dict(key='KG', studded=False, neon_from=NEON_FROM, options=('fff2a6',)),   # the ONE piece that may glow
    'cloth':  dict(key='KC', studded=False, options=('e0392f', '2f7fe0'), against='back', whole_bone=True, min_change=0.25),
    'fold':   dict(key='KD', studded=False, shade_of='cloth', shade=0.80),
    'pack':   dict(key='KP', studded=True,  options=('a8733f', '6b4426', '4f6a8c'), against='back', min_change=0.25),
    'pocket': dict(key='KQ', studded=False, shade_of='pack', shade=0.78),
    'strap':  dict(key='KS', studded=False, options=('3a2a20',)),
}

# ---------------------------------------------------------------------------------------------------------------
# THE PIECES. W, D = width (x) and depth (y) of the anchor box; L = length (y) of the back box; H = the pack's
# visible height. detail=True marks the pieces a small animal can lose (see wear(min_game=...)). Anchors: head = the biggest box on the head bone; back = the biggest, highest trunk box (both as
# Addons.anchor); neck = the first neck bone's slanted box if the animal has one, else the front end of the back box.
# ---------------------------------------------------------------------------------------------------------------
PIECES = [
    # ---- hard hat (5 boxes) ----
    dict(piece='hat_dome', anchor='head', role='hat', count=1,
         size=dict(w=0.90, d=0.90, h=0.22),          # x W, x D; h x W is its height above the brim, and never more than its own width
         offset=dict(grow=1.3, clear=0.05, min_depth=0.25, show=0.55),  # show: game studs of every tall feature above the hat top (0.5 + 0.05 margin)
         rule="sunk 0.05 into the head box's top. The animal's own pieces on the head top are sorted (head_features): "
              "ORNAMENT = holds a glow key, or sits on the head's own bone in another colour family than the head box (a "
              "gold crown, a jewel, a crest); PIERCE = rises more than grow x h above the brim (an ear, a horn); SWALLOW = "
              "the rest (a brow bump in the head's own colour). The dome is centred, w x W by d x D, unless an ornament or "
              "a piercing feature stands in that footprint. Then it stands between them (clear of them by `clear`, of an "
              "ornament by twice that, so the cut brim keeps a lip) if that leaves it at least as wide as it is tall; else "
              "in front of them or behind them, whichever is deeper, if that is at least min_depth x D; else no hat. It "
              "grows over the SWALLOW pieces inside its footprint. It is never so tall that a PIERCE feature's tip stands "
              "less than `show` game studs (at the Normal tier) above the hat's top: then it is lowered to that (at least "
              "0.25) and the ridge is left out."),
    dict(piece='hat_brim', anchor='head', role='trim', count=1,
         size=dict(side=0.07, front=0.12, back=0.04, t=0.08),    # overhang past the head box and thickness, x W
         offset=dict(eye_gap=0.04, max_lift=0.4),
         rule="its underside is the head box's top (sunk 0.05); only if it would reach over an eye part (after the cuts "
              "below) it is lifted to eye_gap x W above the highest eye part, and left out if that would lift it more than "
              "max_lift x the dome height (eyes on top of the head). It "
              "is cut back `clear` short of every ornament, on the side that keeps the most of it. Over an eye that pokes "
              "out of a face of the head box it overhangs that face only if the gap above the eye is at least "
              "tan(SIGHT[1]) x the longest run a sight line has under the brim (so every line from the eye to a camera up "
              "to 35 degrees above it passes the brim's edge first), and then no further than the eye + gap / tan(35); "
              "otherwise it stops 0.05 short of that face."),
    dict(piece='hat_ridge', anchor='head', role='trim', count=1,
         size=dict(w=0.20, w_dome=0.40, h=0.07, inset=0.04),      # w x W but at most w_dome x the dome's width (at least a mark); h, inset x W
         rule="a strip front to back on the dome's top; left out when the dome is lowered for a tall feature."),
    dict(piece='lamp', anchor='head', role='lamp', count=1,
         size=dict(w=0.40, w_dome=0.90, h=0.95, d=0.16, room=0.35),   # w x W but at most w_dome x the dome's width; d x W; h x the dome's own height (before it grows)
         rule="on the brim, against the front of the dome, centred. If an eye pokes out of the head box's front face, the "
              "lamp and its lens stay behind that face (the lens's front 2 x 0.05 behind it) and the dome steps back to make "
              "room; the lamp with its lens then takes at most `room` of the depth from there to the dome's back. It stops "
              "`clear` short of an ornament or a tall feature in front of the dome. When shortened, the lens stands out only "
              "proud_min; left out if the lamp would be under 0.25 deep."),
    dict(piece='lamp_lens', anchor='head', role='lens', count=1,
         size=dict(w=0.80, h=0.72, proud=0.04, proud_min=0.06),   # w, h x the lamp; proud x W (at least proud_min)
         rule="on the lamp's front face. Neon from Rare up; below Rare the same pale colour as SmoothPlastic."),
    # ---- neckerchief (3 boxes) ----
    dict(piece='collar', anchor='neck', role='cloth', count=1,
         size=dict(len=0.22, t=0.06, down=0.70, neck_from=0.25, neck_to=0.65),
         rule="ONE box a little bigger than the body it wraps (a sleeve): t x W proud of the outermost box on each side. "
              "No neck box: the first len x L of the back box, from its top down over `down` of the flank (COMPACT: len 0.14, down 0.35). "
              "Slanted neck box: between neck_from and neck_to of its length, turned with it."),
    dict(piece='drape', anchor='neck', role='cloth', count=1,
         size=dict(len=0.16, w=0.66),                # x L (or the neck's length), x W
         rule="the triangle's wide step: on the back behind the collar; on a neck collar it hangs down the throat."),
    dict(piece='drape_tip', anchor='neck', role='fold', count=1, detail=True,
         size=dict(len=0.10, w=0.34),
         rule="the triangle's point, a darker fold."),
    # ---- pack (8 boxes) ----
    dict(piece='pack', anchor='back', role='pack', count=1,
         size=dict(w=0.72, l=0.46, l_max=1.10, h=0.40, over=0.6),  # w x W; l x L but at most l_max x its width; h x W above the back box, and at least over x h above its support
         offset=dict(start=0.50, end=0.97, grow=1.5, support=0.5),
         rule="centred between start and end of the back box, sunk 0.05 into its top; stands on the highest trunk box "
              "under it that is at least `support` of its width; swallows the animal's own back pieces under it that "
              "rise no more than grow x h above the back box (a row of plates), taller ones pierce it."),
    dict(piece='pocket_side', anchor='back', role='pocket', count=2, detail=True,
         size=dict(t=0.11, l=0.55, z0=0.10, z1=0.60),            # t x W; l x the pack's length; z0..z1 x H
         rule="one on each side of the pack."),
    dict(piece='pocket_rear', anchor='back', role='pocket', count=1, detail=True,
         size=dict(t=0.10, w=0.60, z0=0.25, z1=0.75),
         rule="on the pack's rear face."),
    dict(piece='bedroll', anchor='back', role='cloth', count=1,
         size=dict(len=1.30, d=0.24),                # len x the pack's width; d x W (square section)
         rule="across the top of the pack, sunk 0.05, the cloth's colour."),
    dict(piece='bedroll_strap', anchor='back', role='strap', count=2, detail=True,
         size=dict(w=0.12, at=0.30, proud=0.06),     # w x W (at least a mark); at x the pack's width from the middle
         rule="two dark bands round the bedroll."),
    dict(piece='girth', anchor='back', role='strap', count=1,
         size=dict(w=0.13, t=0.03, down=0.70),       # w x L (at least a mark); t x W proud; down the flank
         rule="ONE box round the trunk under the middle of the pack: the strap that holds it."),
]
N = {p['piece']: dict(p['size'], **p.get('offset', {})) for p in PIECES}
DETAIL = {p['piece'] for p in PIECES if p.get('detail')}   # with wear(min_game=0.5): left out where their longest side in the game is under that


def params(compact):
    """N, with COMPACT's numbers in for a compact animal."""
    P = {k: dict(v) for k, v in N.items()}
    if compact:
        for piece, over in COMPACT['set'].items(): P[piece].update(over)
    return P


def rarity_rank(r):
    return RARITY_ORDER.index(r) if r in RARITY_ORDER else 0


def is_neon(R, rarity):
    return bool(R.get('neon_from')) and rarity_rank(rarity) >= rarity_rank(R['neon_from'])


# ---------------------------------------------------------------------------------------------------------------
# reading an animal
# ---------------------------------------------------------------------------------------------------------------
def load(name):
    """A fresh pipeline Animal from art/animals_stud/animals/<name>.py (read-only)."""
    path = os.path.join(PIPE, 'animals', name + '.py')
    spec = importlib.util.spec_from_file_location('animal_%s_%d' % (name, load.n), path); load.n += 1
    m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
    return m.ANIMAL
load.n = 0


def _matches(bone, key):
    if bone == key: return True
    if not bone.startswith(key): return False
    c = bone[len(key):len(key) + 1]
    return c == '.' or c.isdigit()


def _under(parents, bone, key):
    b, guard = bone, 0
    while b and guard < 32:
        if _matches(b, key): return True
        b, guard = parents.get(b), guard + 1
    return False


def _family(key):
    """the tone family of a palette key: F1 -> F, SK2 -> SK (kit.Animal.tones names a family's tones <letter><1..4>)"""
    return key.rstrip('0123456789')


def _dot(a, b): return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]
def _add(a, b, k=1.0): return (a[0] + b[0] * k, a[1] + b[1] * k, a[2] + b[2] * k)
def _ov(a0, a1, b0, b1): return min(a1, b1) - max(a0, b0)
I3 = ((1, 0, 0), (0, 1, 0), (0, 0, 1))


def boxes(A):
    """Every box of the animal as an oriented box in final design studs: centre, axes, half sizes, key, bone, role, aabb."""
    out = []; U = K.U
    parents = {b[0]: b[3] for b in A.bones}
    for i, (r, (name, a)) in enumerate(zip(A.recs, A.ops)):
        if name == 'span':
            y0, y1, x0, x1, z0, z1 = (v / U for v in a[:6])
            c = ((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2); half = (abs(x1 - x0) / 2, abs(y1 - y0) / 2, abs(z1 - z0) / 2); axes = I3
        elif name == 'box':
            c = tuple(v / U for v in a[0]); half = tuple(v / U / 2 for v in a[1]); axes = K._euler(a[4])
        elif name == 'limb':
            p, q = tuple(v / U for v in a[0]), tuple(v / U for v in a[1])
            axes = K._frame(p, q); c = tuple((p[k] + q[k]) / 2 for k in range(3))
            half = (a[2] / U / 2, a[3] / U / 2, (math.dist(p, q) + a[6] / U) / 2)
        else:   # spike: three tapering boxes, taken as one
            p = tuple(v / U for v in a[0]); d = K._norm(a[1]); L = a[2] / U; q = _add(p, d, L)
            axes = K._frame(p, q); c = tuple((p[k] + q[k]) / 2 for k in range(3)); half = (a[3] / U / 2, a[3] / U / 2, L / 2)
        if A.head and r['bone'] in A.head[2]:
            k, pv = A.head[0], A.head[1]
            c = tuple(pv[j] + (c[j] - pv[j]) * k for j in range(3)); half = tuple(h * k for h in half)
        c = tuple(v * A.scale for v in c); half = tuple(h * A.scale for h in half)
        key = r['key']
        role = 'glow' if key in A.glow else 'detail' if key in K.DETAIL else 'body'
        out.append(dict(i=i, c=c, axes=axes, half=half, key=key, bone=r['bone'], role=role, aabb=A._aabb(r), op=name,
                        limb=any(_under(parents, r['bone'], k) for k in LIMBS), head=_under(parents, r['bone'], 'head')))
    return out


def _corners(b):
    return [tuple(b['c'][k] + sum(s[j] * b['half'][j] * b['axes'][j][k] for j in range(3)) for k in range(3))
            for s in ((sx, sy, sz) for sx in (-1, 1) for sy in (-1, 1) for sz in (-1, 1))]


def anchor(B, name):
    """Addons.anchor: head = the biggest body box on the head bone; back = the biggest, highest trunk box."""
    lo = min(b['aabb'][4] for b in B); hi = max(b['aabb'][5] for b in B); H = max(hi - lo, 1e-3)
    y_lo = min(b['aabb'][2] for b in B); y_hi = max(b['aabb'][3] for b in B)
    has_head = any(b['role'] == 'body' and b['bone'] == 'head' for b in B)
    has_trunk = any(b['role'] == 'body' and not b['limb'] for b in B)
    best, score = None, -1e18
    for b in B:
        if b['role'] != 'body': continue
        x0, x1, y0, y1, z0, z1 = b['aabb']; hx, hy, hz = (x1 - x0) / 2, (y1 - y0) / 2, (z1 - z0) / 2
        top_up = (z1 - lo) / H; s = -1e18
        if name == 'head':
            along = ((y0 + y1) / 2 - y_lo) / max(y_hi - y_lo, 1e-3)
            if b['bone'] == 'head' or (not has_head and along <= 0.34 and top_up >= 0.45): s = hx * hy * hz
        elif name == 'back':
            if not b['limb'] or not has_trunk:
                s = hx * hy * (0.4 + top_up)
                if top_up < 0.15: s *= 0.05
        if s > score: best, score = b, s
    return best


def game_scale(name, A):
    """Variants.trueSize at the Normal tier: design studs -> studs in the game (real_sizes.csv, 1 stud = 0.28 m, minStuds 3, blend 3)."""
    row = next(r for r in csv.DictReader(open(os.path.join(PIPE, 'real_sizes.csv'), encoding='utf-8-sig')) if r['name'] == name)
    w, l, h = A.size()
    dim = h if row['measure'] == 'height' else w if row['measure'] in ('wingspan', 'width') else l
    true = float(row['metres']) / 0.28
    longest = max(w, l, h) * true / dim
    studs = true * (longest ** 3 + 3 ** 3) ** (1 / 3) / longest
    return studs / dim, dict(metres=float(row['metres']), measure=row['measure'], shown_studs=round(studs, 2))


def build_of(A, ctx, scale):
    """COMPACT from the animal's own measurements: its trunk's height above the ground against the trunk's width, and
    its longest side in the game at the Normal tier."""
    a = ctx['back']['aabb']; ground = A.bounds()[4]
    W = a[1] - a[0]; up = a[5] - ground; longest = max(A.size()) * scale
    low, small = up < COMPACT['low'] * W, longest < COMPACT['small']
    return dict(compact=low or small, low=low, small=small, trunk_top=round(up, 2), trunk_width=round(W, 2), longest_game=round(longest, 2))


# ---------------------------------------------------------------------------------------------------------------
# colour by role
# ---------------------------------------------------------------------------------------------------------------
def _dist(h1, h2):
    a, b = K._rgb(h1), K._rgb(h2)
    return math.sqrt(sum((a[i] - b[i]) ** 2 for i in range(3)) / 3)


def colours(A, ctx, B):
    out, why = {}, {}
    for role, R in ROLES.items():
        if 'shade_of' in R: continue
        opts = R['options']
        if 'against' in R:
            e = ctx[R['against']]; hosts = [A.palette[e['key']]]
            if R.get('whole_bone'):
                area = {}
                for b in B:
                    if b['role'] == 'body' and b['bone'] == e['bone']:
                        h = b['half']; area[b['key']] = area.get(b['key'], 0.0) + 8 * (h[0] * h[1] + h[1] * h[2] + h[0] * h[2])
                hosts = sorted({A.palette[k] for k, v in area.items() if v >= 0.02 * sum(area.values())} | set(hosts))
            d = [min(_dist(o, h) for h in hosts) for o in opts]
            near = [min(hosts, key=lambda h: _dist(o, h)) for o in opts]
            pick = next((i for i, v in enumerate(d) if v >= R['min_change']), max(range(len(d)), key=lambda i: d[i]))
            out[role] = opts[pick]; why[role] = '%s = option %d of %d, %.2f from the nearest of %d colour(s) on the %s (%s)%s' % (
                opts[pick], pick + 1, len(opts), d[pick], len(hosts), R['against'], near[pick],
                '' if pick == 0 else '; option 1 was %.2f from %s' % (d[0], near[0]))
        else:
            out[role] = opts[0]
    for role, R in ROLES.items():
        if 'shade_of' in R: out[role] = K.shift(out[R['shade_of']], 0.0, 1.06, R['shade'])
    return out, why


# ---------------------------------------------------------------------------------------------------------------
# THE RULES. Each returns a list of pieces: dict(piece, role, bone, c=(x, y, z), size=(x, y, z), rot=(rx, 0, 0)).
# ---------------------------------------------------------------------------------------------------------------
def _box(piece, role, bone, x0, x1, y0, y1, z0, z1):
    return dict(piece=piece, role=role, bone=bone, c=((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2),
                size=(abs(x1 - x0), abs(y1 - y0), abs(z1 - z0)), rot=(0, 0, 0))


def head_features(B, e, glow, base, dh0):
    """The animal's own pieces on top of the head box e (bottom in its upper half, top above its top, inside its
    footprint), grouped: everything on one sub-bone of the head (an ear, a horn) is one feature, each piece on the
    head's own bone is one. kind: 'ornament' (holds a glow key, or another colour family than the head box on the
    head's own bone), 'pierce' (rises more than grow x dh0 above `base`), 'swallow' (the rest)."""
    x0, x1, y0, y1, z0, z1 = e['aabb']; own = _family(e['key']); G = {}
    for b in B:
        if b is e or not b['head'] or b['role'] == 'detail' or b['key'] in EYE_KEYS: continue
        a = b['aabb']
        if a[5] <= z1 + 0.02 or a[4] < z0 + 0.5 * (z1 - z0): continue
        if _ov(a[0], a[1], x0, x1) <= 0.02 or _ov(a[2], a[3], y0, y1) <= 0.02: continue
        k = (b['bone'], b['i']) if b['bone'] == e['bone'] else (b['bone'], -1)
        g = G.setdefault(k, dict(bone=b['bone'], keys=set(), rect=[1e9, -1e9, 1e9, -1e9], top=-1e9, bottom=1e9, members=[]))
        g['keys'].add(b['key']); g['members'].append(b)
        r = g['rect']; g['rect'] = [min(r[0], a[0]), max(r[1], a[1]), min(r[2], a[2]), max(r[3], a[3])]
        g['top'] = max(g['top'], a[5]); g['bottom'] = min(g['bottom'], a[4])
    out = []
    for g in G.values():
        g['rise'] = g['top'] - base
        orn = any(k in glow for k in g['keys']) or (g['bone'] == e['bone'] and any(_family(k) != own for k in g['keys']))
        g['kind'] = 'ornament' if orn else 'pierce' if g['rise'] > N['hat_dome']['grow'] * dh0 else 'swallow'
        out.append(g)
    return out


def place_hat(B, ctx, P, glow):
    e = ctx['head']; x0, x1, y0, y1, z0, z1 = e['aabb']
    W, D = x1 - x0, y1 - y0; cx = (x0 + x1) / 2; cy = (y0 + y1) / 2; top = z1; bone = e['bone']
    n, nb = P['hat_dome'], P['hat_brim']; dh0 = n['h'] * W; clear = n['clear']; eps = 1e-6
    tp = math.tan(math.radians(SIGHT[1]))
    eyes = [b['aabb'] for b in B if b['key'] in EYE_KEYS and b['head']]

    def eye_cut(bz0, bx0, bx1, by0, by1):
        # F4: over an eye that pokes out of a face of the head box the brim overhangs that face only if every sight
        # line from the eye to a camera up to SIGHT[1] degrees above it passes the brim's edge first
        for a in eyes:
            g = bz0 - a[5]
            if a[2] < y0 + SINK and _ov(a[0], a[1], bx0, bx1) > 0 and by0 < y0:          # pokes out of the front face
                run = max(bx1 - a[0], a[1] - bx0)
                by0 = max(by0, y0 - ((y0 - a[2]) + g / tp if g >= run * tp else -SINK))
            for sgn in (1, -1):                                                            # pokes out of a side face
                out_x = a[1] - x1 if sgn > 0 else x0 - a[0]
                edge_out = bx1 - x1 if sgn > 0 else x0 - bx0
                if out_x > -SINK and _ov(a[2], a[3], by0, by1) > 0 and edge_out > 0:
                    run = max(by1 - a[2], a[3] - by0)
                    reach = out_x + g / tp if g >= run * tp else -SINK
                    if sgn > 0: bx1 = min(bx1, x1 + reach)
                    else: bx0 = max(bx0, x0 - reach)
        return bx0, bx1, by0, by1

    def over_eye(r):
        return any(_ov(a[0], a[1], r[0], r[1]) > 1e-6 and _ov(a[2], a[3], r[2], r[3]) > 1e-6 for a in eyes)
    rect0 = (x0 - nb['side'] * W, x1 + nb['side'] * W, y0 - nb['front'] * W, y1 + nb['back'] * W)
    # 1. the brim's height: on the head box's top, lifted eye_gap x W above the eyes only where it reaches over one
    bz0 = top - SINK; bt = max(FLOOR['shape'], nb['t'] * W)
    if eyes:
        lifted = max(bz0, max(a[5] for a in eyes) + nb['eye_gap'] * W)
        if over_eye(eye_cut(lifted, *rect0)): bz0 = lifted
    brim = bz0 <= top + nb['max_lift'] * dh0
    if not brim: bz0, bt = top - SINK, 0.0
    base = bz0 + bt                                  # the dome's visible height is measured from here
    # 2. where the dome may stand: clear of ornaments and of tall features (F1, F2)
    feats = head_features(B, e, glow, base, dh0)
    hx = n['w'] * W / 2; fy0, fy1 = cy - n['d'] * D / 2, cy + n['d'] * D / 2

    def gap(g):      # an ornament also cuts the brim (`clear` from it), so the dome keeps a lip of `clear` more
        return clear * (2 if g['kind'] == 'ornament' else 1)
    block = [g for g in feats if g['kind'] != 'swallow' and _ov(g['rect'][0], g['rect'][1], cx - hx, cx + hx) > -gap(g)
             and _ov(g['rect'][2], g['rect'][3], fy0, fy1) > -gap(g)]
    mode, dx0, dx1, dy0, dy1 = 'centred', cx - hx, cx + hx, fy0, fy1
    if block:
        hb = hx
        for g in block:
            r = g['rect']
            if r[0] >= cx: hb = min(hb, r[0] - gap(g) - cx)
            elif r[1] <= cx: hb = min(hb, cx - r[1] - gap(g))
            else: hb = 0.0                                           # a feature on the middle line
        front_end = min(g['rect'][2] - gap(g) for g in block); back_start = max(g['rect'][3] + gap(g) for g in block)
        df, db = front_end - fy0, fy1 - back_start
        if 2 * hb >= n['h'] * W:                                     # leaves it at least as wide as it is tall
            mode, dx0, dx1 = 'between', cx - hb, cx + hb
        elif max(df, db) >= n['min_depth'] * D:
            if df >= db: mode, dy1 = 'in front', front_end
            else: mode, dy0 = 'behind', back_start
        else:
            return [], dict(mode='no hat: no free room on the head top', features=[(g['bone'], g['kind'], sorted(g['keys'])) for g in feats])
    dhb = min(dh0, dx1 - dx0)                                       # never taller than it is wide
    swallowed = sorted((g['bone'], round(g['rise'], 2)) for g in feats if g['kind'] == 'swallow' and g['rise'] > 0.02
                       and _ov(g['rect'][0], g['rect'][1], dx0, dx1) > 0.02 and _ov(g['rect'][2], g['rect'][3], dy0, dy1) > 0.02)
    dh = max([dhb] + [s[1] + SINK for s in swallowed])
    # F1: every tall feature's tip stays at least `show` game studs above the hat's top (the ridge is then left out)
    tips = [g['top'] for g in feats if g['kind'] == 'pierce']
    cap = (min(tips) - n['show'] / ctx['scale'] - base) if tips else None
    capped = cap is not None and dh > cap
    if capped: dh = max(FLOOR['shape'], cap); dhb = min(dhb, dh)
    dome_top = base + dh
    # 3. the brim: overhangs, cut clear of ornaments, kept off the eyes' sight lines (F2, F4)
    bx0, bx1, by0, by1 = rect0
    for g in feats:
        r = g['rect']
        if g['kind'] != 'ornament' or g['bottom'] >= bz0 + bt: continue
        if _ov(r[0], r[1], bx0, bx1) <= -clear or _ov(r[2], r[3], by0, by1) <= -clear: continue
        cuts = []
        if r[0] - clear >= dx1 - eps: cuts.append(((r[0] - clear - bx0) * (by1 - by0), 1, r[0] - clear))
        if r[1] + clear <= dx0 + eps: cuts.append(((bx1 - r[1] - clear) * (by1 - by0), 0, r[1] + clear))
        if r[2] - clear >= dy1 - eps: cuts.append(((bx1 - bx0) * (r[2] - clear - by0), 3, r[2] - clear))
        if r[3] + clear <= dy0 + eps: cuts.append(((bx1 - bx0) * (by1 - r[3] - clear), 2, r[3] + clear))
        if cuts:
            _, k, v = max(cuts)
            if k == 0: bx0 = max(bx0, v)
            elif k == 1: bx1 = min(bx1, v)
            elif k == 2: by0 = max(by0, v)
            else: by1 = min(by1, v)
    bx0, bx1, by0, by1 = eye_cut(bz0, bx0, bx1, by0, by1)
    # 4. the lamp: on the brim against the dome's front, clear of the eyes' sight lines and of the features (F2, F4)
    dcx = (dx0 + dx1) / 2
    nl, ne = P['lamp'], P['lamp_lens']
    lw, lh, ld = min(nl['w'] * W, nl['w_dome'] * (dx1 - dx0)), nl['h'] * dhb, nl['d'] * W
    ep = max(ne['proud_min'], ne['proud'] * W); lz0 = base - SINK
    if any(a[2] < y0 - 1e-3 for a in eyes):          # eyes look out of the front face: the lamp stays behind it (F4)
        front_limit = y0 + 2 * SINK                  # the lens's front; nothing of the hat is then in front of an eye
        tot = min(ld + ep, nl['room'] * (dy1 - front_limit))
        if tot < ld + ep - eps: ep = ne['proud_min']; ld = tot - ep
        dy0 = max(dy0, front_limit + ld + ep)        # the dome steps back to make room
    room = min([1e9] + [dy0 - g['rect'][3] - clear for g in feats if g['kind'] != 'swallow' and g['rect'][3] <= dy0 + eps
                        and _ov(g['rect'][0], g['rect'][1], dcx - lw / 2, dcx + lw / 2) > 0 and g['top'] > lz0 and g['bottom'] < lz0 + lh])
    if ld + ep > room: ep = ne['proud_min']; ld = room - ep
    lamp = ld >= FLOOR['shape']
    out = [_box('hat_dome', 'hat', bone, dx0, dx1, dy0, dy1, top - SINK, dome_top)]
    if brim:
        out.append(_box('hat_brim', 'trim', bone, bx0, bx1, by0, by1, bz0, bz0 + bt))
    nr = P['hat_ridge']; rw = max(FLOOR['mark'], min(nr['w'] * W, nr['w_dome'] * (dx1 - dx0))); rh = max(FLOOR['shape'], nr['h'] * W); ins = nr['inset'] * W
    if not capped:
        out.append(_box('hat_ridge', 'trim', bone, dcx - rw / 2, dcx + rw / 2, dy0 + ins, dy1 - ins, dome_top - SINK, dome_top + rh))
    if lamp:
        out.append(_box('lamp', 'lamp', bone, dcx - lw / 2, dcx + lw / 2, dy0 - ld, dy0 + SINK, lz0, lz0 + lh))
        ew, eh = ne['w'] * lw, ne['h'] * lh; ez = lz0 + lh / 2
        out.append(_box('lamp_lens', 'lens', bone, dcx - ew / 2, dcx + ew / 2, dy0 - ld - ep, dy0 - ld + SINK, ez - eh / 2, ez + eh / 2))
    notes = dict(head_box=(round(W, 2), round(D, 2)), dome_at=mode, dome=(round(dx1 - dx0, 2), round(dy1 - dy0, 2)), brim=brim,
                 brim_overhang=dict(side=round(bx1 - x1, 2), front=round(y0 - by0, 2), back=round(by1 - y1, 2)),
                 brim_above_eye=round(bz0 - max(a[5] for a in eyes), 2) if eyes else None, dome_height=round(dh, 2), dome_grew=dh > dhb + 1e-6,
                 dome_capped=('to %.2f so every tall feature tip stands %.2f game studs above it; ridge left out' % (dh, n['show'])) if capped else False,
                 swallowed=swallowed, features=sorted((g['bone'], g['kind'], round(g['rise'], 2)) for g in feats if g['kind'] != 'swallow'),
                 lamp=dict(depth=round(ld, 2), lens_proud=round(ep, 2)) if lamp else 'left out: no room before an ornament')
    return out, notes


def _outer(B, e, y0, y1, share=0.3):
    """The outermost half-width and the highest top of the trunk over a stretch of its length (Addons outerTop / outerSide,
    over a range): boxes of the body that cover at least `share` of the stretch, wings and other far-out parts left out."""
    a = e['aabb']; cx = (a[0] + a[1]) / 2; hw = (a[1] - a[0]) / 2
    side, top = hw, a[5]
    for b in sorted(B, key=lambda b: b['aabb'][4]):          # from the bottom up, so a step on a step counts (a loaf's second cap)
        if b['role'] != 'body' or b['head']: continue
        q = b['aabb']
        if _ov(q[2], q[3], y0, y1) < share * (y1 - y0): continue
        reach = max(q[1] - cx, cx - q[0])
        if reach <= 1.35 * hw and _ov(q[4], q[5], a[4], a[5]) > 0.05: side = max(side, reach)
        if not b['limb'] and q[0] < cx < q[1] and (q[1] - q[0]) >= 0.3 * (a[1] - a[0]) and q[5] > top and q[4] <= top + 0.05: top = q[5]
    return side, top


def place_neckerchief(B, ctx, P):
    e = ctx['back']; a = e['aabb']; W, L = a[1] - a[0], a[3] - a[2]; cx = (a[0] + a[1]) / 2
    nc, nd, nt = P['collar'], P['drape'], P['drape_tip']
    neck = None
    for b in B:     # a slanted neck box on the first neck bone (kit.limb)
        if b['role'] == 'body' and b['op'] == 'limb' and b['bone'] == 'neck1' and abs(b['axes'][2][0]) < 1e-6:
            if neck is None or b['half'][0] * b['half'][1] * b['half'][2] > neck['half'][0] * neck['half'][1] * neck['half'][2]: neck = b
    if neck is None:
        t = max(0.12, nc['t'] * W)
        y0, y1 = a[2] - 0.03, a[2] + nc['len'] * L
        side, top = _outer(B, e, y0, y1)
        zlo = a[5] - nc['down'] * (a[5] - a[4])
        out = [_box('collar', 'cloth', e['bone'], cx - side - t, cx + side + t, y0, y1, zlo, top + t)]
        d0, d1 = y1 - 0.02, y1 + max(FLOOR['mark'], nd['len'] * L); _, dtop = _outer(B, e, d0, d1)
        out.append(_box('drape', 'cloth', e['bone'], cx - nd['w'] * W / 2, cx + nd['w'] * W / 2, d0, d1, dtop - SINK, dtop + t))
        t0, t1 = d1, d1 + max(FLOOR['mark'], nt['len'] * L); _, ttop = _outer(B, e, t0, t1)
        out.append(_box('drape_tip', 'fold', e['bone'], cx - nt['w'] * W / 2, cx + nt['w'] * W / 2, t0, t1, ttop - SINK, ttop + t * 0.8))
        return out, dict(mode='trunk front (no slanted neck box)', thickness=round(t, 2), down=nc['down'], ends_at=round((t1 - a[2]) / L, 2))
    # neck sleeve, in the neck's own frame: x = left, ax = along the neck toward the head, Y = its dorsal side
    ax = neck['axes'][2]; ax = ax if ax[2] >= 0 else tuple(-v for v in ax)
    base = _add(neck['c'], ax, -neck['half'][2]); Ln = 2 * neck['half'][2]
    X = (1.0, 0.0, 0.0); Y = (0.0, ax[2], -ax[1]); rx = math.degrees(math.atan2(Y[2], Y[1]))

    def extent(s0, s1):
        xm, d0, d1 = neck['half'][0], 1e9, -1e9
        for b in B:
            if b['role'] != 'body' or b['bone'] != neck['bone']: continue
            Q = [(_dot(_add(p, base, -1), X), _dot(_add(p, base, -1), Y), _dot(_add(p, base, -1), ax)) for p in _corners(b)]
            if _ov(min(p[2] for p in Q), max(p[2] for p in Q), s0, s1) < 0.3 * (s1 - s0): continue
            xm = max(xm, max(abs(p[0]) for p in Q)); d0 = min(d0, min(p[1] for p in Q)); d1 = max(d1, max(p[1] for p in Q))
        return xm, d0, d1

    def put(piece, role, half_x, d0, d1, s0, s1):
        c = _add(_add(base, ax, (s0 + s1) / 2), Y, (d0 + d1) / 2)
        return dict(piece=piece, role=role, bone=neck['bone'], c=c, size=(2 * half_x, d1 - d0, s1 - s0), rot=(rx, 0, 0))

    s0, s1 = nc['neck_from'] * Ln, nc['neck_to'] * Ln
    xm, d0, d1 = extent(s0, s1); Wn = 2 * xm; t = max(0.12, nc['t'] * Wn)
    out = [put('collar', 'cloth', xm + t, d0 - t, d1 + t, s0, s1)]
    b0 = s0 - max(FLOOR['mark'], nd['len'] * Ln); _, e0, _ = extent(b0, s0)
    out.append(put('drape', 'cloth', nd['w'] * Wn / 2, e0 - t, e0 + SINK, b0, s0 + 0.02))
    c0 = b0 - max(FLOOR['mark'], nt['len'] * Ln); _, f0, _ = extent(c0, b0)
    out.append(put('drape_tip', 'fold', nt['w'] * Wn / 2, f0 - t * 0.8, f0 + SINK, c0, b0))
    return out, dict(mode='neck sleeve on %s, turned %.0f degrees' % (neck['bone'], rx), thickness=round(t, 2))


def place_pack(B, ctx, P):
    e = ctx['back']; a = e['aabb']; W, L = a[1] - a[0], a[3] - a[2]; cx = (a[0] + a[1]) / 2; top = a[5]; bone = e['bone']
    n = P['pack']; pw = n['w'] * W; pl = min(n['l'] * L, n['l_max'] * pw)
    yc = a[2] + (n['start'] + n['end']) / 2 * L; y0, y1 = yc - pl / 2, yc + pl / 2
    x0, x1 = cx - pw / 2, cx + pw / 2
    trunk = [b for b in B if not b['limb'] and b['role'] != 'detail' and b is not e
             and _ov(b['aabb'][0], b['aabb'][1], x0, x1) > 0.02 and _ov(b['aabb'][2], b['aabb'][3], y0, y1) > 0.02 and b['aabb'][5] > top + 0.02]
    sup = max([top] + [b['aabb'][5] for b in trunk if b['role'] == 'body' and _ov(b['aabb'][0], b['aabb'][1], x0, x1) >= n['support'] * pw])
    ph0 = n['h'] * W; ptop0 = max(top + ph0, sup + n['over'] * ph0); swallowed, pierce = [], []
    for b in trunk:
        rise = b['aabb'][5] - top
        if b['aabb'][5] > ptop0 + 0.02: (swallowed if rise <= n['grow'] * ph0 else pierce).append((b['key'], round(rise, 2)))
    ptop = max([ptop0] + [top + s[1] + SINK for s in swallowed]); ph = ptop - top; H = ph
    out = [_box('pack', 'pack', bone, x0, x1, y0, y1, top - SINK, ptop)]
    ns = P['pocket_side']; st = max(FLOOR['shape'], ns['t'] * W); sl = ns['l'] * pl
    for sx in (1, -1):
        out.append(_box('pocket_side', 'pocket', bone, cx + sx * (pw / 2 - SINK), cx + sx * (pw / 2 + st), yc - sl / 2, yc + sl / 2, top + ns['z0'] * H, top + ns['z1'] * H))
    nr = P['pocket_rear']; rt = max(FLOOR['shape'], nr['t'] * W)
    out.append(_box('pocket_rear', 'pocket', bone, cx - nr['w'] * pw / 2, cx + nr['w'] * pw / 2, y1 - SINK, y1 + rt, top + nr['z0'] * H, top + nr['z1'] * H))
    nb = P['bedroll']; bl = nb['len'] * pw; bd = max(FLOOR['mark'], nb['d'] * W)
    out.append(_box('bedroll', 'cloth', bone, cx - bl / 2, cx + bl / 2, yc - bd / 2, yc + bd / 2, ptop - SINK, ptop - SINK + bd))
    nq = P['bedroll_strap']; qw = max(FLOOR['mark'], nq['w'] * W); qp = max(0.06, nq['proud'] * bd)
    for sx in (1, -1):
        qx = cx + sx * nq['at'] * pw
        out.append(_box('bedroll_strap', 'strap', bone, qx - qw / 2, qx + qw / 2, yc - bd / 2 - qp, yc + bd / 2 + qp, ptop + 0.02, ptop - SINK + bd + qp))
    ng = P['girth']; gw = max(FLOOR['mark'], ng['w'] * L); gt = max(0.1, ng['t'] * W)
    side, _ = _outer(B, e, yc - gw / 2, yc + gw / 2)
    out.append(_box('girth', 'strap', bone, cx - side - gt, cx + side + gt, yc - gw / 2, yc + gw / 2, a[5] - ng['down'] * (a[5] - a[4]), top + 0.07))
    return out, dict(back_box=(round(W, 2), round(L, 2)), stands_on=round(sup, 2), height=round(ph, 2), grew=ptop > ptop0 + 1e-6, swallowed=swallowed, pierce=pierce)


# ---------------------------------------------------------------------------------------------------------------
# putting it on, and the numbers
# ---------------------------------------------------------------------------------------------------------------
def _emit(A, p, key):
    """A piece given in final design studs -> the Animal's own (unscaled, un-head-scaled) numbers."""
    k, pv = (A.head[0], A.head[1]) if (A.head and p['bone'] in A.head[2]) else (1.0, (0, 0, 0))
    c = [v / A.scale for v in p['c']]; s = [v / A.scale / k for v in p['size']]
    c = [pv[i] + (c[i] - pv[i]) / k for i in range(3)]
    if tuple(p['rot']) == (0, 0, 0):
        A.b(c[1] - s[1] / 2, c[1] + s[1] / 2, c[0] - s[0] / 2, c[0] + s[0] / 2, c[2] - s[2] / 2, c[2] + s[2] / 2, key, p['bone'])
    else:
        A.rb(tuple(c), tuple(s), key, p['bone'], rot=tuple(p['rot']))


def _hit(o, d, b):
    """does the ray o + t d (t > 0) meet the oriented box b?"""
    rel = (o[0] - b['c'][0], o[1] - b['c'][1], o[2] - b['c'][2]); t0, t1 = 0.0, 1e18
    for i in range(3):
        ax = b['axes'][i]; e = _dot(ax, rel); f = _dot(ax, d); h = b['half'][i]
        if abs(f) < 1e-9:
            if abs(e) > h: return False
        else:
            a, c = (-h - e) / f, (h - e) / f
            if a > c: a, c = c, a
            t0, t1 = max(t0, a), min(t1, c)
            if t0 > t1: return False
    return t1 > 1e-9


def _inside(o, q, eps=1e-4):
    rel = (o[0] - q['c'][0], o[1] - q['c'][1], o[2] - q['c'][2])
    return all(abs(_dot(q['axes'][i], rel)) < q['half'][i] - eps for i in range(3))


def _face_points(b, us=(-0.8, -0.4, 0.0, 0.4, 0.8)):
    """points on the six faces of box b (25 a face)"""
    for i in range(3):
        j, k = [m for m in range(3) if m != i]
        for sg in (-1, 1):
            for u in us:
                for v in us:
                    yield _add(_add(_add(b['c'], b['axes'][i], sg * b['half'][i]), b['axes'][j], u * b['half'][j]), b['axes'][k], v * b['half'][k])


# the preview's yaws plus +-60, at the plot pitches 16-35 and a steeper 45 (reported, not a target)
VIEWS = [(yaw, pitch) for pitch in (16, 25, 30, 35, 45) for yaw in (0, -40, 40, -60, 60, -90, 90)]


def eyes_hidden(B, first):
    """Per view: (hidden, seen) = the eye area, as that camera sees it, that the bare animal shows and how much of it a
    kit box hides (line of sight; 100 points a face). In design studs squared."""
    own = [b for b in B[:first] if b['role'] == 'body']; kitb = B[first:]; eyes = [b for b in B[:first] if b['key'] in EYE_KEYS]
    out = {}; G = [(g + 0.5) / 5 - 1 for g in range(10)]
    for yaw, pitch in VIEWS:
        y, p = math.radians(yaw), math.radians(pitch)
        d = (math.sin(y) * math.cos(p), -math.cos(y) * math.cos(p), math.sin(p)); seen = hid = 0.0
        for b in eyes:
            for i in range(3):
                for sg in (-1, 1):
                    nrm = tuple(v * sg for v in b['axes'][i]); f = _dot(nrm, d)
                    if f < 0.02: continue
                    j, k = [m for m in range(3) if m != i]
                    wgt = f * 4 * b['half'][j] * b['half'][k] / 100          # the area this point stands for, as the camera sees it
                    for u in G:
                        for v in G:
                            o = _add(_add(_add(b['c'], nrm, b['half'][i] + 1e-3), b['axes'][j], u * b['half'][j]), b['axes'][k], v * b['half'][k])
                            if any(_hit(o, d, q) for q in own): continue
                            seen += wgt; hid += wgt * any(_hit(o, d, q) for q in kitb)
        out['yaw %d pitch %d' % (yaw, pitch)] = (hid, seen)
    return out


def head_report(B, first, names, scale):
    """F1 and F2, measured on the animal with the kit (works on any version of the kit: it reads only the boxes).
    tall = the head's own tall features (grouped as head_features, rising above the head box's top more than
    grow x 0.22 x W, not ornaments): the tip, the top of the highest kit box it passes through, how much shows above
    that (design and game studs) and how far the tip is above the hat's dome top.
    ornaments = every glow piece on the head and every head-top piece of another colour family on the head's own
    bone: the share of its surface (25 points a face) that lies inside a kit box, per piece and per key."""
    own, kitb = B[:first], B[first:]
    e = anchor(own, 'head'); x0, x1, y0, y1, z0, z1 = e['aabb']; W = x1 - x0
    glow = {b['key'] for b in own if b['role'] == 'glow'}
    dome = [q for q, nm in zip(kitb, names) if nm == 'hat_dome']; dome_top = dome[0]['aabb'][5] if dome else None
    tall = []
    for g in head_features(own, e, glow, z1, 0.22 * W):
        if g['kind'] != 'pierce': continue
        cov = [q['aabb'][5] for q in kitb if q['aabb'][4] < g['top'] and any(
            _ov(q['aabb'][0], q['aabb'][1], m['aabb'][0], m['aabb'][1]) > 0.02 and _ov(q['aabb'][2], q['aabb'][3], m['aabb'][2], m['aabb'][3]) > 0.02
            and _ov(q['aabb'][4], q['aabb'][5], m['aabb'][4], m['aabb'][5]) > 0.0 for m in g['members'])]
        under = max(cov) if cov else z1
        tall.append(dict(feature=g['bone'], tip=round(g['top'], 2), covered_up_to=round(under, 2), shown=round(g['top'] - under, 2),
                         shown_game=round((g['top'] - under) * scale, 2),
                         tip_above_dome_top=round(g['top'] - dome_top, 2) if dome_top is not None else None,
                         tip_above_dome_top_game=round((g['top'] - dome_top) * scale, 2) if dome_top is not None else None))
    own_f = _family(e['key']); orn, per_key = [], {}
    for b in own:
        if not b['head'] or b['role'] == 'detail': continue
        is_orn = b['role'] == 'glow' or (b['bone'] == e['bone'] and _family(b['key']) != own_f and b['aabb'][5] > z1 + 0.02
                                          and b['aabb'][4] >= z0 + 0.5 * (z1 - z0))
        if not is_orn: continue
        pts = list(_face_points(b)); inn = sum(any(_inside(o, q) for q in kitb) for o in pts)
        orn.append(dict(key=b['key'], i=b['i'], covered=round(inn / len(pts), 3)))
        s = per_key.setdefault(b['key'], [0, 0]); s[0] += inn; s[1] += len(pts)
    return dict(tall=tall, ornaments=orn, ornament_keys={k: round(v[0] / v[1], 3) for k, v in per_key.items()},
                ornament_worst=max([o['covered'] for o in orn], default=0.0))


def wear(name, kit=True, min_game=None):
    """The pipeline's Animal for `name`, with the Miner kit's boxes added when kit is True, and what was measured.
    min_game (off by default; the previews were rendered without it): leave out a detail piece whose longest side would be
    under this many studs in the game at the Normal tier (0.5 = the far end of the Play band)."""
    A = load(name); n0 = A.count(); qa0 = A.qa()
    scale, real = game_scale(name, A)
    info = dict(name=name, rarity=A.rarity, tier=A.tier, kit=kit, boxes_before=n0, tris_before=A.tris(), game_scale=round(scale, 4), real=real,
                size_design=A.size(), qa_before=qa0)
    if not kit: return A, info
    B = boxes(A); ctx = dict(head=anchor(B, 'head'), back=anchor(B, 'back'), scale=scale)
    build = build_of(A, ctx, scale); P = params(build['compact'])
    cols, why = colours(A, ctx, B)
    neon = {role: is_neon(R, A.rarity) for role, R in ROLES.items()}
    for role, R in ROLES.items():
        assert R['key'] not in A.palette, 'colour key %s is taken in %s' % (R['key'], name)
        if neon[role]: A.glows(**{R['key']: cols[role]})
        else:
            A.pal(**{R['key']: cols[role]})
            if not R['studded']: A.smooth(R['key'])
    glow0 = set(A.glow) - {R['key'] for R in ROLES.values()}          # the animal's own glow keys
    pieces = []; notes = {}
    for label, fn in (('hat', lambda: place_hat(B, ctx, P, glow0)), ('neckerchief', lambda: place_neckerchief(B, ctx, P)),
                      ('pack', lambda: place_pack(B, ctx, P))):
        got, note = fn(); notes[label] = note
        for p in got: p['group'] = label
        pieces += got
    compact_out = [p['piece'] for p in pieces if build['compact'] and p['piece'] in COMPACT['leave_out']]
    pieces = [p for p in pieces if not (build['compact'] and p['piece'] in COMPACT['leave_out'])]
    left_out = []
    if min_game:
        left_out = [p['piece'] for p in pieces if p['piece'] in DETAIL and max(p['size']) * scale < min_game]
        pieces = [p for p in pieces if not (p['piece'] in DETAIL and max(p['size']) * scale < min_game)]
    first = len(A.recs)
    for p in pieces: _emit(A, p, ROLES[p['role']]['key'])
    B2 = boxes(A)
    # an eye part and a kit box may not share any space (stricter than Variants.clearEyes, which allows a quarter)
    overlap = []
    for b in B2[:first]:
        if b['key'] not in EYE_KEYS: continue
        for q, p in zip(B2[first:], pieces):
            v = [_ov(b['aabb'][2 * k], b['aabb'][2 * k + 1], q['aabb'][2 * k], q['aabb'][2 * k + 1]) for k in range(3)]
            if min(v) > 1e-6:
                ev = math.prod(b['aabb'][2 * k + 1] - b['aabb'][2 * k] for k in range(3))
                overlap.append((p['piece'], b['key'], round(v[0] * v[1] * v[2] / ev, 3)))
    hid = eyes_hidden(B2, first)
    heads = head_report(B2, first, [p['piece'] for p in pieces], scale)
    # how much of each piece shows: points on its faces (25 a face) that lie inside no other box
    shown = []
    for b in B2[first:]:
        pts = list(_face_points(b)); shown.append(round(sum(not any(_inside(o, q) for q in B2 if q is not b) for o in pts) / len(pts), 2))
    rows = []
    for p, sh in zip(pieces, shown):
        s = sorted(p['size'], reverse=True)
        rows.append(dict(shown=sh, piece=p['piece'], group=p['group'], role=p['role'], key=ROLES[p['role']]['key'], colour=cols[p['role']], bone=p['bone'],
                         studded=ROLES[p['role']]['studded'], neon=neon[p['role']], rot=p['rot'],
                         c=tuple(round(v, 3) for v in p['c']), size=tuple(round(v, 3) for v in p['size']),
                         game=tuple(round(v * scale, 2) for v in p['size']), game_face=(round(s[0] * scale, 2), round(s[1] * scale, 2))))
    qa1 = A.qa()
    best = max(q[1] for q in hid.values())
    eh = {k: dict(hidden=round(v[0], 3), seen=round(v[1], 3), share_of_view=round(v[0] / v[1], 3) if v[1] else 0.0,
                  share_of_best_view=round(v[0] / best, 3)) for k, v in hid.items()}
    in_band = [k for k in eh if SIGHT[0] <= int(k.split()[-1]) <= SIGHT[1]]
    info.update(min_game=min_game, left_out=left_out, compact=build, compact_left_out=compact_out, boxes_added=A.count() - n0, tris_added=12 * (A.count() - n0),
                budget_boxes=BUDGET_BOXES, boxes_after=A.count(), tris_after=A.tris(), tier_budget=K.BUDGET[A.tier], colours=cols, colour_why=why,
                lens='%s (%s; Neon from %s)' % ('Neon' if neon['lens'] else 'SmoothPlastic', A.rarity, NEON_FROM),
                notes=notes, pieces=rows, qa_after=qa1, qa_new=[q for q in qa1 if q not in qa0], eye_overlap=overlap, eyes_hidden=eh,
                eyes_hidden_worst=max(v[0] for v in hid.values()) / best,
                eyes_worst_view_16_35=max((eh[k]['share_of_view'], k) for k in in_band),
                eyes_worst_view_45=max((v['share_of_view'], k) for k, v in eh.items() if k.endswith('pitch 45')),
                head=heads, size_with_kit=A.size(),
                anchors=dict(head=(ctx['head']['key'], ctx['head']['bone'], tuple(round(v, 2) for v in ctx['head']['aabb'])),
                             back=(ctx['back']['key'], ctx['back']['bone'], tuple(round(v, 2) for v in ctx['back']['aabb']))))
    return A, info


def creature(name, kit=True):
    """The module dict studlib_dfa.py wants (NAME, PALETTE, BONES, build, PREVIEW ...) for one preview animal. The bare
    animal and the one with the kit are framed alike (the kit version's bounds), and no clip is rendered."""
    A, info = wear(name, kit)
    F = A if kit else wear(name, True)[0]
    x0, x1, y0, y1, z0, z1 = F.bounds(); ext = max(x1 - x0, y1 - y0, z1 - z0)
    m = A.module()
    m['NAME'] = name + ('_miner' if kit else '_plain')
    m['PREVIEW'] = dict(target=(0, (y0 + y1) / 2 * K.U, (z0 + z1) / 2 * K.U), ortho=(ext * 1.15 + 1.3) * K.U, pitch=16, shots=(), loop=None)
    m['MINER'] = dict(info=info, bounds=(x0, x1, y0, y1, z0, z1))
    return m


if __name__ == '__main__':
    import json
    names = sys.argv[1:] or ['Fox', 'Mole', 'TRex', 'Bunny']
    res = {n: wear(n)[1] for n in names}
    lod = {n: wear(n, min_game=0.5)[1] for n in names}
    os.makedirs(os.path.join(HERE, 'out'), exist_ok=True)
    json.dump(res, open(os.path.join(HERE, 'out', 'miner_kit_numbers.json'), 'w'), indent=1)
    lines = ['Miner kit: boxes added per animal (12 triangles each), budget %d boxes = %d triangles' % (BUDGET_BOXES, 12 * BUDGET_BOXES),
             'kit as data: hat 5 + neckerchief 3 + pack 8 = %d boxes; a COMPACT animal leaves out %s' % (sum(p['count'] for p in PIECES), ', '.join(COMPACT['leave_out'])), '']
    for n, i in res.items():
        g = {}
        for p in i['pieces']: g[p['group']] = g.get(p['group'], 0) + 1
        lines.append('%-5s %-9s +%d boxes (+%d triangles) of %d: %s | animal %d -> %d boxes, %d -> %d triangles (its tier budget %d) | checks (kit.Animal.qa) new lines: %s'
                     % (n, i['rarity'], i['boxes_added'], i['tris_added'], BUDGET_BOXES, ', '.join('%s %d' % kv for kv in g.items()), i['boxes_before'], i['boxes_after'],
                        i['tris_before'], i['tris_after'], i['tier_budget'], i['qa_new'] or 'none'))
        c = i['compact']
        lines.append('      compact: %s (trunk top %.2f above the ground, trunk %.2f wide; %.2f studs long in the game)%s | lens %s'
                     % ('yes' if c['compact'] else 'no', c['trunk_top'], c['trunk_width'], c['longest_game'],
                        ', left out: ' + ', '.join(i['compact_left_out']) if i['compact_left_out'] else '', i['lens']))
        lines.append('      with min_game=0.5 (optional, not rendered): +%d boxes; left out: %s' % (lod[n]['boxes_added'], ', '.join(lod[n]['left_out']) or 'nothing'))
    open(os.path.join(HERE, 'counts.txt'), 'w', encoding='utf8', newline='\n').write('\n'.join(lines) + '\n')
    rep = lines + ['']
    for n, i in res.items():
        rep.append('%-5s game scale %.3f (%s) | eye parts sharing space with a kit box: %s | eyes hidden by the kit, worst view at pitch 16-35: %.1f%% of what that view shows (%s); at pitch 45: %.1f%% (%s)'
                   % (n, i['game_scale'], i['real'], i['eye_overlap'] or 'none', 100 * i['eyes_worst_view_16_35'][0], i['eyes_worst_view_16_35'][1],
                      100 * i['eyes_worst_view_45'][0], i['eyes_worst_view_45'][1]))
        rep.append('      colours: %s' % i['colour_why'])
        rep.append('      notes: %s' % i['notes'])
        for t in i['head']['tall']: rep.append('      tall head feature (F1): %s' % t)
        rep.append('      ornaments covered by the kit (F2): worst piece %.1f%%, per key %s' % (100 * i['head']['ornament_worst'], i['head']['ornament_keys'] or 'none'))
        for k, v in i['eyes_hidden'].items(): rep.append('      eyes, %s : %s' % (k, v))
        for p in i['pieces']:
            rep.append('      %-14s %-6s %-5s size %-24s game %-20s shown %.2f %s%s' % (p['piece'], p['role'], p['bone'], p['size'], p['game'], p['shown'], 'studs' if p['studded'] else 'smooth', ' NEON' if p['neon'] else ''))
    open(os.path.join(HERE, 'out', 'numbers_print.txt'), 'w', encoding='utf8', newline='\n').write('\n'.join(rep) + '\n')
    print('\n'.join(rep))
