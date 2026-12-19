"""Dig for Animals: the HUD button pictures as flat graphic icons (GUI round 18b, 2026-12-02).

Max turned down the 3D renders ("Lets try to create graphic images for the buttons instead"). These are our own
vector drawings in the simulator-icon manner: one thick ink outline round the whole shape, flat faces in two or three
tones (lit from the top left), hard white highlights. Nothing is traced or taken from any icon pack.

Each icon is an SVG (src/<name>.svg, 512 x 512), rendered by headless Microsoft Edge to out/<name>.png (1024 px,
transparent background). art/ui/make_ui_textures.py packs out/*.png into atlas_icons in place of the drawing of the
same name. out/_sheet.png shows every icon on its HUD button colour at three sizes.

    py art/ui/icons2d/build_icons2d.py [name ...]
"""
import math
import os
import shutil
import subprocess
import sys
import tempfile

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, "src")
OUT = os.path.join(HERE, "out")
EDGE = r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"

INK = "#22161E"
OUTLINE = 44  # the stroke round the silhouette: 22 px of ink outside the shape on the 512 canvas
LINE = 10  # inner ink lines
WHITE = "#FFFFFF"


# ------------------------------------------------------------------ helpers
def f(v):
    return f"{v:.1f}".rstrip("0").rstrip(".")


def pt(cx, cy, r, deg):
    a = math.radians(deg)
    return (cx + r * math.cos(a), cy + r * math.sin(a))


def xy(p):
    return f"{f(p[0])} {f(p[1])}"


def poly(points):
    return "M " + " L ".join(xy(p) for p in points) + " Z"


def lin(gid, stops, x1=0, y1=0, x2=0, y2=1):
    s = "".join(f'<stop offset="{o}" stop-color="{c}"/>' for o, c in stops)
    return f'<linearGradient id="{gid}" x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}">{s}</linearGradient>'


def rad(gid, stops, cx=0.5, cy=0.5, r=0.5):
    s = "".join(f'<stop offset="{o}" stop-color="{c}"/>' for o, c in stops)
    return f'<radialGradient id="{gid}" cx="{cx}" cy="{cy}" r="{r}">{s}</radialGradient>'


def circle_path(cx, cy, r):
    return f"M {f(cx + r)} {f(cy)} A {f(r)} {f(r)} 0 1 0 {f(cx - r)} {f(cy)} A {f(r)} {f(r)} 0 1 0 {f(cx + r)} {f(cy)} Z"


def arc(cx, cy, r, a0, a1):
    """An open arc path from angle a0 to a1 (degrees, clockwise on screen)."""
    large = 1 if (a1 - a0) % 360 > 180 else 0
    return f"M {xy(pt(cx, cy, r, a0))} A {f(r)} {f(r)} 0 {large} 1 {xy(pt(cx, cy, r, a1))}"


def hl(d, width=10, opacity=0.9):
    """A hard white highlight stroke."""
    return f'<path d="{d}" fill="none" stroke="{WHITE}" stroke-width="{width}" stroke-linecap="round" stroke-linejoin="round" opacity="{opacity}"/>'


def svg(defs, sil, art):
    return (
        '<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">\n'
        f"<defs>{defs}<g id=\"sil\">{sil}</g></defs>\n"
        f'<use href="#sil" fill="{INK}" stroke="{INK}" stroke-width="{OUTLINE}" stroke-linejoin="round" stroke-linecap="round"/>\n'
        f"{art}\n</svg>\n"
    )


def star_points(cx, cy, ro, ri, n=5, rot=-90):
    pts = []
    for i in range(n * 2):
        r = ro if i % 2 == 0 else ri
        pts.append(pt(cx, cy, r, rot + i * 180 / n))
    return pts


def faceted_star(cx, cy, ro, ri, light, dark, n=5, rot=-90):
    """A bevelled star: each point split into a lit half and a shaded half."""
    pts = star_points(cx, cy, ro, ri, n, rot)
    out = []
    for i in range(0, n * 2, 2):
        tip, left, right = pts[i], pts[i - 1], pts[(i + 1) % (n * 2)]
        out.append(f'<path d="{poly([(cx, cy), left, tip])}" fill="{light}"/>')
        out.append(f'<path d="{poly([(cx, cy), tip, right])}" fill="{dark}"/>')
    return "".join(out)


# ------------------------------------------------------------------ INDEX: the animal journal
def icon_book():
    defs = lin("cover", [(0, "#5CC3FF"), (1, "#2F80E8")]) + lin("gold", [(0, "#FFE57A"), (1, "#F6B12A")])
    F = 'x="92" y="60" width="260" height="356" rx="16"'
    B = 'x="136" y="92" width="260" height="356" rx="16"'
    side = poly([(352, 72), (386, 96), (386, 436), (352, 412)])
    bottom = poly([(104, 416), (352, 416), (386, 440), (138, 440)])
    ribbon = poly([(290, 404), (318, 404), (318, 474), (304, 461), (290, 474)])
    hinge = "M 108 60 L 136 60 L 136 416 L 108 416 Q 92 416 92 400 L 92 76 Q 92 60 108 60 Z"
    cap_top = "M 298 60 L 336 60 Q 352 60 352 76 L 352 114 Z"
    cap_bottom = "M 352 362 L 352 400 Q 352 416 336 416 L 298 416 Z"
    mx, my = 244, 236
    toes = [(-35, -36, -25), (-12, -54, -8), (12, -54, 8), (35, -36, 25)]
    paw = f'<ellipse cx="{mx}" cy="{my + 20}" rx="32" ry="26" fill="#7A3A12"/>' + "".join(
        f'<ellipse cx="{mx + dx}" cy="{my + dy + 20}" rx="12" ry="16" transform="rotate({r} {mx + dx} {my + dy + 20})" fill="#7A3A12"/>'
        for dx, dy, r in toes
    )
    sil = f'<rect {B}/><path d="{side}"/><path d="{bottom}"/><path d="{ribbon}"/><rect {F}/>'
    art = f"""
<rect {B} fill="#1B4C9C" stroke="{INK}" stroke-width="{LINE}"/>
<path d="{side}" fill="#FFF3D2" stroke="{INK}" stroke-width="6" stroke-linejoin="round"/>
<path d="M 364 98 L 364 414 M 375 106 L 375 422" stroke="#D9BF8C" stroke-width="5"/>
<path d="{bottom}" fill="#EBD5A6" stroke="{INK}" stroke-width="6" stroke-linejoin="round"/>
<path d="M 150 428 L 364 428" stroke="#C9AE7C" stroke-width="5"/>
<path d="{ribbon}" fill="#EE3E55" stroke="{INK}" stroke-width="{LINE}" stroke-linejoin="round"/>
<rect {F} fill="url(#cover)"/>
<path d="{hinge}" fill="#2462C8"/>
<path d="M 136 68 L 136 408" stroke="#8ED2FF" stroke-width="6"/>
<rect x="158" y="84" width="172" height="308" rx="12" fill="none" stroke="#2A6FD8" stroke-width="6"/>
<path d="{cap_top}" fill="url(#gold)" stroke="{INK}" stroke-width="8" stroke-linejoin="round"/>
<path d="{cap_bottom}" fill="url(#gold)" stroke="{INK}" stroke-width="8" stroke-linejoin="round"/>
<circle cx="{mx}" cy="{my}" r="80" fill="url(#gold)" stroke="{INK}" stroke-width="{LINE}"/>
<circle cx="{mx}" cy="{my}" r="62" fill="none" stroke="#E39A1E" stroke-width="6"/>
{paw}
<rect {F} fill="none" stroke="{INK}" stroke-width="{LINE}"/>
<rect x="150" y="72" width="88" height="10" rx="5" fill="{WHITE}" opacity="0.85"/>
<rect x="250" y="72" width="22" height="10" rx="5" fill="{WHITE}" opacity="0.85"/>
<rect x="100" y="84" width="8" height="160" rx="4" fill="{WHITE}" opacity="0.45"/>
{hl(arc(mx, my, 48, 180, 250), 9)}
"""
    return svg(defs, sil, art)


# ------------------------------------------------------------------ SHOVELS and DIG: the spade
GRIP = "M 216 40 L 296 40 Q 318 40 311 62 L 284 128 L 228 128 L 201 62 Q 194 40 216 40 Z M 230 62 L 282 62 L 265 104 L 247 104 Z"
BLADE = "M 178 338 L 334 338 L 334 418 Q 334 474 256 508 Q 178 474 178 418 Z"
SHOVEL_T = "rotate(40 256 274)"


def shovel_defs():
    return lin("woodL", [(0, "#F7BC74"), (1, "#E9A055")]) + lin("steel", [(0, "#F1F6FC"), (1, "#D3DFEC")])


def shovel_sil():
    return (
        f'<g transform="{SHOVEL_T}"><path d="{GRIP}" fill-rule="evenodd"/><rect x="238" y="110" width="36" height="210"/>'
        f'<path d="{BLADE}"/><rect x="226" y="302" width="60" height="44" rx="10"/></g>'
    )


def shovel_art():
    return f"""
<g transform="{SHOVEL_T}">
<path d="{GRIP}" fill-rule="evenodd" fill="url(#woodL)" stroke="{INK}" stroke-width="{LINE}" stroke-linejoin="round"/>
<path d="M 256 104 L 265 104 L 284 128 L 256 128 Z" fill="#C46F33"/>
<rect x="238" y="110" width="36" height="210" fill="#F4B36A"/>
<rect x="256" y="110" width="18" height="210" fill="#C9783A"/>
<rect x="238" y="110" width="36" height="210" fill="none" stroke="{INK}" stroke-width="{LINE}"/>
<path d="{BLADE}" fill="url(#steel)"/>
<path d="M 256 338 L 334 338 L 334 418 Q 334 474 256 508 Z" fill="#A9BBD1"/>
<path d="M 178 338 L 334 338 L 334 358 L 178 358 Z" fill="#8FA3BD" opacity="0.55"/>
<path d="{BLADE}" fill="none" stroke="{INK}" stroke-width="{LINE}" stroke-linejoin="round"/>
<rect x="226" y="302" width="60" height="44" rx="10" fill="#DCE5F0"/>
<path d="M 256 302 L 276 302 Q 286 302 286 312 L 286 336 Q 286 346 276 346 L 256 346 Z" fill="#9EB0C7"/>
<rect x="226" y="302" width="60" height="44" rx="10" fill="none" stroke="{INK}" stroke-width="8"/>
{hl("M 200 372 L 200 418 Q 200 452 226 478", 12)}
{hl("M 246 128 L 246 296", 7, 0.75)}
{hl("M 222 52 L 262 52", 7, 0.8)}
{hl("M 236 312 L 236 336", 6, 0.8)}
</g>"""


def icon_shovel():
    return svg(shovel_defs(), shovel_sil(), shovel_art())


def clod(cx, cy, r, seed):
    pts = []
    for i in range(7):
        a = i * 360 / 7 + seed * 23
        k = 0.78 + 0.22 * math.sin(seed * 1.7 + i * 2.3)
        pts.append(pt(cx, cy, r * k, a))
    return poly(pts)


def icon_dig():
    mound = (
        "M 30 486 Q 26 420 88 404 Q 116 364 166 378 Q 206 350 248 384 Q 302 380 320 430 Q 338 452 332 486 Z"
    )
    clods = [(356, 350, 21, 1), (304, 312, 15, 2), (64, 346, 15, 3)]
    defs = shovel_defs() + lin("soil", [(0, "#C4844B"), (1, "#8E5529")])
    sil = shovel_sil() + f'<path d="{mound}"/>' + "".join(f'<path d="{clod(x, y, r, s)}"/>' for x, y, r, s in clods)
    art = shovel_art() + f"""
<path d="{mound}" fill="url(#soil)" stroke="{INK}" stroke-width="{LINE}" stroke-linejoin="round"/>
<path d="M 40 470 Q 180 488 324 468 L 330 486 L 32 486 Z" fill="#74431F" opacity="0.7"/>
<ellipse cx="118" cy="444" rx="13" ry="8" fill="#6E3F1E"/>
<ellipse cx="210" cy="454" rx="10" ry="7" fill="#6E3F1E"/>
<ellipse cx="272" cy="436" rx="9" ry="6" fill="#6E3F1E"/>
<ellipse cx="168" cy="420" rx="7" ry="5" fill="#6E3F1E"/>
{hl("M 66 418 Q 88 404 112 402", 9, 0.55)}
{hl("M 150 390 Q 170 382 192 384", 8, 0.5)}
""" + "".join(
        f'<path d="{clod(x, y, r, s)}" fill="#A8693A" stroke="{INK}" stroke-width="8" stroke-linejoin="round"/>'
        f'<circle cx="{x - r * 0.3}" cy="{y - r * 0.3}" r="{r * 0.22}" fill="{WHITE}" opacity="0.6"/>'
        for x, y, r, s in clods
    )
    return svg(defs, sil, art)


# ------------------------------------------------------------------ SHOP: the treasure chest
def coin(cx, cy, r):
    return (
        f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="#FFD23F" stroke="{INK}" stroke-width="{LINE}"/>'
        f'<circle cx="{cx}" cy="{cy}" r="{r - 13}" fill="none" stroke="#E8A21F" stroke-width="7"/>'
        + faceted_star(cx, cy + 1, r * 0.42, r * 0.19, "#F6B52B", "#E3961B")
        + hl(arc(cx, cy, r - 13, 195, 250), 7)
    )


def icon_chest():
    lid = "M 70 238 L 70 196 Q 70 104 256 104 Q 442 104 442 196 L 442 238 Z"
    body = 'x="70" y="230" width="372" height="206" rx="20"'
    defs = (
        lin("lid", [(0, "#F0A35C"), (1, "#C9722F")])
        + lin("box", [(0, "#D8823E"), (1, "#B05F26")])
        + lin("band", [(0, "#FFE16A"), (1, "#F4AE27")])
        + f'<clipPath id="chestClip"><path d="{lid}"/><rect {body}/></clipPath>'
    )
    corner_l = "M 70 384 L 102 384 Q 116 384 116 398 L 116 436 L 90 436 Q 70 436 70 416 Z"
    corner_r = "M 442 384 L 410 384 Q 396 384 396 398 L 396 436 L 422 436 Q 442 436 442 416 Z"
    coins = [(400, 420, 52), (326, 444, 40)]
    sil = (
        f'<path d="{lid}"/><rect {body}/><rect x="62" y="222" width="388" height="36" rx="10"/>'
        + "".join(f'<circle cx="{x}" cy="{y}" r="{r}"/>' for x, y, r in coins)
    )
    straps = "".join(
        f'<rect x="{x}" y="96" width="40" height="346" fill="url(#band)"/><rect x="{x + 26}" y="96" width="14" height="346" fill="#E39A1E"/>'
        f'<path d="M {x} 96 L {x} 442 M {x + 40} 96 L {x + 40} 442" stroke="{INK}" stroke-width="8"/>'
        f'<circle cx="{x + 20}" cy="300" r="7" fill="#B8761A"/><circle cx="{x + 20}" cy="392" r="7" fill="#B8761A"/>'
        for x in (118, 354)
    )
    art = f"""
<path d="{lid}" fill="url(#lid)"/>
<path d="M 82 170 Q 256 116 430 170" fill="none" stroke="#A85A25" stroke-width="6"/>
<rect {body} fill="url(#box)"/>
<path d="M 70 304 L 442 304 M 70 370 L 442 370" stroke="#8E461C" stroke-width="6"/>
<g clip-path="url(#chestClip)">{straps}</g>
<path d="{lid}" fill="none" stroke="{INK}" stroke-width="{LINE}" stroke-linejoin="round"/>
<rect {body} fill="none" stroke="{INK}" stroke-width="{LINE}"/>
<rect x="62" y="222" width="388" height="36" rx="10" fill="url(#band)" stroke="{INK}" stroke-width="{LINE}"/>
<rect x="66" y="242" width="380" height="12" rx="6" fill="#E39A1E"/>
<path d="{corner_l}" fill="url(#band)" stroke="{INK}" stroke-width="8" stroke-linejoin="round"/><circle cx="93" cy="410" r="6" fill="#B8761A"/>
<path d="{corner_r}" fill="url(#band)" stroke="{INK}" stroke-width="8" stroke-linejoin="round"/>
<rect x="212" y="220" width="88" height="104" rx="16" fill="url(#band)" stroke="{INK}" stroke-width="{LINE}"/>
<rect x="272" y="226" width="22" height="92" rx="8" fill="#E39A1E"/>
<circle cx="256" cy="262" r="13" fill="{INK}"/>
<path d="M 248 268 L 264 268 L 268 298 L 244 298 Z" fill="{INK}"/>
{hl("M 108 160 Q 150 126 214 116", 12)}
{hl("M 232 116 L 246 115", 12)}
{hl("M 84 266 L 84 360", 8, 0.5)}
{hl("M 222 234 L 222 262", 7, 0.8)}
{"".join(coin(x, y, r) for x, y, r in coins)}
"""
    return svg(defs, sil, art)


# ------------------------------------------------------------------ REBIRTH: two arrows round a star
def arrow_path(cx, cy, ri, ro, a0, a1, a_tip, wing, dy=0):
    s, e = pt(cx, cy + dy, ro, a0), pt(cx, cy + dy, ro, a1)
    w1, tip, w2 = pt(cx, cy + dy, ro + wing, a1), pt(cx, cy + dy, (ri + ro) / 2, a_tip), pt(cx, cy + dy, ri - wing, a1)
    ie, i0 = pt(cx, cy + dy, ri, a1), pt(cx, cy + dy, ri, a0)
    return (
        f"M {xy(s)} A {ro} {ro} 0 0 1 {xy(e)} L {xy(w1)} L {xy(tip)} L {xy(w2)} L {xy(ie)} "
        f"A {ri} {ri} 0 0 0 {xy(i0)} Z"
    )


def icon_rebirth():
    cx, cy, ri, ro, wing, depth = 256, 244, 112, 184, 22, 22
    arrows = [(192, 318, 354), (12, 138, 174)]
    defs = lin("arrow", [(0, "#FFEC7E"), (1, "#FFC233")])
    sil = "".join(
        f'<path d="{arrow_path(cx, cy, ri, ro, a0, a1, at, wing)}"/><path d="{arrow_path(cx, cy, ri, ro, a0, a1, at, wing, depth)}"/>'
        for a0, a1, at in arrows
    ) + f'<path d="{poly(star_points(cx, cy, 72, 32))}"/><path d="{poly(star_points(cx, cy + 14, 72, 32))}"/>'
    art = "".join(
        f'<path d="{arrow_path(cx, cy, ri, ro, a0, a1, at, wing, depth)}" fill="#DE8A16" stroke="{INK}" stroke-width="{LINE}" stroke-linejoin="round"/>'
        for a0, a1, at in arrows
    )
    art += "".join(
        f'<path d="{arrow_path(cx, cy, ri, ro, a0, a1, at, wing)}" fill="url(#arrow)" stroke="{INK}" stroke-width="{LINE}" stroke-linejoin="round"/>'
        + hl(arc(cx, cy, 168, a0 + 14, a1 - 4), 10, 0.6)
        for a0, a1, at in arrows
    )
    art += (
        f'<path d="{poly(star_points(cx, cy + 14, 72, 32))}" fill="#6B3FC0" stroke="{INK}" stroke-width="8" stroke-linejoin="round"/>'
        + faceted_star(cx, cy, 72, 32, WHITE, "#E2D2FF")
        + f'<path d="{poly(star_points(cx, cy, 72, 32))}" fill="none" stroke="{INK}" stroke-width="8" stroke-linejoin="round"/>'
    )
    return svg(defs, sil, art)


# ------------------------------------------------------------------ QUESTS: the scroll with a tick
def icon_scroll():
    top = 'x="94" y="70" width="324" height="64" rx="32"'
    bot = 'x="94" y="378" width="324" height="64" rx="32"'
    paper = 'x="120" y="110" width="272" height="292"'
    check = "M 164 270 L 226 330 L 352 196"
    defs = lin("roll", [(0, "#F7DA97"), (1, "#D8A257")]) + lin("paper", [(0, "#FFF9E6"), (1, "#F3DDAA")])

    def ends(y):
        return "".join(
            f'<ellipse cx="{x}" cy="{y}" rx="15" ry="27" fill="#C68B44" stroke="{INK}" stroke-width="6"/>'
            f'<path d="M {x} {y - 10} A 9 11 0 1 1 {x - 8} {y + 4}" fill="none" stroke="#8E5A26" stroke-width="4"/>'
            for x in (112, 400)
        )

    sil = f"<rect {paper}/><rect {top}/><rect {bot}/>"
    art = f"""
<rect {paper} fill="url(#paper)" stroke="{INK}" stroke-width="{LINE}"/>
<rect x="362" y="114" width="26" height="284" fill="#EBCF94" opacity="0.85"/>
<path d="M 156 168 L 300 168 M 156 206 L 262 206" stroke="#D7B57C" stroke-width="12" stroke-linecap="round"/>
<path d="{check}" fill="none" stroke="{INK}" stroke-width="80" stroke-linecap="round" stroke-linejoin="round" transform="translate(0 7)"/>
<path d="{check}" fill="none" stroke="#2A8F2E" stroke-width="56" stroke-linecap="round" stroke-linejoin="round" transform="translate(0 12)"/>
<path d="{check}" fill="none" stroke="#5BD33E" stroke-width="56" stroke-linecap="round" stroke-linejoin="round"/>
{hl("M 240 312 L 340 202", 9, 0.6)}
<rect {top} fill="url(#roll)" stroke="{INK}" stroke-width="{LINE}"/>
<rect {bot} fill="url(#roll)" stroke="{INK}" stroke-width="{LINE}"/>
{ends(102)}{ends(410)}
{hl("M 140 84 L 300 84", 9, 0.75)}
{hl("M 140 392 L 250 392", 8, 0.6)}
"""
    return svg(defs, sil, art)


# ------------------------------------------------------------------ ODDS: the magnifier over a clover
LEAF = "M 0 -4 C -10 -14 -34 -22 -32 -42 C -30 -60 -8 -62 0 -48 C 8 -62 30 -60 32 -42 C 34 -22 10 -14 0 -4 Z"


