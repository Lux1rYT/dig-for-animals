"""Dig for Animals: lab shovels that test the upgraded model playbook (2026-12-05). Not part of any set.

Lab01 is the slim sample's Rusty Spade rebuilt by the research's held-tool rules:
- pole radius 0.20 (the slim sample's 0.17 was under the tested 0.18 to 0.23)
- the grip wrap is one cylinder whose radius follows a spiral (long_parts.wound), not a cord tube round the pole
- the collar is an extruded, bevelled outline (a guard plate), not a ball or cone
- one emblem at the head joint: the shield-shaped guard plate itself, 1.0 studs wide (2.5 pole diameters), with one
  light rivet on dark steel as its mark (the strongest spot in grey)
- rings at least 0.15 tall and the rag's hanging end 0.2 thick (Character band: smaller never shows in the hand)
A Common: its end is a plain iron cap. From Uncommon up the end ornament carries the theme (outline and colour).
Mesh names start with Lab01_, so an import can never be taken for the approved Long01_ ... set.
"""
import long_parts as P
import shovel_kit as K
from shovel_kit import curve2

K.OUTLINE = 0.055

PR = 0.20  # pole radius


def new(tier, key, name, rarity, outline, luck, price):
    s = P.new(tier, key, name, rarity, outline, luck, price)
    s.id = f"Lab{tier:02d}"
    s.symmetric = False  # a wound grip is never mirror-symmetric
    return s


def ring(s, z, h, col, r=PR + 0.05):
    s.tube([(0, 0, z - h / 2), (0, 0, z + h / 2)], r, col, n=8)


def guard(w, z0, z1):
    """Collar outline: a shield that is widest a third of the way up and narrows to the pole."""
    h = z1 - z0
    return P.outline_of([(0, z1), (PR + 0.06, z1)] + curve2([(w * 0.42, z1 - h * 0.12), (w * 0.5, z0 + h * 0.38), (w * 0.34, z0 + h * 0.08), (0, z0)], 2))


def t01():
    s = new(1, "RustySpade", "Rusty Spade", "Common", "#2B1A10", 1, 0)
    rust, rustd, steel, steeld, light, wood, leather, rope, cloth, clothd = (
        "#C96A3B", "#9C4A2A", "#8A8D94", "#62666E", "#D8DBE0", "#B9783E", "#6B3A1F", "#D9B77A", "#4A86D6", "#3566AE")
    dish = P.dished(0.16)
    half = [(0, 2.05), (0.44, 2.05)] + curve2([(0.7, 1.98), (0.78, 1.7), (0.77, 1.1), (0.6, 0.55), (0.3, 0.14), (0, 0)], 3)
    face = s.blade(P.outline_of(half), 0.22, rust, bevel=0.07, front=dish, back=dish, centre=(0, 1.05))
    with P.details(s):
        for (x, z), r in (((0.36, 1.25), 0.17), ((-0.32, 0.66), 0.13)):
            s.decal(P.ngon((x, z), r, 6, start=20), rustd, face, proud=0.025, bevel=0.0, name="blotch")
        s.decal(P.ngon((-0.34, 1.1), 0.17, 6, start=20), rustd, face, proud=0.025, bevel=0.0, back=True, name="back blotch")
    # the collar: a steel guard plate over the joint, thicker than the pole, with the emblem (one big rivet) on it
    plate = s.blade(guard(1.0, 1.72, 2.62), 2 * PR + 0.12, steeld, bevel=0.07, centre=(0, 2.1))
    s.seat(plate, face, "guard")
    with P.details(s):
        s.stud(plate, 0, 2.08, (0.26, 0.08, 0.26), light, u=8, v=3, name="rivet")
        s.stud(plate, 0, 2.08, (0.26, 0.08, 0.26), light, u=8, v=3, back=True, name="back rivet")
    P.shaft(s, 2.4, 6.3, wood, r=PR)
    ring(s, 2.74, 0.16, rope)
    ring(s, 3.06, 0.16, steeld)
    with P.details(s):
        P.wound(s, 3.15, 4.35, leather, pole=PR, turns=4)  # the leather grip
    ring(s, 4.44, 0.16, steeld)
    ring(s, 5.32, 0.18, cloth)  # a blue rag tied near the top, one end hanging
    s.plate([(0.16, 5.42), (0.38, 5.36), (0.46, 4.95), (0.27, 4.9)], 0.2, clothd, bevel=0.03)
    s.tube([(0, 0, 6.24), (0, 0, 6.36), (0, 0, 6.5), (0, 0, 6.6)], [PR + 0.03, PR + 0.06, PR + 0.05, 0.07], steel, n=8)  # iron end cap
    return s


DESIGNS = [t01]
