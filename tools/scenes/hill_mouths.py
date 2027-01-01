"""Six cave mouths for the ruined_hill region: built as showcase/mouth_hill_<shape>_<n>, written to their game slots
path/ruined_hill/<shape>_mouth_<n>.tscn (tools/scenes/showcase_slots.json).

Each merges three hand-made references the hill hunt picked (Pinterest, 2026-12-03; pool 'hillpool' in the built-in browser):
hill country, not cliffs: tors on moorland, green downs, a stone forest, contour terraces, grassy tablelands, a swallow hole.
The road keeps to the valley floor (level 2); the land rises beside it in broad steps, never a stair of single tiles.
Run: python tools/scenes/hill_mouths.py
"""
import os
import sys
import types

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import mountain_scenes as MS
from mountain_scenes import S, M, Blocks, solid, S_hang, _at, _stand, _vn, _plant_rock

W, G = 21, 2
PLANS = {}


def plan(shape, n, title):
    def wrap(f):
        PLANS[(shape, n)] = (f, title)
        return f
    return wrap


def trail(*pts):
    """A path one tile wide through the points, its corners squared (no diagonal steps)."""
    out = []
    for (ax, az), (bx, bz) in zip(pts, pts[1:]):
        n = max(abs(bx - ax), abs(bz - az))
        for i in range(n + 1):
            c = (round(ax + (bx - ax) * i / n), round(az + (bz - az) * i / n))
            if out and c[0] != out[-1][0] and c[1] != out[-1][1]:
                out.append((c[0], out[-1][1]))
            out.append(c)
    return set(out)


def grow(cells, r):
    """Cells within r (chebyshev) of `cells`, on the map."""
    return {(x + dx, z + dz) for x, z in cells for dx in range(-r, r + 1) for dz in range(-r, r + 1)
            if 0 <= x + dx < W and 0 <= z + dz < W}


def dist_from(cells):
    """Steps (4-way) from the nearest of `cells`, for every cell of the map."""
    dist = {c: 0 for c in cells}
    edge = list(cells)
    while edge:
        nxt = []
        for x, z in edge:
            for q in ((x + 1, z), (x - 1, z), (x, z + 1), (x, z - 1)):
                if 0 <= q[0] < W and 0 <= q[1] < W and q not in dist:
                    dist[q] = dist[(x, z)] + 1
                    nxt.append(q)
        edge = nxt
    return dist


def soften(name, cells, keep, salt, n=2):
    """Bulge and bite an outline with smooth noise, so a floor is never a box. `keep`: cells never bitten."""
    for _ in range(n):
        add = {(x, z) for x in range(1, W - 1) for z in range(3, W - 1) if (x, z) not in cells
               and any(q in cells for q in ((x + 1, z), (x - 1, z), (x, z + 1), (x, z - 1))) and _vn(name, salt + "b", x, z, 4, 4) > 0.62}
        cut = {(x, z) for (x, z) in cells if (x, z) not in keep and _vn(name, salt + "c", x, z, 4, 4) < 0.3
               and any(q not in cells for q in ((x + 1, z), (x - 1, z), (x, z + 1), (x, z - 1)))}
        cells = (cells | add) - cut
    return cells


def merge(h, fixed, passes=3):
    """No lone pillar or pit: a cell takes the commonest height of its 3x3 when that beats its own."""
    for _ in range(passes):
        nh = dict(h)
        for (x, z), lv in h.items():
            if (x, z) in fixed:
                continue
            near = [h[q] for q in ((x + dx, z + dz) for dx in (-1, 0, 1) for dz in (-1, 0, 1)) if q in h]
            best = max(set(near), key=lambda v: (near.count(v), v == lv))
            if near.count(best) > near.count(lv):
                nh[(x, z)] = best
        h = nh
    return h


def q(v, step=2):
    return int(step * round(v / step))


