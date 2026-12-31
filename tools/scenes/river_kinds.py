"""River Valley room kinds (owner 2026-12-31: "do all", the Fields rooms' quality). Towns on the water: quays, canals, bridges and
stilt houses, built as the village scenes are; the camps are landmarks of the river. Water lies at 3 (c_pc_water3, its surface at
level 4, as the Pond Green): quays at 4 stand just over it, boats and lilies at 4. Run: python tools/scenes/river_kinds.py [name...]"""
import sys

from kinds_common import (plan, make, zones, level, box, house, piece, wares, hung, wall_ring, stakes, finish_town, path, fixed, gs_all, bunting, FR,
                          grove, crops, tufts, free, stair, block_rect, M, Blocks, PLANS)

R = "river_valley"
WET = 3
TREES = ("c_tree_broad", "cliff_pine", "c_tree_young", "c_tree_broad", "c_tree_willow", "cliff_pine")


def water(H, name, cells, lilies=4, reeds=True):
    """Open water over `cells` (off the road), stone-edged; lilies here and there, reeds on the low banks."""
    wet = sorted(c for c in cells if c in H.h and c not in H.way and c not in H.verge)
    for c in wet:
        H.h[c], H.skin[c] = WET, Blocks.STONE
    H.water.append((wet, "c_pc_water%d" % WET))
    for c in wet:
        if lilies and M.hsh(name, "lily", *c) % lilies == 0:
            H.fixed.append(("c_vb_lily", c[0], c[1], WET + 1, M.hsh(name, "ly", *c) % 4))
    if reeds:
        ws = set(wet)
        H.reeds = getattr(H, "reeds", []) + sorted(c for c in H.h if c not in ws and H.h[c] == WET + 1 and free(H, c)
                                                   and any((c[0] + dx, c[1] + dz) in ws for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1)))
                                                   and M.hsh(name, "rd", *c) % 3 == 0)
    return set(wet)


def rails(H, cells, wet):
    """A rail along every edge of `cells` (a quay, a bridge) that drops to the water."""
    for x, z in sorted(cells):
        if (x, z) in H.way and (x, z) not in H.verge and len(cells) > 40:
            continue
        for (dx, dz), yaw in (((0, 1), 0), ((0, -1), 2), ((1, 0), 3), ((-1, 0), 1)):
            if (x + dx, z + dz) in wet:
                H.fixed.append(("c_vb_rail", x, z, H.h[(x, z)], yaw))


def boats(H, items):
    H.fixed += [("c_boat", x, z, WET + 1, yaw) for x, z, yaw in items]


FR.SIZES["river_junction_1"] = (26, 26)   # owner 2026-12-31: towns at game scale on a village-size map, two red-roof houses


@plan("river_junction_1", R, "junction", "The Mill Bridge")
def mill_bridge(H, name, s):
    """Where the roads meet, the river runs east-west through the town and the road crosses it on the old stone bridge; the mill's
    great wheel turns against the north bank beside it, the shop stands over the north quay and a tall house on the south bank,
    both facing the street, boats tied below. Tiers: the river (3), the quays (4), the banks (5), the north lane (6)."""
    def rule(x, z):
        if 9.5 <= z <= 13.5:
            return WET
        if z > 13.5:
            return 4 if z < 15.5 else 5
        return 4 if z > 7.5 else 5 if z > 4 else 6
    zones(H, name, rule, 0.9)
    path(H, [(13, 25), (13, 16), (13, 7), (13, 0)], [5, 5, 5, 6])
    level(H, box(12, 9, 14, 14), 5, Blocks.STONE)                      # the bridge over the river
    wet = water(H, name, [c for c in box(0, 10, 25, 13) if not 12 <= c[0] <= 14])
    quays = {c for c in H.h if H.h[c] == 4}
    for c in quays:
        H.skin[c] = Blocks.STONE
    rails(H, quays | set(box(12, 9, 14, 14)), wet)
    fixed(H, "c_mw_wheel", 17, 10, 0, lv=WET)
    piece(H, "c_mw_hut", 17, 7, 1)
    gs_all(H, [
        ("c_gs_house_shop", 21, 6, 1, 5), ("c_gs_house_tall", 6, 19, 3, 5),     # doors to the street
        ("c_gs_stall", 8, 5, 0, 5), ("c_gs_casks", 9, 15, 0, 4), ("c_gs_sacks", 16, 3, 0, 6), ("c_gs_crates", 21, 15, 0, 4),
        ("c_gs_cart", 17, 19, 0, 5), ("c_gs_well", 9, 23, 0, 5), ("c_gs_washing", 22, 18, 0, 5), ("c_gs_hives", 22, 22, 0, 5),
    ])
    bunting(H, 13, 17, 0)
    boats(H, [(3, 11, 1), (8, 12, 1), (21, 12, 1)])
    finish_town(H, name, TREES, {c for c in H.h if c[1] <= 2 or c[1] >= 24}, {c for c in H.h if H.h[c] == 5 and c[0] >= 16 and c[1] >= 20}, every=4)
    H.boulders = False
    H.arena = (13, 21)


