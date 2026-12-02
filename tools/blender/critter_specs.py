"""Dig for Animals: the 29 animals as creature specs (original designs; soft cartoon, decision Q14).

Each function returns a spec for lihfolk_creature.py. Run build_animals.py to build them.
One exaggerated feature per animal carries its silhouette (vault: Stylized Creatures, section 1).
"""
import math
from critter_parts import E, C, F, L, body, head, legs4, eyes, palette, paint, spec, shade, mix


def _spikes(centre, radii, rows, length=0.42, r=(0.19, 0.06), tilt_back=0.35, tag="fin", name="spike"):
    """Cones standing out of an ellipsoid's upper surface. rows: [(y_offset, [x, ...]), ...] (x >= 0 only)."""
    out = []
    cx, cy, cz = centre
    rx, ry, rz = radii
    for i, (dy, xs) in enumerate(rows):
        for j, x in enumerate(xs):
            u, v = x / rx, dy / ry
            w2 = 1 - u * u - v * v
            if w2 <= 0.02:
                continue
            z = rz * math.sqrt(w2)
            p = (cx + x, cy + dy, cz + z)
            n = (x / rx ** 2, dy / ry ** 2 + tilt_back, z / rz ** 2)
            ln = math.sqrt(sum(a * a for a in n))
            n = tuple(a / ln for a in n)
            a = tuple(p[k] - 0.1 * n[k] for k in range(3))
            b = tuple(p[k] + length * n[k] for k in range(3))
            out.append(C(f"{name}{i}_{j}", a, b, r, k=0.04, tag=tag))
    return out


# =============================================================================== 1 Grass Roots
def bunny():
    parts = [
        body(length=1.3, w=0.9, h=0.82),
        head(),
        E("muzzle", (0, -1.62, 0.36), (0.44, 0.3, 0.28), 0.12),
        E("nose", (0, -1.9, 0.44), (0.1, 0.07, 0.08), 0.03, tag="lip"),
        F("ear", (0.36, -0.85, 1.1), (0.58, -0.62, 2.35), (0.24, 0.27), t=(0.15, 0.13), normal=(0, -1, 0.15), bend=0.1, k=0.1),
        C("earin", (0.4, -0.99, 1.4), (0.57, -0.79, 2.12), (0.1, 0.11), 0.03, tag="lip"),
        C("frontleg", (0.42, -0.72, -0.3), (0.44, -0.9, -0.68), (0.28, 0.26)),
        E("hindfoot", (0.6, 0.25, -0.72), (0.32, 0.56, 0.24)),
        E("tail", (0, 1.38, 0.2), (0.32, 0.3, 0.32), 0.05),
    ]
    return spec("Bunny", parts, eyes(), palette("#F2DEC4", back="#DDB88E", fin="#EFD9BD", fin_tip="#DDB88E", lip="#FF9FB4", eye="#2A1B14"),
                paint(belly_line=-0.38))


def mole():
    parts = [
        body(length=1.4, w=0.98, h=0.74, z=-0.16, y0=-0.5),
        E("head", (0, -1.0, 0.18), (0.82, 0.78, 0.68), 0.16),
        C("snout", (0, -1.45, 0.1), (0, -1.74, 0.16), (0.28, 0.17), 0.1),
        E("nose", (0, -1.9, 0.18), (0.2, 0.15, 0.18), 0.04, tag="lip"),
        # Big pink digging hands held out in front: the mole's one exaggerated feature.
        F("paw", (0.6, -1.02, -0.52), (0.98, -1.5, -0.56), (0.3, 0.32), t=(0.17, 0.14), normal=(0, 0.3, 1), k=0.08, tag="lip"),
        E("hindfoot", (0.6, 0.7, -0.76), (0.28, 0.4, 0.18), 0.08, tag="lip"),
        C("tail", (0, 1.25, -0.2), (0, 1.7, -0.1), (0.14, 0.1), 0.06, tag="lip"),
    ]
    return spec("Mole", parts, eyes(at=(0.34, -1.5, 0.42), r=0.14),
                palette("#75605A", back="#57443F", belly="#94807A", lip="#F4AAA2", eye="#17100E", blush="#E88F96"),
                paint(belly_line=-0.6, cheek=(0.5, -1.5, 0.08), cheek_r=0.2))


def hedgehog():
    centre, radii = (0, 0.3, 0.0), (1.0, 1.05, 0.92)
    parts = [
        body(length=1.2, w=1.0, h=0.92, z=0.0, y0=-0.3),
        E("head", (0, -0.95, 0.22), (0.72, 0.7, 0.62), 0.16),
        C("snout", (0, -1.4, 0.12), (0, -1.72, 0.18), (0.3, 0.15), 0.1),
        E("nose", (0, -1.86, 0.2), (0.12, 0.1, 0.1), 0.03, tag="lip"),
        E("ear", (0.5, -0.85, 0.8), (0.21, 0.11, 0.21), 0.06),
    ] + legs4(front_y=-0.6, hind_y=0.75, x=0.5, top=-0.5, bottom=-0.7, r=(0.25, 0.24)) + _spikes(
        centre, radii,
        [(-0.45, [0.0, 0.5]), (-0.05, [0.26, 0.74]), (0.4, [0.0, 0.5, 0.86]), (0.85, [0.26, 0.7]), (1.2, [0.0, 0.42])],
        length=0.46, r=(0.21, 0.07))
    return spec("Hedgehog", parts, eyes(at=(0.36, -1.42, 0.4), r=0.21),
                palette("#F6E2C4", back="#7A5238", belly="#FFF6E6", fin="#4E3222", fin_tip="#D8B68C", lip="#2E201C", eye="#1E1512"),
                paint(belly_line=-0.3, cheek=(0.48, -1.35, 0.1), cheek_r=0.2, fin_edge=0.0), tris=3600)


