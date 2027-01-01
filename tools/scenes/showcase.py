#!/usr/bin/env python3
"""The redesigned maps' showcase scenes, each laid out by hand (docs/superpowers/specs/2026-11-27-map-redesign-design.md).
Run from the project root: python tools/scenes/showcase.py
Writes scenes/explore/showcase/<name>.tscn (seen in the scene preview only; the game picks nothing from that folder) and the
map kit's prop scenes, scenes/explore/props/map_*.tscn. A scene marked hand_edited is left alone, as in make_scenes.py.
Land is levels 0 to 3 only, and one floor: higher levels, water and decks wait for the engine work.
"""
import glob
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


for _name in ("s_tower_w", "s_tower_e", "s_gate_deck", "s_gate_stairs", "s_ladder", "s_house", "m_parapet_n", "m_parapet_s",
              "m_parapet_w", "m_parapet_e", "m_stair_face", "m_crest_tall", "m_crest_mid", "m_crest_low"):
    KIT[_name] = (DECOR, [(0, 0)], [(_name, 0, 0, 0)])
for _name in ("m_window", "m_pier", "m_window_tall", "m_window_great", "m_pier_great"):
    KIT[_name] = (SOLID, [(0, 0)], [(_name, 0, 0, 0)])
KIT["m_gable"] = (SOLID, box(3), [("m_gable", 0, 0, 0)])
KIT["m_gable_great"] = (SOLID, box(5), [("m_gable_great", 0, 0, 0)])
KIT["m_heart_arch"] = (SOLID, [(-2, 0), (2, 0)], [("m_heart_arch", 0, 0, 0)])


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


def solid(s, cells):
    """A model placed by hand (not Map.put) blocks nothing in the game by itself: an unseen solid prop on each cell it fills."""
    if not os.path.exists(os.path.join(PROPS, "map_blocker.tscn")):   # written once: rewriting it on every call races Godot's file watcher on Windows
        M.write_prop(os.path.join(PROPS, "map_blocker.tscn"), "res://scripts/explore/synty_prop.gd", "Blocker",
                     [("kind", SOLID), ("footprint", M.vec_array([(0, 0)]))])
    for c in cells:
        s.taken.add(c)
        s.blocked.add(c)
        s.road.discard(c)
        s.props.append(("res://scenes/explore/props/map_blocker.tscn", c, 0, "Blocker%d" % len(s.props)))


def usable_top(s, cells, level, ground, entry):
    """A structure's roof as a floor of its own: a deck of `cells` at `level`, a ladder from the ground tile `ground` to the deck tile `entry`.
    The structure's model draws the floor; the ladder's model is hung by the caller."""
    for c in cells:
        s.decks[c] = level
        s.bare.add((c[0] + 1000, c[1]))
    s.ladders.append((ground, (entry[0] + 1000, entry[1])))
    s.taken.add(ground)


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

def miniboss_2():
    w = 2   # the west walk stands this far out, one empty tile past the walls on each side
    m = Map("miniboss_2", 23, "village_basin", "miniboss", "The Broken Keep (tall)", "noon")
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
    land.c = {c: "g" + code[1:] if code[0] == "s" else code for c, code in land.c.items()}   # grass underfoot: the stone stands out
    land.rect("g3", 2, 1, 5, 5)   # the hall's terrace under the west floor
    lay_land(m, land)
    # built stone: the wall walk and its tower, the perch, the walkway's pillar, the round dais
    built = {(x - w, z): 5 for x in (3, 4) for z in (2, 3)}
    built.update({(22, 8): 5, (22, 9): 4, (22, 10): 3, (22, 11): 2})
    built.update({(18, 4): 4, (18, 3): 5, (5 - w, 3): 5, (3 - w, 12): 2, (3 - w, 13): 2, (7, 8): 4})
    built.update({(3 - w, z): 4 if z <= 8 else 3 for z in range(4, 12)})
    for dx, dz in [(x, z) for x in range(-2, 3) for z in range(-2, 3) if abs(x) + abs(z) <= 3]:
        built[(11 + dx, 10 + dz)] = 3 if abs(dx) + abs(dz) <= 1 else 2
    # the west end is the east one in a mirror: a corner tower, its stair, then the walk stepping down
    for c in ((1, 2), (2, 2), (1, 3), (2, 3), (3, 3), (1, 4)):
        built.pop(c, None)
    built.update({(4, 3): 5, (4, 4): 4, (1, 5): 5})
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
    for x in range(4 - w, 7):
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

    for x in list(range(5, 9)) + list(range(14, 18)):
        for z in (2, 3):
            s.decks[(x, z)] = 6
            s.bare.add((x + 1000, z))
            hang("m_floor6", x, z)
    for name, x in (("m_bay2", 5), ("m_bay2", 7), ("m_bay2", 14), ("m_bay2", 16)):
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
    # what is left of the wall that stood along the walk's outer side
    for z, kind in ((5, "tall"), (6, "mid"), (7, "low"), (8, "tall"), (9, "mid"), (10, "low"), (11, "low")):
        on_top("m_crest_" + kind, 3 - w, z)
    for x in (6, 7, 15, 16, 18):
        on_top("m_parapet_s", x, 5)
    for x, z in [(x, 5) for x in (10, 11, 12)] + [(x, 6) for x in (10, 11, 12)] + [(3 - w, 12), (3 - w, 13)]:
        on_top("m_stair_face", x, z)
    # the hall's back wall, and the tower at its east end
    for kind, x in (("m_pier_great", 5), ("m_window_great", 6), ("m_window_great", 8), ("m_window_great", 14), ("m_window_great", 16), ("m_gable_great", 11)):
        m.put(kind, x, 1)
    for cell in [(x, z) for x in (19, 20, 21) for z in (2, 3, 4)]:   # its top floor is fought on, from the east stair
        s.h[cell] = 6
        s.bare.add(cell)
        s.taken.add(cell)
        s.road.discard(cell)
        s.surfaces.pop(cell, None)
    hang("m_keeptower", 20, 3)
    for cell in [(x, z) for x in (1, 2, 3) for z in (2, 3, 4)]:   # its twin at the west end
        s.h[cell] = 6
        s.bare.add(cell)
        s.taken.add(cell)
        s.road.discard(cell)
        s.surfaces.pop(cell, None)
    hang("m_keeptower_w", 2, 3)
    for name, x in (("m_vialow2", 2), ("m_vialow2", 4), ("m_vialow1", 6)):   # arches under the walkway
        hang(name, x, 8)
    for z in (5, 6, 7):   # the bridge from the tower down to the viaduct, on its own arches
        s.decks[(20, z)] = 6
        s.bare.add((20 + 1000, z))
        hang("m_floor6", 20, z)
        hang("m_via1", 20, z, 1)
    m.put("brazier", 9, 4)
    m.put("brazier", 13, 4)
    # the heart: the old arch on the dais, the fallen stones round it
    # placed by hand: Map.put would level the leg tiles with the middle, and the arch's legs are cut to the step
    s.props.append(("res://scenes/explore/props/map_m_heart_arch.tscn", (11, 9), 0, "HeartArch"))
    solid(s, ((9, 9), (13, 9)))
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
    for x, z in ((6, 0), (16, 0), (22, 6), (0, 9), (22, 14), (1, 20), (21, 19)):
        m.put("pine", x, z)
    for x, z in ((16, 13), (19, 15), (3, 18)):
        m.put("boulders", x, z)
    # what must be climbable: wall walk and tower, the terrace, the dais, the perch, the walkway's pillar
    climb = [(1, z) for z in range(5, 14)] + [(2, 3), (4, 3), (4, 4)] + [(x, z) for x in range(5, 17) for z in (3, 4)] + [(11, 10), (18, 3), (18, 4), (7, 8), (22, 8), (22, 11)]
    climb += [(19, 3), (20, 3), (21, 4)]
    m.check_floors([c for c in climb if c not in s.blocked])
    scatter_cover(s)
    s.arena_c = (11, 12)
    m.finish((11, 12), arena_r=4, planting=False)


# --- River crossing: "Bandit Camp". The camp holds the far bank; you come at it over a high broken bridge or by the ford. ----

def river_1():
    m = Map("battle_1", 23, "river_valley", "battle", "Bandit Camp", "dusk")
    s = m.s
    s.d = 21
    s.h = {}
    land = Land(23, 21, "w0")                       # all river, but for the two banks and what stands out of it
    # the camp's bank: the camp floor, a terrace each side of it, and crags climbing behind
    land.rect("g3", 0, 0, 22, 5)
    land.rect("g4", 0, 0, 3, 3)
    land.rect("g5", 0, 0, 1, 2)
    land.put("g6", (0, 0), (0, 1), (1, 0))
    land.rect("g4", 4, 0, 8, 0)
    land.put("g5", (5, 0), (6, 0))
    land.rect("g4", 19, 0, 22, 4)
    land.rect("g5", 20, 0, 22, 2)
    land.put("g6", (21, 0), (22, 0), (22, 1))
    land.put("g4", (0, 4), (22, 5))
    # the shore, uneven: shingle shelves a step down, bites taken out of the bank
    land.rect("d2", 2, 5, 4, 5)
    land.put("d2", (5, 6), (6, 6), (6, 7), (16, 6), (17, 6), (17, 7), (18, 6), (21, 6))
    land.put("w0", (19, 5), (20, 5))
    # yours: two tiles deep, rising to rocks at both ends
    land.rect("g3", 0, 19, 22, 20)
    land.rect("g4", 0, 19, 2, 20)
    land.rect("g5", 0, 20, 1, 20)
    land.put("g5", (0, 19))
    land.rect("g4", 19, 19, 22, 20)
    land.rect("g5", 21, 20, 22, 20)
    land.put("g5", (22, 19))
    land.put("d2", (2, 18), (3, 18), (4, 18), (6, 18), (7, 18), (15, 18), (16, 18), (17, 18), (6, 17))
    # the ford: rock shelves, crooked, a step down from each bank
    land.put("s1", (2, 6), (3, 6), (3, 7), (4, 7), (2, 8), (3, 8), (2, 9), (3, 9), (3, 10), (4, 10), (3, 11), (4, 11), (2, 12), (3, 12), (2, 13), (3, 13),
             (3, 14), (4, 14), (3, 15), (4, 15), (2, 16), (3, 16), (3, 17))
    land.put("s2", (1, 8), (1, 9), (5, 11), (1, 13))
    # islets of rock in the stream
    land.put("d1", (18, 10), (19, 10), (19, 9), (6, 13))
    land.put("s2", (19, 15), (18, 15), (19, 16))
    land.put("g3", (20, 15), (20, 16))
    land.put("s2", (19, 11), (20, 10), (0, 11))
    land.put("s3", (20, 9), (5, 13))
    land.rect("r3", 10, 19, 12, 20)
    land.rect("r3", 10, 1, 12, 4)
    land.put("g3", (20, 1), (19, 2), (2, 1), (3, 2))   # where the stairs come down
    lay_land(m, land)
    deck_x = range(9, 14)
    built = {(x, z): 4 for x in deck_x for z in (5, 18)}                 # a step up to the bridge at both ends
    # an L stair up to each gate tower: out from the platform, a corner, then down toward the camp
    stair_e = {(18, 4): 8, (19, 4): 7, (20, 4): 6, (20, 3): 5, (20, 2): 4}
    stair_w = {(22 - x, z): v for (x, z), v in stair_e.items()}
    built.update(stair_e)
    built.update(stair_w)
    for c, level in built.items():
        s.h[c] = level
        s.bare.add(c)
        s.taken.add(c)
        s.road.discard(c)
        s.surfaces.pop(c, None)
        write_structure_prop("m_block%d" % level, level)
        s.props.append(("res://scenes/explore/props/map_m_block%d_%d.tscn" % (level, level), c, 0, "Block%d" % len(s.props)))

    s.exits = {"N1": M.side_cells(s, "N", 12), "S1": M.side_cells(s, "S", 11)}
    s.entries = {k: M.entry_cells(v, k[0]) for k, v in s.exits.items()}
    s.reserved = {c for k in s.exits for c in s.exits[k] + s.entries[k]}

    def hang(name, x, z, yaw=0):   # zero is the ground of level 1, whatever it stands over
        level = s.h.get((x, z), 0)
        write_structure_prop(name, level)
        s.props.append(("res://scenes/explore/props/map_%s_%d.tscn" % (name, level), (x, z), yaw, "%s%d" % (name.title().replace("_", ""), len(s.props))))

    # the bridge: five wide, twelve long. Its middle gave way, more on the west than the east: what is left is a crooked neck
    gone = {(x, z) for x in (9, 10, 11) for z in (10, 11, 12)} - {(11, 10)} | {(13, 12)}
    deck = {(x, z) for x in deck_x for z in range(6, 18)} - gone
    for x, z in sorted(deck):
        s.decks[(x, z)] = 5
        s.bare.add((x + 1000, z))
        hang("r_deck", x, z)
        for side, dx, dz in (("w", -1, 0), ("e", 1, 0), ("n", 0, -1), ("s", 0, 1)):
            if (x + dx, z + dz) in gone:
                hang("r_jag_" + side, x, z)
        if (x, z) in ((9, z), (13, z)) and (x, z) not in gone:
            hang("r_edge_w" if x == 9 else "r_edge_e", x, z)
    for x in (9, 13):
        for z in (7, 9, 15, 17):
            hang("r_arch", x, z, 1)
    for x, z in ((9, 11), (10, 12), (11, 11), (13, 12)):
        hang("r_heap", x, z)
    hang("r_slab", 10, 11)
    for x, z in ((10, 14), (12, 8)):             # the bandits' shields on the bridge
        hang("r_barricade", x, z)
    for x in (8, 14):
        for z in (9, 13):
            hang("r_pier", x, z)
    for x in (7, 14):                               # the great turrets at the bridge's four corners, two tiles each
        for z in (6, 16):
            cells = [(x + dx, z + dz) for dx in (0, 1) for dz in (0, 1)]
            solid(s, [c for c in cells if c in s.h])
            hang("r_turret", x, z)
    # the toll tower at the bridge's far end
    for cell in [(x, z) for x in (15, 16, 17) for z in (3, 4, 5)]:
        s.h[cell] = 9
        s.bare.add(cell)
        s.taken.add(cell)
        s.road.discard(cell)
        s.surfaces.pop(cell, None)
    hang("r_tolltower", 16, 4)
    solid(s, [(x, z) for x in (15, 16, 17) for z in (1, 2)])   # the toll house it belongs to
    hang("r_tollhouse", 16, 1)
    # the gatehouse: the same tower and house mirrored on the west, an arch over the road between them
    for cell in [(x, z) for x in (5, 6, 7) for z in (3, 4, 5)]:
        s.h[cell] = 9
        s.bare.add(cell)
        s.taken.add(cell)
        s.road.discard(cell)
        s.surfaces.pop(cell, None)
    hang("r_tolltower_w", 6, 4)
    solid(s, [(x, z) for x in (5, 6, 7) for z in (1, 2)])
    hang("r_tollhouse_w", 6, 1)
    solid(s, [(x, z) for x in (8, 14) for z in (3, 4)])   # the arch's legs
    for x in range(8, 15):                         # its walk, from tower to tower: a step up, over the road, a step down
        for z in (3, 4):
            s.decks[(x, z)] = 9 if x in (8, 14) else 10
            s.bare.add((x + 1000, z))
    hang("r_gatearch", 11, 4)
    # the camp, behind the gate
    m.put("battle_banner_03", 3, 0)
    m.put("weapon_rack_05", 8, 2)               # by the west house, where a guard snatches it on the way to the gate
    m.put("crate_stack", 14, 2)                    # the loot, stacked against the east house beside the prisoner
    # your bank, two tiles of it: a barricade either side of the way on, rocks and pines up its ends
    for x in (6, 16):
        m.put("spike_wall", x, 19)
    for x, z in ((0, 20), (22, 20), (2, 19), (20, 19), (0, 0), (22, 0), (20, 0)):
        m.put("tree_round_01" if (x + z) % 2 else "pine", x, z)
    for x, z in ((19, 19), (3, 20), (21, 1), (1, 1), (20, 9), (5, 13), (18, 6), (18, 15)):
        m.put("boulders", x, z)
    for x, z in ((22, 5), (0, 5), (6, 7), (17, 7), (21, 6), (19, 10), (6, 13), (19, 16), (4, 18), (16, 18), (1, 8)):
        if (x, z) in s.h and (x, z) not in s.taken:
            m.put("reeds_01", x, z)
    m.put("pine", 20, 15)
    climb = [(x, z) for x in deck_x for z in (5, 18)] + [(16, 4), (16, 5), (3, 10), (6, 4), (6, 5)] + list(stair_e) + list(stair_w)
    m.check_floors(climb)
    scatter_cover(s)
    s.arena_c = (11, 19)
    m.finish((11, 19), arena_r=4, planting=False)