FR.SIZES["river_junction_2"] = (26, 26)


@plan("river_junction_2", R, "junction", "The Canal Street")
def canal_street(H, name, s):
    """The roads meet on the canal street: two canals run north-south either side of the road, the shop on the west bank and a tall
    house on the east face the street across the water, little bridges cross to their doors, boats tied along; the street climbs
    a lock at its north end. Tiers: the canals (3), the street (5), the banks (6), the lock head (8)."""
    def rule(x, z):
        if 8.5 <= x <= 10.5 or 15.5 <= x <= 17.5:
            return WET
        return 6 if x < 8.5 or x > 17.5 else 5
    zones(H, name, rule, 0.3)
    path(H, [(13, 25), (13, 6), (13, 2), (13, 0)], [5, 5, 8, 8])
    canal = [c for c in H.h if (9 <= c[0] <= 10 or 16 <= c[0] <= 17) and c[1] >= 4 and c not in H.way and c not in H.verge]
    wet = water(H, name, canal, lilies=6, reeds=False)
    level(H, box(0, 0, 25, 3), 8)
    for c in H.h:
        if 11 <= c[0] <= 15 and 4 <= c[1] <= 25:
            H.skin[c] = Blocks.STONE
    spans = [(x, 12) for x in (9, 10)] + [(x, 14) for x in (16, 17)]  # the little bridges to the two doors
    for c in spans:
        H.h[c], H.skin[c] = 5, Blocks.STONE
    wet -= set(spans)
    H.water = [(sorted(wet), "c_pc_water%d" % WET)]
    rails(H, {c for c in H.h if H.h[c] in (5, 6)}, wet)
    gs_all(H, [
        ("c_gs_house_shop", 4, 12, 3, 6), ("c_gs_house_tall", 22, 14, 1, 6),    # doors on the water, to the bridges
        ("c_gs_stall", 5, 19, 0, 6), ("c_gs_casks", 5, 6, 0, 6), ("c_gs_well", 3, 2, 0, 8), ("c_gs_crates", 21, 7, 0, 6),
        ("c_gs_washing", 21, 22, 0, 6), ("c_gs_cart", 4, 23, 0, 6), ("c_gs_hives", 23, 2, 0, 8),
    ])
    bunting(H, 13, 9, 0)
    bunting(H, 13, 19, 0)
    boats(H, [(9, 7, 0), (17, 6, 0), (16, 21, 0), (10, 22, 0)])
    finish_town(H, name, TREES, {c for c in H.h if H.h[c] >= 8 and (c[0] < 7 or c[0] > 19) or c[0] in (0, 25)},
                {c for c in H.h if H.h[c] == 6 and (c[0] <= 1 or c[0] >= 24)}, every=4)
    H.boulders = False
    H.arena = (13, 14)


FR.SIZES["river_shop_1"] = (26, 26)