def golden_hamster():
    parts = [
        body(length=1.12, w=1.05, h=0.95, z=0.0, y0=-0.35),
        E("head", (0, -0.95, 0.45), (0.95, 0.8, 0.8), 0.16),
        E("cheek", (0.55, -1.16, 0.18), (0.46, 0.42, 0.38), 0.14),
        E("muzzle", (0, -1.64, 0.3), (0.3, 0.22, 0.2), 0.1),
        E("nose", (0, -1.84, 0.36), (0.09, 0.07, 0.07), 0.03, tag="lip"),
        E("ear", (0.62, -0.78, 1.04), (0.33, 0.24, 0.33), 0.07, tag="fin"),
        C("frontleg", (0.4, -0.85, -0.45), (0.42, -1.0, -0.7), (0.25, 0.24)),
        E("hindfoot", (0.62, 0.3, -0.76), (0.3, 0.44, 0.2)),
        E("tail", (0, 1.3, -0.15), (0.15, 0.15, 0.15), 0.05),
    ]
    return spec("GoldenHamster", parts, eyes(at=(0.44, -1.5, 0.6), r=0.27),
                palette("#F7BC4C", back="#EC9A30", belly="#FFF8E8", fin="#F2A862", fin_tip="#EE9080", lip="#FF8FA6", eye="#2A1710"),
                paint(belly_line=-0.02, belly_soft=0.22, cheek=(0.66, -1.42, 0.12), cheek_r=0.24))


# =============================================================================== 2 Clay Burrows
def meerkat():
    parts = [
        E("torso", (0, 0.05, -0.05), (0.62, 0.58, 0.95)),          # standing upright: its one big feature
        E("head", (0, -0.25, 1.15), (0.7, 0.68, 0.62), 0.14),
        C("snout", (0, -0.75, 1.03), (0, -1.12, 1.0), (0.27, 0.15), 0.1),
        E("nose", (0, -1.24, 1.03), (0.1, 0.08, 0.09), 0.03, tag="lip"),
        E("ear", (0.58, -0.12, 1.5), (0.19, 0.15, 0.19), 0.06, tag="fin"),
        C("arm", (0.5, -0.3, 0.32), (0.4, -0.66, -0.02), (0.18, 0.16), 0.08),
        E("foot", (0.38, -0.28, -0.86), (0.27, 0.42, 0.17), 0.08),
        C("tail", (0, 0.45, -0.7), (0, 1.45, -0.84), (0.21, 0.11), 0.08),
    ]
    return spec("Meerkat", parts, eyes(at=(0.36, -0.78, 1.3), r=0.2),
                palette("#E6C592", back="#C99A62", belly="#FAEBD0", fin="#5A4030", lip="#3A2A26", eye="#1E1410"),
                paint(belly_line=-0.55, cheek=(0.46, -0.72, 1.0), cheek_r=0.18))


def _fox_parts(ember=False):
    tail_tag = "fin" if ember else None
    parts = [
        body(length=1.3, w=0.82, h=0.76),
        E("head", (0, -1.0, 0.6), (0.8, 0.76, 0.72), 0.14),
        E("cheek", (0.6, -1.05, 0.36), (0.36, 0.3, 0.28), 0.12),
        C("snout", (0, -1.5, 0.42), (0, -2.02, 0.4), (0.3, 0.13), 0.1),
        E("nose", (0, -2.14, 0.42), (0.1, 0.08, 0.09), 0.03, tag="lip"),
        # Big triangular ears and a huge tail carry the silhouette.
        F("ear", (0.42, -0.9, 1.12), (0.74, -0.8, 2.0), (0.36, 0.09), t=(0.15, 0.11), normal=(0, -1, 0.1), k=0.1),
    ] + legs4(front_y=-0.7, hind_y=0.75, x=0.42, bottom=-0.68, r=(0.25, 0.24)) + [
        C("tail", (0, 1.15, 0.05), (0, 1.95, 0.62), (0.3, 0.5), 0.1, **({"tag": tail_tag} if tail_tag else {})),
        E("tailtip", (0, 2.25, 0.9), (0.38, 0.42, 0.4), 0.12, **({"tag": tail_tag} if tail_tag else {})),
    ]
    if ember:   # an ember mane, flames along the back and a tail that is one big flame
        parts += [
            C("flame0", (0, 2.3, 1.05), (0, 2.55, 2.05), (0.3, 0.07), 0.06, tag="fin"),
            C("flame1", (0.14, 2.1, 0.95), (0.55, 2.3, 1.6), (0.2, 0.06), 0.06, tag="fin"),
            C("flame2", (0, 1.85, 0.85), (0, 1.8, 1.5), (0.2, 0.06), 0.06, tag="fin"),
            C("mane", (0.36, -0.62, 0.95), (0.66, -0.3, 1.55), (0.2, 0.06), 0.06, tag="fin"),
            C("back0", (0, 0.1, 0.72), (0, 0.3, 1.26), (0.2, 0.06), 0.05, tag="fin"),
            C("back1", (0, 0.62, 0.68), (0, 0.86, 1.16), (0.18, 0.06), 0.05, tag="fin"),
        ]
    return parts


def fox():
    return spec("Fox", _fox_parts(), eyes(at=(0.42, -1.5, 0.7), r=0.25),
                palette("#F28A3C", back="#E06A24", belly="#FFF6EA", fin="#F28A3C", fin_tip="#4A2E22", lip="#2E201C", eye="#2A1710"),
                paint(belly_line=-0.15, cheek=(0.62, -1.4, 0.26)))


def armadillo():
    parts = [
        body(length=1.3, w=0.88, h=0.72, z=-0.12),
        E("head", (0, -1.05, 0.2), (0.6, 0.66, 0.55), 0.14),
        C("snout", (0, -1.5, 0.1), (0, -2.08, 0.05), (0.25, 0.13), 0.1),
        E("nose", (0, -2.2, 0.06), (0.09, 0.08, 0.08), 0.03, tag="lip"),
        F("ear", (0.3, -0.9, 0.62), (0.5, -0.85, 1.38), (0.17, 0.13), t=(0.13, 0.11), normal=(0, -1, 0), k=0.08, tag=None),
        E("cap", (0, -1.0, 0.62), (0.4, 0.42, 0.2), 0.04, tag="fin"),
    ] + [E(f"band{i}", (0, y, 0.15), (0.98, 0.27, 0.64), 0.03, tag="fin") for i, y in enumerate((-0.28, 0.14, 0.56, 0.98))] + legs4(
        front_y=-0.6, hind_y=0.8, x=0.46, top=-0.5, bottom=-0.7, r=(0.24, 0.23)) + [
        C("tail", (0, 1.25, -0.2), (0, 2.0, -0.45), (0.21, 0.09), 0.06, tag="fin"),
    ]
    return spec("Armadillo", parts, eyes(at=(0.3, -1.5, 0.38), r=0.18),
                palette("#DDB8AA", back="#C89E90", belly="#F2DCD0", fin="#9C8474", lip="#C98A84", eye="#1E1410"),
                paint(belly_line=-0.4, cheek=(0.42, -1.45, 0.1), cheek_r=0.18), tris=3000)


