#!/usr/bin/env python3
"""Generated fight rooms (docs/decisions/exploration/2026-11-28-scene-automation.md). A room is a **focal object** (the
Fallen Giant) on a **primary landscape** (a mountainside, a river in flood): each pairing is a hand-made skeleton, and a
seed chooses the dressing. Writes scenes/explore/showcase/<name>.tscn (hand-edited files are never overwritten).
Run from the project root: python tools/scenes/generate.py
Rules a skeleton follows: docs/exploration/set_dressing_rules.md section 16.
"""
import json
import os
import random

import showcase as S
from showcase import M, PROPS, DECOR, Land, Map, lay_land, scatter_cover, solid, write_structure_prop

W, D = 23, 21


class Kit:
    """The ways a hand-made model is put on a map."""

    def __init__(self, m):
        self.s = m.s

    def _add(self, stem, cell, yaw=0):
        self.s.props.append(("res://scenes/explore/props/%s.tscn" % stem, cell, yaw,
                             "%s%d" % (stem.title().replace("_", ""), len(self.s.props))))

    def hang(self, name, cell, yaw=0):
        """The model's zero is the ground of level 1, whatever it stands over."""
        level = self.s.h.get(cell, 0)
        write_structure_prop(name, level)
        self._add("map_%s_%d" % (name, level), cell, yaw)

    def at(self, name, cell, level):
        """The model's zero is the walking surface of `level` (a deck's piece)."""
        ground = self.s.h.get(cell, 0)
        stem = "map_%s_at%d_%d" % (name, level, ground)
        M.write_prop(os.path.join(PROPS, stem + ".tscn"), "res://scripts/explore/synty_prop.gd", stem.title().replace("_", ""),
                     [("kind", DECOR), ("footprint", M.vec_array([(0, 0)])),
                      ("pieces", json.dumps([["res://art/kit/props/map/%s.gltf" % name, {}, "", 0.0,
                                              (level - ground) * M.STEP / M.KIT_SCALE, 0.0, 0]])),
                      ("piece_scale", repr(M.KIT_SCALE))])
        self._add(stem, cell)

    def stand(self, name, cell, yaw=0):
        """The model's zero is its own tile's ground. Blocks the tile."""
        write_structure_prop(name, 1)
        solid(self.s, [cell])
        self._add("map_%s_1" % name, cell, yaw)

    def step(self, name, cell, level):
        """A climbing block: its tile becomes `level`, the model draws it."""
        s = self.s
        s.h[cell] = level
        s.bare.add(cell)
        s.taken.add(cell)
        s.road.discard(cell)
        s.surfaces.pop(cell, None)
        self.hang("%s%d" % (name, level), cell)

    def span(self, cells, level, piece):
        """A walkable deck at `level` over `cells`, each tile drawn by `piece(cell)`."""
        for c in cells:
            self.s.decks[c] = level
            self.s.bare.add((c[0] + 1000, c[1]))
            self.at(piece(c), c, level)


def free(s, c):
    return c in s.h and c not in s.taken and c not in s.reserved


def start(name, title, region, moods, rng):
    m = Map(name, W, region, "battle", title, rng.choice(moods))
    m.s.d = D
    m.s.h = {}
    return m


def ways(s, exits):
    s.exits = {side + "1": M.side_cells(s, side, k) for side, k in exits.items()}
    s.entries = {k: M.entry_cells(v, k[0]) for k, v in s.exits.items()}
    s.reserved = {c for k in s.exits for c in s.exits[k] + s.entries[k]}


def trail(s, *points):
    """A one-tile path through the points, painted on whatever height it crosses."""
    for (ax, az), (bx, bz) in zip(points, points[1:]):
        for x in range(min(ax, bx), max(ax, bx) + 1):
            for z in range(min(az, bz), max(az, bz) + 1):
                if (x, z) in s.h:
                    s.road.add((x, z))
                    s.surfaces.pop((x, z), None)


def put(m, kit, name, cell):
    """A model or one of the owner's families, only on a free tile."""
    s = m.s
    if not free(s, cell) or cell in s.road:
        return
    if name in ("pine", "boulders", "rubble", "reeds_01", "crate_stack", "direction_sign_01"):
        m.put(name, *cell)
    else:
        kit.stand(name, cell, M.hsh(s.name, "yaw", *cell) % 4)


def wood(m, kit, rng, cells, kinds, count, gap=3):
    """Trees and rocks strewn over `cells`, never closer than `gap`; only young growth in the front rows."""
    rng.shuffle(cells)
    planted = []
    for c in cells:
        if len(planted) >= count:
            break
        if not free(m.s, c) or c in m.s.road or any(abs(c[0] - p[0]) + abs(c[1] - p[1]) < gap for p in planted):
            continue
        put(m, kit, rng.choice(kinds if c[1] < D - 5 else ["c_tree_young", "boulders"]), c)
        planted.append(c)


