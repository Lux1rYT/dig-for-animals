"""Leaderboard concepts: preview-only helpers (mock text on a board's face, player-eye shots).

Nothing here is exported or shipped. The mock text is made of Blender FONT objects outside the Piece, so the GLB
never contains it; it exists only so a review render shows how big ten rows come out on a face. Names and numbers
are made up for scale; in the game every value comes from the server and the text is a SurfaceGui.

Use inside a concept module's build(p) (the scene already exists then):
    import lb_preview as LP
    LP.mock_board("Money", centre=(0, -1.0, 7.0), aim=(0, -1, 0), width=7.0, height=9.0, title="COIN HOARD")
    LP.mock_title(centre, aim, width, height, "COIN HOARD")      # a separate title plate
All positions and sizes are Roblox studs in the kit frame (front = -Y, up = +Z).
"""
import math

import bpy
from mathutils import Matrix, Vector

NAMES = ["MoleKing", "DirtDasher", "PawPrints22", "BurrowBee", "SpadeSam", "PebblePip", "RootRunner", "TunnelTess",
         "LanternLu", "GritGopher", "ClayClaw", "MuddyMo"]
VALUES = {
    "Money": ["9.81B", "4.20B", "1.73B", "802M", "655M", "410M", "97.2M", "51.0M", "8.40M", "990K"],
    "Playtime": ["412h", "388h", "301h", "254h", "199h", "151h", "97h", "64h", "40h", "22h"],
    "Diggers": ["18.2K", "12.9K", "9,804", "7,311", "5,020", "3,876", "2,450", "1,902", "877", "415"],
}
CAP = 0.72  # cap height of Blender's built-in font as a share of its size (measured roughly)
_MATS = {}


def _mat(hexc):
    if hexc not in _MATS:
        h = hexc.lstrip("#")
        rgb = tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))
        lin = tuple((v / 12.92) if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4 for v in rgb)
        m = bpy.data.materials.new("Preview" + h)
        m.use_nodes = True
        bsdf = m.node_tree.nodes.get("Principled BSDF")
        bsdf.inputs["Base Color"].default_value = (*lin, 1.0)
        bsdf.inputs["Emission Color"].default_value = (*lin, 1.0)
        bsdf.inputs["Emission Strength"].default_value = 0.6
        bsdf.inputs["Roughness"].default_value = 1.0
        _MATS[hexc] = m
    return _MATS[hexc]


def frame(aim):
    """(right, up, out) unit vectors of a face whose outward normal is `aim` (the face stands upright)."""
    z = Vector(aim).normalized()
    up = Vector((0, 0, 1))
    y = (up - up.dot(z) * z)
    y = y.normalized() if y.length > 1e-6 else Vector((0, 1, 0))
    x = y.cross(z)
    return x, y, z


def _text(name, body, letter, at, aim, align="LEFT", colour="#2A1E12"):
    cu = bpy.data.curves.new(name, "FONT")
    cu.body = body
    cu.size = letter / CAP
    cu.align_x = align
    cu.align_y = "CENTER"
    ob = bpy.data.objects.new(name, cu)
    x, y, z = frame(aim)
    rot = Matrix((x, y, z)).transposed().to_4x4()
    ob.matrix_world = Matrix.Translation(Vector(at)) @ rot
    cu.materials.append(_mat(colour))
    bpy.context.scene.collection.objects.link(ob)
    return ob


def mock_title(centre, aim, width, height, text, colour="#2A1E12", fill=0.62, tag="Title"):
    """One big word or two across a title plate. Returns the letter height used."""
    x, y, z = frame(aim)
    letter = min(height * fill, (width * 0.9) / max(1, len(text) * 0.78))
    at = Vector(centre) + z * 0.03
    _text(f"Preview{tag}_{text[:12]}", text, letter, at, aim, "CENTER", colour)
    return round(letter, 3)


def mock_board(stat, centre, aim, width, height, title=None, rows=10, footer="You: #57", colour="#2A1E12",
               title_share=0.15, footer_share=0.09, margin=0.07):
    """Mock rows over a list face: an optional title line, `rows` rows (place, name, value) and a footer.
    Returns the letter heights used ({"title", "row", "footer"}, studs) and the row pitch."""
    x, y, z = frame(aim)
    c = Vector(centre) + z * 0.03
    m = margin * min(width, height)
    iw, ih = width - 2 * m, height - 2 * m
    th = ih * title_share if title else 0.0
    fh = ih * footer_share if footer else 0.0
    pitch = (ih - th - fh) / rows
    row = min(pitch * 0.6, iw / (22 * 0.6))
    top = ih / 2
    out = {"row": round(row, 3), "pitch": round(pitch, 3)}
    if title:
        t = min(th * 0.7, iw * 0.95 / max(1, len(title) * 0.78))
        _text(f"Preview{stat}_title", title, t, c + y * (top - th / 2), aim, "CENTER", colour)
        out["title"] = round(t, 3)
    values = VALUES.get(stat, VALUES["Diggers"])
    for i in range(rows):
        v = top - th - pitch * (i + 0.5)
        _text(f"Preview{stat}_r{i + 1}", f"{i + 1}  {NAMES[i % len(NAMES)]}", row, c + x * (-iw / 2) + y * v, aim, "LEFT", colour)
        _text(f"Preview{stat}_v{i + 1}", values[i % len(values)], row, c + x * (iw / 2) + y * v, aim, "RIGHT", colour)
    if footer:
        f = min(fh * 0.6, iw / max(1, len(footer) * 0.62))
        _text(f"Preview{stat}_footer", footer, f, c + y * (-top + fh / 2), aim, "CENTER", colour)
        out["footer"] = round(f, 3)
    return out


def phone_pixels(letter, distance, screen=720.0):
    """The vault's rule of thumb (Modelling to the Roblox Camera and Player Scale): pixels on a 720-pixel-high phone
    screen of a letter `letter` studs high seen from `distance` studs (default field of view)."""
    return letter * screen / (1.40 * distance)
