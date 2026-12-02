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
# rainbow snack that gives 100x luck and max digging on the digging bar"): three candidates for the Robux snack, not
# carrots, for Max to pick from. Hand-drawn like the other snacks (cel(): one crisp shadow and light from the top left).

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


def snack_RainbowApple():
    """A rainbow apple: the apple's two-lobed body in diagonal rainbow bands, a brown stem, one leaf, a crisp glint."""
    body = ("M 256 146 Q 300 112 352 120 Q 440 140 442 254 Q 444 362 362 424 Q 318 456 256 432 "
            "Q 194 456 150 424 Q 68 362 70 254 Q 72 140 160 120 Q 212 112 256 146 Z")
    grad = f'<linearGradient id="appleBands" gradientUnits="userSpaceOnUse" x1="120" y1="120" x2="400" y2="440">{rainbow_stops()}</linearGradient>'
    ad, aa = cel(f'<path d="{body}"/>', "url(#appleBands)", *RAINBOW_SHADE, s=26, l=14)
    leaf = "M 0 0 Q 46 -44 110 -14 Q 56 30 0 0 Z"
    ld, la = cel(f'<path d="{leaf}"/>', *GREEN_LEAF, s=10, l=6, angle=-28)
    stem = '<path d="M 258 150 Q 256 104 280 72" fill="none" stroke="#6B4423" stroke-width="16" stroke-linecap="round"/>'
    art = (aa + stem + f'<g transform="translate(276 102) rotate(-28)">{la}<path d="M 6 -2 L 96 -14" stroke="#3B8F33" stroke-width="5" stroke-linecap="round"/></g>'
           + hl("M 134 236 Q 140 186 176 160", 14, 0.95))
    sil = f'<path d="{body}"/><path d="M 258 150 Q 256 104 280 72" stroke="black" stroke-width="30"/><path d="{leaf}" transform="translate(276 102) rotate(-28)"/>'
    return svg(grad + ad + ld, sil, art)


def snack_RainbowShroom():
    """A rainbow mushroom: a dome cap in rainbow arcs (red outside, violet in the middle), white spots of different sizes,
    a cream stalk under the dark gills. It grows underground, where the game digs."""
    cap = "M 84 268 Q 86 118 256 98 Q 426 118 428 268 Q 380 300 256 302 Q 132 300 84 268 Z"
    stalk = "M 196 286 Q 186 370 170 428 Q 256 456 342 428 Q 326 370 316 286 Z"
    grad = f'<radialGradient id="shroomArcs" gradientUnits="userSpaceOnUse" cx="256" cy="300" r="214">{rainbow_stops([("#A35BE8", 0.0), ("#3F8CF0", 0.30), ("#5FD04A", 0.46), ("#FFD83A", 0.60), ("#FF9A2E", 0.74), ("#F04848", 0.86)])}</radialGradient>'
    sd, sa = cel(f'<path d="{stalk}"/>', "#FFF1DA", "#E3CCAA", "#FFFFFF", s=14, l=8)
    cd, ca = cel(f'<path d="{cap}"/>', "url(#shroomArcs)", *RAINBOW_SHADE, s=24, l=14)
    gills = '<path d="M 120 280 Q 256 318 392 280 Q 330 300 256 302 Q 182 300 120 280 Z" fill="#7A4E3A"/>'
    spots = [(168, 196, 26, 20, -12), (262, 150, 20, 15, 8), (344, 206, 30, 22, 18), (226, 238, 15, 11, -4), (372, 152, 12, 9, 0)]
    spot_art = "".join(f'<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{ry}" transform="rotate({r} {x} {y})" fill="#FFFDF6" stroke="{INK}" stroke-width="6"/>' for x, y, rx, ry, r in spots)
    art = sa + ca + gills + spot_art + f'<path d="{cap}" fill="none" stroke="{INK}" stroke-width="{LINE}" stroke-linejoin="round"/>'
    sil = f'<path d="{cap}"/><path d="{stalk}"/>'
    return svg(grad + sd + cd, sil, art)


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

ICONS = {
    "icon_upgrade": icon_upgrade,
    "icon_fence": icon_fence,
    "icon_backpack": icon_backpack,
    "icon_habitat": icon_habitat,
    "icon_coin": icon_coin,
    "icon_hammer": icon_hammer,
    "icon_clover": icon_clover,
    "snack_Carrot": snack_Carrot,
    "snack_RainbowCake": snack_RainbowCake,
    "snack_RainbowApple": snack_RainbowApple,
    "snack_RainbowShroom": snack_RainbowShroom,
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
}

# the HUD button colour each icon sits on (Hud.luau plates and Theme.Swatch bottoms), for the review sheet
PLATES = {
    "icon_upgrade": (66, 47, 37),
    "icon_fence": (66, 47, 37),
    "icon_backpack": (110, 190, 245),
    "icon_habitat": (140, 220, 110),
    "icon_coin": (66, 47, 37),
    "icon_hammer": (66, 47, 37),
    "icon_clover": (66, 47, 37),
    "snack_Carrot": (66, 47, 37),
    "snack_RainbowCake": (66, 47, 37),
    "snack_RainbowApple": (66, 47, 37),
    "snack_RainbowShroom": (66, 47, 37),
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