def mouth_head(x0=8, x1=12, air=(6, 8, 9, 8, 6), deep=(8, 8, 8)):
    """The cave: a mouth five wide at z=2, then three wide through z=1 and z=0 to the north exit."""
    head = {(x, 2): a for x, a in zip(range(x0, x1 + 1), air)}
    for z in (0, 1):
        head.update({(9, z): deep[0], (10, z): deep[1], (11, z): deep[2]})
    return head


def build(m, s, name, H):
    """Lay the plan's heights, cubes and cave; then road, water, planting. H: h, skin, way, water, cubes, head, props, arena."""
    g = getattr(H, "g", G)
    b = Blocks()
    for (x, z), lv in H.h.items():
        for layer in range(lv + 1):
            b.put(x, layer, z, Blocks.STONE)
        top = H.skin.get((x, z), Blocks.GRASS)
        # the game runs the top block's side tile down the whole column, and dry ground's side is a boulder lattice: keep it off cliffs
        if top == Blocks.DRY and any(H.h.get(n, -9) <= lv - 3 for n in ((x + 1, z), (x - 1, z), (x, z + 1), (x, z - 1))):
            top = Blocks.GRASS
        b.put(x, lv, z, top)
    decks = set()
    for x, layer, z, kind in H.cubes:
        b.put(x, layer, z, kind)
        if layer > H.h.get((x, z), 0) + 2 and (x, z) not in getattr(H, "walk", ()):   # H.walk: decks meant to be walked
            decks.add((x, z))
    for (x, z), air in H.head.items():
        for layer in range(g + 1, g + air + 1):
            b.cut(x, layer, z)
        b.put(x, g, z, Blocks.ROAD)
    s.use_blocks(b)
    s.h = b.ground()
    road = set(H.way) | set(H.head)
    for k in s.exits:
        road |= set(s.exits[k]) | set(s.entries[k])
    s.road |= road
    for (x, z), lv in s.h.items():
        kind = b.get((x, lv, z))
        s.surfaces[(x, z)] = "grass" if kind == Blocks.GRASS else "stone" if kind == Blocks.STONE else s.surfaces.get((x, z), "dry")
    wet = set()
    for cells, model in H.water:
        solid(s, cells)
        wet |= set(cells)
        for c in cells:
            S_hang(s, model, *c)
    for x, zp in getattr(H, "falls", []):                             # two-stage falls: onto the pond, then onto the foot pool
        S_hang(s, "c_pc_fall_hi", x, zp)
        S_hang(s, "c_pc_fall_lo", x, zp + 2)
    solid(s, sorted((x + 1000, z) for x, z in set(H.head) | decks))
    path = road | s.reserved | {c for l in getattr(H, "ladders", []) for c in l[:2]}   # a ladder's foot and head stay clear
    for model, x, z, yaw in H.props:                                  # the plan's own pieces first: tors, boulders, trees
        _stand(s, model, x, z, yaw)
    for model, x, z, lv in getattr(H, "ats", []):                     # pieces standing on the plan's cubes (a shelf's trees)
        _at(s, model, x, z, lv, M.hsh(name, "aty", x, z) % 4)
    rock = {c: (0, lv) for c, lv in H.h.items() if lv > g + 2 and c not in wet and c not in H.head and c not in decks}
    for c, (_, lv) in sorted(rock.items()):                            # trees on the hills, thinned
        if c not in path and c not in s.taken and lv <= H.tree_top and M.hsh(name, "tree", *c) % H.tree_every == 0:
            _at(s, H.tree, *c, lv, M.hsh(name, "yaw", *c) % 4)
            solid(s, [c])
    keep = getattr(H, "pine_keep", 1)                                   # 1: every edge pine; n: one in n
    _plant_rock(s, name, rock, path | {c for c in rock if M.hsh(name, "pk", *c) % keep}, vines=getattr(H, "vines", True), ferns=not getattr(H, "tidy", False))
    low = sorted(c for c, lv in s.h.items() if lv <= g + 1 and c not in path and c not in wet and c not in s.taken)
    for c in low:                                                      # the floor: ferns, a bush or a stone here and there
        r = M.hsh(name, "floor", *c) % 12
        if r == 0 and getattr(H, "boulders", True):
            _stand(s, "c_boulder_a", *c, M.hsh(name, "fy", *c) % 4)
        elif r in (1, 2) and not getattr(H, "tidy", False):
            _at(s, "c_wf_ferns", *c, s.h[c], M.hsh(name, "fy", *c) % 4)
    s.arena_c = H.arena