def icon_magnifier():
    cx, cy, R, r = 206, 204, 150, 112
    hx, hy = pt(cx, cy, 140, 45)
    handle = (
        f'<g transform="translate({f(hx)} {f(hy)}) rotate(45)">'
        '<rect x="0" y="-36" width="50" height="72" rx="10"/><rect x="40" y="-34" width="138" height="68" rx="30"/></g>'
    )
    defs = (
        lin("rim", [(0, "#FFE066"), (1, "#F3A021")])
        + rad("lens", [(0, "#F2FCFF"), (1, "#86D9F6")], cx=0.38, cy=0.35, r=0.75)
        + lin("grip", [(0, "#FF6A75"), (1, "#C8233A")])
    )
    leaves = "".join(
        f'<g transform="translate({cx} {cy + 8}) rotate({a})"><path d="{LEAF}" fill="#5FCF3C" stroke="{INK}" stroke-width="6" stroke-linejoin="round"/>'
        f'<path d="M 0 -10 L 0 -40" stroke="#3C9E2B" stroke-width="5" stroke-linecap="round"/></g>'
        for a in (0, 90, 180, 270)
    )
    sil = f'<path d="{circle_path(cx, cy, R)}"/>{handle}'
    art = f"""
<g transform="translate({f(hx)} {f(hy)}) rotate(45)">
<rect x="40" y="-34" width="138" height="68" rx="30" fill="url(#grip)" stroke="{INK}" stroke-width="{LINE}"/>
<rect x="52" y="6" width="116" height="22" rx="11" fill="#A81D33" opacity="0.55"/>
{hl("M 64 -20 L 150 -20", 9, 0.7)}
<rect x="0" y="-36" width="50" height="72" rx="10" fill="url(#rim)" stroke="{INK}" stroke-width="{LINE}"/>
<rect x="30" y="-30" width="14" height="60" rx="6" fill="#E39A1E"/>
</g>
<path d="{circle_path(cx, cy, R)} {circle_path(cx, cy, r)}" fill-rule="evenodd" fill="url(#rim)"/>
<circle cx="{cx}" cy="{cy}" r="{r + 9}" fill="none" stroke="#E38E17" stroke-width="9"/>
<circle cx="{cx}" cy="{cy}" r="{r}" fill="url(#lens)" stroke="{INK}" stroke-width="8"/>
<path d="M {cx} {cy + 10} Q {cx + 8} {cy + 52} {cx + 34} {cy + 70}" fill="none" stroke="#3C9E2B" stroke-width="11" stroke-linecap="round"/>
{leaves}
<circle cx="{cx}" cy="{cy + 8}" r="7" fill="#3C9E2B"/>
<circle cx="{cx}" cy="{cy}" r="{r}" fill="#BDEFFF" opacity="0.2"/>
{hl(arc(cx, cy, 84, 195, 250), 16)}
<circle cx="{f(pt(cx, cy, 84, 268)[0])}" cy="{f(pt(cx, cy, 84, 268)[1])}" r="9" fill="{WHITE}" opacity="0.9"/>
{hl(arc(cx, cy, 131, 200, 238), 9, 0.7)}
<circle cx="{cx}" cy="{cy}" r="{R}" fill="none" stroke="{INK}" stroke-width="{LINE}"/>
"""
    return svg(defs, sil, art)


# ------------------------------------------------------------------ the gift (daily rewards)
def icon_gift():
    body_front = 'x="104" y="250" width="236" height="200"'
    body_side = poly([(340, 250), (392, 212), (392, 412), (340, 450)])
    lid_front = 'x="84" y="186" width="276" height="76"'
    lid_top = poly([(84, 186), (136, 148), (412, 148), (360, 186)])
    lid_side = poly([(360, 186), (412, 148), (412, 224), (360, 262)])

    def band_on(x0, y0, dx, dy, t0, t1, h):
        """A vertical ribbon on a face running from (x0, y0) back along (dx, dy), between depths t0 and t1."""
        a = (x0 + dx * t0, y0 + dy * t0)
        b = (x0 + dx * t1, y0 + dy * t1)
        return poly([a, b, (b[0], b[1] + h), (a[0], a[1] + h)])

    loops = [(190, 116, -20), (308, 112, 20)]
    defs = (
        lin("teal", [(0, "#4FDCCF"), (1, "#25ABA4")])
        + lin("tealLid", [(0, "#62E6D9"), (1, "#36C3B9")])
        + lin("ribbon", [(0, "#FFE36B"), (1, "#F6B52B")])
    )
    bow = "".join(
        f'<ellipse cx="{x}" cy="{y}" rx="66" ry="42" transform="rotate({r} {x} {y})"/>' for x, y, r in loops
    ) + '<rect x="224" y="118" width="48" height="44" rx="16"/>'
    sil = (
        f'<rect {body_front}/><path d="{body_side}"/><rect {lid_front}/><path d="{lid_top}"/><path d="{lid_side}"/>{bow}'
    )
    art = f"""
<rect {body_front} fill="url(#teal)" stroke="{INK}" stroke-width="{LINE}"/>
<path d="{body_side}" fill="#1B8A86" stroke="{INK}" stroke-width="{LINE}" stroke-linejoin="round"/>
<rect x="196" y="262" width="52" height="188" fill="url(#ribbon)"/>
<rect x="232" y="262" width="16" height="188" fill="#E39A1E"/>
<path d="{band_on(340, 250, 52, -38, 0.38, 0.62, 200)}" fill="#D98E17"/>
<path d="M 196 262 L 196 450 M 248 262 L 248 450" stroke="{INK}" stroke-width="7"/>
<rect x="104" y="262" width="236" height="16" fill="#1E8F8A" opacity="0.6"/>
<rect {body_front} fill="none" stroke="{INK}" stroke-width="{LINE}"/>
<rect {lid_front} fill="url(#tealLid)" stroke="{INK}" stroke-width="{LINE}"/>
<path d="{lid_top}" fill="#86F0E4" stroke="{INK}" stroke-width="{LINE}" stroke-linejoin="round"/>
<path d="{lid_side}" fill="#22A19B" stroke="{INK}" stroke-width="{LINE}" stroke-linejoin="round"/>
<rect x="196" y="186" width="52" height="76" fill="url(#ribbon)" stroke="{INK}" stroke-width="7"/>
<rect x="232" y="190" width="14" height="68" fill="#E39A1E"/>
<path d="{poly([(196, 186), (248, 186), (300, 148), (248, 148)])}" fill="#FFE878" stroke="{INK}" stroke-width="7" stroke-linejoin="round"/>
<path d="{poly([(104, 171.6), (379.8, 171.6), (392.2, 162.4), (116.2, 162.4)])}" fill="#FFE878" stroke="{INK}" stroke-width="7" stroke-linejoin="round"/>
<path d="{band_on(360, 186, 52, -38, 0.38, 0.62, 76)}" fill="#D98E17" stroke="{INK}" stroke-width="6" stroke-linejoin="round"/>
{"".join(f'<ellipse cx="{x}" cy="{y}" rx="66" ry="42" transform="rotate({r} {x} {y})" fill="url(#ribbon)" stroke="{INK}" stroke-width="{LINE}"/>' for x, y, r in loops)}
{"".join(f'<ellipse cx="{x + (16 if x < 248 else -16)}" cy="{y + 4}" rx="32" ry="17" transform="rotate({r} {x} {y})" fill="#D98E17"/>' for x, y, r in loops)}
<rect x="224" y="118" width="48" height="44" rx="16" fill="#FFE36B" stroke="{INK}" stroke-width="{LINE}"/>
{hl("M 164 104 Q 180 94 200 92", 8, 0.8)}
{hl("M 286 92 Q 304 90 320 96", 8, 0.8)}
{hl("M 100 200 L 100 244", 8, 0.6)}
{hl("M 118 268 L 118 350", 8, 0.45)}
{hl("M 150 176 L 186 176", 7, 0.7)}
"""
    return svg(defs, sil, art)


# ------------------------------------------------------------------ settings: the gear
def gear_path(cx, cy, R, r, n=8, tip=10, root=15):
    d = ""
    for i in range(n):
        c = -90 + i * 360 / n
        rs, ts, te, re_ = pt(cx, cy, r, c - root), pt(cx, cy, R, c - tip), pt(cx, cy, R, c + tip), pt(cx, cy, r, c + root)
        d += (f"M {xy(rs)} " if i == 0 else f"L {xy(rs)} ") + f"L {xy(ts)} A {R} {R} 0 0 1 {xy(te)} L {xy(re_)} "
        nxt = pt(cx, cy, r, c + 360 / n - root)
        d += f"A {r} {r} 0 0 1 {xy(nxt)} "
    return d + "Z"


def icon_gear():
    cx, cy, R, r, hole, depth = 256, 240, 196, 152, 60, 22
    g = gear_path(cx, cy, R, r)
    g_d = gear_path(cx, cy + depth, R, r)
    half = poly([(cx + 320, cy - 320), (cx + 320, cy + 320), (cx - 320, cy + 320)])
    hub = f"{circle_path(cx, cy, 98)} {circle_path(cx, cy, hole)}"
    defs = (
        f'<clipPath id="gearClip"><path d="{g} {circle_path(cx, cy, hole)}" clip-rule="evenodd"/></clipPath>'
        f'<clipPath id="hubClip"><path d="{hub}" clip-rule="evenodd"/></clipPath>'
        f'<mask id="wall"><circle cx="{cx}" cy="{cy}" r="{hole}" fill="white"/><circle cx="{cx}" cy="{cy + depth}" r="{hole}" fill="black"/></mask>'
    )
    sil = f'<path d="{g_d} {circle_path(cx, cy + depth, hole)}" fill-rule="evenodd"/><path d="{g} {circle_path(cx, cy, hole)}" fill-rule="evenodd"/>'
    tooth_hl = "".join(hl(arc(cx, cy, R - 9, c - 7, c + 7), 8, 0.85) for c in (-180, -135, -90))
    art = f"""
<path d="{g_d} {circle_path(cx, cy + depth, hole)}" fill-rule="evenodd" fill="#6F7E99" stroke="{INK}" stroke-width="{LINE}" stroke-linejoin="round"/>
<path d="{g} {circle_path(cx, cy, hole)}" fill-rule="evenodd" fill="#E6EDF7"/>
<g clip-path="url(#gearClip)"><path d="{half}" fill="#B3C0D4"/></g>
<path d="{hub}" fill-rule="evenodd" fill="#F5F8FC"/>
<g clip-path="url(#hubClip)"><path d="{half}" fill="#CDD6E4"/></g>
<path d="{hub}" fill-rule="evenodd" fill="none" stroke="{INK}" stroke-width="8"/>
<rect x="{cx - hole}" y="{cy - hole}" width="{hole * 2}" height="{hole * 2}" fill="#4E5A70" mask="url(#wall)"/>
<path d="{g} {circle_path(cx, cy, hole)}" fill-rule="evenodd" fill="none" stroke="{INK}" stroke-width="{LINE}" stroke-linejoin="round"/>
{tooth_hl}
{hl(arc(cx, cy, 80, 200, 250), 9, 0.8)}
"""
    return svg(defs, sil, art)


# ------------------------------------------------------------------ round 19: the phones' MENU button
def icon_menu():
    """Four little tiles in the menu plates' colours: 'more buttons in here'."""
    tiles = [
        (78, 66, "#FF8A73", "#F25A47", "#B8362E"),
        (274, 66, "#8EEA5C", "#4FC63A", "#2E8A2A"),
        (78, 262, "#FFE16A", "#FFC22E", "#C98A16"),
        (274, 262, "#74CFFF", "#3A9CF0", "#1F62B8"),
    ]
    size, rx, depth = 160, 40, 18
    defs = "".join(lin(f"t{i}", [(0, top), (1, base)]) for i, (_, _, top, base, _) in enumerate(tiles))
    sil = "".join(
        f'<rect x="{x}" y="{y}" width="{size}" height="{size}" rx="{rx}"/><rect x="{x}" y="{y + depth}" width="{size}" height="{size}" rx="{rx}"/>'
        for x, y, *_ in tiles
    )
    art = ""
    for i, (x, y, _top, _base, side) in enumerate(tiles):
        art += (
            f'<rect x="{x}" y="{y + depth}" width="{size}" height="{size}" rx="{rx}" fill="{side}" stroke="{INK}" stroke-width="{LINE}"/>'
            f'<rect x="{x}" y="{y}" width="{size}" height="{size}" rx="{rx}" fill="url(#t{i})" stroke="{INK}" stroke-width="{LINE}"/>'
            f'<rect x="{x + 26}" y="{y + 20}" width="56" height="13" rx="6.5" fill="{WHITE}" opacity="0.85"/>'
            f'<rect x="{x + 92}" y="{y + 20}" width="16" height="13" rx="6.5" fill="{WHITE}" opacity="0.85"/>'
        )
    return svg(defs, sil, art)


def icon_arrow():
    """A chunky arrow pointing back (left): MENU's picture while the row is out."""
    d = "M 318 104 L 166 256 L 318 408"
    defs = lin("arrowW", [(0, "#FFFFFF"), (1, "#DCE3EE")])
    art = f"""
<path d="{d}" fill="none" stroke="{INK}" stroke-width="{108 + OUTLINE}" stroke-linecap="round" stroke-linejoin="round" transform="translate(0 9)"/>
<path d="{d}" fill="none" stroke="#8D9AB0" stroke-width="108" stroke-linecap="round" stroke-linejoin="round" transform="translate(0 18)"/>
<path d="{d}" fill="none" stroke="url(#arrowW)" stroke-width="108" stroke-linecap="round" stroke-linejoin="round"/>
{hl("M 285 95 L 190 189", 12, 0.9)}
"""
    return svg(defs, "", art)


# ------------------------------------------------------------------ round 20: MY ANIMALS (a bunny's face)
def icon_animals():
    """A bunny's face: the HUD's MY ANIMALS button (a paw would echo the INDEX book's paw)."""
    ears = [(194, 170, -12), (318, 170, 12)]
    head = 'cx="256" cy="336" rx="162" ry="138"'
    defs = (
        lin("fur", [(0, "#FFFFFF"), (1, "#F1ECF6")])
        + f'<clipPath id="headClip"><ellipse {head}/></clipPath>'
    )
    sil = "".join(f'<ellipse cx="{x}" cy="{y}" rx="48" ry="114" transform="rotate({r} {x} {y})"/>' for x, y, r in ears)
    sil += f"<ellipse {head}/>"
    art = ""
    for x, y, r in ears:
        art += (
            f'<ellipse cx="{x}" cy="{y}" rx="48" ry="114" transform="rotate({r} {x} {y})" fill="url(#fur)" stroke="{INK}" stroke-width="{LINE}"/>'
            f'<ellipse cx="{x}" cy="{y + 14}" rx="24" ry="80" transform="rotate({r} {x} {y})" fill="#FF9EB8"/>'
        )
    art += f"""
<ellipse {head} fill="url(#fur)"/>
<g clip-path="url(#headClip)"><ellipse cx="300" cy="372" rx="170" ry="140" fill="#DDD5E8" opacity="0.9"/><ellipse cx="236" cy="314" rx="160" ry="132" fill="url(#fur)"/></g>
<ellipse {head} fill="none" stroke="{INK}" stroke-width="{LINE}"/>
<ellipse cx="166" cy="384" rx="28" ry="17" fill="#FFB0C4" opacity="0.85"/>
<ellipse cx="346" cy="384" rx="28" ry="17" fill="#FFB0C4" opacity="0.85"/>
<ellipse cx="198" cy="326" rx="21" ry="28" fill="{INK}"/>
<ellipse cx="314" cy="326" rx="21" ry="28" fill="{INK}"/>
<circle cx="191" cy="315" r="8" fill="{WHITE}"/><circle cx="307" cy="315" r="8" fill="{WHITE}"/>
<path d="M 238 362 L 274 362 Q 280 362 276 369 L 262 384 Q 256 390 250 384 L 236 369 Q 232 362 238 362 Z" fill="#FF7FA0" stroke="{INK}" stroke-width="6" stroke-linejoin="round"/>
<path d="M 256 388 L 256 400 M 256 400 Q 244 414 230 404 M 256 400 Q 268 414 282 404" fill="none" stroke="{INK}" stroke-width="7" stroke-linecap="round"/>
{hl("M 132 296 Q 142 250 186 226", 12, 0.85)}
"""
    return svg(defs, sil, art)


# ------------------------------------------------------------------ round 20: the Robux SHOP's PASSES tab (a golden pass)
TICKET = (
    "M 112 146 L 400 146 A 26 26 0 0 1 426 172 L 426 222 A 34 34 0 0 0 426 290 L 426 340 A 26 26 0 0 1 400 366 "
    "L 112 366 A 26 26 0 0 1 86 340 L 86 290 A 34 34 0 0 0 86 222 L 86 172 A 26 26 0 0 1 112 146 Z"
)


def icon_pass():
    """A golden pass (a ticket with notched sides and a star), tilted: passes are yours forever."""
    t = "rotate(-12 256 256)"
    defs = lin("ticket", [(0, "#FFE57A"), (1, "#F6B12A")])
    sil = f'<g transform="{t}"><path d="{TICKET}"/><path d="{TICKET}" transform="translate(0 18)"/></g>'
    art = f"""
<g transform="{t}">
<path d="{TICKET}" transform="translate(0 18)" fill="#C98A16" stroke="{INK}" stroke-width="{LINE}" stroke-linejoin="round"/>
<path d="{TICKET}" fill="url(#ticket)" stroke="{INK}" stroke-width="{LINE}" stroke-linejoin="round"/>
<path d="M 178 166 L 178 346" stroke="#C98A16" stroke-width="8" stroke-dasharray="16 13" stroke-linecap="round"/>
<path d="M 112 340 L 400 340" stroke="#E7A322" stroke-width="10" stroke-linecap="round" opacity="0.7"/>
{faceted_star(304, 252, 74, 32, WHITE, "#FFF1BF")}
<path d="{poly(star_points(304, 252, 74, 32))}" fill="none" stroke="{INK}" stroke-width="8" stroke-linejoin="round"/>
<circle cx="132" cy="256" r="11" fill="#C98A16"/>
{hl("M 118 166 L 300 166", 12, 0.9)}
{hl("M 330 166 L 360 166", 12, 0.9)}
</g>
"""
    return svg(defs, sil, art)



def icon_next():
    """Round 21: a chunky arrow pointing on (right), for SKIP: icon_arrow mirrored (a rotated icon is not drawn inside a
    button, whose face clips its studs: Roblox ignores Rotation under a clipping frame)."""
    d = "M 194 104 L 346 256 L 194 408"
    defs = lin("arrowW", [(0, "#FFFFFF"), (1, "#DCE3EE")])
    art = f"""
<path d="{d}" fill="none" stroke="{INK}" stroke-width="{108 + OUTLINE}" stroke-linecap="round" stroke-linejoin="round" transform="translate(0 9)"/>
<path d="{d}" fill="none" stroke="#8D9AB0" stroke-width="108" stroke-linecap="round" stroke-linejoin="round" transform="translate(0 18)"/>
<path d="{d}" fill="none" stroke="url(#arrowW)" stroke-width="108" stroke-linecap="round" stroke-linejoin="round"/>
{hl("M 212 95 L 307 189", 12, 0.9)}
"""
    return svg(defs, "", art)


# ------------------------------------------------------------------ round 20, phase 4: the calendar (advent, daily)
def icon_calendar():
    """A calendar page: a red header held by two steel rings, a sprig of holly, a big 24 (the advent calendar's last
    door). Saved as icon_advent: round 3's icon_calendar stays on the daily rewards (Max approved that screen)."""
    page = "M 128 120 L 384 120 Q 420 120 420 156 L 420 412 Q 420 448 384 448 L 128 448 Q 92 448 92 412 L 92 156 Q 92 120 128 120 Z"
    header = "M 128 120 L 384 120 Q 420 120 420 156 L 420 214 L 92 214 L 92 156 Q 92 120 128 120 Z"
    rings = [(178, 70), (334, 70)]
    defs = (
        lin("pageG", [(0, "#FFFBF0"), (1, "#F1DFC0")])
        + lin("headG", [(0, "#FF7B6B"), (1, "#D83A3A")])
        + lin("ring", [(0, "#F1F6FC"), (1, "#A9BBD1")])
    )
    sil = f'<path d="{page}"/><path d="{page}" transform="translate(0 16)"/>' + "".join(
        f'<rect x="{x - 17}" y="{y}" width="34" height="96" rx="17"/>' for x, y in rings
    )
    leaves = [(352, 150, -30), (392, 168, 28)]
    art = f"""
<path d="{page}" transform="translate(0 16)" fill="#C9A878" stroke="{INK}" stroke-width="{LINE}" stroke-linejoin="round"/>
<path d="{page}" fill="url(#pageG)" stroke="{INK}" stroke-width="{LINE}" stroke-linejoin="round"/>
<path d="{header}" fill="url(#headG)" stroke="{INK}" stroke-width="{LINE}" stroke-linejoin="round"/>
<path d="M 100 204 L 412 204" stroke="#A82A2E" stroke-width="10"/>
{"".join(f'<circle cx="{x}" cy="156" r="20" fill="#7A1E22" stroke="{INK}" stroke-width="6"/>' for x, _ in rings)}
{"".join(f'<rect x="{x - 12}" y="{y}" width="24" height="90" rx="12" fill="url(#ring)" stroke="{INK}" stroke-width="8"/>' for x, y in rings)}
{"".join(f'<ellipse cx="{x}" cy="{y}" rx="34" ry="18" transform="rotate({r} {x} {y})" fill="#43B53A" stroke="{INK}" stroke-width="7"/><path d="M {x - 22} {y} L {x + 22} {y}" transform="rotate({r} {x} {y})" stroke="#2C7E27" stroke-width="5" stroke-linecap="round"/>' for x, y, r in leaves)}
{"".join(f'<circle cx="{x}" cy="{y}" r="13" fill="#E8333F" stroke="{INK}" stroke-width="6"/><circle cx="{x - 4}" cy="{y - 4}" r="4" fill="{WHITE}" opacity="0.9"/>' for x, y in [(360, 184), (384, 194), (370, 206)])}
<text x="256" y="408" text-anchor="middle" font-family="Arial Black, Arial, sans-serif" font-weight="900" font-size="168" fill="#E03A3A" stroke="{INK}" stroke-width="14" stroke-linejoin="round" paint-order="stroke">24</text>
{hl("M 118 236 L 118 330", 10, 0.6)}
{hl("M 130 134 L 150 134", 9, 0.8)}
"""
    return svg(defs, sil, art)



# ------------------------------------------------------------------ round 20, phase 4: Christmas art (Max: "make the
# advent calender more christmas themed!")
HOLLY_TOP = [(0, 0), (30, -36), (52, -28), (80, -60), (104, -42), (132, -62), (154, -36), (180, -34), (210, 0)]
HOLLY_BOTTOM = [(180, 34), (154, 36), (132, 62), (104, 42), (80, 60), (52, 28), (30, 36)]


