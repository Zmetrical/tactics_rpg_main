"""Lavender grove fight rooms, remade by hand (owner, 2026-12-22): the region is fields, not lavender. Each room merges three
ideas, each found by its own Pinterest search (briefs approved 2026-12-22, "All six"). Built as showcase/fields_<n>; slots in
tools/scenes/showcase_slots.json once approved.

Owner, 2026-12-22, on the first blockouts ("this looks bad, look at the previous scenes"): a lump on an empty grass plate. Like
quarry_2 and waterfall_1, the land fills the room edge to edge, rises to 18-22 at the back (north, z 0) and falls to the front
(south), in broad terraces with bitten outlines, rock and grass ledges mixed, planted on every level. Exits N1 and S1 sit where the
road meets the edge, at the road's level there; room_lanes opens other exits only where a side is low enough.
Technique as straight_roads.py: blocks, merge() against pillars, kit set pieces in H.fixed, groves, fields, hedges.
Run: python tools/scenes/field_rooms.py [name ...]
"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import straight_roads as SR
import mountain_scenes as MS
import hill_mouths as HM
from hill_mouths import merge
from mountain_scenes import S, M, Blocks, _vn

WX, D = 23, 21
PLANS = {}
ALL = [(x, z) for x in range(WX) for z in range(D)]
SIZES = {}   # rooms built bigger than WX x D, as (width, depth); a plan reads its own cells from all_cells(name)


def all_cells(name):
    w, d = SIZES.get(name, (WX, D))
    return [(x, z) for x in range(w) for z in range(d)]
NB = ((1, 0), (-1, 0), (0, 1), (0, -1))


def plan(name, kind, title, mood="noon"):
    def wrap(f):
        PLANS[name] = (f, kind, title, mood)
        return f
    return wrap


def nz(name, salt, x, z, s=5):
    """Smooth noise in -0.5..0.5: bites terrace outlines."""
    return _vn(name, salt, x, z, s, s) - 0.5


def path(H, pts, levels, skin=Blocks.ROAD, verge=1):
    """The road through `pts`, levels[i] at pts[i], spread evenly along each leg (a level a tile at most); a verge `verge` wide at
    the road's level beside it, so the road runs in a cutting or on a causeway, never beside a pillar."""
    cells = []
    for i in range(len(pts) - 1):
        leg = list(SR.lane([pts[i], pts[i + 1]], [0]))
        if cells:
            leg = leg[1:]
        k = 1 if cells else 0                                          # later legs start one past their first point
        n = max(len(leg) - 1 + k, 1)
        assert n >= abs(levels[i + 1] - levels[i]), "path leg %s-%s: %d tiles for %d levels" % (pts[i], pts[i + 1], n, abs(levels[i + 1] - levels[i]))
        for j, c in enumerate(leg):
            t = (j + k) / n
            cells.append((c, round(levels[i] + (levels[i + 1] - levels[i]) * t)))
    road = dict(cells)
    for c, lv in road.items():
        H.h[c] = lv
        H.way.add(c)
        H.skin[c] = skin
    for c in sorted(SR.grow(set(road), verge)):
        if c in H.h and c not in road:
            near = min(road, key=lambda r: (abs(r[0] - c[0]) + abs(r[1] - c[1]), r))
            H.h[c] = road[near]
            H.verge.add(c)
    return road


