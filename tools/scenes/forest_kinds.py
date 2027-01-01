"""Deep Forest room kinds (owner 2026-12-31: "do all", the Fields rooms' quality). Forest villages under giant trees, stockades and
clearings, built as the village scenes are; the camps are landmarks of the deep wood. Run: python tools/scenes/forest_kinds.py [name...]"""
import sys

from kinds_common import (plan, make, zones, level, box, house, piece, wares, hung, wall_ring, stakes, finish_town, path, fixed, gs_all, bunting, FR,
                          grove, crops, tufts, free, stair, block_rect, M, Blocks, PLANS)

from river_kinds import water, rails, WET  # noqa: E402

R = "deep_forest"
WOOD = ("cliff_pine", "c_tree_broad", "c_tree_tall", "c_tree_young", "cliff_pine")
FLOOR = ("c_fern", "c_wf_ferns", "c_fern", "c_flowers_a")


def giant(H, x, z, model="c_lv_greattree", r=1):
    """A giant tree on its own root mound: the trunk blocks, the crown spreads over the tiles round it."""
    piece(H, model, x, z, r, (x + z) % 4)


def palisade(H, name, cells, inside):
    """The timber stockade: a wall tile on every edge of `cells` facing out of `inside`."""
    for c in sorted(cells):
        if not free(H, c):
            continue
        out = [(dx, dz) for dx, dz in ((0, -1), (0, 1), (-1, 0), (1, 0)) if (c[0] + dx, c[1] + dz) not in inside]
        if out:
            fixed(H, "c_ct_wall", *c, 0 if out[0][1] else 1)
            H.block.append(c)


def woods(H, name, cells, every=3):
    """The deep wood, thickest at the room's rim, thin toward the middle so the place itself shows."""
    w, d = max(c[0] for c in H.h) + 1, max(c[1] for c in H.h) + 1
    rim = {c for c in cells if c[0] <= 2 or c[0] >= w - 3 or c[1] <= 2 or c[1] >= d - 3}
    grove(H, name, {c for c in rim if free(H, c)}, 4, WOOD, "wd")
    grove(H, name, {c for c in cells - rim if free(H, c)}, 9, WOOD, "wi")


FR.SIZES["forest_junction_1"] = (26, 26)   # owner 2026-12-31: towns at game scale on a village-size map, two red-roof houses


@plan("forest_junction_1", R, "junction", "The Oak Green", "dusk")
def oak_green(H, name, s):
    """The roads meet on the green of a forest village, and on the green stands the great oak the village is named for, its crown
    over half the room; the road bends round its roots. The shop and a forester's cottage face the green from their banks, the
    woodpile and the axe stump by the lane; the deep wood presses in behind. Tiers: the lane (5), the green (6), the house banks
    (7), the wood (8)."""
    def rule(x, z):
        r = ((x - 13) ** 2 + (z - 12) ** 2) ** 0.5
        return 6 if r < 7.5 else 7 if r < 11 else 8
    zones(H, name, rule, 1.3)
    path(H, [(13, 25), (13, 19), (8, 17), (8, 8), (13, 6), (13, 0)], [5, 6, 6, 6, 6, 8])
    fixed(H, "c_fo_crown_oak", 15, 12, 0)
    block_rect(H, 14, 11, 16, 13)
    level(H, box(13, 10, 17, 14), 6)
    gs_all(H, [
        ("c_gs_house_shop", 4, 11, 3, 7), ("c_gs_cottage", 21, 13, 1, 7),       # both face the green
        ("c_gs_logs", 17, 18, 0, None), ("c_gs_stump", 11, 10, 0, 6), ("c_gs_cart", 17, 7, 0, None), ("c_gs_well", 9, 21, 0, None),
        ("c_gs_brazier", 18, 11, 0, 6), ("c_gs_casks", 17, 4, 0, None), ("c_gs_washing", 3, 16, 0, 7),
    ])
    bunting(H, 8, 15, 0)
    woods(H, name, {c for c in H.h if H.h[c] >= 8}, 2)
    tufts(H, name, {c for c in H.h if free(H, c)}, 3, "garden", FLOOR)
    H.boulders = False
    H.arena = (11, 13)


