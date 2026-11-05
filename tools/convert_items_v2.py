"""Convert data/items/**/*.tres from the paper-doll item fields to the itemization model.

Item types 1-6 (armor, rings, amulets) become 1 (MAIN). Off-hand items (handedness 2) become MAIN.
handedness, grid_size, armor_type and req_* are stripped. price is set from the old per-type base price.
Safe to rerun: a file that already has a price and no old fields is left alone.
Run from the repo root: python tools/convert_items_v2.py
"""
import re
from pathlib import Path

OLD_SLOT_BASE_PRICE = [30, 18, 25, 18, 10, 22, 22, 10, 0]
STRIP = re.compile(r"^(handedness|grid_size|armor_type|req_str|req_dex|req_con|req_int|req_wis) = .*$")


def convert(path: Path) -> bool:
    raw = path.read_bytes().decode("utf-8")
    crlf = "\r\n" in raw
    lines = raw.replace("\r\n", "\n").split("\n")
    is_board = "board" in path.parts
    has_price = any(l.startswith("price = ") for l in lines)
    old = any(STRIP.match(l) for l in lines)
    if not old and (is_board or has_price):
        return False
    item_type = 0
    handedness = 0
    saw_type = False
    for l in lines:
        m = re.match(r"^item_type = (\d+)$", l)
        if m:
            item_type = int(m.group(1))
            saw_type = True
        m = re.match(r"^handedness = (\d+)$", l)
        if m:
            handedness = int(m.group(1))
    new_type = item_type
    if 1 <= item_type <= 6:
        new_type = 1
    if item_type == 0 and handedness == 2:
        new_type = 1
    out = []
    for l in lines:
        if STRIP.match(l):
            continue
        if re.match(r"^item_type = \d+$", l):
            l = "item_type = %d" % new_type
            out.append(l)
            if not is_board and not has_price:
                out.append("price = %d" % OLD_SLOT_BASE_PRICE[item_type])
            continue
        out.append(l)
        if not saw_type and not is_board and not has_price and l.startswith("display_name = "):
            out.append("price = %d" % OLD_SLOT_BASE_PRICE[item_type])
    text = "\n".join(out)
    if crlf:
        text = text.replace("\n", "\r\n")
    path.write_bytes(text.encode("utf-8"))
    return True


if __name__ == "__main__":
    n = sum(convert(p) for p in sorted(Path("data/items").rglob("*.tres")))
    print("converted %d files" % n)
