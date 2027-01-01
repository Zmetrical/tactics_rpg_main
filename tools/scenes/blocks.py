"""Blocks: the shared cube format of exploration scenes (docs/decisions/exploration/2026-11-30-block-building.md).

A scene built of blocks is the same .tscn as before, with root metadata `blocks = true` and the Tiles GridMap holding one cell per cube:
cell (x, layer, z) with item BLOCK_BASE + type. A cube on layer L spans levels L - 1 to L, so a column of cubes on layers 0..h is the old
tile of height h, and a standing unit's level is the layer of the cube under its feet. 32 layers. The scene editor (scene_doc.gd) and
the game's MapLoader read and write exactly this; this module is the Python end of it.

    b = Blocks()
    b.column(3, 4, top=5, type=Blocks.STONE)        # a tower base
    b.carve(3, 1, 4, 3, 2, 4)                        # an arch cut through it
    s.use_blocks(b)                                  # make_scenes.Scene: the writer then stores cubes, not heights
"""
import re

LAYERS = 32
BLOCK_BASE = 20
GRASS, DRY, STONE, BRICK, WOOD, ROAD, CAVE, CAVERN = range(8)
NAMES = ["grass", "dry", "stone", "brick", "wood", "road", "cave", "cavern"]
SURFACE_OF = {GRASS: "", DRY: "dry", STONE: "stone", BRICK: "stone", WOOD: "dry", ROAD: "road", CAVE: "stone", CAVERN: "stone"}   # TerrainTiles.BLOCK_TYPES "surface"
UPPER_X = 1000


class Blocks(dict):
    """(x, layer, z) -> type."""
    GRASS, DRY, STONE, BRICK, WOOD, ROAD, CAVE, CAVERN = GRASS, DRY, STONE, BRICK, WOOD, ROAD, CAVE, CAVERN

    def put(self, x, layer, z, type=GRASS):
        assert 0 <= layer < LAYERS and x >= 0 and z >= 0, (x, layer, z)
        self[(x, layer, z)] = type

    def cut(self, x, layer, z):
        self.pop((x, layer, z), None)

    def column(self, x, z, top, type=GRASS, bottom=0):
        """Cubes on layers bottom..top: the old 'tile of height top'."""
        for layer in range(bottom, top + 1):
            self.put(x, layer, z, type)

    def fill(self, x0, y0, z0, x1, y1, z1, type=GRASS):
        for x in range(x0, x1 + 1):
            for y in range(y0, y1 + 1):
                for z in range(z0, z1 + 1):
                    self.put(x, y, z, type)

    def carve(self, x0, y0, z0, x1, y1, z1):
        """Takes cubes away: an arch, a cave."""
        for x in range(x0, x1 + 1):
            for y in range(y0, y1 + 1):
                for z in range(z0, z1 + 1):
                    self.cut(x, y, z)

    def tops(self, x, z):
        """The top layer of each run of cubes in the column, lowest first: the surfaces a unit can stand on (floor 0, 1, ...)."""
        out = []
        for layer in range(LAYERS):
            if (x, layer, z) in self and (layer == LAYERS - 1 or (x, layer + 1, z) not in self):
                out.append(layer)
        return out

    def ground(self):
        """(x, z) -> level of the lowest surface of each column: what Scene.h holds."""
        cols = {(x, z) for (x, _, z) in self}
        return {c: self.tops(*c)[0] for c in cols}

    def cells(self):
        """The Tiles GridMap's PackedInt32Array, three ints a cube: x | layer << 16, z, item."""
        out = []
        for (x, layer, z), type in sorted(self.items(), key=lambda kv: (kv[0][1], kv[0][2], kv[0][0])):
            out += [x + (layer << 16), z, BLOCK_BASE + type]
        return out

    @staticmethod
    def from_heights(h, decks=None, wall=4, surfaces=None):
        """An old scene (a height per tile, WALL = `wall`, decks over it) as cubes, as the scene editor converts it on opening."""
        b = Blocks()
        surfaces = surfaces or {}
        for (x, z), v in h.items():
            top = 2 if v == wall else v
            type = BRICK if v == wall else {"dry": DRY, "stone": STONE}.get(surfaces.get((x, z)), GRASS)
            for layer in range(0, top + 1):   # under the top a tall column is stone: the cliff face reads as rock (the editor converts the same way)
                b.put(x, layer, z, STONE if 2 <= layer < top and top >= 4 and v != wall else type)
        for (x, z), v in (decks or {}).items():
            b.put(x, v, z, WOOD)
        return b

    @staticmethod
    def read(path):
        """The cubes of a block scene file, or None when the file is a scene of heights."""
        text = open(path, encoding="utf-8").read()
        if "metadata/blocks = true" not in text:
            return None
        m = re.search(r'"cells": PackedInt32Array\(([^)]*)\)', text)
        nums = [int(v) for v in m.group(1).split(",") if v.strip()] if m else []
        b = Blocks()
        for i in range(0, len(nums), 3):
            first, z, item = nums[i:i + 3]
            b[(first & 0xFFFF, first >> 16, z)] = item - BLOCK_BASE
        return b