FR.SIZES["forest_junction_2"] = (26, 26)


@plan("forest_junction_2", R, "junction", "The Stockade Gate", "dusk")
def stockade_gate(H, name, s):
    """The foresters' stockade where the roads meet: the timber wall rings the village with a gate tower over the road at each end;
    inside, the headman's hall on its mound, the shop and a cottage facing the street across the yard, hides drying by the wall;
    outside, the wood comes to the ditch. Tiers: the ditch (5), the outside (6), the yard (7), the hall mound (10)."""
    def rule(x, z):
        if 2.5 <= x <= 23.5 and 2.5 <= z <= 22.5:
            return 10 if (x < 9 and z < 9) else 7
        return 5 if (1.5 <= x <= 24.5 and 1.5 <= z <= 23.5) else 6
    zones(H, name, rule, 0.4)
    path(H, [(13, 25), (13, 23), (13, 2), (13, 0)], [6, 7, 7, 6])
    yard = {c for c in H.h if H.h[c] in (7, 10)}
    ring = {c for c in yard if any((c[0] + dx, c[1] + dz) not in yard for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1)))}
    palisade(H, name, ring - set(H.way) - set(H.verge), yard)
    for z, yaw in ((22, 0), (3, 0)):
        fixed(H, "c_hf_gatetower", 13, z, yaw)
    piece(H, "c_hf_hall", 5, 5, 1)
    stair(H, (11, 6), (8, 6))
    gs_all(H, [
        ("c_gs_house_shop", 18, 8, 1, 7), ("c_gs_cottage", 18, 17, 1, 7),       # doors to the street
        ("c_gs_logs", 8, 17, 0, 7), ("c_gs_cart", 9, 13, 0, 7), ("c_gs_well", 19, 12, 0, 7), ("c_gs_brazier", 10, 9, 0, 7),
        ("c_gs_weaponrack", 5, 20, 0, 7), ("c_gs_hides", 5, 13, 0, 7), ("c_gs_crates", 21, 4, 0, 7),
    ])
    hung(H, [("c_hk_banner", 12, 21, 2), ("c_hk_banner", 14, 21, 2)])
    woods(H, name, {c for c in H.h if H.h[c] == 6}, 2)
    tufts(H, name, {c for c in H.h if free(H, c)}, 3, "garden", FLOOR)
    H.boulders = False
    H.arena = (10, 15)


FR.SIZES["forest_shop_1"] = (26, 26)


