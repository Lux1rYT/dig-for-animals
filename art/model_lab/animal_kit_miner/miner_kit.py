"""Miner kit for the stud animals of Dig for Animals: a look proposal, built in art/model_lab.

A hard hat with a lamp, a neckerchief and a pack with a bedroll that any box-rig animal can wear. Nothing here is
modelled per animal: every piece is placed from the animal's own boxes, the way roblox/StudAnimals/Addons.luau
places a crown or a snow cap (the same "head" and "back" anchors, the same rule for what counts as a limb).

This file imports the animals pipeline's kit.py and its animals/<Name>.py READ-ONLY and never writes into
art/animals_stud (it also switches Python's .pyc cache off before importing them).

    A, info = miner_kit.wear('Fox')        # the pipeline's Animal with the kit's boxes added, and the numbers
    A, info = miner_kit.wear('Fox', kit=False)
    py -B miner_kit.py Fox Mole TRex Bunny # prints the numbers, writes out/miner_kit_numbers.json, out/numbers_print.txt, counts.txt
    py -B measure_before.py <round-3 folder> # the same H1-H7 measurements on the round-3 kit -> out/before_r3.json
    py -B measure_renders.py <round-3 folder> # the measurements that need the renders -> out/render_measures.json

Units: design studs of the animal's own model file, AFTER its scale and head scale (what kit.Animal._aabb gives).
Front = -Y, left = +X, up = +Z. "In game" = times the animal's true-size scale (Variants.trueSize, Normal tier).

THE KIT AS DATA: PIECES (below). Each row: the piece, the anchor it is placed from, its colour role, and its size
and offset as shares of the anchor box. ROLES gives each role its colour, whether its faces carry studs and from
which rarity it is Neon. COMPACT says what a low or small animal leaves out. THE RULES that size and place each
piece on an animal are place_hat / place_neckerchief / place_pack; they take every number from PIECES.

ROUND 3 (fix round after a blind review, 2026-12-05). Every fix is a rule driven by the animal's boxes, keys, size
and rarity, never by its name:
  F1 ears: the dome never stands on a tall head feature (an ear, a horn) and every such feature's tip stands at least
     0.5 game studs above the hat's top.
  F2 ornaments: a head piece in another colour family than the head (a gold crown, a crest) or with a glow key is an
     ornament: nothing of the hat covers it.
  F3 compact animals (trunk lower above the ground than it is wide, or under 3.5 studs long in the game) wear only a
     slim collar band: the drape, the pack and all that hangs on it are left out.
  F4 eyes: the brim keeps off every sight line from an eye to a plot camera.
  F5 the lamp lens is Neon only from Rare up (the house rule); below that it is the same pale colour, SmoothPlastic.

ROUND 4 (2026-12-05, Max: "Round 4: hat shape"). Round 3 met its numbers but its fit rules shrank the hat until it
stopped reading as a hard hat (a stub between the ears, no peak, a yellow tray). Lesson: identity shape first, the
colour test against every neighbouring piece, then the fit rules.
  H1 ONE HAT FAMILY. The dome, its rise, the brim's peak, sides, back and thickness are fixed shares of the dome width,
     and the dome width a fixed share of the head box's width, the same on every animal (compact ones too). Fit rules
     may MOVE the hat along the head, cut ear or horn HOLES in the dome and the brim, and lower the rise or narrow the
     dome down to floors (dome >= 0.55 x head width, rise >= 0.20 x dome width, peak >= 0.17 x dome width and >= 1.5 x
     FLOOR, sides and back >= FLOOR, brim >= 0.10 thick), never below them. The lamp sits on the dome front, centred.
  H2 COLOUR AND SPACE. The hat's and the brim's colours are tested against EVERY own piece within NEAR (0.5) of them,
     not only the head's main colour; the first option that passes for both is taken (a white hat next to a gold
     crown). The hat may hide at most 10 % of an ornament seen from the front, the 3/4 and the side, 25 % from behind.
  H3 The brim sits ON the head's own top pieces (a loaf's cap), so none of them pokes through it; pieces are built so
     that no face of a kit box shares a plane with an overlapping face of another box (holes in the dome are one clear
     wider than in the brim, strips between holes are one SINK thicker than the bands they cross, ...).
  H4 the eye rule of round 3 is now measured, not estimated: the BRIM may hide at most 4 % of what any plot camera
     (yaws 0, +-40, +-60, +-90, +-140, +-160, pitches 16-35) sees of the eyes (F4 as worded). A first try held the
     whole kit to it: on an animal whose eye tops peek over its forehead from behind (the Fox, 0.006-0.10 studs^2),
     only a hat behind the ears passed, and that hat could not be seen. The whole kit's share is still reported.
  H1 THE LOOK. A hat passes only if at least LIMIT['dome_seen'] of its dome stays in sight of the front and 3/4 views
     past the animal's own pieces; where none can (the T-Rex's crown), the fallback ranks a dome in sight first.
  H7 a pack never stands on an ornament (a back plate, a glowing tip) nor hides one: if one stands where the pack would
     go, the pack becomes two saddlebags hanging on the flanks, wholly under the back's top (a first try with two packs
     either side of the plates hid them from the side and from behind).
"""
import sys
sys.dont_write_bytecode = True                  # no __pycache__ writes in the pipeline's folder
import os, math, csv, importlib.util
import numpy as np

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
NEAR = 0.5                                       # H2: a kit colour is tested against every own piece this close (design studs) to its pieces
SLIVER = 0.25                                    # H2: an ornament seen less than this share of its best view counts this share (see _share)
# H2/H4: the plot cameras the hat is tested against. FRONT_YAWS = front, 3/4 and side; BACK_YAWS = from behind
# (the preview's back view is yaw 160, the plot's 80-stud back shot yaw 140). Pitch 45 is reported, not a target.
FRONT_YAWS = (0, -40, 40, -60, 60, -90, 90)
BACK_YAWS = (140, -140, 160, -160)
PITCHES = (16, 25, 30, 35)
VIEWS = [(yaw, pitch) for pitch in PITCHES + (45,) for yaw in FRONT_YAWS + BACK_YAWS]
# the limits the placement keeps (a margin under the targets: eyes 5 %, ornaments 10 % front / 25 % behind, H2 and F4),
# the share of the lamp's lens that must stay in sight from the front and the 3/4 views (H1 d), and the share of the
# dome's own camera-facing area the animal itself may not hide from those views (H1, the look: round 4's first try put
# the Fox's hat behind its ears, where it passed every number and could not be seen)
LIMIT = dict(eye=0.04, orn_front=0.08, orn_back=0.22, lens_seen=0.5, dome_seen=0.5)
TARGET = dict(eye=0.05, orn_front=0.10, orn_back=0.25, body_cover=0.10)
# A COMPACT animal: its trunk (the back anchor) stands lower above the ground than `low` x its width, or its longest
# side in the game at the Normal tier is under `small` studs. It leaves out the pieces in leave_out, and the pieces in
# `set` take these numbers instead. (Round 3: on the Mole even a small pack cost 0.06 to 0.07 of the body colour's
# share in view_q34, so a compact animal wears a slim collar band and no pack. Round 4: the hat is NOT made smaller
# on a compact animal any more: H1, one hat family on every animal.)
COMPACT = dict(low=1.0, small=3.5,
               leave_out=('drape', 'drape_tip', 'pack', 'pocket_side', 'pocket_rear', 'bedroll', 'bedroll_strap', 'girth'),
               set=dict(collar=dict(len=0.14, down=0.35)))

# ---------------------------------------------------------------------------------------------------------------
# COLOUR BY ROLE. options = the first colour that differs from every host colour by min_change or more, else the
# one that differs most (the pipeline's minChange + alts idea: a red neckerchief on an orange fox turns blue).
# Hosts (round 4, H2): the anchor's own colour, every own piece within NEAR of the role's pieces, and with
# whole_bone every body colour covering 2% or more of the anchor bone's boxes (round 2: red cloth among red plates).
# shade_of = a darker tone of another role's colour (not a new hue); check=True: the shade must pass against ITS
# pieces' hosts too, or the next option of the parent role is taken (round 4: the 0.86 brim on the Fox's orange head
# was only 0.14 from it; at 0.94 it is 0.16, and the hard hat reads as one colour). The yellow hat's next option is
# white: a yellow hat beside the T-Rex's gold crown was 0.07 from it and read as one gold mass.
# neon_from = the rarity from which this role is Neon; below it, the same colour as SmoothPlastic (round 3: the house rule).
# ---------------------------------------------------------------------------------------------------------------
ROLES = {
    'hat':    dict(key='KH', studded=True,  options=('ffcc1f', 'f4f1ea'), against='head', min_change=0.15),
    'trim':   dict(key='KT', studded=False, shade_of='hat', shade=0.94, check=True),
    'lamp':   dict(key='KL', studded=False, options=('343a46',)),
    'lens':   dict(key='KG', studded=False, neon_from=NEON_FROM, options=('fff2a6',)),   # the ONE piece that may glow
    'cloth':  dict(key='KC', studded=False, options=('e0392f', '2f7fe0'), against='back', whole_bone=True, min_change=0.25),
    'fold':   dict(key='KD', studded=False, shade_of='cloth', shade=0.80),
    'pack':   dict(key='KP', studded=True,  options=('a8733f', '6b4426', '4f6a8c'), against='back', min_change=0.25),
    'pocket': dict(key='KQ', studded=False, shade_of='pack', shade=0.78),
    'strap':  dict(key='KS', studded=False, options=('3a2a20',)),
}

