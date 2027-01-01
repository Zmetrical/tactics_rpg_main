#!/usr/bin/env python3
"""E1 (docs/exploration/exploration_mode.md 6): writes the exploration location scenes and their prop scenes.
Run from the project root: python tools/make_scenes.py            (ONLY=path|room|castle|props to narrow it; ONLY=stamps writes
data/explore/stamps/stories.json for the scene editor and nothing else)

Output:
  scenes/explore/props/syn_<kind>.tscn        scenery: the owner's models (scripts/explore/synty_prop.gd, tools/synty_resolved.json)
  scenes/explore/props/<kind>.tscn            interactables (scripts/explore/interactable.gd)
  scenes/explore/path/<region>/<shape>_<modifier>_<n>.tscn
  scenes/explore/room/<region>/<node_type>_<n>.tscn
  scenes/explore/castle/<ward_kind>_<n>.tscn  (+ castle gate squares under path/castle/)

Scene format (6.1): a battle map (Tiles GridMap: item 0-3 = height, 4 = wall, absent = hole; PlayerStarts; EnemyStarts) plus
Exits / Entries (Node3D per side + slot, Marker3D children), Deploy, Interact (Slot markers or interactable instances), RivalSpots.
Scenery props are direct children of the root (MapLoader only collects those). Compass: N = -Z (row 0), E = +X, S = +Z, W = -X.
Path squares are authored in one canonical orientation (straight N-S, turn N-E, t N-E-S, end N, cross); the loader rotates them.
Room exit slots: 3 per side at 1/4, 1/2, 3/4 of the side, numbered clockwise (N: west to east, E: north to south, S: east to west,
W: south to north). Unused slots are closed by the view at runtime.
Deterministic (integer hash, no random module). Never overwrites a scene whose root has `metadata/hand_edited = true`.
Dressing follows docs/exploration/set_dressing_rules.md: zones by distance from the road, buildings on levelled plots, story clusters, variety.
Needs tools/synty_resolved.json (tools/import_synty.py) and tools/synty_bounds.json (scripts/tools/synty_measure.gd).
Every scene is checked before it is written (exits connected for jump 1, entries, markers reachable, deploy room); a failing layout is
reported and skipped. Region dressing lives in REGIONS below; runtime keys in data/run/explore_regions.gd (keep in step).
"""
import os
import re
import time
import sys
from collections import deque

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
OUT = os.path.join(ROOT, "scenes", "explore")
STEP = 0.5                    # stage_3d.gd STEP: world y per height level
WALL = "W"
DIRS = {"N": (0, -1), "E": (1, 0), "S": (0, 1), "W": (-1, 0)}
SIDES = ["N", "E", "S", "W"]

SOLID, SEMI, DECOR = 0, 1, 2
# Prop scene stem -> GridProp kind: syn_* = the owner's models (tools/synty_manifest.txt, resolved by tools/import_synty.py into
# tools/synty_resolved.json). The old MapModels placeholder props (model_*) are not used any more (owner).
BLOCK_KIND = {"box": 0, "solid": 0, "semi": 1, "decor": 2}
SYNTY_RESOLVED = os.path.join(ROOT, "tools", "synty_resolved.json")
MODEL_KINDS = {}
CLEAR = {}   # prop scene stem -> tiles kept free to the road (default: 1 for blocking scenery, 0 for decor)


def synty_models():
    """{kind: {model, atlas, block, height, clear}} from tools/synty_resolved.json (run tools/import_synty.py first)."""
    if not os.path.exists(SYNTY_RESOLVED):
        sys.exit("tools/synty_resolved.json missing: run tools/import_synty.py first")
    import json
    with open(SYNTY_RESOLVED, encoding="utf-8") as f:
        return json.load(f)["models"]


def synty_families():
    import json
    with open(SYNTY_RESOLVED, encoding="utf-8") as f:
        return json.load(f)["families"]


FAMILIES = synty_families()
SYNTY_BOUNDS = os.path.join(ROOT, "tools", "synty_bounds.json")
FOOTPRINT = {}   # prop scene stem -> [(x, z)] cells around its centre tile, at yaw 0


def _bounds():
    """Measured sizes in tiles (scripts/tools/synty_measure.gd). Needed for `box` models."""
    if not os.path.exists(SYNTY_BOUNDS):
        return {}
    import json
    with open(SYNTY_BOUNDS, encoding="utf-8") as f:
        return json.load(f)


def _radius(size):
    """Half width in whole tiles of a model `size` tiles across (a tile counts once the model covers most of it)."""
    return int((max(size - 0.5, 0.0) / 2.0) + 0.5)


# Widest a model of this block type may stand, in tiles. A flat model scaled to a set height would otherwise grow huge (a flower patch 20 m
# wide and 1 m tall): its height is reduced to fit (rules 3).
MAX_WIDTH = {"decor": 1.8, "semi": 3.8, "solid": 5.0, "box": 12.0}
HEIGHT = {}  # prop scene stem -> final height in tiles
_measured = _bounds()
for _k, _m in synty_models().items():
    if _k.startswith("kn_"):
        continue   # pieces of KITS, not props of their own
    MODEL_KINDS["syn_" + _k] = BLOCK_KIND[_m["block"]]
    CLEAR["syn_" + _k] = int(_m["clear"])
    FOOTPRINT["syn_" + _k] = [(0, 0)]
    _fit = 1.0
    if _k in _measured and "scale" not in _m:
        _fit = min(1.0, MAX_WIDTH[_m["block"]] / max(_measured[_k]["w"], _measured[_k]["d"], 0.01))
    HEIGHT["syn_" + _k] = _measured.get(_k, {"h": 1.0})["h"] if "scale" in _m else round(float(_m["height"]) * _fit, 3)
    if _m["block"] == "box" and _k in _measured:
        _rx, _rz = _radius(_measured[_k]["w"] * _fit), _radius(_measured[_k]["d"] * _fit)
        FOOTPRINT["syn_" + _k] = [(x, z) for z in range(-_rz, _rz + 1) for x in range(-_rx, _rx + 1)]


# Half the width of each tree, bush and rock, in tiles: try_place keeps them from intersecting. A deliberately solid frame may touch.
CROWN_FAMILIES = ("tree_round", "tree_thin", "tree_big", "pine", "tree_dead", "bush", "bush_cluster", "bush_flower", "bush_small", "rock", "rock_round", "rock_cliff")
CROWN_GAP = 0.9
CROWN_GAP_FRAME = 0.5
CROWN = {}
for _k, _m in synty_models().items():
    if _m.get("family") in CROWN_FAMILIES and _k in _measured:
        CROWN["syn_" + _k] = max(_measured[_k]["w"], _measured[_k]["d"]) * min(1.0, MAX_WIDTH[_m["block"]] / max(_measured[_k]["w"], _measured[_k]["d"], 0.01)) / 2.0


# Castle assemblies (rules 9): PolygonKnights pieces snapped together in metres, 5 m = 3 tiles. Stem -> (family, kind, footprint, pieces); a
# piece is (model kind, x, y, z, yaw degrees). Knights towers are 3 m slices, stacked and capped here; a lone slice is not a tower.
KIT_SCALE = 0.6
KIT_WIDE = [(-1, 0), (0, 0), (1, 0)]
KIT_PLUS = [(0, 0), (-1, 0), (1, 0), (0, -1), (0, 1)]


def _rect(rx, rz):
    return [(x, z) for z in range(-rz, rz + 1) for x in range(-rx, rx + 1)]


def _round_tower(x=0.0, z=0.0, slices=2, y=0.0, cap="kn_tower_round_top"):
    return [("kn_tower_round_%02d" % (1 + i % 2), x, y + 3.0 * i, z, 90.0 * i) for i in range(slices)] + [(cap, x, y + 3.0 * slices, z, 0.0)]


def _square_tower(x=0.0, z=0.0, slices=2, y=0.0):
    return [("kn_tower_01", x, y + 3.0 * i, z, 0.0) for i in range(slices)] + [("kn_tower_top", x, y + 3.0 * slices, z, 0.0)]


def _flag(x, y, z):
    return [("kn_flagpole", x, y, z, 0.0), ("kn_flag", x, y + 2.5, z, 0.0)]


def _wall(x=0.0, z=0.0, yaw=0.0, y=0.0):
    return [("kn_wall", x, y, z, yaw), ("kn_tower_wall_top", x, y + 4.95, z, yaw)]


def _slits(x=0.0):
    return [("kn_arrow_slit", x - 1.4, 3.0, 1.11, 0.0), ("kn_arrow_slit", x + 1.4, 3.0, 1.11, 0.0), ("kn_arrow_slit", x - 1.4, 3.0, -1.11, 180.0), ("kn_arrow_slit", x + 1.4, 3.0, -1.11, 180.0)]


def _gate(x=0.0):
    return [("kn_wall_gate", x, 0.0, 0.0, 0.0), ("kn_tower_wall_top", x, 5.09, 0.0, 0.0)]


def _keep_block(x=0.0, z=0.0, floors=2):
    """A solid square of four thick walls, floors high: 5.4 m a side."""
    out = []
    for f in range(floors):
        y = 5.09 * f
        out += [("kn_wall", x, y, z - 1.4, 0.0), ("kn_wall", x, y, z + 1.4, 0.0), ("kn_wall", x - 1.4, y, z, 90.0), ("kn_wall", x + 1.4, y, z, 90.0)]
    y = 5.09 * floors
    out += [("kn_tower_wall_top", x, y, z - 1.4, 0.0), ("kn_tower_wall_top", x, y, z + 1.4, 180.0), ("kn_tower_wall_top", x - 1.4, y, z, 90.0), ("kn_tower_wall_top", x + 1.4, y, z, 270.0)]
    return out


def _corners(d, slices, cap="kn_tower_round_top"):
    out = []
    for sx in (-1, 1):
        for sz in (-1, 1):
            out += _round_tower(sx * d, sz * d, slices, 0.0, cap)
    return out


def _church(rooms, tower=None, wing=False):
    """Rooms along z from the door end; the tower at the front; a wing on the side."""
    out = []
    z = -(rooms - 1) * 4.38
    for i in range(rooms):
        out.append(("kn_church_room_%02d" % (1 + i % 3), 0.0, 0.0, z + 8.76 * i, 0.0))
    if tower:
        out.append((tower, 0.0, 0.0, z + 8.76 * (rooms - 1) + 6.1, 0.0))
    if wing:
        out.append(("kn_church_extension", 4.6, 0.0, z, 90.0))
    return out


def _arcade(bays):
    """Pillars carrying a wall walk, open underneath."""
    out = []
    for i in range(bays + 1):
        x = (i - bays / 2.0) * 5.0
        out += [("kn_pillar", x, 0.0, -2.5, 0.0), ("kn_pillar", x, 0.0, 2.5, 0.0)]
    for i in range(bays):
        x = (i + 0.5 - bays / 2.0) * 5.0
        out += [("kn_tower_wall_top", x, 5.09, -2.5, 0.0), ("kn_tower_wall_top", x, 5.09, 2.5, 180.0)]
    return out


KITS = {
    "castle_wall_01": ("castle_wall", 0, KIT_WIDE, _wall()),
    "castle_wall_02": ("castle_wall", 0, KIT_WIDE, _wall() + _slits()),
    "castle_arch": ("castle_arch", 2, [(0, 0)], _gate()),
    "wall_tower_01": ("wall_tower", 0, KIT_PLUS, _round_tower()),
    "wall_tower_02": ("wall_tower", 0, KIT_PLUS, _square_tower()),
    "castle_tower": ("castle_tower", 0, KIT_PLUS, _round_tower(0.0, 0.0, 3, 0.0, "kn_roof_spire")),
    "castle_gate": ("castle_gate", 0, _rect(4, 1), _gate() + _round_tower(-5.2, 0.0, 2) + _round_tower(5.2, 0.0, 2) + _flag(-5.2, 7.5, 0.0) + _flag(5.2, 7.5, 0.0)),
    "barbican": ("barbican", 0, _rect(4, 3), _gate() + _round_tower(-5.2, 0.0, 3) + _round_tower(5.2, 0.0, 3) + _wall(-5.2, 4.2, 90.0) + _wall(5.2, 4.2, 90.0) + _square_tower(-5.2, 8.0, 2) + _square_tower(5.2, 8.0, 2)),
    "great_hall": ("great_hall", 0, _rect(2, 5), _church(2) + [("kn_door", 0.0, 0.0, -8.9, 180.0)] + _flag(0.0, 6.4, 0.0)),
    "great_hall_wing": ("great_hall_wing", 0, _rect(4, 5), _church(2, None, True) + [("kn_door", 0.0, 0.0, -8.9, 180.0)]),
    "bastion": ("bastion", 0, _rect(4, 2), _round_tower(0.0, 0.0, 3) + _wall(-4.6, 0.0) + _wall(4.6, 0.0) + _square_tower(-8.0, 0.0, 2) + _square_tower(8.0, 0.0, 2) + _flag(0.0, 10.4, 0.0)),
    "bastion_round": ("bastion_round", 0, _rect(3, 3), _keep_block(0.0, 0.0, 1) + _corners(3.0, 2)),
    "chapel": ("chapel", 0, _rect(2, 6), _church(2, "kn_church_tower_01")),
    "chapel_wing": ("chapel_wing", 0, _rect(4, 6), _church(2, "kn_church_tower_02", True)),
    "arcade": ("arcade", 0, _rect(4, 2), _arcade(3)),
    "arcade_short": ("arcade_short", 0, _rect(3, 2), _arcade(2)),
    "watch_tower": ("watch_tower", 0, _rect(2, 2), _round_tower(0.0, 0.0, 4, 0.0, "kn_wood_battlement_01")),
    "watch_tower_square": ("watch_tower_square", 0, KIT_PLUS, _square_tower(0.0, 0.0, 4) + _flag(0.0, 13.6, 0.0)),
    "keep": ("keep", 0, _rect(3, 3), _keep_block() + _corners(3.0, 4) + _round_tower(0.0, 0.0, 2, 10.18, "kn_roof_spire")),
    "road_bridge": ("road_bridge", 2, [(0, 0)], [("bridge_wood", 0.0, -0.3, 0.0, 0.0)]),
    "broken_wall_01": ("broken_wall", 0, KIT_WIDE, [("kn_wall", 0.0, -1.6, 0.0, 0.0), ("kn_tower_wall_top", 0.0, 3.49, 0.0, 0.0)]),
    "broken_wall_02": ("broken_wall", 0, KIT_WIDE, [("kn_wall", 0.0, -2.8, 0.0, 0.0), ("kn_wall", -1.4, -1.4, 0.0, 0.0)]),
    "broken_wall_03": ("broken_wall", 0, KIT_WIDE, [("kn_wall", 0.0, -0.4, 0.0, 0.0), ("kn_tower_wall_top", -1.3, 4.69, 0.0, 0.0)]),
    "wall_stump": ("wall_stump", 0, KIT_PLUS, [("kn_tower_round_01", 0.0, 0.0, 0.0, 0.0)]),
    "ruin_keep": ("ruin_keep", 0, _rect(5, 3), _keep_block(5.6, 0.0, 1)[:4] + _round_tower(8.6, 3.0, 2)[:2] + _round_tower(8.6, -3.0, 3)[:3] + [("kn_wall", 0.0, 0.0, -1.4, 0.0), ("kn_wall", 0.0, 0.0, 1.4, 0.0), ("kn_wall", -1.4, 0.0, 0.0, 90.0), ("kn_wall", 1.4, 0.0, 0.0, 90.0), ("kn_wall", 0.0, 5.09, -1.4, 0.0), ("kn_wall", 1.4, 5.09, 0.0, 90.0), ("kn_tower_wall_top", 0.0, 10.18, -1.4, 0.0)]
                  + _round_tower(-3.0, -3.0, 4) + _round_tower(3.0, -3.0, 3)[:2] + _round_tower(-3.0, 3.0, 2)[:1] + _round_tower(3.0, 3.0, 2)),
    "keep_long": ("keep_long", 0, _rect(5, 3), _keep_block(-2.7) + _keep_block(2.7) + _corners(3.0, 1)[:0] + _round_tower(-5.7, -3.0, 4) + _round_tower(5.7, -3.0, 4) + _round_tower(-5.7, 3.0, 4) + _round_tower(5.7, 3.0, 4) + _round_tower(0.0, 0.0, 2, 10.18, "kn_roof_spire")),
}
for _k, (_fam, _kind, _cells, _pieces) in KITS.items():
    FAMILIES.setdefault(_fam, []).append(_k)
    MODEL_KINDS["syn_" + _k] = _kind
    CLEAR["syn_" + _k] = 0
    FOOTPRINT["syn_" + _k] = _cells
    HEIGHT["syn_" + _k] = 0.0