def finish(m, climb, arena, seed_note, grass=0.16):
    s = m.s
    # ground under a low deck cannot be stood on in the game: no start marker or tree may go there
    for c, v in s.decks.items():
        if c in s.h and v - s.h[c] < 3:
            s.blocked.add(c)
            s.taken.add(c)
    m.check_floors([c for c in climb if c in s.h and c not in s.blocked])   # a tree may stand on a sampled spot
    scatter_cover(s, grass_share=grass, stone_share=grass / 3)
    s.arena_c = arena
    m.finish(arena, arena_r=3, planting=False)
    print("%s: %s" % (s.name, seed_note))


def ragged(rng, base, spread=1, n=W):
    """A boundary that wanders: `n` values drifting round `base`, never more than a step from the last."""
    out, v = [], base
    for _ in range(n):
        v = max(base - spread, min(base + spread, v + rng.choice([-1, 0, 0, 1])))
        out.append(v)
    return out


def patches(land, rng, cells, code, count, size=4):
    """Irregular patches of another surface (stone, dry earth) at each cell's own height."""
    cells = [c for c in cells if land.c.get(c, "w0")[0] in "gd"]
    for c in rng.sample(cells, min(count, len(cells))):
        x, z = c
        for _ in range(size):
            if land.c.get((x, z), "w0")[0] in "gd":
                land.put(code + land.c[(x, z)][1:], (x, z))
            x, z = x + rng.choice([-1, 0, 1]), z + rng.choice([-1, 0, 1])


def level(land, cells, h, code="g"):
    land.put(code + str(h), *cells)


def scree(m, kit, rng, cells, count):
    """Broken rock lying where it fell. Blocks its tile."""
    cells = [c for c in cells if free(m.s, c) and c not in m.s.road]
    for c in rng.sample(cells, min(count, len(cells))):
        kit.stand(rng.choice(["c_scree_a", "c_scree_b"]), c, rng.randrange(4))