# --- River valley miniboss: "The Mill Weir". A great dam crosses a gorge; the pond held high behind it pours through its arches. ---
# The pond (level 5) is held by a viaduct-dam at z 5 and 6 whose deck (level 7) is a way across; its spillways fall the whole
# height to a plunge pool; a water wheel still turns in the last arch; a fortress-mill rises on the east spur (level 8). Ways
# up: a gully on the west, a ramp on the east. No mirror: the weight is on the east, the west is a lonely lock-keeper's shelf.

def mill_weir(name="aqueduct_2"):
    m = Map(name, 23, "river_valley", "miniboss", "The Mill Weir", "noon")
    s = m.s
    s.d = 21
    s.h = {}
    land = Land(23, 21, "g8")                              # the rock of the gorge walls
    land.rect("s9", 5, 0, 14, 0)
    land.put("s10", (7, 0), (13, 0), (9, 0), (10, 0), (11, 0))
    land.put("s9", (10, 0), (11, 0), (9, 0))
    land.rect("s5", 5, 1, 14, 4)                           # the pond, laid over a riverbed at level 5
    # the floor of the gorge and its rims
    land.rect("g2", 3, 13, 21, 20)
    land.rect("s4", 0, 14, 2, 20)
    land.rect("s4", 20, 14, 22, 20)
    land.put("s3", (2, 14), (2, 16), (20, 14), (20, 17), (0, 20), (22, 20))
    land.put("g2", (1, 13), (2, 13))
    land.put("s6", (0, 13), (22, 13))
    # the gully up the west wall, and the lock-keeper's shelf at its head
    land.put("g3", (1, 12), (2, 12))
    land.put("g4", (1, 11), (2, 11))
    land.put("g5", (1, 10), (2, 10))
    land.rect("g6", 0, 5, 4, 9)
    land.put("s7", (0, 9), (4, 9))
    # the ramp up the east wall to the spur, and the spur
    for z, lv in ((12, 3), (11, 4), (10, 5), (9, 6), (8, 7)):
        land.rect("g%d" % lv, 19, z, 21, z)
    land.rect("g8", 16, 0, 22, 7)
    # the river: the plunge channel below the dam, narrowing, a ford across it, a pool at the foot
    land.rect("w0", 5, 6, 15, 9)
    land.rect("w0", 7, 10, 13, 12)
    land.rect("w0", 8, 13, 12, 14)
    land.rect("w0", 9, 15, 13, 15)
    land.rect("s1", 8, 16, 12, 16)
    land.rect("w0", 8, 17, 12, 19)
    land.rect("w0", 9, 20, 13, 20)
    land.put("g2", (8, 17), (12, 19), (9, 20))
    # the cliff blocks either side of the gorge, uneven ledges instead of one slab
    land.rect("g7", 14, 9, 18, 10)                  # the east block steps down toward the camera in clean ledges
    land.rect("g6", 14, 11, 18, 12)
    land.rect("g7", 3, 12, 6, 12)                   # the west block is a sheer wall with one step at its foot
    lay_land(m, land)
    s.exits = {"N1": M.side_cells(s, "N", 20), "S1": M.side_cells(s, "S", 5)}
    s.entries = {k: M.entry_cells(v, k[0]) for k, v in s.exits.items()}
    s.reserved = {c for k in s.exits for c in s.exits[k] + s.entries[k]}

    def hang(model, x, z, yaw=0):   # zero is the ground of level 1, whatever it stands over
        level = s.h.get((x, z), 0)
        write_structure_prop(model, level)
        s.props.append(("res://scenes/explore/props/map_%s_%d.tscn" % (model, level), (x, z), yaw, "%s%d" % (model.title().replace("_", ""), len(s.props))))

    def at(model, x, z, level):     # zero is the walking surface of `level`: a deck's piece
        ground = s.h.get((x, z), 0)
        stem = "map_%s_at%d_%d" % (model, level, ground)
        M.write_prop(os.path.join(PROPS, stem + ".tscn"), "res://scripts/explore/synty_prop.gd", stem.title().replace("_", ""),
                     [("kind", DECOR), ("footprint", M.vec_array([(0, 0)])),
                      ("pieces", json.dumps([["res://art/kit/props/map/%s.gltf" % model, {}, "", 0.0, (level - ground) * M.STEP / M.KIT_SCALE, 0.0, 0]])),
                      ("piece_scale", repr(M.KIT_SCALE))])
        s.props.append(("res://scenes/explore/props/%s.tscn" % stem, (x, z), 0, "%s%d" % (stem.title().replace("_", ""), len(s.props))))

    # the pond, water laid over its bed; the rock sill and the cleft the river comes out of
    pond = [(x, z) for x in range(5, 15) for z in range(1, 5)]
    solid(s, pond)
    for c in pond:
        hang("c_pond_hi", *c)
    solid(s, [(x, 0) for x in range(5, 15)])
    hang("c_cleft_hi", 10, 0)
    # the dam: piers, spillways, the wheel in the last one, and a deck two wide along its top with rails outside
    for x in (6, 7, 10, 11, 13):
        solid(s, [(x, 5), (x, 6)])
        hang("c_dam_wall", x, 5)
        hang("c_dam_wall", x, 6)
    for x in (5, 8, 9, 12):
        hang("c_dam_fall", x, 5)
    for x in (8, 12):
        hang("c_dam_rubble", x, 6)
    for x, kind in ((5, "a"), (7, "b"), (8, "a"), (12, "b"), (14, "a")):
        if s.h.get((x, 0)) == 9:
            hang("c_sill_" + kind, x, 0)
    hang("c_wheel_dam", 14, 5)
    deck = {(x, z): 7 for x in range(5, 15) for z in (5, 6)}
    for c, level in sorted(deck.items()):
        s.decks[c] = level
        s.bare.add((c[0] + 1000, c[1]))
        at("c_slab", c[0], c[1], level)
    for (x, z), level in sorted(deck.items()):
        for side, dx, dz in (("n", 0, -1), ("s", 0, 1)):
            if (x + dx, z + dz) not in deck:
                at("c_rail_" + side, x, z, level)
    s.ladders.append(((4, 5), (5 + 1000, 5)))
    s.ladders.append(((15, 5), (14 + 1000, 5)))
    # the fortress-mill on the spur, its door to the south
    solid(s, [(x, z) for x in (16, 17, 18) for z in (3, 4, 5)])
    hang("c_mill_tower", 17, 4)
    usable_top(s, [(x, z) for x in (16, 17, 18) for z in (3, 4, 5)], 12, (17, 6), (17, 5))
    hang("c_lad_8_12", 17, 6)
    m.check_floors([])
    # the cliff faces over the floor: rock, roots and ivy standing proud of the wall, a heap of scree at its foot
    for x in (3, 4, 5, 6, 7, 14, 15, 16, 17, 18):
        c = (x, 13)
        if c in s.h and c not in s.taken and c not in s.reserved and s.h[c] == 2:
            solid(s, [c])
            hang("c_scarp_%s" % "abc"[x % 3], *c)
    for x in (3, 5, 7, 14, 16, 18):
        c = (x, 14)
        if c in s.h and c not in s.taken and c not in s.reserved and s.h[c] == 2:
            hang("c_scree_%s" % "ab"[x % 2], c[0], c[1], x % 4)
    # rock standing out of the walls, under the dam and along the gully
    for x, z, kind in ((3, 11, "a"), (5, 12, "b"), (6, 10, "a"), (4, 10, "b"), (15, 10, "a"), (15, 12, "b"), (17, 9, "a"), (17, 11, "b"),
                       (16, 7, "b"), (14, 10, "a"), (16, 10, "b"), (18, 11, "a"), (5, 10, "a"), (3, 10, "b"), (6, 12, "a"), (4, 12, "b"), (14, 8, "b"), (22, 9, "a"), (22, 11, "b"), (0, 11, "a"), (0, 8, "b"), (4, 4, "a"), (3, 13, "b"), (14, 13, "a"), (15, 7, "a")):
        if (x, z) in s.h and (x, z) not in s.taken and (x, z) not in s.reserved:
            solid(s, [(x, z)])
            hang("c_crag_" + kind, x, z)
    # what is left of the lower works: a toppled lock wall on the floor, a sunk gate arch, boulders from the failed upper wall
    for x, z, kind, yaw in ((14, 15, "wall_mid", 1), (14, 16, "wall_low", 1), (6, 17, "wall_high", 1), (6, 18, "wall_low", 1)):
        m.put(kind, x, z, yaw)
    for x, z in ((4, 15), (6, 14), (15, 18), (17, 15), (18, 19), (3, 18), (13, 13), (1, 7), (3, 6)):
        if (x, z) in s.h and (x, z) not in s.taken and (x, z) not in s.reserved:
            m.put("boulders", x, z)
    for x, z in ((1, 1), (3, 2), (0, 3), (2, 4), (22, 1), (22, 5), (21, 6), (0, 16), (1, 19), (21, 15), (22, 18), (21, 19), (4, 7), (20, 2)):
        if (x, z) in s.h and (x, z) not in s.taken and (x, z) not in s.reserved:
            m.put("pine", x, z)
    for x, z in ((7, 14), (13, 14), (13, 18), (7, 17), (14, 13), (7, 13), (13, 16)):
        if (x, z) in s.h and (x, z) not in s.taken and (x, z) not in s.reserved:
            m.put("reeds_01", x, z)
    scatter_cover(s)
    s.arena_c = (20, 4)
    m.finish((20, 4), arena_r=3, planting=False)


# --- Lavender grove miniboss: "The Broken Aqueduct". A long arched aqueduct carries a canal across a terraced valley, cut in the middle. ---
# The spring cistern (west) feeds a canal along the aqueduct's top (a deck, level 7, two tiles wide: the canal and the walk beside
# it); the middle bays have fallen and the canal's water spills into a pond; a plank crosses the gap; the abbey bathhouse ruin
# stands on the east hill. The road runs under the dry arches. Lavender rows and cypresses climb the terraces.