def turned(offs, yaw):
    """Footprint offsets at yaw steps, as GridProp.world_cells turns them (basis x = (c, -s), z = (s, c))."""
    c = [1, 0, -1, 0][yaw % 4]
    s = [0, 1, 0, -1][yaw % 4]
    return [(ox * c + oz * s, -ox * s + oz * c) for ox, oz in offs]

# kind -> (GridProp kind, one_shot, footprint offsets)
WIDE = [(-1, 0), (0, 0), (1, 0)]
INTERACTABLES = {
    "chest": (SEMI, True, [(0, 0)]), "pouch": (DECOR, True, [(0, 0)]), "shrine": (SOLID, False, [(0, 0)]),
    "signpost": (SEMI, True, [(0, 0)]), "traveller": (SEMI, True, [(0, 0)]), "plate": (DECOR, True, [(0, 0)]),
    "gate": (SOLID, False, WIDE), "rubble": (SOLID, False, WIDE), "ward": (SOLID, False, WIDE),
    "cracked_wall": (SOLID, False, WIDE), "thick_bush": (SOLID, False, WIDE), "sealed_door": (SOLID, False, WIDE),
    "lift": (DECOR, False, [(0, 0)]), "ledge": (DECOR, False, WIDE), "trader": (SOLID, False, [(0, 0)]),
    "recruiter": (SEMI, False, [(0, 0)]), "quest_giver": (SEMI, False, [(0, 0)]), "cache": (SEMI, True, [(0, 0)]),
}

# Scene composition (docs/exploration/set_dressing_rules.md). A scene is one THEME of its region: a composed idea built from rows along the road, tree
# masses with real clearings, plots and story clusters. Not an even scatter.
REGIONS = {
    "deep_forest": dict(relief=1, road=0, pond=0, themes=["dense_wood", "clearing", "fallen_wood", "pine_wood"]),
    "lavender_grove": dict(relief=1, road=0, pond=0, themes=["blossom_wood", "flower_meadow", "hedge_lane"]),
    "cliff_terraces": dict(relief=2, road=1, pond=0, themes=["rock_pass", "pine_ledge", "shepherd"]),
    "ruined_hill": dict(relief=2, road=0, pond=0, themes=["wall_lines", "overgrown_ruin", "tower_stump"]),
    "river_valley": dict(relief=0, road=0, pond=0, themes=["farmland", "riverbank", "orchard", "mill"]),
    "village_basin": dict(relief=0, road=0, pond=0, themes=["street", "market", "farmstead", "smithy", "church_green"]),
    "castle": dict(relief=0, road=0, pond=0, themes=["curtain_wall", "barracks", "courtyard"]),
}
# Story clusters (rules 10): 3 to 7 props telling one thing, within 2 tiles of a centre. Entries are families.
CLUSTERS = {
    "market": ["market_stall", "crate_stack", "sack_stack", "barrel", "sack"],
    "smithy": ["anvil", "workbench", "wood_pile", "barrel", "weapon_rack"],
    "farm_yard": ["hay_pile", "hay_cart", "sack", "hay_bale", "fence"],
    "woodcutter": ["ground_logs", "wood_pile", "log", "stool"],
    "road_camp": ["tent", "camp_fire", "camp_crate", "sack"],
    "way_sign": ["direction_sign", "torch", "stone_pile"],
    "tavern_yard": ["table", "stool", "barrel_stack", "stool"],
    "fallen_wall": ["wall_small", "stone_stack", "stone_pile", "rock_pile"],
    "abandoned_cart": ["hand_cart", "sack", "crate", "grass_short"],
    "war_camp": ["battle_banner", "tent_small", "crate_stack", "torch", "camp_fire"],
    "training": ["target", "weapon_rack", "barrel", "crate"],
}
LAND_REGIONS = ["deep_forest", "cliff_terraces", "river_valley", "lavender_grove", "village_basin", "ruined_hill"]
BRIDGE_REGIONS = ["river_valley", "deep_forest", "lavender_grove", "village_basin"]

PATH_SHAPES = {"end": ["N"], "straight": ["N", "S"], "turn": ["N", "E"], "t": ["N", "E", "S"], "cross": ["N", "E", "S", "W"]}
VARIANTS = 3
ROOM_VARIANTS = 2

# Room node type -> (landmark family per variant, base size, has camp, interactables). Rules section 9.
ROOMS = {
    "hub": (["tavern", "tavern"], 31, False, ["trader", "recruiter", "quest_giver"]),
    "shop": (["blacksmith", "market_stall"], 27, False, ["trader", "recruiter"]),
    "campfire": (["camp_fire", "tent"], 19, False, ["shrine"]),
    "battle": (["tent_square", "tent"], 21, True, []),
    "elite": (["tower_watch", "wall_tower"], 23, True, []),
    "miniboss": (["wall_tower", "tower_watch"], 25, True, []),
    "rival_camp": (["tent_square", "tent"], 21, False, []),
    "junction": (["direction_sign", "stone_arch"], 17, False, []),
}
CASTLE_ROOMS = {
    "castle_gate": (["castle_gate", "castle_gate"], 28, False, []),
    "barbican": (["barbican", "barbican"], 28, True, []),
    "hall": (["great_hall", "great_hall_wing"], 28, True, []),
    "bastion": (["bastion", "bastion_round"], 28, True, []),
    "chapel": (["chapel", "chapel_wing"], 30, True, []),
    "arcade": (["arcade", "arcade_short"], 26, True, []),
    "watch": (["watch_tower", "watch_tower_square"], 26, True, []),
    "keep": (["keep", "keep_long"], 32, True, []),
}

PARTY_MARKERS = 5             # recruit cap 5 (MapLoader needs one per party member)
MIN_SPAWNS = 6
MIN_ENTRY = 4
MIN_DEPLOY = 8


def hsh(*vals):
    v = 0x9E3779B1
    for x in vals:
        if isinstance(x, str):
            x = sum((i + 1) * ord(ch) for i, ch in enumerate(x))
        v = (v ^ (x * 73856093)) * 1274126177 & 0xFFFFFFFF
        v ^= v >> 13
    return (v ^ (v >> 16)) & 0xFFFF



def pick_weighted(items, h):
    total = sum(w for _, w in items)
    r = h % total
    for k, w in items:
        if r < w:
            return k
        r -= w
    return items[-1][0]


# --- Scene model ---------------------------------------------------------------------------------------------------------

class Scene:
    def __init__(self, name, w, d, region, kind, shape, modifier):
        self.name, self.w, self.d = name, w, d
        self.region, self.kind, self.shape, self.modifier = region, kind, shape, modifier
        self.h = {}                 # (x, z) -> 0-3 | WALL; absent = hole
        self.road = set()
        self.blocked = set()        # cells under SOLID / SEMI props (incl. interactables)
        self.reserved = set()       # strips, entries, markers: nothing placed here
        self.exits = {}             # "N0" -> [cells]
        self.entries = {}           # "N0" -> [cells], leader first
        self.player = []
        self.enemy = []             # [(cell, group)]
        self.rivals = []
        self.slots = []             # path squares: content slot cells
        self.interact = []          # [(kind, cell)]
        self.props = []             # [(scene res path, cell, yaw_steps, name)]
        self.landmark = None
        self.taken = set()          # cells under any prop
        self.placed = []            # [(prop scene stem, cell)]
        self.clusters = []          # [(cluster, props placed)]
        self.cluster_at = []        # cluster centres
        self.variant = 0
        self.theme = ""
        self.title = ""
        self.mood = "noon"
        self.water = set()
        self.arena = set()
        self.road_to = []
        self.yard_r = 2
        self.arena_c = None
        self.gate_cell = None
        self.rim = set()
        self.story = set()
        self.planting = False
        self.keep_arena = False

    def inside(self, c):
        return 0 <= c[0] < self.w and 0 <= c[1] < self.d

    def walkable(self, c):
        return c in self.h and self.h[c] != WALL and c not in self.blocked

    def level(self, c):
        v = self.h.get(c, 0)
        return 2 if v == WALL else v

    def reach(self, start):
        """Cells reachable from `start` for a unit with jump 1."""
        if not self.walkable(start):
            return set()
        seen = {start}
        q = deque([start])
        while q:
            c = q.popleft()
            for dx, dz in DIRS.values():
                n = (c[0] + dx, c[1] + dz)
                if n in seen or not self.walkable(n) or abs(self.h[n] - self.h[c]) > 1:
                    continue
                seen.add(n)
                q.append(n)
        return seen


def side_cells(s, side, centre, half=1):
    """Exit strip cells on the border of `side`, centred on `centre` along the side."""
    out = []
    for k in range(centre - half, centre + half + 1):
        if side == "N":
            out.append((k, 0))
        elif side == "S":
            out.append((k, s.d - 1))
        elif side == "W":
            out.append((0, k))
        else:
            out.append((s.w - 1, k))
    return out


def inward(side):
    dx, dz = DIRS[side]
    return (-dx, -dz)


