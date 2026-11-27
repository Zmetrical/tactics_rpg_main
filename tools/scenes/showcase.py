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
    "crag_tall": (SOLID, box(3, 3), [("cliff_spire_tall", 0, 0, 0)]),
    "crag_mid": (SOLID, box(3, 3), [("cliff_spire_mid", 0, 0, 0)]),
    "crag_small": (SOLID, box(1), [("cliff_spire_small", 0, 0, 0)]),
    "cliff": (SOLID, [(0, 0), (1, 0)], [("cliff_face", 0.5, 0, 0)]),
    "cliff_high": (SOLID, [(0, 0), (1, 0)], [("cliff_face", 0.5, 0, 0), ("cliff_face", 0.5, 4.1, 0)]),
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

for _name in ("s_tower_w", "s_tower_e", "s_gate_deck", "s_gate_stairs", "s_ladder", "s_house"):
    KIT[_name] = (DECOR, [(0, 0)], [(_name, 0, 0, 0)])


def write_structure_prop(name, level):
    """The prop stands on its anchor tile's height; the model's zero is the ground (level 1), so it hangs down by the rest."""
    s = M.KIT_SCALE
    y = -(level - M.BASE) * M.STEP
    rows = [["res://art/kit/props/map/%s.gltf" % name, {}, "", 0.0, y / s, 0.0, 0]]
    M.write_prop(os.path.join(PROPS, "map_%s_%d.tscn" % (name, level)), "res://scripts/explore/synty_prop.gd",
                 "".join(p.capitalize() for p in name.split("_")),
                 [("kind", DECOR), ("footprint", M.vec_array([(0, 0)])), ("pieces", json.dumps(rows)), ("piece_scale", repr(s))])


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
        s.decks, s.ladders, s.bare = {}, [], set()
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

    def check_floors(self):
        s = self.s
        walk, jumped = walkable_from_exits(s, 1), walkable_from_exits(s, 2)
        decks = [(x, z, 1) for x, z in s.decks]
        low = [c for c in decks if c not in walk]
        tall = [c for c in s.bare if c[0] < 1000 and c + (0,) not in jumped]
        if low or tall:
            raise ValueError("%s: unreachable deck %s, structure %s" % (s.name, low[:4], tall[:4]))
        print("%s: %d structure cells need jump 2" % (s.name, len([c for c in s.bare if c[0] < 1000 and c + (0,) not in walk])))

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


# --- Ruined hill miniboss: "The Broken Keep". Half the first draft's size, everything placed for the story: the siege engine --
# --- stands south of the breach it made, deserters camp in the yard, the defenders lie to the west, the lord's hall is up the --
# --- steps. Painted with village_basin ground (grass and earth): ruined_hill's tan washes out to paper. -----------------------