@plan("forest_shop_1", R, "shop", "The Woodcutters' Market", "dusk")
def woodcutters_market(H, name, s):
    """The sawmill (owner 2026-12-31 remake, from Pinterest: a timber water sawmill on a forest stream, its overshot wheel fed
    by a flume on trestles, a log pond full of floating timber, a timber yard of stacked boards). A stream comes down out of
    the wood from the north, is caught in the flume and turns the sawmill's wheel, then opens into the log pond where the
    felled trunks float waiting for the saw, and runs out south-west past a log jam. The road comes up from the south through
    the timber yard, past the mill's open side and the shop, and out north into the wood. Tiers: the stream and pond (3),
    the mill floor (4), the yard (5), the banks (6-7), the wood (8)."""
    def rule(x, z):
        if x >= 22 or (z >= 22 and x >= 17) or z <= 1 or (x <= 3 and z <= 10):
            return 8                                                   # the clearing ringed by the wood
        if z >= 21 or x <= 0:
            return 6
        return 5
    zones(H, name, rule, 1.2)
    path(H, [(13, 25), (13, 19), (17, 15), (17, 4), (13, 2), (13, 0)], [6, 5, 5, 5, 6, 7])
    stream = set(box(5, 0, 7, 11)) | set(box(1, 12, 9, 19)) | set(box(2, 20, 4, 25))
    stream -= set(box(5, 2, 7, 2)) | set(box(2, 23, 4, 23))                # two plank fords over the stream
    wet = water(H, name, stream, lilies=0)
    for c in box(8, 6, 14, 10):
        H.h[c], H.skin[c] = 4, Blocks.STONE
    fixed(H, "c_gs_sawmill", 11, 8, 0, lv=4)
    block_rect(H, 8, 6, 14, 10)
    for x, z, yaw in ((3, 14, 0), (6, 13, 1), (2, 17, 1), (5, 16, 0), (8, 15, 0), (7, 18, 1)):
        H.fixed.append(("c_gs_floatlog", x, z, WET + 1, yaw))
    H.fixed.append(("c_logjam", 3, 21, WET, 1))
    rails(H, {c for c in H.h if H.h[c] == 5 and c[0] <= 10}, wet)
    for c in box(5, 2, 7, 2) + box(2, 23, 4, 23):
        H.h[c], H.skin[c] = 5, Blocks.ROAD
    stair(H, (21, 12), (24, 12))                                      # up into the wood
    stair(H, (16, 24), (19, 24))
    gs_all(H, GS_WOOD)
    bunting(H, 13, 22, 0)
    s.interact += [("trader", (15, 12)), ("recruiter", (12, 17))]
    for x, z in ((9, 3), (12, 4), (15, 3), (20, 3)):                   # the felling: stumps left at the wood's edge
        if free(H, (x, z)):
            piece(H, "c_gs_stump", x, z, 0, 0)
    wood = {c for c in H.h if H.h[c] >= 8 or (H.h[c] == 6 and c[0] <= 1)}
    grove(H, name, {c for c in wood if free(H, c)}, 2, WOOD, "wd")      # a close wood, the clearing cut out of it
    grove(H, name, {c for c in wood if free(H, c)}, 1, ("c_fern", "c_wf_ferns", "c_fern", "c_tree_young"), "ug")   # undergrowth, no bare lawn
    tufts(H, name, {c for c in H.h if free(H, c)}, 3, "garden", FLOOR)
    H.boulders = False
    H.arena = (14, 14)


GS_WOOD = [
    ("c_gs_house_shop", 20, 8, 1, 5), ("c_gs_cottage", 20, 18, 1, 5),                            # doors to the road
    ("c_gs_logs", 11, 13, 0, 5), ("c_gs_logs", 10, 3, 0, 5),        # the timber yard
    ("c_gs_boards", 14, 15, 0, 5), ("c_gs_boards", 12, 18, 0, 5), ("c_gs_boards", 11, 19, 0, 5), ("c_gs_boards", 3, 11, 1, 6),
    ("c_gs_logs", 21, 3, 1, 5), 
    ("c_gs_stump", 9, 17, 0, 5), ("c_gs_stall", 15, 22, 0, 6), ("c_gs_stall_cloth", 9, 22, 0, 6),
    ("c_gs_crates", 20, 13, 0, 5), ("c_gs_well", 21, 23, 0, 6),
]


FR.SIZES["forest_shop_2"] = (26, 26)


