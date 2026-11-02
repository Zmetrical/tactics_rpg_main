"""Writes art/units/Adv_Adv_demo_humans.png: six sheet characters (blocks of 3 frames x 4 facings of 32x32) recolored
into the human enemies, side by side, block k at cell (k * 3, 0). Placeholder art until a production plan exists.
Run from the project root:  python3 tools/make_human_recolors.py   (needs Pillow)"""
import colorsys
from PIL import Image

SRC = "art/units/Adv_Adv_demo.png"
DST = "art/units/Adv_Adv_demo_humans.png"
FRAME = 32
# name, source block (column, row), target hue (None = grey), value scale
HUMANS = [
    ("bandit", (3, 0), 0.08, 0.8),
    ("deserter", (0, 4), None, 0.9),
    ("crossbowman", (3, 0), 0.33, 0.85),
    ("knight", (0, 4), 0.58, 1.0),
    ("hedge_mage", (0, 0), 0.77, 0.9),
    ("war_priest", (9, 0), 0.97, 0.9),
]

sheet = Image.open(SRC).convert("RGBA")
out = Image.new("RGBA", (len(HUMANS) * 3 * FRAME, 4 * FRAME), (0, 0, 0, 0))
for k, (_name, (col, row), hue, value) in enumerate(HUMANS):
    block = sheet.crop((col * FRAME, row * FRAME, (col + 3) * FRAME, (row + 4) * FRAME))
    px = block.load()
    for y in range(block.height):
        for x in range(block.width):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            h, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
            if s < 0.15:          # outlines / near-black / near-white stay as they are
                continue
            if hue is None:
                r2, g2, b2 = colorsys.hsv_to_rgb(0.0, 0.0, v * value)
            else:
                r2, g2, b2 = colorsys.hsv_to_rgb(hue, min(s * 1.1, 1.0), v * value)
            px[x, y] = (round(r2 * 255), round(g2 * 255), round(b2 * 255), a)
    out.paste(block, (k * 3 * FRAME, 0))
out.save(DST)
print("wrote", DST, out.size)