def miniboss_1():
    m = Map("miniboss_1", 25, "village_basin", "miniboss", "The Broken Keep", "noon")
    # the hill: the hall's terrace at the back, a plinth under each tower, a spur of high ground east
    m.land(0, 0, 24, 7, 2)
    m.land(7, 8, 9, 8, 2)
    m.land(15, 8, 17, 8, 2)
    m.land(8, 0, 10, 2, 3)
    m.land(14, 0, 16, 2, 3)
    m.land(21, 8, 24, 10, 2)
    # trodden earth: up from the breach, across the camp, through the arch to the hall
    m.road((9, 24), (9, 20), (11, 16), (12, 13), (12, 8), (12, 5), width=3)
    m.road((10, 15), (15, 14), width=5)
    m.road((2, 12), (7, 14), (11, 14), width=1)
    m.road((17, 14), (22, 12), (24, 12), width=1)
    # the lord's hall: gable and window, walls standing to the sides, two great towers at the back
    m.put("rose_window", 12, 5)
    for x, kind in ((9, "wall_mid"), (10, "wall_high"), (14, "wall_high"), (15, "wall_mid")):
        m.put(kind, x, 3)
    for z, kind in ((4, "wall_mid"), (5, "wall_low")):
        m.put(kind, 8, z, 1)
        m.put(kind, 16, z, 1)
    m.put("tower_broken", 9, 1)
    m.put("tower_stump", 15, 1)
    m.put("crag_mid", 2, 2)
    m.put("crag_small", 22, 2)
    # the inner wall along the terrace's edge, its gate arch still standing
    m.put("great_arch", 12, 8)
    for x, kind in ((7, "wall_low"), (8, "wall_mid"), (9, "wall_high"), (15, "wall_high"), (16, "wall_mid"), (17, "wall_low")):
        m.put(kind, x, 8)
    # the side towers
    m.put("tower_tall", 1, 9)
    m.put("tower_stump", 23, 15)
    # the outer wall, and the breach in it
    for x, kind in ((0, "wall_mid"), (1, "wall_high"), (2, "wall_mid"), (3, "wall_mid"), (4, "wall_low"), (8, "wall_low"),
                    (14, "wall_low"), (15, "wall_mid"), (16, "wall_mid"), (20, "wall_mid"), (21, "wall_high"), (22, "wall_mid"), (23, "wall_low")):
        m.put(kind, x, 20)
    for x, z in ((8, 19), (10, 20), (8, 17)):
        m.put("rubble", x, z)
    for x, z in ((10, 18), (7, 18)):
        m.put("stone_stack", x, z)
    # what broke it
    m.put("catapult", 9, 22)
    m.put("spike_wall", 15, 22)
    # the deserters' camp in the yard
    m.put("tent", 17, 11)
    m.put("tent_small", 20, 14)
    m.put("firepit", 15, 14)
    m.put("battle_banner", 14, 11)
    m.put("crate_stack", 19, 11)
    m.put("barrel", 18, 16)
    m.put("weapon_rack", 17, 17)
    # the defenders' graves under the west wall
    for x, z in ((3, 15), (5, 15), (3, 17)):
        m.put("grave_cross", x, z)
    m.put("gravestone", 5, 17)
    # what grew back, at the edges only
    for x, z in ((4, 1), (0, 3), (20, 1), (24, 3), (21, 3), (3, 9), (23, 9)):
        m.put("pine", x, z)
    for x, z in ((8, 7), (16, 7), (2, 15), (21, 17)):
        m.put("cypress", x, z)
    for x, z in ((4, 4), (19, 4), (3, 21), (21, 22)):
        m.put("bush_small", x, z)
    for x, z in ((6, 9), (4, 16), (6, 19), (13, 19), (21, 18), (18, 6), (6, 4), (13, 9), (16, 21)):
        m.put("grass_tuft", x, z)
    # a lane to every exit: the game paints only the way to the exits in use (location_dress.gd used_road). No cells are cut
    # away: the ground paint fills a hole with water.
    for k in (6, 12, 18):
        m.road((k, 24), (k, 21), (11, 15), width=1)
        m.road((k, 0), (k, 6), (12, 12), width=1)
        m.road((0, k), (5, k), (11, 14), width=1)
        m.road((24, k), (19, k), (13, 14), width=1)
    m.finish((12, 13), arena_r=4, planting=False)


# --- The structures' test map: a gatehouse to walk under, climb and fight on. ------------------------------------------------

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


# --- The shop test: houses with their roofs, for the rest and shop places (entering comes later). ----------------------------

def shop_test():
    m = Map("shop_test", 17, "village_basin", "shop_test", "The Shop Test", "noon")
    m.road((8, 16), (8, 8), (8, 0), width=3)
    m.road((0, 11), (8, 11), width=1)
    for name, cells in (("house_small", (5, 3)), ("house_tall", (5, 3))):
        KIT[name] = (SOLID, box(*cells), [(name, 0, 0, 0)])
    write_kit_props()
    m.put("house_tall", 11, 5)
    m.put("house_small", 5, 6)
    m.put("market_stall", 12, 10)
    m.put("barrel_stack", 14, 9)
    m.put("crate_stack", 10, 12)
    m.put("well", 5, 11)
    m.finish((8, 9), arena_r=3, planting=False)


if __name__ == "__main__":
    write_kit_props()
    keep_1()
    miniboss_1()
    gate_test()
    shop_test()
