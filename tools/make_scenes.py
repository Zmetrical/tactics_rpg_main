#!/usr/bin/env python3
"""E1 (docs/exploration_mode.md 6): writes the exploration location scenes and their prop scenes.
Run from the project root: python tools/make_scenes.py            (ONLY=path|room|castle|props to narrow it)

Output:
  scenes/explore/props/model_<kind>.tscn      scenery (scripts/explore/model_prop.gd)
  scenes/explore/props/prefab_<name>.tscn     overworld voxel prefabs at battle scale (scripts/explore/voxel_prefab_prop.gd)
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
Every scene is checked before it is written (exits connected for jump 1, entries, markers reachable, deploy room); a failing layout is
reported and skipped. Region dressing lives in REGIONS below; runtime keys in data/run/explore_regions.gd (keep in step).
"""
import os
import sys
from collections import deque

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
OUT = os.path.join(ROOT, "scenes", "explore")
PREFAB_DIR = os.path.join(ROOT, "data", "run", "prefabs")
TILE_PER_VOXEL = 0.5          # data/run/explore_tuning.gd PREFAB_TILE_PER_VOXEL
STEP = 0.5                    # stage_3d.gd STEP: world y per height level
WALL = "W"
DIRS = {"N": (0, -1), "E": (1, 0), "S": (0, 1), "W": (-1, 0)}
SIDES = ["N", "E", "S", "W"]

SOLID, SEMI, DECOR = 0, 1, 2
MODEL_KINDS = {"tree": SOLID, "pine": SOLID, "blossom": SOLID, "boulder": SOLID, "stones": SOLID, "bush": SEMI, "fence": SEMI,
               "lantern": SEMI, "flowers": DECOR, "mushroom": DECOR}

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

# Region dressing: relief = max bump above the nearest road (0-2), road = road level, density = scenery per free cell,
# models = weighted kinds, walls = short ruin wall runs per scene, pond = water holes off the road.
REGIONS = {
    "deep_forest": dict(relief=1, road=0, density=0.24, models=[("pine", 4), ("tree", 3), ("bush", 2), ("mushroom", 1), ("boulder", 1)], walls=0, pond=0),
    "lavender_grove": dict(relief=1, road=0, density=0.15, models=[("blossom", 3), ("tree", 2), ("bush", 2), ("flowers", 4)], walls=0, pond=0),
    "cliff_terraces": dict(relief=2, road=1, density=0.06, models=[("boulder", 3), ("pine", 1), ("bush", 1), ("stones", 1)], walls=0, pond=0),
    "ruined_hill": dict(relief=2, road=0, density=0.07, models=[("stones", 2), ("boulder", 2), ("bush", 1), ("flowers", 1)], walls=2, pond=0),
    "river_valley": dict(relief=0, road=0, density=0.10, models=[("tree", 2), ("bush", 2), ("flowers", 3)], walls=0, pond=1),
    "village_basin": dict(relief=0, road=0, density=0.08, models=[("fence", 2), ("lantern", 1), ("bush", 2), ("tree", 1), ("flowers", 2)], walls=0, pond=0),
    "castle": dict(relief=0, road=0, density=0.04, models=[("lantern", 2), ("stones", 1)], walls=1, pond=0),
}
LAND_REGIONS = ["deep_forest", "cliff_terraces", "river_valley", "lavender_grove", "village_basin", "ruined_hill"]
BRIDGE_REGIONS = ["river_valley", "deep_forest", "lavender_grove", "village_basin"]

PATH_SHAPES = {"end": ["N"], "straight": ["N", "S"], "turn": ["N", "E"], "t": ["N", "E", "S"], "cross": ["N", "E", "S", "W"]}
VARIANTS = 3
ROOM_VARIANTS = 2

