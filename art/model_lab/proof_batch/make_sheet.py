"""Model lab: one sheet of the six proof-batch models (hero, the view the player sees, silhouette) with their numbers.

  py make_sheet.py [out.png]
Reads the renders the builders wrote under art/model_lab/<model>/out and writes proof_batch_sheet.png here.
"""
import os
import sys

from PIL import Image, ImageDraw, ImageFont

LAB = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "proof_batch_sheet.png")
ROWS = [
    ("Stone Pick (held tool, Common)", "1,480 / 2,000 tris", ["tool_pickaxe/out/Pick01_back_sheet.png", "tool_pickaxe/out/renders/Pick01_StonePick.png"]),
    ("Pit Lantern (held tool, Epic)", "2,432 / 2,600 tris", ["tool_lantern/out/PitLantern_sheet.png"]),
    ("Wheelbarrow (stud prop)", "300 / 350 tris, 4 colours", ["prop_wheelbarrow/out/render/Wheelbarrow.png", "prop_wheelbarrow/out/review/side_colour.png", "prop_wheelbarrow/out/review/sil64_side.png"]),
    ("Well (stud prop)", "286 / 700 tris, 6 colours", ["prop_well/out/review/sheet_views.png"]),
    ("Well beside the kit's Lamp, Barrel and Signpost, true scale", "", ["prop_well/out/review/lineup_true_scale.png", "prop_well/out/review/lineup_true_scale_sil.png"]),
    ("Dig Site Arch (brick landmark)", "4,058 / 6,000 tris (slot-check FAILs do not apply to a world landmark)", ["landmark_arch/out/renders/DigSiteArch_iso_front_big.png", "landmark_arch/out/review/DigSiteArch_far_sheet.png"]),
    ("Miner kit round 4: tuned four (left), three unseen test animals get no hat (right)", "+6 to +20 boxes of 24", ["animal_kit_miner/out/hero_miner_kit.png", "animal_kit_miner/out/heldout/hero_miner_kit_heldout.png"]),
]
H, W, PAD, LABEL = 340, 2000, 12, 34
try:
    font = ImageFont.truetype("arial.ttf", 22)
except OSError:
    font = ImageFont.load_default()
sheet = Image.new("RGB", (W, len(ROWS) * (H + LABEL + PAD) + PAD), (30, 32, 40))
d = ImageDraw.Draw(sheet)
y = PAD
for title, nums, files in ROWS:
    d.text((PAD, y + 4), f"{title}   {nums}", fill=(235, 235, 240), font=font)
    x = PAD
    for f in files:
        p = os.path.join(LAB, f)
        if not os.path.isfile(p):
            d.text((x, y + LABEL + 10), f"missing {f}", fill=(255, 120, 120), font=font)
            x += 400
            continue
        im = Image.open(p).convert("RGB")
        im.thumbnail((W - x - PAD, H))
        sheet.paste(im, (x, y + LABEL))
        x += im.width + PAD
    y += H + LABEL + PAD
sheet.save(OUT)
print("wrote", OUT, sheet.size)
