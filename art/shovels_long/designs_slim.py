"""Dig for Animals: shovels in the slim look, after Max's spear reference (TikTok, 2026-12-02). A sample of three,
one low, one middle and one top tier, for Max's look check before any more are made.

What the reference shows, turned into rules for shovels (the reference is direction only: none of its spears is
copied, and every shovel keeps its own animal):
- a slim, long pole (radius 0.17, the approved set's is 0.27), cut into sections by bands, with a spiral wrap where
  the hand closes
- one strong themed head, the blade, centred, ending in a clear point, about a third of the length
- a collar on top of the blade that is wider than the pole (leaves, a crown ...): the shoulder of the silhouette
- a small ornament at the far end of the pole instead of the chunky D or T grip: what is seen from behind
- the rarer, the more of it: a common is wood, rope and iron; an epic has a themed pole and collar; the top tiers
  have a spiral the whole length, a jewel on the end and pieces floating round the collar. No effects (Max: VFX
  later). Glow only from Rare up.
Mesh names start with Slim01_ ..., so a later import can never be taken for the approved Long01_ ... set.
"""
import math

import long_parts as P
import shovel_kit as K
from shovel_kit import curve2, move, rot, scaled

K.OUTLINE = 0.055  # the low end of the approved 0.055 to 0.06: on a slimmer pole the same line looks heavier

SR = 0.17  # pole radius


def new(tier, key, name, rarity, outline, luck, price):
    s = P.new(tier, key, name, rarity, outline, luck, price)
    s.id = f"Slim{tier:02d}"
    s.symmetric = False  # a spiral wrap is never mirror-symmetric
    return s


def pole(s, z0, z1, col, r=SR):
    """The pole: a little thicker at the blade end."""
    s.tube([(0, 0, z0), (0, 0, z1)], [r * 1.06, r * 0.94], col, n=8)
    return z1


def collar(s, z, col, t, r=0.3, h=0.45):
    """Grows out of the blade's top edge (at z, the blade t thick) like a fillet and narrows to the pole."""
    s.tube([(0, 0, z - 0.22), (0, 0, z + 0.02), (0, 0, z + 0.16), (0, 0, z + h)], [t / 2 + 0.02, r * 0.9, r, SR + 0.03], col, n=10)
    return z + h


def ring(s, z, h, col, r=SR + 0.05):
    s.tube([(0, 0, z - h / 2), (0, 0, z + h / 2)], r, col, n=8)


def node(s, z, col, r=SR + 0.045):
    """A bulge round the pole (a bamboo joint, a knot)."""
    s.tube([(0, 0, z - 0.06), (0, 0, z), (0, 0, z + 0.06)], [SR + 0.01, r, SR + 0.01], col, n=8)


def spiral(s, z0, z1, turns, col, start=0.0, r=0.045, R=SR + 0.015, per_turn=7, n=4):
    """A cord wound round the pole, half sunk into it. No outline shell (it adds no line to the silhouette)."""
    pts = P.helix(z0, z1, turns, R, start, steps=max(4, round(turns * per_turn)))
    with P.details(s):
        s.tube(pts, r, col, n=n)


def leaf(L, w):
    return P.outline_of([(0, L), (w * 0.5, L * 0.84), (w, L * 0.45), (w * 0.7, L * 0.12), (0, 0)])


def t01():
    s = new(1, "RustySpade", "Rusty Spade", "Common", "#2B1A10", 1, 0)
    rust, rustd, steel, steeld, wood, woodd, leather, rope, cloth, clothd = (
        "#C96A3B", "#9C4A2A", "#8A8D94", "#62666E", "#B9783E", "#8A5229", "#6B3A1F", "#D9B77A", "#4A86D6", "#3566AE")
    # the starter, like a reference common: wood, rope, leather and iron, nothing themed but the blue rag
    dish = P.dished(0.16)
    half = [(0, 2.05), (0.44, 2.05)] + curve2([(0.7, 1.98), (0.78, 1.7), (0.77, 1.1), (0.6, 0.55), (0.3, 0.14), (0, 0)], 3)
    face = s.blade(P.outline_of(half), 0.22, rust, bevel=0.07, front=dish, back=dish, centre=(0, 1.05))
    with P.details(s):
        for (x, z), r in (((0.36, 1.25), 0.17), ((-0.32, 0.66), 0.13)):  # rust blotches
            s.decal(P.ngon((x, z), r, 6, start=20), rustd, face, proud=0.025, bevel=0.0, name="blotch")
        s.decal(P.ngon((-0.34, 1.1), 0.17, 6, start=20), rustd, face, proud=0.025, bevel=0.0, back=True, name="back blotch")
    P.socket(s, 2.25, 1.15, steel, r=0.2, y=-0.13)  # the iron ridge down the front
    P.socket(s, 2.25, 1.45, steel, r=0.18, y=0.13)  # and the back
    collar(s, 2.05, steel, t=0.22, r=0.27, h=0.42)
    for i, z in enumerate((2.55, 2.65, 2.75)):  # rope binding over the collar
        ring(s, z, 0.09, rope, r=SR + 0.045)
    pole(s, 2.4, 6.3, wood)
    ring(s, 3.12, 0.1, steeld)
    spiral(s, 3.2, 4.35, 4, leather)  # the leather grip, wound
    ring(s, 4.42, 0.1, steeld)
    ring(s, 5.3, 0.1, cloth)  # a blue rag tied near the top, one end hanging
    ring(s, 5.4, 0.1, clothd)
    s.plate([(0.15, 5.42), (0.27, 5.38), (0.36, 4.98), (0.26, 4.93)], 0.05, cloth, bevel=0.0)
    s.tube([(0, 0, 6.24), (0, 0, 6.36), (0, 0, 6.5), (0, 0, 6.6)], [SR + 0.03, SR + 0.06, SR + 0.05, 0.07], steel, n=8)  # iron end cap
    return s


