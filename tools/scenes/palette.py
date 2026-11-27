"""Writes a placeable prop (scenes/explore/props/kit_<model>.tscn) for every map kit model that stands on the ground, so the
scene editor's palette lists them. Run after adding or re-modelling a kit piece: python tools/scenes/palette.py
A model counts when its lowest point is its zero. Deck pieces (zero = a walking surface) and the pieces of tall structures
(zero = level 1, nothing at the bottom) would sink or float if placed by hand, so they are left out."""
import glob
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import showcase as S

M = S.M
# tiles covered from the anchor, for the models wider than one tile
WIDE = {"c_ram": [(0, 0), (1, 0), (2, 0)], "c_catapult": [(0, 0), (1, 0), (0, 1), (1, 1)]}
TALL = 0.75   # tiles: anything higher blocks its tile


def bounds(path):
    """(lowest, highest) point of a Blockbench glTF in tiles. Turned boxes are read unturned: near enough here."""
    with open(path, encoding="utf-8") as f:
        g = json.load(f)
    low, high = 1e9, -1e9
    for n in g["nodes"]:
        if "mesh" not in n:
            continue
        y = n.get("translation", [0, 0, 0])[1]
        for p in g["meshes"][n["mesh"]]["primitives"]:
            a = g["accessors"][p["attributes"]["POSITION"]]
            low, high = min(low, y + a["min"][1]), max(high, y + a["max"][1])
    return low, high


def main():
    made = 0
    for path in sorted(glob.glob(os.path.join(M.ROOT, "art", "kit", "props", "map", "*.gltf"))):
        name = os.path.basename(path)[:-5]
        low, high = bounds(path)
        out = os.path.join(S.PROPS, "kit_%s.tscn" % name)
        if not -0.3 <= low <= 0.15:
            if os.path.exists(out):
                os.remove(out)
            continue
        rows = [["res://art/kit/props/map/%s.gltf" % name, {}, "", 0.0, 0.0, 0.0, 0]]
        M.write_prop(out, "res://scripts/explore/synty_prop.gd", "Kit" + "".join(p.capitalize() for p in name.split("_")),
                     [("kind", M.SOLID if high > TALL else M.DECOR), ("footprint", M.vec_array(WIDE.get(name, [(0, 0)]))),
                      ("pieces", json.dumps(rows)), ("piece_scale", repr(M.KIT_SCALE))])
        made += 1
    print("palette: %d kit props" % made)
    assert made > 20 and os.path.exists(os.path.join(S.PROPS, "kit_c_ram.tscn")), "the ground models were not found"


if __name__ == "__main__":
    main()
