"""Build a concept sheet (SVG) and render it to PNG with headless Chrome.
Usage (in this folder):
  py -B make_sheet.py <module>[,<module>...] <out name> ["title"] [first-last]
Designs from all modules are sorted by tier; first-last (e.g. 1-8) keeps only those tiers. Up to 8 per row."""
import importlib, os, subprocess, sys, tempfile, shutil
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import conceptlib as L

RARITY = {"Common": "#BEBEBE", "Uncommon": "#60C860", "Rare": "#5096F0", "Epic": "#AA64F0",
          "Legendary": "#FAB432", "Mythic": "#F0465A", "Secret": "#1E1E1E"}
CHROME = r"C:\Program Files\Google\Chrome\Application\chrome.exe"
NOTE = ("Concept drawings only, nothing built. Blade down, as held. About 7 studs tall, hand on the striped wrap. "
        "Glow only from Rare up. Black shapes below: the outline at a distance.")


def build(mod_names, out_name, title, tiers=None, per_row=8):
    fns = []
    for m in mod_names:
        fns += importlib.import_module(m).DESIGNS
    shovels = sorted((fn() for fn in fns), key=lambda s: s.num)
    if tiers:
        shovels = [s for s in shovels if tiers[0] <= s.num <= tiers[1]]
    rows = [shovels[i:i + per_row] for i in range(0, len(shovels), per_row)]
    colw, head = 300, 110
    sil_k = 0.42
    hero_h = 7.6 * L.S + 120
    sil_h = 7.6 * L.S * sil_k + 60
    row_h = hero_h + sil_h
    W = colw * max(len(r) for r in rows)
    H = int(head + row_h * len(rows))
    defs, body = [], []
    n = 0
    for ri, row in enumerate(rows):
        y0 = head + ri * row_h
        base = y0 + 7.6 * L.S + 10
        sil_top = y0 + hero_h
        sil_base = sil_top + 7.6 * L.S * sil_k + 30
        body.append(f'<rect x="0" y="{sil_top - 10:.0f}" width="{W}" height="{sil_h:.0f}" fill="#d9d6df"/>')
        for i, s in enumerate(row):
            defs.append(f'<g id="s{n}">{s.body(True)}</g>')
            defs.append(f'<g id="k{n}">{s.body(False)}</g>')
            cx = colw * i + colw / 2
            body.append(f'<use href="#s{n}" transform="translate({cx:.1f},{base:.1f})"/>')
            rc = RARITY[s.rarity]
            tc = "#ffffff" if s.rarity in ("Secret", "Mythic", "Rare", "Epic") else "#1b1b22"
            body.append(f'<text x="{cx:.1f}" y="{base + 42:.1f}" text-anchor="middle" font-family="Segoe UI, Arial" font-weight="700" font-size="25" fill="#ffffff">{s.name}</text>')
            body.append(f'<rect x="{cx - 78:.1f}" y="{base + 56:.1f}" width="156" height="30" rx="15" fill="{rc}" stroke="#ffffff" stroke-opacity=".5" stroke-width="2"/>')
            body.append(f'<text x="{cx:.1f}" y="{base + 77:.1f}" text-anchor="middle" font-family="Segoe UI, Arial" font-weight="700" font-size="17" fill="{tc}">#{s.num:02d}  {s.rarity}</text>')
            body.append(f'<use href="#k{n}" filter="url(#sil)" transform="translate({cx:.1f},{sil_base:.1f}) scale({sil_k})"/>')
            n += 1
    bg = ('<radialGradient id="bg" cx="0.5" cy="0.35" r="0.8"><stop offset="0" stop-color="#262a48"/>'
          '<stop offset="1" stop-color="#0e0f1c"/></radialGradient>')
    svg = (f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">'
           f'<defs>{bg}{"".join(L.D.items)}{"".join(defs)}</defs>'
           f'<rect width="{W}" height="{H}" fill="url(#bg)"/>'
           f'<text x="30" y="52" font-family="Segoe UI, Arial" font-weight="800" font-size="34" fill="#ffffff">{title}</text>'
           f'<text x="30" y="88" font-family="Segoe UI, Arial" font-size="20" fill="#b8bcd8">{NOTE}</text>'
           f'{"".join(body)}</svg>')
    here = os.path.dirname(os.path.abspath(__file__))
    svg_path = os.path.join(here, "out", out_name + ".svg")
    png_path = os.path.join(here, "out", out_name + ".png")
    with open(svg_path, "w", encoding="utf-8") as f:
        f.write(svg)
    if os.path.exists(png_path):
        os.remove(png_path)
    prof = tempfile.mkdtemp(prefix="concept_chrome_")
    try:
        subprocess.run([CHROME, "--headless=new", "--disable-gpu", "--hide-scrollbars", f"--user-data-dir={prof}",
                        f"--window-size={W},{H}", f"--screenshot={png_path}", "file:///" + svg_path.replace("\\", "/")],
                       check=True, capture_output=True, timeout=180)
    finally:
        shutil.rmtree(prof, ignore_errors=True)
    print(png_path, W, H, os.path.getsize(png_path))


if __name__ == "__main__":
    mods = sys.argv[1].split(",")
    title = sys.argv[3] if len(sys.argv) > 3 else "Shovel concepts"
    tiers = tuple(int(v) for v in sys.argv[4].split("-")) if len(sys.argv) > 4 else None
    build(mods, sys.argv[2], title, tiers)
