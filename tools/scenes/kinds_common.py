"""Room kinds (junction, campfire, shop, rival camp) for every region, built on the village pipeline (owner 2026-12-31: towns
like the village scenes, the camps as landmarks). A plan gets (H, name, s) as in field_rooms; make() lays it in its region."""
import os

import field_rooms as FR
import straight_roads as SR
import hill_mouths as HM
import mountain_scenes as MS
from mountain_scenes import S, M, Blocks

PLANS = {}
ALL, NB = FR.ALL, FR.NB
free, fixed, grove, crops, nz, path, merge = FR.free, FR.fixed, FR.grove, FR.crops, FR.nz, FR.path, FR.merge
stair, block_rect, on, tufts = SR.stair, SR.block_rect, SR.on, SR.tufts


def plan(name, region, kind, title, mood="noon"):
    def wrap(f):
        PLANS[name] = (f, region, kind, title, mood)
        return f
    return wrap


def make(name):
    """field_rooms.make, for any region; a room in FR.SIZES is built at its own size (the helpers' map bound widened meanwhile)."""
    w, d = FR.SIZES.get(name, (FR.WX, FR.D))
    old = HM.W, SR.W
    HM.W = SR.W = max(old[0], w, d) if name in FR.SIZES else old[0]
    try:
        return _make(name, w, d)
    finally:
        HM.W, SR.W = old


