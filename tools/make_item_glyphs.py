"""Writes the gear glyphs (ui/icons/gear/*.svg) and the item -> glyph map (ui/shared/item_glyphs.gd).

Weapons show their family's line glyph (2 px strokes, a dot accent, frameless, like the move glyphs). Main items and
consumables show a sign built like the archetype signs: a boxed frame with gaps, stepped lines, spirals and a dot; a
consumable's frame has a notched neck. All ink, owner 2026-11-19 (docs/ui/skill_glyph_rules.md, "Gear glyphs").

An item gets the glyph its name names (Ring, Boots, Plate...), else its weapon family, else its category's. Edit KEYWORDS
or OVERRIDES, then run:
    python tools/make_item_glyphs.py
    godot --headless --path . --script res://tools/bake_icons.gd
"""
import glob, os, re

ROOT = os.path.join(os.path.dirname(__file__), "..")
BR = "M1 7V1H7M13 1H19V7M19 13V19H13M7 19H1V13"
FB = "M1 1H19V19H1Z"
OT = "M7 1H1V19H19V1H13"
OS = "M1 7V1H19V7M1 13V19H19V13"
CF = "M7 1H1V19H19V1H13M7 1V4M13 1V4"

# name -> (stroke path, fill path). Full list.
GLYPHS = {
    # weapons: line glyphs
    "sword": ("M16 4L8 12M5 9L11 15M7 13L4 16", "M2 16H4V18H2Z"),
    "spear": ("M4 16L12 8M11 3H17V9", "M13 5H15V7H13Z"),
    "axe": ("M5 17L12 10M10 3H15L18 6V11H14L10 7Z", ""),
    "mace": ("M4 16L10 10M10 4H16V10H10Z", "M12 6H14V8H12ZM12 1H14V2H12ZM18 6H19V8H18Z"),
    "bow": ("M7 2H9L13 6V14L9 18H7M7 2V18", "M3 9H5V11H3Z"),
    "crossbow": ("M10 7V18M3 8V5H17V8M10 2V5", "M9 13H11V15H9Z"),
    "dagger": ("M14 4L8 10M6 8L10 12M8 10L5 13", "M2 14H4V16H2Z"),
    "staff": ("M4 17L12 9M11 3H17V9H11Z", "M13 5H15V7H13Z"),
    # main items: signs
    "ring": ("M1 7V1H19V19H1V13M5 5H15V15H9", "M9 9H11V11H9Z"),
    "boots": ("M7 1H1V19H19V13M5 4V15H16M9 4V11H13", ""),
    "armor": (OS + "M5 4V16M10 4V12M15 4V16", "M9 14H11V16H9Z"),
    "shield": (FB + "M4 4H16V9H13V12H10V15M4 4V9H7V12H10", ""),
    "cloak": (OT + "M7 4V8H4V16M13 4V8H16V16M10 6V16", ""),
    "charm": (BR + "M4 4L10 10L16 4", "M8 12H12V16H8Z"),
    "crown": (FB + "M4 15V6H7V10H10V4H13V10H16V6M4 15H16", ""),
    "gauntlet": ("M19 6V1H1V19H19V14M4 16V8H7V4H10V8H13V5H16", ""),
    "lens": (BR + "M10 10V8H12V12H8V6H14V14H6", ""),
    "banner": ("M7 19H1V1H19V19H13M5 17V4H15V8H12V12H5", ""),
    "horn": (FB + "M4 16H12V12H15V4M12 4V9H8V12", ""),
    "censer": (FB + "M10 2V5M6 5H14V14H6ZM6 17H14", "M9 8H11V11H9Z"),
    "belt": (OS + "M2 10H7M13 10H18M7 7H13V13H7Z", ""),
    "kit": (FB + "M4 8H16V16H4ZM7 8V4H13V8M10 11V13", ""),
    "book": (OT + "M5 4H15V16H5ZM10 4V16", "M6 7H8V9H6ZM12 7H14V9H12Z"),
    "cursed": ("M8 1H1V19H8M12 1H19V19H12", "M5 4H15V12H12V16H8V12H5ZM7 6V9H9V6ZM11 6V9H13V6Z"),
    # consumables: signs with a notched neck
    "potion": (CF + "M5 8H15V16H5Z", "M7 11H13V14H7Z"),
    "bomb": (CF + "M7 7H13L15 9V14L13 16H7L5 14V9Z", "M9 10H11V12H9Z"),
    "vial": (CF + "M8 6V15H12V6", "M9 11H11V14H9Z"),
    "jar": (CF + "M5 7H15V16H5ZM5 10H15", ""),
}