def decor_holly():
    """A sprig of holly: two spiky leaves in a V and three red berries (corners of the advent calendar)."""
    leaf = poly(HOLLY_TOP + HOLLY_BOTTOM)
    half = poly(HOLLY_TOP)  # the upper half, in light
    turns = [("translate(256 316) rotate(-142)",), ("translate(256 316) rotate(-38)",)]
    defs = lin("holly", [(0, "#4FC23E"), (1, "#2A8A35")])
    berries = [(230, 326), (282, 326), (256, 290)]
    sil = "".join(f'<path d="{leaf}" transform="{t[0]}"/>' for t in turns) + "".join(f'<circle cx="{x}" cy="{y}" r="28"/>' for x, y in berries)
    out = ""
    for (t,) in turns:
        out += (f'<g transform="{t}"><path d="{leaf}" fill="#2A8A35" stroke="{INK}" stroke-width="{LINE}" stroke-linejoin="round"/>'
                f'<path d="{half}" fill="url(#holly)"/>'
                f'<path d="{leaf}" fill="none" stroke="{INK}" stroke-width="{LINE}" stroke-linejoin="round"/>'
                f'<path d="M 8 0 L 196 0" stroke="#1E6B2A" stroke-width="8" stroke-linecap="round"/></g>')
    out += "".join(f'<circle cx="{x}" cy="{y}" r="28" fill="#E8333F" stroke="{INK}" stroke-width="{LINE}"/>'
                   f'<circle cx="{x - 9}" cy="{y - 9}" r="8" fill="{WHITE}" opacity="0.9"/>' for x, y in berries)
    return svg(defs, sil, out)


# ------------------------------------------------------------------ round 20, phase 4: the pictures redrawn by hand
# Max: "make the images better because now they just look a little too 'Ai'". One drawing manner for the item pictures
# and the Christmas art: flat colours, one crisp shadow and one crisp light edge per part from the same top-left light
# (cel()), ink lines between parts, small deliberate glints only on shiny things, no soft gradients, no stray sparkles.
_CEL = [0]


def _rot(vx, vy, deg):
    a = math.radians(deg)
    return vx * math.cos(a) - vy * math.sin(a), vx * math.sin(a) + vy * math.cos(a)


def cel(shape, base, shadow, light, s=24, l=14, angle=0, line=LINE, ink=True):
    """One part: flat base, a shadow crescent on its lower right (the part minus itself moved up-left by s), a light
    crescent on its upper left (minus itself moved down-right by l), its ink line. `angle`: the rotation of the group
    the part sits in, so the light still comes from the screen's top left. Returns (defs, art)."""
    _CEL[0] += 1
    k = _CEL[0]
    gid = f"cel{k}"
    sx, sy = _rot(-s, -s, -angle)
    lx, ly = _rot(l, l, -angle)
    big = '<rect x="-700" y="-700" width="1912" height="1912" fill="white"/>'
    mu = 'maskUnits="userSpaceOnUse" x="-700" y="-700" width="1912" height="1912"'
    defs = (f'<g id="{gid}">{shape}</g>'
            f'<mask id="{gid}s" {mu}>{big}<use href="#{gid}" transform="translate({f(sx)} {f(sy)})" fill="black"/></mask>'
            f'<mask id="{gid}l" {mu}>{big}<use href="#{gid}" transform="translate({f(lx)} {f(ly)})" fill="black"/></mask>')
    art = (f'<use href="#{gid}" fill="{base}"/>'
           f'<use href="#{gid}" fill="{shadow}" mask="url(#{gid}s)"/>'
           f'<use href="#{gid}" fill="{light}" mask="url(#{gid}l)"/>')
    if ink:
        art += f'<use href="#{gid}" fill="none" stroke="{INK}" stroke-width="{line}" stroke-linejoin="round"/>'
    return defs, art


GREEN_LEAF = ("#5BC748", "#3C9A37", "#8EDF6E")


def icon_coin():
    """A gold coin: its ridged edge seen under the face, a raised rim, a spade stamped in the middle, one glint."""
    cx, cy, R, T = 256, 230, 178, 32
    face = f'<circle cx="{cx}" cy="{cy}" r="{R}"/>'
    edge = f'<circle cx="{cx}" cy="{cy + T}" r="{R}"/>'
    fd, fa = cel(face, "#FFC93B", "#ECA42A", "#FFE38A", s=24, l=14)
    ridges = "".join(
        f'<path d="M {f(cx + R * math.cos(math.radians(a)))} {f(cy + R * math.sin(math.radians(a)))} l 0 {T}" stroke="#A86F10" stroke-width="7" stroke-linecap="round"/>'
        for a in range(20, 161, 12))
    spade = ('<rect x="-12" y="-118" width="24" height="132" rx="12"/>'
             '<rect x="-46" y="-152" width="92" height="36" rx="16"/>'
             '<path d="M -52 0 L 52 0 L 52 56 Q 52 98 0 122 Q -52 98 -52 56 Z"/>')
    stamp = (f'<g transform="translate({cx} {cy + 6}) rotate(-30) scale(0.78)">'
             f'<g fill="#FFEAA8" transform="translate(-7 -7)">{spade}</g><g fill="#D98C16">{spade}</g></g>')
    art = (f'<circle cx="{cx}" cy="{cy + T}" r="{R}" fill="#D8901A" stroke="{INK}" stroke-width="{LINE}"/>{ridges}{fa}'
           f'<circle cx="{cx}" cy="{cy}" r="{R - 30}" fill="none" stroke="#E6A124" stroke-width="12"/>'
           f'<circle cx="{cx}" cy="{cy}" r="{R - 40}" fill="none" stroke="#FFE08A" stroke-width="5" opacity="0.8"/>'
           f'{stamp}{hl(arc(cx, cy, R - 56, 200, 236), 13, 0.95)}'
           f'<circle cx="{f(pt(cx, cy, R - 56, 248)[0])}" cy="{f(pt(cx, cy, R - 56, 248)[1])}" r="6" fill="{WHITE}" opacity="0.95"/>')
    return svg(fd, face + edge, art)


def icon_hammer():
    """Dig Power: a sledgehammer: a steel head with a bevelled top and end plates, a wooden handle, a wrapped grip."""
    ang = -38
    rot = f"rotate({ang} 256 280)"
    head = '<rect x="122" y="94" width="268" height="116" rx="22"/>'
    handle = '<rect x="234" y="198" width="44" height="236" rx="22"/>'
    grip = '<rect x="228" y="360" width="56" height="104" rx="20"/>'
    hd, ha = cel(head, "#B8C5D8", "#8796AE", "#E7EEF6", angle=ang)
    wd, wa = cel(handle, "#D08A47", "#A9652C", "#EDB27A", s=14, l=8, angle=ang)
    gd, ga = cel(grip, "#73432B", "#4E2716", "#98654A", s=14, l=8, angle=ang)
    bands = "".join(f'<path d="M 228 {y} L 284 {y - 16}" stroke="#4E2716" stroke-width="7"/>' for y in (384, 410, 436, 462))
    defs = hd + wd + gd + f'<clipPath id="gripClip">{grip}</clipPath>'
    art = (f'<g transform="{rot}">{wa}<path d="M 262 216 L 262 352" stroke="#A9652C" stroke-width="6" stroke-linecap="round"/>'
           f'{ga}<g clip-path="url(#gripClip)">{bands}</g>'
           f'<rect x="228" y="360" width="56" height="104" rx="20" fill="none" stroke="{INK}" stroke-width="{LINE}"/>'
           f'{ha}'
           f'<rect x="122" y="94" width="30" height="116" rx="12" fill="#97A6BD" stroke="{INK}" stroke-width="8"/>'
           f'<rect x="360" y="94" width="30" height="116" rx="12" fill="#97A6BD" stroke="{INK}" stroke-width="8"/>'
           f'<rect x="168" y="106" width="150" height="12" rx="6" fill="{WHITE}" opacity="0.9"/></g>')
    return svg(defs, f'<g transform="{rot}">{head}{handle}{grip}</g>', art)


HEART = "M 0 0 C -22 -22 -86 -44 -78 -104 C -72 -150 -16 -152 0 -112 C 16 -152 72 -150 78 -104 C 86 -44 22 -22 0 0 Z"


def icon_clover():
    """Luck: a four-leaf clover, heart-shaped leaves with the pale chevron real clover has, a curling stem."""
    cx, cy = 256, 220
    stem = "M 260 230 C 296 300 330 368 364 446"
    defs, leaves = "", ""
    for a in (45, 135, 225, 315):
        d, art = cel(f'<path d="{HEART}"/>', *GREEN_LEAF, s=18, l=10, angle=a)
        defs += d
        leaves += (f'<g transform="translate({cx} {cy}) rotate({a})">{art}'
                   f'<path d="M -40 -94 L 0 -66 L 40 -94" fill="none" stroke="#CDEFB0" stroke-width="13" stroke-linecap="round" stroke-linejoin="round"/>'
                   f'<path d="M 0 -8 L 0 -100" stroke="#3B8F33" stroke-width="6" stroke-linecap="round"/></g>')
    sil = (f'<path d="{stem}" fill="none" stroke-width="70" stroke-linecap="round"/>'
           + "".join(f'<path d="{HEART}" transform="translate({cx} {cy}) rotate({a})"/>' for a in (45, 135, 225, 315)))
    art = (f'<path d="{stem}" fill="none" stroke="{INK}" stroke-width="44" stroke-linecap="round"/>'
           f'<path d="{stem}" fill="none" stroke="#3C9A37" stroke-width="24" stroke-linecap="round"/>'
           f'<path d="M 268 246 C 300 306 330 370 360 438" fill="none" stroke="#6FD35A" stroke-width="7" stroke-linecap="round"/>'
           f'{leaves}<circle cx="{cx}" cy="{cy}" r="13" fill="#3C9A37" stroke="{INK}" stroke-width="6"/>')
    return svg(defs, sil, art)


def _frond(rot):
    return f'<path d="M -16 -6 Q -42 -80 -6 -150 Q 30 -84 16 -6 Z" transform="rotate({rot} 0 -6)"/>'


def snack_Carrot():
    """A carrot: a tapered orange root with its ridges, three leafy fronds."""
    ang = 32
    root = "M -70 0 Q -74 70 -42 176 Q -20 250 0 290 Q 16 250 38 176 Q 70 70 68 0 Q 0 -24 -70 0 Z"
    rd, ra = cel(f'<path d="{root}"/>', "#FF8A2B", "#DD5F1A", "#FFB46B", s=20, l=12, angle=ang)
    defs, fronds = rd, ""
    for r in (-30, 30, 0):
        d, art = cel(_frond(r), *GREEN_LEAF, s=12, l=8, angle=ang + r)
        defs += d
        fronds += art + f'<path d="M 0 -10 L {f(_rot(0, -120, r)[0])} {f(_rot(0, -120, r)[1] - 6)}" stroke="#3B8F33" stroke-width="5" stroke-linecap="round"/>'
    ridges = "".join(f'<path d="{d}" fill="none" stroke="{INK}" stroke-width="7" stroke-linecap="round"/>'
                     for d in ("M -56 70 Q -40 78 -24 72", "M 24 118 Q 40 124 54 114", "M -40 178 Q -28 184 -14 178", "M 8 226 Q 18 230 28 222"))
    tr = f"translate(240 188) rotate({ang})"
    sil = f'<g transform="{tr}"><path d="{root}"/>{_frond(-30)}{_frond(30)}{_frond(0)}</g>'
    art = f'<g transform="{tr}">{fronds}{ra}{ridges}</g>'
    return svg(defs, sil, art)


RAINBOW_BANDS = [("#F04848", 0.0), ("#FF9A2E", 0.18), ("#FFD83A", 0.35), ("#5FD04A", 0.52), ("#3F8CF0", 0.70), ("#A35BE8", 0.86)]
RAINBOW_SHADE = ("rgba(40,14,60,0.26)", "rgba(255,255,255,0.38)")  # the shadow and light over rainbow bands


def rainbow_stops(order=RAINBOW_BANDS):
    """Hard-edged stops: one flat band per colour (uneven widths, so the stripes never read as stamped)."""
    out = ""
    for i, (col, at) in enumerate(order):
        end = order[i + 1][1] if i + 1 < len(order) else 1.0
        out += f'<stop offset="{at}" stop-color="{col}"/><stop offset="{end}" stop-color="{col}"/>'
    return out


# Round 22c (Max, through the master chat: "remove the 'rainbow' carrot but keep the carrot. There should be another
# rainbow snack that gives 100x luck and max digging on the digging bar"): Max picked the Rainbow Cake from three
# candidates (cake, apple, mushroom; the other two are gone). Hand-drawn like the other snacks (cel()).

def snack_RainbowCake():
    """A slice of rainbow layer cake: the cut side in six uneven layers, cream frosting dripping over the cut edge, a
    cherry on top, the outer frosted side showing at the back."""
    side = [(84, 300), (424, 222), (424, 376), (84, 424)]
    top = [(84, 300), (292, 176), (424, 222)]
    back = [(424, 222), (452, 206), (452, 360), (424, 376)]
    # the layers run parallel to the cut's top edge: the gradient goes across them
    grad = f'<linearGradient id="cakeLayers" gradientUnits="userSpaceOnUse" x1="254" y1="262" x2="284" y2="394">{rainbow_stops()}</linearGradient>'
    sd, sa = cel(f'<path d="{poly(side)}"/>', "url(#cakeLayers)", *RAINBOW_SHADE, s=18, l=10)
    td, ta = cel(f'<path d="{poly(top)}"/>', "#FFF4E2", "#EBD7BE", "#FFFFFF", s=14, l=8)
    bd, ba = cel(f'<path d="{poly(back)}"/>', "#F4E2C8", "#D9C2A2", "#FFF4E2", s=10, l=6)
    # frosting drips over the cut edge, uneven lengths
    drips = ("M 84 300 L 424 222 L 424 246 Q 410 258 398 244 Q 388 232 372 248 Q 356 280 340 262 Q 326 246 304 258 "
             "Q 290 266 270 268 Q 252 300 236 276 Q 222 262 200 282 Q 186 294 168 290 Q 152 320 136 296 Q 120 284 104 306 "
             "Q 94 320 84 318 Z")
    dd, da = cel(f'<path d="{drips}"/>', "#FFF4E2", "#EBD7BE", "#FFFFFF", s=8, l=6)
    cherry = f'<circle cx="318" cy="170" r="34"/>'
    cd, ca = cel(cherry, "#E8343C", "#B0202A", "#FF7A7E", s=12, l=8)
    stem = f'<path d="M 324 140 Q 330 96 366 76" fill="none" stroke="#4C7A2C" stroke-width="9" stroke-linecap="round"/>'
    art = (ba + sa + ta + da + ca + stem
           + f'<path d="{poly(side)}" fill="none" stroke="{INK}" stroke-width="{LINE}" stroke-linejoin="round"/>'
           + f'<ellipse cx="304" cy="158" rx="9" ry="6" transform="rotate(-30 304 158)" fill="{WHITE}" opacity="0.95"/>')
    sil = f'<path d="{poly(side)}"/><path d="{poly(top)}"/><path d="{poly(back)}"/>{cherry}<path d="M 324 140 Q 330 96 366 76" stroke="black" stroke-width="20"/>'
    return svg(grad + sd + td + bd + dd + cd, sil, art)


def snack_Berries():
    """Blueberries: three round berries, each with its little crown, and a leaf."""
    berries = [(262, 196, 86), (190, 302, 90), (326, 302, 84)]
    leaf = "M 0 0 Q 40 -36 98 -8 Q 46 28 0 0 Z"
    ld, la = cel(f'<path d="{leaf}"/>', *GREEN_LEAF, s=10, l=6, angle=-22)
    defs, art = ld, f'<g transform="translate(286 116) rotate(-22)">{la}<path d="M 6 -2 L 84 -8" stroke="#3B8F33" stroke-width="5" stroke-linecap="round"/></g>'
    for x, y, r in berries:
        d, a = cel(f'<circle cx="{x}" cy="{y}" r="{r}"/>', "#4E72E6", "#3451B5", "#86A2F7", s=22, l=12)
        defs += d
        crown = poly(star_points(x - r * 0.2, y - r * 0.52, 22, 10))
        art += (a + f'<path d="{crown}" fill="#24366F" stroke="{INK}" stroke-width="6" stroke-linejoin="round"/>'
                + f'<ellipse cx="{f(x - r * 0.5)}" cy="{f(y - r * 0.05)}" rx="9" ry="14" transform="rotate(18 {f(x - r * 0.5)} {f(y - r * 0.05)})" fill="{WHITE}" opacity="0.9"/>')
    sil = "".join(f'<circle cx="{x}" cy="{y}" r="{r}"/>' for x, y, r in berries) + f'<path d="{leaf}" transform="translate(286 116) rotate(-22)"/>'
    return svg(defs, sil, art)


def snack_GoldenTruffle():
    """A golden truffle: a knobbly lump (bumps round a core), pitted like a real truffle, gold, one crisp glint."""
    cx, cy = 256, 262
    # irregular knobs (even spacing read as a stamped flower)
    bumps = list(zip((0, 38, 70, 112, 150, 186, 222, 262, 300, 330), (128, 140, 122, 138, 130, 142, 124, 136, 128, 132), (62, 54, 66, 50, 60, 56, 64, 52, 58, 60)))
    lump = f'<circle cx="{cx}" cy="{cy}" r="150"/>' + "".join(
        f'<circle cx="{f(pt(cx, cy, d, a)[0])}" cy="{f(pt(cx, cy, d, a)[1])}" r="{r}"/>' for a, d, r in bumps)
    d, a = cel(lump, "#F3B530", "#C98618", "#FFD86A", s=30, l=16, ink=False)
    pits = [(220, 222, 12, 8, 20), (300, 202, 10, 7, -10), (330, 282, 13, 9, 30), (196, 312, 11, 8, -20),
            (262, 292, 9, 6, 0), (240, 362, 12, 8, 15), (320, 352, 10, 7, -25), (168, 244, 9, 6, 10), (360, 222, 8, 6, 0)]
    art = a + "".join(f'<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{ry}" transform="rotate({r} {x} {y})" fill="#B0711A"/>' for x, y, rx, ry, r in pits)
    art += "".join(f'<circle cx="{x}" cy="{y}" r="5" fill="#FFE7A0"/>' for x, y in ((206, 196), (282, 248), (232, 322), (352, 316)))
    art += f'<ellipse cx="174" cy="166" rx="24" ry="13" transform="rotate(-38 174 166)" fill="{WHITE}" opacity="0.95"/><circle cx="208" cy="142" r="7" fill="{WHITE}" opacity="0.95"/>'
    return svg(d, lump, art)


def snack_CrystalCandy():
    """Crystal candy: a cut purple crystal in a pink wrapper twisted at both ends."""
    cx, cy = 256, 256
    outer = [(172, 256), (214, 180), (298, 180), (340, 256), (298, 332), (214, 332)]
    inner = [(cx + (x - cx) * 0.52, cy + (y - cy) * 0.52) for x, y in outer]
    tones = ["#A06EF2", "#CDA9FF", "#B188FA", "#8A57E6", "#6C3CCB", "#7E4BD8"]  # the facet from vertex i to i + 1

    def wrapper(m):  # m = 1: the left end, -1: the right end (mirrored)
        X = lambda x: x if m == 1 else 512 - x
        fan = f"M {X(194)} 228 L {X(74)} 156 Q {X(52)} 256 {X(74)} 356 L {X(194)} 284 Z"
        low = f"M {X(194)} 256 L {X(62)} 256 Q {X(60)} 320 {X(74)} 356 L {X(194)} 284 Z"
        folds = "".join(f'<path d="M {X(190)} 256 L {X(xe)} {ye}" stroke="#E05C9A" stroke-width="7" stroke-linecap="round"/>' for xe, ye in ((70, 196), (62, 256), (70, 316)))
        knot = f'<rect x="{X(212) if m == -1 else 182}" y="236" width="30" height="40" rx="12" fill="#FFA7D3" stroke="{INK}" stroke-width="8"/>'
        return (f'<path d="{fan}" fill="#FF8CC4" stroke="{INK}" stroke-width="{LINE}" stroke-linejoin="round"/>'
                f'<path d="{low}" fill="#EC74B1"/>{folds}'
                f'<path d="{fan}" fill="none" stroke="{INK}" stroke-width="{LINE}" stroke-linejoin="round"/>{knot}'), fan
    lw, lf = wrapper(1)
    rw, rf = wrapper(-1)
    facets = "".join(f'<path d="{poly([outer[i], outer[(i + 1) % 6], inner[(i + 1) % 6], inner[i]])}" fill="{tones[i]}" stroke="{INK}" stroke-width="6" stroke-linejoin="round"/>' for i in range(6))
    art = (lw + rw + facets + f'<path d="{poly(inner)}" fill="#B993FB" stroke="{INK}" stroke-width="6" stroke-linejoin="round"/>'
           f'<path d="{poly(outer)}" fill="none" stroke="{INK}" stroke-width="{LINE}" stroke-linejoin="round"/>'
           f'<path d="{poly([(214, 206), (232, 196), (240, 210), (222, 220)])}" fill="{WHITE}" opacity="0.95"/>')
    sil = f'<path d="{lf}"/><path d="{rf}"/><path d="{poly(outer)}"/>'
    return svg("", sil, art)


def snack_Steak():
    """Meat on the bone: a seared lump with grill marks, a white bone with knobbly ends."""
    ang = -35
    tr = f"translate(250 236) rotate({ang})"
    meat = "M -112 -10 Q -122 -120 -10 -132 Q 104 -138 112 -26 Q 118 56 50 88 Q 0 108 -52 88 Q -108 64 -112 -10 Z"
    bone = '<rect x="-20" y="62" width="40" height="152" rx="16"/><circle cx="-24" cy="222" r="28"/><circle cx="24" cy="222" r="28"/>'
    md, ma = cel(f'<path d="{meat}"/>', "#D5603E", "#A4422B", "#EC8B63", s=22, l=12, angle=ang)
    bd, ba = cel(bone, "#F6EEDB", "#D6C8AC", "#FFFFFF", s=12, l=8, angle=ang, ink=False)
    marks = "".join(f'<path d="{d}" stroke="#7E2F1F" stroke-width="15" stroke-linecap="round"/>' for d in ("M -72 -62 L 42 -102", "M -84 -6 L 72 -60", "M -62 44 L 66 2"))
    defs = md + bd + f'<clipPath id="meatClip"><path d="{meat}"/></clipPath>'
    art = (f'<g transform="{tr}">{ba}<g fill="none" stroke="{INK}" stroke-width="8">{bone}</g>{ma}'
           f'<g clip-path="url(#meatClip)">{marks}</g><path d="{meat}" fill="none" stroke="{INK}" stroke-width="{LINE}" stroke-linejoin="round"/>'
           f'<ellipse cx="-62" cy="-82" rx="22" ry="10" transform="rotate(-30 -62 -82)" fill="{WHITE}" opacity="0.85"/></g>')
    return svg(defs, f'<g transform="{tr}">{bone}<path d="{meat}"/></g>', art)