def honey_badger():
    parts = [
        body(length=1.4, w=1.0, h=0.8, z=-0.07, y0=-0.5),
        E("head", (0, -1.05, 0.3), (0.78, 0.74, 0.64), 0.16),
        E("snout", (0, -1.65, 0.15), (0.36, 0.34, 0.28), 0.12),
        E("nose", (0, -1.96, 0.22), (0.12, 0.09, 0.1), 0.03, tag="lip"),
        E("ear", (0.62, -0.85, 0.74), (0.18, 0.13, 0.16), 0.06),
    ] + legs4(front_y=-0.7, hind_y=0.8, x=0.54, top=-0.5, bottom=-0.68, r=(0.28, 0.27)) + [
        C("tail", (0, 1.3, -0.05), (0, 1.78, 0.16), (0.21, 0.14), 0.08),
    ]
    # A pale cape from the crown along the back, dark everywhere else (a white face reads as a panda).
    return spec("HoneyBadger", parts, eyes(at=(0.38, -1.55, 0.5), r=0.2),
                palette("#F2F2EC", back="#D8D8D0", belly="#3A3430", lip="#141010", eye="#0E0A08", eye_light="#8A6A50", warm="#FFFFFF"),
                paint(belly_line=0.6, belly_soft=0.1, cheek=None))


# =============================================================================== 3 Stone Caves
def bat():
    parts = [
        E("torso", (0, 0.2, -0.1), (0.62, 0.6, 0.7)),
        E("head", (0, -0.45, 0.5), (0.74, 0.68, 0.68), 0.16),
        E("snout", (0, -1.04, 0.38), (0.2, 0.14, 0.14), 0.08),
        E("nose", (0, -1.16, 0.42), (0.09, 0.07, 0.07), 0.03, tag="lip"),
        F("ear", (0.4, -0.4, 1.0), (0.8, -0.3, 1.95), (0.38, 0.1), t=(0.14, 0.11), normal=(0, -1, 0.1), k=0.1),
        # Spread wings: the widest silhouette in the set.
        F("wing", (0.5, 0.15, 0.2), (2.0, 0.25, 0.78), (0.58, 0.36), t=(0.11, 0.1), normal=(0, -1, 0.2), bend=0.15, k=0.08),
        E("foot", (0.26, 0.2, -0.84), (0.17, 0.22, 0.15), 0.06),
    ]
    return spec("Bat", parts, eyes(at=(0.34, -0.98, 0.6), r=0.22),
                palette("#6F5F92", back="#564873", belly="#A092BE", fin="#8E73AC", fin_tip="#4E3C6E", fin_ray="#3E2F5A", lip="#F2A0B8", eye="#1A1024"),
                paint(belly_line=-0.3, cheek=(0.48, -0.95, 0.3), cheek_r=0.2, rays=0.5, fin_edge=0.25), tris=3000)


def raccoon():
    parts = [
        body(length=1.3, w=0.9, h=0.8),
        E("head", (0, -1.0, 0.58), (0.9, 0.78, 0.76), 0.14),
        E("cheek", (0.66, -1.05, 0.35), (0.37, 0.32, 0.3), 0.12),
        E("snout", (0, -1.62, 0.36), (0.36, 0.3, 0.26), 0.12),
        E("nose", (0, -1.9, 0.42), (0.1, 0.08, 0.09), 0.03, tag="lip"),
        E("mask", (0.43, -1.5, 0.66), (0.42, 0.24, 0.32), 0.02, tag="lip"),      # the bandit mask
        E("ear", (0.62, -0.8, 1.2), (0.27, 0.2, 0.29), 0.07, tag="fin"),
    ] + legs4(front_y=-0.7, hind_y=0.75, x=0.44, bottom=-0.68, r=(0.26, 0.25))
    for i in range(5):      # ringed tail: every other bead takes the dark accent
        t = i / 4
        parts.append(E(f"tail{i}", (0, 1.25 + 0.95 * t, 0.0 + 0.75 * t * t), (0.3 - 0.04 * t, 0.26, 0.3 - 0.04 * t), 0.07,
                       **({"tag": "lip"} if i % 2 == 1 else {})))
    return spec("Raccoon", parts, eyes(at=(0.43, -1.52, 0.68), r=0.24),
                palette("#A0A0A8", back="#82828C", belly="#ECECF0", fin="#62626C", lip="#34343C", eye="#1A1210"),
                paint(belly_line=-0.2, cheek=(0.66, -1.38, 0.2), cheek_r=0.2), tris=3000)


def pangolin():
    def scale(name, root, tip, normal, r=(0.3, 0.2)):
        return F(name, root, tip, r, t=(0.14, 0.12), normal=normal, k=0.06)   # thick enough to stay one clean shell
    parts = [
        body(length=1.45, w=0.85, h=0.78, z=-0.08, y0=-0.5),
        E("head", (0, -1.08, 0.02), (0.52, 0.6, 0.46), 0.14),
        C("snout", (0, -1.5, -0.04), (0, -2.12, -0.1), (0.25, 0.11), 0.1),
        E("nose", (0, -2.22, -0.09), (0.09, 0.08, 0.08), 0.03, tag="lip"),
        C("tail", (0, 1.2, -0.15), (0, 2.75, -0.6), (0.5, 0.14), 0.1),          # a long, thick tail
    ] + legs4(front_y=-0.6, hind_y=0.8, x=0.5, top=-0.5, bottom=-0.7, r=(0.25, 0.24))
    # Overlapping shingles (flat plates lying back along the body), not bumps: the painted edge makes them read as scales.
    # Four broad plates down the back and three on the tail. (Side rows were tried: the creases between
    # plates lying at different angles gave flipped faces, which the mesh gate rejects.)
    for i, (y, z) in enumerate(((-0.4, 0.54), (0.05, 0.68), (0.5, 0.69), (0.95, 0.56))):
        parts.append(scale(f"top{i}", (0, y - 0.12, z - 0.04), (0, y + 0.4, z + 0.14), (0, 0, 1), r=(0.46, 0.28)))
    for i, (y, z) in enumerate(((1.5, 0.17), (1.88, -0.03), (2.26, -0.25))):
        parts.append(scale(f"tail{i}", (0, y - 0.1, z - 0.02), (0, y + 0.36, z + 0.02), (0, 0.25, 1), r=(0.32 - 0.06 * i, 0.18)))
    return spec("Pangolin", parts, eyes(at=(0.28, -1.5, 0.18), r=0.17),
                palette("#BDAE9C", back="#A29382", belly="#E6DCCB", fin="#9A6630", fin_tip="#6E4420", fin_edge="#E8C890", lip="#4A342A", eye="#1E1410"),
                paint(belly_line=-0.45, cheek=(0.38, -1.45, -0.1), cheek_r=0.17, fin_edge=0.75), tris=3600)


