"""Dig for Animals: playbook test shovel "Acorn Spade" (Help06, Uncommon). Not part of any set.
Slim look (pole 0.20), wound grip, acorn-cap guard plate emblem at the head joint, acorn-nut blade, acorn end ornament.
Mesh names start with Help06_ so it can never be taken for the approved Long set.
"""
import long_parts as P
import shovel_kit as K
from shovel_kit import curve2

K.OUTLINE = 0.055

PR = 0.20  # pole radius


def new(tier, key, name, rarity, outline, luck, price):
    s = P.new(tier, key, name, rarity, outline, luck, price)
    s.id = f"Help{tier:02d}"
    s.symmetric = False
    return s


def ring(s, z, h, col, r=PR + 0.05):
    s.tube([(0, 0, z - h / 2), (0, 0, z + h / 2)], r, col, n=8)


def cap(w, z0, z1):
    """Acorn cap outline: flat wide base, domed top narrowing to the pole."""
    h = z1 - z0
    return P.outline_of([(0, z1), (PR + 0.06, z1)] + curve2([(w * 0.34, z1 - h * 0.12), (w * 0.5, z0 + h * 0.5), (w * 0.5, z0)], 2))


def t06():
    s = new(6, "AcornSpade", "Acorn Spade", "Uncommon", "#2B1A10", 1.6, 2500)
    nut, nutd, brown, browns, cream, wood, leather = (
        "#D8963F", "#B06F26", "#6B4423", "#4A2E16", "#F4E3B8", "#A8703A", "#5A3A22")
    dish = P.dished(0.12)
    half = [(0, 2.1), (0.4, 2.1)] + curve2([(0.72, 1.98), (0.82, 1.5), (0.7, 0.9), (0.36, 0.38), (0, 0)], 3)
    face = s.blade(P.outline_of(half), 0.22, nut, bevel=0.07, front=dish, back=dish, centre=(0, 1.05))
    with P.details(s):
        s.decal(P.ngon((0.3, 1.0), 0.2, 6, start=20), nutd, face, proud=0.025, bevel=0.0, name="shade")
        s.decal(P.ngon((-0.3, 1.0), 0.2, 6, start=20), nutd, face, proud=0.025, bevel=0.0, back=True, name="back shade")
    plate = s.blade(cap(1.1, 1.72, 2.62), 2 * PR + 0.12, brown, bevel=0.07, centre=(0, 2.1))
    s.seat(plate, face, "cap")
    with P.details(s):
        for x, z in ((-0.3, 2.0), (0, 2.12), (0.3, 2.0)):
            s.stud(plate, x, z, (0.2, 0.08, 0.2), cream, u=6, v=3, name="scale")
            s.stud(plate, x, z, (0.2, 0.08, 0.2), cream, u=6, v=3, back=True, name="back scale")
    P.shaft(s, 2.4, 6.2, wood, r=PR)
    ring(s, 2.8, 0.16, browns)
    with P.details(s):
        P.wound(s, 3.15, 4.35, leather, pole=PR, turns=4)
    ring(s, 4.44, 0.16, browns)
    # end ornament: a small acorn (nut, cap, stem), 0.4 tall, seen from behind
    s.tube([(0, 0, 6.15), (0, 0, 6.25), (0, 0, 6.4), (0, 0, 6.5)], [PR + 0.06, PR + 0.17, PR + 0.12, 0.05], nut, n=8)
    s.tube([(0, 0, 6.36), (0, 0, 6.46), (0, 0, 6.56), (0, 0, 6.66)], [PR + 0.2, PR + 0.2, PR + 0.1, 0.07], brown, n=8)
    return s


DESIGNS = [t06]