def snack_Fish():
    """A fish: a round blue body with a pale belly, fins, an eye, a few scales."""
    ang = -10
    tr = f"translate(236 262) rotate({ang})"
    body = '<ellipse cx="0" cy="0" rx="150" ry="96"/>'
    tail = "M 128 0 L 232 -84 Q 210 0 232 84 Z"
    dorsal = "M -64 -84 Q 6 -150 70 -86 Z"
    bd, ba = cel(body, "#4FB3F0", "#2E85C6", "#8FD3FA", s=22, l=12, angle=ang)
    defs = bd + f'<clipPath id="fishBody">{body}</clipPath>'
    fin = lambda d, c: f'<path d="{d}" fill="{c}" stroke="{INK}" stroke-width="{LINE}" stroke-linejoin="round"/>'
    art = (f'<g transform="{tr}">{fin(tail, "#3A9BE0")}<path d="M 150 0 L 214 -52 M 150 0 L 214 52 M 150 0 L 210 0" stroke="#2E85C6" stroke-width="6" stroke-linecap="round"/>'
           f'{fin(dorsal, "#3A9BE0")}{ba}'
           f'<g clip-path="url(#fishBody)"><path d="M -170 26 Q 0 76 170 26 L 170 130 L -170 130 Z" fill="#C4E8FF"/></g>'
           f'<ellipse cx="0" cy="0" rx="150" ry="96" fill="none" stroke="{INK}" stroke-width="{LINE}"/>'
           + "".join(f'<path d="{d}" fill="none" stroke="#2E85C6" stroke-width="6" stroke-linecap="round"/>' for d in ("M 10 -40 q 20 20 0 40", "M 50 -34 q 20 20 0 40", "M 30 6 q 20 20 0 40", "M 70 0 q 18 18 0 36"))
           + f'<path d="M -52 -56 Q -28 0 -52 56" fill="none" stroke="#2E85C6" stroke-width="8" stroke-linecap="round"/>'
           + fin("M -14 24 Q 30 40 42 78 Q 0 62 -14 24 Z", "#2E85C6")
           + f'<circle cx="-94" cy="-18" r="24" fill="{WHITE}" stroke="{INK}" stroke-width="7"/><circle cx="-88" cy="-16" r="12" fill="{INK}"/><circle cx="-92" cy="-21" r="4" fill="{WHITE}"/>'
           f'<path d="M -146 12 Q -132 22 -120 14" fill="none" stroke="{INK}" stroke-width="7" stroke-linecap="round"/></g>')
    return svg(defs, f'<g transform="{tr}">{body}<path d="{tail}"/><path d="{dorsal}"/></g>', art)


def snack_BugMix():
    """Bug mix: a little cloth pouch tied at the neck, a green beetle crawling on it."""
    sack = "M 152 222 Q 118 300 138 402 Q 160 462 256 464 Q 352 462 374 402 Q 394 300 360 222 Z"
    ruffle = "M 192 206 Q 176 154 214 134 Q 240 166 256 134 Q 272 166 298 134 Q 336 154 320 206 Z"
    sd, sa = cel(f'<path d="{sack}"/>', "#D9A866", "#B5814A", "#F0CB92", s=22, l=12)
    rd, ra = cel(f'<path d="{ruffle}"/>', "#D9A866", "#B5814A", "#F0CB92", s=12, l=8)
    legs = "".join(f'<path d="M {x} {y} l {dx} {dy}" stroke="{INK}" stroke-width="7" stroke-linecap="round"/>'
                   for x, y, dx, dy in ((236, 334, -16, -18), (256, 330, 0, -24), (276, 334, 16, -18), (236, 386, -16, 18), (256, 390, 0, 24), (276, 386, 16, 18)))
    beetle = (legs + f'<ellipse cx="262" cy="360" rx="54" ry="38" fill="#4FB846" stroke="{INK}" stroke-width="8"/>'
              f'<path d="M 214 360 L 312 360" stroke="#2F7F2C" stroke-width="6"/>'
              f'<circle cx="202" cy="360" r="20" fill="#2D6B2A" stroke="{INK}" stroke-width="7"/>'
              f'<path d="M 190 346 Q 176 326 160 330 M 192 374 Q 178 394 162 392" fill="none" stroke="{INK}" stroke-width="6" stroke-linecap="round"/>'
              f'<ellipse cx="248" cy="344" rx="16" ry="8" transform="rotate(-12 248 344)" fill="{WHITE}" opacity="0.85"/>')
    art = (sa + f'<path d="M 168 302 Q 256 322 344 302" fill="none" stroke="#A9763F" stroke-width="6" stroke-dasharray="14 10" stroke-linecap="round"/>'
           + ra + f'<rect x="194" y="196" width="124" height="32" rx="14" fill="#8A5A2B" stroke="{INK}" stroke-width="8"/>' + beetle)
    return svg(sd + rd, f'<path d="{sack}"/><path d="{ruffle}"/><rect x="194" y="196" width="124" height="32" rx="14"/>', art)


def _tier(a, b, hw, n=4, dip=18):
    d = f"M 256 {a} L {256 + hw} {b}"
    prev = 256 + hw
    for k in range(n):
        x = 256 + hw - 2 * hw * (k + 1) / n
        d += f" Q {f((prev + x) / 2)} {b + dip} {f(x)} {b}"
        prev = x
    return d + " Z"


def icon_tree():
    """A Christmas tree: three scalloped tiers, the right half in shade, gold garlands, baubles, a star, snow at its foot."""
    tiers = [(214, 400, 184), (152, 306, 146), (98, 212, 104)]
    star = star_points(256, 96, 58, 26)
    trunk = 'x="226" y="392" width="60" height="58" rx="10"'
    snow = "M 136 452 Q 256 418 376 452 Q 376 470 256 470 Q 136 470 136 452 Z"
    sil = f'<path d="{snow}"/><rect {trunk}/>' + "".join(f'<path d="{_tier(a, b, hw)}"/>' for a, b, hw in tiers) + f'<path d="{poly(star)}"/>'
    defs = "".join(f'<clipPath id="tier{i}"><path d="{_tier(a, b, hw)}"/></clipPath>' for i, (a, b, hw) in enumerate(tiers))
    out = (f'<rect {trunk} fill="#9A5B2E" stroke="{INK}" stroke-width="{LINE}"/><rect x="258" y="396" width="24" height="50" fill="#7A4824"/>'
           f'<path d="{snow}" fill="{WHITE}" stroke="{INK}" stroke-width="{LINE}" stroke-linejoin="round"/>')
    garlands = ["M 120 352 Q 256 392 392 348", "M 150 262 Q 256 296 362 258", "M 182 182 Q 256 204 322 176"]
    for i, (a, b, hw) in enumerate(tiers):
        out += (f'<path d="{_tier(a, b, hw)}" fill="#4CB548"/>'
                f'<g clip-path="url(#tier{i})"><path d="{poly([(256, a - 40), (256 + hw + 40, b + 40), (256, b + 40)])}" fill="#2E8A3A"/>'
                f'<path d="{garlands[i]}" fill="none" stroke="#FFD23F" stroke-width="10" stroke-linecap="round"/>'
                f'<path d="{garlands[i]}" fill="none" stroke="#FFF1A8" stroke-width="10" stroke-linecap="round" stroke-dasharray="2 26"/></g>'
                f'<path d="{_tier(a, b, hw)}" fill="none" stroke="{INK}" stroke-width="{LINE}" stroke-linejoin="round"/>')

    def bauble(x, y, r, c):
        return (f'<circle cx="{x}" cy="{y}" r="{r}" fill="{c}" stroke="{INK}" stroke-width="7"/>'
                f'<circle cx="{f(x - r * 0.38)}" cy="{f(y - r * 0.38)}" r="{f(r * 0.3)}" fill="{WHITE}" opacity="0.9"/>')
    for b in ((188, 380, 16, "#E8333F"), (326, 378, 16, "#3C9CF0"), (256, 330, 15, "#FFC22E"), (206, 238, 14, "#FFC22E"),
              (310, 236, 14, "#E8333F"), (238, 288, 13, "#3C9CF0"), (230, 160, 12, "#E8333F"), (286, 196, 12, "#3C9CF0")):
        out += bauble(*b)
    out += (faceted_star(256, 96, 58, 26, "#FFE36B", "#F2B024")
            + f'<path d="{poly(star)}" fill="none" stroke="{INK}" stroke-width="8" stroke-linejoin="round"/>')
    return svg(defs, sil, out)


def icon_wreath():
    """A Christmas wreath: leaves of three greens in two loose rows, holly and berries in three places, a red bow."""
    cx, cy = 256, 274
    rnd = [0.3, -0.5, 0.8, -0.2, 0.6, -0.7, 0.1, 0.9, -0.4, 0.5, -0.9, 0.2, -0.1, 0.7, -0.6, 0.4, -0.3, 0.95, -0.8, 0.15, 0.55, -0.45]
    greens = ["#55C443", "#3BA63A", "#2E8E36", "#47B83F"]
    leaves = []
    for k in range(22):
        j = rnd[k]
        a = k * 360 / 22 + j * 5
        x, y = pt(cx, cy, 168 + j * 6, a)
        leaves.append((x, y, a + 90 + j * 18, 42 + j * 5, 24 + j * 3, greens[k % 4]))
    for k in range(20):
        j = rnd[(k + 7) % 22]
        a = k * 18 + 9 + j * 6
        x, y = pt(cx, cy, 136 + j * 5, a)
        leaves.append((x, y, a + 90 - j * 16, 36 + j * 4, 21 + j * 2, greens[(k + 2) % 4]))
    base = f"{circle_path(cx, cy, 184)} {circle_path(cx, cy, 120)}"
    loops = [(198, 100, -18), (314, 100, 18)]
    knot = 'x="230" y="78" width="52" height="46" rx="14"'
    tails = [poly([(240, 114), (204, 180), (230, 186), (256, 124)]), poly([(272, 114), (308, 180), (282, 186), (256, 124)])]
    hollies = [150, 30]
    leafpath = poly(HOLLY_TOP + HOLLY_BOTTOM)
    sil = (f'<path d="{base}" fill-rule="evenodd"/>'
           + "".join(f'<ellipse cx="{f(x)}" cy="{f(y)}" rx="{f(rx)}" ry="{f(ry)}" transform="rotate({f(r)} {f(x)} {f(y)})"/>' for x, y, r, rx, ry, _ in leaves)
           + "".join(f'<ellipse cx="{x}" cy="{y}" rx="58" ry="36" transform="rotate({r} {x} {y})"/>' for x, y, r in loops)
           + f'<rect {knot}/>' + "".join(f'<path d="{t}"/>' for t in tails))
    out = f'<path d="{base}" fill-rule="evenodd" fill="#24702D"/>'
    out += "".join(
        f'<ellipse cx="{f(x)}" cy="{f(y)}" rx="{f(rx)}" ry="{f(ry)}" transform="rotate({f(r)} {f(x)} {f(y)})" fill="{c}" stroke="{INK}" stroke-width="5"/>'
        for x, y, r, rx, ry, c in leaves)
    for a in hollies:
        bx, by = pt(cx, cy, 152, a)
        for turn in (-150, -30):
            out += (f'<g transform="translate({f(bx)} {f(by)}) rotate({turn}) scale(0.34)"><path d="{leafpath}" fill="#2A8A35" stroke="{INK}" stroke-width="22" stroke-linejoin="round"/>'
                    f'<path d="{poly(HOLLY_TOP)}" fill="#4FC23E"/><path d="{leafpath}" fill="none" stroke="{INK}" stroke-width="22" stroke-linejoin="round"/></g>')
    for a in (150, 30, 90):
        bx, by = pt(cx, cy, 152, a)
        for dx, dy in ((-13, 6), (13, 6), (0, -12)):
            out += (f'<circle cx="{f(bx + dx)}" cy="{f(by + dy)}" r="14" fill="#E8333F" stroke="{INK}" stroke-width="5"/>'
                    f'<circle cx="{f(bx + dx - 4)}" cy="{f(by + dy - 4)}" r="4" fill="{WHITE}" opacity="0.9"/>')
    out += "".join(f'<path d="{t}" fill="#D62F43" stroke="{INK}" stroke-width="8" stroke-linejoin="round"/>' for t in tails)
    for x, y, r in loops:
        out += (f'<ellipse cx="{x}" cy="{y}" rx="58" ry="36" transform="rotate({r} {x} {y})" fill="#E8414F" stroke="{INK}" stroke-width="{LINE}"/>'
                f'<ellipse cx="{x + (16 if x < 256 else -16)}" cy="{y + 4}" rx="26" ry="14" transform="rotate({r} {x} {y})" fill="#9E1B2E"/>'
                f'<path d="{arc(x, y + 2, 40, 200, 250) if x < 256 else arc(x, y + 2, 40, 290, 340)}" fill="none" stroke="#FF8A8A" stroke-width="7" stroke-linecap="round"/>')
    out += f'<rect {knot} fill="#F2545E" stroke="{INK}" stroke-width="{LINE}"/><rect x="240" y="86" width="16" height="8" rx="4" fill="#FF9A9A"/>'
    return svg("", sil, out)


# ------------------------------------------------------------------ round 22: the workshop's pictures (D1), hand-drawn
WOOD = ("#D99A55", "#AD6C33", "#F2C089")


def icon_upgrade():
    """A chunky up arrow (the workshop's sign, the guide's pointer, My Animals' 'better' mark)."""
    arrow = poly([(256, 58), (424, 236), (332, 236), (332, 444), (180, 444), (180, 236), (88, 236)])
    d, a = cel(f'<path d="{arrow}"/>', "#FFC93B", "#E39A1E", "#FFE58A", s=24, l=14)
    art = a + hl("M 222 112 L 140 200", 13, 0.95) + hl("M 206 270 L 206 400", 11, 0.6)
    return svg(d, f'<path d="{arrow}"/>', art)


def icon_fence():
    """Plot space: a wooden fence section, pointed pickets behind two rails with nails, on a strip of grass."""
    pickets = [(96, 92), (186, 82), (276, 92), (366, 82)]
    picket = lambda x, top: f"M {x} {top + 34} L {x + 25} {top} L {x + 50} {top + 34} L {x + 50} 420 L {x} 420 Z"
    rails = ['<rect x="72" y="176" width="368" height="46" rx="16"/>', '<rect x="72" y="320" width="368" height="46" rx="16"/>']
    grass = "M 58 430 Q 256 392 454 430 Q 454 462 256 462 Q 58 462 58 430 Z"
    defs, art = "", ""
    for x, top in pickets:
        d, a = cel(f'<path d="{picket(x, top)}"/>', *WOOD, s=12, l=8)
        defs += d
        art += a + f'<path d="M {x + 30} {top + 46} L {x + 30} 404" stroke="#AD6C33" stroke-width="5" stroke-linecap="round"/>'
    gd, ga = cel(f'<path d="{grass}"/>', "#5BC748", "#3C9A37", "#8EDF6E", s=10, l=8)
    defs += gd
    for r in rails:
        d, a = cel(r, "#C98446", "#9A5A26", "#E9AE70", s=10, l=8)
        defs += d
        art += a
    nails = "".join(f'<circle cx="{x + 25}" cy="{y}" r="6" fill="#5A4636"/>' for x, _ in pickets for y in (199, 343))
    blades = "".join(f'<path d="M {x} 444 l {dx} -26" stroke="#3C9A37" stroke-width="7" stroke-linecap="round"/>' for x, dx in ((104, -6), (150, 6), (230, -5), (318, 6), (392, -6)))
    sil = "".join(f'<path d="{picket(x, top)}"/>' for x, top in pickets) + "".join(rails) + f'<path d="{grass}"/>'
    return svg(defs, sil, ga + art + nails + blades)


def icon_backpack():
    """The backpack: a canvas rucksack with a top handle, a flap held by two straps with gold buckles, a front pocket."""
    body = '<rect x="128" y="138" width="256" height="316" rx="64"/>'
    flap = "M 138 176 Q 256 118 374 176 L 374 278 Q 256 312 138 278 Z"
    pocket = '<rect x="180" y="330" width="152" height="96" rx="26"/>'
    bd, ba = cel(body, "#D88A3E", "#AE6526", "#F2B06A", s=22, l=12)
    fd, fa = cel(f'<path d="{flap}"/>', "#B9692A", "#8E4C1C", "#D9894A", s=14, l=8)
    pd, pa = cel(pocket, "#C57834", "#9A5622", "#E19A55", s=12, l=8)
    straps = "".join(f'<rect x="{x}" y="256" width="28" height="86" rx="8" fill="#7A4A22" stroke="{INK}" stroke-width="7"/>'
                     f'<rect x="{x - 6}" y="292" width="40" height="30" rx="7" fill="#FFC93B" stroke="{INK}" stroke-width="7"/>'
                     f'<rect x="{x + 6}" y="300" width="16" height="14" rx="4" fill="#7A4A22"/>' for x in (194, 290))
    handle = "M 214 140 Q 214 82 256 82 Q 298 82 298 140"
    stitch = '<path d="M 196 346 L 316 346" stroke="#9A5622" stroke-width="5" stroke-dasharray="12 9" stroke-linecap="round"/>'
    art = (f'<path d="{handle}" fill="none" stroke="{INK}" stroke-width="34" stroke-linecap="round"/>'
           f'<path d="{handle}" fill="none" stroke="#7A4A22" stroke-width="16" stroke-linecap="round"/>'
           + ba + pa + stitch + fa + straps
           + hl("M 160 210 Q 186 180 222 168", 11, 0.85))
    sil = (f'<path d="{handle}" fill="none" stroke-width="78" stroke-linecap="round"/>' + body + f'<path d="{flap}"/>' + pocket)
    return svg(bd + fd + pd, sil, art)


def icon_habitat():
    """A habitat: a little wooden animal hutch with a red roof and a round door on a patch of grass, a tree, flowers."""
    earth = '<ellipse cx="256" cy="414" rx="214" ry="58"/>'
    grass = '<ellipse cx="256" cy="392" rx="214" ry="50"/>'
    walls = '<rect x="132" y="252" width="200" height="156" rx="10"/>'
    roof = poly([(110, 268), (232, 152), (354, 268)])
    crown = '<circle cx="380" cy="268" r="58"/><circle cx="340" cy="300" r="40"/><circle cx="414" cy="306" r="40"/>'
    ed, ea = cel(earth, "#8A5A33", "#6B4224", "#A8744A", s=10, l=6)
    gd, ga = cel(grass, "#5BC748", "#3C9A37", "#8EDF6E", s=12, l=8)
    wd, wa = cel(walls, *WOOD, s=14, l=8)
    rd, ra = cel(f'<path d="{roof}"/>', "#D8443C", "#A82A2A", "#F07A6A", s=14, l=8)
    cd, ca = cel(crown, "#4FBE45", "#2F8F37", "#86DC68", s=18, l=10, ink=False)
    planks = "".join(f'<path d="M 132 {y} L 332 {y}" stroke="#AD6C33" stroke-width="6"/>' for y in (302, 352))
    door = (f'<path d="M 196 408 L 196 352 Q 196 318 232 318 Q 268 318 268 352 L 268 408 Z" fill="#3A2418" stroke="{INK}" stroke-width="8"/>'
            f'<path d="M 214 404 L 214 356 Q 214 338 232 336" fill="none" stroke="#5A3A26" stroke-width="6" stroke-linecap="round"/>')
    heart = (f'<path d="M 232 236 C 220 222 200 228 204 244 C 208 258 232 270 232 270 C 232 270 256 258 260 244 C 264 228 244 222 232 236 Z" '
             f'fill="#FF7FA0" stroke="{INK}" stroke-width="6" stroke-linejoin="round"/>')
    trunk = f'<rect x="368" y="316" width="26" height="80" rx="6" fill="#8E5A2E" stroke="{INK}" stroke-width="8"/>'
    flowers = "".join(f'<circle cx="{x}" cy="{y}" r="9" fill="{c}" stroke="{INK}" stroke-width="5"/><circle cx="{x}" cy="{y}" r="3.5" fill="#FFC93B"/>'
                      for x, y, c in ((92, 398, WHITE), (118, 412, "#FF8FC6"), (420, 404, WHITE)))
    art = (ea + ga + trunk + ca + f'<g fill="none" stroke="{INK}" stroke-width="{LINE}">{crown}</g>'
           + wa + planks + door + ra + heart + flowers
           + hl("M 160 240 L 210 192", 10, 0.8) + hl("M 344 236 Q 356 218 376 214", 9, 0.8))
    sil = earth + grass + walls + f'<path d="{roof}"/>' + crown + '<rect x="368" y="316" width="26" height="80"/>'
    return svg(ed + gd + wd + rd + cd, sil, art)

# ------------------------------------------------------------------ sky events (GUI round 27)
# One picture per sky event (GameConfig.SkyEvents.events), by its id. The sample has two: a day and a night event.
SUN_RAYS = [(-90, 216, 15), (-52, 190, 12), (-20, 212, 15), (17, 186, 12), (54, 218, 15), (88, 192, 12),
            (126, 210, 15), (163, 188, 12), (197, 216, 15), (233, 190, 12)]  # angle, reach, half width: none alike


