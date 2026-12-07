"""Dig for Animals: playbook test shovel "Carrot Digger" (Help05, Uncommon). Not part of any set.
Slim look (pole 0.20), wound grip, guard-plate collar with a rabbit emblem, carrot blade.
Mesh names start with Help05_ so it can never be taken for the approved Long set.
"""
import long_parts as P
import shovel_kit as K
from shovel_kit import curve2

K.OUTLINE = 0.055
PR = 0.20


def new(tier, key, name, rarity, outline, luck, price):
    s = P.new(tier, key, name, rarity, outline, luck, price)
    s.id = f"Help{tier:02d}"
    s.symmetric = False
    return s


def ring(s, z, h, col, r=PR + 0.05):
    s.tube([(0, 0, z - h / 2), (0, 0, z + h / 2)], r, col, n=8)


def guard(w, z0, z1):
    h = z1 - z0
    return P.outline_of([(0, z1), (PR + 0.06, z1)] + curve2([(w * 0.42, z1 - h * 0.12), (w * 0.5, z0 + h * 0.38), (w * 0.34, z0 + h * 0.08), (0, z0)], 2))


def t05():
    s = new(5, "CarrotDigger", "Carrot Digger", "Uncommon", "#3A1A08", 1.6, 2500)
    orange, oranged, green, wood = "#F07F22", "#B8501A", "#4FA83D", "#B9783E"
    dish = P.dished(0.14)
    # carrot: broad shoulders, long taper to a single tip
    half = [(0, 2.1), (0.4, 2.1)] + curve2([(0.66, 2.0), (0.72, 1.7), (0.6, 1.1), (0.34, 0.5), (0.12, 0.12), (0, 0)], 3)
    face = s.blade(P.outline_of(half), 0.22, orange, bevel=0.07, front=dish, back=dish, centre=(0, 1.05))
    with P.details(s):
        for z, r in ((1.55, 0.3), (1.05, 0.24), (0.6, 0.16)):  # carrot growth ridges, wide flat hexes
            s.decal(P.ngon((0.0, z), r, 6, start=0, sx=1.0), oranged, face, proud=0.025, bevel=0.0, name="ridge")
            s.decal(P.ngon((0.0, z), r, 6, start=0, sx=1.0), oranged, face, proud=0.025, bevel=0.0, back=True, name="back ridge")
    plate = s.blade(guard(1.1, 1.72, 2.62), 2 * PR + 0.12, green, bevel=0.07, centre=(0, 2.1))
    s.seat(plate, face, "guard")
    with P.details(s):
        for sx in (-1, 1):  # rabbit ears and head, orange on the green leaf plate
            s.stud(plate, sx * 0.17, 2.3, (0.11, 0.07, 0.3), orange, u=6, v=3, name="ear")
            s.stud(plate, sx * 0.17, 2.3, (0.11, 0.07, 0.3), orange, u=6, v=3, back=True, name="back ear")
        s.stud(plate, 0, 1.98, (0.3, 0.07, 0.22), orange, u=8, v=3, name="head")
        s.stud(plate, 0, 1.98, (0.3, 0.07, 0.22), orange, u=8, v=3, back=True, name="back head")
    P.shaft(s, 2.4, 6.3, wood, r=PR)
    ring(s, 2.72, 0.1, green)
    with P.details(s):
        P.wound(s, 3.15, 4.35, green, pole=PR, turns=4)
    ring(s, 4.4, 0.1, green)
    s.tube([(0, 0, 6.24), (0, 0, 6.36), (0, 0, 6.5), (0, 0, 6.6)], [PR + 0.03, PR + 0.06, PR + 0.05, 0.07], oranged, n=8)
    return s


DESIGNS = [t05]
