"""Draws one 16x16 pixel-art icon per item category into art/items/, in the ui/theme/gbc_palette.gd colors.
tools/make_items.py gives every catalog item its category's icon. Safe to rerun. Needs Pillow.
Run from anywhere:  python tools/make_item_icons.py   (then import once: godot --headless --path . --import)
"""
import os

from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "art", "items")

INK = (0x2F, 0x26, 0x20, 255)
PANEL = (0xF8, 0xF2, 0xDF, 255)
LIGHT = (0x85, 0x75, 0x5F, 255)
RED = (0xC0, 0x49, 0x2F, 255)
GREEN = (0x5D, 0x9E, 0x4A, 255)
YELLOW = (0xE0, 0xB0, 0x40, 255)
BLUE = (0x3F, 0x6F, 0x96, 255)
PURPLE = (0x7A, 0x5C, 0x96, 255)
GREY = (0x8F, 0x88, 0x78, 255)


def consumable(d):   # a stoppered flask
    d.rectangle([6, 2, 9, 4], fill=LIGHT, outline=INK)
    d.ellipse([3, 5, 12, 14], fill=RED, outline=INK)
    d.point([(6, 8), (6, 9)], fill=PANEL)


def attribute(d):   # a four-point star
    d.polygon([(8, 1), (10, 6), (15, 8), (10, 10), (8, 15), (6, 10), (1, 8), (6, 6)], fill=YELLOW, outline=INK)


def equipment(d):   # a whetstone on a strap
    d.line([(3, 3), (12, 3)], fill=LIGHT)
    d.rectangle([3, 5, 12, 12], fill=GREY, outline=INK)
    d.line([(5, 8), (10, 8)], fill=PANEL)


def misc(d):   # a plain ring
    d.ellipse([3, 3, 12, 12], outline=INK)
    d.ellipse([4, 4, 11, 11], outline=YELLOW)
    d.ellipse([5, 5, 10, 10], outline=INK)


def accessory(d):   # a bracer
    d.rectangle([2, 5, 13, 10], fill=BLUE, outline=INK)
    d.line([(5, 5), (5, 10)], fill=INK)
    d.line([(10, 5), (10, 10)], fill=INK)


def support(d):   # a banner on a pole
    d.line([(4, 1), (4, 15)], fill=INK)
    d.polygon([(5, 2), (13, 2), (11, 5), (13, 8), (5, 8)], fill=GREEN, outline=INK)


def magical(d):   # a wand with a spark
    d.line([(3, 13), (10, 6)], fill=INK, width=2)
    d.polygon([(12, 1), (13, 3), (15, 4), (13, 5), (12, 7), (11, 5), (9, 4), (11, 3)], fill=PURPLE, outline=INK)


def armor(d):   # a breastplate
    d.polygon([(3, 3), (6, 2), (8, 4), (10, 2), (13, 3), (12, 13), (4, 13)], fill=GREY, outline=INK)
    d.line([(8, 5), (8, 12)], fill=INK)


def weapons(d):   # a war pick head
    d.polygon([(2, 4), (13, 2), (8, 6)], fill=GREY, outline=INK)
    d.line([(8, 5), (8, 15)], fill=LIGHT, width=2)


def artifact(d):   # a crown
    d.polygon([(2, 12), (2, 4), (5, 8), (8, 3), (11, 8), (14, 4), (14, 12)], fill=YELLOW, outline=INK)
    d.point([(8, 9)], fill=RED)


def cursed(d):   # a cracked skull
    d.ellipse([3, 2, 12, 11], fill=PANEL, outline=INK)
    d.rectangle([5, 10, 10, 13], fill=PANEL, outline=INK)
    d.rectangle([5, 6, 6, 7], fill=RED)
    d.rectangle([9, 6, 10, 7], fill=RED)
    d.line([(8, 2), (7, 5)], fill=INK)


def weapon_line(d):   # a sword
    d.line([(3, 12), (12, 3)], fill=GREY, width=2)
    d.line([(2, 9), (6, 13)], fill=INK, width=1)
    d.line([(2, 13), (4, 11)], fill=LIGHT, width=2)


ICONS = {"consumable": consumable, "attribute": attribute, "equipment": equipment, "misc": misc, "accessory": accessory,
         "support": support, "magical": magical, "armor": armor, "weapons": weapons, "artifact": artifact,
         "cursed": cursed, "weapon_line": weapon_line}


def main():
    os.makedirs(OUT, exist_ok=True)
    for name, draw in ICONS.items():
        img = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
        draw(ImageDraw.Draw(img))
        img.save(os.path.join(OUT, name + ".png"))
    print("wrote %d icons to art/items/" % len(ICONS))


if __name__ == "__main__":
    main()