def sky_GoldenHour():
    """Golden Hour: a low, heavy sun. Uneven faceted rays (each half lit or shaded by where it faces), a cel-shaded
    disc with one hard glint."""
    cx, cy, R = 256, 256, 112
    sil, rays = "", ""
    for a, reach, hw in SUN_RAYS:
        tip, left, right = pt(cx, cy, reach, a), pt(cx, cy, R + 6, a - hw), pt(cx, cy, R + 6, a + hw)
        sil += f'<path d="{poly([(cx, cy), left, tip, right])}"/>'
        for side, other, turn in ((left, tip, -90), (tip, right, 90)):
            # the half's outward side: lit when it faces the top left
            nx, ny = math.cos(math.radians(a + turn)), math.sin(math.radians(a + turn))
            lit = (-nx - ny) > 0
            rays += f'<path d="{poly([(cx, cy), side, other])}" fill="{"#FFB23A" if lit else "#E8741C"}"/>'
        rays += f'<path d="M {xy(left)} L {xy(tip)} L {xy(right)}" fill="none" stroke="{INK}" stroke-width="6" stroke-linejoin="round" opacity="0"/>'
    disc = f'<circle cx="{cx}" cy="{cy}" r="{R}"/>'
    dd, da = cel(disc, "#FFD23B", "#F2A32A", "#FFEC96", s=22, l=13)
    art = (f'{rays}{da}{hl(arc(cx, cy, R - 30, 196, 240), 13, 0.95)}'
           f'<circle cx="{f(pt(cx, cy, R - 30, 254)[0])}" cy="{f(pt(cx, cy, R - 30, 254)[1])}" r="6.5" fill="{WHITE}" opacity="0.95"/>')
    return svg(dd, sil + disc, art)


def _crescent(c1, r1, c2, r2):
    """The part of circle 1 outside circle 2, as a path (the lit sliver of a moon)."""
    dx, dy = c2[0] - c1[0], c2[1] - c1[1]
    d = math.hypot(dx, dy)
    a = (r1 * r1 - r2 * r2 + d * d) / (2 * d)
    h = math.sqrt(max(r1 * r1 - a * a, 0))
    mx, my = c1[0] + a * dx / d, c1[1] + a * dy / d
    pa = (mx - h * dy / d, my + h * dx / d)
    pb = (mx + h * dy / d, my - h * dx / d)
    return f"M {xy(pa)} A {f(r1)} {f(r1)} 0 1 1 {xy(pb)} A {f(r2)} {f(r2)} 0 0 0 {xy(pa)} Z"


def sky_LavaMoon():
    """Lava Moon: a crescent moon of cooling lava. Craters of three sizes, two glowing cracks, lava running off its
    lower horn in drips of unequal length."""
    moon = _crescent((240, 240), 164, (316, 196), 140)
    shape = f'<path d="{moon}"/>'
    md, ma = cel(shape, "#FF7A2E", "#D4401C", "#FFB45C", s=22, l=13)
    drips = [(158, 372, 450, 30), (210, 392, 430, 24), (260, 396, 472, 28)]  # x, from, to, width
    sil = shape + "".join(f'<path d="M {x} {y0} L {x} {y1}" fill="none" stroke-width="{w + OUTLINE}"/>' for x, y0, y1, w in drips)
    drip_art = "".join(
        f'<path d="M {x} {y0} L {x} {y1}" stroke="#FF7A2E" stroke-width="{w}" stroke-linecap="round"/>'
        f'<path d="M {x + w * 0.22:.1f} {y0 + 6} L {x + w * 0.22:.1f} {y1}" stroke="#D4401C" stroke-width="{w * 0.36:.1f}" stroke-linecap="round"/>'
        f'<circle cx="{x - w * 0.2:.1f}" cy="{y1 - 2}" r="{w * 0.16:.1f}" fill="#FFE27A"/>'
        for x, y0, y1, w in drips)
    craters = "".join(
        f'<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{ry}" fill="#C4361A"/>'
        f'<ellipse cx="{x - rx * 0.16:.1f}" cy="{y - ry * 0.2:.1f}" rx="{rx * 0.66:.1f}" ry="{ry * 0.62:.1f}" fill="#9C2A16"/>'
        for x, y, rx, ry in ((124, 250, 25, 21), (176, 330, 16, 13), (150, 150, 12, 10)))
    cracks = ('<path d="M 98 300 L 120 312 L 116 334 L 140 352" fill="none" stroke="#FFE27A" stroke-width="8" stroke-linecap="round" stroke-linejoin="round"/>'
              '<path d="M 226 372 L 250 362 L 262 378" fill="none" stroke="#FFE27A" stroke-width="7" stroke-linecap="round" stroke-linejoin="round"/>')
    defs = md + f'<clipPath id="moonClip">{shape}</clipPath>'
    art = (f'{drip_art}{ma}<g clip-path="url(#moonClip)">{craters}{cracks}</g>'
           f'<path d="{moon}" fill="none" stroke="{INK}" stroke-width="{LINE}" stroke-linejoin="round"/>'
           f'{hl(arc(240, 240, 140, 196, 226), 12, 0.92)}')
    return svg(defs, sil, art)



# ------------------------------------------------------------------ sky event: Mud Rain (GUI round 27)
# A heavy grey rain cloud with a mud-laden belly, two mud drops of unequal size falling from it on a slant (both clear
# of the cloud) and one that has already hit the ground: a lumpy puddle that threw one gob up to the right.
MUDRAIN_CLOUD = ("#A7AAB3", "#80838E", "#D8DADF")  # the grey top: base, shadow, light
MUDRAIN_BELLY = ("#765A44", "#58402F", "#8A6C53")  # the heavy muddy belly: base, shadow, light
MUDRAIN_MUD = ("#B67B42", "#7E4E26", "#E0AA6A")
# the cloud's outline, clockwise from its lower left: (to point, bulge). Puffs of five sizes over the top, then an
# underside of unequal scallops with one big sagging lump of belly
MUDRAIN_START = (54, 214)
MUDRAIN_EDGE = [((76, 146), 20), ((156, 92), 34), ((312, 76), 56), ((404, 128), 30), ((456, 210), 30),
                ((392, 238), 14), ((336, 244), 6), ((216, 250), 26), ((112, 238), 18), ((54, 214), 8)]
MUDRAIN_PUFFS = 5  # the first five arcs are the grey puffs over the top
# where the grey gives way to the mud: one long low dip on the left, one short high rise on the right
# (the grey puffs' lower edges, bulging down into it, left to right: to point, bulge)
MUDRAIN_BELLY_START = (20, 170)
MUDRAIN_BELLY_EDGE = [((126, 190), 14), ((290, 200), 26), ((344, 152), 13), ((492, 174), 22)]
# the falling drops: x, y (centre of the round end), r, tail (tip distance in r), tilt (degrees; negative: the tip
# trails up to the left, so they fall down to the right), lean (how far the tip bends sideways, in r).
# Both tips end well below the cloud (21 and 16 units): the gap fills with ink, so each drop shows whole, falling.
MUDRAIN_DROPS = [(110, 326, 52, 1.4, -14, -0.14), (432, 304, 34, 1.45, -20, 0.1)]
# the splat (its low nub and lumpy front are drawn in _mudrain_splat): circles cx, cy, r
MUDRAIN_LOBE = (376, 352, 22)  # the round end of the gob
MUDRAIN_LEFT = (200, 440, 24)  # the puddle's round left lobe
MUDRAIN_SIDE = 15  # how thick the puddle shows along its front
# the whole drawing is drawn about (cx, cy) and scaled by k to sit at (tx, ty), so it weighs what the sun and moon weigh;
# every line is drawn 1 / k as wide, so once scaled the outline and the inner lines match the other pictures exactly
MUDRAIN_FIT = (256, 262, 0.92, 256, 254)
MUDRAIN_K = MUDRAIN_FIT[2]


def _mudrain_bulge(p, q, b):
    """The radius of the arc from p to q that bulges out by b."""
    c = math.hypot(q[0] - p[0], q[1] - p[1])
    return (c * c / 4 + b * b) / (2 * b)


def _mudrain_centre(p, q, b):
    """The centre of that arc (drawn clockwise, so the centre lies to the right of p -> q)."""
    r = _mudrain_bulge(p, q, b)
    dx, dy = q[0] - p[0], q[1] - p[1]
    c = math.hypot(dx, dy)
    h = math.sqrt(max(r * r - c * c / 4, 0))
    return ((p[0] + q[0]) / 2 - dy / c * h, (p[1] + q[1]) / 2 + dx / c * h), r


def _mudrain_cloud():
    d, p = f"M {xy(MUDRAIN_START)}", MUDRAIN_START
    for q, b in MUDRAIN_EDGE:
        r = _mudrain_bulge(p, q, b)
        d += f" A {f(r)} {f(r)} 0 0 1 {xy(q)}"
        p = q
    return d + " Z"


def _mudrain_arc(i):
    """The i-th outline arc: its ends, bulge, centre and radius."""
    p = MUDRAIN_START if i == 0 else MUDRAIN_EDGE[i - 1][0]
    q, b = MUDRAIN_EDGE[i]
    c, r = _mudrain_centre(p, q, b)
    return p, q, b, c, r


def _mudrain_puff_shade(i, shadow=20, light=12):
    """One puff's own crescents, drawn as crescents: a shadow on the part of its arc that faces the lower right and a
    light on the part that faces the upper left. Each runs along the outline between two points (at a notch, the
    notch itself) and is thickest in its middle, so neighbouring puffs' crescents meet in points and never in steps."""
    p, q, b, (cx, cy), r = _mudrain_arc(i)
    a0 = math.degrees(math.atan2(p[1] - cy, p[0] - cx))
    a1 = math.degrees(math.atan2(q[1] - cy, q[0] - cx))
    while a1 < a0:
        a1 += 360
    out = ""
    # the light faces the upper left: the two ranges meet at -40 degrees, so there a light and a shadow meet in a point
    for (f0, f1), thick, slim, colour in (((-40, 140), shadow, 0.3, MUDRAIN_CLOUD[1]),
                                          ((140, 320), light, 0.22, MUDRAIN_CLOUD[2])):
        for k in (-360, 0, 360):
            u0, u1 = max(a0, f0 + k), min(a1, f1 + k)
            if u1 - u0 < 35:
                continue
            t = min(thick, 0.3 * r, slim * r * math.radians(u1 - u0))  # a short crescent stays slim
            e0, e1 = pt(cx, cy, r, u0), pt(cx, cy, r, u1)
            m = pt(cx, cy, r - t, (u0 + u1) / 2)  # the crescent's inner edge passes here, t in from the outline
            ctrl = (2 * m[0] - (e0[0] + e1[0]) / 2, 2 * m[1] - (e0[1] + e1[1]) / 2)
            large = 1 if u1 - u0 > 180 else 0
            out += (f'<path d="M {xy(e0)} A {f(r)} {f(r)} 0 {large} 1 {xy(e1)} Q {xy(ctrl)} {xy(e0)} Z" '
                    f'fill="{colour}"/>')
    return out


def _mudrain_drop(r, tail, lean=0.0, squash=0.9):
    """A drop of thick mud in its own frame: the round end at the origin, a little flattened (squash), the tip up and
    bent sideways by lean."""
    t, k = tail * r, lean * r
    return (f"M {f(k)} {f(-t)} C {f(k + 0.25 * r)} {f(-0.675 * t)} {f(r)} {f(-0.375 * t)} {f(r)} 0 "
            f"A {f(r)} {f(squash * r)} 0 0 1 {f(-r)} 0 "
            f"C {f(-r)} {f(-0.375 * t)} {f(k - 0.25 * r)} {f(-0.675 * t)} {f(k)} {f(-t)} Z")


def _mudrain_splat():
    """The splat: a puddle of mud seen a little from above, in one outline clockwise from its left lobe: a low nub on
    the far left of the back rim, one tall gob flung straight up (flaring where it leaves the puddle, a round end on
    top), a small lobe to the right, then the front coming back in bulges of unequal size. Every join is smooth, so the light
    and shadow crescents run along it without steps. Returns the outline and the line where the puddle's top meets its
    front side: the front, to be drawn lifted by MUDRAIN_SIDE, run out past the outline at both ends (those two ends
    are written MUDRAIN_SIDE lower, so they land on the outline once lifted)."""
    g, t = MUDRAIN_LOBE, MUDRAIN_LEFT
    P = lambda c, a: xy(pt(c[0], c[1], c[2], a))  # noqa: E731
    front = (f"C 414 468 410 476 400 479 C 390 482 378 482 368 478 "                 # a small bulge toward us
             f"C 358 474 348 475 336 479 C 318 485 296 485 276 481 "                 # the big front bulge
             f"C 264 479 256 474 246 474 C 236 474 230 479 220 479 "                 # a small one
             f"C 212 479 206 465.4 {P(t, 100)}")
    outline = (f"M {P(t, 100)} A {t[2]} {t[2]} 0 0 1 {P(t, 265)} "                  # round the left lobe
               f"C 204 414 212 411 220 411 C 228 411 230 396 240 396 "               # up over the low nub
               f"C 250 396 252 407 262 407 C 284 407 308 403 330 403 "               # and on along the back rim
               f"C 346 403 355.3 367.8 {P(g, 175)} A {g[2]} {g[2]} 0 1 1 {P(g, 15)} "  # up the gob, over its end
               f"C 393.6 371.2 396 398 414 403 "                                    # down its right side
               f"C 428 407 440 414 444 428 C 448 444 438 462 424 466 "              # the small right lobe
               f"{front} Z")
    s = MUDRAIN_SIDE
    side = f"M 452 {420 + s} C 452 {446 + s} 440 466 424 466 {front} C 186 462 180 458 170 {446 + s}"
    return outline, side


def sky_MudRain():
    """Mud Rain: a heavy grey rain cloud whose lower part is dark with mud, two mud drops of unequal size falling from
    it on a slant, and one that has hit the ground: a lumpy puddle that threw one tall gob up to the right."""
    k = MUDRAIN_K
    line = LINE / k  # every line 1 / k as wide, so it matches the other pictures once the fit scales it
    cloud_d = _mudrain_cloud()
    cloud = f'<path d="{cloud_d}"/>'
    defs = ""
    # the grey top: flat, then each puff's own crescents
    puffs = f'<path d="{cloud_d}" fill="{MUDRAIN_CLOUD[0]}"/>'
    for i in range(MUDRAIN_PUFFS):
        puffs += _mudrain_puff_shade(i)
    # the muddy belly below the puffs' lower edges, shaded as one
    bd, ba = cel(cloud, *MUDRAIN_BELLY, s=22 / k, l=12 / k, ink=False)
    edge = f"M {xy(MUDRAIN_BELLY_START)}"
    p = MUDRAIN_BELLY_START
    for q, b in MUDRAIN_BELLY_EDGE:  # bulging down, so drawn anticlockwise: sweep 0
        r = _mudrain_bulge(p, q, b)
        edge += f" A {f(r)} {f(r)} 0 0 0 {xy(q)}"
        p = q
    belly_clip = edge + " L 492 520 L 20 520 Z"
    defs += bd + f'<clipPath id="mudrainBelly"><path d="{belly_clip}"/></clipPath>'
    sil = cloud
    drops = ""
    for i, (x, y, r, tail, tilt, lean) in enumerate(MUDRAIN_DROPS):
        shape = f'<path d="{_mudrain_drop(r, tail, lean)}"/>'
        dd, da = cel(shape, *MUDRAIN_MUD, s=max(6, r * 0.3), l=max(4, r * 0.2), angle=tilt, line=line)
        defs += dd
        g = f"translate({x} {y}) rotate({tilt})"
        sil += f'<g transform="{g}">{shape}</g>'
        # the glint on the big drop's upper left (on screen), whatever its tilt
        glint = hl(arc(0, 0, r * 0.58, 190 - tilt, 234 - tilt), 11 / k, 0.92) if i == 0 else ""
        drops += f'<g transform="{g}">{da}{glint}</g>'
    splat_d, side_d = _mudrain_splat()
    splat = f'<path d="{splat_d}"/>'
    sd, sa = cel(splat, *MUDRAIN_MUD, s=12 / k, l=9 / k, ink=False)
    defs += sd + f'<clipPath id="mudrainSplat">{splat}</clipPath>'
    sil += splat
    # the puddle's thickness: the darker front side under the line where its top ends
    side = (f'<g clip-path="url(#mudrainSplat)"><g transform="translate(0 {-MUDRAIN_SIDE})">'
            f'<path d="{side_d} L 120 600 L 560 600 Z" fill="{MUDRAIN_MUD[1]}"/></g></g>')
    splat_art = sa + side + f'<path d="{splat_d}" fill="none" stroke="{INK}" stroke-width="{f(line)}" stroke-linejoin="round"/>'
    # the side puffs sit in front of the crown: their circles carried on into it as short ink folds
    c1, r1 = _mudrain_arc(1)[3:]
    c3, r3 = _mudrain_arc(3)[3:]
    folds = (f'<path d="{arc(c1[0], c1[1], r1, -38, 4)}" fill="none" stroke="{INK}" stroke-width="{f(line)}" stroke-linecap="round"/>'
             f'<path d="{arc(c3[0], c3[1], r3, 200, 236)}" fill="none" stroke="{INK}" stroke-width="{f(line)}" stroke-linecap="round"/>')
    defs += f'<clipPath id="mudrainCloud">{cloud}</clipPath>'
    art = (f'{splat_art}<g clip-path="url(#mudrainCloud)">{puffs}<g clip-path="url(#mudrainBelly)">{ba}</g></g>{folds}'
           f'<path d="{cloud_d}" fill="none" stroke="{INK}" stroke-width="{f(line)}" stroke-linejoin="round"/>'
           f'{hl(arc(c1[0], c1[1], r1 - 16, 200, 244), 12 / k, 0.92)}{drops}')
    # the fit: sil and art in the same transform; the outline drawn 1 / k as wide, so it stays OUTLINE once scaled
    cx, cy, _, tx, ty = MUDRAIN_FIT
    fit = f"translate({tx} {ty}) scale({k}) translate({-cx} {-cy})"
    sil = f'<g transform="{fit}" stroke-width="{f(OUTLINE / k)}">{sil}</g>'
    art = f'<g transform="{fit}">{art}</g>'
    return svg(defs, sil, art)


# Blizzard (mutation Frozen): a big faceted ice snowflake, tilted, over the corner of a pale cloud, wind streaks.
BLIZZARD_ICE = ("#E2F5FF", "#A3D8FA", "#64A6E2", "#3F77C0")  # facet tones: facing the light .. facing away
BLIZZARD_C = (288, 213)  # the flake's centre
BLIZZARD_TILT = 22  # no arm points straight into the light, so every arm shows a lit and a shaded half
BLIZZARD_PLATE = 68  # the hexagonal plate in the middle
# per arm, clockwise from the top: length, spine half width, where its branches leave (fraction of the length),
# how far each branch reaches past the spine's edge (its two sides), branch half width, branch angle off the spine.
# A real flake grows unevenly: the arm reaching for the cloud is the shortest, the one into the light the longest.
BLIZZARD_ARMS = [
    (160, 24, 0.64, (37, 31), 18, 37),
    (156, 23, 0.66, (31, 35), 18, 36),
    (143, 25, 0.64, (26, 28), 19, 38),
    (129, 22, 0.69, (26, 22), 17, 36),
    (141, 23, 0.66, (26, 20), 18, 35),
    (175, 26, 0.63, (31, 35), 20, 37),
]
BLIZZARD_CLOUD = [(111, 399, 42), (176, 371, 53), (229, 406, 35), (82, 430, 26)]  # lumps: x, y, radius
BLIZZARD_CLOUD_BASE = (58, 408, 208, 48)  # x, y, width, height of the flat underside
# wind: the curve a streak follows (start, control, end), then a curl (radius, how far round it turns) or None, its
# width at the start and at the end. Each starts hidden inside the cloud and leaves its right side: a long gust that
# curls up and back, and a short one above it that thins to a point under the flake.
BLIZZARD_WIND = [
    (((234, 437), (330, 445), (398, 441)), (33, 240), 24, 10),
    (((255, 399), (302, 395), (348, 386)), None, 26, 1),
]
# solid ink between the short streak's tip, the curl and the long streak (the curl's eye included): three outlines
# nearly meet there and would leave pin holes of plate showing through. Unstroked, and inside the outline, so the
# silhouette keeps its shape.
BLIZZARD_WEB = [(330, 392), (348, 386), (378, 396), (398, 394), (414, 404), (414, 436), (330, 442)]


def _blizzard_tone(nx, ny):
    """The tone of a face whose outward normal is (nx, ny): the light comes from the top left."""
    dot = (-nx - ny) / math.sqrt(2)
    if dot > 0.5:
        return BLIZZARD_ICE[0]
    if dot > 0:
        return BLIZZARD_ICE[1]
    if dot > -0.5:
        return BLIZZARD_ICE[2]
    return BLIZZARD_ICE[3]


def _blizzard_blade(o, a, pts):
    """A crystal blade from origin o along screen angle a. pts: (along, across) on one side, from the root to the tip;
    mirrored for the other side. Returns (outline, [(half polygon, tone), ...]): each half lit or shaded by where its
    side faces."""
    u = (math.cos(math.radians(a)), math.sin(math.radians(a)))
    v = (-u[1], u[0])
    P = lambda al, ac: (o[0] + al * u[0] + ac * v[0], o[1] + al * u[1] + ac * v[1])
    side_a = [P(al, ac) for al, ac in pts]
    side_b = [P(al, -ac) for al, ac in pts]
    outline = side_a + side_b[::-1]
    halves = []
    for s, side in ((1, side_a), (-1, side_b)):
        halves.append(([P(pts[0][0], 0)] + side, _blizzard_tone(s * v[0], s * v[1])))
    return outline, halves


def _blizzard_arms():
    """Every arm as (spine, [branch, branch]); each piece is (outline, halves) from _blizzard_blade."""
    cx, cy = BLIZZARD_C
    arms = []
    for i, (L, hw, at, reach, bhw, bang) in enumerate(BLIZZARD_ARMS):
        a = -90 + BLIZZARD_TILT + i * 60
        u = (math.cos(math.radians(a)), math.sin(math.radians(a)))
        tip = hw * 1.7
        spine = _blizzard_blade((cx, cy), a, [(0, hw), (L - tip, hw * 0.86), (L, 0)])
        o = (cx + at * L * u[0], cy + at * L * u[1])
        branches = []
        for s, r in zip((1, -1), reach):
            bl = hw / math.sin(math.radians(bang)) + r  # its root sits under the spine
            branches.append(_blizzard_blade(o, a + s * bang, [(0, bhw), (bl - bhw * 2.0, bhw * 0.92), (bl, 0)]))
        arms.append((spine, branches))
    return arms