def aqueduct(name="aqueduct_1"):
    m = Map(name, 23, "lavender_grove", "miniboss", "The Broken Aqueduct", "noon")
    s = m.s
    s.d = 21
    s.h = {}
    land = Land(23, 21, "g2")
    # the lavender hillside behind: terraces stepping down to the valley, a rock shoulder at the cistern's side
    land.rect("g4", 6, 0, 17, 1)
    land.rect("g3", 6, 2, 17, 3)
    land.put("g5", (6, 0), (7, 0), (6, 1), (17, 0))
    # the spring cistern on its raised block, a terrace and a ramp up to it
    land.rect("g10", 0, 3, 4, 7)
    land.rect("s9", 1, 4, 3, 7)
    land.rect("s9", 4, 7, 5, 7)
    land.rect("g10", 0, 8, 0, 14)
    land.rect("g10", 4, 9, 4, 14)
    land.put("g9", (1, 8), (2, 8), (3, 8), (4, 8), (5, 8))
    for z, lv in ((9, 8), (10, 7), (11, 6), (12, 5), (13, 4), (14, 3)):
        land.rect("g%d" % lv, 1, z, 3, z)
    # the abbey hill on the east and the ground stepping down from it
    land.rect("g4", 18, 0, 22, 12)
    land.rect("g3", 18, 13, 22, 13)
    land.rect("s10", 19, 5, 22, 9)                  # the bluff the aqueduct runs into: its top level with the deck
    # the abbey's platform in the meadow west of the pond: a raised plot with a step around it
    land.put("g3", (6, 10), (7, 10), (8, 10), (5, 11), (5, 12), (5, 13), (9, 12), (9, 13), (6, 14), (7, 14), (8, 14), (9, 14), (4, 13))
    land.rect("g4", 6, 11, 8, 13)
    # terraces of lavender in the south
    land.rect("g3", 14, 16, 22, 17)
    land.rect("g4", 17, 18, 22, 20)
    land.rect("g3", 0, 16, 4, 19)
    land.rect("g4", 0, 18, 2, 20)
    land.rect("g5", 20, 19, 22, 20)                 # the lavender terraces climb on into the south-east corner
    land.put("g4", (19, 19), (19, 20))
    # the pond under the break, its stream away to the south, and a ford
    land.rect("w0", 10, 7, 11, 8)
    land.rect("w0", 9, 9, 12, 11)
    for z, x0 in ((12, 11), (13, 12), (14, 13), (15, 13), (16, 13), (17, 12), (18, 11), (19, 10), (20, 10)):   # the stream winds away south
        land.rect("w0", x0, z, x0 + 1, z)
    land.put("s1", (12, 13), (13, 13))              # the ford: a bar of flat stones, where both banks are low meadow
    for (x, z), code in list(land.c.items()):       # the valley floor slopes down to the water: a bank a level lower beside it, no deep cut
        if code == "g2" and z >= 9 and any(land.c.get((x + dx, z + dz)) == "w0" for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1))):
            land.c[(x, z)] = "g1"
    lay_land(m, land)
    s.exits = {"N1": M.side_cells(s, "N", 12), "S1": M.side_cells(s, "S", 6)}
    s.entries = {k: M.entry_cells(v, k[0]) for k, v in s.exits.items()}
    s.reserved = {c for k in s.exits for c in s.exits[k] + s.entries[k]}

    def hang(model, x, z, yaw=0):   # zero is the ground of level 1, whatever it stands over
        level = s.h.get((x, z), 0)
        write_structure_prop(model, level)
        s.props.append(("res://scenes/explore/props/map_%s_%d.tscn" % (model, level), (x, z), yaw, "%s%d" % (model.title().replace("_", ""), len(s.props))))

    def at(model, x, z, level):     # zero is the walking surface of `level`: a deck's piece
        ground = s.h.get((x, z), 0)
        stem = "map_%s_at%d_%d" % (model, level, ground)
        M.write_prop(os.path.join(PROPS, stem + ".tscn"), "res://scripts/explore/synty_prop.gd", stem.title().replace("_", ""),
                     [("kind", DECOR), ("footprint", M.vec_array([(0, 0)])),
                      ("pieces", json.dumps([["res://art/kit/props/map/%s.gltf" % model, {}, "", 0.0, (level - ground) * M.STEP / M.KIT_SCALE, 0.0, 0]])),
                      ("piece_scale", repr(M.KIT_SCALE))])
        s.props.append(("res://scenes/explore/props/%s.tscn" % stem, (x, z), 0, "%s%d" % (stem.title().replace("_", ""), len(s.props))))

    def tryput(fam, x, z, yaw=0):                       # a family where it fits, quietly skipped where it does not
        refused = m.refused
        m.put(fam, x, z, yaw)
        m.refused = refused

    # the cistern's water, laid in its bed
    basin = [(x, z) for x in (1, 2, 3) for z in (4, 5, 6, 7)] + [(4, 7), (5, 7)]
    solid(s, basin)
    for c in basin:
        hang("c_pond_9", *c)
    # the aqueduct: piers two deep, flat lintels between them (the road runs under), the deck with its canal
    for x in (6, 9, 12, 15, 18):
        solid(s, [(x, 7), (x, 8)])
        for z in (7, 8):
            hang("c_aq_pier", x, z)
    for x in (7, 13, 16):                                  # the round arches, one row of a pair at a time
        for z in (7, 8):
            hang("c_aq_span", x, z)
    for z in (7, 8):                                       # the break: two stubs of arch left standing on their piers
        hang("c_aq_stub", 10, z)
        hang("c_aq_stub", 11, z, 2)
    deck = {(x, z): 10 for x in list(range(6, 10)) + list(range(12, 19)) for z in (7, 8)}
    deck.update({(10, 7): 9, (11, 7): 9})                      # the plank over the break, a step down, on the back row behind the fall
    for c, level in sorted(deck.items()):
        s.decks[c] = level
        s.bare.add((c[0] + 1000, c[1]))
        at("c_slab", c[0], c[1], level)
    for x in (6, 7, 8):                                    # the canal runs on the front row: its fall at the break faces the valley
        at("c_canal", x, 8, 10)
    at("c_canal_end", 9, 8, 10)
    for x in range(12, 19):
        at("c_canal_dry", x, 8, 10)
    for (x, z), level in sorted(deck.items()):
        for side, dx, dz in (("n", 0, -1), ("s", 0, 1)):
            if (x + dx, z + dz) not in deck:
                at("c_rail_" + side, x, z, level)
    s.ladders.append(((5, 8), (6 + 1000, 8)))
    s.ladders.append(((18, 9), (18 + 1000, 8)))
    hang("c_ladder6", 18, 9)
    # the fallen arches in the pond below the break
    for x, z in ((10, 9), (12, 10)):
        hang("c_dam_rubble", x, z)
    # the abbey's bathhouse on its platform west of the pond, its door to the south
    solid(s, [(x, z) for x in (6, 7, 8) for z in (11, 12, 13)])
    hang("c_mill_ruin", 7, 12)
    usable_top(s, [(x, z) for x in (6, 7, 8) for z in (11, 12, 13)], 8, (7, 14), (7, 13))
    hang("c_lad_3_8", 7, 14)
    # where the aqueduct runs into the east hill: the dry channel crosses the bluff's top to a tunnel mouth in the rising rock
    solid(s, [(21, 8), (21, 9), (22, 8), (22, 9)])
    for x in (19, 20):
        at("c_canal_dry", x, 8, 10)
    hang("c_aq_portal", 21, 8)
    # the spill at the break: fallen blocks under the stubs, the pond foaming where the canal falls
    hang("c_dam_rubble", 11, 9)
    m.check_floors([])
    # rock where the terraces meet, the cistern's face, scree at the break's foot
    for x, z, kind in ((5, 9, "a"), (5, 10, "b"), (4, 14, "a"), (0, 10, "a"), (19, 10, "a"), (20, 10, "b"), (22, 10, "a")):
        if (x, z) in s.h and (x, z) not in s.taken and (x, z) not in s.reserved and s.h[(x, z)] >= 2:
            solid(s, [(x, z)])
            hang("c_crag_" + kind, x, z)
    # the lavender: rows on the terraces and the valley floor, cypresses at their ends
    for z in (14, 16, 17, 18):
        for x in range(14, 22):
            if (x, z) in s.h and (x, z) not in s.taken and (x, z) not in s.reserved and s.h[(x, z)] <= 4 and M.hsh(s.name, "lav", x, z) % 100 >= 20:
                tryput("flowers", x, z)
    for z in (1, 3, 11):
        for x in range(18, 23):
            if (x, z) in s.h and (x, z) not in s.taken and (x, z) not in s.reserved and M.hsh(s.name, "lav", x, z) % 100 >= 20:
                tryput("flowers", x, z)
    for z in (16, 17, 18):
        for x in range(0, 5):
            if (x, z) in s.h and (x, z) not in s.taken and (x, z) not in s.reserved and M.hsh(s.name, "lav", x, z) % 100 >= 20:
                tryput("wildflowers", x, z)
    for x, z in ((13, 15), (13, 18), (22, 15), (5, 19), (17, 12), (22, 19), (0, 15), (6, 3), (17, 3), (8, 5), (15, 5)):
        if (x, z) in s.h and (x, z) not in s.taken and (x, z) not in s.reserved:
            tryput("cypress", x, z)
    for x, z in ((12, 5), (16, 14), (20, 12), (18, 15), (15, 12), (4, 16), (14, 18)):   # none in front of the abbey
        if (x, z) in s.h and (x, z) not in s.taken and (x, z) not in s.reserved:
            tryput("tree_round_01", x, z)
    for x, z in ((8, 10), (13, 11), (14, 9), (10, 6), (18, 11)):
        if (x, z) in s.h and (x, z) not in s.taken and (x, z) not in s.reserved:
            tryput("boulders", x, z)
    for x, z in ((10, 12), (13, 12), (14, 14), (12, 15), (15, 15), (13, 18), (9, 19), (12, 19)):
        if (x, z) in s.h and (x, z) not in s.taken and (x, z) not in s.reserved:
            tryput("reeds_01", x, z)
    # cover in the south: the bathhouse's old well, and broken garden walls along the terrace edges
    for x, z, fam, yaw in ((16, 13, "c_well", 0), (15, 15, "wall_low", 0), (16, 15, "wall_mid", 0), (18, 15, "wall_low", 0),
                           (3, 16, "wall_mid", 0), (4, 17, "wall_low", 1)):
        if (x, z) in s.h and (x, z) not in s.taken and (x, z) not in s.reserved:
            if fam.startswith("c_"):                    # zero is the ground it stands on
                solid(s, [(x, z)])
                write_structure_prop(fam, 1)
                s.props.append(("res://scenes/explore/props/map_%s_1.tscn" % fam, (x, z), yaw, "Well%d" % len(s.props)))
            else:
                m.put(fam, x, z, yaw)
    m.road((7, 14), (7, 15), (9, 15), (10, 14), (11, 13), (12, 13), width=1)   # the path worn from the abbey door to the ford
    scatter_cover(s)
    s.arena_c = (8, 17)
    m.finish((8, 17), arena_r=3, planting=False)


# --- Deep forest miniboss: "The Sawmill Flume". A timber trestle flume carries a stream over a ravine, torn in the middle. ---
# The headpond sits on a rock shoulder (north-east). Its flume runs west along the ravine on log trestles (deck level 10: the
# water on one side, a plank walk on the other), turns south at the corner and runs on over the pond below; the run over the
# pond has fallen, its water spilling in a long fall from the broken end, a plank still bridging the gap. The sawmill stands on
# the plateau beside the ravine's foot; the ravine is the way under.