@plan("forest_shop_2", R, "shop", "The Three Giants", "dusk")
def three_giants(H, name, s):
    """The forest market under the three giants: three great trees stand in a triangle on their root mounds, the stalls in their
    shade, lanterns lit at dusk; the shop and a cottage face the road from the banks round them; the road threads between the
    giants. Tiers: the market floor (6), the root mounds and the north and south banks (7), the east and west banks (8)."""
    def rule(x, z):
        for cx, cz in ((7, 7), (19, 9), (9, 18)):
            if (x - cx) ** 2 + (z - cz) ** 2 < 7:
                return 7
        if x < 2.5 or x > 23.5:
            return 8
        return 7 if z > 22 or z < 2 else 6
    zones(H, name, rule, 0.9)
    path(H, [(13, 25), (13, 21), (14, 14), (13, 8), (13, 0)], [7, 6, 6, 6, 7])
    for x, z in ((7, 7), (19, 9), (9, 18)):
        giant(H, x, z)
    gs_all(H, [
        ("c_gs_house_shop", 21, 17, 1, 6), ("c_gs_cottage", 4, 12, 3, 6),       # doors to the road
        ("c_gs_stall", 10, 11, 0, 6), ("c_gs_stall_cloth", 17, 13, 0, 6), ("c_gs_stall", 17, 5, 0, 6), ("c_gs_stall", 10, 4, 0, 6),
        ("c_gs_lantern", 15, 11, 0, 6), ("c_gs_lantern", 11, 16, 0, 6), ("c_gs_crates", 10, 14, 0, 6), ("c_gs_casks", 17, 21, 0, 6),
        ("c_gs_cart", 5, 21, 0, None), ("c_gs_logs", 4, 4, 0, None),
    ])
    bunting(H, 13, 5, 0)
    s.interact += [("trader", (12, 12)), ("recruiter", (16, 16))]
    woods(H, name, {c for c in H.h if H.h[c] >= 7 and (c[0] < 3 or c[0] > 22 or c[1] < 2 or c[1] > 22)}, 2)
    tufts(H, name, {c for c in H.h if free(H, c)}, 3, "garden", FLOOR)
    H.boulders = False
    H.arena = (12, 9)


FR.SIZES["forest_campfire_1"] = (26, 26)   # owner 2027-01-01: the campfires at game scale, as the towns


@plan("forest_campfire_1", R, "campfire", "The Hunters' Lodge", "dusk")
def hunters_lodge(H, name, s):
    """The hunters' lodge under the giant. A giant tree stands on its root mound in the east of the clearing and the hunters' tall
    lodge is built into its roots, antlers over the door; before it the fire with the deer on the spit, hides drying on their
    racks, the hunters' tents and their woodpile; a stream runs down the west side under the ferns and the wood closes in all
    round. The road comes up out of the wood from the south, through the clearing past the fire and out north.
    Tiers: the stream (3), the clearing (5), the lodge mound (7), the wood (9)."""
    def rule(x, z):
        if 2 <= x <= 3:
            return 3
        r = ((x - 12.5) ** 2 + (z - 12.5) ** 2) ** 0.5
        if r > 12:
            return 11
        if r > 10.5:
            return 9
        if (x - 19) ** 2 + (z - 13) ** 2 < 22 or (x - 7) ** 2 + (z - 6) ** 2 < 16:
            return 7
        return 5
    zones(H, name, rule, 1.0)
    path(H, [(13, 25), (13, 21), (11, 16), (11, 6), (13, 3), (13, 0)], [9, 5, 5, 5, 7, 9])
    wet = water(H, name, [c for c in H.h if H.h[c] == 3], lilies=0)
    giant(H, 19, 13)
    gs_all(H, [
        ("c_gs_house_tall", 6, 6, 0, 7), ("c_gs_antlers", 9, 10, 0, None),                           # the lodge on its mound
        ("c_gs_spit", 7, 13, 0, 5), ("c_gs_bench", 7, 16, 0, 5),                                      # the fire
        ("c_gs_hides", 17, 19, 0, 5), ("c_gs_hides", 21, 19, 0, 5), ("c_gs_tent", 18, 6, 3, None),    # under the giant
        ("c_gs_logs", 16, 22, 0, None), ("c_gs_weaponrack", 6, 20, 0, None),
    ])
    for x in (2, 3):                                                   # a plank over the stream
        H.h[(x, 13)], H.skin[(x, 13)] = 5, Blocks.WOOD
    s.interact.append(("shrine", (9, 14)))
    woods(H, name, {c for c in H.h if H.h[c] >= 9}, 3)
    H.pine_keep = 10 ** 6
    H.arena = (9, 17)