# Room node type -> (prefab per variant, base size, has camp, interactables)
ROOMS = {
    "hub": (["village_a", "village_b"], 26, False, ["trader", "recruiter", "quest_giver"]),
    "shop": (["village_c", "village_b"], 24, False, ["trader", "recruiter"]),
    "campfire": (["shrine_a", "shrine_b"], 20, False, ["shrine"]),
    "battle": (["battle_campfire", "battle_banner"], 20, True, []),
    "elite": (["elite_tower", "elite_braziers"], 22, True, []),
    "miniboss": (["ruin_arena_fortress", "ruin_hilltop_rotunda"], 26, True, []),
    "rival_camp": (["start_camp_a", "start_camp_b"], 20, False, []),
    "junction": (["battle_signpost", "ruin_circle"], 18, False, []),
}
CASTLE_ROOMS = {
    "castle_gate": (["castle_heavy_gatehouse", "castle_heavy_gatehouse"], 26, False, []),
    "barbican": (["castle_barbican", "castle_barbican"], 24, True, []),
    "hall": (["castle_hall", "castle_hall"], 24, True, []),
    "bastion": (["castle_bastion", "castle_bastion"], 24, True, []),
    "chapel": (["castle_chapel", "castle_chapel"], 24, True, []),
    "arcade": (["castle_arcade", "castle_arcade"], 24, True, []),
    "watch": (["castle_watch", "castle_watch"], 24, True, []),
    "keep": (["castle_keep_a", "castle_keep_b"], 30, True, []),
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


def gd_round(v):
    """GDScript roundi(): half away from zero (Python's round() is banker's)."""
    return int(v + 0.5) if v >= 0 else -int(-v + 0.5)


def pick_weighted(items, h):
    total = sum(w for _, w in items)
    r = h % total
    for k, w in items:
        if r < w:
            return k
        r -= w
    return items[-1][0]


# --- Prefabs -------------------------------------------------------------------------------------------------------------

_prefab_cache = {}


def prefab_cells(name):
    """Tile offsets from the pivot's tile of every blocking column, as voxel_prefab_prop.gd prefab_cells() computes them."""
    if name in _prefab_cache:
        return _prefab_cache[name]
    pivot = (0, 0)
    layer = None
    cols = set()
    z = 0
    with open(os.path.join(PREFAB_DIR, name + ".txt"), encoding="utf-8") as f:
        for line in f:
            line = line.rstrip("\n")
            if line.startswith("pivot:"):
                a, b = line.split(":", 1)[1].strip().split(",")
                pivot = (int(a), int(b))
            elif line.startswith("layer "):
                layer = int(line.split()[1])
                z = 0
            elif layer is not None and line and not line.startswith("//") and ":" not in line:
                if layer >= 0:
                    for x, ch in enumerate(line):
                        if ch not in ". ":
                            cols.add((x, z))
                z += 1
    cells = sorted({(gd_round((x - pivot[0]) * TILE_PER_VOXEL), gd_round((z - pivot[1]) * TILE_PER_VOXEL)) for x, z in cols},
                   key=lambda c: (c[1], c[0]))
    _prefab_cache[name] = cells
    return cells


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


def paint_road(s, a, b, radius=1):
    """Axis-aligned road a -> b: along x first, then z (radius 1 = 3 wide)."""
    x0, z0 = a
    x1, z1 = b
    pts = []
    step = 1 if x1 >= x0 else -1
    for x in range(x0, x1 + step, step):
        pts.append((x, z0))
    step = 1 if z1 >= z0 else -1
    for z in range(z0, z1 + step, step):
        pts.append((x1, z))
    for (x, z) in pts:
        for dx in range(-radius, radius + 1):
            for dz in range(-radius, radius + 1):
                c = (x + dx, z + dz)
                if s.inside(c):
                    s.road.add(c)


def paint_road_zfirst(s, a, b, radius=1):
    x0, z0 = a
    x1, z1 = b
    paint_road(s, (x0, z0), (x0, z1), radius)
    paint_road(s, (x0, z1), (x1, z1), radius)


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


def fill_terrain(s, rh, seed):
    """Off-road height = nearest road height + a smooth bump up to the region's relief, clamped 0-3."""
    relief = REGIONS[s.region]["relief"]
    near = {}
    q = deque()
    for c in rh:
        near[c] = rh[c]
        q.append(c)
    while q:
        c = q.popleft()
        for dx, dz in DIRS.values():
            n = (c[0] + dx, c[1] + dz)
            if s.inside(n) and n not in near:
                near[n] = near[c]
                q.append(n)
    for z in range(s.d):
        for x in range(s.w):
            c = (x, z)
            if c in rh:
                s.h[c] = rh[c]
                continue
            bump = 0
            if relief > 0:
                # Blocky 3 x 3 noise so bumps read as terraces, not static.
                v = hsh(seed, x // 3, z // 3) % 100
                bump = 2 if relief >= 2 and v < 25 else (1 if v < 55 else 0)
            s.h[c] = max(0, min(3, near.get(c, 0) + bump))


def near_road(s, c, r):
    return any((c[0] + dx, c[1] + dz) in s.road for dx in range(-r, r + 1) for dz in range(-r, r + 1))


def add_walls(s, seed, runs):
    for i in range(runs):
        h = hsh(seed, 77, i)
        x, z = 2 + h % max(1, s.w - 4), 2 + (h >> 4) % max(1, s.d - 4)
        along_x = h & 1
        for k in range(2 + (h >> 8) % 3):
            c = (x + k, z) if along_x else (x, z + k)
            if s.inside(c) and c not in s.road and c not in s.reserved and not near_road(s, c, 1) and c not in s.blocked:
                s.h[c] = WALL


def add_pond(s, seed):
    h = hsh(seed, 55)
    for t in range(12):
        cx, cz = 1 + (h + t * 7) % max(1, s.w - 4), 1 + ((h >> 5) + t * 3) % max(1, s.d - 4)
        cells = [(cx + dx, cz + dz) for dx in range(3) for dz in range(2)]
        if all(s.inside(c) and c not in s.road and c not in s.reserved and not near_road(s, c, 1) and c not in s.blocked for c in cells):
            for c in cells:
                s.h.pop(c, None)
            return


def scatter(s, seed):
    reg = REGIONS[s.region]
    i = 0
    for z in range(s.d):
        for x in range(s.w):
            c = (x, z)
            if c not in s.h or s.h[c] == WALL or c in s.road or c in s.reserved or c in s.blocked:
                continue
            h = hsh(seed, x, z, 31)
            if h % 1000 >= reg["density"] * 1000:
                continue
            kind = pick_weighted(reg["models"], hsh(seed, x, z, 32))
            blocking = MODEL_KINDS[kind] != DECOR
            # Blocking scenery keeps 2 cells off the road, so the road (always connected) stays the way through.
            if blocking and near_road(s, c, 1):
                continue
            if blocking and not keeps_markers(s, c):
                continue
            if blocking:
                s.blocked.add(c)
            s.props.append(("res://scenes/explore/props/model_%s.tscn" % kind, c, hsh(seed, x, z, 33) % 4, "%s%d" % (kind.capitalize(), i)))
            i += 1


def marker_cells(s):
    return s.player + [c for c, _ in s.enemy] + s.rivals + s.slots + [c for _, c in s.interact]


def keeps_markers(s, cell):
    """True when blocking `cell` leaves every marker (and every use cell next to an interactable) reachable from the exits."""
    s.blocked.add(cell)
    reach = reachable_from_exits(s)
    ok = all(c in reach or c in s.blocked for c in marker_cells(s))
    ok = ok and all(any((c[0] + dx, c[1] + dz) in reach for dx, dz in DIRS.values()) for _, c in s.interact)
    s.blocked.discard(cell)
    return ok


def reachable_from_exits(s):
    first = next(iter(s.exits.values()))[0]
    return s.reach(first)


def pick_cells(cands, n, seed, salt):
    cands = sorted(cands, key=lambda c: (hsh(seed, c[0], c[1], salt), c))
    return cands[:n]


def place_markers(s, seed, fight_room):
    reach = reachable_from_exits(s)
    taken = set(s.reserved) | set(s.blocked)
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
        lx, lz, fp = s.landmark
        ring = [c for c in reach if c not in taken and 1 <= min(abs(c[0] - (lx + f[0])) + abs(c[1] - (lz + f[1])) for f in fp) <= 4]
        for c in pick_cells(ring, 8, seed, 43):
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


# --- Builders ------------------------------------------------------------------------------------------------------------

def build_path(region, shape, modifier, n):
    size = 11 + 2 * (n % 2) + (n // 2) * 2          # 11 / 13 / 13
    seed = hsh(region, shape, modifier, n)
    s = Scene("%s_%s_%d" % (shape, modifier, n + 1), size, size, region, "path", shape, modifier)
    c = size // 2
    off = [-1, 0, 1][hsh(seed, 1) % 3] if shape != "end" else 0
    off2 = [-1, 0, 1][hsh(seed, 2) % 3]
    hub = (c + off, c + off2)
    for side in PATH_SHAPES[shape]:
        strip = side_cells(s, side, c)
        s.exits[side + "0"] = strip
        s.entries[side + "0"] = entry_cells(strip, side)
        mid = strip[1]
        if side in ("N", "S"):
            paint_road_zfirst(s, mid, hub)
        else:
            paint_road(s, mid, hub)
    for name in s.exits:
        s.reserved |= set(s.exits[name]) | set(s.entries[name])
    reg = REGIONS[region]
    base = reg["road"]
    rh = road_heights(s, base, "N0" if modifier == "stair" else None)
    fill_terrain(s, rh, seed)
    if modifier == "bridge":
        # A stream across the north leg (rows 3-4): holes, the road keeps a deck over it.
        for z in (3, 4):
            for x in range(size):
                if (x, z) not in s.road:
                    s.h.pop((x, z), None)
    if modifier == "gate":
        # Castle wall across the middle; the road passes through the opening.
        for x in range(size):
            if (x, c) not in s.road:
                s.h[(x, c)] = WALL
    if reg["pond"] and modifier != "bridge":
        add_pond(s, seed)
    if reg["walls"]:
        add_walls(s, seed, reg["walls"])
    place_markers(s, seed, False)
    s.reserved |= set(s.player) | {c for c, _ in s.enemy} | set(s.rivals) | set(s.slots)
    scatter(s, seed)
    return s


def build_room(region, node_type, table, n, kind="room"):
    prefabs, base, fight, people = table[node_type]
    prefab = prefabs[n % len(prefabs)]
    fp = prefab_cells(prefab)
    span_x = max(f[0] for f in fp) - min(f[0] for f in fp) + 1
    span_z = max(f[1] for f in fp) - min(f[1] for f in fp) + 1
    size = max(base, max(span_x, span_z) + 12)
    size += size % 2 == 0          # odd: exact centre cell
    seed = hsh(region, node_type, n)
    s = Scene("%s_%d" % (node_type, n + 1), size, size, region, kind, "room", "none")
    c = size // 2
    # Landmark centred: its footprint centre on the scene centre.
    lx = c - (min(f[0] for f in fp) + max(f[0] for f in fp)) // 2
    lz = c - (min(f[1] for f in fp) + max(f[1] for f in fp)) // 2
    s.landmark = (lx, lz, fp)
    fcells = {(lx + f[0], lz + f[1]) for f in fp}
    x0, x1 = min(x for x, _ in fcells) - 2, max(x for x, _ in fcells) + 2
    z0, z1 = min(z for _, z in fcells) - 2, max(z for _, z in fcells) + 2
    # Ring road around the landmark (2 wide), spokes from the 12 slots.
    for x in range(x0 - 1, x1 + 2):
        for z in (z0 - 1, z0, z1, z1 + 1):
            if s.inside((x, z)):
                s.road.add((x, z))
    for z in range(z0 - 1, z1 + 2):
        for x in (x0 - 1, x0, x1, x1 + 1):
            if s.inside((x, z)):
                s.road.add((x, z))
    quarter = [size // 4, size // 2, size - 1 - size // 4]
    for side in SIDES:
        order = quarter if side in ("N", "E") else list(reversed(quarter))
        for slot, k in enumerate(order):
            strip = side_cells(s, side, k)
            name = "%s%d" % (side, slot)
            s.exits[name] = strip
            s.entries[name] = entry_cells(strip, side)
            mid = strip[1]
            ring = (k if side in ("N", "S") else (x0 if side == "W" else x1),
                    k if side in ("E", "W") else (z0 if side == "N" else z1))
            ring = (min(max(ring[0], x0), x1), min(max(ring[1], z0), z1))
            if side in ("N", "S"):
                paint_road_zfirst(s, mid, ring, radius=1)
            else:
                paint_road(s, mid, ring, radius=1)
    s.road -= fcells
    for name in s.exits:
        s.reserved |= set(s.exits[name]) | set(s.entries[name])
    reg = REGIONS[region]
    rh = road_heights(s, reg["road"])
    for f in fcells:
        rh[f] = reg["road"]
    fill_terrain(s, rh, seed)
    for f in fcells:
        if f in s.h:
            s.h[f] = reg["road"]
        s.blocked.add(f)
    s.props.append(("res://scenes/explore/props/prefab_%s.tscn" % prefab, (lx, lz), 0, "Landmark"))
    if reg["pond"]:
        add_pond(s, seed)
    if reg["walls"]:
        add_walls(s, seed, reg["walls"])
    place_markers(s, seed, fight)
    s.reserved |= set(s.player) | {c for c, _ in s.enemy} | set(s.rivals)
    place_interactables(s, people, seed)
    s.reserved |= {c for _, c in s.interact}
    scatter(s, seed)
    return s


# --- Writing -------------------------------------------------------------------------------------------------------------

def xform(cell, level, yaw_steps=0):
    cs = [1, 0, -1, 0][yaw_steps % 4]
    sn = [0, 1, 0, -1][yaw_steps % 4]
    return "Transform3D(%d, 0, %d, 0, 1, 0, %d, 0, %d, %d, %s, %d)" % (cs, -sn, sn, cs, cell[0], repr(level * STEP), cell[1])


def is_hand_edited(path):
    if not os.path.exists(path):
        return False
    with open(path, encoding="utf-8") as f:
        head = f.read(4000)
    return "metadata/hand_edited = true" in head


def write_scene(s, path):
    if is_hand_edited(path):
        print("skip (hand edited): %s" % os.path.relpath(path, ROOT))
        return False
    ext = {"res://data/maps/tile_library.tres": ("MeshLibrary", "1_lib")}
    def ext_id(res):
        if res not in ext:
            ext[res] = ("PackedScene", "%d_s" % (len(ext) + 1))
        return ext[res][1]
    body = []
    root = "".join(p.capitalize() for p in s.name.split("_"))
    body.append('[node name="%s" type="Node3D"]' % root)
    body.append('metadata/location_kind = "%s"' % s.kind)
    body.append('metadata/shape = "%s"' % s.shape)
    body.append('metadata/modifier = "%s"' % s.modifier)
    body.append('metadata/region = "%s"' % s.region)
    body.append("metadata/hand_edited = false")
    body.append("")
    cells = []
    for z in range(s.d):
        for x in range(s.w):
            v = s.h.get((x, z))
            if v is None:
                continue
            cells += [x, z, 4 if v == WALL else v]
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
    for i, (k, c) in enumerate(s.interact):
        rid = ext_id("res://scenes/explore/props/%s.tscn" % k)
        body.append('[node name="%s" parent="Interact" instance=ExtResource("%s")]' % ("".join(p.capitalize() for p in k.split("_")), rid))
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
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(head) + "\n" + "\n".join(body) + "\n")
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
    for k, kind in MODEL_KINDS.items():
        write_prop(os.path.join(d, "model_%s.tscn" % k), "res://scripts/explore/model_prop.gd", k.capitalize(),
                   [("kind", kind), ("model_kind", '"%s"' % k)])
    used = set()
    for table in (ROOMS, CASTLE_ROOMS):
        for prefabs, _, _, _ in table.values():
            used |= set(prefabs)
    for p in sorted(used):
        write_prop(os.path.join(d, "prefab_%s.tscn" % p), "res://scripts/explore/voxel_prefab_prop.gd", "".join(x.capitalize() for x in p.split("_")),
                   [("kind", SOLID), ("prefab", '"%s"' % p)])
    for k, (kind, one_shot, fp) in INTERACTABLES.items():
        write_prop(os.path.join(d, "%s.tscn" % k), "res://scripts/explore/interactable.gd", "".join(x.capitalize() for x in k.split("_")),
                   [("kind", kind), ("footprint", vec_array(fp)), ("interact_kind", '&"%s"' % k), ("one_shot", "true" if one_shot else "false")])
    print("props: %d model, %d prefab, %d interactable" % (len(MODEL_KINDS), len(used), len(INTERACTABLES)))


def emit(s, path, stats):
    errs = check(s)
    if errs:
        stats["failed"] += 1
        print("FAIL %s: %s" % (os.path.relpath(path, ROOT), "; ".join(errs[:4])))
        return
    if write_scene(s, path):
        stats["written"] += 1


def main():
    only = os.environ.get("ONLY", "")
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
    if only in ("", "castle"):
        for ward in CASTLE_ROOMS:
            for n in range(ROOM_VARIANTS):
                emit(build_room("castle", ward, CASTLE_ROOMS, n), os.path.join(OUT, "castle", "%s_%d.tscn" % (ward, n + 1)), stats)
    print("scenes: %d written, %d failed" % (stats["written"], stats["failed"]))
    return 1 if stats["failed"] else 0


if __name__ == "__main__":
    sys.exit(main())