def t13():
    s = new(13, "PandaBamboo", "Panda Bamboo", "Epic", "#1A1A1E", 3.4, 350000)
    white, black, pink, bamboo, bambood, shoot, leafc, leafd = "#FAFAF5", "#2A2A30", "#FF9DB5", "#7CC242", "#5DA22E", "#B5E36A", "#4FA83A", "#3C8A2C"
    # the panda's face is the blade (ears out of the outline); the pole is bamboo with joints, a black and white grip;
    # bamboo leaves fan out of the collar, a bamboo shoot is the end ornament
    dish = P.dished(0.08)
    half = [(0, 2.1), (0.42, 2.1)] + curve2([(0.7, 1.98), (0.8, 1.55), (0.75, 0.96), (0.5, 0.42), (0.22, 0.1), (0, 0)], 3)
    out = P.outline_of(half)
    face = s.blade(out, 0.24, white, bevel=0.08, front=dish, back=dish, centre=(0, 1.1))
    for sd in (-1, 1):
        s.seat(s.blade(P.ngon((sd * 0.6, 2.02), 0.22, 10), 0.18, black, bevel=0.05, y=0.03, centre=(sd * 0.6, 2.02)), face, "ear")
    with P.details(s):
        for sd in (-1, 1):
            t = math.radians(sd * -35)
            pts = [(sd * 0.3 + 0.16 * math.cos(a) * math.cos(t) - 0.12 * math.sin(a) * math.sin(t),
                    1.32 + 0.16 * math.cos(a) * math.sin(t) + 0.12 * math.sin(a) * math.cos(t)) for a in (2 * math.pi * i / 12 for i in range(12))]
            patch = s.decal(pts, black, face, proud=0.035, bevel=0.0, name="eye patch")
            eye = s.stud(face, sd * 0.3, 1.36, (0.065, 0.045, 0.065), white, u=8, v=4, lift=0.035, name="eye", on=patch)
            s.stud(face, sd * 0.3, 1.36, (0.037, 0.03, 0.037), black, u=6, v=4, lift=0.075, name="pupil", on=eye)
            s.stud(face, sd * 0.5, 0.92, (0.1, 0.04, 0.07), pink, u=6, v=4, name="cheek")
        s.stud(face, 0, 1.02, (0.12, 0.055, 0.085), black, u=8, v=4, name="nose")
        s.rib(face, [(-0.13, 0.82), (-0.05, 0.77), (0, 0.82), (0.05, 0.77), (0.13, 0.82)], 0.028, black, name="mouth")
        s.rib(face, [(0, 0.45), (0, 1.15), (0.04, 1.55)], (0.045, 0.03), bambood, back=True, name="stem", k=2)  # the back: a bamboo stem on black shoulders
        shoulders = K.decollinear(K.dedupe(P.clip_band(scaled(out, 0.92, about=(0, 1.1)), 1.62, 2.0)))
        s.decal(shoulders, black, face, proud=0.03, bevel=0.0, back=True, name="black shoulders")
    collar(s, 2.1, black, t=0.24, r=0.28, h=0.42)
    for sd in (-1, 1):  # four bamboo leaves fan out of the collar: the shoulder of the silhouette
        for ang, L, w, col, y in ((22, 0.82, 0.12, leafc, -0.03), (50, 0.66, 0.11, leafd, 0.03)):
            s.plate(leaf(L, w), 0.05, col, bevel=0.0, y=y, mat=move(sd * 0.1, 0, 2.3) @ rot("Y", sd * ang))
    pole(s, 2.45, 6.28, bamboo)
    for z in (2.98, 4.68, 5.48):  # bamboo joints
        node(s, z, bambood)
    s.tube([(0, 0, 3.18), (0, 0, 4.38)], SR + 0.025, white, n=8)  # the grip: a white sleeve with a black cord
    spiral(s, 3.2, 4.36, 4, black, R=SR + 0.03, r=0.045, per_turn=6)
    for z in (3.16, 4.4):
        ring(s, z, 0.07, black, r=SR + 0.05)
    s.tube([(0, 0, 6.2), (0, 0, 6.36), (0, 0, 6.66), (0, 0, 6.92)], [SR + 0.02, SR + 0.03, 0.1, 0.0], shoot, n=8)  # the shoot
    for sd in (-1, 1):
        s.plate(leaf(0.42, 0.08), 0.04, leafc, bevel=0.0, mat=move(sd * 0.08, 0, 6.38) @ rot("Y", sd * 48))
    return s