def sawmill_flume(name="miniboss_4"):
    m = Map(name, 23, "deep_forest", "miniboss", "The Sawmill Flume", "dusk")
    s = m.s
    s.d = 21
    s.h = {}
    land = Land(23, 21, "g5")                                  # the forest plateau
    land.rect("g10", 16, 0, 22, 9)                              # the rock shoulder, the headpond in it
    land.rect("s9", 17, 3, 20, 8)
    land.put("s9", (16, 5))
    land.put("g9", (16, 6), (16, 7), (16, 8))
    for z, lv in ((10, 9), (11, 8), (12, 7), (13, 6)):          # the way down off the shoulder
        land.rect("g%d" % lv, 20, z, 22, z)
    land.rect("g2", 7, 4, 15, 9)                                # the ravine: an arm under the run, an arm down to the south
    land.rect("g2", 3, 4, 8, 16)
    land.rect("w0", 3, 8, 7, 12)                                # the pond under the break
    land.rect("g3", 3, 17, 8, 17)                               # steps up out of its foot
    land.rect("g4", 3, 18, 8, 18)
    lay_land(m, land)
    s.exits = {"N1": M.side_cells(s, "N", 19), "S1": M.side_cells(s, "S", 14)}
    s.entries = {k: M.entry_cells(v, k[0]) for k, v in s.exits.items()}
    s.reserved = {c for k in s.exits for c in s.exits[k] + s.entries[k]}

    def hang(model, x, z, yaw=0):   # zero is the ground of level 1, whatever it stands over
        level = s.h.get((x, z), 0)
        write_structure_prop(model, level)
        s.props.append(("res://scenes/explore/props/map_%s_%d.tscn" % (model, level), (x, z), yaw, "%s%d" % (model.title().replace("_", ""), len(s.props))))

    def at(model, x, z, level, yaw=0):     # zero is the walking surface of `level`: a deck's piece
        ground = s.h.get((x, z), 0)
        stem = "map_%s_at%d_%d" % (model, level, ground)
        M.write_prop(os.path.join(PROPS, stem + ".tscn"), "res://scripts/explore/synty_prop.gd", stem.title().replace("_", ""),
                     [("kind", DECOR), ("footprint", M.vec_array([(0, 0)])),
                      ("pieces", json.dumps([["res://art/kit/props/map/%s.gltf" % model, {}, "", 0.0, (level - ground) * M.STEP / M.KIT_SCALE, 0.0, 0]])),
                      ("piece_scale", repr(M.KIT_SCALE))])
        s.props.append(("res://scenes/explore/props/%s.tscn" % stem, (x, z), yaw, "%s%d" % (stem.title().replace("_", ""), len(s.props))))

    def free(x, z):
        return (x, z) in s.h and (x, z) not in s.taken and (x, z) not in s.reserved

    def tryput(fam, x, z, yaw=0):
        refused = m.refused
        m.put(fam, x, z, yaw)
        m.refused = refused

    def stand(model, x, z, yaw=0):                              # a one-tile kit piece standing on its tile's ground
        if free(x, z):
            solid(s, [(x, z)])
            hang(model, x, z, yaw)

    # the headpond: water laid in its bed
    basin = [(x, z) for x in range(17, 21) for z in range(3, 9)] + [(16, 5)]
    solid(s, basin)
    for c in basin:
        hang("c_pond_9", *c)
    # the flume: deck cells, legs under them, trough and walk
    deck = {(x, z): 10 for x in range(5, 16) for z in (5, 6)}
    deck.update({(5, 7): 10, (6, 7): 10, (5, 12): 10, (5, 13): 10, (6, 12): 10, (6, 13): 10})
    deck.update({(6, z): 9 for z in (8, 9, 10, 11)})                  # the plank over the break, a step down
    legs = [(x, z) for x in (8, 11, 14) for z in (5, 6)] + [(5, 5), (5, 6), (6, 5), (6, 6), (5, 7), (6, 7), (5, 13), (6, 13)]
    solid(s, legs)
    for c in legs:
        hang("c_tr_leg", *c)
    for c, level in sorted(deck.items()):
        s.decks[c] = level
        s.bare.add((c[0] + 1000, c[1]))
    for x in range(5, 16):
        at("c_tr_flume", x, 5, 10)
    at("c_tr_flume", 5, 6, 10, 1)
    at("c_tr_end_s", 5, 7, 10, 0)
    for z in (12, 13):
        at("c_tr_flume_dry", 5, z, 10, 1)
    for c, level in sorted(deck.items()):
        if c[0] != 5 or c[1] in ():
            at("c_tr_deck", c[0], c[1], level)
    for (x, z), level in sorted(deck.items()):
        for side, dx, dz in (("n", 0, -1), ("s", 0, 1), ("w", -1, 0), ("e", 1, 0)):
            if (x + dx, z + dz) not in deck and (x, z) not in ((5, 5), (5, 6), (5, 7), (5, 12), (5, 13)) or                ((x, z) in ((5, 5), (5, 6), (5, 7), (5, 12), (5, 13)) and side in ("w",) and (x + dx, z + dz) not in deck):
                at("c_wrail_" + side, x, z, level)
    s.ladders.append(((16, 6), (15 + 1000, 6)))
    s.ladders.append(((7, 13), (6 + 1000, 13)))
    hang("c_ladder6", 7, 13)
    # what fell: broken legs and boards in the pond and on the ravine floor
    for x, z in ((4, 10), (7, 11), (6, 9)):
        hang("c_tr_fallen", x, z)
    hang("c_tr_fallen", 10, 7)
    # the sawmill on the plateau, door to the south, its log stack beside it
    solid(s, [(x, z) for x in (9, 10, 11) for z in (12, 13, 14)])
    hang("c_sawmill", 10, 13)
    m.check_floors([])
    stand("c_woodstack", 12, 15)
    stand("c_woodstack", 8, 19)
    stand("c_cart", 13, 16)
    # the charcoal burners' clearing on the west
    for fam, x, z, yaw in (("hut", 1, 10, 1), ("firepit", 3, 13, 0)):
        tryput(fam, x, z, yaw)
    # the forest: stands of mixed trees with open ground between, big ones toward the north, only young ones toward the camera
    for kind, cells in (("c_tree_tall", [(0, 1), (2, 3), (13, 1), (6, 2), (1, 6), (19, 15), (21, 18)]),
                        ("c_tree_broad", [(3, 0), (9, 1), (15, 2), (0, 4), (17, 13), (1, 19), (20, 17)]),
                        ("c_tree_dead", [(11, 3), (0, 8), (14, 12), (18, 19)]),
                        ("c_tree_young", [(2, 16), (5, 20), (16, 17), (20, 14), (13, 19), (0, 13)]),
                        ("c_tree_willow", [(2, 9), (9, 5)])):
        for x, z in cells:
            stand(kind, x, z)
    for x, z in ((2, 12), (14, 8), (12, 18), (4, 20), (15, 16), (8, 3)):
        if free(x, z):
            tryput("boulders", x, z)
    for x, z in ((9, 8), (10, 9), (14, 6), (12, 6), (8, 12), (8, 9)):
        if free(x, z):
            tryput("reeds_01", x, z)
    for x, z in ((6, 3), (10, 3), (4, 5), (12, 4)):
        stand("c_fern", x, z)
    scatter_cover(s)
    s.arena_c = (11, 17)
    m.finish((11, 17), arena_r=3, planting=False)


# --- Cliff terraces miniboss: "The Open Quarry". A pit dug into the mountain in benches, a treadwheel crane on its rim. --------------
# The pit opens south to the quarry road: its floor (level 2) lies under a lower bench (4) and an upper bench (6), the rim is level 8
# and the cut face behind rises to 10, with the block the stonecutters could not free stuck in a niche. Ramps climb the benches on
# the west and the east; a plank gantry (level 10) crosses the pit from rim to rim on timber trestles.

def quarry(name="quarry_1"):
    m = Map(name, 23, "cliff_terraces", "miniboss", "The Open Quarry", "noon")
    s = m.s
    s.d = 21
    s.h = {}
    land = Land(23, 21, "d8")                               # the rim: dust and spoil
    land.rect("g2", 0, 14, 22, 20)                          # the lowland road in the south
    land.rect("d4", 0, 14, 2, 20)
    land.rect("d4", 20, 14, 22, 20)
    land.put("d3", *[(3, z) for z in range(14, 21)] + [(19, z) for z in range(14, 21)])
    land.rect("s10", 4, 0, 18, 3)                           # the cut face
    land.put("d9", (4, 2))                                  # a step from the west rim up onto the top of the face
    land.rect("d6", 5, 4, 17, 13)                           # the upper bench
    land.rect("d4", 6, 6, 16, 13)                           # the lower bench
    land.rect("d2", 8, 8, 14, 13)                           # the pit floor
    land.rect("d6", 6, 3, 10, 3)                            # the niche the stuck block sits in
    land.rect("d6", 13, 4, 16, 7)                           # the crane's pad
    # ramps up the benches: floor to lower bench, lower to upper, upper to the rim (west); and the same on the east
    land.put("d3", (7, 13))
    land.put("d5", (6, 10))
    land.put("d7", (5, 7))
    land.put("d3", (15, 12))
    land.put("d5", (16, 8))
    land.put("d7", (17, 5))
    # the bites a real quarry has: a ragged edge on the benches, a collapsed corner
    land.put("d4", (5, 13), (17, 13), (9, 8), (13, 8))
    land.put("d2", (6, 13), (16, 13))
    land.put("d8", (17, 4), (5, 4))
    lay_land(m, land)
    s.exits = {"N1": M.side_cells(s, "N", 2), "S1": M.side_cells(s, "S", 11)}
    s.entries = {k: M.entry_cells(v, k[0]) for k, v in s.exits.items()}
    s.reserved = {c for k in s.exits for c in s.exits[k] + s.entries[k]}

    def hang(model, x, z, yaw=0):   # zero is the ground of level 1, whatever it stands over
        level = s.h.get((x, z), 0)
        write_structure_prop(model, level)
        s.props.append(("res://scenes/explore/props/map_%s_%d.tscn" % (model, level), (x, z), yaw, "%s%d" % (model.title().replace("_", ""), len(s.props))))

    def at(model, x, z, level):     # zero is the walking surface of `level`: a deck's piece
        ground = s.h.get((x, z), 0)
        stem = "map_%s_at%d_%d" % (model, level, ground)
        M.write_prop(os.path.join(PROPS, stem + ".tscn"), "res://scripts/explore/synty_prop.gd", stem.title().replace("_", ""),
                     [("kind", DECOR), ("footprint", M.vec_array([(0, 0)])),
                      ("pieces", json.dumps([["res://art/kit/props/map/%s.gltf" % model, {}, "", 0.0, (level - ground) * M.STEP / M.KIT_SCALE, 0.0, 0]])),
                      ("piece_scale", repr(M.KIT_SCALE))])
        s.props.append(("res://scenes/explore/props/%s.tscn" % stem, (x, z), 0, "%s%d" % (stem.title().replace("_", ""), len(s.props))))

    def tryput(fam, x, z, yaw=0):                       # a family where it fits, quietly skipped where it does not
        refused = m.refused
        m.put(fam, x, z, yaw)
        m.refused = refused

    def stand(model, x, z, yaw=0):                      # a one-tile kit piece on its tile's ground, blocking it
        if (x, z) in s.h and (x, z) not in s.taken and (x, z) not in s.reserved:
            solid(s, [(x, z)])
            write_structure_prop(model, 1)               # zero is this tile's own ground
            s.props.append(("res://scenes/explore/props/map_%s_1.tscn" % model, (x, z), yaw, "%s%d" % (model.title().replace("_", ""), len(s.props))))

    # the treadwheel crane on its pad, the stuck block in its niche, the stonecutters' lodge on the west rim
    solid(s, [(x, z) for x in (14, 15, 16) for z in (4, 5, 6)])
    hang("c_q_crane", 15, 5)
    usable_top(s, [(x, z) for x in (14, 15, 16) for z in (4, 5, 6)], 12, (15, 7), (15, 6))
    hang("c_lad_6_12", 15, 7)
    solid(s, [(x, 3) for x in (7, 8, 9)])
    hang("c_q_stuck", 8, 3)
    solid(s, [(x, z) for x in (1, 2, 3) for z in (6, 7, 8)])
    hang("c_q_lodge", 2, 7)
    # the gantry: a plank deck over the pit at level 10 on timber trestles, ladders up from each rim
    for x in (7, 11, 15):
        solid(s, [(x, 9)])
        hang("c_q_trestle", x, 9)
    deck = {(x, 9): 10 for x in range(5, 18)}
    for c, level in sorted(deck.items()):
        s.decks[c] = level
        s.bare.add((c[0] + 1000, c[1]))
        at("c_q_deck", c[0], c[1], level)
    for (x, z), level in sorted(deck.items()):
        for side, dx, dz in (("n", 0, -1), ("s", 0, 1)):
            at("c_wrail_" + side, x, z, level)
    s.ladders.append(((4, 9), (5 + 1000, 9)))
    s.ladders.append(((18, 9), (17 + 1000, 9)))
    stand("c_ladder_lean", 4, 8)
    stand("c_ladder_lean", 18, 8)
    # the gate on the quarry road
    solid(s, [(10, 17), (12, 17)])
    hang("c_q_gate", 11, 17)
    # the cut face: rock and wedge scars on its foot, scree where it has been breaking
    for x, kind in ((5, "a"), (11, "b"), (12, "a"), (13, "b"), (10, "a")):
        stand("c_scarp_" + kind, x, 4)
    for x, z, kind in ((4, 4, "a"), (4, 12, "b"), (18, 6, "a"), (18, 12, "b"), (19, 8, "a"), (3, 10, "b"), (21, 5, "a"), (20, 11, "b")):
        stand("c_crag_" + kind, x, z)
    # heaps of cut blocks where the work was: on the benches, the floor, the spoil
    for x, z in ((7, 5), (8, 11), (13, 11), (20, 7), (21, 9), (19, 12), (1, 12), (3, 12), (11, 15), (7, 16), (15, 16)):
        stand("c_q_blocks", x, z, (x + z) % 4)
    for model, x, z in (("c_cart", 12, 10), ("c_wreck", 10, 12), ("c_ladder_lean", 9, 10), ("c_woodstack", 5, 5), ("c_woodstack", 6, 12), ("c_fence", 17, 11)):
        stand(model, x, z)
    for x, z in ((0, 0), (1, 4), (21, 1), (22, 3), (20, 12), (2, 12), (0, 10), (22, 11), (17, 15), (5, 17), (14, 18)):
        if (x, z) in s.h and (x, z) not in s.taken and (x, z) not in s.reserved:
            tryput("pine", x, z)
    m.check_floors([])
    scatter_cover(s, grass_share=0.1, stone_share=0.04)
    s.arena_c = (11, 11)
    m.finish((11, 11), arena_r=3, planting=False)