def entry_cells(strip, side):
    ix, iz = inward(side)
    row1 = [(c[0] + ix, c[1] + iz) for c in strip]
    mid = row1[len(row1) // 2]
    row2 = [(c[0] + ix, c[1] + iz) for c in row1]
    return [mid] + [c for c in row1 if c != mid] + row2[:2]




def road_heights(s, base, high_exit=None):
    """Road level: flat at `base`, or a stair from the `high_exit` strip (3) down to the far end (0)."""
    rh = {}
    if high_exit is None:
        for c in s.road:
            rh[c] = base
        return rh
    dist = {}
    q = deque()
    for c in s.exits[high_exit]:
        dist[c] = 0
        q.append(c)
    while q:
        c = q.popleft()
        for dx, dz in DIRS.values():
            n = (c[0] + dx, c[1] + dz)
            if n in s.road and n not in dist:
                dist[n] = dist[c] + 1
                q.append(n)
    far = max(dist.values()) if dist else 1
    for c in s.road:
        d = dist.get(c, far)
        rh[c] = max(0, min(3, 3 - (d * 4) // (far + 1)))
    return rh



def near_road(s, c, r):
    return any((c[0] + dx, c[1] + dz) in s.road for dx in range(-r, r + 1) for dz in range(-r, r + 1))



def road_distance(s):
    """Tiles from every cell to the road (4-neighbour)."""
    dist = {c: 0 for c in s.road}
    q = deque(s.road)
    while q:
        c = q.popleft()
        for dx, dz in DIRS.values():
            n = (c[0] + dx, c[1] + dz)
            if s.inside(n) and n not in dist:
                dist[n] = dist[c] + 1
                q.append(n)
    return dist


def face_road(s, c):
    """Yaw step that turns a model's front (+Z at yaw 0) towards the closest road cell; its long side (X) then runs along the road."""
    best, bd = 0, 1 << 20
    for yaw, (dx, dz) in enumerate([(0, 1), (1, 0), (0, -1), (-1, 0)]):
        for k in range(1, 14):
            n = (c[0] + dx * k, c[1] + dz * k)
            if n in s.road and k < bd:
                best, bd = yaw, k
                break
    return best


def try_place(s, kind, c, yaw, repeat=False):
    """Puts prop `kind` on `c` when the rules allow: on open ground, its clearance to the road, not next to its own kind (unless a
    deliberate run: fences, fields), markers still reachable. A building's plot is levelled to its centre tile."""
    cells = [(c[0] + ox, c[1] + oz) for ox, oz in turned(FOOTPRINT[kind], yaw)]
    blocking = MODEL_KINDS[kind] != DECOR
    clear = 0 if s.planting else CLEAR.get(kind, 0)
    for n in cells:
        if not s.inside(n) or n not in s.h or s.h[n] == WALL or n in s.road or n in s.reserved or n in s.blocked or n in s.taken:
            return False
        if s.keep_arena and n in s.arena:
            return False
        if clear > 0 and near_road(s, n, clear):
            return False
    if not repeat:
        for other, oc in s.placed:
            if other == kind and abs(oc[0] - c[0]) <= 2 and abs(oc[1] - c[1]) <= 2:
                return False
    # Crowns, bushes and rocks stand apart (rules 11): a pile of them reads as one lump, not as things.
    reach = CROWN.get(kind, 0.0)
    if reach:
        gap = CROWN_GAP_FRAME if repeat else CROWN_GAP
        for other, oc in s.placed:
            if other in CROWN and ((oc[0] - c[0]) ** 2 + (oc[1] - c[1]) ** 2) ** 0.5 < (reach + CROWN[other]) * gap:
                return False
    if blocking and not keeps_markers(s, cells):
        return False
    if len(cells) > 1:
        level = s.h[c]
        for n in cells:
            s.h[n] = level
    if blocking:
        s.blocked |= set(cells)
    s.taken |= set(cells)
    s.placed.append((kind, c))
    s.props.append(("res://scenes/explore/props/%s.tscn" % kind, c, yaw, "%s%d" % (kind[4:].replace("_", " ").title().replace(" ", ""), len(s.props))))
    return True


def variants(fam):
    return ["syn_" + k for k in FAMILIES[fam]]


def place_fam(s, seed, fam, c, yaw, salt=0, repeat=False):
    """Any model of family `fam` on `c`, a different variant first."""
    kinds = sorted(variants(fam), key=lambda k: hsh(seed, k, c[0], c[1], salt))
    return any(try_place(s, k, c, yaw, repeat) for k in kinds)


def pick_fam(fams, h):
    return pick_weighted(fams, h)


def row(s, seed, dist, fam, d, spacing, gap=0, salt=1, repeat=False, limit=99):
    """A run along the road at distance `d`, facing it: houses on a street, a fence, a hedge, a broken wall. `gap` % of the spots stay open."""
    cx, cz = s.w / 2.0, s.d / 2.0
    import math
    cells = sorted((c for c, v in dist.items() if v == d), key=lambda c: math.atan2(c[1] - cz, c[0] - cx))
    done = []
    for c in cells:
        if len(done) >= limit:
            break
        if any(max(abs(c[0] - o[0]), abs(c[1] - o[1])) < spacing for o in done):
            continue
        if gap and hsh(seed, c[0], c[1], salt) % 100 < gap:
            done.append(c)
            continue
        if place_fam(s, seed, fam, c, face_road(s, c), salt, repeat):
            done.append(c)
    return len(done)



def wood(s, seed, dist, fams, spacing, mask, min_d=2, salt=11, limit=99):
    """Trees (or rocks) packed inside `mask`, `spacing` tiles apart. Dense where it is a wood, nothing outside."""
    cells = sorted((c for c in mask if dist.get(c, 0) >= min_d), key=lambda c: hsh(seed, c[0], c[1], salt))
    done = []
    for c in cells:
        if len(done) >= limit:
            break
        if any(max(abs(c[0] - o[0]), abs(c[1] - o[1])) < spacing for o in done):
            continue
        fam = pick_fam(fams, hsh(seed, c[0], c[1], salt + 1))
        if place_fam(s, seed, fam, c, hsh(seed, c[0], c[1], salt + 2) % 4, salt):
            done.append(c)
    return len(done)


def cover(s, seed, dist, fams, density, mask=None, lo=1, hi=99, salt=21, repeat=False):
    """Ground cover at `density` per free cell, inside `mask` when given, so plants gather under the trees and leave the open ground open."""
    for z in range(s.d):
        for x in range(s.w):
            c = (x, z)
            if not lo <= dist.get(c, 0) <= hi or (mask is not None and c not in mask):
                continue
            if hsh(seed, x, z, salt) % 1000 >= density * 1000:
                continue
            fam = pick_fam(fams, hsh(seed, x, z, salt + 1))
            place_fam(s, seed, fam, c, hsh(seed, x, z, salt + 2) % 4, salt, repeat)


def cluster(s, seed, dist, name, lo=2, hi=4, salt=31):
    """A story cluster (rules 10) on free ground lo to hi tiles from the road, away from other clusters."""
    centres = sorted((c for c, v in dist.items() if lo <= v <= hi and c not in s.taken and c not in s.blocked), key=lambda c: hsh(seed, c[0], c[1], name, salt))
    centre = next((c for c in centres if all(abs(c[0] - u[0]) + abs(c[1] - u[1]) >= 6 for u in s.cluster_at)), None)
    if centre is None:
        return 0
    s.cluster_at.append(centre)
    spots = sorted(((centre[0] + dx, centre[1] + dz) for dx in range(-2, 3) for dz in range(-2, 3)),
                   key=lambda c: (abs(c[0] - centre[0]) + abs(c[1] - centre[1]), hsh(seed, c[0], c[1], salt)))
    placed = 0
    for k, fam in enumerate(CLUSTERS[name]):
        for spot in spots:
            if place_fam(s, seed, fam, spot, hsh(seed, k, spot[0], spot[1]) % 4, k):
                placed += 1
                break
    s.clusters.append((name, placed))
    return placed


def plot(s, seed, dist, fams, lo=2, salt=41, back=False):
    """One building from `fams` on the first plot it fits, front to the road. Near the road (a street) unless `back`."""
    fam = pick_fam(fams, hsh(seed, salt, len(s.props)))
    cells = sorted((c for c, v in dist.items() if v >= lo), key=lambda c: ((-dist[c] if back else dist[c]), hsh(seed, c[0], c[1], salt)))
    kinds = sorted(variants(fam), key=lambda k: hsh(seed, k, salt))
    for kind in kinds:
        for c in cells:
            if try_place(s, kind, c, face_road(s, c)):
                return True
    return False


def plots(s, seed, dist, fams, count, lo=2, salt=42):
    n = 0
    for i in range(count):
        if plot(s, seed, dist, fams, lo, salt + i):
            n += 1
    return n


def frame(s, seed, dist, fams, spacing, salt):
    """The scene's far edge: tall things along the border, so the place has a backdrop instead of ending at bare ground."""
    edge = {c for c, v in dist.items() if v >= 3 and min(c[0], c[1], s.w - 1 - c[0], s.d - 1 - c[1]) <= 1}
    return wood(s, seed, dist, fams, spacing, edge, 3, salt)


TREES_DARK = [("pine", 3), ("tree_round", 2), ("tree_big", 1)]
TREES_FAIR = [("tree_round", 3), ("tree_thin", 3), ("tree_big", 1)]
TREES_MEADOW = [("tree_round", 3), ("tree_thin", 3), ("tree_big", 1)]
GROUND_FOREST = [("grass_tuft", 3), ("mushroom_group", 2), ("pebbles", 1), ("grass_short", 1)]
GROUND_MEADOW = [("grass_tall", 3), ("grass_med", 3), ("wildflowers", 2), ("grass_short", 3)]
GROUND_VILLAGE = [("grass_tuft", 4), ("flowers", 2), ("bush_small", 1)]
GROUND_STONE = [("rock_pile", 2), ("stone_pile", 2), ("grass_short", 3), ("pebbles", 1)]


def marker_cells(s):
    return s.player + [c for c, _ in s.enemy] + s.rivals + s.slots + [c for _, c in s.interact]


def keeps_markers(s, cells):
    """True when blocking `cells` (one cell or a list) leaves every marker (and every use cell next to an interactable) reachable from the exits."""
    cells = [cells] if isinstance(cells, tuple) else list(cells)
    if not marker_cells(s):
        return True
    added = [c for c in cells if c not in s.blocked]
    s.blocked.update(added)
    reach = reachable_from_exits(s)
    ok = all(c in reach or c in s.blocked for c in marker_cells(s))
    ok = ok and all(any((c[0] + dx, c[1] + dz) in reach for dx, dz in DIRS.values()) for _, c in s.interact)
    s.blocked.difference_update(added)
    return ok


def reachable_from_exits(s):
    first = next(iter(s.exits.values()))[0]
    return s.reach(first)


def pick_cells(cands, n, seed, salt):
    cands = sorted(cands, key=lambda c: (hsh(seed, c[0], c[1], salt), c))
    return cands[:n]


def place_markers(s, seed, fight_room):
    reach = reachable_from_exits(s)
    taken = set(s.reserved) | set(s.blocked) | {c for _, c in s.interact} | set(s.decks)   # a plan's own trader / shrine, and the ground under a deck: no marker there
    cx, cz = s.w // 2, s.d // 2
    # PlayerStarts: fallback party cells near the centre.
    cands = sorted((c for c in reach if c not in taken), key=lambda c: (abs(c[0] - cx) + abs(c[1] - cz), c))
    s.player = cands[:PARTY_MARKERS]
    taken |= set(s.player)
    if s.kind == "path":
        # Spawn groups by side: cells 3-5 from each exit's strip (random encounters spawn away from the entry side).
        for name, strip in sorted(s.exits.items()):
            side = name[0]
            near = [c for c in reach if c not in taken and 3 <= min(abs(c[0] - e[0]) + abs(c[1] - e[1]) for e in strip) <= 5]
            for c in pick_cells(near, 3, seed, 41 + SIDES.index(side)):
                s.enemy.append((c, "near_" + side))
                taken.add(c)
        if len(s.enemy) < MIN_SPAWNS:
            far = [c for c in reach if c not in taken and abs(c[0] - cx) + abs(c[1] - cz) >= 3]
            for c in pick_cells(far, MIN_SPAWNS - len(s.enemy), seed, 49):
                s.enemy.append((c, "near_C"))
                taken.add(c)
        # One content slot beside the road near the centre (chest, shrine, signpost, plate... placed at runtime).
        slot = sorted((c for c in reach if c not in taken and c not in s.road and near_road(s, c, 1)),
                      key=lambda c: (abs(c[0] - cx) + abs(c[1] - cz), c))
        if not slot:
            slot = sorted((c for c in reach if c not in taken), key=lambda c: (abs(c[0] - cx) + abs(c[1] - cz), c))
        s.slots = slot[:1]
        taken |= set(s.slots)
    elif fight_room:
        # The enemy holds the arena; the party comes in from the exits.
        ac = s.arena_c or (cx, cz)
        # Off the road and apart, so a camp reads as a camp and not as a queue. Falls back to any free cell near the arena.
        ring = sorted((c for c in reach if c not in taken), key=lambda c: (abs(c[0] - ac[0]) + abs(c[1] - ac[1]), hsh(seed, c[0], c[1], 43)))
        camp = []
        for c in [c for c in ring if c not in s.road] + ring:
            if len(camp) < 8 and c not in camp and all(max(abs(c[0] - o[0]), abs(c[1] - o[1])) >= 2 for o in camp):
                camp.append(c)
        for c in ring:
            if len(camp) < 8 and c not in camp:
                camp.append(c)
        for c in camp:
            s.enemy.append((c, "camp"))
            taken.add(c)
    else:
        # Non-fight rooms still need MapLoader's EnemyStarts (bands / rivals that start a fight here use them).
        far = [c for c in reach if c not in taken and abs(c[0] - cx) + abs(c[1] - cz) >= 4]
        for c in pick_cells(far, MIN_SPAWNS, seed, 45):
            s.enemy.append((c, "near_C"))
            taken.add(c)
    rv = [c for c in reach if c not in taken and c not in s.road]
    s.rivals = pick_cells(rv, 4 if s.kind == "room" else 3, seed, 47)


def place_interactables(s, kinds, seed):
    reach = reachable_from_exits(s)
    taken = set(s.reserved) | set(s.blocked) | set(s.player) | {c for c, _ in s.enemy}
    lx, lz, fp = s.landmark
    for i, k in enumerate(kinds):
        cands = [c for c in reach if c not in taken and c not in s.road
                 and any((c[0] + dx, c[1] + dz) in s.road for dx, dz in DIRS.values())
                 and 1 <= min(abs(c[0] - (lx + f[0])) + abs(c[1] - (lz + f[1])) for f in fp) <= 3]
        if not cands:
            cands = [c for c in reach if c not in taken and c not in s.road
                     and any((c[0] + dx, c[1] + dz) in s.road for dx, dz in DIRS.values())]
        cands = [c for c in pick_cells(cands, len(cands), seed, 60 + i) if INTERACTABLES[k][0] == DECOR or keeps_markers(s, c)]
        if not cands:
            raise ValueError("no cell for %s" % k)
        c = cands[0]
        s.interact.append((k, c))
        taken.add(c)
        if INTERACTABLES[k][0] != DECOR:
            s.blocked.add(c)


def check(s):
    errs = []
    names = sorted(s.exits)
    if not names:
        return ["no exits"]
    reach = s.reach(s.exits[names[0]][0])
    for n in names:
        for c in s.exits[n]:
            if not s.walkable(c):
                errs.append("exit %s cell %s not walkable" % (n, c))
            elif c not in reach:
                errs.append("exit %s not connected" % n)
                break
        ent = [c for c in s.entries[n] if s.walkable(c) and c in reach]
        if len(ent) < MIN_ENTRY:
            errs.append("exit %s has %d entry cells" % (n, len(ent)))
        lead = s.entries[n][0]
        room = [c for c in reach if abs(c[0] - lead[0]) + abs(c[1] - lead[1]) <= 3]
        if len(room) < MIN_DEPLOY:
            errs.append("exit %s deploy room %d" % (n, len(room)))
    if len(s.player) < PARTY_MARKERS:
        errs.append("%d player markers" % len(s.player))
    if len(s.enemy) < MIN_SPAWNS:
        errs.append("%d enemy markers" % len(s.enemy))
    for c in s.player + [c for c, _ in s.enemy] + s.rivals + s.slots:
        if c not in reach:
            errs.append("marker %s unreachable" % (c,))
    used = set()
    for c in s.player + [c for c, _ in s.enemy]:
        if c in used:
            errs.append("markers overlap at %s" % (c,))
        used.add(c)
    return errs


HOUSES = [("house", 5), ("house_a", 2), ("hut", 2)]

# --- Dioramas (docs/exploration/set_dressing_rules.md 4-12) ------------------------------------------------------------------------------
# A scene is built in order: story -> land -> frame -> hero and story props (a Stamp: placements in the story's own coordinates) -> roads that
# go around them -> planting. Nothing is placed only because a tile is free.

BASE = 1           # level of open ground; water shores may drop to 0
RIM_LIFT = 2       # the frame stands this far above the ground: no unit climbs it, so it closes the scene
FIGHT_ROOMS = ("battle", "elite", "miniboss", "barbican", "hall", "bastion", "chapel", "arcade", "watch", "keep")
WALKABLE = {"fight": 0.65, "road": 0.55, "safe": 0.45}   # target share of the scene (rules 7)
ROOM_GROW = 1.4    # land fight rooms stand 1.4 times wider than their table size (twice the area), their layout spread with them
GROWN_ROOMS = ("battle", "elite", "miniboss", "rival_camp")
SIDE_CLOSE = {"deep_forest": 3, "lavender_grove": 2, "river_valley": 2, "village_basin": 2, "cliff_terraces": 3, "ruined_hill": 3, "castle": 0}

DRESS = {
    "deep_forest": dict(trees=TREES_DARK, bush=[("bush", 2), ("bush_cluster", 2)], ground=GROUND_FOREST, rock=["cliff_dirt", "rock"], forms=["hill", "hollow", "ridge", "pond"]),
    "lavender_grove": dict(trees=[("tree_round", 3), ("tree_thin", 2), ("tree_big", 1)], bush=[("bush_flower", 3), ("bush", 2)], ground=[("flowers", 3), ("wildflowers", 3), ("grass_short", 2)], rock=["rock_round"], forms=["pond", "hill", "ridge", "hollow"]),
    "river_valley": dict(trees=TREES_MEADOW, bush=[("bush_cluster", 1), ("bush", 2)], ground=GROUND_MEADOW, rock=["rock_round", "rock"], forms=["river", "pond", "hill", "river"]),
    "village_basin": dict(trees=TREES_FAIR, bush=[("hedge", 2), ("bush_cluster", 2)], ground=GROUND_VILLAGE, rock=["rock_round"], forms=["hill", "pond", "ridge", "hill"]),
    "cliff_terraces": dict(trees=[("pine", 3), ("tree_thin", 1)], bush=[("bush_small", 2), ("bush", 1)], ground=GROUND_STONE, rock=["cliff_face", "rock_cliff", "cliff_dirt"], forms=["cliff", "ridge", "cliff", "hill"]),
    "ruined_hill": dict(trees=[("tree_dead", 3), ("pine", 1), ("tree_thin", 1)], bush=[("bush_small", 2), ("bush", 1)], ground=GROUND_STONE, rock=["rock", "cliff_dirt", "stone_stack"], forms=["mounds", "hollow", "cliff", "ridge"]),
    "castle": dict(trees=[("tree_thin", 1), ("tree_round", 1)], bush=[("hedge", 1)], ground=[("pebbles", 2), ("stone_pile", 1), ("grass_tuft", 1)], rock=["stone_stack"], forms=["flat"]),
}


class Stamp:
    """Placements in a story's own coordinates: +z is the story's front, turned and mirrored per scene, so one authored layout gives several."""

    def __init__(self, s, seed, centre, rot=0, flip=False, spread=1.0):
        self.s, self.seed, self.c, self.rot, self.flip, self.n, self.k = s, seed, centre, rot % 4, flip, 0, spread

    def sc(self, v):
        return int(round(v * self.k))

    def at(self, dx, dz):
        return self._cell(self.sc(dx), self.sc(dz))

    def _cell(self, dx, dz):
        if self.flip:
            dx = -dx
        for _ in range(self.rot):
            dx, dz = -dz, dx
        return (self.c[0] + dx, self.c[1] + dz)

    def put(self, fam, dx, dz, yaw=0):
        self.n += 1
        return place_fam(self.s, self.seed, fam, self.at(dx, dz), (yaw - self.rot) % 4, self.n, True)

    def line(self, fam, a, b, step=2, yaw=None, gaps=()):
        # Ends spread with the layout; sections keep their spacing, so a wall stays closed.
        a, b = (self.sc(a[0]), self.sc(a[1])), (self.sc(b[0]), self.sc(b[1]))
        gaps = [(self.sc(g[0]), self.sc(g[1])) for g in gaps]
        n = max(abs(b[0] - a[0]), abs(b[1] - a[1]))
        along = 0 if abs(b[0] - a[0]) >= abs(b[1] - a[1]) else 1
        for k in range(0, n + 1, step):
            t = k / float(n or 1)
            p = (int(round(a[0] + (b[0] - a[0]) * t)), int(round(a[1] + (b[1] - a[1]) * t)))
            if not any(abs(p[0] - g[0]) + abs(p[1] - g[1]) <= 1 for g in gaps):
                self.n += 1
                place_fam(self.s, self.seed, fam, self._cell(p[0], p[1]), ((along if yaw is None else yaw) - self.rot) % 4, self.n, True)

    def fence(self, fam, x0, z0, x1, z1, step=2, gate=None):
        """A closed run around a yard or a field, a gap at `gate` (local cell)."""
        gaps = (gate,) if gate else ()
        self.line(fam, (x0, z0), (x1, z0), step, None, gaps)
        self.line(fam, (x0, z1), (x1, z1), step, None, gaps)
        self.line(fam, (x0, z0 + step), (x0, z1 - step), step, None, gaps)
        self.line(fam, (x1, z0 + step), (x1, z1 - step), step, None, gaps)

    def pad(self, rx, rz, level=BASE):
        """Level ground under the story: it stands on the land, not on steps."""
        for dz in range(-self.sc(rz), self.sc(rz) + 1):
            for dx in range(-self.sc(rx), self.sc(rx) + 1):
                c = self._cell(dx, dz)
                self.s.story.add(c)
                if c in self.s.h and c not in self.s.reserved and c not in self.s.rim:
                    self.s.h[c] = level

    def tier(self, x0, z0, x1, z1, level):
        """A terrace: the story's own rectangle (corners in story cells) stands at `level`. The frame and the exits keep their height."""
        for dz in range(self.sc(z0), self.sc(z1) + 1):
            for dx in range(self.sc(x0), self.sc(x1) + 1):
                c = self._cell(dx, dz)
                self.s.story.add(c)
                if c in self.s.h and c not in self.s.reserved and c not in self.s.rim:
                    self.s.h[c] = level

    def stream(self, points, width=2):
        """Water along the story's own points (story cells, joined by straight runs). The builder turns it into a gully and puts a bridge where the road crosses."""
        pts = [(self.sc(x), self.sc(z)) for x, z in points]
        for a, b in zip(pts, pts[1:]):
            n = max(abs(b[0] - a[0]), abs(b[1] - a[1]), 1)
            for k in range(n + 1):
                x = int(round(a[0] + (b[0] - a[0]) * k / float(n)))
                z = int(round(a[1] + (b[1] - a[1]) * k / float(n)))
                for w in range(width):
                    c = self._cell(x + w, z)
                    if c in self.s.h and c not in self.s.reserved and c not in self.s.rim:
                        self.s.water.add(c)
                        self.s.story.add(c)

    def ring(self, fam, dx, dz, r, count, yaw=0):
        """A circle of small props round (dx, dz): the etched rings of the hill shrine."""
        import math
        for i in range(count):
            a = 2.0 * math.pi * i / count
            self.n += 1
            c = self._cell(self.sc(dx) + int(round(math.cos(a) * self.sc(r))), self.sc(dz) + int(round(math.sin(a) * self.sc(r))))
            if c not in self.s.water:
                place_fam(self.s, self.seed, fam, c, (yaw - self.rot) % 4, self.n, True)

    def yard(self, dx, dz, r=2):
        """The road comes here: its end, in front of the story."""
        self.s.road_to.append(self.at(dx, dz))
        self.s.yard_r = r

    def fight_here(self, dx, dz, rx, rz):
        """The arena: kept clear and level."""
        c = self.at(dx, dz)
        rx, rz = self.sc(rx), self.sc(rz)
        self.s.arena_c = c
        for ox in range(-rx, rx + 1):
            for oz in range(-rz, rz + 1):
                if (ox / float(rx + 0.5)) ** 2 + (oz / float(rz + 0.5)) ** 2 <= 1.0:
                    self.s.arena.add((c[0] + ox, c[1] + oz))


# --- Stories: road squares -------------------------------------------------------------------------------------------------

def st_hideout(p):
    p.pad(5, 4)
    p.put("tent_small", -2, -2)
    p.put("tent_open", 3, -2, 1)
    p.put("firepit", 0, 1)
    p.put("cage", -3, 2)
    p.put("spike_fort", 5, 2, 1)
    p.put("spike_fort", -5, 1, 1)
    p.put("sack_stack", 2, 1)
    p.put("weapon_rack", 5, -3)
    p.yard(0, 3)


def st_charcoal(p):
    p.pad(4, 4)
    p.put("wood_pile", -2, -2)
    p.put("wood_pile", 1, -3)
    p.put("firepit", 0, 0)
    p.put("ground_logs", 3, 0, 1)
    p.put("tent_open", -4, 1)
    p.put("stool", 1, 2)
    p.put("log", 4, -3)
    p.yard(0, 3)


def st_lost_cart(p):
    p.pad(4, 3)
    p.put("cart_broken", 0, 0, 1)
    p.put("sack", 2, 1)
    p.put("crate", -2, 1)
    p.put("barrel", -3, -1)
    p.put("gravestone", 3, -2)
    p.put("grave_cross", 4, -2)
    p.yard(0, 3, 1)


def st_old_battle(p):
    p.pad(5, 4)
    p.put("ballista", 0, -2, 1)
    p.line("spike_fort", (-5, 0), (-1, 1), 2, 1)
    p.put("battle_cross", 3, 0)
    p.put("battle_cross", 4, 2)
    p.put("battle_cross", 1, 2)
    p.put("battle_banner", -4, -3)
    p.yard(0, 4, 1)


def st_war_graves(p):
    p.pad(5, 4)
    p.fence("meadow_fence", -5, -4, 5, 2, 2, (0, 2))
    for x in (-3, 0, 3):
        for z in (-3, -1):
            p.put("gravestone", x, z)
    p.put("grave_cross", 0, -3)
    p.put("flowers", -2, 0)
    p.put("wildflowers", 2, 0)
    p.yard(0, 3, 1)


def st_hermit(p):
    p.pad(5, 4)
    p.put("hut", -2, -2)
    p.fence("meadow_fence", 1, -3, 5, 1)
    p.put("crop_field", 2, -2)
    p.put("crop_field", 4, -1)
    p.put("well", -4, 1)
    p.put("stool", -1, 1)
    p.yard(-1, 3, 1)


def st_shrine(p):
    p.pad(4, 4)
    p.put("old_ruin", 0, -2)
    p.put("grave_cross", 0, 1)
    p.put("torch", -3, 1)
    p.put("torch", 3, 1)
    p.put("flowers", -1, 2)
    p.put("flowers", 1, 2)
    p.yard(0, 4, 1)


def st_bees(p):
    p.pad(5, 3)
    p.put("shelter", -3, -1)
    p.put("table", 1, -1)
    p.put("stool", 2, 0)
    p.line("hay_bale", (1, -3), (5, -3), 2)
    for x in (2, 4):
        p.put("flowers", x, 1)
    p.put("wildflowers", 0, 2)
    p.yard(-1, 3, 1)


def st_toll_ford(p):
    p.pad(4, 3)
    p.put("shelter", -2, -1)
    p.put("banner", 1, 1)
    p.put("direction_sign", 3, 1)
    p.put("barrel", 2, -1)
    p.put("boat", 4, -2, 1)
    p.yard(0, 3, 1)


def st_mill(p):
    p.pad(5, 4)
    p.put("windmill", 0, -1)
    p.put("sack_stack", 4, 2)
    p.put("sack_stack", -4, 2)
    p.put("hand_cart", 3, 3, 1)
    p.yard(0, 4)


def st_burnt_farm(p):
    p.pad(6, 5)
    p.put("ruined_house", -2, -2)
    p.put("burnt_piece", 3, -3)
    p.put("house_debris", 2, 0)
    p.line("fence", (-6, 2), (-1, 2))
    p.put("crop_field", -4, 3)
    p.put("cart_broken", 4, 2, 1)
    p.put("grave_cross", 6, -1)
    p.put("tree_dead", -6, -3)
    p.yard(1, 4, 1)


def st_repairs(p):
    p.pad(4, 3)
    p.put("wood_pile", -2, -1)
    p.put("workbench", 1, -1)
    p.put("log", 3, 0, 1)
    p.put("stone_stack", -4, 0)
    p.put("hand_cart", 0, 1, 1)
    p.put("torch", 3, -2)
    p.yard(0, 3, 1)


def st_market(p):
    p.pad(6, 4)
    for x in (-5, 0, 5):
        p.put("market_stall", x, -2)
    p.put("well", 0, 2)
    p.put("crate_stack", -3, -3)
    p.put("sack_stack", 3, -3)
    p.put("barrel", -5, 1)
    p.put("sack", 4, 1)
    p.yard(-3, 3)


def st_smith(p):
    p.pad(5, 4)
    p.put("blacksmith", -1, -2)
    p.put("anvil", 3, 2)
    p.put("weapon_rack", 5, 0)
    p.put("weapon_rack", 5, 2)
    p.put("battle_banner", -3, 3)
    p.put("wood_pile", -5, 1)
    p.put("barrel_stack", 1, 3)
    p.yard(0, 4)


def st_church_graves(p):
    p.pad(6, 5)
    p.put("church", -2, -1)
    p.fence("fence", 1, -4, 6, 3, 2, (3, 3))
    for x in (3, 5):
        for z in (-2, 0):
            p.put("gravestone", x, z)
    p.put("grave_cross", 3, 2)
    p.yard(3, 5, 1)


def st_empty_houses(p):
    p.pad(6, 4)
    p.put("house_a", -3, -2)
    p.put("ruined_house", 3, -2)
    p.put("house_debris", 1, 1)
    p.put("hay_pile", -5, 2)
    p.put("cart", 5, 2, 1)
    p.put("grass_tall", -1, 2)
    p.yard(0, 4, 1)


def st_shepherd(p):
    p.pad(6, 4)
    p.put("hut", -4, -2)
    p.fence("meadow_fence", 0, -4, 6, 2, 2, (0, 0))
    p.put("hay_pile", 3, -2)
    p.put("hay_bale", 5, 0)
    p.put("sack", -2, 1)
    p.yard(-3, 3, 1)


def st_pass_watch(p):
    p.pad(4, 3)
    p.put("watch_tower_square", -2, -1)
    p.put("brazier", 1, 1)
    p.put("battle_banner", 2, -2)
    p.put("spike_fort", 4, 1, 1)
    p.put("crate_stack", -3, 2)
    p.yard(1, 3, 1)


def st_quarry(p):
    p.pad(5, 4)
    p.put("cliff_face", 0, -3)
    p.line("stone_stack", (-4, 0), (0, 0), 2)
    p.put("workbench", 3, 0)
    p.put("cart", 4, 2, 1)
    p.put("rock_pile", 1, 2)
    p.yard(-1, 3)


def st_rockfall(p):
    p.pad(4, 3)
    p.put("rock_cliff", 0, -2)
    p.put("rock", -3, 0)
    p.put("rock_round", 3, 0)
    p.put("cart_broken", 2, 2, 1)
    p.put("rock_pile", -1, 1)
    p.put("sack", 4, 2)
    p.yard(-2, 3, 1)


def st_siege_line(p):
    p.pad(6, 4)
    p.put("catapult", -3, -2)   # chunky: a trebuchet's thin lattice turns to a dark tangle at this camera
    p.line("spike_wall", (-6, 2), (1, 2), 3, 0)
    p.put("cart_broken", 4, -1)
    p.put("battle_cross", 4, 2)
    p.put("battle_cross", 6, 3)
    p.put("battle_banner", 1, -3)
    p.yard(4, 4, 1)


def st_fallen_siege(p):
    p.pad(5, 6)
    p.put("catapult", 0, -1, 0)
    p.put("castle_wall", -4, -4)
    p.put("stone_stack", 3, -3)
    p.put("battle_cross", 4, 2)
    p.put("house_debris", -3, 3)
    p.yard(3, 5, 1)


def st_looters(p):
    p.pad(5, 4)
    p.put("wall_tower", -2, -2)
    p.put("tent_burnt", 3, -2)
    p.put("sack_stack", 0, 1)
    p.put("crate", 2, 1)
    p.put("firepit", 3, 2)
    p.put("hand_cart", -3, 2, 1)
    p.yard(1, 4, 1)


def st_rubble(p):
    p.pad(5, 4)
    p.line("castle_wall", (-5, -3), (2, -3), 3, 0, [(-2, -3)])
    p.put("stone_stack", 3, -1)
    p.put("stone_stack", -2, 0)
    p.put("rock_pile", 0, 1)
    p.put("old_ruin", 5, -2)
    p.yard(0, 3, 1)


STORIES = {
    "deep_forest": [("hideout", st_hideout, "dusk", ["Outlaws' Hollow", "The Hidden Camp", "Thieves' Rest"]), ("charcoal", st_charcoal, "overcast", ["The Charcoal Burners", "Smoke Among the Trees", "Burners' Clearing"]),
                    ("lost_cart", st_lost_cart, "overcast", ["The Lost Cart", "Where the Cart Stopped", "The Lonely Track"]), ("old_battle", st_old_battle, "dawn", ["The Overgrown Field", "Old Crosses", "The Forgotten Fight"])],
    "lavender_grove": [("war_graves", st_war_graves, "dawn", ["Field of Graves", "The Quiet Rows", "Flowers for the Fallen"]), ("hermit", st_hermit, "noon", ["The Hermit's Garden", "Far From the War", "A Patch of Beans"]),
                       ("shrine", st_shrine, "dusk", ["The Wayside Shrine", "The Old Arch", "Candle Road"]), ("bees", st_bees, "noon", ["The Beekeeper's Clearing", "Honey Road", "Hum of Summer"])],
    "river_valley": [("toll_ford", st_toll_ford, "noon", ["The Toll Ford", "Pay at the Water", "Ferryman's Rest"]), ("mill", st_mill, "noon", ["The Old Mill", "Still Turning", "Miller's Rise"]),
                     ("burnt_farm", st_burnt_farm, "dusk", ["The Burnt Farm", "Ash Field", "What the Raiders Left"]), ("repairs", st_repairs, "dawn", ["Mending the Road", "The Bridge Crew", "New Timber"])],
    "village_basin": [("market", st_market, "noon", ["Market Day", "The Square", "Coin and Cabbage"]), ("smith", st_smith, "dusk", ["The Soldiers' Smith", "Iron for the War", "Hammer Lane"]),
                      ("church_graves", st_church_graves, "dawn", ["The New Graves", "Churchyard", "Bell Without a Ringer"]), ("empty_houses", st_empty_houses, "overcast", ["The Empty Row", "No One Came Back", "Shuttered Lane"])],
    "cliff_terraces": [("shepherd", st_shepherd, "noon", ["The Shepherd's Pen", "High Pasture", "Wool and Wind"]), ("pass_watch", st_pass_watch, "dusk", ["Watch on the Pass", "The Last Beacon", "Eyes on the Road"]),
                       ("quarry", st_quarry, "overcast", ["The Quarry", "Stone for a Dead King", "The Cut Hill"]), ("rockfall", st_rockfall, "overcast", ["The Rockfall", "The Slide", "Stones on the Road"])],
    "ruined_hill": [("siege_line", st_siege_line, "dusk", ["The Siege Line", "Where They Dug In", "The Silent Engines"]), ("fallen_siege", st_fallen_siege, "dawn", ["The Fallen Tower", "It Never Reached the Wall", "Broken Ladder"]),
                    ("looters", st_looters, "dusk", ["Looters' Stump", "Picking the Bones", "Nothing Left to Take"]), ("rubble", st_rubble, "overcast", ["Old Stones", "The Fallen Wall", "Once a Rampart"])],
}


# --- Stories: rooms --------------------------------------------------------------------------------------------------------

def rm_battle(p):
    """Bandit camp: palisade behind, tents, a prisoner, the fight in front."""
    p.pad(7, 4)
    p.line("spike_wall", (-7, -4), (7, -4), 3, 0)
    p.put("tent_square", -3, -1, 0)
    p.put("tent", 3, -1, 0)
    p.put("firepit", 0, 1)
    p.put("cage", -6, 0)
    p.put("battle_banner", 0, -3)
    p.put("weapon_rack", 6, 0, 1)
    p.put("crate_stack", 5, 2)
    p.yard(0, 5)
    p.fight_here(0, 6, 7, 4)


def rm_rival(p):
    p.pad(6, 4)
    p.put("tent_square", -3, -2)
    p.put("tent", 3, -2)
    p.put("battle_banner", 0, -1)
    p.put("firepit", 0, 1)
    p.line("hay_bale", (-6, 2), (-3, 2), 3)
    p.put("cart", 6, 1, 1)
    p.yard(0, 4)


def rm_elite(p):
    """Fortified outpost: palisade, gate, tower, camp inside. The fight is at and inside the gate."""
    p.pad(7, 6)
    gate = (0, 6)
    p.line("spike_wall", (-7, -6), (7, -6), 3, 0)
    p.line("spike_wall", (-7, 6), (-3, 6), 3, 0)
    p.line("spike_wall", (3, 6), (7, 6), 3, 0)
    p.line("spike_wall", (-7, -3), (-7, 3), 3, 1)
    p.line("spike_wall", (7, -3), (7, 3), 3, 1)
    p.put("watch_tower", -4, -3)
    p.put("watch_tower_square", 4, -3)
    p.put("tent_small", 0, -3)
    p.put("firepit", 0, 0)
    p.put("ballista", -4, 3, 2)
    p.put("weapon_rack", 4, 2)
    p.put("battle_banner", -2, 7)
    p.put("battle_banner", 2, 7)
    p.put("spike_fort", -5, 8)
    p.put("spike_fort", 5, 8)
    p.yard(gate[0], gate[1] - 2)
    p.fight_here(0, 3, 5, 3)


def rm_miniboss(p):
    """A whole ruined keep: broken curtain, corner stumps, the keep behind, the fight in its yard. A siege that failed lies outside."""
    p.pad(9, 8)
    p.put("ruin_keep", 0, -5)
    for x, z in ((-9, -8), (9, -8), (-9, 8), (9, 8), (-3, 8), (3, 8)):
        p.put("wall_stump", x, z)
    p.line("broken_wall", (-7, -8), (-4, -8), 3, 0)
    p.line("broken_wall", (4, -8), (7, -8), 3, 0)
    p.line("broken_wall", (-9, -5), (-9, 6), 3, 1, [(-9, 0)])
    p.line("broken_wall", (9, -5), (9, 6), 3, 1, [(9, 3)])
    p.line("broken_wall", (-7, 8), (-5, 8), 3, 0)
    p.line("broken_wall", (5, 8), (7, 8), 3, 0)
    p.put("battle_banner", -2, 0)
    p.put("battle_banner", 2, 0)
    p.put("stone_stack", -6, 3)
    p.put("rock_pile", 6, 2)
    p.put("firepit", 0, 3)
    p.yard(0, 6)
    p.fight_here(0, 3, 6, 3)


def rm_hill_shrine(p):
    """The pilgrims' hill shrine: three terraces climb to an arch in the rock, a spring runs down a gully beside the stair, a bridge crosses it.
    Deserters hold the lower terrace and keep the braziers lit. The fight is on the lowest terrace, inside the stone ring."""
    p.tier(-6, -8, 6, -4, 3)        # the shrine terrace
    p.tier(-8, -3, 8, 0, 2)         # the ruined middle terrace
    p.stream([(7, -8), (7, -4), (8, -1), (8, 3), (7, 5)], 2)      # spring, gully, lower pool
    # The shrine: the old ruin in the rock behind, the arch in front of it, braziers lit on both sides.
    p.put("old_ruin", 0, -7)
    p.put("stone_arch", 0, -4, 0)
    p.put("brazier", -3, -4)
    p.put("brazier", 3, -4)
    p.put("torch", -2, -3)
    p.put("torch", 2, -3)
    p.put("rock_cliff", -7, -7)
    p.put("cliff_face", -7, -4)
    p.put("rock_cliff", 6, -7)
    p.ring("stone_pile", 0, -5, 2, 8)         # the dais
    # The middle terrace: a broken wall along its edge with the stair through it, a fallen stretch, a spilled cart.
    p.line("wall_small", (-8, 0), (5, 0), 3, 0, [(-4, 0), (1, 0)])
    p.put("wall_pillar", -5, 0)
    p.put("wall_pillar", -3, 0)
    p.put("wall_pillar", 0, 0)
    p.put("wall_pillar", 2, 0)
    p.put("stone_stack", -6, -2)
    p.put("stone_stack", -2, -2)
    p.put("battle_banner", 4, -2)
    p.put("cart_broken", -7, -1, 1)
    # The lower terrace: the deserters' camp in the lee of the wall, and the matching ring on the ground.
    p.put("tent_small", -6, 2)
    p.put("camp_fire", -4, 3)
    p.put("crate", -7, 3)
    p.put("weapon_rack", -2, 2, 1)
    p.ring("pebbles", 0, 5, 3, 12)            # the lower circle
    p.yard(0, 1, 2)
    p.fight_here(0, 5, 6, 3)


def rm_campfire(p):
    p.pad(4, 3)
    p.put("camp_fire", 0, 0)
    p.put("tent", -3, -2)
    p.put("ground_logs", 2, -1)
    p.put("log", -2, 1, 1)
    p.put("sack", 3, 1)
    p.yard(1, 3, 1)


def rm_junction(p):
    p.pad(3, 3)
    p.put("direction_sign", 1, 1)
    p.put("old_ruin", -2, -2)
    p.put("torch", 2, -1)
    p.put("stone_pile", -2, 1)
    p.yard(0, 3)


def rm_shop(p):
    p.pad(8, 6)
    p.put("blacksmith", -4, -3)
    p.put("market_stall", 2, -4)
    p.put("market_stall", 6, -4)
    p.put("well", 0, 2)
    p.put("anvil", -6, 3)
    p.put("weapon_rack", -3, 3)
    p.put("crate_stack", 7, 0)
    p.put("sack_stack", 3, 0)
    p.put("house", 7, 5, 2)
    p.put("house_a", -7, 6, 2)
    p.yard(0, 4, 3)


def rm_hub(p):
    """The village: the tavern on its square, houses all round facing in, gardens behind them."""
    p.pad(13, 13)
    p.put("tavern", 0, -5)
    p.put("well", 0, 2)
    p.put("market_stall", -5, 0)
    p.put("market_stall", 5, 0)
    p.put("barrel_stack", 4, -3)
    p.put("table", -4, -3)
    p.put("stool", -3, -2)
    p.put("church", -9, -8)
    p.put("blacksmith", 9, -9, 0)
    p.put("stables", 10, 2, 3)
    for dx, dz, y in ((-10, 2, 1), (-11, 8, 1), (-5, 9, 2), (5, 10, 2), (11, 9, 3), (-5, -11, 0), (5, -12, 0)):
        p.put("house", dx, dz, y)
    p.line("fence", (-13, 12), (-7, 12))
    p.line("fence", (7, 13), (13, 13))
    p.put("hay_pile", -7, 5)
    p.put("wood_pile", 8, 6)
    p.yard(0, 5, 3)


def rm_castle_gate(p):
    p.pad(6, 3)
    p.put("castle_gate", 0, -1)
    p.put("brazier", -3, 2)
    p.put("brazier", 3, 2)
    p.put("battle_banner", -6, 3)
    p.put("battle_banner", 6, 3)
    p.yard(0, 4)


def rm_barbican(p):
    p.pad(7, 5)
    p.put("barbican", 0, -2)
    p.put("ballista", -7, 3, 2)
    p.put("ballista", 7, 3, 2)
    p.yard(0, 4)
    p.fight_here(0, 6, 7, 3)


def rm_hall(p):
    p.pad(7, 7)
    p.put("great_hall", -2, -1) if p.s.variant == 0 else p.put("great_hall_wing", -2, -1)
    p.put("target", 5, 0)
    p.put("target", 5, 3)
    p.put("weapon_rack", 6, -3)
    p.put("barrel_stack", -6, 6)
    p.yard(3, 5)
    p.fight_here(3, 5, 6, 3)


def rm_bastion(p):
    p.pad(8, 6)
    p.put("bastion", 0, -2) if p.s.variant == 0 else p.put("bastion_round", 0, -2)
    # Behind the tower, what it is there to throw; before it, the engines that defend it.
    p.put("catapult", 4, -6)
    p.line("stone_stack", (-7, -6), (-1, -6), 2)
    p.put("ballista", -6, 2, 2)
    p.put("stone_stack", 6, 2)
    p.put("crate_stack", 4, 3)
    p.put("battle_banner", -8, 0)
    p.put("battle_banner", 8, 0)
    p.yard(0, 4)
    p.fight_here(0, 6, 7, 3)


def rm_chapel(p):
    p.pad(8, 7)
    p.put("chapel", -3, -1) if p.s.variant == 0 else p.put("chapel_wing", -3, -1)
    p.fence("hedge", 3, -5, 8, 3, 3, (5, 3))
    for x in (5, 7):
        for z in (-3, 0):
            p.put("gravestone", x, z)
    p.put("tree_thin", 5, 5)
    p.yard(1, 6)
    p.fight_here(0, 6, 7, 3)


def rm_arcade(p):
    p.pad(7, 4)
    p.put("arcade", 0, -2) if p.s.variant == 0 else p.put("arcade_short", 0, -2)
    p.put("target", -5, 3)
    p.put("weapon_rack", 5, 3)
    p.put("well", -7, -2)
    p.yard(0, 3)
    p.fight_here(0, 5, 7, 3)


def rm_watch(p):
    """The tower with its own walled yard, open towards the arena."""
    p.pad(7, 6)
    p.put("wall_tower", -7, -6)
    p.put("wall_tower", 7, -6)
    p.line("castle_wall", (-5, -6), (5, -6), 3, 0)
    p.line("castle_wall", (-7, -3), (-7, 0), 3, 1)
    p.line("castle_wall", (7, -3), (7, 0), 3, 1)
    p.put("watch_tower", 0, -3) if p.s.variant == 0 else p.put("watch_tower_square", 0, -3)
    p.put("brazier", -3, 0)
    p.put("brazier", 3, 0)
    p.put("crate_stack", 4, -4)
    p.put("tent_small", -4, -3)
    p.yard(0, 3)
    p.fight_here(0, 5, 7, 3)


def rm_keep(p):
    p.pad(9, 7)
    p.put("keep", 0, -3) if p.s.variant == 0 else p.put("keep_long", 0, -3)
    p.line("castle_wall", (-9, -9), (9, -9), 3, 0)
    p.line("castle_wall", (-9, -6), (-9, 3), 3, 1)
    p.line("castle_wall", (9, -6), (9, 3), 3, 1)
    p.put("wall_tower", -9, -9)
    p.put("wall_tower", 9, -9)
    p.line("castle_wall", (-9, 3), (-3, 3), 3, 0)
    p.line("castle_wall", (3, 3), (9, 3), 3, 0)
    p.put("wall_tower", -9, 3)
    p.put("wall_tower", 9, 3)
    p.put("battle_banner", -4, 3)
    p.put("battle_banner", 4, 3)
    p.put("brazier", -8, 1)
    p.put("brazier", 8, 1)
    p.put("ballista", -8, -5, 2)
    p.put("ballista", 8, -5, 2)
    p.yard(0, 3)
    p.fight_here(0, 7, 8, 3)


ROOM_STORIES = {
    "hub": (rm_hub, "noon", ["The Crossroads Inn", "The Last Good Tavern"]), "shop": (rm_shop, "noon", ["The Smith's Yard", "Traders' Rest"]),
    "campfire": (rm_campfire, "dusk", ["A Sheltered Fire", "The Quiet Hollow"]), "battle": (rm_battle, "dusk", ["Bandit Camp", "The Palisade"]),
    "elite": (rm_elite, "dusk", ["The Outpost", "Warlord's Stockade"]), "miniboss": (rm_miniboss, "overcast", ["The Broken Keep", "The Keep That Fell"]),
    "rival_camp": (rm_rival, "dusk", ["The Rival's Camp", "Another Banner"]), "junction": (rm_junction, "noon", ["The Old Crossroads", "Where the Roads Meet"]),
    "castle_gate": (rm_castle_gate, "dawn", ["The Great Gate", "The Last Gate"]), "barbican": (rm_barbican, "dawn", ["The Barbican", "The Killing Ground"]),
    "hall": (rm_hall, "noon", ["The Great Hall", "The Lord's Table"]), "bastion": (rm_bastion, "dusk", ["The Bastion", "The Corner That Held"]),
    "chapel": (rm_chapel, "dawn", ["The Castle Chapel", "Prayers for the Wall"]), "arcade": (rm_arcade, "noon", ["The Arcade", "The Drill Yard"]),
    "watch": (rm_watch, "dusk", ["The High Watch", "The Beacon"]), "keep": (rm_keep, "dusk", ["The Keep", "The Last Stronghold"]),
}


# --- Stories: castle road squares ------------------------------------------------------------------------------------------

def cs_sentries(p):
    p.put("watch_tower_square", 0, -1)
    p.put("brazier", -2, 1)
    p.put("brazier", 2, 1)
    p.put("crate_stack", -4, 1)
    p.put("battle_banner", 4, 0)
    p.put("ballista", 3, 3, 2)


def cs_barracks(p):
    p.line("tent_square", (-5, -2), (5, -2), 5)
    p.put("firepit", 0, 1)
    p.put("weapon_rack", 4, 2)
    p.put("weapon_rack", -4, 2)
    p.put("battle_banner", 0, 3)


def cs_stores(p):
    p.put("catapult", -2, -2)
    p.line("stone_stack", (-5, 1), (-1, 1), 2)
    p.line("barrel_stack", (2, -2), (6, -2), 2)
    p.line("crate_stack", (2, 0), (6, 0), 2)
    p.put("sack_stack", 4, 2)
    p.put("cart", -3, 3, 1)


def cs_drill(p):
    p.fence("fence", -6, -3, 6, 2, 2, (0, 2))
    p.line("target", (-4, -2), (4, -2), 2, 0)
    p.put("weapon_rack", 4, 1)
    p.put("barrel", 3, 0)
    p.put("well", -4, 4)


CASTLE_STORIES = [("sentries", cs_sentries, "dusk", ["On the Wall", "Sentries' Walk", "Cold Watch"]), ("barracks", cs_barracks, "dawn", ["The Barracks Yard", "Soldiers' Row", "Reveille"]),
                  ("stores", cs_stores, "overcast", ["Stores for a Siege", "The Cellars' Yard", "Counting the Sacks"]), ("drill", cs_drill, "noon", ["The Drill Ground", "Practice Butts", "Straw Men"])]


# --- Land ------------------------------------------------------------------------------------------------------------------

def wavy(seed, k, salt, span=2):
    """A slow wobble along a line: land edges never run straight."""
    a = hsh(seed, k // 3, salt) % (span * 2 + 1) - span
    b = hsh(seed, k // 3 + 1, salt) % (span * 2 + 1) - span
    t = (k % 3) / 3.0
    return a + (b - a) * t


def shape_land(s, seed, form, stair=False):
    """Heights from one main landform, a rim that closes the scene, and water (cells without a tile; the ground paint fills them)."""
    w, d = s.w, s.d
    f = {}
    for z in range(d):
        for x in range(w):
            f[(x, z)] = float(BASE)
    import math
    cx, cz = (w - 1) / 2.0, (d - 1) / 2.0
    side = hsh(seed, 3) % 4
    ax, az = [(0, -1), (1, 0), (0, 1), (-1, 0)][side]     # where the land is high
    water = set()
    if form == "hill":
        # One hill, its size set in tiles: scaled with the scene it would swallow a big one.
        px, pz = cx + ax * w * 0.3, cz + az * d * 0.3
        r = 3.2
        for c in f:
            f[c] += 2.2 * math.exp(-((c[0] - px) ** 2 + (c[1] - pz) ** 2) / (2 * r * r))
    elif form == "ridge":
        for c in f:
            along = c[0] * -az + c[1] * ax
            dist = (c[0] - cx) * ax + (c[1] - cz) * az - w * 0.3 + wavy(seed, int(along) + 40, 5, 2)
            f[c] += 2.2 * math.exp(-(dist ** 2) / (2 * 1.7 ** 2))
    elif form == "cliff":
        for c in f:
            along = c[0] * -az + c[1] * ax
            if (c[0] - cx) * ax + (c[1] - cz) * az > w * 0.27 + wavy(seed, int(along) + 40, 6, 2):
                f[c] += 2.0
    elif form == "mounds":
        for i in range(4):
            px = 3 + hsh(seed, i, 11) % max(1, w - 6)
            pz = 3 + hsh(seed, i, 12) % max(1, d - 6)
            for c in f:
                f[c] += 1.4 * math.exp(-((c[0] - px) ** 2 + (c[1] - pz) ** 2) / (2 * 2.6 ** 2))
    elif form == "hollow":
        for c in f:
            q = math.sqrt((c[0] - cx) ** 2 + (c[1] - cz) ** 2) / (w * 0.5)
            if q > 0.62:
                f[c] += 1.0
            elif q < 0.32:
                f[c] -= 1.0
    elif form == "river":
        # Across the scene, away from the middle; the road crosses it where it must.
        off = -w // 4 if hsh(seed, 8) % 2 else w // 4
        for k in range(-2, max(w, d) + 2):
            mid = (cz if az == 0 else cx) + off + wavy(seed, k, 7, 2)
            for q in range(-1, 2):
                water.add((k, int(round(mid)) + q) if az == 0 else (int(round(mid)) + q, k))
    elif form == "pond":
        # A corner: exits never come out there.
        qx, qz = (2 if hsh(seed, 9) % 2 else w - 3), (2 if hsh(seed, 10) % 2 else d - 3)
        r = max(3.0, w * 0.22)
        for c in f:
            if math.hypot(c[0] - qx, c[1] - qz) + wavy(seed, c[0] + c[1], 13, 1) < r:
                water.add(c)
    lift = RIM_LIFT if SIDE_CLOSE[s.region] else 0
    band = SIDE_CLOSE[s.region]
    if lift:
        for c in f:
            e = min(c[0], c[1], w - 1 - c[0], d - 1 - c[1])
            along = c[0] + c[1] if min(c[0], w - 1 - c[0]) < min(c[1], d - 1 - c[1]) else c[0] - c[1]
            if e < band + wavy(seed, along + 60, 14, 1):
                f[c] = max(f[c], BASE + lift)
                s.rim.add(c)
        # The foot of the frame is low, so nothing climbs it from a hill.
        for c in list(f):
            if c not in s.rim and any((c[0] + dx, c[1] + dz) in s.rim for dx, dz in DIRS.values()):
                f[c] = min(f[c], float(BASE))
    if stair:
        for c in f:
            f[c] = max(f[c], 3.0 - 3.0 * c[1] / float(d - 1))
    for c, v in f.items():
        s.h[c] = max(0, min(3, int(round(v))))
    s.water = {c for c in water if c in s.h}
    for c in s.water:
        s.h[c] = 0


def carve_water(s):
    """Water stays only where no road crossed it. A crossing keeps its tiles and gets a bridge."""
    crossing = [c for c in s.water if c in s.road]
    for c in s.water:
        if c not in s.road and c not in s.reserved and c not in s.taken:
            s.h.pop(c, None)
    # Banks: land next to water comes down to the shore, so the water sits in the land.
    for c in s.water:
        for dx, dz in DIRS.values():
            n = (c[0] + dx, c[1] + dz)
            if n in s.h and n not in s.road and n not in s.taken and n not in s.reserved and s.h[n] > BASE:
                s.h[n] = BASE
    seen = set()
    for c in sorted(crossing):
        if c in seen:
            continue
        run = {c}
        q = deque([c])
        while q:
            a = q.popleft()
            for dx, dz in DIRS.values():
                n = (a[0] + dx, a[1] + dz)
                if n in crossing and n not in run:
                    run.add(n)
                    q.append(n)
        seen |= run
        xs, zs = [a[0] for a in run], [a[1] for a in run]
        mid = (sum(xs) // len(xs), sum(zs) // len(zs))
        yaw = 1 if max(xs) - min(xs) > max(zs) - min(zs) else 0
        if mid not in s.h:
            mid = sorted(run)[0]
        s.props.append(("res://scenes/explore/props/syn_road_bridge.tscn", mid, yaw, "Bridge%d" % len(s.props)))


# --- Roads -----------------------------------------------------------------------------------------------------------------

def find_way(s, seed, start, goals, salt):
    """Cheapest way from `start` to any goal cell: round hills, wandering a little, joining roads already there, never through a story prop."""
    import heapq
    best = {start: 0.0}
    prev = {}
    heap = [(0.0, start)]
    goals = set(goals)
    while heap:
        cost, c = heapq.heappop(heap)
        if cost > best.get(c, 1e18):
            continue
        if c in goals:
            out = [c]
            while out[-1] in prev:
                out.append(prev[out[-1]])
            return out
        for dx, dz in DIRS.values():
            n = (c[0] + dx, c[1] + dz)
            if not s.inside(n) or n in s.blocked or (n in s.taken and n != s.gate_cell):
                continue
            step = 1.0 + (hsh(seed, n[0] // 3, n[1] // 3, salt) % 5) * 0.9
            step += abs(s.h.get(n, BASE) - BASE) * 2.0
            if n in s.water:
                step += 7.0
            if n in s.road:
                step = 0.25
            nc = cost + step
            if nc < best.get(n, 1e18):
                best[n] = nc
                prev[n] = c
                heapq.heappush(heap, (nc, n))
    return None


def lay_roads(s, seed, stair=False):
    """Every exit joins the network by its own winding way. Width 2, opening to 3 at the exits and to a yard at the story."""
    goals = list(s.road_to) or [(s.w // 2, s.d // 2)]
    s.road |= set(goals)
    for g in goals:
        r = s.yard_r
        for dx in range(-r, r + 1):
            for dz in range(-r, r + 1):
                n = (g[0] + dx, g[1] + dz)
                if s.inside(n) and n not in s.blocked and n not in s.taken and abs(dx) + abs(dz) <= r + 1:
                    s.road.add(n)
    # Middle exits first, so the others join them instead of cutting across.
    names = sorted(s.exits, key=lambda k: (k[1:] != "1", k))
    for i, name in enumerate(names):
        for c in list(s.exits[name]) + list(s.entries[name]):
            s.road.add(c)
        lead = s.entries[name][0]
        way = find_way(s, seed, lead, s.road - set(s.exits[name]) - set(s.entries[name]) or goals, 30 + i)
        if way is None:
            return False
        side = 1 if hsh(seed, i, 77) % 2 else -1
        for k, c in enumerate(way):
            s.road.add(c)
            if k + 1 < len(way):
                dx, dz = way[k + 1][0] - c[0], way[k + 1][1] - c[1]
                n = (c[0] - dz * side, c[1] + dx * side)
                if s.inside(n) and n not in s.blocked and n not in s.taken:
                    s.road.add(n)
    if stair:
        rh = road_heights(s, BASE, "N0")
    else:
        # The road rises and falls by one level at most, so a jump of 1 always walks it.
        rh = {c: (BASE + 1 if c not in s.rim and s.h.get(c, BASE) >= BASE + 2 and hsh(seed, c[0] // 4, c[1] // 4, 91) % 3 == 0 else BASE) for c in s.road}
    for c, v in rh.items():
        s.h[c] = v
    return True


def walk_share(s):
    return len(reachable_from_exits(s)) / float(s.w * s.d)


def open_ground(s, target):
    """Room to fight comes first: when a landform leaves too little walkable, its high ground nearest the road comes down to a climbable step,
    until the target is met. The frame and the story stay."""
    dist = road_distance(s)
    high = sorted((c for c in s.h if s.h[c] >= BASE + 2 and c not in s.rim and c not in s.taken and c not in s.road), key=lambda c: (dist.get(c, 99), c))
    for i in range(0, len(high), 6):
        if walk_share(s) >= target:
            return
        for c in high[i:i + 6]:
            s.h[c] = BASE + 1


def raise_knolls(s, seed, target):
    """Until the scene is as full as the rules ask: knolls too steep to climb, away from road and arena. Planting then covers them."""
    if s.region == "castle":
        return
    dist = road_distance(s)
    tries = sorted((c for c in s.h if dist.get(c, 0) >= 1 and c not in s.arena and c not in s.taken and c not in s.story), key=lambda c: (hsh(seed, c[0] // 3, c[1] // 3, 95), c))
    for centre in tries:
        if walk_share(s) <= target:
            return
        r = 2 + hsh(seed, centre[0], centre[1], 96) % 2
        cells = [(centre[0] + dx, centre[1] + dz) for dx in range(-r, r + 1) for dz in range(-r, r + 1) if abs(dx) + abs(dz) <= r + 1]
        cells = [c for c in cells if c in s.h and dist.get(c, 0) >= 1 and c not in s.arena and c not in s.taken and c not in s.reserved and c not in s.story]
        if len(cells) < 4:
            continue
        old = {c: s.h[c] for c in cells}
        before = walk_share(s)
        for c in cells:
            s.h[c] = BASE + RIM_LIFT
        # A knoll that can be climbed takes no ground away: it would only lift the land.
        if walk_share(s) >= before:
            s.h.update(old)
            continue
        # A knoll may fill ground, never ring it: land it cuts off would be lost to the fight (and grow into forest).
        if walk_share(s) < target - 0.04 or not all(any(n in reachable_from_exits(s) for n in s.exits[k]) for k in s.exits):
            s.h.update(old)


# --- Planting --------------------------------------------------------------------------------------------------------------

def plant(s, seed):
    """Trees and rocks on the land no one walks; bushes step down from them; ground cover gathers beside things, never spread over open ground."""
    dr = DRESS[s.region]
    s.planting = True
    reach = reachable_from_exits(s)
    dist = road_distance(s)
    high = [c for c in s.h if c not in reach and c not in s.taken and c not in s.reserved and s.h[c] != WALL]
    # Rock faces where high land meets the walkable ground.
    edge = sorted((c for c in high if any((c[0] + dx, c[1] + dz) in reach for dx, dz in DIRS.values())), key=lambda c: hsh(seed, c[0], c[1], 101))
    done = []
    for c in edge:
        if any(max(abs(c[0] - o[0]), abs(c[1] - o[1])) < 5 for o in done):
            continue
        if hsh(seed, c[0], c[1], 102) % 100 < (75 if s.region in ("cliff_terraces", "ruined_hill") else 45):
            if place_fam(s, seed, dr["rock"][hsh(seed, c[0], c[1], 103) % len(dr["rock"])], c, hsh(seed, c[0], c[1], 104) % 4, 101, True):
                done.append(c)
    if s.region == "castle":
        near = {(c[0] + dx, c[1] + dz) for c in s.taken for dx in (-1, 0, 1) for dz in (-1, 0, 1)}
        for c in sorted(s.h, key=lambda c: hsh(seed, c[0], c[1], 112)):
            if c in near and c not in s.road and c not in s.arena and c not in s.reserved and c not in s.taken and hsh(seed, c[0], c[1], 115) % 100 < 25:
                place_fam(s, seed, pick_fam(dr["ground"], hsh(seed, c[0], c[1], 116)), c, hsh(seed, c[0], c[1], 117) % 4, 112)
        return
    # A stair square's land rises with its road, so no step closes it: its frame is planted solid.
    if s.modifier == "stair":
        for c in sorted(c for c in s.rim if c in s.h and c not in s.road and c not in s.reserved and c not in s.taken and dist.get(c, 0) >= 1):
            fams = dr["trees"] if (c[0] + c[1]) % 2 == 0 else dr["bush"]
            place_fam(s, seed, pick_fam(fams, hsh(seed, c[0], c[1], 106)), c, hsh(seed, c[0], c[1], 107) % 4, 105, True)
    # Trees pack the high land.
    spacing = 2
    spots = sorted((c for c in high if c not in s.taken), key=lambda c: hsh(seed, c[0], c[1], 105))
    done = []
    for c in spots:
        if any(max(abs(c[0] - o[0]), abs(c[1] - o[1])) < spacing for o in done):
            continue
        if place_fam(s, seed, pick_fam(dr["trees"], hsh(seed, c[0], c[1], 106)), c, hsh(seed, c[0], c[1], 107) % 4, 105):
            done.append(c)
    # Bushes on what is left up there, and stepping down at the foot of it.
    foot = [c for c in reach if c not in s.road and c not in s.arena and c not in s.reserved and c not in s.taken and dist.get(c, 0) >= 2
            and any((c[0] + dx, c[1] + dz) in s.h and (c[0] + dx, c[1] + dz) not in reach for dx, dz in DIRS.values())]
    for c in sorted([c for c in high if c not in s.taken] + foot, key=lambda c: hsh(seed, c[0], c[1], 108)):
        # Nothing planted may wall off the room to fight.
        if hsh(seed, c[0], c[1], 109) % 100 < 45 and (c not in reach or walk_share(s) > s.target):
            place_fam(s, seed, pick_fam(dr["bush"], hsh(seed, c[0], c[1], 110)), c, hsh(seed, c[0], c[1], 111) % 4, 108)
    glades(s, seed, reach, dist)
    # Ground cover beside trees, walls and props; reeds at the water.
    near = {(c[0] + dx, c[1] + dz) for c in s.taken for dx in (-1, 0, 1) for dz in (-1, 0, 1)}
    for c in sorted(s.h, key=lambda c: hsh(seed, c[0], c[1], 112)):
        if c in s.road or c in s.arena or c in s.reserved or c in s.taken:
            continue
        wet = any((c[0] + dx, c[1] + dz) in s.water and (c[0] + dx, c[1] + dz) not in s.h for dx, dz in DIRS.values())
        if wet and hsh(seed, c[0], c[1], 113) % 100 < 60:
            place_fam(s, seed, "reeds", c, hsh(seed, c[0], c[1], 114) % 4, 112)
        elif c in near and hsh(seed, c[0], c[1], 115) % 100 < 42:
            place_fam(s, seed, pick_fam(dr["ground"], hsh(seed, c[0], c[1], 116)), c, hsh(seed, c[0], c[1], 117) % 4, 112)


def glades(s, seed, reach, dist):
    """Open ground is not bare ground: a few islands with a tree or a rock (cover in a fight) and plants gathered round them, far apart, none in
    the arena or on the road. Bigger scenes get more of them, the space between stays clear."""
    dr = DRESS[s.region]
    spots = sorted((c for c in reach if dist.get(c, 0) >= 3 and c not in s.arena and c not in s.taken and c not in s.reserved and c not in s.story),
                   key=lambda c: hsh(seed, c[0], c[1], 131))
    done = []
    for c in spots:
        if len(done) >= s.w * s.d // 110 or walk_share(s) <= s.target - 0.05:
            break
        if any(abs(c[0] - o[0]) + abs(c[1] - o[1]) < 7 for o in done):
            continue
        tree = hsh(seed, c[0], c[1], 132) % 3 != 0
        if tree:
            fam = pick_fam(dr["trees"], hsh(seed, c[0], c[1], 133))
        else:
            fam = dr["rock"][hsh(seed, c[0], c[1], 134) % len(dr["rock"])]
            fam = "rock_round" if fam in ("cliff_face", "rock_cliff", "cliff_dirt") else fam
        if not place_fam(s, seed, fam, c, hsh(seed, c[0], c[1], 135) % 4, 131):
            continue
        done.append(c)
        n = (c[0] + 1, c[1])
        if n in reach and n not in s.road and n not in s.reserved and n not in s.arena:
            place_fam(s, seed, pick_fam(dr["bush"], hsh(seed, c[0], c[1], 136)), n, 0, 132)


def run_line(s, seed, cells, yaw, fam="castle_wall", salt=61):
    """Wall sections end to end along `cells` (centres 3 apart where they fit), so a wall reads as a wall."""
    k = 1
    while k < len(cells) - 1:
        if place_fam(s, seed, fam, cells[k], yaw, salt + k, True):
            k += 3
        else:
            k += 1


def enclose(s, seed):
    """The ward's curtain wall on the scene's edge, towers at the corners. Path squares flank their exits with towers; a room has a lane at
    every possible exit and closes the unused ones at run time (Regions.LOOK closed), so towers there would stand in a row with no wall."""
    last_x, last_z = s.w - 1, s.d - 1
    for c in ((1, 1), (last_x - 1, 1), (1, last_z - 1), (last_x - 1, last_z - 1)):
        place_fam(s, seed, "wall_tower", c, 0, 5, True)
    for strip in s.exits.values() if s.kind != "room" else []:
        xs, zs = [c[0] for c in strip], [c[1] for c in strip]
        if len(set(zs)) == 1:
            z = 1 if zs[0] == 0 else zs[0] - 1
            spots = [(min(xs) - 2, z), (max(xs) + 2, z)]
        else:
            x = 1 if xs[0] == 0 else xs[0] - 1
            spots = [(x, min(zs) - 2), (x, max(zs) + 2)]
        for c in spots:
            place_fam(s, seed, "wall_tower", c, 0, 6, True)
    run_line(s, seed, [(x, 0) for x in range(2, last_x - 1)], 0)
    run_line(s, seed, [(x, last_z) for x in range(2, last_x - 1)], 0, salt=62)
    run_line(s, seed, [(0, z) for z in range(2, last_z - 1)], 1, salt=63)
    run_line(s, seed, [(last_x, z) for z in range(2, last_z - 1)], 1, salt=64)


def gate_wall(s, seed):
    """An inner wall across the north leg, with an arch the road must run through."""
    mid = s.exits["N0"][1]
    z = max(4, s.d // 4)
    gate = (mid[0], z)
    s.blocked |= {(mid[0] - 1, z), (mid[0] + 1, z)}
    s.taken |= {gate, (mid[0] - 1, z), (mid[0] + 1, z)}
    s.gate_cell = gate
    s.props.append(("res://scenes/explore/props/syn_castle_arch.tscn", gate, 0, "GateArch"))
    s.road.add(gate)
    run_line(s, seed, [(x, z) for x in range(mid[0] - 2, 0, -1)], 0, salt=66)
    run_line(s, seed, [(x, z) for x in range(mid[0] + 2, s.w - 1)], 0, salt=67)


def ward_life(s, seed):
    """A castle scene's corners and long sides: what keeps a garrison alive, each against the curtain wall, none in the arena. A lot goes down
    only when its main piece fits, so no hay stands without its stables; a lot that does not fit gives way to the next."""
    def stables(p):
        if not p.put("stables", 0, 0):
            return False
        p.put("hay_pile", 2, 4)
        p.put("hay_cart", -3, 4)
        return True

    def forge(p):
        if not p.put("blacksmith", 0, 0):
            return False
        p.put("anvil", 2, 4)
        p.put("barrel_stack", -3, 4)
        return True

    def tents(p):
        if not p.put("tent_open", 0, 0):
            return False
        p.put("tent_open", -3, 0)
        p.put("tent_open", 3, 0)
        p.put("firepit", 0, 3)
        p.put("weapon_rack", 3, 3)
        return True

    def stores(p):
        if not p.put("cart", 0, 3, 1):
            return False
        p.line("barrel_stack", (-3, -1), (3, -1), 2)
        p.line("crate_stack", (-3, 1), (3, 1), 2)
        return True

    def garden(p):
        if not p.put("well", 0, 0):
            return False
        p.fence("hedge", -3, -2, 3, 2, 3, (0, 2))
        p.put("tree_thin", -2, 0)
        p.put("tree_round", 2, -1)
        return True

    lots = [stables, forge, tents, stores, garden]
    turn = hsh(seed, 121)
    m = 7 if s.kind == "room" else 5
    w, d = s.w - 1, s.d - 1
    # (spot, its front's turn): towards the middle of the scene.
    spots = [((m, m), 0), ((w - m, m), 0), ((w - m, d - m), 2), ((m, d - m), 2)]
    if s.w >= 23:
        spots += [((m, d // 2), 3), ((w - m, d // 2), 1)]
    s.keep_arena = True
    for i, (q, rot) in enumerate(spots):
        if q in s.taken:
            continue
        for k in range(len(lots)):
            turn += 1
            if lots[turn % len(lots)](Stamp(s, seed, q, rot, bool(hsh(seed, i, 122) % 2))):
                break
    s.keep_arena = False


def tidy_land(s):
    """Hand-made land has no accidents: a lone tile standing up or sunk among its neighbours, or a small pit nobody can reach, is smoothed away."""
    locked = s.road | s.reserved | s.taken | s.arena
    for c in sorted(s.h):
        if c in locked:
            continue
        around = [s.h[n] for n in ((c[0] + dx, c[1] + dz) for dx, dz in DIRS.values()) if n in s.h]
        for v in set(around):
            if v != s.h[c] and around.count(v) >= 3 and s.h[c] not in around:
                s.h[c] = v
                break
    reach = reachable_from_exits(s)
    seen = set()
    for c in sorted(s.h):
        if c in seen or c in reach or c in locked:
            continue
        group, edge, q, wet = {c}, set(), deque([c]), False
        while q:
            a = q.popleft()
            for dx, dz in DIRS.values():
                n = (a[0] + dx, a[1] + dz)
                if n not in s.h:
                    wet = wet or s.inside(n)
                elif s.h[n] != s.h[c]:
                    edge.add(s.h[n])
                elif n not in group:
                    group.add(n)
                    q.append(n)
        seen |= group
        if not wet and len(group) <= 10 and edge and min(edge) > s.h[c] and not group & locked:
            for a in group:
                s.h[a] = min(edge)


# --- Builders --------------------------------------------------------------------------------------------------------------

STORY_TURN = {}
SHARES = {}
OUTLIERS = []


def next_story(region, modifier):
    """A region's stories take turns, so neighbouring scenes differ. A bridge square is a river story."""
    table = CASTLE_STORIES if region == "castle" else STORIES[region]
    k = region + modifier
    n = STORY_TURN.get(k, 0)
    STORY_TURN[k] = n + 1
    return table[n % len(table)], n


def compose(s, seed, form, hero, anchor, rot, flip, mood, titles, fight, stair=False, people=(), spread=1.0):
    """The recipe of rules 4, in order."""
    s.mood = mood
    s.title = titles[(s.variant + hsh(s.region)) % len(titles)]
    s.water, s.arena, s.road_to, s.yard_r, s.arena_c, s.gate_cell = set(), set(), [], 2, None, None
    for name in s.exits:
        s.reserved |= set(s.exits[name]) | set(s.entries[name])
    shape_land(s, seed, form, stair)
    for c in s.reserved:
        s.h[c] = BASE
        s.water.discard(c)
    s.taken, s.placed, s.cluster_at = set(), [], []
    if s.region == "castle":
        enclose(s, seed)
        if s.modifier == "gate":
            gate_wall(s, seed)
    p = Stamp(s, seed, anchor, rot, flip, spread)
    hero(p)
    if s.name.rsplit("_", 1)[0] in ("castle_gate", "barbican"):
        s.landmark_row = p.at(0, -1)[1] if rot % 2 == 0 else s.d // 2
        run_line(s, seed, [(x, s.landmark_row) for x in range(1, s.w - 1)], 0, salt=65)
    if s.region == "castle":
        ward_life(s, seed)
    if not s.road_to:
        p.yard(0, 3, 1)
    if not lay_roads(s, seed, stair):
        return False
    for c in s.arena:
        if c in s.h and c not in s.taken and c not in s.road and c not in s.reserved:
            s.h[c] = BASE
            s.water.discard(c)
    carve_water(s)
    if not all(reachable_from_exits(s) >= set(strip) for strip in s.exits.values()):
        return False
    target = WALKABLE["fight" if fight or s.name.rsplit("_", 1)[0] in GROWN_ROOMS else "road" if s.kind == "path" else "safe"]
    s.target = target
    if s.region != "castle":
        open_ground(s, target - 0.05)
    raise_knolls(s, seed, target)
    # Smoothing must not open a way up the frame: a raised pit can become the step that lets units climb it.
    before, share = dict(s.h), walk_share(s)
    tidy_land(s)
    if walk_share(s) > share + 0.02:
        s.h = before
    s.landmark = (anchor[0], anchor[1], [(0, 0)])
    place_markers(s, seed, fight)
    s.reserved |= set(s.player) | {c for c, _ in s.enemy} | set(s.rivals) | set(s.slots)
    place_interactables(s, list(people), seed)
    s.reserved |= {c for _, c in s.interact}
    plant(s, seed)
    ok = not check(s)
    if ok:
        s.share = walk_share(s)
    return ok


def build_path(region, shape, modifier, n):
    size = [21, 23, 27][n % 3]     # twice the area of a 15 / 17 / 19 story: the frame and the story keep their size, the rest is room to fight
    (story, hero, mood, titles), turn = next_story(region, modifier)
    last = None
    for attempt in range(8):
        seed = hsh(region, shape, modifier, n, attempt)
        s = Scene("%s_%s_%d" % (shape, modifier, n + 1), size, size, region, "path", shape, modifier)
        s.variant = n
        c = size // 2
        for side in PATH_SHAPES[shape]:
            strip = side_cells(s, side, c)
            s.exits[side + "0"] = strip
            s.entries[side + "0"] = entry_cells(strip, side)
        # The story stands in a corner the exits leave free; the road bends past it.
        free = [q for q, sides in enumerate([("N", "W"), ("N", "E"), ("S", "E"), ("S", "W")])
                if not all(x in PATH_SHAPES[shape] for x in sides)] or [0, 1, 2, 3]
        q = free[hsh(seed, 5) % len(free)]
        off = max(1, size // 8)
        anchor = (c + (off if q in (1, 2) else -off), c + (off if q in (2, 3) else -off))
        # Its front faces the middle of the scene.
        rot = {0: 0, 1: 0, 2: 2, 3: 2}[q] if region != "castle" else 0
        form = "river" if modifier == "bridge" else DRESS[region]["forms"][(turn + attempt) % len(DRESS[region]["forms"])]
        if modifier == "stair" or region == "castle":
            form = "flat"
        if attempt >= 6:
            form = "flat"
        if region == "castle":
            anchor = (c, c)
        s.theme = story
        if compose(s, seed, form, hero, anchor, rot, bool(hsh(seed, 6) % 2), mood, titles, False, modifier == "stair"):
            return s
        last = s
    return last


def build_room(region, node_type, table, n, kind="room"):
    _landmarks, base, fight, people = table[node_type]
    hero, mood, titles = ROOM_STORIES[node_type]
    spread = ROOM_GROW if node_type in GROWN_ROOMS else 1.0
    size = int(round(base * spread))
    size += size % 2 == 0
    last = None
    forms = DRESS[region]["forms"]
    for attempt in range(8):
        seed = hsh(region, node_type, n, attempt)
        s = Scene("%s_%d" % (node_type, n + 1), size, size, region, kind, "room", "none")
        s.variant = n
        c = size // 2
        quarter = [size // 4, size // 2, size - 1 - size // 4]
        for side in SIDES:
            order = quarter if side in ("N", "E") else list(reversed(quarter))
            for slot, k in enumerate(order):
                strip = side_cells(s, side, k)
                name = "%s%d" % (side, slot)
                s.exits[name] = strip
                s.entries[name] = entry_cells(strip, side)
        form = "flat" if attempt >= 6 or region == "castle" else [f for f in forms if f != "river"][(n + attempt) % len([f for f in forms if f != "river"])]
        rot = 0 if region == "castle" else hsh(seed, 7) % 4
        s.theme = node_type
        if compose(s, seed, form, hero, (c, c), rot, bool(hsh(seed, 8) % 2), mood, titles, fight, False, people, spread):
            return s
        last = s
    return last


HILL_SHRINE = (rm_hill_shrine, "dusk", ["The Hill Shrine", "The Pilgrims' Stair", "Braziers on the Hill"])
HILL_SHRINE_REGION = "ruined_hill"   # written as room/ruined_hill/miniboss_3.tscn: scene_picker.gd finds it by file name, nothing to register


def build_hill_shrine(n=2):
    """A third miniboss room for the ruined hill, built to the same recipe as the others (rules 4): a story of terraces, a gully with a bridge, a fight at the foot."""
    region, node_type = HILL_SHRINE_REGION, "miniboss"
    _landmarks, base, fight, people = ROOMS[node_type]
    hero, mood, titles = HILL_SHRINE
    size = int(round(base * ROOM_GROW))
    size += size % 2 == 0
    last = None
    for attempt in range(8):
        seed = hsh(region, "hill_shrine", n, attempt)
        s = Scene("%s_%d" % (node_type, n + 1), size, size, region, "room", "room", "none")
        s.variant = n
        c = size // 2
        quarter = [size // 4, size // 2, size - 1 - size // 4]
        for side in SIDES:
            order = quarter if side in ("N", "E") else list(reversed(quarter))
            for slot, k in enumerate(order):
                strip = side_cells(s, side, k)
                name = "%s%d" % (side, slot)
                s.exits[name] = strip
                s.entries[name] = entry_cells(strip, side)
        s.theme = "hill_shrine"
        # The story faces south, with its terraces behind it; a failed attempt mirrors it.
        if compose(s, seed, "flat", hero, (c, c), 0, attempt % 2 == 1, mood, titles, fight, False, people, ROOM_GROW):
            return s
        last = s
    return last


# --- Writing -------------------------------------------------------------------------------------------------------------

def xform(cell, level, yaw_steps=0):
    cs = [1, 0, -1, 0][yaw_steps % 4]
    sn = [0, 1, 0, -1][yaw_steps % 4]
    return "Transform3D(%d, 0, %d, 0, 1, 0, %d, 0, %d, %d, %s, %d)" % (cs, -sn, sn, cs, cell[0], repr(level * STEP), cell[1])


def is_hand_edited(path):
    # The whole file: a scene's root metadata follows its ext_resource list, which runs past the first few kilobytes.
    if not os.path.exists(path):
        return False
    with open(path, encoding="utf-8") as f:
        return "metadata/hand_edited = true" in f.read()


# Trees at the big scale (owner 2027-01-01: c_gs_appletree is the tree scale, small trees packed together read as filler, and
# no tree on the map's outermost row): small pines become one big pine per 5 x 5 block, small broadleaf trees one big oak per
# 4 x 4, the rest of each stand ferns, so a wood stays full but reads as a few big trees.
BIG_TREES = {"cliff_pine": ("c_gs_pine", 5), "c_tree_young": ("c_gs_oak", 4), "c_tree_broad": ("c_gs_oak", 4),
             "c_tree_tall": ("c_gs_oak", 4), "c_vb_fruittree": ("c_gs_appletree", 4),
             "c_tree_broad_top20": ("c_gs_oak", 4), "c_tree_tall_top22": ("c_gs_oak", 4)}
TREE_RES = re.compile(r"res://scenes/explore/props/map_(%s|c_gs_pine|c_gs_oak|c_gs_appletree|cypress|c_tree_dead|c_tree_willow)_"
                      r"(\d+|at\d+_\d+|top\d+)\.tscn$" % "|".join(BIG_TREES))


def _prop_like(model, small, level):
    """The prop scene of `model` at the small tree's level, written beside it from the small one if missing."""
    name = "map_%s_%s" % (model, level)
    path = os.path.join(ROOT, "scenes", "explore", "props", name + ".tscn")
    if not os.path.exists(path):
        with open(os.path.join(ROOT, "scenes", "explore", "props", "map_%s_%s.tscn" % (small, level)), encoding="utf-8") as f:
            text = f.read()
        text = text.replace("/%s.gltf" % small, "/%s.gltf" % model)
        text = re.sub(r'\[node name="[^"]+"', '[node name="%s"' % "".join(w.capitalize() for w in name.split("_")), text, 1)
        with open(path, "w", encoding="utf-8", newline="\n") as f:
            f.write(text)
    return "res://scenes/explore/props/%s.tscn" % name


HIVES = re.compile(r"map_c_(gs_|vb_)?hives_")


def big_trees(s):
    w = getattr(s, "w", 0) - 1
    d = getattr(s, "d", getattr(s, "w", 0)) - 1
    edge = lambda c: c[0] <= 0 or c[1] <= 0 or c[0] >= w or c[1] >= d
    keep = {}
    for i, (res, c, yaw, name) in enumerate(s.props):
        m = TREE_RES.match(res)
        if m and m.group(1) in BIG_TREES and not edge(c):
            big, step = BIG_TREES[m.group(1)]
            keep.setdefault((big, c[0] // step, c[1] // step), i)
    kept = set(keep.values())
    out = []
    for i, (res, c, yaw, name) in enumerate(s.props):
        m = TREE_RES.match(res)
        if m and (edge(c) or m.group(1) in BIG_TREES):
            small, level = m.group(1), m.group(2)
            if i in kept:
                res = _prop_like(BIG_TREES[small][0], small, level)
            else:
                res = _prop_like("c_fern", small, level)
        out.append((res, c, yaw, name))
    s.props = out


def mark_lanes(path):
    """A room's lane marks (where its edge may open, docs/decisions/exploration/2026-12-22-room-lanes.md) are worked out by
    Godot from the built ground, so a rewrite drops them: mark them again at once, or the world finds no scene for a room with
    two or three neighbours on one side (explore_test world, 2027-01-01). NO_LANES=1 skips it; no Godot found: a warning."""
    rel = os.path.relpath(path, os.path.join(ROOT, "scenes", "explore")).replace(os.sep, "/")
    if not rel.startswith("room/") or os.environ.get("NO_LANES") == "1":
        return
    import glob, shutil, subprocess
    exe = next((g for g in (os.environ.get("GODOT"), shutil.which("godot"), *glob.glob("D:/Programs/Godot/Godot_*_console.exe"))
                if g and os.path.exists(g)), None)
    if not exe:
        print("lanes NOT marked (no Godot; set GODOT): %s" % rel)
        return
    env = dict(os.environ, ROOMS=rel, WRITE="1")
    for _ in range(3):                                   # shortcut: the first save after a rewrite can leave the marks out (cause not found); retry until they are in
        out = subprocess.run([exe, "--headless", "--path", ROOT, "-s", "res://scripts/tools/mark_lanes.gd"], env=env,
                             capture_output=True, text=True, timeout=300).stdout
        with open(path, encoding="utf-8") as f:
            if "metadata/lanes = " in f.read():
                print(next((l for l in out.splitlines() if l.startswith("LANES ")), "lanes marked: " + rel))
                return
    print("lanes NOT marked: %s" % rel)


def write_scene(s, path):
    if is_hand_edited(path):
        print("skip (hand edited): %s" % os.path.relpath(path, ROOT))
        return False
    s.props = [p for p in s.props if not HIVES.search(p[0])]          # owner: beehives read as non-medieval, never placed
    big_trees(s)
    ext = {"res://data/maps/tile_library.tres": ("MeshLibrary", "1_lib")}
    def ext_id(res):
        if res not in ext:
            ext[res] = ("PackedScene", "%d_s" % (len(ext) + 1))
        return ext[res][1]
    body = []
    root = "".join(p.capitalize() for p in s.name.split("_"))
    body.append('[node name="%s" type="Node3D"]' % root)
    body.append('metadata/location_kind = "%s"' % s.kind)
    if getattr(s, "streets", False):
        body.append("metadata/streets = true")
    body.append('metadata/shape = "%s"' % s.shape)
    body.append('metadata/modifier = "%s"' % s.modifier)
    body.append('metadata/region = "%s"' % s.region)
    body.append('metadata/theme = "%s"' % s.theme)
    body.append('metadata/title = "%s"' % s.title.replace('"', "'"))
    body.append('metadata/mood = "%s"' % s.mood)
    body.append("metadata/hand_edited = false")
    # The road, for the ground paint (scripts/explore/ground_paint.gd).
    body.append("metadata/road = PackedVector2Array(%s)" % ", ".join("%d, %d" % c for c in sorted(s.road)))
    body.append("")
    cells = []
    for z in range(s.d):
        for x in range(s.w):
            v = s.h.get((x, z))
            if v is None:
                continue
            cells += [x, z, 4 if v == WALL else v if v < 4 else v + 1]   # GridMap item 4 is the wall
    for (x, z), v in sorted(getattr(s, "decks", {}).items()):   # layer y = 1: the first int is x | y << 16
        cells += [x + 65536, z, v if v < 4 else v + 1]
    for name in ("grass", "dry", "stone"):   # ground surfaces that differ from the region's (ground paint, auto tiles)
        at = sorted(c for c, v in getattr(s, "surfaces", {}).items() if v == name)
        if at:
            body.insert(len(body) - 1, "metadata/surface_%s = PackedVector2Array(%s)" % (name, ", ".join("%d, %d" % c for c in at)))
    if getattr(s, "bare", None):
        body.insert(len(body) - 1, "metadata/bare = PackedVector2Array(%s)" % ", ".join("%d, %d" % ((c[0], c[1])) for c in sorted(s.bare)))
    body.append('[node name="Tiles" type="GridMap" parent="."]')
    body.append('mesh_library = ExtResource("1_lib")')
    body.append("cell_size = Vector3(1, 1, 1)\ncell_center_x = false\ncell_center_y = false\ncell_center_z = false")
    body.append('data = {\n"cells": PackedInt32Array(%s)\n}' % ", ".join(str(v) for v in cells))
    body.append("")

    def group(name, markers, parent="."):
        body.append('[node name="%s" type="Node3D" parent="%s"]' % (name, parent))
        for mname, c, meta in markers:
            body.append('[node name="%s" type="Marker3D" parent="%s"]' % (mname, name if parent == "." else parent + "/" + name))
            body.append("transform = %s" % xform(c, s.level(c)))
            for k, v in meta.items():
                body.append('metadata/%s = "%s"' % (k, v))
    if getattr(s, "ladders", None):
        body.append('[node name="Ladders" type="Node3D" parent="."]')
        for i, (a, b) in enumerate(s.ladders):   # a deck cell is (x + 1000, z)
            body.append('[node name="L%d" type="Node3D" parent="Ladders"]' % i)
            body.append("metadata/from = Vector2i(%d, %d)\nmetadata/to = Vector2i(%d, %d)" % (a + b))
    group("PlayerStarts", [("P%d" % (i + 1), c, {}) for i, c in enumerate(s.player)])
    group("EnemyStarts", [("E%d" % (i + 1), c, {"group": g}) for i, (c, g) in enumerate(s.enemy)])
    body.append('[node name="Exits" type="Node3D" parent="."]')
    for name in sorted(s.exits):
        group(name, [("C%d" % i, c, {}) for i, c in enumerate(s.exits[name])], "Exits")
    body.append('[node name="Entries" type="Node3D" parent="."]')
    for name in sorted(s.entries):
        group(name, [("C%d" % i, c, {}) for i, c in enumerate(s.entries[name])], "Entries")
    body.append('[node name="Deploy" type="Node3D" parent="."]')
    body.append('[node name="Interact" type="Node3D" parent="."]')
    for i, c in enumerate(s.slots):
        body.append('[node name="Slot%d" type="Marker3D" parent="Interact"]' % i)
        body.append("transform = %s" % xform(c, s.level(c)))
    used = set()
    for i, (k, c) in enumerate(s.interact):
        rid = ext_id("res://scenes/explore/props/%s.tscn" % k)
        name = base = "".join(p.capitalize() for p in k.split("_"))
        n = len(used)
        while name in used:   # sibling names must differ; numbered as the scene editor does (scene_doc.gd _unique)
            name, n = "%s%d" % (base, n), n + 1
        used.add(name)
        body.append('[node name="%s" parent="Interact" instance=ExtResource("%s")]' % (name, rid))
        body.append("transform = %s" % xform(c, s.level(c), 2))
    group("RivalSpots", [("R%d" % (i + 1), c, {}) for i, c in enumerate(s.rivals)])
    for res, c, yaw, name in s.props:
        rid = ext_id(res)
        body.append('[node name="%s" parent="." instance=ExtResource("%s")]' % (name, rid))
        body.append("transform = %s" % xform(c, s.level(c), yaw))
    head = ["[gd_scene load_steps=%d format=3]" % (len(ext) + 1)]
    for res, (typ, rid) in ext.items():
        head.append('[ext_resource type="%s" path="%s" id="%s"]' % (typ, res, rid))
    os.makedirs(os.path.dirname(path), exist_ok=True)
    # A running editor or virus scanner can hold a scene for a moment on Windows.
    for attempt in range(6):
        try:
            with open(path, "w", encoding="utf-8", newline="\n") as f:
                f.write("\n".join(head) + "\n" + "\n".join(body) + "\n")
            break
        except OSError:
            if attempt == 5:
                raise
            time.sleep(1.0)
    mark_lanes(path)
    return True


def write_prop(path, script, name, props):
    if is_hand_edited(path):
        print("skip (hand edited): %s" % os.path.relpath(path, ROOT))
        return
    lines = ["[gd_scene load_steps=2 format=3]", '[ext_resource type="Script" path="%s" id="1_s"]' % script,
             '[node name="%s" type="Node3D"]' % name, 'script = ExtResource("1_s")']
    lines += ["%s = %s" % (k, v) for k, v in props]
    lines.append("metadata/hand_edited = false")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines) + "\n")


def vec_array(cells):
    return "Array[Vector2i]([%s])" % ", ".join("Vector2i(%d, %d)" % c for c in cells)


def make_props():
    d = os.path.join(OUT, "props")
    import json
    known = set()
    models = synty_models()
    for k, (_fam, kind, cells, pieces) in KITS.items():
        known.add("syn_%s.tscn" % k)
        rows = [[models[p[0]]["model"], models[p[0]]["surfaces"], models[p[0]]["atlas"], p[1], p[2], p[3], p[4]] for p in pieces]
        write_prop(os.path.join(d, "syn_%s.tscn" % k), "res://scripts/explore/synty_prop.gd", "".join(p.capitalize() for p in k.split("_")),
                   [("kind", kind), ("footprint", vec_array(cells)), ("pieces", json.dumps(rows)), ("piece_scale", repr(KIT_SCALE))])
    for k, m in sorted(models.items()):
        if k.startswith("kn_"):
            continue
        known.add("syn_%s.tscn" % k)
        write_prop(os.path.join(d, "syn_%s.tscn" % k), "res://scripts/explore/synty_prop.gd", "".join(p.capitalize() for p in k.split("_")),
                   [("kind", BLOCK_KIND[m["block"]]), ("footprint", vec_array(FOOTPRINT["syn_" + k])), ("model", '"%s"' % m["model"]),
                    ("height", repr(HEIGHT["syn_" + k])), ("surfaces", json.dumps(m["surfaces"])), ("fallback_texture", '"%s"' % m["atlas"])])
    if os.path.isdir(d):
        for fn in os.listdir(d):
            if fn.startswith("syn_") and fn.endswith(".tscn") and fn not in known:
                os.remove(os.path.join(d, fn))
    for k, (kind, one_shot, fp) in INTERACTABLES.items():
        write_prop(os.path.join(d, "%s.tscn" % k), "res://scripts/explore/interactable.gd", "".join(x.capitalize() for x in k.split("_")),
                   [("kind", kind), ("footprint", vec_array(fp)), ("interact_kind", '&"%s"' % k), ("one_shot", "true" if one_shot else "false")])
    print("props: %d of your models, %d interactable" % (len(MODEL_KINDS), len(INTERACTABLES)))


def emit(s, path, stats):
    OUTLIERS.append((round(getattr(s, "share", 1.0), 2), s.region, s.name))
    SHARES.setdefault(("castle" if s.region == "castle" else "fight" if s.name.rsplit("_", 1)[0] in FIGHT_ROOMS else s.kind), []).append(getattr(s, "share", 1.0))
    errs = check(s)
    if errs:
        stats["failed"] += 1
        print("FAIL %s: %s" % (os.path.relpath(path, ROOT), "; ".join(errs[:4])))
        return
    if write_scene(s, path):
        stats["written"] += 1


def check_regions():
    """Every family a cluster or a room names exists, and every theme has its function."""
    bad = 0
    fams = set(FAMILIES)
    for name, kinds in CLUSTERS.items():
        for fam in kinds:
            if fam not in fams:
                print("FAIL cluster %s: no family %s" % (name, fam))
                bad += 1
    for table in (ROOMS, CASTLE_ROOMS):
        for name, row_ in table.items():
            for fam in row_[0]:
                if fam not in fams:
                    print("FAIL room %s: no family %s" % (name, fam))
                    bad += 1
    return bad


STAMPS_OUT = os.path.join(ROOT, "data", "explore", "stamps", "stories.json")


def export_stamps():
    """Every story layout (st_*, rm_*, cs_*) as data for the scene editor (scripts/tools/scene_editor/): run on an empty level board, unturned,
    and recorded relative to its centre. Props {scene, x, z, yaw (degrees)}; pad = the cells the story levels."""
    import json
    sets = []
    for region, rows in STORIES.items():
        for name, fn, _mood, titles in rows:
            sets.append(("Road stories", region, name, fn, titles[0]))
    for name, (fn, _mood, titles) in ROOM_STORIES.items():
        sets.append(("Room stories", "", name, fn, titles[0]))
    sets.append(("Room stories", "", "hill_shrine", HILL_SHRINE[0], HILL_SHRINE[2][0]))
    for name, fn, _mood, titles in CASTLE_STORIES:
        sets.append(("Castle stories", "castle", name, fn, titles[0]))
    out = []
    for group, region, name, fn, title in sets:
        s = Scene("stamp", 61, 61, region or "stamp", "path", "stamp", "none")
        for z in range(s.d):
            for x in range(s.w):
                s.h[(x, z)] = BASE
        s.planting = True   # no clearance to a road: there is none
        c = (30, 30)
        fn(Stamp(s, hsh(name), c))
        out.append({"name": name, "group": group, "region": region, "title": title,
                    "props": [{"scene": res, "x": cell[0] - c[0], "z": cell[1] - c[1], "yaw": (yaw % 4) * 90} for res, cell, yaw, _n in s.props],
                    "pad": sorted([cell[0] - c[0], cell[1] - c[1]] for cell in s.story)})
    os.makedirs(os.path.dirname(STAMPS_OUT), exist_ok=True)
    with open(STAMPS_OUT, "w", encoding="utf-8", newline="\n") as f:
        json.dump({"stamps": out}, f, indent=1)
    print("stamps: %d stories -> %s" % (len(out), os.path.relpath(STAMPS_OUT, ROOT)))


def main():
    if check_regions():
        return 1
    only = os.environ.get("ONLY", "")
    if only == "stamps":
        export_stamps()
        return 0
    stats = {"written": 0, "failed": 0}
    if only in ("", "props"):
        make_props()
    if only in ("", "path"):
        for region in LAND_REGIONS + ["castle"]:
            for shape in PATH_SHAPES:
                for n in range(VARIANTS):
                    emit(build_path(region, shape, "none", n), os.path.join(OUT, "path", region, "%s_none_%d.tscn" % (shape, n + 1)), stats)
            for shape in ("straight", "turn"):
                for n in range(VARIANTS):
                    emit(build_path(region, shape, "stair", n), os.path.join(OUT, "path", region, "%s_stair_%d.tscn" % (shape, n + 1)), stats)
                    if region in BRIDGE_REGIONS:
                        emit(build_path(region, shape, "bridge", n), os.path.join(OUT, "path", region, "%s_bridge_%d.tscn" % (shape, n + 1)), stats)
        for shape in ("straight", "turn"):
            for n in range(VARIANTS):
                emit(build_path("castle", shape, "gate", n), os.path.join(OUT, "path", "castle", "%s_gate_%d.tscn" % (shape, n + 1)), stats)
    if only in ("", "room"):
        for region in LAND_REGIONS:
            for node_type in ROOMS:
                if node_type == "hub" and region != "village_basin":
                    continue
                for n in range(ROOM_VARIANTS):
                    emit(build_room(region, node_type, ROOMS, n), os.path.join(OUT, "room", region, "%s_%d.tscn" % (node_type, n + 1)), stats)
    if only in ("", "room", "shrine"):
        emit(build_hill_shrine(), os.path.join(OUT, "room", HILL_SHRINE_REGION, "miniboss_3.tscn"), stats)
    if only in ("", "castle"):
        for ward in CASTLE_ROOMS:
            for n in range(ROOM_VARIANTS):
                emit(build_room("castle", ward, CASTLE_ROOMS, n), os.path.join(OUT, "castle", "%s_%d.tscn" % (ward, n + 1)), stats)
    print("scenes: %d written, %d failed" % (stats["written"], stats["failed"]))
    if OUTLIERS and os.environ.get("SHARES"):
        print(sorted(OUTLIERS)[:10], sorted(OUTLIERS)[-14:])
    if SHARES:
        for k, v in sorted(SHARES.items()):
            v.sort()
            print("  walkable %-6s min %.2f median %.2f max %.2f (%d scenes)" % (k, v[0], v[len(v) // 2], v[-1], len(v)))
    return 1 if stats["failed"] else 0


if __name__ == "__main__":
    sys.exit(main())
