"""One look sheet for the Pit Lantern: the back line-up's two cells in colour and in grey, the colour render and the
black silhouette at 64 px (shown 4x). Usage: py sheet_lantern.py <ABSOLUTE out dir>"""
import os
import sys

from PIL import Image, ImageOps

out = sys.argv[1]
back = Image.open(os.path.join(out, "lineup_back_1.png")).convert("RGB")
cell = back.crop((0, 0, 600, 720))  # the first set's Gilded Miner (scale only) and the lantern
hero = Image.open(os.path.join(out, "renders", "Lamp01_PitLantern.png")).convert("RGB")
sil = Image.open(os.path.join(out, "review", "Review_Lamp01_silhouette.png")).convert("RGB")
small = sil.resize((64, 64), Image.LANCZOS)
sheet = Image.new("RGB", (600 * 2 + hero.width + 256 + 40, 720), "#2A2E3A")
sheet.paste(cell, (0, 0))
sheet.paste(ImageOps.grayscale(cell).convert("RGB"), (600, 0))
sheet.paste(hero, (1200, 0))
sheet.paste(small.resize((256, 256), Image.NEAREST), (1200 + hero.width + 20, 20))
sheet.paste(small, (1200 + hero.width + 20, 300))
lantern = back.crop((290, 60, 490, 320)).resize((400, 520), Image.LANCZOS)  # the head from behind, 2x
sheet.paste(lantern, (1200, hero.height + 10) if hero.height + 530 <= 720 else (1200 + hero.width + 20, 380))
sheet.save(os.path.join(out, "PitLantern_sheet.png"))
print("saved", sheet.size)
