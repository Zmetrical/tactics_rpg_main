"""Scenes of the inside of a mountain (docs/decisions/exploration/2026-12-01-scene-settings.md), built of blocks:

- mouths, `path/<region>/<shape>_mouth_<n>.tscn` (built as showcase mouth_<cliff|hill>_..., sent to the slot by showcase_slots.json; the hill set: hill_mouths.py): outdoor ground in the south, a cliff across the north with the cave's mouth in it; the
  north exit runs into the mountain (scene_picker.gd turns the square so its north faces the inside). Setting access_mountain, inside N.
- caves, `room/<region>/mountain_<type>_<n>.tscn`: a cave room walled in rock, a tunnel through the wall at each of its twelve exits.
  Setting indoor_mountain.

    python tools/scenes/mountain_scenes.py            # every region and kind
"""
import json
import math
import os
import sys
import types

sys.path.insert(0, os.path.dirname(__file__))
import showcase as S
import cave_layouts as CL
from showcase import M, solid, scatter_cover, write_structure_prop
from blocks import Blocks

REGIONS = ["cliff_terraces", "ruined_hill"]
MOUTH_SHAPES = ["straight", "turn", "t"]          # an end square by a room has no outdoor side: never a mouth
CAVE_KINDS = ["battle", "elite", "miniboss"]
VARIANTS = 2
TITLES = {
    "battle": ["The Hollow Ring", "The Split Mesa"],
    "elite": ["The Fallen Slabs", "The Sinking Well"],
    "miniboss": ["The Heart of the Mountain", "The Dry Rift"],
}


def _noise(name, salt, x, z, n):
    return M.hsh(name, salt, x, z) % n


def _out(folder):
    S.OUT = os.path.join(M.OUT, folder)
    os.makedirs(S.OUT, exist_ok=True)


def _at(s, model, x, z, level, yaw=0):
    """A kit model whose zero is the walking surface of `level` (a deck's piece, a tunnel's timbers)."""
    ground = s.h.get((x, z), 0)
    stem = "map_%s_at%d_%d" % (model, level, ground)
    M.write_prop(os.path.join(S.PROPS, stem + ".tscn"), "res://scripts/explore/synty_prop.gd", stem.title().replace("_", ""),
                 [("kind", S.DECOR), ("footprint", M.vec_array([(0, 0)])),
                  ("pieces", json.dumps([["res://art/kit/props/map/%s.gltf" % model, {}, "", 0.0, (level - ground) * M.STEP / M.KIT_SCALE, 0.0, 0]])),
                  ("piece_scale", repr(M.KIT_SCALE))])
    s.props.append(("res://scenes/explore/props/%s.tscn" % stem, (x, z), yaw, "%s%d" % (stem.title().replace("_", ""), len(s.props))))


def _flat(s, model, x, z, yaw=0):
    """A kit model lying on its tile's ground, walked over (moss, ferns)."""
    write_structure_prop(model, 1)
    s.props.append(("res://scenes/explore/props/map_%s_1.tscn" % model, (x, z), yaw, "%s%d" % (model.title().replace("_", ""), len(s.props))))
    s.taken.add((x, z))


def _stand(s, model, x, z, yaw=0):
    """A kit model on its tile's ground, blocking it."""
    if (x, z) in s.h and (x, z) not in s.taken and (x, z) not in s.reserved and (x, z) not in s.road and (x, z) not in s.blocked:
        solid(s, [(x, z)])
        write_structure_prop(model, 1)
        s.props.append(("res://scenes/explore/props/map_%s_1.tscn" % model, (x, z), yaw, "%s%d" % (model.title().replace("_", ""), len(s.props))))