# --- Ruined hill miniboss: "The Pilgrim's Climb". A hill in the north-east corner, a pilgrim road winding up it, a ruined hermitage on top. --
# No structure in the middle and no mirror: the weight is a cone of rock in one corner, banded into terraces of level 4, 6, 8 and a
# summit at 10, with an open meadow and a ruined chapel yard in the opposite corner. The road is a spiral: it starts at the south
# gate, circles the hill once and a half, passes the north exit on its way, and ends at the hermitage. Wayside shrines mark its turns.

def climb(name="waterfall_1"):
    import math
    m = Map(name, 23, "ruined_hill", "miniboss", "The Pilgrim's Climb", "noon")
    s = m.s
    s.d = 21
    s.h = {}
    cx, cz, fz = 15, 7, 0.85

    def hill(x, z):                                          # a smooth massif with a heavier shoulder on the west, a drop on the east
        d = math.hypot(x - cx, (z - cz) / fz)
        v = 10.4 - 0.78 * d + 3.2 * math.exp(-((x - 6) ** 2 + (z - 5) ** 2) / 16.0)
        v += 0.9 * math.sin(x * 0.9 + z * 0.5) + 0.7 * math.cos(x * 0.4 - z * 1.1)
        v += 3.0 * math.exp(-((x - 19) ** 2 + (z - 15) ** 2) / 10.0) + 2.4 * math.exp(-((x - 11) ** 2 + (z - 18) ** 2) / 9.0)
        if x >= 20 and z >= 9:
            v = max(v - 1.5, 2)
        return int(round(max(2, min(10, v))))

    def surf(x, z, lv):                                      # one surface on the whole hill: grass, the road alone is dirt
        return "g"

    land = Land(23, 21, "g2")
    for x in range(23):
        for z in range(21):
            lv = hill(x, z)
            land.c[(x, z)] = "%s%d" % (surf(x, z, lv), lv)
    feature = set()

    def put(code, cells):
        for c in cells:
            land.c[c] = code
            feature.add(c)

    rect = lambda x0, z0, x1, z1: [(x, z) for x in range(x0, x1 + 1) for z in range(z0, z1 + 1)]
    put("g10", rect(16, 2, 20, 6))                             # the hermitage's pad on the summit
    put("g10", rect(9, 1, 15, 5))                              # the bank round the hilltop pond
    put("s9", rect(10, 2, 14, 4))                              # the pond's bed
    put("g10", rect(7, 0, 9, 1))                               # where the road passes the north exit
    put("s5", rect(11, 5, 13, 6))                              # the middle pond
    put("s7", [(10, 5), (10, 6), (14, 5), (14, 6), (9, 6), (15, 6)])
    put("w0", rect(10, 7, 14, 11) + [(9, 9), (9, 10), (15, 9), (15, 10), (10, 12), (11, 12), (12, 12)])   # the lagoon under the falls
    # the road: from the south gate it climbs the west flank by arc length, cut into the slope, to the north exit and the pond's bank
    way = [(5, 20), (5, 17), (7, 14), (8, 11), (6, 8), (6, 5), (7, 3), (8, 1)]
    cells = []
    for (ax, az), (bx, bz) in zip(way, way[1:]):
        n = max(abs(bx - ax), abs(bz - az))
        for k in range(n):
            c = (round(ax + (bx - ax) * k / n), round(az + (bz - az) * k / n))
            if cells and c[0] != cells[-1][0] and c[1] != cells[-1][1]:
                cells.append((c[0], cells[-1][1]))
            if c not in cells:
                cells.append(c)
    cells.append((8, 1))
    levels = {}
    for i, c in enumerate(cells):
        levels[c] = int(round(2 + 8 * i / (len(cells) - 1)))
    for c, lv in levels.items():                              # a ledge: the road and its shoulders
        for dx, dz in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)):
            n = (c[0] + dx, c[1] + dz)
            if n in land.c and n not in feature and (n == c or n not in levels):
                land.c[n] = "%s%d" % ("r" if n == c else surf(n[0], n[1], lv), lv)
    pad = levels.get((6, 6), 6)
    put("d%d" % pad, rect(2, 4, 4, 7))
    for c in rect(4, 19, 6, 20):
        land.c[c] = "g2"
    lay_land(m, land)
    for c, v in (((21, 9), 5), ((21, 10), 4), ((21, 11), 3), ((22, 9), 4), ((22, 10), 3)):   # a ramp from the east meadow to the back pocket
        s.h[c] = v
    s.exits = {"N1": M.side_cells(s, "N", 8), "S1": M.side_cells(s, "S", 5)}
    s.entries = {k: M.entry_cells(v, k[0]) for k, v in s.exits.items()}
    s.reserved = {c for k in s.exits for c in s.exits[k] + s.entries[k]}

    def hang(model, x, z, yaw=0):   # zero is the ground of level 1, whatever it stands over
        level = s.h.get((x, z), 0)
        write_structure_prop(model, level)
        s.props.append(("res://scenes/explore/props/map_%s_%d.tscn" % (model, level), (x, z), yaw, "%s%d" % (model.title().replace("_", ""), len(s.props))))

    def stand(model, x, z, yaw=0, onroad=False):  # zero is the tile's own ground, the tile blocked
        if (x, z) in s.h and (x, z) not in s.taken and (x, z) not in s.reserved and (onroad or (x, z) not in levels):
            solid(s, [(x, z)])
            write_structure_prop(model, 1)
            s.props.append(("res://scenes/explore/props/map_%s_1.tscn" % model, (x, z), yaw, "%s%d" % (model.title().replace("_", ""), len(s.props))))

    def tryput(fam, x, z, yaw=0):
        refused = m.refused
        m.put(fam, x, z, yaw)
        m.refused = refused

    # the hermitage on the summit pad, its bell tower the tallest thing for miles
    solid(s, rect(17, 3, 19, 4))
    hang("c_hermit_tower", 18, 4)
    usable_top(s, rect(17, 3, 19, 4), 14, (18, 5), (18, 4))
    hang("c_lad_10_14", 18, 5)
    # the waters: the hilltop pond, the middle pond, the upper fall between them, the lower fall into the lagoon
    solid(s, rect(10, 2, 14, 4))
    for c in rect(10, 2, 14, 4):
        hang("c_pond_9", *c)
    solid(s, rect(11, 5, 13, 6))
    for c in rect(11, 5, 13, 6):
        hang("c_pond_hi", *c)
    for x in (11, 12, 13):
        hang("c_fall_hi", x, 5)
        hang("c_dam_fall", x, 7)
    # ruined gate arches over the road at two of its straights
    for frac in (0.35, 0.62):
        i = int(len(cells) * frac)
        c = cells[i]
        prev, nxt = cells[i - 1], cells[min(i + 1, len(cells) - 1)]
        along_z = abs(nxt[1] - prev[1]) >= abs(nxt[0] - prev[0])
        sides = [(c[0] - 1, c[1]), (c[0] + 1, c[1])] if along_z else [(c[0], c[1] - 1), (c[0], c[1] + 1)]
        if all(q in s.h and q not in s.taken for q in sides):
            stand("c_pil_arch", c[0], c[1], 0 if along_z else 1, onroad=True)
            s.blocked.discard(c)
            s.taken.discard(c)
            solid(s, sides)
    # wayside shrines beside the road
    for frac in (0.18, 0.5, 0.78):
        i = int(len(cells) * frac)
        for dx, dz in ((2, 0), (-2, 0), (0, 2), (0, -2), (1, 1), (-1, -1)):
            c = (cells[i][0] + dx, cells[i][1] + dz)
            if c in s.h and c not in s.taken and c not in levels and c not in s.reserved and abs(s.h[c] - levels[cells[i]]) <= 1:
                stand("c_shrine", c[0], c[1], (dx + 2 * dz) % 4)
                break
    # rock on the faces: ivy and roots at the foot of south-facing cliffs, crags on their lips
    for (x, z), lv in sorted(s.h.items()):
        h = M.hsh(name, "face", x, z) % 100
        if (x, z) in levels or (x, z) in s.taken or (x, z) in s.reserved or (2 <= x <= 5 and z == 7):   # the watch ruin's ladder foot stays open
            continue
        if s.h.get((x, z - 1), 0) >= lv + 2 and h < (42 if x < 6 or x > 19 else 24):
            stand("c_scarp_" + "abc"[h % 3], x, z)
        elif s.h.get((x, z + 1), 99) <= lv - 2 and lv >= 5 and h < (22 if x < 6 or x > 19 else 10):
            stand("c_crag_" + "ab"[h % 2], x, z)
    # the chapel yard in the south-west meadow: a ruined chapel's footing and its graves
    for fam, x, z, yaw in (("wall_mid", 1, 11, 0), ("wall_low", 2, 11, 0), ("wall_high", 3, 11, 0), ("wall_low", 1, 12, 1), ("wall_mid", 1, 13, 1)):
        tryput(fam, x, z, yaw)
    for x, z in ((2, 15), (3, 16), (1, 14), (9, 18), (12, 17), (17, 16), (19, 14)):
        stand("c_grave", x, z, (x + z) % 4)
    # the west flank's watch ruin, the east cloister, the well and cart of the meadow: something to see on every side
    wl = s.h.get((3, 5), 6)
    solid(s, rect(2, 4, 4, 6))
    hang("c_watch_ruin_%d" % wl, 3, 5)
    usable_top(s, rect(2, 4, 4, 6), wl + 4, (3, 7), (3, 6))
    hang("c_lad_%d_%d" % (wl, wl + 4), 3, 7)
    for fam, x, z, yaw in (("arcade", 21, 11, 1), ("arcade", 21, 14, 1), ("wall_mid", 18, 18, 1), ("wall_low", 12, 20, 0), ("wall_mid", 13, 20, 0)):
        tryput(fam, x, z, yaw)
    stand("c_well", 8, 17)
    stand("c_cart", 7, 18)
    stand("c_woodstack", 5, 15)
    stand("c_fence", 14, 14)
    # trees only in the meadow, in two stands with open ground between, willows over the lagoon, a few dead ones on the mounds
    for model, x, z in (("c_tree_willow", 9, 8), ("c_tree_willow", 15, 11), ("c_tree_willow", 9, 11), ("c_tree_broad", 2, 18), ("c_tree_broad", 3, 19),
                        ("c_tree_young", 1, 16), ("c_tree_broad", 16, 18), ("c_tree_young", 17, 19), ("c_tree_dead", 19, 15), ("c_tree_dead", 11, 18),
                        ("c_tree_dead", 2, 12)):
        stand(model, x, z)
    for x, z in ((9, 12), (15, 12), (8, 9), (16, 8), (10, 13), (14, 13), (9, 14), (15, 14)):
        if (x, z) in s.h and (x, z) not in s.taken and (x, z) not in s.reserved:
            tryput("reeds_01", x, z)
    for x, z in ((6, 16), (8, 14), (13, 14), (18, 15), (4, 17), (16, 13)):
        if (x, z) in s.h and (x, z) not in s.taken and (x, z) not in s.reserved and (x, z) not in levels:
            tryput("boulders", x, z)
    for fam, x, z, yaw in (("wall_mid", 16, 2, 0), ("wall_low", 17, 2, 0), ("wall_high", 20, 2, 0), ("wall_low", 20, 3, 1), ("wall_mid", 20, 6, 1),
                           ("wall_low", 16, 6, 0), ("wall_mid", 17, 6, 0), ("wall_low", 19, 6, 0), ("wall_mid", 16, 3, 1)):
        tryput(fam, x, z, yaw)
    for x, z in ((19, 2), (18, 2), (17, 6), (20, 5)):
        stand("c_grave", x, z, (x + z) % 4)
    for x in range(9, 16):
        for z in (1, 5):
            if (x, z) in s.h and (x, z) not in s.taken and (x, z) not in s.reserved and M.hsh(name, "lav", x, z) % 100 >= 25:
                tryput("wildflowers", x, z)
    for x, z in ((7, 0), (8, 0), (9, 0), (7, 1), (9, 1), (16, 0), (17, 0), (18, 1), (19, 0), (20, 1), (21, 3), (14, 6), (15, 5)):
        if (x, z) in s.h and (x, z) not in s.taken and (x, z) not in s.reserved and (x, z) not in levels:
            tryput("wildflowers" if (x + z) % 2 else "flowers", x, z)
    m.check_floors([])
    scatter_cover(s)
    s.arena_c = (10, 15)
    m.finish((10, 15), arena_r=3, planting=False)


# --- Cliff crossroads: "The Old Crossroads". Four ways meet in the air, on a rock in a gorge, under its gate fortress. ------