# ---------------------------------------------------------------------------------------------------------------
# THE PIECES. W, D = width (x) and depth (y) of the anchor box; DW = the dome's width (the hat's own unit, H1);
# L = length (y) of the back box; H = the pack's visible height. detail=True marks the pieces a small animal can lose
# (see wear(min_game=...)). Anchors: head = the biggest box on the head bone; back = the biggest, highest trunk box
# (both as Addons.anchor); neck = the first neck bone's slanted box if the animal has one, else the front end of the back box.
# ---------------------------------------------------------------------------------------------------------------
PIECES = [
    # ---- hard hat: dome (1 box, more when ears or horns cut holes in it), brim (likewise), ridge, lamp, lens ----
    dict(piece='hat_dome', anchor='head', role='hat', count=1,
         size=dict(w=0.64, w_min=0.55, d=0.80, d_min=0.40, h=0.24, h_min=0.20, holes_max=0.5),
         # w, w_min x W; d, d_min x DW (the depth it wants, the least the room may leave); h, h_min x DW = its rise above the brim's top
         offset=dict(grow=1.3, clear=0.05, show=0.505, step=0.05),
         rule="THE HAT FAMILY (H1): DW = w x W, rise = h x DW, depth = d x DW, centred across the head box. The animal's "
              "own pieces on the head top are sorted (head_features): ORNAMENT = holds a glow key, or sits on the head's "
              "own bone in another colour family than the head box (a crown, a jewel, a crest); PIERCE = rises more than "
              "grow x the rise above the head box (an ear, a horn); SWALLOW = the rest (a loaf's cap, a brow bump). "
              "The dome sinks into the brim. It never covers an ornament (it keeps 2 x clear from one). A piercing "
              "feature passes through a HOLE: the feature's footprint + 2 x clear in the dome (+ clear in the brim, so "
              "the brim shows as a rim round the hole); holes may take at most holes_max of the dome's top. WHERE: the "
              "positions along the head (every `step`) are tried from the middle of the head outward; the first that "
              "passes every check is taken: the brim's overhangs keep their floors after it is cut clear of ornaments, "
              "every piercing tip stands `show` game studs above the hat's top (F1; the rise is lowered, then the dome "
              "narrowed, down to the floors), and the hat hides at most LIMIT of what a plot camera sees of the eyes "
              "(H4) and of each ornament (H2), and leaves the lens in sight (H1 d). The family size is tried first; "
              "smaller ones down to the floors only if no position passes. If none passes at all, the position that "
              "breaks the limits least is taken and the clash is reported (never by shrinking the hat below a floor)."),
    dict(piece='hat_brim', anchor='head', role='trim', count=1,
         size=dict(front=0.20, front_min=0.17, side=0.12, back=0.10, t=0.045, t_min=0.10),   # overhang past the DOME, x DW; thickness x DW
         offset=dict(eye_gap=0.04),
         rule="its underside sits on the highest own SWALLOW piece under it (a loaf's cap), sunk 0.05, so none of them pokes "
              "through it (H3); only if it would reach over an eye part it is lifted to eye_gap x W above that eye. It is "
              "cut back `clear` short of every ornament on the side that keeps the most of it; the peak may then be cut "
              "back further (to front_min) where it would hide an eye from a plot camera. Holes as the dome's (one clear "
              "smaller). A strip between two holes is one SINK longer at each end and 0.03 thicker on each face than the "
              "rows it joins, so no two faces share a plane."),
    dict(piece='hat_ridge', anchor='head', role='trim', count=1,
         size=dict(w=0.16, h=0.07, inset=0.06),      # w x DW (at least a mark), h x DW (at least FLOOR shape), inset x DW from the dome's front and back
         rule="a strip front to back on the dome's top. Between two ear holes it is as wide as the dome left there and fills "
              "it (it then reaches down into the brim). Left out where it would break the F1 rule (the strip between the "
              "holes then stays 0.05 under the dome's top)."),
    dict(piece='lamp', anchor='head', role='lamp', count=1,
         size=dict(w=0.36, h=0.75, d=0.16),          # w x DW (at least a mark, never into a hole), h x the rise (at least FLOOR), d x DW (at least FLOOR)
         rule="on the brim, against the front of the dome, centred, its back sunk 0.05 into the dome. It and its lens stay "
              "on the brim (shorter if the peak is short); it is left out (and the position fails) if it would be under a "
              "mark wide or FLOOR deep."),
    dict(piece='lamp_lens', anchor='head', role='lens', count=1,
         size=dict(w=0.75, h=0.70, proud=0.03, proud_min=0.06),   # w, h x the lamp; proud x DW (at least proud_min)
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
    # ---- pack (8 boxes; two saddlebags 2 x 6) ----
    dict(piece='pack', anchor='back', role='pack', count=1,
         size=dict(w=0.72, l=0.46, l_max=1.10, h=0.40, over=0.6, bag=0.18),  # w x W; l x L but at most l_max x w x W; h x W above the back box, and at least over x h above its support; bag = a saddlebag's thickness x W
         offset=dict(start=0.50, end=0.97, grow=1.5, support=0.5),
         rule="centred between start and end of the back box, sunk 0.05 into its top; stands on the highest trunk box "
              "under it that is at least `support` of its width; swallows the animal's own back pieces under it that "
              "rise no more than grow x h above the back box. H7 / H2: where an ORNAMENT stands on the back in its footprint (a "
              "glow piece, or a piece on the back box's bone in another colour family rising FLOOR or more above it: a back "
              "plate), the pack becomes two SADDLEBAGS on the flanks, every part of them under the back's top (place_saddlebags)"),
    dict(piece='pocket_side', anchor='back', role='pocket', count=2, detail=True,
         size=dict(t=0.11, l=0.55, z0=0.10, z1=0.60),            # t x W; l x the pack's length; z0..z1 x H
         rule="one on each side of the pack (a saddlebag: low on its outer face, under the bedroll)."),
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
         rule="ONE box round the trunk under the middle of the pack: the strap that holds it. Saddlebags have none (it would cross the ornaments)."),
]
N = {p['piece']: dict(p['size'], **p.get('offset', {})) for p in PIECES}
DETAIL = {p['piece'] for p in PIECES if p.get('detail')}   # with wear(min_game=0.5): left out where their longest side in the game is under that
HAT = ('hat_dome', 'hat_brim', 'hat_ridge', 'lamp', 'lamp_lens')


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


def _obb(p):
    """a kit piece (no turn) as an oriented box"""
    c = p['c']; h = tuple(s / 2 for s in p['size'])
    return dict(c=c, axes=I3, half=h, aabb=(c[0] - h[0], c[0] + h[0], c[1] - h[1], c[1] + h[1], c[2] - h[2], c[2] + h[2]))


def near_keys(own, pieces, role, always=()):
    """H2: the colour keys of every own piece within NEAR of the kit pieces of `role` (the anchor's key always counts)"""
    qs = [_obb(p)['aabb'] for p in pieces if p['role'] == role and tuple(p['rot']) == (0, 0, 0)]
    return sorted(set(always) | {b['key'] for b in own if any(_gap(b['aabb'], q) <= NEAR for q in qs)})


def hat_colour(pal, own, pieces, head_key):
    """H2: the first hat option whose colour (on the dome) and whose brim shade (on the brim and the ridge, check=True)
    both differ by min_change or more from every own piece within NEAR of them; if none passes, the general fallback:
    the option whose nearer miss is the largest. -> (index, hat colour, trim colour, why)"""
    R, T = ROLES['hat'], ROLES['trim']
    hosts = dict(hat=near_keys(own, pieces, 'hat', (head_key,)), trim=near_keys(own, pieces, 'trim', (head_key,)))
    res = []
    for i, o in enumerate(R['options']):
        t = K.shift(o, 0.0, 1.06, T['shade'])
        dh = min((_dist(o, pal[k]), k) for k in hosts['hat']); dt = min((_dist(t, pal[k]), k) for k in hosts['trim'])
        res.append((min(dh[0], dt[0]), i, o, t, dh, dt))
        if res[-1][0] >= R['min_change']: break
    m, i, o, t, dh, dt = res[-1] if res[-1][0] >= R['min_change'] else max(res, key=lambda r: r[0])
    why = '%s = option %d of %d: %.2f from the nearest of %d own colour(s) within %.1f of the dome (%s); brim %s %.2f from %s (%d)%s' % (
        o, i + 1, len(R['options']), dh[0], len(hosts['hat']), NEAR, dh[1], t, dt[0], dt[1], len(hosts['trim']),
        '' if i == 0 else '; option 1 missed: %s' % ', '.join('%s %.2f from %s / brim %.2f from %s' % (r[2], r[4][0], r[4][1], r[5][0], r[5][1]) for r in res if r[1] == 0))
    return i, o, t, why


def colours(A, ctx, B, pieces):
    """every role's colour. hat and trim: hat_colour (H2, after the pieces are placed); the others as round 3."""
    out, why = {}, {}
    i, out['hat'], out['trim'], why['hat'] = hat_colour(A.palette, B, pieces, ctx['head']['key'])
    for role, R in ROLES.items():
        if role in ('hat', 'trim') or 'shade_of' in R: continue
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
        if 'shade_of' in R and role != 'trim': out[role] = K.shift(out[R['shade_of']], 0.0, 1.06, R['shade'])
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



def head_facts(B, ctx, glow, pal):
    """What the hat rules need to know about the head: the head box, its top features (head_features), the eye parts
    and every other own piece the hat may not run into."""
    e = ctx['head']; x0, x1, y0, y1, z0, z1 = e['aabb']; W = x1 - x0; n, nb = N['hat_dome'], N['hat_brim']
    # a feature PIERCES when it rises above the head box more than grow x the family hat's height (brim + rise at the
    # family width): a hat of that size would bury it (an ear, a horn). Lower ones are swallowed (a loaf's cap).
    feats = head_features(B, e, glow, z1, (nb['t'] + n['h']) * n['w'] * W)
    sw = {m['i'] for g in feats if g['kind'] == 'swallow' for m in g['members']}
    pi = {m['i'] for g in feats if g['kind'] == 'pierce' for m in g['members']}
    return dict(e=e, W=W, D=y1 - y0, cx=(x0 + x1) / 2, cy=(y0 + y1) / 2, y0=y0, y1=y1, top=z1, bone=e['bone'], scale=ctx['scale'],
                feats=feats, swallow=[g for g in feats if g['kind'] == 'swallow'], pierce=[g for g in feats if g['kind'] == 'pierce'],
                eyes=[b['aabb'] for b in B if b['key'] in EYE_KEYS and b['head']],
                obst=[b for b in B if b is not e and b['i'] not in sw and b['i'] not in pi], pal=pal, key=e['key'], own=B)


def _plate(piece, role, bone, x0, x1, y0, y1, z0, z1, holes, sz0, sz1):
    """A slab x0..x1, y0..y1, z0..z1 with rectangular holes (x0, x1, y0, y1) in it, as boxes: a band in front of the
    holes, a band behind them, and strips across the holes' stretch between and beside them. A strip reaches SINK into
    each band, stops 0.02 short of the slab's outer edge and spans sz0..sz1 in height instead of the bands' z0..z1, so
    no two faces share a plane (H3). A piece under FLOOR in plan is left out (the slab then has a notch there)."""
    hs = []
    for h in holes:
        c = (max(x0, h[0]), min(x1, h[1]), max(y0, h[2]), min(y1, h[3]))
        if c[1] - c[0] > 1e-6 and c[3] - c[2] > 1e-6: hs.append(c)
    if not hs: return [_box(piece, role, bone, x0, x1, y0, y1, z0, z1)]
    hy0, hy1 = min(h[2] for h in hs), max(h[3] for h in hs); F = FLOOR['shape']; out = []
    front, back = hy0 - y0 >= F, y1 - hy1 >= F
    if front: out.append(_box(piece, role, bone, x0, x1, y0, hy0, z0, z1))
    if back: out.append(_box(piece, role, bone, x0, x1, hy1, y1, z0, z1))
    sy0, sy1 = (hy0 - SINK if front else y0), (hy1 + SINK if back else y1)
    free, cur = [], x0
    for h in sorted(hs):
        if h[0] > cur: free.append((cur, h[0]))
        cur = max(cur, h[1])
    if cur < x1: free.append((cur, x1))
    for a, b in free:
        if front or back:
            a = a + 0.02 if abs(a - x0) < 1e-9 else a
            b = b - 0.02 if abs(b - x1) < 1e-9 else b
        if b - a >= F and sy1 - sy0 >= F: out.append(_box(piece, role, bone, a, b, sy0, sy1, sz0, sz1))
    return out


def _plan(r, q, m=0.0):
    return min(_ov(r[0], r[1], q[0], q[1]), _ov(r[2], r[3], q[2], q[3])) > m


