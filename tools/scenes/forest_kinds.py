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
        if x >= 23 or (z >= 22 and x >= 17) or (z <= 1 and x >= 16):
            return 8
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
    woods(H, name, {c for c in H.h if H.h[c] >= 8 or (H.h[c] == 6 and c[0] <= 1)}, 1)
    tufts(H, name, {c for c in H.h if free(H, c)}, 3, "garden", FLOOR)
    H.boulders = False
    H.arena = (14, 14)


GS_WOOD = [
    ("c_gs_house_shop", 20, 8, 1, 5), ("c_gs_cottage", 20, 18, 1, 5),                            # doors to the road
    ("c_gs_logs", 11, 13, 0, 5), ("c_gs_logs", 10, 3, 0, 5),        # the timber yard
    ("c_gs_stump", 10, 17, 0, 5), ("c_gs_stall", 15, 22, 0, 6), ("c_gs_stall_cloth", 9, 22, 0, 6),
    ("c_gs_crates", 20, 13, 0, 5), ("c_gs_sacks", 20, 3, 0, 5), ("c_gs_well", 21, 23, 0, 6),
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


@plan("forest_campfire_1", R, "campfire", "The Hunters' Lodge", "dusk")
def hunters_lodge(H, name, s):
    """Travellers share the fire at the hunters' lodge: the timbered lodge on its low mound in a clearing by a stream, the drying
    racks of hides and the antler-hung posts, the fire before the door, bedrolls and a lean-to; the stream crosses under the road and
    the wood closes in. Tiers: the stream (3), the clearing (5), the lodge mound (7), the wood (9-11)."""
    def rule(x, z):
        if 14.5 <= x <= 16.5:
            return 3
        if 3 <= x <= 14 and 4 <= z <= 16:
            return 7 if (x < 8 and z < 9) else 5
        return 9 if x < 14 else 10
    zones(H, name, rule, 1.0)
    path(H, [(11, 20), (11, 17), (11, 3), (11, 0)], [7, 5, 5, 8])
    wet = sorted(c for c in H.h if H.h[c] == 3 and c not in H.way and c not in H.verge)
    for c in wet:
        H.skin[c] = Blocks.STONE
    H.water.append((wet, "c_pc_water3"))
    H.reeds = [c for c in H.h if H.h[c] in (4, 5) and free(H, c) and any((c[0] + d, c[1]) in set(wet) for d in (1, -1))]
    piece(H, "c_hf_hall", 5, 6, 1)
    wares(H, [("c_wt_ashes", 8, 11, 0), ("c_f_rack", 5, 11, 1), ("c_f_rack", 6, 14, 1), ("c_t_hidetent", 9, 14, 0), ("c_gq_tent", 13, 8, 3),
              ("c_woodstack", 9, 7, 0), ("c_f_sacks", 13, 12, 0), ("c_wt_axestump", 4, 15, 0), ("c_vb_logs", 13, 15, 1)])
    s.interact.append(("shrine", (8, 12)))
    woods(H, name, {c for c in H.h if H.h[c] >= 9}, 2)
    tufts(H, name, {c for c in H.h if free(H, c)}, 3, "garden", FLOOR)
    H.arena = (8, 10)


@plan("forest_campfire_2", R, "campfire", "The Charcoal Burners", "dusk")
def charcoal_burners(H, name, s):
    """The charcoal burners' clearing: their turf-clad mounds smoke in a ring on the trodden black floor, the stacked billets beside
    them, their bark huts at the edge; travellers sit at the burners' fire among them; the giants stand round the clearing. Tiers:
    the floor (5), the mounds' rings (6), the wood (9-12)."""
    def rule(x, z):
        r = ((x - 11) ** 2 + (z - 10) ** 2) ** 0.5
        return 5 if r < 7.5 else 9 if r < 9.5 else 12
    zones(H, name, rule, 1.4)
    path(H, [(11, 20), (11, 15), (11, 4), (11, 0)], [9, 5, 5, 9])
    for c in H.h:
        if H.h[c] == 5 and M.hsh(name, "blk", c[0] // 2, c[1] // 2) % 3:
            H.skin[c] = Blocks.DRY
    for i, (x, z) in enumerate(((7, 7), (15, 7), (6, 13), (16, 13), (14, 16))):
        wares(H, [("c_bh_ash_" + "abcd"[i % 4], x, z, i % 4)])
        H.block.append((x, z))
    for x, z, yaw in ((3, 8, 1), (19, 11, 3), (5, 17, 2)):
        if free(H, (x, z)):
            fixed(H, "c_fo_hut%d" % (x % 3), x, z, yaw)
    giant(H, 3, 3)
    giant(H, 19, 3)
    wares(H, [("c_wt_ashes", 9, 10, 0), ("c_woodstack", 8, 9, 0), ("c_woodstack", 13, 12, 1), ("c_vb_logs", 13, 5, 1), ("c_cart", 9, 15, 0),
              ("c_f_sacks", 14, 10, 0), ("c_gq_tent", 8, 13, 1)])
    s.interact.append(("shrine", (10, 12)))
    woods(H, name, {c for c in H.h if H.h[c] >= 9}, 2)
    tufts(H, name, {c for c in H.h if free(H, c) and H.h[c] >= 9}, 3, "garden", FLOOR)
    H.arena = (10, 11)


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


if __name__ == "__main__":
    for n in (sys.argv[1:] or sorted(PLANS)):
        make(n)