def new_plan():
    return types.SimpleNamespace(h={}, skin={}, way=set(), water=[], cubes=[], head={}, props=[], arena=(10, 12),
                                 tree="cliff_pine", tree_top=14, tree_every=4)


def make(shape, n):
    f, title = PLANS[(shape, n)]
    name = "mouth_hill_%s_%d" % (shape, n + 1)
    m = S.Map(name, W, "ruined_hill", "path", title, "noon")
    s = m.s
    s.d = W
    s.kind, s.shape, s.modifier = "path", shape, "mouth"
    s.setting, s.inside_side = "access_mountain", "N"
    s.exits, s.entries = {}, {}
    for side in M.PATH_SHAPES[shape]:
        strip = M.side_cells(s, side, W // 2)
        s.exits[side + "0"] = strip
        s.entries[side + "0"] = M.entry_cells(strip, side)
    s.reserved = set()
    for key in s.exits:
        s.reserved |= set(s.exits[key]) | set(s.entries[key])
    H = new_plan()
    f(H, s, name)
    build(m, s, name, H)
    import kinds_common                                               # the war along the roads (owner 2027-01-01)
    kinds_common.war_road_map(s, name)
    m.finish(s.arena_c, arena_r=3, planting=False)


# ---------------------------------------------------------------------------------------------------------------- the plans
# Mountain scale like the cliff mouths, but each map is its own landform, its concept carried across the whole 21x21:
# an upland of tors, downs threaded by arches, a meadow forest of needles, a terraced amphitheatre hill, buttes on a plain, a vast
# rock shelter over a stream. No shared terrace template, no copied falls.


def edge_fall(h, name, keep, lo, salt):
    """The map's west, east and south edges (and the back beside the cave rock) fall away in tiers two tiles deep."""
    for (x, z), lv in list(h.items()):
        if (x, z) in keep:
            continue
        back = z + 2 if not 5 <= x <= 15 else 99
        e = max(0, min(x, W - 1 - x, W - 1 - z, back) + round(3 * _vn(name, salt, x, z, 5, 5) - 1.5))
        h[(x, z)] = min(lv, lo + 4 * (e // 2))


def cave(H, h, floor, g, top, brow=True):
    """A mouth five wide under rock at `top`, as high as the rock allows (at most twelve); a brow of rock over the opening."""
    for x in range(5, 16):
        for z in range(0, 3):
            if (x, z) not in floor:
                h[(x, z)] = max(h[(x, z)], top if 7 <= x <= 13 else top - 6)
    a = min(12, top - g - 4)
    H.head = mouth_head(air=(a - 4, a - 1, a, a - 1, a - 4), deep=(a - 2, a - 1, a - 2))
    if brow:
        for x in range(7, 14):
            lo = g + a + 1 if 8 <= x <= 12 else g + a - 3
            for layer in range(lo, top - 1):
                H.cubes.append((x, layer, 3, Blocks.STONE))
            H.cubes.append((x, top - 1, 3, Blocks.GRASS))


def slab_tower(H, h, floor, tx, tz, sx, sz, n, thick=3):
    """A tor: n slabs `thick` levels each, stacked crooked so each overhangs the one below; the upper slabs lose their corners."""
    cells = [(tx + i, tz + j) for i in range(sx) for j in range(sz) if 0 <= tx + i < W and 0 <= tz + j < W]
    base = max(h[c] for c in cells)
    for (x, z) in cells:
        if (x, z) not in floor:
            for layer in range(h[(x, z)] + 1, base + 1):
                H.cubes.append((x, layer, z, Blocks.STONE))
    for k in range(n):
        if base + thick * (k + 1) > 30:
            break
        ox = (1 if k % 2 else 0) * (1 if (tx * 7 + tz) % 2 else -1)
        oz = (1 if k % 3 == 2 else 0)
        for i in range(sx):
            for j in range(sz):
                if k > 0 and sx >= 3 and sz >= 3 and i in (0, sx - 1) and j in (0, sz - 1):
                    continue
                x, z = tx + i + ox, tz + j + oz
                if 0 <= x < W and 0 <= z < W and (x, z) not in floor:
                    for layer in range(base + 1 + thick * k, base + 1 + thick * (k + 1)):
                        H.cubes.append((x, layer, z, Blocks.STONE))


@plan("straight", 0, "The Landslip")
def landslip(H, s, name):
    """Hill picks: a hillside that gave way. The great hill of the north-west tore off along a raw curved scarp (28, bare stone);
    the torn-off mass slid down whole and came to rest tilted toward the lane, its turf still on it in broad tilted shelves (22 to 14),
    a dark crack between it and the scarp; its toe broke up into a lobe of rubble and fallen blocks across the west of the vale.
    The east side is the hill as it was: green, stepped in broad tiers, unbroken. The slip laid the cave bare at the head of the lane."""
    import math
    g = H.g = G
    way = trail((10, 20), (12, 16), (12, 12), (11, 8), (10, 3))
    floor = soften(name, grow(way, 1) | grow({(12, 13)}, 2), way | s.reserved, "fl")
    h, H.skin = {}, {}
    for x in range(W):
        for z in range(W):
            c = (x, z)
            if c in floor:
                h[c] = g
                continue
            r = math.hypot(x + 1, z + 1) + 0.8 * _vn(name, "scarp", x, z, 4, 4)     # from the slip's centre, off the NW corner
            east = math.hypot((20 - x) * 1.1, z + 1) + 0.8 * _vn(name, "east", x, z, 5, 5)
            lv, skin = 6, Blocks.GRASS
            if r < 8.5:
                lv = 28                                                         # the hill above the scarp
            elif r < 9.6:
                lv, skin = 10, Blocks.STONE                                     # the crack behind the slumped block
            elif r < 15.5:
                lv = 22 - 4 * int((r - 9.6) / 2.0)                              # the slumped block, tilted toward the lane
            elif r < 19.5 and x <= 10:
                lv, skin = 6 + 2 * (_vn(name, "rubble", x, z, 2, 2) > 0.55), Blocks.DRY   # the rubble lobe
            lv = max(lv, 6 + 4 * max(0, int((10 - east) / 2.0)))                 # the unbroken east hill, broad tiers
            h[c] = min(30, lv)
            H.skin[c] = skin
    cave(H, h, floor, g, 28)
    h = merge(h, floor | set(H.head))
    for c, lv in h.items():                                                     # the scarp face and the slumped block's torn back: bare
        x, z = c
        if lv >= 14 and any(h.get(q2, lv) <= lv - 8 for q2 in ((x + 1, z), (x - 1, z), (x, z + 1), (x, z - 1))):
            H.skin[c] = Blocks.STONE
        H.skin.setdefault(c, Blocks.GRASS)
    H.h, H.way = h, way & floor
    for c, lv in sorted(h.items()):                                             # fallen blocks over the rubble lobe
        if H.skin.get(c) == Blocks.DRY and c not in floor and M.hsh(name, "fall", *c) % 4 == 0:
            H.props.append((("c_boulder_big", "c_boulder_a", "c_boulder_b")[M.hsh(name, "fk", *c) % 3], *c, M.hsh(name, "fy", *c) % 4))
    H.arena = (12, 13)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "c_tree_young", 13, 26, 4


@plan("straight", 1, "The Drumlin Field")
def drumlin_field(H, s, name):
    """Hill picks: ground the ice shaped. Long whaleback hills, every one lying the same way (north to south), steep and blunt at the
    north where the ice pushed against them and drawn out in a long tail to the south; the lane threads the troughs between them; a
    kettle tarn lies in a hollow; erratic boulders the ice left sit alone on the grass. At the north the ice wore the greatest ridge
    of all into a wall across the map, and the cave opens at its foot."""
    g = H.g = G
    way = trail((10, 20), (7, 16), (7, 12), (11, 9), (11, 6), (10, 3))
    floor = soften(name, grow(way, 1) | grow({(9, 12)}, 2), way | s.reserved, "fl")
    whales = ((2.5, 7, 4.6, 3.0, 11.0, 16), (16.5, 6, 4.6, 3.0, 11.0, 18), (15, 17, 3.4, 2.0, 6.0, 12), (1.5, 19, 3.0, 2.0, 5.0, 10),
              (20, 16, 2.8, 2.0, 6.0, 12))   # cx, cz, half width, north (blunt) reach, south (tail) reach, crest
    h = {}
    for x in range(W):
        for z in range(W):
            if (x, z) in floor:
                h[(x, z)] = g
                continue
            lv = 4 if z > 4 else 28 - 3 * z                                     # the ice-worn ridge along the back
            for cx, cz, rx, rn, rs, top in whales:
                rz = rn if z < cz else rs
                e = ((x - cx) / rx) ** 2 + ((z - cz) / rz) ** 2 + 0.25 * (_vn(name, "wh", x, z, 3, 3) - 0.5)
                if e < 1:
                    lv = max(lv, q(4 + (top - 4) * (1 - e) ** 0.7, 2))
            h[(x, z)] = lv
    tarn = {(x, z) for x in range(3, 7) for z in range(17, 20)} - floor     # the kettle tarn between two drumlins
    for c in tarn:
        h[c] = 1
    cave(H, h, floor, g, 28)
    h = merge(h, floor | tarn)
    H.h, H.way = h, way & floor
    H.skin = {}
    for c, lv in h.items():
        x, z = c
        steep = lv > 20 and any(h.get(q2, lv) <= lv - 8 for q2 in ((x + 1, z), (x - 1, z), (x, z + 1), (x, z - 1)))
        H.skin[c] = Blocks.STONE if steep and c not in floor else Blocks.GRASS
    H.water = [(sorted(tarn), "c_pc_water1")]
    for c in ((4, 3 + 14), (17, 13), (5, 4 + 1), (18, 2 + 1), (13, 12)):    # the erratics, each alone
        if c in h and c not in floor and c not in tarn:
            H.props.append(("c_boulder_big", *c, M.hsh(name, "ey", *c) % 4))
    H.arena = (9, 12)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "c_tree_young", 17, 18, 6


@plan("turn", 0, "The Stone Forest")
def stone_forest(H, s, name):
    """Hill picks 187, 188, 52: a low green meadow (4) and out of it a forest of limestone: needles of every height to 28, clumps of
    three stages, and hoodoos whose broad grassed caps balance on thin necks (187); two needles grown into a fin with a window through
    it (188); a ring of great stones round the level green (52). At the north the needles fuse into a wall and the cave opens in it."""
    g = H.g = G
    way = trail((20, 10), (16, 10), (14, 12), (10, 12), (9, 8), (10, 3))
    floor = soften(name, grow(way, 1) | grow({(11, 12)}, 3), way | s.reserved, "fl")
    h = {(x, z): (g if (x, z) in floor else 4 + (2 if _vn(name, "hum", x, z, 5, 5) > 0.6 else 0)) for x in range(W) for z in range(W)}
    cave(H, h, floor, g, 26)
    h = merge(h, floor)
    H.h, H.way = h, way & floor
    H.skin = {c: Blocks.GRASS for c in h}
    clear = grow(floor, 1) | {(x, z) for x in range(5, 16) for z in range(0, 4)}
    for x in range(0, W - 2, 3):                                       # the needles: broad 3x3 feet narrowing to a single tip
        for z in range(0, W - 2, 3):
            px, pz = min(W - 3, x + M.hsh(name, "sx", x, z) % 2), min(W - 3, z + M.hsh(name, "sz", x, z) % 2)
            foot = [(px + i, pz + j) for i in range(3) for j in range(3)]
            r = M.hsh(name, "kind", x, z) % 7
            if any(c in clear for c in foot) or r == 0:
                continue
            base = max(h[c] for c in foot)
            top = min(28, base + 10 + 2 * (M.hsh(name, "st", x, z) % 6) + (4 if pz < 6 else 0))
            mid = (px + 1, pz + 1)
            if r == 1:                                                     # a hoodoo: a cross-shaped neck and a broad grassed cap
                for c in foot:
                    if c == mid or abs(c[0] - mid[0]) + abs(c[1] - mid[1]) == 1:
                        for layer in range(h[c] + 1, top - 2 if c == mid else base + 4):
                            H.cubes.append((c[0], layer, c[1], Blocks.STONE))
                for i in range(-1, 2):
                    for j in range(-1, 2):
                        cx, cz = mid[0] + i, mid[1] + j
                        if 0 <= cx < W and 0 <= cz < W:
                            for layer in (top - 2, top - 1):
                                H.cubes.append((cx, layer, cz, Blocks.STONE))
                            H.cubes.append((cx, top, cz, Blocks.GRASS))
                continue
            for c in foot:
                ring = abs(c[0] - mid[0]) + abs(c[1] - mid[1])
                stop = top if ring == 0 else base + (top - base) * 2 // 3 if ring == 1 else base + (top - base) // 3
                for layer in range(h[c] + 1, stop + 1):
                    H.cubes.append((c[0], layer, c[1], Blocks.STONE))
    for x in range(0, W):                                              # the needles fuse into a wall along the back
        for z in (0, 1):
            if not 5 <= x <= 15:
                top = 18 + 2 * (M.hsh(name, "wall", x // 2, z) % 5)
                for layer in range(h[(x, z)] + 1, top):
                    H.cubes.append((x, layer, z, Blocks.STONE))
    for x in range(2, 8):                                              # the windowed fin, west of the green
        for z in (14, 15):
            if (x, z) in floor:
                continue
            for layer in range(h[(x, z)] + 1, 24):
                if not (3 <= x <= 6 and 11 <= layer <= 17):
                    H.cubes.append((x, layer, z, Blocks.STONE))
    for c in [(7, 9), (14, 9), (7, 14), (15, 14), (8, 16), (13, 16), (16, 11)]:
        if c not in way:
            H.props.append(("c_boulder_big", *c, M.hsh(name, "ry", *c) % 4))
    H.arena = (11, 12)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "c_tree_young", 7, 8, 5


@plan("turn", 1, "The Contour Hill")
def contour_hill(H, s, name):
    """Hill picks 6, 16, 155: a great round hill wraps the whole north like an amphitheatre, cut from crown (30) to foot in contour
    terraces two tiles deep and three high, each tread a field of its own green or straw, each riser stone (16, 155); the lane climbs
    into its heart through a cleft to the cave. A second terraced hill rises in the south-west, and a river curls between the two
    across the map (6)."""
    import math
    g = H.g = G
    way = trail((20, 10), (16, 10), (13, 8), (11, 6), (10, 3))
    floor = soften(name, grow(way, 1) | grow({(16, 12)}, 2), way | s.reserved, "fl")
    river = trail((0, 9), (3, 11), (6, 12), (8, 15), (8, 18), (9, 20)) - floor
    river |= {(x + dx, z) for x, z in river for dx in (1, 2) if x + dx < W and (x + dx, z) not in floor}
    h, H.skin = {}, {}
    for x in range(W):
        for z in range(W):
            if (x, z) in floor:
                h[(x, z)] = g
                continue
            r1 = math.hypot((x - 10) * 0.75, z + 1.5) + 0.5 * _vn(name, "w1", x, z, 6, 6)
            r2 = math.hypot(x - 1, z - 19) + 0.5 * _vn(name, "w2", x, z, 6, 6)
            lv1, lv2 = 30 - 3 * int(r1 // 3), 18 - 3 * int(r2 // 3)
            h[(x, z)] = max(5, min(30, max(lv1, lv2)))
            ring = int(r1 // 3) if lv1 >= lv2 else 20 + int(r2 // 3)
            sector = int((math.atan2(z + 1.5, x - 10) + math.pi) / (math.pi / 4))
            H.skin[(x, z)] = Blocks.GRASS if (ring + M.hsh(name, "field", ring, sector) % 2) % 2 else Blocks.DRY
    for c in river:
        h[c] = 1
    cave(H, h, floor, g, 28)
    h = merge(h, floor | river)
    for c in h:
        x, z = c
        if c not in floor and c not in river and any(h.get(q2, h[c]) <= h[c] - 6 for q2 in ((x + 1, z), (x - 1, z), (x, z + 1), (x, z - 1))):
            H.skin[c] = Blocks.STONE
        if c in floor or c in river:
            H.skin[c] = Blocks.GRASS
        H.skin.setdefault(c, Blocks.GRASS)
    H.h, H.way = h, way & floor
    H.water = [(sorted(river), "c_pc_water1")]
    H.arena = (16, 12)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "c_tree_young", 19, 24, 5


@plan("t", 0, "The Green Tables")
def green_tables(H, s, name):
    """Hill picks 54, 69, 119: an open green plain and standing out of it, apart from one another, great tables of rock: sheer stone
    sides, flat grassy tops at 16 to 28 with a skirt of ledges at their feet (54, 69), and crags of bare rock rising off the tops to 30
    (119). The roads cross the plain between them; the cave is cut in the face of the greatest table, at the north."""
    g = H.g = G
    way = trail((10, 20), (10, 15), (8, 12), (10, 8), (10, 3)) | trail((20, 10), (14, 11), (10, 11))
    floor = soften(name, grow(way, 1) | grow({(11, 13)}, 2), way | s.reserved, "fl")
    tables = [((10, -2), 6.2, 28), ((2, 7), 3.6, 22), ((18, 5), 3.4, 26), ((2, 17), 3.6, 18), ((18, 17), 3.6, 20)]
    h = {}
    for x in range(W):
        for z in range(W):
            if (x, z) in floor:
                h[(x, z)] = g
                continue
            lv = 4 + (2 if _vn(name, "plain", x, z, 5, 5) > 0.6 else 0)
            for (tx, tz), rad, top in tables:
                e = ((x - tx) ** 2 + (z - tz) ** 2) ** 0.5 + 1.2 * _vn(name, "tab", x, z, 3, 3)
                lv = max(lv, top if e < rad else q(top // 2, 2) if e < rad + 1.0 else lv)
            h[(x, z)] = lv
    cave(H, h, floor, g, 28)
    h = merge(h, floor)
    H.h, H.way = h, way & floor
    H.skin = {}
    for c, lv in h.items():
        x, z = c
        drop = any(h.get(q2, lv) <= lv - 4 for q2 in ((x + 1, z), (x - 1, z), (x, z + 1), (x, z - 1)))
        H.skin[c] = Blocks.STONE if drop and c not in floor else Blocks.GRASS
    for x0, z0, n in ((3, 0, 3), (15, 0, 3), (1, 7, 2), (18, 4, 2), (16, 16, 2)):   # crags off the tops
        for i in range(2):
            for j in range(2):
                x, z = x0 + i, z0 + j
                if 0 <= x < W and 0 <= z < W and (x, z) not in floor:
                    for layer in range(h[(x, z)] + 1, min(30, h[(x, z)] + 2 * n + 2 * ((i + j) % 2)) + 1):
                        H.cubes.append((x, layer, z, Blocks.STONE))
    for c, lv in sorted(h.items()):
        if lv <= 6 and c not in floor and M.hsh(name, "plainrock", *c) % 9 == 0:
            H.props.append((("c_boulder_a", "c_boulder_b")[M.hsh(name, "pk", *c) % 2], *c, M.hsh(name, "py", *c) % 4))
    H.arena = (11, 13)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 9, 30, 3


@plan("t", 1, "The Swallow Hole")
def swallow_hole(H, s, name):
    """Hill picks 7, 128, 24: a stream comes in from the east down a green ravine (7), loops through a mossy dell into a pool (24),
    and is swallowed by the hill: the whole north of the map is roofed by one vast shelf of rock and turf, fourteen above the dell,
    resting on the back wall and on two pillars, trees growing on its top and the dark of the cave at the back of it (128). The roads
    come down into the dell from the south and the east and pass in under the shelf with the water."""
    g = H.g = G
    way = trail((10, 20), (10, 15), (8, 12), (8, 8), (10, 5), (10, 3)) | trail((20, 10), (15, 11), (10, 11))
    stream = trail((20, 6), (17, 6), (16, 8), (14, 8), (13, 5), (12, 3)) | {(x, z) for x in (12, 13, 14) for z in (3, 4, 5)}
    stream -= s.reserved
    floor = soften(name, grow(way, 1) | grow({(11, 13)}, 2) | grow(stream, 1) | {(x, z) for x in range(3, 18) for z in range(3, 8)},
                   way | s.reserved | stream, "fl")
    d = dist_from(floor)
    h = {}
    for x in range(W):
        for z in range(W):
            if (x, z) in floor:
                h[(x, z)] = g
                continue
            bank = 10 + q(6 * _vn(name, "bank", x, z, 6, 6), 4)
            h[(x, z)] = min(bank, 6 if d[(x, z)] <= 1 else 99)
    for x in range(14, W):                                             # the ravine either side of the stream
        for z in (3, 4, 9):
            if (x, z) not in floor:
                h[(x, z)] = max(h[(x, z)], 16)
    for x in range(W):                                                 # the back wall the shelf rests on
        for z in (0, 1, 2):
            if (x, z) not in floor:
                h[(x, z)] = max(h[(x, z)], 18)
    for c in stream:
        h[c] = 1
    h = merge(h, floor | stream)
    H.h, H.way = h, way & floor
    H.skin = {c: (Blocks.DRY if c in floor and c not in stream and any(q2 in stream for q2 in grow({c}, 1)) else Blocks.GRASS) for c in h}
    H.water = [(sorted(stream - {(12, 2), (12, 1), (12, 0)}), "c_pc_water1")]
    H.head = mouth_head(air=(8, 10, 11, 10, 8), deep=(9, 10, 9))
    H.ats = []
    shelf = {(x, z) for x in range(1, 20) for z in range(2, 9)
             if ((x - 10) / 9.5) ** 2 + ((z - 2) / 6.8) ** 2 < 1 + 0.25 * (_vn(name, "lip", x, z, 4, 4) - 0.5)}
    for (x, z) in shelf:
        under = 15 + (1 if _vn(name, "under", x, z, 3, 3) > 0.55 else 0)
        for layer in range(max(h[(x, z)] + 1, under), 19):
            H.cubes.append((x, layer, z, Blocks.STONE))
        H.cubes.append((x, 19, z, Blocks.GRASS))
        if M.hsh(name, "shelftree", x, z) % 23 == 0 and z >= 4:
            H.ats.append(("c_tree_willow", x, z, 19))
    for px, pz in ((5, 6), (15, 4)):                                   # the pillars
        if (px, pz) not in floor - {(px, pz)} or True:
            for layer in range(h[(px, pz)] + 1, 16):
                H.cubes.append((px, layer, pz, Blocks.STONE))
    H.arena = (10, 14)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "c_tree_willow", 21, 26, 5



if __name__ == "__main__":
    MS._out("showcase")
    only = sys.argv[1:] or None
    for (shape, n) in sorted(PLANS):
        key = "%s_%d" % (shape, n + 1)
        if not only or key in only:
            make(shape, n)