@plan("river_shop_1", R, "shop", "The Quay Market")
def quay_market(H, name, s):
    """Market day on the river quay: the river runs down the west, the stone quay along it is crowded with stalls and goods off the
    boats, a timber crane swings bales ashore; the merchant's shop and the smithy face the quay from the town behind, the warehouse
    barn on the bluff; the road comes along the quay and climbs past them. Tiers: the river (3), the quay (4), the town (7), the
    bluff (8)."""
    def rule(x, z):
        if x < 5:
            return WET
        if x < 12:
            return 4
        return 8 if x > 21 and z < 10 else 7
    zones(H, name, rule, 0.8)
    path(H, [(13, 25), (13, 21), (9, 18), (9, 7), (13, 5), (13, 0)], [5, 5, 4, 4, 6, 8])
    wet = water(H, name, [c for c in H.h if c[0] <= 4])
    quay = {c for c in H.h if H.h[c] == 4}
    for c in quay:
        H.skin[c] = Blocks.STONE
    rails(H, quay, wet)
    fixed(H, "c_rh_crane", 7, 4, 1, lv=4)
    block_rect(H, 6, 3, 8, 5)
    piece(H, "c_vb_barn", 22, 5, 2, 0)
    gs_all(H, [
        ("c_gs_house_shop", 16, 9, 1, 7), ("c_gs_house_smith", 16, 17, 1, 7),   # doors to the quay
        ("c_gs_stall", 6, 12, 3, 4), ("c_gs_stall_cloth", 6, 16, 3, 4), ("c_gs_crates", 6, 8, 0, 4), ("c_gs_casks", 6, 21, 0, 4),
        ("c_gs_well", 20, 12, 0, 7), ("c_gs_anvil", 20, 17, 0, 7), ("c_gs_logs", 23, 13, 0, 7), ("c_gs_hives", 23, 22, 0, 7),
    ])
    bunting(H, 9, 10, 0)
    bunting(H, 9, 15, 0)
    boats(H, [(2, 7, 0), (3, 12, 0), (2, 18, 0), (1, 3, 0)])
    s.interact += [("trader", (7, 10)), ("recruiter", (11, 14))]
    finish_town(H, name, TREES, {c for c in H.h if H.h[c] == 8 and c[0] > 20 or (H.h[c] == 7 and c[0] >= 24)}, {c for c in H.h if H.h[c] == 7 and c[1] >= 23}, every=4)
    H.boulders = False
    H.arena = (10, 12)


FR.SIZES["river_shop_2"] = (26, 26)


@plan("river_shop_2", R, "shop", "The Fish Market")
def fish_market(H, name, s):
    """The fishers' market on the lagoon: the fishers' huts stand on stilts out in the water east of the road, their nets hung on
    poles, the market's stalls along the boardwalk quay where the boats come in; the shop and a cottage face the street from the
    west bank, gardens behind. Tiers: the lagoon (3), the boardwalk quay (5), the town (6), the north-west rise (7)."""
    def rule(x, z):
        if x > 17.5 and 3 < z < 21:
            return WET
        if x > 14.5:
            return 5
        return 7 if x < 6.5 and z < 10 else 6
    zones(H, name, rule, 1.2)
    path(H, [(13, 25), (13, 0)], [5, 6])
    wet = water(H, name, [c for c in H.h if H.h[c] == WET])
    quay = {c for c in H.h if H.h[c] == 5 and c[0] > 14}
    for c in quay:
        H.skin[c] = Blocks.WOOD
    rails(H, quay, wet)
    for x, z, yaw in ((20, 7, 3), (23, 12, 3), (20, 17, 3)):
        fixed(H, "c_sh_hut", x, z, yaw, lv=WET)
        block_rect(H, x - 1, z - 1, x + 1, z + 1)
    for x, z, yaw in ((19, 10, 1), (24, 9, 1), (19, 14, 1), (24, 18, 0)):
        fixed(H, "c_sh_pile", x, z, yaw, lv=WET)
    gs_all(H, [
        ("c_gs_house_shop", 4, 4, 3, 7), ("c_gs_cottage", 5, 15, 3, 6),         # doors to the street
        ("c_gs_stall", 16, 6, 1, 5), ("c_gs_stall_cloth", 16, 10, 1, 5), ("c_gs_stall", 16, 17, 1, 5), ("c_gs_casks", 21, 1, 0, 5),
        ("c_gs_well", 9, 10, 0, 6), ("c_gs_cart", 9, 15, 0, 6), ("c_gs_logs", 9, 5, 0, 6), ("c_gs_hives", 2, 22, 0, 6),
    ])
    for x, z, yaw in ((16, 14, 1), (16, 22, 0)):
        if free(H, (x, z)):
            fixed(H, "c_sh_nets", x, z, yaw)
    bunting(H, 13, 12, 0)
    boats(H, [(19, 5, 1), (23, 4, 0), (19, 20, 1), (24, 14, 0)])
    s.interact += [("trader", (15, 8)), ("recruiter", (10, 18))]
    finish_town(H, name, TREES, {c for c in H.h if H.h[c] == 7 and c[0] < 7 or c[0] <= 1}, {c for c in H.h if H.h[c] == 6 and c[0] <= 9 and c[1] >= 19}, every=4)
    H.boulders = False
    H.arena = (11, 19)


