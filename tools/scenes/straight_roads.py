"""The straight road squares, remade by hand: built as showcase/<modifier>_<region>_<n>, written to their game slots
path/<region>/straight_<modifier>_<n>.tscn (tools/scenes/showcase_slots.json).

One landform per scene, each merging three hand-made references (Pinterest, 2026-12-06; pool 'roadpool' in the built-in browser,
picks in the session notes, straight_road_picks.md). A straight road runs north to south, its exits at x 9-11; it stays narrow.
Technique as hill_mouths.py: blocks, broad terraces, merge() against lone pillars, soften() outlines, build() lays and plants.
Run: python tools/scenes/straight_roads.py [name ...]
"""
import math
import re
import os
import sys
import types

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import mountain_scenes as MS
import hill_mouths as HM
from hill_mouths import trail, grow, soften, merge, q, build
from mountain_scenes import S, M, Blocks, _vn

W = 21
PLANS = {}


def plan(modifier, region, n, title):
    def wrap(f):
        PLANS["%s_%s_%d" % (modifier, region, n)] = (f, title, modifier, region)
        return f
    return wrap


def new_plan(g):
    H = HM.new_plan()
    H.g = g
    H.ats = []
    H.block = []
    H.hangs = []
    return H


# owner 2027-01-01: "I don't like compositions with too much water or unnavigable landscape". For these roads only the low water
# inside keep(x, z) stays; the rest of the lake bed becomes ground a level above the water, and what stood in it stands on it.
DRAIN = {
    "turn_bridge_river_valley_1": lambda x, z: z <= 7,                 # the Great Isle: only the north arm of the moat
    "t_river_valley_2": lambda x, z: x <= 4,                           # the Wrecked Longship: a channel under the falls
    "cross_river_valley_2": lambda x, z: z >= 18 or (13 <= x <= 18 and 3 <= z <= 7),   # the Lock Basin: a small basin, the tail race
    "turn_bridge_river_valley_2": lambda x, z: 10 <= x <= 14,          # the Long Span: a river five wide under the bridge
    "end_river_valley_1": lambda x, z: 11 <= z <= 14,                  # the Washed-Out Bridge
    "end_river_valley_2": lambda x, z: z >= 16,                        # the Reed Lake: a mere, not a lake
    "bridge_lavender_grove_2": lambda x, z: z >= 12 and 8 <= x <= 17,  # the Gardener's Crossing: the one pond
    "turn_stair_deep_forest_1": lambda x, z: x >= 12,                  # the Falls Cleft: the fall and its plunge pool
    "bridge_river_valley_3": lambda x, z: z <= 14,                     # the Roofed Falls
    "bridge_deep_forest_1": lambda x, z: z <= 8,                       # the Fallen Giant
    "bridge_river_valley_2": lambda x, z: z <= 8,                      # the Mended Span
    "stair_river_valley_2": lambda x, z: x <= 5,                       # the Falls Stair
    "stair_river_valley_1": lambda x, z: x <= 4 or x >= 18,            # the Chapel Rock
    "end_river_valley_3": lambda x, z: z >= 17,                        # the Crag Island: the south arm of the moat
    "turn_river_valley_1": lambda x, z: z >= 18,                       # the Boatyard: a river three wide
    "turn_stair_lavender_grove_3": lambda x, z: abs(x - 0.9 * z - 1) <= 1.6,   # the Spring Cascade: a narrow run of falls
    "straight_river_valley_3": lambda x, z: x <= 3 or (x >= 12 and z <= 10),   # the Log Jam
    "cross_lavender_grove_2": lambda x, z: x >= 13 and z >= 12,        # the Limestone Gorge: the plunge pool
    "turn_bridge_deep_forest_2": lambda x, z: z >= 14,                 # the Linked Crags: the tarn's south end
    "turn_stair_cliff_terraces_2": lambda x, z: x + z >= 22,           # the Split Canyon: water only in the lower canyon
    "stair_river_valley_3": lambda x, z: 17 <= x + z <= 21 or (z >= 17 and x <= 3),   # the Weir Steps
    "bridge_village_basin_1": lambda x, z: x >= 17,                    # the Street Bridge: the east river only
    "bridge_village_basin_2": lambda x, z: x >= 13 and z >= 13,        # the Chapel Bridge: the south-east arm
    "bridge_village_basin_3": lambda x, z: x >= 13 and z >= 9,         # the Little Canals: the east canal
}


def drain(H, keep):
    """Drop the water outside keep(x, z): the bed becomes grass one level up, falls, lilies and boats on it go, pieces on it
    stand on the new ground."""
    lv_of = lambda model: int(re.search(r"(\d+)$", model).group(1))
    if not H.water:
        return
    gone = {}
    kept = []
    for cells, model in H.water:
        gone.update({c: lv_of(model) for c in cells if not keep(*c)})
        cells = [c for c in cells if keep(*c)]
        if cells:
            kept.append((cells, model))
    H.water = kept
    for c, lv in gone.items():
        H.h[c] = max(H.h.get(c, lv), lv + 1)
        if H.skin.get(c) == Blocks.STONE:
            del H.skin[c]
    drop = ("c_boat", "c_vb_lily", "c_lv_fall", "c_ferry", "c_sh_pile", "reeds")
    H.fixed = [(m, x, z, max(lv, H.h[(x, z)]) if (x, z) in gone else lv, y) + tuple(r)
               for m, x, z, lv, y, *r in H.fixed if not ((x, z) in gone and m.startswith(drop))]
    H.props = [p for p in H.props if not ((p[1], p[2]) in gone and p[0].startswith(drop))]
    if hasattr(H, "reeds"):
        H.reeds = [c for c in H.reeds if c not in gone]


def make(name):
    f, title, modifier, region = PLANS[name]
    m = S.Map(name, W, region, "path", title, "noon")
    s = m.s
    s.d = W
    shape = modifier if modifier in ("t", "cross", "end") else "turn" if modifier.startswith("turn") else "straight"   # turn, turn_stair, turn_bridge                              # "turn": the plain bend, north to east
    s.kind, s.shape, s.modifier = "path", shape, "none" if modifier in ("t", "cross", "end") else modifier
    s.exits, s.entries = {}, {}
    for side in M.PATH_SHAPES[shape]:
        strip = M.side_cells(s, side, W // 2)
        s.exits[side + "0"] = strip
        s.entries[side + "0"] = M.entry_cells(strip, side)
    s.reserved = set()
    for key in s.exits:
        s.reserved |= set(s.exits[key]) | set(s.entries[key])
    H = f(s, name)
    if region == "village_basin":                                    # owner 2027-01-01: a country at war; no fairs
        import kinds_common
        WAR_SWAP = {"c_vb_maypole": "c_lv_watchtower", "c_vb_pavred": "c_gs_tent", "c_vb_pavblue": "c_gs_tent", "c_vb_pavgold": "c_gs_tent",
                    "c_lv_pavilion": "c_gs_tent", "c_vb_stage": "c_gs_weaponrack"}
        H.fixed = [(WAR_SWAP.get(m, m),) + tuple(rest) for m, *rest in H.fixed if m != "c_vb_bunting"]
        H.props = [p for p in H.props if p[0] != "c_vb_bunting"]
        kinds_common.war_town(H, name)
    if name in DRAIN:
        drain(H, DRAIN[name])
    if region in ("river_valley", "deep_forest", "cliff_terraces", "lavender_grove"):   # the war along the roads (owner 2027-01-01)
        import kinds_common
        kinds_common.war_road(H, name, s.reserved)
    H.props = [p for p in H.props if keep_at_edge(name, p)]
    climb(H)
    pads(H)
    if getattr(H, "drape", False):                                                  # after the flights are cut: final heights
        drape(H, name)
    bare_faces(H.h, H.skin, H.way, earth=getattr(H, "earth", ()))                    # H.earth: tiles whose top a plan chose
    build(m, s, name, H)
    s.props = [p for p in s.props if not (p[1] in getattr(H, "planks", ()) and "c_wf_ferns" in p[0])]   # H.planks: bare decks
    s.bare |= {(x + 1000, z) for x, z in getattr(H, "model_floor", ())}        # decks a model draws: their blocks are not
    for model, x, z, lv, yaw in getattr(H, "fixed", []):                  # pieces that must face one way (roots over the lane)
        MS._at(s, model, x, z, lv, yaw)
    for model, x, z, yaw in getattr(H, "hangs", []):                      # structures whose zero is the plane of level 1
        MS.S_hang(s, model, x, z, yaw)
    MS.solid(s, [c for c in getattr(H, "block", []) if c in s.h])
    MS.solid(s, getattr(H, "deck_block", []))
    for low, high, *deck in getattr(H, "ladders", []):                   # ladders up the faces too tall for a flight, or onto a deck
        model = "c_lad_%d_%d" % (s.h[low], deck[0] if deck else s.h[high])
        assert os.path.exists(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../art/kit/props/map/%s.gltf" % model)), "no ladder model " + model
        yaw = {(0, -1): 0, (-1, 0): 1, (0, 1): 2, (1, 0): 3}[(high[0] - low[0], high[1] - low[1])]
        MS.S_hang(s, model, *low, yaw)
        s.ladders.append((low, (high[0] + 1000, high[1]) if deck else high))
        s.taken.add(low)
    for low, high in getattr(H, "inner_ladders", []):                    # ladders drawn inside a model: low ground to the deck on `high`
        s.ladders.append((low, (high[0] + 1000, high[1])))
        s.taken.add(low)
    for c in getattr(H, "reeds", []):
        if c in s.h and c not in s.taken and c not in s.road:
            m.put("reeds_01", *c)
    S.scatter_cover(s, grass_share=0.18, stone_share=0.04)                         # flowers, tufts and pebbles on the free ground
    m.finish(s.arena_c, arena_r=3, planting=False)


def stair(H, *pts):
    """A flight between two terraces, walked at jump 1: from a cell on the lower terrace, through the corner points, to a cell on the
    upper one. Laid in make() once the plan's ground is final, so its levels come from the real ground at both ends."""
    H.stairs = getattr(H, "stairs", []) + [pts]


def climb(H):
    """Owner, 2026-12-06: "what about the navigation?" Terraces and landmarks that look standable get a stone flight up, a level a tile
    (as the quarry's haul road), cut into the terrace; the faces beside it are dressed in stone so no dirt shows."""
    for pts in getattr(H, "stairs", []):
        cells = list(lane(list(pts), [0] * (len(pts) - 1)))
        lo, hi = H.h[cells[0]], H.h[cells[-1]]
        n = len(cells) - 1
        assert n >= abs(hi - lo), "stair %s: %d tiles for %d levels" % (pts, n, abs(hi - lo))
        step = 1 if hi > lo else -1
        for i, c in enumerate(cells[1:-1], 1):
            H.h[c] = lo + step * min(i, max(abs(hi - lo) - 1, 0))
        for c in cells:
            H.way.add(c)
            H.skin[c] = Blocks.STONE
        for c in cells[1:-1]:
            for nb in ((c[0] + 1, c[1]), (c[0] - 1, c[1]), (c[0], c[1] + 1), (c[0], c[1] - 1)):
                if nb in H.h and nb not in H.way and H.h[nb] > H.h[c]:
                    H.skin[nb] = Blocks.STONE
        drop = set(cells)
        H.props = [p for p in H.props if (p[1], p[2]) not in drop]
        H.ats = [p for p in H.ats if (p[1], p[2]) not in drop]
        H.block = [c for c in H.block if c not in drop]
    for pair in getattr(H, "ladders", []) + getattr(H, "landings", []):    # a ladder's foot and head, a bridge's ends: kept clear
        H.props = [p for p in H.props if (p[1], p[2]) not in pair]
        H.block = [c for c in H.block if c not in pair]


def ladder(H, low, high, deck=None):
    """A ladder from `low` up the face to the neighbouring `high` tile (kit ladders climb 4 to 6 levels); `deck`: the level of a deck
    on `high` the ladder climbs to instead of its ground."""
    H.ladders = getattr(H, "ladders", []) + [(low, high) + ((deck,) if deck else ())]


HOUSES = {"c_house_cot", "c_house_low", "c_house_tall", "c_house_shop", "c_house_back", "c_wm_granary"}


def pads(H):
    """A house stands on one level: its 3 x 3 plot is levelled to the ground at its middle, so no corner floats or sinks."""
    for model, x, z, yaw in H.props:
        if model in HOUSES:
            lv = H.h[(x, z)]
            for c in ((x + dx, z + dz) for dx in (-1, 0, 1) for dz in (-1, 0, 1)):
                if c in H.h and c not in H.way:
                    H.h[c] = lv
                    H.skin[c] = H.skin.get((x, z), Blocks.GRASS)


TREE_MODELS = {"c_tree_broad", "c_tree_young", "c_tree_tall", "cliff_pine", "c_tree_willow", "c_tree_dead"}


def keep_at_edge(name, prop):
    """Owner, 2026-12-06: scenes looked built from one view; trees along the map's rim wall the scene off from the other three
    camera turns. On the two outer rings keep one tree in four, and only the small kinds."""
    model, x, z = prop[0], prop[1], prop[2]
    if model not in TREE_MODELS or 2 <= x <= W - 3 and 2 <= z <= W - 3:
        return True
    return model in ("cliff_pine", "c_tree_young", "c_tree_dead") and M.hsh(name, "rim", x, z) % 4 == 0


def bare_faces(h, skin, floor, drop=3, earth=()):
    """Stone where the ground falls `drop` or more beside it; grass elsewhere. The game paints a column's whole side with its top
    block's side tile, and grass draws dark dirt: any face that shows must be topped with stone."""
    for (x, z), lv in h.items():
        if (x, z) not in floor and (x, z) not in earth and any(h.get(n, lv) <= lv - drop for n in ((x + 1, z), (x - 1, z), (x, z + 1), (x, z - 1))):
            skin[(x, z)] = Blocks.STONE
        skin.setdefault((x, z), Blocks.GRASS)


# ------------------------------------------------------------------------------------------------------------------- road tools
# Owner, 2026-12-06: a straight square fixes only its exits; the road inside wanders, and every scene tells who passed and what
# happened, round one landmark, never symmetric.


def lane(pts, levels):
    """The road as {cell: level} through `pts`, one tile wide, corners squared; levels[i] is the leg from pts[i] to pts[i+1].
    Neighbouring legs differ by one level at most, so the road is always walked."""
    out = {}
    last = None
    for i, ((ax, az), (bx, bz)) in enumerate(zip(pts, pts[1:])):
        n = max(abs(bx - ax), abs(bz - az), 1)
        for j in range(n + 1):
            c = (round(ax + (bx - ax) * j / n), round(az + (bz - az) * j / n))
            if last and c[0] != last[0] and c[1] != last[1]:
                out.setdefault((c[0], last[1]), levels[i])
            out.setdefault(c, levels[i])
            last = c
    return out


def verge(road, s, r=1, skip=()):
    """The road and a verge `r` wide, each verge cell at its nearest road cell's level; the exit strips at the road's end levels."""
    h = dict(road)
    for c in sorted(grow(road, r)):
        if c not in h and c not in skip:
            near = min(road, key=lambda rc: (abs(rc[0] - c[0]) + abs(rc[1] - c[1]), rc))
            h[c] = road[near]
    for c in s.reserved:
        h[c] = road[min(road, key=lambda rc: (abs(rc[0] - c[0]) + abs(rc[1] - c[1]), rc))]
    return h


def blob(name, salt, cx, cz, rx, rz, j=0.35):
    """A rough ellipse: its rim bitten and bulged by smooth noise."""
    return {(x, z) for x in range(W) for z in range(W)
            if ((x - cx) / rx) ** 2 + ((z - cz) / rz) ** 2 < 1 + j * (_vn(name, salt, x, z, 3, 3) - 0.5)}


def block_rect(H, x0, z0, x1, z1):
    H.block += [(x, z) for x in range(x0, x1 + 1) for z in range(z0, z1 + 1)]


def mirror(H):
    """The plan flipped east for west (x -> 20 - x), so two scenes of a set never share a side; yaws 1 and 3 swap."""
    f = lambda c: (W - 1 - c[0], c[1])
    yw = lambda y: (4 - y) % 4
    H.h = {f(c): v for c, v in H.h.items()}
    H.skin = {f(c): v for c, v in H.skin.items()}
    H.way = {f(c) for c in H.way}
    H.water = [(sorted(f(c) for c in cells), model) for cells, model in H.water]
    H.cubes = [(W - 1 - x, layer, z, k) for x, layer, z, k in H.cubes]
    H.props = [(m, W - 1 - x, z, yw(y)) for m, x, z, y in H.props]
    H.ats = [(m, W - 1 - x, z, lv) for m, x, z, lv in H.ats]
    H.fixed = [(m, W - 1 - x, z, lv, yw(y)) for m, x, z, lv, y in getattr(H, "fixed", [])]
    H.hangs = [(m, W - 1 - x, z, yw(y)) for m, x, z, y in H.hangs]
    H.block = [f(c) for c in H.block]
    H.reeds = [f(c) for c in getattr(H, "reeds", [])]
    H.arena = f(H.arena)
    return H


TREES = ("c_tree_broad", "c_tree_young", "cliff_pine", "c_tree_young", "c_tree_tall")


def grove(H, name, cells, every=3, mix=TREES, salt="gv"):
    """Mixed trees on `cells`, one in `every`: broad, young, pine and tall, never one kind sprinkled."""
    for c in sorted(cells):
        if M.hsh(name, salt, *c) % every == 0:
            H.props.append((mix[M.hsh(name, salt + "m", *c) % len(mix)], c[0], c[1], M.hsh(name, salt + "y", *c) % 4))


def on(H, model, x, z, ground, base, yaw=0):
    """A structure made to stand on a plot at level `base` (zero = the plane of level 1), set on a plot at level `ground`."""
    H.fixed.append((model, x, z, 1 + ground - base, yaw))


def lift(H, x0, x1, z0, z1, layer_lo, layer_hi, kind=Blocks.STONE):
    for x in range(x0, x1 + 1):
        for z in range(z0, z1 + 1):
            for layer in range(layer_lo, layer_hi + 1):
                H.cubes.append((x, layer, z, kind))


# --------------------------------------------------------------------------------------------------------------- cliff terraces
def drape(H, name):
    """Polish for cliffs: vines down the tall faces, shrubs on the lips, a rope rail where a walk runs along a drop."""
    wet = {c for cells, _ in H.water for c in cells}
    used = set(H.block) | {(p[1], p[2]) for p in H.props} | {(a[1], a[2]) for a in H.ats} | {c for pair in getattr(H, "ladders", []) for c in pair[:2]}
    deck = getattr(H, "walk", set())
    for c, lv in sorted(H.h.items()):
        lip = False
        for (dx, dz), yaw, rail in (((0, -1), 0, 2), ((-1, 0), 3, 1), ((0, 1), 2, 0), ((1, 0), 1, 3)):   # yaw 1 turns a front west
            n = (c[0] + dx, c[1] + dz)
            other = H.h.get(n)
            if other is None:
                continue
            if other - lv >= 8 and c not in deck and c not in {l[0] for l in getattr(H, "ladders", [])}:   # tall face (vines hang 8)
                for wl in range(other, lv + 4, -8):
                    if M.hsh(name, "vine", c[0], c[1], wl, yaw) % 4 == 0:
                        H.fixed.append(("c_wf_wallmoss", c[0], c[1], wl, yaw))
            if lv - other >= 4:                                                         # it falls away on that side
                lip = True
                if c in H.way and n not in H.way and n not in deck:
                    H.fixed.append(("c_wf_rope_rail", c[0], c[1], lv, rail))
        if lip and not getattr(H, "tidy", False) and c not in used and c not in H.way and c not in wet and M.hsh(name, "lip", *c) % 3 == 0:
            H.ats.append((("c_wf_ferns", "c_fern")[M.hsh(name, "lipk", *c) % 2], c[0], c[1], lv))


def sow(H, name, model, x, z):
    """A non-blocking detail on a free tile, at its ground."""
    c = (x, z)
    if c in H.h and c not in H.way and c not in H.block and c not in {(p[1], p[2]) for p in H.props}:
        H.ats.append((model, x, z, H.h[c]))


@plan("straight", "cliff_terraces", 1, "The Cliff Mill")
def cliff_mill(s, name):
    """Story: the farm under the pass. A spring comes off the eastern crag, a timber flume on trestles carries it to one great wheel,
    and the race runs off south. The miller's hut stands by the wheel; the fields lie across the road. Owner, 2026-12-07: "a woody
    structure for farming ... a waterwheel and a hut that's it": those two are the only buildings."""
    H = new_plan(4)
    H.fixed = []
    road = lane([(10, 0), (10, 5), (8, 7), (7, 9), (7, 11), (9, 13), (11, 15), (11, 17), (10, 19), (10, 20)],
                [8, 8, 7, 6, 5, 4, 4, 4, 4])
    floor = verge(road, s)
    race = {(x, z) for x in range(13, 18) for z in range(10, 13)} | {(x, z) for x in (14, 15) for z in range(13, W)}
    h = {}
    for x in range(W):
        for z in range(W):
            c = (x, z)
            if c in race:
                h[c] = 1
            elif c in floor:
                h[c] = floor[c]
            elif x >= 18 and z <= 14:
                h[c] = 19                                                                 # the spring's crag
            elif x <= 5 and z <= 4:
                h[c] = 14 if x <= 3 else 10                                               # the rock over the fields
            elif x >= 14 and z <= 4:
                h[c] = 12                                                                 # the pass's shoulder
            elif x >= 17 and z >= 15:
                h[c] = 8                                                                  # the crag's foot
            elif z <= 4:
                h[c] = 8
            else:
                h[c] = 4
    h = merge(h, set(floor) | race)
    H.skin = {c: Blocks.STONE for c in race}
    bare_faces(h, H.skin, set(floor))
    H.h, H.way = h, set(road)
    H.water = [(sorted(race), "c_pc_water3")]
    H.fixed.append(("c_mw_wheel", 15, 11, 3, 0))
    H.block += [(x, z) for x in range(13, 18) for z in (10, 11, 12)]
    H.fixed += [("c_tr_flume", x, 11, 14, 0) for x in (15, 16, 17)]                       # the flume from the crag to the wheel's crown
    H.fixed.append(("c_lv_fall5", 17, 11, 14, 1))
    H.props += [("c_mw_hut", 12, 6, 0)]
    block_rect(H, 11, 5, 13, 7)
    # the miller's yard
    H.props += [("c_cart", 15, 8, 1), ("c_f_sacks", 14, 6, 0), ("c_woodstack", 16, 6, 1), ("c_f_casks", 14, 5, 0)]
    # the fields across the road: strips of wheat and green between dry walls, sheaves where they have cut, hives at the foot
    for z in range(7, 19):
        for x in range(1, 6):
            if z in (10, 14):
                sow(H, name, "c_cm_wall", x, z)
            else:
                sow(H, name, "c_lv_wheat" if z < 10 or z > 14 else ("c_flowers_b" if x % 2 else "c_lv_wheat"), x, z)
    for x, z in [(6, 13), (6, 16), (3, 6), (5, 19)]:
        if (x, z) not in H.way:
            H.props.append(("c_lv_sheaf", x, z, 0))
    H.props += [("c_hives", 2, 19, 1), ("c_hives", 3, 19, 1)]
    for x, z in [(17, 16), (17, 19), (1, 20), (0, 6), (17, 8)]:
        H.props.append(("c_tree_young", x, z, M.hsh(name, "orch", x, z) % 4))
    grove(H, name, {c for c, lv in h.items() if lv >= 10 or lv == 8 and c[0] >= 17}, 4, ("cliff_pine",), "high")
    H.reeds = sorted(c for c in grow(race, 1) if c not in race and h.get(c) == 4 and M.hsh(name, "rd", *c) % 3 == 0)
    stair(H, (13, 3), (13, 4), (14, 4), (14, 3), (15, 3))
    H.drape = True
    H.arena = (9, 14)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 30, 30, 8
    return H


@plan("straight", "cliff_terraces", 2, "The Split Mountain")
def split_mountain(s, name):
    """Story: the mountain split along a fault and its two halves slid past each other. Each half is now a peak of its own, sheer where
    they parted: the north-east peak (18, a crater tarn on its top that spills down the crack) slid south, the south-west peak (16) slid
    north, so their cliffs face each other across the crack, offset like a torn page. Where the crack pinches between their shoulders a
    slab of the old summit stuck across it: the high road climbs the north-east peak in switchbacks cut into its face, walks the slab and
    switchbacks down the south-west peak to the toll camp. The low road is the gorge itself, from the north-west mouth to the south-east.
    Brief: docs/decisions/exploration/2026-12-06-road-fixes-brief.md section 2; third rework 2026-12-06, the owner asking to push the
    concept further. Stage 2 blockout: plain masses; the c_sm_* models are refitted in stage 3."""
    H = new_plan(9)
    H.fixed, H.vines = [], False
    P1, TOP1 = (15, 10), 30                                                               # the north-east peak, slid south
    P2, TOP2 = (5, 9), 27                                                                 # the south-west peak, slid north

    def along(x, z):
        return (x + z - 20) / 2.0

    def bend(t):
        return 0 if abs(t) < 2 else round(1.2 * math.sin(t * 0.7))

    def half_width(t):
        return 1 if abs(t) < 2 else 2 if abs(t) < 6 else 2.5

    def cone(c, p, top):
        d = math.hypot(c[0] - p[0], c[1] - p[1]) + 1.6 * (_vn(name, "cone", c[0], c[1], 2, 2) - 0.5)   # columns, not rings
        return max(10, 2 * round((top - 2.4 * max(0.0, d - 2.0)) / 2))                  # the mountain's body never falls below 10

    h, crack = {}, set()
    for x in range(W):
        for z in range(W):
            t, u = along(x, z), z - x
            if abs(u - bend(t)) <= half_width(t):
                crack.add((x, z))
                h[(x, z)] = 2                                                             # the gorge floor, corner to corner
            else:
                h[(x, z)] = cone((x, z), P1, TOP1) if u - bend(t) < 0 else cone((x, z), P2, TOP2)
    pool = {c for c in crack if 2 <= along(*c) <= 3.5 and c[1] - c[0] == bend(along(*c))}   # at the foot of the tarn's fall
    for c in pool:
        h[c] = 1
    tarn = {(14, 11), (15, 11), (15, 12), (16, 12)}                                        # a hanging tarn on a shelf of the north-east face
    for c in grow(tarn, 1) - crack:
        h[c] = 14
    tarn.add((13, 11))                                                                    # the notch it spills by (c_sm_fall)
    h[(13, 11)] = 17
    for c in tarn:
        h[c] = 17
    slab = {(x, z): 11 - (z - x) for x in range(9, 12) for z in range(W) if (x, z) in crack and abs(z - x) <= 1}

    def graded(pts, a, b):                                                                 # a ledge cut into the mountain, from level a to b
        cells = list(lane(pts, [0] * (len(pts) - 1)))
        n = max(1, len(cells) - 1)
        return {c: a + round((b - a) * i / n) for i, c in enumerate(cells)}

    north = graded([(10, 0), (10, 2), (14, 2), (14, 5), (11, 5), (11, 7), (10, 8)], 8, 12)  # switchbacks cut into the north-east face
    south = graded([(10, 12), (8, 14), (8, 16), (12, 17), (12, 19), (10, 19), (10, 20)], 10, 5)   # and down the south-west peak
    road = {**north, **south}
    floor = verge(road, s, skip=crack)
    for pts, a, b in (([(9, 1), (5, 1), (3, 3)], 8, 2), ([(13, 19), (15, 19), (17, 17)], 5, 2)):   # goat paths down to the gorge's mouths
        floor.update({c: lv for c, lv in graded(pts, a, b).items() if c not in road})
    for x in range(6, 15):                                                                # the toll camp's yard and the north landing
        for z in range(W):
            if (x, z) not in crack and (z >= 17 or z <= 2) and abs(x - 10) <= 3:
                floor.setdefault((x, z), 5 if z >= 17 else 8)
    h.update(floor)
    keep = crack | set(floor) | grow(tarn, 1)
    h = merge(h, keep)
    H.skin = {c: Blocks.STONE for c in crack}
    H.skin.update({c: Blocks.STONE for c, lv in h.items() if lv >= 20 and c not in floor and _vn(name, "bare", *c, 3, 3) > 0.6})
    bare_faces(h, H.skin, keep)
    H.h, H.way = h, set(road)
    H.water = [(sorted(pool), "c_pc_water1"), (sorted(tarn), "c_pc_water17")]
    for (x, z), lv in slab.items():                                                       # the slab as a plain mass
        for layer in range(lv - 2, lv + 1):
            H.cubes.append((x, layer, z, Blocks.STONE))
    H.walk = set(slab)
    H.hangs += [("c_sm_slab", 10, 10, 0), ("c_sm_fall", 13, 11, 0)]
    # the toll camp in the yard by the south exit, and the porters' landing at the north
    H.props += [("c_gq_tent", 8, 18, 1), ("c_wt_ashes", 9, 17, 0), ("c_cart", 13, 17, 1), ("c_woodstack", 7, 20, 0),
                ("c_f_sacks", 13, 1, 0), ("c_woodstack", 7, 0, 1)]
    # the gorge: rockfall along its walls, ferns in its shade, froth where the fall lands; the toll-keepers' beacon on the high summit
    for c in sorted(crack - pool - set(slab)):
        t, off = along(*c), abs(c[1] - c[0] - bend(along(*c)))
        if abs(t) >= 2 and off >= half_width(t) - 0.5 and M.hsh(name, "fall", *c) % 3 == 0:
            H.props.append((("c_scree_a", "c_boulder_a", "c_scree_b", "c_boulder_b")[M.hsh(name, "fk", *c) % 4], c[0], c[1], M.hsh(name, "fy", *c) % 4))
        elif M.hsh(name, "fern", *c) % 3 == 0:
            H.ats.append(("c_wf_ferns", c[0], c[1], h[c]))
    H.ats += [("c_froth_rock", 12, 13, 1)]
    summit = max((c for c in h if c not in tarn and c not in crack and math.hypot(c[0] - P1[0], c[1] - P1[1]) < 4), key=lambda c: (h[c], c))
    H.ats.append(("c_sf_beacon", summit[0], summit[1], h[summit]))
    H.props += [("c_brazier", 7, 18, 0)]
    lips = grow(crack, 1)
    grove(H, name, {c for c in h if c not in keep and c not in lips}, 4, ("cliff_pine", "c_tree_young", "cliff_pine"), "flank")
    # polish (owner, 2026-12-07: "looks unpolished"): bedding ledges course the sheer faces. The two halves' courses are offset by
    # three levels, so the slip along the fault reads; no vine curtains (they read as stripes)
    for c in sorted(h):
        if c in pool or c in tarn or c in slab:
            continue
        north_half = c[1] - c[0] - bend(along(*c)) < 0
        for (dx, dz), yaw in (((0, -1), 0), ((-1, 0), 3), ((0, 1), 2), ((1, 0), 1)):
            n = (c[0] + dx, c[1] + dz)
            for level in range(8 if north_half else 11, h.get(n, 0), 6):
                if level >= h[c] + 3:
                    r = M.hsh(name, "bed", c[0], c[1], level, yaw) % 10
                    if r < 8:                                                             # a few gaps, so the course is not a ruled line
                        H.fixed.append(("c_sm_ledge_" + "aaaaabbc"[r], c[0], c[1], level, yaw))
    for (x, z), lv in slab.items():                                                       # rope rails: the high road reads as a bridge
        if x != 10:
            H.fixed.append(("c_wf_rope_rail", x, z, lv, 1 if x == 9 else 3))
    for c in sorted(grow(tarn, 1) - tarn - crack):                                        # the tarn's rocky lip
        if h.get(c) == 14 and M.hsh(name, "lip", *c) % 2 == 0:
            H.ats.append((("c_boulder_a", "c_wf_ferns", "c_boulder_b")[M.hsh(name, "lipk", *c) % 3], c[0], c[1], h[c]))
    for c in sorted(c for c in h if c not in crack and c not in floor and c not in grow(tarn, 1)):   # scrub on the mountain's steps
        if M.hsh(name, "scrub", *c) % 5 == 0:
            H.ats.append(("c_wf_ferns", c[0], c[1], h[c]))
    H.arena = (8, 15)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 40, 21, 10
    return H


@plan("straight", "cliff_terraces", 3, "The Hanging Village")
def hanging_village(s, name):
    """Story: a village of rope-makers clings to a cliff over the river: houses on ledges and timber decks, walkways of planks between
    them, ladders, washing strung across. The road switchbacks down from the upper street, through the village, to the quay at the
    river and climbs back to the south. Land: the cliff falls west in four broad shelves, 18, 13, 8 and the quay at 4, to a river."""
    H = new_plan(8)
    H.fixed = []
    road = lane([(10, 0), (10, 3), (6, 4), (5, 8), (5, 12), (7, 15), (10, 16), (10, 20)], [8, 7, 6, 5, 5, 6, 7])
    floor = verge(road, s)
    river = {(x, z) for x in range(0, 3) for z in range(W)}
    h = {}
    for x in range(W):
        for z in range(W):
            c = (x, z)
            e = x + round(1.4 * _vn(name, "sh", x, z, 5, 5) - 0.7)
            if c in floor:
                h[c] = floor[c]
            elif c in river:
                h[c] = 1
            elif e <= 3:
                h[c] = 4                                                                   # the quay
            elif e <= 8:
                h[c] = 8 if z < 5 or z > 15 else 5
            elif e <= 13:
                h[c] = 13
            else:
                h[c] = 14
    h = merge(h, set(floor) | river)
    H.skin = {c: Blocks.STONE for c in river}
    bare_faces(h, H.skin, floor)
    H.h, H.way = h, set(road)
    H.water = [(sorted(river), "c_pc_water1")]
    houses = [("c_house_cot", 12, 3, 1), ("c_house_low", 12, 9, 1), ("c_house_tall", 12, 15, 1), ("c_house_cot", 17, 6, 1),
              ("c_house_low", 17, 13, 1), ("c_house_cot", 8, 9, 3)]
    for model, x, z, yaw in houses:
        H.props.append((model, x, z, yaw))
        block_rect(H, x - 1, z - 1, x + 1, z + 1)
    for z in (6, 12, 18):                                                                # plank walkways from the 13 shelf to the 18 shelf's edge
        for x in range(13, 16):
            if h[(x, z)] < 13:
                H.cubes.append((x, 13, z, Blocks.WOOD))
    for z in range(3, 18, 3):                                                            # timber decks hung off the 13 shelf, on stilts
        x = 9 if h.get((9, z), 0) < 13 else None
        if x is not None and (x, z) not in floor:
            H.cubes.append((x, 13, z, Blocks.WOOD))
            H.fixed.append(("c_op_stilts", x, z, h[(x, z)], 1))
    H.props += [("c_washing", 14, 5, 0), ("c_washing", 14, 11, 0), ("c_well", 16, 17, 0), ("c_cart", 6, 17, 0), ("c_sc_shear", 3, 9, 3),
                ("c_f_crates", 3, 12, 0), ("c_f_sacks", 3, 6, 0)]
    grove(H, name, {c for c, lv in h.items() if lv == 18}, 6, ("c_tree_broad", "cliff_pine", "c_tree_young"), "top")
    H.reeds = sorted(c for c in grow(river, 1) if c not in river and h.get(c) == 4 and M.hsh(name, "rd", *c) % 2 == 0)
    # the ways up: ladders from the street to the 13 shelf; a flight cut up to the top shelf
    ladder(H, (11, 1), (12, 1))
    ladder(H, (10, 4), (10, 5))
    stair(H, (13, 11), (18, 11))
    for model, x, z in (("c_f_casks", 10, 3), ("c_f_crates", 10, 15), ("c_woodstack", 15, 3), ("c_trellis", 19, 9),
                        ("c_trellis", 19, 17), ("c_washing", 18, 2), ("c_hives", 19, 3)):
        if (x, z) not in H.way and (x, z) not in H.block:
            H.props.append((model, x, z, 1))
    for x, z in [(x, z) for x in (18, 19) for z in (8, 10, 15, 16)] + [(15, 8), (15, 9), (14, 17)]:        # kitchen beds
        sow(H, name, ("c_flowers_b", "c_flowers_a")[x % 2], x, z)
    H.fixed += [("c_boat", 1, 7, 1, 0), ("c_boat", 1, 15, 1, 2)]
    H.drape = True
    H.arena = (6, 10)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 12, 30, 5
    return H


@plan("straight", "deep_forest", 1, "The World Tree")
def world_tree(s, name):
    """Story: the oldest tree in the world. Woodcutters came to fell it, camped on the north terrace, and fled; the foresters who drove
    them off live in it now. Land: a sunken bowl like a terrarium (floor 2), a spring between the roots, banks on every side.
    Routes: the road winds west of the trunk under a root arch; a great root climbs from the bowl to a ring gallery (deck 8); a stair
    winds up the trunk's east side to the top deck on its north side (deck 12), the trunk itself the foresters' house;
    a limb walk runs down from it over the road to the west bank, and a step climbs to the lookout in the crown (deck 14); a plank bridge runs from the gallery to a young trunk on the
    south-east bank. Brief: docs/decisions/exploration/2026-12-06-road-fixes-brief.md section 1. The bole, crown, gallery, stair, top deck,
    limb walk, lookout and young tree are their own models (c_wt_*, map_kit.js), over the walks' wood cubes."""
    R = 2
    H = new_plan(R)
    H.fixed = []
    road = lane([(10, 0), (10, 3), (7, 6), (6, 11), (7, 15), (10, 18), (10, 20)], [4, 3, 2, 2, 2, 3])
    floor = verge(road, s)
    trunk = {(x, z) for x in range(12, 17) for z in range(8, 13)}                         # the bole, 5 x 5, centre (14, 10)
    gallery = {(x, 13) for x in range(11, 18)} | {(11, z) for z in range(8, 13)} | {(17, z) for z in range(10, 13)}
    steps = {(17, 9): 9, (17, 8): 10, (17, 7): 11}                                        # the stair up the east side
    lodge = {(x, 6) for x in range(11, 18)} | {(x, 7) for x in range(11, 17)}             # the top deck, north of the bole
    limb = {(10 - i, 6): 11 - i for i in range(6)}                                        # the limb walk down to the west bank: 11 .. 6
    lookout = {(11, 5): 13, (12, 5): 14, (13, 5): 14, (14, 5): 14}                        # the lookout in the crown
    young = {(19, 16), (20, 16), (19, 17), (20, 17)}                                      # the young trunk, 2 x 2
    bridge = {(18, 13), (18, 14), (18, 15)}
    perch = {(18, 16), (18, 17), (18, 18), (19, 18), (20, 18)}                            # the young trunk's platform
    root = {(x, z): x - 8 for x in range(11, 16) for z in (14, 15)}                        # the great root: 3 to 7 by the gallery
    spring = {(9, 9), (10, 9), (9, 10), (10, 10), (9, 11), (10, 11)}
    h = {}
    for x in range(W):
        for z in range(W):
            c = (x, z)
            if c in root and c not in road:
                h[c] = root[c]
            elif c in floor:
                h[c] = floor[c]
            elif c in spring:
                h[c] = 1
            elif z <= 4 and x >= 12:
                h[c] = 4                                                                  # the woodcutters' terrace
            elif x <= 3 and z < 16 or x == 4 and 5 <= z <= 7:
                h[c] = 5                                                                  # the west bank, where the limb walk lands
            elif x <= 4:
                h[c] = 3                                                                  # its foot, and the fern hollow in the south-west
            elif x >= 19 and z >= 19:
                h[c] = 7                                                                  # the south-east bank, where the bridge lands
            elif 15 <= x <= 18 and z >= 19:
                h[c] = x - 12                                                             # and its broad steps down: 3, 4, 5, 6
            elif x >= 19 and z <= 12:
                h[c] = 6                                                                  # the east bank
            else:
                h[c] = R
    bank = {(x, z) for x in range(15, W) for z in (19, 20)}
    keep = set(floor) | set(root) | spring | trunk | gallery | set(steps) | lodge | young | bridge | perch | bank | set(limb) | set(lookout) | {(4, z) for z in range(5, 8)}
    h = merge(h, keep)
    H.skin = {c: Blocks.GRASS for c in root}                                                # moss on the great root (wood tops paint boulder sides)
    H.skin.update({c: Blocks.STONE for c in spring})
    bare_faces(h, H.skin, keep)
    H.h, H.way = h, set(road)
    H.water = [(sorted(spring), "c_pc_water1")]
    for c in gallery | bridge | perch:                                                     # the walked decks
        H.cubes.append((c[0], 8, c[1], Blocks.WOOD))
    for c, lv in steps.items():
        H.cubes.append((c[0], lv, c[1], Blocks.WOOD))
    for c in lodge:
        H.cubes.append((c[0], 12, c[1], Blocks.WOOD))
    for c, lv in list(limb.items()) + list(lookout.items()):
        H.cubes.append((c[0], lv, c[1], Blocks.WOOD))
    H.walk = gallery | bridge | perch | set(steps) | lodge | set(limb) | set(lookout)
    for model in ("c_wt_bole", "c_wt_crown", "c_wt_gallery", "c_wt_spiral", "c_wt_deck", "c_wt_limb_w", "c_wt_lookout"):   # the tree and the foresters' works (map_kit.js)
        H.fixed.append((model, 14, 10, h[(14, 10)], 0))
    H.fixed.append(("c_wt_young", 19, 16, h[(19, 16)], 0))
    H.block = sorted(trunk | young)
    H.hangs += [("c_root%d" % h[c], *c, 0) for c in sorted(root) if h[c] == root[c]]      # the great root's bark over its steps
    H.earth = set(root)
    H.fixed += [("c_rootarch", 6, 9, 2, 0), ("c_rootarch", 10, 19, 3, 0)]
    # the woodcutters' camp on the north terrace, left as they fled: tents, their cold fire, the stump with the axe in it, the cart
    H.props += [("c_gq_tent", 14, 1, 0), ("c_gq_tent", 17, 1, 3), ("c_wt_ashes", 15, 3, 0), ("c_wt_axestump", 12, 3, 1), ("c_cart", 17, 3, 1),
                ("c_woodstack", 20, 2, 1), ("c_f_sacks", 13, 4, 0)]
    # the foresters: firewood under the top deck, their hives on the east bank
    H.props += [("c_woodstack", 15, 5, 0), ("c_hives", 18, 6, 3), ("c_hives", 18, 9, 3),
                ("c_tree_young", 16, 18, 1), ("c_tree_young", 13, 18, 2)]
    # the fern hollow in the south-west, ferns walked through
    H.ats += [("c_wf_ferns", x, z, h[(x, z)]) for x in range(0, 5) for z in range(16, W) if (x + 2 * z) % 3 and (x, z) not in floor]
    H.props += [("c_fern", 1, 17, 0), ("c_fern", 3, 19, 1), ("c_fern", 0, 20, 2)]
    grove(H, name, {c for c, lv in h.items() if lv == 5 and c[0] <= 3}, 4, ("c_tree_broad", "c_tree_young", "c_tree_tall"), "west")
    grove(H, name, {c for c, lv in h.items() if lv == 6 and c[0] >= 19 and c[1] <= 8}, 3, ("cliff_pine", "c_tree_young"), "east")
    stair(H, (4, 12), (2, 12))                                                            # up the west bank
    stair(H, (19, 4), (19, 6))                                                            # from the woodcutters' terrace to the east bank
    H.arena = (8, 12)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 40, 30, 10
    return H


@plan("straight", "deep_forest", 2, "The Sunken Grove")
def charcoal_burners(s, name):
    """Story: the forest floor fell in here long ago, into a spring. The wood followed it down: every shelf of the hollow is grown over
    with oak, pine and fern, thickest on the rim, and an old oak stands on the island in the spring at the bottom, its crown up at the
    forest's height. Two old paths spiral down the shelves from the exits, paved where pilgrims wore them, round the spring and up again;
    broken walls of their stair show through the ferns.
    Brief: docs/decisions/exploration/2026-12-06-road-fixes-brief.md section 3, replaced 2026-12-06: the owner kept the spiral and
    dropped the charcoal clamps ("where is the forest?"); after the forest rooms giant_2, watch_1, forest_1 and the World Tree."""
    R = 2
    H = new_plan(R)
    H.fixed = []
    LEVELS = (R, 6, 10, 14, 19)                                                           # floor, three shelves, the rim

    def band(c):
        r = math.hypot(c[0] - 10, c[1] - 10) + 1.0 * (_vn(name, "tier", c[0], c[1], 4, 4) - 0.5)
        return 0 if r < 5.5 else 1 if r < 6.9 else 2 if r < 8.2 else 3 if r < 9.5 else 4

    h = {(x, z): LEVELS[band((x, z))] for x in range(W) for z in range(W)}
    for x in range(W):                                                                     # the exits open as wide mouths in the rim
        for z in (0, 1, 19, 20):
            if abs(x - 10) <= 3:
                h[(x, z)] = 14

    def spiral(start, sign):
        """A haul road from the exit at `start` (on the 14 shelf) round half the pit to the floor, one level a tile."""
        cells, last = [], None
        for i in range(400):
            f = i / 399.0
            a = math.atan2(start[1] - 10, start[0] - 10) + sign * math.pi * 0.95 * f
            r = 8.8 - 3.6 * f
            c = (round(10 + r * math.cos(a)), round(10 + r * math.sin(a)))
            if c != last:
                if last and c[0] != last[0] and c[1] != last[1]:
                    cells.append((c[0], last[1]))
                cells.append(c)
                last = c
        n = len(cells) - 1
        return {c: round(14 - 12 * i / n) for i, c in enumerate(cells)}

    north = {(10, z): 14 for z in range(0, 2)}
    north.update({c: lv for c, lv in spiral((10, 2), 1).items() if c not in north})         # down by the east
    south = {(10, z): 14 for z in range(19, W)}
    south.update({c: lv for c, lv in spiral((10, 18), 1).items() if c not in south})        # down by the west
    road = {**north, **south}
    floor = verge(road, s)
    for c in s.reserved:
        floor[c] = 14
    ring = lambda c: max(abs(c[0] - 10), abs(c[1] - 10))
    island = {(x, z) for x in range(8, 13) for z in range(8, 13) if ring((x, z)) <= 1}                 # the oak's island, 3 x 3
    pool = {(x, z) for x in range(W) for z in range(W) if ring((x, z)) == 2} - {(10, 12)} - set(floor)
    for c in island | {(10, 12)}:
        h[c] = R
    for c in pool:
        h[c] = 1
    h.update(floor)
    keep = set(floor) | island | pool | {(10, 12), (10, 13)}
    h = merge(h, keep)
    shore = {c for c, lv in h.items() if lv == R and c not in island and c not in pool}
    H.h, H.way = h, set(road) | shore                                                     # the shore ring stays clear of boulders
    H.skin = {c: Blocks.STONE for c in road}
    H.skin.update({c: Blocks.STONE for c in pool})
    H.earth = {c for c in h if c not in road}                                              # grass on every shelf, soil in the cut faces
    H.water = [(sorted(pool), "c_pc_water1")]
    H.fixed.append(("c_sg_oak", 10, 10, R, 0))                                              # the old oak on the island, crown at the rim
    H.block += sorted(island)
    # the foresters' crossing at level 6: a plank gallery round the old oak over the spring, and a plank bridge out to each spiral
    DECK = 6
    gallery = {c for c in h if ring(c) == 2 and c[0] != 10}                                # round the island, in two halves under the span
    bridges = set()
    for x0, step in ((7, -1), (13, 1)):                                                    # west, then east, along the oak's row
        x = x0
        while (x, 10) in h and h[(x, 10)] < DECK - 1 and (x, 10) not in road:
            bridges.add((x, 10)); x += step
    for c in gallery | bridges:
        H.cubes.append((c[0], DECK, c[1], Blocks.WOOD))
    # the span: the burners' old timber bridge, rim to rim at level 14 from the north mouth to the south, resting in the oak's fork
    SPAN = 14
    span = {(10, z) for z in range(4, 17)}
    for c in span:
        H.cubes.append((c[0], SPAN, c[1], Blocks.WOOD))
    H.walk = gallery | bridges | span
    H.fixed.append(("c_sg_span", 10, 10, R, 0))
    H.fixed.append(("c_sg_gallery", 10, 10, R, 0))
    # the pilgrims' arches: two ruined gates over each spiral road
    for way in (north, south):
        cells = list(way)
        for frac in (0.3, 0.68):
            i = int(len(cells) * frac)
            c, a, b = cells[i], cells[i - 1], cells[i + 1]
            along_z = abs(b[1] - a[1]) >= abs(b[0] - a[0])
            H.fixed.append(("c_sg_arch", c[0], c[1], h[c], 0 if along_z else 1))
            sides = [(c[0] - 1, c[1]), (c[0] + 1, c[1])] if along_z else [(c[0], c[1] - 1), (c[0], c[1] + 1)]
            H.block += [q for q in sides if q in h and q not in road]
    near = lambda c: any(h.get(n, 0) > h[c] for n in ((c[0] + 1, c[1]), (c[0] - 1, c[1]), (c[0], c[1] + 1), (c[0], c[1] - 1)))
    mix = ("c_tree_tall", "c_tree_broad", "c_tree_young", "cliff_pine", "c_tree_tall", "c_tree_broad")
    for c, lv in sorted(h.items()):                                                        # the wood on every shelf, thickest on the rim
        if c in keep or c in island or c in H.walk or c in H.block:
            continue
        k = M.hsh(name, "wood", *c)
        if lv == R:                                                                        # the spring's shore stays open: ferns only
            if k % 4 == 0 and c not in H.walk:
                H.ats.append(("c_wf_ferns", c[0], c[1], lv))
            continue
        rr = math.hypot(c[0] - 10, c[1] - 10)
        grove = lv >= 19 and rr > 11.5 and k % 3 == 0                                     # groves in the four corners of the rim
        sapling = lv < 19 and k % 13 == 0                                                  # the shelves: a rare young tree
        if grove or sapling:
            pick = mix[M.hsh(name, "wm", *c) % len(mix)] if grove else ("c_tree_young", "cliff_pine")[k % 2]
            H.ats.append((pick, c[0], c[1], lv)); H.block.append(c)
        elif k % 5 == 1:
            H.ats.append((("c_wf_ferns", "c_fern")[k % 2], c[0], c[1], lv))
        elif near(c) and k % 7 == 2:
            H.ats.append((("broken_wall_low", "c_boulder_a")[k % 2], c[0], c[1], lv)); H.block.append(c)
    # dressing: moss and roots down the cut faces, so the shelves read as the wood's own soil and not as dark walls
    SIDES = (((0, -1), 0), ((-1, 0), 1), ((0, 1), 2), ((1, 0), 3))
    for c, lv in sorted(h.items()):
        if c in island or c in pool:
            continue
        for (dx, dz), yaw in SIDES:
            top = h.get((c[0] + dx, c[1] + dz))
            if top is None or top - lv < 3:
                continue
            for wl in range(top, lv + 2, -8):
                if M.hsh(name, "moss", c[0], c[1], wl, yaw) % 3 == 0:
                    H.fixed.append(("c_wf_wallmoss", c[0], c[1], wl, yaw))
    # the foresters' store at the north mouth, the pilgrims' cart left at the south; logs, stumps and glow moss on the floor
    H.props += [("c_woodstack", 7, 2, 1), ("c_f_crates", 12, 2, 0), ("c_hives", 6, 3, 1), ("c_f_sacks", 12, 3, 0),
                ("c_gq_cart", 12, 18, 0), ("c_f_sacks", 13, 19, 1), ("c_brazier", 8, 18, 0)]
    shore_free = [c for c in sorted(shore) if c not in H.walk and c not in road and c not in H.block]
    for j, c in enumerate(shore_free):
        k = M.hsh(name, "shore", *c)
        if k % 11 == 0:
            H.props.append((("c_tr_fallen", "c_stump")[j % 2], c[0], c[1], k % 4))
        elif k % 5 == 0:
            H.ats.append(("c_wf_glowmoss", c[0], c[1], R))
    H.arena = (10, 15)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "c_tree_tall", 999, 30, 999
    return H


@plan("straight", "deep_forest", 3, "The Rootbound Grove")
def rootbound_minster(s, name):
    """Story: four giant trees grew up through an abbey and pulled it down; only wall stubs and a few columns are left among their roots.
    The woodcutters who live in the trees built one ring of walks through the crowns: a ring deck round each north tree, reached up a
    ladder inside its hollow trunk; a walk between them over the road; two bridges stepping down over the ravine to the canopy walk
    between the south pair. Below, the road runs down the old nave, into the ravine and out between the south roots.
    Owner, 2026-12-07: the minster's front, galleries and cloister went ("it is supposed to be a wall, not a boss entrance"); "a tree
    variation parallel to the other side, connected parallel ... holes in trees to have a ladder ... branches as the decks' support".
    Models: c_rm_bigtree_w/_e, c_rm_northwalk, c_rm_bridge (new); c_rm_canopy, c_rm_roottree_w/_e."""
    H = new_plan(4)
    H.fixed = []
    BANK, APRON, NAVE2, RV, APSE, TOP, LOW = 9, 7, 4, 1, 3, 14, 10
    h = {}
    for x in range(W):
        for z in range(W):
            out = x <= 6 or x >= 14
            if 10 <= z <= 12:
                lv = RV                                                    # the ravine, across the whole valley
            elif z <= 9:
                lv = BANK if out else (APRON if z <= 6 else NAVE2)         # the north banks; the old nave, stepping down
            else:
                lv = BANK if out else (NAVE2 if z <= 16 else APSE)         # the south banks; the south nave and the apse
            h[(x, z)] = lv
    walls = {(7, 3): 10, (8, 3): 9, (9, 3): 10, (11, 3): 9, (12, 3): 10, (13, 3): 9,   # the west wall, broken to stubs, its door open
             (13, 5): 10, (7, 13): 8, (13, 13): 8}
    for x in range(7, 14):
        for z in range(17, 20):
            if math.hypot(x - 10, z - 16) >= 2.6 and abs(x - 10) >= 2:
                walls[(x, z)] = 10                                         # the apse ruin
    h.update(walls)
    trunks = {}
    for cx, door in ((4, (5, 4)), (16, (15, 4))):                          # the north pair: 3 x 3 trunks, hollow, the door toward the road
        for c in ((cx + dx, 4 + dz) for dx in (-1, 0, 1) for dz in (-1, 0, 1)):
            if c != (cx, 4) and c != door:
                trunks[c] = BANK
    road = {(10, z): APRON for z in range(0, 7)}
    floor = dict(road)
    for c in s.reserved:
        floor[c] = APRON if c[1] < 10 else APSE
    h.update(floor)
    # the ground way: down the nave, into the ravine and out, through the apse; flights up to the four banks
    stair(H, (10, 9), (10, 6))
    stair(H, (9, 11), (9, 8))
    stair(H, (11, 11), (11, 12), (12, 12), (12, 13))
    stair(H, (7, 1), (5, 1))
    stair(H, (13, 1), (15, 1))
    stair(H, (8, 16), (6, 16), (6, 19))                                    # to the south banks, clear of the decks: out by the apse, up the edge
    stair(H, (12, 16), (14, 16), (14, 19))
    keep = set(floor) | set(walls)
    h = merge(h, keep)
    H.h = h
    H.way = set(road) | {(x, z) for x in range(1, W - 1) for z in (11, 12)}
    H.skin = {c: Blocks.STONE for c in walls}
    H.skin.update({c: Blocks.ROAD for c in road})
    for c, lv in h.items():
        if 8 <= c[0] <= 12 and lv in (APRON, NAVE2, APSE):
            H.skin[c] = Blocks.STONE                                       # the nave's old paving
    bare_faces(h, H.skin, H.way)
    # the deck way, one ring: round each north tree (its landing in the trunk's slit), the north walk over the road, the two bridges down
    # over the ravine to the canopy walk between the south trees
    deck = {}
    for cx, door in ((4, (5, 4)), (16, (15, 4))):
        for x in range(cx - 2, cx + 3):
            for z in range(2, 7):
                if x in (cx - 2, cx + 2) or z in (2, 6):
                    deck[(x, z)] = TOP
        deck[door] = TOP
    for x in range(7, 14):
        deck[(x, 6)] = TOP
    for x in (7, 13):
        for i, lv in enumerate((14, 13, 13, 12, 12, 11, 11, 10)):
            deck[(x, 7 + i)] = lv
    for x in range(7, 14):
        deck[(x, 15)] = LOW
    for (x, z), lv in deck.items():
        H.cubes.append((x, lv, z, Blocks.WOOD))
    H.walk = set(deck)
    H.inner_ladders = [((4, 4), (5, 4)), ((16, 4), (15, 4))]               # drawn inside the hollow trunks
    ladder(H, (1, 4), (2, 4), TOP)                                         # up each tree's outer side to its ring deck
    ladder(H, (19, 4), (18, 4), TOP)
    H.fixed += [("c_rm_bigtree_w", 4, 4, BANK, 0), ("c_rm_bigtree_e", 16, 4, BANK, 0), ("c_rm_northwalk", 10, 6, TOP, 0),
                ("c_rm_bridge_w", 7, 6, TOP, 0), ("c_rm_bridge_e", 13, 6, TOP, 0), ("c_rm_canopy", 10, 15, LOW, 0),
                ("c_rm_roottree_w", 4, 17, BANK, 0), ("c_rm_roottree_e", 16, 17, BANK, 0)]
    H.block = sorted(trunks)
    block_rect(H, 3, 16, 5, 18)
    block_rect(H, 15, 16, 17, 18)
    for (x, z), top in (((8, 1), 4), ((12, 1), 5), ((8, 8), 5), ((12, 9), 4)):   # the last columns of the nave
        on(H, "a_col%d" % top, x, z, h[(x, z)], 1)
        H.block.append((x, z))
    H.ats += [("c_wf_ferns", x, z, h[(x, z)]) for (x, z), lv in sorted(h.items())
              if lv == BANK and (x, z) not in trunks and (x, z) not in H.way and (3 * x + z) % 4 == 0]
    H.arena = (10, 14)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "c_tree_tall", 999, 30, 999
    return H


# ----------------------------------------------------------------------------------------------------------------- river valley
@plan("straight", "river_valley", 1, "The Mill Stair")
def mill_stair(s, name):
    """Story: the river comes down the valley in three great steps, and every step was worth a mill. The top mill saws timber on the
    high bank; the middle mill burned and stands roofless beside the road; the bottom mill still grinds by the lagoon. The road comes
    down beside the falls in broad steps, a footbridge reaching over the middle pond to the far bank. Land: the river's pools at 17, 10
    and 1 in the east, falls between them; the road's terraces in the middle; wooded hills west."""
    H = new_plan(8)
    H.fixed = []
    road = lane([(10, 0), (10, 4), (12, 7), (12, 10), (10, 12), (8, 14), (8, 17), (10, 19), (10, 20)], [12, 11, 10, 9, 8, 7, 6, 6])
    floor = verge(road, s)
    pool17 = {(x, z) for x in range(14, 18) for z in range(0, 5)}
    pond10 = {(x, z) for x in range(14, 18) for z in range(5, 12)}
    pool1 = {(x, z) for x in range(13, 19) for z in range(12, W)} - {(13, 12), (18, 12)}
    h = {}
    for x in range(W):
        for z in range(W):
            c = (x, z)
            if c in floor:
                h[c] = floor[c]
            elif c in pool17:
                h[c] = 17
            elif c in pond10:
                h[c] = 10
            elif c in pool1:
                h[c] = 1
            elif x >= 18:
                h[c] = 19 if z < 5 else 12 if z < 12 else 4                                # the far bank, stepping with the river
            elif x == 13 and z < 5:
                h[c] = 18                                                                  # the rock lip holding up the top pool
            elif x <= 5:
                h[c] = 17 if z < 8 else 13 if z < 14 else 10                               # the wooded hills
            else:
                near = min(road, key=lambda rc: abs(rc[0] - x) + abs(rc[1] - z))
                h[c] = road[near] + (2 if x < near[0] else 0)
    h = merge(h, set(floor) | pool17 | pond10 | pool1)
    H.skin = {c: Blocks.STONE for c in pool17 | pond10 | pool1}
    bare_faces(h, H.skin, set(floor) | pool17 | pond10 | pool1)
    H.h, H.way = h, set(road)
    H.landings = [((13, 8), (18, 8))]
    deck = {(x, 8) for x in range(14, 18)}                                                  # the footbridge: walked, its water only drawn
    H.water = [(sorted(pool17), "c_pc_water17"), (sorted(pond10 - deck), "c_pc_water10"), (sorted(pool1), "c_pc_water1")]
    H.hangs = [("c_pc_water10", *c, 0) for c in sorted(deck)] + [("c_pc_fall_hi", x, 5, 0) for x in (15, 16)] + [("c_pc_fall_lo", x, 12, 0) for x in (15, 16)]
    on(H, "c_sawmill", 19, 2, 19, 5, 3)                                                  # the top mill on the high bank
    block_rect(H, 18, 1, 20, 3)
    H.fixed.append(("c_mill_ruin", 9, 8, h[(9, 8)] - 3, 1))                                 # the burned middle mill by the road
    block_rect(H, 8, 7, 10, 9)
    on(H, "c_sawmill", 11, 16, 7, 5, 1)                                                  # the bottom mill by the lagoon
    block_rect(H, 10, 15, 12, 17)
    for x in range(14, 18):                                                              # the footbridge over the middle pond
        H.cubes.append((x, 11, 8, Blocks.WOOD))
        H.fixed.append(("c_footbridge", x, 8, 11, 0))
    H.props += [("c_cart", 11, 3, 0), ("c_f_sacks", 12, 12, 0), ("c_f_sacks", 9, 13, 1), ("c_brazier", 13, 9, 0), ("c_q_blocks", 7, 11, 0),
                ("c_well", 6, 16, 0), ("c_fence", 6, 18, 0), ("c_fence", 7, 18, 0)]
    grove(H, name, {c for c, lv in h.items() if c[0] <= 5}, 8, ("c_tree_broad", "c_tree_young", "cliff_pine", "c_tree_tall"), "hill")
    grove(H, name, {c for c, lv in h.items() if c[0] >= 18 and lv in (12, 19)}, 4, ("cliff_pine", "c_tree_young"), "far")
    H.reeds = sorted(c for c in grow(pool1, 1) if c not in pool1 and h.get(c, 0) <= 4)
    # the ways up: up the wooded hills in the west, flight by flight to the top
    stair(H, (8, 14), (5, 14))
    stair(H, (3, 15), (3, 12))
    ladder(H, (3, 8), (3, 7))
    H.arena = (10, 11)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 14, 30, 6
    return H


@plan("straight", "river_valley", 2, "The Bridge Town")
def bridge_town(s, name):
    """Story: a market town grew where the great bridge crossed the river; houses were built right on the bridge. In a flood its middle
    span fell, taking two houses with it, and a ferry on a rope now does the bridge's work. The road runs down the town's street on the
    west bank, past the market and the toll tower at the bridgehead. Land: the river runs south down the east third; the town on a
    terrace at 4; the far bank a wooded bluff at 10."""
    R = 4
    H = new_plan(R)
    H.fixed = []
    road = lane([(10, 0), (10, 4), (11, 7), (11, 12), (9, 15), (9, 18), (10, 20)], [R] * 6)
    floor = verge(road, s)
    river = {(x, z) for x in range(W) for z in range(W) if 14 <= x - round(0.9 * math.sin(z / 3.0)) <= 17}
    square = {(x, z) for x in range(5, 13) for z in range(7, 13)}
    piers = {(15, z) for z in (8, 9, 10)} | {(17, z) for z in (8, 9, 10)}
    h = {}
    for x in range(W):
        for z in range(W):
            c = (x, z)
            if c in piers:
                h[c] = 7
            elif c in floor or c in square:
                h[c] = floor.get(c, R)
            elif c in river:
                h[c] = 1
            elif x > 14:
                h[c] = 10 if x >= 19 else 7                                                # the far bank
            elif x <= 2:
                h[c] = 8                                                                   # the town's back wall of rock
            else:
                h[c] = R
    h = merge(h, set(floor) | square | river | piers)
    river = {c for c in river if h[c] == 1}
    H.skin = {c: Blocks.STONE for c in river | square | piers}
    bare_faces(h, H.skin, set(floor) | square | river)
    H.h, H.way = h, set(road)
    H.water = [(sorted(river), "c_pc_water1")]
    for x in range(13, W):                                                               # the bridge deck at 7, its middle span gone
        if x in (16,):
            continue
        for z in (8, 9, 10):
            if h[(x, z)] < 7:
                H.cubes.append((x, 7, z, Blocks.STONE))
    H.fixed += [("c_house_cot", 14, 9, 7, 1), ("c_house_tall", 18, 9, 7, 1)]          # the houses left standing on the bridge
    H.props += [("r_barricade", 13, 9, 1)]
    on(H, "r_tolltower", 12, 4, R, 5, 1)                                                 # the toll tower at the bridgehead
    block_rect(H, 11, 3, 13, 5)
    for model, x, z, yaw in (("c_house_tall", 6, 3, 1), ("c_house_shop", 6, 15, 1), ("c_house_cot", 4, 18, 0), ("c_house_low", 12, 18, 3),
                             ("c_house_back", 3, 9, 1)):
        H.props.append((model, x, z, yaw))
        block_rect(H, x - 1, z - 1, x + 1, z + 1)
    H.props += [("c_stall_bread", 7, 8, 0), ("c_stall_cloth", 7, 11, 0), ("c_well", 9, 10, 0), ("c_sign_tavern", 8, 14, 1),
                ("c_cart", 12, 13, 0), ("c_f_crates", 12, 11, 0), ("c_ferry", 15, 14, 0), ("c_q_blocks", 16, 11, 0), ("c_washing", 3, 13, 0)]
    for x in range(14, 18):
        H.fixed.append(("c_rope_x", x, 14, 3, 0))
    grove(H, name, {c for c, lv in h.items() if lv == 10}, 6, ("c_tree_broad", "cliff_pine", "c_tree_tall"), "bluff")
    grove(H, name, {c for c, lv in h.items() if lv == 8}, 7, ("c_tree_young", "c_tree_broad"), "back")
    H.reeds = sorted(c for c in grow(river, 1) if c not in river and h.get(c) == R and M.hsh(name, "rd", *c) % 2 == 0)
    # the ways up: a ladder up the town's back rock
    ladder(H, (3, 6), (2, 6))
    H.arena = (9, 9)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 14, 30, 6
    return H


@plan("straight", "river_valley", 3, "The Log Jam")
def log_jam(s, name):
    """Story: a winter's felling broke loose and jammed in the gorge mouth, and the river backed up into a lake that drowned the wood
    above. Raftsmen built their camp on the jam: the road crosses on its logs, the lake spilling over them into the gorge. A sawmill works
    the jam's timber on the north bank; the flume that fed it lies broken in the gorge. Land: the drowned lake at 10 fills the west, its
    banks at 12; the gorge runs east at 1 between rock walls; the road on the jam at 11."""
    H = new_plan(11)
    H.fixed = []
    road = lane([(10, 0), (10, 3), (8, 6), (9, 9), (10, 12), (12, 15), (11, 18), (10, 20)], [12, 12, 11, 11, 11, 12, 12])
    floor = verge(road, s)
    lake = {(x, z) for x in range(0, 8) for z in range(5, 15)} | blob(name, "lake", 4, 10, 4.5, 6.0)
    lake -= grow(set(floor), 0)
    gorge = {(x, z) for x in range(12, W) for z in range(W) if abs(z - (10 + 1.2 * math.sin(x / 2.5))) < 1.8}
    jam = {(x, z) for x in range(8, 12) for z in range(7, 13)}
    h = {}
    for x in range(W):
        for z in range(W):
            c = (x, z)
            if c in floor:
                h[c] = floor[c]
            elif c in jam:
                h[c] = 11
            elif c in gorge:
                h[c] = 1
            elif c in lake:
                h[c] = 10
            elif x >= 12:
                h[c] = 16 if (z < 5 or z > 16) and x >= 16 else 12
            else:
                h[c] = 12 if z < 4 or z > 15 else 13
    h = merge(h, set(floor) | lake | gorge | jam)
    lake = {c for c in lake if h[c] == 10}
    gorge = {c for c in gorge if h[c] == 1}
    H.skin = {c: Blocks.STONE for c in lake | gorge}
    H.skin.update({c: Blocks.WOOD for c in jam | {c for c in floor if c in grow(jam, 0)}})
    bare_faces(h, H.skin, set(floor) | lake | gorge | jam)
    H.h, H.way = h, set(road)
    H.water = [(sorted(lake), "c_pc_water10"), (sorted(gorge), "c_pc_water1")]
    H.hangs = [("c_pc_fall_lo", 12, z, 1) for z in (9, 10, 11) if (12, z) in gorge]
    for z in range(7, 13):
        H.fixed.append(("c_logjam", 11, z, 10, 1))
    on(H, "c_sawmill", 14, 4, 12, 5, 2)
    block_rect(H, 13, 3, 15, 5)
    H.props += [("c_tr_fallen", 16, 10, 0), ("c_tr_fallen", 18, 11, 1), ("c_gq_tent", 13, 14, 0), ("c_gq_tent", 15, 15, 0), ("c_brazier", 14, 13, 0),
                ("c_cart", 13, 7, 1), ("c_f_sacks", 6, 3, 0), ("c_q_blocks", 7, 17, 0)]
    for c in sorted(lake):                                                               # the drowned wood standing in the lake
        if M.hsh(name, "dw", *c) % 6 == 0:
            H.ats.append(("c_tree_dead", c[0], c[1], 10))
    grove(H, name, {c for c, lv in h.items() if lv in (12, 13, 16) and c not in floor and c not in grow(gorge | jam, 2)}, 7, ("cliff_pine", "c_tree_young", "c_tree_broad"), "bank")
    H.reeds = sorted(c for c in grow(lake, 1) if c not in lake and h.get(c) in (11, 12) and c not in road and M.hsh(name, "rd", *c) % 2 == 0)
    H.arena = (10, 15)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 14, 30, 6
    return H


# --------------------------------------------------------------------------------------------------------------- lavender grove
@plan("straight", "lavender_grove", 1, "The Still-House")
def still_house(s, name):
    """Story: the perfumers' still-house stands on the east crown, boiling lavender day and night; an arcade carries their walk from it
    over the road to the orchard on the west rise, and the whole hill below is planted in violet terraces down to the pickers' yard.
    Land: two crowns (17 east, 14 west) falling in broad curved terraces to 8; the road in the saddle, under the arch, down to 5."""
    H = new_plan(8)
    H.fixed = []
    road = lane([(10, 0), (10, 13), (9, 14), (9, 16), (10, 17), (10, 20)], [8, 8, 7, 6, 5])
    floor = verge(road, s)
    h = {}
    for x in range(W):
        for z in range(W):
            e = math.hypot(x - 17.5, (z - 5) * 0.75)
            w = math.hypot(x - 2, (z - 6) * 0.8)
            lv = 5 if z >= 16 else 8
            if e < 2.8:
                lv = 17
            elif e < 5.2:
                lv = max(lv, 14)
            elif e < 7.4:
                lv = max(lv, 11)
            elif e < 9.4:
                lv = max(lv, 8)
            if w < 3.6:
                lv = max(lv, 14)
            elif w < 5.6:
                lv = max(lv, 11)
            elif w < 7.6:
                lv = max(lv, 8)
            h[(x, z)] = floor.get((x, z), lv)
    for c in ((x, z) for x in range(16, 19) for z in range(3, 6)):
        h[c] = 17                                                                        # the still-house plot
    h = merge(h, set(floor))
    bare_faces(h, H.skin, floor)
    H.h, H.way = h, set(road)
    deck = [(x, 7) for x in range(W) if 3 <= x <= 16 and h[(x, 7)] < 14]
    for x, z in deck:
        H.cubes.append((x, 14, z, Blocks.STONE))
    H.walk = set(deck)
    H.fixed += [("c_lv_still", 17, 4, 17, 0), ("c_lv_arch", 10, 7, 14, 0)]
    block_rect(H, 16, 3, 18, 5)
    stair(H, (11, 13), (14, 13))
    stair(H, (17, 13), (17, 10))
    stair(H, (13, 6), (16, 6))                                                          # up to the still-house yard
    stair(H, (8, 10), (5, 10))
    stair(H, (6, 9), (3, 9))
    H.props += [("c_house_low", 17, 17, 3), ("c_house_cot", 3, 18, 1), ("c_cart", 13, 18, 1), ("c_gq_cart", 6, 17, 0),
                ("c_f_rack", 14, 17, 0), ("c_f_rack", 14, 19, 0), ("c_well", 6, 19, 0), ("c_f_casks", 15, 7, 0), ("c_f_sacks", 7, 16, 0)]
    block_rect(H, 16, 16, 18, 18)
    block_rect(H, 2, 17, 4, 19)
    used = set(H.way) | {c for c, _ in zip(H.block, H.block)} | {(p[1], p[2]) for p in H.props}
    stairs = set()
    for pts in H.stairs:
        stairs |= set(lane(list(pts), [0] * (len(pts) - 1)))
    for (x, z), lv in sorted(h.items()):                                                 # the lavender: rows on every terrace, an aisle in four
        if lv in (8, 11, 14) and (x, z) not in used | stairs and (x, z) not in floor and x % 4 != 3 and z != 7 and not (x <= 3 and z <= 5):
            H.ats.append((("c_flowers_a", "c_flowers_a", "c_flowers_b")[M.hsh(name, "lav", x, z) % 3], x, z, lv))
    grove(H, name, {c for c, lv in h.items() if lv == 14 and c[0] <= 3 and c[1] <= 5}, 3, ("c_tree_broad", "c_tree_young"), "orch")
    # the perfumers' work: racks on the terraces, the still's casks and wood, hives by the rows; cypresses at the terrace ends
    dress = [("c_f_rack", 5, 12, 1), ("c_f_rack", 19, 12, 1), ("c_woodstack", 15, 3, 1), ("c_f_casks", 15, 5, 0),
             ("c_f_sacks", 18, 7, 0), ("c_hives", 2, 13, 1), ("c_hives", 1, 11, 1), ("c_trellis", 4, 2, 0), ("c_f_crates", 15, 19, 1),
             ("cypress", 0, 6, 0), ("cypress", 0, 9, 0), ("cypress", 20, 9, 0), ("cypress", 20, 1, 0), ("cypress", 13, 0, 0),
             ("cypress", 6, 0, 0), ("cypress", 20, 14, 0), ("cypress", 0, 16, 0), ("c_boulder_a", 19, 20, 0), ("c_boulder_b", 0, 20, 1),
             ("c_boulder_a", 7, 14, 2), ("c_fern", 8, 13, 0), ("c_fern", 8, 3, 0)]
    for model, x, z, yaw in dress:
        if (x, z) not in floor and (x, z) not in stairs:
            H.props.append((model, x, z, yaw))
            H.ats = [a for a in H.ats if (a[1], a[2]) != (x, z)]
    H.arena = (10, 14)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "c_tree_young", 999, 30, 999
    return H


@plan("straight", "lavender_grove", 2, "The Windmill Ridge")
def windmill_ridge(s, name):
    """Story: a long ridge crosses the valley and catches every wind. Two mills stood on it; a storm took the west one, leaving a stone
    stump, and threw its sail across the cutting the road runs through, where the village laid planks on it for a footbridge. The great
    mill on the crag was spared: the miller's house is built into its foot, a ledge stair climbs the crag to it, and a sack hoist runs on
    a rope from its gallery down to the granary. Land: the ridge at 14 west to east, the crag rising sheer to 22 in the north-east; north,
    the miller's farm in the valley at 6; south, flower terraces falling in curves to the granary at 3.
    Brief: docs/decisions/exploration/2026-12-06-road-fixes-brief.md section 4, pushed 2026-12-07 (approved in chat). Stage 2 blockout:
    plain masses; c_great_mill, c_mill_stump, c_fallen_sail, c_flowers_a, c_flowers_b and c_sack_hoist (stage 3; the owner chose generic flowers over lavender)."""
    H = new_plan(6)
    H.fixed = []
    CRAG, TOP = (15, 6), 28

    def graded(pts, a, b):
        cells = list(lane(pts, [0] * (len(pts) - 1)))
        n = max(1, len(cells) - 1)
        return {c: a + round((b - a) * i / n) for i, c in enumerate(cells)}

    def ridge_z(x):                                                                       # the ridge's spine bends
        return 10.5 + 1.2 * math.sin(x / 3.3)

    h = {}
    for x in range(W):
        for z in range(W):
            d = z - ridge_z(x)
            if abs(d) <= 2.6:
                lv = 14                                                                    # the ridge's back
            elif d < 0:
                lv = 10 if d > -4.0 else 6                                                 # the north slope to the farm
            else:
                t = int((d - 2.6) / 1.6)                                                   # the flower terraces, 2 levels each
                lv = max(3, 12 - 2 * t)
            r = math.hypot(x - CRAG[0], z - CRAG[1])
            if r <= 3.0:
                lv = TOP                                                                   # the crag, a sheer column
            elif r <= 5.3:
                lv = max(lv, 18)                                                           # its shoulder
            h[(x, z)] = lv
    for x in range(1, 7):                                                                  # the west spur's knob, the stump's seat
        for z in range(8, 14):
            if math.hypot(x - 3.5, z - 10.5) <= 2.4:
                h[(x, z)] = 18 if math.hypot(x - 3.5, z - 10.5) <= 1.6 else 16
    # the ledge stair round the crag: from the ridge south of it, east and up round to the top
    ledge, last = [], None
    a0 = math.atan2(9.6 - CRAG[1], 13.4 - CRAG[0])
    for i in range(400):
        f = i / 399.0
        a = a0 - f * math.pi * 1.9
        c = (round(CRAG[0] + 3.9 * math.cos(a)), round(CRAG[1] + 3.9 * math.sin(a)))
        if c != last:
            if last and c[0] != last[0] and c[1] != last[1]:
                ledge.append((c[0], last[1]))
            ledge.append(c)
            last = c
    n = len(ledge) - 1
    ledge = {c: 15 + round(12 * i / n) for i, c in enumerate(ledge)}                       # 15 at the ridge to 27 under the top
    tail = max(ledge, key=ledge.get)
    north = graded([(10, 0), (10, 3), (9, 5), (9, 9), (10, 11), (10, 13)], 6, 10)            # up from the farm into the cutting
    south = graded([(10, 14), (6, 15), (6, 17), (13, 18), (13, 19), (10, 19), (10, 20)], 9, 3)   # down through the flowers
    road = {**north, **south}
    floor = verge(road, s)
    for c in s.reserved:
        floor[c] = 6 if c[1] < 10 else 3
    h.update(floor)
    h.update(ledge)
    sail = {(x, 12): 14 for x in range(7, 13) if (x, 12) in floor}                         # the fallen sail across the cutting (deck 14)
    keep = set(floor) | set(ledge)
    h = merge(h, keep)
    H.skin = {c: Blocks.ROAD for c in road}
    H.skin.update({c: Blocks.STONE for c in ledge})
    bare_faces(h, H.skin, keep)
    H.h, H.way = h, set(road) | set(ledge)
    for c in sail:
        H.cubes.append((c[0], 14, c[1], Blocks.WOOD))
    H.walk = set(sail)
    # the great mill and its hoist on the crag, the miller's house on its west foot; the stump on the spur; the fallen sail
    H.fixed += [("c_great_mill", CRAG[0], CRAG[1], TOP, 0), ("c_sack_hoist", CRAG[0], CRAG[1], TOP, 0),
                ("c_mill_stump", 3, 10, 18, 0), ("c_fallen_sail", 10, 12, 14, 0)]
    block_rect(H, CRAG[0] - 1, CRAG[1] - 1, CRAG[0] + 1, CRAG[1] + 1)                        # the great mill's foot
    block_rect(H, CRAG[0] - 3, CRAG[1] - 1, CRAG[0] - 2, CRAG[1] + 1)                        # the miller's house
    block_rect(H, 3, 10, 4, 11)                                                            # the stump
    # the granary at the foot of the lavender, the hoist's frame in its yard, carts waiting; the miller's farm in the north valley
    H.props += [("c_wm_granary", 17, 18, 0), ("c_gq_cart", 14, 17, 1), ("c_cart", 19, 15, 0), ("c_f_sacks", 15, 18, 0)]
    block_rect(H, 16, 17, 18, 19)
    H.block += [(16, 16)]
    # the farm in the open by the road, its yard fenced, nothing standing between it and the north edge
    farm = {(x, z) for x in range(0, 10) for z in range(0, 7)}
    H.props += [("c_house_cot", 6, 2, 1), ("c_well", 8, 5, 0), ("c_hives", 1, 4, 0), ("c_hives", 1, 6, 0), ("c_f_crates", 8, 1, 0),
                ("c_woodstack", 4, 1, 1), ("c_cart", 3, 5, 1), ("c_woodstack", 13, 1, 1), ("c_trellis", 16, 1, 0), ("c_f_sacks", 14, 2, 0)]
    H.props += [("c_fence", x, 7, 0) for x in range(2, 9)]
    block_rect(H, 5, 1, 7, 3)
    # the flower terraces: every terrace south of the ridge planted in rows, a gap here and there where the pickers walk
    for c, lv in sorted(h.items()):
        if c in floor or c in road or c in H.block or c in ledge or lv > 12 or lv < 4:
            continue
        if c[1] - ridge_z(c[0]) <= 2.6:
            continue
        k = M.hsh(name, "lav", *c)
        if k % 9:
            H.ats.append((("c_flowers_a", "c_flowers_a", "c_flowers_b")[k % 3], c[0], c[1], lv))
    # the north slope: a few trees and the farm's hedges; the ridge's back left open to the wind
    for c, lv in sorted(h.items()):
        if lv in (6, 10) and c[1] < ridge_z(c[0]) - 2.6 and c not in floor and c not in H.block and c not in farm and c[1] >= 4                 and M.hsh(name, "nt", *c) % 5 == 0:
            H.ats.append((("c_tree_broad", "c_tree_young")[M.hsh(name, "nk", *c) % 2], c[0], c[1], lv)); H.block.append(c)
    # the mill's yard on the crag: sacks at the door, crates by the house; the granary's yard: sacks and a woodstack; wildflowers on
    # the ridge's back where the wind keeps it short
    H.props += [("c_f_sacks", CRAG[0] + 1, CRAG[1] + 2, 0), ("c_f_crates", CRAG[0] - 1, CRAG[1] + 2, 1), ("c_f_sacks", 13, 19, 1),
                ("c_woodstack", 19, 19, 0)]
    for c, lv in sorted(h.items()):
        if lv == 14 and c not in floor and c not in H.block and c not in ledge and M.hsh(name, "rf", *c) % 4 == 0:
            H.ats.append(("c_wf_ferns" if M.hsh(name, "rk", *c) % 3 == 0 else "c_flowers_b", c[0], c[1], lv))
    H.arena = (9, 16)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "c_tree_young", 999, 30, 999
    return H


@plan("straight", "lavender_grove", 3, "Lone Tree Hill")
def lone_tree_hill(s, name):
    """Story: the farmers have ploughed every slope round the old tree and never dared cut it. Fields of lavender, wheat and green
    follow the curves of three round hills, hedges between them; the road winds through the dip. Picks (Pinterest, 2026-12-07):
    terraced hill, patchwork fields, great tree on the crown. Land: valley 5-7; hills to 15 (north-east), 13 (west), 10 (north-west)."""
    H = new_plan(6)
    H.fixed = []
    road = lane([(10, 0), (10, 2), (8, 5), (8, 9), (11, 12), (12, 15), (10, 18), (10, 20)], [7, 7, 6, 6, 6, 5, 5])
    floor = verge(road, s)
    hills = [(16, 6, 15, 2.2), (2, 13, 13, 2.4), (2, 2, 10, 2.2), (19, 18, 9, 2.0)]        # centre x, z, crown level, crown radius
    h, ring = {}, {}
    for x in range(W):
        for z in range(W):
            c = (x, z)
            lv, tag = (5 if z >= 13 else 6), (9, 0, 0)
            for i, (cx, cz, top, r) in enumerate(hills):
                d = math.hypot(x - cx, z - cz) + 1.8 * (_vn(name, "d%d" % i, x, z, 5, 5) - 0.5)
                k = max(0, int(math.ceil((d - r) / 2.1)))
                if top - 2 * k > lv:
                    lv, tag = top - 2 * k, (i, k, int((math.atan2(z - cz, x - cx) + math.pi) / 1.05))
            h[c], ring[c] = floor.get(c, lv), tag
    h = merge(h, set(floor))
    for c in ((x, z) for x in range(14, 19) for z in range(4, 9)):                   # the crown, flat round the tree
        h[c] = 15
    track = set()
    for pts in ([(9, 10), (12, 11), (15, 11), (17, 10), (17, 8)], [(10, 13), (7, 13), (5, 12), (2, 13)],
                [(9, 3), (6, 3), (2, 2)], [(10, 2), (13, 2), (15, 3), (16, 3), (16, 4)], [(12, 17), (15, 18), (19, 18)]):                # the farm tracks up the hills
        cells = list(lane(pts, [0] * (len(pts) - 1)))
        lv, hi = h[cells[0]], h[cells[-1]]
        for c in cells[1:]:
            if c in floor:
                lv = h[c]
                track.add(c)                                                           # (kept clear of stones)
                continue
            lv += (hi > lv) - (hi < lv)
            h[c] = lv
            track.add(c)
    H.skin = {}
    bare_faces(h, H.skin, set(floor) | track, drop=99)               # turf everywhere: no grey rock
    H.h, H.way = h, set(road) | track
    H.earth = set(h)                                                                    # make() must not rock-face the hills
    H.fixed.append(("c_lv_greattree", 16, 6, hi, 0))
    block_rect(H, 15, 5, 17, 7)
    skip = set(floor) | track | {(x, z) for x in range(15, 18) for z in range(5, 8)} | {c for c, v in H.skin.items() if v == Blocks.STONE}
    for c in sorted(h):                                                                 # the patchwork: one crop per field
        if c in skip:
            continue
        x, z = c
        i, k, sec = ring[c]
        cx, cz = hills[i][:2] if i < 9 else (10, 10)
        if i < 9:                                                                       # a whole contour band is one field
            along = 0 if abs(z - cz) > abs(x - cx) else 1
            crop = ("wheat", "flower")[(k + i) % 2] if k else "green"
        else:                                                                           # the valley: broad plots, hedged
            along = 0
            crop = ("flower", "wheat", "flower", "green")[(2 * (x > 10) + (z // 7)) % 4]
            if z % 7 == 6:
                H.fixed.append(("c_lv_hedge", x, z, h[c], 0))
                continue
        if crop == "flower":
            H.fixed += [(m, x, z, h[c], 0) for m in ("c_flowers_a", "c_flowers_b")]    # both: a full bed
        elif crop == "wheat":
            H.fixed.append(("c_lv_wheat", x, z, h[c], along))
    for model, x, z, yaw in (("c_cart", 13, 17, 0), ("c_lv_sheaf", 12, 18, 0), ("c_lv_sheaf", 13, 19, 1), ("c_lv_sheaf", 6, 6, 0),
                             ("c_hives", 5, 17, 0), ("c_tree_young", 6, 1, 0), ("c_tree_broad", 18, 14, 1), ("c_tree_young", 0, 19, 2),
                             ("c_tree_young", 20, 12, 3), ("c_fence", 7, 10, 1), ("c_fence", 7, 11, 1), ("c_fence", 13, 12, 1), ("c_fence", 13, 13, 1)):
        if (x, z) not in floor and (x, z) not in track:
            H.props.append((model, x, z, yaw))
            H.fixed = [f for f in H.fixed if (f[1], f[2]) != (x, z) or f[0] == "c_lv_greattree"]
    H.arena = (10, 13)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 999, 30, 999
    return H


# ------------------------------------------------------------------------------------------------- ruined hill, village basin
# Briefs approved by the owner 2026-12-07 ("build all six"); picks in the session notes, straight_road_picks.md. Stage 2 blockout.
def ground(s, road, zone, r=1, keep=()):
    """Heights from `zone(x, z)`, the road and its verge laid over them; returns (h, floor)."""
    floor = verge(road, s, r)
    h = {(x, z): floor.get((x, z), zone(x, z)) for x in range(W) for z in range(W)}
    return merge(h, set(floor) | set(keep)), floor


def finish(H, h, road, floor, skin=None, keep=()):
    H.skin = dict(skin or {})
    bare_faces(h, H.skin, set(floor) | set(keep))
    H.h, H.way = h, set(road)
    H.fixed = getattr(H, "fixed", [])
    H.vines = False


def scatter(H, name, cells, models, every, salt):
    for c in sorted(cells):
        if c in H.h and c not in H.way and c not in H.block and M.hsh(name, salt, *c) % every == 0:
            H.props.append((models[M.hsh(name, salt + "k", *c) % len(models)], c[0], c[1], M.hsh(name, salt + "y", *c) % 4))


@plan("straight", "ruined_hill", 1, "The Broken Gate")
def broken_gate(s, name):
    """A hillfort stormed and never rebuilt. The road climbs the south slope, crosses the ditch and passes through the gate on the
    crown: one tower stands, the other has fallen into the ditch. The curtain wall's west stretch is walked, by a flight."""
    H = new_plan(4)
    H.fixed = []
    road = lane([(10, 20), (10, 18), (14, 17), (14, 14), (8, 13), (8, 11), (10, 10), (10, 4), (10, 0)], [4, 5, 6, 7, 8, 9, 9, 8])

    def zone(x, z):
        if z in (6, 7) and (x <= 4 or x >= 17):
            return 14                                                                   # the curtain wall
        if x >= 18 and z <= 4:
            return 17
        if x <= 2 and z <= 3:
            return 13
        if z <= 3:
            return 8
        if z <= 10:
            return 9                                                                    # the crown
        if z <= 12:
            return 5                                                                    # the ditch
        if x >= 18:
            return 9
        return 6 if z <= 15 else 4

    h, floor = ground(s, road, zone)
    wall = {(x, z) for x in range(W) for z in (6, 7) if x <= 4 or x >= 17}
    finish(H, h, road, floor, {c: Blocks.STONE for c in wall})
    for x in (0, 2, 4, 18, 20):
        H.cubes.append((x, 15, 6, Blocks.STONE))                                        # merlons
    H.fixed += [("c_rh_gate", 10, 7, 9, 0), ("c_rh_tower", 6, 7, 9, 0), ("c_rh_stump", 14, 7, 9, 0), ("c_rh_fallen", 17, 9, 9, 2)]
    block_rect(H, 5, 6, 7, 8)
    block_rect(H, 8, 7, 9, 7)
    block_rect(H, 11, 7, 15, 7)
    block_rect(H, 13, 6, 15, 8)
    block_rect(H, 14, 8, 19, 10)
    scatter(H, name, {(x, z) for x in range(11, 20) for z in (9, 10, 12)}, ("c_scree_a", "c_boulder_a", "c_scree_b"), 4, "fall")
    scatter(H, name, {(x, z) for x in range(0, 8) for z in (11, 12)}, ("c_scree_a", "c_boulder_b"), 6, "dit")
    scatter(H, name, {(x, z) for x in range(W) for z in range(18, W) if abs(x - 10) > 3}, ("c_tree_dead", "c_boulder_a"), 9, "slope")
    scatter(H, name, {(x, z) for x in range(W) for z in range(0, 3) if abs(x - 10) > 2}, ("cliff_pine",), 5, "north")
    stair(H, (6, 10), (1, 10), (1, 7))
    # the siege never cleared away: the ram short of the gate, a wrecked engine, stakes before the ditch, ladders, graves
    dress(H, name, [("c_ram", 6, 15, 1), ("c_catapult", 16, 18, 0), ("c_cw_stakes", 3, 13, 0), ("c_cw_stakes", 4, 13, 0),
                    ("c_cw_stakes", 16, 13, 0), ("c_wreck", 12, 15, 1), ("c_wreck", 5, 17, 2), ("c_ladder_lean", 3, 8, 0),
                    ("c_grave", 2, 18, 0), ("c_grave", 3, 19, 0), ("c_grave", 2, 20, 0), ("c_brazier", 8, 9, 0),
                    ("broken_wall_mid", 17, 4, 1), ("broken_wall_low", 17, 3, 1), ("broken_wall_low", 4, 4, 1)])
    tufts(H, name, {c for c, lv in H.h.items() if lv <= 6}, 7, "ditch")
    tufts(H, name, wall, 3, "wall", ("c_fern",))
    H.arena = (10, 15)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 40, 30, 9
    return H


@plan("straight", "ruined_hill", 2, "The Open Vaults")
def open_vaults(s, name):
    """The castle's floor fell into its own cellars. The road crosses the pit on the one surviving vault; a flight goes down each side
    to the cellar floor, where water has gathered. The great window wall still stands on the north-east rim."""
    H = new_plan(10)
    H.fixed = []
    road = lane([(10, 20), (10, 16), (8, 14), (8, 9), (11, 7), (11, 4), (10, 3), (10, 0)], [10] * 7)
    pit = {(x, z) for x in range(2, 18) for z in range(4, 17) if not (x < 4 and (z < 6 or z > 14)) and not (x > 15 and z > 14)}

    def zone(x, z):
        if (x, z) in pit:
            return 4
        if x <= 3 and z <= 2:
            return 15
        if x >= 19 and z >= 14:
            return 13
        return 10

    h, floor = ground(s, road, zone, keep=pit)
    pit -= set(floor)
    pools = {(x, z) for x in range(13, 17) for z in range(6, 10)} | {(x, z) for x in (3, 4, 5) for z in (10, 11, 12)}
    for c in pools:
        h[c] = 1
    finish(H, h, road, floor, {c: Blocks.STONE for c in pit | pools | grow(pit, 1) if c in h}, keep=pit)
    H.water = [(sorted(pools & pit), "c_pc_water3")]
    for x, z in sorted(pit):
        if z % 3 == 0 and (x - 1, z) in floor:
            H.fixed.append(("c_rh_vaultface", x, z, 4, 3))
        elif z % 3 == 0 and (x + 1, z) in floor:
            H.fixed.append(("c_rh_vaultface", x, z, 4, 1))
        elif x % 3 == 0 and z == 4:
            H.fixed.append(("c_rh_vaultface", x, z, 4, 0))
        elif x % 3 == 0 and z == 16:
            H.fixed.append(("c_rh_vaultface", x, z, 4, 2))
    H.fixed += [("c_rh_rib", 14, 14, 4, 0), ("c_rh_rib", 5, 7, 4, 0), ("m_gable", 15, 2, 10, 0), ("c_rh_stump", 4, 19, 10, 2),
                ("m_window_tall", 7, 2, 10, 0)]
    block_rect(H, 13, 2, 17, 2)
    block_rect(H, 3, 18, 5, 20)
    H.block += [(13, 14), (15, 14), (4, 7), (6, 7), (7, 2)]
    scatter(H, name, pit - pools, ("c_scree_a", "c_boulder_a", "c_scree_b"), 9, "pit")
    for c in sorted(pit - pools):
        if M.hsh(name, "fern", *c) % 5 == 0:
            H.ats.append(("c_wf_ferns", c[0], c[1], h[c]))
    scatter(H, name, {c for c in h if c not in pit and c not in floor and abs(c[0] - 10) > 4}, ("c_tree_dead", "cliff_pine"), 11, "rim")
    stair(H, (12, 12), (17, 12), (17, 9), (18, 9))
    stair(H, (6, 9), (2, 9), (2, 14), (1, 14))
    # the cellars' stores, found by whoever came down with a lamp; the great hall's walls broken to stumps above
    dress(H, name, [("c_f_casks", 11, 16, 0), ("c_f_casks", 12, 16, 1), ("c_f_crates", 14, 16, 0), ("c_f_chest", 15, 16, 0),
                    ("c_brazier", 11, 13, 0), ("c_f_crates", 3, 16, 0), ("c_f_casks", 4, 4, 1), ("c_f_sacks", 3, 5, 0),
                    ("broken_wall_mid", 1, 4, 1), ("broken_wall_low", 1, 5, 1), ("broken_wall_high", 1, 7, 1),
                    ("broken_wall_low", 19, 5, 1), ("broken_wall_mid", 19, 7, 1), ("broken_wall_low", 19, 11, 1),
                    ("broken_wall_mid", 13, 18, 0), ("broken_wall_low", 14, 18, 0), ("c_grave", 7, 18, 0)])
    for c in H.h:                                                                    # patches of the hall's paving still lie on the rim
        if c not in pit and c not in H.way and H.h[c] == 10 and _vn(name, "paving", c[0], c[1], 2, 2) > 0.62:
            H.skin[c] = Blocks.STONE
    H.arena = (10, 18)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 14, 30, 5
    return H


@plan("straight", "ruined_hill", 3, "The Stone Robbers")
def stone_robbers(s, name):
    """The titan keep, being eaten. Its great north wall still stands, pierced by two storeys of windows, a round tower at each end; the
    road leaves through its arch. The side walls are being taken down course by course, and what is left climbs in broad steps with a
    treadwheel crane on each. Villagers cart the stone off to their new houses. Owner, 2026-12-08: push it, extravagant."""
    H = new_plan(6)
    H.fixed = []
    road = lane([(10, 20), (10, 18), (8, 16), (8, 13), (10, 11), (10, 6), (10, 3), (10, 0)], [4, 5, 6, 6, 6, 6, 5])
    west = {(x, z): 20 if z <= 9 else 14 if z <= 11 else 10 for x in (2, 3, 4) for z in range(7, 16)}
    east = {(x, z): 14 if z <= 8 else 10 for x in (16, 17, 18) for z in range(7, 15)}
    wall = {**west, **east}

    def zone(x, z):
        if (x, z) in wall:
            return wall[(x, z)]
        if z <= 2:
            return 13 if x <= 2 or x >= 18 else 5
        if x >= 19:
            return 9
        if x <= 1:
            return 8 if z <= 12 else 6
        return 4 if z >= 18 else 6

    h, floor = ground(s, road, zone, keep=set(wall))
    finish(H, h, road, floor, {c: Blocks.STONE for c in wall}, keep=set(wall))
    H.fixed += [("c_rh_titanwall", 10, 5, 6, 0), ("c_rh_titantower", 3, 5, 6, 0), ("c_rh_titantower", 17, 5, 6, 0),
                ("c_rh_bigscaffold", 13, 3, 6, 2),
                ("c_rh_crane", 17, 13, 10, 1), ("c_rh_crane", 3, 14, 10, 3)]
    block_rect(H, 2, 4, 8, 6)
    block_rect(H, 12, 4, 18, 6)
    block_rect(H, 2, 13, 3, 15)
    block_rect(H, 12, 3, 14, 3)
    block_rect(H, 17, 12, 18, 14)
    ladder(H, (15, 13), (16, 13))
    ladder(H, (17, 9), (17, 8))
    ladder(H, (5, 13), (4, 13))
    ladder(H, (3, 12), (3, 11))
    foot = {low for low, *_ in H.ladders}
    for (x, z), lv in sorted(h.items()):                                             # window bays and pilasters on every masonry face
        for (dx, dz), yaw in (((-1, 0), 3), ((1, 0), 1), ((0, -1), 0), ((0, 1), 2)):
            n = (x + dx, z + dz)
            if n in wall and (x, z) not in foot and (x, z) not in floor:
                for base in range(lv, wall[n] - 5, 6):
                    H.fixed.append(("c_rh_bay", x, z, base, yaw))
    for x, z in sorted(wall):                                                        # the ragged course along each step's outer edge
        if x in (2, 18) and z % 2:
            H.cubes.append((x, wall[(x, z)] + 1, z, Blocks.STONE))
    for x in range(5, 16):                                                           # the keep's floor, trodden to rubble and chips
        for z in range(8, 17):
            if (x, z) not in H.way and _vn(name, "trod", x, z, 2, 2) > 0.45:
                H.skin[(x, z)] = Blocks.DRY if _vn(name, "chip", x, z, 2, 2) > 0.4 else Blocks.STONE
    dress(H, name, [("c_q_blocks", 13, 10, 0), ("c_q_blocks", 14, 15, 1), ("c_q_blocks", 6, 9, 0), ("c_cart", 12, 14, 1),
                    ("c_cart", 6, 17, 0), ("c_q_blocks", 13, 17, 1), ("c_f_anvil", 6, 12, 0), ("c_f_table", 5, 11, 0),
                    ("c_brazier", 12, 9, 0), ("c_woodstack", 5, 9, 1), ("c_f_casks", 14, 8, 0), ("c_f_sacks", 7, 8, 0),
                    ("c_vb_logs", 6, 19, 0), ("broken_wall_mid", 14, 18, 0), ("broken_wall_low", 15, 18, 0)])
    H.props.append(("c_mw_hut", 17, 17, 1))
    block_rect(H, 16, 16, 18, 18)
    house(H, "c_house_cot", 2, 18, 3, 3)
    scatter(H, name, {(x, z) for x in (13, 14, 15) for z in (11, 12, 13)} | {(x, 15) for x in (5, 6)},
            ("c_scree_a", "c_scree_b", "c_boulder_a"), 3, "spoil")
    scatter(H, name, {(x, z) for x in range(W) for z in range(0, 3) if abs(x - 10) > 2}, ("cliff_pine", "c_tree_young"), 3, "north")
    tufts(H, name, set(wall), 5, "wall", ("c_fern", "c_wf_ferns"))
    tufts(H, name, {c for c, lv in h.items() if lv <= 6}, 8, "yard")
    H.arena = (9, 13)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 40, 30, 9
    return H


def dress(H, name, items):
    """Story pieces (model, x, z, yaw) on the plan's own ground; a piece never lands on the road."""
    for model, x, z, yaw in items:
        assert (x, z) not in H.way, "%s: %s on the road at %s" % (name, model, (x, z))
        H.props.append((model, x, z, yaw))


def tufts(H, name, cells, every, salt, models=("c_wf_ferns", "c_fern", "c_flowers_a")):
    """Low growth that blocks nothing."""
    taken = {(p[1], p[2]) for p in H.props}
    for c in sorted(cells):
        if c in H.h and c not in H.way and c not in H.block and c not in taken and M.hsh(name, salt, *c) % every == 0:
            H.ats.append((models[M.hsh(name, salt + "k", *c) % len(models)], c[0], c[1], H.h[c]))


def fields(H, name, cells):
    """Strips of wheat and green between dry walls."""
    for x, z in sorted(cells):
        if z % 5 == 0:
            sow(H, name, "c_cm_wall", x, z)
        else:
            sow(H, name, "c_flowers_b" if H.h[(x, z)] == 7 and z // 5 % 2 else "c_lv_wheat", x, z)


@plan("straight", "village_basin", 1, "The Tithe Barn")
def tithe_barn(s, name):
    """Harvest week. The road comes down the side of the bowl between wheat terraces, through the yard of the great tithe barn, and
    climbs out again."""
    H = new_plan(3)
    H.fixed = []
    road = lane([(10, 20), (10, 18), (8, 16), (8, 14), (8, 12), (9, 10), (7, 8), (8, 5), (10, 3), (10, 0)], [6, 5, 4, 3, 3, 3, 4, 5, 6])

    def zone(x, z):
        edge = min(x, W - 1 - x)
        end = min(z, W - 1 - z)
        if edge <= 1:
            return 11 if z <= 9 else 9
        if edge <= 3 or end <= 1:
            return 7
        if edge <= 5 and x < 10 or end <= 3 or x >= 18:
            return 5
        return 3

    h, floor = ground(s, road, zone)
    finish(H, h, road, floor, {c: Blocks.GRASS for c in h}, keep=set(h))
    H.fixed.append(("c_vb_barn", 13, 9, 3, 1))
    block_rect(H, 10, 7, 16, 11)
    H.props += [("c_cart", 11, 14, 0), ("c_lv_sheaf", 13, 13, 0), ("c_lv_sheaf", 14, 13, 0), ("c_lv_sheaf", 13, 14, 0),
                ("c_f_sacks", 10, 12, 0), ("c_f_casks", 17, 12, 1), ("c_woodstack", 15, 5, 0), ("c_hives", 16, 15, 1), ("c_well", 12, 4, 0)]
    fields(H, name, {c for c, lv in h.items() if (lv in (5, 7) and (c[0] <= 5 or c[0] >= 16)) or (11 <= c[0] <= 17 and 14 <= c[1] <= 17)})
    for x in range(9, 18):                                                           # the threshing floor before the barn
        for z in range(12, 14):
            H.skin[(x, z)] = Blocks.DRY
    dress(H, name, [("c_vb_stack", 15, 15, 0), ("c_vb_stack", 16, 17, 1), ("c_vb_stack", 12, 17, 2), ("c_cart", 16, 13, 1),
                    ("c_lv_sheaf", 10, 13, 0), ("c_lv_sheaf", 12, 5, 0), ("c_f_sacks", 11, 5, 0), ("c_f_table", 6, 12, 1),
                    ("c_f_casks", 6, 13, 0), ("c_fence", 11, 18, 0), ("c_fence", 12, 18, 0)])
    for x, z, g in ((3, 3, 7), (17, 3, 5)):
        on(H, "c_house_cot", x, z, h[(x, z)], 3, 0)
        for c in ((x + dx, z + dz) for dx in (-1, 0, 1) for dz in (-1, 0, 1)):
            H.block.append(c)
            h[c] = h[(x, z)]
    scatter(H, name, {c for c, lv in h.items() if lv >= 9}, ("c_tree_broad", "c_tree_young", "c_tree_young"), 4, "rim")
    stair(H, (14, 12), (17, 12), (17, 11))
    H.arena = (9, 13)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "c_tree_young", 16, 30, 4
    return H


def house(H, model, x, z, base, yaw=0, r=1):
    """A village house on a level plot."""
    lv = H.h[(x, z)]
    for c in ((x + dx, z + dz) for dx in range(-r, r + 1) for dz in range(-r, r + 1)):
        if c in H.h and c not in H.way:
            H.h[c] = lv
            H.block.append(c)
    on(H, model, x, z, lv, base, yaw)


@plan("straight", "village_basin", 2, "The Pond Green")
def pond_green(s, name):
    """Market day at the water market: the great market hall stands in the pond with its red roof and bell turret, ringed by its quay;
    two falls pour off the north cliff beside the mill wheel; the old oak holds its own islet; the village climbs the west bank.
    Owner, 2026-12-08: push it, extravagant."""
    H = new_plan(4)
    H.fixed = []
    road = lane([(10, 20), (10, 18), (6, 16), (6, 5), (10, 3), (10, 0)], [6, 5, 4, 5, 6])
    quay = {(x, z) for x in range(9, 20) for z in range(7, 16)}
    causeway = {(x, z) for x in (8, 9) for z in (10, 11, 12)}
    islet = {(x, z) for x in (12, 13) for z in range(16, 20)}                         # the jetty off the quay

    def zone(x, z):
        if (x, z) in quay or (x, z) in causeway or (x, z) in islet:
            return 4
        if x >= 8 and 5 <= z:
            return 3                                                                 # the pond
        if x >= 11 and z <= 4:
            return 12                                                                # the cliff the falls come over
        if x <= 1:
            return 11 if z <= 12 else 9
        if x <= 3:
            return 8 if z <= 18 else 6
        if z <= 2:
            return 7
        return 5 if z >= 17 else 4

    h, floor = ground(s, road, zone, keep=quay | causeway | islet)
    water = {c for c, lv in h.items() if lv == 3}
    finish(H, h, road, floor, {c: Blocks.STONE for c in water | quay | causeway if c not in floor}, keep=water | quay | causeway)
    H.water = [(sorted(water), "c_pc_water3")]
    H.fixed += [("c_vb_market", 14, 11, 4, 0), ("c_lv_fall8", 13, 5, 4, 0), ("c_lv_fall8", 14, 5, 4, 0), ("c_mw_wheel", 18, 5, 3, 0),
                ("c_lv_greattree", 18, 2, 12, 0)]
    block_rect(H, 10, 8, 18, 14)
    H.fixed += [("c_boat", 11, 19, 4, 0), ("c_boat", 16, 18, 4, 1), ("c_boat", 19, 17, 4, 0), ("c_boat", 14, 17, 4, 1)]
    H.block += [(18, 2), (17, 2), (19, 2), (18, 3)]
    for x, z in sorted(water - islet):
        if (x, z) not in ((11, 19), (16, 18), (19, 17), (14, 17), (13, 5), (14, 5), (18, 5)) and M.hsh(name, "lily", x, z) % 4 == 0:
            H.fixed.append(("c_vb_lily", x, z, 4, M.hsh(name, "lyaw", x, z) % 4))
    for x, z in sorted(quay | causeway):
        if (x, z) in H.way:
            continue
        for (dx, dz), yaw in (((0, 1), 0), ((0, -1), 2), ((1, 0), 3), ((-1, 0), 1)):
            if (x + dx, z + dz) in water:
                H.fixed.append(("c_vb_rail", x, z, 4, yaw))
    for x, z in sorted(islet):
        for (dx, dz), yaw in (((1, 0), 3), ((-1, 0), 1), ((0, 1), 0)):
            if (x + dx, z + dz) in water:
                H.fixed.append(("c_vb_rail", x, z, 4, yaw))
    for x, z in sorted(causeway | islet):
        H.fixed.append(("c_vb_plank", x, z, 4, 0))
    for x, z, model, base, yaw in ((2, 3, "c_house_cot", 3, 3), (2, 9, "c_house_shop", 3, 3), (2, 15, "c_house_low", 3, 3),
                                   (13, 1, "c_house_low", 3, 0)):
        house(H, model, x, z, base, yaw)
    H.fixed += [("c_vb_bunting", 12, 15, 4, 0), ("c_vb_bunting", 16, 15, 4, 0), ("c_vb_bunting", 9, 8, 4, 1)]
    dress(H, name, [("c_stall_bread", 19, 9, 3), ("c_stall_cloth", 19, 13, 3), ("c_f_casks", 19, 15, 0), ("c_f_crates", 9, 14, 0),
                    ("c_f_sacks", 9, 15, 0), ("c_well", 5, 18, 0), ("c_cart", 13, 20, 1),
                    ("c_washing", 3, 12, 1), ("c_hives", 3, 19, 1), ("c_stall_cloth", 8, 19, 3), ("c_f_crates", 8, 20, 0), ("c_f_casks", 4, 17, 1), ("c_stall_bread", 4, 6, 1), ("c_f_table", 8, 1, 0)])
    scatter(H, name, {c for c, lv in h.items() if lv >= 9 and c[0] <= 1}, ("c_tree_broad", "c_tree_young", "c_tree_tall"), 3, "rim")
    scatter(H, name, {(x, z) for x in range(11, W) for z in (0, 3, 4) if x not in (13, 14)}, ("c_tree_young", "c_tree_broad", "cliff_pine"), 3, "crag")
    tufts(H, name, {c for c, lv in h.items() if lv in (4, 5, 8, 12) and c not in quay}, 5, "green", ("c_flowers_a", "c_flowers_b", "c_fern"))
    H.reeds = sorted(c for c in grow(water, 1) if c not in water and c not in quay and h.get(c) == 4 and c not in H.way and M.hsh(name, "rd", *c) % 2 == 0)
    for z in (6, 12):
        ladder(H, (4, z), (3, z))                                                    # up the west bank to the houses
    H.arena = (6, 11)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "c_tree_young", 40, 30, 9
    return H


@plan("straight", "village_basin", 3, "The Raising")
def raising(s, name):
    """The great hall burned; a bigger one is going up across the street. West stand the old one's stone gable and charred ribs, walked
    among. East rises the new hall, three storeys, roofed in red to the north and bare rafters to the south, a scaffold walk along its
    face; sheer-legs straddle the road with its ridge beam swinging. Owner, 2026-12-08: push it, extravagant."""
    H = new_plan(4)
    H.fixed = []
    road = lane([(10, 20), (10, 17), (9, 15), (9, 6), (10, 3), (10, 0)], [6, 5, 4, 5, 6])

    def zone(x, z):
        if x <= 0 or x >= 20:
            return 10
        if z <= 2:
            return 7
        return 5 if z >= 18 else 4

    h, floor = ground(s, road, zone)
    finish(H, h, road, floor)
    for x in range(1, 8):
        for z in range(4, 17):
            H.skin[(x, z)] = Blocks.DRY if M.hsh(name, "scorch", x, z) % 3 else Blocks.STONE
    for x in range(11, 20):
        for z in range(3, 18):
            if M.hsh(name, "mud", x, z) % 3 == 0:
                H.skin[(x, z)] = Blocks.DRY
    H.fixed += [("c_vb_greathall", 15, 10, 4, 0), ("c_vb_burnthall", 4, 10, 4, 0), ("c_vb_gantry", 9, 10, 4, 0)]
    block_rect(H, 12, 5, 18, 15)
    block_rect(H, 1, 4, 7, 4)
    H.block += [(x, z) for x in (1, 7) for z in (6, 8, 10, 13, 15)] + [(5, 14), (5, 13), (7, 8), (7, 12), (11, 8), (11, 12)]
    for z in range(5, 15):
        H.cubes.append((11, 12, z, Blocks.WOOD))
    H.walk = {(11, z) for z in range(5, 15)}
    H.h[(11, 15)] = 4
    ladder(H, (11, 15), (11, 14), 12)
    dress(H, name, [("c_vb_logs", 13, 17, 0), ("c_vb_logs", 16, 17, 0), ("c_vb_logs", 18, 19, 1), ("c_woodstack", 19, 8, 1),
                    ("c_woodstack", 19, 13, 1), ("c_cart", 12, 18, 1), ("c_f_table", 16, 3, 0), ("c_f_crates", 14, 16, 0),
                    ("c_f_casks", 19, 5, 0), ("c_brazier", 11, 17, 0), ("c_f_sacks", 18, 16, 0),
                    ("c_f_chest", 3, 12, 1), ("c_f_bed", 3, 8, 0), ("c_wt_ashes", 4, 7, 0), ("c_wt_ashes", 5, 11, 1), ("c_wt_ashes", 2, 15, 0),
                    ("c_f_crates", 3, 18, 0), ("c_f_sacks", 4, 18, 0), ("c_cart", 6, 18, 0)])
    for x, z, model in ((3, 1, "c_house_cot"), (6, 1, "c_house_low"), (14, 1, "c_house_shop"), (18, 1, "c_house_cot")):
        house(H, model, x, z, 3)
    scatter(H, name, {c for c, lv in h.items() if lv >= 10}, ("c_tree_broad", "c_tree_young", "c_tree_dead"), 4, "rim")
    scatter(H, name, {(x, z) for x in range(1, 8) for z in (19, 20)}, ("c_tree_young", "c_tree_broad"), 3, "orchard")
    tufts(H, name, {c for c, lv in h.items() if c[1] >= 16 or c[1] <= 3}, 5, "green", ("c_flowers_a", "c_flowers_b", "c_fern"))
    H.arena = (9, 11)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "c_tree_young", 40, 30, 9
    return H


# ------------------------------------------------------------------------------------------------- river valley bridges
# Briefs approved by the owner 2026-12-08 ("build all three"). The road is solid ground (exits join on the ground), so each bridge
# is a solid causeway with its arches, piers and timbering hung on the faces.
def water_cells(H, h, cells, floor, model="c_pc_water3"):
    H.water.append((sorted(c for c in cells if c not in floor), model))


def greenery(H, name, water, built=(), clear=(), mid=3):
    """The valley's planting, as dense as the showcase scenes: every height has its own wood, ferns and flowers on all the free ground."""
    land = {c for c in H.h if c not in water and c not in built and c not in H.way and c not in H.block}
    grove(H, name, {c for c in land if H.h[c] >= 13 and c not in clear}, 2, ("cliff_pine", "cliff_pine", "c_tree_broad", "c_tree_tall"), "high")
    grove(H, name, {c for c in land if 7 <= H.h[c] <= 12 and min(abs(c[0] - w[0]) + abs(c[1] - w[1]) for w in H.way) > 1 and c not in clear}, mid, ("c_tree_broad", "c_tree_young", "cliff_pine", "c_tree_tall"), "mid")
    grove(H, name, {c for c in land if H.h[c] <= 6 and abs(c[0] - 10) > 2}, 5, ("c_tree_willow", "c_tree_young"), "low")
    tufts(H, name, land, 2, "green", ("c_fern", "c_wf_ferns", "c_flowers_a", "c_flowers_b", "c_fern"))
    H.drape = True


@plan("bridge", "river_valley", 1, "The Bridge Gate")
def bridge_gate(s, name):
    """The town barred this crossing: a fortified gate tower stands mid-bridge, facing the traveller, with the town stacked up the
    crags behind it. The river falls in from the west and slides out east; fishers keep a landing under the south arches."""
    H = new_plan(7)
    H.fixed = []
    road = lane([(10, 20), (10, 19), (13, 18), (13, 16), (10, 16), (10, 15), (10, 14), (10, 13), (10, 12), (10, 8), (10, 7), (10, 6),
                 (10, 5), (14, 5), (16, 4), (16, 2), (13, 1), (10, 1), (10, 0)],
                [5, 5, 6, 7, 7, 8, 9, 10, 10, 9, 8, 7, 7, 8, 9, 10, 11, 11])
    span = {(x, z): road[(10, z)] for x in range(8, 13) for z in range(6, 15)}
    cols = {0: (8, 10), 1: (8, 10), 2: (7, 11), 3: (7, 11), 4: (7, 12), 5: (6, 13), 14: (7, 14), 15: (8, 14), 16: (8, 13),
            17: (9, 13), 18: (10, 14), 19: (11, 15), 20: (11, 15)}
    cols.update({x: (6, 14) for x in range(6, 14)})
    river = {(x, z) for x, (a, b) in cols.items() for z in range(a, b + 1)}
    upper = {c for c in river if c[0] <= 2}
    lip = {(3, z) for z in (8, 9, 10)}
    quay = {(3, 13), (4, 13), (3, 14), (4, 14), (5, 14), (4, 15), (5, 15)}
    ledge = {c for c in grow(river, 2) - river - quay - set(span) if 3 <= c[0] <= 18 and _vn(name, "ledge", c[0], c[1], 3, 3) > 0.5}

    def zone(x, z):
        if (x, z) in span:
            return span[(x, z)]
        if (x, z) in upper:
            return 8
        if (x, z) in lip:
            return 4
        if (x, z) in quay:
            return 4
        if (x, z) in river:
            return 3
        a, b = cols[x]
        if z < a:                                                                    # the town side
            if x <= 3:
                return 22 if z <= 2 else 18 if z <= 4 else 13
            if x <= 7:
                return 19 if z <= 1 else 15 if z <= 3 else 11
            if x <= 12:
                return 13 if z <= 1 else 10 if z <= 3 else 7
            if x <= 17:
                return 13 if z <= 1 else 10 if z <= 3 else 7
            return 21 if z <= 2 else 17 if z <= 5 else 13
        if (x, z) in ledge:
            return 4
        if x <= 1:
            return 15 if z <= 13 else 12 if z <= 16 else 9
        if x == 2:
            return 11 if z <= 14 else 9 if z <= 17 else 7
        if x >= 19:
            return 12 if z <= 17 else 8
        if x >= 17:
            return 9 if z <= 17 else 6
        return 7 if z >= 19 and x <= 7 else 5

    h, floor = ground(s, road, zone, keep=river | set(span) | quay)
    water = {c for c in river - upper - lip if h[c] == 3}
    finish(H, h, road, floor, {c: Blocks.STONE for c in river | set(span) | quay | ledge if c not in floor}, keep=river | set(span) | quay)
    water_cells(H, h, water, floor)
    water_cells(H, h, upper, floor, "c_pc_water8")
    H.fixed += [("c_br_gate", 10, 10, 10, 0), ("c_br_humpside", 7, 10, 3, 1), ("c_br_humpside", 13, 10, 3, 3),
                ("c_boat", 4, 10, 4, 0), ("c_boat", 5, 12, 4, 1), ("c_boat", 16, 10, 4, 1), ("c_boat", 18, 13, 4, 0)]
    H.fixed += [("c_lv_fall5", 3, z, 4, 3) for z in (8, 9, 10)]
    block_rect(H, 3, 8, 3, 10)
    block_rect(H, 8, 9, 9, 11)
    block_rect(H, 11, 9, 12, 11)
    H.block += [(7, z) for z in range(6, 15)]
    for x, z in sorted(quay):
        H.fixed.append(("c_vb_plank", x, z, 4, 0))
        if (x, z - 1) in water:
            H.fixed.append(("c_vb_rail", x, z, 4, 2))
    stair(H, (5, 15), (6, 15), (6, 17), (9, 17))
    house(H, "c_house_cot", 2, 2, 3)
    house(H, "c_house_shop", 6, 3, 3)
    house(H, "c_house_low", 13, 3, 3)
    house(H, "c_house_cot", 19, 4, 3)
    house(H, "c_house_back", 3, 19, 5)
    house(H, "c_house_shop", 16, 18, 3)
    dress(H, name, [("broken_wall_high", 8, 3, 0), ("broken_wall_mid", 9, 3, 0), ("broken_wall_low", 11, 3, 0), ("c_stall_bread", 8, 5, 0),
                    ("c_brazier", 12, 4, 0), ("c_f_casks", 3, 13, 0), ("c_f_crates", 5, 14, 0), ("c_f_sacks", 8, 18, 0),
                    ("c_cart", 14, 16, 1), ("c_woodstack", 7, 20, 0), ("c_washing", 7, 19, 0), ("c_q_blocks", 14, 20, 0)])
    for c in sorted(water):
        if c[0] in (4, 6, 15, 17, 19) and M.hsh(name, "rock", *c) % 5 == 0:
            H.fixed.append(("c_boulder_a", c[0], c[1], 3, M.hsh(name, "ry", *c) % 4))
    greenery(H, name, water | upper | lip, set(span) | quay)
    H.reeds = sorted(c for c in ledge if M.hsh(name, "rd", *c) % 2 == 0)
    H.arena = (10, 17)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 6, 30, 3
    return H


@plan("bridge", "river_valley", 2, "The Mended Span")
def mended_span(s, name):
    """The old viaduct strides a deep gorge from crag to crag, its middle fallen and patched with timber. The river springs from under
    the north cliff, drops into the gorge and runs out south. The road climbs the west terraces, crosses, and climbs on over the falls'
    head. Rebuilt 2026-12-08 against aqueduct_2 and waterfall_1: landform first, terraced and planted at every level."""
    H = new_plan(6)
    H.fixed = []
    road = lane([(10, 20), (10, 18), (7, 18), (4, 17), (2, 16), (2, 14), (2, 13), (2, 12), (2, 11), (3, 10), (17, 10), (18, 9),
                 (18, 7), (18, 5), (18, 3), (18, 2), (13, 1), (10, 1), (10, 0)],
                [6, 6, 7, 8, 9, 10, 11, 12, 12, 12, 12, 13, 14, 14, 14, 14, 14, 14])
    rows = {3: (8, 13), 4: (7, 13), 5: (6, 15), 6: (5, 15), 7: (6, 16), 8: (5, 17), 9: (5, 17), 10: (5, 17), 11: (5, 17), 12: (5, 17),
            13: (7, 16), 14: (8, 16), 15: (10, 15), 16: (12, 15), 17: (12, 15), 18: (12, 17), 19: (13, 17), 20: (13, 16)}
    river = {(x, z) for z, (a, b) in rows.items() for x in range(a, b + 1)}
    stone = {(x, z) for x in list(range(5, 10)) + list(range(13, 18)) for z in (9, 10, 11)}
    patch = {(x, 10) for x in (10, 11, 12)}
    ledge = {c for c in grow(river, 2) - river if 4 <= c[1] <= 17 and not 8 <= c[1] <= 12 and _vn(name, "ledge", c[0], c[1], 3, 3) > 0.42}

    def zone(x, z):
        if (x, z) in stone or (x, z) in patch:
            return 12
        if (x, z) in river:
            return 3
        if z <= 2:                                                                   # the north crags
            return 22 if x <= 4 else 18 if x <= 7 else 14 if x <= 12 else 16 if x <= 15 else 14
        if z == 3:
            return 20 if x <= 3 else 17 if x <= 7 else 15
        if x <= 1:
            return 19 if z <= 7 else 16 if z <= 12 else 13 if z <= 15 else 10
        if x >= 19:
            return 21 if z <= 6 else 17 if z <= 11 else 14 if z <= 14 else 9
        if (x, z) in ledge:
            return 5
        if x <= 4:
            return 16 if z <= 6 else 13 if z <= 8 else 12 if z <= 12 else 9 if z <= 15 else 7
        if x >= 17:
            return 14 if z <= 7 else 12 if z <= 12 else 10 if z <= 15 else 7
        if z <= 7:
            return 8
        return 6

    h, floor = ground(s, road, zone, keep=river | stone | patch)
    for c in ((x, z) for x in (10, 11, 12) for z in (9, 11)):                         # the break: the verge goes with the span
        h[c] = 1
        floor.pop(c, None)
    water = {c for c in river if h[c] == 3}
    finish(H, h, road, floor, {c: Blocks.STONE for c in water | stone | ledge if c not in floor}, keep=water | stone | patch)
    for c in patch:
        H.skin[c] = Blocks.WOOD
    water_cells(H, h, water, floor)
    H.fixed += [("c_br_stubside", 7, 12, 3, 0), ("c_br_stubside", 15, 12, 3, 0), ("c_br_stubside", 7, 8, 3, 2),
                ("c_br_stubside", 15, 8, 3, 2), ("c_br_trestle", 11, 11, 3, 0), ("c_br_trestle", 11, 9, 3, 2),
                ("c_rh_crane", 16, 9, 12, 1), ("c_boat", 14, 16, 4, 0)]
    H.fixed += [("c_lv_fall8", x, 3, 6, 0) for x in (9, 10, 11, 12)]
    for c in ((x, 3) for x in (9, 10, 11, 12)):
        H.h[c] = 6
        H.skin[c] = Blocks.STONE
        H.water = [([w for w in cells if w != c], m) for cells, m in H.water]
    block_rect(H, 9, 3, 12, 3)
    block_rect(H, 15, 9, 17, 9)
    house(H, "c_house_cot", 2, 1, 3)
    house(H, "c_house_low", 14, 1, 3)
    dress(H, name, [("c_vb_logs", 5, 19, 0), ("c_woodstack", 4, 20, 0), ("c_f_table", 8, 17, 0), ("c_cart", 8, 20, 1),
                    ("c_q_blocks", 17, 12, 0), ("c_f_casks", 3, 12, 0), ("c_q_blocks", 19, 20, 0), ("c_f_crates", 9, 16, 0),
                    ("broken_wall_mid", 1, 9, 1), ("broken_wall_low", 1, 11, 1)])
    for c in sorted(river & {(x, z) for x in range(W) for z in (6, 14, 15, 18)}):
        if c in water and M.hsh(name, "rock", *c) % 5 == 0:
            H.fixed.append(("c_boulder_a", c[0], c[1], 3, M.hsh(name, "ry", *c) % 4))
    greenery(H, name, water, stone | patch)
    H.reeds = sorted(c for c in ledge if M.hsh(name, "rd", *c) % 2 == 0)
    H.arena = (7, 18)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 6, 30, 3
    return H


@plan("bridge", "river_valley", 3, "The Roofed Falls")
def roofed_falls(s, name):
    """A long roofed bridge on the very lip of the falls, so carts cross out of the spray. A higher fall feeds the upper pool from the
    pine bluff; the ferryman works the basin below, and the river slips away south-west between the rocks."""
    H = new_plan(10)
    H.fixed = []
    road = lane([(10, 20), (10, 19), (17, 19), (17, 17), (17, 15), (17, 13), (17, 12), (17, 11), (17, 10), (17, 9), (3, 9),
                 (3, 6), (3, 4), (3, 2), (10, 1), (10, 0)], [4, 4, 5, 6, 7, 8, 9, 10, 10, 10, 11, 12, 13, 13, 13])
    top = {3: (11, 14), 4: (8, 15), 5: (6, 14), 6: (5, 15), 7: (5, 15)}
    low = {11: (5, 15), 12: (5, 15), 13: (5, 15), 14: (5, 15), 15: (6, 13), 16: (6, 11), 17: (5, 10), 18: (5, 9), 19: (4, 8), 20: (4, 7)}
    upper = {(x, z) for z, (a, b) in top.items() for x in range(a, b + 1)}
    basin = {(x, z) for z, (a, b) in low.items() for x in range(a, b + 1)}
    quay = {(3, 15), (3, 14), (4, 14), (4, 13), (4, 12), (4, 15)}
    bluff = {(x, z) for x in range(11, W) for z in range(0, 3)} - set(road)
    span = {(x, z) for x in range(5, 16) for z in (8, 9, 10)}
    ledge = {c for c in grow(basin, 2) - basin - quay if 12 <= c[1] and _vn(name, "ledge", c[0], c[1], 3, 3) > 0.5}

    def zone(x, z):
        if (x, z) in quay:
            return 4
        if (x, z) in upper:
            return 8
        if (x, z) in basin:
            return 3
        if (x, z) in bluff:
            return 27 if x >= 16 else 25
        if x <= 1:
            return 22 if z <= 3 else 19 if z <= 6 else 16 if z <= 9 else 14 if z <= 13 else 11 if z <= 17 else 8
        if x >= 19:
            return 24 if z <= 4 else 18 if z <= 7 else 14 if z <= 11 else 11 if z <= 15 else 7
        if (x, z) in ledge:
            return 5
        if z <= 7:                                                                   # the upper valley's terraces
            if x <= 4:
                return 17 if z <= 3 else 14
            if x <= 10:
                return 19 if z <= 1 else 16 if z <= 2 else 11
            return 14 if z <= 4 and x >= 16 else 11
        if z <= 13:
            return 12 if x <= 2 else 8 if x <= 4 else 10 if x >= 16 else 6
        if x <= 3:
            return 10 if x == 2 else 8
        return 6 if z <= 16 else 4

    h, floor = ground(s, road, zone, keep=upper | basin | bluff | quay)
    deep = {c for c in basin if h[c] == 3}
    high = {c for c in upper if h[c] == 8}
    finish(H, h, road, floor, {c: Blocks.STONE for c in upper | basin | bluff | quay | ledge if c not in floor}, keep=upper | basin | bluff | quay)
    water_cells(H, h, deep, floor)
    water_cells(H, h, high, floor, "c_pc_water8")
    H.fixed += [("c_br_roofed", 10, 9, 10, 0)]
    H.fixed += [("c_br_pier", x, 11, 3, 0) for x in (5, 8, 12, 15)]
    H.fixed += [("c_lv_fall4", x, 11, 4, 0) for x in (6, 7, 9, 10, 11, 13, 14)]
    H.fixed += [("c_lv_fall16", x, 3, 9, 0) for x in (11, 12, 13, 14)]
    H.fixed += [("c_boat", 8, 14, 4, 0), ("c_boat", 12, 15, 4, 1), ("c_boat", 7, 18, 4, 0), ("c_boat", 8, 5, 9, 1)]
    for x, z in sorted(quay):
        H.fixed.append(("c_vb_plank", x, z, 4, 0))
        if (x + 1, z) in deep:
            H.fixed.append(("c_vb_rail", x, z, 4, 3))
    stair(H, (3, 15), (2, 15), (2, 10))
    house(H, "c_house_cot", 14, 17, 3)
    house(H, "c_house_low", 2, 19, 3)
    house(H, "c_house_shop", 18, 6, 3)
    house(H, "c_house_cot", 7, 2, 3)
    dress(H, name, [("c_f_casks", 11, 18, 0), ("c_f_crates", 15, 17, 0), ("c_cart", 14, 20, 1), ("c_f_sacks", 3, 12, 0),
                    ("c_woodstack", 19, 18, 1), ("c_brazier", 16, 8, 0), ("c_f_table", 5, 3, 0), ("c_vb_logs", 9, 20, 0),
                    ("broken_wall_mid", 16, 5, 1), ("broken_wall_low", 16, 6, 1)])
    for c in sorted(deep | high):
        if c[1] in (5, 6, 14, 16, 19) and M.hsh(name, "rock", *c) % 4 == 0:
            H.fixed.append(("c_boulder_a", c[0], c[1], 3 if c in deep else 8, M.hsh(name, "ry", *c) % 4))
    greenery(H, name, deep | high, span | quay)
    H.reeds = sorted(c for c in ledge if M.hsh(name, "rd", *c) % 2 == 0)
    H.arena = (10, 9)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 6, 30, 3
    return H


# ------------------------------------------------------------------------------------------------- deep forest bridges
# Briefs approved by the owner 2026-12-09 ("Build all three"). Technique and standard as the river valley bridges.
def old_wood(H, trees):
    """Giant trees standing on the high ground: they take their tile."""
    for x, z in trees:
        H.props = [p for p in H.props if abs(p[1] - x) > 1 or abs(p[2] - z) > 1]
        H.fixed.append(("c_lv_greattree", x, z, H.h[(x, z)], (x + z) % 4))
        H.block.append((x, z))


def rows_of(rows):
    return {(x, z) for z, (a, b) in rows.items() for x in range(a, b + 1)}


@plan("bridge", "deep_forest", 1, "The Fallen Giant")
def fallen_giant(s, name):
    """A titan of the old wood came down across the ravine and the road was cut along its back. The foresters live in the torn-up
    roots at its west end. The stream falls in at the north-east and winds away south-west under the log."""
    H = new_plan(11)
    H.fixed = []
    road = lane([(10, 20), (10, 18), (13, 18), (16, 17), (18, 16), (18, 14), (18, 13), (18, 12), (18, 11), (17, 10), (3, 10), (2, 9),
                 (2, 7), (2, 5), (3, 2), (10, 1), (10, 0)], [6, 6, 7, 8, 9, 10, 11, 12, 12, 12, 12, 13, 14, 14, 14, 14])
    rows = {0: (14, 18), 1: (14, 18), 2: (13, 17), 3: (12, 16), 4: (11, 16), 5: (10, 15), 6: (9, 15), 7: (9, 15), 8: (8, 15),
            9: (5, 15), 10: (5, 15), 11: (5, 15), 12: (5, 15), 13: (5, 13), 14: (5, 12), 15: (4, 11), 16: (3, 9), 17: (2, 8),
            18: (1, 7), 19: (0, 6), 20: (0, 5)}
    river = rows_of(rows)
    upper = {c for c in river if c[1] <= 2}
    lip = {(x, 3) for x in range(12, 17)}
    span = {(x, z) for x in range(5, 16) for z in (9, 10, 11)}
    ledge = {c for c in grow(river, 2) - river - span if 3 <= c[1] <= 17 and _vn(name, "ledge", c[0], c[1], 3, 3) > 0.45}

    def zone(x, z):
        if (x, z) in span:
            return 12
        if (x, z) in upper:
            return 8
        if (x, z) in lip:
            return 4
        if (x, z) in river:
            return 3
        a, b = rows[z]
        if x <= 1:
            return 22 if z <= 4 else 19 if z <= 9 else 15 if z <= 13 else 11 if z <= 16 else 7
        if x >= 19:
            return 24 if z <= 4 else 20 if z <= 8 else 16 if z <= 12 else 12 if z <= 16 else 9
        if (x, z) in ledge:
            return 5
        if x < a:                                                                    # the west bank
            if z <= 8:
                return 18 if z <= 4 and x >= 4 else 12 if x >= 3 else 17
            return 12 if z <= 12 else 9 if z <= 15 else 6
        if z <= 3:                                                                   # the east bank
            return 18
        if z <= 8:
            return 16 if x >= 17 else 12
        if z <= 12:
            return 12
        return 8 if x >= 17 else 5 if z <= 15 else 6

    h, floor = ground(s, road, zone, keep=river | span)
    water = {c for c in river - upper - lip - span if h[c] == 3}
    finish(H, h, road, floor, {c: Blocks.STONE for c in river | ledge if c not in floor}, keep=river | span)
    for c in span:
        H.skin[c] = Blocks.WOOD
    water_cells(H, h, water, floor)
    water_cells(H, h, upper, floor, "c_pc_water8")
    H.fixed += [("c_df_trunk", 10, 12, 3, 0), ("c_df_trunk", 10, 8, 3, 2), ("c_df_roothome", 5, 7, 12, 0)]
    H.fixed += [("c_lv_fall5", x, 3, 4, 0) for x in range(12, 17)]
    block_rect(H, 12, 3, 16, 3)
    block_rect(H, 3, 6, 7, 7)
    dress(H, name, [("c_vb_logs", 7, 8, 0), ("c_woodstack", 3, 8, 0), ("c_wt_axestump", 8, 6, 0), ("c_woodstack", 14, 19, 1),
                    ("c_stump", 5, 5, 0), ("c_brazier", 16, 8, 0), ("c_stump", 3, 13, 0)])
    for c in sorted(water):
        if c[1] in (6, 7, 14, 16, 18) and M.hsh(name, "rock", *c) % 4 == 0:
            H.fixed.append(("c_boulder_a", c[0], c[1], 3, M.hsh(name, "ry", *c) % 4))
    greenery(H, name, water | upper | lip, span, {(x, z) for x in range(2, 17) for z in range(5, 21)}, 5)
    old_wood(H, [(1, 2), (6, 2), (19, 5), (1, 15), (18, 1)])
    H.reeds = sorted(c for c in ledge if M.hsh(name, "rd", *c) % 3 == 0)
    H.arena = (10, 10)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "c_tree_tall", 5, 30, 3
    return H


@plan("bridge", "deep_forest", 2, "The High Arch")
def high_arch(s, name):
    """One arch of a forgotten road leaps between two cliffs; the stream that comes off the crag above runs under it and bursts out
    into a green pool. A hermit keeps a hut and a lamp at the far end."""
    H = new_plan(12)
    H.fixed = []
    road = lane([(10, 20), (10, 19), (7, 19), (4, 19), (2, 18), (2, 16), (2, 15), (2, 14), (2, 13), (2, 12), (2, 11), (3, 10),
                 (17, 10), (17, 7), (17, 4), (15, 2), (10, 1), (10, 0)], [8, 8, 9, 10, 11, 11, 12, 13, 14, 14, 15, 15, 15, 15, 15, 15, 15])
    top = {3: (4, 7), 4: (4, 8), 5: (5, 10), 6: (7, 12), 7: (8, 12), 8: (8, 12)}
    low = {12: (6, 14), 13: (6, 14), 14: (6, 14), 15: (7, 15), 16: (9, 15), 17: (11, 15), 18: (11, 16), 19: (12, 16), 20: (12, 16)}
    upper, pool = rows_of(top), rows_of(low)
    span = {(x, z) for x in range(6, 15) for z in (9, 10, 11)}
    ledge = {c for c in grow(pool, 2) - pool - span if 13 <= c[1] and _vn(name, "ledge", c[0], c[1], 3, 3) > 0.45}

    def zone(x, z):
        if (x, z) in span:
            return 15
        if (x, z) in upper:
            return 8
        if (x, z) in pool:
            return 3
        if x <= 1:
            return 26 if z <= 3 else 22 if z <= 7 else 19 if z <= 11 else 16 if z <= 14 else 13 if z <= 17 else 10
        if x >= 19:
            return 25 if z <= 3 else 21 if z <= 7 else 18 if z <= 11 else 14 if z <= 14 else 11 if z <= 17 else 8
        if (x, z) in ledge:
            return 5
        if z <= 2 and x <= 8:                                                        # the crag the water comes off
            return 26 if x >= 3 else 24
        if z <= 4:
            return 21 if x <= 3 else 15
        if z <= 8:
            return 19 if x <= 3 else 14 if x <= 6 else 13 if x <= 14 else 15
        if z <= 11:
            return 15
        if x <= 5:                                                                   # the cliffs round the pool
            return 15 if z <= 13 else 11 if z <= 16 else 8
        if x >= 15:
            return 13 if z <= 14 else 10 if z <= 17 else 7
        return 6

    h, floor = ground(s, road, zone, keep=upper | pool | span)
    deep = {c for c in pool if h[c] == 3}
    high = {c for c in upper if h[c] == 8}
    finish(H, h, road, floor, {c: Blocks.STONE for c in upper | pool | span | ledge if c not in floor}, keep=upper | pool | span)
    water_cells(H, h, deep, floor)
    water_cells(H, h, high, floor, "c_pc_water8")
    H.fixed += [("c_df_arch", 10, 12, 3, 0), ("c_df_arch", 10, 8, 3, 2)]
    H.fixed += [("c_lv_fall5", x, 12, 4, 0) for x in range(8, 13)]
    H.fixed += [("c_lv_fall16", x, 3, 9, 0) for x in range(4, 8)]
    H.props.append(("c_mw_hut", 13, 4, 0))
    block_rect(H, 12, 3, 14, 5)
    dress(H, name, [("c_brazier", 15, 5, 0), ("c_woodstack", 11, 3, 0), ("c_brazier", 5, 9, 0), ("c_vb_logs", 8, 20, 1),
                    ("c_stump", 5, 17, 0), ("broken_wall_mid", 4, 8, 0), ("broken_wall_low", 5, 8, 0), ("broken_wall_mid", 15, 12, 1)])
    for c in sorted(deep):
        if c[1] in (14, 15, 17, 19) and M.hsh(name, "rock", *c) % 4 == 0:
            H.fixed.append(("c_boulder_a", c[0], c[1], 3, M.hsh(name, "ry", *c) % 4))
    greenery(H, name, deep | high, span, {(x, z) for x in range(4, 16) for z in range(2, 21)}, 6)
    old_wood(H, [(1, 4), (3, 1), (19, 2), (19, 7), (1, 15)])
    H.reeds = sorted(c for c in ledge if M.hsh(name, "rd", *c) % 3 == 0)
    H.arena = (10, 10)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "c_tree_tall", 5, 30, 3
    return H


@plan("bridge", "deep_forest", 3, "The Three Crossings")
def three_crossings(s, name):
    """The stream comes down the forest in three great steps, and the road climbs with it, crossing at each step. The sawyers set
    their wheel under the middle fall."""
    H = new_plan(13)
    H.fixed = []
    road = lane([(10, 20), (10, 19), (6, 19), (4, 19), (3, 18), (3, 16), (3, 15), (16, 15), (18, 15), (18, 14), (18, 13), (18, 12),
                 (18, 11), (18, 10), (16, 9), (3, 9), (2, 7), (2, 4), (14, 4), (14, 1), (10, 1), (10, 0)],
                [6, 7, 8, 9, 10, 11, 11, 12, 13, 14, 15, 16, 17, 18, 18, 19, 19, 19, 19, 19, 19])
    head = rows_of({1: (5, 9), 2: (5, 9), 3: (5, 9), 4: (5, 9), 5: (5, 9), 6: (5, 10), 7: (6, 11)})
    middle = rows_of({11: (5, 11), 12: (7, 12), 13: (9, 14)})
    pool = rows_of({17: (9, 15), 18: (11, 16), 19: (13, 17), 20: (14, 18)})
    stream = head | middle | pool

    def zone(x, z):
        if (x, z) in head:
            return 17
        if (x, z) in middle:
            return 10
        if (x, z) in pool:
            return 3
        if x <= 1:
            return 27 if z <= 3 else 24 if z <= 8 else 17 if z <= 13 else 14 if z <= 17 else 10
        if x >= 19:
            return 26 if z <= 3 else 23 if z <= 8 else 20 if z <= 12 else 15 if z <= 16 else 9
        if z == 0:
            return 27 if 3 <= x <= 9 else 22
        if z <= 5:
            return 23 if x <= 3 else 19 if x <= 15 else 23
        if z <= 7:
            return 21 if x <= 3 else 19 if x <= 12 else 18 if x <= 15 else 20
        if z <= 10:
            return 18
        if z <= 13:
            return 12 if x <= 5 else 11 if x <= 14 else 13
        if z <= 16:
            return 11
        return 8 if x <= 5 else 5 if x <= 12 else 7

    h, floor = ground(s, road, zone, keep=stream)
    finish(H, h, road, floor, {c: Blocks.STONE for c in stream if c not in floor}, keep=stream)
    wet = {lv: {c for c in stream if h[c] == lv and c not in floor} for lv in (3, 10, 17)}
    water_cells(H, h, wet[3], floor)
    water_cells(H, h, wet[10], floor, "c_pc_water10")
    water_cells(H, h, wet[17], floor, "c_pc_water17")
    H.fixed += [("c_df_hump", 12, 17, 3, 0), ("c_df_hump", 9, 11, 10, 0), ("c_mw_wheel", 7, 11, 10, 0)]
    H.fixed += [("c_lv_fall5", x, 17, 4, 0) for x in (11, 12, 13)]
    H.fixed += [("c_lv_fall5", x, 11, 11, 0) for x in (9, 10, 11)]
    H.fixed += [("c_lv_fall8", x, 1, 18, 0) for x in (6, 7, 8)]
    H.fixed += [("c_vb_rail", x, 5, 19, 0) for x in range(5, 10)]
    house(H, "c_sawmill", 3, 12, 4)
    house(H, "c_house_cot", 15, 18, 3)
    house(H, "c_house_low", 12, 2, 3)
    dress(H, name, [("c_vb_logs", 5, 14, 0), ("c_woodstack", 15, 12, 0), ("c_vb_logs", 7, 17, 1), ("c_wt_axestump", 6, 17, 0),
                    ("c_stump", 13, 7, 0), ("c_f_sacks", 5, 13, 0), ("c_brazier", 15, 3, 0), ("c_woodstack", 14, 12, 0)])
    for c in sorted(wet[3] | wet[10] | wet[17]):
        if c[1] in (2, 7, 13, 19) and M.hsh(name, "rock", *c) % 4 == 0:
            H.fixed.append(("c_boulder_a", c[0], c[1], h[c], M.hsh(name, "ry", *c) % 4))
    greenery(H, name, wet[3] | wet[10] | wet[17], (), {(x, z) for x in range(2, 17) for z in range(2, 21)}, 7)
    old_wood(H, [(1, 6), (2, 1), (19, 4), (17, 1)])
    H.reeds = sorted(c for c in grow(pool, 1) - pool if c in h and h[c] <= 6 and M.hsh(name, "rd", *c) % 2 == 0)
    H.arena = (9, 15)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "c_tree_tall", 5, 30, 3
    return H


# ------------------------------------------------------------------------------------------------- village basin bridges
# Briefs approved by the owner 2026-12-09 ("Build all three"). The village's own houses and church; technique as the other bridges.
def cols_of(cols):
    return {(x, z) for x, (a, b) in cols.items() for z in range(a, b + 1)}


@plan("bridge", "village_basin", 1, "The Street Bridge")
def street_bridge(s, name):
    """The bridge grew so wide the village built on it: shops and cottages crowd both sides of the road above the river."""
    H = new_plan(7)
    H.fixed = []
    road = lane([(10, 20), (10, 19), (13, 18), (13, 17), (10, 16), (10, 4), (7, 3), (7, 2), (10, 1), (10, 0)],
                [8, 9, 9, 10, 10, 11, 11, 12, 12])
    cols = {0: (7, 12), 1: (7, 12), 2: (6, 12), 3: (6, 13), 4: (5, 14), 5: (5, 15), 15: (5, 15), 16: (5, 14), 17: (6, 15),
            18: (7, 15), 19: (8, 16), 20: (8, 16)}
    cols.update({x: (5, 15) for x in range(6, 15)})
    river = cols_of(cols)
    span = {(x, z) for x in range(6, 15) for z in range(5, 16)}

    def zone(x, z):
        if (x, z) in span:
            return 10
        if (x, z) in river:
            return 3
        a, b = cols[x]
        if z < a:                                                                    # the upper town
            if x <= 3:
                return 20 if z <= 2 else 16
            if x >= 17:
                return 21 if z <= 2 else 17 if z <= 4 else 13
            if x <= 5:
                return 15 if z <= 2 else 12
            if x >= 15:
                return 16 if z <= 2 else 12
            return 18 if z <= 1 and x >= 13 else 12
        if x <= 1:
            return 15 if z <= 16 else 11
        if x >= 19:
            return 13 if z <= 18 else 9
        if x <= 3 or x >= 17:
            return 10 if z <= 17 else 8
        return 8 if z >= 19 else 9

    h, floor = ground(s, road, zone, keep=river | span)
    water = {c for c in river - span if h[c] == 3}
    finish(H, h, road, floor, {c: Blocks.STONE for c in river if c not in floor}, keep=river | span)
    water_cells(H, h, water, floor)
    H.fixed += [("c_vb_streetside", 5, 10, 3, 1), ("c_vb_streetside", 15, 10, 3, 3), ("c_boat", 2, 8, 4, 1), ("c_boat", 3, 11, 4, 0),
                ("c_boat", 18, 12, 4, 1), ("c_vb_bunting", 10, 15, 10, 0), ("c_vb_bunting", 10, 5, 10, 0)]
    for model, x, z, base, yaw in (("c_house_cot", 7, 7, 3, 3), ("c_house_shop", 7, 10, 3, 3), ("c_house_low", 7, 13, 3, 3),
                                   ("c_house_shop", 13, 7, 3, 1), ("c_house_back", 13, 10, 5, 1), ("c_house_cot", 13, 13, 3, 1),
                                   ("c_house_cot", 3, 2, 3, 0), ("c_house_low", 17, 3, 3, 0), ("c_house_shop", 13, 2, 3, 0),
                                   ("c_house_back", 4, 18, 5, 0), ("c_house_low", 17, 18, 3, 1)):
        house(H, model, x, z, base, yaw)
    dress(H, name, [("c_stall_bread", 9, 8, 3), ("c_stall_cloth", 11, 12, 1), ("c_washing", 5, 5, 0), ("c_f_casks", 9, 12, 0),
                    ("c_f_crates", 11, 7, 0), ("c_cart", 8, 18, 1), ("c_well", 7, 17, 0), ("c_f_sacks", 14, 17, 0)])
    greenery(H, name, water, span, {(x, z) for x in range(4, 17) for z in range(3, 21)}, 5)
    H.arena = (10, 10)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "c_tree_young", 40, 30, 9
    return H


@plan("bridge", "village_basin", 2, "The Chapel Bridge")
def chapel_bridge(s, name):
    """A chapel on a rock in mid river: travellers cross to it from the west bank, pray at its door, and cross on to the east."""
    H = new_plan(8)
    H.fixed = []
    road = lane([(10, 20), (10, 19), (3, 18), (2, 17), (2, 16), (2, 13), (2, 11), (3, 11), (18, 11), (19, 10), (19, 3), (14, 1),
                 (10, 1), (10, 0)], [7, 8, 9, 10, 11, 12, 12, 12, 12, 13, 14, 14, 14])
    rows = {2: (4, 8), 3: (4, 9), 4: (4, 11), 5: (5, 16), 6: (4, 17), 7: (4, 18), 8: (4, 18), 9: (4, 18), 10: (4, 18), 11: (4, 18),
            12: (4, 18), 13: (4, 18), 14: (5, 18), 15: (6, 17), 16: (9, 17), 17: (12, 17), 18: (13, 17), 19: (13, 17), 20: (13, 16)}
    river = rows_of(rows)
    rock = rows_of({6: (10, 12), 7: (9, 13), 8: (9, 13), 9: (9, 13), 10: (9, 13), 11: (9, 13), 12: (9, 13), 13: (10, 12)})
    span = {(x, z) for x in list(range(4, 9)) + list(range(14, 19)) for z in (10, 11, 12)}
    lip = {(x, 2) for x in range(4, 9)}
    foot = {c for c in grow(rock, 1) - rock - span if c[1] >= 13 or c[1] <= 8 and _vn(name, "foot", c[0], c[1], 2, 2) > 0.5}

    def zone(x, z):
        if (x, z) in rock or (x, z) in span:
            return 12
        if (x, z) in lip:
            return 4
        if (x, z) in foot:
            return 5
        if (x, z) in river:
            return 3
        if x <= 1:
            return 22 if z <= 4 else 19 if z <= 8 else 15 if z <= 13 else 13 if z <= 16 else 10
        if x >= 19:
            return 22 if z <= 2 else 14
        if z <= 1:
            return 24 if x <= 8 else 14 if x <= 14 else 18
        if z <= 4:
            return 20 if x <= 3 else 14 if x <= 15 else 17
        if z <= 9:
            return 16 if x <= 3 else 13
        if z <= 13:
            return 12
        if x <= 3:
            return 10
        return 6 if x <= 12 else 7

    h, floor = ground(s, road, zone, keep=river | rock | span)
    water = {c for c in river - rock - span - lip - foot if h[c] == 3}
    finish(H, h, road, floor, {c: Blocks.STONE for c in river | rock if c not in floor}, keep=river | rock | span)
    water_cells(H, h, water, floor)
    H.fixed += [("c_br_stubside", x, z, 3, yaw) for x in (6, 16) for z, yaw in ((13, 0), (9, 2))]
    H.fixed += [("c_lv_fall16", x, 2, 4, 0) for x in range(4, 9)]
    H.fixed += [("c_boat", 7, 15, 4, 0), ("c_boat", 15, 17, 4, 1), ("c_boat", 6, 6, 4, 1)]
    block_rect(H, 4, 2, 8, 2)
    on(H, "c_church", 11, 8, 12, 5)
    block_rect(H, 10, 7, 12, 9)
    for model, x, z, base, yaw in (("c_house_cot", 15, 3, 3, 0), ("c_house_low", 17, 4, 3, 1), ("c_house_shop", 4, 18, 3, 0),
                                   ("c_house_back", 19, 17, 5, 1), ("c_house_cot", 1, 7, 3, 3)):
        house(H, model, x, z, base, yaw)
    dress(H, name, [("c_brazier", 9, 9, 0), ("c_brazier", 13, 9, 0), ("c_f_table", 8, 20, 0), ("c_cart", 14, 14, 0),
                    ("c_washing", 3, 14, 0), ("c_f_casks", 7, 20, 0), ("c_stall_bread", 3, 9, 1)])
    for c in sorted(water):
        if c[1] in (4, 6, 15, 18) and M.hsh(name, "rock", *c) % 4 == 0:
            H.fixed.append(("c_boulder_a", c[0], c[1], 3, M.hsh(name, "ry", *c) % 4))
    greenery(H, name, water | lip, span | rock, {(x, z) for x in range(4, 18) for z in range(3, 21)}, 5)
    H.reeds = sorted(c for c in foot if M.hsh(name, "rd", *c) % 2 == 0)
    H.arena = (10, 11)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "c_tree_young", 40, 30, 9
    return H


@plan("bridge", "village_basin", 3, "The Little Canals")
def little_canals(s, name):
    """The dyers' and fishers' quarter: two canals step down through the houses, and the road threads them over three little
    humped bridges."""
    H = new_plan(9)
    H.fixed = []
    road = {(10, 20): 7, (10, 19): 7, (10, 18): 8, (10, 17): 8, (10, 16): 8, (9, 16): 8, (8, 16): 8}
    road.update({(x, 16): lv for x, lv in zip((7, 6, 5, 4, 3), (8, 9, 9, 9, 8))})
    road.update({(2, z): 8 for z in range(11, 17)})
    road.update({(x, 11): lv for x, lv in zip((3, 4, 5, 6, 7), (8, 9, 9, 9, 8))})
    road.update({(x, 11): 8 for x in (8, 9, 10)})
    road.update({(10, z): lv for z, lv in zip((10, 9, 8, 7, 6, 5), (9, 10, 11, 12, 12, 13))})
    road.update({(x, 5): lv for x, lv in zip((11, 12, 13, 14, 15, 16, 17, 18), (13, 13, 13, 14, 14, 14, 13, 13))})
    road.update({(18, z): 13 for z in (4, 3, 2, 1)})
    road.update({(x, 1): 13 for x in range(10, 18)})
    road[(10, 0)] = 13
    canals = {(x, z) for x in list(range(3, 8)) + list(range(13, 18)) for z in range(2, W)}
    quays = {(13, z) for z in (9, 10, 11, 17, 18, 19, 20)} | {(14, 18), (14, 19), (17, 13), (17, 14), (17, 15), (16, 14), (3, 20), (7, 3), (7, 2)}
    canals -= quays
    upper = {c for c in canals if c[1] <= 7}
    lip = {c for c in canals if c[1] == 8}

    def zone(x, z):
        if (x, z) in quays:
            return 9 if z <= 7 else 5
        if (x, z) in upper:
            return 8
        if (x, z) in lip:
            return 4
        if (x, z) in canals:
            return 3
        if x <= 1:
            return 20 if z <= 3 else 17 if z <= 8 else 12 if z <= 13 else 10
        if x >= 18:
            return 15 if z <= 3 else 13 if z <= 7 else 10 if z <= 13 else 8
        if x == 2:
            return 17 if z <= 3 else 14 if z <= 8 else 8
        if z <= 3:                                                                   # the middle island, stepping down
            return 17 if z <= 0 and x <= 9 else 13
        if z <= 9:
            return 11
        return 8 if z <= 18 else 7

    h, floor = ground(s, road, zone, keep=canals | quays)
    low = {c for c in canals - upper - lip if h[c] == 3 and c not in floor}
    high = {c for c in upper if h[c] == 8 and c not in floor}
    finish(H, h, road, floor, {c: Blocks.STONE for c in canals | quays if c not in floor}, keep=canals | quays)
    water_cells(H, h, low, floor)
    water_cells(H, h, high, floor, "c_pc_water8")
    for x in (5, 15):
        H.fixed += [("c_lv_fall5", x + d, 8, 4, 0) for d in (-2, -1, 0, 1, 2) if (x + d, 8) in lip]
    block_rect(H, 3, 8, 7, 8)
    block_rect(H, 13, 8, 17, 8)
    H.fixed += [("c_vb_canalside", 5, 18, 3, 0), ("c_vb_canalside", 5, 14, 3, 2), ("c_vb_canalside", 5, 13, 3, 0),
                ("c_vb_canalside", 5, 9, 3, 2), ("c_vb_canalside", 15, 7, 8, 0), ("c_vb_canalside", 15, 3, 8, 2),
                ("c_boat", 4, 20, 4, 0), ("c_boat", 14, 12, 4, 1), ("c_boat", 16, 17, 4, 0), ("c_boat", 6, 3, 9, 1)]
    for model, x, z, base, yaw in (("c_house_shop", 10, 13, 3, 0), ("c_house_cot", 19, 6, 3, 1), ("c_house_low", 19, 11, 3, 1),
                                   ("c_house_cot", 19, 16, 3, 1), ("c_house_cot", 1, 6, 3, 3),
                                   ("c_house_low", 1, 19, 3, 0), ("c_house_shop", 1, 2, 3, 0)):
        house(H, model, x, z, base, yaw)
    dress(H, name, [("c_washing", 8, 14, 0), ("c_washing", 12, 18, 0), ("c_washing", 12, 10, 0), ("c_f_casks", 8, 19, 0),
                    ("c_f_crates", 12, 15, 0), ("c_f_sacks", 8, 9, 0), ("c_stall_cloth", 11, 17, 1), ("c_brazier", 9, 4, 0), ("c_f_casks", 13, 10, 0), ("c_f_crates", 13, 18, 0), ("c_f_sacks", 17, 14, 0)])
    H.fixed += [("c_vb_plank", x, z, h[(x, z)], 0) for x, z in sorted(quays)]
    greenery(H, name, low | high | lip, canals | quays, {(x, z) for x in range(2, 19) for z in range(4, 21)}, 5)
    H.arena = (10, 16)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "c_tree_young", 40, 30, 9
    return H


# ------------------------------------------------------------------------------------------------- lavender grove bridges
# Briefs approved by the owner 2026-12-09 ("Build all three"). The palette has no violet: the beds read as speckled blossom.
def lavender_slopes(H, name, water, built=(), clear=(), aisle=lambda x, z: x % 4 == 3):
    """Beds in rows on all the free ground, an aisle in four; cypresses on the heights, a few round trees at the rim."""
    land = {c for c in H.h if c not in water and c not in built and c not in H.way and c not in H.block}
    taken = {(p[1], p[2]) for p in H.props}
    trees = {c for c in land - set(clear) - taken if H.h[c] >= 9 and M.hsh(name, "cyp", *c) % 6 == 0}
    H.props += [(("cypress", "cypress", "cypress", "c_tree_young")[M.hsh(name, "ck", *c) % 4], c[0], c[1], 0) for c in sorted(trees)]
    for x, z in sorted(land - trees - taken):
        if not aisle(x, z):
            H.ats.append((("c_flowers_a", "c_flowers_a", "c_flowers_b")[M.hsh(name, "lav", x, z) % 3], x, z, H.h[(x, z)]))
        elif M.hsh(name, "fern", x, z) % 3 == 0:
            H.ats.append(("c_fern", x, z, H.h[(x, z)]))
    H.drape = True


@plan("bridge", "lavender_grove", 1, "The Hill Town Gate")
def hill_town(s, name):
    """The pickers carry the harvest up a long ramped bridge to the walled town that crowns the crag."""
    H = new_plan(6)
    H.fixed = []
    road = lane([(10, 20), (10, 19), (7, 18), (7, 17), (10, 16)], [6, 6, 7, 7])
    road.update({(10, z): lv for z, lv in zip(range(15, 6, -1), (8, 8, 9, 9, 10, 10, 11, 11, 12))})
    road.update({(10, 6): 12, (10, 5): 12})
    road.update(lane([(10, 4), (13, 4), (13, 2), (10, 1), (10, 0)], [13, 13, 14, 14]))
    span = {(x, z): road[(10, z)] for x in range(8, 13) for z in range(7, 16)}
    cols = {0: (10, 12), 1: (10, 12), 2: (9, 13), 3: (8, 13), 4: (8, 14), 5: (7, 14), 6: (7, 15), 14: (7, 15), 15: (8, 15),
            16: (8, 14), 17: (9, 14), 18: (9, 13), 19: (10, 13), 20: (10, 13)}
    cols.update({x: (7, 15) for x in range(7, 14)})
    river = cols_of(cols)

    def zone(x, z):
        if (x, z) in span:
            return span[(x, z)]
        if (x, z) in river:
            return 3
        a, b = cols[x]
        if z < a:                                                                    # the town's crag
            if x <= 2:
                return 22 if z <= 3 else 17 if z <= 6 else 13
            if x >= 18:
                return 23 if z <= 3 else 18 if z <= 6 else 13
            if x <= 6:
                return 17 if z <= 2 else 12
            if x >= 14:
                return 18 if z <= 2 else 12
            return 14 if z <= 3 else 12
        if x <= 1:
            return 14 if z <= 16 else 11
        if x >= 19:
            return 13 if z <= 17 else 9
        if x <= 3 or x >= 17:
            return 9 if z <= 17 else 7
        return 7 if z <= 17 else 6

    h, floor = ground(s, road, zone, keep=river | set(span))
    water = {c for c in river - set(span) if h[c] == 3}
    finish(H, h, road, floor, {c: Blocks.STONE for c in river | set(span) if c not in floor}, keep=river | set(span))
    water_cells(H, h, water, floor)
    H.fixed += [("c_lv_rampside_w", 7, 11, 3, 1), ("c_lv_rampside_e", 13, 11, 3, 3), ("c_lv_towngate", 10, 5, 12, 0),
                ("c_lv_townwall", 5, 6, 12, 0), ("c_lv_townwall", 15, 6, 12, 0), ("c_boat", 4, 11, 4, 0), ("c_boat", 16, 11, 4, 1)]
    block_rect(H, 8, 5, 9, 5)
    block_rect(H, 11, 5, 12, 5)
    H.block += [(x, 6) for x in list(range(3, 8)) + list(range(13, 18))] + [(7, z) for z in range(7, 16)] + [(13, z) for z in range(7, 16)]
    for model, x, z, base, yaw in (("c_house_shop", 7, 2, 3, 0), ("c_house_cot", 4, 3, 3, 0), ("c_house_low", 16, 3, 3, 0),
                                   ("c_house_back", 2, 1, 5, 0), ("c_house_cot", 19, 1, 3, 0), ("c_house_low", 3, 18, 3, 0),
                                   ("c_house_cot", 16, 18, 3, 0)):
        house(H, model, x, z, base, yaw)
    dress(H, name, [("c_cart", 6, 17, 1), ("c_f_sacks", 12, 17, 0), ("c_f_crates", 13, 18, 0), ("c_hives", 6, 20, 0),
                    ("c_f_rack", 14, 16, 0), ("c_stall_cloth", 14, 4, 0), ("c_brazier", 8, 6, 0), ("c_brazier", 12, 6, 0)])
    for c in sorted(water):
        if M.hsh(name, "rock", *c) % 7 == 0:
            H.fixed.append(("c_boulder_a", c[0], c[1], 3, M.hsh(name, "ry", *c) % 4))
    lavender_slopes(H, name, water, set(span), {(x, z) for x in range(6, 15) for z in range(0, 21)})
    H.arena = (10, 11)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cypress", 40, 30, 9
    return H


@plan("bridge", "lavender_grove", 2, "The Gardener's Crossing")
def two_crags(s, name):
    """Two crags on opposite corners pour with wisteria; the road zigzags between them over two short bridges and the
    gardener's island, where the pavilion stands."""
    H = new_plan(7)
    H.fixed = []
    road = {(10, 20): 6, (10, 19): 6}
    road.update({(x, 18): 6 for x in range(6, 11)})
    road.update({(6, z): lv for z, lv in zip(range(17, 9, -1), (6, 7, 7, 7, 7, 8, 8, 8))})
    road.update({(x, 10): 8 for x in range(7, 15)})
    road.update({(14, z): lv for z, lv in zip(range(9, 1, -1), (8, 8, 7, 7, 7, 7, 7, 7))})
    road.update({(x, 2): 7 for x in range(10, 14)})
    road.update({(10, 1): 7, (10, 0): 7})
    span1 = {(x, z): road[(6, z)] for x in range(5, 8) for z in range(13, 18)}
    span2 = {(x, z): road[(14, z)] for x in range(13, 16) for z in range(3, 8)}
    spans = {**span1, **span2}
    isle = {z: r for z, r in zip(range(6, 13), ((8, 11), (8, 12), (8, 15), (6, 15), (5, 15), (5, 13), (5, 10)))}
    island = {(x, z) for z, (a, b) in isle.items() for x in range(a, b + 1)}
    nw = {z: e for z, e in zip(range(0, 12), (7, 7, 7, 7, 6, 6, 4, 4, 3, 3, 3, 2))}
    se = {z: w for z, w in zip(range(11, 21), (19, 18, 17, 17, 15, 15, 15, 14, 14, 14))}
    high = {(x, z) for z, e in nw.items() for x in range(e + 1)} | {(x, z) for z, w in se.items() for x in range(w, 21)}

    def zone(x, z):
        if (x, z) in spans:
            return spans[(x, z)]
        if (x, z) in island:
            return 8
        if (x, z) in high:
            if x < 10:                                                               # the north-west crag, the taller
                if z >= 9:
                    return 14 if x == 0 else 11
                if z >= 6:
                    return 22 if x == 0 else 19 if x <= 2 else 15
                if x == 0:
                    return 13 if z <= 3 else 18
                if x <= 3:
                    return 27
                if z <= 3:
                    return 22 if x <= 5 else 16
                return 20 if x == 4 else 13
            if z <= 13:                                                              # the south-east crag, kept lower
                return 8
            if z in (15, 16) and x <= 16:
                return 11
            if x >= 18:
                return 17 if z >= 17 else 14 if z >= 15 else 11
            return 12 if x >= 16 and z >= 17 else 9
        if z >= 18 or (z == 17 and x <= 2):
            return 6
        if z <= 2:
            return 12 if x >= 18 else 7
        return 3

    h, floor = ground(s, road, zone, keep=set(spans) | island)
    water = {c for c in h if h[c] == 3 and c not in spans}
    stone = water | set(spans) | island | high
    finish(H, h, road, floor, {c: Blocks.STONE for c in stone if c not in floor}, keep=set(h))
    water_cells(H, h, water, floor)
    H.fixed += [("c_vb_canalside", 4, 15, 3, 1), ("c_vb_canalside", 8, 15, 3, 3), ("c_vb_canalside", 12, 5, 3, 1),
                ("c_vb_canalside", 16, 5, 3, 3)]
    H.fixed += [("c_lv_fall8", x, z, 11 if z == 9 else 3, 0) for x in (1, 2) for z in (9, 12)]   # the fall off the tall crag
    H.fixed += [("c_lv_fall8", 14, 15, 3, 1), ("c_lv_fall8", 14, 16, 3, 1)]                     # and off the other
    H.block += [(4, z) for z in range(13, 18)] + [(8, z) for z in range(13, 18)] + [(12, z) for z in range(3, 8)] + [(16, z) for z in range(3, 8)]
    H.block = [c for c in H.block if c not in road]
    H.fixed += [("c_lv_pavilion", 10, 7, h[(10, 7)], 0), ("c_lv_wisteria", 6, 12, road[(6, 12)], 0),
                ("c_lv_wisteria", 14, 8, road[(14, 8)], 0), ("c_boat", 11, 15, 4, 0), ("c_boat", 7, 4, 4, 1), ("c_boat", 17, 8, 4, 1)]
    H.block += [(9, 6), (11, 6), (9, 8), (11, 8)]
    falls = {(1, 9), (2, 9), (1, 12), (2, 12), (14, 15), (14, 16)}
    for x, z in sorted(h):                                                           # the wisteria, on every face of both crags
        if (x, z) in falls or (x, z) in spans:
            continue
        for (wx, wz), yaw in (((x, z - 1), 0), ((x - 1, z), 3), ((x + 1, z), 1), ((x, z + 1), 2)):
            if (wx, wz) not in high:
                continue
            drop = h[(wx, wz)] - h[(x, z)]
            if drop >= 3 and M.hsh(name, "wis", x, z, yaw) % 5 < 3:
                H.fixed.append(("c_lv_curtain" if drop >= 7 else "c_lv_curtain_s", x, z, h[(wx, wz)], yaw))
    old_wood(H, [(2, 2)])
    H.fixed.append(("c_lv_crownfall", 2, 2, h[(2, 2)], 0))
    for model, x, z, base, yaw in (("c_house_low", 19, 18, 3, 0), ("c_house_cot", 19, 1, 3, 0)):
        house(H, model, x, z, base, yaw)
    dress(H, name, [("c_f_table", 12, 11, 0), ("c_f_rack", 8, 20, 0), ("c_hives", 3, 20, 0), ("c_trellis", 12, 20, 0),
                    ("c_f_crates", 15, 1, 0), ("c_well", 13, 0, 0), ("c_brazier", 8, 8, 0)])
    for c in sorted(water):
        if M.hsh(name, "rock", *c) % 11 == 0 and c not in falls:
            H.fixed.append(("c_boulder_a", c[0], c[1], 3, M.hsh(name, "ry", *c) % 4))
    lavender_slopes(H, name, water, set(spans), {(x, z) for x in range(4, 17) for z in range(0, 21)})
    for x, z in ((1, 19), (17, 1), (3, 7)):
        H.props.append(("c_tree_willow", x, z, 0))
    H.reeds = sorted(c for c in grow(water, 1) - water if c in h and h[c] <= 8 and M.hsh(name, "rd", *c) % 3 == 0)
    H.arena = (10, 10)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cypress", 40, 30, 9
    return H


@plan("bridge", "lavender_grove", 3, "The Mirror Pond")
def mirror_pond(s, name):
    """One high humped bridge over a still pond; the beds climb all round it in rings, and a little chapel looks down."""
    H = new_plan(9)
    H.fixed = []
    road = lane([(10, 20), (10, 18), (6, 18), (3, 16), (3, 11)], [6, 6, 7, 7])
    road.update({(x, 11): lv for x, lv in zip(range(4, 17), (7, 7, 8, 9, 10, 11, 11, 11, 10, 9, 8, 7, 7))})
    road.update(lane([(17, 11), (18, 9), (18, 7), (17, 4), (14, 2), (10, 1), (10, 0)], [7, 8, 9, 10, 11, 11]))
    span = {(x, z): road[(x, 11)] for x in range(5, 16) for z in (10, 11, 12)}

    def ring(x, z):
        return math.hypot((x - 10) / 7.4, (z - 10.5) / 5.8) + 0.22 * (_vn(name, "pond", x, z, 4, 4) - 0.5)

    pond = {(x, z) for x in range(W) for z in range(W) if ring(x, z) < 1.0} | {(x, z) for x in range(5, 16) for z in (9, 13)}

    def zone(x, z):
        if (x, z) in span:
            return span[(x, z)]
        if (x, z) in pond:
            return 3
        d = ring(x, z)
        lv = 5 if d < 1.16 else 7 if d < 1.34 else 9 if d < 1.5 else 11 if d < 1.66 else 13 if d < 1.82 else 17
        if (x <= 1 or x >= 19) and z <= 5:
            lv = 21
        return min(lv, 6 if z >= 19 else 8) if z >= 16 else lv

    h, floor = ground(s, road, zone, keep=pond | set(span))
    water = {c for c in pond - set(span) if h[c] == 3}
    finish(H, h, road, floor, {c: Blocks.STONE for c in set(span) if c not in floor}, keep=water | set(span))
    water_cells(H, h, water, floor)
    H.fixed += [("c_lv_moonside", 10, 13, 3, 0), ("c_lv_moonside", 10, 9, 3, 2), ("c_boat", 6, 14, 4, 0), ("c_boat", 13, 7, 4, 1)]
    H.fixed.append(("c_cm_chapel", 7, 2, h[(7, 2)], 0))
    block_rect(H, 6, 1, 8, 3)
    for model, x, z, base, yaw in (("c_house_cot", 17, 18, 3, 0), ("c_house_low", 3, 3, 3, 0)):
        house(H, model, x, z, base, yaw)
    dress(H, name, [("c_hives", 5, 20, 0), ("c_f_sacks", 8, 19, 0), ("c_cart", 13, 19, 1), ("c_f_rack", 15, 17, 0), ("c_brazier", 9, 2, 0)])
    lavender_slopes(H, name, water, set(span), {(x, z) for x in range(5, 16) for z in range(14, 21)})
    for x, z in ((4, 14), (16, 14), (4, 6)):
        H.props.append(("c_tree_willow", x, z, 0))
    H.reeds = sorted(c for c in grow(water, 1) - water if c in h and h[c] <= 5 and M.hsh(name, "rd", *c) % 2 == 0)
    H.arena = (10, 11)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cypress", 40, 30, 9
    return H


@plan("stair", "river_valley", 1, "The Chapel Rock")
def chapel_rock(s, name):
    """A rock stands alone in the river with the church on its head; the pilgrims' stair winds up its side and crosses back to
    the cliff on a high bridge."""
    H = new_plan(8)
    H.fixed = []
    path = [((10, 20), 6), ((10, 19), 6), ((10, 18), 6), ((10, 17), 6), ((10, 16), 6), ((9, 16), 6), ((8, 16), 7), ((7, 16), 7),
            ((6, 16), 8), ((6, 15), 8), ((6, 14), 9), ((6, 13), 9), ((6, 12), 10), ((6, 11), 10), ((6, 10), 11), ((6, 9), 11),
            ((6, 8), 12), ((6, 7), 12), ((6, 6), 13), ((7, 6), 13), ((8, 6), 14), ((9, 6), 14), ((10, 6), 14), ((10, 5), 14),
            ((10, 4), 14), ((10, 3), 14), ((10, 2), 14), ((10, 1), 14), ((10, 0), 14)]
    road = dict(path)
    stair = {(5, z): road[(6, z)] for z in range(6, 17)}                             # the stair is two wide up the west side
    stair.update({(x, 5): road[(x, 6)] for x in range(6, 9)})
    stair.update({(x, 17): road[(x, 16)] for x in range(6, 10)})
    stair.update({(x, z): 11 for x in (3, 4) for z in (10, 11)})                     # the resting ledge half way up
    deck = {(x, z): 14 for x in (9, 11) for z in range(0, 7)}                       # the high bridge back to the north cliff
    gate = {(x, 17): 6 for x in (9, 10, 11)}
    rock = {z: r for z, r in zip(range(6, 17), ((9, 13), (7, 14), (7, 15), (7, 15), (7, 16), (7, 16), (7, 16), (7, 15), (7, 15), (7, 14), (7, 12)))}
    crag = {(x, z) for z, (a, b) in rock.items() for x in range(a, b + 1)}

    def zone(x, z):
        for part in (stair, deck, gate):
            if (x, z) in part:
                return part[(x, z)]
        if (x, z) in crag:                                                           # the rock, in broad broken ledges
            lv = 20
            for x0, x1, z0, z1, k in ((13, 16, 6, 16, 15), (15, 16, 10, 13, 11), (13, 14, 8, 9, 23), (7, 16, 15, 16, 9),
                                      (7, 16, 13, 14, 15), (8, 9, 13, 13, 21), (11, 12, 14, 14, 12), (11, 13, 6, 7, 25),
                                      (7, 7, 10, 12, 22), (7, 7, 13, 16, 14), (8, 12, 8, 12, 30), (12, 12, 8, 8, 26),
                                      (12, 12, 12, 12, 26), (8, 8, 12, 12, 26), (13, 13, 10, 11, 24)):
                if x0 <= x <= x1 and z0 <= z <= z1:
                    lv = k
            return lv
        if z <= 2:                                                                   # the north cliff, higher on the west
            return 22 if x <= 3 else 19 if x <= 6 else 17 if x >= 18 else 14
        if z == 3 and x <= 6:
            return 19
        if z >= 18:
            return 9 if x <= 2 else 6
        if x <= 1:                                                                   # one gorge wall; the east side lies open
            return 17 if z <= 7 else 12 if z <= 12 else 8
        if x >= 19:
            return 12 if z <= 5 else 8 if z <= 10 else 6 if z >= 15 else 3
        return 3

    keep = set(stair) | set(deck) | set(gate) | crag
    h, floor = ground(s, road, zone, keep=keep)
    water = {c for c in h if h[c] == 3 and c not in keep}
    finish(H, h, road, floor, {c: Blocks.STONE for c in water | set(stair) | set(deck) | set(gate) if c not in floor}, keep=set(h))
    water_cells(H, h, water, floor)
    H.fixed += [("c_br_stubside", 8, 3, 3, 1), ("c_br_stubside", 12, 3, 3, 3), ("c_boat", 3, 14, 4, 0), ("c_boat", 17, 15, 4, 1),
                ("c_boat", 14, 3, 4, 1)]
    H.fixed += [("c_lv_fall16", x, 4, 3, 0) for x in (3, 4, 5)]
    on(H, "c_church", 10, 10, h[(10, 10)], 5)
    block_rect(H, 9, 9, 11, 11)
    for model, x, z, base, yaw in (("c_house_cot", 3, 19, 3, 0), ("c_house_low", 17, 19, 3, 0), ("c_house_cot", 16, 1, 3, 0),
                                   ("c_house_low", 15, 12, 3, 0)):
        house(H, model, x, z, base, yaw)
    H.fixed.append(("c_lv_fall8", 17, 11, 3, 3))                                     # a spring off the shoulder, under the hut
    dress(H, name, [("c_brazier", 3, 10, 0), ("c_f_table", 3, 11, 0), ("c_brazier", 8, 20, 0), ("c_brazier", 12, 20, 0),
                    ("c_stall_bread", 6, 20, 0), ("c_cart", 13, 19, 0), ("c_f_crates", 14, 1, 0)])
    for c in sorted(water):
        if M.hsh(name, "rock", *c) % 9 == 0:
            H.fixed.append(("c_boulder_a", c[0], c[1], 3, M.hsh(name, "ry", *c) % 4))
    greenery(H, name, water, set(stair) | set(deck) | set(gate), {(x, z) for x in range(3, 14) for z in range(5, 21)}, 4)
    H.reeds = sorted(c for c in grow(water, 1) - water if c in h and h[c] <= 6 and M.hsh(name, "rd", *c) % 3 == 0)
    H.arena = (10, 18)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 40, 40, 9
    return H


@plan("stair", "river_valley", 2, "The Falls Stair")
def falls_stair(s, name):
    """A wide fall comes off the north-west cliff in two drops; the stair switches back up the mountain beside it."""
    H = new_plan(8)
    H.fixed = []
    path = [(10, z) for z in range(20, 12, -1)] + [(x, 13) for x in range(11, 18)] + [(17, 12), (17, 11), (17, 10)]
    path += [(x, 10) for x in range(16, 10, -1)] + [(11, 9), (11, 8), (11, 7)] + [(x, 7) for x in range(12, 17)]
    path += [(16, 6), (16, 5), (16, 4), (16, 3)] + [(x, 3) for x in range(15, 9, -1)] + [(10, 2), (10, 1), (10, 0)]
    levels = [6] * 8 + [7, 7, 8, 8, 9, 9, 10] + [11, 11, 12] + [12, 13, 13, 14, 14, 15] + [15, 16, 17] + [17, 18, 18, 19, 20]
    levels += [20, 21, 21, 22] + [22, 23, 23, 24, 24, 25] + [25, 25, 25]
    assert len(path) == len(levels), (len(path), len(levels))
    road = dict(zip(path, levels))
    row = {z: {c[0]: lv for c, lv in road.items() if c[1] == z} for z in (13, 10, 7, 3)}
    bridge = {(x, z): 6 for x in (9, 10, 11) for z in range(14, 18)}

    def at(z, x):
        r = row[z]
        return r[min(r, key=lambda k: abs(k - x))]

    def zone(x, z):
        if (x, z) in bridge:
            return 6
        if x >= 10:                                                                  # the mountain, a terrace to each flight
            if z <= 1:
                return 29 if x >= 14 else 25
            for zz, lo, hi in ((3, 2, 5), (7, 6, 8), (10, 9, 11), (13, 12, 13)):
                if lo <= z <= hi:
                    return at(zz, x) + (3 if x >= 19 else 0)
        if x <= 9:
            if z <= 4:                                                               # the cliff the water comes off
                return 30 if x <= 2 else 27
            if z <= 7:
                return 24 if x <= 1 else 19
            if x == 0:
                return 17 if z <= 11 else 12 if z <= 15 else 8
        if z >= 18:
            return 8 if x >= 18 else 6
        if x >= 19:
            return 10
        return 3

    h, floor = ground(s, road, zone, keep={(x, z) for x in range(21) for z in range(0, 18)} - set(road))
    water = {c for c in h if h[c] == 3 and c not in bridge}
    finish(H, h, road, floor, {c: Blocks.STONE for c in water | set(bridge) if c not in floor}, keep=set(h))
    water_cells(H, h, water, floor)
    ledge = {(x, z) for x in range(4, 8) for z in (6, 7)}   # the pool between the two falls
    water_cells(H, h, ledge, floor, "c_pc_water19")
    H.fixed += [("c_lv_fall16", x, 8, 3, 0) for x in range(3, 9)] + [("c_lv_fall8", x, 5, 19, 0) for x in range(4, 8)]
    H.fixed += [("c_lv_walkside", 8, 15, 3, 1), ("c_lv_walkside", 12, 15, 3, 3)]
    H.fixed += [("c_boat", 3, 14, 4, 0), ("c_boat", 6, 11, 4, 1), ("c_boat", 15, 16, 4, 1)]
    falls = {(x, 8) for x in range(3, 9)}
    for c in sorted(water - falls):
        if M.hsh(name, "rock", *c) % 9 == 0:
            H.fixed.append(("c_boulder_a", c[0], c[1], 3, M.hsh(name, "ry", *c) % 4))
    for model, x, z, base, yaw in (("c_house_cot", 3, 19, 3, 0), ("c_house_low", 17, 19, 3, 0), ("c_house_cot", 17, 1, 3, 0),
                                   ("c_house_low", 1, 2, 3, 0)):
        house(H, model, x, z, base, yaw)
    dress(H, name, [("c_wf_shrine", 18, 13, 0), ("c_wf_shrine", 10, 9, 0), ("c_wf_shrine", 17, 6, 0), ("c_brazier", 12, 2, 0),
                    ("c_brazier", 8, 20, 0), ("c_brazier", 12, 20, 0), ("c_f_table", 6, 19, 0), ("c_f_crates", 14, 19, 0)])
    greenery(H, name, water, set(bridge), {(x, z) for x in range(8, 18) for z in range(2, 21)} | {(x, z) for x in range(3, 9) for z in range(5, 9)}, 3)
    H.reeds = sorted(c for c in grow(water, 1) - water if c in h and h[c] <= 6 and M.hsh(name, "rd", *c) % 3 == 0)
    H.arena = (10, 19)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 40, 40, 9
    return H


@plan("stair", "river_valley", 3, "The Weir Steps")
def weir_steps(s, name):
    """The river comes down diagonally in four pools; fishers live on the near bank and the stair crosses to the far one."""
    H = new_plan(8)
    H.fixed = []
    path = [(10, 20), (10, 19), (11, 19), (12, 19), (13, 19), (14, 19)] + [(14, z) for z in range(18, 11, -1)]
    path += [(x, 12) for x in range(13, 3, -1)] + [(4, z) for z in range(11, 3, -1)] + [(x, 4) for x in range(5, 11)] + [(10, z) for z in range(3, -1, -1)]
    levels = [6] * 6 + [7, 7, 8, 9, 10, 11, 11] + [11] * 10 + [11, 12, 12, 13, 13, 14, 14, 15] + [15, 16, 16, 17, 17, 17] + [17] * 4
    assert len(path) == len(levels), (len(path), len(levels))
    road = dict(zip(path, levels))
    bridge = {(x, z): 11 for x in range(5, 12) for z in (11, 12, 13)}

    def pool(z):                                                                     # the weirs run straight across, facing the way in
        return 3 if z >= 15 else 7 if z >= 10 else 11 if z >= 5 else 15

    def zone(x, z):
        if (x, z) in bridge:
            return 11
        if abs(x + z - 20) <= 3:                                                     # the river
            return pool(z)
        bx, bz = x // 4 * 4 + 2, z // 4 * 4 + 2                                      # the banks in broad blocks
        v, base = bx + bz - 20, max(pool(z), pool(bz))
        if x + z < 20:                                                               # the far bank climbs to a crag in the corner
            return 29 if v <= -12 else min(27, base + (11 if v <= -6 else 5))
        return base + (2 if v <= 8 else 4)

    h, floor = ground(s, road, zone, keep={(x, z) for x in range(21) for z in range(21)} - set(road))
    water = {c for c in h if abs(c[0] + c[1] - 20) <= 3 and c not in bridge and c not in road}
    finish(H, h, road, floor, {c: Blocks.STONE for c in water | set(bridge) if c not in floor}, keep=set(h))
    for lv in (3, 7, 11, 15):                                                        # each pool at its own height
        water_cells(H, h, {c for c in water if h[c] == lv}, floor, "c_pc_water%d" % lv)
    for x, z in sorted(water):                                                       # a weir wherever one pool drops to the next
        for n, yaw in (((x, z - 1), 0),):
            if n in water and h[n] - h[(x, z)] == 4:
                H.fixed.append(("c_lv_fall4", x, z, h[(x, z)], yaw))
                break
    for model, x, z, base, yaw in (("c_house_cot", 17, 11, 3, 0), ("c_house_low", 18, 16, 3, 0), ("c_house_shop", 11, 17, 3, 0),
                                   ("c_house_cot", 19, 7, 3, 0), ("c_house_low", 5, 18, 3, 0)):
        house(H, model, x, z, base, yaw)
    H.fixed += [("c_mw_wheel", 13, 10, 7, 0), ("c_boat", 2, 18, 4, 0), ("c_boat", 9, 14, 8, 1), ("c_boat", 16, 4, 16, 0),
                ("c_wf_shrine", 8, 3, h[(8, 3)], 0)]
    for c in sorted(water):
        if M.hsh(name, "rock", *c) % 8 == 0:
            H.fixed.append(("c_boulder_a", c[0], c[1], h[c], M.hsh(name, "ry", *c) % 4))
    dress(H, name, [("c_f_rack", 8, 19, 0), ("c_f_casks", 15, 20, 0), ("c_washing", 17, 14, 0), ("c_stall_bread", 16, 19, 0),
                    ("c_f_table", 13, 17, 0), ("c_brazier", 3, 12, 0), ("c_brazier", 15, 12, 0), ("c_f_crates", 12, 20, 0)])
    near = {(x, z) for x in range(8, 21) for z in range(10, 21)} | {(x, z) for x in range(2, 12) for z in range(2, 13)}
    greenery(H, name, water, set(bridge), near, 3)
    H.reeds = sorted(c for c in grow(water, 1) - water if c in h and h[c] <= 9 and M.hsh(name, "rd", *c) % 3 == 0)
    H.arena = (10, 12)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 40, 40, 9
    return H


# ------------------------------------------------------------------------------------------------- deep forest stairs
# Layouts approved by the owner 2026-12-09 ("Build all three"). Detailed 2026-12-09.
def wooded(H, name, arena, water, ledge=()):
    for c in sorted(water):
        if M.hsh(name, "rock", *c) % 8 == 0:
            H.fixed.append(("c_boulder_a", c[0], c[1], H.h[c], M.hsh(name, "ry", *c) % 4))
    H.reeds = sorted(c for c in grow(water, 1) - water if c in H.h and H.h[c] <= 12 and M.hsh(name, "rd", *c) % 3 == 0)
    H.reeds += sorted(c for c in ledge if M.hsh(name, "rd", *c) % 3 == 0)
    H.arena = arena
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "c_tree_tall", 40, 40, 9
    return H


@plan("stair", "deep_forest", 1, "The Stair Tree")
def stair_tree(s, name):
    """The foresters hollowed out a stump as thick as a tower and live in it; their gallery stair winds round it and leaves
    along the west cliff to the north."""
    H = new_plan(8)
    H.fixed = []
    path = [(10, z) for z in range(20, 15, -1)] + [(x, 16) for x in range(11, 15)] + [(14, z) for z in range(15, 5, -1)]
    path += [(x, 6) for x in range(13, 3, -1)] + [(4, z) for z in range(7, 13)] + [(3, 12), (2, 12)]
    path += [(2, z) for z in range(11, 1, -1)] + [(x, 2) for x in range(3, 11)] + [(10, 1), (10, 0)]
    road = {c: 6 + max(0, min(16, (i - 4) // 2)) for i, c in enumerate(path)}
    wide = {(15, z): road[(14, z)] for z in range(6, 17)}
    wide.update({(x, 5): road[(x, 6)] for x in range(4, 15)})
    wide.update({(3, z): road[(4, z)] for z in range(6, 12)})
    wide[(15, 5)] = road[(14, 6)]
    gallery = (set(wide) | {c for c in path if 11 <= c[0] <= 14 or c[1] == 6 or c[0] == 4 or c == (3, 12)}) - {(10, 2)}
    pool = {(x, z) for x in range(17, 21) for z in range(6, 17)}

    def zone(x, z):
        if (x, z) in wide:
            return wide[(x, z)]
        if (x, z) in pool:
            return 3
        if x <= 1:
            return 28 if z <= 3 else 25 if z <= 8 else 20 if z <= 13 else 13 if z <= 16 else 8
        if z <= 1:
            return 28 if x <= 2 else 22 if x <= 13 else 27
        if x == 2:
            return 17 if z <= 15 else 8
        if x >= 16 and z <= 5:
            return 18
        if z <= 4:
            return 24 if x >= 14 else 14
        if z >= 18 and x <= 4:
            return 9
        if max(abs(x - 9), abs(z - 11)) <= 4:
            return 3
        return 6

    h, floor = ground(s, road, zone, r=0, keep={(x, z) for x in range(21) for z in range(21)} - set(road))
    skin = {c: Blocks.STONE for c in pool if c not in floor}
    skin.update({c: Blocks.WOOD for c in gallery})
    finish(H, h, road, floor, skin, keep=set(h))
    H.earth = gallery
    water_cells(H, h, pool, floor)
    H.fixed += [("c_lv_fall15", x, 6, 3, 0) for x in range(17, 21)]
    H.fixed.append(("c_df_stump", 9, 11, 3, 0))
    block_rect(H, 6, 8, 12, 14)
    house(H, "c_house_cot", 2, 19, 3)
    dress(H, name, [("c_woodstack", 7, 19, 0), ("c_vb_logs", 13, 19, 1), ("c_wt_axestump", 6, 18, 0), ("c_f_table", 7, 17, 0), ("c_brazier", 8, 20, 0), ("c_brazier", 12, 20, 0), ("c_woodstack", 4, 1, 0),
                    ("c_brazier", 12, 1, 0), ("c_wf_shrine", 16, 17, 0), ("c_f_casks", 12, 15, 0), ("c_f_crates", 6, 15, 0),
                    ])
    greenery(H, name, pool, gallery, {(x, z) for x in range(4, 17) for z in range(4, 21)}, 4)
    old_wood(H, [(19, 2), (1, 6), (18, 19), (15, 1)])
    return wooded(H, name, (10, 18), pool)


@plan("stair", "deep_forest", 2, "The Root Gate")
def root_gate(s, name):
    """A giant sits astride the cliff's lip with its roots down the face; travellers climb to it, leave a candle at the
    shrines and pass under it. A warden keeps the top."""
    H = new_plan(8)
    H.fixed = []
    path = [(10, z) for z in range(20, 16, -1)] + [(x, 17) for x in range(11, 17)] + [(16, 16), (16, 15), (16, 14)]
    path += [(x, 14) for x in range(15, 11, -1)] + [(12, z) for z in range(13, 5, -1)] + [(11, 6), (10, 6)]
    path += [(10, z) for z in range(5, -1, -1)]
    road = {c: 6 + min(10, max(0, (i - 3) * 10 // 16)) for i, c in enumerate(path)}
    for c in path[path.index((11, 6)):]:
        road[c] = 17 if c[1] >= 4 else 18
    channel = {(x, z) for x in (3, 4, 5) for z in range(0, 14)}
    pool = {(x, z) for x in range(1, 8) for z in range(14, 21) if z < 18 or x < 6}

    def zone(x, z):
        if (x, z) in channel:
            return 11
        if (x, z) in pool:
            return 3
        if z <= (13 if x <= 6 else 11 if x <= 14 else 9):                            # the cliff, running down to the east
            if x <= 1:
                return 26 if z <= 5 else 22
            if x >= 18:
                return 24 if z <= 4 else 20
            if x >= 14 and z <= 3:
                return 21
            if (x <= 8 or x >= 12) and z <= 1:
                return 22
            return 16
        if x == 0:
            return 12
        if x >= 19:
            return 14 if z <= 14 else 9
        if x >= 17 and z <= 13:
            return 11
        return 6

    h, floor = ground(s, road, zone, keep=channel | pool)
    water = {c for c in pool if h[c] == 3}
    high = {c for c in channel if h[c] == 11}
    finish(H, h, road, floor, {c: Blocks.STONE for c in channel | pool if c not in floor}, keep=set(h))
    water_cells(H, h, water, floor)
    water_cells(H, h, high, floor, "c_pc_water11")
    H.fixed += [("c_lv_fall8", x, 14, 3, 0) for x in (3, 4, 5)]
    H.fixed.append(("c_df_roottree", 12, 9, 16, 0))
    for x in (9, 10, 14, 15):
        H.block += [(x, z) for z in (8, 9, 10) if (x, z) not in road]
    house(H, "c_house_low", 15, 2, 3)
    house(H, "c_house_cot", 17, 19, 3)
    dress(H, name, [("c_wf_shrine", 17, 17, 0), ("c_wf_shrine", 13, 12, 0), ("c_wf_shrine", 9, 6, 0), ("c_brazier", 8, 20, 0),
                    ("c_brazier", 12, 20, 0), ("c_brazier", 12, 5, 0), ("c_woodstack", 18, 2, 0), ("c_vb_logs", 13, 20, 1), ("broken_wall_mid", 8, 15, 0), ("broken_wall_low", 9, 15, 0)])
    greenery(H, name, water | high, (), {(x, z) for x in range(7, 20) for z in range(6, 21)}, 4)
    old_wood(H, [(1, 3), (19, 2), (7, 3), (18, 4)])
    return wooded(H, name, (10, 18), water | high)


@plan("stair", "deep_forest", 3, "The Foresters' Lofts")
def foresters_lofts(s, name):
    """The foresters bridged their fern gully three times, each crossing higher, and slung their lofts under the walks."""
    H = new_plan(8)
    H.fixed = []
    path = [(10, 20), (10, 19), (10, 18)] + [(x, 18) for x in range(11, 17)] + [(16, z) for z in range(17, 13, -1)]
    path += [(x, 14) for x in range(15, 3, -1)] + [(4, z) for z in range(13, 8, -1)] + [(x, 9) for x in range(5, 17)]
    path += [(16, z) for z in range(8, 3, -1)] + [(x, 4) for x in range(15, 9, -1)] + [(10, z) for z in range(3, -1, -1)]
    road = {c: 6 + min(18, max(0, (i - 3) * 2 // 5)) for i, c in enumerate(path)}
    walks = {(x, z + 1): road[(x, z)] for z in (14, 9, 4) for x in range(6, 15) if (x, z) in road}
    gully = {(x, z) for x in range(6, 15) for z in range(3, 18)}

    def zone(x, z):
        if (x, z) in walks:
            return walks[(x, z)]
        if z <= 2:
            return 30 if x <= 3 or x >= 18 else 24
        if x <= 3:
            return 28 if z <= 5 else 22 if z <= 10 else 16 if z <= 15 else 9
        if x >= 18:
            return 30 if z <= 5 else 24 if z <= 9 else 17 if z <= 14 else 11 if z <= 17 else 8
        if (x, z) in gully:
            return 3
        near = min(road, key=lambda c: abs(c[0] - x) + abs(c[1] - z))
        return road[near] if z < 18 else 6

    h, floor = ground(s, road, zone, r=0, keep={(x, z) for x in range(21) for z in range(21)} - set(road))
    spans = set(walks) | {c for c in road if c in gully}
    finish(H, h, road, floor, {c: Blocks.WOOD for c in spans}, keep=set(h))
    H.earth = spans
    for x, z in sorted(spans):
        for dz, yaw in ((1, 0), (-1, 2)):
            n = h[(x, z)] - h.get((x, z + dz), 99)
            if n >= 3:
                H.fixed.append(("c_df_trestle%d" % min(n, 22), x, z, h[(x, z)], yaw))
    for model, x, z in (("c_house_cot", 1, 12), ("c_house_low", 2, 7), ("c_house_cot", 19, 11), ("c_house_low", 18, 1)):
        house(H, model, x, z, 3)                                                     # the foresters' lofts on the banks
    for x, z, drop in ((8, 15, 0), (13, 15, 1), (7, 10, 0), (11, 10, 5), (14, 10, 1), (9, 5, 2), (13, 5, 9)):
        H.fixed.append(("c_df_loft", x, z, h[(x, z)] - drop, 0))
    dress(H, name, [("c_tree_young", 7, 17, 0), ("c_tree_young", 13, 12, 1), ("cliff_pine", 6, 12, 0), ("cliff_pine", 14, 7, 0),
                    ("c_vb_logs", 11, 17, 1), ("c_woodstack", 9, 12, 0), ("c_wt_axestump", 12, 13, 0), ("c_brazier", 8, 20, 0), ("c_brazier", 12, 20, 0), ("c_f_table", 6, 19, 0),
                    ("c_f_casks", 14, 19, 0), ("c_woodstack", 18, 19, 0)])
    greenery(H, name, set(), spans, {(x, z) for x in range(5, 16) for z in range(2, 21)}, 4)
    old_wood(H, [(8, 6), (2, 2), (2, 17), (19, 6)])
    return wooded(H, name, (10, 19), set())


# ------------------------------------------------------------------------------------------------- village basin stairs
# Layouts approved by the owner 2026-12-09 ("Build all three"). Detailed 2026-12-09.
def arcades(H, h, cells):
    """Stacked blind arches on every face of four levels or more that rises beside `cells`."""
    for x, z in sorted(cells):
        for dx, dz, yaw in ((0, -1, 0), (-1, 0, 3), (0, 1, 2), (1, 0, 1)):
            lv = h[(x, z)]
            while h.get((x + dx, z + dz), 0) - lv >= 4:
                H.fixed.append(("c_lv_blind", x, z, lv, yaw))
                lv += 4


def town(H, name, arena, props, water=frozenset(), clear=()):
    """A town's dressing: the plan's own wares where there is room, a few trees off the way, gardens and moss everywhere else."""
    for model, x, z in props:
        if (x, z) not in H.way and (x, z) not in H.block:
            H.props.append((model, x, z, M.hsh(name, "py", x, z) % 4))
    land = {c for c in H.h if c not in water and c not in H.way and c not in H.block}
    taken = {(p[1], p[2]) for p in H.props}
    grove(H, name, {c for c in land - taken - set(clear) if min(abs(c[0] - w[0]) + abs(c[1] - w[1]) for w in H.way) > 2}, 5,
          ("c_tree_broad", "c_tree_young", "cliff_pine", "c_tree_young"), "tw")
    tufts(H, name, land, 3, "garden", ("c_flowers_a", "c_flowers_b", "c_fern", "c_wf_ferns"))
    H.drape = True
    H.arena = arena
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 40, 40, 9
    return H


@plan("stair", "village_basin", 1, "The Bell Stair")
def bell_stair(s, name):
    """Market day in the tiered town: the stair winds between the houses, under one, to the foot of the bell tower."""
    H = new_plan(8)
    H.fixed = []
    path = [(10, 20), (10, 19), (10, 18), (9, 18), (8, 18)] + [(7, z) for z in range(18, 14, -1)] + [(x, 15) for x in range(8, 14)]
    path += [(13, 14), (13, 13), (13, 12), (14, 12)] + [(15, z) for z in range(12, 8, -1)] + [(x, 9) for x in range(14, 7, -1)]
    path += [(8, z) for z in range(8, 1, -1)] + [(9, 2), (10, 2), (10, 1), (10, 0)]
    road = {c: 6 + min(12, max(0, (i - 3) * 2 // 5)) for i, c in enumerate(path)}

    def zone(x, z):
        if x <= 3 and z <= 4:
            return 23
        if x >= 14 and z <= 7:
            return 18
        return 6 if z >= 17 else 9 if z >= 13 else 12 if z >= 10 else 15 if z >= 6 else 18

    h, floor = ground(s, road, zone)
    finish(H, h, road, floor, {}, keep=set(h))
    for model, x, z in (("c_house_cot", 3, 19), ("c_house_shop", 16, 18), ("c_house_low", 3, 15), ("c_house_tall", 10, 12),
                        ("c_house_cot", 18, 14), ("c_house_shop", 4, 11), ("c_house_low", 19, 9), ("c_house_cot", 12, 6),
                        ("c_house_low", 3, 7), ("c_house_cot", 13, 2)):
        house(H, model, x, z, 3)
    H.fixed += [("c_vb_belltower", 17, 3, h[(17, 3)], 0), ("c_vb_archhouse", 8, 5, h[(8, 5)], 0)]
    block_rect(H, 16, 2, 18, 4)
    H.block += [(7, 4), (7, 5), (7, 6), (9, 4), (9, 5), (9, 6)]
    return town(H, name, (10, 19), [("c_stall_bread", 12, 19), ("c_cart", 13, 18), ("c_f_crates", 6, 20), ("c_brazier", 8, 20),
                ("c_brazier", 12, 20), ("c_washing", 5, 13), ("c_f_casks", 11, 16), ("c_f_table", 9, 16), ("c_well", 6, 13),
                ("c_brazier", 14, 16), ("c_stall_bread", 17, 11), ("c_f_sacks", 17, 12), ("c_cart", 6, 9), ("c_washing", 10, 3),
                ("c_stall_bread", 14, 6), ("c_f_crates", 15, 6), ("c_brazier", 14, 4), ("c_hives", 2, 9), ("c_f_table", 12, 11),
                ("c_f_rack", 1, 17), ("c_woodstack", 19, 17)])


@plan("stair", "village_basin", 2, "The Great Well")
def great_well(s, name):
    """The town draws all its water from one great well, arched round to its spring; the stair climbs round its rim."""
    H = new_plan(8)
    H.fixed = []
    road = {}
    path = list(lane([(10, 20), (10, 18), (14, 18), (16, 15), (16, 8), (14, 5), (9, 4), (5, 5), (3, 7), (3, 3), (6, 1), (10, 1),
                      (10, 0)], [0] * 12))
    for i, c in enumerate(path):
        road[c] = 6 + min(18, max(0, (i - 2) * 3 // 7))
    far = {c: math.hypot(c[0] - 9, c[1] - 11) for c in ((x, z) for x in range(W) for z in range(W))}
    water = {c for c in far if far[c] < 3.2 and c not in road}

    def zone(x, z):
        r = far[(x, z)]
        if r < 3.2:
            return 3
        if r < 4.2:
            return 6
        if z >= 15:                                                                  # the near side lies low: one looks in
            return 6 if z >= 18 or r < 5.6 else 9
        if x >= 18 or (z <= 2 and x >= 13):
            return 28 if z <= 8 else 21 if z <= 12 else 12
        near = min(road, key=lambda c: abs(c[0] - x) + abs(c[1] - z))
        return max(15, road[near] // 3 * 3)

    h, floor = ground(s, road, zone, keep=set(far) - set(road))
    finish(H, h, road, floor, {c: Blocks.STONE for c in far if far[c] < 4.2 and c not in floor}, keep=set(h))
    water_cells(H, h, water, floor)
    arcades(H, h, {c for c in far if far[c] < 4.2 and c not in road})
    H.fixed.append(("c_lv_pavilion", 9, 11, 4, 0))
    for model, x, z in (("c_house_cot", 2, 18), ("c_house_shop", 18, 17), ("c_house_low", 19, 11), ("c_house_tall", 18, 4),
                        ("c_house_cot", 1, 12), ("c_house_low", 14, 1)):
        house(H, model, x, z, 3)
    H.fixed.append(("c_vb_hoist", 9, 5, h[(9, 5)], 0))                              # the bucket frame over the well
    return town(H, name, (10, 19), [("c_brazier", 8, 20), ("c_brazier", 12, 20), ("c_stall_bread", 6, 19), ("c_f_casks", 12, 17),
                ("c_f_table", 6, 16), ("c_washing", 5, 17), ("c_cart", 14, 20), ("c_f_crates", 8, 16), ("c_brazier", 8, 15),
                ("c_brazier", 11, 15), ("c_washing", 1, 15), ("c_woodstack", 19, 14), ("c_hives", 1, 8), ("c_f_sacks", 18, 14),
                ("c_stall_bread", 12, 2), ("c_f_crates", 8, 2)], water,
                {c for c in far if far[c] < 6.5 or (c[1] >= 15 and 4 <= c[0] <= 14)})


@plan("stair", "village_basin", 3, "The Cellar Wall")
def cellar_wall(s, name):
    """Vintage week: a wall of arched wine cellars holds up the upper town, the casks stand in the yard below and the
    stair climbs its face in two long ramps."""
    H = new_plan(8)
    H.fixed = []
    path = [(10, z) for z in range(20, 13, -1)] + [(x, 14) for x in range(11, 18)] + [(17, 13), (17, 12), (17, 11)]
    path += [(x, 11) for x in range(16, 3, -1)] + [(4, z) for z in range(10, 6, -1)] + [(x, 7) for x in range(5, 11)]
    path += [(10, z) for z in range(6, -1, -1)]
    levels = [6] * 7 + [6 + (i - 6) // 2 for i in range(7, 17)] + [11 + (i - 16) // 2 for i in range(17, 30)]
    levels += [18, 19, 20, 21, 22, 22, 23, 23, 24, 24]
    levels += [24] * (len(path) - len(levels))
    road = dict(zip(path, levels))
    ramps = {(x, z): road[(x, 14)] for x in range(11, 17) for z in (12, 13)}
    ramps.update({(x, 10): road[(x, 11)] for x in range(5, 17)})
    ramps.update({(x, z): road[(17, z)] for x in (18,) for z in range(11, 15)})

    def zone(x, z):
        if (x, z) in ramps:
            return ramps[(x, z)]
        if x <= 1:
            return 28 if z <= 11 else 12 if z <= 15 else 8
        if z <= 9:
            return 28 if x >= 19 else 24
        if x >= 19:
            return 20 if z <= 11 else 12 if z <= 15 else 8
        return 6

    h, floor = ground(s, road, zone, r=0, keep={(x, z) for x in range(W) for z in range(W)} - set(road))
    finish(H, h, road, floor, {}, keep=set(h))
    arcades(H, h, {c for c in h if c[1] >= 10 and 1 <= c[0] <= 19})
    for model, x, z in (("c_house_cot", 3, 18), ("c_house_shop", 17, 18), ("c_house_tall", 3, 3), ("c_house_shop", 15, 3),
                        ("c_house_cot", 16, 8), ("c_house_low", 7, 3)):
        house(H, model, x, z, 3)
    H.fixed.append(("c_vb_hoist", 13, 9, 24, 0))
    yard = [("c_f_casks", x, z) for x, z in ((5, 15), (6, 15), (8, 15), (7, 16), (13, 15), (15, 15), (3, 14), (2, 15))]
    return town(H, name, (10, 18), yard + [("c_cart", 7, 17), ("c_cart", 13, 18), ("c_f_crates", 5, 16), ("c_f_sacks", 12, 16),
                ("c_f_table", 8, 18), ("c_stall_bread", 14, 17), ("c_brazier", 8, 20), ("c_brazier", 12, 20), ("c_washing", 2, 12),
                ("c_f_casks", 14, 9), ("c_f_casks", 12, 8), ("c_f_crates", 11, 9), ("c_hives", 12, 2), ("c_f_rack", 11, 4),
                ("c_well", 8, 5), ("c_brazier", 9, 9), ("c_washing", 19, 3), ("c_woodstack", 1, 2)])


# ------------------------------------------------------------------------------------------------- lavender grove stairs
# Layouts approved by the owner 2026-12-09 ("Build all three"). Detailed 2026-12-09.
def lv_dress(H, name, arena, props, clear=(), aisle=lambda x, z: x % 4 == 3):
    """The harvest's wares where there is room, then lavender in rows on all the free ground and cypresses off the way."""
    for model, x, z in props:
        if (x, z) not in H.way and (x, z) not in H.block:
            H.props.append((model, x, z, M.hsh(name, "py", x, z) % 4))
    lavender_slopes(H, name, set(), (), set(clear), aisle)
    H.arena = arena
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cypress", 40, 30, 9
    return H


def stair_lane(pts, base, rise, wait, per):
    """The lane through `pts`, rising `rise` levels from `base`: flat for `wait` tiles, then one level in `per[0] / per[1]`."""
    path = lane(pts, [0] * (len(pts) - 1))
    for i, c in enumerate(path):
        path[c] = base + min(rise, max(0, (i - wait) * per[1] // per[0]))
    return path


@plan("stair", "lavender_grove", 1, "The Wisteria Stair")
def wisteria_stair(s, name):
    """The stair zigzags up under flowering arbours, beneath one giant wisteria on the western crag."""
    H = new_plan(6)
    H.fixed = []
    road = stair_lane([(10, 20), (10, 17), (13, 17), (13, 13), (8, 13), (8, 8), (13, 8), (13, 3), (10, 3), (10, 0)], 6, 12, 3, (5, 2))

    def zone(x, z):
        if x <= 6 and 5 <= z <= 15:                                                  # the crag of the old vine
            return (28 if 7 <= z <= 13 else 23) if x <= 2 else (26 if 8 <= z <= 12 else 21) if x <= 4 else 17
        if z <= 2 and x <= 7:
            return 24
        if x >= 16:
            return 22 if z <= 5 else 16 if z <= 11 else 12 if z <= 15 else 9
        if z >= 18:
            return 6
        near = min(road, key=lambda c: abs(c[0] - x) + abs(c[1] - z))
        return max(6, road[near] // 3 * 3)

    h, floor = ground(s, road, zone)
    finish(H, h, road, floor, {c: Blocks.STONE for c in h if c not in floor and c[0] <= 6 and 5 <= c[1] <= 15}, keep=set(h))
    old_wood(H, [(3, 11), (3, 7)])                                                   # one vine, two great heads
    H.fixed += [("c_lv_crownfall", x, z, h[(x, z)], yaw) for x, z in ((3, 11), (3, 7)) for yaw in (0, 1)]
    H.fixed += [("c_lv_wisteria", x, z, road[(x, z)], yaw) for x, z, yaw in
                ((13, 16, 0), (13, 14, 0), (11, 13, 1), (8, 11, 0), (8, 9, 0), (11, 8, 1), (13, 6, 0), (13, 4, 0))]
    for x, z in sorted(h):                                                           # the flower curtains down the crag
        for dx, dz, yaw in ((0, -1, 0), (-1, 0, 3), (0, 1, 2), (1, 0, 1)):
            wx, wz = x + dx, z + dz
            if wx <= 6 and 5 <= wz <= 15 and h.get((wx, wz), 0) - h[(x, z)] >= 3 and (x, z) not in road and M.hsh(name, "w", x, z, yaw) % 6 < 5:
                H.fixed.append(("c_lv_curtain" if h[(wx, wz)] - h[(x, z)] >= 7 else "c_lv_curtain_s", x, z, h[(wx, wz)], yaw))
    H.fixed += [("c_lv_vinetrunk", 7, z, h[(7, z)], 3) for z in (9, 11) if (7, z) not in road]
    for model, x, z in (("c_house_cot", 18, 2), ("c_house_low", 3, 18), ("c_house_shop", 18, 18), ("c_house_cot", 3, 2)):
        house(H, model, x, z, 3)
    return lv_dress(H, name, (10, 19), [("c_f_rack", 8, 20), ("c_hives", 6, 20), ("c_trellis", 12, 20), ("c_f_table", 15, 17),
                    ("c_f_crates", 15, 14), ("c_cart", 6, 18), ("c_well", 15, 10), ("c_f_sacks", 10, 11), ("c_brazier", 8, 15),
                    ("c_brazier", 15, 8), ("c_hives", 18, 13), ("c_hives", 18, 8), ("c_f_table", 8, 5), ("c_washing", 16, 2),
                    ("c_f_casks", 5, 3)], {c for c in h if c[0] <= 15},
                    lambda x, z: x % 4 == 3 or any(abs(x - a) + abs(z - b) <= 1 for a, b in road))   # the stair stays clear


@plan("stair", "lavender_grove", 2, "The Drying Barn")
def drying_barn(s, name):
    """Harvest week: a great open barn hung with the harvest straddles the climb; the stair runs through it."""
    H = new_plan(6)
    H.fixed = []
    road = stair_lane([(10, 20), (10, 18), (5, 17), (5, 15), (10, 15), (10, 13)], 6, 8, 2, (3, 2))
    road.update({(10, z): 14 for z in range(5, 13)})
    after = lane([(10, 5), (15, 4), (15, 2), (10, 1), (10, 0)], [0] * 4)
    for i, c in enumerate(after):
        road.setdefault(c, 14 + min(4, i // 3))
    pad = {(x, z) for x in range(6, 15) for z in range(4, 15)}

    def zone(x, z):
        if (x, z) in pad:
            return 14
        if z <= 4:                                                                   # the cliff behind the barn
            return 27 if x <= 3 else 23 if x <= 7 else 18 if x <= 16 else 24
        if x <= 6:
            return 20 if z <= 8 else 14 if z <= 12 else 9 if z <= 16 else 6
        if x >= 14:
            return 17 if z <= 7 else 14 if z <= 11 else 11 if z <= 14 else 9 if z <= 17 else 6
        return 11 if z <= 14 else 9 if z <= 16 else 6

    h, floor = ground(s, road, zone, keep=pad)
    finish(H, h, road, floor, {c: Blocks.STONE for c in h if c not in floor and c[1] <= 4}, keep=set(h))
    H.fixed.append(("c_lv_drybarn", 10, 9, 14, 0))
    H.block += [(x, z) for x in (7, 13) for z in (5, 7, 9, 11, 13) if (x, z) not in road]
    for model, x, z in (("c_house_cot", 2, 2), ("c_house_low", 18, 2), ("c_house_shop", 3, 11), ("c_house_cot", 17, 13),
                        ("c_house_low", 16, 19)):
        house(H, model, x, z, 3)
    racks = [("c_f_rack", x, z) for x, z in ((13, 17), (13, 19), (15, 16), (6, 12), (6, 10), (14, 8), (14, 10), (8, 19), (6, 6))]
    return lv_dress(H, name, (10, 19), racks + [("c_f_sacks", 8, 12), ("c_f_sacks", 12, 6), ("c_f_crates", 12, 12), ("c_f_crates", 8, 6),
                    ("c_cart", 14, 13), ("c_f_table", 8, 9), ("c_f_casks", 12, 9), ("c_brazier", 8, 14), ("c_brazier", 12, 14),
                    ("c_hives", 2, 17), ("c_hives", 4, 19), ("c_well", 14, 3), ("c_washing", 5, 3), ("c_f_sacks", 3, 14),
                    ("c_cart", 18, 17)], {c for c in h if 5 <= c[0] <= 15 and 4 <= c[1]})


@plan("stair", "lavender_grove", 3, "The Dovecote Hill")
def dovecote_hill(s, name):
    """One steep round hill; the stair winds across its face, up its side and behind the tall dovecote."""
    H = new_plan(6)
    H.fixed = []
    road = stair_lane([(10, 20), (10, 18), (16, 17), (16, 14), (5, 14), (4, 11), (4, 6), (6, 4), (10, 3), (10, 0)], 6, 12, 3, (7, 2))
    far = {(x, z): math.hypot(x - 10, z - 9) for x in range(W) for z in range(W)}

    def zone(x, z):
        d = far[(x, z)]
        if d < 2.6:
            return 28
        if z == 12 and 6 <= x <= 14:                                                 # a planted shelf breaks the front face
            return 18
        if d < 4:
            return 24
        if x >= 14 and z <= 12:                                                      # the unwalked east face, in broad rings
            return 21 if d < 5.5 else 17 if d < 7.5 else 12 if d < 9.5 else 9
        near = min(road, key=lambda c: abs(c[0] - x) + abs(c[1] - z))
        over = d - far[near]
        if over > 0:                                                                 # outside the stair the hill falls away
            return max(6, (road[near] - int(over) * 2) // 3 * 3)
        return road[near] // 3 * 3 + 6

    h, floor = ground(s, road, zone)
    finish(H, h, road, floor, {c: Blocks.STONE for c in h if c not in floor and far[c] < 4}, keep=set(h))
    plot = [(x, z) for x in range(9, 12) for z in range(8, 11)]
    for c in plot:
        H.h[c] = 28
    H.block += plot
    H.fixed.append(("c_lv_dovecote", 10, 9, 28, 0))
    for model, x, z in (("c_house_cot", 2, 18), ("c_house_low", 18, 3), ("c_house_cot", 2, 2)):
        house(H, model, x, z, 3)
    H.props += [("cypress", x, z, 0) for x, z in ((1, 13), (1, 8), (19, 19), (19, 9), (15, 1), (5, 19), (13, 8), (13, 11))
                if (x, z) not in H.way and (x, z) not in H.block]
    return lv_dress(H, name, (10, 19), [("c_hives", x, z) for x, z in ((6, 17), (7, 17), (13, 19), (2, 7), (2, 11), (18, 15))]
                    + [("c_cart", 13, 16), ("c_well", 8, 17), ("c_f_sacks", 12, 19), ("c_f_crates", 3, 16), ("c_brazier", 8, 20),
                       ("c_brazier", 12, 20), ("c_f_table", 12, 2), ("c_washing", 16, 2), ("c_f_rack", 18, 6), ("c_brazier", 8, 6)],
                    {c for c in h if far[c] < 5 or (c[1] >= 13 and 6 <= c[0] <= 14)}, lambda x, z: int(far[(x, z)]) % 3 == 2)


# ------------------------------------------------------------------------------------------------- cliff terraces stairs
# Layouts approved by the owner 2026-12-09 ("Build all three"). Detailed 2026-12-09.
def ct_dress(H, name, arena, props, clear=(), turf=()):
    """The hill folk's gear where there is room, pines on the heights, young trees below, ferns and flowers on all else."""
    for model, x, z in props:
        if (x, z) not in H.way and (x, z) not in H.block:
            H.props.append((model, x, z, M.hsh(name, "py", x, z) % 4))
    land = {c for c in H.h if c not in H.way and c not in H.block and c not in set(turf)}
    free = land - {(p[1], p[2]) for p in H.props} - set(clear)
    grove(H, name, {c for c in free if H.h[c] >= 17}, 3, ("cliff_pine", "cliff_pine", "c_tree_young"), "high")
    grove(H, name, {c for c in free if H.h[c] < 17}, 5, ("c_tree_young", "cliff_pine", "c_tree_broad"), "low")
    tufts(H, name, land, 2, "green", ("c_fern", "c_wf_ferns", "c_flowers_a", "c_flowers_b", "c_fern"))
    H.drape = True
    H.arena = arena
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 40, 40, 9
    return H


def ct_ground(s, H, road, zone):
    h, floor = ground(s, road, zone)
    finish(H, h, road, floor, {c: Blocks.STONE for c in h if c not in floor and h[c] >= 15}, keep=set(h))
    return h


@plan("stair", "cliff_terraces", 1, "The Great Arch")
def great_arch(s, name):
    """A natural stone arch joins two cliffs high over the gorge; the stair climbs under it and up behind."""
    H = new_plan(6)
    H.fixed = []
    road = stair_lane([(10, 20), (10, 18), (13, 16), (12, 13), (10, 11), (10, 8), (7, 6), (10, 3), (10, 0)], 6, 12, 3, (5, 2))

    def zone(x, z):
        if x <= 5 and 5 <= z <= 14:                                                  # the west abutment
            return (29 if 8 <= z <= 12 else 24) if x <= 2 else (22 if 8 <= z <= 12 else 17)
        if x >= 15 and 5 <= z <= 14:                                                 # the east abutment, the taller
            return (31 if 7 <= z <= 11 else 25) if x >= 18 else (22 if 8 <= z <= 12 else 15)
        if z <= 4:
            return 24 if x <= 3 else 20 if x >= 15 else 15
        if z >= 15:
            return 15 if x <= 2 and z <= 17 else 6 if z >= 18 or x >= 16 else 9
        near = min(road, key=lambda c: abs(c[0] - x) + abs(c[1] - z))
        return max(6, road[near] // 3 * 3 - 3)

    h = ct_ground(s, H, road, zone)
    H.fixed.append(("c_ct_arch", 10, 10, 22, 0))
    for model, x, z in (("c_house_cot", 18, 2), ("c_house_low", 3, 19), ("c_house_cot", 2, 2)):
        house(H, model, x, z, 3)
    H.props += [("cliff_pine", x, z, 0) for x, z in ((1, 10), (19, 9), (3, 9), (16, 12), (18, 19)) if (x, z) not in H.way]
    return ct_dress(H, name, (10, 19), [("c_brazier", 8, 20), ("c_brazier", 12, 20), ("c_cart", 6, 19), ("c_f_sacks", 6, 18),
                    ("c_f_crates", 7, 20), ("c_well", 15, 19), ("c_woodstack", 16, 18), ("c_hives", 14, 3), ("c_f_table", 6, 3),
                    ("c_washing", 16, 2), ("c_brazier", 8, 12), ("c_boulder_a", 7, 15), ("c_boulder_a", 15, 15), ("c_boulder_a", 8, 9)],
                    {(x, z) for x in range(6, 15) for z in range(6, 21)})


@plan("stair", "cliff_terraces", 2, "The Crane Rock")
def crane_rock(s, name):
    """A lone rock holds the keeper's house and a great treadwheel crane; the stair rounds its foot."""
    H = new_plan(6)
    H.fixed = []
    road = stair_lane([(10, 20), (10, 19), (15, 18), (16, 14), (16, 9), (14, 5), (7, 5), (5, 3), (10, 1), (10, 0)], 6, 12, 3, (5, 2))
    rock = {(x, z) for x in range(8, 13) for z in range(8, 14)} | {(7, 9), (7, 10), (7, 11), (13, 10), (13, 11), (13, 12)}

    def zone(x, z):
        if (x, z) in rock:
            return 28
        if z <= 3:
            return 28 if x <= 3 or x >= 15 else 22
        if x >= 18:
            return 26 if z <= 9 else 18 if z <= 14 else 11
        if x <= 3:
            return 22 if z <= 9 else 17 if z <= 14 else 12 if z <= 17 else 6
        if 6 <= x <= 14 and 6 <= z <= 20:                                            # the gorge floor round the rock
            return 6 if z >= 12 or x <= 7 else 9
        near = min(road, key=lambda c: abs(c[0] - x) + abs(c[1] - z))
        return max(6, road[near] // 3 * 3 - 3)

    h = ct_ground(s, H, road, zone)
    for c in rock:
        H.h[c] = 28
    house(H, "c_house_cot", 10, 9, 3)
    on(H, "c_gq_crane", 10, 12, 28, 19, 1)                                          # the jib out west, seen side on
    H.block += [c for c in rock if c not in H.block]
    for model, x, z in (("c_house_low", 3, 19), ("c_house_shop", 19, 19), ("c_house_cot", 19, 2)):
        house(H, model, x, z, 3)
    H.props += [("cliff_pine", x, z, 0) for x, z in ((1, 8), (2, 2), (19, 12), (4, 12), (13, 8)) if (x, z) not in H.way]
    return ct_dress(H, name, (10, 20), [("c_f_crates", 5, 12), ("c_f_sacks", 5, 13), ("c_f_casks", 4, 11), ("c_cart", 6, 13),
                    ("c_f_casks", 6, 11), ("c_f_crates", 4, 14), ("c_brazier", 8, 20), ("c_brazier", 12, 20), ("c_well", 6, 18),
                    ("c_woodstack", 5, 17), ("c_f_table", 13, 16), ("c_hives", 12, 3), ("c_washing", 5, 6), ("c_boulder_a", 8, 16),
                    ("c_boulder_a", 12, 15), ("c_boulder_a", 7, 14)], rock | {(x, z) for x in range(4, 14) for z in range(10, 21)})


@plan("stair", "cliff_terraces", 3, "The Horseshoe Fields")
def horseshoe(s, name):
    """A horseshoe of stepped fields cut into the mountain; the stair sweeps up one arm to the watchtower."""
    H = new_plan(6)
    H.fixed = []
    road = stair_lane([(10, 20), (10, 17), (6, 16), (4, 13), (3, 9), (5, 6), (10, 4), (10, 0)], 6, 12, 3, (5, 2))
    far = {(x, z): math.hypot(x - 10.5, min(0, z - 14)) for x in range(W) for z in range(W)}

    def zone(x, z):
        d = far[(x, z)]
        if d < 3.5:
            return 6
        if d < 6:
            return 10
        if d < 8.5:
            return 14
        if d < 10:
            return 18
        return 30 if (z <= 5 and x >= 13) or x == 0 else 26 if z <= 9 else 22

    h, floor = ground(s, road, zone, r=0)
    finish(H, h, road, floor, {c: Blocks.STONE for c in h if far[c] >= 10 and c not in floor}, keep=set(h))
    for x, z in sorted(h):
        d = far[(x, z)]
        if d >= 10 or (x, z) in H.way:
            continue
        lip = any(h.get((x + dx, z + dz), 99) < h[(x, z)] for dx, dz in ((1, 0), (-1, 0), (0, 1)))
        H.ats.append(("c_cm_wall" if lip else "c_lv_wheat" if d < 3.5 or 6 <= d < 8.5 else "c_flowers_b", x, z, h[(x, z)]))
    plot = [(x, z) for x in range(16, 19) for z in range(3, 6)]
    for c in plot:
        H.h[c] = 29
    H.block += plot
    H.fixed.append(("c_op_tower", 16, 3, 29, 0))
    for model, x, z in (("c_house_cot", 14, 15), ("c_house_low", 3, 19), ("c_house_cot", 3, 2)):
        house(H, model, x, z, 3)
    fieldland = {c for c in h if far[c] < 10}
    return ct_dress(H, name, (10, 19), [("c_hives", 2, 6), ("c_hives", 2, 11), ("c_cart", 12, 19), ("c_f_sacks", 8, 20),
                    ("c_f_crates", 8, 19), ("c_f_sacks", 12, 15), ("c_cart", 13, 12), ("c_well", 8, 13), ("c_f_table", 6, 3),
                    ("c_woodstack", 18, 7), ("c_f_rack", 14, 4), ("c_brazier", 12, 2), ("c_brazier", 8, 2), ("c_f_sacks", 15, 16),
                    ("c_washing", 2, 2)], fieldland, fieldland)


# ------------------------------------------------------------------------------------------------- ruined hill stairs
# Layouts approved by the owner 2026-12-09 ("Build all three"). Detailed 2026-12-09.
def rh_overgrow(H, name, arena, props, clear=()):
    """What was left behind, then the hill taking it back: woods on the heights, thickets below, ferns and flowers."""
    for model, x, z, yaw in props:
        if (x, z) not in H.way and (x, z) not in H.block:
            H.props.append((model, x, z, yaw))
    land = {c for c in H.h if c not in H.way and c not in H.block}
    free = land - {(p[1], p[2]) for p in H.props} - set(clear)
    grove(H, name, {c for c in free if H.h[c] >= 15}, 4, ("cliff_pine", "cliff_pine", "c_tree_young", "c_tree_dead"), "high")
    grove(H, name, {c for c in free if H.h[c] < 15}, 6, ("c_tree_young", "c_tree_broad", "cliff_pine", "c_tree_dead"), "low")
    tufts(H, name, land, 2, "green", ("c_fern", "c_wf_ferns", "c_flowers_a", "c_flowers_b", "c_fern"))
    H.drape = True
    H.arena = arena
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 40, 40, 9
    return H


@plan("stair", "ruined_hill", 1, "The Fallen Tower")
def fallen_tower(s, name):
    """The great tower lies across the hill where it fell: stump, shaft and roof in one line, and the stair climbs through the break."""
    H = new_plan(6)
    H.fixed = []
    road = lane([(10, 20), (10, 19), (5, 18), (5, 15), (10, 14), (10, 6), (14, 5), (14, 2), (10, 1), (10, 0)], [0] * 9)
    for x, z in road:
        road[(x, z)] = 6 + min(6, max(0, 18 - z)) + max(0, min(6, 7 - z))            # up, level along the fallen tower, up again
    bed = {(x, z) for x in range(W) for z in range(7, 12) if abs(x - 10) > 1}

    def zone(x, z):
        if z <= 4 and x <= 4:
            return 24
        if z <= 4 and x >= 17:
            return 22
        if z <= 6:
            return 18 if z <= 3 else 15
        if z <= 13:
            return 12
        return 9 if z <= 15 or x <= 2 or x >= 18 else 6

    h, floor = ground(s, road, zone, keep=bed)
    finish(H, h, road, floor, {c: Blocks.STONE for c in h if c not in floor and h[c] >= 18}, keep=set(h))
    H.fixed += [("c_rh_bigstump", 2, 9, 12, 0), ("c_rh_drumfall", 6, 9, 12, 0), ("c_rh_drumfall", 14, 9, 12, 0), ("c_rh_conefall", 18, 9, 12, 0)]
    H.block += sorted(bed - H.way)
    return rh_overgrow(H, name, (10, 19), [("c_scree_a", 8, 12, 0), ("c_boulder_a", 12, 12, 0), ("c_scree_b", 8, 6, 1), ("c_dam_rubble", 12, 6, 0),
                    ("c_boulder_b", 13, 13, 0), ("c_scree_a", 3, 12, 1), ("broken_wall_mid", 18, 2, 1), ("broken_wall_low", 2, 14, 0),
                    ("c_grave", 16, 19, 0), ("c_grave", 17, 18, 0), ("c_grave", 18, 19, 0), ("c_cart", 13, 20, 1), ("c_brazier", 8, 20, 0),
                    ("c_brazier", 12, 20, 0)], {(x, z) for x in range(W) for z in range(12, 16)} | {(x, z) for x in range(8, 13) for z in range(5, 12)} | {(x, z) for x in range(6, 15) for z in range(16, 21)})


@plan("stair", "ruined_hill", 2, "The Rose Window")
def rose_window(s, name):
    """One church front stands alone on the crown; a grand stair climbs straight through its door."""
    H = new_plan(6)
    H.fixed = []
    road = {(10, z): 6 + min(12, max(0, (19 - z) * 12 // 12)) for z in range(0, 21)}

    def zone(x, z):
        side = abs(x - 10)
        if side in (5, 6) and z <= 6:                                                 # the nave walls, stepping down northward
            return 30 if z >= 5 else 26 if z >= 3 else 22
        if z <= 8:
            return 21 if side >= 8 and x > 10 else 18
        if side <= 3:
            return road[(10, z)]
        step = 15 if z <= 11 else 12 if z <= 14 else 9 if z <= 17 else 6
        return step + (3 if side >= 7 and x < 10 else 0)

    nave = {(x, z) for x in (4, 5, 15, 16) for z in range(0, 7)}
    h, floor = ground(s, road, zone, r=2, keep=nave)
    finish(H, h, road, floor, {c: Blocks.STONE for c in h if c not in floor and h[c] >= 12}, keep=set(h))
    H.fixed.append(("c_rh_rose", 10, 7, h[(10, 7)], 0))
    H.block += [(x, 7) for x in (6, 7, 13, 14, 5, 15) if (x, 7) not in H.way]
    H.fixed += [("c_rh_rib", x, z, h[(x, z)], yaw) for x, z, yaw in ((3, 3, 1), (17, 3, 1), (3, 12, 0), (17, 16, 0))]
    H.fixed += [("c_rh_stump", 18, 11, h[(18, 11)], 0), ("c_rh_stump", 2, 18, h[(2, 18)], 2)]
    return rh_overgrow(H, name, (10, 19), [("c_brazier", 7, 19, 0), ("c_brazier", 13, 19, 0), ("c_brazier", 8, 9, 0), ("c_brazier", 12, 9, 0),
                    ("c_grave", 14, 18, 0), ("c_grave", 15, 19, 0), ("c_grave", 16, 18, 0), ("c_grave", 15, 17, 0), ("c_grave", 17, 19, 0),
                    ("c_scree_a", 6, 16, 0), ("c_boulder_a", 14, 13, 0), ("c_dam_rubble", 7, 5, 0), ("c_scree_b", 13, 3, 1), ("c_boulder_b", 7, 2, 0),
                    ("broken_wall_mid", 2, 8, 0), ("broken_wall_low", 18, 8, 0), ("c_cart", 4, 20, 1)] + [("broken_wall_low", x, z, 1) for x in (4, 16) for z in (1, 3, 5)],
                    {(x, z) for x in range(6, 15) for z in range(0, 21)} | nave)


@plan("stair", "ruined_hill", 3, "The Siege Ramp")
def siege_ramp(s, name):
    """One curtain wall from edge to edge, torn open, and the great earth ramp the besiegers raised to the tear."""
    H = new_plan(6)
    H.fixed = []
    road = {(10, z): 6 + min(12, max(0, 18 - z)) for z in range(0, W)}
    ramp = {(x, z) for x in range(7, 14) for z in range(6, 18)}

    def zone(x, z):
        if z <= 5:
            return 18
        if (x, z) in ramp:
            return road[(10, z)]
        return 6

    h, floor = ground(s, road, zone, keep=ramp | {(x, z) for x in range(W) for z in range(0, 6)})
    finish(H, h, road, floor, {}, keep=set(h))
    for c in h:
        H.skin[c] = Blocks.DRY if c in ramp and c not in floor else H.skin.get(c, Blocks.GRASS)
    H.fixed += [("c_rh_curtain", 3, 5, 18, 0), ("c_rh_curtain", 17, 5, 18, 2), ("c_rh_tower", 1, 4, 18, 0), ("c_rh_tower", 19, 4, 18, 0)]
    H.fixed += [("c_rh_shore", x, z, h[(x, z)], yaw) for x, yaw in ((13, 0), (7, 2)) for z in range(7, 17)]
    H.block += [(x, 5) for x in range(W) if not 8 <= x <= 12] + [(x, z) for x in (0, 1, 2, 18, 19, 20) for z in (3, 4)]
    on(H, "c_siege_tower", 16, 10, h[(16, 10)], 3)
    H.block += [(x, z) for x in range(15, 19) for z in (10, 11)]
    return rh_overgrow(H, name, (10, 19), [("c_catapult", 3, 16, 0), ("c_ram", 4, 11, 1), ("c_catapult", 16, 18, 1), ("c_wreck", 17, 15, 0),
                    ("c_wreck", 2, 8, 1), ("c_gq_tent", 3, 19, 0), ("c_gq_tent", 18, 19, 0), ("c_cw_stakes", 7, 18, 0), ("c_cw_stakes", 13, 18, 0),
                    ("c_woodstack", 5, 16, 0), ("c_f_crates", 15, 16, 0), ("c_f_casks", 15, 17, 0), ("c_brazier", 8, 20, 0),
                    ("c_brazier", 12, 20, 0), ("c_ladder_lean", 4, 6, 0), ("c_scree_a", 8, 4, 0), ("c_scree_b", 12, 4, 1),
                    ("c_grave", 17, 8, 0), ("c_grave", 18, 7, 0)], {(x, z) for x in range(4, 17) for z in range(5, 21)})


# ------------------------------------------------------------------------------------------------- river valley turns
# The plain bend: in from the north, out to the east. Layouts approved by the owner 2026-12-09 ("Build all three").
# Detailed 2026-12-09.
def blocks3(f):
    """A rule sampled once per 3x3 block, so banks step in broad pieces and never a tile at a time."""
    return lambda x, z: f(x // 3 * 3 + 1, z // 3 * 3 + 1)


def rv_turn(H, name, arena, water, props, clear=()):
    """The trade of the place, rocks and reeds at the water, then the valley's woods and flowers."""
    for model, x, z, yaw in props:
        if (x, z) not in H.way and (x, z) not in H.block and (x, z) not in water:
            H.props.append((model, x, z, yaw))
    for c in sorted(water):
        if M.hsh(name, "rock", *c) % 23 == 0:
            H.fixed.append(("c_boulder_a", c[0], c[1], H.h[c], M.hsh(name, "ry", *c) % 4))
    greenery(H, name, set(water), (), set(clear) | {(p[1], p[2]) for p in H.props}, 3)
    bend = lambda p: min(abs(p[1] - w[0]) + abs(p[2] - w[1]) for w in H.way)
    H.props = [p for p in H.props if not (p[0] in TREE_MODELS and ((p[1], p[2]) in clear or (bend(p) <= 4 and (p[0] != "cliff_pine" or bend(p) <= 2))))]
    H.reeds = sorted(c for c in grow(set(water), 1) - set(water) if c in H.h and H.h[c] <= 12 and M.hsh(name, "rd", *c) % 3 == 0)
    H.arena = arena
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 40, 40, 9
    return H


def rv_ground(s, H, road, zone, water_at, keep=(), pool=None, dry=4):
    """Heights from `zone`; `water_at(x, z)` gives a pool's level or None. Returns the heights and the water by level. With `pool`
    (owner 2027-01-01: no big sheets of water, the land walkable) only the low water inside pool(x, z) stays; the rest of the
    lake bed becomes a meadow at `dry`, and lift() sets what stood in it on the new ground."""
    if pool is not None:
        low = min((water_at(x, z) for x in range(W) for z in range(W) if water_at(x, z)), default=None)
        wa0, z0 = water_at, zone
        gone = lambda x, z: wa0(x, z) == low and not pool(x, z)
        water_at = lambda x, z: None if gone(x, z) else wa0(x, z)
        zone = lambda x, z: max(dry, z0(x, z)) if gone(x, z) else z0(x, z)
    h, floor = ground(s, road, lambda x, z: water_at(x, z) or zone(x, z), keep={(x, z) for x in range(W) for z in range(W)} - set(road))
    wet = {c: water_at(*c) for c in h if water_at(*c) and c not in floor}
    finish(H, h, road, floor, {c: Blocks.STONE for c in h if c not in floor and (c in wet or h[c] >= 15)}, keep=set(h))
    for lv in sorted(set(wet.values())):
        water_cells(H, h, {c for c in wet if wet[c] == lv}, floor, "c_pc_water%d" % lv)
    return h, wet


def lift(H, h, wet):
    """After a lake is drained by rv_ground(pool=...): pieces set on the old lake bed stand on the meadow, boats left dry go."""
    H.fixed = [(m, x, z, max(lv, h[(x, z)]) if (x, z) in h and (x, z) not in wet and m != "c_boat" else lv, y) + tuple(rest)
               for m, x, z, lv, y, *rest in H.fixed if not (m == "c_boat" and (x, z) not in wet)]


@plan("turn", "river_valley", 1, "The Boatyard")
def boatyard(s, name):
    """A riverboat half built on the shore inside the bend, with the yard's crane over it."""
    H = new_plan(6)
    H.fixed = []
    road = lane([(10, 0), (10, 6), (13, 9), (16, 10), (20, 10)], [9] * 4)

    def zone(x, z):
        if z <= 5 and x <= 6:
            return 28 if x <= 3 and z <= 3 else 22
        if z <= 6 and x >= 14:
            return 26 if x >= 17 and z <= 3 else 20
        if z <= 6:
            return 12
        if x >= 15:
            return 9
        return 6

    h, wet = rv_ground(s, H, road, zone, lambda x, z: 3 if z >= 16 + (x % 21 > 12) or (x <= 1 and z >= 9) else None)
    for z in range(12, 16):                                                          # the slipway, down into the river
        for x in range(5, 10):
            H.skin[(x, z)] = Blocks.WOOD
    H.fixed += [("c_rv_hull", 7, 12, h[(7, 12)], 0), ("c_boat", 15, 18, 4, 0)]
    H.block += [(x, z) for x in range(2, 13) for z in range(10, 15)]
    on(H, "c_gq_crane", 15, 11, h[(15, 11)], 19, 0)
    H.block += [(x, z) for x in (14, 15, 16) for z in (10, 11, 12)]
    for model, x, z in (("c_house_low", 18, 15), ("c_house_cot", 3, 6), ("c_house_shop", 18, 7)):
        house(H, model, x, z, 3)
    H.props += [("c_woodstack", x, z, y) for x, z, y in ((11, 9, 1), (3, 15, 0), (13, 15, 1), (5, 8, 0))]
    H.props += [("cliff_pine", x, z, 0) for x, z in ((2, 2), (5, 4), (16, 2), (19, 5), (13, 3)) if (x, z) not in H.way]
    return rv_turn(H, name, (11, 8), wet, [("c_woodstack", 2, 9, 0), ("c_woodstack", 12, 15, 1), ("c_f_casks", 3, 9, 0), ("c_f_crates", 14, 14, 0),
                   ("c_cart", 13, 8, 1), ("c_brazier", 8, 9, 0), ("c_brazier", 12, 7, 0), ("c_f_table", 16, 17, 0), ("c_f_sacks", 15, 8, 0),
                   ("c_washing", 4, 4, 0), ("c_f_rack", 15, 16, 0), ("c_f_casks", 19, 13, 0)], {(x, z) for x in range(1, 17) for z in range(7, 17)})


@plan("turn", "river_valley", 2, "The Great Willow")
def great_willow(s, name):
    """One enormous willow on a rock inside the bend, a rope ferry crossing below it."""
    H = new_plan(6)
    H.fixed = []
    road = lane([(10, 0), (10, 3), (14, 6), (15, 10), (20, 10)], [9] * 4)

    def zone(x, z):
        d = math.hypot(x - 8, (z - 10) * 1.1)
        if d < 3:
            return 16
        if d < 4.6:
            return 12
        if z <= 6 and x >= 15:
            return 26 if x >= 18 and z <= 3 else 19
        if x >= 16 and z >= 14:
            return 12
        return 9 if x >= 12 or z <= 4 else 6

    h, wet = rv_ground(s, H, road, zone, blocks3(lambda x, z: 3 if math.hypot(x - 21, z + 1) >= 19.5 else None),
                         pool=lambda x, z: math.hypot(x - 21, z + 1) >= 23.5)
    for c in h:
        if math.hypot(c[0] - 8, (c[1] - 10) * 1.1) < 4.6:
            H.skin[c] = Blocks.STONE if h[c] == 12 else Blocks.GRASS
    H.fixed += [("c_rv_willow", 8, 10, h[(8, 10)], 0), ("c_ferry", 6, 18, 4, 1)]
    H.block += [(x, z) for x in range(7, 10) for z in range(9, 12)]
    for model, x, z in (("c_house_low", 18, 16), ("c_house_cot", 18, 6)):
        house(H, model, x, z, 3)
    H.props += [("cliff_pine", x, z, 0) for x, z in ((16, 2), (19, 4), (13, 2), (19, 13)) if (x, z) not in H.way]
    lift(H, h, wet)
    return rv_turn(H, name, (13, 9), wet, [("c_brazier", 12, 6, 0), ("c_brazier", 17, 12, 0), ("c_f_table", 15, 14, 0), ("c_f_sacks", 17, 8, 0),
                   ("c_f_casks", 16, 16, 0), ("c_f_crates", 11, 15, 0), ("c_f_rack", 12, 14, 0), ("c_washing", 19, 8, 0), ("c_cart", 13, 12, 1),
                   ("c_boulder_a", 12, 10, 0), ("c_boulder_a", 4, 13, 0)], {c for c in h if math.hypot(c[0] - 8, c[1] - 10) < 8 or c[1] >= 15})


@plan("turn", "river_valley", 3, "The Falls Inn")
def falls_inn(s, name):
    """An inn on a lone rock at the lip of a curved waterfall, a plank footbridge to it from the road."""
    H = new_plan(6)
    H.fixed = []
    road = lane([(10, 0), (10, 7), (13, 10), (20, 10)], [13] * 3)

    rock = {(x, z) for x in range(3, 8) for z in range(7, 14)} | {(x, z) for x in (2, 8) for z in range(8, 12)}

    def zone(x, z):
        if (x, z) in rock:
            return 13
        if z <= 6 and x >= 14:
            return 31 if x >= 18 and z <= 3 else 22
        if z <= 3 and x <= 5:
            return 29 if x <= 2 else 21
        return 13 if x >= 12 or z <= 11 else 15

    def water(x, z):
        if (x, z) in rock:
            return None
        if z >= 14:                                                                  # the lower pool
            return 3 if x <= 14 else None
        if (x <= 8 and z >= 4) or (x <= 14 and z >= 12):                             # the river above the lip
            return 11
        return None

    h, wet = rv_ground(s, H, road, zone, water, pool=lambda x, z: z <= 16)
    for x, z in sorted(wet):
        if wet[(x, z)] == 3 and wet.get((x, z - 1)) == 11:
            H.fixed += [("c_lv_fall4", x, z, 3, 0), ("c_lv_fall4", x, z, 7, 0)]
    for c in rock:
        H.skin[c] = Blocks.STONE
    house(H, "c_house_tall", 6, 9, 3)
    house(H, "c_house_back", 3, 8, 3)
    H.block += sorted(rock)
    H.fixed += [("c_rv_footbridge", 9, 9, 13, 0), ("c_boat", 4, 18, 4, 0)]
    for model, x, z in (("c_house_low", 17, 16), ("c_house_cot", 17, 7)):
        house(H, model, x, z, 3)
    H.props += [("cliff_pine", x, z, 0) for x, z in ((16, 2), (19, 5), (2, 3), (13, 3), (19, 13)) if (x, z) not in H.way]
    lift(H, h, wet)
    return rv_turn(H, name, (14, 9), wet, [("c_brazier", 11, 8, 0), ("c_brazier", 11, 11, 0), ("c_f_table", 13, 7, 0), ("c_f_casks", 12, 5, 0),
                   ("c_cart", 15, 12, 1), ("c_f_crates", 16, 19, 0), ("c_washing", 19, 15, 0), ("c_f_sacks", 13, 3, 0), ("c_f_sacks", 17, 12, 0),
                   ("c_woodstack", 19, 19, 0)], rock | {(x, z) for x in range(9, 21) for z in range(12, 21) if x % 4})


# ------------------------------------------------------------------------------------------------- deep forest turns
# Layouts approved by the owner 2026-12-09 ("Build all three"). Detailed 2026-12-09.
def df_turn(H, name, arena, water, props, giants, clear=()):
    """Grass on the terraces and stone on the rims; the story's things, the old wood, then planting on all the free ground."""
    h = H.h
    for c, v in list(H.skin.items()):
        near = [(c[0] + a, c[1] + b) for a in (-1, 0, 1) for b in (-1, 0, 1)]
        if v == Blocks.STONE and c not in H.stone and all(h.get(n, h[c]) >= h[c] - 1 for n in near) and not any(c in cells for cells, _ in H.water):
            del H.skin[c]
    rv_turn(H, name, arena, {}, props, set(clear) | set(water))
    H.props = [p for p in H.props if (p[1], p[2]) not in water]
    H.reeds = sorted(c for c in grow(set(water), 1) - set(water) if c in H.h and H.h[c] <= 12 and c not in H.way and c not in H.block and M.hsh(name, "rd", *c) % 2 == 0)
    old_wood(H, giants)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "c_tree_tall", 8, 34, 3
    return H


@plan("turn", "deep_forest", 1, "The Stone Crown")
def stone_crown(s, name):
    """A ring of great stones on a hill of three steps, a stone stair climbing to it from the bend, a stream below."""
    H = new_plan(9)
    H.fixed = []
    road = lane([(10, 0), (10, 6), (13, 10), (20, 10)], [9] * 3)
    stair = {(9, 8): 10, (8, 8): 11, (7, 8): 12, (6, 8): 13, (5, 8): 14, (5, 7): 15, (5, 6): 16, (5, 5): 17, (5, 4): 18}
    stair.update({(x + (z != 8), z + (z == 8)): v for (x, z), v in list(stair.items())})
    crown = {(x, z) for x in range(0, 9) for z in range(0, 7) if math.hypot(x - 3, z - 2) < 5.5}

    def step(x, z):
        d = math.hypot(x - 1, z - 2)
        if d < 10:
            return 17
        if d < 13.5:
            return 13
        if x >= 15 and z <= 6:
            return 23 if x >= 18 and z <= 3 else 17
        if x >= 18 and z >= 13:
            return 13
        return 9

    zone = lambda x, z: stair[(x, z)] if (x, z) in stair else 19 if (x, z) in crown else blocks3(step)(x, z)
    stream = rows_of({13: (0, 2), 14: (0, 4), 15: (1, 6), 16: (3, 7), 17: (5, 8), 18: (6, 9), 19: (6, 10), 20: (7, 11)})
    shelf = grow(stream, 2) - stream
    h, wet = rv_ground(s, H, road, lambda x, z: 5 if (x, z) in shelf and (x, z) not in stair else zone(x, z),
                       lambda x, z: 3 if (x, z) in stream else None)
    H.stone = {c for c in stair if c in h}
    for c in H.stone:
        H.skin[c] = Blocks.STONE
    H.fixed += [("c_df_trilithon", 3, 1, h[(3, 1)], 0)]
    for x, z, y in ((0, 3, 1), (2, 6, 0), (7, 3, 1), (7, 0, 0), (0, 0, 0)):
        H.fixed.append(("c_df_menhir", x, z, h[(x, z)], y))
        H.block.append((x, z))
    H.fixed.append(("c_boulder_a", 3, 3, h[(3, 3)], 0))
    H.block += [(1, 1), (2, 1), (3, 1), (4, 1), (5, 1), (3, 3)]
    for c in ((12, 3), (13, 14)):                                                    # two stones that mark the road
        H.fixed.append(("c_df_menhir", c[0], c[1], h[c], 0))
        H.block.append(c)
    H = df_turn(H, name, (13, 10), wet, [("c_brazier", 8, 9, 0), ("c_brazier", 4, 6, 0), ("c_brazier", 6, 4, 0), ("c_boulder_a", 11, 14, 0),
                   ("c_boulder_a", 2, 11, 1), ("c_boulder_a", 14, 8, 2), ("c_wt_axestump", 15, 13, 0)], [(19, 2), (19, 17), (16, 3)],
                   {c for c in h if math.hypot(c[0] - 1, c[1] - 2) < 12} | set(stair) | {(x, z) for x in range(0, 13) for z in range(9, 17)})
    H.tree_top, H.tree_every = 12, 14
    return H


@plan("turn", "deep_forest", 2, "The Ranger's Lookout")
def rangers_lookout(s, name):
    """The rangers' timber tower on a two-step rock above the wood, a stair up to its foot, their cabin below."""
    H = new_plan(9)
    H.fixed = []
    road = lane([(10, 0), (10, 6), (13, 10), (20, 10)], [9] * 3)
    stair = {(11, 11): 9, (10, 11): 10, (9, 11): 11, (9, 12): 12, (8, 12): 13, (7, 12): 14, (6, 12): 15, (5, 12): 16, (5, 11): 17}
    stair.update({(x + (z == 11 and x == 5), z + (not (z == 11 and x == 5))): v for (x, z), v in list(stair.items()) if (x, z) != (9, 11)})
    pad = rows_of({4: (2, 5), 5: (2, 7), 6: (1, 8), 7: (1, 8), 8: (1, 8), 9: (1, 8), 10: (2, 7), 11: (2, 6)})
    foot = rows_of({2: (0, 5), 3: (0, 8), 4: (0, 8), 5: (0, 9), 6: (0, 9), 7: (0, 9), 8: (0, 9), 9: (0, 9), 10: (0, 9), 11: (0, 8),
                    12: (0, 8), 13: (0, 6), 14: (0, 4)})

    def step(x, z):
        if x >= 15 and z <= 6:
            return 23 if x >= 18 and z <= 3 else 17
        if z <= 2 and x <= 8:
            return 15
        if x >= 18 and z >= 13:
            return 13
        if x <= 5 and z >= 18:
            return 5
        return 9

    zone = lambda x, z: stair.get((x, z)) or (17 if (x, z) in pad else 13 if (x, z) in foot else blocks3(step)(x, z))
    h, wet = rv_ground(s, H, road, zone, lambda x, z: None)
    H.stone = {c for c in stair if c in h}
    for c in H.stone:
        H.skin[c] = Blocks.STONE
    H.fixed.append(("c_df_lookout", 4, 7, h[(4, 7)], 0))
    H.block += [(x, z) for x in range(2, 7) for z in range(5, 10)]
    house(H, "c_house_low", 6, 17, 3)
    house(H, "c_house_cot", 3, 17, 3)
    H = df_turn(H, name, (13, 10), {}, [("c_woodstack", 10, 15, 1), ("c_woodstack", 10, 16, 1), ("c_woodstack", 1, 15, 0), ("c_brazier", 12, 11, 0),
                   ("c_brazier", 6, 10, 0), ("c_brazier", 11, 13, 0), ("c_f_table", 9, 17, 0), ("c_f_rack", 9, 19, 0), ("c_f_casks", 1, 19, 0),
                   ("c_f_crates", 7, 5, 0), ("c_f_sacks", 1, 9, 0), ("c_cart", 13, 13, 1), ("c_vb_logs", 14, 19, 0), ("c_wt_axestump", 13, 17, 0),
                   ("c_washing", 8, 19, 0), ("c_boulder_a", 11, 6, 0), ("c_boulder_a", 16, 8, 1)],
                   [(19, 2), (16, 3), (1, 1), (17, 16), (12, 2)], pad | foot | set(stair) | {(x, z) for x in range(1, 12) for z in range(14, 21)})
    H.props = [p for p in H.props if (p[1], p[2]) not in stair]                        # the stair stays bare, so it reads
    H.ats = [a for a in H.ats if (a[1], a[2]) not in stair]
    H.tree_top = 11                                                                  # nothing crowds the tower
    return H


@plan("turn", "deep_forest", 3, "The Mire Hut")
def mire_hut(s, name):
    """A crooked house up in a drowned tree on an islet of the black mire, a plank walk out to it from the bend."""
    H = new_plan(7)
    H.fixed = []
    road = lane([(10, 0), (10, 6), (13, 10), (20, 10)], [7] * 3)
    isle = {(x, z): 5 for x in range(1, 10) for z in range(12, 20) if math.hypot(x - 5, (z - 15.5) * 1.2) < 4.6}
    walk = {(11, 9): 6}
    walk.update({(x, z): 5 for x, z in ((10, 9), (9, 9), (9, 10), (9, 11), (9, 12), (9, 13), (8, 12), (8, 13))})

    def step(x, z):
        if z <= 5 and x <= 6:
            return 23 if x <= 2 and z <= 2 else 17
        if z <= 7 and x >= 14:
            return 21 if x >= 17 and z <= 3 else 14
        if x >= 18 and z >= 12:
            return 11
        return 7

    def water(x, z):
        if (x, z) in isle or (x, z) in walk or (x, z) in H0:
            return None
        bank = 6 if x < 6 else 9 if x < 9 else 12 if x < 12 else 13 if x < 17 else 15
        return 3 if z >= bank else None

    H0 = set(road)
    h, wet = rv_ground(s, H, road, lambda x, z: isle.get((x, z)) or walk.get((x, z)) or blocks3(step)(x, z), water)
    for c in walk:
        H.skin[c] = Blocks.WOOD
    H.fixed.append(("c_df_mirehut", 5, 15, 5, 0))
    H.block += [(x, z) for x in range(3, 8) for z in range(13, 18)]
    for x, z, y in ((1, 9, 0), (14, 17, 1), (18, 19, 2), (11, 19, 3), (1, 20, 1), (0, 14, 2), (17, 15, 0)):
        H.fixed.append(("c_tree_dead", x, z, 3, y))
    H.fixed += [("c_boat", 13, 15, 4, 0)]
    H.stone = set()
    H.water = [(cells, "c_pc_mire3") for cells, _ in H.water]
    return df_turn(H, name, (13, 8), wet, [("c_brazier", 12, 9, 0), ("c_brazier", 8, 14, 0), ("c_f_rack", 2, 16, 0), ("c_f_casks", 8, 15, 0),
                   ("c_hives", 7, 18, 0), ("c_f_crates", 3, 18, 0), ("c_woodstack", 14, 7, 0), ("c_cart", 15, 12, 1), ("c_f_sacks", 8, 5, 0),
                   ("c_boulder_a", 7, 8, 0)], [(1, 1), (19, 2), (16, 5)], set(isle) | set(walk))


# ------------------------------------------------------------------------------------------------- village basin turns
# Layouts approved by the owner 2026-12-09 ("Build all three"). Detailed 2026-12-09.
def vb_turn(H, name, arena, props, clear=(), bare=()):
    """Grass on the terraces and stone on the rims; the day's things, then orchard trees and flowers; `bare` ground stays trodden."""
    h = H.h
    for c, v in list(H.skin.items()):
        if v == Blocks.STONE and c not in H.stone and all(h.get((c[0] + a, c[1] + b), h[c]) >= h[c] - 1 for a in (-1, 0, 1) for b in (-1, 0, 1)):
            del H.skin[c]
    sown = list(H.ats)                                                              # the wheat was sown on purpose
    rv_turn(H, name, arena, {}, props, set(clear) | set(bare))
    keep = {(p[0], p[1], p[2]) for p in props}
    H.props = [p for p in H.props if (p[1], p[2]) not in bare or (p[0], p[1], p[2]) in keep]
    H.ats = [a for a in H.ats if a in sown or (a[1], a[2]) not in bare]
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "c_tree_young", 16, 34, 4
    return H


@plan("turn", "village_basin", 1, "The Windmill Hill")
def windmill_hill(s, name):
    """A great post mill on a hill of wheat terraces, a path up from the bend, cottages round its foot."""
    H = new_plan(9)
    H.fixed = []
    road = lane([(10, 0), (10, 6), (13, 10), (20, 10)], [9] * 3)
    stair = {(11, 11): 9, (10, 11): 10, (9, 11): 11, (9, 10): 12, (8, 10): 13, (7, 10): 14, (7, 9): 15, (6, 9): 16, (5, 9): 17,
             (11, 12): 9, (10, 12): 10, (9, 12): 11, (8, 11): 13, (7, 11): 14, (6, 10): 16, (5, 10): 17}     # two wide
    crown = rows_of({3: (2, 5), 4: (1, 6), 5: (1, 7), 6: (1, 7), 7: (1, 7), 8: (2, 6)})
    mid = rows_of({1: (0, 6), 2: (0, 8), 3: (0, 8), 4: (0, 9), 5: (0, 9), 6: (0, 9), 7: (0, 9), 8: (0, 9), 9: (0, 8), 10: (0, 6), 11: (0, 4)})
    low = rows_of({0: (0, 8), 12: (0, 7), 13: (0, 5)}) | mid

    def step(x, z):
        if z <= 6 and x >= 14:
            return 15 if x >= 17 and z <= 3 else 12
        if x >= 18 and z >= 13:
            return 11
        if x <= 12 and z >= 15:
            return 6
        return 9

    zone = lambda x, z: stair.get((x, z)) or (17 if (x, z) in crown else 14 if (x, z) in mid else 11 if (x, z) in low else blocks3(step)(x, z))
    h, wet = rv_ground(s, H, road, zone, lambda x, z: None)
    H.stone = {c for c in stair if c in h}
    for c in H.stone:
        H.skin[c] = Blocks.DRY
    shoulder = {(x + dx, z + dz) for x, z in stair for dx in (-1, 0, 1) for dz in (-1, 0, 1)}
    H.fixed.append(("c_vb_postmill", 4, 5, h[(4, 5)], 0))
    H.block += [(x, z) for x in range(2, 7) for z in range(3, 8)]
    for model, x, z in (("c_house_low", 4, 17), ("c_house_cot", 9, 18), ("c_house_cot", 17, 4), ("c_house_thatch", 18, 15)):
        house(H, model, x, z, 3)
    wheat = {c for c in h if (c in low and c not in crown and c not in H.stone) or (13 <= c[0] <= 16 and 13 <= c[1] <= 19)} - H.way - set(H.block) - shoulder
    fields(H, name, wheat)
    return vb_turn(H, name, (13, 10), [("c_vb_stack", 12, 15, 0), ("c_vb_stack", 7, 15, 1), ("c_vb_stack", 1, 14, 2), ("c_cart", 10, 15, 1),
                   ("c_f_sacks", 7, 7, 0), ("c_f_sacks", 6, 8, 1), ("c_well", 15, 7, 0), ("c_hives", 17, 13, 0), ("c_washing", 7, 19, 0),
                   ("c_woodstack", 19, 7, 0), ("c_lv_sheaf", 12, 17, 0), ("c_lv_sheaf", 11, 14, 0), ("c_brazier", 12, 11, 0), ("c_fence", 12, 19, 0), ("c_brazier", 4, 10, 0), ("c_brazier", 12, 12, 0)],
                   crown | shoulder | {(x, z) for x in range(0, 12) for z in range(12, 17)}, wheat | shoulder)


@plan("turn", "village_basin", 2, "The Muster Green")
def midsummer_fair(s, name):
    """The ribbon pole on a sunken green inside the bend, striped pavilions and the mummers' stage, the village above."""
    H = new_plan(9)
    H.fixed = []
    road = lane([(10, 0), (10, 6), (13, 10), (20, 10)], [9] * 3)
    green = rows_of({8: (0, 8), 9: (0, 9), 10: (0, 10), 11: (0, 10), 12: (0, 11), 13: (0, 11), 14: (0, 12), 15: (0, 12), 16: (0, 12),
                     17: (0, 12), 18: (0, 12), 19: (0, 12), 20: (0, 12)})

    def step(x, z):
        if z <= 6 and x <= 6:
            return 17 if x <= 4 and z <= 3 else 13
        if z <= 6 and x >= 14:
            return 19 if x >= 17 and z <= 3 else 13
        if x >= 18 and z >= 13:
            return 13
        return 9

    h, wet = rv_ground(s, H, road, lambda x, z: 7 if (x, z) in green else blocks3(step)(x, z), lambda x, z: None)
    H.stone = set()
    for c in green:
        if c in h and h[c] == 7 and 5 <= (c[0] - 4) ** 2 + (c[1] - 14) ** 2 <= 14:                 # the dancers' ring
            H.skin[c] = Blocks.DRY
    for model, x, z, r in (("c_vb_maypole", 4, 14, 1), ("c_vb_pavred", 2, 9, 1), ("c_vb_pavblue", 2, 18, 1), ("c_vb_pavgold", 11, 17, 1)):
        H.fixed.append((model, x, z, h[(x, z)], 0))
        H.block += [(a, b) for a in range(x - r, x + r + 1) for b in range(z - r, z + r + 1) if 0 <= a < W and 0 <= b < W]
    H.fixed.append(("c_vb_stage", 8, 9, h[(8, 9)], 0))                              # at the head of the green, facing the pole
    H.block += [(a, b) for a in range(6, 11) for b in range(8, 11)]
    for model, x, z in (("c_church", 3, 2), ("c_house_shop", 7, 3), ("c_house_cot", 15, 3), ("c_house_tall", 18, 4), ("c_house_low", 18, 16)):
        house(H, model, x, z, 3)
    return vb_turn(H, name, (13, 10), [("c_stall_cloth", 15, 13, 0), ("c_stall_cloth", 7, 18, 0), ("c_stall_bread", 1, 14, 3),
                   ("c_f_table", 9, 15, 1), ("c_f_table", 8, 16, 0), ("c_f_casks", 10, 13, 0), ("c_cart", 15, 16, 1),
                   ("c_brazier", 11, 12, 0), ("c_f_crates", 2, 13, 0),
                   ("c_f_sacks", 14, 15, 0), ("c_well", 14, 7, 0), ("c_hives", 17, 19, 0), ("c_f_casks", 8, 7, 0)],
                   green, {c for c in green if h.get(c) == 7})


@plan("turn", "village_basin", 3, "The Coaching Inn")
def coaching_inn(s, name):
    """A galleried inn round three sides of its yard inside the bend, the high wing at the back, the stable wing low."""
    H = new_plan(9)
    H.fixed = []
    road = lane([(11, 0), (11, 6), (14, 10), (20, 10)], [9] * 3)

    def step(x, z):
        if z <= 2 and x <= 8:
            return 19
        if z <= 6 and x >= 15:
            return 17 if x >= 18 and z <= 3 else 13
        if x >= 18 and z >= 13:
            return 12
        if z >= 15:
            return 5
        return 9

    yard = {(x, z) for x in range(4, 10) for z in range(8, 14)}
    court = {(x, z) for x in range(1, 12) for z in range(4, 16)}
    zone = lambda x, z: 9 if (x, z) in court else blocks3(step)(x, z)
    h, wet = rv_ground(s, H, road, zone, lambda x, z: None)
    H.stone = set()
    for c in yard:
        if c in h:
            H.skin[c] = Blocks.DRY
    H.fixed.append(("c_vb_inn", 5, 10, 9, 0))
    H.block += [(x, z) for x in range(1, 10) for z in range(4, 8)] + [(x, z) for x in range(1, 4) for z in range(8, 14)]
    H.block += [(x, z) for x in range(1, 6) for z in range(14, 16)]
    for model, x, z in (("c_house_cot", 17, 4), ("c_house_shop", 18, 16)):
        house(H, model, x, z, 3)
    garden = {(x, z) for x in range(1, 7) for z in range(17, 20)}                      # the inn's kitchen garden, below the stables
    for x, z in sorted(garden):
        sow(H, name, ("c_flowers_b", "c_lv_wheat", "c_flowers_a")[x % 3], x, z)
    return vb_turn(H, name, (13, 9), [("c_cart", 8, 11, 0), ("c_f_casks", 4, 13, 0), ("c_f_table", 6, 9, 0), ("c_well", 10, 13, 0), ("c_f_crates", 12, 13, 0),
                   ("c_f_sacks", 5, 8, 0), ("c_f_table", 5, 11, 1), ("c_brazier", 11, 8, 0), ("c_brazier", 11, 15, 0), ("c_f_casks", 9, 8, 1),
                   *[("c_fence", x, z, 0) for x in range(1, 7) for z in (16, 20)], *[("c_tree_young", x, z, 0) for x in (8, 10, 12) for z in (17, 19)],
                   ("c_woodstack", 7, 15, 0), ("c_washing", 10, 15, 0), ("c_cart", 14, 14, 1), ("c_vb_stack", 8, 15, 0), ("c_hives", 14, 18, 0),
                   ], court | {(x, z) for x in range(0, 14) for z in range(16, 21)}, yard | garden)


# ------------------------------------------------------------------------------------------------- lavender grove turns
# Layouts approved by the owner 2026-12-09 ("Build all three"). Detailed 2026-12-09.
def lg_turn(H, name, arena, props, water=(), clear=(), green=(), bare=()):
    """Grass on the terraces, stone on the rims; the harvest's things, then lavender in rows on all the free ground."""
    h = H.h
    for c, v in list(H.skin.items()):
        if v == Blocks.STONE and c not in H.stone and all(h.get((c[0] + a, c[1] + b), h[c]) >= h[c] - 1 for a in (-1, 0, 1) for b in (-1, 0, 1)) \
                and not any(c in cells for cells, _ in H.water):
            del H.skin[c]
    for c in green:                                                                  # terrace walls clothed in turf, not rock
        if c not in water:
            H.skin.pop(c, None)
    for model, x, z in props:
        if (x, z) not in H.way and (x, z) not in H.block and (x, z) not in water:
            H.props.append((model, x, z, M.hsh(name, "py", x, z) % 4))
    lavender_slopes(H, name, set(water), (), set(clear))
    H.ats = [a for a in H.ats if (a[1], a[2]) not in bare]                           # trodden ground stays bare
    H.props = [p for p in H.props if (p[1], p[2]) not in bare or p[0] not in ("cypress", "c_tree_young")]
    H.arena = arena
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cypress", 40, 30, 9
    return H


@plan("turn", "lavender_grove", 1, "The Spiral Knoll")
def spiral_knoll(s, name):
    """A knoll of lavender rings in the corner of the bend; one long stair climbs its terraces to a pavilion crown."""
    H = new_plan(9)
    H.fixed = []
    road = lane([(10, 0), (10, 6), (13, 10), (20, 10)], [9] * 3)
    cx, cz = 5, 14
    way = {c: 10 + i for i, c in enumerate([(15, 17), (14, 17), (13, 17), (12, 17), (11, 17), (11, 16), (10, 16), (10, 15), (9, 15), (9, 14), (8, 14), (7, 14)])}

    def zone(x, z):
        if (x, z) in way:
            return way[(x, z)]
        d = math.hypot(x - cx, (z - cz) * 0.9)
        if d < 2.3:
            return 21
        if d < 4.3:
            return 18
        if d < 6.3:
            return 15
        if d < 8.0:
            return 12
        if z <= 6 and x >= 14:
            return 15 if x >= 17 and z <= 3 else 12
        return 9

    for (x, z), lv in list(way.items()):
        way[(x, z + 1)] = lv                                                         # two wide
    h, wet = rv_ground(s, H, road, zone, lambda x, z: None)
    H.stone = set()
    for c in way:
        H.skin[c] = Blocks.DRY
    H.fixed.append(("c_lv_pavilion", cx, cz, h[(cx, cz)], 0))
    H.block += [(x, z) for x in range(cx - 1, cx + 2) for z in range(cz - 1, cz + 2)]
    for model, x, z in (("c_house_cot", 15, 3), ("c_house_low", 18, 16)):
        house(H, model, x, z, 3)
    lg_turn(H, name, (13, 10), [("c_hives", 12, 19), ("c_cart", 14, 14), ("c_f_sacks", 15, 12), ("c_f_rack", 1, 19), ("c_f_rack", 19, 19),
                   ("c_woodstack", 18, 13), ("c_lv_sheaf", 13, 15), ("c_washing", 18, 5), ("c_brazier", 3, 13), ("c_brazier", 7, 12),
                   ("c_f_casks", 16, 14), ("c_hives", 12, 12)], clear=set(way),
                   green={c for c in h if math.hypot(c[0] - cx, (c[1] - cz) * 0.9) < 8.4}, bare=set(way))
    H.props = [p for p in H.props if not (p[0] in ("cypress", "c_tree_young") and math.hypot(p[1] - cx, (p[2] - cz) * 0.9) < 8.2   # keep the rings readable
                                          and M.hsh(name, "kt", p[1], p[2]) % 3)]
    return H


@plan("turn", "lavender_grove", 2, "The Hedge Garden")
def hedge_garden(s, name):
    """A walled hedge garden raised inside the bend, a wisteria tower at its heart, rose terraces up the north-west corner."""
    H = new_plan(9)
    H.fixed = []
    road = lane([(11, 0), (11, 6), (14, 10), (20, 10)], [9] * 3)
    way = {(10, 13): 10, (7, 8): 10, (6, 8): 11, (5, 8): 12, (4, 8): 13, (3, 8): 14, (3, 7): 15, (3, 6): 15, (3, 5): 16, (3, 4): 17}

    def zone(x, z):
        if (x, z) in way:
            return way[(x, z)]
        if 1 <= x <= 9 and 9 <= z <= 17:
            return 11
        if z <= 7 and x <= 6:
            return 18 if x <= 3 and z <= 3 else 15
        if z <= 6 and x >= 15:
            return 15 if x >= 18 and z <= 3 else 12
        if x >= 15 and z >= 14:
            return 12
        return 9

    h, wet = rv_ground(s, H, road, zone, lambda x, z: None)
    H.stone = set()
    for c in way:
        if c in h:
            H.skin[c] = Blocks.DRY
    ring1 = {(x, z) for x in range(1, 10) for z in range(9, 18) if x in (1, 9) or z in (9, 17)} - {(9, 13)}
    ring2 = {(x, z) for x in range(3, 8) for z in range(11, 16) if x in (3, 7) or z in (11, 15)} - {(3, 13)}
    for x, z in sorted(ring1 | ring2):
        H.fixed.append(("c_lg_lowhedge" if z == 17 and x > 1 else "c_lg_hedge", x, z, h[(x, z)], 1 if (z not in (9, 11, 15, 17)) else 0))
    H.block += sorted(ring1 | ring2)
    H.fixed.append(("c_lg_arbour", 5, 13, h[(5, 13)], 0))
    H.block += [(x, z) for x in range(4, 7) for z in range(12, 15)]
    H.fixed.append(("c_lv_pavilion", 2, 2, h[(2, 2)], 0))
    H.block += [(x, z) for x in range(1, 4) for z in range(1, 4)]
    for model, x, z in (("c_house_cot", 16, 3), ("c_house_shop", 17, 17)):
        house(H, model, x, z, 3)
    lg_turn(H, name, (14, 10), [("c_well", 12, 14), ("c_cart", 13, 16), ("c_f_casks", 12, 12), ("c_f_rack", 16, 13), ("c_hives", 19, 13),
                   ("c_f_sacks", 18, 8), ("c_woodstack", 19, 6), ("c_f_rack", 5, 4), ("c_hives", 1, 6), ("c_brazier", 5, 6), ("c_f_table", 12, 19),
                   ("c_washing", 19, 19), ("c_f_crates", 13, 18), ("c_brazier", 8, 8)], clear=set(way) | ring1 | ring2)
    H.props = [p for p in H.props if not (p[0] in ("cypress", "c_tree_young") and 0 <= p[1] <= 11 and 7 <= p[2] <= 18)]   # the tower stands clear
    return H


@plan("turn", "lavender_grove", 3, "The Falls Ford")
def falls_pool(s, name):
    """A stream drops off a wisteria cliff into a rock pool inside the bend; a still-house stands on the bank, the stream leaving south."""
    H = new_plan(9)
    H.fixed = []
    road = lane([(10, 0), (10, 6), (13, 10), (20, 10)], [9] * 3)

    def zone(x, z):
        if z <= 7 and x <= 8:
            return 23 if z <= 2 and (x <= 3 or x >= 6) else 19 if z <= 5 else 15
        if math.hypot((x - 5) * 0.9, z - 10.5) < 6:
            return 6
        if z <= 6 and x >= 14:
            return 15 if x >= 17 and z <= 3 else 12
        if x >= 15 and z >= 14:
            return 12
        return 9

    def water(x, z):
        if x in (4, 5) and z <= 7:
            return 11
        if z >= 8 and math.hypot((x - 5) * 0.9, z - 10.5) < 3.4:
            return 3
        if x in (4, 5) and z >= 14:
            return 3
        return None

    h, wet = rv_ground(s, H, road, zone, water)
    H.stone = set()
    for x, z in sorted(wet):
        if wet[(x, z)] == 3 and wet.get((x, z - 1)) == 11:
            H.fixed += [("c_lv_fall4", x, z, 3, 0), ("c_lv_fall4", x, z, 7, 0)]
    H.fixed += [("c_lv_vinetrunk", x, 8, h[(x, 8)], 0) for x in (2, 7) if (x, 8) in h]
    H.fixed.append(("c_lv_still", 11, 16, h[(11, 16)], 0))
    H.block += [(x, z) for x in range(10, 13) for z in range(15, 18)]
    for model, x, z in (("c_house_cot", 16, 3), ("c_house_low", 17, 16)):
        house(H, model, x, z, 3)
    for c in sorted(wet):
        if M.hsh(name, "rock", *c) % 17 == 0 and wet[c] == 3:
            H.fixed.append(("c_boulder_a", c[0], c[1], h[c], M.hsh(name, "ry", *c) % 4))
    H.reeds = sorted(c for c in grow(set(wet), 1) - set(wet) if c in H.h and H.h[c] <= 12 and M.hsh(name, "rd", *c) % 3 == 0)
    for c in ((4, 19), (5, 20), (3, 17), (6, 18), (4, 15)):
        H.fixed.append(("c_boulder_a", c[0], c[1], h[c], M.hsh(name, "rb", *c) % 4))
    return lg_turn(H, name, (13, 10), [("c_woodstack", 9, 15), ("c_f_casks", 13, 14), ("c_f_rack", 13, 18), ("c_f_sacks", 9, 18), ("c_cart", 14, 16),
                   ("c_brazier", 9, 13), ("c_hives", 18, 12), ("c_boulder_a", 3, 13), ("c_boulder_a", 7, 13), ("c_boulder_b", 2, 10),
                   ("c_washing", 19, 18), ("c_f_crates", 9, 16), ("c_boulder_b", 8, 12), ("c_f_table", 14, 12)], water=set(wet),
                   green={c for c in h if c[1] <= 7 and c[0] <= 8 and c not in wet})


# ------------------------------------------------------------------------------------------------ cliff terraces turns
# Layouts approved by the owner 2026-12-09 (third round, merged from the approved cliff scenes). Built like the Split Mountain and
# the Hanging Village: smoothed broad shelves with noisy edges, bedding ledges on the faces, scree, ferns and pines on every shelf.
def ct2_graded(pts, a, b):
    cells = list(lane(pts, [0] * (len(pts) - 1)))
    n = max(1, len(cells) - 1)
    return {c: a + round((b - a) * i / n) for i, c in enumerate(cells)}


def ct2_ground(s, H, name, road, zone, keep=(), bare=0.55):
    h, floor = ground(s, road, zone, keep=keep)
    stone = {c: Blocks.STONE for c, lv in h.items() if lv >= 15 and c not in floor and _vn(name, "bare", c[0], c[1], 3, 3) > bare}
    finish(H, h, road, floor, stone, keep=set(keep))
    return h, floor


CT_BLOCKOUT = False


def ct2_dress(H, name, arena, props, skip=(), lo=8):
    """The approved cliff look: bedding ledges course the faces, scree and ferns on the shelves, pines on every flank."""
    h = H.h
    if CT_BLOCKOUT:                                                                       # stage 2: plain masses, no dressing
        H.arena = arena
        H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 10 ** 6, 99, 99
        return H
    for model, x, z in props:
        if (x, z) in h and (x, z) not in H.way and (x, z) not in H.block and (x, z) not in skip:
            H.props.append((model, x, z, M.hsh(name, "py", x, z) % 4))
    for c in sorted(h):
        if c in skip:
            continue
        for (dx, dz), yaw in (((0, -1), 0), ((-1, 0), 3), ((0, 1), 2), ((1, 0), 1)):
            n = (c[0] + dx, c[1] + dz)
            for level in range(lo, h.get(n, 0), 6):
                if level >= h[c] + 3 and M.hsh(name, "bed", c[0], c[1], level, yaw) % 10 < 8:
                    H.fixed.append(("c_sm_ledge_" + "aaaaabbc"[M.hsh(name, "bed", c[0], c[1], level, yaw) % 8], c[0], c[1], level, yaw))
    used = {(p[1], p[2]) for p in H.props} | set(H.block) | set(H.way) | set(skip)
    for c in sorted(h):
        if c in used:
            continue
        r = M.hsh(name, "sc", *c) % 30
        if r == 0:
            H.props.append((("c_scree_a", "c_boulder_a", "c_scree_b", "c_boulder_b")[M.hsh(name, "sk", *c) % 4], c[0], c[1], M.hsh(name, "sy", *c) % 4))
        elif r in (1, 2):
            H.ats.append(("c_wf_ferns", c[0], c[1], h[c]))
    free = {c for c in h if c not in used and c not in {(p[1], p[2]) for p in H.props}}
    grove(H, name, free, 7, ("cliff_pine", "c_tree_young", "cliff_pine", "c_tree_broad"), "flank")
    H.arena = arena
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 40, 30, 8
    return H


def ct2_peak(name, x, z, p, top, slope, lo):
    d = math.hypot(x - p[0], z - p[1])
    return max(lo, 2 * round((top - slope * max(0.0, d - 2.0) + 3 * (_vn(name, "pk", x, z, 2, 2) - 0.5)) / 2))


@plan("turn", "cliff_terraces", 1, "The Mountain Village")
def mountain_village(s, name):
    """A pine mountain in the north-west with a watchtower on its peak; walled shelves step down its south-east face, houses on
    them, a flight climbing from the road bend, fields on the lowest shelf."""
    H = new_plan(8)
    H.fixed = []
    road = lane([(10, 0), (10, 6), (13, 10), (20, 10)], [8] * 3)

    def zone(x, z):
        e = x + z + round(2.4 * (_vn(name, "sh", x, z, 5, 5) - 0.5))
        if math.hypot(x - 1.5, z - 1.5) < 6.5:
            return ct2_peak(name, x, z, (1.5, 1.5), 31, 1.5, 22)
        if x >= 14 and z <= 6:
            return 19 if x >= 17 and z <= 3 else 14
        return 22 if e <= 11 else 17 if e <= 15 else 12 if e <= 19 else 8

    h, floor = ct2_ground(s, H, name, road, zone)
    peak = max((c for c in h if c[0] <= 4 and c[1] <= 4), key=lambda c: (h[c], -c[0] - c[1]))
    H.fixed.append(("c_op_tower", peak[0], peak[1], h[peak], 0))
    H.block += [(x, z) for x in range(peak[0], peak[0] + 3) for z in range(peak[1], peak[1] + 3) if (x, z) in h]
    for x, z in list(H.block):
        H.h[(x, z)] = h[peak]
    for model, x, z in (("c_house_cot", 6, 7), ("c_house_low", 3, 10), ("c_house_tall", 2, 14), ("c_house_cot", 7, 12), ("c_house_shop", 12, 15)):
        house(H, model, x, z, 3)
    stair(H, (9, 16), (8, 16), (8, 14), (7, 14), (7, 13))
    stair(H, (7, 11), (5, 11), (5, 9), (4, 9), (4, 8), (7, 8))
    return ct2_dress(H, name, (13, 10), [("c_woodstack", 9, 9), ("c_f_casks", 5, 6), ("c_washing", 4, 12), ("c_hives", 10, 13),
                     ("c_f_sacks", 8, 10), ("c_cart", 11, 12), ("c_well", 5, 13), ("c_brazier", 9, 8), ("c_f_crates", 10, 12)], lo=8)


@plan("turn", "cliff_terraces", 2, "The Arch Gate")
def arch_gate(s, name):
    """A great stone arch joins two crags over the road's north leg; a fall comes off the west crag into a pool inside the bend,
    gardens step down its shoulder, cottages on the east side."""
    H = new_plan(9)
    H.fixed = []
    road = lane([(10, 0), (10, 6), (13, 10), (20, 10)], [9] * 3)

    def zone(x, z):
        if x <= 5 and z <= 9:
            return ct2_peak(name, x, z, (2, 3), 28, 1.6, 17)
        if x >= 15 and z <= 7:
            return ct2_peak(name, x, z, (18, 2), 26, 1.5, 17)
        d = math.hypot((x - 4) * 0.9, z - 9.5)
        if x <= 9 and 6 <= z <= 14:
            return 1 if d < 2.8 else 5 if d < 4 else 9
        return 9

    h, floor = ct2_ground(s, H, name, road, zone)
    pool = {c for c in h if h[c] == 1 and c not in floor}
    H.water = [(sorted(pool), "c_pc_water1")]
    H.fixed.append(("c_ct_arch", 10, 3, 24, 0))
    for model, x, z in (("c_house_cot", 17, 13), ("c_house_low", 16, 18), ("c_house_cot", 3, 17)):
        house(H, model, x, z, 3)
    return ct2_dress(H, name, (13, 10), [("c_woodstack", 12, 14), ("c_f_casks", 14, 13), ("c_washing", 18, 16), ("c_hives", 2, 13),
                     ("c_cart", 14, 17), ("c_well", 12, 18), ("c_brazier", 9, 13), ("c_f_crates", 8, 16)], skip=pool, lo=8)


@plan("turn", "cliff_terraces", 3, "The Quarry Horseshoe")
def quarry_horseshoe(s, name):
    """Stepped benches round a pond pit in the south-west, open to the bend; a crane on a spoil rock by the pit, a haul path down
    from the road, the smithy and houses on the flat."""
    H = new_plan(9)
    H.fixed = []
    road = lane([(10, 0), (10, 6), (13, 10), (20, 10)], [9] * 3)
    haul = ct2_graded([(12, 11), (9, 11), (8, 13), (6, 14)], 9, 6)
    PC = (4.5, 13.5)

    def zone(x, z):
        d = math.hypot((x - PC[0]) * 0.9, z - PC[1]) + 1.2 * (_vn(name, "ring", x, z, 3, 3) - 0.5)
        opening = x >= PC[0] and -2 <= z - PC[1] <= 2
        if d < 2.6:
            return 3
        if d < 4:
            return 6
        if opening and d < 9:
            return 9
        if d < 5.6:
            return 10
        if d < 7.4:
            return 14
        if d < 9:
            return 18
        if d < 11:
            return 22
        return 9 if z >= 5 or x >= 12 else 18 if x <= 9 else 9

    h, floor = ct2_ground(s, H, name, {**road, **haul}, zone)
    pit = {c for c in h if h[c] == 3 and c not in floor}
    H.water = [(sorted(pit), "c_pc_water3")]
    rock = [(x, z) for x in range(1, 4) for z in range(5, 8)]
    for c in rock:
        H.h[c] = 26
    H.block += rock
    on(H, "c_gq_crane", 2, 6, 26, 19, 3)
    for model, x, z in (("c_house_cot", 16, 4), ("c_house_low", 17, 15), ("c_house_cot", 13, 18)):
        house(H, model, x, z, 3)
    return ct2_dress(H, name, (13, 10), [("c_gq_smithy", 15, 8), ("c_cart", 10, 12), ("c_f_crates", 11, 13), ("c_woodstack", 18, 12),
                     ("c_f_sacks", 14, 13), ("c_brazier", 11, 11), ("c_boulder_b", 8, 16), ("c_well", 18, 18)], skip=pit | set(rock), lo=8)


# ------------------------------------------------------------------------------------------------------ ruined hill turns
# Layouts picked by the owner 2026-12-09. Stage 2 (plain blockout): land, walls and one landmark each; no dressing or trees.
def rh_flat(s, H, road, zone, keep=()):
    h, floor = ground(s, road, zone, keep=set(keep))
    return h, floor


def rh_dress(H, name, items):
    """Stage 3: story pieces, rubble, a few dead trees and pines, low growth. Kept sparse so the ledges and walls still read."""
    h = H.h
    for model, x, z, yaw in items:
        if (x, z) in h and (x, z) not in H.way and (x, z) not in H.block:
            H.props.append((model, x, z, yaw))
    scatter(H, name, set(h), ("c_scree_a", "c_boulder_a", "c_scree_b"), 14, "rub")
    scatter(H, name, {c for c in h if h[c] <= 18}, ("c_tree_dead", "cliff_pine", "cliff_pine", "c_tree_young"), 16, "rt")
    tufts(H, name, set(h), 6, "rtuft")
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 40, 30, 9


def rh_ground(name, x, z):
    """Broad terraces sloping down to the south-east: no flat table under the ruins (owner, 2026-12-09: "too flat")."""
    v = 9 + 7 * (_vn(name, "ter", x, z, 7, 7) - 0.5) - 0.2 * (x + z - 22)
    return max(4, min(16, 2 * round(v / 2)))


@plan("turn", "ruined_hill", 1, "The Roofless Cloister")
def roofless_cloister(s, name):
    """An abbey cloister with its roof gone: a tall arcade square round a garden court, towers on three corners, doorways east and
    south to the road. The walls are broken to uneven heights; a hill rises behind each side."""
    H = new_plan(10)
    H.fixed = []
    road = lane([(10, 0), (10, 6), (13, 10), (20, 10)], [10] * 3)
    box = {(x, z) for x in range(1, 9) for z in range(1, 9)}
    wall = {(x, z) for x, z in box if x in (1, 2, 7, 8) or z in (1, 2, 7, 8)}
    wall -= {(x, z) for x in (7, 8) for z in (4, 5)} | {(x, z) for x in (4, 5) for z in (7, 8)}
    towers = [(2, 2), (7, 2), (2, 7)]
    plots = {(x + dx, z + dz) for x, z in towers for dx in (-1, 0, 1) for dz in (-1, 0, 1)}

    def zone(x, z):
        if (x, z) in plots or (x <= 9 and z <= 10 and (x, z) not in wall):
            return 12                                                                   # the cloister's platform, cut into the slope
        if (x, z) in wall:
            return (18, 22, 26)[M.hsh(name, "wall", x, z) % 3]
        if x >= 15 and z <= 6:
            return 26 if x >= 18 and z <= 3 else 22 if x >= 17 else 16
        if x <= 7 and z >= 12:
            return 24 if x <= 3 and z >= 17 else 20 if z >= 15 else 15
        return rh_ground(name, x, z)

    keep = wall | plots | {(x, z) for x in range(10) for z in range(11)}
    h, floor = ground(s, road, zone, keep=keep)
    finish(H, h, road, floor, {c: Blocks.STONE for c in wall}, keep=keep)
    for x, z in towers:
        H.fixed.append(("c_rh_tower", x, z, 12, 0))
        block_rect(H, x - 1, z - 1, x + 1, z + 1)
    stair(H, (10, 4), (8, 4))
    rh_dress(H, name, [("c_well", 5, 5, 0), ("c_grave", 3, 5, 0), ("c_grave", 6, 3, 0), ("c_brazier", 6, 5, 0), ("broken_wall_low", 8, 6, 1),
                       ("broken_wall_mid", 6, 9, 0), ("c_f_casks", 12, 13, 1), ("c_cart", 15, 12, 1), ("c_wreck", 14, 15, 2), ("c_grave", 4, 4, 0)])
    H.arena = (14, 14)
    return H


@plan("turn", "ruined_hill", 2, "The Moat Keep")
def moat_keep(s, name):
    """A tall round keep on a mound ringed by a dry moat and a broken shell wall; the road crosses the moat on a causeway and a stair
    climbs from it through the shell's gap to the keep."""
    H = new_plan(10)
    H.fixed = []
    road = lane([(10, 0), (10, 6), (13, 10), (20, 10)], [10] * 3)
    C = (6, 11)
    r0 = min(road, key=lambda c: abs(math.hypot(c[0] - C[0], c[1] - C[1]) - 7.2))
    ax = 0 if abs(C[0] - r0[0]) >= abs(C[1] - r0[1]) else 1
    lo, hi = sorted((r0[ax], C[ax]))
    path = {((x, r0[1]) if ax == 0 else (r0[0], x)) for x in range(lo, hi + 1)}

    def zone(x, z):
        d = math.hypot(x - C[0], z - C[1]) + 0.6 * (_vn(name, "moat", x, z, 3, 3) - 0.5)
        if d <= 4.4:
            if d > 3.4 and not any(abs(x - p[0]) <= 1 and abs(z - p[1]) <= 1 for p in path):
                return (16, 20, 24)[M.hsh(name, "shell", x, z) % 3]                       # the shell wall, broken
            return 12
        if d <= 7.0:
            return 3
        if x >= 15 and z <= 6:
            return 26 if x >= 18 and z <= 3 else 20 if x >= 17 else 15
        if x >= 14 and z >= 16:
            return 18 if x >= 17 and z >= 18 else 14
        return rh_ground(name, x, z)

    keep = {(x, z) for x in range(W) for z in range(W) if math.hypot(x - C[0], z - C[1]) <= 7.8 or (x >= 15 and z <= 6) or (x >= 14 and z >= 16)}
    h, floor = ground(s, road, zone, keep=keep)
    ring = {c for c in h if h[c] <= 3 and c not in floor}
    finish(H, h, road, floor, {c: Blocks.STONE for c in ring | {c for c in h if 12 <= h[c] <= 24 and math.hypot(c[0] - C[0], c[1] - C[1]) < 5.5} | grow(ring, 1) if c in h}, keep=keep)
    H.fixed.append(("c_rh_tower", C[0], C[1], 12, 0))
    block_rect(H, C[0] - 1, C[1] - 1, C[0] + 1, C[1] + 1)
    step = 1 if C[ax] > r0[ax] else -1
    t = list(r0)
    while h.get(tuple(t)) != 12 and 0 <= t[ax] < W:
        t[ax] += step
    stair(H, r0, tuple(t))
    rh_dress(H, name, [("c_ram", 13, 14, 1), ("c_wreck", 16, 13, 2), ("c_cw_stakes", 11, 3, 0), ("c_cw_stakes", 12, 3, 0), ("c_brazier", 12, 12, 0),
                       ("c_f_casks", 14, 12, 1), ("c_catapult", 17, 15, 0), ("c_grave", 2, 18, 0), ("c_grave", 3, 19, 0), ("broken_wall_low", 9, 17, 0)])
    H.arena = (15, 14)
    return H


@plan("turn", "ruined_hill", 3, "The Aqueduct Cut")
def aqueduct_cut(s, name):
    """A great broken aqueduct runs corner to corner on tall piers, its deck twelve levels over the ground; the road passes under one
    span. A terraced hill rises behind it."""
    H = new_plan(10)
    H.fixed = []
    road = lane([(10, 0), (10, 6), (13, 10), (20, 10)], [10] * 3)

    def line(x):
        return 19 - 0.8 * x

    run = {(x, z) for x in range(W) for z in range(W) if abs(z - line(x)) < 1.4}
    pier = {c for c in run if c[0] % 7 in (0, 1, 2) and not 8 <= c[0] <= 14}

    def zone(x, z):
        if (x, z) in pier:
            return 26
        d = x + z
        if z < line(x) - 3.5 and d <= 16:
            return 26 if d <= 6 else 22 if d <= 10 else 18 if d <= 13 else 14
        return rh_ground(name, x, z)

    h, floor = ground(s, road, zone, keep=pier)
    finish(H, h, road, floor, {c: Blocks.STONE for c in pier if c in h}, keep=pier)
    for c in sorted(run - pier):
        for layer in range(22, 26):
            H.cubes.append((c[0], layer, c[1], Blocks.STONE))
    rh_dress(H, name, [("broken_wall_mid", 5, 14, 1), ("broken_wall_low", 5, 15, 1), ("c_wreck", 13, 14, 2), ("c_f_crates", 12, 12, 0), ("c_cart", 16, 13, 1),
                       ("c_brazier", 14, 12, 0), ("c_grave", 3, 14, 0), ("c_grave", 2, 15, 0), ("c_catapult", 17, 16, 0), ("c_f_sacks", 15, 12, 1)])
    H.arena = (15, 15)
    return H


# ------------------------------------------------------------------------------------------------- river valley turn stairs
# Layouts picked by the owner 2026-12-09 ("Build all three"): A The Millrace Stair, B The Terrace Vineyards, C The Gorge Ferry. Stage 2 blockout.
# Owner: "looks too blocky": every outline is warped by smooth noise and the terraces are broad, ragged and stepped by two.
def rvs_road(top, foot):
    """The north leg is the flight, a level a tile from `top` at the north exit down to `foot` at the bend; then the east leg level."""
    road = {(10, z): max(foot, top - z) for z in range(0, 11)}
    road.update({(x, 10): foot for x in range(11, 21)})
    return road


def rvs_warp(name, x, z, amp=2.4, k=6):
    """The cell moved by smooth noise, so thresholds on it make ragged, curving edges instead of straight ones."""
    return x + amp * (2 * _vn(name, "wx", x, z, k, k) - 1), z + amp * (2 * _vn(name, "wz", x, z, k, k) - 1)


def rvs_rise(name, salt, x, z, lo, hi, step=2):
    """A broad height between lo and hi, in steps of `step`: slow noise, so the ledges are wide."""
    return lo + step * round((hi - lo) * _vn(name, salt, x, z, 8, 8) / step)


RVS_BLOCKOUT = False


def rvs_mass(name, salt, x, z, cx, cz, peak, slope, floor=7, step=3):
    """A hill or bluff that falls away from (cx, cz) in broad ledges `step` high, ragged at the edge: None when it has run out."""
    wx, wz = rvs_warp(name, x, z, 1.4, 5)
    e = peak - slope * math.hypot(wx - cx, wz - cz) - max(0, z - 6) * 1.2
    if e < floor + step / 2:
        return None
    return floor + step * round((e - floor) / step)


def rvs_path(*segs, spurs=()):
    """A switchback road from the east exit (20, 10) at level 7 to the north exit (10, 0): segments of ("flat" | "climb", cells), a climb
    rising a level a cell. Returns the road, and the level it ends at (must be 17). `spurs` are (cell, from_cell) lanes at a landing's level."""
    road, lv = {}, 7
    for mode, cells in segs:
        for c in cells:
            lv += 1 if mode == "climb" else 0
            road[c] = lv
    assert lv == 17 and (20, 10) in road and (10, 0) in road, lv
    for c, src in spurs:
        road[c] = road[src]
    return road


def rvs_near(road, x, z, name="n"):
    """The ground a hillside takes from a switchback road: the level of the nearest road cell, a broad ledge higher the further off
    (ragged by a warp), never one tile at a time."""
    wx, wz = rvs_warp(name, x, z, 1.3, 5)
    lv, d = min((l, math.hypot(c[0] - wx, c[1] - wz)) for c, l in road.items() for _ in [0]) if False else min(
        ((l, math.hypot(c[0] - wx, c[1] - wz)) for c, l in road.items()), key=lambda p: p[1])
    return lv + (1 if d <= 1.5 else 3 if d <= 4 else 6 if d <= 7 else 9)


def rvs_finish(H, name, wet, arena, props=(), clear=(), road=()):
    for c, lv in dict(road).items():
        if any(road.get(n, lv) != lv for n in ((c[0] + 1, c[1]), (c[0] - 1, c[1]), (c[0], c[1] + 1), (c[0], c[1] - 1))):
            H.skin[c] = Blocks.STONE                                                     # the flights are cut stone
    rv_turn(H, name, arena, set(wet), list(props), clear)
    bedding(H, name)
    return H


def bedding(H, name):
    h = H.h
    for c in sorted(h):                                                                   # the approved cliff look: bedding ledges course the faces
        for (dx, dz), yaw in (((0, -1), 0), ((-1, 0), 3), ((0, 1), 2), ((1, 0), 1)):
            n = (c[0] + dx, c[1] + dz)
            for level in range(8, h.get(n, 0), 6):
                if level >= h[c] + 3 and M.hsh(name, "bed", c[0], c[1], level, yaw) % 10 < 8:
                    H.fixed.append(("c_sm_ledge_" + "aaaaabbc"[M.hsh(name, "bed", c[0], c[1], level, yaw) % 8], c[0], c[1], level, yaw))


def cells(x0, z0, x1, z1):
    """Straight run of cells from (x0, z0) to (x1, z1), both included."""
    n = max(abs(x1 - x0), abs(z1 - z0))
    return [(x0 + (x1 - x0) * i // n if n else x0, z0 + (z1 - z0) * i // n if n else z0) for i in range(n + 1)]


def rvs_blockout(H, arena):
    H.arena = arena
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 10 ** 6, 99, 99
    return H


@plan("turn_stair", "river_valley", 1, "The Stepped Pools")
def stepped_pools(s, name):
    """A horseshoe of rock basins, four levels apart, spilling down both arms into one great pool with an old tree on its island.
    The road climbs the east arm and crosses behind the head of the falls."""
    H = new_plan(6)
    H.fixed = []
    road = rvs_path(("flat", cells(20, 10, 16, 10)), ("climb", cells(16, 9, 16, 3)), ("climb", cells(15, 3, 13, 3)),
                    ("flat", cells(12, 3, 10, 3)), ("flat", cells(10, 2, 10, 0)))
    basins = ((19, 4, 8, 2, 4), (15, 3, 6, 5, 7), (11, 2, 5, 8, 10), (7, 3, 6, 11, 13),         # the west arm
              (15, 12, 14, 4, 5), (11, 13, 14, 6, 8), (7, 13, 15, 9, 11),                       # the east arm
              (3, 7, 12, 5, 11), (3, 8, 11, 19, 20))                        # the great pool and its outlet
    island = lambda x, z: math.hypot(x - 10, z - 14.5) <= 2.1

    def pool(x, z):
        if (x, z) in road or island(x, z):
            return None
        for lv, x0, x1, z0, z1 in basins:
            outer = x0 if x1 <= 8 else x1 if x0 >= 12 else None                          # each side basin bellies away from the road
            if x0 <= x <= x1 and z0 <= z <= z1 and not (x == outer and z in (z0, z1)) and not (z1 - z0 > 2 and x in (x0, x1) and z == z1):
                return lv
        if ((x - 9.5) / 6.1) ** 2 + ((z - 14.5) / 4.9) ** 2 <= 1:                       # the great pool is round
            return 3
        return None

    def zone(x, z):
        if island(x, z):
            return 5
        if z <= 1 and 5 <= x <= 7:
            return 23                                                                   # the spring that feeds the top basin
        near = [pool(x + i, z + j) for i in (-1, 0, 1) for j in (-1, 0, 1) if pool(x + i, z + j)]
        if near:
            return max(near) + 1
        wx, wz = rvs_warp(name, x, z, 1.5, 5)
        if z <= 3:                                                                      # the back steps down in broad shelves
            if z <= 1 and wx <= 3.5:
                return 15
            if z <= 1 and wx >= 14.5:
                return 12 if wx >= 17.5 else 16
            return 23 if wx <= 3 or x >= 17 else 20
        if x <= 6:
            return 22 if wz <= 7 else 16 if wz <= 10.5 else 12 if wz <= 14.5 else 7
        if x >= 17:
            return 20 if z <= 8 else 7 if z <= 11 else 11 if wz <= 15 else 7
        if x >= 15:
            return 9 if z <= 12 else 5
        return 5

    h, wet = rv_ground(s, H, road, zone, pool, pool=lambda x, z: ((x - 9.5) / 4.2) ** 2 + ((z - 14.5) / 3.6) ** 2 <= 1)
    h = H.h
    for (x, z), lv in sorted(wet.items()):                                              # a fall wherever a basin meets a higher one
        drop = wet.get((x, z - 1), lv) - lv
        if drop in (4, 8, 16):
            H.fixed.append(("c_lv_fall%d" % drop, x, z, lv, 0))
    for x in (6, 7):
        H.fixed.append(("c_lv_fall4", x, 2, 19, 0))
    H.fixed += [("c_rv_footbridge", 6, 15, 6, 0), ("c_lv_greattree", 10, 14, h[(10, 14)], 1), ("c_boat", 13, 16, 3, 1)]
    H.block += [(x, z) for x in (9, 10, 11) for z in (13, 14, 15)]
    H.fixed += [("c_vb_lily", x, z, 3, (x + z) % 4) for (x, z), lv in sorted(wet.items()) if lv == 3 and z >= 12 and M.hsh(name, "lily", x, z) % 6 == 0]
    rim = {c for c in grow(set(wet), 1) - set(wet) - H.way - set(H.block) if c in h}
    for c in sorted(h):
        x, z = c
        if c in rim:
            H.skin[c] = Blocks.STONE
            k = M.hsh(name, "rim", x, z) % 5
            if k < 2:
                H.ats.append((("c_wf_ferns", "c_boulder_a")[k], x, z, h[c]))
        elif c not in wet and c not in H.way and all(h.get(n, h[c]) > h[c] - 3 for n in ((x + 1, z), (x - 1, z), (x, z + 1), (x, z - 1))):
            H.skin[c] = Blocks.GRASS                                                    # green shelves; stone on faces and rims
    clear = grow(set(wet), 1) | {(x, z) for x in range(3, 17) for z in range(12, W)}
    lift(H, h, wet)
    return rvs_finish(H, name, wet, (17, 15), (), clear, road)

@plan("turn_stair", "river_valley", 2, "The Ringed Hill")
def ringed_hill(s, name):
    """References: curved stone terraces with a winding stair, vine rows. A vineyard hill in the river valley, not a village: ragged
    rings planted in rows, cellar arcades in their walls, the press alone on the crown, one farmhouse and the river at its foot."""
    H = new_plan(6)
    H.fixed = []
    ring = [(12, 13), (11, 13), (11, 14), (10, 14), (9, 14), (8, 14), (7, 14), (6, 14), (6, 13), (5, 13), (4, 13), (4, 12), (3, 12)] + cells(3, 11, 3, 6)
    road = rvs_path(("flat", cells(20, 10, 15, 10)), ("climb", [(14, 10), (14, 11), (13, 11), (13, 12), (12, 12)]), ("flat", ring),
                    ("climb", [(3, 5), (4, 5), (4, 4), (5, 4), (5, 3)]), ("flat", [(6, 3), (7, 3), (8, 3), (9, 3), (9, 2), (10, 2), (10, 1), (10, 0)]))
    crown = [(8, 4), (7, 4), (7, 5), (6, 5), (6, 6), (5, 6), (5, 7), (5, 8), (6, 8), (7, 8), (8, 8)]
    road.update({c: 18 + i for i, c in enumerate(crown)})

    def river(x, z):
        return z + 1.4 * math.sin(x / 2.6) >= 18.4 or x - 1.2 * math.sin(z / 2.2) >= 18.6 and z >= 13

    def zone(x, z):
        if river(x, z):
            return 3
        wx, wz = rvs_warp(name, x, z, 1.1, 4)
        d = math.hypot(wx - 8, wz - 8.5)
        return 28 if d <= 3.1 else 22 if d <= 4.5 else 17 if d <= 6.0 else 12 if d <= 7.8 else 7 if d <= 10 else 5

    h, wet = rv_ground(s, H, road, zone, lambda x, z: 3 if river(x, z) else None)
    h = H.h
    for c in [c for c in H.skin if c not in wet and c not in H.way]:                    # soil on the rings, rock on the faces
        del H.skin[c]
    house(H, "c_house_cot", 16, 14, 3)
    H.fixed += [("c_rv_winepress", 8, 8, h[(8, 8)], 0)] if (8, 8) not in H.way else [("c_rv_winepress", 9, 8, h[(9, 8)], 0)]
    H.block += [(x, z) for x in range(8, 12) for z in range(7, 10)]
    faces = [c for c in sorted(h) if c not in H.way and c not in H.block and h.get((c[0], c[1] - 1), 0) - h[c] >= 5 and h[c] >= 7]
    arcade = []
    for x, z in faces:
        if all(abs(x - a) >= 3 or abs(z - b) >= 2 for a, b in arcade) and (x + 2, z) in faces:
            arcade.append((x, z))
            H.fixed.append(("c_arch3", x, z, min(h[(x, z - 1)], h[(x, z)] + 6), 0))
    vines = [c for c in sorted(h) if c not in H.way and c not in H.block and h[c] >= 7 and c[1] % 2 == 0
             and all(abs(c[0] - w[0]) + abs(c[1] - w[1]) > 1 for w in H.way)]
    H.fixed += [("c_rv_vinerow", x, z, h[(x, z)], 0) for x, z in vines]
    H.block += vines                                                                      # the rows stay bare of other planting
    H.fixed += [("c_rv_footbridge", 9, 18, 6, 1), ("c_boat", 3, 19, 4, 0)]
    return rvs_finish(H, name, wet, (16, 11), [("c_f_casks", 12, 9, 0), ("c_f_casks", 5, 11, 0), ("c_f_crates", 14, 13, 0), ("c_cart", 18, 11, 1),
                      ("c_f_table", 15, 12, 0), ("c_wf_shrine", 12, 4, 0), ("c_brazier", 8, 7, 0), ("c_woodstack", 2, 8, 0),                       ("c_hives", 18, 6, 0)], set(vines) | {(x, z) for x in range(5, 13) for z in range(5, 13) if (x, z) in H.block}, road)


@plan("turn_stair", "river_valley", 3, "The Sky Ferry")
def sky_ferry(s, name):
    """A wide gorge, and a rope ferry sixteen tiles long between its two walls: one basket low over the river, one high over the road.
    The walls step out and back in broad ledges, grassed on top, with a fall at the head of the gorge."""
    H = new_plan(6)
    H.fixed = []
    climb_cells = [(13, 10), (13, 9), (12, 9), (12, 8), (11, 8), (11, 7), (11, 6), (10, 6), (10, 5), (10, 4)]
    road = rvs_path(("flat", cells(20, 10, 14, 10)), ("climb", climb_cells), ("flat", cells(10, 3, 10, 0)))

    def stream(x, z):
        return 4 <= z <= 20 and abs(x - (6.4 + 1.3 * math.sin(z / 2.6))) < (1.4 if z < 15 else 2.6) or z >= 18 and 4 <= x <= 13

    def zone(x, z):
        if stream(x, z):
            return 3
        wx, wz = rvs_warp(name, x, z, 1.6, 4)
        if z <= 3:                                                                      # the head of the gorge
            if x <= 3:
                return 29 if wz <= 2 else 23
            if x >= 17:
                return 28 if wz <= 2 else 23
            if wz <= 0.8 and not 8 <= x <= 12:
                return 14
            return 20 if x <= 8 else 17 if x <= 12 else 22
        if x <= 3 or x < 4 and wx <= 3.5:                                               # the west wall
            if z > 16:
                return 9
            if z > 12:
                return 17 if wx > 1.5 else 13
            return 16 if wx <= 0.6 and z > 8 else 23
        if x >= 17:                                                                     # the east wall, cut by the road at z 9..11
            if z <= 8:
                return 23 if wx < 19.5 else 17
            if z <= 11:
                return 7
            return 15 if z <= 14 and wx > 17.5 else 11
        if z <= 5 and 9 <= x <= 14:
            return 14
        if z <= 8 and 9 <= x <= 15:
            return 11 if wx <= 13 else 8
        return 7 if x >= 9 and z <= 15 else 5

    h, wet = rv_ground(s, H, road, zone, lambda x, z: 3 if stream(x, z) else None)
    h = H.h
    for c in [c for c in H.skin if c not in wet and c not in H.way]:                    # grass on the ledges, rock on the faces
        del H.skin[c]
    H.fixed += [("c_rv_skyferry", 10, 7, 23, 0)]
    H.block += [(x, z) for x in (2, 18) for z in (6, 7, 8)]
    for model, x, z in (("c_house_cot", 2, 4), ("c_house_low", 18, 4)):
        house(H, model, x, z, 3)
    H.fixed += [("c_lv_fall17", x, 4, 3, 0) for x in (6, 7)]
    H.fixed += [("c_vb_hoist", 2, 11, h[(2, 11)], 0), ("c_vb_hoist", 18, 8, h[(18, 8)], 0)]
    for x, z in ((4, 10), (16, 6), (4, 14), (16, 13)):                                  # timber towers up the gorge walls
        if (x, z) not in H.way and (x, z) not in wet:
            H.fixed.append(("c_rh_scaffold", x, z, h[(x, z)], 0))
            H.block.append((x, z))
    stilts = [c for c in ((16, 9), (4, 12), (9, 5), (15, 4), (3, 17)) if c not in H.way and c not in H.block and c not in wet]
    H.fixed += [("c_op_stilts", x, z, h[(x, z)], 1) for x, z in stilts]
    H.fixed += [("c_boat", 7, 19, 4, 0), ("c_rv_footbridge", 7, 14, 6, 0)]
    edge = {(x, z) for x in range(21) for z in range(21) if x <= 1 or x >= 19 or z <= 1}
    return rvs_finish(H, name, wet, (16, 11), [("c_f_crates", 9, 14, 0), ("c_f_casks", 10, 16, 0), ("c_cart", 17, 11, 1), ("c_woodstack", 2, 13, 0),
                      ("c_f_sacks", 15, 12, 0), ("c_brazier", 12, 11, 0), ("c_f_table", 14, 14, 0), ("c_fq_winch", 3, 5, 0),
                      ("c_fq_winch", 17, 6, 0), ("c_wf_shrine", 9, 2, 0)], {(x, z) for x in range(21) for z in range(21)} - edge, road)


# ------------------------------------------------------------------------------------------------- deep forest stair turns
@plan("turn_stair", "deep_forest", 1, "The Falls Cleft")
def falls_cleft(s, name):
    """A forest cliff split round a lone wooded crag. A fall drops on each side of the rock into one pool; the
    road crosses in front of the crag on two causeways, climbs the west wall and leaves along the top."""
    H = new_plan(5)
    H.fixed = []
    road = rvs_path(("flat", cells(20, 10, 18, 10)), ("climb", cells(18, 11, 15, 11)), ("flat", cells(14, 11, 10, 11)),
                    ("flat", cells(10, 12, 3, 12)), ("climb", cells(2, 12, 2, 7)), ("flat", cells(2, 6, 2, 2)), ("flat", cells(3, 2, 10, 2)),
                    ("flat", cells(10, 1, 10, 0)))                                      # the crossing bends round the crag's foot
    ring = lambda x, z: ((x - 9) / 6.6) ** 2 + ((z - 15.5) / 4.0) ** 2 <= 1

    def pool(x, z):
        if (x, z) in road:
            return None
        if 4 <= x <= 5 and 4 <= z <= 10:
            return 8                                                                    # the thin west thread
        if 12 <= x <= 15 and z <= 3:
            return 19                                                                   # the east stream, high on the cliff
        if 12 <= x <= 15 and 4 <= z <= 9:
            return 3                                                                    # the wide east cleft
        if ring(x, z) or (12 <= x <= 15 and 13 <= z <= 14) or (4 <= x <= 5 and z == 14) or (8 <= x <= 9 and z >= 18):
            return 3
        return None

    def zone(x, z):
        wx, wz = rvs_warp(name, x, z, 1.3, 5)
        if z == 0 and not 9 <= x <= 11:                                                 # the back edge steps down in broad shelves
            return 17 if x <= 3 else 14 if x <= 8 else 19 if x <= 15 else 21
        if x == 0 and z <= 12:
            return 18 if z <= 6 else 13
        if 6 <= x <= 11 and 3 <= z <= 10:                                               # the lone crag, leaning west of its middle
            if 7 <= x <= 8 and 4 <= z <= 6:
                return 27
            if x >= 9 and z <= 7:
                return 22
            return 17 if x >= 9 else 14 if z >= 8 else 20
        if z <= 9:
            if x <= 1:
                return 29 if wz <= 4 else 22
            if x >= 16:
                return 30 if wz <= 4 else 24 if wx <= 18 else 19
            if z <= 1:
                return 23
            return 16
        if x <= 2:
            return 21 if wz <= 12.5 else 14 if wz <= 15.5 else 7
        if x >= 16 and z <= 9:
            return 16
        if pool(x - 1, z) or pool(x + 1, z) or pool(x, z - 1) or pool(x, z + 1):
            return 4
        return 6 if z <= 12 else 5

    h, wet = rv_ground(s, H, road, zone, pool)
    h = H.h
    for x in (4, 5):                                                                    # west: two drops, off the top road and the causeway
        assert (x, 4) in wet and h[(x, 3)] == 17, (x, h[(x, 3)])
        H.fixed += [("c_lv_fall5", x, 4, 8, 0), ("c_lv_fall4", x, 4, 13, 0)]
        assert (x, 14) in wet and h[(x, 13)] == 11, (x, h[(x, 13)])
        H.fixed.append(("c_lv_fall8", x, 14, 3, 0))
    for x in (12, 13, 14, 15):                                                          # east: one tall drop, then off the causeway
        assert (x, 4) in wet and wet.get((x, 3)) == 19, (x, wet.get((x, 3)))
        H.fixed.append(("c_lv_fall16", x, 4, 3, 0))
        assert (x, 13) in wet and h[(x, 12)] == 11, (x, h[(x, 12)])
        H.fixed.append(("c_lv_fall8", x, 13, 3, 0))
    for c in road:
        H.skin[c] = Blocks.STONE
    H.fixed += [(m, x, z, 3, y) for m, x, z, y in (("c_boulder_big", 15, 14, 1), ("c_boulder_a", 12, 14, 0), ("c_boulder_a", 4, 15, 2),
                                                   ("c_boulder_b", 13, 9, 3), ("c_boulder_a", 6, 15, 1)) if (x, z) in wet]
    H.stone = set(road)
    crown = [("c_tree_broad", 7, 5), ("cliff_pine", 10, 7), ("c_tree_young", 7, 9)]  # three trees only: the rock must read
    H.fixed += [(m, x, z, h[(x, z)], (x + z) % 4) for m, x, z in crown]
    H.block += [(x, z) for _, x, z in crown]
    H.ats += [("c_froth_rock", x, z, 3) for x, z in ((4, 14), (5, 15), (12, 13), (14, 13), (15, 13))]
    rim = {c for c in grow(set(wet), 1) - set(wet) - H.way - set(H.block) if c in h and h[c] <= 12}
    H.ats += [(("c_wf_ferns", "c_boulder_a")[M.hsh(name, "rim", *c) % 2], c[0], c[1], h[c]) for c in sorted(rim) if M.hsh(name, "rimk", *c) % 3 == 0]
    clear = grow(set(wet), 1) | {(x, z) for x in range(2, 17) for z in range(3, W)}      # the crag, the falls and the pool stay open
    H = df_turn(H, name, (17, 15), wet, [("c_brazier", 19, 11, 0), ("c_brazier", 3, 12, 0)], [(1, 3), (18, 2), (19, 15)], clear)
    H.props = [p for p in H.props if p[0] not in TREE_MODELS or p[1] <= 1 or p[1] >= 17 or p[2] <= 1]   # woods only round the edge
    H.tree_every = 10 ** 6
    bedding(H, name)
    return H


@plan("turn_stair", "deep_forest", 2, "The Rooted Ravine")
def rooted_ravine(s, name):
    """A great natural ravine through rising forest land. The road climbs the east bank, crosses the gap on a mossy rock arch,
    follows the west side north and comes back over the head of the fall."""
    H = new_plan(5)
    H.fixed = []
    road = rvs_path(("flat", cells(20, 10, 17, 10)), ("climb", cells(17, 11, 17, 14)), ("climb", cells(16, 14, 13, 14)),
                    ("flat", cells(12, 14, 4, 14)), ("climb", cells(3, 14, 3, 13)), ("flat", cells(3, 12, 3, 3)),
                    ("flat", cells(4, 3, 10, 3)), ("flat", cells(10, 2, 10, 0)))
    mid = (6, 6, 6, 6, 7, 7, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 7, 7, 8, 8)                  # the stream, row by row

    def gap(x, z):
        hw = 2 if z <= 10 else 3
        return mid[z] - hw <= x <= max(mid[z] + hw, 12 if 4 <= z <= 10 else 0)

    def pool(x, z):
        if (x, z) in road or abs(x - mid[z]) > 1:
            return None
        return 15 if z <= 1 else 3

    def zone(x, z):
        if gap(x, z) and z >= 2:
            return 4
        if z <= 2 and x <= 9:                                                           # the stream comes through a notch at the back
            return 18
        wx, wz = rvs_warp(name, x, z, 1.8, 6)                                           # one big hill, the ravine cut down through it
        if x >= 14 and wz >= 15.5:                                                      # its foot, the fighting ground
            return 9
        d = math.hypot((wx - 8) * (1.4 if wx > 8 else 1.3), wz - 4)
        return 29 if d <= 7 else 25 if d <= 10 else 21 if d <= 13 else 17 if d <= 16 else 13 if d <= 19 else 9

    h, wet = rv_ground(s, H, road, zone, pool)
    h = H.h
    for x in (6, 7, 8):                                                                 # the fall, off the top crossing
        assert wet.get((x, 5)) == 3 and h[(x, 4)] == 17, (x, wet.get((x, 5)), h[(x, 4)])
        H.fixed += [("c_lv_fall5", x, 5, 3, 0), ("c_lv_fall5", x, 5, 8, 0), ("c_lv_fall4", x, 5, 13, 0)]
    H.fixed += [("c_rr_arch", 8, 16, 3, 0), ("c_rr_arch", 8, 12, 3, 2)]                  # the rock arch, both faces
    H.stone = set(road)
    for c in road:
        H.skin[c] = Blocks.STONE
    clear = {(x, z) for x in range(W) for z in range(W) if gap(x, z)} | grow(set(road), 1)
    H = df_turn(H, name, (17, 17), wet, [], [(2, 3), (14, 2)], clear)
    H.props = [p for p in H.props if p[0] not in TREE_MODELS or M.hsh(name, "thin", p[1], p[2]) % 3 == 0]   # the land must still read
    H.tree_every = 10 ** 6
    bedding(H, name)
    return H

@plan("turn_stair", "deep_forest", 3, "The Pine Tower")
def pine_tower(s, name):
    """A ragged rock tower rising to a peak, split by a cleft from its broken shoulder, and a spire standing free of
    it, all rising out of the forest. The road winds round the foot: down the east side, across the south, up the west."""
    H = new_plan(7)
    H.fixed = []
    road = rvs_path(("flat", cells(20, 10, 16, 10)), ("climb", cells(16, 11, 16, 15)), ("flat", cells(16, 16, 16, 17)),
                    ("flat", cells(15, 17, 5, 17)), ("flat", cells(5, 16, 5, 15)), ("flat", cells(4, 15, 3, 15)),
                    ("climb", cells(3, 14, 3, 10)), ("flat", cells(3, 9, 3, 4)), ("flat", cells(4, 4, 5, 4)),
                    ("flat", cells(5, 3, 10, 3)), ("flat", cells(10, 2, 10, 0)))
    tower = set()

    def zone(x, z):
        wx, wz = rvs_warp(name, x, z, 1.1, 4)
        main = math.hypot(wx - 8, wz - 9) <= 3.4                                         # the main shaft, sheer on the west
        broken = math.hypot(wx - 12, wz - 7.5) <= 2.4                                    # its broken shoulder, past the cleft
        spire = math.hypot(x - 11.8, z - 13.2) <= 1.7                                    # the spire standing free
        if main or broken or spire:
            tower.add((x, z))
        if main:                                                                        # the peak, off centre, in two shelves
            d = math.hypot(wx - 7, wz - 8.2)
            return 30 if d <= 2.7 else 27
        if spire:
            return 28
        if broken:
            return 23
        if math.hypot(wx - 9, wz - 11) <= 4.6:                                          # rubble steps, only round the south-west
            tower.add((x, z))
            return 17 if wx <= 8 and wz <= 13 else 13 if wx <= 9 else 10
        if x >= 14 and wz <= 6:                                                         # a low shoulder behind, in two ledges
            return 15 if wx >= 17.5 and wz <= 3 else 12
        if x >= 13 and z >= 9:                                                          # the foot, the fighting ground
            return 7
        if wz <= 3:
            return 14 if wx <= 4 else 11 if x <= 7 else 9
        if wz >= 12:
            return 7 if x >= 7 else 9 if wz <= 18 else 6
        return 12 if wx <= 6 else 9

    rv_ground(s, H, road, zone, lambda x, z: None)
    for x, z, lv in ((6, 18, 9), (7, 18, 9), (7, 19, 8), (11, 18, 10), (12, 18, 8), (13, 18, 8), (12, 19, 7), (9, 19, 9), (9, 20, 9), (10, 20, 8),
                     (4, 18, 10), (4, 19, 8), (15, 18, 8)):                              # the south bank breaks into bays and buttresses
        if (x, z) not in road:
            H.h[(x, z)] = lv
    for c, lv in H.h.items():
        if lv >= 22 and c in tower:                                                  # grass on the crowns
            H.skin.pop(c, None)
    H.stone = set(road)
    for c in road:
        H.skin[c] = Blocks.STONE
    H = df_turn(H, name, (18, 16), {}, [], [], tower | grow(set(road), 1))
    H.props = [p for p in H.props if p[0] not in TREE_MODELS or M.hsh(name, "thin", p[1], p[2]) % 3 == 0]   # the tower must stand clear
    h = H.h
    for x, z in ((7, 8), (6, 9), (9, 8), (10, 10), (12, 13), (11, 14), (12, 7), (13, 8), (6, 11), (7, 12), (9, 12)):   # pines cling to every shelf
        if (x, z) not in road:
            H.props.append(("cliff_pine", x, z, 0))
    for c in sorted(h):                                                                  # moss curtains and roots down the tall faces
        for (dx, dz), yaw in (((0, -1), 0), ((-1, 0), 3), ((0, 1), 2), ((1, 0), 1)):
            n = (c[0] + dx, c[1] + dz)
            drop = h.get(n, 0) - h[c]
            k = M.hsh(name, "hang", c[0], c[1], yaw) % 8
            if drop >= 6 and n in tower and k < 3:
                H.fixed.append(("c_wf_wallmoss", c[0], c[1], h[n], yaw))
            elif drop >= 5 and k == 3:
                H.fixed.append(("c_roots_hang", c[0], c[1], h[n] - 4, yaw))
    for c in sorted(h):                                                                  # fallen rock at the foot of the tower and the south bank
        foot = c not in road and c not in tower and any(h.get((c[0] + a, c[1] + b), 0) >= h[c] + 4 for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)))
        if foot and (c[1] >= 18 or grow({c}, 1) & tower) and M.hsh(name, "fk", *c) % 3 == 0:
            H.props.append((("c_scree_a", "c_boulder_a", "c_scree_b", "c_boulder_b")[M.hsh(name, "fk2", *c) % 4], c[0], c[1], M.hsh(name, "fy", *c) % 4))
    H.props += [("c_boulder_big", 8, 19, 1), ("cliff_pine", 6, 20, 0), ("cliff_pine", 12, 20, 0), ("c_wf_ferns", 11, 19, 0),
                ("c_vb_logs", 19, 19, 0), ("c_boulder_b", 14, 19, 0), ("c_boulder_big", 14, 8, 0), ("c_wf_ferns", 1, 12, 0)]
    H.tree_every = 10 ** 6
    bedding(H, name)
    return H


@plan("turn_bridge", "deep_forest", 1, "The Broken Grove")
def broken_grove(s, name):
    """One living elder tree stands at the bend: the road goes into its north side and out of its east side, then crosses
    the gully on a natural rock arch. The fight is in the root clearing south of it."""
    H = new_plan(12)
    H.fixed = []
    road = {c: 12 for c in cells(10, 0, 10, 10) + cells(11, 10, 20, 10)}
    mid = (16, 16, 16, 15, 15, 15, 16, 16, 16, 16, 16, 16, 16, 15, 15, 15, 16, 16, 17, 17, 17)   # the gully, row by row

    def zone(x, z):
        if abs(x - mid[z]) <= 2:
            return 3
        wx, wz = rvs_warp(name, x, z, 1.6, 6)
        if x < mid[z]:
            if math.hypot(x - 10, z - 10) <= 6.2:                                       # the root clearing, level with the road
                return 12
            if wx <= 4:                                                                 # the grove rises west and north
                return 22 if wz <= 7 else 17 if wz <= 13 else 12 if wz <= 18 else 9
            if wz <= 3.5:
                return 17
            return 12 if wz <= 18 else 9
        if wz <= 6:
            return 20 if wx >= 18.5 and wz <= 4 else 16
        return 12 if wz <= 17.5 else 9

    h, wet = rv_ground(s, H, road, zone, lambda x, z: 3 if abs(x - mid[z]) <= 1 and (x, z) not in road else None)
    H.stone = set(road)
    for c in road:
        H.skin[c] = Blocks.STONE
    H.fixed += [("c_rr_arch", 16, 12, 0, 0), ("c_rr_arch", 16, 8, 0, 2), ("c_fg_elder", 10, 10, 12, 0)]
    H.block += [c for c in H.h if math.hypot(c[0] - 10, c[1] - 10) <= 3.2 and c not in road]    # solid wood
    clear = {c for c in H.h if math.hypot(c[0] - 10, c[1] - 10) <= 5.5} | grow(set(road), 1) | {c for c in H.h if abs(c[0] - mid[c[1]]) <= 2}
    H = df_turn(H, name, (9, 16), wet, [], [], clear)
    H.props = [p for p in H.props if p[0] not in TREE_MODELS or math.hypot(p[1] - 10, p[2] - 11) >= 9 and M.hsh(name, "thin", p[1], p[2]) % 2 == 0]   # the elder stands clear: wood only at the edges
    H.props += [("c_wf_ferns", 5, 8, 0), ("c_wf_ferns", 6, 13, 0), ("c_boulder_b", 5, 12, 1), ("c_boulder_a", 13, 15, 0), ("c_wf_ferns", 12, 5, 0)]
    h = H.h
    for c in sorted(h):                                                                  # moss curtains and roots down the cliffs
        for (dx, dz), yaw in (((0, -1), 0), ((-1, 0), 3), ((0, 1), 2), ((1, 0), 1)):
            drop = h.get((c[0] + dx, c[1] + dz), 0) - h[c]
            k = M.hsh(name, "hang", c[0], c[1], yaw) % 9
            if drop >= 5 and k < 2:
                H.fixed.append(("c_wf_wallmoss", c[0], c[1], h[c] + drop, yaw))
            elif drop >= 5 and k == 2:
                H.fixed.append(("c_roots_hang", c[0], c[1], h[c] + drop - 4, yaw))
    for x, z in ((19, 3), (20, 6), (18, 5), (19, 13), (20, 16), (18, 18), (20, 19)):   # the far bank is wooded too
        H.props.append(("cliff_pine", x, z, 0))
    H.tree_every = 10 ** 6
    bedding(H, name)
    return H


@plan("turn_bridge", "deep_forest", 2, "The Linked Crags")
def linked_crags(s, name):
    """Three crags stand in a high tarn, joined by two stone arches. The road crosses the water low, under both arches; ladders go up
    to the ledges, and from the ledges the arches are a second floor to fight on."""
    H = new_plan(5)
    H.fixed = []
    road = {c: 5 for c in cells(10, 0, 10, 10) + cells(11, 10, 20, 10)}
    ROAD, WATER, LEDGE = 5, 3, 11
    ledge = {(6, 6), (6, 7), (6, 8), (6, 9), (14, 5), (14, 6), (15, 6), (14, 7), (15, 7), (14, 14), (15, 14), (13, 14), (13, 15), (12, 15)}
    feet = {(7, 9): 6, (8, 9): 5, (9, 9): 5, (11, 11): 5, (11, 12): 5, (11, 14): 5, (11, 15): 6}             # the stones out to the two ladders
    feet[(11, 13)] = 5
    deck = {}
    for i, x in enumerate(range(7, 14)):                                                          # the north arch, over the road
        deck[(x, 6)] = deck[(x, 7)] = (11, 12, 12, 13, 12, 12, 11)[i]
    for i, z in enumerate(range(8, 14)):                                                          # the east arch, over the road
        deck[(14, z)] = deck[(15, z)] = (11, 12, 13, 13, 12, 11)[i]
    crags = set()
    stacks = {(4, 12): 9, (4, 13): 6, (5, 13): 5, (7, 15): 7, (8, 15): 5, (7, 16): 4, (3, 11): 5,                 # outcrops standing in the water
              (12, 2): 7, (11, 2): 4, (12, 3): 5, (18, 12): 6, (18, 13): 4}

    def crag(x, z):
        wx, wz = rvs_warp(name, x, z, 1.0, 4)
        a, b, c = math.hypot(wx - 3.8, wz - 7), math.hypot(wx - 16, wz - 3.6), math.hypot(wx - 15.8, wz - 16.2)
        if a <= 2.7:                                                                             # the west crag: broad, two heads
            return 27 if math.hypot(wx - 3, wz - 6) <= 1.6 else 21
        if b <= 2.0:                                                                             # the north crag: the low one
            return 21 if wx >= 16 else 17
        if c <= 2.4:                                                                             # the south crag: the tallest, a spire
            return 30 if math.hypot(wx - 16.4, wz - 16.5) <= 1.4 else 22
        return None

    def in_tarn(x, z):
        wx, wz = rvs_warp(name, x, z, 1.4, 5)
        return math.hypot((wx - 10) / 9.2, (wz - 10) / 8.6) <= 1

    def zone(x, z):
        if (x, z) in ledge:
            return LEDGE
        if (x, z) in feet:
            return feet[(x, z)]
        if (x, z) in stacks:
            return stacks[(x, z)]
        lv = crag(x, z)
        if lv:
            crags.add((x, z))
            return lv
        if in_tarn(x, z):
            return WATER
        wx, wz = rvs_warp(name, x, z, 1.6, 6)
        if wx <= 4 and wz <= 3:
            return 11
        if wx <= 2.5:
            return 9 if wz <= 12 else 7
        return 6 if wz >= 12 else ROAD

    def water_at(x, z):
        c = (x, z)
        if c in road or c in ledge or c in feet or c in stacks or crag(x, z) or not in_tarn(x, z):
            return None
        return WATER

    h, floor = ground(s, road, lambda x, z: water_at(x, z) or zone(x, z), keep={(x, z) for x in range(W) for z in range(W)} - set(road))
    for c in sorted(floor):                                                                      # the road's shoulders break into the tarn
        if c not in road and c not in s.reserved and c not in feet and c not in ledge and in_tarn(*c) and M.hsh(name, "lip", *c) % 3:
            floor.pop(c) if isinstance(floor, dict) else floor.discard(c)
            h[c] = WATER
    for c in feet:
        h[c] = feet[c]
    for c in ledge:
        h[c] = LEDGE
    wet = {c: WATER for c in h if h[c] == WATER and c not in floor and in_tarn(*c)}
    finish(H, h, road, floor, {c: Blocks.STONE for c in h if c not in floor and (c in wet or h[c] >= 11)}, keep=set(h))
    water_cells(H, h, set(wet), floor, "c_pc_water%d" % WATER)
    H.stone = set(road) | set(feet) | set(stacks)
    for c in H.stone:
        H.skin[c] = Blocks.STONE
    for (x, z), lv in deck.items():                                                              # the arches: stone, deep at the springs
        out = min(x - 7, 13 - x) if z <= 7 else min(z - 8, 13 - z)                               # tiles from the nearer spring
        deep = 5 if out == 0 else 3 if out == 1 else 2
        for layer in range(lv - deep + 1, lv + 1):
            H.cubes.append((x, layer, z, Blocks.STONE))
    H.walk, H.deck_levels = set(deck), dict(deck)
    ladder(H, (7, 9), (6, 9))                                                                    # up the west crag
    ladder(H, (11, 15), (12, 15))                                                                # up the south crag
    clear = crags | set(stacks) | ledge | set(feet) | set(deck) | grow(set(road), 1)
    H = df_turn(H, name, (6, 17), wet, [], [], clear)
    H.props = [p for p in H.props if p[0] not in TREE_MODELS or M.hsh(name, "thin", p[1], p[2]) % 3 == 0]   # the crags stand clear
    for c, lv in H.h.items():
        if lv >= 17 and c in crags:                                                              # grass on the crowns
            H.skin.pop(c, None)
    h = H.h
    for x, z in ((2, 6), (4, 5), (3, 8), (16, 3), (17, 4), (16, 17), (15, 17), (17, 16)):         # pines on the crags
        if (x, z) in crags:
            H.props.append(("cliff_pine", x, z, 0))
    for c in sorted(h):                                                                          # moss curtains and roots down the faces
        for (dx, dz), yaw in (((0, -1), 0), ((-1, 0), 3), ((0, 1), 2), ((1, 0), 1)):
            n = (c[0] + dx, c[1] + dz)
            drop = h.get(n, 0) - h[c]
            k = M.hsh(name, "hang", c[0], c[1], yaw) % 8
            if drop >= 8 and n in crags and k < 2 and c not in deck and c not in feet:
                H.fixed.append(("c_wf_wallmoss", c[0], c[1], h[n], yaw))
            elif drop >= 5 and k == 2 and c not in deck and c not in feet:
                H.fixed.append(("c_roots_hang", c[0], c[1], h[n] - 4, yaw))
    for x, z in sorted(deck):                                                                    # the arches: moss and roots off their sides, over water only
        for (dx, dz), yaw in (((0, -1), 2), ((0, 1), 0), ((-1, 0), 1), ((1, 0), 3)):
            c = (x + dx, z + dz)
            k = M.hsh(name, "arch", x, z, yaw) % 4
            if c in wet and c not in deck and not grow({c}, 1) & set(road):
                if k == 0:
                    H.fixed.append(("c_wf_wallmoss", c[0], c[1], deck[(x, z)], yaw))
                elif k == 1:
                    H.fixed.append(("c_roots_hang", c[0], c[1], deck[(x, z)] - 4, yaw))
    for x, z in ((7, 6), (9, 7), (12, 6), (15, 8), (14, 11), (15, 13)):                          # tufts in the arches' cracks
        H.ats.append(("c_wf_ferns", x, z, deck[(x, z)]))
    near = grow(set(road), 1) | set(feet) | set(deck)
    for c in sorted(set(wet) - near):                                                            # rocks fallen from the crags, standing in the water
        beside = bool(grow({c}, 1) & crags)
        k = M.hsh(name, "rock", *c)
        if beside and k % 3 == 0:
            H.props.append((("c_boulder_big", "c_boulder_a", "c_boulder_b")[k // 3 % 3], c[0], c[1], k % 4))
        elif not beside and k % 17 == 0:
            H.props.append((("c_boulder_a", "c_boulder_b")[k // 17 % 2], c[0], c[1], k % 4))
    H.reeds = sorted(c for c in H.h if c in wet and c not in near and grow({c}, 1) - set(wet) - crags and M.hsh(name, "reed", *c) % 2 == 0)
    H.props += [("cliff_pine", 4, 12, 0), ("cliff_pine", 12, 2, 0), ("c_wf_ferns", 7, 15, 0), ("c_vb_logs", 4, 16, 1), ("c_wf_ferns", 2, 17, 0), ("c_wf_ferns", 9, 19, 0), ("c_boulder_big", 2, 19, 0), ("c_wf_ferns", 19, 12, 0)]
    for x, z in ((1, 2), (2, 1), (4, 1), (1, 11), (1, 14), (2, 20), (4, 19), (19, 2), (20, 4), (19, 19), (20, 13), (18, 20)):   # pines ring the tarn
        if (x, z) not in road and (x, z) not in crags:
            H.props.append(("cliff_pine", x, z, 0))
    H.tree_every = 10 ** 6
    bedding(H, name)
    return H


@plan("turn_bridge", "deep_forest", 3, "The Mother Tree")
def mother_tree(s, name):
    """One mother tree stands inside the bend. Its huge low limbs are a second floor: one droops to the ground as the way up, one runs
    over the road to the west hill, one rests on the east rock. The road passes under two of them."""
    H = new_plan(5)
    H.fixed = []
    road = {c: 5 for c in cells(10, 0, 10, 10) + cells(11, 10, 20, 10)}
    # the walking tiles under the three boughs' curves (map_kit.js c_mt_tree draws the same points)
    boughs = (((12.8, 7.2), (11, 6.6), (9.2, 5.1), (7.6, 5.4), (6, 6.4)),
              ((12.8, 7.2), (14.4, 8.6), (15.2, 10.2), (14.2, 12), (14.3, 14), (15.2, 15.6), (14.8, 17.4)),
              ((12.8, 7.2), (14.6, 8), (16.4, 7.4), (17.5, 5.6), (18, 4), (19.6, 3.2)))
    under = {}
    for n, pts in enumerate(boughs):
        for i in range(len(pts) - 1):
            p0, p1, p2, p3 = pts[max(0, i - 1)], pts[i], pts[i + 1], pts[min(len(pts) - 1, i + 2)]
            for step in range(24):
                f = step / 24
                at = [0.5 * (2 * p1[k] + (p2[k] - p0[k]) * f + (2 * p0[k] - 5 * p1[k] + 4 * p2[k] - p3[k]) * f * f
                             + (3 * p1[k] - p0[k] - 3 * p2[k] + p3[k]) * f ** 3) for k in (0, 1)]
                for x in range(int(at[0]) - 1, int(at[0]) + 3):
                    for z in range(int(at[1]) - 1, int(at[1]) + 3):
                        if math.hypot(x - at[0], z - at[1]) <= 0.75:
                            under[(x, z)] = {12: 10, 13: 9, 14: 8, 15: 7, 16: 6, 17: 5, 18: 5}.get(z, 11) if n == 1 else 11
    low = {c: lv for c, lv in under.items() if lv <= 8}                                              # where the bough comes to earth
    rest = {c for c in under if (c[0] <= 6 and c[1] <= 8) or (c[0] >= 18 and c[1] <= 7)}            # tips lying on the hill and the rock
    deck = {c: lv for c, lv in under.items() if c not in low and c not in rest}
    trunk = {(x, z) for x in range(W) for z in range(W) if math.hypot(x - 14, z - 5) <= 2.3} - set(under)

    def pond(x, z):
        wx, wz = rvs_warp(name, x, z, 1.4, 5)
        return math.hypot((wx - 1) / 4.5, (wz - 20) / 3.2) <= 1

    def zone(x, z):
        if (x, z) in low:
            return low[(x, z)]
        wx, wz = rvs_warp(name, x, z, 1.4, 5)
        if x <= 6 and wz <= 8.5:                                                                    # the west hill the limb rests on
            return 17 if wx <= 3 and wz <= 3.5 else 11
        if x >= 18 and wz <= 7:                                                                     # the east rock
            return 18 if wx >= 19.5 and wz <= 1.5 else 11 if wz >= 2.5 else 14
        if x >= 17 and wz >= 13.5:                                                                  # the south-east bank
            return 18 if wx >= 19 and wz >= 17 else 12
        if wz <= 2.5 and wx <= 8:
            return 14
        if wx <= 2.5:
            return 14 if wz <= 12 else 11 if wz <= 15 else 8
        if wz <= 1.5 and x >= 12:
            return 14
        if wz >= 18.5 and 8 <= wx <= 13:
            return 9
        return 5

    h, wet = rv_ground(s, H, road, zone, lambda x, z: 3 if pond(x, z) and (x, z) not in road else None)
    H.stone = set(road)
    for c in road:
        H.skin[c] = Blocks.STONE
    for (x, z), lv in deck.items():
        H.cubes.append((x, lv, z, Blocks.WOOD))
    H.walk, H.deck_levels, H.model_floor = set(deck), dict(deck), set(deck)
    H.fixed.append(("c_mt_tree", 14, 5, 5, 0))
    H.block += sorted(trunk)
    clear = set(deck) | trunk | set(low) | grow(set(road), 1) | {c for c in h if math.hypot(c[0] - 14, c[1] - 7) <= 5}
    H = df_turn(H, name, (7, 13), wet, [], [], clear)
    H.props = [p for p in H.props if p[0] not in TREE_MODELS or math.hypot(p[1] - 13, p[2] - 8) >= 9 and M.hsh(name, "thin", p[1], p[2]) % 2 == 0]      # the mother tree stands alone
    for x, z in ((1, 1), (3, 2), (1, 6), (20, 1), (20, 15), (19, 18), (18, 20), (1, 12), (2, 10)):
        H.props.append(("cliff_pine", x, z, 0))
    H.props += [("c_wf_ferns", 4, 12, 0), ("c_boulder_b", 3, 14, 1), ("c_boulder_a", 19, 12, 0), ("c_wf_ferns", 12, 19, 0)]
    h = H.h
    for c in sorted(h):                                                                          # moss curtains and roots down the faces
        for (dx, dz), yaw in (((0, -1), 0), ((-1, 0), 3), ((0, 1), 2), ((1, 0), 1)):
            n = (c[0] + dx, c[1] + dz)
            drop = h.get(n, 0) - h[c]
            k = M.hsh(name, "hang", c[0], c[1], yaw) % 8
            if drop >= 6 and k < 2 and c not in under and c not in road:
                H.fixed.append(("c_wf_wallmoss", c[0], c[1], h[n], yaw))
            elif drop >= 5 and k == 2 and c not in under and c not in road:
                H.fixed.append(("c_roots_hang", c[0], c[1], h[n] - 4, yaw))
    for c in ((10, 5), (12, 7), (15, 10), (16, 7), (14, 13), (7, 5)):                             # ferns rooted in the boughs' hollows
        if c in deck:
            H.ats.append(("c_wf_ferns", c[0], c[1], deck[c]))
    taken = {(p[1], p[2]) for p in H.props} | set(road) | set(under) | set(H.block) | set(wet)
    for c in sorted(h):                                                                          # ferns thick about the great roots
        if 2.3 < math.hypot(c[0] - 14, c[1] - 5) <= 4.5 and c not in taken and M.hsh(name, "foot", *c) % 3 == 0:
            H.ats.append(("c_wf_ferns", c[0], c[1], h[c]))
    for c in ((9, 14), (4, 16), (17, 12)):                                                        # old fallen boughs and stones
        if c not in taken:
            H.props.append(("c_vb_logs" if c == (4, 16) else "c_boulder_a", c[0], c[1], 1))
    H.tree_every = 10 ** 6
    bedding(H, name)
    return H


@plan("turn_stair", "village_basin", 1, "The Garden Bowl")
def garden_bowl(s, name):
    """Kitchen gardens on broad curved terraces round a pond, an old apple tree on its island like a player on a stage, the chapel and
    manor looking down from the head of the bowl. The road climbs round the lower terrace and out along the rim."""
    H = new_plan(7)
    H.fixed = []
    road = rvs_path(("flat", cells(20, 10, 16, 10)), ("climb", cells(15, 10, 13, 10)),
                    ("flat", [(12, 10), (12, 9), (11, 9), (10, 9), (9, 9), (9, 10), (8, 10), (7, 10), (7, 11), (6, 11), (6, 12), (5, 12)] + cells(5, 13, 5, 16)),
                    ("climb", [(4, 16), (3, 16), (2, 16)]),
                    ("flat", cells(2, 15, 2, 9) + [(3, 9), (3, 8), (3, 7), (4, 7), (4, 6), (5, 6), (5, 5), (6, 5), (7, 5), (8, 5)]),
                    ("climb", [(9, 5), (9, 4), (10, 4), (10, 3)]), ("flat", cells(10, 2, 10, 0)))
    far = lambda x, z: math.hypot(x - 12, z - 15)

    def pool(x, z):
        return 7 if (x, z) not in road and 1.5 < far(x, z) <= 3.6 else None

    def zone(x, z):
        d = far(x, z)
        if x >= 17 and z >= 8:                                                         # the open mouth of the bowl, east
            return 10 if x >= 19 and z >= 16 else 7
        if d < 5.2:
            return 7
        if d < 9.4:
            return 10
        if x >= 12 and z <= 5:                                                         # the chapel's shelf
            return 14
        if x <= 3 and z <= 4:
            return 21
        if x <= 6 and z <= 3:
            return 17
        return 13

    h, wet = rv_ground(s, H, road, zone, pool)
    h = H.h
    H.fixed.append(("c_vb_greatapple", 12, 15, h[(12, 15)], 0))
    H.block += [(x, z) for x in range(11, 14) for z in range(14, 17)]
    house(H, "c_church", 14, 2, 3)                                                    # the head of the bowl: chapel, then manor
    house(H, "c_house_tall", 18, 2, 3, 0, 2)
    for model, x, z, yaw in (("c_house_cot", 2, 2, 0), ("c_house_low", 6, 1, 0), ("c_house_shop", 1, 19, 1), ("c_house_cot", 19, 19, 3)):
        house(H, model, x, z, 3, yaw)
    stair(H, (11, 19), (10, 19), (9, 19), (8, 19))                                    # garden stairs: floor to terrace to rim
    stair(H, (6, 18), (5, 18), (4, 18), (3, 18))
    stair(H, (17, 8), (16, 8), (15, 8), (14, 8))
    flights = {(x, 19) for x in range(8, 12)} | {(x, 18) for x in range(3, 7)} | {(x, 8) for x in range(14, 18)}

    for c in list(road):
        H.skin.pop(c, None)
        if any(road.get(n, road[c]) != road[c] for n in ((c[0] + 1, c[1]), (c[0] - 1, c[1]), (c[0], c[1] + 1), (c[0], c[1] - 1))):
            H.skin[c] = Blocks.STONE                                                   # the flights are cut stone
    taken = set(road) | set(wet) | set(H.block) | flights
    for c in sorted(h):
        if c in road or c in wet:
            continue
        x, z = c
        level, d = h[c], far(x, z)
        H.skin[c] = Blocks.GRASS
        lip = any(h.get((x + a, z + b), level) <= level - 3 for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)))
        if lip:                                                                        # coping, with flowers spilling on it
            H.skin[c] = Blocks.STONE
            if c not in taken and M.hsh(name, "lip", x, z) % 5 == 0:
                H.ats.append((("c_flowers_a", "c_flowers_b", "c_fern")[M.hsh(name, "lk", x, z) % 3], x, z, level))
        elif c in taken:
            continue
        elif level == 10 and x < 17:                                                   # the terrace: plots in turn, a trodden path between
            turn = (math.atan2(z - 15, x - 12) + math.pi) / 0.55
            if turn % 1 < 0.22:
                H.skin[c] = Blocks.DRY
            elif int(turn) % 3 == 0:
                H.ats.append(("c_vb_beds", x, z, level))
            elif int(turn) % 3 == 1:
                H.ats.append(("c_lv_wheat", x, z, level))
            elif (x + z) % 3 == 0:
                H.props.append(("c_vb_fruittree", x, z, M.hsh(name, "ty", *c) % 4))
            else:
                pass
        elif level == 7 and 3.6 < d < 5.2:
            H.ats.append((("c_flowers_b", "c_flowers_a", "c_fern")[M.hsh(name, "ring", x, z) % 3], x, z, level))
        elif x in (0, 20) or z in (0, 20):                                             # the edge of the world is wooded
            if M.hsh(name, "edge", x, z) % 2:
                H.props.append((("c_tree_broad", "c_tree_young", "c_tree_tall", "c_tree_young")[M.hsh(name, "ek", x, z) % 4], x, z, M.hsh(name, "ey", x, z) % 4))
        elif level >= 13 and (x % 4, z % 3) == (1, 1):
            H.props.append(("c_vb_fruittree", x, z, M.hsh(name, "ty", *c) % 4))
        elif M.hsh(name, "tuft", x, z) % 5 == 0:
            H.ats.append((("c_flowers_a", "c_flowers_b", "c_fern", "c_fern")[M.hsh(name, "tk", x, z) % 4], x, z, level))

    for c in sorted(h):                                                                # moss and ivy down the garden walls
        for (dx, dz), yaw in (((0, -1), 0), ((-1, 0), 3), ((0, 1), 2), ((1, 0), 1)):
            n = (c[0] + dx, c[1] + dz)
            if c not in road and c not in flights and h.get(n, 0) - h[c] >= 3 and M.hsh(name, "moss", c[0], c[1], yaw) % 5 < 3:
                H.fixed.append(("c_wf_wallmoss", c[0], c[1], h[n], yaw))
    H.fixed += [("c_vb_lily", x, z, 7, (x + z) % 4) for (x, z) in sorted(wet) if M.hsh(name, "lily", x, z) % 4 == 0]
    H.reeds = sorted(c for c in grow(set(wet), 1) - set(wet) - set(road) if c in h and M.hsh(name, "rd", *c) % 2 == 0)
    for model, x, z, yaw in (("c_well", 18, 11, 0), ("c_cart", 19, 8, 1), ("c_f_sacks", 17, 15, 0), ("c_f_casks", 18, 16, 0),
                             ("c_stall_bread", 20, 13, 3), ("c_hives", 4, 19, 1), ("c_washing", 3, 5, 1), ("c_f_crates", 17, 7, 0),
                             ("c_woodstack", 1, 17, 0), ("c_f_table", 16, 12, 0), ("c_hives", 16, 5, 0)):
        if (x, z) not in H.block and (x, z) not in road:
            H.props = [p for p in H.props if (p[1], p[2]) != (x, z)] + [(model, x, z, yaw)]
    return rvs_blockout(H, (19, 13))


@plan("turn_stair", "ruined_hill", 1, "The Hollow Tower")
def hollow_tower(s, name):
    """One round tower, broken open: in at the foot from the east, up the inside of the wall, out through the high breach."""
    H = new_plan(7)
    H.fixed = []
    arc = lane([(round(10 + 6 * math.cos(math.radians(a))), round(10 + 6 * math.sin(math.radians(a)))) for a in range(0, 271, 15)], [0] * 18)
    arc = list(arc)
    road = {(x, 10): 7 for x in range(17, 21)}
    road.update({c: 7 + round(10 * i / (len(arc) - 1)) for i, c in enumerate(arc)})
    road.update({(10, z): 17 for z in range(0, 4)})
    polar = lambda x, z: (math.hypot(x - 10, z - 10), math.degrees(math.atan2(z - 10, x - 10)) % 360)
    def crown(a):                                                                    # one torn sweep: low south-east, tallest west-north-west
        pts = ((0, 14), (45, 11), (90, 13), (135, 22), (180, 28), (215, 31), (255, 31), (280, 22), (320, 20), (360, 14))
        for (a0, h0), (a1, h1) in zip(pts, pts[1:]):
            if a0 <= a <= a1:
                return 3 * round((h0 + (h1 - h0) * (a - a0) / (a1 - a0)) / 3) + 1

    def zone(x, z):
        d, a = polar(x, z)
        if 9 <= z <= 11 and x >= 17:
            return 7                                                                 # the doorway
        if z <= 3 and 9 <= x <= 11:
            return 17                                                                # the breach
        if 7.3 <= d <= 9.3:
            return crown(15 * (a // 15))
        if d < 7.3:
            if d > 4.6 and a <= 285:
                return road[min(arc, key=lambda c: (c[0] - x) ** 2 + (c[1] - z) ** 2)]       # the stair's own masonry
            return 10 if d <= 1.5 else 8 if d <= 2.6 else 7                          # the rubble heap
        if z <= 6:
            return 21 if x <= 4 else 17 if x <= 14 else 14
        return 13 if x <= 3 and z <= 14 else 10 if x <= 6 else 7

    h, floor = ground(s, road, zone, r=0, keep={(x, z) for x in range(W) for z in range(W)} - set(road))
    wall = {c for c in h if 7.3 <= polar(*c)[0] <= 9.3 and c not in road}
    mason = {c for c in h if polar(*c)[0] < 7.3 and h[c] > 8}
    finish(H, h, road, floor, {c: Blocks.STONE for c in wall | mason}, keep=set(h))
    for c in h:
        if c not in H.skin:
            H.skin[c] = Blocks.DRY if polar(*c)[0] < 7.3 else Blocks.GRASS
    arcades(H, h, {c for c in h if polar(*c)[0] < 7.3 and c not in road and 120 <= polar(*c)[1] <= 300})
    H.fixed += [("c_rh_conefall", 18, 18, h[(18, 18)], 0), ("c_rh_stump", 2, 18, h[(2, 18)], 0),
                ("c_rh_stump", 18, 3, h[(18, 3)], 2)]
    H.block += [(x, z) for x in (17, 18, 19) for z in (18,)] + [(2, 18), (18, 3)]
    for c in sorted(wall):
        for (dx, dz), yaw in (((0, 1), 0), ((0, -1), 2), ((1, 0), 3), ((-1, 0), 1)):
            n = (c[0] + dx, c[1] + dz)
            if n in h and h[c] - h[n] >= 6 and polar(*n)[0] > 9.3:                   # the tower's windows, and ivy between them
                if (c[0] + c[1]) % 2 == 0:
                    for lv in range(h[c] - 5, h[n], -7):
                        H.fixed.append(("c_lv_blind", n[0], n[1], lv, {(0, -1): 0, (-1, 0): 3, (0, 1): 2, (1, 0): 1}[(-dx, -dz)]))
                else:
                    H.fixed.append(("c_wf_wallmoss", n[0], n[1], h[n], (yaw + 2) % 4))
    # the great bell where it fell, and the camp of whoever came to strip the tower
    H.fixed.append(("c_rh_greatbell", 10, 11, h[(10, 11)], 0))
    H.block += [(x, z) for x in (9, 10, 11) for z in (10, 11, 12)]
    for model, x, z, yaw in (("c_brazier", 13, 9, 0), ("c_gq_tent", 13, 7, 0), ("c_f_crates", 12, 7, 0), ("c_f_casks", 14, 8, 1),
                             ("c_f_sacks", 14, 12, 0), ("c_cart", 13, 13, 1), ("c_woodstack", 7, 12, 1), ("c_woodstack", 8, 13, 0),
                             ("c_scree_a", 12, 8, 0), ("c_dam_rubble", 11, 7, 0), ("c_boulder_a", 8, 9, 0), ("c_scree_b", 7, 10, 1),
                             ("c_boulder_b", 11, 14, 0), ("c_grave", 3, 20, 0), ("c_grave", 4, 19, 0), ("c_scree_a", 17, 14, 1),
                             ("c_boulder_a", 14, 19, 0), ("c_dam_rubble", 3, 16, 1)):
        if (x, z) not in H.way and (x, z) not in H.block:
            H.props.append((model, x, z, yaw))
    taken = set(H.block) | H.way | {(p[1], p[2]) for p in H.props}
    inside = {c for c in h if polar(*c)[0] < 7.3}
    out = {c for c in h if polar(*c)[0] > 9.3 and c not in taken}
    for c in sorted(wall):                                                           # the hill takes the crown: turf, bushes, small pines
        r = M.hsh(name, "crown", *c) % 9
        if r < 3:
            H.skin[c] = Blocks.GRASS
        if r == 0 and h[c] >= 19:
            H.props.append((("cliff_pine", "c_tree_young")[M.hsh(name, "ct", *c) % 2], c[0], c[1], M.hsh(name, "cy", *c) % 4))
    for c in sorted(inside):                                                         # ivy down the inner face
        for dx, dz in ((0, 1), (0, -1), (1, 0), (-1, 0)):
            n = (c[0] + dx, c[1] + dz)
            if n in wall and c not in taken and h[n] - h[c] >= 5 and M.hsh(name, "ivy", *n) % 3 == 0:
                H.fixed.append(("c_wf_wallmoss", c[0], c[1], h[c], {(0, -1): 2, (-1, 0): 1, (0, 1): 0, (1, 0): 3}[(dx, dz)]))
                break
    grove(H, name, {c for c in out if h[c] >= 14}, 3, ("cliff_pine", "cliff_pine", "c_tree_young", "c_tree_broad"), "high")
    grove(H, name, {c for c in out if h[c] < 14}, 4, ("c_tree_young", "c_tree_young", "c_tree_broad", "c_tree_dead"), "low")
    tufts(H, name, {c for c in out | wall}, 3, "green", ("c_fern", "c_wf_ferns", "c_flowers_a", "c_flowers_b", "c_fern"))
    tufts(H, name, {c for c in inside if h[c] == 7}, 4, "court", ("c_fern", "c_flowers_a", "c_wf_ferns"))
    H.drape = True
    H.arena = (12, 9)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 40, 40, 9
    return H


@plan("turn_stair", "ruined_hill", 2, "The Split Abbey")
def split_abbey(s, name):
    """An abbey on a rock cracked in two: in by the low cloister, across the cleft on its fallen stones, up through the nave."""
    H = new_plan(7)
    H.fixed = []
    path = list(lane([(20, 10), (16, 10), (16, 16), (10, 16), (5, 16), (4, 12), (5, 8), (5, 6), (8, 3), (10, 2), (10, 0)], [0] * 10))
    west = [i for i, c in enumerate(path) if c[0] <= 8]
    i0, i1 = west[0], next(i for i, c in enumerate(path) if i > west[0] and c[1] <= 3)
    road = {c: 7 + round(10 * min(1.0, max(0.0, (i - i0) / (i1 - i0)))) for i, c in enumerate(path)}
    cleft = {z: ((9, 11) if z <= 13 else (10, 12)) for z in range(5, W)}
    rift = {(x, z) for z, (a, b) in cleft.items() for x in range(a, b + 1) if (x, z) not in road and not (15 <= z <= 17)}

    def zone(x, z):
        if (x, z) in rift:
            return 3
        near = min(road, key=lambda c: (abs(c[0] - x) + abs(c[1] - z), road[c]))
        d = max(abs(near[0] - x), abs(near[1] - z))
        if 9 <= z <= 11 and x >= 17:
            return 7
        if z <= 2 and 8 <= x <= 12:
            return 17
        if z in (3, 4) and 9 <= x <= 11:
            return 11
        if x <= 1:                                                                    # the nave's great west wall, torn
            return 22 if z <= 2 else 31 if z <= 7 else 25 if z <= 10 else 31 if z <= 13 else 22 if z <= 17 else 13
        if (z <= 1 and x <= 7) or (x == 2 and z <= 3) or (x == 3 and z == 2):        # the church's east end, a broken curve
            return 31 if x <= 3 else 25 if x <= 5 else 19
        if x <= 8 and z <= 4:
            return road[near]
        if d <= 1 and x <= 9:
            return road[near]
        if x <= 8:
            return 4 if z >= 19 else road[near]
        if z <= 2:
            return 19 if x >= 17 else 17
        if (z == 3 and 14 <= x <= 19) or (x == 19 and 3 <= z <= 8):                   # the cloister walk: an L of wall
            return 16 if x + z <= 24 else 13
        if x >= 19 and z >= 13:
            return 13
        return 4 if z >= 19 else 7

    h, floor = ground(s, road, zone, r=0, keep={(x, z) for x in range(W) for z in range(W)} - set(road))
    finish(H, h, road, floor, {}, keep=set(h))
    nave = {c for c in h if c[0] <= 8 and h[c] > road.get(c, 17) + 3}
    for c in h:
        H.skin[c] = Blocks.STONE if (c in nave or c in rift or h[c] >= 22) else Blocks.GRASS
    water_cells(H, h, rift, floor, "c_pc_water3")
    H.fixed.append(("c_rh_nave", 8, 4, h[(8, 4)], 0))                              # along the lip of the cleft
    H.block += [(8, z) for z in (4, 7, 10, 13)]
    arcades(H, h, {c for c in h if (c[0] in (2, 3) or (c[1] in (2, 3) and c[0] <= 7)) and c not in road} | {(x, z) for x in range(14, 19) for z in (4,)} | {(18, z) for z in range(4, 9)})
    H.fixed += [("c_rh_rib", 2, 5, h[(2, 5)], 1), ("c_rh_rib", 2, 13, h[(2, 13)], 1),
                ("c_rh_stump", 18, 17, h[(18, 17)], 0), ("c_rh_stump", 14, 6, h[(14, 6)], 2)]
    H.block += [(18, 17), (14, 6)]
    H.props += [("c_scree_a", 14, 14, 0), ("c_boulder_a", 18, 13, 0), ("c_dam_rubble", 7, 11, 0), ("c_scree_b", 6, 18, 1), ("c_boulder_b", 14, 19, 0)]
    H.fixed += [("c_lv_fall8", x, 5, 3, 0) for x in (9, 10, 11)]                     # off the head of the cleft
    for x, z, model, yaw in ([(x, z, "c_grave", 0) for x in (14, 16) for z in (5, 7)] + [(15, 18, "c_grave", 0), (17, 19, "c_grave", 1),
                             (14, 18, "c_grave", 0), (16, 6, "c_tree_dead", 0), (18, 14, "c_tree_dead", 1), (17, 8, "c_brazier", 0),
                             (18, 8, "c_brazier", 0), (13, 18, "c_cart", 1), (6, 19, "c_scree_a", 0), (7, 9, "c_scree_b", 0),
                             (13, 6, "c_dam_rubble", 1), (17, 18, "c_boulder_a", 0)]):
        if (x, z) not in H.way and (x, z) not in H.block:
            H.props.append((model, x, z, yaw))
    taken = set(H.block) | H.way | {(p[1], p[2]) for p in H.props}
    land = {c for c in h if c not in rift and c not in taken}
    arena = {(x, z) for x in range(13, 19) for z in range(10, 16)} | {(x, z) for x in range(7, 14) for z in range(0, 4)} | {(x, z) for x in range(17, 21) for z in range(8, 13)}
    for c in sorted({c for c in land if h[c] >= 19}):                                # the hill takes the crown
        r = M.hsh(name, "crown", *c) % 7
        if r < 3:
            H.skin[c] = Blocks.GRASS
        if r == 0:
            H.props.append((("cliff_pine", "c_tree_young")[M.hsh(name, "ct", *c) % 2], c[0], c[1], M.hsh(name, "cy", *c) % 4))
    for c in sorted(h):                                                              # ivy down the tall faces
        for dx, dz in ((0, 1), (0, -1), (1, 0), (-1, 0)):
            n = (c[0] + dx, c[1] + dz)
            if n in h and c not in taken and c not in rift and h[n] - h[c] >= 5 and M.hsh(name, "ivy", *n) % 2 == 0:
                H.fixed.append(("c_wf_wallmoss", c[0], c[1], h[c], {(0, -1): 2, (-1, 0): 1, (0, 1): 0, (1, 0): 3}[(dx, dz)]))
                break
    grove(H, name, {c for c in land if h[c] < 19 and c not in arena and not 6 <= c[0] <= 14}, 11, ("c_tree_young", "c_tree_young", "cliff_pine"), "low")
    tufts(H, name, {c for c in h if c not in rift}, 3, "green", ("c_fern", "c_wf_ferns", "c_flowers_a", "c_flowers_b", "c_fern"))
    for c in sorted(rift):
        if M.hsh(name, "rock", *c) % 9 == 0 and c[1] > 6:
            H.fixed.append(("c_boulder_a", c[0], c[1], h[c], M.hsh(name, "ry", *c) % 4))
    H.drape = True
    H.arena = (16, 13)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 40, 40, 9
    return H


@plan("turn_stair", "ruined_hill", 3, "The Great Stair")
def great_stair(s, name):
    """A palace stair up the hill in two broad flights that double back, vaults under the upper one, its arcade fallen along the top."""
    H = new_plan(7)
    H.fixed = []
    path = list(lane([(20, 10), (17, 10), (17, 15), (4, 15), (4, 7), (13, 7), (13, 3), (10, 3), (10, 0)], [0] * 9))
    at = path.index
    low0, low1, up0, up1 = at((8, 15)), at((4, 10)), at((6, 7)), at((13, 4))
    def level(i):
        if i <= low0:
            return 5
        if i < low1:
            return 5 + round(9 * (i - low0) / (low1 - low0))
        if i <= up0:
            return 14
        return 14 + round(8 * min(1.0, (i - up0) / (up1 - up0)))
    road = {c: level(i) for i, c in enumerate(path)}

    def zone(x, z):
        near = min(road, key=lambda c: (abs(c[0] - x) + abs(c[1] - z), road[c]))
        d = max(abs(near[0] - x), abs(near[1] - z))
        if d <= 1:                                                                    # the flights, three broad
            return road[near]
        if z >= 19:
            return 3
        if z >= 17:
            return 5
        if z <= 1:                                                                    # the palace's last wall, torn
            if 8 <= x <= 12:
                return 22
            return (31 if 3 <= x <= 7 else 27) if x < 8 else (31 if 13 <= x <= 16 else 26)
        if x <= 1:
            return 26 if z <= 5 else 18 if z <= 10 else 9
        if x >= 19:
            return 26 if z <= 5 else 18 if z <= 7 else 5
        if z <= 6:                                                                    # the top terrace
            return 22
        if x >= 16:
            return 22 if z <= 8 else 5
        if z <= 13:                                                                   # the landing over the vaults
            return 14
        return 5

    h, floor = ground(s, road, zone, r=0, keep={(x, z) for x in range(W) for z in range(W)} - set(road))
    finish(H, h, road, floor, {}, keep=set(h))
    for c in h:
        H.skin[c] = Blocks.STONE if (c in road or h[c] >= 26) else Blocks.GRASS
    # blind arches on every tall face, looked at from the low side: the vaults under the landing and the flights
    arcades(H, h, set(h))
    H.fixed.append(("c_rh_nave", 12, 5, h[(12, 5)], 1))                              # the arcade still standing on top
    H.block += [(x, 5) for x in (12, 9, 6, 3)]
    for x, z in ((3, 17), (18, 17), (15, 9)):
        H.fixed.append(("c_rh_stump", x, z, h[(x, z)], M.hsh(name, "st", x, z) % 4))
        H.block.append((x, z))
    H.props += [("c_scree_a", 16, 8, 0), ("c_boulder_a", 17, 7, 1), ("c_dam_rubble", 8, 18, 0), ("c_scree_b", 2, 13, 0), ("c_boulder_b", 14, 19, 0)]
    # the flights are paved, with a broken balustrade wherever they stand over a drop
    near = {(c[0] + dx, c[1] + dz) for c in road for dx in (-1, 0, 1) for dz in (-1, 0, 1)}
    flight = {c for c in near if c in h and any(abs(c[0] - w[0]) <= 1 and abs(c[1] - w[1]) <= 1 and h[c] == road[w] for w in road)}
    for c in flight:
        H.skin[c] = Blocks.STONE
    rail = {c for c in flight - set(road) if 2 < c[1] < 19 and c[0] < 18
            and any(h[c] - h.get((c[0] + dx, c[1] + dz), h[c]) >= 3 for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1)))}
    for c in sorted(rail):
        if M.hsh(name, "rail", *c) % 5:
            H.cubes.append((c[0], h[c] + 1, c[1], Blocks.STONE))
            H.block.append(c)
    for model, x, z, yaw in (("c_brazier", 8, 17, 0), ("c_brazier", 13, 17, 0), ("c_tree_dead", 16, 5, 0), ("c_tree_dead", 3, 4, 1),
                             ("c_scree_a", 12, 10, 0), ("c_dam_rubble", 7, 11, 1), ("c_boulder_a", 2, 19, 0), ("c_scree_b", 18, 19, 0),
                             ("c_grave", 7, 19, 0), ("c_scree_a", 16, 18, 1)):
        if (x, z) not in H.way and (x, z) not in H.block:
            H.props.append((model, x, z, yaw))
    taken = set(H.block) | H.way | {(q[1], q[2]) for q in H.props}
    land = {c for c in h if c not in taken and c not in flight}
    exits = {(x, z) for x in range(7, 14) for z in range(0, 4)} | {(x, z) for x in range(17, 21) for z in range(8, 13)}
    for c in sorted({c for c in land if h[c] >= 26}):                                # the hill takes the crown
        r = M.hsh(name, "crown", *c) % 7
        if r < 3:
            H.skin[c] = Blocks.GRASS
        if r == 0:
            H.props.append((("cliff_pine", "c_tree_young")[M.hsh(name, "ct", *c) % 2], c[0], c[1], M.hsh(name, "cy", *c) % 4))
    for c in sorted(h):                                                              # ivy down the tall faces
        for dx, dz in ((0, 1), (0, -1), (1, 0), (-1, 0)):
            n = (c[0] + dx, c[1] + dz)
            if n in h and c not in taken and h[n] - h[c] >= 5 and M.hsh(name, "ivy", *n) % 3 == 0:
                H.fixed.append(("c_wf_wallmoss", c[0], c[1], h[c], {(0, -1): 2, (-1, 0): 1, (0, 1): 0, (1, 0): 3}[(dx, dz)]))
                break
    grove(H, name, {c for c in land if h[c] < 26 and c not in exits and c[1] != 18 and not (5 <= c[0] <= 15 and 5 <= c[1] <= 13)}, 11, ("c_tree_young", "c_tree_young", "cliff_pine", "c_tree_broad"), "low")
    tufts(H, name, {c for c in h if c not in flight and c not in rail}, 3, "green", ("c_fern", "c_wf_ferns", "c_flowers_a", "c_flowers_b", "c_fern"))
    H.drape = True
    H.arena = (10, 18)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 40, 40, 9
    return H


@plan("turn_stair", "lavender_grove", 1, "The Twin Hills")
def twin_hills(s, name):
    """Two hills terraced for lavender face each other, a watch post on each; the pickers' stair winds up the valley between them."""
    H = new_plan(7)
    H.fixed = []
    path = list(lane([(20, 10), (16, 11), (13, 14), (11, 17), (8, 16), (9, 12), (11, 10), (11, 7), (9, 5), (10, 2), (10, 0)], [0] * 10))
    road = {c: 7 + round(10 * min(1.0, i / (len(path) - 3))) for i, c in enumerate(path)}

    def hill(x, z, cx, cz, rings, tops):
        d = math.hypot(x - cx, z - cz)
        return next((t for r, t in zip(rings, tops) if d < r), 0)

    def zone(x, z):
        near = min(road, key=lambda c: (abs(c[0] - x) + abs(c[1] - z), road[c]))
        if max(abs(near[0] - x), abs(near[1] - z)) <= 1:                              # the stair, three broad
            return road[near]
        base = 3 if z >= 20 else 5 if z >= 18 else max(7, min(road[near], 17))
        return max(base, hill(x, z, 2, 4, (3.2, 5.2, 7.2, 9.2, 11.2), (23, 20, 17, 14, 11)),
                   hill(x, z, 19, 2, (3.2, 5.0, 6.8, 8.6, 10.4), (25, 22, 19, 16, 13)))

    h, floor = ground(s, road, zone, r=0, keep={(x, z) for x in range(W) for z in range(W)} - set(road))
    finish(H, h, road, floor, {}, keep=set(h))
    lip = {c for c in h if c not in road and any(h[c] - h.get((c[0] + dx, c[1] + dz), h[c]) >= 2 for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1)))}
    for c in h:
        H.skin[c] = Blocks.STONE if c in lip and 0 < c[0] < 20 and 0 < c[1] < 20 else Blocks.DRY if c in road else Blocks.GRASS
    for c in h:                                                                       # tall outer faces in stone, not dirt
        if (c[0] in (0, 20) or c[1] in (0, 20)) and h[c] >= 4:
            H.skin[c] = Blocks.STONE
    posts = set()
    for cx, cz in ((2, 3), (18, 2)):                                                  # a watch tower on each hill
        H.fixed.append(("c_lv_watchtower", cx, cz, h[(cx, cz)], 0))
        posts |= {(x, z) for x in range(cx - 1, cx + 2) for z in range(cz - 1, cz + 2)}
    H.block += sorted(posts)
    mouth = {(x, z) for x in range(7, 14) for z in range(0, 4)}
    for model, x, z, yaw in (("c_cart", 6, 19, 1), ("c_f_sacks", 8, 19, 0), ("c_f_rack", 3, 19, 0), ("c_f_rack", 17, 19, 0), ("c_hives", 16, 17, 0),
                             ("c_hives", 4, 9, 0), ("c_lv_sheaf", 13, 19, 0), ("c_lv_sheaf", 14, 18, 1), ("c_well", 15, 14, 0), ("c_f_casks", 17, 14, 0),
                             ("c_f_crates", 5, 3, 0), ("c_woodstack", 15, 2, 0), ("c_brazier", 8, 5, 0), ("c_brazier", 13, 5, 0),
                             ("c_boulder_a", 7, 13, 1), ("c_boulder_b", 15, 8, 0)):
        if (x, z) not in H.way and (x, z) not in H.block:
            H.props.append((model, x, z, yaw))
    taken = posts | {(q[1], q[2]) for q in H.props}
    lavender_slopes(H, name, set(), built=taken | lip, clear=mouth, aisle=lambda x, z: False)
    H.props = [p for p in H.props if p[0] != "cypress" or M.hsh(name, "thin", p[1], p[2]) % 3 == 0]   # the terraces read first
    for c in sorted(lip):                                                             # growth on the terrace walls
        if c not in H.block and c not in mouth and M.hsh(name, "lipg", *c) % 4 == 0:
            H.ats.append(("c_fern", c[0], c[1], h[c]))
    for c in sorted(h):                                                              # ivy down the tall faces
        for dx, dz in ((0, 1), (0, -1), (1, 0), (-1, 0)):
            n = (c[0] + dx, c[1] + dz)
            if n in h and c not in taken and c not in H.way and h[n] - h[c] >= 4 and M.hsh(name, "ivy", *n) % 4 == 0:
                H.fixed.append(("c_wf_wallmoss", c[0], c[1], h[c], {(0, -1): 2, (-1, 0): 1, (0, 1): 0, (1, 0): 3}[(dx, dz)]))
                break
    H.arena = (10, 18)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 40, 40, 9
    return H


@plan("turn_stair", "lavender_grove", 2, "The Perfumer's Tower")
def perfumers_tower(s, name):
    """The perfumer's great tower on its crag; the only way up winds round the outside of it."""
    H = new_plan(5)
    H.fixed = []
    path = list(lane([(20, 10), (16, 11), (14, 15), (10, 16), (6, 14), (4, 10), (6, 6), (10, 4), (10, 2), (10, 0)], [0] * 9))
    road = {c: 7 + round(10 * min(1.0, i / (len(path) - 3))) for i, c in enumerate(path)}
    tower = {(x, z) for x in range(W) for z in range(W) if math.hypot(x - 10, z - 10) <= 3.5}

    def zone(x, z):
        near = min(road, key=lambda c: (abs(c[0] - x) + abs(c[1] - z), road[c]))
        d, r = max(abs(near[0] - x), abs(near[1] - z)), math.hypot(x - 10, z - 10)
        if r <= 4.2 and d > 1 or (x, z) in tower:                                     # the knob the tower stands on
            return 19
        if d <= 1:                                                                    # the stair, three broad
            return road[near]
        if z >= 11 and x >= 11 and road[near] <= 10 and r > 4.2:                     # the yard by the way in, level with it
            return 7 if z <= 19 else 5
        if r <= 8.3 or (z <= 5 and 6 <= x <= 14):                                     # the crag
            return max(5, road[near] - 3 - (1 if r > 7 else 0))
        return 7 if z >= 12 else 5 if x >= 17 or x <= 2 else 7

    h, floor = ground(s, road, zone, r=0, keep={(x, z) for x in range(W) for z in range(W)} - set(road))
    finish(H, h, road, floor, {}, keep=set(h))
    near3 = {(c[0] + dx, c[1] + dz) for c in road for dx in (-1, 0, 1) for dz in (-1, 0, 1)}
    crag = {c for c in h if math.hypot(c[0] - 10, c[1] - 10) <= 8.3 or c in near3}
    for c in h:
        H.skin[c] = Blocks.STONE if (c in crag and not (c[0] >= 15 and c[1] >= 13)) or ((c[0] in (0, 20) or c[1] in (0, 20)) and h[c] >= 4) else Blocks.GRASS
    H.fixed.append(("c_lv_perfumer", 10, 10, 19, 0))
    H.block += sorted(tower)
    lavender_slopes(H, name, set(), built=(crag - {(x, z) for x in range(15, W) for z in range(13, W)}) | tower, aisle=lambda x, z: False)
    H.props = [p for p in H.props if p[0] != "cypress" or M.hsh(name, "thin", p[1], p[2]) % 3 == 0]
    for model, x, z, yaw in (("c_f_rack", 3, 19, 0), ("c_f_rack", 6, 19, 0), ("c_f_rack", 17, 19, 0), ("c_cart", 18, 15, 1),
                             ("c_f_casks", 16, 13, 0), ("c_f_sacks", 17, 13, 0), ("c_hives", 1, 17, 0), ("c_hives", 1, 14, 0),
                             ("c_well", 13, 19, 0), ("c_f_table", 9, 20, 0), ("c_woodstack", 19, 18, 0), ("c_lv_sheaf", 14, 19, 0),
                             ("c_brazier", 18, 8, 0), ("c_brazier", 8, 2, 0), ("c_brazier", 12, 2, 0), ("c_f_crates", 15, 19, 0)):
        if (x, z) not in H.way and (x, z) not in H.block:
            H.props = [q for q in H.props if (q[1], q[2]) != (x, z)]
            H.ats = [q for q in H.ats if (q[1], q[2]) != (x, z)]
            H.props.append((model, x, z, yaw))
    taken = set(H.block) | H.way | {(q[1], q[2]) for q in H.props}
    for c in sorted(crag - near3 - taken):                                           # life on the bare rock
        r = M.hsh(name, "crag", *c) % 12
        if r < 4:
            H.ats.append((("c_fern", "c_wf_ferns", "c_fern", "c_flowers_a")[r], c[0], c[1], h[c]))
        elif r == 4 and h[c] < 19:
            H.props.append((("cliff_pine", "cypress", "c_tree_young")[M.hsh(name, "ct", *c) % 3], c[0], c[1], 0))
        elif r == 5:
            H.props.append((("c_boulder_a", "c_boulder_b", "c_scree_a")[M.hsh(name, "cr", *c) % 3], c[0], c[1], M.hsh(name, "cy", *c) % 4))
    for c in sorted(h):                                                              # ivy down the tall faces
        for dx, dz in ((0, 1), (0, -1), (1, 0), (-1, 0)):
            n = (c[0] + dx, c[1] + dz)
            if n in h and c not in taken and h[n] - h[c] >= 4 and M.hsh(name, "ivy", *n) % 3 == 0:
                H.fixed.append(("c_wf_wallmoss", c[0], c[1], h[c], {(0, -1): 2, (-1, 0): 1, (0, 1): 0, (1, 0): 3}[(dx, dz)]))
                break
    H.arena = (17, 15)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 40, 40, 9
    return H


@plan("turn_stair", "lavender_grove", 3, "The Spring Cascade")
def spring_cascade(s, name):
    """A spring pours off the corner crag and falls pool to pool across the hill; the stair crosses it twice on flat slabs."""
    H = new_plan(5)
    H.fixed = []
    path = list(lane([(20, 10), (15, 10), (10, 15), (5, 15), (4, 11), (8, 8), (12, 8), (13, 4), (10, 2), (10, 0)], [0] * 9))
    road = {c: 7 + round(10 * min(1.0, i / (len(path) - 3))) for i, c in enumerate(path)}
    verge3 = {(c[0] + dx, c[1] + dz) for c in road for dx in (-1, 0, 1) for dz in (-1, 0, 1)}

    def near_line(x, z, a, b):
        ax, az, bx, bz = a[0], a[1], b[0] - a[0], b[1] - a[1]
        t = max(0.0, min(1.0, ((x - ax) * bx + (z - az) * bz) / (bx * bx + bz * bz)))
        return math.hypot(x - ax - t * bx, z - az - t * bz)

    course = [(2, 2), (6, 6), (9, 11), (13, 14), (17, 18), (17, 20)]
    stream = {(x, z) for x in range(W) for z in range(W) if (x, z) not in verge3 and (
        min(near_line(x, z, a, b) for a, b in zip(course, course[1:])) <= 2.1
        or math.hypot(x - 3, z - 3) <= 2.8 or math.hypot(x - 9, z - 10) <= 2.4 or math.hypot(x - 16, z - 18) <= 2.8)}

    band = lambda c: min(near_line(c[0], c[1], a, b) for a, b in zip(course, course[1:])) <= 2.1
    under = {c: 7 if sum(c) / 2 < 10 else 3 for c in verge3 if 6.5 <= sum(c) / 2 < 15 and band(c)}   # both crossings: water under
    deck = {c: road[c] for c in under if c in road}
    deck.update({c: deck[n] for c in sorted(under) if c not in deck                 # as roomy as the path: a tile wider each side
                 for n in [(c[0] - 1, c[1]), (c[0] + 1, c[1]), (c[0], c[1] - 1), (c[0], c[1] + 1)] if n in under and n in road})
    stream |= set(under)

    def pool(x, z):                                                                  # the water steps down as it goes south-east
        u = (x + z) / 2
        return 19 if u < 5 else 7 if u < 10 else 3

    def zone(x, z):
        if (x, z) in under:
            return under[(x, z)]
        near = min(road, key=lambda c: (abs(c[0] - x) + abs(c[1] - z), road[c]))
        if max(abs(near[0] - x), abs(near[1] - z)) <= 1:
            return road[near]
        if (x, z) in stream:
            return pool(x, z)
        if (z <= 0 and x <= 6) or (x <= 0 and z <= 7):                               # the crag the spring breaks from
            return 29
        if (z <= 3 and x <= 6) or (x <= 3 and z <= 7):
            return 27 if x + z <= 6 else 23
        base = max(5, road[near])
        return max(3, base - 4) if z >= 19 else base

    h, floor = ground(s, road, zone, r=0, keep=({(x, z) for x in range(W) for z in range(W)} - set(road)) | set(under))
    finish(H, h, road, floor, {}, keep=set(h))
    lip = {c for c in h if c not in road and any(h[c] - h.get((c[0] + dx, c[1] + dz), h[c]) >= 2 for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1)))}
    crag = {c for c in h if h[c] >= 23}
    for c in h:
        edge = (c[0] in (0, 20) or c[1] in (0, 20)) and h[c] >= 4
        H.skin[c] = Blocks.STONE if c in lip or c in crag or c in stream or edge else Blocks.DRY if c in verge3 else Blocks.GRASS
    for lv in (19, 7, 3):
        water_cells(H, h, {c for c in stream if h[c] == lv and c not in deck}, set(floor) - set(under), "c_pc_water%d" % lv)
    for x, z in sorted(stream - set(deck)):                                          # a sheet of water over every step, south and east
        for dx, dz, yaw in ((0, -1, 0), (-1, 0, 3)):
            up = (x + dx, z + dz)
            drop = h.get(up, 0) - h[(x, z)]
            if drop >= 3 and up not in deck and (up in stream or up in crag):
                H.fixed.append(("c_lv_fall%d" % (15 if drop >= 12 else 8 if drop >= 6 else 5 if drop >= 5 else 4), x, z, h[(x, z)], yaw))
    for c, lv in deck.items():                                                       # timber decks, the water beneath them
        H.cubes.append((c[0], lv, c[1], Blocks.WOOD))
        H.fixed.append(("c_pc_water%d" % under[c], c[0], c[1], 1, 0))
        H.fixed.append(("c_lv_deck", c[0], c[1], lv, 0))
        for dx, dz, yaw in ((0, -1, 0), (-1, 0, 3), (0, 1, 2), (1, 0, 1)):
            n = (c[0] + dx, c[1] + dz)
            if n not in deck and n not in road:
                H.fixed.append(("c_lv_rail", c[0], c[1], lv, yaw))
    for low in (7, 3):                                                              # each bridge stands on two stone piers
        order = [c for c in path if c in deck and under[c] == low]
        for c in (order[len(order) // 5], order[4 * len(order) // 5]):
            H.fixed.append(("c_lv_pier%d" % (deck[c] - low), c[0], c[1], low, 0))
    wet = [(w, n) for w in stream - set(path) for n in ((w[0] + 1, w[1]), (w[0] - 1, w[1]), (w[0], w[1] + 1), (w[0], w[1] - 1)) if n in road and h[w] >= road[n]]
    print("water at or above the road:", sorted(wet))
    H.way |= set(deck)                                                              # the whole deck is path: nothing planted on it
    H.walk = set(deck)
    print("deck", sorted(deck.items()))
    lavender_slopes(H, name, set(), built=stream | crag | lip, aisle=lambda x, z: False)
    H.ats = [p for p in H.ats if (p[1], p[2]) not in deck]                           # nothing sprouts from the planks
    around = ((0, -1, 0), (-1, 0, 3), (0, 1, 2), (1, 0, 1))
    for c in sorted(stream):                                                         # stone facing: no bare earth under the bridges
        for dx, dz, yaw in around:
            n = (c[0] + dx, c[1] + dz)
            if n in h and n not in deck and h[n] - h[c] >= 3:
                H.fixed.append(("c_lv_face%d" % (h[n] - h[c]), c[0], c[1], h[c], yaw))
    feet = sorted({(f[1], f[2]) for f in H.fixed if f[0].startswith("c_lv_fall")} - set(deck))
    H.ats += [("c_froth_rock", x, z, h[(x, z)]) for x, z in feet[::2]]               # white water where each fall lands
    H.ats += [("c_vb_lily", x, z, 3) for x, z in ((15, 17), (17, 18), (16, 19)) if (x, z) in stream and h[(x, z)] == 3]
    for c, lv in sorted(road.items()):                                               # a timber post either side of each bridge end
        if c in deck or not any((c[0] + dx, c[1] + dz) in deck for dx, dz, _ in around):
            continue
        for dx, dz, yaw in around:
            n = (c[0] + dx, c[1] + dz)
            if n not in road and n not in deck and h.get(n, 99) < lv:
                H.fixed.append(("c_lv_endpost", c[0], c[1], lv, yaw))
                break
    free = [c for c in sorted(h) if c not in verge3 and c not in stream and 5 <= h[c] <= 18 and 2 <= c[0] <= 18 and 2 <= c[1] <= 18
            and sum(h.get((c[0] + dx, c[1] + dz)) == h[c] for dx, dz, _ in around) >= 3]
    taken = {(q[1], q[2]) for q in H.props} | {(q[1], q[2]) for q in H.ats}
    spots = []
    for c in sorted(free, key=lambda c: M.hsh(name, "work", *c)):                    # the lavender harvest: hives and drying racks
        if c not in taken and all(abs(c[0] - d[0]) + abs(c[1] - d[1]) > 3 for d in spots):
            spots.append(c)
    H.props += [(("c_hives", "c_f_rack")[k % 2], c[0], c[1], 0) for k, c in enumerate(spots[:6])]
    H.block += spots[:6]
    print("faces", sum(f[0].startswith("c_lv_face") for f in H.fixed), "work", spots[:6])
    H.planks = set(deck)
    H.props = [p for p in H.props if p[0] != "cypress" or M.hsh(name, "thin", p[1], p[2]) % 3 == 0]
    H.arena = (15, 5)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 40, 40, 9
    return H


@plan("turn_bridge", "river_valley", 1, "The Great Isle")
def great_isle(s, name):
    """The river runs a ring about one great isle with a rock tower on its far side; the road comes over on two timber trestles,
    turns on the isle and leaves again."""
    H = new_plan(7)
    H.fixed = []
    road = lane([(20, 10), (10, 10), (10, 0)], [8, 8])

    def d(x, z, cx, cz):
        return math.hypot(x - cx, z - cz)

    def ring(x, z):
        wx, wz = rvs_warp(name, x, z, 0.6, 5)
        return 6.2 < d(wx, wz, 8, 12) <= 9.4 or d(x, z, 3, 5) <= 2.6                  # the pool under the north-west falls

    def zone(x, z):
        if d(x, z, 8, 12) <= 7:                                                        # the isle, its rock tower in the south-west
            t = d(x, z, 6, 15)
            return 26 if t <= 1.8 else 20 if t <= 2.8 else 14 if t <= 3.8 else 8
        if x <= 5 and z <= 3:
            return 24 if x <= 3 else 18
        if x >= 16 and z <= 4:
            return 22 if x >= 18 and z <= 2 else 15
        if x <= 2 and z >= 15:
            return 14
        if x + z >= 33:
            return 14 if x + z >= 36 else 11
        return 8

    h, wet = rv_ground(s, H, road, zone, lambda x, z: 3 if ring(x, z) and (x, z) not in road else None)
    deck = {c: H.h[c] for c in grow(set(road), 1) if c in H.h and ring(*c)}
    around = ((0, -1, 0), (-1, 0, 3), (0, 1, 2), (1, 0, 1))
    for c, lv in deck.items():                                                        # timber decks with the river under them
        H.h[c] = 3
        H.skin[c] = Blocks.STONE
        H.cubes.append((c[0], lv, c[1], Blocks.WOOD))
        H.fixed.append(("c_pc_water3", c[0], c[1], 1, 0))
        H.fixed.append(("c_lv_deck", c[0], c[1], lv, 0))
        if (c[0] + c[1]) % 2 == 0:
            H.fixed.append(("c_rv_trestle5", c[0], c[1], 3, 0))
        for dx, dz, yaw in around:
            n = (c[0] + dx, c[1] + dz)
            if n not in deck and n not in road:
                H.fixed.append(("c_lv_rail", c[0], c[1], lv, yaw))
    for x, z in sorted(wet):                                                          # the falls off the crag into the pool
        for dx, dz, yaw in ((0, -1, 0), (-1, 0, 3)):
            drop = H.h.get((x + dx, z + dz), 0) - 3
            if drop >= 12:
                H.fixed.append(("c_lv_fall15", x, z, 3, yaw))
    H.way |= set(deck)
    H.walk = set(deck)
    H.planks = set(deck)
    print("deck", len(deck), sorted(deck))
    tufts(H, name, {c for c in H.h if c not in wet and c not in H.way}, 4, "green", ("c_fern", "c_wf_ferns", "c_flowers_a"))
    ladder(H, (6, 11), (6, 12))                                                      # up the rock to the beacon
    ladder(H, (5, 12), (5, 13))
    ladder(H, (6, 13), (6, 14))
    H.fixed.append(("c_rv_beacon", 6, 15, 26, 0))                                     # the river watch's fire on the tower
    H.block.append((6, 15))
    for x, z, r in ((9, 20, 1), (16, 13, 0), (1, 11, 0)):                              # boats drawn up in the ring
        if (x, z) in wet:
            H.fixed.append(("c_boat", x, z, 4, r))
    feet = sorted({(f[1], f[2]) for f in H.fixed if f[0] == "c_lv_fall15"})
    H.ats += [("c_froth_rock", x, z, 3) for x, z in feet]
    river = [c for c in sorted(wet) if c not in deck and c not in feet and all(abs(c[0] - d[0]) + abs(c[1] - d[1]) > 3 for d in deck)]
    for c in river:
        k = M.hsh(name, "river", *c) % 13
        if k == 0:
            H.fixed.append(("c_boulder_a", c[0], c[1], 3, M.hsh(name, "ry", *c) % 4))
        elif k == 1 and (c[0] < 8 and c[1] < 10):
            H.ats.append(("c_vb_lily", c[0], c[1], 3))
    for c, lv in sorted(road.items()):                                                # a timber post either side of each bridge end
        if c in deck or not any((c[0] + dx, c[1] + dz) in deck for dx, dz, _ in around):
            continue
        for dx, dz, yaw in around:
            n = (c[0] + dx, c[1] + dz)
            if n not in deck and n not in H.way:
                H.fixed.append(("c_lv_endpost", c[0], c[1], lv, yaw))
                break
    near_road = grow(set(road), 1)
    flat = lambda c: all(H.h.get((c[0] + dx, c[1] + dz)) == H.h[c] for dx, dz, _ in around)
    camp = [c for c in sorted(H.h) if d(c[0], c[1], 8, 12) <= 5.5 and H.h[c] == 8 and c not in near_road and c not in wet and flat(c)
            and d(c[0], c[1], 6, 15) > 4.5]
    camp.sort(key=lambda c: abs(c[0] - 6) + abs(c[1] - 9))                             # the fishers' camp, in the isle's north-west
    spots = []
    for c in camp:
        if all(abs(c[0] - o[0]) + abs(c[1] - o[1]) > 1 for o in spots):
            spots.append(c)
    for model, c in zip(("c_brazier", "c_f_rack", "c_f_sacks", "c_woodstack", "c_f_crates", "c_f_casks"), spots):
        H.props.append((model, c[0], c[1], 0))
        H.block.append(c)
    for c in ((12, 16), (3, 11), (12, 12), (2, 2), (19, 1), (17, 3), (2, 17), (18, 19), (5, 1)):   # willows on the isle, pines on the crags
        if c in H.h and c not in H.way and c not in wet and c not in H.block:
            H.props.append(("c_tree_willow" if H.h[c] == 8 else "cliff_pine", c[0], c[1], M.hsh(name, "ty", *c) % 4))
    H.reeds = [c for c in sorted(H.h) if H.h[c] == 8 and c not in H.way and c not in H.block and any((c[0] + dx, c[1] + dz) in wet for dx, dz, _ in around)
               and M.hsh(name, "reed", *c) % 3 == 0]
    for c in sorted(H.h):                                                             # moss down the crags
        for dx, dz, yaw in around:
            n = (c[0] + dx, c[1] + dz)
            if H.h.get(n, 0) - H.h[c] >= 8 and c not in wet and c not in deck and M.hsh(name, "moss", c[0], c[1], yaw) % 3 == 0:
                H.fixed.append(("c_wf_wallmoss", c[0], c[1], H.h[n], yaw))
    print("camp", spots[:6], "boats", sum(f[0] == "c_boat" for f in H.fixed))
    H.arena = (8, 10)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 23, 30, 12
    return H


@plan("turn_bridge", "river_valley", 2, "The Long Span")
def long_span(s, name):
    """A deep gorge splits the valley. The road comes round its head, down the west rim, and crosses on one sagging rope bridge
    hung between two timber gates, with the river far below."""
    H = new_plan(7)
    H.fixed = []
    road = lane([(20, 10), (16, 10), (14, 10), (9, 10), (7, 10), (4, 10), (4, 2), (10, 2), (10, 0)], [14, 13, 12, 13, 14, 14, 14, 14])

    def gorge(x, z):
        wx = rvs_warp(name, x, z, 0.8, 5)[0] if abs(z - 10) > 2 else x
        return z >= 6 and 7 + (z > 14) <= wx <= 16

    def head(x, z):
        return 4 <= z <= 5 and 8 <= x <= 15

    ribs = {(10, 6): 13, (13, 6): 12}                                                  # rock splitting the falls into streams
    ledges = {(7, 7): 9, (7, 13): 6, (7, 14): 9, (16, 7): 8, (16, 13): 9, (16, 14): 6, (16, 17): 5, (8, 17): 8, (8, 18): 5, (16, 20): 7}
    ledges.update(ribs)

    def zone(x, z):
        if (x, z) in ledges:
            return ledges[(x, z)]
        if x <= 2 and z <= 2:
            return 24
        if x >= 17 and z <= 4:
            return 28 if x >= 19 and z <= 2 else 21
        if x <= 1 and z >= 16:
            return 22 if z >= 18 else 18
        if x >= 19 and z >= 17:
            return 20
        if x <= 1 and 5 <= z <= 8:
            return 18
        if x >= 18 and z >= 14:
            return 16
        return 14

    def water(x, z):
        if (x, z) in road or (x, z) in ledges:
            return None
        return 3 if gorge(x, z) else 11 if head(x, z) else None

    h, wet = rv_ground(s, H, road, zone, water)
    around = ((0, -1, 0), (-1, 0, 3), (0, 1, 2), (1, 0, 1))
    deck = {c: H.h[c] for c in grow(set(road), 1) if c in H.h and gorge(*c)}
    for c in H.h:                                                                      # bare rock down the gorge
        if c not in deck and any(gorge(c[0] + dx, c[1] + dz) or head(c[0] + dx, c[1] + dz) for dx, dz, _ in around):
            H.skin[c] = Blocks.STONE
    for c, lv in deck.items():                                                         # planks over open air
        H.h[c] = 3
        H.skin[c] = Blocks.STONE
        H.cubes.append((c[0], lv, c[1], Blocks.WOOD))
        H.fixed.append(("c_pc_water3", c[0], c[1], 1, 0))
        H.fixed.append(("c_lv_deck", c[0], c[1], lv, 0))
        for dx, dz, yaw in around:
            n = (c[0] + dx, c[1] + dz)
            if dz and n not in deck and n not in road:
                H.fixed.append(("c_lv_rail", c[0], c[1], lv, yaw))
    for x, z in sorted(wet):                                                           # the spring under the road, falling into the gorge
        if z == 6 and head(x, 5) and (x, z) not in deck and x not in (10, 13):
            H.fixed.append(("c_lv_fall8", x, z, 3, 0))
            H.ats.append(("c_froth_rock", x, z, 3))
    H.fixed.append(("c_rv_ropes", 11, 10, 14, 0))
    for x in (6, 17):                                                                  # a gate at each end
        H.fixed.append(("c_rv_gate", x, 10, 14, 0))
        H.block += [(x, 8), (x, 12)]
    H.way |= set(deck)
    H.walk = set(deck)
    H.planks = set(deck)
    print("deck", len(deck), "falls", sum(f[0] == "c_lv_fall8" for f in H.fixed))
    tufts(H, name, {c for c in H.h if c not in wet and c not in H.way and c not in H.block and c not in ledges}, 3, "green", ("c_fern", "c_wf_ferns", "c_flowers_a"))
    feet = {(f[1], f[2]) for f in H.fixed if f[0] == "c_lv_fall8"}
    for x, z, r in ((9, 17, 0), (13, 19, 1), (11, 15, 0)):                             # the ferry boats that the bridge put out of work
        if (x, z) in wet:
            H.fixed.append(("c_boat", x, z, 4, r))
    for c in sorted(wet):
        if wet[c] == 3 and c not in deck and c not in feet and c[1] != 10 and M.hsh(name, "river", *c) % 11 == 0 and c[1] not in (8, 9, 11, 12):
            H.fixed.append(("c_boulder_a", c[0], c[1], 3, M.hsh(name, "ry", *c) % 4))
    for c in sorted(H.h):                                                              # moss down the gorge walls
        for dx, dz, yaw in around:
            n = (c[0] + dx, c[1] + dz)
            if H.h.get(n, 0) - H.h[c] >= 4 and n not in deck and M.hsh(name, "moss", c[0], c[1], yaw) % 3 == 0:
                H.fixed.append(("c_wf_wallmoss", c[0], c[1], H.h[n], yaw))
    free = lambda c: c in H.h and c not in H.way and c not in wet and c not in H.block and c not in ledges
    flat = lambda c: all(H.h.get((c[0] + dx, c[1] + dz)) == H.h[c] for dx, dz, _ in around)
    camp = sorted((c for c in H.h if free(c) and flat(c) and H.h[c] == 14 and 1 <= c[0] <= 5 and 11 <= c[1] <= 16
                   and c not in grow(set(road), 1)), key=lambda c: abs(c[0] - 3) + abs(c[1] - 13))
    spots = []
    for c in camp:                                                                     # the toll keepers' camp at the west gate
        if all(abs(c[0] - o[0]) + abs(c[1] - o[1]) > 1 for o in spots):
            spots.append(c)
    for model, c in zip(("c_brazier", "c_cart", "c_f_casks", "c_woodstack", "c_f_crates", "c_f_sacks"), spots):
        H.props.append((model, c[0], c[1], 0))
        H.block.append(c)
    for x, z in ((4, 8), (4, 12), (19, 8), (19, 12)):                                  # posts where the road meets the gates
        if free((x, z)):
            H.fixed.append(("c_lv_endpost", x, z, H.h[(x, z)], 0))
    for c in ((1, 1), (2, 2), (19, 1), (17, 3), (20, 3), (0, 6), (1, 8), (0, 17), (1, 20), (19, 19), (20, 17), (18, 15), (13, 1), (15, 2),
              (2, 19), (4, 18), (18, 6), (20, 13)):
        if free(c):
            H.props.append(("c_tree_willow" if c in ((4, 18), (18, 6), (15, 2)) else "cliff_pine", c[0], c[1], M.hsh(name, "ty", *c) % 4))
    tufts(H, name, {c for c in ledges if c not in ribs}, 1, "ledge", ("c_fern", "c_wf_ferns"))
    print("camp", spots[:6])
    H.arena = (4, 10)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 23, 30, 12
    return H


@plan("turn_bridge", "river_valley", 3, "The River Hill")
def river_hill(s, name):
    """The river runs into a great rock hill on its west face and comes out on the south. The road walks over the top, turning
    above the water under the crag."""
    H = new_plan(7)
    H.fixed = []
    road = lane([(10, z) for z in range(11)] + [(x, 10) for x in range(11, 21)],
                [8, 8, 9, 10, 11, 12, 13, 14, 15, 16] + [15, 14, 13, 12, 11, 10, 9, 8, 8, 8])

    def d(x, z, cx, cz):
        return math.hypot(x - cx, z - cz)

    def channel(x, z):
        return (8 <= z <= 12 and x <= 12) or (8 <= x <= 12 and z >= 8)

    def bored(x, z):                                                                   # the channel inside the hill: flat mouth faces
        return channel(x, z) and x >= 4 and z <= 16

    def zone(x, z):
        t = d(x, z, 6, 5)                                                              # the crag on the hill's shoulder
        if t <= 2.8:
            return 30 if t <= 1.1 else 26 if t <= 1.9 else 22
        if bored(x, z):
            return 16
        r = d(x, z, 10, 10)
        if r <= 6.4:
            return 16 if r <= 5.2 else 13
        if r <= 7.7 and not channel(x, z) and not (x >= 13 and z <= 8):
            return 11
        if x >= 17 and z <= 3:
            return 24 if x >= 19 and z <= 1 else 17
        if x <= 2 and z >= 17:
            return 17
        if x >= 18 and z >= 17:
            return 13
        if x <= 2 and z <= 2:
            return 14
        return 8

    def water(x, z):
        return 3 if channel(x, z) and not bored(x, z) and (x, z) not in road else None

    h, wet = rv_ground(s, H, road, zone, water)
    around = ((0, -1, 0), (-1, 0, 3), (0, 1, 2), (1, 0, 1))
    tunnel = {c for c in H.h if bored(*c)}
    tops = {}
    for c in sorted(tunnel):                                                          # the rock bored out: water below, the hill above
        off = min(abs(c[1] - 10) if c[0] <= 12 and 8 <= c[1] <= 12 else 9, abs(c[0] - 10) if c[1] >= 8 and 8 <= c[0] <= 12 else 9)
        top = tops[c] = H.h[c]
        H.h[c] = 3
        H.skin[c] = Blocks.STONE
        H.fixed.append(("c_pc_water3", c[0], c[1], 1, 0))
        for layer in range(min(3 + {0: 9, 1: 8, 2: 6}[off] + 1, top), top):
            H.cubes.append((c[0], layer, c[1], Blocks.STONE))
        H.cubes.append((c[0], top, c[1], Blocks.STONE if c in grow(set(road), 1) or c[0] == 4 or c[1] == 16 else Blocks.GRASS))
    for c in H.h:
        if c not in tunnel and any((c[0] + dx, c[1] + dz) in wet or (c[0] + dx, c[1] + dz) in tunnel for dx, dz, _ in around):
            H.skin[c] = Blocks.STONE
    for c in H.h:                                                                      # turf on the hill, bare rock only at its faces
        if c not in tunnel and H.h[c] <= 16 and not any((c[0] + dx, c[1] + dz) in wet or (c[0] + dx, c[1] + dz) in tunnel for dx, dz, _ in around):
            H.skin.pop(c, None)
    for i in range(8, 13):                                                             # the dark inside each mouth
        H.fixed += [("c_rv_shade", i, 14, 1, 0), ("c_rv_shade", 6, i, 1, 3)]
    for c in sorted(wet):                                                             # moss down the jambs, rocks at their feet
        for dx, dz, yaw in around:
            n = (c[0] + dx, c[1] + dz)
            if n in tunnel and (abs(n[1] - 10) == 2 if dx else abs(n[0] - 10) == 2):
                H.fixed.append(("c_wf_wallmoss", c[0], c[1], tops[n], yaw))
                H.fixed.append(("c_boulder_a", c[0], c[1], 3, M.hsh(name, "ry", *c) % 4))
    H.walk = set(tunnel)
    H.way |= tunnel & set(road)
    print("tunnel", len(tunnel), "water", len(wet))
    tufts(H, name, {c for c in H.h if c not in wet and c not in H.way and c not in tunnel}, 3, "green", ("c_fern", "c_wf_ferns", "c_flowers_a"))
    for c in sorted(tunnel - set(road)):
        if M.hsh(name, "crown", *c) % 2 == 0:
            H.ats.append((("c_fern", "c_wf_ferns", "c_flowers_a")[M.hsh(name, "crownk", *c) % 3], c[0], c[1], tops[c]))
    for c in grow(set(road), 1):                                                       # a paved way over the hill
        if c in H.h and c not in tunnel and c not in wet and H.h[c] >= 9:
            H.skin[c] = Blocks.STONE
    for i in range(8, 13):                                                             # a rail along the top of each mouth
        H.fixed += [("c_lv_rail", i, 16, tops[(i, 16)], 2), ("c_lv_rail", 4, i, tops[(4, i)], 3)]
    feet = {(f[1], f[2]) for f in H.fixed if f[0] == "c_boulder_a"}
    for x, z, r in ((10, 19, 0), (2, 11, 1), (1, 9, 1)):                               # boats that work the underground river
        if (x, z) in wet:
            H.fixed.append(("c_boat", x, z, 4, r))
    free = lambda c: c in H.h and c not in H.way and c not in wet and c not in H.block and c not in tunnel
    flat = lambda c: all(H.h.get((c[0] + dx, c[1] + dz)) == H.h[c] for dx, dz, _ in around)
    camp = sorted((c for c in H.h if free(c) and flat(c) and H.h[c] == 8 and c[0] >= 14 and c[1] >= 13),
                  key=lambda c: abs(c[0] - 16) + abs(c[1] - 16))
    spots = []
    for c in camp:                                                                     # the boatmen's camp on the south-east bank
        if all(abs(c[0] - o[0]) + abs(c[1] - o[1]) > 1 for o in spots):
            spots.append(c)
    for model, c in zip(("c_brazier", "c_f_rack", "c_f_casks", "c_f_crates", "c_woodstack", "c_f_sacks"), spots):
        H.props.append((model, c[0], c[1], 0))
        H.block.append(c)
    for c in ((1, 1), (2, 2), (19, 1), (18, 2), (0, 18), (1, 20), (20, 19), (16, 13), (13, 16), (5, 14), (6, 15), (3, 5),
              (7, 14), (19, 6), (2, 4)):
        if free(c):
            H.props.append(("cliff_pine", c[0], c[1], M.hsh(name, "ty", *c) % 4))
    for c in ((13, 18), (6, 19), (2, 14), (3, 7), (13, 20)):                           # willows on the water
        if free(c):
            H.props.append(("c_tree_willow", c[0], c[1], M.hsh(name, "wy", *c) % 4))
    H.reeds = [c for c in sorted(H.h) if H.h[c] == 8 and free(c) and any((c[0] + dx, c[1] + dz) in wet for dx, dz, _ in around)
               and M.hsh(name, "reed", *c) % 2 == 0]
    for c in sorted(H.h):                                                              # moss down the rock
        for dx, dz, yaw in around:
            n = (c[0] + dx, c[1] + dz)
            if c not in tunnel and c not in wet and n not in tunnel and H.h.get(n, 0) - H.h[c] >= 8 and M.hsh(name, "moss", c[0], c[1], yaw) % 3 == 0:
                H.fixed.append(("c_wf_wallmoss", c[0], c[1], H.h[n], yaw))
    print("camp", spots[:6])
    H.arena = (14, 14)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 23, 30, 12
    return H


@plan("turn_stair", "cliff_terraces", 1, "The Open Shaft")
def open_shaft(s, name):
    """A great round shaft, its stair riding the top of the wall: in low from the north, three quarters of a turn round the hollow,
    out high to the east. What is left of the tall wall stands behind, on the north-east."""
    H = new_plan(7)
    H.fixed = []
    C = (10, 10)
    way = [(10, 0), (10, 1), (10, 2), (10, 3)]
    for k in range(1, 25):                                                             # north, west, south, east
        t = math.radians(-90 - 270 * k / 24)
        way.append((round(C[0] + 6.5 * math.cos(t)), round(C[1] + 6.5 * math.sin(t))))
    way += [(17, 10), (18, 10), (19, 10), (20, 10)]
    path = []
    for (ax, az), (bx, bz) in zip(way, way[1:]):                                       # one step at a time, never cornerwise
        x, z = ax, az
        while (x, z) != (bx, bz):
            if not path or path[-1] != (x, z):
                path.append((x, z))
            if abs(bx - x) >= abs(bz - z):
                x += 1 if bx > x else -1
            else:
                z += 1 if bz > z else -1
    path.append(way[-1])
    n = len(path)
    lv = [8 + round(10 * min(max((i - 2) / (n - 6), 0), 1)) for i in range(n)]
    road = lane(path, lv[:-1])
    ramp = {(x, z): h for z, h in ((6, 7), (7, 6), (8, 5)) for x in (9, 10, 11)}       # steps down into the hollow

    def d(x, z):
        return math.hypot(x - C[0], z - C[1])

    def zone(x, z):
        r = d(x, z)
        if (x, z) in ramp:
            return ramp[(x, z)]
        if r <= 5.6:
            return 4
        if r <= 7.6 and x >= 12 and z <= 8:                                            # the standing wall, broken along its top
            return 24 if 13 <= x <= 14 else 22 if x <= 15 else 20
        if x <= 3 and z >= 16:                                                          # quarried terraces in the corners
            return 13 if x <= 1 and z >= 18 else 10
        if x >= 18 and z >= 17:
            return 12 if x >= 19 and z >= 19 else 9
        if x <= 2 and z <= 3:
            return 11 if x + z <= 2 else 9
        return 6

    h, wet = rv_ground(s, H, road, zone, lambda x, z: 3 if d(x, z) <= 2.6 and z >= 9 else None)
    for c in H.h:
        if d(*c) <= 7.8 or c in H.way:
            H.skin[c] = Blocks.STONE
    print("steps", n, "rise", lv[0], lv[-1])
    tufts(H, name, {c for c in H.h if c not in wet and c not in H.way and d(*c) > 8}, 5, "green", ("c_fern", "c_wf_ferns", "c_flowers_a"))
    tufts(H, name, {c for c in H.h if c not in wet and c not in ramp and d(*c) <= 5.6}, 5, "floor", ("c_fern", "c_wf_ferns"))
    around = ((0, -1, 0), (-1, 0, 3), (0, 1, 2), (1, 0, 1))
    used = lambda c: c in H.way or c in wet or c in ramp or c in H.block
    for c in sorted(set(road)):                                                        # a rope rail where the stair runs along the drop
        for dx, dz, yaw in around:
            n2 = (c[0] + 2 * dx, c[1] + 2 * dz)
            n1 = (c[0] + dx, c[1] + dz)
            if n1 not in road and n2 in H.h and d(*n2) < d(*c) and H.h[c] - H.h[n2] >= 3 and n1 not in ramp:
                H.fixed.append(("c_wf_rope_rail", n1[0], n1[1], H.h[n1], {0: 2, 3: 1, 2: 0, 1: 3}[yaw]))
    for c in sorted(H.h):                                                              # windows and moss on the standing wall
        for dx, dz, yaw in ((0, 1, 2), (-1, 0, 3)):
            n2 = (c[0] - dx, c[1] - dz)                                                # c is the tall cell's neighbour on that side
            if n2 in H.h and H.h[n2] >= 20 and d(*n2) <= 7.8 and H.h[n2] - H.h[c] >= 8:
                if M.hsh(name, "win", c[0], c[1], yaw) % 2 == 0:
                    H.fixed.append(("c_rv_window", c[0], c[1], H.h[n2] - 6, (yaw + 2) % 4))
        for dx, dz, yaw in around:
            n1 = (c[0] + dx, c[1] + dz)
            if H.h.get(n1, 0) - H.h[c] >= 8 and c not in H.way and M.hsh(name, "moss", c[0], c[1], yaw) % 3 == 0:
                H.fixed.append(("c_wf_wallmoss", c[0], c[1], H.h[n1], yaw))
    H.fixed.append(("c_rv_beacon", 13, 5, H.h[(13, 5)], 0))                            # the watch fire on what is left of the tower
    for model, x, z in (("c_q_blocks", 2, 9), ("c_cart", 1, 11), ("c_woodstack", 2, 13), ("c_brazier", 15, 17), ("c_f_crates", 16, 18),
                        ("c_f_casks", 14, 19), ("c_q_blocks", 6, 19), ("c_f_sacks", 17, 2), ("c_q_blocks", 10, 10)):
        c = (x, z)
        if c in H.h and not used(c):
            H.props.append((model, x, z, M.hsh(name, "py", *c) % 4))
            H.block.append(c)
    for c in ((1, 1), (19, 2), (20, 5), (0, 6), (1, 17), (3, 19), (19, 19), (20, 16), (4, 2), (16, 1), (11, 20), (0, 20), (9, 12), (12, 13)):
        if c in H.h and not used(c):
            H.props.append(("cliff_pine", c[0], c[1], M.hsh(name, "ty", *c) % 4))
    H.reeds = [c for c in sorted(H.h) if H.h[c] == 4 and not used(c) and any((c[0] + dx, c[1] + dz) in wet for dx, dz, _ in around)
               and M.hsh(name, "reed", *c) % 2 == 0]
    print("rails", sum(f[0] == "c_wf_rope_rail" for f in H.fixed), "windows", sum(f[0] == "c_rv_window" for f in H.fixed))
    H.arena = (10, 12)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 40, 30, 20
    return H


@plan("turn_stair", "cliff_terraces", 2, "The Split Canyon")
def split_canyon(s, name):
    """A canyon runs corner to corner and swallows a lone rock mesa. The road crosses one plank bridge to the mesa, turns under
    its crag, and crosses a second to climb out high to the east."""
    H = new_plan(7)
    H.fixed = []
    steps = [(10, z) for z in range(11)] + [(x, 10) for x in range(11, 21)]             # both bridges sag in the middle
    road = lane(steps, [10, 10, 10, 10, 10, 9, 9, 10, 11, 12] + [12, 12, 12, 11, 11, 12, 13, 14, 14, 14])
    M0 = (10, 10)
    stacks = {(5, 9): 8, (5, 10): 7, (4, 10): 5, (8, 15): 6, (13, 14): 10, (14, 14): 7, (14, 15): 4, (3, 1): 7, (18, 17): 9, (17, 18): 5}

    def d(x, z):
        return math.hypot(x - M0[0], z - M0[1])

    def span(x, z):                                                                     # the two bridges' own ground
        return (abs(x - 10) <= 1 and 4 <= z <= 7) or (abs(z - 10) <= 1 and 13 <= x <= 16)

    def canyon(x, z):
        if span(x, z):
            return True
        if (abs(x - 10) <= 1 and z in (2, 3, 8, 9)) or (abs(z - 10) <= 1 and x in (11, 12, 17, 18)):
            return False
        wx, wz = rvs_warp(name, x, z, 1.5, 4)                                           # ragged walls, never ruled lines
        return d(x, z) > 3.0 and (d(wx, wz) <= 6.6 or abs(wx - wz) <= 2.2 or abs(wx - wz - 4) <= 2.2 and x >= 13)

    def zone(x, z):
        if (x, z) in stacks:
            return stacks[(x, z)]
        wx, wz = rvs_warp(name, x, z, 1.4, 5)
        if d(x, z) <= 3.6:                                                              # the mesa and the crag on its shoulder
            if x <= 9 and z >= 11:
                return 24 if x <= 8 and z >= 12 else 20 if x <= 8 else 17
            return 12
        if z > x:                                                                       # south-west: broken ledges falling away
            r = d(wx, wz)
            return 9 if r <= 9 else 7 if r <= 12 else 5
        if x >= 18 and z <= 2:
            return 27 if x >= 19 and z <= 1 else 21
        if x >= 16 and z <= 4 and wx - wz > 13:
            return 17
        if x <= 2 and z <= 1:
            return 16
        return min(max(10 + round(wz) - 4, 10), 14)                                     # north-east: uneven terraces up to the road

    h, wet = rv_ground(s, H, road, zone, lambda x, z: 1 if canyon(x, z) and (x, z) not in road and (x, z) not in stacks else None)
    around = ((0, -1, 0), (-1, 0, 3), (0, 1, 2), (1, 0, 1))
    deck = {c: H.h[c] for c in grow(set(road), 1) if c in H.h and canyon(*c)}
    for c in H.h:
        if c not in deck and (d(*c) <= 2.9 or any(canyon(c[0] + dx, c[1] + dz) for dx, dz, _ in around)):
            H.skin[c] = Blocks.STONE
    for c in H.h:                                                                      # broken rock at every drop, no bare earth bands
        if c not in H.way and c not in wet and any(H.h[c] - H.h.get((c[0] + i, c[1] + j), H.h[c]) >= 2 for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))):
            H.skin[c] = Blocks.STONE
    for c, lv in deck.items():                                                         # planks over open air
        H.h[c] = 1
        H.skin[c] = Blocks.STONE
        H.cubes.append((c[0], lv, c[1], Blocks.WOOD))
        H.fixed.append(("c_pc_water1", c[0], c[1], 1, 0))
        along_x = c[0] >= 12
        H.fixed.append((("c_rv_planks_a", "c_rv_planks_b")[M.hsh(name, "plank", *c) % 2], c[0], c[1], lv, 1 if along_x else 0))
    H.fixed += [("c_rv_sag_z", 10, 5, 10, 0), ("c_rv_sag_x", 14, 10, 12, 0)]
    for c in sorted(wet):
        if c not in deck and M.hsh(name, "river", *c) % (3 if any(H.h.get((c[0] + i, c[1] + j), 0) > 3 and (c[0] + i, c[1] + j) not in wet for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))) else 14) == 0:
            H.fixed.append(("c_boulder_a", c[0], c[1], 1, M.hsh(name, "ry", *c) % 4))
    for c in ((5, 9), (13, 14), (8, 13)):
        H.props.append(("cliff_pine", c[0], c[1], 1))
    for c in sorted(H.h):                                                              # moss down the walls
        for dx, dz, yaw in around:
            m = (c[0] + dx, c[1] + dz)
            if H.h.get(m, 0) - H.h[c] >= 8 and m not in deck and M.hsh(name, "moss", c[0], c[1], yaw) % 4 == 0:
                H.fixed.append(("c_wf_wallmoss", c[0], c[1], H.h[m], yaw))
    H.way |= set(deck)
    H.walk = set(deck)
    H.planks = set(deck)
    print("deck", len(deck), "water", len(wet))
    tufts(H, name, {c for c in H.h if c not in wet and c not in H.way and c not in stacks}, 3, "green", ("c_fern", "c_wf_ferns", "c_flowers_a"))
    for c in sorted(H.h):                                                              # trees in loose clumps on the banks
        if c not in wet and c not in H.way and c not in stacks and c not in H.block and c not in deck and d(*c) > 3.6 \
                and all(abs(c[0] - w[0]) + abs(c[1] - w[1]) > 1 for w in H.way) and _vn(name, "wood", c[0], c[1], 3, 3) > 0.62 \
                and M.hsh(name, "tree", *c) % 3 == 0 and c not in {(pp[1], pp[2]) for pp in H.props}:
            H.props.append((("cliff_pine", "cliff_pine", "c_tree_young", "c_tree_broad")[M.hsh(name, "tk", *c) % 4], c[0], c[1], M.hsh(name, "ty", *c) % 4))
    H.arena = (15, 5)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 30, 30, 14
    return H


@plan("turn_stair", "cliff_terraces", 3, "The Ramp Mine")
def ramp_mine(s, name):
    """A tall banded hill worked for ore. The road skirts its west foot, climbs a long timber ramp across the south face and leaves
    high to the east. The mine mouth gapes above the ramp; the miners' cabin, shed and tents sit in the yard below."""
    H = new_plan(7)
    H.fixed = []
    pts = [(10, 0), (10, 1), (9, 1), (8, 1), (7, 2), (6, 2), (5, 3), (4, 4), (3, 4), (3, 5), (2, 5), (2, 6), (1, 7), (1, 8),       # swings wide: the cabin's yard lies inside it
           (1, 9), (1, 10), (1, 11), (1, 12), (1, 13), (2, 14), (3, 15), (4, 16)]
    ramp = [(x, 16) for x in range(5, 16)]
    top = [(16, 15), (16, 14), (17, 13), (17, 12), (17, 11), (17, 10), (18, 10), (20, 10)]
    road = lane(pts + ramp + top, [8] * len(pts) + [8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18] + [18] * (len(top) - 1))

    def adit(x, z):                                                                    # the cutting the high mouth stands in
        return 10 <= x <= 12 and 8 <= z <= 13

    def west(x, z):                                                                     # the low mouth in the west face
        return 6 <= x <= 8 and 8 <= z <= 10

    def r(x, z):
        wx, wz = rvs_warp(name, x, z, 0.5, 5)
        return math.hypot(wx - 11, wz - 8.5)

    def zone(x, z):                                                                     # three broad tiers, open ground round them
        if z >= 18:
            return 6
        if adit(x, z):
            return 19
        if west(x, z):
            return 8
        if 8 <= x <= 14 and 5 <= z <= 10:
            return 23 if x <= 9 and z <= 7 else 27 if x <= 9 else 24 if x >= 13 and z <= 7 else 28 if x >= 13 else 30
        if r(x, z) <= 4.2:
            return 22
        if r(x, z) <= 5.9 and x >= 6:
            return 15
        if x >= 14 and z >= 6:
            return 16
        return 8

    h, wet = rv_ground(s, H, road, zone, lambda x, z: None)
    hill = {c for c in H.h if c not in H.way and c[1] < 18 and H.h[c] >= 15}
    for c in H.h:
        if c in hill or west(*c):
            H.skin[c] = Blocks.STONE
    for c in hill:                                                                      # turf along the lower ledges
        if H.h[c] in (15, 16, 22) and not adit(*c) and _vn(name, "turf", c[0], c[1], 4, 2) > 0.34:
            H.skin[c] = Blocks.GRASS
    for c in H.h:                                                                       # trodden earth: yard, benches
        if c not in H.way and (adit(*c) or west(*c) or c[1] >= 18 and _vn(name, "dirt", c[0], c[1], 3, 2) > 0.4):
            H.skin[c] = Blocks.ROAD
    planks = {c for c in grow(set(ramp), 1) if c in H.h and 5 <= c[0] <= 15 and 15 <= c[1] <= 17}
    for c in planks:
        H.skin[c] = Blocks.WOOD
    foot = max(z for x, z in planks)
    for x in range(5, 16):                                                              # the ramp's rail and the trestles under it
        lv = H.h.get((x, foot), 0)
        if not lv:
            continue
        H.fixed.append(("c_lv_rail", x, foot, lv, 2))
        for k in range(6, lv - 4, 5):                                                  # a timber ramp: posts under every tile
            H.fixed.append(("c_rv_trestle5", x, foot + 1, k, 0))
        H.fixed.append(("c_mn_beam", x, foot + 1, lv, 0))
    for x in (10, 11, 12):                                                             # rock over the high mouth, black behind it
        for z in (8, 9, 10):
            H.cubes += [(x, lv, z, Blocks.STONE) for lv in range(26, 30)]
        H.fixed.append(("c_rv_shade", x, 10, 17, 0))
    for z in (8, 9, 10):                                                               # and over the low one
        for x in (7, 8):
            H.cubes += [(x, lv, z, Blocks.STONE) for lv in range(12, 15)]
    H.fixed += [("c_fq_adit", 11, 13, 19, 0), ("c_fq_adit", 6, 9, 8, 1)]
    H.fixed += [("c_gq_rail", 11, 14, H.h[(11, 14)], 1), ("c_gq_cart", 11, 13, 19, 1),
                ("c_gq_rail", 4, 9, H.h[(4, 9)], 0), ("c_gq_cart", 5, 9, H.h[(5, 9)], 0), ("c_mw_hut", 4, 12, H.h[(4, 12)], 1),
                ("c_woodstack", 5, 14, H.h[(5, 14)], 0), ("c_f_crates", 4, 7, H.h[(4, 7)], 0),
                ("c_rh_crane", 19, 14, H.h[(19, 14)], 0), ("c_fq_winch", 18, 7, H.h[(18, 7)], 0)]
    H.fixed += [("c_gq_tent", 15, 2, H.h[(15, 2)], 0), ("c_woodstack", 19, 3, H.h[(19, 3)], 1), ("c_fq_shed", 10, 19, 6, 0),
                ("c_gq_tent", 4, 19, 6, 0), ("c_gq_tent", 16, 19, 6, 1), ("c_f_crates", 7, 20, 6, 0), ("c_woodstack", 14, 20, 6, 1),
                ("c_gq_cart", 7, 19, 6, 0), ("c_gq_rail", 6, 19, 6, 0), ("c_brazier", 2, 18, 6, 0)]
    around = ((0, -1, 0), (-1, 0, 3), (0, 1, 2), (1, 0, 1))
    for c in sorted(H.h):                                                              # broken rock on every tall face
        for dx, dz, yaw in around:
            n = (c[0] + dx, c[1] + dz)
            diff = H.h.get(n, 0) - H.h[c]
            if diff >= 3 and c not in planks and not (c[1] == foot + 1 and 5 <= c[0] <= 15) and not (adit(*c) or west(*c)):
                H.fixed.append(("c_mn_face%d" % min(diff, 22) if diff != 5 else "c_mn_face4", c[0], c[1], H.h[c], yaw))
    for x, z in ((9, 13), (13, 13), (5, 8), (5, 10), (17, 14), (3, 15)):               # lamps at the mouths and the ramp's ends
        if (x, z) in H.h:
            H.fixed.append(("c_mn_lamp", x, z, H.h[(x, z)], 0))
    H.fixed += [("c_mn_ore", x, z, H.h[(x, z)], (x + z) % 4) for x, z in ((4, 8), (8, 19), (12, 20), (13, 19), (9, 13), (16, 6))]
    print("faces", sum(f[0].startswith("c_mn_face") for f in H.fixed))
    built = {(x + i, z + j) for x, z in ((4, 12), (10, 19)) for i in (-1, 0, 1) for j in (-1, 0, 1)} | \
            {(4, 19), (16, 19), (19, 14), (18, 7), (5, 14), (15, 2), (4, 7)}
    H.block += sorted(built & set(H.h) - H.way)
    print("ramp", len(planks), "top", max(H.h.values()))
    H.planks = planks
    tufts(H, name, {c for c in H.h if c not in H.way and c not in built and not adit(*c) and not west(*c)}, 5, "green", ("c_fern", "c_boulder_a", "c_flowers_a"))
    H.arena = (17, 8)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 20, 31, 16
    return H


def t_dress(H, name, built, wet=(), every=6, glade=lambda x, z: False):
    """Forest floor round a junction: undergrowth, then tall and broad trees, thinned at the rim by keep_at_edge."""
    H.block += sorted(set(built) & set(H.h) - H.way)
    free = {c for c in H.h if c not in H.way and c not in built and c not in wet}
    tufts(H, name, free, 3, "green", ("c_wf_ferns", "c_fern", "c_flowers_a", "c_boulder_a"))
    taken = {(p[1], p[2]) for p in H.props}
    for c in sorted(free):
        if c not in taken and c not in H.block and not glade(*c) and all(abs(c[0] - w[0]) + abs(c[1] - w[1]) > 1 for w in H.way) and M.hsh(name, "tree", *c) % every == 0:
            H.props.append((("c_tree_tall", "c_tree_broad", "c_tree_tall", "c_tree_young", "cliff_pine")[M.hsh(name, "tk", *c) % 5], c[0], c[1], M.hsh(name, "ty", *c) % 4))
    H.arena = (10, 10)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "c_tree_tall", 40, 24, 10
    return H


def clear_of(x0, x1, z0, z1):
    return {(x, z) for x in range(x0, x1 + 1) for z in range(z0, z1 + 1)}


@plan("t", "deep_forest", 1, "The Great Tree")
def great_tree(s, name):
    """One ancient tree, hollowed into a home, holds the fork on its root mound; the road parts round its flank."""
    H = new_plan(7)
    H.fixed = []
    road = {**lane([(10, 0), (10, 2), (13, 5), (14, 8), (14, 13), (12, 16), (10, 18), (10, 20)], [8] * 7),
            **lane([(14, 10), (16, 10), (20, 10)], [8, 8])}
    T0 = (7, 9)

    def d(x, z):
        wx, wz = rvs_warp(name, x, z, 0.8, 4)
        return math.hypot(wx - T0[0], wz - T0[1])

    def pool(x, z):
        return (x, z) not in road and (x, z) in rows_of({13: (0, 1), 14: (0, 3), 15: (1, 6), 16: (3, 7), 17: (2, 6), 18: (0, 7), 19: (1, 4), 20: (3, 4)})

    def zone(x, z):
        if d(x, z) <= 4.2:
            return 11
        if d(x, z) <= 5.6:
            return 9
        if x <= 8 and z <= 4:                                                           # the back corners climb in broad stone steps
            return 27 if x <= 4 and z <= 2 else 21 if x <= 6 and z <= 3 else 16
        if x <= 2 and z <= 9:
            return 21 if z <= 6 else 14
        if x >= 17 and z <= 7:
            return 23 if x >= 17 and z <= 2 else 18 if z <= 4 else 13
        if x >= 16 and z >= 15:
            return 19 if x >= 19 and z >= 18 else 13
        if z >= 14 and x <= 8:
            return 5
        return 8

    h, wet = rv_ground(s, H, road, zone, lambda x, z: 3 if pool(x, z) else None)
    H.fixed += [("c_t_greattree", T0[0], T0[1], H.h[T0], 0)]
    H.fixed += [("c_brazier", 9, 13, H.h[(9, 13)], 0), ("c_woodstack", 3, 11, H.h[(3, 11)], 0), ("c_f_crates", 10, 11, H.h[(10, 11)], 0)]
    crown = [(m, x, z) for m, x, z in (("c_tree_broad", 1, 1), ("c_tree_broad", 19, 1), ("c_tree_broad", 19, 19), ("c_tree_tall", 5, 1),
                                       ("c_tree_young", 1, 7), ("cliff_pine", 17, 3)) if (x, z) not in H.way and (x, z) not in wet]
    H.fixed += [(m, x, z, H.h[(x, z)], (x + z) % 4) for m, x, z in crown]
    built = clear_of(5, 9, 7, 11) | clear_of(6, 8, 12, 13) | {(9, 13), (3, 11), (10, 11)} | {(x, z) for _, x, z in crown}
    H.fixed += [(m, x, z, 3, y) for m, x, z, y in (("c_boulder_big", 2, 16, 1), ("c_boulder_a", 5, 17, 0), ("c_boulder_b", 3, 19, 2),
                                                   ("c_stepstone", 6, 18, 0), ("c_stepstone", 1, 14, 1)) if (x, z) in wet]
    H = t_dress(H, name, built, wet, 6, lambda x, z: d(x, z) <= 6.5 or (2 <= x <= 12 and 10 <= z <= 17))
    bedding(H, name)
    return H


@plan("t", "deep_forest", 2, "The Falls Crag")
def falls_crag(s, name):
    """A spring high in a wooded cleft steps down four rock basins into a round pool; the road forks past its east bank."""
    H = new_plan(5)
    H.fixed = []
    road = {**lane([(10, 0), (11, 1), (13, 3), (13, 16), (12, 17), (10, 19), (10, 20)], [8] * 6),
            **lane([(13, 10), (16, 10), (20, 10)], [8, 8])}
    basins = ((19, 5, 7, 3, 4), (15, 4, 7, 5, 6), (11, 5, 8, 7, 8), (7, 4, 7, 9, 10))     # staggered, four levels apart

    def pool(x, z):
        if (x, z) in road:
            return None
        for lv, x0, x1, z0, z1 in basins:
            if x0 <= x <= x1 and z0 <= z <= z1:
                return lv
        return 3 if ((x - 6) / 4.6) ** 2 + ((z - 14) / 3.6) ** 2 <= 1 else None

    def zone(x, z):
        wx, wz = rvs_warp(name, x, z, 1.3, 5)
        if 1 <= x <= 11 and z <= 10:                                                    # the cleft's two banks, stepping down southward
            if z <= 2:
                return 29 if x <= 3 else 23 if x <= 8 else 26
            if x <= 6:
                return 27 if wz <= 4.5 else 21 if wz <= 6.5 else 17 if wz <= 8.5 else 12
            return 24 if wz <= 4.5 else 19 if wz <= 6.5 else 15 if wz <= 8.5 else 10
        if x == 0 and z <= 12:
            return 18 if z <= 6 else 13
        if x >= 17 and z <= 4:
            return 19 if x >= 19 and wz <= 2.5 else 13
        if x >= 17 and z >= 16:
            return 15 if x >= 19 and wz >= 18 else 11
        if x <= 2:
            return 13 if wz <= 13.5 else 8
        if pool(x - 1, z) or pool(x + 1, z) or pool(x, z - 1) or pool(x, z + 1):
            return 4
        return 8 if x >= 12 else 6 if z <= 13 else 5

    h, wet = rv_ground(s, H, road, zone, pool)
    h = H.h
    for lv, x0, x1, z0, z1 in basins:                                                  # each basin spills into the next
        foot = 3 if lv == 7 else lv - 4
        for x in range(x0, x1 + 1):
            if wet.get((x, z1)) == lv and wet.get((x, z1 + 1)) == foot:
                H.fixed.append(("c_lv_fall4", x, z1 + 1, foot, 0))
                if foot == 3:
                    H.ats.append(("c_froth_rock", x, z1 + 1, 3))
    for c in road:
        H.skin[c] = Blocks.STONE
    H.stone = set(road)
    H.fixed += [(m, x, z, 3, y) for m, x, z, y in (("c_boulder_big", 9, 15, 1), ("c_boulder_a", 3, 13, 0), ("c_boulder_b", 7, 17, 2),
                                                   ("c_stepstone", 6, 15, 0)) if wet.get((x, z)) == 3]
    crown = [c for c in (("c_tree_broad", 2, 4), ("c_tree_broad", 10, 4), ("c_tree_young", 3, 8), ("cliff_pine", 9, 1),
                         ("c_tree_young", 9, 8), ("c_tree_tall", 2, 1)) if (c[1], c[2]) not in wet and (c[1], c[2]) not in H.way]
    H.fixed += [(m, x, z, h[(x, z)], (x + z) % 4) for m, x, z in crown]
    H.block += [(x, z) for _, x, z in crown]
    rim = {c for c in grow(set(wet), 1) - set(wet) - H.way - set(H.block) if c in h and h[c] <= 12}
    H.ats += [(("c_wf_ferns", "c_boulder_a")[M.hsh(name, "rim", *c) % 2], c[0], c[1], h[c]) for c in sorted(rim) if M.hsh(name, "rimk", *c) % 3 == 0]
    clear = grow(set(wet), 1) | {(x, z) for x in range(3, 11) for z in range(11, W)}      # the steps and the pool stay open
    H = df_turn(H, name, (17, 14), wet, [("c_brazier", 15, 9, 0), ("c_brazier", 12, 19, 0)], [(2, 17), (18, 2), (19, 18)], clear)
    bedding(H, name)
    return H


@plan("t", "deep_forest", 3, "The Hunters' Camp")
def hunters_camp(s, name):
    """Hunters camp on a rock shelf under the wooded cliffs: a hide lodge, the spit, hides drying; steps climb to it from the fork."""
    H = new_plan(7)
    H.fixed = []
    road = {**lane([(10, 0), (11, 2), (13, 4), (13, 16), (12, 18), (10, 19), (10, 20)], [8] * 6),
            **lane([(13, 10), (16, 10), (20, 10)], [8, 8])}
    steps = {(11, 12): 9, (10, 12): 10, (9, 12): 11}
    steps.update({(x, 13): v for (x, _), v in list(steps.items())})
    stream = rows_of({16: (0, 1), 17: (0, 3), 18: (1, 6), 19: (3, 8), 20: (4, 8)})

    def shelf(x, z):
        wx, wz = rvs_warp(name, x, z, 0.9, 4)
        return 1 <= x <= 9 and 7 <= z <= 14 and not (wx > 8.6 and wz < 8.4) and not (wx < 2 and wz > 13.6)

    def zone(x, z):
        wx, wz = rvs_warp(name, x, z, 1.2, 5)
        if (x, z) in steps:
            return steps[(x, z)]
        if shelf(x, z):
            return 12
        if x <= 10 and z <= 6:                                                          # the cliffs behind the camp
            return 29 if x <= 4 and wz <= 2.5 else 22 if x <= 7 and wz <= 4.5 else 17
        if x == 0 and z <= 14:
            return 21 if z <= 8 else 16
        if x >= 17 and z <= 7:
            return 25 if x >= 19 and wz <= 2.5 else 19 if wz <= 4.5 else 13
        if x >= 16 and z >= 15:
            return 19 if x >= 19 and wz >= 18 else 13
        if (x, z) in stream or (x, z) in grow(stream, 1):
            return 4
        return 8 if x >= 10 or z <= 6 else 6

    h, wet = rv_ground(s, H, road, zone, lambda x, z: 3 if (x, z) in stream else None)
    camp = [("c_t_hidetent", 4, 9, 0), ("c_t_spit", 6, 13, 0), ("c_t_hides", 1, 12, 1), ("c_t_hides", 8, 8, 0), ("c_t_antlers", 8, 14, 0),
            ("c_f_rack", 7, 8, 0), ("c_woodstack", 2, 8, 1), ("c_f_crates", 8, 9, 0), ("c_f_sacks", 3, 13, 0), ("c_gq_tent", 9, 11, 1),
            ("c_brazier", 14, 9, 0), ("c_brazier", 2, 14, 0)]
    H.fixed += [(m, x, z, H.h[(x, z)], y) for m, x, z, y in camp]
    H.fixed += [(m, x, z, 3, y) for m, x, z, y in (("c_boulder_big", 2, 18, 1), ("c_boulder_a", 6, 19, 0), ("c_stepstone", 4, 18, 2)) if (x, z) in wet]
    crown = [(m, x, z) for m, x, z in (("c_tree_broad", 2, 2), ("c_tree_broad", 19, 1), ("c_tree_broad", 19, 19), ("c_tree_tall", 8, 3),
                                       ("c_tree_young", 6, 4), ("cliff_pine", 17, 4)) if (x, z) not in H.way and (x, z) not in wet]
    H.fixed += [(m, x, z, H.h[(x, z)], (x + z) % 4) for m, x, z in crown]
    built = {(x, z) for _, x, z, _ in camp} | {(x, z) for x in (2, 3, 4, 5, 6) for z in (7, 8, 9, 10, 11)} | {(x, z) for _, x, z in crown}
    H.way |= set(steps)                                                             # the climb to the camp stays clear
    for c in steps:
        H.skin[c] = Blocks.STONE
    H = t_dress(H, name, built, wet, 6, lambda x, z: 1 <= x <= 12 and 7 <= z <= 20)
    H.props = [p for p in H.props if not (p[0] in TREE_MODELS and 1 <= p[1] <= 12 and 7 <= p[2] <= 20)]   # the camp stays open
    H.tree_every = 10 ** 6
    bedding(H, name)
    return H


def cliff_dress(H, name, built, wet=(), every=9, glade=lambda x, z: False):
    """A junction in the cliffs: broken rock and vines on the tall faces, scrub and pines on the ledges, pines only."""
    bedding(H, name)
    for c in sorted(H.h):
        for (dx, dz), yaw in (((0, -1), 0), ((-1, 0), 3), ((0, 1), 2), ((1, 0), 1)):
            n = (c[0] + dx, c[1] + dz)
            if H.h.get(n, 0) - H.h[c] >= 8 and c not in H.way and M.hsh(name, "vine", c[0], c[1], yaw) % 5 == 0:
                H.fixed.append(("c_wf_wallmoss", c[0], c[1], H.h[n], yaw))
    H = t_dress(H, name, built, wet, every, glade)
    H.props = [("cliff_pine",) + tuple(p[1:]) if p[0] in TREE_MODELS else p for p in H.props]
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 30, 31, 12
    return H


@plan("t", "cliff_terraces", 1, "The Shepherds' Folds")
def shepherds_folds(s, name):
    """Three walled folds step up the mountain from the fork to a domed stone hut under the crags."""
    H = new_plan(7)
    H.fixed = []
    road = {**lane([(10, 0), (10, 5), (12, 8), (12, 14), (10, 17), (10, 20)], [8] * 5),
            **lane([(12, 10), (16, 10), (20, 10)], [8, 8])}

    def zone(x, z):
        if 2 <= x <= 8 and 1 <= z <= 6:                                                 # the top fold, the hut's
            return 19
        if 2 <= x <= 9 and 7 <= z <= 11:
            return 14
        if 2 <= x <= 10 and 12 <= z <= 16:
            return 10
        if z <= 0:
            return 29 if x <= 4 else 25 if x <= 8 else 14
        if x <= 1:
            return 27 if z <= 5 else 22 if z <= 10 else 16 if z <= 15 else 9
        if x >= 14 and z <= 7:
            return 29 if x >= 17 and z <= 3 else 23 if x >= 15 and z <= 5 else 15
        if x >= 17 and z >= 17:
            return 17 if x >= 19 and z >= 19 else 12
        if z >= 17 and x <= 8:
            return 4
        return 8

    h, wet = rv_ground(s, H, road, zone, lambda x, z: None)
    pens = {(x, z) for x in range(2, 11) for z in range(7, 16)}
    for c in pens:                                                                      # trodden ground inside the folds
        if c in H.h and _vn(name, "trod", c[0], c[1], 3, 2) > 0.45:
            H.skin[c] = Blocks.ROAD
    stair(H, (11, 14), (9, 14))
    stair(H, (5, 12), (5, 9), (4, 9))
    stair(H, (8, 9), (8, 4))
    steps = {(11, 14), (10, 14), (9, 14), (5, 12), (5, 11), (5, 10), (5, 9), (4, 9), (8, 9), (8, 8), (8, 7), (8, 6), (8, 5), (8, 4)}
    walls = [(x, 16, 0) for x in range(2, 11)] + [(10, z, 1) for z in (12, 13, 15)] + [(x, 11, 0) for x in range(2, 10) if x != 5] + \
            [(9, z, 1) for z in (7, 8, 9, 10)] + [(x, 6, 0) for x in range(2, 8)] + [(x, 18, 0) for x in range(14, 19)] + [(14, z, 1) for z in (14, 15, 16)]
    H.fixed += [("c_ct_wall", x, z, H.h[(x, z)], y) for x, z, y in walls if (x, z) not in steps and (x, z) not in H.way]
    things = [("c_ct_hut", 4, 3, 0), ("c_mw_hut", 18, 14, 1), ("c_ct_hay", 7, 10, 0), ("c_ct_hay", 3, 15, 0), ("c_ct_hay", 17, 16, 0),
              ("c_woodstack", 7, 2, 1), ("c_f_sacks", 6, 9, 0), ("c_cart", 15, 8, 1), ("c_brazier", 7, 5, 0), ("c_brazier", 14, 12, 0)]
    H.fixed += [(mo, x, z, H.h[(x, z)], y) for mo, x, z, y in things]
    built = {(x, z) for x, z, _ in walls} | {(x, z) for _, x, z, _ in things} | {(x, z) for x in (3, 4, 5) for z in (2, 3, 4)} | \
            {(x, z) for x in (17, 18, 19) for z in (13, 14, 15)} | steps
    H = cliff_dress(H, name, built - steps, wet, 8, lambda x, z: 2 <= x <= 10 and 2 <= z <= 16)
    H.props = [p for p in H.props if not ((p[1], p[2]) in pens and p[0] in ("c_wf_ferns", "c_fern", "c_flowers_a"))]
    return H


@plan("t", "cliff_terraces", 2, "The Eagle Roost")
def eagle_roost(s, name):
    """Needles of rock stand out of a gully beside the fork; the eagles have nested on the tallest."""
    H = new_plan(7)
    H.fixed = []
    road = {**lane([(10, 0), (10, 4), (13, 7), (13, 13), (10, 16), (10, 20)], [8] * 5),
            **lane([(13, 10), (16, 10), (20, 10)], [8, 8])}
    spires = ((4, 4, 31), (3, 13, 24), (8, 9, 17), (16, 3, 27), (8, 1, 21), (18, 18, 19))

    def zone(x, z):
        wx, wz = rvs_warp(name, x, z, 0.7, 4)
        best = 0
        for i, (cx, cz, top) in enumerate(spires):
            dx, dz = abs(x - cx), abs(z - cz)
            if max(dx, dz) <= 1:
                best = max(best, top if dx + dz <= 1 or i < 2 else top - 4)
            elif abs(wx - cx) + abs(wz - cz) <= 3.4:
                best = max(best, top - 11 if top >= 22 else top - 7)
        if best:
            return best
        if x <= 9 and (z >= 7 or x <= 7):
            return 4
        if x >= 17 and z <= 7:
            return 19 if x >= 19 else 13
        return 8

    h, wet = rv_ground(s, H, road, zone, lambda x, z: None)
    for c in H.h:
        if c not in H.way and H.h[c] >= 13:
            H.skin[c] = Blocks.STONE
    nests = [(4, 4), (3, 13), (16, 3)]
    H.fixed += [("c_ct_nest", x, z, H.h[(x, z)], (x + z) % 4) for x, z in nests]
    extra = [("c_tree_dead", 8, 9), ("cliff_pine", 8, 1), ("c_tree_dead", 18, 18), ("c_boulder_big", 6, 15), ("c_boulder_a", 2, 9), ("c_boulder_b", 7, 18)]
    H.fixed += [(mo, x, z, H.h[(x, z)], (x + z) % 4) for mo, x, z in extra if (x, z) not in H.way]
    H.fixed += [("c_brazier", 14, 8, H.h[(14, 8)], 0), ("c_brazier", 11, 17, H.h[(11, 17)], 0)]
    built = {(x + i, z + j) for x, z in nests for i in (-1, 0, 1) for j in (-1, 0, 1)} | {(x, z) for _, x, z in extra} | {(14, 8), (11, 17)}
    return cliff_dress(H, name, built, wet, 10, lambda x, z: x <= 9 and z >= 14)


@plan("t", "cliff_terraces", 3, "The Cliff Tombs")
def cliff_tombs(s, name):
    """A great rock stands alone beside the fork and an old people carved a tomb front into each of its four faces."""
    H = new_plan(7)
    H.fixed = []
    road = {**lane([(10, 0), (10, 2), (13, 5), (13, 15), (10, 18), (10, 20)], [8] * 5),
            **lane([(13, 10), (16, 10), (20, 10)], [8, 8])}
    rock = lambda x, z: 2 <= x <= 8 and 6 <= z <= 12

    def zone(x, z):
        if rock(x, z):
            return {(2, 6): 26, (3, 6): 27, (8, 12): 26, (8, 11): 27, (8, 6): 27, (2, 12): 27, (5, 8): 31, (4, 8): 31, (5, 9): 31, (6, 10): 30, (4, 9): 31, (7, 7): 30}.get((x, z), 29)
        if x <= 10 and 3 <= z <= 15:                                                    # the walk round the rock
            return 9
        if x <= 2 and (z <= 2 or z >= 16):                                              # the ground falls away at the west corners
            return 4
        if x >= 16 and z <= 5:                                                          # low crags to the east, under the rock's shoulder
            return 17 if x >= 19 and z <= 2 else 13
        if x >= 17 and z >= 15:
            return 15 if x >= 19 and z >= 18 else 11
        return 8

    h, wet = rv_ground(s, H, road, zone, lambda x, z: None)
    for c in H.h:
        if c not in H.way and (H.h[c] >= 13 or rock(*c) or H.h[c] == 9):
            H.skin[c] = Blocks.STONE
    fronts = ((5, 13, 0), (5, 5, 2), (1, 9, 1), (9, 9, 3))                              # one carved face for every turn of the view
    H.fixed += [("c_ct_tombfront", x, z, 9, yaw) for x, z, yaw in fronts]
    things = [("c_brazier", 2, 15, 0), ("c_brazier", 8, 15, 0), ("c_brazier", 11, 6, 0), ("c_brazier", 11, 12, 0), ("c_brazier", 2, 3, 0),
              ("c_brazier", 8, 3, 0), ("c_ct_coffin", 4, 17, 1), ("c_ct_coffin", 7, 17, 0), ("c_ct_coffin", 16, 13, 0),
              ("c_ct_coffin", 17, 8, 1), ("c_ct_coffin", 7, 1, 0), ("c_boulder_big", 1, 18, 1), ("c_boulder_a", 18, 13, 0)]
    H.fixed += [(mo, x, z, H.h[(x, z)], y) for mo, x, z, y in things]
    H.fixed += [("c_ct_tombdoor", 17, 6, H.h[(17, 6)], 0), ("c_ct_tombdoor", 18, 17, H.h[(18, 17)], 1)]
    H.fixed += [("cliff_pine", x, z, H.h[(x, z)], 0) for x, z in ((3, 7), (7, 11), (7, 7))]                     # scrub on the rock's head
    facing = {(x, 13) for x in range(2, 9)} | {(x, 5) for x in range(2, 9)} | {(1, z) for z in range(6, 13)} | {(9, z) for z in range(6, 13)}
    built = facing | {(x, z) for _, x, z, _ in things} | {(17, 6), (18, 17)} | {c for c in H.h if rock(*c)}
    H = cliff_dress(H, name, built, wet, 9, lambda x, z: x <= 12 and 2 <= z <= 18)
    ring = facing | {(x, z) for x in (1, 9) for z in (5, 13)}
    H.fixed = [f for f in H.fixed if not ((f[1], f[2]) in ring and f[0].startswith(("c_sm_ledge", "c_wf_wallmoss")))]  # smooth carved faces
    H.props = [p for p in H.props if not (p[0] in TREE_MODELS and p[1] <= 12 and 2 <= p[2] <= 18) and (p[1], p[2]) not in facing]
    H.tree_every = 10 ** 6
    return H


def rv_t(H, name, wet, props, built=()):
    """A river junction's dressing: the placed things, then the valley's planting thinned round the hero."""
    built = set(built)
    H.block += sorted(built & set(H.h) - H.way)
    H = rv_turn(H, name, (13, 10), wet, props, built)
    H.props = [p for p in H.props if not (p[0] in TREE_MODELS and (p[1], p[2]) in built)]
    H.reeds = [c for c in H.reeds if c not in built]
    H.tree_every = 10 ** 6
    return H


def rv_walls(H, wet):
    """Where ground drops into the water its face is stone, not soil."""
    for c in H.h:
        if c not in H.way and c not in wet and any(n in wet for n in ((c[0] + 1, c[1]), (c[0] - 1, c[1]), (c[0], c[1] + 1), (c[0], c[1] - 1))):
            H.skin[c] = Blocks.STONE


def inside(x, z, poly):
    hit = False
    for (ax, az), (bx, bz) in zip(poly, poly[1:] + poly[:1]):
        if (az > z) != (bz > z) and x < ax + (bx - ax) * (z - az) / (bz - az):
            hit = not hit
    return hit


def heights(*layers, base=11):
    """Terrain from polygons, later ones on top, sampled in 2x2 blocks so banks step in broad pieces."""
    def zone(x, z):
        out = base
        for level, poly in layers:
            if inside(x // 2 * 2 + 0.5, z // 2 * 2 + 0.5, poly):
                out = level
        return out
    return zone


def path(*runs, level=11):
    out = {}
    for pts in runs:
        out.update(lane(pts, [level] * (len(pts) - 1)))
    return out


def faces(cells, wet):
    """(x, z, yaw) for every side of `cells` that drops into the water; yaw turns a south-edge model to that side."""
    return [(x, z, yaw) for x, z in sorted(cells) for dx, dz, yaw in ((0, 1, 0), (-1, 0, 1), (0, -1, 2), (1, 0, 3)) if (x + dx, z + dz) in wet]


def deck_cells(H, floor):
    return {c for c in H.h if H.h[c] == floor}


# ------------------------------------------------------------------------------------------------- lavender grove junctions
# Ideas picked by the owner 2026-12-13 (burnt harvest, house in the wisteria, manor gate).
def lv_open(H):
    """The junctions keep their cypresses to the heights: the hero stays in sight."""
    H.props = [p for p in H.props if not (p[0] in TREE_MODELS and H.h.get((p[1], p[2]), 0) < 14)]
    H.tree_every = 10 ** 6
    return H


@plan("t", "lavender_grove", 1, "The Burnt Harvest")
def burnt_harvest(s, name):
    """A farmhouse beside the road burned down; its yard is scorched in a ragged ring, the rows beyond still stand."""
    H = new_plan(6)
    H.fixed = []
    road = path([(10, 0), (10, 4), (9, 7), (9, 13), (11, 16), (10, 18), (10, 20)], [(9, 10), (13, 10), (16, 9), (20, 10)], level=9)
    zone = heights((12, [(15, -2), (23, -2), (23, 8), (15, 6)]), (15, [(17, -2), (23, -2), (23, 6), (17, 3)]), (18, [(19, -2), (23, -2), (23, 3)]),
                   (12, [(14, 14), (23, 13), (23, 23), (14, 23)]), (15, [(17, 17), (23, 16), (23, 23), (17, 23)]),
                   (13, [(-2, -2), (6, -2), (5, 4), (-2, 6)]), (17, [(-2, -2), (3, -2), (-2, 3)]), (12, [(-2, 15), (4, 17), (4, 23), (-2, 23)]), base=9)
    h, floor = ground(s, road, zone)
    finish(H, h, road, floor, keep=set(h))
    hx, hz = 9, 12
    H.fixed.append(("c_bh_house", hx, hz, 9, 0))
    H.block += [(x, z) for x in (6, 7, 11, 12) for z in range(10, 15) if (x, z) not in road]
    for model, x, z, base in (("c_house_low", 17, 4, 3), ("c_house_cot", 17, 17, 3), ("c_house_cot", 3, 4, 3)):
        house(H, model, x, z, base)

    def heat(x, z):                                                                  # 0 at the house, 1 at the ragged rim
        return math.hypot((x - hx + 1) / 5.6, (z - hz) / 5.0) + (M.hsh(name, "rim", x, z) % 9 - 4) / 20
    burnt = {c for c in H.h if c not in H.way and heat(*c) < 1.15}
    yard = [(model, x, z) for model, x, z in (("c_bh_fence", 4, 10), ("c_bh_fence", 4, 12), ("c_bh_fence", 5, 15), ("c_bh_fence", 6, 16),
                ("c_bh_fence", 6, 8), ("c_bh_hay", 5, 13), ("c_bh_buckets", 12, 15), ("c_bh_buckets", 7, 8)) if (x, z) not in road]
    H = lv_dress(H, name, (10, 18), [("c_cart", 12, 9), ("c_well", 13, 7), ("c_f_casks", 13, 13), ("c_f_sacks", 13, 15), ("c_f_rack", 15, 13),
                  ("c_f_rack", 17, 13), ("c_hives", 18, 8), ("c_hives", 16, 6), ("c_trellis", 13, 3), ("c_f_crates", 12, 17),
                  ("c_f_rack", 3, 17), ("c_f_rack", 5, 19), ("c_hives", 2, 8)], {(x, z) for _, x, z in yard} | burnt)
    used = {(m[1], m[2]) for m in yard}
    H.ats = [a for a in H.ats if (a[1], a[2]) not in burnt | used]
    H.props = [p for p in H.props if not ((p[1], p[2]) in burnt and p[0] in TREE_MODELS)]
    for model, x, z in yard:
        H.fixed.append((model, x, z, H.h[(x, z)], 1 if x in (4, 6) and model == "c_bh_fence" else 0))
        H.block.append((x, z))
    for x, z in sorted(burnt):
        r = heat(x, z)
        kind = ("c_bh_ash_a", "c_bh_ash_b")[(x + z) % 2] if r < 0.75 else ("c_bh_ash_c", "c_bh_ash_d")[(x * 3 + z) % 2]
        H.ats.append((kind, x, z, H.h[(x, z)]))
        if r < 0.9:
            H.skin[(x, z)] = Blocks.STONE                                            # bare ground: no tufts through the ash
        if (x, z) in H.block or (x, z) in used or (x, z) in {(p[1], p[2]) for p in H.props}:
            continue
        roll = M.hsh(name, "burn", x, z) % 14
        if roll == 0:
            H.fixed.append((("c_bh_tree", "c_bh_tree_s")[M.hsh(name, "bt", x, z) % 2], x, z, H.h[(x, z)], M.hsh(name, "by", x, z) % 4))
            H.block.append((x, z))
        elif roll < 9:
            H.ats.append(("c_bh_stubble", x, z, H.h[(x, z)]))
    s.taken |= burnt                                                                 # no grass or pebbles strewn on the ash
    H.planks = burnt
    H.drape = False
    return lv_open(H)


@plan("t", "lavender_grove", 2, "The House in the Tree")
def wisteria_house(s, name):
    """An old tree grew up under a farmhouse and carried it off its footing; the road runs between the two boles."""
    H = new_plan(6)
    H.fixed = []
    road = path([(10, 0), (13, 2), (12, 5), (10, 7), (10, 13), (8, 16), (10, 18), (10, 20)], [(10, 13), (14, 13), (17, 10), (20, 10)], level=9)
    zone = heights((12, [(-2, -2), (9, -2), (6, 5), (-2, 9)]), (15, [(-2, -2), (6, -2), (-2, 6)]), (18, [(-2, -2), (3, -2), (-2, 3)]),
                   (12, [(15, -2), (23, -2), (23, 8), (16, 5)]), (15, [(18, -2), (23, -2), (23, 5)]),
                   (12, [(-2, 12), (5, 15), (5, 23), (-2, 23)]), (15, [(-2, 17), (2, 19), (2, 23), (-2, 23)]),
                   (12, [(15, 16), (23, 15), (23, 23), (14, 23)]), base=9)
    h, floor = ground(s, road, zone)
    finish(H, h, road, floor, keep=set(h))
    H.fixed += [("c_hw_tree", 10, 9, 9, 0), ("c_hw_footing", 15, 5, h[(15, 5)], 0)]
    H.block += [(x, z) for x in (7, 8, 12, 13) for z in (8, 9, 10) if (x, z) not in road]
    H.block += [(x, z) for x in range(14, 17) for z in range(4, 7)]
    for model, x, z in (("c_house_cot", 3, 16), ("c_house_low", 17, 18)):
        house(H, model, x, z, 3)
    H = lv_dress(H, name, (10, 18), [("c_hives", 5, 7), ("c_hives", 5, 9), ("c_hives", 4, 11), ("c_well", 13, 16), ("c_cart", 6, 13),
                  ("c_f_rack", 16, 14), ("c_f_rack", 18, 14), ("c_f_sacks", 7, 4), ("c_f_table", 14, 10), ("c_f_crates", 13, 11),
                  ("c_washing", 3, 6), ("c_boulder_a", 6, 17), ("c_well", 16, 8), ("c_f_casks", 16, 3),
                  ("c_f_sacks", 12, 4), ("c_boulder_b", 6, 5), ("c_trellis", 3, 9), ("c_hives", 6, 14), ("c_woodstack", 14, 17)], {(x, z) for x in range(4, 17) for z in range(7, 13)})
    return lv_open(H)


@plan("t", "lavender_grove", 3, "The Abandoned Manor")
def manor_gate(s, name):
    """The manor across the road stands empty: you come in under its broken gatehouse, and the court has gone to weed."""
    H = new_plan(6)
    H.fixed = []
    road = path([(10, 0), (10, 4), (9, 7), (10, 9), (10, 16), (11, 18), (10, 20)], [(10, 10), (14, 11), (17, 10), (20, 10)], level=11)
    court = {(x, z) for x in range(5, 16) for z in range(5, 14)}
    zone = heights((14, [(-2, -2), (8, -2), (5, 3), (-2, 8)]), (17, [(-2, -2), (4, -2), (-2, 4)]), (14, [(16, -2), (23, -2), (23, 7), (16, 4)]),
                   (8, [(-2, 15), (8, 16), (7, 23), (-2, 23)]), (8, [(13, 15), (23, 13), (23, 23), (13, 23)]), (5, [(-2, 18), (5, 23), (-2, 23)]),
                   (5, [(17, 18), (23, 16), (23, 23), (16, 23)]), base=11)
    h, floor = ground(s, road, lambda x, z: 11 if (x, z) in court else zone(x, z), keep=court)
    flags = {c for c in court if M.hsh(name, "flag", c[0] // 2, c[1]) % 7 < 6}              # the paving broken through by grass
    finish(H, h, road, floor, {c: Blocks.STONE for c in flags}, keep=set(h))
    H.fixed.append(("c_mr_gate", 10, 14, 11, 0))
    H.block += [(x, z) for x in (6, 7, 8, 12, 13, 14) for z in (13, 14, 15) if (x, z) not in road]
    for model, x, z, yaw in (("c_mr_house_a", 4, 9, 1), ("c_mr_house_b", 15, 6, 3), ("c_mr_house_a", 15, 15, 2), ("c_mr_house_b", 4, 15, 0),
                             ("c_mr_house_a", 4, 4, 0)):
        lv = H.h[(x, z)]
        for c in ((x + dx, z + dz) for dx in (-1, 0, 1) for dz in (-1, 0, 1)):
            if c in H.h and c not in H.way:
                H.h[c] = lv
                H.block.append(c)
        H.fixed.append((model, x, z, lv, yaw))
    walls = [(x, 4, 0) for x in (6, 7, 8, 11, 12, 13)] + [(4, z, 1) for z in (6, 7, 11, 12, 13)] + [(16, z, 1) for z in (8, 13)] \
            + [(x, 14, 0) for x in (5, 6, 14)]
    for x, z, yaw in walls:
        if (x, z) not in road and M.hsh(name, "gap", x, z) % 4:
            H.fixed.append((("c_mr_wall_a", "c_mr_wall_b")[M.hsh(name, "wk", x, z) % 2], x, z, H.h[(x, z)], yaw))
            H.block.append((x, z))
    spire = (7, 7)
    H.fixed.append(("c_mr_spire", spire[0], spire[1], 11, 0))
    H.block += [spire, (8, 7), (7, 8)]
    wild = [(m, x, z) for m, x, z in (("c_tree_dead", 13, 8), ("c_cart", 12, 5),
                ("c_tree_dead", 3, 19), ("c_tree_dead", 18, 3), ("c_well", 7, 10),
                ("c_f_casks", 13, 10), ("c_boulder_a", 8, 12), ("c_boulder_b", 8, 16), ("c_log", 14, 19)) if (x, z) not in road]
    H = lv_dress(H, name, (10, 18), wild, court, lambda x, z: x % 4 == 3 or M.hsh(name, "bare", x, z) % 3 == 0)
    H.ats = [a for a in H.ats if (a[1], a[2]) not in court and not (2 <= a[1] <= 18 and 2 <= a[2] <= 17)]   # open ground round it
    taken = set(H.block) | {(p[1], p[2]) for p in H.props}
    for x, z in sorted(court - H.way - taken):
        r = M.hsh(name, "weed", x, z) % 14
        if r < 4:
            H.ats.append((("c_mr_weeds_a", "c_mr_weeds_b")[r % 2], x, z, H.h[(x, z)]))
        elif r == 4:
            H.ats.append(("c_fern", x, z, H.h[(x, z)]))
    H.props = [p for p in H.props if not (p[0] in TREE_MODELS and p[0] != "c_tree_dead" and H.h.get((p[1], p[2]), 0) < 14)]
    H.tree_every = 10 ** 6
    return H


@plan("t", "river_valley", 1, "The Drowned Village")
def drowned_village(s, name):
    """A hillside that slid into the lake with its village: the road runs up the drowned church's nave."""
    H = new_plan(6)
    H.fixed = []
    road = path([(10, 0), (13, 3), (12, 6), (9, 9), (9, 13), (11, 16), (10, 18), (10, 20)], [(9, 9), (13, 9), (17, 11), (20, 10)], level=5)
    hill = heights((21, [(17, -2), (23, -2), (23, 5), (19, 3)]), (27, [(19, -2), (23, -2), (23, 3)]), (19, [(-2, -2), (5, -2), (-2, 3)]),
                   (15, [(-2, 19), (3, 23), (-2, 23)]), base=3)
    water = lambda x, z: 3 if hill(x, z) == 3 else None
    h, wet = rv_ground(s, H, road, hill, water, pool=lambda x, z: x <= 5 and 5 <= z <= 15)
    rv_walls(H, wet)
    nave = {c for c in H.h if H.h[c] == 5 and c[0] <= 12 and 6 <= c[1] <= 15}
    walls = faces(nave, wet)
    for i, (x, z, yaw) in enumerate(walls):
        H.fixed.append(("c_dn_wall" if i % 5 != 3 else "c_dn_wall_b", x, z, 5, yaw))
    H.fixed += [("c_dn_arch", 9, 8, 5, 0), ("c_dn_arch", 9, 13, 5, 0)]
    for x, z in nave - H.way:
        H.skin[(x, z)] = Blocks.STONE
    H.fixed += [("c_church", 6, 10, 4, 0), ("c_house_cot", 3, 4, 0, 1), ("c_house_shop", 2, 14, 0, 0), ("c_house_low", 5, 18, 0, 1),
                ("c_house_low", 16, 4, 0, 0), ("c_house_cot", 16, 15, 0, 1), ("c_house_shop", 14, 19, 0, 0), ("c_house_cot", 18, 13, 0, 0),
                ("c_dv_wall", 4, 7, 3, 1), ("c_dv_wall", 15, 7, 3, 0), ("c_dv_wall", 16, 7, 3, 0), ("c_dv_wall", 5, 15, 3, 0),
                ("c_dv_wall", 14, 16, 3, 1), ("c_dv_beam", 7, 3, 3, 0), ("c_dv_beam", 15, 13, 3, 1), ("c_dv_beam", 3, 9, 3, 1),
                ("c_boat", 14, 3, 2, 1), ("c_boat", 7, 16, 2, 0), ("c_boat", 17, 18, 2, 1)]
    built = {(x, z) for x, z, _ in walls}
    lift(H, h, wet)
    return rv_t(H, name, wet, [("c_brazier", 12, 2, 0), ("c_f_sacks", 14, 9, 0), ("c_f_crates", 9, 17, 0), ("c_woodstack", 13, 3, 1)], built)


@plan("t", "river_valley", 2, "The Wrecked Longship")
def wrecked_longship(s, name):
    """A longship came down the falls and rammed the far crag: her fore half hangs over the road, her stern lies drowned."""
    H = new_plan(6)
    H.fixed = []
    road = path([(10, 0), (10, 3), (9, 6), (10, 9), (10, 14), (11, 17), (10, 18), (10, 20)], [(10, 14), (13, 15), (16, 12), (20, 10)])

    def zone(x, z):
        if x >= 14 and 3 <= z <= 9:                                                   # the crag she rammed
            return 21 if x >= 17 and z <= 7 else 17 if x >= 15 and 4 <= z <= 8 else 14
        if x >= 17 and z <= 2:
            return 23
        if x <= 6 and z <= 2:
            return 19 if x <= 3 else 16
        if x >= 16 and z >= 16:
            return 14
        if x <= 2 and z >= 18:
            return 16
        return 3 if x <= 8 else 11

    water = lambda x, z: 3 if zone(x, z) == 3 else None
    h, wet = rv_ground(s, H, road, zone, water)
    rv_walls(H, wet)
    for c in H.h:
        if H.h[c] >= 13:
            H.skin[c] = Blocks.STONE
    H.fixed += [("c_lv_fall15", x, 3, 3, 0) for x in (1, 2, 3)]
    H.fixed += [("c_wk_fore", 12, 9, 16, 0), ("c_wk_aft", 4, 13, 3, 0), ("c_ws_mast", 12, 5, 13, 0)]
    H.fixed += [("c_boulder_big", x, z, lv, y) for x, z, lv, y in ((14, 9, 14, 1), (15, 10, 11, 0), (7, 8, 3, 2), (6, 16, 3, 1))]
    H.fixed += [("c_dv_beam", x, z, lv, y) for x, z, lv, y in ((5, 8, 3, 0), (2, 10, 3, 1), (7, 17, 3, 0), (6, 11, 3, 1), (12, 8, 11, 1), (8, 6, 3, 0))]
    H.fixed += [("c_ws_shield", x, z, lv, y) for x, z, lv, y in ((12, 11, 11, 1), (8, 12, 11, 3), (11, 6, 11, 0))]
    H.fixed += [("c_dv_beam", x, z, 11, y) for x, z, y in ((12, 7, 0), (13, 10, 1), (8, 10, 0), (12, 12, 1))]
    H.fixed += [("c_f_casks", 12, 6, 11, 0), ("c_f_crates", 8, 14, 11, 1), ("c_boat", 3, 7, 2, 1)]
    hull = {(x, z) for x in range(12, 16) for z in range(7, 12)}
    return rv_t(H, name, wet, [("c_brazier", 14, 15, 0), ("c_brazier", 13, 3, 0), ("c_f_crates", 13, 13, 0), ("c_f_sacks", 17, 14, 0),
                               ("c_woodstack", 18, 12, 1)], hull | {(x, z) for x in range(12, 17) for z in (5, 6)})


@plan("t", "river_valley", 3, "The Stilt Fishers")
def stilt_fishers(s, name):
    """A crooked boardwalk round a lagoon between huts on stilts, the headman's hall on the one rock."""
    H = new_plan(6)
    H.fixed = []
    road = path([(10, 0), (10, 2), (6, 4), (4, 7), (5, 11), (7, 12), (7, 16), (10, 18), (10, 20)], [(7, 12), (11, 11), (14, 11), (17, 10), (20, 10)])
    land = heights((7, [(14, -2), (23, -2), (23, 23), (17, 23), (18, 17), (16, 13), (18, 8), (14, 4)]),
                   (15, [(18, -2), (23, -2), (23, 8), (20, 6)]), (24, [(20, -2), (23, -2), (23, 4)]), (13, [(20, 15), (23, 14), (23, 23), (19, 22)]), base=3)
    rock = {(x, z): 15 for x in range(9, 13) for z in range(6, 9)}
    rock.update({(x, z): 13 for x, z in ((8, 7), (8, 8), (9, 9), (10, 9), (13, 7))})
    zone = lambda x, z: rock.get((x, z), land(x, z))
    water = lambda x, z: 3 if zone(x, z) == 3 else None
    h, wet = rv_ground(s, H, road, zone, water, pool=lambda x, z: 1 <= x <= 10 and 9 <= z <= 19)
    rv_walls(H, wet)
    walk = {c for c in H.h if H.h[c] == 11 and c not in rock}
    for c in walk:
        H.skin[c] = Blocks.WOOD
    for c in rock:
        H.skin[c] = Blocks.STONE
    H.fixed += [("c_st_trestle", x, z, 11, yaw) for x, z, yaw in faces(walk, wet)]
    H.fixed += [("c_sh_plank", x, z, 11, (x + z) // 5 % 2) for x, z in sorted(walk)]
    huts = ((2, 8, 9, 1), (13, 17, 7, 3))
    H.fixed += [("c_sh_hut", x, z, lv, y) for x, z, lv, y in huts] + [("c_sh_hall", 10, 7, 15, 0)]
    H.fixed += [("c_sh_nets", x, z, 3, y) for x, z, y in ((2, 3, 1), (3, 3, 1), (9, 14, 0), (15, 13, 1), (3, 17, 0), (4, 17, 0))]
    H.fixed += [("c_sh_pile", x, z, 3, y) for x, z, y in ((1, 12, 1), (1, 14, 1), (2, 16, 3), (8, 3, 0), (15, 2, 2), (16, 3, 2))]
    H.fixed += [("c_boat", x, z, 2, y) for x, z, y in ((9, 13, 1), (2, 12, 0), (7, 4, 1), (5, 19, 0))]
    built = {(x + dx, z + dz) for x, z, _, _ in huts for dx in (-1, 0, 1) for dz in (-1, 0, 1)} - walk
    lift(H, h, wet)
    H = rv_t(H, name, wet, [("c_brazier", 9, 4, 0), ("c_brazier", 15, 12, 0), ("c_f_casks", 16, 4, 0), ("c_f_rack", 18, 13, 0),
                               ("c_f_sacks", 15, 3, 0), ("c_woodstack", 19, 12, 1), ("c_washing", 17, 16, 0)], built | set(rock))
    H.props = [p for p in H.props if (p[1], p[2]) not in walk or p[0] in ("c_brazier",)]      # nothing grows on the planks
    H.ats = [a for a in H.ats if (a[1], a[2]) not in walk]
    H.hangs = [a for a in H.hangs if (a[1], a[2]) not in walk]
    H.drape = False
    return H


@plan("t", "ruined_hill", 1, "The Empty Throne Hall")
def throne_hall(s, name):
    """A king's hall open to the sky: the empty throne and its broken window close the fork, and the side road leaves down the nave."""
    H = new_plan(6)
    H.fixed = []
    road = path([(10, 0), (10, 20)], [(10, 10), (20, 10)], level=8)
    zone = heights((14, [(-2, -2), (6, -2), (5, 4), (-2, 6)]), (11, [(-2, -2), (8, -2), (8, 2), (-2, 2)]), (14, [(16, -2), (23, -2), (23, 4), (18, 4)]),
                   (11, [(12, -2), (23, -2), (23, 2), (12, 2)]), (14, [(-2, 17), (4, 17), (4, 23), (-2, 23)]), (5, [(15, 17), (23, 16), (23, 23), (14, 23)]),
                   base=8)
    dais = {(x, z): lv for lv, x1, z0, z1 in ((9, 7, 6, 14), (10, 6, 7, 13), (11, 5, 8, 12)) for x in range(0, x1 + 1) for z in range(z0, z1 + 1)}
    h, floor = ground(s, road, lambda x, z: dais.get((x, z), zone(x, z)), keep=set(dais))
    finish(H, h, road, floor, keep=set(h))
    H.fixed += [("c_th_window", 1, 10, h[(1, 10)], 0), ("c_th_throne", 4, 10, h[(4, 10)], 0),
                ("c_th_arch", 13, 10, 8, 0), ("c_th_arch", 17, 10, 8, 0),
                ("c_th_wall", 15, 3, h[(15, 3)], 0), ("c_th_wall", 15, 17, h[(15, 17)], 0)]
    pillars = {(7, 5): "c_th_pillar", (7, 15): "c_th_pillar", (12, 5): "c_th_stump", (12, 15): "c_th_pillar"}
    H.block += [(x, z) for x in range(12, 19) for z in (3, 17)]
    for (x, z), model in pillars.items():
        H.fixed.append((model, x, z, h[(x, z)], 0))
    H.block += list(pillars) + [(x, z) for x in (13, 17) for z in (8, 12)] + [(x, z) for x in (0, 1) for z in range(7, 14)] \
        + [(x, z) for x in (3, 4) for z in (9, 10, 11)]
    for c in H.h:
        x, z = c
        if c not in H.way and 2 <= x <= 19 and 4 <= z <= 16 and (c in dais or M.hsh(name, "flag", x // 2, z) % 9 < 8):
            H.skin[c] = Blocks.STONE
    H.ats += [("c_th_carpet", x, 10, h[(x, 10)]) for x in range(5, 20)]
    H.planks = {(x, z) for x in range(2, 20) for z in range(4, 17)}
    H = rh_overgrow(H, name, (10, 18), [("c_th_drums", 15, 5, 0), ("c_th_drums", 8, 17, 1), ("c_brazier", 6, 8, 0), ("c_brazier", 6, 12, 0),
                    ("broken_wall_mid", 5, 3, 0),
                    ("broken_wall_low", 5, 17, 0), ("c_scree_a", 15, 14, 0),
                    ("c_scree_b", 8, 4, 1), ("c_tree_young", 19, 6, 0), ("c_tree_broad", 18, 19, 1), ("c_tree_dead", 2, 19, 0)],
                    {(x, z) for x in range(2, 20) for z in range(3, 18)})
    H.ats = [a for a in H.ats if a[0] == "c_th_carpet" or (a[1], a[2]) not in {(x, 10) for x in range(5, 20)}]
    return H


@plan("t", "ruined_hill", 2, "The Bell Foundry")
def bell_foundry(s, name):
    """The great bell hangs half out of its mould over the crossing; the foundry stopped around it."""
    H = new_plan(6)
    H.fixed = []
    road = path([(10, 0), (10, 20)], [(10, 10), (20, 10)], level=8)
    zone = heights((11, [(-2, -2), (23, -2), (23, 3), (-2, 3)]), (17, [(-2, -2), (4, -2), (3, 2), (-2, 3)]), (14, [(16, -2), (23, -2), (23, 4), (17, 3)]),
                   (11, [(-2, 3), (2, 4), (2, 12), (-2, 14)]), (5, [(16, 17), (23, 16), (23, 23), (15, 23)]),
                   (5, [(-2, 18), (5, 19), (5, 23), (-2, 23)]), base=8)
    h, floor = ground(s, road, zone)
    finish(H, h, road, floor, keep=set(h))
    big = [("c_bf_bell", 10, 10, 0, 0), ("c_bf_kiln", 5, 6, 1, 0), ("c_rh_crane", 16, 6, 1, 0), ("c_bf_pit", 5, 13, 1, 0),
           ("c_bf_shed", 15, 15, 1, 0), ("c_bf_shed", 5, 17, 1, 2)]
    for model, x, z, r, yaw in big:
        H.fixed.append((model, x, z, H.h[(x, z)], yaw))
        if r:
            H.block += [(x + i, z + j) for i in (-1, 0, 1) for j in (-1, 0, 1) if (x + i, z + j) not in road]
    H.block += [(x, z) for x in (8, 12) for z in (8, 12)]
    for c in H.h:
        x, z = c
        if 2 <= x <= 18 and 3 <= z <= 18 and c not in H.way:
            H.skin[c] = Blocks.DRY if _vn(name, "yard", x, z, 2, 2) < 0.55 else Blocks.STONE
    H.planks = {(x, z) for x in range(3, 18) for z in range(3, 19)}                   # a trodden yard, no ferns
    return rh_overgrow(H, name, (10, 18), [("c_bf_smallbell", 14, 12, 0), ("c_bf_smallbell", 16, 12, 1), ("c_woodstack", 8, 4, 0), ("c_woodstack", 2, 6, 1),
                    ("c_woodstack", 7, 3, 0), ("c_f_anvil", 13, 14, 0), ("c_f_casks", 13, 4, 0), ("c_f_crates", 14, 3, 0), ("c_cart", 14, 8, 0),
                    ("c_f_sacks", 7, 15, 0), ("c_vb_logs", 15, 18, 0), ("c_q_blocks", 7, 6, 0), ("c_q_blocks", 17, 13, 1), ("c_brazier", 8, 6, 0),
                    ("c_brazier", 12, 14, 0), ("broken_wall_high", 3, 1, 0), ("broken_wall_mid", 15, 1, 0), ("broken_wall_mid", 17, 1, 0)],
                    {(x, z) for x in range(3, 18) for z in range(3, 19)})


@plan("t", "ruined_hill", 3, "The Hanging Gallery")
def hanging_gallery(s, name):
    """Two gothic towers hold a gallery over the road, a second arch leaps the side road; broad steps wind up to the old floors."""
    H = new_plan(6)
    H.fixed = []
    road = path([(10, 0), (10, 20)], [(10, 11), (20, 11)], level=8)
    zone = heights((9, [(-2, -2), (8, -2), (8, 6), (4, 6), (4, 16), (-2, 16)]), (10, [(-2, -2), (8, -2), (8, 4), (2, 4), (2, 14), (-2, 14)]),
                   (11, [(-2, -2), (8, -2), (8, 2), (-2, 2)]), (12, [(-2, -2), (6, -2), (6, 2), (-2, 2)]), (13, [(-2, -2), (4, -2), (4, 2), (-2, 2)]),
                   (14, [(-2, -2), (2, -2), (2, 2), (-2, 2)]), (11, [(12, -2), (23, -2), (23, 4), (12, 4)]), (14, [(16, -2), (23, -2), (23, 4), (16, 4)]),
                   (5, [(15, 16), (23, 15), (23, 23), (15, 23)]), (6, [(-2, 18), (6, 18), (6, 23), (-2, 23)]), base=8)
    h, floor = ground(s, road, zone)
    finish(H, h, road, floor, keep=set(h))
    H.fixed += [("c_hg_gate", 10, 8, 8, 0), ("c_hg_south", 14, 11, 8, 0), ("c_hg_stub", 4, 15, h[(4, 15)], 0)]
    for tx, tz in ((6, 8), (14, 8), (14, 14), (4, 15)):
        H.block += [(x, z) for x in (tx - 1, tx, tx + 1) for z in (tz - 1, tz, tz + 1) if (x, z) not in road]
    for c in H.h:
        x, z = c
        if c not in H.way and ((x <= 7 and z <= 15) or (3 <= x <= 17 and 3 <= z <= 17 and _vn(name, "flag", x, z, 2, 2) > 0.4)):
            H.skin[c] = Blocks.STONE
    return rh_overgrow(H, name, (10, 18), [("broken_wall_high", 13, 1, 0), ("broken_wall_mid", 17, 1, 0), ("broken_wall_mid", 3, 1, 0),
                    ("c_scree_a", 7, 5, 0), ("c_scree_b", 13, 5, 1), ("c_boulder_a", 16, 13, 0),
                    ("broken_wall_low", 6, 17, 0), ("broken_wall_mid", 17, 7, 1), ("broken_wall_low", 17, 8, 1), ("c_scree_a", 12, 17, 1),
                    ("c_tree_dead", 2, 19, 0), ("c_tree_young", 19, 6, 1), ("c_grave", 8, 16, 0),
                    ("c_brazier", 8, 3, 0), ("c_brazier", 12, 3, 0)], {(x, z) for x in range(2, 19) for z in range(3, 21)})


# ------------------------------------------------------------------------------------------------- cliff terrace crossroads
def ct_crops(H, name, cells):
    """Terrace farming on `cells`: strips of wheat and green between dry walls, the pines kept off them."""
    H.props = [p for p in H.props if not ((p[1], p[2]) in cells and p[0] in TREE_MODELS)]
    for x, z in sorted(cells):
        sow(H, name, "c_cm_wall" if z % 4 == 0 else "c_lv_wheat" if H.h[(x, z)] % 2 else "c_flowers_a", x, z)


def ct_in(x, z, poly):
    """Inside a layout polygon, its edges wandering so nothing is cut with a ruler."""
    return inside(x + 0.9 * math.sin(z * 0.9 + x * 0.3), z + 0.9 * math.cos(x * 0.8 + z * 0.25), poly)


def ct_region(x, z, layers):
    out = "low"
    for kind, poly in layers:
        if ct_in(x, z, poly):
            out = kind
    return out


def ct_blank(H, arena):
    """Stage 2, the blockout: rock, water and road only."""
    H.arena, H.drape, H.boulders = arena, False, False
    for k, v in (("walk", set()), ("model_floor", set()), ("deck_levels", {})):
        if not hasattr(H, k):
            setattr(H, k, v)
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cliff_pine", 10 ** 6, 99, 99
    return H


def ct_bridge(H, x, z, level, yaw):
    """A rope bridge nine tiles long that units walk: it sags a level between its two ends."""
    H.fixed.append(("c_fc_bridge", x, z, level, yaw))
    for d in range(-4, 5):
        c, lv = (x + d, z) if yaw == 0 else (x, z + d), level - (abs(d) < 4)
        H.cubes.append((c[0], lv, c[1], Blocks.WOOD))
        H.walk.add(c)
        H.model_floor.add(c)
        H.deck_levels[c] = lv


def ct_link(H, wet=(), hint=(10, 10)):
    """Ladders until every ledge of four tiles or more is reached from the road; one ladder a ledge, as near the crossing as can be."""
    rises = {(2, 5), (5, 8), (8, 15), (15, 22), (22, 29)}                            # the ladder models there are
    ground = {c: lv for c, lv in H.h.items() if c not in H.block and c not in wet and lv > 1}
    deck = getattr(H, "deck_levels", {})

    def near(c):
        return (c[0] + 1, c[1]), (c[0] - 1, c[1]), (c[0], c[1] + 1), (c[0], c[1] - 1)

    def floors(c):
        return [(c, 0)] * (c in ground) + [(c, 1)] * (c in deck)

    def lv(n):
        return deck[n[0]] if n[1] else ground[n[0]]

    def flood(seen, start):
        todo = list(start)
        seen |= set(todo)
        for n in todo:
            for c in near(n[0]):
                for m in floors(c):
                    if m not in seen and abs(lv(m) - lv(n)) <= 1:
                        seen.add(m)
                        todo.append(m)
        return seen

    seen = flood(set(), [(c, 0) for c in H.way if c in ground])
    used = set()
    while True:
        best = None
        for n in seen:
            for c in near(n[0]):
                for m in floors(c):
                    low, high = sorted((n, m), key=lv)
                    if m in seen or (lv(low), lv(high)) not in rises or low[1] or n[0] in used or m[0] in used or low[0] in H.way:
                        continue
                    if len(flood(set(seen), [m]) - seen) < 4:
                        continue
                    key = (math.dist(n[0], hint), low, high, m)
                    if best is None or key < best:
                        best = key
        if best is None:
            return
        _, low, high, m = best
        ladder(H, low[0], high[0], lv(high) if high[1] else None)
        used |= {low[0], high[0]}
        flood(seen, [m])


def ct_reached(H, wet=()):
    """Tiles reached from the road over ground, decks and ladders, the solid props in the way."""
    shut = set(H.block) | set(wet) | {(p[1], p[2]) for p in H.props}
    node = {(c, 0): lv for c, lv in H.h.items() if c not in shut}
    node.update({(c, 1): lv for c, lv in H.deck_levels.items()})
    links = {}
    for low, high, *deck in H.ladders:
        a, b = (low, 0), (high, 1 if deck else 0)
        links.setdefault(a, []).append(b)
        links.setdefault(b, []).append(a)
    seen = {(c, 0) for c in H.way if (c, 0) in node}
    todo = list(seen)
    for n in todo:
        (x, z), _ = n
        steps = [(c, f) for c in ((x + 1, z), (x - 1, z), (x, z + 1), (x, z - 1)) for f in (0, 1)]
        for m in steps + links.get(n, []):
            if m in node and m not in seen and (m in links.get(n, []) or abs(node[m] - node[n]) <= 1):
                seen.add(m)
                todo.append(m)
    return seen


def ct_detail(H, name, arena, props, fields=(), wet=()):
    """The cliff look over a connected blockout: ledges, scree, pines, crops, the story's props; nothing solid may cut a route."""
    ends = {c for pair in H.ladders for c in pair[:2]}
    taken = set(wet) | ends | set(H.walk) | set(H.block) | set(H.way)
    H.props += [p for p in props if (p[1], p[2]) in H.h and (p[1], p[2]) not in taken]
    ct2_dress(H, name, arena, [], skip=set(wet) | ends | set(H.walk))
    if fields:
        ct_crops(H, name, set(fields) - ends)
    lows = {l[0] for l in H.ladders}
    H.fixed = [p for p in H.fixed if not (p[0].startswith("c_sm_ledge") and (p[1], p[2]) in lows)]
    H.drape = True
    H.tree_every, H.pine_keep = 10 ** 6, 10 ** 6                      # no unchecked pines on the narrow ledges
    by_road = grow(set(H.way), 1)                                                  # no canopy over the ways
    solids, H.props = [p for p in H.props if p[0] not in TREE_MODELS or p[0] != "c_tree_broad" and (p[1], p[2]) not in by_road
                       and M.hsh(name, "thin", p[1], p[2]) % 2 == 0], []
    mine = {p[0] for p in props}
    for p in sorted(solids, key=lambda p: p[0] not in mine):                          # the story's own pieces get their places first
        before = ct_reached(H, wet)
        H.props.append(p)
        if len(before - ct_reached(H, wet)) > 1:
            H.props.pop()
    return H


CT_HIGH = {"low": 8, "mid": 15, "high": 22, "peak": 29, "drop": 1}


@plan("cross", "cliff_terraces", 1, "The Crag Tunnels")
def crag_tunnels(s, name):
    """One mountain wraps the north-west edges; the west and north ways pass through it, terraces fall off the south-east."""
    H = new_plan(8)
    H.fixed = []
    road = path([(10, 0), (10, 3), (12, 6), (13, 9), (13, 12), (11, 15), (10, 20)],
                [(0, 10), (6, 10), (9, 12), (13, 12), (17, 9), (20, 10)], level=8)
    layers = (("field", ((9, 13), (22, 11), (22, 22), (8, 22))), ("drop", ((17, 15), (23, 11), (23, 23), (11, 23), (13, 18))),
              ("mid", ((-2, -2), (17, -2), (15, 5), (9, 7), (8, 14), (5, 22), (-2, 22))),
              ("high", ((-2, -2), (14, -2), (12, 4), (6, 6), (5, 13), (2, 19), (-2, 20))),
              ("peak", ((-2, -2), (8, -2), (6, 3), (3, 5), (2, 10), (-2, 12))))

    def zone(x, z):
        kind = ct_region(x, z, layers)
        if kind == "field":
            return 8 if x + z <= 26 else 5 if x + z <= 31 else 2
        return CT_HIGH[kind]

    h, floor = ct2_ground(s, H, name, road, zone, bare=0)
    for c in H.h:
        if c not in H.way and ct_region(*c, layers) == "field":
            H.skin[c] = Blocks.DRY
    H.walk, H.model_floor, H.deck_levels = set(), set(), {}
    for (x, z) in sorted(floor):                                                      # the mountain top runs on over each way in
        if 3 <= x <= 5 and 9 <= z <= 11 or 9 <= x <= 11 and 2 <= z <= 4:
            top = 22 if x <= 5 else 15
            lift(H, x, x, z, z, 14, top)
            H.walk.add((x, z))
            H.deck_levels[(x, z)] = top
    ct_link(H)
    ct_blank(H, (12, 12))
    house(H, "c_house_cot", 15, 12, 3, 1)
    props = [("c_brazier", 6, 9, 0), ("c_brazier", 6, 11, 0), ("c_brazier", 9, 5, 0), ("c_brazier", 11, 5, 0),     # the tunnel mouths
             ("c_gq_tent", 6, 15, 1), ("c_woodstack", 5, 16, 0), ("c_cart", 9, 14, 1), ("c_f_sacks", 7, 16, 0),   # the cutters' camp
             ("c_wf_shrine", 15, 8, 2), ("c_ct_hay", 17, 11, 0), ("c_fence", 14, 14, 0)]
    peak = max((c for c in H.h if c[0] < 7 and c[1] < 7), key=lambda c: (H.h[c], -c[0] - c[1]))
    H.ats.append(("c_sf_beacon", peak[0], peak[1], H.h[peak]))
    fields = {c for c in H.h if c not in H.way and c not in H.block and ct_region(*c, layers) == "field" and H.h[c] > 1}
    return ct_detail(H, name, (12, 12), props, fields)


@plan("cross", "cliff_terraces", 2, "The Terrace Falls")
def terrace_falls(s, name):
    """One stream comes off the east cliff, steps down corner to corner and leaves off the south-west edge."""
    H = new_plan(9)
    H.fixed = []
    road = path([(10, 0), (8, 3), (7, 6), (8, 9), (11, 13), (11, 17), (10, 20)],
                [(0, 10), (4, 9), (8, 9), (14, 10), (17, 9), (20, 10)], level=8)
    layers = (("field", ((5, -2), (18, 2), (12, 9), (9, 15), (14, 22), (5, 22), (2, 14), (8, 6))),
              ("mid", ((10, -2), (23, -2), (23, 17), (17, 13), (16, 6), (12, 3))),
              ("high", ((13, -2), (23, -2), (23, 11), (19, 9), (18, 4))),
              ("peak", ((17, -2), (23, -2), (23, 6), (20, 4))),
              ("drop", ((-2, 14), (2, 16), (6, 23), (-2, 23))))
    wet = {}
    for x, z in path([(18, 2), (15, 5), (12, 7), (10, 10), (7, 13), (5, 16), (2, 20)], level=8):
        lv = 19 if z <= 4 else 15 if z <= 7 else 7 if z <= 11 else 3
        wet[(x, z)] = wet[(x + 1, z)] = lv

    def zone(x, z):
        if (x, z) in wet:
            return wet[(x, z)]
        kind = ct_region(x, z, layers)
        if z <= 1 and x >= 17:
            return 29
        if kind in ("field", "low"):
            step = 22 if z <= 4 else 15 if z <= 7 else 8 if z <= 11 else 5
            return max(step, 8) if x <= 9 else step
        return CT_HIGH[kind]

    h, floor = ct2_ground(s, H, name, road, zone, keep=set(wet), bare=0)
    for c in H.h:
        if c not in H.way and c not in wet and ct_region(*c, layers) == "field":
            H.skin[c] = Blocks.DRY
    for c in wet:
        if c in H.skin or c not in floor:
            H.skin[c] = Blocks.STONE
    for lv in sorted(set(wet.values())):
        water_cells(H, h, {c for c in wet if wet[c] == lv}, floor, "c_pc_water%d" % lv)
    for (x, z), lv in sorted(wet.items()):                                            # a sheet wherever the stream drops
        up = wet.get((x, z - 1), 29 if z == 2 else 0)
        if up - lv >= 4 and (x, z) not in floor and up - lv - 1 in (3, 4, 5, 6, 7, 8, 9):
            H.fixed.append(("c_lv_fall%d" % (up - lv - 1), x, z, lv + 1, 0))
    ct_link(H, wet)
    ct_blank(H, (10, 13))
    house(H, "c_house_cot", 15, 14, 3, 3)
    house(H, "c_house_low", 3, 6, 3, 1)
    props = [("c_hives", 17, 12, 1), ("c_hives", 18, 12, 1), ("c_ct_hay", 14, 16, 0), ("c_cart", 13, 13, 1), ("c_well", 17, 16, 0),
             ("c_f_sacks", 13, 17, 0), ("c_wf_shrine", 6, 12, 1), ("c_woodstack", 4, 9, 0)]
    props += [("c_vb_fruittree", x, z, 0) for x, z in ((16, 18), (18, 17), (19, 19), (14, 19), (18, 14))]
    props += [("c_tree_willow", x, z, 0) for x, z in ((9, 15), (4, 15))]
    peak = max((c for c in H.h if 16 <= c[0] <= 18 and 1 <= c[1] <= 4 and c not in wet), key=lambda c: (H.h[c], c[0] - c[1]))
    H.fixed.append(("c_op_tower", peak[0], peak[1], H.h[peak], 0))
    H.block.append(peak)
    H.ats += [("c_froth_rock", x, z, lv) for (x, z), lv in wet.items() if (x, z - 1) in wet and wet[(x, z - 1)] - lv >= 4]
    fields = {c for c in H.h if c not in H.way and c not in wet and c not in H.block and ct_region(*c, layers) == "field"}
    return ct_detail(H, name, (10, 13), props, fields, wet)


@plan("cross", "cliff_terraces", 3, "The Edge Crags")
def edge_crags(s, name):
    """Three crags of three shapes on the edges, the south-west corner open air, rope bridges over the ways."""
    H = new_plan(8)
    H.fixed = []
    road = path([(10, 0), (11, 4), (9, 8), (10, 12), (12, 16), (10, 20)], [(0, 10), (5, 11), (10, 10), (15, 11), (20, 10)], level=8)
    layers = (("field", ((3, 12), (9, 13), (9, 22), (2, 18))), ("drop", ((-2, 12), (4, 15), (8, 23), (-2, 23))),
              ("mid", ((-2, -2), (10, -2), (8, 7), (3, 9), (-2, 8))), ("mid", ((14, -2), (23, -2), (23, 23), (15, 23), (17, 14), (13, 6))),
              ("high", ((-2, -2), (8, -2), (7, 5), (2, 7), (-2, 6))), ("high", ((16, -2), (23, -2), (23, 19), (19, 16), (18, 8))),
              ("peak", ((-2, -2), (6, -2), (5, 3), (2, 4), (-2, 4))), ("peak", ((19, 4), (23, 2), (23, 13), (20, 12))),
              ("high", ((13, 15), (21, 15), (21, 18), (13, 18))))

    def zone(x, z):
        if 3 <= x <= 5 and 5 <= z <= 6:                                               # the bridge ends stand on rock
            return 22
        if 17 <= x <= 19 and 4 <= z <= 6 or 6 <= x <= 7 and 4 <= z <= 6:
            return 22
        if 1 <= x <= 7 and 15 <= z <= 19:                                             # the farm's ledge, out over the drop
            return 22
        kind = ct_region(x, z, layers)
        if kind == "field":
            return 8 if z <= 15 else 5
        return CT_HIGH[kind]

    h, floor = ct2_ground(s, H, name, road, zone, bare=0)
    for c in H.h:
        if c not in H.way and ct_region(*c, layers) == "field":
            H.skin[c] = Blocks.DRY
    H.walk, H.model_floor, H.deck_levels = set(), set(), {}
    ct_bridge(H, 12, 5, 22, 0)
    ct_bridge(H, 4, 11, 22, 1)
    house(H, "c_house_cot", 3, 17, 3)
    ct_link(H)
    ct_blank(H, (10, 12))
    house(H, "c_house_low", 19, 16, 3, 1)
    props = [("c_washing", 6, 16, 0), ("c_well", 6, 18, 0), ("c_hives", 1, 18, 1), ("c_woodstack", 1, 15, 0),        # the farm ledge
             ("c_cart", 13, 9, 1), ("c_f_sacks", 8, 9, 0), ("c_wf_shrine", 8, 12, 1), ("c_brazier", 12, 8, 0), ("c_brazier", 7, 12, 0)]
    for model, box in (("c_op_tower", (1, 4, 1, 3)), ("c_lv_dovecote", (19, 20, 3, 5))):                             # on the two high crowns
        peak = max((c for c in H.h if box[0] <= c[0] <= box[1] and box[2] <= c[1] <= box[3] and c not in H.walk),
                   key=lambda c: (H.h[c], -abs(c[0] - (box[0] + box[1]) // 2) - abs(c[1] - (box[2] + box[3]) // 2)))
        H.fixed.append((model, peak[0], peak[1], H.h[peak], 0))
        H.block.append(peak)
    fields = {c for c in H.h if c not in H.way and c not in H.block and ct_region(*c, layers) == "field" and H.h[c] > 1}
    return ct_detail(H, name, (10, 12), props, fields)


# ------------------------------------------------------------------------------------------------- deep forest crossroads
# Owner picked A, E, F on 2026-12-15: the Old Stockade, the Windfall, the Holloways.
def df_marks(H, cells, level, skin, solid=True):
    """Plain masses: `cells` at `level` with `skin`; solid ones are walls nobody walks (a palisade, a fallen trunk)."""
    for c in cells:
        H.h[c] = level
        H.skin[c] = skin
    H.earth = set(getattr(H, "earth", ())) | set(cells)                                # bare_faces leaves their tops as chosen
    if solid:
        H.block += sorted(set(cells) - set(H.block))


def df_line(a, length, d, ok):
    """Cells along a line from `a` going `d`, `length` long, wandering a little, while `ok(cell)`."""
    n = math.hypot(*d)
    out = []
    for t in range(length):
        c = (round(a[0] + d[0] / n * t), round(a[1] + d[1] / n * t))
        if ok(c) and c not in out:
            out.append(c)
    return out


def df_detail(H, name, arena, props, glade=lambda x, z: False, every=3, giants=()):
    """The forest over a connected blockout: undergrowth and trees round the story's props; no solid prop may cut a route."""
    ends = {c for pair in H.ladders for c in pair[:2]}
    keep = ends | set(H.walk) | set(H.way) | set(H.block)
    mine = [p for p in props if (p[1], p[2]) in H.h and (p[1], p[2]) not in keep]
    H.props += mine
    t_dress(H, name, (), (), every, lambda x, z: glade(x, z) or (x, z) in ends)
    H.arena, H.tree, H.tree_every, H.tree_top, H.pine_keep = arena, "c_tree_tall", 10 ** 6, 34, 10 ** 6
    solids, H.props = H.props, []
    for p in sorted(solids, key=lambda p: p not in mine):
        before = ct_reached(H)
        H.props.append(p)
        if len(before - ct_reached(H)) > 1:
            H.props.pop()
    old_wood(H, [g for g in giants if g in H.h and g not in keep and g not in H.block])                  # the old giants of the wood
    return H


@plan("cross", "deep_forest", 1, "The Old Stockade")
def old_stockade(s, name):
    """A timber stockade ringed the crossing; the north-west of it is gone, its walls run off the map. All four roads meet in its
    yard and leave by the east gate (two towers, one fallen), the north gap and the south gap."""
    H = new_plan(8)
    H.fixed = []
    road = path([(10, 0), (10, 4), (12, 7), (12, 10)], [(0, 10), (5, 11), (9, 10), (12, 10)], [(20, 10), (16, 9), (12, 10)],
                [(12, 10), (12, 13), (11, 16), (10, 20)], level=8)
    clear = grow(set(road), 1)
    layers = (("mid", ((16, -2), (23, -2), (23, 8), (19, 7), (17, 4))), ("high", ((19, -2), (23, -2), (23, 4), (20, 3))),
              ("peak", ((21, -2), (23, -2), (23, 3), (21, 1))),
              ("mid", ((17, 13), (23, 12), (23, 23), (14, 23), (15, 18))), ("dip", ((-2, 18), (6, 19), (8, 23), (-2, 23))),
              ("mid", ((-2, -2), (9, -2), (9, 6), (6, 9), (-2, 9))), ("high", ((-2, -2), (6, -2), (6, 5), (-2, 6))))   # the motte the hall burned on
    levels = {"low": 8, "mid": 15, "high": 22, "dip": 5, "peak": 29}
    towers = {(x, z) for x in (17, 18) for z in (7, 8, 12, 13)}
    land = {(x, z) for x in (15, 16) for z in (7, 8, 12, 13)}                          # the stairs' landings under each tower
    bridge = {(x, z) for x in (17, 18) for z in (9, 10, 11)}                           # the gate walk between the two towers
    hall = {(x, z) for x in range(1, 5) for z in range(2, 5)}

    runs = ([(12, 2), (16, 2), (17, 3), (17, 6)], [(17, 14), (17, 17), (14, 18), (12, 18)], [(9, 18), (6, 18)], [(1, 12), (1, 16)],
            [(1, 8), (1, 6)])                                                          # a whole ring with a gate at each road, one breach SW                                       # runs of wall; the gaps are the gates and the fall
    walls = set()
    for pts in runs:
        walls |= set(lane(pts, [0] * (len(pts) - 1)))
    walls -= clear | towers | land
    walls = {c for c in walls if not (c[0] <= 4 and c[1] >= 17)}

    def zone(x, z):
        if (x, z) in towers or (x, z) in hall:
            return 22
        if (x, z) in land:
            return 15
        return levels[ct_region(x, z, layers)]

    h, floor = ct2_ground(s, H, name, road, zone, keep=towers | hall | land, bare=2)
    H.block += sorted(walls - set(H.block))
    df_marks(H, towers, 22, Blocks.WOOD, solid=False)
    df_marks(H, land, 15, Blocks.WOOD, solid=False)
    df_marks(H, hall, 22, Blocks.STONE, solid=False)
    ct_blank(H, (11, 10))
    for c in sorted(bridge):                                                          # a plank walk across the east gate, 14 levels up
        H.cubes.append((c[0], 22, c[1], Blocks.WOOD))
        H.walk.add(c)
        H.model_floor.add(c)
        H.deck_levels[c] = 22
    ct_link(H)
    for c in sorted(walls):                                                           # the palisade's stakes on every wall tile
        H.fixed.append(("c_cw_stakes", c[0], c[1], H.h[c], 0 if (c[0] + 1, c[1]) in walls or (c[0] - 1, c[1]) in walls else 1))
    H.ats += [(("c_bh_ash_a", "c_bh_ash_b", "c_bh_ash_c", "c_bh_ash_d")[M.hsh(name, "ash", *c) % 4], c[0], c[1], 22) for c in sorted(hall)
              if M.hsh(name, "ashk", *c) % 3]                                          # the burnt hall's floor
    props = [("c_gq_tent", 5, 13, 1), ("c_brazier", 6, 14, 0), ("c_woodstack", 3, 12, 1), ("c_wreck", 8, 6, 2), ("c_wt_ashes", 6, 16, 0),
             ("c_f_sacks", 4, 13, 0), ("c_brazier", 15, 8, 0), ("c_brazier", 15, 12, 0), ("c_tree_young", 4, 15, 0), ("c_tree_young", 14, 5, 1),
             ("c_tree_young", 14, 15, 2), ("c_tree_broad", 3, 4, 0), ("c_cart", 13, 6, 3), ("c_grave", 10, 0, 0), ("c_grave", 12, 0, 1)]
    return df_detail(H, name, (11, 10), props, lambda x, z: 4 <= x <= 14 and 7 <= z <= 14 or (x, z) in towers or (x, z) in hall or any(abs(x - w[0]) + abs(z - w[1]) <= 1 for w in walls), giants=[(19, 1), (19, 19), (7, 1)])


@plan("cross", "deep_forest", 2, "The Windfall")
def windfall(s, name):
    """A storm threw down the middle of the forest from the north-east: trunks lie crisscrossed, their root plates standing as walls
    two levels high. The woodcutters cut each trunk where a road runs. The standing wood rises on the north-east side."""
    H = new_plan(8)
    H.fixed = []
    road = path([(10, 0), (8, 3), (9, 7), (10, 10)], [(0, 10), (5, 9), (8, 11), (10, 10)], [(20, 10), (15, 11), (12, 9), (10, 10)],
                [(10, 10), (9, 13), (12, 16), (10, 20)], level=8)
    clear = grow(set(road), 1)
    layers = (("mid", ((13, -2), (23, -2), (23, 9), (18, 6), (15, 2))), ("high", ((18, -2), (23, -2), (23, 4))),
              ("dip", ((-2, 15), (4, 14), (7, 23), (-2, 23))), ("mid", ((17, 14), (23, 13), (23, 23), (15, 23))))
    levels = {"low": 8, "mid": 15, "high": 22, "dip": 5}
    trunks, plates, big_t, big_p = set(), set(), set(), set()
    for root, length, d in (((15, 5), 12, (-1, 0.55)), ((18, 12), 11, (-1, 0.4)), ((14, 0), 8, (-0.8, 1.0)), ((5, 18), 9, (0.3, -1)),
                            ((3, 5), 6, (-0.2, 1)), ((16, 17), 8, (-1, -0.3)), ((9, 1), 6, (-0.5, 1))):
        line = df_line(root, length, d, lambda c: c in clear or ct_region(*c, layers) not in ("low", "dip") or not (0 <= c[0] < W and 0 <= c[1] < W) or True)
        line = [c for c in line if 0 <= c[0] < W and 0 <= c[1] < W and ct_region(*c, layers) in ("low", "dip") and c not in clear]
        if line:
            tr = set(line[1:]) | ({(x, z + 1) for x, z in line[1:]} if length >= 11 else set())
            pl = {(line[0][0] + a, line[0][1] + b) for a in (0, 1, 2) for b in (0, 1, 2)} - clear
            trunks |= tr
            plates |= pl
            if length >= 11:
                big_t |= tr
                big_p |= pl
    trunks -= plates | clear
    big_t &= trunks
    big_p &= plates
    home = (16, 6)                                                                      # the great plate with a house dug into it
    ring = grow(big_p, 1) - big_p - clear - trunks - plates                             # the mound under a great root plate

    def zone(x, z):
        if (x, z) in big_p or (x, z) in big_t:
            return 22
        if (x, z) in plates or (x, z) in trunks or (x, z) in ring:
            return 15
        return levels[ct_region(x, z, layers)]

    h, floor = ct2_ground(s, H, name, road, zone, keep=plates | trunks | ring, bare=2)
    df_marks(H, trunks - big_t, 15, Blocks.DRY, solid=False)
    df_marks(H, big_t, 22, Blocks.DRY, solid=False)
    df_marks(H, plates - big_p, 15, Blocks.GRASS, solid=False)
    df_marks(H, big_p, 22, Blocks.GRASS, solid=False)
    df_marks(H, ring, 15, Blocks.GRASS, solid=False)
    ct_blank(H, (10, 10))
    house(H, "c_house_low", 20, 17, 3, 1)                                             # a woodcutter's hut on the south-east rise
    ct_link(H)
    ends = {c for pair in H.ladders for c in pair[:2]}
    H.fixed += [("c_df_roothome", home[0], home[1], 22, 0)]
    H.fixed += [("c_df_roots", c[0], c[1], 22 if c in big_p else 15, 0) for c in sorted(plates) if abs(c[0] - home[0]) > 2 or abs(c[1] - home[1]) > 1 if (c[0], c[1] - 1) not in plates and c not in ends]
    H.ats += [(("c_wf_ferns", "c_fern")[M.hsh(name, "tf", *c) % 2], c[0], c[1], 22 if c in big_t else 15) for c in sorted(trunks) if M.hsh(name, "tt", *c) % 2]
    stumps = [("c_stump", n[0], n[1], M.hsh(name, "st", *n) % 4) for c in sorted(trunks) for n in ((c[0] + 1, c[1]), (c[0] - 1, c[1]), (c[0], c[1] + 1), (c[0], c[1] - 1))
              if n in clear and n not in H.way]                                       # where the woodcutters sawed a trunk to open the road
    props = stumps + [("c_woodstack", 12, 6, 0), ("c_wt_axestump", 6, 12, 1), ("c_gq_tent", 13, 13, 1), ("c_f_sacks", 14, 13, 0), ("c_cart", 4, 7, 0),
                      ("c_wt_ashes", 9, 15, 0), ("c_woodstack", 15, 7, 1)]
    props += [(("c_tree_tall", "c_tree_broad", "c_tree_tall", "cliff_pine")[M.hsh(name, "rt", *c) % 4], c[0], c[1], M.hsh(name, "ry", *c) % 4)
              for c in sorted(H.h) if H.h[c] >= 15 and c not in plates | trunks | ring and not (19 <= c[0] <= 21 and 16 <= c[1] <= 18) and M.hsh(name, "rg", *c) % 3 == 0]
    return df_detail(H, name, (10, 10), props, lambda x, z: (x, z) in plates or (x, z) in trunks or (x, z) in ring, giants=[(1, 2), (2, 18), (19, 19)])


@plan("cross", "deep_forest", 3, "The Holloways")
def holloways(s, name):
    """The roads are holloways, lanes worn seven levels below a wooded rise; they meet in a sunk crossing. A dell opens in the
    south-west where the south lane widens, a knoll rises north-east. Two plank decks (root bridges in detail) cross the lanes."""
    H = new_plan(8)
    H.fixed = []
    road = path([(10, 0), (11, 3), (9, 6), (10, 10)], [(0, 10), (4, 11), (7, 9), (10, 10)], [(20, 10), (16, 11), (13, 9), (10, 10)],
                [(10, 10), (11, 13), (8, 16), (10, 20)], level=8)
    layers = (("mid", ((-2, -2), (6, -2), (6, 4), (-2, 4))), ("mid", ((14, 12), (21, 12), (21, 17), (14, 17))), ("mid", ((-2, 12), (4, 12), (4, 14), (-2, 14))),
              ("high", ((13, -2), (23, -2), (23, 8), (17, 8), (14, 4))), ("dip", ((-2, 15), (5, 15), (8, 23), (-2, 23))))   # terraces to climb, the knoll
    levels = {"low": 22, "mid": 15, "high": 29, "dip": 8}

    def zone(x, z):
        return levels[ct_region(x, z, layers)]

    h, floor = ct2_ground(s, H, name, road, zone, bare=2)
    H.earth = {c for c in h if h[c] >= 15}                                              # the banks show earth, not rock
    for c in H.earth:
        H.skin[c] = Blocks.GRASS
    ct_blank(H, (10, 10))
    ct_bridge(H, 10, 5, 22, 0)                                                         # two rope bridges across the gorge
    ct_bridge(H, 4, 10, 22, 1)
    house(H, "c_house_cot", 19, 3, 3, 3)                                                # a hermit's cottage on the knoll
    ct_link(H)
    ends = {c for pair in H.ladders for c in pair[:2]}
    H.drape = True                                                                    # ferns on the lips
    for c in sorted(h):
        for (dx, dz), yaw in (((0, -1), 0), ((-1, 0), 3), ((0, 1), 2), ((1, 0), 1)):
            n = (c[0] + dx, c[1] + dz)
            if h[c] == 8 and h.get(n, 0) - 8 >= 6 and c not in ends and c not in H.walk:
                r = M.hsh(name, "bank", c[0], c[1], yaw)
                if r % 3 == 0:
                    H.fixed.append(("c_wf_wallmoss", c[0], c[1], h[n], yaw))
                elif r % 3 == 1:
                    H.fixed.append(("c_roots_hang", c[0], c[1], 8 + (r % 4) * 2, yaw))
    props = [("c_wf_shrine", 8, 8, 1), ("c_post", 12, 11, 0), ("c_cart", 12, 15, 1), ("c_f_sacks", 9, 12, 0), ("c_wt_ashes", 3, 12, 0),
             ("c_woodstack", 15, 10, 0), ("c_wreck", 5, 18, 2), ("c_stump", 7, 20, 1), ("c_f_sacks", 2, 19, 0)]
    return df_detail(H, name, (10, 10), props, lambda x, z: h.get((x, z)) == 8 and not (x <= 6 and z >= 16) or (x, z) in H.walk, giants=[(7, 1), (19, 19), (1, 7)])


def rh_connect(H, hint=(10, 10), cap=12):
    """Flights up to every terrace of four tiles or more that the roads do not reach: a straight run from a reached tile into the
    terrace, a level a tile (stair() lays it once the ground is final)."""
    hh, blocked = dict(H.h), set(H.block)
    near = lambda c: ((c[0] + 1, c[1]), (c[0] - 1, c[1]), (c[0], c[1] + 1), (c[0], c[1] - 1))

    def flood(seeds):
        seen, todo = set(seeds), list(seeds)
        for c in todo:
            for n in near(c):
                if n in hh and n not in blocked and n not in seen and abs(hh[n] - hh[c]) <= 1:
                    seen.add(n)
                    todo.append(n)
        return seen

    for _ in range(cap):
        seen = flood({c for c in H.way if c in hh})
        left = {c for c in hh if c not in seen and c not in blocked}
        comps = []
        while left:
            c0 = left.pop()
            comp, todo = {c0}, [c0]
            for c in todo:
                for n in near(c):
                    if n in left and abs(hh[n] - hh[c]) <= 1:
                        left.discard(n)
                        comp.add(n)
                        todo.append(n)
            if len(comp) >= 4:
                comps.append(comp)
        if not comps:
            return
        best = None
        for comp in sorted(comps, key=len, reverse=True):                               # the biggest terrace a straight flight can reach
            for a in seen:
                for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    for n in range(1, 10):
                        cells = [(a[0] + k * dx, a[1] + k * dz) for k in range(n + 1)]
                        b = cells[-1]
                        if b not in comp or n < abs(hh[b] - hh[a]) or any(c not in hh or c in blocked or (c in H.way and c != a) for c in cells[1:]):
                            continue
                        if any(c not in comp or not (1 <= c[0] < W - 1 and 1 <= c[1] < W - 1) for c in cells[1:]):
                            continue
                        key = (n, math.dist(a, hint))
                        if best is None or key < best[0]:
                            best = (key, cells)
            if best is not None:
                break
        if best is None:
            return
        cells = best[1]
        lo, hi = hh[cells[0]], hh[cells[-1]]
        step = 1 if hi > lo else -1
        for i, c in enumerate(cells[1:-1], 1):
            hh[c] = lo + step * min(i, max(abs(hi - lo) - 1, 0))
        stair(H, cells[0], cells[-1])


# ------------------------------------------------------------------ ruined hill crossroads (owner picks B, C, D, 2026-12-15)
# Owner, 2026-12-15: the first blockouts "looked templated" and had ladders everywhere. Built like the T scenes: stepped terrain from polygons,
# roads that climb, stone flights cut in, the ruin kit's own pieces; no ladders.
@plan("cross", "ruined_hill", 1, "The Sunken Crypt")
def sunken_crypt(s, name):
    """The crossing's tower fell and its weight broke the floor in over the crypt: a ring road runs round the sinkhole, a flight goes
    down into the vaults, and the tower's stump, drum and cone lie round the edge on the broken terraces."""
    H = new_plan(6)
    H.fixed = []
    road = path([(10, 0), (10, 4), (10, 5)], [(10, 5), (14, 6), (15, 10)], [(15, 10), (14, 14), (10, 15)], [(10, 15), (6, 14), (5, 10)],
                [(5, 10), (6, 6), (10, 5)], [(10, 15), (10, 20)], [(0, 10), (5, 10)], [(20, 10), (15, 10)], level=8)
    zone = heights((11, [(-2, -2), (8, -2), (8, 4), (3, 7), (-2, 7)]), (14, [(-2, -2), (4, -2), (4, 3), (-2, 4)]),
                   (14, [(13, -2), (23, -2), (23, 6), (16, 7), (13, 3)]), (17, [(17, -2), (23, -2), (23, 3), (19, 3)]),
                   (11, [(14, 13), (23, 12), (23, 23), (13, 23)]), (5, [(-2, 15), (5, 15), (6, 23), (-2, 23)]), base=8)
    pit = {(x, z) for x in range(W) for z in range(W) if inside(x // 2 * 2 + 0.5, z // 2 * 2 + 0.5, [(7, 8), (10, 6.6), (13.4, 8), (14, 11.4), (11.4, 14), (8, 13.4), (6.6, 11)])} - set(road)
    h, floor = ground(s, road, lambda x, z: 2 if (x, z) in pit else zone(x, z), keep=pit)
    finish(H, h, road, floor, {c: Blocks.STONE for c in h if c not in floor and (c in pit or any(n in pit for n in ((c[0] + 1, c[1]), (c[0] - 1, c[1]), (c[0], c[1] + 1), (c[0], c[1] - 1))))}, keep=set(h))
    stair(H, (6, 11), (12, 11))
    H.fixed += [("c_rh_bigstump", 16, 4, h[(16, 4)], 0), ("c_rh_drumfall", 17, 8, h[(17, 8)], 1), ("c_rh_conefall", 3, 16, h[(3, 16)], 0)]
    H.fixed += [("c_th_pillar", x, z, 2, 0) for x, z in ((9, 9), (12, 9), (9, 12)) if (x, z) in pit] + [("c_rh_rib", 11, 12, 2, 0)]
    block_rect(H, 15, 3, 17, 5)
    H.block += [(x, z) for x, z in ((9, 9), (12, 9), (9, 12), (11, 12)) if (x, z) in pit]
    rh_connect(H)
    return rh_overgrow(H, name, (10, 18), [("c_grave", 3, 8, 0), ("c_grave", 4, 9, 1), ("c_grave", 2, 12, 0), ("broken_wall_high", 3, 2, 0), ("broken_wall_mid", 6, 3, 0),
                    ("broken_wall_mid", 18, 9, 1), ("broken_wall_low", 18, 12, 1), ("c_scree_a", 15, 8, 0), ("c_scree_b", 8, 16, 1), ("c_boulder_a", 6, 17, 0),
                    ("c_brazier", 8, 5, 0), ("c_th_stump", 3, 5, 0), ("c_cart", 16, 17, 1), ("c_woodstack", 17, 15, 0)], pit | {(x, z) for x in range(4, 17) for z in range(4, 17)})


@plan("cross", "ruined_hill", 2, "The Double Ring")
def double_ring(s, name):
    """A hillfort of two rings climbing to a ruined keep: an outer bank, a dry moat, an inner bank, the yard on top where the four roads
    meet. Each ring's crest carries a broken wall with a gap at every road; the roads climb a level a tile and cross the moat on a
    causeway. Owner, 2026-12-15: not a gallery of arches (that was an old scene); the rings must read."""
    H = new_plan(6)
    H.fixed = []

    def d(x, z):
        wx, wz = rvs_warp(name, x, z, 0.6, 4)
        return math.hypot(wx - 10, (wz - 10) * 1.05)

    def lv(r):
        return 17 if r <= 3.2 else 14 if r <= 5.4 else 5 if r <= 6.7 else 11 if r <= 9.3 else 8

    road = {}
    for r in range(0, 11):
        for c in ((10 + r, 10), (10 - r, 10), (10, 10 + r), (10, 10 - r)):
            if 0 <= c[0] < W and 0 <= c[1] < W:
                road[c] = min(17, 8 + max(0, 9 - r))                                     # a level a tile from the edge to the yard
    h, floor = ground(s, road, lambda x, z: lv(d(x // 2 * 2 + 1, z // 2 * 2 + 1)), keep=set(road))
    finish(H, h, road, floor, {c: Blocks.STONE for c in h if c not in floor and 5.0 <= d(*c) <= 9.8}, keep=set(h))
    walls = []
    for r, mid in ((8.6, "broken_wall_mid"), (4.6, "broken_wall_high")):                  # a broken wall along each crest, gaps at the roads
        for i in range(48):
            a = i / 48 * 2 * math.pi
            x, z = round(10 + r * math.cos(a)), round(10 + r * 1.0 * math.sin(a))
            if 0 <= x < W and 0 <= z < W and abs(x - 10) > 1 and abs(z - 10) > 1 and (x, z) not in walls and M.hsh(name, "w", i, int(r)) % 5:
                walls.append((x, z))
                H.fixed.append((mid if M.hsh(name, "m", x, z) % 3 else "broken_wall_low", x, z, h[(x, z)], 0 if abs(math.sin(a)) > 0.7 else 1))
    H.block += walls
    H.fixed += [("c_rh_bigstump", 11, 8, h[(11, 8)], 0), ("c_rh_tower", 3, 4, h[(3, 4)], 0), ("c_rh_stump", 16, 16, h[(16, 16)], 0)]
    block_rect(H, 10, 7, 12, 9)
    block_rect(H, 2, 3, 4, 5)
    block_rect(H, 15, 15, 17, 17)
    rh_connect(H)
    return rh_overgrow(H, name, (10, 18), [("c_scree_a", 17, 12, 0), ("c_scree_b", 18, 6, 1), ("c_brazier", 8, 12, 0), ("c_brazier", 12, 12, 0), ("c_th_drums", 8, 8, 0),
                    ("c_cart", 3, 12, 1), ("c_wreck", 16, 3, 2), ("c_grave", 2, 16, 0), ("c_grave", 3, 17, 1), ("c_rh_fallen", 6, 15, 2), ("c_rh_drumfall", 14, 5, 1)],
                    {(x, z) for x in range(5, 16) for z in range(5, 16)})


@plan("cross", "ruined_hill", 3, "The Hanging Gardens")
def hanging_gardens(s, name):
    """A palace garden, ruined: the four roads are sunken lanes cut through terraced hills that rise on every side, tier on tier (8, 11, 14, 16) to
    four hanging gardens in the corners, each of a different kind: a belvedere, a drowned cistern, a vine court, a fallen gallery. Arches span the
    lanes. Owner picked it, 2026-12-15, after 'the whole scene terraced' and 'push the idea further'."""
    H = new_plan(6)
    H.fixed = []
    road = path([(10, 0), (10, 4), (9, 7), (10, 10)], [(0, 10), (5, 11), (10, 10)], [(20, 10), (15, 9), (10, 10)], [(10, 10), (11, 14), (10, 20)], level=8)
    lane_c = list(road)

    def zone(x, z):
        wx, wz = rvs_warp(name, x // 2 * 2 + 1, z // 2 * 2 + 1, 0.9, 4)
        dr = min(math.hypot(wx - a, wz - b) for a, b in lane_c)
        return 8 if dr <= 1.6 else 11 if dr <= 4.3 else 14 if dr <= 7.0 else 16

    h, floor = ground(s, road, zone, keep=set(road))
    finish(H, h, road, floor, {c: Blocks.STONE for c in h if c not in floor and h[c] >= 11}, keep=set(h))
    for pts in (((11, 6), (19, 6)), ((11, 7), (19, 7)), ((9, 5), (1, 5)), ((9, 4), (1, 4)), ((11, 15), (19, 15)), ((11, 14), (19, 14)), ((9, 16), (1, 16)), ((9, 15), (1, 15)), ((11, 4), (19, 4)), ((11, 17), (19, 17)), ((9, 19), (1, 19)), ((9, 1), (1, 1))):
        stair(H, *pts)
    H.fixed += [("c_lv_pavilion", 19, 1, h[(19, 1)], 0), ("c_th_arch", 10, 3, 8, 1), ("c_th_arch", 10, 17, 8, 1), ("c_th_arch", 4, 10, 8, 0), ("c_th_arch", 16, 10, 8, 0),
                ("c_pond", 2, 2, h[(2, 2)], 0), ("c_well", 11, 12, 8, 0)]
    H.block += [(x, z) for x in range(18, 21) for z in range(0, 3)] + [(11, 12), (1, 2), (2, 2), (3, 2)]
    rh_connect(H, hint=(10, 10), cap=30)
    used = {(f[1], f[2]) for f in H.fixed} | set(H.block) | set(H.way)
    for (x, z), lv in sorted(H.h.items()):                                              # the vaulted arcade at the foot of each terrace face, facing the lane
        if lv == 8 and (x, z) not in used and 1 <= x < W - 1 and 1 <= z < W - 1 and (x * 3 + z * 5) % 4 == 0:
            for yaw, (dx, dz) in enumerate(((0, -1), (1, 0), (0, 1), (-1, 0))):
                if H.h.get((x + dx, z + dz), 0) == 11 and (x + dx, z + dz) not in H.way:
                    H.fixed.append(("c_cm_arcade", x, z, 8, yaw))
                    H.block.append((x, z))
                    break
    ponds = [("c_pond", x, z, 0) for x, z in ((2, 1), (3, 1), (4, 1), (1, 2), (3, 3), (2, 3))]
    return rh_overgrow(H, name, (10, 18), ponds + [("c_brazier", 8, 8, 0), ("c_brazier", 12, 9, 0), ("c_grave", 7, 5, 0), ("c_lv_hedge", 15, 18, 0), ("c_lv_hedge", 17, 18, 0), ("c_flowers_a", 16, 18, 0)], {c for c in h if h[c] != 8})


# ------------------------------------------------------------------------------------------------- river valley and lavender grove crossroads
# Picks by the owner 2026-12-15 after a reference hunt: river B (braided channels), C (lock basin), F (flood causeway); grove E (dry-stone
# terraces), L (limestone gorge), N (sinkhole bowl, "i like the reference images"). Stage 2 blockouts.
# Owner, 2026-12-16, on the first two rounds: "too samey, all of them turn into towns and villages, this is path, it focuses on the
# environment; flat; templated". So: no buildings, one natural landform a scene, winding roads that change level, water that falls in
# steps. Measured against the approved path scenes before they are shown.
AROUND = ((0, -1, 0), (-1, 0, 3), (0, 1, 2), (1, 0, 1))
FALLS = (3, 4, 5, 6, 7, 8, 9, 15, 16, 17, 27)


def graded(*runs):
    """Roads as {cell: level} through (x, z, level) points: the level runs evenly between them. The first run wins where they meet."""
    out = {}
    for pts in runs:
        for a, b in zip(pts, pts[1:]):
            leg = list(lane([a[:2], b[:2]], [0]))
            n = max(len(leg) - 1, 1)
            assert abs(b[2] - a[2]) <= n, (a, b)
            for i, c in enumerate(leg):
                out.setdefault(c, a[2] + round((b[2] - a[2]) * i / n))
    return out


def wild(s, H, name, road, zone, water_at, rock=15, bridge=Blocks.STONE, arch=(), fine=False):
    """The ground of a landscape crossing. `water_at` wins over the road's verge, so banks come up to the path; where the road itself meets
    water it goes over on a bridge of living rock three tiles wide (or planks), the water running on beneath it."""
    keep_dry = set(s.reserved)
    near = {}
    for c in sorted(grow(set(road), 1) | keep_dry):
        rc = min(road, key=lambda r: (abs(r[0] - c[0]) + abs(r[1] - c[1]), r))
        near[c] = road[rc]
    wet = {(x, z): water_at(x, z) for x in range(W) for z in range(W) if water_at(x, z) and (x, z) not in keep_dry}
    if bridge is None:                                                                   # a broken ridge of stones, no bridge: some of its verge has gone under
        wet = {c: lv for c, lv in wet.items() if c not in road and (c not in near or M.hsh(name, "gone", *c) % 5 < 3)}
        near = {c: lv for c, lv in near.items() if c not in wet}
    solid = set(road) - set(arch)                                                         # `arch`: road cells left open underneath, where the ground joins another way
    deck = {c: near[c] for c in near if c in wet and near[c] - wet[c] >= 2} if bridge is not None else {}
    for c in [c for c in wet if c in near and c not in deck]:                            # water as high as the path: the path wins
        del wet[c]
    under = {c: lv for c, lv in wet.items() if c not in solid}                           # the middle lane stands on solid rock: exits must join on the ground
    h = {(x, z): under.get((x, z), near.get((x, z), None)) for x in range(W) for z in range(W)}
    h = {c: zone(*c) if lv is None else lv for c, lv in h.items()}
    h = h if fine else merge(h, set(near) | set(wet))                                   # fine: one-tile cracks and pillars are the point
    finish(H, h, road, {c: 0 for c in near}, {}, keep=set(h))
    for c in h:
        lip = any(h[c] - h.get((c[0] + dx, c[1] + dz), h[c]) >= 3 for dx, dz, _ in AROUND)
        H.skin[c] = Blocks.STONE if c in wet or h[c] >= rock and lip or any((c[0] + dx, c[1] + dz) in wet for dx, dz, _ in AROUND) else Blocks.GRASS
    for c, lv in road.items():
        if any(road.get((c[0] + dx, c[1] + dz), lv) != lv for dx, dz, _ in AROUND):
            H.skin[c] = Blocks.STONE
    for lv in sorted(set(wet.values())):
        water_cells(H, h, {c for c in wet if wet[c] == lv and c not in deck}, (), "c_pc_water%d" % lv)
    for c, lv in deck.items():
        if c in solid:
            if bridge == Blocks.WOOD:
                H.skin[c] = Blocks.WOOD
                H.fixed.append(("c_lv_deck", c[0], c[1], lv, 0))
            continue
        edge = min([9] + [abs(c[0] - x) + abs(c[1] - z) for x, z in near if (x, z) not in wet])
        for k in range(1 if bridge == Blocks.WOOD else max(1, 4 - edge)):                # the rock arch: thick at its feet, thin at mid span
            if lv - k >= wet[c] + 2 or k == 0:
                H.cubes.append((c[0], lv - k, c[1], Blocks.ROAD if k == 0 and c in road and bridge != Blocks.WOOD else bridge))
        H.fixed.append(("c_pc_water%d" % wet[c], c[0], c[1], 1, 0))
        if bridge == Blocks.WOOD:
            H.fixed.append(("c_lv_deck", c[0], c[1], lv, 0))
            H.fixed += [("c_lv_rail", c[0], c[1], lv, yaw) for dx, dz, yaw in AROUND if (c[0] + dx, c[1] + dz) not in near]
    H.way |= set(deck)
    H.walk = set(deck) - solid
    H.planks = set(deck)
    foam = []
    for (x, z), lv in sorted(wet.items()):                                               # a sheet of water at every step down
        for dx, dz, yaw in AROUND:
            up = wet.get((x + dx, z + dz), 0)
            if up - lv >= 3:
                fall = max(f for f in FALLS if f <= up - lv)
                H.fixed.append(("c_lv_fall%d" % fall, x, z, lv, yaw))
                foam.append((x, z))
    H.ats += [("c_froth_rock", x, z, wet[(x, z)]) for x, z in foam[::2] if (x, z) not in deck]
    H.deck = deck
    return h, under


def wild_river(H, name, wet, arena, bare=(), every=3, clear=(), thin=1):
    """Woods by height, ferns and flowers, reeds and rocks at the water, ledges along the tall faces."""
    H = rv_turn(H, name, arena, wet, [], set(bare) | set(clear))
    H.props = [p for p in H.props if (p[1], p[2]) not in bare]
    trees = ("cliff_pine", "c_tree_tall", "c_tree_broad", "c_tree_young")             # thin > 1: one tree in `thin` kept, so the landform reads
    H.props = [p for p in H.props if p[0] not in trees or M.hsh(name, "thin", p[1], p[2]) % thin == 0]
    H.ats = [p for p in H.ats if (p[1], p[2]) not in H.deck]
    H.tree_every = 10 ** 6
    bedding(H, name)
    return H


def wild_grove(H, name, wet, arena, bare=(), clear=(), aisle=lambda x, z: x % 4 == 3, cypress=2):
    lavender_slopes(H, name, set(wet), set(bare), set(clear), aisle)
    H.ats = [p for p in H.ats if (p[1], p[2]) not in H.deck]
    H.props = [p for p in H.props if p[0] != "cypress" or M.hsh(name, "thin", p[1], p[2]) % cypress == 0]
    H.arena = arena
    H.tree, H.tree_every, H.tree_top, H.pine_keep = "cypress", 10 ** 6, 40, 9
    H.reeds = []
    bedding(H, name)
    return H


def trails(H, wet, cap=6):
    """Flights up to the biggest ledges the roads do not reach; the water and the hollow under a bridge are no way through."""
    closed = set(wet) | set(H.walk)
    H.block += closed
    way, H.way = H.way, H.way - closed
    rh_connect(H, cap=cap)
    H.way = way
    H.block = [c for c in H.block if c not in closed]


def story(H, name, wet, things, lilies=()):
    """Small signs of people, each on the nearest free level tile; lilies on the still pools named by level."""
    stairs = {c for pts in getattr(H, "stairs", []) for c in lane(list(pts), [0] * (len(pts) - 1))}
    for model, x, z, yaw in things:
        used = set(H.block) | H.way | set(wet) | set(H.walk) | stairs | {(p[1], p[2]) for p in H.props}
        free = [c for c in H.h if c not in used and 1 <= c[0] <= 19 and 1 <= c[1] <= 19 and sum(H.h.get((c[0] + i, c[1] + j)) == H.h[c] for i, j, _ in AROUND) >= 2]
        c = min(free, key=lambda c: (abs(c[0] - x) + abs(c[1] - z), c))
        H.props.append((model, c[0], c[1], yaw))
    H.ats += [("c_vb_lily", c[0], c[1], wet[c]) for c in sorted(wet) if wet[c] in lilies and c not in H.walk and M.hsh(name, "lily", *c) % 7 == 0]


def put_hero(H, model, x, z, r, lift=0, yaw=0):
    H.fixed.append((model, x, z, H.h[(x, z)] + lift, yaw))
    H.block += [(x + i, z + j) for i in range(-r, r + 1) for j in range(-r, r + 1) if (x + i, z + j) in H.h and (x + i, z + j) not in H.way]


@plan("cross", "river_valley", 1, "The Braided Channels")
def braided_channels(s, name):
    """A river breaks off the north-west wall, fans out over a shelf and comes apart into three threads that part and meet again round
    gravel islands, dropping a step at a time to the south-east. The roads hop the threads on planks."""
    H = new_plan(5)
    H.fixed = []
    J = (12, 9, 11)
    road = graded([(10, 0, 15), (12, 4, 13), J], [(0, 10, 11), (6, 10, 11), J], [(20, 10, 9), (16, 11, 10), J], [(10, 20, 6), (9, 16, 7), (11, 13, 9), J])

    def water_at(x, z):
        if z <= 1:
            return 19 + 4 if False else None
        if z <= 4:
            return 19 if 2 <= x <= 6 else None
        if z <= 8:
            return 10 if 1 + (z > 6) * 0 <= x <= 7 + (z > 6) and not (x == 4 and z >= 7) else None
        a = 2.6 + .9 * math.sin(z * .7)
        b = 7.6 + (z - 9) * .98 + .7 * math.sin(z * .9)
        c = 11.5 - (z - 13) * .95
        if abs(x - a) <= 1.1 or abs(x - b) <= 1.2 or z >= 14 and abs(x - c) <= 1.0:
            return 7 if z <= 13 else 3
        return None

    def zone(x, z):
        wx, wz = rvs_warp(name, x, z, 1.5, 5)
        if z <= 1 and x <= 7:
            return 27 if x in (0, 1, 7) or wz < .2 and x < 3 else 24
        if x <= 1 and z <= 8:
            return 22 if z <= 5 else 15
        if x <= 8 and z <= 5:
            return 21
        if x >= 14 and z <= 8:                                                           # the east bluff, stepping down to the road
            return 26 if wx >= 18.5 and wz <= 3 else 22 if wx >= 17 and wz <= 5 else 18 if wz <= 6 else 13
        if z <= 13:
            return 13 if x >= 17 and z <= 13 and z > 11 else 9
        return 9 if wx >= 18.5 else 7 if wx <= 1 else 5

    h, wet = wild(s, H, name, road, zone, water_at, bridge=Blocks.WOOD)
    H.fixed += [("c_lv_fall5", x, 2, 19, 0) for x in range(2, 7)]
    for c in H.h:                                                                        # gravel bars
        if H.h[c] in (5, 9) and c not in H.way and c not in wet and c[0] <= 17 and c[1] >= 11:
            H.skin[c] = Blocks.DRY if M.hsh(name, "bar", c[0] // 2, c[1] // 2) % 3 else Blocks.GRASS
    H.fixed += [("c_boulder_big", 7, 15, 3, 1), ("c_logjam", 14, 16, 3, 1)]
    trails(H, wet)
    story(H, name, wet, [("c_woodstack", 12, 13, 0), ("c_boulder_b", 6, 12, 0), ("c_f_rack", 5, 18, 0), ("c_boulder_b", 17, 18, 1), ("c_wf_shrine", 14, 9, 0)])
    return wild_river(H, name, wet, (15, 14), clear={(x, z) for x in range(2, 9) for z in range(5, 9)} | {c for c in h if c[0] >= 13 and c[1] <= 8 and M.hsh(name, "glade", c[0] // 3, c[1] // 3) % 2})


@plan("cross", "river_valley", 2, "The Lock Basin")
def lock_basin(s, name):
    """Nature's own lock: a rockfall dammed the valley and a still lake stands behind it, brim full. The west road walks the crest of the
    dam; the water bursts through beneath it and goes down a giant's stair of pools to the valley floor."""
    H = new_plan(5)
    H.fixed = []
    J = (8, 10, 17)
    road = graded([(10, 0, 19), (8, 4, 18), J], [(20, 10, 17), J], [(0, 10, 13), (3, 9, 15), J], [(10, 20, 7), (7, 18, 9), (5, 14, 13), J])

    def water_at(x, z):
        x = 20 - x                                                                       # drawn lake-west, turned to the east
        if z <= 8:
            return 15 if ((x - 4.5) / 5.4) ** 2 + ((z - 5) / 3.9) ** 2 <= 1 else None
        if z <= 11:
            return 15 if 3 <= x <= 6 else None
        if z <= 13:
            return 11 if 2 <= x <= 8 else None
        if z <= 15:
            return 7 if 3 <= x <= 10 - (z == 14) else None
        return 3 if ((x - 5) / 5.4) ** 2 + ((z - 18) / 3.4) ** 2 <= 1 or z >= 19 and 1 <= x <= 6 else None

    def zone(x, z):
        x = 20 - x
        wx, wz = rvs_warp(name, x, z, 1.6, 5)
        if z <= 2 and x <= 9:
            return 28 if wx <= 2.5 else 24 if x <= 7 else 21
        if x <= 9 and z <= 8:
            return 17
        if x >= 14 and z <= 8:
            return 29 if wx >= 18 and wz <= 4 else 25 if wx >= 16.5 and wz <= 6 else 21
        if x <= 2 and z <= 13:
            return 13 if z >= 12 else 17
        if z <= 13 and x <= 12:
            return 13
        if z <= 15:
            return 9 if x <= 13 else 11
        return 5 if x <= 12 else 7 if wx <= 17.5 else 11

    h, wet = wild(s, H, name, road, zone, water_at)
    H.fixed += [("c_lv_fall9", x, min(z for a, z in wet if a == x), 15, 0) for x in (15, 16)]
    H.fixed += [(m, x, z, h[(x, z)], y) for m, x, z, y in (("c_boulder_big", 11, 11, 0), ("c_boulder_big", 18, 11, 1), ("c_boulder_big", 10, 12, 2),
                ("c_boulder_a", 15, 13, 1), ("c_boulder_big", 16, 18, 1), ("c_boulder_a", 13, 15, 0))]
    H.props += [("c_tree_willow", x, z, 0) for x, z in ((2, 14), (4, 18), (1, 18))]
    H.fixed.append(("c_boat", 13, 6, 16, 1))
    trails(H, wet)
    story(H, name, wet, [("c_woodstack", 8, 12, 0), ("c_f_rack", 12, 16, 1), ("c_wf_shrine", 7, 9, 0), ("c_boulder_b", 4, 12, 0), ("c_boulder_b", 8, 16, 0)], (15,))
    return wild_river(H, name, wet, (4, 12), clear={(x, z) for x in range(9, 20) for z in range(9, 20)} | {(x, z) for x in range(0, 6) for z in range(13, 21) if (x, z) not in ((2, 14), (4, 18), (1, 18))})


@plan("cross", "river_valley", 3, "The Flood Causeway")
def flood_causeway(s, name):
    """A wood the river took back: snags and root islands stand in still water, one giant still alive on its islet, and the old road is a
    crooked ridge of stones barely clear of the flood. The flood comes off a broken bluff in the north-east."""
    H = new_plan(5)
    H.fixed = []
    J = (11, 10, 5)
    road = graded([(10, 0, 9), (8, 4, 6), J], [(0, 10, 7), (4, 12, 5), J], [(20, 10, 7), (16, 8, 5), J], [(10, 20, 7), (10, 18, 6), (14, 16, 5), J])
    isles = ((4.5, 16.5, 2.9, 6), (15, 12, 1.5, 5), (4, 7, 1.7, 5), (12.5, 4, 1.4, 5), (18.5, 14.5, 2.2, 8))

    def water_at(x, z):
        if z <= 2 and x in (15, 16):
            return 19
        if z <= 4 and 14 <= x <= 17:
            return 11
        if zone(x, z) == 3 and (x <= 9 and z >= 10):                              # the flood keeps only the south-west (owner 2027-01-01)
            return 3

    def zone(x, z):
        wx, wz = rvs_warp(name, x, z, 1.5, 4)
        if x >= 13 and z <= 6:                                                           # the bluff the flood comes over
            e = (20 - wx) * .55 + wz
            lv = 28 if x >= 18 and e <= 3.5 else 23 if e <= 5 else 17 if e <= 6.6 else 12 if e <= 7.6 else 3
            return max(lv, 21) if z <= 2 and x in (14, 17) else max(lv, 13) if z <= 4 and x in (13, 18) else lv
        if x <= 5 and z <= 4:
            return 18 if wx + wz <= 3 else 13 if wx + wz <= 5.5 else 8 if wx + wz <= 7 else 3
        if x >= 17 and z >= 17:
            return 15 if wx >= 19 else 11
        for cx, cz, r, lv in isles:
            if math.hypot(wx - cx, wz - cz) <= r:
                return lv
        return 3 if (x <= 9 and z >= 10) else 4                                   # the drained wood floor

    h, wet = wild(s, H, name, road, zone, water_at, bridge=None)
    for c in H.way:
        H.skin[c] = Blocks.STONE
    put_hero(H, "c_lv_greattree", 4, 16, 1)
    open_water = [c for c in sorted(wet) if wet[c] == 3 and c not in H.deck and all(abs(c[0] - w[0]) + abs(c[1] - w[1]) > 1 for w in H.way) and math.hypot(c[0] - 4, c[1] - 16) > 3.5]
    for c in open_water:
        k = M.hsh(name, "snag", *c) % 17
        inner = 2 <= c[0] <= 18 and 2 <= c[1] <= 18
        if k <= 1 and inner:
            H.fixed.append(("c_tree_dead", c[0], c[1], 3, M.hsh(name, "sy", *c) % 4))
        elif k == 2 and inner:
            H.fixed.append(("c_tree_dead", c[0], c[1], 3, M.hsh(name, "sy", *c) % 4))
        elif k == 3:
            H.fixed.append(("c_vb_lily", c[0], c[1], 3, 0))
        elif k == 4 and inner and c[0] >= 12:
            H.fixed.append(("c_tree_willow", c[0], c[1], 3, 0))
    H.fixed += [("c_dv_beam", 7, 8, 3, 0), ("c_dv_beam", 8, 13, 3, 1), ("c_boat", 6, 12, 2, 1)]
    trails(H, wet)
    story(H, name, wet, [("c_wf_shrine", 12, 12, 0), ("c_boulder_b", 18, 16, 0), ("c_boulder_b", 15, 12, 0)], (3,))
    return wild_river(H, name, wet, (13, 11), clear={(x, z) for x in range(2, 8) for z in range(13, 20)} | grow(set(road), 2))


@plan("cross", "lavender_grove", 1, "The Dry-Stone Terraces")
def drystone_terraces(s, name):
    """One whole hillside bent like an amphitheatre round a dew pond: curving dry-stone walls climb ring on ring to a bare crag in the
    north-east, each ring its own crop, and one thin spring falls over every wall in turn on its way down to the pond."""
    H = new_plan(5)
    H.fixed = []
    J = (11, 12, 11)
    road = graded([(10, 0, 21), (12, 4, 18), (12, 8, 14), J], [(20, 10, 15), (16, 13, 13), J], [(0, 10, 10), (5, 9, 11), J], [(10, 20, 8), (12, 17, 9), J])
    rings = ((3.0, 5), (5.0, 8), (7.0, 11), (9.2, 15), (11.6, 19), (14.2, 23), (99, 28))

    def zone(x, z):
        wx, wz = rvs_warp(name, x, z, .4, 8)
        r = math.hypot((wx - 6) * .7, (wz - 15) * 1.08)
        if wx < 6:
            r -= (6 - wx) * .7                                                           # the bowl opens to the south-west
        if wz > 15:
            r -= (wz - 15) * .75
        return next(lv for lim, lv in rings if r <= lim)

    spring = {z: 5.6 + .9 * math.sin(z * .6) - (z < 6) * .25 * (6 - z) for z in range(1, 15)}

    def water_at(x, z):
        if ((x - 6) / 2.5) ** 2 + ((z - 15.4) / 2.0) ** 2 <= 1:
            return 3
        if z in spring and 0 <= x - round(spring[z]) <= 1:
            lv = zone(round(spring[z]), z)
            return next(w for w in (19, 15, 11, 8, 3) if w <= lv)
        return None

    h, wet = wild(s, H, name, road, zone, water_at, rock=0, bridge=Blocks.WOOD)
    walls = {c for c in h if any(h[c] - h.get((c[0] + dx, c[1] + dz), h[c]) >= 2 for dx, dz, _ in AROUND)}   # the wall heads stay bare stone
    free = [c for c in sorted(h) if c not in H.way and c not in wet and c not in walls and 1 < min(abs(c[0] - w[0]) + abs(c[1] - w[1]) for w in H.way)]
    trails(H, wet)
    stairs = {c for pts in getattr(H, "stairs", []) for c in lane(list(pts), [0] * (len(pts) - 1))}
    for c in sorted(h):                                                                  # dry-stone facing, so each ring reads as one wall
        for dx, dz, yaw in AROUND:
            up = (c[0] + dx, c[1] + dz)
            drop = h.get(up, 0) - h[c]
            if 3 <= drop <= 12 and not {c, up} & (stairs | set(H.walk) | set(wet)):
                H.fixed.append(("c_lv_face%d" % drop, c[0], c[1], h[c], yaw))
    free = [c for c in free if c not in stairs]
    vines = {c for c in free if h[c] in (8, 19)}
    H.fixed += [("c_rv_vinerow", c[0], c[1], h[c], 0) for c in sorted(vines) if c[1] % 2 == 0]
    H.props += [("c_vb_fruittree", c[0], c[1], 0) for c in free if h[c] in (11, 23) and (c[0] + 2 * c[1]) % 5 == 0]
    story(H, name, wet, [("c_hives", 3, 12, 0), ("c_hives", 4, 12, 0), ("c_cart", 14, 12, 1), ("c_f_sacks", 9, 14, 0), ("c_f_rack", 15, 16, 0), ("c_woodstack", 3, 18, 0)], (3,))
    H = wild_grove(H, name, wet, (7, 11), bare=vines | walls, clear={c for c in h if h[c] < 22})
    H.reeds = [c for c in sorted(grow({c for c in wet if wet[c] == 3}, 1) - set(wet)) if c in h and M.hsh(name, "rd", *c) % 2 == 0]
    return H


@plan("cross", "lavender_grove", 2, "The Limestone Gorge")
def limestone_gorge(s, name):
    """The river has sawn the plateau in two. It enters high in the west, drops through its own gorge and leaves far below in the
    south-east; two bridges of living rock are all that is left of the roof it once ran under, and the roads cross on them."""
    H = new_plan(5)
    H.fixed = []
    J = (8, 14, 16)
    road = graded([(10, 0, 20), (9, 4, 19), (10, 9, 17), J], [(0, 10, 18), (3, 13, 16), J], [(20, 10, 18), (16, 12, 17), J], [(10, 20, 13), (8, 17, 15), J], [(9, 4, 19), (13, 5, 19), (18, 7, 18), (18, 10, 18)])
    mid = lambda x: 4.5 + .55 * x + 1.5 * math.sin(x * .55)

    def gap(x, z):
        return abs(z - mid(x)) * .86

    def water_at(x, z):
        if gap(x, z) > (1.5 if x < 6 else 2.8 if x < 15 else 3.3):
            return None
        return 15 if x < 3 else 10 if x < 7 else 3

    def zone(x, z):
        wx, wz = rvs_warp(name, x, z, 1.4, 5)
        north = z < mid(x)
        g = abs(wz - mid(wx)) * .86
        if g <= 4.1 and x >= 11 and not north:
            return 6
        if north:
            far = mid(wx) - wz
            if x >= 13:
                return 29 if wx >= 17.5 and wz <= 4 else 25 if wz <= 5.5 else 21
            return 27 if x <= 6 and wz <= 2 else 22 if far >= 4 else 19
        return 15 if wx <= 5 else 13 if wz <= 16.5 else 10 if wx <= 14 else 7

    h, wet = wild(s, H, name, road, zone, water_at, rock=5, arch={c for c in road if c[0] >= 11 and c[1] >= 10})
    trails(H, wet)
    story(H, name, wet, [("c_wf_shrine", 6, 12, 0), ("c_hives", 3, 17, 0), ("c_hives", 4, 17, 0), ("c_f_rack", 6, 18, 0), ("c_f_sacks", 10, 17, 0), ("c_cart", 2, 15, 1), ("c_boulder_b", 15, 5, 0)])
    for c in sorted(wet):
        if M.hsh(name, "gr", *c) % 12 == 0 and c not in H.deck:
            H.fixed.append(("c_boulder_a", c[0], c[1], wet[c], M.hsh(name, "gy", *c) % 4))
    return wild_grove(H, name, wet, (6, 17), bare={c for c in h if h[c] in (7, 9) and gap(*c) < 4}, cypress=3)


@plan("cross", "lavender_grove", 3, "The Sinkhole Bowl")
def sinkhole_bowl(s, name):
    """The field fell in. A round shaft twelve levels deep with a green pool at the bottom; a brook that used to cross the field now pours
    over its lip; a great tree that went down with the turf still grows there, its crown level with the lavender. The west road crosses on
    the one rib of rock that held."""
    H = new_plan(5)
    H.fixed = []
    J = (14, 9, 15)
    C, R = (7.2, 13.2), 5.7
    road = graded([(10, 0, 19), (13, 4, 17), J], [(0, 10, 17), (3, 10, 16), (11, 10, 15), J], [(20, 10, 12), (17, 10, 14), J], [(10, 20, 10), (14, 17, 12), J], [(1, 10, 17), (1, 16, 14), (4, 19, 12), (10, 19, 11)])

    def d(x, z):
        return math.hypot(x - C[0], z - C[1])

    def water_at(x, z):
        if d(x, z) <= 3.6 and math.hypot(x - 10.4, z - 14.4) > 1.5:
            return 3
        if d(x, z) <= R and z <= 10 and 5 <= x <= 7:
            return 3
        if z <= 8 and x in (5, 6) and z >= 4 or z in (3, 4) and 3 <= x <= 6:
            return 19
        return None

    def zone(x, z):
        wx, wz = rvs_warp(name, x, z, 1.4, 5)
        if math.hypot(x - 10.4, z - 14.4) <= 1.5:
            return 5
        if d(x, z) <= R:                                                                 # ledges winding down the shaft
            a = (math.atan2(z - C[1], x - C[0]) + math.pi) / (2 * math.pi)
            return 5 if a < .25 else 11 if a < .45 else 8 if a < .7 else 5
        if z <= 2 and x <= 8:
            return 28 if wx <= 3.5 else 24
        if x <= 2 and z <= 8:
            return 24 if z <= 5 else 20
        if x <= 8 and z <= 8:
            return 20
        if x >= 16 and z <= 8:
            return 22 if wx >= 18 and wz <= 4 else 18
        if x <= 12 and z <= 12:
            return 17 if z <= 9 else 15
        if x >= 15:
            return 12 if wz <= 13 else 9 if wz <= 17 else 6
        return 14 if x <= 2 and z <= 16 else 10

    h, wet = wild(s, H, name, road, zone, water_at, rock=5, arch={c for c in road if c[1] <= 11 and 2 <= c[0] <= 12})
    H.fixed += [("c_lv_fall5", x, 3, 19, 0) for x in (3, 4)]
    put_hero(H, "c_lv_greattree", 10, 14, 1)
    trails(H, wet)
    story(H, name, wet, [("c_hives", 17, 13, 0), ("c_hives", 18, 13, 0), ("c_cart", 16, 8, 1), ("c_f_rack", 17, 17, 0), ("c_f_sacks", 15, 11, 0), ("c_wf_shrine", 13, 7, 0)], (3,))
    shaft = {c for c in h if d(*c) <= R}
    for c in sorted(shaft):
        if c not in wet and c not in H.way and c not in H.block:
            H.ats.append((("c_wf_ferns", "c_fern")[M.hsh(name, "sf", *c) % 2], c[0], c[1], h[c]))
    return wild_grove(H, name, wet, (16, 12), bare=shaft, cypress=3)




# Dead ends, 2026-12-19: one exit, north. The road arrives at something; the owner let me pick, mixing in a new idea where one was weak.
def open_ends(H):
    """A jetty or a broken span reads as a walk, not a box: rails along its sides only."""
    H.fixed = [f for f in H.fixed if not (f[0] == "c_lv_rail" and f[4] in (0, 2))]


@plan("end", "river_valley", 1, "The Washed-Out Bridge")
def washed_out_bridge(s, name):
    """A gorge cuts the map east to west. The river comes in off a ledge in the east as a falls and runs deep below. The road comes down
    the north rim to a timber bridge whose middle span went in a flood: its stub stops in mid air, the far stub faces it from the south
    rim, and the fallen timbers lie in the water. A goat path goes down to a shingle bench and the stones of a ford."""
    H = new_plan(5)
    H.fixed = []
    road = graded([(10, 0, 19), (8, 4, 18), (9, 8, 16), (10, 11, 16)])

    def water_at(x, z):
        lo = 10 + (x * 3 // 7) % 2 - (x > 13)
        hi = 16 + (x % 5 == 2) - (x <= 3)
        if not lo <= z <= hi:
            return None
        return 13 if x >= 18 else 3

    def zone(x, z):
        wx, wz = rvs_warp(name, x, z, 1.4, 5)
        if wz >= 17:                                                                     # the far rim, lower: the gorge shows over it
            return 14 if wx <= 4 or wx >= 17 else 12 if wz >= 19 else 10
        if z >= 8 and x <= 6:                                                            # the shingle bench, low on the north bank
            return 5 if z >= 9 else 9
        if x >= 16 and z <= 9:
            return 25 if wz <= 4 else 21
        if x <= 4 and z <= 6:
            return 23
        return 17 if z <= 7 else 16

    h, wet = wild(s, H, name, road, zone, water_at, bridge=Blocks.WOOD, arch={c for c in road if c[1] >= 11})
    H.fixed += [("c_lv_deck", 10, z, 16, 0) for z in (15, 16, 17) if (10, z) in wet]         # the far stub
    H.fixed += [("c_lv_fall9", 17, z, 3, 1) for z in range(11, 17) if wet.get((18, z)) == 13 and wet.get((17, z)) == 3]
    open_ends(H)
    H.ats += [("c_dv_beam", 9, 14, 3), ("c_dv_beam", 11, 15, 3), ("c_logjam", 12, 13, 3), ("c_boulder_a", 6, 13, 3), ("c_boulder_a", 7, 14, 3), ("c_froth_rock", 16, 13, 3)]
    trails(H, wet, cap=12)
    story(H, name, wet, [("c_woodstack", 12, 9, 0), ("c_boulder_b", 4, 10, 0), ("c_cart", 13, 6, 1)])
    return wild_river(H, name, wet, (11, 6), clear={(x, z) for x in range(7, 14) for z in range(8, 12)}, thin=3)


@plan("end", "river_valley", 2, "The Reed Lake")
def reed_lake(s, name):
    """A still mountain lake fills the south of the map between two tall bluffs. The road winds down through the pines on the north slope
    and goes out on a plank jetty; a stream drops off the west bluff in two steps, reeds fringe the shallow east shore, a pine islet
    stands off the jetty."""
    H = new_plan(5)
    H.fixed = []
    road = graded([(10, 0, 17), (12, 4, 15), (8, 8, 11), (11, 11, 7), (11, 13, 5), (11, 17, 5)])

    def water_at(x, z):
        if x <= 3 and 5 <= z <= 7:
            return 15                                                                    # the stream on the west bluff
        if x <= 4 and z == 8 or x == 4 and 8 <= z <= 10:
            return 11
        d = ((x - 10.5) / 7.2) ** 2 + ((z - 16) / 5.6) ** 2
        if d <= 1 and not ((x - 14) ** 2 + (z - 15) ** 2 <= 2.2):                         # the lake, less the islet
            return 3
        return None

    def zone(x, z):
        wx, wz = rvs_warp(name, x, z, 1.6, 5)
        if wx <= 3.5:
            return 27 if wz <= 4 else 19 if wz <= 11 else 23
        if wx >= 17:
            return 26 if wz <= 6 else 22 if wz <= 13 else 15
        if (x - 14) ** 2 + (z - 15) ** 2 <= 2.2:
            return 7
        if z >= 12:
            return 5 if x >= 12 else 7
        return 17 if z <= 3 else 13 if z <= 7 else 9

    h, wet = wild(s, H, name, road, zone, water_at, bridge=Blocks.WOOD, arch={c for c in road if c[1] >= 14})
    H.fixed += [("c_lv_fall9", 4, 10, 3, 0) if wet.get((4, 11)) == 3 else ("c_lv_fall5", 4, 9, 11, 0)]
    H.fixed += [("c_boat", 8, 18, 3, 1)]
    open_ends(H)
    trails(H, wet, cap=12)
    story(H, name, wet, [("c_f_rack", 14, 11, 0), ("c_boulder_b", 6, 11, 0), ("c_woodstack", 13, 6, 0)], (3,))
    H = wild_river(H, name, wet, (12, 9), clear={(x, z) for x in range(9, 16) for z in range(9, 13)}, thin=3)
    H.reeds = [c for c in sorted(grow(set(wet), 1) - set(wet)) if c in h and c[0] >= 13 and h[c] <= 7 and c not in H.way and M.hsh(name, "rd", *c) % 2 == 0]
    return H


@plan("end", "river_valley", 3, "The Crag Island")
def crag_island(s, name):
    """The river swings round in a tight loop and leaves a crag standing in it: a rock island far taller than its banks, pines on its
    crown. The road comes down the north bank, crosses on a plank footbridge and winds once round the crag up to the lookout on top."""
    H = new_plan(5)
    H.fixed = []
    road = graded([(10, 0, 11), (10, 3, 8), (11, 5, 6), (11, 8, 7), (15, 10, 10), (16, 14, 13), (13, 18, 16), (9, 15, 19), (9, 12, 21), (12, 12, 23)])

    def water_at(x, z):
        r = math.hypot(x - 12, z - 13.5)
        return 3 if 5.5 <= r <= 7.8 or z >= 6 and z <= 9 and (x <= 2 or x >= 19) else None

    def zone(x, z):
        wx, wz = rvs_warp(name, x, z, 1.0, 4)
        r = math.hypot(wx - 12, wz - 13.5)
        if r < 5.5:
            return 23 if r <= 2.3 else 18 if r <= 4 else 11
        if wx <= 3.5:
            return 26 if wz <= 9 else 21                                             # the west bluff
        if z <= 4:
            return 9 if x >= 15 else 15 if x <= 7 else 13
        return 5 if r <= 9 or wx >= 17 else 9

    h, wet = wild(s, H, name, road, zone, water_at, bridge=Blocks.WOOD, arch={c for c in road if water_at(*c)})
    trails(H, wet, cap=12)
    story(H, name, wet, [("c_boulder_b", 7, 7, 0), ("c_woodstack", 14, 5, 0), ("c_boat", 4, 13, 0), ("c_brazier", 13, 12, 0)], (3,))
    open_ends(H)
    H.props += [("cliff_pine", x, z, 0) for x, z in ((11, 14), (13, 14), (12, 15), (10, 13)) if (x, z) not in H.way]
    return wild_river(H, name, wet, (9, 7), clear={(x, z) for x in range(7, 14) for z in range(5, 10)}, thin=3)


def seg_d(x, z, pts):
    """Distance from (x, z) to a polyline."""
    best = 99
    for (ax, az), (bx, bz) in zip(pts, pts[1:]):
        dx, dz = bx - ax, bz - az
        t = max(0, min(1, ((x - ax) * dx + (z - az) * dz) / float(dx * dx + dz * dz)))
        best = min(best, math.hypot(x - ax - t * dx, z - az - t * dz))
    return best


@plan("end", "deep_forest", 1, "The Blind Gully")
def blind_gully(s, name):
    """A gully cut deep into the forest plateau winds south and stops dead at a wall of mossy rock. A stream falls off the plateau into
    a pool at its foot, ferns in the spray. The road follows the gully floor down to the pool; benches step up its walls."""
    H = new_plan(5)
    H.fixed = []
    line = [(10, 0), (9, 5), (12, 10), (9, 15), (10, 17)]
    road = graded([(10, 0, 16), (9, 5, 13), (12, 10, 9), (9, 15, 6), (10, 16, 6)])

    def water_at(x, z):
        if 8 <= x <= 12 and 16 <= z <= 18 and math.hypot(x - 10, z - 17) <= 2.3:
            return 3
        return 19 if 9 <= x <= 11 and z >= 19 else None

    def zone(x, z):
        wx, wz = rvs_warp(name, x, z, 1.0, 4)
        d = seg_d(wx, wz, line)
        if z >= 20:
            return 20                                                                   # the head wall: the gully is closed at the front
        floor = 16 - round(10 * min(z, 16) / 16)
        if d <= 2.4 or z >= 16 and math.hypot(x - 10, z - 18) <= 3.4:
            return floor
        if d <= 3.6:
            return floor + 4
        return (26 if wx <= 6 else 23) if wz <= 14 else 20

    h, wet = wild(s, H, name, road, zone, water_at)
    trails(H, wet, cap=12)
    story(H, name, wet, [("c_wf_shrine", 12, 17, 2), ("c_boulder_b", 8, 12, 0), ("c_woodstack", 9, 3, 0)], (3,))
    H.ats += [("c_wf_ferns", x, z, h[(x, z)]) for x, z in sorted(h) if 15 <= z <= 19 and (x, z) not in wet and (x, z) not in H.way and h[(x, z)] <= 8 and M.hsh(name, "fern", x, z) % 2 == 0]
    H.fixed += [("c_froth_rock", x, 17, 3, 0) for x in (9, 11) if wet.get((x, 17)) == 3]
    H.fixed += [("c_lv_fall16", x, 18, 3, 2) for x in (9, 10, 11) if wet.get((x, 18)) == 3 and wet.get((x, 19)) == 19]
    H.ats += [("c_wf_wallmoss", x, z, h[(x, z)]) for x, z in sorted(h) if h[(x, z)] >= 17 and M.hsh(name, "moss", x, z) % 5 == 0 and seg_d(x, z, line) <= 4.6]
    return wild_river(H, name, wet, (11, 9), clear={c for c in h if seg_d(c[0], c[1], line) <= 2.5}, thin=2)


@plan("end", "deep_forest", 2, "The Giant's Marbles")
def giants_marbles(s, name):
    """A hillside the ice left strewn with boulders the size of houses, every one furred with moss, the slope falling south. The road
    winds down between them; at the foot the two greatest lean on each other and the road ends in the cleft between them."""
    H = new_plan(5)
    H.fixed = []
    road = graded([(10, 0, 15), (12, 3, 14), (8, 7, 12), (11, 11, 10), (10, 14, 8), (10, 16, 7)])
    stones = ((3, 3, 2.8, 8), (16, 3, 3.0, 9), (5, 9, 2.2, 6), (16, 9, 2.0, 5), (2, 13, 2.5, 7), (17, 14, 1.8, 5), (6, 13, 1.6, 4),
              (14, 6, 1.5, 4), (3, 19, 2.0, 5), (7.0, 17.0, 3.0, 12), (13.4, 16.6, 3.2, 14))   # the last two lean together over the road's end

    def base(x, z):
        return 15 - round(9 * z / 20) + (2 if x <= 4 and z <= 10 else 0)

    def zone(x, z):
        best = base(x, z)
        for sx, sz, r, up in stones:
            d = math.hypot(x - sx, z - sz)
            if d <= r:                                                                  # a dome: steep sides, round top
                best = max(best, base(x, z) + round(up * (1 - (d / r) ** 3)))
        return best

    h, wet = wild(s, H, name, road, zone, lambda x, z: None)
    for c in h:
        if h[c] - base(*c) >= 3:
            H.skin[c] = Blocks.STONE
    trails(H, wet, cap=12)
    story(H, name, wet, [("c_woodstack", 13, 9, 0), ("c_f_rack", 7, 4, 0)])
    tops = [(round(sx), round(sz)) for sx, sz, r, up in stones if r >= 1.8 and (round(sx), round(sz)) in h and (round(sx), round(sz)) not in H.way]
    H.fixed += [("c_boulder_big", x, z, h[(x, z)], M.hsh(name, "by", x, z) % 4) for x, z in tops]
    H.block += tops
    H.ats += [("c_gt_moss", x, z, h[(x, z)]) for x, z in sorted(h) if H.skin.get((x, z)) == Blocks.STONE and M.hsh(name, "moss", x, z) % 3 == 0]
    return wild_river(H, name, wet, (10, 9), clear={c for c in h if H.skin.get(c) == Blocks.STONE}, thin=4)


@plan("end", "deep_forest", 3, "The Fire Scar")
def fire_scar(s, name):
    """A long ridge across the map that the fire ran up from the south one dry summer: the south face is black snags over ash and new
    bracken, the north side kept its pines. The road climbs the north slope to the crest and follows it east to the bare summit
    where the fire stopped."""
    H = new_plan(5)
    H.fixed = []
    crest = lambda x: 12 + 2 * math.sin(x * .35)
    road = graded([(10, 0, 12), (8, 4, 13), (7, 9, 15), (10, 12, 18), (14, 11, 21), (16, 12, 23)])

    def zone(x, z):
        wx, wz = rvs_warp(name, x, z, 1.0, 4)
        top = 14 + round(10 * x / 20)
        d = wz - crest(wx)
        if d >= 0:                                                                      # south: the burnt face, short and steep
            return max(3, top - 4 * int(d / 1.8 + .5))
        return max(9, top - 3 * int(-d / 3.2 + .5))                                     # north: long pine terraces

    h, wet = wild(s, H, name, road, zone, lambda x, z: None)
    trails(H, wet, cap=12)
    story(H, name, wet, [("c_boulder_big", 17, 11, 0), ("c_woodstack", 6, 5, 1)])
    H = wild_river(H, name, wet, (8, 7), clear={c for c in h if c[0] >= 14 and abs(c[1] - crest(c[0])) <= 2}, thin=2)
    burnt = lambda x, z: z > crest(x) + 1
    H.props = [("c_tree_dead", p[1], p[2], p[3]) if burnt(p[1], p[2]) and p[0] in ("cliff_pine", "c_tree_tall", "c_tree_broad", "c_tree_young") else p
               for p in H.props]
    for c in h:
        if burnt(*c) and H.skin.get(c) == Blocks.GRASS:
            H.skin[c] = Blocks.DRY
    return H


def wild_ruin(H, name, wet, arena, props=(), clear=(), thin=3):
    rh_overgrow(H, name, arena, list(props), set(clear) | set(wet))
    trees = ("cliff_pine", "c_tree_tall", "c_tree_broad", "c_tree_young", "c_tree_dead")   # one in `thin` kept: open hill, the landform reads
    H.props = [p for p in H.props if p[0] not in trees or (p[1], p[2]) not in clear and M.hsh(name, "thin", p[1], p[2]) % thin == 0]
    H.tree_every = 10 ** 6
    H.ats = [p for p in H.ats if (p[1], p[2]) not in H.deck]
    return H


@plan("end", "ruined_hill", 1, "The Old Barrow")
def old_barrow(s, name):
    """An older people's long barrow on the hill's shoulder: a grassed mound in a ring ditch, a kerb of stones at its foot, rain standing
    in the west ditch. The road crosses the ditch on its causeway and runs into the mound's cut to the stone door, and ends there."""
    H = new_plan(5)
    H.fixed = []
    road = graded([(10, 0, 13), (9, 4, 11), (10, 8, 9), (11, 12, 9)])

    def mound(x, z):
        return ((x - 11) / 5.5) ** 2 + ((z - 15.5) / 4.2) ** 2

    def water_at(x, z):
        return None                                                                     # a dry ditch: no water model at its level

    def zone(x, z):
        wx, wz = rvs_warp(name, x, z, 0.8, 4)
        e = mound(x, z)
        if e <= 1:
            return 9 + round(10 * (1 - e) ** .8)                                       # a great dome in even steps
        if e <= 1.6:
            return 6
        if math.hypot(wx - 2.5, wz - 9) <= 2.6:                                         # a lesser mound
            return 13
        if wz <= 6:
            return 20 if wx <= 5 else 17 if wx >= 15 else 15
        return 7 if wz >= 19 else 8

    h, wet = wild(s, H, name, road, zone, water_at)
    kerb = [(x, z) for x, z in sorted(h) if 0.85 <= mound(x, z) <= 1.0 and (x, z) not in H.way and (x, z) not in ((10, 13), (12, 13)) and (x + z) % 2 == 0]
    H.fixed += [("c_t_stone_a" if M.hsh(name, "k", x, z) % 2 else "c_t_stone_b", x, z, h[(x, z)], M.hsh(name, "ky", x, z) % 4) for x, z in kerb]
    H.block += kerb
    H.fixed += [("c_df_menhir", 10, 13, h[(10, 13)], 0), ("c_df_menhir", 12, 13, h[(12, 13)], 0)]
    H.block += [(10, 13), (12, 13)]
    H.fixed.append(("c_boulder_big", 11, 15, h[(11, 15)], 1))
    H.block.append((11, 15))
    trails(H, wet, cap=12)
    story(H, name, wet, [("c_brazier", 13, 10, 0), ("c_boulder_b", 6, 7, 0)])
    return wild_ruin(H, name, wet, (10, 6), clear={c for c in h if mound(*c) <= 1.6})


@plan("end", "ruined_hill", 2, "The Landslip")
def landslip(s, name):
    """Half the hill let go one wet spring and took the castle's south side with it: a raw scarp cuts across the map, the stubs of the
    wall stand right on its lip, and a fan of earth and dressed stone spills down below. The road comes along the top and stops at
    the edge."""
    H = new_plan(5)
    H.fixed = []
    road = graded([(10, 0, 20), (9, 4, 20), (11, 9, 20)])
    lip = lambda x: 7 + x * .35 + 1.5 * math.sin(x * .5)                             # the scarp runs on a slant, deeper bite in the east

    def zone(x, z):
        wx, wz = rvs_warp(name, x, z, 1.0, 4)
        d = wz - lip(wx)
        if d <= 0:
            return 23 if wx <= 4 and wz <= 6 else 20
        bump = M.hsh(name, "fan", x // 2, z // 2) % 3
        return max(5, 13 - 3 * int(d / 2.4)) + bump                                    # the fan in slumped steps

    h, wet = wild(s, H, name, road, zone, lambda x, z: None)
    for c in h:
        if c[1] > lip(c[0]):
            H.skin[c] = Blocks.DRY if M.hsh(name, "earth", *c) % 3 else Blocks.STONE
    stubs = [(x, round(lip(x) - .6)) for x in (2, 5, 7, 15, 18)]
    H.fixed += [("c_rh_stump", x, z, h[(x, z)], 0) for x, z in stubs if (x, z) in h]
    H.block += [c for c in stubs if c in h]
    fan = [c for c in sorted(h) if c[1] > lip(c[0]) + 2 and M.hsh(name, "blk", *c) % 9 == 0]
    H.fixed += [("c_dam_rubble" if M.hsh(name, "r", *c) % 2 else "c_boulder_a", c[0], c[1], h[c], M.hsh(name, "ry", *c) % 4) for c in fan]
    H.block += fan
    trails(H, wet, cap=12)
    story(H, name, wet, [("c_cart", 13, 5, 1), ("c_woodstack", 6, 6, 0)])
    return wild_ruin(H, name, wet, (10, 5), clear={c for c in h if c[1] > lip(c[0])})


@plan("end", "ruined_hill", 3, "The Beacon Tor")
def beacon_tor(s, name):
    """A granite tor stands over the moor, stacks of rounded rock on its crown. The road winds round its west flank and climbs the south
    face to the beacon platform on top, its fire-basket cold, a ring of fallen stones round it."""
    H = new_plan(5)
    H.fixed = []
    road = graded([(10, 0, 11), (7, 4, 12), (5, 9, 14), (6, 14, 17), (10, 17, 20), (13, 16, 22), (14, 13, 25)])
    stacks = ((17, 8, 1.6, 4), (11, 9, 1.3, 3), (17, 16, 1.4, 3))

    def zone(x, z):
        wx, wz = rvs_warp(name, x, z, 1.0, 4)
        r = math.hypot(wx - 14, wz - 12.5)
        quad = (wx > 14) + 2 * (wz > 12.5)
        lv = 25 + (4, 1, 6, 2)[quad] * (r > 1.3) if r <= 3.4 else 19 if r <= 5.0 else (11 if wz <= 6 else 9 if wz <= 17 else 7)   # stacks round the beacon
        for sx, sz, sr, up in stacks:
            if math.hypot(x - sx, z - sz) <= sr:
                lv = max(lv, 17 + up)
        return lv

    h, wet = wild(s, H, name, road, zone, lambda x, z: None)
    for c in h:
        if h[c] >= 17:
            H.skin[c] = Blocks.STONE
    H.fixed += [("c_brazier", 15, 12, h[(15, 12)], 0)]
    H.block += [(15, 12)]
    ring = [(x, z) for x, z in ((13, 11), (16, 11), (16, 13), (15, 14), (13, 14)) if (x, z) in h and (x, z) not in H.way]
    H.fixed += [("c_t_stone_a" if k % 2 else "c_t_stone_b", x, z, h[(x, z)], k % 4) for k, (x, z) in enumerate(ring)]
    H.block += ring
    trails(H, wet, cap=12)
    story(H, name, wet, [("c_woodstack", 13, 12, 0), ("c_boulder_b", 8, 12, 0)])
    return wild_ruin(H, name, wet, (7, 8), clear={c for c in h if h[c] >= 17}, thin=5)


@plan("end", "cliff_terraces", 1, "The Ledge Road")
def ledge_road(s, name):
    """A mountain wall fills the west. The road was cut into its face as a shelf, sheer rock above and sheer drop below, and runs south
    along it to a spur of rock thrust out over the valley: the lookout, where it ends. Terraces of pasture step down to the valley floor."""
    H = new_plan(5)
    H.fixed = []
    road = graded([(10, 0, 17), (9, 5, 18), (10, 10, 19), (11, 14, 20), (13, 17, 20)])

    def zone(x, z):
        wx, wz = rvs_warp(name, x, z, 1.0, 4)
        face = 8 - .12 * z + .8 * math.sin(z * .6)
        if wx <= face:
            return (27 if wz <= 11 else 24) + 2 * (M.hsh(name, "crag", x // 2, z // 2) % 3)   # broken crags, not a table; 31 is the top layer
        if (x - 13) ** 2 / 9 + (z - 17) ** 2 / 6 <= 1:                                   # the spur
            return 20
        d = wx - face
        return 15 if d <= 4.5 else 11 if d <= 7.5 else 7 if d <= 10 else 5

    h, wet = wild(s, H, name, road, zone, lambda x, z: None, rock=11)
    trails(H, wet, cap=12)
    story(H, name, wet, [("c_brazier", 14, 18, 0), ("c_boulder_b", 15, 6, 0), ("c_woodstack", 17, 12, 0)])
    H.fixed += [("c_lv_rail", x, z, lv, 1) for (x, z), lv in sorted(road.items()) if z <= 13 and h.get((x + 1, z), lv) <= lv - 3 and (x + 1, z) not in road]
    return wild_river(H, name, wet, (16, 8), clear={c for c in h if (c[0] - 13) ** 2 / 9 + (c[1] - 17) ** 2 / 6 <= 1 or h[c] >= 25}, thin=5)


@plan("end", "cliff_terraces", 2, "Behind the Falls")
def behind_the_falls(s, name):
    """A stream runs across the high moor and leaps off a cliff into a deep pool. The road goes down the west side in long ramps and then
    in under the lip, along a shelf behind the curtain of water, and ends in the spray at the shelf's east end."""
    H = new_plan(5)
    H.fixed = []
    road = graded([(10, 0, 22), (7, 3, 20), (4, 7, 16), (4, 11, 12), (7, 10, 9), (10, 8, 8), (16, 8, 7)])

    def water_at(x, z):
        if 12 <= x <= 14 and z <= 6:
            return 19
        if 9 <= x <= 18 and 9 <= z <= 15 and not (x >= 17 and z >= 14):
            return 3
        return None

    def zone(x, z):
        wx, wz = rvs_warp(name, x, z, 1.0, 4)
        if z == 8 and 9 <= x <= 17:
            return 7                                                                    # the shelf behind the falls
        if x >= 9 and z <= 7:
            return 22 if z <= 6 else 24
        if wx <= 8.5:
            return 24 if wz <= 3 else 19 if wz <= 7 else 13 if wz <= 13 else 8
        if wx >= 18.5:
            return 20 if wz <= 12 else 12
        return 6 if wz >= 16 else 9

    h, wet = wild(s, H, name, road, zone, water_at)
    H.fixed += [("c_lv_fall16", x, 9, 3, 0) for x in (12, 13, 14)]
    H.ats += [("c_froth_rock", x, 10, 3) for x in (12, 14)]
    trails(H, wet, cap=12)
    story(H, name, wet, [("c_wf_shrine", 17, 8, 3), ("c_boulder_b", 6, 16, 0)], (3,))
    return wild_river(H, name, wet, (6, 13), clear={(x, 8) for x in range(9, 18)}, thin=3)


@plan("end", "cliff_terraces", 3, "The Scree Cirque")
def scree_cirque(s, name):
    """A bowl the ice scooped out of the mountain: sheer walls on three sides, aprons of scree at their feet, a cold tarn in the bottom,
    the bowl open to the south over its lip. The road comes over the north rim and zigzags down the scree to the tarn."""
    H = new_plan(5)
    H.fixed = []
    road = graded([(10, 0, 20), (13, 3, 18), (9, 5, 15), (13, 7, 12), (10, 9, 9), (10, 10, 8)])

    def water_at(x, z):
        return 3 if math.hypot(x - 10.5, z - 13.5) <= 3.0 else None

    def zone(x, z):
        wx, wz = rvs_warp(name, x, z, 1.1, 4)
        r = math.hypot(wx - 10.5, wz - 13.5)
        if wz >= 17.5 and r > 3.5:
            return 10 if 5 <= wx <= 15 else 13                                          # the lip
        if r <= 3.6:
            return 5
        if r <= 6:
            return 6 + 2 * int((r - 3.6) / .8)
        if r <= 8.3:
            return 14 + 2 * int((r - 6) / .8)
        return 29 if wx >= 12 else 24 if wx >= 4 else 20

    h, wet = wild(s, H, name, road, zone, water_at, rock=13)
    for c in h:
        r = math.hypot(c[0] - 10.5, c[1] - 13.5)
        if 3.6 < r <= 8.3 and c not in H.way:
            H.skin[c] = Blocks.STONE if M.hsh(name, "scree", *c) % 3 else Blocks.DRY
    scree = [c for c in sorted(h) if 4 < math.hypot(c[0] - 10.5, c[1] - 13.5) <= 8 and c not in H.way and M.hsh(name, "blk", *c) % 7 == 0]
    H.fixed += [("c_boulder_a" if M.hsh(name, "b", *c) % 2 else "c_boulder_b", c[0], c[1], h[c], M.hsh(name, "by", *c) % 4) for c in scree]
    H.block += scree
    trails(H, wet, cap=12)
    story(H, name, wet, [("c_wf_shrine", 13, 10, 0)], (3,))
    return wild_river(H, name, wet, (10, 9), clear={c for c in h if math.hypot(c[0] - 10.5, c[1] - 13.5) <= 8.3}, thin=6)


@plan("end", "lavender_grove", 1, "The Limestone Pavement")
def limestone_pavement(s, name):
    """The hill's top is bare limestone, split by rain into blocks with deep cracks between them, and the lavender grows only in the
    cracks, in purple lines. The pavement steps down twice and ends at a clean edge over the meadows; the road walks out to it."""
    H = new_plan(5)
    H.fixed = []
    road = graded([(10, 0, 19), (9, 4, 18), (10, 7, 15), (11, 11, 15), (10, 15, 14)])

    def top(x, z):
        wx, wz = rvs_warp(name, x, z, 1.0, 4)
        if wz >= 16.5 + 1.5 * math.sin(wx * .5):
            return 4 if wx >= 6 else 6                                                   # the meadow under the edge
        return 19 if wz <= 5 else 15

    def grike(x, z):
        jog = M.hsh(name, "jog", z // 3) % 2
        return (x + jog) % 3 == 0 and M.hsh(name, "cut", x, z // 2) % 4 or z % 4 == 2 and M.hsh(name, "xc", x // 2, z) % 3 == 0

    def zone(x, z):
        t = top(x, z)
        return t - 3 if t >= 15 and grike(x, z) else t

    h, wet = wild(s, H, name, road, zone, lambda x, z: None, rock=14, fine=True)
    clints = {c for c in h if h[c] >= 15 and c not in H.way and h[c] == top(*c)}
    for c in clints:
        H.skin[c] = Blocks.STONE
    trails(H, wet, cap=12)
    story(H, name, wet, [("c_tree_dead", 7, 9, 0), ("c_hives", 14, 18, 0), ("c_boulder_b", 12, 14, 0)])
    return wild_grove(H, name, wet, (10, 9), bare=clints)


@plan("end", "lavender_grove", 2, "The Red Gullies")
def red_gullies(s, name):
    """A clay hillside the rain has carved: deep rills run down it between knife-edged ribs, and where a stone capped the clay an earth
    pillar is left standing in the rill. Lavender holds the ribs' backs. The road comes down the broadest rib and ends where it breaks off."""
    H = new_plan(5)
    H.fixed = []
    road = graded([(10, 0, 24), (11, 4, 21), (10, 8, 18), (11, 12, 15), (10, 14, 13)])
    rills = (5.0, 15.5)
    pillars = ((5, 9), (15, 7), (16, 14), (4, 15))

    def zone(x, z):
        wx, wz = x, z
        base = 24 - 4 * int((z + 1) / 5) + (3 if x >= 13 else 0)                        # broad benches, not a stair per row
        if wz >= 15.5 and 8 <= wx <= 13:
            return base - 4                                                             # the rib breaks off here
        d = min(abs(wx + 1.2 * math.sin(wz * .35 + r) - r) for r in rills)
        if (x, z) in pillars:
            return base + 1
        return base - 6 if d <= 1.2 else base - 3 if d <= 2.4 else base

    h, wet = wild(s, H, name, road, zone, lambda x, z: None, rock=30, fine=True)
    for c in h:
        if c not in H.way:
            H.skin[c] = Blocks.DRY if M.hsh(name, "clay", *c) % 4 else Blocks.STONE
    trails(H, wet, cap=12)
    story(H, name, wet, [("c_boulder_b", 13, 15, 0), ("c_woodstack", 8, 4, 0)])
    return wild_grove(H, name, wet, (10, 7), bare={c for c in h if h[c] < 24 - 4 * int((c[1] + 1) / 5) + (3 if c[0] >= 13 else 0) - 1})


@plan("end", "lavender_grove", 3, "The Bee Bluff")
def bee_bluff(s, name):
    """A crumbling ochre bluff curls round the north-east; wild bees hive in its face and the keeper's skeps stand on the talus at its
    foot. Below, a bowl of lavender in curved rows. The road comes down the west slope, round the bowl, and ends at the hives."""
    H = new_plan(5)
    H.fixed = []
    road = graded([(10, 0, 16), (7, 4, 14), (5, 9, 12), (7, 13, 10), (11, 13, 10), (14, 11, 11)])

    def zone(x, z):
        wx, wz = rvs_warp(name, x, z, 1.2, 4)
        r = math.hypot(wx - 19, wz - 2)
        if r <= 8.2:
            return 27 if r <= 5 else 23                                                 # the bluff
        if r <= 10.2:
            return 13                                                                   # the talus
        b = math.hypot(wx - 9, wz - 13)
        if b <= 5.5:
            return 8 + int(b / 2)                                                       # the bowl in rings
        return 16 if wx <= 4 and wz <= 10 else 14 if wz <= 8 else 12 if wz <= 16 else 8

    h, wet = wild(s, H, name, road, zone, lambda x, z: None, rock=20)
    for c in h:
        if math.hypot(c[0] - 19, c[1] - 2) <= 10.2:
            H.skin[c] = Blocks.DRY
    skeps = [(x, z) for x, z in ((14, 9), (15, 10), (13, 8), (16, 11), (12, 7)) if (x, z) in h and (x, z) not in H.way]
    H.fixed += [("c_hives", x, z, h[(x, z)], 1) for x, z in skeps]
    H.block += skeps
    trails(H, wet, cap=12)
    story(H, name, wet, [("c_f_rack", 12, 10, 0), ("c_cart", 6, 6, 1)])
    return wild_grove(H, name, wet, (8, 9), bare={c for c in h if math.hypot(c[0] - 19, c[1] - 2) <= 8.2})
if __name__ == "__main__":
    MS._out("showcase")
    for key in sorted(PLANS):
        if not sys.argv[1:] or key in sys.argv[1:]:
            make(key)
