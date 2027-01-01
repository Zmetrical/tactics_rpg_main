import json
"""Batch 1 of the ten-idea remake: Drowned Abbey, Switchback Hill Fort, Split Gorge Camp, Terraced Orchard.
Built on showcase.py's Map, Land and helpers. Each scene is its own composition (see the notes folder)."""
import math
import sys
import os

sys.path.insert(0, os.path.dirname(__file__))
import showcase as S
from showcase import Map, Land, M, lay_land, solid, usable_top, scatter_cover, write_structure_prop

rect = lambda x0, z0, x1, z1: [(x, z) for x in range(x0, x1 + 1) for z in range(z0, z1 + 1)]


class Tools:
    """The placing helpers the hand-made scenes share, bound to one map."""

    def __init__(self, m, name, land, protect=()):
        self.m, self.s, self.name, self.land = m, m.s, name, land
        self.protect = set(protect)          # cells never covered by a stand-alone prop (roads, paths)
        self.feature = set()

    def put(self, code, cells):
        for c in cells:
            self.land.c[c] = code
            self.feature.add(c)

    def hang(self, model, x, z, yaw=0):      # zero: the ground of level 1
        s = self.s
        level = s.h.get((x, z), 0)
        write_structure_prop(model, level)
        s.props.append(("res://scenes/explore/props/map_%s_%d.tscn" % (model, level), (x, z), yaw, "%s%d" % (model.title().replace("_", ""), len(s.props))))

    def stand(self, model, x, z, yaw=0, onroad=False):   # zero: the tile's own ground, the tile blocked
        s = self.s
        if (x, z) in s.h and (x, z) not in s.taken and (x, z) not in s.reserved and (onroad or (x, z) not in self.protect):
            solid(s, [(x, z)])
            write_structure_prop(model, 1)
            s.props.append(("res://scenes/explore/props/map_%s_1.tscn" % model, (x, z), yaw, "%s%d" % (model.title().replace("_", ""), len(s.props))))

    def tryput(self, fam, x, z, yaw=0):
        refused = self.m.refused
        self.m.put(fam, x, z, yaw)
        self.m.refused = refused

    def free(self, c):
        s = self.s
        return c in s.h and c not in s.taken and c not in s.reserved and c not in self.protect

    def deck_tower(self, model, cells, centre, level_top, ladder_ground, entry, ladder_model):
        """A structure with a usable roof: solid body, a deck over it at `level_top`, a ladder from `ladder_ground`."""
        solid(self.s, cells)
        self.hang(model, *centre)
        usable_top(self.s, cells, level_top, ladder_ground, entry)
        self.hang(ladder_model, *ladder_ground)


def exits(s, n=8, so=5):
    s.d = 21
    s.exits = {"N1": M.side_cells(s, "N", n), "S1": M.side_cells(s, "S", so)}
    s.entries = {k: M.entry_cells(v, k[0]) for k, v in s.exits.items()}
    s.reserved = {c for k in s.exits for c in s.exits[k] + s.entries[k]}


def cut_path(land, way, level_of, width_cells=((0, 0), (1, 0), (-1, 0))):
    """A path drawn between way points; returns its cells in order."""
    cells = []
    for (ax, az), (bx, bz) in zip(way, way[1:]):
        n = max(abs(bx - ax), abs(bz - az), 1)
        for k in range(n):
            c = (round(ax + (bx - ax) * k / n), round(az + (bz - az) * k / n))
            if cells and c[0] != cells[-1][0] and c[1] != cells[-1][1]:
                cells.append((c[0], cells[-1][1]))
            if c not in cells:
                cells.append(c)
    cells.append(way[-1])
    return cells


# --- 1. The Drowned Abbey (battle_1): a bowl. A ruined nave sunk in a crater, a flooded aisle, a rim to fight down from. -------

def drowned_abbey(name="battle_drowned_abbey"):
    m = Map(name, 23, "river_valley", "battle", "The Drowned Abbey", "dusk")
    s = m.s
    s.d = 21
    s.h = {}
    cx, cz = 11, 10

    def ground(x, z):
        dx, dz = (x - cx) * 0.95, (z - cz) * 1.1
        d = math.hypot(dx, dz)
        th = math.atan2(dz, dx)
        if d < 4.2:
            v = 2.0
        elif d < 11.5:
            v = 2.0 + 0.8 * (d - 4.2)
            if 4.6 < d < 8 and math.sin(3 * th + 0.5) > 0.25:      # sheer faces in three sectors of the crater wall
                v += 2.0 * min(1.0, (d - 4.6) / 1.5)
        else:
            v = 8.0
        v += 0.3 * math.sin(x * 0.7 + z * 0.4) + 0.25 * math.cos(z * 0.9 - x * 0.3)
        return int(round(max(2, min(9, v))))

    land = Land(23, 21, "g2")
    for x in range(23):
        for z in range(21):
            land.c[(x, z)] = "g%d" % ground(x, z)
    t = Tools(m, name, land)
    t.put("g2", rect(7, 6, 15, 14))
    flood = rect(10, 7, 12, 15) + [(9, 9), (9, 10), (13, 9), (13, 10), (10, 16), (11, 16), (12, 16)]
    t.put("s3", rect(8, 2, 14, 6))
    for c in [(11, 8), (11, 12)]:
        flood.remove(c)
    t.put("w0", flood)

    def road(way, lo, hi):
        cells = cut_path(land, way, None)
        n = len(cells)
        for i, c in enumerate(cells):
            lv = int(round(hi + (lo - hi) * i / max(1, n - 1)))
            land.c[c] = "r%d" % lv
            for dx, dz in ((1, 0), (-1, 0)):
                nb = (c[0] + dx, c[1] + dz)
                if nb in land.c and land.c[nb][0] != "w" and nb not in cells and abs(int(land.c[nb][1:]) - lv) > 1:
                    land.c[nb] = "g%d" % lv
        return cells

    road_s = road([(5, 20), (6, 17), (8, 14), (8, 11)], 2, 7)       # south way in, cut down the crater wall
    road_n = road([(8, 0), (9, 3), (9, 5), (8, 6)], 2, 8)          # north way in
    lay_land(m, land)
    exits(s)
    t.protect = set(s.road)
    return m, s, t, land


def build_abbey(name="battle_drowned_abbey"):
    m, s, t, land = drowned_abbey(name)
    # the chapter house: a ruin with a loft in the south of the nave (pad level 3, deck 8)
    for c in rect(5, 10, 9, 14):
        s.h[c] = 3
        s.surfaces[c] = "stone"
        s.road.discard(c)
    t.deck_tower("c_mill_ruin", rect(6, 11, 8, 13), (7, 12), 8, (7, 14), (7, 13), "c_lad_3_8")
    # the east transept: a watch ruin on the rim, flat deck
    for c in rect(17, 7, 21, 12):
        s.h[c] = 8
    t.deck_tower("c_watch_ruin_8", rect(18, 8, 20, 10), (19, 9), 12, (19, 11), (19, 10), "c_lad_8_12")
    # the belfry: the hermit tower on a raised pad on the north-west rim, a roof to fight from
    for c in rect(2, 1, 6, 5):
        s.h[c] = 10
    t.deck_tower("c_hermit_tower", rect(3, 2, 5, 3), (4, 3), 14, (4, 4), (4, 3), "c_lad_10_14")
    # the choir: the great arch at the north end of the nave, the rose window in the broken east wall, two spire stumps
    t.deck_tower("c_abbey_front", rect(10, 3, 12, 4), (11, 4), 8, (11, 5), (11, 4), "c_lad_3_8")
    t.tryput("rose_window", 15, 12, 1)
    t.tryput("tower_broken", 19, 15, 0)
    t.tryput("tower_stump", 3, 17, 0)
    # the nave: broken arcades down both sides, pillar stumps in the water
    for x, z, yaw in ((8, 6, 1), (8, 8, 1), (14, 6, 1), (14, 8, 1), (14, 10, 1)):
        t.tryput("arcade", x, z, yaw)
    for x, z in ((10, 6), (12, 7), (10, 10), (12, 13), (10, 14)):
        t.tryput(("wall_high", "wall_mid", "wall_low")[(x + z) % 3], x, z, 0)
    # falls from the crater wall into the nave, a fallen belfry in the water
    for c in ((11, 5),):
        t.stand("c_wreck", *c)
    t.stand("c_logjam", 11, 14)
    for x, z in ((4, 15), (5, 16), (17, 15), (16, 17), (3, 8), (20, 14)):
        t.stand("c_grave", x, z, (x + z) % 4)
    t.stand("c_well", 16, 4)
    t.stand("c_cart", 3, 19)
    # a graveyard of crags on the crater wall, trees in stands on the outer rim only
    for (x, z), lv in sorted(s.h.items()):
        h = M.hsh(t.name, "face", x, z) % 100
        if not t.free((x, z)) or (x, z) in s.road:
            continue
        if s.h.get((x, z - 1), 0) >= lv + 2 and h < 70:
            t.stand("c_scarp_" + "abc"[h % 3], x, z)
        elif s.h.get((x, z + 1), 99) <= lv - 2 and h < 40:
            t.stand("c_crag_" + "ab"[h % 2], x, z)
    for model, x, z in (("c_tree_broad", 1, 8), ("c_tree_broad", 1, 9), ("c_tree_young", 1, 10), ("c_tree_dead", 2, 11), ("c_tree_broad", 21, 2),
                        ("c_tree_young", 20, 1), ("c_tree_dead", 21, 4), ("c_tree_broad", 21, 19), ("c_tree_young", 19, 19), ("c_tree_dead", 17, 20),
                        ("c_tree_willow", 9, 16), ("c_tree_willow", 13, 16), ("c_tree_willow", 9, 4), ("c_tree_willow", 13, 3)):
        t.stand(model, x, z)
    for x, z in ((9, 5), (13, 5), (9, 15), (13, 15), (9, 11), (13, 11), (10, 17), (12, 17)):
        if t.free((x, z)):
            t.tryput("reeds_01", x, z)
    for x, z in ((6, 8), (16, 8), (6, 15), (16, 14), (12, 17), (10, 2), (16, 9)):
        if t.free((x, z)):
            t.tryput("boulders", x, z)
    for x, z in ((7, 6), (15, 7), (7, 9), (15, 9)):
        if t.free((x, z)):
            t.tryput("brazier", x, z)
    m.check_floors([])
    scatter_cover(s)
    s.arena_c = (11, 10)
    m.finish((11, 10), arena_r=3, planting=False)



def carve_road(land, way, lo, hi):
    """A road by arc length from level `hi` at its first point to `lo` at its last, cut into any slope."""
    cells = cut_path(land, way, None)
    n = len(cells)
    for i, c in enumerate(cells):
        lv = int(round(hi + (lo - hi) * i / max(1, n - 1)))
        land.c[c] = "r%d" % lv
    return cells


def rock_faces(t, strength=70, lip=30):
    """Scarps at the foot of every south-facing cliff, crags on the lips: the faces get rock."""
    s = t.s
    for (x, z), lv in sorted(s.h.items()):
        h = M.hsh(t.name, "face", x, z) % 100
        if not t.free((x, z)) or (x, z) in s.road:
            continue
        if s.h.get((x, z - 1), 0) >= lv + 2 and h < strength:
            t.stand("c_scarp_" + "abc"[h % 3], x, z)
        elif s.h.get((x, z + 1), 99) <= lv - 2 and h < lip:
            t.stand("c_crag_" + "ab"[h % 2], x, z)


# --- 2. The Switchback Hill Fort (watch_switchback_fort): a terraced diagonal climb, siege wreck on the slope, a walled fort on the crown. -----

def build_fort(name="watch_switchback_fort"):
    m = Map(name, 23, "ruined_hill", "battle", "The Switchback Fort", "noon")
    s = m.s
    s.d = 21
    s.h = {}
    land = Land(23, 21, "g2")

    def ground(x, z):
        u = x + (20 - z) + 1.2 * math.sin(x * 0.45 + z * 0.3)
        k = (u - 5) / 5.0
        v = 2 + 2 * math.floor(k) + (1 if (k - math.floor(k)) > 0.45 else 0)      # terraces: a step of one, then a cliff of two
        return int(max(2, min(10, v)))

    for x in range(23):
        for z in range(21):
            land.c[(x, z)] = "g%d" % ground(x, z)
    carve_road(land, [(5, 20), (5, 18), (12, 18), (12, 16), (4, 16), (4, 13), (13, 13), (13, 11), (8, 11), (8, 9), (14, 9)], 10, 2)
    for c in rect(12, 1, 21, 8):
        land.c[c] = "g10"
    for c in rect(12, 9, 16, 10):
        land.c[c] = "g10"
    t = Tools(m, name, land)
    lay_land(m, land)
    exits(s)
    t.protect = set(s.road)
    # the fort on the crown: corner towers, a great arch for a gate, the keep tower with a usable roof
    for fam, x, z, yaw in (("tower_tall", 13, 2, 0), ("tower_tall", 20, 2, 0)):
        t.tryput(fam, x, z, yaw)
    for i, (x, z) in enumerate([(x, 1) for x in range(15, 19)] + [(x, 9) for x in (16, 17, 18, 19, 20)] + [(12, z) for z in range(3, 9)] + [(21, z) for z in range(3, 9)]):
        t.tryput(("wall_high", "wall_mid", "wall_low")[i % 3], x, z, 0 if z in (1, 9) else 1)
    t.deck_tower("c_hermit_tower", rect(17, 3, 19, 4), (18, 4), 14, (18, 5), (18, 4), "c_lad_10_14")
    solid(s, [(13, 9), (15, 9)])
    t.hang("c_fort_gate", 14, 9)
    usable_top(s, rect(13, 9, 15, 9), 14, (15, 10), (15, 9))
    t.hang("c_lad_10_14", 15, 10)
    for fam, x, z, yaw in (("tent", 14, 5, 0), ("tent_small", 19, 7, 0)):
        t.tryput(fam, x, z, yaw)
    for fam, x, z in (("camp_fire", 16, 6), ("barrel", 20, 5), ("crate_stack", 14, 3), ("hay_pile", 19, 7), ("banner", 15, 8), ("banner", 17, 8)):
        if t.free((x, z)):
            t.tryput(fam, x, z)
    # the forward watch ruin on the lower slope: a roof to fight from
    wl = max(4, min(9, s.h.get((9, 14), 6)))
    for c in rect(8, 13, 10, 15):
        s.h[c] = wl
    t.deck_tower("c_watch_ruin_%d" % wl, rect(8, 13, 10, 14), (9, 14), wl + 4, (9, 15), (9, 14), "c_lad_%d_%d" % (wl, wl + 4))
    # the siege wreck on the slope, braziers along the road
    for model, x, z, yaw in (("c_catapult", 6, 18, 0), ("c_ram", 10, 17, 1), ("c_siege_tower", 17, 14, 0), ("c_wreck", 2, 10, 1), ("c_catapult", 16, 18, 1)):
        t.stand(model, x, z, yaw)
    for x, z in ((8, 18), (11, 14), (6, 13), (10, 11)):
        if t.free((x, z)):
            t.tryput("brazier", x, z)
    for x, z in ((8, 20), (3, 14), (14, 12), (12, 10)):
        t.stand("c_shrine" if (x + z) % 2 else "c_grave", x, z, (x + z) % 4)
    rock_faces(t, strength=65, lip=35)
    for model, x, z in (("c_tree_broad", 18, 18), ("c_tree_broad", 19, 19), ("c_tree_young", 17, 19), ("c_tree_young", 20, 17), ("c_tree_dead", 21, 15),
                        ("c_tree_broad", 1, 19), ("c_tree_young", 2, 20), ("c_tree_broad", 1, 4), ("c_tree_young", 2, 2), ("c_tree_dead", 3, 6),
                        ("c_tree_broad", 7, 1), ("c_tree_young", 9, 1)):
        t.stand(model, x, z)
    m.check_floors([])
    scatter_cover(s)
    s.arena_c = (11, 13)
    m.finish((11, 13), arena_r=3, planting=False)


# --- 3. The Split Gorge Camp (watch_gorge_camp): a river cleft that bends, a walled camp on one lip, a smugglers' ruin on the other. ------

def build_gorge(name="watch_gorge_camp"):
    m = Map(name, 23, "river_valley", "battle", "The Split Gorge Camp", "dusk")
    s = m.s
    s.d = 21
    s.h = {}
    land = Land(23, 21, "g3")
    wind = lambda z: 11 + int(round(2.2 * math.sin(z * 0.42 + 0.5)))     # the cleft's centre line, a bend a row

    def ground(x, z):
        top = 6 if x <= wind(z) else 5
        dx = max(2 - x, 0, x - 20)
        dz = max(1 - z, 0, z - 19)
        d = math.hypot(dx, dz)
        v = top - 0.9 * d + 0.35 * math.sin(x * 0.8 + z * 0.6)
        return int(round(max(2, min(8, v))))

    for x in range(23):
        for z in range(21):
            land.c[(x, z)] = "g%d" % ground(x, z)
    for z in range(0, 12):
        c = wind(z)
        for dx in (-1, 1):
            land.c[(c + dx, z)] = "s2"
        land.c[(c, z)] = "w0"
    for z, lv in ((12, 3), (13, 4), (14, 5)):
        for dx in (-1, 0, 1):
            land.c[(wind(z) + dx, z)] = "s%d" % lv
    t = Tools(m, name, land)
    lay_land(m, land)
    exits(s)
    for z in range(12, 20):
        c = (wind(z), z)
        if c in s.h and c not in s.reserved:
            s.road.add(c)
            s.surfaces.pop(c, None)
    t.protect = set(s.road)
    cw = wind(6)
    for c in rect(cw - 5, 5, cw - 3, 7):
        s.h[c] = 6
    t.deck_tower("c_winch_6", rect(cw - 5, 5, cw - 3, 6), (cw - 4, 6), 10, (cw - 4, 7), (cw - 4, 6), "c_lad_6_10")
    for c in rect(cw + 3, 5, cw + 5, 7):
        s.h[c] = 5
    t.deck_tower("c_winch_5", rect(cw + 3, 5, cw + 5, 6), (cw + 4, 6), 9, (cw + 4, 7), (cw + 4, 6), "c_lad_5_9")
    for fam, x, z, yaw in (("tower_spire", 4, 12, 0), ("great_arch", 7, 16, 0), ("tower_tall", 19, 10, 0), ("tower_stump", 18, 16, 0)):
        t.tryput(fam, x, z, yaw)
    for fam, x, z, yaw in (("tent", 3, 18, 0), ("tent", 4, 3, 0), ("tent_small", 3, 8, 0), ("tent", 18, 3, 0), ("tent_small", 20, 13, 0)):
        t.tryput(fam, x, z, yaw)
    for x, z in [(x, 15) for x in (3, 4, 5, 8, 9)] + [(x, 18) for x in (16, 17, 19, 20)]:
        t.tryput(("wall_high", "wall_mid", "wall_low")[(x + z) % 3], x, z, 0)
    for fam, x, z in (("camp_fire", 7, 12), ("camp_fire", 16, 12), ("barrel", 8, 9), ("crate_stack", 17, 9), ("hay_pile", 20, 8), ("banner", 6, 13),
                      ("banner", 15, 14), ("barrel", 20, 15), ("brazier", 8, 14), ("brazier", 14, 15)):
        if t.free((x, z)):
            t.tryput(fam, x, z)
    for model, x, z, yaw in (("c_catapult", 2, 13, 0), ("c_cart", 4, 19, 1), ("c_cart", 20, 17, 0), ("c_wreck", 12, 20, 0), ("c_well", 6, 2, 0)):
        t.stand(model, x, z, yaw)
    rock_faces(t, strength=75, lip=40)
    for model, x, z in (("c_tree_broad", 1, 1), ("c_tree_young", 2, 2), ("c_tree_broad", 21, 1), ("c_tree_dead", 20, 2), ("c_tree_broad", 1, 19),
                        ("c_tree_young", 21, 19), ("c_tree_young", 20, 19), ("c_tree_willow", wind(1) - 2, 1), ("c_tree_willow", wind(1) + 2, 1)):
        t.stand(model, x, z)
    for z in range(2, 11):
        for dx in (-1, 1):
            if t.free((wind(z) + dx, z)) and z % 2:
                t.tryput("reeds_01", wind(z) + dx, z)
    m.check_floors([])
    scatter_cover(s)
    s.arena_c = (wind(16), 16)
    m.finish((wind(16), 16), arena_r=3, planting=False)


# --- 4. The Terraced Orchard (junction_terraced_orchard): curved terraces, orchard and crop rows, a gate arch, a spire. -----------------

def build_orchard(name="junction_terraced_orchard"):
    m = Map(name, 23, "village_basin", "junction", "The Terraced Orchard", "noon")
    s = m.s
    s.d = 21
    s.h = {}
    land = Land(23, 21, "g2")

    def ground(x, z):
        zz = z + 2.6 * math.sin(x * 0.33 + 0.6) + 1.5 * math.sin(x * 0.7)
        return int(round(max(2, min(10, 2 + (20 - zz) / 2.0))))

    for x in range(23):
        for z in range(21):
            land.c[(x, z)] = "g%d" % ground(x, z)
    t = Tools(m, name, land)
    lay_land(m, land)
    exits(s)
    way = [(5, 20), (5, 15), (14, 15), (14, 10), (7, 10), (7, 5), (8, 1)]
    for c in cut_path(land, way, None):
        if c in s.h and c not in s.reserved:
            s.road.add(c)
            s.surfaces.pop(c, None)
    t.protect = set(s.road)
    for c in rect(16, 14, 20, 18):
        s.h[c] = 3
        s.surfaces[c] = "dry"
        s.road.discard(c)
    t.deck_tower("c_mill_ruin", rect(17, 15, 19, 17), (18, 16), 8, (18, 18), (18, 17), "c_lad_3_8")
    for c in rect(15, 1, 21, 5):
        s.h[c] = 10
    t.deck_tower("c_hermit_tower", rect(17, 3, 19, 4), (18, 4), 14, (18, 5), (18, 4), "c_lad_10_14")
    t.tryput("great_arch", 8, 3, 0)
    t.tryput("tower_spire", 3, 3, 0)
    t.tryput("tower_stump", 12, 2, 0)
    for c in rect(10, 10, 14, 14):
        s.h[c] = 6
        s.surfaces[c] = "dry"
    t.deck_tower("c_windmill_6", rect(11, 11, 13, 12), (12, 12), 10, (12, 13), (12, 12), "c_lad_6_10")
    wl = max(4, min(9, s.h.get((3, 9), 6)))
    for c in rect(2, 8, 4, 11):
        s.h[c] = wl
    t.deck_tower("c_watch_ruin_%d" % wl, rect(2, 8, 4, 9), (3, 9), wl + 4, (3, 10), (3, 9), "c_lad_%d_%d" % (wl, wl + 4))
    for x, z in ((9, 13), (15, 11), (15, 13), (9, 11)):
        t.stand("c_hives", x, z, 0)
    k = 0
    for z in range(1, 20):
        for x in range(1, 22):
            c = (x, z)
            if c in s.road or not t.free(c):
                continue
            flat = s.h.get((x, z + 1), 0) == s.h[c] and s.h.get((x + 1, z), 0) == s.h[c] and s.h.get((x - 1, z), 0) == s.h[c] and s.h.get((x, z - 1), 0) <= s.h[c]
            if not flat or any((x + dx, z + dz) in s.road for dx in (-1, 0, 1) for dz in (-1, 0, 1)):
                continue
            if s.h[c] >= 6:
                if (x + z * 2) % 3 == 0:
                    t.stand(("c_tree_young", "c_tree_broad", "c_tree_young")[(k + x) % 3], x, z)
                    k += 1
            elif (x + z) % 3 == 0:
                t.stand("c_trellis", x, z, 0)
            elif (x + z) % 3 == 1:
                t.tryput("crop_field", x, z)
    for fam, x, z in (("barrel", 15, 19), ("barrel", 14, 19), ("hay_pile", 13, 19), ("crate_stack", 20, 19), ("hay_cart", 11, 18)):
        if t.free((x, z)):
            t.tryput(fam, x, z)
    t.stand("c_cart", 11, 17)
    t.stand("c_well", 4, 17)
    t.stand("c_fence", 10, 13)
    for x, z in ((8, 7), (12, 12), (3, 14), (19, 10)):
        t.stand("c_shrine" if (x + z) % 2 else "c_grave", x, z, (x + z) % 4)
    rock_faces(t, strength=35, lip=0)
    m.check_floors([])
    scatter_cover(s)
    s.arena_c = (11, 14)
    m.finish((11, 14), arena_r=3, planting=False)


# --- Drowned Abbey, rebuilt (stage 2 blockout: land and water only) ------------------------------------------------------------

def abbey_land(name="battle_drowned_abbey"):
    m = Map(name, 23, "river_valley", "battle", "The Drowned Abbey", "dusk")
    s = m.s
    s.d = 21
    s.h = {}
    cx, cz = 11.0, 11.0
    land = Land(23, 21, "g2")

    def smooth(t):
        t = max(0.0, min(1.0, t))
        return t * t * (3 - 2 * t)

    def height(x, z):
        dx, dz = (x - cx) / 10.5, (z - cz) / 9.5
        r = math.hypot(dx, dz) * (1 + 0.07 * math.sin(3 * math.atan2(dz, dx) + 1.0) + 0.05 * math.sin(5 * math.atan2(dz, dx)))
        th = math.atan2(dz, dx)                                    # +pi/2 = south on the map
        o = max(0.0, math.sin(th)) ** 3 * max(0.0, 1 - abs(dx) * 1.4)   # how open the crater wall is: widest due south
        t = (r - 0.5) / (0.17 + 0.8 * o)
        prof = (1 - o) * smooth(t) + o * max(0.0, min(1.0, t))
        v = 2 + 7 * prof + 0.35 * math.sin(x * 0.8 + z * 0.55) + 0.3 * math.cos(z * 0.7 - x * 0.35)
        if r > 0.75 and o < 0.3:
            v = 8.4 + 0.9 * math.sin(x * 0.5 + 1.0) + 0.6 * math.cos(z * 0.6)      # the rim top, never flat
        return int(round(max(2, min(10, v))))

    for x in range(23):
        for z in range(21):
            land.c[(x, z)] = "g%d" % height(x, z)
    # the lake: a blob with a cove and a sandbar, in the floor of the crater
    def in_lake(x, z):
        a = math.hypot((x - 11) / 4.0, (z - 12) / 3.4)
        a *= 1 + 0.18 * math.sin(2.1 * math.atan2(z - 12, x - 11) + 0.7)
        cove = math.hypot((x - 15.0) / 1.8, (z - 14.0) / 1.6) < 1.0
        return a < 1.0 or cove
    lake = [c for c in land.c if in_lake(*c)]
    for c in lake:
        land.c[c] = "w0"
    # the dry pad of the abbey's front at the north end, one step above the floor
    for c in rect(4, 4, 18, 7):
        land.c[c] = "s3"
    for c in rect(4, 8, 18, 8):
        land.c[c] = "s2"
    # THE MOUNTAIN, in tiles: the abbey is cut into the foot of a ridge. Behind the front wall the ground stands at the top (level 10) two rows deep,
    # then falls away east and west in a smooth long slope, the heights of the old crater wall kept below it.
    for x in range(0, 23):                         # the mountain: high in the west, lower toward the east, three rows deep behind the pillars
        for z in range(0, 4):
            if x >= 19 and z <= 1:
                continue                           # the north exit's corridor stays open at the rim's height
            peak = 15 - 0.22 * x                   # 15 at the west edge, about 11 by x=18
            lv = int(round(peak - (3 if z == 3 else 0) - (1 if z == 2 else 0) + 0.8 * math.sin(x * 0.8 + z * 0.9 + 0.6)))
            land.c[(x, z)] = "s%d" % min(15, max(8, lv if z < 3 else min(lv, 11)))
    for x in range(0, 23):                         # the south wall of the ravine: the mountain closes the south too, leaving only the road's corridor
        if 3 <= x <= 7:
            continue
        for z in (19, 20):
            lv = (11 if z == 19 else 12) + (2 if x % 2 == 0 else 0) + (1 if x % 4 == 0 else 0)   # a peak straight above each pillar, a notch between
            land.c[(x, z)] = "s%d" % min(15, max(10, lv))
    for (x, z), code in list(land.c.items()):      # every tile of the crater wall at level 8 or more is bare rock, not turf
        if code[0] == "g" and int(code[1:]) >= 8 and z < 14 and not (18 <= x <= 22 and z <= 2):
            land.c[(x, z)] = "s" + code[1:]
    lay_land(m, land)
    for c, v in (((6, 13), 3), ((7, 13), 3), ((6, 14), 4), ((7, 14), 4)):     # the west shore's way down from the south slope
        s.h[c] = v
    exits(s, n=20)
    return m, s, land