def _bear_parts(magma=False):
    parts = [
        body(length=1.3, w=1.08, h=0.98, z=0.02, y0=-0.4),
        E("head", (0, -1.0, 0.62), (0.98, 0.84, 0.84), 0.16),
        E("muzzle", (0, -1.66, 0.4), (0.46, 0.36, 0.33), 0.1, tag="lip"),       # the muzzle takes the accent colour
        E("ear", (0.74, -0.85, 1.3), (0.31, 0.22, 0.31), 0.07, tag="fin"),
    ] + legs4(front_y=-0.7, hind_y=0.8, x=0.58, top=-0.45, bottom=-0.62, r=(0.35, 0.33)) + [
        E("tail", (0, 1.44, 0.1), (0.21, 0.21, 0.21), 0.06),
    ]
    if magma:   # tall glowing rock spikes along the back and two shoulder horns
        parts += _spikes((0, 0.3, 0.02), (1.08, 1.2, 0.98),
                         [(-0.35, [0.0, 0.55]), (0.15, [0.28, 0.8]), (0.65, [0.0, 0.55]), (1.05, [0.28])],
                         length=0.55, r=(0.32, 0.08), tilt_back=0.25, name="plate")
        parts.append(C("shoulder", (0.62, -0.3, 0.8), (1.0, -0.15, 1.5), (0.26, 0.08), 0.05, tag="fin"))
    return parts


def cave_bear():
    return spec("CaveBear", _bear_parts(), eyes(at=(0.46, -1.55, 0.74), r=0.24),
                palette("#8E6442", back="#6E4A2E", belly="#D6B084", fin="#5A3C26", lip="#EBD3AC", eye="#1A120E"),
                paint(belly_line=-0.12, cheek=(0.7, -1.38, 0.34), cheek_r=0.2))


# =============================================================================== 4 Hidden Lake
def cave_frog():
    parts = [
        body(length=1.1, w=1.05, h=0.62, z=-0.3, y0=-0.2),
        E("head", (0, -0.75, -0.05), (1.0, 0.75, 0.62), 0.2),
        E("eyebump", (0.52, -0.85, 0.5), (0.37, 0.35, 0.35), 0.08),          # eyes on top of the head
        E("thigh", (0.86, 0.55, -0.55), (0.42, 0.6, 0.36), 0.12),
        F("foot", (0.9, 0.2, -0.84), (1.32, -0.36, -0.88), (0.21, 0.3), t=(0.12, 0.1), normal=(0, 0, 1), k=0.06),
        C("arm", (0.6, -0.8, -0.5), (0.76, -1.05, -0.82), (0.21, 0.18), 0.08),
    ]
    return spec("CaveFrog", parts, eyes(at=(0.56, -1.05, 0.6), dirn=(0.4, -1, 0.35), r=0.27),
                palette("#7FCE6C", back="#55A84E", belly="#F4F8CC", spot="#3F8E48", fin="#CADA62", fin_tip="#A8C048", lip="#FF9FB4",
                        eye="#2A1B0E", eye_light="#C89A30"),
                paint(belly_line=-0.45, spots=0.7, spot_scale=2.6, cheek=(0.72, -1.22, -0.15), cheek_r=0.22))


def axolotl():
    parts = [
        body(length=1.5, w=0.7, h=0.62, z=-0.2, y0=-0.4, rump=0.6),
        E("head", (0, -0.95, 0.05), (0.95, 0.75, 0.62), 0.16),
        # Three feathery gills each side: the axolotl's signature.
        F("gill0", (0.75, -0.75, 0.25), (1.45, -0.6, 0.98), (0.17, 0.11), t=(0.12, 0.1), normal=(0, -1, 0), k=0.07),
        F("gill1", (0.8, -0.72, 0.1), (1.62, -0.55, 0.38), (0.17, 0.11), t=(0.12, 0.1), normal=(0, -1, 0), k=0.07),
        F("gill2", (0.75, -0.7, -0.05), (1.45, -0.5, -0.2), (0.17, 0.11), t=(0.12, 0.1), normal=(0, -1, 0), k=0.07),
        C("tail", (0, 1.1, -0.2), (0, 2.3, -0.1), (0.4, 0.13), 0.1),
        F("tailfin", (0, 1.0, 0.05), (0, 2.45, 0.1), (0.5, 0.3), t=(0.11, 0.1), normal=(1, 0, 0), k=0.08),
        C("arm", (0.55, -0.35, -0.5), (0.86, -0.5, -0.82), (0.16, 0.14), 0.07),
        C("leg", (0.5, 0.75, -0.5), (0.82, 0.9, -0.82), (0.16, 0.14), 0.07),
    ]
    return spec("Axolotl", parts, eyes(at=(0.55, -1.5, 0.2), dirn=(0.4, -1, 0.2), r=0.17),
                palette("#FFB8CB", back="#FF9DB8", belly="#FFE5EC", fin="#FF6F9C", fin_tip="#E0457A", fin_ray="#C83268", lip="#FF8AAE",
                        blush="#FF7FA0", eye="#1A1016"),
                paint(belly_line=-0.5, rays=0.4, cheek=(0.72, -1.36, -0.05), cheek_r=0.22), tris=3200)


