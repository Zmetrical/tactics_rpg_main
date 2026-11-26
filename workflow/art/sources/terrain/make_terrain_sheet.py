"""Draws the terrain kit's tile sheet: 16 texels per tile (workflow/art/style_direction.md), house palette only.

    python make_terrain_sheet.py OUT.png [OUT_PREVIEW.png]

Layout, in 16 px tiles (col, row):
    row 0  grass tops, 4 variants            row 1  road tops (packed dirt), 4 variants
    row 2  earth cliff face, top part (grass lip), 4 variants
    row 3  earth cliff face, lower part, 4 variants (the block shader ping-pongs its lower half down a tall cliff)
    row 4  stone wall face, 3 variants, then the wall's cobble cap
Every top tiles with itself and its neighbours: shapes wrap round the tile's edges. Light from above only.
Marks are small clean clusters (style_direction.md: chunky, rounded, a pale top edge, no speckle).
OUT_PREVIEW: each top tiled 3x3 from mixed variants, a 3-wide cliff two tiles tall, a wall, all at 8x, for checking seams.
"""
import json
import os
import random
import sys

from PIL import Image

T = 16
HERE = os.path.dirname(os.path.abspath(__file__))
PAL = json.load(open(os.path.join(HERE, "..", "..", "house_palette.json")))["ramps"]


def hexc(h):
    return tuple(int(h[i:i + 2], 16) for i in (1, 3, 5)) + (255,)


R = {k: [hexc(c) for c in v] for k, v in PAL.items()}
GREEN, WOOD, LEATHER, STONE = R["foliage"], R["wood"], R["leather"], R["stone"]


class Tile:
    def __init__(self, fill, h=T):
        self.h = h
        self.img = Image.new("RGBA", (T, h), fill)

    def put(self, x, y, c):
        self.img.putpixel((x % T, y % self.h), c)


def spots(rng, n, min_gap, h=T):
    """n points spread over the tile, at least min_gap apart (wrapping), so marks never clump into noise."""
    pts = []
    for _ in range(3000):
        if len(pts) >= n:
            break
        p = (rng.randrange(T), rng.randrange(h))
        if all(min(abs(p[0] - q[0]), T - abs(p[0] - q[0])) ** 2 + min(abs(p[1] - q[1]), h - abs(p[1] - q[1])) ** 2
               >= min_gap * min_gap for q in pts):
            pts.append(p)
    return pts


# --- Tops ------------------------------------------------------------------------------------------------------------

def grass_top(seed):
    """Mid green with a soft darker patch and a few tufts: a lit tip, two blades, a dark foot."""
    rng = random.Random(seed)
    t = Tile(GREEN[2])
    for (x, y) in spots(rng, 2, 8):
        for dy in range(-1, 2):
            for dx in range(-2, 3):
                if abs(dx) + abs(dy) <= 2:
                    t.put(x + dx, y + dy, GREEN[3])
    for (x, y) in spots(rng, 4, 5):
        t.put(x, y, GREEN[1])
        t.put(x, y - 1, GREEN[0])      # lit tip
        t.put(x - 1, y, GREEN[1])
        t.put(x + 1, y - 1, GREEN[1])
        t.put(x, y + 1, GREEN[3])      # its foot in shadow
        t.put(x - 1, y + 1, GREEN[3])
    return t


def road_top(seed):
    """Packed tan dirt: a worn patch, two or three pebbles lit on top with a shadow under."""
    rng = random.Random(seed)
    t = Tile(WOOD[0])
    for (x, y) in spots(rng, 2, 8):   # a worn patch: a flat oval, 4 wide over 2 wide
        for dx in range(-2, 2):
            t.put(x + dx, y, WOOD[1])
        for dx in range(-1, 1):
            t.put(x + dx, y + 1, WOOD[1])
    for (x, y) in spots(rng, 3, 6):
        t.put(x, y, STONE[0])
        t.put(x + 1, y, STONE[1])
        t.put(x, y + 1, WOOD[2])       # its shadow on the dirt
        t.put(x + 1, y + 1, WOOD[2])
    return t


def cobble_top(seed):
    """The wall's cap: two rows of flat cobbles, dark seams, each lit along its top edge."""
    rng = random.Random(seed)
    t = Tile(STONE[3])
    for row in range(2):
        y = row * 8
        x = row * 4
        start = x
        while x - start < T:
            w = rng.choice((5, 6, 7))
            fill = STONE[rng.choice((1, 1, 2))]
            for dy in range(1, 8):
                for dx in range(1, w):
                    t.put(x + dx, y + dy, STONE[0] if dy == 1 else STONE[2] if dy == 7 else fill)
            x += w
    return t