def _rock(name, x, layer, z):
    """The cave's stone is never one texture (owner, 2026-12-02): cave, cavern and plain stone in patches, a slab to a patch."""
    band = layer // 2   # one strata band: its own smooth noise, long along x and z, so a patch is a seam of the grain, not a square

    def lat(i, j):
        return (M.hsh(name, "grain", i + band * 17, j + band * 5) % 100) / 100

    fx, fz = x / 7.0 + band * 0.37, z / 4.0 + band * 0.61
    i, j = int(fx // 1), int(fz // 1)
    tx, tz = fx - i, fz - j
    tx, tz = tx * tx * (3 - 2 * tx), tz * tz * (3 - 2 * tz)
    v = (lat(i, j) * (1 - tx) + lat(i + 1, j) * tx) * (1 - tz) + (lat(i, j + 1) * (1 - tx) + lat(i + 1, j + 1) * tx) * tz
    return Blocks.CAVE if v < 0.38 else (Blocks.CAVERN if v > 0.62 else Blocks.STONE)


def _lay(s, h, skin, tunnels, roof, holes=(), name=None):
    """The blocks: each tile a column of rock to its height under its skin; tunnels cut through the rock from their floor up to `roof`
    (a number, or {cell: number}); `holes` are (x, layer, z) cubes cut out afterwards."""
    b = Blocks()
    for (x, z), top in h.items():
        for layer in range(top + 1):
            b.put(x, layer, z, _rock(name, x, layer, z) if name else Blocks.STONE)
        b.put(x, top, z, skin[(x, z)])
    for (x, z), floor in tunnels.items():
        for layer in range(floor + 1, floor + 4):
            b.cut(x, layer, z)
        for layer in range(floor + 4, (roof.get((x, z), 99) if isinstance(roof, dict) else roof) + 1):
            b.put(x, layer, z, _rock(name, x, layer, z) if name else Blocks.STONE)
    for x, layer, z in holes:
        b.cut(x, layer, z)
    s.use_blocks(b)
    s.h = b.ground()
    for c in s.h:
        if skin.get(c) == Blocks.GRASS:
            s.surfaces[c] = "grass"
        elif skin.get(c) == Blocks.DRY:
            s.surfaces[c] = "dry"
    return b


# --- the caves -----------------------------------------------------------------------------------------------------------------
def _open_walls(h, skin, tunnels, size, FLOOR, ROCK, name):
    """So the inside can be seen (owner, 2026-12-02: follow the drowned abbey; carve the sides for real, leave the columns at the corners, keep
    the wall over the top, and make it natural). Every side is cut away from the floor up to a lintel, all along it, the exit tunnels
    included, but nothing is cut with a ruler: the corner columns are of different sizes with ragged edges, the lintel is thick here and
    thin there and drips rock teeth, stumps of rock stand at the foot, and a broken pier is left here and there. The exit strips stay flat.
    Returns the cubes to cut, where the stalactites hang (x, z, level) and the rock of the wall's foot stands (x, z)."""
    W, D = size if isinstance(size, tuple) else (size, size)   # a room need not be square
    TOP = ROCK - 2                                           # the thinnest lintel is two layers
    hs = lambda salt, x, z: M.hsh(name, salt, x, z)
    corner = [2] * 4                                          # the corner columns: two tiles, ragged by one more here and there
    exit_zone = {(x + dx, z + dz) for (x, z) in tunnels for dx in range(-2, 3) for dz in range(-2, 3)}
    holes, hanging, foot = [], [], []
    for x in range(W):
        for z in range(D):
            if min(x, z, W - 1 - x, D - 1 - z) > 3 or not (h.get((x, z), 0) >= ROCK or (x, z) in tunnels):
                continue
            wob = hs("edge", x, z) % 2 if hs("edge ok", x // 2, z // 2) % 2 else 0   # ragged inner edges
            in_corner = ((x < corner[0] + wob and z < corner[0] + wob) or (x >= W - corner[1] - wob and z < corner[1] + wob)
                         or (x < corner[2] + wob and z >= D - corner[2] - wob) or (x >= W - corner[3] - wob and z >= D - corner[3] - wob))
            if in_corner:
                continue
            free = (x, z) not in exit_zone
            top = TOP - hs("lintel", x // 3, z // 3) % 5        # the lintel's underside steps up and down: two to six layers thick
            if free and hs("tooth", x, z) % 4 == 0:
                top -= 2 + hs("tooth depth", x, z) % 4                                         # a tooth of rock hanging from it
            base = FLOOR + 1
            if free and min(x, z, W - 1 - x, D - 1 - z) <= 2 and hs("stump", x, z) % 3 == 0:
                base += 1 + hs("stump height", x, z) % 4         # a stump of rock at the foot of the wall
            if free and hs("pier", x // 2, z // 2) % 7 == 0 and min(x, z, W - 1 - x, D - 1 - z) <= 3:
                base = FLOOR + 4 + hs("pier top", x // 2, z // 2) % 6   # a broken pier: the wall stands to here, then the gap under the lintel
                base = min(base, top)
            for layer in range(base, top + 1):
                holes.append((x, layer, z))
            if base < top:
                if hs("stalactite", x, z) % 3 == 0:
                    hanging.append((x, z, top))
                if free and base == FLOOR + 1 and min(x, z, W - 1 - x, D - 1 - z) <= 2 and hs("foot", x, z) % 3 == 0:
                    foot.append((x, z))
    return holes, hanging, foot


def _arch(h, skin, name, FLOOR, ROCK, c):
    """The photo's diorama, grown out of the cave instead of set down in it (owner: it looked placed, not natural): a tower that rises out of
    the west wall in a ragged slope with overhanging slabs, a massif that rises out of the east wall to a broad ledge over a cave mouth, and a
    curved arch between them with rubble at the feet of all three. Returns the cubes to cut."""
    hs = lambda salt, x, z: M.hsh(name, salt, x, z)
    holes = []
    def put(x, z, lv):
        if (x, z) in h and h[(x, z)] < ROCK:
            h[(x, z)], skin[(x, z)] = lv, Blocks.STONE
    def gap(x, z, a, b):
        holes.extend((x, layer, z) for layer in range(FLOOR + a, FLOOR + b + 1))
    def strata(x, z, hh, t):                                  # layered slate: every second two-layer slab is cut back, deeper in some seams than others
        for k in range(1, (hh - FLOOR) // 2, 2):
            if t < 0.3 + (hs("seam", k, 0) % 25) / 100 + (hs("seamrag", x, z) % 10) / 100 and 2 * k + 1 < hh - FLOOR:
                gap(x, z, 2 * k + 1, 2 * k + 2)
    def reach(x, z, cx, cz, rx, rz):                          # 1 at the centre, 0 at a ragged edge
        return 1 - (((x - cx) / rx) ** 2 + ((z - cz) / rz) ** 2) ** 0.5 + (hs("rag", x, z) % 100 - 50) / 500
    for x in range(3, 16):                                    # the tower, out of the west wall
        for z in range(3, 17):
            t = reach(x, z, 3, 9, 7.5, 6.5)
            if t <= 0:
                continue
            hh = FLOOR + 1 + int(14 * t ** 0.7)
            put(x, z, min(hh, ROCK - 3))
            strata(x, z, hh, t)
    LEDGE = FLOOR + 5
    for x in range(14, 22):                                   # the massif, out of the east wall: a slope to a broad ledge, a cave mouth under its front
        for z in range(3, 17):
            t = reach(x, z, 22, 8, 8.0, 7.0)
            if t <= 0:
                continue
            raw = FLOOR + 1 + int(9 * t ** 0.8)
            hh = LEDGE + (hs("back", x, z) % 3 if z <= 5 else 0) if raw >= LEDGE else raw
            put(x, z, hh)
            if hh >= LEDGE and z >= 11 and x >= 18:
                gap(x, z, 1, 3)                               # the cave mouth, open to the south under the ledge
            else:
                strata(x, z, hh, t)
    for x in range(8, 15):                                    # the arch, from the tower's flank to the massif's: thin at the crown
        rise = int(8 * max(0.0, 1 - ((x - 11) / 3.4) ** 2) ** 0.5)
        for z in (7, 8, 9, 10, 11):
            if z in (7, 11) and (hs("archrag", x, z) % 3 or not 9 <= x <= 13):
                continue                                      # ragged edges, thicker at the crown
            put(x, z, FLOOR + 6 + rise + 3)
            if 8 <= z <= 10:
                gap(x, z, 1, 6 + rise)
    for x in (14, 15):                                        # the buttress where it lands
        for z in (8, 9, 10):
            put(x, z, ROCK - 6 if x == 14 else FLOOR + 10)
    for x in range(3, 22):                                    # rubble about the feet: a step of loose rock
        for z in range(3, 22):
            near = any(0 < h.get((x + dx, z + dz), 0) - h.get((x, z), 0) > 3 and h.get((x + dx, z + dz), 0) < ROCK
                       for dx in (-1, 0, 1) for dz in (-1, 0, 1))
            if near and h.get((x, z), 0) == FLOOR and hs("rubble", x, z) % 2 == 0:
                put(x, z, FLOOR + 1)
    return holes


def cave(region, kind, n):
    name = "mountain_%s_%d" % (kind, n + 1)
    title = TITLES[kind][n % len(TITLES[kind])]
    size = 25 if kind != "miniboss" else 27
    m = S.Map(name, size, region, kind, title, "dusk")
    s = m.s
    s.d = size
    s.setting = "indoor_mountain"
    if region != "ruined_hill":
        name += "c"                                       # both regions share a plan; the noise (stone patches, rubble, ruins) differs
    ROCK, FLOOR = 22, 4
    c = size // 2
    h, skin = {}, {}
    for x in range(size):
        for z in range(size):
            edge = min(x, z, size - 1 - x, size - 1 - z)
            wall = 3 + (_noise(name, "wall", x // 2, z // 2, 3) == 0)   # the rock ring, thicker in places
            if edge < wall:
                h[(x, z)], skin[(x, z)] = ROCK, Blocks.STONE
            else:
                lv = FLOOR + (1 if _noise(name, "floor", x // 3, z // 3, 5) == 0 else 0)
                h[(x, z)], skin[(x, z)] = lv, _rock(name, x, lv, z)   # no grass in a cave: patches of cave stone
    # raised shelves of rock, a pillar or two to the roof, a pool in a low corner
    arch = False                                          # replaced by a plan (owner, 2026-12-02); was elite 0: owner's photo of a hand-made rock diorama: a tower, a massif, an arch between
    plan = {("battle", 0): CL.ring, ("battle", 1): CL.mesa, ("elite", 0): CL.slabs, ("elite", 1): CL.well, ("miniboss", 0): CL.layered, ("miniboss", 1): CL.rift}.get((kind, n))
    k = types.SimpleNamespace(h=h, skin=skin, F=FLOOR, R=ROCK, size=size, c=c, cubes=[], pool=[], props=[], solid=[], falls=[], keep_wall=[], dais=True, altar=True, exit_level={}, exits=s.exits, clear=set(), holes=[], no_props=False, rag_windows=False, ledges=[],
                              rock=lambda x, lv, z: _rock(name, x, lv, z), hs=lambda salt, x, z: M.hsh(name, salt, x, z))
    if plan:
        plan(k)                                           # its own plan: no random shelves, pillars or pool
    special = arch or plan is not None
    for i in range(0 if special else 3):
        sx = 6 + _noise(name, "shelf x", i, 0, size - 12)
        sz = 6 + _noise(name, "shelf z", i, 0, size - 12)
        for x in range(sx, sx + 3):
            for z in range(sz, sz + 2):
                if (x, z) in h and h[(x, z)] < ROCK:
                    h[(x, z)], skin[(x, z)] = FLOOR + 2, Blocks.STONE
        for x in range(sx - 1, sx + 4):                  # a step up onto it
            if (x, sz + 2) in h and h[(x, sz + 2)] < ROCK:
                h[(x, sz + 2)] = FLOOR + 1
    pillars = []
    for i in range(0 if special else 2 if kind != "miniboss" else 4):
        px = 7 + _noise(name, "pillar x", i, 0, size - 14)
        pz = 7 + _noise(name, "pillar z", i, 0, size - 14)
        if abs(px - c) + abs(pz - c) > 3:
            h[(px, pz)], skin[(px, pz)] = ROCK, Blocks.STONE
            pillars.append((px, pz))
    pool = list(k.pool)
    qx, qz = (5, 5) if n % 2 == 0 else (size - 8, 5)
    for x in range(qx, qx + 3 if not special else qx):
        for z in range(qz, qz + 2 + (kind == "miniboss")):
            if h.get((x, z), ROCK) < ROCK:
                h[(x, z)], skin[(x, z)] = 1, Blocks.STONE
                pool.append((x, z))
    if kind == "miniboss" and k.dais:                    # the heart: a round dais in the middle, a few steps up
        for x in range(c - 2, c + 3):
            for z in range(c - 2, c + 3):
                if abs(x - c) + abs(z - c) <= 3:
                    h[(x, z)], skin[(x, z)] = FLOOR + 2, Blocks.STONE
        for x, z in ((c, c - 3), (c, c + 3), (c - 3, c), (c + 3, c)):
            h[(x, z)] = FLOOR + 1
    arch_holes = _arch(h, skin, name, FLOOR, ROCK, c) if arch else []
    # the tunnels: through the ring at each exit, level with the floor, rock over them
    tunnels = {}
    for ex in s.exits:
        for cell in s.exits[ex] + s.entries[ex]:
            side = ex[0]
            x, z = cell
            for step in range(6):
                t = {"N": (x, z + step), "S": (x, z - step), "W": (x + step, z), "E": (x - step, z)}[side]
                if h.get(t, 0) >= ROCK:
                    lv = k.exit_level.get(ex, FLOOR)                # a way in reaches the floor it opens on
                    tunnels[t] = lv
                    h[t], skin[t] = lv, Blocks.STONE
    for (x, z), kind_of in list(skin.items()):            # every plain stone top becomes a patch of cave stone
        if kind_of == Blocks.STONE:
            skin[(x, z)] = _rock(name, x, h[(x, z)], z)
    holes, hanging, foot = _open_walls(h, skin, tunnels, size, FLOOR, ROCK, name)
    holes = [q for q in holes if not any(x0 <= q[0] <= x1 and z0 <= q[2] <= z1 for x0, x1, z0, z1 in k.keep_wall)]
    holes = [q for q in holes if q[1] > tunnels.get((q[0], q[2]), -1)]   # never cut a raised tunnel's floor away
    if k.rag_windows:
        holes = CL.rag_windows(k, holes, tunnels)
    cut_set = set(holes)
    for (cx, layer, cz), (wx, wz) in k.ledges:            # a ledge stands out from rock, never from an opening's empty air
        if (wx, layer, wz) not in cut_set and layer <= h.get((wx, wz), 0):
            k.cubes.append((cx, layer, cz))   # a wall left whole behind a fall
    b = _lay(s, h, skin, tunnels, ROCK, holes + arch_holes + [q for q in k.holes if (q[0], q[2]) not in tunnels], name)
    if k.cubes:                                           # ribs and arches overhead
        for x, layer, z, *kind_of in k.cubes:
            b.put(x, layer, z, kind_of[0] if kind_of else _rock(name, x, layer, z))
        s.use_blocks(b)
    carved = {(x, z) for x, _, z in holes}
    t = S.Tools(m, name, None) if hasattr(S, "Tools") else None
    s.reserved |= k.clear                                 # the plan's ramps stay open: no dressing lands on them
    solid(s, pool + k.solid)
    for p in pool:                                        # water at the lowest level hangs from level 1; a terrace pool is drawn from its own height
        if h[p] == 1:
            S_hang(s, "c_pc_water1", *p)
        else:
            _at(s, "c_fq_water", p[0], p[1], h[p] - 2)
    if kind == "miniboss" and k.altar:                   # the altar at the heart, placed first so nothing lands on it
        solid(s, [(x, z) for x in (c - 1, c, c + 1) for z in (c - 1, c)])
        write_structure_prop("c_wf_shrine", 1)
        s.props.append(("res://scenes/explore/props/map_c_wf_shrine_1.tscn", (c, c), 0, "WfShrine%d" % len(s.props)))
    if k.no_props:                                        # the plan's landform is still being polished (owner, 2026-12-02): no dressing yet
        s.arena_c = (c, c + 3)
        m.finish(s.arena_c, arena_r=3, planting=False)
        return
    # the cave's dressing: stalagmites, braziers (someone lives here), glowing moss, ferns by the pool, moss hanging down the walls
    for i in range(7 if kind != "battle" else 5):
        x, z = 4 + _noise(name, "mite x", i, 0, size - 8), 4 + _noise(name, "mite z", i, 0, size - 8)
        if h.get((x, z), ROCK) < ROCK and abs(x - c) + abs(z - c) > 3:
            _stand(s, "c_wf_stalagmite", x, z, i % 4)
    for i in range(3 if kind == "battle" else 5):        # crystals are banned (explore_test BANNED): braziers light the caves
        x, z = 4 + _noise(name, "crys x", i, 0, size - 8), 4 + _noise(name, "crys z", i, 0, size - 8)
        if h.get((x, z), ROCK) < ROCK and (x, z) in s.h and (x, z) not in s.taken and (x, z) not in s.reserved:
            refused = m.refused
            m.put("brazier", x, z)                       # quietly skipped where it does not fit
            m.refused = refused
    for (x, z), lv in sorted(s.h.items()):
        if lv >= ROCK or (x, z) in s.taken or (x, z) in s.reserved or (x, z) in s.blocked:
            continue
        r = M.hsh(name, "green", x, z) % 100
        by_pool = any((x + dx, z + dz) in pool for dx in (-1, 0, 1) for dz in (-1, 0, 1))
        if by_pool and r < (60 if len(pool) < 40 else 22):   # a lake does not need a fern at every step
            _flat(s, "c_wf_ferns", x, z, r % 4)
        elif r < 7:
            _flat(s, "c_wf_glowmoss", x, z, r % 4)
        elif r < 30:
            for (dx, dz), yaw in (((0, -1), 0), ((-1, 0), 1), ((0, 1), 2), ((1, 0), 3)):
                if s.h.get((x + dx, z + dz), 0) >= ROCK and (x + dx, z + dz) not in tunnels and (x + dx, z + dz) not in carved:   # a wall still whole to its top
                    _at(s, "c_wf_wallmoss", x, z, ROCK, yaw)
                    break
    for x, z, level in hanging:                          # rock hangs from the lintel
        _at(s, "c_wf_stalactites", x, z, level, M.hsh(name, "stal yaw", x, z) % 4)
    for x, z, top in k.falls:                             # a stream of falling water: one-tile slices, each see-through when it hides a unit
        model = "c_wf_slice_" + "abcd"[min(3, max(0, round((150 - top) / 8)))]
        stem = "map_%s_fade" % model
        M.write_prop(os.path.join(S.PROPS, stem + ".tscn"), "res://scripts/explore/synty_prop.gd", stem.title().replace("_", ""),
                     [("kind", S.DECOR), ("footprint", M.vec_array([(0, 0)])),
                      ("pieces", json.dumps([["res://art/kit/props/map/%s.gltf" % model, {}, "", 0.0, 0.0, 0.0, 0]])),
                      ("piece_scale", repr(M.KIT_SCALE)), ("fade_extent", "Vector2(1.2, %.1f)" % (top / 16.0))])
        s.props.append(("res://scenes/explore/props/%s.tscn" % stem, (x, z), 0, "%s%d" % (stem.title().replace("_", ""), len(s.props))))
    for kind_of, model, x, z, *rest in k.props:           # the plan's own dressing
        if (x, z) not in s.h or (x, z) in s.taken or (x, z) in s.reserved or (x, z) in s.blocked:
            continue
        if kind_of == "at":
            _at(s, model, x, z, rest[0], M.hsh(name, "plan yaw", x, z) % 4)
        elif kind_of == "flat":
            _flat(s, model, x, z, M.hsh(name, "plan yaw", x, z) % 4)
        else:
            refused = m.refused
            m.put(model, x, z)
            m.refused = refused
    rocks = ["c_crag_a", "c_crag_b", "c_boulder_a", "c_boulder_b", "c_scree_a", "c_scree_b"]
    for x, z in foot:                                    # and has fallen at the wall's foot
        _stand(s, rocks[M.hsh(name, "rock", x, z) % len(rocks)], x, z, M.hsh(name, "rock yaw", x, z) % 4)
    scatter_cover(s, grass_share=0.0, stone_share=0.05)
    s.arena_c = (c, c + 3)
    m.finish(s.arena_c, arena_r=3, planting=False)


def S_hang(s, model, x, z, yaw=0):
    """A kit model whose zero is the plane of level 1 (water laid over its bed)."""
    level = s.h.get((x, z), 0)
    write_structure_prop(model, level)
    s.props.append(("res://scenes/explore/props/map_%s_%d.tscn" % (model, level), (x, z), yaw, "%s%d" % (model.title().replace("_", ""), len(s.props))))


# --- the mouths ----------------------------------------------------------------------------------------------------------------
# Six cave mouths, one per road shape and variant, each in its own natural landscape from Pinterest references the owner picked
# (2026-12-03; the list is in the session notes, cave_mouth_terrain_picks.md). The landscape fills the whole map first; the cave is cut
# into it last (MOUTH_CUT), once the owner has approved the landscape. No built structure.
# The mountain fills the north; the north exit will be a tunnel through it at x 9-11. Both regions share the six.
MOUTH_CUT = False
MOUTH_PLANS = {}


def _mouth_plan(shape, n, title):
    def wrap(f):
        MOUTH_PLANS[(shape, n)] = (f, title)
        return f
    return wrap


def _hollow(k, cells, floor, head, drip=0):
    """A mouth cut into the rock: each cell's ground drops to `floor`, the rock above stays from floor + head(x, z) up to where it stood.
    `drip`: one in `drip` cells hangs a stalactite one level lower (never under three levels of air)."""
    for x, z in cells:
        top, air = k.h[(x, z)], head(x, z)
        k.cubes += [(x, layer, z) for layer in range(floor + air + 1, top + 1)]
        if drip and air >= 4 and top > floor + air and _noise(k.name, "drip", x, z, drip) == 0:
            k.cubes.append((x, floor + air, z))
        k.h[(x, z)], k.skin[(x, z)] = floor, Blocks.STONE


def _ellipse(x, z, cx, cz, rx, rz):
    return ((x - cx) / rx) ** 2 + ((z - cz) / rz) ** 2


def _vn(name, salt, x, z, sx, sz):
    """Smooth value noise, 0..1, in cells of sx by sz tiles: organic edges and crowns."""
    fx, fz = x / sx, z / sz
    i, j = math.floor(fx), math.floor(fz)
    tx, tz = fx - i, fz - j
    tx, tz = tx * tx * (3 - 2 * tx), tz * tz * (3 - 2 * tz)

    def lat(a, b):
        return (M.hsh(name, salt, a, b) % 1000) / 1000
    return (lat(i, j) * (1 - tx) + lat(i + 1, j) * tx) * (1 - tz) + (lat(i, j + 1) * (1 - tx) + lat(i + 1, j + 1) * tx) * tz


def _water(k, cells):
    """Still water at level 1 (c_pc_water1 over a bed one cube deep)."""
    for q in cells:
        if q in k.h and q not in k.pool:
            k.h[q], k.skin[q] = 1, Blocks.STONE
            k.pool.append(q)


def _falls(k, cells):
    """Falls off a cliff into water at its foot: each (x, z) is a level-1 water tile, the tile north of it a level-10 pond on the cliff top
    (c_pc_water10, c_pc_fall_lo). Pond tiles may be given beforehand in k.pond10; every dry tile around a pond is raised to hold it."""
    for x, z in cells:
        _water(k, [(x, z)])
        if (x, z - 1) not in k.pond10:
            k.pond10.append((x, z - 1))
        k.drops.append((x, z))
    for q in k.pond10:
        k.h[q], k.skin[q] = 10, Blocks.STONE
    for (x, z) in k.pond10:
        for q in ((x + 1, z), (x - 1, z), (x, z - 1), (x, z + 1), (x + 1, z - 1), (x - 1, z - 1)):
            if q in k.h and q not in k.pond10 and q not in k.drops:
                k.h[q] = max(k.h[q], 12)


def _lane(W, *pts):
    """A path two wide along a line of points."""
    out = set()
    for (ax, az), (bx, bz) in zip(pts, pts[1:]):
        n = max(abs(bx - ax), abs(bz - az))
        for i in range(n + 1):
            x, z = round(ax + (bx - ax) * i / n), round(az + (bz - az) * i / n)
            out |= {(x, z), (x + 1, z), (x, z + 1), (x + 1, z + 1)}
    return {c for c in out if 0 <= c[0] < W and 0 <= c[1] < W}


def _plant_rock(s, name, rock, path, vines=True, ferns=True):
    """Pines on the crowns' edges (blocking), ferns on the tops and ledges (walked over), moss down the faces. `rock`: (x, z) ->
    (bottom, top) of every column that stands up out of the ground; `path`: cells never given a pine."""
    W = s.d
    SIDES = (((0, -1), 0), ((-1, 0), 1), ((0, 1), 2), ((1, 0), 3))
    for (x, z), (bot, t) in sorted(rock.items()):
        if (x, z) in s.taken:
            continue
        here = (x, z) if bot == 0 else (x + 1000, z)
        r = M.hsh(name, "plant", x, z) % 100
        edge = any(rock.get((x + dx, z + dz), (0, 0))[1] < t - 3 for (dx, dz), _ in SIDES)
        if (x, z) not in path and edge and r < 14:
            _at(s, "cliff_pine", x, z, t, r % 4)
            solid(s, [here])
        elif ferns and r < (18 if (x, z) in path else 32):
            _at(s, "c_wf_ferns", x, z, t, r % 4)
    for x in range(W):
        for z in range(W):
            if (x, z) in rock:
                continue
            for (dx, dz), yaw in SIDES:
                face = rock.get((x + dx, z + dz))
                if not face:
                    continue
                bot, t = face
                floor = max(bot, s.h.get((x, z), 0)) + 9
                for lv in range(t, floor - 1, -10):
                    if vines and M.hsh(name, "moss", x, z, lv) % 3 == 0:
                        _at(s, "c_wf_wallmoss", x, z, lv, yaw)


@_mouth_plan("straight", 0, "The Falls Cirque")
def _m_cirque(m, s, name):
    """Pinterest 1, 94, 89: a cirque of green cliffs, terraced, round a lagoon; water falls in two stages from a hanging pool (17) on the
    north wall to a pond (10) and on into the lagoon (1). A pinnacle stands in the lagoon, its foot narrow, its ledge spiralling to its
    crown (18); a natural arch joins it to a ledge that climbs the west wall from the meadow. A brow of rock hangs over the north shore,
    where the cave will open (x 9-11) beside the lower fall. The lagoon drains south past the road. Built block by block (direct)."""
    W, G, BED = s.d, 2, 1
    b = Blocks()
    pool = [(x, z) for x in range(5, 8) for z in range(1, 4)]
    pond = [(x, z) for x in range(5, 8) for z in (4, 5)]
    shelf = {(x, z) for x in range(9, 14) for z in (5, 6)}            # the north shore, under the brow: the cave's floor
    ledge = {(3, z): 3 + 19 - z for z in range(9, 20)}                # up the west wall, one level a tile
    arch = [(x, 9) for x in range(4, 8)]
    stream = {(x, z) for x in (5, 6) for z in range(14, W)}
    shore = {(x, z) for x in range(14, 17) for z in range(5, 14)}
    meadow = {(x, z) for x in range(4, 17) for z in range(14, W)} - stream
    basin = {(x, z) for x in range(4, 14) for z in range(6, 14)} - shelf
    tunnel = {(x, z) for x in range(9, 12) for z in range(0, 5)} | {(12, 3), (12, 4), (13, 4)}
    open_ = set(pool) | set(pond) | shelf | set(ledge) | stream | shore | meadow | basin

    # the pinnacle: narrow at its foot, widening in bands to its crown, its ledge from the arch (west) round by the south to the crown
    rock, ledges = {}, set()
    cx, cz, r0, r1, top, core_r, ring_r, a0, sweep, L0, L1, salt = 10, 10, 1.5, 2.6, 26, 1.0, 2.5, 153, 330, 13, 25, 1.9
    for (x, z) in sorted(basin):
        r = math.hypot(x - cx, z - cz)
        if r > ring_r + 0.8:
            continue
        ang = (math.degrees(math.atan2(-(z - cz), x - cx)) + 360) % 360
        prog = (ang - a0) % 360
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
            rock[(x, z)] = (bot, t)
            if t < top:
                ledges.add((x, z))

    # the walls: a range of separate peaks round the cirque, sheer to 30 in the north, saddles between them low enough to show the
    # peaks apart from every side; the ring never drops below a saddle (14 north, 8 south)
    peaks = ((2, 2, 2.2, 30), (10, 1, 2.4, 30), (17, 2, 2.0, 28), (19, 8, 1.8, 24), (18, 14, 1.6, 20), (19, 19, 1.4, 14),
             (1, 9, 1.8, 26), (1, 15, 1.6, 20), (1, 20, 1.2, 14))

    def wall(x, z):
        v = 8 + 6 * (1 - z / 20) + 2 * _vn(name, "saddle", x, z, 3, 3)
        for px, pz, core, tp in peaks:
            d = math.hypot(x - px, z - pz) * (0.85 + 0.3 * _vn(name, "flank", x, z, 2, 2))
            v = max(v, tp - 5 * max(0.0, d - core))
        return max(8, min(30, 2 * round(v / 2)))
    h = {}
    for x in range(W):
        for z in range(W):
            if (x, z) not in open_:
                h[(x, z)] = wall(x, z)
                inner = any((x + dx, z + dz) in open_ and (x + dx, z + dz) not in ledge for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1)))
                if inner and _vn(name, "step", x, z, 3, 3) > 0.62:
                    h[(x, z)] -= 8                                     # a grassy shelf part way up the face
                if x <= 2 and 9 <= z <= 19:
                    h[(x, z)] = max(h[(x, z)], ledge[(3, z)] + 5)      # the wall stands over its ledge
                if (x, z) in tunnel:
                    h[(x, z)] = max(h[(x, z)], 20)
    for (x, z) in list(h):                                             # the pool's banks, the pond's rim
        if any((x + dx, z + dz) in pool for dx in (-1, 0, 1) for dz in (-1, 0, 1)):
            h[(x, z)] = max(h[(x, z)], 18)
    for q in ((4, 4), (4, 5), (8, 4), (8, 5)):
        h[q] = 12
    walls = dict(h)
    for c, lv in ledge.items():
        h[c] = lv
    way = {(x, z) for x in (10, 11) for z in range(15, W)} | {(x, z) for x in range(10, 16) for z in (14, 15)}         | {(x, z) for x in (14, 15) for z in range(5, 14)} | {(x, z) for x in range(9, 14) for z in (5, 6)} | {(x, 0) for x in range(9, 12)}
    for c in shelf | shore | meadow:
        h[c] = G if c in way else G + (1 if c in shore and c[0] == 16 else 0) + (1 if c in meadow and (c[0] in (4, 16) or c[1] == 14) else 0)
    for c in pool:
        h[c] = 17
    for c in pond:
        h[c] = 10
    water = stream | {c for c in basin if rock.get(c, (1, 0))[0] != 0}
    for c in water:
        h[c] = BED

    def wet(c):
        return any((c[0] + dx, c[1] + dz) in water for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1)))
    road = way | set(s.exits["S0"]) | set(s.entries["S0"]) | set(s.exits["N0"]) | set(s.entries["N0"])
    for (x, z), lv in h.items():
        low = min(h.get((x + dx, z + dz), lv) for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1)))
        if (x, z) in road:
            skin = Blocks.ROAD
        elif (x, z) in water or (x, z) in pool or (x, z) in pond or (x, z) in shelf or (x, z) in ledge:
            skin = Blocks.STONE
        elif (x, z) in shore or (x, z) in meadow:
            skin = Blocks.DRY if wet((x, z)) else Blocks.GRASS
        else:
            skin = Blocks.STONE if lv - low >= 4 and _vn(name, "lip", x, z, 2, 2) < 0.6 else Blocks.GRASS
        for layer in range(lv + 1):
            b.put(x, layer, z, Blocks.STONE)
        b.put(x, lv, z, skin)
    for (x, z), (bot, t) in rock.items():
        for layer in range(bot, t + 1):
            b.put(x, layer, z, Blocks.STONE)
        b.put(x, t, z, Blocks.STONE if (x, z) in ledges else Blocks.GRASS)
    for x, z in arch:                                                  # thick where it springs, thin at its crown
        for layer in range(9 if x in (4, 7) else 11, 14):
            b.put(x, layer, z, Blocks.STONE)
    brow = [(x, 5) for x in range(9, 14)] + [(x, 6) for x in range(10, 13)]
    for x, z in brow:                                                  # the brow over the north shore
        for layer in range(15 if z == 5 else 19, 25):
            b.put(x, layer, z, Blocks.STONE)
        b.put(x, 24, z, Blocks.GRASS)
    # the cave: a natural mouth in the foot of the north peak, tall and ragged where it opens under the brow, lower inside, the
    # north exit at its far end. Three wide, a fourth tile bitten out of the face on the east.
    head = {(x, z): (7 if x == 10 else 6) for (x, z) in tunnel}
    for x, air in ((9, 8), (10, 10), (11, 10), (12, 9), (13, 6)):
        head[(x, 4)] = air
    for x, air in ((9, 7), (10, 9), (11, 8), (12, 6)):
        head[(x, 3)] = air
    for (x, z), air in head.items():
        for layer in range(G + 1, G + air + 1):
            b.cut(x, layer, z)
        b.put(x, G, z, Blocks.ROAD)
    road |= set(head)
    s.use_blocks(b)
    s.h = b.ground()
    s.road |= road
    for (x, z), lv in s.h.items():
        kind = b.get((x, lv, z))
        if kind == Blocks.GRASS:
            s.surfaces[(x, z)] = "grass"
        elif kind == Blocks.STONE:
            s.surfaces[(x, z)] = "stone"

    # the waters: the lagoon and its stream, the pond, the pool, the two falls between
    lagoon = sorted(c for c in water)
    for cells, model in ((pool, "c_pc_water17"), (pond, "c_pc_water10"), (lagoon, "c_pc_water1")):
        solid(s, cells)
        for c in cells:
            S_hang(s, model, *c)
    for x in range(5, 8):
        S_hang(s, "c_pc_fall_hi", x, 4)
        S_hang(s, "c_pc_fall_lo", x, 6)
    solid(s, sorted((x + 1000, z) for x, z in brow + list(head)))       # the rock over the cave is not walked

    # the planting: pines on the crowns' edges, ferns on the tops and ledges, moss down the faces, reeds and stones on the shore
    for c, lv in walls.items():
        rock.setdefault(c, (0, lv))
    for c, lv in ledge.items():
        rock[c] = (0, lv)
    _plant_rock(s, name, rock, ledges | set(ledge) | set(arch) | s.reserved | set(head))
    for c in sorted(shore | meadow | shelf):
        if c in s.taken or c in road or not wet(c):
            continue
        r = M.hsh(name, "shore", *c) % 6
        if r < 2:
            refused = m.refused
            m.put("reeds_01", *c)
            m.refused = refused
        elif r == 2 and c not in shelf:
            _stand(s, ("c_boulder_a", "c_scree_a")[M.hsh(name, "stone", *c) % 2], *c, M.hsh(name, "yaw", *c) % 4)
    s.arena_c = (12, 16)


_m_cirque.direct = True
_m_cirque.cut = True                                                    # its cave is cut: the owner asked to see it (2026-12-03)


@_mouth_plan("straight", 1, "The Leaning Tiers")
def _m_tiers(m, s, name):
    """Pinterest 320, 319, 102: the mountain's face in the north a crag of standing columns, 20 to 30, grassy ledges at its foot; the
    cave opens in it, tall and ragged. South of it the slope falls away broken into a field of grass-topped pillars, tall by the crag and
    short by the meadow, their crowns leaning west over the road (319). In the west a high plateau whose pale face juts out over the
    road in a prow (102). The road climbs from the south exit between the pillars and under the prow to the cave. No water."""
    W = s.d
    b = Blocks()

    def g(z):                                                          # the slope: 2 by the meadow, 7 at the crag's foot
        return 2 + max(0, 17 - z) // 3
    way = {(x, z) for z in range(0, W) for x in ((8, 9, 10) if 10 <= z <= 14 else (9, 10, 11))}
    meadow = {(x, z) for x in range(6, 13) for z in range(15, W)}
    head = {}                                                          # the cave: a mouth five wide and up to twelve high, a passage behind
    for x, air in ((8, 8), (9, 11), (10, 12), (11, 11), (12, 8)):
        head[(x, 4)] = air
    for x, air in ((8, 6), (9, 9), (10, 10), (11, 9), (12, 6)):
        head[(x, 3)] = air
    for z in range(0, 3):
        head.update({(9, z): 7, (10, z): 8, (11, z): 7})
    h, top_skin, rock = {}, {}, {}
    for x in range(W):
        for z in range(W):
            h[(x, z)] = g(z)
    for x in range(W):                                                 # the crag: one standing column a tile
        for z in range(0, 5):
            t = 20 + 2 * (M.hsh(name, "column", x, z) % 6)
            if 7 <= x <= 13:
                t = max(t, 24)
            h[(x, z)], top_skin[(x, z)] = t, Blocks.GRASS if M.hsh(name, "cap", x, z) % 3 == 0 else Blocks.STONE
    for x in list(range(0, 8)) + list(range(13, W)):                   # grassy ledges at its foot
        for z in (5, 6):
            if z == 6 and x in (6, 7):
                continue
            h[(x, z)] = g(z) + 6 + 2 * (M.hsh(name, "foot", x, z) % 4) + (4 if z == 5 else 0)
    for x in range(0, 6):                                              # the plateau, falling south, its face sheer
        for z in range(5, W):
            h[(x, z)] = max(h[(x, z)], 2 * round((22 - 0.45 * (z - 5) + 2 * _vn(name, "plateau", x, z, 3, 3) - (1 if x == 5 else 0)) / 2))
    pillars = []
    for bx in (13, 16, 19):                                            # the pillar field: one pillar a block of three, tall by the crag
        for bz in (7, 10, 13, 16, 19):
            if M.hsh(name, "hollow", bx, bz) % 6 == 0:
                continue
            ox, oz = M.hsh(name, "ox", bx, bz) % 2, M.hsh(name, "oz", bx, bz) % 2
            cells = [(x, z) for x in (bx + ox, bx + ox + 1) for z in (bz + oz - 1, bz + oz) if x < W and z < W]
            rise = 4 + round(0.7 * (20 - bz)) + 2 * (M.hsh(name, "rise", bx, bz) % 3)
            for c in cells:
                h[c] = g(c[1]) + rise
            pillars.append((cells, rise))
    for c in way | meadow:
        if c[1] >= 5:
            h[c] = g(c[1])
    for c in head:
        h[c] = max(h[c], 24)                                           # the crag stands over its cave
    road = way | set(s.exits["S0"]) | set(s.entries["S0"]) | set(s.exits["N0"]) | set(s.entries["N0"])
    for (x, z), lv in h.items():
        ground = g(z)
        if (x, z) in road and lv == ground:
            skin = Blocks.ROAD
        elif (x, z) in top_skin:
            skin = top_skin[(x, z)]
        else:
            skin = Blocks.GRASS
        for layer in range(lv + 1):
            b.put(x, layer, z, Blocks.STONE)
        b.put(x, lv, z, skin)
        if lv > ground:
            rock[(x, z)] = (0, lv)
    for (x, z), air in head.items():
        fl = g(z)
        for layer in range(fl + 1, fl + air + 1):
            b.cut(x, layer, z)
        b.put(x, fl, z, Blocks.ROAD)
        rock.pop((x, z), None)
    hang = []
    for cells, rise in pillars:                                        # each crown leans west a tile over its foot
        if rise < 8:
            continue
        west = min(x for x, _ in cells)
        for x, z in cells:
            if x == west and (x - 1, z) not in rock:
                t = h[(x, z)]
                for layer in range(t - 2, t + 1):
                    b.put(x - 1, layer, z, Blocks.STONE)
                b.put(x - 1, t, z, Blocks.GRASS)
                hang.append((x - 1, z))
    prow = [(x, z) for x in (6, 7) for z in range(9, 15)]
    for x, z in prow:                                                  # the plateau's prow over the road
        t = h[(5, z)] - (1 if x == 7 else 0)
        for layer in range(t - (4 if x == 6 else 2), t + 1):
            b.put(x, layer, z, Blocks.STONE)
        b.put(x, t, z, Blocks.GRASS)
    s.use_blocks(b)
    s.h = b.ground()
    s.road |= road
    for (x, z), lv in s.h.items():
        kind = b.get((x, lv, z))
        s.surfaces[(x, z)] = "grass" if kind == Blocks.GRASS else "stone" if kind == Blocks.STONE else s.surfaces.get((x, z), "dry")
    solid(s, sorted((x + 1000, z) for x, z in hang + prow + list(head)))   # crowns, the prow and the rock over the cave are not walked
    _plant_rock(s, name, rock, road | s.reserved | set(head))
    for c in sorted(set(h) - set(rock) - road - meadow):               # scree and boulders between the pillars
        if c not in s.taken and M.hsh(name, "scree", *c) % 5 == 0:
            _stand(s, ("c_boulder_a", "c_scree_a", "c_crag_a")[M.hsh(name, "stone", *c) % 3], *c, M.hsh(name, "yaw", *c) % 4)
    s.arena_c = (10, 17)


_m_tiers.direct = True
_m_tiers.cut = True


@_mouth_plan("turn", 0, "The Breaking Wave")
def _m_wave(m, s, name):
    """Pinterest 163, 169, 190: one great cliff sweeps round the north and the west like a wave, 24 at its face and leaning back to 30,
    the face fluted in ribs (163); at its foot deep alcoves between the ribs and a bay of still water with a beach (169); in the south-east
    a rocky hill, grass between fins of stone (190). The east road comes in along the hill's flank and crosses the beach to the cave,
    which opens tall in the cliff's foot in the north."""
    W, G, BED = s.d, 2, 1
    b = Blocks()
    cave = {(x, z) for x in range(7, 14) for z in range(4, 9)}         # kept open in front of the cave
    way = {(x, z) for x in range(12, W) for z in (10, 11)} | {(x, z) for x in (10, 11) for z in range(4, 12)} \
        | {(x, z) for x in range(9, 12) for z in range(0, 4)}                # a path two wide from the east road to the cave
    h, rock, skin = {}, {}, {}
    face_r = {}
    for x in range(W):
        for z in range(W):
            d = math.hypot(x - 14, z - 14)
            ang = math.atan2(z - 14, x - 14)
            a = ang if ang < 0 else ang - 2 * math.pi                  # along the wave: -pi in the west to -pi/4 in the north-east
            peel = min(1.0, max(0.0, (a + math.pi) / (0.75 * math.pi)))
            crest = 30 - 12 * peel
            rib = 1 if math.sin(ang * 9 + 0.6) > 0.35 else 0           # the fluting: every other strip of the face stands a tile proud
            r = 10.5 - rib + 0.8 * (_vn(name, "front", x, z, 3, 3) - 0.5)
            if d >= r and (x, z) not in cave:
                h[(x, z)] = max(10, min(30, 2 * round((crest - 3.2 * (d - r) + 4 * (_vn(name, "back", x, z, 2, 2) - 0.5)) / 2)))   # the crest at the face, the back falling away
                face_r[(x, z)] = (d - r, peel)
                skin[(x, z)] = Blocks.GRASS if d - r >= 1 else Blocks.STONE
            else:
                hill = 12 - 1.6 * math.hypot(x - 18, z - 18)
                h[(x, z)] = max(G, 2 * round((G + max(0, hill)) / 2))
                skin[(x, z)] = Blocks.GRASS
                if h[(x, z)] >= 4 and math.sin(math.atan2(z - 18, x - 18) * 5) > 0.7:
                    h[(x, z)] += 4                                     # a fin of stone out of the hill's grass
                    skin[(x, z)] = Blocks.STONE
    water = {(x, z) for x in range(W) for z in range(W) if _ellipse(x, z, 6, 17, 6.5, 5) < 1 and h[(x, z)] == G}
    for c in way:
        if c[1] >= 4 and h[c] < 24:
            h[c], skin[c] = G, Blocks.ROAD
    water -= way
    for c in water:
        h[c], skin[c] = BED, Blocks.STONE
    for c, lv in h.items():                                            # the beach: sand where the ground meets the water
        if lv == G and skin[c] == Blocks.GRASS and any((c[0] + dx, c[1] + dz) in water for dx in (-1, 0, 1) for dz in (-1, 0, 1)):
            skin[c] = Blocks.DRY
    for (x, z), lv in h.items():
        for layer in range(lv + 1):
            b.put(x, layer, z, Blocks.STONE)
        b.put(x, lv, z, skin[(x, z)])
        if lv > G:
            rock[(x, z)] = (0, lv)
    # the alcoves: deep hollows in the cliff's foot between the ribs, a tile or two into the rock
    hollow = []
    for (x, z), (depth, _) in face_r.items():
        if depth < 2.2 and (x, z) not in way and all(abs(x - cx) + abs(z - cz) > 2 for cx, cz in ((10, 4),)) \
                and _vn(name, "alcove", x, z, 2, 2) > 0.45 and min(x, z, W - 1 - x) > 0:
            air = 5 + M.hsh(name, "alcove h", x, z) % 3
            for layer in range(G + 1, G + air + 1):
                b.cut(x, layer, z)
            b.put(x, G, z, Blocks.DRY)
            hollow.append((x, z))
            rock.pop((x, z), None)
    # the curl: the crest thrown out over the beach as a wave about to break, three tiles where it stands highest in the west, one at
    # its shoulder; the lip thins as it reaches and droops at its tip, teeth hanging from it
    curl = {}
    for (x, z), (depth, peel) in face_r.items():
        if depth >= 1.2 or h[(x, z)] < 18:
            continue
        crest, d = h[(x, z)], math.hypot(x - 14, z - 14)
        reach = 1 + round(2 * (1 - peel))
        for k in range(1, reach + 1):
            q = (round(x + (14 - x) / d * k), round(z + (14 - z) / d * k))
            if q in face_r or q in cave or q in way or q not in h:
                break
            tip = k == reach
            top = crest - (1 if tip and k > 1 else 0)
            bot = crest - 6 + k + (1 if tip else 0)
            if tip and M.hsh(name, "tooth", *q) % 2 == 0:
                bot -= 2 + M.hsh(name, "tooth l", *q) % 3
            low = curl.get(q, (99, 0))
            curl[q] = (min(low[0], bot), max(low[1], top))
    for (qx, qz), (bot, top) in curl.items():
        for layer in range(bot, top + 1):
            b.put(qx, layer, qz, Blocks.STONE)
        b.put(qx, top, qz, Blocks.GRASS)
    curl = list(curl)
    # the cave: a mouth five wide and up to twelve high where the face meets the beach, a passage behind to the north exit
    head = {}
    for x, air in ((8, 8), (9, 11), (10, 12), (11, 11), (12, 8)):
        head[(x, 3)] = air
    for x, air in ((9, 8), (10, 9), (11, 8)):
        head[(x, 2)] = air
    for z in (0, 1):
        head.update({(9, z): 7, (10, z): 8, (11, z): 7})
    for (x, z), air in head.items():
        for layer in range(G + 1, G + air + 1):
            b.cut(x, layer, z)
        b.put(x, G, z, Blocks.ROAD)
        rock.pop((x, z), None)
    s.use_blocks(b)
    s.h = b.ground()
    road = {c for c in way if s.h.get(c) == G or c in head} | set(s.exits["E0"]) | set(s.entries["E0"]) | set(s.exits["N0"])
    s.road |= road
    for (x, z), lv in s.h.items():
        kind = b.get((x, lv, z))
        s.surfaces[(x, z)] = "grass" if kind == Blocks.GRASS else "stone" if kind == Blocks.STONE else s.surfaces.get((x, z), "dry")
    solid(s, sorted(water))
    for c in sorted(water):
        S_hang(s, "c_pc_water1", *c)
    solid(s, sorted((x + 1000, z) for x, z in hollow + list(head) + curl))   # the rock over the alcoves, the cave and the curl is not walked
    _plant_rock(s, name, rock, road | s.reserved | set(head) | set(hollow))
    for c in sorted(c for c, lv in s.h.items() if lv == G and c not in road and c not in water and c not in hollow):
        if c not in s.taken and M.hsh(name, "beach", *c) % 9 == 0:
            _stand(s, ("c_boulder_a", "c_scree_a")[M.hsh(name, "stone", *c) % 2], *c, M.hsh(name, "yaw", *c) % 4)
    s.arena_c = (12, 12)


_m_wave.direct = True
_m_wave.cut = True


@_mouth_plan("turn", 1, "The Cracked Gorge")
def _m_crack(m, s, name):
    """Pinterest 500, 267, 257: the mountain cracked through in an L, a narrow canyon between sheer mossy walls from the east road west,
    then north to the cave (500), mossy mounds at the walls' feet and a stream along the floor. At the bend the crack opens into a bowl
    round a pool, its south side climbing in green terraces, the north rims bristling with spires (267). Two natural bridges of rock
    span the crack high up, one over each arm (257)."""
    W, G, BED = s.d, 2, 1
    b = Blocks()
    floor = {(x, z) for x in range(9, W) for z in range(9, 13)} | {(x, z) for x in range(8, 13) for z in range(3, 13)} \
        | {(x, z) for x in range(W) for z in range(W) if _ellipse(x, z, 10, 13, 4.6, 3.6) < 1}
    water = {(x, z) for x in range(W) for z in range(W) if _ellipse(x, z, 9.5, 14.5, 3.2, 2.2) < 1} | {(x, 12) for x in range(13, W)}
    way = {(x, z) for x in (10, 11) for z in range(3, 12)} | {(x, z) for x in range(10, W) for z in (10, 11)}
    water -= way
    dist = {c: 0 for c in floor}                                       # tiles from the crack's floor
    edge = list(floor)
    while edge:
        nxt = []
        for x, z in edge:
            for q in ((x + 1, z), (x - 1, z), (x, z + 1), (x, z - 1)):
                if 0 <= q[0] < W and 0 <= q[1] < W and q not in dist:
                    dist[q] = dist[(x, z)] + 1
                    nxt.append(q)
        edge = nxt
    h, skin, rock = {}, {}, {}
    for (x, z), d in dist.items():
        if d == 0:
            h[(x, z)], skin[(x, z)] = G, Blocks.GRASS
        elif z >= 13 and not (x >= 13 and z <= 13):                    # the bowl's south side: a mossy face, then terraces
            h[(x, z)] = min(18, 5 + 3 * d + round(2 * _vn(name, "terrace", x, z, 2, 2)))
            skin[(x, z)] = Blocks.GRASS
        else:                                                          # the walls of the crack, sheer, the rims high
            h[(x, z)] = 2 * round((23 + 3 * min(d, 3) / 3 + 5 * _vn(name, "rim", x, z, 3, 3)) / 2)
            skin[(x, z)] = Blocks.GRASS if _vn(name, "moss", x, z, 2, 2) > 0.35 else Blocks.STONE
            if d <= 2 and M.hsh(name, "spire", x, z) % 4 == 0:
                h[(x, z)] = min(31, h[(x, z)] + 6 + 2 * (M.hsh(name, "spire h", x, z) % 2))   # a spire on the rim
                skin[(x, z)] = Blocks.STONE
    for (x, z) in list(h):                                             # the mountain falls away to the map's west, south and east edges:
        e = min(x, W - 1 - x, W - 1 - z)                               # the crack reads from every side, never a slab
        if dist[(x, z)] > 0 and z >= 2:
            cap = (4 + 3 * e) if z >= 13 and not (x >= 13 and z <= 13) else (10 + 4 * e)
            h[(x, z)] = max(G + 3, min(h[(x, z)], cap + 2 * (M.hsh(name, "edge", x, z) % 2)))
    for c in floor:                                                    # mossy mounds at the walls' feet
        if c not in way and c not in water and any(dist.get((c[0] + dx, c[1] + dz), 0) > 0 for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1))):
            h[c] = G + 1 + (M.hsh(name, "mound", *c) % 3 == 0)
    for c in way:
        skin[c] = Blocks.ROAD
    for c in water:
        h[c], skin[c] = BED, Blocks.STONE
    for (x, z), lv in h.items():
        for layer in range(lv + 1):
            b.put(x, layer, z, Blocks.STONE)
        b.put(x, lv, z, skin[(x, z)])
        if lv > G + 2:
            rock[(x, z)] = (0, lv)
    # the natural bridges: thick where they spring from the walls, thin at their crowns
    span = []
    for z in range(8, 14):                                             # over the east arm, low
        for x in (15, 16):
            if (x, z) in floor or dist.get((x, z), 9) <= 1:
                bot = 9 if z in (9, 12) else 10 if (x, z) in floor else 7
                for layer in range(bot, 13):
                    b.put(x, layer, z, Blocks.STONE)
                b.put(x, 12, z, Blocks.GRASS)
                span.append((x, z))
    for x in range(7, 14):                                             # over the north arm, high
        for z in (5, 6):
            if (x, z) in floor or dist.get((x, z), 9) <= 1:
                bot = 16 if x in (8, 12) else 18 if (x, z) in floor else 14
                for layer in range(bot, 21):
                    b.put(x, layer, z, Blocks.STONE)
                b.put(x, 20, z, Blocks.GRASS)
                span.append((x, z))
    # the cave: a mouth five wide and up to twelve high at the head of the north arm, a passage behind to the north exit
    head = {}
    for x, air in ((8, 8), (9, 11), (10, 12), (11, 11), (12, 8)):
        head[(x, 2)] = air
    for z in (0, 1):
        head.update({(9, z): 7 + z, (10, z): 8 + z, (11, z): 7 + z})
    for (x, z), air in head.items():
        for layer in range(G + 1, G + air + 1):
            b.cut(x, layer, z)
        b.put(x, G, z, Blocks.ROAD)
        rock.pop((x, z), None)
    s.use_blocks(b)
    s.h = b.ground()
    road = way | set(head) | set(s.exits["E0"]) | set(s.entries["E0"]) | set(s.exits["N0"])
    s.road |= road
    for (x, z), lv in s.h.items():
        kind = b.get((x, lv, z))
        s.surfaces[(x, z)] = "grass" if kind == Blocks.GRASS else "stone" if kind == Blocks.STONE else s.surfaces.get((x, z), "dry")
    solid(s, sorted(water))
    for c in sorted(water):
        S_hang(s, "c_pc_water1", *c)
    solid(s, sorted({(x + 1000, z) for x, z in span + list(head)}))   # the bridges and the rock over the cave are not walked
    _plant_rock(s, name, rock, road | s.reserved | set(head))
    for c in sorted(floor - road - water):
        if c not in s.taken and M.hsh(name, "floor", *c) % 4 == 0:
            refused = m.refused
            m.put("reeds_01", *c) if any((c[0] + dx, c[1] + dz) in water for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1))) \
                else _at(s, "c_wf_ferns", *c, s.h[c], M.hsh(name, "fern", *c) % 4)
            m.refused = refused
    s.arena_c = (13, 10)


