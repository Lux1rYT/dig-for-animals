"""Dig for Animals: small helpers for writing creature specs for lihfolk_creature.py.

Conventions (from the LihFolk creature pipeline): 1 unit = 1 stud, the creature faces -Y, +Z is up, parts are
written for x >= 0 and mirrored. Tags: "fin" parts get the fin colours (ears, wings, plates, spikes, shells),
"lip" parts get the single accent colour (nose, beak, horn, inner ear, mask).
Family look, shared by every animal: big head, big glossy eyes, blush, soft belly, feet at about z = -0.95.
"""
import colorsys


def E(name, c, r, k=0.1, **kw):
    return {"name": name, "type": "ellipsoid", "c": list(c), "r": list(r), "k": k, **kw}


def C(name, a, b, r, k=0.1, **kw):
    return {"name": name, "type": "cone", "a": list(a), "b": list(b), "r": list(r), "k": k, **kw}


def F(name, root, tip, r, t=(0.12, 0.1), normal=(0, -1, 0), bend=0.0, k=0.08, tag="fin", **kw):
    d = {"name": name, "type": "fin", "root": list(root), "tip": list(tip), "r": list(r), "t": list(t),
         "normal": list(normal), "bend": bend, "k": k, **kw}
    if tag:
        d["tag"] = tag
    return d


def L(name, stations, caps=(0.3, 0.4), **kw):
    return {"name": name, "type": "loft", "stations": [list(s) for s in stations], "caps": list(caps), **kw}


def body(length=1.7, w=0.9, h=0.82, z=-0.05, y0=-0.45, rump=0.74, caps=(0.3, 0.45)):
    """A rounded torso along Y from y0 to y0 + length, widest just behind the shoulders, with a round rump."""
    return L("body", [
        [y0, w * 0.8, h * 0.82, z - 0.06],
        [y0 + length * 0.36, w, h, z],
        [y0 + length * 0.74, w * 0.96, h * 0.95, z - 0.03],
        [y0 + length, w * rump, h * rump, z - 0.08],
    ], caps=caps)


def head(c=(0, -1.0, 0.58), r=(0.88, 0.8, 0.78), k=0.14):
    return E("head", c, r, k)


def legs4(front_y=-0.72, hind_y=0.8, x=0.44, top=-0.3, bottom=-0.74, r=(0.26, 0.23), hind_x=None, hind_r=None, lean=0.12):
    """Four stubby legs (two written, mirrored). The capsule ends at `bottom`; its round cap reaches bottom - r."""
    hx = x if hind_x is None else hind_x
    hr = r if hind_r is None else hind_r
    return [
        C("frontleg", (x, front_y, top), (x + 0.02, front_y - lean, bottom), r),
        C("hindleg", (hx, hind_y, top), (hx + 0.02, hind_y - lean * 0.5, bottom), hr),
    ]


def eyes(at=(0.46, -1.5, 0.66), dirn=(0.5, -1, 0.12), r=0.27, depth=0.75, seat=0.45, aim=0.3):
    return {"at": list(at), "dir": list(dirn), "r": r, "depth": depth, "seat": seat, "aim": aim}


# ----------------------------------------------------------------------------------------------- colours
def _rgb(h):
    h = h.lstrip("#")
    return [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]


def _hex(c):
    return "#" + "".join(f"{max(0, min(255, round(x * 255))):02X}" for x in c)


def mix(a, b, t):
    ca, cb = _rgb(a), _rgb(b)
    return _hex([ca[i] + (cb[i] - ca[i]) * t for i in range(3)])


def shade(h, value=1.0, sat=1.0):
    r, g, b = _rgb(h)
    hh, ss, vv = colorsys.rgb_to_hsv(r, g, b)
    return _hex(colorsys.hsv_to_rgb(hh, max(0, min(1, ss * sat)), max(0, min(1, vv * value))))


def palette(main, belly="#FFFFFF", back=None, fin=None, fin_tip=None, lip="#FF9FB4", eye="#2A1B14", eye_light=None,
            spot=None, blush="#FF9FB0", warm=None, rim="#CFE6F5", fin_ray=None, fin_edge=None):
    back = back or shade(main, 0.9, 1.15)
    fin = fin or shade(main, 0.95, 1.1)
    fin_tip = fin_tip or shade(fin, 0.85, 1.15)
    return {
        "main_front": main, "main_back": back, "belly": belly, "warm": warm or mix(main, "#FFF6DC", 0.6), "rim": rim,
        "spot": spot or back, "blush": blush, "fin_root": fin, "fin_tip": fin_tip, "lip": lip,
        "fin_ray": fin_ray or shade(fin_tip, 0.8, 1.1), "fin_edge": fin_edge or mix(fin_tip, "#FFFFFF", 0.5),
        "ao": shade(mix(main, back, 0.5), 0.62, 1.35), "highlight": "#FFFFFF",
        "eye_dark": eye, "eye_light": eye_light or mix(eye, "#FFFFFF", 0.28), "eye_glint": "#FFFFFF",
    }


def paint(belly_line=-0.25, spots=0.0, cheek=(0.56, -1.52, 0.3), cheek_r=0.26, rays=0.0, fin_edge=0.15, **kw):
    d = {"belly_line": belly_line, "spot_amt": spots, "cheek": list(cheek) if cheek else None, "cheek_r": cheek_r,
         "ray_amt": rays, "fin_edge_amt": fin_edge}
    d.update(kw)
    return d


def spec(name, parts, eyes_, pal, pnt, tris=2600, texture=512, spine=None):
    return {
        "name": name, "tris": tris, "texture": texture, "parts": parts, "eyes": eyes_, "palette": pal, "paint": pnt,
        "eye_segments": [16, 8],  # about 220 triangles an eye instead of 430: the budget goes to the body
        # The pipeline's rig needs a midline; these animals are exported static (motion is procedural in-game).
        "rig": {"spine": spine or [[0, -1.9, 0.4], [0, -0.85, 0.5], [0, 0.2, 0.0], [0, 1.0, 0.0], [0, 1.8, 0.05]], "body_index": 1},
    }