def blockout_abbey(name="battle_drowned_abbey", models=True):
    m, s, land = abbey_land(name)
    t = Tools(m, name, land)
    if not models:
        m.check_floors([])
        s.arena_c = (11, 15)
        m.finish((11, 15), arena_r=3, planting=False)
        return
    # the road down the south slope
    for c in cut_path(land, [(5, 20), (7, 18), (10, 17), (11, 15), (11, 14)], None):
        if c in s.h and c not in s.reserved and c not in t.protect:
            s.road.add(c)
            s.surfaces.pop(c, None)
    t.protect = set(s.road) | {(11, 7), (12, 7), (9, 7), (3, 12), (20, 10), (7, 7), (16, 7), (5, 7), (6, 7), (5, 6), (5, 5), (17, 7), (17, 6), (17, 5), (17, 4), (18, 4)}
    # the nave, drawn with the abbey kit: two clerestory walks on pointed arches down both shores, a crossing gallery over the pad joining
    # them, a bell tower of built blocks at the west end with a stair of blocks, and the front wall of lancets with its rose in the middle
    def block(c, level):
        s.h[c] = level
        s.bare.add(c)
        s.taken.add(c)
        s.road.discard(c)
        s.surfaces.pop(c, None)
        write_structure_prop("m_block%d" % level, level)
        s.props.append(("res://scenes/explore/props/map_m_block%d_%d.tscn" % (level, level), c, 0, "Block%d" % len(s.props)))

    # THE ARCADE: the mountain's foot rests on a row of pointed arches. Their deck (level 7) is the mountain's first terrace, and the slope of tiles
    # climbs on from it: level 8, 9, 10 behind. A stair of blocks at each end, a belfry on each stair's top, a crossing gallery in front.
    for c, level in {(6, 7): 4, (5, 7): 5, (5, 6): 6, (5, 5): 7, (5, 4): 8, (17, 7): 4, (17, 6): 5, (17, 5): 6, (17, 4): 7, (18, 4): 8}.items():
        block(c, level)
    t.hang("a_belfry8", 5, 4)
    for x in range(3, 19):                        # the pillars: a row of tall lancet columns stands under the mountain and holds it up; the east ones are lower
        lv = 12 if x <= 9 else 11 if x <= 13 else 10
        s.h[(x, 3)] = lv
        s.bare.add((x, 3))
        s.taken.add((x, 3))
        s.surfaces.pop((x, 3), None)
        write_structure_prop("a_col%d_win" % lv, lv)
        s.props.append(("res://scenes/explore/props/map_a_col%d_win_%d.tscn" % (lv, lv), (x, 3), 0, "FaceCol%d" % len(s.props)))
    for x in range(6, 17):                        # the arcade
        s.decks[(x, 4)] = 7
        s.bare.add((x + 1000, 4))
        t.hang("a_floor7", x, 4)
        t.hang("a_bay_7_16", x, 4, 0)
        on_deck_crest = None
    for x in range(6, 17):                        # the crossing gallery in front of it
        s.decks[(x, 6)] = 6
        s.bare.add((x + 1000, 6))
        t.hang("a_floor6", x, 6)
        t.hang("a_bay_16", x, 6, 0)
    for x in (7, 16):                             # the two aisle walks down the shores
        for z in range(7, 13):
            s.decks[(x, z)] = 6
            s.bare.add((x + 1000, z))
            t.hang("a_floor6", x, z)
            t.hang("a_bay_16" if z == 7 else "a_bay_8", x, z, 1)
        t.hang("a_break6", x, 12, 1 if x == 7 else 3)
    for x in range(8, 16):                        # a tracery rail on the gallery
        t.hang("a_rail6", x, 6, 2)
    # the leaning bell tower and a tower stump on the south shore
    # the whole precinct, not only the front: fault lines running out from the sinkhole, a pilgrims' gate on the south road, a chapter house
    # court on the west rim, a graveyard and a tithe barn on the east rim, the nave's south end fallen in as rubble and arcade stumps
    for ang, r0, r1 in ((200, 5, 13), (250, 5, 12), (330, 5, 12), (20, 6, 12), (150, 6, 12), (110, 5, 11)):
        for i in range(int(r0 * 4), int(r1 * 4)):
            r = i / 4.0
            c = (round(11 + r * math.cos(math.radians(ang))), round(10 + r * math.sin(math.radians(ang)) * 0.9))
            if c in s.h and c not in s.road and c not in s.taken and c not in s.decks:
                s.surfaces[c] = "dry"
    # THE PILGRIMS' GATE: the abbey's only gatehouse, where the road ends at the lake. Two ashlar towers, a gallery over the way between them,
    # a stair of columns up the west tower's south face, crenellated crests; all walkable, all at the heights the road gives it
    for c in rect(5, 15, 13, 18):
        s.h[c] = 5
        s.surfaces[c] = "stone"
    s.h[(5, 19)] = 7
    s.h[(5, 18)] = 6
    for c in rect(4, 14, 14, 14):
        pass
    gate_cells = {}
    for c in rect(7, 16, 8, 17) + rect(12, 16, 13, 17):
        gate_cells[c] = 10
    gate_cells.update({(8, 18): 6, (7, 18): 7, (6, 18): 8, (6, 17): 9})
    for c, level in gate_cells.items():
        s.h[c] = level
        s.bare.add(c)
        s.taken.add(c)
        s.road.discard(c)
        s.surfaces.pop(c, None)
        write_structure_prop("a_col%d" % level, level)
        s.props.append(("res://scenes/explore/props/map_a_col%d_%d.tscn" % (level, level), c, 0, "GateCol%d" % len(s.props)))
    for x in (9, 10, 11):                         # the gallery over the way
        s.decks[(x, 17)] = 9
        s.bare.add((x + 1000, 17))
        t.hang("a_floor9", x, 17)
        t.hang("a_bay_9_32", x, 17)

    def on_deck(model, x, z, rise, yaw=0):       # a crest standing on a deck `rise` levels above its ground tile
        sc = M.KIT_SCALE
        rows = [["res://art/kit/props/map/%s.gltf" % model, {}, "", 0.0, rise * M.STEP / sc, 0.0, 0]]
        M.write_prop(os.path.join(S.PROPS, "map_%s_up%d.tscn" % (model, rise)), "res://scripts/explore/synty_prop.gd",
                     "".join(q.capitalize() for q in model.split("_")),
                     [("kind", S.DECOR), ("footprint", M.vec_array([(0, 0)])), ("pieces", json.dumps(rows)), ("piece_scale", repr(sc))])
        s.props.append(("res://scenes/explore/props/map_%s_up%d.tscn" % (model, rise), (x, z), yaw, "%s%d" % (model.title().replace("_", ""), len(s.props))))

    for x in (9, 10, 11):
        on_deck("a_crest_n", x, 17, 4)
        on_deck("a_crest_s", x, 17, 4)
    for c in rect(7, 16, 8, 17) + rect(12, 16, 13, 17):
        for side, (dx, dz) in (("n", (0, -1)), ("s", (0, 1)), ("w", (-1, 0)), ("e", (1, 0))):
            nb = (c[0] + dx, c[1] + dz)
            if gate_cells.get(nb) != 10 and nb not in [(9, 17), (10, 17), (11, 17)] and not (c == (7, 17) and side == "s"):
                s.props.append(("res://scenes/explore/props/map_a_crest_%s.tscn" % side, c, 0, "Crest%d" % len(s.props)))
    # the pillars under the south wall: one on every tile, so the mountain above visibly stands on them
    for x in range(9, 23):
        for z, lv in ((18, 10),):
            s.h[(x, z)] = lv
            s.bare.add((x, z))
            s.taken.add((x, z))
            s.road.discard((x, z))
            s.surfaces.pop((x, z), None)
            write_structure_prop("a_col%d_win" % lv, lv)
            s.props.append(("res://scenes/explore/props/map_a_col%d_win_%d.tscn" % (lv, lv), (x, z), 0, "SouthCol%d" % len(s.props)))
    for x, z in ((12, 17), (16, 17), (18, 15), (19, 13)):
        t.stand("c_grave", x, z, (x + z) % 4)
    t.stand("c_well", 17, 13)
    for model, x, z in (("c_tree_willow", 17, 9),):
        t.stand(model, x, z)
    for x in range(5, 18):
        for z in range(8, 17):
            c = (x, z)
            if c in s.h and s.h[c] <= 3 and t.free(c) and any((x + dx, z + dz) not in s.h for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1))) and (x + z) % 2:
                t.tryput("reeds_01", x, z)
    for x, z in ((16, 11), (13, 14), (12, 17)):
        if t.free((x, z)):
            t.tryput("boulders", x, z)
    m.check_floors([])
    scatter_cover(s)
    s.arena_c = (11, 15)
    m.finish((11, 15), arena_r=3, planting=False)


# --- The Pillared Canyon: built of blocks (tools/scenes/blocks.py), not heights. -----------------------------------------------------
# A dry canyon runs north to south between two mountains that hang on stone pillars: units fight in the canyon, walk in the halls under the
# mountains between the pillars (four layers of headroom), and climb the stairs at the far ends to the terraced summits (one level a tile).

def build_canyon(name="battle_pillared_canyon"):
    from blocks import Blocks
    m = Map(name, 23, "cliff_terraces", "battle", "The Pillared Canyon", "noon")
    s = m.s
    s.d = 21
    exits(s, 11, 11)
    W, D, GROUND = 23, 21, 2
    SLAB, SUMMIT = 7, 9                      # the mountains' lowest layer, and the level of a mountain's rim
    b = Blocks()
    for x in range(W):
        for z in range(D):
            in_canyon = 8 <= x <= 14
            b.column(x, z, GROUND, Blocks.DRY if in_canyon else Blocks.GRASS)
    for z in range(D):                       # the canyon's way
        for x in (10, 11, 12):
            s.road.add((x, z))
    pillars = set()

    def mountain(turn):
        """The west mountain; `turn` rotates it half a turn into the east one."""
        at = (lambda x, z: (W - 1 - x, D - 1 - z)) if turn else (lambda x, z: (x, z))
        x0, x1, z0, z1 = 0, 7, 3, 13
        for x in range(x0, x1 + 1):
            for z in range(z0, z1 + 1):
                dist = min(x - x0, x1 - x, z - z0, z1 - z)
                top = SUMMIT + min(dist, 5)
                px, pz = at(x, z)
                for layer in range(SLAB, top + 1):
                    kind = Blocks.BRICK if layer == SLAB else Blocks.STONE
                    if layer == top:
                        kind = Blocks.GRASS if dist < 1 and (x + z) % 3 == 0 else Blocks.DRY if dist < 1 else Blocks.STONE
                    b.put(px, layer, pz, kind)
        for x in (1, 3, 5, 7):               # the pillars the mountain stands on
            for z in (4, 7, 10, 13):
                px, pz = at(x, z)
                for layer in range(GROUND + 1, SLAB):
                    b.put(px, layer, pz, Blocks.STONE if layer < SLAB - 1 else Blocks.BRICK)
                pillars.add((px, pz))
        for i, z in enumerate(range(19, 13, -1)):   # the stair up to the rim, two tiles wide, a level a step
            for x in (0, 1):
                px, pz = at(x, z)
                b.column(px, pz, GROUND + 1 + i, Blocks.STONE, bottom=GROUND + 1)
                b.put(px, GROUND + 1 + i, pz, Blocks.DRY)
    mountain(False)
    mountain(True)
    for z in (9, 10):                        # a bridge of planks between the two rims: walk across it, or fight under it
        for x in range(8, 15):
            b.put(x, SUMMIT, z, Blocks.WOOD)
    s.use_blocks(b)
    s.h = b.ground()
    for c in pillars:                        # a pillar is solid, not ground at its own height
        s.h[c] = GROUND
        s.blocked.add(c)
        s.taken.add(c)
        s.road.discard(c)
    for c in list(s.h):
        if c[0] < 7 or c[0] > 15:
            s.road.discard(c)
    t = Tools(m, name, None, protect=set(s.road))
    for model, x, z in (("c_tree_dead", 1, 1), ("c_tree_broad", 3, 0), ("c_tree_young", 5, 1), ("c_tree_dead", 21, 19), ("c_tree_broad", 19, 20),
                        ("c_tree_young", 17, 19), ("c_tree_willow", 8, 19), ("c_tree_willow", 14, 1)):
        t.stand(model, x, z)
    for x, z in ((8, 6), (14, 8), (9, 13), (14, 15), (8, 10), (15, 11)):
        if t.free((x, z)):
            t.tryput("boulders", x, z)
    for x, z in ((9, 4), (13, 17), (9, 16), (13, 4)):
        if t.free((x, z)):
            t.tryput("brazier", x, z)
    for x, z in ((7, 3), (15, 17), (8, 15), (14, 5)):
        t.stand("c_grave", x, z, (x + z) % 4)
    scatter_cover(s)
    m.finish((11, 10), arena_r=3, planting=False)


# --- The Drowned Abbey, rebuilt of blocks. The crater, lake and rim stay (abbey_land); the composition is new: the mountain overhangs the nave on a
# row of pillars, a crypt is cut into its back wall, an arched causeway carries the south road over the lake to it, a gate stands where the road
# arrives, a belfry ruin leans on the west rim and a watch ruin on the east. ------------------------------------------------------------------

def build_abbey_blocks(name="battle_drowned_abbey"):
    """The Drowned Abbey in a gorge: sheer cliffs both sides with grassy talus at their feet, a river along the floor, and at the north end a cliff
    face carved into a three-tier arcade. The arcade's columns and arches are the abbey kit's own models (a_col, a_bay, a_floor, a_crest); the rock
    around them is built of blocks (tools/scenes/blocks.py)."""
    from blocks import Blocks
    m, s, land = abbey_land(name)
    t = Tools(m, name, land)
    PAD, TERRACE, MID_TOP = 3, 9, 14                      # the floor of the nave, the terrace level (the top of the lower arcade), the middle bays' top layer
    X0, X1 = 4, 18                                        # the arcade's width
    solid_cells = set()                                   # tiles that are masonry to the top: nobody stands on them

    def vnoise(x, z, scale, salt):
        """Smooth value noise, 0..1: hashed lattice points blended with a smoothstep."""
        fx, fz = x / scale, z / scale
        ix, iz = math.floor(fx), math.floor(fz)
        tx, tz = fx - ix, fz - iz
        tx, tz = tx * tx * (3 - 2 * tx), tz * tz * (3 - 2 * tz)
        v = lambda i, j: (M.hsh(name, salt, i, j) % 1000) / 999.0
        return (v(ix, iz) * (1 - tx) + v(ix + 1, iz) * tx) * (1 - tz) + (v(ix, iz + 1) * (1 - tx) + v(ix + 1, iz + 1) * tx) * tz

    # 0. THE GORGE: the floor, the grassy talus at the cliffs' feet, then sheer rock; the north end and the ledges are set below
    def axis(z):
        return 11 + 1.5 * math.sin(z * 0.45)

    s.h, s.surfaces = {}, {}
    for x in range(23):
        for z in range(21):
            if z <= 8:
                if X0 <= x <= X1:
                    h, look = 2, "grass"
                elif x > X1:
                    h, look = 8 + (1 if vnoise(x, z, 3, "ledge") > 0.6 else 0), "stone"
                else:
                    h, look = 9 + (1 if vnoise(x, z, 3, "west") > 0.5 else 0), "stone"
            else:
                d = abs(x - axis(z))
                if d <= 4.5:
                    h, look = 2, "grass"
                elif d <= 8:
                    h, look = 2 + int((d - 4.5) * 1.15), "grass"
                else:
                    h, look = 15 + int(5 * vnoise(x, z, 3.0, "cliff")), "stone"
            s.h[(x, z)] = h
            s.surfaces[(x, z)] = look
    s.road.clear()
    b = Blocks.from_heights(s.h, surfaces=s.surfaces)

    def top_at(x, z):
        return max((y for (px, y, pz) in b if px == x and pz == z), default=None)

    def rock(x, z, top, grass=0.0):
        """A natural column: stone to its top, a dry or mossy skin on the top stone."""
        for layer in range(0, 32):
            b.cut(x, layer, z)
        for layer in range(0, top + 1):
            b.put(x, layer, z, Blocks.STONE)
        if top >= 4:
            skin = Blocks.GRASS if vnoise(x, z, 2.5, "moss") < grass else Blocks.STONE
            b.put(x, top, z, skin)

    def column(x, z, level, kind=Blocks.DRY):
        for layer in range(32):
            b.cut(x, layer, z)
        for layer in range(level + 1):
            b.put(x, layer, z, Blocks.STONE if 2 <= layer < level else kind)
        s.road.discard((x, z))

    # 1. THE RIVER: it rises under the terrace, winds along the west of the floor and runs into the rock; a ford of stones crosses it
    river = []
    for z in range(9, 16):
        x = int(math.floor(axis(z) - 2.6 + 0.9 * math.sin(z * 1.1)))
        for rx in (x, x + 1):
            river.append((rx, z))
            for layer in range(32):
                b.cut(rx, layer, z)
    fx = river[2 * 3][0]
    for c in {(fx, 12), (fx + 1, 12), (fx, 13), (fx + 1, 14)}:                    # the ford: stones across the river at row 12, more beside it
        for layer in range(0, 3):
            b.put(c[0], layer, c[1], Blocks.STONE)
    for x in range(5, 14):                                     # the road goes on west over the ford to the foot of the stair
        if top_at(x, 12) in (2, 3):
            b.put(x, top_at(x, 12), 12, Blocks.DRY)
            s.road.add((x, 12))
    for x in range(10, 14):                                    # the dusty way up the floor
        for z in range(9, 16):
            if top_at(x, z) == 2:
                b.put(x, 2, z, Blocks.DRY)
                s.road.add((x, z))

    # 2. THE FACADE: the north mountain is carved into a three-tier arcade. The rock rises over it to a ragged summit with pinnacles.
    for x in range(X0, X1 + 1):
        for z in range(0, 5):
            top = 20 + (1 if vnoise(x, z, 2.5, "summit") > 0.55 else 0)    # a summit plateau, ragged by a level, walkable by steps of one
            rock(x, z, top, 0.35)
    for x in range(X0, X1 + 1):                                # the pad in front of it, level 3; over it the terrace slab alone (the arcade is the kit's)
        for z in range(5, 8):
            for layer in range(0, PAD + 1):
                b.put(x, layer, z, Blocks.STONE)
            for layer in range(PAD + 1, TERRACE):
                b.cut(x, layer, z)
            b.put(x, TERRACE, z, Blocks.STONE)
            s.bare.add((x + 1000, z))                          # the slab is drawn by the kit's a_floor9: its cube is not
        s.road.discard((x, 7))
    for x in range(X0, X1 + 1, 2):                             # THE COLUMNS: the abbey kit's own, one at every second tile, free of the mountain above by a slit
        for layer in range(0, MID_TOP + 1):
            b.put(x, layer, 4, Blocks.STONE)
        b.cut(x, MID_TOP + 1, 4)
        s.bare.add((x, 4))
    HALL_TOP = MID_TOP                                         # THE GREAT HALL inside the mountain: the whole width behind the arcade, three tiles deep, open to the terrace
    for x in range(X0 + 1, X1):
        for z in range(1, 5):
            if z == 4 and x % 2 == 0:
                continue                                       # the front columns stay
            for layer in range(TERRACE + 1, HALL_TOP + 1):
                b.cut(x, layer, z)
    hall_pillars = []
    for x in range(X0 + 2, X1 - 1, 2):                         # a row of pillars inside, free of the roof by a slit: the kit's columns, one every second tile
        for z in (2,):
            for layer in range(TERRACE + 1, HALL_TOP):
                b.put(x, layer, z, Blocks.STONE)
            hall_pillars.append((x, z, HALL_TOP - 1))
            s.bare.add((x, z))
    for x in range(X0, X1 + 1):                                # the cornice, and a row of brick blind windows in the top tier
        pass
    for x, z, extra in ((10, 0, 6), (14, 0, 5), (17, 1, 4)):   # pinnacles: needles of rock on the summit
        rock(x, z, top_at(x, z) + extra, 0.0)

    # 3. THE WAY IN: a terrace at the south exit, stairs down its east side, through a gate, onto the floor; stairs up both walls
    for x in range(3, 8):
        for z in range(18, 21):
            column(x, z, 8, Blocks.STONE)
    for z in range(18, 21):
        column(8, z, 7)
        column(9, z, 6)
        for x in (10, 11, 12):
            column(x, z, 5)
    for x in (10, 11, 12):
        column(x, 17, 4)
        column(x, 16, PAD)
        s.road.update({(x, 16), (x, 17)})
    for z in (18, 19):
        for x in range(4, 13):
            s.road.add((x, z))
    s.road.update({(4, 20), (5, 20), (6, 20)})
    for i, x in enumerate(range(17, 23)):                      # the east stair up the notch in the cliff to the ledge and the north exit
        column(x, 11, 3 + i)
    column(22, 9, 8)
    column(22, 10, 8)
    column(4, 12, PAD)
    column(5, 12, PAD)
    flights = []                                               # the long stair up the west wall: four stone flights of three tiles, the kit's stair_flight
    for k in range(4):                                         # each flight's treads are drawn by the model; under it the rock to its zero level, and one cube
        a = PAD - 1 + 3 * k                                    # at each tile's walking level (a level a tile), whose own drawing is hidden
        zs = [12 - 3 * k, 11 - 3 * k, 10 - 3 * k]
        for j, z in enumerate(zs):
            for layer in range(32):
                b.cut(3, layer, z)
            for layer in range(0, a + 1):
                b.put(3, layer, z, Blocks.STONE)
            b.put(3, a + 1 + j, z, Blocks.STONE)
            s.bare.add((3 + 1000, z))
            s.road.discard((3, z))
        flights.append((3, zs[1], a))
    for x in range(0, 3):                                      # THE STAIR'S MOUNTAIN: a sheer rock wall on its west side, tall and irregular
        for z in range(4, 15):
            rock(x, z, 17 + int(5 * vnoise(x, z, 2.5, "wall")), 0.25)
    pillars = []
    for i, z in enumerate(range(11, 7, -1)):                   # and on its open side a row of the kit's pillars, each standing five levels over its step
        level = PAD + 1 + i + 5
        column(4, z, level, Blocks.STONE)
        s.bare.add((4, z))
        pillars.append((4, z, level))
    for x in range(0, 3):                                      # a lookout shelf on the west flank, where the stair ends
        for z in range(0, 4):
            column(x, z, TERRACE + 6, Blocks.STONE)
    for z in (0, 1):                                           # and a ramp up the summit's edge from the shelf to the plateau, a level a tile
        for i, x in enumerate(range(4, 9)):
            column(x, z, TERRACE + 6 + i, Blocks.STONE)
    for x in (10, 11, 12):                                     # THE GRAND STAIR: up the middle, three wide, through the arcade's centre onto the terrace
        for z in range(8, 14):
            column(x, z, 16 - z, Blocks.DRY)
            s.road.add((x, z))
        column(x, 7, TERRACE, Blocks.DRY)
        s.bare.add((x, 7))                                     # the kit's a_floor9 draws this step's top
        s.road.add((x, 7))
    for layer in range(TERRACE + 1, MID_TOP):                  # and a doorway from the great hall out to the north exit's ledge: the way goes through the mountain
        b.cut(X1, layer, 2)
    for x in range(0, 23):                                     # THE SOUTH RIDGE: a rough rock mountain of broken heights with moss, spires and notches
        for z in range(17, 21):
            if 3 <= x <= 14 and z <= 20 and not (z == 17 and x > 14):
                continue
            top = int(round(10 + 4 * vnoise(x, z, 3.5, "ridge") + (z - 17) * 1.3 + (2 if x < 3 or x > 18 else 0)))
            if M.hsh(name, "spire", x, z) % 11 == 0:
                top += 4
            rock(x, z, min(top, 22), 0.3)
    g = 4                                                       # the gate: two towers and a lintel on the road's last step
    column(8, 17, 7)
    column(14, 17, 7)
    column(13, 18, 6)
    column(14, 18, 7)
    for tx in (9, 13):
        column(tx, 17, g, Blocks.STONE)
        for layer in range(g + 1, g + 5):
            b.put(tx, layer, 17, Blocks.STONE)
    for x in (10, 11, 12):
        b.put(x, g + 4, 17, Blocks.STONE)
    for x, z in ((6, 5), (9, 6), (13, 5), (15, 6), (7, 6), (17, 5)):    # rubble: single fallen stones on the nave floor, a step high
        b.put(x, PAD + 1, z, Blocks.STONE)

    s.use_blocks(b)
    s.h = b.ground()
    for c in solid_cells:
        s.h[c] = s.h.get(c, PAD)
        s.blocked.add(c)
        s.taken.add(c)
        s.road.discard(c)
    for x in range(X0, X1 + 1, 2):                              # the columns are solid
        s.blocked.add((x, 4))
        s.taken.add((x, 4))
    for x, z, _ in hall_pillars:
        s.blocked.add((x, z))
        s.taken.add((x, z))

    # 4. THE KIT'S OWN MODELS on the carved face: pointed arch bays carrying the terrace, its slabs, a crenellated parapet, the lancet columns
    def on_deck(model, x, z, rise, yaw=0):                      # a crest standing on a deck `rise` levels above its tile's ground
        sc = M.KIT_SCALE
        rows = [["res://art/kit/props/map/%s.gltf" % model, {}, "", 0.0, rise * M.STEP / sc, 0.0, 0]]
        M.write_prop(os.path.join(S.PROPS, "map_%s_up%d.tscn" % (model, rise)), "res://scripts/explore/synty_prop.gd",
                     "".join(q.capitalize() for q in model.split("_")),
                     [("kind", S.DECOR), ("footprint", M.vec_array([(0, 0)])), ("pieces", json.dumps(rows)), ("piece_scale", repr(sc))])
        s.props.append(("res://scenes/explore/props/map_%s_up%d.tscn" % (model, rise), (x, z), yaw, "%s%d" % (model.title().replace("_", ""), len(s.props))))

    for x in range(X0, X1 + 1):
        for z in range(5, 8):
            t.hang("a_floor9", x, z)
        if x not in (10, 11, 12):                               # (the grand stair climbs through the middle three)
            t.hang("a_bay_9_16", x, 7)                          # the arcade: a pointed arch at every tile of the front row
            on_deck("a_crest_s", x, 7, TERRACE - PAD)           # the terrace's south parapet
    for x in range(X0, X1 + 1, 2):
        t.hang("a_col14_win", x, 4)                             # the lancet columns of the middle tier
    for x, z, level in hall_pillars:
        t.hang("a_col%d_win" % level, x, z)                     # and the pillars inside the hall
    for x, z, level in pillars:
        t.hang("a_col%d_win" % level, x, z)                     # the stair's pillars
    for x, z, a in flights:                                     # the stair's flights, turned to rise north (3 quarter turns)
        sc = M.KIT_SCALE
        scene = "map_stair_flight_a%d.tscn" % a
        M.write_prop(os.path.join(S.PROPS, scene), "res://scripts/explore/synty_prop.gd", "StairFlight%d" % a,
                     [("kind", S.DECOR), ("footprint", M.vec_array([(0, 0)])),
                      ("pieces", json.dumps([["res://art/kit/props/map/stair_flight.gltf", {}, "", 0.0, 0.0, 0.0, 0]])), ("piece_scale", repr(sc))])
        s.props.append(("res://scenes/explore/props/" + scene, (x, z), 3, "StairFlight%d" % a))

    t.protect = set(s.road)
    for model, x, z in (("c_tree_broad", 1, 14), ("c_tree_dead", 2, 17), ("c_tree_young", 20, 4), ("c_tree_broad", 21, 15), ("c_tree_willow", 6, 10),
                        ("c_tree_young", 15, 14), ("c_tree_broad", 5, 16), ("c_tree_dead", 15, 10)):
        t.stand(model, x, z)
    for x in range(5, 17):
        for z in range(9, 16):
            c = (x, z)
            if c in s.h and s.h[c] <= 3 and t.free(c) and any((x + dx, z + dz) not in s.h for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1))) and (x + z) % 2:
                t.tryput("reeds_01", x, z)
    for x, z in ((8, 6), (16, 5), (5, 5), (17, 6)):
        if t.free((x, z)):
            t.tryput("brazier", x, z)
    for x, z in ((6, 14), (15, 12), (14, 15), (8, 12), (16, 9)):
        if t.free((x, z)):
            t.tryput("boulders", x, z)
    for x, z in ((5, 14), (16, 13), (12, 9)):
        t.stand("c_grave", x, z, (x + z) % 4)
    scatter_cover(s)
    # MIRRORED, left to right: the long stair, its pillars and the lookout are on the east side; the river beside it; the north exit on the west ledge
    W = s.w - 1

    def mx(c):                                       # a cell, or a deck cell (x + 1000), turned over
        base, up = (c[0] % 1000, c[0] - c[0] % 1000) if c[0] >= 500 else (c[0], 0)
        return (up + W - base, c[1])

    mirrored = Blocks()
    for (x, y, z), kind in b.items():
        mirrored[(W - x, y, z)] = kind
    s.use_blocks(mirrored)
    s.h = mirrored.ground()
    for name_ in ("road", "taken", "reserved", "blocked", "bare"):
        setattr(s, name_, {mx(c) for c in getattr(s, name_)})
    s.surfaces = {mx(c): v for c, v in s.surfaces.items()}
    s.exits = {k: [mx(c) for c in v] for k, v in s.exits.items()}
    s.entries = {k: [mx(c) for c in v] for k, v in s.entries.items()}
    s.props = [(res, mx(c), (4 - yaw) % 4, nm) for res, c, yaw, nm in s.props]
    s.interact = [(k, mx(c)) for k, c in s.interact]
    s.arena_c = (W - 11, 12)
    m.finish((W - 11, 12), arena_r=3, planting=False)


# --- The Cliffside Gallery: the abbey's idea (a mountain carved and held up by columns) in another landscape. A deep dry gorge in the cliff
# terraces: a sand riverbed winds down it between a sheer west wall and the east cliff, where a gallery is cut half way up, fronted by the abbey
# kit's columns under an overhang of rock, rooms behind it. A stair is cut into the cliff from the riverbed to the gallery; a natural arch
# spans the gorge high above. Built of blocks (tools/scenes/blocks.py). ----------------------------------------------------------------------