def junction_1():
    m = Map("junction_1", 23, "cliff_terraces", "junction", "The Old Crossroads", "noon")
    s = m.s
    s.d = 21
    s.h = {}
    land = Land(23, 21)
    land.rect("g2", 0, 0, 22, 20)                   # the gorge floor, far down
    # the north cliffs, crags climbing at their corners
    land.rect("g8", 0, 0, 22, 2)
    land.rect("g9", 0, 0, 3, 1)
    land.rect("g9", 19, 0, 22, 1)
    land.put("g10", (0, 0), (1, 0), (22, 0))
    # the west and east walls of the gorge
    land.rect("g7", 0, 3, 3, 16)
    land.rect("g7", 19, 3, 22, 16)
    land.put("g8", (0, 5), (0, 6), (1, 5), (22, 6), (22, 7), (21, 6), (0, 14), (22, 14))
    # the near side, lower and opened either side of the way in, so the gorge is seen
    land.rect("g5", 0, 17, 3, 20)
    land.rect("g5", 19, 17, 22, 20)
    land.rect("g5", 8, 18, 14, 20)
    land.put("g6", (0, 20), (22, 20), (0, 19))
    # the rock in the middle
    land.rect("g6", 8, 7, 14, 13)
    # the water: pools under the falls, a stream away to the south on either side
    land.rect("w0", 5, 3, 7, 4)
    land.rect("w0", 15, 3, 17, 4)
    land.put("w0", (6, 5), (16, 5), (4, 18), (4, 19), (4, 20), (5, 19), (5, 20), (18, 18), (18, 19), (18, 20), (17, 19), (17, 20),
             (10, 5), (11, 5), (12, 5), (11, 4))
    land.rect("w0", 5, 6, 5, 12)                    # the stream along the gorge floor, under the side bridges
    land.rect("w0", 17, 6, 17, 12)
    # the ways
    land.rect("r6", 9, 11, 13, 11)
    land.rect("r6", 11, 9, 11, 13)
    land.rect("r7", 0, 10, 3, 10)
    land.rect("r7", 19, 10, 22, 10)
    land.rect("r8", 11, 0, 11, 2)
    land.rect("r5", 11, 18, 11, 20)
    lay_land(m, land)
    built = {(4, 13): 6, (4, 14): 5, (4, 15): 4, (4, 16): 3,          # down the west wall to the floor
             (18, 13): 6, (18, 14): 5, (18, 15): 4, (18, 16): 3,      # and the east
             (7, 13): 5, (7, 14): 4, (7, 15): 3,                                   # up the rock from the floor
             (8, 17): 4, (7, 17): 3, (14, 17): 4, (15, 17): 3,        # down from the near side
             (8, 12): 7, (8, 11): 8, (8, 10): 9, (14, 12): 7, (14, 11): 8, (14, 10): 9}        # up the fortress towers
    for c, level in built.items():
        s.h[c] = level
        s.bare.add(c)
        s.taken.add(c)
        s.road.discard(c)
        s.surfaces.pop(c, None)
        write_structure_prop("m_block%d" % level, level)
        s.props.append(("res://scenes/explore/props/map_m_block%d_%d.tscn" % (level, level), c, 0, "Block%d" % len(s.props)))

    s.exits = {"N1": M.side_cells(s, "N", 11), "S1": M.side_cells(s, "S", 11), "W1": M.side_cells(s, "W", 10), "E1": M.side_cells(s, "E", 10)}
    s.entries = {k: M.entry_cells(v, k[0]) for k, v in s.exits.items()}
    s.reserved = {c for k in s.exits for c in s.exits[k] + s.entries[k]}

    def hang(name, x, z, yaw=0):   # zero is the ground of level 1, whatever it stands over
        level = s.h.get((x, z), 0)
        write_structure_prop(name, level)
        s.props.append(("res://scenes/explore/props/map_%s_%d.tscn" % (name, level), (x, z), yaw, "%s%d" % (name.title().replace("_", ""), len(s.props))))

    def at(name, x, z, level):     # zero is the walking surface of `level`: a deck's piece
        ground = s.h.get((x, z), 0)
        stem = "map_%s_at%d_%d" % (name, level, ground)
        M.write_prop(os.path.join(PROPS, stem + ".tscn"), "res://scripts/explore/synty_prop.gd", stem.title().replace("_", ""),
                     [("kind", DECOR), ("footprint", M.vec_array([(0, 0)])),
                      ("pieces", json.dumps([["res://art/kit/props/map/%s.gltf" % name, {}, "", 0.0, (level - ground) * M.STEP / M.KIT_SCALE, 0.0, 0]])),
                      ("piece_scale", repr(M.KIT_SCALE))])
        s.props.append(("res://scenes/explore/props/%s.tscn" % stem, (x, z), 0, "%s%d" % (stem.title().replace("_", ""), len(s.props))))

    # the four bridges to the rock; the near one climbs from the low side
    bridges = {(x, z): 6 for x in range(4, 8) for z in (9, 10, 11)}
    bridges.update({(x, z): 6 for x in range(15, 19) for z in (9, 10, 11)})
    bridges.update({(x, z): 7 if z in (3, 4) else 6 for x in (10, 11, 12) for z in (3, 4, 5, 6)})
    bridges.update({(x, z): level for x in (10, 11, 12) for z, level in ((14, 6), (15, 6), (16, 5), (17, 5))})
    for c, level in sorted(bridges.items()):
        s.decks[c] = level
        s.bare.add((c[0] + 1000, c[1]))
        at("c_slab", c[0], c[1], level)
    for (x, z), level in sorted(bridges.items()):
        for side, dx, dz in (("w", -1, 0), ("e", 1, 0), ("n", 0, -1), ("s", 0, 1)):
            n = (x + dx, z + dz)
            if n not in bridges and abs(s.h.get(n, 0) - level) > 1:
                at("c_rail_" + side, x, z, level)
    for z in (9, 11):
        at("c_arch4", 4, z, 6)
        at("c_arch4", 15, z, 6)
    # the gate fortress at the back of the rock
    towers = [(x, z) for x in (8, 9, 13, 14) for z in (8, 9)]
    for cell in towers:
        s.h[cell] = 10
        s.bare.add(cell)
        s.taken.add(cell)
        s.road.discard(cell)
        s.surfaces.pop(cell, None)
    solid(s, [(x, 7) for x in (8, 9, 13, 14)])
    for x in (10, 11, 12):                           # the walk over the gate, tower to tower
        s.decks[(x, 8)] = 10
        s.bare.add((x + 1000, 8))
    hang("c_gatefort", 11, 8)
    # the falls
    for x in (6, 16):
        solid(s, [(x, z) for z in (0, 2)])           # the river on the cliff top; z 1 is its ford
        hang("c_falls", x, 3)
    # rock standing out of the walls and under the middle one
    for x, z, kind in ((4, 5, "a"), (4, 7, "b"), (18, 5, "a"), (18, 7, "b"), (4, 12, "a"), (18, 12, "a"), (8, 6, "a"), (14, 6, "a"),
                       (9, 14, "b"), (13, 14, "a"), (15, 7, "b"), (15, 13, "a"), (7, 8, "a"), (9, 3, "b"), (13, 3, "b"), (3, 17, "b")):
        if (x, z) in s.h and (x, z) not in s.taken and (x, z) not in s.reserved:
            solid(s, [(x, z)])
            hang("c_crag_" + kind, x, z)
    # where the ways meet: the sign and the lantern in the plaza, an old offering chest under the gate tower
    m.put("direction_sign_01", 12, 12)
    m.put("torch_01", 9, 13)
    m.put("crate_stack", 9, 10)
    # what is left of the chapel down on the floor
    for x, z, kind, yaw in ((6, 7, "wall_mid", 1), (6, 8, "wall_low", 1), (16, 8, "wall_high", 1), (16, 7, "wall_low", 1)):
        m.put(kind, x, z, yaw)
    for x, z in ((1, 3), (3, 1), (20, 3), (1, 8), (21, 9), (1, 13), (21, 13), (2, 16), (20, 16), (1, 18), (21, 18), (8, 1), (15, 1)):
        if (x, z) not in s.taken and (x, z) not in s.reserved:
            m.put("pine", x, z)
    for x, z in ((2, 6), (20, 5), (5, 17), (17, 15), (9, 18), (13, 19), (6, 10), (16, 10), (2, 19)):
        if (x, z) not in s.taken and (x, z) not in s.reserved:
            m.put("boulders", x, z)
    for x, z in ((5, 5), (7, 5), (15, 5), (17, 5), (3, 20), (6, 20), (16, 20), (13, 4)):
        if (x, z) in s.h and (x, z) not in s.taken and (x, z) not in s.reserved:
            m.put("reeds_01", x, z)
    climb = list(built) + towers + [(11, 12), (6, 11), (16, 11), (2, 10), (20, 10), (11, 1), (11, 19)]
    m.check_floors(climb)
    scatter_cover(s)
    s.arena_c = (11, 11)
    m.finish((11, 11), arena_r=3, planting=False)


# --- Deep forest: "The Oak Through the Chapel". A great oak has split a forest chapel; outlaws keep their loot in it. --------

def forest_1():
    m = Map("forest_1", 23, "deep_forest", "treasure", "The Oak Through the Chapel", "dusk")
    s = m.s
    s.d = 21
    s.h = {}
    land = Land(23, 21)
    land.rect("g3", 0, 0, 22, 20)                   # the chapel's floor
    land.rect("g4", 0, 0, 7, 3)                     # the wood rising behind
    land.rect("g4", 15, 0, 22, 8)                   # the spring's terrace
    land.rect("g5", 0, 0, 2, 1)
    land.rect("g5", 20, 0, 22, 2)
    land.rect("g4", 7, 8, 9, 9)                     # the floor heaved by the roots
    land.rect("g4", 13, 7, 14, 9)
    land.put("g4", (6, 13), (6, 14), (7, 14), (14, 14), (15, 14), (15, 15))
    land.rect("g2", 0, 18, 2, 20)
    land.rect("g2", 20, 19, 22, 20)
    land.rect("g1", 16, 9, 20, 16)                  # the fallen floor: the crypt
    land.put("g2", (16, 12), (16, 13), (17, 9), (17, 16), (16, 15), (15, 11), (15, 12))
    land.put("w0", (18, 9), (18, 10), (19, 14))
    land.rect("w0", 18, 11, 20, 13)
    # the ways
    land.rect("r3", 10, 11, 12, 20)
    land.rect("r3", 0, 16, 9, 16)
    land.rect("r3", 13, 18, 19, 18)
    land.rect("r3", 20, 18, 22, 18)
    land.rect("r4", 3, 0, 3, 3)
    lay_land(m, land)

    stairs = {(3, 11): 4, (3, 10): 5, (3, 9): 6, (3, 8): 7}      # stone, up the bell tower
    roots = {(16, 6): 5, (15, 6): 6, (14, 6): 7}                 # root, up into the oak's fork
    for c, level, name in [(c, v, "m_block") for c, v in stairs.items()] + [(c, v, "c_root") for c, v in roots.items()]:
        s.h[c] = level
        s.bare.add(c)
        s.taken.add(c)
        s.road.discard(c)
        s.surfaces.pop(c, None)
        piece = "%s%d" % (name, level)
        write_structure_prop(piece, level)
        s.props.append(("res://scenes/explore/props/map_%s_%d.tscn" % (piece, level), c, 0, "Step%d" % len(s.props)))

    s.exits = {"N1": M.side_cells(s, "N", 3), "S1": M.side_cells(s, "S", 11), "W1": M.side_cells(s, "W", 16), "E1": M.side_cells(s, "E", 18)}
    s.entries = {k: M.entry_cells(v, k[0]) for k, v in s.exits.items()}
    s.reserved = {c for k in s.exits for c in s.exits[k] + s.entries[k]}

    def hang(name, x, z, yaw=0):   # zero is the ground of level 1, whatever it stands over
        level = s.h.get((x, z), 0)
        write_structure_prop(name, level)
        s.props.append(("res://scenes/explore/props/map_%s_%d.tscn" % (name, level), (x, z), yaw, "%s%d" % (name.title().replace("_", ""), len(s.props))))

    def free(cells):
        return [c for c in cells if c in s.h and c not in s.taken and c not in s.reserved]

    # the two floors up top: the bell tower and the oak's fork, and the fallen trunk between them
    tops = [(x, z) for x in (2, 3, 4) for z in (6, 7)] + [(x, z) for x in range(9, 14) for z in (5, 6)]
    for cell in tops:
        s.h[cell] = 8
        s.bare.add(cell)
        s.taken.add(cell)
        s.road.discard(cell)
        s.surfaces.pop(cell, None)
    solid(s, [(x, 5) for x in (2, 3, 4)])
    solid(s, [(x, z) for x in range(8, 15) for z in range(1, 5)])
    for x in range(5, 9):
        s.decks[(x, 6)] = 8
        s.bare.add((x + 1000, 6))
    hang("c_belltower", 3, 6)
    hang("c_oak", 11, 3)
    hang("c_log", 5, 6)
    solid(s, [(8, 12), (14, 12)])
    hang("c_rootarch", 11, 12)
    # the outlaws' roost, east of the open middle: a high floor reached from the oak's fork, a low one over the pool,
    # rope bridges between them and a ladder up from the front: a loop with the fallen trunk and the bell tower
    def at(name, x, z, level):     # zero is the walking surface of `level`
        ground = s.h.get((x, z), 0)
        stem = "map_%s_at%d_%d" % (name, level, ground)
        M.write_prop(os.path.join(PROPS, stem + ".tscn"), "res://scripts/explore/synty_prop.gd", stem.title().replace("_", ""),
                     [("kind", DECOR), ("footprint", M.vec_array([(0, 0)])),
                      ("pieces", json.dumps([["res://art/kit/props/map/%s.gltf" % name, {}, "", 0.0, (level - ground) * M.STEP / M.KIT_SCALE, 0.0, 0]])),
                      ("piece_scale", repr(M.KIT_SCALE))])
        s.props.append(("res://scenes/explore/props/%s.tscn" % stem, (x, z), 0, "%s%d" % (stem.title().replace("_", ""), len(s.props))))

    ropes = {(13, 7): (8, "x"), (14, 7): (8, "x"), (16, 10): (7, "z"), (16, 11): (7, "z"), (16, 12): (6, "z")}
    lofts = {(x, z): 8 for x in (15, 16, 17) for z in (7, 8, 9)}
    lofts.update({(x, z): 6 for x in (16, 17, 18) for z in (13, 14, 15)})
    lofts.update({c: v[0] for c, v in ropes.items()})
    for c, level in lofts.items():
        s.decks[c] = level
        s.bare.add((c[0] + 1000, c[1]))
    for (x, z), (level, along) in ropes.items():
        at("c_rope_" + along, x, z, level)
    hang("c_roost_hi", 16, 8)
    hang("c_roost_low", 17, 14)
    s.ladders.append(((17, 16), (1017, 15)))
    s.taken.add((17, 16))
    hang("c_ladder6", 17, 16)
    # the great stump they eat at, a step up from the roots beside it
    stump = [(x, z) for x in (3, 4, 5) for z in (12, 13, 14)]
    for cell in stump:
        s.h[cell] = 5
        s.bare.add(cell)
        s.road.discard(cell)
        s.surfaces.pop(cell, None)
    s.taken |= set(stump) - {(3, 12)}
    hang("c_stump", 4, 13)
    solid(s, [(18, 6), (18, 8)])                     # the spring's run; z 7 is its ford
    hang("c_spring", 18, 9)
    # the chapel: its tall windows behind, broken walls down the sides, the doorway in front
    for x, kind in ((4, "m_pier"), (5, "m_window_tall"), (6, "m_window_tall"), (7, "m_pier"),
                    (15, "m_pier"), (16, "m_window_tall"), (17, "m_window_tall"), (18, "m_pier")):
        m.put(kind, x, 2)
    for x, z, kind, yaw in ((1, 8, "wall_high", 1), (1, 9, "wall_mid", 1), (1, 10, "wall_low", 1), (1, 13, "wall_mid", 1), (1, 14, "wall_high", 1),
                            (21, 9, "wall_high", 1), (21, 10, "wall_mid", 1), (21, 13, "wall_low", 1), (21, 14, "wall_mid", 1), (21, 15, "wall_low", 1),
                            (6, 17, "wall_low", 0), (7, 17, "wall_mid", 0), (8, 17, "wall_high", 0), (9, 17, "wall_mid", 0),
                            (13, 17, "wall_mid", 0), (14, 17, "wall_high", 0), (15, 17, "wall_low", 0)):
        m.put(kind, x, z, yaw)
    # trees of different shapes among the pines, young ones only toward the front so the view stays open
    for name, cells in (("c_tree_broad", [(1, 2), (5, 0), (19, 9), (22, 6), (0, 11)]),
                        ("c_tree_tall", [(2, 3), (19, 15), (15, 0), (22, 3), (0, 7)]),
                        ("c_tree_dead", [(7, 0), (20, 4), (0, 14)]),
                        ("c_tree_willow", [(20, 10), (20, 16)]),
                        ("c_tree_young", [(2, 15), (1, 18), (6, 19), (21, 19), (7, 4), (15, 4), (20, 7)])):
        for c in cells:
            if free([c]):
                write_structure_prop(name, 1)   # no offset: the tree stands on its tile's own ground
                solid(s, [c])
                s.props.append(("res://scenes/explore/props/map_%s_1.tscn" % name, c, M.hsh(s.name, name, *c) % 4, "Tree%d" % len(s.props)))
    # the outlaws' hoard down by the water, rubble, the wood closing in
    for name, cells in (("crate_stack", [(17, 14), (5, 4), (3, 12)]),
                        ("rubble", [(5, 9), (8, 19), (17, 10)]),
                        ("pine", [(0, 0), (1, 2), (0, 4), (2, 3), (5, 0), (7, 0), (9, 0), (13, 0), (15, 0), (17, 0), (19, 1), (21, 0), (22, 3),
                                  (20, 4), (22, 6), (21, 7), (0, 7), (0, 11), (0, 14), (22, 11), (22, 15), (0, 19), (2, 19), (4, 19),
                                  (18, 20), (21, 20), (6, 1), (16, 4), (22, 1)]),
                        ("boulders", [(9, 8), (13, 15), (20, 8), (2, 12), (17, 19)]),
                        ("reeds_01", [(17, 11), (17, 13), (20, 14), (17, 12), (19, 9)])):
        for c in cells:
            if free([c]):
                m.put(name, *c)
    climb = list(stairs) + list(roots) + tops + [c for c in stump if c != (3, 12)] + [(11, 7), (11, 12), (18, 7), (19, 16), (2, 16), (20, 18), (3, 1)]
    m.check_floors(climb)
    scatter_cover(s, grass_share=0.2)
    s.arena_c = (11, 10)
    m.finish((11, 10), arena_r=3, planting=False)