def dress_side(H, s, route, side, k, avoid, first):
    """A side road that tells something (owner 2027-01-01: "make them more interesting"): a checkpoint at the room's edge
    (a lantern and a chevaux-de-frise either side of the mouth), a fence run along one side of its middle stretch, and on
    one of the two roads a wrecked cart's wheel in the ditch. All decoration: nothing blocks, so no way is cut."""
    taken = set(avoid) | set(H.way) | set(s.reserved) | set(H.block) | set(FR.stair_cells(H))
    for f in H.fixed:
        try:
            taken |= set(gs_cells(f[0], f[1], f[2], f[4], 0.3)) or {(f[1], f[2])}
        except Exception:
            taken.add((f[1], f[2]))
    taken |= {c for c in SR.grow(set(s.reserved), 1)}

    def put(model, x, z, yaw, lv):
        cells = set(gs_cells(model, x, z, yaw, 0.3)) or {(x, z)}
        if any(c not in H.h or c in taken or abs(H.h[c] - lv) > 0 for c in cells):
            return False
        H.fixed.append((model, x, z, lv, yaw))
        taken.update(SR.grow(cells, 0) if hasattr(SR, "grow") else cells)
        H.props = [p for p in H.props if (p[1], p[2]) not in cells]
        return True

    inward = 1 if side == "W" else -1
    road = [c for c in route if c in H.way]
    if len(road) < 4:
        return
    ex = road[-1][0]
    lv = H.h[(ex, k)]
    # the checkpoint: two tiles in from the edge, either side of the mouth
    x = ex + inward * 3
    put("c_gs_lantern", x, k - 2, 0, H.h.get((x, k - 2), lv)) or put("c_gs_lantern", x + inward, k - 2, 0, H.h.get((x + inward, k - 2), lv))
    for dx in (0, 1, 2):
        xx = x + inward * dx
        if put("c_gs_chevfrise", xx, k + 3, 1, H.h.get((xx, k + 3), lv)):
            break
    # the fence run: along one side of the road's middle, where the ground beside it is level with the road
    side_off = -1 if first else 1                                        # W road fenced on its north, E road on its south
    run = 0
    for i, c in enumerate(road[2:-4]):
        nxt = road[min(i + 3, len(road) - 1)]
        along_x = nxt[1] == c[1]
        n = (c[0], c[1] + side_off) if along_x else (c[0] + side_off, c[1])
        if run < 6 and put("c_gs_fence", n[0], n[1], 0 if along_x else 1, H.h[c]):
            run += 1
    # the wreck: on the west road only, a broken wheel in the ditch beside the middle of the road
    if first:
        mid = road[len(road) // 2]
        for dz in (2, -2, 3, -3):
            n = (mid[0], mid[1] + dz)
            if n in H.h and put("c_wheel_broken", n[0], n[1], 1, H.h[n]):
                break


def side_roads(H, s, name):
    """East and west ways out (explore_test 2027-01-01: the world joins rooms on every side; the game-scale remakes had only N and S).
    From the room's own road, the cheapest way to the middle of each side edge: round the buildings, the water and the stairs,
    preferring ground near its own level and open ground over terraces; graded a level a tile, the last tiles level with the edge."""
    import heapq
    w = max(c[0] for c in H.h) + 1
    mid = max(c[1] for c in H.h) // 2 + 1 if w > 0 else 0
    mid = s.d // 2
    built, soft = set(), {}                                            # soft: small pieces and wall runs the road may open a gap in
    for i, f in enumerate(H.fixed):
        try:
            cells = set(gs_cells(f[0], f[1], f[2], f[4], 0.45)) or {(f[1], f[2])}
        except Exception:
            cells = {(f[1], f[2])}
        if len(cells) <= 4 or any(k in f[0] for k in ("wall", "stake", "palis", "fence", "hedge", "chevfrise", "mantlet", "gate")):
            for c in cells:
                soft.setdefault(c, []).append(i)
        else:
            built |= cells
    wet = {c for cells, _m in getattr(H, "water", []) for c in cells}
    stairs = FR.stair_cells(H)
    near_exits = {c for c in H.verge if any(max(abs(c[0] - r[0]), abs(c[1] - r[1])) <= 1 for r in s.reserved)} | set(s.reserved)
    for side, ex in (("W", 0), ("E", w - 1)):
        key = side + "1"
        inward = 1 if side == "W" else -1
        bad = (built | wet | stairs) - set(H.way)
        spots = sorted(range(-(mid - 3), mid - 2), key=lambda o: (abs(o), o))
        hard = (built | stairs | near_exits) - set(H.way)
        cands = []                                                     # free spots on the edge, nearest its middle first, dry before wet
        for ok in (lambda c: c not in bad and c not in hard, lambda c: c not in hard):
            for off in spots:
                k = mid + off
                goal = {(ex + inward * i, z) for z in range(k - 1, k + 2) for i in range(3)}
                if k not in cands and all(c in H.h and c not in H.way and ok(c) for c in goal):
                    cands.append(k)
        assert cands, "%s: no free spot on the %s edge" % (name, side)
        for k in cands:                                                # the first spot a road can reach
            goal = {(ex + inward * i, z) for z in range(k - 1, k + 2) for i in range(3)}
            mid_k = k
            strip = M.side_cells(s, side, k)
            entry = M.entry_cells(strip, side)
            start = {c for c in H.way if c not in goal}
            bad = (built | stairs | set(s.reserved)) - set(H.way) - goal   # water may be crossed, dearly; other exits' ground stays
            dist, prev, heap = {c: 0 for c in start}, {}, [(0, c) for c in sorted(start)]
            heapq.heapify(heap)
            end = None
            while heap:
                d0, c = heapq.heappop(heap)
                if d0 > dist.get(c, 1e9):
                    continue
                if c in goal:
                    end = c
                    break
                for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    n = (c[0] + dx, c[1] + dz)
                    if n not in H.h or n in bad or n in start or (n not in goal and (n[0] in (0, w - 1) or n[1] in (0, s.d - 1))):   # never along the border                # off the old road for good: it keeps its own grade
                        continue
                    step = 1 + 0.7 * abs(H.h[n] - H.h[c]) + (6 if n in H.block else 0) + (8 if n in soft else 0) + (0 if n in H.way else 0.5) + (25 if n in wet else 0) + (15 if n in near_exits else 0)
                    if d0 + step < dist.get(n, 1e9):
                        dist[n], prev[n] = d0 + step, c
                        heapq.heappush(heap, (d0 + step, n))
            if end:
                break
        assert end, "%s: no way to the %s edge" % (name, side)
        route = [end]
        while route[-1] in prev:
            route.append(prev[route[-1]])
        route.reverse()                                                # from the road to the edge
        lv = H.h[route[0]]
        for c in route[1:]:
            if c in near_exits:                                        # beside another exit: its ground keeps its level
                lv = H.h[c]
                continue
            lv += max(-1, min(1, H.h[c] - lv))
            H.h[c] = lv
            H.way.add(c)
            H.skin[c] = Blocks.ROAD
        while route[-1][0] != ex:                                      # on to the very edge, level
            c = (route[-1][0] - inward, route[-1][1])
            route.append(c)
        for c in goal | set(strip) | set(entry):                        # the exit pad, level with where the road arrived
            if c in H.h:
                H.h[c] = lv
                H.way.add(c) if c in route or c in strip or c[1] == mid_k else H.verge.add(c)
                H.skin[c] = Blocks.ROAD if c in H.way else H.skin.get(c, Blocks.GRASS)
        cleared = set(route) | goal | set(strip) | set(entry)
        gone = {i for c in cleared for i in soft.get(c, [])}           # the small pieces in the way go, a wall gets its gap
        if gone:
            H.fixed = [f for i, f in enumerate(H.fixed) if i not in gone]
            soft = {c: [j - sum(1 for g in gone if g < j) for j in v if j not in gone] for c, v in soft.items()}
            soft = {c: v for c, v in soft.items() if v}
        if cleared & wet:                                              # the causeway: the water gives way to a stone road across it
            H.water = [([c for c in cells if c not in cleared], m) for cells, m in H.water]
            wet -= cleared
            for c in cleared & set(route):
                H.skin[c] = Blocks.STONE
        H.block = [b for b in H.block if b not in cleared]
        H.props = [p for p in H.props if (p[1], p[2]) not in cleared]
        if hasattr(H, "ats"):
            H.ats = [a for a in H.ats if (a[1], a[2]) not in cleared]
        s.exits[key], s.entries[key] = strip, entry
        s.reserved |= set(strip) | set(entry)
        dress_side(H, s, route, side, k, wet | stairs, first=(side == "W"))


def _make(name, w, d):
    # after a rebuild, mark the room's lanes again (the world joins rooms on up to 3 exits a side; explore_test world fails without them):
    #   ROOMS=room/<region>/<kind>.tscn WRITE=1 godot --headless --path . -s res://scripts/tools/mark_lanes.gd
    f, region, kind, title, mood = PLANS[name]
    m = S.Map(name, w, region, kind, title, mood)
    s = m.s
    s.d = d
    s.h = {}
    s.exits = {side + "1": M.side_cells(s, side, w // 2) for side in ("N", "S")}
    s.entries = {k: M.entry_cells(v, k[0]) for k, v in s.exits.items()}
    s.reserved = {c for k in s.exits for c in s.exits[k] + s.entries[k]}
    H = SR.new_plan(4)
    H.walk, H.fixed, H.verge = set(), [], set()
    f(H, name, s)
    if name in FR.SIZES:
        side_roads(H, s, name)
    if kind in ("junction", "shop", "campfire") and name in FR.SIZES:
        H.war_avoid = war_keep(H, s)
    if kind in ("junction", "shop") and name in FR.SIZES:
        war_town(H, name)
    if kind == "campfire" and name in FR.SIZES:
        war_camp(H, name)
    if kind in ("junction", "shop", "campfire", "rival_camp") and name in FR.SIZES:   # the game-scale towns and camps: planting with intent
        tidy_town(H, name)
        off_edge(H)
        big_pines(H, name)
    for c in s.reserved:
        assert c in H.way or c in H.verge, "%s: exit cell %s off the road" % (name, c)
    H.props = [p for p in H.props if FR.keep_edge(name, p)]
    SR.climb(H)
    SR.drape(H, name)
    SR.bare_faces(H.h, H.skin, H.way | H.verge, earth=getattr(H, "earth", ()))
    H.tree_every, H.tree_top, H.pine_keep = 10 ** 6, 40, getattr(H, "pine_keep", 3)
    H.vines, H.boulders = False, getattr(H, "boulders", True)
    HM.build(m, s, name, H)
    for model, x, z, lv, yaw in H.fixed:
        MS._at(s, model, x, z, lv, yaw)
    MS.solid(s, [c for c in H.block if c in s.h])
    for low, high, *deck in getattr(H, "ladders", []):
        model = "c_lad_%d_%d" % (s.h[low], deck[0] if deck else s.h[high])
        assert os.path.exists(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../art/kit/props/map/%s.gltf" % model)), "no ladder model " + model
        yaw = {(0, -1): 0, (-1, 0): 1, (0, 1): 2, (1, 0): 3}[(high[0] - low[0], high[1] - low[1])]
        MS.S_hang(s, model, *low, yaw)
        s.ladders.append((low, (high[0] + 1000, high[1]) if deck else high))
        s.taken.add(low)
    for c in getattr(H, "reeds", []):
        if c in s.h and c not in s.taken and c not in s.road:
            m.put("reeds_01", *c)
    if not getattr(H, "tidy", False):                          # tidy: planting only where beds() puts it
        S.scatter_cover(s, grass_share=0.18, stone_share=0.04)
    m.finish(H.arena, arena_r=3, planting=False)


def zones(H, name, rule, wobble=1.5):
    """Terrain from rule(x, z) -> level, its outlines bitten by noise so no terrace edge runs ruler-straight."""
    for x, z in FR.all_cells(name):
        H.h[(x, z)] = rule(x + wobble * nz(name, "xb", x, z), z + wobble * nz(name, "zb", x, z))
    H.h = merge(H.h, set())


def level(H, cells, lv, skin=None):
    """Level `cells` (off the road) to `lv`, with an optional top."""
    for c in cells:
        if c in H.h and c not in H.way and c not in H.verge:
            H.h[c] = lv
            if skin is not None:
                H.skin[c] = skin


def box(x0, z0, x1, z1):
    return [(x, z) for x in range(x0, x1 + 1) for z in range(z0, z1 + 1)]


def house(H, model, x, z, yaw=0, base=3):
    """A village house on a levelled 3 x 3 plot."""
    lv = H.h[(x, z)]
    for c in ((x + dx, z + dz) for dx in (-1, 0, 1) for dz in (-1, 0, 1)):
        if c in H.h and c not in H.way and c not in H.verge:
            H.h[c] = lv
            H.block.append(c)
    on(H, model, x, z, lv, base, yaw)


def piece(H, model, x, z, r=1, yaw=0, lv=None, rz=None):
    """A model standing on the ground (zero = its plot's top) on a levelled plot, blocking (2r+1) x (2rz+1)."""
    rz = r if rz is None else rz
    lv = H.h[(x, z)] if lv is None else lv
    for c in box(x - r, z - rz, x + r, z + rz):
        if c in H.h and c not in H.way and c not in H.verge:
            H.h[c] = lv
            H.block.append(c)
    H.fixed.append((model, x, z, lv, yaw))


def wares(H, items):
    for model, x, z, yaw in items:
        if free(H, (x, z)):
            H.props.append((model, x, z, yaw))


def hung(H, items):
    """Decor that blocks nothing (bunting, banners) at the ground of its tile."""
    for model, x, z, yaw in items:
        if (x, z) in H.h:
            H.fixed.append((model, x, z, H.h[(x, z)], yaw))


def wall_ring(H, cells, lv, gaps=()):
    """A stone wall walk at `lv` over `cells`, broken at `gaps`."""
    for c in cells:
        if c in H.h and c not in H.way and c not in H.verge and c not in gaps:
            H.h[c] = lv
            H.skin[c] = Blocks.STONE
    H.earth = getattr(H, "earth", set()) | {c for c in cells if c in H.h}


def stakes(H, cells, inside):
    """Sharpened stakes along `cells`, points out, away from the `inside` cells."""
    for c in sorted(cells):
        if not free(H, c):
            continue
        for (dx, dz), yaw in (((0, -1), 0), ((-1, 0), 3), ((0, 1), 2), ((1, 0), 1)):
            if (c[0] + dx, c[1] + dz) not in inside:
                fixed(H, "c_cw_stakes", *c, yaw)
                break


def palisade(H, cells, yaw, step=3):
    """A rival's timber palisade (c_gs_stakes, 3 tiles a length) along a straight run of cells; every cell of the run blocks."""
    cells = [c for c in cells if c in H.h and c not in H.way and c not in H.verge]
    for i, c in enumerate(cells):
        H.block.append(c)
        if i % step == step // 2:
            H.fixed.append(("c_gs_stakes", c[0], c[1], H.h[c], yaw))


def finish_town(H, name, trees, hills=(), crop_cells=(), tuft=("c_flowers_a", "c_flowers_b", "c_fern", "c_wf_ferns"), every=3):
    """The town's planting: trees on the high ground, crops in the low plots, flowers and ferns everywhere else."""
    land = {c for c in H.h if free(H, c)}
    grove(H, name, {c for c in land if c in set(hills)}, every, trees, "tw")
    crops(H, name, {c for c in land if c in set(crop_cells)})
    tufts(H, name, {c for c in H.h if free(H, c)}, 3, "garden", tuft)


# ---------------------------------------------------------------- game-scale pieces (owner 2026-12-31): c_gs_* props and houses
# cover several tiles. gs() reads a model's footprint from its glTF, turned by its yaw, levels and blocks those tiles, and
# refuses to land on the street, a stair or another piece (the verge it may overhang), so a layout that does not fit fails loudly.
_GS_BOUNDS = {}


def gs_bounds(model):
    """(x0, x1, z0, z1) of a kit model in tiles, about its anchor tile's centre. Turned boxes are read unturned."""
    if model not in _GS_BOUNDS:
        import json
        with open(os.path.join(M.ROOT, "art", "kit", "props", "map", model + ".gltf"), encoding="utf-8") as f:
            g = json.load(f)
        lo, hi = [1e9, 1e9], [-1e9, -1e9]
        for n in g["nodes"]:
            if "mesh" not in n:
                continue
            t = n.get("translation", [0, 0, 0])
            for p in g["meshes"][n["mesh"]]["primitives"]:
                a = g["accessors"][p["attributes"]["POSITION"]]
                for i, ax in enumerate((0, 2)):
                    lo[i], hi[i] = min(lo[i], t[ax] + a["min"][ax]), max(hi[i], t[ax] + a["max"][ax])
        _GS_BOUNDS[model] = (lo[0], hi[0], lo[1], hi[1])
    return _GS_BOUNDS[model]


def gs_cells(model, x, z, yaw=0, slack=0.3):
    """The tiles a model covers at (x, z) turned `yaw` quarter turns; an overhang under `slack` of a tile is not counted."""
    x0, x1, z0, z1 = gs_bounds(model)
    for _ in range(yaw % 4):                    # a quarter turn takes the front (+z, south) to -x: yaw 1 faces west, 3 east
        x0, x1, z0, z1 = -z1, -z0, x0, x1
    import math
    rng = lambda a, b: range(math.floor(a + 0.5 + slack), math.ceil(b - 0.5 - slack) + 1)
    return [(x + dx, z + dz) for dx in rng(x0, x1) for dz in rng(z0, z1)]


def gs(H, model, x, z, yaw=0, lv=None, level=True, slack=0.3):
    """Set a game-scale piece on its plot: level and block the tiles it covers (zero = the plot's top). A bigger `slack` lets
    roof eaves hang into the next tile."""
    lv = H.h[(x, z)] if lv is None else lv
    cells = [c for c in gs_cells(model, x, z, yaw, slack) if c in H.h]
    bad = [c for c in cells if c in H.way or c in H.block or c in FR.stair_cells(H)]
    assert not bad, "%s at %s lands on %s" % (model, (x, z), bad)
    for c in (c for c in cells if c not in getattr(H, "verge", ())):  # eaves may hang over the verge, as the village houses do
        if level:
            H.h[c] = lv
        H.block.append(c)
    H.fixed.append((model, x, z, lv, yaw))


def gs_all(H, items):
    """gs() for a list of (model, x, z, yaw, level or None): stalls and wells fit their tiles, houses' eaves overhang."""
    for model, x, z, yaw, lv in items:
        gs(H, model, x, z, yaw, lv, slack=0.3 if model in ("c_gs_stall", "c_gs_stall_cloth", "c_gs_well") else 0.45)


def bunting(H, x, z, yaw=0):
    """Where a street once had festival bunting (owner 2027-01-01: a country at war holds no fairs), a war banner now stands either
    side of it on the same two tiles, facing down the street."""
    dx, dz = (2, 0) if yaw % 2 == 0 else (0, 2)
    for c in ((x - dx, z - dz), (x + dx, z + dz)):
        if c in H.h:
            H.block.append(c)
            H.fixed.append(("c_hk_banner", c[0], c[1], H.h[c], yaw + 1))


BURNABLE = {"c_gs_cottage": "c_gs_house_burnt", "c_gs_house_low": "c_gs_house_burnt", "c_gs_house_back": "c_gs_house_burnt",
            "c_gs_house_tall": "c_gs_house_burnt", "c_house_cot": "c_house_burnt", "c_house_low": "c_house_burnt",
            "c_house_thatch": "c_house_burnt", "c_house_tall": "c_house_burnt"}
SMALL_PLANTS = ("c_flowers_a", "c_flowers_b", "c_fern", "c_wf_ferns", "c_lg_lowhedge", "c_lv_wheat", "c_gs_wheat", "grass_a", "grass_b")


def war_spot(H, name, model, yaw, pick, salt="", road_gap=True, tol=0, avoid=()):
    """A flat, free plot for a game-scale piece among the cells pick(c) allows, none on the map's outer two rows; None if no plot."""
    w, d = max(c[0] for c in H.h), max(c[1] for c in H.h)
    stairs = FR.stair_cells(H)
    verge = getattr(H, "verge", set())
    taken = (set(H.block) | {(p[1], p[2]) for p in H.props if p[0] not in SMALL_PLANTS} | {(f[1], f[2]) for f in H.fixed}
             | {(a[1], a[2]) for a in getattr(H, "ats", []) if a[0] not in SMALL_PLANTS})
    near = lambda c: any((c[0] + dx, c[1] + dz) in H.way for dx in (-1, 0, 1) for dz in (-1, 0, 1))
    for c in sorted((c for c in H.h if pick(c)), key=lambda c: M.hsh(name, "war" + model + salt, *c)):
        cells = gs_cells(model, c[0], c[1], yaw, 0.45)
        if all(q in H.h and 2 <= q[0] <= w - 2 and 2 <= q[1] <= d - 2 and q not in H.way and q not in verge and q not in taken
               and q not in stairs and q not in avoid and q not in getattr(H, "war_avoid", ()) and abs(H.h[q] - H.h[c]) <= tol and not (road_gap and near(q)) for q in cells):
            return c
    return None


from straight_roads import TREE_MODELS  # noqa: E402


def scorch(H, name, house):
    """The fire spread from a burnt house (owner 2027-01-01: one shell alone did not say war): ash on the ground for two tiles
    round it, thinning out at the edge, and every tree within four tiles stands dead."""
    model, x, z, lv, yaw = house
    foot = set(gs_cells(model, x, z, yaw, 0.45))
    ring = lambda c: min(max(abs(c[0] - q[0]), abs(c[1] - q[1])) for q in foot)
    stairs = FR.stair_cells(H)
    held = set(H.block) | {(f[1], f[2]) for f in H.fixed}
    near = {c for c in H.h if c not in foot and ring(c) <= 2 and c not in H.way and c not in stairs and c not in held}
    near = {c for c in near if ring(c) == 1 or M.hsh(name, "ash", *c) % 3 != 0}
    H.ats = [a for a in H.ats if (a[1], a[2]) not in near]
    H.props = [p for p in H.props if not ((p[1], p[2]) in near and p[0] in SMALL_PLANTS)]
    H.ats += [("c_bh_ash_" + "abcd"[M.hsh(name, "ashk", *c) % 4], c[0], c[1], H.h[c]) for c in sorted(near)]
    trees = TREE_MODELS | {"c_gs_oak", "c_gs_appletree", "c_gs_pine", "c_vb_fruittree"}
    H.props = [("c_tree_dead",) + tuple(p[1:]) if p[0] in trees and ring((p[1], p[2])) <= 4 else p for p in H.props]
    H.fixed = [("c_tree_dead",) + tuple(f[1:]) if f[0] in trees and ring((f[1], f[2])) <= 4 else f for f in H.fixed]


def war_keep(H, s):
    """The tiles the war pieces leave free: two round every interactable (the trader, the shrine) and the fight's ground round the
    arena, where the markers are dealt (explore_test 2027-01-01: pieces there cut them off)."""
    spots = [c for _k, c in getattr(s, "interact", [])]
    ax, az = getattr(H, "arena", (0, 0))
    return ({(c[0] + dx, c[1] + dz) for c in spots for dx in range(-2, 3) for dz in range(-2, 3)}
            | {(ax + dx, az + dz) for dx in range(-5, 6) for dz in range(-5, 6)})


def war_camp(H, name):
    """The war at the campfire (owner 2027-01-01): whoever rests here is on the road because of it. Soldiers' and refugees'
    tents about the fire, a weapon rack and a war banner standing over it, arms thrown down, and fresh graves toward the rim.
    Each piece goes only where a flat free plot is found for it."""
    W = max(c[0] for c in H.h) + 1
    fire = getattr(H, "arena", (W // 2, W // 2))
    near = lambda r: (lambda c: max(abs(c[0] - fire[0]), abs(c[1] - fire[1])) <= r)
    plan = [("c_gs_tent", 1, near(8), "a"), ("c_gs_tent", 3, near(8), "b"), ("c_gs_tent", 0, near(10), "c"),
            ("c_gs_weaponrack", 0, near(6), ""), ("c_hk_banner", 0, near(4), ""), ("c_gs_fallenarms", 0, near(9), ""),
            ("c_gs_graves", 0, lambda c: min(c[0], c[1], W - 1 - c[0], W - 1 - c[1]) <= 6, "")]
    placed = []
    for model, yaw, pick, salt in plan:
        c = war_spot(H, name, model, yaw, pick, salt, road_gap=model != "c_gs_graves")
        if c:
            gs(H, model, c[0], c[1], yaw, H.h[c], level=False, slack=0.45)
            under = set(gs_cells(model, c[0], c[1], yaw, 0.45))
            H.props = [p for p in H.props if (p[1], p[2]) not in under]
            H.ats = [a for a in H.ats if (a[1], a[2]) not in under]
            placed.append(model)
    return placed


ROAD_SCENES = {                                                        # each road tells two of these (owner 2027-01-01: a country at war)
    "farm": [("c_vb_burnt", 0, 4, 1)],                                 # a farm burnt out off the road, ash and dead trees round it
    "cart": [("c_gs_cart", 0, 2, 0), ("c_wheel_broken", 1, 2, 0), ("c_gs_fallenarms", 0, 3, 0)],   # a supply cart ambushed
    "graves": [("c_gs_graves", 0, 3, 0), ("c_hk_banner", 0, 2, 0)],    # the fallen buried where they fell, a banner over them
    "camp": [("c_gs_tent", 1, 4, 0), ("c_gs_weaponrack", 0, 4, 0)],    # deserters camped off the road
    "block": [("c_gs_chevfrise", 0, 1, 0), ("c_gs_chevfrise", 0, 1, 1)],   # spikes either side of the road
}


def war_road(H, name, exits=()):
    """Traces of the war along a road (owner 2027-01-01): two of ROAD_SCENES, picked by the name, each piece placed within its
    reach of the road (tiles) on a flat free plot, or left out."""
    keys = sorted(ROAD_SCENES, key=lambda k: M.hsh(name, "rs", k))
    way = set(H.way)
    def reach(r):
        return lambda c: 1 <= min((max(abs(c[0] - q[0]), abs(c[1] - q[1])) for q in way), default=99) <= r
    avoid = {(c[0] + dx, c[1] + dz) for c in exits for dx in range(-2, 3) for dz in range(-2, 3)}   # the ways out stay clear
    placed = []
    for k in keys:
        if len(placed) >= 2:
            break
        got = []
        for model, yaw, r, burn in ROAD_SCENES[k]:
            c = war_spot(H, name, model, yaw, reach(r), k, road_gap=False, tol=1 if burn else 0, avoid=avoid)
            if c:
                gs(H, model, c[0], c[1], yaw, H.h[c], level=bool(burn), slack=0.45)
                under = set(gs_cells(model, c[0], c[1], yaw, 0.45))
                H.props = [p for p in H.props if (p[1], p[2]) not in under]
                H.ats = [a for a in H.ats if (a[1], a[2]) not in under]
                if burn:
                    scorch(H, name, H.fixed[-1])
                got.append(model)
        if got:
            placed.append((k, "ok"))
    return [k for k, _ in placed]


def war_road_map(s, name):
    """war_road for maps built straight onto the scene (the cave mouths): two of ROAD_SCENES beside the road, each piece on a flat
    free plot within its reach, the exits kept clear, ash round a burnt farm."""
    W = max(c[0] for c in s.h) + 1
    avoid = {(c[0] + dx, c[1] + dz) for c in s.reserved for dx in range(-2, 3) for dz in range(-2, 3)}
    road = set(s.road)
    def dist(c):
        return min((max(abs(c[0] - q[0]), abs(c[1] - q[1])) for q in road), default=99)
    def free(c):
        return (c in s.h and 2 <= c[0] <= W - 3 and 2 <= c[1] <= W - 3 and c not in s.taken and c not in s.reserved
                and c not in road and c not in s.blocked and c not in avoid)
    placed = []
    for k in sorted(ROAD_SCENES, key=lambda k: M.hsh(name, "rs", k)):
        if len(placed) >= 2:
            break
        got = False
        for model, yaw, r, burn in ROAD_SCENES[k]:
            for c in sorted((c for c in s.h if free(c) and 1 <= dist(c) <= r), key=lambda c: M.hsh(name, "wm" + model + k, *c)):
                cells = gs_cells(model, c[0], c[1], yaw, 0.45)
                if all(free(q) and s.h[q] == s.h[c] for q in cells):
                    MS.solid(s, cells)
                    MS._at(s, model, c[0], c[1], s.h[c], yaw)
                    if burn:
                        ring = {(q[0] + dx, q[1] + dz) for q in cells for dx in (-2, -1, 0, 1, 2) for dz in (-2, -1, 0, 1, 2)} - set(cells)
                        for a in sorted(ring):
                            if free(a) and M.hsh(name, "ash", *a) % 3:
                                MS._at(s, "c_bh_ash_" + "abcd"[M.hsh(name, "ak", *a) % 4], a[0], a[1], s.h[a], M.hsh(name, "ay", *a) % 4)
                                s.taken.add(a)
                    got = True
                    break
        if got:
            placed.append(k)
    return placed


def war_town(H, name):
    """The war reaches the town (owner 2027-01-01: every scene a country at war in the Middle Ages): spiked barriers either side of
    the road where it comes in, a militia watch tower on the high ground, the tents of those who fled here, fresh graves toward the
    rim, a militia weapon rack and arms thrown down. Each piece goes only where a flat free plot is found for it."""
    top = max(H.h[c] for c in H.h if c not in H.way)
    W = max(c[0] for c in H.h) + 1
    mid = W // 2
    plan = [
        ("c_vb_burnt", 0, lambda c: True, ""),                        # a second fire: a burnt-out shed on its own plot
        ("c_gs_chevfrise", 0, lambda c: c[1] >= W - 7 and 2 <= abs(c[0] - mid) <= 6, "s"),
        ("c_gs_chevfrise", 0, lambda c: c[1] <= 6 and 2 <= abs(c[0] - mid) <= 6, "n"),
        ("c_lv_watchtower", 0, lambda c: H.h[c] >= top - 4, ""),
        ("c_gs_tent", 1, lambda c: True, "a"),
        ("c_gs_tent", 0, lambda c: True, "b"),
        ("c_gs_graves", 0, lambda c: min(c[0], c[1], W - 1 - c[0], W - 1 - c[1]) <= 5, ""),
        ("c_gs_weaponrack", 0, lambda c: abs(c[0] - mid) <= 7, ""),
        ("c_gs_fallenarms", 0, lambda c: True, ""),
    ]
    placed = []
    homes = sorted((i for i, f in enumerate(H.fixed) if f[0] in BURNABLE), key=lambda i: M.hsh(name, "burnt", H.fixed[i][1], H.fixed[i][2]))
    for i in homes[:1 if len(homes) < 3 else 2]:                      # houses burnt out among the lived-in ones (two where there are
        H.fixed[i] = (BURNABLE[H.fixed[i][0]],) + tuple(H.fixed[i][1:])   # three or more); the shop stands
        placed.append(H.fixed[i][0])
        scorch(H, name, H.fixed[i])
    laid = [f for f in H.fixed if f[0] == "c_gs_house_burnt" and f not in [H.fixed[i] for i in homes[:2]]]
    for f in laid:                                                     # a plan's own burnt house gets its scorch too
        scorch(H, name, f)
    if not homes and not laid:                                         # only the shop stands: the burnt house gets a plot of its own
        plan.insert(0, ("c_gs_house_burnt", 0, lambda c: True, ""))
    for model, yaw, pick, salt in plan:
        burnt = model in ("c_gs_house_burnt", "c_vb_burnt")                           # its plot levelled like any house's: one step either way is fine
        c = war_spot(H, name, model, yaw, pick, salt, road_gap=model not in ("c_gs_tent", "c_lv_watchtower") and not burnt, tol=1 if burnt else 0)
        if c:
            gs(H, model, c[0], c[1], yaw, H.h[c], level=burnt, slack=0.45)
            if burnt:
                scorch(H, name, H.fixed[-1])
            under = set(gs_cells(model, c[0], c[1], yaw, 0.45))
            H.props = [p for p in H.props if (p[1], p[2]) not in under]
            if hasattr(H, "ats"):
                H.ats = [a for a in H.ats if (a[1], a[2]) not in under]
            placed.append(model)
    return placed


def beds(H, name, kinds=("c_flowers_a", "c_flowers_b"), edge=("c_wf_ferns", "c_fern")):
    """Planting with intent (owner 2026-12-31: scattered tufts looked messy, bare ground looked superficial). Every plant has a
    reason to be where it is: a low hedge along the top of every terrace drop, ferns in the shade at the foot of every terrace
    wall, a flower bed along the foot of every building and piece (one kind per stretch, in runs with gaps), a fern skirt round
    each tree, clumps of bushes along the roadside, in runs with breaks and
    never at a stair, a band of wild growth along the map's rim. Open ground between them stays grass."""
    taken = {(p[1], p[2]) for p in H.props} | {(a[1], a[2]) for a in H.ats} | {(f[1], f[2]) for f in H.fixed}
    stairs = FR.stair_cells(H)
    xs, zs = [c[0] for c in H.h], [c[1] for c in H.h]
    x0, x1, z0, z1 = min(xs), max(xs), min(zs), max(zs)
    trees = {(p[1], p[2]) for p in H.props}
    NB4 = ((1, 0), (-1, 0), (0, 1), (0, -1))
    def near_way(c):
        return any((c[0] + dx, c[1] + dz) in H.way or (c[0] + dx, c[1] + dz) in stairs for dx, dz in NB4)
    def near_stair(c):                                                 # the foot and head of a stair stay clear
        return any((c[0] + dx, c[1] + dz) in stairs for dx in (-1, 0, 1) for dz in (-1, 0, 1))
    def run(salt, c, n=3):                                             # runs of ~3 tiles on, the odd one off: a bed, not a dot
        return M.hsh(name, salt, c[0] // n, c[1] // n) % 4 != 0
    for c in sorted(H.verge):                                          # the roadside: bush clumps on the shoulder, in runs with breaks
        x, z = c
        if (c in H.way or c in H.block or c in taken or near_stair(c) or min(x - x0, x1 - x, z - z0, z1 - z) <= 2
                or not M.hsh(name, "rs", x // 3, z // 3) % 3 or not M.hsh(name, "rb", x, z) % 4):
            continue
        H.ats.append((("c_wf_ferns", "c_fern", "c_wf_ferns", "c_flowers_b")[M.hsh(name, "rsk", x // 3, z // 3) % 4], x, z, H.h[c]))
        taken.add(c)
    for c in sorted(H.h):
        if c in H.way or c in H.verge or c in H.block or c in taken or c in H.skin or c in stairs:
            continue
        x, z = c
        lv = H.h[c]
        drop = [(dx, dz) for dx, dz in NB4 if H.h.get((x + dx, z + dz), lv) <= lv - 2]
        rise = any(H.h.get((x + dx, z + dz), lv) >= lv + 2 for dx, dz in NB4)
        wall = any((x + dx, z + dz) in H.block and abs(H.h.get((x + dx, z + dz), lv) - lv) <= 1 for dx, dz in NB4)
        tree = any((x + dx, z + dz) in trees for dx, dz in NB4)
        rim = min(x - x0, x1 - x, z - z0, z1 - z) <= 1
        if drop and not near_way(c):
            H.fixed.append(("c_lg_lowhedge", x, z, lv, 0 if drop[0][0] == 0 else 1))
        elif wall and run("bd", c):
            H.ats.append((kinds[M.hsh(name, "bk", x // 4, z // 4) % len(kinds)], x, z, lv))
        elif rise and run("ft", c):
            H.ats.append(("c_wf_ferns", x, z, lv))
        elif tree and M.hsh(name, "sk", x, z) % 2 == 0:
            H.ats.append(("c_fern", x, z, lv))
        elif rim and run("rm", c, 2) and (min(x - x0, x1 - x, z - z0, z1 - z) == 0 or M.hsh(name, "r2", x, z) % 2 == 0):
            H.ats.append((edge[M.hsh(name, "rk", x // 4, z // 4) % len(edge)], x, z, lv))


def tidy_town(H, name):
    """A town's planting redone with intent: the plan's scattered tufts taken up, beds() planted, the builders' own random
    ferns and scatter switched off (H.tidy). A plan that already planted beds() is left as it is."""
    if getattr(H, "tidy", False):
        return
    H.ats = [a for a in H.ats if a[0] not in ("c_flowers_a", "c_flowers_b", "c_fern", "c_wf_ferns")]
    H.tidy = True
    beds(H, name)


def orchard(H, name, cells, step=4, salt="ot"):
    """A few big old apple trees (owner 2027-01-01: c_gs_appletree is the tree scale; small-tree grids read as filler): one
    per step x step block of the given cells, its trunk tile blocked, wildflowers under the crowns so no lawn is bare."""
    cells = {c for c in cells if free(H, c)}
    for bx, bz in sorted({(c[0] // step, c[1] // step) for c in cells}):
        block = sorted(c for c in cells if (c[0] // step, c[1] // step) == (bx, bz))
        inner = [c for c in block if all((c[0] + dx, c[1] + dz) in cells for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1)))]
        if len(block) < step * step // 3 or not inner:
            continue
        c = inner[M.hsh(name, salt, bx, bz) % len(inner)]
        fixed(H, "c_gs_appletree", c[0], c[1], M.hsh(name, salt + "y", bx, bz) % 4)
        H.block.append(c)
    grove(H, name, {c for c in cells if free(H, c) and c not in H.block}, 2, ("c_flowers_a", "c_flowers_b"), salt + "f")


def big_pines(H, name, step=5):
    """The towns' small pines redone at the apple tree's scale (owner 2027-01-01): one c_gs_pine per step x step block where
    pines stood, the rest of them turned to ferns under it, so the stand stays full but reads as a few big trees."""
    pines = [p for p in H.props if p[0] == "cliff_pine"]
    if not pines:
        return
    keep = {}
    for p in sorted(pines, key=lambda p: M.hsh(name, "bp", p[1], p[2])):
        keep.setdefault((p[1] // step, p[2] // step), p)
    kept = set(keep.values())
    H.props = [("c_gs_pine",) + p[1:] if p in kept else (("c_fern", "c_wf_ferns")[M.hsh(name, "bf", p[1], p[2]) % 2],) + p[1:] if p[0] == "cliff_pine" else p
               for p in H.props]


TREE_MARKS = ("pine", "c_tree_", "fruittree", "appletree", "greatapple", "c_oak", "c_elder", "cypress")


def off_edge(H):
    """No tree on the map's outermost row (owner 2027-01-01: "don't place trees at the literal edge of the map"); a fern
    takes the spot so the rim is not left bare."""
    w, d = max(c[0] for c in H.h), max(c[1] for c in H.h)
    edge = lambda x, z: x in (0, w) or z in (0, d)
    tree = lambda m: any(t in m for t in TREE_MARKS)
    H.props = [("c_fern",) + p[1:] if tree(p[0]) and edge(p[1], p[2]) else p for p in H.props]
    H.fixed = [f for f in H.fixed if not (tree(f[0]) and edge(f[1], f[2]))]