def platypus():
    parts = [
        body(length=1.4, w=0.92, h=0.7, z=-0.18, y0=-0.5),
        E("head", (0, -1.0, 0.12), (0.78, 0.74, 0.64), 0.16),
        F("bill", (0, -1.45, 0.02), (0, -2.25, -0.02), (0.42, 0.4), t=(0.13, 0.11), normal=(0, 0, 1), k=0.08, tag="lip"),
        F("tail", (0, 1.2, -0.25), (0, 2.2, -0.3), (0.5, 0.42), t=(0.15, 0.13), normal=(0, 0, 1), k=0.1),
        F("fronfoot", (0.6, -0.75, -0.74), (0.96, -1.15, -0.84), (0.2, 0.3), t=(0.11, 0.1), normal=(0, 0, 1), k=0.06, tag="lip"),
        F("hindfoot", (0.6, 0.8, -0.74), (1.02, 0.98, -0.84), (0.2, 0.3), t=(0.11, 0.1), normal=(0, 0, 1), k=0.06, tag="lip"),
    ]
    return spec("Platypus", parts, eyes(at=(0.36, -1.48, 0.4), r=0.17),
                palette("#8E6240", back="#6E4628", belly="#CBA47C", fin="#5A3A22", fin_tip="#4A2E1A", lip="#F2B84B", eye="#17100C"),
                paint(belly_line=-0.5, cheek=(0.52, -1.4, 0.08), cheek_r=0.2, fin_edge=0.0))


def albino_crocodile():
    parts = [
        body(length=1.6, w=0.82, h=0.58, z=-0.35, y0=-0.5, rump=0.7),
        E("head", (0, -0.95, -0.1), (0.8, 0.7, 0.58), 0.14),
        C("snout", (0, -1.35, -0.26), (0, -2.25, -0.3), (0.48, 0.36), 0.1),      # one clean, wide snout
        E("nostril", (0.16, -2.46, -0.08), (0.13, 0.13, 0.11), 0.05),
        E("eyebump", (0.38, -0.98, 0.36), (0.31, 0.31, 0.29), 0.07),
        C("tail", (0, 1.3, -0.4), (0, 2.65, -0.6), (0.5, 0.12), 0.1),
    ] + legs4(front_y=-0.5, hind_y=0.95, x=0.64, top=-0.6, bottom=-0.74, r=(0.24, 0.23), lean=0.0)
    for i, y in enumerate((-0.3, 0.15, 0.6, 1.05)):          # paired back ridges
        parts.append(C(f"ridge{i}", (0.26, y, 0.14), (0.28, y + 0.14, 0.5), (0.17, 0.06), 0.04, tag="fin"))
    for i, y in enumerate((1.5, 1.9, 2.25)):                 # single tail ridges
        parts.append(C(f"tridge{i}", (0, y, -0.1 - 0.12 * i), (0, y + 0.12, 0.26 - 0.14 * i), (0.16, 0.05), 0.04, tag="fin"))
    return spec("AlbinoCrocodile", parts, eyes(at=(0.42, -1.16, 0.46), dirn=(0.5, -1, 0.3), r=0.22),
                palette("#F8F4EC", back="#ECE4D8", belly="#FFD9DE", fin="#F08CA0", lip="#FFB0B8", blush="#FF9AA8",
                        eye="#8A1030", eye_light="#FF6A8A"),
                paint(belly_line=-0.5, cheek=(0.6, -1.55, -0.3), cheek_r=0.24, fin_edge=0.0), tris=3200)


# =============================================================================== 5 Crystal Caverns
def quartz_lizard():
    parts = [
        body(length=1.5, w=0.72, h=0.6, z=-0.3, y0=-0.4, rump=0.6),
        E("head", (0, -0.95, -0.05), (0.72, 0.7, 0.58), 0.16),
        E("snout", (0, -1.55, -0.15), (0.4, 0.34, 0.26), 0.12),
        C("tail", (0, 1.2, -0.35), (0, 2.5, -0.7), (0.36, 0.09), 0.1),
        C("arm", (0.5, -0.5, -0.45), (0.96, -0.7, -0.82), (0.21, 0.18), 0.08),
        C("leg", (0.5, 0.8, -0.45), (0.96, 0.95, -0.82), (0.21, 0.18), 0.08),
        # Quartz crystals growing out of the back.
        C("crystal0", (0, -0.2, 0.1), (0, -0.32, 0.98), (0.23, 0.07), 0.02, tag="fin"),
        C("crystal1", (0, 0.3, 0.15), (0, 0.36, 1.25), (0.27, 0.07), 0.02, tag="fin"),
        C("crystal2", (0, 0.8, 0.1), (0, 1.02, 0.92), (0.23, 0.07), 0.02, tag="fin"),
        C("crystal3", (0.4, 0.05, 0.05), (0.78, 0.0, 0.72), (0.19, 0.06), 0.02, tag="fin"),
        C("crystal4", (0.38, 0.6, 0.0), (0.72, 0.76, 0.62), (0.17, 0.06), 0.02, tag="fin"),
    ]
    return spec("QuartzLizard", parts, eyes(at=(0.4, -1.45, 0.18), dirn=(0.5, -1, 0.25), r=0.2),
                palette("#CBBAEA", back="#A892D6", belly="#F4EEFC", spot="#8E78C8", fin="#FFD8F4", lip="#FF9FC8", eye="#3A2A6A"),
                paint(belly_line=-0.5, spots=0.4, cheek=(0.56, -1.4, -0.2), cheek_r=0.2, fin_edge=0.0), tris=3200)


def gem_tortoise():
    parts = [
        E("shell", (0, 0.2, 0.05), (1.05, 1.2, 0.8), tag="lip"),            # a domed shell studded with gems
        E("under", (0, 0.2, -0.4), (0.95, 1.1, 0.4), 0.08),
        C("neck", (0, -0.8, -0.12), (0, -1.2, 0.05), (0.35, 0.35), 0.1),
        E("head", (0, -1.28, 0.1), (0.56, 0.56, 0.5), 0.12),
        C("frontleg", (0.75, -0.55, -0.4), (0.96, -0.76, -0.76), (0.29, 0.27), 0.08),
        C("hindleg", (0.75, 0.9, -0.4), (0.96, 1.06, -0.76), (0.29, 0.27), 0.08),
        C("tail", (0, 1.35, -0.4), (0, 1.78, -0.5), (0.15, 0.08), 0.06),
    ] + _spikes((0, 0.2, 0.05), (1.05, 1.2, 0.8),
                [(-0.6, [0.0, 0.5]), (-0.1, [0.28, 0.74]), (0.4, [0.0, 0.5]), (0.85, [0.28])],
                length=0.2, r=(0.3, 0.15), tilt_back=0.0, name="gem")
    return spec("GemTortoise", parts, eyes(at=(0.3, -1.7, 0.25), r=0.19),
                palette("#92D2A2", back="#6DB884", belly="#F6F0C4", lip="#3E8E8A", fin="#8AF4E6", eye="#1E2A1E"),
                paint(belly_line=-0.5, cheek=(0.42, -1.62, 0.0), cheek_r=0.17, fin_edge=0.0), tris=3200)