def _hat_build(F, P, DW, rise, dy0, dd, peak, ridge=True, lamp_up=False):
    """One hat of the family (H1) at one place: dome DW wide, `rise` above the brim, dd deep from dy0 back, a peak
    `peak` long; lamp_up: the lamp high on the dome's front (its top 0.05 under the dome's top) instead of on the brim.
    -> (pieces, facts) or (None, why not)."""
    n, nb, nr, nl, ne = (P[k] for k in HAT); clear = n['clear']; cx = F['cx']; bone = F['bone']; eps = 1e-6
    dx0, dx1, dy1 = cx - DW / 2, cx + DW / 2, dy0 + dd
    side, back = max(FLOOR['shape'], nb['side'] * DW), max(FLOOR['shape'], nb['back'] * DW)
    bt = max(nb['t_min'], nb['t'] * DW)
    bx0, bx1, by0, by1 = dx0 - side, dx1 + side, dy0 - peak, dy1 + back
    # 1. the brim's underside sits on the highest swallowed piece under it, sunk SINK (H3: none of them pokes through
    #    it); only where it reaches over an eye part it is lifted eye_gap x W above that eye
    bz0 = max([F['top']] + [g['top'] for g in F['swallow'] if _plan(g['rect'], (bx0, bx1, by0, by1), 0.02)]) - SINK
    over = [a for a in F['eyes'] if _plan(a, (bx0, bx1, by0, by1), 1e-6)]
    if over: bz0 = max(bz0, max(a[5] for a in over) + nb['eye_gap'] * F['W'])
    # the dome sinks into the brim, but less than the brim is thick: its underside then never lands in the plane of
    # the piece the brim sits on (with a 0.10 brim and SINK both, it would)
    base = bz0 + bt; top = base + rise; dz0 = base - min(SINK, 0.4 * bt)
    # 2. a HOLE for every piercing feature: its footprint + 2 x clear in the dome, + clear in the brim (the brim then
    #    shows as a rim round the hole); holes may take at most holes_max of the dome's top
    dho = [(g['rect'][0] - 2 * clear, g['rect'][1] + 2 * clear, g['rect'][2] - 2 * clear, g['rect'][3] + 2 * clear) for g in F['pierce']]
    bho = [(g['rect'][0] - clear, g['rect'][1] + clear, g['rect'][2] - clear, g['rect'][3] + clear) for g in F['pierce']]
    holes = sum(max(0.0, _ov(h[0], h[1], dx0, dx1)) * max(0.0, _ov(h[2], h[3], dy0, dy1)) for h in dho) / (DW * dd)
    if holes > n['holes_max']: return None, 'holes take %.0f%% of the dome top' % (100 * holes)
    # 3. the brim is cut back `clear` short of every other own piece in its way (an ornament, the trunk behind the
    #    head), on the side that keeps the most of it, never into the dome; then its overhangs must keep their floors
    zb0, zb1 = bz0 - 0.03, base + 0.03
    for b in F['obst']:
        a = b['aabb']
        if _ov(a[4], a[5], zb0, zb1) <= 0 or not _plan(a, (bx0 - clear, bx1 + clear, by0 - clear, by1 + clear)): continue
        cuts = []
        if a[0] - clear >= dx1 - eps: cuts.append(((a[0] - clear - bx0) * (by1 - by0), 1, a[0] - clear))
        if a[1] + clear <= dx0 + eps: cuts.append(((bx1 - a[1] - clear) * (by1 - by0), 0, a[1] + clear))
        if a[2] - clear >= dy1 - eps: cuts.append(((bx1 - bx0) * (a[2] - clear - by0), 3, a[2] - clear))
        if a[3] + clear <= dy0 + eps: cuts.append(((bx1 - bx0) * (by1 - a[3] - clear), 2, a[3] + clear))
        if not cuts: return None, '%s (%s) stands over the dome' % (b['key'], b['bone'])
        _, k, v = max(cuts)
        if k == 0: bx0 = max(bx0, v)
        elif k == 1: bx1 = min(bx1, v)
        elif k == 2: by0 = max(by0, v)
        else: by1 = min(by1, v)
    pf = max(1.5 * FLOOR['shape'], nb['front_min'] * DW)
    if dy0 - by0 < pf - eps or min(dx0 - bx0, bx1 - dx1, by1 - dy1) < FLOOR['shape'] - eps:
        return None, 'brim cut below its floors'
    # 4. the dome may not run into any own piece but the piercing ones (they pass through its holes)
    for b in F['obst']:
        a = b['aabb']
        if min(_ov(a[0], a[1], dx0, dx1), _ov(a[2], a[3], dy0, dy1), _ov(a[4], a[5], dz0, top + 0.01)) > 0.005:
            return None, '%s (%s) inside the dome' % (b['key'], b['bone'])
    brim = _plate('hat_brim', 'trim', bone, bx0, bx1, by0, by1, bz0, base, bho, bz0 - 0.03, base + 0.03)
    dome = _plate('hat_dome', 'hat', bone, dx0, dx1, dy0, dy1, dz0, top, dho, dz0 + 0.02, top - 0.05)
    if not dome or not brim: return None, 'holes leave nothing'
    out = brim + dome; hat_top = top
    # 5. the ridge: a strip front to back on the dome's top, inside its solid middle (holes there narrow it)
    rgot = False
    if ridge:
        rw = max(FLOOR['mark'], nr['w'] * DW); rh = max(FLOOR['shape'], nr['h'] * DW); ins = nr['inset'] * DW
        lim = min([DW / 2] + [(h[0] - cx) if h[0] >= cx else (cx - h[1]) if h[1] <= cx else 0.0
                              for h in dho if _ov(h[2], h[3], dy0 + ins, dy1 - ins) > 0])
        if 2 * (lim - 0.02) >= FLOOR['mark']:
            rw = min(rw, 2 * (lim - 0.02))
            out.append(_box('hat_ridge', 'trim', bone, cx - rw / 2, cx + rw / 2, dy0 + ins, dy1 - ins, top - SINK - 0.02, top + rh))
            hat_top = top + rh; rgot = True
    # 6. the lamp: on the peak against the dome's front, centred, its back sunk SINK into the dome; it and its lens stay
    #    on the brim (a shorter lamp on a short peak); never in front of a hole
    lw = max(FLOOR['mark'], nl['w'] * DW); lh = max(FLOOR['shape'] + 0.06, nl['h'] * rise); ld = max(FLOOR['shape'], nl['d'] * DW)
    ep = max(ne['proud_min'], ne['proud'] * DW); room = dy0 - by0 - 0.02
    if ld + ep > room: ep = ne['proud_min']; ld = room - ep
    if ld < FLOOR['shape'] - eps: return None, 'no room for the lamp on the peak'
    lx0, lx1 = cx - lw / 2, cx + lw / 2

    def under(ps, ya, yb):
        return any(q['c'][0] - q['size'][0] / 2 <= lx0 + eps and q['c'][0] + q['size'][0] / 2 >= lx1 - eps
                   and q['c'][1] - q['size'][1] / 2 <= ya + eps and q['c'][1] + q['size'][1] / 2 >= yb - eps for q in ps)
    if not under(dome, dy0, dy0 + SINK): return None, 'the lamp would stand in front of a hole'
    if not under(brim, dy0 - ld - ep, dy0): return None, 'the lamp would stand off the brim'
    lz0 = max(base - 0.03, top - 0.05 - lh) if lamp_up else base - 0.03
    lamp = _box('lamp', 'lamp', bone, lx0, lx1, dy0 - ld, dy0 + SINK, lz0, lz0 + lh)
    ew = max(FLOOR['shape'], ne['w'] * lw); eh = min(lh - 0.04, max(FLOOR['shape'], ne['h'] * lh)); ez = lz0 + lh / 2
    lens = _box('lamp_lens', 'lens', bone, cx - ew / 2, cx + ew / 2, dy0 - ld - ep, dy0 - ld + SINK, ez - eh / 2, ez + eh / 2)
    for q in (lamp, lens):
        qa = _obb(q)['aabb']
        for b in F['obst']:
            a = b['aabb']
            if min(_ov(a[2 * k], a[2 * k + 1], qa[2 * k], qa[2 * k + 1]) for k in range(3)) > 0.005:
                return None, '%s (%s) in the lamp' % (b['key'], b['bone'])
    out += [lamp, lens]; hat_top = max(hat_top, lz0 + lh)
    # 7. F1: every piercing tip stands `show` game studs above the hat's highest point
    f1 = min([g['top'] - hat_top for g in F['pierce']], default=None)
    if f1 is not None and f1 * F['scale'] < n['show'] - eps: return None, 'F1'
    # the look (H1): a hard hat reads by its dome's front, a full-width face over the peak; holes may cut the dome only
    # behind a whole front band at least FLOOR deep (round 4: a dome whose ear holes reached its front read as a box)
    hy0 = min([max(dy0, h[2]) for h in dho if _ov(h[0], h[1], dx0, dx1) > 1e-6 and _ov(h[2], h[3], dy0, dy1) > 1e-6], default=dy1)
    front_whole = hy0 - dy0 >= FLOOR['shape'] - eps
    facts = dict(DW=DW, rise=rise, depth=dd, dome=(dx0, dx1, dy0, dy1, dz0, top), brim=(bx0, bx1, by0, by1, bz0, base), brim_t=bt, front_whole=front_whole,
                 peak=dy0 - by0, side=min(dx0 - bx0, bx1 - dx1), back=by1 - dy1, holes=holes, ridge=rgot, hat_top=hat_top,
                 lamp=dict(w=lw, h=lh, d=ld, proud=ep, up=lamp_up), tips_above_game=None if f1 is None else f1 * F['scale'],
                 dome_holes=[tuple(round(v, 2) for v in h) for h in dho if _plan(h, (dx0, dx1, dy0, dy1))])
    return out, facts


# the sizes tried, in order: the family first (H1), then a lower rise, then a narrower dome, down to the floors; and
# the dome depths (shares of DW) tried at each size, deepest first
SIZES = [(w, h) for w in (0.64, 0.61, 0.58, 0.55) for h in (0.24, 0.22, 0.20)]
DEPTHS = (0.80, 0.70, 0.60, 0.50, 0.40)
CHECK_VIEWS = [(yaw, pitch) for pitch in PITCHES for yaw in FRONT_YAWS + BACK_YAWS]
LENS_VIEWS = [(yaw, pitch) for pitch in PITCHES for yaw in (0, -40, 40)]


def hat_checks(F, S, pieces):
    """the sight-line checks of one hat: the eyes (H4/F4), each ornament (H2) and the lamp's lens (H1 d).
    -> (how far past the limits, the numbers)"""
    kit = [_obb(p) for p in pieces]; excess = 0.0
    # F4 as the task words it: what THE BRIM hides of the eyes (the dome and the rest of the kit are measured too, in
    # measure_all, but do not steer the hat: an eye's top face seen over the forehead from behind is hidden by any dome)
    he = hidden(S['eye'], [q for q, p in zip(kit, pieces) if p['piece'] == 'hat_brim'])
    ew = max([(_share(h[0], s[0]), v) for v, (h, s) in he.items()], default=(0.0, None))
    ef = max([(_share(h[0], s[0]), v) for v, (h, s) in he.items() if v[0] in FRONT_YAWS], default=(0.0, None))
    excess += 10 * max(0.0, ew[0] - LIMIT['eye'])
    orn = []
    if S['orn']['n']:
        ho = hidden(S['orn'], kit)
        for gi, name in enumerate(S['orn_names']):
            bs = S['orn']['best'][gi]
            fr = max([(_share(h[gi], s[gi], bs), v) for v, (h, s) in ho.items() if v[0] in FRONT_YAWS], default=(0.0, None))
            bk = max([(_share(h[gi], s[gi], bs), v) for v, (h, s) in ho.items() if v[0] in BACK_YAWS], default=(0.0, None))
            excess += max(0.0, fr[0] - LIMIT['orn_front']) + max(0.0, bk[0] - LIMIT['orn_back'])
            orn.append((name, fr, bk))
    lens = [q for q, p in zip(kit, pieces) if p['piece'] == 'lamp_lens']
    ls = seen_share(lens, S['own'] + [q for q, p in zip(kit, pieces) if p['piece'] not in ('lamp', 'lamp_lens')], LENS_VIEWS)
    excess += max(0.0, LIMIT['lens_seen'] - ls[0])
    ds = seen_share([q for q, p in zip(kit, pieces) if p['piece'] == 'hat_dome'], S['own'], LENS_VIEWS)
    excess += 10 * max(0.0, LIMIT['dome_seen'] - ds[0])          # the look weighs like an eye
    return excess, dict(eye=ew, eye_front=ef, orn=orn, lens=ls, dome=ds)