def mountain_crossing(name, seed):
    """The mountain climbs behind and to the west, twice a tower high, and lets its river out in three drops into a
    ragged chasm. The giant fell from the high shelf across it. A thin rock bridge lower down is the long way round, and
    the chasm floor, down broken ledges and over the stream, is the third way."""
    rng = random.Random(seed)
    m = start(name, "The Mountain Crossing", "cliff_terraces", ["noon", "overcast", "dawn"], rng)
    s = m.s
    kit = Kit(m)
    land = Land(W, D)
    # the shelves: each edge wanders on its own, so no cliff runs straight
    west = [(10, ragged(rng, 2)), (9, ragged(rng, 4)), (8, ragged(rng, 7)), (7, ragged(rng, 11)), (6, ragged(rng, 14)), (5, [D] * W)]
    east = [(8, ragged(rng, 3)), (7, ragged(rng, 5)), (6, ragged(rng, 11)), (5, ragged(rng, 14)), (4, [D] * W)]
    for x in range(W):
        for z in range(D):
            h = next(h for h, edge in (west if x < 11 else east) if z <= edge[x])
            land.put("g%d" % h, (x, z))
    # the chasm: its two lips wander, it narrows where the tree crosses and opens toward the front
    left, right = ragged(rng, 8, 1, D), ragged(rng, 13, 1, D)
    for z in range(D):
        if z in (13, 14, 15, 16, 17):                    # straight only where the ledges step down
            left[z], right[z] = 8, 13
        if z in (8, 9, 10, 11):
            left[z], right[z] = 8, 13
        if z >= 17:
            left[z], right[z] = min(left[z], 7 + (z < 19)), max(right[z], 14 - (z < 19))
        land.rect("s1", left[z], z, right[z], z)
    # the stream down the middle of the floor, with stones to cross by
    mid = ragged(rng, 11, 1, D)
    for z in range(D):
        if z <= 5:
            land.rect("w0", 9, z, 13, z)
        elif z not in (7, 13):
            land.put("w0", (mid[z], z), (mid[z - 1], z))
    for z, x0, x1 in ((19, mid[19] - 1, mid[19] + 1), (20, mid[20] - 1, mid[20])):
        land.rect("w0", x0, z, x1, z)
    for c in ((8, 20), (9, 19), (13, 20), (12, 19), (8, 19), (13, 19)):
        if land.c.get(c, "w0")[0] != "w":
            land.put("s%d" % rng.choice([1, 2, 3]), c)
    # broken ledges down into the chasm from each side
    for z, h in ((16, 4), (15, 3), (14, 2)):
        land.put("s%d" % h, (left[z], z), (left[z] + 1, z) if h < 4 else (left[z], z))
    for z, h in ((16, 3), (15, 2)):
        land.put("s%d" % h, (right[z], z), (right[z] - 1, z))
    level(land, [(left[16] - 1, 16), (left[16] - 1, 17)], 5)
    level(land, [(right[16] + 1, 16), (right[16] + 1, 17)], 4)
    # where the tree is stepped on and off, and the old road in
    level(land, [(x, z) for x in (5, 6, 7) for z in (8, 11, 12)], 7)
    level(land, [(x, z) for x in (14, 15, 16) for z in (8, 11, 12)], 6)
    level(land, [(x, z) for x in range(0, 4) for z in (16, 17, 18)], 5)
    # the far side falls away
    for x in range(19, W):
        for z in range(15, D):
            if x - 18 + rng.choice([0, 1]) >= 3:
                land.put("g2" if x == 22 and z > 17 else "g3", (x, z))
    patches(land, rng, [(x, z) for x in range(W) for z in range(D) if abs(x - 11) <= 6], "s", 16)
    patches(land, rng, [(x, z) for x in range(W) for z in range(D)], "d", 10)
    lay_land(m, land)
    ways(s, {"W": 17, "S": 17, "E": 13, "N": 20})
    # the mountain stands over the back; the ground under it is never walked
    under = [(x, z) for x in range(5, 18) for z in range(0, 4) if (x, z) not in s.reserved]
    solid(s, [c for c in under if c in s.h])
    kit.hang("c_mountain", (11, 3))
    s.reserved |= {(x, z) for x in (4, 5, 6, 7) for z in (8, 11, 12, 16, 17)} | {(x, z) for x in (14, 15, 16, 17) for z in (8, 11, 12, 16, 17)}
    s.reserved |= {(x, z) for x in (8, 9, 12, 13) for z in range(12, 18)}
    climb = []
    trail(s, (0, 17), (3, 17), (3, 12), (7, 12))
    trail(s, (15, 11), (18, 11), (20, 11), (20, 0))
    trail(s, (18, 11), (18, 13), (W - 1, 13))
    trail(s, (17, 13), (17, D - 1))

    # the giant: off the high shelf, down across the chasm in two steps
    giant = [(x, z) for x in range(6, 16) for z in (9, 10)]
    slice_at = {c: rng.choice(["c_gt_moss", "c_gt_moss", "c_gt_fungi", "c_gt_stub"]) for c in giant}
    for xs, h in ((range(6, 11), 8), (range(11, 16), 7)):
        for x in xs:
            for z in (9, 10):
                s.decks[(x, z)] = h
                s.bare.add((x + 1000, z))
            kit.at(slice_at[(x, 9)], (x, 9), h)
    for cell, piece, h in (((5, 9), "c_gt_root_w", 8), ((16, 9), "c_gt_crown_e", 7)):
        solid(s, [cell, (cell[0], 10)])
        kit.at(piece, cell, h)
    # the rock bridge lower down, one tile wide, a step down from west to east
    span_west, span_east = left[18], right[18]
    kit.span([(x, 18) for x in range(span_west, 11)], 5, lambda c: "c_rb_end" if c[0] == span_west else "c_rb_mid")
    kit.span([(x, 18) for x in range(11, span_east + 1)], 4, lambda c: "c_rb_end" if c[0] == span_east else "c_rb_mid")
    # white water in the stream, rock fallen from the walls, knuckles of rock along the lips
    for z in range(7, 19, 2):
        if (mid[z], z) not in s.h:
            kit.hang("c_rapids", (mid[z], z))
    scree(m, kit, rng, [(x, z) for z in range(6, 19) for x in (left[z], left[z] + 1, right[z] - 1, right[z]) if z not in (7, 13)], 11)
    lips = [(left[z] - 1, z) for z in range(4, 18)] + [(right[z] + 1, z) for z in range(4, 18)]
    lips = [c for c in lips if free(s, c) and c not in s.road]
    for c in rng.sample(lips, min(9, len(lips))):
        solid(s, [c])
        kit.hang(rng.choice(["c_crag_a", "c_crag_b", "c_crag_b"]), c)
    scree(m, kit, rng, [(x, z) for x in list(range(0, 7)) + list(range(15, W)) for z in range(3, D)], 9)
    # the story: a camp left where the tree cut the old mountain road
    for model, c in (("c_cart", (21, 11)), ("c_f_crates", (21, 10)), ("c_f_sacks", (19, 10)), ("c_f_chest", (4, 10)),
                     ("direction_sign_01", (4, 15))):
        put(m, kit, model, c)
    # pines in a few stands, open rock between them
    for cx, cz, n in ((1, 2, 5), (2, 9, 3), (1, 20, 3), (21, 2, 4), (21, 7, 3), (21, 19, 3), (6, 20, 2), (15, 20, 2)):
        near = [(x, z) for x in range(cx - 2, cx + 3) for z in range(cz - 2, cz + 3)]
        wood(m, kit, rng, near, ["pine", "pine", "pine", "c_tree_dead"], n, gap=2)
    climb += [(6, 8), (6, 11), (15, 11), (left[10], 10), (right[10], 10), (left[16] - 1, 16), (right[16] + 1, 16), (3, 17), (20, 5)]
    finish(m, climb, (18, 12), "seed %d" % seed)