_m_crack.direct = True
_m_crack.cut = True


@_mouth_plan("t", 0, "The Crater Lakes")
def _m_crater(m, s, name):
    """Pinterest 359, 364, 553: a crater sunk in the mountain, its inner walls sheer and pale in bands (359), its floor holding lakes of
    several lobes joined by necks of land (364). Its west rim is a dragon's back: a knife-edge spine climbing from the south-west meadow
    to 27 in the north, a path along its crest, tilted slabs leaning off its east flank over the crater (553). Outside the rim the land
    falls in forested terraces; the north is the mountain, where the cave opens at the crater's foot. The south and east roads come in
    through clefts in the rim."""
    W, G, BED = s.d, 2, 1
    b = Blocks()
    CX, CZ = 12, 11
    way = _lane(W, (9, 20), (9, 15), (7, 13), (7, 8), (9, 5)) | _lane(W, (19, 10), (15, 10), (12, 7), (10, 5))   # round the lakes to the cave
    h, skin, band, rock, floor, inner, outer = {}, {}, set(), {}, set(), set(), set()
    for x in range(W):
        for z in range(W):
            e = _ellipse(x, z, CX, CZ, 6.2, 6.0)
            rim = 2 * round((12 + 12 * (1 - z / 20) ** 1.2) / 2)         # sheer all round, highest in the north; smooth, never tile by tile
            if x <= 4:
                continue                                               # the spine, below
            if e < 1:
                h[(x, z)], skin[(x, z)] = G, Blocks.GRASS
                floor.add((x, z))
                continue
            t = (math.sqrt(e) - 1) * 6.1                               # tiles out from the crater's floor
            if t < 2.5:
                h[(x, z)], skin[(x, z)] = rim, Blocks.GRASS
                band.add((x, z))
                inner.add((x, z))
            elif z <= 4:                                               # the mountain behind, rising
                h[(x, z)], skin[(x, z)] = min(30, rim + 4 * round((t - 2.5) / 2)), Blocks.GRASS
            else:                                                      # forested terraces falling away outside the rim
                h[(x, z)] = max(6, 4 * round((rim - 2.5 * (t - 1.5) - 4 * _vn(name, "knoll", x, z, 7, 7)) / 4))   # broad shelves, four levels a step
                skin[(x, z)] = Blocks.GRASS
                outer.add((x, z))
    spine = {}
    for z in range(W):                                                 # the dragon's back
        run = 7 + (W - 1 - (z // 3) * 3)                               # the ridge in runs of three rows: broad blocks, never a stair of tiles
        spine[(2, z)] = run + 1
        h[(2, z)], skin[(2, z)] = run + 1, Blocks.GRASS
        h[(1, z)] = max(4, run - 4)
        h[(0, z)] = max(4, run - 8)
        skin[(1, z)] = skin[(0, z)] = Blocks.GRASS
        slab = (z // 3) % 2 == 0                                       # slabs three rows thick, a gap of three between
        h[(3, z)] = max(4, run - 1 if slab else run - 7)
        h[(4, z)] = max(4, run - 4 if slab else run - 10)
        skin[(3, z)] = skin[(4, z)] = Blocks.STONE if slab else Blocks.GRASS
    ramp = {}                                                          # the ridge is not climbed (owner: no stair of single tiles)
    for c, lv in ramp.items():
        h[c], skin[c] = lv, Blocks.DRY
    for z in range(13, W):                                             # the south breach, flaring into the crater: it opens to the south
        hw = 3 if z <= 16 else 2 if z <= 18 else 1
        for x in range(9 - hw, 11 + hw):
            if (x, z) not in floor and (x, z) not in ramp:
                h[(x, z)], skin[(x, z)] = G, Blocks.GRASS
                floor.add((x, z))
    for x in range(16, W):                                             # the east cleft
        for z in range(9, 13):
            if (x, z) not in floor:
                h[(x, z)], skin[(x, z)] = G, Blocks.GRASS
                floor.add((x, z))
    for x in range(8, 13):                                             # the mountain over the cave
        for z in range(0, 6):
            h[(x, z)] = max(h[(x, z)], 22)
    lobes = ((13, 13.5, 3.2), (16.4, 15.2, 1.9), (15.6, 6.6, 1.8), (10.4, 9.6, 1.5))
    water = {c for c in floor if c not in way and any(math.hypot(c[0] - lx, c[1] - lz) <= lr + 0.6 * (_vn(name, "lobe", *c, 2, 2) - 0.5) for lx, lz, lr in lobes)}
    for c in way:
        if h.get(c) == G:
            skin[c] = Blocks.ROAD
    for c in water:
        h[c], skin[c] = BED, Blocks.STONE
    for c in ((13, 13), (13, 14), (14, 14)):                           # a rocky islet in the great lake
        h[c], skin[c] = 6 + (c == (13, 14)) * 2, Blocks.GRASS
        water.discard(c)
    for c, lv in h.items():                                            # pale shore where the floor meets the water
        if c in floor and c not in water and c not in way and any((c[0] + dx, c[1] + dz) in water for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1))):
            skin[c] = Blocks.DRY
    for (x, z), lv in h.items():
        for layer in range(lv + 1):
            b.put(x, layer, z, (Blocks.DRY if (layer // 2) % 2 == 0 else Blocks.STONE) if (x, z) in band else Blocks.STONE)
        b.put(x, lv, z, skin[(x, z)])
        if lv > G + 1:
            rock[(x, z)] = (0, lv)
    lean = []
    for z in range(W):                                                 # the tall slabs lean out over the crater, a tile or two
        top = h[(4, z)]
        for i, q in enumerate(((5, z), (6, z))):
            if top < 10 or q not in h or h[q] >= top - 3 or q in way or (i and (z // 3) % 4 != 0):
                break
            for layer in range(top - 3 + i, top + 1 - i):
                b.put(q[0], layer, z, Blocks.STONE)
            lean.append(q)
    head = {}                                                          # the cave: a mouth five wide and up to twelve high
    for x, air in ((8, 8), (9, 11), (10, 12), (11, 11), (12, 8)):
        head[(x, 5)] = air
    for x, air in ((9, 9), (10, 10), (11, 9)):
        head[(x, 4)] = air
    for z in range(0, 4):
        head.update({(9, z): 7, (10, z): 8, (11, z): 7})
    for (x, z), air in head.items():
        for layer in range(G + 1, G + air + 1):
            b.cut(x, layer, z)
        b.put(x, G, z, Blocks.ROAD)
        rock.pop((x, z), None)
    s.use_blocks(b)
    s.h = b.ground()
    road = {c for c in way if s.h.get(c) == G} | set(head) | {c for c in h if h[c] == G and skin[c] == Blocks.ROAD}
    for k in s.exits:
        road |= set(s.exits[k]) | set(s.entries[k])
    s.road |= road
    for (x, z), lv in s.h.items():
        kind = b.get((x, lv, z))
        s.surfaces[(x, z)] = "grass" if kind == Blocks.GRASS else "stone" if kind == Blocks.STONE else s.surfaces.get((x, z), "dry")
    solid(s, sorted(water))
    for c in sorted(water):
        S_hang(s, "c_pc_water1", *c)
    solid(s, sorted({(x + 1000, z) for x, z in lean + list(head)}))
    path = road | s.reserved | set(head) | set(spine) | set(ramp)
    for c in sorted(outer):                                            # the forest outside the rim
        if c not in path and c not in s.taken and M.hsh(name, "forest", *c) % 3 == 0:
            _at(s, "cliff_pine", *c, h[c], M.hsh(name, "pine", *c) % 4)
            solid(s, [c])
    _plant_rock(s, name, rock, path)
    for c in sorted(floor - road - water):
        if c not in s.taken and M.hsh(name, "floor", *c) % 4 == 0:
            if any((c[0] + dx, c[1] + dz) in water for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                refused = m.refused
                m.put("reeds_01", *c)
                m.refused = refused
            else:
                _at(s, "c_wf_ferns", *c, s.h[c], M.hsh(name, "fern", *c) % 4)
    s.arena_c = (13, 12)


_m_crater.direct = True
_m_crater.cut = True


@_mouth_plan("t", 1, "The Hanging Lakes")
def _m_hanging(m, s, name):
    """Pinterest 438, 435, 559: a deep gorge between walls of stacked mossy tiers, sheer where they meet the floor (438). High on the west
    wall a lake hangs at 17 and falls in two stages, to a pond at 10 and into a plunge pool in a bay of the floor (435); on the east a
    second lake hangs at 10 on a shoulder of rock and falls into its own bay. The south-east is a forested valley with grey outcrops
    rising out of the trees (559). The south and east roads meet in the gorge and run north to the cave at its head. Heights change in
    broad blocks, never tile by tile."""
    W, G, BED = s.d, 2, 1
    b = Blocks()
    floor = {(x, z) for x in range(8, 13) for z in range(3, W)} | {(x, z) for x in range(12, W) for z in range(9, 12)} \
        | {(x, z) for x in range(3, 8) for z in range(9, 14)} | {(x, z) for x in range(12, 19) for z in range(18, W)}

    def trail(*pts):                                                   # a footpath one tile wide, winding
        out = []
        for (ax, az), (bx, bz) in zip(pts, pts[1:]):
            n = max(abs(bx - ax), abs(bz - az))
            for i in range(n + 1):
                c = (round(ax + (bx - ax) * i / n), round(az + (bz - az) * i / n))
                if out and c[0] != out[-1][0] and c[1] != out[-1][1]:
                    out.append((c[0], out[-1][1]))
                out.append(c)
        return set(out)
    way = trail((10, 20), (10, 16), (9, 13), (9, 8), (10, 5), (10, 3)) | trail((20, 10), (15, 10), (12, 11), (9, 11))
    pool = [(x, z) for x in range(2, 7) for z in range(3, 7) if (x in (2, 6)) + (z in (3, 6)) < 2]   # round lakes, corners cut
    pond_w = [(x, z) for x in range(3, 6) for z in (7, 8)]
    pool_e = [(x, z) for x in range(14, 19) for z in range(13, 16) if (x in (14, 18)) + (z in (13, 15)) < 2]  # the east lake hangs as high as the west: two stages each
    pond_e = [(x, z) for x in range(15, 18) for z in (16, 17)]
    pool = pool + pool_e
    water = {(x, z) for x in range(3, 6) for z in range(9, 12)} | {(x, z) for x in range(15, 18) for z in (18, 19)}
    keep = {(x + dx, z + dz) for x, z in pool + pond_w + pond_e for dx in (-1, 0, 1) for dz in (-1, 0, 1)}
    hold = way | water | {(x + dx, z + dz) for x, z in water for dx in (-1, 0, 1) for dz in (-1, 0, 1)} | s.reserved
    for _ in range(2):                                                 # the floor's outline bulges and bites in soft curves, not boxes
        grow = {(x, z) for x in range(1, W - 1) for z in range(3, W - 1) if (x, z) not in floor and (x, z) not in keep
                and any(q in floor for q in ((x + 1, z), (x - 1, z), (x, z + 1), (x, z - 1))) and _vn(name, "bulge", x, z, 4, 4) > 0.6}
        bite = {(x, z) for (x, z) in floor if (x, z) not in hold and _vn(name, "bite", x, z, 4, 4) < 0.3
                and any(q not in floor for q in ((x + 1, z), (x - 1, z), (x, z + 1), (x, z - 1)))}
        floor = (floor | grow) - bite
    dist = {c: 0 for c in floor}
    edge = list(floor)
    while edge:
        nxt = []
        for x, z in edge:
            for q in ((x + 1, z), (x - 1, z), (x, z + 1), (x, z - 1)):
                if 0 <= q[0] < W and 0 <= q[1] < W and q not in dist:
                    dist[q] = dist[(x, z)] + 1
                    nxt.append(q)
        edge = nxt
    h, skin, rock = {}, {}, {}
    for (x, z), d in dist.items():
        if d == 0:
            h[(x, z)], skin[(x, z)] = G, Blocks.GRASS
            continue
        if x >= 12 and z >= 12:                                        # the forested valley's outcrops, grey knobs out of the trees
            v = 6 + 12 * _vn(name, "knob", x, z, 4, 4) + 2 * min(d, 3)
            h[(x, z)] = max(6, 4 * round(v / 4))
            skin[(x, z)] = Blocks.STONE if h[(x, z)] >= 14 else Blocks.GRASS
            continue
        base = 4 * round((18 + 10 * (1 - z / 20) + 4 * _vn(name, "mass", x, z, 9, 9)) / 4)   # high in the north
        off = round(2 * _vn(name, "tier", x, z, 5, 5) - 1)             # tier edges wander by a tile, in runs, so no band is a ruled line
        step = 6 if d <= 2 + off else 12 if d <= 4 + off else 99      # terraces two tiles deep step up from the gorge floor
        h[(x, z)], skin[(x, z)] = min(30, base, step), Blocks.GRASS
    for (x, z) in list(h):                                             # the range falls away to the west, south and east edges in tiers
        if dist[(x, z)] > 0 and z >= 3:                                # two tiles deep: no slab for a side, no stair of tiles
            e = max(0, min(x, W - 1 - x, W - 1 - z) + round(3 * _vn(name, "cap", x, z, 5, 5) - 1.5))
            h[(x, z)] = max(6, min(h[(x, z)], 12 + 4 * (e // 2)))
    for _ in range(3):                                                 # merge slivers into broad masses: no lone pillar or pit
        nh = dict(h)
        for (x, z), lv in h.items():
            if dist[(x, z)] == 0:
                continue
            near = [h[q] for q in ((x + dx, z + dz) for dx in (-1, 0, 1) for dz in (-1, 0, 1)) if q in h]
            best = max(set(near), key=lambda v: (near.count(v), v == lv))
            if near.count(best) > near.count(lv):
                nh[(x, z)] = best
        h = nh
    for c in pool:
        h[c], skin[c] = 17, Blocks.STONE
    for c in pond_w + pond_e:
        h[c], skin[c] = 10, Blocks.STONE
    for (x, z) in list(h):                                             # the lakes' banks and rims hold their water
        near = lambda cells: any((x + dx, z + dz) in cells for dx in (-1, 0, 1) for dz in (-1, 0, 1))
        if (x, z) in pool or (x, z) in pond_w or (x, z) in pond_e or (x, z) in floor:
            continue
        if near(pool):
            h[(x, z)] = max(h[(x, z)], 20)
        elif near(pond_w) or near(pond_e):
            h[(x, z)] = max(h[(x, z)], 12)
    for x in range(7, 14):                                             # the mountain over the cave
        for z in range(0, 3):
            h[(x, z)] = max(h[(x, z)], 24)
    for c in way:
        if c in floor:
            skin[c] = Blocks.ROAD
    for c in water:
        h[c], skin[c] = BED, Blocks.STONE
    for c in floor - way - water:
        if any((c[0] + dx, c[1] + dz) in water for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1))):
            skin[c] = Blocks.DRY
    for (x, z), lv in h.items():
        for layer in range(lv + 1):
            b.put(x, layer, z, Blocks.STONE)
        b.put(x, lv, z, skin[(x, z)])
        if lv > G + 2 and (x, z) not in pool and (x, z) not in pond_w and (x, z) not in pond_e:
            rock[(x, z)] = (0, lv)
    shelf = []                                                         # the lakes' shelves jut out over the gorge and the east road
    for cells, layers in ():                                            # (shelves dropped: they read as floating boxes)
        for x, z in cells:
            if h.get((x, z), 99) <= G + 2 or (x, z) in way:
                for layer in layers:
                    b.put(x, layer, z, Blocks.STONE)
                b.put(x, layers[-1], z, Blocks.GRASS)
                shelf.append((x, z))
    head = {}                                                          # the cave: a mouth five wide and up to twelve high at the gorge's head
    for x, air in ((8, 8), (9, 11), (10, 12), (11, 11), (12, 8)):
        head[(x, 2)] = air
    for z in (0, 1):
        head.update({(9, z): 8, (10, z): 9, (11, z): 8})
    for (x, z), air in head.items():
        for layer in range(G + 1, G + air + 1):
            b.cut(x, layer, z)
        b.put(x, G, z, Blocks.ROAD)
        rock.pop((x, z), None)
    s.use_blocks(b)
    s.h = b.ground()
    road = (way & floor) | set(head)
    for k in s.exits:
        road |= set(s.exits[k]) | set(s.entries[k])
    s.road |= road
    for (x, z), lv in s.h.items():
        kind = b.get((x, lv, z))
        s.surfaces[(x, z)] = "grass" if kind == Blocks.GRASS else "stone" if kind == Blocks.STONE else s.surfaces.get((x, z), "dry")
    for cells, model in ((pool, "c_pc_water17"), (pond_w + pond_e, "c_pc_water10"), (sorted(water), "c_pc_water1")):
        solid(s, cells)
        for c in cells:
            S_hang(s, model, *c)
    for x, z0 in ((3, 7), (4, 7), (5, 7), (15, 16), (16, 16), (17, 16)):   # each lake falls in two stages
        S_hang(s, "c_pc_fall_hi", x, z0)
        S_hang(s, "c_pc_fall_lo", x, z0 + 2)
    solid(s, sorted((x + 1000, z) for x, z in list(head) + shelf))
    path = road | s.reserved | set(head)
    for c, lv in sorted(h.items()):                                    # the forest: on the lower tiers and between the outcrops
        if c in rock and lv <= 18 and c not in path and c not in s.taken and M.hsh(name, "forest", *c) % 3 == 0:
            _at(s, "cliff_pine", *c, lv, M.hsh(name, "pine", *c) % 4)
            solid(s, [c])
    _plant_rock(s, name, rock, path)
    for c in sorted(floor - road - water):
        if c not in s.taken and M.hsh(name, "floor", *c) % 4 == 0:
            if any((c[0] + dx, c[1] + dz) in water for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                refused = m.refused
                m.put("reeds_01", *c)
                m.refused = refused
            else:
                _at(s, "c_wf_ferns", *c, s.h[c], M.hsh(name, "fern", *c) % 4)
    for c in sorted(floor - road - water):                             # scree spills from the foot of the tall walls
        tall = any(s.h.get(q, 0) >= s.h[c] + 8 for q in ((c[0] + 1, c[1]), (c[0] - 1, c[1]), (c[0], c[1] + 1), (c[0], c[1] - 1)))
        if tall and c not in s.taken and M.hsh(name, "scree", *c) % 2 == 0:
            _stand(s, "c_scree_a", *c, M.hsh(name, "scr", *c) % 4)
    s.arena_c = (10, 13)


_m_hanging.direct = True
_m_hanging.cut = True


def mouth(region, shape, n, name=None):
    name = name or "%s_mouth_%d" % (shape, n + 1)
    plan, title = MOUTH_PLANS[(shape, n)]
    size = 21
    m = S.Map(name, size, region, "path", title, "noon")
    s = m.s
    s.d = size
    s.kind, s.shape, s.modifier = "path", shape, "mouth"
    s.setting, s.inside_side = "access_mountain", "N"
    c = size // 2
    s.exits, s.entries = {}, {}
    for side in M.PATH_SHAPES[shape]:
        strip = M.side_cells(s, side, c)
        s.exits[side + "0"] = strip
        s.entries[side + "0"] = M.entry_cells(strip, side)
    s.reserved = set()
    for key in s.exits:
        s.reserved |= set(s.exits[key]) | set(s.entries[key])
    if getattr(plan, "direct", False):
        plan(m, s, name)
        return _finish(m, s, getattr(plan, "cut", False))
    k = types.SimpleNamespace(name=name, size=size, c=c, h={(x, z): 3 for x in range(size) for z in range(size)},
                              skin={(x, z): Blocks.GRASS for x in range(size) for z in range(size)},
                              road=set(), cubes=[], pool=[], falls=[], band=set(), floor=3, arena=(c, c), pond10=[], drops=[])
    plan(k)
    h, skin, road = k.h, k.skin, k.road
    # the tunnel: from the north edge through the rock, three wide, rock over it (once the landscape is approved)
    tunnels, roof = {}, {}
    for x in (range(c - 1, c + 2) if MOUTH_CUT else ()):
        z = 0
        while h[(x, z)] > k.floor + 1:
            tunnels[(x, z)], roof[(x, z)] = k.floor, h[(x, z)]
            h[(x, z)], skin[(x, z)] = k.floor, Blocks.DRY
            z += 1
    # the ways in from the other exits, worn dry, flat at the height where they meet the map
    for side in M.PATH_SHAPES[shape]:
        if side == "N":
            continue
        cells = set(s.exits[side + "0"]) | set(s.entries[side + "0"])
        lv = h[M.entry_cells(s.exits[side + "0"], side)[0]]
        for q in cells:
            h[q], skin[q] = lv, Blocks.DRY
        road |= cells
    # rock shows where the ground drops away two or more
    for (x, z), lv in list(h.items()):
        if skin[(x, z)] == Blocks.GRASS and any(h.get((x + dx, z + dz), lv) <= lv - 2 for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1))):
            skin[(x, z)] = Blocks.STONE
    b = _lay(s, h, skin, tunnels, roof, name=name)
    def banded(x, layer, z):                                      # sandstone in bands two layers thick
        return Blocks.DRY if (layer // 2) % 2 == 0 else Blocks.STONE
    for (x, z) in k.band:
        for layer in range(1, s.h.get((x, z), 0)):
            b.put(x, layer, z, banded(x, layer, z))
    for x, layer, z, *kind in k.cubes:                            # rock overhead: the mouth's brow
        if (x, z) not in tunnels:
            b.put(x, layer, z, kind[0] if kind else banded(x, layer, z) if (x, z) in k.band else _rock(name, x, layer, z))
    s.use_blocks(b)
    s.road |= {q for q in road if q in s.h and q not in k.pool}
    solid(s, k.pool)
    for p in k.pool:
        S_hang(s, "c_pc_water1", *p)
    solid(s, k.pond10)
    for p in k.pond10:
        S_hang(s, "c_pc_water10", *p)
    for p in k.drops:
        S_hang(s, "c_pc_fall_lo", *p)
    for x, z, top in k.falls:                                     # falling water: one-tile slices, see-through when they hide a unit
        model = "c_wf_slice_" + "abcd"[min(3, max(0, round((150 - top) / 8)))]
        stem = "map_%s_fade" % model
        M.write_prop(os.path.join(S.PROPS, stem + ".tscn"), "res://scripts/explore/synty_prop.gd", stem.title().replace("_", ""),
                     [("kind", S.DECOR), ("footprint", M.vec_array([(0, 0)])),
                      ("pieces", json.dumps([["res://art/kit/props/map/%s.gltf" % model, {}, "", 0.0, 0.0, 0.0, 0]])),
                      ("piece_scale", repr(M.KIT_SCALE)), ("fade_extent", "Vector2(1.2, %.1f)" % (top / 16.0))])
        s.props.append(("res://scenes/explore/props/%s.tscn" % stem, (x, z), 0, "%s%d" % (stem.title().replace("_", ""), len(s.props))))
    s.arena_c = k.arena
    _finish(m, s)


def _finish(m, s, cut=False):
    if s.name.startswith("mouth_"):                                   # the war along the roads (owner 2027-01-01)
        import kinds_common
        kinds_common.war_road_map(s, s.name)
    if MOUTH_CUT or cut:
        m.finish(s.arena_c, arena_r=3, planting=False)
        return
    check = S.M.check                     # landscape preview: the north exit has no way in until the cave is cut; check the rest

    def without_north(sc):
        keep = sc.exits.pop("N0"), sc.entries.pop("N0")
        try:                              # markers are dealt from the north exit too, up on the rock: they wait for the cut
            return [e for e in check(sc) if not e.startswith("marker (") and not e.endswith("enemy markers")]
        finally:
            sc.exits["N0"], sc.entries["N0"] = keep
    S.M.check = without_north
    try:
        m.finish(s.arena_c, arena_r=3, planting=False)
    finally:
        S.M.check = check

if __name__ == "__main__":
    only = sys.argv[1] if len(sys.argv) > 1 else ""
    for region in REGIONS:
        if only in ("", "mouth") and region == "cliff_terraces":   # the cliff mouths: write_scene sends them to path/cliff_terraces (showcase_slots.json)
            _out("showcase")
            for (shape, n), (plan, _title) in sorted(MOUTH_PLANS.items()):
                if getattr(plan, "direct", False):
                    mouth(region, shape, n, "mouth_cliff_%s_%d" % (shape, n + 1))
        if only in ("", "cave"):
            _out(os.path.join("room", region))
            for kind in CAVE_KINDS:
                for n in range(VARIANTS):
                    cave(region, kind, n)