FR.SIZES["forest_campfire_2"] = (26, 26)


@plan("forest_campfire_2", R, "campfire", "The Charcoal Burners", "dusk")
def charcoal_burners(H, name, s):
    """The charcoal burners' hollow. Four turf clamps smoulder round a sunken black floor cut into the wood, each with its ladder
    and rake and the billets leant round its foot; the burners' fire and tents are in the middle where they sit out the burn, the
    stacks of cut billets and a wagon of sacked charcoal by the road; the wood stands close on the banks, two giants over the
    hollow. The road drops into the hollow from the south and climbs out north. Tiers: the floor (5), the clamps' rings (5),
    the banks (7), the wood (9)."""
    def rule(x, z):
        r = ((x - 12.5) ** 2 + (z - 12.5) ** 2) ** 0.5
        return 5 if r < 9 else 7 if r < 10.5 else 9
    zones(H, name, rule, 1.3)
    path(H, [(13, 25), (13, 21), (13, 4), (13, 0)], [9, 5, 5, 9])
    for c in H.h:
        if H.h[c] == 5 and M.hsh(name, "blk", c[0] // 2, c[1] // 2) % 3:
            H.skin[c] = Blocks.DRY
    gs_all(H, [
        ("c_gs_clamp", 8, 7, 0, 5), ("c_gs_clamp", 18, 7, 1, 5), ("c_gs_clamp", 7, 17, 3, 5), ("c_gs_clamp", 18, 18, 2, 5),
        ("c_gs_spit", 9, 12, 0, 5), ("c_gs_bench", 9, 14, 0, 5),                                     # the burners' fire
        ("c_gs_tent", 18, 13, 3, 5), ("c_gs_logs", 4, 12, 1, None), ("c_gs_logs", 22, 11, 1, None),
        ("c_gs_cart", 16, 23, 0, None), ("c_gs_sacks", 10, 22, 0, None),
    ])
    giant(H, 4, 22)
    giant(H, 21, 3)
    s.interact.append(("shrine", (11, 12)))
    woods(H, name, {c for c in H.h if H.h[c] >= 7}, 2)
    H.pine_keep = 10 ** 6
    H.arena = (12, 16)


@plan("forest_rival_1", R, "rival_camp", "The Outlaw Stockade", "dusk")
def outlaw_stockade(H, name, s):
    """The rival's stockade on a forest knoll: a ring of sharpened timber round the knoll's top, a watch tower on stilts over it, tents
    and fires and racks inside under the banners; the road climbs the knoll through the two gates and the wood stands thick below.
    Tiers: the wood floor (5), the knoll's flanks (8), the stockade yard (10)."""
    def rule(x, z):
        r = ((x - 11) ** 2 + ((z - 10) * 1.2) ** 2) ** 0.5
        return 10 if r < 7 else 8 if r < 9 else 5
    zones(H, name, rule, 0.8)
    path(H, [(11, 20), (11, 15), (11, 5), (11, 0)], [5, 10, 10, 5])
    yard = {c for c in H.h if H.h[c] == 10}
    ring = {c for c in yard if any((c[0] + dx, c[1] + dz) not in yard for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1)))}
    palisade(H, name, ring - set(H.way) - set(H.verge), yard)
    stakes(H, [c for c in H.h if H.h[c] == 8 and M.hsh(name, "sk", *c) % 2 == 0], {c for c in H.h if H.h[c] >= 8})
    piece(H, "c_op_tower", 15, 8, 1)
    hung(H, [("c_hk_banner", 10, 15, 2), ("c_hk_banner", 12, 15, 2), ("c_hk_banner", 10, 5, 0), ("c_hk_banner", 12, 5, 0)])
    wares(H, [("c_gq_tent", 7, 8, 1), ("c_t_hidetent", 7, 12, 1), ("c_gq_tent", 14, 12, 3), ("c_wt_ashes", 9, 10, 0), ("c_f_rack", 13, 7, 0),
              ("c_f_crates", 8, 14, 0), ("c_woodstack", 14, 14, 0), ("c_brazier", 13, 10, 0)])
    woods(H, name, {c for c in H.h if H.h[c] == 5}, 2)
    tufts(H, name, {c for c in H.h if free(H, c)}, 3, "garden", FLOOR)
    H.arena = (10, 10)