def crystal_deer():
    parts = [
        body(length=1.2, w=0.7, h=0.68, z=0.25, y0=-0.35),
        C("neck", (0, -0.4, 0.5), (0, -0.85, 1.05), (0.42, 0.38), 0.12),
        E("head", (0, -1.05, 1.3), (0.68, 0.7, 0.62), 0.14),
        E("snout", (0, -1.62, 1.12), (0.3, 0.3, 0.24), 0.1),
        E("nose", (0, -1.9, 1.16), (0.09, 0.08, 0.08), 0.03, tag="lip"),
        F("ear", (0.5, -0.9, 1.6), (1.06, -0.8, 1.9), (0.2, 0.11), t=(0.13, 0.11), normal=(0, -1, 0), k=0.08, tag=None),
        # Crystal antlers.
        C("antler", (0.25, -0.95, 1.8), (0.46, -0.9, 2.62), (0.13, 0.08), 0.03, tag="fin"),
        C("tine", (0.38, -0.92, 2.2), (0.78, -0.9, 2.56), (0.1, 0.06), 0.03, tag="fin"),
        C("frontleg", (0.36, -0.25, -0.1), (0.38, -0.3, -0.76), (0.18, 0.16), 0.08),
        C("hindleg", (0.36, 0.75, -0.1), (0.38, 0.75, -0.76), (0.18, 0.16), 0.08),
        E("tail", (0, 1.3, 0.45), (0.18, 0.2, 0.2), 0.06),
    ]
    return spec("CrystalDeer", parts, eyes(at=(0.38, -1.5, 1.4), r=0.24),
                palette("#DCEBFA", back="#B4D0EE", belly="#FFFFFF", spot="#FFFFFF", fin="#7FE8F0", lip="#4A5A7A", eye="#22304A"),
                paint(belly_line=0.0, spots=0.7, spot_scale=4.0, cheek=(0.5, -1.5, 1.08), cheek_r=0.2, fin_edge=0.0), tris=3200)


def diamond_rhino():
    parts = [
        body(length=1.4, w=1.08, h=0.95, z=0.0, y0=-0.45),
        E("head", (0, -1.1, 0.35), (0.8, 0.85, 0.72), 0.16),
        E("snout", (0, -1.8, 0.15), (0.5, 0.45, 0.4), 0.14),
        # A big diamond horn.
        C("horn", (0, -2.0, 0.4), (0, -2.32, 1.32), (0.25, 0.06), 0.03, tag="fin"),
        C("horn2", (0, -1.6, 0.7), (0, -1.7, 1.16), (0.16, 0.06), 0.03, tag="fin"),
        C("ear", (0.5, -0.7, 0.9), (0.72, -0.6, 1.4), (0.17, 0.11), 0.07),
    ] + legs4(front_y=-0.7, hind_y=0.85, x=0.62, top=-0.4, bottom=-0.58, r=(0.37, 0.35)) + [
        C("tail", (0, 1.4, 0.1), (0, 1.78, -0.3), (0.11, 0.09), 0.06),
    ]
    return spec("DiamondRhino", parts, eyes(at=(0.5, -1.62, 0.6), r=0.2),
                palette("#ACBACA", back="#8496AC", belly="#D6E0EA", fin="#9FF2FF", lip="#FF9FB4", eye="#1A2030"),
                paint(belly_line=-0.4, cheek=(0.62, -1.6, 0.25), cheek_r=0.2, fin_edge=0.0), tris=3000)


# =============================================================================== 6 Dino Valley
def raptor():
    parts = [
        E("torso", (0, 0.1, 0.1), (0.6, 0.85, 0.62)),
        E("head", (0, -0.85, 0.85), (0.66, 0.72, 0.6), 0.16),
        C("snout", (0, -1.3, 0.75), (0, -1.95, 0.7), (0.36, 0.23), 0.12),
        C("tail", (0, 0.8, 0.1), (0, 2.4, 0.45), (0.4, 0.09), 0.1),
        E("thigh", (0.45, 0.15, -0.3), (0.3, 0.4, 0.42), 0.1),
        C("shin", (0.45, 0.1, -0.5), (0.45, -0.1, -0.8), (0.19, 0.17), 0.08),
        E("foot", (0.45, -0.3, -0.84), (0.23, 0.38, 0.14), 0.07),
        C("arm", (0.45, -0.55, 0.1), (0.5, -0.86, -0.1), (0.13, 0.11), 0.06),
        # Feather crest and tail tuft.
        F("crest", (0, -0.7, 1.35), (0, 0.02, 1.78), (0.2, 0.13), t=(0.11, 0.1), normal=(1, 0, 0), k=0.07),
        F("tuft", (0, 2.1, 0.45), (0, 2.78, 0.72), (0.16, 0.23), t=(0.11, 0.1), normal=(1, 0, 0), k=0.07),
    ]
    return spec("Raptor", parts, eyes(at=(0.38, -1.35, 1.0), r=0.22),
                palette("#52BAA8", back="#2E8E88", belly="#F6EABC", spot="#1F6E70", fin="#FF7A3C", fin_tip="#FFD23C", lip="#FF9FB4",
                        eye="#2A1B0E", eye_light="#E8B030"),
                paint(belly_line=-0.05, spots=0.5, spot_scale=3.4, cheek=(0.52, -1.3, 0.72), cheek_r=0.2, rays=0.3), tris=3200)