# --- Faces -----------------------------------------------------------------------------------------------------------

def earth_face(seed, part):
    """A cliff of earth. part 0: the top, with the grass lip over it. part 1: deeper earth below."""
    rng = random.Random(seed * 7 + part)
    t = Tile(LEATHER[2])
    for band in (0, 1):   # a soft stratum a step darker, gently wavy
        y0 = band * 8 + 4 + rng.randrange(2)
        if part == 0 and band == 0:
            continue
        for x in range(T):
            t.put(x, y0 + ((x // 5 + band) % 2), LEATHER[3])
    for (x, y) in spots(rng, 2, 7):   # a stone in the earth: lit top, dark bottom, a dark seat under it
        if part == 0 and y < 6:
            y += 6
        w = rng.choice((3, 4))
        for dx in range(w):
            t.put(x + dx, y, STONE[1])
            t.put(x + dx, y + 1, STONE[3])
        t.put(x + 1, y + 2, LEATHER[4])
    if part == 0:
        # The grass lip: a lit top row, a green row, a ragged hanging edge, a shadow under it.
        for x in range(T):
            d = 3 + (1 if rng.random() < 0.35 else 0)
            t.put(x, 0, GREEN[0])
            t.put(x, 1, GREEN[1])
            for y in range(2, d):
                t.put(x, y, GREEN[2])
            t.put(x, d, GREEN[3])
            t.put(x, d + 1, LEATHER[4])
    return t


def stone_face(seed):
    """A wall: two courses of stones 8 texels high, offset row to row, lit on top and dark at the bottom."""
    rng = random.Random(seed)
    t = Tile(STONE[4])   # mortar
    for row in range(2):
        y = row * 8
        x = row * 5 + rng.randrange(2)
        start = x
        while x - start < T:
            w = rng.choice((7, 8, 9))
            fill = STONE[rng.choice((1, 2, 2))]
            for dy in range(1, 8):
                for dx in range(1, w):
                    c = fill
                    if dy == 1:
                        c = STONE[0] if fill == STONE[1] else STONE[1]
                    elif dy == 7:
                        c = STONE[3]
                    t.put(x + dx, y + dy, c)
            x += w
    return t


def main():
    out = sys.argv[1]
    sheet = Image.new("RGBA", (T * 4, T * 5), (0, 0, 0, 0))
    for i in range(4):
        sheet.paste(grass_top(10 + i).img, (i * T, 0))
        sheet.paste(road_top(20 + i).img, (i * T, T))
        sheet.paste(earth_face(30 + i, 0).img, (i * T, 2 * T))
        sheet.paste(earth_face(30 + i, 1).img, (i * T, 3 * T))
    for i in range(3):
        sheet.paste(stone_face(40 + i).img, (i * T, 4 * T))
    sheet.paste(cobble_top(50).img, (3 * T, 4 * T))
    sheet.save(out)
    pal = {c for ramp in R.values() for c in ramp}   # self-check: every opaque pixel is a palette colour
    bad = sum(1 for p in sheet.get_flattened_data() if p[3] and p not in pal)
    assert bad == 0, f"{bad} pixels off the house palette"
    if len(sys.argv) > 2:
        gap = 6
        prev = Image.new("RGBA", (T * 12 + gap * 3, T * 3), (40, 40, 40, 255))
        for k, row in enumerate((0, 1)):
            rng = random.Random(k)
            for gy in range(3):
                for gx in range(3):
                    v = rng.randrange(4)
                    prev.paste(sheet.crop((v * T, row * T, v * T + T, row * T + T)), (k * (T * 3 + gap) + gx * T, gy * T))
        for gx in range(3):
            prev.paste(sheet.crop((gx * T, 2 * T, gx * T + T, 4 * T)), (2 * (T * 3 + gap) + gx * T, 0))
            prev.paste(sheet.crop((gx * T, 4 * T, gx * T + T, 5 * T)), (3 * (T * 3 + gap) + gx * T, 0))
            prev.paste(sheet.crop((gx * T, 4 * T, gx * T + T, 5 * T)), (3 * (T * 3 + gap) + gx * T, T))
        prev.paste(sheet.crop((3 * T, 4 * T, 4 * T, 5 * T)), (3 * (T * 3 + gap), 2 * T))
        prev.resize((prev.width * 8, prev.height * 8), Image.NEAREST).save(sys.argv[2])
    print("sheet", sheet.size, "all palette colours")


if __name__ == "__main__":
    main()