@plan("forest_rival_2", R, "rival_camp", "The Sunken Hollow", "dusk")
def sunken_hollow(H, name, s):
    """The rival camps in a sunken hollow of the deep wood: a bowl ringed by root-bound banks and giant trees, the only ways down the
    road's two cuttings, stakes along the rim, the tents and fires on the hollow's floor under banners strung between the roots.
    Tiers: the hollow (4), the root banks (8), the rim wood (11)."""
    def rule(x, z):
        r = ((x - 11) ** 2 + ((z - 10) * 1.15) ** 2) ** 0.5
        return 4 if r < 6.5 else 8 if r < 8.5 else 11
    zones(H, name, rule, 1.6)
    path(H, [(11, 20), (11, 13), (11, 7), (11, 0)], [10, 4, 4, 10])
    rim = [c for c in H.h if H.h[c] == 8]
    stakes(H, [c for c in rim if M.hsh(name, "sk", *c) % 2 == 0], {c for c in H.h if H.h[c] >= 8})
    for x, z in ((4, 4), (18, 15)):
        giant(H, x, z)
    hung(H, [("c_hk_banner", 10, 13, 2), ("c_hk_banner", 12, 7, 0)])
    wares(H, [("c_gq_tent", 8, 8, 1), ("c_t_hidetent", 8, 12, 1), ("c_gq_tent", 14, 9, 3), ("c_wt_ashes", 13, 11, 0), ("c_f_rack", 14, 13, 3),
              ("c_cart", 9, 14, 0), ("c_f_crates", 13, 7, 0), ("c_brazier", 10, 10, 0)])
    woods(H, name, {c for c in H.h if H.h[c] == 11}, 2)
    tufts(H, name, {c for c in H.h if free(H, c)}, 3, "garden", FLOOR)
    H.arena = (11, 10)


# ------------------------------------------------------------- the rival camps at landmark size (owner 2027-01-01: "remake the rival camps")
import math   # noqa: E402

FR.SIZES["forest_rival_1"] = (26, 26)