def mossy_brook(name, seed):
    """After the owner's reference: one clear brook comes down between round mossed boulders and runs calm toward the
    camera; the giant lies across it, thick with moss, from the high left bank to the lower right one; old buttressed trees
    close both sides. Stepping stones near the front are the second way, a ford of stones under the falls the third.
    Readable first: one channel, two banks, one trunk."""
    rng = random.Random(seed)
    m = start(name, "The Mossy Brook", "deep_forest", ["dawn", "overcast", "noon"], rng)
    s = m.s
    kit = Kit(m)
    land = Land(W, D)
    # the brook: narrow behind, wider toward the front, drifting a tile at a time
    drift = ragged(rng, 11, 1, D)
    left, right = [], []
    for z in range(D):
        half_w = 1 if z < 8 or z > 17 else 2
        c = 11 if z <= 5 or z in (9, 10, 15) else drift[z]
        left.append(c - half_w - (1 if z <= 3 else 0))
        right.append(c + half_w + (1 if z <= 3 else 0))
    for z in range(1, D):                                # neighbouring rows never differ by more than a tile
        left[z] = max(left[z - 1] - 1, min(left[z - 1] + 1, left[z]))
        right[z] = max(right[z - 1] - 1, min(right[z - 1] + 1, right[z]))
    # the banks climb from the water, higher on the left than the right, and higher toward the back
    for z in range(D):
        for x in range(W):
            d = left[z] - x if x < left[z] else x - right[z] if x > right[z] else 0
            if d == 0:
                land.put("w0", (x, z))
                continue
            step = (d - 1) // 2 if x < 11 else (d - 1) // 3
            h = min(7, 2 + step + max(0, 5 - z) // 2)
            land.put("g%d" % h, (x, z))
    # where the trunk is stepped on and off
    level(land, [(x, z) for x in (3, 4, 5, 6, 7) for z in (8, 9, 10, 11)], 4)
    level(land, [(x, z) for x in (15, 16, 17, 18, 19) for z in (8, 9, 10, 11)], 3)
    # the stones of the two lower crossings
    for z in (4, 15):
        land.rect("s1", left[z], z, right[z], z)
        level(land, [(left[z] - 1, z), (right[z] + 1, z)], 2)
    patches(land, rng, [(x, z) for z in range(D) for x in (left[z] - 1, right[z] + 1)], "s", 8, 2)
    lay_land(m, land)
    ways(s, {"W": 14, "E": 14, "S": 4, "N": 18})
    trail(s, (0, 14), (4, 14), (4, 11))
    trail(s, (4, 14), (4, D - 1))
    trail(s, (W - 1, 14), (18, 14), (18, 11))
    trail(s, (18, 8), (18, 0))
    climb = []
    for z in (4, 15):
        for x in range(left[z], right[z] + 1):
            c = (x, z)
            s.bare.add(c)
            s.taken.add(c)
            s.surfaces.pop(c, None)
            kit.at("c_stepstone", c, 1)
            climb.append(c)
    # the giant: down from the high bank to the low one, with its torn foot on the left and a curling bough on the right
    for xs, h in ((range(6, 12), 5), (range(12, 17), 4)):
        for x in xs:
            piece = "c_ml_" + "abcde"[(x * 3) % 5]             # no two neighbours alike
            for z in (9, 10):
                s.decks[(x, z)] = h
                s.bare.add((x + 1000, z))
            kit.at(piece, (x, 9), h)
    for cell, piece, h in (((5, 9), "c_ml_foot", 5), ((17, 9), "c_ml_head", 4)):
        solid(s, [cell, (cell[0], 10)])
        kit.at(piece, cell, h)
    s.reserved |= {(x, z) for x in (4, 5, 6, 7) for z in (8, 11)} | {(x, z) for x in (15, 16, 17, 18) for z in (8, 11)}
    s.reserved |= {(left[z] - 1, z) for z in (4, 15)} | {(right[z] + 1, z) for z in (4, 15)}
    # the brook's way down, behind
    kit.hang("c_brook_falls", (11, 3))
    solid(s, [(x, z) for x in range(5, 18) for z in range(0, 3) if (x, z) in s.h and (x, z) not in s.reserved])
    # the old trees, standing where they frame the trunk and hide nothing behind them
    for piece, c in (("c_elder_w", (2, 8)), ("c_elder_e", (20, 8)), ("c_elder_w", (3, 2)), ("c_elder_e", (20, 1))):
        solid(s, [(c[0] + dx, c[1] + dz) for dx in (-1, 0, 1) for dz in (-1, 0, 1)
                  if (c[0] + dx, c[1] + dz) in s.h and (c[0] + dx, c[1] + dz) not in s.reserved and (c[0] + dx, c[1] + dz) not in s.road])
        kit.hang(piece, c)
    # boulders: big ones at the bends, smaller ones along the water and up the banks
    placed = 0
    spots = [(left[z] - k, z) for z in (5, 6, 12, 16, 17, 18) for k in (2, 3)] + [(right[z] + k, z) for z in (5, 6, 12, 16, 17, 18) for k in (1, 2)]
    rng.shuffle(spots)
    for c in spots + [(1, 17), (20, 12)]:
        cells = [(c[0] + dx, c[1] + dz) for dx in (0, 1) for dz in (0, 1)]
        if placed < 8 and all(free(s, k) and k not in s.road and abs(s.h[k] - s.h[c]) <= 1 for k in cells):
            for k in cells:
                s.h[k] = s.h[c]                          # the boulder beds itself level
            solid(s, cells)
            kit.hang("c_boulder_big", c)
            placed += 1
    shore = [(x, z) for z in range(5, D) for x in (left[z] - 1, right[z] + 1) if z not in (8, 9, 10, 11, 14, 15, 16)]
    shore = [c for c in shore if free(s, c) and c not in s.road]
    for c in rng.sample(shore, min(11, len(shore))):
        kit.stand(rng.choice(["c_boulder_a", "c_boulder_a", "c_boulder_b"]), c, rng.randrange(4))
    for z in (6, 7, 12, 13, 17, 18, 20):                 # stones standing in the water along its edges
        c = (rng.choice([left[z], right[z]]), z)
        kit.hang("c_scree_a" if z % 2 else "c_scree_b", c, rng.randrange(4))
    banks = [(x, z) for z in range(D) for x in range(W) if free(s, (x, z)) and (x, z) not in s.road]
    high = [c for c in banks if c[0] <= 2 or c[0] >= 20 or c[1] <= 3]
    wood(m, kit, rng, high, ["c_tree_broad", "c_tree_young", "c_boulder_b", "c_boulder_a"], 12, gap=3)
    # ferns thick at the water and round the roots; they hide no tile and block nothing
    near = [c for c in banks if free(s, c) and (abs(c[0] - left[c[1]]) <= 2 or abs(c[0] - right[c[1]]) <= 2 or c[0] <= 3 or c[0] >= 19)]
    write_structure_prop("c_fern", 1)
    for c in rng.sample(near, min(34, len(near))):
        s.taken.add(c)
        s.props.append(("res://scenes/explore/props/map_c_fern_1.tscn", c, rng.randrange(4), "Fern%d" % len(s.props)))
    for z in (6, 12, 17, 19):
        c = (right[z] + 1, z) if z % 2 else (left[z] - 1, z)
        put(m, kit, "reeds_01", c)
    put(m, kit, "direction_sign_01", (5, 13))
    climb += [(4, 8), (4, 11), (18, 8), (18, 11), (left[15] - 1, 15), (right[15] + 1, 15), (4, 18), (18, 3)]
    finish(m, climb, (4, 13), "seed %d" % seed)


def watchtower(m, kit, rng):
    """The tower on its knoll, two storeys that can be stood on. Footprint x8..14, z1..5: back wall z1, side walls x8 and
    x14, the hall x9..13 z2..5 on the knoll's 6, and the fighting top at 14 over rows z2..4, up a ladder from the hall."""
    s = m.s
    solid(s, [(x, 1) for x in range(8, 15)] + [(x, z) for x in (8, 14) for z in (2, 3, 4, 5)])
    for c in [(x, z) for x in range(9, 14) for z in (2, 3, 4, 5)]:
        s.h[c] = 6
        s.reserved.add(c)
        s.road.discard(c)
    for c in [(x, z) for x in range(9, 14) for z in (2, 3, 4)]:
        s.decks[c] = 14                                                      # the tower model draws this floor
        s.bare.add((c[0] + 1000, c[1]))
    kit.hang("c_watch_green", (11, 4))
    s.ladders.append(((13, 5), (1013, 4)))
    s.taken.add((13, 5))
    kit.hang("c_tower_ladder", (13, 5))
    return [(13, 5), (9, 5), (11, 4)]


def span_over(m, kit, cells_levels, piece):
    """A walkable deck of mixed heights; `piece(cell)` draws a tile, or returns None where a neighbour's piece covers it."""
    s = m.s
    for c, level in cells_levels:
        s.decks[c] = level
        s.bare.add((c[0] + 1000, c[1]))
        name = piece(c)
        if name:
            kit.at(name, c, level)


def stands(m, kit, rng, spots):
    """Trees in a few stands: (centre x, centre z, how many, kinds)."""
    for cx, cz, n, kinds in spots:
        wood(m, kit, rng, [(x, z) for x in range(cx - 2, cx + 3) for z in range(cz - 2, cz + 3)], kinds, n, gap=2)


def overgrown_watch(name, seed):
    """An old siege the forest has taken back. The tower stands broken on a knoll that climbs in uneven shelves; a ditch,
    partly flooded, curves round it. Up by the causeway to the door, up the toppled siege tower onto the shelf behind the
    defenders, or down through the ditch and up the far side."""
    rng = random.Random(seed)
    m = start(name, "The Overgrown Watch", "deep_forest", ["overcast", "dawn", "noon"], rng)
    s = m.s
    kit = Kit(m)
    land = Land(W, D)
    ditch = []
    for x in range(W):
        for z in range(D):
            d = (0.7 * (x - 11) ** 2 + (z - 3) ** 2) ** 0.5
            if d <= 6.4:
                land.put("%s6" % ("g" if d <= 5.0 else "s"), (x, z))     # one hill, one rock face, straight into the water
            elif d <= 9.4:
                ditch.append((x, z))
                land.put("g1", (x, z))
            else:
                land.put("g3", (x, z))
    level(land, [(x, z) for x in range(0, 5) for z in range(0, 3)], 3)      # the way in from the north
    ditch = [c for c in ditch if not (c[0] <= 4 and c[1] <= 2)]
    for c in ditch:
        land.put("w0" if c[0] >= 8 else "g1", c)                          # flooded but for the stretch the tower crossed
    level(land, [(x, z) for x in (1, 2) for z in range(3, 10)], 3)     # the old track: earth left standing across the ditch
    # the knoll's top, and the ways up it: at the door and on the west
    level(land, [(x, z) for x in range(7, 17) for z in range(1, 8)], 6)
    level(land, [(x, z) for x in range(9, 14) for z in (2, 3, 4, 5)], 6, "s")        # the hall's flags
    level(land, [(x, z) for x in (5, 6) for z in (7, 8)], 6)
    level(land, [(x, 8) for x in (11, 12)], 5, "s")
    level(land, [(x, 9) for x in (11, 12)], 4, "s")
    level(land, [(3, 6)], 4, "s")
    level(land, [(4, 6)], 5, "s")
    level(land, [(x, z) for x in range(4, 8) for z in range(12, 17)], 3)     # firm ground under the tower and its ramp
    level(land, [(x, z) for x in range(3, 6) for z in (17, 18)] + [(x, 17) for x in (7, 8, 9)], 3, "d")   # churned mud
    lay_land(m, land)
    ways(s, {"S": 11, "N": 2})
    s.reserved |= {(x, 8) for x in (5, 6)} | {(x, 16) for x in range(4, 8)} | {(12, 7), (11, 7), (11, 8), (11, 9), (12, 8), (12, 9), (3, 6), (4, 6), (5, 6)}
    climb = watchtower(m, kit, rng)
    trail(s, (11, D - 1), (11, 7), (12, 7))
    trail(s, (2, 0), (2, 6), (5, 6))
    # the causeway over the ditch: stone, with the break planked
    low = [z for z in range(9, 17) if s.h.get((11, z), 0) <= 2]
    if not low:
        raise ValueError("%s: no ditch where the road crosses" % name)
    span_over(m, kit, [((x, z), 3) for x in (11, 12) for z in range(min(low), max(low) + 1)],
              lambda c: "c_board" if c[1] == low[len(low) // 2] else "c_slab")
    # the siege tower still standing where it was left, its drawbridge down on the hill: up the ramp and across
    way = [((x, z), 6) for x in (5, 6) for z in range(9, 14)] + [((x, z), 5 if z == 14 else 4) for x in (5, 6) for z in (14, 15)]
    solid(s, [(x, z) for x in (4, 5, 6, 7) for z in (12, 13)])
    span_over(m, kit, way, lambda c: None if c[0] != 5 or c[1] in (12, 13) else "c_siege_bridge" if c[1] < 12 else "c_siege_ramp")
    kit.hang("c_siege_tower", (5, 12))
    for x in (6, 9, 13, 16):                                                  # a little rock and ivy on the face, no more
        edge = max((z for z in range(1, 12) if s.h.get((x, z)) == 6), default=None)
        c = (x, edge + 1) if edge else None
        if c and x != 6 and s.h.get(c, 0) <= 3 and c not in s.road:
            kit.hang("c_scarp_%s" % "abc"[x % 3], c)
    # the tree grown up through the broken side
    kit.stand("c_elder_w", (4, 3))
    # three clusters of what the siege left, open ground between them
    for model, cells in (("c_ram", [(7, 17), (8, 17), (9, 17)]), ("c_catapult", [(3, 17), (4, 17), (3, 18), (4, 18)])):
        solid(s, cells[1:])
        kit.stand(model, cells[0])
    for model, c in (("c_wreck", (13, 17)), ("c_ladder_lean", (14, 8)), ("c_wreck", (3, 15)), ("c_wreck", (8, 13)), ("c_wreck", (6, 19)),
                     ("c_fence", (14, 17)), ("c_fence", (8, 15))):
        put(m, kit, model, c)
    for c in ((17, 17), (19, 17), (18, 18), (20, 18), (17, 19)):
        put(m, kit, "c_grave", c)
    # the wood closing both sides, young growth coming up through the field, ferns in the ditch
    for c in ((0, 9), (21, 8), (2, 3), (20, 1)):
        if free(s, c) and c not in s.road:
            kit.stand("c_elder_e" if c[0] > 11 else "c_elder_w", c)
    stands(m, kit, rng, ((1, 18, 3, ["c_tree_young", "c_tree_broad"]), (21, 19, 3, ["c_tree_young"]), (21, 3, 3, ["c_tree_tall", "pine"]),
                         (0, 13, 3, ["c_tree_broad", "pine"]), (21, 13, 3, ["c_tree_broad", "c_tree_dead"]), (6, 1, 2, ["pine"]),
                         (16, 1, 3, ["pine", "c_tree_tall"]),
                         (1, 7, 2, ["pine"]), (17, 15, 2, ["c_tree_young"])))
    scree(m, kit, rng, [(x, z) for x in range(7, 18) for z in range(6, 10)], 6)
    write_structure_prop("c_fern", 1)
    wet = [c for c in ditch if c[0] < 8 and free(s, c) and c not in s.road]
    for c in rng.sample(wet, min(10, len(wet))):
        s.taken.add(c)
        s.props.append(("res://scenes/explore/props/map_c_fern_1.tscn", c, rng.randrange(4), "Fern%d" % len(s.props)))
    for cx, cz in ((2, 17), (9, 19), (14, 14), (19, 15), (15, 19), (9, 11)):
        spot = [(x, z) for x in range(cx - 1, cx + 2) for z in range(cz - 1, cz + 2) if free(s, (x, z)) and (x, z) not in s.road and (x, z) in s.h]
        for c in rng.sample(spot, min(4, len(spot))):
            s.taken.add(c)
            s.props.append(("res://scenes/explore/props/map_c_fern_1.tscn", c, rng.randrange(4), "Fern%d" % len(s.props)))
    climb += [(11, 7), (5, 8), (6, 8), (5, 16), (2, 4), (16, 16), (6, 16)]
    finish(m, climb, (9, 15), "seed %d" % seed, grass=0.18)


def fallen_watch(name, seed):
    """The tower came down on the people besieging it. Its stump stands on the west rise; the shaft lies at a stepped angle
    across a mossy wooded gully, walked along its top; the crown and its blue roof are thrown on the east bank. Where it
    snapped across the gully, a path runs under."""
    rng = random.Random(seed)
    m = start(name, "The Fallen Watch", "deep_forest", ["dawn", "overcast", "noon"], rng)
    s = m.s
    kit = Kit(m)
    land = Land(W, D)
    left, right = ragged(rng, 6, 1), ragged(rng, 16, 1)
    for z in list(range(4, 13)) + [15, 16, 17]:
        left[z], right[z] = 6, 15 if z >= 15 else 16
    for x in range(W):
        for z in range(D):
            if left[z] <= x <= right[z]:
                h = 1
            elif x < left[z]:
                h = 8 if z <= 11 else 7 if z == 12 else 6 if z <= 18 else 5
            else:
                h = 7 if z <= 2 and x >= 20 else 6 if z <= 5 else 5
            land.put("g%d" % h, (x, z))
    gully = [(x, z) for x in range(W) for z in range(D) if left[z] <= x <= right[z]]
    bed = [11, 11, 12, 12, 11, 10, 10, 9, 9, 9, 9, 9, 10, 11, 11, 12, 12, 11, 10, 10, 11]
    level(land, [(x + dx, z) for z, x in enumerate(bed) for dx in (0, 1)], 1, "s")   # the dry stream bed winding under the breach
    patches(land, rng, gully, "s", 5, 2)
    # ledges down into the gully and out of it
    for x, h in ((6, 5), (7, 4), (8, 3), (9, 2)):
        level(land, [(x, 16)], h, "s")
    for x, h in ((16, 4), (15, 3), (14, 2)):
        level(land, [(x, 16)], h, "s")
    for x, h in ((6, 7), (7, 6), (8, 5), (9, 4), (10, 3), (11, 2)):
        level(land, [(x, 4)], h, "s")
    patches(land, rng, [(x, z) for x in range(17, W) for z in range(8, 18)], "d", 5, 3)
    patches(land, rng, [(x, z) for x in range(9, 15) for z in range(12, 16)], "d", 3, 3)
    lay_land(m, land)
    ways(s, {"N": 3, "S": 18})
    s.reserved |= {(x, z) for x in (9, 10) for z in range(7, 13)} | {(x, 16) for x in range(5, 18)}
    s.reserved |= {(5, 9), (5, 10), (5, 11), (3, 11), (3, 12), (4, 11), (17, 10), (17, 11)} | {(x, 4) for x in range(5, 13)}
    # the stump it broke from
    stump = [(x, z) for x in range(1, 5) for z in range(6, 10)]
    solid(s, stump)
    kit.hang("c_fall_stump", (2, 7))
    trail(s, (3, 0), (3, 4), (5, 4), (5, 10))
    trail(s, (5, 11), (3, 11), (3, 14))
    trail(s, (18, D - 1), (18, 17), (17, 17), (17, 11))
    # the shaft, two tiles wide, bending a tile south where it snapped
    shaft = ([((x, z), 8) for x in range(6, 11) for z in (9, 10)] + [((x, z), 7) for x in range(11, 16) for z in (10, 11)]
             + [((16, z), 6) for z in (10, 11)])
    solid(s, [c for c, _ in shaft if c[0] not in (9, 10) and c in s.h])
    span_over(m, kit, shaft, lambda c: None if c[1] != (9 if c[0] <= 10 else 10)
              else "c_fall_arch" if c[0] in (9, 10) else "c_fall_b" if c[0] in (7, 12, 15) else "c_fall_a")
    # the crown, thrown clear
    crown = [(x, z) for x in range(18, W) for z in (11, 12, 13)]
    solid(s, [c for c in crown if c != (19, 12)])
    kit.stand("c_fall_crown", (19, 12))
    # what it landed on
    gear = [(12, 13), (13, 13), (12, 14), (13, 14)]
    solid(s, gear)
    kit.hang("c_catapult", (12, 13))
    for c in ((7, 12), (15, 12)):
        kit.stand("c_siege_wheels", c)
    if all(free(s, c) for c in ((11, 7), (12, 7), (13, 7))):
        solid(s, [(11, 7), (12, 7), (13, 7)])
        kit.hang("c_ram", (11, 7))
    for model, c in (("c_ladder_lean", (14, 12)), ("c_ladder_lean", (8, 11)), ("c_wreck", (11, 14)), ("c_wreck", (14, 15)),
                     ("c_wreck", (13, 9)), ("c_wreck", (18, 9)), ("c_wreck", (4, 14)), ("c_fence", (8, 14)), ("c_fence", (18, 15))):
        put(m, kit, model, c)
    for c in ((19, 4), (21, 4), (20, 6), (19, 7), (21, 7)):
        put(m, kit, "c_grave", c)
    for c in ((1, 2), (21, 1)):
        if free(s, c) and c not in s.road:
            kit.stand("c_elder_e" if c[0] > 11 else "c_elder_w", c)
    stands(m, kit, rng, ((3, 3, 4, ["c_tree_broad", "pine", "c_tree_tall"]), (8, 1, 3, ["pine", "c_tree_tall"]), (14, 1, 3, ["pine", "c_tree_broad"]),
                         (18, 2, 3, ["c_tree_broad", "pine"]), (2, 18, 2, ["c_tree_young", "c_tree_broad"]), (11, 19, 2, ["c_tree_young"]),
                         (21, 20, 1, ["c_tree_young"]),
                         (21, 7, 3, ["c_tree_broad", "pine", "c_tree_tall"]), (21, 18, 2, ["c_tree_young"]), (1, 15, 1, ["c_tree_young"])))
    scree(m, kit, rng, [(x, z) for x in range(7, 16) for z in list(range(2, 9)) + list(range(12, D))], 14)
    write_structure_prop("c_fern", 1)
    wet = [(x, z) for x in range(W) for z in range(D) if left[z] <= x <= right[z] and free(s, (x, z)) and (x, z) not in s.road]
    for c in rng.sample(wet, min(34, len(wet))):
        s.taken.add(c)
        s.props.append(("res://scenes/explore/props/map_c_fern_1.tscn", c, rng.randrange(4), "Fern%d" % len(s.props)))
    finish(m, [(5, 10), (17, 10), (9, 8), (9, 11), (6, 16), (16, 16), (6, 4), (3, 13)], (12, 17), "seed %d" % seed)


if __name__ == "__main__":
    S.lossless_kit()
    mountain_crossing("giant_1", 14)
    mossy_brook("giant_2", 18)
    overgrown_watch("watch_1", 5)
    fallen_watch("watch_2", 9)