def stegosaurus():
    parts = [
        body(length=1.5, w=0.9, h=0.85, z=0.0, y0=-0.45),
        E("head", (0, -1.2, -0.05), (0.58, 0.62, 0.5), 0.16),
        E("snout", (0, -1.7, -0.15), (0.3, 0.28, 0.24), 0.1),
        C("tail", (0, 1.3, -0.1), (0, 2.4, -0.3), (0.4, 0.11), 0.1),
        C("tailspike", (0.1, 2.15, -0.25), (0.52, 2.42, 0.16), (0.1, 0.05), 0.04, tag="lip"),
    ] + legs4(front_y=-0.65, hind_y=0.85, x=0.52, top=-0.4, bottom=-0.62, r=(0.31, 0.29))
    for i, (y, z, h) in enumerate(((-0.5, 0.5, 0.55), (0.0, 0.76, 0.7), (0.5, 0.82, 0.78), (1.0, 0.68, 0.66), (1.48, 0.34, 0.5))):
        parts.append(F(f"plate{i}", (0, y, z - 0.08), (0, y + 0.06, z + h), (0.32, 0.13), t=(0.12, 0.1), normal=(1, 0, 0), k=0.05))
    return spec("Stegosaurus", parts, eyes(at=(0.3, -1.62, 0.12), r=0.19),
                palette("#90C66C", back="#5E9E52", belly="#F2EAB4", fin="#FF8A3C", fin_tip="#E8452C", lip="#FFF2D8", eye="#1E2A14"),
                paint(belly_line=-0.4, cheek=(0.42, -1.58, -0.12), cheek_r=0.17, fin_edge=0.2), tris=3400)


def triceratops():
    parts = [
        body(length=1.4, w=1.0, h=0.9, z=0.0, y0=-0.4),
        E("head", (0, -1.15, 0.25), (0.75, 0.8, 0.68), 0.16),
        C("beak", (0, -1.75, 0.1), (0, -2.08, -0.04), (0.3, 0.17), 0.1, tag="lip"),
        E("frill", (0, -0.62, 0.85), (1.15, 0.25, 0.95), 0.06, tag="fin"),                 # the big frill
        C("browhorn", (0.4, -1.5, 0.75), (0.56, -2.1, 1.46), (0.15, 0.05), 0.04, tag="lip"),
        C("nosehorn", (0, -1.95, 0.35), (0, -2.2, 0.82), (0.14, 0.05), 0.04, tag="lip"),
    ] + legs4(front_y=-0.7, hind_y=0.85, x=0.58, top=-0.4, bottom=-0.6, r=(0.34, 0.32)) + [
        C("tail", (0, 1.35, 0.0), (0, 2.1, -0.3), (0.36, 0.11), 0.1),
    ]
    return spec("Triceratops", parts, eyes(at=(0.48, -1.68, 0.42), r=0.2),
                palette("#EAAA62", back="#C8823C", belly="#FDF1D1", fin="#E8604C", lip="#FFF4DC", eye="#2A1B0E"),
                paint(belly_line=-0.35, cheek=(0.6, -1.62, 0.1), cheek_r=0.2, fin_edge=0.0), tris=3200)


def t_rex():
    parts = [
        E("torso", (0, 0.15, 0.2), (0.78, 0.95, 0.8)),
        E("head", (0, -0.95, 1.0), (0.85, 0.85, 0.75), 0.18),                # a huge head on a small body
        E("jaw", (0, -1.65, 0.82), (0.6, 0.6, 0.46), 0.14),
        E("brow", (0.42, -1.05, 1.6), (0.3, 0.36, 0.17), 0.08),
        C("tail", (0, 0.9, 0.1), (0, 2.5, 0.0), (0.55, 0.11), 0.12),
        E("thigh", (0.6, 0.2, -0.3), (0.36, 0.48, 0.5), 0.1),
        C("shin", (0.6, 0.15, -0.5), (0.6, -0.05, -0.78), (0.25, 0.23), 0.08),
        E("foot", (0.6, -0.3, -0.82), (0.29, 0.46, 0.16), 0.07),
        C("arm", (0.55, -0.6, 0.25), (0.6, -0.96, 0.05), (0.13, 0.11), 0.06),    # tiny arms
    ]
    for i, (y0, z0, y1, z1) in enumerate(((0.0, 0.92, 0.1, 1.26), (0.55, 0.78, 0.7, 1.1), (1.1, 0.48, 1.3, 0.8), (1.6, 0.3, 1.8, 0.58))):
        parts.append(C(f"ridge{i}", (0, y0, z0), (0, y1, z1), (0.15, 0.06), 0.04, tag="fin"))
    return spec("TRex", parts, eyes(at=(0.5, -1.5, 1.2), dirn=(0.5, -1, 0.15), r=0.22),
                palette("#CA573E", back="#8E2F28", belly="#F6DAA2", fin="#FFB03C", lip="#FF9FB4", eye="#2A1B0E", eye_light="#F0C040"),
                paint(belly_line=0.1, cheek=(0.66, -1.5, 0.82), cheek_r=0.2, fin_edge=0.0), tris=3400)


# =============================================================================== 7 Magma Core
def lava_salamander():
    parts = [
        body(length=1.6, w=0.72, h=0.56, z=-0.35, y0=-0.45, rump=0.6),
        E("head", (0, -1.0, -0.15), (0.85, 0.72, 0.55), 0.16),
        C("tail", (0, 1.3, -0.4), (0, 2.7, -0.65), (0.36, 0.1), 0.1),
        C("arm", (0.5, -0.55, -0.5), (0.98, -0.75, -0.82), (0.2, 0.17), 0.08),
        C("leg", (0.5, 0.85, -0.5), (0.98, 1.0, -0.82), (0.2, 0.17), 0.08),
        F("crest", (0, -0.4, 0.12), (0, 1.25, 0.1), (0.2, 0.14), t=(0.11, 0.1), normal=(1, 0, 0), k=0.06),
    ]
    return spec("LavaSalamander", parts, eyes(at=(0.5, -1.5, 0.08), dirn=(0.4, -1, 0.3), r=0.2),
                palette("#FF6E30", back="#D8381C", belly="#FFD23C", spot="#FFE04C", fin="#FFE04C", fin_tip="#FFF6B0", lip="#FF9FB4",
                        blush="#FFD0A0", eye="#2A0E08", eye_light="#FF9A40"),
                paint(belly_line=-0.5, spots=0.8, spot_scale=3.5, cheek=(0.66, -1.38, -0.28), cheek_r=0.2, fin_edge=0.3), tris=3000)