@plan("forest_rival_1", R, "rival_camp", "The Outlaw Stockade", "dusk")
def outlaw_stockade(H, name, s):
    """The outlaws' ring stockade in a clearing of the deep wood. A round palisade of sharpened stakes rings the yard, the road
    coming in and out through timber gates; inside, the outlaw chief's timber hall on its mound, the watch tower over the south
    gate, tents, hides drying, antlers and the fire. The wood stands close and high all round outside. Tiers: the yard (7), the
    hall mound (9), the wood (9), the north-east rise (11)."""
    r = lambda x, z: math.hypot(x - 12.5, z - 12.5)
    def rule(x, z):
        if r(x, z) <= 9.5:
            return 9 if math.hypot(x - 7.5, z - 8) <= 3 else 7
        return 11 if x >= 19 and z <= 5 else 9
    zones(H, name, rule, 0.0)
    path(H, [(13, 25), (13, 22), (13, 19), (13, 6), (13, 3), (13, 0)], [9, 9, 7, 7, 9, 9])
    ring = sorted((c for c in H.h if 8.6 <= r(*c) <= 9.6 and c not in H.way and c not in H.verge),
                  key=lambda c: math.atan2(c[1] - 12.5, c[0] - 12.5))
    for i, c in enumerate(ring):
        H.h[c] = 7
        H.block.append(c)
        if True:                                                          # a stake length on every tile: no gaps in the ring
            fixed(H, "c_gs_stakes", *c, 0 if abs(c[1] - 12.5) > abs(c[0] - 12.5) else 1, lv=7)
    for z in (4, 21):
        fixed(H, "c_t_gate", 13, z, 0, lv=H.h[(13, z)])
    piece(H, "c_sh_hall", 7, 8, 2, 1)
    piece(H, "c_lv_watchtower", 18, 17, 1, 0)
    stair(H, (7, 13), (7, 11))
    gs_all(H, [
        ("c_gs_tent", 17, 10, 3, 7), ("c_gs_tent", 8, 17, 1, 7), ("c_gs_spit", 10, 13, 0, 7), ("c_gs_bench", 10, 11, 0, 7),
        ("c_gs_hides", 17, 6, 0, 7), ("c_gs_antlers", 20, 13, 1, 7), ("c_gs_weaponrack", 16, 19, 0, 7),
        ("c_gs_brazier", 11, 19, 0, 7), ("c_gs_brazier", 15, 6, 0, 7),
    ])
    hung(H, [("c_hk_banner", 11, 5, 0), ("c_hk_banner", 15, 20, 2)])
    land = {c for c in H.h if free(H, c)}
    woods(H, name, {c for c in land if r(*c) > 9.6}, 3)
    H.pine_keep = 10 ** 6
    H.arena = (14, 12)


FR.SIZES["forest_rival_2"] = (26, 26)


@plan("forest_rival_2", R, "rival_camp", "The Ruined Chapel", "dusk")
def ruined_chapel(H, name, s):
    """The rival camps in a forest chapel gone to ruin. Its roofless nave runs beside the road, the side walls standing in broken
    lengths, and out of the apse a great tree has grown that now roofs the north end; the rival's tents and fire are in the nave.
    East of the road the old churchyard on its terrace, graves and a wayside shrine; the wood closes in on the north and east.
    Tiers: the south meadow (5), the nave and the road (7), the churchyard (8), the wood bank (10)."""
    def rule(x, z):
        if z >= 21.5:
            return 5
        if z <= 2.5 or x >= 22.5:
            return 10
        if x >= 16.5 and z <= 15.5:
            return 8
        return 7
    zones(H, name, rule, 0.0)
    path(H, [(13, 25), (13, 21), (13, 4), (13, 0)], [5, 7, 7, 10])
    giant(H, 7, 5)
    gs_all(H, [
        ("c_gs_ruinwall", 3, 10, 1, 7), ("c_gs_ruinwall", 3, 16, 1, 7), ("c_gs_ruinwall", 11, 13, 1, 7),   # the nave's broken walls
        ("c_gs_ruinwall", 7, 20, 0, 7),
        ("c_gs_tent", 6, 15, 0, 7), ("c_gs_spit", 7, 10, 0, 7), ("c_gs_bench", 7, 12, 0, 7), ("c_gs_weaponrack", 17, 19, 0, 7),
        ("c_gs_graves", 19, 7, 0, 8), ("c_gs_graves", 19, 10, 0, 8), ("c_gs_graves", 19, 13, 0, 8), ("c_gs_shrine", 17, 5, 0, 8),
        ("c_gs_tent", 21, 19, 3, 7), ("c_gs_fallenarms", 9, 17, 0, 7), ("c_gs_logs", 18, 23, 0, 5),
    ])
    stair(H, (20, 4), (22, 4))
    hung(H, [("c_hk_banner", 11, 9, 3), ("c_hk_banner", 11, 17, 3)])
    land = {c for c in H.h if free(H, c)}
    woods(H, name, {c for c in land if H.h[c] == 10 or c[0] <= 1}, 3)
    H.pine_keep = 10 ** 6
    H.arena = (14, 12)


if __name__ == "__main__":
    for n in (sys.argv[1:] or sorted(PLANS)):
        make(n)