def build_cliffside(name="battle_cliffside_gallery"):
    from blocks import Blocks
    m = Map(name, 23, "cliff_terraces", "battle", "The Cliffside Gallery", "dusk")
    s = m.s
    s.d = 21
    exits(s, 11, 11)
    W, D = 23, 21
    FLOOR, LEDGE, COL_TOP, ROOF = 2, 8, 12, 14       # the riverbed, the gallery's floor, the columns' tops, the overhang's underside
    GX = 16                                           # the east cliff's face: cut straight, so the gallery runs in one line
    b = Blocks()

    def vnoise(x, z, scale, salt):
        fx, fz = x / scale, z / scale
        ix, iz = math.floor(fx), math.floor(fz)
        tx, tz = fx - ix, fz - iz
        tx, tz = tx * tx * (3 - 2 * tx), tz * tz * (3 - 2 * tz)
        v = lambda i, j: (M.hsh(name, salt, i, j) % 1000) / 999.0
        return (v(ix, iz) * (1 - tx) + v(ix + 1, iz) * tx) * (1 - tz) + (v(ix, iz + 1) * (1 - tx) + v(ix + 1, iz + 1) * tx) * tz

    def column(x, z, top, kind=Blocks.STONE, skin=None):
        for layer in range(32):
            b.cut(x, layer, z)
        for layer in range(top + 1):
            b.put(x, layer, z, kind)
        if skin is not None:
            b.put(x, top, z, skin)

    def axis(z):                                       # the gorge winds: its middle swings a tile or two either way
        return 10.5 + 1.6 * math.sin(z * 0.38 + 0.6)

    # 1. THE LAND: riverbed, talus, sheer walls
    for x in range(W):
        for z in range(D):
            d = x - axis(z)
            if -3.5 <= d <= 3.5:
                column(x, z, FLOOR, Blocks.DRY)                                   # the dry riverbed
            elif d < -3.5:                                                         # the west: grassy talus, then a sheer wall
                t = -d - 3.5
                if t <= 2.5:
                    column(x, z, FLOOR + 1 + int(t), Blocks.STONE, Blocks.GRASS)
                else:
                    column(x, z, 16 + int(5 * vnoise(x, z, 2.6, "west")), Blocks.STONE, Blocks.GRASS)
            elif x < GX:                                                           # the east bank, up to the cliff's straight cut face
                column(x, z, FLOOR, Blocks.GRASS)
            else:                                                                  # the east: the cliff the gallery is cut into
                column(x, z, 19 + int(5 * vnoise(x, z, 3.0, "east")), Blocks.STONE, Blocks.GRASS)
    for z in range(D):                                                             # the riverbed's way, and a spring at its north end
        for x in range(int(round(axis(z))) - 1, int(round(axis(z))) + 2):
            s.road.add((x, z))
    spring = [(int(round(axis(4))) - 3 + dx, 4 + dz) for dx in (0, 1) for dz in (0, 1)]   # a spring pool at the west edge, clear of the north exit

    # 2. THE GALLERY: cut into the east cliff half way up, over its whole length. Its floor is a ledge (level 8) two tiles deep; the rock hangs over it
    # from layer 14; at its front edge stands a column every second tile. Behind it, rooms in the rock.
    def east_face(z):                                  # the cliff's cut face: one straight line
        return GX

    pillars = []
    for z in range(3, 18):
        fx = east_face(z)
        for x in (fx, fx + 1, fx + 2):                 # the ledge: solid to level 8, open from 9 to 13, the cliff on from 14
            for layer in range(LEDGE + 1, ROOF):
                b.cut(x, layer, z)
            for layer in range(0, LEDGE + 1):
                b.put(x, layer, z, Blocks.STONE)
        b.put(fx, LEDGE, z, Blocks.DRY)
        b.put(fx + 1, LEDGE, z, Blocks.DRY)
        if z % 2 == 0:                                 # a column at the front edge: from the riverbed (it stands on the slope below) to the overhang
            for layer in range(0, COL_TOP + 1):
                b.put(fx, layer, z, Blocks.STONE)
            b.cut(fx, COL_TOP + 1, z)                  # a slit: the column and the rock over it are two things (the kit's model draws the column)
            pillars.append((fx, z))
            s.bare.add((fx, z))
    # THE HALL inside the mountain: behind the gallery, the cliff is hollow its whole length (three tiles wide, five levels high), held up by a row
    # of stone pillars, a wall with doorways between it and the gallery. Its outer faces are opened, so the inside is seen from every side.
    H0, H1 = GX + 3, GX + 5                            # the hall's west and east rows: 19 .. 21; the outer wall is the map's edge, 22
    HALL_TOP = 16                                      # the hall is tall: open from 9 to 16, the rock from 17
    for z in range(1, D - 1):
        for x in range(H0, H1 + 1):
            for layer in range(LEDGE + 1, HALL_TOP + 1):
                b.cut(x, layer, z)
            for layer in range(0, LEDGE + 1):
                b.put(x, layer, z, Blocks.STONE)
            b.put(x, LEDGE, z, Blocks.DRY)
    for z in range(1, D - 1):                          # the wall between gallery and hall (x = 18), doorways in it
        door = z % 4 != 0                              # three tiles open in four: the hall is seen through the gallery
        for layer in range(LEDGE + 1, HALL_TOP + 1):
            if door and layer < ROOF:
                b.cut(GX + 2, layer, z)
            else:
                b.put(GX + 2, layer, z, Blocks.STONE)
    kit_columns = []                                   # (x, z, top level): the abbey kit's columns, drawn in place of their blocks
    for z in range(3, D - 2, 4):                       # the pillars down the middle of the hall: kit columns, a slit under the rock
        for layer in range(LEDGE + 1, HALL_TOP):
            b.put(H0 + 1, layer, z, Blocks.STONE)
        kit_columns.append((H0 + 1, z, HALL_TOP - 1))

    def arch(cells, top):                              # an opening in an outer face with a stepped arch head: full width up to top - 2, narrower above
        n = len(cells)
        for i, (x, z) in enumerate(cells):
            edge = i == 0 or i == n - 1
            for layer in range(LEDGE + 1, top + 1):
                if edge and layer > top - 2:
                    continue
                b.cut(x, layer, z)
    for z in (0, D - 1):                               # the north and south faces: a tall arched mouth into the hall at each end
        for x in range(H0, H1 + 1):
            for layer in range(0, LEDGE + 1):
                b.put(x, layer, z, Blocks.STONE)
        arch([(x, z) for x in range(H0 - 1, H1 + 2) if x < W], HALL_TOP)
        zin = 1 if z == 0 else D - 2
        for x in range(H0, H1 + 1):                    # the mouth bites up into the rock over it, deepest in the middle, and a row in
            for layer in range(HALL_TOP + 1, HALL_TOP + (4 if x == H0 + 1 else 3)):
                b.cut(x, layer, z)
                b.cut(x, layer, zin)
    for z0 in (1, 8, 15):                              # three great carved openings in the east face, five tiles wide, biting up into the rock
        arch([(W - 1, z) for z in range(z0, z0 + 5)], HALL_TOP)
        for i, z in enumerate(range(z0 + 1, z0 + 4)):
            for layer in range(HALL_TOP + 1, HALL_TOP + (3 if i == 1 else 2)):
                b.cut(W - 1, layer, z)
                b.cut(W - 2, layer, z)
    for z in (0, D - 1):                               # a kit column either side of each mouth, framing the way in
        for x in (H0 - 1, H1 + 1):
            if x >= W:
                continue
            for layer in range(0, HALL_TOP - 2):
                b.put(x, layer, z, Blocks.STONE)
            b.cut(x, HALL_TOP - 2, z)
            kit_columns.append((x, z, HALL_TOP - 3))
    # 3. THE STAIR: cut into the cliff face from the riverbed to the gallery's south end, a level a tile
    sz = 18
    for i in range(LEDGE - FLOOR):
        z = sz - i
        x = east_face(z) - 1
        column(x, z, FLOOR + 1 + i, Blocks.STONE, Blocks.DRY)
        s.road.discard((x, z))
    # 4. THE ARCH: a natural bridge of rock across the gorge, high over it (nobody walks it: it is the view)
    for x in range(W):
        for layer in (17, 18):
            for z in (9, 10):
                if layer == 17 and abs(x - axis(z)) < 2.5:
                    continue                           # the underside rises in the middle: an arch, not a beam
                if (x, layer, z) not in b:
                    b.put(x, layer, z, Blocks.STONE)
        b.put(x, 18, 9, Blocks.GRASS)

    # 5. THE STREAM: it rises at the spring, winds down the riverbed's west side and sinks into the rock above the south end. Two plank crossings.
    stream = []
    for z in range(5, 17):
        x = int(round(axis(z) - 1.2 + 0.9 * math.sin(z * 0.8)))
        stream.append((x, z))
        if z % 3 == 0:
            stream.append((x + 1, z))                  # it widens here and there
    crossings = {7, 13}
    stream = []                                        # the owner: a dry gorge has no stream, and no holes in its bed
    # 6. HOODOOS: rock spires standing in the gorge, each with a wider cap of harder stone
    # a spire on a skirt of fallen rock, waisted in the middle, a broader cap of two by two on top with grass on it
    for hx, hz, top in ((int(round(axis(6))) + 2, 6, 10), (int(round(axis(11))) - 3, 11, 12), (int(round(axis(15))) + 2, 15, 9)):
        if (hx, hz) in stream or hx >= GX:
            continue
        for dx, dz in ((0, 0), (1, 0), (0, 1), (1, 1)):    # solid from the bed up: nothing floats
            c = (hx + dx, hz + dz)
            if c[0] >= GX - 1:
                continue
            column(c[0], c[1], top - (dx + dz) % 2, Blocks.STONE, Blocks.GRASS)
            s.road.discard(c)
    # 7. THE WEST WALL: lips of rock hang out over the talus, so the face is not one flat plane
    for z in ():                                       # (the lips floated over the talus: taken out)
        if M.hsh(name, "lip", z) % 3 == 0:
            for x in range(W):
                if x - axis(z) >= -5.0:
                    break
                lx = x
            for layer in (12, 13):
                b.put(lx + 1, layer, z, Blocks.STONE)
    # 8. THE BRIDGE: planks across the gorge at the gallery's height, from the gallery to a ledge in the west cliff, a cave behind the ledge
    BZ = 9
    west = 0
    for x in range(W):
        if x - axis(BZ) < -3.5 - 2.5:                  # the sheer west wall starts here
            west = x
    for x in range(west - 1, west + 2):                # the ledge: cut back into the wall at the gallery's level, three tiles long
        for z in (BZ - 1, BZ, BZ + 1):
            for layer in range(LEDGE + 1, LEDGE + 5):
                b.cut(x, layer, z)
            for layer in range(0, LEDGE + 1):
                b.put(x, layer, z, Blocks.STONE)
    for x in range(west - 4, west - 1):                # the cave behind it
        for z in (BZ - 1, BZ, BZ + 1):
            if x >= 0:
                for layer in range(LEDGE + 1, LEDGE + 4):
                    b.cut(x, layer, z)
    for x in range(west + 2, GX):                      # the planks: one layer at the ledge's level, nothing under them but the gorge
        b.put(x, LEDGE, BZ, Blocks.WOOD)
    s.use_blocks(b)
    s.h = b.ground()
    for c in pillars:
        s.blocked.add(c)
        s.taken.add(c)
        s.road.discard(c)
    t = Tools(m, name, None, protect=set(s.road))
    for x, z in pillars:
        t.hang("a_col%d_win" % COL_TOP, x, z)          # the abbey kit's lancet columns
    for x, z, top in kit_columns:                      # the hall's pillars and the mouths' columns
        s.bare.add((x, z))
        s.blocked.add((x, z))
        s.taken.add((x, z))
        t.hang("a_col%d_win" % top, x, z)
    for model, x, z in (("c_tree_dead", 2, 4), ("c_tree_broad", 3, 15), ("c_tree_young", 4, 9), ("c_tree_willow", int(round(axis(2))) + 2, 3),
                        ("c_tree_dead", 5, 19)):
        t.stand(model, x, z)
    for model, x, z in (("c_tree_broad", 20, 6), ("c_tree_tall", 21, 13)):   # two trees on the east cliff's top, which had none
        top = max(y for (bx, y, bz) in b if bx == x and bz == z)
        ground = s.h.get((x, z), 0)
        stem = "map_%s_top%d_%d" % (model, top, ground)
        M.write_prop(os.path.join(S.PROPS, stem + ".tscn"), "res://scripts/explore/synty_prop.gd", stem.title().replace("_", ""),
                     [("kind", S.DECOR), ("footprint", M.vec_array([(0, 0)])),
                      ("pieces", json.dumps([["res://art/kit/props/map/%s.gltf" % model, {}, "", 0.0, (top - ground) * M.STEP / M.KIT_SCALE, 0.0, 0]])),
                      ("piece_scale", repr(M.KIT_SCALE))])
        s.props.append(("res://scenes/explore/props/%s.tscn" % stem, (x, z), M.hsh(name, model, x, z) % 4, "%s%d" % (stem.title().replace("_", ""), len(s.props))))
    for x, z in stream:                                # willows and reeds along the stream
        for dx in (-1, 2):
            c = (x + dx, z)
            if c in s.h and s.h[c] == FLOOR and t.free(c) and M.hsh(name, "bank", x, z) % 3 == 0:
                if M.hsh(name, "kind", x, z) % 4 == 0:
                    t.stand("c_tree_willow", *c)
                else:
                    t.tryput("reeds_01", *c)
    for x, z in ((int(round(axis(6))) - 2, 6), (int(round(axis(12))) + 2, 12), (int(round(axis(15))) - 2, 15), (int(round(axis(9))) + 1, 9)):
        if t.free((x, z)):
            t.tryput("boulders", x, z)
    for z in (6, 12):
        x = east_face(z) + 1
        if t.free((x, z)):
            t.tryput("brazier", x, z)
    for x, z in ((int(round(axis(17))) - 3, 17), (int(round(axis(4))) - 3, 4)):
        t.stand("c_grave", x, z, (x + z) % 4)
    scatter_cover(s)
    s.arena_c = (int(round(axis(10))), 10)
    m.finish(s.arena_c, arena_r=3, planting=False)


# --- Deep forest: "The Chapel Over the Ravine", forest_1's variation. An oak on the ravine's lip has leant out over the drop and torn the
# chapel's east end down with it; its trunk now spans the ravine, and the outlaws walk it up to their roost on the far bank. The bell tower
# still stands in the north-west, a lookout over the wreck. ----------

def forest_2(name="forest_2"):
    m = Map(name, 23, "deep_forest", "treasure", "The Chapel Over the Ravine", "noon")
    s = m.s
    s.d = 21
    s.h = {}
    land = Land(23, 21)
    land.rect("g3", 0, 0, 13, 20)                   # the west bank: the chapel's ground
    land.rect("g4", 0, 0, 7, 0)
    land.rect("g2", 12, 10, 13, 14)                 # the nave's east end, slid a level toward the drop
    land.rect("g0", 14, 0, 18, 20)                  # the ravine's bed, three levels under the chapel
    land.rect("w0", 16, 0, 17, 20)                  # the creek down its middle
    land.rect("g0", 16, 17, 17, 18)                 # the ford: a bar of gravel under the root arch
    land.rect("g2", 14, 10, 14, 14)                 # rubble of the nave's fall: steps down into the bed
    land.rect("g1", 15, 10, 15, 14)
    land.rect("g1", 18, 15, 18, 19)                 # and a step up out of it on the east
    land.rect("g4", 19, 0, 22, 9)                   # the east bank: high where the roost stands
    land.rect("g5", 21, 0, 22, 4)
    land.rect("g2", 19, 10, 22, 20)                 # and low south of it, a shelf over the creek
    land.put("g3", (22, 10), (21, 10), (22, 11))    # up from the shelf to the high bank
    # the ways: from the graveyard (S1) through the door, down the nave, across the ford, up the east bank to N1
    land.rect("r3", 6, 15, 6, 20)
    land.rect("r3", 6, 12, 11, 12)
    land.rect("r2", 12, 12, 14, 12)
    land.rect("r1", 15, 12, 15, 12)
    land.rect("r0", 15, 13, 15, 17)
    land.rect("r0", 16, 17, 17, 17)
    land.rect("r1", 18, 17, 18, 17)
    land.rect("r2", 19, 17, 21, 17)
    land.rect("r2", 21, 11, 21, 16)
    land.rect("r4", 21, 0, 21, 9)
    lay_land(m, land)
    exits(s, 21, 6)
    t = Tools(m, name, land, protect=set(s.road))

    def high(cells, level):                          # a model's top walked as the ground (its model draws it)
        for c in cells:
            s.h[c] = level
            s.bare.add(c)
            s.taken.add(c)
            s.road.discard(c)
            s.surfaces.pop(c, None)

    # the bell tower in the north-west, where forest_1's oak stood: its top a lookout at level 8, a stair of fallen blocks up to it
    solid(s, [(x, 2) for x in (3, 4, 5)])
    high([(x, z) for x in (3, 4, 5) for z in (3, 4)], 8)
    t.hang("c_belltower", 4, 3)
    for c, level in (((4, 5), 7), ((4, 6), 6), ((4, 7), 5), ((4, 8), 4)):
        high([c], level)
        write_structure_prop("m_block%d" % level, level)
        s.props.append(("res://scenes/explore/props/map_m_block%d_%d.tscn" % (level, level), c, 0, "Step%d" % len(s.props)))
    # the leaning oak on the ravine's lip: its bole on two tiles west of the trunk's foot, the trunk walked over the ravine a level a tile
    # from level 4 to the outlaws' high floor at 8 (c_lean_oak)
    solid(s, [(x, z) for x in (11, 12) for z in (6, 7, 8)])
    high([(13, 7)], 4)
    trunk = {(14, 7): 5, (15, 7): 6, (16, 7): 7, (17, 7): 8, (18, 7): 8}
    t.hang("c_lean_oak", 13, 7)
    # the outlaws' roost on the far bank: the high floor level with the tower, the rope bridge over the ravine to it,
    # a short rope down to the low floor over the shelf, and a ladder up from the shelf
    def at(model, x, z, level):
        ground = s.h.get((x, z), 0)
        stem = "map_%s_at%d_%d" % (model, level, ground)
        M.write_prop(os.path.join(S.PROPS, stem + ".tscn"), "res://scripts/explore/synty_prop.gd", stem.title().replace("_", ""),
                     [("kind", S.DECOR), ("footprint", M.vec_array([(0, 0)])),
                      ("pieces", json.dumps([["res://art/kit/props/map/%s.gltf" % model, {}, "", 0.0, (level - ground) * M.STEP / M.KIT_SCALE, 0.0, 0]])),
                      ("piece_scale", repr(M.KIT_SCALE))])
        s.props.append(("res://scenes/explore/props/%s.tscn" % stem, (x, z), 0, "%s%d" % (stem.title().replace("_", ""), len(s.props))))

    ropes = {(20, 9): (7, "z"), (20, 10): (7, "z")}
    lofts = {(x, z): 8 for x in (19, 20, 21) for z in (6, 7, 8)}
    lofts.update({(x, z): 6 for x in (19, 20, 21) for z in (11, 12, 13)})
    lofts.update({c: v[0] for c, v in ropes.items()})
    lofts.update(trunk)
    for c, level in lofts.items():
        s.decks[c] = level
        s.bare.add((c[0] + 1000, c[1]))
    for (x, z), (level, along) in ropes.items():
        at("c_rope_" + along, x, z, level)
    t.hang("c_roost_hi", 20, 7)
    t.hang("c_roost_low", 20, 12)
    s.ladders.append(((20, 14), (1020, 13)))
    s.taken.add((20, 14))
    t.hang("c_ladder6", 20, 14)
    # one of the oak's roots thrown over the ravine, the ford under it
    solid(s, [(14, 17), (20, 17)])
    for c in ((14, 17), (20, 17)):
        s.road.discard(c)
    s.road.update({(14, 16), (14, 18)})
    t.hang("c_rootarch", 17, 17)
    # the chapel: tall windows along the nave's north side, broken walls on the west and south, the door at x 6, the east end gone
    for x, kind in ((7, "m_pier"), (8, "m_window_tall"), (9, "m_window_tall"), (10, "m_pier")):
        m.put(kind, x, 9)
    for x, z, kind, yaw in ((1, 10, "wall_high", 1), (1, 11, "wall_mid", 1), (1, 13, "wall_low", 1), (1, 14, "wall_mid", 1),
                            (2, 15, "wall_mid", 0), (3, 15, "wall_high", 0), (4, 15, "wall_mid", 0), (8, 15, "wall_mid", 0),
                            (9, 15, "wall_high", 0), (10, 15, "wall_low", 0), (11, 15, "wall_low", 0)):
        m.put(kind, x, z, yaw)
    # the graveyard before the door
    for x, z in ((3, 17), (4, 19), (2, 18), (9, 18), (10, 17), (8, 20)):
        t.stand("c_grave", x, z, (x + z) % 4)
    # the wood: trees of each shape about the edges, willows down the ravine, the outlaws' loot by their ladder
    for model, cells in (("c_tree_broad", [(0, 6), (9, 1), (0, 16), (13, 19)]),
                         ("c_tree_tall", [(10, 3), (0, 19), (22, 6), (12, 2)]),
                         ("c_tree_dead", [(10, 6), (0, 12)]),
                         ("c_tree_willow", [(15, 3), (18, 8), (14, 3)]),
                         ("c_tree_young", [(11, 18), (5, 17), (22, 15), (19, 20), (8, 3)])):
        for c in cells:
            t.stand(model, *c)
    for fam, cells in (("crate_stack", [(19, 15), (22, 12)]),
                       ("rubble", [(12, 14), (14, 13), (15, 6), (11, 9)]),
                       ("pine", [(0, 0), (8, 0), (10, 0), (13, 0), (14, 0), (19, 0), (22, 0), (0, 5), (22, 8), (22, 19), (0, 20), (12, 20)]),
                       ("boulders", [(18, 2), (14, 19), (18, 10), (2, 12)]),
                       ("reeds_01", [(15, 1), (18, 5), (15, 14), (18, 19), (18, 12)])):
        for c in cells:
            if t.free(c):
                t.tryput(fam, *c)
    climb = [(4, 5), (4, 6), (4, 7), (4, 8), (13, 7), (20, 14), (6, 12), (15, 15), (19, 17), (21, 5)]
    m.check_floors(climb)
    scatter_cover(s, grass_share=0.2)
    s.arena_c = (8, 12)
    m.finish(s.arena_c, arena_r=3, planting=False)


# --- Ruined hill miniboss: "The Pilgrim's Climb", rebuilt in blocks at full height. A hill fills the north-east, twice the old height, its
# heart a cirque: a pool on the summit falls to a middle pond and again into a lagoon at the foot, open to the meadow in the south. The
# pilgrim road is cut into the west flank as a ledge, through two rock gates, past the north exit, along the north rim and onto the
# summit, where the hermitage's broken chapel and its bell tower stand. A chapel yard in the south-west meadow. ----------------------------

def build_climb_blocks(name="waterfall_1"):
    from blocks import Blocks
    m = Map(name, 23, "ruined_hill", "miniboss", "The Pilgrim's Climb", "noon")
    s = m.s
    s.d = 21
    exits(s, 8, 5)
    W, D = 23, 21
    b = Blocks()

    def noise(x, z, salt):
        return (M.hsh(name, salt, x, z) % 1000) / 999.0

    def column(x, z, top, skin=Blocks.GRASS, kind=Blocks.STONE):
        for layer in range(32):
            b.cut(x, layer, z)
        for layer in range(top + 1):
            b.put(x, layer, z, kind)
        b.put(x, top, z, skin)

    # 1. THE HILL: a cone round the summit with a shoulder on the west, banded in terraces of two levels
    def hill(x, z):
        d = math.hypot(x - 15, (z - 4) / 0.9)
        v = 23.5 - 1.45 * d + 4.0 * math.exp(-((x - 6) ** 2 + (z - 5) ** 2) / 14.0) + 0.8 * math.sin(x * 0.9 + z * 0.5)
        return max(2, min(20, 2 * int(round(v / 2))))
    h = {(x, z): hill(x, z) for x in range(W) for z in range(D)}
    feature = {}
    for x in range(16, 22):                             # the summit pad
        for z in range(1, 7):
            feature[(x, z)] = 20
    for x in range(9, 16):                              # the pool's banks
        for z in range(1, 6):
            feature[(x, z)] = 18
    for x in range(10, 15):                             # the middle pond's rim
        for z in (5, 6):
            feature[(x, z)] = 11
    lagoon = [(x, z) for x in range(10, 15) for z in range(7, 12)] + [(9, 9), (9, 10), (15, 9), (15, 10), (10, 12), (11, 12), (12, 12)]
    for x in range(8, 17):                              # the cirque's mouth: open to the meadow
        for z in range(12, 16):
            feature[(x, z)] = 2 if z >= 13 or not 9 <= x <= 15 else 3
    h.update(feature)

    # 2. THE ROAD: from the south gate up the west flank, past the north exit, along the north rim, onto the summit
    way = [(5, 20), (5, 17), (7, 14), (7, 11), (6, 8), (6, 5), (7, 3), (8, 1), (9, 0), (15, 0), (16, 1), (16, 2)]
    cells = []
    for (ax, az), (bx, bz) in zip(way, way[1:]):
        n = max(abs(bx - ax), abs(bz - az))
        for k in range(n):
            c = (round(ax + (bx - ax) * k / n), round(az + (bz - az) * k / n))
            if cells and c[0] != cells[-1][0] and c[1] != cells[-1][1]:
                cells.append((c[0], cells[-1][1]))
            if c not in cells:
                cells.append(c)
    cells.append(way[-1])
    levels = {c: 2 + int(round(18 * i / (len(cells) - 1))) for i, c in enumerate(cells)}
    north = levels[(8, 1)]
    for x in range(7, 10):                              # the north exit's landing, level with the road there
        for z in range(0, 3):
            if (x, z) not in levels:
                h[(x, z)] = north
    for c, lv in levels.items():                        # the ledge: the road, and its shoulders cut down to it
        h[c] = lv
        for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            n2 = (c[0] + dx, c[1] + dz)
            if n2 in h and n2 not in levels and n2 not in feature and n2 not in lagoon and h[n2] > lv:
                h[n2] = lv

    WATCH = levels[(6, 6)] if (6, 6) in levels else levels[min(levels, key=lambda c: abs(c[0] - 6) + abs(c[1] - 6))]
    for x in range(2, 6):                               # the watch ruin's pad on the west shoulder, level with the road beside it
        for z in range(4, 8):
            if (x, z) not in levels:
                h[(x, z)] = WATCH
    # lay the land: rock with grass on it; stone lips where a terrace drops two or more
    for (x, z), top in h.items():
        if (x, z) in lagoon:
            column(x, z, 1, Blocks.STONE)
            continue
        low = min(h.get((x + dx, z + dz), top) for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1)))
        skin = Blocks.ROAD if (x, z) in levels else (Blocks.STONE if top - low >= 4 and noise(x, z, "lip") < 0.45 else Blocks.GRASS)
        column(x, z, top, skin)
    for x in range(10, 15):                             # the pool's bed and the pond's
        for z in range(2, 5):
            column(x, z, 17, Blocks.STONE)
    for x in range(11, 14):
        for z in (5, 6):
            column(x, z, 10, Blocks.STONE)

    # the walked tops of the kit's structures: a floor of cubes under each model's deck (the model draws it; the cubes are hidden)
    herm = [(x, z) for x in (17, 18, 19) for z in (3, 4)]
    wcells = [(x, z) for x in (2, 3, 4) for z in (4, 5, 6)]
    for cells_, top in ((herm, 24), (wcells, WATCH + 4)):
        for x, z in cells_:
            b.put(x, top, z, Blocks.STONE)
            s.bare.add((x + 1000, z))
    s.use_blocks(b)
    s.h = b.ground()
    s.road |= {c for c in levels if c[1] > 0}            # the stretch along the north rim is paved like the rest, but it is no exit
    for (x, z), lv in s.h.items():                      # the grass-topped tiles are painted as grass (the region's bare ground otherwise)
        if b.get((x, max(y for (bx, y, bz) in b if bx == x and bz == z), z)) == Blocks.GRASS:
            s.surfaces[(x, z)] = "grass"
    t = Tools(m, name, None, protect=set(levels))
    t.protect |= {(x, 7) for x in range(2, 6)} | {(x, z) for x in range(16, 20) for z in (5, 6)} | {(16, 3), (16, 4)}   # the ways to the two ladders
    # the waters
    pool = [(x, z) for x in range(10, 15) for z in range(2, 5)]
    pond = [(x, z) for x in range(11, 14) for z in (5, 6)]
    for cells_, model in ((pool, "c_pc_water17"), (pond, "c_pc_water10"), (lagoon, "c_pc_water1")):
        solid(s, cells_)
        for c in cells_:
            t.hang(model, *c)
    for x in range(11, 14):
        t.hang("c_pc_fall_hi", x, 5)
        t.hang("c_pc_fall_lo", x, 7)
    def lifted(model, x, z, shift):                     # a kit structure made for a lower hill, raised by `shift` levels to stand on this one
        ground = s.h.get((x, z), 0)
        stem = "map_%s_up%d_%d" % (model, shift, ground)
        y = (-(ground - M.BASE) + shift) * M.STEP / M.KIT_SCALE
        M.write_prop(os.path.join(S.PROPS, stem + ".tscn"), "res://scripts/explore/synty_prop.gd", stem.title().replace("_", ""),
                     [("kind", S.DECOR), ("footprint", M.vec_array([(0, 0)])),
                      ("pieces", json.dumps([["res://art/kit/props/map/%s.gltf" % model, {}, "", 0.0, y, 0.0, 0]])),
                      ("piece_scale", repr(M.KIT_SCALE))])
        s.props.append(("res://scenes/explore/props/%s.tscn" % stem, (x, z), 0, "%s%d" % (stem.title().replace("_", ""), len(s.props))))

    # the hermitage on the summit (the kit's, made for a summit at 10): its tower's top a lookout four levels up, a ladder to it
    solid(s, herm)
    lifted("c_hermit_tower", 18, 4, 10)
    s.ladders.append(((18, 5), (1018, 4)))
    s.taken.add((18, 5))
    lifted("c_lad_10_14", 18, 5, 10)
    for fam, x, z, yaw in (("wall_mid", 16, 2, 0), ("wall_low", 17, 2, 0), ("wall_high", 20, 2, 0), ("wall_low", 20, 3, 1), ("wall_mid", 20, 6, 1),
                           ("wall_low", 16, 6, 0), ("wall_mid", 17, 6, 0), ("wall_low", 19, 6, 0)):                         # the court open on the west, where the road arrives
        if t.free((x, z)):
            t.tryput(fam, x, z, yaw)
    for x, z in ((21, 5), (21, 2), (21, 3)):
        t.stand("c_grave", x, z, (x + z) % 4)
    # the watch ruin on the west shoulder (the kit's, made for a pad at 9), its deck four levels up, a ladder from the road's side
    solid(s, wcells)
    lifted("c_watch_ruin_9", 3, 5, WATCH - 9)
    s.ladders.append(((3, 7), (1003, 6)))
    s.taken.add((3, 7))
    lifted("c_lad_9_13", 3, 7, WATCH - 9)
    # ruined gate arches over the road at two of its straights (zero = the ground they stand on)
    for frac in (0.3, 0.55):
        i = int(len(cells) * frac)
        c, prev, nxt = cells[i], cells[i - 1], cells[i + 1]
        along_z = abs(nxt[1] - prev[1]) >= abs(nxt[0] - prev[0])
        sides = [(c[0] - 1, c[1]), (c[0] + 1, c[1])] if along_z else [(c[0], c[1] - 1), (c[0], c[1] + 1)]
        if all(q in s.h and q not in s.taken for q in sides):
            write_structure_prop("c_pil_arch", 1)          # zero = the road's own ground; the road under it stays open
            s.props.append(("res://scenes/explore/props/map_c_pil_arch_1.tscn", c, 0 if along_z else 1, "PilArch%d" % len(s.props)))
            solid(s, sides)
    # the chapel yard in the south-west meadow, the east cloister, the meadow's well and cart
    for fam, x, z, yaw in (("wall_mid", 1, 11, 0), ("wall_low", 2, 11, 0), ("wall_high", 3, 11, 0), ("wall_low", 1, 12, 1), ("wall_mid", 1, 13, 1),
                           ("arcade", 21, 14, 1), ("arcade", 21, 17, 1), ("wall_mid", 18, 18, 1), ("wall_low", 12, 20, 0), ("wall_mid", 13, 20, 0)):
        if t.free((x, z)):
            t.tryput(fam, x, z, yaw)
    t.stand("c_well", 8, 17)
    t.stand("c_cart", 7, 18)
    t.stand("c_woodstack", 4, 15)
    t.stand("c_fence", 14, 14)
    # wayside shrines at the road's turns, graves in the chapel yard, trees on the meadow and the terraces
    for frac in (0.15, 0.42, 0.7):
        i = int(len(cells) * frac)
        for dx, dz in ((2, 0), (-2, 0), (0, 2), (0, -2), (1, 1), (-1, -1), (1, -1), (-1, 1)):
            c = (cells[i][0] + dx, cells[i][1] + dz)
            if t.free(c) and c not in levels and abs(s.h[c] - levels[cells[i]]) <= 1:
                t.stand("c_shrine", c[0], c[1], (dx + 2 * dz) % 4)
                break
    for x, z in ((2, 13), (3, 14), (2, 15), (4, 13), (3, 16)):
        t.stand("c_grave", x, z, (x + z) % 4)
    for model, x, z in (("c_tree_broad", 1, 18), ("c_tree_dead", 0, 9), ("c_tree_broad", 20, 16), ("c_tree_young", 18, 18), ("c_tree_tall", 22, 13),
                        ("c_tree_young", 10, 17), ("c_tree_broad", 15, 19), ("c_tree_dead", 21, 9), ("c_tree_tall", 3, 3), ("c_tree_young", 12, 15),
                        ("c_tree_tall", 18, 11), ("c_tree_young", 7, 18)):
        t.stand(model, x, z)
    for x, z in ((8, 14), (16, 13), (13, 16), (6, 12)):
        if t.free((x, z)):
            t.tryput("boulders", x, z)
    for x, z in ((9, 12), (15, 12), (8, 9), (16, 8), (13, 13), (9, 13), (15, 13)):      # reeds and willows round the lagoon
        if t.free((x, z)):
            t.tryput("reeds_01", x, z)
    for x, z in ((8, 11), (16, 11), (16, 10)):
        t.stand("c_tree_willow", x, z)
    for (x, z), lv in sorted(s.h.items()):              # the hill's terraces: pines in clumps, wildflowers and flowers on the ledges
        if not t.free((x, z)) or (x, z) in levels or (x, z) in lagoon:
            continue
        r = M.hsh(name, "green", x, z) % 100
        if lv >= 6 and r < 16:
            t.tryput("pine", x, z)
        elif r < 34:
            t.tryput("wildflowers" if r % 2 else "flowers", x, z)
    scatter_cover(s, grass_share=0.1, stone_share=0.04)
    s.arena_c = (11, 15)
    m.finish(s.arena_c, arena_r=3, planting=False)


# --- Cliff terraces miniboss: "The Open Quarry", rebuilt in blocks at full height. The pit is cut into the mountain in benches four levels
# deep: its floor (2) opens south to the quarry road, a lower bench (6), an upper bench (10), the rim (14), and the cut face behind rising to 20.
# Stairs are cut down the benches on the west and the east. The kit's structures stand where they did, raised to the new heights: the
# treadwheel crane on its pad, the block stuck in its niche, the stonecutters' lodge on the west rim, the gantry across the pit on timber
# trestles (now on piers of stacked stone), the gate on the road. ----------------------------------------------------------------------