def ember_fox():
    return spec("EmberFox", _fox_parts(ember=True), eyes(at=(0.42, -1.5, 0.7), r=0.25),
                palette("#40343C", back="#2A2228", belly="#6E5E64", fin="#FF7A2C", fin_tip="#FFD84C", lip="#FFB040", blush="#FF8A50",
                        eye="#5A1E08", eye_light="#FFB040", warm="#8A6A60"),
                paint(belly_line=-0.15, cheek=(0.62, -1.4, 0.26), fin_edge=0.3), tris=3000)


def magma_bear():
    return spec("MagmaBear", _bear_parts(magma=True), eyes(at=(0.46, -1.55, 0.74), r=0.24),
                palette("#4E444C", back="#342C34", belly="#6E6066", fin="#FF7A2C", lip="#FFB040", blush="#FF8A50",
                        eye="#5A1E08", eye_light="#FFB040", warm="#8A7078"),
                paint(belly_line=-0.3, cheek=(0.66, -1.42, 0.3), cheek_r=0.22, fin_edge=0.0), tris=3400)


def phoenix():
    parts = [
        E("torso", (0, 0.1, 0.0), (0.72, 0.85, 0.75)),
        E("head", (0, -0.7, 0.75), (0.68, 0.66, 0.64), 0.16),
        C("beak", (0, -1.25, 0.68), (0, -1.7, 0.6), (0.21, 0.07), 0.06, tag="lip"),
        F("crest", (0, -0.75, 1.25), (0, -0.3, 2.15), (0.2, 0.26), t=(0.14, 0.12), normal=(1, 0, 0), k=0.08),
        # Spread wings and long tail plumes, kept apart so no two thin feathers cross.
        F("wing", (0.55, 0.05, 0.25), (2.1, 0.35, 1.02), (0.62, 0.3), t=(0.14, 0.12), normal=(0, -1, 0.25), bend=0.15, k=0.08),
        F("plume", (0, 0.8, 0.05), (0, 2.5, 0.75), (0.22, 0.32), t=(0.14, 0.12), normal=(1, 0, 0), k=0.08),
        F("plume2", (0.35, 0.75, -0.1), (1.0, 2.1, 0.1), (0.2, 0.26), t=(0.14, 0.12), normal=(0, 0, 1), k=0.08),
        C("leg", (0.3, -0.1, -0.6), (0.32, -0.25, -0.84), (0.14, 0.12), 0.06, tag="lip"),
    ]
    return spec("Phoenix", parts, eyes(at=(0.36, -1.15, 0.9), r=0.22),
                palette("#FF5E30", back="#E8301C", belly="#FFD04C", fin="#FF8A2C", fin_tip="#FFE84C", fin_ray="#E8452C", lip="#FFC83C",
                        blush="#FFD0A0", eye="#3A1408", eye_light="#FFB040"),
                paint(belly_line=-0.25, cheek=(0.5, -1.1, 0.62), cheek_r=0.2, rays=0.45, fin_edge=0.35), tris=3000)


def core_dragon():
    parts = [
        body(length=1.35, w=0.95, h=0.88, z=0.0, y0=-0.4),
        E("head", (0, -1.05, 0.72), (0.95, 0.9, 0.82), 0.16),              # the rarest animal: biggest head, horns and wings
        E("snout", (0, -1.78, 0.5), (0.52, 0.48, 0.4), 0.14),
        C("horn", (0.45, -0.8, 1.35), (0.86, -0.25, 2.22), (0.21, 0.06), 0.04, tag="lip"),
        F("wing", (0.6, 0.2, 0.6), (2.2, 0.8, 1.9), (0.6, 0.34), t=(0.14, 0.12), normal=(0, -1, 0.3), bend=0.2, k=0.08),
        C("spike0", (0, -0.1, 0.85), (0, 0.05, 1.3), (0.17, 0.06), 0.04, tag="lip"),
        C("spike1", (0, 0.45, 0.85), (0, 0.6, 1.26), (0.17, 0.06), 0.04, tag="lip"),
        C("spike2", (0, 1.0, 0.6), (0, 1.2, 0.98), (0.16, 0.06), 0.04, tag="lip"),
        C("tail", (0, 1.3, 0.0), (0, 2.5, 0.2), (0.42, 0.13), 0.1),
        F("tailtip", (0, 2.4, 0.2), (0, 3.0, 0.38), (0.16, 0.3), t=(0.13, 0.11), normal=(1, 0, 0), k=0.06),
    ] + legs4(front_y=-0.7, hind_y=0.85, x=0.56, top=-0.4, bottom=-0.62, r=(0.31, 0.29))
    return spec("CoreDragon", parts, eyes(at=(0.5, -1.65, 0.9), r=0.27),
                palette("#3E3040", back="#261C2A", belly="#FF8A2C", fin="#FF5A2C", fin_tip="#FFD84C", fin_ray="#FFE890", lip="#FFC83C",
                        blush="#FF8A50", eye="#5A0E08", eye_light="#FFB040", warm="#7A5A70"),
                paint(belly_line=-0.05, belly_soft=0.18, cheek=(0.7, -1.55, 0.44), cheek_r=0.22, rays=0.5, fin_edge=0.35), tris=3400)


LAYERS = [
    ("GrassRoots", [bunny, mole, hedgehog, golden_hamster]),
    ("ClayBurrows", [meerkat, fox, armadillo, honey_badger]),
    ("StoneCaves", [bat, raccoon, pangolin, cave_bear]),
    ("HiddenLake", [cave_frog, axolotl, platypus, albino_crocodile]),
    ("CrystalCaverns", [quartz_lizard, gem_tortoise, crystal_deer, diamond_rhino]),
    ("DinoValley", [raptor, stegosaurus, triceratops, t_rex]),
    ("MagmaCore", [lava_salamander, ember_fox, magma_bear, phoenix, core_dragon]),
]

ANIMALS = {}
for _layer, _fns in LAYERS:
    for _fn in _fns:
        _s = _fn()
        _s["layer"] = _layer
        ANIMALS[_s["name"]] = _s