def place_hat(B, ctx, P, glow, pal, S):
    """THE HAT FAMILY (H1). Sizes in SIZES order; at each size the depths in DEPTHS order and the places along the head
    every `step` from the middle outward; at each place the family peak, then the shortest (front_min) one. The first
    hat that passes every check (hat_checks: the brim off the eyes, the ornaments, the lens, the dome in sight) and
    the look (a whole dome front) is taken if it wears the first (yellow) hat colour; if at one size only hats needing
    the fallback colour pass, the first of those. If none passes at all, the hard-hat look goes first (the task's rule
    for a true conflict): the look, then the eyes from the front, 3/4 and side, then yellow, then the least excess,
    then the size; the clash is reported. The lamp goes high on the dome's front where the brim's lamp would not be
    seen (H1 d)."""
    F = head_facts(B, ctx, glow, pal); n, nb = P['hat_dome'], P['hat_brim']; W, st, eps = F['W'], n['step'], 1e-9
    fails, best, tried = {}, None, 0
    for si, (w, h) in enumerate(SIZES):
        DW = w * W; rise = max(FLOOR['shape'], h * DW); grey = None
        for dshare in DEPTHS:
            dd = max(FLOOR['shape'], dshare * DW)
            lo, hi = F['y0'], F['y1'] + FLOOR['shape'] - dd       # the dome stays over the head (FLOOR past its back at most)
            if hi < lo: continue
            k0 = math.ceil((lo + dd / 2 - F['cy']) / st - 1e-9); k1 = math.floor((hi + dd / 2 - F['cy']) / st + 1e-9)
            for k in sorted(range(k0, k1 + 1), key=lambda k: (abs(k), k)):
                dy0 = F['cy'] + k * st - dd / 2
                for peak in (max(1.5 * FLOOR['shape'], nb['front'] * DW), max(1.5 * FLOOR['shape'], nb['front_min'] * DW)):
                    got, facts = _hat_build(F, P, DW, rise, dy0, dd, peak, True)
                    if got is None and facts == 'F1': got, facts = _hat_build(F, P, DW, rise, dy0, dd, peak, False)
                    if got is None:
                        fails[facts] = fails.get(facts, 0) + 1; continue
                    tried += 1
                    ex, checks = hat_checks(F, S, got)
                    if checks['lens'][0] < LIMIT['lens_seen']:     # H1 d: the lamp high on the dome's front if the brim's is not seen
                        g2, f2 = _hat_build(F, P, DW, rise, dy0, dd, peak, facts['ridge'], True)
                        if g2 is not None:
                            ex2, c2 = hat_checks(F, S, g2)
                            if ex2 < ex - eps: got, facts, ex, checks = g2, f2, ex2, c2
                    ci = hat_colour(pal, B, got, F['key'])[0]
                    look = facts['front_whole'] and checks['dome'][0] >= LIMIT['dome_seen'] - eps
                    facts.update(size=(w, h), size_rank=si, depth_share=dshare, place=k, checks=checks, excess=ex, colour_option=ci, look=look)
                    if ex <= eps and look:
                        if ci == 0: return got, dict(facts, tried=tried, fails=fails, passed=True)
                        if grey is None: grey = (got, facts)          # the fallback colour is kept only if no yellow hat passes at this size
                        break
                    # nothing passes: the hard-hat look first (the task's rule for a true conflict) - a whole dome front
                    # in sight - then the eyes from the front, 3/4 and side, then yellow, then the least excess (the
                    # eyes' tops seen from behind, the ornaments, the lens), then the family size
                    score = (not look, checks['eye_front'][0] > LIMIT['eye'] + eps, ci, round(ex, 6), si)
                    if best is None or score < best[0]: best = (score, got, facts)
        if grey is not None: return grey[0], dict(grey[1], tried=tried, fails=fails, passed=True)
    if best is None: return [], dict(passed=False, tried=tried, fails=fails, why='no hat of the family fits this head')
    return best[1], dict(best[2], tried=tried, fails=fails, passed=False)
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
    out.append(put('drape_tip', 'fold', nt['w'] * Wn / 2, f0 - t * 0.8, f0 + 0.6 * SINK, c0, b0 + SINK))   # sunk into the drape, no shared plane (H3)
    return out, dict(mode='neck sleeve on %s, turned %.0f degrees' % (neck['bone'], rx), thickness=round(t, 2))