def t24():
    s = new(24, "WildCrown", "Wild Crown", "Secret", "#1F1230", 10, 2000000000)
    gold, goldd, velvet, velvetd, pearl, jewel, jeweld = "#F4C534", "#C9951B", "#8A4FD8", "#5B2FA0", "#FFF2DE", "#FF5FC8", "#C2309A"
    rainbow = ["#FF7A9E", "#FFE95E", "#6CC4FF"]
    # the top tier: a pearl blade in gold with a neon paw and a jewel, a crown on the collar (a purple gap keeps it
    # apart from the gold rim), a gold cord the whole length of the purple pole, a big jewel on the end, three small
    # gems floating round the crown
    half = [(0, 2.2), (0.44, 2.2)] + curve2([(0.72, 2.12), (0.84, 1.85), (0.84, 1.4), (0.66, 0.82), (0.36, 0.3), (0.12, 0.06), (0, 0)], 3)
    rim = P.outline_of(half)
    blade = s.blade(rim, 0.24, gold, bevel=0.08, centre=(0, 1.2))  # flat, so the pearl face lies flush
    inner = scaled(rim, 0.84, about=(0, 1.2))
    lift = 0.03

    def over(x, z):  # the pearl face's front surface
        return blade(x, z) - lift

    over.back = lambda x, z: blade.back(x, z) + lift
    cz = 1.08
    toes = ((-0.27, cz + 0.19), (-0.1, cz + 0.33), (0.1, cz + 0.33), (0.27, cz + 0.19))
    with P.details(s):
        front = s.decal(inner, pearl, blade, proud=lift, sink=0.02, bevel=0.0, name="pearl face")
        back = s.decal(inner, pearl, blade, proud=lift, sink=0.02, bevel=0.0, back=True, name="back pearl face")
        s.stud(over, 0, cz - 0.1, (0.27, 0.06, 0.21), velvet, cls="Glow", u=8, v=4, lift=0.01, name="paw", on=front)  # in light on the front
        for x, z in toes:
            s.stud(over, x, z, (0.09, 0.05, 0.11), velvet, cls="Glow", u=6, v=4, lift=0.01, name="toe", on=front)
        s.stud(over, 0, 1.74, (0.13, 0.07, 0.16), jewel, cls="Glow2", u=6, v=4, lift=0.01, name="jewel", on=front)
        s.decal(P.ngon((0, cz - 0.1), 0.2, 10, sx=1.3), gold, over, proud=0.03, bevel=0.0, back=True, name="back paw", on=back)  # flat gold on the back
        for x, z in toes:
            s.decal(P.ngon((x, z), 0.1, 8, sx=0.85), gold, over, proud=0.03, bevel=0.0, back=True, name="back toe", on=back)
    collar(s, 2.2, velvet, t=0.24, r=0.26, h=0.5)  # purple between the gold rim and the gold crown, so the two stay apart
    cz2 = 2.62  # the crown: a band with six points opening upward, jewels and gold balls on the tips
    s.ring((0, 0, cz2), 0.22, 0.07, goldd, axis="Z", n=6, m=10)
    for k in range(6):
        a = math.radians(30 + 60 * k)
        tip = (0.56 * math.cos(a), 0.56 * math.sin(a), cz2 + 0.54)
        s.tube([(0.2 * math.cos(a), 0.2 * math.sin(a), cz2 - 0.02), tip], [0.09, 0.03], gold, n=6)
        s.ball(tip, 0.08, jewel if k % 2 else gold, cls="Glow2" if k % 2 else "Body", u=6, v=4)
    pole(s, 2.6, 6.22, velvet)
    for z in (3.3, 4.42, 5.72):
        ring(s, z, 0.1, gold)
    spiral(s, 2.75, 6.15, 6, gold, R=SR + 0.01, r=0.04, per_turn=6)
    s.tube([(0, 0, 6.16), (0, 0, 6.3), (0, 0, 6.44), (0, 0, 6.5)], [SR + 0.03, 0.2, 0.25, 0.22], gold, n=8)  # the cup
    # the end jewel: a cut gem, wide and short (a long point read as a pencil tip), its lower point sunk in the cup
    s.crystal((0, 0, 6.56), (0, 0, 7.02), 0.27, [jewel, jeweld, velvet], cls="Gem", sides=6, shoulder=0.22, base_r=0.85, back=0.2)
    for k in range(4):  # prongs holding the jewel
        a = math.radians(45 + 90 * k)
        s.tube([(0.2 * math.cos(a), 0.2 * math.sin(a), 6.42), (0.25 * math.cos(a), 0.25 * math.sin(a), 6.64)], [0.045, 0.025], goldd, n=5)
    for k, col in enumerate(rainbow):  # floating round the crown (the game turns Float pieces round the pole)
        a = math.radians(90 + 120 * k)
        s.ball((0.86 * math.cos(a), 0.86 * math.sin(a), 2.9), (0.13, 0.13, 0.2), col, cls="FloatGem", u=4, v=2)
    return s


DESIGNS = [t01, t13, t24]