def build_quarry_blocks(name="quarry_1"):
    from blocks import Blocks
    m = Map(name, 23, "cliff_terraces", "miniboss", "The Open Quarry", "noon")
    s = m.s
    s.d = 21
    s.exits = {"N1": M.side_cells(s, "N", 2), "S1": M.side_cells(s, "S", 11)}
    s.entries = {k: M.entry_cells(v, k[0]) for k, v in s.exits.items()}
    s.reserved = {c for k in s.exits for c in s.exits[k] + s.entries[k]}
    W, D = 23, 21
    RIM, UPPER, LOWER, FLOOR, FACE, DECK = 14, 10, 6, 2, 20, 16
    b = Blocks()
    h, skin = {}, {}

    def area(code_level, kind, x0, z0, x1, z1):
        for x in range(x0, x1 + 1):
            for z in range(z0, z1 + 1):
                h[(x, z)], skin[(x, z)] = code_level, kind

    area(RIM, Blocks.DRY, 0, 0, 22, 13)                 # the rim: dust and spoil
    area(FLOOR, Blocks.GRASS, 0, 14, 22, 20)            # the lowland road in the south
    area(4, Blocks.DRY, 0, 14, 2, 20)                   # spoil heaps either side of it
    area(4, Blocks.DRY, 20, 14, 22, 20)
    area(3, Blocks.DRY, 3, 14, 3, 20)
    area(3, Blocks.DRY, 19, 14, 19, 20)
    area(FACE, Blocks.STONE, 4, 0, 18, 3)               # the cut face
    area(UPPER, Blocks.STONE, 5, 4, 17, 13)             # the upper bench
    area(LOWER, Blocks.STONE, 6, 6, 16, 13)             # the lower bench
    area(FLOOR, Blocks.STONE, 8, 8, 14, 13)             # the pit floor
    area(UPPER, Blocks.STONE, 6, 3, 10, 3)              # the niche the stuck block sits in
    area(UPPER, Blocks.STONE, 13, 4, 16, 7)             # the crane's pad
    # the stairs cut down the benches: floor to lower bench, lower to upper, upper to the rim, on the west and on the east
    for c, lv in (((7, 13), 3), ((7, 12), 4), ((7, 11), 5), ((6, 9), 7), ((6, 8), 8), ((6, 7), 9), ((6, 6), 10),
                  ((4, 13), 11), ((4, 12), 12), ((4, 11), 13),
                  ((15, 13), 3), ((15, 12), 4), ((15, 11), 5), ((16, 10), 7), ((16, 9), 8), ((16, 8), 9),
                  ((18, 13), 11), ((18, 12), 12), ((18, 11), 13)):
        h[c], skin[c] = lv, Blocks.STONE
    # the bites a real quarry has: a ragged edge on the benches, a collapsed corner
    for c, lv in (((9, 8), 4), ((13, 8), 4), ((17, 4), 12), ((5, 4), 12)):
        h[c] = lv
    for (x, z), top in h.items():
        for layer in range(top + 1):
            b.put(x, layer, z, Blocks.STONE)
        b.put(x, top, z, skin[(x, z)])
    # piers of stacked stone under the gantry's trestles, and the gantry's walked deck (the kit's planks draw it; the cubes are hidden)
    for x in (7, 11, 15):
        for layer in range(h[(x, 9)] + 1, 8):
            b.put(x, layer, 9, Blocks.STONE)
    crane = [(x, z) for x in (14, 15, 16) for z in (4, 5, 6)]
    for x in range(5, 18):
        b.put(x, DECK, 9, Blocks.WOOD)
        s.bare.add((x + 1000, 9))
    for x, z in crane:                                  # the crane's top: a lookout six levels over its pad
        b.put(x, UPPER + 6, z, Blocks.WOOD)
        s.bare.add((x + 1000, z))
    s.use_blocks(b)
    s.h = b.ground()
    for c in s.h:
        if skin.get(c) == Blocks.GRASS:
            s.surfaces[c] = "grass"
    road = {(11, z) for z in range(14, 21)} | {(10, z) for z in range(14, 21)} | {(12, z) for z in range(14, 21)}
    s.road |= road
    t = Tools(m, name, None, protect=set(road))
    t.protect |= {(4, 9), (18, 9), (15, 7), (4, 10), (18, 10)}

    def lifted(model, x, z, shift):                     # a kit structure made for the lower quarry, raised by `shift` levels
        ground = s.h.get((x, z), 0)
        stem = "map_%s_up%d_%d" % (model, shift, ground)
        y = (-(ground - M.BASE) + shift) * M.STEP / M.KIT_SCALE
        M.write_prop(os.path.join(S.PROPS, stem + ".tscn"), "res://scripts/explore/synty_prop.gd", stem.title().replace("_", ""),
                     [("kind", S.DECOR), ("footprint", M.vec_array([(0, 0)])),
                      ("pieces", json.dumps([["res://art/kit/props/map/%s.gltf" % model, {}, "", 0.0, y, 0.0, 0]])),
                      ("piece_scale", repr(M.KIT_SCALE))])
        s.props.append(("res://scenes/explore/props/%s.tscn" % stem, (x, z), 0, "%s%d" % (stem.title().replace("_", ""), len(s.props))))

    def at(model, x, z, level):                         # zero is the walking surface of `level`
        ground = s.h.get((x, z), 0)
        stem = "map_%s_at%d_%d" % (model, level, ground)
        M.write_prop(os.path.join(S.PROPS, stem + ".tscn"), "res://scripts/explore/synty_prop.gd", stem.title().replace("_", ""),
                     [("kind", S.DECOR), ("footprint", M.vec_array([(0, 0)])),
                      ("pieces", json.dumps([["res://art/kit/props/map/%s.gltf" % model, {}, "", 0.0, (level - ground) * M.STEP / M.KIT_SCALE, 0.0, 0]])),
                      ("piece_scale", repr(M.KIT_SCALE))])
        s.props.append(("res://scenes/explore/props/%s.tscn" % stem, (x, z), 0, "%s%d" % (stem.title().replace("_", ""), len(s.props))))

    # the treadwheel crane on its pad (made for a pad at 6), a ladder to its top
    solid(s, crane)
    lifted("c_q_crane", 15, 5, UPPER - 6)
    s.ladders.append(((15, 7), (1015, 6)))
    s.taken.add((15, 7))
    lifted("c_lad_6_12", 15, 7, UPPER - 6)
    # the stuck block in its niche (made for a niche at 6), the stonecutters' lodge on the west rim (made for a rim at 8)
    solid(s, [(x, 3) for x in (7, 8, 9)])
    lifted("c_q_stuck", 8, 3, UPPER - 6)
    solid(s, [(x, z) for x in (1, 2, 3) for z in (6, 7, 8)])
    lifted("c_q_lodge", 2, 7, RIM - 8)
    # the gantry: planks two levels over the rim on trestles (made for a deck at 10), lean ladders up from each rim
    for x in (7, 11, 15):
        solid(s, [(x, 9)])
        lifted("c_q_trestle", x, 9, DECK - 10)
    for x in range(5, 18):
        at("c_q_deck", x, 9, DECK)
        for side in ("n", "s"):
            at("c_wrail_" + side, x, 9, DECK)
    s.ladders.append(((4, 9), (1005, 9)))
    s.ladders.append(((18, 9), (1017, 9)))
    t.stand("c_ladder_lean", 4, 8)
    t.stand("c_ladder_lean", 18, 8)
    # the gate on the quarry road (zero = the plane of level 1; the road is at 2, as it was)
    solid(s, [(10, 17), (12, 17)])
    t.hang("c_q_gate", 11, 17)
    # heaps of cut blocks where the work was, the carts and gear of the work
    for x, z in ((7, 5), (8, 11), (13, 11), (20, 7), (21, 9), (19, 12), (1, 12), (3, 12), (8, 16), (14, 16), (16, 18)):
        t.stand("c_q_blocks", x, z, (x + z) % 4)
    for model, x, z in (("c_cart", 12, 10), ("c_wreck", 10, 12), ("c_ladder_lean", 9, 10), ("c_woodstack", 5, 5), ("c_woodstack", 6, 12),
                        ("c_fence", 17, 11), ("c_cart", 15, 19), ("c_woodstack", 7, 19)):
        t.stand(model, x, z)
    # the green: pines along the rim and the spoil, the lowland's trees, flowers and grass at the road's sides
    for model, x, z in (("c_tree_broad", 1, 18), ("c_tree_young", 4, 16), ("c_tree_broad", 21, 17), ("c_tree_young", 18, 19), ("c_tree_tall", 6, 18),
                        ("c_tree_tall", 17, 15), ("c_tree_dead", 22, 14)):
        t.stand(model, x, z)
    for (x, z), lv in sorted(s.h.items()):
        if not t.free((x, z)):
            continue
        r = M.hsh(name, "green", x, z) % 100
        rim = lv == RIM and (x <= 4 or x >= 18 or z <= 3)
        if rim and r < 22:
            t.tryput("pine", x, z)
        elif (rim or z >= 14) and r < 44:
            t.tryput("wildflowers" if r % 2 else "flowers", x, z)
    scatter_cover(s, grass_share=0.1, stone_share=0.04)
    s.arena_c = (11, 11)
    m.finish(s.arena_c, arena_r=3, planting=False)


def build_mill_blocks(name="aqueduct_2"):
    from blocks import Blocks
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
    # the gorge raised in blocks: its walls stand 13 to 16 high round the dam, which keeps its own heights (pond 5, deck 7, spur 8)
    for (x, z), code in land.c.items():
        if code != "g8" or (x >= 16 and z <= 7) or (x, z) == (15, 5) or (5 <= x <= 14 and z in (5, 6)):
            continue
        r = M.hsh(name, "wall", x, z) % 3
        s.h[(x, z)] = (16 if z <= 4 else 15) - (r == 0) if x <= 7 else 13 + (r == 0)
        s.surfaces[(x, z)] = "grass"
    for x in range(14, 19):                         # the east block steps down toward the camera in clean ledges, now tall
        for z, lv in ((9, 12), (10, 12), (11, 11), (12, 10)):
            s.h[(x, z)] = lv
    for x in range(3, 7):
        s.h[(x, 12)] = 11
    b = Blocks()
    kinds = {"grass": Blocks.GRASS, "stone": Blocks.STONE, "dry": Blocks.DRY}
    dam = {(x, z) for x in range(5, 15) for z in (5, 6)}
    for (x, z), top in s.h.items():
        if (x, z) in dam:
            continue
        for layer in range(top + 1):
            b.put(x, layer, z, Blocks.STONE)
        b.put(x, top, z, kinds.get(s.surfaces.get((x, z)), Blocks.GRASS))
    for x, z in dam:                                # the dam: its walk is the top of its blocks (the kit's walls and falls draw it)
        for layer in range(8):
            b.put(x, layer, z, Blocks.STONE)
        s.bare.add((x, z))
    for x in (16, 17, 18):                          # the mill tower's walked top
        for z in (3, 4, 5):
            b.put(x, 12, z, Blocks.WOOD)
            s.bare.add((x + 1000, z))
    s.use_blocks(b)
    s.h = b.ground()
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
        M.write_prop(os.path.join(S.PROPS, stem + ".tscn"), "res://scripts/explore/synty_prop.gd", stem.title().replace("_", ""),
                     [("kind", S.DECOR), ("footprint", M.vec_array([(0, 0)])),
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
    for x in range(5, 15):                          # the rails along the dam's walk
        at("c_rail_n", x, 5, 7)
        at("c_rail_s", x, 6, 7)
    # the fortress-mill on the spur, its door to the south
    solid(s, [(x, z) for x in (16, 17, 18) for z in (3, 4, 5)])
    hang("c_mill_tower", 17, 4)
    s.ladders.append(((17, 6), (1017, 5)))
    s.taken.add((17, 6))
    hang("c_lad_8_12", 17, 6)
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
        if (x, z) in s.h and (x, z) not in s.taken and (x, z) not in s.reserved and s.h[(x, z)] <= 8:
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
    t = Tools(m, name, None, protect=set(s.road))
    t.protect |= {(17, 6), (4, 5), (15, 5), (4, 6)}
    for model, x, z in (("c_tree_willow", 7, 15), ("c_tree_willow", 15, 20), ("c_tree_broad", 4, 19), ("c_tree_young", 16, 19), ("c_tree_tall", 18, 14),
                        ("c_tree_dead", 3, 16)):
        t.stand(model, x, z)
    for (x, z), lv in sorted(s.h.items()):          # pines in clumps on the high rims, flowers and grass along them and on the floor
        if not t.free((x, z)):
            continue
        r = M.hsh(name, "green", x, z) % 100
        if lv >= 11 and r < 20:
            t.tryput("pine", x, z)
        elif r < 30 and (lv >= 11 or z >= 14):
            t.tryput("wildflowers" if r % 2 else "flowers", x, z)
    scatter_cover(s)
    s.arena_c = (20, 4)
    m.finish((20, 4), arena_r=3, planting=False)


# --- Cliff terraces: "The Great Quarry" (quarry_2), the Open Quarry's variation. The whole room is one pit, worked on every side. In its
# middle the pinnacle the cutters left stands to the rim's height, a treadwheel crane on its top swinging blocks out of the depths, a rope
# bridge from the north rim to it. Each side is worked differently: the north is a sheer face with scaffolds and an adit; the west is cut
# in narrow stepped benches with the haul road spiralling down them; the east is a collapsed scree with a block chute; the south is the
# quarry gate, a deep cut where the road leaves at the floor. A rail runs along the north bench; a sump floods the deepest corner, a pump
# wheel turning in it. On the rim the workings: a lime kiln and a smithy in the north-east, tents down the east, the masons' lodge in the
# south-west, a hoist on the north rim. Built of blocks. ----------------------------------------------------------------------------------

def build_great_quarry(name="quarry_2"):
    from blocks import Blocks
    m = Map(name, 23, "cliff_terraces", "miniboss", "The Great Quarry", "dusk")
    s = m.s
    s.d = 21
    s.exits = {"N1": M.side_cells(s, "N", 2), "S1": M.side_cells(s, "S", 12)}
    s.entries = {k: M.entry_cells(v, k[0]) for k, v in s.exits.items()}
    s.reserved = {c for k in s.exits for c in s.exits[k] + s.entries[k]}
    W, D = 23, 21
    RIM, BENCH, FLOOR, PIN = 20, 6, 2, 19
    h, skin = {}, {}

    def noise(x, z, salt):
        return M.hsh(name, salt, x, z) % 3 - 1

    for x in range(W):
        for z in range(D):
            h[(x, z)], skin[(x, z)] = RIM, Blocks.GRASS
    for x in range(W):                                  # the south: low spoil heaps, grassed over, so the pit opens toward the road
        for z in (19, 20):
            h[(x, z)] = 8 + (M.hsh(name, "spoil", x, z) % 2)
        if x >= 16:
            for z in (17, 18):
                h[(x, z)] = 12 + (M.hsh(name, "spoil", x, z) % 2)
    for x in range(5, 21):                              # the north bench under the face
        for z in range(3, 7):
            h[(x, z)], skin[(x, z)] = BENCH, Blocks.STONE
    for x in range(7, 16):                              # the pit floor
        for z in range(7, 19):
            h[(x, z)], skin[(x, z)] = FLOOR, Blocks.DRY
    for x in range(9, 12):                              # the pinnacle
        for z in range(6, 9):
            h[(x, z)], skin[(x, z)] = PIN, Blocks.STONE
    road = {}
    for z in range(2, 19):                              # the haul road: down the west side a level a tile, then east along the south
        lv = max(4, 19 - (z - 2))
        for x in (3, 4):
            road[(x, z)] = lv
    for x, lv in ((5, 3), (6, 3)):
        for z in (17, 18):
            road[(x, z)] = lv
    for c, lv in road.items():
        h[c], skin[c] = lv, Blocks.ROAD
    for z in range(7, 17):                              # the west benches: narrow steps between the road and the floor, blocks half cut
        rl = road[(3, z)]
        h[(5, z)], skin[(5, z)] = max(3, rl - 3 + (1 if (z % 2) else 0)), Blocks.STONE
        h[(6, z)], skin[(6, z)] = max(3, rl - 7 + (1 if (z % 2 == 0) else 0)), Blocks.STONE
    for z in range(7, 17):                              # the east scree, collapsed from the rim to the floor
        for x, base in ((16, 5), (17, 8), (18, 11), (19, 14), (20, 17)):
            h[(x, z)], skin[(x, z)] = base + noise(x, z, "scree"), Blocks.DRY
    for c, lv in (((15, 9), 3), ((15, 8), 4), ((15, 7), 5)):   # the stair from the floor to the north bench
        h[c], skin[c] = lv, Blocks.STONE
    for x in range(11, 14):                             # the quarry gate: a deep cut through the south rim
        for z in range(19, D):
            h[(x, z)], skin[(x, z)] = FLOOR, Blocks.DRY
    sump = [(x, z) for x in range(12, 15) for z in range(14, 17)]
    for c in sump:
        h[c], skin[c] = 1, Blocks.STONE
    for (x, z), lv in list(h.items()):                  # the rim's edges show their rock
        if lv == RIM and any(h.get((x + dx, z + dz), RIM) < RIM - 2 for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1))):
            skin[(x, z)] = Blocks.STONE
    b = Blocks()
    for (x, z), top in h.items():
        for layer in range(top + 1):
            b.put(x, layer, z, Blocks.STONE)
        b.put(x, top, z, skin[(x, z)])
    for x in (16, 17, 18):                              # the adit into the north face at the upper gallery
        for z in (1, 2):
            for layer in (17, 18, 19):
                b.cut(x, layer, z)
    # walked floors of hidden cubes: the rope bridge, the two scaffold galleries
    bridge = [(10, z) for z in (3, 4, 5)]
    g1 = [(x, z) for x in range(14, 20) for z in (3, 4)]
    g2 = [(x, 3) for x in range(15, 20)]
    floors = {}
    for cells, lv in ((bridge, PIN), (g1, 11), (g2, 16)):
        for x, z in cells:
            b.put(x, lv, z, Blocks.WOOD)
            floors[(x, z)] = floors.get((x, z), 0) + 1
            s.bare.add((x + 1000 * floors[(x, z)], z))
    s.use_blocks(b)
    s.h = b.ground()
    for c in s.h:
        k = skin.get(c)
        if k == Blocks.GRASS:
            s.surfaces[c] = "grass"
        elif k == Blocks.DRY:
            s.surfaces[c] = "dry"
    s.road |= set(road) | {(x, z) for x in range(7, 14) for z in (17, 18)} | {(x, z) for x in range(11, 14) for z in range(19, D)}
    keep = set(s.road) | {(15, 9), (15, 8), (15, 7), (14, 5), (3, 1), (2, 1), (10, 2), (10, 6)}
    t = Tools(m, name, None, protect=keep)

    def at(model, x, z, level, yaw=0):                  # zero is the walking surface of `level`
        ground = s.h.get((x, z), 0)
        stem = "map_%s_at%d_%d" % (model, level, ground)
        M.write_prop(os.path.join(S.PROPS, stem + ".tscn"), "res://scripts/explore/synty_prop.gd", stem.title().replace("_", ""),
                     [("kind", S.DECOR), ("footprint", M.vec_array([(0, 0)])),
                      ("pieces", json.dumps([["res://art/kit/props/map/%s.gltf" % model, {}, "", 0.0, (level - ground) * M.STEP / M.KIT_SCALE, 0.0, 0]])),
                      ("piece_scale", repr(M.KIT_SCALE))])
        s.props.append(("res://scenes/explore/props/%s.tscn" % stem, (x, z), yaw, "%s%d" % (stem.title().replace("_", ""), len(s.props))))

    def lifted(model, x, z, shift):                     # a kit structure made for a lower rim, raised by `shift` levels
        ground = s.h.get((x, z), 0)
        stem = "map_%s_up%d_%d" % (model, shift, ground)
        y = (-(ground - M.BASE) + shift) * M.STEP / M.KIT_SCALE
        M.write_prop(os.path.join(S.PROPS, stem + ".tscn"), "res://scripts/explore/synty_prop.gd", stem.title().replace("_", ""),
                     [("kind", S.DECOR), ("footprint", M.vec_array([(0, 0)])),
                      ("pieces", json.dumps([["res://art/kit/props/map/%s.gltf" % model, {}, "", 0.0, y, 0.0, 0]])),
                      ("piece_scale", repr(M.KIT_SCALE))])
        s.props.append(("res://scenes/explore/props/%s.tscn" % stem, (x, z), 0, "%s%d" % (stem.title().replace("_", ""), len(s.props))))

    def ground(model, cells, anchor, yaw=0):            # a structure standing on its ground (zero = the ground), its cells blocked
        solid(s, cells)
        write_structure_prop(model, 1)
        s.props.append(("res://scenes/explore/props/map_%s_1.tscn" % model, anchor, yaw, "%s%d" % (model.title().replace("_", ""), len(s.props))))

    # the pinnacle's crane and the rope bridge to it
    solid(s, [(9, 7), (10, 7), (11, 7)])
    t.hang("c_gq_crane", 10, 7)
    for x, z in bridge:
        at("c_rope_z", x, z, PIN)
    # the north face: scaffold galleries, their ladders, the adit, the rail and carts along the bench, the hoist and winch on the rim
    for x, z in g1:
        at("c_sc_gal%s_5" % ("" if z == 4 and x % 2 == 0 else "x"), x, z, 11)
    for x, z in g2:
        at("c_sc_galx_10", x, z, 16)
    s.ladders += [((14, 5), (1014, 4)), ((1016, 4), (2016, 3)), ((2018, 3), (18, 2))]
    t.hang("c_lad_6_11", 14, 5)
    t.hang("c_lad_11_16", 16, 4)
    t.hang("c_lad_16_20", 18, 3)
    s.taken.add((14, 5))
    at("c_fq_adit", 17, 3, 16)
    for x in range(5, 21):
        at("c_gq_cart" if x in (8, 17) else "c_gq_rail", x, 5, BENCH)
    solid(s, [(6, 1)])
    t.hang("c_sc_hoist", 6, 1)
    t.stand("c_fq_winch", 8, 1)
    # the east scree's block chute, the sump's pump wheel, the quarry gate
    for x in range(16, 21):
        at("c_gq_chute", x, 11, h[(x, 11)])
    solid(s, sump)
    for c in sump:
        t.hang("c_pc_water1", *c)
    t.hang("c_gq_pump", 14, 15)
    at("c_gq_gate", 12, 19, FLOOR)
    # the workings on the rim: the lime kiln and the smithy in the north-east, tents down the east, the masons' lodge in the south-west
    ground("c_gq_kiln", [(19, 0), (20, 0), (19, 1), (20, 1)], (19, 0))
    ground("c_gq_smithy", [(21, 1), (22, 1)], (21, 1))
    for x, z in ((21, 5), (22, 8), (21, 12), (22, 15)):
        t.stand("c_gq_tent", x, z)
    lodge = [(x, z) for x in (0, 1, 2) for z in (15, 16, 17)]
    solid(s, lodge)
    lifted("c_q_lodge", 1, 16, RIM - 8)
    # the leavings of the work on every bench and the floor
    for x, z in ((7, 3), (12, 4), (19, 6), (8, 10), (13, 9), (7, 15), (10, 13), (14, 11), (6, 9), (5, 14), (17, 14), (16, 8),
                 (1, 3), (12, 1), (21, 17), (15, 19), (8, 19), (20, 3)):
        t.stand("c_q_blocks", x, z, (x + z) % 4)
    for model, x, z in (("c_cart", 9, 16), ("c_wreck", 15, 12), ("c_woodstack", 7, 9), ("c_ladder_lean", 18, 6), ("c_woodstack", 2, 12),
                        ("c_fence", 1, 9), ("c_cart", 16, 1), ("c_woodstack", 0, 19), ("c_fq_shed", 4, 19)):
        t.stand(model, x, z)
    # the green: pines and flowers on the rim, reeds by the sump
    for x, z in ((11, 15), (15, 15), (11, 14)):
        if t.free((x, z)):
            t.tryput("reeds_01", x, z)
    for (x, z), lv in sorted(s.h.items()):
        if not t.free((x, z)) or skin.get((x, z)) != Blocks.GRASS:
            continue
        r = M.hsh(name, "green", x, z) % 100
        if r < 26:
            t.tryput("pine", x, z)
        elif r < 48:
            t.tryput("wildflowers" if r % 2 else "flowers", x, z)
    scatter_cover(s, grass_share=0.1, stone_share=0.05)
    s.arena_c = (11, 12)
    m.finish(s.arena_c, arena_r=3, planting=False)


# --- Village basin: "The Great Windmill" (windmill_1). The scene is the mill: a stone tower mill nine tiles across fills the middle, and the
# fight is on and in it. A storm tore its south wall open above the ground floor and threw one sail down into the yard, so its floors stand
# open to the south: the ground floor (4) with the door, the stone floor (10) with the millstones, the dust floor (16) with the sack hoist,
# the cap (22) with the brake wheel, joined by stairs and a ladder inside. A stage gallery rings the tower at the stone floor's height; the
# fallen sail is a climb from the yard to it. Around: the yard and the mill road (S1), the granary on staddle stones (west), the miller's
# cottage and pond (east), wheat falling away north to N1. Built of blocks. -------------------------------------------------------------

def build_windmill(name="windmill_1"):
    from blocks import Blocks
    m = Map(name, 23, "village_basin", "miniboss", "The Great Windmill", "noon")
    s = m.s
    s.d = 21
    s.exits = {"N1": M.side_cells(s, "N", 11), "S1": M.side_cells(s, "S", 11)}
    s.entries = {k: M.entry_cells(v, k[0]) for k, v in s.exits.items()}
    s.reserved = {c for k in s.exits for c in s.exits[k] + s.entries[k]}
    W, D = 23, 21
    CX, CZ = 11, 9
    YARD, GROUND, STONE_F, DUST, CAP, TOP = 3, 4, 10, 16, 22, 24

    def octagon(r, cut):
        return {(x, z) for x in range(W) for z in range(D) if abs(x - CX) <= r and abs(z - CZ) <= r and abs(x - CX) + abs(z - CZ) <= cut}

    def edge(cells):
        return {c for c in cells if any((c[0] + dx, c[1] + dz) not in cells for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1)))}

    def near(cells, d):
        return {(x, z) for x in range(W) for z in range(D) if (x, z) not in cells
                and any((x + dx, z + dz) in cells for dx in range(-d, d + 1) for dz in range(-d, d + 1))}
    base = octagon(4, 6)                                # the tower's wide base, up to the stone floor
    ring = edge(base)
    upper = octagon(3, 5)                               # it steps in at the stage, and rises narrower to the cap
    ring2 = edge(upper)
    inner2 = upper - ring2
    plinth = near(base, 1)                              # a stone footing round its foot, a step up from the yard
    gallery = plinth                                    # the stage gallery hangs over the footing at the stone floor's height
    h, skin = {}, {}
    for x in range(W):
        for z in range(D):
            h[(x, z)], skin[(x, z)] = (YARD + 1 if z <= 2 else YARD), Blocks.GRASS
    for z in range(15, D):                              # the mill road from the south exit to the door
        for x in (10, 11, 12):
            skin[(x, z)] = Blocks.ROAD
    for c in plinth:
        h[c], skin[c] = GROUND, Blocks.STONE
    pond = [(x, z) for x in (18, 19, 20) for z in (16, 17, 18)]
    for c in pond:
        h[c] = 1
    stair1 = {(9, 11): 5, (9, 10): 6, (9, 9): 7, (9, 8): 8, (9, 7): 9}      # ground floor to stone floor
    stair2 = {(13, 11): 11, (13, 10): 12, (13, 9): 13, (13, 8): 14, (13, 7): 15}   # stone floor to dust floor
    ramp = {(8, 15): 9, (8, 16): 8, (8, 17): 7, (8, 18): 6, (8, 19): 5, (8, 20): 4}   # the fallen sail's climb to the gallery
    for c, lv in ramp.items():
        h[c], skin[c] = lv, Blocks.GRASS
    b = Blocks()
    for (x, z), top in h.items():
        if (x, z) in base:
            continue
        for layer in range(top + 1):
            b.put(x, layer, z, Blocks.STONE)
        b.put(x, top, z, skin[(x, z)])
    for x, z in ring:                                   # the base's wall, to the stage: its top is the stage's ledge
        for layer in range(STONE_F + 1):
            b.put(x, layer, z, Blocks.STONE)
    for x, z in base - ring:                            # inside: the ground floor, the stone floor over all of it
        for layer in range(GROUND + 1):
            b.put(x, layer, z, Blocks.STONE)
        if (x, z) not in stair1:
            b.put(x, STONE_F, z, Blocks.DRY if (x, z) in stair2 else Blocks.WOOD)   # plank floors (TerrainTiles.PLANK_ITEM)
    for x, z in ring2:                                  # the upper wall, from the stone floor to the top
        for layer in range(STONE_F, TOP + 1):
            b.put(x, layer, z, Blocks.STONE)
    for x, z in inner2:                                 # the dust floor and the cap's floor
        if (x, z) not in stair2:
            b.put(x, DUST, z, Blocks.WOOD)
        b.put(x, CAP, z, Blocks.WOOD)
    for (x, z), lv in stair1.items():
        for layer in range(GROUND + 1, lv + 1):
            b.put(x, layer, z, Blocks.STONE)
    for (x, z), lv in stair2.items():
        for layer in range(STONE_F, lv + 1):
            b.put(x, layer, z, Blocks.DRY)
    # openings: the door, the doors from the stage into the stone floor, the windows, the storm's breach in the upper south wall
    for layer in range(GROUND + 1, GROUND + 4):
        b.cut(CX, layer, CZ + 4)
    for c in ((14, 11), (11, 6), (8, 7)):
        for layer in range(STONE_F + 1, STONE_F + 4):
            b.cut(c[0], layer, c[1])
    for c in ((8, 9), (14, 9), (11, 6), (9, 6), (13, 6)):
        for layer in range(DUST + 1, DUST + 3):
            b.cut(c[0], layer, c[1])
    for x, z in ring2:
        if z - CZ >= 2:
            for layer in range(STONE_F + 1, TOP + 1):    # clean at the floor: the pieces draw the broken sill
                b.cut(x, layer, z)
    for x, z in gallery:                                # the gallery: a plank floor over the footing
        b.put(x, STONE_F, z, Blocks.WOOD)
    s.floor_levels = [GROUND, STONE_F, DUST, CAP]     # the tavern's way: each floor's pieces named c_up<N>_*, hidden above the leader's floor
    s.floor_area = set(base)                          # only while the leader is inside the tower
    for x, z in base | gallery:                         # the floors over the ground floor are drawn by those pieces: their blocks are bare
        for f, _top in enumerate(b.tops(x, z)):
            if f >= 1:
                s.bare.add((x + 1000 * f, z))
    s.use_blocks(b)
    s.h = b.ground()
    for c in s.h:
        if skin.get(c) == Blocks.GRASS and c not in base:
            s.surfaces[c] = "grass"
    s.road |= {(x, z) for x in (10, 11, 12) for z in range(15, D)}
    keep = set(s.road) | set(ramp) | set(stair1) | set(stair2) | {(CX, CZ + 4), (CX, CZ + 5), (11, 8), (11, 7), (7, 20)}
    t = Tools(m, name, None, protect=keep)

    def at(model, x, z, level, yaw=0):                  # zero is the walking surface of `level`
        ground = s.h.get((x, z), 0)
        stem = "map_%s_at%d_%d" % (model, level, ground)
        M.write_prop(os.path.join(S.PROPS, stem + ".tscn"), "res://scripts/explore/synty_prop.gd", stem.title().replace("_", ""),
                     [("kind", S.DECOR), ("footprint", M.vec_array([(0, 0)])),
                      ("pieces", json.dumps([["res://art/kit/props/map/%s.gltf" % model, {}, "", 0.0, (level - ground) * M.STEP / M.KIT_SCALE, 0.0, 0]])),
                      ("piece_scale", repr(M.KIT_SCALE))])
        s.props.append(("res://scenes/explore/props/%s.tscn" % stem, (x, z), yaw, "%s%d" % (stem.title().replace("_", ""), len(s.props))))

    def lifted(model, x, z, shift):
        ground = s.h.get((x, z), 0)
        stem = "map_%s_up%d_%d" % (model, shift, ground)
        y = (-(ground - M.BASE) + shift) * M.STEP / M.KIT_SCALE
        M.write_prop(os.path.join(S.PROPS, stem + ".tscn"), "res://scripts/explore/synty_prop.gd", stem.title().replace("_", ""),
                     [("kind", S.DECOR), ("footprint", M.vec_array([(0, 0)])),
                      ("pieces", json.dumps([["res://art/kit/props/map/%s.gltf" % model, {}, "", 0.0, y, 0.0, 0]])),
                      ("piece_scale", repr(M.KIT_SCALE))])
        s.props.append(("res://scenes/explore/props/%s.tscn" % stem, (x, z), 0, "%s%d" % (stem.title().replace("_", ""), len(s.props))))

    # the mill's works
    # the mill by floor: what stands on the ground floor always shows, each floor above shows only when the leader is on it or higher
    for model in ("c_wm_masonry0", "c_wm_walls1", "c_wm_walls2", "c_wm_walls3", "c_wm_masonry1", "c_wm_masonry2", "c_wm_masonry3",
                  "c_wm_gallery",                                    # the walls and the outside gallery always stand
                  "c_up1_wm_floor", "c_up1_wm_stones", "c_up2_wm_floor", "c_up3_wm_floor", "c_up3_wm_cap"):
        t.hang(model, CX, CZ)
    at("c_up2_wm_hoist", 11, 7, DUST)
    s.ladders.append(((2011, 8), (3011, 7)))
    t.hang("c_up2_lad_16_22", 11, 8)
    t.hang("c_wm_fallen", 8, 17)
    # the granary on staddle stones, the miller's cottage by its pond
    granary = [(x, z) for x in (1, 2, 3) for z in (8, 9, 10)]
    solid(s, granary)
    write_structure_prop("c_wm_granary", 1)
    s.props.append(("res://scenes/explore/props/map_c_wm_granary_1.tscn", (2, 9), 0, "WmGranary%d" % len(s.props)))
    cottage = [(x, z) for x in (18, 19, 20) for z in (11, 12, 13)]
    solid(s, cottage)
    lifted("c_q_lodge", 19, 12, YARD - 8)
    solid(s, pond)
    for c in pond:
        t.hang("c_pc_water1", *c)
    # the yard before the door: sacks, a cart, hay, the well
    for fam, x, z in (("sack_stack", 13, 15), ("hay_bale", 14, 17), ("barrel_stack", 9, 16), ("sack_stack", 13, 17)):
        if t.free((x, z)):
            t.tryput(fam, x, z)
    for model, x, z in (("c_cart", 14, 19), ("c_well", 6, 17)):
        t.stand(model, x, z)
    # the war (owner 2027-01-01): the fighting that broke the mill left stakes across the road, fresh graves by the well, a tent for
    # those who fled, arms and a banner in the yard, and ash where the thatch and the sail burned below the breach
    for model, x, z in (("c_cw_chevfrise", 9, 20), ("c_cw_chevfrise", 13, 20), ("c_grave", 5, 15), ("c_grave", 6, 14), ("c_grave", 5, 13),
                        ("c_gq_tent", 16, 14), ("c_gq_tent", 16, 18), ("c_hk_banner", 9, 14), ("c_hk_banner", 13, 14), ("c_wheel_broken", 15, 16)):
        if t.free((x, z)):
            t.stand(model, x, z)
    for x in range(7, 16):
        for z in range(13, 17):
            if t.free((x, z)) and (x, z) not in s.road and M.hsh(name, "ash", x, z) % 3:
                at("c_bh_ash_" + "abcd"[M.hsh(name, "ak", x, z) % 4], x, z, s.h[(x, z)], M.hsh(name, "ay", x, z) % 4)
    # the fields all round: strips of wheat with grass tracks between them, fences along the tracks, trees in the hedgerow corners
    yard = {(x, z) for x in range(5, 18) for z in range(13, D)}
    for (x, z), lv in sorted(s.h.items()):
        if not t.free((x, z)) or (x, z) in base or (x, z) in gallery or (x, z) in yard or skin.get((x, z)) != Blocks.GRASS:
            continue
        if z % 4 == 3:
            if M.hsh(name, "fence", x, z) % 3 == 0:
                t.stand("c_fence", x, z)
            continue
        if M.hsh(name, "wheat", x, z) % 100 < 88:
            t.tryput("crop_field", x, z)
    for model, x, z in (("c_tree_dead", 0, 20), ("c_tree_young", 22, 0), ("c_tree_broad", 22, 20), ("c_tree_dead", 0, 0),
                        ("c_tree_willow", 21, 15), ("c_tree_dead", 4, 20)):
        t.stand(model, x, z)
    for (x, z), lv in sorted(s.h.items()):
        if t.free((x, z)) and (x, z) in yard and skin.get((x, z)) == Blocks.GRASS and M.hsh(name, "flowers", x, z) % 100 < 30:
            t.tryput("wildflowers" if (x + z) % 2 else "flowers", x, z)
    scatter_cover(s, grass_share=0.12, stone_share=0.03)
    s.arena_c = (11, 16)
    m.finish(s.arena_c, arena_r=3, planting=False)