def place_pack(B, ctx, P, orns):
    e = ctx['back']; a = e['aabb']; W, L = a[1] - a[0], a[3] - a[2]; cx = (a[0] + a[1]) / 2; top = a[5]; bone = e['bone']
    n = P['pack']; pw = n['w'] * W; pl = min(n['l'] * L, n['l_max'] * pw); clear = N['hat_dome']['clear']
    yc = a[2] + (n['start'] + n['end']) / 2 * L; y0, y1 = yc - pl / 2, yc + pl / 2
    x0, x1 = cx - pw / 2, cx + pw / 2
    inner = [g for g in orns if not g['head'] and g['aabb'][5] > top + 0.02 and _plan(g['aabb'], (x0 - clear, x1 + clear, y0 - clear, y1 + clear))]
    if inner: return place_saddlebags(B, ctx, P, inner)
    orn_ids = {m['i'] for g in orns for m in g['members']}
    trunk = [b for b in B if not b['limb'] and b['role'] != 'detail' and b is not e and b['i'] not in orn_ids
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
    return out, dict(mode='pack on the back', back_box=(round(W, 2), round(L, 2)), stands_on=round(sup, 2), height=round(ph, 2),
                     grew=ptop > ptop0 + 1e-6, swallowed=swallowed, pierce=pierce)


def place_saddlebags(B, ctx, P, inner):
    """H2 / H7: ornaments stand on the back where the pack would go (a row of back plates). A pack on the back beside
    them hides them from the side and from behind (round 4's first try, twin packs either side of the T-Rex's plates:
    52-100 % of a plate hidden from yaw +-90 and 140/160), so the pack becomes two SADDLEBAGS hanging on the flanks with
    every part of them under the back box's top: no camera above the horizon sees an ornament on the back through
    them, and nothing crosses the back (no girth). Each bag: the bag (studs), a pocket low on its outer face, one on
    its rear face, the bedroll rolled lengthwise along its outer top edge, two bands round the bedroll. The bags slide
    along the back box (from the pack's place, the nearer way first) until no limb (a thigh, an arm) is in their way;
    if no stretch is free they are made shorter (to 0.8) and lower (to half), else left out."""
    e = ctx['back']; a = e['aabb']; W, L = a[1] - a[0], a[3] - a[2]; cx = (a[0] + a[1]) / 2; top = a[5]; bone = e['bone']
    n = P['pack']; pw = n['w'] * W; pl = min(n['l'] * L, n['l_max'] * pw); clear = N['hat_dome']['clear']; step = N['hat_dome']['step']
    nb, nq, ns, nr = P['bedroll'], P['bedroll_strap'], P['pocket_side'], P['pocket_rear']
    bt = max(FLOOR['shape'], n['bag'] * W)                     # the bag's thickness off the flank
    bd = max(FLOOR['mark'], nb['d'] * W * 0.5)                 # a thinner bedroll than on top of a pack (half)
    qw = max(FLOOR['mark'], nq['w'] * W * 0.5); qp = max(0.06, nq['proud'] * bd)
    rt = max(FLOOR['shape'], nr['t'] * W * 0.5); st = max(FLOOR['shape'], ns['t'] * W * 0.5)
    ztop = top - clear - qp                                    # the bands round the bedroll stay under the back's top too
    limbs = [b['aabb'] for b in B if b['limb'] and b['role'] != 'detail']
    want = a[2] + (n['start'] + n['end']) / 2 * L - pl / 2
    spots = sorted({round(min(max(a[2], want + k * step), a[3] - pl), 4) for k in range(-int(L / step) - 1, int(L / step) + 2)},
                   key=lambda y: (abs(y - want), -y))
    for hs, ls in [(h_, l_) for h_ in (1.0, 0.75, 0.5) for l_ in (1.0, 0.9, 0.8)]:      # lower, or shorter, before none
        bh = n['h'] * W * hs; zbot = ztop - bh; pl_ = pl * ls
        for y0 in sorted({round(min(max(a[2], y), a[3] - pl_), 4) for y in spots}, key=lambda y: (abs(y - want), -y)):
            y1 = y0 + pl_; side, _ = _outer(B, e, y0, y1)
            reach = [(cx + side - SINK, cx + side + bt + bd + qp), (cx - side - bt - bd - qp, cx - side + SINK)]
            if any(min(_ov(l[0], l[1], r[0] - clear, r[1] + clear), _ov(l[2], l[3], y0 - clear, y1 + rt + clear),
                       _ov(l[4], l[5], zbot - clear, ztop + qp)) > 0 for l in limbs for r in reach):
                continue
            out = []; yc = (y0 + y1) / 2
            for sx in (1, -1):
                xin, xout = cx + sx * (side - SINK), cx + sx * (side + bt)
                lo, hi = min(xin, xout), max(xin, xout); mx = (lo + hi) / 2
                out.append(_box('pack', 'pack', bone, lo, hi, y0, y1, zbot, ztop))
                pz1 = min(ns['z1'], (bh - bd) / bh - 0.05)        # the outer pocket stays under the bedroll
                sl = ns['l'] * pl_
                out.append(_box('pocket_side', 'pocket', bone, min(xout - sx * SINK, xout + sx * st), max(xout - sx * SINK, xout + sx * st),
                                yc - sl / 2, yc + sl / 2, zbot + ns['z0'] * bh, zbot + pz1 * bh))
                out.append(_box('pocket_rear', 'pocket', bone, mx - nr['w'] * bt / 2, mx + nr['w'] * bt / 2, y1 - SINK, y1 + rt,
                                zbot + nr['z0'] * bh, zbot + nr['z1'] * bh))
                r0, r1 = xout - sx * SINK, xout - sx * SINK + sx * bd
                out.append(_box('bedroll', 'cloth', bone, min(r0, r1), max(r0, r1), y0 + 0.02, y1 - 0.02, ztop - bd - 0.02, ztop - 0.02))
                for k in (1, -1):
                    qy = yc + k * nq['at'] * pl_
                    q0, q1 = xout - sx * 2 * SINK, xout - sx * SINK + sx * (bd + qp)
                    out.append(_box('bedroll_strap', 'strap', bone, min(q0, q1), max(q0, q1), qy - qw / 2, qy + qw / 2, ztop - bd - 0.02 - qp, ztop - 0.02 + qp))
            return out, dict(mode='saddlebags on the flanks: ornaments on the back (%s)' % ', '.join(sorted(g['name'] for g in inner)),
                             back_box=(round(W, 2), round(L, 2)), y=(round(y0, 2), round(y1, 2)), slid=round(y0 - want, 2),
                             length_share=ls, height=round(bh, 2), top=round(ztop + qp - 0.02, 2), back_top=round(top, 2))
    return [], dict(mode='no pack: ornaments on the back and limbs on every stretch of the flanks', between=sorted(g['name'] for g in inner))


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




# ---------------------------------------------------------------------------------------------------------------
# sight lines (numpy): what a plot camera sees of some of the animal's own pieces, and how much of it kit boxes hide.
# A camera at (yaw, pitch) looks along -d; d = from the animal toward the camera. Ortho, as the preview views.
# ---------------------------------------------------------------------------------------------------------------
def _arr(bs):
    """oriented boxes -> centres (n,3), axes (n,3,3) (one axis a row), half sizes (n,3)"""
    if not bs: return np.zeros((0, 3)), np.zeros((0, 3, 3)), np.zeros((0, 3))
    return (np.array([b['c'] for b in bs], float), np.array([b['axes'] for b in bs], float), np.array([b['half'] for b in bs], float))


def _hits(O, d, arr, chunk=300000):
    """does the ray O + t d (t > 0) meet any of the boxes? O (m,3), d (3,) -> (m,) bool (the slab test, vectorised)"""
    C, A, H = arr; m, n = len(O), len(C)
    if n == 0 or m == 0: return np.zeros(m, bool)
    f = np.einsum('nij,j->ni', A, d); par = np.abs(f) < 1e-9; fs = np.where(par, 1.0, f)
    out, step = [], max(1, chunk // n)
    for s in range(0, m, step):
        e = np.einsum('knj,nij->kni', O[s:s + step, None, :] - C[None], A)
        a = (-H[None] - e) / fs[None]; c = (H[None] - e) / fs[None]; inside = np.abs(e) <= H[None]
        lo = np.where(par[None], np.where(inside, -np.inf, np.inf), np.minimum(a, c))
        hi = np.where(par[None], np.where(inside, np.inf, -np.inf), np.maximum(a, c))
        t0 = np.maximum(lo.max(-1), 0.0); t1 = hi.min(-1)
        out.append(((t0 <= t1) & (t1 > 1e-9)).any(1))
    return np.concatenate(out)


def _inside_any(P, arr, eps=1e-4):
    """is each point strictly inside one of the boxes?"""
    C, A, H = arr
    if len(C) == 0 or len(P) == 0: return np.zeros(len(P), bool)
    e = np.einsum('knj,nij->kni', P[:, None, :] - C[None], A)
    return (np.abs(e) < H[None] - eps).all(-1).any(1)


def _view_dir(yaw, pitch):
    y, p = math.radians(yaw), math.radians(pitch)
    return np.array((math.sin(y) * math.cos(p), -math.cos(y) * math.cos(p), math.sin(p)))


def _surface(bs, d, grid):
    """points a hair outside the faces of boxes bs that face the camera (grid x grid a face), and the area each
    stands for as the camera sees it (the round-3 eye measure's weights)"""
    G = (np.arange(grid) + 0.5) / grid * 2 - 1; U, V = np.meshgrid(G, G); U, V = U.ravel(), V.ravel(); P, Wt = [], []
    for b in bs:
        c = np.array(b['c'], float); ax = np.array(b['axes'], float); h = b['half']
        for i in range(3):
            j, k = [m for m in range(3) if m != i]
            for sg in (-1, 1):
                nrm = ax[i] * sg; f = float(nrm @ d)
                if f < 0.02: continue
                P.append(c + nrm * (h[i] + 1e-3) + np.outer(U * h[j], ax[j]) + np.outer(V * h[k], ax[k]))
                Wt.append(np.full(len(U), f * 4 * h[j] * h[k] / grid ** 2))
    if not P: return np.zeros((0, 3)), np.zeros(0)
    return np.concatenate(P), np.concatenate(Wt)


def sight(groups, own, views, grid=10):
    """groups = lists of the animal's own boxes (one list = one target: the eyes, one ornament). Per view: the points
    of the targets' faces that the bare animal shows that camera (blocked by none of `own`), their weights and the
    group each belongs to. Computed once per animal; every kit is then tested against it."""
    arr = _arr(own); out = {}
    for v in views:
        d = _view_dir(*v); Ps, Ws, Gs = [np.zeros((0, 3))], [np.zeros(0)], [np.zeros(0, int)]
        for gi, g in enumerate(groups):
            P, Wt = _surface(g, d, grid); Ps.append(P); Ws.append(Wt); Gs.append(np.full(len(P), gi, int))
        P, Wt, G = np.concatenate(Ps), np.concatenate(Ws), np.concatenate(Gs)
        if len(P):
            ok = ~_hits(P, d, arr); P, Wt, G = P[ok], Wt[ok], G[ok]
        out[v] = (d, P, Wt, G)
    best = np.max([np.bincount(G, weights=Wt, minlength=len(groups)) for (d, P, Wt, G) in out.values()], 0) if out and groups else np.zeros(len(groups))
    return dict(views=out, n=len(groups), best=best)


def hidden(S, kit):
    """per view: (hidden, seen) = for each group, the area the bare animal shows that camera and how much of it the
    kit boxes hide (design studs squared, as the camera sees it)"""
    arr = _arr(kit); ng = S['n']; out = {}
    if kit:      # the kit's bounding box first: only the rays that meet it are tested against each kit box (speed)
        lo = np.min([[q['aabb'][2 * k] for k in range(3)] for q in kit], 0); hi = np.max([[q['aabb'][2 * k + 1] for k in range(3)] for q in kit], 0)
        bb = (((lo + hi) / 2)[None], np.eye(3)[None], ((hi - lo) / 2 + 1e-6)[None])
    for v, (d, P, Wt, G) in S['views'].items():
        seen = np.bincount(G, weights=Wt, minlength=ng); hid = np.zeros(ng)
        if len(P) and len(kit):
            idx = np.nonzero(_hits(P, d, bb))[0]
            if len(idx):
                m = idx[_hits(P[idx], d, arr)]; hid = np.bincount(G[m], weights=Wt[m], minlength=ng)
        out[v] = (hid, seen)
    return out


def seen_share(targets, blockers, views, grid=8):
    """the share of the targets' camera-facing area that a camera sees past the blockers, worst view first"""
    arr = _arr(blockers); res = []
    for v in views:
        d = _view_dir(*v); P, Wt = _surface(targets, d, grid)
        tot = float(Wt.sum())
        res.append((float(Wt[~_hits(P, d, arr)].sum()) / tot if tot > 1e-9 else 1.0, v))
    return min(res) if res else (1.0, None)


def _share(hid, seen, best=0.0):
    """hidden / seen. With best (H2, ornaments): a view that shows less than SLIVER of what the best view shows of the
    ornament counts SLIVER x that instead: a sliver peeking over the head is not 'the ornament' (round 4: the hat hid
    100 % of a 0.01 sliver of a back plate seen over the T-Rex's head from the front). The eyes stay strict (F4)."""
    return float(hid) / max(float(seen), SLIVER * float(best)) if max(seen, SLIVER * best) > 1e-9 else 0.0


def _gap(a, b):
    """the distance between two axis-aligned boxes (0 if they touch or overlap)"""
    return math.sqrt(sum(max(0.0, a[2 * k] - b[2 * k + 1], b[2 * k] - a[2 * k + 1]) ** 2 for k in range(3)))


def ornaments(B):
    """H2 / H7: the animal's ornaments, in groups. On the head: the ORNAMENT features of head_features (a crown, a
    jewel, a crest). On the body: every glow piece (eye parts left out: they have their own rule) and every piece on the
    back anchor's own bone in another colour family than the back anchor that rises FLOOR or more above its top (a
    back plate; a neck rising above the back is not one: round 4's first try took the T-Rex's neck for an ornament). Pieces that touch (within 0.03) are one group: a plate and its glowing tip are one ornament."""
    e = anchor(B, 'head'); back = anchor(B, 'back'); glow = {b['key'] for b in B if b['role'] == 'glow'}
    picked = {}
    if e is not None:
        for g in head_features(B, e, glow, e['aabb'][5], 1.0):
            if g['kind'] == 'ornament':
                for m in g['members']: picked[m['i']] = m
    for b in B:
        if b['key'] in EYE_KEYS or b['role'] == 'detail': continue
        if b['role'] == 'glow': picked[b['i']] = b
        elif (back is not None and b['bone'] == back['bone'] and b is not back and _family(b['key']) != _family(back['key'])
              and b['aabb'][5] >= back['aabb'][5] + FLOOR['shape']):
            picked[b['i']] = b
    items = sorted(picked.values(), key=lambda b: b['i']); groups = []
    for b in items:
        hit = [g for g in groups if any(_gap(b['aabb'], m['aabb']) <= 0.03 for m in g)]
        merged = [b] + [m for g in hit for m in g]
        groups = [g for g in groups if g not in hit] + [merged]
    out = []
    for g in groups:
        g = sorted(g, key=lambda b: b['i'])
        out.append(dict(name='%s %s #%d' % ('head' if g[0]['head'] else g[0]['bone'], '+'.join(sorted({m['key'] for m in g})), g[0]['i']),
                        members=g, head=any(m['head'] for m in g), keys=sorted({m['key'] for m in g}),
                        aabb=[min(m['aabb'][0] for m in g), max(m['aabb'][1] for m in g), min(m['aabb'][2] for m in g),
                              max(m['aabb'][3] for m in g), min(m['aabb'][4] for m in g), max(m['aabb'][5] for m in g)]))
    return out


def covered(targets, own, kit, per_face=5):
    """H7: the share of a target's EXPOSED surface (points on its faces inside no other own box) that lies inside a
    kit box"""
    us = [(-0.8 + 1.6 * i / (per_face - 1)) for i in range(per_face)]
    P = np.array([p for b in targets for p in _face_points(b, us)], float)
    if not len(P): return 0.0
    others = [b for b in own if all(b is not t for t in targets)]
    exp = ~_inside_any(P, _arr(others)); n = int(exp.sum())
    return float(_inside_any(P[exp], _arr(kit)).sum()) / n if n else 0.0


def _faces(b):
    c = np.array(b['c'], float); ax = np.array(b['axes'], float); h = b['half']; out = []
    for i in range(3):
        j, k = [m for m in range(3) if m != i]
        for sg in (-1, 1):
            nrm = ax[i] * sg; fc = c + nrm * h[i]
            out.append((nrm, float(nrm @ fc), fc, ax[j], h[j], ax[k], h[k]))
    return out


def _face_overlap(F, G, tol=1e-4):
    """do two faces in one plane overlap over more than a hair? (points of each, a little inside its edges, tested
    against the other face)"""
    for A_, B_ in ((F, G), (G, F)):
        _, _, fc, aj, hj, ak, hk = A_; _, _, gc, bj, gj, bk, gk = B_
        for u in (-0.9, -0.45, 0.0, 0.45, 0.9):
            for v in (-0.9, -0.45, 0.0, 0.45, 0.9):
                p = fc + aj * (u * hj) + ak * (v * hk); r = p - gc
                if abs(r @ bj) < gj - tol and abs(r @ bk) < gk - tol: return True
    return False


def coplanar(B, first, tol=1e-4):
    """H3: the pairs of boxes (at least one of them the kit's) that have a face in the plane of a face of the other
    with the two faces overlapping. same = both face the same way (they flicker); back = back to back (still two
    faces in one plane, the README rule)."""
    same, back = [], []
    for qi in range(first, len(B)):
        q = B[qi]; Fq = _faces(q)
        for bi in range(len(B)):
            if bi == qi or (bi >= first and bi < qi): continue
            b = B[bi]
            if _gap(q['aabb'], b['aabb']) > 0.01: continue
            hit = None
            for F in Fq:
                for G in _faces(b):
                    dot = float(F[0] @ G[0])
                    if abs(abs(dot) - 1) > 1e-6: continue
                    if abs(F[1] - (G[1] if dot > 0 else -G[1])) > tol: continue
                    if _face_overlap(F, G, tol): hit = 'same' if dot > 0 else 'back'; break
                if hit: break
            if hit: (same if hit == 'same' else back).append((bi, qi))
    return same, back


def poke_through(B, first, names):
    """H3: an own box that runs through a kit box of the hat or the pack and stands out above its top (as the
    round-3 head cap through its brim). An eye part or a piece passing through a hole touches no kit box."""
    out = []
    for qi in range(first, len(B)):
        q = B[qi]['aabb']; nm = names[qi - first]
        if nm not in ('hat_dome', 'hat_brim', 'hat_ridge', 'pack'): continue
        for b in B[:first]:
            a = b['aabb']
            if b['role'] == 'detail': continue
            # it must run through the kit box over more than a hairline in plan (0.15 both ways): a box sunk SINK
            # into a flank (a saddlebag) is not run through by the flank
            if min(_ov(a[0], a[1], q[0], q[1]), _ov(a[2], a[3], q[2], q[3])) <= 0.15 or _ov(a[4], a[5], q[4], q[5]) <= 0.0: continue
            if a[5] > q[5] + 0.01: out.append((nm, b['key'], b['bone'], round(a[5] - q[5], 3)))
    return out


def _unplane(pieces, B, step=0.012, tries=6):
    """H3, the last word: a face of a kit piece that still lands in the plane of an overlapping face of another box
    (the animal's, or another kit piece's) moves out by `step` (the piece grows a hair), until no two faces share a
    plane. -> how many faces moved"""
    moved = 0
    for _ in range(tries):
        changed = False
        for i, p in enumerate(pieces):
            if tuple(p['rot']) != (0, 0, 0): continue
            q = _obb(p)
            others = B + [_obb(r) if tuple(r['rot']) == (0, 0, 0) else r['obb'] for j, r in enumerate(pieces) if j != i]
            for fi, Fq in enumerate(_faces(q)):
                hit = False
                for b in others:
                    if _gap(q['aabb'], b['aabb']) > 0.01: continue
                    for G in _faces(b):
                        dot = float(Fq[0] @ G[0])
                        if abs(abs(dot) - 1) > 1e-6 or abs(Fq[1] - (G[1] if dot > 0 else -G[1])) > 1e-4: continue
                        if _face_overlap(Fq, G): hit = True; break
                    if hit: break
                if hit:
                    ax, sg = fi // 2, (1 if fi % 2 else -1)
                    lo = [p['c'][k] - p['size'][k] / 2 for k in range(3)]; hi = [p['c'][k] + p['size'][k] / 2 for k in range(3)]
                    if sg > 0: hi[ax] += step
                    else: lo[ax] -= step
                    p['c'] = tuple((lo[k] + hi[k]) / 2 for k in range(3)); p['size'] = tuple(hi[k] - lo[k] for k in range(3))
                    q = _obb(p); moved += 1; changed = True
        if not changed: break
    return moved


def sights(own):
    """the sight lines of the bare animal, once: blockers = its body and glow boxes; targets = the eye parts (one group)
    and each ornament (one group each)"""
    blk = [b for b in own if b['role'] in ('body', 'glow')]
    orns = ornaments(own)
    return dict(own=blk, orns=orns, orn_names=[g['name'] for g in orns],
                eye=sight([[b for b in own if b['key'] in EYE_KEYS]], blk, CHECK_VIEWS, 10),
                orn=sight([g['members'] for g in orns], blk, CHECK_VIEWS, 8))


_PLAN = {}


def plan_kit(name):
    """the placement (the expensive part: sight lines and the hat search), once per animal and process"""
    if name in _PLAN: return _PLAN[name]
    A = load(name); B = boxes(A); scale, real = game_scale(name, A)
    ctx = dict(head=anchor(B, 'head'), back=anchor(B, 'back'), scale=scale)
    build = build_of(A, ctx, scale); P = params(build['compact'])
    S = sights(B); glow0 = set(A.glow)
    pieces, notes = [], {}
    for label, fn in (('hat', lambda: place_hat(B, ctx, P, glow0, A.palette, S)), ('neckerchief', lambda: place_neckerchief(B, ctx, P)),
                      ('pack', lambda: place_pack(B, ctx, P, S['orns']))):
        got, note = fn(); notes[label] = note
        for p in got: p['group'] = label
        pieces += got
    compact_out = [p['piece'] for p in pieces if build['compact'] and p['piece'] in COMPACT['leave_out']]
    pieces = [p for p in pieces if not (build['compact'] and p['piece'] in COMPACT['leave_out'])]
    for p in pieces:
        if tuple(p['rot']) != (0, 0, 0):      # a turned piece (the neck sleeve) as an oriented box, for _unplane
            ax = K._euler(p['rot']); h = tuple(s / 2 for s in p['size']); c = p['c']
            p['obb'] = dict(c=c, axes=ax, half=h, aabb=tuple(v for k in range(3) for v in (
                c[k] - sum(abs(ax[j][k]) * h[j] for j in range(3)), c[k] + sum(abs(ax[j][k]) * h[j] for j in range(3)))))
    moved = _unplane(pieces, B)
    cols, why = colours(A, ctx, B, pieces)
    _PLAN[name] = dict(pieces=pieces, notes=notes, cols=cols, why=why, build=build, compact_out=compact_out, ctx=ctx, S=S,
                       scale=scale, real=real, moved=moved)
    return _PLAN[name]


def wear(name, kit=True, min_game=None, measure=True):
    """The pipeline's Animal for `name`, with the Miner kit's boxes added when kit is True, and what was measured.
    min_game (off by default; the previews are rendered without it): leave out a detail piece whose longest side would
    be under this many studs in the game at the Normal tier (0.5 = the far end of the Play band)."""
    A = load(name); n0 = A.count(); qa0 = A.qa()
    scale, real = game_scale(name, A)
    info = dict(name=name, rarity=A.rarity, tier=A.tier, kit=kit, boxes_before=n0, tris_before=A.tris(), game_scale=round(scale, 4), real=real,
                size_design=A.size(), qa_before=qa0)
    if not kit: return A, info
    pl = plan_kit(name); cols = pl['cols']; ctx = pl['ctx']
    neon = {role: is_neon(R, A.rarity) for role, R in ROLES.items()}
    for role, R in ROLES.items():
        assert R['key'] not in A.palette, 'colour key %s is taken in %s' % (R['key'], name)
        if neon[role]: A.glows(**{R['key']: cols[role]})
        else:
            A.pal(**{R['key']: cols[role]})
            if not R['studded']: A.smooth(R['key'])
    pieces = [dict(p) for p in pl['pieces']]
    left_out = []
    if min_game:
        left_out = [p['piece'] for p in pieces if p['piece'] in DETAIL and max(p['size']) * scale < min_game]
        pieces = [p for p in pieces if not (p['piece'] in DETAIL and max(p['size']) * scale < min_game)]
    first = len(A.recs)
    for p in pieces: _emit(A, p, ROLES[p['role']]['key'])
    B2 = boxes(A)
    overlap = []                     # an eye part and a kit box may not share any space (round 3)
    for b in B2[:first]:
        if b['key'] not in EYE_KEYS: continue
        for q, p in zip(B2[first:], pieces):
            v = [_ov(b['aabb'][2 * k], b['aabb'][2 * k + 1], q['aabb'][2 * k], q['aabb'][2 * k + 1]) for k in range(3)]
            if min(v) > 1e-6:
                ev = math.prod(b['aabb'][2 * k + 1] - b['aabb'][2 * k] for k in range(3))
                overlap.append((p['piece'], b['key'], round(v[0] * v[1] * v[2] / ev, 3)))
    rows = []
    for p in pieces:
        s = sorted(p['size'], reverse=True)
        rows.append(dict(piece=p['piece'], group=p['group'], role=p['role'], key=ROLES[p['role']]['key'], colour=cols[p['role']], bone=p['bone'],
                         studded=ROLES[p['role']]['studded'], neon=neon[p['role']], rot=p['rot'],
                         c=tuple(round(v, 3) for v in p['c']), size=tuple(round(v, 3) for v in p['size']),
                         game=tuple(round(v * scale, 2) for v in p['size']), game_face=(round(s[0] * scale, 2), round(s[1] * scale, 2))))
    qa1 = A.qa()
    info.update(min_game=min_game, left_out=left_out, compact=pl['build'], compact_left_out=pl['compact_out'], boxes_added=A.count() - n0,
                tris_added=12 * (A.count() - n0), budget_boxes=BUDGET_BOXES, boxes_after=A.count(), tris_after=A.tris(), tier_budget=K.BUDGET[A.tier],
                colours=cols, colour_why=pl['why'], lens='%s (%s; Neon from %s)' % ('Neon' if neon['lens'] else 'SmoothPlastic', A.rarity, NEON_FROM),
                notes=pl['notes'], pieces=rows, qa_after=qa1, qa_new=[q for q in qa1 if q not in qa0], eye_overlap=overlap, faces_moved=pl['moved'],
                size_with_kit=A.size(),
                anchors=dict(head=(ctx['head']['key'], ctx['head']['bone'], tuple(round(v, 2) for v in ctx['head']['aabb'])),
                             back=(ctx['back']['key'], ctx['back']['bone'], tuple(round(v, 2) for v in ctx['back']['aabb']))))
    if measure and not min_game:
        info['measure'] = measure_all(A, first, [p['piece'] for p in pieces], scale, qa0, pl['S'])
    return A, info


def _ext(qs):
    return [min(q['aabb'][0] for q in qs), max(q['aabb'][1] for q in qs), min(q['aabb'][2] for q in qs),
            max(q['aabb'][3] for q in qs), min(q['aabb'][4] for q in qs), max(q['aabb'][5] for q in qs)]


def measure_all(A, first, names, scale, qa0=None, S=None):
    """H1-H7 and the budgets, measured on ANY version of the kit from its boxes alone (names = the kit piece of each kit
    box, in order): this round's kit here, round 3's through measure_before.py. Design studs unless named."""
    B = boxes(A); own, kitb = B[:first], B[first:]; eps = 1e-6
    if S is None: S = sights(own)
    e = anchor(own, 'head'); x0, x1, y0, y1, z0, z1 = e['aabb']; W = x1 - x0
    sel = lambda *ps: [q for q, nm in zip(kitb, names) if nm in ps]
    dome, brim, lamp, lens = sel('hat_dome'), sel('hat_brim'), sel('lamp'), sel('lamp_lens'); hat = sel(*HAT)
    M = dict(head_W=round(W, 3))
    # ---- H1 the hat family
    if dome:
        d = _ext(dome); DW = d[1] - d[0]
        M.update(DW=round(DW, 3), DW_W=round(DW / W, 3), depth=round(d[3] - d[2], 3))
        if brim:
            b = _ext(brim); big = max(brim, key=lambda q: (q['aabb'][1] - q['aabb'][0]) * (q['aabb'][3] - q['aabb'][2]))
            btop, bt = big['aabb'][5], min(q['aabb'][5] - q['aabb'][4] for q in brim)
            ov = dict(front=d[2] - b[2], back=b[3] - d[3], left=b[1] - d[1], right=d[0] - b[0])
        else:
            btop, bt, ov = z1, None, None
        rise = d[5] - btop
        M.update(rise=round(rise, 3), rise_DW=round(rise / DW, 3), brim_t=None if bt is None else round(bt, 3),
                 overhang=None if ov is None else {k: round(v, 3) for k, v in ov.items()},
                 peak_DW=None if ov is None else round(ov['front'] / DW, 3), brim_pieces=len(brim), dome_pieces=len(dome))
        M['H1a'] = DW >= 0.55 * W - eps and DW >= FLOOR['shape'] - eps
        M['H1b'] = rise >= 0.20 * DW - eps and rise >= FLOOR['shape'] - eps
        M['H1c'] = bool(ov) and min(ov['back'], ov['left'], ov['right']) >= FLOOR['shape'] - eps and ov['front'] >= 1.5 * FLOOR['shape'] - eps and bt >= 0.10 - eps
        if lamp and lens:
            l = _ext(lamp); lc = (l[0] + l[1]) / 2
            blk = S['own'] + [q for q, nm in zip(kitb, names) if nm not in ('lamp', 'lamp_lens')]
            ls = seen_share(lens, blk, LENS_VIEWS)
            M.update(lamp_off_centre=round(abs(lc - (d[0] + d[1]) / 2), 3), lamp_on_dome_front=l[2] < d[2] - eps and l[3] > d[2] - eps,
                     lens_seen_worst=(round(ls[0], 3), 'yaw %d pitch %d' % ls[1]))
            M['H1d'] = M['lamp_off_centre'] <= 0.01 and M['lamp_on_dome_front'] and ls[0] >= LIMIT['lens_seen'] - eps
        else:
            M['H1d'] = False
        dsn = seen_share(dome, S['own'], LENS_VIEWS)      # the look: how much of the dome the animal itself hides
        M['dome_seen_worst'] = (round(dsn[0], 3), 'yaw %d pitch %d' % dsn[1])
        fr = min(dome, key=lambda q: q['aabb'][2])['aabb']    # and whether its front is one whole band, full width
        M['dome_front_whole'] = fr[1] - fr[0] >= DW - 0.05 and fr[3] - fr[2] >= FLOOR['shape'] - 0.01
        M['H1look'] = M['dome_front_whole'] and dsn[0] >= LIMIT['dome_seen'] - eps
    else:
        M.update(H1a=False, H1b=False, H1c=False, H1d=False, H1look=False)
    glow = {b['key'] for b in own if b['role'] == 'glow'}
    feats = head_features(own, e, glow, z1, (N['hat_brim']['t'] + N['hat_dome']['h']) * N['hat_dome']['w'] * W)
    pierce = [g for g in feats if g['kind'] == 'pierce']
    through = sorted({(g['bone'], nm) for g in pierce for m in g['members'] for q, nm in zip(kitb, names)
                      if min(_ov(m['aabb'][2 * k], m['aabb'][2 * k + 1], q['aabb'][2 * k], q['aabb'][2 * k + 1]) for k in range(3)) > 0.005})
    M['pierce_into_kit'] = through; M['H1f'] = not through
    # ---- H2 colour: the hat's and the brim's colours against every own piece within NEAR of them
    for role, pcs in (('hat', dome), ('trim', brim + sel('hat_ridge'))):
        if not pcs: M['colour_' + role] = None; continue
        col = A.palette[ROLES[role]['key']]
        keys = {e['key']} | {b['key'] for b in own if any(_gap(b['aabb'], q['aabb']) <= NEAR for q in pcs)}
        dmin = min((_dist(col, A.palette[k]), k) for k in keys)
        M['colour_' + role] = dict(colour=col, nearest=dmin[1], dist=round(dmin[0], 3), hosts=len(keys))
    M['H2_colour'] = all(M['colour_' + r] is None or M['colour_' + r]['dist'] >= ROLES['hat']['min_change'] - eps for r in ('hat', 'trim'))
    # ---- H2 space and H7: each ornament, how much of it the whole kit hides from the cameras, and covers
    orn = []
    ho = hidden(S['orn'], kitb) if S['orn']['n'] else {}
    for gi, g in enumerate(S['orns']):
        bs = S['orn']['best'][gi]
        fr = max([(_share(h[gi], s[gi], bs), v) for v, (h, s) in ho.items() if v[0] in FRONT_YAWS], default=(0.0, None))
        bk = max([(_share(h[gi], s[gi], bs), v) for v, (h, s) in ho.items() if v[0] in BACK_YAWS], default=(0.0, None))
        strict = max([_share(h[gi], s[gi]) for v, (h, s) in ho.items()], default=0.0)
        orn.append(dict(name=g['name'], front=round(fr[0], 3), front_view=fr[1], back=round(bk[0], 3), back_view=bk[1], strict_worst=round(strict, 3),
                        covered=round(covered(g['members'], own, kitb), 3)))
    M['ornaments'] = orn
    M['orn_front_worst'] = max([(o['front'], o['name']) for o in orn], default=(0.0, None))
    M['orn_back_worst'] = max([(o['back'], o['name']) for o in orn], default=(0.0, None))
    M['H2_space'] = M['orn_front_worst'][0] <= TARGET['orn_front'] + eps and M['orn_back_worst'][0] <= TARGET['orn_back'] + eps
    gk = {}
    for b in own:
        if b['role'] == 'glow' and b['key'] not in EYE_KEYS: gk.setdefault(b['key'], []).append(b)
    M['glow_key_covered'] = {k: round(covered(v, own, kitb), 3) for k, v in gk.items()}
    M['covered_worst'] = max([(o['covered'], o['name']) for o in orn] + [(v, k) for k, v in M['glow_key_covered'].items()], default=(0.0, None))
    M['H7'] = M['covered_worst'][0] <= TARGET['body_cover'] + eps
    # ---- H3 shared planes and pieces through the kit
    same, back = coplanar(B, first)
    M['coplanar_same'] = len(same); M['coplanar_back'] = len(back)
    M['coplanar_pairs'] = [('%s %s' % (B[i]['key'], names[i - first] if i >= first else B[i]['bone']), names[j - first]) for i, j in same + back][:12]
    M['poke_through'] = poke_through(B, first, names)
    M['H3_count'] = len(same) + len(back) + len(M['poke_through']); M['H3'] = M['H3_count'] == 0
    # ---- H4 round-3 wins: F1 tips, F3 Mole build, F4 eyes, F5 lens
    hat_top = max(q['aabb'][5] for q in hat) if hat else z1
    M['tips'] = [dict(feature=g['bone'], tip=round(g['top'], 3), above_hat_game=round((g['top'] - hat_top) * scale, 3)) for g in pierce]
    M['F1'] = all(t['above_hat_game'] >= N['hat_dome']['show'] - 0.005 - eps for t in M['tips'])
    wd, ld, hd = A.size(); M['height_length'] = round(hd / ld, 3)
    he = hidden(S['eye'], brim)                      # F4 as worded: what the brim hides of the eyes
    M['eyes'] = {'yaw %d pitch %d' % v: (round(float(h[0]), 4), round(float(s[0]), 4), round(_share(h[0], s[0]), 3)) for v, (h, s) in he.items()}
    M['eye_worst'] = max([(_share(h[0], s[0]), 'yaw %d pitch %d' % v) for v, (h, s) in he.items()], default=(0.0, None))
    M['eye_worst'] = (round(M['eye_worst'][0], 3), M['eye_worst'][1])
    M['F4'] = M['eye_worst'][0] <= TARGET['eye'] + eps
    w_ = max([(_share(h[0], s[0]), 'yaw %d pitch %d' % v, round(float(h[0]), 4), round(float(s[0]), 4)) for v, (h, s) in he.items() if v[0] in FRONT_YAWS], default=(0.0, None, 0, 0))
    M['eye_worst_front'] = (round(w_[0], 3), w_[1])
    w_ = max([(_share(h[0], s[0]), 'yaw %d pitch %d' % v, round(float(h[0]), 4), round(float(s[0]), 4)) for v, (h, s) in he.items() if v[0] in BACK_YAWS], default=(0.0, None, 0, 0))
    M['eye_worst_back'] = (round(w_[0], 3), w_[1], 'hidden %s of %s design studs^2 seen' % (w_[2], w_[3]))
    hk = hidden(S['eye'], kitb)                      # and what the whole kit hides (reported, not the target)
    w_ = max([(_share(h[0], s[0]), 'yaw %d pitch %d' % v, round(float(h[0]), 4), round(float(s[0]), 4)) for v, (h, s) in hk.items()], default=(0.0, None, 0, 0))
    M['eye_worst_kit'] = (round(w_[0], 3), w_[1], 'hidden %s of %s seen' % (w_[2], w_[3]))
    neon_lens = ROLES['lens']['key'] in A.glow
    M['lens_neon'] = neon_lens; M['F5'] = neon_lens == (rarity_rank(A.rarity) >= rarity_rank(NEON_FROM))
    # ---- H5 one outfit
    M['outfit'] = dict(hat=bool(dome), neckerchief=bool(sel('collar')), pack=bool(sel('pack')))
    # ---- budgets
    M['boxes_added'] = len(kitb); M['tris_after'] = A.tris(); M['tier_budget'] = K.BUDGET[A.tier]
    M['qa_new'] = [q for q in A.qa() if qa0 is None or q not in qa0]
    M['budget'] = len(kitb) <= BUDGET_BOXES and A.tris() <= K.BUDGET[A.tier] and not M['qa_new']
    return M


def creature(name, kit=True):
    """The module dict studlib_dfa.py wants (NAME, PALETTE, BONES, build, PREVIEW ...) for one preview animal. The bare
    animal and the one with the kit are framed alike (the kit version's bounds), and no clip is rendered."""
    A, info = wear(name, kit, measure=False)
    F = A if kit else wear(name, True, measure=False)[0]
    x0, x1, y0, y1, z0, z1 = F.bounds(); ext = max(x1 - x0, y1 - y0, z1 - z0)
    m = A.module()
    m['NAME'] = name + ('_miner' if kit else '_plain')
    m['PREVIEW'] = dict(target=(0, (y0 + y1) / 2 * K.U, (z0 + z1) / 2 * K.U), ortho=(ext * 1.15 + 1.3) * K.U, pitch=16, shots=(), loop=None)
    m['MINER'] = dict(info=info, bounds=(x0, x1, y0, y1, z0, z1))
    return m


# ---------------------------------------------------------------------------------------------------------------
# the numbers: per H target and animal, round 3 (out/before_r3.json, measure_before.py) against this round
# ---------------------------------------------------------------------------------------------------------------
def _f(v, k='%.3f'):
    return 'n/a' if v is None else (k % v)


def _row_values(M, R, name):
    """one line of values per target from a measure_all dict M (and the render measures R) -> {target: (text, pass)}"""
    if M is None: return {}
    ov = M.get('overhang') or {}
    out = {
        'H1a': ('%s x W (DW %s of W %.2f)' % (_f(M.get('DW_W')), _f(M.get('DW'), '%.2f'), M['head_W']), M['H1a']),
        'H1b': ('%s x DW (rise %s)' % (_f(M.get('rise_DW')), _f(M.get('rise'), '%.2f')), M['H1b']),
        'H1c': ('front %s back %s left %s right %s, t %s' % (_f(ov.get('front'), '%.2f'), _f(ov.get('back'), '%.2f'), _f(ov.get('left'), '%.2f'),
                                                          _f(ov.get('right'), '%.2f'), _f(M.get('brim_t'), '%.2f')), M['H1c']),
        'H1d': ('off centre %s, on dome front %s, lens seen worst %s' % (_f(M.get('lamp_off_centre'), '%.2f'), M.get('lamp_on_dome_front'),
                                                                     M.get('lens_seen_worst')), M['H1d']),
        'H1f': ('%d piercing feature(s) into a kit box %s' % (len(M['pierce_into_kit']), M['pierce_into_kit'] or ''), M['H1f']),
        'H2c': ('hat %s %.3f from %s, brim %s %.3f from %s' % (
            (M['colour_hat'] or {}).get('colour'), (M['colour_hat'] or {}).get('dist', 0), (M['colour_hat'] or {}).get('nearest'),
            (M['colour_trim'] or {}).get('colour'), (M['colour_trim'] or {}).get('dist', 0), (M['colour_trim'] or {}).get('nearest')), M['H2_colour']),
        'H2s': ('front/3-4/side worst %.1f%% (%s), back worst %.1f%% (%s)' % (100 * M['orn_front_worst'][0], M['orn_front_worst'][1],
                                                                          100 * M['orn_back_worst'][0], M['orn_back_worst'][1]), M['H2_space']),
        'H3': ('%d = %d same-facing + %d back-to-back shared planes + %d poke-through %s' % (
            M['H3_count'], M['coplanar_same'], M['coplanar_back'], len(M['poke_through']), M['poke_through'][:3] or ''), M['H3']),
        'F1': ('; '.join('%s tip %.2f game studs above the hat' % (t['feature'], t['above_hat_game']) for t in M['tips']) or 'no piercing feature', M['F1']),
        'F4': ('brim: front/3-4/side worst %s; behind worst %s; whole kit (not the target): %s' % (
            M.get('eye_worst_front'), M.get('eye_worst_back'), M.get('eye_worst_kit')), M['F4']),
        'H1g': ('dome front one whole full-width band %s, dome seen worst %s' % (M.get('dome_front_whole'), M.get('dome_seen_worst')), M.get('H1look', False)),
        'F5': ('lens %s (rarity rule)' % ('Neon' if M['lens_neon'] else 'SmoothPlastic'), M['F5']),
        'H5': ('hat %s, neckerchief %s, pack %s' % (M['outfit']['hat'], M['outfit']['neckerchief'], M['outfit']['pack']),
               M['outfit']['hat'] and M['outfit']['neckerchief']),
        'H7': ('worst %.1f%% (%s)' % (100 * M['covered_worst'][0], M['covered_worst'][1]), M['H7']),
        'budget': ('+%d boxes, %d / %d triangles, new qa lines %s' % (M['boxes_added'], M['tris_after'], M['tier_budget'], M['qa_new'] or 'none'), M['budget']),
    }
    if name == 'Mole':
        ps = (R or {}).get('purple_q34')
        out['F3'] = ('purple share q34 %s (bare %s; strict hue/saturation rule %s, bare %s), height/length %.3f' % (
            _f(ps), _f((R or {}).get('purple_q34_bare')), _f((R or {}).get('purple_q34_strict')), _f((R or {}).get('purple_q34_bare_strict')), M['height_length']),
                     (ps is None or ps >= 0.45) and M['height_length'] <= 0.70)
    if R:
        out['H1r'] = ('hat at 80 studs %s px (%s x %s px bbox); 64 px silhouette peaks kit %s / bare %s' % (
            R.get('hat_px_80'), R.get('hat_w_80'), R.get('hat_h_80'), R.get('peaks_kit'), R.get('peaks_bare')), None)
    return out


LABELS = [
    ('H1a', 'H1 a) dome width (hole gaps count) >= 0.55 x head width and >= 0.25'),
    ('H1b', 'H1 b) dome rise above the brim top >= 0.20 x dome width and >= 0.25'),
    ('H1c', 'H1 c) brim overhang past the dome >= 0.25 sides/back, >= 0.375 front; thickness >= 0.10'),
    ('H1d', 'H1 d) lamp on the dome front, centred, lens seen >= 50 % from front and 3/4 (yaw 0, +-40, pitch 16-35)'),
    ('H1f', 'H1 f) piercing pieces pass through holes (none runs into a kit box)'),
    ('H1g', 'H1 look (added rule): the dome front is one whole full-width band and >= 50 % of the dome stays in sight past the animal (yaw 0, +-40, pitch 16-35)'),
    ('H1r', 'H1 look at plot distance (renders; not a pass/fail number)'),
    ('H2c', 'H2 colour: hat and brim >= 0.15 from every own piece within 0.5'),
    ('H2s', 'H2 space: kit hides <= 10 % of any ornament (yaw 0, +-40, +-60, +-90) and <= 25 % from behind (+-140, +-160), pitch 16-35'),
    ('H3', 'H3 shared planes and poke-through, every pair of boxes with a kit box (target 0)'),
    ('F1', 'H4 F1 every piercing tip >= 0.5 game studs above the hat top'),
    ('F3', 'H4 F3 Mole purple share in view_q34 >= 0.45, height/length <= 0.70'),
    ('F4', 'H4 F4 the brim hides <= 5 % of the visible eye area, every yaw incl. 140/160, pitch 16/25/30/35'),
    ('F5', 'H4 F5 lens Neon only from Rare'),
    ('H5', 'H5 one outfit: hat + neckerchief/collar (pack unless compact)'),
    ('H7', 'H7 no kit piece covers > 10 % of any ornament or glow key'),
    ('budget', 'budgets: <= 24 boxes, tier triangle budget, kit.Animal.qa adds no lines'),
]


def proportions(res):
    """H1 e): DW/W, rise/DW and peak/DW of each animal against the mean of the four (within +-25 %)"""
    out = {}
    for k in ('DW_W', 'rise_DW', 'peak_DW'):
        v = {n: M.get(k) for n, M in res.items() if M and M.get(k) is not None}
        if not v: out[k] = None; continue
        m = sum(v.values()) / len(v)
        out[k] = dict(mean=round(m, 3), values={n: round(x, 3) for n, x in v.items()}, worst=round(max(abs(x / m - 1) for x in v.values()), 3))
    out['pass'] = all(o is not None and o['worst'] <= 0.25 for o in out.values() if isinstance(o, dict) or o is None)
    return out


if __name__ == '__main__':
    import json
    names = sys.argv[1:] or ['Fox', 'Mole', 'TRex', 'Bunny']
    res = {n: wear(n)[1] for n in names}
    lod = {n: wear(n, min_game=0.5, measure=False)[1] for n in names}
    os.makedirs(os.path.join(HERE, 'out'), exist_ok=True)
    json.dump(res, open(os.path.join(HERE, 'out', 'miner_kit_numbers.json'), 'w'), indent=1, default=str)
    lines = ['Miner kit: boxes added per animal (12 triangles each), budget %d boxes = %d triangles' % (BUDGET_BOXES, 12 * BUDGET_BOXES),
             'kit as data: hat 5 + neckerchief 3 + pack 8 = %d boxes (holes split the dome and the brim; two saddlebags are 2 x 6); a COMPACT animal leaves out %s'
             % (sum(p['count'] for p in PIECES), ', '.join(COMPACT['leave_out'])), '']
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
    before = {}; rend = {}
    pb = os.path.join(HERE, 'out', 'before_r3.json'); pr = os.path.join(HERE, 'out', 'render_measures.json')
    if os.path.exists(pb): before = json.load(open(pb))
    if os.path.exists(pr): rend = json.load(open(pr))
    after = {n: i['measure'] for n, i in res.items()}
    rep.append('=' * 118)
    rep.append('ROUND 4 MEASUREMENTS, per H target and animal: BEFORE = round 3 (%s), AFTER = this round. [ok] / [NO] = target met.'
               % ('out/before_r3.json, measure_before.py: the same measures run on the round-3 kit' if before else 'not measured: run measure_before.py'))
    rep.append('Render numbers (out/render_measures.json, measure_renders.py): %s' % ('present' if rend else 'not measured yet'))
    rep.append('=' * 118)
    for tid, label in LABELS:
        rep.append(label)
        for n in names:
            bv = _row_values(before.get(n), rend.get('before', {}).get(n), n).get(tid)
            av = _row_values(after.get(n), rend.get('after', {}).get(n), n).get(tid)
            if bv is None and av is None: continue
            tag = lambda v: '' if v is None or v[1] is None else ('[ok] ' if v[1] else '[NO] ')
            rep.append('   %-5s before: %s%s' % (n, tag(bv), bv[0] if bv else 'not measured'))
            rep.append('   %-5s after:  %s%s' % ('', tag(av), av[0] if av else 'not measured'))
    for tag_, src in (('before', before), ('after', after)):
        pp = proportions({n: src.get(n) for n in names}) if src else None
        if pp: rep.append('H1 e) proportions %s: %s' % (tag_, '; '.join('%s mean %.3f worst %+.0f%% %s' % (k, v['mean'], 100 * v['worst'], v['values'])
                                                                       for k, v in pp.items() if isinstance(v, dict)) + ' -> %s' % ('[ok]' if pp['pass'] else '[NO]')))
    rep.append('')
    for n, i in res.items():
        M = i['measure']
        rep.append('%-5s game scale %.3f (%s) | eye parts sharing space with a kit box: %s | faces moved out of a shared plane: %d'
                   % (n, i['game_scale'], i['real'], i['eye_overlap'] or 'none', i['faces_moved']))
        rep.append('      colours: %s' % i['colour_why'])
        h = i['notes']['hat']
        rep.append('      hat: %s; size %s depth %s place %s; DW %.2f rise %.2f depth %.2f peak %.2f side %.2f back %.2f brim t %.2f holes %.0f%% ridge %s; tried %d, failed %s'
                   % ('passed every check' if h.get('passed') else 'NO hat passed every check: the least bad one, the clash reported', h.get('size'), h.get('depth_share'),
                      h.get('place'), h.get('DW', 0), h.get('rise', 0), h.get('depth', 0), h.get('peak', 0), h.get('side', 0), h.get('back', 0), h.get('brim_t', 0),
                      100 * h.get('holes', 0), h.get('ridge'), h.get('tried', 0), h.get('fails')))
        rep.append('      hat checks at placement: %s' % h.get('checks'))
        if not h.get('passed'):     # a true conflict: what the kept hat gives up (the task: the hard-hat look first)
            c = h.get('checks') or {}
            gave = ['eyes from behind %.0f%% (%s)' % (100 * c['eye'][0], c['eye'][1])] if c.get('eye') and c['eye'][0] > LIMIT['eye'] else []
            gave += ['%s %s %.0f%% (%s)' % (o[0], side, 100 * o[k][0], o[k][1]) for o in c.get('orn', []) for k, side, lim in ((1, 'front', LIMIT['orn_front']), (2, 'behind', LIMIT['orn_back'])) if o[k][0] > lim]
            gave += ['lens seen %.2f' % c['lens'][0]] if c.get('lens') and c['lens'][0] < LIMIT['lens_seen'] else []
            rep.append('      CONFLICT: look kept = %s; the kept hat gives up: %s' % (h.get('look'), '; '.join(gave) or 'nothing measured'))
        rep.append('      neckerchief: %s' % i['notes']['neckerchief'])
        rep.append('      pack: %s' % i['notes']['pack'])
        for o in M['ornaments']: rep.append('      ornament %s' % o)
        for k, v in M['eyes'].items(): rep.append('      eyes, %s : hidden %s seen %s share %s' % ((k,) + tuple(v)))
        for p in i['pieces']:
            rep.append('      %-14s %-6s %-5s size %-24s game %-20s %s%s' % (p['piece'], p['role'], p['bone'], p['size'], p['game'], 'studs' if p['studded'] else 'smooth', ' NEON' if p['neon'] else ''))
    open(os.path.join(HERE, 'out', 'numbers_print.txt'), 'w', encoding='utf8', newline='\n').write('\n'.join(rep) + '\n')
    print('\n'.join(rep))
