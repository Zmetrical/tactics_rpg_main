#!/usr/bin/env python3
"""The redesigned maps' showcase scenes, each laid out by hand (docs/superpowers/specs/2026-11-27-map-redesign-design.md).
Run from the project root: python tools/scenes/showcase.py
Writes scenes/explore/showcase/<name>.tscn (seen in the scene preview only; the game picks nothing from that folder) and the
map kit's prop scenes, scenes/explore/props/map_*.tscn. A scene marked hand_edited is left alone, as in make_scenes.py.
Land is levels 0 to 3 only, and one floor: higher levels, water and decks wait for the engine work.
"""
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
import make_scenes as M   # noqa: E402

PROPS = os.path.join(M.OUT, "props")
OUT = os.path.join(M.OUT, "showcase")
SOLID, SEMI, DECOR = M.SOLID, M.SEMI, M.DECOR


# --- Map kit props: one or more kit models on a footprint ---------------------------------------------------------------------

def box(w, d=1):
    return [(x, z) for z in range(-(d // 2), (d + 1) // 2) for x in range(-(w // 2), (w + 1) // 2)]


def tower(*slices):
    """Slices stacked bottom up, 2 tiles each."""
    return [("tower_round_" + s, 0, i * 2.0, 0) for i, s in enumerate(slices)]


# name: (kind, footprint, [(model, x, y, z) in tiles])
KIT = {
    "tower_spire": (SOLID, box(3, 3), tower("base", "mid", "mid", "mid", "top")),
    "tower_tall": (SOLID, box(3, 3), tower("base", "mid", "top")),
    "tower_broken": (SOLID, box(3, 3), tower("base", "mid", "ruin")),
    "tower_stump": (SOLID, box(3, 3), tower("ruin")),
    "gatehouse": (SOLID, box(7, 3), [("gatehouse", 0, 0, 0)]),
    "arcade": (SOLID, box(3), [("arcade", 0, 0, 0)]),
    "great_arch": (SOLID, [(-1, 0), (1, 0)], [("great_arch", 0, 0, 0)]),   # walked through
    "rose_window": (SOLID, box(3), [("rose_window", 0, 0, 0)]),
    "wall_walk": (SOLID, box(1), [("wall_walk", 0, 0, 0)]),
    "wall_low": (SEMI, box(1), [("broken_wall_low", 0, 0, 0)]),
    "wall_mid": (SOLID, box(1), [("broken_wall_mid", 0, 0, 0)]),
    "wall_high": (SOLID, box(1), [("broken_wall_high", 0, 0, 0)]),
    "rubble": (SEMI, box(1), [("rubble_slope", 0, 0, 0)]),
    "boulders": (SEMI, box(1), [("boulder_pile", 0, 0, 0)]),
    "pine": (SOLID, box(1), [("cliff_pine", 0, 0, 0)]),
    "cypress": (SEMI, box(1), [("cypress", 0, 0, 0)]),
}


def write_kit_props():
    for name, (kind, footprint, parts) in KIT.items():
        s = M.KIT_SCALE
        rows = [["res://art/kit/props/map/%s.gltf" % m, {}, "", x / s, y / s, z / s, 0] for m, x, y, z in parts]
        M.write_prop(os.path.join(PROPS, "map_%s.tscn" % name), "res://scripts/explore/synty_prop.gd",
                     "".join(p.capitalize() for p in name.split("_")),
                     [("kind", kind), ("footprint", M.vec_array(footprint)), ("pieces", json.dumps(rows)), ("piece_scale", repr(s))])


# --- Structures: map shape with a model cut to it ------------------------------------------------------------------------

# name: heights {(dx, dz): level}, decks {(dx, dz): level}, ladders [((dx, dz), (dx, dz))], bare (cells whose block the
# model replaces; heights and decks are added), props [(model, dx, dz)] each anchored on its own tile.
GATEHOUSE = {
    "heights": dict([((x, z), 6) for x in (0, 1, 2, 6, 7, 8) for z in (0, 1, 2)] + [((0, 3 + i), 5 - i) for i in range(4)]),
    "decks": {(x, z): 5 for x in (3, 4, 5) for z in (0, 1)},
    "ladders": [((7, 3), (7, 2))],
    "props": [("s_tower_w", 1, 1), ("s_tower_e", 7, 1), ("s_gate_deck", 4, 0), ("s_gate_stairs", 0, 3), ("s_ladder", 7, 3)],
}
HOUSE = {"heights": {(x, z): 3 for x in (0, 1, 2) for z in (0, 1, 2)}, "decks": {}, "ladders": [], "props": [("s_house", 1, 1)]}

for _name in ("s_tower_w", "s_tower_e", "s_gate_deck", "s_gate_stairs", "s_ladder", "s_house", "m_parapet_n", "m_parapet_s",
              "m_parapet_w", "m_parapet_e", "m_stair_face", "m_crest_tall", "m_crest_mid", "m_crest_low"):
    KIT[_name] = (DECOR, [(0, 0)], [(_name, 0, 0, 0)])
for _name in ("m_window", "m_pier", "m_window_tall"):
    KIT[_name] = (SOLID, [(0, 0)], [(_name, 0, 0, 0)])
KIT["m_gable"] = (SOLID, box(3), [("m_gable", 0, 0, 0)])


def write_structure_prop(name, level):
    """The prop stands on its anchor tile's height; the model's zero is the ground (level 1), so it hangs down by the rest."""
    s = M.KIT_SCALE
    y = -(level - M.BASE) * M.STEP
    rows = [["res://art/kit/props/map/%s.gltf" % name, {}, "", 0.0, y / s, 0.0, 0]]
    M.write_prop(os.path.join(PROPS, "map_%s_%d.tscn" % (name, level)), "res://scripts/explore/synty_prop.gd",
                 "".join(p.capitalize() for p in name.split("_")),
                 [("kind", DECOR), ("footprint", M.vec_array([(0, 0)])), ("pieces", json.dumps(rows)), ("piece_scale", repr(s))])


# Loose ground cover: each variant holds a few plants off the tile's centre, so a run of them never reads as one per tile.
SYNTY = "res://art/explore/synty/"
TUFT = SYNTY + "fantasykingdom/SM_Env_Grass_Tuft_01.fbx"
SHORT = SYNTY + "pnb_meadow_forest/SM_Env_Grass_Short_Clump_01.fbx"
FLOWER = SYNTY + "fantasykingdom/SM_Env_Flowers_01.fbx"
PEBBLES = SYNTY + "pnb_enchanted_forest/SM_Env_Rock_Pebbles_01.fbx"
SCATTER = {   # (model, x, z in piece units: x 0.6 tiles, yaw)
    "a": ((TUFT, -0.45, -0.3, 20), (TUFT, 0.35, 0.45, 200)),
    "b": ((TUFT, 0.5, -0.45, 110),),
    "c": ((SHORT, -0.3, 0.35, 60), (TUFT, 0.4, -0.25, 300)),
    "d": ((FLOWER, 0.25, 0.2, 0), (TUFT, -0.5, -0.45, 150)),
    "e": ((PEBBLES, -0.3, 0.25, 40),),
}


def scatter_cover(s, grass_share=0.16, stone_share=0.05):
    """Grass, flowers and pebbles strewn over the free ground, thicker against walls and rocks. Decor only: nothing blocks."""
    for k, rows in SCATTER.items():
        M.write_prop(os.path.join(PROPS, "map_scatter_%s.tscn" % k), "res://scripts/explore/synty_prop.gd", "Scatter" + k.upper(),
                     [("kind", DECOR), ("footprint", M.vec_array([(0, 0)])),
                      ("pieces", json.dumps([[m, {}, "", x, 0.0, z, yaw] for m, x, z, yaw in rows])), ("piece_scale", "0.6")])
    for c in sorted(s.h):
        if c in s.taken or c in s.road or c in s.bare or c in s.reserved:
            continue
        beside = any((c[0] + dx, c[1] + dz) in s.taken for dx, dz in M.DIRS.values())
        grass = s.surfaces.get(c) == "grass"
        share = (grass_share if grass else stone_share) * (1.8 if beside else 1.0)
        if M.hsh(s.name, "cover", c[0], c[1]) % 1000 >= share * 1000:
            continue
        kind = "abcd"[M.hsh(s.name, "kind", c[0], c[1]) % 4] if grass else "e"
        s.props.append(("res://scenes/explore/props/map_scatter_%s.tscn" % kind, c, M.hsh(s.name, "yaw", c[0], c[1]) % 4, "Scatter%d" % len(s.props)))


def walkable_from_exits(s, jump):
    """Cells (x, z, floor) reached from the first exit on both floors, ladders included."""
    h = {(x, z, 0): v for (x, z), v in s.h.items() if v != M.WALL and (x, z) not in s.blocked}
    h.update({(x, z, 1): v for (x, z), v in s.decks.items()})
    links = {}
    for a, b in s.ladders:
        ca, cb = ((p[0] % 1000, p[1], p[0] // 1000) for p in (a, b))
        links.setdefault(ca, []).append(cb)
        links.setdefault(cb, []).append(ca)
    start = next(iter(s.exits.values()))[0] + (0,)
    seen, todo = {start}, [start]
    while todo:
        c = todo.pop()
        near = [(c[0] + dx, c[1] + dz, f) for dx, dz in M.DIRS.values() for f in (0, 1)]
        for n in [n for n in near if n in h and abs(h[n] - h[c]) <= jump] + links.get(c, []):
            if n in h and n not in seen:
                seen.add(n)
                todo.append(n)
    return seen


# --- A scene by hand --------------------------------------------------------------------------------------------------------

class Map:
    def __init__(self, name, size, region, theme, title, mood):
        s = M.Scene(name, size, size, region, "room", "room", "none")
        s.theme, s.title, s.mood = theme, title, mood
        s.h = {(x, z): M.BASE for x in range(size) for z in range(size)}
        quarter = [size // 4, size // 2, size - 1 - size // 4]
        for side in M.SIDES:
            order = quarter if side in ("N", "E") else list(reversed(quarter))
            for slot, k in enumerate(order):
                strip = M.side_cells(s, side, k)
                s.exits["%s%d" % (side, slot)] = strip
                s.entries["%s%d" % (side, slot)] = M.entry_cells(strip, side)
        for n in s.exits:
            s.reserved |= set(s.exits[n]) | set(s.entries[n])
        s.decks, s.ladders, s.bare, s.surfaces = {}, [], set(), {}
        self.s = s
        self.refused = False

    def structure(self, data, x, z):
        s = self.s
        for (dx, dz), v in data["heights"].items():
            c = (x + dx, z + dz)
            s.h[c] = v
            s.bare.add(c)
            s.taken.add(c)
            s.road.discard(c)
        for (dx, dz), v in data["decks"].items():
            s.decks[(x + dx, z + dz)] = v
            s.bare.add((x + dx + 1000, z + dz))   # the model is the deck: no slab, no ground paint on it
        for a, b in data["ladders"]:   # ground tile to the top it climbs to
            s.ladders.append(((x + a[0], z + a[1]), (x + b[0], z + b[1])))
        for name, dx, dz in data["props"]:
            c = (x + dx, z + dz)
            level = s.h[c]
            write_structure_prop(name, level)
            s.props.append(("res://scenes/explore/props/map_%s_%d.tscn" % (name, level), c, 0, "%s%d" % (name.title().replace("_", ""), len(s.props))))

    def check_floors(self, must=None):
        """Every deck walkable, and every cell of `must` (default: the bare cells) reachable with jump 2."""
        s = self.s
        must = [c for c in (s.bare if must is None else must) if c[0] < 1000 and c in s.h]
        walk, jumped = walkable_from_exits(s, 1), walkable_from_exits(s, 2)
        decks = [(x, z, 1) for x, z in s.decks]
        low = [c for c in decks if c not in walk]
        tall = [c for c in must if c + (0,) not in jumped]
        if low or tall:
            raise ValueError("%s: unreachable deck %s, structure %s" % (s.name, low[:4], tall[:4]))
        print("%s: %d structure cells need jump 2" % (s.name, len([c for c in must if c + (0,) not in walk])))

    def land(self, x0, z0, x1, z1, level):
        """A rectangle of ground at `level`, corners included. Exits and entries stay at the base."""
        for z in range(z0, z1 + 1):
            for x in range(x0, x1 + 1):
                if (x, z) in self.s.h and (x, z) not in self.s.reserved:
                    self.s.h[(x, z)] = level

    def road(self, *points, width=3):
        for (ax, az), (bx, bz) in zip(points, points[1:]):
            n = max(abs(bx - ax), abs(bz - az), 1)
            for k in range(n + 1):
                x, z = round(ax + (bx - ax) * k / n), round(az + (bz - az) * k / n)
                for ox in range(width):
                    for oz in range(width):
                        c = (x + ox - width // 2, z + oz - width // 2)
                        if c in self.s.h and c not in self.s.blocked:
                            self.s.road.add(c)

    def put(self, name, x, z, yaw=0):
        """A map_ prop or a family of the owner's props (first member). Refuses what would overlap or hang off the map."""
        s = self.s
        if name in KIT:
            kind, footprint, _ = KIT[name]
            stem = "map_" + name
        else:
            stem = M.FAMILIES[name][0] if name in M.FAMILIES else name
            stem = stem if stem in M.FOOTPRINT else "syn_" + stem
            kind, footprint = M.MODEL_KINDS[stem], M.FOOTPRINT[stem]
        cells = [(x + ox, z + oz) for ox, oz in M.turned(footprint, yaw)]
        bad = [c for c in cells if c not in s.h or c in s.taken or c in s.reserved]
        if bad:
            print("REFUSED %s %s at %s: cells not free %s" % (s.name, name, (x, z), bad[:4]))
            self.refused = True
            return
        for c in cells:
            s.h[c] = s.h[(x, z)]   # a building's plot is level with its centre
        s.taken |= set(cells)
        if kind != DECOR:
            s.blocked |= set(cells)
            s.road -= set(cells)
        s.props.append(("res://scenes/explore/props/%s.tscn" % stem, (x, z), yaw, "%s%d" % ("".join(p.capitalize() for p in name.split("_")), len(s.props))))

    def dig(self, x0, z0, x1, z1):
        """Cut the ground away: a moat or a drop off the table's edge. Exits and entries stay as causeways."""
        for z in range(z0, z1 + 1):
            for x in range(x0, x1 + 1):
                if (x, z) not in self.s.reserved and (x, z) not in self.s.taken:
                    self.s.h.pop((x, z), None)

    def forest(self, x0, z0, x1, z1, fams):
        """Trees on every other cell: the cells between them are closed in, so the wood is a wall no one walks through."""
        k = 0
        gate = self.s.reserved   # exits and entries: a lane is kept open to each
        for z in range(z0, z1 + 1):
            for x in range(x0, x1 + 1):
                c = (x, z)
                if (x + z) % 2 or c not in self.s.h or c in self.s.taken or c in self.s.reserved:
                    continue
                if any((x + dx, z + dz) in gate for dx in range(-2, 3) for dz in range(-2, 3)):
                    continue
                self.put(fams[k % len(fams)], x, z, k % 4)
                k += 1

    def thin(self):
        """The builder's planting is made for smaller scenes: half its ground cover, and no bush where nobody could reach it anyway."""
        s = self.s
        reach = M.reachable_from_exits(s)
        keep, k = [], 0
        for row in s.props:
            stem = row[0].rsplit("/", 1)[1][:-5]
            cover = M.MODEL_KINDS.get(stem) == DECOR and not stem.startswith("map_")
            hidden = stem.startswith("syn_bush") and all((row[1][0] + dx, row[1][1] + dz) not in reach for dx, dz in M.DIRS.values())
            if cover:
                k += 1
            if hidden or (cover and k % 2):
                s.taken.discard(row[1])
                continue
            keep.append(row)
        s.props = keep

    def finish(self, arena, arena_r=6, planting=True):
        s = self.s
        if self.refused:
            raise SystemExit("%s: fix the refused placements" % s.name)
        s.arena_c = arena
        s.arena = {(arena[0] + x, arena[1] + z) for x in range(-arena_r, arena_r + 1) for z in range(-arena_r, arena_r + 1) if x * x + z * z <= arena_r * arena_r}
        s.target = M.WALKABLE["fight"]
        M.place_markers(s, M.hsh(s.name), True)
        s.reserved |= set(s.player) | {c for c, _ in s.enemy} | set(s.rivals)
        if planting:
            M.plant(s, M.hsh(s.name, "plant"))   # rock faces, trees on the land no one walks, ground cover beside things
            self.thin()
        errs = M.check(s)
        if errs:
            raise ValueError("%s: %s" % (s.name, errs[:6]))
        os.makedirs(OUT, exist_ok=True)
        if M.write_scene(s, os.path.join(OUT, s.name + ".tscn")) is not False:
            print("%s: %dx%d, walkable %.0f%%, %d props" % (s.name, s.w, s.d, 100 * M.walk_share(s), len(s.props)))


# --- Castle keep: "The Keep". A gatehouse keep on a high terrace, a spire behind it, arcaded wings, the fight in the ward. --------

def keep_1():
    m = Map("keep_1", 43, "castle", "keep", "The Keep", "dusk")
    # the keep's terrace, three levels climbing north, and a wall walk ledge down each side of the ward
    m.land(8, 12, 34, 14, 2)
    m.land(8, 3, 34, 11, 3)
    m.land(2, 16, 6, 31, 3)    # the wall walks either side of the ward: artillery up there, no way up
    m.land(36, 16, 40, 31, 3)
    m.road((21, 40), (21, 30), (21, 20), (21, 12))
    m.road((2, 21), (12, 23), (21, 25), (30, 23), (40, 21))
    # the keep
    m.put("gatehouse", 21, 5)
    m.put("tower_spire", 25, 2)
    m.put("tower_tall", 14, 5)
    m.put("tower_tall", 28, 5)
    for x in (9, 33):
        m.put("rose_window", x, 4)
    for x in (11, 31):
        m.put("battle_banner", x, 11)
    m.put("great_arch", 21, 13)
    for x in (9, 12, 15, 27, 30, 33):
        m.put("arcade", x, 8)
    # curtain wall: full height at the back, broken down toward the front so the ward stays in view
    for x in list(range(2, 7)) + list(range(36, 41)):
        m.put("wall_walk", x, 1, 0)
    for z in range(3, 15):
        if z not in (9, 10, 11):
            m.put("wall_walk", 1, z, 1)
            m.put("wall_walk", 41, z, 1)
    m.put("tower_spire", 4, 4)
    m.put("tower_broken", 38, 4)
    for z in (18, 26, 30):
        m.put("arcade", 4, z, 1)
        m.put("arcade", 38, z, 1)
    m.put("tower_tall", 3, 14)
    m.put("tower_broken", 39, 14)
    m.put("tower_stump", 3, 38)
    m.put("tower_stump", 39, 38)
    for x, kind in ((6, "wall_mid"), (7, "wall_low"), (8, "wall_low"), (14, "wall_low"), (15, "wall_mid"), (16, "wall_low"),
                    (26, "wall_low"), (27, "wall_mid"), (28, "wall_low"), (34, "wall_low"), (35, "wall_low"), (36, "wall_mid")):
        m.put(kind, x, 40)
    # ward life: cover with a reason
    m.put("well", 13, 22)
    m.put("ballista", 6, 23, 1)
    m.put("ballista", 36, 23, 3)
    m.put("brazier", 17, 16)
    m.put("brazier", 25, 16)
    for x, z in ((31, 28), (29, 18)):
        m.put("rubble", x, z)
    for x, z in ((32, 29), (13, 17)):
        m.put("stone_stack", x, z)
    # the castle stands on its own rock: a dry moat all round, crossed only at the gates
    m.dig(0, 41, 42, 42)
    m.dig(0, 0, 0, 40)
    m.dig(42, 0, 42, 40)
    # walled gardens raised either side of the gate road: fruit trees and hedges, too high to climb into
    for x0 in (8, 28):
        m.land(x0, 30, x0 + 6, 37, 3)
        m.forest(x0, 30, x0 + 6, 37, ["tree_round", "hedge", "tree_thin", "bush_cluster"])
    # the stores by the west ballista, the drill ground by the east one
    m.put("tent", 10, 27)
    m.put("crate_stack", 8, 26)
    m.put("barrel_stack", 13, 25)
    m.put("sack_stack", 8, 29)
    m.put("cart", 13, 29, 1)
    m.put("target", 31, 25)
    m.put("target", 34, 25)
    m.put("weapon_rack", 30, 27, 1)
    m.put("hay_bale", 34, 28)
    m.finish((21, 21))


# --- Landscape: heights and a surface a tile, drawn by the game's auto tiles -------------------------------------------------

PRESETS_FILE = os.path.join(M.ROOT, "data", "explore", "landscape_presets.json")


class Land:
    """Cells -> "<surface><level>": g grass, d dry ground, s stone, r road, "w0" water (a hole). Painted by shapes, in order.
    The game draws them: terrain blocks, and the owner's picked auto tiles over each surface (kit_ground.gd)."""

    def __init__(self, w, d, fill="g1"):
        self.c = {(x, z): fill for x in range(w) for z in range(d)}
        with open(PRESETS_FILE, encoding="utf-8") as f:
            self.presets = json.load(f)

    def put(self, code, *cells):
        for c in cells:
            if c in self.c:
                self.c[c] = code

    def rect(self, code, x0, z0, x1, z1):
        self.put(code, *[(x, z) for x in range(x0, x1 + 1) for z in range(z0, z1 + 1)])

    def stamp(self, name, x, z):
        for dz, row in enumerate(self.presets[name]):
            for dx, code in enumerate(row.split()):
                if code != "..":
                    self.put(code, (x + dx, z + dz))


def lay_land(m, land):
    """Writes the land into the scene: heights, holes for water, each tile's surface, and the road."""
    s = m.s
    names = {"g": "grass", "d": "dry", "s": "stone"}
    for c, code in land.c.items():
        if code[0] == "w":
            s.h.pop(c, None)
            continue
        s.h[c] = int(code[1:])
        if code[0] == "r":
            s.road.add(c)
        else:
            s.surfaces[c] = names[code[0]]


# --- Ruined hill miniboss: "The Broken Keep", composed. ----------------------------------------------------------------------
# One hill with a story, front to back. Outside: broken ground and the siege wreck. The gate arch in the breached wall,
# the path up to the heart: a round stepped dais with the old arch still standing on it, where the warlord waits. The
# deserters' camp west of it, a flooded cellar with a broken bridge east. Behind: the lord's hall on its terrace under
# tall windows, rock rising either side. Height everywhere: wall walk and tower, a walkway with a broken end, a perch.

def miniboss_1():
    m = Map("miniboss_1", 23, "village_basin", "miniboss", "The Broken Keep", "noon")
    s = m.s
    s.d = 21
    s.h = {}
    land = Land(23, 21)
    # rock rising behind and at the corners, ragged
    land.rect("g5", 0, 0, 22, 1)
    land.rect("g6", 0, 0, 3, 1)
    land.stamp("crag", 0, 0)
    land.rect("g6", 20, 0, 22, 2)
    land.rect("g4", 21, 3, 22, 4)
    land.put("g5", (22, 3), (20, 3), (0, 4))
    land.put("g3", (1, 4), (0, 5), (21, 5), (22, 6), (19, 0), (6, 0), (16, 0))
    land.put("g4", (4, 0), (5, 1), (16, 1), (7, 0), (15, 0))
    land.put("g6", (9, 0), (13, 0))
    # Ground in whole patches: the auto tiles edge each patch, so a lone tile reads as a square stuck on.
    # the hall's terrace: flags, with one broken-out earth patch a side and moss-grass at its far corners
    land.rect("s3", 5, 1, 18, 5)
    land.rect("g3", 5, 4, 7, 5)
    land.rect("g3", 16, 4, 18, 5)
    land.rect("g3", 17, 1, 18, 2)
    land.rect("g3", 17, 0, 19, 0)
    # steps up to it, and the paved court round the heart
    land.rect("s2", 10, 6, 12, 6)
    land.rect("s1", 8, 7, 14, 13)
    land.rect("g1", 13, 13, 14, 13)
    # the paths
    land.rect("r1", 10, 14, 11, 20)
    land.rect("r1", 1, 15, 9, 15)
    land.rect("r1", 12, 15, 22, 15)
    # the flooded cellar east, a stone lip on its near side, grass grown by the water
    land.stamp("pond", 17, 9)
    land.rect("w0", 19, 10, 20, 13)
    land.put("w0", (18, 11), (18, 12), (21, 11), (21, 12))
    land.rect("s1", 17, 8, 22, 8)
    land.rect("g1", 21, 13, 22, 14)
    land.rect("g1", 16, 13, 17, 14)
    # the perch the Fighter jumps to, and its step
    land.put("s2", (19, 7))
    land.put("g2", (19, 6))
    # outside the wall: churned earth and rock
    land.stamp("ledge", 0, 19)
    land.put("g2", (20, 19), (21, 19), (22, 18), (14, 20), (5, 18))
    land.put("g3", (21, 20), (22, 19), (22, 20))
    # grass left only in the corners nobody walks
    land.rect("g1", 0, 9, 1, 12)
    land.rect("g1", 21, 6, 22, 7)
    lay_land(m, land)
    # built stone: the wall walk and its tower, the perch, the walkway's pillar, the round dais
    built = {(x, z): 5 for x in (3, 4) for z in (2, 3)}
    built.update({(22, 8): 5, (22, 9): 4, (22, 10): 3, (22, 11): 2})
    built.update({(18, 4): 4, (18, 3): 5, (5, 3): 5, (3, 12): 2, (3, 13): 2, (7, 8): 4})
    built.update({(3, z): 4 if z <= 8 else 3 for z in range(4, 12)})
    for dx, dz in [(x, z) for x in range(-2, 3) for z in range(-2, 3) if abs(x) + abs(z) <= 3]:
        built[(11 + dx, 10 + dz)] = 3 if abs(dx) + abs(dz) <= 1 else 2
    for c, level in built.items():
        s.h[c] = level
        s.bare.add(c)
        s.taken.add(c)
        s.road.discard(c)
        s.surfaces.pop(c, None)
        write_structure_prop("m_block%d" % level, level)
        s.props.append(("res://scenes/explore/props/map_m_block%d_%d.tscn" % (level, level), c, 0, "Block%d" % len(s.props)))
    s.taken -= {(10, 9), (11, 9), (12, 9), (9, 10), (13, 10)}   # the arch and braziers stand on the dais

    s.exits = {"N1": M.side_cells(s, "N", 18), "S1": M.side_cells(s, "S", 11), "W1": M.side_cells(s, "W", 16), "E1": M.side_cells(s, "E", 16)}
    s.entries = {k: M.entry_cells(v, k[0]) for k, v in s.exits.items()}
    s.reserved = {c for k in s.exits for c in s.exits[k] + s.entries[k]}

    def on_ground(name, x, z, level):
        write_structure_prop(name, level)
        s.props.append(("res://scenes/explore/props/map_%s_%d.tscn" % (name, level), (x, z), 0, "%s%d" % (name.title().replace("_", ""), len(s.props))))

    def on_top(name, x, z):
        s.props.append(("res://scenes/explore/props/map_%s.tscn" % name, (x, z), 0, "%s%d" % (name.title().replace("_", ""), len(s.props))))

    # the walkway out over the yard, broken off; the bridge over the cellar, its middle gone
    for x in (4, 5, 6):
        s.decks[(x, 8)] = 4
        s.bare.add((x + 1000, 8))
        on_ground("m_deck4", x, 8, M.BASE)
    on_ground("m_deck_lip", 8, 8, M.BASE)
    # the hall's upper floor: it comes out of the back wall on arches, joined to the west tower, its middle fallen in so
    # the round window and the dais stay in view
    def hang(name, x, z, yaw=0):   # a piece of the hall: its zero is the ground, whatever it stands over
        level = s.h.get((x, z), 0)
        write_structure_prop(name, level)
        s.props.append(("res://scenes/explore/props/map_%s_%d.tscn" % (name, level), (x, z), yaw, "%s%d" % (name.title().replace("_", ""), len(s.props))))

    for x in list(range(6, 9)) + list(range(14, 18)):
        for z in (2, 3):
            s.decks[(x, z)] = 6
            s.bare.add((x + 1000, z))
            hang("m_floor6", x, z)
    for name, x in (("m_bay2", 6), ("m_bay1", 8), ("m_bay2", 14), ("m_bay2", 16)):
        hang(name, x, 3)
    hang("m_break6", 9, 2)
    hang("m_break6", 13, 2, 2)
    for x in (6, 7, 15, 16):
        hang("m_parapet6", x, 3)
    hang("m_slab_down", 9, 3)
    # the viaduct over the east field, its end broken off short of the dais; a stair climbs it from the map's edge
    for x in range(15, 22):
        s.decks[(x, 8)] = 6
        s.bare.add((x + 1000, 8))
        hang("m_floor6", x, 8)
    for name, x in (("m_via2", 15), ("m_via2", 17), ("m_via2", 19), ("m_via1", 21)):
        hang(name, x, 8)
    hang("m_break6", 15, 8, 2)
    for x in (17, 18, 20):
        hang("m_parapet6", x, 8)
    # the flooded cellar's bridge, its middle gone
    for x in (18, 21):
        s.decks[(x, 11)] = 2
        s.bare.add((x + 1000, 11))
        on_ground("m_deck2", x, 11, M.BASE)
    on_top("m_parapet_w", 3, 2)
    # what is left of the wall that stood along the walk's outer side
    for z, kind in ((3, "mid"), (4, "tall"), (5, "tall"), (6, "mid"), (7, "low"), (8, "tall"), (9, "mid"), (10, "low"), (11, "low")):
        on_top("m_crest_" + kind, 3, z)
    for x in (3, 4):
        on_top("m_parapet_n", x, 2)
    for x in (6, 7, 15, 16, 18):
        on_top("m_parapet_s", x, 5)
    for x, z in [(x, 5) for x in (10, 11, 12)] + [(x, 6) for x in (10, 11, 12)] + [(3, 12), (3, 13)]:
        on_top("m_stair_face", x, z)
    # the hall's back wall
    for x, kind in ((6, "m_pier"), (7, "m_window_tall"), (8, "m_window_tall"), (9, "m_pier"), (13, "m_pier"), (14, "m_window_tall"), (15, "m_pier")):
        m.put(kind, x, 1)
    m.put("m_gable", 11, 1)
    m.put("tower_broken", 20, 3)
    m.put("brazier", 9, 4)
    m.put("brazier", 13, 4)
    # the heart: the old arch on the dais, the fallen stones round it
    m.put("great_arch", 11, 9)
    m.put("brazier", 9, 10)
    m.put("brazier", 13, 10)
    for x, z in ((14, 13), (7, 7)):
        m.put("rubble", x, z)
    # the outer wall, the gate, the breach
    for x, kind in ((3, "wall_high"), (4, "wall_mid"), (5, "wall_low"), (6, "wall_mid"), (7, "wall_mid"), (8, "wall_low"), (9, "wall_high"), (13, "wall_high"),
                    (14, "wall_mid"), (18, "wall_low"), (19, "wall_mid"), (20, "wall_high")):
        m.put(kind, x, 17)
    for x, z in ((15, 17), (16, 17), (17, 18), (16, 18)):
        m.put("rubble", x, z)
    m.put("catapult", 6, 19)
    m.put("spike_wall", 17, 20)
    # what is left of two lost buildings, drawn by their footings: an L below the water
    for x, z, kind, yaw in ((15, 11, "wall_low", 1), (15, 12, "wall_mid", 1), (15, 14, "wall_high", 0), (16, 14, "wall_mid", 0), (17, 14, "wall_low", 0),
                            (21, 14, "wall_low", 0)):
        m.put(kind, x, z, yaw)
    m.put("rubble", 20, 14)
    # the camp west of the heart: one banner
    m.put("tent", 6, 12)
    m.put("firepit", 9, 14)
    m.put("battle_banner", 8, 14)
    m.put("crate_stack", 4, 14)
    m.put("barrel", 4, 16)
    # trees and boulders where the rock meets the yard
    for x, z in ((1, 4), (6, 0), (16, 0), (22, 6), (0, 9), (22, 14), (1, 20), (21, 19)):
        m.put("pine", x, z)
    for x, z in ((1, 7),):
        m.put("cypress", x, z)
    for x, z in ((16, 13), (19, 15), (3, 18)):
        m.put("boulders", x, z)
    # what must be climbable: wall walk and tower, the terrace, the dais, the perch, the walkway's pillar
    climb = [(3, z) for z in range(2, 14)] + [(4, 2), (4, 3)] + [(x, z) for x in range(5, 17) for z in (3, 4)] + [(11, 10), (18, 3), (18, 4), (7, 8), (22, 8), (22, 11)]
    m.check_floors([c for c in climb if c not in s.blocked])
    scatter_cover(s)
    s.arena_c = (11, 12)
    m.finish((11, 12), arena_r=4, planting=False)


# --- The Broken Keep, compact and tall: the same story on a third of the ground, the masses scaled up (FF Tactics proportion). ----

def miniboss_2():
    m = Map("miniboss_2", 15, "village_basin", "miniboss", "The Broken Keep (tall)", "noon")
    s = m.s
    land = Land(15, 15)
    land.rect("g3", 0, 0, 14, 4)
    land.put("g5", (0, 0), (14, 0), (14, 1))
    land.rect("g2", 6, 5, 8, 5)
    land.rect("r1", 6, 11, 8, 14)
    land.rect("r1", 0, 13, 14, 13)
    land.rect("w0", 10, 8, 11, 9)
    lay_land(m, land)
    built = {(x, z): 5 for x in (1, 2) for z in (1, 2)}
    built.update({(12, 2): 5, (13, 2): 4})   # the stair to the east wing
    built.update({(1, 3): 4, (1, 4): 4, (1, 5): 3, (1, 6): 3, (1, 7): 2, (1, 8): 2})   # the west walk, stepping down
    built.update({(13, 6): 5, (13, 7): 4, (13, 8): 3, (13, 9): 2})                     # the stair up to the viaduct
    built.update({(x, 11): 3 for x in list(range(0, 5)) + list(range(10, 15))})        # the rampart across the front
    built.update({(5, 11): 4, (9, 11): 4})                                              # the gate stumps, a step above it
    built.update({(2, 10): 2, (12, 10): 2})                   # and the steps up it
    for dx, dz in [(x, z) for x in range(-2, 3) for z in range(-2, 3) if abs(x) + abs(z) <= 2]:
        built[(7 + dx, 7 + dz)] = 3 if abs(dx) + abs(dz) <= 1 else 2
    for c, level in built.items():
        s.h[c] = level
        s.bare.add(c)
        s.taken.add(c)
        s.road.discard(c)
        s.surfaces.pop(c, None)
        write_structure_prop("m_block%d" % level, level)
        s.props.append(("res://scenes/explore/props/map_m_block%d_%d.tscn" % (level, level), c, 0, "Block%d" % len(s.props)))
    s.taken -= {(6, 7), (7, 7), (8, 7)}   # the arch stands on the dais

    s.exits = {"N1": M.side_cells(s, "N", 12), "S1": M.side_cells(s, "S", 7), "W1": M.side_cells(s, "W", 13), "E1": M.side_cells(s, "E", 13)}
    s.entries = {k: M.entry_cells(v, k[0]) for k, v in s.exits.items()}
    s.reserved = {c for k in s.exits for c in s.exits[k] + s.entries[k]}

    def prop(stem, x, z, yaw=0):
        s.props.append(("res://scenes/explore/props/%s.tscn" % stem, (x, z), yaw, "%s%d" % (stem.title().replace("_", ""), len(s.props))))

    def hang(name, x, z, yaw=0):
        level = s.h.get((x, z), 0)
        write_structure_prop(name, level)
        prop("map_%s_%d" % (name, level), x, z, yaw)

    def big(name, x, z, k, cells=(), yaw=0):
        """A kit piece (or a KIT assembly) drawn k times its size; `cells` are the offsets it stands on and blocks."""
        parts = KIT[name][2] if name in KIT else [(name, 0, 0, 0)]
        sc = M.KIT_SCALE
        stem = "map_big_%s_%d" % (name, round(k * 100))
        M.write_prop(os.path.join(PROPS, stem + ".tscn"), "res://scripts/explore/synty_prop.gd", "".join(p.capitalize() for p in stem.split("_")),
                     [("kind", SOLID if cells else DECOR), ("footprint", M.vec_array(list(cells) or [(0, 0)])),
                      ("pieces", json.dumps([["res://art/kit/props/map/%s.gltf" % mm, {}, "", px / sc, py / sc, pz / sc, 0] for mm, px, py, pz in parts])),
                      ("piece_scale", repr(round(sc * k, 3)))])
        for ox, oz in cells:
            s.taken.add((x + ox, z + oz))
            s.blocked.add((x + ox, z + oz))
            s.road.discard((x + ox, z + oz))
        prop(stem, x, z, yaw)

    # the hall: a floor each side on arches, the middle fallen, the great gable and two-storey windows over it
    for x in (3, 4, 10, 11):
        for z in (1, 2):
            s.decks[(x, z)] = 6
            s.bare.add((x + 1000, z))
            hang("m_floor6", x, z)
    for x in (3, 10):
        hang("m_bay2", x, 2)
    hang("m_break6", 5, 1)
    hang("m_break6", 9, 1, 2)
    for x in (3, 4, 10, 11):
        hang("m_parapet6", x, 2)
    hang("m_slab_down", 5, 2)
    big("m_gable", 7, 0, 1.1, [(-1, 0), (0, 0), (1, 0)])
    for x in (3, 4, 10):
        big("m_window_tall", x, 0, 1.05, [(0, 0)])
    for x in (5, 9):
        big("m_pier", x, 0, 1.15, [(0, 0)])
    # the corner tower: its top floor is fought on, reached by the east stair and from the viaduct
    for c in [(x, z) for x in (12, 13, 14) for z in (3, 4, 5)]:
        s.h[c] = 6
        s.bare.add(c)
        s.taken.add(c)
        s.road.discard(c)
        s.surfaces.pop(c, None)
    hang("m_keeptower", 13, 4)
    for x in (1, 2):
        prop("map_m_parapet_n", x, 1)
    # the west walk's broken wall
    for z, kind in ((3, "mid"), (4, "tall"), (5, "tall"), (6, "mid"), (7, "tall"), (8, "low")):
        big("m_crest_" + kind, 1, z, 1.4)
    # the viaduct over the east side
    for x in (10, 11, 12):
        s.decks[(x, 6)] = 6
        s.bare.add((x + 1000, 6))
        hang("m_floor6", x, 6)
        hang("m_parapet6", x, 6)
    hang("m_via2", 10, 6)
    hang("m_via1", 12, 6)
    hang("m_break6", 9, 6, 2)
    # the heart and the way in
    big("great_arch", 7, 7, 1.15, [(-1, 0), (1, 0)])
    # the gate: its arch is down, two stumps of the gatehouse stand over the rampart
    for x in (5, 9):
        big("m_pier", x, 11, 0.85)
    for x in list(range(0, 5)) + list(range(10, 15)):
        prop("map_m_parapet_s", x, 11)
    for x, z in ((2, 10), (12, 10), (6, 9), (7, 9), (8, 9)):
        prop("map_m_stair_face", x, z)
    m.put("brazier", 4, 4)
    m.put("brazier", 9, 9)
    # the camp west, the wreck outside
    m.put("tent_small", 3, 7, 1)
    m.put("firepit", 4, 9)
    m.put("battle_banner", 5, 10)
    m.put("crate_stack", 2, 9)
    m.put("rubble", 3, 12)
    m.put("rubble", 10, 12)
    m.put("rubble", 14, 8)
    m.put("pine", 0, 6)
    m.put("pine", 14, 10)
    m.put("pine", 4, 14)
    m.put("boulders", 10, 14)
    climb = [(1, z) for z in range(1, 9)] + [(12, 3), (13, 4), (14, 5)] + [(12, 2), (13, 2)] + [(13, z) for z in range(6, 10)] + [(2, 11), (12, 11), (7, 7)]
    m.check_floors(climb)
    scatter_cover(s)
    s.arena_c = (7, 9)
    m.finish((7, 9), arena_r=3, planting=False)


# --- The structures' test map: a gatehouse to walk under, climb and fight on. -------

def gate_test():
    m = Map("gate_test", 17, "village_basin", "gate_test", "The Gate Test", "noon")
    s = m.s
    s.h = {(x, z): M.BASE for x in range(17) for z in range(15)}
    s.d = 15
    s.exits = {"N1": M.side_cells(s, "N", 7), "S1": M.side_cells(s, "S", 7), "W1": M.side_cells(s, "W", 11), "E1": M.side_cells(s, "E", 7)}
    s.entries = {k: M.entry_cells(v, k[0]) for k, v in s.exits.items()}
    s.reserved = {c for k in s.exits for c in s.exits[k] + s.entries[k]}
    m.structure(GATEHOUSE, 3, 4)
    m.road((7, 14), (7, 8), (7, 0), width=3)
    m.road((0, 11), (7, 11), width=1)
    m.check_floors()
    m.finish((7, 9), arena_r=3, planting=False)


# --- The shop test: the timber house on its own, for the rest and shop places (entering a building comes later). --------------

def shop_test():
    m = Map("shop_test", 15, "village_basin", "shop_test", "The Shop Test", "noon")
    s = m.s
    s.exits = {"N1": M.side_cells(s, "N", 7), "S1": M.side_cells(s, "S", 7), "W1": M.side_cells(s, "W", 10)}
    s.entries = {k: M.entry_cells(v, k[0]) for k, v in s.exits.items()}
    s.reserved = {c for k in s.exits for c in s.exits[k] + s.entries[k]}
    m.structure(HOUSE, 6, 3)
    m.put("market_stall", 11, 8)
    m.put("barrel_stack", 11, 4)
    m.put("crate_stack", 4, 4)
    m.put("well", 4, 9)
    m.road((7, 14), (7, 6), width=3)
    m.road((0, 10), (7, 10), width=1)
    m.finish((7, 9), arena_r=3, planting=False)


if __name__ == "__main__":
    write_kit_props()
    keep_1()
    miniboss_1()
    miniboss_2()
    gate_test()
    shop_test()