@plan("river_campfire_1", R, "campfire", "The Ferry Landing")
def ferry_landing(H, name, s):
    """Travellers wait out the night at the ferry landing: the broad river cuts across the room, the road runs down a slipway to it
    and the ferry hauls across on its rope; the camp is round the fire on the south bank under the great willows, the ferryman's hut
    by the posts, the north bank rising wooded. Tiers: the river (3), the slipways (4), the banks (6), the north wood (9)."""
    def rule(x, z):
        if 7.5 <= z <= 12.5:
            return WET
        if z > 12.5:
            return 4 if z < 14.5 else 6
        return 4 if z > 5.5 else 6 if z > 2.5 else 9
    zones(H, name, rule, 1.4)
    path(H, [(11, 20), (11, 13), (11, 7), (11, 0)], [6, 4, 4, 8])
    level(H, box(10, 7, 12, 13), 4, Blocks.WOOD)                       # the ferry's plank way across
    wet = water(H, name, [c for c in box(0, 8, 22, 12) if not 10 <= c[0] <= 12])
    rails(H, set(box(10, 8, 12, 12)), wet)
    fixed(H, "c_ferry", 15, 10, 1, lv=WET + 1)
    for x, z in ((13, 7), (13, 13)):
        fixed(H, "c_ferrypost", x, z, 0)
    for x in range(13, 18):
        H.fixed.append(("c_rope_x", x, 10, WET + 1, 0))
    piece(H, "c_mw_hut", 16, 16, 1, 2)
    wares(H, [("c_wt_ashes", 7, 16, 0), ("c_t_hidetent", 5, 18, 0), ("c_gq_tent", 8, 18, 0), ("c_cart", 13, 17, 1), ("c_woodstack", 4, 15, 0),
              ("c_f_sacks", 9, 15, 0), ("c_f_casks", 14, 14, 0)])
    boats(H, [(4, 10, 1), (19, 9, 1)])
    s.interact.append(("shrine", (8, 16)))
    grove(H, name, {c for c in H.h if free(H, c) and (H.h[c] == 9 or (H.h[c] == 6 and (c[0] < 3 or c[0] > 19)))}, 3, TREES, "wd")
    tufts(H, name, {c for c in H.h if free(H, c)}, 3, "garden", ("c_fern", "c_flowers_a", "c_wf_ferns"))
    H.arena = (9, 16)


@plan("river_campfire_2", R, "campfire", "The Weir Mill")
def weir_mill(H, name, s):
    """An old mill on the weir: the river comes over the weir across the north in a broad step and runs on south past the mill, whose
    wheel stands in the race; travellers camp in the mill yard by the fire, the sacks and stones of the mill about them, the miller's
    garden behind. Tiers: the upper pool (6), the weir, the lower river (3), the mill yard (5), the garden bank (8)."""
    def rule(x, z):
        if x > 14.5:
            return WET                                                 # the mill race
        if x < 5.5:
            return 8
        return 5
    zones(H, name, rule, 0.7)
    path(H, [(11, 20), (11, 0)], [5, 5])
    wet = water(H, name, [c for c in H.h if c[0] >= 15])
    rails(H, {c for c in H.h if H.h[c] == 5}, wet)
    piece(H, "c_mw_hut", 13, 12, 1, 3)
    fixed(H, "c_mw_wheel", 15, 12, 1, lv=WET)
    wares(H, [("c_wt_ashes", 8, 12, 0), ("c_t_hidetent", 7, 15, 1), ("c_gq_tent", 8, 9, 0), ("c_f_sacks", 13, 9, 0), ("c_q_blocks", 13, 15, 0),
              ("c_cart", 9, 17, 0), ("c_woodstack", 7, 6, 0), ("c_f_casks", 13, 16, 0)])
    boats(H, [(18, 15, 0), (20, 10, 1)])
    s.interact.append(("shrine", (9, 13)))
    crops(H, name, {c for c in H.h if free(H, c) and H.h[c] == 8 and 6 <= c[1] <= 16})
    grove(H, name, {c for c in H.h if free(H, c) and H.h[c] == 8}, 3, TREES, "bk")
    tufts(H, name, {c for c in H.h if free(H, c)}, 3, "garden", ("c_fern", "c_flowers_a", "c_wf_ferns"))
    H.arena = (9, 14)