def _blizzard_flake():
    """The flake's silhouette and art. One ink halo round the whole flake, then every fill on top (branches first, the
    spines over their roots), so each arm and its branches read as one piece of ice; the plate goes last, inked."""
    cx, cy = BLIZZARD_C
    arms = _blizzard_arms()
    pieces = [p for spine, branches in arms for p in [spine] + branches]
    sil = "".join(f'<path d="{poly(ol)}"/>' for ol, _ in pieces)
    fills = "".join(f'<path d="{poly(h)}" fill="{t}"/>' for _, branches in arms for _, halves in branches for h, t in halves)
    fills += "".join(f'<path d="{poly(h)}" fill="{t}"/>' for (_, halves), _ in arms for h, t in halves)
    R = BLIZZARD_PLATE
    hexp = [pt(cx, cy, R, -90 + BLIZZARD_TILT + k * 60) for k in range(6)]
    plate = ""
    for k in range(6):
        mid = -90 + BLIZZARD_TILT + k * 60 + 30
        plate += f'<path d="{poly([(cx, cy), hexp[k], hexp[(k + 1) % 6]])}" fill="{_blizzard_tone(math.cos(math.radians(mid)), math.sin(math.radians(mid)))}"/>'
    plate += f'<path d="{poly(hexp)}" fill="none" stroke="{INK}" stroke-width="{LINE}" stroke-linejoin="round"/>'
    sil += f'<path d="{poly(hexp)}"/>'
    # one hard highlight along the lit half of the long arm that reaches into the light (top left)
    L5, hw5 = BLIZZARD_ARMS[5][0], BLIZZARD_ARMS[5][1]
    a5 = math.radians(-90 + BLIZZARD_TILT + 300)
    u5, v5 = (math.cos(a5), math.sin(a5)), (-math.sin(a5), math.cos(a5))
    P = lambda al, ac: (cx + al * u5[0] + ac * v5[0], cy + al * u5[1] + ac * v5[1])
    glint = hl(f"M {xy(P(L5 * 0.66, -hw5 * 0.46))} L {xy(P(L5 * 0.8, -hw5 * 0.34))}", 12, 0.95)
    return sil, fills + plate + glint


def _blizzard_streak(run, curl, w0, w1):
    """A wind streak: it follows the curve `run`, then (if `curl`) turns up and back round a circle that sits on the
    run's end, winding in a little, tapering from w0 to w1. Returns (outline, [shaded bands]). Each edge is shaded where
    it faces away from the light (bottom right): along the run that is the lower edge, round the top of the curl the
    inner edge, and the band thins to nothing where the streak runs along the light."""
    (x0, y0), (qx, qy), (x1, y1) = run
    path = []
    for i in range(25):
        t = i / 24
        path.append(((1 - t) ** 2 * x0 + 2 * (1 - t) * t * qx + t * t * x1, (1 - t) ** 2 * y0 + 2 * (1 - t) * t * qy + t * t * y1))
    if curl:
        r, turn = curl
        cx, cy = x1, y1 - r  # the curl starts at the run's end, heading the same way (right)
        n = 30
        for i in range(1, n + 1):
            a = 90 - turn * i / n  # anticlockwise on screen: up the far side, back over the top
            path.append(pt(cx, cy, r * (1 - 0.2 * i / n), a))  # it winds in a little, like a real gust
    total = sum(math.dist(p, q) for p, q in zip(path, path[1:]))
    top, low, top_in, low_in, run_len = [], [], [], [], 0.0
    for i, p in enumerate(path):
        q0, q1 = path[max(i - 1, 0)], path[min(i + 1, len(path) - 1)]
        dx, dy = q1[0] - q0[0], q1[1] - q0[1]
        d = math.hypot(dx, dy) or 1
        nx, ny = dy / d, -dx / d  # the normal on the streak's left-hand side (up, along the run)
        if i:
            run_len += math.dist(path[i - 1], p)
        w = (w0 + (w1 - w0) * run_len / total) / 2
        away = (nx + ny) / math.sqrt(2)  # > 0: the left-hand edge faces away from the light
        f_top = min(max(away / 0.5, 0), 1)
        f_low = min(max(-away / 0.5, 0), 1)
        top.append((p[0] + nx * w, p[1] + ny * w))
        low.append((p[0] - nx * w, p[1] - ny * w))
        top_in.append((p[0] + nx * w * (1 - 0.85 * f_top), p[1] + ny * w * (1 - 0.85 * f_top)))
        low_in.append((p[0] - nx * w * (1 - 0.85 * f_low), p[1] - ny * w * (1 - 0.85 * f_low)))
    bands = [low_in + low[::-1]]
    if any(t != e for t, e in zip(top_in, top)):
        bands.append(top_in + top[::-1])
    return top + low[::-1], bands


def _blizzard_seam(c1, c2, length):
    """A short ink seam where two cloud lumps meet: it starts on the silhouette at their upper crossing and runs into
    the cloud, so it reads as the dip between two bumps."""
    (x1, y1, r1), (x2, y2, r2) = c1, c2
    dx, dy = x2 - x1, y2 - y1
    d = math.hypot(dx, dy)
    a = (r1 * r1 - r2 * r2 + d * d) / (2 * d)
    h = math.sqrt(max(r1 * r1 - a * a, 0))
    mx, my = x1 + a * dx / d, y1 + a * dy / d
    p = min((mx + h * dy / d, my - h * dx / d), (mx - h * dy / d, my + h * dx / d), key=lambda q: q[1])  # the upper one
    start = (p[0] - 3, p[1] - 6)  # a hair outside, so it joins the outline
    end = (p[0] + length * 0.2, p[1] + length)
    ctrl = (p[0] - length * 0.25, p[1] + length * 0.55)
    return f'<path d="M {xy(start)} Q {xy(ctrl)} {xy(end)}" fill="none" stroke="{INK}" stroke-width="7" stroke-linecap="round"/>'


def sky_Blizzard():
    """Blizzard: a big ice snowflake, tilted, six chunky arms of unequal length each with a V of branches, cut into lit
    and shaded halves round a hexagonal plate; over the corner of a pale cloud that blows two wind streaks of unequal
    length, the long one curling off."""
    flake_sil, flake_art = _blizzard_flake()
    bx, by, bw, bh = BLIZZARD_CLOUD_BASE
    cloud = "".join(f'<circle cx="{x}" cy="{y}" r="{r}"/>' for x, y, r in BLIZZARD_CLOUD)
    cloud += f'<rect x="{bx}" y="{by}" width="{bw}" height="{bh}" rx="{bh // 2}"/>'
    cd, ca = cel(cloud, "#DDE5F0", "#AEBBD0", "#FFFFFF", s=16, l=10, ink=False)
    seam = _blizzard_seam(BLIZZARD_CLOUD[0], BLIZZARD_CLOUD[1], 28)
    wind_sil, wind = "", ""
    for run, curl, w0, w1 in BLIZZARD_WIND:
        o, bands = _blizzard_streak(run, curl, w0, w1)
        wind_sil += f'<path d="{poly(o)}"/>'
        wind += f'<path d="{poly(o)}" fill="#E6F4FF"/>' + "".join(f'<path d="{poly(b)}" fill="#A3CDEF"/>' for b in bands)
    defs = cd + f'<g id="blizzardFlake">{flake_sil}</g>'
    art = (wind + ca + seam
           + f'<use href="#blizzardFlake" fill="{INK}" stroke="{INK}" stroke-width="26" stroke-linejoin="round"/>'
           + flake_art)
    sil = f'{wind_sil}{cloud}{flake_sil}<path d="{poly(BLIZZARD_WEB)}" stroke-width="0"/>'
    return svg(defs, sil, art)


# ------------------------------------------------------------------ sky event: Toxic Fog (GUI round 27)
TOXICFOG_FOG = ("#A6D83A", "#6A9C26", "#D6EF7A")      # the fog bank: base, shadow, light
TOXICFOG_SLIME = ("#78D62A", "#43941E", "#AEEF5C")    # the drips
TOXICFOG_BUBBLE = ("#B4EE52", "#6CB02A", "#E2FB9C")   # the bubbles
TOXICFOG_FIT = (264, 262, 0.92, 256, 258)  # drawn about (264, 262), scaled to sit with the sun and moon at (256, 258)
# the bank's outline, clockwise from its lower left: lumps of four sizes over the top, a sagging underside
TOXICFOG_START = (70, 344)
TOXICFOG_LUMPS = [(104, 236, 60), (262, 170, 90), (360, 216, 62), (452, 318, 72)]  # to x, to y, radius
TOXICFOG_UNDER = [("C", (466, 344), (432, 362), (400, 354)), ("Q", (332, 372), (270, 356)),
                  ("Q", (196, 372), (132, 358)), ("C", (112, 354), (86, 356), (70, 344))]
# x, top (hidden in the fog), bottom of the drop, width at the top: no two alike
TOXICFOG_DRIPS = [(118, 326, 446, 52), (222, 338, 418, 36), (346, 330, 482, 62)]
# cx, cy, r: one rising out of the fog, one already loose
TOXICFOG_BUBBLES = [(370, 150, 52), (448, 76, 33)]


def _toxicfog_p(x, y):
    """A point of the drawing, fitted to the canvas (TOXICFOG_FIT)."""
    cx, cy, k, tx, ty = TOXICFOG_FIT
    return (tx + (x - cx) * k, ty + (y - cy) * k)


def _toxicfog_k(v):
    return v * TOXICFOG_FIT[2]


def _toxicfog_bank():
    d = f"M {xy(_toxicfog_p(*TOXICFOG_START))}"
    for x, y, r in TOXICFOG_LUMPS:
        d += f" A {f(_toxicfog_k(r))} {f(_toxicfog_k(r))} 0 0 1 {xy(_toxicfog_p(x, y))}"
    for seg in TOXICFOG_UNDER:
        d += f" {seg[0]} " + " ".join(xy(_toxicfog_p(*q)) for q in seg[1:])
    return d + " Z"


def _toxicfog_drip(x, y0, y1, w):
    """One slime drip as a single path: hangs from the fog at full width, thins to a neck, ends in a round drop."""
    P = _toxicfog_p
    a, r, b = w / 2, w * 0.56, w * 0.3
    yc = y1 - r
    L = yc - y0
    lft, rgt = P(x - r * 0.82, yc - r * 0.55), P(x + r * 0.82, yc - r * 0.55)
    return (f"M {xy(P(x - a, y0))} C {xy(P(x - a, y0 + 0.45 * L))} {xy(P(x - b, yc - 1.3 * r))} {xy(lft)} "
            f"A {f(_toxicfog_k(r))} {f(_toxicfog_k(r))} 0 1 0 {xy(rgt)} "
            f"C {xy(P(x + b, yc - 1.3 * r))} {xy(P(x + a, y0 + 0.45 * L))} {xy(P(x + a, y0))} Z")


def sky_ToxicFog():
    """Toxic Fog: a low, lumpy bank of sickly green fog. Slime hangs off its underside in drips of unequal length,
    one bubble rises out of its top and a smaller one has already come loose."""
    P, K = _toxicfog_p, _toxicfog_k
    bank = f'<path d="{_toxicfog_bank()}"/>'
    bd, ba = cel(bank, *TOXICFOG_FOG, s=24, l=14)
    defs, drips, sil = bd, "", ""
    for x, y0, y1, w in TOXICFOG_DRIPS:
        d = f'<path d="{_toxicfog_drip(x, y0, y1, w)}"/>'
        dd, da = cel(d, *TOXICFOG_SLIME, s=10, l=6)
        defs += dd
        drips += da
        sil += d
    bubbles = ""
    for cx, cy, r in TOXICFOG_BUBBLES:
        c = f'<circle cx="{f(P(cx, cy)[0])}" cy="{f(P(cx, cy)[1])}" r="{f(K(r))}"/>'
        cd, ca = cel(c, *TOXICFOG_BUBBLE, s=K(r) * 0.36, l=K(r) * 0.2)
        defs += cd
        bubbles += ca
        sil += c
    # the seams where one lump of fog rolls over the next: each runs in from a notch of the outline, unequal lengths
    seams = "".join(
        f'<path d="M {xy(P(*a))} Q {xy(P(*b))} {xy(P(*c))}" fill="none" stroke="{INK}" stroke-width="8" stroke-linecap="round"/>'
        for a, b, c in (((262, 184), (246, 214), (254, 246)), ((108, 250), (128, 264), (140, 288))))
    bx, by, br = TOXICFOG_BUBBLES[0]
    art = (f'{drips}{bubbles}{ba}{seams}'
           f'{hl(arc(*P(bx, by), K(br - 16), 200, 250), 11, 0.95)}'
           f'{hl(arc(*P(196, 252), K(64), 205, 240), 12, 0.9)}')
    return svg(defs, sil + bank, art)


# Aurora (Neon): a round patch of night sky with a band of light rolling across it, standing on a mountain range that
# is wider than the sky at its foot. The band is flat light (no shading facets, so it never reads as crystal): green
# along its hem, rising in rays of unequal height and width to Neon pink tips, with brighter streaks up some rays.
AURORA_SKY = (256, 236, 196)  # the night disc: centre x, y, radius
AURORA_HEM = [(40, 300), (120, 312), (200, 300), (270, 270), (340, 238), (410, 222), (480, 226)]
AURORA_RAYS = [  # (x, width, height above the hem); the notch between two rays is NOTCH above the hem
    (62, 34, 100), (106, 42, 154), (150, 28, 96), (196, 46, 182), (246, 30, 124), (292, 48, 160), (340, 28, 108),
    (386, 42, 144), (436, 34, 94),
]
AURORA_NOTCH = [40, 52, 44, 58, 46, 54, 42, 50, 40, 44]  # one per gap, and both ends
AURORA_SPLIT_UP = 58  # pink from this far above the hem
AURORA_STREAKS = [(106, 20, 120), (196, 24, 150), (292, 22, 128)]  # (x, width, height above the hem)
AURORA_MOUNTAIN = [(34, 474), (108, 384), (138, 402), (198, 324), (262, 412), (350, 302), (414, 392), (440, 376),
                   (480, 474)]
AURORA_SNOW = [
    [(198, 324), (178, 350), (189, 344), (197, 355), (208, 343), (218, 350)],
    [(350, 302), (328, 336), (340, 329), (348, 342), (360, 330), (368, 339), (374, 336)],
]
AURORA_SNOW_SHADE = [
    [(198, 324), (199, 353), (208, 343), (218, 350)],
    [(350, 302), (352, 340), (360, 330), (368, 339), (374, 336)],
]


def _aurora_hem_y(x):
    pts = AURORA_HEM
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        if x0 <= x <= x1:
            return y0 + (y1 - y0) * (x - x0) / (x1 - x0)
    return pts[0][1] if x < pts[0][0] else pts[-1][1]


def _aurora_band():
    """The band: rays along the top (each a tall narrow spike leaning a little right), the hem back underneath."""
    top = []
    xs = [x for x, _, _ in AURORA_RAYS]
    x_start = xs[0] - 60
    top.append((x_start, _aurora_hem_y(x_start) - AURORA_NOTCH[0]))
    for i, (x, w, h) in enumerate(AURORA_RAYS):
        top += [(x - w / 2, _aurora_hem_y(x - w / 2) - AURORA_NOTCH[i] - 6), (x + w * 0.12, _aurora_hem_y(x) - h),
                (x + w / 2, _aurora_hem_y(x + w / 2) - AURORA_NOTCH[i + 1] - 6)]
    x_end = xs[-1] + 60
    top.append((x_end, _aurora_hem_y(x_end) - AURORA_NOTCH[-1]))
    hem = [(x, y) for x, y in AURORA_HEM[::-1]]
    return poly(top + [(x_end + 40, _aurora_hem_y(x_end))] + hem + [(x_start - 40, _aurora_hem_y(x_start))])


def sky_Aurora():
    """Aurora: a disc of night sky with a band of light across it (flat green hem, rays of unequal size up to Neon pink
    tips, brighter streaks up three rays), on a slate mountain range wider than the disc, snow on the two peaks. One
    light from the top left: the sky and the mountains carry shadow and light crescents; the caps' right halves shade."""
    cx, cy, r = AURORA_SKY
    disc = f'<circle cx="{cx}" cy="{cy}" r="{r}"/>'
    mountain = poly(AURORA_MOUNTAIN)
    band = _aurora_band()
    pink_split = []
    for x, y in AURORA_HEM:
        pink_split.append((x, y - AURORA_SPLIT_UP))
    pink_region = poly([(-20, pink_split[0][1])] + pink_split + [(540, pink_split[-1][1]), (540, -40), (-20, -40)])
    sd, sa = cel(disc, "#2B2452", "#1D173C", "#3D3470", s=26, l=16)
    md, ma = cel(f'<path d="{mountain}"/>', "#575073", "#36304F", "#7A72A0", s=24, l=14)
    streaks = "".join(
        f'<path d="{poly([(x - w / 2, _aurora_hem_y(x) + 30), (x + w / 2, _aurora_hem_y(x) + 30), (x + w * 0.16, _aurora_hem_y(x) - h), (x - w * 0.04, _aurora_hem_y(x) - h)])}"/>'
        for x, w, h in AURORA_STREAKS)
    defs = (sd + md + f'<clipPath id="auroraSky"><circle cx="{cx}" cy="{cy}" r="{r}"/></clipPath>'
            f'<clipPath id="auroraBand"><path d="{band}"/></clipPath>'
            f'<clipPath id="auroraPink"><path d="{pink_region}"/></clipPath>')
    light = (f'<g clip-path="url(#auroraSky)">'
             f'<path d="{band}" fill="#45DE82"/>'
             f'<g clip-path="url(#auroraBand)">'
             f'<path d="{pink_region}" fill="#FF45C6"/>'
             f'<g fill="#B4FFCE">{streaks}</g>'
             f'<g clip-path="url(#auroraPink)" fill="#FFB8EC">{streaks}</g></g>'
             f'<path d="{band}" fill="none" stroke="{INK}" stroke-width="7" stroke-linejoin="round"/></g>')
    snow = "".join(f'<path d="{poly(c)}" fill="#F3F6FF"/>' for c in AURORA_SNOW)
    shade = "".join(f'<path d="{poly(c)}" fill="#BCC6E6"/>' for c in AURORA_SNOW_SHADE)
    art = (sa + light
           + f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="none" stroke="{INK}" stroke-width="{LINE}"/>'
           + hl("M 188 196 L 194 168", 8, 0.9)
           + ma + snow + shade
           + "".join(f'<path d="{poly(c)}" fill="none" stroke="{INK}" stroke-width="6" stroke-linejoin="round"/>'
                     for c in AURORA_SNOW))
    return svg(defs, f'{disc}<path d="{mountain}"/>', art)


# Thunderstorm (Electric): a heavy storm cloud with a zigzag bolt breaking out beneath it.
# The cloud is one path of arcs (lobes of unequal size), so its ink line runs only round the outside.
THUNDERSTORM_CLOUD_START = (56, 238)
THUNDERSTORM_CLOUD = [  # (to point, arc radius, large-arc flag): clockwise, each arc bulging outward
    ((72, 158), 44, 0),    # small left lobe
    ((150, 96), 62, 0),    # upper-left lobe
    ((318, 74), 100, 0),   # the big crown
    ((402, 132), 56, 0),   # right lobe
    ((448, 222), 52, 0),   # far right lobe
    ((374, 270), 58, 0),   # the hanging belly, right to left
    ((252, 280), 84, 0),
    ((138, 272), 72, 0),
    ((56, 238), 48, 0),
]
# the dark underside: below the front puffs' lower edges (unequal scallops bulging down), left to right
THUNDERSTORM_BELLY_START = (20, 198)
THUNDERSTORM_BELLY = [((128, 220), 62, 0), ((206, 234), 44, 0), ((352, 214), 88, 0), ((492, 178), 80, 0)]
THUNDERSTORM_BOLT = [(214, 204), (362, 204), (304, 316), (392, 302), (300, 404), (330, 396), (186, 484),
                     (240, 364), (150, 374)]
THUNDERSTORM_COLS = ("#766C98", "#463D62", "#A59BC6")  # cloud: body, underside and shade, lit rim


def _thunderstorm_lumps(start, segs, close=True, sweep=1):
    d = f"M {xy(start)}"
    for p, r, large in segs:
        d += f" A {f(r)} {f(r)} 0 {large} {sweep} {xy(p)}"
    return d + (" Z" if close else "")


def sky_Thunderstorm():
    """Thunderstorm: a heavy purple-grey storm cloud, lobes of unequal size over a dark underside, with one big
    jagged bolt breaking out from under it (legs of unequal length, one small extra jog)."""
    cloud = _thunderstorm_lumps(THUNDERSTORM_CLOUD_START, THUNDERSTORM_CLOUD)
    bolt = poly(THUNDERSTORM_BOLT)
    body, dark, rim = THUNDERSTORM_COLS
    cd, ca = cel(f'<path d="{cloud}"/>', body, dark, rim, s=24, l=14, ink=False)
    bd, ba = cel(f'<path d="{bolt}"/>', "#FFE23C", "#F0A818", "#FFF5A6", s=16, l=10)
    # the scallops bulge down, so walking left to right they turn the other way: sweep 0
    edge = _thunderstorm_lumps(THUNDERSTORM_BELLY_START, THUNDERSTORM_BELLY, close=False, sweep=0)
    belly = edge + " L 520 520 L -10 520 Z"
    # the right lobe's circle carried on inside the crown: the crown sits behind it
    fold = arc(346.9, 122, 56, 190, 239)
    defs = cd + bd + f'<clipPath id="thunderCloud"><path d="{cloud}"/></clipPath>'
    art = (ba + hl("M 176 356 L 192 314", 11, 0.9) + ca
           + f'<g clip-path="url(#thunderCloud)"><path d="{belly}" fill="{dark}"/>'
           f'<path d="{edge}" fill="none" stroke="{INK}" stroke-width="7" stroke-linecap="round"/></g>'
           + f'<path d="{fold}" fill="none" stroke="{INK}" stroke-width="8" stroke-linecap="round"/>'
           + f'<path d="{cloud}" fill="none" stroke="{INK}" stroke-width="{LINE}" stroke-linejoin="round"/>'
           + hl(arc(146, 152, 44, 198, 248), 12, 0.92))
    return svg(defs, f'<path d="{cloud}"/><path d="{bolt}"/>', art)


STARLIGHT_TIPS = [(0, 234), (73, 215), (143, 225), (217, 209), (289, 221)]  # angle from the top point, reach: none alike
STARLIGHT_VALLEYS = [120, 112, 124, 114, 118]  # the notch after each point
STARLIGHT_TABLE = [83, 75, 81, 73, 79]  # the table's corner on each point's ridge
STARLIGHT_TONES = ["#FFFFFF", "#DDF6FF", "#A9E4FB", "#6FC0EC", "#4592D2"]  # brightest to deepest facet
STARLIGHT_TABLE_TONE = "#C4ECFD"  # the flat top: a shade under the brightest facets, so its glint shows