# --- Ruined hill: "Behind the Falls" (cave_waterfall), the Pilgrim's Climb's variation: the cave behind its waterfall. The whole south side is the
# great fall seen from behind, a curtain of streams pouring into a pool, a boardwalk running along behind it. Inside, a tall rock cave: a raised
# shelf in the middle where the hermits kept their shrine, ledges worn into the west wall with a ladder to a high one, a stair cut up the east
# wall to another, a stream from a small fall through a crack in the roof crossing the floor under a rope bridge, and a deeper grotto in the
# north, roofed and hung with stalactites, its tunnel the pilgrims' way out. Crystals and glowing moss light it. Built of blocks. -------------

def build_falls_cave(name="cave_waterfall"):
    """Behind the Falls, remade to the caves' pattern (owner, 2026-12-02: carved sides, a tall ceiling, patched stone, no grass; and the fall
    itself big): the whole south of the cave is one great curtain of water pouring from a rock lip into the pool at the open front, a boardwalk
    behind it; two small falls drop from cracks in the east wall into a basin whose stream crosses the floor under a rope bridge. A raised
    shelf with the hermits' shrine in the middle, ledges up the west wall with a ladder to a high one, a grotto in the north and the pilgrims'
    way out; stone spires stand about the floor."""
    from blocks import Blocks
    import mountain_scenes as MS
    m = Map(name, 23, "ruined_hill", "miniboss", "Behind the Falls", "dusk")
    s = m.s
    s.setting = "indoor_mountain"                       # inside the mountain: reached only through a mouth
    s.d = 21
    s.exits = {"N1": M.side_cells(s, "N", 11), "S1": M.side_cells(s, "S", 2)}
    s.entries = {k: M.entry_cells(v, k[0]) for k, v in s.exits.items()}
    s.reserved = {c for k in s.exits for c in s.exits[k] + s.entries[k]}
    W, D = 23, 21
    ROCK, FLOOR, GROTTO, SHELF, HIGH, BASIN, LIP = 22, 4, 6, 7, 12, 3, 13
    hs = lambda salt, x, z: M.hsh(name, salt, x, z)
    h, skin = {}, {}

    def area(lv, kind, x0, z0, x1, z1):
        for x in range(x0, x1 + 1):
            for z in range(z0, z1 + 1):
                h[(x, z)], skin[(x, z)] = lv, kind

    area(ROCK, Blocks.STONE, 0, 0, W - 1, D - 1)        # the rock the cave is hollowed from
    area(FLOOR, Blocks.STONE, 2, 5, 20, 15)              # the cave floor
    area(GROTTO, Blocks.STONE, 7, 1, 15, 4)              # the grotto, a step up at the back
    area(5, Blocks.STONE, 10, 5, 12, 5)
    area(GROTTO, Blocks.STONE, 10, 0, 12, 0)             # the tunnel out
    for x, lv in ((2, 8), (3, 6), (4, 5)):               # ledges worn into the west wall
        area(lv, Blocks.STONE, x, 7, x, 14)
    area(HIGH, Blocks.STONE, 2, 3, 4, 5)                 # the west high ledge, a ladder up to it
    area(FLOOR, Blocks.STONE, 2, 5, 4, 6)
    area(SHELF, Blocks.STONE, 9, 8, 13, 11)              # the shrine's shelf, steps down to the floor in front
    area(6, Blocks.STONE, 10, 12, 12, 12)
    area(5, Blocks.STONE, 10, 13, 12, 13)
    area(FLOOR, Blocks.DRY, 1, 15, 3, 20)                # the way in, along the west
    for sx, sz, top in ((6, 8, 15), (15, 13, 13), (7, 13, 10)):   # spires: broken stone columns from the floor, ragged at the top
        for x in (sx, sx + 1):
            for z in (sz, sz + 1):
                h[(x, z)], skin[(x, z)] = top - hs("spire", x, z) % 3, Blocks.STONE
    pool = [(x, z) for x in range(4, 22) for z in range(16, D)]
    for c in pool:
        h[c], skin[c] = 1, Blocks.STONE
    basin = [(x, z) for x in (17, 18) for z in range(7, 13)]          # where the small falls land, under the east wall
    stream = [(17, 13), (17, 14), (17, 15)]                           # out of the basin's south end to the pool
    bridge = (17, 14)
    for c in basin + stream:
        h[c], skin[c] = BASIN, Blocks.STONE
    tunnels = {(x, 0): GROTTO for x in (10, 11, 12)}
    for (x, z), kind in list(skin.items()):              # no grass in a cave: every plain stone top is a patch of cave stone
        if kind == Blocks.STONE:
            skin[(x, z)] = MS._rock(name, x, h[(x, z)], z)
    holes, hanging, foot = MS._open_walls(h, skin, tunnels, (W, D), FLOOR, ROCK, name)
    holes = [c for c in holes if not (c[0] >= 19 and 4 <= c[2] <= 14) and (c[0], c[2]) not in tunnels]   # the east wall stays whole behind the small falls; the grotto's tunnel is _lay's
    cut = set(holes)
    hanging = [(x, z, top) for x, z, top in hanging if (x, top, z) in cut]   # a stalactite only where the lintel is still there to hang it from
    carved = {(x, z) for x, _, z in holes}
    b = MS._lay(s, h, skin, tunnels, ROCK, holes, name)
    for x in range(7, 16):                               # the grotto is roofed, ragged, so its stalactites hang from something
        for z in range(1, 4):
            for layer in range(14, 17 + hs("roof top", x, z) % 3):
                b.put(x, layer, z, MS._rock(name, x, layer, z))
    PIERS = ((4, 4), (8, 8), (14, 15), (19, 21))         # the great fall is three streams between piers of rock, from the pool to the roof
    FALLS = (("c_wf_fall_3a", 6, 1.8, 9.5), ("c_wf_fall_5", 11, 2.8, 9.5), ("c_wf_fall_3b", 17, 1.8, 9.0))   # model, middle tile, half width, height (tiles)
    arch = {}                                            # each opening's roof an arch: highest over the stream's middle, coming down to the piers
    for _, cx, hw, _ in FALLS:
        for x in range(cx - int(hw), cx + int(hw) + 1):
            arch[x] = 3 * ((x - cx) / (hw + 0.5)) ** 2
    for x in range(4, 22):                               # the roof over the openings, its underside ragged, where the streams pour from
        for z in (16, 17):
            for layer in range(19 - round(arch.get(x, 3)) + hs("lip", x, z) % 2, ROCK + 1):
                b.put(x, layer, z, MS._rock(name, x, layer, z))
        for layer in range(20 + hs("brow", x, 18) % 2, ROCK + 1):   # a brow of rock thrown out over the water, broken
            if hs("brow", x, 18) % 3:
                b.put(x, layer, 18, MS._rock(name, x, layer, 18))
    for x0, x1 in PIERS:                                 # the piers: slopes of fallen rock spreading out into the pool, ragged, not slabs
        for x in range(x0, x1 + 1):
            wide = x0 == 4 or x1 == 21                   # the outer ones are bigger
            for z, top in ((17, ROCK), (18, ROCK - 4 - hs("pier a", x, z) % 3 - (0 if wide else 2)), (19, ROCK - 10 - hs("pier b", x, z) % 4 - (0 if wide else 3)),
                           (20, ROCK - 16 - hs("pier c", x, z) % 3)):
                if z >= 19 and hs("pier foot", x, z) % 3 == 0:
                    continue
                for layer in range(2, top + 1):
                    b.put(x, layer, z, MS._rock(name, x, layer, z))
    for x in range(4, 22):                               # a ragged crest, a notch over the middle stream: not one slab across the front
        for z in (16, 17):
            for layer in range(ROCK - hs("crest", x, z) % 3 + 1 - (2 if 9 <= x <= 13 else 0), ROCK + 1):
                b.cut(x, layer, z)
        if 5 <= x <= 20 and hs("fringe", x, 18) % 4 == 0:          # teeth of rock hanging from the brow
            for layer in range(17 + hs("fringe h", x, 18) % 2, 20):
                b.put(x, layer, 18, MS._rock(name, x, layer, 18))
        if hs("brow2", x, 19) % 3 == 0:                  # the brow thrown out a second row
            for layer in range(21, ROCK + 1):
                b.put(x, layer, 19, MS._rock(name, x, layer, 19))
    boardwalk = [(x, 16) for x in range(4, 20)]
    for x, z in boardwalk + [bridge]:                    # plank floors: the boardwalk along the pool, the bridge over the stream
        b.put(x, FLOOR, z, Blocks.WOOD)
    s.use_blocks(b)
    s.h = b.ground()
    s.road |= {(x, z) for x in (1, 2, 3) for z in range(15, D)}
    t = Tools(m, name, None, protect=set(s.road) | set(boardwalk) | {bridge, (3, 6), (11, 5), (10, 5), (12, 5)})

    def at(model, x, z, level, yaw=0):
        ground = s.h.get((x, z), 0)
        stem = "map_%s_at%d_%d" % (model, level, ground)
        M.write_prop(os.path.join(S.PROPS, stem + ".tscn"), "res://scripts/explore/synty_prop.gd", stem.title().replace("_", ""),
                     [("kind", S.DECOR), ("footprint", M.vec_array([(0, 0)])),
                      ("pieces", json.dumps([["res://art/kit/props/map/%s.gltf" % model, {}, "", 0.0, (level - ground) * M.STEP / M.KIT_SCALE, 0.0, 0]])),
                      ("piece_scale", repr(M.KIT_SCALE))])
        s.props.append(("res://scenes/explore/props/%s.tscn" % stem, (x, z), yaw, "%s%d" % (stem.title().replace("_", ""), len(s.props))))

    # the waters: the pool at the open front, the basin and stream, the great curtain, the two small falls
    still = [c for c in pool if c not in boardwalk]
    solid(s, still)
    for c in pool:
        t.hang("c_pc_water1", *c)
    solid(s, basin + [c for c in stream if c != bridge])
    for c in basin + stream:
        t.hang("c_fq_water", *c)
    for _, cx, hw, _ in FALLS:                           # each stream a row of one-tile slices; only the ones that hide someone turn see-through (foreground_fade.gd)
        for x in range(cx - int(hw), cx + int(hw) + 1):
            top = 150 - 24 * ((x - cx) / (hw + 0.5)) ** 2    # the lip is an arch, as the roof over it is
            model = "c_wf_slice_" + "abcd"[min(3, max(0, round((150 - top) / 8)))]
            stem = "map_%s_fade" % model
            M.write_prop(os.path.join(S.PROPS, stem + ".tscn"), "res://scripts/explore/synty_prop.gd", stem.title().replace("_", ""),
                         [("kind", S.DECOR), ("footprint", M.vec_array([(0, 0)])),
                          ("pieces", json.dumps([["res://art/kit/props/map/%s.gltf" % model, {}, "", 0.0, 0.0, 0.0, 0]])),
                          ("piece_scale", repr(M.KIT_SCALE)), ("fade_extent", "Vector2(1.2, %.1f)" % (top / 16.0))])
            s.props.append(("res://scenes/explore/props/%s.tscn" % stem, (x, 17), 0, "%s%d" % (stem.title().replace("_", ""), len(s.props))))
    for z in (8, 11):
        t.hang("c_wf_fall_small", 18, z, 3)
    for x, z in boardwalk:
        at("c_wf_rope_rail", x, z, FLOOR)
    at("c_wf_bridge", bridge[0], bridge[1], FLOOR)
    # the shrine, the ladder, the cave's dressing
    solid(s, [(x, z) for x in (10, 11, 12) for z in (8, 9)])
    write_structure_prop("c_wf_shrine", 1)
    s.props.append(("res://scenes/explore/props/map_c_wf_shrine_1.tscn", (11, 9), 0, "WfShrine%d" % len(s.props)))
    s.ladders.append(((3, 6), (3, 5)))
    s.taken.add((3, 6))
    t.hang("c_lad_4_12", 3, 6)
    for x in range(7, 16, 2):
        for z in (1, 3):
            at("c_wf_stalactites", x, z, 13)
    for x, z, level in hanging:                          # rock hangs from the lintels of the carved walls
        at("c_wf_stalactites", x, z, level, hs("stal yaw", x, z) % 4)
    for x, z in ((6, 11), (14, 6), (4, 13), (13, 14), (15, 10)):
        t.stand("c_wf_stalagmite", x, z, (x + z) % 4)
    for x, z in ((2, 4), (8, 2), (14, 2), (2, 12), (9, 11), (13, 8), (16, 14)):   # braziers, not crystals (banned in run scenes)
        if t.free((x, z)):
            t.tryput("brazier", x, z)
    for x, z in ((5, 6), (16, 7), (6, 13), (12, 3), (9, 2), (19, 15), (14, 12), (8, 7)):
        if t.free((x, z)):                               # moss lies flat: walked over, not a blocker
            write_structure_prop("c_wf_glowmoss", 1)
            s.props.append(("res://scenes/explore/props/map_c_wf_glowmoss_1.tscn", (x, z), (x + z) % 4, "WfMoss%d" % len(s.props)))
            s.taken.add((x, z))
    for (x, z), lv in sorted(s.h.items()):              # moss and roots hanging down the rock walls
        if lv >= ROCK or (x, z) in s.taken or hs("wallmoss", x, z) % 3:
            continue
        for (dx, dz), yaw in (((0, -1), 0), ((-1, 0), 1), ((0, 1), 2), ((1, 0), 3)):
            if h.get((x + dx, z + dz)) == ROCK and (x + dx, z + dz) not in carved:   # only on a wall that is still whole to its top
                at("c_wf_wallmoss", x, z, ROCK, yaw)
                break
    wet = set(stream) | set(basin)                       # ferns at the water's edges, rock at the walls' feet
    for (x, z), lv in sorted(s.h.items()):
        near_water = any((x + dx, z + dz) in wet for dx in (-1, 0, 1) for dz in (-1, 0, 1))
        if near_water and t.free((x, z)) and hs("fern", x, z) % 2 == 0:
            write_structure_prop("c_wf_ferns", 1)
            s.props.append(("res://scenes/explore/props/map_c_wf_ferns_1.tscn", (x, z), (x + z) % 4, "WfFerns%d" % len(s.props)))
            s.taken.add((x, z))
    rocks = ["c_crag_a", "c_crag_b", "c_boulder_a", "c_boulder_b", "c_scree_a", "c_scree_b"]
    for x, z in foot:
        t.stand(rocks[hs("rock", x, z) % len(rocks)], x, z, hs("rock yaw", x, z) % 4)
    for x, z in ((5, 19), (7, 20), (13, 20), (17, 19), (20, 20), (9, 19)):   # boulders in the pool, where the water lands
        t.stand("c_boulder_" + "ab"[(x + z) % 2], x, z, (x * z) % 4)
    for x, z in ((5, 5), (16, 5), (2, 15), (14, 4), (19, 15)):
        if t.free((x, z)):
            t.stand("c_crag_" + "ab"[(x + z) % 2], x, z)
    for x, z in ((5, 15), (18, 15), (3, 16), (14, 15)):
        if t.free((x, z)):
            t.tryput("reeds_01", x, z)
    scatter_cover(s, grass_share=0.0, stone_share=0.06)
    s.arena_c = (11, 13)
    m.finish(s.arena_c, arena_r=3, planting=False)


# --- Ruined hill miniboss: "The Spire Falls" (waterfall_2), the Pilgrim's Climb's variation (owner's reference: rock spires, falls
# between). A lake with five spires of very different heights. The two giants stand in the water in the middle: the west one (30) throws
# an arm out east, its spring falling the whole height into the lake; the east one (26) pours a second fall from a cave mouth half way up;
# a natural arch joins their ledges at 22. A low spire in the south-west (12), an island in the north-east. The climb: a ledge winds up the
# south-east spire (18) from its island, a rope bridge crosses from its top to a ledge on the east giant, which climbs to its top and over
# the arch onto the west giant's ledge and summit. Islands and stepping stones at the feet hold the fight; the exits land on the shores.
# Stage 2 blockout: rock, water and routes only.

def build_spire_falls(name="waterfall_2"):
    from blocks import Blocks
    m = Map(name, 23, "ruined_hill", "miniboss", "The Spire Falls", "noon")
    s = m.s
    exits(s, 11, 11)
    W, D = 23, 21
    SHORE, ISLE, BED = 3, 2, 1
    b = Blocks()

    def column(x, z, top, skin=Blocks.GRASS, kind=Blocks.STONE, bottom=0):
        for layer in range(bottom, top + 1):
            b.put(x, layer, z, kind)
        b.put(x, top, z, skin)

    rock = {}                                           # (x, z) -> (bottom, top): one run of rock a column
    ledges = set()

    # the islands and the stepping stones (level 2), the shores (3)
    isle = set()
    for (cx, cz, rr) in ((18, 15, 5.2), (20, 3, 3.6), (3, 17, 4.3)):
        isle |= {(x, z) for x in range(W) for z in range(D) if math.hypot(x - cx, z - cz) <= rr}
    stones = [(21, 7), (21, 8), (21, 9), (21, 10), (21, 11), (10, 3), (10, 4), (9, 16), (9, 17)]
    isle |= set(stones)
    isle -= {(x, z) for x in range(3) for z in list(range(13, 17)) + list(range(18, D))} | {(x, z) for x in (19, 20) for z in (7, 8)}   # the cave's fall lands in water
    shore = {(x, z) for x in range(W) for z in range(D) if (z <= 1 or z >= 19 or (8 <= x <= 14 and z in (2, 18))) and not (x <= 2 and z >= 18)}   # room to deploy at the exits

    # a spire: narrow at its foot and widening in bands of three layers to its crown, its outline bitten by an uneven edge. Its top is
    # `top` at the core; round it a ledge climbs from L0 at angle a0 (0 east, 90 north) anticlockwise through `sweep` degrees to L1; past
    # the sweep the ring is the top's own wall. A cell outside the foot starts higher up and hangs; a ledge cell is never left out.
    def spire(cx, cz, r0, r1, top, core_r, ring_r, a0, sweep, L0, L1, salt, cw=False):
        for x in range(W):
            for z in range(D):
                r = math.hypot(x - cx, z - cz)
                if r > ring_r + 0.8 or (x, z) in rock:
                    continue
                ang = (math.degrees(math.atan2(-(z - cz), x - cx)) + 360) % 360
                prog = (a0 - ang) % 360 if cw else (ang - a0) % 360
                t = top if r <= core_r or prog > sweep else L0 + min(L1 - L0, int(prog / sweep * (L1 - L0 + 1)))
                th = math.radians(ang)
                edge = 0.5 * math.sin(3 * th + salt) + 0.3 * math.sin(5 * th + 2 * salt) + 0.2 * math.sin(7 * th + 3 * salt)
                bot = None
                for y in range(0, t + 1):
                    if r <= r0 + (r1 - r0) * ((3 * (y // 3)) / top) ** 1.5 + edge:
                        bot = 0 if y < 7 else y
                        break
                if r <= ring_r and (bot is None or bot > t - 1):
                    bot = max(0, t - 4)
                    bot = 0 if bot < 7 else bot
                if bot is not None and bot <= t - 1:
                    if (x, z) in isle or (x, z) in shore:
                        bot = 0                         # rock hangs only over the lake: no third floor, no dry pocket under it
                    rock[(x, z)] = (bot, t)
                    if t < top:
                        ledges.add((x, z))

    AX, AZ, BX, BZ = 5, 10, 15, 8                       # the giants
    spire(18, 15, 2.8, 3.6, 18, 1.6, 3.9, 255, 330, 3, 17, 0.7)          # the climbing spire, its ledge from its island (south)
    spire(BX, BZ, 2.0, 3.2, 26, 2.4, 3.9, 320, 270, 18, 25, 2.2, cw=True)   # the east giant: its ledge from the bridge (south-east) round by the west
    spire(AX, AZ, 2.2, 3.4, 30, 2.2, 3.7, 56, 270, 22, 29, 1.3)          # the west giant: its ledge from the arch (north-east)
    spire(3, 17, 1.8, 2.6, 12, 1.4, 3.0, 20, 300, 3, 11, 4.4)            # the south-west spire
    arm = {(x, z) for x in (9, 10) for z in (10, 11)} - set(rock)         # off the west giant at 24, the spring running along it
    arch = [(x, 7) for x in range(8, 12)]                                 # the giants' ledges joined at 22
    bridge = [(17, 11), (17, 12), (17, 13)]                               # the climbing spire's top (18) to the east giant's ledge, over its own ledge
    cave = [(18, 7), (18, 8)]                                             # the east giant's cave mouth on its east face, at 17

    for x in range(W):
        for z in range(D):
            c = (x, z)
            if c in rock:
                bot, top = rock[c]
                column(x, z, top, Blocks.STONE if c in ledges else Blocks.GRASS, bottom=bot)
                if bot == 0:
                    continue
            if c in shore:
                column(x, z, SHORE, Blocks.ROAD if x == 11 else Blocks.GRASS, bottom=0 if c not in rock else 0)
            elif c in isle:
                column(x, z, ISLE, Blocks.GRASS if (x + z) % 5 else Blocks.STONE)
            else:
                column(x, z, BED, Blocks.STONE)
    for x, z in arm:                                    # the arm: rock hanging over the lake, its top the spring's channel
        for layer in range(21, 25):
            b.put(x, layer, z, Blocks.STONE)
    for x, z in arch:                                   # the arch: four layers thick under its walk
        if (x, z) not in rock:
            for layer in range((18 if x in (8, 11) else 20), 23):     # thick where it springs from the rock, thin at its crown
                b.put(x, layer, z, Blocks.STONE)
            b.put(x, 22, z, Blocks.GRASS)
    for x, z in bridge:                                 # the rope bridge's planks
        if rock.get((x, z), (0, 0))[1] <= 13:
            b.put(x, 18, z, Blocks.WOOD)
    for x, z in cave:                                   # the cave mouth: a notch cut into the face, its floor at 17
        for layer in range(18, 22):
            b.cut(x, layer, z)
    s.use_blocks(b)
    s.h = b.ground()
    s.road |= {(11, z) for z in (0, 1, 19, 20)}
    for (x, z), lv in s.h.items():
        if b.get((x, lv, z)) == Blocks.GRASS:
            s.surfaces[(x, z)] = "grass"
        elif b.get((x, lv, z)) == Blocks.STONE:
            s.surfaces[(x, z)] = "stone"                # bare rock paints as stone, not the region's dry ground
    t = Tools(m, name, None, protect=ledges | set(bridge) | set(arch) | set(stones))
    lake = sorted(c for c, lv in s.h.items() if lv == BED)
    solid(s, lake)
    for x, z in lake:
        t.hang("c_pc_water1", x, z)
    solid(s, sorted((x + 1000, z) for x, z in arm))     # the spring's channel and the cave's floor are water: not walked
    solid(s, sorted((x + 1000, z) if rock.get((x, z), (0, 0))[0] > 0 else (x, z) for x, z in cave))

    # stage 3: the falls, the bridge, the beacon and the camps on the tops
    t.hang("c_sf_arm_fall", 11, 10)                     # off the arm's tip, the whole height into the lake
    t.hang("c_sf_cave_fall", 19, 7)                     # out of the cave mouth

    def at(model, x, z, level, yaw=0):                  # zero is the walking surface of `level`
        ground = s.h.get((x, z), 0)
        stem = "map_%s_at%d_%d" % (model, level, ground)
        M.write_prop(os.path.join(S.PROPS, stem + ".tscn"), "res://scripts/explore/synty_prop.gd", stem.title().replace("_", ""),
                     [("kind", S.DECOR), ("footprint", M.vec_array([(0, 0)])),
                      ("pieces", json.dumps([["res://art/kit/props/map/%s.gltf" % model, {}, "", 0.0, (level - ground) * M.STEP / M.KIT_SCALE, 0.0, 0]])),
                      ("piece_scale", repr(M.KIT_SCALE))])
        s.props.append(("res://scenes/explore/props/%s.tscn" % stem, (x, z), yaw, "%s%d" % (stem.title().replace("_", ""), len(s.props))))
    for x, z in bridge:
        at("c_rope_z", x, z, 18)
    t.stand("c_sf_beacon", AX, AZ)                      # the beacon on the tall summit
    for model, x, z in (("c_brazier", 15, 7), ("c_woodstack", 16, 9), ("c_brazier", 19, 15), ("c_gq_tent", 19, 16), ("c_shrine", 2, 17)):
        t.stand(model, x, z)                            # the miniboss's fire on the east giant, a lookout camp on the climbing spire, a wayside shrine
    # stage 4: the planting. Pines on the crowns' edges (blocking), ferns on the tops and the ledges (walked over), moss down the faces,
    # reeds along the islands' shores
    SIDES = (((0, -1), 0), ((-1, 0), 1), ((0, 1), 2), ((1, 0), 3))   # the rock's side -> the yaw that turns a wall piece to it
    path = ledges | set(bridge) | set(arch) | set(stones) | s.reserved
    for (x, z), (bot, top) in sorted(rock.items()):
        if (x, z) in s.taken:
            continue
        here = (x, z) if bot == 0 else (x + 1000, z)
        r = M.hsh(name, "plant", x, z) % 100
        edge = any(rock.get((x + dx, z + dz), (0, 0))[1] < top - 3 for (dx, dz), _ in SIDES)
        if (x, z) not in path and edge and r < 28:
            at("cliff_pine", x, z, top, r % 4)
            solid(s, [here])
        elif r < (22 if (x, z) in ledges else 45):
            at("c_wf_ferns", x, z, top, r % 4)
    for x in range(W):                                  # moss down the faces, hung from the air beside them
        for z in range(D):
            if (x, z) in rock:
                continue
            for (dx, dz), yaw in SIDES:
                face = rock.get((x + dx, z + dz))
                if not face:
                    continue
                bot, top = face
                floor = max(bot, s.h.get((x, z), 0)) + 9          # the moss hangs about nine levels down from where it is hung
                for lv in range(top, floor - 1, -10):
                    if M.hsh(name, "moss", x, z, lv) % 3 == 0:
                        at("c_wf_wallmoss", x, z, lv, yaw)
    for x, z in sorted(isle - set(stones)):             # reeds where the islands meet the lake
        if t.free((x, z)) and any(s.h.get((x + dx, z + dz)) == BED for (dx, dz), _ in SIDES) and M.hsh(name, "reed", x, z) % 3 == 0:
            t.tryput("reeds_01", x, z)
    s.arena_c = (17, 18)
    m.finish(s.arena_c, arena_r=3, planting=False)


# --- River valley: "The Crag Watchpost" (outpost_1; was watch_gorge_camp, remade). A border watch keeps a river crossing. The river sweeps down from
# the north and bends away south-west; on the outside of the bend a rock crag stands sheer out of the water in the north-east, the
# stone watchtower on its top; a timber tower on cross-braced legs stands on the far (west) bank, a covered gallery spanning the whole
# river between their lookouts (owner's reference). A gully splits the crag from the raised terrace in the south-east where the palisaded
# camp stands, a palisade fort (owner): a stake wall, corner fighting platforms, a staked ditch, a timber gatehouse over its gate. The road
# comes down the low west bank from the north exit, crosses the river and climbs to the camp's gate; from the camp a ramp drops into
# the gully, and a stair is cut up the crag's east face to the tower. The south exit leaves through the lowland below the camp.
# Stage 2 blockout.

def build_crag_watchpost(name="outpost_1"):
    from blocks import Blocks
    m = Map(name, 23, "river_valley", "battle", "The Crag Watchpost", "dusk")
    s = m.s
    exits(s, 5, 6)
    W, D = 23, 21
    BED, SHORE, LOW, CAMP, CRAG, LOOK = 1, 2, 3, 4, 7, 13   # a low land: gravel by the water, the banks, the camp, the crag; LOOK the lookouts
    b = Blocks()

    def column(x, z, top, skin=Blocks.GRASS, kind=Blocks.STONE):
        for layer in range(top + 1):
            b.put(x, layer, z, kind)
        b.put(x, top, z, skin)

    def noise(x, z, salt):
        return (M.hsh(name, salt, x, z) % 1000) / 999.0

    def near(c, way, r):
        best = 99.0
        for (ax, az), (bx, bz) in zip(way, way[1:]):
            dx, dz = bx - ax, bz - az
            k = max(0.0, min(1.0, ((c[0] - ax) * dx + (c[1] - az) * dz) / float(dx * dx + dz * dz)))
            best = min(best, math.hypot(c[0] - ax - k * dx, c[1] - az - k * dz))
        return best <= r
    flow = [(13, -1), (13, 4), (11.5, 8), (9, 11.2), (5.5, 13), (-1, 14)]
    river = {(x, z) for x in range(W) for z in range(D) if near((x, z), flow, 1.6)}
    crossing = {c for c in river if c[0] == 7}           # the bridge's causeway over the river (the timber bridge stands on it)
    river -= crossing
    # the crag: north-east, sheer to the river, its top at 7, a shoulder stepping down to the gully on its east; rock knobs at its corners
    crag = {(x, z) for x in range(15, 23) for z in range(0, 8)} | {(14, z) for z in range(0, 3)}
    stair = {(22, 7): 4, (22, 6): 5, (22, 5): 6, (21, 7): 5, (21, 6): 6}
    crag -= set(stair)
    wall = set()
    knobs = {(14, 0), (15, 0), (22, 0), (20, 7)}
    tower = {(x, z) for x in (16, 17, 18) for z in (3, 4, 5)}
    platform = {(15, 4)}                                 # the gallery's landing at the tower's west side
    # the gully between the crag and the camp, open to the river; the camp's terrace in the south-east
    gully = {(x, z) for x in range(15, 23) for z in (8, 9)}
    ramp = {}
    camp = {(x, z) for x in range(13, 23) for z in range(10, D)}
    camp -= {(13, z) for z in range(10, 13)} | {(14, 10)}   # its corner by the river is rounded off
    gate = {(13, 15), (13, 16)}
    approach = {}
    ditch = {(12, z) for z in (12, 13, 14, 17, 18, 19, 20)}   # the palisade fort's staked ditch outside the west wall, either side of the gate
    roadline = {(5, z) for z in range(0, 11)} | {(x, 10) for x in range(5, 8)} | {(x, 15) for x in range(7, 11)} | {(6, z) for z in range(15, D)}
    towerfoot = {(x, z) for x in range(6, 11) for z in range(2, 7)}
    bank = set()
    for x in range(W):
        for z in range(D):
            c = (x, z)
            if c in river:
                column(x, z, BED, Blocks.STONE)
            elif c in crossing:
                column(x, z, LOW, Blocks.ROAD)
            elif c in stair:
                column(x, z, stair[c], Blocks.STONE)           # steps cut in the rock, not a road
            elif c in knobs:
                column(x, z, CRAG + 2, Blocks.STONE)
            elif c in wall:
                column(x, z, CRAG + 2, Blocks.STONE)
            elif c in crag:
                column(x, z, CRAG, Blocks.GRASS if noise(x, z, "cg") < 0.7 else Blocks.STONE)
            elif c in ramp:
                column(x, z, ramp[c], Blocks.ROAD)
            elif c in gully:
                column(x, z, LOW, Blocks.STONE if noise(x, z, "gy") < 0.5 else Blocks.GRASS)
            elif c in camp:                             # the fort's yard is trodden earth, grass left along its wall
                inner = all((x + dx, z + dz) in camp for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1)))
                column(x, z, CAMP, Blocks.ROAD if c in gate else (Blocks.DRY if inner and M.hsh(name, "yd", x, z) % 5 else Blocks.GRASS))
            elif c in approach:
                column(x, z, approach[c], Blocks.ROAD)
            elif c in ditch:
                column(x, z, SHORE, Blocks.DRY)
            else:                                       # the west bank and the lowland: gentle rises away from the river and the road
                by_water = any((x + dx, z + dz) in river for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1)))
                if by_water and c not in roadline:      # a gravel strand a step down at the water's edge
                    column(x, z, SHORE, Blocks.STONE)
                else:                                   # low terraces along the board's west and south edges, a level or two
                    up = 0
                    if c not in roadline and c not in towerfoot:
                        if (x <= 1 and z <= 10) or (x <= 3 and z >= 18) or (z >= 19 and 9 <= x <= 12):
                            up = 2 if (x == 0 or z == 20) else 1
                        elif x == 2 and z <= 13:
                            up = 1
                    column(x, z, LOW + up, Blocks.STONE if up == 2 and M.hsh(name, "tr", x, z) % 3 == 0 else Blocks.GRASS)
                bank.add(c)
    for x, z in tower:                                  # the stone tower is the model (c_cw_stone): its floor at LOOK on the cubes, hidden
        b.put(x, LOOK, z, Blocks.WOOD)
        s.bare.add((x + 1000, z))
    for x, z in platform:
        b.put(x, LOOK, z, Blocks.WOOD)
    tower_walls = tower - {(17, 4), (17, 5)}             # inside: its middle, the door (south) to it, a ladder up to the floor
    # the west tower (owner's reference): a timber tower on cross-braced legs on the west bank, its floor at LOOK, open underneath (the
    # model draws the legs and the floor; the floor's cubes are hidden); a covered gallery spans the whole river to the stone tower's lookout
    legs = {(7, 3), (9, 3), (7, 5), (9, 5)}
    west_floor = {(x, z) for x in (7, 8, 9) for z in (3, 4, 5)}
    for x, z in west_floor:
        b.put(x, LOOK, z, Blocks.WOOD)
        s.bare.add((x + 1000, z))
    gallery = [(x, 4) for x in range(10, 16)]
    for x, z in gallery:
        b.put(x, LOOK, z, Blocks.WOOD)
    # the gatehouse over the camp's gate: a timber post block each side of the road, a raised fighting platform over the passage
    posts = {(13, 14), (14, 14), (13, 17), (14, 17)}
    over = {(x, z) for x in (13, 14) for z in (15, 16)}
    for x, z in posts:
        for layer in range(CAMP + 1, CAMP + 6):
            b.put(x, layer, z, Blocks.WOOD)
    for x, z in over:
        b.put(x, CAMP + 5, z, Blocks.WOOD)            # four layers of headroom over the gate's passage
    tents = []                                          # no tents (owner)
    # the palisade fort (owner): a stake wall round the camp's rim with a gate (the gatehouse) and a postern to the gully (north); fighting
    # platforms in three corners on posts, their decks five levels up (the model draws them; the deck's cubes are hidden)
    gatehouse = posts | over
    postern = {(18, 10), (19, 10)}
    walls = {}
    for (x, z) in sorted(camp):
        if (x, z) in gatehouse or (x, z) in postern:
            continue
        outs = [(dx, dz) for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1)) if (x + dx, z + dz) not in camp]
        if outs:
            walls[(x, z)] = 1 if outs[0][0] else 0   # outside to the east or west: the wall runs along z
    corners = []                                        # no towers inside the fort (owner)
    corner_cells = {(x + dx, z + dz) for (x, z) in corners for dx in (0, 1) for dz in (0, 1)}
    for x, z in corner_cells:
        b.put(x, CAMP + 5, z, Blocks.WOOD)
        s.bare.add((x + 1000, z))
    masses = {(x + dx, z + dz) for (x, z) in tents for dx in (0, 1) for dz in (0, 1)}
    for x, z in masses:
        for layer in (CAMP + 1, CAMP + 2):
            b.put(x, layer, z, Blocks.DRY)
    s.use_blocks(b)
    s.h = b.ground()
    road = {(5, z) for z in range(0, 11)} | {(x, 10) for x in range(5, 8)} | crossing | {(x, 15) for x in range(7, 11)} \
        | set(approach) | gate | {(6, z) for z in range(15, D)}
    s.road |= road | set(ramp)
    for (x, z), lv in s.h.items():
        top = b.get((x, lv, z))
        if top == Blocks.GRASS:
            s.surfaces[(x, z)] = "grass"
        elif top == Blocks.STONE:
            s.surfaces[(x, z)] = "stone"
        elif top == Blocks.DRY:
            s.surfaces[(x, z)] = "dry"
    t = Tools(m, name, None, protect=road | set(stair) | set(ramp))
    solid(s, sorted(masses | wall | knobs | legs | posts | set(walls) | ditch | tower_walls))
    lake = sorted(c for c, lv in s.h.items() if lv == BED)
    solid(s, lake)
    for x, z in lake:
        t.hang("c_pc_water1", x, z)
    s.ladders.append(((17, 6), (1017, 5)))             # the tower's ladder: up its south face from the crag top to the lookout
    s.taken.add((17, 6))
    s.ladders.append(((8, 6), (1008, 5)))              # the west tower's ladder: from the bank up through its frame
    s.taken.add((8, 6))
    s.ladders.append(((15, 15), (1014, 15)))           # the gatehouse platform's ladder, from inside the camp
    s.taken.add((15, 15))

    # stage 3: the structures (owner's reference)
    def at(model, x, z, level, yaw=0):                  # zero is the walking surface of `level`
        ground = s.h.get((x, z), 0)
        stem = "map_%s_at%d_%d" % (model, level, ground)
        M.write_prop(os.path.join(S.PROPS, stem + ".tscn"), "res://scripts/explore/synty_prop.gd", stem.title().replace("_", ""),
                     [("kind", S.DECOR), ("footprint", M.vec_array([(0, 0)])),
                      ("pieces", json.dumps([["res://art/kit/props/map/%s.gltf" % model, {}, "", 0.0, (level - ground) * M.STEP / M.KIT_SCALE, 0.0, 0]])),
                      ("piece_scale", repr(M.KIT_SCALE))])
        s.props.append(("res://scenes/explore/props/%s.tscn" % stem, (x, z), yaw, "%s%d" % (stem.title().replace("_", ""), len(s.props))))
    at("c_cw_trestle", 8, 4, LOW)
    at("c_cw_stone", 17, 4, CRAG)
    at("c_cw_lookout", 17, 4, LOOK)
    for x, z in gallery:
        at("c_cw_gallery", x, z, LOOK)
    at("c_cw_gatehouse", 13, 15, CAMP + 5)
    for (x, z), yaw in sorted(walls.items()):
        at("c_cw_stakes", x, z, CAMP, yaw)
    for x, z in corners:
        at("c_cw_corner", x, z, CAMP)
    for x, z in sorted(ditch):
        at("c_cw_ditchstakes", x, z, SHORE)
    for x, z in ((11, 14), (11, 17)):                   # spiked barricades either side of the way to the gate
        at("c_cw_chevfrise", x, z, LOW, 1)
        solid(s, [(x, z)])
    # the banks: boulders, trees and reeds, kept off the road and the tower's foot
    for x, z in sorted(bank):
        if (x, z) in s.taken or (x, z) in road or (x, z) in towerfoot:
            continue
        r = M.hsh(name, "bank", x, z) % 100
        by_water = any((x + dx, z + dz) in river for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1)))
        if by_water and r < 30:
            t.tryput("reeds_01", x, z)
        elif not by_water and r < 7:
            t.stand(("c_tree_broad", "c_tree_young", "c_tree_tall")[r % 3], x, z)
        elif not by_water and r < 12:
            t.stand(("c_boulder_a", "c_boulder_b")[r % 2], x, z, r % 4)
    # stage 4: the yard inside the wall (a cook fire with log benches, weapon racks along the north wall, stores by the gate, a well, a cart,
    # a smith's corner) and trees and pines on the camp's side and the crag, so the green is not all on the west bank
    for model, x, z, yaw in (("c_brazier", 17, 15, 0), ("c_woodstack", 15, 11, 0), ("c_f_casks", 16, 11, 0), ("c_f_crates", 16, 17, 0),
                             ("c_f_casks", 16, 19, 1), ("c_f_sacks", 18, 19, 0), ("c_well", 20, 16, 0), ("c_cart", 19, 19, 1),
                             ("c_f_anvil", 21, 13, 1), ("c_f_crates", 21, 12, 0)):
        t.stand(model, x, z, yaw)
    for model, x, z, yaw in (("c_woodstack", 21, 14, 1),):
        t.stand(model, x, z, yaw)
    for model, x, z in (("c_tree_broad", 21, 19), ("c_tree_young", 14, 12), ("cliff_pine", 20, 2), ("cliff_pine", 15, 6), ("cliff_pine", 21, 4),
                        ("c_tree_young", 22, 9), ("c_tree_tall", 16, 9)):
        t.stand(model, x, z)
    # the land's dressing, as the other showcase rooms have it: rock aprons and scree at the crag's foot, crags on the terraces' lips,
    # pines in clumps on the high ground, flower beds and boulders on the banks, worn verges, ground cover. Anything that blocks is only
    # placed where every tile reached before is still reached after
    start = s.exits["N1"][1]
    reach_n = [len(s.reach(start))]

    def may_block(c):
        s.blocked.add(c)
        n = len(s.reach(start))
        s.blocked.discard(c)
        if n >= reach_n[0] - 1:
            reach_n[0] = n
            return True
        return False
    for (x, z), lv in sorted(s.h.items()):
        if not t.free((x, z)) or (x, z) in river:
            continue
        face = any(s.h.get((x + dx, z + dz), 0) - lv >= 3 for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1)))
        r = M.hsh(name, "dress", x, z) % 100
        if face and lv <= LOW and r < 45 and may_block((x, z)):
            solid(s, [(x, z)])
            t.hang("c_scarp_%s" % "abc"[r % 3], x, z)
        elif face and r < 70:
            t.hang("c_scree_%s" % "ab"[r % 2], x, z, r % 4)
            s.taken.add((x, z))
    for (x, z), lv in sorted(s.h.items()):
        if not t.free((x, z)) or (x, z) in river or (x, z) in camp:
            continue
        r = M.hsh(name, "green", x, z) % 100
        lip = any(s.h.get((x + dx, z + dz), lv) < lv for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1)))
        if lv >= LOW + 1 and lip and r < 18 and may_block((x, z)):
            solid(s, [(x, z)])
            t.hang("c_crag_" + "ab"[r % 2], x, z)
        elif lv >= LOW + 1 and r < 40 and may_block((x, z)):
            t.tryput("pine", x, z)
        elif r < 26:
            t.tryput("wildflowers" if r % 2 else "flowers", x, z)
        elif r < 31 and may_block((x, z)):
            t.tryput("boulders", x, z)
    for x, z in sorted(roadline):                       # worn earth along the road's verges
        for dx, dz in ((1, 0), (-1, 0)):
            c = (x + dx, z + dz)
            if c in s.h and c not in roadline and s.surfaces.get(c) == "grass" and M.hsh(name, "verge", *c) % 3 == 0:
                s.surfaces[c] = "dry"
    scatter_cover(s, grass_share=0.14, stone_share=0.05)
    s.arena_c = (17, 15)
    m.finish(s.arena_c, arena_r=3, planting=False)