def stair_cells(H):
    out = set()
    for pts in getattr(H, "stairs", []):
        for (x0, z0), (x1, z1) in zip(pts, pts[1:]):
            n = max(abs(x1 - x0), abs(z1 - z0))
            out |= {(x0 + (x1 - x0) * i // max(n, 1), z0 + (z1 - z0) * i // max(n, 1)) for i in range(n + 1)}
    return out


def free(H, c):
    return (c in H.h and c not in H.way and c not in H.verge and c not in H.block and c not in {(p[1], p[2]) for p in H.props}
            and c not in stair_cells(H))


def grove(H, name, cells, every=2, mix=SR.TREES, salt="gv"):
    for c in sorted(cells):
        if free(H, c) and M.hsh(name, salt, *c) % every == 0:
            H.props.append((mix[M.hsh(name, salt + "m", *c) % len(mix)], c[0], c[1], M.hsh(name, salt + "y", *c) % 4))


def fixed(H, model, x, z, yaw=0, lv=None):
    H.fixed.append((model, x, z, H.h[(x, z)] if lv is None else lv, yaw))


def crops(H, name, cells, salt="cr"):
    """Fields in strips: wheat, flowers, green, one crop per strip, a hedge on every lip that falls away."""
    for c in sorted(cells):
        if not free(H, c):
            continue
        lv = H.h[c]
        if any(H.h.get((c[0] + dx, c[1] + dz), lv) <= lv - 2 for dx, dz in NB):
            fixed(H, "c_lv_hedge", *c, 0 if H.h.get((c[0], c[1] + 1), lv) < lv or H.h.get((c[0], c[1] - 1), lv) < lv else 1)
            continue
        crop = (M.hsh(name, salt, lv, c[0] // 5) % 3)
        if crop == 0:
            fixed(H, "c_lv_wheat", *c, 0)
        elif crop == 1:
            fixed(H, "c_flowers_a", *c)
            fixed(H, "c_flowers_b", *c)


def keep_edge(name, prop):
    """Trees on the outer rings wall the scene off from the other camera turns: keep one small tree in four there."""
    model, x, z = prop[0], prop[1], prop[2]
    w, d = SIZES.get(name, (WX, D))
    if model not in SR.TREE_MODELS or 2 <= x <= w - 3 and 2 <= z <= d - 3:
        return True
    return model in ("cliff_pine", "c_tree_young") and M.hsh(name, "rim", x, z) % 4 == 0


def make(name):
    """A room; one bigger than 21 tiles widens the shared helpers' map bound while it builds (they clip at HM.W / SR.W)."""
    w, d = SIZES.get(name, (WX, D))
    old = HM.W, SR.W
    HM.W = SR.W = max(old[0], w, d) if name in SIZES else old[0]
    try:
        return _make(name)
    finally:
        HM.W, SR.W = old


def _make(name):
    if name == "fields_3":
        return build_hay_keep(name)
    if name == "fields_1":
        return build_toll_gate(name)
    if name == "fields_2":
        return build_grandstand(name)
    if name == "fields_5":
        return build_belfry(name)
    if name == "fields_4":
        return build_abbey(name)
    if name == "fields_6":
        return build_split_keep(name)
    f, kind, title, mood = PLANS[name]
    w, d = SIZES.get(name, (WX, D))
    m = S.Map(name, w, "lavender_grove", kind, title, mood)
    s = m.s
    s.d = d
    s.h = {}
    s.exits = {side + "1": M.side_cells(s, side, w // 2) for side in ("N", "S")}
    s.entries = {k: M.entry_cells(v, k[0]) for k, v in s.exits.items()}
    s.reserved = {c for k in s.exits for c in s.exits[k] + s.entries[k]}
    H = SR.new_plan(4)
    H.walk, H.fixed, H.verge = set(), [], set()
    f(H, name, s)
    if name in SIZES:
        import kinds_common
        kinds_common.side_roads(H, s, name)
    if kind in ("junction", "shop", "campfire") and name in SIZES:
        import kinds_common
        H.war_avoid = kinds_common.war_keep(H, s)
    if kind in ("junction", "shop") and name in SIZES:
        import kinds_common
        kinds_common.war_town(H, name)
    if kind == "campfire" and name in SIZES:
        import kinds_common
        kinds_common.war_camp(H, name)
    if kind in ("junction", "shop", "campfire", "rival_camp") and name in SIZES:  # the game-scale towns and camps: planting with intent
        import kinds_common
        kinds_common.tidy_town(H, name)
    for c in s.reserved:                                       # the exits at the road's own level where it meets the edge
        assert c in H.way or c in H.verge, "%s: exit cell %s off the road" % (name, c)
    H.props = [p for p in H.props if keep_edge(name, p)]
    SR.climb(H)
    SR.drape(H, name)
    SR.bare_faces(H.h, H.skin, H.way | H.verge, earth=getattr(H, "earth", ()))
    H.tree_every, H.tree_top, H.pine_keep = 10 ** 6, 40, getattr(H, "pine_keep", 3)
    H.vines, H.boulders = False, True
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


# ------------------------------------------------------------------------------------------------------------------------ rooms

@plan("fields_1", "battle", "The Holloway")
def holloway(H, name, s):
    """Holloway (sunken lane, roots over the track) + hedgerow tree arches + chalk hill figure. Field country stands at 14-15 and
    climbs to a wooded ridge at 19-20 across the back; the lane has worn itself 4-7 deep into it from the north edge to the front
    meadows; a giant yew stands astride it, the lane running between its roots; a white horse is cut in the turf of the west plateau; the east steps down in broad fields."""
    for x, z in ALL:
        zb = z + 2.4 * nz(name, "zb", x, z)
        xb = x + 2.4 * nz(name, "xb", x, z)
        lv = 20 if zb < 2.5 else 17 if zb < 5 else 14 if zb < 13 else 11 if zb < 16 else 8 if zb < 18.5 else 6
        if xb > 17.5 and zb >= 5:
            lv -= 3                                                    # the east falls in one more step
        if xb < 3.5 and zb < 13:
            lv += 2                                                    # the west plateau stands higher
        H.h[(x, z)] = lv
    H.h = merge(H.h, set())
    lane = path(H, [(11, 0), (11, 4), (11, 12), (14, 15), (14, 17), (11, 18), (11, 20)], [12, 11, 10, 8, 7, 6, 6])
    fixed(H, "c_df_roottree", 11, 9)                                   # the landmark: the giant yew astride the lane
    H.block += [(x, z) for x in (8, 9, 13, 14) for z in (8, 9, 10)]
    SR.stair(H, (10, 5), (6, 5), (6, 7), (3, 7))                       # up the bank to the white horse
    SR.stair(H, (14, 14), (17, 14), (17, 11))
    SR.stair(H, (16, 8), (16, 5))                                      # up to the ridge fields
    SR.stair(H, (10, 18), (8, 18), (8, 17))                            # onto the west front field
    horse = ["XX    ", "XXXXXX", " X  X ", "X    X"]
    for i, row in enumerate(horse):                                    # the chalk figure on the west plateau
        for j, ch in enumerate(row):
            c = (1 + j, 7 + i)
            if ch == "X" and free(H, c):
                H.skin[c] = Blocks.ROAD
                H.earth = getattr(H, "earth", set()) | {c}
    H.way |= {c for c, v in H.skin.items() if v == Blocks.ROAD and c not in lane}  # keep the figure clear of planting
    rims = {c for c in H.h if math.hypot(c[0] - 11, c[1] - 9) > 4.5 and c not in H.way and c not in H.verge and any(n in H.verge and H.h[n] <= H.h[c] - 3 for n in ((c[0] + dx, c[1] + dz) for dx, dz in NB))}
    grove(H, name, rims, 3, ("c_tree_broad", "c_tree_tall", "c_tree_broad", "c_tree_young"), "rim")  # trees lean over the lane
    grove(H, name, {c for c, lv in H.h.items() if lv >= 17 and math.hypot(c[0] - 11, c[1] - 9) > 4.5}, 3, salt="ridge")
    crops(H, name, {c for c, lv in H.h.items() if lv <= 14 and c[0] >= 13 and c[1] >= 4})
    crops(H, name, {c for c, lv in H.h.items() if lv in (8, 6, 5)}, "front")
    H.props += [("c_cart", 9, 18, 1), ("c_lv_sheaf", 15, 19, 0), ("c_lv_sheaf", 16, 19, 1)]
    H.arena = (12, 15)


@plan("fields_2", "battle", "The Tilted Meadow")
def tilted_meadow(H, name, s):
    """Tilted rock strata + hedged fields + lone oak on a lip. The whole room is one ploughed field tipped up: it climbs from the
    front meadow (5) to a lip at 21 across the back, in bands three levels high with rock showing at every step; a rock rib closes
    the west, an orchard bank the east; the great tower mill stands on the lip, its sails over the field, and the farm track zigzags up to its door."""
    for x, z in ALL:
        e = 5 + (D - 1 - z) * 0.85 + x * 0.12 + 3.0 * nz(name, "e", x, z, 6)
        lv = 5 + 3 * int(max(e - 5, 0) // 3)
        if x + 2 * nz(name, "w", x, z) < 2.5:
            lv += 4                                                    # the west rib
        H.h[(x, z)] = min(lv, 23)
    H.h = merge(H.h, set())
    path(H, [(11, 0), (11, 2), (16, 3), (16, 6), (6, 8), (6, 11), (16, 13), (16, 16), (11, 18), (11, 20)],
         [21, 20, 19, 16, 13, 12, 10, 8, 6, 5])
    knoll = [(x, z) for x in range(0, 6) for z in range(12, 17) if (x, z) not in H.way and (x, z) not in H.verge]
    for c in knoll:                                                    # the mill's knoll, level with the track at its door
        H.h[c] = H.h[(6, 11)]
    fixed(H, "c_great_mill", 4, 14)                                    # the landmark: the tower mill, sails over the field
    SR.stair(H, (9, 8), (9, 5))                                        # up to the top field
    SR.stair(H, (12, 17), (9, 17))
    H.block += [(x, z) for x in range(1, 6) for z in range(13, 16)]
    crops(H, name, {c for c in H.h if 3 <= c[0] <= 19 and c[1] >= 4})
    grove(H, name, {c for c in H.h if c[0] <= 3}, 2, ("cliff_pine", "c_tree_young", "cliff_pine"), "rib")
    grove(H, name, {c for c in H.h if c[0] >= 20}, 2, ("c_vb_fruittree", "c_tree_young", "c_vb_fruittree"), "orch")
    H.props += [("c_hives", 19, 17, 0), ("c_lv_sheaf", 8, 17, 0), ("c_lv_sheaf", 9, 16, 1), ("c_cart", 18, 10, 1)]
    H.arena = (11, 10)
    H.pine_keep = 2


@plan("fields_3", "battle", "The Hay Yard Fort")
def hay_yard(H, name, s):
    """Haystacks + wagon laager + round threshing floor, built to the landmark rule with its scale row (set_dressing_rules
    section 8, owner 2026-12-22: "more extravagant and ambitious, the main landmark"). A ringfort: the bandits took the great hay
    farm on its round hill and made it a fort. Tiers: the dry ditch (5) rings the hill; the palisaded yard (10) with the stone
    threshing floor and a ring of carts and ricks; the rick mound (14) on the yard's north side; the timber hay tower (20) on the
    mound, with its hoist, the highest thing in the room. A west loft on stilts (14) gives a second perch. The south track climbs
    the outside of the ditch to the gatehouse; the north track crosses the ditch by a causeway to the postern on the mound.
    Behind: the wooded ridge (17-19); west the orchard bank, east the copse, in front the meadows."""
    cx, cz = 11, 10
    yard, mound, ditch = set(), set(), set()
    for x, z in ALL:
        r = math.hypot(x - cx, z - cz) + 0.8 * nz(name, "r", x, z)
        zb = z + 2.0 * nz(name, "zb", x, z)
        lv = 19 if zb < 1.5 else 17 if zb < 3 else 6
        if x + 2 * nz(name, "w", x, z) < 3.5:
            lv = max(lv, 11)                                           # the orchard bank
        if x + 2 * nz(name, "e", x, z) > 18.5 and zb < 15:
            lv = max(lv, 9)                                            # the copse
        if zb > 17.5:
            lv = 5
        if r <= 6.0:
            lv = 14 if z <= 6 else 10
            (mound if z <= 6 else yard).add((x, z))
        elif r <= 7.4:
            lv = 5
            ditch.add((x, z))
        H.h[(x, z)] = lv
    H.h = merge(H.h, yard | mound | ditch)
    path(H, [(11, 20), (11, 18), (16, 18), (16, 16), (11, 16)], [5, 5, 9, 10, 10], Blocks.DRY)   # up to the gatehouse
    path(H, [(11, 0), (11, 1), (11, 3), (11, 4)], [17, 16, 15, 14], Blocks.DRY)                               # the causeway to the postern
    H.earth = set(yard | mound | ditch)
    for c in yard | mound:
        H.skin[c] = Blocks.STONE if math.hypot(c[0] - 11, c[1] - 11) <= 2.3 else Blocks.DRY   # threshing floor, trampled yard
    for c in ditch:
        H.skin[c] = Blocks.GRASS
    # the hero: the bandits' great lookout on the rick mound, the highest thing in the room, the hay hoist below it
    fixed(H, "c_hy_keep", 13, 5, 0)                                   # the hay keep (map_kit.js), its hoist out over the yard
    H.block += [(x, z) for x in range(12, 15) for z in range(4, 7)] + [(13, 7)]
    # the west loft on its stilts, over the yard
    for x in range(5, 8):
        for z in range(9, 13):
            H.cubes.append((x, 14, z, Blocks.DRY))
            H.walk.add((x, z))
    for x, z in ((5, 9), (7, 9), (5, 12), (7, 12)):
        fixed(H, "c_op_stilts", x, z, 0)
    for x, z, model in ((5, 10, "c_vb_stack"), (6, 12, "c_lv_sheaf")):
        H.fixed.append((model, x, z, 14, 0))
    SR.ladder(H, (8, 12), (7, 12), 14)
    SR.stair(H, (16, 11), (16, 7), (15, 7), (15, 6))                                     # yard up to the mound
    SR.stair(H, (8, 11), (8, 7), (9, 7), (9, 6))
    gates = [(11, 16), (13, 16), (11, 4)]
    near_gate = {(g[0] + dx, g[1] + dz) for g in gates for dx in (-1, 0, 1) for dz in (-1, 0, 1)}
    rim = yard | mound
    for c in sorted(rim):                                              # the palisade on the rim, broken only at the gates
        if c in near_gate or c in H.way or c in H.verge or H.h[c] < 10:
            continue
        for (dx, dz), yaw in (((0, -1), 0), ((-1, 0), 3), ((0, 1), 2), ((1, 0), 1)):
            if (c[0] + dx, c[1] + dz) not in rim:
                fixed(H, "c_cw_stakes", *c, yaw)
                break
    H.fixed.append(("c_hf_gatetower", 13, 16, 10, 1))                 # the gate tower, the south track running under it
    H.block += [(13, 15), (13, 17)]
    for c in sorted(ditch):                                            # stakes in the ditch
        if free(H, c) and M.hsh(name, "dt", *c) % 4 == 0:
            fixed(H, "c_cw_ditchstakes", *c, M.hsh(name, "dty", *c) % 4)
    ring = [(round(cx + 4.3 * math.cos(a)), round(cz + 1 + 4.3 * math.sin(a))) for a in [i * math.pi / 6 for i in range(12)]]
    for i, c in enumerate(dict.fromkeys(ring)):                        # the laager: carts and ricks round the floor
        if free(H, c) and c in yard and c[1] < 15:
            H.props.append((("c_cart", "c_vb_stack", "c_gq_cart", "c_vb_stack")[i % 4], c[0], c[1], (i // 3) % 4))
    for (x, z), model in (((9, 6), "c_vb_stack"), ((14, 5), "c_f_sacks"), ((8, 5), "c_woodstack")):
        if free(H, (x, z)):
            H.props.append((model, x, z, 0))
    for pts in (((2, 11), (2, 18)), ((20, 18), (20, 13)), ((21, 11), (17, 11)), ((1, 3), (1, 9))):
        SR.stair(H, *pts)                                              # outside: the meadows, the orchard, the copse
    grove(H, name, {c for c, lv in H.h.items() if lv >= 17 and c not in mound}, 2, salt="ridge")
    grove(H, name, {c for c in H.h if c[0] <= 3 and H.h[c] == 11}, 3, ("c_vb_fruittree", "c_tree_young"), "orch")
    grove(H, name, {c for c in H.h if c[0] >= 19 and H.h[c] == 9}, 3, salt="east")
    crops(H, name, {c for c, lv in H.h.items() if lv in (5, 6) and c not in ditch and c[1] >= 17})
    H.arena = (11, 11)


@plan("fields_4", "elite", "The Tithe Barn")
def tithe_barn(H, name, s):
    """Tithe barn + walled orchard terraces + bank barn ramp. The barn is set into the hill: its yard at 9, its back against the
    terrace at 15, so the loft doors open on the upper field. The road comes in over the hill (18), runs past the loft and down the
    walled ramp into the yard; orchard terraces step down the west; the tithe fields fill the front."""
    for x, z in ALL:
        zb = z + 2.2 * nz(name, "zb", x, z)
        xb = x + 2.2 * nz(name, "xb", x, z)
        lv = 19 if zb < 3 else 15 if zb < 6.5 else 9 if zb < 14.5 else 6
        if xb < 6 and zb >= 3:
            lv = 15 if zb < 9 else 12 if zb < 13 else lv               # orchard terraces
        if xb > 17.5 and 6.5 <= zb < 14.5:
            lv = 12
        H.h[(x, z)] = lv
    for x in range(9, 14):                                             # the barn's plot
        for z in range(7, 13):
            H.h[(x, z)] = 9
    H.h = merge(H.h, {(x, z) for x in range(9, 14) for z in range(7, 13)})
    path(H, [(11, 0), (11, 2), (16, 3), (20, 5), (20, 14), (14, 16), (11, 18), (11, 20)], [16, 16, 15, 15, 9, 7, 6, 6])
    SR.on(H, "c_vb_barn", 11, 10, 9, 3, 0)
    SR.stair(H, (8, 13), (5, 13), (5, 12))                             # up into the orchard
    SR.block_rect(H, 9, 7, 13, 12)
    for x, z in ALL:                                                   # dry walls along the orchard lips
        c = (x, z)
        if x < 7 and free(H, c) and any(H.h.get((x + dx, z + dz), 0) <= H.h[c] - 3 for dx, dz in NB) and M.hsh(name, "wl", x, z) % 2 == 0:
            fixed(H, "c_cm_wall", x, z, 0)
    grove(H, name, {c for c in H.h if c[0] < 7 and H.h[c] in (12, 15)}, 2, ("c_vb_fruittree", "c_vb_fruittree", "c_tree_young"), "orch")
    grove(H, name, {c for c, lv in H.h.items() if lv >= 19}, 2, salt="hill")
    crops(H, name, {c for c, lv in H.h.items() if lv == 6 or (lv == 15 and c[0] >= 7)})
    H.props += [("c_cart", 15, 12, 1), ("c_lv_sheaf", 14, 13, 0), ("c_lv_sheaf", 8, 13, 0), ("c_f_sacks", 8, 9, 0),
                ("c_f_casks", 15, 8, 0), ("c_well", 16, 10, 0), ("c_woodstack", 18, 9, 0), ("c_hives", 3, 16, 0)]
    H.arena = (11, 14)


@plan("fields_5", "elite", "The Stone Rings")
def stone_rings(H, name, s):
    """Henge bank and ditch + standing stones + barrow. On a shelf of the downs a ring bank (10) with a ditch (8) outside it holds a
    floor (9) and a turf barrow (11) with a stone door; standing stones crown the bank; the downs climb to a wooded crest (19) with a great
    trilithon behind, and fall to the front meadow."""
    cx, cz = 11, 11
    for x, z in ALL:
        zb = z + 2.2 * nz(name, "zb", x, z)
        lv = 19 if zb < 2.5 else 15 if zb < 4.5 else 10 if zb < 17 else 6
        if abs(x - cx) + 2 * nz(name, "x", x, z) > 9.5 and 2.5 <= zb < 17:
            lv = 13                                                    # the downs rise either side
        r = math.hypot(x - cx, z - cz)
        if r <= 8.4:
            lv = 11 if r <= 1.8 else 10 if r <= 2.8 else 9 if r <= 4.8 else 10 if r <= 6.6 else 8
        H.h[(x, z)] = lv
    H.h = merge(H.h, {c for c in ALL if math.hypot(c[0] - cx, c[1] - cz) <= 8.4})
    for c, lv in (((3, 11), 10), ((4, 11), 10), ((18, 11), 11), ((19, 11), 12)):   # causeways over the ditch onto the downs
        H.h[c] = lv
    path(H, [(11, 0), (11, 3), (11, 6), (8, 8), (7, 13), (10, 15), (11, 18), (11, 20)], [15, 12, 10, 9, 9, 9, 7, 6], Blocks.GRASS)
    for i in range(8):                                                  # the landmark: eight great stones on the bank
        a = i * math.pi / 4 + math.pi / 8
        c = (round(cx + 5.7 * math.cos(a)), round(cz + 5.7 * math.sin(a)))
        if free(H, c):
            fixed(H, "c_df_menhir", *c, i % 4)
            H.block.append(c)
    fixed(H, "c_df_trilithon", 11, 14, 0, 9)                           # the barrow's door
    H.block += [(10, 14), (11, 14), (12, 14)]
    fixed(H, "c_df_trilithon", 15, 1)
    H.block += [(14, 1), (15, 1), (16, 1)]
    grove(H, name, {c for c, lv in H.h.items() if lv >= 15 and math.hypot(c[0] - cx, c[1] - cz) > 9}, 2, salt="crest")
    grove(H, name, {c for c, lv in H.h.items() if lv == 13 and math.hypot(c[0] - cx, c[1] - cz) > 9}, 4, ("c_tree_broad", "cliff_pine", "c_tree_young"), "downs")
    crops(H, name, {c for c, lv in H.h.items() if lv == 6})
    H.earth = {c for c in ALL if math.hypot(c[0] - cx, c[1] - cz) <= 8.4}   # the ring stays turf: only the stones are grey
    H.reeds = [c for c, lv in H.h.items() if lv == 8 and math.hypot(c[0] - cx, c[1] - cz) > 6.6 and M.hsh(name, "rd", *c) % 3 == 0]
    H.arena = (9, 10)


@plan("fields_6", "miniboss", "The Keep That Fell", "dusk")
def keep_that_fell(H, name, s):
    """Motte and bailey + a keep split open + a flooded meadow. The broken keep stands on a steep motte (14) in the flooded meadow;
    the bailey (6) on the south with its stake line; a causeway from the wooded back bank (16) comes down onto the motte's shoulder (9),
    a stair climbs to the top; the front meadow lies under the water's edge."""
    cx, cz = 12, 8
    for x, z in ALL:
        zb = z + 2 * nz(name, "zb", x, z)
        r = math.hypot(x - cx, z - cz) + 1.0 * nz(name, "r", x, z)
        lv = 16 if zb < 2.5 else 3
        if abs(x - 11) + 2 * nz(name, "x", x, z) > 9.5 and zb >= 2.5:
            lv = 10                                                    # the wooded banks either side
        if zb > 18.2:
            lv = 5
        if r <= 3.9:
            lv = 14
        elif r <= 6.0:
            lv = 9
        elif 12.5 <= z <= 16 and 5 <= x <= 17:
            lv = 6
        H.h[(x, z)] = lv
    H.h = merge(H.h, set())
    path(H, [(11, 20), (11, 18), (11, 15), (7, 13), (7, 8)], [5, 5, 6, 9, 9])
    path(H, [(11, 0), (11, 1), (17, 3), (17, 6)], [16, 16, 11, 9])
    path(H, [(8, 7), (8, 5), (10, 4)], [10, 12, 14], verge=0)
    for c in ((x, z) for x in range(4, 20) for z in range(2, 13)):     # the motte's shoulder: a ring walk round it
        if H.h[c] == 9 and c not in H.way:
            H.verge.add(c)
    H.water.append(([c for c, lv in H.h.items() if lv == 3], "c_pc_water3"))
    fixed(H, "c_rh_keep", 12, 8)
    H.block += [(x, z) for x in range(10, 15) for z in range(6, 11)]
    for c in sorted(H.h):                                              # the bailey's stakes and the stakes in the shallows
        if H.h[c] == 6 and free(H, c) and any(H.h.get((c[0] + dx, c[1] + dz), 6) == 3 for dx, dz in NB) and M.hsh(name, "st", *c) % 2 == 0:
            fixed(H, "c_cw_stakes", *c, 0)
        elif H.h[c] == 3 and M.hsh(name, "ds", *c) % 9 == 0 and c not in H.way:
            fixed(H, "c_cw_ditchstakes", *c, M.hsh(name, "dy", *c) % 2)
    grove(H, name, {c for c, lv in H.h.items() if lv in (10, 16)}, 2, ("c_tree_broad", "c_tree_willow", "c_tree_tall", "c_tree_young"), "bank")
    H.reeds = [c for c, lv in H.h.items() if lv in (5, 6) and M.hsh(name, "rd", *c) % 3 == 0]
    H.props += [("c_woodstack", 15, 14, 0), ("c_f_crates", 8, 15, 1), ("c_brazier", 13, 13, 0)]
    H.arena = (11, 4)


# ---------------------------------------------------------------------------------------------- The Hay Keep (fields_3), blockout
# Owner 2026-12-22: landmarks are boss rooms, windmill_1 the bar; picked layout 2 of three. The scene is the keep: the bandits' hay keep,
# eleven tiles square, fills the middle and the fight is on and in it. A raid's fire burnt out its south face, so its floors stand open to
# the yard: the threshing floor (4) behind the great door, the hay loft (10) over it, the upper loft (16) under the thatch, each set
# back further from the breach; a stair inside joins each to the next, and the wall tops at 10 are a walk round the keep. The ricks the
# bandits dragged out of the fire are heaped against the breach's west side, a climb from the yard to the wall walk. Before the breach:
# the yard and the wagon laager (S1); round it, the fields, falling to the back (N1). Built of blocks: plain masses for the blockout.
def hk_geom(name):
    """The keep's floors as build_hay_keep lays them (kept in step with it): for the floor models written into map_kit.js."""
    X0, X1, Z0, Z1 = 6, 16, 3, 13
    base = {(x, z) for x in range(X0, X1 + 1) for z in range(Z0, Z1 + 1)}
    ring = {(x, z) for x, z in base if x in (X0, X1) or z in (Z0, Z1)}
    inner = base - ring
    rag = lambda salt, x: M.hsh(name, salt, x, 0) % 2
    loft = {(x, z) for x, z in inner if z <= 10 + rag("lf", x)}
    upper = {(x, z) for x, z in inner if z <= 7 + rag("up", x)}
    stair1 = {(9, 12): 5, (9, 11): 6, (9, 10): 7, (9, 9): 8, (9, 8): 9}
    stair2 = {(13, 10): 11, (13, 9): 12, (13, 8): 13, (13, 7): 14, (13, 6): 15}
    return loft - set(stair1), upper - set(stair2), stair2


def hk_js(name="fields_3"):
    """Writes the keep's floor pieces into map_kit.js between the generated markers: c_up1_hk_loft (zero = the loft's walk at tile
    (11, 8)), c_up2_hk_upper (zero = the upper loft's walk at the same tile). Planks, the charred joists at the burnt edge, hay ricks,
    braziers, the stair up from the loft: what stands on a floor goes with it, so it hides with it."""
    loft, upper, stair2 = hk_geom(name)
    L = lambda c: ((c[0] - 11) * 16, (c[1] - 8) * 16)

    def floor(cells, ricks, fires):
        out = []
        for c in sorted(cells):
            x, z = L(c)
            out.append("k.B('plank', %d, -2, %d, 16, 2, 16);" % (x - 8, z - 8))
            out.append("k.B('bark', %d, -1.6, %d, 16, 1.8, 1.5);" % (x - 8, z - 8 + (c[0] % 2) * 8))
            if (c[0], c[1] + 1) not in cells:                       # the burnt edge: broken joists and soot
                for i, ln in enumerate((9, 4, 12, 6)):
                    if (c[0] * 3 + i) % 4 != 1:
                        out.append("k.B('char', %d, -4, %d, 2.5, 4, %d);" % (x - 7 + i * 4, z + 6, ln))
                out.append("k.B('soot', %d, -1.2, %d, 16, 1.4, 3);" % (x - 8, z + 4))
        for c in ricks:
            x, z = L(c)
            out.append("k.B('hay', %d, 0, %d, 13, 9, 13); k.B('hay', %d, 9, %d, 10, 5, 10); k.B('hay', %d, 14, %d, 6, 4, 6); k.B('bark', %d, 18, %d, 1, 3, 1);"
                       % (x - 6.5, z - 6.5, x - 5, z - 5, x - 3, z - 3, x - 0.5, z - 0.5))
        for c in fires:
            x, z = L(c)
            out.append("k.B('iron', %d, 0, %d, 6, 7, 6); k.C('flame', %d, 7, %d, 4, 4, 4); k.C('soot', %d, 0, %d, 10, 0.6, 10);" % (x - 3, z - 3, x, z, x, z))
        return "\n\t".join(out)
    stair = []
    for (cx, cz), lv in sorted(stair2.items()):
        x, z = L((cx, cz))
        stair.append("k.B('plank', %d, -2, %d, 16, %d, 16); k.B('bark', %d, %d, %d, 16, 1.5, 2);" % (x - 8, z - 8, (lv - 10) * 8 + 2, x - 8, (lv - 10) * 8 - 1, z + 6))
    js = ("// >>> hay keep floors (generated by tools/scenes/field_rooms.py hk_js; do not edit)\n"
          "PIECES.c_up1_hk_loft = piece(k => {\n\t" + floor(loft, [(7, 5), (15, 4), (11, 6), (8, 9)], [(15, 9), (7, 7)]) + "\n\t" + "\n\t".join(stair) + "\n});\n"
          "PIECES.c_up2_hk_upper = piece(k => {\n\t" + floor(upper, [(8, 4), (14, 5), (10, 5)], [(12, 4)]) + "\n});\n"
          "// <<< hay keep floors\n")
    p = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../workflow/art/sources/props/map_kit.js")
    src = open(p, encoding="utf-8").read()
    a, b = src.find("// >>> hay keep floors"), src.find("// <<< hay keep floors\n")
    src = src[:a] + js + src[b + len("// <<< hay keep floors\n"):] if a >= 0 else src.replace("return async function mapKit(", js + "\nreturn async function mapKit(")
    open(p, "w", encoding="utf-8").write(src)


def build_hay_keep(name):
    import showcase2 as S2
    m = S.Map(name, WX, "lavender_grove", "battle", "The Hay Yard Fort", "noon")
    s = m.s
    s.d = D
    s.exits = {"N1": M.side_cells(s, "N", 11), "S1": M.side_cells(s, "S", 11)}
    s.entries = {k: M.entry_cells(v, k[0]) for k, v in s.exits.items()}
    s.reserved = {c for k in s.exits for c in s.exits[k] + s.entries[k]}
    YARD, FLOOR, LOFT, UPPER, EAVE = 3, 4, 10, 16, 22
    X0, X1, Z0, Z1 = 6, 16, 3, 13
    base = {(x, z) for x in range(X0, X1 + 1) for z in range(Z0, Z1 + 1)}
    ring = {(x, z) for x, z in base if x in (X0, X1) or z in (Z0, Z1)}
    inner = base - ring
    rag = lambda salt, x: M.hsh(name, salt, x, 0) % 2                 # the fire's ragged edge
    loft = {(x, z) for x, z in inner if z <= 10 + rag("lf", x)}       # each floor set back further from the breach
    upper = {(x, z) for x, z in inner if z <= 7 + rag("up", x)}
    towers = {(x, z) for x in (6, 7, 15, 16) for z in (12, 13)}       # two stone towers flank the breach
    stair1 = {(9, 12): 5, (9, 11): 6, (9, 10): 7, (9, 9): 8, (9, 8): 9}             # threshing floor to the loft
    stair2 = {(13, 10): 11, (13, 9): 12, (13, 8): 13, (13, 7): 14, (13, 6): 15}     # loft to the upper loft
    ramp = {(5, 17): 4, (5, 16): 5, (5, 15): 6, (5, 14): 7, (5, 13): 8, (5, 12): 9, (5, 11): 10}   # the ricks against the west wall
    buttress = {(x, Z0 - 1) for x in (7, 14)} | {(X0 - 1, z) for z in (5, 8)} | {(X1 + 1, z) for z in (5, 8, 11)}
    h, skin = {}, {}
    for x in range(WX):
        for z in range(D):
            h[(x, z)] = YARD + 1 if z <= 1 else YARD
            skin[(x, z)] = Blocks.GRASS
    for x in range(6, 17):                                            # the yard before the breach, trampled bare
        for z in range(Z1 + 1, 19):
            if M.hsh(name, "yd", x, z) % 5:
                skin[(x, z)] = Blocks.DRY
    for z in range(Z1 + 1, D):
        for x in (10, 11, 12):
            skin[(x, z)] = Blocks.ROAD
    for x in (10, 11, 12):
        skin[(x, 0)] = skin[(x, 1)] = Blocks.ROAD
    for c, lv in ramp.items():
        h[c], skin[c] = lv, Blocks.DRY
    for c in buttress:
        h[c], skin[c] = 8, Blocks.STONE
    b = Blocks()
    for (x, z), top in h.items():
        if (x, z) in base:
            continue
        for layer in range(top + 1):
            b.put(x, layer, z, Blocks.STONE)
        b.put(x, top, z, skin[(x, z)])
    for x, z in ring:                                                 # the walls: stone to the loft, its top the wall walk
        for layer in range(LOFT + 1):
            b.put(x, layer, z, Blocks.STONE)
    wall_top = lambda x, z: EAVE if z <= 8 else UPPER if z <= 10 else LOFT          # whole under the roof's frame, burnt down south of it
    for x, z in ring - towers:                                        # timber above, burnt back raggedly from the south
        for layer in range(LOFT + 1, wall_top(x, z) + 1):
            b.put(x, layer, z, Blocks.WOOD)
    for x, z in towers:
        for layer in range(LOFT + 1, 19 + (x + z) % 2):
            b.put(x, layer, z, Blocks.STONE)
    for x, z in towers:                                               # crenels at the corners
        if (x in (6, 16)) and z == 13 or (x in (7, 15)) and z == 12:
            b.put(x, 19 + (x + z) % 2, z, Blocks.STONE)
            b.put(x, 21, z, Blocks.STONE)
    for x, z in inner:
        for layer in range(FLOOR + 1):
            b.put(x, layer, z, Blocks.STONE)
        if (x, z) in loft and (x, z) not in stair1:
            b.put(x, LOFT, z, Blocks.WOOD)
        if (x, z) in upper and (x, z) not in stair2:
            b.put(x, UPPER, z, Blocks.WOOD)
    for (x, z), lv in stair1.items():
        for layer in range(FLOOR + 1, lv + 1):
            b.put(x, layer, z, Blocks.WOOD)
    for (x, z), lv in stair2.items():
        for layer in range(LOFT + 1, lv + 1):
            b.put(x, layer, z, Blocks.WOOD)
    for x in range(10, 13):                                           # the great door, the north door
        for layer in range(FLOOR + 1, FLOOR + 5):
            b.cut(x, layer, Z1)
    for layer in range(FLOOR + 1, FLOOR + 4):
        b.cut(11, layer, Z0)
    for x, z in ((X0, 5), (X1, 5), (X0, 8), (X1, 8)):                 # windows on the loft
        for layer in range(LOFT + 2, LOFT + 4):
            b.cut(x, layer, z)
    for x in (8, 11, 14):
        for layer in range(LOFT + 2, LOFT + 4):
            b.cut(x, layer, Z0)
        for layer in range(UPPER + 2, UPPER + 4):
            b.cut(x, layer, Z0)
    s.floor_levels = [FLOOR, LOFT, UPPER, EAVE]                       # the windmill's way: floors over the leader's hide while inside
    s.floor_area = set(base)
    for x, z in inner:                                                # the lofts are drawn by their pieces: their blocks bare
        for f, _top in enumerate(b.tops(x, z)):
            if f >= 1:
                s.bare.add((x + 1000 * f, z))
    s.use_blocks(b)
    s.h = b.ground()
    for c in s.h:
        if skin.get(c) == Blocks.GRASS and c not in base:
            s.surfaces[c] = "grass"
    s.road |= {(x, z) for x in (10, 11, 12) for z in range(Z1 + 1, D)} | {(x, z) for x in (10, 11, 12) for z in (0, 1, 2)}
    keep = set(s.road) | set(ramp) | set(stair1) | set(stair2) | {(11, Z1), (11, Z0), (11, Z0 - 1)}
    t = S2.Tools(m, name, None, protect=keep)
    for model, x, z, yaw in (("c_gq_tent", 2, 7, 1), ("c_vb_stack", 1, 9, 0), ("c_vb_stack", 3, 5, 0), ("c_cart", 2, 10, 0)):
        t.stand(model, x, z, yaw)                                     # the bandits' tent and their stolen ricks under the west wall
    for model, x, z, yaw in (("c_cart", 7, 16, 1), ("c_vb_stack", 8, 17, 0), ("c_gq_cart", 15, 16, 3), ("c_vb_stack", 14, 17, 0),
                             ("c_cart", 8, 19, 0), ("c_vb_stack", 17, 15, 0), ("c_vb_stack", 4, 16, 0), ("c_vb_stack", 4, 18, 0),
                             ("c_cart", 14, 19, 2), ("c_vb_stack", 19, 13, 0), ("c_vb_stack", 20, 10, 0)):
        t.stand(model, x, z, yaw)
    for model, x, z in (("c_vb_stack", 7, 5), ("c_vb_stack", 15, 4), ("c_vb_stack", 10, 6), ("c_lv_sheaf", 13, 10)):
        t.stand(model, x, z)
    for (x, z), lv in sorted(s.h.items()):                            # the fields round the keep
        if not t.free((x, z)) or (x, z) in base or skin.get((x, z)) != Blocks.GRASS or (6 <= x <= 16 and z >= 14) or (x, z) in ramp:
            continue
        if M.hsh(name, "wheat", x, z) % 100 < 70:
            t.tryput("crop_field", x, z)
    for model, x, z in (("c_tree_broad", 0, 20), ("c_tree_young", 22, 0), ("c_tree_broad", 22, 20), ("c_tree_tall", 0, 0)):
        t.stand(model, x, z)
    # detail: the thatch, the burnt edges, hay on the floors, the hoist, the bandits' standards and fires
    MS._at(s, "c_up3_hk_roof", 11, 5, EAVE)                          # the floors and the thatch hide over the leader's floor inside
    MS._at(s, "c_up1_hk_loft", 11, 8, LOFT)
    MS._at(s, "c_up2_hk_upper", 11, 8, UPPER)
    for x, z in sorted(ring - towers):                                # the timber storeys' half-timbered faces, outside
        top = wall_top(x, z)
        for (dx, dz), yaw in (((0, -1), 0), ((-1, 0), 3), ((0, 1), 2), ((1, 0), 1)):
            if (x + dx, z + dz) in base:
                continue
            for lv, ceil in ((LOFT, UPPER), (UPPER, EAVE)):
                if top >= ceil:
                    MS._at(s, "c_hk_frame", x, z, lv, yaw)
    faces = (((0, -1), 0), ((-1, 0), 3), ((0, 1), 2), ((1, 0), 1))
    for x, z in sorted(ring):                                         # the stone: coursed faces, a slit in every third
        for (dx, dz), yaw in faces:
            if (x + dx, z + dz) not in base and not (z == Z1 and dz == 1 and 10 <= x <= 12) and not ((x, z) == (11, Z0) and dz == -1):
                MS._at(s, "c_hk_stoneslit" if (x + z) % 3 == 0 else "c_hk_stone", x, z, YARD, yaw)
    for x, z in sorted(ring - towers):                                # inside, seen through the breach: stone, then timber
        for (dx, dz), yaw in faces:
            if (x + dx, z + dz) in inner and (x + dx, z + dz) not in stair1 and not (z == Z1 and 10 <= x <= 12) and (x, z) != (11, Z0):
                MS._at(s, "c_hk_inner", x, z, FLOOR, yaw)
                for lv, ceil in ((LOFT, UPPER), (UPPER, EAVE)):
                    if wall_top(x, z) >= ceil:
                        MS._at(s, "c_hk_frame", x, z, lv, yaw)
    for x, z in sorted(ring - towers):                                # charred stubs on the burnt wall tops
        if 9 <= z < Z1:
            MS._at(s, "c_hk_stubs", x, z, wall_top(x, z), M.hsh(name, "stub", x, z) % 4)
    for x, z in sorted(towers):                                       # the towers above the wall walk
        for (dx, dz), yaw in faces:
            if (x + dx, z + dz) not in towers:
                MS._at(s, "c_hk_tower", x, z, LOFT, yaw)
    for model, x, z, lv in (("c_brazier", 6, 3, LOFT), ("c_brazier", 16, 3, LOFT), ("c_brazier", 11, 11, FLOOR),
                            ("c_hk_banner", 6, 12, 18), ("c_hk_banner", 16, 13, 19), ("c_hk_banner", 11, 3, LOFT)):
        MS._at(s, model, x, z, lv)
    for model, x, z in (("c_f_crates", 13, 11), ("c_f_sacks", 7, 10), ("c_vb_stack", 14, 5), ("c_woodstack", 10, 4)):
        t.stand(model, x, z)
    for model, x, z, yaw in (("c_gq_tent", 19, 17, 3), ("c_t_spit", 13, 18, 0), ("c_f_rack", 17, 18, 0),
                             ("c_well", 18, 4, 0), ("c_woodstack", 20, 15, 1), ("c_f_crates", 3, 11, 0)):
        t.stand(model, x, z, yaw)                                     # the bandits' camp in the yard and under the walls
    for i, (x, z) in enumerate(((10, 15), (13, 15), (9, 14), (14, 16), (8, 13), (15, 14))):
        if t.free((x, z)):
            MS._flat(s, "c_bh_ash_" + "abcd"[i % 4], x, z, i % 4)        # ash and burnt thatch blown out of the breach
    S.scatter_cover(s, grass_share=0.12, stone_share=0.03)
    m.finish((11, 8), arena_r=3, planting=False)


def fit_faces(s, b, cells, pick, top=26):
    """Dress every bare side of `cells` with face models fitted to its height: runs of up to 7 levels, pick(x, z, lowest layer, levels)
    names the model (zero at the run's foot, the north face of the tile, turned to each side)."""
    for x, z in sorted(cells):
        for (dx, dz), yaw in (((0, -1), 0), ((-1, 0), 3), ((0, 1), 2), ((1, 0), 1)):
            run = []
            for layer in range(top):
                bare = (x, layer, z) in b and (x + dx, layer, z + dz) not in b
                if bare:
                    run.append(layer)
                if run and (not bare or layer == top - 1):
                    lo, n = run[0], len(run)
                    while n > 0:
                        k = min(n, 7)
                        MS._at(s, pick(x, z, lo, k), x, z, lo - 1, yaw)
                        lo, n = lo + k, n - k
                    run = []


def build_toll_gate(name):
    """The Toll Gate (owner picked 2026-12-22; brief approved "Build it"). A stone gatehouse bridges the holloway across the middle of
    the room: two drum towers on the banks, a gate hall over the lane with the passage under it, its north face the portcullis wall,
    its south side broken open (a timber gallery fell) so the camera sees in. Bandits hold it and fleece every cart: the north lane is a
    queue of stopped carts at a chain, the south a flagstoned toll yard heaped with what they took. Fight tiers: the lane and the
    passage (3), the hall and the banks (10), the gallery and the tower tops (16-17). Blockout: plain masses only."""
    m = S.Map(name, WX, "lavender_grove", "battle", "The Toll Gate", "noon")
    s = m.s
    s.d = D
    s.exits = {"N1": M.side_cells(s, "N", 11), "S1": M.side_cells(s, "S", 11)}
    s.entries = {k: M.entry_cells(v, k[0]) for k, v in s.exits.items()}
    s.reserved = {c for k in s.exits for c in s.exits[k] + s.entries[k]}
    LANE, BANK, WALK, TTOP = 3, 10, 16, 17
    hall = {(x, z) for x in range(8, 15) for z in range(6, 12)}
    passage = {(x, z) for x in (10, 11, 12) for z in range(6, 12)}
    gallery = {(x, z) for x in range(8, 15) for z in (7, 8, 9)}
    stair = {(13, 10): 11, (12, 10): 12, (11, 10): 13, (10, 10): 14, (9, 10): 15}      # hall floor to the gallery
    def drum(cx):
        return {(x, z) for x in range(cx - 2, cx + 3) for z in range(5, 11)
                if not (abs(x - cx) == 2 and z in (5, 10))}            # round-ish: the corners cut
    towers = drum(5) | drum(17)
    west_ramp = {(x, z): 4 + (19 - z) for x in (3, 4) for z in range(13, 20)}            # yard (3) up to the west bank (10)
    east_ramp = {(x, z): 4 + (x - 15) for x in range(15, 22) for z in (3, 4)}             # north lane (3) up to the east bank
    h, skin = {}, {}
    for x in range(WX):
        for z in range(D):
            lane = 8 <= x <= 14 or (5 <= x <= 17 and 13 <= z <= 19)
            h[(x, z)] = LANE if lane else BANK
            skin[(x, z)] = (Blocks.ROAD if 13 <= z <= 19 and 5 <= x <= 17 else Blocks.DRY) if lane else Blocks.GRASS
    for c, lv in list(west_ramp.items()) + list(east_ramp.items()):
        h[c], skin[c] = lv, Blocks.DRY
    b = Blocks()
    for (x, z), top in h.items():
        if (x, z) in hall or (x, z) in towers:
            continue
        for layer in range(top + 1):
            b.put(x, layer, z, Blocks.STONE)
        b.put(x, top, z, skin[(x, z)])
    for x, z in hall:                                                 # the gate: solid sides, the passage under a vault
        for layer in range(BANK + 1):
            if (x, z) in passage and LANE < layer < LANE + 4:
                continue
            b.put(x, layer, z, Blocks.STONE)
        if (x, z) in passage:
            b.put(x, LANE, z, Blocks.DRY)
        if (x, z) in stair:
            for layer in range(BANK + 1, stair[(x, z)] + 1):
                b.put(x, layer, z, Blocks.STONE)
        if (x, z) in gallery:
            b.put(x, WALK, z, Blocks.WOOD)                              # the gallery floor over the hall
        if z == 6:                                                    # the portcullis wall, its walk at the gallery
            for layer in range(BANK + 1, WALK + 1):
                b.put(x, layer, z, Blocks.STONE)
            if x % 2 == 0 and not 9 <= x <= 13:
                b.put(x, WALK + 1, z, Blocks.STONE)
    for x in range(9, 14):                                            # the portcullis tower over the gate, standing out over the lane
        for z in (4, 5):
            for layer in range(BANK + 5):
                if (10 <= x <= 12 and LANE < layer < LANE + 4) or (z == 4 and layer < BANK - 1):
                    continue
                b.put(x, layer, z, Blocks.STONE)
            if 10 <= x <= 12:
                b.put(x, LANE, z, Blocks.DRY)
    for x in range(9, 14):
        for z in (4, 5, 6):
            for layer in range(BANK + 1, 22 + 1):
                b.put(x, layer, z, Blocks.STONE)
            if (x + z) % 2 == 0 or z == 4 and x in (9, 13):
                b.put(x, 23, z, Blocks.STONE)
    for x in (10, 12):
        for layer in (18, 19):
            b.cut(x, layer, 4)
    for x, z in towers:
        outer = x <= 4 or x >= 18                                      # each drum's outer half a turret to 23, its inner half a terrace at 17
        top = 23 if outer else TTOP
        for layer in range(top + 1):
            b.put(x, layer, z, Blocks.STONE)

        rim = any((x + dx, z + dz) not in towers for dx, dz in NB)
        if not outer and rim and (x + z) % 2 == 0 and not (x in (7, 15) and 7 <= z <= 9):
            b.put(x, TTOP + 1, z, Blocks.STONE)                         # crenels, open on the hall side
    s.use_blocks(b)
    s.h = b.ground()
    for c in s.h:
        if skin.get(c) == Blocks.GRASS and c not in hall and c not in towers:
            s.surfaces[c] = "grass"
        elif s.h[c] == LANE:
            s.surfaces[c] = "stone" if skin.get(c) == Blocks.ROAD else "dry"   # the yard flagged, the lane worn earth
    s.road |= {(x, z) for x in (10, 11, 12) for z in (0, 1, 2, 18, 19, 20)}
    import showcase2 as S2
    gate = hall | towers | {(x, z) for x in range(9, 14) for z in (4, 5)}
    fit_faces(s, b, gate, lambda x, z, lo, k: ("c_tg_slit%d" if k >= 5 and (x + z + lo) % 3 == 0 else "c_tg_face%d") % k)
    MS._at(s, "c_tg_portcullis", 11, 4, LANE)
    MS._at(s, "c_tg_cap", 4, 7, 23)
    MS._at(s, "c_tg_cap", 18, 8, 23, 2)
    MS._at(s, "c_tg_fall", 11, 12, LANE)
    MS.solid(s, [(x, z) for x in (8, 9, 13, 14) for z in (12, 13, 14)])   # under the fallen decks
    MS._at(s, "c_tg_chain", 11, 2, LANE)
    for model, x, z, lv in (("c_hk_banner", 11, 5, 23), ("c_hk_banner", 8, 7, WALK), ("c_hk_banner", 14, 7, WALK),
                            ("c_brazier", 9, 8, BANK), ("c_brazier", 7, 8, TTOP), ("c_brazier", 15, 8, TTOP)):
        MS._at(s, model, x, z, lv)
    keep = set(s.road) | set(west_ramp) | set(east_ramp) | set(stair) | passage | {(x, z) for x in (10, 11, 12) for z in range(0, 21)}
    t = S2.Tools(m, name, None, protect=keep)
    for model, x, z, yaw in (("c_cart", 9, 1, 0), ("c_gq_cart", 13, 0, 0), ("c_f_goods", 8, 3, 0), ("c_f_casks", 14, 2, 0),
                             ("c_f_sacks", 13, 3, 0), ("c_cart", 8, 0, 0),                       # the queue stopped at the chain
                             ("c_cart", 6, 14, 1), ("c_gq_cart", 16, 18, 3), ("c_f_casks", 5, 16, 0), ("c_f_crates", 7, 19, 0),
                             ("c_f_sacks", 17, 14, 0), ("c_f_goods", 15, 13, 0), ("c_f_chest", 6, 17, 1), ("c_f_rack", 17, 16, 3),
                             ("c_f_casks", 14, 19, 0), ("c_f_crates", 8, 13, 0), ("c_brazier", 9, 16, 0), ("c_brazier", 14, 15, 0)):
        t.stand(model, x, z, yaw)                                     # ...and the toll yard heaped with what was taken
    for z in range(D):                                                # hedges along the lips of the holloway
        for x, out in ((7, 6), (15, 16), (4, 3), (18, 19)):
            c = (x, z)
            if s.h.get(c) == BANK and c not in gate and (x in (7, 15) and not 4 <= z <= 12 or x in (4, 18) and 13 <= z <= 19) \
                    and z not in (5, 6, 12) and c not in west_ramp and c not in east_ramp and M.hsh(name, "hg", x, z) % 6:
                t.stand("c_lv_hedge", x, z, 1 if x in (7, 15) else 0)
    for x, z in ((4, 12), (18, 12)):
        t.stand("c_lv_hedge", x, z, 0)
    for (x, z), lv in sorted(s.h.items()):                            # the fields on the banks
        if lv == BANK and skin.get((x, z)) == Blocks.GRASS and t.free((x, z)) and (x, z) not in gate and M.hsh(name, "wh", x, z) % 100 < 75 \
                and (x <= 5 or x >= 17 or z in (0, 1, 19, 20)) and not (z in (11, 12) and 5 <= x <= 17):
            t.tryput("crop_field", x, z)
    for model, x, z in (("c_tree_broad", 0, 20), ("c_tree_tall", 22, 19), ("c_tree_young", 0, 0), ("c_tree_broad", 22, 1),
                        ("c_tree_young", 0, 9), ("c_tree_tall", 22, 12), ("c_lv_sheaf", 2, 3), ("c_lv_sheaf", 20, 7),
                        ("c_lv_sheaf", 1, 15), ("c_lv_sheaf", 21, 17), ("c_vb_stack", 19, 1), ("c_vb_stack", 2, 18)):
        t.stand(model, x, z)                                          # hedgerow trees, sheaves and a rick in the fields
    S.scatter_cover(s, grass_share=0.12, stone_share=0.03)
    m.finish((11, 16), arena_r=3, planting=False)


def build_grandstand(name):
    """The Tourney Ground (owner picked 2026-12-22 over the lime kiln: "does not make sense for a landmark"; layout C, the great
    grandstand). The lists where the lords of the fields hold their summer tournament, taken by a bandit champion as his fighting pit.
    One huge timber grandstand fills the north: rows of seats rising from the tilt yard, a roofed upper gallery along its back, the
    royal box crowning its middle, two storeys over the gate where N1 comes in under it. The tilt yard runs across in front with the
    barrier down its length, low stands at the sides, the pavilion camp south by S1. Fight tiers: the yard (3), the rows (4-8), the
    gallery and the box (13). Blockout: plain masses only."""
    m = S.Map(name, WX, "lavender_grove", "battle", "The Tourney Ground", "noon")
    s = m.s
    s.d = D
    s.exits = {"N1": M.side_cells(s, "N", 11), "S1": M.side_cells(s, "S", 11)}
    s.entries = {k: M.entry_cells(v, k[0]) for k, v in s.exits.items()}
    s.reserved = {c for k in s.exits for c in s.exits[k] + s.entries[k]}
    YARD, GAL, BOX = 3, 13, 17
    gate = {(x, z) for x in (10, 11, 12) for z in range(0, 8)}
    rows = {(x, z): 4 + (7 - z) for x in range(1, 21) for z in range(3, 8)} | {(x, z): 8 for x in range(1, 21) for z in (0, 1, 2)}
    gallery = {(x, z) for x in range(1, 21) for z in (0, 1, 2)}
    box = {(x, z) for x in range(8, 15) for z in range(0, 6)}
    box_posts = {(8, 0), (14, 0), (8, 5), (14, 5)}
    stair = {(21, 3): 9, (21, 2): 10, (21, 1): 11, (21, 0): 12}         # the east stair to the gallery
    wall_steps = {(7, 19): 4, (6, 19): 5, (5, 19): 6, (15, 19): 4, (16, 19): 5, (17, 19): 6}   # up to the south wall walk, between crenels
    barrier = {(x, 12) for x in range(6, 17)}
    WALL, TOWER = 7, 11
    towers = {(x, z) for x in (0, 1, 21, 22) for z in (18, 19, 20)}
    sgate = {(x, 20) for x in (10, 11, 12)}
    gatehouse = {(x, z) for x in range(9, 14) for z in (19, 20)}
    passage = {(x, z) for x in (10, 11, 12) for z in (19, 20)}
    pavilions = ((5, 17), (17, 16))
    # the ruin: the tournament ended in fire; the east wing burnt, the walls breached, a tower broken short
    burnt = lambda x, z: (x >= 13 and z <= 7 or x >= 19 and z <= 14 or M.hsh(name, "bn", x, z) % 3 == 0)   # the fire spread west in patches
    bare = lambda x, z: M.hsh(name, "bs", x, z) % 6 == 0                          # seats gone altogether
    hole = {(x, 2) for x in (4, 5, 15, 16, 17, 18, 19)}                     # the front edge burnt through; the row behind still walks   # the gallery floor burnt through
    breach = {(2, 20): 5, (3, 20): 4, (4, 20): 4, (5, 20): 5, (6, 20): 6, (0, 9): 5, (0, 10): 4, (0, 11): 4, (0, 12): 4, (0, 13): 5,
              (22, 15): 5, (22, 16): 4, (22, 17): 5}
    broken = {(x, z) for x in (21, 22) for z in (18, 19, 20)}                     # the south-east tower, broken short
    gaps = {(x, 12) for x in range(6, 17)} - {(7, 12), (8, 12), (12, 12), (15, 12)}   # the tilt, mostly fallen
    tents = {(cx + dx, cz + dz) for cx, cz in pavilions for dx in (-1, 0, 1) for dz in (-1, 0, 1)}
    h, skin = {}, {}
    for x in range(WX):
        for z in range(D):
            c = (x, z)
            if c in gate:
                lv, sk = YARD, Blocks.DRY
            elif c in rows:
                lv, sk = rows[c], Blocks.WOOD
            elif c in stair:
                lv, sk = stair[c], Blocks.WOOD
            elif c in wall_steps:
                lv, sk = wall_steps[c], Blocks.STONE
            elif c in breach:
                lv, sk = breach[c], Blocks.STONE
            elif c in towers:
                lv, sk = (TOWER - 2 if c in broken else TOWER), Blocks.STONE
            elif (x in (0, 22) or z == 20) and c not in sgate:
                lv, sk = WALL, Blocks.STONE                                   # the curtain wall, its walk a fight tier
            elif 8 <= z <= 17 and (x <= 3 or x >= 19) and not (x >= 19 and z > 14):
                lv, sk = YARD + (4 - x if x <= 3 else x - 18), Blocks.WOOD     # the side stands against the walls
            elif 8 <= z <= 16 and 4 <= x <= 18:
                lv, sk = YARD, Blocks.DRY                                     # the tilt yard
            else:
                lv, sk = YARD, Blocks.GRASS
            h[c], skin[c] = lv, sk
    b = Blocks()
    for (x, z), top in h.items():
        for layer in range(top + 1):
            b.put(x, layer, z, Blocks.STONE if layer <= YARD else Blocks.WOOD)
        b.put(x, top, z, skin[(x, z)])
    for c in gallery | box:                                           # the gallery and the box's floor, roofed over the top rows
        if c not in box_posts and c not in hole:
            b.put(c[0], GAL, c[1], Blocks.WOOD)
    for x, z in box_posts:
        for layer in range(YARD + 1, BOX + 3):
            b.put(x, layer, z, Blocks.WOOD)
    for x in range(1, 21):                                            # the gallery's back screen and roof, open at the stair heads
        for layer in range(GAL + 1, GAL + 5):
            if not 8 <= x <= 14 and x not in (1, 20) and (x < 15 or layer <= GAL + 1 + (x % 2)):
                b.put(x, layer, 0, Blocks.WOOD)                           # burnt down to stubs in the east
    for x, z in gatehouse:                                            # the south gatehouse over S1
        top = TOWER - 1 if x == 13 else TOWER + 1                     # its east corner fallen
        for layer in range(YARD + 1, top + 1):
            if (x, z) in passage and layer <= YARD + 3:
                continue
            b.put(x, layer, z, Blocks.STONE)
    for x, z in towers | gatehouse:                                   # crenels
        if (x + z) % 2 == 0 and (x, z) not in broken and x != 13 and (x, z) != (12, 20):
            b.put(x, (TOWER + 2 if (x, z) in gatehouse else TOWER + 1), z, Blocks.STONE)
    for x in range(WX):
        for z in range(D):
            if (x in (0, 22) or z == 20) and (x, z) not in towers and (x, z) not in gatehouse and (x + z) % 2 == 0 and h[(x, z)] == WALL:
                b.put(x, WALL + 1, z, Blocks.STONE)
    s.use_blocks(b)
    s.h = b.ground()
    for c in s.h:
        s.surfaces[c] = {Blocks.GRASS: "grass", Blocks.DRY: "dry"}.get(skin.get(c), "stone")
    MS.solid(s, sorted((barrier - gaps) | tents | box_posts | (gatehouse - passage)))
    MS.S_hang(s, "c_lad_8_13", 1, 3, 0)                               # the west ladder from the top row to the gallery
    s.ladders.append(((1, 3), (1000 + 1, 2)))
    s.taken.add((1, 3))
    s.road |= {(x, z) for x in (10, 11, 12) for z in (18, 19, 20)}
    # detail: stone on the walls, timber scaffolding on the stands, cloth on the galleries, the box's canopy, the tilt, the pavilions
    stone = {c for c in h if skin[c] == Blocks.STONE and h[c] > YARD} | towers | gatehouse
    fit_faces(s, b, stone, lambda x, z, lo, k: ("c_tg_slit%d" if k >= 5 and (x + z) % 4 == 0 else "c_tg_face%d") % k)
    timber = {c for c in h if skin[c] == Blocks.WOOD} | box_posts | {(x, 0) for x in range(1, 21)} | gallery | box
    fit_faces(s, b, timber - stone, lambda x, z, lo, k: "c_tn_brace%d" % k)
    for x in range(1, 21):
        if not 8 <= x <= 14:
            if x in (1, 2, 3, 6):
                MS._at(s, "c_tn_roof", x, 1, GAL + 4)
            if (x, 2) not in hole:
                MS._at(s, "c_tn_valance" if x in (1, 2, 6) else "c_tn_valance_torn", x, 2, GAL, 2)
    for x in range(8, 15):
        MS._at(s, "c_tn_valance" if x < 11 else "c_tn_valance_torn", x, 5, GAL, 2)
    for z in (3, 4, 5):
        MS._at(s, "c_tn_valance_torn", 8, z, GAL, 3)
        MS._at(s, "c_tn_valance_torn", 14, z, GAL, 1)
    MS._at(s, "c_tn_box_torn", 11, 3, BOX + 3)
    for c in sorted(h):                                               # plank seats on every row
        if skin[c] == Blocks.WOOD and c not in stair and c not in box_posts and c not in s.taken and not bare(*c):
            MS._at(s, "c_tn_seat_burnt" if burnt(*c) else "c_tn_seat", c[0], c[1], h[c], 0 if c[1] <= 7 else 3 if c[0] <= 3 else 1)
    for x, z in sorted(barrier - gaps):
        MS._at(s, "c_tn_tilt", x, z, YARD)
    MS._at(s, "c_tn_pavilion_down", 5, 17, YARD, 1)
    MS._at(s, "c_tn_pavilion_down", 17, 16, YARD, 2)
    for x, z in sorted(set(breach) | {(21, 19), (22, 18)}):                         # rubble in the breaches and the broken tower
        MS._at(s, "c_dam_rubble", x, z, h[(x, z)], M.hsh(name, "rb", x, z) % 4)
    for x, z in ((1, 19), (3, 19), (4, 19), (1, 11), (1, 9), (1, 12), (20, 18), (19, 17), (21, 16), (13, 18), (14, 18)):  # spilt inside
        if (x, z) not in s.taken:
            MS._at(s, "c_dam_rubble", x, z, h[(x, z)], M.hsh(name, "rs", x, z) % 4)
    for i, (x, z) in enumerate(((16, 5), (17, 9), (15, 13), (18, 11), (14, 15), (16, 8), (6, 9), (9, 14), (11, 10), (5, 5), (12, 15))):   # ash blown off the burnt wing
        MS._at(s, "c_bh_ash_" + "abcd"[i % 4], x, z, h[(x, z)], i % 4)
    for model, x, z, lv in (("c_hk_banner", 9, 19, TOWER + 2), ("c_hk_banner", 0, 18, TOWER + 1), ("c_brazier", 4, 9, YARD)):
        MS._at(s, model, x, z, lv)
    S.scatter_cover(s, grass_share=0.55, stone_share=0.10)
    m.finish((11, 12), arena_r=3, planting=False)

def build_belfry(name):
    """The Siege Belfry (owner picked 2026-12-22 over the motte and the beacon; layout A, the breach). A lord's army laid siege to the
    walled town over the fields and left: its great wheeled belfry still stands in the moat, docked against the town wall, its
    drawbridge down on the wall walk; beside it the wall lies breached, the rubble spilling over the moat. The siege camp fills the
    south: the trebuchet, the tents, the mantlets. Fight tiers: the camp (3), the moat (1), the breach (4-7) and the town (6), the
    belfry's floor and the wall walk (10), the belfry's top (14). Blockout: plain masses only."""
    m = S.Map(name, WX, "lavender_grove", "elite", "The Siege Belfry", "noon")
    s = m.s
    s.d = D
    s.exits = {"N1": M.side_cells(s, "N", 11), "S1": M.side_cells(s, "S", 11)}
    s.entries = {k: M.entry_cells(v, k[0]) for k, v in s.exits.items()}
    s.reserved = {c for k in s.exits for c in s.exits[k] + s.entries[k]}
    FIELD, MOAT, TOWN, FLOOR, WALL, TOWER, TOP, ROOF = 3, 0, 6, 10, 14, 18, 14, 23   # the belfry's top docks level with the wall walk
    wall = {(x, z) for x in range(WX) for z in (3, 4, 5)}
    breach = {(x, z): 7 for x in range(3, 8) for z in (3, 4, 5)}
    ramp = {(x, z): lv for x in range(2, 9) for z, lv in ((6, 7), (7, 6), (8, 6), (9, 5), (10, 5), (11, 4), (12, 4))}   # rubble over the moat
    towers = {(x, z) for x in (0, 1, 19, 20, 21, 22) for z in range(2, 7)}
    belfry = {(x, z) for x in range(9, 14) for z in range(7, 12)}
    sides = {(x, z) for x in (9, 13) for z in range(7, 12)}
    floor = {(x, z): (9 if z == 11 else FLOOR) for x in (10, 11, 12) for z in range(7, 12)}
    bridge = {(x, 6) for x in (10, 11, 12)}                          # the drawbridge down on the wall walk
    stair = {(x, z): lv for x in (10, 11, 12) for z, lv in ((12, 8), (13, 7), (14, 6), (15, 5), (16, 4))}   # up the belfry's back
    top = {(x, z) for x in (10, 11, 12) for z in (7, 8, 9)}
    moat = {(x, z) for x in range(WX) for z in (6, 7, 8, 9)}
    trebuchet = {(x, z) for x in range(16, 21) for z in range(13, 17)}
    tents = {(x, z) for x in range(1, 5) for z in range(15, 19)}
    mantlets = {(6, 13), (8, 14), (15, 11), (17, 11), (19, 11)}
    water = {c for c in moat if c not in ramp and c not in belfry}
    h, skin = {}, {}
    for x in range(WX):
        for z in range(D):
            c = (x, z)
            if c in ramp:
                lv, sk = ramp[c], Blocks.STONE
            elif c in breach:
                lv, sk = breach[c], Blocks.STONE
            elif c in towers:
                lv, sk = TOWER, Blocks.STONE
            elif c in sides:
                lv, sk = TOP, Blocks.WOOD
            elif c in floor:
                lv, sk = floor[c], Blocks.WOOD
            elif c in wall:
                lv, sk = WALL, Blocks.STONE
            elif c in stair:
                lv, sk = stair[c], Blocks.WOOD
            elif z < 3:
                lv, sk = TOWN, Blocks.STONE                                  # the town behind the wall
            elif c in moat:
                lv, sk = MOAT, Blocks.DRY
            else:
                lv, sk = FIELD, Blocks.GRASS
            h[c], skin[c] = lv, sk
    b = Blocks()
    for (x, z), t in h.items():
        for layer in range(t + 1):
            b.put(x, layer, z, Blocks.STONE if layer <= FIELD else Blocks.WOOD)
        b.put(x, t, z, skin[(x, z)])
    for x, z in top | bridge:                                         # the belfry's fighting top, its drawbridge out onto the wall
        b.put(x, TOP, z, Blocks.WOOD)
    for x, z in sides:                                                # the belfry's hide-clad upper storey and roof, over its top
        for layer in range(TOP + 1, ROOF):
            b.put(x, layer, z, Blocks.WOOD)
    for x in (9, 13):                                                 # the roof over the top, held on the sides (a model in detail)
        for z in range(7, 12):
            b.put(x, ROOF, z, Blocks.WOOD)
    for x, z in towers:                                               # crenels
        if (x + z) % 2 == 0:
            b.put(x, TOWER + 1, z, Blocks.STONE)
    for x, z in wall:
        if z == 5 and x % 2 == 0 and (x, z) not in breach and (x, z) not in towers and not 9 <= x <= 13:
            b.put(x, WALL + 1, z, Blocks.STONE)
    for x, z in sides:
        if (x + z) % 2 == 0:
            b.put(x, TOP + 1, z, Blocks.WOOD)
    s.use_blocks(b)
    s.h = b.ground()
    for c in s.h:
        s.surfaces[c] = {Blocks.GRASS: "grass", Blocks.DRY: "dry"}.get(skin.get(c), "stone")
    MS.solid(s, sorted(trebuchet | tents | mantlets))
    for c in sorted(water):
        MS.solid(s, [c])
        MS.S_hang(s, "c_pc_water1", *c)
    MS.S_hang(s, "c_lad_10_14", 11, 10, 0)                             # the ladder to the belfry's top
    s.ladders.append(((11, 10), (1000 + 11, 9)))
    s.taken.add((11, 10))
    s.road |= {(x, z) for x in (10, 11, 12) for z in (0, 1, 2)}
    # detail: coursed stone on the wall and towers, hides on the belfry, timber under its stair, the roof, the drawbridge, the wheels;
    # rubble in the breach; the camp
    stone = (wall | towers) - set(breach)
    fit_faces(s, b, stone, lambda x, z, lo, k: ("c_tg_slit%d" if k >= 5 and (x + z) % 4 == 0 else "c_tg_face%d") % k)
    fit_faces(s, b, sides, lambda x, z, lo, k: "c_sb_hide%d" % k)
    fit_faces(s, b, set(floor) | set(stair), lambda x, z, lo, k: "c_tn_brace%d" % k)
    for c in sorted(stair):
        MS._at(s, "c_tn_seat", c[0], c[1], h[c], 0)
    MS._at(s, "c_sb_roof", 11, 9, ROOF + 1)
    MS._at(s, "c_sb_bridge", 11, 6, WALL)
    for z in (8, 10):
        MS._at(s, "c_sb_wheel", 14, z, MOAT)
    for c in sorted(ramp) + sorted(breach):
        if M.hsh(name, "rb", *c) % 2 == 0:
            MS._at(s, "c_dam_rubble", c[0], c[1], h[c], M.hsh(name, "rr", *c) % 4)
    for x, z in ((15, 7), (17, 8), (19, 6), (21, 9)):
        MS._at(s, "c_sb_fascine", x, z, MOAT + 1, M.hsh(name, "fs", x, z) % 4)
    MS._at(s, "c_sb_trebuchet", 18, 14, FIELD)
    for x, z in sorted(mantlets):
        MS._at(s, "c_sb_mantlet", x, z, FIELD, 0)
    MS._at(s, "c_gq_tent", 2, 16, FIELD)
    for model, x, z, lv in (("c_vb_stack", 4, 18, FIELD), ("c_cart", 1, 19, FIELD), ("c_t_spit", 6, 17, FIELD), ("c_woodstack", 15, 18, FIELD),
                            ("c_f_crates", 21, 18, FIELD), ("c_brazier", 8, 12, FIELD), ("c_hk_banner", 1, 2, TOWER + 1), ("c_hk_banner", 21, 2, TOWER + 1)):
        MS._at(s, model, x, z, lv)
    S.scatter_cover(s, grass_share=0.20, stone_share=0.05)
    m.finish((11, 15), arena_r=3, planting=False)


def _room(name, kind, title, mood="noon"):
    m = S.Map(name, WX, "lavender_grove", kind, title, mood)
    s = m.s
    s.d = D
    s.exits = {"N1": M.side_cells(s, "N", 11), "S1": M.side_cells(s, "S", 11)}
    s.entries = {k: M.entry_cells(v, k[0]) for k, v in s.exits.items()}
    s.reserved = {c for k in s.exits for c in s.exits[k] + s.entries[k]}
    return m, s


def _raise(h, skin, extra=()):
    """Blocks from heights and skins (stone under the yard, timber above it), plus extra (x, layer, z, kind) blocks."""
    b = Blocks()
    for (x, z), t in h.items():
        for layer in range(t + 1):
            b.put(x, layer, z, Blocks.STONE if layer <= 3 else Blocks.WOOD)
        b.put(x, t, z, skin[(x, z)])
    for x, layer, z, kind in extra:
        b.put(x, layer, z, kind)
    return b


def _ladder(s, model, low, high_xz, yaw):
    MS.S_hang(s, model, low[0], low[1], yaw)
    s.ladders.append((low, (1000 + high_xz[0], high_xz[1])))
    s.taken.add(low)


def build_great_barn(name):
    """The Great Barn (owner picked 2026-12-22 over the staddle granary and the tithe court; layout B, barn and rick yard). The abbey's
    tithe barn, a tenth of every harvest in the fields stored under one roof: an aisled stone barn seventeen tiles long down the east
    side, its great porch opening on the rick yard, its gable ends towering; inside, the threshing floor between two hay lofts reached
    by ladders. The rick yard fills the west behind a low wall, the reeve's tally house in it; the track crosses the yard N1 to S1.
    Fight tiers: the yard (3), the yard wall (4), the threshing floor (3), the lofts (8). Blockout: plain masses; the roof is a model."""
    m, s = _room(name, "elite", "The Great Barn")
    YARD, LOFT, EAVE, GABLE = 3, 8, 10, 16
    X0, X1, Z0, Z1 = 15, 21, 2, 18                                    # the barn's walls
    porch = {(x, z) for x in (13, 14) for z in (9, 10, 11)}
    door = {(X0, z) for z in (9, 10, 11)}
    lofts = {(x, z) for x in range(X0 + 1, X1) for z in list(range(Z0 + 1, 7)) + list(range(14, Z1))}
    ricks = {(x, z) for cx, cz in ((3, 4), (7, 3), (3, 15), (8, 16), (5, 9)) for x in (cx, cx + 1) for z in (cz, cz + 1)} - {(5, 9), (6, 9), (5, 10), (6, 10)}
    tally = {(x, z) for x in (2, 3, 4) for z in (9, 10, 11)}
    h, skin = {}, {}
    for x in range(WX):
        for z in range(D):
            c = (x, z)
            wall = X0 <= x <= X1 and Z0 <= z <= Z1 and (x in (X0, X1) or z in (Z0, Z1))
            if wall and c not in door:
                lv, sk = EAVE, Blocks.STONE
            elif X0 <= x <= X1 and Z0 <= z <= Z1:
                lv, sk = YARD, Blocks.STONE                                     # the threshing floor
            elif (x == 0 or z in (0, 20)) and x < X0 - 1 and not 10 <= x <= 12:
                lv, sk = YARD + 1, Blocks.STONE                                 # the rick yard's wall
            elif x >= X0 - 1:
                lv, sk = YARD, Blocks.GRASS
            else:
                lv, sk = YARD, Blocks.DRY
            h[c], skin[c] = lv, sk
    extra = []
    for z in (Z0, Z1):                                                # the gable ends, stepped to the ridge
        for x in range(X0, X1 + 1):
            for layer in range(EAVE + 1, GABLE - abs(x - 18) * 2 + 1):
                extra.append((x, layer, z, Blocks.STONE))
    for x, z in porch:                                                # the porch: a two-storey stone hood over the door
        for layer in range(YARD + 5, EAVE + 2):
            extra.append((x, layer, z, Blocks.STONE))
    for x, z in porch:
        if z != 10:
            for layer in range(YARD + 1, YARD + 5):
                extra.append((x, layer, z, Blocks.STONE))
    for x, z in lofts:
        extra.append((x, LOFT, z, Blocks.WOOD))
    b = _raise(h, skin, extra)
    s.use_blocks(b)
    s.h = b.ground()
    for c in s.h:
        s.surfaces[c] = {Blocks.GRASS: "grass", Blocks.DRY: "dry"}.get(skin.get(c), "stone")
    MS.solid(s, sorted(ricks | tally | {(13, 9), (14, 9), (13, 11), (14, 11)}))
    _ladder(s, "c_lad_3_8", (18, 7), (18, 6), 0)
    _ladder(s, "c_lad_3_8", (18, 13), (18, 14), 2)
    s.road |= {(x, z) for x in (10, 11, 12) for z in range(D)}
    m.finish((10, 10), arena_r=3, planting=False)


def build_split_keep(name):
    """The Keep That Fell (owner picked 2026-12-22 over the fallen tower and the shell keep; layout C, through the split; "push it more,
    the concept is there"). The lord's stone keep on its motte was split in two when its middle fell; the halves still stand, the west one
    to 24, the east one lower and more broken, their floors open to the sky on the gap side. The road comes off the high wooded bank (12)
    over a causeway onto the motte (10), through the gap, over the fallen middle's rubble and down a broad stair across the moat into the
    bailey (4). The motte is one steep revetted mound in a wet moat; the bailey has its palisade and a gatehouse on S1.
    Fight tiers: the bailey (4), the stair (5-9), the motte and the keep's ground floors (10), their upper floors (14), the bank (12)."""
    m, s = _room(name, "miniboss", "The Keep That Fell", "dusk")
    BAIL, MOAT, MOTTE, BANK, UPPER = 4, 1, 10, 12, 14
    cx, cz = 11, 8
    stair = {(x, z): MOTTE - (z - 13) for x in (10, 11, 12) for z in range(14, 20)}           # 9 at z14 down to 4 at z19
    causeway = {(x, z): BANK - 1 for x in (10, 11, 12) for z in (3,)}
    west = {(x, z) for x in range(5, 10) for z in range(4, 12)}
    east = {(x, z) for x in range(13, 18) for z in range(4, 12)}
    walls = {}
    for x in range(5, 10):                                   # west half: tall outer corner, broken down toward the gap
        walls[(x, 4)] = 24 - (x - 5) * 2
        walls[(x, 11)] = 22 - (x - 5) * 3
    for z in range(4, 12):
        walls[(5, z)] = 24 if z <= 7 else 22 if z <= 9 else 20
    for x in range(13, 18):                                  # east half: lower, its north wall mostly gone
        walls[(x, 4)] = 12 + (x - 13)
        walls[(x, 11)] = 13 + (x - 13) * 2
    for z in range(4, 12):
        walls[(17, z)] = 16 if z <= 6 else 21 if z <= 9 else 19
    uppers = {(x, z) for x in (6, 7, 8) for z in (5, 6, 7)} | {(x, z) for x in (14, 15, 16) for z in (8, 9, 10)}
    rubble = {(9, 12): 12, (8, 12): 11, (13, 12): 12, (14, 12): 11, (9, 13): 11, (13, 13): 11, (14, 13): 10, (8, 13): 10}   # the fallen middle
    gate = {(x, z) for x in (8, 9, 13, 14) for z in (19, 20)}
    huts = {(x, z) for x in (2, 3, 4) for z in (16, 17, 18)} | {(x, z) for x in (17, 18, 19) for z in (17, 18)}
    h, skin, water = {}, {}, set()
    for x in range(WX):
        for z in range(D):
            c = (x, z)
            r = math.hypot(x - cx, (z - cz) * 1.1) + 0.8 * nz(name, "r", x, z)
            if c in stair:
                lv, sk = stair[c], Blocks.STONE
            elif c in causeway:
                lv, sk = causeway[c], Blocks.DRY
            elif c in walls:
                lv, sk = walls[c], Blocks.STONE
            elif c in rubble:
                lv, sk = rubble[c], Blocks.STONE
            elif z <= 2 or (z == 3 and not 9 <= x <= 13 and nz(name, "bk", x, z) > 0):
                lv, sk = BANK, Blocks.GRASS                                      # the wooded bank at the back
            elif c in west or c in east or r <= 7.2:
                lv, sk = MOTTE, (Blocks.STONE if c in west or c in east else Blocks.DRY if 10 <= x <= 12 else Blocks.GRASS)
            elif r <= 9.6 and z <= 18:
                lv, sk = MOAT, Blocks.DRY
                water.add(c)
            elif z >= 13 and (z == 20 or x in (0, 22)) and c not in gate and not 10 <= x <= 12:
                lv, sk = BAIL + 3, Blocks.WOOD                                   # the palisade
            else:
                lv, sk = BAIL + (1 if z < 13 else 0), Blocks.GRASS                # the bailey; the meadow banks round the moat
            h[c], skin[c] = lv, sk
    for c in gate:
        h[c], skin[c] = 11, Blocks.STONE                                          # the gatehouse's two towers on S1
    extra = [(x, UPPER, z, Blocks.WOOD) for x, z in uppers]
    b = _raise(h, skin, extra)
    for x, z in gate:                                                             # crenels
        if (x + z) % 2 == 0:
            b.put(x, 12, z, Blocks.STONE)
    for (x, z), t in walls.items():                                               # ragged wall tops
        if (x * 3 + z) % 4 == 0:
            b.put(x, t + 1, z, Blocks.STONE)
    s.use_blocks(b)
    s.h = b.ground()
    for c in s.h:
        s.surfaces[c] = {Blocks.GRASS: "grass", Blocks.DRY: "dry"}.get(skin.get(c), "stone")
    MS.solid(s, sorted(huts | water))
    for c in sorted(water):
        MS.S_hang(s, "c_pc_water1", *c)
    _ladder(s, "c_lad_10_14", (7, 8), (7, 7), 0)
    _ladder(s, "c_lad_10_14", (15, 7), (15, 8), 2)
    s.road |= set(stair) | set(causeway) | {(x, z) for x in (10, 11, 12) for z in list(range(0, 3)) + list(range(4, 14)) + [20]}
    # detail: coursed stone on the keep, the stair, the rubble and the gatehouse; broken, overgrown tops and moss down the walls; the
    # charred joists of the upper floors where they broke at the gap; the fallen middle's rubble; the bailey's stakes, huts and camp;
    # trees on the wooded bank, willows by the moat
    stone = {c for c in h if skin[c] == Blocks.STONE and h[c] > BAIL}
    fit_faces(s, b, stone, lambda x, z, lo, k: ("c_tg_slit%d" if k >= 5 and (x + z) % 3 == 0 else "c_tg_face%d") % k, top=28)
    tops = set(walls) | set(gate)
    for c in sorted(tops):
        MS._at(s, "c_ab_cap%d" % (M.hsh(name, "cap", *c) % 4), c[0], c[1], h[c] + 1, M.hsh(name, "cy", *c) % 4)
        for (dx, dz), yaw in (((0, -1), 0), ((-1, 0), 3), ((0, 1), 2), ((1, 0), 1)):
            n = (c[0] + dx, c[1] + dz)
            if h.get(n, 99) < h[c] - 4 and M.hsh(name, "wm", c[0], c[1], yaw) % 3 == 0:
                MS._at(s, "c_wf_wallmoss", c[0], c[1], h[c] + 1, yaw)
    for z in (5, 6, 7):
        MS._at(s, "c_hk_joists", 9, z, UPPER, 3)                                     # the west floor broken off at the gap
    for z in (8, 9, 10):
        MS._at(s, "c_hk_joists", 13, z, UPPER, 1)                                    # the east floor
    for c in sorted(rubble) + [(10, 12), (12, 13), (9, 5), (13, 6)]:
        MS._at(s, "c_dam_rubble", c[0], c[1], h[c], M.hsh(name, "rb", *c) % 4)
    for c, yaw in (((11, 9), 0), ((7, 11), 1)):
        MS._at(s, "c_ab_beam", c[0], c[1], h[c], yaw)
    pal = sorted(c for c in h if skin[c] == Blocks.WOOD)
    for x, z in pal:
        MS._at(s, "c_cw_stakes", x, z, BAIL, 1 if x in (0, 22) else 0)
    for model, c, yaw in (("c_f_sacks", (3, 17), 0), ("c_f_crates", (2, 16), 1), ("c_f_casks", (4, 18), 0), ("c_gq_cart", (18, 17), 1),
                          ("c_f_crates", (19, 18), 0), ("c_f_rack", (17, 18), 2)):
        MS._at(s, model, c[0], c[1], BAIL, yaw)                                      # the garrison's stores, low, out of the keep's way
    for model, c, yaw in (("c_brazier", (7, 17), 0), ("c_f_crates", (14, 18), 0), ("c_f_casks", (15, 16), 1), ("c_gq_cart", (6, 15), 1),
                          ("c_hk_banner", (8, 19), 0), ("c_hk_banner", (14, 19), 0)):
        if c not in s.taken:
            MS._at(s, model, c[0], c[1], h[c] + (1 if model == "c_hk_banner" else 0), yaw)
            if model != "c_hk_banner":
                MS.solid(s, [c])
    for c in sorted(c for c in h if skin[c] == Blocks.GRASS and h[c] == BANK and not 9 <= c[0] <= 13):
        if M.hsh(name, "bk", *c) % 4 == 0:
            MS._at(s, ("c_tree_broad", "c_tree_tall", "c_tree_young")[M.hsh(name, "bt", *c) % 3], c[0], c[1], BANK, M.hsh(name, "by", *c) % 4)
            MS.solid(s, [c])
    for c in sorted(c for c in h if h[c] == BAIL + 1 and any((c[0] + dx, c[1] + dz) in water for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1))))[::5]:
        MS._at(s, "c_tree_willow", c[0], c[1], h[c], M.hsh(name, "wy", *c) % 4)
        MS.solid(s, [c])
    S.scatter_cover(s, grass_share=0.4, stone_share=0.06)
    m.finish((11, 8), arena_r=2, planting=False)


def build_abbey(name):
    """The Ruined Abbey (owner, 2026-12-22, after the gallows failed: references were voxel ruined-abbey dioramas; "needs more").
    The fields' abbey, burnt out and roofless, raised on its undercroft above the yard: the church fills the room east to west, the nave
    the arena (6), up broad stairs from both gates. The tall north wall (20) stands with its gallery behind (10, up a stair at the west
    end); one rib of the fallen vault still spans the nave from the gallery to a broken pier (10), a bridge over the arena; the south
    wall has fallen outward and its rubble spills down the undercroft's face into the yard, so the camera sees in; the crossing tower
    at the east end stands to 30, split open toward the nave, its floor at 14 by ladder from the gallery. North of the church the
    cloister, its walk roofs level with the nave round a sunken garth, and the graveyard terrace; a precinct wall closes the room.
    Fight tiers: the yard and the garth (3), the graveyard (4), the nave and the cloister roofs (6), the gallery and the rib (10), the
    tower floor (14)."""
    m, s = _room(name, "elite", "The Ruined Abbey")
    YARD, GRAVE, NAVE, GALL, TOWER_FL, NWALL, TOWER, PREC = 3, 4, 6, 10, 14, 20, 30, 7
    h, skin = {}, {}
    for x in range(WX):
        for z in range(D):
            lv, sk = YARD, Blocks.GRASS
            if (x in (0, 22) or z in (0, 20)) and not 10 <= x <= 12:
                lv, sk = PREC, Blocks.STONE                                           # the precinct wall
            elif 10 <= x <= 12 and z in (0, 20):
                lv, sk = YARD, Blocks.ROAD
            h[(x, z)], skin[(x, z)] = lv, sk

    def put(cells, lv, sk=Blocks.STONE):
        for c in cells:
            h[c], skin[c] = lv, sk

    put({(x, z) for x in range(2, 22) for z in range(6, 15)}, NAVE)                    # the undercroft platform; the nave's floor
    put({(x, z) for x in (10, 11, 12) for z in (3, 4, 5)}, 0)
    for z, lv in ((3, 4), (4, 5), (5, 6)):
        put({(x, z) for x in (10, 11, 12)}, lv)                                        # the north stair
    for z, lv in ((15, 5), (16, 4)):
        put({(x, z) for x in (9, 10, 11, 12, 13)}, lv)                                  # the broad south stair
    for x in range(2, 18):
        h[(x, 7)] = 16 if x % 4 == 0 else NWALL                                       # the north wall, window gaps
    put({(x, 7) for x in (10, 11, 12)}, NAVE)                                           # the north door
    sw = [10, 12, 8, 7, 11, 9, 7, 0, 0, 0, 0, 0, 10, 13, 9, 12]                         # the south wall, fallen; opening x 9-13
    for x in range(2, 18):
        if sw[x - 2]:
            h[(x, 13)] = sw[x - 2]
    for x in (4, 6, 8, 15, 17):
        h[(x, 12)] = 16                                                               # the south arcade's piers
    h[(14, 12)] = GALL                                                                # the broken pier the rib lands on
    for z, lv in ((8, 18), (9, 12), (10, 9), (11, 13), (12, 18)):
        h[(2, z)] = lv                                                                # the west front, gaping
    put({(x, 8) for x in range(7, 19)}, GALL)                                           # the north aisle gallery
    for k, x in enumerate(range(3, 7)):
        h[(x, 8)] = NAVE + 1 + k                                                      # its stair, 7 up to 10
    put({(x, 8) for x in (10, 11, 12)}, NAVE)                                           # the door passage under the gallery
    rubble = {}
    for x in list(range(2, 9)) + list(range(14, 18)):                                 # the fallen wall spills down the undercroft
        for z, lv in ((14, 6 if x % 3 else 7), (15, 5), (16, 4 if x % 2 else 5), (17, 3 if x % 3 else 4)):
            rubble[(x, z)] = lv
    for c, lv in rubble.items():
        h[c], skin[c] = lv, Blocks.STONE
    put({(x, z) for x in range(18, 22) for z in range(6, 15)}, TOWER)                  # the crossing tower
    put({(x, z) for x in (19, 20) for z in range(7, 14)}, NAVE)                        # its floor
    for z in range(9, 13):
        h[(18, z)] = NAVE                                                             # split open to the nave
    for z, lv in ((9, 22), (10, 16), (11, 19), (12, 25)):
        h[(21, z)] = lv                                                               # its far wall broken too
    cloister = {(x, z) for x in range(2, 9) for z in range(1, 6)}
    garth = {(x, z) for x in range(4, 7) for z in range(2, 5)}
    put(cloister - garth, NAVE)                                                        # the cloister walk roofs
    for x, z in cloister - garth:
        if (x in (2, 8) or z == 1) and (x + z) % 2 == 0:
            h[(x, z)] = NAVE + 3                                                      # their parapet stubs
    put({(x, z) for x in range(14, 22) for z in range(1, 6)}, GRAVE, Blocks.GRASS)      # the graveyard terrace
    for z in (1, 2, 3, 4, 5):
        h[(13, z)] = GRAVE                                                            # its edge, open to the north path
    tombs = {(x, z) for x in (15, 17, 19) for z in (2, 4)}
    gates = {(x, z) for x in (8, 9, 13, 14) for z in (19, 20)}
    put(gates, 10)
    extra = [(x, TOWER_FL, z, Blocks.WOOD) for x in (19, 20) for z in (9, 10, 11)]
    extra += [(x, GALL, z, Blocks.STONE) for x in (13, 14) for z in (9, 10, 11)]       # the vault rib across the nave
    extra += [(x, GALL, 8, Blocks.STONE) for x in (10, 11, 12)]                       # the gallery over the door passage
    for x, z in gates:
        if (x + z) % 2:
            extra.append((x, 11, z, Blocks.STONE))
    for x in range(18, 22):
        if x % 2:
            extra.append((x, TOWER + 1, 6, Blocks.STONE))
    b = _raise(h, skin, extra)
    s.use_blocks(b)
    s.h = b.ground()
    for c in s.h:
        s.surfaces[c] = {Blocks.GRASS: "grass", Blocks.DRY: "dry", Blocks.ROAD: "dry"}.get(skin.get(c), "stone")
    MS.solid(s, sorted(tombs))
    _ladder(s, "c_lad_10_14", (19, 8), (19, 9), 0)
    s.road |= {c for c, k in skin.items() if k == Blocks.ROAD}
    # detail: coursed stone on every wall, tall pointed windows in the church walls, the vault rib, broken arches on the piers, charred
    # beams and rubble in the nave and down the fallen wall, graves, trees grown up in the yards since the fire
    church = {(x, 7) for x in range(2, 18)} | {(x, 13) for x in range(2, 18)} | {(2, z) for z in range(8, 13)}
    stone = {c for c in h if skin[c] == Blocks.STONE and h[c] > YARD} - set(rubble)
    win = lambda x, z, lo, k: "c_ab_win%d" % k if k >= 5 and lo <= NAVE + 2 and x % 4 != 0 and (x, z) in church else None
    fit_faces(s, b, church, lambda x, z, lo, k: win(x, z, lo, k) or ("c_tg_face%d" % k), top=32)
    fit_faces(s, b, stone - church, lambda x, z, lo, k: ("c_tg_slit%d" if k >= 5 and (x + z) % 4 == 0 else "c_tg_face%d") % k, top=32)
    MS._at(s, "c_ab_rib", 13, 10, NAVE, 0)
    for x in (4, 6, 8, 15, 17):
        MS._at(s, "c_ab_springer", x, 12, 16, 0)
    for c, yaw in (((6, 10), 0), ((8, 11), 1), ((4, 9), 3)):
        MS._at(s, "c_ab_beam", c[0], c[1], NAVE, yaw)
        MS.solid(s, [c])
    for c in sorted(rubble) + [(3, 12), (7, 11), (15, 9), (20, 12)]:
        if c not in s.taken:
            MS._at(s, "c_dam_rubble", c[0], c[1], h[c], M.hsh(name, "rb", *c) % 4)
    for k, c in enumerate(((9, 10), (12, 9), (5, 11), (14, 11), (19, 10), (8, 9))):
        if c not in s.taken:
            MS._at(s, "c_bh_ash_" + "abcd"[k % 4], c[0], c[1], h[c], k % 4)
    for c in sorted(tombs):
        MS._at(s, "c_grave", c[0], c[1], GRAVE, 2)
    MS._at(s, "c_rh_greatbell", 16, 10, NAVE, 0)                                     # the tower's bell where it fell into the nave
    MS.solid(s, [(16, 10), (16, 9)])
    tops = {c for c in h if skin[c] == Blocks.STONE and h[c] >= PREC and not (c[1] == 8 and c[0] <= 18) and c not in gates}
    for c in sorted(tops):                                                           # broken, overgrown wall tops
        MS._at(s, "c_ab_cap%d" % (M.hsh(name, "cap", *c) % 4), c[0], c[1], h[c] + 1, M.hsh(name, "cy", *c) % 4)
    for c in sorted(church | {c for c in tops if c[0] >= 18 and 6 <= c[1] <= 14}):  # moss and ivy run down the walls
        for (dx, dz), yaw in (((0, -1), 0), ((-1, 0), 3), ((0, 1), 2), ((1, 0), 1)):
            n = (c[0] + dx, c[1] + dz)
            if h.get(n, 99) < h[c] - 3 and M.hsh(name, "wm", c[0], c[1], yaw) % 3 == 0:
                MS._at(s, "c_wf_wallmoss", c[0], c[1], h[c] + 1, yaw)
    trees = [((3, 17), "c_tree_broad"), ((6, 18), "c_tree_tall"), ((19, 17), "c_tree_broad"), ((16, 18), "c_tree_young"),
             ((5, 3), "c_tree_young"), ((20, 2), "c_tree_tall"), ((21, 18), "c_tree_young"), ((1, 9), "c_tree_young")]
    for c, model in trees:
        if c not in s.taken:
            MS._at(s, model, c[0], c[1], h[c], M.hsh(name, "tr", *c) % 4)
            MS.solid(s, [c])
    S.scatter_cover(s, grass_share=0.45, stone_share=0.08)
    m.finish((11, 10), arena_r=2, planting=False)

if __name__ == "__main__":
    if sys.argv[1:] == ["--hk-js"]:
        hk_js()
        sys.exit()
    for n in (sys.argv[1:] or sorted(PLANS)):
        make(n)