def _starlight_tone(a, b, c):
    """The facet's tone from its tilt: the gem is a low pyramid (girdle at height 0, table raised), lit from the top
    left and a little from the front."""
    ux, uy, uz = b[0] - a[0], b[1] - a[1], b[2] - a[2]
    vx, vy, vz = c[0] - a[0], c[1] - a[1], c[2] - a[2]
    nx, ny, nz = uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx
    if nz < 0:
        nx, ny, nz = -nx, -ny, -nz
    n = math.sqrt(nx * nx + ny * ny + nz * nz)
    lx, ly, lz = -0.62, -0.62, 0.48
    ln = math.sqrt(lx * lx + ly * ly + lz * lz)
    v = (nx * lx + ny * ly + nz * lz) / (n * ln)
    for i, t in enumerate((0.86, 0.66, 0.42, 0.12)):
        if v > t:
            return STARLIGHT_TONES[i]
    return STARLIGHT_TONES[4]


def sky_Starlight():
    """Starlight: one big five-point star cut like a gem, leaning a little. A raised pentagon table, each point cut into
    a lit and a shaded half along its ridge, small facets in the notches; points of unequal reach. One hard glint."""
    rot, H = -78, 58

    def at(r, a, z=0):
        return (r * math.cos(math.radians(rot + a)), r * math.sin(math.radians(rot + a)), z)
    tips = [at(r, a) for a, r in STARLIGHT_TIPS]
    vals = [at(STARLIGHT_VALLEYS[i], (a + STARLIGHT_TIPS[(i + 1) % 5][0] + (360 if i == 4 else 0)) / 2)
            for i, (a, r) in enumerate(STARLIGHT_TIPS)]
    table = [at(STARLIGHT_TABLE[i], a, H) for i, (a, r) in enumerate(STARLIGHT_TIPS)]
    # centre the star's box on the canvas
    ox = 256 - (min(p[0] for p in tips) + max(p[0] for p in tips)) / 2
    oy = 256 - (min(p[1] for p in tips) + max(p[1] for p in tips)) / 2
    tips, vals, table = ([(p[0] + ox, p[1] + oy, p[2]) for p in ps] for ps in (tips, vals, table))
    P = lambda ps: poly([p[:2] for p in ps])
    outline = [p for i in range(5) for p in (tips[i], vals[i])]
    facets = []
    for i in range(5):
        q, t, vl, vr, qn = table[i], tips[i], vals[i - 1], vals[i], table[(i + 1) % 5]
        facets += [([q, vl, t], _starlight_tone(q, vl, t)), ([q, t, vr], _starlight_tone(q, t, vr)),
                   ([q, vr, qn], _starlight_tone(q, vr, qn))]
    face = "".join(f'<path d="{P(pts)}" fill="{c}" stroke="{c}" stroke-width="1.5" stroke-linejoin="round"/>' for pts, c in facets)
    top = f'<path d="{P(table)}" fill="{STARLIGHT_TABLE_TONE}"/>'
    ridges = "".join(f'<path d="M {xy(table[i])} L {xy(tips[i])} M {xy(table[i])} L {xy(vals[i])} M {xy(table[i])} L {xy(vals[i - 1])}" '
                     f'fill="none" stroke="{INK}" stroke-width="6" stroke-linecap="round"/>' for i in range(5))
    tline = f'<path d="{P(table)}" fill="none" stroke="{INK}" stroke-width="6" stroke-linejoin="round"/>'
    # the glint: along the table's edge that faces the light, set in from it
    a, b = table[4], table[0]
    cxx, cyy = sum(p[0] for p in table) / 5, sum(p[1] for p in table) / 5
    k = 0.2
    g0 = (a[0] + (cxx - a[0]) * k + (b[0] - a[0]) * 0.16, a[1] + (cyy - a[1]) * k + (b[1] - a[1]) * 0.16)
    g1 = (b[0] + (cxx - b[0]) * k - (b[0] - a[0]) * 0.3, b[1] + (cyy - b[1]) * k - (b[1] - a[1]) * 0.3)
    star = poly([p[:2] for p in outline])
    art = (face + top + ridges + tline + hl(f"M {xy(g0)} L {xy(g1)}", 12, 0.95)
           + f'<path d="{star}" fill="none" stroke="{INK}" stroke-width="{LINE}" stroke-linejoin="round"/>')
    return svg("", f'<path d="{star}"/>', art)


# ------------------------------------------------------------------ sky event: Snowfall (Christmas 2026, 2026-12-18)
# Different from Blizzard (one big ice flake and wind): a soft, fat snow cloud with round-armed flakes drifting straight
# down from it, and a peppermint (the event's mutation, Peppermint (214, 18, 40)) caught in the snow.
SNOWFALL_CLOUD = [(150, 196, 62), (238, 148, 84), (332, 182, 70), (398, 226, 46), (98, 238, 38)]  # lumps: x, y, r
SNOWFALL_CLOUD_BASE = (66, 218, 372, 64)  # x, y, width, height of the flat underside
# flakes: centre, arm reach, arm width, tilt (degrees); one big, one small, a speck
SNOWFALL_FLAKES = [(148, 384, 78, 30, 12), (270, 322, 40, 19, -6)]
SNOWFALL_DOTS = [(238, 432, 15), (96, 296, 12)]  # the round flakes still falling: x, y, r
SNOWFALL_MINT = (378, 400, 80)  # the peppermint: centre and radius
SNOWFALL_RED, SNOWFALL_RED_DARK = "#D6122A", "#9C0C1E"


def _snowfall_flake(cx, cy, reach, aw, tilt):
    """One fat snowflake as filled shapes: six round-ended arms, a V of short branches on each, a round middle."""
    parts = []
    for k in range(6):
        a = tilt + k * 60
        parts.append(f'<rect x="{f(-aw / 2)}" y="{f(-reach)}" width="{f(aw)}" height="{f(reach)}" rx="{f(aw / 2)}" '
                     f'transform="translate({f(cx)} {f(cy)}) rotate({f(a)})"/>')
        bw, bl = aw * 0.82, reach * 0.42
        for side in (-1, 1):
            parts.append(f'<rect x="{f(-bw / 2)}" y="{f(-bl)}" width="{f(bw)}" height="{f(bl)}" rx="{f(bw / 2)}" '
                         f'transform="translate({f(cx)} {f(cy)}) rotate({f(a)}) translate(0 {f(-reach * 0.6)}) rotate({side * 50})"/>')
    parts.append(f'<circle cx="{f(cx)}" cy="{f(cy)}" r="{f(aw * 0.95)}"/>')
    return "".join(parts)


def _snowfall_mint(cx, cy, r):
    """A round peppermint: eight curved wedges, red and white in turn, under a pale rim. Returns (fill art, outline)."""
    wedges = []
    n = 8
    for i in range(n):
        a0, a1 = -100 + i * 360 / n, -100 + (i + 1) * 360 / n
        p0, p1 = pt(cx, cy, r, a0), pt(cx, cy, r, a1)
        c0 = pt(cx, cy, r * 0.55, a0 + 22)  # the swirl: each edge bows clockwise
        c1 = pt(cx, cy, r * 0.55, a1 + 22)
        if i % 2 == 0:
            d = (f"M {f(cx)} {f(cy)} Q {xy(c0)} {xy(p0)} A {f(r)} {f(r)} 0 0 1 {xy(p1)} Q {xy(c1)} {f(cx)} {f(cy)} Z")
            wedges.append(f'<path d="{d}" fill="{SNOWFALL_RED}"/>')
    disc = f'<circle cx="{f(cx)}" cy="{f(cy)}" r="{f(r)}"/>'
    return disc, "".join(wedges)


def sky_Snowfall():
    """Snowfall (Christmas 2026): a plump snow cloud, two fat flakes and round flakes drifting straight down under it,
    and a peppermint swirl sitting in the snow at the lower right."""
    cloud = "".join(f'<circle cx="{x}" cy="{y}" r="{r}"/>' for x, y, r in SNOWFALL_CLOUD)
    bx, by, bw, bh = SNOWFALL_CLOUD_BASE
    cloud += f'<rect x="{bx}" y="{by}" width="{bw}" height="{bh}" rx="{bh // 2}"/>'
    cd, ca = cel(cloud, "#EEF4FC", "#BCCBE0", "#FFFFFF", s=18, l=10, ink=False)
    flakes = "".join(_snowfall_flake(*fl) for fl in SNOWFALL_FLAKES)
    fd, fa = cel(flakes, "#F4FAFF", "#9EC4EA", "#FFFFFF", s=7, l=5, ink=False)
    dots = "".join(f'<circle cx="{x}" cy="{y}" r="{r}"/>' for x, y, r in SNOWFALL_DOTS)
    dd, da = cel(dots, "#F4FAFF", "#9EC4EA", "#FFFFFF", s=5, l=3, ink=False)
    mx, my, mr = SNOWFALL_MINT
    mint_disc, swirl = _snowfall_mint(mx, my, mr)
    md, ma = cel(mint_disc, "#FFFFFF", "#E3D6DC", "#FFFFFF", s=12, l=6, ink=False)
    # the mint's rim and a hard glint at its top left; a second shadow crescent darkens the red on the lower right
    mint = (ma + swirl
            + f'<circle cx="{mx}" cy="{my}" r="{mr - 14}" fill="none" stroke="#FFFFFF" stroke-width="7" stroke-opacity="0.55"/>'
            + f'<path d="M {xy(pt(mx, my, mr - 9, 200))} A {mr - 9} {mr - 9} 0 0 1 {xy(pt(mx, my, mr - 9, 250))}" fill="none" '
              f'stroke="#FFFFFF" stroke-width="12" stroke-linecap="round"/>'
            + f'<circle cx="{mx}" cy="{my}" r="{mr}" fill="none" stroke="{INK}" stroke-width="{LINE}"/>')
    # one hard glint on the big lump's lit shoulder (no seams: two seams read as a sleeping face)
    seam = hl(f"M {xy(pt(238, 148, 58, 200))} A 58 58 0 0 1 {xy(pt(238, 148, 58, 245))}", 14, 0.95)
    defs = cd + fd + dd + md
    art = ca + seam + fa + da + mint
    sil = cloud + flakes + dots + mint_disc
    return svg(defs, sil, art)


# The outer corona's flame tongues: (base centre angle, base half width in degrees, reach, lean of the tip in degrees).
# Hand-placed round the clock: uneven reach, uneven width, most leaning clockwise, two leaning back.
ECLIPSE_TONGUES = [(-90, 15, 216, 11), (-48, 11, 184, 6), (-10, 13, 206, 13), (30, 12, 196, -5), (70, 16, 214, 9),
                   (112, 10, 178, 10), (150, 15, 208, -7), (192, 12, 192, 8), (230, 11, 181, 12)]
ECLIPSE_BASE = 138  # the radius the tongues rise from
# The bright inner corona: a ring that swells in soft uneven licks, (angle, half width, swell), out of step with the
# outer tongues.
ECLIPSE_INNER = [(-128, 26, 12), (-62, 18, 6), (2, 30, 11), (70, 20, 4), (136, 28, 9), (204, 22, 13)]
ECLIPSE_INNER_BASE = 121


def _eclipse_flames(cx, cy, tongues, rv):
    """One closed path: each tongue rises out of the base circle and narrows into a leaning point; the gaps between
    tongues dip a little inside the base circle."""
    n = len(tongues)
    d = ""
    for i, (c, hw, reach, lean) in enumerate(tongues):
        ta = c + lean
        left, right, tip = pt(cx, cy, rv, c - hw), pt(cx, cy, rv, c + hw), pt(cx, cy, reach, ta)
        h = reach - rv
        if i == 0:
            d += f"M {xy(left)} "
        c1 = pt(cx, cy, rv + h * 0.48, c - hw * 0.92 + lean * 0.2)
        c2 = pt(cx, cy, reach - h * 0.30, ta - hw * 0.22)
        c3 = pt(cx, cy, reach - h * 0.42, ta + hw * 0.18)
        c4 = pt(cx, cy, rv + h * 0.36, c + hw * 0.98 + lean * 0.3)
        d += f"C {xy(c1)} {xy(c2)} {xy(tip)} C {xy(c3)} {xy(c4)} {xy(right)} "
        nc, nhw = tongues[(i + 1) % n][:2]
        if nc < c:
            nc += 360
        nleft = pt(cx, cy, rv, nc - nhw)
        d += f"Q {xy(pt(cx, cy, rv - 10, (c + hw + nc - nhw) / 2))} {xy(nleft)} "
    return d + "Z"


def _eclipse_glow(cx, cy, rv, swells):
    """A round ring edge with soft swells: the radius at each angle is the base plus every swell that reaches it."""
    pts = []
    for k in range(0, 360, 3):
        r = rv
        for a, hw, h in swells:
            dd = (k - a + 180) % 360 - 180
            if abs(dd) < hw:
                r += h * 0.5 * (1 + math.cos(math.pi * dd / hw))
        pts.append(pt(cx, cy, r, k))
    return poly(pts)


def sky_Eclipse():
    """Eclipse: a near-black violet moon over the sun, sitting a little low and right, so the white edge of the sun
    still shows on its top left. Round it a gold corona of uneven flame tongues over a pale inner corona."""
    cx, cy = 256, 256
    mx, my, R = 262, 263, 96
    corona = f'<path d="{_eclipse_flames(cx, cy, ECLIPSE_TONGUES, ECLIPSE_BASE)}"/>'
    cd, ca = cel(corona, "#FFC23A", "#EC8420", "#FFE184", s=18, l=11)
    inner = f'<path d="{_eclipse_glow(cx - 3, cy - 3, ECLIPSE_INNER_BASE, ECLIPSE_INNER)}" fill="#FFF2B0"/>'
    disc = f'<circle cx="{mx}" cy="{my}" r="{R}"/>'
    dd, da = cel(disc, "#2F2150", "#1F1536", "#45357A", s=18, l=11)
    craters = "".join(
        f'<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{ry}" fill="#251A40"/>'
        for x, y, rx, ry in ((296, 294, 21, 17), (240, 314, 12, 10), (300, 228, 9, 7)))
    defs = cd + dd + f'<clipPath id="eclipseClip">{disc}</clipPath>'
    art = (f'{ca}{inner}{da}<g clip-path="url(#eclipseClip)">{craters}</g>'
           f'<circle cx="{mx}" cy="{my}" r="{R}" fill="none" stroke="{INK}" stroke-width="{LINE}"/>'
           f'{hl(arc(mx, my, R + 11, 194, 250), 11, 0.95)}')
    return svg(defs, corona, art)


RAINBOWSKY_C = (266, 272)  # the arc's centre
RAINBOWSKY_RO, RAINBOWSKY_RI = 190, 80  # outer and inner radius of the bands
RAINBOWSKY_FOOT = 360  # the legs run on straight below the centre to here, hidden inside the clouds
# the two clouds: puffs (x, y, r) of unequal sizes and a flat-bottomed body (x, y, w, h, rx); the left one is the big one
RAINBOWSKY_CLOUD_BIG = ([(128, 318, 56), (78, 352, 38), (182, 344, 42), (60, 392, 24), (206, 390, 26)], (58, 352, 152, 72, 30))
RAINBOWSKY_CLOUD_SMALL = ([(374, 324, 36), (422, 306, 42), (458, 344, 22), (360, 366, 22)], (352, 330, 118, 56, 26))
RAINBOWSKY_CLOUD = ("#F2F5FF", "#BAC6E6", "#FFFFFF")


def _rainbowsky_tomb(r):
    """A half disc of radius r on the arc's centre, run straight down to the feet."""
    cx, cy = RAINBOWSKY_C
    return (f"M {f(cx - r)} {RAINBOWSKY_FOOT} L {f(cx - r)} {cy} A {f(r)} {f(r)} 0 0 1 {f(cx + r)} {cy} "
            f"L {f(cx + r)} {RAINBOWSKY_FOOT} Z")


def _rainbowsky_arch():
    cx, cy = RAINBOWSKY_C
    ro, ri, y = RAINBOWSKY_RO, RAINBOWSKY_RI, RAINBOWSKY_FOOT
    return (f"M {f(cx - ro)} {y} L {f(cx - ro)} {cy} A {ro} {ro} 0 0 1 {f(cx + ro)} {cy} L {f(cx + ro)} {y} "
            f"L {f(cx + ri)} {y} L {f(cx + ri)} {cy} A {ri} {ri} 0 0 0 {f(cx - ri)} {cy} L {f(cx - ri)} {y} Z")


def _rainbowsky_cel(shape, base, shadow, light, s, l, cut=None, lcut=None):
    """cel() for a cloud, no ink line (the puffs overlap). `cut`: keep the shadow below this height (the notch between
    the big cloud's top puffs), where a sliver on the top puff's right side above the notch read as a stray fleck.
    `lcut`: keep the light left of this x (the small cloud's right puff, whose light tip ran over its shadow tip at the
    notch under the top puff and showed as a lone white wedge inside the blue shadow)."""
    _CEL[0] += 1
    gid = f"cel{_CEL[0]}"
    big = '<rect x="-700" y="-700" width="1912" height="1912" fill="white"/>'
    mu = 'maskUnits="userSpaceOnUse" x="-700" y="-700" width="1912" height="1912"'
    defs = (f'<g id="{gid}">{shape}</g>'
            f'<mask id="{gid}s" {mu}>{big}<use href="#{gid}" transform="translate({-s} {-s})" fill="black"/>'
            + (f'<rect x="-700" y="-700" width="1912" height="{700 + cut}" fill="black"/>' if cut is not None else "")
            + '</mask>'
            f'<mask id="{gid}l" {mu}>{big}<use href="#{gid}" transform="translate({l} {l})" fill="black"/>'
            + (f'<rect x="{lcut}" y="-700" width="1000" height="1912" fill="black"/>' if lcut is not None else "")
            + '</mask>')
    art = (f'<use href="#{gid}" fill="{base}"/>'
           f'<use href="#{gid}" fill="{shadow}" mask="url(#{gid}s)"/>'
           f'<use href="#{gid}" fill="{light}" mask="url(#{gid}l)"/>')
    return defs, art


def _rainbowsky_cloud(cloud, s, l, cut=None, lcut=None):
    puffs, (x, y, w, h, rx) = cloud
    shape = "".join(f'<circle cx="{px}" cy="{py}" r="{pr}"/>' for px, py, pr in puffs) + f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}"/>'
    d, a = _rainbowsky_cel(shape, *RAINBOWSKY_CLOUD, s=s, l=l, cut=cut, lcut=lcut)
    # its own outline where it lies over the rainbow: every part stroked under the fill, so only the outer edge shows
    edge = f'<g fill="{INK}" stroke="{INK}" stroke-width="{LINE * 2}" stroke-linejoin="round">{shape}</g>'
    return d, shape, edge + a


def sky_RainbowSky():
    """Rainbow Sky: a rainbow arc in the game's six bands (red outside, uneven widths) standing on two fluffy clouds of
    clearly different sizes, one puff line on each cloud, one hard glint on the arc."""
    cx, cy = RAINBOWSKY_C
    ro, ri = RAINBOWSKY_RO, RAINBOWSKY_RI
    arch = f'<path d="{_rainbowsky_arch()}"/>'
    # the bands: half discs from the outside in (red first), clipped to the arch
    widths = [(RAINBOW_BANDS[i + 1][1] if i + 1 < len(RAINBOW_BANDS) else 1.0) - at for i, (_, at) in enumerate(RAINBOW_BANDS)]
    r, bands = ro, ""
    for (col, _), w in zip(RAINBOW_BANDS, widths):
        bands += f'<path d="{_rainbowsky_tomb(r)}" fill="{col}"/>'
        r -= w * (ro - ri)
    ad, aa = cel(arch, "none", *RAINBOW_SHADE, s=15, l=11)
    bd, bshape, ba = _rainbowsky_cloud(RAINBOWSKY_CLOUD_BIG, 20, 11, 302)
    sd, sshape, sa = _rainbowsky_cloud(RAINBOWSKY_CLOUD_SMALL, 16, 9, lcut=462)
    puff_lines = (f'<path d="{arc(182, 344, 42, 200, 265)}" fill="none" stroke="{INK}" stroke-width="8" stroke-linecap="round"/>'
                  f'<path d="{arc(374, 324, 36, 288, 345)}" fill="none" stroke="{INK}" stroke-width="7" stroke-linecap="round"/>')
    defs = ad + bd + sd + f'<clipPath id="rainbowSkyClip">{arch}</clipPath>'
    art = (f'<g clip-path="url(#rainbowSkyClip)">{bands}</g>{aa}'
           f'{hl(arc(cx, cy, ro - 34, 198, 234), 12, 0.92)}'
           f'{ba}{sa}{puff_lines}')
    return svg(defs, arch + bshape + sshape, art)


# Meteor Shower (mutation Cosmic): a cratered violet meteor streaking down to the left, its flame tail in hard bands
# (violet outside, pink, orange next to the rock), and a smaller meteor behind it on a flatter path.

METEORSHOWER_ROCK = [(-10, 98), (24, 88), (58, 105), (98, 93), (138, 109), (178, 95), (210, 103), (250, 86), (288, 100), (322, 89)]
METEORSHOWER_SMALL_ROCK = [(4, 38), (62, 42), (124, 34), (178, 41), (244, 35), (300, 40)]

# The tail in the meteor's own frame: x runs back along the path, y across it (negative y faces the top left).
# Three nested flames, each with its own layout so no band echoes another: the violet outside is ragged (a tongue
# on each edge and the long point), the pink is one lean flame whose point sits above the axis, the orange core is
# a short rounded glow hugging the rock with its tip dipping below the axis.
METEORSHOWER_FLAME_OUT = ("M -4 -90 Q 120 -106 262 -96 Q 224 -76 212 -52 Q 322 -40 420 -8 Q 332 22 248 36 "
                          "Q 292 56 322 78 Q 160 102 -4 90 Z")
METEORSHOWER_FLAME_MID = "M 0 -72 Q 124 -54 320 -14 C 236 22 120 82 0 74 Z"
METEORSHOWER_FLAME_CORE = "M 0 -50 C 70 -56 150 -36 192 6 C 150 38 80 58 0 58 Z"

METEORSHOWER_SMALL_OUT = "M -2 -36 Q 90 -34 178 2 Q 90 30 -2 36 Z"
METEORSHOWER_SMALL_MID = "M 0 -22 Q 58 -20 112 6 Q 54 24 0 24 Z"