WEAPON_TYPES = ["", "sword", "spear", "axe", "mace", "bow", "crossbow", "dagger", "staff"]   # Weapons.Type order
# Words in an item's name -> its glyph. First match wins, in this order.
KEYWORDS = [
    ("potion", r"potion|draught|tonic|elixir"), ("bomb", r"\bpot\b|bomb"), ("vial", r"flask|vial|skin\b|oil"),
    ("jar", r"salts|chalk|patch"),
    ("vial", r"phial"),
    ("ring", r"\bring\b|\bband\b|loop|signet"), ("boots", r"boots|greaves|treads|sandals|shoes|slippers"),
    ("armor", r"plate|coat|mail|shirt|hauberk|cuirass|vest|jerkin|harness|brigandine|armou?r|hide"),
    ("shield", r"shield|aegis|buckler|bulwark|bastion"), ("cloak", r"cloak|mantle|veil|cape|shroud|robe"),
    ("censer", r"censer|thurible|lantern|lamp|candle|brazier|heart|\bcup\b|chalice|goblet"),
    ("charm", r"charm|talisman|knot|\bcord\b|tally|token|amulet|locket|pebble|totem|idol|bead|rosary|teeth|fang|chain|feather|quill"),
    ("crown", r"crown|circlet|diadem|helm|hood|\bcap\b"), ("gauntlet", r"gauntlet|bracer|\bbrace\b|grip|glove|vambrace|fist"),
    ("lens", r"lens|prism|focus|\borb\b|\beye\b|crystal|\bgem\b|glass|stone"), ("banner", r"standard|banner|flag|pennant"),
    ("horn", r"horn|whistle|bell"),
    ("belt", r"belt|girdle|sash"), ("kit", r"\bkit\b|satchel|hooks|pack|\bbag\b|tools"),
    ("book", r"primer|tome|book|scroll|codex|manual"),
    ("sword", r"sword|blade|edge|sabre|saber"), ("spear", r"spear|pike|halberd|lance|javelin"), ("axe", r"\baxe\b|hatchet|cleaver|\bpick\b"),
    ("mace", r"mace|hammer|maul|cudgel|club"), ("bow", r"\bbow\b|longbow"), ("crossbow", r"crossbow|arbalest"),
    ("dagger", r"dagger|knife|stiletto"), ("staff", r"staff|\brod\b|wand|crook"),
]
# Item.Category order -> glyph, for a name that names nothing.
CATEGORY = ["kit", "potion", "charm", "kit", "kit", "ring", "banner", "lens", "armor", "sword", "crown", "cursed", "sword"]
OVERRIDES = {}   # item id -> glyph, when the name misleads

SVG = ('<svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 20 20" shape-rendering="crispEdges">'
       '<path fill="none" stroke="#ffffff" stroke-width="2" stroke-linecap="square" stroke-linejoin="miter" d="{s}"/>{f}</svg>\n')

def field(text, name):
    m = re.search(r'^%s = (.+)$' % name, text, re.M)
    return m.group(1).strip().strip('"') if m else ""

def glyph_for(item_id, text):
    if item_id in OVERRIDES:
        return OVERRIDES[item_id]
    name = field(text, "display_name").lower()
    category = int(field(text, "category") or 0)
    if category == 11:
        return "cursed"
    if int(field(text, "item_type") or 1) == 0:
        wt = int(field(text, "weapon_type") or 0)
        if 0 < wt < len(WEAPON_TYPES):
            return WEAPON_TYPES[wt]
    for glyph, pattern in KEYWORDS:
        if re.search(pattern, name):
            return glyph
    return CATEGORY[category] if category < len(CATEGORY) else "kit"

def main():
    gear = os.path.join(ROOT, "ui", "icons", "gear")
    os.makedirs(gear, exist_ok=True)
    for name, (s, f) in GLYPHS.items():
        fill = '<path fill="#ffffff" fill-rule="evenodd" d="%s"/>' % f if f else ""
        with open(os.path.join(gear, name + ".svg"), "w", encoding="utf-8", newline="\n") as out:
            out.write(SVG.format(s=s, f=fill))
    rows, names, counts = [], [], {}
    for path in sorted(glob.glob(os.path.join(ROOT, "data", "items", "*.tres"))):
        item_id = os.path.basename(path)[:-5]
        text = open(path, encoding="utf-8").read()
        g = glyph_for(item_id, text)
        counts[g] = counts.get(g, 0) + 1
        rows.append('\t&"%s": &"%s",   # %s' % (item_id, g, field(text, "display_name")))
        names.append('\t"%s": &"%s",' % (field(text, "display_name"), g))
    with open(os.path.join(ROOT, "ui", "shared", "item_glyphs.gd"), "w", encoding="utf-8", newline="\n") as out:
        out.write("extends RefCounted\n## Item id -> gear glyph (ui/icons/gear/<glyph>.png). Generated by tools/make_item_glyphs.py: edit that, not this.\n\n")
        out.write("const MAP := {\n" + "\n".join(rows) + "\n}\n")
        out.write("\n## Display name -> glyph, for an item copy that lost its file (saved before Item.instance kept base_path).\n")
        out.write("const BY_NAME := {\n" + "\n".join(names) + "\n}\n")
    print("make_item_glyphs: %d glyphs, %d items" % (len(GLYPHS), len(rows)))
    print(" ".join("%s=%d" % kv for kv in sorted(counts.items(), key=lambda kv: -kv[1])))

if __name__ == "__main__":
    main()
