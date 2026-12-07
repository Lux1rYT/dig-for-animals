"""The far-view tile for the review sheets (views_sheet, compare_sheet, overview_sheet).

views.py renders far100 and far165 at 720 x 720 with the phone's 70-degree vertical field of view (about a small
phone's 750 physical pixels). A prop there covers only some 30-70 pixels, so the tile shows the middle 120 x 120 of
the render enlarged 3x with nearest-neighbour: the same pixels a phone shows, no added detail, but drawn 3x bigger.
So that no one reads the enlarged tile as the size on screen (inspection 3, FAR-VIEW-SCALE-01), every far tile is
labelled "x3" and carries a 1:1 inset of the middle 80 x 80 pixels in its top-left corner: the size the prop has on
a 720-pixel-tall phone view.
"""
from PIL import Image, ImageDraw, ImageFont

CROP = 120     # the enlarged part: the middle 120 x 120 of the render
INSET = 80     # the 1:1 inset: the middle 80 x 80, unscaled
MARGIN = 4


def _font(n):
    for f in ('segoeuib.ttf', 'arialbd.ttf', 'arial.ttf'):
        try:
            return ImageFont.truetype(f, n)
        except OSError:
            pass
    return ImageFont.load_default()


def far_tile(im, tile):
    """im: the 720 x 720 far render (RGB); returns a tile x tile image: the 3x crop with the 1:1 inset and labels"""
    w0, h0 = im.size
    big = im.crop(((w0 - CROP) // 2, (h0 - CROP) // 2, (w0 + CROP) // 2, (h0 + CROP) // 2)).resize((tile, tile), Image.NEAREST)
    small = im.crop(((w0 - INSET) // 2, (h0 - INSET) // 2, (w0 + INSET) // 2, (h0 + INSET) // 2))
    d = ImageDraw.Draw(big)
    x0 = y0 = MARGIN
    d.rectangle((x0 - 2, y0 - 2, x0 + INSET + 1, y0 + INSET + 1), outline=(24, 28, 36), width=2)
    big.paste(small, (x0, y0))
    f = _font(max(14, tile // 14))
    for (x, y), text in (((x0 + INSET + 6, y0), '1:1'), ((MARGIN + 2, tile - tile // 12 - MARGIN), 'x3')):
        d.text((x + 1, y + 1), text, font=f, fill=(24, 28, 36))
        d.text((x, y), text, font=f, fill=(255, 255, 255))
    return big