def _meteorshower_blob(cx, cy, radii, k=0.36):
    """A lumpy rock outline: an uneven polygon with flat faces and rounded corners (each corner rounded over the
    fraction k of its two edges)."""
    vs = [pt(cx, cy, r, a) for a, r in radii]
    n = len(vs)
    lerp = lambda a, b, t: (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t)
    d = f"M {xy(lerp(vs[-1], vs[0], 1 - k))}"
    for i in range(n):
        v, nxt = vs[i], vs[(i + 1) % n]
        d += f" Q {xy(v)} {xy(lerp(v, nxt, k))} L {xy(lerp(v, nxt, 1 - k))}"
    return d + " Z"


def _meteorshower_craters(spec):
    return "".join(
        f'<g transform="rotate({rot} {x} {y})">'
        f'<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{ry}" fill="#6E5AB4"/>'
        f'<ellipse cx="{x - rx * 0.18:.1f}" cy="{y - ry * 0.22:.1f}" rx="{rx * 0.66:.1f}" ry="{ry * 0.6:.1f}" fill="#4F3D8C"/></g>'
        for x, y, rx, ry, rot in spec)


def sky_MeteorShower():
    """Meteor Shower: a lumpy violet rock with three craters, its flame tail in hard bands of violet, pink and orange
    with uneven tongues, and a smaller meteor on a flatter path behind it."""
    cx, cy, ang = 158, 372, -40
    scx, scy, sang, ss = 88, 122, -20, 1.15  # the small meteor: its place, path angle and scale
    tr = f"translate({cx} {cy}) rotate({ang})"
    str_ = f"translate({scx} {scy}) rotate({sang}) scale({ss})"
    small_radii = [(a, r * ss) for a, r in METEORSHOWER_SMALL_ROCK]

    rock = f'<path d="{_meteorshower_blob(cx, cy, METEORSHOWER_ROCK)}"/>'
    small_rock = f'<path d="{_meteorshower_blob(scx, scy, small_radii)}"/>'
    rd, ra = cel(rock, "#9A7EE2", "#6650B6", "#CBB8FA", s=24, l=14)
    srd, sra = cel(small_rock, "#9A7EE2", "#6650B6", "#CBB8FA", s=13, l=8)
    fd, fa = cel(f'<path d="{METEORSHOWER_FLAME_OUT}"/>', "#965AFF", "#6E36DA", "#B68CFF", s=15, l=9, angle=ang, ink=False)
    sfd, sfa = cel(f'<path d="{METEORSHOWER_SMALL_OUT}"/>', "#965AFF", "#6E36DA", "#B68CFF", s=8, l=5, angle=sang, ink=False)

    flame = (f'<g transform="{tr}">{fa}'
             f'<path d="{METEORSHOWER_FLAME_MID}" fill="#FF5CC0"/>'
             f'<path d="{METEORSHOWER_FLAME_CORE}" fill="#FF9A2E"/></g>')
    small_flame = (f'<g transform="{str_}">{sfa}'
                   f'<path d="{METEORSHOWER_SMALL_MID}" fill="#FF5CC0"/></g>')

    craters = _meteorshower_craters([(cx + dx, cy + dy, rx, ry, rot) for dx, dy, rx, ry, rot in (
        (-20, 16, 27, 22, -18), (38, -34, 16, 13, 12), (46, 50, 11, 9, -30))])
    small_crater = _meteorshower_craters([(scx + 7, scy + 7, 11, 9, -10)])

    defs = (rd + srd + fd + sfd + f'<clipPath id="meteorshowerRockClip">{rock}</clipPath>'
            f'<clipPath id="meteorshowerSmallClip">{small_rock}</clipPath>')
    art = (f'{small_flame}{sra}<g clip-path="url(#meteorshowerSmallClip)">{small_crater}</g>'
           f'<path d="{_meteorshower_blob(scx, scy, small_radii)}" fill="none" stroke="{INK}" stroke-width="8" stroke-linejoin="round"/>'
           f'{flame}{ra}<g clip-path="url(#meteorshowerRockClip)">{craters}</g>'
           f'<path d="{_meteorshower_blob(cx, cy, METEORSHOWER_ROCK)}" fill="none" stroke="{INK}" stroke-width="{LINE}" stroke-linejoin="round"/>'
           f'{hl(arc(cx, cy, 66, 198, 236), 13, 0.95)}')
    sil = (f'<g transform="{str_}"><path d="{METEORSHOWER_SMALL_OUT}"/></g>{small_rock}'
           f'<g transform="{tr}"><path d="{METEORSHOWER_FLAME_OUT}"/></g>{rock}')
    return svg(defs, sil, art)


# ------------------------------------------------------------------ round 28: the SHOP's CODES tab (an old key)
# Codes unlock rewards: a chunky old copper key, tilted, its bow three uneven lobes round a hole, a teal gem set in the
# collar, a bit with three teeth of different sizes. Copper, not gold, so it never reads as the pass or the coin.
KEY_COPPER = ("#E3874B", "#B25A2E", "#FFBC86")  # base, shadow, light
KEY_EDGE = "#8A4322"  # the key's thickness, seen under it
KEY_GEM = ("#C9FFF5", "#5ADBC9", "#28A9A0", "#17736F")  # facets: facing the light .. facing away
KEY_TILT = 40  # degrees, clockwise: the bow up at the left, the bit down at the right
KEY_FIT = (185, 158, 1.04)  # where the bow's centre sits on the canvas, and the scale
KEY_DEPTH = 20  # how far the thickness shows below the key (and the hole's inner wall)

# Local frame: the bow's centre at the origin, the shaft running along +x, the teeth hanging toward +y.
KEY_LOBES = [(-60, 4, 58), (4, -62, 52), (14, 56, 46), (0, 0, 80)]  # x, y, radius: far, upper, lower, the middle
KEY_HOLE = (-6, -2, 50)
KEY_HOLE_INK = 12  # the ink showing inside the hole: thinner than the outline round the outside, so the hole stays open
KEY_COLLAR = (80, -50, 52, 100, 14)  # x, y, width, height, corner radius
# the blade: the shaft and the bit in one piece, the bit hanging off its end in three teeth of different sizes
KEY_BLADE = [(118, -30), (290, -30), (308, -12), (308, 72), (284, 72), (284, 118), (250, 118), (250, 52), (222, 52),
             (222, 90), (196, 90), (196, 30), (118, 30)]


def _key_lobed(lobes, n=240):
    """The outer edge of the union of the lobes, traced as the farthest hit along rays from the origin."""
    pts = []
    for i in range(n):
        a = 2 * math.pi * i / n
        ux, uy = math.cos(a), math.sin(a)
        best = 0.0
        for px, py, r in lobes:
            d = px * ux + py * uy
            disc = r * r - (px * px + py * py - d * d)
            if disc >= 0:
                best = max(best, d + math.sqrt(disc))
        pts.append((best * ux, best * uy))
    return pts


def _key_bow(grow=0):
    """The bow with its hole; `grow` widens the hole (the silhouette's, so its thick outline leaves the hole open)."""
    hx, hy, hr = KEY_HOLE
    hr += grow
    return f'<path d="{poly(_key_lobed(KEY_LOBES))} {circle_path(hx, hy, hr)}" fill-rule="evenodd"/>'


def _key_rect(r):
    x, y, w, h, rx = r
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}"/>'


def icon_key():
    """The CODES tab: an old copper key with a lobed bow, a gem in the collar and three uneven teeth."""
    cx, cy, k = KEY_FIT
    t = f"translate({cx} {cy}) rotate({KEY_TILT}) scale({k})"
    bow, collar = _key_bow(), _key_rect(KEY_COLLAR)
    blade = f'<path d="{poly(KEY_BLADE)}"/>'
    whole = f"{blade}{collar}{bow}"
    whole_sil = f"{blade}{collar}{_key_bow(OUTLINE / 2 - KEY_HOLE_INK)}"
    sd, sa = cel(blade, *KEY_COPPER, s=14, l=8, angle=KEY_TILT)
    cd, ca = cel(collar, *KEY_COPPER, s=14, l=8, angle=KEY_TILT)
    bd, ba = cel(bow, *KEY_COPPER, s=16, l=12, angle=KEY_TILT)
    # the gem: a lozenge in the collar, split into four facets
    gx, gy, gw, gh = 106, 0, 17, 31
    top, right, bottom, left = (gx, gy - gh), (gx + gw, gy), (gx, gy + gh), (gx - gw, gy)
    c = (gx, gy)
    g0, g1, g2, g3 = KEY_GEM
    gem = (f'<path d="{poly([c, left, top])}" fill="{g0}"/><path d="{poly([c, top, right])}" fill="{g1}"/>'
           f'<path d="{poly([c, bottom, left])}" fill="{g2}"/><path d="{poly([c, right, bottom])}" fill="{g3}"/>'
           f'<path d="{poly([top, right, bottom, left])}" fill="none" stroke="{INK}" stroke-width="7" stroke-linejoin="round"/>')
    edge = (f'<g transform="translate(0 {KEY_DEPTH})"><g transform="{t}" fill="{KEY_EDGE}" stroke="{INK}" '
            f'stroke-width="{LINE / k:.1f}" stroke-linejoin="round">{whole}</g></g>')
    art = (f"{edge}<g transform=\"{t}\">{sa}"
           f'<path d="M 150 0 L 268 0" stroke="{KEY_COPPER[1]}" stroke-width="8" stroke-linecap="round"/>'
           f"{ca}{ba}{gem}"
           f'{hl(arc(KEY_LOBES[0][0], KEY_LOBES[0][1], 40, 196, 244), 12, 0.9)}'
           f'</g>')
    sil = f'<g transform="{t}">{whole_sil}</g><g transform="translate(0 {KEY_DEPTH})"><g transform="{t}">{whole_sil}</g></g>'
    return svg(sd + cd + bd, sil, art)



# ------------------------------------------------------------------ launch (2026-12-10): the three game passes Max picked
# (x2 Coins 399 R$, Fast Dig 199 R$, VIP 249 R$; the vault note "Dig for Animals - Launch Passes and Codes"). The same
# hand: one thick ink outline round the whole shape, flat two-tone faces lit from the top left, hard white highlights.
def _label(x, y, text, size, fill="#FFFFFF", rot=0, stroke=18):
    """Chunky outlined words (Arial Black: on every Windows machine that renders these)."""
    t = f' transform="rotate({rot} {x} {y})"' if rot else ""
    return (f'<text x="{x}" y="{y}" text-anchor="middle" font-family="Arial Black, Arial" font-weight="900" '
            f'font-size="{size}" fill="{fill}" stroke="{INK}" stroke-width="{stroke}" paint-order="stroke" '
            f'stroke-linejoin="round"{t}>{text}</text>')


def _coin(cx, cy, R, T=26):
    face = f'<circle cx="{cx}" cy="{cy}" r="{R}"/>'
    d, a = cel(face, "#FFC93B", "#ECA42A", "#FFE38A", s=20, l=12)
    art = (f'<circle cx="{cx}" cy="{cy + T}" r="{R}" fill="#D8901A" stroke="{INK}" stroke-width="{LINE}"/>{a}'
           f'<circle cx="{cx}" cy="{cy}" r="{R - 26}" fill="none" stroke="#E6A124" stroke-width="11"/>'
           + faceted_star(cx, cy + 2, R * 0.42, R * 0.19, "#FFE9A0", "#E39A1E")
           + f'<path d="{poly(star_points(cx, cy + 2, R * 0.42, R * 0.19))}" fill="none" stroke="#B9781A" stroke-width="5" stroke-linejoin="round"/>'
           + hl(arc(cx, cy, R - 44, 200, 238), 11, 0.95))
    return d, face + f'<circle cx="{cx}" cy="{cy + T}" r="{R}"/>', art


def icon_x2coins():
    """x2 Coins: two gold coins, one behind the other, and a red x2 tag."""
    d1, s1, a1 = _coin(320, 178, 128)
    d2, s2, a2 = _coin(204, 282, 150)
    tag = '<rect x="250" y="330" width="228" height="140" rx="34" transform="rotate(-8 364 400)"/>'
    dt, at = cel(tag, "#FF5A48", "#D7322C", "#FF8F75", s=16, l=10, angle=-8)
    art = a1 + a2 + at + _label(366, 448, "x2", 132, rot=-8, stroke=20)
    return svg(d1 + d2 + dt, s1 + s2 + tag, art)


def icon_fastdig():
    """Fast Dig: the shovel diving fast, speed streaks behind it and a lightning bolt."""
    streaks = "".join(
        f'<path d="M {x0} {y0} L {x0 + 150} {y0 + 126}" stroke="{INK}" stroke-width="{w + 22}" stroke-linecap="round"/>'
        f'<path d="M {x0} {y0} L {x0 + 150} {y0 + 126}" stroke="#FFFFFF" stroke-width="{w}" stroke-linecap="round"/>'
        for x0, y0, w in ((58, 156, 26), (94, 72, 20), (46, 256, 18)))
    bolt = poly([(398, 214), (330, 330), (378, 330), (330, 452), (462, 296), (410, 296), (458, 214)])
    db, ab = cel(f'<path d="{bolt}"/>', "#FFD23F", "#F0A81E", "#FFF09A", s=14, l=9)
    art = streaks + shovel_art() + ab + hl("M 404 232 L 372 290", 9, 0.95)
    return svg(shovel_defs() + db, shovel_sil() + f'<path d="{bolt}"/>', art)


def icon_vip():
    """VIP: a gold crown with three gems over a purple VIP badge."""
    crown = poly([(118, 250), (100, 104), (190, 178), (256, 76), (322, 178), (412, 104), (394, 250)])
    band = '<rect x="110" y="236" width="292" height="62" rx="16"/>'
    dc, ac = cel(f'<path d="{crown}"/>', "#FFC93B", "#E39A1E", "#FFE58A", s=18, l=12)
    dbd, abd = cel(band, "#F2B02E", "#C98416", "#FFD873", s=12, l=8)
    badge = '<rect x="70" y="296" width="372" height="160" rx="40"/>'
    dg, ag = cel(badge, "#A25BF0", "#7A34C8", "#C796FF", s=18, l=12)
    gems = "".join(f'<circle cx="{x}" cy="{y}" r="{r}" fill="{c}" stroke="{INK}" stroke-width="8"/>'
                   for x, y, r, c in ((256, 266, 22, "#FF4F6E"), (176, 268, 15, "#3FD3FF"), (336, 268, 15, "#57E07A")))
    tips = "".join(f'<circle cx="{x}" cy="{y}" r="17" fill="#FFE58A" stroke="{INK}" stroke-width="8"/>' for x, y in ((100, 104), (256, 76), (412, 104)))
    art = ag + _label(256, 420, "VIP", 132, stroke=20) + ac + abd + gems + tips + hl("M 128 228 L 116 130", 11, 0.9)
    return svg(dc + dbd + dg, f'<path d="{crown}"/>' + band + badge + "".join(f'<circle cx="{x}" cy="{y}" r="17"/>' for x, y in ((100, 104), (256, 76), (412, 104))), art)


ICONS = {
    "icon_x2coins": icon_x2coins,  # launch: the three game passes
    "icon_fastdig": icon_fastdig,
    "icon_vip": icon_vip,
    "icon_upgrade": icon_upgrade,
    "icon_fence": icon_fence,
    "icon_backpack": icon_backpack,
    "icon_habitat": icon_habitat,
    "icon_coin": icon_coin,
    "icon_hammer": icon_hammer,
    "icon_clover": icon_clover,
    "snack_Carrot": snack_Carrot,
    "snack_RainbowCake": snack_RainbowCake,
    "snack_Berries": snack_Berries,
    "snack_GoldenTruffle": snack_GoldenTruffle,
    "snack_CrystalCandy": snack_CrystalCandy,
    "snack_Steak": snack_Steak,
    "snack_Fish": snack_Fish,
    "snack_BugMix": snack_BugMix,
    "icon_tree": icon_tree,
    "icon_wreath": icon_wreath,
    "decor_holly": decor_holly,
    "icon_advent": icon_calendar,
    "icon_next": icon_next,
    "icon_pass": icon_pass,
    "icon_key": icon_key,  # round 28: the SHOP's CODES tab
    "icon_animals": icon_animals,
    "icon_menu": icon_menu,
    "icon_arrow": icon_arrow,
    "icon_book": icon_book,
    "icon_shovel": icon_shovel,
    "icon_dig": icon_dig,
    "icon_chest": icon_chest,
    "icon_rebirth": icon_rebirth,
    "icon_scroll": icon_scroll,
    "icon_magnifier": icon_magnifier,
    "icon_gift": icon_gift,
    "icon_gear": icon_gear,
    "sky_GoldenHour": sky_GoldenHour,
    "sky_LavaMoon": sky_LavaMoon,
    "sky_MudRain": sky_MudRain,
    "sky_Blizzard": sky_Blizzard,
    "sky_ToxicFog": sky_ToxicFog,
    "sky_Aurora": sky_Aurora,
    "sky_Thunderstorm": sky_Thunderstorm,
    "sky_Starlight": sky_Starlight,
    "sky_Eclipse": sky_Eclipse,
    "sky_RainbowSky": sky_RainbowSky,
    "sky_MeteorShower": sky_MeteorShower,
    "sky_Snowfall": sky_Snowfall,  # Christmas 2026: on the Christmas sheet (atlas_xmas)
}

# the HUD button colour each icon sits on (Hud.luau plates and Theme.Swatch bottoms), for the review sheet
PLATES = {
    "icon_x2coins": (244, 128, 30),
    "icon_fastdig": (36, 138, 240),
    "icon_vip": (142, 66, 228),
    "icon_upgrade": (66, 47, 37),
    "icon_fence": (66, 47, 37),
    "icon_backpack": (110, 190, 245),
    "icon_habitat": (140, 220, 110),
    "icon_coin": (66, 47, 37),
    "icon_hammer": (66, 47, 37),
    "icon_clover": (66, 47, 37),
    "snack_Carrot": (66, 47, 37),
    "snack_RainbowCake": (66, 47, 37),
    "snack_Berries": (66, 47, 37),
    "snack_GoldenTruffle": (66, 47, 37),
    "snack_CrystalCandy": (66, 47, 37),
    "snack_Steak": (66, 47, 37),
    "snack_Fish": (66, 47, 37),
    "snack_BugMix": (66, 47, 37),
    "icon_tree": (176, 36, 42),
    "icon_wreath": (255, 196, 40),
    "decor_holly": (176, 36, 42),
    "icon_advent": (228, 50, 50),
    "icon_next": (46, 50, 78),
    "icon_pass": (190, 120, 255),
    "icon_key": (90, 190, 255),
    "icon_animals": (54, 186, 42),
    "icon_menu": (176, 116, 70),
    "icon_arrow": (176, 116, 70),
    "icon_book": (255, 120, 96),
    "icon_shovel": (120, 220, 90),
    "icon_dig": (244, 128, 30),
    "icon_chest": (255, 205, 70),
    "icon_rebirth": (190, 120, 255),
    "icon_scroll": (96, 190, 255),
    "icon_magnifier": (36, 138, 240),
    "icon_gift": (228, 50, 50),
    "icon_gear": (46, 50, 78),
    "sky_GoldenHour": (66, 47, 37),
    "sky_LavaMoon": (66, 47, 37),
    "sky_MudRain": (66, 47, 37),
    "sky_Blizzard": (66, 47, 37),
    "sky_ToxicFog": (66, 47, 37),
    "sky_Aurora": (66, 47, 37),
    "sky_Thunderstorm": (66, 47, 37),
    "sky_Starlight": (66, 47, 37),
    "sky_Eclipse": (66, 47, 37),
    "sky_RainbowSky": (66, 47, 37),
    "sky_MeteorShower": (66, 47, 37),
    "sky_Snowfall": (66, 47, 37),
}


def render(name, profile):
    svg_path = os.path.join(SRC, name + ".svg")
    png = os.path.join(OUT, name + ".png")
    if os.path.exists(png):
        os.remove(png)
    cmd = [
        EDGE, "--headless=new", "--disable-gpu", "--hide-scrollbars", "--no-first-run", "--no-default-browser-check",
        f"--user-data-dir={profile}", "--default-background-color=00000000", "--force-device-scale-factor=2",
        "--window-size=512,512", f"--screenshot={png}", "file:///" + svg_path.replace("\\", "/"),
    ]
    subprocess.run(cmd, timeout=90, capture_output=True)
    if not os.path.exists(png):
        raise RuntimeError(f"{name}: Edge wrote no screenshot")
    img = Image.open(png).convert("RGBA")
    box = img.getchannel("A").getbbox()
    corner = img.getpixel((2, 2))[3]
    margin = min(box[0], box[1], img.width - box[2], img.height - box[3]) if box else -1
    return img.size, corner, margin


def sheet(names):
    cell, pad = 300, 16
    img = Image.new("RGB", (cell * len(names), cell + 140), (34, 22, 30))
    d = ImageDraw.Draw(img)
    for i, name in enumerate(names):
        src = Image.open(os.path.join(OUT, name + ".png")).convert("RGBA")
        box = src.getchannel("A").getbbox()
        src = src.crop(box)
        x0 = i * cell
        d.rounded_rectangle((x0 + pad, pad, x0 + cell - pad, cell - pad), 36, fill=PLATES[name])
        big = src.copy()
        big.thumbnail((cell - 70, cell - 70), Image.LANCZOS)
        img.paste(big, (x0 + (cell - big.width) // 2, (cell - big.height) // 2), big)
        for k, s in enumerate((96, 48)):
            sx = x0 + 40 + k * 130
            d.rounded_rectangle((sx, cell + 10, sx + s + 16, cell + 26 + s), 12, fill=PLATES[name])
            small = src.copy()
            small.thumbnail((s, s), Image.LANCZOS)
            img.paste(small, (sx + 8 + (s - small.width) // 2, cell + 18 + (s - small.height) // 2), small)
    img.save(os.path.join(OUT, "_sheet.png"))


def main(argv):
    names = argv or list(ICONS)
    os.makedirs(SRC, exist_ok=True)
    os.makedirs(OUT, exist_ok=True)
    profile = tempfile.mkdtemp(prefix="dfa_icons2d_edge_")
    try:
        for name in names:
            with open(os.path.join(SRC, name + ".svg"), "w", encoding="utf-8", newline="\n") as fh:
                fh.write(ICONS[name]())
            size, corner, margin = render(name, profile)
            print(f"{name}: {size[0]}x{size[1]}, corner alpha {corner}, margin {margin} px")
    finally:
        shutil.rmtree(profile, ignore_errors=True)
    sheet([n for n in ICONS if os.path.exists(os.path.join(OUT, n + ".png"))])
    print("sheet:", os.path.join(OUT, "_sheet.png"))


if __name__ == "__main__":
    main(sys.argv[1:])