# --- Village basin: "Market Day at the Great Mill". A mill race splits a stepped village; the mill still turns. -------------

def village_1():
    m = Map("village_1", 26, "village_basin", "shop", "The Great Mill", "noon")   # owner 2027-01-01: a country at war, no market day   # village maps are 26 x 26 (owner)
    s = m.s
    s.streets = True                                 # every road here is a street: painted whichever exits are open
    s.h = {}
    land = Land(26, 26)
    land.rect("g3", 0, 0, 25, 25)                   # the square's step
    land.rect("g5", 0, 0, 25, 4)                    # the church step behind
    land.rect("g5", 0, 5, 7, 5)
    land.rect("g5", 20, 5, 25, 5)
    land.rect("g2", 0, 21, 25, 25)                  # the low step in front
    land.rect("g6", 0, 0, 0, 2)
    land.rect("g6", 25, 0, 25, 1)
    # the race: from the weir south, west along the mill's front, south through the square into the washing pool
    land.rect("w0", 18, 4, 18, 10)
    land.rect("w0", 13, 10, 17, 10)
    land.rect("w0", 13, 10, 13, 18)
    land.rect("w0", 11, 19, 15, 21)
    land.put("w0", (10, 21), (16, 20))
    # lanes one tile wide: the cross street over the race, up to the tavern's door, out to the shop and the smithy, and
    # on to the four ways out of the village
    land.rect("r3", 0, 14, 18, 14)
    land.rect("r3", 11, 9, 11, 13)
    land.rect("r3", 8, 7, 8, 20)
    land.rect("r2", 8, 21, 8, 25)
    land.rect("r3", 4, 15, 4, 20)
    land.rect("r3", 5, 20, 7, 20)
    land.rect("r3", 18, 15, 18, 19)
    land.rect("r3", 19, 19, 25, 19)
    land.rect("r3", 21, 13, 21, 18)
    land.rect("r3", 5, 7, 7, 7)
    land.rect("r5", 8, 0, 8, 5)
    land.rect("r5", 5, 5, 7, 5)
    # the other eight ways out (the hub can be asked for any of the twelve exits): a lane to each
    for r, x0, z0, x1, z1 in (("r5", 1, 0, 1, 4), ("r5", 2, 4, 7, 4), ("r5", 15, 0, 15, 4), ("r5", 9, 4, 14, 4),
                              ("r5", 0, 3, 1, 3), ("r3", 1, 15, 1, 20), ("r2", 0, 21, 2, 21), ("r2", 2, 22, 2, 25),
                              ("r3", 18, 20, 18, 20), ("r2", 18, 21, 18, 25), ("r2", 19, 23, 25, 23),
                              ("r3", 24, 7, 25, 7), ("r3", 24, 8, 24, 13), ("r3", 21, 13, 23, 13)):
        land.rect(r, x0, z0, x1, z1)
    lay_land(m, land)

    stairs = {(19, 15): 4, (19, 14): 5, (19, 13): 6, (19, 12): 7,     # up to the gallery by the tall house
              (4, 6): 4, (5, 6): 4}                                    # down from the church step
    for c, level in stairs.items():
        s.h[c] = level
        s.bare.add(c)
        s.taken.add(c)
        s.road.discard(c)
        s.surfaces.pop(c, None)
        write_structure_prop("m_block%d" % level, level)
        s.props.append(("res://scenes/explore/props/map_m_block%d_%d.tscn" % (level, level), c, 0, "Block%d" % len(s.props)))
    s.road.add((5, 6))                               # not painted (a stair block covers it): it only joins the lane

    s.exits = {"N1": M.side_cells(s, "N", 8), "S1": M.side_cells(s, "S", 8), "W1": M.side_cells(s, "W", 14), "E1": M.side_cells(s, "E", 19)}
    for name, k in (("N0", 1), ("N2", 15), ("S0", 18), ("S2", 2), ("W0", 21), ("W2", 3), ("E0", 7), ("E2", 23)):
        s.exits[name] = M.side_cells(s, name[0], k)
    s.entries = {k: M.entry_cells(v, k[0]) for k, v in s.exits.items()}
    s.reserved = {c for k in s.exits for c in s.exits[k] + s.entries[k]}

    def hang(name, x, z, yaw=0):   # zero is the ground of level 1, whatever it stands over
        level = s.h.get((x, z), 0)
        write_structure_prop(name, level)
        s.props.append(("res://scenes/explore/props/map_%s_%d.tscn" % (name, level), (x, z), yaw, "%s%d" % (name.title().replace("_", ""), len(s.props))))

    def at(name, x, z, level):     # zero is the walking surface of `level`
        ground = s.h.get((x, z), 0)
        stem = "map_%s_at%d_%d" % (name, level, ground)
        M.write_prop(os.path.join(PROPS, stem + ".tscn"), "res://scripts/explore/synty_prop.gd", stem.title().replace("_", ""),
                     [("kind", DECOR), ("footprint", M.vec_array([(0, 0)])),
                      ("pieces", json.dumps([["res://art/kit/props/map/%s.gltf" % name, {}, "", 0.0, (level - ground) * M.STEP / M.KIT_SCALE, 0.0, 0]])),
                      ("piece_scale", repr(M.KIT_SCALE))])
        s.props.append(("res://scenes/explore/props/%s.tscn" % stem, (x, z), 0, "%s%d" % (stem.title().replace("_", ""), len(s.props))))

    def stand(name, x, z, yaw=0, blocks=True):   # a thing standing on its own tile's ground
        if (x, z) in s.reserved:                 # a way out stays clear
            return
        write_structure_prop(name, 1)
        if blocks:
            solid(s, [(x, z)])
        else:
            s.taken.add((x, z))
        s.props.append(("res://scenes/explore/props/map_%s_1.tscn" % name, (x, z), yaw, "%s%d" % (name.title().replace("_", ""), len(s.props))))

    # the buildings: the great mill is the tavern; the shop and the smithy stand either side of the square, facing the camera
    solid(s, [(x, z) for x in range(10, 17) for z in range(5, 9)])
    hang("c_mill", 13, 6)
    hang("c_wheel", 16, 10)
    solid(s, [(x, z) for x in (17, 18, 19) for z in range(0, 4)])
    hang("c_weir", 18, 4)
    # (thatch = not enterable, turned side-on; the smithy is the long red house by the stairs)
    for name, x0, z0, x1, z1 in (("c_church", 3, 1, 5, 3), ("c_house_shop", 3, 16, 5, 18), ("c_house_smith", 20, 8, 22, 12)):
        solid(s, [(x, z) for x in range(x0, x1 + 1) for z in range(z0, z1 + 1)])
        hang(name, (x0 + x1) // 2, (z0 + z1) // 2)
    for name, x0, z0 in (("c_house_thatch_e", 2, 8), ("c_house_burnt", 20, 1)):   # the west thatch burnt out in the war
        solid(s, [(x, z) for x in range(x0, x0 + 4) for z in range(z0, z0 + 4)])
        hang(name, x0 + 1, z0 + 1)
    for name, x, z, door in (("c_sign_tavern", 13, 6, (11, 8)), ("c_sign_shop", 4, 17, (4, 18)), ("c_sign_smithy", 21, 10, (21, 12))):
        hang(name, x, z)
        s.interact.append(("door_%s" % name.rsplit("_", 1)[1], door))
    # the balcony: up the stairs and along the mill's east end over the wheel. Nothing stands in front
    # of the tavern's door or sign (a walk across the whole front hid them)
    walks = {(19, z): 8 for z in (9, 10, 11)}
    walks.update({(x, 9): 8 for x in (15, 16, 17, 18)})
    for c, level in sorted(walks.items()):
        s.decks[c] = level
        s.bare.add((c[0] + 1000, c[1]))
        at("c_board", c[0], c[1], level)
    joined = set(walks) | {(19, 12)}
    for (x, z), level in sorted(walks.items()):
        for side, dx, dz in (("w", -1, 0), ("e", 1, 0), ("n", 0, -1), ("s", 0, 1)):
            if (x + dx, z + dz) not in joined and not (side == "n" and x <= 16 and z == 9) and not (side == "e" and x == 19):
                at("c_wrail_" + side, x, z, level)
    for c in ((19, 10), (15, 9)):
        at("c_post", c[0], c[1], walks[c])
    for z in (14, 17):                               # the two low bridges over the race
        s.decks[(13, z)] = 3
        s.bare.add((1013, z))
        at("c_footbridge", 13, z, 3)

    # market day, round the edges of the square so the middle and the streets stay open
    # the war (owner 2027-01-01): bread still sold, the cloth stalls gone to the tents of those who fled here, stakes at the road
    for name, x, z in (("c_stall_bread", 7, 12), ("c_gq_tent", 15, 17), ("c_stall_bread", 17, 12), ("c_well", 9, 13), ("c_cart", 6, 16),
                       ("c_gq_tent", 11, 17), ("c_gq_tent", 5, 14), ("c_cw_chevfrise", 10, 24), ("c_cw_chevfrise", 11, 24),
                       ("c_cw_chevfrise", 15, 24), ("c_cw_chevfrise", 16, 24)):
        stand(name, x, z)
    for x in (12, 14):                                   # the banners: decoration, the square stays open (explore_test: marker (13, 14))
        stand("c_hk_banner", x, 12, blocks=False)
    for x in range(19, 25):                              # ash round the burnt house
        for z in range(0, 6):
            if not (20 <= x <= 23 and 1 <= z <= 4) and (x, z) in s.h and (x, z) not in s.taken and (x, z) not in s.reserved and M.hsh(s.name, "ash", x, z) % 3:
                stand("c_bh_ash_" + "abcd"[M.hsh(s.name, "ak", x, z) % 4], x, z, M.hsh(s.name, "ay", x, z) % 4, blocks=False)
    for x, z in ((24, 8), (24, 10)):
        stand("c_washing", x, z, 0, blocks=False)
    for x, z in ((6, 1), (6, 3), (12, 2), (13, 3), (14, 1)):
        stand("c_grave", x, z)
    for name, cells in (("c_tree_broad", [(0, 3), (11, 2), (25, 10), (0, 7)]),
                        ("c_tree_tall", [(1, 0), (15, 0), (25, 4)]),
                        ("c_tree_willow", [(9, 22), (17, 22)]),
                        ("c_tree_young", [(0, 23), (2, 22), (23, 23), (25, 23), (25, 16), (0, 12), (0, 18), (13, 23)])):
        for c in cells:
            if c in s.h and c not in s.taken and c not in s.reserved:
                name_c = "c_tree_dead" if 16 <= c[0] and c[1] <= 8 else name   # the trees by the burnt house stand dead
                write_structure_prop(name_c, 1)
                solid(s, [c])
                s.props.append(("res://scenes/explore/props/map_%s_1.tscn" % name_c, c, M.hsh(s.name, name, *c) % 4, "Tree%d" % len(s.props)))
    for name, cells in (("crate_stack", [(15, 11), (5, 13), (23, 12), (23, 17)]),
                        ("pine", [(3, 0), (5, 0), (10, 0), (13, 0), (21, 0), (23, 0), (24, 5), (0, 5), (2, 5)]),
                        ("reeds_01", [(10, 18), (16, 18), (16, 21), (10, 20), (12, 22)])):
        for c in cells:
            if c in s.h and c not in s.taken and c not in s.reserved:
                m.put(name, *c)
    # garden fences, low, along the front
    for x, z in ((2, 24), (3, 24), (4, 24), (20, 23), (21, 23), (22, 23)):
        if (x, z) in s.h and (x, z) not in s.taken and (x, z) not in s.reserved:
            stand("c_fence", x, z)
    for name, x, z in (("c_f_anvil", 23, 13), ("c_f_rack", 23, 9)):   # the smith's yard, beside the door and the forge
        stand(name, x, z)
    climb = list(stairs) + [(8, 5), (4, 5), (11, 4), (9, 14), (8, 8), (4, 7), (8, 1), (16, 14), (4, 19), (21, 13), (11, 9), (7, 23), (24, 19)]
    m.check_floors(climb)
    scatter_cover(s, grass_share=0.13)
    s.arena_c = (9, 14)
    m.finish((16, 14), arena_r=3, planting=False)


# --- The village's trades from inside: 11 x 9, a cut-away room (no front wall), two layouts each. ------------------------

# trade: title, wall, then per layout: (model, x, z, blocks) rows and the people's tiles
TRADES = {
    "tavern": ("The Millrace Tavern", "", [
        ([("c_f_bottles", 1, 1), ("c_f_bottles", 2, 1), ("c_f_casks", 3, 1), ("c_f_hearth", 8, 1), ("c_f_casks", 9, 1),
          ("c_f_counter", 1, 3), ("c_f_counter", 2, 3), ("c_f_counter", 3, 3), ("c_f_table", 2, 6), ("c_f_table", 7, 5),
          ("c_f_casks", 9, 7), ("c_f_rug", 7, 2, False), ("c_f_rug", 5, 4, False)],
         {"keeper_tavern": (2, 2), "seat": [(3, 6), (6, 5), (6, 3)]}),
        ([("c_f_hearth", 2, 1), ("c_f_bottles", 7, 1), ("c_f_bottles", 8, 1), ("c_f_bottles", 9, 1), ("c_f_casks", 1, 1),
          ("c_f_counter", 7, 3), ("c_f_counter", 8, 3), ("c_f_counter", 9, 3), ("c_f_table", 3, 3), ("c_f_table", 3, 6), ("c_f_table", 7, 6),
          ("c_f_casks", 1, 7), ("c_f_sacks", 9, 5), ("c_f_rug", 2, 2, False)],
         {"keeper_tavern": (8, 2), "seat": [(4, 3), (4, 6), (6, 6)]}),
    ]),
    "shop": ("Miller's Goods", "", [
        ([("c_f_goods", 1, 1), ("c_f_goods", 2, 1), ("c_f_goods", 3, 1), ("c_f_goods", 7, 1), ("c_f_goods", 8, 1), ("c_f_sacks", 9, 1),
          ("c_f_counter", 4, 3), ("c_f_counter", 5, 3), ("c_f_counter", 6, 3), ("c_f_crates", 1, 5), ("c_f_sacks", 1, 6),
          ("c_f_crates", 9, 4), ("c_f_casks", 9, 6), ("c_f_rug", 5, 5, False)],
         {"keeper_shop": (5, 2)}),
        ([("c_f_goods", 7, 1), ("c_f_goods", 8, 1), ("c_f_goods", 9, 1), ("c_f_bottles", 1, 1), ("c_f_bottles", 2, 1), ("c_f_crates", 3, 1),
          ("c_f_counter", 2, 4), ("c_f_counter", 3, 4), ("c_f_casks", 1, 7), ("c_f_sacks", 9, 6), ("c_f_crates", 9, 5),
          ("c_f_goods", 7, 4), ("c_f_sacks", 7, 5), ("c_f_rug", 4, 6, False)],
         {"keeper_shop": (2, 3)}),
    ]),
    "smithy": ("The Millyard Forge", "_stone", [
        ([("c_f_forge", 1, 1), ("c_f_forge", 2, 1), ("c_f_casks", 3, 1), ("c_f_shields", 7, 1), ("c_f_shields", 8, 1), ("c_f_rack", 9, 1),
          ("c_f_anvil", 3, 3), ("c_f_counter", 6, 4), ("c_f_counter", 7, 4), ("c_f_rack", 9, 4), ("c_f_rack", 9, 5), ("c_f_crates", 1, 6),
          ("c_f_sacks", 1, 4)],
         {"keeper_smithy": (6, 3)}),
        ([("c_f_forge", 8, 1), ("c_f_forge", 9, 1), ("c_f_shields", 1, 1), ("c_f_rack", 2, 1), ("c_f_rack", 3, 1), ("c_f_sacks", 7, 1),
          ("c_f_anvil", 7, 3), ("c_f_counter", 2, 4), ("c_f_counter", 3, 4), ("c_f_shields", 1, 5), ("c_f_crates", 9, 5), ("c_f_casks", 9, 6)],
         {"keeper_smithy": (3, 3)}),
    ]),
}


# The tavern's upper floor, per layout: which side the stair climbs, what stands up there, where the recruits sit.
UPPER = 6                                            # its walking level (the lower floor is 2: units walk under it)
QUARTERS = [
    (9, [("c_up_bed", 1, 1, "tall"), ("c_up_chest", 2, 1), ("c_up_bed", 3, 1, "tall"), ("c_up_bed", 7, 1, "tall"), ("c_up_chest", 8, 1),
         ("c_up_table", 2, 6), ("c_up_casks", 1, 7), ("c_up_rug", 5, 4, False)], [(3, 4), (7, 4)]),
    (1, [("c_up_bed", 3, 1, "tall"), ("c_up_chest", 2, 1), ("c_up_bed", 7, 1, "tall"), ("c_up_chest", 8, 1), ("c_up_bed", 9, 1, "tall"),
         ("c_up_table", 8, 6), ("c_up_casks", 9, 5), ("c_up_rug", 5, 4, False)], [(4, 4), (7, 5)]),
]


def quarters(m, put, n):
    """A real second floor over the common room: decks at UPPER, a stair of three tiles up one side, no scene change.
    The game shows only the floor you stand on (village_rooms.gd), so every upper piece is named c_up_*."""
    s = m.s
    side, rows, seats = QUARTERS[n - 1]
    stair = [(side, 6), (side, 5), (side, 4)]
    for c, level in zip(stair, (3, 4, 5)):
        s.h[c] = level
        s.reserved.add(c)
    write_structure_prop("c_f_stair", 1)
    s.props.append(("res://scenes/explore/props/map_c_f_stair_1.tscn", stair[0], 0, "Stair"))
    taken = set()
    for row in rows:
        name, x, z = row[:3]
        blocks = row[3] if len(row) > 3 else True
        write_structure_prop(name, 1)
        s.props.append(("res://scenes/explore/props/map_%s_1.tscn" % name, (x, z), 0, "%s%d" % (name.title().replace("_", ""), len(s.props))))
        if blocks:                                   # no deck under it: nobody walks there, the floor model covers it
            taken |= {(x, z), (x, z + 1)} if blocks == "tall" else {(x, z)}
    s.decks = {(x, z): UPPER for x in range(1, 10) for z in range(1, 8) if (x, z) not in stair and (x, z) not in taken}
    s.bare |= {(x + 1000, z) for x, z in s.decks}
    put("c_up_floor_" + ("e" if side == 9 else "w"), 5, 4)
    put("c_up_back", 5, 0)
    put("c_up_side", 0, 4)
    put("c_up_side", 10, 4, 2)
    for c in seats:                                  # written on the ground tile: the game lifts them to the floor above
        s.interact.append(("seat_up", c))


def interior(trade, n):
    title, stone, layouts = TRADES[trade]
    rows, people = layouts[n - 1]
    m = Map("interior_%s_%d" % (trade, n), 11, "village_basin", "shop", title, "dusk")
    s = m.s
    s.d = 9
    s.h = {(x, z): 2 for x in range(11) for z in range(9)}
    s.bare = set(s.h)                                # the floor model is the floor
    s.decks = {}
    s.exits = {"N1": M.side_cells(s, "N", 5), "S1": M.side_cells(s, "S", 5)}
    s.entries = {k: M.entry_cells(v, k[0]) for k, v in s.exits.items()}
    s.reserved = {c for k in s.exits for c in s.exits[k] + s.entries[k]}

    def put(name, x, z, yaw=0):                      # zero is the ground of level 1
        write_structure_prop(name, 2)
        s.props.append(("res://scenes/explore/props/map_%s_2.tscn" % name, (x, z), yaw, "%s%d" % (name.title().replace("_", ""), len(s.props))))

    put("c_in_floor", 5, 4)
    put("c_in_back" + stone, 5, 0)
    put("c_in_side" + stone, 0, 4)
    put("c_in_side" + stone, 10, 4, 2)
    solid(s, [(x, 0) for x in range(11) if x not in (4, 5, 6)] + [(x, z) for x in (0, 10) for z in range(1, 9)])
    if trade == "tavern":
        quarters(m, put, n)
    for row in rows:
        name, x, z = row[:3]
        blocks = row[3] if len(row) > 3 else True
        write_structure_prop(name, 1)                # zero is this tile's floor
        if blocks:
            solid(s, [(x, z), (x, z + 1)] if blocks == "tall" else [(x, z)])   # a stair or a bed is two tiles deep
        s.props.append(("res://scenes/explore/props/map_%s_1.tscn" % name, (x, z), 0, "%s%d" % (name.title().replace("_", ""), len(s.props))))
    for kind, cells in people.items():
        for c in (cells if isinstance(cells, list) else [cells]):
            s.interact.append((kind, c))
            s.blocked.add(c)
            s.taken.add(c)
    write_structure_prop("c_in_doormat", 1)          # the three front tiles are the way out (village_rooms.gd EXIT_CELLS)
    s.props.append(("res://scenes/explore/props/map_c_in_doormat_1.tscn", (5, 8), 0, "Doormat"))
    if trade == "tavern":
        m.check_floors([(QUARTERS[n - 1][0], 4)])
    s.arena_c = (5, 5)
    m.finish((5, 5), arena_r=2, planting=False)


# --- The structures' test map: a gatehouse to walk under, climb and fight on. -------


# --- The shop test: the timber house on its own, for the rest and shop places (entering a building comes later). --------------


def lossless_kit():
    """VRAM compression bleeds neighbouring colours in these small hand-painted atlases (red bands on the oak's bark).
    The .import files appear only after Godot's first import, so after a re-export: import, run this script, import again."""
    for p in glob.glob(os.path.join(M.ROOT, "art", "kit", "props", "map", "c_*_0.png.import")):
        text = open(p, encoding="utf-8", newline="").read()
        if "compress/mode=2" in text:
            open(p, "w", encoding="utf-8", newline="").write(text.replace("compress/mode=2", "compress/mode=0"))


if __name__ == "__main__":
    lossless_kit()
    write_kit_props()
    miniboss_2()
    river_1()
    junction_1()
    forest_1()
    village_1()
    for trade in TRADES:
        interior(trade, 1)
        interior(trade, 2)