# --- Ruined hill: "The Switchback Fort", remade in blocks (watch_switchback_fort; owner: a variation of the old one, ideas merged). A hill
# climbs from the south foot to a rocky crown in the north-east that stands on cliffs; the road is cut into the slope in four runs, a stone
# curb on its downhill side, and passes under a timber gate tower at each of its three bends. A walled fort fills the crown: towers on its
# rim, curtain walls, a gate where the road arrives, a timber hall on a motte. The wreck of a failed siege lies on the slope. Planted like
# the other showcase rooms.

def build_switchback_v2(name="watch_switchback_fort"):
    from blocks import Blocks
    m = Map(name, 23, "ruined_hill", "battle", "The Switchback Fort", "noon")
    s = m.s
    exits(s, 16, 6)
    W, D = 23, 21
    CROWN = 11
    b = Blocks()
    N4 = ((1, 0), (-1, 0), (0, 1), (0, -1))

    def column(x, z, top, skin=Blocks.GRASS, kind=Blocks.STONE):
        for layer in range(top + 1):
            b.put(x, layer, z, kind)
        b.put(x, top, z, skin)

    def crown_e(x, z):
        return ((x - 16.5) / 6.2) ** 2 + ((z - 4.5) / 5.0) ** 2
    crown = {(x, z) for x in range(W) for z in range(D) if crown_e(x, z) <= 1.0} | {(x, z) for x in (21, 22) for z in (0, 1)}

    def slope(x, z):                                    # the hill: steep from the south foot up to the crown, its flanks falling away
        f = 2 + 0.75 * (20 - z) + 0.6 * math.sin(x * 0.5 + z * 0.3) + 0.45 * math.cos(z * 0.6 + x * 0.2)
        if x <= 1 or (x >= 21 and z >= 11):
            f -= 1.2
        return int(max(2, min(CROWN - 3, math.floor(f))))   # the crown stands on cliffs: the slope stops three below it
    way = [(6, 20), (6, 18), (15, 18), (15, 15), (5, 15), (5, 12), (13, 12), (13, 10)]
    path = []
    for (ax, az), (bx, bz) in zip(way, way[1:]):
        n = max(abs(bx - ax), abs(bz - az))
        for i in range(n):
            c = (ax + (bx - ax) * i // n, az + (bz - az) * i // n)
            if c not in path:
                path.append(c)
    path.append(way[-1])
    road = {c: 2 + int(round((CROWN - 1 - 2) * i / (len(path) - 1))) for i, c in enumerate(path)}
    gate = (13, 9)
    # the road's bench: level ground on the uphill side of each run; a stone curb on the downhill side where the ground falls away
    bench, curb = {}, set()
    for (x, z), lv in road.items():
        for dx, dz in N4 + ((1, 1), (-1, 1), (1, -1), (-1, -1)):
            c = (x + dx, z + dz)
            if c in road or c in crown or c == gate:
                continue
            near = [road[n] for n in ((c[0] + ex, c[1] + ez) for ex in (-1, 0, 1) for ez in (-1, 0, 1)) if n in road]
            if max(near) - min(near) > 1:
                continue
            if dz == -1 or slope(*c) >= min(near):          # uphill (north) of the road, or ground already up to it: a level shoulder
                bench[c] = min(near)
            elif dz == 1 and dx == 0 and slope(*c) <= min(near) - 2:
                curb.add(c)
    motte = {(x, z) for x in (16, 17, 18) for z in (4, 5)}
    motte_stair = {(17, 6): CROWN + 1, (18, 6): CROWN + 2}
    gates = [((15, 16), (14, 16), (16, 16), (15, 17)), ((5, 14), (4, 14), (6, 14), (5, 15)), ((13, 11), (12, 11), (14, 11), (13, 12))]
    posts = {p for g in gates for p in (g[1], g[2])}
    for x in range(W):
        for z in range(D):
            c = (x, z)
            if c in road:
                column(x, z, road[c], Blocks.ROAD)
            elif c == gate:
                column(x, z, CROWN, Blocks.ROAD)
            elif c in motte:
                column(x, z, CROWN + 3, Blocks.STONE)
            elif c in motte_stair:
                column(x, z, motte_stair[c], Blocks.ROAD)
            elif c in crown:
                column(x, z, CROWN, Blocks.GRASS)
            elif c in curb:
                lv = road[(x, z - 1)]
                column(x, z, lv + 1, Blocks.STONE)
            elif c in bench:
                column(x, z, bench[c], Blocks.GRASS)
            else:
                g = slope(x, z)
                rocky = any(slope(x + dx, z + dz) - g >= 2 or (x + dx, z + dz) in crown for dx, dz in N4)
                column(x, z, g, Blocks.STONE if rocky and M.hsh(name, "rk", x, z) % 3 else Blocks.GRASS)
    for deck, pa, pb, foot in gates:                  # the gate towers: the model draws them; a deck five over the road, its piers solid
        top = road[deck] + 5
        b.put(deck[0], top, deck[1], Blocks.WOOD)
        s.bare.add((deck[0] + 1000, deck[1]))
    s.use_blocks(b)
    s.h = b.ground()
    s.road |= set(road) | set(motte_stair) | {gate}
    for (x, z), lv in s.h.items():
        top = b.get((x, lv, z))
        if top == Blocks.GRASS:
            s.surfaces[(x, z)] = "grass"
        elif top == Blocks.STONE:
            s.surfaces[(x, z)] = "stone"
    t = Tools(m, name, None, protect=set(road) | set(motte_stair) | {gate} | {g[3] for g in gates})
    solid(s, sorted(posts | curb | motte))
    for deck, pa, pb, foot in gates:
        s.ladders.append((foot, (deck[0] + 1000, deck[1])))
        s.taken.add(foot)

    def at(model, x, z, level, yaw=0):                  # zero is the walking surface of `level`
        ground = s.h.get((x, z), 0)
        stem = "map_%s_at%d_%d" % (model, level, ground)
        M.write_prop(os.path.join(S.PROPS, stem + ".tscn"), "res://scripts/explore/synty_prop.gd", stem.title().replace("_", ""),
                     [("kind", S.DECOR), ("footprint", M.vec_array([(0, 0)])),
                      ("pieces", json.dumps([["res://art/kit/props/map/%s.gltf" % model, {}, "", 0.0, (level - ground) * M.STEP / M.KIT_SCALE, 0.0, 0]])),
                      ("piece_scale", repr(M.KIT_SCALE))])
        s.props.append(("res://scenes/explore/props/%s.tscn" % stem, (x, z), yaw, "%s%d" % (stem.title().replace("_", ""), len(s.props))))
    for deck, pa, pb, foot in gates:
        at("c_hf_gatetower", deck[0], deck[1], road[deck])
    at("c_hf_hall", 17, 4, CROWN + 3)
    # the fort on the crown: towers on its rim, curtain walls round the rest of its edge, the gate where the road arrives
    rim = {c for c in crown if any((c[0] + dx, c[1] + dz) not in crown for dx, dz in N4)}
    for cx, cz in ((12, 4), (20, 2), (21, 7), (16, 9)):
        cells = [(cx + dx, cz + dz) for dx in (-1, 0, 1) for dz in (-1, 0, 1)]
        if all(c in crown and t.free(c) for c in cells):
            t.tryput("tower_tall", cx, cz, 0)
    solid(s, [(gate[0] - 1, gate[1]), (gate[0] + 1, gate[1])])
    t.hang("c_fort_gate", *gate)
    for i, (x, z) in enumerate(sorted(rim)):
        if t.free((x, z)) and abs(x - gate[0]) + abs(z - gate[1]) > 1:
            vertical = (x - 1, z) not in crown or (x + 1, z) not in crown
            t.tryput(("wall_high", "wall_mid", "wall_high", "wall_low")[i % 4], x, z, 1 if vertical else 0)
    for model, x, z, yaw in (("c_brazier", 14, 7, 0), ("c_brazier", 20, 4, 0), ("c_f_crates", 13, 2, 0), ("c_f_crates", 15, 2, 0), ("c_f_casks", 14, 2, 1), ("c_well", 19, 4, 0),
                             ("c_woodstack", 15, 7, 0)):
        if t.free((x, z)):
            t.stand(model, x, z, yaw)
    # the wreck of the siege on the slope
    for model, x, z, yaw in (("c_catapult", 9, 19, 0), ("c_ram", 3, 17, 1), ("c_siege_tower", 19, 14, 0), ("c_wreck", 2, 10, 1),
                             ("c_catapult", 18, 19, 1), ("c_siege_wheels", 9, 13, 0)):
        t.stand(model, x, z, yaw)
    # the land's dressing, anything that blocks placed only where every tile reached stays reached
    start = s.exits["S1"][1]
    reach_n = [len(s.reach(start))]

    def may_block(c):
        s.blocked.add(c)
        n = len(s.reach(start))
        s.blocked.discard(c)
        if n >= reach_n[0] - 1:
            reach_n[0] = n
            return True
        return False
    for (x, z), lv in sorted(s.h.items()):
        if not t.free((x, z)) or (x, z) in crown:
            continue
        face = any(s.h.get((x + dx, z + dz), 0) - lv >= 2 for dx, dz in N4)
        r = M.hsh(name, "dress", x, z) % 100
        if face and r < 30 and may_block((x, z)):
            solid(s, [(x, z)])
            t.hang("c_scarp_%s" % "abc"[r % 3], x, z)
        elif face and r < 55:
            t.hang("c_scree_%s" % "ab"[r % 2], x, z, r % 4)
            s.taken.add((x, z))
    for (x, z), lv in sorted(s.h.items()):
        if not t.free((x, z)) or (x, z) in crown:
            continue
        r = M.hsh(name, "green", x, z) % 100
        lip = any(s.h.get((x + dx, z + dz), lv) <= lv - 2 for dx, dz in N4)
        if lip and r < 14 and may_block((x, z)):
            solid(s, [(x, z)])
            t.hang("c_crag_" + "ab"[r % 2], x, z)
        elif (x <= 3 or x >= 19) and r < 30 and may_block((x, z)):
            t.tryput("pine", x, z)                      # pines on the flanks, the face the road climbs kept open
        elif r < 22:
            t.tryput("wildflowers" if r % 2 else "flowers", x, z)
        elif r < 27 and may_block((x, z)):
            t.tryput("boulders", x, z)
    for model, x, z in (("c_tree_broad", 21, 18), ("c_tree_young", 0, 19), ("c_tree_dead", 22, 13), ("c_tree_broad", 1, 6), ("c_tree_young", 2, 2),
                        ("c_tree_dead", 8, 4), ("c_tree_broad", 6, 1), ("c_tree_young", 9, 2)):
        if t.free((x, z)) and may_block((x, z)):
            t.stand(model, x, z)
    scatter_cover(s, grass_share=0.14, stone_share=0.05)
    s.arena_c = (10, 15)
    m.finish(s.arena_c, arena_r=3, planting=False)


# --- Ruined hill: "The Switchback Fortress" (watch_switchback_fort; owner: extravagant, the scene one great thing). The whole hill is one
# stone fortress in three walled tiers, one above another: the road climbs through it in switchbacks, entering each tier through a
# gatehouse, east, west, east, to the great keep on the top. Each curtain wall is two thick, crenellated on its outer row, a wall walk
# behind it that the tier above looks down on; towers stand at the walls' ends and beside each gate; the keep's roof is a fighting top.

def build_switchback_fortress(name="watch_switchback_fort"):
    from blocks import Blocks
    m = Map(name, 23, "ruined_hill", "battle", "The Switchback Fortress", "noon")
    s = m.s
    exits(s, 8, 6)
    W, D = 23, 21
    b = Blocks()
    N4 = ((1, 0), (-1, 0), (0, 1), (0, -1))

    def column(x, z, top, skin=Blocks.GRASS, kind=Blocks.STONE, bottom=0):
        for layer in range(bottom, top + 1):
            b.put(x, layer, z, kind)
        b.put(x, top, z, skin)

    def run(x, x0, x1, lo, hi):                         # a level climbing evenly from lo at x0 to hi at x1
        k = max(0.0, min(1.0, (x - x0) / float(x1 - x0)))
        return lo + int(round((hi - lo) * k))
    # the tiers, south (the foot) to north (the top): (rows, the road's row, its run from x0 to x1, levels lo..hi)
    FOOT = dict(rows=range(17, 21), road=18, x0=6, x1=19, lo=2, hi=4)
    LOW = dict(rows=range(12, 15), road=13, x0=19, x1=3, lo=5, hi=7)
    MID = dict(rows=range(7, 10), road=8, x0=3, x1=19, lo=8, hi=10)
    TOP = dict(rows=range(0, 5), lo=11)
    # the curtain walls: two rows, the outer one crenellated; the gate where the road passes up into the tier behind it
    walls = [dict(rows=(16, 15), walk=8, gate=19), dict(rows=(11, 10), walk=11, gate=3), dict(rows=(6, 5), walk=12, gate=19)]
    level = {}
    for x in range(W):
        for z in FOOT["rows"]:
            level[(x, z)] = run(x, FOOT["x0"], FOOT["x1"], FOOT["lo"], FOOT["hi"])
        for z in LOW["rows"]:
            level[(x, z)] = run(x, LOW["x0"], LOW["x1"], LOW["lo"], LOW["hi"])
        for z in MID["rows"]:
            level[(x, z)] = run(x, MID["x0"], MID["x1"], MID["lo"], MID["hi"])
        for z in TOP["rows"]:
            level[(x, z)] = TOP["lo"]
    road = {}
    for x in range(min(FOOT["x0"], FOOT["x1"]), max(FOOT["x0"], FOOT["x1"]) + 1):
        road[(x, FOOT["road"])] = level[(x, FOOT["road"])]
    for z in (19, 20):
        road[(6, z)] = 2
    for x in range(3, 20):
        road[(x, LOW["road"])] = level[(x, LOW["road"])]
        road[(x, MID["road"])] = level[(x, MID["road"])]
    # the gate passages: up through both rows of each wall, the road rising a level a cell; an arch of masonry five over the floor
    passages = {}
    for w, below, above in ((walls[0], FOOT, LOW), (walls[1], LOW, MID), (walls[2], MID, TOP)):
        gx = w["gate"]
        lo = level[(gx, w["rows"][0] + 1)]
        hi = level[(gx, w["rows"][1] - 1)]
        for i, z in enumerate(w["rows"]):
            passages[(gx, z)] = lo + 1 + i if lo + 1 + i < hi else hi
        for z in range(w["rows"][0] + 1, below.get("road", w["rows"][0] + 1) + 1):
            road[(gx, z)] = level[(gx, z)]
        for z in range(above.get("road", 3), w["rows"][1]):
            road[(gx, z)] = level[(gx, z)]
    road.update(passages)
    keep = {(x, z) for x in range(8, 14) for z in range(1, 4)}
    KEEP = 16
    keep_stair = {(14, 4): 12, (14, 3): 13, (14, 2): 14, (14, 1): 15}
    towers = {}                                         # (x, z) -> top: the walls' end towers and the towers beside each gate
    for w in walls:
        for tx in (0, 1, 21, 22, w["gate"] - 1, w["gate"] + 1):
            for z in w["rows"]:
                if 0 <= tx < W and (tx, z) not in passages:
                    towers[(tx, z)] = w["walk"] + 4
    for x in range(W):
        for z in range(D):
            c = (x, z)
            wall = next((w for w in walls if z in w["rows"]), None)
            if c in keep:
                column(x, z, KEEP, Blocks.STONE)
            elif c in keep_stair:
                column(x, z, keep_stair[c], Blocks.STONE)
            elif c in passages:
                column(x, z, passages[c], Blocks.ROAD)
                for layer in range(passages[c] + 5, max(wall["walk"], passages[c] + 5) + 1):   # the arch over the passage
                    b.put(x, layer, z, Blocks.STONE)
            elif c in towers:
                column(x, z, towers[c], Blocks.STONE)
            elif wall:
                outer = z == wall["rows"][0]
                top = wall["walk"] + (1 if outer and x % 2 == 0 else 0)   # merlons on the outer row
                column(x, z, top, Blocks.STONE)
            else:
                lv = level.get(c, 2)
                column(x, z, lv, Blocks.ROAD if c in road else Blocks.GRASS)
    for (x, z), top in towers.items():                 # crenels on the towers' tops: merlons at their corners
        if (x + z) % 2 == 0:
            b.put(x, top + 1, z, Blocks.STONE)
    for x in range(8, 14):                              # the keep's crenellated parapet, its roof the fighting top
        for z in (1, 3):
            if x % 2 == 0:
                b.put(x, KEEP + 1, z, Blocks.STONE)
    s.use_blocks(b)
    s.h = b.ground()
    s.road |= set(road) | set(keep_stair)
    for (x, z), lv in s.h.items():
        top = b.get((x, lv, z))
        s.surfaces[(x, z)] = {Blocks.GRASS: "grass", Blocks.STONE: "stone", Blocks.ROAD: "road"}.get(top, "grass")
    t = Tools(m, name, None, protect=set(road) | set(keep_stair))
    solid(s, sorted(towers))                            # the towers are masonry, not stood on
    solid(s, sorted((x + 1000, z) for x, z in passages))   # nor the arches over the gates
    s.arena_c = (11, 13)
    m.finish(s.arena_c, arena_r=3, planting=False)


# --- Ruined hill: "The Switchback Fort" (watch_switchback_fort, remade again). A rock face fills the middle of the map and the road is cut
# into it in three ledges that zigzag across the cliff: each turn is level and passes under a timber gate tower; the far end of each ledge
# stands over a sheer drop. The fort holds the crown: a stone curtain along the cliff's edge, towers, the timber hall. Below, the valley:
# a stream with a footbridge, the wreck of the failed siege among the trees. Planted like the other showcase rooms.

def build_cliff_switchback(name="watch_switchback_fort"):
    from blocks import Blocks
    m = Map(name, 23, "ruined_hill", "battle", "The Switchback Fort", "noon")
    s = m.s
    exits(s, 11, 5)
    W, D = 23, 21
    VALE, CROWN = 2, 12
    b = Blocks()
    N4 = ((1, 0), (-1, 0), (0, 1), (0, -1))

    def column(x, z, top, skin=Blocks.GRASS, kind=Blocks.STONE):
        for layer in range(top + 1):
            b.put(x, layer, z, kind)
        b.put(x, top, z, skin)

    def climb(x, x0, x1, lo, hi):
        k = max(0.0, min(1.0, (x - x0) / float(x1 - x0)))
        return lo + int(round((hi - lo) * k))
    # the three ledges across the face (rows, the level along x): east, west, east, each two tiles deep
    L1 = lambda x: climb(x, 2, 20, 3, 6)                  # rows 10-11, climbing east
    L2 = lambda x: climb(x, 20, 2, 6, 9)                  # rows 8-9, climbing west
    L3 = lambda x: climb(x, 2, 19, 9, CROWN)              # rows 6-7, climbing east to the gate
    ledge = {}
    for x in range(1, 22):
        for z in (10, 11):
            ledge[(x, z)] = L1(x)
        for z in (8, 9):
            ledge[(x, z)] = L2(x)
        for z in (6, 7):
            ledge[(x, z)] = L3(min(x, 19))
    stream = {(x, z) for x in range(W) for z in range(D) if z in (16, 17) or (z == 15 and x % 5 == 0)}
    footbridge = {(4, 16), (4, 17)}
    stream -= footbridge
    level = {}
    for x in range(W):
        for z in range(D):
            c = (x, z)
            if z <= 5:
                level[c] = CROWN
            elif c in ledge:
                level[c] = ledge[c]
            elif z <= 11:
                level[c] = CROWN if z <= 7 else (L2(x) if z <= 9 else L1(x))   # the face's two edge columns: rock to the ledge above
            elif z == 12:
                level[c] = max(VALE + 1, L1(x) - 2)              # a talus slope at the cliff's foot
            elif z == 13:
                level[c] = VALE + (1 if L1(x) >= 5 else 0)
            else:
                level[c] = VALE
    for x in (0, 22):                                   # the face's ends: sheer rock up to the crown, framing the zigzag
        for z in range(6, 12):
            level[(x, z)] = CROWN - (z - 6) // 2
    # the turns are flush: the ledge ends meet the next ledge on the level
    for z in (8, 9, 10, 11):
        level[(20, z)] = L1(20) if z >= 10 else L2(20)
        level[(21, z)] = level[(20, z)]
    for z in (6, 7, 8, 9):
        level[(1, z)] = L3(1) if z <= 7 else L2(1)
        level[(2, z)] = L3(2) if z <= 7 else L2(2)
    road = {(x, 10): L1(x) for x in range(2, 21)} | {(x, 8): L2(x) for x in range(2, 21)} | {(x, 6): L3(min(x, 19)) for x in range(2, 20)}
    road |= {(20, 9): L2(20), (2, 7): L3(2)}
    road |= {(2, z): level[(2, z)] for z in (11, 12, 13)} | {(x, 14): VALE for x in range(2, 6)} | {(4, 15): VALE, (5, 18): VALE, (5, 19): VALE, (5, 20): VALE}
    road |= {(4, z): VALE for z in (16, 17, 18)}
    for c in list(road):
        if c in level:
            level[c] = road[c] if c in road else level[c]
    gate = (19, 5)
    for x in range(W):
        for z in range(D):
            c = (x, z)
            if c in stream:
                column(x, z, VALE - 1, Blocks.STONE)
            elif c in footbridge:
                column(x, z, VALE, Blocks.WOOD)
            else:
                lv = level[c]
                face = any(level.get((x + dx, z + dz), lv) - lv >= 3 for dx, dz in N4)
                skin = Blocks.ROAD if c in road else (Blocks.STONE if face or (6 <= z <= 11 and c not in ledge) else Blocks.GRASS)
                column(x, z, lv, skin)
    # the fort's curtain along the crown's edge (row 5): a wall walk a step over the crown, merlons on alternate tiles, a gap for the gate;
    # stone towers at its ends; the gate towers' decks at the two turns (the model draws them, their cubes hidden)
    curtain = {(x, 5) for x in range(2, 21) if abs(x - gate[0]) > 1}
    towers = {(x, z) for x in (0, 1, 21, 22) for z in (4, 5)}
    for x, z in curtain:
        column(x, z, CROWN + (2 if x % 2 == 0 else 1), Blocks.STONE)
    for x, z in towers:
        column(x, z, CROWN + 5 + (1 if (x + z) % 2 == 0 else 0), Blocks.STONE)
    turns = [((20, 9), (19, 9), (21, 9), (20, 10)), ((2, 7), (1, 7), (3, 7), (2, 8))]
    for deck, pa, pb, foot in turns:
        b.put(deck[0], level[deck] + 5, deck[1], Blocks.WOOD)
        s.bare.add((deck[0] + 1000, deck[1]))
    s.use_blocks(b)
    s.h = b.ground()
    s.road |= set(road) | {gate}
    for (x, z), lv in s.h.items():
        top = b.get((x, lv, z))
        s.surfaces[(x, z)] = {Blocks.GRASS: "grass", Blocks.STONE: "stone", Blocks.ROAD: "road", Blocks.WOOD: "dry"}.get(top, "grass")
    t = Tools(m, name, None, protect=set(road) | {gate})
    water = sorted(stream)
    solid(s, water)
    for x, z in water:
        t.hang("c_pc_water1", x, z)
    solid(s, sorted(towers | {p for g in turns for p in (g[1], g[2])} | {(gate[0] - 1, gate[1]), (gate[0] + 1, gate[1])}
                    | {(x, z) for x in (0, 22) for z in range(6, 12)}))   # the face's end rock is sheer, not stood on
    for deck, pa, pb, foot in turns:
        s.ladders.append((foot, (deck[0] + 1000, deck[1])))
        s.taken.add(foot)

    def at(model, x, z, lv, yaw=0):                     # zero is the walking surface of `lv`
        ground = s.h.get((x, z), 0)
        stem = "map_%s_at%d_%d" % (model, lv, ground)
        M.write_prop(os.path.join(S.PROPS, stem + ".tscn"), "res://scripts/explore/synty_prop.gd", stem.title().replace("_", ""),
                     [("kind", S.DECOR), ("footprint", M.vec_array([(0, 0)])),
                      ("pieces", json.dumps([["res://art/kit/props/map/%s.gltf" % model, {}, "", 0.0, (lv - ground) * M.STEP / M.KIT_SCALE, 0.0, 0]])),
                      ("piece_scale", repr(M.KIT_SCALE))])
        s.props.append(("res://scenes/explore/props/%s.tscn" % stem, (x, z), yaw, "%s%d" % (stem.title().replace("_", ""), len(s.props))))
    for deck, pa, pb, foot in turns:
        at("c_hf_gatetower", deck[0], deck[1], level[deck])
    t.hang("c_fort_gate", *gate)
    solid(s, [(x, z) for x in (15, 16, 17) for z in (2, 3)])
    at("c_hf_hall", 16, 2, CROWN)
    for model, x, z, yaw in (("c_brazier", 13, 3, 0), ("c_brazier", 6, 3, 0), ("c_f_crates", 19, 1, 0), ("c_f_casks", 20, 2, 1), ("c_well", 5, 1, 0),
                             ("c_woodstack", 13, 4, 0), ("c_cart", 7, 4, 1)):
        if t.free((x, z)):
            t.stand(model, x, z, yaw)
    # the wreck of the siege in the valley, braziers along the road below
    for model, x, z, yaw in (("c_catapult", 9, 19, 0), ("c_ram", 14, 13, 1), ("c_siege_tower", 17, 14, 0), ("c_catapult", 19, 19, 1),
                             ("c_siege_wheels", 8, 13, 0), ("c_wreck", 12, 20, 0)):
        if t.free((x, z)):
            t.stand(model, x, z, yaw)
    for x, z in ((3, 14), (6, 18), (3, 12)):
        if t.free((x, z)):
            t.stand("c_brazier", x, z)
    start = s.exits["S1"][1]
    reach_n = [len(s.reach(start))]

    def may_block(c):
        s.blocked.add(c)
        n = len(s.reach(start))
        s.blocked.discard(c)
        if n >= reach_n[0] - 1:
            reach_n[0] = n
            return True
        return False
    for (x, z), lv in sorted(s.h.items()):              # rock aprons and scree at the faces' feet
        if not t.free((x, z)) or z <= 5:
            continue
        face = any(s.h.get((x + dx, z + dz), 0) - lv >= 3 for dx, dz in N4)
        r = M.hsh(name, "dress", x, z) % 100
        if face and r < 30 and may_block((x, z)):
            solid(s, [(x, z)])
            t.hang("c_scarp_%s" % "abc"[r % 3], x, z)
        elif face and r < 55:
            t.hang("c_scree_%s" % "ab"[r % 2], x, z, r % 4)
            s.taken.add((x, z))
    for (x, z), lv in sorted(s.h.items()):              # trees and flowers in the valley, pines on the crown's back, flowers on the ledges
        if not t.free((x, z)) or (x, z) in stream:
            continue
        r = M.hsh(name, "green", x, z) % 100
        if z >= 12 and r < 9 and may_block((x, z)):
            t.stand(("c_tree_broad", "c_tree_young", "c_tree_tall", "c_tree_willow")[r % 4], x, z)
        elif z <= 1 and r < 40 and may_block((x, z)):
            t.tryput("pine", x, z)
        elif r < 24:
            t.tryput("wildflowers" if r % 2 else "flowers", x, z)
        elif z >= 12 and r < 30 and may_block((x, z)):
            t.tryput("boulders", x, z)
    for x, z in sorted(stream):                         # reeds along the stream
        for dz in (-1, 1):
            c = (x, z + dz)
            if c not in stream and t.free(c) and M.hsh(name, "reed", *c) % 3 == 0:
                t.tryput("reeds_01", *c)
    scatter_cover(s, grass_share=0.14, stone_share=0.05)
    s.arena_c = (11, 18)
    m.finish(s.arena_c, arena_r=3, planting=False)


# --- Ruined hill: "The Switchback Watch" (watch_switchback_fort; owner: a variation of the Crag Watchpost, its timber style). A hill rises
# from a stream at its south foot to a summit in the north-west; the road switchbacks up its face in three runs, a timber guard gate over
# each turn; on the summit a stake palisade rings the outpost: the gatehouse where the road comes in, the braced timber watchtower, the hall
# and the stores. Planted like the other showcase rooms.

def build_switchback_watch(name="watch_switchback_fort"):
    from blocks import Blocks
    m = Map(name, 23, "ruined_hill", "battle", "The Switchback Watch", "dusk")
    s = m.s
    exits(s, 7, 11)
    W, D = 23, 21
    BED, FOOT, TOP = 1, 2, 8
    b = Blocks()
    N4 = ((1, 0), (-1, 0), (0, 1), (0, -1))

    def column(x, z, top, skin=Blocks.GRASS, kind=Blocks.STONE):
        for layer in range(top + 1):
            b.put(x, layer, z, kind)
        b.put(x, top, z, skin)

    def climb(x, x0, x1, lo, hi):
        k = max(0.0, min(1.0, (x - x0) / float(x1 - x0)))
        return lo + int(round((hi - lo) * k))
    # the road: three runs on benches across the face, turning at the east, then the west, into the summit's gate
    R1 = lambda x: climb(x, 11, 17, 3, 4)               # z 16, east
    R2 = lambda x: climb(x, 17, 5, 5, 6)                # z 13, west
    R3 = lambda x: climb(x, 5, 11, 7, 7)                # z 10, east to the gate
    wob = lambda x: 1 if math.sin(x * 0.9 + 0.4) > 0.55 else 0     # the benches' edges wander a row
    stream = {(x, z) for x in range(W) for z in (17, 18)}
    bridge = {(11, 17), (11, 18)}
    stream -= bridge
    summit = {(x, z) for x in range(1, 16) for z in range(0, 9)}
    level = {}
    for x in range(W):
        for z in range(D):
            if (x, z) in summit:
                lv = TOP
            elif z >= 17 + wob(x):
                lv = FOOT
            elif z >= 15 + wob(x):
                lv = R1(x)
            elif z >= 12 + wob(x):
                lv = R2(x)
            elif z >= 9:
                lv = R3(x)
            else:
                lv = TOP + (1 if x >= 18 else 0) + (1 if x >= 20 else 0)   # the summit's shoulder rises to a rocky crest in the east
            level[(x, z)] = lv
    road = {(11, z): FOOT for z in (19, 20)}
    road |= {(x, 16): R1(x) for x in range(11, 18)} | {(17, z): R2(17) for z in (14, 15)}
    road |= {(x, 13): R2(x) for x in range(5, 18)} | {(5, z): R3(5) for z in (11, 12)}
    road |= {(x, 10): R3(x) for x in range(5, 12)} | {(11, 9): TOP - 1}
    for c, lv in road.items():
        level[c] = lv
    for c in bridge:
        level[c] = FOOT
    gate = (11, 8)
    level[gate] = TOP
    for x in range(W):
        for z in range(D):
            c = (x, z)
            if c in stream:
                column(x, z, BED, Blocks.STONE)
            elif c in bridge:
                column(x, z, FOOT, Blocks.WOOD)
            else:
                lv = level[c]
                face = any(level.get((x + dx, z + dz), lv) - lv >= 2 for dx, dz in N4)
                column(x, z, lv, Blocks.ROAD if c in road or c == gate else (Blocks.STONE if face and M.hsh(name, "rk", x, z) % 2 else Blocks.GRASS))
    # the guard gates over the two turns: a deck five over the road (the model draws it; its cubes hidden)
    turns = [((17, 14), (16, 14), (18, 14), (17, 15)), ((5, 11), (4, 11), (6, 11), (5, 12))]
    for deck, pa, pb, foot in turns:
        b.put(deck[0], level[deck] + 5, deck[1], Blocks.WOOD)
        s.bare.add((deck[0] + 1000, deck[1]))
    # the watchtower on the summit: its floor ten up on four legs (the model draws them), open beneath
    tower = {(x, z) for x in (3, 4, 5) for z in (2, 3, 4)}
    legs = {(3, 2), (5, 2), (3, 4), (5, 4)}
    for x, z in tower:
        b.put(x, TOP + 10, z, Blocks.WOOD)
        s.bare.add((x + 1000, z))
    s.use_blocks(b)
    s.h = b.ground()
    s.road |= set(road) | {gate}
    for (x, z), lv in s.h.items():
        top = b.get((x, lv, z))
        s.surfaces[(x, z)] = {Blocks.GRASS: "grass", Blocks.STONE: "stone", Blocks.ROAD: "road", Blocks.WOOD: "dry"}.get(top, "grass")
    t = Tools(m, name, None, protect=set(road) | {gate} | {g[3] for g in turns} | bridge)
    water = sorted(stream)
    solid(s, water)
    for x, z in water:
        t.hang("c_pc_water1", x, z)
    # the palisade round the summit's edge, the gatehouse over the gate (2 wide: the gate and the tile beside it)
    over = {(11, 8), (12, 8)}
    walls = {}
    for (x, z) in sorted(summit):
        outs = [(dx, dz) for dx, dz in N4 if (x + dx, z + dz) not in summit]
        if outs and (x, z) not in over and z >= 1 and not (6 <= x <= 8 and z <= 1):
            walls[(x, z)] = 1 if outs[0][0] else 0
    hall = {(x, z) for x in (8, 9, 10) for z in (2, 3)}
    solid(s, sorted(set(walls) | legs | hall | {p for g in turns for p in (g[1], g[2])} | {(12, 8)}))
    for deck, pa, pb, foot in turns:
        s.ladders.append((foot, (deck[0] + 1000, deck[1])))
        s.taken.add(foot)
    s.ladders.append(((4, 5), (1004, 4)))               # the watchtower's ladder up its south face
    s.taken.add((4, 5))

    def at(model, x, z, lv, yaw=0):
        ground = s.h.get((x, z), 0)
        stem = "map_%s_at%d_%d" % (model, lv, ground)
        M.write_prop(os.path.join(S.PROPS, stem + ".tscn"), "res://scripts/explore/synty_prop.gd", stem.title().replace("_", ""),
                     [("kind", S.DECOR), ("footprint", M.vec_array([(0, 0)])),
                      ("pieces", json.dumps([["res://art/kit/props/map/%s.gltf" % model, {}, "", 0.0, (lv - ground) * M.STEP / M.KIT_SCALE, 0.0, 0]])),
                      ("piece_scale", repr(M.KIT_SCALE))])
        s.props.append(("res://scenes/explore/props/%s.tscn" % stem, (x, z), yaw, "%s%d" % (stem.title().replace("_", ""), len(s.props))))
    for deck, pa, pb, foot in turns:
        at("c_hf_gatetower", deck[0], deck[1], level[deck])
    at("c_cw_trestle", 4, 3, TOP)
    at("c_hf_hall", 9, 2, TOP)
    for (x, z), yaw in sorted(walls.items()):
        at("c_cw_stakes", x, z, TOP, yaw)
    at("c_cw_gatehouse", 11, 8, TOP + 5, 1)
    b2 = None
    for model, x, z, yaw in (("c_brazier", 7, 5, 0), ("c_brazier", 12, 5, 0), ("c_f_crates", 13, 2, 0), ("c_f_casks", 14, 3, 1), ("c_well", 7, 3, 0),
                             ("c_woodstack", 2, 7, 0), ("c_cart", 13, 6, 1), ("c_f_sacks", 14, 2, 0)):
        if t.free((x, z)):
            t.stand(model, x, z, yaw)
    # the land's dressing, anything that blocks placed only where every tile reached stays reached
    start = s.exits["S1"][1]
    reach_n = [len(s.reach(start))]

    def may_block(c):
        s.blocked.add(c)
        n = len(s.reach(start))
        s.blocked.discard(c)
        if n >= reach_n[0] - 1:
            reach_n[0] = n
            return True
        return False
    for (x, z), lv in sorted(s.h.items()):
        if not t.free((x, z)) or (x, z) in summit:
            continue
        face = any(s.h.get((x + dx, z + dz), 0) - lv >= 2 for dx, dz in N4)
        r = M.hsh(name, "dress", x, z) % 100
        if face and r < 30 and may_block((x, z)):
            solid(s, [(x, z)])
            t.hang("c_scarp_%s" % "abc"[r % 3], x, z)
        elif face and r < 50:
            t.hang("c_scree_%s" % "ab"[r % 2], x, z, r % 4)
            s.taken.add((x, z))
    for (x, z), lv in sorted(s.h.items()):
        if not t.free((x, z)) or (x, z) in stream:
            continue
        r = M.hsh(name, "green", x, z) % 100
        inside = (x, z) in summit
        if not inside and (x >= 18 or x <= 2 or z >= 17) and r < 30 and may_block((x, z)):
            t.tryput("pine" if lv >= 5 else "boulders", x, z)
        elif not inside and z >= 17 and r < 40 and may_block((x, z)):
            t.stand(("c_tree_broad", "c_tree_young", "c_tree_willow")[r % 3], x, z)
        elif r < (10 if inside else 24):
            t.tryput("wildflowers" if r % 2 else "flowers", x, z)
    for x, z in sorted(stream):
        for dz in (-1, 1):
            c = (x, z + dz)
            if c not in stream and t.free(c) and M.hsh(name, "reed", *c) % 3 == 0:
                t.tryput("reeds_01", *c)
    scatter_cover(s, grass_share=0.14, stone_share=0.05)
    s.arena_c = (10, 13)
    m.finish(s.arena_c, arena_r=3, planting=False)


# --- Ruined hill: "The Arch Watch" (watch_switchback_fort; owner: a watchpost variation in the Crag Watchpost's timber style, made unique).
# A valley runs east-west across the middle, a stream in it. A great natural arch of rock spans the valley from the hill in the north to a
# rock spur in the south: the watch's outpost holds the hill's top (palisade, gatehouse, braced watchtower, hall) and the arch is its way
# out to the forward lookout on the spur. The road comes in from the south-west, runs along the valley and under the arch, and switchbacks
# up the hill's face to the gatehouse, a guard gate over each turn.

def build_arch_watch(name="watch_switchback_fort"):
    from blocks import Blocks
    m = Map(name, 23, "ruined_hill", "battle", "The Arch Watch", "dusk")
    s = m.s
    exits(s, 5, 2)
    W, D = 23, 21
    BED, VALE, TOP = 1, 2, 9
    b = Blocks()
    N4 = ((1, 0), (-1, 0), (0, 1), (0, -1))

    def column(x, z, top, skin=Blocks.GRASS, kind=Blocks.STONE, bottom=0):
        for layer in range(bottom, top + 1):
            b.put(x, layer, z, kind)
        b.put(x, top, z, skin)

    def climb(x, x0, x1, lo, hi):
        k = max(0.0, min(1.0, (x - x0) / float(x1 - x0)))
        return lo + int(round((hi - lo) * k))
    stream = {(x, z) for x in range(W) for z in (11, 12)}
    ford = {(2, 11), (2, 12)}                           # the road's ford where it comes in from the south-west
    stream -= ford
    span = {(x, z) for x in range(8, 12) for z in range(10, 14)}          # the arch over the valley, north hill to south spur
    spur = {(x, z) for x in range(6, 15) for z in range(14, 21)} - {(6, 20), (14, 20), (6, 19), (14, 14)}
    # the hill face's switchback in the east: three runs on benches, levels climbing from the valley to the top
    R1 = lambda x: climb(x, 20, 14, 3, 4)               # row 9, climbing west
    R2 = lambda x: climb(x, 14, 20, 5, 7)               # row 7, climbing east
    R3 = lambda x: climb(x, 20, 16, 8, TOP)             # row 5, climbing west to the gate
    level = {}
    for x in range(W):
        for z in range(D):
            c = (x, z)
            if z <= 4 or (x <= 12 and z <= 9):
                lv = TOP                                # the hill's top; its west part runs out to the arch's north end
            elif z in (8, 9):
                lv = R1(x)
            elif z in (6, 7):
                lv = R2(x)
            elif z == 5:
                lv = R3(x)
            elif c in spur:
                lv = TOP
            else:
                lv = VALE + (1 if z >= 15 and (x <= 3 or x >= 17) else 0)
            level[c] = lv
    for x in range(13, 14):                             # the face's west edge: rock to the top beside the arch's end
        for z in range(5, 10):
            level[(x, z)] = TOP
    road = {(2, z): VALE for z in range(11, 21)}           # in from the south-west exit, across the ford
    road |= {(x, 10): VALE for x in range(2, 21)} | {(20, 9): 3} | {(x, 9): R1(x) for x in range(14, 21)} | {(14, 8): R1(14)}
    road |= {(x, 7): R2(x) for x in range(14, 21)} | {(20, 6): R2(20)} | {(x, 5): R3(x) for x in range(16, 21)}
    gate = (16, 4)
    for c, lv in road.items():
        level[c] = lv
    level[(14, 8)] = 5                                   # the first turn rises to the second run
    for x in range(W):
        for z in range(D):
            c = (x, z)
            if c in stream:
                column(x, z, BED, Blocks.STONE)
            elif c in ford:
                column(x, z, VALE, Blocks.STONE)
            else:
                lv = level[c]
                face = any(level.get((x + dx, z + dz), lv) - lv >= 2 for dx, dz in N4)
                skin = Blocks.ROAD if c in road or c == gate else (Blocks.STONE if face and M.hsh(name, "rk", x, z) % 3 else Blocks.GRASS)
                column(x, z, lv, skin)
    # the arch: rock spanning the valley, thick where it springs from the hill and the spur, thin at its crown; the valley open beneath
    for x, z in span:
        under = 6 if z in (10, 13) else 7               # its underside: four clear of the valley floor at the crown
        column(x, z, TOP, Blocks.GRASS if (x + z) % 3 else Blocks.STONE, bottom=under)
    # the guard gates over the two turns: decks five over the road, drawn by the model (their cubes hidden)
    turns = [((14, 8), (14, 9), (13, 8), (14, 7)), ((20, 6), (19, 6), (21, 6), (20, 7))]
    turns = [((20, 8), (19, 8), (21, 8), (20, 9)), ((14, 6), (13, 6), (15, 6), (14, 7))]
    for deck, pa, pb, foot in turns:
        b.put(deck[0], level[deck] + 5, deck[1], Blocks.WOOD)
        s.bare.add((deck[0] + 1000, deck[1]))
    tower = {(x, z) for x in (2, 3, 4) for z in (1, 2, 3)}
    for x, z in tower:                                  # the braced watchtower's floor, ten up (the model draws it)
        b.put(x, TOP + 10, z, Blocks.WOOD)
        s.bare.add((x + 1000, z))
    s.use_blocks(b)
    s.h = b.ground()
    s.road |= set(road) | {gate}
    for (x, z), lv in s.h.items():
        top = b.get((x, lv, z))
        s.surfaces[(x, z)] = {Blocks.GRASS: "grass", Blocks.STONE: "stone", Blocks.ROAD: "road"}.get(top, "grass")
    t = Tools(m, name, None, protect=set(road) | {gate} | {g[3] for g in turns} | span | ford)
    water = sorted(stream)
    solid(s, water)
    for x, z in water:
        t.hang("c_pc_water1", x, z)

    def at(model, x, z, lv, yaw=0):
        ground = s.h.get((x, z), 0)
        stem = "map_%s_at%d_%d" % (model, lv, ground)
        M.write_prop(os.path.join(S.PROPS, stem + ".tscn"), "res://scripts/explore/synty_prop.gd", stem.title().replace("_", ""),
                     [("kind", S.DECOR), ("footprint", M.vec_array([(0, 0)])),
                      ("pieces", json.dumps([["res://art/kit/props/map/%s.gltf" % model, {}, "", 0.0, (lv - ground) * M.STEP / M.KIT_SCALE, 0.0, 0]])),
                      ("piece_scale", repr(M.KIT_SCALE))])
        s.props.append(("res://scenes/explore/props/%s.tscn" % stem, (x, z), yaw, "%s%d" % (stem.title().replace("_", ""), len(s.props))))
    # the outpost on the hill: a stake palisade round its southern rim (the arch's end and the gate left open), the gatehouse, the tower,
    # the hall, the yard's stores; the forward lookout on the spur, reached over the arch
    top_cells = {c for c, lv in level.items() if lv == TOP and (c[1] <= 4 or (c[0] <= 13 and c[1] <= 9))}
    walls = {}
    for (x, z) in sorted(top_cells):
        outs = [(dx, dz) for dx, dz in N4 if (x + dx, z + dz) in level and (x + dx, z + dz) not in top_cells]
        if outs and not (8 <= x <= 11 and z == 9) and (x, z) not in ((15, 4), (16, 4), (17, 4)) and z >= 1:
            walls[(x, z)] = 1 if outs[0][0] else 0
    legs = {(2, 1), (4, 1), (2, 3), (4, 3)}
    hall = {(x, z) for x in (8, 9, 10) for z in (1, 2)}
    look = {(x, z) for x in (9, 10, 11) for z in (16, 17, 18)}
    solid(s, sorted(set(walls) | legs | hall | {p for g in turns for p in (g[1], g[2])} | {(15, 4), (17, 4)}))
    for deck, pa, pb, foot in turns:
        s.ladders.append((foot, (deck[0] + 1000, deck[1])))
        s.taken.add(foot)
    s.ladders.append(((3, 4), (1003, 3)))
    s.taken.add((3, 4))
    for deck, pa, pb, foot in turns:
        at("c_hf_gatetower", deck[0], deck[1], level[deck], 1)
    at("c_cw_trestle", 3, 2, TOP)
    at("c_hf_hall", 9, 1, TOP)
    at("c_cw_gatehouse", 15, 3, TOP + 5)
    for (x, z), yaw in sorted(walls.items()):
        at("c_cw_stakes", x, z, TOP, yaw)
    at("c_cw_lookout", 10, 17, TOP)                     # the forward lookout on the spur: its parapet and roof over the spur's top
    for model, x, z, yaw in (("c_brazier", 6, 6, 0), ("c_brazier", 13, 2, 0), ("c_f_crates", 12, 1, 0), ("c_f_casks", 13, 1, 1), ("c_well", 6, 3, 0),
                             ("c_woodstack", 1, 6, 0), ("c_f_sacks", 18, 1, 0), ("c_brazier", 8, 15, 0)):
        if t.free((x, z)):
            t.stand(model, x, z, yaw)
    start = s.exits["S1"][1]
    reach_n = [len(s.reach(start))]

    def may_block(c):
        s.blocked.add(c)
        n = len(s.reach(start))
        s.blocked.discard(c)
        if n >= reach_n[0] - 1:
            reach_n[0] = n
            return True
        return False
    for (x, z), lv in sorted(s.h.items()):              # rock aprons and scree at the faces' feet
        if not t.free((x, z)) or (x, z) in span:
            continue
        face = any(s.h.get((x + dx, z + dz), 0) - lv >= 3 for dx, dz in N4)
        r = M.hsh(name, "dress", x, z) % 100
        if face and r < 35 and may_block((x, z)):
            solid(s, [(x, z)])
            t.hang("c_scarp_%s" % "abc"[r % 3], x, z)
        elif face and r < 60:
            t.hang("c_scree_%s" % "ab"[r % 2], x, z, r % 4)
            s.taken.add((x, z))
    for (x, z), lv in sorted(s.h.items()):
        if not t.free((x, z)) or (x, z) in span or (x, z) in stream:
            continue
        r = M.hsh(name, "green", x, z) % 100
        if lv <= 3 and r < 10 and may_block((x, z)):
            t.stand(("c_tree_broad", "c_tree_young", "c_tree_willow", "c_tree_tall")[r % 4], x, z)
        elif lv >= TOP and (x >= 18 or z == 0 or (x, z) in spur) and r < 30 and may_block((x, z)):
            t.tryput("pine", x, z)
        elif r < 22:
            t.tryput("wildflowers" if r % 2 else "flowers", x, z)
        elif lv <= 3 and r < 27 and may_block((x, z)):
            t.tryput("boulders", x, z)
    for x, z in sorted(stream):
        for dz in (-1, 1):
            c = (x, z + dz)
            if c not in stream and t.free(c) and M.hsh(name, "reed", *c) % 3 == 0:
                t.tryput("reeds_01", *c)
    scatter_cover(s, grass_share=0.14, stone_share=0.05)
    s.arena_c = (16, 12)
    m.finish(s.arena_c, arena_r=3, planting=False)


# --- Ruined hill: "The Switchback Stair" (watch_switchback_fort; designer's call, the owner's art block). The switchback is a built thing:
# a covered timber stairway zigzags up a stepped rock face in three flights, a roof over every step, a guard hut at each turn, from the
# stream at the foot to the jettied watch house on the summit with its bell. The ledges either side of each flight are where the fight is.

def build_stair_watch(name="watch_switchback_fort"):
    from blocks import Blocks
    m = Map(name, 23, "ruined_hill", "battle", "The Switchback Stair", "dusk")
    s = m.s
    exits(s, 11, 4)
    W, D = 23, 21
    BED, FOOT, TOP = 1, 2, 11
    b = Blocks()
    N4 = ((1, 0), (-1, 0), (0, 1), (0, -1))

    def column(x, z, top, skin=Blocks.GRASS, kind=Blocks.STONE):
        for layer in range(top + 1):
            b.put(x, layer, z, kind)
        b.put(x, top, z, skin)
    # the flights: the stair rises a level every other tile; each sits on a ledge two deep, the rock face above it to the next ledge
    def step(i):                                        # the level of the i-th tile along a flight from its start level
        return i // 2
    F1 = [(x, 15) for x in range(4, 18)]                # east, from the foot
    F2 = [(x, 11) for x in range(18, 3, -1)]            # west
    F3 = [(x, 7) for x in range(4, 16)]                 # east, to the summit
    stair = {}

    def lay(cells, lo, hi):                             # a flight climbing evenly from lo to hi along its cells
        n = len(cells) - 1
        for i, c in enumerate(cells):
            stair[c] = lo + int(round((hi - lo) * i / float(n)))
    lay(F1, 3, 5)
    turn1 = [(18, 15), (18, 14), (18, 13), (18, 12)]    # the first turn climbs north to the second flight (the hut beside it)
    lay(turn1, 5, 6)
    lay(F2, 6, 8)
    turn2 = [(3, 11), (3, 10), (3, 9), (3, 8)]
    lay(turn2, 8, 9)
    lay(F3, 9, TOP)
    stream = {(x, z) for x in range(W) for z in (17, 18)}
    bridge = {(4, 17), (4, 18)}
    stream -= bridge
    level = {}
    for x in range(W):
        for z in range(D):
            if z <= 5:
                lv = TOP                                # the summit
            elif z in (6, 7, 8):                        # the third ledge (its flight on row 7)
                lv = stair.get((min(max(x, 4), 15), 7), TOP)
            elif z in (9, 10, 11, 12):                 # the second ledge, the rock above it rising to the third
                lv = stair.get((min(max(x, 4), 18), 11), 6) if z >= 10 else stair.get((min(max(x, 4), 15), 7), 9) - 1
            elif z in (13, 14, 15, 16):                # the first ledge
                lv = stair.get((min(max(x, 4), 17), 15), 3) if z >= 14 else stair.get((min(max(x, 4), 18), 11), 6) - 1
            else:
                lv = FOOT
            level[(x, z)] = lv
    level.update(stair)
    for c in bridge:
        level[c] = FOOT
    level[(4, 16)] = FOOT + 1                            # from the bridge up to the first step
    for x in range(W):
        for z in range(D):
            c = (x, z)
            if c in stream:
                column(x, z, BED, Blocks.STONE)
            elif c in bridge:
                column(x, z, FOOT, Blocks.WOOD)
            else:
                lv = level[c]
                face = any(level.get((x + dx, z + dz), lv) - lv >= 2 for dx, dz in N4)
                skin = Blocks.WOOD if c in stair else (Blocks.STONE if face or M.hsh(name, "rk", x, z) % 5 == 0 else Blocks.GRASS)
                column(x, z, lv, skin)
    s.use_blocks(b)
    s.h = b.ground()
    s.road |= set(stair) | {(4, 16), (4, 19), (4, 20)}
    for (x, z), lv in s.h.items():
        top = b.get((x, lv, z))
        s.surfaces[(x, z)] = {Blocks.GRASS: "grass", Blocks.STONE: "stone", Blocks.WOOD: "dry"}.get(top, "grass")
    t = Tools(m, name, None, protect=set(stair) | bridge | {(4, 16), (4, 19), (4, 20)})
    water = sorted(stream)
    solid(s, water)
    for x, z in water:
        t.hang("c_pc_water1", x, z)

    def at(model, x, z, lv, yaw=0):
        ground = s.h.get((x, z), 0)
        stem = "map_%s_at%d_%d" % (model, lv, ground)
        M.write_prop(os.path.join(S.PROPS, stem + ".tscn"), "res://scripts/explore/synty_prop.gd", stem.title().replace("_", ""),
                     [("kind", S.DECOR), ("footprint", M.vec_array([(0, 0)])),
                      ("pieces", json.dumps([["res://art/kit/props/map/%s.gltf" % model, {}, "", 0.0, (lv - ground) * M.STEP / M.KIT_SCALE, 0.0, 0]])),
                      ("piece_scale", repr(M.KIT_SCALE))])
        s.props.append(("res://scenes/explore/props/%s.tscn" % stem, (x, z), yaw, "%s%d" % (stem.title().replace("_", ""), len(s.props))))
    for flight, yaw in ((F1, 0), (F2, 2), (F3, 0)):
        for c in flight:
            at("c_sw_flight", c[0], c[1], stair[c], yaw)
    for c in turn1 + turn2:
        at("c_sw_flight", c[0], c[1], stair[c], 1 if c in turn1 else 1)
    for hx, hz in ((19, 12), (1, 8)):                   # the guard huts beside the turns
        if all(t.free((hx + dx, hz + dz)) for dx in (0, 1) for dz in (0, 1)):
            solid(s, [(hx + dx, hz + dz) for dx in (0, 1) for dz in (0, 1)])
            at("c_sw_landing", hx, hz, level[(hx, hz)])
    house = {(x, z) for x in (16, 17, 18) for z in (1, 2, 3)}
    solid(s, sorted(house))
    at("c_sw_watchhouse", 17, 2, TOP)
    for model, x, z, yaw in (("c_brazier", 14, 4, 0), ("c_f_crates", 20, 1, 0), ("c_f_casks", 20, 3, 1), ("c_woodstack", 12, 1, 0), ("c_well", 8, 2, 0)):
        if t.free((x, z)):
            t.stand(model, x, z, yaw)
    start = s.exits["S1"][1]
    reach_n = [len(s.reach(start))]

    def may_block(c):
        s.blocked.add(c)
        n = len(s.reach(start))
        s.blocked.discard(c)
        if n >= reach_n[0] - 1:
            reach_n[0] = n
            return True
        return False
    for (x, z), lv in sorted(s.h.items()):
        if not t.free((x, z)):
            continue
        face = any(s.h.get((x + dx, z + dz), 0) - lv >= 2 for dx, dz in N4)
        r = M.hsh(name, "dress", x, z) % 100
        if face and r < 30 and may_block((x, z)):
            solid(s, [(x, z)])
            t.hang("c_scarp_%s" % "abc"[r % 3], x, z)
        elif face and r < 50:
            t.hang("c_scree_%s" % "ab"[r % 2], x, z, r % 4)
            s.taken.add((x, z))
    for (x, z), lv in sorted(s.h.items()):
        if not t.free((x, z)) or (x, z) in stream:
            continue
        r = M.hsh(name, "green", x, z) % 100
        if z >= 17 and r < 12 and may_block((x, z)):
            t.stand(("c_tree_broad", "c_tree_young", "c_tree_willow")[r % 3], x, z)
        elif (x <= 1 or x >= 20 or z <= 0) and r < 35 and may_block((x, z)):
            t.tryput("pine", x, z)
        elif r < 22:
            t.tryput("wildflowers" if r % 2 else "flowers", x, z)
        elif r < 26 and may_block((x, z)):
            t.tryput("boulders", x, z)
    for x, z in sorted(stream):
        for dz in (-1, 1):
            c = (x, z + dz)
            if c not in stream and t.free(c) and M.hsh(name, "reed", *c) % 3 == 0:
                t.tryput("reeds_01", *c)
    scatter_cover(s, grass_share=0.14, stone_share=0.05)
    s.arena_c = (11, 13)
    m.finish(s.arena_c, arena_r=3, planting=False)


# --- Ruined hill: "The Falls Watch" (watch_switchback_fort; owner: a variation of the Crag Watchpost, two ideas merged: the waterfall watch
# and the gorge gate). An escarpment crosses the map; the river comes down a gorge from the north and drops over it in two falls either side
# of a rock at the lip, where the stone tower stands in the falling water. Its lookout's covered gallery spans the plunge pool to the timber
# trestle tower on the lower east bank. The palisade camp holds the upper west terrace, a road ramping up the escarpment to its gate; below
# the pool the river runs on in rapids, stepping stones across them.

def build_falls_watch(name="watch_switchback_fort"):
    from blocks import Blocks
    m = Map(name, 23, "ruined_hill", "battle", "The Falls Watch", "dusk")
    s = m.s
    exits(s, 3, 4)
    W, D = 23, 21
    BED, SHORE, LOW, BEDU, ROCK, UP, LOOK = 1, 2, 3, 6, 7, 8, 13
    b = Blocks()
    N4 = ((1, 0), (-1, 0), (0, 1), (0, -1))

    def column(x, z, top, skin=Blocks.GRASS, kind=Blocks.STONE):
        for layer in range(top + 1):
            b.put(x, layer, z, kind)
        b.put(x, top, z, skin)
    rock = {(x, z) for x in (10, 11, 12) for z in (7, 8, 9)}
    upper_river = {(x, z) for x in range(8, 15) for z in range(0, 9)} - rock
    pool = {(x, z) for x in range(6, 17) for z in range(9, 14)} - rock
    lower_river = {(x, z) for x in range(9, 13) for z in range(14, D)}
    stones = {(x, 16) for x in range(9, 13)}
    lower_river -= stones
    ramp = {(x, z): 8 - (z - 8) for x in (2, 3) for z in range(9, 13)}     # up the escarpment to the camp's gate: 7, 6, 5, 4
    level = {}
    for x in range(W):
        for z in range(D):
            c = (x, z)
            if c in rock:
                lv = ROCK
            elif c in upper_river:
                lv = BEDU
            elif c in pool or c in lower_river:
                lv = BED
            elif c in stones:
                lv = SHORE
            elif c in ramp:
                lv = ramp[c]
            elif z <= 8 and (x <= 7 or 15 <= x <= 16):
                lv = UP                                 # the upper terraces either side of the gorge
            else:
                near = any((x + dx, z + dz) in pool or (x + dx, z + dz) in lower_river for dx, dz in N4)
                lv = SHORE if near else LOW             # the lower banks, a gravel strand at the water
            level[c] = lv
    road = set(ramp) | {(x, z) for x in (2, 3) for z in range(13, 21) if x == 4 - 1} | {(4, z) for z in range(13, 21)} | {(x, 13) for x in (3, 4)}
    road |= {(x, 16) for x in range(5, 18)} - lower_river
    for x in range(W):
        for z in range(D):
            c = (x, z)
            lv = level[c]
            face = any(level.get((x + dx, z + dz), lv) - lv >= 2 for dx, dz in N4)
            if c in upper_river or c in pool or c in lower_river:
                skin = Blocks.STONE
            elif c in road:
                skin = Blocks.ROAD
            elif c in rock or face or lv == SHORE:
                skin = Blocks.STONE
            else:
                skin = Blocks.GRASS
            column(x, z, lv, skin)
    # the stone tower's lookout floor and the gallery to the trestle tower; the trestle tower's floor; the models draw them
    for x, z in rock:
        b.put(x, LOOK, z, Blocks.WOOD)
        s.bare.add((x + 1000, z))
    gallery = [(x, 8) for x in range(13, 18)]
    for x, z in gallery:
        b.put(x, LOOK, z, Blocks.WOOD)
    trestle = {(x, z) for x in (18, 19, 20) for z in (7, 8, 9)}
    legs = {(18, 7), (20, 7), (18, 9), (20, 9)}
    for x, z in trestle:
        b.put(x, LOOK, z, Blocks.WOOD)
        s.bare.add((x + 1000, z))
    s.use_blocks(b)
    s.h = b.ground()
    s.road |= road
    for (x, z), lv in s.h.items():
        top = b.get((x, lv, z))
        s.surfaces[(x, z)] = {Blocks.GRASS: "grass", Blocks.STONE: "stone", Blocks.ROAD: "road"}.get(top, "grass")
    t = Tools(m, name, None, protect=road | stones)
    for cells, model in ((upper_river, "c_cw_water6"), (pool | lower_river, "c_pc_water1")):
        solid(s, sorted(cells))
        for x, z in sorted(cells):
            t.hang(model, x, z)
    solid(s, sorted(rock | legs))
    s.ladders.append(((19, 10), (1019, 9)))            # the trestle tower's ladder, from the east bank
    s.taken.add((19, 10))

    def at(model, x, z, lv, yaw=0):
        ground = s.h.get((x, z), 0)
        stem = "map_%s_at%d_%d" % (model, lv, ground)
        M.write_prop(os.path.join(S.PROPS, stem + ".tscn"), "res://scripts/explore/synty_prop.gd", stem.title().replace("_", ""),
                     [("kind", S.DECOR), ("footprint", M.vec_array([(0, 0)])),
                      ("pieces", json.dumps([["res://art/kit/props/map/%s.gltf" % model, {}, "", 0.0, (lv - ground) * M.STEP / M.KIT_SCALE, 0.0, 0]])),
                      ("piece_scale", repr(M.KIT_SCALE))])
        s.props.append(("res://scenes/explore/props/%s.tscn" % stem, (x, z), yaw, "%s%d" % (stem.title().replace("_", ""), len(s.props))))
    for ax in (9, 14):                                  # the two falls, either side of the rock, into the pool
        t.hang("c_cw_falls", ax, 9, 3)
    at("c_cw_stone", 11, 8, ROCK)
    at("c_cw_lookout", 11, 8, LOOK)
    for x, z in gallery:
        at("c_cw_gallery", x, z, LOOK)
    at("c_cw_trestle", 19, 8, LOW)
    for x, z in ((10, 15), (11, 18), (12, 14), (9, 19), (10, 20)):
        if (x, z) in lower_river:
            t.hang("c_rapids", x, z, (x + z) % 4)
    # the palisade camp on the upper west terrace: stakes round its rim, the gate at the ramp, the hall, the yard
    camp = {(x, z) for x in range(0, 8) for z in range(0, 9)}
    walls = {}
    for (x, z) in sorted(camp):
        outs = [(dx, dz) for dx, dz in N4 if (x + dx, z + dz) in level and (x + dx, z + dz) not in camp]
        if outs and not (x in (2, 3) and z == 8) and (x, z) not in s.reserved and z >= 1:
            walls[(x, z)] = 1 if outs[0][0] else 0
    solid(s, sorted(walls))
    for (x, z), yaw in sorted(walls.items()):
        at("c_cw_stakes", x, z, UP, yaw)
    at("c_cw_gatehouse", 2, 7, UP + 5, 1)
    solid(s, [(x, z) for x in (3, 4, 5) for z in (3, 4)])
    at("c_hf_hall", 4, 3, UP)
    for model, x, z, yaw in (("c_brazier", 1, 6, 0), ("c_brazier", 6, 6, 0), ("c_f_crates", 6, 1, 0), ("c_f_casks", 5, 1, 1), ("c_well", 1, 3, 0),
                             ("c_woodstack", 6, 4, 0), ("c_brazier", 16, 2, 0), ("c_f_sacks", 15, 1, 0)):
        if t.free((x, z)):
            t.stand(model, x, z, yaw)
    start = s.exits["S1"][1]
    reach_n = [len(s.reach(start))]

    def may_block(c):
        s.blocked.add(c)
        n = len(s.reach(start))
        s.blocked.discard(c)
        if n >= reach_n[0] - 1:
            reach_n[0] = n
            return True
        return False
    for (x, z), lv in sorted(s.h.items()):
        if not t.free((x, z)) or (x, z) in camp:
            continue
        face = any(s.h.get((x + dx, z + dz), 0) - lv >= 3 for dx, dz in N4)
        r = M.hsh(name, "dress", x, z) % 100
        if face and r < 35 and may_block((x, z)):
            solid(s, [(x, z)])
            t.hang("c_scarp_%s" % "abc"[r % 3], x, z)
        elif face and r < 60:
            t.hang("c_scree_%s" % "ab"[r % 2], x, z, r % 4)
            s.taken.add((x, z))
    for (x, z), lv in sorted(s.h.items()):
        if not t.free((x, z)):
            continue
        r = M.hsh(name, "green", x, z) % 100
        if lv == LOW and r < 10 and may_block((x, z)):
            t.stand(("c_tree_broad", "c_tree_young", "c_tree_willow", "c_tree_tall")[r % 4], x, z)
        elif lv == UP and (x, z) not in camp and r < 35 and may_block((x, z)):
            t.tryput("pine", x, z)
        elif lv == SHORE and r < 30:
            t.tryput("reeds_01", x, z)
        elif r < 22:
            t.tryput("wildflowers" if r % 2 else "flowers", x, z)
        elif lv == LOW and r < 27 and may_block((x, z)):
            t.tryput("boulders", x, z)
    scatter_cover(s, grass_share=0.14, stone_share=0.05)
    solid(s, sorted(c for c in ((x, z) for x in (15, 16) for z in range(0, 9)) if c not in s.blocked))   # the gorge's east wall: rock, not stood on
    s.arena_c = (5, 16)
    m.finish(s.arena_c, arena_r=3, planting=False)


# --- Ruined hill: "The Four Towers Outpost" (watch_switchback_fort; owner: the watch scenes are about the outpost and its towers). A big
# palisaded outpost fills the map on a low mound: a braced timber watchtower in each corner, covered galleries high along the north and
# west walls joining three of them, the gatehouse on the south, a postern on the north; the hall and the yard inside; outside, a staked
# ditch, spiked barricades on the approach and woods.

def build_four_towers(name="watch_switchback_fort"):
    from blocks import Blocks
    m = Map(name, 23, "ruined_hill", "battle", "The Four Towers Outpost", "dusk")
    s = m.s
    exits(s, 11, 11)
    W, D = 23, 21
    OUT, IN, LOOK = 3, 5, 15
    b = Blocks()
    N4 = ((1, 0), (-1, 0), (0, 1), (0, -1))

    def column(x, z, top, skin=Blocks.GRASS, kind=Blocks.STONE):
        for layer in range(top + 1):
            b.put(x, layer, z, kind)
        b.put(x, top, z, skin)
    X0, X1, Z0, Z1 = 5, 17, 3, 16                       # the outpost's yard; the land round it: ridge (north), ravine (east), clearing (west), meadow (south)
    yard = {(x, z) for x in range(X0, X1 + 1) for z in range(Z0, Z1 + 1)} - {(X0, Z0), (X1, Z0), (X0, Z1), (X1, Z1)}
    ditch = {(x, z) for x in range(1, 22) for z in range(0, 20)
             if (x, z) not in yard and any((x + dx, z + dz) in yard for dx in (-1, 0, 1) for dz in (-1, 0, 1))}
    gate, postern = {(11, Z1), (12, Z1)}, {(11, Z0)}
    approach = {(11, z) for z in range(Z1 + 1, 21)} | {(11, z) for z in range(0, Z0)}
    ditch -= approach
    level = {}
    for x in range(W):
        for z in range(D):
            c = (x, z)
            if c in yard:
                level[c] = IN
            elif c in ditch:
                level[c] = OUT - 1                      # the ditch round the mound
            elif c in approach:
                level[c] = OUT + (1 if z in (Z1 + 1, Z0 - 1) else 0)
            elif z <= 1 and x not in (10, 11, 12):
                level[c] = OUT + (5 if z == 0 else 3) + (1 if M.hsh(name, "rg", x, z) % 3 == 0 else 0)   # the ridge behind, in two steps
            elif x == 22:
                level[c] = OUT - 2                      # the ravine's floor, a brook in it
            elif x == 21:
                level[c] = OUT - 1
            else:
                roll = math.sin(x * 0.55 + 0.7) + math.cos(z * 0.5 + 0.3)       # the meadow rolls a level up and down
                level[c] = OUT + (1 if roll > 0.9 else 0) - (1 if roll < -1.1 else 0)
    for x in range(W):
        for z in range(D):
            c = (x, z)
            lv = level[c]
            inner = c in yard and all((x + dx, z + dz) in yard for dx, dz in N4)
            rocky = c not in yard and any(level.get((x + dx, z + dz), lv) - lv >= 2 for dx, dz in N4) or (z == 0 and lv > OUT + 2)
            skin = Blocks.ROAD if c in approach or c in gate or c in postern else (Blocks.DRY if inner and M.hsh(name, "yd", x, z) % 4 else
                                                                                   (Blocks.STONE if rocky else Blocks.GRASS))
            column(x, z, lv, skin)
    # the corner towers (their floors ten up, the model draws legs and floors) and the galleries along the north and west walls between them
    towers = [(X0 + 2, Z0 + 2), (X1 - 2, Z0 + 2), (X0 + 2, Z1 - 2), (X1 - 2, Z1 - 2)]
    floors = {(cx + dx, cz + dz) for cx, cz in towers for dx in (-1, 0, 1) for dz in (-1, 0, 1)}
    legs = {(cx + dx, cz + dz) for cx, cz in towers for dx in (-1, 1) for dz in (-1, 1)}
    north = [(x, Z0 + 2) for x in range(X0 + 4, X1 - 3)]
    west = [(X0 + 2, z) for z in range(Z0 + 4, Z1 - 3)]
    for x, z in floors:
        b.put(x, LOOK, z, Blocks.WOOD)
        s.bare.add((x + 1000, z))
    for x, z in north + west:
        b.put(x, LOOK, z, Blocks.WOOD)
    s.use_blocks(b)
    s.h = b.ground()
    s.road |= approach | gate | postern
    for (x, z), lv in s.h.items():
        top = b.get((x, lv, z))
        s.surfaces[(x, z)] = {Blocks.GRASS: "grass", Blocks.DRY: "dry", Blocks.ROAD: "road", Blocks.STONE: "stone"}.get(top, "grass")
    t = Tools(m, name, None, protect=approach | gate | postern)
    walls = {}
    for (x, z) in sorted(yard):
        outs = [(dx, dz) for dx, dz in N4 if (x + dx, z + dz) not in yard]
        if outs and (x, z) not in gate and (x, z) not in postern:
            walls[(x, z)] = 1 if outs[0][0] else 0
    HZ = (Z0 + Z1) // 2
    hall = {(x, z) for x in (10, 11, 12) for z in (HZ, HZ + 1)}
    solid(s, sorted(set(walls) | legs | hall | {(13, Z1)}))
    for i, (cx, cz) in enumerate(towers):              # each tower's ladder from the yard, beside its legs
        foot, deck = ((cx + 2, cz + 2), (cx + 1, cz + 1)) if i == 0 else (((cx, cz + 2), (cx, cz + 1)) if i == 1 else ((cx, cz - 2), (cx, cz - 1)))
        s.ladders.append((foot, (deck[0] + 1000, deck[1])))
        s.taken.add(foot)

    def at(model, x, z, lv, yaw=0):
        ground = s.h.get((x, z), 0)
        stem = "map_%s_at%d_%d" % (model, lv, ground)
        M.write_prop(os.path.join(S.PROPS, stem + ".tscn"), "res://scripts/explore/synty_prop.gd", stem.title().replace("_", ""),
                     [("kind", S.DECOR), ("footprint", M.vec_array([(0, 0)])),
                      ("pieces", json.dumps([["res://art/kit/props/map/%s.gltf" % model, {}, "", 0.0, (lv - ground) * M.STEP / M.KIT_SCALE, 0.0, 0]])),
                      ("piece_scale", repr(M.KIT_SCALE))])
        s.props.append(("res://scenes/explore/props/%s.tscn" % stem, (x, z), yaw, "%s%d" % (stem.title().replace("_", ""), len(s.props))))
    for cx, cz in towers:
        at("c_cw_trestle", cx, cz, IN)
    for x, z in north:
        at("c_cw_gallery", x, z, LOOK)
    for x, z in west:
        at("c_cw_gallery", x, z, LOOK, 1)
    for (x, z), yaw in sorted(walls.items()):
        at("c_cw_stakes", x, z, IN, yaw)
    at("c_cw_gatehouse", 11, Z1 - 1, IN + 5, 1)
    at("c_hf_hall", 11, HZ, IN)
    for x, z in sorted(ditch):
        if M.hsh(name, "dt", x, z) % 2 == 0 and t.free((x, z)):
            at("c_cw_ditchstakes", x, z, OUT - 1, 0 if z in (Z0 - 1, Z1 + 1) else 1)
    for x, z in ((10, 19), (12, 19), (10, 2)):
        if t.free((x, z)):
            solid(s, [(x, z)])
            at("c_cw_chevfrise", x, z, level[(x, z)], 1)
    for model, x, z, yaw in (("c_brazier", 9, 12, 0), ("c_brazier", 14, 12, 0), ("c_f_crates", 14, 6, 0), ("c_f_casks", 14, 7, 1), ("c_well", 9, 6, 0),
                             ("c_woodstack", 15, 10, 0), ("c_f_sacks", 15, 11, 0), ("c_f_anvil", 8, 11, 1)):
        if t.free((x, z)):
            t.stand(model, x, z, yaw)
    start = s.exits["S1"][1]
    reach_n = [len(s.reach(start))]

    def may_block(c):
        s.blocked.add(c)
        n = len(s.reach(start))
        s.blocked.discard(c)
        if n >= reach_n[0] - 1:
            reach_n[0] = n
            return True
        return False
    brook = sorted((22, z) for z in range(1, D))         # the brook in the ravine
    solid(s, brook)
    for x, z in brook:
        t.hang("c_pc_water1", x, z)
    # the woodcutters' clearing in the west: stumps, felled logs, a stack; a wayside shrine on the south road; crags on the ridge
    for model, x, z, yaw in (("c_stump", 1, 6, 0), ("c_stump", 0, 9, 1), ("c_stump", 2, 12, 0), ("c_stump", 0, 14, 2), ("c_log", 1, 10, 1),
                             ("c_woodstack", 0, 4, 0), ("c_stump", 1, 17, 1), ("c_log", 2, 19, 0), ("c_shrine", 13, 19, 2), ("c_grave", 14, 20, 0),
                             ("c_stump", 3, 8, 0), ("c_stump", 2, 15, 3), ("c_log", 3, 13, 1), ("c_woodstack", 2, 5, 1),
                             ("c_crag_a", 3, 1, 0), ("c_crag_b", 8, 1, 1), ("c_crag_a", 15, 1, 2), ("c_crag_b", 19, 1, 3), ("c_boulder_big", 7, 19, 0),
                             ("c_boulder_a", 16, 18, 1), ("c_boulder_b", 19, 19, 0)):
        if not t.free((x, z)) or not may_block((x, z)):
            continue
        if model.startswith("c_crag"):
            solid(s, [(x, z)])
            t.hang(model, x, z)
        else:
            t.stand(model, x, z, yaw)
    for (x, z), lv in sorted(s.h.items()):              # woods round the outpost, its yard kept clear
        if not t.free((x, z)) or (x, z) in yard:
            continue
        r = M.hsh(name, "green", x, z) % 100
        if (z <= 1 or x >= 18 or x <= 1) and r < 50 and may_block((x, z)):
            t.tryput("pine", x, z)
        elif z >= 17 and r < 9 and may_block((x, z)):
            t.stand(("c_tree_broad", "c_tree_young", "c_tree_tall")[r % 3], x, z)
        elif r < 25:
            t.tryput("wildflowers" if r % 2 else "flowers", x, z)
    for (x, z), lv in sorted(s.h.items()):
        if t.free((x, z)) and (x, z) in yard and M.hsh(name, "yf", x, z) % 9 == 0:
            t.tryput("flowers", x, z)
    scatter_cover(s, grass_share=0.12, stone_share=0.05)
    solid(s, sorted(c for c in ((x, z) for x in range(W) for z in (0, 1) if x not in (10, 11, 12)) if c not in s.blocked))   # the ridge: rock
    s.arena_c = (11, 12)
    m.finish(s.arena_c, arena_r=3, planting=False)


# --- Ruined hill: "The Outcrop Outpost" (outpost_2, was watch_switchback_fort; owner: the land shapes the outpost, the towers low). The outpost is fitted to
# a rocky hilltop: an upper yard and a lower yard a level apart joined by stone steps; three rock knobs on its rim, a short braced tower on
# each (the rock gives the height); no wall on the west, where the hill falls as a cliff, but a plank lookout deck out over the drop; the
# palisade elsewhere follows the hill's edge; the road ramps up the south slope to the gate in the lower yard, a path goes down the north.

def build_outcrop_outpost(name="outpost_2"):
    from blocks import Blocks
    m = Map(name, 23, "ruined_hill", "battle", "The Outcrop Outpost", "dusk")
    s = m.s
    exits(s, 11, 15)
    W, D = 23, 21
    LOW, YARD_LO, YARD_HI = 3, 5, 7
    b = Blocks()
    N4 = ((1, 0), (-1, 0), (0, 1), (0, -1))

    def column(x, z, top, skin=Blocks.GRASS, kind=Blocks.STONE):
        for layer in range(top + 1):
            b.put(x, layer, z, kind)
        b.put(x, top, z, skin)
    upper = {(x, z) for x in range(5, 18) for z in range(2, 9)} - {(17, 8)}
    lower = {(x, z) for x in range(7, 19) for z in range(9, 15)} - {(18, 9), (7, 14)}
    knobs = {"nw": {(5, 2), (6, 2), (5, 3), (6, 3)}, "ne": {(16, 2), (17, 2), (16, 3), (17, 3)}, "se": {(17, 10), (18, 10), (17, 11), (18, 11)}}   # up the east edge, clear of the gate tower
    knob_top = {"nw": YARD_HI + 2, "ne": YARD_HI + 2, "se": YARD_LO + 2}
    steps = {(11, 9): 6, (12, 9): 6}
    deck = {(x, z) for x in (3, 4) for z in range(4, 8)}  # the lookout deck out over the west cliff, at the upper yard's level
    road = {(15, z): (LOW if z >= 17 else (4 if z == 16 else 5)) for z in range(15, 21)}
    path = {(11, 1): 6, (11, 0): 5}
    level = {}
    for x in range(W):
        for z in range(D):
            c = (x, z)
            if c in upper:
                lv = YARD_HI
            elif c in lower or c in steps:
                lv = YARD_LO
            elif x <= 4 or (x <= 6 and z >= 9):
                lv = 2                                  # under the west cliff
            elif z <= 1:
                lv = 6 - z if 9 <= x <= 13 else 5 + (1 if M.hsh(name, "n", x, z) % 2 else 0)   # the hill's north shoulder
            elif x >= 19:
                lv = LOW + (1 if z <= 8 else 0)         # the east slope
            else:
                lv = LOW                                # the south meadow
            level[c] = lv
    for k, cells in knobs.items():
        for c in cells:
            level[c] = knob_top[k]
    level.update(steps)
    level.update(road)
    level.update(path)
    for x in range(W):
        for z in range(D):
            c = (x, z)
            lv = level[c]
            face = any(level.get((x + dx, z + dz), lv) - lv >= 2 for dx, dz in N4)
            rocky = any(c in v for v in knobs.values()) or face
            track = (c in lower and (x == 15 or z == 10 and 11 <= x <= 15 or x in (11, 12) and z <= 10)) or (c in upper and (x in (11, 12) and z >= 6 or z == 6 and 7 <= x <= 15 or x == 11 and z <= 3))
            worn = track or ((c in upper or c in lower) and any((x + dx, z + dz) in (upper | lower) and M.hsh(name, "tr", x + dx, z + dz) % 7 == 0 for dx, dz in N4) and M.hsh(name, "yd", x, z) % 3 == 0)
            skin = Blocks.ROAD if c in road or c in path or c in steps else (Blocks.STONE if rocky else (Blocks.DRY if worn else Blocks.GRASS))
            column(x, z, lv, skin)
    for x, z in deck:                                   # the deck: planks on the cliff's edge level, the drop beneath
        b.put(x, YARD_HI, z, Blocks.WOOD)
    floors = {}
    for k, cells in knobs.items():                      # each tower's floor four over its knob (the model draws it; its cubes hidden)
        for x, z in cells:
            b.put(x, knob_top[k] + 4, z, Blocks.WOOD)
            s.bare.add((x + 1000, z))
    s.use_blocks(b)
    s.h = b.ground()
    s.road |= set(road) | set(path) | set(steps)
    for (x, z), lv in s.h.items():
        top = b.get((x, lv, z))
        s.surfaces[(x, z)] = {Blocks.GRASS: "grass", Blocks.DRY: "dry", Blocks.ROAD: "road", Blocks.STONE: "stone"}.get(top, "grass")
    t = Tools(m, name, None, protect=set(road) | set(path) | set(steps) | deck)
    gate, postern = (15, 14), (11, 2)
    yard = upper | lower
    walls = {}
    for (x, z) in sorted(yard):
        outs = [(dx, dz) for dx, dz in N4 if (x + dx, z + dz) not in yard and (x + dx, z + dz) not in deck]
        if not outs or (x, z) in (gate, postern) or any((x, z) in v for v in knobs.values()):
            continue
        if x == 5 and 4 <= z <= 7:
            continue                                    # the cliff side's opening onto the deck
        walls[(x, z)] = 1 if outs[0][0] else 0
    solid(s, sorted(set(walls) | {c for v in knobs.values() for c in v}))
    ladders = {"nw": ((7, 3), (1006, 3)), "ne": ((15, 3), (1016, 3)), "se": ((16, 11), (1017, 11))}
    for foot, deckc in ladders.values():
        s.ladders.append((foot, deckc))
        s.taken.add(foot)

    def at(model, x, z, lv, yaw=0):
        ground = s.h.get((x, z), 0)
        stem = "map_%s_at%d_%d" % (model, lv, ground)
        M.write_prop(os.path.join(S.PROPS, stem + ".tscn"), "res://scripts/explore/synty_prop.gd", stem.title().replace("_", ""),
                     [("kind", S.DECOR), ("footprint", M.vec_array([(0, 0)])),
                      ("pieces", json.dumps([["res://art/kit/props/map/%s.gltf" % model, {}, "", 0.0, (lv - ground) * M.STEP / M.KIT_SCALE, 0.0, 0]])),
                      ("piece_scale", repr(M.KIT_SCALE))])
        s.props.append(("res://scenes/explore/props/%s.tscn" % stem, (x, z), yaw, "%s%d" % (stem.title().replace("_", ""), len(s.props))))
    for k, cells in knobs.items():
        ax, az = min(cells)
        at("c_op_tower", ax, az, knob_top[k])
    for (x, z), yaw in sorted(walls.items()):
        at("c_cw_stakes", x, z, level[(x, z)], yaw)
    for x, z in ((3, 4), (3, 5), (3, 6), (3, 7)):       # the deck's rail along its outer edge
        at("c_cw_stakes", x, z, YARD_HI, 1)
    at("c_hf_gatetower", 15, 14, YARD_LO)
    solid(s, [(14, 14), (16, 14)])
    solid(s, [(x, z) for x in (9, 10, 11) for z in (4, 5)])
    at("c_hf_hall", 10, 4, YARD_HI)
    for model, x, z, yaw in (("c_brazier", 13, 4, 0), ("c_brazier", 9, 12, 0), ("c_f_crates", 16, 10, 0), ("c_f_casks", 17, 10, 1), ("c_well", 13, 11, 0),
                             ("c_woodstack", 8, 10, 0), ("c_cart", 10, 13, 1), ("c_f_sacks", 14, 6, 0), ("c_f_anvil", 7, 6, 1)):
        if t.free((x, z)):
            t.stand(model, x, z, yaw)
    start = s.exits["S1"][1]
    reach_n = [len(s.reach(start))]

    def may_block(c):
        s.blocked.add(c)
        n = len(s.reach(start))
        s.blocked.discard(c)
        if n >= reach_n[0] - 1:
            reach_n[0] = n
            return True
        return False
    for (x, z), lv in sorted(s.h.items()):              # rock aprons at the cliff's foot, scree
        if not t.free((x, z)) or (x, z) in yard:
            continue
        face = any(s.h.get((x + dx, z + dz), 0) - lv >= 3 for dx, dz in N4)
        r = M.hsh(name, "dress", x, z) % 100
        if face and r < 40 and may_block((x, z)):
            solid(s, [(x, z)])
            t.hang("c_scarp_%s" % "abc"[r % 3], x, z)
        elif face and r < 65:
            t.hang("c_scree_%s" % "ab"[r % 2], x, z, r % 4)
            s.taken.add((x, z))
    for model, x, z, yaw in (("c_tree_young", 1, 10, 0), ("c_tree_broad", 2, 13, 1), ("c_tree_young", 1, 16, 1), ("c_tree_tall", 3, 18, 0),
                             ("c_shrine", 13, 18, 2), ("c_boulder_big", 8, 18, 0), ("c_boulder_a", 20, 17, 1)):
        if t.free((x, z)) and may_block((x, z)):
            t.stand(model, x, z, yaw)
    for (x, z), lv in sorted(s.h.items()):
        if not t.free((x, z)) or (x, z) in yard:
            continue
        r = M.hsh(name, "green", x, z) % 100
        clump = math.sin(x * 0.7 + 1.3) + math.cos(z * 0.6 + 0.4) > 0.3   # the woods grow in clumps, clearings between
        if (z <= 1 or x >= 19) and clump and r < 45 and may_block((x, z)):
            if r % 4 == 0:
                t.stand(("c_tree_broad", "c_tree_tall")[r % 2], x, z)
            else:
                t.tryput("pine", x, z)
        elif z >= 18 and clump and r < 14 and may_block((x, z)):
            t.stand(("c_tree_broad", "c_tree_young", "c_tree_tall")[r % 3], x, z)
        elif x <= 4 and r < 8 and may_block((x, z)):
            t.stand("c_tree_young", x, z)
        elif r < 24:
            t.tryput("wildflowers" if r % 2 else "flowers", x, z)
    # polish: stilts under the cliff deck, moss down the cliff and the knobs' faces, more life in the yards
    for z in range(4, 8):
        at("c_op_stilts", 3, z, 2)
    SIDES = (((0, -1), 0), ((-1, 0), 1), ((0, 1), 2), ((1, 0), 3))
    for (x, z), lv in sorted(s.h.items()):
        if (x, z) in yard or (x, z) in deck:
            continue
        for (dx, dz), yaw in SIDES:
            n = (x + dx, z + dz)
            top = level.get(n, 0)
            if top - lv >= 3 and M.hsh(name, "moss", x, z, yaw) % 2 == 0:
                at("c_wf_wallmoss", x, z, top, yaw)
                break
    for model, x, z, yaw in (("c_brazier", 16, 7, 0), ("c_brazier", 10, 3, 0), ("c_f_crates", 8, 4, 0), ("c_f_casks", 8, 5, 1), ("c_f_sacks", 7, 4, 0),
                             ("c_woodstack", 12, 13, 1), ("c_f_sacks", 17, 13, 0), ("c_brazier", 13, 13, 0), ("c_f_crates", 17, 12, 1), ("c_well", 9, 11, 0),
                             ("c_f_anvil", 14, 9, 1), ("c_woodstack", 13, 9, 0), ("c_cart", 9, 13, 1), ("c_f_casks", 14, 5, 0), ("c_f_crates", 15, 5, 1)):
        if t.free((x, z)) and may_block((x, z)):
            t.stand(model, x, z, yaw)
    scatter_cover(s, grass_share=0.12, stone_share=0.05)
    s.arena_c = (12, 11)
    m.finish(s.arena_c, arena_r=3, planting=False)


if __name__ == "__main__":
    which = sys.argv[1:] or ["abbey"]
    S.write_kit_props()
    for w in which:
        {"abbey": build_abbey, "fort": build_fort, "gorge": build_gorge, "orchard": build_orchard, "abbey2": blockout_abbey, "abbey3": build_abbey_blocks, "cliffside": build_cliffside, "forest2": forest_2, "climb": build_climb_blocks, "quarry": build_quarry_blocks, "mill": build_mill_blocks, "quarry2": build_great_quarry, "windmill": build_windmill, "falls": build_falls_cave, "spires": build_spire_falls, "watchpost": build_crag_watchpost, "switchback": build_switchback_v2, "fortress": build_switchback_fortress, "cliffroad": build_cliff_switchback, "swatch": build_switchback_watch, "archwatch": build_arch_watch, "stair": build_stair_watch, "fallswatch": build_falls_watch, "fourtowers": build_four_towers, "outcrop": build_outcrop_outpost}[w]()