@plan("river_rival_1", R, "rival_camp", "The Moat Fort")
def moat_fort(H, name, s):
    """The rival holds a moated fort: a broad square moat rings a walled island, the road crosses on two causeways through the gates;
    inside, the rival's tents and fires and racks round the yard under the banners; the wall walk round it all. Tiers: the moat (3),
    the banks (5), the island yard (6), the wall (9)."""
    def rule(x, z):
        if 4.5 <= x <= 17.5 and 3.5 <= z <= 16.5:
            return 9 if (x < 6.5 or x > 15.5 or z < 5.5 or z > 14.5) else 6
        if 2.5 <= x <= 19.5 and 1.5 <= z <= 18.5:
            return WET
        return 5
    zones(H, name, rule, 0.3)
    path(H, [(11, 20), (11, 0)], [5, 5])
    level(H, [c for c in box(7, 6, 15, 14)], 6)
    path(H, [(11, 20), (11, 17), (11, 15), (11, 6), (11, 4), (11, 0)], [5, 5, 6, 6, 5, 5])
    moat = [c for c in H.h if H.h[c] == WET]
    wet = water(H, name, moat, lilies=8)
    wall = [c for c in H.h if H.h[c] == 9]
    wall_ring(H, wall, 9)
    rails(H, {c for c in H.h if H.h[c] == 5 and c[1] in range(1, 20)}, wet)
    piece(H, "c_rh_tower", 6, 5, 1)
    piece(H, "c_rh_tower", 16, 15, 1)
    camp = {c for c in H.h if H.h[c] == 6}
    stakes(H, [c for c in camp if any(H.h.get((c[0] + dx, c[1] + dz)) == 9 for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1)))], camp)
    hung(H, [("c_hk_banner", 10, 15, 2), ("c_hk_banner", 12, 15, 2), ("c_hk_banner", 10, 5, 0), ("c_hk_banner", 12, 5, 0)])
    wares(H, [("c_gq_tent", 8, 8, 1), ("c_t_hidetent", 8, 12, 1), ("c_gq_tent", 14, 8, 3), ("c_wt_ashes", 13, 11, 0), ("c_f_rack", 14, 13, 3),
              ("c_f_crates", 9, 10, 0), ("c_brazier", 13, 7, 0)])
    boats(H, [(3, 8, 0), (19, 12, 0)])
    grove(H, name, {c for c in H.h if free(H, c) and H.h[c] == 5}, 3, TREES, "out")
    tufts(H, name, {c for c in H.h if free(H, c)}, 4, "garden", ("c_fern", "c_wf_ferns"))
    H.arena = (11, 10)


@plan("river_rival_2", R, "rival_camp", "The Mill Island")
def mill_island(H, name, s):
    """The rival has taken the mill island: the river splits round it, the road crosses both arms on timber bridges, and the mill
    with its wheel in the east race is the rival's hall; their tents and fires fill the island inside a stockade, banners on the
    bridges, the boats they took drawn up on the shingle. Tiers: the river arms (3), the shingle (4), the island (6), the banks (7)."""
    def rule(x, z):
        if 3.5 <= z <= 5.5 or 15.5 <= z <= 17.5:
            return WET
        if 5.5 < z < 15.5:
            return 6 if 3 < x < 19 else 4
        return 7
    zones(H, name, rule, 1.0)
    path(H, [(11, 20), (11, 0)], [7, 7])
    for z in list(range(3, 7)) + list(range(15, 19)):
        for x in (10, 11, 12):
            H.skin[(x, z)] = Blocks.WOOD
    wet = water(H, name, [c for c in H.h if H.h[c] == WET])
    rails(H, set(box(10, 3, 12, 6)) | set(box(10, 15, 12, 18)), wet)
    piece(H, "c_mw_hut", 16, 9, 1, 3)
    fixed(H, "c_mw_wheel", 18, 9, 1, lv=6)
    island = {c for c in H.h if H.h[c] == 6}
    stakes(H, [c for c in island if any(H.h.get((c[0] + dx, c[1] + dz), 6) != 6 for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1)))
               and c not in H.verge], island)
    hung(H, [("c_hk_banner", 10, 7, 0), ("c_hk_banner", 12, 7, 0), ("c_hk_banner", 10, 14, 2), ("c_hk_banner", 12, 14, 2)])
    wares(H, [("c_gq_tent", 6, 8, 1), ("c_t_hidetent", 6, 12, 1), ("c_gq_tent", 14, 13, 0), ("c_wt_ashes", 8, 10, 0), ("c_f_rack", 13, 7, 0),
              ("c_cart", 15, 12, 1), ("c_f_sacks", 14, 7, 0), ("c_brazier", 9, 13, 0), ("c_f_crates", 5, 10, 0)])
    boats(H, [(3, 4, 1), (19, 16, 1), (6, 17, 1)])
    grove(H, name, {c for c in H.h if free(H, c) and H.h[c] == 7}, 3, TREES, "bk")
    tufts(H, name, {c for c in H.h if free(H, c)}, 4, "garden", ("c_fern", "c_wf_ferns", "c_flowers_a"))
    H.arena = (10, 11)


if __name__ == "__main__":
    for n in (sys.argv[1:] or sorted(PLANS)):
        make(n)
